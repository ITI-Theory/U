// cymatics-check.mjs: CYMATICS (cymatics.html, ISS-127): Chladni's mechanism works. Tuned to a resonance, one mode
// rings and the sand settles on its nodal lines: the grains' mean motion falls well below the plate's (they sit where
// it is still). LISTEN: the browser's test microphone (a tone) moves the plate to the pitch it hears. Screenshots bld/cymatics-*.png. Usage: npm run check:cymatics.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
// the test microphone: Chromium's fake device, a tone, with the permission granted
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream'] });
const page = await (await browser.newContext({ viewport: { width: 1280, height: 720 }, permissions: ['microphone'] })).newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const shot = name => page.screenshot({ path: fileURLToPath(new URL(`../../../../../bld/cymatics-${name}.png`, import.meta.url)) });

await page.goto(`${base}/cymatics.html`, { timeout: 120000 });
await page.waitForFunction(() => window.cymatics, null, { timeout: 60000 });
ok(!(await page.textContent('body')).includes('NaN'), 'no NaN in the readout on the first frames (the plate still)');
for (const [n, m] of [[1, 2], [2, 5]]) {
  await page.evaluate(([a, b]) => window.cymatics.tune(a, b), [n, m]);
  await page.waitForTimeout(400);
  const start = await page.evaluate(() => window.cymatics.settled);
  await page.waitForTimeout(9000);
  const r = await page.evaluate(() => ({ s: window.cymatics.settled, res: window.cymatics.resonant }));
  ok(r.res && r.res.n === n && r.res.m === m && r.s < 0.45,
    `mode (${n}, ${m}) at ${r.res?.f.toFixed(0)} Hz: the sand from even (${start.toFixed(2)}) to the still lines (${r.s.toFixed(2)} of the plate's mean motion)`);
  await shot(`mode-${n}-${m}`);
}
// LISTEN: the plate follows the room's loudest pitch in its range
const u0 = Number(await page.evaluate(() => document.getElementById('cy-f').value));
await page.click('#cy-listen');
let heard = 0;
for (let i = 0; i < 40 && !heard; i++) { await page.waitForTimeout(250); heard = await page.evaluate(() => window.cymatics.heard); }
await page.waitForTimeout(1500);
const u1 = Number(await page.evaluate(() => document.getElementById('cy-f').value));
ok(heard > 0 && Math.abs(u1 - u0) > 0.05, `LISTEN: the test tone heard (${heard.toFixed(0)} Hz), the plate moved to it (${u0.toFixed(2)} -> ${u1.toFixed(2)})`);
await page.click('#cy-listen');
ok(!(await page.evaluate(() => window.cymatics.listening)), 'LISTEN off: the microphone let go');
ok(errors.length === 0, `no errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `cymatics check: ${failed} FAILED` : 'cymatics check: PASS');
process.exit(failed ? 1 : 0);
