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
  // the open Hub video is remembered per tab (not for the whole browser), so a video opened in another tab cannot take over this one when it is refreshed; a brand new tab starts as a loose copy of the latest work
  try { H.id = window.parent !== window && /[?&]mango=(render|lite)(&|$)/.test(location.search) ? null : V.freshTab ? null : sessionStorage.getItem('vida-hub-id') || null; } catch (e) { /* private mode */ }
  const remember = () => { try { if (H.id) sessionStorage.setItem('vida-hub-id', H.id); else sessionStorage.removeItem('vida-hub-id'); } catch (e) { /* private mode */ } };
  // ---------- the library ----------
  H.list = async () => { const db = await DB(); return (await run(db, 'videos', 'readonly', (t) => req(t.objectStore('videos').getAll()))).sort((a, b) => b.saved - a.saved); };
  H.get = async (id) => { const db = await DB(); return run(db, 'videos', 'readonly', (t) => req(t.objectStore('videos').get(id))); };
  H.save = async (asNew) => {
    const id = asNew || !H.id ? uid() : H.id, assets = usedAssets(), db = await DB();
    const keys = await run(db, 'media', 'readonly', (t) => req(t.objectStore('media').index('vid').getAllKeys(IDBKeyRange.only(id)))), have = new Set(keys.map((k) => String(k).slice(id.length + 1)));
    const size = assets.reduce((n, a) => n + (a.blob ? a.blob.size : 0), 0), proj = JSON.parse(JSON.stringify(V.proj));
    const meta = { id, name: V.proj.name || 'Untitled video', saved: Date.now(), w: V.proj.w, h: V.proj.h, dur: V.endTime(), clips: V.proj.clips.length, thumb: thumb(), proj: JSON.stringify(proj), size };
    // "Failed to write blobs" (an IOError) is the browser's file store refusing one picture or clip (low disk space, a file that moved, a stale handle). So each file gets its own small write, a failed one is tried again from a fresh copy held in memory, and the video's own record is written last.
    const putMedia = (a, blob) => run(db, 'media', 'readwrite', (t) => { t.objectStore('media').put({ key: id + ':' + a.id, vid: id, asset: a.id, name: a.name, type: a.type, w: a.w, h: a.h, dur: a.dur, blob }); });
    for (const a of assets) {
      if (have.has(a.id)) continue;
      try { await putMedia(a, a.blob); }
      catch (e1) {
        try { await new Promise((r) => setTimeout(r, 250)); await putMedia(a, new Blob([await a.blob.arrayBuffer()], { type: a.blob.type })); }
        catch (e2) { const err = new Error('Could not save "' + (a.name || 'a file') + '" (' + ((e2 && e2.message) || 'the browser could not write it') + '). Free up some disk space, or remove that file from the video, and try again.'); err.userMessage = true; throw err; }
      }
    }
    await run(db, ['videos', 'media'], 'readwrite', (t) => {
      t.objectStore('videos').put(meta);
      for (const gone of [...have].filter((x) => !assets.some((a) => a.id === x))) t.objectStore('media').delete(id + ':' + gone);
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
    H.id = id; H.dirty = false; if (!H.quiet) remember(); return true;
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
  V.autosave = function () { baseAuto.apply(this, arguments); if (!H.id) return; H.dirty = true; clearTimeout(hubT); hubT = setTimeout(() => { if (H.id && V.proj.clips) H.save(false).then(() => { const b = $('hub'); if (b) { b.classList.add('hub-saved'); setTimeout(() => b.classList.remove('hub-saved'), 900); } }).catch((e) => { const now = Date.now(); if (now - (H.lastFail || 0) > 60000) { H.lastFail = now; A.toast('Could not save to your hub: ' + ((e && e.message) || 'the browser could not write the file')); } }); }, 4000); };

  // ---------- the window: a small storage manager (a fullness gauge on the left, your videos as a list on the right) ----------
  const PENCIL = '<svg viewBox="0 0 24 24"><path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/></svg>';
  async function show() {
    if ($('hubwin')) return;
    let q = '', sort = 'new', armed = null, armT = 0;
    const back = document.createElement('div'); back.id = 'hubwin'; back.className = 'hubw-back';
    back.innerHTML = '<section class="hubw" role="dialog" aria-label="Storage Hub">' +
      '<aside class="hubw-side"><div class="hubw-brand"><span class="hubw-logo">' + V.icon('hub') + '</span><div><h2>Storage Hub</h2><p>Your videos, kept safe in this browser</p></div></div>' +
      '<div class="hubw-gauge"><svg viewBox="0 0 120 120"><defs><linearGradient id="hubg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#67e8f9"/><stop offset="1" stop-color="#06b6d4"/></linearGradient></defs><circle class="g-track" cx="60" cy="60" r="50"/><circle class="g-fill" id="hubfill" cx="60" cy="60" r="50"/></svg><div class="g-mid"><b id="hubpct">0%</b><span>of your space</span></div></div>' +
      '<p class="hubw-count" id="hubcount">Looking...</p>' +
      '<div class="hubw-btns"><button class="btn pri" id="hsave"><span data-i="save"></span>Save this video</button><button class="btn" id="hnew"><span data-i="plus"></span>New video</button></div>' +
      '<p class="hubw-note">Saved videos stay on this computer, even after you close Vida. Use Save in the top bar for a backup file.</p></aside>' +
      '<main class="hubw-main"><header class="hubw-top"><input id="hubq" class="hubq" type="text" placeholder="Search your videos" spellcheck="false" aria-label="Search your videos"><div class="hubw-sort" id="hubsort"><button data-s="new" class="on">Newest</button><button data-s="old">Oldest</button><button data-s="az">A to Z</button></div><button class="ib" id="hclose" title="Close">' + V.icon('x') + '</button></header>' +
      '<div class="hubw-head"><span></span><span>Name</span><span>Length</span><span>Saved</span><span></span></div><div class="hubw-list" id="hublist"></div></main></section>';
    document.body.appendChild(back);
    back.querySelectorAll('[data-i]').forEach((e) => { e.innerHTML = V.icon(e.dataset.i); });
    const list = back.querySelector('#hublist'), toastMsg = (t) => A.toast(t);
    const close = () => { document.removeEventListener('keydown', onKey, true); back.classList.add('closing'); setTimeout(() => back.remove(), 160); };
    const onKey = (e) => { if (e.key === 'Escape') { e.stopImmediatePropagation(); close(); return; } if (!/^(INPUT|TEXTAREA)$/.test(e.target.tagName)) e.stopImmediatePropagation(); };
    document.addEventListener('keydown', onKey, true);
    back.addEventListener('pointerdown', (e) => { if (e.target === back) close(); });
    const usage = async () => {
      let pct = 0; try { const e = await navigator.storage.estimate(); pct = e.quota ? (e.usage / e.quota) * 100 : 0; } catch (x) { /* no estimate here */ }
      const f = back.querySelector('#hubfill'), t = back.querySelector('#hubpct'); if (!f) return;
      f.style.strokeDashoffset = String(314.16 * (1 - Math.max(pct > 0 ? 0.03 : 0, Math.min(1, pct / 100)))); t.textContent = pct < 1 ? (pct > 0 ? '<1%' : '0%') : Math.round(pct) + '%';
    };
    const draw = async () => {
      const all = await H.list(); back.querySelector('#hubcount').textContent = all.length ? all.length + (all.length === 1 ? ' saved video' : ' saved videos') : 'Nothing saved yet';
      const vids = all.filter((m) => !q || (m.name || '').toLowerCase().includes(q)).sort((a, b) => sort === 'old' ? a.saved - b.saved : sort === 'az' ? String(a.name).localeCompare(String(b.name)) : b.saved - a.saved);
      if (!vids.length) { list.innerHTML = '<div class="hubw-empty"><span>' + V.icon('hub') + '</span><b>' + (all.length ? 'Nothing matches that' : 'No saved videos yet') + '</b><p>' + (all.length ? 'Try a different word.' : 'Press "Save this video" to keep the one you are working on, then come back to it any time.') + '</p></div>'; return; }
      list.innerHTML = vids.map((m) => '<div class="hubw-row' + (m.id === H.id ? ' now' : '') + '" data-id="' + m.id + '"><button class="hubw-th" data-a="open" title="Open this video">' + (m.thumb ? '<img alt="" src="' + m.thumb + '">' : '<span>' + esc((m.name || 'V').slice(0, 1).toUpperCase()) + '</span>') + '</button><div class="hubw-name"><b data-name>' + esc(m.name) + '</b><span>' + m.w + ' × ' + m.h + (m.id === H.id ? '<i class="hubw-badge">Open now</i>' : '') + '</span></div><span class="hubw-len">' + fmtDur(m.dur) + '</span><span class="hubw-ago">' + ago(m.saved) + '</span><div class="hubw-act">' + (m.id === H.id && !H.dirty ? '' : '<button class="btn sm" data-a="open">Open</button>') + '<button class="ib" data-a="rename" title="Rename">' + PENCIL + '</button><button class="ib" data-a="copy" title="Make a copy">' + V.icon('copy') + '</button><button class="ib dng' + (armed === m.id ? ' armed' : '') + '" data-a="del" title="Delete">' + (armed === m.id ? '<em>Delete?</em>' : V.icon('trash')) + '</button></div></div>').join('');
    };
    const rename = (row, id) => {
      const nameEl = row.querySelector('[data-name]'), cur = nameEl.textContent, inp = document.createElement('input'); inp.className = 'hubw-rn'; inp.value = cur; inp.maxLength = 60; nameEl.replaceWith(inp); inp.focus(); inp.select();
      let done = false; const fin = async (ok) => { if (done) return; done = true; const v = inp.value.trim(); if (ok && v && v !== cur) await H.rename(id, v.slice(0, 60)); draw(); };
      inp.addEventListener('keydown', (e) => { if (e.key === 'Enter') fin(true); else if (e.key === 'Escape') { e.stopPropagation(); fin(false); } }); inp.addEventListener('blur', () => fin(true));
    };
    back.addEventListener('click', async (e) => {
      const b = e.target.closest('button'); if (!b) return; const row = b.closest('.hubw-row'), id = row && row.dataset.id, a = b.dataset.a || b.id;
      try {
        if (b.id === 'hclose') close();
        else if (b.parentElement && b.parentElement.id === 'hubsort') { sort = b.dataset.s; back.querySelectorAll('#hubsort button').forEach((x) => x.classList.toggle('on', x === b)); draw(); }
        else if (b.id === 'hsave') { b.disabled = true; try { const m = await H.save(false); toastMsg('Saved "' + m.name + '"'); await draw(); usage(); } catch (err) { toastMsg((err && err.userMessage ? err.message : 'Saving failed: ' + ((err && err.message) || 'the browser could not write the file') + '. Free up some disk space and try again.')); } b.disabled = false; }
        else if (b.id === 'hnew') { await H.keepCurrent(); H.id = null; remember(); A.newVideo(); close(); }
        else if (a === 'open' && id) { if (id === H.id && !H.dirty) { close(); return; } if (await H.open(id)) close(); }
        else if (a === 'copy' && id) { await H.copy(id); toastMsg('Made a copy'); await draw(); usage(); }
        else if (a === 'rename' && id) rename(row, id);
        else if (a === 'del' && id) { if (armed === id) { clearTimeout(armT); armed = null; await H.remove(id); await draw(); usage(); } else { armed = id; clearTimeout(armT); armT = setTimeout(() => { armed = null; draw(); }, 3000); draw(); } }
      } catch (x) { toastMsg('That did not work: ' + (x && x.message || x)); }
    });
    back.querySelector('#hubq').addEventListener('input', (e) => { q = e.target.value.trim().toLowerCase(); draw(); });
    await draw(); usage();
  }
  H.show = show;
  window.VidaHub = H;
  const btn = $('hub'); if (btn) btn.onclick = () => { A.pause(); show(); };
})();
