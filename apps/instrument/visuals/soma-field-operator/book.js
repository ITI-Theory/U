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

const STRENGTH = { 'kernel-verified': 1.0, 'derived-under-assumptions': 0.8, 'empirical-result': 0.7, sourced: 0.7,
  simulated: 0.6, interpretive: 0.45, 'open-hypothesis': 0.35 };
const LABEL_RX = new RegExp(`\\s*\`(${Object.keys(STRENGTH).join('|')})\``, 'g');

/** A book's Markdown as impulses, the browser's twin of scripts/impulse.py: chapters (`# `), sections (`## `),
 *  paragraphs with their evidence labels (as chips), each as strong as its labels' mean, and the levels it names
 *  (`levels`: [{id, label}], a compound label such as "Society / City" by each part). Pure, for the check. */
export function parseBook(md, levels = []) {
  const names = levels.map(l => {
    const parts = new Set([...String(l.label ?? '').split('/').map(s => s.trim().toLowerCase()), l.id.replace(/-/g, ' ')]);
    const words = [...parts].filter(n => n.length > 3).sort((a, b) => b.length - a.length).map(n => n.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'));
    return { id: l.id, rx: words.length ? new RegExp(`\\b(${words.join('|')})s?\\b`, 'i') : null };
  });
  const plain = s => s.replace(/\s*\[@[^\]]+\]/g, '').replace(/\$([^$]+)\$/g, '$1').replace(/\*\*([^*]+)\*\*|\*([^*]+)\*/g, (_, a, b) => a ?? b)
    .replace(/`([^`]+)`/g, '$1').replace(/\\/g, '').replace(/\s+/g, ' ').trim();
  const lines = String(md).replace(/^---\n[\s\S]*?\n---\n/, '').split('\n');
  const chapters = [];
  let ch = null, heading = '', block = [], fence = false;
  const flush = () => {
    const raw = block.join(' ').trim();
    block = [];
    if (!ch || !raw || /^(\||```|:::|<!--)/.test(raw)) return;
    const labels = [...raw.matchAll(LABEL_RX)].map(m => m[1]);
    const strength = labels.length ? Math.round(labels.reduce((a, l) => a + STRENGTH[l], 0) / labels.length * 100) / 100 : 0.3;
    const text = plain(raw.replace(LABEL_RX, ''));
    if (text.length < 30) return;
    ch.paragraphs.push({ heading, text, labels: [...new Set(labels)].sort(), strength,
      levels: names.filter(n => n.rx && n.rx.test(text)).map(n => n.id) });
  };
  for (const line of lines) {
    if (line.trim().startsWith('```')) { fence = !fence; flush(); continue; }
    if (fence) continue;
    if (/^# /.test(line)) {
      flush();
      const title = line.slice(2).replace(/\s*\{[^}]*\}\s*$/, '').trim();
      ch = { title, paragraphs: [] };
      heading = title;
      chapters.push(ch);
    } else if (/^##+ /.test(line)) {
      flush();
      heading = line.replace(/^#+ /, '').replace(/\s*\{[^}]*\}\s*$/, '').trim();
    } else if (!line.trim()) flush();
    else block.push(line.trim());
  }
  flush();
  return chapters.filter(c => c.paragraphs.length);
}

export async function loadImpulse(base = '') {
  try {
    const r = await fetch(`${base}model/impulse.json`);
    return r.ok ? await r.json() : null;
  } catch { return null; }
}

const SOURCE_KEY = 'usm-book-source';

/** sources: the books and papers the machine carries ([{path, title, kind}], the scribe's index); levels: for FOLLOW. */
export function createBook({ base = '', onImpulse, sources = [], levels = [] } = {}) {
  const panel = document.createElement('aside');
  panel.className = 'book-panel';
  panel.setAttribute('aria-label', 'The book as an impulse');
  panel.hidden = true;
  panel.innerHTML = `<header><strong>THE BOOK AS AN IMPULSE</strong><span class="book-panel__mode"></span>
    <button type="button" class="book-panel__pause" hidden>PAUSE</button></header>
    <label class="book-panel__source">SOURCE <select aria-label="What the book reads"></select></label>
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

  // what is read: the impulse chapters (philosophy 4 and 19, impulse.json) by default, or any book or paper
  const sourceSelect = panel.querySelector('.book-panel__source select');
  sourceSelect.append(new Option('PHILOSOPHY 4 + 19: THE IMPULSE CHAPTERS', 'impulse'));
  for (const s of sources) sourceSelect.append(new Option(`${s.kind === 'paper' ? 'PAPER' : 'BOOK'}: ${s.title}`.slice(0, 80), s.path));
  let source = 'impulse';
  try { const saved = localStorage.getItem(SOURCE_KEY); if (saved && [...sourceSelect.options].some(o => o.value === saved)) source = saved; } catch { /* strict mode */ }
  sourceSelect.value = source;

  async function loadSource(id) {
    if (id === 'impulse') return loadImpulse(base);
    try {
      const r = await fetch(`${base}scribe/${id}`);
      return r.ok ? { chapters: parseBook(await r.text(), levels) } : null;
    } catch { return null; }
  }

  function render(data) {
    paras = [];
    current = -1;
    panel.dataset.current = '-1';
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
    panel.dataset.source = source;
    textBox.scrollTop = 0;
  }

  let ready = loadSource(source).then(render);
  sourceSelect.addEventListener('change', () => {
    source = sourceSelect.value;
    try { localStorage.setItem(SOURCE_KEY, source); } catch { /* strict mode */ }
    ready = loadSource(source).then(render);
    ready.then(() => { if (mode === 'follow') followLevel(panel.dataset.level); });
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
    get ready() { return ready; },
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
    follow(levelId) { followLevel(levelId); },
  };

  function followLevel(levelId) {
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
  }
}
