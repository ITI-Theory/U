// board-check.mjs: THE BOARD (board.html, ISS-144) in a browser, the bridge stood in for with the real board's data
// (sherlock/kanban.py, read only): the columns and their limits, a click posts the card's focus (usc-vim opens it),
// a drag to another column posts the move, usc-vim's focus lights its card, a bridge that does not answer is said.
// Usage: npm run check:board.
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const root = fileURLToPath(new URL('..', import.meta.url));
const U = fileURLToPath(new URL('../../../../../', import.meta.url));
const py = args => JSON.parse(execFileSync('python', ['sherlock/kanban.py', ...args], { cwd: U, encoding: 'utf8', env: { ...process.env, PYTHONIOENCODING: 'utf-8' }, maxBuffer: 64 << 20 }));
const board = py([]);
const thoughts = py(['thoughts']);
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium' });
const page = await browser.newPage({ viewport: { width: 1600, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const tokens = q => q.match(/-?\w+:"[^"]*"|\S+/g) ?? [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const posted = { focus: [], move: [] };
let focus = { iid: '', from: '', n: 0 };
await page.route('http://127.0.0.1:8765/board', r => r.fulfill({ json: { ...board, focus } }));
await page.route('http://127.0.0.1:8765/board/thoughts', r => r.fulfill({ json: thoughts }));
// what was said: the bridge's /chats/thread, shared with the graph's thought card (thought-card.js, ISS-149)
await page.route('http://127.0.0.1:8765/chats/thread?**', r => r.fulfill({ json: { file: 'x.md', prompts: [{ index: 1, time: 't', line: 1, text: 'WHAT WAS SAID' }] } }));
await page.route('http://127.0.0.1:8765/board/focus', r => {
  if (r.request().method() === 'POST') {
    const b = JSON.parse(r.request().postData() || '{}');
    posted.focus.push(b);
    focus = { iid: b.iid, from: b.from, n: focus.n + 1 };
    return r.fulfill({ json: { ok: true, ...focus, nvim: 'opened' } });
  }
  return r.fulfill({ json: focus });
});
await page.route('http://127.0.0.1:8765/board/move', r => {
  const b = JSON.parse(r.request().postData() || '{}');
  posted.move.push(b);
  return r.fulfill({ json: { ok: true, iid: b.iid, from: 'next', to: b.column } });
});

await page.goto(`${base}/board.html?side=issues`);
await page.waitForFunction(() => window.board?.ready, null, { timeout: 30000 });
const col = id => board.columns.find(c => c.id === id);
const shown = await page.locator('.cols > section.col[data-col]').count();
ok(shown === board.columns.length, `the issues' columns, backlog and done among them: ${shown}`);
const doingHead = await page.textContent('[data-col="doing"] h2');
ok(doingHead.includes(`${col('doing').cards.length}/${col('doing').limit}`), `IN PROGRESS shows its count against the limit: ${doingHead.trim()}`);
ok((await page.locator('[data-col="doing"] .n.over').count()) === (col('doing').cards.length > col('doing').limit ? 1 : 0), 'over the limit, the count is flagged');
ok((await page.textContent('[data-col="backlog"] h2')).includes(String(col('backlog').cards.length)), 'the backlog with its count');

const first = col('doing').cards[0] ?? col('next').cards[0];
await page.click(`.card[data-iid="${first.iid}"]`);
await page.waitForTimeout(300);
ok(posted.focus.at(-1)?.iid === first.iid && posted.focus.at(-1)?.from === 'board', `a click posts the card's focus: ${JSON.stringify(posted.focus.at(-1))}`);
ok((await page.textContent('#bd-detail')).includes(`Open boxes (${first.open})`), 'the card shows its open boxes');
ok((await page.textContent('#bd-pair')).includes('opened'), 'the pairing says usc-vim opened it');

const target = col('next').cards.find(c => c.iid !== first.iid) ?? col('next').cards[0];
await page.dragAndDrop(`.card[data-iid="${target.iid}"]`, '[data-col="hold"] .cards');
await page.waitForTimeout(400);
ok(posted.move.at(-1)?.iid === target.iid && posted.move.at(-1)?.column === 'hold', `a drag to ON HOLD posts the move: ${JSON.stringify(posted.move.at(-1))}`);

const lit = col('uat').cards[0] ?? col('hold').cards[0];
focus = { iid: lit.iid, from: 'nvim', n: focus.n + 1 };
await page.waitForTimeout(1600);
ok(await page.locator(`.card.focus[data-iid="${lit.iid}"]`).count() === 1, `usc-vim's focus lights its card: ${lit.iid}`);

// THOUGHTS: a slice by tokens, grouped, what was said, the graph
await page.click('[data-side="thoughts"]');
const all = thoughts.thoughts.length;
ok((await page.textContent('#bd-sum')).startsWith(`${all} of ${all} thoughts`), `THOUGHTS: every thought, ${all}, personal ones not listed (${thoughts.private})`);
const concept = thoughts.thoughts.flatMap(x => x.concepts).find(Boolean);
const want = thoughts.thoughts.filter(x => x.concepts.includes(concept) && x.fate !== 'discarded').length;
await page.fill('#bd-q', `concept:${concept} -fate:discarded`);
await page.waitForTimeout(300);
ok((await page.textContent('#bd-sum')).startsWith(`${want} of ${all}`), `tokens slice it: concept:${concept} -fate:discarded gives ${want}`);
await page.selectOption('#bd-by', 'month');
ok((await page.locator('.cols > section.col').count()) >= 1 && new URL(page.url()).searchParams.get('by') === 'month', 'grouped by month, the slice in the address');
await page.locator('.card.thought').first().click();
await page.waitForSelector('#bd-said blockquote', { timeout: 5000 });
ok((await page.textContent('#bd-said')).includes('WHAT WAS SAID'), 'a thought shows what was originally said');
await page.locator('#bd-detail .chip').last().click();  // the month: not yet in the slice
ok(tokens(await page.inputValue('#bd-q')).length >= 3, `a link narrows the slice: ${await page.inputValue('#bd-q')}`);
await page.click('[data-view="graph"]');
await page.waitForTimeout(800);
ok(await page.locator('#bd-graph canvas').count() > 0, 'GRAPH draws the slice as a network');

const page2 = await browser.newPage();
await page2.route('http://127.0.0.1:8765/**', r => r.abort());
await page2.goto(`${base}/board.html`);
await page2.waitForFunction(() => window.board?.ready, null, { timeout: 30000 });
ok((await page2.textContent('#bd-status')).includes('does not answer'), 'no bridge: the page says so');

ok(errors.length === 0, `no page errors${errors.length ? ': ' + errors.join(' | ') : ''}`);
await browser.close();
await server.close();
console.log(failed ? `board check: ${failed} FAILED` : 'board check: PASS');
process.exit(failed ? 1 : 0);
