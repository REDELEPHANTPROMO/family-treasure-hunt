import assert from 'node:assert/strict';
import {newRoom,mutate,view,canImage} from '../supabase/functions/photo-hunt/engine.mjs';
let now=100000,seq=0;const ctx=()=>({now,random:()=>.37,id:()=>String(++seq),imageId:'image-'+(++seq)});
const run=(s,a,action,p={})=>mutate(s,a,action,p,ctx());
const add=(s,a)=>run(s,a,'add',{room:'Kitchen',hints:['A riddle','Kitchen','On a shelf']});
const show=(s,a)=>view(s,a,now);
let s=newRoom('host',{rules:2,mode:'swap',perPlayer:1,approval:'manual',quizMode:'challenge',finishBonus:true});
s=run(s,'a','join',{name:'A'});s=run(s,'b','join',{name:'B'});
for(const a of ['host','a','b'])s=add(s,a);
assert.equal(show(s,'a').clues.length,1);assert.equal(canImage(s,'a',s.clues[0].image),false);
s=run(s,'host','start');assert.equal(show(s,'a').clue,null);assert.throws(()=>run(s,'a','skip',{clue:s.players[1].order[0]}));
now+=5001;
for(const p of s.players){assert.equal(p.order.length,2);assert(!p.order.some(id=>s.clues.find(c=>c.id===id).owner===p.actor))}
const first=show(s,'a').clue.id;s=run(s,'a','hint',{clue:first,revealed:0});assert.throws(()=>run(s,'a','hint',{clue:first,revealed:0}));s=run(s,'a','skip',{clue:first});assert.equal(show(s,'a').me.points,-2);
function submitAndAnswer(s,a,wrong=false){const id=show(s,a).clue.id;s=run(s,a,'submit',{clue:id});let p=s.players.find(x=>x.actor===a);let e=p.entries[id];const prev=e.questionIndex;if(wrong){let q=s.deck[e.questionIndex];s=run(s,a,'answer',{clue:id,choice:q.choices.findIndex(v=>v!==q.answer),questionIndex:prev});e=s.players.find(x=>x.actor===a).entries[id];assert.notEqual(e.questionIndex,prev);assert.throws(()=>run(s,a,'answer',{clue:id,choice:0,questionIndex:prev}))}
 let q=s.deck[e.questionIndex];s=run(s,a,'answer',{clue:id,choice:q.choices.indexOf(q.answer),questionIndex:e.questionIndex});return s}
s=submitAndAnswer(s,'a',true);assert.equal(show(s,'a').clue,null);s=run(s,'a','revisit',{clue:first});s=submitAndAnswer(s,'a');assert(show(s,'a').done);
now+=1000;for(let i=0;i<2;i++)s=submitAndAnswer(s,'b');
now+=1000;for(let i=0;i<2;i++)s=submitAndAnswer(s,'host');
assert.equal(s.phase,'review');assert.equal(show(s,'a').outstanding,6);
for(const owner of ['host','a','b'])for(const q of show(s,owner).pending){assert(canImage(s,owner,q.image));assert.throws(()=>run(s,owner==='a'?'b':'a','judge',{player:q.playerId,clue:q.clueId,submission:q.id,accept:true}),/owner/);s=run(s,owner,'judge',{player:q.playerId,clue:q.clueId,submission:q.id,accept:!(q.name==='B'&&owner==='host')});assert(!canImage(s,owner,q.image))}
assert.equal(s.phase,'finished');const board=show(s,'a').scoreboard;assert.equal(board.find(x=>x.name==='A').points,6);assert.equal(board.find(x=>x.name==='A').finishBonus,3);assert.equal(board.find(x=>x.name==='B').finishBonus,0);assert.equal(board.find(x=>x.name==='Host').finishBonus,2);
let f=newRoom('h',{rules:2,mode:'race',quizMode:'family',approval:'hybrid',minutes:1});f=add(f,'h');f=run(f,'x','join',{name:'X'});f=run(f,'h','start');now+=5001;let c=show(f,'x').clue;f=run(f,'x','submit',{clue:c.id});let e=f.players[0].entries[c.id],q=f.deck[e.questionIndex],w=q.choices.findIndex(v=>v!==q.answer);f=run(f,'x','answer',{clue:c.id,choice:w,questionIndex:e.questionIndex});assert.equal(show(f,'x').clue.question.index,e.questionIndex);assert.throws(()=>run(f,'x','answer',{clue:c.id,choice:w}));f=run(f,'x','skipQuiz',{clue:c.id});let row=show(f,'h').pending[0];f=run(f,'h','judge',{player:row.playerId,clue:row.clueId,submission:row.id,accept:true});assert.equal(show(f,'x').me.points,-1);
let old=newRoom('h',{mode:'round',quizVersion:1});old=add(old,'h');old=run(old,'a','join',{name:'A'});old=run(old,'h','start');assert.equal(show(old,'a').clue.status,'searching');
console.log('PASS: swap ownership, secret clues, five-second start, hint idempotence, skip/recovery, new question, family retry, final verification, rejection, bonus and legacy round');
