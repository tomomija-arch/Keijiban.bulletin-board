-- Supabase の SQL Editor に貼り付けて「Run」を押してください（何度実行しても安全です）
create table if not exists public.threads (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  name text not null,
  body text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.threads(id) on delete cascade,
  name text not null,
  body text not null,
  created_at timestamptz not null default now()
);
create index if not exists posts_thread_idx on public.posts(thread_id);

-- 入力チェック：空白だけの入力と長すぎる入力を、データベース側でも拒否する
alter table public.threads drop constraint if exists threads_len;
alter table public.threads add constraint threads_len check (
  char_length(btrim(title)) between 1 and 60 and
  char_length(btrim(name))  between 1 and 20 and
  char_length(btrim(body))  between 1 and 2000 and
  char_length(body) <= 2000);
alter table public.posts drop constraint if exists posts_len;
alter table public.posts add constraint posts_len check (
  char_length(btrim(name)) between 1 and 20 and
  char_length(btrim(body)) between 1 and 2000 and
  char_length(body) <= 2000);

alter table public.threads enable row level security;
alter table public.posts enable row level security;

-- 匿名ユーザーは「読む」と「新規追加」だけ。更新・削除の方針は作らない（=できない）
drop policy if exists "read threads" on public.threads;
drop policy if exists "add threads" on public.threads;
drop policy if exists "read posts" on public.posts;
drop policy if exists "add posts" on public.posts;
create policy "read threads" on public.threads for select to anon using (true);
create policy "add threads" on public.threads for insert to anon with check (true);
create policy "read posts" on public.posts for select to anon using (true);
create policy "add posts" on public.posts for insert to anon with check (true);

-- 権限も最小限に：いったん全部外してから、必要な分だけ付ける
revoke all on public.threads, public.posts from anon, authenticated;
grant usage on schema public to anon;
grant select on public.threads, public.posts to anon;
grant insert (title, name, body) on public.threads to anon;
grant insert (thread_id, name, body) on public.posts to anon;
