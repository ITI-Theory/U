// settings-check.mjs: the settings that carry the philosophy ideas and the field equation's readings
// (ISS-127, ISS-142), each choice set through its select and seen: its hash (the screen reference) and what it
// does on the screen. READING: which curves the gravity question draws. DREAM: the veil, the lens, the room, WAKE.
// SCREENS: the two-screen panel. Usage: node scripts/settings-check.mjs [--idle] (with --idle, waits out DRIFT).
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1600, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push((e.stack ?? String(e)).split('\n').slice(0, 3).join(' <- ')));
await page.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

// BOOK's parser in the browser is the twin of scripts/impulse.py: the same chapters read the same way
{
  const { parseBook } = await import('../book.js');
  const { readFileSync } = await import('node:fs');
  const py = JSON.parse(readFileSync(new URL('../public/model/impulse.json', import.meta.url), 'utf8'));
  const md = readFileSync(new URL('../../../../../books/T-Theory/philosophy/book-philosophy.md', import.meta.url), 'utf8');
  const js = parseBook(md).filter(c => /^(4|19)\. /.test(c.title));
  const pyN = py.chapters.map(c => c.paragraphs.length).join(), jsN = js.map(c => c.paragraphs.length).join();
  const same = js.length === 2 && js.every((c, k) => c.paragraphs.every((p, j) => Math.abs(p.strength - py.chapters[k].paragraphs[j]?.strength) <= 0.011 /* Python rounds half to even */
    && p.labels.join() === py.chapters[k].paragraphs[j]?.labels.join()));
  ok(pyN === jsN && same, `BOOK: parseBook reads chapters 4 and 19 as impulse.py does (${jsN} paragraphs; labels and strengths equal)`);
}
// the settings panel is closed: set a select as the page would
const choose = (id, value) => page.evaluate(([id, value]) => {
  const s = document.querySelector(id); s.value = value; s.dispatchEvent(new Event('change'));
}, [id, value]);
const hashHas = key => page.evaluate(k => new URLSearchParams(location.hash.slice(1)).get(k), key);

await page.goto(`${base}/index.html#q=gravity-time-bending`);
await page.waitForTimeout(9000);

// READING
const drawn = () => page.evaluate(() => document.querySelector('.gravity-question-green')?.dataset.reading);
ok(await drawn() === 'by-regime' && await hashHas('reading') === null, 'READING: by regime by default (the decision of 9 Dec), not in the hash');
for (const r of ['screened', 'oscillating', 'by-level', 'undecided', 'by-regime']) {
  await choose('#reading-mode', r);
  await page.waitForTimeout(300);
  ok(await drawn() === r && await hashHas('reading') === (r === 'by-regime' ? null : r), `READING ${r}: drawn, hash ${await hashHas('reading')}`);
}
// BY LEVEL is the level's own form (TTLib/Chapters/Reading.lean): the gravity question's halo obeys Poisson (k = 0), so
// neither sign is drawn, only Newton and GR
await choose('#reading-mode', 'by-level');
await page.waitForTimeout(300);
ok(await page.evaluate(() => document.querySelector('.gravity-question-green')?.dataset.curves) === '', 'READING by-level: the halo is massless (Poisson): no sign drawn, Newton exact');
await choose('#reading-mode', 'by-regime');
await page.waitForTimeout(300);

// DREAM
const dream = () => page.evaluate(() => ({
  dreaming: document.body.classList.contains('is-dreaming'),
  lens: !document.querySelector('.dream-lens').hidden,
  lensText: document.querySelector('.dream-lens p').textContent,
  room: !document.querySelector('.dream-room').hidden,
}));
ok(Object.values(await dream()).filter(v => v === true).length === 0, 'DREAM: awake by default');
await choose('#dream-mode', 'state');
await page.waitForTimeout(300);
ok((await dream()).dreaming && await hashHas('dream') === 'state', 'DREAM state: the machine dreams; hash dream=state');
await choose('#dream-mode', 'lens');
await page.waitForTimeout(300);
let d = await dream();
ok(!d.dreaming && d.lens && /dreamt: .*porous/.test(d.lensText), `DREAM lens: "${d.lensText.slice(0, 70)}..."`);
await choose('#dream-mode', 'place');
await page.waitForTimeout(1500);
d = await dream();
const lit = await page.evaluate(() => {
  const c = document.querySelector('.dream-room canvas');
  const px = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
  let s = 0; for (let i = 0; i < px.length; i += 4) s += px[i] + px[i + 1] + px[i + 2];
  return s / (px.length / 4) / 3;
});
const words = await page.locator('.dream-room__words span').count();
ok(d.room && lit > 30, `DREAM place: the room open, drawn (mean ${lit.toFixed(0)} of 255), ${words} words rising`);
if (process.env.DREAM_SHOT) await page.screenshot({ path: process.env.DREAM_SHOT });
await page.keyboard.press('Escape');
await page.waitForTimeout(400);
d = await dream();
ok(!d.room && await page.inputValue('#dream-mode') === 'off' && await hashHas('dream') === null, 'DREAM: Esc wakes (the room shut, the setting AWAKE, the hash cleared)');
await page.goto(`${base}/index.html#dream=lens`);
await page.waitForTimeout(7000);
ok((await dream()).lens, 'DREAM: the screen reference #dream=lens opens the lens');
await choose('#dream-mode', 'idle');
await page.waitForTimeout(300);
ok(!(await dream()).dreaming, 'DREAM drift: awake while in use');
if (process.argv.includes('--idle')) {
  await page.waitForTimeout(47000);
  ok((await dream()).dreaming, 'DREAM drift: dreaming after 45 s alone');
  await page.mouse.move(300, 300);
  await page.waitForTimeout(200);
  ok(!(await dream()).dreaming, 'DREAM drift: a touch wakes it');
}
await choose('#dream-mode', 'off');

// SCREENS
await choose('#screens-mode', 'two');
await page.waitForTimeout(300);
ok(await page.locator('.two-screens').isVisible() && await hashHas('screens') === 'two', 'SCREENS two: the panel, hash screens=two');
await choose('#screens-mode', 'one');

// USF MODEL: the catalogue as a ladder with a branch (P11's repair) beside the paper's order
await page.evaluate(() => { location.hash = 'model=universal-20-branch&level=compact-object'; });
await page.waitForTimeout(1500);
const branch = await page.evaluate(() => ({ sel: document.querySelector('#implementation').value, scale: document.querySelector('.scale-readout, #scale-readout')?.textContent ?? document.body.innerText.match(/13b \/ [^\n]+/)?.[0] ?? '' }));
ok(branch.sel === 'universal-20-branch' && /13b/.test(branch.scale), `USF MODEL universal-20-branch: compact objects a branch beside Stellar (${branch.scale.trim().slice(0, 40)})`);
await page.evaluate(() => { location.hash = 'model=universal-21&level=compact-object'; });
await page.waitForTimeout(1500);
const orig = await page.evaluate(() => document.querySelector('.scale-readout, #scale-readout')?.textContent ?? document.body.innerText.match(/14 \/ [^\n]+/)?.[0] ?? '');
ok(/14/.test(orig), `USF MODEL universal-21: the paper's order, compact objects at 14 (${orig.trim().slice(0, 40)})`);

// HALL
await page.goto(`${base}/index.html`);
await page.waitForTimeout(7000);
await choose('#hall-mode', 'map');
await page.waitForTimeout(800);
const mapInfo = () => page.evaluate(() => ({
  shown: !document.querySelector('.hall-map').hidden,
  doors: document.querySelectorAll('.hall-map li[data-id]').length,
  lit: document.querySelectorAll('.hall-map li[data-id].is-kernel-verified').length,
  mine: document.querySelectorAll('.hall-map__mine li').length,
  room: !document.querySelector('.hall-room').hidden,
}));
let h = await mapInfo();
ok(h.shown && !h.room && h.doors >= 18 && h.lit >= 5 && await hashHas('thinkers') === 'map', `HALL map: ${h.doors} doors, ${h.lit} lit; hash thinkers=map`);
await page.click('.hall-map li[data-id="spinoza"] .hall-map__star');
await page.fill('.hall-map__add input[name="name"]', 'Field realism');
await page.fill('.hall-map__add input[name="claim"]', 'the field is real at every scale');
await page.click('.hall-map__add button');
h = await mapInfo();
const stored = await page.evaluate(() => JSON.parse(localStorage.getItem('usm-philosophies')));
ok(h.mine === 2 && stored.stars.includes('spinoza') && stored.own[0]?.name === 'Field realism', 'HALL: your philosophies: Spinoza starred, one of your own, kept');
const layerRows = await page.evaluate(() => [...document.querySelectorAll('.hall-map__layers li[data-claim]')].map(li => li.querySelector('strong').textContent + ' ' + li.querySelector('em').textContent));
ok(layerRows.length >= 5 && layerRows.some(r => /past-in-the-room PROVED/.test(r)) && layerRows.some(r => /bilateral-recall NOT YET READ/.test(r)),
  `HALL: a guest's layer listed, read only (${layerRows.length} claims)`);
await choose('#hall-mode', 'lens');
await page.waitForTimeout(600);
const lensText = await page.evaluate(() => { const l = document.querySelector('.hall-lens'); return l && !l.hidden ? l.textContent : ''; });
ok(/THROUGH YOUR PHILOSOPHIES/.test(lensText) && /One state, two descriptions/.test(lensText) && /Field realism/.test(lensText) && await hashHas('thinkers') === 'lens',
  'HALL lens: the level through your philosophies (Spinoza starred, one of your own); hash thinkers=lens');
await choose('#hall-mode', 'map');
await choose('#hall-mode', 'hall');
await page.waitForTimeout(2500);
h = await mapInfo();
const door0 = await page.evaluate(() => document.querySelector('.hall-room').dataset.door);
await page.keyboard.press('ArrowUp'); await page.keyboard.press('ArrowUp');
await page.waitForTimeout(1200);
const door2 = await page.evaluate(() => [document.querySelector('.hall-room').dataset.door, document.querySelector('.hall-room__card h3').textContent]);
const hallLit = await page.evaluate(() => {
  const c = document.querySelector('.hall-room__canvas');
  const g = document.createElement('canvas'); g.width = 64; g.height = 36;
  const x = g.getContext('2d'); x.drawImage(c, 0, 0, 64, 36);
  const px = x.getImageData(0, 0, 64, 36).data; let s = 0;
  for (let i = 0; i < px.length; i += 4) s += px[i] + px[i + 1] + px[i + 2];
  return s / (px.length / 4) / 3;
});
if (process.env.HALL_SHOT) await page.screenshot({ path: process.env.HALL_SHOT });
ok(h.room && !h.shown && door0 === 'russell' && door2[0] === 'parmenides', `HALL 3D: the entrance at Russell, two doors on: ${door2[1]}`);
ok(hallLit > 3, `HALL 3D: drawn (mean ${hallLit.toFixed(1)} of 255)`);
await choose('#hall-mode', 'both');
await page.waitForTimeout(500);
h = await mapInfo();
ok(h.room && h.shown, 'HALL both: the hall and the map');
await page.keyboard.press('Escape');
await page.waitForTimeout(300);
h = await mapInfo();
ok(!h.room && !h.shown && await page.inputValue('#hall-mode') === 'off' && await hashHas('thinkers') === null, 'HALL: Esc leaves (closed, the hash cleared)');
await page.goto(`${base}/index.html#voyage=brain&hall=1&thinkers=map`);
await page.waitForTimeout(7000);
h = await mapInfo();
ok(h.shown && await hashHas('hall') === '1' && await hashHas('thinkers') === 'map', 'HALL beside the explorer\'s atrium: #hall=1 (the great hall) and #thinkers=map both kept');
await choose('#hall-mode', 'off');

// BOOK
await choose('#book-mode', 'side');
await page.waitForTimeout(1200);
const bookInfo = () => page.evaluate(() => {
  const p = document.querySelector('.book-panel');
  return { shown: !p.hidden, paras: Number(p.dataset.paragraphs ?? 0), impulses: Number(p.dataset.impulses ?? 0),
    current: Number(p.dataset.current ?? -1), followed: p.dataset.followed ?? '', mode: p.dataset.mode };
});
let b0 = await bookInfo();
ok(b0.shown && b0.paras >= 100 && await hashHas('book') === 'side', `BOOK side: the panel, ${b0.paras} paragraphs; hash book=side`);
for (let k = 1; k <= 20; k++) {
  await page.evaluate(k => { document.querySelector('.book-panel__text').scrollTop = k * 150; }, k);
  await page.waitForTimeout(120);
}
let b1 = await bookInfo();
ok(b1.impulses >= 5, `BOOK side: scrolling is time: ${b1.impulses} paragraphs crossed the line, each an impulse`);
await choose('#book-mode', 'cinema');
await page.waitForTimeout(800);
const c0 = (await bookInfo()).current;
await page.waitForTimeout(5200);
const c1 = await bookInfo();
ok(c1.mode === 'cinema' && c0 === b1.current + 1 && c1.impulses > b1.impulses, `BOOK cinema: it plays itself, from the paragraph read on (${b1.current} then ${c0})`);
await page.evaluate(() => { location.hash = 'level=society-city&book=follow'; });
await page.waitForTimeout(1500);
let f = await bookInfo();
const names = await page.evaluate(k => document.querySelector(`.book-panel__text p[data-k="${k}"]`)?.textContent ?? '', f.current);
ok(f.mode === 'follow' && f.followed === 'yes' && /societ|cit/i.test(names), `BOOK follow: at Society / City the paragraph naming it opens (${f.current})`);
await page.evaluate(() => { location.hash = 'level=quantum-foam&book=follow'; });
await page.waitForTimeout(1200);
f = await bookInfo();
ok(f.followed === 'none', 'BOOK follow: at Quantum Foam no paragraph names it, and it says so');
if (process.env.BOOK_SHOT) { await choose('#book-mode', 'side'); await page.waitForTimeout(600); await page.screenshot({ path: process.env.BOOK_SHOT }); }
await choose('#book-mode', 'off');
ok(!(await bookInfo()).shown && await hashHas('book') === null, 'BOOK: closed, the hash cleared');
// any book: the SOURCE picker reads the physics volume (the scribe's copy), remembered
await choose('#book-mode', 'side');
await page.evaluate(() => { const s = document.querySelector('.book-panel__source select'); s.value = [...s.options].find(o => /book-physics\.md$/.test(o.value)).value; s.dispatchEvent(new Event('change')); });
await page.waitForTimeout(1500);
const phys = await page.evaluate(() => ({ src: document.querySelector('.book-panel').dataset.source, n: Number(document.querySelector('.book-panel').dataset.paragraphs), kept: localStorage.getItem('usm-book-source') }));
ok(/book-physics\.md$/.test(phys.src) && phys.n > 50 && phys.kept === phys.src, `BOOK: SOURCE reads any book: the physics volume, ${phys.n} paragraphs, remembered`);
await page.evaluate(() => { const s = document.querySelector('.book-panel__source select'); s.value = 'impulse'; s.dispatchEvent(new Event('change')); });
await page.waitForTimeout(800);
await choose('#book-mode', 'off');

// SELF
await choose('#self-mode', 'nest');
// each level is a whole copy of the machine: in software rendering two of them can take more than 14 s to load
for (let k = 0; k < 60 && !page.frames().some(fr => /selffloor=2/.test(fr.url())); k++) await page.waitForTimeout(1000);
await page.waitForTimeout(4000);
const levels = await page.evaluate(() => document.querySelector('.self-model iframe')?.getAttribute('src') ?? '');
const f1 = page.frames().find(fr => /selffloor=1/.test(fr.url()));
const f2 = page.frames().find(fr => /selffloor=2/.test(fr.url()));
let empty = '';
for (let k = 0; f2 && k < 60 && !/never here/.test(empty); k++) {
  empty = await f2.evaluate(() => document.querySelector('.self-model__empty')?.textContent ?? '').catch(() => '');
  if (!/never here/.test(empty)) await page.waitForTimeout(1000);
}
ok(/selffloor=1/.test(levels) && await hashHas('self') === 'nest', 'SELF nest: level 1, a live copy of the machine; hash self=nest');
ok(Boolean(f1) && Boolean(f2), 'SELF: level 1 holds level 2 (maps nest)');
ok(/never here/.test(empty), 'SELF: the last level is empty and says why (no level holds the whole of itself)');
const others = await page.evaluate(() => ({ book: document.querySelector('.book-panel').hidden, hall: document.querySelector('.hall-map').hidden,
  sel: document.querySelector('#book-mode').value, hash: location.hash }));
ok(others.book && others.hall, `SELF leaves the other settings alone (book ${others.sel}; ${others.hash.slice(0, 90)})`);
if (process.env.SELF_SHOT) await page.screenshot({ path: process.env.SELF_SHOT });
await choose('#self-mode', 'off');
await page.waitForTimeout(300);
ok(await page.locator('.self-model iframe').count() === 0 && await hashHas('self') === null, 'SELF off: the copies gone, the hash cleared');

// CLOCK (ISS-127): the level's true period beside a tempo an eye can follow; faster levels beat faster
const clockAt = async hash => {
  await page.evaluate(h => { location.hash = h; }, hash);
  await page.waitForTimeout(1500);
  return page.evaluate(() => { const el = document.querySelector('.dual-clock'); return { hidden: el.hidden, seen: Number(el.dataset.seen), wave: el.dataset.waveform, text: el.textContent.replace(/\s+/g, ' ') }; });
};
const foamClock = await clockAt('level=quantum-foam&dim=4&clock=dual');
const starClock = await clockAt('level=stellar&dim=4&clock=dual');
ok(!starClock.hidden && /TRUE\s*10\^2 s/.test(starClock.text) && starClock.wave === 'sine', `CLOCK: the star's period and its waveform: ${starClock.text.slice(0, 90)}`);
ok(foamClock.seen < starClock.seen && foamClock.seen >= 0.4 && starClock.seen <= 4, `CLOCK: the foam beats faster than the star (${foamClock.seen} s, ${starClock.seen} s)`);
const offClock = await clockAt('level=stellar&dim=4&clock=off');
ok(offClock.hidden, 'CLOCK off: hidden');

// HUD BAR and APERTURE (ISS-127): the instruments in one line along the bottom; the aperture's look reaches the eye
await page.evaluate(() => { location.hash = 'level=stellar&dim=4&hud=bar&aperture=reticle'; });
await page.waitForFunction(() => { const el = document.querySelector('.eye-hud'); return el && /eye-hud--bar/.test(el.className) && el.getBoundingClientRect().height < 60 && document.querySelector('.eye-aperture')?.dataset.look === 'reticle'; }, null, { timeout: 20000 }).catch(() => {});   // not a fixed wait: slow frames
const bar = await page.evaluate(() => { const el = document.querySelector('.eye-hud'); const r = el.getBoundingClientRect();
  return { cls: el.className, x: r.x, w: r.width, bottom: innerHeight - r.bottom, h: r.height, text: el.textContent.replace(/\s+/g, ' '), look: document.querySelector('.eye-aperture').dataset.look }; });
if (process.env.BAR_SHOT) await page.screenshot({ path: process.env.BAR_SHOT });
ok(/eye-hud--bar/.test(bar.cls) && bar.x <= 1 && bar.w >= 1590 && bar.bottom <= 1 && bar.h < 60, `HUD BAR: along the bottom, one line (${Math.round(bar.w)}×${Math.round(bar.h)})`);
ok(/LEVEL/.test(bar.text) && /HDG/.test(bar.text), 'HUD BAR: the scale and the flight instruments together');
ok(/N\(σ\)\s*0\s*SCALAR · OSCILLATING/.test(bar.text), `HUD: the field's rank N(σ) beside ℓ, with its form (the stellar level: ${(bar.text.match(/N\(σ\)[^A-Z]*[A-Z]+ · [A-Z]+/) || ['none'])[0]})`);
ok(bar.look === 'reticle', `APERTURE: the reticle reaches the eye (${bar.look})`);
await page.evaluate(() => { location.hash = 'level=stellar&dim=4&hud=scale&aperture=round'; });
await page.waitForTimeout(800);

// NEXT DOOR (ISS-052): the elevator lists the other paths through this floor; a click steps across into one
await page.evaluate(() => { location.hash = 'level=human-vertebrate&dim=4'; });
await page.waitForFunction(() => [...document.querySelectorAll('.elevator__nextdoor [data-path]')].some(b => b.dataset.path === 'animal-to-flock'), null, { timeout: 30000 }).catch(() => {});
const doors = await page.evaluate(() => [...document.querySelectorAll('.elevator__nextdoor [data-path]')].map(b => b.dataset.path));
const route0 = await page.evaluate(() => document.querySelector('#route').value);
if (doors.length) await page.evaluate(id => document.querySelector(`.elevator__nextdoor [data-path="${id}"]`).click(), doors[0]);
await page.waitForTimeout(400);
const route1 = await page.evaluate(() => document.querySelector('#route').value);
ok(doors.length === 5 && doors.includes('dyadic-care') && !doors.includes('geological-to-stellar') && !doors.includes(route0) && route1 === doors[0], `NEXT DOOR at the person (on ${route0}): ${doors.join(', ')}; stepped across into ${route1}`);
await page.evaluate(id => { const s = document.querySelector('#route'); s.value = id; s.dispatchEvent(new Event('change')); location.hash = 'level=stellar&dim=4&hud=scale&aperture=round'; }, route0);
await page.waitForTimeout(800);

// DOCK ▸ RAIL and DRAWER ▸ ROUTE (ISS-127): the panels as buttons down the left edge, the path as a flight plan
await choose('#dock-mode', 'rail');
await choose('#drawer-mode', 'route');
await page.waitForTimeout(800);
const rail = await page.evaluate(() => {
  const dock = document.querySelector('.wm-dock'); const r = dock.getBoundingClientRect();
  const shown = [...dock.querySelectorAll('.wm-dock__button')].filter(b => !b.hidden);
  const lit = shown.filter(b => b.getAttribute('aria-pressed') === 'true');
  const lefts = [...document.querySelectorAll('.wm-panel')].filter(p => !p.hidden && !p.classList.contains('wm-minimized') && p.getClientRects().length)
    .map(p => p.getBoundingClientRect().left);
  return { rail: dock.classList.contains('wm-dock--rail'), x: r.x, w: r.width, h: r.height, shown: shown.length, lit: lit.length,
    first: lit[0]?.textContent, minLeft: Math.min(...lefts), hash: location.hash };
});
ok(rail.rail && rail.x <= 1 && rail.w <= 40 && rail.h > 300 && /dock=rail/.test(rail.hash), `DOCK RAIL: down the left edge (${Math.round(rail.w)}×${Math.round(rail.h)}), in the hash`);
ok(rail.shown >= 3 && rail.lit >= 3, `DOCK RAIL: every panel in use a button, the open ones lit (${rail.lit} of ${rail.shown})`);
ok(rail.minLeft >= 34, `DOCK RAIL: the panels kept clear of it (the leftmost at ${Math.round(rail.minLeft)} px)`);
const railToggle = await page.evaluate(async () => {
  const b = [...document.querySelectorAll('.wm-dock__button')].find(x => !x.hidden && x.getAttribute('aria-pressed') === 'true');
  const label = b.textContent; b.click(); await new Promise(r => setTimeout(r, 100));
  const closed = b.getAttribute('aria-pressed') === 'false' && !b.hidden; b.click(); await new Promise(r => setTimeout(r, 100));
  return { label, closed, reopened: b.getAttribute('aria-pressed') === 'true' };
});
ok(railToggle.closed && railToggle.reopened, `DOCK RAIL: a click minimises ${railToggle.label} and a second opens it, its button staying`);
const route = await page.evaluate(() => {
  const d = document.querySelector('.route-drawer'); const r = d.getBoundingClientRect();
  const items = [...d.querySelectorAll('li')];
  return { hidden: d.hidden, right: innerWidth - r.right, n: items.length, current: d.querySelector('.is-current .route-drawer__name')?.textContent,
    next: d.querySelector('.is-next .route-drawer__name')?.textContent, head: d.querySelector('.route-drawer__head').textContent };
});
ok(!route.hidden && route.right <= 1 && route.n >= 10 && route.current === 'Stellar' && /STEP \d+ OF \d+/.test(route.head),
  `DRAWER ROUTE: the path as waypoints on the right edge (${route.n}; at ${route.current}, next ${route.next}): ${route.head.slice(0, 60)}`);
const went = await page.evaluate(async () => {
  const li = document.querySelector('.route-drawer .is-next'); const name = li.querySelector('.route-drawer__name').textContent;
  li.click(); await new Promise(r => setTimeout(r, 400));
  return { name, now: document.querySelector('.route-drawer .is-current .route-drawer__name')?.textContent, hash: location.hash };
});
ok(went.now === went.name && !/level=stellar/.test(went.hash), `DRAWER ROUTE: a waypoint goes there (${went.name})`);
await page.evaluate(() => { document.querySelector('.route-drawer__tab').click(); });
const folded = await page.evaluate(() => document.querySelector('.route-drawer__body').getClientRects().length === 0);
ok(folded, 'DRAWER ROUTE: the tab folds it to a strip');
await choose('#dock-mode', 'bottom');
await choose('#drawer-mode', 'off');
await page.waitForTimeout(500);
const back = await page.evaluate(() => ({ rail: document.querySelector('.wm-dock').classList.contains('wm-dock--rail'),
  drawer: document.querySelector('.route-drawer').hidden, hash: location.hash }));
ok(!back.rail && back.drawer && !/dock=|drawer=/.test(back.hash), 'DOCK BOTTOM and DRAWER OFF: as before, out of the hash');

// HEART ▸ BEAT (ISS-127): a poke each heartbeat where a person is, none where none is
const pokesOver = async (hash, ms) => {
  await page.evaluate(h => { location.hash = h; }, hash);
  await page.waitForTimeout(600);
  const a = await page.evaluate(() => Number(document.body.dataset.pokes ?? 0));
  await page.waitForTimeout(ms);
  return (await page.evaluate(() => Number(document.body.dataset.pokes ?? 0))) - a;
};
const humanBeats = await pokesOver('level=human-vertebrate&dim=4&heart=beat', 3000);
const starBeats = await pokesOver('level=stellar&dim=4&heart=beat', 2000);
const offBeats = await pokesOver('level=human-vertebrate&dim=4&heart=off', 2000);
ok(humanBeats >= 2 && humanBeats <= 6, `HEART BEAT: the heart pokes the field at the human scale (${humanBeats} in 3 s)`);
ok(starBeats === 0 && offBeats === 0, `HEART BEAT: none at the star (${starBeats}), none when off (${offBeats})`);

// THE IDLE PAUSE (idle.js; ISS-160): SETTINGS › IDLE PAUSE, 15 minutes by default, kept; paused, the drawing stops
// (requestAnimationFrame held) under a veil; a key goes on; a tour playing is watched, not idle
{
  // frames drawn within ms, stopping at 3: a software renderer under load can take a second a frame
  const frames = (ms = 20000) => page.evaluate(ms => new Promise(r => { let n = 0, done = false; const end = () => { if (!done) { done = true; r(n); } }; (function f() { n++; if (n >= 3) end(); else if (!done) requestAnimationFrame(f); })(); setTimeout(end, ms); }), ms);
  const set = v => page.evaluate(x => { const s = document.getElementById('idle-minutes'); s.value = x; s.dispatchEvent(new Event('change')); }, v);
  const first = await page.evaluate(() => [document.getElementById('idle-minutes').value, window.somaIdle.minutes]);
  await set('60');
  const kept = await page.evaluate(() => [localStorage.getItem('soma-idle-minutes'), window.somaIdle.minutes]);
  await set('15');
  ok(first.join() === '15,15' && kept.join() === '60,60', `IDLE PAUSE: 15 minutes by default, a choice kept (${first} then ${kept})`);
  const before = await frames();
  await page.evaluate(() => window.somaIdle.pause());
  const during = await frames(3000);
  const veil = await page.evaluate(() => getComputedStyle(document.querySelector('.soma-idle-veil')).display);
  await page.keyboard.press('Shift');
  await page.waitForTimeout(300);
  const after = await frames();
  ok(before > 2 && during <= 1 && veil === 'flex' && after > 2, `IDLE PAUSE: the drawing stops under a veil, a key goes on (frames ${before}, ${during} paused, ${after})`);
}

// THE MODEL HERE, tested (ISS-176): at the landscape the trauma-well claim lists the books' registered tests, each with
// its verdict as Lean computes it (registry/model.yaml `tested`, resolved by generate.py from bld/usc/model.json)
await page.goto(`${base}/index.html#voyage=landscape`);
await page.waitForFunction(() => document.querySelector('.explorer__model ul')?.children.length > 0, null, { timeout: 30000 }).catch(() => {});
const tested = await page.evaluate(() => [...document.querySelectorAll('.explorer__model .explorer__tested li')]
  .map(li => [li.dataset.verdict, li.querySelector('small')?.textContent ?? '']));
ok(tested.some(([v, id]) => v === 'refuted' && id.includes('ComputerScience.q1-quantum-advantage'))
  && tested.some(([v, id]) => v === 'holds' && id.includes('ComputerScience.b4-no-tunnelling-thin')),
  `THE MODEL HERE: the landscape's claims show their tests and verdicts (${tested.length} tests)`);

// a hidden element is not drawn (a class's display once overrode `hidden`: the BOOK panel, the two screens' card and
// the phone's tabs showed with their settings off, and the audit read their INTERPRETIVE at 4D; ISS-127)
const drawnHidden = await page.evaluate(() => [...document.querySelectorAll('[hidden]')]
  .filter(el => el.getClientRects().length > 0).map(el => `${el.tagName.toLowerCase()}.${String(el.className).split(' ')[0]}`));
ok(drawnHidden.length === 0, `nothing hidden is drawn${drawnHidden.length ? ': ' + drawnHidden.join(', ') : ''}`);
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `settings check: ${failed} FAILED` : 'settings check: PASS');
process.exit(failed ? 1 : 0);
