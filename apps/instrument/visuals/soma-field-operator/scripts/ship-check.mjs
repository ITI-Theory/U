// ship-check.mjs: THE VESSEL (ship.html, ISS-145 phase 1). The hull's shape (pure), then the page: the three
// skins, the density dial, the sketch, the poke (the horn) and the address. Screenshots of each skin to bld/ship/.
// Usage: npm run check:ship.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { mkdirSync } from 'node:fs';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const out = fileURLToPath(new URL('../../../../../bld/ship/', import.meta.url));
mkdirSync(out, { recursive: true });

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
page.setDefaultNavigationTimeout(120000);   // vite transforms a changed module on its first load: slow on a busy machine
await page.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
const st = () => page.evaluate(() => window.ship.state);

await page.goto(`${base}/ship.html`);
await page.waitForFunction(() => window.ship, null, { timeout: 30000 });
// the hull (pure, from the module the page uses)
const hull = await page.evaluate(async () => {
  const m = await import('./ship.js');
  const r = [0, 0.1, 0.3, 0.55, 0.8, 1].map(m.radiusAt);
  return { r, fins: m.finOutlines().length, sparse: m.hullLines(8, 0).length, dense: m.hullLines(96, 0).length, sketched: m.hullLines(32, 1).length, plain: m.hullLines(32, 0).length };
});
ok(hull.r[0] === 0 && hull.r[3] > hull.r[1] && hull.r[3] > hull.r[5] && hull.r[5] > 0, `a round sub: a closed nose, full in the middle, a tapered tail (${hull.r.map(x => x.toFixed(2)).join(' ')})`);
ok(hull.fins === 3, 'three fins');
ok(hull.dense > hull.sparse * 4, `density: ${hull.sparse} lines sparse, ${hull.dense} dense`);
ok(hull.sketched > hull.plain * 2, `sketch: extra strokes (${hull.plain} plain, ${hull.sketched} sketched)`);

let s = await st();
ok(s.skin === 'wire' && s.density === 32, `opens as WIRE at 32: ${s.lines} lines`);
for (const skin of ['field', 'silver', 'wire']) {
  await page.click(`[data-skin="${skin}"]`);
  await page.waitForTimeout(600);
  ok((await st()).skin === skin && new URL(page.url()).searchParams.get('skin') === skin, `${skin.toUpperCase()}: the skin and the address`);
  await page.screenshot({ path: `${out}${skin}.png` });
}
await page.fill('#sh-density', '72');
await page.dispatchEvent('#sh-density', 'input');
await page.fill('#sh-sketch', '1');
await page.dispatchEvent('#sh-sketch', 'input');
await page.waitForTimeout(600);
s = await st();
ok(s.density === 72 && s.sketch === 1 && s.lines > 400, `the pencil drawing: density ${s.density}, sketch ${s.sketch}, ${s.lines} lines`);
await page.screenshot({ path: `${out}pencil.png` });

await page.click('#sh-poke');
await page.waitForTimeout(400);
s = await st();
ok(s.pokes === 1 && s.skin === 'field', 'POKE: the horn sounds and the hull goes to FIELD, a ring of light over it');
await page.keyboard.press(' ');
ok((await st()).pokes === 2, 'space pokes too');
await page.screenshot({ path: `${out}poke.png` });

await page.goto(`${base}/ship.html?skin=silver&density=40&sketch=0.25&cockpit=flat`);   // the flat cockpit: the canopy frame
await page.waitForFunction(() => window.ship, null, { timeout: 30000 });
s = await st();
ok(s.skin === 'silver' && s.density === 40 && s.sketch === 0.25, 'the address sets the skin, the density and the sketch');

// the flat cockpit (phase 3; ?cockpit=flat since the 3D one, 3 Dec): ENTER, the canopy the app's own level view, the lever and the drums its address, the horn a poke
await page.click('#sh-enter');
await page.waitForFunction(() => document.body.classList.contains('in-cockpit'), null, { timeout: 15000 });
let c = await page.evaluate(() => window.ship.cockpit);
ok(c.floors === 21 && c.level === 'human-vertebrate' && (await st()).view === 'cockpit', `ENTER: aboard, ${c.floors} levels on the lever, at ${c.level}`);
const canopy = page.frameLocator('#sh-canopy');
const frame = () => page.frames().find(f => f.url().includes('tile=canopy'));
await page.waitForFunction(() => document.querySelector('#sh-canopy').src.includes('tile=canopy'), null, { timeout: 10000 });
for (let k = 0; k < 120 && !frame(); k++) await page.waitForTimeout(250);
await frame().waitForSelector('#poke', { state: 'attached', timeout: 90000 });
ok(frame().url().includes('level=human-vertebrate') && frame().url().includes('ui=clean'), 'the canopy: the level view, clean');
await page.fill('#sh-level', '0');
await page.dispatchEvent('#sh-level', 'input');
await page.waitForTimeout(500);
c = await page.evaluate(() => window.ship.cockpit);
ok(c.level === 'quantum-foam' && (await frame().evaluate(() => location.hash)).includes('level=quantum-foam'), `the lever down: ${c.level}, the canopy follows`);
ok((await page.textContent('#sh-level-name')).includes('QUANTUM FOAM'), `the lever's name: ${await page.textContent('#sh-level-name')}`);
await page.click('#sh-date-back');
await page.waitForTimeout(400);
c = await page.evaluate(() => window.ship.cockpit);
ok(c.era && (await frame().evaluate(() => location.hash)).includes(`era=${c.era}`) && !(await page.textContent('#sh-drum-time')).startsWith('TODAY'), `the drums: ${c.era} (${(await page.textContent('#sh-drum-time')).replace('the date', '')})`);
await page.click('#sh-date-off');
ok((await page.evaluate(() => window.ship.cockpit)).era === null, 'NOW: no era');
const before = await frame().evaluate(() => Number(document.body.dataset.pokes ?? 0));
await page.click('#sh-horn');
await page.waitForTimeout(600);
ok(await frame().evaluate(() => Number(document.body.dataset.pokes ?? 0)) === before + 1, 'the horn: a poke, and the canopy answers it');
await page.screenshot({ path: `${out}cockpit.png` });
await page.click('#sh-leave');
ok(!(await page.evaluate(() => document.body.classList.contains('in-cockpit'))) && (await st()).view === 'dock', 'GO OUTSIDE: back to the dock');
await page.goto(`${base}/ship.html?view=cockpit&level=stellar`, { timeout: 120000 });   // the cockpit's first load: vite may still be transforming it
await page.waitForFunction(() => window.ship?.cockpit.level === 'stellar', null, { timeout: 90000 }).catch(() => {});
// a slow software renderer can lose the first load's race (seen once in three runs): one reload, then judge
if ((await page.evaluate(() => window.ship?.cockpit?.level)) !== 'stellar') {
  await page.reload();
  await page.waitForFunction(() => window.ship?.cockpit.level === 'stellar', null, { timeout: 90000 }).catch(() => {});
}
ok(/ITS CLOCK/.test(await page.textContent('#sh-level-clock')) && /FIELD scalar, oscillating/.test(await page.textContent('#sh-level-clock')), `the cockpit's clock and field: ${(await page.textContent('#sh-level-clock')).slice(0, 70)}`);
{ const ck = await page.evaluate(() => ({ c: window.ship?.cockpit, url: location.href, cls: document.body.className })); ok(ck.c?.level === 'stellar', `the address opens the cockpit at a floor (${ck.c?.level}; ${ck.url.split('/').pop()}; ${ck.cls})`); }
// the 3D cockpit (cockpit3d.js; the author, 3 Dec): one screen; the dome projects THE WORLDS, a world becomes the
// target, the televator's arc and the keys move the level, Esc goes outside
await page.goto(`${base}/ship.html?view=cockpit&level=human-vertebrate`);
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
{
  const k3 = await page.evaluate(() => window.ship.cockpit);
  ok(k3.cockpit3d?.running && await page.locator('.cp3-canvas').isVisible() && !(await page.evaluate(() => document.querySelector('#sh-canopy').getAttribute('src'))),
    `3D: the cockpit drawn, no canopy frame loaded (the target ${k3.cockpit3d?.target})`);
  await page.keyboard.press('3');
  await page.waitForTimeout(300);
  ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.target)) === 't3' && new URL(page.url()).searchParams.get('world') === 't3'
    && (await page.textContent('.cp3-hud')).includes('T-3'), 'a world: 3 makes T-3 the target (the address, the HUD\'s INFO)');
  await page.locator('.cp3-tick[data-floor="0"] rect').click({ force: true });
  await page.waitForTimeout(300);
  ok((await page.evaluate(() => window.ship.cockpit.level)) === 'quantum-foam', 'THE LEVELS\' gauge down the glass: a click on its lowest level');
  await page.keyboard.press('ArrowUp');
  await page.waitForTimeout(300);
  const up = await page.evaluate(() => window.ship.cockpit.level);
  ok(up !== 'quantum-foam' && (await page.textContent('.cp3-hud')).includes('2/21'), `↑: up a floor (${up})`);
  // THE ROUTE: P makes this level a waypoint, two levels down, the gauge's ▷ marks it NEXT, N flies the leg back
  await page.evaluate(() => localStorage.removeItem('soma-route'));
  const planned = await page.evaluate(() => window.ship.cockpit.level);
  await page.keyboard.press('p');
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('ArrowDown');
  await page.waitForTimeout(300);
  let pl = await page.evaluate(() => window.ship.cockpit.cockpit3d.plan);
  ok(pl.floors.join() === planned && pl.next?.floor === planned && (await page.textContent('.cp3-hud')).includes('NEXT'), `the route: P makes ${planned} a waypoint, ▷ NEXT on the levels' gauge`);
  ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.journey)).join() === 'now,waypoint', 'the journey round the table: NOW, then the NEXT dome');
  await page.keyboard.press('n');
  await page.waitForFunction(p => window.ship.cockpit.level === p && window.ship.cockpit.cockpit3d.plan.floors.length === 0, planned, { timeout: 60000 }).catch(() => {});
  await page.waitForTimeout(300);
  pl = await page.evaluate(() => window.ship.cockpit.cockpit3d.plan);
  ok((await page.evaluate(() => window.ship.cockpit.level)) === planned && pl.floors.length === 0 && pl.flown.length >= 3,
    `N: the leg flown back to ${planned}, the waypoint done, the legs in the log (${pl.flown.length})`);
// + DATE (ISS-158): a date waypoint; ▷ its era on the time bar (the DATE gauge) beside ▶ now; N flies to it
await page.evaluate(() => { localStorage.setItem('soma-route', JSON.stringify([{ view: 'era=planck-epoch', from: 'check' }]));
  new BroadcastChannel('soma-cockpit').postMessage({ type: 'gauge', gauge: 'date' }); });
await page.waitForTimeout(500);
const dNext = await page.evaluate(() => window.ship.cockpit.cockpit3d.plan.next);
const dBar = await page.textContent('.cp3-hud');
await page.keyboard.press('n');
await page.waitForTimeout(500);
const dNow = await page.evaluate(() => [window.ship.cockpit.era, window.ship.cockpit.cockpit3d.plan.next]);
ok(dNext?.era === 'planck-epoch' && dBar.includes('▷ PLANCK EPOCH') && dNow[0] === 'planck-epoch' && dNow[1] === null,
  `+ DATE: ▷ ${dNext?.era} on the time bar, N flies to it (now ${dNow[0]}), the waypoint done`);
await page.evaluate(() => { document.getElementById('sh-date-off')?.click(); new BroadcastChannel('soma-cockpit').postMessage({ type: 'gauge', gauge: 'phi' }); });
await page.waitForTimeout(300);
// + WORM (ISS-158): N jumps to the wormhole's level, the document's claim on the glass
const wormTo = (await page.evaluate(() => window.ship.cockpit.level)) === 'quantum-foam' ? 'string-boundary' : 'quantum-foam';
await page.evaluate(to => localStorage.setItem('soma-route', JSON.stringify([{ view: `level=${to}`, label: 'WORM', from: 'check',
  worm: { from: to === 'quantum-foam' ? 'string-boundary' : 'quantum-foam', to, document: 'P11', line: 387, quote: 'worldsheet SHO is G evaluated at the string scale (Scale 1)', similarity: 0.76 } }])), wormTo);
await page.waitForTimeout(300);
await page.keyboard.press('n');
await page.waitForFunction(to => window.ship.cockpit.level === to, wormTo, { timeout: 60000 }).catch(() => {});
const wg = await page.evaluate(() => ({ level: window.ship.cockpit.level, glass: document.querySelector('.cp3-worm:not([hidden])')?.textContent ?? '' }));
ok(wg.level === wormTo && wg.glass.includes('P11 l.387') && wg.glass.includes('worldsheet'), `+ WORM: N jumps to ${wg.level}, the claim on the glass (${wg.glass.slice(0, 48)}...)`);
// THE VESSEL BY ITS MEDIUM (ISS-158): the level's state of matter sets the display under the glass; SCI-FI its craft,
// and THE SCALE RULE the hull's size against the cockpit's
{
  const go = async lv => { await page.evaluate(f => new BroadcastChannel('soma-cockpit').postMessage({ type: 'go', floor: f }), lv);
    await page.waitForFunction(f => window.ship.cockpit.level === f, lv, { timeout: 60000 }).catch(() => {}); await page.waitForTimeout(300); };
  const seen = [];
  for (const [lv, md, el] of [['cellular-synaptic', 'liquid', '.cp3-sweep'], ['society-city', 'surface', '.cp3-road'], ['animal-swarm', 'gas', 'line'],
    ['geological', 'solid', '.cp3-thrust'], ['stellar', 'plasma', 'path'], ['atomic', 'particle', 'circle'], ['galaxy-cluster', 'vacuum', 'ellipse']]) {
    await go(lv);
    const r = await page.evaluate(sel => ({ md: window.ship.cockpit.cockpit3d.medium, hud: document.querySelector('.cp3-medium')?.dataset.medium,
      has: Boolean(document.querySelector(`.cp3-medium ${sel}`)), label: document.querySelector('.cp3-medium text')?.textContent }), el);
    seen.push(r.md === md && r.hud === md && r.has ? r.label : `WRONG at ${lv}: ${JSON.stringify(r)}`);
  }
  ok(seen.every(s => !s.startsWith('WRONG')), `the media: ${seen.join(' / ')}`);
  await go('geological');
  const col = await page.evaluate(() => [...document.querySelectorAll('.cp3-medium text')].map(x => x.textContent).join(' | '));
  ok(col.includes('GLARUS') && col.includes('Verrucano') && col.includes('THE GLARUS THRUST') && col.includes('Flysch'), `the Mole's strata at Glarus: older on younger (${col.slice(0, 90)}...)`);
  // SCI-FI: the craft per medium, and the hull's scale against the cockpit's (below human a bubble, above it grows)
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'theme', theme: 'scifi' }));
  await page.waitForTimeout(300);
  const crafts = [];
  for (const lv of ['atomic', 'cellular-synaptic', 'geological', 'society-city', 'animal-swarm', 'orbital-system', 'stellar', 'galactic-disc', 'cosmic-web']) {
    await go(lv);
    const c = await page.evaluate(() => window.ship.cockpit.cockpit3d.craft);
    crafts.push([lv, c.id, c.scale, c.theme, c.hull, c.handover]);
  }
  const ids = crafts.map(c => c[1]).join(), small = crafts[0][2], big = crafts.at(-1)[2];
  ok(crafts.every(c => c[3] === 'scifi' && c[4] === c[1]) && ids === 'microscope,sub,mole,car,plane,rocket,probe,ship,station' && small < 1 && big > 1,
    `SCI-FI: ${ids.replace(/,/g, ' > ')}; the hull ${small.toFixed(2)} of the cockpit at the atom, ${big.toFixed(2)} at the cosmic web`);
  const hand = crafts.find(c => c[0] === 'animal-swarm')?.[5];
  ok(hand === 'THE CAR BECOMES THE PLANE', `the handover on the way from the city to the swarm: ${hand}`);
  await page.keyboard.press('v');   // FOLLOW: the craft seen from outside
  await page.waitForTimeout(600);
  await page.screenshot({ path: `${out}scifi-station.png` });
  const crewIn = await page.evaluate(() => window.ship.cockpit.cockpit3d.craft.figure);
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'figure', on: false })); await page.waitForTimeout(300);
  const crewOff = await page.evaluate(() => window.ship.cockpit.cockpit3d.craft.figure);
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'figure', on: true })); await page.waitForTimeout(300);
  ok(crewIn === true && crewOff === false, `the figure for scale: a crew member beside the vessel from FOLLOW, switched off and on (${crewIn} ${crewOff})`);
  await page.keyboard.press('v'); await page.keyboard.press('v');
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'theme', theme: 'default' }));
  await page.waitForTimeout(300);
}
// THE PILOT BOOK (ISS-158): the cockpit keeps the flight as it is flown
const pb = await page.evaluate(() => JSON.parse(localStorage.getItem('soma-pilot-book') || '[]'));
const flownNow = (await page.evaluate(() => window.ship.cockpit.cockpit3d.plan.flown)).length;
ok(pb.length >= 1 && pb.at(-1).legs.length === flownNow && Array.isArray(pb.at(-1).route),
  `the pilot book: this flight kept, ${pb.at(-1)?.legs.length} legs, the route it began with (${pb.at(-1)?.route.length})`);
  // THE EFB: Tab opens the tablet over the cockpit, the EFB page in it, its plan the same route
  await page.keyboard.press('Tab');
  await page.waitForTimeout(500);
  ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.efb)) === true && (await page.locator('.cp3-efb iframe').getAttribute('src')).includes('efb.html'), 'Tab: the EFB opens over the cockpit');
  // AIRCRAFT (ISS-158): the vessel's form at the cockpit's floor, and its skin set from the EFB on the ship
  {
    const efbFrame = page.frameLocator('.cp3-efb iframe');
    const fr = await (await page.locator('.cp3-efb iframe').elementHandle()).contentFrame();   // the cockpit's own EFB
    // AIRCRAFT held until the ship has answered and the skins can be set
    await fr.waitForFunction(() => { if (!window.efb) return false; if (window.efb.app !== 'aircraft') window.efb.app = 'aircraft';
      return Boolean(window.efb.vessel) && document.querySelectorAll('input[name="skin"]:not([disabled])').length === 3; }, null, { timeout: 60000, polling: 250 });
    const before = (await st()).skin;
    const want = before === 'field' ? 'silver' : 'field';
    await fr.evaluate(v => document.querySelector(`input[name="skin"][value="${v}"]`).click(), want);
    await page.waitForTimeout(600);
    const now = await efbFrame.locator('.efb__main h3 + p b').first().textContent();
    ok((await st()).skin === want && now.length > 0, `AIRCRAFT: the vessel now ${now}; its skin set from the EFB (${before} to ${want})`);
    await fr.evaluate(v => document.querySelector(`input[name="skin"][value="${v}"]`)?.click(), before);
    await fr.evaluate(() => document.querySelector('input[name="skin"]:checked')?.focus());
    await page.waitForTimeout(300);
  }
  await page.keyboard.press('Escape');   // the focus is in the EFB's frame: it forwards Esc to the cockpit
  await page.waitForTimeout(300);
  ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.efb)) === false && (await st()).view === 'cockpit', 'Esc: the EFB put down, still aboard');
  await page.screenshot({ path: `${out}cockpit3d.png` });
  await page.keyboard.press('Escape');
  ok((await st()).view === 'dock' && !(await page.evaluate(() => window.ship.cockpit.cockpit3d.running)), 'Esc: outside, the cockpit stopped');
}
// THE GRAND TOUR (route-default.js), flown 40 times faster (?tourspeed=40): a cruise at each level, an ILS approach to a
// televator, the jump through it, on to the end in the cell; ■ comes back
await page.evaluate(() => localStorage.removeItem('soma-route'));
await page.goto(`${base}/ship.html?view=cockpit&tourspeed=40`, { timeout: 120000 });
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit.level)) === 'cosmic-web' && (await page.evaluate(() => window.ship.cockpit.cockpit3d.plan.next?.floor)) === 'cosmic-filaments',
  'THE GRAND TOUR by default: at the cosmic web, the voids NEXT');
await page.click('.cp3-taskbar [data-run="start"]');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour.phase === 'approach' && window.ship.cockpit.cockpit3d.tour.tele, null, { timeout: 30000 }).catch(() => {});
await page.waitForTimeout(150);
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.tour.log)).includes('approach'), '▶: a cruise, then the approach to a televator');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour.phase === 'arrived', null, { timeout: 420000 }).catch(() => {});
const tl = await page.evaluate(() => window.ship.cockpit.cockpit3d.tour.log);
ok((await page.evaluate(() => window.ship.cockpit.level)) === 'molecular' && (await page.evaluate(() => window.ship.cockpit.cockpit3d.outside)) === 'cytoplasm' && tl.filter(x => x === 'jump').length === 8,
  `the tour flown down nine levels to its end, the cytoplasm outside (${tl.join(' ')})`);
await page.click('.cp3-taskbar [data-run="stop"]');
await page.waitForFunction(() => window.ship.cockpit.level === 'cosmic-web', null, { timeout: 15000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit.level)) === 'cosmic-web' && (await page.evaluate(() => window.ship.cockpit.cockpit3d.plan.next?.floor)) === 'cosmic-filaments', '■: back at the cosmic web, the route as it was');
// THE MAGICAL TRIP (?route=magic), 80 times faster: the explorer's chambers outside the glass in turn, doorways between
// them, a televator up into the blood, the voyage to the lungs at the end; then the GRAND TOUR loaded back from the taskbar
await page.goto(`${base}/ship.html?view=cockpit&route=magic&tourspeed=80`, { timeout: 120000 });
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
await page.click('.cp3-taskbar [data-run="start"]');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour.phase === 'arrived', null, { timeout: 300000 }).catch(() => {});
const mt = await page.evaluate(() => window.ship.cockpit.cockpit3d.tour);
ok(mt.log[0] === 'airlock' && mt.phase === 'arrived', `EXPEDITION 02: out through the airlock, to its end (${mt.log[0]})`);
ok(mt.chambers.join(' ') === 'brain-hall brain-cave cave thought-atrium vessel body-atrium voyage:heart>lung-l', `THE MAGICAL TRIP: the chambers in turn (${mt.chambers.join(' ')})`);
ok(mt.phase === 'arrived' && (await page.evaluate(() => window.ship.cockpit.level)) === 'human-vertebrate' && mt.log.filter(x => x === 'door').length === 5 && mt.log.filter(x => x === 'jump').length === 1,
  `to the lungs: five doorways, one televator up into the blood (${mt.log.join(' ')})`);
await page.click('.cp3-taskbar [data-bar="routes"]');
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.route)) === 'grand' && (await page.evaluate(() => window.ship.cockpit.cockpit3d.chamber)) === null, 'the taskbar\'s route: back to THE GRAND TOUR, the chamber gone');
ok((await page.locator('.cp3-taskbar [data-bar="routes"]').textContent()).startsWith('EXP 01'), 'the route button names the expedition (EXP 01)');
// THE LOOK (bio-look.js): NEON by default; WARM from another window (the storage event) reaches the cockpit
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.look)) === 'neon', 'the look: NEON by default');
await page.evaluate(() => { localStorage.setItem('soma-bio-look', 'warm'); dispatchEvent(new CustomEvent('soma-bio-look', { detail: 'warm' })); });
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.look)) === 'warm', 'WARM: set, and the cockpit reads it');
await page.evaluate(() => { localStorage.setItem('soma-bio-look', 'neon'); dispatchEvent(new CustomEvent('soma-bio-look', { detail: 'neon' })); });
// THE GENERATORS outside the canopy, level by level (worlds.js): the neurons at the brain, the bone at the human level
await page.goto(`${base}/ship.html?view=cockpit&level=human-vertebrate`, { timeout: 120000 });
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.outside)) === 'bone', 'at the human level, outside the canopy the bone (foam.js)');
ok((await page.evaluate(() => window.ship.cockpit.nowHolo ?? window.ship.cockpit.cockpit3d.nowHolo)) > 100, 'the NOW dome: the foam\'s rule in small');
// a level's worlds in turn (the author, 7 Dec): the human's bone, then the arteries, behind the shield, then the bone again
const turn = await page.evaluate(() => window.ship.cockpit.cockpit3d.outsideTurn);
ok(turn?.worlds?.join() === 'bone,arteries', `THE HUMAN LEVEL'S WORLDS in turn: ${turn?.worlds?.join(', ')}`);
await page.evaluate(() => window.ship.cycleWorlds());
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.outside === 'arteries', null, { timeout: 60000 }).catch(() => {});
const shut = await page.evaluate(() => window.ship.cockpit.cockpit3d.jump.shield);
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.outside)) === 'arteries', `the next turn: the arteries (tubes.js), the shield at ${shut}`);
await page.evaluate(() => window.ship.cycleWorlds());
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.outside === 'bone', null, { timeout: 60000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.outside)) === 'bone', 'and round again: the bone');
await page.keyboard.press('ArrowDown'); await page.keyboard.press('ArrowDown'); await page.keyboard.press('ArrowDown');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.outside === 'cytoplasm', null, { timeout: 20000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit.cockpit3d.outside)) === 'cytoplasm', 'three levels down, at the molecules: the cytoplasm (cloud.js)');
// back to a light floor (the stars) for the rest: on SwiftShader a raymarched world takes seconds a frame
await page.goto(`${base}/ship.html?view=cockpit&level=stellar`);
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
// THE SLICE (foam.js createSliceWorld): the bone's foam cut through, a range of mountains, on the generators' page
{
  const sp = await browser.newPage({ viewport: { width: 1000, height: 640 } });
  await sp.goto(`${base}/filaments.html?preset=bone&slice=1`);
  await sp.waitForFunction(() => window.filaments?.preset, null, { timeout: 60000 }).catch(() => {});
  ok((await sp.evaluate(() => window.filaments?.slice)) === true && !(await sp.locator('#fl-slice').isHidden()), 'THE SLICE: the bone cut through, mountains (the SLICE switch shown for the foam)');
  await sp.goto(`${base}/filaments.html?preset=cell`);
  await sp.waitForFunction(() => window.filaments?.preset === 'cell', null, { timeout: 60000 }).catch(() => {});
  ok(await sp.locator('#fl-slice').isHidden(), 'no SLICE for a world that is not a foam');
  // THE FIGURE FOR SCALE (ISS-159): the ship and a crew member ahead in view, on by default; FIGURE switches it
  const fig0 = await sp.evaluate(() => window.filaments.figure);
  await sp.click('#fl-figure'); const fig1 = await sp.evaluate(() => window.filaments.figure);
  await sp.click('#fl-figure'); const fig2 = await sp.evaluate(() => window.filaments.figure);
  await sp.waitForTimeout(1500); await sp.screenshot({ path: `${out}figure-cell.png` });
  ok(fig0 === true && fig1 === false && fig2 === true, `the figure for scale on the generator page: on by default, FIGURE off and on (${fig0} ${fig1} ${fig2})`);
  // TUBES (tubes.js): the arteries and the mantle's plumes on the page, each measuring its own forks
  for (const [pre, fork] of [['arteries', 'forks'], ['plumes', 'joins']]) {
    await sp.goto(`${base}/filaments.html?preset=${pre}`);
    await sp.waitForFunction(p => window.filaments?.preset === p, pre, { timeout: 60000 }).catch(() => {});
    const cap = await sp.textContent('#fl-caption');
    ok(new RegExp(`\\d+ ${fork}, the flow in against the flow out within 0\\.0\\d\\d%`).test(cap), `TUBES, ${pre}: Murray's law at every fork, the flow conserved (${cap.split('Measured here: ')[1]})`);
  }
  await sp.close();
}
// THE VIEW and THE HUD (the taskbar): COCKPIT by default, the HUD on; FOLLOW shows the vessel, FRONT drops the cockpit; both kept
const cv = () => page.evaluate(() => ({ ...window.ship.cockpit.cockpit3d, hudShown: document.querySelector('.cp3-hud').checkVisibility() }));
let v3 = await cv();
ok(v3.view === 'cockpit' && v3.hud && v3.hudShown, 'the cockpit view and the HUD on by default');
await page.click('.cp3-taskbar [data-view="follow"]');
v3 = await cv(); ok(v3.view === 'follow' && v3.vessel, 'FOLLOW: outside, behind the vessel');
await page.click('.cp3-taskbar [data-view="front"]');
await page.click('.cp3-taskbar [data-bar="hud"]');
v3 = await cv(); ok(v3.view === 'front' && !v3.hud && !v3.hudShown, 'FRONT, the HUD off');
await page.reload();
await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
v3 = await cv(); ok(v3.view === 'front' && !v3.hud, 'the view and the HUD kept over a reload');
await page.keyboard.press('h'); await page.keyboard.press('v');
v3 = await cv(); ok(v3.view === 'cockpit' && v3.hud && v3.hudShown, 'H the HUD back, V round to the cockpit');
// THE JUMP: ZOOM by default (the outside swapped halfway); SHIELD closes the field over the glass, then opens it; ⛨ by hand
ok(v3.jump.style === 'zoom', 'the jump: ZOOM by default');
await page.click('.cp3-taskbar [data-jump="shield"]');
const lv0 = await page.evaluate(() => window.ship.cockpit.level);
await page.keyboard.press('ArrowDown');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.jump.busy, null, { timeout: 15000 }).catch(() => {});   // it starts on the next frame
await page.waitForFunction(() => !window.ship.cockpit.cockpit3d.jump.busy && window.ship.cockpit.cockpit3d.jump.shield < 0.1, null, { timeout: 15000 }).catch(() => {});
v3 = await cv(); ok(v3.jump.style === 'shield' && v3.jump.peak > 0.9, `SHIELD: the force field closed during the jump (its peak ${v3.jump.peak})`); ok(!v3.jump.busy && v3.jump.shield < 0.1 && (await page.evaluate(() => window.ship.cockpit.level)) !== lv0, 'SHIELD: open again, a level down');
await page.click('.cp3-taskbar [data-bar="field"]');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.jump.shield > 0.8, null, { timeout: 8000 }).catch(() => {});
v3 = await cv(); ok(v3.jump.byHand && v3.jump.shield > 0.8, '⛨: the field closed by hand');
await page.click('.cp3-taskbar [data-bar="field"]'); await page.click('.cp3-taskbar [data-jump="zoom"]');
// 3D: the app's stereo setting, side by side; the flat HUD hidden in it; off again
await page.click('.cp3-taskbar [data-bar="stereo"]');
v3 = await cv(); ok(v3.stereo === 'half' && !v3.hudShown && (await page.evaluate(() => localStorage.getItem('soma-stereo'))) === 'half', '3D: HALF (side by side), the HUD hidden, the app\'s setting');
await page.click('.cp3-taskbar [data-bar="stereo"]'); await page.click('.cp3-taskbar [data-bar="stereo"]');
v3 = await cv(); ok(v3.stereo === 'off' && v3.hudShown, '3D: FULL, then OFF, the HUD back');
// THE MICRO ZOOM: the wheel on the view shrinks the vessel a little (the world grows), a line on THE LEVELS; a level resets it
await page.mouse.move(640, 300);
for (let i = 0; i < 6; i++) await page.mouse.wheel(0, -80);
await page.waitForTimeout(300);
v3 = await cv(); ok(v3.micro > 0.3 && (await page.locator('.cp3-hud .cp3-micro').count()) === 1, `the micro zoom: the vessel a little smaller (${v3.micro.toFixed(2)}), its line on THE LEVELS`);
await page.keyboard.press('ArrowDown');
await page.waitForFunction(() => window.ship.cockpit.cockpit3d.micro === 0, null, { timeout: 8000 }).catch(() => {});
v3 = await cv(); ok(v3.micro === 0, 'a level down: the micro zoom reset');
// STAND (the default) or SEAT, kept
ok(v3.pose === 'stand', 'standing by default');
await page.click('.cp3-taskbar [data-bar="pose"]');
v3 = await cv(); ok(v3.pose === 'seat' && (await page.evaluate(() => localStorage.getItem('soma-cockpit-pose'))) === 'seat', 'SEAT, kept');
await page.click('.cp3-taskbar [data-bar="pose"]');
// the film's shrink (phase 4): from the dock to a level, aboard at the end
await page.goto(`${base}/ship.html?skin=field`);
await page.waitForFunction(() => window.ship && document.querySelector('#sh-shrink-to').options.length === 21, null, { timeout: 30000 });
await page.selectOption('#sh-shrink-to', 'cellular-synaptic');
await page.click('#sh-shrink');
await page.waitForTimeout(1100);
await page.screenshot({ path: `${out}shrink.png` });
await page.waitForFunction(() => document.body.classList.contains('in-cockpit'), null, { timeout: 15000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.cockpit)).level === 'cellular-synaptic' && (await st()).view === 'cockpit', 'SHRINK: the ship grows small, the world large; aboard at the cell');
ok((await page.evaluate(() => window.ship.form)).id === 'bacterium', `on the way it became the cell's own body: ${(await page.evaluate(() => window.ship.form)).name}`);
// BECOME: each level's own body, morphed through the field; the landscape's marble and glider; the address keeps it
await page.goto(`${base}/ship.html?skin=field`);
await page.waitForFunction(() => window.ship && document.querySelector('#sh-become').options.length > 20, null, { timeout: 30000 });
ok(await page.evaluate(() => document.querySelector('#sh-become').options.length) === 24, 'BECOME: the ship, the 21 levels\' bodies, the marble and the glider');
await page.selectOption('#sh-become', 'pulsar');
await page.waitForTimeout(500);
const mid = await page.evaluate(() => window.ship.form);
await page.waitForFunction(() => window.ship.form.morph === 1, null, { timeout: 5000 }).catch(() => {});
const fin = await page.evaluate(() => window.ship.form);
ok(mid.morph > 0 && mid.morph < 1 && fin.id === 'pulsar' && fin.morphVisible && new URL(page.url()).searchParams.get('become') === 'pulsar', `the morph: ${mid.morph.toFixed(2)} on the way, then ${fin.name}`);
ok((await page.textContent('#sh-form-note')).includes('interpretive'), `labelled: ${(await page.textContent('#sh-form-note')).slice(0, 70)}`);
await page.goto(`${base}/ship.html?become=marble`);
await page.waitForFunction(() => window.ship?.form.id === 'marble', null, { timeout: 30000 }).catch(() => {});
ok((await page.evaluate(() => window.ship.form)).id === 'marble', 'the address: ?become=marble (over the landscape, the state)');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

// START (ISS-145 phase 5): the setting sends a start to the MAIN MENU (the default, 7 Dec), the ship or a room; an address
// and ?start=worlds never. The splash comes first in a session (7 Dec): these starts are later in a session (the splash
// seen); the first of a session shows the splash and waits for its ENTER
// (a redirect is waited for, up to 60 s: on a cold server on a busy machine it lands late; a page that should stay is given 2.5 s to move)
const at = async (url, key, expect = '/index.html', seen = true) => {
  const p = await browser.newPage({ viewport: { width: 1000, height: 700 } });
  await p.addInitScript(([k, s]) => { if (k) localStorage.setItem('soma-start', k); else localStorage.removeItem('soma-start'); if (s) sessionStorage.setItem('zusf-abstract-acknowledged', 'true'); }, [key ?? '', seen]);
  await p.goto(`${base}${url}`, { waitUntil: 'commit', timeout: 120000 });
  if (expect === '/index.html') await p.waitForTimeout(2500);
  else await p.waitForURL(u => u.pathname === expect, { timeout: 60000, waitUntil: 'commit' }).catch(() => {});   // cold, under load: up to a minute
  const path = new URL(p.url()).pathname;
  await p.close();
  return path;
};
ok((await at('/index.html', 'menu', '/menu.html')) === '/menu.html', 'START: MAIN MENU: a start goes to the main menu');
ok((await at('/index.html', 'hangar', '/menu.html')) === '/menu.html', 'START: an old stored HANGAR goes to the main menu (HANGAR split, 7 Dec)');
ok((await at('/index.html', 'menu', '/index.html', false)) === '/index.html', 'START, first in a session: the splash first, no redirect before its ENTER');
ok((await page.evaluate(async () => { localStorage.removeItem('soma-start'); return (await import('./start.js')).startChoice(); })) === 'menu',
  'START by default: the MAIN MENU (ISS-160, 7 Dec; start.js with nothing chosen)');
ok((await at('/index.html', 'worlds')) === '/index.html', 'START: THE WORLDS: index.html stays');
ok((await at('/index.html', 'vessel', '/ship.html')) === '/ship.html', 'START: THE VESSEL: a fresh start goes to the ship');
ok((await at('/index.html#level=stellar', 'vessel')) === '/index.html', 'an address opens where it says, whatever the start');
ok((await at('/index.html?start=worlds', 'vessel')) === '/index.html', '?start=worlds (the ship\'s way back) never bounces');
ok((await at('/index.html?start=vessel', '', '/ship.html')) === '/ship.html', '?start=vessel asks for the ship');
ok((await at('/index.html', 'changing', '/changing.html')) === '/changing.html', 'START: THE CHANGING ROOM: a fresh start goes to the changing room');
await page.goto(`${base}/ship.html`);
await page.waitForSelector('#sh-back', { timeout: 30000 });
await Promise.all([page.waitForURL(/index\.html/, { timeout: 30000 }).catch(() => {}), page.click('#sh-back')]);
ok(/index\.html(\?start=worlds|#)/.test(page.url()), `the ship's way back opens the machine where it was, never its start (${page.url().split('/').pop().slice(0, 40)})`);

await browser.close();
await server.close();
console.log(failed ? `ship check: ${failed} FAILED` : 'ship check: PASS');
process.exit(failed ? 1 : 0);
