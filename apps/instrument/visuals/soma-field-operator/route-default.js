// route-default.js: the route the cockpit loads when there is none (the author, 3 Dec: "for now, for testing, so it's
// quick ... start with biology in mind ... in the most visually stunning place from the 3D catalogue, e.g. the brain, and
// go to the second most stunning"). Copilot's pick from the 3D places (the author to change): the brain's CATHEDRAL, the
// ventricles as a nave lit from within (cathedral3d.js), then down a floor to the NEURON's SOMA, its hall of dendrites
// and the sea below the threshold (atrium3d.js). A waypoint is a view: its floor (level=), its place (voyage= and a
// room), and a label for the domes and the EFB.
export const DEFAULT_ROUTE = {
  id: 'biology-1',
  name: 'BIOLOGY · THE BRAIN TO THE NEURON',
  start: { view: 'level=whole-brain-cemi&voyage=brain&cave=1', label: 'THE CATHEDRAL · THE BRAIN' },
  waypoints: [
    { view: 'level=cellular-synaptic&voyage=neuron&hall=1', label: 'THE SOMA · THE NEURON' },
  ],
};
