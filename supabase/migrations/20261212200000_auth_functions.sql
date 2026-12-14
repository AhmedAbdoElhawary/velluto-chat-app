-- where the signed-in account is in sign-up: needs_profile, needs_password or ready
create or replace function public.account_status()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when not exists (select 1 from public.profiles p where p.id = u.id) then 'needs_profile'
    -- an account made with an email code has an empty password, not null
    when coalesce(u.encrypted_password, '') = '' then 'needs_password'
    else 'ready'
  end
  from auth.users u
  where u.id = auth.uid();
$$;

-- sign-up is blocked only when the email already has a verified account with a profile
create or replace function public.email_has_account(email text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    join public.profiles p on p.id = u.id
    where u.email = lower(trim(email_has_account.email))
      and u.email_confirmed_at is not null
  );
$$;

-- a wrong password on sign in may be an unfinished account that never set one
create or replace function public.login_needs_password(login text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    left join public.profiles p on p.id = u.id
    where (
        u.email = lower(trim(login))
        or p.username = lower(ltrim(trim(login), '@'))
      )
      and u.email_confirmed_at is not null
      and coalesce(u.encrypted_password, '') = ''
  );
$$;

-- only the sign-in function calls this, the email must never reach the app
create or replace function public.email_for_username(username text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select u.email
  from public.profiles p
  join auth.users u on u.id = p.id
  where p.username = lower(ltrim(trim(email_for_username.username), '@'));
$$;

-- the profile row goes with it through the foreign key cascade
create or replace function public.delete_account()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from auth.users where id = auth.uid();
$$;

revoke execute on function public.account_status() from public, anon;
revoke execute on function public.email_has_account(text) from public;
revoke execute on function public.login_needs_password(text) from public;
revoke execute on function public.email_for_username(text) from public, anon, authenticated;
revoke execute on function public.delete_account() from public, anon;

grant execute on function public.account_status() to authenticated;
grant execute on function public.email_has_account(text) to anon, authenticated;
grant execute on function public.login_needs_password(text) to anon, authenticated;
grant execute on function public.email_for_username(text) to service_role;
grant execute on function public.delete_account() to authenticated;
