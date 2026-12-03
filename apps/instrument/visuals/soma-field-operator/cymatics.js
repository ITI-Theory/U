// cymatics.js: CYMATICS (cymatics.html; ISS-127, the chats' heartbeat-poke thread: "heat maps, the Gestalt body
// scan, cymatics"). Chladni's figures on a square plate. The plate's modes in Rayleigh's classic approximation,
//   ψ_nm(x, y) = cos(nπx) cos(mπy) ± cos(mπx) cos(nπy),   f_nm = f₀ (n² + m²) / 2,
// driven at a frequency f: each mode answers with a resonance's weight 1 / (1 + ((f - f_nm) / γ)²), γ a few per cent
// of f. The sand: every grain is thrown about in proportion to how much the plate moves where it lies, so it random-
// walks off the antinodes and settles where the plate is still, the nodal lines (Chladni's mechanism). The standing
// waves are the oscillating form of the master equation, (∇² + k²)ψ = 0 with k² ∝ f. URL: cymatics.html[?f=0..1]
// LISTEN (3 Dec; H-AL said the plate reads the sound through an AnalyserNode, and it did not): the microphone's
// spectrum, its loudest pitch between the lowest and highest mode drives the plate, glided, so music plays the sand

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const F0 = 60;                // Hz: the lowest mode pair's scale (ours: a 30 cm brass-like plate's order)
const G = 140;                // the amplitude grid
const N = 14000;              // grains
const MODES = [];
for (let n = 0; n <= 8; n++) for (let m = n + 1; m <= 9; m++) MODES.push({ n, m, s: (n + m) % 2 ? -1 : 1, f: F0 * (n * n + m * m) / 2 });
MODES.sort((a, b) => a.f - b.f);
const FMIN = MODES[0].f * 0.8, FMAX = MODES.at(-1).f * 1.05;
const freqOf = u => FMIN * (FMAX / FMIN) ** u;        // the slider is logarithmic, as pitch is
const uOf = f => Math.log(f / FMIN) / Math.log(FMAX / FMIN);

const mode = (md, x, y) => Math.cos(md.n * Math.PI * x) * Math.cos(md.m * Math.PI * y) + md.s * Math.cos(md.m * Math.PI * x) * Math.cos(md.n * Math.PI * y);
const amp = new Float32Array(G * G);
let maxAmp = 1, weights = [];
function setFrequency(f) {
  const gamma = 0.025 * f;
  weights = MODES.map(md => 1 / (1 + ((f - md.f) / gamma) ** 2));
  maxAmp = 1e-9;
  for (let j = 0; j < G; j++) for (let i = 0; i < G; i++) {
    const x = (i + 0.5) / G, y = (j + 0.5) / G;
    let a = 0;
    for (let k = 0; k < MODES.length; k++) if (weights[k] > 0.02) a += weights[k] * mode(MODES[k], x, y);
    amp[j * G + i] = a;
    maxAmp = Math.max(maxAmp, Math.abs(a));
  }
}
const ampAt = (x, y) => amp[Math.min(G - 1, Math.max(0, Math.floor(y * G))) * G + Math.min(G - 1, Math.max(0, Math.floor(x * G)))];

const gx = new Float32Array(N), gy = new Float32Array(N);
function freshSand() { for (let i = 0; i < N; i++) { gx[i] = Math.random(); gy[i] = Math.random(); } }
const gauss = () => Math.sqrt(-2 * Math.log(Math.random() + 1e-12)) * Math.cos(2 * Math.PI * Math.random());

const state = { u: Number(params.get('f') ?? 0.2), sweep: false, field: false, sound: false, listen: false };
const canvas = $('cy-plate'), ctx = canvas.getContext('2d');
const W = canvas.width;
let audio = null;
function sound(on) {
  if (on && !audio) {
    const ac = new AudioContext(), osc = ac.createOscillator(), gain = ac.createGain();
    gain.gain.value = 0;   // a gentle start, never a sudden loud onset
    osc.connect(gain).connect(ac.destination); osc.start();
    gain.gain.linearRampToValueAtTime(0.04, ac.currentTime + 0.6);
    audio = { ac, osc, gain };
  } else if (!on && audio) {
    audio.gain.gain.linearRampToValueAtTime(0, audio.ac.currentTime + 0.3);
    const a = audio; audio = null; setTimeout(() => a.ac.close(), 400);
  }
}

let ear = null, heard = 0;
async function listen(on) {
  if (!on) { ear?.stream.getTracks().forEach(t => t.stop()); ear?.ac.close(); ear = null; heard = 0; return; }
  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } });
    const ac = new AudioContext(), an = ac.createAnalyser();
    an.fftSize = 8192;              // about 6 Hz a bin: the modes lie 30 Hz and more apart
    an.smoothingTimeConstant = 0.5;
    ac.createMediaStreamSource(stream).connect(an);
    ear = { stream, ac, an, data: new Float32Array(an.frequencyBinCount) };
  } catch (e) {
    state.listen = false; $('cy-listen').classList.add('off'); $('cy-listen').textContent = `LISTEN (${e.name})`;
  }
}
// the loudest pitch in the plate's range, if it stands out of the room's hum (dB over the band's mean), else 0
function hear() {
  ear.an.getFloatFrequencyData(ear.data);
  const hz = ear.ac.sampleRate / ear.an.fftSize, lo = Math.ceil(FMIN / hz), hi = Math.min(ear.data.length - 1, Math.floor(FMAX / hz));
  let best = lo, sum = 0;
  for (let i = lo; i <= hi; i++) { sum += ear.data[i]; if (ear.data[i] > ear.data[best]) best = i; }
  return ear.data[best] > -75 && ear.data[best] - sum / (hi - lo + 1) > 18 ? best * hz : 0;
}

let lastU = -1, resonant = null, settled = 0;
function frame() {
  if (state.sweep) { state.u = (state.u + 0.0006) % 1; $('cy-f').value = state.u; }
  if (state.listen && ear) {
    heard = hear();
    // glided, and the plate recomputed only for a step worth a new figure
    if (heard) { const u = state.u + (uOf(heard) - state.u) * 0.2; if (Math.abs(u - state.u) > 0.002) { state.u = u; $('cy-f').value = u; } }
  }
  if (Math.abs(state.u - lastU) > 1e-6) {
    lastU = state.u; setFrequency(freqOf(state.u));
    const k = weights.indexOf(Math.max(...weights)); resonant = weights[k] > 0.5 ? MODES[k] : null;
  }
  const f = freqOf(state.u);
  if (audio) audio.osc.frequency.setTargetAtTime(f, audio.ac.currentTime, 0.05);
  // the sand: thrown about in proportion to the plate's motion where it lies (two steps a frame)
  const kick = 0.03 / maxAmp;
  for (let step = 0; step < 2; step++) for (let i = 0; i < N; i++) {
    const a = Math.abs(ampAt(gx[i], gy[i])) * kick;
    let x = gx[i] + gauss() * a, y = gy[i] + gauss() * a;
    if (x < 0) x = -x; if (x > 1) x = 2 - x; if (y < 0) y = -y; if (y > 1) y = 2 - y;
    gx[i] = x; gy[i] = y;
  }
  // the plate
  ctx.fillStyle = '#16120c'; ctx.fillRect(0, 0, W, W);
  if (state.field) {
    const img = ctx.createImageData(G, G);
    for (let p = 0; p < G * G; p++) { const v = amp[p] / maxAmp; img.data[p * 4] = v > 0 ? 255 * v : 0; img.data[p * 4 + 1] = 40; img.data[p * 4 + 2] = v < 0 ? -255 * v : 0; img.data[p * 4 + 3] = 150; }
    const tmp = new OffscreenCanvas(G, G); tmp.getContext('2d').putImageData(img, 0, 0);
    ctx.imageSmoothingEnabled = true; ctx.drawImage(tmp, 0, 0, W, W);
  }
  ctx.fillStyle = 'rgba(240,226,190,0.85)';
  for (let i = 0; i < N; i++) ctx.fillRect(gx[i] * W, gy[i] * W, 1.4, 1.4);
  // how settled: the grains' mean motion against the plate's mean motion
  let sg = 0; for (let i = 0; i < N; i += 7) sg += Math.abs(ampAt(gx[i], gy[i])); sg /= Math.ceil(N / 7);
  let sp = 0; for (let p = 0; p < G * G; p += 3) sp += Math.abs(amp[p]); sp /= Math.ceil(G * G / 3);
  settled = sp > 0 ? sg / sp : 1;  // the plate still (the first frames): nothing settled yet, not 0/0
  $('cy-f-v').textContent = `${f.toFixed(0)} Hz`;
  $('cy-hud').textContent = [state.listen ? (heard ? `LISTENING: THE ROOM AT ${heard.toFixed(0)} Hz` : 'LISTENING: NO PITCH IN THE PLATE\'S RANGE') : '', `DRIVEN AT ${f.toFixed(1)} Hz`,
    resonant ? `RESONANCE: MODE (${resonant.n}, ${resonant.m}) AT ${resonant.f.toFixed(0)} Hz` : 'BETWEEN RESONANCES: SEVERAL MODES, WEAKLY',
    `THE SAND ON STILL LINES: ${((1 - Math.min(1, settled)) * 100).toFixed(0)}%`,
    `${N.toLocaleString()} GRAINS · ${MODES.length} MODES UP TO ${MODES.at(-1).f.toFixed(0)} Hz`].filter(Boolean).join('\n');
  requestAnimationFrame(frame);
}

$('cy-f').value = state.u;
$('cy-f').oninput = e => { state.u = Number(e.target.value); state.sweep = false; $('cy-sweep').classList.add('off'); };
$('cy-sweep').onclick = () => { state.sweep = !state.sweep; $('cy-sweep').classList.toggle('off', !state.sweep); };
$('cy-next').onclick = () => {
  const f = freqOf(state.u), next = MODES.find(md => md.f > f * 1.02) ?? MODES[0];
  state.u = uOf(next.f); $('cy-f').value = state.u; state.sweep = false; $('cy-sweep').classList.add('off');
};
$('cy-field').onclick = () => { state.field = !state.field; $('cy-field').classList.toggle('off', !state.field); };
$('cy-sound').onclick = () => { state.sound = !state.sound; $('cy-sound').classList.toggle('off', !state.sound); sound(state.sound); };
$('cy-listen').onclick = () => {
  state.listen = !state.listen; $('cy-listen').classList.toggle('off', !state.listen);
  // the plate's own tone would be heard and followed: SOUND off while listening; the sweep gives way
  if (state.listen) { state.sweep = false; $('cy-sweep').classList.add('off'); if (state.sound) $('cy-sound').click(); }
  listen(state.listen);
};
$('cy-reset').onclick = freshSand;
freshSand();
requestAnimationFrame(frame);
window.cymatics = {
  get settled() { return settled; }, get heard() { return heard; }, get listening() { return Boolean(ear); }, get resonant() { return resonant && { n: resonant.n, m: resonant.m, f: resonant.f }; },
  tune(n, m) { const md = MODES.find(x => x.n === n && x.m === m); state.u = uOf(md.f); $('cy-f').value = state.u; freshSand(); },
  modes: MODES.length,
};
