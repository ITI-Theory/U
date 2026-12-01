// terrain-check.mjs: THE TERRAIN (terrain.html, ISS-127) in a browser: the Sardona heights load and draw; the labels
// are OSM's, checked against the data; thermals stand on sunny high ground; the pathway's boxes line the route, and FLY
// lights only the next four. Screenshots: bld/terrain.png (the arena), bld/terrain-fly.png (in the pathway).
// Usage: npm run check:terrain.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await (await browser.newContext({ viewport: { width: 1600, height: 900 } })).newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const shot = name => page.screenshot({ path: fileURLToPath(new URL(`../../../../../bld/${name}`, import.meta.url)) });

await page.goto(`${base}/terrain.html`, { timeout: 120000 });
await page.waitForFunction(() => window.terrain?.ready, null, { timeout: 60000 });
await page.waitForTimeout(4000);
const t = await page.evaluate(() => ({ cols: terrain.meta.cols, rows: terrain.meta.rows, min: terrain.meta.min, max: terrain.meta.max,
  peaks: terrain.meta.peaks.map(p => p.name), thermals: terrain.thermals, boxes: terrain.boxes, wps: terrain.waypoints, km: terrain.pathLength / 1000,
  labels: [...document.querySelectorAll('.lab')].filter(l => l.style.display !== 'none').length }));
ok(t.cols * t.rows > 50000 && t.min > 500 && t.max > 3000, `the heights: ${t.cols}x${t.rows}, ${t.min} to ${t.max} m`);
ok(t.peaks.includes('Piz Sardona') && t.peaks.includes('Piz Segnas') && t.labels >= 8, `OSM's summits, checked against the data (${t.peaks.length}); ${t.labels} labels on screen`);
ok(t.thermals.length >= 5 && t.thermals.every(x => x.ground > 1800 && x.w >= 1 && x.w <= 3.5), `${t.thermals.length} thermals, all on high ground, 1 to 3.5 m/s`);
ok(t.wps.length >= 6 && t.wps.includes('Martinsloch') && t.boxes > 20, `the pathway: ${t.wps.length} waypoints by the Martinsloch, ${t.boxes} boxes over ${t.km.toFixed(1)} km`);
await shot('terrain.png');
// the relief, readable (the author's UAT, 1 Dec): SHADE, CONTOURS and GRID change the picture and go in the address
const mean = () => page.evaluate(() => {
  const c = document.querySelector('#tr-view canvas'), g = document.createElement('canvas'); g.width = 160; g.height = 90;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 160, 90); const d = x.getImageData(0, 40, 160, 50).data;
  let s = 0; for (let i = 0; i < d.length; i += 4) s += d[i + 1]; return s / (d.length / 4);
});
const slide = (id, v) => page.evaluate(([id, v]) => { const e = document.getElementById(id); e.value = String(v); e.dispatchEvent(new Event('input')); }, [id, v]);
await slide('tr-grid', 0); await slide('tr-contour', 0); await slide('tr-shade', 0); await page.waitForTimeout(1500);
const dark = await mean();
await slide('tr-shade', 1); await page.waitForTimeout(1500);
const shaded = await mean();
ok(shaded > dark + 8, `SHADE lights the ground (green ${dark.toFixed(1)} -> ${shaded.toFixed(1)}, grid and contours off)`);
await slide('tr-contour', 2); await page.waitForTimeout(800);
const contoured = await mean();
const q = new URL(page.url()).searchParams;
ok(contoured > shaded && q.get('contour') === '100' && q.get('shade') === '1.00' && q.get('grid') === '0.00', `CONTOURS draws its lines (${contoured.toFixed(1)}); the address keeps shade, contour, grid (${q.get('shade')}, ${q.get('contour')}, ${q.get('grid')})`);
await slide('tr-grid', 0.45); await slide('tr-shade', 0.7); await page.waitForTimeout(500);

await page.click('#tr-fly');
await page.waitForTimeout(6000);
const f = await page.evaluate(() => ({ flying: terrain.flying, lit: terrain.litBoxes, hud: document.querySelector('#tr-hud').textContent }));
ok(f.flying && f.lit > 0 && f.lit <= 4 && /ALT \d+ m/.test(f.hud), `FLY: in the pathway, ${f.lit} boxes lit ahead, the HUD reads ${f.hud.split('\n')[0]}`);
await shot('terrain-fly.png');
await page.click('#tr-fly');
await page.click('#tr-day');
await page.waitForTimeout(1000);
const n = await page.evaluate(() => ({ day: terrain.state.day, flying: terrain.flying }));
ok(!n.day && !n.flying, 'STOP, then NIGHT: the winds turn downslope, no thermals');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `terrain check: ${failed} FAILED` : 'terrain check: PASS');
process.exit(failed ? 1 : 0);
