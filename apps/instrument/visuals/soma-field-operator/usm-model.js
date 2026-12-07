// usm-model.js: the USM's model in the app (ISS-160): public/model/usm.json (registry/usm.yaml, decided in Lean:
// UsmModel.lean, written by `lake exe usm`). One read, shared by HANGAR, the cockpit's journeys and whatever shows a
// place: the app keeps no list of its own of what exists (THE RULES, 7).
export const usm = await fetch(new URL('./model/usm.json', document.baseURI)).then(r => r.json());

/** A place by its code: the 4D places, then the mind's (modelled later, but already flown through). */
export const placeByCode = Object.fromEntries([...(usm.later ?? []).filter(p => p.code), ...usm.places].map(p => [p.code, p]));

/** A place as the cockpit's waypoint (the shape route-default.js and MY ROUTE use): its level, its stop and room from
    its explorer address, a world from a page's `world=`, the 3D chamber drawn outside the canopy. */
export function waypoint(p) {
  const stop = p.addresses.find(a => a.startsWith('index.html#'));
  const chamber = p.addresses.find(a => a.startsWith('cockpit:'));
  const extra = stop ? stop.split('#')[1].split('&').filter(kv => !kv.startsWith('level=')).join('&') : '';
  const world = p.addresses.map(a => a.match(/[?&]world=(t\d)/)?.[1]).find(Boolean);
  const view = [`level=${p.level}`, extra, world ? `world=${world}` : ''].filter(Boolean).join('&');
  return { view, label: p.name, ...(chamber ? { chamber: chamber.slice('cockpit:'.length) } : {}), code: p.code };
}
