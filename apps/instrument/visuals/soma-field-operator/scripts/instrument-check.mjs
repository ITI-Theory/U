// instrument-check.mjs: THE INSTRUMENT, EVERYWHERE (ISS-160 rule 11), in a real browser. The knobs' layer on the main
// menu, JOURNEY, the app and the cockpit; a knob moved takes HOLD and the filters follow it (fx-modes); the knobs carried
// to the next page (mid-flight); RELEASE gives the modes back; a weather sets where they start; RECORD and SAVE (the
// knobs over time, the heart beside them); none in a frame (the page
// round it has its own), none with ?ui=clean. Screenshots to bld/instrument/. Usage: npm run check:instrument.
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/instrument');
await mkdir(out, { recursive: true });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1400, height: 900 } });
const errors = [];
page.on('pageerror', err => errors.push(String(err)));
const layers = () => page.evaluate(() => document.querySelectorAll('.inst').length);
const turn = (id, v) => page.$eval(`[data-k="${id}"]`, (el, val) => { el.value = String(val); el.dispatchEvent(new Event('input', { bubbles: true })); }, v);
try {
  await page.goto(`${base}/menu.html`);
  await page.waitForFunction(() => window.instrument && window.mainMenu, null, { timeout: 60000 });
  await page.evaluate(() => { localStorage.removeItem('soma-knobs'); localStorage.removeItem('soma-weather'); });
  ok(await layers() === 1, 'THE MAIN MENU: the instrument\'s tab');
  // JOURNEY: open it, move FEAR: HOLD taken, the filters follow
  await page.goto(`${base}/journey.html`);
  await page.waitForFunction(() => window.instrument, null, { timeout: 60000 });
  ok(await layers() === 1, 'JOURNEY: the tab, once');
  await page.click('.inst__tab');
  await turn('F', 0.8);
  const k = await page.evaluate(async () => { const m = await import('/fx-modes.js'); return { knobs: window.instrument.knobs, modes: m.currentModes() }; });
  ok(k.knobs.held && k.knobs.values.F === 0.8 && k.modes?.F === 0.8, `a knob moved: HOLD taken, the filters follow (fear ${k.modes?.F})`);
  await page.screenshot({ path: path.join(out, 'journey.png') });
  // THE COCKPIT, mid-flight: the knobs carried
  await page.goto(`${base}/ship.html?view=cockpit&level=whole-brain-cemi`);
  await page.waitForFunction(() => window.instrument && window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  const c = await page.evaluate(() => ({ n: document.querySelectorAll('.inst').length, k: window.instrument.knobs, held: document.querySelector('.inst').classList.contains('is-held') }));
  ok(c.n === 1 && c.k.held && c.k.values.F === 0.8 && c.held, 'THE COCKPIT: the tab, the knobs carried (fear 0.8, held)');
  await page.click('.inst__tab');
  await page.screenshot({ path: path.join(out, 'cockpit.png') });
  await page.click('[data-hold]');
  const r = await page.evaluate(async () => { const m = await import('/fx-modes.js'); return { held: window.instrument.knobs.held, modes: m.currentModes() }; });
  ok(!r.held && r.modes === null, 'RELEASE: the modes given back (no score, no weather: none)');
  await page.click('[data-w="stormy"]');
  const w = await page.evaluate(() => ({ weather: localStorage.getItem('soma-weather'), F: window.instrument.knobs.values.F }));
  ok(w.weather === 'stormy' && w.F === 0.7, `a weather: kept, the knobs start from it (fear ${w.F})`);
  // RECORD (ISS-091): the knobs once a second, the heart beside them when a strap publishes one; SAVE a JSON file
  await page.click('[data-rec]');
  await turn('A', 0.6);
  await page.evaluate(async () => { const m = await import('/instrument-layer.js'); m.publishHeart({ bpm: 72, rmssd: 41, breath: 6, coherence: 0.7 }); });
  await page.waitForTimeout(2600);
  const rec = await page.evaluate(() => window.instrument.record);
  ok(rec.on && rec.samples >= 2 && rec.last?.values?.A === 0.6 && rec.last?.heart?.bpm === 72, `RECORD: ${rec.samples} samples, the knobs and the heart beside them (bpm ${rec.last?.heart?.bpm})`);
  await page.click('[data-rec]');
  const [dl] = await Promise.all([page.waitForEvent('download', { timeout: 15000 }), page.click('[data-save]')]);
  ok(!(await page.evaluate(() => window.instrument.record.on)) && /^soma-record-.*\.json$/.test(dl.suggestedFilename()), `STOP, then SAVE: ${dl.suggestedFilename()}`);
  // THE APP (main.js)
  await page.goto(`${base}/index.html?start=explorer`);
  await page.waitForFunction(() => window.instrument, null, { timeout: 120000 });
  ok(await layers() === 1, 'THE APP: the tab');
  // a frame: none inside; ?ui=clean: none
  await page.goto(`${base}/journey.html`);
  await page.waitForFunction(() => window.instrument, null, { timeout: 60000 });
  const framed = await page.evaluate(() => new Promise(res => {
    const f = document.createElement('iframe'); f.src = './efb.html'; f.style.cssText = 'width:600px;height:400px';
    f.onload = () => setTimeout(() => res(f.contentDocument.querySelectorAll('.inst').length), 1500);
    document.body.append(f);
  }));
  ok(framed === 0 && await layers() === 1, 'in a frame: none (the page round it has its own)');
  await page.goto(`${base}/journey.html?ui=clean`);
  await page.waitForFunction(() => window.journey, null, { timeout: 60000 });
  ok(await layers() === 0, '?ui=clean: none');
  ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''}`);
} catch (err) {
  ok(false, `the check ran to the end (${err.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `instrument check: ${failed} FAILED` : 'instrument check: PASS');
process.exit(failed ? 1 : 0);
