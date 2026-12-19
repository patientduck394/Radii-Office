/* Writeout service worker: offline-first app shell, zero dependencies! */
var WRITEOUT_CACHE = 'writeout-shell-v20261202h';
var WRITEOUT_SHELL = [
  './',
  'index.html',
  'app.js?v=20261219c',
  'chip-guard.js?v=20261219c',
  'overlay-image.js?v=20261219c',
  'style.css?v=20261219c',
  'keydown.css?v=20261219c',
  'keydown-packs.js?v=20261219c',
  'settings.js?v=20261219c',
  'settings.css?v=20261219c',
  'block-editor.js?v=20261219c',
  'image-resize.js?v=20261219c',
  'office-shell.js?v=20261219c',
  'office-shell.css?v=20261219c',
  'writeout-office.js?v=20261219c',
  'writeout-pro.js?v=20261219c',
  'writeout-annotator.js?v=20261219c',
  'unique-styles.css?v=20261219c',
  'annotate-hl.css?v=20261219c',
  'writeout-office.css?v=20261219c',
  'radii-images.js?v=20261219c',
  'images-glue.js?v=20261219c',
  'keydown-guide.js?v=20261219c',
  'inkpath-kv-plugin.js?v=20261219c',
  'zonerider-scene.js?v=20261219c',
  'radii-file.js?v=20261219c',
  'radii-collab.js?v=20261219c',
  'radii-collab.css?v=20261219c',
  'collab-kd.js?v=20261219c',
  'manifest.json',
  'latex.js?v=20261219c',
  'keydown-doc.js?v=20261219c',
  'keydown-next.js?v=20261219c',
  'radii-table.js?v=20261219c',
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
