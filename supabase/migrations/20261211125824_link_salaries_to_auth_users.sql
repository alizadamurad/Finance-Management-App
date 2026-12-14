do $migration$
begin
  -- Validate the new relationship before detaching salaries from profiles.
  alter table public.salaries
    add constraint salaries_auth_user_id_fkey
    foreign key (user_id) references auth.users (id) on delete cascade;

  alter table public.salaries drop constraint salaries_user_id_fkey;

  drop table public.profiles restrict;
end;
$migration$;
