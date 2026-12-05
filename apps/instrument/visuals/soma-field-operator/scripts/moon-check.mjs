// moon-check.mjs: THE WORLDS' first body (moon.html, ISS-148): a made-up Selena-class moon from registry/worlds.yaml,
// its four passes (DRIFT across the eyepiece, ZOOM to the "crash", FLYBY with the HUD, DESCENT down the boxes), the
// orbital speed from its mass and radius, a new seed a new moon. Screenshots bld/moon-*.png.
// Usage: npm run check:moon.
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
page.on('response', r => { if (r.status() >= 400 && !/favicon/.test(r.url())) errors.push(`${r.status()} ${r.url()}`); });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/moon-${name}.png`, import.meta.url)) });
const lit = () => page.evaluate(() => {
  const c = document.querySelector('#mn-view canvas'), g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36); const d = x.getImageData(0, 0, 64, 36).data;
  let n = 0; for (let i = 0; i < d.length; i += 4) if (d[i] + d[i + 1] + d[i + 2] > 120) n++; return n / (64 * 36);
});

await page.goto(`${base}/moon.html?from=glarus&mode=drift&quality=low`, { timeout: 120000 });
await page.waitForFunction(() => window.moon, null, { timeout: 60000 });
await page.waitForTimeout(12000);
const m = await page.evaluate(() => ({ world: moon.world, v: moon.vOrbit, h: [0, 1, 2, 3, 4, 5].map(i => moon.heightAt(Math.cos(i), 0.3, Math.sin(i))) }));
ok(m.world === 't1' && m.v > 1000 && m.v < 2500, `T-1 from its spec; orbital speed ${(m.v / 1000).toFixed(2)} km/s from its mass and radius`);
ok(m.h.every(h => h > -2 && h < 1.5) && new Set(m.h.map(h => h.toFixed(3))).size > 3, `the surface varies: ${m.h.map(h => h.toFixed(2)).join(' ')}`);
const driftLit = await lit();
ok(driftLit > 0.02, `DRIFT: the moon in the eyepiece (${(driftLit * 100).toFixed(1)}% of the frame lit)`);
await shot('drift');

await page.click('#mn-zoom');
await page.evaluate(() => moon.jump(8.95));
await page.waitForTimeout(8000);
const z = await page.evaluate(() => moon.hud);
ok(/ZOOM ×\d+/.test(z) && Number(z.match(/ZOOM ×(\d+)/)[1]) > 50, `ZOOM: ${z.split('\n')[0]}`);
await shot('zoom');

await page.click('#mn-flyby');
await page.waitForFunction(() => /ALT [\d.]+ km/.test(moon.hud) && /AGL/.test(moon.hud) && /V [\d.]+ km\/s/.test(moon.hud), null, { timeout: 120000 }).catch(() => {});
await page.waitForTimeout(2000);
const f = await page.evaluate(() => moon.hud);
ok(/ALT [\d.]+ km/.test(f) && /AGL/.test(f) && /V [\d.]+ km\/s/.test(f), `FLYBY: the HUD reads ${f.split('\n').slice(0, 3).join(', ')}`);
ok(await lit() > 0.05, 'FLYBY: the ground below is lit');
await shot('flyby');

await page.click('#mn-descent');
await page.evaluate(() => moon.jump(22));
await page.waitForTimeout(8000);
const d = await page.evaluate(() => ({ boxes: moon.boxes, lit: moon.litBoxes, hud: moon.hud }));
ok(d.boxes > 20 && d.lit > 0 && d.lit <= 4, `DESCENT: ${d.boxes} boxes to the site, ${d.lit} lit ahead; ${d.hud.split('\n')[1]}`);
await shot('descent');

const s0 = await page.evaluate(() => moon.heightAt(0.3, 0.4, 0.5));
await page.click('#mn-seed');
const s1 = await page.evaluate(() => ({ h: moon.heightAt(0.3, 0.4, 0.5), seed: moon.seed }));
ok(s1.h !== s0 && /seed=/.test(page.url()), `ANOTHER MOON: seed ${s1.seed}, another surface`);
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `moon check: ${failed} FAILED` : 'moon check: PASS');
process.exit(failed ? 1 : 0);
