'use strict';
(()=>{try{const state=JSON.parse(localStorage.getItem('family-tournament-v1'));if(state?.stage!=='playing')return;const f=document.querySelector('footer');if(f){const a=document.createElement('a');a.href='tournament.html';a.textContent=' Return to Family Tournament 🏆';a.style.cssText='display:block;margin:12px auto;padding:10px 14px;width:max-content;max-width:100%;border:1px solid #cbd8cc;border-radius:9px;font-weight:750;color:#173b30;background:#f1f5ee;text-decoration:none';f.append(a)}
const from=new URL(location.href).searchParams.get('tournament');if(from===state.id){const home=document.querySelector('.quiz-back,.photo-home');if(home){home.href='tournament.html';home.textContent='Tournament'}}
}catch{}})();
