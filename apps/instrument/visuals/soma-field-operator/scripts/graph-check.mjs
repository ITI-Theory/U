// graph-check.mjs: THE DEVELOPMENT GRAPH (graph.html, ISS-136) in a browser: every thread of
// public/model/development.json drawn, the filters and the search narrow it, a node says what it is, the Engine
// Room links it. Usage: npm run check:graph.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { readFileSync } from 'node:fs';

const root = fileURLToPath(new URL('..', import.meta.url));
const data = JSON.parse(readFileSync(new URL('../public/model/development.json', import.meta.url), 'utf8'));
const ideas = data.nodes.filter(n => n.kind === 'idea');
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1400, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

await page.goto(`${base}/graph.html`);
await page.waitForFunction(() => window.devgraph, null, { timeout: 30000 });
const shown = () => page.evaluate(() => window.devgraph.shown);
ok(await shown() === ideas.length, `every thread drawn: ${await shown()} of ${ideas.length}`);
ok(await page.evaluate(() => window.devgraph.cy.nodes('[kind = "claim"]').length) === data.nodes.filter(n => n.kind === 'claim').length, 'the refuted claims and their repairs drawn');
const months = new Set(ideas.map(n => n.month));
ok([...months].every(m => /^2026\d\d$/.test(m)), `the months are months: ${[...months].sort().join(' ')}`);

await page.selectOption('#dg-product', 'USM');
await page.waitForTimeout(300);
const usm = ideas.filter(n => n.product === 'USM').length;
ok(await shown() === usm, `USM only: ${await shown()} of ${usm}`);
await page.click('[data-fate="implemented"]');
await page.waitForTimeout(300);
ok(await shown() === ideas.filter(n => n.product === 'USM' && n.fate !== 'implemented').length, `BUILT off: ${await shown()} left (what USM has not built)`);
await page.selectOption('#dg-product', '');
await page.click('[data-fate="implemented"]');

await page.fill('#dg-find', 'voyage');
await page.waitForTimeout(800);
const hits = await page.evaluate(() => window.devgraph.hits);
ok(hits.some(h => h.includes('body-voyage')), `find "voyage": ${hits.length} (${hits.slice(0, 3).join(', ')})`);
ok(new URL(page.url()).searchParams.get('find') === 'voyage', 'the address holds the search');

await page.evaluate(() => { const n = window.devgraph.cy.$('[id *= "body-voyage"]'); n.emit('tap'); });
// the thread's issue: ISS-127 until 6 Dec, when it was folded into ISS-160 (the USM's architecture)
ok((await page.textContent('#dg-node')).includes('body-voyage') && (await page.textContent('#dg-node')).includes('ISS-160'), `a node says what it is: ${(await page.textContent('#dg-node')).slice(0, 90)}`);
await page.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-check.png', import.meta.url)) });
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

// the network (30 Nov, the author's UAT): every public thread round its chat and its topics
const net = await browser.newPage({ viewport: { width: 1400, height: 1000 } });
net.on('pageerror', e => errors.push(String(e)));
await net.goto(`${base}/graph.html?view=network`);
await net.waitForFunction(() => window.devgraph?.view === 'network', null, { timeout: 60000 });
let c = await net.evaluate(() => window.devgraph.counts);
const chats = new Set(ideas.map(n => n.chat));
ok(c.threads === ideas.length && c.chats === chats.size && c.topics > 10, `the network: ${c.threads} threads, ${c.chats} chats, ${c.topics} topics`);
await net.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-network.png', import.meta.url)) });
// one chat: the neovim-rice chat, the first imported one at a time; its Cockpit line reaches the vessel's thread
await net.goto(`${base}/graph.html?chat=20261130_182800`);
await net.waitForFunction(() => window.devgraph?.view === 'chat', null, { timeout: 60000 });
c = await net.evaluate(() => window.devgraph.counts);
const mine = ideas.filter(n => n.chat === '20261130_182800').length;
const vessel = await net.evaluate(() => window.devgraph.cy.$('[id = "t:20261127_033130:soma-vessel"]').connectedEdges().connectedNodes('[id = "topic:Cockpit"]').length);
ok(c.threads - c.near === mine && c.near > 0 && vessel === 1, `one chat: its ${mine} threads, ${c.near} near it, the Cockpit line to the vessel`);
await net.evaluate(() => window.devgraph.cy.$('[id = "chat:20261130_182800"]').emit('tap'));
ok((await net.textContent('#dg-node')).includes('stream-deck-cockpit'), 'the chat says its threads');
await net.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-chat.png', import.meta.url)) });
// the brain (30 Nov): a ball per region, every thread in one, none unplaced while the table covers every topic
await net.goto(`${base}/graph.html?view=brain`);
await net.waitForFunction(() => window.devgraph?.view === 'brain', null, { timeout: 60000 });
const regions = await net.evaluate(() => window.devgraph.regions);
const inBalls = Object.values(regions).reduce((a, b) => a + b, 0);
ok(Object.keys(regions).length >= 9 && inBalls === ideas.length && !regions.unplaced, `the brain: ${inBalls} threads in ${Object.keys(regions).length} regions (${Object.entries(regions).map(([k, n]) => `${k} ${n}`).join(', ')})`);
ok((await net.textContent('#dg-about')).includes('INTERPRETIVE'), 'the brain is labelled interpretive');
await net.evaluate(() => window.devgraph.cy.$('[id = "region:hippocampus"]').emit('tap'));
ok((await net.innerHTML('#dg-node')).includes('to=hippocampus-l'), 'a region flies to its place in the voyage');
// step 3: the parts; every topic in one, a part with a place flies there
const parts = await net.evaluate(() => ({ parts: window.devgraph.cy.nodes('[kind = "part"]').length, loose: window.devgraph.cy.nodes('[kind = "topic"]').filter(c => !c.data('part')).length }));
ok(parts.parts >= 12 && parts.loose === 0, `the parts: ${parts.parts}, every topic in one`);
await net.evaluate(() => window.devgraph.cy.$('[id = "part:somatomotor:a1"]').emit('tap'));
ok((await net.innerHTML('#dg-node')).includes('to=a1-r') && (await net.textContent('#dg-node')).includes('Music'), 'the auditory cortex holds Music and flies to its place');
await net.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-brain.png', import.meta.url)) });
// step 2: the hemispheres from above; every thread on a side, language's topics left, the felt body's right
await net.goto(`${base}/graph.html?view=brain&split=1`);
await net.waitForFunction(() => window.devgraph?.view === 'brain-split', null, { timeout: 60000 });
const halves = await net.evaluate(() => window.devgraph.regions);
const left = Object.entries(halves).filter(([k]) => k.endsWith(':L')).reduce((a, [, n]) => a + n, 0);
const right = Object.entries(halves).filter(([k]) => k.endsWith(':R')).reduce((a, [, n]) => a + n, 0);
const sideOf = id => net.evaluate(i => window.devgraph.cy.$id(i).data('side'), id);
ok(left + right === ideas.length && left > 0 && right > 0, `the hemispheres: ${left} threads left, ${right} right`);
ok(await sideOf('topic:USC:L') === 'L' && await sideOf('topic:Clinical:R') === 'R', 'language-like topics left, the felt body right');
await net.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-brain-split.png', import.meta.url)) });
// the thoughts in the real brain (thoughts.html): every thread a light, the brain loaded, a click says which
const th = await browser.newPage({ viewport: { width: 1400, height: 900 } });
th.on('pageerror', e => errors.push(String(e)));
await th.goto(`${base}/thoughts.html`);
await th.waitForFunction(() => window.thoughts3d?.ready && window.thoughts3d.anatomy, null, { timeout: 90000 }).catch(() => {});
const t3 = await th.evaluate(() => ({ points: window.thoughts3d?.points, parts: window.thoughts3d?.parts, anatomy: window.thoughts3d?.anatomy, sides: window.thoughts3d?.sides }));
ok(t3.points === ideas.length && t3.anatomy && t3.parts >= 18 && t3.sides.L > 0 && t3.sides.R > 0, `the thoughts in the real brain: ${t3.points} lights at ${t3.parts} parts (${t3.sides.L} left, ${t3.sides.R} right), the brain loaded`);
await th.evaluate(() => { window.thoughts3d.controls.autoRotate = false; window.thoughts3d.show('t:20261130_182800:stream-deck-cockpit'); });
ok((await th.textContent('#b3-node')).includes('stream-deck-cockpit') && (await th.innerHTML('#b3-node')).includes('to=m1-'), 'a light says its thread and flies to its part');
// THE THEORY: every claim a ring; where a claim names a place it sits there; a BRECVEMA mechanism at Juslin's regions
const th3 = await th.evaluate(() => ({ claims: window.thoughts3d.claims, how: window.thoughts3d.how, evidence: window.thoughts3d.evidence }));
const claimCount = JSON.parse(readFileSync(new URL('../public/model/claims.json', import.meta.url), 'utf8')).claims.length;
ok(th3.claims === claimCount && th3.how.named > 20 && th3.how.mechanism >= 1 && th3.evidence.verified > 200 && th3.evidence.refuted > 0,
  `the theory in the brain: ${th3.claims} claims (${th3.how.named} where they name a place, ${th3.how.mechanism} by a BRECVEMA mechanism, ${th3.how.paper} by their paper); ${th3.evidence.verified} verified, ${th3.evidence.open} open, ${th3.evidence.refuted} refuted`);
const named = JSON.parse(readFileSync(new URL('../public/model/claims.json', import.meta.url), 'utf8')).claims.find(x => /amygdala/i.test(x.text));
ok(!named || (await th.evaluate(id => window.thoughts3d.show(id), named.id)) === 'amygdala', `a claim that names the amygdala sits in it (${named?.id})`);
ok((await th.textContent('#b3-node')).includes('names it'), 'and says why it is there');
await th.fill('#b3-find', 'voyage');
const lit = await th.waitForFunction(() => window.thoughts3d.hits > 0, null, { timeout: 15000 }).then(() => th.evaluate(() => window.thoughts3d.hits)).catch(() => 0);
ok(lit > 0, `find "voyage": ${lit} lit`);
await th.fill('#b3-find', '');
await th.waitForTimeout(1500);
await th.screenshot({ path: fileURLToPath(new URL('../../../../../bld/graph-thoughts3d.png', import.meta.url)) });
ok(errors.length === 0, `no page errors in the network${errors.length ? ': ' + errors.join(' | ') : ''}`);

const app = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await app.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
await app.goto(`${base}/index.html?screen=engine&tile=engine`, { waitUntil: 'domcontentloaded', timeout: 120000 });
await app.waitForSelector('.engine-room__graph', { state: 'attached', timeout: 60000 }).catch(() => {});
ok(await app.getAttribute('.engine-room__graph', 'href') === './graph.html', 'the Engine Room links GRAPH');

await browser.close();
await server.close();
console.log(failed ? `graph check: ${failed} FAILED` : 'graph check: PASS');
process.exit(failed ? 1 : 0);
