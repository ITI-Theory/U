// library-link.js: one helper for every panel (ISS-152: "LINKS from the panels: Sherlock's concepts, the morphism's
// SOURCE, USC's claims, the chart table, the Hall's doors, each to the chapter or section in the HTML edition"). An
// address in THE LIBRARY: the book or paper `id` opened, its HTML edition read at once and, with `at`, scrolled to
// the first place that word is said (library.js finds it in the edition and marks it). With `anchor` (ISS-168: a
// TTLib link target, `eq-<id>` or `level-<id>`, bld/usc/ttlib-index.json), it lands there, in the HTML or the PDF.
export function libraryHref(id, { at = '', read = true, anchor = '' } = {}) {
  const q = new URLSearchParams({ open: id });
  if (read) q.set('read', '1');
  if (at) q.set('at', at);
  if (anchor) q.set('anchor', anchor);
  return `./library.html?${q}`;
}

// SETTINGS › DOCUMENTS (ISS-168): a link to a document opens its HTML edition or its PDF; per device, HTML by default.
export const docFormat = () => { try { return localStorage.getItem('soma-doc-format') === 'pdf' ? 'pdf' : 'html'; } catch { return 'html'; } };
export const setDocFormat = f => { try { localStorage.setItem('soma-doc-format', f === 'pdf' ? 'pdf' : 'html'); } catch { /* private mode */ } };
