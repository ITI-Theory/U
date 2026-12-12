#!/usr/bin/env node
// flock-check.mjs: the Soma Machine's flock (flock-sim.js) gives the verdicts the book's record gives (ISS-176,
// Complex Systems, "A Flock Without a Brain"). The registered criteria run on the JS model, 50 seeds: S1, S2, S3 hold,
// S4 fails, and the trade-off holds (the dictator ignores stubborn agents; the kernel and the zero centre do not).
// S2 is checked by its mechanism, seed by seed (the dictator fails exactly when its leader is lost): its count is too
// close to call by chance (the record's 45 to 48; the leader is among the lost in 5 seeds of 50 on average).
// Its own random generator, so its counts are not the record's; the verdicts must agree (the record:
// TTLib/Books/ComplexSystems/Flock.lean, judged in FlockJudge.lean). Usage: npm run check:flock. Exit 1 on any failure.

import { PARAMS, createFlock, runFlock } from '../flock-sim.js';

const SEEDS = 50;
const fails = [];
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) fails.push(what); };

const median = (xs) => {
  const s = [...xs].sort((a, b) => a - b);
  return s.length ? (s[(s.length - 1) >> 1] + s[s.length >> 1]) / 2 : NaN;
};

const res = {};
for (const p of ['C', 'D', 'Z']) {
  for (const c of ['intact', 'lost', 'stubborn']) {
    const times = Array.from({ length: SEEDS }, (_, s) => runFlock(s, p, c, PARAMS));
    const wins = times.filter((x) => x > 0);
    res[`${p}.${c}`] = { n: wins.length, med: median(wins) };
    console.log(`     ${p} ${c.padEnd(8)} ${String(wins.length).padStart(2)}/${SEEDS} median ${median(wins)}`);
  }
}
const r = (k) => res[k];
ok(r('D.intact').med < r('Z.intact').med, 'S1 holds: intact, the kernel turns faster than the zero centre');
let mechanism = true;
let leaderLost = 0;
for (let s = 0; s < SEEDS; s += 1) {
  const f = createFlock(s, 'C', 'lost', PARAMS);
  const lost = !f.present[f.leader];
  if (lost) leaderLost += 1;
  if ((runFlock(s, 'C', 'lost', PARAMS) === 0) !== lost) mechanism = false;
}
ok(mechanism, `S2's mechanism: the dictator fails in exactly the seeds whose leader is lost (${leaderLost} of ${SEEDS} here)`);
ok(r('Z.lost').n >= 45 && 10 * r('Z.lost').med <= 12 * r('Z.intact').med, 'S3 holds: lost, the zero centre keeps 45 of 50, slowing by at most a fifth');
ok(r('Z.stubborn').n < 25, 'S4 fails: stubborn, the zero centre turns in fewer than 25 of 50');
ok(r('C.stubborn').n >= 45 && r('D.stubborn').n <= 5 && r('Z.stubborn').n <= 5, 'the trade-off: the dictator ignores stubborn agents; the kernel and the zero centre are held');
console.log(`\nflock check: ${fails.length ? 'FAIL' : 'PASS'}`);
process.exit(fails.length ? 1 : 0);
