-- JG Tips / SPORT ANALYST AI — Fase 6: base de dados central (Supabase/PostgreSQL)
-- Executar no SQL Editor do projeto Supabase do proprietário.
-- Segurança: RLS ativo, só o dono (auth.uid()) lê/insere os seus registos.
-- Imutabilidade: sem políticas UPDATE/DELETE + triggers que bloqueiam alterações.
-- NUNCA usar a chave service_role no frontend. Só URL + chave anon/publishable,
-- introduzidas pelo utilizador no aparelho (nunca neste repositório).

create extension if not exists pgcrypto;

-- ============ Previsões (originais imutáveis) ============
create table if not exists public.jg_predictions (
  owner_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  client_id     text not null,               -- ID único gerado no cliente (jg-…)
  record_key    text not null,               -- chave natural (jogo|mercado|data)
  match         text not null check (char_length(match) between 1 and 300),
  label         text not null check (char_length(label) between 1 and 300),
  market        text not null default '',
  league        text not null default '',
  sport         text not null default 'Futebol',
  prob          double precision not null check (prob >= 0 and prob <= 1),
  odd           double precision check (odd is null or (odd > 1 and odd < 10000)),
  real_odd      boolean not null default false,
  bookmaker     text not null default '',
  source        text not null default '',
  category      text check (category in ('A','B','C')),
  ev            double precision,
  implied       double precision check (implied is null or (implied >= 0 and implied <= 1)),
  no_margin_prob double precision check (no_margin_prob is null or (no_margin_prob >= 0 and no_margin_prob <= 1)),
  model_version text not null,
  match_state   text not null default 'pre-jogo',
  recorded_at   timestamptz not null,
  kickoff       timestamptz not null,
  record_hash   text not null check (record_hash ~ '^[0-9a-f]{16}$'),
  created_at    timestamptz not null default now(),
  primary key (owner_id, client_id),
  unique (owner_id, record_key),
  -- prospetivo: registado antes do apito (tolerância de relógio de 5 min)
  check (recorded_at <= kickoff + interval '5 minutes'),
  -- EV real só com odd real
  check (ev is null or real_odd)
);
create index if not exists jg_predictions_owner_kickoff_idx
  on public.jg_predictions (owner_id, kickoff);

-- ============ Eventos (resultados/fecho) com cadeia de hashes ============
create table if not exists public.jg_events (
  owner_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  prediction_client_id text not null,
  event_type    text not null check (event_type in ('recorded','result','closingOdd')),
  at_utc        timestamptz,
  result        smallint check (result in (0,1)),
  closing_odd   double precision check (closing_odd is null or closing_odd > 1),
  score         text,
  prev_hash     text not null check (prev_hash ~ '^[0-9a-f]{16}$'),
  event_hash    text not null check (event_hash ~ '^[0-9a-f]{16}$'),
  created_at    timestamptz not null default now(),
  primary key (owner_id, event_hash),
  foreign key (owner_id, prediction_client_id)
    references public.jg_predictions (owner_id, client_id) on delete cascade,
  check (event_type <> 'result' or result is not null),
  check (event_type <> 'closingOdd' or closing_odd is not null)
);
create index if not exists jg_events_owner_pred_idx
  on public.jg_events (owner_id, prediction_client_id, created_at);

-- ============ Registo de operações (auditoria) ============
create table if not exists public.jg_audit_log (
  id         bigint generated always as identity primary key,
  owner_id   uuid not null,
  operation  text not null,
  table_name text not null,
  record_ref text not null,
  at_utc     timestamptz not null default now()
);
create index if not exists jg_audit_owner_idx on public.jg_audit_log (owner_id, at_utc);

-- ============ Imutabilidade (triggers) ============
create or replace function public.jg_block_mutation() returns trigger
language plpgsql as $$
begin
  raise exception 'JG Tips: registos prospetivos são imutáveis (% em %)', tg_op, tg_table_name;
end $$;

drop trigger if exists jg_predictions_immutable on public.jg_predictions;
create trigger jg_predictions_immutable
  before update or delete on public.jg_predictions
  for each row execute function public.jg_block_mutation();

drop trigger if exists jg_events_immutable on public.jg_events;
create trigger jg_events_immutable
  before update or delete on public.jg_events
  for each row execute function public.jg_block_mutation();

-- Validação da cadeia: prev_hash tem de ser 'genesis' (16 zeros) ou um evento
-- já existente da mesma previsão do mesmo dono.
create or replace function public.jg_validate_event_chain() returns trigger
language plpgsql as $$
begin
  if new.prev_hash <> '0000000000000000' and not exists (
    select 1 from public.jg_events e
    where e.owner_id = new.owner_id
      and e.prediction_client_id = new.prediction_client_id
      and e.event_hash = new.prev_hash
  ) then
    raise exception 'JG Tips: prev_hash não corresponde a evento anterior da previsão';
  end if;
  return new;
end $$;

drop trigger if exists jg_events_chain on public.jg_events;
create trigger jg_events_chain
  before insert on public.jg_events
  for each row execute function public.jg_validate_event_chain();

-- Auditoria automática de inserções
create or replace function public.jg_audit_insert() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.jg_audit_log (owner_id, operation, table_name, record_ref)
  values (new.owner_id, 'insert', tg_table_name,
          case when tg_table_name = 'jg_predictions' then new.client_id else new.event_hash end);
  return new;
end $$;

drop trigger if exists jg_predictions_audit on public.jg_predictions;
create trigger jg_predictions_audit
  after insert on public.jg_predictions
  for each row execute function public.jg_audit_insert();

drop trigger if exists jg_events_audit on public.jg_events;
create trigger jg_events_audit
  after insert on public.jg_events
  for each row execute function public.jg_audit_insert();

-- ============ Row Level Security ============
alter table public.jg_predictions enable row level security;
alter table public.jg_events      enable row level security;
alter table public.jg_audit_log   enable row level security;

-- Só SELECT e INSERT do próprio dono. Sem UPDATE/DELETE (imutável).
drop policy if exists jg_predictions_select_own on public.jg_predictions;
create policy jg_predictions_select_own on public.jg_predictions
  for select to authenticated using (owner_id = auth.uid());

drop policy if exists jg_predictions_insert_own on public.jg_predictions;
create policy jg_predictions_insert_own on public.jg_predictions
  for insert to authenticated with check (owner_id = auth.uid());

drop policy if exists jg_events_select_own on public.jg_events;
create policy jg_events_select_own on public.jg_events
  for select to authenticated using (owner_id = auth.uid());

drop policy if exists jg_events_insert_own on public.jg_events;
create policy jg_events_insert_own on public.jg_events
  for insert to authenticated with check (owner_id = auth.uid());

drop policy if exists jg_audit_select_own on public.jg_audit_log;
create policy jg_audit_select_own on public.jg_audit_log
  for select to authenticated using (owner_id = auth.uid());
-- Sem política de INSERT em jg_audit_log: só o trigger (security definer) escreve.

-- Revogar acesso anónimo direto às tabelas (a chave anon só serve para Auth;
-- dados exigem sessão autenticada + RLS).
revoke all on public.jg_predictions, public.jg_events, public.jg_audit_log from anon;
grant select, insert on public.jg_predictions, public.jg_events to authenticated;
grant select on public.jg_audit_log to authenticated;
