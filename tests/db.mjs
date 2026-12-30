import {PGlite} from '@electric-sql/pglite';import {pgcrypto} from '@electric-sql/pglite/contrib/pgcrypto';import fs from 'node:fs';
export async function base(){const d=new PGlite({extensions:{pgcrypto}});
 await d.exec(`create role anon;create role authenticated;create schema extensions;create extension pgcrypto schema extensions;create schema cron;create function cron.schedule(a text,b text,c text) returns int language sql as 'select 1';`);
 await d.exec(fs.readFileSync(new URL('../supabase/migrations/001_chahut.sql',import.meta.url),'utf8').replace('create extension if not exists pg_cron;',''));
 for(const f of ['002_destinations','003_logement_retenu','004_voyage'])await d.exec(fs.readFileSync(new URL(`../supabase/migrations/${f}.sql`,import.meta.url),'utf8'));
 const f=async(n,a)=>{const k=Object.keys(a);const r=await d.query(`select public.${n}(${k.map((x,i)=>`${x} => $${i+1}`).join()}) r`,k.map(x=>a[x]!==null&&typeof a[x]==='object'?JSON.stringify(a[x]):a[x]));return r.rows[0].r};
 return {d,f,go:(t,a,p={})=>f(a.startsWith('o_')?'ch_opt':'ch_do',{p_token:t,p_action:a,p})}}
