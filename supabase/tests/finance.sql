-- Run on a disposable database with all migrations installed. No real users needed.
begin;
set local plpgsql.check_asserts = on;

do $schema$
begin
  assert not exists (select 1 from pg_attribute
    where attrelid = 'public.transactions'::regclass and attname = 'is_void' and not attisdropped);
  assert to_regprocedure('finmanage_private.sync_legacy_void()') is null;
end;
$schema$;

select set_config('test.alice', gen_random_uuid()::text, true),
       set_config('test.bob', gen_random_uuid()::text, true);

insert into auth.users (id) values
  (current_setting('test.alice')::uuid), (current_setting('test.bob')::uuid);
insert into public.salaries (user_id, amount_minor, currency_code, payday, repeats_monthly)
  values (current_setting('test.bob')::uuid, 50000, 'TRY', 5, false);

select set_config('test.bob_account', id::text, true)
from public.accounts where user_id = current_setting('test.bob')::uuid;

set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('test.alice'), true);

do $setup$
declare
  request_id uuid := gen_random_uuid();
  account uuid;
begin
  begin
    perform public.setup_finance(request_id,150000,'AZN',5::smallint,true,null);
    raise exception 'Invalid opening accepted';
  exception when not_null_violation then null;
  end;
  assert not exists (select 1 from public.salaries);
  assert not exists (select 1 from public.accounts);
  account := public.setup_finance(request_id,150000,'AZN',5::smallint,true,10000);
  assert public.setup_finance(request_id,150000,'AZN',5::smallint,true,10000) = account;
  begin
    perform public.setup_finance(request_id,150000,'AZN',5::smallint,true,90000);
    raise exception 'Conflicting setup accepted';
  exception when unique_violation then null;
  end;
end;
$setup$;

do $test$
declare
  a uuid := (select id from public.accounts where user_id = auth.uid());
  b uuid := current_setting('test.bob_account')::uuid;
  purchase uuid := gen_random_uuid();
  adjustment uuid := gen_random_uuid();
begin
  assert a is not null and b is not null and a <> b;
  assert (select count(*) from public.accounts) = 1;
  assert (select count(*) from public.user_settings) = 1;
  assert (select currency_code from public.user_settings) = 'AZN';
  assert (select balance_minor from public.accounts) = 10000;
  assert (select count(*) from public.transactions) = 1;
  assert not has_table_privilege('authenticated','public.transactions','DELETE');
  assert not has_column_privilege('authenticated','public.transactions','account_id','UPDATE');
  assert not has_column_privilege('authenticated','public.transactions','kind','UPDATE');
  assert (select count(*) from public.categories where direction = 'expense') = 19;
  assert (select count(*) from public.categories where direction = 'income') = 8;
  assert not exists (select 1 from public.categories
    where code in ('taxi','personal_care','pets','travel','education'));
  assert not has_table_privilege('anon','public.transactions','SELECT');
  assert not has_table_privilege('anon','public.accounts','SELECT');
  assert not has_table_privilege('anon','public.categories','SELECT');
  assert not has_table_privilege('anon','public.user_settings','SELECT');
  assert not has_schema_privilege('authenticated','finmanage_private','USAGE');

  begin
    update public.accounts set balance_minor = 50;
    raise exception 'Direct balance write succeeded';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.categories (kind, code, sort_order) values ('expense','taxi',20);
    raise exception 'Custom category accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.transactions (account_id,id,kind,amount_minor)
      values (b,gen_random_uuid(),'opening_balance',50);
    raise exception 'Foreign write succeeded';
  exception when insufficient_privilege then null;
  end;

  begin
    insert into public.transactions (account_id,id,kind,amount_minor)
      values (a,gen_random_uuid(),'opening_balance',10000);
    raise exception 'Second opening accepted';
  exception when invalid_parameter_value or unique_violation then null;
  end;

  insert into public.transactions (account_id,id,kind,category_code,amount_minor,note)
    values (a,purchase,'expense','market',-15000,'Sınaq əı');
  assert (select balance_minor from public.accounts) = -5000;
  begin
    insert into public.transactions (account_id,id,kind,category_code,amount_minor)
      values (a,purchase,'expense','market',-15000);
    raise exception 'Duplicate accepted';
  exception when unique_violation then null;
  end;
  begin
    insert into public.transactions (account_id,id,kind,category_code,amount_minor)
      values (a,gen_random_uuid(),'expense','freelance',-10);
    raise exception 'Invalid category accepted';
  exception when foreign_key_violation then null;
  end;
  begin
    insert into public.transactions (account_id,id,kind,category_code,amount_minor)
      values (a,gen_random_uuid(),'expense','market',10);
    raise exception 'Invalid sign accepted';
  exception when check_violation then null;
  end;
  begin
    insert into public.transactions (account_id,id,kind,category_code,amount_minor,occurred_at)
      values (a,gen_random_uuid(),'income','bonus',10,now()+interval '1 day');
    raise exception 'Future date accepted';
  exception when invalid_parameter_value then null;
  end;
  assert (select balance_minor from public.accounts) = -5000;

  update public.transactions set amount_minor = -12001 where id = purchase;
  assert (select balance_minor from public.accounts) = -2001;
  assert not has_column_privilege('authenticated','public.transactions','voided_at','INSERT');
  update public.transactions set voided_at = now() - interval '30 days' where id = purchase;
  assert (select voided_at = statement_timestamp() from public.transactions where id = purchase);
  assert (select balance_minor from public.accounts) = 10000;
  begin
    update public.transactions set voided_at = null, amount_minor = -10 where id = purchase;
    raise exception 'Edit during restore succeeded';
  exception when invalid_parameter_value then null;
  end;
  begin
    update public.transactions set voided_at = now() where id = purchase;
    raise exception 'Retention was reset';
  exception when invalid_parameter_value then null;
  end;
  update public.transactions set voided_at = null where id = purchase and voided_at is not null;
  assert found;
  assert (select count(*) from public.transactions) = 2;
  assert (select note = 'Sınaq əı' and amount_minor = -12001 and voided_at is null
          from public.transactions where id = purchase);
  assert (select balance_minor from public.accounts) = -2001;
  update public.transactions set voided_at = null where id = purchase and voided_at is not null;
  assert not found;
  assert (select balance_minor from public.accounts) = -2001;
  update public.transactions set voided_at = 'now' where id = purchase;
  assert (select balance_minor from public.accounts) = 10000;
  insert into public.transactions (account_id,id,kind,category_code,amount_minor)
    values (a,gen_random_uuid(),'income','bonus',2500);
  insert into public.transactions (account_id,id,kind,target_balance_minor)
    values (a,adjustment,'balance_adjustment',10000);
  assert (select amount_minor from public.transactions where id = adjustment) = -2500;
  begin
    insert into public.transactions (account_id,id,kind,target_balance_minor)
      values (a,gen_random_uuid(),'balance_adjustment',5000),
             (a,gen_random_uuid(),'balance_adjustment',6000);
    raise exception 'Inconsistent multi-row correction applied';
  exception when invalid_parameter_value then null;
  end;
  update public.transactions set amount_minor = 7 where id = adjustment;
  assert not found;
  begin
    insert into public.transactions (account_id,id,kind,target_balance_minor)
      values (a,adjustment,'balance_adjustment',10000);
    raise exception 'Duplicate adjustment accepted';
  exception when unique_violation then null;
  end;
  update public.user_settings set currency_code = 'USD' where user_id = auth.uid();
  -- Same upsert as PUT /me/salary. An edit must not create income or reset preferences.
  insert into public.salaries (user_id, amount_minor, currency_code, payday, repeats_monthly)
    values (auth.uid(), 160000, 'AZN', 10, false)
    on conflict (user_id) do update set amount_minor = excluded.amount_minor,
      currency_code = excluded.currency_code, payday = excluded.payday,
      repeats_monthly = excluded.repeats_monthly;
  assert (select count(*) from public.accounts) = 1;
  assert (select count(*) from public.transactions where voided_at is null) = 3;
  assert (select currency_code from public.user_settings) = 'USD';
  assert (select balance_minor from public.accounts) = 10000;
  assert (select sum(amount_minor) from public.transactions where voided_at is null) = 10000;
end;
$test$;

select set_config('request.jwt.claim.sub', current_setting('test.bob'), true);
do $test$
begin
  assert not exists (select 1 from public.transactions);
  update public.transactions set voided_at = 'now';
  assert not found;
  update public.transactions set voided_at = null where voided_at is not null;
  assert not found;
  assert (select balance_minor from public.accounts) = 0;
  assert (select currency_code from public.user_settings) = 'TRY';
  insert into public.transactions (account_id,id,kind,amount_minor)
    values (current_setting('test.bob_account')::uuid,gen_random_uuid(),'opening_balance',0);
  insert into public.transactions (account_id,id,kind,target_balance_minor)
    values (current_setting('test.bob_account')::uuid,gen_random_uuid(),'balance_adjustment',1234);
  assert (select balance_minor from public.accounts) = 1234;
  assert (select amount_minor from public.transactions where kind = 'balance_adjustment') = 1234;
end;
$test$;

reset role;
-- Only the database owner can seed an already expired row.
select set_config('test.expired', gen_random_uuid()::text, true);
insert into public.transactions (account_id,id,kind,category_code,amount_minor,voided_at)
  values (current_setting('test.bob_account')::uuid, current_setting('test.expired')::uuid,
    'expense','market',-50,statement_timestamp() - interval '169 hours');
set local role authenticated;
do $expiry$
begin
  update public.transactions set voided_at = null where id = current_setting('test.expired')::uuid;
  assert not found;
end;
$expiry$;
reset role;
do $purge$
declare
  stamp timestamptz := (select updated_at from public.accounts where user_id = current_setting('test.bob')::uuid);
begin
  perform finmanage_private.purge_voided_transactions();
  assert not exists (select 1 from public.transactions where id = current_setting('test.expired')::uuid);
  assert (select updated_at = stamp and balance_minor = 1234 from public.accounts
          where user_id = current_setting('test.bob')::uuid);
  assert (select count(*) from public.transactions t join public.accounts a on a.id = t.account_id
          where a.user_id = current_setting('test.alice')::uuid and t.voided_at is not null) = 1;
end;
$purge$;
delete from auth.users where id = current_setting('test.alice')::uuid;
do $test$
begin
  assert not exists (select 1 from public.accounts where user_id = current_setting('test.alice')::uuid);
  assert not exists (select 1 from public.user_settings where user_id = current_setting('test.alice')::uuid);
  assert not exists (select 1 from public.transactions t left join public.accounts a on a.id = t.account_id
                     where a.id is null);
end;
$test$;
rollback;
