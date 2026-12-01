// sky-check.mjs: THE SKY OVER GLARUS (sky.html, ISS-148): the physics and the picture. Walker's law falls as d^-2.5;
// the mountains hide more sky from the valley floor than from the pass, and nearly none from the summit; with the
// lights out the zenith is the natural sky (Bortle 1-2) and more stars show than tonight, with four times the light
// fewer; haze cuts the visibility and the stars. Screenshots bld/sky-*.png. Usage: npm run check:sky.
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
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/sky-${name}.png`, import.meta.url)) });
const num = () => page.evaluate(() => window.sky.numbers);
const set = async p => { await page.evaluate(q => window.sky.set(q), p); await page.waitForTimeout(1500); return num(); };
const lit = () => page.evaluate(() => {
  const c = document.querySelector('#sk-view canvas'), g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36); const d = x.getImageData(0, 0, 64, 36).data;
  let s = 0; for (let i = 0; i < d.length; i += 4) s += d[i] + d[i + 1] + d[i + 2]; return s / (64 * 36 * 3);
});

await page.goto(`${base}/sky.html?quality=low`, { timeout: 120000 });
await page.waitForFunction(() => window.sky?.numbers?.S, null, { timeout: 60000 });
await page.waitForTimeout(4000);
const w = await page.evaluate(() => ({ a: window.sky.walker(1e6, 40), b: window.sky.walker(1e6, 80), n: window.sky.nelm(22) }));
ok(Math.abs(w.a / w.b - 2 ** 2.5) < 1e-9 && Math.abs(w.n - 6.6) < 0.1, `Walker's law: twice as far, ${(w.a / w.b).toFixed(2)} times fainter; a natural sky's naked-eye limit ${w.n.toFixed(2)}`);
const pass = await num();
ok(pass.S > 21 && pass.S < 22 && pass.bortle >= 2 && pass.bortle <= 4 && pass.visible > 1000,
  `the pass tonight: zenith ${pass.S.toFixed(2)} mag/arcsec², Bortle ~${pass.bortle}, limit ${pass.nelm.toFixed(1)}, ${pass.visible} stars`);
await page.evaluate(() => window.sky.look(180, 20));
await page.waitForTimeout(1500);
ok(await lit() > 3, 'the sky is drawn');
await shot('pass-south');
const floor = await set({ site: 2 });
const peak = await set({ site: 1 });
ok(floor.hidden > 0.25 && pass.hidden > peak.hidden && floor.hidden > pass.hidden && peak.hidden < 0.01,
  `the mountains hide ${(floor.hidden * 100).toFixed(0)}% of the sky from the valley floor, ${(pass.hidden * 100).toFixed(0)}% from the pass, ${(peak.hidden * 100).toFixed(1)}% from the summit`);
await set({ site: 2 });
await page.evaluate(() => window.sky.look(140, 25));
await page.waitForTimeout(1500);
await shot('valley-floor');
await set({ site: 0 });
const dark = await set({ lights: 0 });
ok(dark.S > 21.95 && dark.bortle <= 2 && dark.visible > pass.visible, `lights out: zenith ${dark.S.toFixed(2)}, Bortle ~${dark.bortle}, ${dark.visible} stars (tonight ${pass.visible})`);
await page.evaluate(() => window.sky.look(30, 15));
await shot('lights-out');
await set({ fov: 100 });
await page.evaluate(() => window.sky.look(0, 89));
await page.waitForTimeout(1500);
await shot('zenith-dark');
await set({ fov: 70 });
const bright = await set({ lights: 4 });
ok(bright.S < pass.S && bright.visible < pass.visible, `four times the light: zenith ${bright.S.toFixed(2)}, Bortle ~${bright.bortle}, ${bright.visible} stars`);
await shot('lights-x4');
const hazy = await set({ lights: 1, air: 0.5 });
ok(hazy.vis < 30 && hazy.visible < pass.visible && hazy.k > pass.k, `haze τ 0.5: visibility ${hazy.vis.toFixed(0)} km, extinction ${hazy.k.toFixed(2)} mag/airmass, ${hazy.visible} stars`);
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `sky check: ${failed} FAILED` : 'sky check: PASS');
process.exit(failed ? 1 : 0);
