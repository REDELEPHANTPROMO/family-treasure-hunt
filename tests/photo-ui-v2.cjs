const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict');
const root={innerHTML:'',querySelectorAll:()=>[],addEventListener(){},querySelector:()=>null};
const context={console,crypto:globalThis.crypto,URL,Map,Set,Date,Math,JSON,localStorage:{getItem:()=>null,setItem(){}},navigator:{onLine:true},location:{href:'https://redelephantpromo.github.io/family-treasure-hunt/photo-hunt.html'},window:{addEventListener(){}},document:{getElementById:()=>root,addEventListener(){},querySelectorAll:()=>[]},setInterval(){},setTimeout(){},clearTimeout(){}};
context.window.window=context.window;vm.createContext(context);
let code=fs.readFileSync('photo-hunt.js','utf8');
code=code.replace(/setInterval\(poll,3000\);[\s\S]*?\}\)\(\);\s*$/,'globalThis.test={createForm,displayCode,codeOf,newCode,v2Lobby,v2Game,v2Finished,set(v){state=v;session={code:"FE00000000"};setup.mode=v.mode;},setup,render};})();');
vm.runInContext(code,context);const t=context.test;
for(let i=0;i<100;i++){const c=t.newCode();assert.equal(t.displayCode(c).length,6);assert.equal(t.codeOf(t.displayCode(c)),c)}
assert.equal(t.codeOf('0A12345678'),'0A12345678');
const state={rules:2,role:'host',mode:'swap',phase:'lobby',quizMode:'off',title:'Swap',now:Date.now(),total:0,clues:[],scoreboard:[],me:{id:'host',name:'Host',points:0,done:0,total:0},ready:[{id:'host',name:'Host',count:0}],perPlayer:1,players:[],minutes:0};
t.set(state);assert(t.createForm().includes('Photographs per player'));assert(t.v2Lobby().includes('Private game code'));
t.set({...state,phase:'active',startedAt:Date.now()-1000,deadline:null,clue:{number:1,id:'c',image:'p',status:'searching',hintCount:3,hints:[]},me:{...state.me,total:1}});assert(t.v2Game().includes('Skip photograph (−1)'));assert(t.v2Game().includes('Enlarge photo'));
t.set({...state,phase:'review',outstanding:1,pending:[{id:'s',playerId:'p',clueId:'c',name:'Ellie',original:'a',image:'b'}]});assert(t.v2Game().includes('Review your original photos'));assert(t.v2Game().includes('Reject −1'));
console.log('PASS: shorter invitation code round trip, legacy code, swap setup, hunt and review UI markup');
