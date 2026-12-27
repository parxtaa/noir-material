// node wallpaper.js OUT.png [W H] : smooth grey circles, dithered so the gradients show no bands
const fs=require('fs'),z=require('zlib'),[,,out,W=3840,H=2160]=process.argv,w=+W,h=+H,k=1920/w;
const mix=(a,b,t)=>a+(b-a)*t,cl=t=>t<0?0:t>1?1:t,st=t=>t*t*(3-2*t);
// circle: x y r, tone from/to, soft shade just outside its edge
const C=[[1500,1010,900,0x68,0x47],[1690,930,640,0x7c,0x50],[1850,850,390,0x9a,0x60]];
const raw=Buffer.alloc((w*3+1)*h);let s=1;const rnd=()=>{s^=s<<13;s^=s>>>17;s^=s<<5;return (s>>>0)/4294967296};
for(let j=0;j<h;j++){let p=j*(w*3+1)+1;for(let i=0;i<w;i++){const x=i*k,y=j*k;
 let v=mix(0x54,0x39,st(cl((x*.6+y)/2000)));
 for(const [cx,cy,r,a,b] of C){const d=Math.hypot(x-cx,y-cy)-r;
  if(d>0)v-=9*Math.exp(-d/45);const t=st(cl((x-cx+r)*.18/r+(y-cy+r)*.42/r));const c=mix(a,b,t);v=mix(v,c,cl(.5-d/k));}
 const g=v+(rnd()+rnd()-1);raw[p++]=g;raw[p++]=g+.6;raw[p++]=g+3.2}}
const crc=(b)=>{let c=~0;for(const x of b)c=T[(c^x)&255]^(c>>>8);return ~c>>>0},T=[...Array(256)].map((_,n)=>{for(let i=0;i<8;i++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0});
const ch=(t,d)=>{const l=Buffer.alloc(4),e=Buffer.alloc(4),b=Buffer.concat([Buffer.from(t),d]);l.writeUInt32BE(d.length);e.writeUInt32BE(crc(b));return Buffer.concat([l,b,e])};
const hd=Buffer.alloc(13);hd.writeUInt32BE(w,0);hd.writeUInt32BE(h,4);hd[8]=8;hd[9]=2;
fs.writeFileSync(out,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch('IHDR',hd),ch('IDAT',z.deflateSync(raw,{level:4})),ch('IEND',Buffer.alloc(0))]));
