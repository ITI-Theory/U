// layout-tree.js (ISS-143): a layout is a tree, one language for panels, windows, outside apps and
// (later) devices. A leaf is a view (VIEWS below: a Soma Machine view, or `app:<name>`, an outside
// app such as Ableton Live); a split lays its children side by side (h) or stacked (v), each with a
// weight. Written as a string, which is also the screen reference (?wm=...):
//   v(cockpit,h(level,thought))        the outside view on top, the level and the thought beneath
//   v(cockpit*2,h(level,app:ableton))  the same, the top twice as tall, Ableton beside the level
//   h(level,thought@tablet1)           a leaf on another device: `view@device` (a tablet that joined the relay
//                                      with ?device=tablet1): sent there, not placed here
//   v(cockpit,level{h(field*2,v(controls,sherlock))})  tiling inside a tile: `leaf{tree}`, the same language,
//                                      read only by the leaf's owner (the Soma Machine docks its panels so,
//                                      `field` the canvas left clear: panels.js; an outside app its own splits)
//   spiral(cockpit,level,thought,body)  the snake: each view half of what is left, coiling inwards (`dwindle(...)`:
//                                      the same without turning); written out as h/v splits
// Three renderers read the same tree: PANELS (tiles.html, frames in one page), WINDOWS (browser
// windows placed on this screen) and TILING (the bridge places real windows, outside apps too).
// Pure: no DOM, so the check runs it in Node (scripts/wm-check.mjs).

/** The views a leaf can name. `screen` is screens.js's role; `view` the hash; `link`: `shared` follows
 *  the place shown in the other windows, `mood` shares only the field (each keeps its own place). */
export const VIEWS = {
  cockpit: { title: 'THE OUTSIDE VIEW', screen: 'cockpit', link: 'shared' },
  level: { title: 'THE LEVEL', screen: 'level', link: 'shared' },
  human: { title: 'YOU (THE JELLYFISH HUMAN)', view: 'voyage=human&dim=11&phi=0.6', link: 'mood' },
  thought: { title: 'WHAT YOU ARE THINKING', view: 'voyage=thought&dim=11&phi=0.6', link: 'mood' },
  body: { title: 'WHAT YOUR BODY FEELS', view: 'voyage=body&dim=4&phi=0.6', link: 'mood' },
  score: { title: 'THE SCORE', view: 'voyage=score&dim=11&st=0.45&kv=0.1&kc=mind', link: 'mood' },
  limbic: { title: 'THE LIMBIC HINGE', view: 'level=whole-brain-cemi&voyage=limbic&dim=8&phi=0.6', link: 'mood' },
  engine: { title: 'THE ENGINE ROOM', screen: 'engine', link: 'shared' },
  maintenance: { title: 'MAINTENANCE', screen: 'maintenance', link: 'shared' },
  usc: { title: 'USC: THE CLAIMS AND THEIR STATES', screen: 'usc', link: 'shared' },
  'app:ableton': { title: 'ABLETON LIVE', app: 'ableton' },
  'app:spaceengine': { title: 'SPACEENGINE', app: 'spaceengine' },
  'app:obs': { title: 'OBS', app: 'obs' },
  'app:nvim': { title: 'NEOVIM', app: 'nvim' },
};

/** Named layouts, as trees: the author's of 28 Nov, ISS-069's three profiles for one screen, ISS-132's form factors.
 * A tour step may switch to one (`layout: desk`; tour.js, generate.py read these names). */
export const LAYOUTS = {
  desk4k: { title: 'OUTSIDE VIEW + LEVEL + THOUGHT', tree: 'v(cockpit,h(level,thought))' },
  music: { title: 'WITH ABLETON', tree: 'v(cockpit,h(h(level*2,app:ableton),thought))' },
  invertedT: { title: 'INVERTED T', tree: 'v(level*2,h(engine,level,cockpit))' },
  sim: { title: 'SIMULATOR', tree: 'v(level*2,h(cockpit,level,engine))' },
  desk: { title: 'THE DAY (THE DESK)', tree: 'v(human*2,h(thought,body,score))' },
  // ISS-132's form factors as trees (best guess): a phone shows one view; a tablet in landscape the level and the thought
  tablet: { title: 'TABLET', tree: 'h(level*2,thought)' },
  phone: { title: 'PHONE (ONE VIEW)', tree: 'level' },
  // the author, 29 Nov: nine panels, big to small, coiled like a snake (best guess for the nine, easy to change)
  snake: { title: 'THE SNAKE (NINE, COILED)', tree: 'spiral(cockpit,level,thought,human,body,score,limbic,usc,engine)' },
};

const NAME = /^[a-z0-9][a-z0-9:-]*/;
const DEVICE = /^@([a-z0-9][a-z0-9-]{0,23})/;

/** The snake (the author, 29 Nov: "9 panels big to small like a coiled snake"): each view takes half of what is
 *  left. `spiral` turns as it goes (left, top, right, bottom, inwards, clockwise: bspwm's and Hyprland's spiral);
 *  `dwindle` always puts the new half on the same side. Expanded to plain h/v splits, so every renderer has it. */
export function coil(views, kind = 'spiral', depth = 0) {
  if (views.length === 1) return views[0];
  const head = views[0];
  const rest = coil(views.slice(1), kind, depth + 1);
  rest.w = 1;
  const before = kind === 'dwindle' || depth % 4 < 2;
  return { split: depth % 2 === 0 ? 'h' : 'v', kids: before ? [head, rest] : [rest, head] };
}

/** Parse a tree string. Throws on a malformed string, naming where. */
export function parse(text) {
  const s = String(text).replace(/\s+/g, '');
  let i = 0;
  const fail = what => { throw new Error(`layout: ${what} at ${i} in "${s}"`); };
  const weight = () => {
    if (s[i] !== '*') return 1;
    i++;
    const m = /^\d+(\.\d+)?/.exec(s.slice(i));
    if (!m) fail('a weight after *');
    i += m[0].length;
    const w = Number(m[0]);
    if (!(w > 0)) fail('a positive weight');
    return w;
  };
  const node = () => {
    const m = NAME.exec(s.slice(i));
    if (!m) fail('a view or h( or v(');
    if ((m[0] === 'spiral' || m[0] === 'dwindle') && s[i + m[0].length] === '(') {
      const kind = m[0];
      i += kind.length + 1;
      const kids = [];
      for (;;) {
        const kid = node();
        kid.w = weight();
        kids.push(kid);
        if (s[i] === ',') { i++; continue; }
        if (s[i] === ')') { i++; break; }
        fail(', or )');
      }
      return coil(kids, kind);
    }
    if ((m[0] === 'h' || m[0] === 'v') && s[i + 1] === '(') {
      const split = m[0];
      i += 2;
      const kids = [];
      for (;;) {
        const kid = node();
        kid.w = weight();
        kids.push(kid);
        if (s[i] === ',') { i++; continue; }
        if (s[i] === ')') { i++; break; }
        fail(', or )');
      }
      return { split, kids };
    }
    i += m[0].length;
    const leaf = { view: m[0] };
    if (s[i] === '{') {
      i++;
      leaf.inside = node();
      leaf.inside.w = weight();
      if (s[i] !== '}') fail('}');
      i++;
    }
    const d = DEVICE.exec(s.slice(i));
    if (d) { i += d[0].length; leaf.device = d[1]; }
    return leaf;
  };
  const root = node();
  root.w = weight();
  if (i !== s.length) fail('the end');
  return root;
}

const fmtW = w => (w === 1 || w === undefined ? '' : `*${+w.toFixed(3)}`);

/** The string of a tree (the inverse of parse, weights rounded to three places). */
export function print(node) {
  if (node.view) return node.view + (node.inside ? `{${print(node.inside)}${fmtW(node.inside.w)}}` : '') + (node.device ? `@${node.device}` : '');
  return `${node.split}(${node.kids.map(k => print(k) + fmtW(k.w)).join(',')})`;
}

/** The tiles: each leaf with its rectangle inside `box` (default the unit square), its path (child
 *  indices from the root) and a stable id (the view, numbered from the second of the same view on). */
export function tiles(root, box = { x: 0, y: 0, w: 1, h: 1 }) {
  const out = [];
  const seen = {};
  const walk = (node, b, path) => {
    if (node.view) {
      seen[node.view] = (seen[node.view] ?? 0) + 1;
      const id = seen[node.view] === 1 ? node.view : `${node.view}-${seen[node.view]}`;
      out.push({ id, view: node.view, ...(node.device ? { device: node.device } : {}), ...(node.inside ? { inside: print(node.inside) } : {}), path, ...b });
      return;
    }
    const total = node.kids.reduce((a, k) => a + (k.w ?? 1), 0);
    let at = 0;
    node.kids.forEach((k, n) => {
      const f = (k.w ?? 1) / total;
      const kb = node.split === 'h'
        ? { x: b.x + at * b.w, y: b.y, w: f * b.w, h: b.h }
        : { x: b.x, y: b.y + at * b.h, w: b.w, h: f * b.h };
      at += f;
      walk(k, kb, [...path, n]);
    });
  };
  walk(root, box, []);
  return out;
}

const clone = node => JSON.parse(JSON.stringify(node));
const at = (root, path) => path.reduce((n, k) => n.kids[k], root);

/** The borders between neighbouring children (what a gutter drags): the split's path and box, the
 *  index of the child before the border, its direction, and where the border lies (a fraction). */
export function borders(root, box = { x: 0, y: 0, w: 1, h: 1 }) {
  const out = [];
  const walk = (node, b, path) => {
    if (node.view) return;
    const total = node.kids.reduce((a, k) => a + (k.w ?? 1), 0);
    let acc = 0;
    node.kids.forEach((k, n) => {
      const f = (k.w ?? 1) / total;
      const kb = node.split === 'h'
        ? { x: b.x + acc * b.w, y: b.y, w: f * b.w, h: b.h }
        : { x: b.x, y: b.y + acc * b.h, w: b.w, h: f * b.h };
      acc += f;
      if (n < node.kids.length - 1) {
        out.push({ path, index: n, split: node.split, box: b,
          at: node.split === 'h' ? b.x + acc * b.w : b.y + acc * b.h });
      }
      walk(k, kb, [...path, n]);
    });
  };
  walk(root, box, []);
  return out;
}

/**
 * Add a view, as a tiling window manager would.
 * rule 'stack' (the default): the first tile is the main one, on top; the others share the row
 *   beneath it, so a new view joins that row ("add a thought: the bottom splits to three").
 * rule 'split': split the tile at `target` (a path); the new view takes `share` of it (default 1/2),
 *   beside it if the tile is wider than tall (`aspect`, width over height, default 16/9), else beneath.
 */
export function add(root, view, { rule = 'stack', target = null, share = 0.5, aspect = 16 / 9 } = {}) {
  const t = clone(root);
  if (rule === 'split') {
    const path = target ?? [];
    const old = at(t, path);
    const b = tiles(t).find(x => x.path.join() === path.join()) ?? { w: 1, h: 1 };
    const wide = b.w * aspect >= b.h;
    const w = old.w ?? 1;
    const leaf = { split: wide ? 'h' : 'v', w, kids: [{ ...old, w: 1 - share }, { view, w: share }] };
    if (!path.length) { delete leaf.w; return leaf; }
    at(t, path.slice(0, -1)).kids[path.at(-1)] = leaf;
    return t;
  }
  if (t.view) return { split: 'v', kids: [{ view: t.view, w: 1 }, { view, w: 1 }] };
  if (t.split === 'v' && t.kids.length === 2) {
    const row = t.kids[1];
    if (row.split === 'h') row.kids.push({ view, w: 1 });
    else t.kids[1] = { split: 'h', w: row.w ?? 1, kids: [{ ...row, w: 1 }, { view, w: 1 }] };
    return t;
  }
  return { split: 'v', kids: [{ ...t, w: 1 }, { view, w: 1 }] };
}

/** Remove the tile at `path`; a split left with one child is replaced by it. */
export function remove(root, path) {
  if (!path.length) return null;
  const t = clone(root);
  const parent = at(t, path.slice(0, -1));
  parent.kids.splice(path.at(-1), 1);
  const collapse = node => {
    if (node.view) return node;
    node.kids = node.kids.map(collapse);
    if (node.kids.length === 1) return { ...node.kids[0], w: node.w ?? 1 };
    return node;
  };
  return collapse(t);
}

/** Move the border after child `index` of the split at `path` by `delta` (a fraction of the split). */
export function resize(root, path, index, delta) {
  const t = clone(root);
  const node = at(t, path);
  const a = node.kids[index], b = node.kids[index + 1];
  if (!a || !b) return t;
  const total = node.kids.reduce((s, k) => s + (k.w ?? 1), 0);
  const pair = (a.w ?? 1) + (b.w ?? 1);
  const min = 0.05 * total;
  const aw = Math.min(pair - min, Math.max(min, (a.w ?? 1) + delta * total));
  a.w = aw;
  b.w = pair - aw;
  return t;
}

/** A view's address: the Soma Machine with its role and hash, `tile` naming the window (its title is
 *  `USM · <tile>`, so a tiling manager can find it). Outside apps have none. */
export function viewUrl(base, tile) {
  const v = VIEWS[tile.view];
  if (!v || v.app) return null;
  const url = new URL('./index.html', base);
  if (v.screen && v.screen !== 'level') url.searchParams.set('screen', v.screen);
  if (v.link === 'mood') url.searchParams.set('link', 'mood');
  url.searchParams.set('tile', tile.id);
  if (tile.inside) url.searchParams.set('inside', tile.inside);
  if (v.view) url.hash = v.view;
  return url.toString();
}

/** A device's view, as the relay carries it (`type: 'tile'`): the device builds the address on its own origin. */
export function tileMessage(tile) {
  const v = VIEWS[tile.view];
  if (!v || v.app || !tile.device) return null;
  return { type: 'tile', device: tile.device, tile: tile.id, screen: v.screen ?? 'level', link: v.link ?? 'shared', hash: v.view ?? '', ...(tile.inside ? { inside: tile.inside } : {}) };
}
