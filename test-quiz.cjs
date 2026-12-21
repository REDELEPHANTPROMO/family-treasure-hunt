const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict');
const scripts=['celebrate.js','puzzles.js','quiz-bank.js','quiz.js'].map(p=>fs.readFileSync(p,'utf8'));
function phone(storage=new Map(),href='https://example.test/family-treasure-hunt/quiz.html'){
 const nodes=new Map(),mk=id=>({id,value:'',hidden:false,textContent:'',listeners:{},addEventListener(k,f){this.listeners[k]=f},click(){this.listeners.click?.({preventDefault(){}})}});
 const root=mk('quizApp');Object.defineProperty(root,'innerHTML',{get(){return this.html},set(h){this.html=h;nodes.clear();nodes.set('quizApp',root);for(const m of h.matchAll(/id="([^"]+)"/g))nodes.set(m[1],mk(m[1]));for(const m of h.matchAll(/<input id="([^"]+)"[^>]*value="([^"]*)"/g))nodes.get(m[1]).value=m[2];for(const m of h.matchAll(/<select id="([^"]+)"[^>]*>(.*?)<\/select>/gs)){const opts=[...m[2].matchAll(/<option value="([^"]*)"([^>]*)>/g)];nodes.get(m[1]).value=(opts.find(x=>x[2].includes('selected'))||opts[0])?.[1]||''}}});
 nodes.set('quizApp',root);
 let clock=Date.now(),tickFn=()=>{};class TestDate extends Date{static now(){return clock}}
 const c=vm.createContext({FamilyLive:{active:()=>false,codeFrom:()=>null,forget(){},update(){},paint(){},mount(a){this.adapter=a},create(){return Promise.resolve(false)}},console,TextEncoder,TextDecoder,URL,URLSearchParams,btoa,atob,Date:TestDate,setInterval(fn){tickFn=fn},document:{getElementById:id=>nodes.get(id)||null},localStorage:{getItem:k=>storage.get(k)||null,setItem:(k,v)=>storage.set(k,v)},location:{href},history:{replaceState(){}},confirm:()=>true,navigator:{},scrollTo(){},addEventListener(){}});c.window=c;scripts.forEach(x=>vm.runInContext(x,c));return {run:x=>vm.runInContext(x,c),node:id=>nodes.get(id),root,storage,state:()=>JSON.parse(storage.get('sharpe-family-quiz-v1')),advanceTime:ms=>clock+=ms,fireTick:()=>tickFn()};
}
let a=phone(),E=a.run('QuizEngine'),cases=0,rejected=0;
for(const category of E.categories)for(const difficulty of ['mixed','easy','medium','hard'])for(const mode of ['coop','individual','team'])for(const variant of ['same','different'])for(const length of [2,5,10,20,30]){
 const config={mode,variant,category,difficulty,length,names:mode==='coop'?['Family']:mode==='team'?['A','B','C','D']:['A','B','C','D','E','F'],minutes:0,series:'test',round:1,offsets:{}};
 assert(E.valid(config));let p;try{p=E.plan(config)}catch(e){assert.match(e.message,/Not enough|cannot provide/);rejected++;continue}
 assert.equal(JSON.stringify(p),JSON.stringify(E.plan(config)));
 const flat=p.routes.flat();assert.equal(new Set(flat.map(q=>q.id)).size,flat.length);
 const profile=r=>r.map(q=>E.byId.get(q.id).p[0]+':'+!!q.choices).sort().join('|');
 for(const r of p.routes){assert.equal(r.length,length);assert.equal(profile(r),profile(p.routes[0]));assert(r.some(q=>q.choices));assert(r.some(q=>!q.choices));if(category!=='Mixed')assert(r.every(q=>E.byId.get(q.id).category===category));}
 for(const q of flat.filter(q=>q.choices)){assert.equal(new Set(q.choices).size,4);assert(E.answer(q,E.byId.get(q.id).p[2].split('|')[0]));}
 assert.equal(E.decode(E.encode(config)).series,'test');cases++;
}
assert.equal(E.decode('bad'),null);
let cfg={mode:'team',variant:'different',category:'Mixed',difficulty:'mixed',length:10,names:['A','B'],minutes:0,series:'repeat',round:1,offsets:{}},p=E.plan(cfg),seen=new Set(p.routes.flat().map(q=>q.id));let next=E.plan({...cfg,round:2,offsets:p.next});assert(next.routes.flat().every(q=>!seen.has(q.id)));
// Host creates an individual quiz using UI; another phone joins the same link.
a.node('qIndividual').click();a.node('qName0').value='Mark';a.node('qName1').value='Sarah';a.node('qLength').value='5';a.node('qPrepare').click();
assert.equal(a.state().stage,'lobby');const token=a.state().token;
let b=phone(new Map(),'https://example.test/family-treasure-hunt/quiz.html?quiz='+encodeURIComponent(token));assert.equal(b.state().stage,'lobby');b.node('qStart').click();assert.equal(b.state().stage,'lobby');b.node('qSide').value='1';
a.node('qStart').click();b.node('qStart').click();assert.deepEqual(a.state().route,b.state().route);
function play(x,hint=false){for(let i=0;i<5;i++){let s=x.state(),q=s.route[s.index],ans=E.byId.get(q.id).p[2].split('|')[0];if(i===0&&hint){x.node('qHint').click();assert(x.state().hint);assert(x.root.innerHTML.includes('-1 pts'));x=phone(x.storage)}
 if(q.choices)x.node('qChoice'+q.choices.indexOf(ans)).click();else{x.node('qAnswer').value=ans;x.node('qSubmit').click()}
 assert.equal(x.state().stage,'review');x.node('qNext').click()}assert.equal(x.state().stage,'result');return x}
a=play(a,true);b=play(b);assert(a.root.innerHTML.includes('9 <small>points'));assert(b.root.innerHTML.includes('10 <small>points'));a.node('qScore1').value='10';a.node('qTime1').value='50';a.node('qSaveScores').click();assert(a.root.innerHTML.includes('Round 1 winner: Sarah'));a.node('qCarry').click();assert.equal(a.state().config.round,2);assert(a.state().config.offsets['easy:written']>0||Object.keys(a.state().config.offsets).length>0);
// Cooperative scoring, skips, expiry and preservation on reload.
let c=phone();c.node('qCoop').click();c.node('qLength').value='2';c.node('qMinutes').value='1';c.node('qPrepare').click();c.node('qStart').click();c.node('qSkip').click();c.node('qNext').click();c.node('qHint').click();c.advanceTime(61000);c.node('qSubmit')?.click();if(c.state().stage!=='result')c.node('qQuit').click();assert.equal(c.state().stage,'result');assert.equal(JSON.parse(c.storage.get('sharpe-family-quiz-v1-history'))[0].points,-2);
console.log(cases+' valid allocation cases; '+rejected+' infeasible configurations explained; same-link individual gameplay, choice/written answers, hint/skip, reload, cumulative round and cooperative scores passed.');

// v2.2: scoring explanation, exact totals and all deduction types.
const eleven=E.breakdown([...Array.from({length:7},()=>({correct:true})),...Array.from({length:3},()=>({skip:true,correct:false}))],10);
assert.equal(eleven.total,11);assert.equal(eleven.skipped,3);
const two=E.breakdown([...Array.from({length:4},()=>({correct:true})),...Array.from({length:6},()=>({skip:true,correct:false}))],10);assert.equal(two.total,2);
const mixed=E.breakdown([{correct:true,hint:true},{correct:false,hint:true},{skip:true,hint:false}],5,true);
assert.equal(mixed.total,-3);assert.equal(mixed.correct,1);assert.equal(mixed.wrong,1);assert.equal(mixed.skipped,1);assert.equal(mixed.hints,3);assert.equal(mixed.unanswered,2);
assert(c.root.innerHTML.includes('How your score was calculated'));assert(c.root.innerHTML.includes('Unanswered questions'));assert(c.root.innerHTML.includes('Final score</th><td><strong>-2'));
const saved=JSON.parse(c.storage.get('sharpe-family-quiz-v1-history'))[0];assert.equal(saved.breakdown.hints,1);assert.equal(saved.breakdown.total,-2);
c.node('qMenu').click();c.node('qHistory').click();assert(c.root.innerHTML.includes('Final score'));
let d=phone();d.node('qCoop').click();assert(d.root.innerHTML.includes('How points work'));d.node('qLength').value='2';d.node('qPrepare').click();assert(d.root.innerHTML.includes('How points work'));d.node('qStart').click();assert(d.root.innerHTML.includes('How points work'));d.node('qHint').click();d.node('qSkip').click();assert(d.root.innerHTML.includes('Question total: −2'));assert(d.root.innerHTML.includes('-2 pts'));
console.log('Scoring explanation: 11- and 2-point examples, separate wrong/skip/hint/unanswered subtotals, pending hint, history and per-question feedback passed.');

// v2.3: host-selected question timer survives refresh and is passed to guests.
let timed=phone();timed.node('qIndividual').click();timed.node('qLength').value='2';timed.node('qQuestionSeconds').value='5';timed.node('qPrepare').click();assert(timed.root.innerHTML.includes('5 sec'));const invite=timed.state().token;
const guest=phone(new Map(),'https://example.test/family-treasure-hunt/quiz.html?quiz='+encodeURIComponent(invite));assert.equal(guest.state().config.secondsPerQuestion,5);guest.node('qSide').value='1';guest.node('qStart').click();assert.equal(guest.node('qQuestionClock').textContent,'5s');
timed.node('qStart').click();assert.equal(timed.node('qQuestionClock').textContent,'5s');const started=timed.state().questionStarted;timed=phone(timed.storage);assert.equal(timed.state().questionStarted,started);
timed.advanceTime(5001);timed.fireTick();assert.equal(timed.state().stage,'review');assert(timed.state().entries[0].timeout);assert(timed.root.innerHTML.includes('Time’s up!'));assert(timed.root.innerHTML.includes('-1 pts'));timed.fireTick();assert.equal(timed.state().entries.length,1);
timed.advanceTime(10000);timed.node('qNext').click();assert.equal(timed.node('qQuestionClock').textContent,'5s');timed.node('qHint').click();timed.advanceTime(5001);timed.fireTick();assert(timed.root.innerHTML.includes('Question total: −2'));timed.node('qNext').click();assert.equal(timed.state().stage,'result');assert(timed.root.innerHTML.includes('Question timeouts'));const histKey='sharpe-family-quiz-v1-history';let old=JSON.parse(timed.storage.get(histKey));assert.equal(old[0].breakdown.timedOut,2);assert.equal(old[0].points,-3);
const previousSeries=timed.state().config.series;timed.storage.set(histKey,JSON.stringify([...old,{series:'other',round:1,side:0,name:'Another quiz',points:7,seconds:12,length:5}]));
timed.node('qResetSeries').click();assert.equal(timed.state().stage,'lobby');assert.equal(timed.state().config.round,1);assert.notEqual(timed.state().config.series,previousSeries);assert.equal(timed.state().config.secondsPerQuestion,5);assert.equal(JSON.parse(timed.storage.get(histKey)).length,1);assert.equal(JSON.parse(timed.storage.get(histKey))[0].series,'other');
timed.node('qMenu').click();timed.node('qHistory').click();timed.node('qClearHistory').click();assert.equal(JSON.parse(timed.storage.get(histKey)).length,0);
console.log('Question timers, refresh-safe deadline, automatic timeouts, per-question reset, fresh invitation and score clearance passed.');


const liveDraft=phone();const liveToken=liveDraft.run("QuizEngine.encode({mode:'team',variant:'same',category:'Mixed',difficulty:'mixed',length:2,names:['Placeholder 1','Placeholder 2'],minutes:0,secondsPerQuestion:10,series:'draft-test',round:1,offsets:{}})");
const built=liveDraft.run("FamilyLive.adapter.build({invite:"+JSON.stringify(liveToken)+",names:['Mark','Reindeer','Stars']})");
const decoded=liveDraft.run("QuizEngine.decode("+JSON.stringify(built)+")");assert.deepEqual(Array.from(decoded.names),['Mark','Reindeer','Stars']);assert.equal(decoded.secondsPerQuestion,10);console.log('Live quiz player-selected roster and timer passed.');

const solo=phone();solo.run("FamilyLive.profileName=()=> 'Mark'; FamilyLive.create=()=>{throw Error('Solo must not create a room')}; FamilyLive.archive = r=>{FamilyLive.archived=r}");
solo.node('qSolo').click();assert.equal(solo.node('qName0').value,'Mark');assert.equal(solo.node('qCount'),undefined);solo.node('qLength').value='2';solo.node('qQuestionSeconds').value='10';solo.node('qPrepare').click();
assert.equal(solo.state().stage,'play');assert.equal(solo.state().config.mode,'solo');assert.equal(solo.state().config.names.length,1);assert.equal(solo.node('qQuestionClock').textContent,'10s');
solo.node('qSkip').click();solo.node('qNext').click();solo.node('qSkip').click();solo.node('qNext').click();assert.equal(solo.state().stage,'result');assert.equal(solo.run('FamilyLive.archived.points'),-2);assert(!solo.node('qSaveScores'));assert.equal(JSON.parse(solo.storage.get('sharpe-family-quiz-v1-history'))[0].mode,'solo');
assert.match(fs.readFileSync('quiz.html','utf8'),/class="brand" href="\.\/\?menu=1"/);console.log('Solo quiz starts without a room, uses profile name, timer, scoring and history; home logo points to main games menu.');

// v2.8 complete question-memory cycle, including a round that crosses exhaustion.
const all=E.freshPool({category:'Mixed',difficulty:'mixed'});let memorySet=new Set,firstCycle=new Set,shown=0;
for(let r=0;shown<all.length+30;r++){
 const cfg={mode:'solo',variant:'same',names:['Memory'],series:'memory-'+r,round:1,length:30,category:'Mixed',difficulty:'mixed',minutes:0,offsets:{}};
 const route=E.chooseFresh(cfg,[...memorySet]);assert.equal(new Set(route.map(q=>q.id)).size,30);
 for(const q of route){if(q.reset){assert.equal(firstCycle.size,all.length);memorySet=new Set([...memorySet].filter(id=>!q.reset.includes(id)))}if(shown<all.length){assert(!firstCycle.has(q.id));firstCycle.add(q.id)}memorySet.add(q.id);shown++}
}
assert.equal(firstCycle.size,all.length);
let savedPhone=phone(),usedIds=new Set;
for(let g=0;g<4;g++){if(g)savedPhone=phone(savedPhone.storage);savedPhone.node('qSolo').click();savedPhone.node('qLength').value='5';savedPhone.node('qPrepare').click();for(let i=0;i<5;i++){const item=savedPhone.state().route[savedPhone.state().index];assert(!usedIds.has(item.id));usedIds.add(item.id);savedPhone.node('qSkip').click();savedPhone.node('qNext').click()}savedPhone.node('qMenu').click()}
assert.equal(usedIds.size,20);console.log('Full question-bank complete cycle without repeats, reshuffle after exhaustion, 4 fresh solo quizzes across reloads verified.');

// v3.0: weighted, controlled Mixed allocation; independent scope recycling.
let seen3=new Set(),prior=[];const stats=[];for(let r=1;r<=10;r++){const cfg={category:'Mixed',difficulty:'mixed',length:12,series:'weighted-'+r,round:r};const route=E.chooseFresh(cfg,[...seen3],prior);const metas=route.map(q=>E.metadata.get(q.id));assert.equal(new Set(route.map(q=>E.fact(q.id))).size,12);assert(metas.filter(m=>m.math).length<=1);assert(metas.filter(m=>m.bucket==='General knowledge').length>=4);for(let i=0;i<route.length;i++){assert(!seen3.has(route[i].id));seen3.add(route[i].id);if(i){assert.notEqual(metas[i].category,metas[i-1].category);assert.notEqual(metas[i].subject,metas[i-1].subject);assert(!(metas[i].math&&metas[i-1].math))}}if(prior.length)assert.notEqual(metas[0].category,E.metadata.get(prior[0]).category);prior=[route.at(-1).id];stats.push(metas.filter(m=>m.bucket==='General knowledge').length)}
const science={category:'Science',difficulty:'mixed',length:5,series:'science',round:1};const sciencePool=E.freshPool(science),gk=E.freshPool({category:'General knowledge',difficulty:'mixed'})[0].id;const m={seen:[gk,...sciencePool.map(q=>q.id)],dates:Object.fromEntries([gk,...sciencePool.map(q=>q.id)].map(id=>[id,1])),cycles:{[E.scopeKey(science)]:2}};assert.equal(E.seenFor(science,m).length,0);assert(E.seenFor({category:'Mixed',difficulty:'mixed'},m).includes(gk));assert(E.seenFor({category:'Mixed',difficulty:'mixed'},m).includes(sciencePool[0].id));const scienceRound=E.chooseFresh(science,[],[]);assert(scienceRound.every(q=>E.metadata.get(q.id).category==='Science'));assert.equal(E.fact('p96'),E.fact('Sport-0'));
const mixed3={category:'Mixed',difficulty:'mixed',length:12,series:'group',round:1,variant:'same',names:['A','B']};const group=E.groupPlan(mixed3,{counts:Object.fromEntries([...seen3].map(id=>[id,2])),players:[{seen:[]},{seen:[]}],recent:prior});assert(group[0].every(id=>!seen3.has(id)));console.log('Weighted 10 consecutive Mixed rounds, maths cap, category/subject boundary, no-repeat and scoped recycling passed; general-knowledge counts:',stats.join(','));
