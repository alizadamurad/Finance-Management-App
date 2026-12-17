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
  g uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  r uuid := gen_random_uuid();
  tx uuid := gen_random_uuid();
begin
  assert (select daily_limit_minor=0 from public.user_settings);
  update public.user_settings set daily_limit_minor=2045;
  update public.user_settings set currency_code='USD';
  assert (select daily_limit_minor=2045 from public.user_settings);
  begin
    update public.user_settings set daily_limit_minor=-1;
    raise exception 'negative limit accepted';
  exception when check_violation then null; end;
  insert into public.transactions(account_id,id,kind,amount_minor) values(a,gen_random_uuid(),'opening_balance',10000);
  insert into public.savings_goals(account_id,id,title,icon_key,target_minor,saved_minor)
    values(a,g,'Test','phone',2100,100);
  insert into public.debts(account_id,id,title,receivable,total_minor,paid_minor,due_date)
    values(a,d,'Loan',false,5000,500,current_date),(a,r,'Receivable',true,1000,0,current_date);
  assert (select balance_minor=10000 from public.accounts);
  insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
    values (a,tx,'savings_deposit',-2000,g);
  assert (select completed and saved_minor=2100 from public.savings_goals);
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
      values (a,tx,'savings_deposit',-2000,g);
    raise exception 'duplicate';
  exception when unique_violation then null; end;
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
      values (a,gen_random_uuid(),'savings_withdrawal',2101,g);
    raise exception 'overdraw';
  exception when invalid_parameter_value then null; end;
  insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
    values(a,gen_random_uuid(),'savings_withdrawal',125,g);
  assert (select completed and saved_minor=1975 from public.savings_goals);
  insert into public.transactions(account_id,id,kind,amount_minor,debt_id,occurred_at)
    values(a,gen_random_uuid(),'debt_payment',-2000,d,now()-interval '1 month'),
          (a,gen_random_uuid(),'debt_collection',1000,r,now());
  assert (select paid_minor=2500 from public.debts where id=d);
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,debt_id)
      values(a,gen_random_uuid(),'debt_payment',-2501,d);
    raise exception 'overpayment';
  exception when invalid_parameter_value then null; end;
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,debt_id)
      values(a,gen_random_uuid(),'debt_collection',100,d);
    raise exception 'wrong direction';
  exception when invalid_parameter_value then null; end;
  begin
    update public.debts set paid_minor=0;
    raise exception 'direct write';
  exception when insufficient_privilege then null; end;
  update public.transactions set voided_at=now() where id=tx;
  assert not found;
  update public.savings_goals set archived_at=now();
  update public.debts set archived_at=now();
  assert (select balance_minor=7125 from public.accounts);
  assert (select count(*)=5 from public.transactions);
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
      values(a,gen_random_uuid(),'savings_withdrawal',1,g);
    raise exception 'archived goal accepted a transfer';
  exception when invalid_parameter_value then null; end;
  g := gen_random_uuid();
  insert into public.savings_goals(account_id,id,title,icon_key,target_minor)
    values(a,g,'Early completion','trip',20000);
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
      values(a,gen_random_uuid(),'savings_deposit',-7126,g);
    raise exception 'insufficient balance accepted';
  exception when invalid_parameter_value then null; end;
  update public.savings_goals set completed=true where id=g;
  assert (select completed and saved_minor=0 from public.savings_goals where id=g);
  begin
    insert into public.transactions(account_id,id,kind,amount_minor,savings_goal_id)
      values(a,gen_random_uuid(),'savings_deposit',-1,g);
    raise exception 'completed goal accepted a deposit';
  exception when invalid_parameter_value then null; end;
  insert into public.transactions(account_id,id,kind,target_balance_minor)
    values(a,gen_random_uuid(),'balance_adjustment',12000);
  assert (select balance_minor=12000 from public.accounts);
end;
$test$;
select set_config('request.jwt.claim.sub',current_setting('test.other'),true);
do $test$
begin
  assert not exists(select 1 from public.savings_goals);
  assert not exists(select 1 from public.debts);
  assert (select daily_limit_minor=0 from public.user_settings);
  begin
    insert into public.savings_goals(account_id,id,title,icon_key,target_minor)
      values(current_setting('test.account')::uuid,gen_random_uuid(),'Wrong owner','car',5);
    raise exception 'foreign account';
  exception when insufficient_privilege then null; end;
end;
$test$;
reset role;
delete from auth.users where id=current_setting('test.owner')::uuid;
do $$ begin
  assert not exists(select 1 from public.debts where account_id=current_setting('test.account')::uuid);
  assert not exists(select 1 from public.savings_goals where account_id=current_setting('test.account')::uuid);
end; $$;
rollback;
