alter table public.chats add column avatar_path text;

alter table public.chat_members
  add column role text not null default 'member' check (role in ('admin', 'member')),
  add column joined_at timestamptz not null default now();

-- groups made before roles existed: whoever wrote first is the admin
update public.chat_members cm
set role = 'admin'
from (
  select distinct on (m.chat_id) m.chat_id, m.user_id
  from public.chat_members m
  join public.chats c on c.id = m.chat_id and c.kind = 'group'
  left join public.messages x on x.chat_id = m.chat_id and x.sender_id = m.user_id
  order by m.chat_id, x.created_at nulls last, m.user_id
) first
where cm.chat_id = first.chat_id and cm.user_id = first.user_id;

-- or the sender could rewrite "created the group" into anything
alter policy "edit own" on public.messages
  using (sender_id = (select auth.uid()) and kind <> 'system')
  with check (sender_id = (select auth.uid()) and kind <> 'system');

-- a system message is about its sender, its body is one of: created, joined, left
drop function public.create_group(text, uuid[]);

create function public.create_group(title text, avatar_path text, members uuid[])
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  chat uuid;
  others uuid[] := array(select distinct x from unnest(members) x where x <> auth.uid());
begin
  if coalesce(trim(create_group.title), '') = '' or create_group.avatar_path is null
    or cardinality(others) not between 1 and 32
  then
    raise exception 'a group needs a name, a photo and 1 to 32 people' using errcode = 'check_violation';
  end if;
  insert into public.chats (kind, title, avatar_path)
  values ('group', trim(create_group.title), create_group.avatar_path)
  returning id into chat;
  insert into public.chat_members (chat_id, user_id, role) values (chat, auth.uid(), 'admin');
  insert into public.chat_members (chat_id, user_id) select chat, unnest(others);
  insert into public.messages (chat_id, sender_id, kind, body)
  values (chat, auth.uid(), 'system', 'created');
  return chat;
end;
$$;

-- the lock makes two changes to the same group wait for each other
create function public.lock_group_as_admin(chat uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform 1
  from public.chats c
  join public.chat_members m on m.chat_id = c.id
  where c.id = chat and c.kind = 'group' and m.user_id = auth.uid() and m.role = 'admin'
  for update of c;
  if not found then
    raise exception 'only the group admin can do this' using errcode = 'insufficient_privilege';
  end if;
end;
$$;

-- no avatar_path keeps the photo it has
create function public.update_group(chat uuid, title text, avatar_path text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.lock_group_as_admin(chat);
  if coalesce(trim(update_group.title), '') = '' then
    raise exception 'a group needs a name' using errcode = 'check_violation';
  end if;
  update public.chats c
  set title = trim(update_group.title),
      avatar_path = coalesce(update_group.avatar_path, c.avatar_path)
  where c.id = chat;
end;
$$;

create function public.add_group_members(chat uuid, members uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.lock_group_as_admin(chat);
  with added as (
    insert into public.chat_members (chat_id, user_id)
    select chat, x from (select distinct unnest(members) as x) people
    on conflict do nothing
    returning user_id
  )
  insert into public.messages (chat_id, sender_id, kind, body)
  select chat, user_id, 'system', 'joined' from added;
  if (select count(*) from public.chat_members m where m.chat_id = chat) > 33 then
    raise exception 'a group holds 32 people and you' using errcode = 'check_violation';
  end if;
end;
$$;

create function public.leave_group(chat uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform 1 from public.chats c where c.id = chat and c.kind = 'group' for update;
  if not found or not public.is_chat_member(chat) then
    raise exception 'not a member of this group' using errcode = 'insufficient_privilege';
  end if;
  insert into public.messages (chat_id, sender_id, kind, body)
  values (chat, auth.uid(), 'system', 'left');
  delete from public.chat_members m where m.chat_id = chat and m.user_id = auth.uid();
end;
$$;

-- the only admin left, or deleted the account: the oldest member takes over, an empty group goes away
create function public.hand_over_group()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.chat_members m
  set role = 'admin'
  where m.chat_id = old.chat_id
    and m.user_id = (
      select o.user_id from public.chat_members o
      where o.chat_id = old.chat_id
      order by o.joined_at, o.user_id
      limit 1
    );
  if not found then
    delete from public.chats c where c.id = old.chat_id;
  end if;
  return null;
end;
$$;

create trigger chat_members_hand_over_group
after delete on public.chat_members
for each row when (old.role = 'admin') execute function public.hand_over_group();

-- postgres can't add a returned column with create or replace
drop function public.my_chats();

create function public.my_chats()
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

-- my_chats rows, with the found message in place of the last one
create function public.search_messages(query text)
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
  order by m.created_at desc
  limit 50;
$$;

revoke execute on function public.create_group(text, text, uuid[]) from public, anon;
revoke execute on function public.lock_group_as_admin(uuid) from public, anon, authenticated;
revoke execute on function public.hand_over_group() from public, anon, authenticated;
revoke execute on function public.update_group(uuid, text, text) from public, anon;
revoke execute on function public.add_group_members(uuid, uuid[]) from public, anon;
revoke execute on function public.leave_group(uuid) from public, anon;
revoke execute on function public.my_chats() from public, anon;
revoke execute on function public.search_messages(text) from public, anon;

grant execute on function public.create_group(text, text, uuid[]) to authenticated;
grant execute on function public.update_group(uuid, text, text) to authenticated;
grant execute on function public.add_group_members(uuid, uuid[]) to authenticated;
grant execute on function public.leave_group(uuid) to authenticated;
grant execute on function public.my_chats() to authenticated;
grant execute on function public.search_messages(text) to authenticated;
