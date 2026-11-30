// bodymap.js: THE BODY MAP (bodymap.html; ISS-146, the author 30 Nov: "a personal body scan ... left ankle throbs,
// right leg is pins and needles, left arm I can't feel, my tummy is booming ... a body MAP"). From outside: click the
// body where something is felt, say what it is (bodymap-data.js's words), how much, and with what feeling; the map
// shows it as heat, each spot a source whose response falls off as the programme's kernel, pulsing at its own rhythm.
// Then GO INSIDE: the vessel flies there (the voyage), into what is inside (a tendon, a nerve, the gut), and launches a
// SOMABUOY that stays: the source of that poke, pinging at the sensation's rhythm. The buoys come back here as blips.
// Four looks (the RICE of it): THERMAL (a thermal camera's ironbow), NIGHT VISION (green phosphor), SONAR (a sweep
// from the heart, the buoys its contacts) and PLAIN.
// Private by design: the map is kept in this browser only (localStorage), never sent or saved anywhere else; EXAMPLE
// loads a made-up one. Interpretive: a picture of what is said, not a measurement, and nothing here diagnoses.

import { SENSATIONS, FEELINGS, INTENSITY, REGIONS, EXAMPLE, regionAt, sensationOf, bedFor, pingHz, heatAt, voyageHref } from './bodymap-data.js';

const $ = id => document.getElementById(id);
const KEY = 'usm-bodymap-v1', BUOYS = 'usm-somabuoys-v1';
const params = new URLSearchParams(location.search);
const load = (k, d) => { try { return JSON.parse(localStorage.getItem(k)) ?? d; } catch { return d; } };
const state = { spots: load(KEY, []), look: ['thermal', 'night', 'sonar', 'plain'].includes(params.get('look')) ? params.get('look') : 'thermal', selected: null, bpm: 64 };
if (params.get('example') === '1') state.spots = EXAMPLE.map(s => ({ ...s }));
const save = () => { if (params.get('example') !== '1') localStorage.setItem(KEY, JSON.stringify(state.spots)); };
const buoys = () => load(BUOYS, []);

// ---------------------------------------------------------------- the body, in the voyage's frame
const canvas = $('bm-view');
const g = canvas.getContext('2d');
let W = 0, H = 0, S = 1, OX = 0, OY = 0, DPR = 1;
function resize() {
  const dpr = Math.min(2, devicePixelRatio || 1);
  DPR = dpr;
  W = canvas.clientWidth; H = canvas.clientHeight;
  canvas.width = W * dpr; canvas.height = H * dpr;
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  S = Math.min(H / 1.95, W / 0.95);
  OX = W / 2; OY = H - 0.06 * S;
}
const toScreen = (x, y) => [OX + x * S, OY - y * S];
const toBody = (px, py) => [(px - OX) / S, (OY - py) / S];
function bodyPath() {
  const p = new Path2D();
  const [hx, hy] = toScreen(0, 1.66);
  p.ellipse(hx, hy, 0.085 * S, 0.11 * S, 0, 0, Math.PI * 2);
  const poly = pts => { pts.forEach(([x, y], i) => { const [a, b] = toScreen(x, y); if (i) p.lineTo(a, b); else p.moveTo(a, b); }); p.closePath(); };
  poly([[-0.04, 1.56], [0.04, 1.56], [0.05, 1.5], [0.19, 1.46], [0.22, 1.4], [0.27, 1.1], [0.31, 0.84], [0.3, 0.76], [0.25, 0.78], [0.23, 1.06], [0.2, 1.28],
    [0.16, 1.08], [0.17, 0.9], [0.14, 0.5], [0.13, 0.1], [0.17, 0.0], [0.06, 0.0], [0.06, 0.1], [0.03, 0.5], [0.01, 0.85], [-0.01, 0.85], [-0.03, 0.5], [-0.06, 0.1],
    [-0.06, 0.0], [-0.17, 0.0], [-0.13, 0.1], [-0.14, 0.5], [-0.17, 0.9], [-0.16, 1.08], [-0.2, 1.28], [-0.23, 1.06], [-0.25, 0.78], [-0.3, 0.76], [-0.31, 0.84],
    [-0.27, 1.1], [-0.22, 1.4], [-0.19, 1.46], [-0.05, 1.5]]);
  return p;
}

// ---------------------------------------------------------------- the looks
const IRONBOW = [[0, [0, 0, 10]], [0.2, [40, 0, 90]], [0.4, [150, 0, 120]], [0.6, [230, 60, 30]], [0.8, [255, 170, 0]], [1, [255, 255, 220]]];
const ramp = (stops, t) => {
  t = Math.max(0, Math.min(1, t));
  for (let i = 0; i < stops.length - 1; i++) {
    const [a, ca] = stops[i], [b, cb] = stops[i + 1];
    if (t <= b) { const k = (t - a) / (b - a); return ca.map((v, j) => v + (cb[j] - v) * k); }
  }
  return stops.at(-1)[1];
};
function pulse(s, t) {
  const hz = pingHz(s.sensation, state.bpm);
  if (s.sensation === 'tingling') return 0.6 + 0.4 * Math.random();
  if (s.sensation === 'sharp') return Math.random() < 0.02 ? 1 : 0.55;
  if (s.sensation === 'numb') return 0.35;
  return 0.65 + 0.35 * Math.pow(Math.max(0, Math.sin(t * Math.PI * 2 * hz)), s.sensation === 'throbbing' ? 6 : 1);
}
const GX = 90, GY = 180;
const field = new Float32Array(GX * GY);
const img = document.createElement('canvas');
img.width = GX; img.height = GY;
const ig = img.getContext('2d');
function drawHeat(t) {
  const live = state.spots.map(s => ({ ...s, intensity: s.intensity * pulse(s, t) }));
  const data = ig.createImageData(GX, GY);
  const x0 = -0.45, x1 = 0.45, y0 = -0.05, y1 = 1.85;
  for (let j = 0; j < GY; j++) for (let i = 0; i < GX; i++) {
    const x = x0 + (i / (GX - 1)) * (x1 - x0), y = y1 - (j / (GY - 1)) * (y1 - y0);
    const h = heatAt(live, x, y, { lambda: 0.08 }) * 1.4;
    field[j * GX + i] = h;
    // the body's own warmth, as a thermal camera sees anyone: the core and the head warmest, the hands and feet cooler
    const core = 0.16 * Math.exp(-(x * x) / 0.012 - ((y - 1.25) ** 2) / 0.12) + 0.08 * Math.exp(-(x * x) / 0.008 - ((y - 1.64) ** 2) / 0.01);
    const limbs = -0.08 * Math.max(0, Math.abs(x) - 0.18) / 0.12 - 0.08 * Math.max(0, 0.55 - y) / 0.55;
    let c;
    if (state.look === 'thermal') c = ramp(IRONBOW, 0.36 + core + limbs + h * 0.9);
    else if (state.look === 'night') { const v = 0.18 + h * 0.9 + (Math.random() - 0.5) * 0.08; c = [v * 60, Math.min(255, v * 255), v * 60]; }
    else c = [20 + h * 90, 60 + h * 180, 90 + h * 165];
    const o = 4 * (j * GX + i);
    data.data[o] = c[0]; data.data[o + 1] = c[1]; data.data[o + 2] = c[2]; data.data[o + 3] = 255;
  }
  ig.putImageData(data, 0, 0);
  const [ax, ay] = toScreen(x0, y1), [bx, by] = toScreen(x1, y0);
  g.save();
  g.clip(bodyPath());
  g.imageSmoothingEnabled = true;
  g.drawImage(img, ax, ay, bx - ax, by - ay);
  g.restore();
}
function drawSonar(t) {
  const [cx, cy] = toScreen(0.03, 1.27);
  const R = 1.4 * S;
  g.strokeStyle = 'rgba(86,240,162,.25)';
  for (let k = 1; k <= 5; k++) { g.beginPath(); g.arc(cx, cy, (R * k) / 5, 0, Math.PI * 2); g.stroke(); }
  g.stroke(bodyPath());
  const sweep = (t * 0.9) % (Math.PI * 2);
  const grad = g.createConicGradient ? g.createConicGradient(sweep - 0.6, cx, cy) : null;
  if (grad) {
    grad.addColorStop(0, 'rgba(86,240,162,0)'); grad.addColorStop(0.095, 'rgba(86,240,162,.35)'); grad.addColorStop(0.0955, 'rgba(86,240,162,0)');
    g.fillStyle = grad; g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.fill();
  }
  for (const s of state.spots) {
    const [x, y] = toScreen(s.x, s.y);
    const a = (Math.atan2(y - cy, x - cx) + Math.PI * 2) % (Math.PI * 2);
    const since = ((sweep - a) + Math.PI * 2) % (Math.PI * 2);
    const glow = Math.max(0.15, 1 - since / 4);
    g.fillStyle = `rgba(86,240,162,${glow})`;
    g.beginPath(); g.arc(x, y, 3 + 2 * s.intensity, 0, Math.PI * 2); g.fill();
  }
}
function drawBuoys(t) {
  for (const b of buoys()) {
    const s = state.spots.find(x => x.id === b.spot);
    if (!s) continue;
    const [x, y] = toScreen(s.x, s.y);
    const hz = pingHz(s.sensation, state.bpm), ph = (t * hz) % 1;
    g.strokeStyle = sensationOf(s.sensation).colour;
    g.globalAlpha = 1 - ph;
    g.beginPath(); g.arc(x, y, 6 + ph * 40, 0, Math.PI * 2); g.stroke();
    g.globalAlpha = 1;
    g.fillStyle = '#ffffff';
    g.fillRect(x - 3, y - 3, 6, 6);
  }
}
function frame(now) {
  const t = now / 1000;
  g.fillStyle = state.look === 'night' ? '#020802' : '#03050b';
  g.fillRect(0, 0, W, H);
  if (state.look === 'sonar') drawSonar(t);
  else {
    drawHeat(t);
    g.strokeStyle = state.look === 'night' ? 'rgba(120,255,120,.45)' : 'rgba(94,231,255,.45)';
    g.stroke(bodyPath());
  }
  for (const s of state.spots) {
    const [x, y] = toScreen(s.x, s.y);
    g.strokeStyle = s.id === state.selected ? '#ffffff' : sensationOf(s.sensation).colour;
    g.lineWidth = s.id === state.selected ? 2.5 : 1.2;
    g.beginPath(); g.arc(x, y, 10 + 3 * s.intensity, 0, Math.PI * 2); g.stroke();
    g.lineWidth = 1;
  }
  drawBuoys(t);
  if (state.look === 'night') {
    g.fillStyle = 'rgba(0,0,0,.18)';
    for (let y = 0; y < H; y += 3) g.fillRect(0, y, W, 1);
    const v = g.createRadialGradient(W / 2, H / 2, Math.min(W, H) * 0.3, W / 2, H / 2, Math.max(W, H) * 0.7);
    v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,.85)');
    g.fillStyle = v; g.fillRect(0, 0, W, H);
  }
  requestAnimationFrame(frame);
}

// ---------------------------------------------------------------- the panel: the spots, what each is, going inside
function list() {
  const ul = $('bm-spots');
  ul.innerHTML = '';
  for (const s of state.spots) {
    const r = regionAt(s.x, s.y), sen = sensationOf(s.sensation);
    const li = document.createElement('li');
    li.dataset.spot = s.id;
    li.className = s.id === state.selected ? 'is-on' : '';
    const launched = buoys().some(b => b.spot === s.id);
    li.innerHTML = `<b style="color:${sen.colour}">${r.name}</b> <span>${sen.label.toLowerCase()}, ${INTENSITY[s.intensity]}${s.feeling ? `, ${s.feeling}` : ''}</span>
      <div class="bm-row"><select data-k="sensation">${SENSATIONS.map(x => `<option value="${x.id}"${x.id === s.sensation ? ' selected' : ''}>${x.label}</option>`).join('')}</select>
      <select data-k="intensity">${INTENSITY.map((x, i) => `<option value="${i}"${i === s.intensity ? ' selected' : ''}>${i} ${x}</option>`).join('')}</select>
      <select data-k="feeling"><option value="">(no feeling)</option>${FEELINGS.map(x => `<option${x === s.feeling ? ' selected' : ''}>${x}</option>`).join('')}</select></div>
      <div class="bm-row"><a class="bm-go" href="${voyageHref(s)}">GO INSIDE ▸</a> <small>${bedFor(s)}</small>${launched ? ' <small class="bm-buoy">SOMABUOY ON STATION</small>' : ''} <button type="button" data-del>✕</button></div>`;
    ul.append(li);
  }
  $('bm-count').textContent = state.spots.length ? `${state.spots.length} spot${state.spots.length > 1 ? 's' : ''}; ${buoys().filter(b => state.spots.some(s => s.id === b.spot)).length} buoys on station` : 'Click the body where something is felt.';
}
$('bm-spots').addEventListener('change', e => {
  const li = e.target.closest('[data-spot]'), s = state.spots.find(x => x.id === li?.dataset.spot);
  if (!s) return;
  const k = e.target.dataset.k;
  s[k] = k === 'intensity' ? Number(e.target.value) : e.target.value;
  save(); list();
});
$('bm-spots').addEventListener('click', e => {
  const li = e.target.closest('[data-spot]');
  if (!li) return;
  if (e.target.closest('[data-del]')) { state.spots = state.spots.filter(s => s.id !== li.dataset.spot); save(); list(); return; }
  state.selected = li.dataset.spot; list();
});
canvas.addEventListener('click', e => {
  const r = canvas.getBoundingClientRect();
  const [x, y] = toBody(e.clientX - r.left, e.clientY - r.top);
  if (!g.isPointInPath(bodyPath(), (e.clientX - r.left) * DPR, (e.clientY - r.top) * DPR)) return;
  const near = state.spots.find(s => Math.hypot(s.x - x, s.y - y) < 0.04);
  if (near) { state.selected = near.id; list(); return; }
  const s = { id: `s${Date.now().toString(36)}`, x, y, sensation: $('bm-word').value, intensity: Number($('bm-int').value), feeling: $('bm-feel').value };
  state.spots.push(s);
  state.selected = s.id;
  save(); list();
});
$('bm-word').innerHTML = SENSATIONS.map(s => `<option value="${s.id}">${s.label}</option>`).join('');
$('bm-int').innerHTML = INTENSITY.map((x, i) => `<option value="${i}"${i === 2 ? ' selected' : ''}>${i} ${x}</option>`).join('');
$('bm-feel').innerHTML = `<option value="">(no feeling)</option>${FEELINGS.map(f => `<option>${f}</option>`).join('')}`;
document.querySelectorAll('[data-look]').forEach(b => b.addEventListener('click', () => {
  state.look = b.dataset.look;
  document.querySelectorAll('[data-look]').forEach(x => x.classList.toggle('is-on', x === b));
  const q = new URLSearchParams(location.search); q.set('look', state.look); history.replaceState(null, '', `${location.pathname}?${q}`);
}));
document.querySelector(`[data-look="${state.look}"]`)?.classList.add('is-on');
$('bm-clear').addEventListener('click', () => { state.spots = []; save(); localStorage.removeItem(BUOYS); list(); });
$('bm-example').addEventListener('click', () => { location.href = './bodymap.html?example=1'; });
$('bm-back').addEventListener('click', () => { location.href = './index.html'; });
$('bm-journey').addEventListener('click', () => {
  // the journey: the spots in order of intensity, the first not yet visited
  const next = [...state.spots].sort((a, b) => b.intensity - a.intensity).find(s => !buoys().some(b => b.spot === s.id));
  if (next) location.href = voyageHref(next);
});
addEventListener('resize', resize);
resize();
list();
requestAnimationFrame(frame);
window.bodymap = { get state() { return { spots: state.spots.map(s => ({ ...s, region: regionAt(s.x, s.y).id, bed: bedFor(s) })), look: state.look, buoys: buoys() }; },
  heatAt: (x, y) => heatAt(state.spots, x, y), REGIONS };
