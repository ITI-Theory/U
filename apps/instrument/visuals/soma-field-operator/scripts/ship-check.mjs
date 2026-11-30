// ship-check.mjs: THE VESSEL (ship.html, ISS-145 phase 1). The hull's shape (pure), then the page: the three
// skins, the density dial, the sketch, the poke (the horn) and the address. Screenshots of each skin to bld/ship/.
// Usage: npm run check:ship.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { mkdirSync } from 'node:fs';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const out = fileURLToPath(new URL('../../../../../bld/ship/', import.meta.url));
mkdirSync(out, { recursive: true });

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
const st = () => page.evaluate(() => window.ship.state);

await page.goto(`${base}/ship.html`);
await page.waitForFunction(() => window.ship, null, { timeout: 30000 });
// the hull (pure, from the module the page uses)
const hull = await page.evaluate(async () => {
  const m = await import('./ship.js');
  const r = [0, 0.1, 0.3, 0.55, 0.8, 1].map(m.radiusAt);
  return { r, fins: m.finOutlines().length, sparse: m.hullLines(8, 0).length, dense: m.hullLines(96, 0).length, sketched: m.hullLines(32, 1).length, plain: m.hullLines(32, 0).length };
});
ok(hull.r[0] === 0 && hull.r[3] > hull.r[1] && hull.r[3] > hull.r[5] && hull.r[5] > 0, `a round sub: a closed nose, full in the middle, a tapered tail (${hull.r.map(x => x.toFixed(2)).join(' ')})`);
ok(hull.fins === 3, 'three fins');
ok(hull.dense > hull.sparse * 4, `density: ${hull.sparse} lines sparse, ${hull.dense} dense`);
ok(hull.sketched > hull.plain * 2, `sketch: extra strokes (${hull.plain} plain, ${hull.sketched} sketched)`);

let s = await st();
ok(s.skin === 'wire' && s.density === 32, `opens as WIRE at 32: ${s.lines} lines`);
for (const skin of ['field', 'silver', 'wire']) {
  await page.click(`[data-skin="${skin}"]`);
  await page.waitForTimeout(600);
  ok((await st()).skin === skin && new URL(page.url()).searchParams.get('skin') === skin, `${skin.toUpperCase()}: the skin and the address`);
  await page.screenshot({ path: `${out}${skin}.png` });
}
await page.fill('#sh-density', '72');
await page.dispatchEvent('#sh-density', 'input');
await page.fill('#sh-sketch', '1');
await page.dispatchEvent('#sh-sketch', 'input');
await page.waitForTimeout(600);
s = await st();
ok(s.density === 72 && s.sketch === 1 && s.lines > 400, `the pencil drawing: density ${s.density}, sketch ${s.sketch}, ${s.lines} lines`);
await page.screenshot({ path: `${out}pencil.png` });

await page.click('#sh-poke');
await page.waitForTimeout(400);
s = await st();
ok(s.pokes === 1 && s.skin === 'field', 'POKE: the horn sounds and the hull goes to FIELD, a ring of light over it');
await page.keyboard.press(' ');
ok((await st()).pokes === 2, 'space pokes too');
await page.screenshot({ path: `${out}poke.png` });

await page.goto(`${base}/ship.html?skin=silver&density=40&sketch=0.25`);
await page.waitForFunction(() => window.ship, null, { timeout: 30000 });
s = await st();
ok(s.skin === 'silver' && s.density === 40 && s.sketch === 0.25, 'the address sets the skin, the density and the sketch');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `ship check: ${failed} FAILED` : 'ship check: PASS');
process.exit(failed ? 1 : 0);
