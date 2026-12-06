/* Onehub sync: talks to the bridge page on radii-office.com (a hidden frame) to import every save of every Radii app, keep the copy up to date the moment an app saves,
   and write changes back (so renaming a document in Onehub changes it in the app too). It also makes backups and can bring saves back into a new browser. */
(function () {
  'use strict';
  const OH = window.OH, h = OH.h;
  const S = OH.sync = { status: 'connecting', error: '', frame: null, pending: {}, n: 0, missing: [], busy: false };
  const BRIDGE = OH.RADII + '/onehub-bridge.html', ORIGIN = new URL(BRIDGE).origin;
  const setStatus = (s, err) => { S.status = s; S.error = err || ''; OH.emit('sync-status', s); };
  function call(op, data) {
    return new Promise((ok, no) => {
      if (!S.frame || !S.frame.contentWindow) return no(new Error('The bridge is not ready'));
      const id = ++S.n, t = setTimeout(() => { delete S.pending[id]; no(new Error('The Radii bridge did not answer')); }, 9000);
      S.pending[id] = { ok: (d) => { clearTimeout(t); ok(d); }, no: (e) => { clearTimeout(t); no(e); } };
      S.frame.contentWindow.postMessage(Object.assign({ hub: 1, id, op }, data || {}), ORIGIN);
    });
  }
  S.call = call;
  window.addEventListener('message', (e) => {
    if (e.origin !== ORIGIN || !e.data || e.data.hub !== 1) return; const m = e.data;
    if (m.event === 'storage') { onStorage(m.key, m.newValue); return; }
    if (m.id && S.pending[m.id]) { const p = S.pending[m.id]; delete S.pending[m.id]; m.ok ? p.ok(m) : p.no(new Error(m.error || 'The bridge said no')); }
  });
  function onStorage(key, value) {
    if (key && String(key).indexOf('onehub_') === 0) return;
    if (key == null) { importAll(true); return; }     // storage was cleared: look again
    if (value == null) { /* a save was removed on the site: keep our copy (it is a backup), and remember it can be restored */ if (OH.mirror[key] != null && !S.missing.includes(key)) S.missing.push(key); }
    else { S.missing = S.missing.filter((k) => k !== key); if (OH.mirror[key] !== value) OH.mirrorSet(key, value); }
    OH.state.lastSync = Date.now(); OH.emit('saves', { key });
  }
  // import everything: the site's saves become (or update) the copy in Onehub
  async function importAll(quiet) {
    if (S.busy) return; S.busy = true;
    try {
      const r = await call('dump'), keys = r.keys || {}; let changed = 0, added = 0;
      for (const k in keys) { if (OH.mirror[k] !== keys[k]) { if (OH.mirror[k] == null) added++; OH.mirrorSet(k, keys[k]); changed++; } }
      S.missing = Object.keys(OH.mirror).filter((k) => !(k in keys));
      S.siteCount = Object.keys(keys).length; OH.state.lastSync = Date.now(); OH.save(); setStatus('ok');
      if (changed) { OH.emit('saves', { changed, added }); if (!quiet || !OH.state.firstRunDone) OH.notify({ app: 'sync', title: OH.state.firstRunDone ? 'Saves updated' : 'Your saves are in Onehub', body: (added || changed) + ' save' + ((added || changed) === 1 ? '' : 's') + ' imported from your Radii apps', key: 'import:' + Date.now() }); }
      OH.state.firstRunDone = true; OH.save();
    } catch (e) { setStatus('error', e.message); }
    S.busy = false;
  }
  S.importAll = () => importAll(false);
  S.push = async (k, v) => { await call('set', { key: k, value: v }); OH.mirrorSet(k, v); };
  S.drop = async (k) => { await call('remove', { key: k }); OH.mirrorDel(k); };
  // bring back saves that are in Onehub but not in the apps (a new browser, or storage that was cleared)
  S.restore = async (keys) => { let n = 0; for (const k of keys || S.missing.slice()) { if (OH.mirror[k] == null) continue; try { await call('set', { key: k, value: OH.mirror[k] }); n++; } catch (e) { setStatus('error', e.message); break; } } S.missing = []; OH.emit('saves', {}); return n; };
  S.backupData = () => ({ format: 'onehub-backup', version: 1, at: Date.now(), saves: OH.mirror, onehub: { notes: OH.state.notes, web: OH.state.web, installed: OH.state.installed, theme: OH.state.theme, alarms: OH.state.alarms } });
  S.importBackup = async (data, pushToApps) => {
    if (!data || data.format !== 'onehub-backup') throw new Error('That is not a Onehub backup file');
    let n = 0; for (const k in data.saves || {}) { if (typeof data.saves[k] !== 'string') continue; OH.mirrorSet(k, data.saves[k]); if (pushToApps) { try { await call('set', { key: k, value: data.saves[k] }); } catch (e) { /* keep going */ } } n++; }
    const o = data.onehub || {}; if (Array.isArray(o.notes)) OH.state.notes = o.notes; if (Array.isArray(o.web)) OH.state.web = o.web; if (Array.isArray(o.alarms)) OH.state.alarms = o.alarms; if (o.installed) OH.state.installed = o.installed; if (o.theme) Object.assign(OH.state.theme, o.theme); OH.saveNow(); OH.emit('saves', {}); OH.emit('state', {}); return n;
  };
  S.connect = () => {
    const f = h('iframe', { src: BRIDGE, title: 'Onehub bridge', 'aria-hidden': 'true', tabindex: '-1', style: { position: 'absolute', width: '1px', height: '1px', opacity: '0', pointerEvents: 'none', border: '0', left: '-9px', top: '-9px' } });
    S.frame = f; let tries = 0;
    const hello = () => call('hello').then(() => importAll(true)).catch((e) => { if (++tries < 4) setTimeout(hello, 1500); else setStatus('error', e.message); });
    f.addEventListener('load', () => setTimeout(hello, 100));
    document.body.appendChild(f);
    setInterval(() => { if (S.status === 'ok' && !document.hidden) importAll(true); }, 30000);
    document.addEventListener('visibilitychange', () => { if (!document.hidden && S.status !== 'connecting') importAll(true); });
  };
})();
