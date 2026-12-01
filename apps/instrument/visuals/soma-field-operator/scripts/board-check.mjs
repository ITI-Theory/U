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
const board = JSON.parse(execFileSync('python', ['sherlock/kanban.py'], { cwd: U, encoding: 'utf8', env: { ...process.env, PYTHONIOENCODING: 'utf-8' } }));
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium' });
const page = await browser.newPage({ viewport: { width: 1600, height: 900 } });
const errors = [];
page.on('pageerror', e => errors.push(String(e)));
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const posted = { focus: [], move: [] };
let focus = { iid: '', from: '', n: 0 };
await page.route('http://127.0.0.1:8765/board', r => r.fulfill({ json: { ...board, focus } }));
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

await page.goto(`${base}/board.html`);
await page.waitForFunction(() => window.board?.ready, null, { timeout: 30000 });
const col = id => board.columns.find(c => c.id === id);
const shown = await page.locator('#bd-main > section.col[data-col]:not(.side)').count();
ok(shown === 4, `four columns on the board (NEXT, IN PROGRESS, ON HOLD, UAT): ${shown}`);
const doingHead = await page.textContent('[data-col="doing"] h2');
ok(doingHead.includes(`${col('doing').cards.length}/${col('doing').limit}`), `IN PROGRESS shows its count against the limit: ${doingHead.trim()}`);
ok((await page.locator('[data-col="doing"] .n.over').count()) === (col('doing').cards.length > col('doing').limit ? 1 : 0), 'over the limit, the count is flagged');
ok((await page.textContent('.side')).includes(`BACKLOG (${col('backlog').cards.length})`), 'the backlog folded at the side, with its count');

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
