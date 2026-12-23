// Humidnotes Cloud (Unlicense / CC0): the account, notes kept in step on every device (phone too), and the version history of each note.
// Signed out, everything still works on this device; versions are kept here (IndexedDB) either way. Signed in, changes are sent a few seconds after
// you stop typing and other devices' changes arrive on their own. The newest change to a note wins; an older copy it replaces goes into History.
(function () {
  'use strict';
  var H = null;                         // the app's helpers (window.Humidnotes)
  var API = /(^|\.)humidnotes\.radii-office\.com$|^localhost$|^127\.0\.0\.1$/.test(location.hostname) ? '' : 'https://humidnotes.radii-office.com';
  var KEY = 'hn-acct', SYNC = 'hn-sync';
  var acct = null, st = { since: 0, known: {}, bupd: {}, bsig: {} }, status = 'off', lastOk = 0, busy = false, again = false, timer = 0, pullT = 0, msg = '';
  try { acct = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) { acct = null; }
  try { var s0 = JSON.parse(localStorage.getItem(SYNC) || 'null'); if (s0 && acct && s0.user === acct.user) st = s0; } catch (e) { /* new */ }
  var saveSt = function () { try { st.user = acct && acct.user; localStorage.setItem(SYNC, JSON.stringify(st)); } catch (e) { /* full */ } };
  var hash = function (s) { var h = 5381; for (var i = 0; i < s.length; i++) h = ((h << 5) + h + s.charCodeAt(i)) | 0; return (h >>> 0).toString(36); };

  // ---------- older versions, kept in this browser ----------
  var dbp = null;
  function db() {
    if (dbp) return dbp;
    dbp = new Promise(function (ok, no) {
      var r = indexedDB.open('hn-history', 1);
      r.onupgradeneeded = function () { var s = r.result.createObjectStore('v', { keyPath: ['nid', 'h'] }); s.createIndex('nid', 'nid'); };
      r.onsuccess = function () { ok(r.result); }; r.onerror = function () { no(r.error); };
    }).catch(function () { return null; });
    return dbp;
  }
  function tx(mode, fn) { return db().then(function (d) { if (!d) return null; return new Promise(function (ok) { var t = d.transaction('v', mode), s = t.objectStore('v'), out = fn(s); t.oncomplete = function () { ok(out && out.result !== undefined ? out.result : out); }; t.onerror = t.onabort = function () { ok(null); }; }); }); }
  function versions(nid) { return tx('readonly', function (s) { return s.index('nid').getAll(nid); }).then(function (r) { return (r || []).sort(function (a, b) { return b.t - a.t; }); }); }
  function putVersion(v) { return tx('readwrite', function (s) { var r = s.add(v); r.onerror = function (e) { e.preventDefault(); }; return r; }); }   // a version already saved is left as it is
  function markSent(v) { v.sent = 1; return tx('readwrite', function (s) { return s.put(v); }); }
  function dropVersions(nid) { return versions(nid).then(function (list) { return tx('readwrite', function (s) { list.forEach(function (v) { s.delete([v.nid, v.h]); }); }); }); }
  function unsent() { return tx('readonly', function (s) { return s.getAll(); }).then(function (r) { return (r || []).filter(function (v) { return !v.sent; }).slice(0, 80); }); }
  var lastSnap = {};                    // note id -> { h, t }
  function snap(n, force) {
    var h = hash(n.title + '\n' + n.body), l = lastSnap[n.id];
    if (l && l.h === h) return Promise.resolve();
    lastSnap[n.id] = { h: h, t: Date.now() };
    return putVersion({ nid: n.id, h: h, t: Date.now(), title: n.title || '', body: n.body, sent: 0 }).then(function () {
      return versions(n.id).then(function (list) { if (list.length > 60) return tx('readwrite', function (s) { list.slice(60).forEach(function (v) { s.delete([v.nid, v.h]); }); }); });
    });
  }
  // a version is saved when a note has been left alone for a moment (not on every key)
  var quiet = {};
  function snapTick() {
    var S = H.state(), now = Date.now();
    S.notes.forEach(function (n) {
      var q = quiet[n.id];
      if (!q) { quiet[n.id] = { u: n.updated, seen: now, done: true }; snap(n); return; }   // the first time a note is seen, its text is the first version
      if (q.u !== n.updated) { quiet[n.id] = { u: n.updated, seen: now, done: false }; return; }
      if (!q.done && now - q.seen > 20000) { q.done = true; snap(n); }
    });
  }

  // ---------- talking to the server ----------
  function post(path, body) {
    return fetch(API + '/api/' + path, { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'humidnotes' }, body: JSON.stringify(body) })
      .then(function (r) { return r.json().catch(function () { return { error: 'Something went wrong.' }; }).then(function (d) { return { ok: r.ok, status: r.status, data: d }; }); })
      .catch(function () { return { ok: false, status: 0, data: { error: 'No connection. Your notes are safe here and will sync when you are back online!' } }; });
  }
  var device = function () { var u = navigator.userAgent; return /iPhone|iPad/.test(u) ? 'iPhone or iPad' : /Android/.test(u) ? 'Android' : /Mac/.test(u) ? 'Mac' : /Windows/.test(u) ? 'Windows' : /Linux/.test(u) ? 'Linux' : 'Browser'; };

  // ---------- keeping notes in step ----------
  function bookSig(b) { return hash(JSON.stringify([b.name, b.color])); }
  function localItems() {
    var S = H.state(), items = [], gone = [], now = Date.now(), seen = {};
    S.notes.forEach(function (n) {
      seen['n:' + n.id] = 1; var k = st.known['n:' + n.id];
      if (!k || n.updated > k) items.push({ k: 'n', id: n.id, upd: n.updated, json: JSON.stringify(n) });
    });
    S.notebooks.forEach(function (b) {
      seen['b:' + b.id] = 1; var sg = bookSig(b);
      if (st.bsig[b.id] !== sg) { st.bsig[b.id] = sg; st.bupd[b.id] = now; }
      var k = st.known['b:' + b.id];
      if (!k || st.bupd[b.id] > k) items.push({ k: 'b', id: b.id, upd: st.bupd[b.id] || now, json: JSON.stringify(b) });
    });
    Object.keys(st.known).forEach(function (key) { if (!seen[key]) gone.push({ k: key[0], id: key.slice(2), upd: now }); });
    return { items: items, gone: gone };
  }
  function setStatus(s, m) { status = s; msg = m || ''; paintBtn(); }
  function applyRemote(res) {
    var S = H.state(), changed = false, open = S.ui.sel, openKind = '';
    var fresh = !st.pulled && S.notes.length === 1 && S.notes[0].created === S.notes[0].updated && /^# Welcome to Humidnotes/.test(S.notes[0].body) && (res.items || []).some(function (i) { return i.k === 'n'; });
    if (fresh) { S.notes.length = 0; changed = true; }
    (res.items || []).forEach(function (it) {
      var o; try { o = JSON.parse(it.json); } catch (e) { return; }
      if (!o || typeof o.id !== 'string') return;
      if (it.k === 'n') {
        if (typeof o.body !== 'string' || typeof o.title !== 'string') return;
        var cur = S.notes.find(function (n) { return n.id === o.id; });
        if (cur) {
          if (cur.updated >= it.upd) { st.known['n:' + o.id] = Math.max(st.known['n:' + o.id] || 0, it.upd); return; }   // ours is newer: it gets sent next
          snap(cur);                                                                                                   // the older copy we replace stays in History
          Object.keys(cur).forEach(function (k) { delete cur[k]; }); Object.assign(cur, o);
          if (cur.id === open) openKind = 'redraw';
        } else { o.tags = Array.isArray(o.tags) ? o.tags : []; S.notes.unshift(o); }
        st.known['n:' + o.id] = it.upd; changed = true;
      } else {
        var b = S.notebooks.find(function (x) { return x.id === o.id; });
        if (b) Object.assign(b, o); else S.notebooks.push(o);
        st.bsig[o.id] = bookSig(o); st.bupd[o.id] = it.upd; st.known['b:' + o.id] = it.upd; changed = true;
      }
    });
    (res.gone || []).forEach(function (g) {
      var list = g.k === 'n' ? S.notes : S.notebooks, i = list.findIndex(function (x) { return x.id === g.id; });
      if (i >= 0 && (g.k !== 'n' || list[i].updated <= g.upd)) { list.splice(i, 1); changed = true; if (S.ui.sel === g.id) S.ui.sel = ''; }
      delete st.known[g.k + ':' + g.id];
    });
    S.notes.forEach(function (n) { if (!S.notebooks.some(function (b) { return b.id === n.nb; }) && S.notebooks[0]) n.nb = S.notebooks[0].id; });
    if (changed) {
      if (!S.ui.sel || !S.notes.some(function (n) { return n.id === S.ui.sel; })) { var r = S.notes.filter(function (n) { return !n.trashed; })[0]; S.ui.sel = r ? r.id : ''; }
      H.flush(); H.drawAll(); if (window.HNLive) window.HNLive.refresh();
    }
    return changed;
  }
  function sync() {
    if (!acct) return Promise.resolve();
    if (busy) { again = true; return Promise.resolve(); }
    busy = true; setStatus('busy');
    var pullOnly = !st.pulled, li = pullOnly ? { items: [], gone: [] } : localItems();   // the very first time only listen, so a new device does not push its own Welcome note
    return unsent().then(function (snaps) {
      return post('sync', { token: acct.token, since: st.since, items: li.items, gone: li.gone, snaps: snaps.map(function (v) { return { nid: v.nid, h: v.h, t: v.t, title: v.title, body: v.body }; }) }).then(function (r) {
        busy = false;
        if (r.status === 401 && r.data.error && /sign in/i.test(r.data.error)) { acct = null; try { localStorage.removeItem(KEY); } catch (e) { /* ok */ } setStatus('off'); H.toast('Please sign in again!'); return; }
        if (!r.ok) { setStatus('err', r.data.error); return; }
        li.items.forEach(function (i) { st.known[i.k + ':' + i.id] = i.upd; });
        li.gone.forEach(function (g) { delete st.known[g.k + ':' + g.id]; });
        snaps.forEach(markSent);
        applyRemote(r.data); st.since = r.data.rev; st.pulled = true; saveSt(); lastOk = Date.now(); if (pullOnly) again = true;
        setStatus(r.data.refused ? 'err' : 'ok', r.data.refused ? 'Some notes are too big for your account to hold.' : '');
        if (again) { again = false; schedule(500); }
      });
    }).catch(function () { busy = false; setStatus('err', 'Could not sync.'); });
  }
  function schedule(ms) { clearTimeout(timer); timer = setTimeout(sync, ms == null ? 2500 : ms); }
  function dirty() {
    var S = H.state(); if (!acct) return false;
    if (S.notes.some(function (n) { return !st.known['n:' + n.id] || n.updated > st.known['n:' + n.id]; })) return true;
    if (S.notebooks.some(function (b) { return !st.known['b:' + b.id] || st.bsig[b.id] !== bookSig(b); })) return true;
    return Object.keys(st.known).some(function (k) { return !(k[0] === 'n' ? S.notes : S.notebooks).some(function (x) { return x.id === k.slice(2); }); });
  }
  function tick() { if (!H) return; snapTick(); if (acct && !busy && dirty()) schedule(); }

  // ---------- the account button and dialog ----------
  function paintBtn() {
    var b = document.getElementById('acctbtn'); if (!b) return;
    b.innerHTML = H.ico(acct ? 'cloud' : 'user') + (acct ? '<i class="sd ' + status + '"></i>' : '');
    b.title = acct ? (acct.user + ' · ' + ({ ok: 'In step', busy: 'Syncing...', err: msg || 'Could not sync', off: '' }[status] || 'In step')) : 'Sign in to sync your notes';
    b.classList.toggle('on', !!acct);
    var r = document.querySelector('[data-r=acct]'); if (r) { r.classList.toggle('on', !!acct); r.title = b.title; }
  }
  function fieldRow(label, id, type, ph) { return '<label class="hn-f"><span>' + label + '</span><input type="' + type + '" id="' + id + '" placeholder="' + (ph || '') + '" autocomplete="' + (type === 'password' ? 'current-password' : 'username') + '" autocapitalize="none" spellcheck="false"></label>'; }
  function openAccount(tab) {
    var D = H.dialog.bind(H), esc = H.esc;
    if (acct) {
      var sh = D('<h3>' + H.ico('cloud', 20) + ' ' + esc(acct.user) + '</h3><p class="hn-p">' + ({ ok: 'Your notes are in step on every device you sign in on' + (lastOk ? ' (last sync ' + H.ago(lastOk) + ')' : '') + '!', busy: 'Syncing right now...', err: esc(msg || 'The last sync did not work. It will try again!'), off: '' }[status] || 'Your notes are in step!') + '</p>' +
        '<div class="hn-list"><button class="btn" data-q="now">' + H.ico('sync', 16) + 'Sync now</button><button class="btn" data-q="phone">' + H.ico('phone', 16) + 'Add a phone or another device</button><button class="btn" data-q="out">Sign out here</button><button class="btn" data-q="all">Sign out everywhere</button><button class="btn warn" data-q="del">Delete my account</button></div><div id="hn-out"></div><div class="acts"><button class="btn solid" data-x>Done</button></div>');
      sh.addEventListener('click', function (e) {
        var q = e.target.closest('[data-q]'), out = sh.querySelector('#hn-out');
        if (e.target.closest('[data-x]')) H.closeAll();
        if (!q) return; var k = q.dataset.q;
        if (k === 'now') { sync().then(function () { H.toast(status === 'ok' ? 'In step!' : (msg || 'Could not sync')); }); }
        else if (k === 'phone') { post('pair-new', { token: acct.token }).then(function (r) { out.innerHTML = r.ok ? '<div class="hn-code"><span>On the other device, open Humidnotes, choose Sign in, then "Use a code", and type:</span><b>' + r.data.code + '</b><span>with your name <b class="nm">' + esc(acct.user) + '</b>. The code works once, for 5 minutes.</span></div>' : '<p class="hn-p">' + esc(r.data.error) + '</p>'; }); }
        else if (k === 'out') post('logout', { token: acct.token }).then(function () { signedOut(); H.closeAll(); H.toast('Signed out. Your notes stay on this device!'); });
        else if (k === 'all') post('signout-all', { token: acct.token }).then(function () { signedOut(); H.closeAll(); H.toast('Signed out everywhere!'); });
        else if (k === 'del') { out.innerHTML = '<div class="hn-del"><p class="hn-p">This erases your account and its saved notes and versions from the server for good. Notes on devices stay. Type your password to confirm:</p>' + fieldRow('Password', 'hn-dp', 'password') + '<button class="btn warn" data-q="del2">Delete for good</button></div>'; }
        else if (k === 'del2') post('delete', { token: acct.token, user: acct.user, pass: sh.querySelector('#hn-dp').value }).then(function (r) { if (r.ok) { signedOut(); H.closeAll(); H.toast('Account deleted'); } else out.insertAdjacentHTML('beforeend', '<p class="hn-p">' + esc(r.data.error) + '</p>'); });
      });
      return;
    }
    var mode = tab || 'in';
    var sh2 = D('<h3>' + H.ico('cloud', 20) + ' Humidnotes account</h3><div class="seg hn-tabs"><button data-t="in" class="' + (mode === 'in' ? 'on' : '') + '">Sign in</button><button data-t="new" class="' + (mode === 'new' ? 'on' : '') + '">Create account</button><button data-t="code" class="' + (mode === 'code' ? 'on' : '') + '">Use a code</button></div><div id="hn-form"></div><p class="hn-p hn-note">No email needed. Keep your password safe: it cannot be reset. Your notes stay on this device even when you are signed out!</p><div id="hn-err" class="hn-err"></div><div class="acts"><button class="btn" data-x>Close</button><button class="btn solid" data-go>Continue</button></div>');
    var cur = mode;
    function form() {
      sh2.querySelector('#hn-form').innerHTML = fieldRow('Name', 'hn-u', 'text', 'for example ava_writes') + (cur === 'code' ? fieldRow('Code from your other device', 'hn-c', 'text', 'XXXX-XXXX') : fieldRow('Password', 'hn-p', 'password', cur === 'new' ? 'at least 8 characters' : ''));
      sh2.querySelectorAll('.hn-tabs button').forEach(function (b) { b.classList.toggle('on', b.dataset.t === cur); });
      sh2.querySelector('[data-go]').textContent = cur === 'new' ? 'Create account' : 'Continue';
      var f = sh2.querySelector('#hn-u'); if (f) f.focus();
    }
    form();
    function go() {
      var u = sh2.querySelector('#hn-u').value.trim().toLowerCase(), err = sh2.querySelector('#hn-err'); err.textContent = '';
      var body = { user: u, dev: device() }, path = cur === 'new' ? 'signup' : cur === 'code' ? 'pair-use' : 'login';
      if (cur === 'code') body.code = sh2.querySelector('#hn-c').value; else body.pass = sh2.querySelector('#hn-p').value;
      if (!u) { err.textContent = 'Type your name first!'; return; }
      var btn = sh2.querySelector('[data-go]'); btn.disabled = true;
      post(path, body).then(function (r) {
        btn.disabled = false;
        if (!r.ok) { err.textContent = r.data.error || 'That did not work.'; return; }
        acct = { user: r.data.user, token: r.data.token }; try { localStorage.setItem(KEY, JSON.stringify(acct)); } catch (e) { /* ok */ }
        st = { since: 0, known: {}, bupd: {}, bsig: {}, user: acct.user }; saveSt();
        H.closeAll(); paintBtn(); H.toast(cur === 'new' ? 'Account made! Syncing your notes...' : 'Signed in! Syncing...'); sync();
      });
    }
    sh2.addEventListener('click', function (e) { var t = e.target.closest('[data-t]'); if (t) { cur = t.dataset.t; form(); } if (e.target.closest('[data-x]')) H.closeAll(); if (e.target.closest('[data-go]')) go(); });
    sh2.addEventListener('keydown', function (e) { if (e.key === 'Enter' && e.target.tagName === 'INPUT') go(); if (e.key === 'Escape') H.closeAll(); });
  }
  function signedOut() { acct = null; st = { since: 0, known: {}, bupd: {}, bsig: {} }; try { localStorage.removeItem(KEY); localStorage.removeItem(SYNC); } catch (e) { /* ok */ } setStatus('off'); paintBtn(); }

  // ---------- version history ----------
  function lineDiff(a, b) {            // which lines were added or removed (a plain longest-common-lines comparison)
    var x = a.split('\n'), y = b.split('\n'), n = x.length, m = y.length;
    if (n * m > 4e6) return [{ t: 'same', s: '(too long to compare line by line)' }];
    var L = []; for (var i = 0; i <= n; i++) L.push(new Uint16Array(m + 1));
    for (i = n - 1; i >= 0; i--) for (var j = m - 1; j >= 0; j--) L[i][j] = x[i] === y[j] ? L[i + 1][j + 1] + 1 : Math.max(L[i + 1][j], L[i][j + 1]);
    var out = [], p = 0, q = 0;
    while (p < n && q < m) { if (x[p] === y[q]) { out.push({ t: 'same', s: x[p] }); p++; q++; } else if (L[p + 1][q] >= L[p][q + 1]) out.push({ t: 'del', s: x[p++] }); else out.push({ t: 'add', s: y[q++] }); }
    while (p < n) out.push({ t: 'del', s: x[p++] }); while (q < m) out.push({ t: 'add', s: y[q++] });
    return out;
  }
  function history(n) {
    if (!n) return;
    var esc = H.esc, sh = H.dialog('<h3>' + H.ico('clock', 20) + ' Version history</h3><div class="hn-hist"><div class="hn-vl" id="hn-vl"><p class="hn-p">Loading...</p></div><div class="hn-vp" id="hn-vp"><p class="hn-p">Pick a version to see what changed.</p></div></div><div class="acts"><button class="btn" data-x>Close</button></div>');
    sh.querySelector('.dlg').classList.add('wide');
    var list = [];
    function show(v) {
      var vp = sh.querySelector('#hn-vp'), d = lineDiff(v.body, n.body), ch = d.filter(function (r) { return r.t !== 'same'; }).length;
      var rows = d.map(function (r) { return '<div class="ln-' + r.t + '">' + (r.t === 'add' ? '+ ' : r.t === 'del' ? '- ' : '  ') + esc(r.s || ' ') + '</div>'; }).join('');
      vp.innerHTML = '<div class="hn-vh"><b>' + esc(v.title || 'Untitled') + '</b><span>' + new Date(v.t).toLocaleString() + '</span></div><div class="hn-hint">Compared with the note now: <span class="ln-del">red lines are only in that version</span>, <span class="ln-add">green lines are only in the note now</span>.' + (ch ? '' : ' They are the same.') + '</div><pre class="hn-diff">' + rows + '</pre><div class="acts"><button class="btn" data-v="copy">Copy as a new note</button><button class="btn solid" data-v="restore">Restore this version</button></div>';
      vp.querySelector('[data-v=restore]').onclick = function () {
        snap(n, true).then(function () { n.title = v.title || ''; n.body = v.body; H.touch(n); H.closeAll(); H.drawAll(); H.toast('Restored! The version from before is in History too'); });
      };
      vp.querySelector('[data-v=copy]').onclick = function () {
        var S = H.state(), now = Date.now(), c = Object.assign({}, n, { id: H.uid(), title: (v.title || 'Untitled') + ' (older)', body: v.body, created: now, updated: now, pinned: false }); delete c.live;
        S.notes.unshift(c); S.ui.sel = c.id; H.save(); H.closeAll(); H.drawAll(); H.toast('Copied as a new note!');
      };
    }
    function draw() {
      var el = sh.querySelector('#hn-vl');
      if (!list.length) { el.innerHTML = '<p class="hn-p">No older versions yet. A version is saved each time you stop writing for a moment!</p>'; return; }
      el.innerHTML = list.map(function (v, i) { return '<button class="hn-v" data-i="' + i + '"><b>' + (i === 0 && v.h === hash(n.title + '\n' + n.body) ? 'Now' : H.ago(v.t)) + '</b><span>' + esc((v.title || v.body.replace(/\s+/g, ' ')).slice(0, 48) || 'Empty') + '</span><i>' + v.body.length + ' characters</i></button>'; }).join('');
    }
    sh.addEventListener('click', function (e) {
      if (e.target.closest('[data-x]')) H.closeAll();
      var b = e.target.closest('.hn-v'); if (!b) return; sh.querySelectorAll('.hn-v').forEach(function (x) { x.classList.toggle('on', x === b); }); show(list[+b.dataset.i]);
    });
    var tasks = [snap(n).then(function () { return versions(n.id); })];
    if (acct) tasks.push(post('history', { token: acct.token, id: n.id }).then(function (r) { return r.ok ? r.data.versions : []; }));
    Promise.all(tasks).then(function (res) {
      var by = {}; (res[0] || []).concat(res[1] || []).forEach(function (v) { if (v && typeof v.body === 'string') by[v.h] = by[v.h] || v; });
      list = Object.keys(by).map(function (k) { return by[k]; }).sort(function (a, b) { return b.t - a.t; }); draw();
      var first = sh.querySelector('.hn-v:nth-child(2)') || sh.querySelector('.hn-v'); if (first) first.click();
    });
  }

  // ---------- start ----------
  function start() {
    H = window.Humidnotes; if (!H || !H.dialog) return;
    var head = document.querySelector('header.top'), lib = document.getElementById('libbtn');
    if (head && !document.getElementById('acctbtn')) { var b = document.createElement('button'); b.className = 'ib'; b.id = 'acctbtn'; b.setAttribute('aria-label', 'Account and sync'); lib.before(b); b.addEventListener('click', function () { openAccount(); }); }
    document.addEventListener('click', function (e) { if (e.target.closest('[data-r=acct]')) openAccount(); });
    new MutationObserver(function () { var r = document.querySelector('[data-r=acct]'); if (r && !r.dataset.p) { r.dataset.p = 1; paintBtn(); } }).observe(document.body, { childList: true, subtree: true });
    paintBtn(); setInterval(tick, 3000);
    if (acct) { setStatus('busy'); sync(); pullT = setInterval(function () { if (!document.hidden && !busy) sync(); }, 25000); }
    document.addEventListener('visibilitychange', function () { if (!document.hidden && acct) sync(); });
    addEventListener('online', function () { if (acct) sync(); });
    addEventListener('beforeunload', function () { var S = H.state(); S.notes.forEach(function (n) { if (quiet[n.id] && !quiet[n.id].done) snap(n); }); });
    window.HNCloud = { history: history, account: openAccount, sync: sync, signedIn: function () { return acct && acct.user; }, hash: hash, snap: snap };
  }
  if (window.Humidnotes) start(); else document.addEventListener('hn-ready', start);
})();
