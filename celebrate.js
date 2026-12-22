'use strict';
// Original, short synthesized victory fanfare; no external audio assets.
window.FamilyCelebrate=(()=>{
 const storageKey='family-celebrated-v1',recent=new Set();
 try{for(const k of JSON.parse(localStorage.getItem(storageKey)||'[]'))recent.add(k)}catch{}
 let audio=null,playing=false;
 const Audio=window.AudioContext||window.webkitAudioContext;
 function unlock(){
  if(!Audio)return;
  try{if(!audio)audio=new Audio();if(audio.state==='suspended')audio.resume().catch(()=>{})}catch{}
 }
 function fanfare(manual=false){
  if(window.FamilySound&&!FamilySound.enabled())return false;if(manual)unlock();
  if(!audio||playing)return false;
  const start=()=>{
   if(audio.state!=='running'||playing)return false;
   playing=true;
   const t=audio.currentTime+.035,master=audio.createGain();master.gain.value=.22;master.connect(audio.destination);
   function note(freq,at,len,vol=.25,type='triangle'){
    const osc=audio.createOscillator(),gain=audio.createGain();osc.type=type;osc.frequency.value=freq;gain.gain.setValueAtTime(0,t+at);gain.gain.linearRampToValueAtTime(vol,t+at+.018);gain.gain.exponentialRampToValueAtTime(.001,t+at+len);osc.connect(gain);gain.connect(master);osc.start(t+at);osc.stop(t+at+len+.03);
   }
   [[523.25,0,.20],[659.25,.15,.20],[783.99,.30,.22],[1046.5,.48,.33],[880,.78,.18],[1046.5,.96,.64]].forEach(([f,at,len])=>note(f,at,len,.34));
   for(const f of [261.63,329.63,392,523.25])note(f,.48,.32,.12,'sine');
   for(const f of [261.63,329.63,392,523.25,659.25,783.99])note(f,.96,.66,.13,'sine');
   setTimeout(()=>{try{master.disconnect()}catch{}playing=false},1850);return true;
  };
  if(audio.state==='running')return start();
  try{audio.resume().then(start).catch(()=>{})}catch{}
  return false;
 }
 if(typeof document.addEventListener==='function'){
  for(const event of ['pointerup','touchend','click','keydown'])document.addEventListener(event,unlock,{capture:true,passive:true});
  document.addEventListener('click',e=>{if(e.target?.closest?.('[data-family-fanfare]'))fanfare(true)});
 }
 function once(key){
  if(!key||recent.has(key))return false;
  recent.add(key);while(recent.size>100)recent.delete(recent.values().next().value);
  try{localStorage.setItem(storageKey,JSON.stringify([...recent]))}catch{}
  fanfare();return true;
 }
 function rank(results,side){
  const sorted=[...results].filter(x=>Number.isFinite(x.points)&&Number.isFinite(x.seconds)).sort((a,b)=>b.points-a.points||a.seconds-b.seconds);
  if(!sorted.length)return null;
  const best=sorted[0],winners=sorted.filter(r=>r.points===best.points&&r.seconds===best.seconds);
  return {names:winners.map(r=>r.name).join(' & '),sides:winners.map(r=>r.side),points:best.points,tied:winners.length>1,you:winners.some(r=>r.side===side)};
 }
 function liveResult(v){
  if(!v?.started||v.open||!(v.host||v.side)||!v.names?.length)return null;
  const rows=v.names.map((name,i)=>{const r=v.scores?.[v.round+':'+(i+1)];return r?.done?{name,side:i+1,points:r.points,seconds:r.seconds}:null});
  if(!rows.every(Boolean))return null;const r=rank(rows,v.side);r.avatars=r.sides.map(i=>v.players?.[i]?.avatar);return r;
 }
 const escape=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 function copy(result,completion){
  return completion?{heading:'Well done!',sub:'Round complete',name:result.names,points:result.points}:{heading:result.you?(result.tied?'You tied for first!':'You won!'):(result.tied?'Joint winners!':'We have a winner!'),sub:result.tied?'JOINT FIRST PLACE':'FIRST PLACE',name:result.names,points:result.points};
 }
 function decorate(n,result){if(!window.FamilyAvatar)return;const values=result.avatars||[window.FamilyLive?.profileAvatar?.()];const characters=values.filter(FamilyAvatar.valid);if(!characters.length)return;const group=document.createElement('div');group.className='victory-characters';for(const v of characters)group.append(FamilyAvatar.node(v,'trophy'));n.prepend(group)}
 function markup(result,key,completion=false){
  if(!result)return '';
  const c=copy(result,completion),fresh=once(key);
  const avatar=window.FamilyLive?.profileAvatar?.();const visual=window.FamilyAvatar?.valid(avatar)&&(completion||result.you)?'<div class="victory-characters">'+FamilyAvatar.node(avatar,'trophy').outerHTML+'</div>':'';return '<section class="victory-card'+(fresh?' victory-fresh':'')+'" role="status">'+visual+'<div class="victory-trophy" aria-hidden="true">🏆</div><p class="victory-kicker">'+escape(c.sub)+'</p><h2>'+escape(c.heading)+'</h2><strong class="victory-name">'+escape(c.name)+'</strong><p class="victory-points">'+escape(c.points)+' points</p><button type="button" class="victory-replay" data-family-fanfare>♫ Play celebration sound</button></section>';
 }
 function card(result,key,completion=false){
  if(!result)return null;
  const c=copy(result,completion),fresh=once(key),n=document.createElement('section');n.className='victory-card'+(fresh?' victory-fresh':'');n.setAttribute('role','status');
  const add=(tag,txt,cls)=>{const e=document.createElement(tag);e.textContent=txt;if(cls)e.className=cls;n.append(e);return e};
  add('div','🏆','victory-trophy').setAttribute('aria-hidden','true');add('p',c.sub,'victory-kicker');add('h2',c.heading);add('strong',c.name,'victory-name');add('p',c.points+' points','victory-points');const b=add('button','♫ Play celebration sound','victory-replay');b.type='button';b.onclick=()=>fanfare(true);decorate(n,result);return n;
 }
 function title(name,icon){
  const label=document.getElementById?.('gameTitle'),i=document.getElementById?.('gameIcon');
  if(label)label.textContent=name.toUpperCase();if(i&&icon)i.textContent=icon;
  if(typeof document.title==='string')document.title=name+' · Sharpe Family Games';
 }
 return {rank,liveResult,card,markup,title,once,fanfare};
})();

