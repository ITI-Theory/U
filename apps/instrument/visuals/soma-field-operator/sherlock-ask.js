// sherlock-ask.js: ASK SHERLOCK (ISS-155; the author, 3 Dec: "add to MOTHER a tick box for ask Sherlock? could that
// work with no LLM ... to get that cool Sherlock HUD like you see in the cheatsheets"). No model: the question is read
// against a few fixed patterns, and the answer is what the tools computed and Lean checked, read from public/model:
//   anymap.json  how much of Any the machine shows (sherlock/Tools/AnyMap.lean; checked by AnyMapQueries)
//   claims.json  every claim of the model with its state, labels, verdict and what it rests on (sherlock/usc.py app)
//   usc.json     the totals (the same)
// An answer is COMPUTED: nothing is generated. A question no pattern reads gets null, and MOTHER says so.

let data = null;
function load(base) {
  const get = f => fetch(`${base}model/${f}`).then(r => (r.ok ? r.json() : null)).catch(() => null);
  data ??= Promise.all([get('anymap.json'), get('claims.json'), get('usc.json')])
    .then(([anymap, claims, usc]) => ({ anymap, claims: claims?.claims ?? [], usc }));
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
  { name: 'areas', test: q => /\b(areas?|subjects?|chapters?|biology|geology|astronom\w*|psycholog\w*|philosoph\w*|syllabus|the (15|fifteen) books)\b/i.test(q),
    run: ({ anymap: a }, q) => {
      if (!a?.areas) return null;
      const ql = q.toLowerCase();
      const want = /biology|life/.test(ql) ? 'life' : /geolog/.test(ql) ? 'book-geology' : /astronom/.test(ql) ? 'book-physics'
        : /psycholog/.test(ql) ? 'book-neuroscience' : /philosoph/.test(ql) ? 'book-philosophy' : null;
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
  { name: 'help', test: q => /^(help|\?|what can you answer)/i.test(q),
    run: () => ({ read: 'what Sherlock answers', evidence: [
      'HOW MUCH OF ANY: "coverage", "how much of any", "possible scenes"',
      'WHAT NEXT: "what next?", "what is missing?" (the largest untouched branches)',
      'THE SIMULATOR: "recipes", "a coral reef?" (ingredients, and what each recipe would open)',
      'THE AREAS: "the areas", "biology chapters", "geology", "astronomy", "psychology", "philosophy" (the books, their authorities, the chapters covered)',
      'A CLASS: "which scenes show Heart?", "is CoralReef shown?"',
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
  { name: 'words', test: (q, d) => claimHits(q, d.claims).length > 0,
    run: ({ claims }, q) => {
      const hits = claimHits(q, claims);
      return { read: `claims that say ${keywords(q).map(w => `"${w}"`).join(' and ')}`, evidence: hits.slice(0, 6).map(c => `${c.id}: ${c.state.split(':')[0]} · ${c.text.slice(0, 120)}`),
        verdict: `${hits.length} claim${hits.length === 1 ? '' : 's'} found`, source: 'claims.json (the model\'s export)' };
    } },
];

const keywords = q => words(q).filter(w => w.length > 2 && !STOP.has(w));
// a class the scenes name, or one of the programme's own (extra), said in the question: as written, or in words
function classHits(q, a) {
  const all = [...new Set(a.scenes.flatMap(s => [...s.classes, ...s.extra]))];
  const ql = ` ${q.toLowerCase().replace(/[^a-z0-9]+/g, ' ')} `;
  return all.filter(c => ql.includes(` ${c.toLowerCase()} `) || ql.includes(` ${camel(c)} `));
}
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

/** The answer as the cheatsheets' Sherlock box: what was asked, read as; the evidence; the verdict; where from. */
export function sherlockHud(a) {
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const box = document.createElement('div');
  box.className = 'mother-answer sherlock-hud';
  box.innerHTML = `<p class="sherlock-hud__head">SHERLOCK // COMPUTED · READ AS: ${esc(a.read)}</p>` +
    `<ul>${a.evidence.map(e => `<li>${esc(e)}</li>`).join('')}</ul>` +
    `<p class="sherlock-hud__verdict">VERDICT: ${esc(a.verdict)}</p><p class="sherlock-hud__source">${esc(a.source)}</p>`;
  return box;
}
