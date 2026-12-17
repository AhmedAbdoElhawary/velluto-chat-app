-- the messages are copied, so the report still reads after they are deleted
create table public.user_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid references public.profiles (id) on delete set null,
  reported_id uuid references public.profiles (id) on delete set null,
  username text not null,
  messages jsonb not null,
  created_at timestamptz not null default now(),
  unique (reporter_id, reported_id)
);

create index user_reports_reported_id_idx on public.user_reports (reported_id);

-- no policy on purpose, reports are read in the dashboard only
alter table public.user_reports enable row level security;
revoke all on public.user_reports from anon, authenticated, service_role;

create function public.report_user(person uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.user_reports (reporter_id, reported_id, username, messages)
  select auth.uid(), p.id, p.username, coalesce(last.messages, '[]')
  from public.profiles p
  cross join lateral (
    select jsonb_agg(to_jsonb(x) order by x.created_at) as messages
    from (
      select m.id, m.chat_id, m.kind, m.body, m.media_path, m.created_at
      from public.messages m
      join public.chat_members me on me.chat_id = m.chat_id and me.user_id = auth.uid()
      where m.sender_id = p.id and m.kind <> 'system' and m.deleted_at is null
      order by m.created_at desc
      limit 5
    ) x
  ) last
  where p.id = report_user.person and p.id <> auth.uid()
  -- a second report keeps the newest messages
  on conflict (reporter_id, reported_id) do update
    set messages = excluded.messages, username = excluded.username, created_at = now();
  if not found then
    raise exception 'no one to report' using errcode = 'no_data_found';
  end if;
end;
$$;

revoke execute on function public.report_user(uuid) from public, anon;

grant execute on function public.report_user(uuid) to authenticated;
