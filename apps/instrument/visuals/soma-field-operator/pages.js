// pages.js: THE MAP of the Soma Machine (ISS-150; the author, 1 Dec: "the whole app needs structure ... suddenly there is
// mini golf and???"). Five sections; every place and every page in exactly one (3 Dec, held against the Cyc overview,
// sherlock/AnyMap: THE MACHINE kept its scenes, the score and the vessel, and THE TOOLS took the pages that show no
// place, which rightly have no class; the 21 levels are the fifth axis, THE SCALE, across all of them: LEVELS below); a room (mini golf, the cathedral, the
// cockpit) said as a room of its place. One list for everything that names places: the main app's PLACES ▾ and its
// top bar (explorer.js, main.js), every page's strip (pagenav.js) and the look's accent per section (theme.js).
//   stops   the main app's places (explorer.js STOPS), each with its rooms: [place key, label] (data-place stop:key)
//   pages   the separate pages: [href, label, rooms?], a room [href, label]
// and THE ROOMS, below: the vessel's 13, from the model; and THE CHAMBERS, the places' own inner spaces
import { VESSEL_ROOMS } from './generated/vessel-rooms.js';

export const MAP = [
  { id: 'body', name: 'THE BODY', short: 'BODY',
    stops: [
      { stop: 'human', title: 'HUMAN', note: 'home: the whole body as one field' },
      { stop: 'body', title: 'BODY', rooms: [['hall', 'THE HEART']], note: 'the heart: the way in · the body · the bloodstream · the ureter · the human' },
      { stop: 'wayin', title: 'WAY IN', note: 'blood in: heart to brain' },
      { stop: 'tunnel', title: 'WAY UP', note: 'signal up: body to cortex' },
      { stop: 'ureter', title: 'URETER' },
      { stop: 'brain', title: 'BRAIN', rooms: [['hall', 'GREAT HALL'], ['palace', 'MIND PALACE'], ['cave', 'CATHEDRAL']], note: 'the hall: limbic gate › mind chamber · the way up · the palace · the cathedral · the arteries' },
      { stop: 'limbic', title: 'LIMBIC', note: 'the hinge between body and mind' },
      { stop: 'neuron', title: 'NEURON', rooms: [['hall', 'THE SOMA']], note: 'the soma: axon hillock · dendrites › memory · sub-threshold sea › thought · up to the hall' },
    ],
    pages: [['bodymap.html', 'THE BODY MAP'], ['voyage.html', 'THE VOYAGE'], ['aura.html', 'THE FIELD AROUND YOU'],
      ['changing.html', 'THE CHANGING ROOM'], ['cymatics.html', 'CYMATICS'], ['filaments.html?preset=cell', 'THE CELL'],
      ['filaments.html?preset=neurons', 'THE NEURONS'], ['filaments.html?preset=bone', 'THE BONE'],
      ['filaments.html?preset=cytoplasm', 'THE CYTOPLASM']] },
  { id: 'mind', name: 'THE MIND', short: 'MIND',
    stops: [
      { stop: 'network', title: 'MEMORY', note: 'memory as a network' },
      { stop: 'thought', title: 'THOUGHT', rooms: [['hall', 'MIND CHAMBER'], ['choices', 'THE COURSE']], note: 'the chamber: back to the hall · the way up · the course · memory · the limbic hinge' },
      { stop: 'landscape', title: 'LANDSCAPE', rooms: [['golf', 'THE VALLEYS']], note: 'the energy landscape; the valleys: six basins and the ways between' },
      { stop: 'dyad', title: 'DYAD', note: 'two people, coupled' },
    ],
    pages: [['thoughts.html', 'THE THOUGHTS IN THE BRAIN'], ['graph.html', 'THE DEVELOPMENT GRAPH'], ['board.html', 'THE BOARD']] },
  { id: 'worlds', name: 'THE WORLDS', short: 'WORLDS',
    stops: [
      { stop: 'worlds', title: 'THE WORLDS', note: 'all the places, each under its glass: the map' },
      { stop: 'flight', title: 'FLY', note: 'fly the scales' },
    ],
    pages: [['terrain.html', 'GLARUS'], ['sky.html', 'THE SKY'], ['moon.html?world=t1', 'T-1 · MOON'],
      ['planet.html?world=t2', 'T-2 · PLANET'], ['planet.html?world=t3', 'T-3 · GIANT'], ['small.html?world=t4', 'T-4 · ASTEROID'],
      ['small.html?world=t5', 'T-5 · COMET'], ['system.html', 'T-0 · SYSTEM'], ['deep.html', 'D · DEEP SKY'],
      ['wormhole.html', 'THE WORMHOLE'], ['sim.html', 'THE SIMULATOR'], ['filaments.html?preset=web', 'THE COSMIC WEB'],
      ['filaments.html?preset=delta', 'THE DELTA'], ['filaments.html?preset=voids', 'THE VOIDS'],
      ['filaments.html?preset=nebula', 'THE NEBULA']] },
  { id: 'machine', name: 'THE MACHINE', short: 'MACHINE',
    stops: [
      { stop: 'score', title: 'SCORE', note: 'the score: telemetry over time' },
    ],
    pages: [['menu.html', 'MAIN MENU'], ['journey.html', 'JOURNEY'], ['atlas.html', 'FIELD ATLAS'], ['ship.html', 'THE VESSEL', [['ship.html?view=cockpit&rest=1', 'THE COCKPIT']]]] },
  { id: 'tools', name: 'THE TOOLS', short: 'TOOLS',
    stops: [],
    // the Engine Room and its neighbours are screen roles of the main app (screens.js), each opening in its own window
    pages: [['index.html?screen=engine', 'THE ENGINE ROOM', [['index.html?screen=maintenance', 'THE MAINTENANCE DECK'],
      ['index.html?screen=usc', 'USC: THE CLAIMS'], ['tiles.html', 'THE TILES']]],
      ['chart.html', 'THE CHART TABLE'], ['library.html', 'THE LIBRARY'], ['efb.html', 'THE EFB'], ['keys.html', 'THE KEYS'], ['sideways.html', 'SIDEWAYS'],
      ['overview.html', 'THE OVERVIEW']] },
];
// THE SCALE (3 Dec): the fifth axis, the 21 levels, largest first, as the ELEVATOR lists them; each a link to the level
// view at that floor (leaving the place: page-windows.js reads an empty `voyage=` as none)
export const scaleLink = id => `index.html#level=${id}&voyage=`;

// the pages by section, for the strip: [section name, [[href, label], ...]], a room after its page
export const GROUPS = MAP.map(s => [s.name, s.pages.flatMap(([href, label, rooms]) => [[href, label], ...(rooms ?? []).map(([h, l]) => [h, `› ${l}`])])]);
// a stop's section and title
export const SECTION_OF_STOP = Object.fromEntries(MAP.flatMap(s => s.stops.map(x => [x.stop, s.id])));
export const STOP_TITLE = Object.fromEntries(MAP.flatMap(s => s.stops.map(x => [x.stop, x.title])));

// THE ROOMS (ISS-160, the author, 7 Dec: one list, the model's): the vessel's 14 rooms, each with its doors, from
// registry/usm.yaml (generated/vessel-rooms.js). A room opened by an event opens in the main app (index.html?room=ID).
const doorHref = (room, at) => (at.startsWith('event:') ? `index.html?room=${room.id}` : at);
export const ROOMS = VESSEL_ROOMS.map(r => ({ id: r.id, name: r.name, note: r.say, opens: r.opens,
  doors: r.doors.map(([at, name]) => [doorHref(r, at), name]) }));
// THE CHAMBERS (7 Dec: not rooms; rooms are the vessel's): the places' own inner spaces (the great hall, the mind palace,
// the valleys ...) and the pages' own, [href, label, where it is], as THE MAP lists them
export const CHAMBERS = MAP.flatMap(s => [
  ...s.stops.flatMap(x => (x.rooms ?? []).map(([pl, label]) => [`index.html#voyage=${x.stop}&${pl}=1`, label, x.title])),
  ...s.pages.flatMap(([, page, rooms]) => (rooms ?? []).map(([href, label]) => [href, label, page]))]);
