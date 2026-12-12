// A flock without a brain: the registered rules of ISS-176 (Complex Systems), for the Soma Machine.
// The same model as books/T-Theory/complex-systems/flock_sim.py: 400 agents, the centre (C), the one-step kernel (D),
// the zero centre (Z); intact, lost, stubborn. Seeded (its own generator, so its runs are not the book's runs; the
// verdicts must agree: scripts/flock-check.mjs). The book's numbers are the record in TTLib, judged in Lean.

export const PARAMS = Object.freeze({
  n: 400, radius: 10, speed: 0.1, sd0: 0.05, sd: 0.1, target: Math.PI / 2, bias: 0.5, k: 7, alpha: 0.9,
  informed: 20, lost: 40, stubborn: 40, steps: 500, threshold: 0.8,
});

function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function normal(random) {
  const u = Math.max(random(), 1e-12);
  return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * random());
}

function choose(random, pool, count) {
  const a = pool.slice();
  for (let i = 0; i < count; i += 1) {
    const j = i + Math.floor(random() * (a.length - i));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a.slice(0, count);
}

// Each listed agent's k nearest neighbours among the listed agents, itself included.
function neighbours(x, y, ids, k) {
  const out = new Array(ids.length);
  const best = new Float64Array(k + 1);
  const who = new Int32Array(k + 1);
  for (let a = 0; a < ids.length; a += 1) {
    const i = ids[a];
    best.fill(Infinity);
    for (let b = 0; b < ids.length; b += 1) {
      const j = ids[b];
      const d = (x[i] - x[j]) ** 2 + (y[i] - y[j]) ** 2;
      if (d >= best[k]) continue;
      let s = k;
      while (s > 0 && best[s - 1] > d) { best[s] = best[s - 1]; who[s] = who[s - 1]; s -= 1; }
      best[s] = d;
      who[s] = b;
    }
    out[a] = Array.from(who);
  }
  return out;
}

// R = (I - alpha A0)^-1, A0 the row-normalised k-nearest graph; Gauss-Jordan on n x n.
function kernelMatrix(x, y, n, k, alpha) {
  const ids = Array.from({ length: n }, (_, i) => i);
  const nb = neighbours(x, y, ids, k);
  const m = Array.from({ length: n }, () => new Float64Array(2 * n));
  for (let i = 0; i < n; i += 1) {
    m[i][i] = 1;
    for (const j of nb[i]) m[i][j] -= alpha / (k + 1);
    m[i][n + i] = 1;
  }
  for (let c = 0; c < n; c += 1) {
    let p = c;
    for (let r = c + 1; r < n; r += 1) if (Math.abs(m[r][c]) > Math.abs(m[p][c])) p = r;
    [m[c], m[p]] = [m[p], m[c]];
    const pivot = m[c][c];
    for (let j = 0; j < 2 * n; j += 1) m[c][j] /= pivot;
    for (let r = 0; r < n; r += 1) {
      if (r === c) continue;
      const f = m[r][c];
      if (f === 0) continue;
      for (let j = 0; j < 2 * n; j += 1) m[r][j] -= f * m[c][j];
    }
  }
  return m.map((row) => row.slice(n));
}

/** A flock in one protocol ('C', 'D', 'Z') and condition ('intact', 'lost', 'stubborn'), stepped one step at a time. */
export function createFlock(seed, protocol, condition, params = PARAMS) {
  const P = params;
  const random = mulberry32(seed * 7919 + 1);
  const x = new Float64Array(P.n);
  const y = new Float64Array(P.n);
  const theta = new Float64Array(P.n);
  for (let i = 0; i < P.n; i += 1) {
    const r = P.radius * Math.sqrt(random());
    const phi = 2 * Math.PI * random();
    x[i] = r * Math.cos(phi);
    y[i] = r * Math.sin(phi);
    theta[i] = P.sd0 * normal(random);
  }
  const all = Array.from({ length: P.n }, (_, i) => i);
  const informed = choose(random, all, P.informed);
  const leader = informed[0];
  const lostSet = new Set(choose(random, all, P.lost));
  const stubbornSet = new Set(choose(random, all.filter((i) => !informed.includes(i)), P.stubborn));
  const noise = mulberry32(seed * 104729 + 2);

  const present = all.map((i) => condition !== 'lost' || !lostSet.has(i));
  const held = all.map((i) => condition === 'stubborn' && stubbornSet.has(i));
  for (let i = 0; i < P.n; i += 1) if (held[i]) theta[i] = 0;
  const ids = all.filter((i) => present[i]);
  const active = ids.filter((i) => !held[i]);
  const biased = new Set(protocol === 'C' ? [leader] : informed);
  const leaderHere = present[leader];

  let kernel = null;
  if (protocol === 'D') {
    const full = kernelMatrix(x, y, P.n, P.k, P.alpha);
    kernel = ids.map((i) => {
      const row = ids.map((j) => full[i][j]);
      const s = row.reduce((a, b) => a + b, 0);
      return row.map((v) => v / s);
    });
  }

  const tx = Math.cos(P.target);
  const ty = Math.sin(P.target);
  let t = 0;
  let turnTime = 0;

  function order() {
    let s = 0;
    for (const i of active) s += Math.sin(theta[i]);
    return s / active.length;
  }

  function step() {
    t += 1;
    const ux = ids.map((i) => Math.cos(theta[i]));
    const uy = ids.map((i) => Math.sin(theta[i]));
    const mx = new Float64Array(ids.length);
    const my = new Float64Array(ids.length);
    if (protocol === 'Z') {
      const nb = neighbours(x, y, ids, P.k);
      for (let a = 0; a < ids.length; a += 1) {
        for (const b of nb[a]) { mx[a] += ux[b]; my[a] += uy[b]; }
        mx[a] /= P.k + 1;
        my[a] /= P.k + 1;
      }
    } else if (protocol === 'D') {
      for (let a = 0; a < ids.length; a += 1) {
        const row = kernel[a];
        for (let b = 0; b < ids.length; b += 1) { mx[a] += row[b] * ux[b]; my[a] += row[b] * uy[b]; }
      }
    } else {
      const l = ids.indexOf(leader);
      for (let a = 0; a < ids.length; a += 1) {
        mx[a] = leaderHere ? ux[l] : ux[a];
        my[a] = leaderHere ? uy[l] : uy[a];
      }
    }
    for (let a = 0; a < ids.length; a += 1) {
      const i = ids[a];
      const z = normal(noise);
      if (held[i]) { theta[i] = 0; continue; }
      const bx = biased.has(i) ? P.bias * tx : 0;
      const by = biased.has(i) ? P.bias * ty : 0;
      theta[i] = Math.atan2(my[a] + by, mx[a] + bx) + P.sd * z;
    }
    for (const i of ids) {
      x[i] += P.speed * Math.cos(theta[i]);
      y[i] += P.speed * Math.sin(theta[i]);
    }
    if (!turnTime && order() >= P.threshold) turnTime = t;
    return turnTime;
  }

  return {
    x, y, theta, ids, leader, informed, held, present,
    get t() { return t; },
    get turnTime() { return turnTime; },
    order,
    step,
  };
}

/** One run to the registered end: the turn time, or 0 if the flock never turns within the step limit. */
export function runFlock(seed, protocol, condition, params = PARAMS) {
  const flock = createFlock(seed, protocol, condition, params);
  for (let s = 0; s < params.steps; s += 1) if (flock.step()) return flock.turnTime;
  return 0;
}
