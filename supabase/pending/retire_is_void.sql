-- Draft only. Excluded from db push until the API rollback window closes.
-- Run as one migration after confirming all writers use voided_at.
lock table public.transactions in access exclusive mode;
do $check$
begin
  if exists (select 1 from public.transactions where is_void <> (voided_at is not null)) then
    raise exception 'Legacy void status differs from voided_at';
  end if;
end;
$check$;
drop trigger legacy_void on public.transactions;
drop function finmanage_private.sync_legacy_void();
drop index public.transactions_history;
alter table public.transactions drop column is_void;
alter index public.transactions_active_history rename to transactions_history;
