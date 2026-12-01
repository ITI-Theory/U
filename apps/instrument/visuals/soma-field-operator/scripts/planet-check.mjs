// planet-check.mjs: THE WORLDS, phase 2 (planet.html, ISS-148): a made-up Terra-class planet and a gas giant from their
// specs; the seasons follow the tilt (the sun north in one half of the year, south in the other); the giant's rings.
// Screenshots bld/planet-*.png (low quality for software rendering). Usage: npm run check:planet.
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
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/planet-${name}.png`, import.meta.url)) });
const lit = () => page.evaluate(() => {
  const c = document.querySelector('#pl-view canvas'), g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36); const d = x.getImageData(0, 0, 64, 36).data;
  let n = 0; for (let i = 0; i < d.length; i += 4) if (d[i] + d[i + 1] + d[i + 2] > 90) n++; return n / (64 * 36);
});

await page.goto(`${base}/planet.html?world=t2&quality=low&season=0.25`, { timeout: 120000 });
await page.waitForFunction(() => window.planet, null, { timeout: 60000 });
await page.waitForTimeout(10000);
const a = await page.evaluate(() => ({ cls: planet.cls, delta: planet.delta, hud: planet.hud }));
ok(a.cls === 'Terra' && /TERRA/.test(a.hud) && a.delta > 0.4, `T-2, Terra-class: at a quarter of the year the sun is ${(a.delta * 57.3).toFixed(1)}° north (${a.hud.split('\n')[4]})`);
ok(await lit() > 0.05, 'the planet is drawn and lit');
await shot('terra-summer');
await page.evaluate(() => { planet.season = 0.75; });
await page.waitForTimeout(6000);
const b = await page.evaluate(() => ({ delta: planet.delta, hud: planet.hud }));
ok(b.delta < -0.4 && /NORTHERN WINTER/.test(b.hud), `three quarters on, the sun is ${(b.delta * 57.3).toFixed(1)}° south: northern winter`);
await shot('terra-winter');

await page.goto(`${base}/planet.html?world=t3&quality=low`, { timeout: 120000 });
await page.waitForFunction(() => window.planet, null, { timeout: 60000 });
await page.waitForTimeout(10000);
const g = await page.evaluate(() => ({ cls: planet.cls, hud: planet.hud }));
ok(g.cls === 'GasGiant' && /BANDS/.test(g.hud) && await lit() > 0.03, `T-3, a gas giant: ${g.hud.split('\n').pop()}`);
await shot('giant');
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `planet check: ${failed} FAILED` : 'planet check: PASS');
process.exit(failed ? 1 : 0);
