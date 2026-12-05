// tiles-check.mjs: the PANELS renderer (tiles.html, ISS-143) in a browser. The frames' pages are stubbed
// (the machine has its own checks): this checks the tiling. Usage: node scripts/tiles-check.mjs.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { spawn } from 'node:child_process';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width: 1600, height: 934 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
await page.route(/\/index\.html\?/, r => r.fulfill({ contentType: 'text/html', body: '<title>stub</title>' }));

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const near = (a, b, tol = 4) => Math.abs(a - b) <= tol;
const boxes = () => page.evaluate(() => Object.fromEntries([...document.querySelectorAll('.wm-tile')].map(el => {
  const r = el.getBoundingClientRect();
  return [el.dataset.tile, { x: r.x, y: r.y, w: r.width, h: r.height, src: el.querySelector('iframe')?.getAttribute('src') ?? null }];
})));
const tree = () => page.inputValue('#wm-tree');

await page.goto(`${base}/tiles.html?wm=v(cockpit,h(level,thought))`);
await page.waitForTimeout(3000);
let b = await boxes();
const H = 900; // below the 34 px bar
ok(Object.keys(b).join() === 'cockpit,level,thought', `three tiles: ${Object.keys(b).join()}`);
ok(near(b.cockpit.w, 1600) && near(b.cockpit.h, H / 2), 'the outside view: the top half');
ok(near(b.level.x, 0) && near(b.level.w, 800) && near(b.thought.x, 800), 'the level bottom left, the thought bottom right');
ok(b.cockpit.src?.includes('screen=cockpit&tile=cockpit'), `the cockpit frame: ${b.cockpit.src}`);
ok(await page.title() === 'USM · tiles', 'the page is named');

// ADD: the bottom row in thirds
await page.selectOption('#wm-view', 'body');
await page.click('#wm-add');
b = await boxes();
ok(await tree() === 'v(cockpit,h(level,thought,body))', `ADD: ${await tree()}`);
ok(['level', 'thought', 'body'].every(id => near(b[id].w, 1600 / 3)), 'the row in thirds');
ok(new URL(page.url()).searchParams.get('wm') === 'v(cockpit,h(level,thought,body))', 'the address holds the tree');

// SPLIT the level with Ableton: beside it (wide), an outside app's placeholder
await page.selectOption('#wm-view', 'app:ableton');
await page.click('[data-tile="level"] [data-act="split"]');
b = await boxes();
ok(/h\(h\(level\*0\.5,app:ableton\*0\.5\)/.test(await tree()), `SPLIT: ${await tree()}`);
ok(b['app:ableton'] && b['app:ableton'].src === null && near(b['app:ableton'].y, b.level.y), 'Ableton: beside the level, a placeholder');
ok(await page.locator('[data-tile="app:ableton"] .wm-tile__app strong').textContent() === 'ABLETON LIVE', 'the placeholder names the app');

// a moved tile keeps its frame (no reload)
await page.evaluate(() => { document.querySelector('[data-tile="thought"] iframe').dataset.mark = '1'; });
await page.click('[data-tile="body"] [data-act="close"]');
ok(await page.evaluate(() => document.querySelector('[data-tile="thought"] iframe')?.dataset.mark === '1'), 'close: the others keep their frames');
ok(!(await boxes()).body, 'close: the tile gone');

// drag the main border down by 90 px: the top grows to 60%
const g = page.locator('.wm-gutter--v').first();
const gb = await g.boundingBox();
await page.mouse.move(gb.x + 200, gb.y + gb.height / 2);
await page.mouse.down();
await page.mouse.move(gb.x + 200, gb.y + gb.height / 2 + 45, { steps: 4 });
await page.mouse.move(gb.x + 200, gb.y + gb.height / 2 + 90, { steps: 4 });
await page.mouse.up();
b = await boxes();
ok(near(b.cockpit.h, H * 0.6, 6), `drag: the top ${Math.round(b.cockpit.h)} px of ${H}`);
ok(/^v\(cockpit\*1\.2/.test(await tree()), `drag: the weight in the tree: ${await tree()}`);

// a malformed tree is refused, the tiles stay
await page.fill('#wm-tree', 'v(cockpit,');
await page.press('#wm-tree', 'Enter');
ok(await page.getAttribute('#wm-tree', 'aria-invalid') === 'true', 'a malformed tree: marked');
ok((await page.textContent('#wm-status')).startsWith('layout:'), `the status says where: ${await page.textContent('#wm-status')}`);
ok(Object.keys(await boxes()).length === 4, 'the tiles stay');

// a named layout
await page.selectOption('#wm-layout', 'desk');
ok(await tree() === 'v(human*2,h(thought,body,score))', `LAYOUT the day: ${await tree()}`);

// a tour step may switch the layout (ISS-143): the step on the screens' channel, as a tour's window sends it
await page.evaluate(() => new BroadcastChannel('soma-screens').postMessage({ type: 'step', say: 'x', layout: 'tablet' }));
await page.waitForTimeout(300);
ok(await tree() === 'h(level*2,thought)', `a step's layout: ${await tree()}`);
ok((await page.textContent('#wm-status')).startsWith('The tour: TABLET'), 'the status names it');
await page.evaluate(() => new BroadcastChannel('soma-screens').postMessage({ type: 'step', say: 'x', layout: 'nope' }));
await page.waitForTimeout(200);
ok(await tree() === 'h(level*2,thought)', 'an unknown layout changes nothing');
const rules = await page.evaluate(async () => {
  const { stageProblems } = await import('./tour.js');
  return [stageProblems({ layout: 'desk' }), stageProblems({ layout: 'nope' })];
});
ok(rules[0].length === 0 && /layout nope not one of .*phone/.test(rules[1][0] ?? ''), `the tour's rule: ${rules[1][0]}`);
await page.selectOption('#wm-layout', 'desk');

// TILE MY DESKTOP with no bridge says so
await page.route(/:8765\/wm/, r => r.abort());
await page.click('#wm-desktop');
await page.waitForTimeout(300);
ok((await page.textContent('#wm-status')).startsWith('No bridge'), 'no bridge: said');

ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

// the machine itself (not stubbed): a tile's window is named for it, and the Engine Room links the tiles
const app = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await app.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
await app.goto(`${base}/index.html?screen=engine&tile=engine`);
await app.waitForTimeout(8000);
ok(await app.title() === 'USM · engine', `a tile's window title: ${await app.title()}`);
ok(await app.getAttribute('.engine-room__tiles', 'href') === './tiles.html', 'the Engine Room links TILES');
// USC in the Engine Room (ISS-127): the model's state from public/model/usc.json, the bar's spans its states
{
  const { readFileSync } = await import('node:fs');
  const want = JSON.parse(readFileSync(new URL('../public/model/usc.json', import.meta.url), 'utf8'));
  const usc = await app.evaluate(() => ({ text: document.querySelector('.engine-room__usc-body')?.textContent.replace(/\s+/g, ' ') ?? '',
    spans: document.querySelectorAll('.engine-room__usc-bar span').length }));
  const states = ['kernel_verified', 'derived', 'frontier', 'open', 'refuted', 'inconsistent'].filter(k => want.claims[k] > 0).length;
  ok(usc.text.includes(`${want.claims.total} claims`) && usc.text.includes(`KERNEL-VERIFIED ${want.claims.kernel_verified}`) && usc.spans === states,
    `the Engine Room shows USC's state: ${usc.text.slice(0, 80)} (${usc.spans} states)`);
}
// USC's own screen (ISS-132, ?screen=usc): every claim with its state; the filters narrow it
{
  const { readFileSync } = await import('node:fs');
  const all = JSON.parse(readFileSync(new URL('../public/model/claims.json', import.meta.url), 'utf8')).claims;
  await app.goto(`${base}/index.html?screen=usc`);
  await app.waitForFunction(() => document.querySelectorAll('.usc-screen__list li').length > 0, null, { timeout: 30000 });
  const count = () => app.evaluate(() => document.querySelector('.usc-screen__count').textContent);
  const first = await count();
  await app.click('.usc-screen__states button[data-state="open"]');
  const noOpen = await count();
  const refuted = all.filter(c => c.state.startsWith('refuted'));
  await app.fill('.usc-screen__find', refuted[0].id);
  const found = await app.evaluate(() => ({ n: document.querySelectorAll('.usc-screen__list li[data-state]').length,
    state: document.querySelector('.usc-screen__list li[data-state]')?.dataset.state }));
  const machinery = await app.evaluate(() => [...document.querySelectorAll('.wm-panel, .levels-bar')].filter(e => e.getClientRects().length).length);
  const opens = all.filter(c => !/^(kernel-verified|derived|frontier|refuted|inconsistent)/.test(c.state)).length;
  ok(first === `${all.length} of ${all.length}` && noOpen === `${all.length - opens} of ${all.length}`,
    `the USC screen: every claim (${first}); OPEN off leaves ${noOpen}`);
  ok(found.n >= 1 && found.state === 'refuted' && machinery === 0, `the USC screen finds ${refuted[0].id} (refuted); the app's panels hidden`);
  // the SheerLuck view: a claim that rests on another opens as a deduction; its step back opens that one; ?claim= links
  const resting = all.find(c => c.rests_on?.length && all.some(x => x.name === c.rests_on[0]));
  const base1 = all.find(x => x.name === resting.rests_on[0]);
  await app.fill('.usc-screen__find', resting.id);
  await app.click(`.usc-screen__list li[data-id="${resting.id}"]`);
  const d1 = await app.evaluate(() => ({ id: document.querySelector('.usc-screen__detail').dataset.claim, at: document.querySelector('.usc-screen__at')?.textContent, url: location.search }));
  await app.click(`.usc-screen__detail button[data-name="${resting.rests_on[0]}"]`);
  const d2 = await app.evaluate(() => ({ id: document.querySelector('.usc-screen__detail').dataset.claim, up: [...document.querySelectorAll('.usc-screen__detail button[data-name]')].map(b => b.textContent) }));
  ok(d1.id === resting.id && /\.lean:\d+$/.test(d1.at) && d1.url.includes(`claim=${resting.id}`) && d2.id === base1.id && d2.up.includes(resting.id),
    `the SheerLuck view: ${resting.id} at ${d1.at}, resting on ${base1.id}, which lists it among what rests on it`);
  await app.goto(`${base}/index.html?screen=usc&claim=${encodeURIComponent(base1.id)}`);
  await app.waitForFunction(() => !document.querySelector('.usc-screen__detail')?.hidden, null, { timeout: 30000 });
  ok(await app.evaluate(() => document.querySelector('.usc-screen__detail').dataset.claim) === base1.id, `?claim= opens ${base1.id} directly`);
}
// tiling inside a tile: the machine docks its own panels by the inside tree, `field` left clear for the canvas
await app.goto(`${base}/index.html?tile=level&inside=${encodeURIComponent('h(field*2,v(controls,sherlock))')}`, { waitUntil: 'domcontentloaded', timeout: 60000 });
await app.waitForFunction(() => document.body.dataset.inside !== undefined, null, { timeout: 30000 }).catch(() => {});
ok(await app.evaluate(() => document.body.dataset.inside) === 'controls sherlock', `docked: ${await app.evaluate(() => document.body.dataset.inside)}`);
const dockBox = sel => app.evaluate(s => { const r = document.querySelector(`[data-panel-id="${s}"]`).getBoundingClientRect(); return { x: r.x, y: r.y, w: r.width, h: r.height }; }, sel);
const ctl = await dockBox('controls'), sh = await dockBox('sherlock');
const half = (800 - 30) / 2;   // the tiles fill the window above the bottom bar (30 px)
ok(near(ctl.x, 1280 * 2 / 3, 2) && near(ctl.y, 0, 2) && near(ctl.w, 1280 / 3, 2) && near(ctl.h, half, 2), `controls: the right third, top half ${JSON.stringify(ctl)}`);
ok(near(sh.x, 1280 * 2 / 3, 2) && near(sh.y, half, 2) && near(sh.h, half, 2), `sherlock: beneath it, not over it ${JSON.stringify(sh)}`);
await app.setViewportSize({ width: 1000, height: 700 });
await app.waitForFunction(() => innerWidth === 1000 && Math.abs(document.querySelector('[data-panel-id="controls"]').getBoundingClientRect().width - 1000 / 3) < 2, null, { timeout: 8000 }).catch(() => {});
ok(near((await dockBox('controls')).w, 1000 / 3, 2), 'docked panels follow the window');

// a leaf on another device (ISS-143); the tablet starts on the human level, the thought voyage takes it off it
// (the machine rewrites voyage= into its own state, as a local frame does): a real relay, a machine that joined as tablet1, and the tiles page sending
const relayPort = 18766 + Math.floor(Math.random() * 500);
const relayProc = spawn('python', [fileURLToPath(new URL('../../../mother/relay.py', import.meta.url)), '--port', String(relayPort)],
  { env: { ...process.env, RELAY_TOKEN: 'tilecheck' }, stdio: 'ignore' });
const relayUrl = `http://127.0.0.1:${relayPort}`;
for (let k = 0; k < 40; k++) { try { if ((await fetch(`${relayUrl}/health`)).ok) break; } catch { /* starting */ } await new Promise(r => setTimeout(r, 250)); }
await app.close();
const tablet = await browser.newPage({ viewport: { width: 1024, height: 768 } });
await tablet.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
await tablet.goto(`${base}/index.html?device=tablet1&relay=${encodeURIComponent(relayUrl)}&token=tilecheck`, { waitUntil: 'domcontentloaded', timeout: 60000 });
let listening = 0;
for (let k = 0; k < 60 && !listening; k++) { await tablet.waitForTimeout(500); listening = (await (await fetch(`${relayUrl}/health`)).json()).listeners; }
ok(listening > 0, `the tablet joined the relay (${listening} listening)`);
await page.evaluate(r => localStorage.setItem('soma-relay', JSON.stringify(r)), { url: relayUrl, token: 'tilecheck' });
await page.goto(`${base}/tiles.html?wm=${encodeURIComponent('h(level,thought@tablet1)')}`);
await page.waitForTimeout(1500);
const awayName = await page.locator('[data-tile="thought"] .wm-tile__away strong').textContent();
ok(/ on TABLET1$/.test(awayName), `a device tile: a placeholder naming the device: ${awayName}`);
ok(await page.locator('[data-tile="thought"] iframe').count() === 0, 'a device tile: no frame here');
ok(/sent to tablet1 \([1-9]\d* listening\)/.test(await page.textContent('#wm-status')), `sent: ${await page.textContent('#wm-status')}`);
await tablet.waitForURL(/tile=thought/, { timeout: 10000 }).catch(() => {});
const there = new URL(tablet.url());
ok(there.searchParams.get('tile') === 'thought' && there.searchParams.get('link') === 'mood' && !there.hash.includes('human-vertebrate'), `the tablet opened it: ${there.search}${there.hash.slice(0, 30)}`);
ok(there.searchParams.get('relay') === relayUrl && there.searchParams.get('device') === 'tablet1', 'the tablet keeps its relay and its name');
relayProc.kill();
await browser.close();
await server.close();
console.log(failed ? `tiles check: ${failed} FAILED` : 'tiles check: PASS');
process.exit(failed ? 1 : 0);
