/* Writeout service worker: offline-first app shell, zero dependencies! */
var WRITEOUT_CACHE = 'writeout-shell-v20261202h';
var WRITEOUT_SHELL = [
  './',
  'index.html',
  'app.js?v=20261219m',
  'chip-guard.js?v=20261219m',
  'overlay-image.js?v=20261219m',
  'style.css?v=20261219m',
  'keydown.css?v=20261219m',
  'keydown-packs.js?v=20261219m',
  'settings.js?v=20261219m',
  'settings.css?v=20261219m',
  'block-editor.js?v=20261219m',
  'image-resize.js?v=20261219m',
  'office-shell.js?v=20261219m',
  'office-shell.css?v=20261219m',
  'writeout-office.js?v=20261219m',
  'writeout-pro.js?v=20261219m',
  'writeout-annotator.js?v=20261219m',
  'unique-styles.css?v=20261219m',
  'annotate-hl.css?v=20261219m',
  'writeout-office.css?v=20261219m',
  'radii-images.js?v=20261219m',
  'images-glue.js?v=20261219m',
  'keydown-guide.js?v=20261219m',
  'inkpath-kv-plugin.js?v=20261219m',
  'zonerider-scene.js?v=20261219m',
  'radii-file.js?v=20261219m',
  'radii-collab.js?v=20261219m',
  'radii-collab.css?v=20261219m',
  'collab-kd.js?v=20261219m',
  'manifest.json',
  'latex.js?v=20261219m',
  'keydown-doc.js?v=20261219m',
  'keydown-next.js?v=20261219m',
  'radii-table.js?v=20261219m',
  'favicon.svg',
  'favicon-96.png',
  'apple-touch-icon.png',
  'icon-192.png',
  'icon-512.png'
];

self.addEventListener('install', function (event) {
  event.waitUntil(
    caches.open(WRITEOUT_CACHE).then(function (cache) {
      return cache.addAll(WRITEOUT_SHELL);
    }).then(function () {
      return self.skipWaiting();
    })
  );
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    caches.keys().then(function (keys) {
      return Promise.all(keys.map(function (key) {
        // only this app's own old copies (the suite's offline copy and the other apps' copies stay)
        if (key !== WRITEOUT_CACHE && key.indexOf('writeout-shell-') === 0) return caches.delete(key);
        return null;
      }));
    }).then(function () {
      return self.clients.claim();
    })
  );
});

self.addEventListener('fetch', function (event) {
  var req = event.request;
  if (req.method !== 'GET') return;
  var url = new URL(req.url);
  // Navigations: network first, shell fallback offline!
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req).then(function (res) {
        const copy = res.clone();
        caches.open(WRITEOUT_CACHE).then(function (cache) { cache.put(req, copy); });
        return res;
      }).catch(function () {
        // the exact page first (so the mobile version opens as itself), then the app's main page
        return caches.match(req, { ignoreSearch: true }).then(function (page) { return page || caches.match('index.html'); }).then(function (hit) { return hit || caches.match('./'); });
      })
    );
    return;
  }
  // Same-origin assets: cache first, network top-up!
  if (url.origin === self.location.origin) {
    event.respondWith(
      caches.match(req).then(function (hit) {
        if (hit) return hit;
        return fetch(req).then(function (res) {
          const copy = res.clone();
          caches.open(WRITEOUT_CACHE).then(function (cache) { cache.put(req, copy); });
          return res;
        }).catch(function () {
          return caches.match(req, { ignoreSearch: true }).then(function (old) { return old || Response.error(); });
        });
      })
    );
  }
});
