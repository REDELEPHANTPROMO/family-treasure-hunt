'use strict';
window.FamilyLive=(()=>{
 const kind=location.pathname.endsWith('speed.html')?'speed':location.pathname.endsWith('quiz.html')?'quiz':'hunt';
 const pageMode=kind==='speed'?new URL(location.href).searchParams.get('mode'):null;
 const key='family-live-v1-'+kind+(['practice','buzzer','gamble','survival','bingo'].includes(pageMode)?'-'+pageMode:''), profileKey='family-profile-v1', endpoint='https://sadaljxewvsiryxqhkdf.supabase.co/functions/v1/family-session';
 const random=n=>Array.from(crypto.getRandomValues(new Uint8Array(n)),v=>v.toString(16).padStart(2,'0')).join('');
 let archiving=false;const greeted=new Set();
 let suspended=false;let session=null,profile=null,adapter=null,remote=null,busy=false,status='',lastSend='',newest='',panel=null,profileBar=null,dialog=null,queue=Promise.resolve(),picked='',profileResolver=null;
 try{session=JSON.parse(localStorage.getItem(key));profile=JSON.parse(localStorage.getItem(profileKey))}catch{}
 const el=(tag,text)=>{const n=document.createElement(tag);if(text!==undefined)n.textContent=text;return n};
 const save=()=>{try{if(session)localStorage.setItem(key,JSON.stringify(session));else localStorage.removeItem(key)}catch{}};
 const pendingKey='family-profile-pending',questionPrefix='sharpe-family-quiz-v1-seen-';
 function readLocal(k,fallback){try{return JSON.parse(localStorage.getItem(k))??fallback}catch{return fallback}}
 function writeLocal(k,value){try{localStorage.setItem(k,JSON.stringify(value));return true}catch{return false}}
 const profileIdentity=()=>profile?.token?.slice(0,16)||'';
 // Stable per-profile queues; delete only the exact acknowledged event.
 const lock=(key,fn)=>navigator.locks?.request?navigator.locks.request(key,fn):fn();
 function readPending(){return readLocal(pendingKey,[])}
 async function flushArchive(){
  if(archiving||!profile?.token||!navigator.onLine)return;
  const token=profile.token;archiving=true;
  try{await lock('family-score-sync',async()=>{
   for(const item of readPending().filter(x=>x.token===token)){
    if(profile?.token!==token||!navigator.onLine)break;
    await request({action:'profile_record',code:'000000000000',...item},5000);
    if(!writeLocal(pendingKey,readPending().filter(x=>!(x.token===token&&x.gameId===item.gameId&&x.kind===item.kind))))break;
   }
  })}catch{}finally{archiving=false}
 }
 function archive(data){
  if(!profile?.token||session)return;
  const item={token:profile.token,kind,...data},items=readPending();
  if(!items.some(x=>x.token===item.token&&x.gameId===item.gameId&&x.kind===item.kind))writeLocal(pendingKey,[...items,item]);
  flushArchive()
 }
 function readQuestions(key){const m=readLocal(key,{});return {...m,seen:m.seen||[],dates:m.dates||{},cycles:m.cycles||{},recent:m.recent||[],pending:m.pending||[]}}
 function mergeQuestions(local,remote){
  const data=Array.isArray(remote)?{seen:remote}:remote;
  const maxMap=(a,b)=>Object.fromEntries([...new Set([...Object.keys(a||{}),...Object.keys(b||{})])].map(k=>[k,Math.max(Number(a?.[k])||0,Number(b?.[k])||0)]));
  const dates=maxMap(local.dates,data.dates),cycles=maxMap(local.cycles,data.cycles),seen=[...new Set([...local.seen,...(data.seen||[])])];
  const recent=[...new Set([...local.recent,...(data.recent||[])])].sort((a,b)=>(dates[b]||0)-(dates[a]||0)).slice(0,6);
  return {...local,seen,dates,cycles,recent};
 }
 let questionSync=null,lastQuestionPull=0;
 function syncQuestions(pull=true){
  const token=profile?.token;
  if(!token||!navigator.onLine)return Promise.resolve();
  if(questionSync)return questionSync;
  const key=questionPrefix+token.slice(0,16);
  questionSync=lock('family-question-sync:'+key,async()=>{
   try{
    while(profile?.token===token&&navigator.onLine){
     const m=readQuestions(key);
     if(m.importIds?.length){
      const batch=m.importIds.slice(0,100);
      await request({action:'question_import',kind:'quiz',code:'000000000000',token,ids:batch},5000);
      const latest=readQuestions(key);latest.importIds=(latest.importIds||[]).filter(id=>!batch.includes(id));
      if(!writeLocal(key,latest))return;continue;
     }
     const item=m.pending[0];if(!item)break;
     // Upgrade older pending entries to an idempotent event before sending.
     if(!item.event){item.event='offline-'+random(16);if(!writeLocal(key,m))return}
     await request({action:'question_mark',kind:'quiz',code:'000000000000',token,...item},5000);
     const latest=readQuestions(key);latest.pending=latest.pending.filter(x=>x.event!==item.event);
     if(!writeLocal(key,latest))return;
    }
    if(!pull||profile?.token!==token||!navigator.onLine)return;
    const remote=await request({action:'questions_seen',kind:'quiz',code:'000000000000',token},5000);
    if(profile?.token!==token)return;
    const latest=readQuestions(key);
    if(!latest.pending.length&&!latest.importIds?.length&&remote&&writeLocal(key,mergeQuestions(latest,remote)))lastQuestionPull=Date.now();
   }catch{} 
  }).finally(()=>{questionSync=null});
  return questionSync;
 }
 function syncPending(force=false){if(!profile?.token||!navigator.onLine)return;flushArchive();const m=readQuestions(questionPrefix+profileIdentity());if(force||m.pending.length||m.importIds?.length||Date.now()-lastQuestionPull>60000)syncQuestions(true)}
 function saveProfile(){try{if(profile)localStorage.setItem(profileKey,JSON.stringify(profile));else localStorage.removeItem(profileKey)}catch{}lastQuestionPull=0;paintProfile();syncPending(true)}
 function forget(){suspended=false;session=null;remote=null;lastSend='';newest='';save();paint()}
 function link(){const u=new URL(location.href);u.search='';u.hash='';if(kind==='speed'){let variant=pageMode;try{variant=JSON.parse(remote?.invite||'{}').variant||pageMode}catch{}if(['buzzer','gamble','survival','bingo'].includes(variant))u.searchParams.set('mode',variant)}u.searchParams.set('live',session.code);return u.href}
 function codeFrom(value){let s=String(value||'').trim();try{s=new URL(s).searchParams.get('live')||''}catch{}return /^[0-9a-f]{12}$/i.test(s)?s.toUpperCase():null}
 async function request(body,timeout=12000){
  if(!navigator.onLine)throw Error('Offline. Connect to the internet for online games and profile synchronisation.');
  const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),timeout);
  try{
   const r=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body),signal:controller.signal,cache:'no-store'});
   const v=await r.json();if(!r.ok||v.error)throw Error(v.error||'Game unavailable');return v
  }catch(e){if(e.name==='AbortError')throw Error('Connection timed out. Try again when connected.');throw e}finally{clearTimeout(timer)}
 }
 function profileRpc(action,token,extra={}){return request({action,kind,code:'000000000000',token,...extra})}
 async function rpc(action,extra={}){
  const cur=session;if(!cur)throw Error('No online game');
  const v=await request({action,kind,code:cur.code,token:cur.token,known_names:remote?.names,...extra});
  if(cur!==session)throw Error('Game changed');return v;
 }
 function apply(v){const prev=remote;if(prev&&JSON.stringify(prev.names)===JSON.stringify(v.names)){for(const [side,player] of Object.entries(v.players||{})){if(!player.avatar&&prev.players[side]?.avatar)player.avatar=prev.players[side].avatar}}remote=v;session.round=v.round;session.generation=v.generation;session.side=v.side;session.host=v.host;save();status='';paint();
  const marker=v.generation+':'+v.round+':'+v.side;
  if(v.open&&v.side&&!greeted.has(v.code+':'+v.side)){greeted.add(v.code+':'+v.side);window.FamilySound?.play('join')}
  if(!v.open&&v.side&&newest!==marker){newest=marker;lastSend='';adapter.enter(v,prev);paint()}
  if(!v.open&&v.side&&v.started)adapter.start(v);
  adapter.onRemote?.(v);
 }
 function run(action,extra={}){const cur=session;const task=queue.catch(()=>{}).then(async()=>{if(cur!==session)return;busy=true;try{const v=await rpc(action,extra);apply(v);return v}catch(e){status=e.message;paint();throw e}finally{busy=false}});queue=task;return task}
 function safe(action,extra){return run(action,extra).catch(()=>null)}
 function btn(label,fn,disabled=false){const b=el('button',label);b.type='button';b.className='secondary';b.disabled=disabled;b.onclick=fn;return b}
 function currentAvatar(value=profile?.avatar){const A=window.FamilyAvatar;return A?.valid(value)?value:(A?.valid(A.guest())&&!profile?A.guest():A?.defaultCode)}
 function avatarNode(value,pose='idle'){const n=el('span');n.className='player-avatar character-avatar';if(window.FamilyAvatar)n.append(FamilyAvatar.node(FamilyAvatar.valid(value)?value:FamilyAvatar.defaultCode,pose));return n}
 const familyNameKey='family-collection-name-v1',guestNameKey='family-guest-name-v1';
 const familyName=()=>{try{return localStorage.getItem(familyNameKey)||'The Sharpe Family Games'}catch{return 'The Sharpe Family Games'}};
 const guestName=()=>{try{return localStorage.getItem(guestNameKey)||''}catch{return ''}};
 function applyFamilyName(){const title=familyName();const brand=document.getElementById('familyBrand'),heading=document.getElementById('familyHeading');if(brand)brand.textContent=title.replace(/\s+games$/i,'').toUpperCase();if(heading)heading.textContent=title;document.title=title}
 function renameCollection(){
  const d=profileDialog(),h=el('h2','Name your games collection');h.tabIndex=-1;h.autofocus=true;
  const input=el('input');input.type='text';input.maxLength=50;input.value=familyName();input.placeholder='e.g. The Smith Family Games';
  d.replaceChildren(h,el('p','Choose the name displayed on this device. Your player profiles and scores stay the same.'));addLabel(d,'Collection name',input);
  const save=btn('Save name',()=>{const value=input.value.trim();if(!value)return;try{localStorage.setItem(familyNameKey,value)}catch{return alert('This browser could not save the name.')}input.blur();applyFamilyName();closeProfile(null)});
  d.append(save,btn('Cancel',()=>closeProfile(null)));if(!d.open)d.showModal();h.focus({preventScroll:true});
 }
 function paintProfile(){if(!profileBar)return;profileBar.replaceChildren();const who=el('div');who.className='profile-who';who.append(avatarNode(currentAvatar()),el('strong',profile?.name||guestName()||'New player'));const avatar=btn('My Avatar',()=>{if(adapter?.profileLocked?.())alert('Finish your current quiz before changing your avatar.');else showProfile()});avatar.className='full';profileBar.append(who,avatar);if(window.FamilySound)profileBar.append(FamilySound.control());}
 function addLabel(parent,name,input){const l=el('label',name);l.append(input);parent.append(l)}
 function profileDialog(){if(dialog)return dialog;dialog=el('dialog');dialog.className='profile-dialog';document.body.append(dialog);dialog.addEventListener('cancel',()=>{if(profileResolver){profileResolver(null);profileResolver=null}});return dialog}
 function closeProfile(value){dialog?.close();if(profileResolver){const resolve=profileResolver;profileResolver=null;resolve(value)}}
 function ensureProfile(){if(profile?.token&&profile?.name)return Promise.resolve(profile);return new Promise(resolve=>{profileResolver=resolve;showProfile()})}
 function showProfile(){
  const d=profileDialog(),heading=el('h2','My Avatar');heading.tabIndex=-1;heading.autofocus=true;
  d.replaceChildren(heading,el('p','Create your character once and use it across all games.'));
  const name=el('input');name.type='text';name.maxLength=35;name.value=profile?.name||guestName();name.placeholder='Your name or team name';name.autocomplete='off';
  const nameRow=el('div');nameRow.className='avatar-name-row';const display=el('strong',name.value||'No player name yet');
  const editName=btn('Edit player name',()=>{nameEdit.hidden=false;editName.hidden=true;name.focus({preventScroll:true})});
  nameRow.append(display,editName);const nameEdit=el('div');nameEdit.className='avatar-name-edit';nameEdit.hidden=true;addLabel(nameEdit,'Player name',name);
  function finishName(){name.blur();display.textContent=name.value.trim()||'No player name yet';nameEdit.hidden=true;editName.hidden=false;editName.focus({preventScroll:true})}
  const done=btn('Done',finishName);name.addEventListener('keydown',e=>{if(e.key==='Enter'){e.preventDefault();finishName()}});nameEdit.append(done);d.append(nameRow,nameEdit);
  let avatar=currentAvatar();const message=el('p');message.className='muted';
  if(window.FamilyAvatar)d.append(FamilyAvatar.editor(avatar,v=>{avatar=v}));else{d.append(el('p','Avatar editor is unavailable. Reopen the app while online.'));d.append(btn('Close',()=>closeProfile(null)));if(!d.open)d.showModal();return;}
  d.append(message);
  if(!profile)d.append(btn('Save avatar and name on this device (no account)',()=>{name.blur();FamilyAvatar.saveGuest(avatar);try{localStorage.setItem(guestNameKey,name.value.trim())}catch{}paintProfile();closeProfile(null)}));
  const submit=btn('Save profile',async()=>{const n=name.value.trim();if(!n){message.textContent='Enter your name.';nameEdit.hidden=false;editName.hidden=true;name.focus({preventScroll:true});return}name.blur();submit.disabled=true;try{const isNew=!profile,token=profile?.token||random(32),v=await profileRpc('profile_save',token,{name:n,avatar});if(isNew){const guest=readQuestions(questionPrefix+'guest');if(guest.seen.length){const key=questionPrefix+token.slice(0,16),local=readQuestions(key),merged=mergeQuestions(local,guest);merged.importIds=[...new Set([...(local.importIds||[]),...guest.seen])];if(writeLocal(key,merged)){try{localStorage.removeItem(questionPrefix+'guest')}catch{}}}}profile={token,name:v.name,avatar:v.avatar};saveProfile();closeProfile(profile);paint()}catch(e){message.textContent=e.message}finally{submit.disabled=false}});submit.className='full';d.append(submit);
  if(profile){d.append(btn('View my games and scores',()=>showHistory()),btn('Copy private recovery code',async()=>{if(!confirm('Keep this code private: anyone with it can access your profile. Copy it now?'))return;try{await navigator.clipboard.writeText(profile.token);message.textContent='Recovery code copied. Keep it somewhere safe.'}catch{prompt('Your private recovery code',profile.token)}}));}
  if(!session){d.append(btn('Recover an existing profile',()=>recoverProfile()));if(profile)d.append(btn('Switch player / sign out',()=>{if(confirm('Switch player? Keep your recovery code to sign back in.')){profile=null;saveProfile();showProfile()}}))}
  d.append(btn('Close',()=>closeProfile(null)));if(!d.open)d.showModal();heading.focus({preventScroll:true});
 }
 function recoverProfile(){const d=profileDialog();d.replaceChildren(el('h2','Recover your profile'),el('p','Enter your private recovery code from your previous phone.'));const input=el('input');input.type='password';input.autocomplete='off';addLabel(d,'Recovery code',input);const msg=el('p');d.append(msg);const b=btn('Recover profile',async()=>{const token=input.value.trim().toLowerCase();if(!/^[a-f0-9]{64}$/.test(token)){msg.textContent='Enter the full recovery code.';return}b.disabled=true;try{const v=await profileRpc('profile_read',token);profile={token,name:v.name,avatar:v.avatar};saveProfile();closeProfile(profile)}catch(e){msg.textContent=e.message}finally{b.disabled=false}});d.append(b,btn('Back',showProfile));if(!d.open)d.showModal()}
 async function showHistory(){const d=profileDialog();d.replaceChildren(el('h2','My game history'),el('p','Loading your saved results…'));try{const v=await profileRpc('profile_read',profile.token);d.replaceChildren(el('h2',v.name+' · My game history'));const cards=el('div');cards.className='profile-stats';for(const [label,val] of [['Rounds played',v.stats.played],['Wins',v.stats.wins],['Total points',v.stats.points],['Best score',v.stats.best??'—']]){const card=el('div');card.append(el('strong',val),el('small',label));cards.append(card)}d.append(cards);const list=el('table'),head=el('tr');['Game','Date','Round','Points','Place'].forEach(n=>head.append(el('th',n)));list.append(head);for(const r of v.history){const tr=el('tr');[({speed:'Fastest Finger First',quiz:'Pub quiz',hunt:'QR hunt',gamble:'Quiz Gamble',survival:'Last Player Standing',bingo:'Quiz Bingo'}[r.kind]||r.kind),new Date(r.played_at).toLocaleDateString('en-GB'),r.round_no,r.points,r.place??'—'].forEach(n=>tr.append(el('td',n)));list.append(tr)}const wrap=el('div');wrap.className='score-scroll';wrap.append(list);d.append(v.history.length?wrap:el('p','No finished rounds yet. Play an online game to start your history.'));}catch(e){d.append(el('p',e.message))}d.append(btn('Back to profile',showProfile),btn('Close',()=>closeProfile(null)))}
 async function create(invite,names,side){
  if(!navigator.onLine){alert('Online multiplayer needs an internet connection. Solo and Local Multiplayer can play offline.');return false}
  const p=await ensureProfile();if(!p)return false;
  forget();session={code:random(6).toUpperCase(),token:p.token};save();
  const v=await safe('create_lobby',{invite,limit:names.length});return !!v
 }
 async function join(raw){if(!navigator.onLine){alert('Connect to the internet to join an online game.');return false}const code=codeFrom(raw);if(!code)return false;
  if(session?.code!==code){const p=await ensureProfile();if(!p)return false;forget();session={code,token:p.token};save()}
  await safe('read');return true
 }
 async function share(){try{if(navigator.share)await navigator.share({title:familyName(),text:'Join our game',url:link()});else{await navigator.clipboard.writeText(link());status='Invitation copied';paint()}}catch(e){if(e.name!=='AbortError')prompt('Copy this invitation',link())}}
 async function showLeaderboard(){const d=profileDialog();d.replaceChildren(el('h2','Family leaderboard'),el('p','Loading lifetime results…'));if(!d.open)d.showModal();try{const data=await rpc('leaderboard');d.replaceChildren(el('h2','Family leaderboard'),el('p','Lifetime scores for the profiles in this room.'));const table=el('table'),head=el('tr');['Name','Played','Wins','Points'].forEach(x=>head.append(el('th',x)));table.append(head);for(const row of data.leaderboard){const tr=el('tr'),who=el('td');who.append(avatarNode(row.avatar),el('span',row.name));tr.append(who,el('td',row.played),el('td',row.wins),el('td',row.points));table.append(tr)}const wrap=el('div');wrap.className='score-scroll';wrap.append(table);d.append(wrap)}catch(e){d.append(el('p',e.message))}d.append(btn('Close',()=>closeProfile(null)))}
 async function lockLobby(v){try{const invite=await adapter.build(v);safe('lobby_lock',{names:v.names,invite})}catch(e){status=e.message;paint()}}
 function paint(){
  if(!panel)return;panel.replaceChildren();if(suspended||!session){panel.hidden=true;document.querySelector('main').hidden=false;return}panel.hidden=false;document.querySelector('main').hidden=!!remote&&(remote.open||(!remote.side&&!(kind==='speed'&&remote.host)));
  const top=el('div');top.className='row';top.append(el('strong','Online game · '+session.code),btn('Share link',share),btn('Copy code',async()=>{try{await navigator.clipboard.writeText(session.code);status='Code copied';paint()}catch{prompt('Game code',session.code)}}));panel.append(top);
  if(!navigator.onLine)panel.append(el('p','Offline · reconnect to resume this online room.'));if(status)panel.append(el('p',status));if(!remote){panel.append(el('p','Connecting…'),btn('Retry',()=>safe('read')),btn('Leave online game',forget));return}
  const v=remote;
  const result=window.FamilyCelebrate?.liveResult(v);
  if(v.open){panel.append(el('h2','Waiting room'),el('p',v.names.length+' / '+v.limit+' players joined'+(v.host?' · You are the host':'')));
   for(let i=0;i<v.names.length;i++){const item=el('div');item.className='lobby-person';item.append(avatarNode(v.players[i+1]?.avatar,'wave'),el('strong',v.names[i]));if(v.side===i+1)item.append(el('small','You'));if(v.host)item.append(btn('Remove',()=>{if(confirm('Remove '+v.names[i]+' from this waiting room?'))safe('lobby_remove',{side:i+1})}));panel.append(item)}
   if(!v.side)panel.append(btn(v.host?'Join as player':'Join with my profile',()=>safe('lobby_join')));
   else panel.append(btn('Leave waiting room',async()=>{if(await safe('lobby_leave')&&!v.host){forget();adapter.leave?.()}}));
   if(v.host){panel.append(el('p','You can host without playing. Share this link so everyone enters their own name and avatar.'));panel.append(btn('Lock players & prepare game',()=>lockLobby(v),v.names.length<2))}
   else panel.append(el('p',v.side?'You’re in! Wait for the host to prepare the game.':'Join to add your name and avatar.'));
   panel.append(btn('Close room on this phone',()=>{forget();adapter.leave?.()}));return;
  }
  panel.append(el('p','Round '+v.round+' · '+(result?'Complete':v.started?'In progress / results':'Waiting for players')+(v.host?' · Host':'')));
  if(!v.side&&!v.limit){const picker=el('select');picker.append(new Option('Choose your team',''));v.names.forEach((n,i)=>{const o=new Option(n+(v.players[i+1]?' (taken)':''),i+1);o.disabled=!!v.players[i+1];picker.append(o)});picker.value=picked;picker.onchange=()=>{picked=picker.value};panel.append(picker,btn('Join team',()=>{if(picker.value)safe('join',{side:Number(picker.value)})}));}
  if(!v.side&&v.limit&&!v.host)panel.append(el('p','This game has already locked its players. Ask the host for the next new game.'));
  if(result&&kind!=='speed'){const win=window.FamilyCelebrate.card(result,'live:'+v.code+':'+v.generation+':'+v.round);if(win)panel.append(win)}
  const ready=Object.values(v.players).filter(p=>p.ready).length;
  const rounds=[...new Set([...Object.values(v.scores).map(x=>x.round),v.round])].sort((a,b)=>a-b);
  const tbl=el('table'),head=el('tr');['Player / team',...rounds.map(r=>'R'+r),'Total','Status'].forEach(x=>head.append(el('th',x)));tbl.append(head);
  const rows=v.names.map((n,i)=>{const side=i+1,scores=Object.values(v.scores).filter(x=>x.side===side);return {n,side,total:scores.reduce((a,x)=>a+x.points,0),time:scores.reduce((a,x)=>a+x.seconds,0)}}).sort((a,b)=>b.total-a.total||a.time-b.time);
  for(const {n,side,total} of rows){const row=el('tr'),who=el('td');if(result?.sides.includes(side))row.className='victory-row';if(v.players[side]?.avatar)who.append(avatarNode(v.players[side].avatar));who.append(el('span',n+(result?.sides.includes(side)?' 🏆':'')));row.append(who);rounds.forEach(r=>row.append(el('td',v.scores[r+':'+side]?.points??'—')));row.append(el('td',total),el('td',v.scores[v.round+':'+side]?.done?'Finished':v.players[side]?.ready?'Ready':v.players[side]?'Joined':'Not joined'));tbl.append(row)}
  const wrap=el('div');wrap.className='score-scroll';wrap.append(tbl);panel.append(wrap);
  if(!v.started&&v.side){const can=adapter?.canReady();panel.append(btn(v.players[v.side]?.ready?'Ready ✓':'I am ready',()=>safe('ready'),!can||v.players[v.side]?.ready))}
  if(v.host){if(!v.started)panel.append(btn('Start all players ('+ready+'/'+v.names.length+' ready)',()=>safe('start'),ready!==v.names.length));
   else {const complete=v.names.every((_,i)=>v.scores[v.round+':'+(i+1)]?.done);panel.append(btn('Next round · carry scores',()=>change('next'),!complete))}
   panel.append(btn('Reset competition scores · keep names',()=>{if(confirm('Reset this scoreboard? Completed rounds remain in personal histories.'))change('reset')}));
  }
  if(v.limit&&(v.host||v.side))panel.append(btn('Family leaderboard',showLeaderboard));
  panel.append(btn('Leave online game',()=>{if(confirm('Leave this online game on this phone?')){forget();adapter.leave?.()}}));
 }
 async function change(action){try{const v=remote,invite=await adapter.next(v,action==='reset');safe(action,{invite,round:v.round,generation:v.generation})}catch(e){status=e.message;paint()}}
 function update(){if(suspended||!remote||remote.open||!session||!remote.side||!remote.started)return;const data=adapter.score();if(!data)return;const p={...data,round:remote.round,generation:remote.generation},sig=JSON.stringify({...p,seconds:p.done?p.seconds:0});if(sig===lastSend)return;lastSend=sig;safe('score',p).then(v=>{if(!v&&lastSend===sig)lastSend=''})}
 function mount(a,menuOnly=false){applyFamilyName();adapter=a;suspended=menuOnly;const main=document.querySelector('main');profileBar=el('section');profileBar.className='profile-bar';main.before(profileBar);paintProfile();panel=el('section');panel.className='panel live-online';panel.id='liveOnline';if(kind==='speed')main.after(panel);else main.before(panel);panel.hidden=true;
  const incoming=new URL(location.href).searchParams.get('live');if(incoming){const u=new URL(location.href);u.searchParams.delete('live');history.replaceState(null,'',u);join(incoming)}else if(session&&!suspended)safe('read');
  function reconnect(){syncPending(true);paint();if(!suspended&&session&&!busy&&navigator.onLine)safe('read').then(update)}
  window.addEventListener('online',reconnect);window.addEventListener('offline',paint);
  document.addEventListener('visibilitychange',()=>{if(!document.hidden)reconnect()});
  setInterval(()=>{if(document.hidden||!navigator.onLine)return;syncPending();if(suspended||!session||busy)return;safe('read').then(update)},kind==='speed'?1000:3000);
  syncPending(true);setupOfflineStatus();paint();
 }
 function setupOfflineStatus(){
  const footer=document.querySelector('footer');if(!footer)return;
  const note=el('p');note.setAttribute('role','status');footer.append(note);let ready=false,known=false;
  function show(){note.textContent=(navigator.onLine?'Online':'Offline')+' · '+(ready?'Solo & local multiplayer ready offline':known?'Offline download not ready — open while connected':'Checking offline download…')+(navigator.onLine?'':' · Separate-phone games need internet')}
  function check(){
   const worker=navigator.serviceWorker?.controller;if(!worker){show();return}
   const channel=new MessageChannel();const timer=setTimeout(()=>{known=true;show();channel.port1.close()},1500);
   channel.port1.onmessage=e=>{clearTimeout(timer);known=true;ready=!!e.data?.ready;show();channel.port1.close()};worker.postMessage('offline-status',[channel.port2])
  }
  window.addEventListener('online',show);window.addEventListener('offline',show);show();
  if(!('serviceWorker' in navigator)){known=true;show();return}
  navigator.serviceWorker.addEventListener('controllerchange',check);
  navigator.serviceWorker.register('./sw.js').then(()=>navigator.serviceWorker.ready).then(check).catch(()=>{known=true;show()});
 }
 return {profileAvatar:()=>currentAvatar(),syncQuestions,questionIdentity:profileIdentity,questionHistory:async()=>profile?(await profileRpc('questions_seen',profile.token)):{seen:[],dates:{},cycles:{},recent:[]},questionMark:event=>profile?profileRpc('question_mark',profile.token,event):Promise.resolve(),groupQuestions:async cfg=>(await rpc('question_group',{category:cfg.category,difficulty:cfg.difficulty})),profileEnabled:true,profileName:()=>profile?.name||guestName(),familyName,renameCollection,resume(){suspended=false;paint();if(session)safe('read')},action:safe,archive,mount,create,join,codeFrom,share,update,forget,paint,active:()=>!!session&&!suspended,remote:()=>remote,ready:()=>safe('ready'),link:()=>session?link():''};
})();


