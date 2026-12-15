-- One account per user in v1. Amounts are signed minor units.
create table public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete cascade,
  -- Stay within the exact integer range of the Node.js JSON boundary.
  balance_minor bigint not null default 0 check (balance_minor between -9007199254740991 and 9007199254740991),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_settings (
  user_id uuid primary key references auth.users (id) on delete cascade,
  currency_code text not null check (currency_code in ('TRY', 'USD', 'EUR', 'AZN', 'RUB')),
  locale text check (locale in ('tr', 'en', 'az', 'ru')),
  theme text check (theme in ('emerald_light', 'midnight_dark', 'warm_minimal'))
);

-- Stable codes only. Display labels and icons belong to the Flutter client.
create table public.categories (
  kind text not null check (kind in ('expense', 'subscription', 'income', 'salary')),
  direction text generated always as (
    case when kind in ('expense', 'subscription') then 'expense' else 'income' end
  ) stored,
  code text not null,
  sort_order smallint not null check (sort_order > 0),
  unique (direction, sort_order),
  primary key (kind, code)
);

insert into public.categories (kind, code, sort_order) values
  ('expense', 'market', 1),
  ('expense', 'dining', 2),
  ('expense', 'coffee', 3),
  ('expense', 'transport', 4),
  ('expense', 'fuel', 5),
  ('expense', 'car', 6),
  ('expense', 'clothing', 7),
  ('expense', 'shopping', 8),
  ('expense', 'technology', 9),
  ('expense', 'rent', 10),
  ('expense', 'bills', 11),
  ('expense', 'phone_internet', 12),
  ('expense', 'health', 13),
  ('expense', 'entertainment', 14),
  ('expense', 'sports', 15),
  ('expense', 'gift', 16),
  ('expense', 'family', 17),
  ('subscription', 'subscription', 18),
  ('expense', 'other', 19),
  ('salary', 'salary', 1),
  ('income', 'bonus', 2),
  ('income', 'freelance', 3),
  ('income', 'business', 4),
  ('income', 'investment', 5),
  ('income', 'rental', 6),
  ('income', 'gift', 7),
  ('income', 'other', 8);

create table public.transactions (
  account_id uuid not null references public.accounts (id) on delete cascade,
  -- The caller keeps the same UUID across retries, including after a cancellation.
  id uuid not null,
  kind text not null,
  category_code text,
  amount_minor bigint not null check (amount_minor between -9007199254740991 and 9007199254740991),
  target_balance_minor bigint,
  title text check (char_length(btrim(title)) between 1 and 120),
  note text check (char_length(note) <= 500),
  occurred_at timestamptz not null default now() check (isfinite(occurred_at)),
  created_at timestamptz not null default now(),
  is_void boolean not null default false,
  primary key (account_id, id),
  foreign key (kind, category_code) references public.categories (kind, code),
  constraint transaction_category_required check (
    (kind in ('expense', 'income', 'subscription', 'salary')) = (category_code is not null)
  ),
  constraint transaction_target_required check (
    (kind = 'balance_adjustment') = (target_balance_minor is not null)
  ),
  constraint transaction_direction check (
    case
      when kind in ('expense', 'subscription', 'savings_deposit', 'debt_payment', 'money_lent')
        then amount_minor < 0
      when kind in ('income', 'salary', 'savings_withdrawal', 'debt_collection', 'money_borrowed')
        then amount_minor > 0
      when kind = 'opening_balance' then true
      when kind = 'balance_adjustment' then amount_minor <> 0
      else false
    end
  )
);

create unique index transactions_one_opening on public.transactions (account_id)
  where kind = 'opening_balance';
create index transactions_history on public.transactions (account_id, occurred_at desc, id desc)
  where not is_void;
create index transactions_category on public.transactions (kind, category_code);

alter table public.accounts enable row level security;
alter table public.user_settings enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;

revoke all on public.accounts, public.user_settings, public.categories, public.transactions
  from public, anon, authenticated;
grant select on public.accounts, public.user_settings, public.categories, public.transactions
  to authenticated;
grant update (currency_code, locale, theme) on public.user_settings to authenticated;
grant insert (account_id, id, kind, category_code, amount_minor, target_balance_minor,
              title, note, occurred_at) on public.transactions to authenticated;
grant update (category_code, amount_minor, title, note, occurred_at, is_void)
  on public.transactions to authenticated;

create policy "Read own account" on public.accounts for select to authenticated
  using (user_id = (select auth.uid()));
create policy "Read own settings" on public.user_settings for select to authenticated
  using (user_id = (select auth.uid()));
create policy "Change own settings" on public.user_settings for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Read fixed catalog" on public.categories for select to authenticated
  using (true);

create policy "Read own history" on public.transactions for select to authenticated
  using (account_id in (select id from public.accounts where user_id = (select auth.uid())));
create policy "Record own entries" on public.transactions for insert to authenticated
  with check (
    account_id in (select id from public.accounts where user_id = (select auth.uid()))
    and kind in ('opening_balance', 'balance_adjustment', 'expense', 'income', 'salary', 'subscription')
  );
create policy "Edit or void own entries" on public.transactions for update to authenticated
  using (
    account_id in (select id from public.accounts where user_id = (select auth.uid()))
    and not is_void and kind in ('expense', 'income', 'salary', 'subscription')
  )
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));

-- No public RPC with elevated privileges. Only internal triggers can change balances.
create schema finmanage_private;
revoke all on schema finmanage_private from public, anon, authenticated;

create function finmanage_private.initialize_finances()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is distinct from new.user_id and auth.uid() is not null then
    raise exception 'Invalid salary owner' using errcode = '42501';
  end if;
  insert into public.accounts (user_id) values (new.user_id)
    on conflict (user_id) do nothing;
  insert into public.user_settings (user_id, currency_code) values (new.user_id, new.currency_code)
    on conflict (user_id) do nothing;
  return new;
end;
$$;

create trigger initialize_finances after insert on public.salaries
  for each row execute function finmanage_private.initialize_finances();

-- Existing salaries are preferences, not proof of money received.
insert into public.accounts (user_id) select user_id from public.salaries
  on conflict (user_id) do nothing;
insert into public.user_settings (user_id, currency_code)
  select user_id, currency_code from public.salaries on conflict (user_id) do nothing;

create function finmanage_private.prepare_entry()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  current_balance bigint;
begin
  if new.occurred_at > statement_timestamp() then
    raise exception 'Future transactions are not supported' using errcode = '22023';
  end if;
  if tg_op = 'UPDATE' then
    if new.account_id <> old.account_id or new.id <> old.id or new.kind <> old.kind
        or old.is_void or old.kind in ('opening_balance', 'balance_adjustment') then
      raise exception 'Immutable entry' using errcode = '22023';
    end if;
    return new;
  end if;

  -- Serialize openings and absolute corrections against all other balance changes.
  select balance_minor into current_balance from public.accounts
    where id = new.account_id and user_id = auth.uid() for update;
  if not found then
    raise exception 'Invalid account' using errcode = '42501';
  end if;
  -- For ordinary entries the primary key handles retries. Special entries
  -- must detect a retry before checking the opening or computing a zero delta.
  if new.kind in ('opening_balance', 'balance_adjustment') and exists (
    select 1 from public.transactions where account_id = new.account_id and id = new.id
  ) then
    raise exception 'Transaction already recorded' using errcode = '23505';
  end if;
  if new.kind = 'opening_balance' then
    if exists (select 1 from public.transactions where account_id = new.account_id) then
      raise exception 'Opening balance must be first' using errcode = '22023';
    end if;
  elsif new.kind = 'balance_adjustment' then
    new.amount_minor := new.target_balance_minor - current_balance;
  end if;
  return new;
end;
$$;

create trigger prepare_entry before insert or update on public.transactions
  for each row execute function finmanage_private.prepare_entry();

-- AFTER ensures a rejected duplicate never changes the balance.
create function finmanage_private.apply_entry()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  delta bigint := 0;
  resulting_balance bigint;
  owner_id uuid := auth.uid();
begin
  if tg_op <> 'DELETE' and not new.is_void then
    delta := new.amount_minor;
  end if;
  if tg_op <> 'INSERT' and not old.is_void then
    delta := delta - old.amount_minor;
  end if;
  update public.accounts set balance_minor = balance_minor + delta, updated_at = clock_timestamp()
    where id = coalesce(new.account_id, old.account_id)
      and (user_id = owner_id or (tg_op = 'DELETE' and owner_id is null))
    returning balance_minor into resulting_balance;
  if not found and tg_op <> 'DELETE' then
    raise exception 'Invalid account' using errcode = '42501';
  end if;
  -- Multiple rows in one INSERT must not apply a stale absolute correction.
  if tg_op = 'INSERT' and new.kind = 'balance_adjustment' and
      resulting_balance <> new.target_balance_minor then
    raise exception 'Conflicting balance adjustment' using errcode = '22023';
  end if;
  return null;
end;
$$;

create trigger apply_entry after insert or update or delete on public.transactions
  for each row execute function finmanage_private.apply_entry();

revoke all on function finmanage_private.initialize_finances(),
  finmanage_private.prepare_entry(), finmanage_private.apply_entry()
  from public, anon, authenticated;
