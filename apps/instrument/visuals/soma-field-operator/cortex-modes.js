// cortex-modes.js: the working model's field on the folded cortex in its own 200 lowest modes, on the CPU (ISS-180,
// step 4c'; registered in commit 3fab4015 after the patch-space version failed W9). Step 2's linear corticothalamic
// field exactly as books/T-Theory/neuroscience/sheet_fold.py writes it in modes: each mode a delay equation with its
// own eigenvalue, RK4 at 0.5 ms, white noise per mode into the relay (seeded). The EEG from the electrode's weights at
// fs; the field at every vertex rebuilt from the modes (int8, a scale per mode: display only) `frames` times a
// simulated second. Data: public/anatomy/cortex-modes.json and .bin (modes_export.py, the MNI notice with them).

export async function loadModes(base = '') {
  const meta = await (await fetch(`${base}anatomy/cortex-modes.json`)).json();
  const bin = await (await fetch(`${base}anatomy/cortex-modes.bin`)).arrayBuffer();
  const view = (l) => l.type === 'f32' ? new Float32Array(bin, l.offset, l.length) : new Int8Array(bin, l.offset, l.length);
  const arr = Object.fromEntries(Object.entries(meta.layout).map(([k, l]) => [k, view(l)]));
  return { meta, arr };
}

// a seeded generator (mulberry32) and standard normals by Box-Muller
function normals(seed) {
  let s = seed >>> 0, spare = null;
  const u = () => { s = (s + 0x6D2B79F5) >>> 0; let t = s; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  return () => {
    if (spare !== null) { const v = spare; spare = null; return v; }
    const r = Math.sqrt(-2 * Math.log(u() + 1e-300)), a = 2 * Math.PI * u();
    spare = r * Math.sin(a);
    return r * Math.cos(a);
  };
}

export function createModes(modes, { seed = 1 } = {}) {
  const { meta, arr } = modes;
  const K = meta.modes, n = meta.vertices, dt = meta.dt, D = meta.delaySteps, R = D + 2;
  const every = Math.round(1 / (meta.fs * dt));
  const lam = Float64Array.from(arr.lambda), w = Float64Array.from(arr.weights), scale = arr.scale, q = arr.modes;
  const g = meta.gains, a = meta.alpha, b = meta.beta, ab = a * b, apb = a + b, G = meta.gamma, G2 = G * G, re2 = meta.re ** 2;
  let y, histE, histS, k, gauss;
  const kk = [0, 1, 2, 3].map(() => new Float64Array(8 * K)), tmp = new Float64Array(8 * K), noise = new Float64Array(K);
  const field = new Float32Array(n), coef = new Float32Array(K);

  function reset() {
    y = new Float64Array(8 * K); histE = new Float64Array(R * K); histS = new Float64Array(R * K); k = 0; gauss = normals(seed);
  }
  reset();

  // f(y) for the four stages; de, ds the delayed cortex and relay, interpolated as sheet_fold.py does
  function deriv(src, out, slotA, slotB, mix) {
    for (let m = 0; m < K; m++) {
      const pe = src[m], pe1 = src[K + m], u = src[2 * K + m], u1 = src[3 * K + m];
      const s = src[4 * K + m], s1 = src[5 * K + m], r = src[6 * K + m], r1 = src[7 * K + m];
      const de = (1 - mix) * histE[slotA + m] + mix * histE[slotB + m];
      const ds = (1 - mix) * histS[slotA + m] + mix * histS[slotB + m];
      out[m] = pe1;
      out[K + m] = G2 * (u - pe - re2 * lam[m] * pe) - 2 * G * pe1;
      out[2 * K + m] = u1;
      out[3 * K + m] = ab * (g.ee * pe + g.ei * u + g.es * ds - u) - apb * u1;
      out[4 * K + m] = s1;
      out[5 * K + m] = ab * (g.se * de + g.sr * r + g.sn * noise[m] - s) - apb * s1;
      out[6 * K + m] = r1;
      out[7 * K + m] = ab * (g.re * de + g.rs * s - r) - apb * r1;
    }
  }

  function step() {
    const A = ((k - D) % R + R) % R * K, B = ((k - D + 1) % R + R) % R * K;
    for (let m = 0; m < K; m++) noise[m] = gauss() / Math.sqrt(dt);
    deriv(y, kk[0], A, B, 0);
    for (let i = 0; i < 8 * K; i++) tmp[i] = y[i] + dt / 2 * kk[0][i];
    deriv(tmp, kk[1], A, B, 0.5);
    for (let i = 0; i < 8 * K; i++) tmp[i] = y[i] + dt / 2 * kk[1][i];
    deriv(tmp, kk[2], A, B, 0.5);
    for (let i = 0; i < 8 * K; i++) tmp[i] = y[i] + dt * kk[2][i];
    deriv(tmp, kk[3], A, B, 1);
    for (let i = 0; i < 8 * K; i++) y[i] += dt / 6 * (kk[0][i] + 2 * kk[1][i] + 2 * kk[2][i] + kk[3][i]);
    const W = ((k + 1) % R) * K;
    for (let m = 0; m < K; m++) { histE[W + m] = y[m]; histS[W + m] = y[4 * K + m]; }
  }

  // the field at every vertex from the modes' amplitudes (phi_e)
  function rebuild() {
    for (let m = 0; m < K; m++) coef[m] = y[m] * scale[m];
    for (let v = 0, o = 0; v < n; v++, o += K) {
      let s = 0;
      for (let m = 0; m < K; m++) s += coef[m] * q[o + m];
      field[v] = s;
    }
    return field;
  }

  // run `seconds` of simulated time; the EEG if asked; the field rebuilt `frames` times a simulated second
  function run(seconds, { record = false, frames = 60 } = {}) {
    const steps = Math.round(seconds / dt), per = Math.round(1 / (frames * dt));
    const eeg = record ? new Float64Array(Math.floor(steps / every)) : null;
    const t0 = performance.now();
    for (let s = 0; s < steps; s++) {
      step();
      if (record && k % every === 0 && k / every < eeg.length) {
        let v = 0;
        for (let m = 0; m < K; m++) v += w[m] * y[m];
        eeg[k / every] = v;
      }
      if (frames && k % per === 0) rebuild();
      k++;
    }
    return { wallMs: performance.now() - t0, eeg };
  }

  return { n, K, dt, every, reset, run, field };
}
