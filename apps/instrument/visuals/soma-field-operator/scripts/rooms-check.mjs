#!/usr/bin/env node
// rooms-check.mjs: the Music Room and the Cinema (rooms.js, ISS-122) in a real browser, against the bridge's
// room routes (MOTHER's request handler alone, on a spare port: no NotebookLM, the running bridge untouched):
//   1. the Music Room opens from the explorer's top bar: THE LEGS (ISS-164: every leg, its four tabs); its four outputs (the printed suite's pages and costs
//      when Me/music has one), the score's movements by part, the versions, the studio standard;
//      OPEN THE DECK opens the deck;
//   2. the Cinema: the compiled films, PLAY hands one to FILM and the film runs; Esc ends it;
//   3. the bridge serves a room's file only from inside its folder, with byte ranges (206), and nothing
//      outside it (404);
//   3b. the Writers' Room shows a passage's 4x4 (looked at, never picked in); pick and write tested in a throwaway copy;
//   4. without the bridge, a room says the private side is the author's and still shows the public side.
// Screenshots to bld/rooms/. Usage: npm run check:rooms. Exit 1 on any failure or page error.

import { spawn } from 'node:child_process';
import { mkdir } from 'node:fs/promises';
import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const motherDir = path.resolve(appDir, '../../mother');
const out = path.resolve(appDir, '../../../../bld/rooms');
await mkdir(out, { recursive: true });
const fails = [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) fails.push(what); };
const PORT = 8799;
const py = [path.join(motherDir, '.venv', 'Scripts', 'python.exe'), path.join(motherDir, '.venv', 'bin', 'python')].find(existsSync) ?? 'python';
const handler = spawn(py, ['-c', `import bridge\nfrom http.server import ThreadingHTTPServer\nThreadingHTTPServer(("127.0.0.1", ${PORT}), bridge.Handler).serve_forever()`], { cwd: motherDir, stdio: 'ignore' });
const wait = ms => new Promise(r => setTimeout(r, ms));
for (let i = 0; i < 40; i++) { try { await fetch(`http://127.0.0.1:${PORT}/cinema/room`); break; } catch { await wait(500); } }

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}/`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const errors = [];
async function pageWith(bridgeUrl) {
  const context = await browser.newContext({ viewport: { width: 1600, height: 1000 } });
  await context.addInitScript(url => { sessionStorage.setItem('zusf-abstract-acknowledged', 'true'); localStorage.setItem('mother-bridge-url', url); }, bridgeUrl);
  const page = await context.newPage();
  page.on('pageerror', e => errors.push(String(e)));
  await page.goto(`${base}#level=whole-brain-cemi&lens=on&dim=4&voyage=brain&hall=1`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await page.waitForSelector('.explorer__guide', { timeout: 60000 });
  await page.waitForTimeout(2500);
  return page;
}
const text = (page, sel) => page.locator(sel).innerText();
const section = async (page, room, name) => { await page.locator(`.room--${room} .gallery__rooms button`, { hasText: name }).click(); await page.waitForTimeout(300); return text(page, `.room--${room} .gallery__room`); };

try {
  const page = await pageWith(`http://127.0.0.1:${PORT}`);
  // 1. the Music Room
  await page.locator('.explorer__guide', { hasText: 'MUSIC STUDIO' }).click();
  await page.waitForSelector('.room--music:not([hidden]) .room__output', { timeout: 20000 });
  const outs = await text(page, '.room--music .gallery__room');
  ok(['THE PRINTED SCORE', 'THE STEMS', 'THE MASTER', 'THE LIVE SET'].every(o => outs.includes(o)), 'the Music Room shows its four outputs');
  const room = await (await fetch(`http://127.0.0.1:${PORT}/music/room`)).json();
  if (room.print) ok(outs.includes(`${room.print.conductor_pages} A3 pages`), `the printed score: ${room.print.conductor_pages} A3 pages, about ${room.print.conductor_cost} ${room.print.currency}`);
  ok(outs.includes('Live is the instrument behind this room'), 'it says the sound is Live\'s own');
  await page.locator('.room--music').screenshot({ path: path.join(out, 'music-1-outputs.png') });
  // THE LEGS (ISS-164): REDUNDANT and hidden (9 Dec, the author: the wrong structure); the cases kept off
if (false) {
const audioModel = JSON.parse(readFileSync(path.join(appDir, 'public', 'model', 'audio.json'), 'utf8'));
const legsText = await section(page, 'music', 'THE LEGS');
const legRows = await page.locator('.room--music .room__legs > li').count();
ok(legRows === audioModel.legs.length && legsText.includes('EXPEDITION 01'), `THE LEGS: ${legRows} legs of ${audioModel.legs.length}, by journey`);
const firstLeg = audioModel.legs[0];
await page.locator(`.room--music [data-leg="${firstLeg.from}>${firstLeg.to}"] summary`).click();
const legOpen = await text(page, `.room--music [data-leg="${firstLeg.from}>${firstLeg.to}"]`);
ok(['TAB 1 · SPOKEN', 'TAB 2 · SUNG', 'TAB 3', 'TAB 4'].every(s => legOpen.includes(s)) && legOpen.includes(firstLeg.state),
  `a leg opens on its four tabs and its state (${firstLeg.state})`);
ok(firstLeg.direction.length || legOpen.includes('waits for a direction'), 'with no direction, every tab waits for one (nothing made without it)');
await page.locator('.room--music').screenshot({ path: path.join(out, 'music-legs.png') });
}
const score = await section(page, 'music', 'THE SCORE');
  if (room.suite) ok(score.includes(room.suite.movements[0].title) && score.includes(room.suite.movements.at(-1).title), `the score: ${room.suite.movements.length} movements, first to last`);
  await page.locator('.room--music').screenshot({ path: path.join(out, 'music-2-score.png') });
  const versions = await section(page, 'music', 'THE VERSIONS');
  ok(versions.includes('Neutral'), 'the versions list the viewers');
  const standard = await section(page, 'music', 'THE STANDARD');
  ok(['Serum 2 or Phase Plant', 'Snap Heap', "the desk's strip", 'SSL Native Channel Strip 2', 'API Vision Channel Strip', 'Channel EQ + Compressor'].every(d => standard.includes(d)),
    'the studio standard: the source (Serum 2 or Phase Plant), Snap Heap, the desks (SSL, iZotope, UAD, Live)');
  ok(standard.includes('THE CC LANES') && standard.includes('wavetable position') && standard.includes('THE BUDGET'), 'the standard shows the CC lanes and the budget');
  await page.locator('.room--music').screenshot({ path: path.join(out, 'music-3-standard.png') });
  await section(page, 'music', 'THE FOUR OUTPUTS');
  await page.locator('.room--music button', { hasText: 'OPEN THE DECK' }).click();
  await page.waitForTimeout(800);
  ok(await page.locator('.deck-panel').isVisible() && await page.locator('.room--music').isHidden(), 'OPEN THE DECK closes the room and opens the deck');
  await page.locator('.deck-panel [data-act="close"]').click();
  await page.waitForTimeout(300);
  // 2. the Cinema
  await page.locator('.explorer__guide', { hasText: 'CINEMA' }).click();
  await page.waitForSelector('.room--cinema:not([hidden]) .room__output', { timeout: 20000 });
  const cine = await (await fetch(`http://127.0.0.1:${PORT}/cinema/room`)).json();
  ok((await text(page, '.room--cinema .gallery__room')).includes('THE FILM'), 'the Cinema shows its four outputs');
  await page.locator('.room--cinema').screenshot({ path: path.join(out, 'cinema-1-outputs.png') });
  const films = await section(page, 'cinema', 'THE FILMS');
  ok(cine.films.every(f => films.includes(f.tour)), `the films: ${cine.films.length} compiled`);
  await page.locator('.room--cinema').screenshot({ path: path.join(out, 'cinema-2-films.png') });
  if (cine.films.length) {
    await page.locator('.room--cinema [data-film]').first().click();
    await page.waitForTimeout(4000);
    ok(await page.evaluate(() => document.body.classList.contains('film-mode')), 'PLAY hands the film to FILM and it runs');
    await page.keyboard.press('Escape');
    await page.waitForTimeout(500);
    ok(!(await page.evaluate(() => document.body.classList.contains('film-mode'))), 'Esc ends the film');
  }
  // the Writers' Room: looked at, never picked in (a pick is the author's)
  await page.goto(`${base}#level=whole-brain-cemi&lens=on&dim=4&voyage=brain&hall=1`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await page.waitForSelector('.explorer__guide', { timeout: 60000 });
  await page.waitForTimeout(2000);
  await page.locator('.explorer__guide', { hasText: 'STUDY' }).click();
  await page.waitForSelector('.room--study:not([hidden]) .room__output', { timeout: 60000 });
  const wr = await (await fetch(`http://127.0.0.1:${PORT}/writers/room`)).json();
  ok((await text(page, '.room--study .gallery__room')).includes('THE CHOSEN TEXT'), "the Study shows its four outputs");
  if (wr.passages?.length) {
    const pas = wr.passages[0];
    const body = await section(page, 'study', pas.title);
    ok(['FOR A NEWCOMER', 'FOR A GENERAL READER', 'FOR A SPECIALIST', "THE FILM'S ONE LINE"].every(l => body.includes(l)), 'a passage shows its four levels');
    const tops = await page.locator('.room--study .writers__cell.is-top').count();
    ok(tops === Object.values(pas.levels).filter(r => r.cells.length).length, `each level with a version has its top scorer first (${tops})`);
    ok(body.includes('not written yet') && body.includes('writers.py ask'), 'a missing version says how it gets written');
    await page.locator('.room--study').screenshot({ path: path.join(out, 'writers-1-passage.png') });
  }
  // pick and write, in a throwaway copy with a throwaway target (U/bld), deleted afterwards
  const py3 = process.platform === 'win32' ? 'python' : 'python3';
  const tool = path.resolve(appDir, '../../../../sherlock/writers.py');
  const tmp = path.resolve(appDir, '../../../../bld/writers-check');
  const run = args => new Promise(res => { const c = spawn(py3, [tool, ...args, '--dir', tmp], { stdio: ['ignore', 'pipe', 'pipe'] }); let o = ''; c.stdout.on('data', d => { o += d; }); c.stderr.on('data', d => { o += d; }); c.on('close', code => res({ code, o })); });
  const { rm, writeFile, readFile } = await import('node:fs/promises');
  await rm(tmp, { recursive: true, force: true });
  await mkdir(path.join(tmp, 'p1'), { recursive: true });
  await writeFile(path.join(tmp, 'p1', 'passage.yaml'), 'id: p1\ntitle: A check\nbrief: a check passage\ntarget: {file: bld/writers-check/target.md}\npicks: {}\n');
  await writeFile(path.join(tmp, 'p1', 'copilot.line.md'), 'The mind is not upstairs from the brain.\n');
  await writeFile(path.join(tmp, 'p1', 'author.line.md'), 'Same level, another way of seeing it, said plainly.\n');
  await writeFile(path.join(tmp, 'target.md'), 'before\n<!-- writers:p1:line -->\n<!-- /writers:p1:line -->\nafter\n');
  ok((await run(['check'])).code === 0, 'writers.py check: the throwaway passage is well formed');
  ok((await run(['pick', 'p1', 'line', 'author'])).code === 0, 'writers.py pick records the choice');
  ok((await run(['apply', 'p1'])).code === 0, 'writers.py apply writes the picks');
  const written = await readFile(path.join(tmp, 'target.md'), 'utf8');
  ok(written.includes('<!-- writers:p1:line by the author, picked') && written.includes('Same level, another way') && written.startsWith('before') && written.trim().endsWith('after'), 'the pick lands between its markers, with its credit, and nothing else moves');
  await rm(tmp, { recursive: true, force: true });
  // 3. the bridge's files: ranges inside the folder, nothing outside
  if (cine.films.length) {
    const r = await fetch(`http://127.0.0.1:${PORT}/cinema/film/${encodeURIComponent(cine.films[0].name)}`, { headers: { Range: 'bytes=0-99' } });
    ok(r.status === 206 && (await r.arrayBuffer()).byteLength === 100, 'a film is served in byte ranges (206, 100 bytes)');
  }
  const escape = await fetch(`http://127.0.0.1:${PORT}/cinema/film/..%2F..%2FISSUES.md`);
  ok(escape.status === 404, 'nothing outside a room\'s folder is served (404)');
  const foreign = await fetch(`http://127.0.0.1:${PORT}/music/room`, { headers: { Origin: 'https://example.com' } });
  ok(foreign.status === 403, 'a foreign origin is refused (403)');
  // 4. without the bridge
  const lone = await pageWith('http://127.0.0.1:9');
  await lone.locator('.explorer__guide', { hasText: 'MUSIC STUDIO' }).click();
  await lone.waitForSelector('.room--music:not([hidden]) .room__output', { timeout: 20000 });
  const alone = await text(lone, '.room--music .gallery__room');
  ok(alone.includes('bridge is not running') && alone.includes('THE PRINTED SCORE'), 'without the bridge: the private side is the author\'s, the public side still shows');
  ok(errors.length === 0, `no page errors${errors.length ? `: ${errors.slice(0, 3).join(' | ')}` : ''}`);
} catch (e) {
  ok(false, `the check ran to the end (${e.message.split('\n')[0]})`);
} finally {
  await browser.close();
  await server.close();
  handler.kill();
}
console.log(fails.length ? `\n${fails.length} failed` : `\nall passed; rooms in ${path.relative(process.cwd(), out)}`);
process.exit(fails.length ? 1 : 0);
