// self-model.js (ISS-142, the philosophy ideas, (5) "the self-model that never completes: USM inside USM, floor
// under floor"). The machine shows a map of itself: a live copy of this view in a frame, which shows a copy in a
// frame, each one floor down and smaller. Every floor represents the one above without loss, and none holds the
// whole of itself (SomaPhilosophy.nest_maps_not_territory, Cantor's diagonal): so the copies stop, and the last
// frame is left empty, saying so. Maps nest forever; the territory never does. A display option (SELF).

export const SELF_CHOICES = [
  { id: 'off', label: 'OFF' },
  { id: 'nest', label: 'NEST: THE MACHINE INSIDE ITSELF' },
];

/** How many live floors are drawn below this one (each copy is a whole machine: two is enough to see it). */
export const MAX_FLOORS = 2;

/** This window's floor: 0 for the machine itself, n for the copy n floors down (?selffloor=n). */
export function floorOf(search = location.search) {
  const n = Number(new URLSearchParams(search).get('selffloor'));
  return Number.isInteger(n) && n > 0 ? n : 0;
}

/** The frame's address one floor down: this view, linked (it follows the place), its floor counted. */
export function nextFloorUrl(href, floor) {
  const url = new URL(href);
  url.searchParams.set('selffloor', String(floor + 1));
  url.searchParams.delete('tile');
  return url.toString();
}

export function createSelfModel() {
  const floor = floorOf();
  const box = document.createElement('figure');
  box.className = 'self-model';
  box.hidden = true;
  box.dataset.floor = String(floor + 1);
  box.innerHTML = `<figcaption>FLOOR ${floor + 1} · a map of the floor above, never the whole</figcaption>`;
  document.body.append(box);
  if (floor > 0) document.body.classList.add('is-self-copy');
  let frame = null;

  return {
    floor,
    set(mode) {
      const on = mode === 'nest';
      box.hidden = !on;
      if (!on) { frame?.remove(); frame = null; box.querySelector('.self-model__empty')?.remove(); return; }
      if (frame || box.querySelector('.self-model__empty')) return;
      if (floor + 1 > MAX_FLOORS) {
        const empty = document.createElement('p');
        empty.className = 'self-model__empty';
        empty.textContent = 'No floor holds the whole of itself: here the copies stop. Maps nest forever; the territory is never here.';
        box.append(empty);
        return;
      }
      frame = document.createElement('iframe');
      frame.title = `The machine, floor ${floor + 1}`;
      // the copy opens with SELF on, so it holds the next floor; it follows this one's place (same origin)
      const url = new URL(nextFloorUrl(location.href, floor));
      const hash = new URLSearchParams(url.hash.slice(1));
      hash.set('self', 'nest');
      url.hash = hash.toString();
      frame.src = url.toString();
      box.prepend(frame);
    },
  };
}
