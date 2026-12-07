// currents-check.mjs: the currents at every floor (currents.js, registry/currents.yaml; ISS-127). First the fields
// themselves (a wind blows out, infall falls in, a disc turns, the rolls and the circulation neither pile up nor empty),
// then the layer in the Soma Machine: CURRENTS on a level draws its flow and names its source; a level with none says
// so. Screenshots bld/currents-*.png. Usage: npm run check:currents.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { velocity } from '../currents.js';
import { currents } from '../generated/app-data.js';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const radial = (pat, opts) => [[0.5, 0.2], [-0.3, 0.6], [0.1, -0.7]].map(([x, y]) => { const [u, v] = velocity(pat, x, y, 1, opts); return (u * x + v * y) / Math.hypot(x, y) / (Math.hypot(u, v) || 1); });
ok(radial('outflow').every(c => c > 0.99) && radial('expansion').every(c => c > 0.99), 'the winds and the Hubble flow point outward');
ok(radial('inflow').every(c => c < -0.99), 'infall points inward');
ok(radial('swirl').every(c => Math.abs(c) < 0.1) && radial('circulate').every(c => Math.abs(c) < 1e-9), 'a disc and an orbital current turn round the centre');
const div = (pat, x, y, h = 1e-4) => { const a = velocity(pat, x + h, y, 1), b = velocity(pat, x - h, y, 1), c = velocity(pat, x, y + h, 1), d = velocity(pat, x, y - h, 1); return (a[0] - b[0] + c[1] - d[1]) / (2 * h); };
const pts = [[0.13, -0.4], [0.7, 0.3], [-0.55, 0.8], [0.02, 0.05]];
ok(pts.every(([x, y]) => Math.abs(div('convection', x, y)) < 1e-3 && Math.abs(div('loop', x, y)) < 1e-3), 'the rolls and the circulation neither pile up nor empty (no divergence)');
const v = (x, y) => Math.hypot(...velocity('expansion', x, y, 1));
ok(Math.abs(v(0.6, 0) / v(0.3, 0) - 2) < 1e-9, 'the Hubble law: twice as far, twice as fast');
ok(Object.keys(currents.flows).length >= 18 && Object.values(currents.flows).every(f => f.flow && f.pattern && f.source && f.what), `${Object.keys(currents.flows).length} levels with a flow, each with its source`);

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1400, height: 820 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
const drawn = () => page.evaluate(() => {
  const c = document.querySelector('canvas.currents-layer'); if (!c) return -1;
  const g = document.createElement('canvas'); g.width = 140; g.height = 82; const x = g.getContext('2d'); x.drawImage(c, 0, 0, 140, 82);
  const d = x.getImageData(0, 0, 140, 82).data; let n = 0; for (let i = 3; i < d.length; i += 4) if (d[i] > 30) n++; return n;
});
for (const [level, name] of [['compact-object', 'pulsar'], ['stellar', 'stellar'], ['human-vertebrate', 'body']]) {
  await page.goto(`${base}/index.html#level=${level}&dim=4&currents=1`, { timeout: 120000 });
  await page.waitForTimeout(12000);
  const n = await drawn();
  const box = await page.evaluate(() => document.querySelector('#currents')?.checked);
  ok(n > 40 && box, `${level}: the flow drawn over the view (${n} cells lit), CURRENTS ticked`);
  await page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/currents-${name}.png`, import.meta.url)) });
}
await page.goto(`${base}/index.html#level=nuclear&dim=4&currents=1`, { timeout: 120000 });
await page.waitForTimeout(8000);
ok(await drawn() > 0, 'nuclear: no flow, and the layer says why');
await page.goto(`${base}/index.html#level=stellar&dim=4`, { timeout: 120000 });
await page.waitForTimeout(8000);
ok(await drawn() === 0, 'CURRENTS off: nothing drawn');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `currents check: ${failed} FAILED` : 'currents check: PASS');
process.exit(failed ? 1 : 0);
