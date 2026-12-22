'use strict';
// Original vector characters; compact versioned codes fit the existing profile API.
window.FamilyAvatar=(()=>{
 const fields=[
 ['Skin',['#f9d4ad','#eab083','#c9875b','#a86b48','#78482f','#59372a']],
 ['Hair style',['Sweep','Curly','Bob','Spikes','Bun','Bald','Side part','Long']],
 ['Hair colour',['#302a30','#614332','#ad713d','#eac16b','#d5792d','#d3d7da','#784b9e','#f39a36','#e5ad68']],
 ['Eyes',['#352a28','#426b8d','#428363','#66513a']],
 ['Face',['Round','Oval','Square']],
 ['Expression',['Smile','Grin','Cheeky']],
 ['Top',['Jacket','Hoodie','T-shirt','Striped']],
 ['Top colour',['#3976c8','#c34e66','#674db1','#288b78','#d89437','#384657','#eadb9c']],
 ['Trousers',['#35445f','#68696b','#345e69','#ab865a','#252735']],
 ['Eyewear',['None','Glasses','Sunglasses']],
 ['Facial hair',['Clean-shaven','Short beard','Stubble','Moustache','Goatee','Full beard']],
 ['Accessories',['None','Cap','Bow tie','Cap and bow tie']]
 ];
 const prefix='AV3:',defaultCode=prefix+'000000000000';
 const valid=v=>typeof v==='string'&&
  (/^AV3:[0-9]{12}$/.test(v)&&v.slice(4).split('').every((n,i)=>Number(n)<fields[i][1].length)||
   /^AV2:[0-9]{11}$/.test(v)&&v.slice(4).split('').every((n,i)=>Number(n)<(i===9?5:fields[i][1].length))||
   /^AV1:[0-9]{10}$/.test(v)&&v.slice(4).split('').every((n,i)=>Number(n)<(i===9?10:fields[i][1].length)));
 function decode(v){
  const a=(valid(v)?v:defaultCode).slice(4).split('').map(Number);
  if(a.length===10){const old=a[9];a[9]=old<=3?old:old===5?4:0;a.push(({4:1,6:2,7:3,8:4,9:5})[old]||0)}
  if(a.length===11){const old=a[9];a[9]=old<=2?old:0;a.push(old===3?1:old===4?2:0)}
  return a;
 }
 const encode=a=>prefix+a.join('');
 const guestKey='family-avatar-guest-v1';
 function guest(){try{return localStorage.getItem(guestKey)||defaultCode}catch{return defaultCode}}
 function saveGuest(v){if(valid(v))try{localStorage.setItem(guestKey,v)}catch{}}
 const svgNS='http://www.w3.org/2000/svg';
 function node(code,pose='idle'){
  const a=decode(code),skin=fields[0][1][a[0]],hair=fields[2][1][a[2]],eye=fields[3][1][a[3]],top=fields[7][1][a[7]],pants=fields[8][1][a[8]],face=a[4],acc=a[9],beard=a[10],extras=a[11];
  const s=document.createElementNS(svgNS,'svg');s.setAttribute('viewBox','0 0 140 200');s.setAttribute('aria-hidden','true');s.setAttribute('class','family-character pose-'+(['idle','walk','wave','jump','trophy','cheer','sad'].includes(pose)?pose:'idle'));
  const hairs=[
   '<path d="M37 52Q25 20 49 15Q80 1 105 25L106 48 91 28Q69 48 37 52Z"/>',
   '<path d="M37 53Q20 44 32 31Q23 16 46 19Q47 2 67 12Q88 1 98 20Q118 19 107 42L103 54 93 36Q66 44 40 36Z"/>',
   '<path d="M31 61Q21 14 69 12Q116 12 109 64L100 83 93 48Q65 46 51 31L42 70 31 83Z"/>',
   '<path d="M33 49 29 20 49 29 50 7 68 22 84 5 90 24 108 15 106 49 94 33 41 39Z"/>',
   '<circle cx="87" cy="13" r="15"/><path d="M34 53Q29 15 69 14Q109 12 105 51L95 32Q65 39 38 52Z"/>',
   '',
   '<path d="M32 49Q28 13 70 13Q104 13 108 48L94 30 76 37 72 22Q53 47 32 49Z"/>',
   '<path d="M31 50Q24 12 70 12Q115 9 111 56L117 98 94 98 96 40Q67 40 52 29L40 50 46 98 23 98Z"/>'
  ];
  const head=face===0?'M34 52Q34 24 70 24Q106 24 106 52V65Q101 91 70 94Q39 91 34 65Z':face===1?'M37 48Q42 22 70 22Q101 22 103 48L101 71Q95 98 70 98Q45 98 39 71Z':'M35 46Q38 23 70 23Q102 23 105 46L104 73Q101 91 85 94H55Q39 91 36 73Z';
  const mouth=a[5]===0?'M59 76Q70 86 81 76':a[5]===1?'M57 74Q70 93 83 74Z':'M59 79Q71 80 82 72';
  const topDetail=a[6]===0?'<path d="M70 101V145M57 100 70 116 83 100" stroke="#fff" opacity=".65" fill="none" stroke-width="2.5"/>':a[6]===1?'<path d="M51 100Q70 122 89 100M62 112V129M78 112V129" stroke="#fff" opacity=".7" fill="none" stroke-width="2.5"/>':a[6]===3?'<path d="M44 119H96M43 132H97" stroke="#fff" opacity=".45" stroke-width="6"/>':'<path d="M58 101Q70 112 82 101" stroke="#fff" fill="none" opacity=".6" stroke-width="3"/>';
  s.innerHTML='<ellipse class="av-shadow" cx="70" cy="192" rx="39" ry="5" fill="#172434" opacity=".18"/><g class="av-body" stroke="#263142" stroke-width="1.6" stroke-linejoin="round"><g class="av-leg av-leg-left"><path d="M47 140H69L65 181H47Z" fill="'+pants+'"/><path d="M46 178H65L66 190H37Q33 181 46 178Z" fill="#f3f1eb"/></g><g class="av-leg av-leg-right"><path d="M71 140H93L93 181H75Z" fill="'+pants+'"/><path d="M75 178H94Q107 181 103 190H74Z" fill="#f3f1eb"/></g><g class="av-arm av-arm-left"><path d="M45 103Q30 108 28 135L22 145Q18 155 28 158Q36 159 40 149L50 119Z" fill="'+skin+'"/><path d="M44 102Q31 104 27 121L43 128 53 110Z" fill="'+top+'"/></g><g class="av-arm av-arm-right"><path d="M95 103Q110 108 112 135L118 145Q122 155 112 158Q104 159 100 149L90 119Z" fill="'+skin+'"/><path d="M96 102Q109 104 113 121L97 128 87 110Z" fill="'+top+'"/></g><path d="M61 88H79V105H61Z" fill="'+skin+'"/><path d="M55 99Q70 107 85 99Q100 101 99 119L95 145Q70 151 45 145L41 119Q40 101 55 99Z" fill="'+top+'"/>'+topDetail+'<g class="av-head"><ellipse cx="32" cy="62" rx="7" ry="10" fill="'+skin+'"/><ellipse cx="108" cy="62" rx="7" ry="10" fill="'+skin+'"/><path d="'+head+'" fill="'+skin+'"/><path d="M40 72Q50 88 70 90" fill="none" stroke="#000" opacity=".08" stroke-width="5"/><g fill="'+hair+'" stroke="'+hair+'">'+hairs[a[1]]+'</g><path d="M45 53Q53 48 62 53M78 53Q87 48 95 53" fill="none" stroke="'+hair+'" stroke-width="2.8" stroke-linecap="round"/><g class="av-eyes" stroke="none"><ellipse cx="54" cy="60" rx="8" ry="9" fill="#fff"/><ellipse cx="86" cy="60" rx="8" ry="9" fill="#fff"/><circle cx="55" cy="61" r="4.5" fill="'+eye+'"/><circle cx="85" cy="61" r="4.5" fill="'+eye+'"/><circle cx="56" cy="59" r="1.5" fill="#fff"/><circle cx="86" cy="59" r="1.5" fill="#fff"/></g><path d="M68 62 65 69Q70 72 75 69" fill="none" opacity=".4" stroke="#704737" stroke-linecap="round"/><path d="'+mouth+'" stroke="#713d36" stroke-width="2.5" stroke-linecap="round" fill="'+(a[5]===1?'#fff':'none')+'"/>'+
  (acc===1||acc===2?'<g stroke="#253142" stroke-width="3" fill="'+(acc===2?'#253142':'none')+'"><rect x="42" y="51" width="24" height="18" rx="5"/><rect x="74" y="51" width="24" height="18" rx="5"/><path d="M66 57H74M42 57H34M98 57H106"/></g>':'')+((extras&1)?'<path d="M33 34Q33 8 72 9Q105 9 106 34Z" fill="'+top+'"/><path d="M58 34H118Q115 42 73 40Z" fill="'+top+'"/>':'')+((extras&2)?'<path d="M57 102 70 109 83 102V117L70 111 57 117Z" fill="#edb948"/>':'')+(beard===1?'<path d="M39 70Q48 94 70 96Q94 94 101 70L87 86Q70 91 53 86Z" fill="'+hair+'"/>':beard===2?'<g fill="'+hair+'" stroke="none" opacity=".65"><circle cx="44" cy="76" r="1.5"/><circle cx="48" cy="81" r="1.5"/><circle cx="53" cy="86" r="1.5"/><circle cx="61" cy="90" r="1.5"/><circle cx="70" cy="91" r="1.5"/><circle cx="79" cy="90" r="1.5"/><circle cx="87" cy="86" r="1.5"/><circle cx="92" cy="81" r="1.5"/><circle cx="96" cy="76" r="1.5"/></g>':beard===3?'<path d="M70 71Q64 66 52 74Q59 77 70 73Q81 77 88 74Q76 66 70 71Z" fill="'+hair+'" stroke="none"/>':beard===4?'<path d="M57 71Q70 65 83 71L79 74Q70 70 61 74ZM59 83Q70 87 81 83L79 95Q70 101 61 95Z" fill="'+hair+'" stroke="none"/>':beard===5?'<path d="M38 69Q43 83 57 83Q65 87 70 85Q75 87 83 83Q97 83 102 69L99 88Q96 103 70 108Q44 103 41 88Z" fill="'+hair+'" stroke="none"/><path d="M54 72Q64 65 70 71Q76 65 86 72L81 75 70 73 59 75Z" fill="'+hair+'" stroke="none"/>':'')+'</g>'+
  (pose==='trophy'?'<g class="av-cup" stroke="#a56a15" stroke-width="2"><path d="M49 112H91V127Q90 148 70 148Q50 147 49 127Z" fill="#ffce49"/><path d="M49 117H39V128Q40 139 54 139M91 117H101V128Q100 139 86 139" fill="none" stroke-width="5"/><path d="M70 148V158M59 159H81" stroke-width="6" stroke-linecap="round"/><path d="m70 118 3 7 8 1-6 5 2 8-7-4-7 4 2-8-6-5 8-1Z" fill="#fff3bb"/></g>':'')+'</g>';
  return s;
 }
 function editor(initial,onChange){
  let a=decode(initial);const root=document.createElement('section');root.className='character-editor';const preview=document.createElement('div');preview.className='character-preview';const grid=document.createElement('div');grid.className='character-controls';
  const refresh=(pose='wave')=>{preview.replaceChildren(node(encode(a),pose));onChange(encode(a))};
  const names={0:['Light peach','Peach','Warm tan','Medium brown','Deep brown','Dark brown'],2:['Black','Dark brown','Light brown','Blonde','Ginger (copper)','Grey','Purple','Bright orange','Light ginger'],3:['Dark brown','Blue','Green','Hazel'],7:['Blue','Pink','Purple','Teal','Gold','Charcoal','Cream'],8:['Navy','Grey','Dark teal','Tan','Black']};
  const controls=[0,1,2,3,4,5,10,6,7,8,9,11].map(i=>{const [label,options]=fields[i];
   if(i===11){
    const group=document.createElement('div');group.className='accessory-field';group.setAttribute('role','group');group.setAttribute('aria-label','Accessories');
    const heading=document.createElement('strong');heading.textContent='Accessories';const options=document.createElement('div');options.className='accessory-options';
    const buttons=[['Cap',1],['Bow tie',2]].map(([name,bit])=>{const b=document.createElement('button');b.type='button';b.className='accessory-toggle';b.textContent=name;b.onclick=()=>{a[11]^=bit;update();refresh()};options.append(b);return [b,bit]});
    function update(){buttons.forEach(([b,bit])=>b.setAttribute('aria-pressed',String(!!(a[11]&bit))))}
    group.append(heading,options);grid.append(group);update();return update;
   }
   if(names[i]){
    const group=document.createElement('div');group.className='colour-field';group.setAttribute('role','group');group.setAttribute('aria-label',label);
    const heading=document.createElement('strong');heading.textContent=label;const selected=document.createElement('span');selected.className='colour-name';
    const palette=document.createElement('div');palette.className='colour-palette';
    const buttons=options.map((colour,j)=>{const b=document.createElement('button');b.type='button';b.className='colour-swatch';b.style.backgroundColor=colour;b.title=names[i][j];b.setAttribute('aria-label',label+': '+names[i][j]);b.onclick=()=>{a[i]=j;update();refresh()};palette.append(b);return b});
    function update(){selected.textContent=names[i][a[i]];buttons.forEach((b,j)=>b.setAttribute('aria-pressed',String(j===a[i])))}
    group.append(heading,selected,palette);grid.append(group);update();return update;
   }
   const l=document.createElement('label');l.textContent=label;const sel=document.createElement('select');options.forEach((v,j)=>sel.add(new Option(v,String(j))));sel.value=a[i];sel.onchange=()=>{a[i]=Number(sel.value);refresh()};l.append(sel);grid.append(l);return ()=>{sel.value=a[i]};
  });
  const random=document.createElement('button');random.type='button';random.className='secondary';random.textContent='Randomise character';random.onclick=()=>{a=fields.map(f=>Math.floor(Math.random()*f[1].length));controls.forEach(update=>update());refresh('jump')};
  const demo=document.createElement('button');demo.type='button';demo.className='secondary';demo.textContent='Try walking animation';demo.onclick=()=>refresh('walk');root.append(preview,grid,random,demo);refresh();return root;
 }
 return {valid,node,editor,guest,saveGuest,defaultCode};
})();
