// bridge.mjs: THE BRIDGE, the app's side (the author, 11 Dec: "USM is an extension of the Lean model ... the app can
// 'ask' Lean ... compile time only"). Lean's facts reach the app as JSON (TTLib/data, claims.json, help.json); this is
// the way back: the app is opened as a reader would open it, what it actually shows is written down, and Lean checks
// it against the model (sherlock/report/USMBridge.lean, `make -C sherlock usm-bridge`). Written: bld/usm/app.json:
//   elevator  for each USF MODEL, the floors the elevator shows, bottom to top (their level ids)
//   panels    for each panel, whether registry/help.yaml has its entry, and its "?": the controls it boxed, those it
//             could not explain, the documents it links
// Usage: npm run bridge. No judgement here: Lean decides.
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/usm/app.json');
const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1600, height: 1000 } });
const errors = [];
page.on('pageerror', e => errors.push(e.message));
try {
  await page.goto(`${base}/index.html#q=gravity-time-bending`);
  await page.waitForFunction(() => window.somaPanels && window.somaHelp && document.querySelector('.elevator__floor'), null, { timeout: 90000 });
  await page.waitForTimeout(3000);

  const models = await page.evaluate(() => [...document.querySelectorAll('#implementation option')].map(o => ({ id: o.value, label: o.textContent.trim() })));
  const elevator = [];
  // each model opened by its address, as a link opens it (a select changed by hand is not how the app changes model)
  for (const m of models) {
    await page.goto(`${base}/index.html#model=${m.id}`);
    await page.waitForFunction(id => document.querySelector('#implementation')?.value === id && document.querySelector('.elevator__floor'), m.id, { timeout: 90000 });
    await page.waitForTimeout(2500);
    const floors = await page.evaluate(() => [...document.querySelectorAll('.elevator__floor')]
      .sort((a, b) => Number(a.dataset.floor) - Number(b.dataset.floor)).map(li => li.dataset.levelId));
    elevator.push({ model: m.id, label: m.label, floors });
  }

  await page.goto(`${base}/index.html#q=gravity-time-bending`);
  await page.waitForFunction(() => window.somaPanels && window.somaHelp && document.querySelector('.elevator__floor'), null, { timeout: 90000 });
  await page.waitForTimeout(3000);
  const ids = await page.evaluate(() => window.somaPanels.ids());
  const panels = [];
  for (const id of ids) {
    const p = await page.evaluate(async id => {
      const el = document.querySelector(`[data-panel-id="${id}"]`);
      if (!el) return null;
      window.somaPanels.minimise?.(id, false);
      el.hidden = false;
      await new Promise(r => setTimeout(r, 250));
      const title = el.querySelector('.wm-titlebar__title')?.textContent ?? id;
      const entry = await window.somaHelp.entry(id);
      await window.somaHelp.open(id, el, title);
      const s = { ...window.somaHelp.state };
      window.somaHelp.close();
      return { id, title, entry: Boolean(entry), boxes: s.boxes, missing: s.missing, docs: s.docs };
    }, id);
    if (p) panels.push(p);
  }
  fs.mkdirSync(path.dirname(out), { recursive: true });
  fs.writeFileSync(out, JSON.stringify({ source: 'apps/instrument/visuals/soma-field-operator/scripts/bridge.mjs: what the app shows (ISS-168)',
    elevator, panels, pageErrors: errors }, null, 1) + '\n');
  console.log(`bridge: ${elevator.length} models' elevators, ${panels.length} panels -> ${path.relative(process.cwd(), out)}`);
} finally {
  await browser.close();
  await server.close();
}
