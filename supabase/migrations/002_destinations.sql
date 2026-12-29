-- Destinations et logements proposés au vote. N'efface et ne modifie aucune donnée existante.
alter table chahut.events add column dest text;
create table chahut.options(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, member_id uuid references chahut.members on delete set null, kind text not null check(kind in('envie','dest','logement')), slug text, title text not null, url text, cents int check(cents between 0 and 5000000), created_at timestamptz not null default clock_timestamp());
create unique index options_ville on chahut.options(event_id,kind,slug) where kind<>'logement';
create table chahut.option_votes(option_id uuid references chahut.options on delete cascade, member_id uuid references chahut.members on delete cascade, primary key(option_id,member_id));
create index on chahut.options(event_id);create index on chahut.options(member_id);create index on chahut.option_votes(member_id);
alter table chahut.options enable row level security;alter table chahut.option_votes enable row level security;

alter function chahut.etat(chahut.events,chahut.members) rename to etat_base;
create function chahut.etat(e chahut.events,m chahut.members) returns jsonb language sql stable set search_path='' as $$
select chahut.etat_base(e,m)||jsonb_build_object('dest',e.dest,'options',coalesce((select jsonb_agg(jsonb_build_object('id',o.id,'by',o.member_id,'kind',o.kind,'slug',o.slug,'title',o.title,'url',o.url,'cents',o.cents,
 'votes',coalesce((select jsonb_agg(v.member_id) from chahut.option_votes v where v.option_id=o.id),'[]')) order by o.created_at,o.id) from chahut.options o where o.event_id=e.id),'[]')) $$;
revoke execute on function chahut.etat(chahut.events,chahut.members) from public;

create function public.ch_opt(p_token text,p_action text,p jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; i uuid; n int; o chahut.options; c int; begin
 select * into m from chahut.members where token_hash=chahut.h(p_token); if m.id is null then raise exception 'Ce lien personnel n''est plus valable.' using hint='token'; end if;
 select * into e from chahut.events where id=m.event_id for update;
 if p_action in('o_pick','o_unpick','o_program') and not m.is_admin then raise exception 'Seule la personne qui organise peut faire ça.'; end if;
 i:=nullif(p->>'id','')::uuid; c:=nullif(p->>'cents','')::int;
 case p_action
 when 'o_dest' then
  if coalesce(p->>'slug','') !~ '^[a-z]{3,20}$' then raise exception 'Destination inconnue.'; end if;
  if (select count(*) from chahut.options where event_id=e.id and kind='dest')>=12 then raise exception '12 destinations maximum. Retires-en une pour en ajouter.'; end if;
  insert into chahut.options(event_id,member_id,kind,slug,title) values(e.id,m.id,'dest',p->>'slug',chahut.txt(p,'title',60)) on conflict do nothing;
  insert into chahut.option_votes select id,m.id from chahut.options where event_id=e.id and kind='dest' and slug=p->>'slug' on conflict do nothing;
  perform chahut.compte('dest_proposee');
 when 'o_envie' then
  if coalesce(p->>'slug','') not in('fete','plage','sport','detente','gastro','train') then raise exception 'Envie inconnue.'; end if;
  insert into chahut.options(event_id,kind,slug,title) values(e.id,'envie',p->>'slug',p->>'slug') on conflict do nothing;
  select id into i from chahut.options where event_id=e.id and kind='envie' and slug=p->>'slug';
  if exists(select 1 from chahut.option_votes where option_id=i and member_id=m.id) then delete from chahut.option_votes where option_id=i and member_id=m.id;
  else insert into chahut.option_votes values(i,m.id); end if;
 when 'o_logement' then
  if coalesce(p->>'url','') !~* '^https?://[^\s"<>]+$' then raise exception 'Colle le lien de l''annonce, il commence par https://'; end if;
  if c is null or c<100 then raise exception 'Indique le prix total du séjour.'; end if;
  if (select count(*) from chahut.options where event_id=e.id and kind='logement')>=30 then raise exception '30 logements maximum.'; end if;
  insert into chahut.options(event_id,member_id,kind,slug,title,url,cents) values(e.id,m.id,'logement',e.dest,chahut.txt(p,'title',80),chahut.txt(p,'url',500),c) returning id into i;
  insert into chahut.option_votes values(i,m.id); perform chahut.compte('logement_propose');
 when 'o_vote' then
  if exists(select 1 from chahut.option_votes where option_id=i and member_id=m.id) then delete from chahut.option_votes where option_id=i and member_id=m.id;
  else insert into chahut.option_votes select id,m.id from chahut.options where id=i and event_id=e.id; end if;
 when 'o_del' then delete from chahut.options where id=i and event_id=e.id and (member_id=m.id or m.is_admin);
 when 'o_prix' then update chahut.options set cents=c where id=i and event_id=e.id and kind='dest';
 when 'o_pick' then
  select * into o from chahut.options where id=i and event_id=e.id and kind='dest'; if o.id is null then raise exception 'Destination inconnue.'; end if;
  update chahut.events set dest=o.slug,city=o.title where id=e.id; perform chahut.compte('dest_choisie');
 when 'o_unpick' then update chahut.events set dest=null,city=null where id=e.id;
 when 'o_program' then
  if jsonb_typeof(p->'steps') is distinct from 'array' or jsonb_array_length(p->'steps') not between 1 and 40 then raise exception 'Programme invalide.'; end if;
  select count(*) into n from chahut.program where event_id=e.id; if n+jsonb_array_length(p->'steps')>100 then raise exception '100 étapes maximum.'; end if;
  insert into chahut.program(event_id,at,title,place) select e.id,(s->>'at')::timestamp,chahut.txt(s,'title',120),chahut.txt(s,'place',160,false) from jsonb_array_elements(p->'steps') s;
  perform chahut.compte('programme_ajoute');
 else raise exception 'Action inconnue'; end case;
 update chahut.events set rev=rev+1,last_seen=now() where id=e.id returning * into e; return chahut.etat(e,m); end $$;
revoke execute on function public.ch_opt(text,text,jsonb) from public,authenticated;
grant execute on function public.ch_opt(text,text,jsonb) to anon;

-- Tâches par défaut tournées vers l'organisation.
create or replace function public.ch_create(p jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; tk text:=chahut.rnd(32); kd text:=coalesce(p->>'kind','evjf'); begin
 perform chahut.limite('create',10);
 if kd not in('evjf','evg','mixte','anniv','autre') then raise exception 'Type de fête inconnu'; end if;
 insert into chahut.events(code,kind,honoree,partner,codename,city,pay_ref,partner_token,souvenir_token)
 values(chahut.rnd(10),kd,chahut.txt(p,'honoree',40),chahut.txt(p,'partner',40,false),coalesce(chahut.txt(p,'codename',40,false),'Opération Moquette'),chahut.txt(p,'city',60,false),chahut.rnd(12),chahut.rnd(24),chahut.rnd(24)) returning * into e;
 insert into chahut.members(event_id,name,token_hash,is_admin) values(e.id,chahut.txt(p,'name',30),chahut.h(tk),true) returning * into m;
 insert into chahut.tasks(event_id,title) select e.id,x from unnest(case when kd='anniv' then array['Occuper la personne fêtée jusqu''à l''heure H','Réserver le lieu','Commander le gâteau'] else array['Réserver le logement ou le resto','Bloquer le week-end de la personne fêtée','Comparer les trajets','Prévoir la playlist'] end) x;
 perform chahut.compte('fete_creee'); return jsonb_build_object('token',tk,'code',e.code); end $$;

create or replace function public.ch_track(p_name text) returns void language plpgsql security definer set search_path='' as $$
begin if p_name in('vue_accueil','vue_evjf','vue_evg','vue_anniv','vue_questions','vue_budget','vue_destinations','clic_creer','clic_pass','partage','erreur_js') then perform chahut.limite('track',300); perform chahut.compte(p_name); end if; end $$;
