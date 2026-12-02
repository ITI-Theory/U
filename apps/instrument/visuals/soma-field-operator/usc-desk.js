// usc-desk.js: THE USC DESK (ISS-150; the author, 2 Dec: "what about all the USC stuff, kanban etc and mind models
// from that ... great use for its own VWM, and yes, I used Fvwm"). The pager's second desk: USC's own windows, tiled as
// awesomeWM tiles (the author's pick): THE BOARD large on the left (the THOUGHTS and kanban sides, paired with Neovim),
// on the right USC (every claim under the compiler, Sherlock's findings above), THE DEVELOPMENT GRAPH and THE MIND
// MODELS (the thoughts in the brain). Each window is the existing page in a panel (nothing duplicated), loaded the first
// time the desk is visited. On the other desks the windows are shut.
import { createUscScreen } from './usc-screen.js';

const WINDOWS = [
  { id: 'usc-board', title: 'THE BOARD · THOUGHTS AND KANBAN', dock: 'BOARD', src: './board.html' },
  { id: 'usc-claims', title: 'USC · THE CLAIMS UNDER THE COMPILER', dock: 'USC', usc: true },
  { id: 'usc-graph', title: 'THE DEVELOPMENT GRAPH', dock: 'GRAPH', src: './graph.html' },
  { id: 'usc-mind', title: 'THE MIND MODELS · THE THOUGHTS IN THE BRAIN', dock: 'MIND', src: './thoughts.html' },
];
export const USC_WINDOW_IDS = WINDOWS.map(w => w.id);

export function createUscDesk({ panelManager }) {
  const els = new Map();
  let built = false;
  function build() {
    if (built) return;
    built = true;
    for (const w of WINDOWS) {
      const el = document.createElement('section');
      el.className = 'usc-window';
      el.hidden = true;
      if (w.usc) {
        const { root } = createUscScreen();
        root.classList.add('usc-screen--in-panel');
        el.append(root);
      } else {
        const f = document.createElement('iframe');
        f.src = w.src;
        f.title = w.title;
        f.loading = 'lazy';
        el.append(f);
      }
      document.body.append(el);
      panelManager.registerPanel(el, { id: w.id, title: w.title, dockLabel: w.dock, minWidth: 320, minHeight: 200 });
      els.set(w.id, el);
    }
  }
  // the tiled start: the board the left 55%, the other three stacked on the right, between the top bar and the bar
  function tile() {
    const top = Math.round(document.querySelector('.levels-bar')?.getBoundingClientRect().bottom ?? 40) + 6;
    const bottom = innerHeight - 36, W = innerWidth, gap = 6, split = Math.round(W * 0.55);
    const place = (id, x, y, w, h) => {
      const el = els.get(id);
      Object.assign(el.style, { left: `${x}px`, top: `${y}px`, width: `${w}px`, height: `${h}px`, right: 'auto', bottom: 'auto', transform: 'none' });
    };
    const H = bottom - top, right = W - split - 2 * gap;
    place('usc-board', gap, top, split - gap, H);
    const h1 = Math.round(H * 0.46), h2 = Math.round((H - h1 - 2 * gap) / 2);
    place('usc-claims', split + gap, top, right, h1);
    place('usc-graph', split + gap, top + h1 + gap, right, h2);
    place('usc-mind', split + gap, top + h1 + h2 + 2 * gap, right, h2);
  }
  return {
    // on the USC desk: the desk's own windows; first time, tiled
    enter(first) {
      build();
      document.body.classList.add('desk-usc');
      for (const el of els.values()) el.hidden = false;
      if (first) tile();
    },
    leave() {
      document.body.classList.remove('desk-usc');
      for (const el of els.values()) el.hidden = true;
    },
    tile,
    get windows() { return [...els.keys()]; },
  };
}
