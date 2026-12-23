-- Disposable database only. No clock change or real users required.
begin;
set local plpgsql.check_asserts = on;
do $test$
declare
  today date := (statement_timestamp() at time zone 'Asia/Baku')::date;
  uid uuid := gen_random_uuid();
  a uuid;
  d uuid := gen_random_uuid();
  paused uuid := gen_random_uuid();
  weekly uuid := gen_random_uuid();
  t uuid;
  n int;
begin
  assert finmanage_private.next_renewal('2026-01-31','monthly',31) = date '2026-02-28';
  assert finmanage_private.next_renewal('2026-02-28','monthly',31) = date '2026-03-31';
  assert finmanage_private.next_renewal('2026-12-31','monthly',31) = date '2027-01-31';
  assert finmanage_private.next_renewal('2026-12-15','monthly',5) = date '2027-01-05';
  assert finmanage_private.next_renewal('2027-02-28','yearly',29,'2024-02-29') = date '2028-02-29';
  assert finmanage_private.next_renewal('2026-11-30','quarterly',30,'2026-11-30') = date '2027-02-28';
  assert finmanage_private.next_renewal('2027-02-28','quarterly',30,'2026-11-30') = date '2027-05-30';
  assert finmanage_private.next_renewal('2026-12-31','weekly',30,'2026-12-30') = date '2027-01-06';
  assert finmanage_private.next_renewal('2026-12-12','weekly',30,'2026-12-30') = date '2026-12-30';
  assert not has_function_privilege('authenticated','finmanage_private.post_due_entries()','execute');
  assert not has_column_privilege('authenticated','public.salaries','next_due_on','update');
  assert not has_column_privilege('authenticated','public.transactions','scheduled_on','insert');
  assert not has_column_privilege('authenticated','public.subscriptions','next_due_on','update');

  insert into auth.users(id) values(uid);
  perform set_config('request.jwt.claim.sub',uid::text,true);
  set local role authenticated;
  a := public.setup_finance(gen_random_uuid(),100000,'AZN',extract(day from today)::smallint,true,10000);
  insert into public.subscriptions(account_id,id,name,amount_minor,cycle,category,renew_day)
    values (a,d,'Musiqi',1299,'monthly','digital',31),(a,paused,'Paused',2000,'monthly','bill',1);
  update public.subscriptions set active=false where id=paused;
  insert into public.subscriptions(account_id,id,name,amount_minor,cycle,category,renew_day,anchor_date)
    values(a,weekly,'Weekly',250,'weekly','sport',extract(day from today),today);
  assert (select next_due_on > today from public.salaries where user_id=uid);
  assert (select next_due_on = today+7 from public.subscriptions where id=weekly);
  assert (select next_due_on is null from public.subscriptions where id=paused);
  reset role;
  perform set_config('request.jwt.claim.sub','',true);
  assert finmanage_private.post_due_entries()=0;
  update public.salaries set next_due_on=today where user_id=uid;
  update public.subscriptions set next_due_on=today where id=d;
  assert finmanage_private.post_due_entries()=2;
  assert finmanage_private.post_due_entries()=0;
  assert (select balance_minor=108701 from public.accounts where id=a);
  assert (select count(*)=2 from public.transactions where account_id=a and scheduled_on=today
    and occurred_at=today::timestamp at time zone 'Asia/Baku');
  -- Simulate a stale cursor after a retry. Both billing keys must still be unique.
  update public.salaries set next_due_on=today where user_id=uid;
  update public.subscriptions set next_due_on=today where id=d;
  assert finmanage_private.post_due_entries()=0;
  assert (select balance_minor=108701 from public.accounts where id=a);
  select id into strict t from public.transactions where account_id=a and subscription_id=d;
  perform set_config('request.jwt.claim.sub',uid::text,true);
  set local role authenticated;
  update public.transactions set voided_at=now() where id=t;
  assert (select balance_minor=110000 from public.accounts where id=a);
  update public.transactions set voided_at=null where id=t;
  assert (select balance_minor=108701 from public.accounts where id=a);
  update public.salaries set repeats_monthly=false where user_id=uid;
  assert (select next_due_on is null from public.salaries where user_id=uid);
  insert into public.salaries(user_id,amount_minor,currency_code,payday,repeats_monthly)
    values(uid,200000,'AZN',31,true)
    on conflict(user_id) do update set user_id=excluded.user_id,amount_minor=excluded.amount_minor,
      currency_code=excluded.currency_code,payday=excluded.payday,repeats_monthly=excluded.repeats_monthly;
  assert (select next_due_on >= (date_trunc('month',today::timestamp)+interval '1 month')::date
    from public.salaries where user_id=uid);
  update public.subscriptions set active=true where id=paused;
  assert (select next_due_on>today from public.subscriptions where id=paused);
  delete from public.subscriptions where id=d;
  assert exists (select 1 from public.transactions where id=t);
  reset role;
  perform set_config('request.jwt.claim.sub','',true);
  update public.subscriptions set anchor_date=today-14,renew_day=extract(day from today-14) where id=weekly;
  update public.subscriptions set next_due_on=today-14 where id=weekly;
  for n in 1..3 loop
    assert finmanage_private.post_due_entries()=1;
  end loop;
  assert finmanage_private.post_due_entries()=0;
  assert (select balance_minor=107951 from public.accounts where id=a);
  assert (select count(*)=3 from public.transactions where account_id=a and subscription_id=weekly);
  assert (select next_due_on=today+7 from public.subscriptions where id=weekly);
  assert (select balance_minor=(select sum(amount_minor) from public.transactions where account_id=a and voided_at is null)
    from public.accounts where id=a);
end $test$;
rollback;
