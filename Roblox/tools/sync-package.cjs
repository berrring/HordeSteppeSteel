// Update only script properties in the native model; preserve art chunks byte-for-byte.
const fs=require('node:fs'),path=require('node:path'),zlib=require('node:zlib'),crypto=require('node:crypto');
const lz4=require('lz4js');
const root=path.resolve(__dirname,'..'),file=path.join(root,'HordeSteppeSteel.rbxm');
const u32=n=>{const b=Buffer.alloc(4);b.writeUInt32LE(n);return b;};
const str=s=>{const b=Buffer.from(s);return Buffer.concat([u32(b.length),b]);};
function readStr(b,p){const n=b.readUInt32LE(p);return [b.subarray(p+4,p+4+n).toString(),p+4+n];}
function decodeRefs(b,n){const out=[];let prev=0;for(let i=0;i<n;i++){let v=0;for(let j=0;j<4;j++)v=(v*256+b[j*n+i])>>>0;const delta=(v>>>1)^-(v&1);prev+=delta;out.push(prev);}return out;}
function encodeRefs(a){const b=Buffer.alloc(a.length*4);let prev=0;for(let i=0;i<a.length;i++){const d=a[i]-prev;prev=a[i];const v=((d<<1)^(d>>31))>>>0;for(let j=0;j<4;j++)b[j*a.length+i]=(v>>>(24-j*8))&255;}return b;}
function parse(b){const chunks=[];for(let p=32;p<b.length;){const tag=b.toString('ascii',p,p+4),c=b.readUInt32LE(p+4),u=b.readUInt32LE(p+8);const encoded=b.subarray(p,p+16+(c||u));let raw=encoded.subarray(16);if(c){if(raw.readUInt32LE(0)===0xfd2fb528)raw=zlib.zstdDecompressSync(raw);else{const out=Buffer.alloc(u);const n=lz4.decompressBlock(raw,out,0,raw.length,0);if(n!==u)throw Error('Bad LZ4 chunk');raw=out;}}chunks.push({tag,raw,encoded});p+=encoded.length;}return chunks;}
function chunk(tag,raw){return Buffer.concat([Buffer.from(tag),u32(0),u32(raw.length),u32(0),raw]);}
function prop(c){const [name,p]=readStr(c.raw,4);return {id:c.raw.readUInt32LE(0),name,type:c.raw[p],offset:p+1};}
const original=fs.readFileSync(file),chunks=parse(original),classes=new Map(),instances=new Map();
for(const c of chunks.filter(c=>c.tag==='INST')){const id=c.raw.readUInt32LE(0),[name,p]=readStr(c.raw,4),n=c.raw.readUInt32LE(p+1),refs=decodeRefs(c.raw.subarray(p+5),n);classes.set(id,{id,name,n,refs,chunk:c,p});for(const ref of refs)instances.set(ref,{ref,className:name});}
for(const c of chunks.filter(c=>c.tag==='PROP')){const p=prop(c);if(p.name==='Name'){let offset=p.offset;for(const ref of classes.get(p.id).refs){const [name,next]=readStr(c.raw,offset);offset=next;instances.get(ref).name=name;}}}
const prnt=chunks.find(c=>c.tag==='PRNT'),count=prnt.raw.readUInt32LE(1),children=decodeRefs(prnt.raw.subarray(5,5+count*4),count),parents=decodeRefs(prnt.raw.subarray(5+count*4),count);
const parentMap=new Map(children.map((ref,i)=>[ref,parents[i]]));
function fullPath(ref){const i=instances.get(ref);if(!i)return '';const parent=parentMap.get(ref);return (parent>=0?fullPath(parent)+'/':'')+i.name;}
if(process.argv.includes('--inspect')){for(const i of instances.values())if(/Script/.test(i.className)||i.name==='HordeClient')console.log(fullPath(i.ref));process.exit(0);}
const sources=new Map();
function scan(dir,parts=[]){for(const entry of fs.readdirSync(dir,{withFileTypes:true})){if(entry.isDirectory())scan(path.join(dir,entry.name),[...parts,entry.name]);else if(entry.name.endsWith('.luau'))sources.set([...parts,entry.name.replace(/\.(client|server)\.luau$|\.luau$/,'')].join('/').replace(/^StarterPlayer\//,''),fs.readFileSync(path.join(dir,entry.name),'utf8'));}}
scan(path.join(root,'src'));
const moduleClass=[...classes.values()].find(c=>c.name==='ModuleScript');
const additions=[];let maxRef=Math.max(...instances.keys());
for(const [sourcePath,source] of sources){const existing=[...instances.values()].find(i=>fullPath(i.ref).endsWith('/'+sourcePath));if(existing){existing.source=source;sources.delete(sourcePath);}}
for(const [sourcePath,source] of sources){const parts=sourcePath.split('/'),name=parts.pop(),parent=[...instances.values()].find(i=>fullPath(i.ref).endsWith('/'+parts.join('/')));if(!parent)throw Error('Missing script parent '+sourcePath);const ref=++maxRef;additions.push({ref,name,source,parent:parent.ref});instances.set(ref,{ref,name,source,className:'ModuleScript'});moduleClass.refs.push(ref);children.push(ref);parents.push(parent.ref);}
const extra=additions.length;
moduleClass.chunk.updated=Buffer.concat([moduleClass.chunk.raw.subarray(0,moduleClass.p+1),u32(moduleClass.n+extra),encodeRefs(moduleClass.refs)]);
let scripts=0;
for(const c of chunks.filter(c=>c.tag==='PROP')){const p=prop(c),group=classes.get(p.id);if(p.name==='Source'){
 let offset=p.offset;const strings=[];for(let i=0;i<group.n;i++){const [value,next]=readStr(c.raw,offset);offset=next;const source=instances.get(group.refs[i]).source;if(source!==undefined)scripts++;strings.push(str(source??value));}if(group===moduleClass)for(const a of additions){strings.push(str(a.source));scripts++;}c.updated=Buffer.concat([c.raw.subarray(0,p.offset),...strings]);
 }else if(group===moduleClass&&extra){
 let tail;
 if(p.type===1||p.type===0x1c)tail=Buffer.concat(additions.map(a=>str(p.name==='Name'?a.name:p.name==='ScriptGuid'?'{'+crypto.randomUUID().toUpperCase()+'}':'')));
 else if(p.type===2)tail=Buffer.alloc(extra);
 else if(p.type===0x21||p.type===0x1b){
  const data=c.raw.subarray(p.offset);
  if(data.length!==group.n*8)throw Error('Unexpected metadata length '+p.name);
  c.updated=Buffer.concat([c.raw.subarray(0,p.offset),...Array.from({length:8},(_,i)=>Buffer.concat([data.subarray(i*group.n,(i+1)*group.n),Buffer.alloc(extra)]))]);
  continue;
 }else throw Error('Unsupported ModuleScript property '+p.name+' type '+p.type);
 c.updated=Buffer.concat([c.raw,tail]);
 }}
prnt.updated=Buffer.concat([Buffer.from([0]),u32(children.length),encodeRefs(children),encodeRefs(parents)]);
const header=Buffer.from(original.subarray(0,32));header.writeUInt32LE(header.readUInt32LE(20)+extra,20);
const output=Buffer.concat([header,...chunks.map(c=>c.updated?chunk(c.tag,c.updated):c.encoded)]);
// Verify all updated Source strings, parents, and untouched art/unknown chunks.
const parsed=parse(output);for(let i=0;i<chunks.length;i++){if(!chunks[i].updated&&!chunks[i].encoded.equals(parsed[i].encoded))throw Error('Unrelated chunk changed');}
for(const c of parsed.filter(c=>c.tag==='PROP')){const p=prop(c);if(p.name!=='Source')continue;let offset=p.offset;const group=classes.get(p.id);for(const ref of group.refs){const [source,next]=readStr(c.raw,offset);offset=next;if(instances.get(ref).source!==undefined&&source!==instances.get(ref).source)throw Error('Source mismatch');}if(offset!==c.raw.length)throw Error('Source array length mismatch');}
fs.writeFileSync(file,output);
console.log(`Synchronized ${scripts} scripts; added ${extra} modules; preserved all unrelated binary chunks.`);
