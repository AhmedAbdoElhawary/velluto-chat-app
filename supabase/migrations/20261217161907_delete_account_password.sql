-- an open session isn't proof of the owner, the password must be typed in the last 5 minutes
create or replace function public.delete_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from jsonb_array_elements(auth.jwt() -> 'amr') a
    where a ->> 'method' = 'password'
      and to_timestamp((a ->> 'timestamp')::bigint) > now() - interval '5 minutes'
  ) then
    raise exception 'the password is needed again' using errcode = 'insufficient_privilege';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;
