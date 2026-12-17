-- 0 disables the daily limit. All amounts are in minor units, as in accounts.
set local lock_timeout = '5s';
alter table public.user_settings add column daily_limit_minor bigint not null default 0
  check (daily_limit_minor between 0 and 99999999999);
grant update (daily_limit_minor) on public.user_settings to authenticated;

create table public.savings_goals (
  account_id uuid not null references public.accounts(id) on delete cascade,
  id uuid not null,
  title text not null check (length(btrim(title)) between 1 and 120),
  icon_key text not null check (icon_key in ('car','phone','home','land','trip','emergency')),
  target_minor bigint not null check (target_minor between 1 and 99999999999),
  saved_minor bigint not null default 0 check (saved_minor between 0 and 9007199254740991),
  completed boolean not null default false,
  created_at timestamptz not null default now(),
  archived_at timestamptz,
  primary key (account_id, id)
);

create table public.debts (
  account_id uuid not null references public.accounts(id) on delete cascade,
  id uuid not null,
  title text not null check (length(btrim(title)) between 1 and 120),
  receivable boolean not null,
  total_minor bigint not null check (total_minor between 1 and 99999999999),
  paid_minor bigint not null default 0 check (paid_minor between 0 and total_minor),
  due_date date not null check (isfinite(due_date)),
  created_at timestamptz not null default now(),
  archived_at timestamptz,
  primary key (account_id, id)
);

alter table public.savings_goals enable row level security;
alter table public.debts enable row level security;
revoke all on public.savings_goals, public.debts from public, anon, authenticated;
grant select on public.savings_goals, public.debts to authenticated;
-- Opening amounts describe prior activity. Only ledger entries can change them afterwards.
grant insert (account_id,id,title,icon_key,target_minor,saved_minor),
      update (title,icon_key,target_minor,completed,archived_at) on public.savings_goals to authenticated;
grant insert (account_id,id,title,receivable,total_minor,paid_minor,due_date),
      update (title,total_minor,due_date,archived_at) on public.debts to authenticated;

create policy own_goals_read on public.savings_goals for select to authenticated
  using (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy own_goals_insert on public.savings_goals for insert to authenticated
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy own_goals_edit on public.savings_goals for update to authenticated
  using (archived_at is null and account_id in (select id from public.accounts where user_id = (select auth.uid())))
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy own_debts_read on public.debts for select to authenticated
  using (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy own_debts_insert on public.debts for insert to authenticated
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy own_debts_edit on public.debts for update to authenticated
  using (archived_at is null and account_id in (select id from public.accounts where user_id = (select auth.uid())))
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));

-- Completion is sticky, including after withdrawals and after manual completion.
create function finmanage_private.complete_goal() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin
  new.completed := new.completed or new.saved_minor >= new.target_minor
    or (tg_op = 'UPDATE' and old.completed);
  return new;
end;
$$;
revoke all on function finmanage_private.complete_goal() from public, anon, authenticated;
create trigger complete_goal before insert or update on public.savings_goals
  for each row execute function finmanage_private.complete_goal();

alter table public.transactions
  add column savings_goal_id uuid,
  add column debt_id uuid,
  add foreign key (account_id,savings_goal_id) references public.savings_goals(account_id,id),
  add foreign key (account_id,debt_id) references public.debts(account_id,id),
  add constraint savings_link check ((kind in ('savings_deposit','savings_withdrawal')) = (savings_goal_id is not null)),
  add constraint debt_link check ((kind in ('debt_payment','debt_collection')) = (debt_id is not null));
create index transactions_goal on public.transactions(account_id,savings_goal_id,occurred_at desc)
  where savings_goal_id is not null;
create index transactions_debt on public.transactions(account_id,debt_id,occurred_at desc)
  where debt_id is not null;
grant insert (savings_goal_id,debt_id) on public.transactions to authenticated;
alter policy "Record own entries" on public.transactions with check (
  account_id in (select id from public.accounts where user_id = (select auth.uid()))
  and kind in ('opening_balance','balance_adjustment','expense','income','salary','subscription',
               'savings_deposit','savings_withdrawal','debt_payment','debt_collection')
);

-- prepare_entry locks the account. apply_entry changes the balance exactly once.
-- This AFTER trigger runs after apply_entry. A failed condition rolls back both changes.
create function finmanage_private.apply_transfer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  balance bigint;
begin
  select balance_minor into balance from public.accounts
    where id = new.account_id and user_id = auth.uid();
  if not found then
    raise exception 'Invalid account' using errcode = '42501';
  end if;
  if new.savings_goal_id is not null then
    update public.savings_goals set saved_minor = saved_minor - new.amount_minor
      where account_id = new.account_id and id = new.savings_goal_id and archived_at is null
      and ((new.kind = 'savings_deposit' and not completed and balance >= 0)
        or (new.kind = 'savings_withdrawal' and saved_minor >= new.amount_minor));
  else
    update public.debts set paid_minor = paid_minor + abs(new.amount_minor)
      where account_id = new.account_id and id = new.debt_id and archived_at is null
      and receivable = (new.kind = 'debt_collection')
      and total_minor - paid_minor >= abs(new.amount_minor);
  end if;
  if not found then
    raise exception 'Invalid transfer' using errcode = '22023';
  end if;
  return null;
end;
$$;
revoke all on function finmanage_private.apply_transfer() from public, anon, authenticated;
create trigger apply_transfer after insert on public.transactions
  for each row when (new.savings_goal_id is not null or new.debt_id is not null)
  execute function finmanage_private.apply_transfer();
