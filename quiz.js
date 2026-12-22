'use strict';
const QuizEngine=(()=>{
 const levels=['easy','medium','hard'], categories=['Mixed','Christmas','General knowledge','Riddles & puzzles','Sport','Geography','Music','Film'];
 const bank=PUZZLES.map((p,i)=>({id:'p'+i,p,category:p[4]||'Riddles & puzzles',choices:HuntQuestions.options[i]}));
 for(const [category,rows] of Object.entries(QUIZ_EXTRA))rows.forEach((r,i)=>{const [level,q,a,h,d]=r;bank.push({id:category+'-'+i,p:[level,q,a,h,category],category,choices:d?[a.split('|')[0],...d]:null})});
 const byId=new Map(bank.map(q=>[q.id,q]));
 for(const q of bank)if(!categories.includes(q.category))categories.push(q.category);
 // Aliases identify the same fact even where wording or the original topic differs.
 const aliases={'p96':'Sport-0','Sport-23':'Sport-13','Science-5':'p102','Music-4':'p97','Music-18':'p97','Film-2':'p54','Nature-0':'p99','Geography-18':'p105','Science-10':'p113','Science-6':'p117','Music-22':'Music-8','Music-24':'Music-12','General knowledge-2':'Music-2','Nature-3':'p95','Geography-19':'Geography-2'};
 const canonical=q=>q.p[1].toLowerCase().replace(/[^a-z0-9]/g,'');
 const promptIds=new Map();for(const q of bank){const norm=canonical(q);if(promptIds.has(norm))aliases[q.id]=aliases[q.id]||promptIds.get(norm);else promptIds.set(norm,q.id)}
 function fact(id){let seen=new Set();while(aliases[id]&&!seen.has(id)){seen.add(id);id=aliases[id]}return id}
 const uniqueBank=bank.filter(q=>fact(q.id)===q.id);
 function meta(q){
  const text=q.p[1].toLowerCase(),answer=q.p[2].split('|')[0].toLowerCase().replace(/^(the|a|an) /,'').replace(/[^a-z0-9 ]/g,'').trim(),legacy=q.p[5]||'',cat=q.category;
  const math=cat==='Number puzzles'||cat==='Logic'||/arithmetic|sharing|discount|difference|sequence/i.test(legacy)||(/^(?:[0-9]+(?:\.[0-9]+)?)(?:\||$)/.test(q.p[2])&&/plus|minus|multiply|divid|half|quarter|percent|\bprime\b|\bangle|square root|next number|number comes next|total of|how much.*cost|how many minutes.*until|number of minutes.*hours/i.test(text));
  const logic=cat==='Secret codes'||cat==='Riddles & puzzles'||/anagram|cipher/i.test(legacy);
  const bucket=math?'Maths':logic?'Logic & riddles':cat;
  const patterns=[['capital',/capital|capital city/],['cities',/city|town|located|island/],['water',/river|ocean|sea|lake/],['mountains',/mountain|range|volcano/],['flags',/flag|national emblem/],['animals',/animal|bird|mammal|fish|reptile|insect|frog|whale|panda/],['plants',/plant|tree|flower|leaf|fruit/],['people',/\bwho\b|person|actor|singer|director|monarch|composer/],['films',/film|movie|character|animated/],['music',/song|album|band|orchestra|instrument|composer/],['sports',/football|rugby|cricket|tennis|golf|snooker|sport/],['dates',/year|century|date|month/],['food',/dish|food|cheese|pastry|ingredient|spice/],['chemistry',/chemical|element|compound|matter|gas/],['physics',/force|energy|electric|light|sound|planet|moon/],['language',/word|letter|language|alphabet/],['tools',/tool|device|instrument|measure/],['shapes',/shape|sides|faces|angle/]];
  const subtopic=legacy&&!/trivia/i.test(legacy)?legacy:(patterns.find(([,r])=>r.test(text))?.[0]||'other');
  const entities=['frozen','harry potter','star wars','toy story','titanic','beatles','queen','mozart','vivaldi','shakespeare','jupiter','mars','moon','football','cricket','snooker','rugby','spider','zebra','elephant','piano','olympic','christmas','santa','rome','london','barcelona','new zealand','iceland','brazil'];
  const entity=entities.find(x=>text.includes(x)||answer===x)||'';
  const subject=entity||(!/^\d/.test(answer)&&answer.length>2?answer:subtopic+'-'+answer);
  return {category:cat,bucket,math,subtopic:String(subtopic),subject,level:q.p[0],fact:fact(q.id)};
 }
 const metadata=new Map(bank.map(q=>[q.id,meta(q)]));
 const weights={'General knowledge':.40,Film:.06,Music:.06,Nature:.06,Geography:.06,History:.06,'Food & drink':.06,Science:.06,Sport:.06,Maths:.055,'Logic & riddles':.045,Christmas:.02};
 function controlOrder(pool,n,seed,config,prev=[],priority=()=>0,ages={}){
  const remaining=shuffle(pool,seed),out=[],counts={},levelsUsed={},mathLimit=Math.max(1,Math.floor(n/12)),past=prev.map(id=>metadata.get(id)).filter(Boolean);let mathUsed=0;
  for(let pos=0;pos<n;pos++){
   if(!remaining.length)throw Error('Not enough unique questions');
   let min=Math.min(...remaining.map(priority)),candidates=remaining.filter(q=>priority(q)===min);
   const last=out.length?metadata.get(out[out.length-1].id):past[0],recent=[...out.slice(-2).map(q=>metadata.get(q.id)),...past.slice(0,2)].filter(Boolean);
   // Preserve unseen-first selection. Variety constraints relax only when the eligible unseen tier has no alternative.
   const keep=fn=>{const next=candidates.filter(fn);if(next.length)candidates=next};
   if(config.category==='Mixed'&&mathUsed>=mathLimit)keep(q=>!metadata.get(q.id).math);
   if(last){keep(q=>{const m=metadata.get(q.id);return !(m.math&&last.math)&&m.subject!==last.subject});if(config.category==='Mixed')keep(q=>metadata.get(q.id).category!==last.category);else keep(q=>metadata.get(q.id).subtopic!==last.subtopic)}
   keep(q=>!recent.some(m=>m.subject===metadata.get(q.id).subject));
   const score=q=>{const m=metadata.get(q.id),key=m.bucket,target=(weights[key]||.025)*(pos+1),levelTarget=(pos+1)/3;return (config.category==='Mixed'?(target-(counts[key]||0))*5:0)+(config.difficulty==='mixed'?(levelTarget-(levelsUsed[m.level]||0))*.7:0)+(last&&last.level!==m.level?0.1:0)-(ages[q.id]||0)*0.0000000000000001};
   let best=candidates[0],bestScore=score(best);for(const q of candidates.slice(1)){const v=score(q);if(v>bestScore){best=q;bestScore=v}}
   remaining.splice(remaining.indexOf(best),1);out.push(best);const m=metadata.get(best.id);counts[m.bucket]=(counts[m.bucket]||0)+1;levelsUsed[m.level]=(levelsUsed[m.level]||0)+1;if(m.math)mathUsed++;
  }
  return out
 }
 function scopeKey(c,choice=false){return c.category+'|'+c.difficulty+'|'+(choice?'choice':'all')}
 function seenFor(c,m){const start=m.cycles?.[scopeKey(c)]||0,dates=m.dates||{};return [...new Set((m.seen||[]).map(fact))].filter(id=>(dates[id]||1)>start)}
 function shuffle(a,key){a=[...a];let x=2166136261;for(const c of String(key))x=Math.imul(x^c.charCodeAt(0),16777619)>>>0;for(let i=a.length-1;i>0;i--){x=(Math.imul(x,1664525)+1013904223)>>>0;const j=x%(i+1);[a[i],a[j]]=[a[j],a[i]]}return a}
 function eligible(category){return uniqueBank.filter(q=>category==='Mixed'||q.category===category)}
 function freshPool(c){return eligible(c.category).filter(q=>c.difficulty==='mixed'||q.p[0]===c.difficulty)}
 function chooseFresh(c,seen=[],recent=[]){
  const pool=freshPool(c);if(pool.length<c.length)throw Error('Not enough unique questions. Choose more topics or fewer questions.');
  const used=new Set(seen.map(fact)),unseen=pool.filter(q=>!used.has(q.id)),take=Math.min(c.length,unseen.length),selected=take?controlOrder(unseen,take,c.series+'|'+c.round,c,recent):[],chosen=new Set(selected.map(q=>q.id));
  const reset=take<c.length;if(reset)selected.push(...controlOrder(pool.filter(q=>!chosen.has(q.id)),c.length-take,c.series+'|'+c.round+'|recycle',c,[...selected.slice(-2).reverse().map(q=>q.id),...recent]));
  return selected.map((q,i)=>({id:q.id,choices:q.choices?shuffle(q.choices,c.series+'|'+c.round+'|'+q.id):null,...(reset&&i===take?{reset:pool.map(x=>x.id)}:{})}));
 }
 function groupPlan(c,info={}){const pool=freshPool(c),n=c.variant==='different'?c.names.length:1;if(pool.length<c.length*n)throw Error('Not enough unique questions for this group. Choose Same questions or fewer questions.');let available=pool;const counts=info.counts||info,routes=Array.from({length:n});const order=Array.from({length:n},(_,i)=>i).sort((a,b)=>(info.players?.[b]?.seen?.length||0)-(info.players?.[a]?.seen?.length||0));
  for(const i of order){const player=n>1?info.players?.[i]:null,seen=player?new Set(player.seen.map(fact)):null;const recent=player?.recent||info.recent||[];const result=controlOrder(available,c.length,c.series+'|'+c.round+'|'+i,c,recent,q=>seen?(seen.has(q.id)?1:0):(counts[q.id]||0),info.ages||{});routes[i]=result.map(q=>q.id);const used=new Set(result.map(q=>q.id));available=available.filter(q=>!used.has(q.id))}
  return routes;
 }
 function deck(config,key){
  const [level,format]=key.split(':');
  const pool=eligible(config.category).filter(q=>q.p[0]===level&&(format==='choice')===!!q.choices);
  const groups={};for(const q of pool){const type=q.category+'|'+(q.p[5]||'trivia');(groups[type]??=[]).push(q)}
  const lists=shuffle(Object.keys(groups),config.series+'|'+key).map(g=>shuffle(groups[g],config.series+'|'+key+'|'+g));
  const output=[];while(lists.some(a=>a.length))for(const a of lists)if(a.length)output.push(a.shift());
  return output;
 }
 function plan(config){
  if(config.fresh){return {routes:config.fresh.map(r=>r.map(id=>{const q=byId.get(id);return {id,choices:q.choices?shuffle(q.choices,config.series+'|'+config.round+'|'+id):null}})),next:{...config.offsets}}}
  const count=config.variant==='different'?config.names.length:1, routes=Array.from({length:count},()=>[]),used={},next={...config.offsets},decks={};
  for(const level of levels)for(const format of ['choice','written']){const k=level+':'+format;decks[k]=deck(config,k)}
  for(let pos=0;pos<config.length;pos++){
   const level=config.difficulty==='mixed'?levels[(pos+config.round-1)%3]:config.difficulty;
   const preferred=(pos+Math.floor(pos/3))%3===1?'choice':'written';
   const available=k=>decks[k].length-(used[k]||0)>=count;
   let key=level+':'+preferred;if(!available(key))key=level+':'+(preferred==='choice'?'written':'choice');
   if(!available(key))throw Error('Not enough distinct '+level+' questions for this setup. Choose fewer questions, Same questions, or Mixed topics.');
   const pool=decks[key],start=next[key]||0;
   for(let t=0;t<count;t++){const q=pool[(start+t)%pool.length];routes[t].push({id:q.id,choices:q.choices?shuffle(q.choices,config.series+'|'+config.round+'|'+q.id):null})}
   used[key]=(used[key]||0)+count;next[key]=start+count;
  }
  if(config.length>1&&(!routes[0].some(q=>q.choices)||!routes[0].some(q=>!q.choices)))throw Error('This setup cannot provide both written and multiple-choice questions. Try Mixed topics or difficulty.');
  return {routes:routes.map((r,i)=>shuffle(r,config.series+'|round'+config.round+'|side'+i)),next};
 }
 function valid(c){
  if(!c||!['solo','coop','individual','team'].includes(c.mode)||!['same','different'].includes(c.variant)||!categories.includes(c.category)||!['mixed',...levels].includes(c.difficulty))return false;
  if(!Array.isArray(c.names)||c.names.length<(['solo','coop'].includes(c.mode)?1:2)||c.names.length>(['solo','coop'].includes(c.mode)?1:c.mode==='team'?4:10)||c.names.some(n=>typeof n!=='string'||!n.trim()||n.length>35)||new Set(c.names.map(n=>n.trim().toLowerCase())).size!==c.names.length)return false;
  if(c.secondsPerQuestion!==undefined&&![0,5,10,15,20,25,30,45,60].includes(c.secondsPerQuestion))return false;
  if(!Number.isInteger(c.length)||c.length<2||c.length>30||!Number.isInteger(c.minutes)||c.minutes<0||c.minutes>180||!Number.isSafeInteger(c.round)||c.round<1||c.round>10000||typeof c.series!=='string'||!/^[-\w]{1,80}$/.test(c.series)||!c.offsets||typeof c.offsets!=='object'||Array.isArray(c.offsets))return false;
  if(c.fresh!==undefined){const n=c.variant==='different'?c.names.length:1,allowed=new Set(bank.filter(q=>(c.category==='Mixed'||q.category===c.category)&&(c.difficulty==='mixed'||q.p[0]===c.difficulty)).map(q=>q.id));if(!Array.isArray(c.fresh)||c.fresh.length!==n||c.fresh.some(r=>!Array.isArray(r)||r.length!==c.length||r.some(id=>!allowed.has(id)))||new Set(c.fresh.flat()).size!==c.length*n)return false;}
  return Object.entries(c.offsets).every(([k,v])=>/^(easy|medium|hard):(choice|written)$/.test(k)&&Number.isSafeInteger(v)&&v>=0&&v<=1e12);
 }
 function encode(c){const bytes=new TextEncoder().encode(JSON.stringify(c));let s='';for(const b of bytes)s+=String.fromCharCode(b);return 'QUIZ1.'+btoa(s).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'')}
 function decode(s){try{if(typeof s!=='string'||s.length>20000||!/^QUIZ1\.[A-Za-z0-9_-]+$/.test(s))return null;const raw=atob(s.slice(6).replace(/-/g,'+').replace(/_/g,'/'));const c=JSON.parse(new TextDecoder().decode(Uint8Array.from(raw,b=>b.charCodeAt(0))));if(!valid(c))return null;plan(c);return c}catch{return null}}
 function answer(q,raw){const p=byId.get(q.id).p;return q.choices?raw===p[2].split('|')[0]:HuntQuestions.matches(raw,p)}
 function points(entries){return entries.reduce((sum,e)=>sum+(e.correct?2:-1)-(e.hint?1:0),0)}
 function breakdown(entries,length,pendingHint=false){
  const correct=entries.filter(e=>e.correct).length,wrong=entries.filter(e=>!e.correct&&!e.skip).length,skipped=entries.filter(e=>e.skip&&!e.timeout).length,timedOut=entries.filter(e=>e.timeout).length,hints=entries.filter(e=>e.hint).length+Number(!!pendingHint);
  return {correct,wrong,skipped,timedOut,hints,unanswered:Math.max(0,length-entries.length),total:points(entries)-Number(!!pendingHint)};
 }
 return {categories,bank,byId,plan,valid,encode,decode,answer,points,breakdown,chooseFresh,groupPlan,freshPool,fact,metadata,scopeKey,seenFor,controlOrder,weights};
})();
window.QuizEngine=QuizEngine;
(function(){
 const E=QuizEngine,$=id=>document.getElementById(id),root=$('quizApp');
 if(!root)return;
 const KEY='sharpe-family-quiz-v1',INV=KEY+'-invites',HIST=KEY+'-history';
 const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const get=(k,d)=>{try{return JSON.parse(localStorage.getItem(k))??d}catch{return d}};
 let storageError=false;
 function put(k,v){try{localStorage.setItem(k,JSON.stringify(v));return true}catch{storageError=true;return false}}
 const blank=()=>({stage:'home'});let s=get(KEY,blank()),draft=null;
 if(!s||typeof s.stage!=='string')s=blank();
 const memoryKey=()=>KEY+'-seen-'+(FamilyLive.questionIdentity?.()||'guest');
 function normalizeMemory(m){m=m||{};m.seen=[...new Set((m.seen||[]).map(E.fact))];m.pending=m.pending||[];m.dates=m.dates||{};for(const id of m.seen)m.dates[id]=Math.max(m.dates[id]||0,1);m.cycles=m.cycles||{};m.recent=(m.recent||[]).map(E.fact);return m}
 function memory(){return normalizeMemory(get(memoryKey(),{}))}
 // Local play is never blocked by a slow or unavailable Supabase connection.
 async function syncMemory(pull=true){if(!navigator.onLine||!FamilyLive.questionIdentity?.())return;await Promise.race([FamilyLive.syncQuestions(pull),new Promise(resolve=>setTimeout(resolve,1200))])}
 function markQuestion(){if(s.stage!=='play'||!s.route?.[s.index])return;const item=s.route[s.index],key=memoryKey(),m=memory(),stamp=s.config.series+':'+s.config.round+':'+s.index;if(s.lastSeenStamp===stamp)return;
  const id=E.fact(item.id),scope=E.scopeKey(c()),pool=E.freshPool(c()),seen=new Set(E.seenFor(c(),m)),now=Math.max(Date.now()*1000,...Object.values(m.dates).map(x=>Number(x)||0))+1;
  if(pool.length&&pool.every(q=>seen.has(q.id)))m.cycles[scope]=now-1;
  if(!m.seen.includes(id))m.seen.push(id);m.dates[id]=now;m.recent=[id,...m.recent.filter(x=>x!==id)].slice(0,6);
  if(FamilyLive.questionIdentity?.())m.pending.push({id,category:c().category,difficulty:c().difficulty,event:stamp});
  if(put(key,m))s.lastSeenStamp=stamp;if(FamilyLive.questionIdentity?.())FamilyLive.syncQuestions(false)
 }
 function save(){markQuestion();put(KEY,s);window.FamilyLive?.update()}
 function move(stage){s.stage=stage;save();render();window.FamilyLive?.paint();window.scrollTo(0,0)}
 const panel=body=>'<section class="panel">'+body+'</section>';
 const button=(id,label,cls='full',disabled=false)=>'<button id="'+id+'" class="'+cls+'" '+(disabled?'disabled':'')+'>'+esc(label)+'</button>';
 const select=(id,rows,value)=>'<select id="'+id+'">'+rows.map(a=>{const [v,l]=Array.isArray(a)?a:[a,a];return '<option value="'+esc(v)+'" '+(String(v)===String(value)?'selected':'')+'>'+esc(l)+'</option>'}).join('')+'</select>';
 const options=arr=>arr.map(n=>[n,n]);
 const input=(id,value,type='text',attrs='')=>'<input id="'+id+'" type="'+type+'" value="'+esc(value)+'" '+attrs+'>';
 const label=(id,txt)=>'<label for="'+id+'">'+esc(txt)+'</label>';
 const msg=()=>'<p id="qFeedback" class="error" hidden role="alert"></p>';
 const error=text=>{const e=$('qFeedback');if(e){e.hidden=false;e.textContent=text}};
 const on=(id,fn,type='click')=>$(id)?.addEventListener(type,fn);
 const history=()=>get(HIST,[]);
 const invites=()=>get(INV,[]).filter(t=>E.decode(t));
 function remember(token){put(INV,[token,...invites().filter(t=>t!==token)].slice(0,50))}
 const c=()=>s.config;
 const single=m=>m==='solo'||m==='coop';
 const labelMode=m=>({solo:'Solo quiz',coop:'Local Multiplayer (cooperative)',individual:'Individual competition',team:'Team competition'}[m]);
 const tokenLink=token=>new URL('quiz.html?quiz='+encodeURIComponent(token),location.href).href;
 function shareText(txt){if(navigator.share)return navigator.share({title:'Sharpe Family Quiz',text:txt}).catch(e=>{if(e.name!=='AbortError')copy(txt)});return copy(txt)}
 async function copy(txt){try{await navigator.clipboard.writeText(txt);const e=$('copyStatus');if(e)e.textContent='Copied.'}catch{window.prompt('Copy this:',txt)}}
 function makeDraft(mode){FamilyLive.forget();
  const old=c()?.mode===mode?c().names:null; draft={mode,variant:'same',category:'Mixed',difficulty:'mixed',length:10,minutes:0,secondsPerQuestion:0,names:old|| (mode==='solo'?[FamilyLive.profileName?.()||'Player']:mode==='coop'?['Family']:mode==='team'?['Team 1','Team 2']:['Player 1','Player 2'])};s={stage:'setup',draft};save();render()
 }
 function readDraft(){
  const count=single(draft.mode)?1:Number($('qCount').value);
  draft={...draft,category:$('qCategory').value,difficulty:$('qDifficulty').value,length:Number($('qLength').value),minutes:$('qMinutes').value===''?NaN:Number($('qMinutes').value),secondsPerQuestion:Number($('qQuestionSeconds').value),variant:single(draft.mode)?'same':$('qVariant').value,names:Array.from({length:count},(_,i)=>$('qName'+i)?.value??(draft.mode==='team'?'Team ':'Player ')+(i+1))};
  s.draft=draft;save();return draft;
 }
 async function prepare(){
  if(!navigator.onLine&&!single(draft.mode))return error('This mode needs an internet connection. Choose Solo or Local Multiplayer to play offline.');
  const d=readDraft(),config={...d,names:(FamilyLive.profileEnabled&&!single(d.mode)?d.names.slice(0,2):d.names).map(n=>n.trim()),series:('q-'+Date.now().toString(36)+'-'+Math.random().toString(36).slice(2,10)),round:1,offsets:{}};
  if(!E.valid(config))return error('Enter unique non-empty names, 2–30 questions and a time limit of 0–180 minutes.');
  if(single(config.mode))await syncMemory();
  try{if(single(config.mode)){config.fresh=[E.chooseFresh(config,E.seenFor(config,memory()),memory().recent).map(q=>q.id)]}else if(FamilyLive.profileEnabled){config.fresh=E.groupPlan(config)}else E.plan(config)}catch(e){let smaller=0;for(let n=config.length-1;n>=2;n--){try{E.plan({...config,length:n});smaller=n;break}catch{}}return error(e.message+(smaller?' With your other settings, try '+smaller+' questions.':''))}
  s={stage:'lobby',config,token:E.encode(config),host:true,side:0};if(config.mode==='solo'){start();return}remember(s.token);move('lobby');if(!single(config.mode))await FamilyLive.create(s.token,d.names,0);render()
 }
 function joinToken(raw){if(FamilyLive.codeFrom(raw)){FamilyLive.join(raw);return}FamilyLive.forget();
  let token=String(raw||'').trim();if(!E.decode(token)){try{token=new URL(token).searchParams.get('quiz')||''}catch{}}
  const config=E.decode(token);if(!config){if(s.stage!=='join'){s={stage:'join'};move('join')}return error('Paste a valid quiz invitation link or code.')}
  if(s.token===token&&['lobby','play','review','result'].includes(s.stage)){render();return}
  if(['play','review'].includes(s.stage)&&!confirm('Replace the unfinished quiz on this phone?'))return;
  s={stage:'lobby',config,token,host:false,side:-1};remember(token);move('lobby')
 }
 function start(remoteStart=false){
  if(FamilyLive.active()&&!remoteStart){FamilyLive.ready();return}
  const side=single(c().mode)?0:remoteStart?s.side:Number($('qSide').value);
  if(!Number.isInteger(side)||side<0||side>=c().names.length)return error('Choose your name or team.');
  if(history().some(h=>h.series===c().series&&h.round===c().round&&h.side===side))return error('This participant already has a saved result for this round. Join the next round instead.');
  const plan=single(c().mode)?null:E.plan(c());s.side=side;s.route=single(c().mode)?E.chooseFresh(c(),E.seenFor(c(),memory()),memory().recent):plan.routes[c().variant==='different'?side:0];s.lastSeenStamp=null;s.entries=[];s.index=0;s.hint=false;s.started=Date.now();s.questionStarted=s.started;s.finished=null;s.response=null;move('play')
 }
 function scoreBreakdown(){return E.breakdown(s.entries||[],c()?.length||0,s.stage==='play'&&s.hint||s.stage==='result'&&s.pendingPenalty)}
 function score(){return scoreBreakdown().total}
 function rules(open=false){return '<details class="quiz-scoring" '+(open?'open':'')+'><summary>How points work</summary><table><tbody><tr><td>Correct answer</td><td>+2</td></tr><tr><td>Wrong answer</td><td>−1</td></tr><tr><td>Skip question / question time expires</td><td>−1</td></tr><tr><td>Reveal a hint</td><td>−1</td></tr><tr><td>Unanswered when round ends</td><td>0</td></tr></tbody></table><p class="muted">Hint deductions are added to the answer score: a correct answer with a hint earns +1; a wrong, skipped or timed-out answer with a hint costs −2. An unused question scores zero, but any hint already revealed still costs one point.</p></details>'}
 function pointText(n){return n>0?'+'+n:n<0?'−'+Math.abs(n):'0'}
 function breakdownTable(b){const rows=[['Correct answers',b.correct,2],['Wrong answers',b.wrong,-1],['Skipped questions',b.skipped,-1],['Question timeouts',b.timedOut||0,-1],['Hints used',b.hints,-1],['Unanswered questions',b.unanswered,0]];return '<div class="score-scroll"><table class="quiz-breakdown"><thead><tr><th>Action</th><th>Count</th><th>Points each</th><th>Subtotal</th></tr></thead><tbody>'+rows.map(([label,count,rate])=>'<tr><td>'+label+'</td><td>'+count+'</td><td>'+pointText(rate)+'</td><td>'+pointText(count*rate)+'</td></tr>').join('')+'<tr class="quiz-total"><th colspan="3">Final score</th><td><strong>'+b.total+'</strong></td></tr></tbody></table></div>'}
 function scoreFeedback(e){const answerPoints=e.correct?2:-1;return '<div class="quiz-point-feedback">'+(e.timeout?'Time expired: ':'Answer: ')+'<strong>'+pointText(answerPoints)+' point'+(Math.abs(answerPoints)===1?'':'s')+'</strong>'+(e.hint?' · Hint: −1 point · <strong>Question total: '+pointText(answerPoints-1)+'</strong>':'')+'</div>'}
 function seconds(){return Math.max(0,Math.floor(((s.finished||Date.now())-s.started)/1000))}
 function timeText(n){return Math.floor(n/60)+':'+String(n%60).padStart(2,'0')}
 function expired(){return c()?.minutes>0&&Date.now()-s.started>=c().minutes*60000}
 function questionLeft(){return c()?.secondsPerQuestion?Math.max(0,Math.ceil(((s.questionStarted||s.started)+c().secondsPerQuestion*1000-Date.now())/1000)):null}
 function questionExpired(){return s.stage==='play'&&questionLeft()===0}
 function finish(){
  if(s.stage==='result')return;s.pendingPenalty=s.stage==='play'&&s.hint;s.finished=c().minutes&&expired()?s.started+c().minutes*60000:Date.now();
  const record={mode:c().mode,series:c().series,round:c().round,side:s.side,name:c().names[s.side],points:score(),seconds:seconds(),length:c().length,answered:s.entries.length,breakdown:scoreBreakdown()};
  put(HIST,[record,...history().filter(h=>!(h.series===record.series&&h.round===record.round&&h.side===record.side))]);window.FamilyLive?.archive?.({gameId:record.series+':'+record.round+':'+record.side,points:record.points,seconds:record.seconds});move('result')
 }
 function submit(raw,skip=false){
  if(s.stage!=='play')return;if(expired())return finish();
  const timeout=questionExpired();return settle(timeout?'':raw,timeout||skip,timeout);
 }
 function settle(raw,skip=false,timeout=false){
  if(s.stage!=='play')return;
  if(!skip&&!String(raw||'').trim())return error('Enter an answer first.');
  const item=s.route[s.index];if(item.choices&&!skip&&!item.choices.includes(raw))return;
  const correct=!skip&&E.answer(item,String(raw));window.FamilySound?.play(correct?'correct':'wrong');
  s.entries.push({id:item.id,answer:skip?'':String(raw),correct,hint:!!s.hint,skip,timeout});s.response={correct,skip,timeout};move('review')
 }
 function next(){if(s.stage!=='review')return;if(s.index+1>=s.route.length||expired())return finish();s.index++;s.hint=false;s.response=null;s.questionStarted=Date.now();move('play')}
 function roundRecords(){return history().filter(h=>h.series===c().series&&h.round===c().round)}
 function saveOthers(){
  const records=[];for(let i=0;i<c().names.length;i++){if(i===s.side)continue;const p=$('qScore'+i).value,m=$('qTime'+i).value;if(p===''&&m==='')continue;const points=Number(p),sec=Number(m);if(p===''||m===''||!Number.isInteger(points)||points>c().length*2||points< -c().length*2||!Number.isInteger(sec)||sec<0)return error('Enter whole scores and elapsed seconds for each completed participant.');records.push({series:c().series,round:c().round,side:i,name:c().names[i],points,seconds:sec,length:c().length})}
  const other=history().filter(h=>!records.some(r=>r.series===h.series&&r.round===h.round&&r.side===h.side));put(HIST,[...records,...other]);render()
 }
 function leaderboard(){
  const h=history().filter(r=>r.series===c().series);
  const rounds=[...new Set(h.map(r=>r.round))].sort((a,b)=>a-b), rows=c().names.map((name,i)=>{const own=h.filter(r=>r.side===i);return {name,i,total:own.reduce((sum,r)=>sum+r.points,0),time:own.reduce((sum,r)=>sum+r.seconds,0),played:own.length}}).sort((a,b)=>b.total-a.total||a.time-b.time);
  const complete=roundRecords().length===c().names.length;
  const win=complete?[...roundRecords()].sort((a,b)=>b.points-a.points||a.seconds-b.seconds)[0]:null;const winners=win?roundRecords().filter(r=>r.points===win.points&&r.seconds===win.seconds).map(r=>r.name).join(' / '):'';
  return '<h2>Scoreboard</h2><p class="muted">'+(complete?(single(c().mode)?'Round '+c().round+' complete.':'Round '+c().round+' winner: '+esc(winners)):'Awaiting '+(c().names.length-roundRecords().length)+' result(s).')+'</p><div class="score-scroll"><table class="quiz-scoreboard"><thead><tr><th>Player / team</th>'+rounds.map(r=>'<th>R'+r+'</th>').join('')+'<th>Total</th></tr></thead><tbody>'+rows.map(r=>'<tr><td>'+esc(r.name)+'</td>'+rounds.map(n=>'<td>'+(h.find(x=>x.side===r.i&&x.round===n)?.points??'—')+'</td>').join('')+'<td><strong>'+r.total+'</strong></td></tr>').join('')+'</tbody></table></div><p class="muted">'+(single(c().mode)?'Your scores for this quiz series.':'Highest score wins; shortest time breaks ties. Scores entered on this phone only.')+'</p>'
 }
 async function nextRound(){
  if(single(c().mode)&&FamilyLive.questionIdentity?.())await syncMemory();
  if(!single(c().mode)&&roundRecords().length!==c().names.length)return error('Enter all participants’ results before carrying scores forward.');
  const config={...c(),round:c().round+1,offsets:single(c().mode)?{}:E.plan(c()).next};delete config.fresh;try{if(single(c().mode))config.fresh=[E.chooseFresh(config,E.seenFor(config,memory()),memory().recent).map(q=>q.id)];else E.plan(config)}catch(e){let smaller=0;for(let n=config.length-1;n>=2;n--){try{E.plan({...config,length:n});smaller=n;break}catch{}}return error(e.message+(smaller?' With your other settings, try '+smaller+' questions.':''))}
  s={stage:'lobby',config,token:E.encode(config),host:true,side:s.side};remember(s.token);move('lobby')
 }
 function clearQuizHistory(){
  if(!history().length)return;
  if(!confirm('Clear every saved quiz score on this phone? The treasure hunt scores and saved invitations will not be affected.'))return;
  put(HIST,[]);render()
 }
 function resetSeries(){
  if(!s.host||s.stage!=='result')return;
  if(!confirm('Reset this competition to zero and start a new round 1? The saved scores for this competition on this phone will be removed. Share the new invitation with everyone.'))return;
  const old=c().series,config={...c(),series:'q-'+Date.now().toString(36)+'-'+Math.random().toString(36).slice(2,10),round:1,offsets:{}},side=s.side;
  put(HIST,history().filter(h=>h.series!==old));put(INV,invites().filter(t=>E.decode(t)?.series!==old));
  s={stage:'lobby',config,token:E.encode(config),host:true,side};remember(s.token);move('lobby')
 }
 function menu(){FamilyLive.forget();s=blank();move('home')}
 function layoutQuiz(){
  const playing=['play','review'].includes(s.stage),online=$('liveOnline'),profile=document.querySelector('.profile-bar');
  root.classList.toggle('quiz-playing',playing);
  if(!online||!profile)return;
  // Put the quiz first during every active round, including resumed online rounds.
  // Preserve the original lobby/results order and keep the same live DOM nodes.
  if(playing){if(root.nextElementSibling!==online||online.nextElementSibling!==profile)root.after(online,profile)}
  else if(profile.nextElementSibling!==online||online.nextElementSibling!==root)root.before(profile,online);
 }
 function render(){
  window.FamilyCelebrate?.title('Family & Pub Quiz','?');
  let out='';
  if(s.stage==='home'){
   out='<div class="quiz-home"><section class="hero"><div class="eyebrow">ALL-YEAR PARTY GAME</div><h1>Family &amp; Pub Quiz</h1><p>Gather around the table, pick a topic and test your knowledge.</p></section>'+panel('<h2>How are you playing?</h2><div class="quiz-mode"><button id="qSolo"><strong>Solo quiz</strong><small>Play on your own · works offline.</small></button><button id="qCoop"><strong>Local Multiplayer</strong><small>Everyone plays together on one phone · works offline.</small></button><button id="qIndividual"><strong>Individual competition</strong><small>Each player uses their own phone · internet required.</small></button><button id="qTeam"><strong>Team competition</strong><small>One phone per team · internet required.</small></button></div><div class="stack quiz-actions">'+button('qJoin','Join a quiz','ghost full')+button('qHistory','Saved quiz scores','ghost full')+'<a class="quiz-link" href="./?menu=1">Return to Family Games</a></div>')+'</div>';
  }else if(s.stage==='history'){
   const list=history();out=panel('<h2>Saved quiz scores</h2><p class="muted">Results saved on this phone.</p>'+(list.length?'<div class="score-scroll"><table><thead><tr><th>Player / team</th><th>Round</th><th>Score</th><th>Time</th></tr></thead><tbody>'+list.map(r=>'<tr><td>'+esc(r.name)+'</td><td>'+r.round+'</td><td>'+r.points+'</td><td>'+timeText(r.seconds)+'</td></tr>').join('')+'</tbody></table></div>'+list.filter(r=>r.breakdown).map(r=>'<details class="quiz-scoring"><summary>'+esc(r.name)+' · Round '+r.round+' · '+r.points+' points</summary>'+breakdownTable(r.breakdown)+'</details>').join(''):'<p>No completed rounds yet.</p>')+'<div class="stack quiz-actions">'+(list.length?button('qClearHistory','Clear all saved quiz scores','danger full'):'')+button('qMenu','Back','ghost full')+'</div>');
  }else if(s.stage==='setup'){
   draft=s.draft||draft;
   const max=draft.mode==='team'?4:10;
   out=panel('<h2>'+esc(labelMode(draft.mode))+'</h2><div class="quiz-form">'+(single(draft.mode)?'':label('qCount',draft.mode==='team'?'Maximum teams':'Maximum players')+select('qCount',options(Array.from({length:max-1},(_,i)=>i+2)),draft.names.length))+'<div '+(single(draft.mode)?'':'hidden')+'>'+draft.names.map((n,i)=>label('qName'+i,draft.mode==='solo'?'Your name':single(draft.mode)?'Group name':(draft.mode==='team'?'Team ':'Player ')+(i+1))+input('qName'+i,n,'text','maxlength="35"')).join('')+'</div>'+(single(draft.mode)?'':'<p class="muted">Players choose their own name and avatar when they join.</p>')+label('qCategory','Question topic')+select('qCategory',E.categories,draft.category)+label('qDifficulty','Difficulty')+select('qDifficulty',[['mixed','Mixed'],['easy','Easy'],['medium','Medium'],['hard','Hard']],draft.difficulty)+label('qLength','Questions per round')+input('qLength',draft.length,'number','min="2" max="30" step="1"')+label('qMinutes','Time limit (minutes, 0 = no limit)')+input('qMinutes',draft.minutes,'number','min="0" max="180" step="1"')+label('qQuestionSeconds','Time per question')+select('qQuestionSeconds',[[0,'No question timer'],...[5,10,15,20,25,30,45,60].map(n=>[n,n+' seconds'])],draft.secondsPerQuestion||0)+(single(draft.mode)?'':label('qVariant','Question allocation')+select('qVariant',[['same','Same questions for everyone'],['different','Different but balanced questions']],draft.variant))+msg()+'<p class="muted">Questions are remembered between games. New questions are preferred until the selected pool is exhausted. Mixed favours general knowledge and varied trivia, with minimal maths while fresh alternatives remain.</p>'+rules(true)+'<div class="stack">'+button('qPrepare',draft.mode==='solo'?'Start solo quiz':'Create quiz')+button('qMenu','Back','ghost full')+'</div></div>');
  }else if(s.stage==='join'){
   out=panel('<h2>Join a quiz</h2>'+label('qInvite','Paste the invitation link or code')+input('qInvite','')+label('qSaved','Saved invitations')+select('qSaved',[['','Select a saved quiz'],...invites().map(t=>{const i=E.decode(t);return [t,i.names.join(' / ')+' · round '+i.round+' · '+i.category]})],'')+msg()+'<div class="stack quiz-actions">'+button('qOpen','Open quiz')+button('qMenu','Back','ghost full')+'</div>');
  }else if(s.stage==='lobby'){
   out=panel('<h2>Round '+c().round+' · '+esc(labelMode(c().mode))+'</h2><div class="invite-summary"><div><small>Topic</small><strong>'+esc(c().category)+'</strong></div><div><small>Questions</small><strong>'+c().length+'</strong></div><div><small>Difficulty</small><strong>'+esc(c().difficulty)+'</strong></div><div><small>Timer</small><strong>'+(c().minutes?c().minutes+' min':'No limit')+'</strong></div><div><small>Per question</small><strong>'+(c().secondsPerQuestion?c().secondsPerQuestion+' sec':'No limit')+'</strong></div></div>'+(single(c().mode)?'':(s.host?'<p>Send the same link to every participant. They each choose their own name. Start together.</p><div class="stack">'+button('qShare','Share quiz link')+button('qCopy','Copy quiz link','secondary full')+'<p id="copyStatus" class="muted"></p></div>':'<p>Choose your name or team and wait until everyone is ready.</p>')+label('qSide','Playing as')+select('qSide',[[-1,'Choose your name or team'],...c().names.map((n,i)=>[i,n])],s.side))+msg()+rules(true)+'<div class="stack quiz-actions">'+button('qStart','Start round')+button('qMenu','Back to quiz menu','ghost full')+'</div><p class="muted">'+(single(c().mode)?'Start whenever you’re ready.':'The host starts the online round when everyone is ready.')+' Each question timer starts when it appears.</p>');
  }else if(s.stage==='play'||s.stage==='review'){
   const item=s.route[s.index],q=E.byId.get(item.id),p=q.p,review=s.stage==='review';
   const controls=review?'<div class="'+(s.response.correct?'good':'hint')+'">'+(s.response.correct?'Correct!':s.response.timeout?'Time’s up!':s.response.skip?'Skipped.':'Not quite.')+' The answer is <strong>'+esc(p[2].split('|')[0])+'</strong>.</div>'+scoreFeedback(s.entries[s.entries.length-1])+button('qNext',s.index+1===c().length?'Finish round':'Next question'):
    (item.choices?'<div class="stack quiz-choices">'+item.choices.map((v,i)=>button('qChoice'+i,v,'full')).join('')+'</div>':label('qAnswer','Your answer')+input('qAnswer','','text','autocomplete="off"')+'<p class="muted">Minor spelling mistakes are accepted where possible.</p>'+button('qSubmit','Submit answer'))+msg()+'<div class="stack quiz-actions">'+(s.hint?'<div class="hint">'+esc(p[3])+'</div>':button('qHint','Reveal hint (−1 point)','ghost full'))+button('qSkip','Skip question (−1 point)','ghost full')+'</div>';
   const status='<section class="live-header"><div><small>Score</small><strong>'+score()+' pts</strong></div><div><small>Question</small><strong>'+(s.index+1)+'/'+c().length+'</strong></div><div><small>'+(c().minutes?'Time left':'Elapsed')+'</small><strong id="qClock">—</strong></div></section><div class="quiz-progress"><span style="width:'+Math.round((s.index+(review?1:0))/c().length*100)+'%"></span></div>';
   out=panel('<h2 class="quiz-question">'+esc(p[1])+'</h2><p class="muted quiz-question-meta">'+esc(c().names[s.side])+' · '+esc(q.category)+' · '+esc(p[0])+'</p>'+status+(!review&&c().secondsPerQuestion?'<div class="quiz-question-timer" id="qQuestionTimer"><span>Time to answer</span><strong id="qQuestionClock">'+questionLeft()+'s</strong></div>':'')+controls+rules())+button('qQuit','End quiz','ghost full');
  }else if(s.stage==='result'){
   const own=roundRecords().find(r=>r.side===s.side);
   out='<section class="hero center quiz-result"><div class="eyebrow">ROUND '+c().round+' COMPLETE</div><h1>'+esc(c().names[s.side])+'</h1><div class="comp-score">'+score()+' <small>points</small></div><p>'+s.entries.filter(e=>e.correct).length+' correct of '+c().length+' · '+timeText(seconds())+' ('+seconds()+' seconds)</p></section>'+panel('<h2>How your score was calculated</h2>'+breakdownTable(scoreBreakdown())+'<div class="stack quiz-actions">'+button('qResultShare','Share my score','secondary full')+'<p id="copyStatus" class="muted"></p></div>')+(FamilyLive.active()?'':single(c().mode)?panel(leaderboard()):panel(leaderboard()+(s.host?'<h3>Enter other results</h3>'+c().names.map((n,i)=>{if(i===s.side)return '';const r=roundRecords().find(x=>x.side===i);return '<fieldset class="result-entry"><legend>'+esc(n)+'</legend><div class="two"><div>'+label('qScore'+i,'Score')+input('qScore'+i,r?.points??'','number','step="1"')+'</div><div>'+label('qTime'+i,'Elapsed seconds')+input('qTime'+i,r?.seconds??'','number','min="0" step="1"')+'</div></div></fieldset>'}).join('')+button('qSaveScores','Save scores'):'<p class="muted">Send your result to the organiser for the overall leaderboard.</p>')))+panel('<h2>Review answers</h2>'+s.entries.map((e,i)=>{const p=E.byId.get(e.id).p;return '<div class="quiz-review"><strong>'+(i+1)+'. '+esc(p[1])+'</strong><small>Your answer: '+esc(e.answer||(e.timeout?'Time expired':'Skipped'))+'</small><small>Correct answer: '+esc(p[2].split('|')[0])+'</small><small>Points: '+pointText(E.points([e]))+(e.hint?' (includes hint deduction)':'')+'</small></div>'}).join(''))+panel(msg()+'<div class="stack">'+(s.host?button('qCarry','Continue to round '+(c().round+1)):button('qJoin','Join the next round'))+button('qNew','New quiz','secondary full')+(s.host?button('qResetSeries','Reset this competition’s scores','danger full'):'')+button('qMenu','Quiz menu','ghost full')+'</div>');
  }else{s=blank();return render()}
  if(s.stage==='result'&&!FamilyLive.active()&&window.FamilyCelebrate){const rows=roundRecords();if(single(c().mode)||rows.length===c().names.length){const result=window.FamilyCelebrate.rank(rows,s.side);out=window.FamilyCelebrate.markup(result,'quiz:'+c().series+':'+c().round,single(c().mode))+out}}
  layoutQuiz();
  root.innerHTML=out+(storageError?'<p class="error">Browser storage unavailable; progress may not survive a refresh.</p>':'');
  on('qSolo',()=>makeDraft('solo'));on('qCoop',()=>makeDraft('coop'));on('qIndividual',()=>makeDraft('individual'));on('qTeam',()=>makeDraft('team'));
  on('qJoin',()=>move('join'));on('qHistory',()=>move('history'));on('qOpen',()=>joinToken($('qInvite').value||$('qSaved').value));on('qSaved',()=>{$('qInvite').value=$('qSaved').value},'change');on('qMenu',menu);on('qNew',()=>makeDraft(c().mode));
  on('qCount',()=>{readDraft();render()},'change');on('qPrepare',async()=>{const b=$('qPrepare');b.disabled=true;try{await prepare()}finally{b.disabled=false}});on('qShare',()=>FamilyLive.active()?FamilyLive.share():shareText(tokenLink(s.token)));on('qCopy',()=>FamilyLive.active()?FamilyLive.share():copy(tokenLink(s.token)));on('qStart',()=>start());
  on('qSubmit',()=>submit($('qAnswer').value));on('qAnswer',e=>{if(e.key==='Enter')submit(e.target.value)},'keydown');if(s.stage==='play'){const item=s.route[s.index];(item.choices||[]).forEach((v,i)=>on('qChoice'+i,()=>submit(v)))}
  on('qHint',()=>{if(s.stage==='play'&&expired())return finish();if(questionExpired())return settle('',true,true);if(s.stage==='play'&&!s.hint){const typed=$('qAnswer')?.value;s.hint=true;save();render();if(typed&&$('qAnswer'))$('qAnswer').value=typed}});on('qSkip',()=>submit('',true));on('qNext',next);on('qQuit',()=>{if(confirm('End this round now? Unanswered questions score zero.'))finish()});
  if(FamilyLive.active()){if(s.stage==='lobby'){root.querySelectorAll('label[for=qSide]').forEach(e=>e.hidden=true)}for(const id of ['qSide','qStart','qCarry','qResetSeries','qJoin','qNew']){if($(id)&&s.stage!=='home'&&s.stage!=='join')$(id).hidden=true}}on('qCarry',nextRound);on('qResetSeries',resetSeries);on('qClearHistory',clearQuizHistory);on('qSaveScores',saveOthers);on('qResultShare',()=>shareText(c().names[s.side]+' · Round '+c().round+' · '+score()+' points · '+seconds()+' seconds'));tick();
 }
 function tick(){if(!['play','review'].includes(s.stage))return;if(expired())return finish();if(questionExpired())return settle('',true,true);const clock=$('qClock');if(clock)clock.textContent=timeText(c().minutes?Math.max(0,c().minutes*60-seconds()):seconds());const qClock=$('qQuestionClock');if(qClock){const left=questionLeft();qClock.textContent=left+'s';const timer=$('qQuestionTimer');if(timer)timer.className='quiz-question-timer'+(left<=5?' urgent':'')}}
 setInterval(tick,500);
 const incoming=new URL(location.href).searchParams.get('quiz');
 if(s.route&&['play','review','result'].includes(s.stage)&&!s.lastSeenStamp){const m=memory(),ids=s.route.slice(0,(s.index??0)+1).map(q=>q.id);for(const id of ids)if(E.byId.has(id)&&!m.seen.includes(E.fact(id))){m.seen.push(E.fact(id));m.dates[E.fact(id)]=Date.now()*1000;m.recent=[E.fact(id),...m.recent].slice(0,6);if(FamilyLive.questionIdentity?.())m.pending.push({id:E.fact(id),category:c().category,difficulty:c().difficulty,event:s.config.series+':'+s.config.round+':legacy:'+id})}put(memoryKey(),m);if(FamilyLive.questionIdentity?.())syncMemory()}
 markQuestion();put(KEY,s);render();FamilyLive.mount({
 profileLocked:()=>['play','review'].includes(s.stage),
 build(v){const i=E.decode(v.invite);if(!i)throw Error('Invalid quiz settings');const config={...i,names:v.names,round:1,offsets:{}};delete config.fresh;if(!E.valid(config))throw Error('Invalid player names or group size');if(FamilyLive.groupQuestions)return FamilyLive.groupQuestions(config).then(counts=>{config.fresh=E.groupPlan(config,counts);return E.encode(config)});E.plan(config);return E.encode(config)},
 enter(v,prev){const config=E.decode(v.invite);if(!config)return;const side=v.side-1;if(s.token===v.invite&&s.side===side&&['lobby','play','review','result'].includes(s.stage)){render();return}
  if(prev&&prev.generation!==v.generation){const old=c()?.series;put(HIST,history().filter(h=>h.series!==old))}
  s={stage:'lobby',config,token:v.invite,host:v.host,side};remember(s.token);move('lobby')},
 canReady:()=>s.stage==='lobby',
 start(v){if(s.stage==='lobby'&&s.token===v.invite&&s.side===v.side-1)start(true)},
 score(){if(s.token!==FamilyLive.remote()?.invite||!['play','review','result'].includes(s.stage))return null;return {points:score(),seconds:seconds(),done:s.stage==='result'}},
 next(v,reset){const i=E.decode(v.invite),config={...i,series:reset?'q-'+Date.now().toString(36)+'-'+Math.random().toString(36).slice(2,10):i.series,round:reset?1:i.round+1,offsets:reset?{}:E.plan(i).next};delete config.fresh;if(FamilyLive.groupQuestions)return FamilyLive.groupQuestions(config).then(counts=>{config.fresh=E.groupPlan(config,counts);return E.encode(config)});E.plan(config);return E.encode(config)},
 leave(){s=blank();move('home')}
 });layoutQuiz();if(incoming){const url=new URL(location.href);url.searchParams.delete('quiz');historyReplace(url);joinToken(incoming)}
 function historyReplace(url){window.history.replaceState(null,'',url.pathname+url.search+url.hash)}
 
})();



