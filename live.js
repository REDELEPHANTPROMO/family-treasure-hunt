'use strict';
window.FamilyLive=(()=>{
 const kind=location.pathname.endsWith('quiz.html')?'quiz':'hunt';
 const key='family-live-v1-'+kind, endpoint='https://sadaljxewvsiryxqhkdf.supabase.co/functions/v1/family-session';
 const random=n=>Array.from(crypto.getRandomValues(new Uint8Array(n)),v=>v.toString(16).padStart(2,'0')).join('');
 let session=null, adapter=null, remote=null, busy=false, status='', lastSend='', newest='', panel=null, queue=Promise.resolve(), picked='';
 try{session=JSON.parse(localStorage.getItem(key))}catch{}
 const el=(tag,text)=>{const n=document.createElement(tag);if(text!==undefined)n.textContent=text;return n};
 const save=()=>{try{if(session)localStorage.setItem(key,JSON.stringify(session));else localStorage.removeItem(key)}catch{}};
 function forget(){session=null;remote=null;lastSend='';newest='';save();paint()}
 function link(){const u=new URL(location.href);u.search='';u.hash='';u.searchParams.set('live',session.code);return u.href}
 function codeFrom(value){let s=String(value||'').trim();try{s=new URL(s).searchParams.get('live')||''}catch{}return /^[0-9a-f]{12}$/i.test(s)?s.toUpperCase():null}
 async function rpc(action,extra={}){
  const cur=session;if(!cur)throw Error('No online game');
  const r=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action,kind,code:cur.code,token:cur.token,...extra})});
  const v=await r.json();if(!r.ok||v.error)throw Error(v.error||'Game unavailable');if(cur!==session)throw Error('Game changed');return v;
 }
 function apply(v){const prev=remote;remote=v;session.round=v.round;session.generation=v.generation;session.side=v.side;session.host=v.host;save();status='';paint();
  const marker=v.generation+':'+v.round+':'+v.side;
  if(v.side && newest!==marker){newest=marker;lastSend='';adapter.enter(v,prev);}
  if(v.side&&v.started)adapter.start(v);
 }
 function run(action,extra={}){const cur=session;const task=queue.catch(()=>{}).then(async()=>{if(cur!==session)return;busy=true;try{const v=await rpc(action,extra);apply(v);return v}catch(e){status=e.message;paint();throw e}finally{busy=false}});queue=task;return task}
 function safe(action,extra){return run(action,extra).catch(()=>null)}
 async function create(invite,names,side){
  forget();session={code:random(6).toUpperCase(),token:random(32)};save();
  const v=await safe('create',{invite,names});if(!v)return false;
  if(side)await safe('join',{side});return true
 }
 async function join(raw){const code=codeFrom(raw);if(!code)return false;
  if(session?.code!==code){forget();session={code,token:random(32)};save()}
  await safe('read');return true
 }
 async function share(){try{if(navigator.share)await navigator.share({title:'Sharpe Family Games',text:'Join our game',url:link()});else{await navigator.clipboard.writeText(link());status='Invitation copied';paint()}}catch(e){if(e.name!=='AbortError')prompt('Copy this invitation',link())}}
 function btn(label,fn,disabled=false){const b=el('button',label);b.className='secondary';b.disabled=disabled;b.onclick=fn;return b}
 function paint(){
  if(!panel)return;panel.replaceChildren();if(!session){panel.hidden=true;document.querySelector('main').hidden=false;return}panel.hidden=false;document.querySelector('main').hidden=!!remote&&!remote.side;
  const top=el('div');top.className='row';top.append(el('strong','Online game · '+session.code),btn('Share link',share),btn('Copy code',async()=>{try{await navigator.clipboard.writeText(session.code);status='Code copied';paint()}catch{prompt('Game code',session.code)}}));panel.append(top);
  if(status)panel.append(el('p',status));if(!remote){panel.append(el('p','Connecting…'),btn('Retry',()=>safe('read')),btn('Leave online game',forget));return}
  const v=remote;panel.append(el('p','Round '+v.round+' · '+(v.started?'In progress / results':'Waiting for teams')+(v.host?' · Host':'')));
  if(!v.side){const picker=el('select');picker.append(new Option('Choose your team',''));v.names.forEach((n,i)=>{const o=new Option(n+(v.players[i+1]?' (taken)':''),i+1);o.disabled=!!v.players[i+1];picker.append(o)});picker.value=picked;picker.onchange=()=>{picked=picker.value};panel.append(picker,btn('Join team',()=>{if(picker.value)safe('join',{side:Number(picker.value)})}));}
  const ready=Object.values(v.players).filter(p=>p.ready).length;
  const rounds=[...new Set([...Object.values(v.scores).map(x=>x.round),v.round])].sort((a,b)=>a-b);
  const tbl=el('table');const head=el('tr');['Team',...rounds.map(r=>'R'+r),'Total','Status'].forEach(x=>head.append(el('th',x)));tbl.append(head);
  v.names.forEach((n,i)=>{const side=i+1, row=el('tr'),scores=Object.values(v.scores).filter(x=>x.side===side);row.append(el('td',n));rounds.forEach(r=>row.append(el('td',v.scores[r+':'+side]?.points??'—')));row.append(el('td',scores.reduce((a,x)=>a+x.points,0)),el('td',v.scores[v.round+':'+side]?.done?'Finished':v.players[side]?.ready?'Ready':v.players[side]?'Joined':'Not joined'));tbl.append(row)});
  const wrap=el('div');wrap.className='score-scroll';wrap.append(tbl);panel.append(wrap);
  if(!v.started&&v.side){const can=adapter?.canReady();panel.append(btn(v.players[v.side]?.ready?'Ready ✓':'I am ready',()=>safe('ready'),!can||v.players[v.side]?.ready))}
  if(v.host){if(!v.started)panel.append(btn('Start all teams ('+ready+'/'+v.names.length+' ready)',()=>safe('start'),ready!==v.names.length));
   else {const complete=v.names.every((_,i)=>v.scores[v.round+':'+(i+1)]?.done);panel.append(btn('Next round · carry scores',()=>change('next'),!complete))}
   panel.append(btn('Reset all scores · keep names',()=>{if(confirm('Reset the scores and restart round 1 for everyone?'))change('reset')}));
  }
  panel.append(btn('Leave online game',()=>{if(confirm('Leave this online game on this phone?')){forget();adapter.leave?.()}}));
 }
 function change(action){try{const invite=adapter.next(remote,action==='reset');safe(action,{invite,round:remote.round,generation:remote.generation})}catch(e){status=e.message;paint()}}
 function update(){if(!remote||!session||!remote.side||!remote.started)return;const data=adapter.score();if(!data)return;const p={...data,round:remote.round,generation:remote.generation}, sig=JSON.stringify(p);if(sig===lastSend)return;lastSend=sig;safe('score',p).then(v=>{if(!v&&lastSend===sig)lastSend=''})}
 function mount(a){adapter=a;panel=el('section');panel.className='panel live-online';panel.id='liveOnline';const main=document.querySelector('main');main.before(panel);panel.hidden=true;
  const incoming=new URL(location.href).searchParams.get('live');if(incoming){const u=new URL(location.href);u.searchParams.delete('live');history.replaceState(null,'',u);join(incoming)}else if(session)safe('read');
  setInterval(()=>{if(!session||busy||document.hidden)return;safe('read').then(update)},3000);paint();
 }
 return {mount,create,join,codeFrom,share,update,forget,paint,active:()=>!!session,remote:()=>remote,ready:()=>safe('ready'),link:()=>session?link():''};
})();
