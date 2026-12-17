-- Read-only post-deployment checks. Aggregates only, no user data in the output.
select
  (select count(*) from public.salaries s
    left join public.accounts a on a.user_id = s.user_id
    left join public.user_settings u on u.user_id = s.user_id
    where a.id is null or u.user_id is null) as missing_setup,
  (select count(*) from public.accounts a
    left join (
      select account_id, sum(amount_minor) as total from public.transactions
      where voided_at is null group by account_id
    ) t on t.account_id = a.id
    where a.balance_minor <> coalesce(t.total, 0)) as inconsistent_balances,
  (select count(*) from public.categories where direction = 'expense') as expense_categories,
  (select count(*) from public.categories where direction = 'income') as income_categories,
  (select count(*) from pg_tables where schemaname = 'public' and rowsecurity
    and tablename in ('accounts','user_settings','categories','transactions','savings_goals','debts')) as protected_tables,
  has_column_privilege('authenticated','public.savings_goals','saved_minor','UPDATE') as direct_goal_edit,
  has_column_privilege('authenticated','public.debts','paid_minor','UPDATE') as direct_debt_edit,
  has_column_privilege('authenticated','public.accounts','balance_minor','UPDATE') as direct_balance_edit,
  has_table_privilege('anon','public.transactions','SELECT') as anonymous_history,
  (select count(*) from cron.job where jobname = 'finmanage-purge-voided-transactions'
    and active and schedule = '0 23 * * *') as cleanup_jobs,
  (select count(*) from pg_proc where pronamespace = 'finmanage_private'::regnamespace
    and has_function_privilege('authenticated',oid,'execute')) as exposed_triggers;
