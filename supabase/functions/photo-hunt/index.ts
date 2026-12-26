// Dedicated anonymous-invite endpoint. All access uses server-verified random
// room capabilities; never return tokens, unrevealed hints or arbitrary images.
import {newRoom,mutate,view,canImage,fail,LIMITS} from './engine.mjs';
const origin='https://redelephantpromo.github.io';
const headers={'Access-Control-Allow-Origin':origin,'Access-Control-Allow-Headers':'content-type','Access-Control-Allow-Methods':'POST,OPTIONS','Content-Type':'application/json','Cache-Control':'no-store','Vary':'Origin'};
const reply=(data,status=200)=>new Response(JSON.stringify(data),{status,headers});
const url=Deno.env.get('SUPABASE_URL');
const secret=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
const rooms='photo_hunt_rooms',images='photo_hunt_images';
const uuid=()=>crypto.randomUUID();
async function db(table,method,query='',body,prefer='return=representation'){
 const r=await fetch(url+'/rest/v1/'+table+(query?'?'+query:''),{method,headers:{apikey:secret,Authorization:'Bearer '+secret,'Content-Type':'application/json',Prefer:prefer},body:body===undefined?undefined:JSON.stringify(body)});
 if(!r.ok)fail('Photo Hunt storage is temporarily unavailable.',503);
 return r.status===204?[]:await r.json();
}
async function get(code){return (await db(rooms,'GET','code=eq.'+code+'&select=code,revision,expires_at,state&limit=1'))[0]}
async function hash(t){return Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(t))),x=>x.toString(16).padStart(2,'0')).join('')}
async function body(req){
 if(Number(req.headers.get('content-length')||0)>115000)fail('Photograph is too large',413);
 const reader=req.body?.getReader();if(!reader)fail('Missing request');
 const chunks=[];let size=0;
 while(true){const {done,value}=await reader.read();if(done)break;size+=value.length;if(size>115000){await reader.cancel();fail('Photograph is too large',413)}chunks.push(value)}
 const bytes=new Uint8Array(size);let offset=0;for(const c of chunks){bytes.set(c,offset);offset+=c.length}
 try{return JSON.parse(new TextDecoder().decode(bytes))}catch{fail('Invalid request')}
}
function validatePhoto(v){
 if(typeof v!=='string'||v.length>LIMITS.photoBytes||!/^data:image\/jpeg;base64,[A-Za-z0-9+/]+={0,2}$/.test(v))fail('Invalid JPEG photograph');
 try{
  const raw=atob(v.split(',')[1]),at=i=>raw.charCodeAt(i),word=i=>(at(i)<<8)|at(i+1);
  if(raw.length<8||word(0)!==0xffd8||word(raw.length-2)!==0xffd9)fail('Invalid photograph');
  // Canvas-generated JPEGs use small dimensions and contain no EXIF.
  let i=2,dimensions=false;
  while(i+4<raw.length&&at(i)===255){while(at(i)===255)i++;const marker=at(i++);if(marker===0xda||marker===0xd9)break;const n=word(i);if(n<2||i+n>raw.length)fail('Invalid photograph');if(marker===0xe1)fail('Remove photo metadata');if([0xc0,0xc1,0xc2,0xc3,0xc5,0xc6,0xc7,0xc9,0xca,0xcb,0xcd,0xce,0xcf].includes(marker)){if(n<8||word(i+3)<1||word(i+5)<1||word(i+3)>800||word(i+5)>800)fail('Photograph dimensions too large');dimensions=true}i+=n;
  }if(!dimensions)fail('Invalid photograph');
 }catch{fail('Invalid photograph')}
 return v;
}
Deno.serve(async req=>{
 if(req.method==='OPTIONS')return new Response(null,{status:204,headers});
 if(req.method!=='POST')return reply({error:'POST required'},405);
 // Browser origin restriction is defence in depth, not authentication.
 const requestOrigin=req.headers.get('origin');if(requestOrigin&&requestOrigin!==origin)return reply({error:'Open Photo Hunt from Family Games'},403);
 try{
  if(!url||!secret)fail('Photo Hunt server is not configured',503);
  const input=await body(req),{action,code,token,op}=input||{},p=input?.payload??{};
  if(typeof action!=='string'||typeof code!=='string'||!/^[0-9A-F]{10}$/.test(code)||typeof token!=='string'||!/^[0-9a-f]{64}$/.test(token))fail('Invalid game or device code');
  const actor=await hash(token),now=Date.now();
  if(action==='create'){
   const old=await get(code);
   if(old){if(old.state.host===actor&&Date.parse(old.expires_at)>now)return reply(view(old.state,actor));fail('Choose a new game code',409)}
   // Expired rooms are inaccessible immediately and purged when a new room is created.
   await db(rooms,'DELETE','expires_at=lt.'+encodeURIComponent(new Date(now).toISOString()),undefined,'return=minimal');
   const active=await db(rooms,'GET','select=code&limit=20');
   if(active.length>=20)fail('Photo Hunt is busy. Delete old games or try later.',429);
   const state=newRoom(actor,p);await db(rooms,'POST','',{code,state});
   return reply(view(state,actor));
  }
  let row=await get(code);
  if(!row)fail('Game not found or expired. Ask your Quizmaster for a new invitation.',404);
  if(action==='delete'){
   if(row.state.host!==actor)fail('Quizmaster only',403);
   await db(rooms,'DELETE','code=eq.'+code,undefined,'return=minimal');return reply({deleted:true});
  }
  if(Date.parse(row.expires_at)<=now)fail('Game not found or expired. Ask your Quizmaster for a new invitation.',404);
  if(action==='read')return reply(view(row.state,actor,now));
  if(action==='image'){
   if(typeof p.id!=='string'||!canImage(row.state,actor,p.id))fail('Photograph unavailable',403);
   const result=await db(images,'GET','room_code=eq.'+code+'&id=eq.'+encodeURIComponent(p.id)+'&select=data&limit=1');
   if(!result[0])fail('Photograph unavailable',404);
   return reply({data:result[0].data});
  }
  if(typeof op!=='string'||!/^[0-9a-f]{32}$/.test(op))fail('Invalid request identifier');
  const needsPhoto=action==='add'||action==='submit';
  const imageId=needsPhoto?uuid():undefined;
  let uploaded=false;
  for(let attempt=0;attempt<5;attempt++){
   if(!row||Date.parse(row.expires_at)<=Date.now())fail('Game expired',404);
   const s=row.state;
   if((s.ops[actor]||[]).includes(op))return reply(view(s,actor));
   // Validate action / membership first, before saving any image.
   const next=mutate(s,actor,action,p,{imageId,id:uuid,now:Date.now()});
   // Keep operations bounded; duplicate network retries cannot charge a hint again.
   next.ops[actor]=[...(next.ops[actor]||[]),op].slice(-24);
   if(action==='kick')for(const old of s.players)if(!next.players.some((x)=>x.actor===old.actor))delete next.ops[old.actor];
   if(needsPhoto&&!uploaded){
    const data=validatePhoto(p.photo);await db(images,'POST','',{room_code:code,id:imageId,data});uploaded=true;
   }
   const written=await db(rooms,'PATCH','code=eq.'+code+'&revision=eq.'+row.revision,{state:next,revision:row.revision+1});
   if(written.length===1){
    // Remove evidence after adjudication, and discarded setup photographs.
    let discard;
    if(action==='judge')discard=s.players.find((x)=>x.id===p.player)?.entries[p.clue]?.pending?.image||s.players.find((x)=>x.id===p.player)?.entries[p.clue]?.proof?.image;
    if(action==='remove')discard=s.clues.find((x)=>x.id===p.clue)?.image;
    if(discard)try{await db(images,'DELETE','room_code=eq.'+code+'&id=eq.'+encodeURIComponent(discard),undefined,'return=minimal')}catch{/* room expiry/deletion will purge orphan */}
    return reply(view(next,actor));
   }
   row=await get(code);
  }
  fail('Game changed; please try again.',409);
 }catch(e){return reply({error:e.status?e.message:'Photo Hunt is temporarily unavailable. Please try again.'},e.status||500)}
});
