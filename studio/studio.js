'use strict';
const $=id=>document.getElementById(id);
const paths={
magnify:'M17.5 10.2a7.3 7.3 0 1 1-14.6 0 7.3 7.3 0 1 1 14.6 0M15.5 15.5l5.7 5.7M7.2 10.2h6m-3-3v6',
less:'M5 12h14',plus:'M5 12h14m-7-7v14',
pan:'M12 2v20M2 12h20M9 5l3-3 3 3M9 19l3 3 3-3M5 9l-3 3 3 3M19 9l3 3-3 3',
fit:'M3 9V5q0-2 2-2h4M15 3h4q2 0 2 2v4M21 15v4q0 2-2 2h-4M9 21H5q-2 0-2-2v-4M8 8h8v8H8Z',
fill:'M4 4l9 9M2 13l9-9 9 9-8 8q-1 1-2 0ZM5 13h13m3.5 3q-4 5 0 5t0-5',
pipette:'M15 9l4-5a2 2 0 1 1 3 3l-5 4m-6-5 7 7M13 8 4 17l-1 4 4-1 9-9',
walk:'M12 4a2 2 0 1 1 4 0 2 2 0 0 1-4 0ZM6 12l2-4 5-1 3 5h4m-7-5-2 7 4 2 1 6M10 15l-2 4-4 2',
jump:'M10 5a2 2 0 1 0 4 0 2 2 0 1 0-4 0M3 3l5 6h8l5-6m-9 6v6l-6 4m6-4 6 4M3 22h4m10 0h4',
flip:'M20 19q4-8-1-13T6 4q-6 5-2 13m4-2 6 3 2-5-6-2-2 4m2-4 4-4m-6 8-3 6m10-1a2 2 0 1 0 4 0 2 2 0 1 0-4 0',
person:'M10 4a2 2 0 1 0 4 0 2 2 0 0 0-4 0M3 7q9 4 18 0M12 10v5l-5 6m5-6 5 6M3 6v2m18-2v2M6 21h2m8 0h2',
hand:'M7 20l-5-8q0-3 3-1l3 3-3-9q1-2 3-1l3 7-1-8q1-2 3-1l1 9 1-7q2-2 3 0l-1 8 2-4q2-1 3 1l-2 9q-4 7-13 2Z',
dance:'M9 17V6l11-3v12M9 9l11-3M9 17a3 2.5-20 1 1-6 2 3 2.5-20 1 1 6-2m11-2a3 2.5-20 1 1-6 2 3 2.5-20 1 1 6-2',

folder:'M3 18V6a2 2 0 0 1 2-2h5l3 3h7a1 1 0 0 1 1 1v3M3 19l2-8h17l-2 8q0 1-2 1H5q-2 0-2-1Z',
dice:'M6 3h12q3 0 3 3v12q0 3-3 3H6q-3 0-3-3V6q0-3 3-3ZM8 7.7v.6m8 7.4v.6m-4-4.6v.6M16 7.7v.6m-8 7.4v.6',
pen:'M4 19l1-5L16 3q1-1 3 1l1 1q2 2 1 3L10 19l-6 1zm10-14 5 5M5 14l5 5',
eraser:'m4 17 4 4h12M13 21 22 11 14 3 3 14q-1 1 1 3m4-8 8 8',
undo:'M3 10h12a6 6 0 0 1 0 12h-3M9 4l-6 6 6 6',
redo:'M21 10H9a6 6 0 0 0 0 12h3M15 4l6 6-6 6',
save:'M4 3h12l5 5v12q0 1-1 1H4q-1 0-1-1V4q0-1 1-1ZM8 3v6h8V3M7 21v-8h10v8',
spark:'M10 3Q10 12 2 13q8 1 8 9 1-8 8-9-7-1-8-10Zm9-1v7m-3.5-3.5h7M20 17v5m-2.5-2.5h5',
newpage:'M5 3h10l5 5v12q0 1-1 1H5q-1 0-1-1V4q0-1 1-1ZM9 13h6m-3-3v6',
back:'M21 12H3M11 4l-8 8 8 8',
pause:'M6 4h4v16H6zm8 0h4v16h-4z',play:'M6 4v16l13-8z',
bounce:'M4 21q8 2 16 0M7 14q-2 4 5 4t5-4M5 4l-2-2m16 2 2-2M7 8a5 5 0 1 0 10 0A5 5 0 0 0 7 8Z',
wiggle:'M3 6q-4 6 0 12M21 6q4 6 0 12M8 5l8 2-2 12-8-2ZM10 10v1m3 0v1',
spin:'M20 10A8 8 0 1 0 18 18M16 10h5V5M9 12a3 3 0 1 0 6 0 3 3 0 0 0-6 0',
x:'M5 5l14 14M19 5 5 19',down:'M12 2v14m-6-6 6 6 6-6M3 17v4h18v-4',
bin:'M4 6h16M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7'};
function icon(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="'+(n==='dice'?2.6:1.9)+'" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="'+paths[n]+'"/></svg>'}
document.querySelectorAll('[data-icon]').forEach(b=>b.insertAdjacentHTML('afterbegin',icon(b.dataset.icon)));
const faces=[
'<path fill="#ffd258" d="M10 17Q1 11 6 4l10 9m17 4q9-5 5-13l-10 9"/><path fill="#b998ff" d="M5 27Q5 10 22 10t17 17q0 10-17 10T5 27Z"/><circle cx="22" cy="21" r="7" fill="white"/><circle cx="22" cy="21" r="2.4"/><path d="M18 31q4 4 8 0" fill="none"/>',
'<path fill="#ff9c60" d="M6 19 5 5l12 8q5-2 10 0L39 5l-1 14q6 14-16 18Q0 34 6 19Z"/><path fill="#fff3cd" stroke="none" d="M6 24q10-4 16 6 6-10 16-6Q37 33 22 36 7 33 6 24Z"/><path d="M14 20v3m16-3v3m-11 5 3 3 3-3Z"/>',
'<path d="M22 6v6"/><circle cx="22" cy="5" r="3" fill="#ff788f"/><rect x="3" y="17" width="38" height="12" rx="3" fill="#f9bc46"/><rect x="7" y="11" width="30" height="25" rx="6" fill="#69dbcf"/><rect x="11" y="17" width="22" height="11" rx="4"/><path d="M17 21v3m10-3v3" stroke="#fff"/><path d="M19 32h6"/>',
'<path fill="#ffd258" d="M13 17Q8 3 18 8l4-6 4 6q10-5 5 9"/><path fill="#83de91" d="M10 17Q1 9 2 17l8 9q0 11 13 11t12-11l7-9q1-8-8 0c-6-7-18-7-24 0Z"/><path d="M16 20v3m12-3v3"/><ellipse fill="#caf6b3" cx="22" cy="30" rx="11" ry="6"/><path d="M18 29v1m8-1v1"/>'
];
const prompts=[
['Draw a monster with enormous ears.','Draw a blob with one sleepy eye.','Draw a monster made of noodles.','Draw six eyes and one tiny tooth.','Draw a beast with socks for horns.','Draw a jelly monster on roller skates.'],
['Draw a penguin with giant feet.','Draw a cat in a raincoat.','Draw a whale with a tiny hat.','Draw a puppy with wings.','Draw a frog with a moustache.','Draw a puffin in a scarf.'],
['Draw a robot with a square head.','Draw a robot that makes pancakes.','Draw a robot with springy legs.','Draw a little robot with big hair.','Draw a robot made of fruit.','Draw a robot with a fish bowl head.'],
['Draw a dragon with butterfly wings.','Draw a cloud with three tails.','Draw a tiny troll in a big boot.','Draw a unicorn with fizzy hair.','Draw a wizard with a curly tail.','Draw a friendly star with a face.']
];
const pressed=(el,v)=>el.setAttribute('aria-pressed',String(v));
const choose=(el,n)=>Array.from($(el).children).forEach((b,i)=>pressed(b,i===n));
let theme=0,ideas=[0,0,0,0],lens=null;
function idea(i,advance=false){
 if(advance||i!==theme)lens?.fit();
 theme=i;if(advance)ideas[i]=(ideas[i]+1)%prompts[i].length;
 choose('themes',i);$('prompt').textContent=prompts[i][ideas[i]];
}
['Monsters','Animals','Robots','Fantasy'].forEach((name,i)=>{
 const b=document.createElement('button');b.className='theme';b.style.setProperty('--t',['#e9ddff','#ffddc3','#c6f5f1','#dbf7ce'][i]);
 b.innerHTML='<svg aria-hidden="true" viewBox="0 0 44 40" fill="#20244a" stroke="#20244a" stroke-width="2.1" stroke-linejoin="round" stroke-linecap="round">'+faces[i]+'</svg>'+name;
 b.onclick=()=>idea(i,theme===i);$('themes').append(b);
});
$('dice').onclick=()=>idea(theme,true);idea(0);
let notice;
function say(msg){clearTimeout(notice);$('note').hidden=false;$('note').textContent=msg;notice=setTimeout(()=>$('note').hidden=true,2600)}
const quick=['#000000','#803eff','#1264ec','#00b9c6','#26bd55','#ffe224','#ff8628','#ef2943','#ff76ba','#904a27','#ffc498','#ffffff'];
const titles=['Black','Purple','Blue','Turquoise','Green','Yellow','Orange','Red','Pink','Brown','Peach','White'];
const hex=v=>Math.round(v).toString(16).padStart(2,'0');
function tint(h,s,l){
 const k=n=>(n+h/30)%12;
 const a=s*Math.min(l,1-l);
 return '#'+[0,8,4].map(n=>hex(255*(l-a*Math.max(-1,Math.min(k(n)-3,9-k(n),1))))).join('')
}
const spectrum=['#000000','#232323','#424242','#595959','#707070','#8e8e8e','#ababab','#cccccc','#e6e6e6','#ffffff'];
for(const h of [354,24,49,84,130,168,196,221,270,317]){
 for(const l of [.16,.26,.34,.42,.49,.57,.65,.74,.82,.92])spectrum.push(tint(h,.89,l))
}
spectrum.push('#2a130d','#472115','#62321d','#874824','#a46442','#bd805b','#dba280','#efbf93','#ffdbbc','#ffecde');
let colour=quick[0],tool='pen',size=1;
function selectTool(t){
 if(lens)lens.moveMode(false);
 tool=t;
 for(const id of ['pen','fill','eraser','sample'])pressed($(id),t===id);
 $('paper').classList.toggle('bucket',t==='fill')
}
function paint(c){
 colour=c.toLowerCase();choose('colors',quick.indexOf(colour));choose('swatches',spectrum.indexOf(colour));
 pressed($('more'),!quick.includes(colour));$('picker').value=colour;
 $('rainbow').firstChild.style.background=colour;
 selectTool(tool==='fill'?'fill':'pen')
}
function swatch(parent,c,label){
 const b=document.createElement('button');b.className='sw';b.title=label;b.setAttribute('aria-label',label);
 b.style.setProperty('--c',c);const [r,g,bl]=c.slice(1).match(/../g).map(v=>parseInt(v,16));
 b.style.setProperty('--check',r*.28+g*.58+bl*.14>148?'#151529':'white');
 b.onclick=()=>{paint(c);if($('paintbox').open)$('paintbox').close()};
 $(parent).append(b)
}
quick.forEach((c,i)=>swatch('colors',c,titles[i]));
spectrum.forEach((c,i)=>swatch('swatches',c,i===0?'Black':i===9?'White':c));
$('more').onclick=()=>{$('picker').value=colour;$('paintbox').showModal()};
$('use').onclick=()=>{paint($('picker').value);$('paintbox').close()};
for(const id of ['pen','fill','eraser','sample'])$(id).onclick=()=>selectTool(id);
Array.from($('sizes').children).forEach((b,i)=>b.onclick=()=>{choose('sizes',i);size=i;if(tool!=='eraser')selectTool('pen')});
document.querySelectorAll('.cross').forEach(b=>b.onclick=()=>b.closest('dialog').close());
paint(colour);
const paper=$('paper'),show=$('show'),N=paper.width,ctx=paper.getContext('2d',{willReadFrequently:true}),stage=show.getContext('2d');
const base=document.createElement('canvas');base.width=base.height=N;
const bc=base.getContext('2d');
let historyList=[],cursor=0,current=null,dirty=false,blank=true,rect=null,view=false,motion=0,playing=false,frame=0,raf=null,prevTime=0,savedImage='',savedMotion=0;
function bounds(){
 const raw=ctx.getImageData(0,0,N,N).data;
 let left=N,top=N,right=-1,bottom=-1;
 for(let y=0,k=3;y<N;y++)for(let x=0;x<N;x++,k+=4)if(raw[k]){
   if(x<left)left=x;if(x>right)right=x;if(y<top)top=y;if(y>bottom)bottom=y;
 }
 return right<0?null:{x:left,y:top,w:right-left+1,h:bottom-top+1}
}
function sync(){
 document.body.classList.toggle('pageActive',baseModel!==null);
 $('nextPage').hidden=baseModel===null;
 lens.refresh();$('hint').hidden=!blank;$('undo').disabled=cursor===0;$('redo').disabled=cursor===historyList.length;
}
function ink(stroke,a,b){
 ctx.globalCompositeOperation=stroke.e?'destination-out':'source-over';
 ctx.strokeStyle=ctx.fillStyle=stroke.c;ctx.lineWidth=stroke.w;ctx.lineJoin=ctx.lineCap='round';
 ctx.beginPath();
 if(!b){ctx.arc(a.x,a.y,stroke.w/2,0,2*Math.PI);ctx.fill()}
 else{ctx.moveTo(a.x,a.y);ctx.lineTo(b.x,b.y);ctx.stroke()}
}
let model=null,tints={},baseModel=null,baseTints={};
let pins=null,mix=[1,1,0,0,1],tuning=false,render=null,savedSet='';
const moves=['Bounce','Wiggle','Spin','Walk','Jump','Backflip','Wave','Dance','My mix'];
function template(){
 ctx.globalCompositeOperation='source-over';ctx.clearRect(0,0,N,N);
 ctx.save();ctx.scale(N/480,N/480);Friends.draw(ctx,model,tints);ctx.restore()
}
// Iterative four-neighbour fill. Transparent paper is distinct from white ink.
const queue=new Int32Array(N*N);
function bucket(x,y,c){
 const data=ctx.getImageData(0,0,N,N),p=data.data;
 const [r,g,b]=c.slice(1).match(/../g).map(n=>parseInt(n,16));
 let at=y*N+x,k=4*at,rr=p[k],gg=p[k+1],bb=p[k+2],aa=p[k+3];
 if(aa===255&&r===rr&&g===gg&&b===bb)return false;
 let start=0,tail=0;
 function fill(i){
  let k=i*4;
  if(p[k+3]===255&&p[k]===r&&p[k+1]===g&&p[k+2]===b)return;
  if(aa<15?p[k+3]>45:(Math.abs(p[k+3]-aa)>22||Math.abs(p[k]-rr)+Math.abs(p[k+1]-gg)+Math.abs(p[k+2]-bb)>36))return;
  p[k]=r;p[k+1]=g;p[k+2]=b;p[k+3]=255;queue[tail++]=i
 }
 fill(at);
 while(start<tail){
  let i=queue[start++];if(i%N)fill(i-1);if(i%N<N-1)fill(i+1);
  if(i>=N)fill(i-N);if(i<N*(N-1))fill(i+N)
 }
 ctx.putImageData(data,0,0);return true
}
function record(st){
 historyList.length=cursor;historyList.push(st);cursor++;dirty=true;blank=false;sync()
}
function restore(){
 ctx.globalCompositeOperation='source-over';ctx.clearRect(0,0,N,N);
 model=baseModel;tints={...baseTints};let i=0;
 if(model!==null){
  while(i<cursor&&historyList[i].region!==undefined){const st=historyList[i++];tints[st.region]=st.c}
  template()
 }else ctx.drawImage(base,0,0);
 for(;i<cursor;i++){
  const st=historyList[i];model=null;
  if(st.flood){bucket(st.x,st.y,st.c);continue}
  ink(st,st.pts[0]);
  for(let j=1;j<st.pts.length;j++)ink(st,st.pts[j-1],st.pts[j])
 }
 blank=!bounds();dirty=true;sync()
}
$('undo').onclick=()=>{if(cursor>0&&!current){cursor--;restore()}};
$('redo').onclick=()=>{if(cursor<historyList.length&&!current){cursor++;restore()}};
function dab(point){
 const x=Math.max(0,Math.min(N-1,Math.floor(point.x))),y=Math.max(0,Math.min(N-1,Math.floor(point.y)));
 if(tool==='sample'){
  const p=ctx.getImageData(x,y,1,1).data;
  paint(p[3]?'#'+hex(p[0])+hex(p[1])+hex(p[2]):'#ffffff');return
 }
 if(model!==null){
  const region=Friends.hit(ctx,model,point.x*480/N,point.y*480/N);
  if(region===-1){say('Tap inside the lines to colour a part.');return}
  if((tints[region]||Friends.get(model).regions[region].fill)===colour)return;
  tints[region]=colour;template();record({region,c:colour});
 }else if(bucket(x,y,colour))record({x,y,c:colour,flood:true})
}
// Keep in-progress ink separate from history. A second finger can still
// turn the stroke into a pinch, even when the first finger moved.
function beginInk(e,point,rubber){
 const erase=rubber||tool==='eraser';
 current={id:e.pointerId,e:erase,c:colour,w:[4,18,48][size]*(erase?1.85:1),pts:[point]};
 ink(current,point);
 if(!erase)$('hint').hidden=true;
 lens.refresh()
}
function extend(point){
 const pts=current.pts,a=pts[pts.length-1];
 if(a.x!==point.x||a.y!==point.y){ink(current,a,point);pts.push(point)}
}
function finishInk(){
 if(!current)return;
 const stroke=current;current=null;model=null;
 record(stroke);
 if(stroke.e){blank=!bounds();sync()}
}
function cancelInk(){
 if(!current)return;
 current=null;restore()
}
lens=paperZoom({
 paper,viewport:$('viewport'),detail:$('detail'),canEdit:()=>!view,
 tapTool:()=>tool==='fill'||tool==='sample',dab,beginInk,extend,finishInk,cancelInk,
 vector:()=>model!==null&&!current,
 drawVector:c=>Friends.draw(c,model,tints)
});
function end(){lens.finish()}
document.addEventListener('keydown',e=>{
 if(view||document.querySelector('dialog[open]'))return;
 if((e.metaKey||e.ctrlKey)&&['z','y'].includes(e.key.toLowerCase())){
 e.preventDefault();$(e.key.toLowerCase()==='y'||e.shiftKey?'redo':'undo').click()}
});
const partNames=['Head','Hand','Hand','Foot','Foot'];
const partColours=['#ffda56','#fc9dba','#89cdfd','#97ebbd','#c7adff'];
function reposition(){
 const dots=pins||Puppet.defaultPins(rect,model!==null);
 dots.forEach(([x,y],i)=>{
  const b=$('pins').children[i];b.style.left=(Math.max(24,Math.min(456,x))/4.8)+'%';b.style.top=(Math.max(24,Math.min(456,y))/4.8)+'%'
 })
}
function shift(i,x,y){
 pins??=Puppet.defaultPins(rect,model!==null);
 pins[i]=[Math.max(20,Math.min(460,x)),Math.max(20,Math.min(460,y))];
 dirty=true;reposition()
}
function showMix(){
 [...$('partRows').children].forEach((l,i)=>choose('mix'+i,mix[i]))
}
partNames.forEach((name,i)=>{
 const line=document.createElement('div');line.className='line';line.style.setProperty('--part',partColours[i]);
 line.innerHTML='<span class="partKey">'+(i+1)+'</span><strong>'+name+'</strong><div class="track" id="mix'+i+'"></div>';
 const options=['Still',...(i===0?['Nod','Shake']:i<3?['Wave','Swing']:['Kick','Step'])];
 options.forEach((label,j)=>{
  const b=document.createElement('button');b.textContent=label;b.setAttribute('aria-label',name+' '+(i+1)+' '+label);
  b.onclick=()=>{mix[i]=j;dirty=true;showMix()};
  line.lastChild.append(b)
 });
 $('partRows').append(line);
 const dot=document.createElement('button');dot.style.setProperty('--part',partColours[i]);dot.textContent=i+1;
 dot.title='Drag '+name.toLowerCase()+' '+(i+1);dot.setAttribute('aria-label',dot.title);
 let drag=null;
 dot.onpointerdown=e=>{
  if(!e.isPrimary)return;
  e.preventDefault();dot.setPointerCapture(e.pointerId);const b=dot.getBoundingClientRect();
  drag=[e.pointerId,b.x+b.width/2-e.clientX,b.y+b.height/2-e.clientY]
 };
 dot.onpointermove=e=>{
  if(!drag||drag[0]!==e.pointerId)return;
  const r=$('pins').getBoundingClientRect();
  shift(i,(e.clientX+drag[1]-r.x)*480/r.width,(e.clientY+drag[2]-r.y)*480/r.height)
 };
 dot.onlostpointercapture=dot.onpointercancel=dot.onpointerup=()=>{drag=null};
 dot.onkeydown=e=>{
  const d={ArrowUp:[0,-1],ArrowDown:[0,1],ArrowRight:[1,0],ArrowLeft:[-1,0]}[e.key];if(!d)return;
  e.preventDefault();const [x,y]=(pins||Puppet.defaultPins(rect,model!==null))[i];
  shift(i,x+4*d[0],y+4*d[1])
 };
 $('pins').append(dot)
});
let faceKind=0,faceFit=null,still=false,fitting=false,faceTab=false,fitDraft=null,pendingKind=0,clean=null;
const holdButton=document.querySelector('.holdBody');
function validFit(f){
 return f&&typeof f.cover==='boolean'&&Number.isFinite(f.size)&&f.size>=50&&f.size<=180&&Array.isArray(f.points)&&f.points.length===3&&f.points.every(p=>Array.isArray(p)&&p.length===2&&p.every(v=>Number.isFinite(v)&&v>=0&&v<=480))
}
function defaultFit(){
 const h=(pins||Puppet.defaultPins(rect,false))[0],cx=h[0],cy=h[1];
 const w=Math.min(rect.w*.073,rect.h*.077,60);
 const limit=v=>Math.max(15,Math.min(465,v));
 return {points:[[limit(cx-w),limit(cy-.38*w)],[limit(cx+w),limit(cy-.38*w)],[limit(cx),limit(cy+.66*w)]],size:100,cover:true}
}
// For hand-drawn art only, cover the old features in a temporary copy.
// Estimate the surrounding paper colour with the most common nearby sample.
function maskFeatures(f){
 if(!f?.cover)return null;
 const a=document.createElement('canvas');a.width=a.height=N;
 const b=a.getContext('2d');b.drawImage(paper,0,0);
 const pix=ctx.getImageData(0,0,N,N).data;
 const [l,r]=f.points,rad=Math.max(10,Math.hypot(r[0]-l[0],r[1]-l[1]))*f.size/100;
 const angle=Math.atan2(r[1]-l[1],r[0]-l[0]);
 f.points.forEach(([x,y],i)=>{
  const rx=rad*(i===2?.47:.253),ry=rad*(i===2?.23:.29);
  const hist=new Map();
  for(let j=0;j<48;j++){
   let t=j*Math.PI/24,dx=rx*1.15*Math.cos(t),dy=ry*1.15*Math.sin(t);
   let X=Math.round(2*(x+dx*Math.cos(angle)-dy*Math.sin(angle))),Y=Math.round(2*(y+dx*Math.sin(angle)+dy*Math.cos(angle)));
   if(X<0||Y<0||X>=N||Y>=N)continue;
   const k=4*(X+N*Y),val=pix[k+3]<70?'':('#'+hex(pix[k])+hex(pix[k+1])+hex(pix[k+2]));
   hist.set(val,(hist.get(val)||0)+1)
  }
  const fill=[...hist].sort((a,b)=>b[1]-a[1])[0]?.[0];b.save();
  b.beginPath();b.ellipse(x*2,y*2,rx*2,ry*2,angle,0,Math.PI*2);
  if(!fill)b.globalCompositeOperation='destination-out';else b.fillStyle=fill;
  b.fill();b.restore()
 });
 return a
}
const expression=()=>faceKind?{kind:faceKind,fit:faceFit,time:frame,clean}:null;
function playFrame(){if(render&&!tuning&&!fitting)render(stage,motion,frame,mix,expression(),still)}
function title(){
 if(fitting||tuning)return;
 $('playTitle').textContent=(still?'Still':moves[motion])+(faceKind?' + '+Faces.labels[faceKind]:'!');
 $('playTip').textContent=faceTab?(model===null?'Fit the face to your drawing.':'Pick a face, then try a move!'):'Try Funny faces or Body parts.'
}
function switchTab(faces){
 faceTab=faces;document.body.classList.toggle('facesOpen',faces&&view);
 pressed($('faceTab'),faces);pressed($('bodyTab'),!faces);
 $('moves').hidden=faces;$('emotionPanel').hidden=!faces;
 $('placeFace').hidden=model!==null;choose('emotions',faceKind-1);
 pressed($('offFace'),!faceKind);pressed(holdButton,still);
 holdButton.textContent=still?'Move again':'Stay still';
 title()
}
function activate(k){
 if(k&&model===null&&!faceFit){startFit(k);return}
 faceKind=k;dirty=true;frame=0;prevTime=0;
 clean=model===null&&k?maskFeatures(faceFit):null;
 switchTab(true);playFrame();run(true)
}
$('faceTab').onclick=()=>switchTab(true);$('bodyTab').onclick=()=>switchTab(false);
$('offFace').onclick=()=>activate(0);
holdButton.onclick=()=>{still=!still;dirty=true;switchTab(true);playFrame();run(true)};
$('placeFace').onclick=()=>startFit(faceKind||1);
Faces.labels.forEach((label,i)=>{
 if(i===0)return;
 const b=document.createElement('button'),pic=document.createElement('canvas');
 pic.width=pic.height=116;const c=pic.getContext('2d');
 const washes=['','#fff3d1','#ffe7f1','#e1eeff','#e4f7de','#efe6ff','#ffe8dd','#d8f4f7','#f2e6ff'];
 const tones=['','#ffde61','#ffb6d6','#8edbff','#90e58d','#c8abff','#ffba92','#84dfd9','#ffdc68'];
 b.style.setProperty('--wash',washes[i]);
 c.translate(58,57);c.lineWidth=5;c.strokeStyle='#222140';
 c.beginPath();c.arc(0,0,50,0,Math.PI*2);c.fillStyle=tones[i];c.fill();c.stroke();
 if(i===8){
  c.lineWidth=7;c.lineCap='round';c.beginPath();c.moveTo(-24,-16);c.bezierCurveTo(1,-16,1,16,24,16);c.moveTo(13,6);c.lineTo(24,16);c.lineTo(12,25);
  c.moveTo(-24,16);c.bezierCurveTo(1,16,1,-16,24,-16);c.moveTo(13,-6);c.lineTo(24,-16);c.lineTo(12,-25);c.stroke()
 }else{
  c.scale(.83,.83);Faces.draw(c,{dx:23,y:-12,my:10,w:24,r:10,cheek:39},i,i===4?625:255)
 }
 b.append(pic,label);b.onclick=()=>activate(i);$('emotions').append(b)
});
function fitUi(on){
 fitting=on;document.body.classList.toggle('fitting',on);
 for(const id of ['faceDots','fitPanel','applyFace','cancelFit'])$(id).hidden=!on;
 for(const id of ['edit','parts','playpause','toolbox','again','save'])$(id).hidden=on
}
function showFit(){
 fitDraft.size=+$('faceSize').value;fitDraft.cover=$('cover').checked;
 stage.clearRect(0,0,800,800);stage.drawImage(paper,0,0,800,800);
 const [[x,y],[a,b],[u,v]]=fitDraft.points;
 const span=Math.max(10,Math.hypot(a-x,b-y))*fitDraft.size/100;
 stage.save();stage.scale(800/480,800/480);stage.setLineDash([4,3]);
 fitDraft.points.forEach(([px,py],i)=>{
  let el=$('faceDots').children[i];el.style.left=px/4.8+'%';el.style.top=py/4.8+'%';
  stage.beginPath();stage.ellipse(px,py,span*(i===2?.47:.253),span*(i===2?.23:.29),Math.atan2(b-y,a-x),0,Math.PI*2);
  stage.strokeStyle='#8156dc';stage.lineWidth=2;stage.stroke()
 });
 stage.restore()
}
function startFit(k){
 run(false);fitUi(true);pendingKind=k;fitDraft=faceFit?JSON.parse(JSON.stringify(faceFit)):defaultFit();
 $('playTitle').textContent='Place the face';
 $('playTip').textContent='Drag the eyes and smile onto your drawing.';
 $('faceSize').value=fitDraft.size;$('cover').checked=fitDraft.cover;showFit()
}
for(let i=0;i<3;i++){
 let b=document.createElement('button');b.setAttribute('aria-label','Drag '+['left eye','right eye','mouth'][i]);
 b.innerHTML='<svg aria-hidden="true" viewBox="0 0 30 30" fill="none" stroke="#20244a" stroke-width="2.3">'+(i===2?'<path d="M3 10Q15 14 27 10Q16 33 3 10Z" fill="white"/>':'<ellipse cx="15" cy="15" rx="9" ry="11" fill="white"/><circle cx="15" cy="15" r="4" fill="#20244a"/>')+'</svg>';
 function position(x,y){
  fitDraft.points[i]=[x,y].map(p=>Math.min(464,Math.max(16,p)));showFit()
 }
 let drag;
 b.onpointerdown=e=>{
  if(!e.isPrimary)return;e.preventDefault();b.setPointerCapture(e.pointerId);
  drag={x:e.clientX,y:e.clientY,p:fitDraft.points[i],id:e.pointerId};b.style.zIndex='3'
 };
 b.onpointermove=e=>{
  if(drag?.id!==e.pointerId)return;
  let scale=480/$('faceDots').getBoundingClientRect().width;
  position(drag.p[0]+(e.clientX-drag.x)*scale,drag.p[1]+(e.clientY-drag.y)*scale)
 };
 b.onpointerup=b.onpointercancel=b.onlostpointercapture=()=>{drag=null;b.style.zIndex=''};
 b.onkeydown=e=>{
  const d={ArrowUp:[0,-1],ArrowDown:[0,1],ArrowRight:[1,0],ArrowLeft:[-1,0]}[e.key];if(!d)return;
  e.preventDefault();const [x,y]=fitDraft.points[i];position(x+3*d[0],y+3*d[1])
 };
 $('faceDots').append(b)
}
$('faceSize').oninput=$('cover').onchange=showFit;
$('resetFace').onclick=()=>{fitDraft=defaultFit();$('faceSize').value=100;$('cover').checked=true;showFit()};
$('cancelFit').onclick=()=>{fitUi(false);switchTab(true);playFrame();run(true)};
$('applyFace').onclick=()=>{
 let [l,r]=fitDraft.points;if(l[0]>r[0]){fitDraft.points[0]=r;fitDraft.points[1]=l}
 if(Math.hypot(l[0]-r[0],l[1]-r[1])<9){say('Move the two eyes a little farther apart.');return}
 faceFit=fitDraft;fitUi(false);activate(pendingKind)
};

function tick(now){
 if(!playing||!view||tuning||fitting)return;
 if(!prevTime)prevTime=now;
 if(now-prevTime>=30){frame+=Math.min(85,now-prevTime);prevTime=now;playFrame()}
 raf=requestAnimationFrame(tick)
}
function run(go){
 cancelAnimationFrame(raf);playing=go;prevTime=0;
 $('playpause').innerHTML=icon(go?'pause':'play')+(go?'Pause':'Play');
 if(playing)raf=requestAnimationFrame(tick)
}
function panel(on){
 tuning=on;document.body.classList.toggle('tune',on);
 $('pins').hidden=$('partsPanel').hidden=$('previewMix').hidden=!on;
 $('toolbox').hidden=$('again').hidden=$('playpause').hidden=on;
 $('parts').innerHTML=icon(on?'back':'person')+(on?'All moves':'Body parts');
 if(on){
  run(false);$('playTitle').textContent='Place the dots';
  $('playTip').textContent='Drag 1 to the head, 2 and 3 to the hands, 4 and 5 to the feet.';
  stage.clearRect(0,0,800,800);stage.drawImage(paper,0,0,800,800);showMix();reposition()
 }
}
function move(n){
 motion=n;choose('moves',n);frame=0;prevTime=0;
 title();playFrame()
}
function enter(m=motion){
 end();lens.moveMode(false);rect=bounds();if(!rect){say('Draw something first!');return}
 if(fitting)fitUi(false);
 view=true;document.body.classList.add('play');panel(false);
 if(model===null&&faceKind&&!faceFit)faceFit=defaultFit();
 clean=model===null&&faceKind?maskFeatures(faceFit):null;
 switchTab(faceTab);
 render=Puppet.rig(paper,rect,model,tints,pins);
 move(m);run(true)
}
function edit(){run(false);if(fitting)fitUi(false);panel(false);document.body.classList.remove('facesOpen');view=false;render=null;document.body.classList.remove('play');sync()}
$('move').onclick=()=>enter();$('edit').onclick=edit;
$('playpause').onclick=()=>run(!playing);
$('parts').onclick=()=>tuning?enter(motion):panel(true);
$('auto').onclick=()=>{pins=null;dirty=true;reposition()};
$('previewMix').onclick=()=>{still=false;switchTab(false);enter(8)};
Array.from($('moves').children).forEach((b,n)=>b.onclick=()=>{still=false;move(n);if(!playing)run(true)});
function validModel(n){return Number.isInteger(n)&&n>=0&&n<Friends.names.length}
function reset(img=null,m=0,r=null){
 lens.reset();current=null;historyList=[];cursor=0;bc.clearRect(0,0,N,N);
 baseModel=validModel(r?.model)?r.model:null;baseTints={};
 if(baseModel!==null){
  for(const [k,v] of Object.entries(r.tints||{})){
   if(/^\d+$/.test(k)&&/^#[0-9a-f]{6}$/i.test(v))baseTints[k]=v
  }
 }else if(img){
  let w=img.naturalWidth,h=img.naturalHeight,s=Math.min(N/w,N/h);
  bc.drawImage(img,(N-w*s)/2,(N-h*s)/2,w*s,h*s)
 }
 pins=Array.isArray(r?.pins)&&r.pins.length===5&&r.pins.every(p=>Array.isArray(p)&&p.length===2&&p.every(v=>Number.isFinite(v)&&v>=0&&v<=480))?r.pins:null;
 mix=Array.isArray(r?.mix)&&r.mix.length===5&&r.mix.every(v=>[0,1,2].includes(v))?r.mix.slice():[1,1,0,0,1];
 faceFit=validFit(r?.faceFit)?r.faceFit:null;faceKind=Number.isInteger(r?.faceKind)&&Faces.labels[r.faceKind]?r.faceKind:0;
 if(baseModel===null&&!faceFit)faceKind=0;
 still=!!r?.still;faceTab=!!faceKind;clean=null;
 savedImage='';savedMotion=0;savedSet='';motion=m;restore();edit();dirty=!!img||model!==null;
 selectTool(model!==null?'fill':'pen')
}
let shelf=0;
const motifs=[
 'M12 2L15 9L23 10L17 15L19 22L12 18L5 22L7 15L1 10L9 9Z',
 'M12 10C7 10 1 21 8 21L12 20L16 21C23 21 17 10 12 10ZM4 7a2.3 3 0 1 0 .1 0M9 2a2 3 0 1 0 .1 0M16 2a2 3 0 1 0 .1 0M21 7a2.2 3 0 1 0 .1 0',
 'M4 14L2 7L8 6L11 1L16 5L22 6L20 13L22 18L15 20L12 23L8 20L2 19ZM5 13a7 7 0 1 0 14 0a7 7 0 1 0-14 0',
 'M18 12Q10 0 2 12Q10 24 18 12L23 18V6ZM8 11h.5',
 'M12 10C-1 -6 -2 14 6 13C0 18 7 26 12 14C17 26 24 18 18 13C26 14 25 -6 12 10ZM12 7v10',
 'M5 12L7 22H17L19 12M5 13Q0 7 7 6Q12 -2 17 6Q24 7 19 13ZM10 16v3m4-3v3',
 'M2 19H22L17 15L12 2L7 15ZM8 16H16M11 11h2',
 'M3 7L12 2L21 7V17L12 22L3 17ZM3 7L12 12L21 7M12 12V22'
];
const shelfColour=['#ffe170','#ffb8ca','#ffb969','#85dbff','#bfabff','#ff9baa','#d2a2f5','#7cdabf'];
ColourBook.shelves.forEach((title,i)=>{
 const b=document.createElement('button');
 b.innerHTML='<svg viewBox="0 0 24 24" fill="'+shelfColour[i]+'" stroke="#252348" stroke-width="1.65" stroke-linejoin="round" stroke-linecap="round" fill-rule="evenodd"><path d="'+motifs[i]+'"/></svg>'+title;
 b.onclick=()=>listShelf(i);$('shelves').append(b)
});
function listShelf(n){
 shelf=n;choose('shelves',n);$('pages').replaceChildren();
 const done=new Set(all().map(r=>r.model).filter(validModel));
 $('bookCount').textContent=done.size+' of '+Friends.names.length+' saved';
 for(let i=0;i<8;i++){
  const idx=n*8+i,b=document.createElement('button'),pic=document.createElement('canvas');
  pic.width=pic.height=304;const draw=pic.getContext('2d');draw.scale(304/480,304/480);
  Friends.draw(draw,idx);b.append(pic,Friends.types[idx]);
  b.title=Friends.names[idx]+' the '+Friends.types[idx];
  b.style.setProperty('--wash',['#def7dd','#d6efff','#ffe9d9','#f0e6ff','#dcf8f2','#e0e8ff','#ffefbe','#ffe3ed'][i]);
  if(done.has(idx)){let dot=document.createElement('i');dot.className='doneMark';dot.textContent='✓';dot.setAttribute('aria-hidden','true');b.append(dot)}
  b.onclick=()=>openPage(idx);$('pages').append(b)
 }
}
function showPage(idx){
 reset(null,idx===0?4:3,{model:idx});shelf=idx>>3;paint(quick[[4,2,8,6,3,1,6,9][idx%8]]);
 $('prompt').textContent='Colour '+Friends.names[idx]+'. Tap inside the lines!'
}
function openPage(idx){
 $('book').close();
 if(untouched())showPage(idx);else guard(()=>showPage(idx))
}
function untouched(){
 return baseModel!==null&&cursor===0&&!savedImage&&!faceKind&&!pins&&!Object.keys(baseTints).length
  &&!still&&motion===(baseModel===0?4:3)&&mix.join(',')==='1,1,0,0,1'
}
$('sheets').onclick=()=>{listShelf(shelf);$('book').showModal();$('book').scrollTop=0};
$('surprise').onclick=()=>{
 const done=new Set(all().map(r=>r.model).filter(validModel)),ids=Friends.names.map((_,i)=>i).filter(i=>i!==baseModel);
 const left=ids.filter(i=>!done.has(i)),pool=left.length?left:ids;
 openPage(pool[Math.floor(Math.random()*pool.length)])
};
$('nextPage').onclick=async()=>{
 if(!validModel(baseModel))return;
 if(!untouched()&&!await savePicture())return;
 const done=new Set(all().map(r=>r.model).filter(validModel));
 const total=Friends.names.length;let next=(baseModel+1)%total;
 for(let i=1;i<total;i++){const v=(baseModel+i)%total;if(!done.has(v)){next=v;break}}
 showPage(next)
};
$('blankBook').onclick=()=>{$('book').close();if(untouched()){reset();idea(theme)}else fresh()};
function restoreTemplatePic(r,width=960){
 const c=document.createElement('canvas');c.width=c.height=width;
 const d=c.getContext('2d');d.scale(width/480,width/480);Friends.draw(d,r.model,r.tints);
 return c.toDataURL()
}

function all(){return ArtStore.rows()}
function count(){
 const n=all().length;$('count').hidden=!n;$('count').textContent=n
}
function pngLink(a,p,m){a.href=p;a.download='Draw-to-Life-'+moves[m]+'-'+Date.now()+'.png'}
function settings(){return JSON.stringify({model,tints:model!==null?tints:{},pins,mix,faceKind,faceFit,still})}
function changed(){
 end();return !!bounds()&&(!savedImage||motion!==savedMotion||settings()!==savedSet||dirty&&paper.toDataURL()!==savedImage)
}
function confirmIt(heading,question,yes,fn){
 const b=$('ask');$('askTitle').textContent=heading;$('question').textContent=question;$('accept').textContent=yes;
 $('accept').onclick=()=>{b.close();fn()};$('cancel').onclick=()=>b.close();b.showModal()
}
function guard(fn){
 if(untouched()||!changed()){fn();return}
 confirmIt('Keep this one?','This drawing has unsaved changes. Go back and tap Save to keep it, or leave it behind.','Leave it',fn)
}
function fresh(){guard(()=>{reset();idea(theme,true)})}
$('again').onclick=$('fresh').onclick=fresh;
$('save').onclick=savePicture;
async function savePicture(){
 if(tuning){still=false;enter(8)}end();if(!bounds()){say('Draw something to save first!');return}
 const pic=paper.toDataURL('image/png'),at=Date.now(),set=settings(),m=motion;
 const row={id:ArtStore.id(),at,pic:model===null?pic:undefined,m,theme,idea:ideas[theme],set,...JSON.parse(set)};
 $('save').disabled=$('nextPage').disabled=true;
 try {
  await ArtStore.ready;
  if(!all().some(r=>(row.model!==null?r.model===row.model:r.pic===pic)&&r.m===m&&r.set===set))await ArtStore.add([row]);
  count();say('Saved! Find it in My art.');
  if(settings()!==set||motion!==m||paper.toDataURL()!==pic)return false;
  savedSet=set;savedImage=pic;savedMotion=m;dirty=false;return true
 }catch{gallery(true);return false}
 finally{$('save').disabled=$('nextPage').disabled=false}
};
function load(pic,m,r){
 const im=new Image();
 im.onerror=()=>{say('That picture could not be opened.')};
 im.onload=()=>{
  if(!im.naturalWidth||!im.naturalHeight){say('That picture is empty.');return}
  guard(()=>{
    $('art').close();reset(im,m,r);
    if(r){savedSet=settings();savedImage=paper.toDataURL();savedMotion=m;dirty=false;
      if(prompts[r.theme]?.[r.idea]){ideas[r.theme]=r.idea;idea(r.theme)}
      if(model!==null){shelf=model>>3;$('prompt').textContent='Colour '+Friends.names[model]+'. Tap inside the lines!'}
    }else{savedImage='';savedMotion=0}
    if(!blank)enter(m)
  })
 };
 im.src=pic
}
function gallery(full=false){
 end();
 const list=$('list'),rows=all(),has=!!bounds();
 $('backup').disabled=!rows.length;$('result').textContent='';
 list.replaceChildren();list.hidden=!rows.length;
 $('local').textContent=full?'Device storage is full or unavailable. Tap Keep PNG to save a file. Use Open PNG to bring your drawing back.':
 rows.length?'Tap a picture to play it. Saved on this device. Back up all before removing the app or clearing its data.':
 'Your saved drawings will appear here. Keep PNG saves a copy on your device. Open PNG brings it back.';
 $('png').hidden=!has;
 if(has)pngLink($('png'),paper.toDataURL('image/png'),motion);
 for(const r of rows){
  const card=document.createElement('div');card.className='tile';
  card.innerHTML='<button class="open"><img alt=""><span></span></button><div class="row"><a class="button" title="Keep PNG" aria-label="Keep PNG">'+icon('down')+'</a><button title="Delete" aria-label="Delete drawing">'+icon('bin')+'</button></div>';
  const small=r.pic||restoreTemplatePic(r,188);
  const fullPic=()=>r.pic||restoreTemplatePic(r);
  card.querySelector('img').src=small;
  card.querySelector('span').textContent=(r.still?'Still':moves[r.m])+(r.faceKind&&Faces.labels[r.faceKind]?' + '+Faces.labels[r.faceKind]:'');
  card.querySelector('.open').onclick=()=>load(fullPic(),r.m,r);
  const link=card.querySelector('a');pngLink(link,small,r.m);
  link.onclick=()=>pngLink(link,fullPic(),r.m);
  card.querySelector('[title=Delete]').onclick=()=>confirmIt('Delete this picture?','This removes one saved drawing from this device.','Delete',async()=>{
    try{await ArtStore.remove(r.id);if(savedImage===fullPic()){dirty=true;savedImage=''}count();gallery()}catch{$('local').textContent='Could not remove this picture.'}
  });list.append(card)
 }
 if(!$('art').open)$('art').showModal()
}
$('gallery').onclick=()=>gallery();$('close').onclick=()=>$('art').close();
$('openPic').onclick=()=>$('input').click();
$('input').onchange=()=>{
 const file=$('input').files[0];$('input').value='';if(!file)return;
 if(file.size>12000000||!file.name.toLowerCase().endsWith('.png')){$('local').textContent='Choose a PNG smaller than 12 MB.';return}
 const m=Math.max(0,moves.findIndex(n=>file.name.includes('-'+n+'-')));
 const fr=new FileReader();
 fr.onload=()=>{if(/^data:image\/png;base64,iVBORw0KGgo/.test(fr.result))load(fr.result,m);else $('local').textContent='Choose a PNG picture.'};
 fr.onerror=()=>{$('local').textContent='Could not open that picture.'};fr.readAsDataURL(file)
};
sync();
ArtStore.ready.then(()=>{count();if($('art').open)gallery()}).catch(()=>say('Storage unavailable. Use Keep PNG.'));

// Restore adds missing drawings. It never overwrites local work or executes imported text.
const maxArchive=24*1024*1024;
function reportFile(message){$('result').textContent=message}
$('backup').onclick=()=>{
 const text=JSON.stringify({format:'draw-to-life/1',pictures:all()});
 if(text.length>maxArchive){reportFile('This collection is over 24 MB. Keep PNG copies of individual drawings.');return}
 if(exportArt('json',text))return;
 const a=document.createElement('a');a.download='Draw-to-Life-'+Date.now()+'.json';
 a.href=URL.createObjectURL(new Blob([text],{type:'application/json'}));
 a.click();setTimeout(()=>URL.revokeObjectURL(a.href),60000)
};
function validatePicture(r){
 const check=ok=>{if(!ok)throw Error('Invalid picture')};
 check(r&&/^[a-f0-9]{32}$/.test(r.id)&&typeof r.id==='string'&&Number.isSafeInteger(r.at));
 check(Number.isInteger(r.m)&&moves[r.m]&&Number.isInteger(r.theme)&&Number.isInteger(r.idea)&&prompts[r.theme]?.[r.idea]);
 check(typeof r.still==='boolean'&&Number.isInteger(r.faceKind)&&r.faceKind>=0&&r.faceKind<Faces.labels.length);
 check(r.faceFit===null||validFit(r.faceFit));
 check(r.pins===null||Array.isArray(r.pins)&&r.pins.length===5&&r.pins.every(p=>Array.isArray(p)&&p.length===2&&p.every(n=>Number.isFinite(n)&&n>=0&&n<=480)));
 check(Array.isArray(r.mix)&&r.mix.length===5&&r.mix.every(v=>[0,1,2].includes(v)));
 check(r.tints&&typeof r.tints==='object'&&Object.entries(r.tints).every(([k,v])=>/^\d+$/.test(k)&&typeof v==='string'&&/^#[0-9a-f]{6}$/i.test(v)));
 if(r.model===null){
  check(typeof r.pic==='string'&&r.pic.length<16000000&&/^data:image\/png;base64,iVBORw0KGgo[A-Za-z0-9+/]*={0,2}$/.test(r.pic));
  const header=atob(r.pic.slice(22,54));
  const data=new DataView(Uint8Array.from(header,c=>c.charCodeAt(0)).buffer);
  check(data.getUint32(16)===N&&data.getUint32(20)===N);
 }else check(validModel(r.model)&&r.pic===undefined);
 const {id,at,pic,m,theme,idea,model,tints,pins,mix,faceKind,faceFit,still}=r;
 const state={model,tints,pins,mix,faceKind,faceFit,still};
 return {id,at,pic,m,theme,idea,...state,set:JSON.stringify(state)}
}
$('import').onclick=()=>$('archive').click();
$('archive').onchange=async()=>{
 const f=$('archive').files[0];$('archive').value='';if(!f)return;
 $('import').disabled=true;
 try{
  if(f.size>maxArchive)throw Error('Large archive');
  const a=JSON.parse(await f.text());
  if(a.format!=='draw-to-life/1'||!Array.isArray(a.pictures))throw Error('Invalid file');
  await ArtStore.ready;
  const used=new Set(all().map(r=>r.id)),rows=[];
  for(const r of a.pictures){
    const row=validatePicture(r);
    if(!used.has(row.id)){
      if(row.pic){const img=new Image();img.src=row.pic;await img.decode()}
      used.add(row.id);rows.push(row)
    }
  }
  if(rows.length)await ArtStore.add(rows);
  count();gallery();reportFile(rows.length?'Restored '+rows.length+' drawing'+(rows.length===1?'':'s')+'!':'All these drawings are already here.')
 }catch{reportFile('Could not restore. Use a Draw to Life JSON backup up to 24 MB and check free space.')}
 finally{$('import').disabled=false}
};
function studioBack(){
 const dialog=document.querySelector('dialog[open]');
 if(dialog){(document.querySelector('#ask[open]')||dialog).close();return true}
 if(view){edit();return true}
 return false
}
