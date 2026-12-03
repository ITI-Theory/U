// fx-overlay.js: THE FILTERS over every view (ISS-155; the author, 3 Dec: "if we are going to FX it, what we have is all
// we need"). Each page draws its own canvas (three.js or 2D); this reads whichever canvas is the view, each frame, after
// the page has drawn it, and draws it again through fx.js's shader on a canvas laid just above it (a sibling, so the
// panels and bars above stay crisp and unfiltered). One setting for every page and window: localStorage `soma-fx`
// (SETTINGS › RICE in the main app, PAGES ▾ on a page), `?fx=` for one visit. The simulator has its own pass (sim.js).

import { SHADER, FX_MODES, FLASHING } from './fx.js';
import { beatLevel, strobeLevel } from './beat.js';

const KEY = 'soma-fx';
// a flashing filter is shown only after its warning was answered yes, once, in this browser (the address cannot skip it)
const FLASH_OK = 'soma-fx-flash-ok';
const flashOk = () => { try { return localStorage.getItem(FLASH_OK) === '1'; } catch { return false; } };
export function readFx() {
  const q = new URLSearchParams(location.search).get('fx');
  let m = q && FX_MODES.some(x => x[0] === q) ? q : null;
  try { m ??= localStorage.getItem(KEY) || 'none'; } catch { m ??= 'none'; }
  return FLASHING.includes(m) && !flashOk() ? 'none' : m;
}
/** Ask before a flashing filter: true when it may be shown. */
export function askFlash(m) {
  if (!FLASHING.includes(m) || flashOk()) return true;
  const yes = confirm('STROBE flashes white on the beat, at most three times a second. It is not for anyone with photosensitive epilepsy or who is sensitive to flashing light. Turn it on?');
  if (yes) try { localStorage.setItem(FLASH_OK, '1'); } catch { /* asked again next time */ }
  return yes;
}
export function saveFx(mode) {
  try { localStorage.setItem(KEY, mode); } catch { /* private mode */ }
  dispatchEvent(new CustomEvent('soma-fx', { detail: mode }));
}

const VS = 'attribute vec2 p; varying vec2 vUv; void main() { vUv = p * 0.5 + 0.5; gl_Position = vec4(p, 0.0, 1.0); }';
let overlay = null, gl = null, prog = null, tex = null, loc = {}, mode = 'none', prevTrail = null;

function setup() {
  overlay = document.createElement('canvas');
  overlay.className = 'soma-fx-overlay';
  overlay.style.cssText = 'position:absolute;pointer-events:none;z-index:auto;';
  gl = overlay.getContext('webgl', { premultipliedAlpha: false, alpha: false });
  if (!gl) return false;
  const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) console.warn(gl.getShaderInfoLog(s)); return s; };
  prog = gl.createProgram();
  gl.attachShader(prog, sh(gl.VERTEX_SHADER, VS));
  gl.attachShader(prog, sh(gl.FRAGMENT_SHADER, `precision highp float;\n${SHADER.fragmentShader}`));
  gl.linkProgram(prog);
  gl.useProgram(prog);
  const buf = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buf);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
  const ap = gl.getAttribLocation(prog, 'p');
  gl.enableVertexAttribArray(ap);
  gl.vertexAttribPointer(ap, 2, gl.FLOAT, false, 0, 0);
  tex = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, tex);
  for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
  gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
  for (const u of ['tDiffuse', 'uMode', 'uTime', 'uRes', 'uAmount', 'uBeat', 'uFlash']) loc[u] = gl.getUniformLocation(prog, u);
  return true;
}

// the view: the canvas seen most (sampled on a grid with elementFromPoint, so a full-screen canvas behind the panels
// loses to the place's canvas in its tile); re-chosen twice a second
let chosen = null, chosenAt = -1e9;
function viewCanvas(t) {
  if (t - chosenAt < 500 && chosen?.isConnected) return chosen;
  chosenAt = t;
  const ok = el => el?.tagName === 'CANVAS' && !el.classList.contains('soma-fx-overlay') && el.width > 64;
  // the centre of the screen first: in a TILE the place is there, and a page's scene fills it (looking through labels)
  const mid = document.elementsFromPoint(innerWidth / 2, innerHeight / 2).find(e => e.tagName === 'CANVAS' || e.matches?.('.wm-panel, .explorer__card, .explorer__deck'));
  if (ok(mid)) { chosen = mid; return chosen; }
  const hits = new Map();
  for (let i = 1; i < 10; i++) for (let j = 1; j < 7; j++) {
    const el = document.elementFromPoint(innerWidth * i / 10, innerHeight * j / 7);
    if (ok(el)) hits.set(el, (hits.get(el) ?? 0) + 1);
  }
  let best = null, n = 0;
  for (const [c, k] of hits) if (k > n) { best = c; n = k; }
  chosen = n >= 6 ? best : null;
  return chosen;
}
// the canvases stacked in the chosen one's rectangle (a 3D scene under a 2D label layer), in page order
function stack(src) {
  const r = src.getBoundingClientRect();
  return [...document.querySelectorAll('canvas:not(.soma-fx-overlay)')].filter(c => {
    if (c.width < 64 || getComputedStyle(c).display === 'none' || getComputedStyle(c).visibility === 'hidden') return false;
    const q = c.getBoundingClientRect();
    return Math.abs(q.left - r.left) < 3 && Math.abs(q.top - r.top) < 3 && Math.abs(q.width - r.width) < 3 && Math.abs(q.height - r.height) < 3;
  });
}
let scratch = null;

function frame(t) {
  requestAnimationFrame(frame);
  if (mode === 'none') { if (overlay?.isConnected) overlay.remove(); return; }
  const src = viewCanvas(t);
  if (!src) { if (overlay?.isConnected) overlay.remove(); return; }
  if (!overlay && !setup()) return;
  const layers = stack(src);
  const top = layers[layers.length - 1] ?? src;
  if (overlay.previousSibling !== top) top.after(overlay);
  const w = top.width, h = top.height;
  if (overlay.width !== w || overlay.height !== h) { overlay.width = w; overlay.height = h; }
  Object.assign(overlay.style, { left: `${top.offsetLeft}px`, top: `${top.offsetTop}px`, width: `${top.offsetWidth}px`, height: `${top.offsetHeight}px` });
  let image = src;
  if (layers.length > 1) {
    scratch ??= document.createElement('canvas');
    if (scratch.width !== w || scratch.height !== h) { scratch.width = w; scratch.height = h; }
    const x = scratch.getContext('2d');
    x.fillStyle = '#000'; x.fillRect(0, 0, w, h);
    for (const c of layers) x.drawImage(c, 0, 0, w, h);
    image = scratch;
  }
  try { gl.bindTexture(gl.TEXTURE_2D, tex); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, image); }
  catch { return; }
  gl.viewport(0, 0, w, h);
  gl.uniform1i(loc.tDiffuse, 0);
  // TRAILS here is the shader's plain pass with a slow fade drawn by the browser (no feedback buffer on a copy)
  gl.uniform1i(loc.uMode, Math.max(0, FX_MODES.findIndex(m => m[0] === (mode === 'trails' ? 'none' : mode))));
  gl.uniform1f(loc.uTime, t / 1000);
  gl.uniform2f(loc.uRes, w, h);
  gl.uniform1f(loc.uAmount, 1);
  gl.uniform1f(loc.uBeat, beatLevel(t));
  gl.uniform1f(loc.uFlash, mode === 'strobe' ? strobeLevel(t) : 0);
  gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  overlay.style.opacity = mode === 'trails' ? '0.6' : '1';
  if (mode === 'trails' && prevTrail !== src) { prevTrail = src; overlay.style.transition = 'opacity .3s'; }
}

/** Start the overlay on this page (not inside a frame: the frame's host filters it). */
export function startFxOverlay() {
  if (window.top !== window || document.body.dataset.fxOwn) return;
  mode = readFx();
  document.documentElement.dataset.fx = mode;
  addEventListener('soma-fx', e => { mode = e.detail; document.documentElement.dataset.fx = mode; });
  addEventListener('storage', e => { if (e.key === KEY) { mode = readFx(); document.documentElement.dataset.fx = mode; } });
  // after the page's own loop, so the canvas holds this frame's picture when it is read
  addEventListener('load', () => requestAnimationFrame(frame));
  if (document.readyState === 'complete') requestAnimationFrame(frame);
}

/** A FILTER select bound to the setting, for SETTINGS › RICE and PAGES ▾. */
export function fxSelect(className = '') {
  const s = document.createElement('select');
  s.className = className;
  s.title = 'THE FILTERS: a look over the view, never a different thing (fx.js)';
  s.innerHTML = FX_MODES.map(([id, label, title]) => `<option value="${id}" title="${title}">FILTER: ${label}</option>`).join('');
  s.value = readFx();
  let was = s.value;
  s.addEventListener('change', () => { if (askFlash(s.value)) { was = s.value; saveFx(s.value); } else s.value = was; });
  addEventListener('soma-fx', e => { s.value = e.detail; was = e.detail; });
  return s;
}
