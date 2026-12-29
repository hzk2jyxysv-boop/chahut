create schema if not exists chahut;
revoke all on schema chahut from public, anon, authenticated;
create extension if not exists pg_cron;

create table chahut.config(k text primary key, v text not null);
insert into chahut.config values
 ('free_passes_left','50'),('sales_open','false'),
 ('admin_key',encode(extensions.gen_random_bytes(18),'hex')),
 ('webhook_key',encode(extensions.gen_random_bytes(24),'hex'));

create table chahut.events(
 id uuid primary key default gen_random_uuid(),
 code text unique not null, kind text not null check(kind in('evjf','evg','mixte','anniv','autre')),
 honoree text not null, partner text, codename text not null, city text, note text,
 day_start date, day_end date,
 paid boolean not null default false, paid_at timestamptz, order_ref text,
 pay_ref text unique not null, partner_token text unique not null, souvenir_token text unique not null,
 souvenir_open boolean not null default false,
 budget_result jsonb,
 quiz_phase text not null default 'off' check(quiz_phase in('off','bet','reveal','done')), quiz_q uuid,
 rev bigint not null default 1, created_at timestamptz not null default now(), last_seen timestamptz not null default now());
create table chahut.members(
 id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade,
 name text not null, token_hash text unique not null, is_admin boolean not null default false, hue int not null default 0,
 created_at timestamptz not null default clock_timestamp());
create unique index members_nom on chahut.members(event_id, lower(name));
create table chahut.date_options(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, d1 date not null, d2 date not null, unique(event_id,d1,d2));
create table chahut.date_votes(option_id uuid references chahut.date_options on delete cascade, member_id uuid references chahut.members on delete cascade, v smallint not null check(v between 0 and 2), primary key(option_id,member_id));
create table chahut.budgets(event_id uuid references chahut.events on delete cascade, member_id uuid references chahut.members on delete cascade, eur int not null check(eur between 0 and 5000), primary key(event_id,member_id));
create table chahut.ideas(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, member_id uuid references chahut.members on delete set null, title text not null, cents int check(cents between 0 and 1000000), url text, created_at timestamptz not null default clock_timestamp());
create table chahut.idea_votes(idea_id uuid references chahut.ideas on delete cascade, member_id uuid references chahut.members on delete cascade, primary key(idea_id,member_id));
create table chahut.expenses(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, payer uuid not null references chahut.members on delete cascade, created_by uuid references chahut.members on delete set null, label text not null, cents int not null check(cents between 1 and 5000000), created_at timestamptz not null default clock_timestamp());
create table chahut.expense_shares(expense_id uuid references chahut.expenses on delete cascade, member_id uuid references chahut.members on delete cascade, primary key(expense_id,member_id));
create table chahut.settlements(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, a uuid not null references chahut.members on delete cascade, b uuid not null references chahut.members on delete cascade, cents int not null check(cents between 1 and 5000000), created_at timestamptz not null default clock_timestamp());
create table chahut.tasks(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, title text not null, member_id uuid references chahut.members on delete set null, done boolean not null default false, created_at timestamptz not null default clock_timestamp());
create table chahut.program(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, at timestamp not null, title text not null, place text);
create table chahut.questions(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, pos int not null, body text not null, answer text, result boolean);
create table chahut.bets(question_id uuid references chahut.questions on delete cascade, member_id uuid references chahut.members on delete cascade, v boolean not null, primary key(question_id,member_id));
create table chahut.missions(id uuid primary key default gen_random_uuid(), event_id uuid not null references chahut.events on delete cascade, member_id uuid not null references chahut.members on delete cascade, body text not null, done boolean not null default false);
create table chahut.messages(event_id uuid references chahut.events on delete cascade, member_id uuid references chahut.members on delete cascade, body text not null, primary key(event_id,member_id));
create table chahut.metrics(day date not null, name text not null, n bigint not null default 0, primary key(day,name));
create table chahut.feedback(id bigint generated always as identity primary key, body text not null, page text, created_at timestamptz not null default now());
create table chahut.orders(order_id text primary key, pay_ref text, cents int, status text not null, created_at timestamptz not null default now());
create table chahut.hits(k text not null, h timestamptz not null, n int not null default 1, primary key(k,h));
create index on chahut.members(event_id);create index on chahut.ideas(event_id);create index on chahut.expenses(event_id);
create index on chahut.settlements(event_id);create index on chahut.tasks(event_id);create index on chahut.program(event_id);
create index on chahut.questions(event_id);create index on chahut.missions(event_id);create index on chahut.missions(member_id);
create index on chahut.date_votes(member_id);create index on chahut.idea_votes(member_id);create index on chahut.expense_shares(member_id);
create index on chahut.bets(member_id);create index on chahut.budgets(member_id);create index on chahut.messages(member_id);
create index on chahut.expenses(payer);create index on chahut.expenses(created_by);create index on chahut.ideas(member_id);
create index on chahut.settlements(a);create index on chahut.settlements(b);create index on chahut.tasks(member_id);
do $$ declare t text; begin for t in select tablename from pg_tables where schemaname='chahut' loop execute format('alter table chahut.%I enable row level security',t); end loop; end $$;

create function chahut.rnd(n int) returns text language sql volatile set search_path='' as $$ select string_agg(substr('abcdefghjkmnpqrstuvwxyz23456789',(get_byte(b,i)%31)+1,1),'') from (select extensions.gen_random_bytes(n) b) x, generate_series(0,n-1) i $$;
create function chahut.h(t text) returns text language sql immutable set search_path='' as $$ select encode(extensions.digest(t,'sha256'),'hex') $$;
create function chahut.txt(p jsonb,k text,max int,req boolean default true) returns text language plpgsql immutable set search_path='' as $$
declare v text:=nullif(btrim(regexp_replace(coalesce(p->>k,''),'[\u0001-\u0008\u000b-\u001f]','','g')),''); begin
 if v is null and req then raise exception 'Il manque une information : %',k; end if;
 if length(v)>max then raise exception 'Texte trop long (% caractères maximum)',max; end if; return v; end $$;
create function chahut.limite(what text,max int) returns void language plpgsql set search_path='' as $$
declare hd json:=nullif(current_setting('request.headers',true),'')::json; ip text:=coalesce(hd->>'cf-connecting-ip',split_part(hd->>'x-forwarded-for',',',1),'local'); c int; begin
 insert into chahut.hits values(what||':'||chahut.h(ip||current_date::text),date_trunc('hour',now()),1) on conflict(k,h) do update set n=chahut.hits.n+1 returning n into c;
 if c>max then raise exception 'Trop de demandes. Réessaie dans une heure.'; end if; end $$;
create function chahut.compte(nm text) returns void language sql set search_path='' as $$ insert into chahut.metrics values((now() at time zone 'Europe/Paris')::date,nm,1) on conflict(day,name) do update set n=chahut.metrics.n+1 $$;

create function chahut.etat(e chahut.events,m chahut.members) returns jsonb language sql stable set search_path='' as $$
select jsonb_build_object('rev',e.rev,
 'event',jsonb_build_object('kind',e.kind,'honoree',e.honoree,'partner',e.partner,'codename',e.codename,'city',e.city,'note',e.note,'day_start',e.day_start,'day_end',e.day_end,'paid',e.paid,'code',e.code,'souvenir_open',e.souvenir_open,'souvenir_token',case when m.is_admin or e.souvenir_open then e.souvenir_token end,
  'partner_token',case when m.is_admin then e.partner_token end,'pay_ref',e.pay_ref,
  'sales_open',(select v='true' from chahut.config where k='sales_open'),'free_passes',(select v::int from chahut.config where k='free_passes_left')),
 'me',jsonb_build_object('id',m.id,'name',m.name,'admin',m.is_admin),
 'members',(select jsonb_agg(jsonb_build_object('id',x.id,'name',x.name,'admin',x.is_admin,'hue',x.hue) order by x.created_at) from chahut.members x where x.event_id=e.id),
 'dates',coalesce((select jsonb_agg(jsonb_build_object('id',o.id,'d1',o.d1,'d2',o.d2,'votes',coalesce((select jsonb_object_agg(v.member_id,v.v) from chahut.date_votes v where v.option_id=o.id),'{}')) order by o.d1,o.d2) from chahut.date_options o where o.event_id=e.id),'[]'),
 'budget',jsonb_build_object('mine',exists(select 1 from chahut.budgets b where b.event_id=e.id and b.member_id=m.id),'count',(select count(*) from chahut.budgets b where b.event_id=e.id),'result',e.budget_result),
 'ideas',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'by',i.member_id,'title',i.title,'cents',i.cents,'url',i.url,'votes',coalesce((select jsonb_agg(v.member_id) from chahut.idea_votes v where v.idea_id=i.id),'[]')) order by i.created_at) from chahut.ideas i where i.event_id=e.id),'[]'),
 'expenses',coalesce((select jsonb_agg(jsonb_build_object('id',x.id,'payer',x.payer,'by',x.created_by,'label',x.label,'cents',x.cents,'for',(select jsonb_agg(s.member_id order by s.member_id) from chahut.expense_shares s where s.expense_id=x.id)) order by x.created_at) from chahut.expenses x where x.event_id=e.id),'[]'),
 'settlements',coalesce((select jsonb_agg(jsonb_build_object('id',s.id,'a',s.a,'b',s.b,'cents',s.cents) order by s.created_at) from chahut.settlements s where s.event_id=e.id),'[]'),
 'tasks',coalesce((select jsonb_agg(jsonb_build_object('id',t.id,'title',t.title,'member',t.member_id,'done',t.done) order by t.created_at,t.id) from chahut.tasks t where t.event_id=e.id),'[]'),
 'program',coalesce((select jsonb_agg(jsonb_build_object('id',t.id,'at',to_char(t.at,'YYYY-MM-DD"T"HH24:MI'),'title',t.title,'place',t.place) order by t.at) from chahut.program t where t.event_id=e.id),'[]'),
 'quiz',jsonb_build_object('phase',e.quiz_phase,'q',e.quiz_q,'questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'body',q.body,'answered',q.answer is not null,'result',q.result,
    'answer',case when q.result is not null or (q.id=e.quiz_q and e.quiz_phase='reveal') then q.answer end,
    'bets',(select count(*) from chahut.bets b where b.question_id=q.id),'mine',(select b.v from chahut.bets b where b.question_id=q.id and b.member_id=m.id)) order by q.pos) from chahut.questions q where q.event_id=e.id),'[]')),
 'missions',jsonb_build_object('mine',coalesce((select jsonb_agg(jsonb_build_object('id',x.id,'body',x.body,'done',x.done) order by x.id) from chahut.missions x where x.member_id=m.id),'[]'),
    'feed',coalesce((select jsonb_agg(jsonb_build_object('member',x.member_id,'body',x.body)) from chahut.missions x where x.event_id=e.id and x.done),'[]')),
 'scores',coalesce((select jsonb_object_agg(x.id,10*(select count(*) from chahut.bets b join chahut.questions q on q.id=b.question_id where b.member_id=x.id and q.result=b.v)+5*(select count(*) from chahut.missions z where z.member_id=x.id and z.done)) from chahut.members x where x.event_id=e.id),'{}'),
 'message',(select g.body from chahut.messages g where g.event_id=e.id and g.member_id=m.id),
 'messages',(select count(*) from chahut.messages g where g.event_id=e.id)) $$;

create function public.ch_track(p_name text) returns void language plpgsql security definer set search_path='' as $$
begin if p_name in('vue_accueil','vue_evjf','vue_evg','vue_anniv','vue_questions','vue_budget','clic_creer','clic_pass','partage','erreur_js') then perform chahut.limite('track',300); perform chahut.compte(p_name); end if; end $$;

create function public.ch_create(p jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; tk text:=chahut.rnd(32); kd text:=coalesce(p->>'kind','evjf'); begin
 perform chahut.limite('create',10);
 if kd not in('evjf','evg','mixte','anniv','autre') then raise exception 'Type de fête inconnu'; end if;
 insert into chahut.events(code,kind,honoree,partner,codename,city,pay_ref,partner_token,souvenir_token)
 values(chahut.rnd(10),kd,chahut.txt(p,'honoree',40),chahut.txt(p,'partner',40,false),coalesce(chahut.txt(p,'codename',40,false),'Opération Moquette'),chahut.txt(p,'city',60,false),chahut.rnd(12),chahut.rnd(24),chahut.rnd(24)) returning * into e;
 insert into chahut.members(event_id,name,token_hash,is_admin) values(e.id,chahut.txt(p,'name',30),chahut.h(tk),true) returning * into m;
 insert into chahut.tasks(event_id,title) select e.id,x from unnest(case when kd='anniv' then array['Occuper la personne fêtée jusqu''à l''heure H','Réserver le lieu','Commander le gâteau'] else array['Réserver le logement ou le resto','Bloquer le week-end de la personne fêtée','Demander les réponses du quiz','Prévoir la playlist'] end) x;
 perform chahut.compte('fete_creee'); return jsonb_build_object('token',tk,'code',e.code); end $$;

create function public.ch_peek(p_code text) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; begin perform chahut.limite('peek',200); select * into e from chahut.events where code=lower(p_code); if e.id is null then raise exception 'Cette invitation n''existe pas ou a été remplacée.'; end if;
 return jsonb_build_object('codename',e.codename,'honoree',e.honoree,'kind',e.kind,'admin',(select name from chahut.members where event_id=e.id and is_admin order by created_at limit 1),'count',(select count(*) from chahut.members where event_id=e.id)); end $$;

create function public.ch_join(p_code text,p_name text) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; tk text:=chahut.rnd(32); nm text:=chahut.txt(jsonb_build_object('prénom',p_name),'prénom',30); c int; begin
 perform chahut.limite('join',40);
 select * into e from chahut.events where code=lower(p_code) for update; if e.id is null then raise exception 'Cette invitation n''existe pas ou a été remplacée.'; end if;
 select count(*) into c from chahut.members where event_id=e.id; if c>=40 then raise exception 'La fête est complète (40 personnes).'; end if;
 if exists(select 1 from chahut.members where event_id=e.id and lower(name)=lower(nm)) then raise exception 'Ce prénom est déjà pris. Ajoute une initiale, ou demande ton lien personnel à la personne qui organise.'; end if;
 insert into chahut.members(event_id,name,token_hash,hue) values(e.id,nm,chahut.h(tk),c);
 update chahut.events set rev=rev+1,last_seen=now() where id=e.id; perform chahut.compte('invite_arrive');
 if c+1=4 then perform chahut.compte('fete_active'); end if;
 return jsonb_build_object('token',tk); end $$;

create function public.ch_state(p_token text,p_rev bigint default 0) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; begin
 select * into m from chahut.members where token_hash=chahut.h(p_token); if m.id is null then raise exception 'Ce lien personnel n''est plus valable.' using hint='token'; end if;
 select * into e from chahut.events where id=m.event_id; if e.rev=p_rev then return null; end if; return chahut.etat(e,m); end $$;

create function public.ch_do(p_token text,p_action text,p jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; i uuid; n int; ids uuid[]; r jsonb:=null; tk text; q chahut.questions; begin
 select * into m from chahut.members where token_hash=chahut.h(p_token); if m.id is null then raise exception 'Ce lien personnel n''est plus valable.' using hint='token'; end if;
 select * into e from chahut.events where id=m.event_id for update;
 if p_action in('edit_event','new_code','pick_date','del_date','reveal_budget','reset_budget','remove_member','new_link','add_question','del_question','quiz_start','quiz_reveal','quiz_judge','quiz_reset','open_souvenir','delete_event','claim_launch') and not m.is_admin then raise exception 'Seule la personne qui organise peut faire ça.'; end if;
 i:=nullif(p->>'id','')::uuid;
 case p_action
 when 'edit_event' then update chahut.events set honoree=chahut.txt(p,'honoree',40),partner=chahut.txt(p,'partner',40,false),codename=chahut.txt(p,'codename',40),city=chahut.txt(p,'city',60,false),note=chahut.txt(p,'note',600,false) where id=e.id;
 when 'new_code' then update chahut.events set code=chahut.rnd(10) where id=e.id;
 when 'add_date' then
  if (select count(*) from chahut.date_options where event_id=e.id)>=20 then raise exception '20 dates maximum.'; end if;
  if (p->>'d1')::date < current_date-1 then raise exception 'Cette date est déjà passée.'; end if;
  if coalesce(nullif(p->>'d2',''),p->>'d1')::date not between (p->>'d1')::date and (p->>'d1')::date+14 then raise exception 'La fin doit suivre le début, à 14 jours près.'; end if;
  insert into chahut.date_options(event_id,d1,d2) values(e.id,(p->>'d1')::date,coalesce(nullif(p->>'d2',''),p->>'d1')::date) on conflict do nothing;
 when 'del_date' then delete from chahut.date_options where id=i and event_id=e.id;
 when 'vote_date' then insert into chahut.date_votes select o.id,m.id,(p->>'v')::smallint from chahut.date_options o where o.id=i and o.event_id=e.id on conflict(option_id,member_id) do update set v=excluded.v;
 when 'pick_date' then update chahut.events x set day_start=o.d1,day_end=o.d2 from chahut.date_options o where o.id=i and o.event_id=e.id and x.id=e.id;
 when 'set_budget' then
  if e.budget_result is not null then raise exception 'Le budget commun est déjà révélé.'; end if;
  insert into chahut.budgets values(e.id,m.id,(p->>'eur')::int) on conflict(event_id,member_id) do update set eur=excluded.eur;
 when 'reveal_budget' then
  select count(*) into n from chahut.budgets where event_id=e.id; if n<4 then raise exception 'Il faut au moins 4 réponses pour garder le secret de chacun.'; end if;
  if e.budget_result is not null then raise exception 'Le budget commun est déjà révélé.'; end if;
  update chahut.events set budget_result=(select jsonb_build_object('n',n,'all',(min(eur)/10)*10,'most',((percentile_disc(0.25) within group(order by eur))/10)*10) from chahut.budgets where event_id=e.id) where id=e.id;
  delete from chahut.budgets where event_id=e.id;
 when 'reset_budget' then delete from chahut.budgets where event_id=e.id; update chahut.events set budget_result=null where id=e.id;
 when 'add_idea' then
  if (select count(*) from chahut.ideas where event_id=e.id)>=80 then raise exception '80 idées maximum.'; end if;
  if nullif(p->>'url','') is not null and p->>'url' !~* '^https?://[^\s"<>]+$' then raise exception 'Le lien doit commencer par https://'; end if;
  insert into chahut.ideas(event_id,member_id,title,cents,url) values(e.id,m.id,chahut.txt(p,'title',120),nullif(p->>'cents','')::int,chahut.txt(p,'url',500,false)) returning id into i; insert into chahut.idea_votes values(i,m.id);
 when 'vote_idea' then
  if exists(select 1 from chahut.idea_votes where idea_id=i and member_id=m.id) then delete from chahut.idea_votes where idea_id=i and member_id=m.id;
  else insert into chahut.idea_votes select id,m.id from chahut.ideas where id=i and event_id=e.id; end if;
 when 'del_idea' then delete from chahut.ideas where id=i and event_id=e.id and (member_id=m.id or m.is_admin);
 when 'add_expense' then
  if (select count(*) from chahut.expenses where event_id=e.id)>=400 then raise exception '400 dépenses maximum.'; end if;
  select array_agg(x.id) into ids from chahut.members x where x.event_id=e.id and p->'for' ? x.id::text; if ids is null then raise exception 'Choisis au moins une personne.'; end if;
  insert into chahut.expenses(event_id,payer,created_by,label,cents) select e.id,x.id,m.id,chahut.txt(p,'label',80),(p->>'cents')::int from chahut.members x where x.id=(p->>'payer')::uuid and x.event_id=e.id returning id into i;
  if i is null then raise exception 'Personne inconnue.'; end if; insert into chahut.expense_shares select i,unnest(ids);
 when 'del_expense' then delete from chahut.expenses where id=i and event_id=e.id and (created_by=m.id or payer=m.id or m.is_admin);
 when 'settle' then
  if m.id::text not in(p->>'a',p->>'b') and not m.is_admin then raise exception 'Seules les deux personnes concernées peuvent valider ce remboursement.'; end if;
  if p->>'a'=p->>'b' then raise exception 'Remboursement invalide.'; end if;
  insert into chahut.settlements(event_id,a,b,cents) select e.id,x.id,y.id,(p->>'cents')::int from chahut.members x,chahut.members y where x.id=(p->>'a')::uuid and y.id=(p->>'b')::uuid and x.event_id=e.id and y.event_id=e.id;
 when 'unsettle' then delete from chahut.settlements where id=i and event_id=e.id and (m.id in(a,b) or m.is_admin);
 when 'add_task' then
  if (select count(*) from chahut.tasks where event_id=e.id)>=100 then raise exception '100 tâches maximum.'; end if;
  insert into chahut.tasks(event_id,title) values(e.id,chahut.txt(p,'title',120));
 when 'take_task' then update chahut.tasks set member_id=case when member_id=m.id then null else m.id end where id=i and event_id=e.id and (member_id is null or member_id=m.id or m.is_admin);
 when 'done_task' then update chahut.tasks set done=not done where id=i and event_id=e.id;
 when 'del_task' then delete from chahut.tasks where id=i and event_id=e.id;
 when 'add_step' then
  if (select count(*) from chahut.program where event_id=e.id)>=100 then raise exception '100 étapes maximum.'; end if;
  insert into chahut.program(event_id,at,title,place) values(e.id,(p->>'at')::timestamp,chahut.txt(p,'title',120),chahut.txt(p,'place',160,false));
 when 'del_step' then delete from chahut.program where id=i and event_id=e.id;
 when 'add_question' then
  select count(*) into n from chahut.questions where event_id=e.id; if not e.paid and n>=5 then raise exception 'Le quiz gratuit compte 5 questions. Le Pass Fête en ouvre 40.'; end if; if n>=40 then raise exception '40 questions maximum.'; end if;
  insert into chahut.questions(event_id,pos,body) values(e.id,coalesce((select max(pos) from chahut.questions where event_id=e.id),0)+1,chahut.txt(p,'body',200));
 when 'del_question' then
  if e.quiz_phase in('bet','reveal') then raise exception 'Termine d''abord la partie en cours.'; end if; delete from chahut.questions where id=i and event_id=e.id;
 when 'quiz_start' then
  if e.quiz_phase in('bet','reveal') then raise exception 'La partie est déjà lancée.'; end if;
  select x.id into i from chahut.questions x where x.event_id=e.id and x.answer is not null and x.result is null order by pos limit 1; if i is null then raise exception 'Aucune question avec une réponse en attente.'; end if;
  update chahut.events set quiz_phase='bet',quiz_q=i where id=e.id; perform chahut.compte('quiz_lance');
 when 'bet' then if e.quiz_phase<>'bet' then raise exception 'Les paris sont fermés.'; end if;
  insert into chahut.bets values(e.quiz_q,m.id,(p->>'v')::boolean) on conflict(question_id,member_id) do update set v=excluded.v;
 when 'quiz_reveal' then if e.quiz_phase='bet' then update chahut.events set quiz_phase='reveal' where id=e.id; end if;
 when 'quiz_judge' then if e.quiz_phase<>'reveal' then raise exception 'Révèle d''abord la réponse.'; end if;
  update chahut.questions set result=(p->>'v')::boolean where id=e.quiz_q;
  select x.id into i from chahut.questions x where x.event_id=e.id and x.answer is not null and x.result is null order by pos limit 1;
  update chahut.events set quiz_phase=case when i is null then 'done' else 'bet' end,quiz_q=i where id=e.id; if i is null then perform chahut.compte('quiz_fini'); end if;
 when 'quiz_reset' then delete from chahut.bets b using chahut.questions x where x.id=b.question_id and x.event_id=e.id; update chahut.questions set result=null where event_id=e.id; update chahut.events set quiz_phase='off',quiz_q=null where id=e.id;
 when 'draw_mission' then
  select count(*) into n from chahut.missions where member_id=m.id; if not e.paid and n>=1 then raise exception 'Une mission par personne est offerte. Le Pass Fête en ouvre 6.'; end if; if n>=6 then raise exception '6 missions maximum, garde-en pour les autres !'; end if;
  insert into chahut.missions(event_id,member_id,body) select e.id,m.id,b from jsonb_array_elements_text(p->'pool') b where length(b)<=220 and not exists(select 1 from chahut.missions x where x.event_id=e.id and x.body=b) order by random() limit 1;
 when 'done_mission' then update chahut.missions set done=not done where id=i and member_id=m.id;
 when 'message' then insert into chahut.messages values(e.id,m.id,chahut.txt(p,'body',800)) on conflict(event_id,member_id) do update set body=excluded.body;
 when 'open_souvenir' then if not e.paid then raise exception 'La page souvenir fait partie du Pass Fête.'; end if; update chahut.events set souvenir_open=not souvenir_open where id=e.id;
 when 'claim_launch' then
  if e.paid then raise exception 'Le Pass est déjà actif.'; end if;
  if (select count(*) from chahut.members where event_id=e.id)<4 then raise exception 'L''offre s''ouvre dès que 4 personnes ont rejoint la fête.'; end if;
  update chahut.config set v=(v::int-1)::text where k='free_passes_left' and v::int>0; if not found then raise exception 'Les 50 Pass de lancement sont partis.'; end if;
  update chahut.events set paid=true,paid_at=now(),order_ref='lancement' where id=e.id; perform chahut.compte('pass_offert');
 when 'remove_member' then if i=m.id then raise exception 'Tu ne peux pas te retirer toi-même.'; end if;
  if exists(select 1 from chahut.expenses where payer=i) or exists(select 1 from chahut.expense_shares where member_id=i) or exists(select 1 from chahut.settlements where i in(a,b)) then raise exception 'Cette personne figure dans les comptes. Supprime d''abord ses dépenses.'; end if;
  delete from chahut.members where id=i and event_id=e.id;
 when 'new_link' then tk:=chahut.rnd(32); update chahut.members set token_hash=chahut.h(tk) where id=i and event_id=e.id and id<>m.id; if not found then raise exception 'Personne inconnue.'; end if; r:=jsonb_build_object('link_token',tk);
 when 'delete_event' then if lower(btrim(coalesce(p->>'confirm','')))<>lower(e.codename) then raise exception 'Recopie le nom de code pour confirmer.'; end if; delete from chahut.events where id=e.id; return jsonb_build_object('deleted',true);
 else raise exception 'Action inconnue'; end case;
 update chahut.events set rev=rev+1,last_seen=now() where id=e.id returning * into e;
 return chahut.etat(e,m)||coalesce(r,'{}'); end $$;

create function public.ch_partner(p_token text,p_answers jsonb default null) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; k text; v text; begin
 perform chahut.limite('partner',300);
 select * into e from chahut.events where partner_token=p_token for update; if e.id is null then raise exception 'Ce lien n''existe pas.'; end if;
 if p_answers is not null then
  if e.quiz_phase in('bet','reveal') then raise exception 'La partie a commencé, les réponses sont verrouillées.'; end if;
  for k,v in select * from jsonb_each_text(p_answers) loop if length(v)>300 then raise exception 'Réponse trop longue (300 caractères maximum).'; end if;
   update chahut.questions set answer=nullif(btrim(v),'') where id=k::uuid and event_id=e.id and result is null; end loop;
  update chahut.events set rev=rev+1 where id=e.id; perform chahut.compte('reponses_partenaire'); end if;
 return jsonb_build_object('honoree',e.honoree,'partner',e.partner,'kind',e.kind,'locked',e.quiz_phase in('bet','reveal'),'questions',coalesce((select jsonb_agg(jsonb_build_object('id',id,'body',body,'answer',answer) order by pos) from chahut.questions where event_id=e.id),'[]')); end $$;

create function public.ch_souvenir(p_token text) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; begin perform chahut.limite('souvenir',300);
 select * into e from chahut.events where souvenir_token=p_token; if e.id is null or not e.souvenir_open or not e.paid then raise exception 'Cette page souvenir n''est pas ouverte.'; end if;
 return jsonb_build_object('honoree',e.honoree,'kind',e.kind,'city',e.city,'day_start',e.day_start,'day_end',e.day_end,
 'members',(select jsonb_agg(name order by created_at) from chahut.members where event_id=e.id),
 'messages',coalesce((select jsonb_agg(jsonb_build_object('name',m.name,'body',g.body) order by m.created_at) from chahut.messages g join chahut.members m on m.id=g.member_id where g.event_id=e.id),'[]'),
 'quiz',coalesce((select jsonb_agg(jsonb_build_object('body',body,'answer',answer,'ok',result) order by pos) from chahut.questions where event_id=e.id and result is not null),'[]'),
 'missions',coalesce((select jsonb_agg(jsonb_build_object('name',m.name,'body',x.body)) from chahut.missions x join chahut.members m on m.id=x.member_id where x.event_id=e.id and x.done),'[]'),
 'program',coalesce((select jsonb_agg(jsonb_build_object('at',to_char(at,'YYYY-MM-DD"T"HH24:MI'),'title',title) order by at) from chahut.program where event_id=e.id),'[]')); end $$;

create function public.ch_feedback(p_body text,p_page text default null) returns void language plpgsql security definer set search_path='' as $$
begin perform chahut.limite('feedback',5); insert into chahut.feedback(body,page) values(chahut.txt(jsonb_build_object('message',p_body),'message',2000),left(p_page,80)); end $$;

create function public.ch_admin(p_key text) returns jsonb language plpgsql security definer set search_path='' as $$
begin perform chahut.limite('admin',120); if p_key is null or p_key<>(select v from chahut.config where k='admin_key') then raise exception 'Clé refusée.'; end if;
 return jsonb_build_object('fetes',(select count(*) from chahut.events),'actives',(select count(*) from(select 1 from chahut.members group by event_id having count(*)>=4) x),'invites',(select count(*) from chahut.members where not is_admin),
 'pass_payes',(select count(*) from chahut.orders where status='paid'),'ca_cents',(select coalesce(sum(cents),0) from chahut.orders where status='paid'),'pass_offerts',(select count(*) from chahut.events where order_ref='lancement'),'free_passes_left',(select v from chahut.config where k='free_passes_left'),'sales_open',(select v from chahut.config where k='sales_open'),
 'anomalies',(select coalesce(jsonb_agg(to_jsonb(o)),'[]') from chahut.orders o where status not in('paid','refunded')),
 'types',(select coalesce(jsonb_object_agg(kind,n),'{}') from(select kind,count(*) n from chahut.events group by 1) x),
 'jours',(select coalesce(jsonb_agg(jsonb_build_object('day',day,'name',name,'n',n) order by day),'[]') from chahut.metrics where day>current_date-60),
 'avis',(select coalesce(jsonb_agg(jsonb_build_object('body',body,'page',page,'at',created_at)),'[]') from(select * from chahut.feedback order by id desc limit 50) x)); end $$;

create function public.ch_order(p_key text,p_order text,p_ref text,p_cents int,p_status text) returns text language plpgsql security definer set search_path='' as $$
declare ok boolean; begin
 if p_key is null or p_key<>(select v from chahut.config where k='webhook_key') then raise exception 'Clé refusée.'; end if;
 if p_status='refunded' then update chahut.orders set status='refunded' where order_id=p_order; update chahut.events set paid=false,souvenir_open=false,rev=rev+1 where order_ref=p_order; return 'refunded'; end if;
 if exists(select 1 from chahut.orders where order_id=p_order) then return 'deja_traite'; end if;
 update chahut.events set paid=true,paid_at=now(),order_ref=p_order,rev=rev+1 where pay_ref=p_ref and not paid; ok:=found;
 insert into chahut.orders values(p_order,p_ref,p_cents,case when ok then 'paid' else 'a_verifier' end); if ok then perform chahut.compte('pass_vendu'); end if; return case when ok then 'paid' else 'a_verifier' end; end $$;

revoke execute on all functions in schema chahut from public,anon,authenticated;
revoke execute on function public.ch_track(text),public.ch_create(jsonb),public.ch_peek(text),public.ch_join(text,text),public.ch_state(text,bigint),public.ch_do(text,text,jsonb),public.ch_partner(text,jsonb),public.ch_souvenir(text),public.ch_feedback(text,text),public.ch_admin(text),public.ch_order(text,text,text,int,text) from public,authenticated;
grant execute on function public.ch_track(text),public.ch_create(jsonb),public.ch_peek(text),public.ch_join(text,text),public.ch_state(text,bigint),public.ch_do(text,text,jsonb),public.ch_partner(text,jsonb),public.ch_souvenir(text),public.ch_feedback(text,text),public.ch_admin(text),public.ch_order(text,text,text,int,text) to anon;

select cron.schedule('chahut-menage','17 3 * * *',$c$delete from chahut.events where last_seen<now()-interval '12 months'; delete from chahut.hits where h<now()-interval '2 days';$c$);
