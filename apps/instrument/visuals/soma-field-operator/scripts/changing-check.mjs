// changing-check.mjs: THE CHANGING ROOM (changing.html, ISS-145): a body for every floor on the rail, each with its line
// for a child; TRY IT ON morphs you into it; THROUGH THE DOOR opens a place on that floor worth arriving at; back again, a
// postcard on the shelf. Screenshots bld/changing.png and bld/changing-postcard.png. Usage: npm run check:changing.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await browser.newContext({ viewport: { width: 1400, height: 820 } });
await ctx.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const shot = name => page.screenshot({ timeout: 120000, path: fileURLToPath(new URL(`../../../../../bld/${name}.png`, import.meta.url)) });

await page.goto(`${base}/changing.html?floor=stellar`, { timeout: 120000 });
await page.waitForFunction(() => window.changing, null, { timeout: 60000 });
await page.evaluate(() => localStorage.removeItem('soma-postcards'));
const c = await page.evaluate(() => ({ n: changing.floors, sel: changing.sel, all: changing.costumes }));
ok(c.n >= 20 && c.all.every(x => x.name && x.child), `${c.n} bodies on the rail, each with its line for a child`);
ok(c.sel === 'stellar' && c.all.find(x => x.floor === 'stellar').form === 'star', 'the address picks the floor: the stellar floor, a star');
const pul = c.all.find(x => x.floor === 'compact-object'), star = c.all.find(x => x.floor === 'stellar');
ok(/one of our seconds is about 1000 of its ticks/.test(pul.clock) && /0\.81/.test(pul.relativity) && /of the order of 10\^2 s/.test(star.clock), `each costume its clock (scale time): the pulsar "${pul.clock.slice(0, 60)}..."`);
await page.click('#cr-try');
await page.waitForFunction(() => changing.wearing === 'star' && !changing.morphing, null, { timeout: 60000 }).catch(() => {});
await page.waitForTimeout(300);
const w = await page.evaluate(() => ({ wearing: changing.wearing, morphing: changing.morphing, door: !document.querySelector('#cr-door').disabled }));
ok(w.wearing === 'star' && !w.morphing && w.door, 'TRY IT ON: you are a star, and the door is open');
await shot('changing');
await page.click('#cr-door');
await page.waitForURL(/deep\.html\?obj=d1/, { timeout: 30000 });
ok(page.url().includes('deep.html?obj=d1'), 'THROUGH THE DOOR: the star arrives among the stars (the deep sky, D-1)');
await page.waitForTimeout(3000);
await page.goBack({ timeout: 60000 });
await page.waitForFunction(() => window.changing && changing.postcards().length === 1, null, { timeout: 60000 }).catch(() => {});
const back = await page.evaluate(() => ({ cards: changing.postcards(), shown: document.querySelectorAll('#cr-shelf .card').length, say: document.querySelector('#cr-say').textContent }));
ok(back.cards.length === 1 && back.cards[0].floor === 'stellar' && back.shown === 1 && /Welcome back/.test(back.say), `back again: a postcard from the stellar floor on the shelf ("${back.say.slice(0, 40)}...")`);
await page.waitForTimeout(1500);
await shot('changing-postcard');
ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);

await browser.close();
await server.close();
console.log(failed ? `changing check: ${failed} FAILED` : 'changing check: PASS');
process.exit(failed ? 1 : 0);
