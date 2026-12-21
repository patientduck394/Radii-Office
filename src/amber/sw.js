/* ========================================================
   AMBER SERVICE WORKER — offline-first app shell!
   ======================================================== */
const AMBER_CACHE = 'amber-shell-v20261204a';

const APP_SHELL = [
  './',
  './index.html',
  './slides-style.css?v=20261219p',
  './slides-app.js?v=20261219p',
  './office-shell.js?v=20261219p',
  './office-shell.css?v=20261219p',
  './amber-show.js?v=20261219p',
  './amber-office.js?v=20261219p',
  './amber-office.css?v=20261219p',
  './radii-images.js?v=20261219p',
  './images-glue.js?v=20261219p',
  './drawio-plugin.js?v=20261132h',
  './drawio-glue.js?v=20261132h',
  './radii-table.js?v=20261220k',
  './table-glue.js?v=20261219p',
  './radii-file.js?v=20261219p',
  './radii-collab.js?v=20261219p',
  './radii-collab.css?v=20261219p',
  './amber-keydown.js?v=20261219p',
  './amber-annotate.js?v=20261219p',
  './collab-amber.js?v=20261219p',
  './manifest.json',
  './favicon.svg',
  './favicon-96.png',
  './apple-touch-icon.png',
  './icon-192.png',
  './icon-512.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(AMBER_CACHE).then((cache) => cache.addAll(APP_SHELL)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== AMBER_CACHE && k.indexOf('amber-shell-') === 0).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  // Same-origin GETs only — fonts/CDN traffic passes straight through!
  if (req.method !== 'GET' || new URL(req.url).origin !== self.location.origin) return;
  event.respondWith(
    caches.match(req, { ignoreSearch: false }).then((hit) => {
      if (hit) return hit;
      return fetch(req).then((res) => {
        const copy = res.clone();
        caches.open(AMBER_CACHE).then((cache) => cache.put(req, copy));
        return res;
      }).catch(() => {
        // Offline navigation fallback lands back on the deck!
        if (req.mode === 'navigate') return caches.match('./index.html');
        // an older saved version of the same file is better than nothing
        return caches.match(req, { ignoreSearch: true }).then((old) => old || Response.error());
      });
    })
  );
});
