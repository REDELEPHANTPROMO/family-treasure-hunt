const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),crypto=require('node:crypto');
const source=fs.readFileSync('live.js','utf8'),profiles=new Map(),rooms=new Map();
const clone=v=>JSON.parse(JSON.stringify(v));
async function fetchMock(_url,opts){
 const p=JSON.parse(opts.body),t=p.token;let r=rooms.get(p.code),v;
 if(p.action==='profile_save'){profiles.set(t,{name:p.name,avatar:p.avatar,history:[],stats:{played:0,wins:0,points:0}});v=profiles.get(t)}
 else if(p.action==='profile_read')v=profiles.get(t);
 else{
  if(p.action==='create_lobby'){r={code:p.code,kind:p.kind,names:[],players:{},tokens:[],hostToken:t,limit:p.limit,open:true,invite:p.invite,round:1,generation:1,started:null,scores:{}};rooms.set(p.code,r)}
  if(!r)return {ok:false,json:async()=>({error:'Not found'})};
  if(p.action==='lobby_join'){const prof=profiles.get(t);if(!r.tokens.includes(t)){r.tokens.push(t);r.names.push(prof.name);r.players[r.tokens.length]={name:prof.name,avatar:prof.avatar,ready:false}}}
  if(p.action==='lobby_lock'){r.open=false;r.invite=p.invite}
  if(p.action==='ready')r.players[r.tokens.indexOf(t)+1].ready=true;
  if(p.action==='start')r.started='now';
  const {hostToken,tokens,...safe}=r;v={...safe,host:hostToken===t,side:tokens.includes(t)?tokens.indexOf(t)+1:null};
 }
 return {ok:true,json:async()=>clone(v)}
}
class Node{constructor(tag){this.tag=tag;this.children=[];this.hidden=false;this.value='';this.textContent='';this.open=false}append(...xs){this.children.push(...xs)}replaceChildren(...xs){this.children=xs}before(...xs){this.parent.children.splice(this.parent.children.indexOf(this),0,...xs)}setAttribute(){}addEventListener(){}showModal(){this.open=true}close(){this.open=false}get all(){return [this,...this.children.flatMap(x=>x.all)]}}
function phone(url='https://test.example/quiz.html'){
 const body=new Node('body'),main=new Node('main');main.parent=body;body.append(main);const local=new Map(),loc=new URL(url),entered=[],score={points:0,seconds:0,done:false};let tick;
 const ctx=vm.createContext({console,URL,crypto:crypto.webcrypto,location:loc,history:{replaceState(){}},document:{body,createElement:t=>new Node(t),querySelector:()=>main,hidden:false},navigator:{},localStorage:{getItem:k=>local.get(k)||null,setItem:(k,v)=>local.set(k,v),removeItem:k=>local.delete(k)},setInterval:f=>{tick=f},confirm:()=>true,prompt(){},fetch:fetchMock,Option:function(text,value){this.textContent=text;this.value=value;this.all=[this]}});
 ctx.window=ctx;vm.runInContext(fs.readFileSync('celebrate.js','utf8'),ctx);vm.runInContext(source,ctx);ctx.FamilyLive.mount({build:v=>'QUIZ1.'+v.names.join(','),enter:v=>entered.push(v),start(){},canReady:()=>true,score:()=>score,leave(){},next:()=>''});
 const find=t=>body.all.find(x=>x.textContent===t),click=async t=>{const b=find(t);assert(b,t);await b.onclick();await new Promise(r=>setImmediate(r))};
 return {ctx,local,body,main,entered,click,find,poll:async()=>{tick();await new Promise(r=>setImmediate(r))},profile:async(name,emoji)=>{const input=body.all.find(x=>x.placeholder==='Your name or team name');assert(input);input.value=name;await click(emoji);await click('Save profile')}};
}
(async()=>{
 const host=phone();const task=host.ctx.FamilyLive.create('QUIZ1.draft',['1','2','3'],0);await host.profile('Quizmaster','🦊');assert(await task);assert(host.main.hidden);const code=host.ctx.FamilyLive.remote().code;
 const a=phone();const joinA=a.ctx.FamilyLive.join(code);await a.profile('Reindeer','🐱');await joinA;await a.click('Join with my profile');
 const b=phone();const joinB=b.ctx.FamilyLive.join(code);await b.profile('Stars','🌟');await joinB;await b.click('Join with my profile');
 await host.poll();assert(host.find('Reindeer'));assert(host.find('Stars'));assert(host.find('Join as player'));await host.click('Lock players & prepare game');
 await a.poll();await b.poll();assert.equal(a.entered[0].invite,'QUIZ1.Reindeer,Stars');assert.equal(b.entered[0].side,2);assert(!a.main.hidden);await a.click('I am ready');await b.click('I am ready');await host.poll();await host.click('Start all players (2/2 ready)');assert(host.ctx.FamilyLive.remote().started);assert(host.main.hidden);assert.equal(JSON.parse(a.local.get('family-profile-v1')).name,'Reindeer');rooms.get(code).scores={'1:1':{round:1,side:1,points:8,seconds:20,done:true},'1:2':{round:1,side:2,points:10,seconds:22,done:true}};await host.poll();await a.poll();await b.poll();assert(host.find('We have a winner!'));assert(a.find('We have a winner!'));assert(b.find('You won!'));assert(host.find('Stars 🏆'));console.log('Three isolated simulated browser profiles: profile form, avatar, own-name join, spectator host, roster lock, ready and start passed.');
})().catch(e=>{console.error(e);process.exitCode=1});
