// start.js: START (ISS-145 phase 5; the author, 30 Nov: "what was silly is now actually worth pursuing ...
// experimenting still"): where the Soma Machine starts when opened without an address: THE WORLDS (the default),
// THE VESSEL (ship.html, the dock), THE CHANGING ROOM (changing.html; the author, 1 Dec) or THE COCKPIT (ship.html's 3D
// cockpit; the author, 3 Dec: "make this the first screen into the app, controlled in settings") or THE MAIN MENU (menu.html,
// the default since 7 Dec, after the splash: JOURNEY, FIELD ATLAS, ROOMS, SETTINGS; ISS-160). The choice is kept in the browser;
// index.html's first script acts on it.

export const START_KEY = 'soma-start';
export const STARTS = ['menu', 'worlds', 'vessel', 'changing', 'cockpit'];
export const START_NAMES = { menu: 'MAIN MENU', worlds: 'THE WORLDS', vessel: 'THE VESSEL', changing: 'THE CHANGING ROOM', cockpit: 'THE COCKPIT' };

export function startChoice() {
  // HANGAR (6 Dec) was split into JOURNEY and the FIELD ATLAS, after the MAIN MENU (7 Dec): a stored HANGAR is the menu
  try { const s = localStorage.getItem(START_KEY); return STARTS.includes(s) ? s : 'menu'; } catch { return 'menu'; }
}

export function setStart(choice) {
  try { localStorage.setItem(START_KEY, STARTS.includes(choice) ? choice : 'menu'); } catch { /* not kept */ }
}

/** The next choice, for the setting's one button. */
export const nextStart = choice => STARTS[(STARTS.indexOf(choice) + 1) % STARTS.length];
