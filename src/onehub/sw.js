// Onehub's little offline helper: the pages of Onehub itself are kept so it opens without a network (the Radii apps inside it have their own offline support).
const C = 'onehub-v2';
self.addEventListener('install', (e) => { e.waitUntil(caches.open(C).then((c) => c.addAll(['./', 'onehub.css', 'catalog.js', 'store.js', 'sync.js', 'notify.js', 'phosphor.js', 'shell.js', 'native.js', 'main.js', 'favicon.svg', 'favicon-96.png']).catch(() => { }))); self.skipWaiting(); });
self.addEventListener('activate', (e) => { e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== C).map((k) => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', (e) => {
  const u = new URL(e.request.url); if (e.request.method !== 'GET' || u.origin !== location.origin) return;
  e.respondWith(fetch(e.request).then((r) => { if (r.ok) { const cp = r.clone(); caches.open(C).then((c) => c.put(e.request, cp)); } return r; }).catch(() => caches.match(e.request)));
});
