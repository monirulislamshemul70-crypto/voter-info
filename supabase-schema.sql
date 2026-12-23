-- VOTER.INFO Supabase schema
-- Run in Supabase SQL Editor. Review policies before production use.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'candidate' check (role in ('admin','candidate','employee')),
  status text not null default 'pending' check (status in ('pending','active','suspended')),
  created_at timestamptz not null default now()
);
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text default '',
  status text not null default 'open' check (status in ('open','in_progress','completed','archived')),
  created_at timestamptz not null default now()
);
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  assigned_to uuid references public.profiles(id) on delete set null,
  title text not null,
  details text default '',
  status text not null default 'todo' check (status in ('todo','doing','done')),
  due_date date,
  created_at timestamptz not null default now()
);
create table if not exists public.service_requests (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  service_type text not null,
  details text not null,
  status text not null default 'submitted' check (status in ('submitted','reviewing','in_progress','completed','rejected')),
  created_at timestamptz not null default now()
);
create table if not exists public.expense_records (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  description text not null,
  amount numeric(12,2) not null check (amount >= 0),
  spent_on date not null default current_date,
  receipt_path text,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.tasks enable row level security;
alter table public.service_requests enable row level security;
alter table public.expense_records enable row level security;

create or replace function public.current_role()
returns text language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() and status = 'active' $$;

create policy "profiles self or admin read" on public.profiles for select
using (id = auth.uid() or public.current_role() = 'admin');
create policy "profiles self insert pending only" on public.profiles for insert
with check (id = auth.uid() and role in ('candidate','employee') and status = 'pending');
create policy "admin updates profiles" on public.profiles for update
using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

create policy "projects owner or admin read" on public.projects for select
using (owner_id = auth.uid() or public.current_role() = 'admin');
create policy "candidate creates own project" on public.projects for insert
with check (owner_id = auth.uid() and public.current_role() = 'candidate');
create policy "owner or admin updates projects" on public.projects for update
using (owner_id = auth.uid() or public.current_role() = 'admin')
with check (owner_id = auth.uid() or public.current_role() = 'admin');

create policy "tasks assigned or admin or project owner read" on public.tasks for select
using (assigned_to = auth.uid() or public.current_role() = 'admin' or exists
(select 1 from public.projects p where p.id = project_id and p.owner_id = auth.uid()));
create policy "admin or project owner manages tasks" on public.tasks for all
using (public.current_role() = 'admin' or exists
(select 1 from public.projects p where p.id = project_id and p.owner_id = auth.uid()))
with check (public.current_role() = 'admin' or exists
(select 1 from public.projects p where p.id = project_id and p.owner_id = auth.uid()));

create policy "requester or admin reads requests" on public.service_requests for select
using (requester_id = auth.uid() or public.current_role() = 'admin');
create policy "active user submits request" on public.service_requests for insert
with check (requester_id = auth.uid() and public.current_role() in ('candidate','employee'));
create policy "admin manages requests" on public.service_requests for update
using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

create policy "expense owner or admin reads" on public.expense_records for select
using (owner_id = auth.uid() or public.current_role() = 'admin');
create policy "candidate records own expenses" on public.expense_records for insert
with check (owner_id = auth.uid() and public.current_role() = 'candidate');
create policy "owner or admin manages expenses" on public.expense_records for update
using (owner_id = auth.uid() or public.current_role() = 'admin')
with check (owner_id = auth.uid() or public.current_role() = 'admin');

-- IMPORTANT: create the first admin manually after verifying your own account:
-- 1) Sign up through the site.
-- 2) In Supabase SQL Editor, find your auth user UUID.
-- 3) As database owner, update that user's profile role='admin', status='active'.
-- Never expose a service_role key in browser JavaScript.
