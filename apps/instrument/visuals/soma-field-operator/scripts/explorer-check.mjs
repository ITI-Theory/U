// explorer-check.mjs: checks the mind explorer's two simulations (explorer.js, ISS-052)
// tell the story the tour tells, many times over with fresh noise:
//   1. calm (Phi 0.1): a state in FREEZE stays in FREEZE, and a weak poke rolls back;
//   2. hot with a resource (Phi 0.8 network, 0.65 landscape, RESOURCE on), then cool
//      with the resource still on: the state ends in SAFE;
//   3. the resource alone, while calm, does not free the state;
//   4. without the resource, heat and cooling move the state, but not reliably to SAFE;
//   5. the dyad: calm in step, hot drifting, hot with the resource attuned, faster repair;
//   6. The Tensor's knobs: mask, coupling and depth act as the paper says;
//   7. FLY into the Mandelbulb: every dive finds the surface, and the camera stays outside
//      it (as the shader sees it, detail growing with depth) all the way to zoom x40,000.
// Usage: node scripts/explorer-check.mjs [runs]. Exit 1 if a rate is below its bound.

import { simulation as sim } from '../explorer.js';
import { createScorePlayer, viewerField, presetParams, viewerTransform, viewerStep } from '../score.js';
import { diveMath } from '../flight3d.js';
import { parseHeartRate, hrvFromRR } from '../heart.js';
import { readFileSync } from 'node:fs';
import { midiMessages, createMidiOut, MIDI_CC, BAND_CC, CHORD_NOTE } from '../midi-out.js';
import { midiControl } from '../midi-in.js';
import { midiBeat } from '../beat.js';
// THE BEAT from MIDI: eight bars' worth of clock at 128 BPM from START, then a kick drum's note and a stray one
const midiBeatRun = (() => {
  const s = { ticks: 0, lastTick: 0, bpm: 0 }, tick = 60000 / 128 / 24;
  let kicks = 0, t = 0;
  midiBeat([0xfa], 0, s);
  for (let i = 0; i < 24 * 8; i++) { t += tick; if (midiBeat([0xf8], t, s).kick) kicks++; }
  return { kicks, bpm: s.bpm, drum: midiBeat([0x99, 36, 100], t, s)?.kick === true, stray: midiBeat([0x90, 36, 100], t, s) === null && midiBeat([0xb0, 7, 64], t, s) === null };
})();
import { createUreterModel } from '../ureter-model.js';
import { stereoDepth, stereoDepthSetting, setStereoDepth, setClientSafe, CLIENT_MAX_DEPTH } from '../stereo-depth.js';
import { createSomaLoop } from '../somaloop.js';
import { BARRIERS, transmission, exponent } from '../barrier.js';
import { greenProfiles } from '../questions.js';
import { createThread, topicOf } from '../mother-thread.js';
import { PATHS, wayWeight } from '../minigolf3d.js';

// the River Film score, parsed by hand from its keyframes (no YAML parser in the check)
const scoreText = readFileSync(new URL('../../../../../registry/scores/river-film.yaml', import.meta.url), 'utf8');
const keyframes = [...scoreText.matchAll(/^- \[([\d.]+), \[([^\]]+)\]\]/gm)].map(m => [Number(m[1]), m[2].split(',').map(Number)]);
const thresholds = [...scoreText.matchAll(/^- \{id: (T\d), t: ([\d.]+)/gm)].map(m => ({ id: m[1], t: Number(m[2]) }));
const river = { minutes: 90, keyframes, thresholds, defaults: { kappa_d: 0.7 } };
// seconds from story-time start until the player passes `until`, under a heart signal
function scoreRun({ start, until, kr, bpm, hdot }) {
  const p = createScorePlayer(river, { kappaV: 3, start });
  let s = 0;
  while (p.t < until && s < 4000) { p.step(0.1, { kr, bpm, hdot }); s += 0.1; }
  return { s, held: p.holding !== null };
}

// the twin view's viewer presets (score.js): a mid-film moment, seen by different viewers
const midFilm = { S: 0.5, F: 0.4, C: 0.3, A: 0.35, G: 0.2, L: 0.6, PV: 0.25 };
const seen = (conditions, baseline = {}) => viewerTransform(midFilm, presetParams({ conditions, baseline }));
const asdSeen = seen({ asd: 1 });
// seconds for a viewer to come within 0.05 of a step in fear (0.2 to 0.8)
function lagTime(cptsd) {
  const p = presetParams({ conditions: { cptsd } });
  let state = viewerStep({ F: 0.2 }, p, null, 0, 0.1);
  let t = 0;
  while (Math.abs(state.F - 0.8) > 0.05 && t < 200) { t += 0.1; state = viewerStep({ F: 0.8 }, p, state, t, 0.1); }
  return t;
}
function jitter(adhd) {
  const p = presetParams({ conditions: { adhd } });
  let state = null, worst = 0;
  for (let t = 0; t < 30; t += 0.1) { state = viewerStep({ S: 0.5 }, p, state, t, 0.1); if (t > 5) worst = Math.max(worst, Math.abs(state.S - 0.5)); }
  return worst;
}

const runs = Number(process.argv[2] ?? 100);
const DT = 1 / 60;

function network(steps) {
  const x = Float32Array.from(sim.PATTERNS[2]);
  let w = [0, 0, 1];
  for (const [phi, resource, seconds] of steps) {
    for (let t = 0; t < seconds; t += DT) for (let s = 0; s < 3; s++) w = sim.memoryStep(x, phi, resource, DT / 3);
  }
  return sim.MEMORY_NAMES[w.indexOf(Math.max(...w))];
}

function landscape(steps, kick = 0) {
  const p = { x: sim.WELLS[2][0] * 0.95, y: sim.WELLS[2][1] * 0.95 };
  if (kick) {
    const a = Math.random() * 2 * Math.PI;
    p.x += Math.cos(a) * 0.6 * kick;
    p.y += Math.sin(a) * 0.6 * kick;
  }
  for (const [phi, resource, seconds] of steps) for (let t = 0; t < seconds; t += DT) sim.landscapeStep(p, phi, resource, DT);
  const d = sim.WELLS.map(([a, b]) => Math.hypot(p.x - a, p.y - b));
  return sim.MEMORY_NAMES[d.indexOf(Math.min(...d))];
}

// the dyad: mean sync r over the last 6 s, and the time to repair after a rupture
function dyad(steps, kick = false) {
  const s = { a: 0, b: 0.3 + (kick ? Math.PI : 0) };
  let sum = 0, n = 0, t = 0, total = steps.reduce((acc, step) => acc + step[2], 0), repaired = null;
  for (const [phi, resource, seconds] of steps) {
    for (let k = 0; k < seconds; k += DT, t += DT) {
      const r = sim.dyadStep(s, phi, resource, DT);
      if (t > total - 6) { sum += r; n++; }
      if (kick && repaired === null && r > 0.95) repaired = t;
    }
  }
  return { r: sum / n, repaired: repaired ?? Infinity };
}
const mean = (fn, key) => { let s = 0; for (let i = 0; i < runs; i++) s += fn()[key]; return s / runs; };
// median: a repair time can be Infinity when a run never re-syncs in the window
const median = (fn, key) => { const v = Array.from({ length: runs }, () => fn()[key]).sort((x, y) => x - y); return v[Math.floor(v.length / 2)]; };

function rate(fn, want) {
  let hits = 0;
  for (let i = 0; i < runs; i++) if (fn() === want) hits++;
  return hits / runs;
}

// FLY: follow dives as flight3d.js does (back along the line of sight, at the dive's
// detail); the smallest clearance DE(camera) / distance on the way must stay positive
function dives(n) {
  const rand = diveMath.seeded(23);
  let found = 0, worst = Infinity;
  for (let i = 0; i < n; i++) {
    const d0 = diveMath.newDive(rand, (i % 5) / 4, i * 7.3);
    if (!d0) continue;
    found++;
    const { p, v, power, morph } = d0;
    for (let d = d0.d; d > diveMath.DIVE_END; d *= 0.85) {
      const c = [0, 1, 2].map(k => p[k] - d * v[k]);
      worst = Math.min(worst, diveMath.bulbDE(...c, power, morph, diveMath.iters()) / d);
    }
  }
  return { found: found / n, worst };
}
const diveRun = dives(24);
// HRV from synthetic beats: 70 bpm with a breathing rhythm (respiratory sinus arrhythmia)
// at 15 a minute, then a calm slow rhythm at 6 a minute, then irregular beats
function beats(seconds, f, amp, jitter = 0, seed = 1) {
  const rnd = diveMath.seeded(seed);
  const out = [];
  for (let t = 0; t < seconds;) {
    const rr = 60 / 70 + amp * Math.sin(2 * Math.PI * f * t) + jitter * (rnd() - 0.5);
    out.push(rr);
    t += rr;
  }
  return out;
}
const hrvBreath = hrvFromRR(beats(90, 0.25, 0.05));
const hrvCalm = hrvFromRR(beats(90, 0.1, 0.08));
const hrvNoise = hrvFromRR(beats(90, 0.25, 0, 0.12, 7));
// The strap's Heart Rate Measurement (GATT 0x2A37): an 8-bit rate; a 16-bit rate with
// energy expended and two RR intervals (1/1024 s)
const hr8 = parseHeartRate(new DataView(new Uint8Array([0x00, 72]).buffer));
const hr16 = parseHeartRate(new DataView(new Uint8Array([0x19, 0x2c, 0x01, 0x10, 0x00, 0x00, 0x04, 0x00, 0x02]).buffer));

// The Tensor's knobs at the fear peak (t = 0.5): the modes as the player renders them
const river2 = { ...river, coupling: [{ from: 'F', to: 'A', weight: 0.4 }, { from: 'A', to: 'G', weight: 0.3 }, { from: 'L', to: 'PV', weight: -0.6 }, { from: 'PV', to: 'L', weight: -0.6 }] };
const knob = opts => createScorePlayer(river2, { start: 0.5, ...opts }).modes();
const holdTime = kappaD => {
  const p = createScorePlayer(river, { kappaV: 3, start: 0.515, kappaD });
  let s = 0, wasHeld = 0;
  while (p.t < 0.53 && s < 400) { p.step(0.1, { kr: 0 }); s += 0.1; if (p.holding) wasHeld += 0.1; }
  return wasHeld;
};

// MIDI OUT (ISS-073): the frame's messages, and one window of two sending (the lease)
const half = { S: 0.5, F: 0.5, C: 0.5, A: 0.5, G: 0.5, L: 0.5, PV: 0.5 };
const midiLast = {};
const midiFirst = midiMessages({ modes: half, bpm: 100, t: 0, phase: 0, crossed: -1 }, midiLast);
const midiAgain = midiMessages({ modes: half, bpm: 100, t: 0, phase: 0, crossed: 1 }, midiLast);
const ch1 = list => list.filter(m => (m[0] & 0x0f) === 0);
const band = midiFirst.filter(m => (m[0] & 0x0f) === 1);
// the band (ISS-115): tension 0.5*0.5 + 0.3*0.5 + 0.2*0.5 = 0.5 -> CC 33 = 64, the chord pad 60 + 3
const bandOk = band.some(m => m[0] === 0xb1 && m[1] === BAND_CC.tension && m[2] === 64) && band.some(m => m[0] === 0x91 && m[1] === CHORD_NOTE + 3);
const midiFirstOk = bandOk && ch1(midiFirst).length === 10 && ch1(midiFirst).filter(m => m[0] === 0xb0 && m[2] === 64).length === 8
  && midiFirst.some(m => m[1] === MIDI_CC.T && m[2] === 0) && midiFirst.some(m => m[0] === 0x90 && m[1] === 36);
const midiAgainOk = ch1(midiAgain).length === 1 && ch1(midiAgain)[0][0] === 0x90 && ch1(midiAgain)[0][1] === 49;
const shim = new Map([['soma-midi-out', 'loopMIDI']]);
globalThis.localStorage = { getItem: k => shim.get(k) ?? null, setItem: (k, v) => shim.set(k, String(v)) };
const sent = [];
const access = async () => ({ outputs: new Map([['x', { name: 'loopMIDI Port', send: m => sent.push(m) }]]) });
const winA = createMidiOut({ requestAccess: access, id: 'a' });
const winB = createMidiOut({ requestAccess: access, id: 'b' });
winA.send({ modes: half }); winB.send({ modes: half });
await winA.ready; await winB.ready;
const fromA = ch1(winA.send({ modes: half })).length;
const fromB = ch1(winB.send({ modes: half })).length;
delete globalThis.localStorage;

// PAST (memory kernel and the defence cascade): from FIGHT, calm, 15 s, how often recall ends in FREEZE
const pastRun = withPast => {
  const x = Float32Array.from(sim.PATTERNS[1]);
  const past = withPast ? { trace: Float32Array.from(x) } : null;
  let w = [0, 1, 0];
  for (let s = 0; s < 150; s++) w = sim.memoryStep(x, 0.1, false, 0.1, past);
  return w.indexOf(Math.max(...w)) === 2;
};
const pastRate = withPast => { let n = 0; for (let k = 0; k < 40; k++) n += pastRun(withPast) ? 1 : 0; return n / 40; };

// MUSIC as forcing: from FREEZE at Phi 0.4, how often the state reaches SAFE within 60 s
const forcedRate = forced => {
  let n = 0;
  for (let r = 0; r < 100; r++) {
    const b = { x: sim.WELLS[2][0] * 0.95, y: sim.WELLS[2][1] * 0.95 };
    for (let t = 0; t < 60; t += 0.05) {
      sim.landscapeStep(b, 0.4, false, 0.05, forced ? { time: t } : null);
      if (Math.hypot(b.x - sim.WELLS[0][0], b.y - sim.WELLS[0][1]) < 0.45) { n += 1; break; }
    }
  }
  return n / 100;
};
const forcedWith = forcedRate(true);
const forcedWithout = forcedRate(false);

// THOUGHTS: avalanche sizes at sigma = 1 follow P(s) ~ s^-3/2 (log-binned slope over 2..128)
const avalancheSlope = (() => {
  const N = 20000, sizes = [];
  for (let i = 0; i < N; i++) sizes.push(sim.avalancheSize(1));
  const bins = [2, 4, 8, 16, 32, 64, 128];
  const pts = bins.slice(0, -1).map((b0, k) => [Math.log10(Math.sqrt(b0 * bins[k + 1])), Math.log10(sizes.filter(s => s >= b0 && s < bins[k + 1]).length / N / (bins[k + 1] - b0))]);
  const mx = pts.reduce((a, p) => a + p[0], 0) / pts.length, my = pts.reduce((a, p) => a + p[1], 0) / pts.length;
  return pts.reduce((a, p) => a + (p[0] - mx) * (p[1] - my), 0) / pts.reduce((a, p) => a + (p[0] - mx) ** 2, 0);
})();

// ONE BODY: the stone's pain and the head, 120 s, measured after the first 30 s
const loopRun = (cond, loop = true) => {
  const m = createUreterModel(), s = createSomaLoop();
  let breathAt = -1, sumPain = 0, sumPhi = 0;
  for (let t = 0; t < 120; t += 0.05) {
    m.step(0.05, loop ? { phi: s.phi, gain: s.bodyGain } : { phi: 0.5 });
    s.step(0.05, { pain: m.pain, ...cond });
    if (breathAt < 0 && s.breath > 0.5) breathAt = t;
    if (t > 30) { sumPain += m.pain; sumPhi += s.phi; }
  }
  return { breathAt, pain: sumPain / 1800, phi: sumPhi / 1800 };
};
const loopOpen = loopRun({}, false), loopNone = loopRun({}), loopCp = loopRun({ cp: 0.8 }), loopCa = loopRun({ ca: 0.8 });
const loopMindful = loopRun({ mindful: true });
// the stone alone: the tube swells and the spasms come in waves
const stoneRun = (() => { const m = createUreterModel(); let peaks = 0, prev = 0, up = false; for (let t = 0; t < 60; t += 0.05) { m.step(0.05, { phi: 0.5 }); if (m.spasm > prev) up = true; else if (up && prev > 0.2) { peaks++; up = false; } prev = m.spasm; } return { D: m.distension, peaks, above: m.radius(0.3), below: m.radius(0.8) }; })();
const stentRun = (() => {
  const m = createUreterModel();
  m.setStage(1);
  let signal = 0, pain = 0, reflux = 0, n = 0;
  for (let t = 0; t < 90; t += 0.05) {
    m.step(0.05, { phi: 0.5 });
    if (t > 10) { signal += m.stentSignal; pain += m.pain; reflux = Math.max(reflux, m.stentSignal); n++; }
  }
  return { signal: signal / n, pain: pain / n, reflux };
})();

// Durations follow the tour (registry/tours/mind-explorer.yaml): about 15 s per stop.
const checks = [
  // [name, rate, lowest allowed, highest allowed]
  ['network: calm keeps FREEZE', rate(() => network([[0.1, false, 20]]), 'freeze'), 0.99],
  ['network: calm with the resource still keeps FREEZE', rate(() => network([[0.1, true, 30]]), 'freeze'), 0.9],
  ['network: hot + resource, then cool: SAFE', rate(() => network([[0.8, true, 15], [0.1, true, 15]]), 'safe'), 0.95],
  ['network: hot, then cool, no resource: leaves FREEZE', rate(() => network([[0.8, false, 15], [0.1, false, 15]]), 'freeze'), 0, 0.5],
  ['network: hot, then cool, no resource: SAFE not certain', rate(() => network([[0.8, false, 15], [0.1, false, 15]]), 'safe'), 0, 0.8],
  ['landscape: calm keeps FREEZE', rate(() => landscape([[0.1, false, 20]]), 'freeze'), 0.99],
  ['landscape: calm with the resource still keeps FREEZE', rate(() => landscape([[0.1, true, 30]]), 'freeze'), 0.95],
  ['landscape: weak poke rolls back', rate(() => landscape([[0.1, false, 15]], 0.2), 'freeze'), 0.95],
  ['landscape: hot + resource, then cool: SAFE', rate(() => landscape([[0.65, true, 15], [0.1, true, 15]]), 'safe'), 0.95],
  ['landscape: hot, then cool, no resource: SAFE not certain', rate(() => landscape([[0.65, false, 15], [0.1, false, 15]]), 'safe'), 0, 0.6],
  ['dyad: calm, the two stay in step (mean sync r)', mean(() => dyad([[0.1, false, 20]]), 'r'), 0.9],
  ['dyad: hot, they drift apart (mean sync r)', mean(() => dyad([[0.7, false, 20]]), 'r'), 0, 0.8],
  ['dyad: hot with the resource, attuned again (mean sync r)', mean(() => dyad([[0.7, true, 20]]), 'r'), 0.9],
  ['dyad: after a rupture the resource repairs faster (median calm s / resource s >= 1.3)', median(() => dyad([[0.1, false, 12]], true), 'repaired') / median(() => dyad([[0.1, true, 12]], true), 'repaired') / 1.3, 1, Infinity],
  // The Tensor's somatic loop (score.js): a rising heart slows the film; at a threshold the
  // projection waits on a timer, the loop waits for the heart; a settled heart crosses
  ['score: projection crosses T1 on its timer, whatever the heart (s: 9 to reach, 11 held, 18 after)', scoreRun({ start: 0.515, until: 0.53, kr: 0, bpm: 110, hdot: 1 }).s, 35, 42],
  ['score: resonance with a racing, rising heart is still holding at T1 after 400 s', Number(scoreRun({ start: 0.515, until: 0.53, kr: 0.5, bpm: 120, hdot: 1 }).held), 1, 1],
  ['score: resonance with a settled heart crosses T1 (s)', scoreRun({ start: 0.515, until: 0.53, kr: 0.5, bpm: 72, hdot: -0.1 }).s, 2, 40],
  ['score: a rising heart slows the film (s for 0.02 of story, rising / steady >= 2)', scoreRun({ start: 0.2, until: 0.22, kr: 1, bpm: 90, hdot: 1 }).s / scoreRun({ start: 0.2, until: 0.22, kr: 1, bpm: 90, hdot: 0 }).s / 2, 1, Infinity],
  // The Tensor's knobs (score.js shape)
  ['knobs: masked modes are 0 (km=S,F)', Number(['C', 'A', 'G', 'L', 'PV'].every(id => knob({ mask: ['S', 'F'] })[id] === 0) && knob({ mask: ['S', 'F'] }).F > 0), 1, 1],
  ['knobs: more coupling, more awe from fear (A at kw 2 minus kw 0.5)', knob({ kappaW: 2 }).A - knob({ kappaW: 0.5 }).A, 0.2, 1],
  ['knobs: depth 0 is shallower than depth 1 (PV)', knob({ kappaD: 1 }).PV - knob({ kappaD: 0 }).PV, 0.1, 1],
  ['knobs: depth sets the hold at a threshold without the loop (s at kd 1 / kd 0 >= 2)', holdTime(1) / holdTime(0) / 2, 1, Infinity],
  // the twin view: viewer presets (score.js; P13's model operators, hypotheses, not diagnoses)
  ['viewer: the neutral viewer sees the film as it is', Number(Object.keys(midFilm).every(id => Math.abs(seen({})[id] - midFilm[id]) < 1e-12)), 1, 1],
  ['viewer: a baseline offset moves its mode only (C -0.2)', Number(Math.abs(seen({}, { C: [-0.2, -0.2] }).C - 0.1) < 1e-9 && seen({}, { C: [-0.2, -0.2] }).S === midFilm.S), 1, 1],
  ['viewer: C-PTSD, less safety and more fear (S down + F up)', (midFilm.S - seen({ cptsd: 1 }).S) + (seen({ cptsd: 1 }).F - midFilm.F), 0.45, 0.55],
  ['viewer: ASD, the two strongest modes stay, the others fade (modes up)', Object.keys(midFilm).filter(id => asdSeen[id] > midFilm[id]).length / 2, 1, 1],
  ['viewer: C-PTSD, slower back (s to follow a step in fear, cptsd 1 / cptsd 0 >= 5)', lagTime(1) / lagTime(0) / 5, 1, Infinity],
  ['viewer: ADHD, noise (largest jitter, adhd 1 > 0.1, adhd 0 = 0)', Number(jitter(1) > 0.1 && jitter(0) < 1e-9), 1, 1],
  // the chest strap's packets (heart.js)
  ['strap: 8-bit rate decoded (72 bpm)', Number(hr8.bpm === 72 && hr8.rr.length === 0), 1, 1],
  ['strap: 16-bit rate, energy skipped, RR intervals decoded (300 bpm; 1.0 s, 0.5 s)', Number(hr16.bpm === 300 && hr16.rr.length === 2 && hr16.rr[0] === 1 && hr16.rr[1] === 0.5), 1, 1],
  // heart-rate variability (heart.js hrvFromRR) and the viewer's safety (score.js)
  ['hrv: breathing at 15/min found from the heart rhythm (breaths/min)', hrvBreath.breath, 14, 16],
  ['hrv: a slow calm rhythm (6/min) is coherent (> 0.5)', hrvCalm.coherence, 0.5, 1],
  ['hrv: irregular beats are not coherent (< 0.3)', hrvNoise.coherence, 0, 0.3],
  ['hrv: calm coherent heart raises safety at the same rate (S with HRV - S without)', viewerField(75, 0, hrvCalm).S - viewerField(75, 0, { rmssd: 5, breath: 18, coherence: 0.05 }).S, 0.2, 1],
  // FLY into the Mandelbulb (flight3d.js)
  ['midi: a frame sends the seven modes, heart and time as CCs and the phase as a note', Number(midiFirstOk), 1, 1],
  ['midi: unchanged values are not resent; a crossed threshold plays its note', Number(midiAgainOk), 1, 1],
  ['midi: of two windows, only one sends (the lease)', Number(fromA === 7 && fromB === 0 && ch1(sent).length === 7 && winA.status.includes('loopMIDI')), 1, 1],
  ['barrier: transmission rises at every step down the scales (stone to electron)', Number(BARRIERS.every((b, k) => k === 0 || exponent(b) < exponent(BARRIERS[k - 1]))), 1, 1],
  ['barrier: the stone, the cell and the membrane never pass (T < 1e-300)', Number(BARRIERS.slice(0, 3).every(b => transmission(b) < 1e-300)), 1, 1],
  ['barrier: at the quantum gap an electron tunnels about one try in eight (T)', transmission(BARRIERS[5]), 0.08, 0.2],
  ['past: with the kernel and the cascade, calm FIGHT ends in FREEZE', pastRate(true), 0.9, 1],
  ['past: without them, calm FIGHT stays FIGHT (never FREEZE)', pastRate(false), 0, 0.05],
  ['music: the rhythm (mean zero) helps FREEZE out to SAFE at Phi 0.4 (with music, within 60 s)', forcedWith, 0.75, 1],
  ['music: and it is the rhythm that does it (with minus without, at least 20 points)', forcedWith - forcedWithout, 0.2, 1],
  ['midi in: CC 1 at full turns fear to 1, CC 9 at 0 sets velocity 0.1, notes and other CCs are ignored', Number(
    midiControl([0xb0, 1, 127])?.id === 'F' && midiControl([0xb0, 1, 127]).value === 1 && midiControl([0xb0, 9, 0]).value === 0.1
    && midiControl([0x90, 1, 127]) === null && midiControl([0xb0, 40, 64]) === null), 1, 1],
  ['the beat from MIDI: 192 clock ticks are 8 kicks, the tempo read as 128 BPM, a kick drum note kicks, other notes do not', Number(
    midiBeatRun.kicks === 8 && Math.abs(midiBeatRun.bpm - 128) < 0.5 && midiBeatRun.drum && midiBeatRun.stray), 1, 1],
  ['tunnel: at calm the FREEZE valley almost never lets go (P < 1%)', sim.tunnelTry({ x: sim.WELLS[2][0] * 0.95, y: sim.WELLS[2][1] * 0.95 }, 0.1, false, () => 1).p, 0, 0.01],
  ['tunnel: warming the field raises the chance (P at Phi 0.3 / P at Phi 0.1 > 5)', sim.tunnelTry({ x: sim.WELLS[2][0] * 0.95, y: sim.WELLS[2][1] * 0.95 }, 0.3, false, () => 1).p / sim.tunnelTry({ x: sim.WELLS[2][0] * 0.95, y: sim.WELLS[2][1] * 0.95 }, 0.1, false, () => 1).p, 5, Infinity],
  ['thoughts: avalanche sizes follow a power law with slope about -3/2 (-1.75 to -1.25)', avalancheSlope, -1.75, -1.25],
  ['stone: the tube above the stone swells (radius above / below > 1.5)', stoneRun.above / stoneRun.below, 1.5, Infinity],
  ['stone: the pain comes in waves (spasms in a minute: 6 to 30)', stoneRun.peaks, 6, 30],
  ['stent: mild signal persists while the stent is in (15% to 45%)', stentRun.signal, 0.15, 0.45],
  ['stent: reflux on voiding bumps the mild signal at least once', stentRun.reflux - stentRun.signal, 0.05, 0.5],
  ['stent: discomfort stays below the obstructing-stone pain', stentRun.pain / loopOpen.pain, 0, 0.75],
  ['one body: the limbic breath lowers the pain (with the loop / without < 0.85)', loopNone.pain / loopOpen.pain, 0, 0.85],
  ['one body: C-PTSD comes to the breath later (s, C-PTSD minus none > 3)', loopCp.breathAt - loopNone.breathAt, 3, Infinity],
  ['one body: C-PTSD and ADHD keep the field higher (mean Phi above none)', Number(loopCp.phi > loopNone.phi && loopCa.phi > loopNone.phi), 1, 1],
  ['mindful: the same pain heats the head less (mean Phi, mindful / not < 0.9)', loopMindful.phi / loopNone.phi, 0, 0.9],
  ['fly: every dive finds the surface', diveRun.found, 1],
  ['fly: the camera stays outside the fractal on every dive (min DE / distance > 0)', diveRun.worst, 1e-6, Infinity],
];
// gravity (ISS-046): GR's weak-field potential and the Green function of (nabla^2 + k^2)G = delta
// agree near the mass (both Newton's -1/r) and part near 1/k
{
  const near = greenProfiles(0.05), far = greenProfiles(2);
  checks.push(['gravity: GR and the Green function agree near the mass (relative gap at r = 0.05 r0)', Math.abs(near.gr - near.green) / Math.abs(near.newton), 0, 0.01]);
  checks.push(['gravity: they part near 1/k (relative gap at r = 2 r0)', Math.abs(far.gr - far.green) / Math.abs(far.newton), 0.3, 100]);
}
// MOTHER's wandering chat (ISS-083): turns, departures, a return that branches, the tree
{
  const mem = new Map();
  const th = createThread('t', { getItem: k => mem.get(k) ?? null, setItem: (k, v) => mem.set(k, v) });
  const a = th.add('How does the brain make a thought?', { levelLabel: 'Whole Brain' });
  const b = th.add('And the cortex, does it ring?');
  const c = th.add('Is dark energy the same field across the universe?');
  th.returnTo(a.turn.id);
  const d = th.add('What does music do to it?');
  const tree = th.tree();
  const ok = !a.departure && !b.departure && c.departure?.from === 'brain' && c.departure?.to === 'cosmos'
    && d.turn.parent === a.turn.id && d.departure?.to === 'music' && tree.length === 4
    && tree.filter(r => r.branch).length === 2 && Math.max(...tree.map(r => r.depth)) === 2
    && topicOf('What is this?', { levelLabel: 'Dyad' }) === 'view: Dyad'
    && createThread('t', { getItem: k => mem.get(k) ?? null, setItem: () => {} }).turns.length === 4;
  checks.push(['MOTHER thread: departures, a return that branches, the tree and its storage', ok ? 1 : 0, 1, 1]);
}
// THE MIND (ISS-052): the dive follows the landscape state; calm, the state stays in FREEZE (no
// burst); hot with the resource it crosses into another valley (a burst)
{
  const run = (phi, resource, steps) => {
    const state = { x: Math.cos(-Math.PI / 6) * 0.95, y: Math.sin(-Math.PI / 6) * 0.95, basin: 2 };
    let crossings = 0;
    for (let i = 0; i < steps; i++) if (sim.mindDrive(state, phi, resource, 0.05).crossed) crossings++;
    return crossings;
  };
  let calm = 0, hot = 0;
  for (let r = 0; r < 20; r++) { if (run(0, false, 400) === 0) calm++; if (run(0.9, true, 1200) > 0) hot++; }
  checks.push(['the mind: calm, no burst (the state stays in FREEZE)', calm / 20, 0.95, 1]);
  checks.push(['the mind: hot with the resource, the state crosses (a burst)', hot / 20, 0.8, 1]);
}
// THE VALLEYS (the author, 13 Dec: "fix freeze"): out of FREEZE, without the resource, heat opens a climb over the ridge;
// cold, the tunnel is likelier than the climb; warm, the climb is (the stronger baseline, AnnealJudge)
{
  const fromFreeze = (to, type) => PATHS.find(([a, b, t]) => a === 'FREEZE' && b === to && t === type)?.[3] ?? 0;
  const climb = phi => wayWeight('climb', fromFreeze('AWE', 'climb'), phi), tunnel = phi => wayWeight('tunnel', fromFreeze('AWE', 'tunnel'), phi);
  checks.push(['the valleys: cold, the climb out of FREEZE is shut (below the tunnel)', climb(0.1) < tunnel(0.1) ? 1 : 0, 1, 1]);
  checks.push(['the valleys: warm, heat climbs out of FREEZE more often than the tunnel', climb(0.8) > 2 * tunnel(0.8) ? 1 : 0, 1, 1]);
}
// CLIENT (ISS-052): with a client the stereo depth is capped, the slider's own setting kept
{
  setStereoDepth(2);
  setClientSafe(true);
  const capped = stereoDepth() <= CLIENT_MAX_DEPTH && stereoDepthSetting() === 2;
  setClientSafe(false);
  const free = stereoDepth() === 2;
  setStereoDepth(1);
  checks.push(['stereo: CLIENT caps the depth, the slider keeps its setting', capped && free ? 1 : 0, 1, 1]);
}
let failed = 0;
for (const [name, value, min, max = 1] of checks) {
  const ok = value >= min && value <= max;
  if (!ok) failed++;
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}: ${value <= 1 ? `${(value * 100).toFixed(0)}%` : value.toFixed(2)} of ${runs}`);
}
process.exit(failed ? 1 : 0);
