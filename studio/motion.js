// All motion is applied to the preview. The original picture never moves.
const Puppet=(()=>{
 const pi=Math.PI,sin=Math.sin,cos=Math.cos,clamp=x=>Math.max(0,Math.min(1,x));
 const ease=x=>x*x*(3-2*x);
 function choreography(n,t,mix){
  const a=2*pi*t,s=sin(a),b=cos(a),step=sin(2*a);
  const pose=Array.from({length:6},()=>({rot:0,tx:0,ty:0}));
  const part=(i,rot,ty=0,tx=0)=>{pose[i]={rot,tx,ty}};
  let turn=0,x=0,y=0,squash=0,fit=.76;
  switch(n){
   case 0:{
    const h=4*t*(1-t);
    fit=.70;y=.084-.19*h;squash=.14*Math.exp(-Math.min(t,1-t)*25)-.055*sin(pi*t);
    break;
   }
   case 1:turn=.23*s;x=.034*s;y=.018*step;fit=.69;break;
   case 2:turn=a;y=.026*b;fit=.87;break;
   case 3:{
    // Weight passes over one foot while the other swings through.
    x=.058*s;y=.06+.021*cos(2*a);turn=-.035*s;fit=.69;
    part(0,.08*sin(a-.35),3*step);
    part(1,-.55*b);part(2,.55*b);
    part(3,.50*b,-14*Math.max(0,s));part(4,-.50*b,14*Math.min(0,s));
    break;
   }
   case 4:case 5:{
    const flight=clamp((t-.18)/.60),h=4*flight*(1-flight);
    const load=t<.18?sin(pi*t/.18):t>.78?sin(pi*(t-.78)/.22):0;
    const tuck=n===5?sin(pi*flight)**2:0;
    turn=n===5?-2*pi*ease(flight):0;y=.116-.265*h+.038*load;
    fit=n===5?.62:.64;squash=.15*load-.065*sin(2*pi*flight);
    part(0,.06*load,7*load+5*tuck);
    part(1,1.41*h-1.92*tuck-.21*load);part(2,-pose[1].rot);
    part(3,.42*h+.54*tuck,-10*tuck);part(4,-pose[3].rot,-10*tuck);
    break;
   }
   case 6:
    part(0,-.1+.055*s);part(2,-1.54+.4*sin(2*a));turn=.045*s;
    break;
   case 7:
    fit=.69;turn=.13*s;x=.047*s;y=.035+.037*cos(2*a);
    part(0,.22*sin(a-.8),4*step);part(1,.63+.86*s);part(2,-.63+.86*s);
    part(3,.33+.46*s,-12*Math.max(0,s));part(4,-.33+.46*s,12*Math.min(0,s));
    break;
   case 8:
    for(let i=0;i<5;i++){
     const choice=mix[i],dir=i%2?1:-1;
     if(!choice)continue;
     if(!i){if(choice===1)part(i,.045*s,10*step);else part(i,.23*s,0,5*s)}
     else if(i<3)part(i,dir*(choice===1?1.36+.52*step:.71*s));
     else if(choice===1)part(i,dir*.99*(.5-.5*b),-6*(1-b));
     else part(i,dir*.51*s,-13*Math.max(0,dir*b));
    }
    fit=.73;
  }
  return {pose,turn,x,y,fit,squash}
 }
 function defaultPins(rect,template){
  const {x,y,w,h}=rect;
  return template?Friends.at.map(p=>p.slice()):
   [[.5,.21],[.12,.53],[.88,.53],[.32,.88],[.68,.88]].map(([u,v])=>[(x+u*w)/2,(y+v*h)/2]);
 }
 // A continuous deformation field for a single, flat hand drawing.
 // Calculate skin weights once, then invert the field on a coarse grid each frame.
 function skin(paper,rect,pins){
  const w=rect.w/2,h=rect.h/2,cx=rect.x/2+w/2,cy=rect.y/2+h/2;
  const side=Math.max(w,h,16)*1.46,x0=cx-side/2,y0=cy-side/2;
  const N=640,cell=8,K=N/cell,step=side/K;
  const canvas=document.createElement('canvas');canvas.width=canvas.height=N;
  const c=canvas.getContext('2d',{willReadFrequently:true});
  c.imageSmoothingQuality='high';
  c.drawImage(paper,-x0*N/side,-y0*N/side,480*N/side,480*N/side);
  const source=c.getImageData(0,0,N,N),src=new Uint32Array(source.data.buffer);
  const result=c.createImageData(N,N),dst=new Uint32Array(result.data.buffer);
  const width=Math.max(w,side*.28),height=Math.max(h,side*.28);
  const at=(u,v)=>[cx+u*w,cy+v*h];
  const pivots=[at(0,-.13),at(-.18,-.07),at(.18,-.07),at(-.09,.2),at(.09,.2)];
  const anchors=[...pins,at(0,.03),at(0,.17),at(-.11,.06),at(.11,.06)];
  const points=[];
  for(let j=0;j<=K;j++)for(let i=0;i<=K;i++){
   let x=x0+i*step,y=y0+j*step;
   const weights=anchors.map(([a,b])=>1/(((x-a)/width)**2+((y-b)/height)**2+.009)**2);
   const sum=weights.reduce((a,b)=>a+b);
   points.push({x,y,wt:weights.slice(0,5).map(v=>v/sum)})
  }
  const dx=new Float32Array(points.length),dy=new Float32Array(points.length);
  const sx=new Float32Array(points.length),sy=new Float32Array(points.length);
  function draw(stage,pose,texture){
   if(texture){
    c.clearRect(0,0,N,N);c.save();c.scale(N/side,N/side);c.translate(-x0,-y0);texture(c);c.restore();
    src.set(new Uint32Array(c.getImageData(0,0,N,N).data.buffer))
   }
   const bones=pivots.map(([x,y],i)=>{
    const v=pose[i],angle=v.rot*(i===0?.85:i<3?.35:.63);
    return {x,y,c:0,s:angle,tx:v.tx*w/400,ty:v.ty*h/405}
   });
   for(let k=0;k<points.length;k++){
    const {x,y,wt}=points[k];let u=0,v=0;
    for(let i=0;i<5;i++){
     const b=bones[i],ax=x-b.x,ay=y-b.y;
     u+=wt[i]*(b.c*ax-b.s*ay+b.tx);v+=wt[i]*(b.s*ax+b.c*ay+b.ty)
    }
    dx[k]=u/step;dy[k]=v/step
   }
   // Trace points through small increments of the velocity field. Adjacent
   // areas follow the same continuous flow even when the hand is raised high.
   for(let j=0,k=0;j<=K;j++)for(let i=0;i<=K;i++,k++){
    let u=i,v=j;
    for(let r=0;r<10;r++){
     if(u<0||u>=K||v<0||v>=K)break;
     const ox=Math.floor(u),oy=Math.floor(v),a=u-ox,b=v-oy,l=oy*(K+1)+ox,m=l+K+1;
     const xx=dx[l]+a*(dx[l+1]-dx[l]),xy=dx[m]+a*(dx[m+1]-dx[m]);
     const yx=dy[l]+a*(dy[l+1]-dy[l]),yy=dy[m]+a*(dy[m+1]-dy[m]);
     u-=(xx+b*(xy-xx))*.1;v-=(yx+b*(yy-yx))*.1
    }
    sx[k]=u*cell;sy[k]=v*cell
   }
   for(let j=0,d=0;j<N;j++){
    const f=(j%cell)/cell;
    let p=Math.floor(j/cell)*(K+1),q=p+K+1;
    let x=sx[p]*(1-f)+sx[q]*f,y=sy[p]*(1-f)+sy[q]*f;
    for(let i=0;i<K;i++){
     p++;q++;const ex=sx[p]*(1-f)+sx[q]*f,ey=sy[p]*(1-f)+sy[q]*f;
     const ix=(ex-x)/cell,iy=(ey-y)/cell;
     for(let a=0;a<cell;a++,x+=ix,y+=iy){
      if(x<0||x>=N-1||y<0||y>=N-1){dst[d++]=0;continue}
      const xi=x|0,yi=y|0,o=yi*N+xi,L=src[o],R=src[o+1],B=src[o+N],D=src[o+N+1];
      if(L===R&&B===D&&L===B){dst[d++]=L;continue}
      const fx=x-xi,fy=y-yi,al=(1-fx)*(1-fy)*(L>>>24),ar=fx*(1-fy)*(R>>>24),ab=(1-fx)*fy*(B>>>24),ad=fx*fy*(D>>>24);
      const sum=al+ar+ab+ad;
      if(sum<1){dst[d++]=0;continue}
      const red=(al*(L&255)+ar*(R&255)+ab*(B&255)+ad*(D&255))/sum;
      const green=(al*(L>>8&255)+ar*(R>>8&255)+ab*(B>>8&255)+ad*(D>>8&255))/sum;
      const blue=(al*(L>>16&255)+ar*(R>>16&255)+ab*(B>>16&255)+ad*(D>>16&255))/sum;
      dst[d++]=(sum+.5)<<24|(blue+.5)<<16|(green+.5)<<8|(red+.5)|0
     }
     x=ex;y=ey
    }
   }
   c.putImageData(result,0,0);stage.drawImage(canvas,x0,y0,side,side)
  }
  return draw
 }
 function rig(paper,rect,model,tints,pins){
  const vector=model!==null&&!pins;
  const {x,y,w,h}=rect,cx=(x+w/2)/2,cy=(y+h/2)/2;
  let warp,animatedTexture=false;
  return function(stage,n,time,mix,expression=null,still=false){
   const t=(time/[940,1030,1710,1090,1430,1680,1460,1040,1420][n])%1;
   const z=still?choreography(8,0,[0,0,0,0,0]):choreography(n,t,mix),size=stage.canvas.width;
   let span=Math.max(w,h)/2;
   if(!still&&n===2)span=Math.hypot(w,h)/2;
   if(!still&&n===5&&!vector)span=Math.hypot(w,h)/2;
   if(!vector&&n!==2&&n!==5)span=Math.max(span,(Math.abs(cos(z.turn))*w+Math.abs(sin(z.turn))*h)/2*(n===1?.92:0));
   const scale=Math.min(6,size*z.fit/span);
   stage.clearRect(0,0,size,size);stage.save();
   stage.translate(size*(.5+z.x),size*(.5+z.y));
   stage.rotate(z.turn);stage.scale(scale*(1+z.squash),scale*(1-z.squash));stage.translate(-cx,-cy);
   stage.imageSmoothingEnabled=true;
   if(animatedTexture&&!expression?.kind)warp=null;
   animatedTexture=!!expression?.kind;
   if(vector)Friends.draw(stage,model,tints,z.pose,expression);
   else if(expression?.kind){
    // Project expressions onto the very same moving surface as the drawing.
    // This keeps the eyes on the face during nods, spins and combined moves.
    const texture=c=>{
     if(model!==null)Friends.draw(c,model,tints,null,expression);
     else{
      c.drawImage(expression.clean||paper,0,0,480,480);
      Faces.custom(c,expression.fit,expression)
     }
    };
    if(still||n<3||(n===8&&!mix.some(Boolean)))texture(stage);
    else {warp??=skin(paper,rect,pins||defaultPins(rect,false));warp(stage,z.pose,texture)}
   }
   else if(still||n<3||(n===8&&!mix.some(Boolean)))stage.drawImage(paper,0,0,480,480);
   else {warp??=skin(paper,rect,pins||defaultPins(rect,false));warp(stage,z.pose)}
   stage.restore()
  }
 }
 return {rig,defaultPins}
})();
