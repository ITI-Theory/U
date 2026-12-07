// voyage-check.mjs: THE VOYAGE (voyage.html, ISS-127). First the data (voyage-body.js): the routes, the
// diameters, Murray's rule; then the page in a browser: the plan, the autopilot and the detour, the shrink
// into the beds, the HUD. Usage: node scripts/voyage-check.mjs.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { PLACES, VESSELS, flightPlan, legs, generations, murrayChild, treeTotals, TOTALS } from '../voyage-body.js';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

// ---- the data
ok(VESSELS.every(([a, b, d]) => PLACES[a] && PLACES[b] && d > 0), `every vessel joins two places and has a width (${VESSELS.length})`);
const organs = Object.keys(PLACES).filter(k => PLACES[k].kind === 'organ');
ok(organs.every(k => flightPlan('heart', k)), `every organ is reachable from the heart (${organs.length})`);
ok(organs.every(k => PLACES[k].bed), 'every organ names its capillary bed');
const brain = flightPlan('heart', 'brain');
ok(brain.join() === 'heart,aortic-root,aortic-arch,carotid-l,willis,brain', `heart to brain: ${brain.join(' > ')}`);
const via = flightPlan('heart', 'brain', 'lung-l');
ok(via[0] === 'heart' && via.includes('lung-l') && via.at(-1) === 'brain' && via.indexOf('lung-l') < via.indexOf('brain'), 'A -> C -> B passes C on the way');
const L = legs(flightPlan('heart', 'foot-l'));
ok(L.length > 1.2 && L.length < 2, `heart to the left toe: ${L.length.toFixed(2)} m of the named vessels`);
ok(L.legs.every((l, i, a) => i === 0 || l.d <= a[i - 1].d + 1e-9 || a[i - 1].from === 'heart'), 'down the leg the vessels narrow');
ok(Math.abs(murrayChild(1) ** 3 * 2 - 1) < 1e-12, "Murray's law: r³ = r₁³ + r₂³ for an equal split");
ok(generations(25) >= 30 && generations(25) <= 40, `aorta to capillary: ${generations(25)} halvings`);
const tt = treeTotals();
ok(tt.capillaries > 1e9 && tt.capillaries < 1e11, `the rule's capillaries: ${(tt.capillaries / 1e9).toFixed(0)} billion (counts say 10 to 40)`);
ok(TOTALS.quoted_km === 100000 && /order of magni/.test(TOTALS.note), 'the 100,000 km is labelled as the quoted figure');

// ---- the page
const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
page.on('console', m => { if (m.type() === 'error' && !m.text().startsWith('Failed to load resource')) errors.push(m.text()); });
page.on('response', r => { if (r.status() >= 400 && !r.url().endsWith('favicon.ico')) errors.push(`${r.status()} ${r.url()}`); });
const st = () => page.evaluate(() => window.voyage.state);
const text = id => page.textContent(`#${id}`);

await page.goto(`${base}/voyage.html?from=heart&to=kidney-l&via=lung-r`);
await page.waitForFunction(() => window.voyage, null, { timeout: 30000 });
await page.waitForFunction(() => window.voyage.state.anatomy, null, { timeout: 60000 }).catch(() => {});
ok(await page.evaluate(() => window.voyage.state.anatomy) && (await page.textContent('#vy-anatomy')).includes('BodyParts3D'), 'the real body round the tree (BodyParts3D, credited)');
await page.waitForFunction(() => Number(document.querySelector('#vy-glasses').dataset.count ?? 0) > 0, null, { timeout: 5000 }).catch(() => {});
const tags = await page.evaluate(() => Number(document.querySelector('#vy-glasses').dataset.count ?? 0));
ok(tags >= 12 && (await page.textContent('#vy-glasses')).includes('left lung'), `SHERLOCK'S GLASSES: ${tags} organs named where they are`);
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/voyage-glasses.png', import.meta.url)) });
let s = await st();
ok(s.plan[0] === 'heart' && s.plan.includes('lung-r') && s.plan.at(-1) === 'kidney-l' && s.view === 'outside', `the address sets the plan: ${s.plan.join(' > ')}`);
ok((await text('vy-plan')).includes('RIGHT LUNG') && (await text('vy-plan')).includes('[C]'), `the HUD's plan: ${await text('vy-plan')}`);
ok(/billion capillaries/.test(await text('vy-totals')), 'the totals are explained');
ok(await page.evaluate(() => document.querySelectorAll('#vy-tape line').length) >= 10, 'the heading tape');

// inside: the autopilot moves along the plan
await page.selectOption('#vy-from', 'heart');
await page.selectOption('#vy-via', '');
await page.selectOption('#vy-to', 'brain');
await page.click('#vy-fly');
await page.evaluate(() => { window.voyage.speed = 0.25; });
await page.waitForTimeout(1500);
s = await st();
ok(s.view === 'inside' && s.u > 0 && s.plan.at(-1) === 'brain', `FLY: inside, ${Math.round(s.u * 100)}% along`);
ok((await text('vy-mode')).startsWith('AUTOPILOT'), 'the autopilot flies');
ok(/Ø \d/.test(await text('vy-now')), `the vessel named with its width: ${await text('vy-now')}`);

// the detour and R (slowed for it: at 0.25 m/s the plan can end while D is held, and arriving hands back to the autopilot)
await page.evaluate(() => { window.voyage.speed = 0.02; });
await page.keyboard.down('d');
await page.waitForFunction(() => document.querySelector('#vy-mode')?.textContent.startsWith('MANUAL'), null, { timeout: 3000 }).catch(() => {});
await page.keyboard.up('d');
ok((await st()).manual && (await text('vy-mode')).startsWith('MANUAL'), 'WASD: manual, the HUD says R re-engages');
await page.keyboard.press('r');
await page.waitForTimeout(200);
ok(!(await st()).manual, 'R: back on the autopilot');
await page.evaluate(() => { window.voyage.speed = 0.25; });

// arriving shrinks the ship into the brain's capillaries, then into a cell
await page.waitForFunction(() => window.voyage.state.sigma < 8, null, { timeout: 120000 }).catch(() => {});   // the flight on SwiftShader is slow
s = await st();
ok(s.sigma === 7 && s.bed === 'arterioles', `at B: σ ${s.sigma}, ${s.bed}`);
await page.fill('#vy-sigma', '6');
await page.dispatchEvent('#vy-sigma', 'input');
await page.waitForTimeout(400);
s = await st();
ok(s.bed === 'neuron' && (await text('vy-now')).includes('NEURON'), `σ 6 at the brain: ${s.bed}`);
await page.fill('#vy-sigma', '5');
await page.dispatchEvent('#vy-sigma', 'input');
await page.waitForTimeout(400);
ok((await st()).bed === 'cell', 'σ 5: inside a cell');
for (const [to, bed] of [['lung-l', 'alveoli'], ['kidney-r', 'glomerulus'], ['gut', 'villi'], ['hand-r', 'skin']]) {
  await page.evaluate(t => { window.voyage.fly('heart', t); window.voyage.sigma = 6; }, to);
  await page.waitForTimeout(400);
  ok((await st()).bed === bed, `σ 6 at ${to}: ${bed}`);
}
await page.click('#vy-fluor');
await page.waitForTimeout(500);
const lit = await page.evaluate(() => { const c = document.querySelector('#vy-view'); return c.width > 0 && c.height > 0; });
ok(lit, 'fluorescence: the scene rebuilt');
// THROUGH THE WALL and TUNNEL (the author, 1 Dec: "stop the craft, and turn left through a blood vessel, and come out
// wherever ... stop, shrink, move, grow ... at a stretch, quantum tunnelling")
await page.evaluate(() => { window.voyage.fly('heart', 'brain'); window.voyage.speed = 0.05; });
await page.waitForTimeout(2500);
const thr = await page.evaluate(() => window.voyage.through('classical'));
const afterT = await st();
ok(thr?.to && afterT.plan[0] === thr.to && afterT.plan.at(-1) === 'brain' && afterT.view === 'inside' && await page.inputValue('#vy-from') === thr.to,
  `THROUGH THE WALL: stop, shrink, cross, out at ${thr?.to}, a new plan to B`);
const tun = await page.evaluate(() => window.voyage.through('quantum'));
ok(tun?.log10Ship < -1e10 && tun.electron > 1e-6 && tun.electron < 1e-3, `TUNNEL: the ship's odds 1 in 10^${(-tun?.log10Ship).toExponential(1)}, an electron's 1 in ${Math.round(1 / tun?.electron)}`);
// YOU (the author, 1 Dec: "if im in an artery, can i make the vessel and me smaller, that then makes the chamber huge")
// and the flow bubbles: shrunk to 2 µm in the aorta the red cells are real (7.5 µm, larger than you), the HUD says so
await page.evaluate(() => { window.voyage.fly('heart', 'brain'); window.voyage.speed = 0.05; window.voyage.you = 3; });
await page.waitForFunction(() => { const y = window.voyage.you; return y.bubbles === 600 && Math.abs(y.cellScale - 3.75e-6) < 3e-7; }, null, { timeout: 60000 }).catch(() => {});   // it eases, frame by frame
const you = await page.evaluate(() => ({ ...window.voyage.you, hud: document.querySelector('#vy-you-t')?.textContent ?? '' }));
ok(you.log === 3 && Math.abs(you.cellScale - 3.75e-6) < 3e-7 && you.bubbles === 600 && /YOU 2\.0 µm/.test(you.hud) && /A RED CELL 3\.8× YOU/.test(you.hud) && !/DRAWN/.test(you.hud),
  `YOU 2 µm: the red cells real, larger than you; 600 flow bubbles (${you.hud.slice(0, 90)})`);
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/voyage-you.png', import.meta.url)) });
await page.evaluate(() => { window.voyage.you = 1.5; });
await page.waitForFunction(() => /DRAWN ×\d+ TO BE SEEN/.test(document.querySelector('#vy-you-t')?.textContent ?? ''), null, { timeout: 20000 }).catch(() => {});   // it eases, frame by frame
ok(/DRAWN ×\d+ TO BE SEEN/.test(await page.textContent('#vy-you-t')), 'between, the HUD says the cells are drawn larger than they are');
await page.evaluate(() => { window.voyage.you = 0; });
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/voyage-check.png', import.meta.url)) }).catch(() => {});

// the homunculus: the body map's "the brain's map" at the strip shows Penfield's order, the part lit
const hom = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await hom.goto(`${base}/voyage.html?from=heart&to=s1-r&view=inside&bed=neuron&part=foot&map=left+ankle`);
await hom.waitForSelector('#vy-homunculus:not([hidden])', { timeout: 30000 }).catch(() => {});
const homText = await hom.textContent('#vy-homunculus').catch(() => '');
const homLit = await hom.textContent('#vy-homunculus li.is-here').catch(() => '');
ok(/PENFIELD/i.test(homText) && homLit === 'foot', `THE STRIP: Penfield's order, "${homLit}" lit`);
await hom.screenshot({ path: fileURLToPath(new URL('../../../../../bld/voyage-homunculus.png', import.meta.url)) }).catch(() => {});
await hom.close();

// the fat interior (the heel's pad): the body map's heel goes inside fat
const fat = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await fat.goto(`${base}/voyage.html?from=heart&to=foot-l&view=inside&bed=fat`);
await fat.waitForFunction(() => window.voyage?.state, null, { timeout: 30000 }).catch(() => {});
await fat.evaluate(() => { window.voyage.sigma = 6; });
await fat.waitForFunction(() => document.querySelector('#vy-now')?.textContent.includes('INSIDE THE FAT'), null, { timeout: 15000 }).catch(() => {});
ok((await fat.evaluate(() => window.voyage.state.bed)) === 'fat' && (await fat.textContent('#vy-now')).includes('INSIDE THE FAT'), 'σ 6 in the heel: inside the fat');
await fat.screenshot({ path: fileURLToPath(new URL('../../../../../bld/voyage-fat.png', import.meta.url)) }).catch(() => {});
await fat.close();

// the way in: the elevator's human level has the VOYAGE button
const app = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await app.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
await app.goto(`${base}/index.html#level=human-vertebrate`, { waitUntil: 'domcontentloaded', timeout: 120000 });
await app.waitForSelector('[data-voyage]', { state: 'attached', timeout: 60000 }).catch(() => {});
ok(await app.locator('[data-voyage]').count() === 1, `the elevator offers VOYAGE on the human floor (${await app.locator('.elevator [data-fly]').count()} levels)`);

await browser.close();
await server.close();
console.log(failed ? `voyage check: ${failed} FAILED` : 'voyage check: PASS');
process.exit(failed ? 1 : 0);
