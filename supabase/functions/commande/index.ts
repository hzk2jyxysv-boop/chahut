// Reçoit les commandes Shopify et active le Pass Fête. L'accès est protégé par une clé secrète dans l'URL.
const json=(o:unknown,s=200)=>new Response(JSON.stringify(o),{status:s,headers:{"Content-Type":"application/json"}});
Deno.serve(async(req)=>{
  if(req.method!=="POST")return json({erreur:"POST attendu"},405);
  const cle=new URL(req.url).searchParams.get("k")??"";
  if(cle.length<40)return json({erreur:"clé refusée"},401);
  let o:any;try{o=await req.json()}catch{return json({erreur:"JSON invalide"},400)}
  const ligne=(o.line_items??[]).find((l:any)=>l.sku==="CHAHUT-PASS");
  const etat=o.financial_status;
  if(!ligne||!["paid","refunded"].includes(etat))return json({ignore:true});
  const ref=(o.note_attributes??[]).find((a:any)=>a.name==="Chahut")?.value??null;
  const r=await fetch(`${Deno.env.get("SUPABASE_URL")}/rest/v1/rpc/ch_order`,{method:"POST",headers:{apikey:Deno.env.get("SUPABASE_ANON_KEY")!,"Content-Type":"application/json"},
    body:JSON.stringify({p_key:cle,p_order:String(o.id),p_ref:ref,p_cents:Math.round(Number(o.total_price??0)*100),p_status:etat})});
  if(!r.ok){const e=await r.json().catch(()=>({}));console.error("ch_order",r.status,e.message);return json({erreur:"enregistrement impossible"},e.message==="Clé refusée."?401:500)}
  return json({resultat:await r.json()});
});
