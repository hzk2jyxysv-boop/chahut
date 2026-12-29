// Sert docs/ et imite PostgREST avec une vraie base Postgres embarquée.
import http from 'node:http';import fs from 'node:fs';import path from 'node:path';import {base} from './db.mjs';
export async function serveur(port){const b=await base();await b.d.exec("update chahut.config set v='50' where k='free_passes_left'");let q=Promise.resolve();
 const T={'.html':'text/html; charset=utf-8','.js':'text/javascript','.css':'text/css','.svg':'image/svg+xml','.png':'image/png','.woff2':'font/woff2','.webmanifest':'application/json','.xml':'text/xml','.txt':'text/plain'};
 const s=http.createServer((r,w)=>{const u=new URL(r.url,'http://x');
  if(u.pathname.startsWith('/rest/v1/rpc/')){let t='';r.on('data',c=>t+=c).on('end',()=>{q=q.then(async()=>{await b.d.exec("delete from chahut.hits");try{const v=await b.f(u.pathname.split('/').pop(),JSON.parse(t||'{}'));w.writeHead(200,{'content-type':'application/json'}).end(JSON.stringify(v===''?null:v))}catch(e){w.writeHead(400).end(JSON.stringify({code:e.code,message:e.message,hint:e.hint}))}})});return}
  const f=path.join('docs',path.normalize(u.pathname==='/'?'/index.html':u.pathname));if(!fs.existsSync(f))return w.writeHead(404).end('404');let d=fs.readFileSync(f);const x=path.extname(f);if(x==='.js'||x==='.html')d=d.toString().replaceAll('https://stmsnzmxfzoeyixfvews.supabase.co',`http://localhost:${port}`);w.writeHead(200,{'content-type':T[x]||'application/octet-stream'}).end(d)});
 await new Promise(r=>s.listen(port,r));return{b,stop:()=>s.close()}}
