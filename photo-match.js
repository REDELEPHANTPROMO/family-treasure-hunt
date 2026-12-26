'use strict';
window.FamilyPhotoMatch=(()=>{
 const n=48;
 function sample(source){const c=document.createElement('canvas');c.width=c.height=n;const x=c.getContext('2d',{willReadFrequently:true});const w=source.videoWidth||source.naturalWidth||source.width,h=source.videoHeight||source.naturalHeight||source.height;const ratio=source._matchRatio||w/h;let sw=w,sh=h;if(w/h>ratio)sw=h*ratio;else sh=w/ratio;x.drawImage(source,(w-sw)/2,(h-sh)/2,sw,sh,0,0,n,n);return x.getImageData(0,0,n,n).data}
 async function pixels(src){const im=await new Promise((ok,no)=>{const a=new Image();a.onload=()=>ok(a);a.onerror=()=>no(Error('Cannot load photo'));a.src=src});return sample(im)}
 function features(p){const l=new Float32Array(n*n),u=new Float32Array(n*n),v=new Float32Array(n*n);for(let i=0;i<l.length;i++){let r=p[i*4],g=p[i*4+1],b=p[i*4+2],d=r+g+b+35;l[i]=.299*r+.587*g+.114*b;u[i]=(r-g)/d;v[i]=(b-g)/d}return {l,u,v}}
 function assess(a,b){a=features(a);b=features(b);let best={confidence:0,approved:false,level:'red'};
 for(const scale of [.85,1,1.15])for(let dy=-4;dy<=4;dy+=2)for(let dx=-4;dx<=4;dx+=2){
 let A=0,B=0,AA=0,BB=0,AB=0,ga=0,gb=0,gab=0,colour=0,count=0;
 for(let y=8;y<n-8;y+=2)for(let x=8;x<n-8;x+=2){
 const X=Math.round((x-24)*scale+24+dx),Y=Math.round((y-24)*scale+24+dy),i=y*n+x,j=Y*n+X;
 const L=a.l[i],R=b.l[j],ax=a.l[i+1]-a.l[i-1],ay=a.l[i+n]-a.l[i-n],bx=b.l[j+1]-b.l[j-1],by=b.l[j+n]-b.l[j-n];
 A+=L;B+=R;AA+=L*L;BB+=R*R;AB+=L*R;ga+=ax*ax+ay*ay;gb+=bx*bx+by*by;gab+=ax*bx+ay*by;colour+=Math.abs(a.u[i]-b.u[j])+Math.abs(a.v[i]-b.v[j]);count++;
 }
 const va=AA-A*A/count,vb=BB-B*B/count,ncc=(AB-A*B/count)/Math.sqrt(Math.max(1,va*vb)),edge=gab/Math.sqrt(Math.max(1,ga*gb)),texture=Math.sqrt(Math.max(0,Math.min(va,vb)/count)),detail=Math.sqrt(Math.min(ga,gb)/count),chroma=colour/count;
 const confidence=Math.max(0,.55*ncc+.35*edge+.1*Math.max(0,1-4*chroma));
 const approved=texture>20&&detail>14&&ncc>.92&&edge>.84&&chroma<.095;
 if(approved&&!best.approved||approved===best.approved&&confidence>best.confidence)best={confidence,approved,ncc,edge,texture,detail,chroma,level:approved?'green':confidence>.55&&texture>10?'amber':'red'};
 }return best}
 async function match(a,b){return assess(await pixels(a),await pixels(b))}
 return {match,assess,pixels,sample};
})();
