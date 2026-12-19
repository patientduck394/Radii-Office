/* Writeout service worker: offline-first app shell, zero dependencies! */
var WRITEOUT_CACHE = 'writeout-shell-v20261202h';
var WRITEOUT_SHELL = [
  './',
  'index.html',
  'app.js?v=20261219l',
  'chip-guard.js?v=20261219l',
  'overlay-image.js?v=20261219l',
  'style.css?v=20261219l',
  'keydown.css?v=20261219l',
  'keydown-packs.js?v=20261219l',
  'settings.js?v=20261219l',
  'settings.css?v=20261219l',
  'block-editor.js?v=20261219l',
  'image-resize.js?v=20261219l',
  'office-shell.js?v=20261219l',
  'office-shell.css?v=20261219l',
  'writeout-office.js?v=20261219l',
  'writeout-pro.js?v=20261219l',
  'writeout-annotator.js?v=20261219l',
  'unique-styles.css?v=20261219l',
  'annotate-hl.css?v=20261219l',
  'writeout-office.css?v=20261219l',
  'radii-images.js?v=20261219l',
  'images-glue.js?v=20261219l',
  'keydown-guide.js?v=20261219l',
  'inkpath-kv-plugin.js?v=20261219l',
  'zonerider-scene.js?v=20261219l',
  'radii-file.js?v=20261219l',
  'radii-collab.js?v=20261219l',
  'radii-collab.css?v=20261219l',
  'collab-kd.js?v=20261219l',
  'manifest.json',
  'latex.js?v=20261219l',
  'keydown-doc.js?v=20261219l',
  'keydown-next.js?v=20261219l',
  'radii-table.js?v=20261219l',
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
