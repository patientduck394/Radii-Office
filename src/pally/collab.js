/* Pally Live (Unlicense / CC0): share a design by link and work on it together. Changes go out element by element (last write wins), pointers and
   who-is-here arrive live. The "edit" link changes the design, the "view" link only watches. Needs the Pally Cloud Worker (pally.radii-office.com). */
(function () {
  'use strict';
  var P = window.Palette; if (!P) return;
  var $ = function (id) { return document.getElementById(id); };
  var ON_CLOUD = location.hostname === 'pally.radii-office.com' || (location.hostname === 'localhost' && location.port === '8787');
  var CLOUD = (window.PALLY_CLOUD || (ON_CLOUD ? location.origin : 'https://pally.radii-office.com'));
  var WS = CLOUD.replace(/^http/, 'ws');
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  function toast(m) { if (window.PallyPro && PallyPro.toast) PallyPro.toast(m); }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  var ws = null, role = '', you = '', link = null, people = [], last = null, applying = false, known = {}, poll = 0, curT = 0, retry = 0, cursors = {};
  var myName = ''; try { myName = localStorage.getItem('pally_name') || ''; } catch (e) { }

  /* ----- what changed since last time: ops ----- */
  function metaOf(d) { var o = {}; Object.keys(d).forEach(function (k) { if (k !== 'pages' && k !== 'cur') o[k] = d[k]; }); return o; }
  function ppOf(p) { var o = {}; Object.keys(p).forEach(function (k) { if (k !== 'els') o[k] = p[k]; }); return o; }
  function snapshot(d) { var s = { meta: JSON.stringify(metaOf(d)), pages: d.pages.map(function (p) { var m = {}; p.els.forEach(function (e) { m[e.id] = JSON.stringify(e); }); return { pp: JSON.stringify(ppOf(p)), m: m, ord: p.els.map(function (e) { return e.id; }).join(',') }; }) }; return s; }
  function diff() {
    var d = P.doc(), cur = snapshot(d), ops = [];
    if (cur.meta !== last.meta) ops.push({ k: 'meta', v: metaOf(d) });
    if (cur.pages.length !== last.pages.length) ops.push({ k: 'pages', pages: d.pages });
    else cur.pages.forEach(function (p, i) {
      var q = last.pages[i], pg = d.pages[i];
      if (p.pp !== q.pp) ops.push({ k: 'pp', i: i, v: ppOf(pg) });
      pg.els.forEach(function (e) { if (p.m[e.id] !== q.m[e.id]) ops.push({ k: 'el', i: i, e: e }); });
      Object.keys(q.m).forEach(function (id) { if (!(id in p.m)) ops.push({ k: 'del', i: i, id: id }); });
      if (p.ord !== q.ord && Object.keys(q.m).every(function (id) { return id in p.m; })) ops.push({ k: 'ord', i: i, ids: pg.els.map(function (e) { return e.id; }) });
    });
    var imgs = P.IMG(); Object.keys(imgs).forEach(function (k) { if (!known[k]) { known[k] = 1; ops.push({ k: 'img', id: k, src: imgs[k] }); } });
    last = cur; return ops;
  }
  function tick() {
    if (!ws || ws.readyState !== 1 || !last || applying || role !== 'edit') return;
    var ops = diff(); if (!ops.length) return;
    for (var i = 0; i < ops.length; i += 40) ws.send(JSON.stringify({ t: 'ops', ops: ops.slice(i, i + 40) }));
  }
  function applyOps(ops) {
    applying = true;
    try {
      var d = P.doc(), imgs = P.IMG();
      ops.forEach(function (op) {
        if (op.k === 'img') { imgs[op.id] = op.src; known[op.id] = 1; window.PL.loadImg(op.id, op.src); return; }
        if (op.k === 'meta') { Object.keys(d).forEach(function (k) { if (k !== 'pages' && k !== 'cur') delete d[k]; }); Object.assign(d, op.v); var t = $('title'); if (t && document.activeElement !== t) t.value = d.name || ''; return; }
        if (op.k === 'pages') { d.pages = op.pages; if (d.cur >= d.pages.length) d.cur = d.pages.length - 1; return; }
        var p = d.pages[op.i]; if (!p) return;
        if (op.k === 'pp') { Object.keys(p).forEach(function (k) { if (k !== 'els') delete p[k]; }); Object.assign(p, op.v); }
        else if (op.k === 'el') { var at = -1; p.els.forEach(function (e, j) { if (e.id === op.e.id) at = j; }); if (at >= 0) p.els[at] = op.e; else p.els.push(op.e); }
        else if (op.k === 'del') { p.els = p.els.filter(function (e) { return e.id !== op.id; }); }
        else if (op.k === 'ord') { var by = {}; p.els.forEach(function (e) { by[e.id] = e; }); var out = []; op.ids.forEach(function (id) { if (by[id]) { out.push(by[id]); delete by[id]; } }); Object.keys(by).forEach(function (id) { out.push(by[id]); }); p.els = out; }
      });
      var gone = P.sel().filter(function (id) { return !d.pages[d.cur] || !d.pages[d.cur].els.some(function (e) { return e.id === id; }); }); if (gone.length) P.select(P.sel().filter(function (id) { return gone.indexOf(id) < 0; }));
      P.redrawQuiet(); last = snapshot(d);
    } finally { applying = false; }
  }

  /* ----- connection ----- */
  function connect(id, key) {
    if (ws) { try { ws.close(); } catch (e) { } }
    var url = WS + '/live/' + id + '?k=' + encodeURIComponent(key) + '&name=' + encodeURIComponent(myName || 'Guest');
    var s = new WebSocket(url); ws = s; var opened = false;
    s.onmessage = function (ev) {
      var m; try { m = JSON.parse(ev.data); } catch (e) { return; }
      if (m.t === 'init') {
        opened = true; retry = 0; role = m.role; you = m.you; people = m.people || []; known = {}; Object.keys(m.IMG || {}).forEach(function (k) { known[k] = 1; });
        var d = m.doc; d.cur = 0; d.name = d.name || 'Shared design'; P.setDoc(d, m.IMG || {}); last = snapshot(P.doc());
        document.body.classList.add('live'); document.body.classList.toggle('viewonly', role !== 'edit'); drawPeople(); clearInterval(poll); poll = setInterval(tick, 250); toast(role === 'edit' ? 'You are live! Everyone with the link sees your changes!' : 'You are watching this design live!');
      } else if (m.t === 'ops') applyOps(m.ops);
      else if (m.t === 'people') { people = m.people; drawPeople(); Object.keys(cursors).forEach(function (t) { if (!people.some(function (p) { return p.tab === t; })) { cursors[t].n.remove(); delete cursors[t]; } }); }
      else if (m.t === 'cur') showCursor(m);
      else if (m.t === 'stopped') { left(); toast('The owner stopped sharing this design. Your copy stays here!'); }
    };
    s.onclose = function () { if (ws !== s) return; clearInterval(poll); if (!opened && retry > 2) { toast('Could not open that design. Is the link right?'); return; } document.body.classList.remove('live'); retry++; setTimeout(function () { if (link && ws === s) connect(link.id, link.key); }, Math.min(8000, 800 * retry)); };
  }
  function drawPeople() {
    var host = $('pplive'); if (!host) return; host.innerHTML = '';
    people.forEach(function (p) { var a = el('span', 'pp' + (p.tab === you ? ' me' : ''), esc((p.name || '?').trim()[0] || '?').toUpperCase()); a.style.setProperty('--c', p.color); a.title = p.name + (p.tab === you ? ' (you, click to change your name)' : '') + (p.role === 'view' ? ', watching' : ''); if (p.tab === you) a.onclick = function (e) { e.stopPropagation(); namePanel(a); }; host.appendChild(a); });
  }
  function showCursor(m) {
    var page = $('page'); if (!page) return; var c = cursors[m.tab];
    if (!c) { var n = el('div', 'rcur', '<svg viewBox="0 0 16 16"><path d="M2 1l11 5-5 1.6L6 13z"/></svg><b></b>'); n.style.setProperty('--c', m.color); n.querySelector('b').textContent = m.name; c = cursors[m.tab] = { n: n }; }
    var d = P.doc(); if (m.i !== d.cur) { c.n.style.display = 'none'; return; } c.n.style.display = ''; if (!page.contains(c.n)) page.appendChild(c.n); c.n.style.left = m.x + 'px'; c.n.style.top = m.y + 'px';
  }
  document.addEventListener('pointermove', function (e) {
    if (!ws || ws.readyState !== 1 || curT) return; var page = $('page'); if (!page) return; var r = page.getBoundingClientRect(), d = P.doc(), pg = d.pages[d.cur]; if (!pg || !r.width) return;
    curT = setTimeout(function () { curT = 0; }, 60); ws.send(JSON.stringify({ t: 'cur', i: d.cur, x: Math.round((e.clientX - r.left) / r.width * pg.w), y: Math.round((e.clientY - r.top) / r.height * pg.h) }));
  });

  /* ----- leaving a shared design, and your name ----- */
  function left() {
    var old = ws; link = null; role = ''; people = []; clearInterval(poll); ws = null; if (old) { try { old.close(); } catch (e) { } }
    document.body.classList.remove('live', 'viewonly'); Object.keys(cursors).forEach(function (t) { cursors[t].n.remove(); delete cursors[t]; }); drawPeople();
    try { if (/^#\/[dv]\//.test(location.hash)) history.replaceState(null, '', location.pathname + location.search); } catch (e) { }
  }
  function stopSharing() {
    if (!link || !link.edit) { toast('Only the person with the edit link can stop sharing!'); return Promise.resolve(); }
    return fetch(CLOUD + '/api/stop', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: JSON.stringify({ id: link.id, key: link.edit }) }).then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || 'Failed'); return j; }); }).then(function () { left(); toast('Stopped sharing! The links do not work anymore, and your design stays here!'); }).catch(function (e) { toast(e.message || 'That did not work!'); });
  }
  function rename(n) {
    n = (n || '').trim().slice(0, 24) || 'Guest'; myName = n; try { localStorage.setItem('pally_name', n); } catch (e) { }
    if (ws && ws.readyState === 1) ws.send(JSON.stringify({ t: 'name', name: n })); toast('Your name is now ' + n + '!');
  }
  function namePanel(anchor) {
    var X = window.PallyPro; if (!X) return;
    X.open(anchor, '<h5>Your name</h5><p class="pro-none" style="margin-top:0">This is what people see next to your pointer when you work together!</p><label>Name<input type="text" id="mynm" maxlength="24" value="' + esc(myName || '') + '" placeholder="Guest"></label><button class="pro-go" id="mynb">Save name</button>', function (p) {
      var i = p.querySelector('#mynm'), go = function () { rename(i.value); var q = document.querySelector('.pro-pop'); if (q) q.classList.add('out'); }; p.querySelector('#mynb').onclick = go; i.onkeydown = function (e) { if (e.key === 'Enter') go(); }; setTimeout(function () { i.focus(); i.select(); }, 60);
    });
  }

  /* ----- sharing ----- */
  function askName() { return new Promise(function (ok) { if (myName) return ok(); var n = prompt('What should your collaborators call you?', ''); myName = (n || 'Guest').trim().slice(0, 24) || 'Guest'; try { localStorage.setItem('pally_name', myName); } catch (e) { } ok(); }); }
  function base() { return ON_CLOUD ? location.origin + '/app.html' : 'https://pally.radii-office.com/app.html'; }
  function share(anchor) {
    var X = window.PallyPro;
    function show(l) {
      var edit = base() + '#/d/' + l.id + '.' + l.edit, view = base() + '#/v/' + l.id + '.' + l.view;
      X.open(anchor, '<h5>Share live</h5><p class="pro-none" style="margin-top:0">Anyone with a link can open this design. Keep the edit link for people you trust!</p><label>Can edit<input type="text" readonly value="' + edit + '" id="ce"></label><button class="pro-go" data-c="ce">Copy edit link</button><label>Can watch<input type="text" readonly value="' + view + '" id="cv"></label><div class="pro-row"><button data-c="cv">Copy view link</button></div><label>Your name<input type="text" id="mynm" maxlength="24" value="' + esc(myName || '') + '" placeholder="Guest"></label><div class="pro-row"><button id="mynb">Change name</button><button class="pro-danger" id="stpb">Stop sharing</button></div>', function (p) {
        p.querySelector('#mynb').onclick = function () { rename(p.querySelector('#mynm').value); }; p.querySelector('#mynm').onkeydown = function (e) { if (e.key === 'Enter') rename(e.target.value); };
        p.querySelector('#stpb').onclick = function () { var b = p.querySelector('#stpb'); if (b.dataset.sure) { stopSharing(); var q = document.querySelector('.pro-pop'); if (q) q.classList.add('out'); } else { b.dataset.sure = '1'; b.textContent = 'Really stop? Click again'; setTimeout(function () { if (b) { delete b.dataset.sure; b.textContent = 'Stop sharing'; } }, 4000); } };
        p.querySelectorAll('[data-c]').forEach(function (b) { b.onclick = function () { var v = p.querySelector('#' + b.dataset.c).value; (navigator.clipboard ? navigator.clipboard.writeText(v) : Promise.reject()).then(function () { toast('Link copied!'); }, function () { p.querySelector('#' + b.dataset.c).select(); toast('Press Ctrl C to copy!'); }); }; });
        p.querySelectorAll('input[type=text]').forEach(function (i) { i.onfocus = function () { i.select(); }; });
      });
    }
    if (link && link.edit) { show(link); return; }
    if (link && role !== 'edit') { toast('You can watch this design but not share it!'); return; }
    askName().then(function () {
      var d = P.doc(); toast('Making a live copy...');
      var body = JSON.stringify({ doc: d, IMG: P.IMG() });
      fetch(CLOUD + '/api/new', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: body }).then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || 'Failed'); return j; }); }).then(function (j) {
        link = { id: j.id, key: j.edit, edit: j.edit, view: j.view };
        if (ON_CLOUD) { history.replaceState(null, '', '#/d/' + j.id + '.' + j.edit); connect(j.id, j.edit); show(link); } else { location.href = base() + '#/d/' + j.id + '.' + j.edit; }
      }).catch(function (e) { toast(e.message || 'That did not work!'); });
    });
  }

  /* ----- boot: open a link ----- */
  function fromHash() { var m = /^#\/([dv])\/([a-f0-9]{16})\.([a-f0-9]{32})$/.exec(location.hash); if (!m) return; link = { id: m[2], key: m[3], edit: m[1] === 'd' ? m[3] : null, view: m[1] === 'v' ? m[3] : null }; askName().then(function () { connect(m[2], m[3]); }); }
  var X = window.PallyPro;
  if (X) {
    var top = $('top'), dl = $('download');
    var b = el('button', 'btn pri', '<span data-i="share"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="9" cy="8" r="3"/><path d="M3.500 19c.5-3.200 2.800-5 5.500-5s5 1.800 5.500 5M17 8v6M14 11h6"/></svg></span>Share'); b.id = 'sharebtn'; b.type = 'button'; b.title = 'Work on this design together, live'; b.addEventListener('click', function (e) { e.stopPropagation(); share(b); });
    var pl = el('div', 'pplive'); pl.id = 'pplive'; if (top && dl) { top.insertBefore(pl, dl); top.insertBefore(b, dl); }
  }
  window.addEventListener('hashchange', fromHash);
  setTimeout(fromHash, 60);
    window.PallyLive = { share: share, stop: stopSharing, rename: rename, namePanel: namePanel, isShared: function () { return !!(link && link.edit); } };
})();
