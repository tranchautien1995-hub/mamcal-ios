// Dependency-free app icon generator. Run with Node.js >=18 when changing the icon.
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import {fileURLToPath} from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dir = path.join(root, 'MamCal/Resources/Assets.xcassets/AppIcon.appiconset');
fs.mkdirSync(dir, {recursive:true});
function crc32(data) {
  let crc = 0xffffffff;
  for (const b of data) { crc ^= b; for (let i=0;i<8;i++) crc = (crc>>>1) ^ ((crc&1) ? 0xedb88320 : 0); }
  return (crc^0xffffffff)>>>0;
}
function chunk(type, data) {
  const t=Buffer.from(type), n=Buffer.alloc(4), c=Buffer.alloc(4);
  n.writeUInt32BE(data.length); c.writeUInt32BE(crc32(Buffer.concat([t,data])));
  return Buffer.concat([n,t,data,c]);
}
function segment(x,y,ax,ay,bx,by) {
  const dx=bx-ax,dy=by-ay;
  const t=Math.max(0,Math.min(1,((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy)));
  return Math.hypot(x-ax-t*dx,y-ay-t*dy);
}
function pixel(x,y) {
  const color=[Math.round(20+12*y), Math.round(112+42*(1-y)), Math.round(83+16*(1-y))];
  const radius=Math.hypot(x-.5,y-.52);
  if(Math.abs(radius-.303)<.012) return [185,239,202];
  const u=(x-.535)*.707-(y-.455)*.707, v=(x-.535)*.707+(y-.455)*.707;
  // Two pointed overlapping ellipses create a leaf silhouette.
  const leaf = ((u+.06)**2/.22**2+v*v/.123**2<1) && ((u-.06)**2/.22**2+v*v/.123**2<1);
  if(leaf) return [222,255,228];
  if(segment(x,y,.367,.633,.647,.352)<.012) return [185,239,202];
  return color;
}
function png(size) {
  const raw=Buffer.alloc((size*3+1)*size);
  for(let y=0;y<size;y++) {
    const offset=y*(size*3+1); raw[offset]=0;
    for(let x=0;x<size;x++) {
      const sum=[0,0,0];
      for(const dy of [.25,.75])for(const dx of [.25,.75]) {
        const c=pixel((x+dx)/size,(y+dy)/size); for(let i=0;i<3;i++)sum[i]+=c[i];
      }
      for(let i=0;i<3;i++)raw[offset+1+x*3+i]=Math.round(sum[i]/4);
    }
  }
  const header=Buffer.alloc(13);header.writeUInt32BE(size,0);header.writeUInt32BE(size,4);header[8]=8;header[9]=2;
  return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',header),chunk('IDAT',zlib.deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]);
}
const specs=[[20,2],[20,3],[29,2],[29,3],[40,2],[40,3],[60,2],[60,3],[1024,1]];
const images=specs.map(([pt,scale])=>{
  const filename=`icon-${pt}@${scale}x.png`;
  fs.writeFileSync(path.join(dir,filename),png(pt*scale));
  return {size:`${pt}x${pt}`,idiom:pt===1024?'ios-marketing':'iphone',filename,scale:`${scale}x`};
});
fs.writeFileSync(path.join(dir,'Contents.json'),JSON.stringify({images,info:{author:'xcode',version:1}},null,2)+'\n');
console.log(`Generated ${images.length} opaque RGB icons.`);
