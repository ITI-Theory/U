// cortex-modes-check.mjs: the working model in the browser, in the cortex's modes (ISS-180, step 4c'; registered in
// commit 3fab4015). cortex-modes.js on the CPU: W9', the wall time of 10 simulated seconds after 1 s of warm-up,
// divided by 10, with the field rebuilt at all the cortex's vertices 60 times a simulated second; then 65 simulated
// seconds with the EEG recorded, for B1' and B2' (judged from books/T-Theory/neuroscience/modes_record.py). Run on a
// quiet machine (the author's word). Writes bld/workingmodel/modes.json. Usage: npm run check:cortex-modes.
import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/workingmodel');
await mkdir(out, { recursive: true });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0, hmr: false, watch: null } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium' });
const page = await browser.newPage();
const errors = [];
page.on('pageerror', err => errors.push(String(err)));
page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
try {
  await page.goto(`${base}/cortex-field.html`);
  await page.waitForFunction(() => window.cortexModes, null, { timeout: 60000 });
  const r = await page.evaluate(async () => {
    const { loadModes, createModes } = window.cortexModes;
    const modes = await loadModes('');
    const f = createModes(modes, { seed: 1 });
    const warm = f.run(1).wallMs;
    const wall10 = f.run(10).wallMs;
    const field = Array.from(f.field.slice(0, 5));
    f.reset();
    const p = f.run(65, { record: true, frames: 0 });
    return { n: f.n, K: f.K, dt: f.dt, fs: modes.meta.fs, warmMs: warm, wallMs: wall10 / 10, wall65Ms: p.wallMs, field, eeg: Array.from(p.eeg) };
  });
  console.log(`${r.n} vertices from ${r.K} modes, dt ${r.dt * 1e3} ms; a simulated second in ${r.wallMs.toFixed(0)} ms `
    + `(warm-up ${r.warmMs.toFixed(0)} ms); 65 s recorded in ${(r.wall65Ms / 1000).toFixed(1)} s`);
  ok(r.n >= 20000, `at least 20,000 vertices shown (${r.n})`);
  ok(r.field.every(Number.isFinite) && r.field.some(v => v !== 0), 'the rebuilt field is finite and not zero');
  ok(r.eeg.length === 65 * r.fs && r.eeg.every(Number.isFinite) && r.eeg.some(v => v !== 0), `the EEG: ${r.eeg.length} finite samples, not all zero`);
  await writeFile(path.join(out, 'modes.json'), JSON.stringify({ ...r, date: new Date().toISOString() }) + '\n');
  console.log(`wrote ${path.join(out, 'modes.json')}`);
} catch (e) {
  ok(false, String(e));
}
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
process.exit(failed ? 1 : 0);
