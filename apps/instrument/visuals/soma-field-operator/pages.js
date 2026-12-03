// pages.js: THE MAP of the Soma Machine (ISS-150; the author, 1 Dec: "the whole app needs structure ... suddenly there is
// mini golf and???"). Four sections; every place and every page in exactly one; a room (mini golf, the cathedral, the
// cockpit) said as a room of its place. One list for everything that names places: the main app's PLACES ▾ and its
// top bar (explorer.js, main.js), every page's strip (pagenav.js) and the look's accent per section (theme.js).
//   stops   the main app's places (explorer.js STOPS), each with its rooms: [place key, label] (data-place stop:key)
//   pages   the separate pages: [href, label, rooms?], a room [href, label]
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
      ['changing.html', 'THE CHANGING ROOM'], ['cymatics.html', 'CYMATICS']] },
  { id: 'mind', name: 'THE MIND', short: 'MIND',
    stops: [
      { stop: 'network', title: 'MEMORY', note: 'memory as a network' },
      { stop: 'thought', title: 'THOUGHT', rooms: [['hall', 'MIND CHAMBER'], ['choices', 'THE COURSE']], note: 'the chamber: back to the hall · the way up · the course · memory · the limbic hinge' },
      { stop: 'landscape', title: 'LANDSCAPE', rooms: [['golf', 'MINI GOLF']], note: 'the energy landscape; the mini golf: six basins and the ways between' },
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
      ['wormhole.html', 'THE WORMHOLE'], ['sim.html', 'THE SIMULATOR']] },
  { id: 'machine', name: 'THE MACHINE', short: 'MACHINE',
    stops: [
      { stop: 'score', title: 'SCORE', note: 'the score: telemetry over time' },
    ],
    // the Engine Room and its neighbours are screen roles of the main app (screens.js), not pages of their own
    pages: [['index.html?screen=engine', 'THE ENGINE ROOM', [['index.html?screen=maintenance', 'THE MAINTENANCE DECK'],
      ['index.html?screen=usc', 'USC: THE CLAIMS'], ['tiles.html', 'THE TILES']]],
      ['ship.html', 'THE VESSEL', [['ship.html?view=cockpit', 'THE COCKPIT']]], ['sideways.html', 'SIDEWAYS'],
      ['chart.html', 'THE CHART TABLE'], ['keys.html', 'THE KEYS'], ['overview.html', 'THE OVERVIEW']] },
];

// the pages by section, for the strip: [section name, [[href, label], ...]], a room after its page
export const GROUPS = MAP.map(s => [s.name, s.pages.flatMap(([href, label, rooms]) => [[href, label], ...(rooms ?? []).map(([h, l]) => [h, `› ${l}`])])]);
// a stop's section and title
export const SECTION_OF_STOP = Object.fromEntries(MAP.flatMap(s => s.stops.map(x => [x.stop, s.id])));
export const STOP_TITLE = Object.fromEntries(MAP.flatMap(s => s.stops.map(x => [x.stop, x.title])));
