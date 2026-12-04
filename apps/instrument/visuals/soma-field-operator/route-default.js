// route-default.js: the route the cockpit loads when there is none: THE GRAND TOUR (the author, 4 Dec 00:50: "modify
// the route that is default to have a real journey, of what looks best in our system, and have it just play or stop;
// you have to get the speed right in each section"). From the largest to the smallest, each floor with a world worth the
// stop, every generator at both its ends: the cosmic web, flown through; the voids; a nebula; T-2, Terra, approached
// from space; the delta, from above; inside the bone; the brain's neurons, firing; the cell, its girders and nucleus;
// the crowded cytoplasm (4 Dec: the new worlds added, the cruises shortened, about seven minutes). A waypoint is a view (level=, world=, voyage=), a label, and its CRUISE: how
// long the ship moves through that floor (s) and how fast (units a second; the approach to the next televator is half
// as fast again). Flown by cockpit3d.js's tour: cruise, an ILS approach to the televator, the jump, the next cruise.
export const DEFAULT_ROUTE = {
  id: 'grand-tour-1', expedition: '01',
  name: 'EXPEDITION 01 · THE GRAND TOUR · THE COSMIC WEB TO THE MOLECULES',
  start: { view: 'level=cosmic-web', label: 'THE COSMIC WEB', cruise: 24, speed: 5 },
  waypoints: [
    { view: 'level=cosmic-filaments', label: 'THE VOIDS', cruise: 20, speed: 6 },
    { view: 'level=galactic-disc', label: 'THE NEBULA', cruise: 22, speed: 4 },
    { view: 'level=planetary&world=t2', label: 'T-2 · TERRA', cruise: 20, speed: 1.2 },
    { view: 'level=geological', label: 'THE DELTA', cruise: 20, speed: 3 },
    { view: 'level=human-vertebrate', label: 'THE BONE', cruise: 20, speed: 3 },
    { view: 'level=whole-brain-cemi&voyage=brain&cave=1', label: 'THE NEURONS · THE BRAIN', cruise: 26, speed: 4 },
    { view: 'level=cellular-synaptic&voyage=neuron&hall=1', label: 'THE CELL', cruise: 24, speed: 3 },
    { view: 'level=molecular', label: 'THE CYTOPLASM', cruise: 22, speed: 2 },
  ],
};
DEFAULT_ROUTE.key = 'grand';
// THE MAGICAL TRIP (the author, 4 Dec 01:20: "one more route at the level of the human inner: a journey from inside the
// brain to inside the lungs, a nice change of medium ... those cool neon chambers, make it a magical trip, include all
// the really cool stuff"). Through the explorer's own chambers, each outside the canopy in turn (a waypoint's
// `chamber`), a doorway between them on the same floor, a televator where the floor changes: the brain's great hall;
// down into the cathedral of its ventricles, in the cerebrospinal fluid; the neon cave inside the fractal; the mind's
// hall, where thoughts pop; up a floor into the blood, racing down a vessel; the heart's hall; then the voyage itself
// (voyage.html, its neon palette) from the heart down the pulmonary trunk into the lung, shrinking at the end into the
// alveoli, where blood meets air. The fluid, the blood, the air: three media. Interpretive places built on anatomy.
export const MAGIC_ROUTE = {
  id: 'magic-trip-1', key: 'magic', expedition: '02',
  name: 'EXPEDITION 02 · THE MAGICAL TRIP · INSIDE THE BRAIN TO INSIDE THE LUNGS',
  start: { view: 'level=whole-brain-cemi&voyage=brain&hall=1', label: 'THE GREAT HALL · THE BRAIN', chamber: 'brain-hall', cruise: 24 },
  waypoints: [
    { view: 'level=whole-brain-cemi&voyage=brain&cave=1', label: 'THE CATHEDRAL · THE VENTRICLES', chamber: 'brain-cave', cruise: 30, approach: 12 },
    { view: 'level=whole-brain-cemi&voyage=brain&neon=1', label: 'THE NEON CAVE · INSIDE THE FRACTAL', chamber: 'cave', cruise: 26, approach: 12 },
    { view: 'level=whole-brain-cemi&voyage=mind&hall=1', label: "THE MIND'S HALL", chamber: 'thought-atrium', cruise: 22, approach: 12 },
    { view: 'level=human-vertebrate&voyage=vessel', label: 'INTO THE BLOOD · AN ARTERY', chamber: 'vessel', cruise: 25 },
    { view: 'level=human-vertebrate&voyage=heart&hall=1', label: "THE HEART'S HALL", chamber: 'body-atrium', cruise: 24, approach: 12 },
    { view: 'level=human-vertebrate&voyage=lung', label: 'THE LUNGS · THE ALVEOLI', chamber: 'voyage:heart>lung-l', cruise: 80, approach: 12 },
  ],
};
// EXPEDITIONS (the author, 4 Dec 03:00, after Human Universe, Madrid 2026: a base you set out from, numbered
// expeditions behind airlock doors, a gold light tunnel between the rooms): each route is an expedition, numbered.
export const ROUTES = [DEFAULT_ROUTE, MAGIC_ROUTE];
/** Defaults that came before: a stored route made only of them is replaced by this one. */
export const OLD_DEFAULTS = ['biology-1'];
