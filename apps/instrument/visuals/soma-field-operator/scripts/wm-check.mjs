// wm-check.mjs: the layout tree (layout-tree.js, ISS-143), the author's two examples of 28 Nov and the
// window manager's moves. Usage: node scripts/wm-check.mjs. Exit 1 on a failure.
import { parse, print, tiles, borders, add, remove, resize, viewUrl, tileMessage, LAYOUTS, VIEWS } from '../layout-tree.js';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };
const near = (a, b) => Math.abs(a - b) < 1e-9;
const rect = (t, id) => t.find(x => x.id === id);

// 1. "a 4k screen, top half my outside view, bottom left level info, bottom right my thought"
const desk = parse('v(cockpit,h(level,thought))');
let t = tiles(desk);
ok(t.length === 3, 'three tiles');
ok(near(rect(t, 'cockpit').h, 0.5) && near(rect(t, 'cockpit').w, 1), 'the outside view: the top half');
ok(near(rect(t, 'level').x, 0) && near(rect(t, 'level').y, 0.5) && near(rect(t, 'level').w, 0.5), 'the level: bottom left');
ok(near(rect(t, 'thought').x, 0.5) && near(rect(t, 'thought').w, 0.5), 'the thought: bottom right');
ok(print(desk) === 'v(cockpit,h(level,thought))', 'printed as written');

// "i add a new window ... bottom split to 3"
const three = add(desk, 'body');
t = tiles(three);
ok(print(three) === 'v(cockpit,h(level,thought,body))', `stack: ${print(three)}`);
ok(t.filter(x => near(x.y, 0.5)).every(x => near(x.w, 1 / 3)), 'the bottom row in thirds; the top unchanged');

// "add an Ableton Live window ... the window in the bottom left is split in two, 2/3 width"
const music = add(desk, 'app:ableton', { rule: 'split', target: [1, 0], share: 1 / 3 });
t = tiles(music);
ok(near(rect(t, 'level').w, 0.5 * 2 / 3) && near(rect(t, 'app:ableton').w, 0.5 / 3), 'split: the level keeps 2/3, Ableton 1/3');
ok(near(rect(t, 'thought').w, 0.5) && near(rect(t, 'cockpit').h, 0.5), 'split: the other tiles unchanged');
ok(print(parse(print(music))) === print(music), `round trip: ${print(music)}`);

// a tall tile splits beneath, a wide one beside
const tall = add(parse('h(level,thought)'), 'body', { rule: 'split', target: [1], aspect: 1 });
ok(tall.kids[1].split === 'v', 'split: a tall tile splits beneath');

// remove collapses; the root alone
const back = remove(music, [1, 0, 1]);
ok(print(back) === 'v(cockpit,h(level,thought))', `remove: ${print(back)}`);
ok(print(remove(parse('v(cockpit,level)'), [1])) === 'cockpit', 'remove: a split of one is its child');
ok(remove(parse('cockpit'), []) === null, 'remove: the last tile leaves nothing');
ok(print(add(parse('cockpit'), 'level')) === 'v(cockpit,level)', 'stack: a second view goes beneath the first');

// weights and resize
const weighted = parse('v(cockpit*2,h(level,thought))');
ok(near(rect(tiles(weighted), 'cockpit').h, 2 / 3), 'a weight: the top twice as tall');
const moved = resize(desk, [], 0, 0.1);
ok(near(rect(tiles(moved), 'cockpit').h, 0.6), 'resize: the border moves by 0.1');
ok(near(rect(tiles(resize(desk, [], 0, 2)), 'cockpit').h, 0.95), 'resize: never below 5%');

// two of the same view: distinct ids
ok(tiles(parse('h(level,level)')).map(x => x.id).join() === 'level,level-2', 'two levels: level, level-2');

// the gutters: one between the top and the row, one inside the row
const bs = borders(desk);
ok(bs.length === 2 && bs[0].split === 'v' && near(bs[0].at, 0.5) && bs[1].split === 'h' && near(bs[1].at, 0.5)
  && bs[1].path.join() === '1', 'borders: the top/bottom one at 1/2, the row\'s at 1/2');

// malformed strings say where
for (const bad of ['v(cockpit,', 'v()', 'h(level,thought)x', 'v(level*0,thought)', 'V(level)', 'h(level@,thought)', 'level{h(a,b)', 'level{}']) {
  let msg = '';
  try { parse(bad); } catch (e) { msg = e.message; }
  ok(/^layout: .* at \d+/.test(msg), `malformed "${bad}": ${msg}`);
}

// every named layout parses and names only known views
for (const [id, l] of Object.entries(LAYOUTS)) {
  const ts = tiles(parse(l.tree));
  ok(ts.every(x => VIEWS[x.view]) && near(ts.reduce((a, x) => a + x.w * x.h, 0), 1), `layout ${id}: known views, the screen covered`);
}

// addresses: a role, a mood link, the tile's name; outside apps have none
const base = 'http://127.0.0.1:5173/tiles.html';
const [cockpit, , thought] = tiles(desk);
ok(viewUrl(base, cockpit) === 'http://127.0.0.1:5173/index.html?screen=cockpit&tile=cockpit', viewUrl(base, cockpit));
ok(viewUrl(base, thought).includes('link=mood&tile=thought#voyage=thought'), viewUrl(base, thought));
ok(viewUrl(base, { id: 'app:ableton', view: 'app:ableton' }) === null, 'an outside app has no address');

// a leaf on another device (view@device): kept in the tree and its tiles, carried by the relay as a message
const dev = parse('h(level,thought@tablet1*2)');
ok(print(dev) === 'h(level,thought@tablet1*2)', `a device leaf prints back: ${print(dev)}`);
const [, onTablet] = tiles(dev);
ok(onTablet.device === 'tablet1' && near(onTablet.w, 2 / 3), 'its tile names the device and keeps its share');
const msg = tileMessage(onTablet);
ok(msg?.type === 'tile' && msg.device === 'tablet1' && msg.hash.startsWith('voyage=thought') && msg.link === 'mood', `the relay message: ${JSON.stringify(msg)}`);
ok(tileMessage(tiles(parse('level'))[0]) === null, 'a tile on this screen has no relay message');
ok(print(parse(print(dev))) === print(dev), 'a device leaf round-trips');

// tiling inside a tile (leaf{tree}): the same language, carried whole to the leaf's owner
const nest = parse('v(cockpit,level{h(field*2,v(controls,sherlock))}@tablet1*3)');
ok(print(nest) === 'v(cockpit,level{h(field*2,v(controls,sherlock))}@tablet1*3)', `an inside prints back: ${print(nest)}`);
const [, inner] = tiles(nest);
ok(inner.inside === 'h(field*2,v(controls,sherlock))' && inner.device === 'tablet1' && near(inner.h, 3 / 4), 'its tile carries the inside, the device and its share');
ok(tileMessage(inner).inside === inner.inside, 'the relay carries the inside');
ok(new URL(viewUrl(base, tiles(parse('level{v(controls,field)}'))[0])).searchParams.get('inside') === 'v(controls,field)', 'the address carries it (?inside=)');
const deep = parse('app:nvim{v(chat,lean{h(goal,proof)})}');
// the bridge starts an outside app with its inside (mother/wm.py), and takes nothing but a layout tree
const py = spawnSync('python', ['-c', `
import json, sys
sys.path.insert(0, ${JSON.stringify(fileURLToPath(new URL('../../../mother/', import.meta.url)))})
import wm
cfg = wm.apps()["nvim"] | {"exe": "neovide"}
out = {"cmd": wm.launch_command(cfg, {"inside": "v(chat*2,h(ideas,term))"}), "plain": wm.launch_command(cfg, {})}
try:
    wm.arrange([{"id": "x", "app": "nvim", "inside": 'v(a,b)" & calc'}], dry=True)
    out["bad"] = "accepted"
except ValueError as e:
    out["bad"] = str(e)
print(json.dumps(out))`], { encoding: 'utf8' });
const probe = JSON.parse(py.stdout || '{}');
ok(JSON.stringify(probe.cmd) === JSON.stringify(['neovide', '--', '-c', 'UscLayout v(chat*2,h(ideas,term))']), `Neovim started laid out: ${JSON.stringify(probe.cmd)}${py.stderr ? ' ' + py.stderr.slice(-200) : ''}`);
ok(JSON.stringify(probe.plain) === '["neovide"]', 'without an inside, as before');
ok(/an inside is a layout tree/.test(probe.bad ?? ''), `anything else refused: ${probe.bad}`);
ok(print(deep) === 'app:nvim{v(chat,lean{h(goal,proof)})}' && tiles(parse(tiles(deep)[0].inside))[1].inside === 'h(goal,proof)', 'insides nest');

console.log(failed ? `wm check: ${failed} FAILED` : 'wm check: PASS');
process.exit(failed ? 1 : 0);
