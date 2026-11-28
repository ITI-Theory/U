// tiles-check.mjs: the PANELS renderer (tiles.html, ISS-143) in a browser. The frames' pages are stubbed
// (the machine has its own checks): this checks the tiling. Usage: node scripts/tiles-check.mjs.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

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
await browser.close();
await server.close();
console.log(failed ? `tiles check: ${failed} FAILED` : 'tiles check: PASS');
process.exit(failed ? 1 : 0);
