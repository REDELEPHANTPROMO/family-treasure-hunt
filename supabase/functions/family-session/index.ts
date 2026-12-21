const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS", "Content-Type": "application/json" };
Deno.serve(async (req) => {
 if (req.method === "OPTIONS") return new Response(null, {headers:cors});
 if (req.method !== "POST") return new Response('{"error":"POST required"}',{status:405,headers:cors});
 try {
  const raw=await req.text(); if(raw.length>30000) throw Error("Request too large");
  const p=JSON.parse(raw);
  if(!p || !/^[a-f0-9]{64}$/.test(p.token||"") || !/^[A-Fa-f0-9]{12}$/.test(p.code||"")) throw Error("Invalid game credentials");
  const key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const r=await fetch(Deno.env.get("SUPABASE_URL")+"/rest/v1/rpc/family_session_action",{method:"POST",headers:{apikey:key!,Authorization:"Bearer "+key,"Content-Type":"application/json"},body:JSON.stringify({p})});
  const result=await r.json();
  return new Response(JSON.stringify(r.ok?result:{error:result.message||"Game request failed"}),{headers:cors,status:r.ok?200:400});
 } catch(e) {return new Response(JSON.stringify({error:"Invalid or unavailable game request"}),{status:400,headers:cors});}
});
