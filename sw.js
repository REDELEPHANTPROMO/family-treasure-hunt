'use strict';
// A complete, versioned app shell: a new worker only becomes active after all
// assets have downloaded and the previous version's tabs have closed.
const CACHE='sharpe-hunt-v3.35';
const FILES=['./','./index.html','./style.css?v=18','./hunt-rooms.js?v=2','./app.js?v=31','./puzzles.js?v=3','./qr.js','./avatar.js?v=6','./sounds.js?v=1','./celebrate.js?v=2','./live.js?v=12','./install.js?v=2','./manifest.webmanifest?v=3','./family-games-puzzle-192.png','./family-games-puzzle-512.png','./classic.html','./classic.css?v=5','./classic-engine.js?v=3','./classic.js?v=6','./speed.html','./bots.js?v=2','./speed.js?v=8','./quiz.html','./quiz.css?v=4','./quiz-bank.js?v=3','./quiz.js?v=12','./photo-hunt.html','./photo-hunt-v314.html','./photo-hunt-v315.html','./photo-hunt-v330.html','./photo-hunt.css?v=6','./photo-hunt.js?v=10','./photo-bank.js?v=3','./photo-match.js?v=2','./elf-hunt.html','./ghost-finder.html','./woman-in-white.webp','./woman-in-white-face.webp','./woman-in-white-scream.mp3','./decoy-figures.webp','./decoy-faces.webp','./ghost-whispers.mp3','./decoy-scream.mp3','./tournament.html','./tournament.css?v=1','./tournament.js?v=1','./tournament-link.js?v=1'];
const absolute=p=>new URL(p,self.registration.scope).href;
const assets=new Set(FILES.map(absolute));
const pages=new Set(['./','./index.html','./quiz.html','./speed.html','./classic.html','./photo-hunt.html','./photo-hunt-v314.html','./photo-hunt-v315.html','./photo-hunt-v330.html','./elf-hunt.html','./ghost-finder.html','./tournament.html'].map(absolute));
self.addEventListener('install',event=>event.waitUntil((async()=>{
 const cache=await caches.open(CACHE);
 await cache.addAll(FILES.map(p=>new Request(absolute(p),{cache:'reload'})));
})()));
self.addEventListener('activate',event=>event.waitUntil((async()=>{
 for(const key of await caches.keys())if(key.startsWith('sharpe-hunt-')&&key!==CACHE)await caches.delete(key);
 await self.clients.claim();
})()));
self.addEventListener('message',event=>{
 if(event.data!=='offline-status'||!event.ports[0])return;
 event.waitUntil((async()=>{
  try{const cache=await caches.open(CACHE);const files=await Promise.all(FILES.map(p=>cache.match(absolute(p))));event.ports[0].postMessage({ready:files.every(Boolean),version:CACHE})}
  catch{event.ports[0].postMessage({ready:false})}
 })());
});
self.addEventListener('fetch',event=>{
 if(event.request.method!=='GET')return;
 const url=new URL(event.request.url);
 if(url.origin!==self.location.origin)return;
 // Ignore invitation/query parameters for the static HTML only, never cache
 // server responses, and never replace an unknown route with the homepage.
 if(event.request.mode==='navigate'){url.search='';url.hash='';if(!pages.has(url.href))return}
 else if(!assets.has(url.href))return;
 event.respondWith((async()=>{
  const cache=await caches.open(CACHE);
  const cached=await cache.match(url.href);
  if(cached)return cached;
  try{const response=await fetch(event.request);if(response.ok)await cache.put(url.href,response.clone());return response}
  catch{return new Response('This app file is not available offline. Connect once to finish downloading the game.',{status:503})}
 })());
});







