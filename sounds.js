'use strict';
// Browser-generated original game show effects, fully offline.
window.FamilySound=(()=>{
 let ctx;const Audio=window.AudioContext||window.webkitAudioContext;let enabled=true;
 try{enabled=localStorage.getItem('family-sound-v1')!=='off'}catch{}
 function unlock(){if(!Audio||!enabled)return;try{ctx??=new Audio();if(ctx.state==='suspended')ctx.resume().catch(()=>{})}catch{}}
 function play(type){if(!enabled||!ctx||ctx.state!=='running')return;const start=ctx.currentTime+.02;
  const notes={buzz:[[120,0,.34,'sawtooth'],[170,0,.34,'square']],correct:[[660,0,.14,'triangle'],[880,.12,.24,'triangle']],wrong:[[240,0,.15,'triangle'],[140,.14,.3,'sawtooth']],count:[[740,0,.08,'sine']],join:[[440,0,.12,'triangle'],[660,.12,.17,'triangle']],start:[[392,0,.15,'triangle'],[523,.14,.15,'triangle'],[784,.28,.25,'triangle']]}[type]||[];
  for(const [freq,at,len,shape] of notes){const o=ctx.createOscillator(),g=ctx.createGain();o.type=shape;o.frequency.value=freq;g.gain.setValueAtTime(.001,start+at);g.gain.exponentialRampToValueAtTime(type==='buzz'?.075:.12,start+at+.018);g.gain.exponentialRampToValueAtTime(.001,start+at+len);o.connect(g);g.connect(ctx.destination);o.start(start+at);o.stop(start+at+len+.01)}
 }
 function set(v){enabled=!!v;try{localStorage.setItem('family-sound-v1',enabled?'on':'off')}catch{}if(enabled)unlock()}
 function control(){const b=document.createElement('button');b.type='button';b.className='secondary sound-toggle';const paint=()=>{b.textContent=enabled?'Sound on':'Sound off';b.setAttribute('aria-pressed',String(enabled))};b.onclick=()=>{set(!enabled);paint();play('join')};paint();return b}
 for(const ev of ['pointerdown','keydown'])document.addEventListener(ev,unlock,{capture:true,passive:true});
 return {play,enabled:()=>enabled,control};
})();
