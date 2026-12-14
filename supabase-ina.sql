-- =========================================================
-- Portal Social Media · INA · instalação completa do banco
-- Projeto Supabase NOVO, só da INA (separado do da Naves).
-- Rode uma vez em: Supabase → SQL Editor → New query → cole tudo → Run.
--
-- Pessoas e papéis
--   Ivaldo  · aprovador      · único que marca "Aprovado"
--   David   · revisor        · comenta e aprova pautas (vão para o design)
--   Andrés  · revisor        · comenta e aprova pautas (vão para o design)
--   Beatriz · revisora final · aprova pautas e é a única que libera o criativo para o Ivaldo
--   André   · designer       · link ?design= (código fica em config.js)
--
-- Antes de rodar, troque se quiser:
--   COLE_AQUI_O_LINK_DO_PORTAL      → endereço do portal na Vercel (ex.: https://ina-portal.vercel.app)
--   COLE_AQUI_A_URL_DO_WEBHOOK...   → webhooks do Google Chat (pode deixar e preencher depois)
--   CODIGO_CHAT_...                 → números do Google Chat para @menções (pode deixar e preencher depois)
-- =========================================================

create extension if not exists pg_net;
create extension if not exists pgcrypto with schema extensions;

-- ---------- 1. tabelas do portal ----------
create table if not exists post_status (
  client_slug text not null, post_key text not null, status text,
  updated_at timestamptz default now(), primary key (client_slug, post_key)
);
create table if not exists post_comments (
  id bigint generated always as identity primary key,
  client_slug text not null, post_key text not null, comment_text text not null,
  created_at timestamptz default now(), autor_hash text, edited_at timestamptz
);
create table if not exists post_fields (
  client_slug text not null, post_key text not null, field_name text not null, field_value text,
  updated_at timestamptz default now(), primary key (client_slug, post_key, field_name)
);
create table if not exists pendencias (
  id bigint generated always as identity primary key,
  client_slug text not null, titulo text not null, descricao text default '',
  responsavel text not null default 'social', prazo date, prioridade text not null default 'media',
  post_key text, feito boolean not null default false, feito_em timestamptz,
  criado_por text, criado_em timestamptz default now(), atualizado_em timestamptz default now()
);
create index if not exists pendencias_slug on pendencias (client_slug);

alter table post_status   enable row level security;
alter table post_comments enable row level security;
alter table post_fields   enable row level security;
alter table pendencias    enable row level security;

create policy "portal le status"       on post_status   for select using (true);
create policy "portal grava status"    on post_status   for insert with check (true);
create policy "portal atualiza status" on post_status   for update using (true);
create policy "portal le comentarios"    on post_comments for select using (true);
create policy "portal grava comentarios" on post_comments for insert with check (true);
create policy "portal le campos"       on post_fields for select using (true);
create policy "portal grava campos"    on post_fields for insert with check (true);
create policy "portal atualiza campos" on post_fields for update using (true);
create policy "portal le pendencias"    on pendencias for select using (true);
create policy "portal cria pendencias"  on pendencias for insert with check (true);
create policy "portal edita pendencias" on pendencias for update using (true);
create policy "portal apaga pendencias" on pendencias for delete using (true);

-- ---------- 2. dados privados (o site não consegue ler) ----------
create table if not exists portal_privado (chave text primary key, valor text);
alter table portal_privado enable row level security;

create table if not exists aviso_log (
  id bigint generated always as identity primary key,
  client_slug text, post_key text, criado_em timestamptz default now()
);
alter table aviso_log enable row level security;

insert into portal_privado (chave, valor) values
  -- links pessoais
  ('aprovador:edcc013bed', 'Ivaldo'),
  ('revisor:1d14f9e866',   'David'),
  ('revisor:44202dc5de',   'Andrés'),
  ('revisor:66a50259b0',   'Beatriz'),
  -- links usados nas mensagens do Chat
  ('portal_link',        'COLE_AQUI_O_LINK_DO_PORTAL/?design=3016c02581'),
  ('portal_link_equipe', 'COLE_AQUI_O_LINK_DO_PORTAL/?de=chat'),
  -- Google Chat: grupo do time de marketing e grupo de aprovação do Ivaldo
  ('gchat_webhook',           'COLE_AQUI_A_URL_DO_WEBHOOK_DO_TIME'),
  ('gchat_webhook_aprovador', 'COLE_AQUI_A_URL_DO_WEBHOOK_DO_IVALDO'),
  -- @menções (número depois de users/ no Google Chat)
  ('mencao:ivaldo',  'CODIGO_CHAT_IVALDO'),
  ('mencao:david',   'CODIGO_CHAT_DAVID'),
  ('mencao:andres',  'CODIGO_CHAT_ANDRES'),
  ('mencao:beatriz', 'CODIGO_CHAT_BEATRIZ'),
  ('mencao:andre',   'CODIGO_CHAT_ANDRE')
on conflict (chave) do update set valor = excluded.valor;

-- ---------- 3. comentários: editar e apagar o próprio ----------
create or replace function editar_comentario(p_id bigint, p_token text, p_texto text)
returns boolean language plpgsql security definer set search_path = public, extensions as $$
declare n int;
begin
  if coalesce(trim(p_texto), '') = '' then return false; end if;
  update post_comments set comment_text = p_texto, edited_at = now()
   where id = p_id and autor_hash is not null and autor_hash = encode(digest(p_token, 'sha256'), 'hex');
  get diagnostics n = row_count; return n > 0;
end $$;

create or replace function apagar_comentario(p_id bigint, p_token text)
returns boolean language plpgsql security definer set search_path = public, extensions as $$
declare n int;
begin
  delete from post_comments
   where id = p_id and autor_hash is not null and autor_hash = encode(digest(p_token, 'sha256'), 'hex');
  get diagnostics n = row_count; return n > 0;
end $$;

-- ---------- 4. quem é quem ----------
create or replace function quem_aprova(p_codigo text)
returns text language sql security definer set search_path = public as $$
  select valor from portal_privado where chave = 'aprovador:' || p_codigo;
$$;
create or replace function quem_revisa(p_codigo text)
returns text language sql security definer set search_path = public as $$
  select valor from portal_privado where chave = 'revisor:' || p_codigo;
$$;

-- ---------- 5. Google Chat ----------
create or replace function _mencoes(p_quem text[]) returns text
language sql security definer set search_path = public as $$
  select coalesce(string_agg('<users/' || valor || '>', ' ' order by chave), '')
  from portal_privado where chave in (select 'mencao:' || x from unnest(p_quem) as x) and valor ~ '^[0-9]+$';
$$;
revoke execute on function _mencoes(text[]) from public, anon, authenticated;

-- destino: 'time', 'aprovador' ou 'ambos'
create or replace function _avisar_chat(p_slug text, p_log text, p_msg text, p_destino text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare v_url text; v_enviou boolean := false;
begin
  if exists (select 1 from aviso_log where client_slug = p_slug and post_key = p_log and criado_em > now() - interval '2 minutes') then return; end if;
  if p_destino in ('time', 'ambos') then
    select valor into v_url from portal_privado where chave = 'gchat_webhook';
    if v_url like 'https://chat.googleapis.com/%' then
      perform net.http_post(url := v_url, body := jsonb_build_object('text', p_msg), headers := '{"Content-Type": "application/json"}'::jsonb);
      v_enviou := true;
    end if;
  end if;
  if p_destino in ('aprovador', 'ambos') then
    select valor into v_url from portal_privado where chave = 'gchat_webhook_aprovador';
    if v_url like 'https://chat.googleapis.com/%' then
      perform net.http_post(url := v_url, body := jsonb_build_object('text', p_msg), headers := '{"Content-Type": "application/json"}'::jsonb);
      v_enviou := true;
    end if;
  end if;
  if v_enviou then insert into aviso_log (client_slug, post_key) values (p_slug, p_log); end if;
end $$;
revoke execute on function _avisar_chat(text, text, text, text) from public, anon, authenticated;

-- ---------- 6. trava: só o Ivaldo grava "Aprovado" ----------
create or replace function bloquear_aprovado() returns trigger language plpgsql as $$
begin
  if new.status = 'aprovado'
     and (tg_op = 'INSERT' or old.status is distinct from 'aprovado')
     and coalesce(current_setting('portal.aprovacao', true), '') <> 'ok' then
    raise exception 'Somente o Ivaldo pode aprovar';
  end if;
  return new;
end $$;
drop trigger if exists trava_aprovado on post_status;
create trigger trava_aprovado before insert or update on post_status
  for each row execute function bloquear_aprovado();

-- ---------- 7. aprovação do Ivaldo (botão e comentário) → @Beatriz agenda ----------
create or replace function aprovar_status(p_slug text, p_post_key text, p_codigo text, p_titulo text, p_detalhe text)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare v_nome text; v_link text;
begin
  select valor into v_nome from portal_privado where chave = 'aprovador:' || p_codigo;
  if v_nome is null then return 'nao-aprovador'; end if;
  perform set_config('portal.aprovacao', 'ok', true);
  insert into post_status (client_slug, post_key, status, updated_at) values (p_slug, p_post_key, 'aprovado', now())
  on conflict (client_slug, post_key) do update set status = 'aprovado', updated_at = now();
  select valor into v_link from portal_privado where chave = 'portal_link_equipe';
  perform _avisar_chat(p_slug, 'aprov:' || p_post_key,
    '✅ *Aprovado por ' || v_nome || '* · ' || (case when p_post_key like 'pp-%' then 'Pauta' else 'Criativo' end) || ' · INA · pronto para agendar ' || _mencoes(array['beatriz']) || E'\n'
    || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
    || '👉 <' || v_link || '&post=' || p_post_key || '|Abrir o post no portal>', 'time');
  return 'ok:' || v_nome;
end $$;

create or replace function aprovar_por_comentario(p_slug text, p_post_key text, p_codigo text, p_titulo text, p_detalhe text, p_comentario text)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare v_nome text; v_txt text; v_link text;
begin
  select valor into v_nome from portal_privado where chave = 'aprovador:' || p_codigo;
  if v_nome is null then return 'nao-aprovador'; end if;
  v_txt := translate(lower(coalesce(p_comentario, '')), 'áàâãäéèêëíìîïóòôõöúùûüç', 'aaaaaeeeeiiiiooooouuuuc');
  if v_txt !~ '\maprovad[oa]s?\M' then return 'sem-palavra'; end if;
  if v_txt ~ '\mnao\s+(esta\s+|foi\s+|ficou\s+)?aprovad' then return 'negativo'; end if;
  perform set_config('portal.aprovacao', 'ok', true);
  insert into post_status (client_slug, post_key, status, updated_at) values (p_slug, p_post_key, 'aprovado', now())
  on conflict (client_slug, post_key) do update set status = 'aprovado', updated_at = now();
  select valor into v_link from portal_privado where chave = 'portal_link_equipe';
  perform _avisar_chat(p_slug, 'aprov:' || p_post_key,
    '✅ *Aprovado por ' || v_nome || '* · ' || (case when p_post_key like 'pp-%' then 'Pauta' else 'Criativo' end) || ' · INA · pronto para agendar ' || _mencoes(array['beatriz']) || E'\n'
    || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
    || '💬 "' || left(p_comentario, 500) || '"' || E'\n'
    || '👉 <' || v_link || '&post=' || p_post_key || '|Abrir o post no portal>', 'time');
  return 'ok:' || v_nome;
end $$;

-- ---------- 8. revisão interna ----------
-- pauta (pp-...): David, Andrés ou Beatriz comentam "aprovado" → vai para o design (@André)
-- criativo: só a Beatriz libera → vai para o Ivaldo aprovar (@Ivaldo)
create or replace function liberar_para_naves(p_slug text, p_post_key text, p_codigo text, p_titulo text, p_detalhe text, p_comentario text)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare v_nome text; v_txt text; v_link text;
begin
  select valor into v_nome from portal_privado where chave = 'revisor:' || p_codigo;
  if v_nome is null then return 'nao-revisor'; end if;
  if p_post_key not like 'pp-%' and lower(trim(v_nome)) <> 'beatriz' then return 'so-beatriz'; end if;
  v_txt := translate(lower(coalesce(p_comentario, '')), 'áàâãäéèêëíìîïóòôõöúùûüç', 'aaaaaeeeeiiiiooooouuuuc');
  if v_txt !~ '\maprovad[oa]s?\M' then return 'sem-palavra'; end if;
  if v_txt ~ '\mnao\s+(esta\s+|foi\s+|ficou\s+)?aprovad' then return 'negativo'; end if;
  insert into post_fields (client_slug, post_key, field_name, field_value, updated_at)
  values (p_slug, p_post_key, 'liberado_naves', v_nome || '|' || to_char(now() at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'), now())
  on conflict (client_slug, post_key, field_name) do update set field_value = excluded.field_value, updated_at = now();
  select valor into v_link from portal_privado where chave = 'portal_link_equipe';
  if p_post_key like 'pp-%' then
    insert into post_status (client_slug, post_key, status, updated_at) values (p_slug, p_post_key, 'pauta_ok', now())
    on conflict (client_slug, post_key) do update set status = 'pauta_ok', updated_at = now();
    perform _avisar_chat(p_slug, 'libera:' || p_post_key,
      '📝 *Pauta aprovada por ' || v_nome || '* · INA · vai para o design ' || _mencoes(array['andre']) || E'\n'
      || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
      || '💬 "' || left(p_comentario, 500) || '"' || E'\n'
      || '👉 <' || v_link || '&post=' || p_post_key || '|Abrir a pauta no portal>', 'time');
  else
    perform _avisar_chat(p_slug, 'libera:' || p_post_key,
      '🔵 *Pronto para a sua aprovação* · Criativo · INA ' || _mencoes(array['ivaldo']) || E'\n'
      || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
      || '💬 ' || v_nome || ': "' || left(p_comentario, 500) || '"' || E'\n'
      || '👉 <' || v_link || '&post=' || p_post_key || '|Abrir e aprovar>', 'aprovador');
  end if;
  return 'ok:' || v_nome;
end $$;

-- ---------- 9. avisos ao designer e ao time ----------
-- 🟠 🔴 ajuste pedido / não aprovado → @André
create or replace function avisar_designer(p_slug text, p_post_key text, p_titulo text, p_detalhe text, p_autor text, p_comentario text)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare v_status text; v_url text; v_link text; v_msg text;
begin
  select status into v_status from post_status where client_slug = p_slug and post_key = p_post_key;
  if v_status is null or v_status not in ('ajustes', 'reprovado') then return 'status'; end if;
  if coalesce(trim(p_comentario), '') = '' then return 'sem-comentario'; end if;
  if exists (select 1 from aviso_log where client_slug = p_slug and post_key = p_post_key and criado_em > now() - interval '2 minutes') then return 'recente'; end if;
  if (select count(*) from aviso_log where criado_em > now() - interval '1 hour') >= 40 then return 'limite'; end if;
  select valor into v_url  from portal_privado where chave = 'gchat_webhook';
  select valor into v_link from portal_privado where chave = 'portal_link';
  if v_url is null or v_url not like 'https://chat.googleapis.com/%' then return 'sem-webhook'; end if;
  v_msg := (case when v_status = 'ajustes' then '🟠 *Ajuste pedido*' else '🔴 *Não aprovado*' end)
        || ' · ' || (case when p_post_key like 'pp-%' then 'Pauta' else 'Criativo' end) || ' · INA ' || _mencoes(array['andre']) || E'\n'
        || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
        || '💬 ' || coalesce(nullif(left(trim(p_autor), 40), '') || ': ', '') || '"' || left(p_comentario, 800) || '"' || E'\n'
        || '👉 <' || v_link || '&post=' || p_post_key || '|Abrir o post no portal>';
  perform net.http_post(url := v_url, body := jsonb_build_object('text', v_msg), headers := '{"Content-Type": "application/json"}'::jsonb);
  insert into aviso_log (client_slug, post_key) values (p_slug, p_post_key);
  return 'ok';
end $$;

-- 🟢 🔁 arte nova / ajustada → @David @Andrés @Beatriz
create or replace function avisar_arte_nova(p_slug text, p_post_key text, p_titulo text, p_detalhe text, p_qtd int, p_ajuste boolean)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare v_url text; v_link text; v_msg text;
begin
  if not exists (select 1 from post_fields where client_slug = p_slug and post_key = p_post_key
                 and field_name = 'arquivos' and coalesce(trim(field_value), '') <> '') then return 'sem-arte'; end if;
  if exists (select 1 from aviso_log where client_slug = p_slug and post_key = 'arte:' || p_post_key and criado_em > now() - interval '2 minutes') then return 'recente'; end if;
  if (select count(*) from aviso_log where criado_em > now() - interval '1 hour') >= 40 then return 'limite'; end if;
  select valor into v_url  from portal_privado where chave = 'gchat_webhook';
  select valor into v_link from portal_privado where chave = 'portal_link_equipe';
  if v_url is null or v_url not like 'https://chat.googleapis.com/%' then return 'sem-webhook'; end if;
  v_msg := (case when p_ajuste then '🔁 *Arte ajustada para aprovação*' else '🟢 *Arte nova para aprovação*' end) || ' · INA · Aprovação Marketing ' || _mencoes(array['david', 'andres', 'beatriz']) || E'\n'
        || '*' || left(coalesce(p_titulo, ''), 150) || '*' || coalesce(' (' || left(p_detalhe, 60) || ')', '') || E'\n'
        || '🖼 ' || greatest(coalesce(p_qtd, 1), 1) || (case when coalesce(p_qtd, 1) > 1 then ' arquivos' else ' arquivo' end) || E'\n'
        || '👉 <' || v_link || '&post=' || p_post_key || '|Ver e aprovar no portal>';
  perform net.http_post(url := v_url, body := jsonb_build_object('text', v_msg), headers := '{"Content-Type": "application/json"}'::jsonb);
  insert into aviso_log (client_slug, post_key) values (p_slug, 'arte:' || p_post_key);
  return 'ok';
end $$;

-- ---------- 10. permissões do site ----------
grant execute on function editar_comentario(bigint, text, text) to anon, authenticated;
grant execute on function apagar_comentario(bigint, text) to anon, authenticated;
grant execute on function quem_aprova(text) to anon, authenticated;
grant execute on function quem_revisa(text) to anon, authenticated;
grant execute on function aprovar_status(text, text, text, text, text) to anon, authenticated;
grant execute on function aprovar_por_comentario(text, text, text, text, text, text) to anon, authenticated;
grant execute on function liberar_para_naves(text, text, text, text, text, text) to anon, authenticated;
grant execute on function avisar_designer(text, text, text, text, text, text) to anon, authenticated;
grant execute on function avisar_arte_nova(text, text, text, text, int, boolean) to anon, authenticated;
