// library-link.js: one helper for every panel (ISS-152: "LINKS from the panels: Sherlock's concepts, the morphism's
// SOURCE, USC's claims, the chart table, the Hall's doors, each to the chapter or section in the HTML edition"). An
// address in THE LIBRARY: the book or paper `id` opened, its HTML edition read at once and, with `at`, scrolled to
// the first place that word is said (library.js finds it in the edition and marks it).
export function libraryHref(id, { at = '', read = true } = {}) {
  const q = new URLSearchParams({ open: id });
  if (read) q.set('read', '1');
  if (at) q.set('at', at);
  return `./library.html?${q}`;
}
