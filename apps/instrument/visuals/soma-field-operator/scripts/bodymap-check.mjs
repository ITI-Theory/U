// bodymap-check.mjs: THE BODY MAP and the SOMABUOY (bodymap.html, voyage.html; ISS-146). The words and places (pure),
// then the loop in a browser: spots placed on the body, the looks, GO INSIDE to the voyage, the buoy launched where the
// feeling is, and back on the map as a contact. Screenshots to bld/bodymap/. Usage: npm run check:bodymap.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { mkdirSync } from 'node:fs';
import { SENSATIONS, REGIONS, EXAMPLE, regionAt, bedFor, pingHz, heatAt, voyageHref, brainHref } from '../bodymap-data.js';
import { PLACES, flightPlan } from '../voyage-body.js';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const out = fileURLToPath(new URL('../../../../../bld/bodymap/', import.meta.url));
mkdirSync(out, { recursive: true });

// ---- the words and the places
ok(SENSATIONS.length >= 10 && SENSATIONS.some(s => s.id === 'throbbing') && SENSATIONS.some(s => s.id === 'tingling'), `the words: ${SENSATIONS.length}, throbbing and pins and needles among them`);
ok(REGIONS.every(r => PLACES[r.to]), 'every region is a place the vessel flies to');
ok(regionAt(0.1, 0.1).id === 'ankle-l' && regionAt(0, 1.06).id === 'belly' && regionAt(-0.28, 0.82).id === 'hand-r', 'a point snaps to its region (the left ankle on the body\'s left)');
ok(bedFor({ x: 0.1, y: 0.1, sensation: 'aching' }) === 'tendon' && bedFor({ x: 0.1, y: 0.1, sensation: 'tingling' }) === 'nerve' && bedFor({ x: 0, y: 1.06, sensation: 'booming' }) === 'villi',
  'inside: an aching ankle a tendon, pins and needles a nerve, a rumbling belly the gut');
ok(pingHz('throbbing', 60) === 1 && pingHz('tingling') > 5 && pingHz('booming') < 0.1, 'a throb pings with the pulse, pins and needles fast, the gut slow');
ok(heatAt([{ x: 0, y: 1, intensity: 3 }], 0, 1) > heatAt([{ x: 0, y: 1, intensity: 3 }], 0, 1.1) && heatAt([{ x: 0, y: 1, intensity: 0 }], 0, 1) === 0, 'the heat falls off from a spot; intensity 0 is none');
ok(voyageHref(EXAMPLE[1]).includes('to=gut') && voyageHref(EXAMPLE[1]).includes('buoy=booming'), `GO INSIDE: ${voyageHref(EXAMPLE[1])}`);
{
  const ankle = { id: 'a', x: 0.1, y: 0.1, side: 'front', sensation: 'aching', intensity: 2 };
  const b = new URL(brainHref(ankle, 's1'), 'http://x/').searchParams, i = new URL(brainHref(ankle, 'insula'), 'http://x/').searchParams;
  ok(b.get('to') === 's1-r' && /top of the strip/.test(b.get('map')) && i.get('to') === 'insula-r', `the brain: a left ankle on the RIGHT somatosensory cortex (${b.get('map')}); felt in the right insula`);
  ok(flightPlan('heart', 's1-r').includes('mca-r') && flightPlan('heart', 'cerebellum').includes('basilar') && flightPlan('heart', 'tibia-l').includes('popliteal-l'), 'the brain\'s places by their arteries (the middle cerebral, the basilar); the shin by the tibial');
  ok(bedFor({ x: 0.09, y: 0.32, sensation: 'aching' }) === 'bone' && bedFor({ x: 0.09, y: 0.5, sensation: 'aching' }) === 'cartilage', 'an aching shin: bone; an aching knee: cartilage');
}

// ---- the loop in a browser
const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1280, height: 860 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
const bm = () => page.evaluate(() => window.bodymap.state);

await page.goto(`${base}/bodymap.html`);
await page.waitForFunction(() => window.bodymap, null, { timeout: 30000 });
ok((await bm()).spots.length === 0, 'opens empty (a new browser has no map)');
// click the left ankle: the canvas's own transform, from the voyage frame to the screen
const at = await page.evaluate(() => {
  const c = document.querySelector('#bm-view'), r = c.getBoundingClientRect();
  const S = Math.min(c.clientHeight / 1.95, c.clientWidth / 0.95), OX = c.clientWidth / 2, OY = c.clientHeight - 0.06 * S;
  return [[0.1, 0.12], [0.0, 1.06]].map(([x, y]) => [r.left + OX + x * S, r.top + OY - y * S]);
});
await page.selectOption('#bm-word', 'throbbing');
await page.mouse.click(at[0][0], at[0][1]);
await page.selectOption('#bm-word', 'booming');
await page.mouse.click(at[1][0], at[1][1]);
let s = await bm();
ok(s.spots.length === 2 && s.spots[0].region === 'ankle-l' && s.spots[1].region === 'belly', `two spots: ${s.spots.map(x => `${x.region} ${x.sensation}`).join(', ')}`);
ok(s.spots[0].bed === 'arterioles' && s.spots[1].bed === 'villi', `inside: a throb the vessels, the rumble the gut (${s.spots.map(x => x.bed).join(', ')})`);
ok(await page.evaluate(() => JSON.parse(localStorage.getItem('usm-bodymap-v1')).length) === 2, 'kept in this browser');
await page.selectOption('[data-spot] [data-k="sensation"]', 'aching');
ok((await bm()).spots[0].bed === 'tendon', 'the ankle\'s throb changed to an ache: inside, the tendon');
for (const look of ['thermal', 'night', 'sonar', 'plain']) {
  await page.click(`[data-look="${look}"]`);
  await page.waitForTimeout(500);
  await page.screenshot({ path: `${out}${look}.png` });
}
ok((await bm()).look === 'plain' && new URL(page.url()).searchParams.get('look') === 'plain', 'the four looks, the address keeps the look');
const href = await page.getAttribute('[data-spot] .bm-go', 'href');
ok(href.includes('to=foot-l') && href.includes('bed=tendon') && href.includes('buoy=aching'), `GO INSIDE the ankle: ${href}`);

// the voyage: fly in, arrive in the tendon, launch the buoy
await page.goto(`${base}/${href.replace('./', '')}`);
await page.waitForFunction(() => window.voyage, null, { timeout: 30000 });
ok(!(await page.isHidden('#vy-buoy')) && (await page.textContent('#vy-buoy-what')).includes('tendon'), `the voyage offers the buoy: ${await page.textContent('#vy-buoy-what')}`);
await page.uncheck('#vy-sound');
await page.evaluate(() => { window.voyage.speed = 2; });
await page.waitForFunction(() => window.voyage.state.sigma <= 7, null, { timeout: 30000 }).catch(() => {});
await page.evaluate(() => { window.voyage.sigma = 6; });
await page.waitForTimeout(800);
ok((await page.evaluate(() => window.voyage.state.bed)) === 'tendon', 'σ 6 at the ankle: inside the tendon');
await page.screenshot({ path: `${out}tendon.png` });
await page.click('#vy-launch');
await page.waitForTimeout(4000);
let v = await page.evaluate(() => window.voyage.state);
ok(v.buoys.length === 1 && v.buoys[0].bed === 'tendon' && v.buoys[0].pings >= 1, `the SOMABUOY on station: ${JSON.stringify(v.buoys)}`);
await page.screenshot({ path: `${out}buoy.png` });
ok(await page.evaluate(() => JSON.parse(localStorage.getItem('usm-somabuoys-v1')).length) === 1, 'the buoy kept in this browser');
await page.click('#vy-back');
await page.waitForFunction(() => window.bodymap, null, { timeout: 30000 });
ok((await page.textContent('#bm-spots')).includes('SOMABUOY ON STATION') && (await bm()).buoys.length === 1, 'back on the map: the ankle has its buoy');
await page.screenshot({ path: `${out}contact.png` });

// pins and needles: the nerve, its signal firing
await page.goto(`${base}/voyage.html?from=heart&to=hand-l&view=inside&bed=nerve&buoy=tingling&i=2&spot=x`);
await page.waitForFunction(() => window.voyage, null, { timeout: 30000 });
await page.evaluate(() => { window.voyage.sigma = 6; });
await page.waitForTimeout(1200);
ok((await page.evaluate(() => window.voyage.state.bed)) === 'nerve', 'pins and needles: inside a nerve');
await page.screenshot({ path: `${out}nerve.png` });
await page.goto(`${base}/voyage.html?from=heart&to=foot-r&view=inside&bed=muscle`);
await page.waitForFunction(() => window.voyage, null, { timeout: 30000 });
await page.evaluate(() => { window.voyage.sigma = 6; });
await page.waitForTimeout(1000);
ok((await page.evaluate(() => window.voyage.state.bed)) === 'muscle' && await page.isHidden('#vy-buoy'), 'a muscle, and no buoy offered without a feeling');
await page.screenshot({ path: `${out}muscle.png` });
// the new interiors: bone, cartilage, white matter; and the brain's map
for (const [to, bed] of [['tibia-l', 'bone'], ['knee-r', 'cartilage'], ['corpus-callosum', 'whitematter'], ['s1-r', 'neuron']]) {
  await page.goto(`${base}/voyage.html?from=heart&to=${to}&view=inside`);
  await page.waitForFunction(() => window.voyage, null, { timeout: 30000 });
  await page.evaluate(() => { window.voyage.sigma = 6; });
  await page.waitForTimeout(900);
  ok((await page.evaluate(() => window.voyage.state.bed)) === bed, `${to}: inside, ${bed}`);
  await page.screenshot({ path: `${out}${bed}-${to}.png` });
}

// the back: the Achilles, from behind (the body's left on the viewer's left)
await page.goto(`${base}/bodymap.html?side=back`);
await page.waitForFunction(() => window.bodymap, null, { timeout: 30000 });
const back = await page.evaluate(() => {
  const c = document.querySelector('#bm-view'), r = c.getBoundingClientRect();
  const S = Math.min(c.clientHeight / 1.95, c.clientWidth / 0.95), OX = c.clientWidth / 2, OY = c.clientHeight - 0.06 * S;
  return [r.left + OX - 0.1 * S, r.top + OY - 0.14 * S];
});
await page.selectOption('#bm-word', 'aching');
await page.mouse.click(back[0], back[1]);
s = await bm();
const ach = s.spots.at(-1);
ok(s.side === 'back' && ach.side === 'back' && ach.region === 'achilles-l' && ach.bed === 'tendon', `BACK: the left Achilles from behind (${ach.region}, ${ach.bed})`);
await page.screenshot({ path: `${out}back.png` });
// the 3D body: turn it, click it
await page.click('[data-side="3d"]');
await page.waitForFunction(() => window.bodymap.state.view3d, null, { timeout: 30000 });
await page.waitForTimeout(800);
const n3 = (await bm()).spots.length;
const box = await page.locator('#bm-3d').boundingBox();
await page.mouse.click(box.x + box.width / 2, box.y + box.height * 0.38);
await page.waitForTimeout(400);
s = await bm();
ok(s.spots.length === n3 + 1 && s.spots.at(-1).side === 'front' && typeof s.spots.at(-1).z === 'number', `3D: a click on the body places a spot (${s.spots.at(-1).region}, z ${s.spots.at(-1).z?.toFixed(2)})`);
ok((await page.textContent('#bm-credit')).includes('BodyParts3D'), 'the 3D body is the real skin, credited (BodyParts3D, CC BY 4.0)');
await page.screenshot({ path: `${out}3d.png` });

// the music and the ILS: a stand-in MIDI port; the approach's marker lamps; the buoy's notes on channel 3
const midi = await browser.newPage({ viewport: { width: 1280, height: 860 } });
midi.on('pageerror', e => errors.push(String(e)));
await midi.addInitScript(() => {
  window.__midi = [];
  localStorage.setItem('soma-midi-out', '');
  navigator.requestMIDIAccess = async () => ({ outputs: new Map([['p', { name: 'loopMIDI Port', send: m => window.__midi.push([...m]) }]]) });
});
await midi.goto(`${base}/voyage.html?from=heart&to=gut&view=inside&bed=villi&buoy=booming&i=3&spot=m`);
await midi.waitForFunction(() => window.voyage, null, { timeout: 30000 });
await midi.waitForFunction(() => document.querySelector('#vy-midi').textContent.includes('channel 3'), null, { timeout: 10000 }).catch(() => {});
ok((await midi.textContent('#vy-midi')).includes('channel 3 → loopMIDI Port'), `MIDI: ${await midi.textContent('#vy-midi')}`);
await midi.uncheck('#vy-sound');
await midi.evaluate(() => { window.voyage.speed = 0.6; });
await midi.waitForFunction(() => window.voyage.state.markers.length === 3, null, { timeout: 120000 }).catch(() => {});
ok((await midi.evaluate(() => window.voyage.state.markers)).join('') === 'OMI', `the approach: the outer, middle and inner markers passed (${(await midi.evaluate(() => window.voyage.state.markers)).join(' ')})`);
await midi.evaluate(() => { window.voyage.sigma = 6; });
await midi.waitForTimeout(600);
await midi.click('#vy-launch');
await midi.waitForTimeout(25000);
const notes = await midi.evaluate(() => window.__midi);
ok(notes.some(m => m[0] === 0x92 && m[1] === 31 && m[2] > 100), `the rumble's buoy plays into Live: channel 3, a sub note (${JSON.stringify(notes.slice(0, 2))})`);
await midi.close();

// the radar in the cockpit: the map's spots as contacts, a buoy bright; APPROACH flies there
await page.goto(`${base}/ship.html?view=cockpit&level=human-vertebrate`);
await page.waitForFunction(() => window.ship?.cockpit.level === 'human-vertebrate', null, { timeout: 30000 });
await page.waitForTimeout(800);
const contacts = await page.evaluate(() => window.ship.radar);
ok(contacts.length === (await page.evaluate(() => JSON.parse(localStorage.getItem('usm-bodymap-v1')).length)) && contacts.some(c => c.buoy), `the radar: ${contacts.length} contacts, the ankle's buoy among them`);
const withBuoy = contacts.find(c => c.buoy);
await page.mouse.click(withBuoy.x, withBuoy.y);
ok(!(await page.isDisabled('#sh-approach')) && (await page.textContent('#sh-contact')).includes('buoy on station'), `a contact picked: ${await page.textContent('#sh-contact')}`);
await page.screenshot({ path: `${out}radar.png` });
await page.click('#sh-approach');
await page.waitForFunction(() => location.pathname.endsWith('voyage.html'), null, { timeout: 15000 });
ok(page.url().includes('back=ship') && page.url().includes('to=foot-l'), `APPROACH: the voyage to it (${new URL(page.url()).search.slice(0, 70)})`);
// THE FIELD AROUND YOU (aura.html): the example's spots as a field of light round the real body
const au = await browser.newPage({ viewport: { width: 1200, height: 900 } });
au.on('pageerror', e => errors.push(String(e)));
await au.goto(`${base}/aura.html?example=1`);
await au.waitForFunction(() => window.aura?.ready, null, { timeout: 90000 }).catch(() => {});
const aura = await au.evaluate(() => ({ points: window.aura.points, spots: window.aura.spots, lit: window.aura.lit, error: window.aura.error }));
ok(!aura.error && aura.spots === EXAMPLE.length && aura.points > 10000 && aura.lit > 50, `the field around you: ${aura.points} points round the body, ${aura.lit} lit by the example's ${aura.spots} places${aura.error ? ' ' + aura.error : ''}`);
await au.evaluate(() => { window.aura.controls.autoRotate = false; });
await au.waitForTimeout(1200);
await au.screenshot({ path: fileURLToPath(new URL('../../../../../bld/aura.png', import.meta.url)) });
const calm = await browser.newPage({ viewport: { width: 900, height: 700 } });
await calm.goto(`${base}/aura.html`);
await calm.waitForFunction(() => window.aura?.ready, null, { timeout: 90000 }).catch(() => {});
ok((await calm.textContent('#au-from')).includes('Nothing marked'), 'with nothing marked: a calm field, and it says so');
await calm.click('#au-clean');
const hidden = await calm.evaluate(() => getComputedStyle(document.querySelector('.au-panel')).display === 'none');
const backShown = await calm.locator('#au-back').isVisible();
await calm.click('#au-back');
ok(hidden && backShown && await calm.locator('.au-panel').isVisible(), 'PROJECT hides the panel, and the corner button (or Esc) brings it back');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `bodymap check: ${failed} FAILED` : 'bodymap check: PASS');
process.exit(failed ? 1 : 0);
