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
  /* every design has its OWN links: pally_links maps a design's id to { id, edit, view } of its live copy, and one live room belongs to one design only */
  var LINKS = {}; try { LINKS = JSON.parse(localStorage.getItem('pally_links') || '{}') || {}; } catch (e) { LINKS = {}; }
  function saveLinks() { try { localStorage.setItem('pally_links', JSON.stringify(LINKS)); } catch (e) { /* fine */ } }
  function remember(designId, l) { if (!designId || !l) return; LINKS[designId] = { id: l.id, edit: l.edit || null, view: l.view || null }; saveLinks(); }
  function forget(designId) { if (designId && LINKS[designId]) { delete LINKS[designId]; saveLinks(); } }
  var liveDesign = '';   // the design (its id in this browser) that the open room belongs to
  /* Embedded in another Radii app (Flowbin shows a live design inside a page): ?embed=1 hides the chrome that leaves the design, ?name= is who is working */
  var QS = new URLSearchParams(location.search), EMBED = QS.get('embed') === '1';
  if (QS.get('name')) myName = String(QS.get('name')).trim().slice(0, 24) || myName;
  if (EMBED) document.documentElement.classList.add('embed');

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
        opened = true; retry = 0; liveDesign = P.curId ? P.curId() : ''; if (link) { if (link.edit && !link.view && m.view) link.view = m.view; remember(liveDesign, link); } role = m.role; you = m.you; people = m.people || []; known = {}; Object.keys(m.IMG || {}).forEach(function (k) { known[k] = 1; });
        var d = m.doc; d.cur = 0; d.name = d.name || 'Shared design'; P.setDoc(d, m.IMG || {}); last = snapshot(P.doc());
        document.body.classList.add('live'); document.body.classList.toggle('viewonly', role !== 'edit'); drawPeople(); clearInterval(poll); poll = setInterval(tick, 250); toast(role === 'edit' ? 'You are live! Everyone with the link sees your changes!' : 'You are watching this design live!');
      } else if (m.t === 'ops') applyOps(m.ops);
      else if (m.t === 'people') { people = m.people; drawPeople(); Object.keys(cursors).forEach(function (t) { if (!people.some(function (p) { return p.tab === t; })) { cursors[t].n.remove(); delete cursors[t]; } }); }
      else if (m.t === 'cur') showCursor(m);
      else if (m.t === 'stopped') { left(); toast('The owner turned editing off or removed this design. Your copy stays here!'); }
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
    var old = ws; link = null; liveDesign = ''; role = ''; people = []; clearInterval(poll); ws = null; if (old) { try { old.close(); } catch (e) { } }
    document.body.classList.remove('live', 'viewonly'); Object.keys(cursors).forEach(function (t) { cursors[t].n.remove(); delete cursors[t]; }); drawPeople();
    try { if (/^#\/[dv]\//.test(location.hash)) history.replaceState(null, '', location.pathname + location.search); } catch (e) { }
  }
  // mode "freeze" (the usual way): editing is switched off, and the view link keeps working forever. mode "delete": gone for good, every link stops.
  function stopSharing(mode) {
    if (!link || !link.edit) { toast('Only the person with the edit link can stop sharing!'); return Promise.resolve(); }
    var del = mode === 'delete';
    return fetch(CLOUD + '/api/stop', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: JSON.stringify({ id: link.id, key: link.edit, mode: del ? 'delete' : 'freeze' }) }).then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || 'Failed'); return j; }); }).then(function () { var dsn = liveDesign || (P.curId ? P.curId() : ''), vw = link && link.view; if (del) forget(dsn); else if (vw) { LINKS[dsn] = { id: link.id, edit: null, view: vw }; saveLinks(); } left(); toast(del ? 'Deleted from the cloud! None of the links work anymore, and your design stays here!' : 'Editing is off. The view link keeps working forever, and your design stays here!'); }).catch(function (e) { toast(e.message || 'That did not work!'); });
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
      X.open(anchor, '<h5>Share live</h5><p class="pro-none" style="margin-top:0">Anyone with a link can open this design. Keep the edit link for people you trust. The view link never expires!</p><label>Can edit<input type="text" readonly value="' + edit + '" id="ce"></label><button class="pro-go" data-c="ce">Copy edit link</button><label>Can watch<input type="text" readonly value="' + view + '" id="cv"></label><div class="pro-row"><button data-c="cv">Copy view link</button></div><label>Your name<input type="text" id="mynm" maxlength="24" value="' + esc(myName || '') + '" placeholder="Guest"></label><div class="pro-row"><button id="mynb">Change name</button><button class="pro-danger" id="stpb" title="Turns editing off. The view link keeps working forever.">Stop editing</button></div><div class="pro-row"><button class="pro-danger" id="delb" title="Removes the design from the cloud. Every link stops working.">Delete from the cloud</button></div>', function (p) {
        p.querySelector('#mynb').onclick = function () { rename(p.querySelector('#mynm').value); }; p.querySelector('#mynm').onkeydown = function (e) { if (e.key === 'Enter') rename(e.target.value); };
        p.querySelector('#stpb').onclick = function () { var b = p.querySelector('#stpb'); if (b.dataset.sure) { stopSharing('freeze'); var q = document.querySelector('.pro-pop'); if (q) q.classList.add('out'); } else { b.dataset.sure = '1'; b.textContent = 'Really stop editing? Click again'; setTimeout(function () { if (b) { delete b.dataset.sure; b.textContent = 'Stop editing'; } }, 4000); } };
        p.querySelector('#delb').onclick = function () { var b = p.querySelector('#delb'); if (b.dataset.sure) { stopSharing('delete'); var q = document.querySelector('.pro-pop'); if (q) q.classList.add('out'); } else { b.dataset.sure = '1'; b.textContent = 'Really delete? Every link stops. Click again'; setTimeout(function () { if (b) { delete b.dataset.sure; b.textContent = 'Delete from the cloud'; } }, 5000); } };
        p.querySelectorAll('[data-c]').forEach(function (b) { b.onclick = function () { var v = p.querySelector('#' + b.dataset.c).value; (navigator.clipboard ? navigator.clipboard.writeText(v) : Promise.reject()).then(function () { toast('Link copied!'); }, function () { p.querySelector('#' + b.dataset.c).select(); toast('Press Ctrl C to copy!'); }); }; });
        p.querySelectorAll('input[type=text]').forEach(function (i) { i.onfocus = function () { i.select(); }; });
      });
    }
    var mine = P.curId ? P.curId() : '';
    if (link && liveDesign && liveDesign !== mine) { left(); }   // a room of ANOTHER design must never be shown (or fed) for this one
    if (link && link.edit) { show(link); return; }
    if (link && role !== 'edit') { toast('You can watch this design but not share it!'); return; }
    var kept = LINKS[mine];   // this design was shared before: its own links come back
    if (kept && kept.edit) { askName().then(function () { link = { id: kept.id, key: kept.edit, edit: kept.edit, view: kept.view }; if (ON_CLOUD) { history.replaceState(null, '', '#/d/' + kept.id + '.' + kept.edit); connect(kept.id, kept.edit); show(link); } else { location.href = base() + '#/d/' + kept.id + '.' + kept.edit; } }); return; }
    askName().then(function () {
      var d = P.doc(); toast('Making a live copy...');
      var body = JSON.stringify({ doc: d, IMG: P.IMG() });
      fetch(CLOUD + '/api/new', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: body }).then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || 'Failed'); return j; }); }).then(function (j) {
        link = { id: j.id, key: j.edit, edit: j.edit, view: j.view }; remember(mine, link);
        if (ON_CLOUD) { history.replaceState(null, '', '#/d/' + j.id + '.' + j.edit); connect(j.id, j.edit); show(link); } else { location.href = base() + '#/d/' + j.id + '.' + j.edit; }
      }).catch(function (e) { toast(e.message || 'That did not work!'); });
    });
  }

  /* ----- sharing several designs at once: one live copy for each, then every link in one list ----- */
  var manyStyled = false;
  function manyStyle() {
    if (manyStyled) return; manyStyled = true; var s = document.createElement('style');
    s.textContent = '.pmsh{position:fixed;inset:0;z-index:9999;display:grid;place-items:center;background:rgba(5,10,18,.55);-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px);animation:pmshin .18s ease}@keyframes pmshin{from{opacity:0}}.pmsh-c{width:min(640px,calc(100vw - 24px));max-height:calc(100vh - 40px);overflow:auto;border-radius:18px;padding:18px 20px;background:rgba(24,26,36,.92);color:#eef2f7;border:1px solid rgba(255,255,255,.14);box-shadow:0 30px 80px rgba(0,0,0,.5);font:14px/1.45 system-ui,sans-serif}.pmsh-c h3{margin:0 0 4px;font-size:18px}.pmsh-c p{margin:0 0 12px;color:#aeb8c6}.pmsh-r{display:grid;grid-template-columns:1fr auto auto;gap:8px;align-items:center;padding:8px 0;border-top:1px solid rgba(255,255,255,.08)}.pmsh-r b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.pmsh-r.bad b{color:#ff8a8a}.pmsh-c button{font:inherit;font-weight:600;padding:6px 12px;border-radius:10px;border:1px solid rgba(255,255,255,.16);background:rgba(255,255,255,.07);color:inherit;cursor:pointer}.pmsh-c button:hover{border-color:#ff9b3d}.pmsh-c button.go{background:#ff9b3d;color:#2b1400;border-color:transparent}.pmsh-bar{display:flex;gap:8px;flex-wrap:wrap;margin:12px 0 4px}.pmsh-pg{height:8px;border-radius:99px;background:rgba(255,255,255,.1);overflow:hidden;margin:8px 0}.pmsh-pg i{display:block;height:100%;width:0;background:linear-gradient(90deg,#22d3ee,#ff9b3d);transition:width .2s}';
    document.head.appendChild(s);
  }
  /* items: [{ id, name, doc, IMG }]. done(results) gets [{ id, name, link: { id, edit, view } | null, error }] */
  function shareMany(items, done) {
    manyStyle(); var veil = el('div', 'pmsh'), card = el('div', 'pmsh-c'), results = [], i = 0;
    veil.appendChild(card); document.body.appendChild(veil);
    var close = function () { veil.remove(); };
    veil.addEventListener('pointerdown', function (e) { if (e.target === veil && i >= items.length) close(); });
    card.innerHTML = '<h3>Sharing ' + items.length + ' design' + (items.length === 1 ? '' : 's') + '...</h3><p>Making a live copy of each one.</p><div class="pmsh-pg"><i></i></div><div id="pmsh-now">Starting...</div>';
    function url(l, k) { return base() + '#/' + (k === 'edit' ? 'd' : 'v') + '/' + l.id + '.' + l[k]; }
    function finish() {
      if (done) { try { done(results); } catch (e) { } }
      var ok = results.filter(function (r) { return r.link; });
      card.innerHTML = '<h3>' + ok.length + ' of ' + results.length + ' shared!</h3><p>Everyone with a view link can watch (view links never expire). Keep the edit links for people you trust.</p>';
      results.forEach(function (r) {
        var row = el('div', 'pmsh-r' + (r.link ? '' : ' bad'));
        row.appendChild(el('b', '', esc(r.name)));
        if (r.link) {
          var v = el('button', '', 'Copy view link'), e = el('button', '', 'Copy edit link');
          v.onclick = function () { copy(url(r.link, 'view'), 'View link copied!'); }; e.onclick = function () { copy(url(r.link, 'edit'), 'Edit link copied!'); };
          row.appendChild(v); row.appendChild(e);
        } else { var m = el('span', '', esc(r.error || 'Could not share')); m.style.gridColumn = '2 / 4'; row.appendChild(m); }
        card.appendChild(row);
      });
      var bar = el('div', 'pmsh-bar');
      var allV = el('button', 'go', 'Copy all view links'), allE = el('button', '', 'Copy all edit links'), cl = el('button', '', 'Close');
      allV.onclick = function () { copy(ok.map(function (r) { return r.name + ': ' + url(r.link, 'view'); }).join('\n'), ok.length + ' view links copied!'); };
      allE.onclick = function () { copy(ok.map(function (r) { return r.name + ': ' + url(r.link, 'edit'); }).join('\n'), ok.length + ' edit links copied!'); };
      cl.onclick = close; bar.appendChild(allV); bar.appendChild(allE); bar.appendChild(cl); card.appendChild(bar);
    }
    function copy(t, msg) { (navigator.clipboard ? navigator.clipboard.writeText(t) : Promise.reject()).then(function () { toast(msg); }, function () { prompt('Copy this:', t); }); }
    function next() {
      if (i >= items.length) { finish(); return; }
      var it = items[i++], pg = card.querySelector('.pmsh-pg i'), now = card.querySelector('#pmsh-now');
      if (pg) pg.style.width = Math.round((i - 1) / items.length * 100) + '%'; if (now) now.textContent = 'Sharing ' + (it.name || 'a design') + ' (' + i + ' of ' + items.length + ')';
      fetch(CLOUD + '/api/new', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: JSON.stringify({ doc: it.doc, IMG: it.IMG || {} }) })
        .then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || 'Failed'); return j; }); })
        .then(function (j) { remember(it.id, { id: j.id, edit: j.edit, view: j.view }); results.push({ id: it.id, name: it.name || 'Untitled design', link: { id: j.id, edit: j.edit, view: j.view } }); next(); })
        .catch(function (e) { results.push({ id: it.id, name: it.name || 'Untitled design', link: null, error: e.message }); next(); });
    }
    next();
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
  /* another design was opened (from Home, New, a file...): the live room stays with ITS design, and the newly opened design brings its own links back (and its own live room) */
  window.addEventListener('pally-design', function (ev) {
    var id = ev.detail && ev.detail.id; if (!id) return;
    if (ws && liveDesign && id !== liveDesign) left();
    var kept = LINKS[id];
    if (kept && !ws && !link && (kept.edit || kept.view)) { var key = kept.edit || kept.view; link = { id: kept.id, key: key, edit: kept.edit || null, view: kept.view || null }; askName().then(function () { if (link && link.id === kept.id) connect(kept.id, key); }); }
  });
  setTimeout(fromHash, 60);
    window.PallyLive = { share: share, shareMany: shareMany, stop: stopSharing, rename: rename, namePanel: namePanel, isShared: function () { return !!(link && link.edit); } };
})();
