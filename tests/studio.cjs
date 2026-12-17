// Offline integration tests. Use the actual scripts, a DOM, Skia, and an
// in-memory IndexedDB factory shared across simulated process restarts.
const fs = require('node:fs'), path = require('node:path'), assert = require('node:assert/strict');
const {JSDOM} = require('jsdom'), {indexedDB} = require('fake-indexeddb');
const {createCanvas, Image, Path2D, DOMMatrix} = require('@napi-rs/canvas');
// The Node canvas decoder uses onload instead of the DOM decode() promise.
if (!Image.prototype.decode) Image.prototype.decode=function(){
 return new Promise((resolve,reject)=>{
   if(this.complete&&this.width)return resolve();
   this.onload=resolve;this.onerror=reject;
 });
};
const root=process.argv[2] || path.join(__dirname,'../studio');
const read=name=>fs.readFileSync(path.join(root,name),'utf8');
async function openStudio(){
 const dom = new JSDOM(read('index.html'),{url:'https://drawtolife.invalid/index.html',runScripts:'outside-only'});
 const w=dom.window, d=w.document, canvas=w.HTMLCanvasElement.prototype;
 w.indexedDB=indexedDB;w.Path2D=Path2D;w.DOMMatrix=DOMMatrix;w.Image=Image;
 w.requestAnimationFrame=()=>1; w.cancelAnimationFrame=()=>{};
 w.ResizeObserver=class{observe(){}};
 w.HTMLDialogElement.prototype.showModal=function(){this.open=true};
 w.HTMLDialogElement.prototype.close=function(){this.open=false};
 w.HTMLElement.prototype.getBoundingClientRect=()=>({width:480,height:480,left:0,top:0});
 canvas.hasPointerCapture=()=>true;
 canvas.getContext=function(){
   if(this.surface)return this.surface.getContext('2d');
   this.surface=createCanvas(this.width,this.height);
   const ctx=this.surface.getContext('2d'), draw=ctx.drawImage.bind(ctx);
   ctx.drawImage=(v,...args)=>draw(v.surface||v,...args);
   return ctx
 };
 canvas.toDataURL=function(){return this.surface.toDataURL('image/png')};
 const code=Array.from(d.scripts,s=>read(s.getAttribute('src'))).join('\n;\n');
 w.eval(code+'\nwindow.api={ArtStore,Friends,all,savePicture,showPage,studioBack,validatePicture,settings,enter,edit,activate,move,reset,restoreTemplatePic,reportFile}');
 await w.api.ArtStore.ready;
 const el=id=>d.getElementById(id);
 const point=(type,id,x,y,kind='touch')=>el('paper')['onpointer'+type]({
   type:'pointer'+type,clientX:x,clientY:y,button:type==='move'?-1:0,buttons:type==='up'?0:1,
   pointerType:kind,pointerId:id,isPrimary:id===1,preventDefault(){}});
 return {w,el,point,...w.api};
}
async function test(){
 let a=await openStudio();
 assert.equal(a.Friends.names.length,64);
 for(let i=0;i<64;i++){
   assert(a.restoreTemplatePic({model:i,tints:{}},128).startsWith('data:image/png;base64,'));
 }
 a.showPage(0);
 const initial=a.el('paper').toDataURL();
 a.point('down',1,171,260);a.point('down',2,267,260);
 a.point('move',1,48,240);a.point('move',2,432,240);
 a.point('up',1,48,240);a.point('up',2,432,240);
 assert.equal(a.el('power').textContent,'4×');
 assert.ok(a.el('paper').toDataURL()===initial,'zoom altered the drawing');
 a.point('down',1,240,240,'pen');a.point('up',1,240,240,'pen');
 assert.ok(a.el('paper').toDataURL()!==initial,'pen did not colour the frog');
 a.el('undo').click();assert.ok(a.el('paper').toDataURL()===initial);
 a.el('redo').click();assert.ok(a.el('paper').toDataURL()!==initial);
 a.enter(4);a.activate(2);a.move(5);
 for(let i=0;i<9;i++)a.move(i);
 a.move(5);
 const setup=a.settings();
 assert(await a.savePicture());assert(await a.savePicture());assert.equal(a.all().length,1);
 assert.equal(a.all()[0].m,5);assert.equal(a.all()[0].faceKind,2);
 console.log('PASS 64 colouring pages, pinch, pen fill, undo/redo, 9 moves, giggle and duplicate save');
 a.edit();a.reset();
 a.point('down',1,70,72,'pen');a.point('move',1,350,360,'pen');a.point('up',1,350,360,'pen');
 assert(await a.savePicture());assert.equal(a.all().length,2);
 const png=a.el('paper').toDataURL();
 let files={};
 a.w.StudioFiles={exportFile:(kind,content)=>files[kind]=content};
 a.el('gallery').click();a.el('png').click();a.el('backup').click();
 assert.ok('data:image/png;base64,'+files.png===png);
 assert.equal(JSON.parse(files.json).pictures.length,2);
 a.w.close();
 a=await openStudio();
 assert.equal(a.all().length,2);
 assert.ok(a.all().some(r=>r.pic===png));
 assert.ok(a.all().some(r=>r.set===setup && r.m===5));
 console.log('PASS freehand PNG and frog with face and motion across a studio restart');
 for(const r of a.all())await a.ArtStore.remove(r.id);
 const input=a.el('archive');
 const restore=async content=>{
   Object.defineProperty(input,'files',{value:[{text:async()=>content,size:content.length}],configurable:true});
   await input.onchange();
 };
 const corrupted=JSON.parse(files.json);
 corrupted.pictures[1].m=99;
 await restore(JSON.stringify(corrupted));assert.equal(a.all().length,0);
 await restore(files.json);assert.equal(a.all().length,2,a.el('result').textContent);
 await restore(files.json);assert.equal(a.all().length,2);
 assert.ok(a.all().some(r=>r.set===setup && r.m===5));
 assert.ok(a.all().some(r=>r.pic===png));
 assert(a.studioBack());assert.equal(a.studioBack(),false);
 let message='';
 a.w.chrome={webview:{postMessage:s=>message=s}};
 a.el('gallery').click();a.el('backup').click();
 assert.equal(message.slice(0,5),'json\n');assert.equal(JSON.parse(message.slice(5)).pictures.length,2);
 console.log('PASS corrupt archive rejected, full restore, repeat import, back navigation, both export bridges');
 const exchange=process.env.DTL_TEST_EXCHANGE;
 if(exchange){
   fs.writeFileSync(path.join(exchange,'windows.json'),files.json);
   const android=path.join(exchange,'android.json');
   if(fs.existsSync(android)){
     const content=fs.readFileSync(android,'utf8');
     const pics=JSON.parse(content).pictures;
     // Check the compressed stream with a second implementation. A PNG
     // header and valid chunk CRCs alone do not prove the pixels survived.
     const png=Buffer.from(pics.find(p=>p.pic).pic.split(',')[1],'base64');
     const chunks=[];
     for(let i=8; i+12<=png.length;){
       const length=png.readUInt32BE(i);
       if(png.toString('ascii',i+4,i+8)==='IDAT')chunks.push(png.subarray(i+8,i+8+length));
       i+=12+length;
     }
     const rows=require('node:zlib').inflateSync(Buffer.concat(chunks));
     assert.equal(rows.length,960*(1+4*960));
     const img=await require('@napi-rs/canvas').loadImage(png);
     const surface=createCanvas(960,960).getContext('2d');
     surface.drawImage(img,0,0);
     const pixels=surface.getImageData(0,0,960,960).data;
     assert(pixels.some((v,i)=>i%4===0&&v<100&&pixels[i+3]===255),'Blank drawing after Android save');
     console.log('PASS independent PNG inflate, decode and pen stroke check');
     await restore(content);await restore(content);
     assert.equal(a.all().length,4,a.el('result').textContent);
     for(const item of pics){
       const restored=a.all().find(row=>row.id===item.id);
       assert.ok(restored);
       for(const k of ['model','m','faceKind','still','pic','mix','tints','pins','faceFit']){
         assert.equal(JSON.stringify(restored[k]),JSON.stringify(item[k]),k);
       }
     }
     console.log('PASS Android backup imported twice in desktop studio with no duplicates');
   }
 }
 a.w.close()
}
test().catch(e=>{console.error(e.stack.slice(0,1100));process.exitCode=1});
