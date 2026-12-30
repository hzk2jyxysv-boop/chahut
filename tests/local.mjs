// Lance Chahut en local avec un événement d'exemple : node tests/local.mjs
import {serveur} from './serveur.mjs';
const p=+process.env.PORT||4555,{b}=await serveur(p),c=await b.f('ch_create',{p:{kind:'evg',honoree:'Tom',name:'Karim',codename:'Séminaire annuel'}}),go=(a,x)=>b.go(c.token,a,x);
await b.f('ch_trajet',{p_token:c.token,p_gens:8,p_depart:'PAR'});let s=await go('add_date',{d1:'2027-03-12',d2:'2027-03-15'});await go('pick_date',{id:s.dates[0].id});
s=await go('o_dest',{slug:'bratislava',title:'Bratislava'});await go('o_pick',{id:s.options[0].id});console.log(`http://localhost:${p}/fete.html#t=${c.token}`);
