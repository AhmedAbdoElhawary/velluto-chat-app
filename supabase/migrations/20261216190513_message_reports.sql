-- the text is copied, so the report still reads after the message is edited or deleted
create table public.message_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid references public.profiles (id) on delete set null,
  sender_id uuid references public.profiles (id) on delete set null,
  message_id uuid references public.messages (id) on delete set null,
  kind text not null,
  body text,
  media_path text,
  created_at timestamptz not null default now(),
  unique (reporter_id, message_id)
);

create index message_reports_sender_id_idx on public.message_reports (sender_id);
create index message_reports_message_id_idx on public.message_reports (message_id);

-- no policy on purpose, reports are read in the dashboard only
alter table public.message_reports enable row level security;
revoke all on public.message_reports from anon, authenticated, service_role;

create function public.report_message(message uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.message_reports (reporter_id, sender_id, message_id, kind, body, media_path)
  select auth.uid(), m.sender_id, m.id, m.kind, m.body, m.media_path
  from public.messages m
  where m.id = report_message.message
    and m.sender_id <> auth.uid() and m.kind <> 'system' and m.deleted_at is null
    and public.is_chat_member(m.chat_id)
  -- a second report keeps the newest text
  on conflict (reporter_id, message_id) do update
    set body = excluded.body, created_at = now();
  if not found then
    raise exception 'no message to report' using errcode = 'no_data_found';
  end if;
end;
$$;

revoke execute on function public.report_message(uuid) from public, anon;
grant execute on function public.report_message(uuid) to authenticated;
