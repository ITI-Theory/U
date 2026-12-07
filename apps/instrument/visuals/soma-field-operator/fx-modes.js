// fx-modes.js: the score's seven modes for THE FILTERS (ISS-160, the FX renderer; H-AL, 6 Dec: the chats map the modes to
// the shader's uniforms). Whatever plays the score (the explorer's SCORE stop, the film) publishes the modes each frame;
// every window of the machine in this browser hears them (a channel, five times a second), so a page's FILTER follows
// the film playing on another screen. Nothing playing for three seconds: neutral (null), and the filter rests.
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

/** The modes now, or null when nothing has played them for three seconds. */
export function currentModes() {
  return performance.now() - at < 3000 ? latest : null;
}
