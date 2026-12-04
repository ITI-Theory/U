// The stereo depth (ISS-052, from the author's calibration with the glasses, ISS-027):
// one multiplier for the eye separation of every 3D view and the 2D stereo, set by the
// engine room's DEPTH slider (0 flat, 1 as built, up to 2.5) and live in every window.
const KEY = 'soma-stereo-depth';
const CLIENT_KEY = 'soma-stereo-client';
// CLIENT (H-AL's caution, ISS-052): looming 3D can trigger C-PTSD, so with a client the depth
// is held moderate, whatever the slider says. The author calibrates his own depth above it.
export const CLIENT_MAX_DEPTH = 0.6;
let cached = null;
let client = null;

export function clientSafe() {
  if (client === null) {
    try { client = localStorage.getItem(CLIENT_KEY) === '1'; } catch { client = false; }
  }
  return client;
}

export function setClientSafe(on) {
  client = Boolean(on);
  try { localStorage.setItem(CLIENT_KEY, client ? '1' : '0'); } catch { /* private mode */ }
  globalThis.dispatchEvent?.(new CustomEvent('soma-stereo-depth', { detail: { depth: stereoDepth() } }));
}

export function stereoDepth() {
  if (cached === null) {
    let raw = null;
    try { raw = localStorage.getItem(KEY); } catch { /* private mode */ }
    const v = raw === null ? 1 : Number(raw);
    cached = Number.isFinite(v) && v >= 0 ? v : 1;
  }
  return clientSafe() ? Math.min(cached, CLIENT_MAX_DEPTH) : cached;
}

// The slider's own setting, before the client cap.
export function stereoDepthSetting() {
  stereoDepth();
  return cached;
}

export function setStereoDepth(value) {
  cached = Math.max(0, Math.min(2.5, Number(value) || 0));
  try { localStorage.setItem(KEY, String(cached)); } catch { /* private mode */ }
  globalThis.dispatchEvent?.(new CustomEvent('soma-stereo-depth', { detail: { depth: cached } }));
}

// another window moved the slider
globalThis.addEventListener?.('storage', event => {
  if (event.key === KEY) cached = null;
  if (event.key === CLIENT_KEY) client = null;
});

// A scene's stereo camera: its own separation (base) times the depth, then update.
export function updateStereo(stereo, camera, base) {
  stereo.eyeSep = base * stereoDepth();
  stereo.update(camera);
}

// THE RENDER RESOLUTION for the heavy views (4 Dec: the author's 3840×2400 screen on the laptop's Intel GPU drew the
// cockpit at 9 megapixels; the generated worlds then stalled the GPU and the browser showed black, the horn still
// sounding). A pixel ratio holding a view to about MAX_PIXELS, times a quality the frame time steers: down when frames
// are slow, back up when there is room.
export const MAX_PIXELS = 2.1e6;
export function cappedRatio(w, h, quality = 1) {
  const dpr = globalThis.devicePixelRatio || 1;
  return Math.max(0.35, Math.min(dpr, 2, Math.sqrt(MAX_PIXELS / Math.max(1, w * h))) * quality);
}
/** Steers a quality (0.4..1) by the frame time: call step(dtMs) each frame; onChange when it moves. */
export function adaptiveQuality(onChange) {
  let q = 1, ema = 16, since = 0;
  return {
    get quality() { return q; },
    step(dt) {
      if (!(dt > 0 && dt < 2000)) return;
      ema += (dt - ema) * 0.08; since += dt;
      if (since < 1500) return;
      if (ema > 45 && q > 0.4) { q = Math.max(0.4, q * 0.8); since = 0; onChange(q); }
      else if (ema < 22 && q < 1) { q = Math.min(1, q * 1.12); since = 0; onChange(q); }
    },
  };
}

// THE STEREO SETTING for a view that is not the explorer's (the 3D cockpit, the generators' page): the same setting
// (?stereo=half|full on the address, else 'soma-stereo', the engine room's), so a 3D projector set up once works
// everywhere: 'half' each eye squeezed into half the width (the usual HDMI 3D side-by-side input, the projector
// stretches it back), 'full' each eye a native half-width picture.
export const STEREO_VIEW_MODES = ['off', 'half', 'full'];
export function stereoMode() {
  const q = new URLSearchParams(globalThis.location?.search ?? '').get('stereo');
  if (STEREO_VIEW_MODES.includes(q)) return q;
  try { const v = localStorage.getItem('soma-stereo'); return STEREO_VIEW_MODES.includes(v) ? v : 'off'; } catch { return 'off'; }
}
export function setStereoMode(mode) {
  if (!STEREO_VIEW_MODES.includes(mode)) return;
  try { localStorage.setItem('soma-stereo', mode); } catch { /* private mode */ }
}
/** Render mono, or the two eyes side by side (base the scene's own separation, times the depth). */
export function renderStereo(renderer, scene, camera, stereo, base, mode) {
  const w = renderer.domElement.width / renderer.getPixelRatio(), h = renderer.domElement.height / renderer.getPixelRatio();
  if (mode === 'half' || mode === 'full') {
    camera.aspect = mode === 'half' ? w / h : w / 2 / h;
    camera.updateProjectionMatrix(); camera.updateMatrixWorld();
    updateStereo(stereo, camera, base);
    renderer.setScissorTest(true);
    for (const [x, eye] of [[0, stereo.cameraL], [w / 2, stereo.cameraR]]) {
      renderer.setViewport(x, 0, w / 2, h); renderer.setScissor(x, 0, w / 2, h);
      renderer.render(scene, eye);
    }
    renderer.setScissorTest(false); renderer.setViewport(0, 0, w, h);
    return;
  }
  if (Math.abs(camera.aspect - w / h) > 1e-6) { camera.aspect = w / h; camera.updateProjectionMatrix(); }
  renderer.render(scene, camera);
}
