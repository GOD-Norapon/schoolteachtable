-- =============================================================================
-- Keep-Alive Heartbeat Table
-- วิธีใช้: คัดลอกไฟล์นี้ไปรันใน Supabase Dashboard -> SQL Editor -> Run
-- ใช้สำหรับให้ GitHub Actions / Keep-Alive script เขียน timestamp จริงลง Postgres
-- =============================================================================

create table if not exists public._keep_alive (
  id integer primary key default 1,
  last_poked_at timestamptz not null default now(),
  source text not null default 'manual'
);

insert into public._keep_alive (id, last_poked_at, source)
values (1, now(), 'migration')
on conflict (id) do update
  set last_poked_at = excluded.last_poked_at,
      source = excluded.source;

alter table public._keep_alive enable row level security;

drop policy if exists "Allow keep-alive heartbeat access" on public._keep_alive;
create policy "Allow keep-alive heartbeat access"
  on public._keep_alive
  for all
  to anon, authenticated
  using (id = 1)
  with check (id = 1);
