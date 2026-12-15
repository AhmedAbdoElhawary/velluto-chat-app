-- messages sent before this column existed count as read
alter table public.chat_members
  add column last_read_at timestamptz not null default now();

-- members can't update chat_members directly, so this only ever moves their own mark
create or replace function public.mark_read(chat uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.chat_members
  set last_read_at = now()
  where chat_id = chat and user_id = (select auth.uid());
$$;

-- postgres can't add a returned column with create or replace
drop function public.my_chats();

create function public.my_chats()
returns table (
  id uuid, kind text, title text,
  user_id uuid, name text, username text, avatar_path text,
  last_body text, last_kind text, last_sender_id uuid, last_at timestamptz,
  unread_count int
)
language sql
stable
set search_path = ''
as $$
  select c.id, c.kind, c.title,
         o.id, o.name, o.username, o.avatar_path,
         m.body, m.kind, m.sender_id, m.created_at,
         u.unread_count
  from public.chats c
  join public.chat_members me
    on me.chat_id = c.id and me.user_id = (select auth.uid())
  join lateral (
    select x.body, x.kind, x.sender_id, x.created_at
    from public.messages x
    where x.chat_id = c.id
    order by x.created_at desc
    limit 1
  ) m on true
  left join lateral (
    select p.id, p.name, p.username, p.avatar_path
    from public.chat_members cm
    join public.profiles p on p.id = cm.user_id
    where cm.chat_id = c.id and cm.user_id <> (select auth.uid())
    limit 1
  ) o on true
  cross join lateral (
    select count(*)::int as unread_count
    from public.messages x
    where x.chat_id = c.id
      and x.created_at > me.last_read_at
      and x.sender_id <> me.user_id
      and x.kind <> 'system'
  ) u
  order by m.created_at desc;
$$;

revoke execute on function public.mark_read(uuid) from public, anon;
revoke execute on function public.my_chats() from public, anon;

grant execute on function public.mark_read(uuid) to authenticated;
grant execute on function public.my_chats() to authenticated;

-- the home badge clears when the chat is read, on this phone or another one
alter publication supabase_realtime add table public.chat_members;
