// dream.js (ISS-142, the philosophy ideas, (2) dreams: "warmer, looser, the surface porous; attractors rise and
// blend"). The author wanted all three readings, so all are options of one setting (DREAM), each with its hash:
//   STATE  the whole machine dreams: a warm veil over everything, attractors drifting up and blending;
//   DRIFT  the same, but it comes on its own when the machine is left alone, and any touch wakes it;
//   LENS   the level read as a dream: its mind reading, loosened, beside the view (interpretive);
//   PLACE  the dream room: a room of its own, the attractors as blobs of field that rise and merge where
//          they meet, the threshold a porous surface, the level's words floating up through it.
// A display option: what the level holds does not change, only how it is shown.

export const DREAM_CHOICES = [
  { id: 'off', label: 'AWAKE' },
  { id: 'state', label: 'STATE: THE WHOLE MACHINE DREAMS' },
  { id: 'idle', label: 'DRIFT: DREAMS WHEN LEFT ALONE' },
  { id: 'lens', label: 'LENS: THE LEVEL READ AS A DREAM' },
  { id: 'place', label: 'PLACE: THE DREAM ROOM' },
];

export const IDLE_MS = 45000;

/** The dream reading of a level (LENS): its mind row, loosened. Interpretive, said so. */
export function dreamReading(label, mind) {
  const text = String(mind || '').trim().replace(/\.$/, '');
  return text
    ? `${label}, dreamt: ${text}, but looser. Warmer; the threshold is porous, so what the day keeps apart rises and blends.`
    : `${label}, dreamt: warmer and looser; the threshold is porous, so what the day keeps apart rises and blends.`;
}

/** The field of the dream room's attractors at (x, y): a sum of soft wells (metaballs). Pure, for the check. */
export function dreamField(blobs, x, y) {
  let f = 0;
  for (const b of blobs) {
    const dx = x - b.x, dy = y - b.y;
    f += (b.r * b.r) / (dx * dx + dy * dy + 1e-6);
  }
  return f;
}

export function createDream({ onWake } = {}) {
  const veil = document.createElement('div');
  veil.className = 'dream-veil';
  veil.setAttribute('aria-hidden', 'true');
  veil.innerHTML = '<i></i><i></i><i></i><i></i>';
  const lens = document.createElement('aside');
  lens.className = 'dream-lens';
  lens.setAttribute('aria-label', 'The level read as a dream');
  lens.innerHTML = '<h3>AS A DREAM</h3><p></p><small>INTERPRETIVE · a dream reading (ISS-142)</small>';
  lens.hidden = true;
  const room = document.createElement('section');
  room.className = 'dream-room';
  room.setAttribute('aria-label', 'The dream room');
  room.innerHTML = '<canvas width="192" height="108"></canvas><div class="dream-room__words"></div>'
    + '<p class="dream-room__say">THE DREAM ROOM · the attractors rise and blend; the surface is porous</p>'
    + '<button type="button" class="dream-room__wake">WAKE (Esc)</button>';
  room.hidden = true;
  document.body.append(veil, lens, room);

  let mode = 'off';
  let idleTimer = 0;
  let raf = 0;
  let words = [];
  const canvas = room.querySelector('canvas');
  const ctx = canvas.getContext('2d');
  const image = ctx.createImageData(canvas.width, canvas.height);
  const blobs = Array.from({ length: 6 }, (_, k) => ({ x: 20 + k * 30, y: 60 + (k % 3) * 18, r: 9 + (k % 3) * 3, vx: (k % 2 ? 1 : -1) * 0.05, vy: -0.08 - 0.03 * (k % 3) }));

  const dreaming = on => document.body.classList.toggle('is-dreaming', on);
  const wakeOnInput = () => {
    if (mode !== 'idle') return;
    dreaming(false);
    clearTimeout(idleTimer);
    idleTimer = setTimeout(() => { if (mode === 'idle') dreaming(true); }, IDLE_MS);
  };
  for (const type of ['pointermove', 'pointerdown', 'keydown', 'wheel', 'touchstart']) {
    addEventListener(type, wakeOnInput, { passive: true });
  }

  function frame(t) {
    const W = canvas.width, H = canvas.height;
    for (const b of blobs) {
      b.x += b.vx + 0.04 * Math.sin(t / 2300 + b.r);
      b.y += b.vy;
      if (b.y < -b.r * 2) { b.y = H + b.r * 2; b.x = 20 + Math.random() * (W - 40); }
      if (b.x < 0 || b.x > W) b.vx *= -1;
    }
    const surface = H * (0.55 + 0.04 * Math.sin(t / 3100));
    const d = image.data;
    for (let y = 0; y < H; y++) {
      for (let x = 0; x < W; x++) {
        const f = dreamField(blobs, x, y);
        const i = (y * W + x) * 4;
        // the porous surface: a band that the field breaks through where it is strong
        const band = Math.exp(-((y - surface) ** 2) / 6) * (f > 0.9 ? 0.2 : 1);
        const inside = Math.min(1, f / 1.2);
        d[i] = 40 + 200 * inside + 90 * band;
        d[i + 1] = 18 + 110 * inside * inside + 70 * band;
        d[i + 2] = 50 + 80 * (1 - inside) + 60 * band;
        d[i + 3] = 255;
      }
    }
    ctx.putImageData(image, 0, 0);
    raf = requestAnimationFrame(frame);
  }

  function openRoom(on) {
    const wasOpen = !room.hidden;
    room.hidden = !on;
    if (!on) { cancelAnimationFrame(raf); raf = 0; return; }
    const box = room.querySelector('.dream-room__words');
    box.replaceChildren(...words.slice(0, 14).map((w, k) => {
      const s = document.createElement('span');
      s.textContent = w;
      s.style.left = `${6 + ((k * 37) % 88)}%`;
      s.style.animationDelay = `${-k * 2.3}s`;
      return s;
    }));
    if (!raf) raf = requestAnimationFrame(frame);
    if (!wasOpen) room.querySelector('.dream-room__wake').focus({ preventScroll: true });
  }
  room.querySelector('.dream-room__wake').addEventListener('click', () => onWake?.());
  addEventListener('keydown', e => { if (e.key === 'Escape' && mode === 'place') onWake?.(); });

  return {
    get mode() { return mode; },
    set(next) {
      mode = DREAM_CHOICES.some(c => c.id === next) ? next : 'off';
      clearTimeout(idleTimer);
      dreaming(mode === 'state');
      if (mode === 'idle') idleTimer = setTimeout(() => { if (mode === 'idle') dreaming(true); }, IDLE_MS);
      lens.hidden = mode !== 'lens';
      openRoom(mode === 'place');
      document.body.dataset.dream = mode;
    },
    render({ label, mind }) {
      lens.querySelector('p').textContent = dreamReading(label, mind);
      words = [label, ...String(mind || '').split(/[\s,;:.()]+/).filter(w => w.length > 4)];
      if (mode === 'place') openRoom(true);
    },
  };
}
