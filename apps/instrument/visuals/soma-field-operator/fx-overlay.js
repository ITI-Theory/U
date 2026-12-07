// fx-overlay.js: THE FILTERS over every view (ISS-155; the author, 3 Dec: "if we are going to FX it, what we have is all
// we need"). Each page draws its own canvas (three.js or 2D); this reads whichever canvas is the view, each frame, after
// the page has drawn it, and draws it again through fx.js's shader on a canvas laid just above it (a sibling, so the
// panels and bars above stay crisp and unfiltered). One setting for every page and window: localStorage `soma-fx`
// (SETTINGS › RICE in the main app, PAGES ▾ on a page), `?fx=` for one visit. The simulator has its own pass (sim.js).

import { SHADER, FX_MODES, FLASHING, FEEDBACK, FX_DEFAULT } from './fx.js';
import { beatLevel, strobeLevel } from './beat.js';
import { currentModes } from './fx-modes.js';

const KEY = 'soma-fx';
// a flashing filter is shown only after its warning was answered yes, once, in this browser (the address cannot skip it)
const FLASH_OK = 'soma-fx-flash-ok';
const flashOk = () => { try { return localStorage.getItem(FLASH_OK) === '1'; } catch { return false; } };
const known = m => FX_MODES.some(x => x[0] === m);
export function readFx() {
  const q = new URLSearchParams(location.search).get('fx');
  let m = q && known(q) ? q : null;
  try { const s = localStorage.getItem(KEY); m ??= s !== null && known(s) ? s : FX_DEFAULT; } catch { m ??= FX_DEFAULT; }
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
let overlay = null, gl = null, prog = null, tex = null, buf = null, loc = {}, mode = 'none', prevTrail = null;

// THE FEEDBACK (SUBTLE, PSYTRANCE; ISS-160, after MilkDrop): two framebuffers in turn; each frame the last is zoomed,
// turned and warped and kept where it is brighter than the view (trails that never darken the scene), its hue turning
// in PSYTRANCE; the colour (saturation, warmth, contrast) is graded on the way to the screen only, so it never compounds.
// Every rate is per second (the same look at 10 frames a second as at 60). Above 1080p the buffers are half size.
const FB_FS = `precision highp float;
  uniform sampler2D tCur, tPrev; uniform vec2 uRes; uniform float uTime, uFeed, uZoom, uRot, uWarp, uHue; varying vec2 vUv;
  vec3 hueRot(vec3 c, float a) { const vec3 k = vec3(0.57735); float ca = cos(a); return c * ca + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - ca); }
  void main() {
    vec2 asp = vec2(uRes.x / uRes.y, 1.0), p = (vUv - 0.5) * asp;
    float ca = cos(uRot), sa = sin(uRot);
    p = mat2(ca, -sa, sa, ca) * p / uZoom;
    p += uWarp * vec2(sin(p.y * 7.0 + uTime * 0.7), cos(p.x * 6.0 - uTime * 0.5));
    vec3 prev = hueRot(texture2D(tPrev, p / asp + 0.5).rgb, uHue);
    gl_FragColor = vec4(max(texture2D(tCur, vUv).rgb, prev * uFeed), 1.0);
  }`;
const GRADE_FS = `precision highp float;
  uniform sampler2D tFb; uniform float uSat, uWarm, uContrast; varying vec2 vUv;
  void main() {
    vec3 o = texture2D(tFb, vUv).rgb; float l = dot(o, vec3(0.299, 0.587, 0.114));
    o = mix(vec3(l), o, uSat) * vec3(1.0 + 0.12 * uWarm, 1.0 + 0.02 * uWarm, 1.0 - 0.14 * uWarm);
    gl_FragColor = vec4(clamp((o - 0.5) * uContrast + 0.5, 0.0, 1.0), 1.0);
  }`;
let fbProg = null, gradeProg = null, locF = {}, locG = {}, fbTex = [], fbo = [], fbW = 0, fbH = 0, fbCur = 0, fbLast = 0;

/** The feedback's settings: SUBTLE or PSYTRANCE, then the score's seven modes (fx-modes.js; the film paper's mapping:
    safety warm; fear cold, hard and fast; curiosity further in; awe the warp's power; grief the colour out and slow;
    language steady; the pre-verbal deeper), over dt seconds. */
export function feedbackParams(style, n, dt) {
  const psy = style === 'psytrance';
  let feed = psy ? 0.9 : 0.55, zoom = psy ? 0.9 : 0.15, rot = psy ? 0.35 : 0.04, warp = psy ? 0.012 : 0.002, hue = psy ? 0.6 : 0;
  let sat = psy ? 1.3 : 1.06, warm = 0, contrast = 1;
  if (n) {
    warm += 0.6 * n.S - 0.7 * n.F;
    contrast *= 1 + 0.35 * n.F; rot *= 1 + 1.5 * n.F;
    zoom *= 1 + 2 * n.C;
    warp *= 1 + 3 * n.A;
    sat *= 1 - 0.7 * n.G; rot *= 1 - 0.6 * n.G; zoom *= 1 - 0.5 * n.G;
    warp *= 1 - 0.5 * n.L;
    feed += (0.97 - feed) * 0.6 * n.PV; warp *= 1 + 2 * n.PV;
  }
  const k = Math.min(4, dt * 60);
  return { feed: Math.pow(feed, k), zoom: 1 + zoom * dt, rot: rot * dt, warp, hue: hue * dt, sat, warm, contrast };
}

function program(fs, names) {
  const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) console.warn(gl.getShaderInfoLog(s)); return s; };
  const pr = gl.createProgram();
  gl.attachShader(pr, sh(gl.VERTEX_SHADER, VS));
  gl.attachShader(pr, sh(gl.FRAGMENT_SHADER, fs));
  gl.linkProgram(pr);
  const l = {};
  for (const u of names) l[u] = gl.getUniformLocation(pr, u);
  return [pr, l];
}
function use(pr) {
  gl.useProgram(pr);
  gl.bindBuffer(gl.ARRAY_BUFFER, buf);
  const ap = gl.getAttribLocation(pr, 'p');
  gl.enableVertexAttribArray(ap);
  gl.vertexAttribPointer(ap, 2, gl.FLOAT, false, 0, 0);
}
function feedbackBuffers(w, h) {
  if (fbW === w && fbH === h && fbo.length) return;
  for (const t of fbTex) gl.deleteTexture(t);
  for (const f of fbo) gl.deleteFramebuffer(f);
  fbTex = []; fbo = [];
  for (let i = 0; i < 2; i++) {
    const t = gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, t);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
    for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
    const f = gl.createFramebuffer();
    gl.bindFramebuffer(gl.FRAMEBUFFER, f);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0);
    gl.clearColor(0, 0, 0, 1); gl.clear(gl.COLOR_BUFFER_BIT);
    fbTex.push(t); fbo.push(f);
  }
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  fbW = w; fbH = h;
}
function drawFeedback(w, h, t) {
  if (!fbProg) {
    [fbProg, locF] = program(FB_FS, ['tCur', 'tPrev', 'uRes', 'uTime', 'uFeed', 'uZoom', 'uRot', 'uWarp', 'uHue']);
    [gradeProg, locG] = program(GRADE_FS, ['tFb', 'uSat', 'uWarm', 'uContrast']);
  }
  const half = w * h > 1920 * 1080;
  const fw = half ? Math.round(w / 2) : w, fh = half ? Math.round(h / 2) : h;
  feedbackBuffers(fw, fh);
  const dt = fbLast ? Math.min(0.25, (t - fbLast) / 1000) : 1 / 60;
  fbLast = t;
  const q = feedbackParams(mode, currentModes(), dt);
  const next = 1 - fbCur;
  use(fbProg);
  gl.bindFramebuffer(gl.FRAMEBUFFER, fbo[next]);
  gl.viewport(0, 0, fw, fh);
  gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, tex);
  gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, fbTex[fbCur]);
  gl.uniform1i(locF.tCur, 0); gl.uniform1i(locF.tPrev, 1);
  gl.uniform2f(locF.uRes, fw, fh); gl.uniform1f(locF.uTime, t / 1000);
  gl.uniform1f(locF.uFeed, q.feed); gl.uniform1f(locF.uZoom, q.zoom); gl.uniform1f(locF.uRot, q.rot);
  gl.uniform1f(locF.uWarp, q.warp); gl.uniform1f(locF.uHue, q.hue);
  gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  use(gradeProg);
  gl.bindFramebuffer(gl.FRAMEBUFFER, null);
  gl.viewport(0, 0, w, h);
  gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, null);
  gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, fbTex[next]);
  gl.uniform1i(locG.tFb, 0);
  gl.uniform1f(locG.uSat, q.sat); gl.uniform1f(locG.uWarm, q.warm); gl.uniform1f(locG.uContrast, q.contrast);
  gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  fbCur = next;
  window.somaFx = { mode, feedback: q, modes: currentModes(), size: [fw, fh] };
}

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
  buf = gl.createBuffer();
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
// a WebGL canvas that does not keep its picture after drawing (preserveDrawingBuffer false: the cockpit's) reads black
// from here: the filter stands aside there rather than paint the view black (7 Dec: the cockpit went black under SUBTLE);
// such a view takes the FX inside its own renderer (fx-spec)
const readable = c => {
  if (c._fxReadable !== undefined) return c._fxReadable;
  let g = null;
  try { g = c.getContext('webgl2') ?? c.getContext('webgl'); } catch { /* a 2D canvas */ }
  c._fxReadable = !g || g.getContextAttributes?.()?.preserveDrawingBuffer !== false;
  return c._fxReadable;
};

function frame(t) {
  requestAnimationFrame(frame);
  if (mode === 'none') { if (overlay?.isConnected) overlay.remove(); return; }
  const src = viewCanvas(t);
  if (!src) { if (overlay?.isConnected) overlay.remove(); return; }
  if (!readable(src)) { if (overlay?.isConnected) overlay.remove(); window.somaFx = { mode, standing: 'aside: the view cannot be read' }; return; }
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
  if (FEEDBACK.includes(mode)) { drawFeedback(w, h, t); overlay.style.opacity = '1'; return; }
  use(prog);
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
