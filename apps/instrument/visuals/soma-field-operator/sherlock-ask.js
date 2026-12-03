// sherlock-ask.js: ASK SHERLOCK (ISS-155; the author, 3 Dec: "add to MOTHER a tick box for ask Sherlock? could that
// work with no LLM ... to get that cool Sherlock HUD like you see in the cheatsheets"). No model: the question is read
// against a few fixed patterns, and the answer is what the tools computed and Lean checked, read from public/model:
//   anymap.json  how much of Any the machine shows (sherlock/Tools/AnyMap.lean; checked by AnyMapQueries)
//   claims.json  every claim of the model with its state, labels, verdict and what it rests on (sherlock/usc.py app)
//   usc.json     the totals (the same)
//   words-shown.json  NextKB's English for the classes the machine shows, itself or as a kind (sherlock/Tools/Lexicon.lean):
//                "moon" reads as MoonOfAPlanet
//   moviefacts.json  the River Film as facts, checked against its prose (paper/proofs/MovieFacts.lean, ISS-156)
//   geotime.json the geological time scale (the ICS chart, its tiling checked in sherlock/GeoTimeQueries.lean)
// An answer is COMPUTED: nothing is generated. A question no pattern reads gets null, and MOTHER says so.

let data = null;
function load(base) {
  const get = f => fetch(`${base}model/${f}`).then(r => (r.ok ? r.json() : null)).catch(() => null);
  data ??= Promise.all([get('anymap.json'), get('claims.json'), get('usc.json'), get('words-shown.json'), get('geotime.json'), get('moviefacts.json')])
    .then(([anymap, claims, usc, lexicon, geotime, film]) => ({ anymap, claims: claims?.claims ?? [], usc, lexicon, geotime, film }));
  return data;
}

const words = q => q.toLowerCase().replace(/[^a-z0-9.\-\s]/g, ' ').split(/\s+/).filter(Boolean);
const STOP = new Set(['the', 'a', 'an', 'is', 'are', 'of', 'in', 'on', 'to', 'and', 'or', 'what', 'which', 'who', 'how', 'does',
  'do', 'we', 'our', 'it', 'its', 'show', 'shows', 'shown', 'scene', 'scenes', 'there', 'any', 'about', 'for', 'with', 'by']);
const camel = s => s.replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase();
// as the Lean tool rounds (down), so the two never disagree
const pct = (a, b) => (b ? `${(Math.floor(10000 * a / b) / 100).toFixed(2)} %` : '0 %');

// the readings, in order; each returns an answer or nothing
const RULES = [
  { name: 'areas', test: q => /\b(areas?|subjects?|chapters?|biology|geology|astronom\w*|psycholog\w*|philosoph\w*|music visuali[sz]\w*|kandinsky|syllabus|the (15|fifteen) books)\b/i.test(q),
    run: ({ anymap: a }, q) => {
      if (!a?.areas) return null;
      const ql = q.toLowerCase();
      const want = /biology|life/.test(ql) ? 'life' : /geolog/.test(ql) ? 'book-geology' : /astronom/.test(ql) ? 'book-physics'
        : /psycholog/.test(ql) ? 'book-neuroscience' : /philosoph/.test(ql) ? 'book-philosophy' : /music visuali|kandinsky/.test(ql) ? 'music-visualisation' : null;
      const ch = want && a.chapters?.find(c => c.area === want);
      if (ch) return { read: `the chapters of ${want}`, evidence: ch.list.map(c => `${c.covered ? '✓' : c.classes.length ? '·' : '–'} ${c.title}${c.classes.length ? ` (${c.classes.join(', ')})` : c.shownBy?.length ? '' : ' (no located thing)'}${c.shownBy?.length ? ` · shown by ${c.shownBy.join(', ')}` : ''}`),
        verdict: `${ch.covered} of ${ch.total} chapters covered`, source: 'AnyMap.Areas · the authority\'s chapters (index facts) · NextKB (CC BY 4.0)' };
      return { read: 'the areas: the fifteen books and life', evidence: a.areas.map(x => `${x.id}: ${x.shown} of ${x.classes} classes${x.chapters ? `, ${a.chapters.find(c => c.area === x.id)?.covered ?? 0} of ${x.chapters} chapters` : ''} · ${x.authority ?? 'no open authority yet'}`),
        verdict: 'an area enters with its roots, one open textbook and its chapters; finer is out of scope by rule', source: 'AnyMap.Areas · sherlock/Tools/AnyMap.lean' };
    } },
  { name: 'recipes', test: q => /\b(simulator|recipes?|ingredients?|coral reef|ice cave|deep ocean|forest|desert|volcano|crystal cave)\b/i.test(q),
    run: ({ anymap: a }, q) => {
      if (!a?.recipes) return null;
      const ql = q.toLowerCase();
      const one = a.recipes.find(r => ql.includes(r.id.replace('-', ' ')));
      const rows = one ? [one] : [...a.recipes].sort((x, y) => (x.built ? 1 : 0) - (y.built ? 1 : 0) || y.opens - x.opens);
      return { read: one ? `the recipe ${one.id}` : 'the simulator\'s recipes, the new ones by what they open', evidence: rows.slice(0, 12).map(r =>
        `${r.id.toUpperCase()}${r.built ? ` (built: ${r.built})` : ''}: ${r.parts.join(' + ')} → ${r.shows.join(', ')}; opens ${r.opens} classes${r.reaches.length ? `, reaching ${r.reaches.join(', ')}` : ''}`),
        verdict: one ? (one.built ? `BUILT (${one.built})` : `NOT BUILT: would open ${one.opens} classes`) : `next by the map: ${rows.find(r => !r.built)?.id}`,
        source: 'AnyMap.Ingredients · sherlock/Tools/AnyMap.lean · NextKB (CC BY 4.0)' };
    } },
  { name: 'next', test: q => /\b(what next|next scene|what should we (build|show)|missing|gaps?)\b/i.test(q),
    run: ({ anymap: a }) => a?.next && ({ read: 'what the machine could show next', evidence: a.next.slice(0, 8).map(b =>
      `${b.class} (${b.size} classes, level ${b.depth}): ${b.candidates.map(k => `${k.class} ${k.size}`).join(', ')}`),
      verdict: `the largest untouched branch near the top: ${a.next[0].class}`, source: 'sherlock/Tools/AnyMap.lean (what next) · NextKB (CC BY 4.0)' }) },
  { name: 'geotime', test: (q, d) => Boolean(d.geotime) && (geoUnit(q, d.geotime) || geoAge(q) !== null),
    run: ({ geotime: g }, q) => {
      const fmt = ma => (ma >= 1000 ? `${+(ma / 1000).toFixed(3)} Ga` : ma >= 1 ? `${ma} Ma` : `${Math.round(ma * 1e6).toLocaleString('en')} years ago`);
      const byId = new Map(g.units.map(u => [u.id, u]));
      const up = u => { const out = []; for (let x = u; x && x.rank !== 'super-eon'; x = byId.get(x.parent)) out.unshift(x); return out; };
      const unit = geoUnit(q, g);
      if (unit) {
        const kids = g.units.filter(u => u.parent === unit.id).sort((a, b) => b.begin - a.begin);
        return { read: `the ${unit.rank} ${unit.name}`, evidence: [`${up(unit).map(u => u.name).join(' › ')}`,
          `FROM ${unit.approx ? 'c. ' : ''}${fmt(unit.begin)} TO ${unit.end ? fmt(unit.end) : 'NOW'} (${+(unit.begin - unit.end).toFixed(4)} million years)`,
          ...(kids.length ? [`ITS ${kids[0].rank.toUpperCase()}S: ${kids.map(k => k.name).join(', ')}`] : [])],
          verdict: `${unit.name}: ${fmt(unit.begin)} to ${unit.end ? fmt(unit.end) : 'now'}`, source: 'International Chronostratigraphic Chart (ICS, CC BY 4.0) · sherlock/GeoTimeQueries.lean' };
      }
      const ma = geoAge(q);
      const chain = g.units.filter(u => u.rank !== 'super-eon' && u.begin >= ma && (u.end < ma || (ma === 0 && u.end === 0)));
      chain.sort((a, b) => (a.begin - a.end) - (b.begin - b.end)).reverse();
      if (!chain.length) return { read: `${fmt(ma)}`, evidence: ['before the Earth: the chart begins at 4,567 Ma'], verdict: 'NOT ON THE CHART', source: 'ICS chart' };
      return { read: `the time ${fmt(ma)}`, evidence: chain.map(u => `${u.rank.toUpperCase()}: ${u.name} (${fmt(u.begin)} to ${u.end ? fmt(u.end) : 'now'})`),
        verdict: chain.map(u => u.name).join(' › '), source: 'International Chronostratigraphic Chart (ICS, CC BY 4.0) · sherlock/GeoTimeQueries.lean' };
    } },
  { name: 'film', test: (q, d) => Boolean(d.film) && FILM.test(q),
    run: ({ film: f }, q) => {
      const ql = q.toLowerCase();
      const min = t => `${+(t * f.film.minutes).toFixed(1)} min`;
      const sym = x => `${x.s} ${x.sym} ${x.o}`;
      const src = `${f.source} · ${f.checks.length} checks hold (${f.checks.slice(0, 3).join(', ')} ...)`;
      const tenth = ql.match(/\bt\s*=\s*(0?\.\d|1(?:\.0)?)\b/);
      const n = /(first|1|one|₁)\s*threshold|threshold\s*(1|one|₁)\b/.test(ql) ? 0 : /(second|2|two|₂)\s*threshold|threshold\s*(2|two|₂)\b/.test(ql) ? 1 : -1;
      if (n >= 0) {
        const th = f.thresholds[n];
        const k = Math.floor(th.time * 10);
        const closes = f.phases.find(p => p.stop === th.time), opens = f.phases.find(p => p.start === th.time);
        const cond = [...th.below.map(([m, v]) => `${m} at most ${v}`), ...th.atLeast.map(([m, v]) => `${m} at least ${v}`)].join(' and ');
        return { read: `${th.id} of ${f.film.title}`, evidence: [
          ...f.facts.filter(x => x.s === th.id && x.sym !== '∊').map(sym),
          `AT t = ${th.time} (${min(th.time)} of ${f.film.minutes}): ${closes?.id} ends, ${opens?.id} begins`,
          `WHEN: ${cond} (0 to 9)`,
          `THE PROSE'S OWN TABLE at t = 0.${k}: ${[...th.below, ...th.atLeast].map(([m]) => `${m} ${f.score[m][k]}`).join(', ')}; ${th.opens} rises to ${f.score[th.opens][k + 1]}`],
          verdict: `${th.opens.toUpperCase()} OPENS`, source: src };
      }
      if (tenth) {
        const k = Math.round(Number(tenth[1]) * 10);
        const ph = f.phases.find(p => p.start <= k / 10 && k / 10 < p.stop) ?? f.phases.at(-1);
        return { read: `${f.film.title} at t = ${k / 10} (${min(k / 10)})`, evidence: Object.entries(f.score).map(([m, vs]) => `${m}: ${vs[k]} ${'▮'.repeat(vs[k])}`),
          verdict: `IN ${ph.id.toUpperCase()}`, source: src };
      }
      const ph = f.phases.find(p => ql.includes(p.id.toLowerCase().replace(/^the /, '')));
      if (ph) return { read: `the phase ${ph.id}`, evidence: [...f.facts.filter(x => x.s === ph.id).map(sym),
        `FROM t = ${ph.start} TO ${ph.stop} (${min(ph.start)} to ${min(ph.stop)})`, `THE RIVER: "${ph.line}"`],
        verdict: `${ph.id.toUpperCase()}: ${min(ph.stop - ph.start)}`, source: src };
      return { read: `${f.film.title}, as facts`, evidence: f.facts.filter(x => x.sym !== '∊' || x.o !== 'mode').map(sym),
        verdict: `${f.facts.length} facts, ${f.phases.length} phases, ${f.thresholds.length} thresholds, ${f.containers.length} containers`, source: src };
    } },
  { name: 'help', test: q => /^(help|\?|what can you answer)/i.test(q),
    run: () => ({ read: 'what Sherlock answers', evidence: [
      'HOW MUCH OF ANY: "coverage", "how much of any", "possible scenes"',
      'WHAT NEXT: "what next?", "what is missing?" (the largest untouched branches)',
      'THE SIMULATOR: "recipes", "a coral reef?" (ingredients, and what each recipe would open)',
      'THE AREAS: "the areas", "biology chapters", "geology", "astronomy", "psychology", "philosophy" (the books, their authorities, the chapters covered)',
      'A CLASS: "which scenes show Heart?", "is CoralReef shown?"',
      'THE RIVER FILM: "the river film", "what happens at the first threshold?", "the deep river", "the film at t = 0.7"',
      'DEEP TIME: "the Jurassic", "300 million years ago", "2.4 Ga" (the geological time scale, eon to age)',
      'A WORD: "moons?", "is there a glacier?" (read through NextKB\'s lexicon: the class, shown or shown as its kind)',
      'A CLAIM: its id (P11.catalogue-repaired), or words from it ("memory kernel")',
      'THE MODEL: "how many claims are refuted?"'], verdict: 'No model is asked: every answer is computed, and Lean checked it.' }) },
  { name: 'coverage', test: q => /\b(coverage|covered|how much|possible scenes|any map|how are we doing)\b/i.test(q),
    run: ({ anymap: a }) => {
      if (!a) return null;
      // the higher levels, comparable (a branch over 4,000 classes opened, AnyMap.Basic Taxonomy.levels)
      const lv = a.levelsPhysical ?? a.branchesPhysical;
      const touched = lv.filter(b => b.shown > 0);
      const untouched = lv.filter(b => b.shown === 0).slice(0, 6);
      return { read: 'how much of Any the machine shows', evidence: [
        `PHYSICAL (${a.physical.root}): ${a.physical.classes} classes, ${a.physical.possibleScenes} possible scenes; shown ${a.physical.shown} (${pct(a.physical.shown, a.physical.classes)})`,
        `PLACES (${a.places.root}): ${a.places.classes} classes; shown ${a.places.shown} (${pct(a.places.shown, a.places.classes)})`,
        `HIGHER LEVELS TOUCHED: ${touched.length} of ${lv.length}: ${touched.slice(0, 8).map(b => `${b.class} ${b.shown}/${b.size}`).join(', ')}`,
        `LARGEST UNTOUCHED: ${untouched.map(b => `${b.class} (${b.size})`).join(', ')}`,
        `NOT IN CYC (counted apart): ${a.extra.join(', ')}`],
        verdict: `${a.physical.shown} of ${a.physical.classes} classes: the counts are theorems (AnyMapQueries, native_decide).`,
        source: 'sherlock/Tools/AnyMap.lean · AnyMapQueries · NextKB (CC BY 4.0)' };
    } },
  { name: 'totals', test: q => /\b(how many|count|totals?)\b.*\bclaims?\b|\b(refuted|verified|open) claims?\b/i.test(q),
    run: ({ usc }) => usc && ({ read: 'the model\'s claims', evidence: Object.entries(usc.claims).map(([k, v]) => `${k.replace(/_/g, ' ').toUpperCase()}: ${v}`),
      verdict: `${usc.claims.total} claims, as the Lean kernel computed their states.`, source: 'sherlock/usc.py app · the model\'s export' }) },
  { name: 'claim', test: (q, d) => d.claims.some(c => q.includes(c.id)),
    run: ({ claims }, q) => {
      const c = claims.find(x => q.includes(x.id));
      const above = claims.filter(x => x.rests_on?.includes(c.id)).map(x => x.id);
      return { read: `the claim ${c.id}`, evidence: [`STATE: ${c.state}`, `LABELS: ${c.labels.join(', ') || 'none'}`, `DOCUMENT AGAINST THE MODEL: ${c.verdict || 'not recorded'}`,
        `RESTS ON: ${c.rests_on.join(', ') || 'nothing'}`, `WHAT RESTS ON IT: ${above.join(', ') || 'nothing'}`, `TEXT: ${c.text}`],
        verdict: c.state.split(':')[0].toUpperCase(), source: `${c.at} (${c.name})` };
    } },
  { name: 'class', test: (q, d) => Boolean(d.anymap) && classHits(q, d.anymap).length > 0,
    run: ({ anymap: a }, q) => {
      const hits = classHits(q, a);
      const ev = [];
      for (const cls of hits.slice(0, 4)) {
        const scenes = a.scenes.filter(s => s.classes.includes(cls) || s.extra.includes(cls));
        const path = a.paths?.[cls];
        const extra = a.extra.includes(cls);
        ev.push(`${cls}${extra ? ' (not a Cyc class: the programme\'s own, counted apart)' : ''}: shown by ${scenes.map(s => `${s.id} (${s.kind})`).join(', ')}${path && !extra ? `; in Cyc: ${path.join(' → ')}` : ''}`);
      }
      return { read: `the class${hits.length > 1 ? 'es' : ''} ${hits.slice(0, 4).join(', ')}`, evidence: ev,
        verdict: 'SHOWN', source: 'AnyMap.Scenes · anymap.json' };
    } },
  { name: 'lexicon', test: (q, d) => Boolean(d.lexicon && d.anymap) && lexHits(q, d.lexicon).length > 0,
    run: ({ anymap: a, lexicon: lx }, q) => {
      const hits = lexHits(q, lx);
      const ev = [];
      let shown = 0;
      for (const [w, cls] of hits.slice(0, 4)) {
        const [parent, kind] = lx.classes[cls];
        const scenes = a.scenes.filter(s => s.classes.includes(kind)).map(s => s.id);
        if (kind === cls) { shown++; ev.push(`"${w}" → ${cls}: SHOWN by ${scenes.join(', ')}`); }
        else ev.push(`"${w}" → ${cls} (a kind of ${parent}): not shown itself; its kind ${kind} is, in ${scenes.join(', ')}`);
      }
      return { read: `the word${hits.length > 1 ? 's' : ''} ${hits.slice(0, 4).map(([w]) => `"${w}"`).join(', ')}, through NextKB's lexicon`, evidence: ev,
        verdict: shown ? 'SHOWN' : 'SHOWN AS ITS KIND: a scene of its own would add it to the Any map',
        source: 'NextKB\'s FrameNet translations and names (CC BY 4.0), read by sherlock/Tools/Lexicon.lean · AnyMap.Scenes' };
    } },
  { name: 'words', test: (q, d) => claimHits(q, d.claims).length > 0,
    run: ({ claims }, q) => {
      const hits = claimHits(q, claims);
      return { read: `claims that say ${keywords(q).map(w => `"${w}"`).join(' and ')}`, evidence: hits.slice(0, 6).map(c => `${c.id}: ${c.state.split(':')[0]} · ${c.text.slice(0, 120)}`),
        verdict: `${hits.length} claim${hits.length === 1 ? '' : 's'} found`, source: 'claims.json (the model\'s export)' };
    } },
];

const keywords = q => words(q).filter(w => w.length > 2 && !STOP.has(w));
// a question about the River Film (not the theory's consciousness threshold: a threshold is the film's only when
// numbered, or said with the film)
const FILM = /\b(river film|the film|film's|departure|descent|deep river|trilogy of containers)\b|\b(first|second|1|2|one|two|₁|₂)\s*threshold|threshold\s*(1|2|₁|₂)\b|\bt\s*=\s*(0?\.\d|1(\.0)?)\b/i;
// a unit of the chart named in the question (the longest name first, as a whole word)
function geoUnit(q, g) {
  const ql = ` ${q.toLowerCase().replace(/[^a-z0-9]+/g, ' ')} `;
  return [...g.units].sort((a, b) => b.name.length - a.name.length).find(u => ql.includes(` ${u.name.toLowerCase()} `)) ?? null;
}
// a time in the question: "300 million years ago", "300 Ma", "2.4 Ga", "12,000 years ago"
function geoAge(q) {
  const m = q.toLowerCase().replace(/,/g, '').match(/(\d+(?:\.\d+)?)\s*(ga|ma|ka|billion years|million years|thousand years|years)\b/);
  if (!m) return null;
  const n = Number(m[1]);
  return { ga: n * 1000, 'billion years': n * 1000, ma: n, 'million years': n, ka: n / 1000, 'thousand years': n / 1000, years: n / 1e6 }[m[2]];
}
// a class the scenes name, or one of the programme's own (extra), said in the question: as written, or in words
function classHits(q, a) {
  const all = [...new Set(a.scenes.flatMap(s => [...s.classes, ...s.extra]))];
  const ql = ` ${q.toLowerCase().replace(/[^a-z0-9]+/g, ' ')} `;
  return all.filter(c => ql.includes(` ${c.toLowerCase()} `) || ql.includes(` ${camel(c)} `));
}
// the question's phrases (three words down to one, plurals folded) that NextKB's lexicon reads as a class the machine
// shows, itself or as a kind: [word, class], the longest phrase first, each word once
const singular = w => w.replace(/ies$/, 'y').replace(/(ch|sh|x|ss)es$/, '$1').replace(/([^s])s$/, '$1');
const tokens = q => words(q).filter(w => !/^[\d.\-]+$/.test(w));
// every phrase a question offers: [start, length, the phrase and its singular]
function phrases(q) {
  const t = tokens(q), out = [];
  for (let n = 3; n >= 1; n--) for (let i = 0; i + n <= t.length; i++) {
    if (n === 1 && STOP.has(t[i])) continue;
    const phrase = t.slice(i, i + n).join(' ');
    out.push([i, n, [...new Set([phrase, singular(phrase)])]]);
  }
  return out;
}
// the longest phrases a lookup knows, each word once: [word, what the lookup gave]
function pickHits(q, lookup) {
  const out = [], used = new Set();
  for (const [i, n, forms] of phrases(q)) {
    if ([...Array(n).keys()].some(k => used.has(i + k))) continue;
    const w = forms.find(x => lookup(x));
    if (!w) continue;
    out.push([w, lookup(w)]);
    for (let k = 0; k < n; k++) used.add(i + k);
  }
  return out;
}
const lexHits = (q, lx) => pickHits(q, w => lx.words[w]?.[0]);
function claimHits(q, claims) {
  const k = keywords(q);
  if (!k.length) return [];
  return claims.filter(c => k.every(w => c.text.toLowerCase().includes(w)));
}

/** Answer a question from the computed data, or null when no reading fits. */
export async function askSherlock(question, { base = './' } = {}) {
  const d = await load(base);
  const q = question.trim();
  for (const r of RULES) {
    if (!r.test(q, d)) continue;
    const a = r.run(d, q);
    if (a) return { rule: r.name, source: a.source ?? 'Sherlock', ...a };
  }
  return null;
}

/** ASK SHERLOCK, LIVE (ISS-155): the question's words looked up in the full lexicon through MOTHER's bridge (every
 *  class of the Any map that NextKB names, not only the ones the app's small file holds); null when none is known. */
export async function askSherlockLive(question, { bridge }) {
  const forms = [...new Set(phrases(question).flatMap(([, , f]) => f))];
  if (!forms.length) return null;
  const r = await fetch(`${bridge}/sherlock/words?${forms.map(w => `w=${encodeURIComponent(w)}`).join('&')}`).then(x => x.json()).catch(() => null);
  if (!r?.found) return r?.error ? { rule: 'live', live: true, read: 'the full lexicon', evidence: [r.error], verdict: 'NOT READ', source: 'MOTHER\'s bridge' } : null;
  const hits = pickHits(question, w => r.found[w]);
  if (!hits.length) return null;
  let shown = 0, kinds = 0;
  const evidence = hits.slice(0, 4).map(([w, rows]) => {
    const { class: c, parent, kind, scenes } = rows[0];
    const also = rows.length > 1 ? ` (also: ${rows.slice(1).map(x => x.class).join(', ')})` : '';
    if (kind === c) { shown++; return `"${w}" → ${c}${also}: SHOWN by ${scenes.join(', ')}`; }
    if (kind) { kinds++; return `"${w}" → ${c} (a kind of ${parent})${also}: not shown itself; its kind ${kind} is, in ${scenes.join(', ')}`; }
    return `"${w}" → ${c} (a kind of ${parent})${also}: Cyc knows it; the machine shows neither it nor any kind of it`;
  });
  return { rule: 'live', live: true, read: `the word${hits.length > 1 ? 's' : ''} ${hits.slice(0, 4).map(([w]) => `"${w}"`).join(', ')}, in the full lexicon`, evidence,
    verdict: shown ? 'SHOWN' : kinds ? 'SHOWN AS ITS KIND' : 'NOT SHOWN: a gap the Any map counts',
    source: 'LIVE · bld/sherlock/words.json (sherlock/Tools/Lexicon.lean) · NextKB (CC BY 4.0)' };
}

/** The answer as the cheatsheets' Sherlock box: what was asked, read as; the evidence; the verdict; where from. */
export function sherlockHud(a) {
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const box = document.createElement('div');
  box.className = 'mother-answer sherlock-hud';
  box.innerHTML = `<p class="sherlock-hud__head">SHERLOCK // COMPUTED${a.live ? ' · LIVE' : ''} · READ AS: ${esc(a.read)}</p>` +
    `<ul>${a.evidence.map(e => `<li>${esc(e)}</li>`).join('')}</ul>` +
    `<p class="sherlock-hud__verdict">VERDICT: ${esc(a.verdict)}</p><p class="sherlock-hud__source">${esc(a.source)}</p>`;
  return box;
}
