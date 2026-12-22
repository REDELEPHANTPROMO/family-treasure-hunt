'use strict';
const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs');
class Node {
 constructor(tag,text=''){this.tagName=tag;this.textContent=text;this.children=[];this.attrs={};this.style={};this.value='';this.className='';this.disabled=false}
 append(...n){this.children.push(...n)} prepend(...n){this.children.unshift(...n)} replaceChildren(...n){this.children=n}
 setAttribute(k,v){this.attrs[k]=v} add(n){this.append(n)} get outerHTML(){return '<'+this.tagName+'>'+this.innerHTML+'</'+this.tagName+'>'}
}
const walk=n=>[n,...n.children.flatMap(walk)], find=(n,t)=>walk(n).find(x=>x.textContent===t);
const storage=new Map(),main=new Node('main'),ids={speedApp:main,gameTitle:new Node('b'),gameIcon:new Node('span')},effects=[];
let adapter,actions=[],room;
const document={createElement:t=>new Node(t),createElementNS:(_,t)=>new Node(t),getElementById:id=>ids[id]||walk(main).find(x=>x.id===id),addEventListener(){},title:''};
const ctx={document,localStorage:{getItem:k=>storage.get(k)||null,setItem:(k,v)=>storage.set(k,v)},location:{href:'https://example.test/speed.html?mode=buzzer'},URL,Date,Math,Option:class extends Node{constructor(x,v){super('option',x);this.value=v}},setInterval(){},window:{FamilyLive:{mount(a){adapter=a},action:async(type,extra)=>{actions.push({type,extra});return room}},FamilySound:{play:t=>effects.push(t)}}};ctx.window.window=ctx.window;vm.createContext(ctx);
for(const f of ['avatar.js','speed.js']){vm.runInContext(fs.readFileSync(f,'utf8'),ctx);Object.assign(ctx,ctx.window)}
const A=ctx.FamilyAvatar;
assert(A.valid('AV1:1230121201'));assert(!A.valid('AV1:9999999999'));assert(!A.valid('<script>'));
const character=A.node('AV1:1230121201','trophy');assert(character.innerHTML.includes('av-cup'));assert(character.attrs.class.includes('pose-trophy'));
let avatar;const editor=A.editor(A.defaultCode,v=>avatar=v);assert(A.valid(avatar));const selects=walk(editor).filter(e=>e.tagName==='select');assert.equal(selects.length,5);const swatches=walk(editor).filter(e=>e.className==='colour-swatch');assert.equal(swatches.length,31);const skin=swatches.find(e=>e.attrs['aria-label']==='Skin: Dark brown');assert.equal(skin.style.backgroundColor,'#59372a');skin.onclick();assert.equal(skin.attrs['aria-pressed'],'true');assert.equal(avatar[4],'5');const blue=swatches.find(e=>e.attrs['aria-label']==='Eyes: Blue');blue.onclick();assert.equal(avatar[7],'1');const ginger=swatches.find(e=>e.attrs['aria-label']==='Hair colour: Ginger (copper)');ginger.onclick();assert.equal(ginger.style.backgroundColor,'#d5792d');assert.equal(avatar[6],'4');const orange=swatches.find(e=>e.attrs['aria-label']==='Hair colour: Bright orange');orange.onclick();assert.equal(avatar[6],'7');selects[4].value='9';selects[4].onchange();assert.equal(avatar[13],'9');assert(A.node(avatar).innerHTML.includes('#f39a36'));A.saveGuest(avatar);assert.equal(A.guest(),avatar);
assert(find(main,'🔴 Buzzer Battle'));assert.equal(ids.gameTitle.textContent,'BUZZER BATTLE');
const cfg={variant:'buzzer',length:2,category:'Mixed',difficulty:'mixed',seconds:30};
room={code:'AABBCCDDEEFF',round:1,generation:1,invite:JSON.stringify(cfg),started:true,side:1,host:true,names:['Test A','Test B'],players:{1:{avatar},2:{avatar:'AV1:0100010000'}},scores:{},speed:{phase:'open',idx:0,total:2,server_now:new Date().toISOString(),opened:new Date(Date.now()-1000).toISOString(),deadline:new Date(Date.now()+30000).toISOString(),prompt:'Test question?',options:['One','Two'],responded:[],turn:null}};
adapter.onRemote(room);assert(find(main,'BUZZ!'));assert(!find(main,'One'));const order=walk(main);assert(order.indexOf(find(main,'Test question?'))<order.indexOf(find(main,'BUZZ!')));
(async()=>{await find(main,'BUZZ!').onclick();assert.equal(actions[0].type,'speed_buzz');assert(effects.includes('buzz'));room.speed.turn='2';adapter.onRemote(room);assert(!find(main,'BUZZ!'));assert(find(main,'Test B has the buzzer.'));room.speed.turn='1';room.speed.turn_until=new Date(Date.now()+5000).toISOString();adapter.onRemote(room);assert(find(main,'One'));await find(main,'One').onclick();assert.equal(actions[1].type,'speed_answer');room.speed.mine={correct:false,points:-1};room.speed.turn=null;room.speed.responded=['1'];adapter.onRemote(room);assert(!find(main,'BUZZ!'));assert(effects.includes('wrong'));
console.log('PASS: avatar code, controls and persistence; Buzzer Battle question-before-buzzer, options gated by turn, wrong-answer exclusion and sounds');})().catch(e=>{console.error(e);process.exitCode=1});
