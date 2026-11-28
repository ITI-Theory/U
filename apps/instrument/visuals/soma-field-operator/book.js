// book.js (ISS-142, the philosophy ideas, (9) "the book as an impulse: the text a source J(t), scrolling is
// time"). The philosophy volume's chapters on impulses (4, the philosopher as an impulse into society; 19, the
// book as one), paragraph by paragraph (public/model/impulse.json, scripts/impulse.py), each an impulse as
// strong as its evidence labels let it be. The author wanted all three readings, so all are options (BOOK):
//   SIDE    the book beside the scene; as you scroll, the paragraph crossing the reading line is a pulse into the
//           field (a poke), and the scene answers: your reading drives the machine;
//   CINEMA  the book plays itself, a paragraph at a time, each a pulse;
//   FOLLOW  the scene drives the book: wherever you go, the paragraph that names that level opens.
// Above the text, the chapter's own formula, drawn live: the impulses J(t) and the field's response
// φ(t) = ∫ K(t − t') J(t') dt' with a memory kernel K (exponential, 6 s): an impulse is never all that matters.

export const BOOK_CHOICES = [
  { id: 'off', label: 'CLOSED' },
  { id: 'side', label: 'SIDE: YOUR READING DRIVES THE MACHINE' },
  { id: 'cinema', label: 'CINEMA: THE BOOK PLAYS ITSELF' },
  { id: 'follow', label: 'FOLLOW: THE SCENE OPENS ITS PARAGRAPH' },
];

export const KERNEL_S = 6;

/** φ at time t from impulses [{t, s}] through the memory kernel K(τ) = e^(−τ/KERNEL_S), causal (τ ≥ 0). */
export function response(impulses, t) {
  let phi = 0;
  for (const { t: t0, s } of impulses) if (t0 <= t) phi += s * Math.exp(-(t - t0) / KERNEL_S);
  return phi;
}

/** How long CINEMA holds a paragraph: a reading pace, never under four seconds. */
export const holdMs = text => Math.max(4000, String(text).split(/\s+/).length * 240);

export async function loadImpulse(base = '') {
  try {
    const r = await fetch(`${base}model/impulse.json`);
    return r.ok ? await r.json() : null;
  } catch { return null; }
}

export function createBook({ base = '', onImpulse } = {}) {
  const panel = document.createElement('aside');
  panel.className = 'book-panel';
  panel.setAttribute('aria-label', 'The book as an impulse');
  panel.hidden = true;
  panel.innerHTML = `<header><strong>THE BOOK AS AN IMPULSE</strong><span class="book-panel__mode"></span>
    <button type="button" class="book-panel__pause" hidden>PAUSE</button></header>
    <canvas class="book-panel__trace" width="360" height="64" aria-label="J(t) and the response φ(t)"></canvas>
    <p class="book-panel__legend"><b class="j">J(t)</b> the paragraphs, as impulses · <b class="phi">φ = K * J</b> the field's response, with memory</p>
    <div class="book-panel__text" tabindex="0"></div><div class="book-panel__line" aria-hidden="true"></div>`;
  document.body.append(panel);
  const textBox = panel.querySelector('.book-panel__text');
  const trace = panel.querySelector('.book-panel__trace');
  const pause = panel.querySelector('.book-panel__pause');

  let mode = 'off';
  let paras = [];
  let current = -1;
  let impulses = [];
  let cinemaTimer = 0;
  let paused = false;
  let raf = 0;
  const t0 = performance.now();
  const now = () => (performance.now() - t0) / 1000;

  const ready = loadImpulse(base).then(data => {
    paras = [];
    const parts = [];
    for (const ch of data?.chapters ?? []) {
      parts.push('<h3></h3>');
      let heading = ch.title;
      for (const p of ch.paragraphs) {
        if (p.heading !== heading) { heading = p.heading; parts.push(`<h4></h4>`); }
        parts.push(`<p data-k="${paras.length}"></p>`);
        paras.push(p);
      }
    }
    textBox.innerHTML = parts.join('');
    // headings and text as text, never as markup
    let h = 0;
    const headings = [];
    for (const ch of data?.chapters ?? []) { let hd = ch.title; for (const p of ch.paragraphs) if (p.heading !== hd) { hd = p.heading; headings.push(hd); } }
    textBox.querySelectorAll('h4').forEach(el => { el.textContent = headings[h++] ?? ''; });
    textBox.querySelectorAll('h3').forEach((el, k) => { el.textContent = data.chapters[k].title; });
    textBox.querySelectorAll('p[data-k]').forEach(el => {
      const p = paras[Number(el.dataset.k)];
      el.textContent = p.text;
      for (const l of p.labels) {
        const chip = document.createElement('span');
        chip.className = `book-panel__label is-${l}`;
        chip.textContent = l;
        el.append(' ', chip);
      }
    });
    panel.dataset.paragraphs = String(paras.length);
  });

  function setCurrent(k, { fire }) {
    if (k === current || !paras[k]) return;
    textBox.querySelector('p.is-current')?.classList.remove('is-current');
    const el = textBox.querySelector(`p[data-k="${k}"]`);
    el?.classList.add('is-current');
    current = k;
    panel.dataset.current = String(k);
    if (fire) {
      impulses.push({ t: now(), s: paras[k].strength });
      impulses = impulses.slice(-40);
      panel.dataset.impulses = String(Number(panel.dataset.impulses ?? 0) + 1);
      onImpulse?.(paras[k].strength, paras[k]);
    }
  }

  // SIDE: the paragraph crossing the reading line (40% down the text) is the impulse
  textBox.addEventListener('scroll', () => {
    if (mode !== 'side') return;
    const box = textBox.getBoundingClientRect();
    const line = box.top + box.height * 0.4;
    for (const el of textBox.querySelectorAll('p[data-k]')) {
      const r = el.getBoundingClientRect();
      if (r.top <= line && r.bottom >= line) { setCurrent(Number(el.dataset.k), { fire: true }); break; }
    }
  }, { passive: true });

  function cinemaStep() {
    clearTimeout(cinemaTimer);
    if (mode !== 'cinema' || paused || !paras.length) return;
    const k = (current + 1) % paras.length;
    setCurrent(k, { fire: true });
    textBox.querySelector(`p[data-k="${k}"]`)?.scrollIntoView({ block: 'center', behavior: 'smooth' });
    cinemaTimer = setTimeout(cinemaStep, holdMs(paras[k].text));
  }
  pause.addEventListener('click', () => {
    paused = !paused;
    pause.textContent = paused ? 'PLAY' : 'PAUSE';
    if (!paused) cinemaStep();
  });

  function draw() {
    const g = trace.getContext('2d');
    const W = trace.width, H = trace.height, span = 30, t = now();
    g.clearRect(0, 0, W, H);
    g.strokeStyle = 'rgba(234,245,255,.15)';
    g.beginPath(); g.moveTo(0, H - 4); g.lineTo(W, H - 4); g.stroke();
    g.strokeStyle = '#ff3bce'; g.lineWidth = 2;
    for (const { t: ti, s } of impulses) {
      const x = W - ((t - ti) / span) * W;
      if (x < 0) continue;
      g.beginPath(); g.moveTo(x, H - 4); g.lineTo(x, H - 4 - s * (H - 12)); g.stroke();
    }
    g.strokeStyle = '#14e5ff'; g.beginPath();
    for (let x = 0; x <= W; x += 3) {
      const phi = response(impulses, t - (1 - x / W) * span);
      const y = H - 4 - Math.min(1, phi / 2.5) * (H - 12);
      if (x === 0) g.moveTo(x, y); else g.lineTo(x, y);
    }
    g.stroke();
    raf = requestAnimationFrame(draw);
  }

  return {
    ready,
    get mode() { return mode; },
    set(next) {
      mode = BOOK_CHOICES.some(c => c.id === next) ? next : 'off';
      panel.hidden = mode === 'off';
      panel.dataset.mode = mode;
      panel.querySelector('.book-panel__mode').textContent = mode === 'off' ? '' : BOOK_CHOICES.find(c => c.id === mode).label;
      pause.hidden = mode !== 'cinema';
      clearTimeout(cinemaTimer);
      cancelAnimationFrame(raf);
      if (mode === 'off') return;
      raf = requestAnimationFrame(draw);
      // the reading line, 40% down the text: where a paragraph becomes an impulse (SIDE)
      const line = panel.querySelector('.book-panel__line');
      line.style.top = `${textBox.offsetTop + textBox.clientHeight * 0.4}px`;
      if (mode === 'cinema') ready.then(() => { paused = false; pause.textContent = 'PAUSE'; cinemaStep(); });
    },
    /** FOLLOW: the level the scene is at opens the first paragraph that names it. */
    follow(levelId) {
      panel.dataset.level = levelId ?? '';
      if (mode !== 'follow') return;
      ready.then(() => {
        const k = paras.findIndex(p => p.levels.includes(levelId));
        panel.dataset.followed = k >= 0 ? 'yes' : 'none';
        panel.querySelector('.book-panel__mode').textContent = k >= 0 ? BOOK_CHOICES[3].label
          : `${BOOK_CHOICES[3].label} · no paragraph here names this level`;
        if (k < 0) return;
        setCurrent(k, { fire: false });
        textBox.querySelector(`p[data-k="${k}"]`)?.scrollIntoView({ block: 'center' });
      });
    },
  };
}
