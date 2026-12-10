// domains-check.mjs: the academic browser in the app (domains.js, public/model/layers.json; ISS-141, TTLib/Machine/Browser.lean).
// With no domain on there is no panel; switching domains on shows exactly those domains' layers at the level in view
// (nothing outside D), each level its own rows; and the view is untouched (non-interference on the screen: the render
// state and the address the same with the domains on as off). ?domains= opens with them on. Screenshots
// bld/domains-*.png. Usage: npm run check:domains.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { readFileSync } from 'node:fs';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const layers = JSON.parse(readFileSync(new URL('../public/model/layers.json', import.meta.url), 'utf8'));
ok(layers.domains.length === 15, `fifteen domains, as Browser.domains (${layers.domains.length})`);

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1400, height: 820 } });
await ctx.addInitScript(() => { sessionStorage.setItem('zusf-abstract-acknowledged', 'true'); localStorage.removeItem('soma.domains'); });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/domains-${name}.png`, import.meta.url)) });
const view = () => page.evaluate(() => JSON.stringify({ r: window.__somaLastRender && { level: window.__somaLastRender.level, lens: window.__somaLastRender.lens, dimension: window.__somaLastRender.dimension }, hash: location.hash }));

await page.goto(`${base}/index.html#level=stellar&dim=4`, { timeout: 120000 });
await page.waitForFunction(() => window.__somaDomains?.ready(), null, { timeout: 90000 });
await page.waitForTimeout(6000);
const before = await view();
ok(await page.evaluate(() => document.getElementById('domains-panel').hidden) && await page.locator('#domain-switches input').count() === 15,
  'fifteen switches (M-THEORY among them); with none on, no panel');
await page.evaluate(() => window.__somaDomains.set(['tTheory', 'geophysics', 'law']));
await page.waitForTimeout(1500);
const shown = await page.evaluate(() => window.__somaDomains.shownDomains());
ok(JSON.stringify(shown.sort()) === JSON.stringify(['geophysics', 'law', 'tTheory']), `exactly the domains on are shown (${shown.join(', ')}): nothing outside D`);
const stellar = layers.layers.stellar ?? {};
const want = ['tTheory', 'geophysics', 'law'].reduce((s, d) => s + (stellar[d]?.length ?? 0), 0);
const rows = await page.locator('#domains-panel section li').count();
ok(rows === want, `at the stellar level the layers hold ${want} rows of those domains, and ${rows} are shown`);
ok(await view() === before, 'the view is untouched: the render state and the address the same (non-interference)');
await shot('stellar');

await page.goto(`${base}/index.html?domains=trauma,neuroscience#level=human-vertebrate&dim=4`, { timeout: 120000 });
await page.waitForFunction(() => window.__somaDomains?.ready(), null, { timeout: 90000 });
await page.waitForTimeout(6000);
const h = await page.evaluate(() => ({ on: window.__somaDomains.on, n: document.querySelectorAll('#domains-panel section li').length, head: document.querySelector('#domains-panel header')?.textContent }));
ok(h.on.includes('trauma') && h.on.includes('neuroscience') && h.n >= 10, `?domains= opens with them on: at the body's level ${h.n} rows (${h.head})`);
await shot('body');
await page.evaluate(() => window.__somaDomains.set([]));
await page.waitForTimeout(800);
ok(await page.evaluate(() => document.getElementById('domains-panel').hidden), 'all off: the panel goes');
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `domains check: ${failed} FAILED` : 'domains check: PASS');
process.exit(failed ? 1 : 0);
