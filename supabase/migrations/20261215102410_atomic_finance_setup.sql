-- First-time setup only. A retry with the same ID cannot duplicate the opening.
create function public.setup_finance(
  p_id uuid, p_amount_minor bigint, p_currency_code text, p_payday smallint,
  p_repeats_monthly boolean, p_opening_minor bigint
) returns uuid language plpgsql security invoker set search_path = '' as $$
declare
  owner_id uuid := auth.uid();
  account uuid;
begin
  if owner_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  insert into public.salaries (user_id, amount_minor, currency_code, payday, repeats_monthly)
    values (owner_id, p_amount_minor, p_currency_code, p_payday, p_repeats_monthly)
    on conflict (user_id) do nothing;
  if not found then
    select a.id into account from public.accounts a
      join public.transactions t on t.account_id = a.id
      join public.salaries s on s.user_id = a.user_id
      where a.user_id = owner_id and t.id = p_id and t.kind = 'opening_balance'
        and t.amount_minor = p_opening_minor and s.amount_minor = p_amount_minor
        and s.currency_code = p_currency_code and s.payday = p_payday
        and s.repeats_monthly = p_repeats_monthly;
    if account is null then
      raise exception 'Account already set up' using errcode = '23505';
    end if;
    return account;
  end if;

  select id into strict account from public.accounts where user_id = owner_id;
  insert into public.transactions (account_id, id, kind, amount_minor)
    values (account, p_id, 'opening_balance', p_opening_minor);
  return account;
end;
$$;

revoke all on function public.setup_finance(uuid,bigint,text,smallint,boolean,bigint)
  from public, anon;
grant execute on function public.setup_finance(uuid,bigint,text,smallint,boolean,bigint)
  to authenticated;
