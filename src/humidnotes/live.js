// Humidnotes live notes (Unlicense / CC0): share a note and everyone with the link writes in it at the same time, like Pally designs.
// The "edit" link types, the "view" link only watches. Typing is sent as tiny steps (ot.js) and moved over other people's steps, so no one's
// words are lost. Drawings are lines of text in the note, so they are shared live too. If the connection drops, what you wrote meanwhile is
// merged back in when it returns. Your name and the people here are shown above the note.
(function () {
  'use strict';
  var H = null, OT = window.HNOT, conns = {};
  var HOST = /(^|\.)humidnotes\.radii-office\.com$|^localhost$|^127\.0\.0\.1$/.test(location.hostname) ? location.host : 'humidnotes.radii-office.com';
  var WS = (location.protocol === 'http:' && /^localhost|^127\./.test(location.hostname) ? 'ws://' : 'wss://') + HOST;
  var API = HOST === location.host ? '' : 'https://' + HOST;
  var LINK = (location.protocol === 'http:' ? 'http://' : 'https://') + HOST + '/#/live/';
  var myName = function () { try { var s = localStorage.getItem('hn-name'); if (!s) { s = (window.HNCloud && window.HNCloud.signedIn()) || 'Guest ' + Math.floor(100 + Math.random() * 900); localStorage.setItem('hn-name', s); } return s; } catch (e) { return 'Guest'; } };

  function post(path, body) {
    return fetch(API + '/api/' + path, { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'humidnotes' }, body: JSON.stringify(body) })
      .then(function (r) { return r.json().catch(function () { return { error: 'Something went wrong.' }; }).then(function (d) { return { ok: r.ok, data: d }; }); })
      .catch(function () { return { ok: false, data: { error: 'No connection. Try again when you are online!' } }; });
  }
  var noteOf = function (id) { return H.state().notes.find(function (n) { return n.live && n.live.id === id; }); };

  // ---------- one connection per live note ----------
  function connect(n) {
    var id = n.live.id, c = conns[id];
    if (c && c.ws && (c.ws.readyState === 0 || c.ws.readyState === 1)) return c;
    c = conns[id] = c || { id: id, rev: 0, base: typeof n.live.base === 'string' ? n.live.base : n.body, local: n.body, inflight: null, buf: [], people: [], you: '', color: '#22d3ee', mode: n.live.mode || 'edit', status: 'connecting', meta: JSON.stringify([n.title, n.tags]), tries: 0, cur: {}, ready: false };
    var ws = c.ws = new WebSocket(WS + '/live/' + id); c.status = 'connecting'; paint();
    ws.onopen = function () { ws.send(JSON.stringify({ t: 'hello', key: n.live.key, name: myName() })); };
    ws.onmessage = function (e) { var m; try { m = JSON.parse(e.data); } catch (x) { return; } onMsg(c, m); };
    ws.onclose = function () { c.ready = false; if (c.stop) return; c.status = c.dead ? 'gone' : 'offline'; paint(); if (!c.dead) { c.tries++; clearTimeout(c.rt); c.rt = setTimeout(function () { var nn = noteOf(id); if (nn) connect(nn); }, Math.min(15000, 800 * c.tries * c.tries)); } };
    ws.onerror = function () { /* onclose follows */ };
    return c;
  }
  function send(c, o) { if (c.ws && c.ws.readyState === 1) c.ws.send(JSON.stringify(o)); }
  function ta() { return document.getElementById('body') || document.getElementById('vbody') || document.getElementById('vrich'); }

  function setText(n, text, ops) {      // puts new text in the note; the caret moves with the text
    if (H.isOpen(n.id) && H.state().ui.mode === 'visual' && window.HNVisual) { n.body = text; H.touch(n); window.HNVisual.replace(n, text, ops); H.drawList(); return; }
    var t = ta(), open = H.isOpen(n.id), a = 0, b = 0, focus = false;
    n.body = text;
    if (t && open) {
      focus = document.activeElement === t; a = t.selectionStart; b = t.selectionEnd;
      if (ops) { a = OT.mapPos(a, ops, false); b = OT.mapPos(b, ops, false); }
      var top = t.scrollTop; t.value = text; t.setSelectionRange(Math.min(a, text.length), Math.min(b, text.length)); t.scrollTop = top;
      t.dispatchEvent(new Event('input', { bubbles: true }));     // the app updates the preview, list and word count the usual way
      if (H.state().ui.mode === 'visual') H.drawPage();
    } else { H.touch(n); H.drawList(); if (open) H.drawPage(); }
  }
  function onMsg(c, m) {
    var n = noteOf(c.id); if (!n) return;
    if (m.t === 'init') {
      c.you = m.you; c.color = m.color; c.mode = m.mode; c.people = m.people; c.status = 'live'; c.tries = 0; c.frozen = !!m.frozen;
      n.live.mode = m.mode; if (n.live.mode === 'edit' && c.frozen) n.live.mode = 'view';
      var mine = OT.diff(c.base, n.body), theirs = OT.diff(c.base, m.text);       // what I wrote while away, and what they wrote
      var merged = m.text, send2 = [];
      if (mine.length) { send2 = OT.xf(mine, theirs, false)[0]; merged = OT.apply(m.text, send2); }
      c.rev = m.rev; c.base = m.text; c.inflight = null; c.buf = c.mode === 'edit' ? send2 : []; c.local = merged; c.ready = true;
      var localMeta = JSON.stringify([n.title, n.tags]), first = c.firstInit === true;
      if (first || localMeta === c.meta) { n.title = m.title || ''; n.tags = m.tags || []; c.meta = JSON.stringify([n.title, n.tags]); }   // else what I changed while away is sent below
      c.firstInit = false; n.live.base = m.text;
      if (merged !== n.body) setText(n, merged, theirs.length ? theirs : null);
      if (c.mode !== 'edit' && n.body !== m.text) setText(n, m.text);
      flush(c); H.drawAll(); paint(); return;
    }
    if (m.t === 'ack') { if (c.inflight) { c.base = OT.apply(c.base, c.inflight); c.inflight = null; n.live.base = c.base; H.save(); } c.rev = m.rev; flush(c); return; }
    if (m.t === 'op') {
      check();
      var r = m.ops;
      c.base = OT.apply(c.base, r); n.live.base = c.base;                                                   // the server's text, step by step
      var x = OT.xf(r, c.inflight || [], true); r = x[0]; if (c.inflight) c.inflight = x[1];
      x = OT.xf(r, c.buf, true); r = x[0]; c.buf = x[1];
      c.rev = m.rev; c.local = OT.apply(n.body, r); setText(n, c.local, r); return;
    }
    if (m.t === 'meta') { n.title = m.title; n.tags = m.tags || []; c.meta = JSON.stringify([n.title, n.tags]); H.touch(n); H.drawAll(); return; }
    if (m.t === 'people') { c.people = m.list; paint(); return; }
    if (m.t === 'cur') { c.cur[m.id] = { a: m.a, b: m.b }; paintLines(c); return; }
    if (m.t === 'resync') { if (c.ws) c.ws.close(); return; }
    if (m.t === 'denied') { if (c.mode === 'edit') { c.mode = 'view'; n.live.mode = 'view'; } c.status = 'live'; paint(); return; }
    if (m.t === 'frozen') { c.frozen = true; c.mode = 'view'; n.live.mode = 'view'; H.toast('The owner stopped sharing. This note is read only now'); paint(); return; }
    if (m.t === 'closed' || m.t === 'gone') { c.dead = true; c.status = 'gone'; H.toast('This shared note was deleted by its owner. Your copy stays here!'); delete n.live; H.touch(n); H.drawAll(); return; }
  }
  function flush(c) {
    if (!c.ready || c.inflight || !c.buf.length || c.mode !== 'edit') return;
    c.inflight = c.buf; c.buf = []; send(c, { t: 'op', rev: c.rev, ops: c.inflight });
  }
  // what changed in the note since the last look becomes steps to send
  function check() {
    Object.keys(conns).forEach(function (id) {
      var c = conns[id], n = noteOf(id); if (!n || !c.ready) return;
      if (c.mode !== 'edit') { if (n.body !== c.local) { setText(n, c.local); } return; }
      if (n.body !== c.local) { var ops = OT.diff(c.local, n.body); c.local = n.body; c.buf = c.buf.concat(ops); if (c.buf.length > 6) c.buf = OT.diff(c.base, n.body); flush(c); }
      var meta = JSON.stringify([n.title, n.tags]);
      if (meta !== c.meta) { c.meta = meta; send(c, { t: 'meta', title: n.title, tags: n.tags }); }
    });
  }

  // ---------- the people bar above the note ----------
  function lineOf(text, pos) { var k = 1; for (var i = 0; i < pos && i < text.length; i++) if (text.charCodeAt(i) === 10) k++; return k; }
  function paintLines(c) {
    var bar = document.getElementById('hn-live'); if (!bar) return; var n = noteOf(c.id); if (!n) return;
    bar.querySelectorAll('[data-pid]').forEach(function (el) { var cur = c.cur[el.dataset.pid]; if (cur) el.title = el.dataset.nm + ' is at line ' + lineOf(n.body, cur.a); });
  }
  function paint() {
    var n = H.note(H.state().ui.sel), old = document.getElementById('hn-live'), ed = document.getElementById('ed');
    if (!ed) return;
    if (!n || !n.live) { if (old) old.remove(); return; }
    var c = conns[n.live.id], esc = H.esc, page = ed.querySelector('.phead'); if (!page) return;
    var st = !c ? 'offline' : c.status, label = { live: 'Live', connecting: 'Connecting...', offline: 'Offline, trying again', gone: 'Gone' }[st] || st;
    var html = '<span class="hn-dot ' + st + '"></span><b>' + label + '</b>' + (c && c.mode !== 'edit' ? '<span class="hn-ro">' + H.ico('lock', 13) + ' ' + (c.frozen ? 'Sharing stopped, read only' : 'Watching') + '</span>' : '') +
      '<span class="hn-people">' + ((c && c.people) || []).map(function (p) { return '<span class="hn-av' + (c && p.id === c.you ? ' me' : '') + '" data-pid="' + p.id + '" data-nm="' + esc(p.name) + '" style="--c:' + p.color + '" title="' + esc(p.name) + (c && p.id === c.you ? ' (you)' : '') + (p.mode === 'view' ? ', watching' : '') + '">' + esc(p.name.slice(0, 1).toUpperCase()) + '</span>'; }).join('') + '</span>' +
      '<button class="btn sm" data-live="panel">' + H.ico('share', 14) + 'Share</button>';
    if (!old) { old = document.createElement('div'); old.id = 'hn-live'; old.className = 'hn-live'; page.after(old); }
    old.innerHTML = html;
    var t = ta(); if (t) t.readOnly = !!(c && c.mode !== 'edit') || !!n.trashed; if (window.HNVisual) window.HNVisual.refreshLock();
  }
  new MutationObserver(function () { var n = H.note(H.state().ui.sel); if (n && n.live && !document.getElementById('hn-live') && document.querySelector('#ed .phead')) paint(); else if (n && !n.live && document.getElementById('hn-live')) paint(); }).observe(document.documentElement, { childList: true, subtree: true });

  // ---------- sharing, links, leaving ----------
  function panel(n) {
    var c = conns[n.live.id], esc = H.esc, isOwner = n.live.owner, ed = n.live.mode === 'edit' || n.live.owner;
    var sh = H.dialog('<h3>' + H.ico('users', 20) + ' Live note</h3><p class="hn-p">Anyone with a link can open this note. Typing shows up for everyone at once!</p>' +
      (n.live.owner ? '<label class="hn-f"><span>Link to write together</span><div class="hn-copy"><input type="text" readonly value="' + LINK + n.live.id + '.' + n.live.key + '"><button class="btn sm" data-cp="1">Copy</button></div></label><label class="hn-f"><span>Link to only watch</span><div class="hn-copy"><input type="text" readonly value="' + LINK + n.live.id + '.' + n.live.view + '"><button class="btn sm" data-cp="2">Copy</button></div></label>' : '<p class="hn-p">You joined with ' + (ed ? 'the writing link' : 'the watching link') + '.</p>') +
      '<label class="hn-f"><span>Your name in this note</span><input type="text" id="hn-nm" value="' + esc(myName()) + '" maxlength="24"></label>' +
      '<div class="hn-list">' + (n.live.owner ? '<button class="btn" data-lv="freeze">Stop editing for everyone (they can still read)</button><button class="btn warn" data-lv="delete">Delete the shared copy</button>' : '<button class="btn" data-lv="leave">Leave and keep my copy</button>') + '</div><div class="acts"><button class="btn solid" data-x>Done</button></div>');
    sh.addEventListener('click', function (e) {
      if (e.target.closest('[data-x]')) H.closeAll();
      var cp = e.target.closest('[data-cp]'); if (cp) { var i = cp.previousElementSibling; i.select(); try { navigator.clipboard.writeText(i.value); H.toast('Link copied!'); } catch (x) { document.execCommand('copy'); } }
      var lv = e.target.closest('[data-lv]'); if (lv) {
        var k = lv.dataset.lv;
        if (k === 'leave') { stopConn(n.live.id); delete n.live; H.touch(n); H.closeAll(); H.drawAll(); H.toast('You left. The note is yours now!'); }
        else post('stop', { id: n.live.id, key: n.live.key, mode: k }).then(function (r) { if (!r.ok) { H.toast(r.data.error || 'That did not work'); return; } stopConn(n.live.id); delete n.live; H.touch(n); H.closeAll(); H.drawAll(); H.toast(k === 'delete' ? 'Shared copy deleted. Your note stays here!' : 'Sharing stopped. Watchers can still read it!'); });
      }
    });
    sh.addEventListener('change', function (e) { if (e.target.id === 'hn-nm') { var v = e.target.value.trim().slice(0, 24) || 'Guest'; try { localStorage.setItem('hn-name', v); } catch (x) { /* ok */ } if (c) send(c, { t: 'name', name: v }); } });
  }
  function stopConn(id) { var c = conns[id]; if (!c) return; c.stop = true; clearTimeout(c.rt); try { c.ws.close(); } catch (e) { /* ok */ } delete conns[id]; paint(); }
  function share(n) {
    if (!n) return;
    if (n.live) { panel(n); return; }
    H.sure('Share this note live?', 'A copy of this note goes to a shared place. Anyone you give the link to can open it, and with the writing link they can type in it with you. You can stop at any time.', 'Share live', function () {
      H.toast('Sharing...');
      post('share', { title: n.title, body: n.body, tags: n.tags }).then(function (r) {
        if (!r.ok) { H.toast(r.data.error || 'Could not share'); return; }
        n.live = { id: r.data.id, key: r.data.edit, view: r.data.view, mode: 'edit', owner: true, base: n.body };
        var c = conns[n.live.id] = { id: n.live.id, rev: 0, base: n.body, local: n.body, inflight: null, buf: [], people: [], you: '', color: '#22d3ee', mode: 'edit', status: 'connecting', meta: JSON.stringify([n.title, n.tags]), tries: 0, cur: {}, ready: false, firstInit: false };
        H.touch(n); connect(n); H.drawAll(); setTimeout(function () { panel(n); }, 400);
      });
    });
  }

  // ---------- opening a link ----------
  function join() {
    var m = /^#\/live\/([a-f0-9]{16})\.([a-f0-9]{32})$/.exec(location.hash); if (!m) return;
    var S = H.state(), id = m[1], key = m[2], n = noteOf(id);
    history.replaceState(null, '', location.pathname + location.search);
    if (!n) {
      var nb = S.notebooks.find(function (b) { return b.name === 'Shared with me'; });
      if (!nb) { nb = { id: H.uid(), name: 'Shared with me', color: '#22d3ee' }; S.notebooks.push(nb); }
      var now = Date.now(); n = { id: H.uid(), title: '', body: '', nb: nb.id, tags: [], pinned: false, created: now, updated: now, trashed: 0, live: { id: id, key: key, mode: 'edit' } };
      S.notes.unshift(n);
    } else if (n.live.key !== key && !n.live.owner) n.live.key = key;
    S.ui.sel = n.id; S.ui.view = 'nb:' + n.nb; H.save(); H.drawAll(); H.pane('ed');
    var c = connect(n); c.firstInit = true; H.toast('Joining the live note...');
  }

  function start() {
    H = window.Humidnotes; OT = window.HNOT; if (!H || !H.dialog || !OT) return;
    document.addEventListener('click', function (e) { var b = e.target.closest('[data-live=panel]'); if (b) { var n = H.note(H.state().ui.sel); if (n && n.live) panel(n); } });
    document.addEventListener('input', function (e) { if (e.target.id === 'body' || e.target.id === 'vbody' || e.target.id === 'vrich' || e.target.id === 'title') check(); });
    setInterval(check, 250);
    document.addEventListener('selectionchange', function () {
      var t = ta(); if (!t || document.activeElement !== t) return; var n = H.note(H.state().ui.sel); if (!n || !n.live) return; var c = conns[n.live.id]; if (!c || !c.ready) return;
      clearTimeout(c.cu); c.cu = setTimeout(function () { var sa = t.id === 'body' ? [t.selectionStart, t.selectionEnd] : window.HNVisual.selAbs(); send(c, { t: 'cur', a: sa[0], b: sa[1] }); }, 150);
    });
    H.state().notes.filter(function (n) { return n.live; }).slice(0, 8).forEach(function (n) { connect(n); });
    addEventListener('online', function () { H.state().notes.forEach(function (n) { if (n.live) { var c = conns[n.live.id]; if (!c || !c.ws || c.ws.readyState > 1) connect(n); } }); });
    addEventListener('hashchange', join);
    window.HNLive = { readOnly: function (n) { var c = n && n.live && conns[n.live.id]; return !!(c && c.mode !== 'edit'); }, share: share, refresh: function () { H.state().notes.filter(function (n) { return n.live && !conns[n.live.id]; }).slice(0, 8).forEach(connect); paint(); }, join: join };
    join();
  }
  if (window.Humidnotes && window.HNOT) start(); else document.addEventListener('hn-ready', start);
})();
