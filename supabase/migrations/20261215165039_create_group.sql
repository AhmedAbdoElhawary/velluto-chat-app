create function public.create_group(title text, members uuid[])
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  chat uuid;
begin
  insert into public.chats (kind, title) values ('group', create_group.title) returning id into chat;
  -- union drops duplicates, so the creator is added once
  insert into public.chat_members (chat_id, user_id)
  select chat, auth.uid()
  union
  select chat, unnest(members);
  return chat;
end;
$$;

revoke execute on function public.create_group(text, uuid[]) from public, anon;
grant execute on function public.create_group(text, uuid[]) to authenticated;
