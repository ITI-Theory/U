#!/usr/bin/env node
// splash-check.mjs: the splash is what [T]-Theory is, from TTLib (ISS-175; the author, 12 Dec 2026: "ttlib pls for
// the splash"). A fresh start in a real browser: the title is TTLib.Programme's headline; the first paragraph its
// statement; then one paragraph per key claim, in TTLib's order, each with its computed state; the SOURCE links to
// TTLib/Programme.lean. Screenshot to bld/splash/. Usage: npm run check:splash. Exit 1 on any failure or page error.

import { mkdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const root = path.resolve(appDir, '../../../..');
const out = path.join(root, 'bld', 'splash');
await mkdir(out, { recursive: true });
const prog = JSON.parse(await readFile(path.join(root, 'TTLib', 'data', 'programme.json'), 'utf8'));
const fails = [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) fails.push(what); };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}/`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const errors = [];
try {
  const page = await browser.newPage({ viewport: { width: 1600, height: 1000 } });
  page.on('pageerror', e => errors.push(String(e)));
  await page.goto(base, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('#abstract-splash-copy p', { timeout: 60000 });
  const title = (await page.textContent('#abstract-splash-title'))?.trim();
  ok(title === prog.headline, `the title is TTLib's headline ("${title}")`);
  const paras = await page.$$eval('#abstract-splash-copy p', ps => ps.map(p => p.textContent.trim()));
  ok(paras.length === 1 + prog.keys.length, `one statement and ${prog.keys.length} key claims (${paras.length} paragraphs)`);
  ok(paras[0] === prog.statement, 'the first paragraph is TTLib\'s statement');
  prog.keys.forEach((k, i) => {
    const p = paras[i + 1] ?? '';
    ok(p.startsWith(k.title + '.'), `key claim ${i + 1} is "${k.title}"`);
    ok(/\((proved in Lean|derived under assumptions|refuted|open)\)/.test(p), `  with its computed state`);
  });
  const href = await page.getAttribute('#abstract-splash-source a', 'href');
  ok(href?.endsWith('TTLib/Programme.lean'), `the source is TTLib's (${href})`);
  await page.screenshot({ path: path.join(out, 'splash.png') });
  console.log(`screenshot: ${path.join(out, 'splash.png')}`);
} finally {
  await browser.close();
  await server.close();
}
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
console.log(`\nsplash check: ${fails.length ? 'FAIL' : 'PASS'}`);
process.exit(fails.length ? 1 : 0);
