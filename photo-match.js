'use strict';
// Conservative local visual matching. Only near-aligned, textured photographs
// are approved automatically; low-confidence pairs are never rejected.
window.FamilyPhotoMatch=(()=>{
 const n=48;
 async function pixels(src){const im=await new Promise((ok,no)=>{const a=new Image();a.onload=()=>ok(a);a.onerror=()=>no(Error('Cannot load photo'));a.src=src});const c=document.createElement('canvas');c.width=c.height=n;const x=c.getContext('2d',{willReadFrequently:true});x.drawImage(im,0,0,n,n);return x.getImageData(0,0,n,n).data}
 function luminance(p,i){return .299*p[i]+.587*p[i+1]+.114*p[i+2]}
 function assess(a,b){
  let best={confidence:0,approved:false};
  // Camera guide makes close registration possible. Search tiny translations only.
  for(let dy=-2;dy<=2;dy++)for(let dx=-2;dx<=2;dx++){
   let A=0,B=0,AA=0,BB=0,AB=0,err=0,gradA=0,gradB=0,gradAB=0,count=0;
   for(let y=3;y<n-3;y++)for(let x=3;x<n-3;x++){
    const i=(y*n+x)*4,j=((y+dy)*n+x+dx)*4,L=luminance(a,i),R=luminance(b,j);
    const ag=luminance(a,i+4)-luminance(a,i-4),bg=luminance(b,j+4)-luminance(b,j-4),av=luminance(a,i+n*4)-luminance(a,i-n*4),bv=luminance(b,j+n*4)-luminance(b,j-n*4);
    A+=L;B+=R;AA+=L*L;BB+=R*R;AB+=L*R;count++;
    gradA+=ag*ag+av*av;gradB+=bg*bg+bv*bv;gradAB+=ag*bg+av*bv;
    err+=(Math.abs(a[i]-b[j])+Math.abs(a[i+1]-b[j+1])+Math.abs(a[i+2]-b[j+2]))/3;
   }
   const va=AA-A*A/count,vb=BB-B*B/count,ncc=(AB-A*B/count)/Math.sqrt(Math.max(1,va*vb)),edge=gradAB/Math.sqrt(Math.max(1,gradA*gradB)),mae=err/count,texture=Math.sqrt(Math.min(va,vb)/count),detail=Math.sqrt(Math.min(gradA,gradB)/count);
   const confidence=Math.max(0,.55*ncc+.45*edge);
   const approved=texture>18&&detail>16&&ncc>.91&&edge>.83&&mae<25;
   if(approved||confidence>best.confidence){if(!best.approved||approved&&confidence>best.confidence)best={confidence,approved,ncc,edge,mae,texture,detail}}
  }return best;
 }
 async function match(a,b){return assess(await pixels(a),await pixels(b))}
 return {match,assess};
})();
