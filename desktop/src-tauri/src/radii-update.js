// "Update available": every Radii Office desktop app loads this script when its window opens (main.rs adds it, with window.__RADII_BUILD).
// It asks GitHub which installer is the newest one published for this app on this kind of computer. If that installer was published
// more than an hour after this copy was built, a small button appears. Clicking it updates the app in place: the app downloads the new
// version, replaces itself and opens again (no disk image to open). If that is not possible (the app is not in a place it can write to, or
// it is a development copy), it falls back to downloading the installer into the Downloads folder and opening it.
// Automatic: nobody has to click. Just after the app opens (before anything was typed) a found update starts after a 6 second countdown; while the app
// is open it waits until nobody has typed or clicked for 3 minutes, then counts down 20 seconds. A click on the button during the countdown cancels it
// for this session; typing during the countdown pauses it until the next quiet moment. If the app cannot replace itself here, it just shows the button.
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
  const startedAt = Date.now();
  let lastInput = startedAt, countdown = 0, timer = 0, cancelled = false, autoFailed = false;
  const autoOn = () => { try { return localStorage.getItem('radii_auto_update') !== '0'; } catch (e) { return true; } };
  ['keydown', 'pointerdown', 'wheel', 'touchstart'].forEach((n) => window.addEventListener(n, () => { lastInput = Date.now(); }, true));

  const style = () => {
    if (document.getElementById('radii-update-style')) return;
    const s = document.createElement('style');
    s.id = 'radii-update-style';
    // Poolside Dark, soft style: dark teal glass, a thin ring and a tint, never a solid fill
    s.textContent = `
      #radii-update { position: fixed; top: 12px; right: 12px; z-index: 2147483000; display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px 6px 9px; border-radius: 999px; cursor: pointer;
        font: 700 12px/1 ui-rounded, 'SF Pro Rounded', 'Segoe UI', system-ui, -apple-system, sans-serif; letter-spacing: .01em; color: #c9f7de;
        background: linear-gradient(180deg, rgba(52, 211, 153, .32), rgba(52, 211, 153, .18)), rgba(5, 48, 58, .94); border: 0; box-shadow: inset 0 0 0 1px rgba(52, 211, 153, .7), 0 6px 18px rgba(0, 10, 16, .5), 0 0 14px rgba(52, 211, 153, .2);
        backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px); animation: radii-up-in .45s cubic-bezier(.2, 1.4, .4, 1) both; transition: transform .18s cubic-bezier(.2, 1.4, .4, 1), background .18s ease; }
      #radii-update:hover { transform: translateY(1px); background: linear-gradient(180deg, rgba(52, 211, 153, .44), rgba(52, 211, 153, .26)), rgba(5, 48, 58, .96); }
      #radii-update:active { transform: scale(.96); }
      #radii-update svg { width: 14px; height: 14px; flex: none; }
      #radii-update[data-busy] { animation: none; opacity: .9; cursor: default; }
      @keyframes radii-up-in { from { opacity: 0; transform: translateY(-8px) scale(.92); } to { opacity: 1; transform: none; } }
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
      btn.title = 'A newer version of ' + (B.name || 'this app') + ' is ready. Click to update: the app restarts by itself.';
      btn.addEventListener('click', () => { if (countdown) { cancelCount(); cancelled = true; label('Update available'); } else start(false); });
      document.body.append(btn);
    }
    if (!busy && !countdown) label('Update available');
  };
  const hide = () => { if (btn) { btn.remove(); btn = null; } };
  // the old way: a download; the app saves it in the Downloads folder and opens the installer when it is done
  function downloadInstaller() {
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
  function cancelCount() { clearInterval(timer); timer = 0; countdown = 0; }
  // the automatic part: when it is a good moment, count down and then update
  function maybeAuto() {
    if (!url || busy || countdown || cancelled || autoFailed || !autoOn() || !btn) return;
    const now = Date.now(), fresh = now - startedAt < 90 * 1000 && lastInput === startedAt, idle = now - lastInput > 3 * 60 * 1000;
    if (!fresh && !idle) return;
    countdown = fresh ? 6 : 20;
    const begun = Date.now();
    label('Updating in ' + countdown + ' s (click to cancel)');
    timer = setInterval(() => {
      if (lastInput > begun) { cancelCount(); label('Update available'); return; }   // somebody started working: wait for the next quiet moment
      countdown -= 1;
      if (countdown > 0) { label('Updating in ' + countdown + ' s (click to cancel)'); return; }
      cancelCount();
      start(true);
    }, 1000);
  }
  async function start(auto) {
    if (busy || !url) return;
    if (auto) { try { window.dispatchEvent(new Event('radii-before-update')); if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); } catch (e) { /* fine */ } }
    busy = true;
    if (!btn) show();
    btn.setAttribute('data-busy', '1');
    label('Updating…');
    const TI = window.__TAURI_INTERNALS__;
    if (TI && TI.invoke) {
      try {
        // the app downloads the new version, quits, swaps itself and opens again
        await TI.invoke('radii_self_update', { url, file: B.file });
        label('Restarting…');
        return;
      } catch (e) {
        /* it could not update itself here: use the download below */
      }
    }
    if (auto) { autoFailed = true; busy = false; if (btn) { btn.removeAttribute('data-busy'); label('Update available'); } return; }   // never open an installer by surprise
    label('Downloading the update…');
    downloadInstaller();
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
        maybeAuto();
      } else hide();
    } catch (e) {
      /* offline or rate limited: no button, try again later */
    }
  }
  window.__radiiUpdateCheck = check;
  const go = () => { setTimeout(check, 3000); setInterval(check, 30 * 60 * 1000); setInterval(maybeAuto, 15 * 1000); };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
