-- the chat is in the key too, so a reply can't point at a message from another chat
alter table public.messages
  add constraint messages_id_chat_id_key unique (id, chat_id),
  add column reply_to uuid,
  add constraint messages_reply_to_fkey foreign key (reply_to, chat_id)
    references public.messages (id, chat_id) on delete set null (reply_to);

create index messages_reply_to_idx on public.messages (reply_to);

-- select "quoted" with a message to get the one it replies to, it may be older than the loaded page
create function public.quoted(message public.messages)
returns setof public.messages
rows 1
language sql
stable
set search_path = ''
as $$
  select * from public.messages m where m.id = message.reply_to;
$$;

revoke execute on function public.quoted(public.messages) from public, anon;
grant execute on function public.quoted(public.messages) to authenticated;
