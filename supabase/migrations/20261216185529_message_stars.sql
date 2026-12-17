create table public.message_stars (
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  message_id uuid not null references public.messages (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, message_id)
);

create index message_stars_message_id_idx on public.message_stars (message_id);

alter table public.message_stars enable row level security;

create policy "read own" on public.message_stars
  for select to authenticated using (user_id = (select auth.uid()));
-- the messages policy runs inside exists, so only a message I can read can be starred
create policy "star own" on public.message_stars
  for insert to authenticated with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.messages m where m.id = message_id and m.kind <> 'system'
    )
  );
create policy "unstar own" on public.message_stars
  for delete to authenticated using (user_id = (select auth.uid()));

revoke all on public.message_stars from anon, authenticated, service_role;
grant select, insert, delete on public.message_stars to authenticated;

-- same columns as search_messages, the last starred comes first
create function public.starred_messages()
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
  from public.message_stars s
  join public.messages m on m.id = s.message_id
  join public.my_chats() c on c.id = m.chat_id
  join public.profiles p on p.id = m.sender_id
  order by s.created_at desc;
$$;

revoke execute on function public.starred_messages() from public, anon;
grant execute on function public.starred_messages() to authenticated;
