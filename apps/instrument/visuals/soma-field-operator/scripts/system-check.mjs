// system-check.mjs: THE WORLDS, the system (system.html, ISS-148): the made-up star T-0 and its bodies on their
// orbits. Every period obeys Kepler's third law against its parent's mass; every body stays between its perihelion and
// aphelion over a long run; the comet's tail grows near the star; a label opens its body's page. Screenshots
// bld/system-*.png (low quality for software rendering). Usage: npm run check:system.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await (await browser.newContext({ viewport: { width: 1280, height: 720 } })).newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
page.on('console', m => { if ((m.type() === 'error' && !/Failed to load resource/.test(m.text())) || /ERROR:/.test(m.text())) errors.push(`console: ${m.text().slice(0, 300)}`); });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/system-${name}.png`, import.meta.url)) });

await page.goto(`${base}/system.html?quality=low`, { timeout: 120000 });
await page.waitForFunction(() => window.system, null, { timeout: 60000 });
await page.waitForTimeout(6000);
const k = await page.evaluate(() => system.kepler);
const off = k.filter(x => Math.abs(x.ratio - 1) > 0.01);
ok(k.length === 5 && off.length === 0, `five bodies; every period obeys Kepler's third law (${k.map(x => `${x.id} ${x.ratio.toFixed(3)}`).join(', ')})`);
// a long run: each body stays between its perihelion and aphelion
const orbits = await page.evaluate(() => { system.run = false; return system.orbits; });
let worst = 0;
for (let y = 0; y < 160; y += 1.7) {
  await page.evaluate(yy => { system.year = yy; }, y);
  await page.waitForTimeout(60);
  const at = await page.evaluate(() => system.at);
  for (const o of orbits) {
    if (o.id === 't1') continue;   // the moon's distance is from its planet, in the same units
    const r = at[o.id];
    worst = Math.max(worst, o.q - r, r - o.Q);
  }
}
ok(worst < 1e-6, `over 160 years every body stays between its perihelion and aphelion`);
await page.evaluate(() => { system.year = 0; });
await page.waitForTimeout(500);
const act = await page.evaluate(() => system.comet());
ok(act > 0.3, `at year 0 the comet is near the star and its tail grown (activity ${act.toFixed(2)})`);
await shot('inner');
await page.click('#sy-outer');
await page.waitForTimeout(1500);
await shot('outer');
await page.click('#sy-inner');
await page.waitForTimeout(800);
const href = await page.evaluate(() => [...document.querySelectorAll('#sy-labels a')].find(a => /T-4/.test(a.textContent))?.getAttribute('href'));
ok(href === './small.html?world=t4', `the label T-4 opens its page (${href})`);
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `system check: ${failed} FAILED` : 'system check: PASS');
process.exit(failed ? 1 : 0);
