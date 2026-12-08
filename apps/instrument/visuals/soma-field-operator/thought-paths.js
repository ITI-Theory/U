// thought-paths.js: A THOUGHT AS A PATH (ISS-162; P25, "A thought as a path"). A thought is a chain of concepts from a
// to p, each step a typed relation, with no word needed at any step; its stress, the cost of moving down it, sits at
// its end, along the way, or both (the action S = the integral of L + Phi). The author, 8 Dec: "def want to fly through
// thoughts ... can it be just another waypoint, but maybe collapsing the inner route?"
// THE CONCEPTS: anymap.json's paths, OpenCyc kind-of chains read from NextKB and checked in Lean (sherlock AnyMap). Two
// concepts join through their nearest shared kind: up from a ("is a kind of") to it, then down to p ("has the kind").
// A thought waypoint in MY ROUTE (soma-route): { view: 'thought=A~P', thought: { chain, where, amount }, label }.
// The stress is set on the waypoint's own knob, never read from a sensor (none is needed).

export const WHERE = [['end', 'AT THE END'], ['along', 'ALONG THE WAY'], ['both', 'BOTH']];

// a CycL name as words: LimbicSystem -> limbic system, EnduringThing-Localized -> enduring thing localized
export const words = name => String(name).replace(/-/g, ' ').replace(/([a-z0-9])([A-Z])/g, '$1 $2').replace(/([A-Z]+)([A-Z][a-z])/g, '$1 $2').toLowerCase();

// the chain between two concepts, given each concept's kind-of path to the root (paths[c] = [c, kind, ..., root]):
// [{ concept, rel }] where rel is how this concept is reached from the one before ('' for the first)
export function chainBetween(paths, a, p) {
  const up = paths[a], down = paths[p];
  if (!up || !down) return null;
  if (a === p) return [{ concept: a, rel: '' }];
  const shared = up.find(c => down.includes(c));
  if (!shared) return null;
  const rise = up.slice(0, up.indexOf(shared) + 1);
  const fall = down.slice(0, down.indexOf(shared)).reverse();
  return [...rise.map((c, i) => ({ concept: c, rel: i ? 'is a kind of' : '' })),
    ...fall.map(c => ({ concept: c, rel: 'has the kind' }))];
}

// the stress on each link (n = links = chain length - 1), each 0..1: at the end, all on the last link (Phi);
// along the way, the same on every link (the integral of L); both, half along and the full amount at the end
export function linkStress(n, where = 'along', amount = 0.5) {
  const a = Math.max(0, Math.min(1, Number(amount) || 0));
  if (n <= 0) return [];
  return Array.from({ length: n }, (_, i) => {
    const last = i === n - 1;
    if (where === 'end') return last ? a : 0;
    if (where === 'both') return last ? a : a / 2;
    return a;
  });
}
export const action = ls => ls.reduce((s, x) => s + x, 0);

export const isThought = step => Boolean(step?.thought?.chain?.length);

// a thought as a route step
export function thoughtStep(chain, where = 'along', amount = 0.5, from = 'efb') {
  const a = chain[0].concept, p = chain[chain.length - 1].concept;
  return { view: `thought=${a}~${p}`, label: `${words(a)} → ${words(p)}`, thought: { chain, where, amount: Math.max(0, Math.min(1, Number(amount) || 0)) }, from };
}

let loaded = null;
// the concepts the app holds (anymap.json's paths), sorted by their words
export function loadConcepts(url = './model/anymap.json') {
  loaded ??= fetch(url).then(r => r.json()).then(d => {
    const paths = d.paths ?? {};
    return { paths, concepts: Object.keys(paths).sort((x, y) => words(x).localeCompare(words(y))), source: d.source ?? '' };
  });
  return loaded;
}
