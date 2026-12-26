import {initV2,phaseV2,viewV2,imageV2,mutateV2,orderedHints} from './race-v2.mjs';
import {questions} from './questions.mjs';
/* Photo Hunt: server-authoritative, transport-independent game rules. */
export const LIMITS={players:10,photos:12,hints:3,attempts:3,photoBytes:95000,uploads:24};
export const fail=(message,status=400)=>{const e=new Error(message);e.status=status;throw e};
const required=(condition,message,status=400)=>{if(!condition)fail(message,status)};
const str=(v,max)=>String(v??'').trim().slice(0,max);
const integer=(v,min,max,label)=>{required(Number.isInteger(v)&&v>=min&&v<=max,'Invalid '+label);return v};
const avatar=v=>typeof v==='string'&&/^AV(?:1:[0-9]{10}|2:[0-9]{11}|3:[0-9]{12}|4:[0-9a-z]{12})$/.test(v)?v:null;
const bankId=v=>typeof v==='string'&&/^[0-9a-f]{64}$/.test(v)?v:null;
const shuffle=(a,random)=>{const b=[...a];for(let i=b.length-1;i>0;i--){const j=Math.floor(random()*(i+1));[b[i],b[j]]=[b[j],b[i]]}return b};
// Store the actual deck in the room so a bank update cannot change an ongoing game.
function route(items,previous,random){
 const a=shuffle(items,random),used=new Set(previous.map(p=>p[0]));
 const i=a.findIndex(v=>!used.has(v));if(i>0)[a[0],a[i]]=[a[i],a[0]];
 return a;
}
function assign(s,x,random){
 const ids=s.clues.map(c=>c.id);
 x.order=s.mode==='race'?route(ids,s.players.filter(p=>p!==x).map(p=>p.order),random):ids;
 x.entries=Object.fromEntries(x.order.map((id,i)=>[id,{...entry(),status:s.mode==='round'&&i<s.round?'skipped':'searching'}]));
 if(s.quizVersion){x.questionOrder=route(s.deck.map((_,i)=>i),s.players.filter(p=>p!==x&&p.questionOrder).map(p=>p.questionOrder),random)}
}
function question(s,x,id){return s.deck?.[x.questionOrder?.[x.order.indexOf(id)]]}
export function newRoom(host,settings={}){
 const mode=settings.mode==='round'?'round':'race';
 const room={host,quizVersion:settings.quizVersion===1?1:0,phase:'lobby',mode,playerLimit:LIMITS.players,approval:settings.approval==='auto'?'auto':'manual',title:str(settings.title,60)||'Mystery Photo Hunt',minutes:integer(settings.minutes??0,0,90,'time limit'),base:integer(settings.base??10,1,30,'points'),hintCost:settings.quizVersion===1?1:integer(settings.hintCost??2,1,10,'hint cost'),wrongCost:integer(settings.wrongCost??1,0,5,'wrong answer cost'),bonus:integer(settings.bonus??2,0,10,'first finder bonus'),clues:[],players:[],round:0,deadline:null,remaining:null,notice:'',uploads:0,ops:{}};return settings.rules===2&&settings.mode!=='round'?initV2(room,settings):room;
}
export function phase(s,now=Date.now()){if(s.rules===2)return phaseV2(s,now);return s.phase==='active'&&s.deadline!==null&&now>=s.deadline?'review':s.phase}
const entry=()=>({revealed:0,wrong:0,attempts:0,status:'searching',pending:null,foundAt:null});
function lookup(s,actor){return s.players.find(p=>p.actor===actor)}
const hostOnly=(s,actor)=>required(s.host===actor,'Quizmaster only',403);
const playerOnly=(s,actor)=>{const p=lookup(s,actor);required(p,'Join this game first',403);return p};
function current(s,p){
 if(s.mode==='round')return s.clues[s.round]?.id;
 return p.order.find(id=>!['found','skipped'].includes(p.entries[id]?.status));
}
function pendingRows(s){return s.players.flatMap(p=>Object.entries(p.entries).filter(([,e])=>e.status==='pending').map(([id,e])=>({playerId:p.id,name:p.name,avatar:p.avatar||null,clueId:id,...e.pending}))).sort((a,b)=>a.at-b.at||a.playerId.localeCompare(b.playerId))}
function approvedFirst(s,id){return s.players.filter(p=>p.entries[id]?.foundAt!=null).sort((a,b)=>a.entries[id].foundAt-b.entries[id].foundAt||a.id.localeCompare(b.id))[0]?.id}
function tally(s,p){let points=0,found=0,done=0;for(const [id,e] of Object.entries(p.entries)){
 points-=e.revealed*s.hintCost+e.wrong*s.wrongCost;
 if(e.status==='found'||e.foundAt!=null){found++;points+=s.base+(s.mode==='round'&&s.players.filter(x=>(x.joinedRound??0)<=s.clues.findIndex(c=>c.id===id)).length>1&&approvedFirst(s,id)===p.id?s.bonus:0)}
 if(['found','skipped'].includes(e.status))done++;
 }return {id:p.id,name:p.name,avatar:p.avatar||null,points,found,done,total:s.clues.length}}
export function scoreboard(s){return s.players.map(p=>tally(s,p)).sort((a,b)=>b.points-a.points||b.found-a.found||a.name.localeCompare(b.name))}
export function canImage(s,actor,id){
 if(s.rules===2)return imageV2(s,actor,id);
 if(s.host===actor)return s.clues.some(c=>c.image===id)||pendingRows(s).some(p=>p.image===id);
 const p=lookup(s,actor);return !!p&&s.phase!=='lobby'&&s.clues.some(c=>c.id===current(s,p)&&c.image===id);
}
export function view(s,actor,now=Date.now()){
 if(s.rules===2)return viewV2(s,actor,now);
 const isHost=s.host===actor,p=lookup(s,actor);required(isHost||p,'Join this game first',403);
 const effective=phase(s,now),base={role:isHost?'host':'player',phase:effective,quizVersion:s.quizVersion||0,mode:s.mode,playerLimit:LIMITS.players,approval:s.approval||'manual',title:s.title,minutes:s.minutes,base:s.base,hintCost:s.hintCost,wrongCost:s.wrongCost,bonus:s.bonus,round:s.round,total:s.clues.length,deadline:effective==='active'?s.deadline:null,remaining:effective==='paused'?s.remaining:null,now,notice:s.notice,scoreboard:scoreboard(s)};
 if(isHost)return {...base,clues:s.clues,players:s.players.map(x=>({id:x.id,name:x.name,avatar:x.avatar||null})),pending:pendingRows(s),roundReady:s.players.length>0&&s.players.every(p=>['found','skipped'].includes(p.entries[s.clues[s.round]?.id]?.status))};
 const id=current(s,p),c=s.clues.find(x=>x.id===id),e=c&&p.entries[id];
 return {...base,me:tally(s,p),lastDecision:p.lastDecision||null,clue:c&&e&&effective!=='lobby'&&effective!=='finished'?{id:c.id,image:c.image,number:s.mode==='round'?s.round+1:p.order.indexOf(id)+1,hints:c.hints.slice(0,e.revealed),hintCount:c.hints.length,status:e.status,wrong:e.wrong,attempts:e.attempts,...(e.status==='quiz'?{question:{prompt:question(s,p,id).prompt,choices:question(s,p,id).choices,wrong:e.quizWrong||0}}:{})}:null};
}
export function mutate(original,actor,action,p={},ctx={}){
 const now=ctx.now??Date.now(),random=ctx.random??Math.random,s=structuredClone(original);
 if(s.rules===2)return mutateV2(s,actor,action,p,{...ctx,now,random});
 if(phase(s,now)==='review')s.phase='review';
 const ph=s.phase,host=s.host===actor,player=lookup(s,actor);
 const open=()=>required(ph==='active','The game is not accepting answers right now',409);
 const lobby=()=>required(ph==='lobby','Setup is closed',409);
 if(action==='join'){
  if(player||host)return s;
  required(s.clues.length>0,'The Quizmaster is still preparing photographs. Try the invitation again shortly.',409);
  required(['lobby','active','paused'].includes(ph),'This game has ended or is reviewing final results',409);required(s.players.length<LIMITS.players,'This game is full (10 players or teams)',409);
  const name=str(p.name,35);required(name,'Enter a player or team name');
  required(!s.players.some(x=>x.name.toLowerCase()===name.toLowerCase()),'That name is already taken',409);
  required(typeof ctx.id==='function','No player identifier',500);
  const x={actor,id:ctx.id(),name,avatar:avatar(p.avatar),order:[],entries:{},joinedRound:s.mode==='round'?s.round:0};
  if(ph!=='lobby')assign(s,x,random);
  s.players.push(x);return s;
 }
 required(host||player,'Join this game first',403);
 if(action==='add'){
  hostOnly(s,actor);lobby();required(s.clues.length<LIMITS.photos,'Maximum 12 photographs');
  required(s.uploads<LIMITS.uploads,'Photo upload limit reached');required(ctx.imageId,'Missing photograph');
  let hints=Array.isArray(p.hints)?p.hints.slice(0,3).map(h=>str(h,180)).filter(Boolean):[];const room=str(p.room,80);if(s.quizVersion){required(room&&hints[0],'Choose the room and riddle');hints=p.hintLayout===2?orderedHints(p):[hints[0],room]}
  const bank=bankId(p.bankId);required(!bank||!s.clues.some(c=>c.bankId===bank),'That saved photo is already in this game',409);s.clues.push({id:ctx.id(),image:ctx.imageId,hints,room:room||null,bankId:bank,hintLayout:p.hintLayout===2?2:null});s.uploads++;
 }else if(action==='remove'){
  hostOnly(s,actor);lobby();required(s.clues.some(c=>c.id===p.clue),'Photograph not found');s.clues=s.clues.filter(c=>c.id!==p.clue);
 }else if(action==='limit'){
  hostOnly(s,actor);lobby();s.playerLimit=LIMITS.players;
 }else if(action==='approval'){
  hostOnly(s,actor);lobby();s.approval=p.approval==='auto'?'auto':'manual';
 }else if(action==='avatar'){
  const x=playerOnly(s,actor);x.avatar=avatar(p.avatar);
 }else if(action==='kick'){
  hostOnly(s,actor);lobby();s.players=s.players.filter(x=>x.id!==p.player);
 }else if(action==='start'){
  hostOnly(s,actor);lobby();required(s.clues.length>=1,'Add at least one photograph');
  if(s.quizVersion)s.deck=shuffle(questions,random).slice(0,s.clues.length).map(([prompt,answer,...wrong])=>({prompt,answer,choices:shuffle([answer,...wrong],random)}));s.players.forEach(x=>assign(s,x,random));
  s.phase='active';s.round=0;s.deadline=s.minutes?now+s.minutes*60000:null;
 }else if(action==='pause'){
  hostOnly(s,actor);open();s.remaining=s.deadline===null?null:Math.max(0,s.deadline-now);s.deadline=null;s.phase='paused';
 }else if(action==='resume'){
  hostOnly(s,actor);required(ph==='paused','The game is not paused');s.deadline=s.remaining===null?null:now+s.remaining;s.remaining=null;s.phase='active';
 }else if(action==='notice'){
  hostOnly(s,actor);required(['active','paused','review'].includes(ph),'Game is not running');s.notice=str(p.text,200);
 }else if(['hint','submit','skip'].includes(action)){
  open();const x=playerOnly(s,actor),id=current(s,x),c=s.clues.find(c=>c.id===id),e=x.entries[id];required(c&&e&&p.clue===id&&e.status==='searching','This photograph is no longer available',409);
  if(action==='hint'){required(e.revealed<c.hints.length,'No further hints');required(p.revealed===e.revealed,'Hint already revealed',409);e.revealed++}
  if(action==='submit'){required(e.attempts<LIMITS.attempts,'No attempts remain. Skip this photograph.');required(ctx.imageId,'Take a photograph first');e.attempts++;e.status='pending';e.pending={id:ctx.id(),image:ctx.imageId,at:now}}
  if(action==='skip')e.status='skipped';
 }else if(action==='judge'){
  hostOnly(s,actor);required(['active','paused','review'].includes(ph),'Game is not accepting decisions');const x=s.players.find(p2=>p2.id===p.player),e=x?.entries[p.clue];required(e?.status==='pending'&&e.pending.id===p.submission,'This submission has already been reviewed',409);required(typeof p.accept==='boolean','Invalid decision');
  if(p.accept){e.foundAt=e.pending.at;e.status=s.quizVersion?'quiz':'found'}else{e.wrong++;e.status='searching'}x.lastDecision={accepted:p.accept,clue:p.clue,at:now};e.pending=null;
 }else if(action==='answer'){
  open();const x=playerOnly(s,actor),id=current(s,x),e=x.entries[id];required(s.quizVersion&&id===p.clue&&e?.status==='quiz','No question to answer',409);const q=question(s,x,id);required(q&&Number.isInteger(p.choice)&&p.choice>=0&&p.choice<q.choices.length,'Choose an answer');if(q.choices[p.choice]===q.answer)e.status='found';else e.quizWrong=(e.quizWrong||0)+1;
 }else if(action==='advance'){
  hostOnly(s,actor);open();required(s.mode==='round','Not a round game');required(s.players.length>0,'Waiting for the first player to join');const id=s.clues[s.round].id;required(!pendingRows(s).length,'Review pending photographs first');
  const incomplete=s.players.filter(x=>['searching','quiz'].includes(x.entries[id].status));required(!incomplete.length||p.force===true,'Some players are still searching or answering',409);incomplete.forEach(x=>x.entries[id].status='skipped');
  if(s.round+1===s.clues.length){s.phase='finished';s.deadline=null}else{s.round++;s.notice=''}
 }else if(action==='finish'){
  hostOnly(s,actor);required(['active','paused','review'].includes(ph),'Game is not running');required(!pendingRows(s).length,'Review pending photographs first');for(const x of s.players)for(const e of Object.values(x.entries))if(['searching','quiz'].includes(e.status))e.status='skipped';s.phase='finished';s.deadline=null;s.notice='';
 }else fail('Unknown action');
 return s;
}
