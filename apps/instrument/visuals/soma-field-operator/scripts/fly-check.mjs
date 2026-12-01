// fly-check.mjs: FLY's pathway (flight3d.js; ISS-127): magenta boxes along the glide, the next four bright, as
// synthetic vision draws a flight plan; B hides them, the choice kept. Screenshot bld/fly-pathway.png.
// Usage: npm run check:fly.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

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
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const pw = () => page.evaluate(() => globalThis.flightPathway ? { on: flightPathway.on, shown: flightPathway.shown, lit: flightPathway.lit } : null);

await page.goto(`${base}/index.html#level=galactic-disc&dim=4&voyage=flight`, { timeout: 120000 });
await page.waitForFunction(() => globalThis.flightPathway?.shown, null, { timeout: 60000 }).catch(() => {});
await page.waitForTimeout(4000);
const a = await pw();
ok(a && a.on && a.shown && a.lit === 4, `FLY: the pathway along the glide, ${a?.lit} boxes bright ahead`);
await page.screenshot({ timeout: 120000, path: fileURLToPath(new URL('../../../../../bld/fly-pathway.png', import.meta.url)) });
await page.mouse.click(700, 420);
await page.keyboard.press('b');
await page.waitForTimeout(1500);
const b = await pw();
ok(b && !b.on && !b.shown && await page.evaluate(() => localStorage.getItem('soma-fly-pathway')) === '0', 'B hides the boxes, and the choice is kept');
await page.keyboard.press('b');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `fly check: ${failed} FAILED` : 'fly check: PASS');
process.exit(failed ? 1 : 0);
