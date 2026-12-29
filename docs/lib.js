export const SB='https://stmsnzmxfzoeyixfvews.supabase.co',KEY='sb_publishable_Lqx7rRVvINGySxtIsO8E2g_1OkjWP_g';
export const SHOP='https://myux48-i3.myshopify.com',VARIANT='68629458157945';
export async function rpc(fn,args={}){let r;
 try{r=await fetch(`${SB}/rest/v1/rpc/${fn}`,{method:'POST',headers:{apikey:KEY,'Content-Type':'application/json'},body:JSON.stringify(args)})}catch{throw new Error('Pas de connexion. Vérifie ton réseau puis réessaie.')}
 const t=await r.text();let j=null;try{j=t?JSON.parse(t):null}catch{}
 if(!r.ok){const e=new Error(j?.code==='P0001'?j.message:j?.code==='23514'?'Cette valeur n’est pas acceptée.':'Le service ne répond pas. Réessaie dans un instant.');e.hint=j?.hint;throw e}return j}
export const track=n=>rpc('ch_track',{p_name:n}).catch(()=>{});
export const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export const de=n=>/^[aeiouyhàâéèêëîïôöùûü]/i.test(n)?`d’${n}`:`de ${n}`;
export const euros=c=>(c/100).toLocaleString('fr-FR',{style:'currency',currency:'EUR',minimumFractionDigits:c%100?2:0});
export function cents(t){const s=String(t??'').replace(/[\s€\u00a0\u202f]/g,'').replace(',','.');return /^\d+(\.\d{1,2})?$/.test(s)?Math.round(parseFloat(s)*100):null}
const D=s=>{const[y,m,d]=s.split('-').map(Number);return new Date(y,m-1,d)};
export function jour(d1,d2){const o={weekday:'short',day:'numeric',month:'long'},a=D(d1);if(!d2||d1===d2)return a.toLocaleDateString('fr-FR',{...o,weekday:'long',year:'numeric'});const b=D(d2);return `${a.toLocaleDateString('fr-FR',a.getMonth()===b.getMonth()?{weekday:'short',day:'numeric'}:o)} au ${b.toLocaleDateString('fr-FR',{...o,year:'numeric'})}`}
export const jours=d=>{const n=new Date();return Math.round((D(d)-new Date(n.getFullYear(),n.getMonth(),n.getDate()))/864e5)};
// Soldes en centimes : positif = on lui doit de l'argent. Le reste de la division est réparti centime par centime.
export function soldes(members,expenses,settlements){const b=Object.fromEntries(members.map(m=>[m.id,0]));
 for(const x of expenses){b[x.payer]+=x.cents;const f=x.for,q=Math.floor(x.cents/f.length),r=x.cents%f.length;f.forEach((id,i)=>b[id]-=q+(i<r?1:0))}
 for(const s of settlements){b[s.a]+=s.cents;b[s.b]-=s.cents}return b}
export function virements(b){const p=Object.entries(b).filter(x=>x[1]>0).map(x=>[...x]),n=Object.entries(b).filter(x=>x[1]<0).map(x=>[x[0],-x[1]]),o=[];
 while(p.length&&n.length){p.sort((x,y)=>y[1]-x[1]);n.sort((x,y)=>y[1]-x[1]);const c=Math.min(p[0][1],n[0][1]);o.push({a:n[0][0],b:p[0][0],cents:c});p[0][1]-=c;n[0][1]-=c;if(!p[0][1])p.shift();if(!n[0][1])n.shift()}return o}
export const scoreDate=(o,n)=>{const v=Object.values(o.votes);return{oui:v.filter(x=>x===2).length,bof:v.filter(x=>x===1).length,non:v.filter(x=>x===0).length,attente:n-v.length}};
export const meilleure=(ds,n)=>ds.length?[...ds].sort((a,b)=>{const x=scoreDate(a,n),y=scoreDate(b,n);return y.oui-x.oui||x.non-y.non||y.bof-x.bof})[0]:null;
export function ics(e,steps){const z=s=>s.replace(/[-:]/g,''),x=s=>String(s).replace(/\\/g,'\\\\').replace(/[,;]/g,m=>'\\'+m).replace(/\r?\n/g,'\\n'),nx=d=>{const t=D(d);t.setDate(t.getDate()+1);return `${t.getFullYear()}${String(t.getMonth()+1).padStart(2,'0')}${String(t.getDate()).padStart(2,'0')}`},st=new Date().toISOString().replace(/[-:]|\.\d+/g,'');
 const L=['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//Chahut//FR'];
 if(e.day_start)L.push('BEGIN:VEVENT',`UID:${e.code}@chahut`,`DTSTAMP:${st}`,`DTSTART;VALUE=DATE:${z(e.day_start)}`,`DTEND;VALUE=DATE:${nx(e.day_end||e.day_start)}`,`SUMMARY:${x(e.codename)}`,'END:VEVENT');
 for(const s of steps)L.push('BEGIN:VEVENT',`UID:${s.id}@chahut`,`DTSTAMP:${st}`,`DTSTART:${z(s.at)}00`,`DURATION:PT1H`,`SUMMARY:${x(s.title)}`,...(s.place?[`LOCATION:${x(s.place)}`]:[]),'END:VEVENT');
 L.push('END:VCALENDAR');return L.join('\r\n')}
const K='chahut.fetes';
export const mes={all(){try{return JSON.parse(localStorage.getItem(K))||[]}catch{return[]}},add(f){const l=this.all().filter(x=>x.t!==f.t);l.unshift(f);try{localStorage.setItem(K,JSON.stringify(l.slice(0,30)))}catch{}},del(t){try{localStorage.setItem(K,JSON.stringify(this.all().filter(x=>x.t!==t)))}catch{}}};
export async function partager(text,url){track('partage');if(navigator.share&&matchMedia('(pointer:coarse)').matches){try{await navigator.share({text,url});return null}catch(e){if(e.name==='AbortError')return null}}return copier(text?`${text}\n${url}`:url)}
export async function copier(t){try{await navigator.clipboard.writeText(t);return'Copié. Il ne reste qu’à coller.'}catch{prompt('Copie ce texte :',t);return null}}
export const wa=t=>`https://wa.me/?text=${encodeURIComponent(t)}`;
