// buttons-check.mjs: every view, every button (the author, 2 Dec 05:2x: "for each view, each button ... does it do"). A sweep,
// not a test of meaning: each view of THE MAP (pages.js: the level view, every place, every room, every page, the screen roles)
// is opened and photographed, then every visible button in it is clicked, once, and what changed is written down: the page
// (DOM nodes that were quiet before the click), the address, the storage, a window, full screen, a sound or a voice, a request
// to the bridge, a device asked for. A button that changes none of these is a lead, never a verdict: it may only move the 3D
// scene (the canvas is not compared, it moves by itself). A button another element covers is a lead too (the user cannot
// reach it). The window manager's frames, ROLE, RESET LAYOUT and the desks are left to their own checks.
//   npm run check:buttons                       every view (own vite server, the GPU)
//   BASE=http://127.0.0.1:5299 npm run check:buttons -- human brain/hall ship.html   a few views, on a running server
//   (each place of the main app twice: as it opens, and with its SETTINGS drawer open, e.g. "brain settings")
// Out: bld/app-audit/buttons.json, buttons.md and bld/app-audit/views/<view>.png.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { mkdirSync, writeFileSync } from 'node:fs';
import { MAP } from '../pages.js';

const OUT = fileURLToPath(new URL('../../../../../bld/app-audit/', import.meta.url));
mkdirSync(`${OUT}views`, { recursive: true });
const root = fileURLToPath(new URL('..', import.meta.url));
let server = null, base = process.env.BASE;
if (!base) {
  server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
  await server.listen();
  base = `http://127.0.0.1:${server.httpServer.address().port}`;
}

// THE MAP's views: [id, path, scope] (scope: where in the page the buttons are swept; the main app's shell once, at LEVEL)
const views = [['level', 'index.html', 'body']];
for (const s of MAP) {
  for (const x of s.stops) {
    views.push([x.stop, `index.html#voyage=${x.stop}`, '.explorer']);
    // the explorer's SETTINGS drawer, opened: what is set there (a button only in the drawer was never swept before)
    views.push([`${x.stop} settings`, `index.html#voyage=${x.stop}`, '.explorer__drawer:not(.explorer__drawer--right)', '.explorer__settings:not(.explorer__tele-toggle)']);
    for (const [pl] of x.rooms ?? []) views.push([`${x.stop}/${pl}`, `index.html#voyage=${x.stop}&${pl}=1`, '.explorer']);
  }
  for (const [href, , rooms] of s.pages) for (const h of [href, ...(rooms ?? []).map(r => r[0])]) views.push([h, h, 'body']);
}
const only = process.argv.slice(2);
const todo = only.length ? views.filter(([id, path]) => only.includes(id) || only.includes(path)) : views;

const SKIP = '.wm-titlebar button, .screen-role, .screen-fullscreen, .wm-dock__reset, [data-desk], .pager button, .wm-dock__button';
const browser = await chromium.launch({ args: ['--use-angle=d3d11', '--autoplay-policy=no-user-gesture-required'] });
// a fresh browser profile per view: each view as a newcomer arrives at it, nothing left over from another view's clicks
const instrument = () => {
  sessionStorage.setItem('zusf-abstract-acknowledged', 'true');
  const log = window.__sweep = { fx: [], muts: [] };
  const note = what => log.fx.push(what);
  window.open = (url) => { note(`window ${url ?? ''}`.trim()); return null; };
  Element.prototype.requestFullscreen = function () { note('full screen'); return Promise.resolve(); };
  const setItem = Storage.prototype.setItem;
  Storage.prototype.setItem = function (k, v) { if (this.getItem(k) !== String(v)) note(`storage ${k}`); return setItem.call(this, k, v); };
  const fetch0 = window.fetch;
  window.fetch = (u, o) => { note(`fetch ${String(u?.url ?? u).replace(location.origin, '').slice(0, 60)}`); return fetch0(u, o); };
  for (const A of ['AudioContext', 'webkitAudioContext']) if (window[A]) {
    const C = window[A];
    window[A] = class extends C { constructor(...a) { super(...a); note('sound'); } resume() { note('sound'); return super.resume(); } };
  }
  if (window.speechSynthesis) { const s = speechSynthesis.speak.bind(speechSynthesis); speechSynthesis.speak = u => { note('voice'); s(u); }; }
  if (navigator.bluetooth) navigator.bluetooth.requestDevice = () => { note('device bluetooth'); return Promise.reject(new Error('sweep')); };
  navigator.requestMIDIAccess = () => { note('device midi'); return Promise.reject(new Error('sweep')); };
  if (navigator.mediaDevices) navigator.mediaDevices.getUserMedia = () => { note('device microphone/camera'); return Promise.reject(new Error('sweep')); };
  addEventListener('hashchange', () => note('address'));
  const ids = new WeakMap(); let n = 0;
  const id = node => { if (!ids.has(node)) ids.set(node, ++n); return ids.get(node); };
  window.__sweepId = id;
  new MutationObserver(records => { for (const r of records) log.muts.push(`${id(r.target)}:${r.type}:${r.attributeName ?? ''}`); })
    .observe(document, { subtree: true, childList: true, attributes: true, characterData: true });
};

const report = [];
const slug = s => s.replace(/[^a-z0-9]+/gi, '-').replace(/^-|-$/g, '');
for (const [vid, path, scope, pre] of todo) {
 try {
  const context = await browser.newContext({ viewport: { width: 1600, height: 900 } });
  await context.addInitScript(instrument);
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(String(e.message).slice(0, 160)));
  const open = async () => {
    // a click's own navigation can land late (terrain's UP AND AWAY climbs 3 s, then goes to the moon): try again once
    await page.goto(`${base}/${path}`, { waitUntil: 'domcontentloaded', timeout: 90000 })
      .catch(async () => { await page.waitForTimeout(4000); await page.goto(`${base}/${path}`, { waitUntil: 'domcontentloaded', timeout: 90000 }); });
    await page.waitForLoadState('load', { timeout: 20000 }).catch(() => {});
    await page.waitForTimeout(5000);
    if (pre) { await page.evaluate(sel => document.querySelector(sel)?.click(), pre); await page.waitForTimeout(400); }
  };
  try { await open(); } catch (e) { report.push({ view: vid, path, error: `did not open: ${e.message.slice(0, 120)}`, buttons: [] }); await context.close(); continue; }
  if (!pre) await page.screenshot({ path: `${OUT}views/${slug(vid)}.png` });
  // the main app's places also at 11D with the lens on (the author's reference pictures are all 11D)
  if (path.startsWith('index.html#') && !pre) {
    await page.goto(`${base}/${path}&lens=on&dim=11`, { waitUntil: 'domcontentloaded', timeout: 90000 }).catch(() => {});
    await page.waitForTimeout(5000);
    await page.screenshot({ path: `${OUT}views/${slug(vid)}-11d.png` });
    await open();
  }
  // the quiet nodes: what changes by itself in 1.5 s (readouts, clocks, the animation) is not an effect
  const quiet = async () => { await page.evaluate(() => { __sweep.muts = []; }); await page.waitForTimeout(1500); return page.evaluate(() => [...new Set(__sweep.muts)]); };
  let noisy = new Set(await quiet());
  const list = await page.evaluate(([scope, skip]) => {
    const rootEl = document.querySelector(scope) ?? document.body;
    return [...rootEl.querySelectorAll('button')].filter(b => !b.closest(skip) && !b.disabled && b.getAttribute('aria-disabled') !== 'true'
      && b.offsetParent !== null && b.getClientRects().length).map((b, i) => {
      b.dataset.sweep = String(i);
      const r = b.getBoundingClientRect();
      const at = document.elementFromPoint(Math.min(innerWidth - 1, Math.max(0, r.left + r.width / 2)), Math.min(innerHeight - 1, Math.max(0, r.top + r.height / 2)));
      const covered = r.bottom > 0 && r.top < innerHeight && at && !b.contains(at) && !at.contains(b) ? (at.closest('[class]')?.className || at.tagName).toString().split(' ')[0] : null;
      return { i, covered, label: (b.textContent.trim() || b.title || b.getAttribute('aria-label') || '?').replace(/\s+/g, ' ').slice(0, 48),
        where: (b.closest('[class]:not(button)')?.className || '').toString().split(' ')[0] };
    });
  }, [scope, SKIP]);
  // the same buttons, numbered again after a reload (the same order: the page is built the same way)
  const tag = () => page.evaluate(([scope, skip]) => {
    const rootEl = document.querySelector(scope) ?? document.body;
    [...rootEl.querySelectorAll('button')].filter(b => !b.closest(skip) && !b.disabled && b.getAttribute('aria-disabled') !== 'true'
      && b.offsetParent !== null && b.getClientRects().length).forEach((b, i) => { b.dataset.sweep = String(i); });
  }, [scope, SKIP]);
  const buttons = [];
  for (const b of list.slice(0, 140)) {
    let probe = await page.evaluate(i => {
      if (!window.__sweep) return { gone: true };
      const el = document.querySelector(`[data-sweep="${i}"]`);
      if (!el || !el.isConnected || el.offsetParent === null) return { gone: true };
      const r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2 || r.bottom < 0 || r.right < 0 || r.top > innerHeight || r.left > innerWidth) return { offscreen: true };
      __sweep.fx = []; __sweep.muts = []; __sweep.mark = 1;
      return { self: __sweepId(el) };
    }, b.i);
    if (probe.gone) {
      await open(); noisy = new Set(await quiet()); await tag();
      probe = await page.evaluate(i => {
        const el = document.querySelector(`[data-sweep="${i}"]`);
        if (!el || el.offsetParent === null) return { gone: true };
        __sweep.fx = []; __sweep.muts = []; __sweep.mark = 1;
        return { self: __sweepId(el) };
      }, b.i);
    }
    if (probe.gone || probe.offscreen) { buttons.push({ ...b, fx: [probe.gone ? 'gone (hidden by an earlier click)' : 'off screen'] }); continue; }
    const url0 = page.url();
    let fx = [], dom = 0, selfOnly = false, got = null;
    try {
      await page.evaluate(i => document.querySelector(`[data-sweep="${i}"]`)?.click(), b.i);
      await page.waitForTimeout(700);
      got = await page.evaluate(() => window.__sweep?.mark ? { fx: [...new Set(__sweep.fx)], muts: [...new Set(__sweep.muts)] } : null);
    } catch { got = null; }
    if (!got) await page.waitForLoadState('load').catch(() => {});
    const moved = new URL(page.url()).pathname !== new URL(url0).pathname || (!got && page.url() !== url0);
    if (!got) {
      fx = [moved ? `goes to ${new URL(page.url()).pathname.split('/').pop()}${new URL(page.url()).search}` : 'reloads the page'];
      await open(); noisy = new Set(await quiet());
      await tag();
    } else {
      fx = got.fx;
      const fresh = got.muts.filter(m => !noisy.has(m));
      dom = fresh.length;
      selfOnly = dom > 0 && fresh.every(m => m.startsWith(`${probe.self}:`));
    }
    if (dom) fx.push(selfOnly ? 'only its own state' : `page (${dom})`);
    buttons.push({ ...b, fx });
  }
  const dead = buttons.filter(b => !b.fx.length);
  report.push({ view: vid, path, errors: [...new Set(errors)], buttons, dead: dead.length, covered: buttons.filter(b => b.covered).length });
  console.log(`${vid.padEnd(28)} ${String(buttons.length).padStart(3)} buttons, ${String(dead.length).padStart(2)} no effect, ${buttons.filter(b => b.covered).length} covered, ${errors.length} errors`);
  await context.close();
 } catch (e) { report.push({ view: vid, path, error: `the sweep failed here: ${String(e.message).split('\n')[0].slice(0, 140)}`, buttons: [] }); console.log(`${vid}: sweep failed, ${String(e.message).split('\n')[0]}`); }
 writeFileSync(`${OUT}buttons.json`, JSON.stringify(report, null, 1) + '\n');
}
await browser.close();
await server?.close();

writeFileSync(`${OUT}buttons.json`, JSON.stringify(report, null, 1) + '\n');
const md = ['# Every view, every button (scripts/buttons-check.mjs)', '',
  'A sweep, leads not verdicts. "no effect": nothing in the page, the address, the storage, a window, a sound, a request or a device changed; it may still move the 3D scene. "covered": another element sits on its middle. Photos: views/.', '',
  '| view | buttons | no effect | covered | page errors |', '|---|---:|---:|---:|---:|',
  ...report.map(r => `| ${r.view} | ${r.buttons.length} | ${r.dead ?? '-'} | ${r.covered ?? '-'} | ${r.error ? 'did not open' : r.errors.length} |`), ''];
for (const r of report) {
  const leads = r.buttons.filter(b => !b.fx.length || b.covered || b.fx[0]?.startsWith('only'));
  if (!leads.length && !r.errors?.length && !r.error) continue;
  md.push(`## ${r.view} (${r.path})`, '');
  if (r.error) md.push(`- ${r.error}`);
  for (const e of r.errors ?? []) md.push(`- page error: ${e}`);
  for (const b of leads) md.push(`- ${b.label} [${b.where}]: ${!b.fx.length ? 'no effect' : b.fx.join(', ')}${b.covered ? `; covered by ${b.covered}` : ''}`);
  md.push('');
}
writeFileSync(`${OUT}buttons.md`, md.join('\n'));
const total = report.reduce((n, r) => n + r.buttons.length, 0), dead = report.reduce((n, r) => n + (r.dead ?? 0), 0);
console.log(`\n${report.length} views, ${total} buttons, ${dead} with no effect -> bld/app-audit/buttons.md`);
