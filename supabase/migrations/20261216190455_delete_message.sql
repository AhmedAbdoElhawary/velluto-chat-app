-- the row stays, realtime can't filter a real delete by chat
alter table public.messages
  add column deleted_at timestamptz,
  drop constraint messages_content,
  add constraint messages_content check (
    deleted_at is not null or case kind
      when 'text' then body is not null
      when 'system' then body is not null
      when 'location' then latitude is not null and longitude is not null
      when 'contact' then contact_id is not null
      else media_path is not null
    end
  );

-- messages from other people that I deleted for me only
create table public.message_hides (
  user_id uuid not null references public.profiles (id) on delete cascade,
  message_id uuid not null references public.messages (id) on delete cascade,
  primary key (user_id, message_id)
);

create index message_hides_message_id_idx on public.message_hides (message_id);

alter table public.message_hides enable row level security;

create policy "read own" on public.message_hides
  for select to authenticated using (user_id = (select auth.uid()));

revoke all on public.message_hides from anon, authenticated, service_role;
grant select on public.message_hides to authenticated;

-- here and not in each query, so the chat, the search and the stars all skip it
alter policy "read own" on public.messages
  using (
    public.is_chat_member(chat_id)
    and not exists (
      select 1 from public.message_hides h
      where h.message_id = messages.id and h.user_id = (select auth.uid())
    )
  );

-- or an edit could put a text back on a deleted message
alter policy "edit own" on public.messages
  using (sender_id = (select auth.uid()) and kind <> 'system' and deleted_at is null);

alter policy "star own" on public.message_stars
  with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.messages m
      where m.id = message_id and m.kind <> 'system' and m.deleted_at is null
    )
  );

-- mine goes for everyone, one from someone else only for me
create function public.delete_message(message uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  sender uuid;
begin
  select m.sender_id into sender
  from public.messages m
  where m.id = delete_message.message and m.kind <> 'system' and public.is_chat_member(m.chat_id);
  if not found then
    raise exception 'no message to delete' using errcode = 'no_data_found';
  end if;

  if sender = auth.uid() then
    update public.messages m
    set deleted_at = now(), reactions = '{}',
        body = null, media_path = null, latitude = null, longitude = null, contact_id = null
    where m.id = delete_message.message and m.deleted_at is null;
    delete from public.message_stars s where s.message_id = delete_message.message;
  else
    insert into public.message_hides (user_id, message_id)
    values (auth.uid(), delete_message.message)
    on conflict do nothing;
    delete from public.message_stars s
    where s.message_id = delete_message.message and s.user_id = auth.uid();
  end if;
end;
$$;

revoke execute on function public.delete_message(uuid) from public, anon;
grant execute on function public.delete_message(uuid) to authenticated;

create or replace function public.react(message uuid, reaction public.reaction)
returns setof public.messages
language sql
security definer
set search_path = ''
as $$
  update public.messages m
  set reactions = case
    when react.reaction is null then m.reactions - (select auth.uid())::text
    else m.reactions || jsonb_build_object((select auth.uid())::text, react.reaction)
  end
  where m.id = react.message and m.deleted_at is null and public.is_chat_member(m.chat_id)
  returning m.*;
$$;

-- a deleted message is never the last one, and never unread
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
    where x.chat_id = c.id and x.deleted_at is null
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
  ) u
  order by m.created_at desc;
$$;
