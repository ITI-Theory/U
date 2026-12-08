// journey-check.mjs: THE MAIN MENU, JOURNEY and the FIELD ATLAS (ISS-160, 7 Dec; HANGAR split in two after a menu), in a
// real browser. The menu: its tiles (WELCOME first), the live vessel (its rooms, then its forms), the vessel's 13 rooms (the model's), Esc to START AGAIN (the splash).
// The atlas: 31 levels, a place's + FLIGHT PLAN into MY ROUTE (never a flight: rule 12). JOURNEY: the model read; FROM → TO
// checked by the model's rule (doors on one level, a path; no door, no FLY; another level, the televator); a place as the
// cockpit's waypoint; the vessel's ENTER at rest (rule 12); CONDITIONS (the era in the cockpit's address, the weather kept and colouring the filter); FLY an
// expedition (the cockpit under way, the idle pause seeing it play); the menu's CONTINUE. Screenshots to bld/journey/.
// Usage: npm run check:journey. Exit 1 on any failure or page error.
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/journey');
await mkdir(out, { recursive: true });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1500, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
try {
  // THE MAIN MENU
  await page.goto(`${base}/menu.html`);
  await page.waitForFunction(() => window.mainMenu, null, { timeout: 60000 });
  const mm = await page.evaluate(() => window.mainMenu);
  ok(mm.tiles.join() === 'WELCOME,JOURNEY,FIELD ATLAS,ROOMS' && mm.rooms === 13, `the main menu: ${mm.tiles.join(', ')}; ${mm.rooms} rooms`);
  // THE LIVE VESSEL: the rooms inside, turning; then the forms, smallest to largest; its field buzzing
  await page.waitForFunction(() => window.mainMenu.vessel?.running, null, { timeout: 60000 });
  const lv = await page.evaluate(() => ({ phase: mainMenu.vessel.phase, rooms: mainMenu.vessel.rooms, forms: mainMenu.vessel.forms, named: document.querySelectorAll('.mm-vroom').length }));
  ok(lv.phase === 'rooms' && lv.rooms === 13 && lv.named === 13 && lv.forms >= 20, `the live vessel: its ${lv.rooms} rooms named inside, then ${lv.forms} forms`);
  await page.waitForTimeout(2500);
  await page.screenshot({ path: path.join(out, 'menu.png') });
  await page.waitForFunction(() => window.mainMenu.vessel.phase === 'forms' && window.mainMenu.vessel.form !== 'ship', null, { timeout: 30000 });
  await page.waitForTimeout(3000);
  const f1 = await page.evaluate(() => mainMenu.vessel.form);
  await page.screenshot({ path: path.join(out, 'menu-forms.png') });
  ok(f1 && f1 !== 'ship', `then it becomes the levels' bodies (now ${f1})`);
  await page.click('#mm-rooms-tile');
  ok(await page.evaluate(() => !document.getElementById('mm-rooms').hidden && document.querySelectorAll('.mm-room').length === 13), 'ROOMS: the 13, each with its line and doors');
  await page.keyboard.press('Escape');
  ok(await page.evaluate(() => document.getElementById('mm-rooms').hidden), 'Esc closes the rooms first');
  await page.keyboard.press('Escape');
  await page.waitForURL(/index\.html/, { timeout: 60000 });
  ok(/index\.html/.test(page.url()), 'Esc again: START AGAIN, the splash');
  // THE FIELD ATLAS: look, and add to the flight plan, never fly
  await page.goto(`${base}/atlas.html#whole-brain-cemi`);
  await page.waitForFunction(() => window.atlas, null, { timeout: 60000 });
  await page.evaluate(() => localStorage.removeItem('soma-route'));
  ok(await page.evaluate(() => window.atlas.levels === 31 && document.querySelectorAll('.lvl').length === 31), 'the FIELD ATLAS: 31 levels by code');
  await page.click('[data-add="WB-HAL"]');
  ok(await page.evaluate(() => window.atlas.route().some(w => w.code === 'WB-HAL')), '+ FLIGHT PLAN: the great hall in MY ROUTE (to fly from JOURNEY)');
  await page.evaluate(() => localStorage.removeItem('soma-route'));
  // JOURNEY
  await page.goto(`${base}/journey.html`);
  await page.waitForFunction(() => window.journey, null, { timeout: 60000 });
  const s = () => page.evaluate(() => ({ check: journey.check(), fly: !document.getElementById('hg-fly').disabled }));
  const first = await page.evaluate(() => ({ levels: journey.levels, places: journey.places, eras: journey.eras }));
  ok(first.levels === 31 && first.places > 70 && first.eras > 80, `the model read: ${first.levels} levels, ${first.places} places, ${first.eras} eras`);
  let r = await s();
  ok(r.check.ok && r.fly && /FREE FLIGHT/.test(r.check.say), `free flight from the level itself: FLY allowed (${r.check.say.slice(0, 60)})`);
  await page.screenshot({ path: path.join(out, 'journey.png') });
  await page.evaluate(() => journey.set({ level: 'whole-brain-cemi', start: 'WB-HAL', dest: 'place', dlevel: 'whole-brain-cemi', to: 'WB-NEO' }));
  r = await s();
  ok(r.check.ok && /WB-HAL → WB-CAV → WB-NEO: THROUGH 2 DOORS/.test(r.check.say), `one level, a path of doors: ${r.check.say}`);
  await page.evaluate(() => journey.set({ to: 'WB-PFC' }));
  r = await s();
  ok(!r.check.ok && !r.fly, `one level, no door: FLY refused (${r.check.say.slice(0, 70)})`);
  await page.evaluate(() => journey.set({ dlevel: 'human-vertebrate', to: 'HV-HRT' }));
  r = await s();
  ok(r.check.ok && /BY THE TELEVATOR/.test(r.check.say), `another level, by the televator: ${r.check.say}`);
  const w = await page.evaluate(() => journey.waypoint({ code: 'WB-HAL', name: 'THE GREAT HALL', level: 'whole-brain-cemi', addresses: ['index.html#voyage=brain&hall=1', 'cockpit:brain-hall'] }));
  ok(w.view === 'level=whole-brain-cemi&voyage=brain&hall=1' && w.chamber === 'brain-hall', `a place as the cockpit's waypoint: ${w.view}, chamber ${w.chamber}`);
  // CONDITIONS: an era and the weather inside
  await page.evaluate(() => journey.set({ dest: 'expedition', exp: 'magic', era: 'cambrian' }));
  await page.click('[data-weather="stormy"]');
  ok(await page.evaluate(() => journey.flyUrl().includes('era=cambrian')), `TIME: the era in the cockpit's address (${await page.evaluate(() => journey.flyUrl())})`);
  await page.click('#hg-fly');
  await page.waitForURL(/ship\.html/, { timeout: 60000 });
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour, null, { timeout: 60000 }).catch(() => {});
  const f = await page.evaluate(() => ({ route: ship.cockpit.cockpit3d.route, phase: ship.cockpit.cockpit3d.tour?.phase, playing: window.somaIdle?.playing }));
  ok(f.route === 'magic' && f.phase && f.playing, `FLY: the cockpit, THE MAGICAL TRIP under way (${f.phase}), the idle pause seeing it play`);
  const wx = await page.evaluate(async () => { const m = await import('/fx-modes.js'); return { kept: localStorage.getItem('soma-weather'), modes: m.currentModes() }; });
  ok(wx.kept === 'stormy' && wx.modes?.F > 0.5, `WEATHER: kept (${wx.kept}) and standing for the modes while nothing plays (fear ${wx.modes?.F})`);
  await page.goto(`${base}/menu.html`);
  await page.waitForFunction(() => window.mainMenu, null, { timeout: 60000 });
  ok(await page.evaluate(() => window.mainMenu.continue && !document.getElementById('mm-continue').hidden), 'the menu\'s CONTINUE: the last journey remembered');
  // the cockpit as a room, AT REST (rule 12): the keys do not move it, it says how to fly
  await page.goto(`${base}/ship.html?view=cockpit&rest=1&level=human-vertebrate`);
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  await page.keyboard.press('ArrowDown');
  await page.waitForTimeout(1500);
  ok(await page.evaluate(() => window.ship.cockpit.level === 'human-vertebrate' && /SET OFF A JOURNEY/.test(document.querySelector('.cp3-rest')?.textContent ?? '')),
    'THE COCKPIT AT REST (a room): the keys do not fly it; it says SET OFF A JOURNEY');
  // ENTER from the vessel boards the cockpit AT REST too (rule 12: no side door into flight)
  await page.goto(`${base}/ship.html?level=human-vertebrate`);
  await page.waitForFunction(() => window.ship?.enter, null, { timeout: 120000 });
  await page.evaluate(() => window.ship.enter());
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  const lv0 = await page.evaluate(() => window.ship.cockpit.level);
  await page.keyboard.press('ArrowDown');
  await page.waitForTimeout(1500);
  ok(await page.evaluate(lv => /rest=1/.test(location.search) && window.ship.cockpit.level === lv && Boolean(document.querySelector('.cp3-rest')), lv0),
    'the vessel\'s ENTER: the cockpit at rest, a room (rule 12)');
  ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''}`);
} catch (e) {
  ok(false, `the check ran to the end (${e.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `journey check: ${failed} FAILED` : 'journey check: PASS');
process.exit(failed ? 1 : 0);
