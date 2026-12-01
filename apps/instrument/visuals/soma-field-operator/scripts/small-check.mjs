// small-check.mjs: THE WORLDS, the small bodies (small.html, ISS-148): a made-up asteroid (T-4) tumbling, its escape
// velocity from its size and density; a made-up comet (T-5) active near the star (the coma and both tails) and dormant
// far out; its period obeys Kepler's third law. Screenshots bld/small-*.png (low quality for software rendering).
// Usage: npm run check:small.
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
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/small-${name}.png`, import.meta.url)) });
// the share of lit pixels, in the whole view or its right half (where the comet's tails go)
const lit = (half = false) => page.evaluate(h => {
  const c = document.querySelector('#sm-view canvas'), g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36); const d = x.getImageData(0, 0, 64, 36).data;
  let n = 0, all = 0;
  for (let i = 0; i < d.length; i += 4) { if (h && (i / 4) % 64 < 32) continue; all++; if (d[i] + d[i + 1] + d[i + 2] > 60) n++; }
  return n / all;
}, half);

await page.goto(`${base}/small.html?world=t4&quality=low`, { timeout: 120000 });
await page.waitForFunction(() => window.small, null, { timeout: 60000 });
await page.waitForTimeout(8000);
const a = await page.evaluate(() => ({ kind: small.kind, hud: small.hud, escape: small.escape, kepler: small.kepler() }));
ok(a.kind === 'Asteroid' && /TUMBLING/.test(a.hud) && a.escape > 10 && a.escape < 20,
  `T-4, an asteroid, tumbling; escape velocity ${a.escape.toFixed(1)} m/s (a 14 km rubble pile)`);
ok(Math.abs(a.kepler - 1) < 0.01, `its period obeys Kepler's third law (${a.kepler.toFixed(4)})`);
ok(await lit() > 0.02, 'the asteroid is drawn and lit');
await shot('asteroid');

await page.goto(`${base}/small.html?world=t5&quality=low&phase=0`, { timeout: 120000 });
await page.waitForFunction(() => window.small, null, { timeout: 60000 });
await page.waitForTimeout(8000);
const n = await page.evaluate(() => ({ kind: small.kind, now: small.now, hud: small.hud }));
ok(n.kind === 'Comet' && n.now.r < 1.5 && /ACTIVE/.test(n.hud) && n.now.ionL > n.now.dustL && n.now.dustL > 1,
  `T-5 near perihelion: ${n.now.r.toFixed(2)} AU, active; ion tail ${n.now.ionL.toFixed(0)} Mkm, dust tail ${n.now.dustL.toFixed(0)} Mkm`);
ok(n.now.speed > 30 && n.now.speed < 45, `its speed there ${n.now.speed.toFixed(1)} km/s (vis-viva)`);
const tails = await lit(true);
await shot('comet-active');
await page.evaluate(() => { small.phase = 0.5; });
await page.waitForTimeout(4000);
const f = await page.evaluate(() => ({ now: small.now, hud: small.hud }));
ok(f.now.r > 30 && /DORMANT/.test(f.hud) && f.now.ionL < 0.5, `half a period on, ${f.now.r.toFixed(1)} AU out: dormant, no tails`);
const stars = await lit(true);
ok(tails > 4 * stars, `the tails are drawn, away from the star: ${(tails * 100).toFixed(1)}% of the right half lit, against ${(stars * 100).toFixed(1)}% dormant`);
await shot('comet-dormant');
await page.evaluate(() => { small.phase = 0; small.setView('nucleus'); });
await page.waitForTimeout(4000);
await shot('comet-nucleus');
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `small check: ${failed} FAILED` : 'small check: PASS');
process.exit(failed ? 1 : 0);
