'use strict';
(()=>{
const endpoint='https://sadaljxewvsiryxqhkdf.supabase.co/functions/v1/photo-hunt',KEY='family-photo-hunt-v1',root=document.getElementById('photoApp');
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const hex=n=>Array.from(crypto.getRandomValues(new Uint8Array(n)),v=>v.toString(16).padStart(2,'0')).join('');
const joinAlphabet='23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
const displayCode=code=>{if(!/^FE[0-3][0-9A-F]{7}$/.test(code))return code;let n=parseInt(code.slice(2),16),out='';for(let i=0;i<6;i++){out=joinAlphabet[n%32]+out;n=Math.floor(n/32)}return out};
const newCode=()=>{const n=crypto.getRandomValues(new Uint32Array(1))[0]&0x3fffffff;return 'FE'+n.toString(16).toUpperCase().padStart(8,'0')};
const codeOf=v=>{v=String(v||'').trim().toUpperCase().replace(/[ -]/g,'');if(/^[0-9A-F]{10}$/.test(v))return v;if(v.length!==6||[...v].some(c=>!joinAlphabet.includes(c)))return '';let n=0;for(const c of v)n=n*32+joinAlphabet.indexOf(c);return 'FE'+n.toString(16).toUpperCase().padStart(8,'0')};
const get=(key,otherwise)=>{try{return JSON.parse(localStorage.getItem(key))??otherwise}catch{return otherwise}};
let sessions=get(KEY,{}),session=null,state=null,screen='menu',message='',busy=false,epoch=0,signature='',clockOffset=0,polling=false;
let setup={rules:2,readyRequired:1,ageGroup:'standard',penalties:1,quizMode:'challenge',difficulty:'mixed',finishBonus:1,perPlayer:2,collection:'',title:'Mystery Photo Hunt',mode:'race',minutes:0,base:10,hintCost:1,quizVersion:1,wrongCost:1,bonus:2,playerLimit:10,approval:'hybrid'};
let draft={photo:null,hints:['',''],room:''},proof={photo:null,clue:null},joinCode='',joinName='',notice='',noticeDirty=false,pendingImage=false;
const photoCache=new Map(),inflight=new Map();
let bank=[],bankReady=false,bankError='',bankSelected=new Set(),bankMapping=new Map(),bankSync=false,bankEditing=null;
let swapBankOpen=false;
let bankReturn='menu',folderFilter='',folderTarget='',folderChecked=new Set();
const folders=()=>Object.assign(Object.create(null),get('family-photo-collections-v1',{}));
function saveFolders(f){localStorage.setItem('family-photo-collections-v1',JSON.stringify(f))}
function folderPhotos(){const f=folders();return folderFilter&&Object.hasOwn(f,folderFilter)?bank.filter(r=>f[folderFilter].includes(r.id)):bank}
function folderSelect(){return '<label for="folderFilter">Photo folder</label><select id="folderFilter">'+opt([['','All photographs'],...Object.keys(folders()).map(k=>[k,k])],folderFilter)+'</select>'}
function folderTools(){return folderSelect()+'<div class="photo-actions">'+btn('folderNew','New folder','secondary')+(folderFilter?btn('folderRename','Rename','secondary')+btn('folderDelete','Delete folder','ghost'):'')+'</div><p class="photo-muted">Tick photos below, then copy or move them into a folder. Deleting a folder keeps its photos.</p><label for="folderTarget">Destination folder</label><select id="folderTarget">'+opt([['','Choose folder'],...Object.keys(folders()).map(k=>[k,k])],folderTarget)+'</select><div class="photo-actions">'+btn('folderCopy','Copy selected','secondary',disabled(!folderChecked.size||!folderTarget))+btn('folderMove','Move selected','secondary',disabled(!folderChecked.size||!folderTarget||!folderFilter||folderFilter===folderTarget))+'</div>'}
function bankCapacity(){return Math.max(0,Math.min(12-(state?.total||0),state?.mode==='swap'?state.perPlayer-state.clues.length:12))}
let scanner=null,scanRequest=0,scanError='',autoRunning=false,autoChecked=new Set(),avatarSynced=new Set();
const avatarCode=()=>{const p=get('family-profile-v1',{});return window.FamilyAvatar?.valid(p?.avatar)?p.avatar:window.FamilyAvatar?.guest()||'AV3:000000000000'};
const avatarMarkup=(v,pose='idle')=>'<span class="photo-avatar" data-avatar="'+esc(v||'')+'" data-pose="'+pose+'" aria-hidden="true"></span>';
const avatarCache=new Map();
function hydrateAvatars(){for(const el of root.querySelectorAll('[data-avatar]'))if(window.FamilyAvatar){const code=FamilyAvatar.valid(el.dataset.avatar)?el.dataset.avatar:FamilyAvatar.defaultCode;if(!avatarCache.has(code))avatarCache.set(code,FamilyAvatar.node(code,'idle'));el.replaceChildren(avatarCache.get(code).cloneNode(true))}}
async function refreshBank(update=true){try{bank=await FamilyPhotoBank.list();bankReady=true;bankError=''}catch(e){bankError=e.message}if(update)render();if(bankReady&&state?.role==='host')syncBank()}
function bankUsed(c){return c.bankId||bankMapping.get(c.image)}
async function saveBank(photo,hints,room=null){const r=await FamilyPhotoBank.save(photo,hints,room);await refreshBank(false);FamilyPhotoBank.persist();return r}
async function importRoom(roomSession=session,room=state){
 if(!roomSession||room?.role!=='host')return;
 for(const c of room.clues||[]){if(bank.some(b=>b.id===bankUsed(c)))continue;const image=await loadPhoto(c.image,roomSession);if(!image)throw Error('A saved room photograph could not be recovered.');const r=await saveBank(image,c.hints,c.room);bankMapping.set(c.image,r.id)}
}
async function syncBank(){if(bankSync||!bankReady||state?.role!=='host'||!session)return;const room=session,clues=state.clues||[];if(clues.every(c=>bankMapping.has(c.image)&&bank.some(b=>b.id===bankMapping.get(c.image))||c.bankId&&bank.some(b=>b.id===c.bankId)))return;bankSync=true;try{await importRoom(room,state);if(session?.code===room.code&&!scanner&&!document.activeElement?.matches('input,textarea,select'))render()}catch(e){bankError='Could not copy every room photo: '+e.message;if(session?.code===room.code&&!scanner)render()}finally{bankSync=false}}
function clueCapture(label='📷 Take photograph',blocked=false){return btn('takeClue',label,'full photo-capture',disabled(blocked||pendingImage))+'<input class="photo-camera-input" type="file" id="clueFile" accept="image/*" capture="environment" tabindex="-1" aria-hidden="true">'}
function bankForm(){return panel('<h2>Your photo memory bank · '+bank.length+'/100</h2>'+btn('recoverBank','Recover photos from recent rooms','secondary full')+'<p class="photo-muted">Saved on this device, independent of rooms. Photos and hints remain after a game ends or is deleted. Clearing browser data removes the bank.</p>'+(bankError?'<p class="photo-error">'+esc(bankError)+'</p>':'')+clueCapture(draft.photo?'📷 Retake photograph':'📷 Take photograph')+preview(draft.photo,'Saved photo preview')+hintFields()+btn('saveBank',bankEditing?'Save changes':folderFilter?'Save to '+folderFilter:'Save to memory bank','full',disabled(!draft.photo||pendingImage))+btn('cancelBankEdit','Clear draft','ghost full')+folderTools()+'<div class="photo-list">'+folderPhotos().map((r,i)=>'<div class="photo-thumb-row">'+preview(r.photo,'Saved photo '+(i+1))+'<div><label><input type="checkbox" data-folder-photo="'+r.id+'" '+(folderChecked.has(r.id)?'checked':'')+'> Select photo '+(i+1)+'</label><p>'+esc((r.room?r.hints.join(' · '):'Choose room & riddle before playing · '+r.hints.join(' · '))||'No hints')+'</p>'+btn('editBank','Edit hints','secondary','data-id="'+r.id+'"')+btn('deleteBank','Delete from bank','danger','data-id="'+r.id+'"')+'</div></div>').join('')+'</div>'+btn(bankReturn==='create'?'backSetup':'menu',bankReturn==='create'?'Back to game setup':'Back','ghost full'))}
function bankPicker(){const used=new Set(state.clues.map(bankUsed).filter(Boolean)),available=folderPhotos().filter(r=>!used.has(r.id));return panel('<h2>Choose from memory bank</h2><p class="photo-muted">Saved photos: '+bank.length+' · '+bankSelected.size+' selected · '+bankCapacity()+' spaces remaining. Select only the photographs you want to play. Hints are included.</p>'+folderSelect()+btn('selectFolder','Select up to the photo limit','secondary full',disabled(!available.length))+(bankError?'<p class="photo-error">'+esc(bankError)+'</p>':'')+'<div class="photo-bank-list">'+available.map((r,i)=>'<label class="photo-bank-row"><input type="checkbox" data-bank="'+r.id+'" '+(bankSelected.has(r.id)?'checked':'')+'>'+preview(r.photo,'Saved photo')+'<span><strong>Saved photo '+(i+1)+'</strong><small>'+esc((r.room?r.hints.join(' · '):'Choose room & riddle before playing · '+r.hints.join(' · '))||'No hints')+'</small></span></label>').join('')+'</div>'+(available.length?btn('addSelected','Add selected photographs','full',disabled(!bankSelected.size||!bankCapacity())):'<p class="photo-muted">No other saved photographs. Add a new one below.</p>')+(bankSync?'<p class="photo-muted">Backing up photographs from this game…</p>':''))}
async function addSelected(){if(busy||!state||(state.role!=='host'&&state.mode!=='swap'))return;const chosen=bank.filter(r=>bankSelected.has(r.id)&&!state.clues.some(c=>bankUsed(c)===r.id));if(!chosen.length)return;if(chosen.some(r=>!r.room||!r.hints?.[0])){showError(Error('Edit these older saved photos to choose their room first.'));return}if(chosen.length>bankCapacity()){showError(Error('Select no more than '+bankCapacity()+' photographs.'));return}busy=true;epoch++;toggleBusy();try{for(const r of chosen){const v=await request('add',{photo:r.photo,hints:r.hints,room:r.room,bankId:r.id});bankSelected.delete(r.id);setState(v,true)}}catch(e){showError(e)}finally{busy=false;toggleBusy()}}
async function autoReview(){if(autoRunning||busy||scanner||!state||(!state.rules&&state.role!=='host')||!['auto','hybrid'].includes(state.approval)||!['active','paused','review'].includes(state.phase)||document.hidden||!window.FamilyPhotoMatch)return;const q=(state.pending||[]).find(q=>!autoChecked.has(q.id));if(!q)return;autoRunning=true;const room=session,clue=state.clues.find(c=>c.id===q.clueId);try{const [original,submitted]=await Promise.all([loadPhoto(q.original||clue.image,room),loadPhoto(q.image,room)]);const score=await FamilyPhotoMatch.match(original,submitted);if(session?.code!==room.code||!state.pending.some(x=>x.id===q.id))return;if(score.approved&&!busy){await action('judge',{player:q.playerId,clue:q.clueId,submission:q.id,accept:true});}autoChecked.add(q.id);if(session?.code===room.code&&!busy&&!document.activeElement?.matches('input,textarea,select'))render()}catch(e){/* Retry on next poll; uncertain matches are never penalised. */}finally{autoRunning=false}}

const panel=(body)=>'<section class="photo-panel">'+body+'</section>';
const btn=(action,label,cls='',extra='')=>'<button type="button" data-action="'+action+'" class="'+cls+'" '+extra+'>'+esc(label)+'</button>';
const disabled=b=>b?'disabled':'';
const field=(id,label,val,type='text',extra='')=>'<label for="'+id+'">'+esc(label)+'</label><input id="'+id+'" type="'+type+'" value="'+esc(val)+'" '+extra+'>';
const opt=(rows,value)=>rows.map(([id,label])=>'<option value="'+esc(id)+'" '+(String(id)===String(value)?'selected':'')+'>'+esc(label)+'</option>').join('');
function rooms(){return [...new Set([...Object.keys(window.HuntRoomRiddles||{}),...Object.keys(window.HuntRooms||{}),...(get('family-hunt-v1',{}).settings?.rooms||[])])].filter(r=>typeof r==='string'&&r.trim())}
function roomRiddle(room){if(room&&(state?.ageGroup||setup.ageGroup)==='4-6')return 'Look in the '+room.toLowerCase()+'.';const choices=window.HuntRoomRiddles?.[room]||[];const other=choices.filter(r=>r!==draft.hints[0]);const pool=other.length?other:choices;return pool[Math.floor(Math.random()*pool.length)]||''}
function hintFields(){const known=rooms(),custom=!!draft.room&&!known.includes(draft.room);return '<label for="clueRoom">Room</label><select id="clueRoom">'+opt([['','Choose room'],...known.map(r=>[r,r]),['__custom','Custom room']],custom||draft.custom?'__custom':draft.room)+'</select>'+((custom||draft.custom)?field('customRoom','Custom room',draft.room,'text','maxlength="80"'):'')+'<label for="riddlePick">Choose a riddle</label><select id="riddlePick">'+opt([['','Write your own'],...(window.HuntRoomRiddles?.[draft.room]||[]).map(r=>[r,r])],draft.hints[0])+'</select>'+field('hint0','Hint 1 · room riddle (edit or write your own)',draft.hints[0],'text','maxlength="180"')+field('hint2','Hint 3 · precise hiding place (optional)',draft.hints[2]||'','text','maxlength="180"')+'<p class="photo-muted">Hint 2 reveals the room. Hints follow the selected game’s penalty setting.</p>'}
function draftHints(){const room=String(draft.room||'').trim(),riddle=String(draft.hints[0]||'').trim();if(!room||!riddle)throw Error('Choose the room and enter a riddle first.');draft.room=room.slice(0,80);return [riddle,draft.room,...(draft.hints[2]?.trim()?[draft.hints[2].trim()]:[])]}
const photo=(id,alt,cls='')=>'<div class="photo-frame '+cls+'"><img data-photo="'+esc(id)+'" '+(photoCache.has(id)?'src="'+esc(photoCache.get(id))+'"':'')+' alt="'+esc(alt)+'"><span class="photo-loading">Loading photograph…</span></div>';
const preview=(data,alt)=>data?'<div class="photo-frame"><img src="'+esc(data)+'" alt="'+esc(alt)+'"></div>':'';
const alive=()=>state&&['active','paused','review'].includes(state.phase);
function saveSession(s){sessions[s.code]=s;const keys=Object.keys(sessions).filter(k=>sessions[k].role!=='host'&&k!==s.code);for(const k of keys.slice(0,Math.max(0,keys.length-10)))delete sessions[k];try{localStorage.setItem(KEY,JSON.stringify(sessions))}catch{message='This browser cannot save the game on this device. Keep this page open.'}}
function forget(code){delete sessions[code];try{localStorage.setItem(KEY,JSON.stringify(sessions))}catch{}}
function defaultName(){return get('family-profile-v1',{})?.name||(()=>{try{return localStorage.getItem('family-guest-name-v1')||''}catch{return ''}})()}
function showError(e){message=e?.message||String(e);render()}
function clearRoom(){closeScanner();swapBankOpen=false;try{const u=new URL(location.href);if(u.searchParams.has('room')){u.searchParams.delete('room');history.replaceState(null,'',u)}}catch{}epoch++;bankSelected.clear();folderFilter='';folderChecked.clear();bankEditing=null;autoChecked.clear();session=null;state=null;signature='';screen='menu';message='';draft={photo:null,hints:['',''],room:''};proof={photo:null,clue:null};photoCache.clear();inflight.clear();noticeDirty=false;notice='';render()}
function normalizeJoin(v){try{const u=new URL(v);v=u.searchParams.get('room')||v}catch{}return codeOf(v)}
function shareUrl(){return new URL('photo-hunt-v330.html?room='+displayCode(session.code),location.href).href}
async function request(action,payload={},s=session,op=hex(16)){
 if(!s)throw Error('Open a game first');if(!navigator.onLine)throw Error('Connect to the internet to use the Photo Hunt.');
 const controller=new AbortController(),timeout=setTimeout(()=>controller.abort(),20000);
 try{const r=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},cache:'no-store',signal:controller.signal,body:JSON.stringify({action,code:s.code,token:s.token,op,payload})});
 let v;try{v=await r.json()}catch{throw Error('Photo Hunt is temporarily unavailable.')}
 if(!r.ok){const e=new Error(v.error||'Photo Hunt server is not ready.');e.status=r.status;throw e}return v;
 }catch(e){if(e.name==='AbortError')throw Error('The connection timed out. Check the game before trying again.');throw e}finally{clearTimeout(timeout)}
}
function setState(v,force=false){
 const oldClue=state?.clue?.id,oldStatus=state?.clue?.status;state=v;screen='room';if(document.getElementById('raceCountdown')&&v.startedAt<=v.now)force=true;clockOffset=(v.now||Date.now())-Date.now();
 if(session&&v.role==='host'&&session.title!==v.title){session.title=v.title;saveSession(session)}
 if(oldClue!==v.clue?.id||oldStatus!==v.clue?.status){if(v.clue?.id!==proof.clue||v.clue?.status!=='searching')proof={photo:null,clue:null};if(oldClue&&oldClue!==v.clue?.id)window.scrollTo(0,0)}
 if(!noticeDirty)notice=v.notice||'';
 const sig=JSON.stringify({...v,now:0});
 if(scanner&&(v.phase!=='active'||oldClue!==v.clue?.id||v.clue?.status!=='searching'))closeScanner();
 if((force||sig!==signature)&&!scanner){signature=sig;render()}else updateClock();
 syncBank();autoReview();
 if(v.me&&session&&v.me.avatar!==avatarCode()&&!avatarSynced.has(session.code)){avatarSynced.add(session.code);const ss=session;setTimeout(async()=>{if(session?.code===ss.code&&!busy&&!polling){try{const updated=await request('avatar',{avatar:avatarCode()},ss);if(session?.code===ss.code)setState(updated,true)}catch{avatarSynced.delete(ss.code)}}else avatarSynced.delete(ss.code)},100)}
}
async function action(name,payload={},onSuccess){
 if(busy)return;busy=true;epoch++;message='';toggleBusy();
 try{const v=await request(name,payload);if(v.deleted){forget(session.code);clearRoom();return}if(onSuccess)onSuccess(v);setState(v,true)}
 catch(e){showError(e)}finally{busy=false;toggleBusy()}
}
async function connect(s,name='read',payload={}){
 if(busy)return;swapBankOpen=false;bankSelected.clear();folderFilter='';busy=true;epoch++;session=s;message='';render();toggleBusy();
 try{const v=await request(name,payload,s);delete s.pending;delete s.setup;delete s.name;saveSession(s);setState(v,true)}
 catch(e){if(s.pending&&e.status&&e.status<500&&e.status!==429){forget(s.code)}session=null;state=null;screen=name==='create'?'create':name==='join'?'join':'menu';showError(e)}
 finally{busy=false;toggleBusy()}
}
function resumeSession(s){if(s.pending==='prepare')return prepareGame(s);if(s.pending==='create')return connect(s,'create',s.setup);if(s.pending==='join')return connect(s,'join',{name:s.name,avatar:avatarCode()});return connect(s)}
// The photo bank is independent of room lifetime. Never close a room until
// all its original photographs and hints have been verified in the bank.
async function closeHosted(rooms,next=false){
 if(busy)return;busy=true;epoch++;toggleBusy();
 try{
  bank=await FamilyPhotoBank.list();bankReady=true;let expired=0;
  for(const ss of rooms){
   let v;try{v=await request('read',{},ss)}catch(e){if(e.status===404){forget(ss.code);expired++;continue}throw e}
   await importRoom(ss,v);
   await request('delete',{},ss);forget(ss.code);
  }
  clearRoom();
  if(next)openSetup();
  message='Game closed. Your photo memory bank is kept.'+(expired?' '+expired+' expired or already closed room(s) could not be checked for additional photos.':'');render();
 }catch(e){showError(Error('Could not close all games safely. '+e.message))}
 finally{busy=false;toggleBusy()}
}
function openSetup(){
 screen='create';bankReturn='menu';folderFilter='';
 const last=get('family-photo-last-selection-v1',[]);
 const chosen=bank.filter(r=>last.includes(r.id));
 bankSelected=new Set(setup.mode==='swap'?[]:(chosen.length?chosen:bank.slice(0,12)).map(r=>r.id));
 render();
}
async function prepareGame(ss){
 if(busy)return;busy=true;epoch++;session=ss;state=null;screen='preparing';message='';render();
 try{
  bank=await FamilyPhotoBank.list();bankReady=true;
  const chosen=ss.selected.map(id=>bank.find(r=>r.id===id));
  if(!chosen.length||chosen.some(r=>!r))throw Error('A selected photo is missing from the memory bank. Close this draft and choose your photos again.');
  if(chosen.length>12)throw Error('Choose up to 12 photographs.');
  let v=await request('create',ss.setup,ss);
  for(const r of chosen){
   if(v.clues.some(c=>c.bankId===r.id))continue;
   message='Preparing photographs · '+v.total+'/'+chosen.length;render();
   v=await request('add',{photo:r.photo,hints:r.hints,room:r.room,bankId:r.id},ss);
  }
  if(v.total!==chosen.length)throw Error('The game photographs do not match your selection.');
  delete ss.pending;delete ss.setup;delete ss.selected;saveSession(ss);
  try{localStorage.setItem('family-photo-last-selection-v1',JSON.stringify(chosen.map(r=>r.id)))}catch{}
  message='';bankSelected.clear();setState(v,true);
 }catch(e){session=null;state=null;screen='menu';showError(Error('Game preparation paused. Your photos are safe. Resume the draft to retry. '+e.message))}
 finally{busy=false;toggleBusy()}
}
function setupPhotos(){
 return '<h2>Choose saved photographs · '+bankSelected.size+'/12</h2><p class="photo-muted">Choose at least one photo. Edit older photos marked Choose room & riddle before playing. A game invitation is only created for sharing when the photographs are ready.</p>'+(!bankReady?'<p>Loading photo bank…</p>':'')+(bankError?'<p class="photo-error">'+esc(bankError)+'</p>':'')+folderSelect()+btn('selectFolder','Select up to the photo limit','secondary full')+'<div class="photo-bank-list">'+folderPhotos().map((r,i)=>'<label class="photo-bank-row"><input type="checkbox" data-bank="'+r.id+'" '+(bankSelected.has(r.id)?'checked':'')+'>'+preview(r.photo,'Saved photo')+'<span><strong>Saved photo '+(i+1)+'</strong><small>'+esc((r.room?r.hints.join(' · '):'Choose room & riddle before playing · '+r.hints.join(' · '))||'No hints')+'</small></span></label>').join('')+'</div>'+btn('bankSetup','Add or manage photos & hints','secondary full');
}
function captureSettings(){
 for(const k of Object.keys(setup)){const el=document.getElementById('set-'+k);if(el)setup[k]=typeof setup[k]==='number'?Number(el.value):el.value}
}
function menu(){
 return '<section class="photo-hero"><span class="hero-camera">📷</span><h1>Mystery Photo Hunt</h1><p>Recognise a close-up, find the object and photograph it. Find and photograph the object, with optional quiz questions and photo-owner verification.</p></section>'+panel('<h2>How are you playing?</h2><div class="photo-buttons">'+btn('new','Treasure Race · Quizmaster')+btn('newSwap','Photo Swap · everyone plays')+btn('newRound','Classic Round by Round','secondary')+btn('joinForm','Join as player or team','secondary')+btn('bank','Photo memory bank · '+bank.length+' saved','secondary')+'</div><p class="photo-muted">Each team needs a phone with internet access. No printed QR cards or automatic AI recognition required.</p>')+
 (Object.values(sessions).length?panel('<h2>Resume a recent game</h2>'+Object.values(sessions).reverse().map(s=>'<div class="photo-resume"><div><strong>'+esc(s.role==='host'?(s.pending==='prepare'?'Quizmaster · preparing':s.title||'Quizmaster'):'Player')+'</strong><div class="photo-muted">'+esc(displayCode(s.code))+'</div></div>'+btn('resume','Resume','secondary','data-code="'+esc(s.code)+'"')+(s.role==='host'?btn('recentDelete','Close & reset','danger','data-code="'+esc(s.code)+'"'):'')+(s.role==='player'?btn('forget','Remove','ghost','data-code="'+esc(s.code)+'"'):'')+'</div>').join('')):'')+
 panel('<h2>How points work</h2><p>New Treasure Race and Photo Swap: +1 per accepted photo, +2 correct quiz answer; −1 for each wrong answer, skipped question, skipped photo, rejected photo or hint. Recovering a skipped photo earns +1, once.</p><p>Finishing bonuses: 3, 2, 1 for the first three complete, verified routes. Classic Round by Round retains its original rules.</p>');
}
function createForm(){
 const swap=setup.mode==='swap',legacy=setup.mode==='round';
 const collections=get('family-photo-collections-v1',{});
 return panel('<h2>'+(swap?'Photo Swap setup':legacy?'Classic Round by Round setup':'Treasure Race setup')+'</h2>'+field('set-title','Game name',setup.title,'text','maxlength="60"')+ (legacy?'<p class="photo-muted">Classic mode retains its original scoring and live review.</p>':'')+'<label>Photo approval</label><select id="set-approval">'+opt(legacy?[['manual','Quizmaster approves each photo'],['auto','Automatic close matches']]:[['hybrid','Hybrid · strong matches approved / uncertain reviewed'],['manual','Manual · review at end'],['auto','Automatic · uncertain matches reviewed safely']],setup.approval)+'</select>'+field('set-minutes','Time limit in minutes (0 = count up)',setup.minutes,'number','min="0" max="90"')+(legacy?field('set-base','Correct discovery points',setup.base,'number','min="1" max="30"'):'<label>Quiz mode</label><select id="set-quizMode">'+opt([['challenge','Challenge · new question after a wrong answer'],['family','Family · retry question'],['off','Photo only']],setup.quizMode)+'</select><label>Question age range</label><select id="set-ageGroup">'+opt([['standard','Standard difficulty'],['4-6','Ages 4–6'],['7-9','Ages 7–9'],['10-12','Ages 10–12'],['13-15','Ages 13–15'],['16+','Ages 16+'],['family','Mixed family ages']],setup.ageGroup)+'</select><label>Penalty points</label><select id="set-penalties">'+opt([[1,'On'],[0,'Off · relaxed play']],setup.penalties)+'</select><label>Quiz difficulty (standard age range)</label><select id="set-difficulty">'+opt([['mixed','Mixed'],['easy','Easy'],['medium','Medium'],['hard','Hard']],setup.difficulty)+'</select><label>Finishing bonus</label><select id="set-finishBonus">'+opt([[1,'On · 3 / 2 / 1'],[0,'Off']],setup.finishBonus)+'</select>')+(swap?field('set-perPlayer','Photographs per player (1–5; 12 total)',setup.perPlayer,'number','min="1" max="5"')+'<p class="photo-muted">Everyone adds their own photographs before starting. Nobody searches for their own.</p>':field('set-collection','Collection name (optional)',setup.collection,'text','maxlength="80"')+(Object.keys(collections).length?'<label>Load saved collection</label><select id="loadCollection">'+opt([['','Choose collection'],...Object.keys(collections).map(k=>[k,k])],'')+'</select>':'')+setupPhotos()+btn('saveCollection','Save selected collection','secondary full',disabled(!bankSelected.size)))+'<div class="photo-buttons">'+btn('create','Prepare game','',disabled(!swap&&(!bankReady||!bankSelected.size||bankSelected.size>12)))+btn('menu','Back','ghost')+'</div>');
}
function joinForm(){return panel('<h2>Join a Photo Hunt</h2>'+field('joinCode','Six-character code or invitation link',joinCode,'text','autocomplete="off" autocapitalize="characters"')+field('joinName','Your player or team name',joinName,'text','maxlength="35" autocomplete="off"')+'<div class="photo-who">'+avatarMarkup(avatarCode(),'wave')+'<span>Your saved avatar</span></div><p class="photo-muted">Ask your host for the six-character code or invitation. Your camera is only used when you choose to take a photograph.</p><div class="photo-buttons">'+btn('join','Join game')+btn('menu','Back','ghost')+'</div>')}
function scoreTable(){const rows=state.scoreboard||[],best=rows[0]?.points;return '<table class="photo-score"><thead><tr><th>Player / team</th><th>Found</th><th>Score</th></tr></thead><tbody>'+rows.map(r=>'<tr '+(state.phase==='finished'&&r.points===best&&r.found===rows[0].found?'class="winner"':'')+'><td>'+avatarMarkup(r.avatar)+esc(r.name)+'</td><td>'+r.found+'/'+r.total+'</td><td><strong>'+r.points+'</strong></td></tr>').join('')+'</tbody></table>'}
function metrics(){
 const me=state.me;return '<div class="photo-metrics"><div><small>'+(me?'My score':'Players')+'</small><strong>'+(me?me.points:state.scoreboard.length)+'</strong></div><div><small>'+(state.mode==='round'?'Round':'Photographs')+'</small><strong>'+(state.mode==='round'?(state.round+1)+'/'+state.total:(me?me.done+'/'+me.total:state.total))+'</strong></div><div><small>Time</small><strong id="photoClock">—</strong></div></div>';
}
function shareBlock(){if(!state.total&&state.mode!=='swap')return '<p class="photo-muted">Choose at least one photograph before inviting players.</p>';return '<div class="photo-code"><span class="photo-muted">Private game code</span><strong>'+esc(displayCode(session.code))+'</strong></div><div class="photo-actions">'+btn('share','Share invitation')+btn('copy','Copy link','secondary')+'</div>'}
function hostLobby(){
 return panel('<h2>Ready to play?</h2><p class="photo-muted">Start as soon as at least one photograph is ready. You do not have to wait for players to join.</p>'+btn('start','Start game now','full',disabled(state.total<1))+(state.total<1?'<p class="photo-muted">Add or select a photograph to enable Start game.</p>':'')+'<h2 style="margin-top:18px">Invite players</h2>'+shareBlock()+'<ul class="photo-teamlist">'+state.players.map(p=>'<li>'+avatarMarkup(p.avatar)+'<strong>'+esc(p.name)+'</strong>'+btn('kick','Remove','ghost','data-player="'+esc(p.id)+'"')+'</li>').join('')+'</ul><p class="photo-muted">'+state.players.length+' joined · invitations stay open during the game (up to 10).</p><label for="lobbyApproval">Photo approval</label><select id="lobbyApproval">'+opt([['manual','Quizmaster approval'],['auto','Automatic close matches']],state.approval)+'</select>')+bankPicker()+
 panel('<h2>Add mystery photo '+(state.total+1)+'</h2><p class="photo-muted">Photograph a small part of an object, not the whole room. Choose the room and a riddle. Each hint costs one point.</p><label class="photo-upload">📷 Take close-up or select photo<input type="file" id="clueFile" accept="image/*" capture="environment" '+disabled(state.total>=12)+'></label>'+preview(draft.photo,'Mystery photo preview')+hintFields()+btn('add','Save to bank & add to game','full',disabled(!draft.photo||state.total>=12||pendingImage)))+
 panel('<h2>Photographs · '+state.total+'/12</h2><div class="photo-list">'+state.clues.map((c,i)=>'<div class="photo-thumb-row">'+photo(c.image,'Mystery clue '+(i+1))+'<div><strong>Photo '+(i+1)+'</strong><p>'+c.hints.length+' hint'+(c.hints.length===1?'':'s')+'</p>'+btn('remove','Remove','danger','data-clue="'+esc(c.id)+'"')+'</div></div>').join('')+'</div><div class="photo-buttons">'+btn('delete','Close game & reset (keep photo bank)','danger')+'</div>');
}
function hostGame(){
 const pending=state.pending||[],clues=state.clues;
 return metrics()+panel('<h2>Game is running</h2><p class="photo-muted">Invite more players at any time while the game is running. Round-by-round late arrivals join the current photograph; race late arrivals get their own shuffled route.</p>'+shareBlock()+(state.scoreboard.length===0?'<div class="photo-status">Waiting for your first player to join.</div>':''))+panel('<h2>Review submissions'+(pending.length?' · '+pending.length:'')+'</h2>'+(state.approval==='auto'?'<p class="photo-muted">Automatic matching is on. Keep this screen open. Uncertain photos still need your approval.</p>':'')+ (pending.length?pending.map(q=>{const c=clues.find(c=>c.id===q.clueId);return '<div class="photo-review"><h3>'+avatarMarkup(q.avatar)+esc(q.name)+'</h3><div class="photo-pair"><div>'+photo(c.image,'Original photo')+'<small>Original</small></div><div>'+photo(q.image,'Player submission')+'<small>Submitted</small></div></div><div class="photo-actions">'+btn('judge','✓ Accept','', 'data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="true"')+btn('judge','✕ Reject','danger','data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="false"')+'</div></div>'}).join(''):'<p class="photo-muted">New photos appear here automatically. Compare each submission to the original before awarding points.</p>'))+
 panel('<h2>Live scoreboard</h2>'+scoreTable())+
 panel('<h2>Quizmaster controls</h2>'+field('notice','Extra hint to everyone (free)',notice,'text','maxlength="200"')+'<div class="photo-actions">'+btn('notice','Send hint','secondary')+btn('clearNotice','Clear hint','ghost')+'</div><div class="photo-buttons">'+(state.phase==='active'?btn('pause','Pause game','secondary'):state.phase==='paused'?btn('resumePlay','Resume game'):'<div class="photo-status">Time is up. Review remaining submissions, then finish.</div>')+(state.mode==='round'&&state.phase==='active'?btn('advance',state.round+1===state.total?'Finish final round':'Next photograph','',disabled(pending.length>0||state.scoreboard.length===0)):'')+btn('finish','Finish game & show winner','',disabled(pending.length>0))+btn('share','Share invitation','ghost')+'</div>');
}
function playerGame(){
 if(state.phase==='lobby')return panel('<h2>You’re in!</h2><p>Wait for the Quizmaster to start the game. You will receive your mystery photograph automatically.</p><div class="photo-status">'+esc(state.me.name)+' · '+state.scoreboard.length+' joined</div>')+panel('<h2>Players</h2>'+scoreTable());
 const c=state.clue;let content='';
 if(state.phase==='paused')content=panel('<h2>Game paused</h2><p>The Quizmaster will resume when everyone is ready.</p>');
 else if(state.phase==='review')content=panel('<h2>Time is up!</h2><p>The Quizmaster is reviewing remaining photographs. Your final score will appear shortly.</p>');
 else if(!c)content=panel('<h2>All photographs completed!</h2><p>Wait for the Quizmaster to announce the winner.</p>');
 else if(c.status==='quiz')content=panel('<h2>✓ Photo approved!</h2><p>Answer correctly to unlock '+(c.number===state.total?'the finish':'your next photo')+'.</p><h3>'+esc(c.question.prompt)+'</h3>'+(c.question.wrong?'<p class="photo-error">Not quite. Try again.</p>':'')+'<div class="photo-buttons">'+c.question.choices.map((v,i)=>btn('answerQuiz',v,'secondary full','data-clue="'+esc(c.id)+'" data-choice="'+i+'"')).join('')+'</div>'+metrics());
 else if(c.status==='found'||c.status==='skipped')content=panel('<h2>'+(c.status==='found'?'✓ Discovery approved!':'Photograph skipped')+'</h2><p>Wait for the Quizmaster to start the next round.</p>');
 else content=panel((state.mode==='race'&&state.lastDecision?.accepted&&state.lastDecision.clue!==c.id?'<div class="photo-status">✓ Previous discovery approved!</div>':'')+'<h2>Find this object</h2>'+photo(c.image,'Mystery close-up to find','mystery')+metrics()+(state.notice?'<div class="photo-notice"><strong>Quizmaster hint:</strong> '+esc(state.notice)+'</div>':'')+
 (c.status==='pending'?'<div class="photo-status">Photograph submitted. Waiting for approval…</div>':
 (c.wrong?'<div class="photo-error">'+c.wrong+' rejected attempt'+(c.wrong>1?'s':'')+'. Try another angle or object.</div>':'')+
 (c.hints.length?'<ul class="photo-hints">'+c.hints.map((h,i)=>'<li><strong>Hint '+(i+1)+':</strong> '+esc(h)+'</li>').join('')+'</ul>':'')+
 (c.hints.length<c.hintCount?btn('hint','Reveal next hint (−'+state.hintCost+' points)','secondary full','data-clue="'+esc(c.id)+'" data-revealed="'+c.hints.length+'"'):'')+
 (c.attempts<3?btn('scanner','📷 Open matching camera','full','data-clue="'+esc(c.id)+'"')+'<label class="photo-upload">Or take / choose a photo<input id="proofFile" type="file" accept="image/*" capture="environment"></label>'+preview(proof.photo,'Your photograph')+btn('submit',state.approval==='auto'?'Check my photograph':'Send to Quizmaster','full','data-clue="'+esc(c.id)+'" '+disabled(!proof.photo||pendingImage)):'<p class="photo-error">All three photo attempts used. Skip to continue.</p>')+
 '<div class="photo-buttons">'+btn('skip','Skip photograph','ghost','data-clue="'+esc(c.id)+'"')+'</div>'));
 return content+panel('<h2>Live scoreboard</h2>'+scoreTable()+(state.phase==='active'&&!c?metrics():''));
}
function v2Scores(final=false){
 const rows=state.scoreboard||[];return '<table class="photo-score"><thead><tr><th>Player</th><th>Found</th><th>Score</th></tr></thead><tbody>'+rows.map(r=>'<tr><td>'+avatarMarkup(r.avatar)+esc(r.name)+(r.position?' · #'+r.position:'')+'</td><td>'+r.found+(r.provisional?' + '+r.provisional+' pending':'')+'/'+r.total+'</td><td><strong>'+r.points+'</strong></td></tr>').join('')+'</tbody></table>'+(final?rows.map(r=>'<div class="photo-review"><strong>'+esc(r.name)+'</strong><p>Time: '+(r.elapsed===null?'Incomplete':formatTime(r.elapsed))+' · Quiz '+r.quizCorrect+' correct / '+r.quizWrong+' wrong / '+r.quizSkipped+' skipped · '+r.hints+' hints · '+r.rejected+' rejected · '+r.skipped+' skipped · Finish bonus +'+r.finishBonus+'</p></div>').join(''):'<p class="photo-muted">Scores are provisional until all submitted photos are approved.</p>');
}
const formatTime=ms=>{const secs=Math.max(0,Math.floor(ms/1000));return Math.floor(secs/60)+':'+String(secs%60).padStart(2,'0')};
function v2Review(){return panel('<h2>Review your original photos</h2><p class="photo-muted">'+state.outstanding+' submission(s) still need verification across the room.</p>'+((state.pending||[]).map(q=>'<div class="photo-review"><h3>'+esc(q.name)+'</h3><div class="photo-pair"><div>'+photo(q.original,'Original')+'<small>Original</small></div><div>'+photo(q.image,'Submission')+'<small>Submitted</small></div></div><div class="photo-actions">'+btn('judge','Approve','', 'data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="true"')+btn('judge',state.penalties===false?'Reject':'Reject −1','danger','data-player="'+esc(q.playerId)+'" data-clue="'+esc(q.clueId)+'" data-submission="'+esc(q.id)+'" data-accept="false"')+'</div></div>').join('')||'<p>No photos for you to review right now.</p>'))}
function v2Lobby(){
 const host=state.role==='host',swap=state.mode==='swap',me=state.me;
 const full=swap?state.clues.length>=state.perPlayer||state.total>=12:state.total>=12;
 const yourCount=swap?state.clues.length+'/'+state.perPlayer:state.clues.length;
 const camera=clueCapture(draft.photo?'📷 Retake photograph':'📷 Take photograph',full);
 const yourPhotos=panel('<h2>Your photographs · '+yourCount+'</h2>'+(!full?camera+(draft.photo?preview(draft.photo,'Photo preview')+hintFields()+btn('add','Save & add photograph','full',disabled(pendingImage)):'<p class="photo-muted">Take a close-up of an object for the other players to find.</p>'):'<p class="photo-status">Your photograph allocation is full.</p>')+state.clues.map(c=>'<div class="photo-thumb-row">'+photo(c.image,'Your photo')+btn('remove','Remove','danger','data-clue="'+esc(c.id)+'"')+'</div>').join('')+(swap&&!full?btn('toggleSwapBank',swapBankOpen?'Close photo bank':'Use saved photographs','secondary full'):''));
 return panel('<h2>'+ (swap?'Photo Swap setup':'Ready to play?')+'</h2>'+(host?shareBlock():'')+'<ul class="photo-teamlist">'+state.ready.map(x=>'<li>'+avatarMarkup(x.avatar)+'<strong>'+esc(x.name)+'</strong>'+(swap?x.count+'/'+state.perPlayer+(state.readyRequired?(x.ready?' · Ready':' · Not ready'):''):'Ready')+(host&&x.id!==me?.id&&!x.count?btn('kick','Remove','ghost','data-player="'+esc(x.id)+'"'):'')+'</li>').join('')+'</ul>'+(host?btn('start','Start game','full',disabled(!state.ready.length||!state.total||swap&&(state.ready.length<2||state.ready.some(x=>x.count!==state.perPlayer||state.readyRequired&&!x.ready)))):'<p>Waiting for the host to start.</p>'))+(swap&&state.readyRequired?panel(btn('ready',state.ready.find(x=>x.id===me?.id)?.ready?'Not ready · change selection':'I am ready','full','data-ready="'+(!state.ready.find(x=>x.id===me?.id)?.ready)+'" '+disabled(state.clues.length!==state.perPlayer))):'')+(swap||host?yourPhotos:'')+(swap?swapBankOpen&&!full?bankPicker():'':host?bankPicker():'');
}
function v2Game(){
 if(state.phase==='lobby')return v2Lobby();
 const me=state.me,c=state.clue,host=state.role==='host',countdown=state.startedAt>Date.now()+clockOffset&&state.phase==='active';
 let content=metrics();
 if(state.phase==='review')content+=v2Review();
 else if(state.phase==='paused')content+=panel('<h2>Paused</h2>');
 else if(countdown)content+=panel('<div class="photo-countdown" id="raceCountdown">5</div><h2>Get ready!</h2>');
 else if(me){
 if(c?.status==='quiz'){const q=c.question;content+=panel('<h2>Photo submitted</h2><p>Answer the question to move on. The photo is verified separately.</p><h3>'+esc(q.prompt)+'</h3>'+(window.speechSynthesis&&window.SpeechSynthesisUtterance?btn('readQuiz','🔊 Read question','secondary full'):'')+(q.feedback?'<p class="photo-status">'+esc(q.feedback)+'</p>':'')+'<div class="photo-buttons '+(state.ageGroup==='4-6'?'young-answers':'')+'">'+q.choices.map((v,i)=>btn('answerQuiz',v,'secondary','data-clue="'+esc(c.id)+'" data-question="'+q.index+'" data-choice="'+i+'" '+disabled(q.excluded.includes(i)))).join('')+btn('skipQuiz',state.penalties===false?'Skip question':'Skip question (−1)','ghost','data-clue="'+esc(c.id)+'"')+'</div>')}
 else if(c){content+=panel('<h2>Find photograph '+c.number+'</h2>'+photo(c.image,'Mystery close-up','mystery')+btn('zoomPhoto','Enlarge photo','secondary full','data-id="'+esc(c.image)+'"')+(state.notice?'<p class="photo-notice">'+esc(state.notice)+'</p>':'')+(c.hints.length?'<ul class="photo-hints">'+c.hints.map((h,i)=>'<li>Hint '+(i+1)+': '+esc(h)+'</li>').join('')+'</ul>':'')+(c.hints.length<c.hintCount?btn('hint',state.penalties===false?'Reveal hint (free)':'Reveal hint (−1)','secondary full','data-clue="'+esc(c.id)+'" data-revealed="'+c.hints.length+'"'):'')+btn('scanner','Open matching camera','full','data-clue="'+esc(c.id)+'"')+'<label class="photo-upload">Or take / choose a photo<input id="proofFile" type="file" accept="image/*" capture="environment"></label>'+preview(proof.photo,'Your photograph')+btn('submit','Submit photo','full','data-clue="'+esc(c.id)+'" '+disabled(!proof.photo||pendingImage))+btn('skip',state.penalties===false?'Skip photograph':'Skip photograph (−1)','ghost full','data-clue="'+esc(c.id)+'"'))}
 else if(!state.done){content+=panel('<h2>Revisit skipped photographs</h2>'+(state.skipped.length?state.skipped.map(k=>btn('revisit','Return to photo '+k.number,'secondary full','data-clue="'+esc(k.id)+'"')).join(''):'<p>All photographs submitted.</p>')+btn('finishPlayer','Finish my game','full'))}
 else content+=panel('<h2>Route complete</h2><p>Wait for everyone else to finish and review the submissions.</p>');
 }
 if(host&&state.phase!=='review')content+=panel('<h2>Host controls</h2>'+ (state.phase==='paused'?btn('resumePlay','Resume','secondary'):!countdown?btn('pause','Pause','secondary'):'')+(!me?btn('finish','End searches & review','danger'):''));
 return content+panel('<h2>Live leaderboard</h2>'+v2Scores());
}
function v2Finished(){
 const rows=state.scoreboard||[],best=rows[0],speed=rows.filter(x=>x.position===1)[0],quiz=[...rows].sort((a,b)=>b.quizScore-a.quizScore)[0];
 if(best&&window.FamilyCelebrate&&(best.id===state.me?.id||state.role==='host'))window.FamilyCelebrate.once('photo:'+session.code);
 let personal='';if(state.me&&state.collection){try{const key='family-photo-bests-v2',bests=get(key,{}),k=state.collection+'|'+state.me.total+'|'+state.quizMode+'|'+state.difficulty+'|'+(state.ageGroup||'standard')+'|'+state.penalties,old=bests[k]||{},r=state.me;const record={points:Math.max(old.points??-Infinity,r.points),time:r.position?(old.time==null?r.elapsed:Math.min(old.time,r.elapsed)):old.time??null};bests[k]=record;localStorage.setItem(key,JSON.stringify(bests));personal='<p>Personal best · '+record.points+' points'+(record.time!==null?' · '+formatTime(record.time):'')+'</p>'}catch{}}
 return '<section class="photo-victory"><span>🏆</span><h1>'+esc(best?.name||'Game over')+'</h1><p>Overall champion · '+(best?.points??0)+' points</p>'+(speed?'<p>Speed champion · '+esc(speed.name)+'</p>':'')+(state.quizMode!=='off'&&quiz?'<p>Quiz champion · '+esc(quiz.name)+'</p>':'')+personal+'</section>'+panel('<h2>Final results</h2>'+v2Scores(true))+panel(btn('menu','Back to Photo Hunt','secondary')+(state.role==='host'?btn('delete','Close game & keep photo bank','danger'):''));
}
function finished(){
 const rows=state.scoreboard,best=rows[0],winners=rows.filter(p=>p.points===best?.points&&p.found===best?.found);const mine=winners.some(x=>x.id===state.me?.id);
 const headline=!best?'Game ended':mine?'You won!':winners.length>1?'Joint winners':'Winner';
 if(best&&window.FamilyCelebrate&&(mine||state.role==='host'))window.FamilyCelebrate.once('photo:'+session.code);
 return '<section class="photo-victory"><span>🏆</span><h1>'+headline+'</h1><p>'+(best?esc(winners.map(p=>p.name).join(' & '))+' · '+best.points+' points':'No players joined.')+'</p></section>'+panel('<h2>Final scoreboard</h2>'+scoreTable())+
 panel('<p class="photo-muted">Photographs are private to this room. The Quizmaster can delete them now; rooms stop accepting access after 24 hours.</p><div class="photo-buttons">'+(state.role==='host'?btn('delete','Close game & reset (keep photo bank)','danger'):'')+btn('menu','Back to Photo Hunt','secondary')+'</div>');
}
let lastMarkup='';
function render(){
 const conn=!navigator.onLine?'<div class="photo-offline">Offline — reconnect to continue.</div>':'';
 const status=message?'<div class="'+(/^(Invitation copied|Game closed|Preparing photographs)/.test(message)?'photo-status':'photo-error')+'" role="status">'+esc(message)+'</div>':'';
 let content='';
 if(state){content='<div class="photo-muted" style="margin:0 0 8px">'+esc(state.title)+' · '+(state.role==='host'?'Host':esc(state.me.name))+'</div>'+ (state.rules===2?(state.phase==='finished'?v2Finished():v2Game()):state.phase==='finished'?finished():state.role==='host'?state.phase==='lobby'?hostLobby():hostGame():playerGame());
 if(state.phase!=='finished')content+=panel('<div class="photo-actions">'+btn('menu','Back to Photo Hunt','ghost')+(state.role==='host'?btn('delete','Close game & reset (keep photo bank)','danger'):'')+'</div><p class="photo-muted">You can resume this game on this device.</p>')}
 else content=screen==='preparing'?panel('<h2>Preparing your game…</h2><p>Keep this screen open. Your saved photos will remain in the memory bank.</p>'):screen==='create'?createForm():screen==='join'?joinForm():screen==='bank'?bankForm():menu();
 if(scanner)return;const markup=conn+status+content;if(markup!==lastMarkup){lastMarkup=markup;root.innerHTML=markup;hydratePhotos();hydrateAvatars();}
 updateClock();toggleBusy();
}
function toggleBusy(){root.querySelectorAll('button[data-action]').forEach(b=>{if(busy){if(!b.disabled){b.dataset.busyDisabled='1';b.disabled=true}}else if(b.dataset.busyDisabled){b.disabled=false;delete b.dataset.busyDisabled}})}
function updateClock(){const el=document.getElementById('photoClock');if(!el||!state)return;const now=Date.now()+clockOffset;if(state.rules===2){const count=document.getElementById('raceCountdown');if(count){const remaining=Math.max(0,Math.ceil((state.startedAt-now)/1000));count.textContent=remaining||'Go!';if(!remaining&&!polling)poll()}if(state.phase==='review'||state.phase==='finished'){el.textContent='Ended';return}const t=state.phase==='paused'?state.pausedAt:now;const ms=state.minutes?(state.phase==='paused'?state.remaining:Math.max(0,state.deadline-now)):Math.max(0,t-state.startedAt-state.pauseMs);el.textContent=formatTime(ms||0);return}const ms=state.phase==='paused'?state.remaining:state.deadline===null?null:Math.max(0,state.deadline-now);if(ms===null){el.textContent=state.phase==='review'?'Time up':'No limit';return}el.textContent=formatTime(ms)}
async function loadPhoto(id,s=session){if(photoCache.has(id))return photoCache.get(id);let promise=inflight.get(id);if(!promise){promise=request('image',{id},s).then(v=>{if(typeof v.data==='string'&&v.data.startsWith('data:image/jpeg;base64,')){photoCache.set(id,v.data);return v.data}throw Error('Invalid photograph')}).finally(()=>inflight.delete(id));inflight.set(id,promise)}return promise}
function hydratePhotos(){if(!session)return;for(const im of root.querySelectorAll('img[data-photo]'))loadPhoto(im.dataset.photo,session).then(data=>{if(im.isConnected)im.src=data}).catch(()=>{if(im.isConnected&&im.nextElementSibling)im.nextElementSibling.textContent='Photo unavailable. Reopen to retry.'})}
function closeScanner(){scanRequest++;if(scanner){clearInterval(scanner.timer);scanner.stream?.getTracks().forEach(t=>t.stop());scanner.dialog?.remove();scanner=null}}
async function openScanner(clue){
 if(!state?.clue||state.clue.id!==clue||state.clue.status!=='searching')return;
 if(!navigator.mediaDevices?.getUserMedia){showError(Error('Live camera is unavailable here. Use the normal photo button.'));return}
 closeScanner();const requestId=++scanRequest,room=session;let stream;
 try{const source=await loadPhoto(state.clue.image,room);if(requestId!==scanRequest||room.code!==session?.code)return;stream=await navigator.mediaDevices.getUserMedia({video:{facingMode:{ideal:'environment'},width:{ideal:1280},height:{ideal:960}},audio:false});if(requestId!==scanRequest||room.code!==session?.code||state.clue?.id!==clue||state.phase!=='active'){stream.getTracks().forEach(t=>t.stop());return}
 const dialog=document.createElement('dialog');dialog.className='photo-scanner';dialog.innerHTML='<h2>Line up the object</h2><p>Match the original guide, then take the photo. Adjust transparency if needed.</p><div id="matchStatus" class="match-status" data-level="red">Align the object</div><div class="scanner-view"><video autoplay muted playsinline></video><img alt="Original photo alignment guide" src="'+esc(source)+'"></div><label>Guide visibility <input type="range" min="0" max="80" value="35"></label><div class="photo-actions"><button type="button" data-scan="capture">Capture matched photo</button><button type="button" class="ghost" data-scan="cancel">Cancel</button></div>';
 document.body.append(dialog);const video=dialog.querySelector('video'),guide=dialog.querySelector('img'),frame=dialog.querySelector('.scanner-view');scanner={stream,dialog,clue};video.srcObject=stream;guide.onload=()=>{if(guide.naturalWidth&&guide.naturalHeight)frame.style.aspectRatio=guide.naturalWidth+'/'+guide.naturalHeight};if(guide.complete)guide.onload();
 dialog.querySelector('input').addEventListener('input',e=>{guide.style.opacity=Number(e.target.value)/100});
 dialog.addEventListener('cancel',e=>{e.preventDefault();closeScanner();render()});
 dialog.querySelector('[data-scan=cancel]').addEventListener('click',()=>{closeScanner();render()});
 dialog.querySelector('[data-scan=capture]').addEventListener('click',async()=>{try{if(!video.videoWidth||!video.videoHeight)throw Error('Wait for the camera to focus.');const ratio=guide.naturalWidth&&guide.naturalHeight?guide.naturalWidth/guide.naturalHeight:frame.clientWidth/frame.clientHeight;let sw=video.videoWidth,sh=video.videoHeight;if(sw/sh>ratio)sw=sh*ratio;else sh=sw/ratio;const canvas=document.createElement('canvas');canvas.width=Math.max(1,Math.round(Math.min(700,sw)));canvas.height=Math.round(canvas.width/ratio);canvas.getContext('2d').drawImage(video,(video.videoWidth-sw)/2,(video.videoHeight-sh)/2,sw,sh,0,0,canvas.width,canvas.height);const blob=await new Promise((resolve,reject)=>canvas.toBlob(v=>v?resolve(v):reject(Error('Camera capture failed')),'image/jpeg',.9));const data=await compress(blob);if(state?.clue?.id===clue&&state.phase==='active'){proof={photo:data,clue};message=''}closeScanner();render()}catch(e){message=e.message;closeScanner();render()}});
 if(typeof dialog.showModal==='function')dialog.showModal();else dialog.setAttribute('open','');await video.play().catch(()=>{});if(window.FamilyPhotoMatch&&scanner?.dialog===dialog){const ref=await FamilyPhotoMatch.pixels(source);if(scanner?.dialog!==dialog)return;scanner.timer=setInterval(()=>{if(document.hidden||!video.videoWidth||!guide.naturalWidth)return;try{video._matchRatio=guide.naturalWidth/guide.naturalHeight;const result=FamilyPhotoMatch.assess(ref,FamilyPhotoMatch.sample(video));const status=dialog.querySelector('#matchStatus');status.dataset.level=result.level;status.textContent=result.level==='green'?'Strong match — ready to capture':result.level==='amber'?'Possible match — adjust angle or distance':'Not aligned yet — keep searching';frame.dataset.level=result.level}catch{}},700)}
 }catch(e){stream?.getTracks().forEach(t=>t.stop());closeScanner();showError(Error('Could not open live camera. Use the normal photo button instead.'))}
}
window.addEventListener('pagehide',closeScanner);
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
root.addEventListener('input',e=>{const id=e.target.id;if(id.startsWith('set-'))captureSettings();if(id==='customRoom')draft.room=e.target.value;if(/^hint[0-2]$/.test(id))draft.hints[Number(id.slice(4))]=e.target.value;if(id==='joinCode')joinCode=e.target.value;if(id==='joinName')joinName=e.target.value;if(id==='notice'){notice=e.target.value;noticeDirty=true}});
root.addEventListener('change',async e=>{if(e.target.id==='set-ageGroup'){captureSettings();if(setup.ageGroup==='4-6'){setup.penalties=0;setup.minutes=0;setup.finishBonus=0;setup.quizMode='family'}render();return}if(e.target.id==='folderFilter'){folderFilter=e.target.value;folderChecked.clear();render();return}if(e.target.id==='folderTarget'){folderTarget=e.target.value;render();return}if(e.target.dataset.folderPhoto){if(e.target.checked)folderChecked.add(e.target.dataset.folderPhoto);else folderChecked.delete(e.target.dataset.folderPhoto);render();return}if(e.target.id==='riddlePick'){if(e.target.value)draft.hints[0]=e.target.value;else draft.hints[0]='';render();return}if(e.target.id==='loadCollection'){bankSelected=new Set(get('family-photo-collections-v1',{})[e.target.value]||[]);setup.collection=e.target.value;render();return}if(e.target.id==='set-mode'){captureSettings();render();return}if(e.target.id==='clueRoom'){draft.custom=e.target.value==='__custom';draft.room=draft.custom?'':e.target.value;draft.hints[0]=roomRiddle(draft.room);render();return}if(e.target.dataset.bank){if(e.target.checked)bankSelected.add(e.target.dataset.bank);else bankSelected.delete(e.target.dataset.bank);const b=root.querySelector('[data-action=addSelected]');if(b)b.disabled=!bankSelected.size||!bankCapacity();if(screen==='create'){captureSettings();render()}return}if(e.target.id==='lobbyLimit'){await action('limit',{playerLimit:Number(e.target.value)});return}if(e.target.id==='lobbyApproval'){await action('approval',{approval:e.target.value});return}if(!['clueFile','proofFile'].includes(e.target.id)||!e.target.files?.[0])return;const clue=state?.clue?.id,s=session?.code,host=e.target.id==='clueFile';pendingImage=true;message='';try{const data=await compress(e.target.files[0]);if(s===session?.code){if(host)draft.photo=data;else if(clue===state?.clue?.id&&state?.clue?.status==='searching')proof={photo:data,clue}}}catch(error){message=error.message}finally{pendingImage=false;render()}});
root.addEventListener('click',async e=>{
 const b=e.target.closest('button[data-action]');if(!b||b.disabled||busy)return;const a=b.dataset.action,p=b.dataset;message='';
 switch(a){
 case 'new':case 'newSwap':case 'newRound':{setup.mode=a==='newSwap'?'swap':a==='newRound'?'round':'race';setup.title=setup.mode==='swap'?'Photo Swap':setup.mode==='round'?'Classic Round by Round':'Mystery Photo Hunt';if(setup.mode==='swap')bankSelected.clear();const hosts=Object.values(sessions).filter(s=>s.role==='host');if(hosts.length){if(confirm('Close all '+hosts.length+' previous game(s) hosted on this device and reset their scores? Their invitations will stop working. Original photos and hints will be kept in your memory bank.'))await closeHosted(hosts,true)}else{await refreshBank(false);openSetup()}break}
 case 'folderNew':case 'folderRename':{const f=folders(),old=folderFilter,name=prompt(a==='folderNew'?'New folder name':'Rename folder',a==='folderRename'?old:'')?.trim().slice(0,80);if(!name)return;if(Object.hasOwn(f,name)&&name!==old){showError(Error('That folder already exists.'));break}if(a==='folderRename'&&old&&name!==old){f[name]=f[old];delete f[old]}else if(!Object.hasOwn(f,name))f[name]=[];try{saveFolders(f);folderFilter=name;folderChecked.clear();render()}catch(e){showError(e)}break}
 case 'folderDelete':if(folderFilter&&confirm('Delete this folder only? All photographs will be kept.')){const f=folders();delete f[folderFilter];try{saveFolders(f);folderFilter='';folderTarget='';folderChecked.clear();render()}catch(e){showError(e)}}break;
 case 'folderCopy':case 'folderMove':{const f=folders();if(!Object.hasOwn(f,folderTarget))break;const ids=bank.filter(r=>folderChecked.has(r.id)).map(r=>r.id);f[folderTarget]=[...new Set([...f[folderTarget],...ids])];if(a==='folderMove'&&folderFilter&&folderFilter!==folderTarget&&Object.hasOwn(f,folderFilter))f[folderFilter]=f[folderFilter].filter(id=>!ids.includes(id));try{saveFolders(f);folderChecked.clear();render()}catch(e){showError(e)}break}
 case 'selectFolder':{const available=folderPhotos().filter(r=>!state?.clues?.some(c=>bankUsed(c)===r.id)),limit=state?bankCapacity():12;for(const r of available){if(bankSelected.size>=limit)break;bankSelected.add(r.id)}render();break}
 case 'ready':await action('ready',{ready:p.ready==='true'});break;
 case 'readQuiz':{const q=state?.clue?.question;if(q&&window.speechSynthesis&&window.SpeechSynthesisUtterance){window.speechSynthesis.cancel();const u=new window.SpeechSynthesisUtterance(q.prompt+' Choices: '+q.choices.join('. '));u.lang='en-GB';window.speechSynthesis.speak(u)}break}
 case 'bankSetup':captureSettings();bankReturn='create';screen='bank';draft={photo:null,hints:['',''],room:''};bankEditing=null;await refreshBank();break;
 case 'backSetup':screen='create';bankSelected=new Set(bank.filter(r=>bankSelected.has(r.id)).map(r=>r.id));if(!bankSelected.size)bankSelected=new Set(bank.slice(0,12).map(r=>r.id));render();break;
 case 'bank':bankReturn='menu';screen='bank';folderChecked.clear();folderFilter='';draft={photo:null,hints:['',''],room:''};bankEditing=null;await refreshBank();break;
 case 'recoverBank':{busy=true;toggleBusy();let recovered=0,unavailable=0;try{for(const s of Object.values(sessions).filter(s=>s.role==='host'&&!s.pending)){try{const v=await request('read',{},s);await importRoom(s,v);recovered++}catch{unavailable++}}message='Recovered photos from '+recovered+' room(s).'+(unavailable?' '+unavailable+' room(s) could not be accessed.':'');await refreshBank()}finally{busy=false;toggleBusy()}break}
 case 'suggestRiddle':{const r=roomRiddle(draft.room);if(r){draft.hints[0]=r;render()}else showError(Error('Write your own riddle for this room.'));break}
 case 'saveBank':if(draft.photo){try{const r=await saveBank(draft.photo,draftHints(),draft.room);if(bankEditing&&bankEditing!==r.id){const collections=get('family-photo-collections-v1',{});for(const k of Object.keys(collections))collections[k]=collections[k].map(id=>id===bankEditing?r.id:id);try{localStorage.setItem('family-photo-collections-v1',JSON.stringify(collections))}catch{}if(bankSelected.delete(bankEditing))bankSelected.add(r.id);await FamilyPhotoBank.remove(bankEditing)}if(folderFilter){const f=folders();if(Object.hasOwn(f,folderFilter)){f[folderFilter]=[...new Set([...f[folderFilter],r.id])];saveFolders(f)}}bankEditing=null;draft={photo:null,hints:['',''],room:''};await refreshBank()}catch(e){showError(e)}}break;
 case 'cancelBankEdit':bankEditing=null;draft={photo:null,hints:['',''],room:''};render();break;
 case 'editBank':{const r=bank.find(r=>r.id===p.id);if(r){bankEditing=r.id;draft={photo:r.photo,hints:[r.hints[0]||'',r.room||'',r.hints[2]||''],room:r.room||''};render();window.scrollTo(0,0)}break}
 case 'deleteBank':if(confirm('Permanently delete this photo from the memory bank?'))try{await FamilyPhotoBank.remove(p.id);const f=folders();for(const k of Object.keys(f))f[k]=f[k].filter(id=>id!==p.id);saveFolders(f);bankSelected.delete(p.id);folderChecked.delete(p.id);await refreshBank()}catch(e){showError(e)}break;
 case 'takeClue':{const input=document.getElementById('clueFile');if(input){input.value='';input.click()}break}
 case 'toggleSwapBank':swapBankOpen=!swapBankOpen;if(!swapBankOpen)bankSelected.clear();else await refreshBank(false);render();break;
 case 'addSelected':await addSelected();if(state?.mode==='swap'&&bankCapacity()===0){swapBankOpen=false;bankSelected.clear();render()}break;
 case 'scanner':await openScanner(p.clue);break;
 case 'joinForm':screen='join';joinName=defaultName();render();break;
 case 'menu':clearRoom();break;
 case 'forget':forget(p.code);render();break;
 case 'recentDelete':if(confirm('Close this game and reset its scores? The invitation will stop working, but your original photos and hints will be kept.')){const ss=sessions[p.code];if(ss)await closeHosted([ss])}break;
 case 'resume':if(sessions[p.code])await resumeSession(sessions[p.code]);break;
 case 'create':captureSettings();if(setup.mode==='swap'){const name=defaultName()||prompt('Your player name','Host');if(!name)return;const ss={code:newCode(),token:hex(32),role:'host',pending:'create',setup:{...setup,name,avatar:avatarCode()}};saveSession(ss);await connect(ss,'create',ss.setup);break}if(Object.entries({minutes:[0,90],base:[1,30],hintCost:[1,10],wrongCost:[0,5],bonus:[0,10],playerLimit:[1,10]}).some(([k,[min,max]])=>!Number.isInteger(setup[k])||setup[k]<min||setup[k]>max)){showError(Error('Check the points and timer settings.'));return}
  {const chosen=bank.filter(r=>bankSelected.has(r.id));if(chosen.some(r=>!r.room)){showError(Error('Edit the selected older photos in the memory bank to choose their room and riddle first. Your photos are kept.'));break}if(chosen.length<1||chosen.length>12){showError(Error('Choose 1–12 photographs first.'));break}const s={code:newCode(),token:hex(32),role:'host',pending:'prepare',setup:{...setup,collection:setup.collection?setup.collection.slice(0,18)+' · '+chosen.map(r=>r.id.slice(0,4)).sort().join('-'):''},selected:chosen.map(r=>r.id)};saveSession(s);await prepareGame(s);break}
 case 'join':{const code=normalizeJoin(joinCode),name=joinName.trim();if(code.length!==10||!name){showError(Error('Enter a valid six-character game code (or older ten-character code) and name.'));return}if(sessions[code]&&!sessions[code].pending)await connect(sessions[code]);else {const s=sessions[code]||{code,token:hex(32),role:'player',pending:'join'};s.name=name;saveSession(s);await connect(s,'join',{name,avatar:avatarCode()})}break}
 case 'share':case 'copy':try{if(a==='share'&&navigator.share){await navigator.share({title:state.title,text:'Join our Mystery Photo Hunt',url:shareUrl()})}else if(navigator.clipboard){await navigator.clipboard.writeText(shareUrl());message='Invitation copied.';render()}else prompt('Copy invitation',shareUrl())}catch(error){if(error.name!=='AbortError')prompt('Copy invitation',shareUrl())}break;
 case 'add':if(draft.photo){try{const r=await saveBank(draft.photo,draftHints(),draft.room);await action('add',{photo:r.photo,hints:r.hints,room:r.room,bankId:r.id},()=>{draft={photo:null,hints:['',''],room:''};swapBankOpen=false;bankSelected.clear()})}catch(e){showError(e)}}break;
 case 'remove':if(confirm('Remove this mystery photograph?'))await action('remove',{clue:p.clue});break;
 case 'kick':if(confirm('Remove this player from the waiting room?'))await action('kick',{player:p.player});break;
 case 'start':await action('start');window.scrollTo(0,0);break;
 case 'answerQuiz':await action('answer',{clue:p.clue,choice:Number(p.choice),...(p.question!==undefined?{questionIndex:Number(p.question)}:{})});break;
 case 'hint':if(state.hintCost===0||confirm('Reveal a hint for −'+state.hintCost+' points?'))await action('hint',{clue:p.clue,revealed:Number(p.revealed)});break;
 case 'submit':if(proof.photo&&proof.clue===p.clue)await action('submit',{clue:p.clue,photo:proof.photo},()=>{proof={photo:null,clue:null}});break;
 case 'skip':if(confirm(state.rules===2?(state.penalties===false?'Skip photo? You can revisit it after the route.':'Skip photo for −1 point? You can revisit it after the route.'):'Skip this photograph? Any hint or rejection deductions will remain.'))await action('skip',{clue:p.clue});break;
 case 'skipQuiz':await action('skipQuiz',{clue:p.clue});break;
 case 'revisit':await action('revisit',{clue:p.clue});break;
 case 'finishPlayer':await action('finish');break;
 case 'saveCollection':{captureSettings();const name=setup.collection.trim();if(!name){showError(Error('Enter a collection name first.'));break}const list=folders();list[name]=[...bankSelected];try{localStorage.setItem('family-photo-collections-v1',JSON.stringify(list));message='Collection saved.';render()}catch(e){showError(e)}break}
 case 'zoomPhoto':{try{const data=await loadPhoto(p.id);const d=document.createElement('dialog');d.className='photo-scanner photo-zoom';d.innerHTML='<img alt="Enlarged photo" src="'+esc(data)+'"><button type="button">Close</button>';document.body.append(d);d.querySelector('button').onclick=()=>d.close();d.addEventListener('close',()=>d.remove());d.showModal()}catch(e){showError(e)}break}
 case 'judge':if(p.accept==='false'&&!confirm('Reject this photograph and deduct '+state.wrongCost+' point(s)?'))return;await action('judge',{player:p.player,clue:p.clue,submission:p.submission,accept:p.accept==='true'});break;
 case 'pause':await action('pause');break;
 case 'resumePlay':await action('resume');break;
 case 'notice':await action('notice',{text:notice},()=>noticeDirty=false);break;
 case 'clearNotice':await action('notice',{text:''},()=>noticeDirty=false);break;
 case 'advance':if(state.roundReady||confirm('Move on and skip this photograph for players still searching or answering the quiz?'))await action('advance',{force:!state.roundReady});break;
 case 'finish':if(confirm('Finish the game and announce the results?'))await action('finish');break;
 case 'delete':if(confirm('Close the game and reset its scores? The invitation will stop working. Your original photos and hints will be kept.'))await closeHosted([session]);break;
 }
});
async function poll(){
 if(busy||polling||pendingImage||document.hidden||!session||!state||!navigator.onLine)return;
 if(document.activeElement?.matches('input[type=file]')||(state.phase==='lobby'&&document.activeElement?.matches('input,textarea,select')))return;
 const s=session,ver=epoch;polling=true;
 try{const v=await request('read',{},s);if(epoch===ver&&session?.code===s.code&&!busy){setState(v);if(message==='Connection interrupted — retrying…'){message='';render()}}}
 catch(e){if(epoch===ver&&session?.code===s.code&&!busy){if(e.status===404||e.status===403){if(e.status===404)forget(s.code);clearRoom();message=e.status===404?'This game is closed or expired. Ask the Quizmaster for a new invitation.':e.message;render()}else if(message!=='Connection interrupted — retrying…'){message='Connection interrupted — retrying…';render()}}}
 finally{polling=false}
}
window.addEventListener('online',()=>{render();poll()});window.addEventListener('offline',render);document.addEventListener('visibilitychange',poll);
setInterval(poll,3000);setInterval(updateClock,300);setInterval(autoReview,2500);refreshBank();
try{const name=localStorage.getItem('family-collection-name-v1');if(name)document.getElementById('familyLabel').textContent=name.toUpperCase()}catch{}
const incoming=normalizeJoin(new URL(location.href).searchParams.get('room')||'');
if(incoming.length===10){if(sessions[incoming])resumeSession(sessions[incoming]);else{screen='join';joinCode=displayCode(incoming);joinName=defaultName();render()}}else render();
if('serviceWorker' in navigator)navigator.serviceWorker.register('sw.js').catch(()=>{});
})();
