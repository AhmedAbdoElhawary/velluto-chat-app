create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique check (username ~ '^[a-z0-9_]{3,20}$'),
  name text not null,
  about text,
  avatar_path text
);

create table public.chats (
  id uuid primary key default gen_random_uuid(),
  kind text not null default 'direct' check (kind in ('direct', 'group')),
  title text,
  created_at timestamptz not null default now()
);

create table public.chat_members (
  chat_id uuid not null references public.chats (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  primary key (chat_id, user_id)
);

create index chat_members_user_id_idx on public.chat_members (user_id);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  chat_id uuid not null references public.chats (id) on delete cascade,
  sender_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  body text check (length(trim(body)) >= 1 and length(trim(body)) <= 4000),
  created_at timestamptz not null default now(),
  kind text not null default 'text'
    check (kind in ('text', 'image', 'video', 'voice', 'gif', 'file', 'location', 'contact', 'system')),
  media_path text,
  latitude double precision,
  longitude double precision,
  contact_id uuid references public.profiles (id) on delete cascade,
  updated_at timestamptz,
  constraint messages_content check (
    case kind
      when 'text' then body is not null
      when 'system' then body is not null
      when 'location' then latitude is not null and longitude is not null
      when 'contact' then contact_id is not null
      else media_path is not null
    end
  )
);

create index messages_chat_id_created_at_idx on public.messages (chat_id, created_at desc);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger messages_updated_at
before update on public.messages
for each row execute function public.set_updated_at();

-- security definer, or the chat_members policy would call itself forever
create function public.is_chat_member(chat uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.chat_members
    where chat_id = chat and user_id = (select auth.uid())
  );
$$;

create function public.open_direct_chat(other uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  chat uuid;
begin
  if other = auth.uid() then
    raise exception 'cannot chat with yourself';
  end if;
  select m1.chat_id into chat
  from public.chat_members m1
  join public.chat_members m2 on m2.chat_id = m1.chat_id
  join public.chats c on c.id = m1.chat_id
  where c.kind = 'direct' and m1.user_id = auth.uid() and m2.user_id = other
  limit 1;
  if chat is null then
    insert into public.chats (kind) values ('direct') returning id into chat;
    insert into public.chat_members (chat_id, user_id) values (chat, auth.uid()), (chat, other);
  end if;
  return chat;
end;
$$;

create function public.my_chats()
returns table (
  id uuid, kind text, title text,
  user_id uuid, name text, username text, avatar_path text,
  last_body text, last_kind text, last_sender_id uuid, last_at timestamptz
)
language sql
stable
set search_path = ''
as $$
  select c.id, c.kind, c.title,
         o.id, o.name, o.username, o.avatar_path,
         m.body, m.kind, m.sender_id, m.created_at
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
  order by m.created_at desc;
$$;

revoke execute on function public.is_chat_member(uuid) from public, anon;
revoke execute on function public.open_direct_chat(uuid) from public, anon;

grant execute on function public.is_chat_member(uuid) to authenticated;
grant execute on function public.open_direct_chat(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.chats enable row level security;
alter table public.chat_members enable row level security;
alter table public.messages enable row level security;

create policy "read" on public.profiles
  for select to authenticated using (true);
create policy "insert own" on public.profiles
  for insert to authenticated with check ((select auth.uid()) = id);
create policy "update own" on public.profiles
  for update to authenticated using ((select auth.uid()) = id);

create policy "read own" on public.chats
  for select to authenticated using (public.is_chat_member(id));

create policy "read own" on public.chat_members
  for select to authenticated using (public.is_chat_member(chat_id));

create policy "read own" on public.messages
  for select to authenticated using (public.is_chat_member(chat_id));
create policy "send own" on public.messages
  for insert to authenticated with check (
    sender_id = (select auth.uid())
    and kind <> 'system'
    and public.is_chat_member(chat_id)
  );
create policy "edit own" on public.messages
  for update to authenticated
  using (sender_id = (select auth.uid()))
  with check (sender_id = (select auth.uid()));

-- some supabase projects grant every table to the api roles by default
revoke select, insert, update, delete
  on public.profiles, public.chats, public.chat_members, public.messages
  from anon, authenticated, service_role;

grant select, insert, update on public.profiles to authenticated;
grant select on public.chats, public.chat_members to authenticated;
grant select, insert, update (body) on public.messages to authenticated;

alter publication supabase_realtime add table public.messages;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true), ('media', 'media', false);

-- the first folder is the owner id in avatars, and the chat id in media
create policy "own avatar" on storage.objects
  for all to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "chat members read media" on storage.objects
  for select to authenticated
  using (bucket_id = 'media' and public.is_chat_member(((storage.foldername(name))[1])::uuid));
create policy "chat members upload media" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'media' and public.is_chat_member(((storage.foldername(name))[1])::uuid));
