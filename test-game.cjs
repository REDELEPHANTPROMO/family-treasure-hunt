const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict');
const source=fs.readFileSync('app.js','utf8'),questions=fs.readFileSync('puzzles.js','utf8');
function phone(storage=new Map(),search=''){
 const nodes=new Map(),mk=id=>({id,value:'',innerHTML:'',dataset:{},listeners:{},addEventListener(k,f){this.listeners[k]=f},click(){this.listeners.click?.({preventDefault(){}})}});
 const app=mk('app');Object.defineProperty(app,'innerHTML',{get(){return this.html},set(html){this.html=html;for(const k of [...nodes.keys()])if(!['app','printLink','home','closeHelp'].includes(k))nodes.delete(k);for(const m of html.matchAll(/id="([^"]+)"/g))nodes.set(m[1],mk(m[1]))}});
 nodes.set('app',app);for(const k of ['printLink','home','closeHelp'])nodes.set(k,mk(k));
 const c=vm.createContext({FamilyLive:{active:()=>false,codeFrom:()=>null,forget(){},update(){},paint(){},mount(a){this.adapter=a},create(){return Promise.resolve(false)}},console,TextEncoder,TextDecoder,URL,URLSearchParams,btoa,atob,setInterval(){},document:{getElementById:id=>nodes.get(id)||null},localStorage:{getItem:k=>storage.get(k)||null,setItem:(k,v)=>storage.set(k,v),removeItem:k=>storage.delete(k)},location:{search,hash:'',pathname:'/'},history:{replaceState(){}},confirm:()=>true,alert(){},navigator:{},scrollTo(){},addEventListener(){}});
 c.window=c;vm.runInContext(fs.readFileSync('celebrate.js','utf8'),c);vm.runInContext(questions,c);vm.runInContext(source,c);
 return {run:s=>vm.runInContext(s,c),node:id=>nodes.get(id),app,storage};
}
let a=phone(),b=phone();
const token=a.run("encodeInvitation({d:'20610002',n:['Reindeer','Snowmen'],m:20,r:['Lounge'],s:'test-series',q:1,p:{}})");
let seen=new Set();
for(let t=0;t<2;t++){
 let p=[a,b][t];p.run(`startComp(decodeInvitation(${JSON.stringify(token)}),${t+1},${t===0},${JSON.stringify(token)});state.records=Array.from({length:6},(_,i)=>({room:'Lounge',place:'Behind a cushion',clue:'Look behind me. (Room: Lounge)',person:0,card:${t}*6+i+1}));state.cards=state.records.map(r=>r.card);transition('ready');begin()`);
 for(const i of p.run('state.route.map(x=>x.puzzle)')){assert(!seen.has(i));seen.add(i)}
 assert(!p.app.innerHTML.includes('(Room: Lounge)'));assert(!p.app.innerHTML.includes('Exact location: Lounge'));
 p.node('objectHint').click();assert(p.app.innerHTML.includes('Hint 1: Look behind a cushion'));assert(!p.app.innerHTML.includes('Exact location: Lounge'));
 p.node('locHint').click();assert(p.app.innerHTML.includes('Exact location: Lounge'));assert.equal(p.run('compScore().points'),-2);
 for(let i=0;i<6;i++){
  assert(p.run('cardCheck(String(state.records[state.route[state.index].record].card),true)'));
  let item=p.run('state.route[state.index]'),answer=p.run('PUZZLES[state.route[state.index].puzzle][2].split("|")[0]');
  if(item.choices){p.node('choice'+item.choices.findIndex(v=>v!==answer)).click();assert.match(p.node('feedback').textContent,/Not quite/);p=phone(p.storage);assert.deepEqual([...p.run('state.route[state.index].choices')],[...item.choices]);p.node('choice'+item.choices.indexOf(answer)).click()}
  else{p.node('answer').value=answer;p.node('answerBtn').click()}
 }
 p.node('finalCode').value=p.run('state.secret');p.node('unlock').click();assert.equal(p.run('state.stage'),'win');assert.equal(p.run('compScore().points'),20);assert.equal(p.run('getHistory().length'),1);
 if(t===0){p.node('otherScore2').value='18';p.node('otherMin2').value='5';p.node('otherSec2').value='0';p.node('otherName2').value='Snowmen';p.node('compare').click();assert.equal(p.run('roundResults().length'),2);p.node('carry').click();assert.equal(p.run('teamPrefs().nextRound'),2);
 p.node('drawCode').value='20610012';p.node('teamCount').value='2';p.node('teamName0').value='Reindeer';p.node('teamName1').value='Snowmen';p.node('compMinutes').value='20';p.node('compRooms').value='Lounge';p.node('teamSide').value='1';p.run('createInvitation()');
 const next=p.run('decodeInvitation(state.invite)');assert.equal(next.roundNo,2);assert(Object.keys(next.offsets).length>0);
 const nextRoutes=p.run('HuntQuestions.plan({count:2,per:6,difficulty:"mixed",key:"test-series",offsets:decodeInvitation(state.invite).offsets,round:2}).routes');const prior=p.run('HuntQuestions.plan({count:2,per:6,difficulty:"mixed",key:"test-series",round:1}).routes');const used=new Set(prior.flat().map(x=>x.puzzle));assert(nextRoutes.flat().every(x=>!used.has(x.puzzle)));
 }
}
const p=phone();p.run("state=defaults();state.settings.names=['A','B'];state.settings.per=1;state.records=[{room:'Lounge',place:'Under table',clue:'Look',person:0,card:1},{room:'Lounge',place:'Behind cushion',clue:'Look',person:1,card:2}];state.cards=[1,2];begin();state.route[0].puzzle=PUZZLES.findIndex(p=>p[2]==='reindeer|a reindeer');state.route[0].choices=null;state.stage='puzzle';save();render()");p.node('answer').value='Raindeer!';p.node('answerBtn').click();assert.equal(p.run('state.index'),1);assert.equal(p.run('compScore().points'),4);
console.log('Simulated DOM: two isolated team sessions, same link, unique questions, progressive hints and deductions, choice penalties, reload, final lock, results/carry, cooperative typo pass.');

// v2.1 home: equal game mode cards retain the original navigation handlers.
const home=phone(),markup=home.app.innerHTML;
assert.equal((markup.match(/<article class="mode-card /g)||[]).length,7);
assert.match(markup,/mode-coop/);assert.match(markup,/mode-team/);assert.match(markup,/mode-quiz/);
assert.match(markup,/id="quizMode" href="quiz.html"/);assert.match(markup,/id="speedMode" href="speed.html"/);
assert(fs.existsSync('quiz.html'));assert.match(fs.readFileSync('index.html','utf8'),/style.css\?v=13/);
home.node('new').click();assert.equal(home.run('state.stage'),'config');
const teamsHome=phone();teamsHome.node('competitive').click();assert.equal(teamsHome.run('state.stage'),'compMenu');
console.log('Home screen: seven game cards, both hunt navigation buttons and quiz link verified.');

// Scoreboard reset removes saved hunt history only.
const clearPhone=phone();clearPhone.run("putHistory([{name:'Cooperative',mode:'Cooperative',points:3,cards:2,seconds:10,date:new Date().toISOString()}])");clearPhone.node('scores').click();assert(clearPhone.node('clearHuntScores'));clearPhone.node('clearHuntScores').click();assert.equal(clearPhone.run('getHistory().length'),0);
console.log('Saved hunt scoreboard clear passed.');


const liveDraft=phone();const liveToken=liveDraft.run("encodeInvitation({d:'30610002',n:['Team 1','Team 2','Team 3'],m:20,r:['Lounge'],s:'draft-test',q:1,p:{}})");
const built=liveDraft.run("FamilyLive.adapter.build({invite:"+JSON.stringify(liveToken)+",names:['Mark','Reindeer']})");
const decoded=liveDraft.run("decodeInvitation("+JSON.stringify(built)+")");assert.equal(decoded.count,2);assert.deepEqual(Array.from(decoded.names),['Mark','Reindeer']);assert.equal(decoded.per,6);console.log('Live hunt roster settings and actual team count passed.');

const unfinished=phone();unfinished.run("state.stage='ready'; state.records=[{card:7}]; save()");const savedBefore=unfinished.storage.get('family-hunt-v1');
const menuPhone=phone(unfinished.storage,'?menu=1');assert(menuPhone.node('new'));assert(menuPhone.node('resumeHunt'));assert.equal(menuPhone.storage.get('family-hunt-v1'),savedBefore);menuPhone.node('resumeHunt').click();assert.equal(menuPhone.run('state.stage'),'ready');assert.equal(menuPhone.run('state.records[0].card'),7);
assert.match(fs.readFileSync('index.html','utf8'),/href="\.\/\?menu=1" id="home"/);console.log('Home link restores main menu and keeps unfinished hunt resumable.');
