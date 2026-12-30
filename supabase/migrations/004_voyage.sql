-- Nombre de personnes et ville de départ du groupe. Ajout seul, aucune donnée existante modifiée.
alter table chahut.events add column gens smallint check(gens between 2 and 41),add column depart text check(depart ~ '^[A-Z]{3}$');

create or replace function chahut.etat(e chahut.events,m chahut.members) returns jsonb language sql stable set search_path='' as $$
select chahut.etat_base(e,m)||jsonb_build_object('dest',e.dest,'loge',e.loge,'gens',e.gens,'depart',e.depart,'options',coalesce((select jsonb_agg(jsonb_build_object('id',o.id,'by',o.member_id,'kind',o.kind,'slug',o.slug,'title',o.title,'url',o.url,'cents',o.cents,
 'votes',coalesce((select jsonb_agg(v.member_id) from chahut.option_votes v where v.option_id=o.id),'[]')) order by o.created_at,o.id) from chahut.options o where o.event_id=e.id),'[]')) $$;

create function public.ch_trajet(p_token text,p_gens int default null,p_depart text default null) returns jsonb language plpgsql security definer set search_path='' as $$
declare e chahut.events; m chahut.members; begin
 select * into m from chahut.members where token_hash=chahut.h(p_token); if m.id is null then raise exception 'Ce lien personnel n''est plus valable.' using hint='token'; end if;
 if not m.is_admin then raise exception 'Seule la personne qui organise peut faire ça.'; end if;
 if p_gens not between 2 and 41 then raise exception 'Indique entre 2 et 41 personnes.'; end if;
 if nullif(p_depart,'') !~ '^[A-Z]{3}$' then raise exception 'Choisis la ville de départ dans la liste.'; end if;
 update chahut.events set gens=coalesce(p_gens,gens),depart=coalesce(nullif(p_depart,''),depart),rev=rev+1,last_seen=now() where id=m.event_id returning * into e;
 return chahut.etat(e,m); end $$;
revoke execute on function public.ch_trajet(text,int,text) from public,authenticated;
grant execute on function public.ch_trajet(text,int,text) to anon;
