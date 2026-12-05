/* Vida Storage Hub (Unlicense): a library of your videos, kept in this browser. Save the video you are working on, come back to it any time, rename it, copy it or delete it.
   Two stores in one database ('vida-hub'): `videos` holds the small things (name, thumbnail, the project as JSON), `media` holds the pictures, sounds and clips of every video, so the list opens fast. */
(function () {
  'use strict';
  const V = window.Vida, A = window.VidaApp, $ = (id) => document.getElementById(id);
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const DB = () => new Promise((ok, no) => { const r = indexedDB.open('vida-hub', 1); r.onupgradeneeded = () => { r.result.createObjectStore('videos', { keyPath: 'id' }); const m = r.result.createObjectStore('media', { keyPath: 'key' }); m.createIndex('vid', 'vid'); }; r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const run = (db, stores, mode, f) => new Promise((ok, no) => { const t = db.transaction(stores, mode); let out; Promise.resolve(f(t)).then((v) => { out = v; }).catch(no); t.oncomplete = () => ok(out); t.onerror = () => no(t.error); t.onabort = () => no(t.error); });
  const req = (r) => new Promise((ok, no) => { r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const H = { id: null, dirty: false };
  try { H.id = localStorage.getItem('vida-hub-id') || null; } catch (e) { /* private mode */ }
  const remember = () => { try { if (H.id) localStorage.setItem('vida-hub-id', H.id); else localStorage.removeItem('vida-hub-id'); } catch (e) { /* private mode */ } };
  const uid = () => 'v' + Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
  const fmtSize = (b) => b < 1024 * 1024 ? Math.max(1, Math.round(b / 1024)) + ' KB' : b < 1024 * 1024 * 1024 ? (b / 1048576).toFixed(b < 1e7 ? 1 : 0) + ' MB' : (b / 1073741824).toFixed(1) + ' GB';
  const fmtDur = (s) => { s = Math.round(s || 0); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };
  const ago = (t) => { const s = Math.max(1, (Date.now() - t) / 1000); return s < 60 ? 'just now' : s < 3600 ? Math.round(s / 60) + ' min ago' : s < 86400 ? Math.round(s / 3600) + ' h ago' : Math.round(s / 86400) + ' d ago'; };

  function thumb() {
    try {
      const cv = $('cv'); if (!cv || !cv.width) return '';
      const k = 320 / cv.width, c = document.createElement('canvas'); c.width = 320; c.height = Math.max(1, Math.round(cv.height * k));
      const g = c.getContext('2d'); g.fillStyle = V.proj.bg || '#05080d'; g.fillRect(0, 0, c.width, c.height); g.drawImage(cv, 0, 0, c.width, c.height);
      return c.toDataURL('image/jpeg', 0.72);
    } catch (e) { return ''; }
  }
  const usedAssets = () => { const used = new Set(V.proj.clips.map((c) => c.asset).filter(Boolean)); return [...used].map((id) => V.assets[id]).filter(Boolean); };

  // ---------- the library ----------
  H.list = async () => { const db = await DB(); return (await run(db, 'videos', 'readonly', (t) => req(t.objectStore('videos').getAll()))).sort((a, b) => b.saved - a.saved); };
  H.get = async (id) => { const db = await DB(); return run(db, 'videos', 'readonly', (t) => req(t.objectStore('videos').get(id))); };
  H.save = async (asNew) => {
    const id = asNew || !H.id ? uid() : H.id, assets = usedAssets(), db = await DB();
    const keys = await run(db, 'media', 'readonly', (t) => req(t.objectStore('media').index('vid').getAllKeys(IDBKeyRange.only(id)))), have = new Set(keys.map((k) => String(k).slice(id.length + 1)));
    const size = assets.reduce((n, a) => n + (a.blob ? a.blob.size : 0), 0), proj = JSON.parse(JSON.stringify(V.proj));
    const meta = { id, name: V.proj.name || 'Untitled video', saved: Date.now(), w: V.proj.w, h: V.proj.h, dur: V.endTime(), clips: V.proj.clips.length, thumb: thumb(), proj: JSON.stringify(proj), size };
    await run(db, ['videos', 'media'], 'readwrite', async (t) => {
      const vs = t.objectStore('videos'), ms = t.objectStore('media');
      vs.put(meta);
      for (const a of assets) if (!have.has(a.id)) ms.put({ key: id + ':' + a.id, vid: id, asset: a.id, name: a.name, type: a.type, w: a.w, h: a.h, dur: a.dur, blob: a.blob });
      for (const gone of [...have].filter((x) => !assets.some((a) => a.id === x))) ms.delete(id + ':' + gone);
    });
    H.id = id; H.dirty = false; remember();
    try { if (navigator.storage && navigator.storage.persist) navigator.storage.persist(); } catch (e) { /* not available */ }
    return meta;
  };
  H.open = async (id) => {
    const db = await DB(), meta = await H.get(id); if (!meta) { A.toast('That video was not found.'); return false; }
    const rows = await run(db, 'media', 'readonly', (t) => req(t.objectStore('media').index('vid').getAll(IDBKeyRange.only(id))));
    await H.keepCurrent();
    A.loadProject(JSON.parse(meta.proj), rows.map((r) => ({ id: r.asset, name: r.name, type: r.type, w: r.w, h: r.h, dur: r.dur, blob: r.blob })));
    H.id = id; H.dirty = false; remember(); return true;
  };
  // before another video replaces this one, the one on screen is saved: nothing gets lost by opening something else
  H.keepCurrent = async () => { if (V.proj.clips.length && (!H.id || H.dirty)) { const m = await H.save(false); A.toast('Saved "' + m.name + '" to your hub first'); } };
  H.remove = async (id) => { const db = await DB(); const rows = await run(db, 'media', 'readonly', (t) => req(t.objectStore('media').index('vid').getAllKeys(IDBKeyRange.only(id)))); await run(db, ['videos', 'media'], 'readwrite', (t) => { t.objectStore('videos').delete(id); rows.forEach((k) => t.objectStore('media').delete(k)); }); if (H.id === id) { H.id = null; remember(); } };
  H.rename = async (id, name) => { const m = await H.get(id); if (!m) return; const p = JSON.parse(m.proj); p.name = name; m.name = name; m.proj = JSON.stringify(p); const db = await DB(); await run(db, 'videos', 'readwrite', (t) => t.objectStore('videos').put(m)); if (H.id === id) { V.proj.name = name; $('title').value = name; } };
  H.copy = async (id) => {
    const db = await DB(), m = await H.get(id), rows = await run(db, 'media', 'readonly', (t) => req(t.objectStore('media').index('vid').getAll(IDBKeyRange.only(id)))), nid = uid();
    const p = JSON.parse(m.proj); p.name = (m.name || 'Untitled video') + ' copy';
    await run(db, ['videos', 'media'], 'readwrite', (t) => { t.objectStore('videos').put({ ...m, id: nid, name: p.name, proj: JSON.stringify(p), saved: Date.now() }); rows.forEach((r) => t.objectStore('media').put({ ...r, key: nid + ':' + r.asset, vid: nid })); });
  };
  // keep the saved copy fresh while you work on a video that lives in the hub
  const baseAuto = V.autosave; let hubT = 0;
  V.autosave = function () { baseAuto.apply(this, arguments); if (!H.id) return; H.dirty = true; clearTimeout(hubT); hubT = setTimeout(() => { if (H.id && V.proj.clips) H.save(false).then(() => { const b = $('hub'); if (b) { b.classList.add('hub-saved'); setTimeout(() => b.classList.remove('hub-saved'), 900); } }).catch(() => { }); }, 4000); };

  // ---------- the window ----------
  async function show() {
    let q = '';
    const card = A.modal('<div class="hub"><div class="hubh"><div><h2>Storage Hub</h2><p class="hubsub">Your videos, kept in this browser. Save one, close Vida, come back to it any time.</p></div><div class="hubact"><button class="btn pri" id="hsave"><span data-i="save"></span>Save this video</button><button class="btn" id="hnew"><span data-i="plus"></span>New video</button></div></div><div class="hubu"><div class="hubbar"><i id="hubfill"></i></div><span id="hubuse" class="hubchip">Checking space...</span></div><input id="hubq" class="hubq" type="text" placeholder="Search your videos" spellcheck="false" aria-label="Search your videos"><div id="hubgrid" class="hubgrid"></div><p class="hubnote">Everything stays on this computer. Use <b>Save</b> in the top bar to download a .vida file as a backup or to move a video to another computer.</p><div class="row"><button class="btn" id="hclose">Close</button></div></div>');
    card.classList.add('hubcard'); card.querySelectorAll('[data-i]').forEach((e) => { e.innerHTML = V.icon(e.dataset.i); });
    const grid = card.querySelector('#hubgrid');
    const usage = async () => { try { const e = await navigator.storage.estimate(); const f = card.querySelector('#hubfill'), u = card.querySelector('#hubuse'); if (!f) return; f.style.width = Math.max(2, Math.min(100, (e.usage / e.quota) * 100)) + '%'; u.textContent = fmtSize(e.usage) + ' of ' + fmtSize(e.quota) + ' used'; } catch (e) { const u = card.querySelector('#hubuse'); if (u) u.textContent = 'Space info is not available here'; } };
    const draw = async () => {
      const all = await H.list(), vids = all.filter((m) => !q || (m.name || '').toLowerCase().includes(q));
      if (!vids.length) { grid.innerHTML = '<div class="hubempty"><b>' + (all.length ? 'Nothing matches that' : 'No saved videos yet') + '</b><span>' + (all.length ? 'Try another word.' : 'Press "Save this video" to keep the one you are working on.') + '</span></div>'; return; }
      grid.innerHTML = vids.map((m) => '<div class="hubc' + (m.id === H.id ? ' now' : '') + '" data-id="' + m.id + '"><button class="hubt" data-a="open" title="Open this video">' + (m.thumb ? '<img alt="" src="' + m.thumb + '">' : '<span class="hubno">' + esc((m.name || 'V').slice(0, 1).toUpperCase()) + '</span>') + (m.id === H.id ? '<em class="hubnow">Open now</em>' : '') + '</button><b class="hubname">' + esc(m.name) + '</b><div class="hubm"><span class="hubchip">' + m.w + '×' + m.h + '</span><span class="hubchip">' + fmtDur(m.dur) + '</span><span class="hubchip">' + fmtSize(m.size || 0) + '</span></div><small>Saved ' + ago(m.saved) + '</small><div class="huba"><button class="btn sm" data-a="open">Open</button><button class="ib" data-a="rename" title="Rename">' + V.icon('tune') + '</button><button class="ib" data-a="copy" title="Make a copy">' + V.icon('copy') + '</button><button class="ib" data-a="del" title="Delete">' + V.icon('trash') + '</button></div></div>').join('');
    };
    card.addEventListener('click', async (e) => {
      const b = e.target.closest('button'); if (!b) return; const id = b.closest('.hubc') && b.closest('.hubc').dataset.id, a = b.dataset.a || b.id;
      try {
        if (b.id === 'hclose') A.closeModal();
        else if (b.id === 'hsave') { b.disabled = true; const m = await H.save(false); A.toast('Saved "' + m.name + '"'); b.disabled = false; await draw(); usage(); }
        else if (b.id === 'hnew') { await H.keepCurrent(); H.id = null; remember(); A.newVideo(); A.closeModal(); }
        else if (a === 'open' && id) { if (id === H.id && !H.dirty) { A.closeModal(); return; } if (await H.open(id)) A.closeModal(); }
        else if (a === 'copy' && id) { await H.copy(id); A.toast('Made a copy'); await draw(); usage(); }
        else if (a === 'del' && id) { if (confirm('Delete this saved video and its media?')) { await H.remove(id); await draw(); usage(); } }
        else if (a === 'rename' && id) { const m = await H.get(id), n = prompt('Name for this video', m.name); if (n && n.trim()) { await H.rename(id, n.trim().slice(0, 60)); await draw(); } }
      } catch (x) { A.toast('That did not work: ' + (x && x.message || x)); }
    });
    card.querySelector('#hubq').addEventListener('input', (e) => { q = e.target.value.trim().toLowerCase(); draw(); });
    await draw(); usage();
  }
  H.show = show;
  window.VidaHub = H;
  const btn = $('hub'); if (btn) btn.onclick = () => { A.pause(); show(); };
})();
