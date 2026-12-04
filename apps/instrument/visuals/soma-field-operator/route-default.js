// route-default.js: the route the cockpit loads when there is none: THE GRAND TOUR (the author, 4 Dec 00:50: "modify
// the route that is default to have a real journey, of what looks best in our system, and have it just play or stop;
// you have to get the speed right in each section"). From the largest to the smallest, each floor with a world worth the
// stop: the cosmic web, flown through; T-2, Terra, approached from space; the delta, from above; the brain's neurons,
// firing; the cell, its girders and nucleus. A waypoint is a view (level=, world=, voyage=), a label, and its CRUISE: how
// long the ship moves through that floor (s) and how fast (units a second; the approach to the next televator is half
// as fast again). Flown by cockpit3d.js's tour: cruise, an ILS approach to the televator, the jump, the next cruise.
export const DEFAULT_ROUTE = {
  id: 'grand-tour-1',
  name: 'THE GRAND TOUR · THE COSMIC WEB TO THE CELL',
  start: { view: 'level=cosmic-web', label: 'THE COSMIC WEB', cruise: 28, speed: 5 },
  waypoints: [
    { view: 'level=planetary&world=t2', label: 'T-2 · TERRA', cruise: 22, speed: 1.2 },
    { view: 'level=geological', label: 'THE DELTA', cruise: 24, speed: 3 },
    { view: 'level=whole-brain-cemi&voyage=brain&cave=1', label: 'THE NEURONS · THE BRAIN', cruise: 30, speed: 4 },
    { view: 'level=cellular-synaptic&voyage=neuron&hall=1', label: 'THE CELL', cruise: 30, speed: 3 },
  ],
};
/** Defaults that came before: a stored route made only of them is replaced by this one. */
export const OLD_DEFAULTS = ['biology-1'];
