-- Disposable database only. Verify real RLS policies and ledger triggers.
begin;
set local plpgsql.check_asserts = on;
select set_config('test.owner',gen_random_uuid()::text,true),
       set_config('test.other',gen_random_uuid()::text,true);
insert into auth.users(id) values (current_setting('test.owner')::uuid),(current_setting('test.other')::uuid);
insert into public.salaries(user_id,amount_minor,currency_code,payday,repeats_monthly)
select id,50000,'AZN',5,false from auth.users where id in
  (current_setting('test.owner')::uuid,current_setting('test.other')::uuid);
select set_config('test.account',id::text,true) from public.accounts where user_id=current_setting('test.owner')::uuid;
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
do $test$
declare
  a uuid := current_setting('test.account')::uuid;
  s uuid := gen_random_uuid();
  balance bigint := (select balance_minor from public.accounts where id=a);
begin
  assert not has_table_privilege('anon','public.subscriptions','select');
  assert not has_column_privilege('authenticated','public.subscriptions','account_id','update');
  insert into public.subscriptions(account_id,id,name,amount_minor,cycle,category,renew_day)
    values(a,s,'Musiqi',1299,'monthly','digital',31);
  assert (select active and amount_minor=1299 from public.subscriptions where id=s);
  begin
    update public.subscriptions set cycle='weekly' where id=s;
    raise exception 'Missing anchor accepted';
  exception when check_violation then null;
  end;
  begin
    update public.subscriptions set amount_minor=0 where id=s;
    raise exception 'Zero amount accepted';
  exception when check_violation then null;
  end;
  update public.subscriptions set active=false where id=s;
  update public.subscriptions set amount_minor=1650,cycle='yearly',anchor_date='2028-02-29',renew_day=29 where id=s;
  assert (select not active and amount_minor=1650 from public.subscriptions where id=s);
  perform set_config('request.jwt.claim.sub',current_setting('test.other'),true);
  assert not exists(select from public.subscriptions where id=s);
  update public.subscriptions set active=true where id=s;
  assert not found;
  delete from public.subscriptions where id=s;
  assert not found;
  begin
    insert into public.subscriptions(account_id,id,name,amount_minor,cycle,category,renew_day)
      values(a,gen_random_uuid(),'Foreign',1299,'monthly','digital',12);
    raise exception 'Cross-account insert accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
  update public.subscriptions set active=true where id=s;
  assert found;
  delete from public.subscriptions where id=s;
  assert found;
  assert not exists(select from public.subscriptions where id=s);
  assert (select balance_minor=balance from public.accounts where id=a);
end $test$;
rollback;
