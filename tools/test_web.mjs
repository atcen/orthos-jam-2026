// Usage: node test_web.mjs <build/web dir> <outdir>  (aus $TOOLS/browser ausführen, damit playwright gefunden wird)
import { chromium } from 'playwright';
import http from 'http'; import fs from 'fs'; import path from 'path';
const dir = process.argv[2], out = process.argv[3];
const types = {'.html':'text/html','.js':'text/javascript','.wasm':'application/wasm','.pck':'application/octet-stream','.png':'image/png'};
const srv = http.createServer((q,r)=>{const f=path.join(dir,q.url==='/'?'index.html':q.url.split('?')[0]);
  if(!fs.existsSync(f)){r.writeHead(404);return r.end();} r.writeHead(200,{'Content-Type':types[path.extname(f)]||'application/octet-stream'}); fs.createReadStream(f).pipe(r);}).listen(18766);
const b = await chromium.launch({args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p = await b.newPage({viewport:{width:1280,height:720}});
const logs=[]; p.on('console',m=>logs.push(m.text())); p.on('pageerror',e=>logs.push('ERR '+e.message));
await p.goto('http://localhost:18766/'); await p.waitForTimeout(8000);
await p.screenshot({path:out+'/1-menu.png'});
// Scroll-Test: Seite höher machen und Leertaste/Pfeil drücken
await p.evaluate(()=>{document.body.style.overflow='auto';document.documentElement.style.height='3000px';});
await p.click('canvas',{position:{x:640,y:360}}); // Audio-Unlock + evtl. Button
await p.waitForTimeout(500);
await p.keyboard.press('Space'); await p.keyboard.press('ArrowDown');
const sy = await p.evaluate(()=>window.scrollY);
await p.screenshot({path:out+'/2-after-click.png'});
// Ton-Button (Mitte, 2. Button) und Start
await p.mouse.click(640,374); await p.waitForTimeout(300); // Ton-Button
await p.screenshot({path:out+'/2b-sound-toggled.png'});
await p.mouse.click(640,339); await p.waitForTimeout(1500); // Start
await p.screenshot({path:out+'/3-game.png'});
await p.keyboard.press('Escape'); await p.waitForTimeout(600);
await p.screenshot({path:out+'/4-pause.png'});
console.log('scrollY nach Space/Pfeil:', sy);
console.log(logs.slice(-8).join('\n'));
await b.close(); srv.close();
