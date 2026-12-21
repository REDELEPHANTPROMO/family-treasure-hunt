'use strict';
(() => {
 let deferredInstall = null;
 let installed = window.matchMedia('(display-mode: standalone)').matches || navigator.standalone === true;
 function update() {
   const b=document.getElementById('installGame');
   if(b)b.hidden=installed;
 }
 window.addEventListener('beforeinstallprompt',e=>{e.preventDefault();deferredInstall=e;update()});
 window.addEventListener('appinstalled',()=>{installed=true;deferredInstall=null;update()});
 document.addEventListener('click',async e=>{
   if(!e.target.closest('#installGame'))return;
   if(deferredInstall){
     const prompt=deferredInstall;deferredInstall=null;
     try{
       await prompt.prompt();
       const choice=await prompt.userChoice;
       if(choice.outcome==='accepted'){installed=true;update()}
     }catch{showHelp()}
   }else showHelp();
 });
 function showHelp(){
   const dialog=document.getElementById('installDialog');
   if(dialog?.showModal)dialog.showModal();
 }
 document.getElementById('closeInstall')?.addEventListener('click',()=>document.getElementById('installDialog').close());
 const app=document.getElementById('app');
 if(app){new MutationObserver(update).observe(app,{childList:true});update()}
 if('serviceWorker' in navigator)window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(err=>console.warn('Offline setup unavailable',err)));
})();
