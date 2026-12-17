// Faces use local drawing coordinates. Nothing is written to the editor canvas.
const Faces=(()=>{
 const labels=['Original','Smile','Giggle','Wink','Tongue','Wow','Puff','Dizzy','Shuffle'];
 const configs=[
  [65,111,177,43,14,82,[2,3,6,7,10,11]],
  [48,145,157,27,14,64,[6,7,8,9,10]],
  [43,163,183,22,10,64,[3,4,5,6,9]],
  [52,149,181,28,12,76,[3,4,5,6,9]],
  [48,127,194,30,11,50,[4,5,6,7,9]],
  [46,152,171,27,11,60,[2,3,4,5,6]],
  [0,126,184,39,23,84,[3,4,7,8]],
  [47,139,188,21,11,61,[5,6,7,8,11]]
 ];
 function configure(book){
  if(book.features){
   book.omit=new Set([...Object.values(book.slots),book.regions.length-1]);return book
  }
  const [dx,y,my,w,r,cheek,skip]=configs[book.n];
  book.features={dx,y:y-145,my:my-145,w,r,cheek};
  const index=f=>book.layers[0][f]?.id;
  book.slots={eye0:index(skip[0]),shine0:index(skip[1]),eye1:index(skip[2]),shine1:index(skip[3])};
  if(book.n===0)Object.assign(book.slots,{lip:index(10),tongue:index(11)});
  if(book.n===5)book.slots.beak=index(6);
  if(book.n===6)book.slots.fang=index(8);
  book.omit=new Set(skip.map(index));return book
 }
 const tau=2*Math.PI,ink='#191526',rose='#ff617f',white='#fff',deep='#582338';
 function oval(c,x,y,w,h,fill,stroke=0){
  c.beginPath();c.ellipse(x,y,w,h,0,0,tau);c.fillStyle=fill;c.fill();
  if(stroke){c.strokeStyle=ink;c.lineWidth=stroke;c.stroke()}
 }
 function line(c,colour,width,...pts){
  c.beginPath();c.moveTo(pts[0],pts[1]);for(let i=2;i<pts.length;i+=4)c.quadraticCurveTo(...pts.slice(i,i+4));
  c.strokeStyle=colour;c.lineWidth=width;c.stroke()
 }
 function draw(c,layout,mode,t,colors={},style=-1){
  const {dx,y,my,w,r,cheek}=layout;
  const kind=mode===8?[1,4,2,6,3,5,7][Math.floor(t/1940)%7]:mode;
  const wave=Math.sin(tau*t/1430),lo=.5+.5*wave;
  const laugh=.5-.5*Math.cos(tau*t/385),v=.5+.5*Math.cos(tau*(t-260)/1710);
  const blink=Math.pow(Math.max(0,Math.cos(tau*(t-1670)/2900)),95);
  const puff=.39+.61*lo,shock=.5+.5*Math.cos(tau*(t-330)/1430);
  c.save();c.lineCap='round';c.lineJoin='round';
  // A cheek expands at the same rate as the pursed lips. Large eyes stay on their stalks.
  if(kind===6||kind===1||kind===3||kind===2){
   for(const s of [-1,1]){
    const mx=s*cheek,hy=layout.cy??Math.min(my+3,Math.max(y+21,my-5));
    const a=kind===6?11+12*puff:9+3*lo;
    if(kind===6){
     oval(c,mx,hy,a,a*.86,'#ffadc2',3.1);
     line(c,'#fff1f1',3,mx-a*.58,hy-1,mx-a*.55,hy-7,mx-1,hy-8)
    }else{
     c.save();c.globalAlpha=.62;oval(c,mx,hy,a,5.5,'#ff7991');c.restore()
    }
   }
  }
  for(let i=0;i<(dx===0?1:2);i++){
   const s=i===0?-1:1;
   const px=layout.eyes?.[i]?.[0]??s*dx,py=layout.eyes?.[i]?.[1]??y;
   c.save();c.translate(px,py);
   const squint=kind===2?.99:kind===3&&i===0?Math.min(1,v*1.8):blink;
   const factor=kind===5?1+.29*shock:kind===6?.85:1;
   const rr=r*factor;
   const shade=colors['eye'+i]||ink;
   if(style===-2)oval(c,0,0,r*1.55,r*1.7,'#fff',3.6);
   if(kind===7){
    const R=1.4*r;
    oval(c,0,0,R,R,'#fff',3.5);
    c.beginPath();
    for(let u=0;u<2.26;u+=.025){
     const z=s*(u*tau+t*.006),d=R*u/2.55;
     c.lineTo(Math.cos(z)*d,Math.sin(z)*d)
    }c.strokeStyle=ink;c.lineWidth=R*.171;c.stroke()
   }else if(squint>.73){
    const z=kind===2?-1:1;
    line(c,ink,r*.36+.95,-r*1.03,z*r*.25,0,-z*r*.89,r*1.03,z*r*.25)
   }else{
    const bob=kind===2?laugh*3:kind===1?-lo*1.5:0;
    const cross=kind===4?-s*r*(.18+.25*lo):kind===3?wave*r*.28:0;
    c.translate(cross,bob);c.scale(1,Math.max(.08,1-squint));
    oval(c,0,0,rr,rr*1.12,shade,shade==='#ffffff'?2:0);
    oval(c,-rr*.28,-rr*.4,rr*.31,rr*.31,colors['shine'+i]||white);
    if(kind===5)oval(c,rr*.34,rr*.33,rr*.16,rr*.16,'#fff')
   }
   c.restore()
  }
  if(style===3)for(const s of [-1,1]){
   line(c,ink,4,s*76,44,s*95,48,s*117,52);line(c,ink,4,s*76,33,s*100,29,s*123,26)
  }
  if(style===4)for(const s of [-1,1])line(c,ink,4.5,s*31,28,s*31,30,s*31,32);
  c.translate(layout.mx||0,my);c.scale(w/32,Math.min(1.1,w/31));
  const stroke=4.4*Math.min(1.55,32/w);
  if(style===5){
   c.beginPath();c.moveTo(-35,4);c.quadraticCurveTo(0,-22,35,4);c.lineTo(0,34);c.closePath();
   c.fillStyle=colors.beak||'#ffca4d';c.fill();c.strokeStyle=ink;c.lineWidth=4;c.stroke()
  }
  if(kind===5){
   oval(c,0,11,8+8*shock,10+8*shock,deep,stroke);
   oval(c,0,17+3*shock,4+4*shock,2+shock,rose)
  }else if(kind===6){
   line(c,ink,stroke,-7,0,16,0,3,9,16,18,-7,18)
  }else if(kind===7){
   c.rotate(.14*wave);
   line(c,ink,stroke,-31,6,-21,18,-13,6,-4,-6,4,6,13,19,21,6,27,-2,32,5)
  }else if(kind===4){
   const L=14+25*v,swing=8*Math.sin(t*.011);
   line(c,ink,stroke,-31,0,0,23,31,0);
   c.beginPath();c.moveTo(-16,9);c.quadraticCurveTo(-18+swing,L+15,swing,L+15);
   c.quadraticCurveTo(18+swing,L+15,16,9);c.quadraticCurveTo(0,15,-16,9);
   c.fillStyle=colors.tongue||rose;c.fill();c.strokeStyle=ink;c.lineWidth=stroke;c.stroke();
   line(c,'#b32254',stroke*.62,0,14,swing*.4,16,swing*.6,19+L*.22)
  }else{
   const h=kind===2?18+19*laugh:kind===3?3+10*v:9+16*lo;
   const width=kind===1?25+9*lo:32;
   c.rotate(kind===3?-.15*v:0);
   c.beginPath();c.moveTo(-width,0);c.quadraticCurveTo(0,8,width,0);
   c.bezierCurveTo(width-4,h*1.53,4-width,h*1.53,-width,0);c.closePath();
   c.fillStyle=colors.lip||deep;c.fill();c.strokeStyle=ink;c.lineWidth=stroke;c.stroke();
   c.save();c.clip();
   oval(c,0,h*1.36,21,h*.67,colors.tongue||'#ff8299');
   if(kind===2){c.fillStyle=white;c.fillRect(-23,0,46,9)}
   if(style===6||style===39||style===24){
    const fang=x=>{c.beginPath();c.moveTo(x-6,2);c.lineTo(x,14);c.lineTo(x+6,2);c.fillStyle=colors.fang||white;c.fill()};
    fang(15);if(style!==6)fang(-15)
   }
   c.restore()
  }
  c.restore()
 }
 function character(c,book,tints,state){
  const spec=book.features,colors={};
  for(const [key,id] of Object.entries(book.slots))if(tints[id])colors[key]=tints[id];
  c.save();c.translate(240+(spec.x||0),145);draw(c,spec,state.kind,state.time,colors,book.n);c.restore()
 }
 function custom(c,fit,state){
  const {points:[l,r,m],size}=fit;
  const a=Math.atan2(r[1]-l[1],r[0]-l[0]),dist=Math.hypot(r[1]-l[1],r[0]-l[0]),scale=size/100;
  const x=(l[0]+r[0])/2,y=(l[1]+r[1])/2;
  const unit=Math.max(9,dist)/88;
  const [u,v]=[(m[0]-x)/unit,(m[1]-y)/unit];
  c.save();c.translate(x,y);c.rotate(a);c.scale(unit,unit);
  draw(c,{dx:44,y:0,cheek:54,mx:Math.cos(a)*u+Math.sin(a)*v,my:Math.cos(a)*v-Math.sin(a)*u,w:32*scale,r:12.5*scale},state.kind,state.time,{},-2);
  c.restore()
 }
 return {configure,character,custom,draw,labels}
})();
