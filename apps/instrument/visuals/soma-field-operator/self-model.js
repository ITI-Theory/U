// self-model.js (ISS-142, the philosophy ideas, (5) "the self-model that never completes: USM inside USM, floor
// under floor"). The machine shows a map of itself: a live copy of this view in a frame, which shows a copy in a
// frame, each one level down and smaller. Every level represents the one above without loss, and none holds the
// whole of itself (SomaPhilosophy.nest_maps_not_territory, Cantor's diagonal): so the copies stop, and the last
// frame is left empty, saying so. Maps nest forever; the territory never does. A display option (SELF).

export const SELF_CHOICES = [
  { id: 'off', label: 'OFF' },
  { id: 'nest', label: 'NEST: THE MACHINE INSIDE ITSELF' },
];

/** How many live levels are drawn below this one (each copy is a whole machine: two is enough to see it). */
export const MAX_LEVELS = 2;

/** This window's level: 0 for the machine itself, n for the copy n levels down (?selffloor=n). */
export function levelOf(search = location.search) {
  const n = Number(new URLSearchParams(search).get('selffloor'));
  return Number.isInteger(n) && n > 0 ? n : 0;
}

/** The frame's address one level down: this view, linked (it follows the place), its level counted. */
export function nextLevelUrl(href, level) {
  const url = new URL(href);
  url.searchParams.set('selffloor', String(level + 1));
  url.searchParams.delete('tile');
  return url.toString();
}

export function createSelfModel() {
  const level = levelOf();
  const box = document.createElement('figure');
  box.className = 'self-model';
  box.hidden = true;
  box.dataset.floor = String(level + 1);
  box.innerHTML = `<figcaption>LEVEL ${level + 1} · a map of the level above, never the whole</figcaption>`;
  document.body.append(box);
  if (level > 0) document.body.classList.add('is-self-copy');
  let frame = null;

  return {
    floor: level,
    set(mode) {
      const on = mode === 'nest';
      box.hidden = !on;
      if (!on) { frame?.remove(); frame = null; box.querySelector('.self-model__empty')?.remove(); return; }
      if (frame || box.querySelector('.self-model__empty')) return;
      if (level + 1 > MAX_LEVELS) {
        const empty = document.createElement('p');
        empty.className = 'self-model__empty';
        empty.textContent = 'No level holds the whole of itself: here the copies stop. Maps nest forever; the territory is never here.';
        box.append(empty);
        return;
      }
      frame = document.createElement('iframe');
      frame.title = `The machine, level ${level + 1}`;
      // the copy opens with SELF on, so it holds the next level; it follows this one's place (same origin)
      const url = new URL(nextLevelUrl(location.href, level));
      const hash = new URLSearchParams(url.hash.slice(1));
      hash.set('self', 'nest');
      url.hash = hash.toString();
      frame.src = url.toString();
      box.prepend(frame);
    },
  };
}
