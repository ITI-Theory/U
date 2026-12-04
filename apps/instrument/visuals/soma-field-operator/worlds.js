// worlds.js: THE GENERATORS' REGISTRY (ISS-159; sherlock/Generators.lean is the table, public/model/generators.json its
// export). Each generator one module, two presets at the two ends of the zoom; each preset on one floor. The page
// (filaments.html, the zoomable structure) and the 3D cockpit (outside the canopy at those floors) read this, not the
// modules, so a new generator is one line here.
//   filaments  filaments.js  the cell ↔ the cosmic web
//   branching  branches.js   the neurons ↔ a river delta
//   foam       foam.js       trabecular bone ↔ the cosmic voids
//   cloud      cloud.js      the cytoplasm ↔ an emission nebula
import { createFilamentWorld, PRESETS as FILAMENTS, holo as filamentHolo } from './filaments.js';
import { createBranchWorld, PRESETS as BRANCHES, loadNumbers, holo as branchHolo } from './branches.js';
import { createFoamWorld, PRESETS as FOAMS, holo as foamHolo } from './foam.js';
import { createCloudWorld, PRESETS as CLOUDS, holo as cloudHolo } from './cloud.js';

export const GENERATORS = [
  { id: 'filaments', file: 'filaments.js', presets: FILAMENTS, create: createFilamentWorld, holo: filamentHolo },
  { id: 'branching', file: 'branches.js', presets: BRANCHES, create: createBranchWorld, holo: branchHolo },
  { id: 'foam', file: 'foam.js', presets: FOAMS, create: createFoamWorld, holo: foamHolo },
  { id: 'cloud', file: 'cloud.js', presets: CLOUDS, create: createCloudWorld, holo: cloudHolo },
];
/** Every preset by name: its scene's text, its floor, its generator, and how to make it. */
export const WORLDS = Object.fromEntries(GENERATORS.flatMap(g => Object.entries(g.presets).map(([k, v]) => [k, { ...v, generator: g.id, file: g.file, create: o => g.create(k, o), holo: () => g.holo(k) }])));
export const createWorld = (preset, opts) => (WORLDS[preset] ?? WORLDS.cell).create(opts);
/** The preset whose world is that floor's, or null. */
export const worldForFloor = floorId => Object.keys(WORLDS).find(k => WORLDS[k].floor === floorId) ?? null;
export { loadNumbers };
