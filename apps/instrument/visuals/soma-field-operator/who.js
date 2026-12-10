// who.js: the three users (ISS-108, author 16 Oct). After the splash a small screen asks who
// you are: U (blue, left: anyone, universal; monsters live here; first a companion to the Field
// Atlas) or THE SCIENTIST (red, right: everything at a high level; first a companion to the
// papers). Kept in this browser only. The third, ROOTED, is gone (ISS-095, the author 10 Dec: "it just
// adds a barrier"): every feature is visible to both, a show feature labelled ART, and the author's
// extras are RICE's (rice.js), a setting.

import { users } from './generated/app-data.js';

// the profiles, their names and companions: registry/users.yaml (generate.py resolves the links)
const fromRegistry = id => ({ id, ...users[id], companion: users[id]?.companion?.name ?? '', links: users[id]?.companion?.items ?? [] });
export const PROFILES = { u: fromRegistry('u'), scientist: fromRegistry('scientist') };
// names that differ by who you are (the ids never change)
const NAMES = { u: users.u?.names ?? {}, scientist: users.scientist?.names ?? {} };
// your companion now (THE GUIDE shows it)
export function companion() { return profile(); }
const KEY = 'soma-who';

const read = k => { try { return localStorage.getItem(k); } catch { return null; } };
const write = (k, v) => { try { if (v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch { /* private mode */ } };
const tell = () => globalThis.dispatchEvent?.(new CustomEvent('soma-who', { detail: { who: who() } }));

export function who() { const w = read(KEY); return PROFILES[w] ? w : null; }
export function profile() { return PROFILES[who() ?? 'u']; }
export function setWho(id) { if (!PROFILES[id]) return; write(KEY, id); tell(); }
export function placeName(key) { return NAMES[who() ?? 'u'][key] ?? key; }
