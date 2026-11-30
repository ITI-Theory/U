// start.js: START (ISS-145 phase 5; the author, 30 Nov: "what was silly is now actually worth pursuing ...
// experimenting still"): where the Soma Machine starts when opened without an address: THE WORLDS (the default),
// THE VESSEL (ship.html, the dock) or THE CHANGING ROOM (changing.html; the author, 1 Dec). The choice is kept in the
// browser; index.html's first script acts on it.

export const START_KEY = 'soma-start';
export const STARTS = ['worlds', 'vessel', 'changing'];
export const START_NAMES = { worlds: 'THE WORLDS', vessel: 'THE VESSEL', changing: 'THE CHANGING ROOM' };

export function startChoice() {
  try { const s = localStorage.getItem(START_KEY); return STARTS.includes(s) ? s : 'worlds'; } catch { return 'worlds'; }
}

export function setStart(choice) {
  try { localStorage.setItem(START_KEY, STARTS.includes(choice) ? choice : 'worlds'); } catch { /* not kept */ }
}

/** The next choice, for the setting's one button. */
export const nextStart = choice => STARTS[(STARTS.indexOf(choice) + 1) % STARTS.length];
