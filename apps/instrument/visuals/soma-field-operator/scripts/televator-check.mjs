#!/usr/bin/env node
// televator-check.mjs: the [T]-Elevator (televator.js, ISS-121) in a real browser, every move from the brain:
//   1. the levels view at the brain's level: the device is there, FORWARD offers THE GREAT HALL and THE MIND
//      CHAMBER (brain to mind at the same scale);
//   2. FORWARD into THE MIND CHAMBER: the explorer opens at the mind, the device stays visible above it;
//   3. in the Great Hall, FORWARD offers its doorways; THE LIMBIC GATE leads to the mind;
//   4. WORM at the molecular level lists the limbic system with Sherlock's scores; the jump arrives there;
//   5. WORM at the atomic level ranks the orbital system first (the most structure beyond the template);
//   6. UP and DOWN change the level by one; TIME to an era moves to the era's level;
//   7. the moving map: MY ROUTE as a path, a playing tour's next step lit, the rooms as doors that open them;
//   8. the phone remote (?screen=remote): the device alone on the phone, its moves drive the big screen;
// every move tells the sound (soma-transition). Screenshots of the panel to bld/televator/ for review and
// the books. Usage: npm run check:televator. Exit 1 on any failure or page error.

import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/televator');
await mkdir(out, { recursive: true });
const fails = [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) fails.push(what); };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}/`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const context = await browser.newContext({ viewport: { width: 1600, height: 1000 } });
await context.addInitScript(() => {
  sessionStorage.setItem('zusf-abstract-acknowledged', 'true');
  window.__transitions = [];
  addEventListener('soma-transition', e => window.__transitions.push(e.detail));
});
const page = await context.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));

const hash = () => page.evaluate(() => new URLSearchParams(location.hash.slice(1)));
const param = async k => page.evaluate(key => new URLSearchParams(location.hash.slice(1)).get(key), k);
const view = () => page.locator('.televator__view').innerText();
const shot = name => page.locator('.televator').screenshot({ path: path.join(out, `${name}.png`) });
const goto = async h => { await page.goto(`${base}#${h}`, { waitUntil: 'domcontentloaded', timeout: 120000 }); await page.waitForSelector('.televator', { timeout: 60000 }); await page.waitForTimeout(2500); };
const press = async sel => { await page.locator(`.televator ${sel}`).first().click(); await page.waitForTimeout(400); };
// cycle FORWARD's tube until the entrance named `label` is shown
async function showEntrance(label) {
  for (let i = 0; i < 14; i++) {
    if ((await view()).includes(label)) return true;
    await press('[data-cycle="1"]');
  }
  return false;
}

try {
  // 1. the brain's level, levels view
  await goto('level=whole-brain-cemi&lens=on&dim=4');
  ok(await page.locator('.televator').isVisible(), 'the [T]-Elevator is on screen in the levels view');
  await page.screenshot({ path: path.join(out, '0-levels-view.png') });
  ok((await page.locator('.televator__where').innerText()).toUpperCase().includes('BRAIN'), 'it says where you are: the brain\'s level');
  await press('[data-move="forward"]');
  ok((await view()).includes('THE GREAT HALL'), 'FORWARD at the brain offers THE GREAT HALL first');
  await shot('1-forward-brain');
  ok(await showEntrance('THE MIND CHAMBER'), 'FORWARD at the brain offers THE MIND CHAMBER (brain to mind, the same scale)');
  // 2. into the mind
  await press('[data-go="forward"]');
  await page.waitForTimeout(2500);
  ok(await param('voyage') === 'thought' && await param('hall') === '1', 'GO enters the mind chamber (voyage=thought, hall=1)');
  ok(await page.evaluate(() => document.body.classList.contains('explorer-open')), 'the explorer is open');
  ok(await page.locator('.televator').isVisible(), 'the device stays visible above the explorer');
  ok((await page.locator('.televator__where').innerText()).includes('MIND CHAMBER'), "the header says WHEREAMI's place (THOUGHT › MIND CHAMBER)");
  await shot('2-in-the-mind');
  await page.screenshot({ path: path.join(out, '2-in-the-mind-full.png') });
  // 3. the Great Hall's doorways: THE LIMBIC GATE
  await goto('level=whole-brain-cemi&lens=on&dim=4&voyage=brain&hall=1');
  await press('[data-move="forward"]');
  ok((await view()).includes('THE CATHEDRAL'), 'FORWARD in the Great Hall starts at its first doorway, THE CATHEDRAL');
  ok(await showEntrance('THE LIMBIC GATE'), 'the Great Hall offers THE LIMBIC GATE');
  await shot('3-limbic-gate');
  await press('[data-go="forward"]');
  await page.waitForTimeout(2500);
  ok(await param('voyage') === 'thought', 'THE LIMBIC GATE leads to the mind (voyage=thought)');
  // 4. WORM at the molecular level
  await goto('level=molecular&lens=on&dim=4');
  await press('[data-move="worm"]');
  const molecular = await view();
  ok(molecular.includes('THE LIMBIC SYSTEM') && molecular.includes('0.14') && molecular.includes('0.17'), 'WORM at the molecular level lists the limbic system with Sherlock\'s scores (0.14, 0.17)');
  ok(molecular.includes('identical in structure to the limbic'), 'the claim is quoted (P11, line 493)');
  await shot('4-worm-molecular');
  await page.locator('.televator [data-worm]', { hasText: 'THE LIMBIC SYSTEM' }).click();
  await page.waitForTimeout(4500);
  ok(await param('voyage') === 'limbic', 'the wormhole arrives at the limbic system');
  // 5. WORM at the atomic level: the orbital system first
  await goto('level=atomic&lens=on&dim=4');
  await press('[data-move="worm"]');
  const first = await page.locator('.televator [data-worm]').first().innerText();
  ok(first.includes('ORBITAL'), `WORM at the atomic level ranks the orbital system first (${first.trim()})`);
  await shot('5-worm-atomic');
  // 6. UP, DOWN, TIME
  const before = await page.evaluate(() => document.querySelector('.televator__where').textContent);
  await press('[data-move="up"]');
  await page.waitForTimeout(1500);
  const after = await page.evaluate(() => document.querySelector('.televator__where').textContent);
  ok(before !== after, `UP changes the floor (${before.trim()} -> ${after.trim()})`);
  await press('[data-move="down"]');
  await page.waitForTimeout(1500);
  ok(await page.evaluate(() => document.querySelector('.televator__where').textContent) === before, 'DOWN comes back to the same level');
  const era = await page.evaluate(() => {
    const s = document.querySelector('.televator__time input');
    s.value = String(Math.floor(Number(s.max) * 0.6));
    s.dispatchEvent(new Event('input')); s.dispatchEvent(new Event('change'));
    return document.querySelector('.televator__time output').textContent;
  });
  await page.waitForTimeout(2500);
  ok(Boolean(await param('era')), `TIME moves to an era (${era})`);
  await shot('6-time');
  // 7. the moving map: MY ROUTE as a path, a playing tour's next step lit, the rooms as doors
  await page.evaluate(() => localStorage.setItem('soma-route', JSON.stringify([
    { view: 'level=human-vertebrate&voyage=human&dim=4' }, { view: 'level=whole-brain-cemi&voyage=brain&hall=1&dim=4' }, { view: 'level=whole-brain-cemi&voyage=thought&dim=11' }])) || dispatchEvent(new CustomEvent('soma-route')));
  await goto('level=whole-brain-cemi&lens=on&dim=4');
  ok(await page.locator('.televator__map .route').count() === 1 && await page.locator('.televator__map .stop').count() === 3, 'MY ROUTE is drawn on the map: a path through its 3 stops');
  await page.evaluate(() => dispatchEvent(new CustomEvent('soma-tour-step', { detail: { title: 'A tour', index: 0, views: ['level=human-vertebrate&voyage=human', 'level=whole-brain-cemi&voyage=brain&hall=1', 'level=whole-brain-cemi&voyage=thought'] } })));
  await page.waitForTimeout(800);
  ok(await page.locator('.televator__map .stop.next').count() === 1 && await page.locator('.televator__map .stop.now').count() === 1, "a playing tour: this step and the next lit");
  // a playing tour clears the stage (the author's UAT, 1 Dec): the device minimised while it plays, back after
  const minimised = () => page.evaluate(() => Boolean(document.querySelector('.televator')?.closest('.wm-minimized')));
  ok(await minimised(), 'while the tour plays the device is minimised (a clean stage)');
  await page.evaluate(() => dispatchEvent(new CustomEvent('soma-tour-end')));
  await page.waitForTimeout(800);
  ok(!(await minimised()), 'the tour over, the device is back');
  await shot('7-map-route');
  ok(await page.locator('.televator__map .door').count() === 5, 'the five rooms are doors along the top of the map');
  await page.locator('.televator__map .door[data-room="music"]').click();
  await page.waitForTimeout(1500);
  ok(await page.locator('.room--music').isVisible(), 'the MUSIC door opens the Music Room');
  await page.locator('.room--music [data-act="close"]').click();
  const kinds = await page.evaluate(() => window.__transitions.filter(t => t.from === 'televator').map(t => t.move));
  ok(['forward', 'worm', 'up', 'down', 'time'].every(k => kinds.includes(k)), `every move told the sound (${[...new Set(kinds)].join(', ')})`);
  // 8. the mind palace: WHEREAMI's scale is the palace level, and the address follows UP (the author's UAT, 1 Dec)
  await goto('level=human-vertebrate&lens=on&dim=4&voyage=brain&palace=1&pf=1');
  await page.waitForTimeout(3000);
  const where = () => page.evaluate(() => document.querySelector('.whereami__out')?.textContent ?? '');
  ok((await where()).includes('LEVEL 1 · QUANTUM FOAM') && (await where()).includes('you: LEVEL 8'), 'in the palace WHEREAMI says the palace level (1, the quantum foam), the body at level 8');
  await page.locator('[data-act="pup"]').first().click();
  await page.waitForTimeout(2500);
  ok(await param('pf') === '2', `the palace's UP rewrites the address (pf=${await param('pf')})`);
  ok((await where()).includes('LEVEL 2 ·'), 'and WHEREAMI follows it to level 2');
  // 9. PLACES ▾ lists the separate pages too, above every panel (the author, 1 Dec: "i just cant find that at all")
  await goto('level=human-vertebrate&lens=on&dim=4&voyage=human');
  await page.waitForTimeout(3000);
  await page.locator('.explorer__places-toggle').first().click();
  await page.waitForTimeout(400);
  const vessel = page.locator('.explorer__page-row a', { hasText: 'THE VESSEL' });
  ok(await page.locator('.explorer__page-row a').count() >= 21 && await vessel.count() === 1, 'PLACES ▾ lists the pages, THE VESSEL among them');
  const sections = await page.$$eval('.explorer__places:not(.explorer__rooms) > section', s => s.map(x => x.querySelector('h3').textContent));
  ok(sections.join('|') === 'THE BODY|THE MIND|THE WORLDS|THE MACHINE|THE TOOLS|THE SCALE', `the map: five sections and the scale, places and pages in each (${sections.join(', ')})`);
  const rooms = await page.$$eval('.explorer__places .explorer__sub, .explorer__places .explorer__room', r => r.map(x => x.textContent.replace('› ', '')));
  ok(['THE VALLEYS', 'CATHEDRAL', 'MIND PALACE', 'THE COCKPIT'].every(r => rooms.includes(r)), 'chambers are said as chambers of their place (the valleys, the cathedral, the palace, the cockpit)');
  ok(await vessel.evaluate(a => { a.scrollIntoView({ block: 'nearest' }); const r = a.getBoundingClientRect(); return document.elementFromPoint(r.x + 4, r.y + 4) === a; }), 'the open menu is above the floating panels');
  // 10. TILE and MAX (ISS-150): a place opens as a panel between the columns, the panels stay; ⤢ MAX the whole screen
  await page.keyboard.press('Escape');
  await goto('level=whole-brain-cemi&lens=on&dim=4');
  await page.waitForTimeout(1500);
  await page.locator('.levels-bar [data-section="body"] .levels-bar__open').click(); await page.locator('.levels-bar [data-place="brain"]').click();
  await page.waitForTimeout(3000);
  const box = () => page.evaluate(() => { const r = document.querySelector('.explorer').getBoundingClientRect(); return { tiled: document.body.classList.contains('explorer-tiled'), left: r.left, width: r.width, tele: getComputedStyle(document.querySelector('.televator')).visibility }; });
  const b1 = await box();
  ok(b1.tiled && b1.left > 200 && b1.width < 1400 && b1.tele === 'visible', `a place opens TILED, between the columns (left ${Math.round(b1.left)}, ${Math.round(b1.width)} wide), the panels still there`);
  await page.locator('.explorer [data-act="tilemax"]').click();
  await page.waitForTimeout(1200);
  const b2 = await box();
  ok(!b2.tiled && b2.width >= 1599, '⤢ MAX: the whole screen');
  await page.locator('.explorer [data-act="tilemax"]').click();
  await page.waitForTimeout(800);
  ok((await box()).tiled, '⤡ TILE: back between the columns');
  await page.evaluate(() => localStorage.setItem('soma-explorer-max', '1'));
  await page.locator('.explorer [data-act="close"]').click();
  await page.waitForTimeout(600);
  await page.locator('.levels-bar [data-section="body"] .levels-bar__open').click(); await page.locator('.levels-bar [data-place="brain"]').click();
  await page.waitForTimeout(2500);
  ok(!(await box()).tiled, 'START MAX on: the place opens over the whole screen');
  await page.evaluate(() => localStorage.removeItem('soma-explorer-max'));
  // 11. THE BAR (ISS-150): the taskbar along the bottom, the minimised panels as window chips, the help, MOTHER attached
  await page.keyboard.press('Escape');
  await goto('level=whole-brain-cemi&lens=on&dim=4');
  await page.waitForTimeout(1500);
  const barBox = await page.evaluate(() => { const r = document.querySelector('.wm-dock').getBoundingClientRect(); return { w: r.width, bottom: innerHeight - r.bottom, under: [...document.querySelectorAll('.wm-panel')].filter(e => !e.hidden && !e.classList.contains('wm-minimized') && e.getBoundingClientRect().height && e.getBoundingClientRect().bottom > innerHeight - 29).map(e => `${e.dataset.panelId}:${Math.round(e.getBoundingClientRect().top)}-${Math.round(e.getBoundingClientRect().bottom)}`) }; });
  ok(barBox.w >= 1599 && barBox.bottom === 0 && barBox.under.length === 0, `THE BAR along the whole bottom edge, no panel under it (${barBox.under.join(', ') || 'none'})`);
  await page.locator('[data-panel-id="eye-hud"] .wm-titlebar button').first().click();
  await page.waitForTimeout(300);
  const chip = page.locator('.wm-dock__button:not([hidden])', { hasText: 'HUD' });
  ok(await chip.count() === 1 && (await chip.textContent()).startsWith('⧉') && await chip.evaluate(e => getComputedStyle(e).borderTopStyle) === 'dashed', 'a minimised panel is a window chip (⧉, dashed), not a button like the others');
  await chip.hover();
  await page.waitForTimeout(150);
  ok(/minimised panel/.test(await page.textContent('.wm-dock__help')), 'the help says what is under the mouse');
  await chip.click();
  await page.locator('.wm-dock__system', { hasText: 'MOTHER' }).click();
  await page.waitForTimeout(600);
  const attach = page.locator('.mother-terminal .wm-attach');
  while (await page.evaluate(() => document.querySelector('.mother-terminal').dataset.attach) !== 'bottom') await attach.click();
  const mb = await page.evaluate(() => { const r = document.querySelector('.mother-terminal').getBoundingClientRect(); return { w: r.width, bottom: innerHeight - r.bottom }; });
  ok(mb.w >= 1599 && Math.abs(mb.bottom - 30) <= 1, `MOTHER attached: the full width, along the bottom above the bar (${Math.round(mb.w)} wide)`);
  while (await page.evaluate(() => document.querySelector('.mother-terminal').dataset.attach) !== 'float') await attach.click();
  await page.locator('.wm-dock__system', { hasText: 'MOTHER' }).click();
  // 12. THE PAGER (ISS-150): four desks; each keeps its own view and panels, each drawn as a small screen
  await page.evaluate(() => localStorage.removeItem('soma-desks-v2'));
  // era=now: step 6's era is still set, and an era puts you on its own floor (main.js applyHashState)
  await goto('level=whole-brain-cemi&lens=on&dim=4&era=now');
  await page.waitForTimeout(1500);
  ok(await page.locator('.wm-pager__desk').count() === 5, 'THE PAGER: five desks on the bar (HERE, USC, TAB 1 to TAB 3)');
  await page.locator('.wm-pager__desk[data-desk="2"]').click();
  await page.waitForTimeout(500);
  await page.locator('[data-panel-id="morphism"] .wm-titlebar button').first().click();
  await page.evaluate(() => { location.hash = 'level=stellar&lens=on&dim=4'; });
  // the app steps between the levels a frame at a time; in software rendering a frame can take seconds: wait to land
  await page.waitForFunction(() => /stellar/.test(location.hash), null, { timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(3000);
  await page.keyboard.press('Control+Alt+1');
  await page.waitForFunction(() => /whole-brain-cemi/.test(location.hash), null, { timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(500);
  const d1 = await page.evaluate(() => ({ hash: location.hash, morph: document.querySelector('[data-panel-id="morphism"]').classList.contains('wm-minimized'), desks: window.somaPager.desks }));
  ok(/whole-brain-cemi/.test(d1.hash) && !d1.morph && /stellar/.test(d1.desks[2].hash), `Ctrl+Alt+1: back on HERE, its own view and panels; TAB 1 kept its own (the stars, the morphism minimised)`);
  await page.locator('.wm-pager__desk[data-desk="2"]').click();
  await page.waitForFunction(() => /stellar/.test(location.hash), null, { timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(500);
  ok(await page.evaluate(() => /stellar/.test(location.hash) && document.querySelector('[data-panel-id="morphism"]').classList.contains('wm-minimized')), 'a click on TAB 1: as it was left');
  // the USC desk: its own windows tiled, the Soma Machine's panels shut there, back on HERE as they were
  await page.keyboard.press('Control+Alt+2');
  await page.waitForFunction(() => document.body.classList.contains('desk-usc'), null, { timeout: 30000 }).catch(() => {});
  await page.waitForTimeout(1500);
  const usc = await page.evaluate(() => ({ wins: [...document.querySelectorAll('.usc-window')].filter(e => !e.hidden).length, here: [...document.querySelectorAll('.wm-panel:not(.usc-window)')].filter(e => !e.hidden && !e.classList.contains('wm-minimized') && e.getBoundingClientRect().width).length }));
  ok(usc.wins === 4 && usc.here === 0, `the USC desk: its four windows (the board, the claims, the graph, the mind models), the Soma Machine's shut (${usc.wins}, ${usc.here})`);
  await page.keyboard.press('Control+Alt+1');
  await page.waitForTimeout(1500);
  ok(await page.evaluate(() => !document.body.classList.contains('desk-usc') && [...document.querySelectorAll('.usc-window')].every(e => e.hidden)), 'back on HERE: USC\'s windows shut');
  // 8. the phone remote (?screen=remote, ISS-150): the device alone, the whole screen, no canvas; its UP moves the big screen
  await goto('level=stellar');
  const phone = await context.newPage();
  phone.on('pageerror', e => errors.push(`remote: ${e}`));
  await phone.setViewportSize({ width: 390, height: 844 });
  await phone.goto(`${base}?screen=remote#level=stellar`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await phone.waitForFunction(() => (document.querySelector('[data-panel-id="televator"]')?.getBoundingClientRect().width ?? 0) >= 380, null, { timeout: 60000 }).catch(() => {});
  await phone.waitForTimeout(2500);
  const remote = await phone.evaluate(() => {
    const r = document.querySelector('[data-panel-id="televator"]').getBoundingClientRect();
    return { w: r.width, h: r.height, canvas: [...document.querySelectorAll('canvas')].every(c => getComputedStyle(c).display === 'none'), tabs: getComputedStyle(document.querySelector('.phone-tabs') ?? document.body).display };
  });
  ok(remote.w >= 380 && remote.h >= 800 && remote.canvas, `the remote: the [T]-Elevator fills the phone (${Math.round(remote.w)}×${Math.round(remote.h)}), no canvas shown`);
  await phone.locator('[data-panel-id="televator"] [data-move="up"]').click();
  await page.waitForFunction(() => /level=compact-object/.test(location.hash), null, { timeout: 30000 }).catch(() => {});
  ok(/level=compact-object/.test(await page.evaluate(() => location.hash)), 'the remote\'s UP: the big screen went up a level (stellar to compact object)');
  await phone.screenshot({ path: path.join(out, 'remote.png') });
  await phone.close();
  ok(errors.length === 0, `no page errors${errors.length ? `: ${errors.slice(0, 3).join(' | ')}` : ''}`);
} catch (e) {
  ok(false, `the check ran to the end (${e.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
}
console.log(fails.length ? `\n${fails.length} failed` : `\nall passed; panels in ${path.relative(process.cwd(), out)}`);
process.exit(fails.length ? 1 : 0);
