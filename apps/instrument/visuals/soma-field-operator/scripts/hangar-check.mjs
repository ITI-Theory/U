// hangar-check.mjs: HANGAR (hangar.html, ISS-160 stage B), the start, in a real browser: the model read (31 levels, every
// place by code), THE FLIGHT PLAN checked by the model's rule (through doors on one level, a path of them; no door, no
// FLY; another level by the televator), a place as the cockpit's waypoint (its stop and room, its chamber), and FLY:
// an expedition opens the cockpit and starts it (the airlock), the idle pause seeing it play. Screenshot to
// bld/hangar/. Usage: npm run check:hangar. Exit 1 on any failure or page error.
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/hangar');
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
  await page.goto(`${base}/hangar.html`);
  await page.waitForFunction(() => window.hangar, null, { timeout: 60000 });
  const s = () => page.evaluate(() => ({ check: hangar.check(), fly: !document.getElementById('hg-fly').disabled }));
  const first = await page.evaluate(() => ({ levels: hangar.levels, places: hangar.places, atlas: document.querySelectorAll('.lvl').length }));
  ok(first.levels === 31 && first.places > 70 && first.atlas === 31, `the model read: ${first.levels} levels, ${first.places} places, the atlas lists ${first.atlas}`);
  let r = await s();
  ok(r.check.ok && r.fly && /FREE FLIGHT/.test(r.check.say), `free flight from the level itself: FLY allowed (${r.check.say.slice(0, 60)})`);
  await page.screenshot({ path: path.join(out, 'hangar.png') });
  await page.evaluate(() => hangar.set({ level: 'whole-brain-cemi', start: 'WB-HAL', dest: 'place', dlevel: 'whole-brain-cemi', to: 'WB-NEO' }));
  r = await s();
  ok(r.check.ok && /WB-HAL → WB-CAV → WB-NEO: THROUGH 2 DOORS/.test(r.check.say), `one level, a path of doors: ${r.check.say}`);
  await page.evaluate(() => hangar.set({ to: 'WB-PFC' }));
  r = await s();
  ok(!r.check.ok && !r.fly, `one level, no door: FLY refused (${r.check.say.slice(0, 70)})`);
  await page.evaluate(() => hangar.set({ dlevel: 'human-vertebrate', to: 'HV-HRT' }));
  r = await s();
  ok(r.check.ok && /BY THE TELEVATOR/.test(r.check.say), `another level, by the televator: ${r.check.say}`);
  const w = await page.evaluate(() => hangar.waypoint({ code: 'WB-HAL', name: 'THE GREAT HALL', level: 'whole-brain-cemi', addresses: ['index.html#voyage=brain&hall=1', 'cockpit:brain-hall'] }));
  ok(w.view === 'level=whole-brain-cemi&voyage=brain&hall=1' && w.chamber === 'brain-hall', `a place as the cockpit's waypoint: ${w.view}, chamber ${w.chamber}`);
  await page.evaluate(() => hangar.set({ dest: 'expedition', exp: 'magic' }));
  await page.click('#hg-fly');
  await page.waitForURL(/ship\.html/, { timeout: 60000 });
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour, null, { timeout: 60000 }).catch(() => {});
  const f = await page.evaluate(() => ({ route: ship.cockpit.cockpit3d.route, phase: ship.cockpit.cockpit3d.tour?.phase, playing: window.somaIdle?.playing }));
  ok(f.route === 'magic' && f.phase && f.playing, `FLY: the cockpit, THE MAGICAL TRIP under way (${f.phase}), the idle pause seeing it play`);
  await page.goto(`${base}/hangar.html`);
  await page.waitForFunction(() => window.hangar, null, { timeout: 60000 });
  ok(!(await page.isDisabled('#hg-continue')), 'CONTINUE: the last flight remembered');
  ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''}`);
} catch (e) {
  ok(false, `the check ran to the end (${e.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `hangar check: ${failed} FAILED` : 'hangar check: PASS');
process.exit(failed ? 1 : 0);
