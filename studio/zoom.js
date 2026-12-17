'use strict';
// Camera coordinates are fractions of the whole sheet. The full canvas stays
// at its original resolution for history, animation, sampling and PNG export.
function paperZoom({paper,viewport,detail,canEdit,tapTool,dab,beginInk,extend,
                    finishInk,cancelInk,vector,drawVector}){
 const get=id=>document.getElementById(id);
 const limit=(v,lo,hi)=>Math.max(lo,Math.min(hi,v));
 const MAX=8,mid={x:.5,y:.5},preview=detail.getContext('2d');
 const fingers=new Map();
 let camera={x:0,y:0,z:1},pair=null,blockTouch=false,drag=null,moving=false,frame=0;
 function local(e,box=viewport.getBoundingClientRect()){
  return {x:(e.clientX-box.left)/box.width,y:(e.clientY-box.top)/box.height}
 }
 function world(p,c=camera){return {x:c.x+p.x/c.z,y:c.y+p.y/c.z}}
 function pixels(p){
  const a=world({x:limit(p.x,0,1),y:limit(p.y,0,1)});
  return {x:a.x*paper.width,y:a.y*paper.height}
 }
 function render(){
  frame=0;
  if(camera.z===1||!canEdit())return;
  const box=viewport.getBoundingClientRect();
  if(!box.width||!box.height)return;
  // Only rasterise the visible area. The outlines of colouring templates
  // come directly from the paths even when magnified eight times.
  const n=Math.min(2048,Math.round(box.width*Math.min(3,window.devicePixelRatio||1)));
  if(detail.width!==n)detail.width=detail.height=n;
  preview.resetTransform();preview.clearRect(0,0,n,n);
  const {x,y,z}=camera;
  if(vector()){
   preview.save();preview.scale(n*z/480,n*z/480);preview.translate(-480*x,-480*y);
   drawVector(preview);preview.restore()
  }else{
   preview.imageSmoothingEnabled=true;
   const w=paper.width;
   preview.drawImage(paper,x*w,y*w,w/z,w/z,0,0,n,n)
  }
 }
 function refresh(){
  if(camera.z>1&&canEdit()&&!frame)frame=requestAnimationFrame(render)
 }
 function moveMode(on){
  moving=on&&camera.z>1;
  get('pan').setAttribute('aria-pressed',String(moving));
  viewport.classList.toggle('moving',moving);
  get('pan').title=moving?'Go back to drawing':'Drag the drawing with one finger or pen'
 }
 function pointAt(scale,screen,anchor){
  const z=scale<1.015?1:limit(scale,1,MAX),edge=1-1/z;
  camera={z,x:limit(anchor.x-screen.x/z,0,edge),y:limit(anchor.y-screen.y/z,0,edge)};
  const zoom=z>1;
  viewport.classList.toggle('zoomed',zoom);
  get('zoomTools').hidden=!zoom;
  get('zoomTools').parentElement.classList.toggle('activeZoom',zoom);
  get('zoomIn').disabled=z>=MAX;
  get('power').textContent=Math.round(z*10)/10+'×';
  detail.hidden=!zoom;
  if(!zoom)moveMode(false);
  refresh()
 }
 function fit(){pointAt(1,mid,mid)}
 function step(factor,p=mid){
  if(drag||fingers.size||!canEdit())return;
  pointAt(camera.z*factor,p,world(p))
 }
 get('fit').onclick=()=>{if(!drag&&!fingers.size)fit()};
 get('closer').onclick=()=>step(2);
 get('zoomIn').onclick=()=>step(2);
 get('zoomOut').onclick=()=>step(.5);
 get('pan').onclick=()=>{if(!drag&&!fingers.size)moveMode(!moving)};
 paper.addEventListener('wheel',e=>{
  if(!canEdit()||drag||fingers.size||!e.deltaY)return;
  if(!e.ctrlKey&&!e.metaKey&&camera.z===1)return;
  e.preventDefault();
  const ticks=e.deltaY*(e.deltaMode===1?18:e.deltaMode===2?360:1);
  step(Math.exp(-limit(ticks*.003,-.7,.7)),local(e))
 },{passive:false});
 paper.oncontextmenu=e=>e.preventDefault();
 for(const name of ['gesturestart','gesturechange','gestureend']){
  paper.addEventListener(name,e=>e.preventDefault(),{passive:false})
 }
 function measure(){
  const [a,b]=fingers.values(),box=viewport.getBoundingClientRect();
  const center=local({clientX:(a.clientX+b.clientX)*.5,clientY:(a.clientY+b.clientY)*.5},box);
  return {center,gap:Math.max(6,Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY))}
 }
 function startPair(){
  const {center,gap}=measure();
  pair={gap,anchor:world(center),z:camera.z}
 }
 function pinch(){
  const {center,gap}=measure(),scale=pair.z*gap/pair.gap;
  pointAt(scale,center,pair.anchor);
  // Keep the original distance even at the limits. Moving the fingers
  // together should not change scale as their events arrive in turn.
 }
 function cancelDrag(){
  if(drag?.type==='ink')cancelInk();
  drag=null
 }
 function endDrag(){
  if(drag?.type==='ink')finishInk();
  drag=null
 }
 function clearPointers(){
  pair=null;blockTouch=false;fingers.clear()
 }
 function finish(){endDrag();clearPointers()}
 function reset(){cancelDrag();clearPointers();fit()}
 function capture(e){
  if(paper.hasPointerCapture(e.pointerId))return;
  try{paper.setPointerCapture(e.pointerId)}catch{}
 }
 paper.onpointerdown=e=>{
  const touch=e.pointerType==='touch',pen=e.pointerType==='pen';
  const rubber=pen&&(e.button===5||(e.buttons&32));
  if(!canEdit()||(e.button!==0&&!rubber))return;
  e.preventDefault();
  if(touch){
   capture(e);fingers.set(e.pointerId,e);
   if(drag&&!drag.touch){blockTouch=true;return}
   if(blockTouch&&!pair)return;
   if(fingers.size>=2){
    // A touch drawing is provisional until lift-off. Abandon it without
    // recording a stroke or disturbing any redo steps.
    cancelDrag();blockTouch=true;
    if(fingers.size===2)startPair();
    return
   }
   if(blockTouch||!e.isPrimary){blockTouch=true;return}
  }else{
   if(pen&&(fingers.size||drag?.touch)){
    if(drag?.touch)cancelDrag();
    blockTouch=true;pair=null
   }
   if(drag||(!pen&&fingers.size))return;
   capture(e)
  }
  const pos=local(e),point=pixels(pos);
  drag={id:e.pointerId,touch,origin:pos,down:e,point};
  if(moving){drag.type='pan';drag.anchor=world(pos);return}
  if(!rubber&&tapTool()){
   drag.type=touch?'tap':'done';
   if(!touch)dab(point);
   return
  }
  if(touch){drag.type='pending';return}
  drag.type='ink';beginInk(e,point,rubber)
 };
 function trace(e){
  const box=viewport.getBoundingClientRect();
  if(!box.width)return;
  const batch=e.getCoalescedEvents?.()||[];
  for(const pt of batch)extend(pixels(local(pt,box)));
  extend(pixels(local(e,box)));refresh()
 }
 paper.onpointermove=e=>{
  if(!canEdit())return;
  if(e.pointerType==='touch'){
   if(!fingers.has(e.pointerId))return;
   fingers.set(e.pointerId,e);
   if(pair){pinch();return}
   if(blockTouch)return
  }
  if(drag?.id!==e.pointerId)return;
  if(drag.type==='pan'){pointAt(camera.z,local(e),drag.anchor);return}
  if(drag.type==='tap'||drag.type==='pending'){
   const distance=Math.hypot(e.clientX-drag.down.clientX,e.clientY-drag.down.clientY);
   if(drag.type==='tap'){if(distance>14)drag.type='done';return}
   if(distance<3)return;
   drag.type='ink';beginInk(drag.down,drag.point,false)
  }
  if(drag.type==='ink')trace(e)
 };
 function release(e){
  if(e.pointerType==='touch'&&fingers.delete(e.pointerId)){
   if(fingers.size>=2&&pair)startPair();
   else pair=null;
   // Lifting one finger must never turn the other into a paintbrush.
   if(!fingers.size)blockTouch=false
  }
  if(drag?.id!==e.pointerId)return;
  if(e.type!=='pointerup'){
   if(drag.touch)cancelDrag();else endDrag();
   return
  }
  if(drag.type==='tap')dab(drag.point);
  if(drag.type==='pending'){drag.type='ink';beginInk(drag.down,drag.point,false)}
  if(drag.type==='ink')trace(e);
  if(drag.type==='pan')pointAt(camera.z,local(e),drag.anchor);
  endDrag()
 }
 paper.onpointerup=paper.onpointercancel=paper.onlostpointercapture=release;
 function interrupt(){
  if(drag?.touch)cancelDrag();else endDrag();
  clearPointers()
 }
 window.addEventListener('blur',interrupt);
 document.addEventListener('visibilitychange',()=>{if(document.hidden)interrupt()});
 new ResizeObserver(()=>{if(pair)startPair();refresh()}).observe(viewport);
 return {refresh,moveMode,finish,reset,fit}
}
