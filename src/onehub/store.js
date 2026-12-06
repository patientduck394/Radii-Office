/* Onehub core: settings, the saves mirror (kept in IndexedDB), a tiny event bus and small helpers. Everything else builds on window.OH. */
(function () {
  'use strict';
  const host = location.hostname, isHub = /^onehub\./.test(host);
  const OH = window.OH = {
    isHub, RADII: isHub ? 'https://radii-office.com' : location.origin, PHOSPHOR: 'https://phosphor.radii-office.com',
    mirror: {}, mirrorAt: {}, listeners: {}
  };
  OH.on = (t, f) => { (OH.listeners[t] = OH.listeners[t] || []).push(f); return () => { OH.listeners[t] = (OH.listeners[t] || []).filter((x) => x !== f); }; };
  OH.emit = (t, d) => { (OH.listeners[t] || []).slice().forEach((f) => { try { f(d); } catch (e) { console.error(e); } }); };
  OH.h = (tag, attrs, ...kids) => {
    const e = document.createElement(tag);
    for (const k in attrs || {}) { const v = attrs[k]; if (v == null || v === false) continue; if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else if (k === 'html') e.innerHTML = v; else if (k.slice(0, 2) === 'on') e.addEventListener(k.slice(2), v); else if (k === 'style' && typeof v === 'object') Object.assign(e.style, v); else e.setAttribute(k, v === true ? '' : v); }
    for (const c of kids.flat()) if (c != null && c !== false) e.append(c.nodeType ? c : document.createTextNode(String(c)));
    return e;
  };
  OH.esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  OH.uid = () => Math.random().toString(36).slice(2, 10);
  OH.ago = (t) => { const s = Math.max(1, (Date.now() - t) / 1000); if (s < 60) return 'just now'; if (s < 3600) return Math.round(s / 60) + ' min ago'; if (s < 86400) return Math.round(s / 3600) + ' h ago'; return Math.round(s / 86400) + ' d ago'; };
  OH.kb = (n) => (n < 1024 ? n + ' B' : n < 1048576 ? Math.round(n / 102.4) / 10 + ' KB' : Math.round(n / 104857.6) / 10 + ' MB');

  // ---------- settings (kept in this site's localStorage) ----------
  const KEY = 'onehub_state_v1';
  const defaults = () => ({ installed: null, web: [], notifs: [], notes: [], alarms: [], theme: { wall: 'pool', accent: '#06b6d4', labels: true, dark: false }, dnd: false, lastSync: 0, firstRunDone: false, notify: { phosphor: true, calendar: true, tasks: true, clock: true, sync: true, system: true }, phos: { themeOn: false } });
  let st; try { st = Object.assign(defaults(), JSON.parse(localStorage.getItem(KEY) || '{}')); st.theme = Object.assign(defaults().theme, st.theme); st.notify = Object.assign(defaults().notify, st.notify); } catch (e) { st = defaults(); }
  OH.state = st;
  let saveT = 0;
  OH.save = () => { clearTimeout(saveT); saveT = setTimeout(() => { try { localStorage.setItem(KEY, JSON.stringify(st)); } catch (e) { /* storage full */ } }, 120); };
  OH.saveNow = () => { clearTimeout(saveT); try { localStorage.setItem(KEY, JSON.stringify(st)); } catch (e) { /* storage full */ } };

  // ---------- the saves mirror (IndexedDB): a copy of every save of every Radii app, so Onehub shows them all in one place and can bring them back ----------
  const dbp = () => new Promise((ok, no) => { const r = indexedDB.open('onehub', 1); r.onupgradeneeded = () => { r.result.createObjectStore('mirror'); r.result.createObjectStore('meta'); }; r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const tx = (store, mode, fn) => dbp().then((db) => new Promise((ok, no) => { const t = db.transaction(store, mode), s = t.objectStore(store), q = fn(s); t.oncomplete = () => ok(q && q.result); t.onerror = () => no(t.error); }));
  OH.idb = {
    all: (store) => dbp().then((db) => new Promise((ok, no) => { const out = {}, q = db.transaction(store, 'readonly').objectStore(store).openCursor(); q.onsuccess = () => { const c = q.result; if (c) { out[c.key] = c.value; c.continue(); } else ok(out); }; q.onerror = () => no(q.error); })),
    put: (store, k, v) => tx(store, 'readwrite', (s) => s.put(v, k)),
    del: (store, k) => tx(store, 'readwrite', (s) => s.delete(k)),
    clear: (store) => tx(store, 'readwrite', (s) => s.clear())
  };
  OH.loadMirror = async () => { try { const all = await OH.idb.all('mirror'); for (const k in all) { OH.mirror[k] = all[k].v; OH.mirrorAt[k] = all[k].t; } } catch (e) { /* no IndexedDB: the mirror lives in memory only */ } };
  OH.mirrorSet = (k, v) => { OH.mirror[k] = v; OH.mirrorAt[k] = Date.now(); OH.idb.put('mirror', k, { v, t: OH.mirrorAt[k] }).catch(() => { }); };
  OH.mirrorDel = (k) => { delete OH.mirror[k]; delete OH.mirrorAt[k]; OH.idb.del('mirror', k).catch(() => { }); };

  // ---------- documents across the apps (read from each app's document library in the mirror) ----------
  OH.docs = () => {
    const out = [];
    for (const k in OH.mirror) {
      const m = /^radii_docs_(.+)$/.exec(k); if (!m) continue;
      let reg; try { reg = JSON.parse(OH.mirror[k]); } catch (e) { continue; }
      const docs = (reg && reg.docs) || {};
      for (const id in docs) {
        const d = docs[id] || {}; let size = 0; if (id) { const suf = '@' + id; for (const kk in OH.mirror) if (kk.endsWith(suf)) size += (OH.mirror[kk] || '').length; }
        out.push({ app: m[1], id, name: d.name || (id ? 'Document ' + id.slice(0, 4) : 'Main document'), modified: d.modified || d.created || 0, created: d.created || 0, size, regKey: k });
      }
    }
    return out.sort((a, b) => b.modified - a.modified);
  };
  OH.findApp = (id) => (window.OH_CATALOG || []).find((a) => a.id === id) || (window.OH_NATIVE || []).find((a) => a.id === id) || (OH.state.web || []).find((a) => a.id === id) || null;
  OH.appUrl = (a, file) => { let u = /^https?:/.test(a.url) ? a.url : OH.RADII + a.url; if (file != null && file !== '' && a.docs) u += (u.includes('?') ? '&' : '?') + 'file=' + encodeURIComponent(file); return u; };
})();
