create table if not exists public.story_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default '無題の作品',
  genre text not null default '',
  status text not null default 'idea' check (status in ('idea','draft','complete')),
  summary text not null default '',
  logline text not null default '',
  plot jsonb not null default '{"premise":"","beginning":"","development":"","climax":"","ending":""}'::jsonb,
  characters text not null default '',
  worldbuilding text not null default '',
  notes text not null default '',
  body text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists story_projects_user_updated_idx
  on public.story_projects (user_id, updated_at desc);

alter table public.story_projects enable row level security;

drop policy if exists "Users can view their own story projects" on public.story_projects;
create policy "Users can view their own story projects"
  on public.story_projects for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own story projects" on public.story_projects;
create policy "Users can create their own story projects"
  on public.story_projects for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own story projects" on public.story_projects;
create policy "Users can update their own story projects"
  on public.story_projects for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own story projects" on public.story_projects;
create policy "Users can delete their own story projects"
  on public.story_projects for delete to authenticated
  using ((select auth.uid()) = user_id);

grant usage on schema public to authenticated;
revoke all privileges on public.story_projects from anon, public;
grant select, insert, update, delete on public.story_projects to authenticated;

create or replace function public.set_story_projects_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_story_projects_updated_at on public.story_projects;
create trigger set_story_projects_updated_at
before update on public.story_projects
for each row execute function public.set_story_projects_updated_at();

-- Four-digit login credentials. Access is restricted to the server-side Edge Function.
create table if not exists public.story_login_credentials (
  login_code text primary key check (login_code ~ '^[0-9]{4}$'),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  pin_salt text not null,
  pin_hash text not null,
  failed_attempts integer not null default 0 check (failed_attempts >= 0),
  locked_until timestamptz,
  created_at timestamptz not null default now()
);
alter table public.story_login_credentials enable row level security;
revoke all privileges on public.story_login_credentials from anon, authenticated, public;
