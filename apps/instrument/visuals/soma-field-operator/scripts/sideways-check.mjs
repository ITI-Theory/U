// sideways-check.mjs: SIDEWAYS (sideways.html, ISS-121) in a browser: two decks, each the Soma Machine on its own
// floor and era, staying apart (the mood linked, not the place); an era moves only its deck; MIX lays B over A at the
// crossfader's strength; the address keeps it all. Usage: npm run check:sideways.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1600, height: 900 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const hashOf = side => page.frameLocator(`#sw-frame-${side}`).locator('body').evaluate(() => location.hash).catch(() => '');

await page.goto(`${base}/sideways.html?a=stellar&b=atomic`, { timeout: 120000 });
await page.waitForFunction(() => window.sideways, null, { timeout: 60000 });
await page.waitForTimeout(15000);
const s = await page.evaluate(() => ({ floors: window.sideways.floors, eras: window.sideways.eras }));
ok(s.floors >= 20 && s.eras >= 80, `the app's floors and eras: ${s.floors}, ${s.eras}`);
let a = await hashOf('a'), b = await hashOf('b');
ok(a.includes('level=stellar') && b.includes('level=atomic'), `two decks, two floors: A ${a.match(/level=[^&]*/)?.[0]}, B ${b.match(/level=[^&]*/)?.[0]}`);
await page.fill('#sw-era-b', '10');
await page.dispatchEvent('#sw-era-b', 'input');
await page.waitForTimeout(4000);
a = await hashOf('a'); b = await hashOf('b');
ok(b.includes('era=') && !a.includes('era=') && a.includes('level=stellar'), 'an era moves only its own deck (B in the past, A now, still apart)');
await page.click('#sw-mix');
await page.fill('#sw-x', '0.3');
await page.dispatchEvent('#sw-x', 'input');
ok(await page.evaluate(() => getComputedStyle(document.querySelector('#sw-b')).opacity) === '0.3' && new URL(page.url()).searchParams.get('mix') === '1',
  'MIX: B over A at the crossfader (0.3), the address keeps it');
await page.click('#sw-side');
await page.waitForTimeout(1500);
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/sideways.png', import.meta.url)) });
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `sideways check: ${failed} FAILED` : 'sideways check: PASS');
process.exit(failed ? 1 : 0);
