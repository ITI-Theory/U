// route-default.js: the cockpit's expeditions (ISS-158, ISS-160). WHAT they visit is the model's: the journeys of
// registry/usm.yaml (by place code, checked in Lean: UsmModel.lean), each place's view, chamber and name from the model
// (usm-model.js). HOW they are flown stays here, the renderer's: the PACE of each stop, its CRUISE (how long the ship
// moves through that place, s), its SPEED (units a second; the approach to the next televator half as fast again) and
// its APPROACH (s, 20 by default). Flown by cockpit3d.js's tour: cruise, an ILS approach to the televator, the jump.
//   THE GRAND TOUR (the author, 4 Dec 00:50: "a real journey, of what looks best in our system ... get the speed right in
//   each section"): from the largest to the smallest, a generator's world at every stop, about seven minutes.
//   THE MAGICAL TRIP (4 Dec 01:20: "inside the brain to inside the lungs ... those cool neon chambers"): the explorer's
//   chambers in turn, a doorway between them on one level, a televator where the level changes, the voyage at the end.
// EXPEDITIONS (4 Dec 03:00, after Human Universe, Madrid 2026): each journey an expedition, numbered from its name.
import { usm, placeByCode, waypoint } from './usm-model.js';

const PACE = {
  grand: {
    'CW-WEB': { cruise: 24, speed: 5 }, 'CF-VOI': { cruise: 20, speed: 6 }, 'GD-NEB': { cruise: 22, speed: 4 },
    'PL-T02': { cruise: 20, speed: 1.2 }, 'GE-DLT': { cruise: 20, speed: 3 }, 'HV-BON': { cruise: 20, speed: 3 },
    'WB-NRN': { cruise: 26, speed: 4 }, 'CS-CEL': { cruise: 24, speed: 3 }, 'MO-CYT': { cruise: 22, speed: 2 },
  },
  magic: {
    'WB-HAL': { cruise: 24 }, 'WB-CAV': { cruise: 30, approach: 12 }, 'WB-NEO': { cruise: 26, approach: 12 },
    'WB-MND': { cruise: 22, approach: 12 }, 'HV-BLD': { cruise: 25 }, 'HV-HRT': { cruise: 24, approach: 12 },
    'HV-LUL': { cruise: 80, approach: 12 },
  },
};
// the ids the routes had before the model held them: a stored route made from them is still recognised as a default
const IDS = { grand: 'grand-tour-1', magic: 'magic-trip-1' };

function route(j) {
  const pts = j.stops.map(code => ({ ...waypoint(placeByCode[code]), ...(PACE[j.id]?.[code] ?? { cruise: 22 }) }));
  return { id: IDS[j.id] ?? j.id, key: j.id, expedition: j.name.match(/EXPEDITION (\d+)/)?.[1] ?? '', name: j.name, start: pts[0], waypoints: pts.slice(1) };
}

export const ROUTES = usm.journeys.map(route);
export const DEFAULT_ROUTE = ROUTES.find(r => r.key === 'grand') ?? ROUTES[0];
export const MAGIC_ROUTE = ROUTES.find(r => r.key === 'magic');
/** Defaults that came before: a stored route made only of them is replaced by this one. */
export const OLD_DEFAULTS = ['biology-1'];