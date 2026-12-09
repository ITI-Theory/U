// thought-check.mjs: A THOUGHT AS A PATH (ISS-162), in a real browser. The chain between two concepts (anymap.json's
// OpenCyc kind-of paths) and its stress at the end, along the way, or both (P25's action); in the EFB, + THOUGHT as a
// waypoint, folded as one line and unfolded on a tap; THE ROUTE MAP (the profile as a chart: the thought an airway, the
// nav log, PRINT); and the cockpit flying it in place, link by link, then taking it off the plan. Screenshots to
// bld/thought/. Usage: npm run check:thought. Exit 1 on any failure or page error.
import { mkdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';
import { chainBetween, linkStress, action, thoughtStep } from '../thought-paths.js';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/thought');
await mkdir(out, { recursive: true });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

// THE CHAIN AND ITS STRESS, without a browser
const { paths } = JSON.parse(await readFile(path.join(appDir, 'public/model/anymap.json'), 'utf8'));
const names = Object.keys(paths);
const chain = chainBetween(paths, 'LimbicSystem', 'FourthVentricle');
ok(chain?.map(c => c.concept).join(' ') === 'LimbicSystem SolidTangibleThing VentricleOfBrain FourthVentricle'
  && chain.map(c => c.rel).join('|') === '|is a kind of|has the kind|has the kind', 'a chain: up to the shared kind, down to p, each link typed');
ok(names.every(a => names.every(b => chainBetween(paths, a, b))), `every two of the ${names.length} concepts joined by a chain`);
const [e, a, b] = ['end', 'along', 'both'].map(w => linkStress(3, w, 0.8));
ok(e.join() === '0,0,0.8' && a.join() === '0.8,0.8,0.8' && b.join() === '0.4,0.4,0.8' && action(a) > action(b) && action(b) > action(e),
  'the stress: at the end (Phi), along the way (the integral of L), both; S ordered');

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1400, height: 900 } });
const errors = [];
page.on('pageerror', err => errors.push(String(err)));
try {
  // THE EFB: + THOUGHT, folded and unfolded
  await page.goto(`${base}/efb.html`);
  await page.waitForFunction(() => window.efb?.concepts > 0, null, { timeout: 60000 });
  await page.evaluate(() => { localStorage.setItem('soma-route', JSON.stringify([{ view: 'level=whole-brain-cemi', from: 'check' }])); window.efb.app = 'plan'; });
  await page.selectOption('[data-pick="ta"]', 'LimbicSystem');
  await page.selectOption('[data-pick="tp"]', 'FourthVentricle');
  await page.selectOption('[data-pick="tw"]', 'both');
  await page.fill('[data-pick="tx"]', '0.8');
  await page.click('[data-do="thought"]');
  const r = await page.evaluate(() => window.efb.route);
  ok(r.length === 2 && r[1].thought?.chain.length === 4 && r[1].thought.where === 'both' && r[1].view === 'thought=LimbicSystem~FourthVentricle',
    `+ THOUGHT: a waypoint, the chain a to p (${r[1]?.label})`);
  ok(await page.evaluate(() => document.querySelectorAll('.tag.thought').length === 1 && document.querySelectorAll('tr.sub').length === 0), 'in the plan: one line, folded');
  await page.click('.fold[data-fold="1"]');
  ok(await page.evaluate(() => document.querySelectorAll('tr.sub').length === 4 && document.querySelectorAll('tr.sub .stress').length === 3), 'tapped: unfolded, its 4 concepts and 3 links by their stress');
  await page.screenshot({ path: path.join(out, 'plan.png') });
  // THE ROUTE MAP
  await page.evaluate(() => { window.efb.app = 'map'; });
  const m = await page.evaluate(() => ({ airway: document.querySelectorAll('svg g[data-fold]').length, links: document.querySelectorAll('svg g[data-fold] line').length,
    log: [...document.querySelectorAll('table.navlog tbody tr')].map(tr => tr.children[1].textContent), print: Boolean(document.querySelector('[data-do="print"]')) }));
  ok(m.airway === 1 && m.links >= 4 && m.log.join() === 'ZOOM,THOUGHT' && m.print, `the route map: the thought an airway (${m.links} strokes, the end bar), the nav log ${m.log.join(', ')}, PRINT`);
  await page.screenshot({ path: path.join(out, 'map.png') });
  await page.emulateMedia({ media: 'print' });
  ok(await page.evaluate(() => getComputedStyle(document.querySelector('.efb__side')).display === 'none'), 'printed: the chart and the nav log only');
  await page.screenshot({ path: path.join(out, 'map-print.png') });
  await page.emulateMedia({ media: 'screen' });
  // CHARTS (ISS-158): the library at a floor, from the model
  await page.evaluate(() => { window.efb.app = 'charts'; });
  await page.selectOption('[data-pick="cf"]', 'whole-brain-cemi');
  const ch = await page.evaluate(() => ({ floor: window.efb.chartFloor, h: document.querySelector('.efb__main h3')?.textContent,
    eq: document.querySelector('table.chart code')?.textContent, claims: document.querySelectorAll('table.chart')[1]?.querySelectorAll('tbody tr').length,
    papers: [...document.querySelectorAll('table.chart')[2]?.querySelectorAll('tbody tr td:first-child') ?? []].map(td => td.textContent) }));
  ok(ch.floor === 'whole-brain-cemi' && ch.h?.startsWith('WHOLE BRAIN') && ch.eq?.includes('CEMI') && ch.claims === 3 && ch.papers.join() === 'P5,P13',
    `CHARTS: the brain's chart (${ch.claims} claims beside the Atlas, papers ${ch.papers.join(', ')})`);
  await page.screenshot({ path: path.join(out, 'charts.png') });
  // THE PILOT BOOK: a kept flight, and the knobs' RECORD seconds inside it
  await page.evaluate(() => {
    const t0 = Date.now() - 120000;
    localStorage.setItem('soma-pilot-book', JSON.stringify([{ id: t0, legs: [{ from: 'human-vertebrate', to: 'whole-brain-cemi', at: t0 + 5000 },
      { from: 'whole-brain-cemi', to: 'cellular-synaptic', at: t0 + 20000 }], route: ['level=whole-brain-cemi', 'level=cellular-synaptic'] }]));
    localStorage.setItem('soma-knobs-record', JSON.stringify({ on: false, started: t0, samples: Array.from({ length: 30 }, (_, t) => ({ t, held: [], values: {} })) }));
    window.efb.app = 'book';
  });
  const bk = await page.evaluate(() => [...document.querySelectorAll('table.book tbody tr:first-child td')].map(td => td.textContent.trim()));
  ok(bk[2] === '2' && bk[3].includes('→') && bk[5] === '2' && bk[6] === '30 s', `PILOT BOOK: the flight, its ${bk[2]} legs (${bk[3]}), its route, RECORD ${bk[6]}`);
  await page.screenshot({ path: path.join(out, 'pilot-book.png') });
  await page.evaluate(() => { localStorage.removeItem('soma-pilot-book'); localStorage.removeItem('soma-knobs-record'); });
  // CHECKLISTS: a tour, ticked as flown (a cockpit's state on the channel) and by hand; LOAD AS ROUTE
  await page.evaluate(() => { window.efb.app = 'checks'; });
  await page.selectOption('[data-pick="ct"]', 'blue-rubber-ball');
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'state', floor: 'quantum-foam', world: null,
    flown: [{ from: 'quantum-foam', to: 'atomic', at: Date.now() }] }));
  await page.waitForTimeout(300);
  await page.check('[data-tick="4"]');
  const cl = await page.evaluate(() => ({ head: document.querySelector('.efb__main h1 small')?.textContent,
    flown: document.querySelectorAll('table.checklist input:disabled:checked').length, done: document.querySelectorAll('table.checklist tr.is-done').length }));
  await page.click('[data-do="tourroute"]');
  const rt = await page.evaluate(() => window.efb.route);
  ok(cl.flown === 2 && cl.done === 3 && cl.head?.includes('3 OF 5') && rt.length === 5 && rt.every(s => s.from === 'blue-rubber-ball'),
    `CHECKLISTS: ${cl.head}: ${cl.flown} ticked as flown, one by hand; LOAD AS ROUTE, ${rt.length} waypoints`);
  await page.screenshot({ path: path.join(out, 'checklists.png') });
  await page.evaluate(() => localStorage.removeItem('soma-checklist'));
  // + DATE (ISS-158): a date waypoint in the plan
  await page.evaluate(() => { localStorage.setItem('soma-route', '[]'); window.efb.app = 'plan'; });
  await page.selectOption('[data-pick="era"]', 'planck-epoch');
  await page.click('[data-do="date"]');
  const dr = await page.evaluate(() => ({ route: window.efb.route, tag: document.querySelectorAll('.tag.date').length }));
  ok(dr.route.length === 1 && dr.route[0].view === 'era=planck-epoch' && dr.tag === 1, `+ DATE: a waypoint, ${dr.route[0]?.view}, tagged DATE`);
  // + WORM (ISS-158): a wormhole as a waypoint, its document kept with it
  await page.click('[data-do="worm"]');
  const wr = await page.evaluate(() => ({ step: window.efb.route[1], tag: document.querySelectorAll('.tag.worm').length, n: document.querySelectorAll('[data-pick="worm"] option').length }));
  ok(wr.step?.worm?.document && wr.step.view === `level=${wr.step.worm.to}` && wr.tag === 1 && wr.n > 10,
    `+ WORM: ${wr.n} wormholes offered; a waypoint ${wr.step?.label} (${wr.step?.worm?.document} l.${wr.step?.worm?.line}), tagged WORM`);
  // THE LEG's audio (ISS-164): REDUNDANT and hidden (9 Dec, the author: the wrong structure); the case kept off
  if (false) {
  await page.evaluate(() => { window.efb.app = 'plan'; });
  await page.locator('[data-do="default"]').click();
  await page.waitForTimeout(400);
  const snd = await page.evaluate(() => [...document.querySelectorAll('.tag.sound')].map(s => [s.dataset.leg, s.textContent]));
  ok(snd.length === 8 && snd[0][0] === 'CW-WEB>CF-VOI' && snd.every(s => s[1].includes('NO DIRECTION')),
    `THE LEG: the Grand Tour's ${snd.length} legs each show their audio (${snd[0]?.join(' ')})`);
  await page.screenshot({ path: path.join(out, 'plan-audio.png') });
  }
  // THE COCKPIT flies it in place, link by link, then takes it off the plan
  await page.evaluate(step => localStorage.setItem('soma-route', JSON.stringify([step])), thoughtStep(chain, 'end', 0.9, 'check'));
  await page.goto(`${base}/ship.html?view=cockpit&level=whole-brain-cemi&tourspeed=8`);
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 120000 });
  await page.evaluate(() => new BroadcastChannel('soma-cockpit').postMessage({ type: 'run', cmd: 'start' }));
  await page.waitForFunction(() => window.ship.cockpit.cockpit3d.tour?.phase === 'thought', null, { timeout: 90000 });
  const fl = await page.evaluate(() => ({ text: document.querySelector('.cp3-thought')?.textContent ?? '', level: window.ship.cockpit.level }));
  ok(/THOUGHT/.test(fl.text) && /fourth ventricle/.test(fl.text) && fl.level === 'whole-brain-cemi', `the cockpit: the thought flown in place (${fl.text.slice(0, 70)})`);
  await page.screenshot({ path: path.join(out, 'cockpit.png') });
  await page.waitForFunction(() => JSON.parse(localStorage.getItem('soma-route') || '[]').length === 0, null, { timeout: 60000 });
  ok(await page.evaluate(() => window.ship.cockpit.cockpit3d.tour.log.includes('thought') && document.querySelector('.cp3-thought').hidden), 'flown: the waypoint off the plan, the glass clear');
  ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''}`);
} catch (err) {
  ok(false, `the check ran to the end (${err.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `thought check: ${failed} FAILED` : 'thought check: PASS');
process.exit(failed ? 1 : 0);
