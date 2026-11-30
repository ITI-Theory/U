// start.js: START (ISS-145 phase 5; the author, 30 Nov: "what was silly is now actually worth pursuing ...
// experimenting still"): where the Soma Machine starts when opened without an address: THE WORLDS (the default) or
// THE VESSEL (ship.html, the dock). The choice is kept in the browser; index.html's first script acts on it.

export const START_KEY = 'soma-start';

export function startChoice() {
  try { return localStorage.getItem(START_KEY) === 'vessel' ? 'vessel' : 'worlds'; } catch { return 'worlds'; }
}

export function setStart(choice) {
  try { localStorage.setItem(START_KEY, choice === 'vessel' ? 'vessel' : 'worlds'); } catch { /* not kept */ }
}
