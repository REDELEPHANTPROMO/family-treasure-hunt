'use strict';
/* Private, persistent photo bank. A game can expire without deleting this bank. */
window.FamilyPhotoBank=(()=>{
 const name='family-photo-bank-v1',store='photos',max=100;let opening;
 function db(){if(!opening)opening=new Promise((resolve,reject)=>{if(!window.indexedDB)return reject(Error('This browser does not support photo storage.'));const r=indexedDB.open(name,1);r.onupgradeneeded=()=>{if(!r.result.objectStoreNames.contains(store))r.result.createObjectStore(store,{keyPath:'id'})};r.onsuccess=()=>resolve(r.result);r.onerror=()=>reject(Error('Could not open the photo bank.'));r.onblocked=()=>reject(Error('Close another Family Games tab and retry.'))});return opening}
 async function tx(mode,fn){const d=await db();return new Promise((resolve,reject)=>{const t=d.transaction(store,mode),s=t.objectStore(store);let value;try{fn(s,v=>value=v,t)}catch(e){t.abort();reject(e)}t.oncomplete=()=>resolve(value);t.onerror=()=>reject(t.error||Error('Photo bank storage failed'));t.onabort=()=>reject(t.error||Error('Photo bank storage failed'))})}
 const clean=h=>Array.isArray(h)?h.slice(0,3).map(x=>String(x||'').trim().slice(0,180)).filter(Boolean):[];
 async function idOf(photo,hints){const b=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(photo+'\n'+JSON.stringify(clean(hints))));return Array.from(new Uint8Array(b),v=>v.toString(16).padStart(2,'0')).join('')}
 const list=()=>tx('readonly',(s,done)=>{const q=s.getAll();q.onsuccess=()=>done(q.result.sort((a,b)=>b.created-a.created))});
 async function save(photo,hints,room=null,hintLayout=null){if(typeof photo!=='string'||!photo.startsWith('data:image/jpeg;base64,')||photo.length>95000)throw Error('Invalid saved photograph');const id=await idOf(photo,hints),record={id,photo,hints:clean(hints),room:room||null,hintLayout:hintLayout===2?2:null,created:Date.now()};return tx('readwrite',(s,done,t)=>{const q=s.get(id);q.onsuccess=()=>{if(q.result){if((room&&!q.result.room)||(hintLayout===2&&q.result.hintLayout!==2)){const updated={...q.result,room:room||q.result.room,hintLayout:hintLayout===2?2:q.result.hintLayout};const put=s.put(updated);put.onsuccess=()=>done(updated)}else done(q.result);return}const c=s.count();c.onsuccess=()=>{if(c.result>=max){t.abort();return}const put=s.put(record);put.onsuccess=()=>done(record)}}}).catch(e=>{throw Error('Could not save the photo. The bank may be full (maximum 100) or device storage may be unavailable. '+e.message)})}
 const remove=id=>tx('readwrite',(s,done)=>{const q=s.delete(id);q.onsuccess=()=>done(true)});
 function persist(){try{navigator.storage?.persist?.().catch(()=>{})}catch{}}
 return {list,save,remove,idOf,persist,max};
})();
