// sw.js (ISS-132): the Soma Machine installed from the browser works offline. The page and its model are fetched
// from the network when it is there (so a new release is seen at once) and kept; without a network, the kept copy
// is served. The built assets have hashed names, so once kept they are served from the cache.
const CACHE = 'soma-machine-v1';

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE).then(c => c.addAll(['./', './index.html', './manifest.webmanifest'])).then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k.startsWith('soma-machine-') && k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', event => {
  const req = event.request;
  const url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== self.location.origin) return;
  // hashed assets never change: the cache first
  if (url.pathname.includes('/assets/')) {
    event.respondWith(caches.match(req).then(hit => hit ?? fetch(req).then(res => {
      if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
      return res;
    })));
    return;
  }
  // everything else: the network first, the kept copy when offline
  event.respondWith(fetch(req).then(res => {
    if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
    return res;
  }).catch(() => caches.match(req, { ignoreSearch: req.mode === 'navigate' })
    .then(hit => hit ?? (req.mode === 'navigate' ? caches.match('./index.html') : Response.error()))));
});
