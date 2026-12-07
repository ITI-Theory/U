// pagenav-check.mjs: the strip on every standalone page (pagenav.js) to THE RULES (ISS-160): the way out (◂ THE SOMA
// MACHINE) on every page; the place named from the USM's model, LEVEL over PLACE with their codes (a place's page, a
// deep-sky object, a vessel's room); BACK is history: hidden on arrival, shown after a move within the machine, and
// it goes back. Usage: npm run check:pagenav. Exit 1 on any failure or page error.
import path from 'node:path';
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
const page = await browser.newPage({ viewport: { width: 1500, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(`${page.url().split('/').pop()}: ${e.message} ${(e.stack ?? '').split('\n')[1]?.trim() ?? ''}`));
const strip = () => page.evaluate(() => ({
  where: document.querySelector('.pagenav__where')?.innerText.replace(/\s+/g, ' ').trim() ?? '',
  out: Boolean(document.querySelector('.pagenav__back')),
  back: !document.querySelector('.pagenav__hist')?.hidden,
  place: window.pagenav?.place ?? null,
}));
const open = async (url, placed = true) => {
  await page.goto(`${base}/${url}`);
  await page.waitForFunction(p => window.pagenav && (!p || window.pagenav.place || /THE VESSEL/.test(document.querySelector('.pagenav__where')?.textContent ?? '')), placed, { timeout: 90000 }).catch(() => {});
  return strip();
};
try {
  const heart = await open('voyage.html?to=heart');
  ok(heart.out && heart.place === 'HV-HRT' && /^HV · HUMAN \/ VERTEBRATE HV-HRT · /.test(heart.where), `a place's page: LEVEL over PLACE, with codes ("${heart.where}")`);
  ok(!heart.back, 'BACK hidden on arrival (nothing of the machine behind it)');
  const star = await open('deep.html?obj=d1');
  ok(star.place === 'ST-D01' && star.where.startsWith('ST · '), `a deep-sky object on its level ("${star.where}")`);
  const lib = await open('library.html');
  ok(lib.out && /^THE VESSEL THE LIBRARY/.test(lib.where), `a vessel's room ("${lib.where}")`);
  // a move within the machine: BACK appears and goes back
  await open('voyage.html?to=heart');
  await page.evaluate(() => { const a = document.createElement('a'); a.href = './deep.html?obj=d1'; document.body.append(a); a.click(); });
  await page.waitForURL(/deep\.html/, { timeout: 60000 });
  await page.waitForFunction(() => window.pagenav?.place, null, { timeout: 90000 }).catch(() => {});
  const moved = await strip();
  ok(moved.back && moved.place === 'ST-D01', 'after a move: BACK shown');
  await page.click('.pagenav__hist');
  await page.waitForURL(/voyage\.html\?to=heart/, { timeout: 60000 }).catch(() => {});
  ok(/voyage\.html\?to=heart/.test(page.url()), 'BACK goes back where you were (the heart)');
  // every place's page in the model: it opens without an error and names that same place
  const usm = await (await fetch(`${base}/model/usm.json`)).json();
  const pages = [...usm.places, ...(usm.later ?? [])].flatMap(p => p.addresses.filter(a => /^[\w-]+\.html/.test(a) && !a.startsWith('index.html')).map(a => [p.code, a]));
  const wrong = [], broken = [];
  for (const [code, a] of pages) {
    const before = errors.length;
    const s = await open(a);
    if (s.place !== code) wrong.push(`${a} → ${s.place}`);
    if (errors.length > before) broken.push(`${a}: ${errors[before]}`);
  }
  ok(!wrong.length, `every place's page names its place (${pages.length - wrong.length} of ${pages.length})${wrong.length ? `: ${wrong.slice(0, 4).join('; ')}` : ''}`);
  ok(!broken.length, `every place's page opens without an error${broken.length ? `: ${broken.slice(0, 3).join(' | ')}` : ''}`);
  ok(errors.length === 0, `no page errors${errors.length ? `: ${errors.slice(0, 3).join(' | ')}` : ''}`);
} catch (e) {
  ok(false, `the check ran: ${e.message}`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `${failed} failed` : 'all ok');
process.exit(failed ? 1 : 0);
