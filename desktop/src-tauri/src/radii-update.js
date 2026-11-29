// "Update available": every Radii Office desktop app loads this script when its window opens (main.rs adds it, with window.__RADII_BUILD).
// It asks GitHub which installer is the newest one published for this app on this kind of computer. If that installer was published
// more than an hour after this copy was built, a small button appears. Clicking it downloads the new installer into the Downloads folder
// and the app opens it, so installing the update is one more click.
(() => {
  'use strict';
  if (window.top !== window || window.__radiiUpdateLoaded) return;
  window.__radiiUpdateLoaded = true;
  const B = window.__RADII_BUILD;
  if (!B || !B.built || !B.file) return;
  const API = 'https://api.github.com/repos/patientduck394/Radii-Office/releases/tags/desktop';
  const GRACE = 60 * 60 * 1000;   // the installer of the same build is published up to ~40 minutes after the build, so only a clearly newer one counts
  let btn = null;
  let url = '';
  let busy = false;

  const style = () => {
    if (document.getElementById('radii-update-style')) return;
    const s = document.createElement('style');
    s.id = 'radii-update-style';
    // Poolside Dark, soft style: dark teal glass, a thin ring and a tint, never a solid fill
    s.textContent = `
      #radii-update { position: fixed; right: 16px; bottom: 16px; z-index: 2147483000; display: inline-flex; align-items: center; gap: 8px; padding: 9px 16px 9px 12px; border-radius: 999px; cursor: pointer;
        font: 700 13px/1 ui-rounded, 'SF Pro Rounded', 'Segoe UI', system-ui, -apple-system, sans-serif; letter-spacing: .01em; color: #ffd9ad;
        background: linear-gradient(180deg, rgba(255, 155, 61, .24), rgba(255, 155, 61, .12)), rgba(5, 48, 58, .92); border: 0; box-shadow: inset 0 0 0 1px rgba(255, 155, 61, .55), 0 10px 28px rgba(0, 10, 16, .55), 0 0 22px rgba(255, 155, 61, .18);
        backdrop-filter: blur(12px); -webkit-backdrop-filter: blur(12px); animation: radii-up-in .55s cubic-bezier(.2, 1.4, .4, 1) both, radii-up-glow 2.6s ease-in-out .6s infinite; transition: transform .2s cubic-bezier(.2, 1.4, .4, 1), background .2s ease; }
      #radii-update:hover { transform: translateY(-2px); background: linear-gradient(180deg, rgba(255, 155, 61, .34), rgba(255, 155, 61, .18)), rgba(5, 48, 58, .94); }
      #radii-update:active { transform: scale(.96); }
      #radii-update svg { width: 17px; height: 17px; flex: none; }
      #radii-update[data-busy] { animation: none; opacity: .9; cursor: default; }
      @keyframes radii-up-in { from { opacity: 0; transform: translateY(14px) scale(.9); } to { opacity: 1; transform: none; } }
      @keyframes radii-up-glow { 0%, 100% { box-shadow: inset 0 0 0 1px rgba(255, 155, 61, .55), 0 10px 28px rgba(0, 10, 16, .55), 0 0 14px rgba(255, 155, 61, .12); } 50% { box-shadow: inset 0 0 0 1px rgba(255, 155, 61, .8), 0 10px 28px rgba(0, 10, 16, .55), 0 0 28px rgba(255, 155, 61, .3); } }
      @media (prefers-reduced-motion: reduce) { #radii-update { animation: none; } }`;
    document.head.append(s);
  };
  const label = (t) => {
    btn.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11m0 0 4.5-4.5M12 15l-4.5-4.5"/><path d="M5 19.5h14"/></svg><span></span>';
    btn.lastChild.textContent = t;
  };
  const show = () => {
    if (!document.body) return;
    style();
    if (!btn) {
      btn = document.createElement('button');
      btn.id = 'radii-update';
      btn.type = 'button';
      btn.title = 'A newer version of ' + (B.name || 'this app') + ' is ready. Click to download it and open the installer.';
      btn.addEventListener('click', start);
      document.body.append(btn);
    }
    if (!busy) label('Update available');
  };
  const hide = () => { if (btn) { btn.remove(); btn = null; } };
  function start() {
    if (busy || !url) return;
    busy = true;
    btn.setAttribute('data-busy', '1');
    label('Downloading the update…');
    // a download: the app saves it in the Downloads folder and opens the installer when it is done
    const a = document.createElement('a');
    a.href = url;
    a.download = B.file;
    a.rel = 'noopener';
    document.body.append(a);
    a.click();
    a.remove();
    setTimeout(() => { if (btn) label('Opening the installer…'); }, 6000);
    setTimeout(() => { busy = false; if (btn) { btn.removeAttribute('data-busy'); label('Update available'); } }, 30000);
  }
  async function check() {
    try {
      const r = await fetch(API, { headers: { accept: 'application/vnd.github+json' }, cache: 'no-store' });
      if (!r.ok) return;
      const rel = await r.json();
      const a = (rel.assets || []).find((x) => x.name === B.file);
      if (!a) return;
      if (Date.parse(a.updated_at) - Date.parse(B.built) > GRACE) {
        url = a.browser_download_url;
        show();
      } else hide();
    } catch (e) {
      /* offline or rate limited: no button, try again later */
    }
  }
  window.__radiiUpdateCheck = check;
  const go = () => { setTimeout(check, 3000); setInterval(check, 30 * 60 * 1000); };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
