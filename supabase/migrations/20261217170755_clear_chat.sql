alter table public.chat_members add column cleared_at timestamptz;

-- the system messages stay, or a cleared group has no row on Home to open it from
create function public.can_read(message public.messages)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.chat_members m
    where m.chat_id = message.chat_id and m.user_id = (select auth.uid())
      and (message.kind = 'system' or message.created_at > coalesce(m.cleared_at, '-infinity'))
  );
$$;

-- here and not in each query, so the chat, Home, the search and the stars all skip them
alter policy "read own" on public.messages using (public.can_read(messages));

create function public.clear_chat(chat uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.chat_members
  set cleared_at = now(), last_read_at = now()
  where chat_id = chat and user_id = (select auth.uid());
$$;

revoke execute on function public.can_read(public.messages) from public, anon;
revoke execute on function public.clear_chat(uuid) from public, anon;

grant execute on function public.can_read(public.messages) to authenticated;
grant execute on function public.clear_chat(uuid) to authenticated;
