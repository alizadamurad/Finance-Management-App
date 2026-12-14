create table public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 120),
  created_at timestamptz not null default now()
);

create table public.salaries (
  user_id uuid primary key references public.profiles (user_id) on delete cascade,
  amount_minor bigint not null check (amount_minor between 1 and 99999999999),
  currency_code text not null check (currency_code in ('TRY', 'USD', 'EUR', 'AZN', 'RUB')),
  payday smallint not null check (payday between 1 and 31),
  repeats_monthly boolean not null
);

alter table public.profiles enable row level security;
alter table public.salaries enable row level security;

revoke all on public.profiles, public.salaries from public, anon, authenticated;
grant select, insert on public.profiles to authenticated;
grant select, insert, update on public.salaries to authenticated;

create policy "Read own profile" on public.profiles for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Create own profile" on public.profiles for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Read own salary" on public.salaries for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Create own salary" on public.salaries for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Update own salary" on public.salaries for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
