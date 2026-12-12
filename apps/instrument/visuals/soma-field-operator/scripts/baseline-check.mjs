#!/usr/bin/env node
// baseline-check.mjs: the physics baseline in Lean (ISS-178; the author, 12 Dec 2026: "for the usm, imagine that its in
// 4d only, nothing new ... having the penrose equations all there would certainly help reinforce that viewpoint").
// With [T] off (the 4D view), a level's cheat sheet lists Penrose's key equations at that level, each with its grade
// from TTLib/Penrose/InLean.lean (penrose-lean.json); with [T] on, it does not. Screenshot to bld/baseline/.
// Usage: npm run check:baseline. Exit 1 on any failure or page error.

import { mkdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const root = path.resolve(appDir, '../../../..');
const out = path.join(root, 'bld', 'baseline');
await mkdir(out, { recursive: true });
const lean = JSON.parse(await readFile(path.join(root, 'TTLib', 'data', 'penrose-lean.json'), 'utf8'));
const equations = JSON.parse(await readFile(path.join(root, 'TTLib', 'data', 'equations.json'), 'utf8'));
const level = 'atomic';
const expected = lean.rows.filter(r => equations.find(e => e.id === r.id)?.levels?.includes(level));
const fails = [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) fails.push(what); };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}/`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const errors = [];
const ledger = async (page) => (await page.textContent('#cheat-sheet-ledger')) ?? '';
try {
  const page = await browser.newPage({ viewport: { width: 1600, height: 1000 } });
  page.on('pageerror', e => errors.push(String(e)));
  await page.goto(`${base}#level=${level}&lens=off`, { waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => (document.querySelector('#cheat-sheet-ledger')?.textContent ?? '').includes('IN LEAN'),
    null, { timeout: 60000 });
  const text = await ledger(page);
  const held = expected.filter(r => ['proved', 'held', 'ours'].includes(r.grade)).length;
  ok(text.includes(`IN LEAN: ${held} of ${expected.length} of Penrose's key equations at this level`),
    `4D view, ${level}: ${held} of ${expected.length} in Lean`);
  const c = lean.counts;
  ok(text.includes(`all levels: ${c.proved + c.held + c.ours} of ${c.rows}; ${c.stated} more stated`), `the whole baseline: ${c.proved + c.held + c.ours} of ${c.rows}, ${c.stated} stated`);
  for (const r of expected) {
    const name = equations.find(e => e.id === r.id).name;
    ok(text.includes(`${r.grade.toUpperCase()} §`) && text.includes(name), `  ${r.grade}: ${name}`);
  }
  await page.click('#abstract-splash-enter').catch(() => {});
  const wall = (await page.textContent('#wall-baseline')) ?? '';
  ok(await page.isVisible('#wall-baseline') && wall.includes(`IN LEAN · ${held} OF ${expected.length} HERE`),
    'the wall shows it in the 4D view');
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(out, 'baseline-atomic.png') });
  console.log(`screenshot: ${path.join(out, 'baseline-atomic.png')}`);
  await page.goto(`${base}#level=${level}&lens=on`, { waitUntil: 'domcontentloaded' });
  await page.reload({ waitUntil: 'domcontentloaded' });
  await page.waitForFunction(() => (document.querySelector('#cheat-sheet-ledger')?.textContent ?? '').length > 0,
    null, { timeout: 60000 });
  ok(!(await ledger(page)).includes('IN LEAN'), 'with [T] on, the baseline list is not shown');
  ok(!(await page.isVisible('#wall-baseline')), 'with [T] on, the wall does not show it');
} finally {
  await browser.close();
  await server.close();
}
ok(errors.length === 0, `no page errors${errors.length ? `: ${errors[0]}` : ''}`);
if (fails.length) { console.log(`baseline check: ${fails.length} failure(s)`); process.exit(1); }
console.log('baseline check: PASS');
