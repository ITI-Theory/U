// library-check.mjs: THE LIBRARY's links (ISS-168) and the CREDITS page (ISS-140). A link with an anchor opens the
// edition SETTINGS › DOCUMENTS asks for at that anchor (an id in the HTML, a named destination in the PDF); CREDITS
// shows CREDITS.md's table, NextKB's credit verbatim. Usage: npm run check:library. Exit 1 on any failure or page error.
import path from 'node:path';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1400, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(`${page.url().split('/').pop()}: ${e.message}`));
try {
  await page.goto(`${base}/credits.html`);
  await page.waitForSelector('#credits-rows tr', { timeout: 30000 });
  const credits = await page.evaluate(() => ({ rows: document.querySelectorAll('#credits-rows tr').length, text: document.body.innerText }));
  const table = fs.readFileSync(path.join(appDir, 'CREDITS.md'), 'utf8').split(/^## Entries\s*$/m)[1].split(/^## /m)[0]
    .split('\n').filter(l => l.startsWith('|') && !/^\|\s*(Use|---)/.test(l)).length;
  ok(credits.rows === table && table > 0, `CREDITS: every entry of CREDITS.md shown (${credits.rows} of ${table})`);
  ok(credits.text.includes('This work includes data from NextKB, which was compiled by the Qualitative Reasoning Group'), 'CREDITS: NextKB\'s credit, verbatim');

  const items = JSON.parse(fs.readFileSync(path.join(appDir, 'public/model/library.json'), 'utf8')).items;
  const built = async rel => { try { const r = await fetch(`${base}/${rel}`, { method: 'HEAD' }); return r.ok && /html|pdf/.test(r.headers.get('content-type') ?? ''); } catch { return false; } };
  let both = null;
  for (const i of items) if (i.pdf && await built(i.html) && await built(i.pdf)) { both = i; break; }
  if (!both) console.log('skip LINKS: no document with both editions built on this machine');
  else {
    const src = async () => {
      await page.waitForFunction(() => !document.getElementById('lb-reader').hidden, null, { timeout: 30000 });
      return page.evaluate(() => document.getElementById('lb-reader-frame').getAttribute('src'));
    };
    await page.goto(`${base}/library.html`);
    await page.evaluate(() => localStorage.removeItem('soma-doc-format'));
    await page.goto(`${base}/library.html?open=${both.id}&read=1&anchor=level-nuclear`);
    const html = await src();
    ok(html === `./${both.html}#level-nuclear`, `LINKS: HTML by default, at the anchor (${both.id}: ${html})`);
    await page.evaluate(() => localStorage.setItem('soma-doc-format', 'pdf'));
    await page.goto(`${base}/library.html?open=${both.id}&read=1&anchor=level-nuclear`);
    const pdf = await src();
    ok(pdf === `./${both.pdf}#nameddest=level-nuclear`, `LINKS: SETTINGS › DOCUMENTS PDF, at the named destination (${pdf})`);
    await page.evaluate(() => localStorage.removeItem('soma-doc-format'));
    const acts = await page.evaluate(() => document.querySelector('.lb-acts')?.innerText ?? '');
    ok(/READ HERE/.test(acts) && /PDF HERE/.test(acts), `the card offers both editions ("${acts.replace(/\s+/g, ' ').trim()}")`);
  }
  ok(errors.length === 0, `no page errors${errors.length ? `: ${errors.join('; ')}` : ''}`);
} finally {
  await browser.close();
  await server.close();
}
console.log(`library check: ${failed ? 'FAIL' : 'PASS'}`);
process.exit(failed ? 1 : 0);
