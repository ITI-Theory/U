// idle.js: THE IDLE PAUSE (ISS-160; the author, 6 Dec: "my app is in flight mode, heavy GPU: it needs a timeout for no
// user activity, else it fries my GPU all night"; "a setting, as in Windows' settings ... 15 minutes ... a flight, like
// a film on the TV, is not touched for its whole length"). After SETTINGS › IDLE PAUSE minutes with no input, every
// drawing loop on the page is held (requestAnimationFrame queues instead of running), a quiet veil says so, and any
// input carries on. The clock runs only while nothing plays: a tour, a journey or a film playing counts as watched, so
// a 60-minute film pauses at 60 + 15. Input or playing in any of the app's windows (another screen, a frame inside the
// cockpit) keeps them all awake. Imported first by main.js and by pagenav.js, so every page has it.

export const IDLE_KEY = 'soma-idle-minutes';
export const IDLE_CHOICES = [5, 15, 30, 60, 120, 0];   // minutes; 0 never
const DEFAULT = 15;

export function idleMinutes() {
  try {
    const v = localStorage.getItem(IDLE_KEY);
    if (v === null) return DEFAULT;
    return IDLE_CHOICES.includes(Number(v)) ? Number(v) : DEFAULT;
  } catch { return DEFAULT; }
}
export function setIdleMinutes(m) {
  try { localStorage.setItem(IDLE_KEY, String(m)); } catch { /* private mode */ }
}

const players = new Set();
/** Say what counts as playing here (a tour, the cockpit's journey): `() => boolean`. */
export function whilePlaying(fn) { players.add(fn); return () => players.delete(fn); }
const playing = () => [...players].some(f => { try { return f(); } catch { return false; } })
  || [...document.querySelectorAll('video, audio')].some(m => !m.paused && !m.ended);

// the loops: held while paused, run again (once each, with a fresh timestamp) on going on
const nativeRAF = window.requestAnimationFrame.bind(window);
const nativeCAF = window.cancelAnimationFrame.bind(window);
const held = new Map();
let heldId = 1e9, paused = false;
window.requestAnimationFrame = cb => {
  if (!paused) return nativeRAF(cb);
  held.set(++heldId, cb);
  return heldId;
};
window.cancelAnimationFrame = id => { if (!held.delete(id)) nativeCAF(id); };

let last = performance.now(), veil = null, lastSent = 0;
const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-idle') : null;
channel?.addEventListener('message', () => wake(false));

function wake(tell = true) {
  last = performance.now();
  if (paused) resume();
  if (tell && last - lastSent > 5000) { lastSent = last; channel?.postMessage('awake'); }
}
function pause() {
  if (paused) return;
  paused = true;
  document.documentElement.classList.add('soma-idle');
  if (!veil && document.body) {
    veil = document.createElement('div');
    veil.className = 'soma-idle-veil';
    veil.setAttribute('role', 'status');
    veil.style.cssText = 'position:fixed;inset:0;z-index:2147483000;display:flex;align-items:center;justify-content:center;'
      + 'background:rgba(2,3,8,.72);color:#e2c27e;font:13px/1.6 "Space Mono",Consolas,monospace;letter-spacing:.12em;'
      + 'text-align:center;pointer-events:none';
    document.body.append(veil);
  }
  if (veil) {
    veil.innerHTML = `PAUSED · NOTHING TOUCHED FOR ${idleMinutes()} MINUTES<br><small style="color:#9aa5c3">the drawing stopped to spare the graphics card · move the mouse or press a key to go on · SETTINGS › IDLE PAUSE</small>`;
    veil.style.display = 'flex';
  }
}
function resume() {
  paused = false;
  document.documentElement.classList.remove('soma-idle');
  if (veil) veil.style.display = 'none';   // not `hidden`: the inline display would win over it
  const cbs = [...held.values()];
  held.clear();
  for (const cb of cbs) nativeRAF(cb);
}

for (const ev of ['pointermove', 'pointerdown', 'keydown', 'wheel', 'touchstart']) addEventListener(ev, () => wake(), { capture: true, passive: true });
addEventListener('storage', e => { if (e.key === IDLE_KEY) last = performance.now(); });
setInterval(() => {
  const m = idleMinutes();
  if (playing()) { wake(); return; }          // watched: the clock waits for the end
  if (m > 0 && !paused && performance.now() - last > m * 60000) pause();
}, 5000);

/** For the checks and the settings: the state, and a way to pause or go on now. */
export const idle = { get paused() { return paused; }, get minutes() { return idleMinutes(); }, get idleFor() { return (performance.now() - last) / 1000; }, get playing() { return playing(); }, pause, resume: () => wake() };
window.somaIdle = idle;
