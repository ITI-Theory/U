// credits.js: the CREDITS page (ISS-140): the Entries table of CREDITS.md, the one list of outside works, shown in
// the app itself, as the licences ask (NextKB's credit verbatim, BodyParts3D's, Copernicus', OpenStreetMap's ...).
import md from './CREDITS.md?raw';

const esc = s => s.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const code = s => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>');

export function entries(text) {
  const part = text.split(/^## Entries\s*$/m)[1] ?? '';
  return part.split(/^## /m)[0].split('\n')
    .filter(l => l.startsWith('|') && !/^\|\s*(Use|---)/.test(l))
    .map(l => l.slice(1, l.trimEnd().endsWith('|') ? l.trimEnd().length - 1 : undefined).split(' | ').map(c => c.trim()));
}

const body = document.getElementById('credits-rows');
if (body) body.innerHTML = entries(md).map(([use, work, who, licence, credit]) =>
  `<tr><td>${code(use)}</td><td>${code(work)}</td><td>${esc(who)}</td><td>${esc(licence)}</td><td class="credit">${code(credit ?? '')}</td></tr>`).join('');
