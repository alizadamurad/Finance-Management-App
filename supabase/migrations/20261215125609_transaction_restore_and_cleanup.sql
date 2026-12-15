-- Keep the old API working until all Render instances use voided_at.
alter table public.transactions add column voided_at timestamptz;

-- The old flag carried no timestamp. Give all existing voids a full grace period.
-- The ALTER TABLE lock prevents concurrent writes throughout this migration.
alter table public.transactions disable trigger prepare_entry;
alter table public.transactions disable trigger apply_entry;
update public.transactions set voided_at = statement_timestamp() where is_void;
alter table public.transactions enable trigger prepare_entry;
alter table public.transactions enable trigger apply_entry;

create function finmanage_private.sync_legacy_void()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if new.is_void is distinct from old.is_void then
    new.voided_at := case when new.is_void then statement_timestamp() end;
  end if;
  new.is_void := new.voided_at is not null;
  return new;
end;
$$;
revoke all on function finmanage_private.sync_legacy_void() from public, anon, authenticated;
-- Same-event triggers run alphabetically. Translate legacy requests before prepare_entry.
create trigger legacy_void before update on public.transactions
  for each row execute function finmanage_private.sync_legacy_void();

grant update (voided_at) on public.transactions to authenticated;
alter policy "Edit or void own entries" on public.transactions
  using (
    account_id in (select id from public.accounts where user_id = (select auth.uid()))
    and kind in ('expense', 'income', 'salary', 'subscription')
    and (voided_at is null or voided_at > statement_timestamp() - interval '168 hours')
  )
  with check (account_id in (select id from public.accounts where user_id = (select auth.uid())));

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

create index transactions_active_history on public.transactions
  (account_id, occurred_at desc, id desc) where voided_at is null;
create index transactions_pending_cleanup on public.transactions (voided_at)
  where voided_at is not null;

create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;
grant all privileges on all tables in schema cron to postgres;

create function finmanage_private.purge_voided_transactions()
returns bigint language sql security invoker set search_path = '' as $$
  with removed as (
    delete from public.transactions
      where voided_at <= statement_timestamp() - interval '168 hours'
      returning 1
  )
  select count(*) from removed;
$$;
revoke all on function finmanage_private.purge_voided_transactions() from public, anon, authenticated;

-- 23:00 UTC = 03:00 in Baku. One job for all accounts.
select cron.schedule(
  'finmanage-purge-voided-transactions',
  '0 23 * * *',
  'select finmanage_private.purge_voided_transactions();'
);
