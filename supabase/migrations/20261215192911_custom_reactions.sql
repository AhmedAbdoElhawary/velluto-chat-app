drop function public.react(uuid, public.reaction);
drop type public.reaction;

-- a custom reaction is saved by its icon name, so any name is allowed, just not a long one
create domain public.reaction as text check (length(value) between 1 and 64);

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
