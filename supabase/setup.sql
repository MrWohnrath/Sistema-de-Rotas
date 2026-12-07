-- Rota Clara: estado compartilhado e lista de usuários autorizados.
-- Execute uma vez no SQL Editor do Supabase com uma conta administradora.

create table if not exists public.rota_clara_members (
  email text primary key check (email = lower(email)),
  username text unique,
  created_at timestamptz not null default now()
);

alter table public.rota_clara_members add column if not exists username text;
create unique index if not exists rota_clara_members_username_key
  on public.rota_clara_members (lower(username)) where username is not null;

create table if not exists public.rota_clara_state (
  id smallint primary key check (id = 1),
  version bigint not null default 1,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.rota_clara_members enable row level security;
alter table public.rota_clara_state enable row level security;

revoke all on table public.rota_clara_members from anon, authenticated;
revoke all on table public.rota_clara_state from anon, authenticated;
grant select, insert, update on table public.rota_clara_state to authenticated;

create or replace function public.rota_clara_is_member()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.rota_clara_members m
    where m.email = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on function public.rota_clara_is_member() from public, anon, authenticated;
grant execute on function public.rota_clara_is_member() to authenticated;

drop policy if exists "Rota Clara members can read shared state" on public.rota_clara_state;
create policy "Rota Clara members can read shared state"
  on public.rota_clara_state for select to authenticated
  using (public.rota_clara_is_member());

drop policy if exists "Rota Clara members can create shared state" on public.rota_clara_state;
create policy "Rota Clara members can create shared state"
  on public.rota_clara_state for insert to authenticated
  with check (public.rota_clara_is_member());

drop policy if exists "Rota Clara members can update shared state" on public.rota_clara_state;
create policy "Rota Clara members can update shared state"
  on public.rota_clara_state for update to authenticated
  using (public.rota_clara_is_member())
  with check (public.rota_clara_is_member());

-- Convide/crie a conta em Authentication > Users e mapeie o usuário de acesso.
-- O e-mail fica somente nesta tabela protegida; não o coloque no HTML público.
-- insert into public.rota_clara_members (email, username)
-- values ('email-da-conta@exemplo.com', 'admin')
-- on conflict (email) do update set username = excluded.username;


-- Rotas geradas e ajustes manuais compartilhados entre os membros.
create table if not exists public.rota_clara_routes (
  id text primary key,
  name text not null,
  payload jsonb not null,
  is_draft boolean not null default true,
  version bigint not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.rota_clara_routes enable row level security;
revoke all on table public.rota_clara_routes from anon;
revoke all on table public.rota_clara_routes from authenticated;
grant select, insert, update, delete on table public.rota_clara_routes to authenticated;

drop policy if exists "Rota Clara members can read routes" on public.rota_clara_routes;
create policy "Rota Clara members can read routes" on public.rota_clara_routes
  for select to authenticated using (public.rota_clara_is_member());
drop policy if exists "Rota Clara members can create routes" on public.rota_clara_routes;
create policy "Rota Clara members can create routes" on public.rota_clara_routes
  for insert to authenticated with check (public.rota_clara_is_member());
drop policy if exists "Rota Clara members can update routes" on public.rota_clara_routes;
create policy "Rota Clara members can update routes" on public.rota_clara_routes
  for update to authenticated using (public.rota_clara_is_member()) with check (public.rota_clara_is_member());
drop policy if exists "Rota Clara members can delete routes" on public.rota_clara_routes;
create policy "Rota Clara members can delete routes" on public.rota_clara_routes
  for delete to authenticated using (public.rota_clara_is_member());

do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='rota_clara_routes') then
    alter publication supabase_realtime add table public.rota_clara_routes;
  end if;
end $$;

