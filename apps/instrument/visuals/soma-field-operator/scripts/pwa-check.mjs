// pwa-check.mjs: the Soma Machine installable from the browser and working offline (ISS-132; public/manifest.webmanifest,
// public/sw.js). Serves the production build (run `npm run build` first; bld/app), then: the manifest (name, display,
// icons that load), the service worker controlling the page, and the machine loading again with the network off.
// Usage: node scripts/pwa-check.mjs.
import { chromium } from 'playwright';
import { preview } from 'vite';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await preview({ preview: { host: '127.0.0.1', port: 0, strictPort: false }, logLevel: 'error' });
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
// the machine is up: its top bar and a canvas (a fixed pause raced a busy machine)
const built = async () => { await page.waitForFunction(() => document.querySelector('.levels-bar, .explorer__bar') && document.querySelector('canvas'), null, { timeout: 120000 }).catch(() => {}); await page.waitForTimeout(1500); };

await page.goto(`${base}/index.html`, { waitUntil: 'domcontentloaded' });
await built();
const manifest = await page.evaluate(async () => {
  const href = document.querySelector('link[rel="manifest"]')?.href;
  const m = href ? await (await fetch(href)).json() : null;
  const icons = m ? await Promise.all(m.icons.map(async i => (await fetch(new URL(i.src, href))).status)) : [];
  return { m, icons };
});
ok(manifest.m?.name?.includes('Soma Machine') && manifest.m.display === 'standalone', `the manifest: "${manifest.m?.name}", ${manifest.m?.display}`);
ok(manifest.icons.length === 2 && manifest.icons.every(s => s === 200), `its icons load (${manifest.icons.join(', ')})`);
await page.evaluate(() => navigator.serviceWorker.ready);
await page.reload();
await built();
const controlled = await page.evaluate(() => Boolean(navigator.serviceWorker.controller));
ok(controlled, 'the service worker controls the page');

await ctx.setOffline(true);
await page.reload();
await built();
const offline = await page.evaluate(() => ({ online: navigator.onLine, bar: Boolean(document.querySelector('.levels-bar, .explorer__bar')), canvas: document.querySelectorAll('canvas').length }));
ok(!offline.online && offline.bar && offline.canvas > 0, `offline: the machine loads again (${offline.canvas} canvases, the top bar)`);
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 2).join(' | ') : ''}`);

await browser.close();
await new Promise(r => server.httpServer.close(r));
console.log(failed ? `pwa check: ${failed} FAILED` : 'pwa check: PASS');
process.exit(failed ? 1 : 0);
