'use strict';
(()=>{
const endpoint='https://sadaljxewvsiryxqhkdf.supabase.co/functions/v1/photo-hunt',KEY='family-photo-hunt-v1',root=document.getElementById('photoApp');
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const hex=n=>Array.from(crypto.getRandomValues(new Uint8Array(n)),v=>v.toString(16).padStart(2,'0')).join('');
const codeOf=v=>String(v||'').trim().toUpperCase().replace(/[^0-9A-F]/g,'').slice(0,10);
const get=(key,otherwise)=>{try{return JSON.parse(localStorage.getItem(key))??otherwise}catch{return otherwise}};
let sessions=get(KEY,{}),session=null,state=null,screen='menu',message='',busy=false,epoch=0,signature='',clockOffset=0,polling=false;
let setup={title:'Mystery Photo Hunt',mode:'race',minutes:0,base:10,hintCost:2,wrongCost:1,bonus:2};
let draft={photo:null,hints:['','','']},proof={photo:null,clue:null},joinCode='',joinName='',notice='',noticeDirty=false,pendingImage=false;
const photoCache=new Map(),inflight=new Map();
const panel=(body)=>'<section class="photo-panel">'+body+'</section>';
const btn=(action,label,cls='',extra='')=>'<button type="button" data-action="'+action+'" class="'+cls+'" '+extra+'>'+esc(label)+'</button>';
const disabled=b=>b?'disabled':'';
const field=(id,label,val,type='text',extra='')=>'<label for="'+id+'">'+esc(label)+'</label><input id="'+id+'" type="'+type+'" value="'+esc(val)+'" '+extra+'>';
const opt=(rows,value)=>rows.map(([id,label])=>'<option value="'+id+'" '+(String(id)===String(value)?'selected':'')+'>'+esc(label)+'</option>').join('');
const photo=(id,alt,cls='')=>'<div class="photo-frame '+cls+'"><img data-photo="'+esc(id)+'" '+(photoCache.has(id)?'src="'+esc(photoCache.get(id))+'"':'')+' alt="'+esc(alt)+'"><span class="photo-loading">Loading photograph…</span></div>';
const preview=(data,alt)=>data?'<div class="photo-frame"><img src="'+esc(data)+'" alt="'+esc(alt)+'"></div>':'';
const alive=()=>state&&['active','paused','review'].includes(state.phase);
function saveSession(s){sessions[s.code]=s;const keys=Object.keys(sessions);for(const k of keys.slice(0,Math.max(0,keys.length-10)))if(k!==s.code)delete sessions[k];try{localStorage.setItem(KEY,JSON.stringify(sessions))}catch{message='This browser cannot save the game on this device. Keep this page open.'}}
function forget(code){delete sessions[code];try{localStorage.setItem(KEY,JSON.stringify(sessions))}catch{}}
function defaultName(){return get('family-profile-v1',{})?.name||(()=>{try{return localStorage.getItem('family-guest-name-v1')||''}catch{return ''}})()}
function showError(e){message=e?.message||String(e);render()}
function clearRoom(){epoch++;session=null;state=null;signature='';screen='menu';message='';draft={photo:null,hints:['','','']};proof={photo:null,clue:null};photoCache.clear();inflight.clear();noticeDirty=false;notice='';render()}
function normalizeJoin(v){try{const u=new URL(v);v=u.searchParams.get('room')||v}catch{}return codeOf(v)}
function shareUrl(){return new URL('photo-hunt.html?room='+session.code,location.href).href}
async function request(action,payload={},s=session,op=hex(16)){
 if(!s)throw Error('Open a game first');if(!navigator.onLine)throw Error('Connect to the internet to use the Photo Hunt.');
 const controller=new AbortController(),timeout=setTimeout(()=>controller.abort(),20000);
 try{const r=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},cache:'no-store',signal:controller.signal,body:JSON.stringify({action,code:s.code,token:s.token,op,payload})});
 let v;try{v=await r.json()}catch{throw Error('Photo Hunt is temporarily unavailable.')}
 if(!r.ok){const e=new Error(v.error||'Photo Hunt server is not ready.');e.status=r.status;throw e}return v;
 }catch(e){if(e.name==='AbortError')throw Error('The connection timed out. Check the game before trying again.');throw e}finally{clearTimeout(timeout)}
}
function setState(v,force=false){
 const oldClue=state?.clue?.id,oldStatus=state?.clue?.status;state=v;screen='room';clockOffset=(v.now||Date.now())-Date.now();
 if(oldClue!==v.clue?.id||oldStatus!==v.clue?.status){if(v.clue?.id!==proof.clue||v.clue?.status!=='searching')proof={photo:null,clue:null};if(oldClue&&oldClue!==v.clue?.id)window.scrollTo(0,0)}
 if(!noticeDirty)notice=v.notice||'';
 const sig=JSON.stringify({...v,now:0});
 if(force||sig!==signature){signature=sig;render()}else updateClock();
}
async function action(name,payload={},onSuccess){
 if(busy)return;busy=true;epoch++;message='';toggleBusy();
 try{const v=await request(name,payload);if(v.deleted){forget(session.code);clearRoom();return}if(onSuccess)onSuccess(v);setState(v,true)}
 catch(e){showError(e)}finally{busy=false;toggleBusy()}
}
async function connect(s,name='read',payload={}){
 if(busy)return;busy=true;epoch++;session=s;message='';render();toggleBusy();
 try{const v=await request(name,payload,s);delete s.pending;delete s.setup;delete s.name;saveSession(s);setState(v,true)}
 catch(e){if(s.pending&&e.status&&e.status<500&&e.status!==429){forget(s.code)}session=null;state=null;screen=name==='create'?'create':name==='join'?'join':'menu';showError(e)}
 finally{busy=false;toggleBusy()}
}
function resumeSession(s){if(s.pending==='create')return connect(s,'create',s.setup);if(s.pending==='join')return connect(s,'join',{name:s.name});return connect(s)}
function captureSettings(){
 for(const k of Object.keys(setup)){const el=document.getElementById('set-'+k);if(el)setup[k]=typeof setup[k]==='number'?Number(el.value):el.value}
}
function menu(){
 return '<section class="photo-hero"><span class="hero-camera">📷</span><h1>Mystery Photo Hunt</h1><p>Recognise a close-up, find the object and photograph it. The Quizmaster checks your discovery.</p></section>'+panel('<h2>How are you playing?</h2><div class="photo-buttons">'+btn('new','Create as Quizmaster')+btn('joinForm','Join as player or team','secondary')+'</div><p class="photo-muted">Each team needs a phone with internet access. No printed QR cards or automatic AI recognition required.</p>')+
 (Object.values(sessions).length?panel('<h2>Resume a recent game</h2>'+Object.values(sessions).reverse().map(s=>'<div class="photo-resume"><div><strong>'+esc(s.role==='host'?'Quizmaster':'Player')+'</strong><div class="photo-muted">'+esc(s.code)+'</div></div>'+btn('resume','Resume','secondary','data-code="'+esc(s.code)+'"')+(s.role==='host'?btn('recentDelete','Delete room','danger','data-code="'+esc(s.code)+'"'):'')+btn('forget','Remove','ghost','data-code="'+esc(s.code)+'"')+'</div>').join('')):'')+
 panel('<h2>How points work</h2><p>Default: +10 for a correct discovery, −2 for each hint and −1 for each rejected photo. Skipping earns no discovery points; deductions already spent still count.</p><p>In round-by-round play the first successful finder receives +2 extra points based on submission time.</p>');
}
function createForm(){
 return panel('<h2>Quizmaster setup</h2>'+field('set-title','Game name',setup.title,'text','maxlength="60"')+'<label for="set-mode">Game style</label><select id="set-mode">'+opt([['race','Treasure Race · different photo order'],['round','Round by Round · everyone finds the same object']],setup.mode)+'</select><div class="photo-fields"><div>'+field('set-minutes','Time limit in minutes (0 = none)',setup.minutes,'number','min="0" max="90"')+'</div><div>'+field('set-base','Correct discovery points',setup.base,'number','min="1" max="30"')+'</div><div>'+field('set-hintCost','Each hint costs',setup.hintCost,'number','min="1" max="10"')+'</div><div>'+field('set-wrongCost','Rejected photo costs',setup.wrongCost,'number','min="0" max="5"')+'</div><div>'+field('set-bonus','First finder bonus (round mode)',setup.bonus,'number','min="0" max="10"')+'</div></div><p class="photo-muted">Add 2–12 mystery photographs and up to three clues for each. Invite 2–8 players or teams. The Quizmaster checks their photos.</p><div class="photo-buttons">'+btn('create','Create photo hunt')+btn('menu','Back','ghost')+'</div>');
}
function joinForm(){return panel('<h2>Join a Photo Hunt</h2>'+field('joinCode','Game code or invitation link',joinCode,'text','autocomplete="off" autocapitalize="characters"')+field('joinName','Your player or team name',joinName,'text','maxlength="35" autocomplete="off"')+'<p class="photo-muted">Ask your Quizmaster for the invitation. Your camera is only used when you choose to take a photograph.</p><div class="photo-buttons">'+btn('join','Join game')+btn('menu','Back','ghost')+'</div>')}
function scoreTable(){const rows=state.scoreboard||[],best=rows[0]?.points;return '<table class="photo-score"><thead><tr><th>Player / team</th><th>Found</th><th>Score</th></tr></thead><tbody>'+rows.map(r=>'<tr '+(state.phase==='finished'&&r.points===best&&r.found===rows[0].found?'class="winner"':'')+'><td>'+esc(r.name)+'</td><td>'+r.found+'/'+r.total+'</td><td><strong>'+r.points+'</strong></td></tr>').join('')+'</tbody></table>'}
function metrics(){
 const me=state.me;return '<div class="photo-metrics"><div><small>'+(me?'My score':'Players')+'</small><strong>'+(me?me.points:state.scoreboard.length)+'</strong></div><div><small>'+(state.mode==='round'?'Round':'Photographs')+'</small><strong>'+(state.mode==='round'?(state.round+1)+'/'+state.total:(me?me.done+'/'+me.total:state.total))+'</strong></div><div><small>Time</small><strong id="photoClock">—</strong></div></div>';
}
function shareBlock(){return '<div class="photo-code"><span class="photo-muted">Private game code</span><strong>'+esc(session.code)+'</strong></div><div class="photo-actions">'+btn('share','Share invitation')+btn('copy','Copy link','secondary')+'</div>'}
function hostLobby(){
 return panel('<h2>Invite players</h2>'+shareBlock()+'<ul class="photo-teamlist">'+state.players.map(p=>'<li><strong>'+esc(p.name)+'</strong>'+btn('kick','Remove','ghost','data-player="'+esc(p.id)+'"')+'</li>').join('')+'</ul><p class="photo-muted">'+state.players.length+'/8 players or teams joined · at least two required.</p>')+
 panel('<h2>Add mystery photo '+(state.total+1)+'</h2><p class="photo-muted">Photograph a small part of an object, not the whole room. Add up to three hints, easiest last.</p><label class="photo-upload">📷 Take close-up or select photo<input type="file" id="clueFile" accept="image/*" capture="environment" '+disabled(state.total>=12)+'></label>'+preview(draft.photo,'Mystery photo preview')+draft.hints.map((h,i)=>field('hint'+i,'Hint '+(i+1)+' (optional)',h,'text','maxlength="180"')).join('')+btn('add','Save mystery photograph','full',disabled(!draft.photo||state.total>=12||pendingImage)))+
 panel('<h2>Photographs · '+state.total+'/12</h2><div class="photo-list">'+state.clues.map((c,i)=>'<div class="photo-thumb-row">'+photo(c.image,'Mystery clue '+(i+1))+'<div><strong>Photo '+(i+1)+'</strong><p>'+c.hints.length+' hint'+(c.hints.length===1?'':'s')+'</p>'+btn('remove','Remove','danger','data-clue="'+esc(c.id)+'"')+'</div></div>').join('')+'</div><div class="photo-buttons">'+btn('start','Start everyone','',disabled(state.total<2||state.players.length<2))+btn('delete','Delete this game and photos','danger')+'</div>');
}
function hostGame(){
 const pending=state.pending||[],clues=state.clues;
 return metrics()+panel('<h2>Review submissions'+(pending.length?' · '+pending.length:'')+'</h2>'+(pending.length?pending.map(q=>{const c=clues.find(c=>c.id===q.clueId);return '<div class="photo-review"><h3>'+esc(q.name)+'</h3><div class="photo-pair"><div>'+photo(c.image,'Original photo')+'<small>Original</small></div><div>'+photo(q.image,'Player submission')+'<small>Submitted</small></div></div><div class="photo-actions">'+btn('judge','✓ Accept','', 'data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="true"')+btn('judge','✕ Reject','danger','data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="false"')+'</div></div>'}).join(''):'<p class="photo-muted">New photos appear here automatically. Compare each submission to the original before awarding points.</p>'))+
 panel('<h2>Live scoreboard</h2>'+scoreTable())+
 panel('<h2>Quizmaster controls</h2>'+field('notice','Extra hint to everyone (free)',notice,'text','maxlength="200"')+'<div class="photo-actions">'+btn('notice','Send hint','secondary')+btn('clearNotice','Clear hint','ghost')+'</div><div class="photo-buttons">'+(state.phase==='active'?btn('pause','Pause game','secondary'):state.phase==='paused'?btn('resumePlay','Resume game'):'<div class="photo-status">Time is up. Review remaining submissions, then finish.</div>')+(state.mode==='round'&&state.phase==='active'?btn('advance',state.round+1===state.total?'Finish final round':'Next photograph','',disabled(pending.length>0)):'')+btn('finish','Finish game & show winner','',disabled(pending.length>0))+btn('share','Share invitation','ghost')+'</div>');
}
function playerGame(){
 if(state.phase==='lobby')return panel('<h2>You’re in!</h2><p>Wait for the Quizmaster to start the game. You will receive your mystery photograph automatically.</p><div class="photo-status">'+esc(state.me.name)+' · '+state.scoreboard.length+' joined</div>')+panel('<h2>Players</h2>'+scoreTable());
 const c=state.clue;let content='';
 if(state.phase==='paused')content=panel('<h2>Game paused</h2><p>The Quizmaster will resume when everyone is ready.</p>');
 else if(state.phase==='review')content=panel('<h2>Time is up!</h2><p>The Quizmaster is reviewing remaining photographs. Your final score will appear shortly.</p>');
 else if(!c)content=panel('<h2>All photographs completed!</h2><p>Wait for the Quizmaster to announce the winner.</p>');
 else if(c.status==='found'||c.status==='skipped')content=panel('<h2>'+(c.status==='found'?'✓ Discovery approved!':'Photograph skipped')+'</h2><p>Wait for the Quizmaster to start the next round.</p>');
 else content=panel((state.mode==='race'&&state.lastDecision?.accepted&&state.lastDecision.clue!==c.id?'<div class="photo-status">✓ Previous discovery approved!</div>':'')+'<h2>Find this object</h2>'+photo(c.image,'Mystery close-up to find','mystery')+metrics()+(state.notice?'<div class="photo-notice"><strong>Quizmaster hint:</strong> '+esc(state.notice)+'</div>':'')+
 (c.status==='pending'?'<div class="photo-status">Photograph submitted. Waiting for Quizmaster approval…</div>':
 (c.wrong?'<div class="photo-error">'+c.wrong+' rejected attempt'+(c.wrong>1?'s':'')+'. Try another angle or object.</div>':'')+
 (c.hints.length?'<ul class="photo-hints">'+c.hints.map((h,i)=>'<li><strong>Hint '+(i+1)+':</strong> '+esc(h)+'</li>').join('')+'</ul>':'')+
 (c.hints.length<c.hintCount?btn('hint','Reveal next hint (−'+state.hintCost+' points)','secondary full','data-clue="'+esc(c.id)+'" data-revealed="'+c.hints.length+'"'):'')+
 (c.attempts<3?'<label class="photo-upload">📷 Found it? Take a photograph<input id="proofFile" type="file" accept="image/*" capture="environment"></label>'+preview(proof.photo,'Your photograph')+btn('submit','Send to Quizmaster','full','data-clue="'+esc(c.id)+'" '+disabled(!proof.photo||pendingImage)):'<p class="photo-error">All three photo attempts used. Skip to continue.</p>')+
 '<div class="photo-buttons">'+btn('skip','Skip photograph','ghost','data-clue="'+esc(c.id)+'"')+'</div>'));
 return content+panel('<h2>Live scoreboard</h2>'+scoreTable()+(state.phase==='active'&&!c?metrics():''));
}
function finished(){
 const rows=state.scoreboard,best=rows[0],winners=rows.filter(p=>p.points===best?.points&&p.found===best?.found);const mine=winners.some(x=>x.id===state.me?.id);
 const headline=mine?'You won!':winners.length>1?'Joint winners':'Winner';
 if(best&&window.FamilyCelebrate&&(mine||state.role==='host'))window.FamilyCelebrate.once('photo:'+session.code);
 return '<section class="photo-victory"><span>🏆</span><h1>'+headline+'</h1><p>'+esc(winners.map(p=>p.name).join(' & '))+' · '+(best?.points??0)+' points</p></section>'+panel('<h2>Final scoreboard</h2>'+scoreTable())+
 panel('<p class="photo-muted">Photographs are private to this room. The Quizmaster can delete them now; rooms stop accepting access after 24 hours.</p><div class="photo-buttons">'+(state.role==='host'?btn('delete','Delete game & all photos','danger'):'')+btn('menu','Back to Photo Hunt','secondary')+'</div>');
}
function render(){
 const conn=!navigator.onLine?'<div class="photo-offline">Offline — reconnect to continue.</div>':'';
 const status=message?'<div class="'+(message==='Invitation copied.'?'photo-status':'photo-error')+'" role="status">'+esc(message)+'</div>':'';
 let content='';
 if(state){content='<div class="photo-muted" style="margin:0 0 8px">'+esc(state.title)+' · '+(state.role==='host'?'Quizmaster':esc(state.me.name))+'</div>'+ (state.phase==='finished'?finished():state.role==='host'?state.phase==='lobby'?hostLobby():hostGame():playerGame());
 if(state.phase!=='finished')content+=panel('<div class="photo-actions">'+btn('menu','Back to Photo Hunt','ghost')+(state.role==='host'?btn('delete','Delete room and photos','danger'):'')+'</div><p class="photo-muted">You can resume this game on this device.</p>')}
 else content=screen==='create'?createForm():screen==='join'?joinForm():menu();
 root.innerHTML=conn+status+content;
 hydratePhotos();updateClock();toggleBusy();
}
function toggleBusy(){root.querySelectorAll('button[data-action]').forEach(b=>{if(busy){if(!b.disabled){b.dataset.busyDisabled='1';b.disabled=true}}else if(b.dataset.busyDisabled){b.disabled=false;delete b.dataset.busyDisabled}})}
function updateClock(){const el=document.getElementById('photoClock');if(!el||!state)return;const ms=state.phase==='paused'?state.remaining:state.deadline===null?null:Math.max(0,state.deadline-(Date.now()+clockOffset));if(ms===null){el.textContent=state.phase==='review'?'Time up':'No limit';return}const sec=Math.ceil(ms/1000);el.textContent=String(Math.floor(sec/60))+':'+String(sec%60).padStart(2,'0')}
function hydratePhotos(){
 if(!session)return;const s=session;
 for(const im of root.querySelectorAll('img[data-photo]')){
  const id=im.dataset.photo;if(photoCache.has(id)){im.src=photoCache.get(id);continue}
  let promise=inflight.get(id);
  if(!promise){promise=request('image',{id},s).then(v=>{if(session?.code===s.code&&typeof v.data==='string'&&v.data.startsWith('data:image/jpeg;base64,')){photoCache.set(id,v.data);return v.data}return null}).finally(()=>inflight.delete(id));inflight.set(id,promise)}
  promise.then(data=>{if(data&&im.isConnected)im.src=data}).catch(()=>{if(im.isConnected)im.nextElementSibling.textContent='Photo unavailable. Reopen the game to retry.'})
 }
}
async function compress(file){
 if(!file||!file.type.startsWith('image/'))throw Error('Choose a photograph.');
 if(file.size>30*1024*1024)throw Error('Please choose a photo under 30 MB.');
 let image,url;try{if(window.createImageBitmap)try{image=await createImageBitmap(file)}catch{}
 if(!image){url=URL.createObjectURL(file);image=await new Promise((resolve,reject)=>{const i=new Image();i.onload=()=>resolve(i);i.onerror=()=>reject(Error('This photo format is not supported. Try JPEG.'));i.src=url})}
 const c=document.createElement('canvas'),ctx=c.getContext('2d');if(!ctx)throw Error('Photo processing unavailable');
 for(const max of [700,560,450,360]){
  const scale=Math.min(1,max/Math.max(image.width,image.height));c.width=Math.max(1,Math.round(image.width*scale));c.height=Math.max(1,Math.round(image.height*scale));ctx.fillStyle='#fff';ctx.fillRect(0,0,c.width,c.height);ctx.drawImage(image,0,0,c.width,c.height);
  for(const q of [.82,.66,.5,.36]){const out=c.toDataURL('image/jpeg',q);if(out.length<=95000&&out.startsWith('data:image/jpeg;base64,'))return out}
 }throw Error('Photo could not be compressed. Try a closer photograph.');
 }finally{if(url)URL.revokeObjectURL(url);image?.close?.()}
}
root.addEventListener('input',e=>{const id=e.target.id;if(id.startsWith('set-'))captureSettings();if(/^hint[0-2]$/.test(id))draft.hints[Number(id.slice(4))]=e.target.value;if(id==='joinCode')joinCode=e.target.value;if(id==='joinName')joinName=e.target.value;if(id==='notice'){notice=e.target.value;noticeDirty=true}});
root.addEventListener('change',async e=>{if(!['clueFile','proofFile'].includes(e.target.id)||!e.target.files?.[0])return;const clue=state?.clue?.id,s=session?.code,host=e.target.id==='clueFile';pendingImage=true;message='';try{const data=await compress(e.target.files[0]);if(s===session?.code){if(host)draft.photo=data;else if(clue===state?.clue?.id&&state?.clue?.status==='searching')proof={photo:data,clue}}}catch(error){message=error.message}finally{pendingImage=false;render()}});
root.addEventListener('click',async e=>{
 const b=e.target.closest('button[data-action]');if(!b||b.disabled||busy)return;const a=b.dataset.action,p=b.dataset;message='';
 switch(a){
 case 'new':screen='create';render();break;
 case 'joinForm':screen='join';joinName=defaultName();render();break;
 case 'menu':clearRoom();break;
 case 'forget':forget(p.code);render();break;
 case 'recentDelete':if(confirm('Permanently delete this room and its photos?')){const s=sessions[p.code];if(s){busy=true;toggleBusy();try{await request('delete',{},s);forget(p.code);render()}catch(e){if(e.status===404){forget(p.code);render()}else showError(e)}finally{busy=false;toggleBusy()}}}break;
 case 'resume':if(sessions[p.code])await resumeSession(sessions[p.code]);break;
 case 'create':captureSettings();if(Object.entries({minutes:[0,90],base:[1,30],hintCost:[1,10],wrongCost:[0,5],bonus:[0,10]}).some(([k,[min,max]])=>!Number.isInteger(setup[k])||setup[k]<min||setup[k]>max)){showError(Error('Check the points and timer settings.'));return}
  {const s={code:hex(5).toUpperCase(),token:hex(32),role:'host',pending:'create',setup:{...setup}};saveSession(s);await connect(s,'create',setup);break}
 case 'join':{const code=normalizeJoin(joinCode),name=joinName.trim();if(code.length!==10||!name){showError(Error('Enter a valid 10-character game code and name.'));return}if(sessions[code]&&!sessions[code].pending)await connect(sessions[code]);else {const s=sessions[code]||{code,token:hex(32),role:'player',pending:'join'};s.name=name;saveSession(s);await connect(s,'join',{name})}break}
 case 'share':case 'copy':try{if(a==='share'&&navigator.share){await navigator.share({title:state.title,text:'Join our Mystery Photo Hunt',url:shareUrl()})}else if(navigator.clipboard){await navigator.clipboard.writeText(shareUrl());message='Invitation copied.';render()}else prompt('Copy invitation',shareUrl())}catch(error){if(error.name!=='AbortError')prompt('Copy invitation',shareUrl())}break;
 case 'add':if(draft.photo)await action('add',{photo:draft.photo,hints:draft.hints},()=>{draft={photo:null,hints:['','','']}});break;
 case 'remove':if(confirm('Remove this mystery photograph?'))await action('remove',{clue:p.clue});break;
 case 'kick':if(confirm('Remove this player from the waiting room?'))await action('kick',{player:p.player});break;
 case 'start':await action('start');window.scrollTo(0,0);break;
 case 'hint':if(confirm('Reveal a hint for −'+state.hintCost+' points?'))await action('hint',{clue:p.clue,revealed:Number(p.revealed)});break;
 case 'submit':if(proof.photo&&proof.clue===p.clue)await action('submit',{clue:p.clue,photo:proof.photo},()=>{proof={photo:null,clue:null}});break;
 case 'skip':if(confirm('Skip this photograph? Any hint or rejection deductions will remain.'))await action('skip',{clue:p.clue});break;
 case 'judge':if(p.accept==='false'&&!confirm('Reject this photograph and deduct '+state.wrongCost+' point(s)?'))return;await action('judge',{player:p.player,clue:p.clue,submission:p.submission,accept:p.accept==='true'});break;
 case 'pause':await action('pause');break;
 case 'resumePlay':await action('resume');break;
 case 'notice':await action('notice',{text:notice},()=>noticeDirty=false);break;
 case 'clearNotice':await action('notice',{text:''},()=>noticeDirty=false);break;
 case 'advance':if(state.roundReady||confirm('Move on and skip this photograph for players still searching?'))await action('advance',{force:!state.roundReady});break;
 case 'finish':if(confirm('Finish the game and announce the results?'))await action('finish');break;
 case 'delete':if(confirm('Permanently delete this room and all its photographs? Players will no longer be able to access it.'))await action('delete');break;
 }
});
async function poll(){
 if(busy||polling||pendingImage||document.hidden||!session||!state||!navigator.onLine)return;
 if(document.activeElement?.matches('input[type=file]')||(state.role==='host'&&document.activeElement?.matches('input,textarea,select')))return;
 const s=session,ver=epoch;polling=true;
 try{const v=await request('read',{},s);if(epoch===ver&&session?.code===s.code&&!busy){setState(v);if(message==='Connection interrupted — retrying…'){message='';render()}}}
 catch(e){if(epoch===ver&&session?.code===s.code&&!busy){if(e.status===404||e.status===403){clearRoom();message=e.message;render()}else if(message!=='Connection interrupted — retrying…'){message='Connection interrupted — retrying…';render()}}}
 finally{polling=false}
}
window.addEventListener('online',()=>{render();poll()});window.addEventListener('offline',render);document.addEventListener('visibilitychange',poll);
setInterval(poll,3000);setInterval(updateClock,300);
try{const name=localStorage.getItem('family-collection-name-v1');if(name)document.getElementById('familyLabel').textContent=name.toUpperCase()}catch{}
const incoming=normalizeJoin(new URL(location.href).searchParams.get('room')||'');
if(incoming.length===10){if(sessions[incoming])resumeSession(sessions[incoming]);else{screen='join';joinCode=incoming;joinName=defaultName();render()}}else render();
if('serviceWorker' in navigator)navigator.serviceWorker.register('sw.js').catch(()=>{});
})();
