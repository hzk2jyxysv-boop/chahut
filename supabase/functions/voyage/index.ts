// Prix de vols (Travelpayouts Data API) et identifiant de la carte des logements (Stay22).
// Secret à définir dans Supabase : TP_TOKEN. Sans lui, l'application garde les recherches de vols préremplies.
// Les identifiants d'affilié sont publics : ils figurent dans l'adresse des liens.
const SITE="https://hzk2jyxysv-boop.github.io";
const H={"Content-Type":"application/json","Access-Control-Allow-Origin":SITE,"Access-Control-Allow-Headers":"content-type,apikey","Access-Control-Allow-Methods":"POST,OPTIONS","Vary":"Origin"};
const json=(o:unknown,s=200)=>new Response(JSON.stringify(o),{status:s,headers:H});
const PUBLIC:Record<string,string>={STAY22_AID:"chahut",TP_MARKER:"833218"};
const env=(k:string)=>Deno.env.get(k)??PUBLIC[k]??"";
const cache=new Map<string,{t:number,v:unknown}>(),DUREE=3*36e5;
const jm=(d:string)=>d.slice(8,10)+d.slice(5,7);
const nuits=(a:string,b:string)=>Math.round((Date.parse(b.slice(0,10))-Date.parse(a.slice(0,10)))/864e5);
const complet=(f:any)=>Number(f.price)>0&&/^\d{4}-\d\d-\d\d/.test(f.departure_at)&&/^\d{4}-\d\d-\d\d/.test(f.return_at);
async function appel(o:string,d:string,a:string,r:string,market:string,limit:string,essai=0):Promise<any[]>{
  try{return await un(o,d,a,r,market,limit)}catch(e){if(essai)throw e;await new Promise(z=>setTimeout(z,700));return appel(o,d,a,r,market,limit,1)}
}
async function un(o:string,d:string,a:string,r:string,market:string,limit:string){
  const q=new URLSearchParams({origin:o,destination:d,departure_at:a,return_at:r,one_way:"false",direct:"false",sorting:"price",currency:"eur",market,limit,page:"1",unique:"false"});
  const x=await fetch(`https://api.travelpayouts.com/aviasales/v3/prices_for_dates?${q}`,{headers:{"X-Access-Token":env("TP_TOKEN")},signal:AbortSignal.timeout(5000)});
  if(!x.ok)throw new Error(`Travelpayouts ${x.status}`);
  const j=await x.json();return Array.isArray(j.data)?j.data:[];
}
async function prix(o:string,d:string,d1:string,d2:string,n:number){
  const k=[o,d,d1,d2].join(),c=cache.get(k);let v:any=c&&Date.now()-c.t<DUREE?c.v:null;
  if(!v){
    const n0=nuits(d1,d2);let l=(await appel(o,d,d1,d2,"fr","3")).filter(complet),autre=false;
    // Pas de prix repéré à ces dates : on montre un ordre de grandeur du même mois pour la même durée à une nuit près, signalé comme tel.
    for(const m of ["fr","de","gb"])if(!l.length){l=(await appel(o,d,d1.slice(0,7),d2.slice(0,7),m,"1000")).filter(f=>complet(f)&&nuits(f.departure_at,f.return_at)>0&&Math.abs(nuits(f.departure_at,f.return_at)-n0)<=1);autre=l.length>0}
    v=l.sort((x:any,y:any)=>x.price-y.price).slice(0,3).map((f:any)=>({eur:Math.ceil(Number(f.price)),cie:String(f.airline??"").slice(0,3),de:String(f.origin_airport??o).slice(0,3),a:String(f.destination_airport??d).slice(0,3),aller:String(f.departure_at).slice(0,16),retour:String(f.return_at).slice(0,16),esc:Number(f.transfers??0),escr:Number(f.return_transfers??0),autre}));
    if(cache.size>2000)cache.clear();cache.set(k,{t:Date.now(),v});
  }
  const m=env("TP_MARKER");
  return v.map((f:any)=>({...f,url:`https://www.aviasales.com/search/${o}${jm(f.aller)}${d}${jm(f.retour)}${Math.min(9,n)}${m?`?marker=${encodeURIComponent(m)}`:""}`}));
}
export async function traiter(req:Request){
  if(req.method==="OPTIONS")return new Response(null,{status:204,headers:H});
  if(req.method!=="POST")return json({erreur:"POST attendu"},405);
  let p:any;try{p=await req.json()}catch{return json({erreur:"JSON invalide"},400)}
  // Réservé aux membres d'un événement : le lien personnel est vérifié par la base.
  const r=await fetch(`${env("SUPABASE_URL")}/rest/v1/rpc/ch_state`,{method:"POST",headers:{apikey:env("SUPABASE_ANON_KEY"),"Content-Type":"application/json"},body:JSON.stringify({p_token:String(p?.token??"")})});
  if(!r.ok)return json({erreur:"lien refusé"},401);
  const s=await r.json(),base={aid:env("STAY22_AID")||null,vols:null as null|Record<string,unknown>};
  if(!env("TP_TOKEN"))return json(base);
  const j=/^\d{4}-\d\d-\d\d$/,villes=[...new Set(Array.isArray(p.villes)?p.villes:[])].filter((x):x is string=>typeof x==="string"&&/^[A-Z]{3}$/.test(x)).slice(0,14);
  if(!s?.depart||!j.test(p.d1)||!j.test(p.d2)||p.d2<=p.d1)return json({...base,vols:{}});
  const connues=[[s.event.day_start,s.event.day_end],...(s.dates??[]).map((d:any)=>[d.d1,d.d2])];
  if(!connues.some(([a,b])=>a===p.d1&&b===p.d2))return json({erreur:"dates inconnues"},400);
  const v=await Promise.all(villes.filter(c=>c!==s.depart).map(async c=>{try{return[c,await prix(s.depart,c,p.d1,p.d2,s.gens??9)]}catch(e){console.error(c,(e as Error).message);return[c,null]}}));
  return json({...base,vols:Object.fromEntries(v)});
}
Deno.serve(traiter);
