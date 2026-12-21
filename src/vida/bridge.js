/* Vida Hub bridge: MangoTube shows this page in a hidden frame to list the videos in your Storage Hub. Only names, lengths and small pictures are sent, and only to Mango. Uncopyright. */
(function () {
  'use strict';
  const local = /^(localhost|127\.0\.0\.1)$/.test(location.hostname), from = new URLSearchParams(location.search).get('from') || '';
  if (window.parent === window || !(from === 'https://mango.radii-office.com' || (local && /^http:\/\/(localhost|127\.0\.0\.1):\d+$/.test(from)))) return;
  const send = (m) => window.parent.postMessage(Object.assign({ type: 'vida-hub' }, m), from);
  const r = indexedDB.open('vida-hub', 1);
  r.onupgradeneeded = () => { r.result.createObjectStore('videos', { keyPath: 'id' }); r.result.createObjectStore('media', { keyPath: 'key' }).createIndex('vid', 'vid'); };
  r.onerror = () => send({ error: true, videos: [] });
  r.onsuccess = () => {
    const q = r.result.transaction('videos', 'readonly').objectStore('videos').getAll();
    q.onerror = () => send({ error: true, videos: [] });
    q.onsuccess = () => send({ videos: q.result.sort((a, b) => b.saved - a.saved).map((v) => ({ id: v.id, name: v.name, dur: v.dur, w: v.w, h: v.h, thumb: v.thumb, clips: v.clips })) });
  };
})();
