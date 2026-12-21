const assert=require('node:assert/strict');global.window=global;require('./puzzles.js');const Q=HuntQuestions,P=PUZZLES;
let cases=0;
for(const count of [1,2,3,4])for(let per=1;per<=Math.floor(32/count);per++)for(const difficulty of ['easy','medium','hard','mixed'])for(const festive of [true,false]){
 let offsets={};for(let round=1;round<=5;round++){
  const cfg={count,per,difficulty,festive,key:'test',offsets,round};
  const plan=Q.plan(cfg),again=Q.plan(cfg);
  assert.deepEqual(plan,again);
  const all=plan.routes.flat();assert.equal(new Set(all.map(x=>x.puzzle)).size,all.length);
  assert.equal(all.length,count*per);
  const shape=r=>r.map(x=>[P[x.puzzle][0],!!x.choices,P[x.puzzle][4]==='Christmas'].join(':')).sort();
  for(const r of plan.routes){assert.deepEqual(shape(r),shape(plan.routes[0]));if(per>=2){assert(r.some(x=>x.choices));assert(r.some(x=>!x.choices));}if(difficulty!=='mixed')assert(r.every(x=>P[x.puzzle][0]===difficulty));if(!festive)assert(r.every(x=>P[x.puzzle][4]!=='Christmas'))}
  for(const x of all.filter(x=>x.choices)){assert.equal(x.choices.length,4);assert.equal(new Set(x.choices).size,4);assert(x.choices.includes(P[x.puzzle][2].split('|')[0]));}
  offsets=plan.next;cases++;
 }
}
const p=(answer,question='What is the answer?')=>['easy',question,answer,'hint'];
for(const [answer,input] of [['reindeer','raindeer'],['rudolph|rudolf','RUDOLF!'],['snowman','snow man'],['father christmas','Santa Claus'],['christmas pudding','Xmas pudding'],['reykjavík','REYKJAVIK'],['12|twelve','12.0'],['12|twelve','twelve'],['£5|5 pounds','5'],['1/4|25%','1/4'],['42','042']])assert(Q.matches(input,p(answer)),answer+' rejected '+input);
for(const [answer,input] of [['12|twelve','1.2'],['12','1,2'],['12','-12'],['12','12 apples'],['12|twelve','thirteen'],['1/4','14'],['reindeer','snowman'],['au','ag'],['12|twelve','twleve'],['true','trie'],['12','12.1']])assert(!Q.matches(input,p(answer)),answer+' wrongly accepted '+input);
let seen=new Set(),offsets2={};for(let round=1;round<=3;round++){let v=Q.plan({count:4,per:6,difficulty:'mixed',key:'series',round,offsets:offsets2});for(const r of v.routes.flat()){assert(!seen.has(r.puzzle));seen.add(r.puzzle)}offsets2=v.next;}
console.log(cases+' deterministic allocation cases passed; matching and cross-round checks passed.');
