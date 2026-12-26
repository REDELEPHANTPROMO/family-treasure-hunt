import assert from 'node:assert/strict';
import {newRoom,mutate,view} from '../supabase/functions/photo-hunt/engine.mjs';
import {ageQuestions} from '../supabase/functions/photo-hunt/age-questions.mjs';
let now=100000,n=0;const run=(s,a,action,p={})=>mutate(s,a,action,p,{now,random:()=>.37,id:()=>String(++n),imageId:'image-'+(++n)});
const add=(s,a)=>run(s,a,'add',{room:'Kitchen',hints:['Look in the kitchen','Kitchen','On a shelf'],bankId:'a'.repeat(64)});
for(const age of [...Object.keys(ageQuestions),'family']){
 let s=newRoom('host',{rules:2,mode:'swap',perPlayer:1,approval:'manual',quizMode:'family',ageGroup:age,penalties:0,finishBonus:0,readyRequired:1});
 s=run(s,'player','join',{name:'Player'});
 s=add(s,'host');s=add(s,'player');
 assert.throws(()=>run(s,'host','start'),/ready/);
 s=run(s,'host','ready',{ready:true});s=run(s,'player','ready',{ready:true});
 assert(view(s,'host',now).ready.every(x=>x.ready));
 s=run(s,'player','remove',{clue:s.clues.find(c=>c.owner==='player').id});assert(!view(s,'host',now).ready.find(x=>x.name==='Player').ready);
 s=add(s,'player');assert.throws(()=>run(s,'host','start'),/ready/);
 s=run(s,'player','ready',{ready:true});s=run(s,'host','start');now+=5001;
 assert(s.deck.every(q=>(age==='family'?Object.values(ageQuestions).flat():ageQuestions[age]).some(row=>row[0]===q.prompt)));
 const clue=view(s,'player',now).clue.id;
 s=run(s,'player','hint',{clue,revealed:0});s=run(s,'player','skip',{clue});assert.equal(view(s,'player',now).me.points,0);
 s=run(s,'player','revisit',{clue});s=run(s,'player','submit',{clue});
 const q=view(s,'player',now).clue.question,correct=s.deck[q.index].answer;
 s=run(s,'player','answer',{clue,choice:q.choices.findIndex(x=>x!==correct),questionIndex:q.index});assert.equal(view(s,'player',now).me.points,1);
 s=run(s,'player','skipQuiz',{clue});assert.equal(view(s,'player',now).me.points,1);
 assert.equal(view(s,'player',now).hintCost,0);assert.equal(view(s,'player',now).penalties,false);
 assert.equal(view(s,'player',now).ageGroup,age);assert.equal(s.finishBonus,false);
}
console.log('PASS: all five age decks plus mixed family, free hints/skips/wrong answers, ready gate, readiness reset after photo changes');
