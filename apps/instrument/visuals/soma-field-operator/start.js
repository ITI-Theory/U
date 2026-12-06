// start.js: START (ISS-145 phase 5; the author, 30 Nov: "what was silly is now actually worth pursuing ...
// experimenting still"): where the Soma Machine starts when opened without an address: THE WORLDS (the default),
// THE VESSEL (ship.html, the dock), THE CHANGING ROOM (changing.html; the author, 1 Dec) or THE COCKPIT (ship.html's 3D
// cockpit; the author, 3 Dec: "make this the first screen into the app, controlled in settings") or HANGAR (hangar.html, the
// default since 7 Dec: the start, the vessel and the flight plan; ISS-160). The choice is kept in the browser;
// index.html's first script acts on it.

export const START_KEY = 'soma-start';
export const STARTS = ['hangar', 'worlds', 'vessel', 'changing', 'cockpit'];
export const START_NAMES = { hangar: 'HANGAR', worlds: 'THE WORLDS', vessel: 'THE VESSEL', changing: 'THE CHANGING ROOM', cockpit: 'THE COCKPIT' };

export function startChoice() {
  try { const s = localStorage.getItem(START_KEY); return STARTS.includes(s) ? s : 'hangar'; } catch { return 'hangar'; }
}

export function setStart(choice) {
  try { localStorage.setItem(START_KEY, STARTS.includes(choice) ? choice : 'hangar'); } catch { /* not kept */ }
}

/** The next choice, for the setting's one button. */
export const nextStart = choice => STARTS[(STARTS.indexOf(choice) + 1) % STARTS.length];
