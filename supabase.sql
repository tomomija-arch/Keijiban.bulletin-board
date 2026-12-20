-- Supabase の SQL Editor に貼り付けて「Run」を押してください
create table if not exists public.threads (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 60),
  name text not null check (char_length(name) between 1 and 20),
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.threads(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 20),
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index if not exists posts_thread_idx on public.posts(thread_id);

alter table public.threads enable row level security;
alter table public.posts enable row level security;

-- 誰でも読める・書き込める（編集と削除はできない）
create policy "read threads" on public.threads for select to anon using (true);
create policy "add threads" on public.threads for insert to anon with check (true);
create policy "read posts" on public.posts for select to anon using (true);
create policy "add posts" on public.posts for insert to anon with check (true);

grant usage on schema public to anon;
grant select on public.threads, public.posts to anon;
grant insert (title, name, body) on public.threads to anon;
grant insert (thread_id, name, body) on public.posts to anon;
