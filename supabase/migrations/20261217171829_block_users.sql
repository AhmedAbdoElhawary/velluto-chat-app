create table public.blocks (
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, blocked_id),
  check (user_id <> blocked_id)
);

create index blocks_blocked_id_idx on public.blocks (blocked_id);

alter table public.blocks enable row level security;

-- only mine, so nobody can look up who blocked them
create policy "read own" on public.blocks
  for select to authenticated using (user_id = (select auth.uid()));
create policy "block own" on public.blocks
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "unblock own" on public.blocks
  for delete to authenticated using (user_id = (select auth.uid()));

revoke all on public.blocks from anon, authenticated, service_role;
grant select, insert, delete on public.blocks to authenticated;

-- the app filters people by it, so a blocked one and I don't find each other
create function public.is_blocked(profile public.profiles)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.blocks b
    where (b.user_id = (select auth.uid()) and b.blocked_id = profile.id)
      or (b.user_id = profile.id and b.blocked_id = (select auth.uid()))
  );
$$;

-- who blocked this person in a direct chat, a group isn't touched by a block
create function public.blockers(chat uuid, person uuid)
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select b.user_id
  from public.chats c
  join public.chat_members m on m.chat_id = c.id
  join public.blocks b on b.user_id = m.user_id and b.blocked_id = blockers.person
  where c.id = blockers.chat and c.kind = 'direct';
$$;

-- saved with the message, so it stays hidden after an unblock
alter table public.message_hides add column is_blocked boolean not null default false;

create function public.hide_blocked_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.message_hides (user_id, message_id, is_blocked)
  select b, new.id, true from public.blockers(new.chat_id, new.sender_id) b;
  return null;
end;
$$;

create trigger messages_hide_blocked
after insert on public.messages
for each row execute function public.hide_blocked_message();

-- or a blocked person still reaches me by editing an old message or reacting to one
create function public.skip_blocked_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.deleted_at is null
    and exists (select 1 from public.blockers(new.chat_id, (select auth.uid())))
  then
    return old;
  end if;
  return new;
end;
$$;

-- triggers run by name, this one has to be after messages_updated_at
create trigger messages_when_blocked
before update of body, reactions on public.messages
for each row execute function public.skip_blocked_change();

create or replace function public.can_read(message public.messages)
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
  ) and not exists (
    select 1 from public.message_hides h
    where h.message_id = message.id and h.user_id = (select auth.uid()) and h.is_blocked
  );
$$;

-- I can't write to someone I blocked, a forward would skip the Unblock bar
alter policy "send own" on public.messages
  with check (
    sender_id = (select auth.uid())
    and kind <> 'system'
    and reactions = '{}'
    and public.is_chat_member(chat_id)
    and not exists (
      select 1
      from public.chats c
      join public.chat_members m on m.chat_id = c.id
      join public.blocks b on b.blocked_id = m.user_id and b.user_id = (select auth.uid())
      where c.id = messages.chat_id and c.kind = 'direct'
    )
  );

-- one check for both create_group and add_group_members
create function public.skip_blocked_member()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (
    select 1 from public.chats c
    join public.blocks b on b.user_id = new.user_id and b.blocked_id = (select auth.uid())
    where c.id = new.chat_id and c.kind = 'group'
  ) then
    return null;
  end if;
  return new;
end;
$$;

create trigger chat_members_skip_blocked
before insert on public.chat_members
for each row execute function public.skip_blocked_member();

revoke execute on function public.is_blocked(public.profiles) from public, anon;
revoke execute on function public.blockers(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.hide_blocked_message() from public, anon, authenticated;
revoke execute on function public.skip_blocked_change() from public, anon, authenticated;
revoke execute on function public.skip_blocked_member() from public, anon, authenticated;

grant execute on function public.is_blocked(public.profiles) to authenticated;
