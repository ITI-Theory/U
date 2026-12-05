// mobile-check.mjs: the machine on a phone, a tablet and a desktop (ISS-132; LAYOUT, layout-mode.js). On a phone,
// AUTO gives the phone layout: one sheet at a time, nothing fixed off the screen, the tab bar's targets at least
// 44 px, each tab bringing up its sheet alone, MENU unfolding the top bar; a tablet and a desktop keep the machine
// as it was; `#layout=desktop` on a phone is the user's choice. Usage: node scripts/mobile-check.mjs.
import { chromium, devices } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { detectLayout } from '../layout-mode.js';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

// the detection, pure
ok(detectLayout({ width: 412, height: 839, coarse: true }) === 'phone', 'detect: a phone (412 x 839, touch)');
ok(detectLayout({ width: 863, height: 360, coarse: true }) === 'phone', 'detect: a phone on its side (short side 360)');
ok(detectLayout({ width: 834, height: 1194, coarse: true }) === 'tablet', 'detect: a tablet (834 x 1194, touch)');
ok(detectLayout({ width: 1600, height: 900, coarse: false }) === 'desktop', 'detect: a desktop');

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });

async function open(device, hash = '') {
  const ctx = await browser.newContext(device);
  await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e)));
  await page.goto(`${base}/index.html${hash}`, { waitUntil: 'domcontentloaded' });
  // the machine is built when the tab bar exists (hidden off a phone) and the layout is chosen
  await page.waitForFunction(() => document.querySelector('.phone-tabs') && document.body.dataset.layout && document.querySelector('[data-panel-id="televator"]'), null, { timeout: 120000 });
  await page.waitForTimeout(1500);
  return { ctx, page, errors };
}
// what is on the screen: the fixed things one can see (the sheets, the panels, the bars), and those off it
const survey = page => page.evaluate(() => {
  const W = innerWidth, H = innerHeight;
  const seen = [...document.querySelectorAll('[data-phone-sheet], .wm-panel, .whereami, .levels-bar, .explorer__bar, .phone-tabs')].filter(e => {
    const s = getComputedStyle(e), b = e.getBoundingClientRect();
    return s.display !== 'none' && s.visibility !== 'hidden' && !e.closest('[hidden]') && b.width > 0 && b.height > 0;
  });
  const area = seen.reduce((a, e) => { const b = e.getBoundingClientRect();
    return a + Math.max(0, Math.min(b.right, W) - Math.max(b.left, 0)) * Math.max(0, Math.min(b.bottom, H) - Math.max(b.top, 0)); }, 0);
  const off = seen.filter(e => { const b = e.getBoundingClientRect(); return b.right > W + 2 || b.bottom > H + 2 || b.left < -2; })
    .map(e => e.dataset.phoneSheet ?? e.className.split(' ')[0]);
  const tabs = [...document.querySelectorAll('.phone-tabs button')].map(b => ({ id: b.dataset.sheet ?? 'menu', h: b.getBoundingClientRect().height }));
  return { layout: document.body.dataset.layout, cover: area / (W * H), off, tabs,
    active: [...new Set(seen.filter(e => e.classList.contains('is-phone-active')).map(e => e.dataset.phoneSheet))],
    tabsShown: !document.querySelector('.phone-tabs').hidden, coarse: matchMedia('(pointer: coarse)').matches };
});

// a phone
let { ctx, page, errors } = await open(devices['Pixel 7']);
let s = await survey(page);
ok(s.layout === 'phone', `Pixel 7: AUTO gives the phone layout (${s.layout})`);
ok(s.off.length === 0, `Pixel 7: nothing fixed off the screen${s.off.length ? ': ' + s.off.join(', ') : ''}`);
ok(s.cover < 1.2, `Pixel 7: the things on the screen cover it ${s.cover.toFixed(2)} times (was about 3)`);
ok(s.tabs.length >= 4 && s.tabs.every(t => t.h >= 44), `Pixel 7: ${s.tabs.length} tabs (${s.tabs.map(t => t.id).join(', ')}), each at least 44 px`);
ok(s.active.length === 1, `Pixel 7: one sheet up (${s.active.join(', ')})`);
for (const id of s.tabs.map(t => t.id).filter(id => id !== 'menu' && id !== 'view').slice(0, 4)) {
  await page.click(`.phone-tabs button[data-sheet="${id}"]`);
  await page.waitForTimeout(250);
  const t = await survey(page);
  ok(t.active.length === 1 && t.active[0] === id && t.off.length === 0, `Pixel 7: tab ${id}: its sheet alone, on the screen (${t.active.join(',')}; off ${t.off.join(',')})`);
}
await page.click('.phone-tabs button[data-sheet="view"]');
await page.waitForTimeout(250);
ok((await survey(page)).active.length === 0, 'Pixel 7: VIEW: the view alone');
await page.click('.phone-tabs__menu');
await page.waitForTimeout(300);
const menuH = await page.evaluate(() => Math.max(...[...document.querySelectorAll('.levels-bar, .explorer__bar')].map(e => e.getBoundingClientRect().height)));
ok(menuH > 100, `Pixel 7: MENU unfolds the top bar (${Math.round(menuH)} px)`);
if (process.env.MOBILE_SHOT) { await page.click('.phone-tabs__menu'); await page.click('.phone-tabs button[data-sheet="card"]').catch(() => {}); await page.waitForTimeout(400); await page.screenshot({ path: process.env.MOBILE_SHOT }); }
ok(errors.length === 0, `Pixel 7: no page errors${errors.length ? ': ' + errors.slice(0, 2).join(' | ') : ''}`);
await ctx.close();

// a phone on its side
({ ctx, page, errors } = await open(devices['Pixel 7 landscape']));
s = await survey(page);
ok(s.layout === 'phone' && s.off.length === 0 && s.cover < 1.2, `Pixel 7 on its side: the phone layout, nothing off, cover ${s.cover.toFixed(2)}`);
await ctx.close();

// the user's choice wins
({ ctx, page, errors } = await open(devices['Pixel 7'], '#layout=desktop'));
s = await survey(page);
ok(s.layout === 'desktop' && !s.tabsShown, '#layout=desktop on a phone: the desktop machine, no tab bar');
await ctx.close();

// a tablet and a desktop keep the machine as it was
({ ctx, page, errors } = await open(devices['iPad Pro 11']));
s = await survey(page);
ok(s.layout === 'tablet' && !s.tabsShown, `iPad Pro 11: the tablet layout, no tab bar (${s.layout}, coarse ${s.coarse}, tabs ${s.tabsShown})`);
await ctx.close();
({ ctx, page, errors } = await open({ viewport: { width: 1600, height: 900 } }));
s = await survey(page);
ok(s.layout === 'desktop' && !s.tabsShown && errors.length === 0, `a desktop: the desktop layout, no tab bar, no errors (${s.layout}, tabs ${s.tabsShown}, ${errors.slice(0, 1).join('')})`);
await ctx.close();

await browser.close();
await server.close();
console.log(failed ? `mobile check: ${failed} FAILED` : 'mobile check: PASS');
process.exit(failed ? 1 : 0);
