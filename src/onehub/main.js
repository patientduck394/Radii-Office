/* Onehub start: load the saved copy, draw the tablet, connect the Radii apps (the bridge), Phosphor and the watchers that make notifications. */
(async function () {
  'use strict';
  const OH = window.OH;
  await OH.loadMirror();
  OH.start();
  const bgPause = () => { if (window.VidaBg) VidaBg.paused = OH.state.theme.wall !== 'pool' || !!OH.state.theme.custom; }; bgPause(); OH.on('state', bgPause);
  OH.sync.connect();
  OH.phos.start();
  OH.watchStart();
  const p = new URLSearchParams(location.search);
  if (p.get('app')) setTimeout(() => OH.open(p.get('app'), { file: p.get('file') }), 300);
  if (!OH.state.welcomed) { OH.state.welcomed = true; OH.save(); setTimeout(() => OH.notify({ app: 'system', title: 'Welcome to Onehub', body: 'All your Radii apps, documents and notifications are here.', key: 'welcome' }), 1200); }
  if ('serviceWorker' in navigator && OH.isHub) { try { navigator.serviceWorker.register('sw.js'); } catch (e) { /* no offline support */ } }
})();
