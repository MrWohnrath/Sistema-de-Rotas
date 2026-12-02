-- Rota Clara: estado compartilhado e lista de usuários autorizados.
-- Execute uma vez no SQL Editor do Supabase com uma conta administradora.

create table if not exists public.rota_clara_members (
  email text primary key check (email = lower(email)),
  created_at timestamptz not null default now()
);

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

-- Adicione aqui o e-mail de cada pessoa autorizada. A pessoa também precisa
-- existir em Authentication > Users (convide-a pelo painel do Supabase).
-- insert into public.rota_clara_members (email)
-- values ('usuario@exemplo.com')
-- on conflict (email) do nothing;

