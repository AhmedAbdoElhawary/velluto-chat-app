create type public.reaction as enum ('heart', 'thumbsUp', 'smile', 'flame', 'exclamation', 'question');

-- one reaction per member: {"<user id>": "heart"}
alter table public.messages
  add column reactions jsonb not null default '{}';

-- or realtime drops a long body from the row when only the reactions change
alter table public.messages replica identity full;

-- a reaction isn't an edit, so it must not move updated_at
drop trigger messages_updated_at on public.messages;
create trigger messages_updated_at
before update of body on public.messages
for each row execute function public.set_updated_at();

-- or the sender could insert a message with reactions from other people on it
alter policy "send own" on public.messages
  with check (
    sender_id = (select auth.uid())
    and kind <> 'system'
    and reactions = '{}'
    and public.is_chat_member(chat_id)
  );

-- members can only update their own messages, so this only ever moves their own reaction
create function public.react(message uuid, reaction public.reaction)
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
  where m.id = react.message and public.is_chat_member(m.chat_id)
  returning m.*;
$$;

revoke execute on function public.react(uuid, public.reaction) from public, anon;
grant execute on function public.react(uuid, public.reaction) to authenticated;
