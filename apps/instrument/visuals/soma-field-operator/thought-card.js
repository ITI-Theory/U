// thought-card.js: ONE CARD FOR A THOUGHT (ISS-149; the author, 1 Dec, in GRAPH and THE THOUGHTS IN THE BRAIN: "i need
// mouse drill down on the node ... and end up with chat .md locations in a panel (not neovim) ... need more nav"). A
// thread from the chats: what it was, what became of it, its concepts, where it went (an issue, an artefact), its
// chat; and WHAT WAS SAID: the author's prompts of the thread, each with its place in the chat file (Me/chats/...:line),
// read through MOTHER's bridge from the private repository, so only on this machine (bridge.py chat_thread; a personal
// thread is never shown). The graph's views share it; the brain, the board and the USC screen are next.

const FATE = { implemented: 'BUILT', queued: 'QUEUED', parked: 'PARKED', discarded: 'A DEAD END', untriaged: 'NOT YET READ' };
const COLOUR = { implemented: '#56f0a2', queued: '#4d9bff', parked: '#9aa3ad', discarded: '#ff4d6d' };
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const bridgeUrl = () => {
  try { return (localStorage.getItem('mother-bridge-url') || localStorage.getItem('mother-bridge') || 'http://127.0.0.1:8765').replace(/\/$/, ''); }
  catch { return 'http://127.0.0.1:8765'; }
};

/** The thread's chat stamp and id from a graph node's id ("t:20260605_204722:sherlock-thesis"). */
export function threadOf(d) {
  const m = String(d?.id ?? '').match(/^t:(\d{8}_\d+):(.+)$/);
  return m ? { chat: m[1], thread: m[2] } : null;
}

/** The card's HTML: the thread, then a button that brings what was said. `wentTo`: labels of what it led to. */
export function thoughtCardHtml(d, { wentTo = [], where = '' } = {}) {
  const t = threadOf(d);
  const month = d.month ? `${d.month.slice(0, 4)}-${d.month.slice(4)}` : '';
  return `<div class="tcard"><h2>${esc(d.title || d.label)}</h2>`
    + `<p><span class="dg-tag" style="background:${COLOUR[d.fate] ?? '#b388ff'}">${FATE[d.fate] ?? esc(d.fate ?? 'THREAD')}</span> ${esc(d.product ?? '')} ${month}${where ? ` · ${esc(where)}` : ''}</p>`
    + (d.reason ? `<p>${esc(d.reason)}</p>` : '')
    + (d.concepts?.length ? `<p>concepts: ${esc(d.concepts.join(', '))}</p>` : '')
    + (wentTo.length ? `<p>went to: ${esc(wentTo.join(', '))}</p>` : '')
    + (t ? `<p>the chat ${esc(t.chat)} · thread <code>${esc(t.thread)}</code></p><p><button type="button" class="tcard__said" data-chat="${esc(t.chat)}" data-thread="${esc(t.thread)}">WHAT WAS SAID ▸</button></p><div class="tcard__prompts"></div>` : '')
    + '</div>';
}

/** Make a card's WHAT WAS SAID button fetch the prompts into the card (call after putting the HTML in place). */
export function wireThoughtCard(root) {
  const b = root.querySelector('.tcard__said');
  if (!b) return;
  b.addEventListener('click', async () => {
    const box = root.querySelector('.tcard__prompts');
    box.textContent = 'reading the chat ...';
    try {
      const r = await fetch(`${bridgeUrl()}/chats/thread?chat=${encodeURIComponent(b.dataset.chat)}&thread=${encodeURIComponent(b.dataset.thread)}`).then(x => x.json());
      if (r.error) { box.textContent = r.error; return; }
      box.innerHTML = `<p class="tcard__file" title="the chat file, in the private repository">${esc(r.file)}</p>`
        + `<p>${esc(r.topic)}${r.ref ? ` → ${esc(r.ref)}` : ''}</p>`
        + r.prompts.map(p => `<div class="tcard__prompt"><p class="tcard__at"><b>#${p.index}</b> ${esc(p.time)} · <span class="tcard__loc" title="click to copy">${esc(r.file)}:${p.line}</span></p><p>${esc(p.text)}</p></div>`).join('')
        + (r.prompts.length ? '' : '<p>(no prompts found: the chat file may have moved)</p>');
      for (const loc of box.querySelectorAll('.tcard__loc')) loc.addEventListener('click', () => navigator.clipboard?.writeText(loc.textContent));
      b.remove();
    } catch {
      box.textContent = 'MOTHER\'s bridge does not answer (start it: apps/instrument/mother/run_bridge.ps1); the chats are private, read on this machine only';
    }
  });
}

export function injectThoughtCardStyles() {
  if (document.querySelector('#tcard-styles')) return;
  const style = document.createElement('style');
  style.id = 'tcard-styles';
  style.textContent = `
    .tcard__said { font: 700 10px 'Space Mono', monospace; color: #070a16; background: #5ee7ff; border: 0; padding: 4px 8px; cursor: pointer; }
    .tcard__prompts { max-height: 46vh; overflow: auto; }
    .tcard__file { color: #ffd166; word-break: break-all; }
    .tcard__prompt { margin: 6px 0; padding: 4px 6px; border-left: 2px solid #5ee7ff; background: rgba(94,231,255,.05); }
    .tcard__prompt p { margin: 2px 0; }
    .tcard__at { font-size: 10px; color: #9fb4ff; }
    .tcard__loc { cursor: copy; text-decoration: underline dotted; }
    .tcard__list button { display: block; width: 100%; text-align: left; margin: 2px 0; padding: 3px 5px; font: 11px 'Space Mono', monospace;
      color: #e8eefc; background: rgba(94,231,255,.06); border: 1px solid rgba(94,231,255,.25); cursor: pointer; }
    .tcard__list button:hover { border-color: #5ee7ff; }
  `;
  document.head.append(style);
}

/** A list of threads to drill into (a region's, a concept's): each a button carrying the node's id. */
export function threadListHtml(threads, title = 'THE THREADS') {
  return `<div class="tcard__list"><p>${esc(title)} (${threads.length}), newest first:</p>`
    + [...threads].sort((a, b) => String(b.month).localeCompare(String(a.month))).slice(0, 60)
      .map(t => `<button type="button" data-node="${esc(t.id)}"><span style="color:${COLOUR[t.fate] ?? '#b388ff'}">●</span> ${esc(t.title || t.label)}</button>`).join('')
    + (threads.length > 60 ? `<p>and ${threads.length - 60} more</p>` : '') + '</div>';
}
