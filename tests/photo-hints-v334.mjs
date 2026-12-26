import assert from 'node:assert/strict';
import {newRoom,mutate,view} from '../supabase/functions/photo-hunt/engine.mjs';
import {orderedHints} from '../supabase/functions/photo-hunt/race-v2.mjs';
const room='Kitchen',base={room,hintLayout:2};
for(const [hints,expected] of [
 [['A riddle',room],['A riddle',room]],
 [['A riddle',room,'On the table'],['A riddle',room,'On the table']],
 [['A riddle','Near something warm','Kitchen · On the table'],['A riddle','Near something warm','Kitchen · On the table']],
 [['A riddle','Near something warm',room],['A riddle','Near something warm',room]],
 [['A riddle','', ''],['A riddle',room]],
]) assert.deepEqual(orderedHints({...base,hints}),expected);
assert.deepEqual(orderedHints({room,hints:['A riddle','other','On the shelf']}),['A riddle',room,'On the shelf']);
let now=100000,seq=0;
const run=(s,a,action,p={})=>mutate(s,a,action,p,{now,random:()=>.37,id:()=>String(++seq),imageId:'image-'+(++seq)});
for(const mode of ['race','swap','round']){
 let s=newRoom('h',mode==='round'?{mode,quizVersion:1}:{rules:2,mode,perPlayer:1,quizMode:'off'});
 const hints=['A riddle','Near something warm','Kitchen · On the table'];
 s=run(s,'h','add',{...base,hints});
 s=run(s,'p','join',{name:'Player'});
 if(mode==='swap')s=run(s,'p','add',{...base,hints:['A riddle',room]});
 s=run(s,'h','start');now+=6000;
 for(let i=0;i<hints.length;i++){const c=view(s,'p',now).clue;assert.equal(c.hints.length,i);s=run(s,'p','hint',{clue:c.id,revealed:i});assert.deepEqual(view(s,'p',now).clue.hints,hints.slice(0,i+1))}
 assert.equal(view(s,'p',now).clue.hintCount,3);
 assert.throws(()=>run(s,'p','hint',{clue:view(s,'p',now).clue.id,revealed:3}));
}
console.log('PASS: automatic room, optional location, custom clue, legacy order, multiplayer reveal and no blank/duplicate charges');
