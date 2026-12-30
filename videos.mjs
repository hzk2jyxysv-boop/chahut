// Vidéos verticales 1080×1920 à partir de vraies captures (données d'exemple). CAPTURES=dossier node videos.mjs
import puppeteer from 'puppeteer-core';import fs from 'node:fs';import {icone} from './build.mjs';
const C=process.env.CAPTURES,D='../marketing/videos/',b64=f=>fs.readFileSync(f).toString('base64');
const N='#0f3540',B='#eef3f4',W='#ffffff',C2='#ff7a52',E='#14212b';
// [durée s, fond, encre, titre, capture, y de départ dans la capture (px CSS)]
const FIN=[3,N,W,'Chahut. L’EVG en cinq décisions.',null,0,1];
const V={
 'budget-secret':[[2.6,N,W,'« Et sinon, tu peux mettre combien ? »'],[2.4,C2,E,'Personne ne répond franchement.'],[3.6,B,E,'Ici, la réponse est anonyme.','budget',48],[3.2,N,W,'Le groupe voit un seul montant.','budget-commun',48],FIN],
 'cinq-decisions':[[2.4,N,W,'Un EVG se joue sur cinq décisions.'],[2.8,B,E,'Une étape à la fois.','plan-milieu',48],[3.2,N,W,'Des villes à votre budget.','vote',48],[3,B,E,'Le logement, voté.','logement',48],[3,N,W,'Le programme, posé.','programme',48],FIN],
 'comptes-regles':[[2.6,N,W,'Qui a payé quoi ?'],[2.4,C2,E,'Trois semaines après, plus personne ne sait.'],[3.4,B,E,'Chacun voit ce qu’il doit.','comptes',48],[3,N,W,'La part du marié est déjà répartie.'],FIN]};
const une=async([nom,sc])=>{const br=await puppeteer.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true,protocolTimeout:90000}),p=await br.newPage();
 await p.setContent(`<style>@font-face{font-family:X;src:url(data:font/woff2;base64,${b64('src/texte.woff2')});font-weight:300 900}</style><i style="font-family:X;font-weight:700">a</i><canvas width=1080 height=1920></canvas>`);
 const im={};for(const s of sc)if(s[4])im[s[4]]='data:image/png;base64,'+b64(`${C}/${s[4]}.png`);
 im.L='data:image/svg+xml;base64,'+Buffer.from(icone().replace('<svg','<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400"')).toString('base64');
 const r=await p.evaluate(async(sc,im)=>{await document.fonts.ready;const c=document.querySelector('canvas'),x=c.getContext('2d'),I={};for(const k in im){I[k]=new Image();I[k].src=im[k];await I[k].decode()}
  const type=['video/mp4;codecs=avc1.4d0028','video/mp4','video/webm;codecs=vp9'].find(t=>MediaRecorder.isTypeSupported(t)),st=c.captureStream(30),m=new MediaRecorder(st,{mimeType:type,videoBitsPerSecond:6e6}),d=[];m.ondataavailable=e=>d.push(e.data);
  const T=sc.reduce((a,s)=>a+s[0],0),out=t=>1-Math.pow(1-Math.min(1,Math.max(0,t)),4);
  const lignes=(t,w)=>{const l=[];let c='';for(const m of t.replace(/ ([?!:»])/g,'\u00a0$1').replace('« ','«\u00a0').split(' ')){if(c&&x.measureText(c+' '+m).width>w){l.push(c);c=m}else c=c?c+' '+m:m}l.push(c);return l};
  const dess=t=>{let i=0,a=0;while(i<sc.length-1&&t>=a+sc[i][0])a+=sc[i++][0];const[d,bg,fg,ti,cap,y0,fin]=sc[i],u=t-a;x.fillStyle=bg;x.fillRect(0,0,1080,1920);
   x.fillStyle=fg;x.textBaseline='top';x.textAlign='left';const e=out(u/.45),fs=cap?92:118;x.letterSpacing='-3px';x.font=`700 ${fs}px X`;const L=lignes(ti,900),h=L.length*fs*1.08;let ty=cap?210:fin?900:960-h/2;
   if(fin){x.globalAlpha=out(u/.5);x.drawImage(I.L,90,650,180,180);x.globalAlpha=1}
   x.globalAlpha=Math.min(1,u/.15);L.forEach((l,k)=>x.fillText(l,90,ty+k*fs*1.08+(1-e)*36));x.globalAlpha=1;
   if(cap){const im=I[cap],s=im.width/390,W=760,H=1150,py=1920-H+(1-out((u-.15)/.6))*H+60,px=160;x.save();x.beginPath();x.roundRect(px-16,py-16,W+32,H+80,70);x.fillStyle=bg==='#0f3540'?'#ffffff33':'#14212b';x.fill();x.beginPath();x.roundRect(px,py,W,H+80,56);x.clip();x.fillStyle='#fff';x.fillRect(px,py,W,H+80);const vh=(H+80)*390/W,y=Math.min(Math.max(0,im.height/s-vh),y0+u*14);x.drawImage(im,0,y*s,im.width,Math.min(vh*s,im.height-y*s),px,py,W,Math.min(vh,im.height/s-y)*W/390);x.restore()}
   if(fin){x.letterSpacing='0px';x.font='600 44px X';x.fillText('Lien en bio',90,ty+h+50+(1-e)*36)}};
  dess(0);m.start(500);const t0=performance.now();await new Promise(r=>{const id=setInterval(()=>{const t=(performance.now()-t0)/1000;if(t>=T){clearInterval(id);r()}else dess(t)},1000/30)});await new Promise(r=>{m.onstop=r;m.stop()});
  const img=[];a=0;for(const s of sc){dess(a+s[0]*.8);img.push(c.toDataURL('image/jpeg',.6));a+=s[0]}var a;
  const bl=new Blob(d,{type}),u=await new Promise(r=>{const f=new FileReader();f.onload=()=>r(f.result);f.readAsDataURL(bl)});return{type,u,img}},sc,im);
 const f=`${D}${nom}.${r.type.includes('mp4')?'mp4':'webm'}`;fs.writeFileSync(f,Buffer.from(r.u.split(',')[1],'base64'));r.img.forEach((x,i)=>fs.writeFileSync(`${C}/v-${nom}-${i}.jpg`,Buffer.from(x.split(',')[1],'base64')));console.log(f,fs.statSync(f).size,r.type);await br.close()};
await Promise.all(Object.entries(V).map(une));process.exit();
