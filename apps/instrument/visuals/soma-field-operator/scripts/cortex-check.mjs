// cortex-check.mjs: the working model in the browser (ISS-180, step 4c; registered in commit e903fd40). The cortex
// field (cortex-field.js) on the GPU: W9, the wall time of 10 simulated seconds after 1 s of warm-up, divided by 10;
// then 65 simulated seconds with the EEG recorded, for B1 and B2 (judged from books/T-Theory/neuroscience/
// browser_record.py). Run with CHECK_GPU=nvidia for the registered measurement (the laptop's NVIDIA); writes
// bld/workingmodel/browser.json. Usage: npm run check:cortex. Exit 1 on any failure or page error.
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
// WebGPU needs a secure page (localhost is) and the unsafe-webgpu switch in Playwright's Chromium
const browser = await chromium.launch({ channel: 'chromium', args: ['--enable-unsafe-webgpu'] });
const page = await browser.newPage();
const errors = [];
page.on('pageerror', err => errors.push(String(err)));
page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
try {
  await page.goto(`${base}/cortex-field.html`);
  await page.waitForFunction(() => window.cortexField, null, { timeout: 60000 });
  // W9 first, reported at once; then the physics run (B1, B2)
  const w = await page.evaluate(async () => {
    const { loadCortex, createField } = window.cortexField;
    const cortex = await loadCortex('');
    const f = await createField(cortex, { seed: 1 });
    window.field = f; window.cortex = cortex;
    f.reset(0);
    const warm = await f.run(1);
    const wall10 = await f.run(10);
    return { adapter: f.adapter, n: f.n, dt: f.dt, every: f.every, warmMs: warm, wallMs: wall10 / 10, fs: cortex.meta.fs };
  });
  await writeFile(path.join(out, 'browser-w9.json'), JSON.stringify({ ...w, gpu: process.env.CHECK_GPU ?? 'default', date: new Date().toISOString() }) + '\n');
  console.log(`W9 measured: a simulated second in ${w.wallMs.toFixed(0)} ms; the 65 s physics run will take about `
    + `${(65 * w.wallMs / 60000).toFixed(0)} min`);
  const p = await page.evaluate(async () => {
    const f = window.field;
    f.reset(Math.round(65 * window.cortex.meta.fs));
    const wall65 = await f.run(65, { record: true });
    return { wall65Ms: wall65, eeg: Array.from(await f.eeg()) };
  });
  const r = { ...w, ...p };
  console.log(`adapter ${r.adapter.vendor} ${r.adapter.architecture}; ${r.n} patches, dt ${r.dt * 1e3} ms; `
    + `a simulated second in ${r.wallMs.toFixed(0)} ms (warm-up ${r.warmMs.toFixed(0)} ms; 65 s recorded in ${(r.wall65Ms / 1000).toFixed(1)} s)`);
  ok(r.n >= 20000, `B0: at least 20,000 patches (${r.n})`);
  ok(r.eeg.length === 65 * r.fs && r.eeg.every(Number.isFinite), `the EEG: ${r.eeg.length} finite samples`);
  if (process.env.CHECK_GPU === 'nvidia') ok(r.adapter.vendor === 'nvidia', `the registered GPU (${r.adapter.vendor})`);
  await writeFile(path.join(out, 'browser.json'), JSON.stringify({ ...r, gpu: process.env.CHECK_GPU ?? 'default', date: new Date().toISOString() }) + '\n');
  console.log(`wrote ${path.join(out, 'browser.json')}`);
} catch (e) {
  ok(false, String(e));
}
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
process.exit(failed ? 1 : 0);
