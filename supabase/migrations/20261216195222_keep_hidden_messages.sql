-- the chat selects it with each message, to show "Message deleted" in its place
create function public.is_hidden(message public.messages)
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1 from public.message_hides h
    where h.message_id = message.id and h.user_id = (select auth.uid())
  );
$$;

revoke execute on function public.is_hidden(public.messages) from public, anon;
grant execute on function public.is_hidden(public.messages) to authenticated;

-- a hidden one is read again, so what shows a text has to skip it itself
alter policy "read own" on public.messages
  using (public.is_chat_member(chat_id));

alter policy "star own" on public.message_stars
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.messages m
      where m.id = message_id and m.kind <> 'system'
        and m.deleted_at is null and not public.is_hidden(m)
    )
  );

create or replace function public.quoted(message public.messages)
returns setof public.messages
rows 1
language sql
stable
set search_path = ''
as $$
  select * from public.messages m where m.id = message.reply_to and not public.is_hidden(m);
$$;

create or replace function public.my_chats()
returns table (
  id uuid, kind text, title text,
  user_id uuid, name text, username text, avatar_path text,
  last_body text, last_kind text, last_sender_id uuid, last_sender_name text, last_at timestamptz,
  unread_count int
)
language sql
stable
set search_path = ''
as $$
  select c.id, c.kind, c.title,
         o.id, o.name, o.username,
         case c.kind when 'group' then c.avatar_path else o.avatar_path end,
         m.body, m.kind, m.sender_id, m.sender_name, m.created_at,
         u.unread_count
  from public.chats c
  join public.chat_members me
    on me.chat_id = c.id and me.user_id = (select auth.uid())
  join lateral (
    select x.body, x.kind, x.sender_id, x.created_at,
           -- null when it's me
           case when x.sender_id <> me.user_id then p.name end as sender_name
    from public.messages x
    join public.profiles p on p.id = x.sender_id
    where x.chat_id = c.id and x.deleted_at is null and not public.is_hidden(x)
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
      and x.deleted_at is null
      and not public.is_hidden(x)
  ) u
  order by m.created_at desc;
$$;

create or replace function public.search_messages(query text)
returns table (
  message_id uuid,
  id uuid, kind text, title text,
  user_id uuid, name text, username text, avatar_path text,
  last_body text, last_kind text, last_sender_id uuid, last_sender_name text, last_at timestamptz,
  unread_count int
)
language sql
stable
set search_path = ''
as $$
  select m.id,
         c.id, c.kind, c.title,
         c.user_id, c.name, c.username, c.avatar_path,
         m.body, m.kind, m.sender_id,
         case when m.sender_id <> (select auth.uid()) then p.name end,
         m.created_at,
         0
  from public.my_chats() c
  join public.messages m on m.chat_id = c.id
  join public.profiles p on p.id = m.sender_id
  where m.kind = 'text' and position(lower(query) in lower(m.body)) > 0
    and not public.is_hidden(m)
  order by m.created_at desc
  limit 50;
$$;
