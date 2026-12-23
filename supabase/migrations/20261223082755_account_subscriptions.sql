-- Recurring plans are independent of posted expenses. Only the ledger changes balances.
create table public.subscriptions (
  account_id uuid not null references public.accounts(id) on delete cascade,
  id uuid not null,
  name text not null check (length(btrim(name)) between 1 and 120),
  amount_minor bigint not null check (amount_minor between 1 and 99999999999),
  cycle text not null check (cycle in ('monthly','weekly','quarterly','yearly')),
  category text not null check (category in ('digital','ai','sport','bill','other')),
  active boolean not null default true,
  renew_day smallint not null check (renew_day between 1 and 31),
  anchor_date date,
  created_at timestamptz not null default now(),
  primary key (account_id, id),
  constraint valid_schedule check (
    (cycle = 'monthly' and anchor_date is null)
    or (cycle <> 'monthly' and anchor_date is not null
        and anchor_date between date '1000-01-01' and date '9999-12-31'
        and extract(day from anchor_date) = renew_day)
  )
);

alter table public.subscriptions enable row level security;
revoke all on public.subscriptions from public, anon, authenticated;
grant select, delete on public.subscriptions to authenticated;
grant insert (account_id, id, name, amount_minor, cycle, category, renew_day, anchor_date),
      update (name, amount_minor, cycle, category, renew_day, anchor_date, active)
  on public.subscriptions to authenticated;
create policy own_subscriptions on public.subscriptions for all to authenticated
  using (account_id in (select id from public.accounts where user_id = (select auth.uid())))
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));
