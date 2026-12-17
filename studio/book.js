// Each template has persistent colour slots. Head coordinates start at the
// centre of the face, with left and right mirrored around the vertical axis.
const ColourBook=(()=>{
 const shelves=['Favourites','Pets','Wild ones','Ocean','Tiny wings','Yummy','Magic','Playtime'];
 const labels=[
  'Puppy','Kitten','Hamster','Floppy bunny','Chick','Mouse','Pony','Duckling',
  'Panda','Tiger','Lion','Elephant','Koala','Giraffe','Fox','Monkey',
  'Shark','Whale','Jellyfish','Octopus','Pufferfish','Starfish','Crab','Turtle',
  'Butterfly','Bumblebee','Ladybird','Moth','Dragonfly','Parrot','Owl','Bat',
  'Ice cream','Cupcake','Strawberry','Doughnut','Watermelon','Apple','Pineapple','Popcorn',
  'Unicorn','Wizard','Dinosaur','Ghost','Alien','Mushroom','Fairy','Yeti',
  'Sun','Moon','Rainbow','Flower','Rocket','Train','Treasure','Snowman'
 ];
 const names=['Buddy','Toffee','Crumbs','Flopsy','Sunny','Squeak','Pippin','Ducky',
 'Bamboo','Stripes','Roary','Peanut','Coco','Speckle','Rusty','Banjo',
 'Nibbles','Blue','Jiggle','Inky','Puff','Coral','Snippy','Clover',
 'Flutter','Zippy','Dot','Velvet','Flash','Rio','Hoot','Midnight',
 'Scoop','Sprinkles','Berry','Glaze','Melon','Pipkin','Goldie','Pop',
 'Wish','Merlin','Rex','Boo','Orbit','Button','Twinkle','Snowball',
 'Ray','Luna','Skye','Daisy','Nova','Choo Choo','Ruby','Frosty'];
 const white='#ffffff',ink='#101010';
 function create(n){
  const id=n-8,s=id>>3,k=id%8;
  const regions=[],layers=Array.from({length:6},()=>[]);
  let part=3,ox=0,oy=0,dir=1;
  function p(d,fill=white,width=5){
   let path=new Path2D();path.addPath(typeof d==='string'?new Path2D(d):d,{a:dir,b:0,c:0,d:1,e:ox,f:oy});
   const a={path,fill,width,id:regions.length,part};layers[part].push(a);regions.push(a);return a.id
  }
  const line=(d,w=4)=>p(d,null,w);
  function o(x,y,rx,ry=rx,a=0,f=white,w=5){
   const q=new Path2D();q.ellipse(x,y,rx,ry,a,0,Math.PI*2);q.closePath();return p(q,f,w)
  }
  function box(x,y,w,h,r=12){const d=new Path2D();d.roundRect(x,y,w,h,r);return p(d)}
  function star(x,y,r,m=5,ratio=.53,rot=0){
   const q=new Path2D();
   for(let i=0;i<m*2;i++){
    let a=rot+i*Math.PI/m,v=r*(i%2?ratio:1);
    q[i?'lineTo':'moveTo'](x+v*Math.sin(a),y-v*Math.cos(a))
   }q.closePath();return p(q)
  }
  function both(fn){dir=1;fn();dir=-1;fn();dir=1}
  const heart=(x,y,t=1)=>{
   let q=new Path2D();q.addPath(new Path2D('M0 22C-64 -15 -18 -45 0 -20C18 -45 64 -15 0 22Z'),{a:t,b:0,c:0,d:t,e:x,f:y});p(q)
  };
  function leaf(x,y,r,ang){o(x,y,r,r*.5,ang)}
  function roundHead(w=109,h=91,y=0){o(0,y,w,h)}
  function nose(y=24,w=11){return o(0,y,w,w*.65,0,ink,2)}
  function ears(x,y,rx,ry,ang=0){both(()=>{o(x,y,rx,ry,ang);o(x,y+3,rx*.57,ry*.61,ang)})}
  const spec={dx:43,y:-2,my:40,w:27,r:12,cheek:65};
  function eyes(dx,y,my,w=27,r=12){Object.assign(spec,{dx,y,my,w,r,cheek:dx+21})}
  // Shoes, paws, flippers and boots are all independent from the body.
  for(let side=0;side<2;side++){
   part=3+side;ox=240;oy=0;dir=side?-1:1;
   if(s===2&&k===2){
    p('M-79 333Q-78 363 -96 385T-83 438Q-64 451 -55 433Q-88 408 -65 385L-36 350Z');
    p('M-36 342Q-55 386 -32 407Q-16 425 -30 442Q-40 455 -50 440Q-40 426 -58 410Q-80 387 -64 339Z')
   }else if(s===2&&k===3){
    p('M-72 327C-85 449 -134 365 -119 415C-102 464 -35 438 -34 338Z');
    p('M-42 333Q-41 397 -62 418C-91 462 -4 458 -7 412L-12 338Z')
   }else{
    p('M-78 311Q-92 354 -76 410L-29 403Q-38 373 -12 341Z');
    if(s===2||s===3&&k>4){
     p('M-39 389C-59 398 -84 378 -98 395L-136 429Q-124 419 -102 436Q-86 422 -63 441Q-46 433 -28 440Z');
     line('M-81 404L-101 431M-59 406L-65 432',3.4)
    }else if([0,1,3].includes(s)||id===42||id===47){
     o(-65,412,47,29,-.12);line('M-90 435q-6-11 0-19m19 23q-5-10 1-18',3.5)
    }else{
     p('M-25 384L-88 384L-86 401Q-129 397 -126 431Q-124 444 -97 441H-33Q-22 441 -22 427Z');
     line('M-124 426H-23M-81 393H-63M-81 401H-63',3.5)
    }
   }
   part=1+side;
   if(s===2&&k===6){
    p('M-70 237Q-137 218 -144 277L-108 298L-65 266Z');
    p('M-116 288C-190 282 -204 221 -174 207L-155 240L-131 203Q-96 219 -112 271Z')
   }else if(s===3&&k<5||id===46||id===31){
    if(id===31){p('M-74 242Q-108 177 -204 191Q-196 294 -134 345Q-128 302 -89 303Z');line('M-83 249Q-155 228 -180 205M-94 261L-143 303')}
    else{
     p('M-53 235C-224 81 -240 261 -163 280C-225 370 -106 391 -63 305Z');
     if(k===4){o(-142,226,55,20,.45);o(-135,313,44,17,-.44)}
     else{o(-153,226,31,38,-.65);o(-139,319,28,23,-.42);o(-115,274,12);o(-182,254,8)}
    }
    p('M-66 252Q-138 257 -128 319Q-112 346 -92 319L-63 293Z')
   }else if(s===2||id===4||id===7||id===29||id===30){
    p('M-66 231Q-157 219 -189 318Q-174 352 -107 309L-62 279Z');
    line('M-167 329L-142 306M-142 324L-126 308',3.6)
   }else{
    p('M-71 226Q-131 212 -174 286C-204 343 -126 357 -111 301L-61 272Z');
    if(s>=4&&id!==47){p('M-142 248L-104 289L-65 275L-68 219Q-119 206 -142 248Z');line('M-133 240L-96 280')}
    else line('M-169 326q-1-8 6-14m6 20q-1-8 6-14',3.6)
   }
  }
  part=5;ox=240;oy=0;dir=1;
  if(s===0&&k===1||id===14||id===15||id===42){
   p('M56 311Q123 346 133 301C138 236 213 270 177 333Q148 390 62 351Z');
   line('M135 294Q150 312 185 311')
  }
  if(s===3&&k===1){
   o(0,283,89,100);p('M-88 265Q0 286 88 265L88 295Q0 315 -88 295Z');p('M-83 317Q0 341 83 317L69 346Q0 369 -69 346Z')
  }else if(id===32){
   p('M-80 213L-46 369Q0 388 46 369L80 213Z');line('M-63 257L46 361M-73 219L59 331M-20 216L70 299M-49 322L48 222M-67 291L9 219M-34 371L64 264')
  }else if(id===33||id===39){
   p('M-105 209L-78 363Q0 393 78 363L105 209Z');
   for(let j=-1;j<=1;j++)p('M'+(j*61-16)+' 222L'+(j*46-12)+' 368h24L'+(j*61+16)+' 222Z')
   if(k===7)star(0,294,42);else heart(0,296,1.22)
  }else if(id===52){
   p('M-80 231L-144 341L-71 322L0 377L71 322L144 341L80 231Z');box(-74,190,148,165,36);o(0,285,43);o(0,285,30);box(-58,347,116,28)
  }else if(s===5&&[1,6].includes(k)){
   p('M-56 195Q-83 271 -126 350Q0 396 126 350Q83 271 56 195Z');
   p('M-92 291Q0 318 92 291L102 316Q0 349 -102 316Z');star(0,281,37);both(()=>star(61,344,12,4))
  }else if(id===43){
   p('M-75 198Q-121 240 -121 376Q-87 332 -56 378Q-32 349 0 378Q32 349 56 378Q87 332 121 376Q121 240 75 198Z');heart(0,280,1.4)
  }else{
   o(0,277,101,101);
   if(s===0||s===1||s===2||s===3||id===47||id===55){
    if(id===55){box(-102,219,204,36,17);box(42,238,33,85);o(0,283,10);o(0,326,10)}
    else if(id===10||id===26){both(()=>{o(44,273,17);o(68,310,13);o(31,342,11)});line('M0 224V376')}
    else if(id===23){p('M0 239L60 265L59 317L0 350L-59 317L-60 265Z');line('M0 239V206M0 350V377M59 317L86 328M-59 317L-86 328M60 265L96 247M-60 265L-96 247')}
    else{o(0,297,63,62);if(k===1||k===5)heart(0,300,.95);else if(s===2||k===6)star(0,300,39);else line('M-7 321Q0 329 7 321')}
   }else{
    p('M-81 259Q0 280 81 259L90 330Q0 363 -90 330Z');
    if(k%2)heart(0,311,1.08);else star(0,304,45)
   }
  }
  part=0;ox=240;oy=145;dir=1;
  switch(id){
   case 0:
    both(()=>o(101,-12,42,86,-.34));roundHead();
    o(-45,-5,35,43,.18);o(0,37,53,41);nose(16,16);eyes(44,-11,38,30);break;
   case 1:
    p('M-98 -44L-105 -113L-43 -79Q0 -91 43 -79L105 -113L98 -44C188 134 -188 134 -98 -44Z');
    both(()=>{p('M65 -66L91 -91L86 -47Z');line('M77 22L136 15M78 35L132 50')});
    p('M-23 -82L-14 -47L0 -83L14 -47L23 -82Q0 -88 -23 -82Z');nose(15);eyes(43,-10,31);break;
   case 2:
    ears(79,-67,32,35);roundHead(120,91);both(()=>o(79,29,42,40));nose(10);eyes(44,-15,31,25);break;
   case 3:
    both(()=>{o(91,0,46,109,-.35);o(99,12,27,81,-.35)});roundHead(94,84);nose(10);eyes(43,-16,29,24);break;
   case 4:
    p('M-34 -64Q-69 -142 -8 -91Q-4 -160 23 -97Q89 -125 38 -62Z');
    roundHead(110,90);p('M-24 17L0 6L24 17L0 31Z');eyes(42,-12,44,25);break;
   case 5:
    ears(88,-59,59,60);roundHead(102,87);both(()=>line('M68 22L132 0M69 30L134 36M65 38L117 66',3));
    nose(13,14);eyes(40,-10,35,26);break;
   case 6:
    ears(66,-74,23,51,.39);roundHead(89,104);
    p('M-84 -47Q-65 -132 54 -83L90 -45L34 -58Q32 -23 -16 -9L0 -43Q-26 -24 -84 -47Z');
    o(0,50,77,50);both(()=>o(34,29,5,7));eyes(42,-6,55,32);break;
   case 7:
    roundHead(101,92);o(0,39,78,38);both(()=>o(17,15,4,3));eyes(43,-19,30,53,14);break;
   case 8:
    both(()=>o(81,-68,40));roundHead(118,92);
    both(()=>o(48,-9,36,43,.58));nose(21,14);eyes(48,-9,43,26);break;
   case 9:
    ears(83,-68,34,37);roundHead(114,91);
    both(()=>{p('M98 -47L72 -27L107 -32Z');p('M112 -8L78 4L113 15Z')});
    p('M-28 -88L-17 -47L0 -79L17 -47L28 -88Q0 -94 -28 -88Z');o(0,38,54,38);nose(16,15);eyes(45,-12,37);break;
   case 10:
    for(let i=0;i<12;i++){const a=i*Math.PI/6;o(104*Math.cos(a),85*Math.sin(a),34,38,a)}
    ears(74,-55,29,30);roundHead(99,86);o(0,37,51,36);nose(15,15);eyes(44,-12,36);break;
   case 11:
    ears(101,-3,68,87);roundHead(104,90);eyes(43,-20,14,30);
    p('M-21 48Q-32 127 50 111Q95 98 75 51Q57 39 46 57Q47 80 20 76L19 47');
    line('M-20 58L15 58M-17 72L6 72M49 67L77 63');break;
   case 12:
    ears(94,-49,52,54);roundHead(110,91);o(0,6,22,28,0,ink,3);eyes(51,-10,44,27);break;
   case 13:
    both(()=>{box(32,-113,17,59,8);o(40,-112,17);leaf(94,-62,47,-.55)});
    roundHead(92,98);o(0,49,85,48);o(-27,-59,19,22);o(28,-65,20,14);
    both(()=>o(29,28,6,7));eyes(42,-9,51,33);break;
   case 14:
    p('M-111 -17L-118 -118L-45 -72Q0 -87 45 -72L118 -118L111 -17L142 11L0 96L-142 11Z');
    both(()=>p('M62 -61L102 -92L95 -31Z'));
    p('M-138 11Q-34 -12 0 22Q34 -12 138 11L0 96Z');nose(18,15);eyes(46,-20,39,26);break;
   case 15:
    ears(110,-4,39,44);roundHead(108,98);
    p('M0 -41C-60 -116 -120 -11 -70 18C-102 110 102 110 70 18C120 -11 60 -116 0 -41Z');
    both(()=>o(9,11,3,5));eyes(43,-13,31,32);break;
   case 16:
    p('M-53 -53Q-18 -124 67 -132Q35 -98 44 -58Z');roundHead(126,88);
    p('M-105 47Q0 -25 105 47Q0 127 -105 47Z');
    both(()=>{line('M92 -16L99 0M103 -18L110 -2');p('M29 26L41 49L51 28Z')});eyes(52,-13,31,22);break;
   case 17:
    both(()=>p('M5 -64C-14 -126 84 -158 78 -111C65 -86 31 -133 5 -64Z'));
    p('M-4 -61Q-23 -115 0 -132Q23 -130 -4 -61Z');roundHead(127,81);
    both(()=>line('M68 50Q46 65 16 69',3));eyes(54,-6,28,35);break;
   case 18:
    p('M-123 25C-133 -135 133 -135 123 25Q125 85 80 67Q52 96 27 71Q0 98 -27 71Q-52 96 -80 67Q-125 85 -123 25Z');
    o(-50,-52,23,13,-.5);o(-14,-66,9);o(63,-40,13);eyes(48,3,36,31);break;
   case 19:
    both(()=>p('M70 50C190 98 163 -37 127 5Q140 34 91 16Z'));
    roundHead(107,94);o(-32,-61,16);o(2,-43,9);o(34,-67,12);o(0,38,44,33);
    eyes(48,-10,31,24);break;
   case 20:
    star(0,0,132,15,.68);roundHead(98,86);both(()=>{o(60,-44,11);o(78,-26,8)});eyes(39,0,32,27);break;
   case 21:
    p('M-34 -58Q0 -175 34 -58Q203 -62 68 23Q125 170 0 84Q-125 170 -68 23Q-203 -62 -34 -58Z');
    o(0,-63,10);both(()=>{o(86,-29,9);o(52,76,9)});eyes(35,-4,31,23);break;
   case 22:
    both(()=>{box(37,-86,23,82);o(49,-78,31)});
    roundHead(114,73,9);both(()=>o(73,24,16,10));eyes(49,-78,12,36,14);break;
   case 23:
    roundHead(119,88);both(()=>{o(88,-16,13);o(95,12,9);o(33,-50,17)});o(0,-65,11);eyes(46,-4,32,37);break;
   case 24:case 25:case 26:case 27:case 28:{
    both(()=>{line(k===3?'M31 -61Q63 -127 110 -119':'M23 -56Q35 -103 68 -110',5);
     if(k===3){leaf(76,-104,38,-.32);line('M52 -95L98 -112',3)}
     else o(67,-111,k===0?16:11)});
    if(k===4){roundHead(100,77);both(()=>o(52,-23,48,48));eyes(52,-23,36,27,20)}
    else{
     roundHead([93,102,89,99][k],[84,82,88,81][k]);
     if(k===0){star(0,-59,18,4);both(()=>o(65,-32,8))}
     if(k===1){both(()=>p('M21 -80L37 -42L49 -71Z'));line('M-8 -80L0 -60L8 -80')}
     if(k===2){o(0,-55,16);both(()=>o(46,-45,11))}
     if(k===3){both(()=>o(43,-6,34,35))}
     eyes(40,-4,31,28,k===3?16:12)
    }break
   }
   case 29:
    leaf(-46,-86,49,.7);leaf(-13,-92,42,1.42);roundHead();
    both(()=>o(49,-9,41,42));p('M-21 25Q-10 -25 24 24L0 38Z');eyes(48,-11,45,21);break;
   case 30:
    p('M-112 -109L-58 -77Q0 -93 58 -77L112 -109L106 -47C165 132 -165 132 -106 -47Z');
    both(()=>o(50,-13,47));p('M-14 20L0 12L14 20L0 34Z');eyes(50,-13,44,22,21);break;
   case 31:
    ears(67,-57,32,68,.45);roundHead(108,88);eyes(44,-10,24,35);break;
   case 32:
    o(-45,-47,64);o(45,-47,64);o(0,-89,36);line('M0 -117Q-1 -138 30 -137');
    p('M-106 7Q-93 -100 0 -70Q100 -90 110 14C137 58 96 81 74 70Q38 106 0 76Q-43 108 -78 72C-138 84 -137 28 -106 7Z');
    eyes(42,4,33,28);break;
   case 33:
    p('M-86 28Q-134 2 -74 -35Q-97 -81 -10 -84Q22 -89 22 -110Q91 -88 75 -35Q120 -10 97 37Z');
    p('M-83 -35Q-83 -71 18 -71Q112 -71 84 -34Q124 -16 114 61Q84 90 57 65Q36 102 0 74Q-36 102 -57 65Q-84 90 -114 61Q-124 -16 -83 -35Z');
    o(-15,-99,24);line('M-16 -116Q-15 -130 0 -135');both(()=>{box(69,-26,14,25,7);o(22,-46,7)});eyes(45,5,33,27);break;
   case 34:
    p('M0 -78C-232 -103 -52 108 0 102C52 108 232 -103 0 -78Z');
    p('M0 -52L-61 -37L-41 -64L-96 -82L-34 -87L-62 -119L-13 -98L0 -132L13 -98L62 -119L34 -87L96 -82L41 -64L61 -37Z');
    both(()=>{o(80,-25,5,8);o(68,20,5,8);o(30,62,5,8)});eyes(40,-9,24,27);break;
   case 35:
    roundHead(112,109,-6);
    p('M-90 27Q-132 -12 -88 -51Q-75 -103 -18 -93Q30 -117 66 -76Q120 -51 95 -5Q102 64 60 43Q0 101 -46 48Q-95 72 -90 27Z');
    o(0,-44,29,25);both(()=>{o(64,-41,7,14,.61);o(78,-9,11,5,-.5);o(39,72,6,13,-.62)});
    eyes(44,-1,28,28);break;
   case 36:
    p('M0 -111L158 25Q0 161 -158 25Z');p('M0 -111L140 11Q0 131 -140 11Z');
    p('M0 -111L125 -2Q0 105 -125 -2Z');both(()=>{o(22,-56,4,7,.18);o(81,3,5,8,.29)});
    eyes(45,-12,17,28,10);break;
   case 37:
    p('M-4 -60Q-4 -101 17 -122L31 -112Q9 -94 9 -57Z');leaf(-34,-98,44,.41);
    p('M0 -73C-145 -124 -128 36 -65 84Q-43 106 0 86Q43 106 65 84C128 36 145 -124 0 -73Z');
    o(-58,-42,20,10,-.68);eyes(44,-5,31);break;
   case 38:
    p('M0 -39L-89 -93L-43 -83L-69 -126L-20 -90L0 -138L20 -90L69 -126L43 -83L89 -93Z');
    box(-87,-70,174,174,58);line('M-72 -49L-37 -29L0 -50L37 -29L72 -49M-69 69L-35 84L0 69L35 84L69 69');
    eyes(40,5,33,27);break;
   case 39:
    for(let i=0;i<5;i++)o(-78+i*39,-68+(i-2)**2*5,37,43);
    p('M-99 50C-147 14 -104 -38 -81 -36Q-58 -80 -27 -53Q-3 -100 33 -58Q76 -78 78 -30Q142 -41 105 40Q110 98 40 78Q0 111 -41 77Q-112 98 -99 50Z');
    eyes(43,0,34);break;
   case 40:
    ears(79,-76,23,46,.47);roundHead(102,94);
    p('M-24 -69L0 -137L24 -69Z');line('M-13 -97L13 -106M-21 -80L19 -88',3);
    p('M-85 -48Q-75 -109 0 -76Q65 -105 92 -43L37 -53L-14 -29L1 -56Z');star(68,-41,18);
    o(0,38,76,46);both(()=>o(26,18,4,5));eyes(47,-11,42,29);break;
   case 41:
    roundHead(98,83,12);p('M-97 -47Q-52 -156 81 -124Q36 -109 73 -88L99 -44Z');star(-16,-84,24);
    o(79,-122,13);box(-133,-49,266,32,16);eyes(41,12,42);break;
   case 42:
    for(let j=-2;j<=2;j++){
     let a=j*.62,q=new Path2D('M-36 -67L0 -125L36 -67Z');
     let v=new Path2D();v.addPath(q,{a:Math.cos(a),b:Math.sin(a),c:-Math.sin(a),d:Math.cos(a),e:0,f:0});p(v)
    }
    roundHead(104,85);o(0,41,91,55);both(()=>o(29,17,6,8));eyes(43,-24,43,44);break;
   case 43:
    p('M-109 69Q-121 -95 0 -95Q121 -95 109 69Q82 44 56 80Q20 57 0 91Q-20 57 -56 80Q-82 44 -109 69Z');
    eyes(45,-14,21,31,15);break;
   case 44:
    both(()=>{line('M35 -60L65 -110',7);o(65,-110,17);o(119,-7,29,20,-.4)});
    p('M-118 -19Q-113 -88 0 -88Q113 -88 118 -19Q117 67 0 98Q-117 67 -118 -19Z');
    both(()=>o(52,-8,38,27,-.48));o(0,-47,14);eyes(52,-8,40,28,17);break;
   case 45:
    box(-86,-39,172,140,55);p('M-154 -20C-133 -165 133 -165 154 -20Q151 12 71 -5Q0 -21 -71 -5Q-151 12 -154 -20Z');
    o(0,-71,30);both(()=>o(88,-43,21));eyes(42,25,53,23);break;
   case 46:
    both(()=>p('M81 -23L148 -52L89 26Z'));roundHead(98,87);
    p('M-98 -14Q-106 -122 0 -86Q112 -126 101 -15L46 -49Q9 -9 -39 -7L-20 -34Z');
    both(()=>star(85,-40,25));star(0,-92,30);eyes(42,6,38,23);break;
   case 47:
    both(()=>p('M57 -54Q102 -82 93 -126Q147 -62 80 -29Z'));
    p('M-107 -28L-132 -2L-110 11L-126 36L-85 43L-72 78L-44 68L0 107L44 68L72 78L85 43L126 36L110 11L132 -2L107 -28C110 -118 -110 -118 -107 -28Z');
    o(0,1,80,64);nose(6,14);eyes(39,-13,26,26);break;
   case 48:star(0,-4,130,12,.68);roundHead(90,90,-4);eyes(38,-11,23,26);break;
   case 49:
    p('M51 -104C-83 -147 -154 30 -45 85Q59 145 130 33Q96 58 44 39Q-24 -10 51 -104Z');
    star(93,-63,36);star(143,-20,16,4);o(-59,-51,12);
    spec.x=-39;eyes(31,-3,33,19,10);spec.cheek=43;break;
   case 50:
    for(let i=0;i<4;i++){let r=132-21*i;p('M-'+r+' 18A'+r+' '+r+' 0 0 1 '+r+' 18Z')}
    p('M-101 27Q-107 -5 -65 -8Q-26 -54 0 -24Q49 -47 69 -4Q122 -4 103 42Q124 97 52 78Q0 108 -52 78Q-124 97 -101 27Z');
    eyes(38,19,48,26,11);break;
   case 51:
    for(let i=0;i<9;i++){let a=i*Math.PI*2/9;o(89*Math.sin(a),-89*Math.cos(a),36,44,a)}
    roundHead(81,80);eyes(34,-8,23,23,11);spec.cheek=51;break;
   case 52:
    p('M-92 75Q-116 -42 0 -131Q116 -42 92 75Z');
    p('M-64 -62Q0 -75 64 -62Q44 -101 0 -131Q-44 -101 -64 -62Z');box(-79,-42,158,108,30);eyes(35,-6,20,24,10);break;
   case 53:
    box(-91,-98,182,151);box(-117,-114,234,29);box(-57,-74,114,55);line('M0 -74V-19');
    both(()=>box(94,-16,35,74));o(0,21,93,86);o(0,21,80,73);eyes(39,5,36,24);break;
   case 54:
    box(-130,-68,260,161,23);box(-130,-14,260,31,8);box(-18,-18,36,47);o(0,-2,5);
    p('M-130 -19V-61Q-118 -114 -61 -114H61Q118 -114 130 -61V-19Z');
    both(()=>{box(83,-103,24,82);box(88,19,23,72)});eyes(47,35,55,28,10);break;
   case 55:
    roundHead(107,84,10);box(-70,-112,140,82);box(-70,-82,140,31,6);box(-111,-57,222,22);
    p('M-10 4L47 19L-10 22Z');eyes(42,-6,37,31,10);break;
  }
  ox=240+(spec.x||0);
  const slots={};
  for(const sign of [-1,1]){
   const x=sign*spec.dx,y=spec.y,r=spec.r;
   const i=sign===-1?0:1;
   slots['eye'+i]=o(x,y,r,r*1.14,0,ink,0);
   slots['shine'+i]=o(x-r*.32,y-r*.44,r*.32,r*.32,0,white,0)
  }
  line('M-'+spec.w+' '+spec.my+'Q0 '+(spec.my+spec.w*.9)+' '+spec.w+' '+spec.my,4.6);
  return {n,layers,regions,features:spec,slots}
 }
 return {shelves,labels,names,create}
})();
