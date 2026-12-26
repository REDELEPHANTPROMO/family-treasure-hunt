import assert from 'node:assert/strict';
import {newRoom,mutate,view,canImage} from '../supabase/functions/photo-hunt/engine.mjs';
let now=100000,seq=0;
const run=(s,a,action,p={})=>mutate(s,a,action,p,{now,random:()=>.37,id:()=>String(++seq),imageId:'image-'+(++seq)});
const show=(s,a)=>view(s,a,now);
function create(quizMode='family',minutes=0){
 let s=newRoom('host',{rules:2,mode:'race',approval:'live',quizMode,minutes,finishBonus:false});
 s=run(s,'host','add',{room:'Kitchen',hints:['A riddle','Kitchen']});
 for(const a of ['a','b'])s=run(s,a,'join',{name:a.toUpperCase()});
 s=run(s,'host','start');now+=5001;return s;
}
const submit=(s,a)=>run(s,a,'submit',{clue:show(s,a).clue.id});
const judge=(s,q,accept,actor='host')=>run(s,actor,'judge',{player:q.playerId,clue:q.clueId,submission:q.id,accept});
let s=create();const id=show(s,'a').clue.id;
s=submit(s,'a');let v=show(s,'a');assert.equal(v.clue.status,'pending');assert.equal(v.clue.question,null);assert.equal(v.me.points,0);assert.equal(v.me.done,0);
let q=show(s,'host').pending[0];assert(canImage(s,'host',q.image));assert(!canImage(s,'b',q.image));assert.equal(show(s,'b').pending.length,0);
for(const action of ['skip','hint','submit','answer','finish'])assert.throws(()=>run(s,'a',action,{clue:id,choice:0,revealed:0}));
assert.throws(()=>judge(s,q,true,'b'));
s=judge(s,q,false);v=show(s,'a');assert.equal(v.clue.status,'searching');assert.equal(v.clue.question,null);assert.equal(v.me.points,-1);assert.throws(()=>judge(s,q,false));
s=submit(s,'a');q=show(s,'host').pending[0];s=judge(s,q,true);v=show(s,'a');assert.equal(v.clue.status,'quiz');assert(v.clue.question);assert.equal(v.me.found,1);assert.equal(v.me.points,0);assert.throws(()=>judge(s,q,true));assert.equal(show(s,'host').pending.length,0);
let e=s.players[0].entries[id],question=s.deck[e.questionIndex];s=run(s,'a','answer',{clue:id,questionIndex:e.questionIndex,choice:question.choices.indexOf(question.answer)});assert.equal(show(s,'a').me.points,2);
s=submit(s,'b');s=judge(s,show(s,'host').pending[0],true);e=s.players[1].entries[id];question=s.deck[e.questionIndex];s=run(s,'b','answer',{clue:id,questionIndex:e.questionIndex,choice:question.choices.indexOf(question.answer)});assert.equal(s.phase,'finished');
s=create('off');s=submit(s,'a');s=judge(s,show(s,'host').pending[0],true);assert(show(s,'a').done);assert.equal(show(s,'a').me.points,1);
s=create('family',1);s=submit(s,'a');now+=60000;assert.equal(show(s,'a').phase,'review');s=judge(s,show(s,'host').pending[0],true);assert.equal(s.phase,'finished');assert.equal(show(s,'a').me.quizCorrect,0);
assert.notEqual(newRoom('host',{rules:2,mode:'swap',approval:'live'}).approval,'live');
console.log('PASS: live manual approval gates quiz, retry and rejection scoring, owner permission, no double-count, photo-only and timed finish');
