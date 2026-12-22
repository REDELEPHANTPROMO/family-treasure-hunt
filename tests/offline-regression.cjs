'use strict';
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict'),{webcrypto}=require('node:crypto');
const source=f=>fs.readFileSync(f,'utf8');
(async()=>{
 // Exercise actual service worker with simulated CacheStorage and network.
 const data=new Map(),handlers={},scope='https://example.test/family/';
 const cache={async addAll(reqs){for(const r of reqs){assert.equal(r.cache,'reload');const p=new URL(r.url).pathname.split('/').pop();assert.ok(!p||fs.existsSync(p),p);data.set(r.url,new Response(p||'home'))}},async match(url){return data.get(url)?.clone()},async put(url,res){data.set(url,res)}};
 const caches={async open(){return cache},async keys(){return ['sharpe-hunt-v3.0','sharpe-hunt-v3.1','other-app']},async delete(key){assert.ok(['sharpe-hunt-v3.0','sharpe-hunt-v3.1'].includes(key))}};
 const self={registration:{scope},location:new URL(scope),clients:{async claim(){}},addEventListener(n,fn){handlers[n]=fn}};
 let fetches=0;
 vm.runInNewContext(source('sw.js'),{self,caches,Request,Response,URL,fetch:async()=>{fetches++;throw Error('offline')}});
 const lifecycle=async name=>{let promise;handlers[name]({waitUntil(p){promise=p}});await promise};
 await lifecycle('install');await lifecycle('activate');
 let result;handlers.message({data:'offline-status',ports:[{postMessage(r){result=r}}],waitUntil(p){this.promise=p}});await new Promise(r=>setImmediate(r));assert.equal(result.ready,true);
 async function get(path,mode='navigate',method='GET'){let response;handlers.fetch({request:{method,url:new URL(path,scope).href,mode},respondWith(p){response=p}});return response&&await response}
 for(const path of ['?menu=1','quiz.html?quiz=token','speed.html?mode=practice','speed.html?mode=gamble','speed.html?mode=bingo','speed.html?mode=survival','classic.html?game=chess'])assert.equal((await get(path)).status,200);
 for(const path of ['quiz-bank.js?v=3','avatar.js?v=5','sounds.js?v=1','celebrate.js?v=2','live.js?v=11','quiz.js?v=11','bots.js?v=2','speed.js?v=8','classic.js?v=2','classic-engine.js?v=1','classic.css?v=1','app.js?v=22'])assert.equal((await get(path,'cors')).status,200);
 assert.equal(await get('missing.html'),undefined);assert.equal(await get('https://x.supabase.co/functions/v1/family-session','cors','POST'),undefined);assert.equal(fetches,0);
 // Execute real question engine (DOM portion skipped by absent quizApp).
 const ctx={window:{},document:{getElementById:()=>null},TextEncoder,TextDecoder,btoa,atob};vm.createContext(ctx);
 for(const name of ['puzzles.js','quiz-bank.js','quiz.js']){vm.runInContext(source(name),ctx);Object.assign(ctx,ctx.window)}
 const E=ctx.QuizEngine;const conf={category:'Mixed',difficulty:'mixed',length:10,series:'test',round:1};
 const first=E.chooseFresh(conf),next=E.chooseFresh({...conf,round:2},first.map(q=>q.id));
 assert.equal(new Set([...first,...next].map(q=>E.fact(q.id))).size,20);
 const pool=E.freshPool(conf),almost=pool.slice(0,-2).map(q=>q.id);
 const boundary=E.chooseFresh(conf,almost);assert.equal(boundary[0].id===boundary[1].id,false);
 assert(boundary.slice(0,2).every(q=>!almost.includes(q.id)));assert.equal(new Set(boundary.map(q=>q.id)).size,10);
 // Real live module, existing signed-in account and offline queue.
 const token='a'.repeat(64),other='b'.repeat(64),key='sharpe-family-quiz-v1-seen-'+token.slice(0,16);
 const store=new Map(),localStorage={getItem:k=>store.get(k)||null,setItem:(k,v)=>store.set(k,v),removeItem:k=>store.delete(k)};
 const put=(k,v)=>localStorage.setItem(k,JSON.stringify(v)),read=k=>JSON.parse(localStorage.getItem(k));
 put('family-profile-v1',{token,name:'Tester'});put(key,{seen:['p1','p2'],dates:{p1:10,p2:20},cycles:{'Science|mixed|all':5},recent:['p2','p1'],pending:[{id:'p1',category:'Mixed',difficulty:'mixed',event:'one'},{id:'p2',category:'Mixed',difficulty:'mixed',event:'two'}]});
 put('family-profile-pending',[{token,kind:'quiz',gameId:'q-1',points:2},{token:other,kind:'quiz',gameId:'other',points:1}]);
 const navigator={onLine:false},calls=[];let rejectOnce=true;
 const fakeFetch=async(url,req)=>{const body=JSON.parse(req.body);calls.push(body);
  if(body.action==='question_mark'&&rejectOnce){rejectOnce=false;throw Error('lost response')}
  return {ok:true,json:async()=>body.action==='questions_seen'?{seen:['p1','p3'],dates:{p1:11,p3:30},cycles:{'Sport|mixed|all':7},recent:['p3']}:{}}
 };
 const liveContext={window:{},location:new URL(scope+'quiz.html'),localStorage,navigator,URL,crypto:webcrypto,fetch:fakeFetch,AbortController,setTimeout,clearTimeout,Date,Promise};
 vm.runInNewContext(source('live.js'),liveContext);
 const live=liveContext.window.FamilyLive;
 await live.syncQuestions();assert.equal(calls.length,0);
 navigator.onLine=true;await live.syncQuestions();assert.equal(read(key).pending.length,2);
 await live.syncQuestions();assert.equal(read(key).pending.length,0);
 assert.equal(calls[0].event,calls[1].event);assert.deepEqual(new Set(read(key).seen),new Set(['p1','p2','p3']));
 assert.equal(read(key).dates.p2,20);assert.equal(read(key).cycles['Science|mixed|all'],5);
 assert.equal(read(key).cycles['Sport|mixed|all'],7);
 live.archive({gameId:'q-2',points:3,seconds:10});await new Promise(r=>setImmediate(r));
 assert.deepEqual(read('family-profile-pending').map(x=>x.gameId),['other']);assert(calls.every(c=>c.token===token));
 console.log('PASS: cache install and offline requests, versioned assets, unique question selection and recycle boundary, offline queue, retry with stable event, merge and profile isolation.');
})().catch(e=>{console.error(e);process.exitCode=1});

