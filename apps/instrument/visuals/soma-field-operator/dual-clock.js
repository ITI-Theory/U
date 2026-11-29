// dual-clock.js (ISS-127, the 21 Nov chat): the dual clock. A level's true period (its registry response_time, 10^-44 s
// for the foam to 10^17 s for the cosmic web) beside a visual tempo an eye can follow (0.4 s to 4 s, the same order:
// a faster level beats faster), with a live trace of the level's own waveform: a sine for what oscillates or orbits, a
// pulse for what fires or breaks, a decay for what relaxes. A display option: it never changes what a level shows.
// SETTINGS ▸ CLOCK (#clock=dual).

export const CLOCK_CHOICES = [
  { id: 'off', label: 'OFF' },
  { id: 'dual', label: 'DUAL: TRUE AND SEEN' },
];

const LOG_MIN = -44, LOG_MAX = 18, SEEN_MIN = 0.4, SEEN_MAX = 4;

/** "10^2 s", "10^-16 s", "300 s" -> seconds, or null. */
export function parseSeconds(text) {
  const s = String(text ?? '').replace(/\s+/g, '');
  const m = /^(?:(\d+(?:\.\d+)?)(?:×|x|\*))?10\^\{?(-?\d+(?:\.\d+)?)\}?s?$/.exec(s);
  if (m) return (m[1] ? Number(m[1]) : 1) * 10 ** Number(m[2]);
  const n = /^(\d+(?:\.\d+)?)s$/.exec(s);
  return n ? Number(n[1]) : null;
}

/** The visual period (seconds) for a true one: log-linear, monotone, inside an eye's range. */
export function seenPeriod(trueSeconds) {
  const x = Math.min(LOG_MAX, Math.max(LOG_MIN, Math.log10(trueSeconds)));
  return SEEN_MIN * (SEEN_MAX / SEEN_MIN) ** ((x - LOG_MIN) / (LOG_MAX - LOG_MIN));
}

/** The level's waveform, from what its period is (its response_time_basis); a level may name one (`waveform:`). */
export function waveformOf(level) {
  if (['sine', 'pulse', 'decay'].includes(level?.waveform)) return level.waveform;
  const b = String(level?.response_time_basis ?? '').toLowerCase();
  if (/action potential|spike|fir(e|ing)|reaction|beat|flash|burst|quake|break|rupture|turning/.test(b)) return 'pulse';
  if (/relax|decay|ringdown|diffus|cool|half-life|settl|drain/.test(b)) return 'decay';
  return 'sine';
}

const SHAPES = {
  sine: p => Math.sin(2 * Math.PI * p),
  pulse: p => (p < 0.08 ? 1 - p / 0.08 * 0.2 : p < 0.16 ? 0.8 - (p - 0.08) / 0.08 * 1.3 : -0.5 + (p - 0.16) * 0.6),
  decay: p => 2 * Math.exp(-5 * p) - 1,
};

const exp10 = x => {
  const k = Math.floor(Math.log10(x));
  const m = x / 10 ** k;
  return Math.abs(k) <= 2 ? String(+x.toPrecision(2)) : `${m >= 1.95 ? (+m.toFixed(1)) + '×' : ''}10^${k}`;
};

export function createDualClock() {
  const el = document.createElement('aside');
  el.className = 'dual-clock';
  el.hidden = true;
  el.setAttribute('aria-label', 'The dual clock');
  el.innerHTML = `<div class="dual-clock__row"><b>TRUE</b><span class="dual-clock__true"></span></div>
    <canvas class="dual-clock__trace" width="220" height="44" aria-hidden="true"></canvas>
    <div class="dual-clock__row"><b>SEEN</b><span class="dual-clock__seen"></span></div>
    <small class="dual-clock__basis"></small>`;
  document.body.append(el);
  const canvas = el.querySelector('canvas');
  const ctx = canvas.getContext('2d');
  let mode = 'off', seen = 1, shape = 'sine', raf = 0, t0 = performance.now();

  function draw(now) {
    raf = requestAnimationFrame(draw);
    const t = (now - t0) / 1000;
    const { width: w, height: h } = canvas;
    ctx.clearRect(0, 0, w, h);
    ctx.strokeStyle = 'rgba(20,229,255,.9)';
    ctx.lineWidth = 2;
    ctx.beginPath();
    for (let x = 0; x <= w; x += 2) {
      const tt = t - (w - x) / w * 2 * seen; // the last two periods, newest at the right
      const p = ((tt / seen) % 1 + 1) % 1;
      const y = h / 2 - SHAPES[shape](p) * (h / 2 - 4);
      x === 0 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
    }
    ctx.stroke();
  }

  return {
    element: el,
    set(next) {
      mode = CLOCK_CHOICES.some(c => c.id === next) ? next : 'off';
      el.hidden = mode === 'off';
      cancelAnimationFrame(raf);
      if (mode !== 'off') raf = requestAnimationFrame(draw);
    },
    level(level) {
      const T = parseSeconds(level?.response_time);
      shape = waveformOf(level);
      el.dataset.waveform = shape;
      if (T == null) {
        el.querySelector('.dual-clock__true').textContent = 'unset';
        el.querySelector('.dual-clock__seen').textContent = '';
        el.querySelector('.dual-clock__basis').textContent = '';
        return;
      }
      seen = seenPeriod(T);
      el.dataset.seen = seen.toFixed(3);
      el.querySelector('.dual-clock__true').textContent = `${level.response_time} (${level.label ?? level.id})`;
      el.querySelector('.dual-clock__seen').textContent = `${seen.toFixed(2)} s, time ×${exp10(seen / T)}`;
      el.querySelector('.dual-clock__basis').textContent = `${shape.toUpperCase()} · ${level.response_time_basis ?? ''}`;
    },
  };
}
