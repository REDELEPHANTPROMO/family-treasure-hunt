'use strict';
const a=require('node:assert/strict'),E=require('../classic-engine.js'),vm=require('node:vm'),fs=require('node:fs');
const rng=()=>.95;
// Legal tactical choices and non-mutating look-ahead.
let t=E.grid('three');for(const m of [0,3,1])E.gridMove(t,m);a.equal(E.botGrid(t,'hard',rng),2);
t=E.grid('four',3,5);for(let i=0;i<4;i++){E.gridMove(t,0);E.gridMove(t,1)}a.equal(E.botGrid(t,'hard',rng),0);
t=E.squares(2);for(const [d,i] of [['h',0],['v',0],['h',2]])E.squareMove(t,d,i);a.deepEqual(E.botSquares(t,'hard',rng),{dir:'v',i:1});
for(const kind of ['chess','draughts']){const s=E[kind]();const before=JSON.stringify(s);const m=E.botChecker(s,'hard',rng);a.equal(JSON.stringify(s),before);a((kind==='chess'?E.cMove:E.dMove)(s,m.from,m.to))}
a(['P','N','G'].includes(E.botLetter('A__LE',['A','L','E'],['APPLE','ANGLE'],'hard',rng))); // Either plausible candidate; frequency uses only the visible pattern.
class Node{constructor(tag){this.tagName=tag;this.children=[];this.attrs={};this.style={setProperty(){}};this.textContent='';this.value='';this.className='';this.disabled=false}append(...n){for(const x of n)x.parentElement=this;this.children.push(...n)}replaceChildren(...n){this.children=[];this.append(...n)}setAttribute(k,v){this.attrs[k]=v}}
const walk=n=>[n,...n.children.flatMap(walk)];
for(const game of ['four','three','squares','draughts','chess','hangman','mystery','identity']){
 const main=new Node('main'),storage=new Map(),queue=[],A={defaultCode:'AV3:000000000000',valid:()=>true,node:()=>new Node('svg'),editor:(x,f)=>{f(x);return new Node('section')}},live={profileName:()=>'',profileAvatar:()=>A.defaultCode,questionIdentity:()=>'',mount:()=>{}},sound={play(){}},celebrate={title(){},card:()=>new Node('section')};
 let timer,clock=1000;const ctx={setInterval:fn=>{timer=fn},setTimeout:fn=>{queue.push(fn)},document:{getElementById:()=>main,createElement:t=>new Node(t)},location:{href:'https://test.invalid/classic.html?game='+game},URL,Math,Date:{now:()=>clock},localStorage:{getItem:k=>storage.get(k),setItem:(k,v)=>storage.set(k,v)},window:{ClassicEngine:E,FamilyLive:live,FamilyAvatar:A},FamilySound:sound,FamilyCelebrate:celebrate,confirm:()=>true};
 vm.runInNewContext(fs.readFileSync('classic.js','utf8'),ctx);
 const label=t=>walk(main).find(n=>n.tagName==='label'&&n.textContent===t).children.find(n=>n.tagName==='select');
 const find=t=>walk(main).find(n=>n.tagName==='button'&&n.textContent===t),click=t=>{const el=find(t);a(el,game+': '+t);a(!el.disabled);el.onclick()},aria=t=>{const el=walk(main).find(n=>n.attrs['aria-label']===t);a(el,t);a(!el.disabled);el.onclick()};
 const saved=()=>JSON.parse(storage.get('family-classic-v1-'+game+'-guest')),tick=()=>{a(queue.length,'CPU scheduled');queue.shift()()};
 const opponent=label('Play against');opponent.value='computer';opponent.onchange();label('Computer difficulty').value='hard';
 if(game==='hangman')label('Choose word mode').value='custom';
 if(game==='identity')label('Time per player').value='0';
 click('Start new match');a.equal(saved().settings.opponent,'computer');a.equal(saved().players[1].name,'Computer');
 if(game==='four'){aria('Column 1, row 1 empty');a(walk(main).find(n=>n.attrs['aria-label']==='Column 2, row 1 empty').disabled);tick();a.equal(saved().state.board.filter(Boolean).length,2)}
 if(game==='three'){aria('Square 1 empty');tick();a.equal(saved().state.board.filter(Boolean).length,2)}
 if(game==='squares'){aria('Horizontal line 1');tick();a.equal([...saved().state.h,...saved().state.v].filter(Boolean).length,2)}
 if(game==='draughts'){aria('a3 white disc');aria('b4 empty');tick();a.equal(saved().state.turn,1)}
 if(game==='chess'){aria('e2 white pawn');aria('e4 empty');tick();a.equal(saved().state.turn,1)}
 if(game==='hangman'){const secret=walk(main).find(n=>n.attrs['aria-label']==='Secret word');secret.value='APPLE';click('Let computer guess');tick();a.equal(saved().state.letters.length,1);for(let i=0;i<26&&!saved().finished;i++)tick();a(saved().finished);click('Next round');a.equal(saved().guessTurn,1);a(!saved().state.phase)}
 if(game==='mystery'){aria('Select Alex');a.equal(saved().state.turn,1);a.notEqual(saved().state.targets[1],null);click('Ask question');a.equal(saved().state.turn,2);a(!walk(main).some(x=>x.textContent.startsWith('Your secret:')));tick();a.equal(saved().state.turn,1);a(saved().state.asked[1].length===1||saved().state.finished)}
 if(game==='identity'){click('Start guessing');a(saved().state.botQuiz);a.equal(saved().state.options.length,5);a(walk(main).some(n=>n.className.startsWith('identity-card')&&n.textContent!==saved().state.answer));for(let i=0;i<5;i++)click(saved().state.answer);a.equal(saved().state.winner,1);a(saved().finished)}
 click('Match setup / saved game');click('Resume saved game');a.equal(saved().settings.opponent,'computer');
 console.log('PASS computer mode',game);
}
