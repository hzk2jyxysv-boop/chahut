// Commande simulée sur la production : WEBHOOK_KEY=... node tests/commande.mjs
import{SB,rpc}from'../src/lib.js';import assert from'node:assert/strict';
const k=process.env.WEBHOOK_KEY,id='test-'+Date.now(),c=await rpc('ch_create',{p:{kind:'evjf',honoree:'Test',codename:'Essai commande',name:'Robot'}});
const st=()=>rpc('ch_state',{p_token:c.token}),env=(o,q=k)=>fetch(`${SB}/functions/v1/commande?k=${q}`,{method:'POST',body:JSON.stringify(o)}).then(async r=>[r.status,await r.text()]);
let s=await st();const ref=s.event.pay_ref;assert.ok(ref);assert.equal(s.event.paid,false);
const o={id,total_price:'19.90',financial_status:'paid',line_items:[{sku:'CHAHUT-PASS'}],note_attributes:[{name:'Chahut',value:ref}]};
try{assert.equal((await env(o,'0'.repeat(48)))[0],401);console.log(await env({...o,financial_status:'pending'}));assert.equal((await st()).event.paid,false);
console.log(await env(o));assert.equal((await st()).event.paid,true);console.log(await env(o));assert.equal((await st()).event.paid,true);
console.log(await env({...o,financial_status:'refunded'}));assert.equal((await st()).event.paid,false);console.log('COMMANDE OK',id)}
finally{await rpc('ch_do',{p_token:c.token,p_action:'delete_event',p:{confirm:'Essai commande'}}).then(()=>console.log('fête de test supprimée'),e=>console.log('suppression',e.message))}
