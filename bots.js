'use strict';
// Local simulated opponents. No network or AI API is needed to play.
window.FamilyBots=(()=>{
 const settings={easy:{delay:[3000,6700],accuracy:.43},medium:{delay:[1800,4200],accuracy:.64},hard:{delay:[1000,2900],accuracy:.82},expert:{delay:[600,1800],accuracy:.94}};
 const personalities=[{name:'Ruby',avatar:'AV3:132122210101'},{name:'Charlie',avatar:'AV3:214010130032'},{name:'Alex',avatar:'AV3:360121241203'}];
 const rand=(a,b,r)=>a+(b-a)*r();
 function game(players,questions,config,rng=Math.random){
  const scores=players.map(()=>0),times=players.map(()=>0);
  let index=-1,phase='ready',opened=0,deadline=0,turn=-1,turnEnd=0,botAnswerAt=0,answers=[],due=[],closedAt=0,last=null;
  const current=()=>questions[index];
  function schedule(now){due=players.map((p,i)=>p.bot&&answers[i]===null?now+rand(...settings[config.botLevel].delay,rng):Infinity)}
  function close(now){phase='closed';turn=-1;closedAt=now;due=[]}
  function next(now){if(phase!=='ready'&&phase!=='closed')return false;if(index+1>=questions.length){phase='finished';return true}index++;phase='open';opened=now;deadline=now+config.seconds*1000;turn=-1;answers=players.map(()=>null);last=null;schedule(now);return true}
  function claim(i,now){if(phase!=='open'||now>=deadline||turn!==-1||answers[i]!==null||!players[i])return false;turn=i;turnEnd=now+10000;deadline=Math.max(deadline,turnEnd);botAnswerAt=players[i].bot?now+rand(550,1100,rng):Infinity;due[i]=Infinity;return true}
  function settle(i,choice,now){if(phase!=='open'||turn!==i||now>=turnEnd||answers[i]!==null)return false;const q=current();if(!q.choices.includes(choice))return false;const correct=choice===q.answer;const points=correct?4:-1;answers[i]={correct,points,choice};scores[i]+=points;times[i]+=Math.floor(now-opened);last={i,correct,points};turn=-1;if(correct||answers.every(Boolean))close(now);else{deadline=Math.max(deadline,now+5000);schedule(now)}return true}
  function tick(now){
   if(phase!=='open')return false;let changed=false;
   // Process elapsed simulated events in order rather than letting a late UI tick steal the turn.
   for(let guard=0;guard<20&&phase==='open';guard++){
    if(turn>=0){const i=turn;if(players[i].bot&&botAnswerAt<turnEnd&&botAnswerAt<=now){const q=current(),level=settings[config.botLevel],chance=Math.max(.1,Math.min(.98,level.accuracy+(q.level==='easy'?.09:q.level==='hard'?-.12:0)));const wrong=q.choices.filter(c=>c!==q.answer);const choice=rng()<chance?q.answer:wrong[Math.floor(rng()*wrong.length)];settle(i,choice,botAnswerAt);changed=true;continue}
     if(turnEnd<=now){answers[i]={correct:false,points:0,timeout:true};last={i,correct:false,points:0,timeout:true};const expired=turnEnd;turn=-1;changed=true;if(answers.every(Boolean))close(expired);else{deadline=Math.max(deadline,expired+5000);schedule(expired)}continue}break;
    }
    const earliest=Math.min(...due),who=due.indexOf(earliest);
    if(earliest<deadline&&earliest<=now){claim(who,earliest);changed=true;continue}
    if(now>=deadline){close(deadline);changed=true}break;
   }
   return changed;
  }
  function buzz(i,now){tick(now);return !players[i]?.bot&&claim(i,now)}
  function answer(i,choice,now){tick(now);return !players[i]?.bot&&settle(i,choice,now)}
  return {next,buzz,answer,tick,state:()=>({index,phase,opened,deadline,turn,turnEnd,answers:[...answers],closedAt,last,scores:[...scores],times:[...times],question:current()})};
 }
 function shuffle(values){const a=[...values];for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]]}return a}
 function pool(E,c){return E.freshPool(c).filter(q=>q.choices&&q.choices.length>=2&&new Set(q.choices).size===q.choices.length&&q.choices.includes(q.p[2].split('|')[0]))}
 function selectQuestions(E,c,m){const available=pool(E,c);if(available.length<c.length)throw Error('Not enough multiple-choice questions here. Choose Mixed topics or fewer questions.');const cycle=m.cycles?.[E.scopeKey(c,true)]||0,seen=new Set((m.seen||[]).map(E.fact).filter(id=>(m.dates?.[id]||1)>cycle));const selected=E.controlOrder(available,c.length,c.series,c,m.recent||[],q=>seen.has(q.id)?1:0,m.dates||{});return selected.map(q=>({id:q.id,prompt:q.p[1],answer:q.p[2].split('|')[0],choices:shuffle(q.choices),level:q.p[0]}))}
 function read(key,fallback){try{return JSON.parse(localStorage.getItem(key))??fallback}catch{return fallback}}
 function write(key,value){try{localStorage.setItem(key,JSON.stringify(value));return true}catch{return false}}
 function mark(E,c,q,identity){
  const key='sharpe-family-quiz-v1-seen-'+(identity||'guest'),m=read(key,{});m.seen=[...new Set((m.seen||[]).map(E.fact))];m.dates=m.dates||{};for(const seenId of m.seen)m.dates[seenId]=Math.max(Number(m.dates[seenId])||0,1);m.cycles=m.cycles||{};m.pending=m.pending||[];const id=E.fact(q.id),scope=E.scopeKey(c,true),cycle=m.cycles[scope]||0,stamp=Math.max(Date.now()*1000,...Object.values(m.dates).map(x=>Number(x)||0))+1;
  const eligible=pool(E,c);if(eligible.every(x=>(m.dates[x.id]||0)>cycle))m.cycles[scope]=stamp-1;
  if(!m.seen.includes(id))m.seen.push(id);m.dates[id]=stamp;m.recent=[id,...(m.recent||[]).filter(x=>x!==id)].slice(0,6);
  if(identity)m.pending.push({id,category:c.category,difficulty:c.difficulty,event:c.series+':'+id});
  return write(key,m);
 }
 function mount(main,live,E){
  const node=(tag,txt,cls)=>{const n=document.createElement(tag);if(txt!==undefined)n.textContent=txt;if(cls)n.className=cls;return n};
  const button=(label,fn,cls='full',disabled=false)=>{const b=node('button',label,cls);b.type='button';b.disabled=disabled;b.onclick=fn;return b};
  let cfg={humans:1,bots:3,category:'Mixed',difficulty:'mixed',botLevel:'medium',length:10,seconds:20},engine=null,players=[],deck=[],identity='',lastMarked=-1,lastEvent='',stored=false,starting=false,storageWarning=false;
  const now=()=>Date.now();
  const historyKey=()=> 'family-bot-history-v1-'+(identity||'guest');
  const active=()=>engine&&['ready','open','closed'].includes(engine.state().phase);
  function select(parent,label,key,opts){const l=node('label',label),s=node('select');for(const [value,caption] of opts){const o=node('option',caption);o.value=value;s.append(o)}s.value=cfg[key];s.onchange=()=>{cfg[key]=typeof cfg[key]==='number'?Number(s.value):s.value;if(key==='humans'){cfg.bots=Math.min(cfg.bots,4-cfg.humans);home()}};l.append(s);parent.append(l)}
  function home(){engine=null;main.replaceChildren();window.FamilyCelebrate?.title('Buzzer Battle · Computer opponents','🔴');const p=node('section',undefined,'panel speed-layout');p.append(node('h1','Play against computer opponents'),node('p','Play offline on this phone. Choose computer difficulty, then compete for the buzzer.'));const form=node('div',undefined,'speed-settings');select(form,'People using this phone','humans',[[1,'Just me'],[2,'Two people']]);select(form,'Computer opponents','bots',Array.from({length:4-cfg.humans},(_,i)=>[i+1,i+1+' computer'+(i?'s':'')]));select(form,'Computer difficulty','botLevel',Object.keys(settings).map(x=>[x,x[0].toUpperCase()+x.slice(1)]));select(form,'Topic','category',E.categories.filter(x=>pool(E,{category:x,difficulty:'mixed'}).length>=2).map(x=>[x,x]));select(form,'Question difficulty','difficulty',[['mixed','Mixed'],['easy','Easy'],['medium','Medium'],['hard','Hard']]);select(form,'Questions','length',[2,5,10,15,20].map(n=>[n,n]));select(form,'Seconds per question','seconds',[10,15,20,30,45,60].map(n=>[n,n+' seconds']));p.append(form);const first=node('input');first.value=live.profileName?.()||'Player 1';first.maxLength=35;const l=node('label','Your name');l.append(first);p.append(l);const second=node('input');second.value='Player 2';second.maxLength=35;if(cfg.humans===2){const t=node('label','Second player name');t.append(second);p.append(t)}
   const msg=node('p','','speed-message');const start=button('Start computer game',async()=>{if(starting)return;starting=true;start.disabled=true;msg.textContent='Preparing questions…';try{const a=first.value.trim()||'Player 1',b=second.value.trim()||'Player 2';if(cfg.humans===2&&a.toLowerCase()===b.toLowerCase())throw Error('Choose different player names.');identity=live.questionIdentity?.()||'';if(identity&&navigator.onLine)await Promise.race([live.syncQuestions(true),new Promise(r=>setTimeout(r,1000))]);const c={...cfg,series:'bots-'+Date.now().toString(36)+'-'+Math.random().toString(36).slice(2,9),round:1};deck=selectQuestions(E,c,read('sharpe-family-quiz-v1-seen-'+(identity||'guest'),{}));cfg=c;players=[{name:a,avatar:live.profileAvatar?.()||FamilyAvatar.defaultCode,bot:false},...(cfg.humans===2?[{name:b,avatar:'AV3:120001230000',bot:false}]:[]),...personalities.slice(0,cfg.bots).map(x=>({...x,name:x.name+' (CPU)',bot:true}))];engine=game(players,deck,cfg);lastMarked=-1;lastEvent='';stored=false;storageWarning=false;advance()}catch(e){msg.textContent=e.message||'Could not start.'}finally{starting=false;start.disabled=false}});p.append(start,msg);
   const history=read('family-bot-history-v1-'+(live.questionIdentity?.()||'guest'),[]);if(history.length){const list=node('div',undefined,'panel');list.append(node('h2','Recent computer games'));for(const h of history.slice(0,5))list.append(node('p',h.winner+' won · '+h.points+' points · '+new Date(h.date).toLocaleDateString('en-GB')));p.append(list)}const back=node('a','Play online instead','mode-btn');back.href='speed.html?mode=buzzer';p.append(back);main.append(p)}
  function advance(){if(!engine||!engine.next(now()))return;const s=engine.state();if(s.phase==='open'&&s.index!==lastMarked){lastMarked=s.index;if(!mark(E,cfg,s.question,identity))storageWarning=true;if(identity)live.syncQuestions(false)}render()}
  function buzz(i){if(engine.buzz(i,now()))window.FamilySound?.play('buzz');render()}
  function answer(i,value){engine.answer(i,value,now());render()}
  function render(){if(!engine)return;const s=engine.state(),p=node('section',undefined,'panel speed-layout');main.replaceChildren();p.append(node('h1','Buzzer Battle · Computer game'));const lineup=node('div',undefined,'character-lineup');p.append(node('h2',s.phase==='finished'?'Final scoreboard':'Live scoreboard','speed-center'));players.map((x,i)=>({x,i})).sort((a,b)=>s.scores[b.i]-s.scores[a.i]||s.times[a.i]-s.times[b.i]||a.i-b.i).forEach(({x,i})=>{const item=node('div',undefined,'character-player'),pose=s.turn===i?'cheer':s.last?.i===i?s.last.correct?'jump':'sad':'idle';item.append(FamilyAvatar.node(x.avatar,pose),node('strong',x.name),node('span',s.scores[i]+' pts'));lineup.append(item)});p.append(lineup);
   if(s.phase==='finished'){const rows=players.map((x,i)=>({name:x.name,side:i+1,points:s.scores[i],seconds:s.times[i]/1000}));const result=FamilyCelebrate.rank(rows,1);result.you=result.sides.some(i=>!players[i-1].bot);result.avatars=result.sides.map(i=>players[i-1].avatar);p.append(FamilyCelebrate.card(result,cfg.series));if(!stored){stored=true;const k=historyKey(),h=read(k,[]);if(!write(k,[{date:Date.now(),winner:result.names,points:result.points,scores:rows},...h].slice(0,50)))storageWarning=true}p.append(button('Play again',home));}
   else{p.append(node('p','Question '+(s.index+1)+' of '+deck.length,'speed-center'));const clock=node('div',String(Math.max(0,Math.ceil((s.deadline-now())/1000))),'speed-clock');clock.id='botClock';p.append(clock,node('h2',s.question.prompt,'speed-question'));if(s.phase==='closed'){p.append(node('p','Answer: '+s.question.answer,'speed-result'),node('p',s.index+1===deck.length?'Showing results shortly…':'Next question starts automatically…','speed-center'));}
    else if(s.turn>=0){const who=players[s.turn];p.append(node('p',who.name+' has the buzzer','speed-center'));const turnClock=node('p','Answer time: '+Math.max(0,Math.ceil((s.turnEnd-now())/1000))+'s','speed-center');turnClock.id='botTurnClock';p.append(turnClock);if(!who.bot){const options=node('div',undefined,'speed-options');for(const choice of s.question.choices)options.append(button(choice,()=>answer(s.turn,choice),'secondary'));p.append(options)}}
    else{const available=players.map((x,i)=>({x,i})).filter(({x,i})=>!x.bot&&!s.answers[i]);if(available.length){for(const {x,i} of available)p.append(button(cfg.humans===1?'BUZZ!':'BUZZ · '+x.name,()=>buzz(i),'speed-buzz'))}else p.append(node('p','Your attempts are used. Watch the computer opponents.','speed-center'))}
    if(s.last){const e=s.last,key=s.index+':'+e.i+':'+e.points;if(key!==lastEvent){lastEvent=key;window.FamilySound?.play(e.timeout?'wrong':e.correct?'correct':'wrong')}p.append(node('p',players[e.i].name+(e.timeout?' ran out of time':e.correct?' answered correctly':' answered incorrectly')+' · '+(e.points>0?'+':'')+e.points+' pts','speed-result'))}
    p.append(node('p','First correct +4 and ends the question. 10 seconds to answer. Wrong −1; timeout 0. One attempt each.','muted'),button('Leave game',()=>{if(confirm('Leave this round? Questions already seen will remain in your history.'))home()},'ghost full'))}
   if(storageWarning)p.append(node('p','This device could not save some progress. Enable browser storage.','speed-message'));main.append(p)
  }
  const footer=document.querySelector?.('footer');if(footer)footer.textContent='Computer opponents · One shared phone';home();live.mount({profileLocked:active,leave:home},true);
  setInterval(()=>{if(!engine)return;const old=engine.state();if(old.phase==='open'){const changed=engine.tick(now());const s=engine.state();if(changed){if(s.turn>=0&&s.turn!==old.turn&&players[s.turn].bot)window.FamilySound?.play('buzz');render()}else{const c=document.getElementById('botClock');if(c)c.textContent=String(Math.max(0,Math.ceil((s.deadline-now())/1000)));const t=document.getElementById('botTurnClock');if(t)t.textContent='Answer time: '+Math.max(0,Math.ceil((s.turnEnd-now())/1000))+'s'}}
  else if(old.phase==='closed'&&now()>=old.closedAt+3000)advance()},100);
 }
 return {game,settings,selectQuestions,mark,mount};
})();
