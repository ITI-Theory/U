// keys-check.mjs: THE KEYS (keys.html, ISS-144) in a browser, the bridge stood in for: the decks drawn from
// /keys/layout (the real decks.json U.Dot/streamdeck writes), a tap posts that deck's key to /keys, the MFD's page keys
// change its page, a bridge that does not answer is said. Usage: npm run check:keys.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { readFileSync, existsSync } from 'node:fs';

const root = fileURLToPath(new URL('..', import.meta.url));
const decksPath = fileURLToPath(new URL('../../../../../../U.Dot/streamdeck/build/decks.json', import.meta.url));
if (!existsSync(decksPath)) {
  console.log(`keys check: SKIP (no ${decksPath}: python U.Dot/streamdeck/usc_vim_decks.py)`);
  process.exit(0);
}
const layout = { ok: true, ...JSON.parse(readFileSync(decksPath, 'utf8')) };
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium' });
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const posted = [];
await page.route('http://127.0.0.1:8765/keys/layout', r => r.fulfill({ json: layout }));
await page.route('http://127.0.0.1:8765/keys', r => { posted.push(JSON.parse(r.request().postData() || '{}')); return r.fulfill({ json: { ok: true, sent: 'x' } }); });

await page.goto(`${base}/keys.html`);
await page.waitForFunction(() => window.keysDeck?.ready, null, { timeout: 30000 });
ok(await page.locator('.key').count() === 32 && (await page.textContent('#dk-grid')).includes('SAVE'), 'the PFD: 32 keys, SAVE among them');
await page.click('[data-at="0,0"]');
await page.waitForTimeout(300);
ok(posted.at(-1)?.deck === 'PFD' && posted.at(-1)?.at === '0,0', `a tap posts its key: ${JSON.stringify(posted.at(-1))}`);
await page.click('#dk-mfd');
ok((await page.textContent('#dk-grid')).includes('MAKE') && await page.locator('.key.page').count() === 4, 'the MFD: its first page and the four page keys');
await page.click('[data-page="LEAN LOGIC"]');
ok((await page.textContent('#dk-grid')).includes('∀') && new URL(page.url()).searchParams.get('page') === 'LEAN LOGIC', 'a page key turns the page (LEAN LOGIC, ∀), the address follows');
await page.click('[data-at="0,0"]');
await page.waitForTimeout(300);
ok(posted.at(-1)?.deck === 'LEAN LOGIC' && posted.at(-1)?.at === '0,0', 'its keys post that page');
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/keys-check.png', import.meta.url)) });

const lost = await browser.newPage({ viewport: { width: 1000, height: 700 } });
await lost.route('http://127.0.0.1:8765/**', r => r.abort());
await lost.goto(`${base}/keys.html`);
await lost.waitForFunction(() => window.keysDeck?.ready, null, { timeout: 30000 });
ok((await lost.textContent('#dk-status')).includes('no decks'), 'no bridge: it says so');
// the USM deck: the machine's own keys on the screens' channel, no bridge (the real Soma Machine beside it)
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const machine = await ctx.newPage();
machine.on('pageerror', e => errors.push(String(e)));
await machine.goto(`${base}/index.html#level=atomic&dim=4`, { waitUntil: 'domcontentloaded', timeout: 120000 });
await machine.waitForTimeout(8000);
const usm = await ctx.newPage();
await usm.goto(`${base}/keys.html?deck=usm`);
await usm.waitForFunction(() => window.keysDeck?.ready, null, { timeout: 30000 });
ok(await usm.locator('[data-usm]').count() >= 20 && (await usm.textContent('#dk-grid')).includes('STAR'), 'the USM deck: the floors, POKE, the field, the camera');
const others = h0 => [...new URLSearchParams(h0.slice(1))].filter(([k]) => k !== 'level').map(([k, v]) => `${k}=${v}`).sort().join('&');
const before = others(await machine.evaluate(() => location.hash));
await usm.click('[data-usm="3,1"]');
await machine.waitForFunction(() => location.hash.includes('level=stellar'), null, { timeout: 20000 }).catch(() => {});
const h = await machine.evaluate(() => location.hash);
ok(h.includes('level=stellar') && others(h) === before, `STAR moves the machine to the stellar floor, the rest of its view kept (${before.split('&').length} settings)`);
await usm.click('[data-usm="0,3"]');
await machine.waitForFunction(() => location.hash.includes('level=orbital-system'), null, { timeout: 20000 }).catch(() => {});
ok((await machine.evaluate(() => location.hash)).includes('level=orbital-system'), '▼ one floor smaller (the solar system)');
await usm.click('[data-usm="1,2"]');
await machine.waitForFunction(() => document.body.classList.contains('screen-poked'), null, { timeout: 5000 }).catch(() => {});
ok(await usm.evaluate(() => window.keysDeck.told.some(m => m.type === 'poke')), 'POKE is told to the machine');
await usm.screenshot({ path: fileURLToPath(new URL('../../../../../bld/keys-usm.png', import.meta.url)) });
await ctx.close();
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `keys check: ${failed} FAILED` : 'keys check: PASS');
process.exit(failed ? 1 : 0);
