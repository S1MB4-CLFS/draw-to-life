// Convert the very same colouring pages to compact Skia path commands for
// Flutter. The normal build uses the checked-in asset and needs no Node runtime.
const fs=require('fs'),vm=require('vm'),zlib=require('zlib');
const {Path2D}=require(require.resolve('@napi-rs/canvas',{paths:[__dirname+'/../tests']}));
const ctx=vm.createContext({Path2D});
const library=vm.runInContext(['book','faces','friends'].map(n=>fs.readFileSync('studio/'+n+'.js','utf8')).join('\n;\n')+'\nFriends',ctx);
const pages=library.names.map((name,i)=>{
 const model=library.get(i);
 const rows=[3,4,1,2,5,0].flatMap(j=>model.layers[j].map(a=>{
   const commands=a.path.toSVGString().match(/[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?/g);
   if (!commands || commands.some(x=>isNaN(x)&&!'MLQCZ'.includes(x))) throw Error('Unsupported path');
   const path=commands.map(x=>isNaN(x)?x:Math.round(Number(x)*100)/100);
   return [a.id,j,a.fill||null,a.width||0,model.omit.has(a.id),path]
 }));
 return {name,type:library.types[i],face:model.features,rows}
});
fs.mkdirSync('assets',{recursive:true});
fs.writeFileSync('assets/colouring.gz',zlib.gzipSync(JSON.stringify(pages),{level:9}));
console.log(pages.length,'pages',pages.reduce((n,p)=>n+p.rows.length,0),'paths');
console.log([...new Set(pages.flatMap(p=>p.rows.map(r=>r[2])))]);
