'use strict';
const CACHE='sharpe-hunt-v2.9';
const FILES=['./','./index.html','./style.css?v=13','./app.js?v=19','./puzzles.js?v=3','./qr.js','./celebrate.js?v=1','./live.js?v=6','./install.js?v=1','./manifest.webmanifest','./icon-192.png','./icon-512.png','./speed.html','./speed.js?v=3','./quiz.html','./quiz.css?v=3','./quiz-bank.js?v=2','./quiz.js?v=8'];
self.addEventListener('install',event=>event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(FILES))));
self.addEventListener('activate',event=>event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key.startsWith('sharpe-hunt-')&&key!==CACHE).map(key=>caches.delete(key)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',event=>{
 if(event.request.method!=='GET')return;
 const url=new URL(event.request.url);
 if(url.origin!==self.location.origin || !url.pathname.startsWith(new URL(self.registration.scope).pathname))return;
 event.respondWith(fetch(event.request).then(response=>{
   if(response.ok){const clone=response.clone();event.waitUntil(caches.open(CACHE).then(cache=>cache.put(event.request,clone)).catch(()=>{}))}
   return response;
 }).catch(async()=>{
   const cached=await caches.match(event.request);
   if(cached)return cached;
   if(event.request.mode==='navigate'){if(url.pathname.endsWith('/speed.html')){const speed=await caches.match('./speed.html');if(speed)return speed}if(url.pathname.endsWith('/quiz.html')){const quiz=await caches.match('./quiz.html');if(quiz)return quiz}const home=await caches.match('./');if(home)return home}
   return new Response('This resource is not available offline.',{status:503});
 }));
});




