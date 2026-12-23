-- Scheduled entries in the app ledger. Never initiate external payments.
set local lock_timeout = '5s';

-- Return the first calendar occurrence strictly AFTER the supplied day.
-- Keep the requested day (e.g. 31) even after a short month.
create function finmanage_private.next_renewal(
  after_day date, cycle text, renew_day int, anchor_day date default null
) returns date language plpgsql immutable set search_path = '' as $$
declare
  m date := date_trunc('month', after_day::timestamp)::date;
  step int;
  candidate date;
begin
  if cycle = 'weekly' then
    if anchor_day > after_day then return anchor_day; end if;
    return after_day + (7 - (after_day - anchor_day) % 7);
  end if;
  step := case cycle when 'monthly' then 1 when 'quarterly' then 3 when 'yearly' then 12 end;
  if step > 1 then
    if anchor_day > after_day then return anchor_day; end if;
    m := (m + make_interval(months => (
      extract(month from anchor_day)::int - extract(month from m)::int + 12
    ) % step))::date;
  end if;
  candidate := least(m + (renew_day-1), (m + interval '1 month')::date - 1);
  if candidate > after_day then return candidate; end if;
  m := (m + make_interval(months => step))::date;
  return least(m + (renew_day-1), (m + interval '1 month')::date - 1);
end;
$$;
revoke all on function finmanage_private.next_renewal(date,text,int,date) from public, anon, authenticated;

alter table public.salaries add column next_due_on date, add column last_paid_on date;
alter table public.subscriptions add column next_due_on date;
-- PostgREST upserts include user_id. Neither schedule cursor is client writable.
revoke insert,update on public.salaries from authenticated;
grant insert(user_id,amount_minor,currency_code,payday,repeats_monthly),
      update(user_id,amount_minor,currency_code,payday,repeats_monthly)
  on public.salaries to authenticated;

create function finmanage_private.schedule_salary() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  today date := (statement_timestamp() at time zone 'Asia/Baku')::date;
begin
  if not new.repeats_monthly then
    new.next_due_on := null;
  elsif tg_op='INSERT' or not old.repeats_monthly or old.payday <> new.payday then
    -- Editing the day after receiving this month's salary must not pay twice.
    if new.last_paid_on >= date_trunc('month',today::timestamp)::date then
      today := (date_trunc('month',today::timestamp) + interval '1 month')::date - 1;
    end if;
    new.next_due_on := finmanage_private.next_renewal(today,'monthly',new.payday);
  end if;
  return new;
end;
$$;
create function finmanage_private.schedule_subscription() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not new.active then
    new.next_due_on := null;
  elsif tg_op='INSERT' or not old.active or
    (new.cycle,new.renew_day,new.anchor_date) is distinct from
    (old.cycle,old.renew_day,old.anchor_date) then
    new.next_due_on := finmanage_private.next_renewal(
      (statement_timestamp() at time zone 'Asia/Baku')::date,
      new.cycle,new.renew_day,new.anchor_date);
  end if;
  return new;
end;
$$;
revoke all on function finmanage_private.schedule_salary(),
  finmanage_private.schedule_subscription() from public, anon, authenticated;

-- No backfill on rollout. The opening balance already includes prior payments.
update public.salaries set next_due_on = finmanage_private.next_renewal(
  (statement_timestamp() at time zone 'Asia/Baku')::date,'monthly',payday)
  where repeats_monthly;
update public.subscriptions set next_due_on = finmanage_private.next_renewal(
  (statement_timestamp() at time zone 'Asia/Baku')::date,cycle,renew_day,anchor_date)
  where active;

create trigger schedule_salary before insert or update of repeats_monthly,payday
  on public.salaries for each row execute function finmanage_private.schedule_salary();
create trigger schedule_subscription before insert or update of active,cycle,renew_day,anchor_date
  on public.subscriptions for each row execute function finmanage_private.schedule_subscription();
create index salaries_due on public.salaries(next_due_on,user_id) where next_due_on is not null;
create index subscriptions_due on public.subscriptions(next_due_on,account_id,id) where next_due_on is not null;

-- These fields are server-only. Keep the subscription id as historical provenance
-- even after deletion of the plan. A void or edit does not change the billing key.
alter table public.transactions add column scheduled_on date, add column subscription_id uuid,
  add constraint scheduled_kind check (
    (scheduled_on is null and subscription_id is null) or
    (scheduled_on is not null and (
      (kind='salary' and subscription_id is null) or
      (kind='subscription' and subscription_id is not null)
    ))
  );
create unique index salary_period_once on public.transactions(
  account_id, (date_trunc('month',scheduled_on::timestamp))
) where scheduled_on is not null and kind='salary';
create unique index subscription_date_once on public.transactions(account_id,subscription_id,scheduled_on)
  where subscription_id is not null;

-- The cron worker runs without a user JWT. Only trusted inserts may set
-- scheduled_on. Keep ownership checks for every manual entry and edit.
create or replace function finmanage_private.prepare_entry()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  current_balance bigint;
begin
  if new.occurred_at > statement_timestamp() then
    raise exception 'Future transactions are not supported' using errcode = '22023';
  end if;
  if tg_op = 'UPDATE' then
    if new.account_id <> old.account_id or new.id <> old.id or new.kind <> old.kind
        or old.kind in ('opening_balance', 'balance_adjustment') then
      raise exception 'Immutable entry' using errcode = '22023';
    end if;
    if old.voided_at is not null or new.voided_at is not null then
      if (new.amount_minor, new.category_code, new.title, new.note, new.occurred_at)
          is distinct from (old.amount_minor, old.category_code, old.title, old.note, old.occurred_at) then
        raise exception 'Cannot edit while deleting or restoring' using errcode = '22023';
      end if;
      if old.voided_at is null then
        -- The client cannot backdate deletion or delay cleanup.
        new.voided_at := statement_timestamp();
      elsif new.voided_at is not null
          or old.voided_at <= statement_timestamp() - interval '168 hours' then
        raise exception 'Entry cannot be restored' using errcode = '22023';
      end if;
    end if;
    return new;
  end if;

  -- Serialize openings and absolute corrections against all other balance changes.
  select balance_minor into current_balance from public.accounts
    where id = new.account_id and (user_id = auth.uid()
      or (auth.uid() is null and new.scheduled_on is not null)) for update;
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

create or replace function finmanage_private.apply_entry()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  delta bigint := 0;
  resulting_balance bigint;
  owner_id uuid := auth.uid();
begin
  -- Purging a voided row must not write to the account again.
  if tg_op = 'DELETE' and old.voided_at is not null then
    return null;
  end if;
  if tg_op <> 'DELETE' and new.voided_at is null then
    delta := new.amount_minor;
  end if;
  if tg_op <> 'INSERT' and old.voided_at is null then
    delta := delta - old.amount_minor;
  end if;
  update public.accounts set balance_minor = balance_minor + delta, updated_at = clock_timestamp()
    where id = coalesce(new.account_id, old.account_id)
      and (user_id = owner_id or (tg_op = 'DELETE' and owner_id is null)
        or (tg_op = 'INSERT' and owner_id is null and new.scheduled_on is not null))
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

-- Each posting and its cursor move commit together. A retry cannot replay a
-- period. One occurrence per plan per pass catches up after an outage.
create function finmanage_private.post_due_entries()
returns integer language plpgsql security invoker set search_path = '' as $$
declare
  today date := (statement_timestamp() at time zone 'Asia/Baku')::date;
  plan record;
  posted int := 0;
begin
  if auth.uid() is not null then
    raise exception 'Scheduler context required' using errcode = '42501';
  end if;
  if not pg_try_advisory_xact_lock(117947,1) then return 0; end if;
  for plan in
    select s.*,a.id account_id from public.salaries s
    join public.accounts a on a.user_id=s.user_id
    where s.repeats_monthly and s.next_due_on <= today
    order by s.next_due_on,s.user_id limit 500 for update of s skip locked
  loop
    begin
      insert into public.transactions(account_id,id,kind,category_code,amount_minor,occurred_at,scheduled_on)
      values(plan.account_id,gen_random_uuid(),'salary','salary',plan.amount_minor,
        plan.next_due_on::timestamp at time zone 'Asia/Baku',plan.next_due_on)
      on conflict (account_id,(date_trunc('month',scheduled_on::timestamp)))
        where scheduled_on is not null and kind='salary' do nothing;
      if found then posted := posted+1; end if;
      update public.salaries set last_paid_on=plan.next_due_on,
        next_due_on=finmanage_private.next_renewal(plan.next_due_on,'monthly',plan.payday)
        where user_id=plan.user_id;
    exception when check_violation or numeric_value_out_of_range then
      raise warning 'Salary could not be posted (%)',sqlstate;
    end;
  end loop;
  for plan in
    select * from public.subscriptions
    where active and next_due_on <= today
    order by next_due_on,account_id,id limit 500 for update skip locked
  loop
    begin
      insert into public.transactions(account_id,id,kind,category_code,title,amount_minor,
        occurred_at,scheduled_on,subscription_id)
      values(plan.account_id,gen_random_uuid(),'subscription','subscription',plan.name,
        -plan.amount_minor,plan.next_due_on::timestamp at time zone 'Asia/Baku',plan.next_due_on,plan.id)
      on conflict (account_id,subscription_id,scheduled_on)
        where subscription_id is not null do nothing;
      if found then posted := posted+1; end if;
      update public.subscriptions set next_due_on=finmanage_private.next_renewal(
        plan.next_due_on,plan.cycle,plan.renew_day,plan.anchor_date)
        where account_id=plan.account_id and id=plan.id;
    exception when check_violation or numeric_value_out_of_range then
      raise warning 'Subscription could not be posted (%)',sqlstate;
    end;
  end loop;
  return posted;
end;
$$;
revoke all on function finmanage_private.post_due_entries() from public, anon, authenticated;

select cron.schedule(
  'finmanage-post-due-entries',
  '*/5 * * * *',
  'select finmanage_private.post_due_entries();'
);
