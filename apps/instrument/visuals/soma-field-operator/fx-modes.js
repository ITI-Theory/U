// fx-modes.js: the score's seven modes for THE FILTERS (ISS-160, the FX renderer; H-AL, 6 Dec: the chats map the modes to
// the shader's uniforms). Whatever plays the score (the explorer's SCORE stop, the film) publishes the modes each frame;
// every window of the machine in this browser hears them (a channel, five times a second), so a page's FILTER follows
// the film playing on another screen. Nothing playing for three seconds: the weather inside, if one was set; else
// neutral (null), and the filter rests.
const MODE_IDS = ['S', 'F', 'C', 'A', 'G', 'L', 'PV'];   // score.js's, kept here so every page need not load the player

const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-modes') : null;
let latest = null, at = -1e9, sent = -1e9;
channel?.addEventListener('message', e => { if (e.data?.modes) { latest = e.data.modes; at = performance.now(); } });

const clean = m => Object.fromEntries(MODE_IDS.map(id => [id, Math.max(0, Math.min(1, Number(m?.[id]) || 0))]));

/** Called by the score's player each frame with its modes (S F C A G L PV, 0 to 1). */
export function publishModes(m) {
  latest = clean(m);
  at = performance.now();
  if (at - sent > 200) { sent = at; channel?.postMessage({ modes: latest }); }
}

// THE WEATHER INSIDE (ISS-160; the author, 7 Dec: "user weather ... the initial somagraph state ... the base state"): the
// seven modes where a journey begins, picked in JOURNEY's CONDITIONS (MSFS's weather presets; LIVE the chest strap, as
// MSFS's live weather; CUSTOM the knobs). INTERPRETIVE: a starting state, not a measurement. It stands for the modes while
// nothing plays; the score, the knobs or the strap move them.
export const WEATHERS = [
  { id: 'clear', name: 'CLEAR', say: 'clear: settled, curious, open', modes: { S: 0.7, C: 0.5, A: 0.2, L: 0.6 } },
  { id: 'bright', name: 'BRIGHT', say: 'bright: wide awake, everything a wonder', modes: { S: 0.5, C: 0.7, A: 0.7, L: 0.4 } },
  { id: 'overcast', name: 'OVERCAST', say: 'overcast: a bit low, the colour turned down', modes: { S: 0.35, G: 0.45, L: 0.5 } },
  { id: 'stormy', name: 'STORMY', say: 'stormy: on edge, sharp and fast', modes: { F: 0.7, A: 0.3, G: 0.2, L: 0.3 } },
  { id: 'fog', name: 'FOG', say: 'fog: no words for it yet, deep and slow', modes: { PV: 0.6, S: 0.3, L: 0.1 } },
  { id: 'none', name: 'AS IT COMES', say: 'no weather set: the view as it is until something moves it', modes: null },
  { id: 'live', name: 'LIVE', say: 'live: the chest strap sets it (when one is connected)', modes: null, live: true },
];
const WEATHER_KEY = 'soma-weather';
/** The weather chosen last ('none' when never chosen). */
export function readWeather() {
  try { const w = WEATHERS.find(x => x.id === localStorage.getItem(WEATHER_KEY)); if (w) return w; } catch { /* private mode */ }
  return WEATHERS.find(x => x.id === 'none');
}
export function setWeather(id) {
  try { localStorage.setItem(WEATHER_KEY, WEATHERS.some(x => x.id === id) ? id : 'none'); } catch { /* private mode */ }
}

// THE INSTRUMENT's knobs (instrument-layer.js, rule 11), when held: read here from their store, so this file needs no UI
function heldKnobs() {
  try { const k = JSON.parse(localStorage.getItem('soma-knobs') || 'null'); return k?.held ? clean(k.values) : null; } catch { return null; }
}

/** The modes now: what the score plays, else THE INSTRUMENT's knobs when held, else the weather inside (its starting
 * state), or null when none. */
export function currentModes() {
  if (performance.now() - at < 3000) return latest;
  const held = heldKnobs();
  if (held) return held;
  const w = readWeather();
  return w.modes ? clean(w.modes) : null;
}
