// worlds.js: THE GENERATORS' REGISTRY (ISS-159; sherlock/Generators.lean is the table, public/model/generators.json its
// export). Each generator one module, two presets at the two ends of the zoom; each preset on one level. The page
// (filaments.html, the zoomable structure) and the 3D cockpit (outside the canopy at those levels) read this, not the
// modules, so a new generator is one line here.
//   filaments  filaments.js  the cell ↔ the cosmic web
//   branching  branches.js   the neurons ↔ a river delta
//   foam       foam.js       trabecular bone ↔ the cosmic voids
//   cloud      cloud.js      the cytoplasm ↔ an emission nebula
//   tubes      tubes.js      the arteries ↔ mantle plumes (on the page only: `outside: false`, the levels keep their worlds)
import { createFilamentWorld, PRESETS as FILAMENTS, holo as filamentHolo } from './filaments.js';
import { createBranchWorld, PRESETS as BRANCHES, loadNumbers, holo as branchHolo } from './branches.js';
import { createFoamWorld, PRESETS as FOAMS, holo as foamHolo } from './foam.js';
import { createCloudWorld, PRESETS as CLOUDS, holo as cloudHolo } from './cloud.js';
import { createTubeWorld, PRESETS as TUBES, holo as tubeHolo } from './tubes.js';

export const GENERATORS = [
  { id: 'filaments', file: 'filaments.js', presets: FILAMENTS, create: createFilamentWorld, holo: filamentHolo },
  { id: 'branching', file: 'branches.js', presets: BRANCHES, create: createBranchWorld, holo: branchHolo },
  { id: 'foam', file: 'foam.js', presets: FOAMS, create: createFoamWorld, holo: foamHolo },
  { id: 'cloud', file: 'cloud.js', presets: CLOUDS, create: createCloudWorld, holo: cloudHolo },
  { id: 'tubes', file: 'tubes.js', presets: TUBES, create: createTubeWorld, holo: tubeHolo },
];
/** Every preset by name: its scene's text, its level, its generator, and how to make it. */
export const WORLDS = Object.fromEntries(GENERATORS.flatMap(g => Object.entries(g.presets).map(([k, v]) => [k, { ...v, generator: g.id, file: g.file, create: o => g.create(k, o), holo: () => g.holo(k) }])));
export const createWorld = (preset, opts) => (WORLDS[preset] ?? WORLDS.cell).create(opts);
/** The preset whose world is that level's, or null. A preset with `outside: false` is on the generators' page only. */
export const worldForFloor = floorId => Object.keys(WORLDS).find(k => WORLDS[k].floor === floorId && WORLDS[k].outside !== false) ?? null;
export { loadNumbers };
