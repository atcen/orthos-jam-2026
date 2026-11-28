// Usage (aus $TOOLS/browser): node <repo>/tools/web_play.mjs <build/web> <outdir> [mobile]
import { chromium } from 'playwright';
import http from 'http'; import fs from 'fs'; import path from 'path';
const dir = process.argv[2], out = process.argv[3], mobile = process.argv[4] === 'mobile';
const types = {'.html':'text/html','.js':'text/javascript','.wasm':'application/wasm','.pck':'application/octet-stream','.png':'image/png'};
const srv = http.createServer((q,r)=>{const f=path.join(dir,q.url==='/'?'index.html':q.url.split('?')[0]);
  if(!fs.existsSync(f)){r.writeHead(404);return r.end();} r.writeHead(200,{'Content-Type':types[path.extname(f)]||'application/octet-stream'}); fs.createReadStream(f).pipe(r);}).listen(18771);
const b = await chromium.launch({args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const ctx = await b.newContext(mobile ? {viewport:{width:844,height:390}, hasTouch:true, isMobile:true, deviceScaleFactor:2} : {viewport:{width:1280,height:720}});
const p = await ctx.newPage();
const logs=[]; p.on('console',m=>logs.push(m.type()+': '+m.text())); p.on('pageerror',e=>logs.push('PAGEERROR '+e.message));
await p.goto('http://localhost:18771/'); await p.waitForTimeout(12000);
await p.screenshot({path:out+'/w1-menu.png'});
const box = await p.evaluate(()=>{const c=document.querySelector('canvas').getBoundingClientRect();return {x:c.x,y:c.y,w:c.width,h:c.height};});
const sc=Math.min(box.w/1280,box.h/720), ox=box.x+(box.w-1280*sc)/2, oy=box.y+(box.h-720*sc)/2;
const tap = async (gx,gy)=>{ const x=ox+gx*sc, y=oy+gy*sc; if(mobile) await p.touchscreen.tap(x,y); else await p.mouse.click(x,y); };
await tap(640,401); await p.waitForTimeout(500);       // New game (Menü, Position grob)
await p.waitForTimeout(3000);
await p.screenshot({path:out+'/w2-night.png'});
for (let i=0;i<14;i++){ await tap(640,300); await p.waitForTimeout(700); }
await p.waitForTimeout(500);
for (let i=0;i<8;i++){ await tap(640,300); await p.waitForTimeout(900); }
await p.screenshot({path:out+'/w3b-options.png'});
await p.screenshot({path:out+'/w3-dialog.png'});
console.log('canvas', JSON.stringify(box));
console.log(logs.filter(l=>!/GPU stall|swiftshader|WebGL/i.test(l)).slice(-10).join('\n'));
await b.close(); srv.close();
