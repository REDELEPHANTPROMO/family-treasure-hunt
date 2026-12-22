'use strict';
const vm=require('node:vm'),fs=require('node:fs'),a=require('node:assert/strict'),E=require('../classic-engine.js');
class Node{constructor(tag){this.tagName=tag;this.children=[];this.attrs={};this.style={setProperty(){}};this.textContent='';this.value='';this.className='';this.disabled=false}append(...n){this.children.push(...n)}replaceChildren(...n){this.children=n}setAttribute(k,v){this.attrs[k]=v}}
const walk=n=>[n,...n.children.flatMap(walk)];
for(const game of ['four','three','squares','draughts','chess','hangman','mystery','identity']){
 const main=new Node('main'),storage=new Map(),A={defaultCode:'AV3:000000000000',valid:()=>true,node:()=>new Node('svg'),editor:(x,f)=>{f(x);return new Node('section')}},live={profileName:()=>'',profileAvatar:()=>A.defaultCode,questionIdentity:()=>'',mount:()=>{}},sound={play(){}},celebrate={title(){},card:()=>new Node('section')};
 let timer, clock=10000;const FakeDate={now:()=>clock};const ctx={setInterval:fn=>{timer=fn},document:{getElementById:()=>main,createElement:t=>new Node(t)},location:{href:'https://test.invalid/classic.html?game='+game},URL,Math,Date:FakeDate,localStorage:{getItem:k=>storage.get(k),setItem:(k,v)=>storage.set(k,v)},window:{ClassicEngine:E,FamilyLive:live,FamilyAvatar:A},FamilySound:sound,FamilyCelebrate:celebrate,confirm:()=>true};
 vm.runInNewContext(fs.readFileSync('classic.js','utf8'),ctx);
 const find=t=>walk(main).find(n=>n.textContent===t),click=t=>{const el=find(t);a(el,game+': '+t);a(!el.disabled);el.onclick()},aria=t=>{const el=walk(main).find(n=>n.attrs['aria-label']===t);a(el,t);a(!el.disabled);el.onclick()};
 click('Start new match');a(walk(main).some(n=>n.className==='classic-score'));
 if(game==='four'){for(const col of [1,2,1,2,1,2,1])aria('Column '+col+', row 1 empty');a(find('Player 1 wins!'))}
 if(game==='three'){for(const i of [1,4,2,5,3])aria('Square '+i+' empty');a(find('Player 1 wins!'))}
 if(game==='squares'){aria('Horizontal line 1');aria('Vertical line 1');a(find('Player 1 • Your turn'))}
 if(game==='draughts'){aria('a3 white disc');aria('b4 empty');a(find('Player 2 • Black'))}
 if(game==='chess'){aria('e2 white pawn');aria('e4 empty');a(walk(main).some(n=>n.attrs['aria-label']==='e4 white pawn'))}
 if(game==='hangman'){click('A');a(walk(main).find(n=>n.tagName==='button'&&n.textContent==='A').disabled)}
 if(game==='mystery'){aria('Select Alex');click('Player 2 — ready');aria('Select Sam');click('Player 1 — ready');click('Ask question');a(find('Player 2 — ready'));click('Player 2 — ready');aria('Select Alex');a(find('Player 2 wins!'))}
 if(game==='identity'){click('Start guessing');a(walk(main).some(n=>n.className.startsWith('identity-card')));click('✓ Correct');click('↻ Pass');click('End turn');a(find('Start guessing'));click('Start guessing');click('↻ Pass');clock+=61000;timer();a(find('Player 1 wins!'))}
 click('Match setup / saved game');click('Resume saved game');a(walk(main).some(n=>n.className==='classic-score'));
 if(game==='hangman'){
  click('Match setup / saved game');walk(main).find(n=>n.tagName==='select').value='custom';click('Start new match');
  a(find('Player 1 • Choose a secret word'));let secret=walk(main).find(n=>n.attrs['aria-label']==='Secret word');a.equal(secret.type,'password');
  secret.value='bad word';click('Hide word & pass phone');a(find('Enter a single word using 2–24 letters, without spaces or numbers.'));
  secret.value='apple';click('Hide word & pass phone');a(find('Player 2 • Your turn'));a(!walk(main).some(n=>n.value==='apple'||n.textContent.includes('APPLE')));a(!walk(main).some(n=>n.type==='password'));
  click('Match setup / saved game');click('Resume saved game');a(find('Player 2 • Your turn'));
  for(const l of 'APLE')walk(main).find(n=>n.tagName==='button'&&n.textContent===l).onclick();
  a(find('Player 2 wins!'));a(find('The word was APPLE'));click('Next round');a(find('Player 2 • Choose a secret word'));
  secret=walk(main).find(n=>n.attrs['aria-label']==='Secret word');secret.value='apple';click('Hide word & pass phone');a(find('Player 1 • Your turn'));
  for(const [i,l] of [...'BCDFGH'].entries()){walk(main).find(n=>n.tagName==='button'&&n.textContent===l).onclick();const fig=walk(main).find(n=>n.className.startsWith('hang-figure'));a.equal(fig.children.length,i+1)}
  a(find('Player 2 wins!'));a(find('2 wins'));console.log('PASS custom Hangman: masked input, validation, hidden word, saved game, win/loss, alternating roles');
 }
 if(['four','three','squares'].includes(game)){click('Match setup / saved game');const selects=walk(main).filter(n=>n.tagName==='select');selects[0].value='6';if(game==='three'){selects[0].onchange();selects[1].value='5'}click('Start new match');const saved=JSON.parse(storage.get('family-classic-v1-'+game+'-guest'));if(game==='four'){a.equal(saved.state.goal,6);a.equal(saved.state.w,9);aria('Column 1, row 1 empty');a(walk(main).some(n=>n.className.includes('new-token')))}else if(game==='three'){a.equal(saved.state.w,6);a.equal(saved.state.goal,5)}else a.equal(saved.state.boxes.length,36)}
 console.log('PASS UI and saved match',game);
}
