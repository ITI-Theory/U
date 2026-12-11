// library.js: THE LIBRARY (library.html; ISS-152, ISS-153; the author, 2 Dec: "the books and papers in the machine, read
// here, and linked"). Every book and paper on a shelf, a cover each, generated from its title and its discipline (no
// cover exists: drawn here, not stored); a click shows its abstract (the paper's own, the book's why), its discipline,
// level, status and DOI; READ HERE opens the HTML edition in the room, PDF HERE the PDF in the room (PDF ↗ in a tab of
// its own), DOI the record. The editions are
// served from where they are built (U/bld, Dist) by the dev server, never copied; one not built says how to build it.
// The index: public/model/library.json (scripts/generate.py, from Dist/PAPERS.yaml and TTLib's series, TTLib/data/books.json).
// URL: ?shelf=books|papers&find=word&open=P11[&read=1][&at=word][&anchor=eq-id] (library-link.js builds these for the
// panels; with read=1 the edition SETTINGS › DOCUMENTS asks for, HTML or PDF)
import { docFormat } from './library-link.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
// the abstract's maths (\$...\$) set by KaTeX when it has loaded (as in the main app), the rest as text
const withMath = s => String(s ?? '').split(/(\$[^\s$](?:[^$]*[^\s$])?\$)/).map(part => {
  if (part.length > 2 && part.startsWith('$') && part.endsWith('$') && globalThis.katex) {
    try { return globalThis.katex.renderToString(part.slice(1, -1), { throwOnError: false }); } catch { /* as text */ }
  }
  return esc(part);
}).join('');
const hash = s => [...String(s)].reduce((h, c) => (h * 31 + c.charCodeAt(0)) >>> 0, 7);
const PALETTE = ['#5ee7ff', '#ff7ad9', '#b46bff', '#e2c27e', '#56f0a2', '#ff9f43', '#7aa2ff'];

/** A cover: the discipline's colour, a field's rings and a wave drawn from the id, the title set in the app's type. */
export function coverSvg(item) {
  const h = hash(item.discipline || item.kind), k = hash(item.id);
  const c1 = PALETTE[h % PALETTE.length], c2 = PALETTE[(h >> 3) % PALETTE.length];
  const words = String(item.title).replace(/^\[T\]-Theory:\s*/, '').split(/\s+/);
  const lines = [];
  for (const w of words) {
    if (lines.length && (lines[lines.length - 1] + ' ' + w).length <= 16) lines[lines.length - 1] += ' ' + w;
    else lines.push(w);
  }
  const rings = Array.from({ length: 4 }, (_, i) => `<circle cx="${60 + (k % 30) - 15}" cy="118" r="${10 + i * 9 + (k >> i) % 5}" fill="none" stroke="${c1}" stroke-opacity="${0.55 - i * 0.1}" stroke-width="1"/>`).join('');
  const wave = Array.from({ length: 25 }, (_, i) => `${i * 5},${150 + 7 * Math.sin(i * (0.4 + (k % 7) / 10) + k)}`).join(' ');
  return `<svg viewBox="0 0 120 170" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${esc(item.title)}">
    <defs><linearGradient id="g${k}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#151026"/><stop offset="1" stop-color="#05070e"/></linearGradient></defs>
    <rect width="120" height="170" fill="url(#g${k})"/><rect x="0" y="0" width="5" height="170" fill="${c1}" opacity=".8"/>
    <rect x="3" y="3" width="114" height="164" fill="none" stroke="${c2}" stroke-opacity=".5"/>
    <text x="12" y="16" font-family="Space Mono, monospace" font-size="6.5" fill="${c2}" letter-spacing=".08em">${esc(item.kind === 'book' ? 'THE BOOKS' : item.id)}</text>
    ${lines.slice(0, 6).map((l, i) => `<text x="12" y="${32 + i * 11}" font-family="Space Mono, monospace" font-weight="700" font-size="8.4" fill="#eef1ff">${esc(l)}</text>`).join('')}
    ${rings}<polyline points="${wave}" fill="none" stroke="${c2}" stroke-width="1.2" stroke-opacity=".8"/>
    <text x="12" y="163" font-family="Space Mono, monospace" font-size="5.5" fill="#8a93ad">${esc(String(item.discipline).slice(0, 34))}</text></svg>`;
}

async function built(url) {
  try { const r = await fetch(url, { method: 'HEAD' }); return r.ok && /html|pdf/.test(r.headers.get('content-type') ?? ''); } catch { return false; }
}

async function main() {
  const data = await fetch('./model/library.json').then(r => r.json());
  const items = data.items;
  let shelf = ['books', 'works', 'papers'].includes(params.get('shelf')) ? params.get('shelf') : 'all';
  // the shelves (the author, 11 Dec): the Fractal Thesis (Book 0 to 15), [T]-Theory's other books, the papers
  const SHELF_KIND = { books: 'book', works: 'work', papers: 'paper' };
  $('lb-find').value = params.get('find') ?? '';
  function draw() {
    const q = $('lb-find').value.trim().toLowerCase();
    const shown = items.filter(i => (shelf === 'all' || i.kind === SHELF_KIND[shelf])
      && (!q || `${i.id} ${i.title} ${i.discipline} ${i.abstract}`.toLowerCase().includes(q)));
    $('lb-shelf').innerHTML = shown.map(i => `<button type="button" class="lb-book" data-id="${esc(i.id)}" title="${esc(i.title)}">${coverSvg(i)}</button>`).join('')
      || '<p class="lb-none">nothing on this shelf says that</p>';
    $('lb-count').textContent = `${shown.length} of ${items.length}: the Fractal Thesis's ${items.filter(i => i.kind === 'book').length} books, ${items.filter(i => i.kind === 'work').length} other books, ${items.filter(i => i.kind === 'paper').length} papers`;
    for (const b of document.querySelectorAll('[data-shelf]')) b.classList.toggle('off', b.dataset.shelf !== shelf);
    const qs = new URLSearchParams(location.search);
    shelf === 'all' ? qs.delete('shelf') : qs.set('shelf', shelf);
    q ? qs.set('find', q) : qs.delete('find');
    history.replaceState(null, '', `${location.pathname}${qs.toString() ? `?${qs}` : ''}`);
  }
  async function open(id) {
    const i = items.find(x => x.id === id);
    if (!i) return;
    const [html, pdf] = await Promise.all([i.html ? built(`./${i.html}`) : false, i.pdf ? built(`./${i.pdf}`) : false]);
    $('lb-card').innerHTML = `<div class="lb-cover">${coverSvg(i)}</div><h2>${esc(i.title)}</h2>`
      + `<p class="lb-meta">${esc(i.kind === 'book' ? 'THE FRACTAL THESIS' : i.kind === 'work' ? 'A BOOK OF [T]-THEORY' : i.id)} · ${esc(i.discipline)}${i.level ? ` · ${esc(i.level)}` : ''}${i.status ? ` · ${esc(i.status.replace(/-/g, ' '))}` : ''}</p>`
      + `<p class="lb-abstract">${i.abstract ? withMath(i.abstract) : 'no abstract in its source'}</p>`
      + `<p class="lb-acts">${html ? `<button type="button" data-read="${esc(i.html)}">READ HERE</button>` : `<span title="build it: ${i.kind === 'book' ? 'make -C books/T-Theory html-all' : 'make papers-html'}">READ HERE: not built on this machine</span>`}`
      + `${pdf ? ` <button type="button" data-read="${esc(i.pdf)}">PDF HERE</button> <a href="./${esc(i.pdf)}" target="_blank" rel="noopener">PDF ↗</a>` : ''}`
      + `${i.doi ? ` <a href="https://doi.org/${esc(i.doi)}" target="_blank" rel="noopener">DOI ${esc(i.doi)}</a>` : ''}</p>`;
    const qs = new URLSearchParams(location.search);
    qs.set('open', id);
    history.replaceState(null, '', `${location.pathname}?${qs}`);
    window.library.open = id;
    // a link opens the edition SETTINGS › DOCUMENTS asks for (the other if only that one is built), at its anchor
    if (params.get('read') === '1' && (html || pdf) && !opened) {
      opened = true;
      const asPdf = pdf && (docFormat() === 'pdf' || !html);
      read(asPdf ? i.pdf : i.html, asPdf ? null : params.get('at'), params.get('anchor'));
    }
  }
  let opened = false;
  // the edition in the room; with `at`, scrolled to the first place it says that, marked. A concept's name is not
  // always said word for word: then its longest words (six letters or more) are tried, longest first, and the mark
  // shows which was found
  function read(file, at, anchor = null) {
    const frame = $('lb-reader-frame');
    const isPdf = /\.pdf$/i.test(file);
    frame.onload = () => {
      if (!at || isPdf) return;
      try {
        const doc = frame.contentDocument;
        const words = [...new Set(at.split(/\s+/).map(w => w.replace(/^[^\p{L}\d]+|[^\p{L}\d]+$/gu, '')).filter(w => w.length >= 6))]
          .sort((x, y) => y.length - x.length);
        for (const want of [at, ...words.filter(w => w !== at)]) {
          const lower = want.toLowerCase();
          const walk = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT);
          for (let n = walk.nextNode(); n; n = walk.nextNode()) {
            const k = n.nodeValue.toLowerCase().indexOf(lower);
            if (k < 0) continue;
            const r = doc.createRange();
            r.setStart(n, k); r.setEnd(n, k + want.length);
            const mark = doc.createElement('mark');
            r.surroundContents(mark);
            mark.scrollIntoView({ block: 'center' });
            window.library.found = want;
            return;
          }
        }
        window.library.found = null;
      } catch { /* not readable: the edition still opens */ }
    };
    // an anchor is an id in the HTML and a named destination in the PDF (ttlib.lua makes both)
    frame.src = `./${file}${anchor ? (isPdf ? `#nameddest=${encodeURIComponent(anchor)}` : `#${encodeURIComponent(anchor)}`) : ''}`;
    $('lb-reader').hidden = false;
  }
  $('lb-shelf').addEventListener('click', e => { const b = e.target.closest('[data-id]'); if (b) open(b.dataset.id); });
  $('lb-card').addEventListener('click', e => {
    const b = e.target.closest('[data-read]');
    if (!b) return;
    read(b.dataset.read, null);
  });
  $('lb-close').onclick = () => { $('lb-reader').hidden = true; $('lb-reader-frame').src = 'about:blank'; };
  addEventListener('keydown', e => { if (e.key === 'Escape') $('lb-close').click(); });
  for (const b of document.querySelectorAll('[data-shelf]')) b.addEventListener('click', () => { shelf = b.dataset.shelf; draw(); });
  $('lb-find').addEventListener('input', draw);
  draw();
  window.library = { ready: true, items: items.length, open: null };
  if (params.get('open')) open(params.get('open'));
}

main();
