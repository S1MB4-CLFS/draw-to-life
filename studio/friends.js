// Original colouring pages. A region has its own stable paint slot and belongs
// to a rotating part. All geometry is in 480 x 480 drawing coordinates.
const Friends=(()=>{
 const names=['Puddle','Pip','Biscuit','Mochi','Sprout','Pebble','Ziggy','Bubbles'];
 const types=['Frog','Robot','Bunny','Cat','Dragon','Penguin','Monster','Bear'];
 const ink='#101010',white='#ffffff';
 const at=[[240,144],[91,302],[389,302],[173,413],[307,413]];
 const pivots=[[240,224],[176,253],[304,253],[201,337],[279,337],[240,294]];
 const order=[3,4,1,2,5,0];
 names.push(...ColourBook.names);types.push(...ColourBook.labels);
 function blueprint(n){
  if(n>=8)return ColourBook.create(n);
  const regions=[],layers=Array.from({length:6},()=>[]);
  let part=5;
  const add=(path,fill=white,width=5.3)=>{
   let a={path:typeof path==='string'?new Path2D(path):path,fill,width,id:regions.length,part};
   regions.push(a);layers[part].push(a)
  };
  function oval(x,y,rx,ry,fill=white,w=5.3,ang=0){
   const p=new Path2D();p.ellipse(x,y,rx,ry,ang,0,Math.PI*2);p.closePath();add(p,fill,w)
  }
  function box(x,y,w,h,r,fill=white,line=5.3){
   let p=new Path2D();p.roundRect(x,y,w,h,r);add(p,fill,line)
  }
  const mark=(path,w=4)=>add(path,null,w);
  const pupil=(x,y,r)=>{oval(x,y,r,r*1.15,ink,0);oval(x-r*.28,y-r*.38,r*.32,r*.31,white,0)};
  const cheeks=(y,dx=64)=>{for(const s of [-1,1])oval(240+s*dx,y,14,7,white,3.3)};
  function face(y,dx=47){
   pupil(240-dx,y,10);pupil(240+dx,y,10);cheeks(y+17,dx+16);
   mark('M225 '+(y+16)+'q15 17 30 0',4.5)
  }
  // Mirror by reflecting the control points once, never by reflecting someone's artwork.
  function mirror(from,to){
   for(const a of layers[from]){
    const p=new Path2D();p.addPath(a.path,{a:-1,b:0,c:0,d:1,e:480,f:0});
    part=to;add(p,a.fill,a.width)
   }
  }
  part=3;
  if(n===1){
   box(165,310,55,103,18);mark('M167 364h51M167 380h51',4);
   add('M215 401v32q0 6-9 6h-68q-13 0-11-12 2-33 40-33h37q11 0 11 7Z');mark('M129 425h84')
  }else{
   add('M183 312Q149 349 155 397Q157 428 193 413L227 335Z');
   if(n===0)add('M205 396C221 435 191 447 144 438C112 434 115 412 137 416C99 392 132 383 148 401C130 371 167 375 168 395Q189 381 205 396Z');
   else{oval(171,415,48,25,white,5.3,.06);if(n!==5)mark('M147 434q-2-11 3-14m14 18q-2-12 3-17',3.5)}
  }
  mirror(3,4);
  part=1;
  if(n===1){
   add('M175 227Q126 214 106 259L82 289L118 311Q135 274 171 275Z');mark('M127 239l24 35M110 256l23 35');
   add('M115 279C80 255 46 294 68 327L84 308L96 316L89 339C125 340 143 304 115 279Z')
  }else if(n===0){
   add('M162 227Q126 231 103 277C80 267 70 278 89 291C52 280 46 306 83 306C52 321 77 338 100 318C102 341 122 326 121 304Q155 274 183 273Z')
  }else if(n===5){
   add('M174 223Q120 214 71 299C48 338 139 322 188 265Z')
  }else{
   add('M166 226C129 222 82 260 73 288C60 335 115 342 129 302L192 270Z');
   if(n===2||n===6)mark('M94 263q19 1 36 35');
   else mark('M76 307l11-5m-3 15 10-8',3.5)
  }
  mirror(1,2);
  part=5;
  if(n===1){
   box(154,210,172,146,32);box(182,251,116,66,12,white,4);
   add('M240 304C227 292 203 283 218 270Q230 263 240 276Q250 263 262 270C277 283 253 292 240 304Z',white,3.5);
   [208,240,272].forEach(x=>oval(x,336,6,6,white,3))
  }else{
   add('M181 206C127 238 114 358 183 369Q237 381 297 369C366 355 351 233 296 206Z');
   if(n===2||n===6){
    add('M156 223Q130 250 138 281L160 286L152 331Q235 353 328 331L320 286L342 281Q350 250 324 223Z');
    add('M240 245L252 269L280 273L260 292L265 319L240 306L215 319L220 292L200 273L228 269Z',white,4)
   }else{
    oval(240,301,61,58,white,4.5);
    if(n===0){oval(206,268,5,5,white,3);oval(219,260,4,4,white,3);mark('M233 324q7 5 14 0',3.5)}
    if(n===4){
     add('M184 278Q240 296 296 278A61 58 0 0 0 184 278Z',white,0);
     const stripe=(p,line)=>{add(p,white,0);mark(line,4)};
     stripe('M184 278Q240 296 296 278Q300 289 300 302Q240 323 180 302Q180 289 184 278Z','M184 278Q240 296 296 278');
     stripe('M180 302Q240 323 300 302Q300 316 294 327Q240 347 186 327Q180 316 180 302Z','M180 302Q240 323 300 302');
     mark('M186 327Q240 347 294 327',4);oval(240,301,61,58,null,4.5)
    }
    if(n===3||n===7){add('M165 207Q240 237 315 207L311 240Q240 264 169 240Z');oval(240,246,15,15);mark('M230 250h20M240 250v8',3.5)}
   }
  }
  part=0;
  if(n===0){
   add('M136 130C103 50 201 25 217 96Q240 91 263 96C279 25 377 50 344 130C398 201 327 237 240 236C153 237 82 201 136 130Z');
   for(const s of [-1,1]){
    oval(240+s*67,108,31,32,white,4);pupil(240+s*65,111,14);
    oval(240+s*82,176,18,10,white,3.5)
   }
   mark('M230 147v4m20-4v4',5);add('M193 174Q240 192 287 174Q280 214 240 214Q200 214 193 174Z',white,4.5);
   add('M212 205Q240 188 268 205Q259 214 240 214Q221 214 212 205Z',white,3.5)
  }else if(n===1){
   mark('M239 89V50',7);oval(239,43,16,16);
   box(95,125,50,66,15);box(335,125,50,66,15);
   box(118,79,244,153,39);box(142,104,196,87,25,white,4.7);
   pupil(192,145,14);pupil(288,145,14);mark('M223 157q17 19 34 0',4.5);mark('M207 211h65',5)
  }else if(n===2){
   add('M154 133C77 1 177-27 216 108Q240 103 264 108C303-27 403 1 326 133C389 277 91 277 154 133Z');
   for(const s of [-1,1])oval(240+65*s,70,13,37,white,4,.35*s);
   face(163,43);oval(240,173,7,5,ink,0)
  }else if(n===3){
   add('M136 135L139 55Q141 37 159 52L207 91Q240 85 273 91L321 52Q339 37 341 55L344 135C413 268 67 268 136 135Z');
   add('M154 108L156 72L184 98Z',white,4);add('M326 108L324 72L296 98Z',white,4);
   pupil(188,149,12);pupil(292,149,12);cheeks(173,76);
   mark('M222 180q11 11 18-5 7 16 18 5M165 189l-42 8m42-19-47-7m197 18 42 8m-42-19 47-7');
   add('M232 166q8-5 16 0l-8 8Z',ink,3)
  }else if(n===4){
   add('M173 125Q102 114 98 66Q166 58 194 101M307 125Q378 114 382 66Q314 58 286 101Z');
   for(const s of [-1,1])oval(240+s*57,77,19,40,white,5,s*.5);
   add('M152 154C119 30 361 30 328 154C390 251 90 251 152 154Z');
   pupil(192,127,11);pupil(288,127,11);oval(240,185,77,48);mark('M209 173v4m62-4v4M213 196q27 21 54 0',5)
  }else if(n===5){
   add('M124 175C124 12 356 12 356 175Q349 240 240 234Q131 240 124 175Z');
   add('M149 167C149 80 226 86 240 126C254 86 331 80 331 167C331 243 149 243 149 167Z',white,4.3);
   pupil(194,152,11);pupil(286,152,11);add('M212 175Q240 150 268 175L240 196Z',white,4)
  }else if(n===6){
   add('M169 105Q111 94 137 35Q154 72 193 68M311 105Q369 94 343 35Q326 72 287 68Z');
   add('M116 171C109 20 371 20 364 171C365 260 115 260 116 171Z');
   oval(240,126,47,46);pupil(240,126,23);cheeks(166,84);
   mark('M193 181Q240 208 287 181');add('M266 191l16-7-2 22Z',white,3.8)
  }else{
   for(const s of [-1,1]){oval(240+86*s,100,41,41);oval(240+86*s,100,24,24,white,4)}
   oval(240,153,113,85);pupil(193,139,11);pupil(287,139,11);
   oval(240,182,45,32,white,4);oval(240,172,14,10,ink,0);mark('M240 180v6m-18 4q11 9 18-4 7 13 18 4')
  }
  return {n,layers,regions}
 }
 const cache=[];
 function get(n){return cache[n]??(cache[n]=Faces.configure(blueprint(n)))}
 function draw(c,model,tints={},pose=null,expression=null){
  const book=get(model);
  c.save();c.lineJoin='round';c.lineCap='round';c.strokeStyle=ink;
  for(const j of order){
   c.save();const [x,y]=pivots[j];
   if(pose){const a=pose[j];c.translate(x+a.tx,y+a.ty);c.rotate(a.rot);c.translate(-x,-y)}
   for(const a of book.layers[j]){
    if(j===0&&expression?.kind&&book.omit.has(a.id))continue;
    if(a.fill){c.fillStyle=tints[a.id]||a.fill;c.fill(a.path)}
    if(a.width){c.lineWidth=a.width;c.stroke(a.path)}
   }
   if(j===0&&expression?.kind)Faces.character(c,book,tints,expression);
   c.restore()
  }
  c.restore()
 }
 function hit(c,model,x,y){
  const book=get(model);
  for(const j of [...order].reverse()){
   const layer=book.layers[j];
   for(let k=layer.length-1;k>=0;k--){
    const a=layer[k];if(a.fill&&c.isPointInPath(a.path,x,y))return a.id
   }
  }
  return -1
 }
 return {names,types,at,pivots,draw,hit,get}
})();
