// chart-check.mjs: THE CHART TABLE (chart.html, ISS-121) beside the Soma Machine in one browser: it follows the
// machine's level; a level looked up on the map does not move the machine (PLANNING); GO does (the machine's address
// changes, the table follows again); the documents carry the level's papers with DOIs; a tour shows as a route.
// Usage: npm run check:chart (screenshot: bld/chart.png).
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1600, height: 900 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const errors = [];
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const machine = await ctx.newPage();
machine.on('pageerror', e => errors.push(`machine: ${e}`));
await machine.goto(`${base}/index.html#level=stellar&dim=4`, { timeout: 120000 });
await machine.waitForTimeout(15000);
const chart = await ctx.newPage();
chart.on('pageerror', e => errors.push(`chart: ${e}`));
await chart.goto(`${base}/chart.html`, { timeout: 120000 });
await chart.waitForFunction(() => window.chartTable, null, { timeout: 60000 });
await chart.waitForFunction(() => window.chartTable.here.level, null, { timeout: 20000 }).catch(() => {});
const c0 = await chart.evaluate(() => ({ here: window.chartTable.here, floors: window.chartTable.floors, eras: window.chartTable.eras }));
ok(c0.floors >= 20 && c0.eras >= 80, `the map: ${c0.floors} levels, ${c0.eras} eras`);
ok(c0.here.level === 'stellar', `it follows the machine: here is ${c0.here.level}`);

await chart.click('#ct-svg .row[data-level="atomic"]');
await chart.waitForTimeout(1500);
const looked = await chart.evaluate(() => ({ sel: window.chartTable.sel, follow: window.chartTable.follow, go: !document.querySelector('#ct-go').hidden }));
const stay = await machine.evaluate(() => location.hash);
ok(looked.sel.level === 'atomic' && !looked.follow && looked.go && stay.includes('level=stellar'), 'a level looked up: PLANNING, GO offered, the machine stays where it was');

await chart.click('#ct-tabs [data-tab="papers"]');
const papers = await chart.evaluate(() => [...document.querySelectorAll('#ct-body a.item')].map(a => a.href));
ok(papers.some(h => h.includes('doi.org')), `the papers for atomic, with DOIs (${papers.length} links)`);

await chart.click('#ct-go');
await machine.waitForFunction(() => location.hash.includes('level=atomic'), null, { timeout: 15000 }).catch(() => {});
const moved = await machine.evaluate(() => location.hash);
const after = await chart.evaluate(() => ({ here: window.chartTable.here, follow: window.chartTable.follow }));
ok(moved.includes('level=atomic') && after.here.level === 'atomic' && after.follow, 'GO: the machine goes to atomic, the table follows again');

await chart.click('#ct-tabs [data-tab="route"]');
await chart.click('#ct-body [data-tour]');
await chart.waitForTimeout(800);
const route = await chart.evaluate(() => ({ legs: window.chartTable.route?.views?.length ?? 0, marks: document.querySelectorAll('#ct-svg polyline').length }));
ok(route.legs > 0 && route.marks === 1, `a tour as a route: ${route.legs} legs drawn on the map`);

await chart.click('#ct-tabs [data-tab="papers"]');
await chart.waitForTimeout(500);
await chart.screenshot({ path: fileURLToPath(new URL('../../../../../bld/chart.png', import.meta.url)) });
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `chart check: ${failed} FAILED` : 'chart check: PASS');
process.exit(failed ? 1 : 0);
