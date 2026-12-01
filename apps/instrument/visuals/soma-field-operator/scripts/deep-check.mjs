// deep-check.mjs: THE WORLDS, phase 3 (deep.html, ISS-148): every made-up deep-sky object (d1 to d18) is drawn and lit
// without errors, and its numbers are the physics': the main sequence's lifetimes fall with mass; a white dwarf's
// teaspoon weighs tonnes and a neutron star's billions of tonnes; the pulsar's escape speed is ~0.6 c and its beams give
// pulses; the black hole's horizon and innermost orbit follow from its mass; the clusters' turn-offs from their ages.
// Screenshots bld/deep-<id>.png (low quality for software rendering). Usage: npm run check:deep [d7 d15 ...].
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const only = process.argv.slice(2);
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
const lit = () => page.evaluate(() => {
  const c = document.querySelector('#dp-view canvas'), g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36); const d = x.getImageData(0, 0, 64, 36).data;
  let n = 0; for (let i = 0; i < d.length; i += 4) if (d[i] + d[i + 1] + d[i + 2] > 60) n++; return n / (64 * 36);
});

const ids = Array.from({ length: 18 }, (_, i) => `d${i + 1}`).filter(id => !only.length || only.includes(id));
const got = {};
for (const id of ids) {
  const before = errors.length;
  await page.goto(`${base}/deep.html?obj=${id}&quality=low`, { timeout: 120000 });
  await page.waitForFunction(() => window.deep, null, { timeout: 60000 });
  if (id === 'd6') await page.evaluate(() => { const s = document.getElementById('dp-slow'); s.value = String(Math.log10(30)); s.dispatchEvent(new Event('input')); });
  await page.waitForTimeout(id === 'd6' ? 14000 : 6000);
  const d = await page.evaluate(() => ({ kind: deep.kind, hud: deep.hud, numbers: deep.numbers }));
  const l = await lit();
  got[id] = d;
  const minLit = id === 'd8' ? 0.003 : 0.01;   // an open cluster is a few hundred points on black
  ok(l > minLit && errors.length === before, `${id} ${d.kind}: drawn (${(l * 100).toFixed(1)}% lit); ${d.hud.split('\n')[0]}`);
  await page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/deep-${id}.png`, import.meta.url)) });
}
const n = id => got[id]?.numbers ?? {};
if (got.d1 && got.d2) ok(n('d1').life < 1e8 && n('d2').life > 1e11, `lifetimes: the B star's ~${n('d1').life.toExponential(1)} y, the red dwarf's ~${n('d2').life.toExponential(1)} y`);
if (got.d4) ok(Math.abs(n('d4').P - Math.sqrt(12 ** 3 / 1.4)) < 1e-9 && Math.abs(n('d4').ratio - 0.9 / 0.5) < 1e-9, `the binary: period ${n('d4').P.toFixed(1)} y, the lighter star's orbit ${n('d4').ratio.toFixed(2)} times the heavier's`);
if (got.d5) ok(n('d5').spoon > 1000 && n('d5').spoon < 1e4, `a white dwarf's teaspoon: ${(n('d5').spoon / 1000).toFixed(1)} tonnes`);
if (got.d6) ok(Math.abs(n('d6').vesc - 0.6) < 0.03 && n('d6').spoon > 1e12 && n('d6').pulses >= 1, `the pulsar: escape ${n('d6').vesc.toFixed(2)} c, a teaspoon ${(n('d6').spoon / 1e12).toFixed(1)} billion tonnes, ${n('d6').pulses} pulses seen`);
if (got.d7) ok(Math.abs(n('d7').rs / 1000 - 23.6) < 0.2 && Math.abs(n('d7').Pisco * 1000 - 3.6) < 0.2, `the black hole: horizon ${(n('d7').rs / 1000).toFixed(1)} km, one turn at the disc's edge ${(n('d7').Pisco * 1000).toFixed(2)} ms`);
if (got.d8) ok(Math.abs(n('d8').turnoff - 6.31) < 0.01 && n('d8').drawn === 400, `the open cluster: turn-off ${n('d8').turnoff.toFixed(2)} M☉ at 100 Myr, ${n('d8').giants} giants`);
if (got.d9) ok(Math.abs(n('d9').turnoff - 0.93) < 0.01 && n('d9').giants > 0 && n('d9').hb > 0, `the globular: turn-off ${n('d9').turnoff.toFixed(2)} M☉ at 12 Gyr, ${n('d9').giants} giants, ${n('d9').hb} on the horizontal branch`);
if (got.d12) ok(n('d12').v > 1500 && n('d12').v < 2500, `the remnant grew at ~${n('d12').v.toFixed(0)} km/s`);
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `deep check: ${failed} FAILED` : 'deep check: PASS');
process.exit(failed ? 1 : 0);
