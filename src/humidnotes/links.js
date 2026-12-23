// Humidnotes links and navigation (Unlicense / CC0): the Obsidian-style things.
//   [[Note]] [[Note|shown words]] [[Note#Heading]] and ![[Note]] (shows that note inside this one), backlinks and unlinked mentions,
//   a graph of all notes, the quick switcher (Ctrl+O), the command palette (Ctrl+P), daily notes, random note, [[ suggestions while you type,
//   and renaming a note keeps the links to it working.
(function () {
  'use strict';
  var H = null, K = null;
  var WL = /(!?)\[\[([^\[\]\n|#]+?)(?:#([^\[\]\n|]+))?(?:\|([^\[\]\n]+))?\]\]/g;
  var esc = function (s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); };
  var norm = function (s) { return String(s).trim().toLowerCase().replace(/\s+/g, ' '); };
  var live = function () { return H.state().notes.filter(function (n) { return !n.trashed; }); };

  // ---------- reading the links ----------
  function stripCode(text) {
    var fence = false;
    return text.split('\n').map(function (l) { if (/^\s*(```|~~~)/.test(l)) { fence = !fence; return ''; } return fence ? '' : l.replace(/`[^`\n]*`/g, function (m) { return ' '.repeat(m.length); }); }).join('\n');
  }
  function parse(text) { var out = [], m; WL.lastIndex = 0; var t = stripCode(text); while ((m = WL.exec(t))) out.push({ embed: !!m[1], name: m[2].trim(), heading: (m[3] || '').trim(), alias: (m[4] || '').trim(), at: m.index, len: m[0].length }); return out; }
  var cache = null, ckey = '';
  function index() {
    var S = H.state(), k = S.notes.length + ':' + S.notes.reduce(function (a, n) { return a + n.updated + (n.trashed ? 7 : 0) + n.title.length; }, 0);
    if (cache && ckey === k) return cache;
    var by = new Map(), out = new Map(), back = new Map(), ghost = new Map();
    live().forEach(function (n) { var t = norm(H.titleOf(n)); if (!by.has(t)) by.set(t, n); });
    live().forEach(function (n) {
      var seen = new Set(), list = [];
      parse(n.body).forEach(function (l) {
        var tgt = by.get(norm(l.name)) || null;
        list.push({ link: l, to: tgt });
        if (tgt) { if (tgt.id !== n.id) { var b = back.get(tgt.id) || []; if (!seen.has(tgt.id)) { b.push({ from: n, link: l }); back.set(tgt.id, b); seen.add(tgt.id); } } }
        else { var g = ghost.get(norm(l.name)) || { name: l.name, from: [] }; if (g.from.indexOf(n.id) < 0) g.from.push(n.id); ghost.set(norm(l.name), g); }
      });
      out.set(n.id, list);
    });
    cache = { by: by, out: out, back: back, ghost: ghost }; ckey = k; return cache;
  }
  var resolve = function (name) { return index().by.get(norm(name)) || null; };

  // ---------- showing links inside notes ----------
  var PH = /\u27e6wl(\d+)\u27e7/;
  function transform(text, found, depth, seen) {
    var fence = false;
    return text.split('\n').map(function (line) {
      if (/^\s*(```|~~~)/.test(line)) { fence = !fence; return line; }
      if (fence) return line;
      var em = /^\s*!\[\[([^\[\]\n|#]+?)(?:#([^\[\]\n|]+))?(?:\|[^\[\]\n]*)?\]\]\s*$/.exec(line);
      if (em) {
        var n = resolve(em[1]);
        if (n && depth < 2 && !seen.has(n.id)) {
          var s2 = new Set(seen); s2.add(n.id);
          var body = transform(n.body, found, depth + 1, s2).replace(/\s+$/, ''), hasFence = /^\s*(```|~~~|::)/m.test(body);
          var head = '-# ' + H.titleOf(n);
          return head + '\n\n' + (hasFence ? body : body.split('\n').map(function (l) { return l ? '> ' + l : '>'; }).join('\n')) + '\n';
        }
      }
      return line.split(/(`[^`\n]*`)/).map(function (seg, i) {
        if (i % 2) return seg;
        return seg.replace(WL, function (all, bang, name, heading, alias) { found.push({ name: name.trim(), heading: (heading || '').trim(), alias: (alias || '').trim() }); return '\u27e6wl' + (found.length - 1) + '\u27e7'; });
      }).join('');
    }).join('\n');
  }
  function anchorHtml(d) {
    var tgt = resolve(d.name), label = d.alias || (d.heading ? d.name + ' > ' + d.heading : d.name);
    return '<a class="hn-wl' + (tgt ? '' : ' new') + '" href="#" data-wl="' + esc(d.name) + '"' + (d.heading ? ' data-h="' + esc(d.heading) + '"' : '') + ' title="' + (tgt ? 'Open ' + esc(H.titleOf(tgt)) : 'Not written yet. Click to create it') + '">' + esc(label) + '</a>';
  }
  function wrapRender() {
    K = window.HNKeydown; if (!K || K.__wl) return; K.__wl = 1;
    var r0 = K.render;
    K.render = function (text, o) {
      var found = [], t = String(text);
      if (t.indexOf('[[') >= 0) t = transform(t, found, 0, new Set());
      return r0.call(K, t, o).then(function (out) {
        if (!found.length) return out;
        var w = document.createTreeWalker(out, NodeFilter.SHOW_TEXT), hits = [], n;
        while ((n = w.nextNode())) if (PH.test(n.nodeValue)) hits.push(n);
        hits.forEach(function (tn) {
          var html = esc(tn.nodeValue).replace(/\u27e6wl(\d+)\u27e7/g, function (all, i) { return found[+i] ? anchorHtml(found[+i]) : all; });
          var sp = document.createElement('span'); sp.innerHTML = html; tn.replaceWith.apply(tn, Array.from(sp.childNodes));
        });
        return out;
      });
    };
  }
  // the same link as one small piece of page, for the inline editor
  function inline(raw) { var m = /^\[\[([^\[\]\n|#]+?)(?:#([^\[\]\n|]+))?(?:\|([^\[\]\n]+))?\]\]$/.exec(raw); if (!m) return ''; return anchorHtml({ name: m[1].trim(), heading: (m[2] || '').trim(), alias: (m[3] || '').trim() }); }

  // ---------- going to notes ----------
  function makeNote(title, nb, body) {
    var S = H.state(), now = Date.now();
    if (!S.notebooks.length) S.notebooks.push({ id: H.uid(), name: 'My notes', color: '#3fbfa8' });
    var n = { id: H.uid(), title: title, body: body || '', nb: nb || S.notebooks[0].id, tags: [], pinned: false, created: now, updated: now, trashed: 0 };
    S.notes.unshift(n); H.save(); return n;
  }
  function openId(id, newTab) { var S = H.state(); if (!S.ui.view || S.ui.view === 'trash') S.ui.view = 'all'; if (H.open) H.open(id, newTab); else { S.ui.sel = id; H.save(); H.drawAll(); H.pane('ed'); } H.drawAll(); H.pane('ed'); }
  function jump(n, heading) {
    if (!heading) return;
    setTimeout(function () {
      var pos = 0, hit = -1, hl = 0;
      n.body.split('\n').some(function (l) { var m = /^#{1,6}=? (.+)$/.exec(l); if (m && norm(m[1].replace(/#[A-Z]{1,2}#|[*`]/g, '')) === norm(heading)) { hit = pos; hl = m[1].length; return true; } pos += l.length + 1; return false; });
      if (hit < 0) return;
      var S = H.state();
      if (S.ui.mode === 'visual' && window.HNVisual) window.HNVisual.goto(hit, hl + 2);
      else if (S.ui.mode === 'source') { var ta = document.getElementById('body'); if (ta) { ta.focus(); ta.setSelectionRange(hit, hit + hl + 2); var lh = parseFloat(getComputedStyle(ta).lineHeight) || 24; ta.scrollTop = Math.max(0, n.body.slice(0, hit).split('\n').length * lh - 80); H.paintHl(); } }
      else { var hs = document.querySelectorAll('#read h1, #read h2, #read h3, #read h4, #read h5, #read h6'); for (var i = 0; i < hs.length; i++) if (norm(hs[i].textContent) === norm(heading)) { hs[i].scrollIntoView({ block: 'start' }); break; } }
    }, 350);
  }
  function follow(name, heading, newTab) {
    var n = resolve(name), cur = H.note(H.state().ui.sel);
    if (!n) { n = makeNote(name.trim(), cur ? cur.nb : null, ''); H.toast('Made a new note called ' + name.trim() + '!'); }
    openId(n.id, newTab); jump(n, heading);
  }
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('a.hn-wl');
    if (a) {
      if (a.closest('#vrich') && !(e.metaKey || e.ctrlKey)) return;      // a plain click while writing edits the link
      e.preventDefault(); e.stopPropagation(); follow(a.dataset.wl, a.dataset.h || '', e.metaKey || e.ctrlKey); return;
    }
    var go = e.target.closest && e.target.closest('[data-wlo]');
    if (go) { e.preventDefault(); openId(go.dataset.wlo, e.metaKey || e.ctrlKey); return; }
    var mk = e.target.closest && e.target.closest('[data-wlnew]');
    if (mk) { e.preventDefault(); follow(mk.dataset.wlnew, '', false); }
  }, true);

  // ---------- the Links panel (backlinks, unlinked mentions, outgoing) ----------
  function mentions(n) {
    var t = H.titleOf(n), low = norm(t); if (low.length < 3) return [];
    var rx = new RegExp('(^|[^\\w\\[])' + t.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '(?![\\w\\]])', 'i'), out = [];
    live().forEach(function (o) { if (o.id === n.id) return; var body = stripCode(o.body).replace(WL, ' '); var m = rx.exec(body); if (m) { var s = Math.max(0, m.index - 30); out.push({ note: o, ctx: body.slice(s, m.index + t.length + 50).replace(/\s+/g, ' ').trim() }); } });
    return out;
  }
  function snippet(note, link) { var line = note.body.slice(Math.max(0, note.body.lastIndexOf('\n', link.at) + 1)).split('\n')[0]; return line.replace(/^[#>*\-+.~=\s]+/, '').slice(0, 110); }
  function panelHtml(n) {
    var ix = index(), back = ix.back.get(n.id) || [], out = (ix.out.get(n.id) || []), mine = mentions(n);
    var row = function (id, title, sub) { return '<button class="lk" data-wlo="' + id + '"><b>' + esc(title) + '</b>' + (sub ? '<small>' + esc(sub) + '</small>' : '') + '</button>'; };
    var seen = new Set(), outs = out.filter(function (o) { var k = norm(o.link.name); if (seen.has(k)) return false; seen.add(k); return true; });
    return '<div class="rh">Backlinks <span class="cnt">' + back.length + '</span></div>' + (back.length ? back.map(function (b) { return row(b.from.id, H.titleOf(b.from), snippet(b.from, b.link)); }).join('') : '<div class="emp pad">No note links here yet. Write [[' + esc(H.titleOf(n)) + ']] in another note!</div>') +
      '<div class="rh">Links in this note <span class="cnt">' + outs.length + '</span></div>' + (outs.length ? outs.map(function (o) { return o.to ? row(o.to.id, H.titleOf(o.to), o.link.heading ? '# ' + o.link.heading : '') : '<button class="lk ghost" data-wlnew="' + esc(o.link.name) + '"><b>' + esc(o.link.name) + '</b><small>Not written yet. Click to create</small></button>'; }).join('') : '<div class="emp pad">This note does not link anywhere. Try [[ and pick a note!</div>') +
      '<div class="rh">Unlinked mentions <span class="cnt">' + mine.length + '</span></div>' + (mine.length ? mine.slice(0, 30).map(function (m) { return row(m.note.id, H.titleOf(m.note), m.ctx); }).join('') : '<div class="emp pad">Nobody mentions this title without a link.</div>');
  }

  // ---------- quick switcher and command palette ----------
  function score(q, t) {
    q = q.toLowerCase(); t = t.toLowerCase(); if (!q) return 1; var i = t.indexOf(q); if (i >= 0) return 1000 - i + (i === 0 ? 200 : 0) - t.length * 0.1;
    var qi = 0, s = 0, last = -2; for (var k = 0; k < t.length && qi < q.length; k++) if (t[k] === q[qi]) { s += last === k - 1 ? 6 : 2; last = k; qi++; } return qi === q.length ? s : -1;
  }
  function picker(opts) {       // a search box over a list; opts: placeholder, items(q) -> [{label, sub, run, kind}], onEmpty(q)
    var sh = H.dialog('<div class="hn-pick"><input type="text" class="pk-in" placeholder="' + esc(opts.placeholder) + '" aria-label="' + esc(opts.placeholder) + '" spellcheck="false" autocomplete="off"><div class="pk-list" role="listbox"></div><div class="pk-foot">' + (opts.foot || 'Up and down to choose, Enter to open, Esc to close') + '</div></div>');
    sh.classList.add('pk-shade'); var inp = sh.querySelector('.pk-in'), list = sh.querySelector('.pk-list'), items = [], sel = 0;
    function draw() {
      items = opts.items(inp.value.trim()).slice(0, 60); if (sel >= items.length) sel = Math.max(0, items.length - 1);
      list.innerHTML = items.length ? items.map(function (it, i) { return '<button class="pk-it' + (i === sel ? ' on' : '') + '" data-i="' + i + '" role="option"><span class="pk-l">' + esc(it.label) + '</span>' + (it.sub ? '<span class="pk-s">' + esc(it.sub) + '</span>' : '') + (it.key ? '<kbd>' + esc(it.key) + '</kbd>' : '') + '</button>'; }).join('') : '<div class="pk-none">' + esc(opts.none || 'Nothing matches') + '</div>';
      var on = list.querySelector('.on'); if (on) on.scrollIntoView({ block: 'nearest' });
    }
    function run(i, alt) { var it = items[i]; if (!it) return; H.closeAll(); it.run(alt); }
    inp.addEventListener('input', function () { sel = 0; draw(); });
    inp.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowDown') { e.preventDefault(); sel = Math.min(items.length - 1, sel + 1); draw(); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); sel = Math.max(0, sel - 1); draw(); }
      else if (e.key === 'Enter') { e.preventDefault(); run(sel, e.metaKey || e.ctrlKey); }
      else if (e.key === 'Escape') { e.preventDefault(); H.closeAll(); }
    });
    list.addEventListener('click', function (e) { var b = e.target.closest('.pk-it'); if (b) run(+b.dataset.i, e.metaKey || e.ctrlKey); });
    draw(); inp.focus();
  }
  function switcher() {
    picker({
      placeholder: 'Find or create a note...', none: 'No note by that name', foot: 'Enter opens, Ctrl+Enter opens in a new tab, and with no match Enter makes the note',
      items: function (q) {
        var S = H.state(), nbn = function (id) { var b = S.notebooks.filter(function (x) { return x.id === id; })[0]; return b ? b.name : ''; };
        var r = live().map(function (n) { var t = H.titleOf(n); return { n: n, s: score(q, t) + (n.id === S.ui.sel ? -5 : 0), t: t }; }).filter(function (x) { return x.s >= 0; }).sort(function (a, b) { return b.s - a.s || b.n.updated - a.n.updated; })
          .map(function (x) { return { label: x.t, sub: nbn(x.n.nb), run: function (alt) { openId(x.n.id, alt); } }; });
        if (q && !resolve(q)) r.push({ label: 'Create "' + q + '"', sub: 'New note', run: function () { follow(q, '', false); } });
        return r;
      },
    });
  }
  var commands = [];
  function cmd(name, run, key) { commands.push({ label: name, run: run, key: key || '' }); }
  function palette() {
    picker({
      placeholder: 'Type a command...', none: 'No command like that', foot: 'Enter runs the command',
      items: function (q) { return commands.map(function (c) { return { c: c, s: score(q, c.label) }; }).filter(function (x) { return x.s >= 0; }).sort(function (a, b) { return b.s - a.s; }).map(function (x) { return { label: x.c.label, key: x.c.key, run: x.c.run }; }); },
    });
  }

  // ---------- daily notes, random note ----------
  function pad(n) { return (n < 10 ? '0' : '') + n; }
  function today() { var d = new Date(); return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
  function daily() {
    var S = H.state(), t = today(), n = live().filter(function (x) { return x.title.trim() === t; })[0];
    if (!n) {
      var nb = S.notebooks.filter(function (b) { return b.name === 'Daily notes'; })[0];
      if (!nb) { nb = { id: H.uid(), name: 'Daily notes', color: '#f2b84b' }; S.notebooks.push(nb); }
      var yest = new Date(Date.now() - 86400000), yt = yest.getFullYear() + '-' + pad(yest.getMonth() + 1) + '-' + pad(yest.getDate());
      n = makeNote(t, nb.id, '## Plan\n\n* \n\n## Notes\n\n\n## Done\n\n* \n\n-# Yesterday: [[' + yt + ']]\n'); H.toast('Started today\'s note!');
    }
    openId(n.id, false);
  }
  function random() { var l = live(); if (!l.length) return; var cur = H.state().ui.sel, c = l.filter(function (n) { return n.id !== cur; }); var n = (c.length ? c : l)[Math.floor(Math.random() * (c.length ? c.length : l.length))]; openId(n.id, false); }

  // ---------- the graph ----------
  function graph() {
    var S = H.state(), ix = index(), cur = H.note(S.ui.sel);
    var sh = H.dialog('<div class="hn-graph"><div class="gr-bar"><b>Graph</b><input type="text" class="gr-q" placeholder="Filter by title" spellcheck="false"><label><input type="checkbox" class="gr-loc"> Only around this note</label><label><input type="checkbox" class="gr-orph" checked> Lone notes</label><label><input type="checkbox" class="gr-ghost" checked> Not written yet</label><span class="sp"></span><button class="btn" data-x>Close</button></div><canvas class="gr-cv" aria-label="Graph of your notes"></canvas><div class="gr-tip"></div></div>');
    sh.classList.add('gr-shade'); var cv = sh.querySelector('canvas'), ctx = cv.getContext('2d'), tip = sh.querySelector('.gr-tip');
    var q = sh.querySelector('.gr-q'), loc = sh.querySelector('.gr-loc'), orph = sh.querySelector('.gr-orph'), gh = sh.querySelector('.gr-ghost');
    var nodes = [], edges = [], view = { x: 0, y: 0, k: 1 }, hover = null, drag = null, panning = null, heat = 1, raf = 0, dead = false, W = 0, Hh = 0, dpr = Math.min(2, window.devicePixelRatio || 1);
    var color = function (nb) { var b = S.notebooks.filter(function (x) { return x.id === nb; })[0]; return b ? b.color : '#3fbfa8'; };
    var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
    function build() {
      var keep = new Map(), ql = q.value.trim().toLowerCase();
      var all = live().map(function (n) { return { id: n.id, note: n, label: H.titleOf(n), c: color(n.nb), deg: 0, ghost: false, x: 0, y: 0, vx: 0, vy: 0 }; });
      var ghosts = gh.checked ? Array.from(ix.ghost.values()).map(function (g) { return { id: 'g:' + norm(g.name), label: g.name, c: '#8a948f', deg: 0, ghost: true, x: 0, y: 0, vx: 0, vy: 0 }; }) : [];
      var pool = all.concat(ghosts), byId = new Map(pool.map(function (x) { return [x.id, x]; })), es = [];
      all.forEach(function (n) { (ix.out.get(n.id) || []).forEach(function (o) { var t = o.to ? byId.get(o.to.id) : byId.get('g:' + norm(o.link.name)); if (t && t !== n && !es.some(function (e) { return e.a === n && e.b === t; })) { es.push({ a: n, b: t }); n.deg++; t.deg++; } }); });
      var ns = pool;
      if (loc.checked && cur) { var c0 = byId.get(cur.id), near = new Set([c0]); es.forEach(function (e) { if (e.a === c0) near.add(e.b); if (e.b === c0) near.add(e.a); }); var near2 = new Set(near); es.forEach(function (e) { if (near.has(e.a)) near2.add(e.b); if (near.has(e.b)) near2.add(e.a); }); ns = pool.filter(function (x) { return near2.has(x); }); }
      if (!orph.checked) ns = ns.filter(function (x) { return x.deg > 0; });
      if (ql) ns = ns.filter(function (x) { return x.label.toLowerCase().indexOf(ql) >= 0; });
      var set = new Set(ns); es = es.filter(function (e) { return set.has(e.a) && set.has(e.b); });
      var old = new Map(nodes.map(function (x) { return [x.id, x]; }));
      ns.forEach(function (x, i) { var o = old.get(x.id); if (o) { x.x = o.x; x.y = o.y; } else { var a = i * 2.399, r = 30 + 14 * Math.sqrt(i); x.x = Math.cos(a) * r; x.y = Math.sin(a) * r; } x.r = 5 + Math.min(14, Math.sqrt(x.deg) * 3.2); });
      nodes = ns; edges = es; heat = 1; for (var it = 0; it < 160; it++) step(); heat = 0.35; fit(); kick();
    }
    function fit() {
      if (!nodes.length || !W) return; var x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
      nodes.forEach(function (x) { x0 = Math.min(x0, x.x); x1 = Math.max(x1, x.x); y0 = Math.min(y0, x.y); y1 = Math.max(y1, x.y); });
      var k = Math.min(2, Math.max(0.3, Math.min((W - 140) / Math.max(40, x1 - x0), (Hh - 140) / Math.max(40, y1 - y0))));
      view.k = k; view.x = -((x0 + x1) / 2) * k; view.y = -((y0 + y1) / 2) * k;
    }
    function step() {
      var n = nodes.length, i, j, a, b, dx, dy, d2, f, e;
      for (i = 0; i < n; i++) { a = nodes[i]; for (j = i + 1; j < n; j++) { b = nodes[j]; dx = a.x - b.x; dy = a.y - b.y; d2 = dx * dx + dy * dy + 0.5; if (d2 > 90000) continue; f = 2600 / d2; a.vx += dx * f; a.vy += dy * f; b.vx -= dx * f; b.vy -= dy * f; } }
      for (i = 0; i < edges.length; i++) { e = edges[i]; dx = e.b.x - e.a.x; dy = e.b.y - e.a.y; var d = Math.sqrt(dx * dx + dy * dy) + 0.01, k = (d - 70) * 0.018; e.a.vx += dx / d * k; e.a.vy += dy / d * k; e.b.vx -= dx / d * k; e.b.vy -= dy / d * k; }
      for (i = 0; i < n; i++) { a = nodes[i]; a.vx -= a.x * 0.006; a.vy -= a.y * 0.006; if (a === drag) { a.vx = 0; a.vy = 0; continue; } a.vx *= 0.82; a.vy *= 0.82; a.x += a.vx * heat; a.y += a.vy * heat; }
      heat = Math.max(0.02, heat * 0.985);
    }
    function size() { var r = cv.getBoundingClientRect(); W = r.width; Hh = r.height; cv.width = Math.round(W * dpr); cv.height = Math.round(Hh * dpr); }
    var toS = function (x, y) { return [(x * view.k) + W / 2 + view.x, (y * view.k) + Hh / 2 + view.y]; }, toW = function (sx, sy) { return [(sx - W / 2 - view.x) / view.k, (sy - Hh / 2 - view.y) / view.k]; };
    var cs = getComputedStyle(document.body), ink = cs.getPropertyValue('--ink').trim() || '#eee', mute = cs.getPropertyValue('--mute').trim() || '#999';
    function draw() {
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0); ctx.clearRect(0, 0, W, Hh);
      var near = new Set(); if (hover) { near.add(hover); edges.forEach(function (e) { if (e.a === hover) near.add(e.b); if (e.b === hover) near.add(e.a); }); }
      ctx.lineWidth = 1;
      edges.forEach(function (e) { var p = toS(e.a.x, e.a.y), r = toS(e.b.x, e.b.y), on = hover && (e.a === hover || e.b === hover); ctx.strokeStyle = on ? ink : mute; ctx.globalAlpha = hover ? (on ? 0.9 : 0.08) : 0.35; ctx.beginPath(); ctx.moveTo(p[0], p[1]); ctx.lineTo(r[0], r[1]); ctx.stroke(); });
      nodes.forEach(function (x) {
        var p = toS(x.x, x.y), dim = hover && !near.has(x), r = x.r * Math.max(0.6, Math.min(2, view.k));
        ctx.globalAlpha = dim ? 0.15 : 1; ctx.fillStyle = x.c; ctx.beginPath(); ctx.arc(p[0], p[1], r, 0, 6.2832); ctx.fill();
        if (x.ghost) { ctx.strokeStyle = mute; ctx.setLineDash([3, 3]); ctx.beginPath(); ctx.arc(p[0], p[1], r + 2, 0, 6.2832); ctx.stroke(); ctx.setLineDash([]); }
        if (cur && x.id === cur.id) { ctx.strokeStyle = ink; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(p[0], p[1], r + 4, 0, 6.2832); ctx.stroke(); ctx.lineWidth = 1; }
        if (!dim && (view.k > 0.75 || x === hover || x.deg > 2 || nodes.length < 40)) { ctx.fillStyle = ink; ctx.globalAlpha = (x === hover ? 1 : 0.8) * (dim ? 0.2 : 1); ctx.font = (x === hover ? '600 13px' : '12px') + ' system-ui, sans-serif'; ctx.textAlign = 'center'; ctx.fillText(x.label.slice(0, 40), p[0], p[1] + r + 14); }
      });
      ctx.globalAlpha = 1;
    }
    function kick() { if (!raf && !dead) raf = requestAnimationFrame(loop); }
    function loop() { raf = 0; if (dead) return; if (reduce) { for (var i = 0; i < 300; i++) step(); heat = 0.02; } else step(); draw(); if (heat > 0.03 || drag) raf = requestAnimationFrame(loop); }
    var pick = function (sx, sy) { var w = toW(sx, sy), best = null, bd = 1e9; nodes.forEach(function (x) { var dx = x.x - w[0], dy = x.y - w[1], d = Math.sqrt(dx * dx + dy * dy), rr = Math.max(8, x.r) / Math.max(0.6, Math.min(2, view.k)) + 4; if (d < rr && d < bd) { best = x; bd = d; } }); return best; };
    var pos = function (e) { var r = cv.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
    cv.addEventListener('pointerdown', function (e) { var p = pos(e), x = pick(p[0], p[1]); cv.setPointerCapture(e.pointerId); if (x) { drag = { x: x, moved: false, sx: p[0], sy: p[1] }; heat = Math.max(heat, 0.4); kick(); } else panning = { sx: p[0], sy: p[1], vx: view.x, vy: view.y }; });
    cv.addEventListener('pointermove', function (e) {
      var p = pos(e);
      if (drag) { var w = toW(p[0], p[1]); if (Math.hypot(p[0] - drag.sx, p[1] - drag.sy) > 4) drag.moved = true; drag.x.x = w[0]; drag.x.y = w[1]; heat = Math.max(heat, 0.3); kick(); }
      else if (panning) { view.x = panning.vx + p[0] - panning.sx; view.y = panning.vy + p[1] - panning.sy; draw(); }
      else { var h = pick(p[0], p[1]); if (h !== hover) { hover = h; cv.style.cursor = h ? 'pointer' : 'grab'; tip.textContent = h ? h.label + (h.ghost ? ' (not written yet)' : '') + ' - ' + h.deg + ' link' + (h.deg === 1 ? '' : 's') : ''; draw(); } }
    });
    cv.addEventListener('pointerup', function () { if (drag && !drag.moved) { var x = drag.x; H.closeAll(); if (x.ghost) follow(x.label, '', false); else openId(x.id, false); } drag = null; panning = null; });
    cv.addEventListener('wheel', function (e) { e.preventDefault(); var p = pos(e), w = toW(p[0], p[1]), k = Math.max(0.25, Math.min(4, view.k * (e.deltaY < 0 ? 1.12 : 0.89))); view.k = k; view.x = p[0] - W / 2 - w[0] * k; view.y = p[1] - Hh / 2 - w[1] * k; draw(); }, { passive: false });
    [q, loc, orph, gh].forEach(function (el) { el.addEventListener('input', build); el.addEventListener('change', build); });
    sh.addEventListener('click', function (e) { if (e.target.closest('[data-x]')) H.closeAll(); });
    new MutationObserver(function () { if (!document.body.contains(sh)) { dead = true; cancelAnimationFrame(raf); } }).observe(document.body, { childList: true, subtree: true });
    size(); build(); addEventListener('resize', function () { if (!dead) { size(); draw(); } });
  }

  // ---------- [[ suggestions while typing ----------
  var sug = null;
  function closeSug() { if (sug) { sug.el.remove(); sug = null; } }
  function caretXY(ta) {            // where the caret is inside a text box (a hidden copy of the box tells us)
    var m = document.createElement('div'), cs = getComputedStyle(ta), r = ta.getBoundingClientRect();
    ['fontFamily', 'fontSize', 'lineHeight', 'letterSpacing', 'paddingTop', 'paddingLeft', 'paddingRight', 'paddingBottom', 'borderWidth', 'tabSize', 'whiteSpace', 'overflowWrap', 'wordBreak'].forEach(function (p) { m.style[p] = cs[p]; });
    m.style.position = 'fixed'; m.style.visibility = 'hidden'; m.style.left = r.left + 'px'; m.style.top = r.top + 'px'; m.style.width = r.width + 'px'; m.style.boxSizing = 'border-box';
    m.textContent = ta.value.slice(0, ta.selectionStart); var s = document.createElement('span'); s.textContent = '.'; m.append(s); document.body.append(m);
    var sr = s.getBoundingClientRect(), out = { x: sr.left, y: sr.bottom - ta.scrollTop }; m.remove(); return out;
  }
  function trigger(target) {
    var text, caret, rich = target.id === 'vrich', V = window.HNVisual;
    if (rich) { if (!V || !V.blockText) return closeSug(); text = V.blockText(); caret = V.blockCaret(); } else { text = target.value; caret = target.selectionStart; }
    if (text == null || caret == null) return closeSug();
    var before = text.slice(0, caret), m = /\[\[([^\[\]\n|#]*)$/.exec(before);
    if (!m) return closeSug();
    var q = m[1], list = live().map(function (n) { return { n: n, s: score(q, H.titleOf(n)) }; }).filter(function (x) { return x.s >= 0 && n_ok(x.n); }).sort(function (a, b) { return b.s - a.s; }).slice(0, 8);
    function n_ok(n) { return n.id !== H.state().ui.sel; }
    if (!list.length) return closeSug();
    var at = rich ? V.caretRect() : (function () { var c = caretXY(target); return { x: c.x, y: c.y }; })();
    if (!at) return closeSug();
    if (!sug) { var el = document.createElement('div'); el.className = 'hn-sug'; document.body.append(el); sug = { el: el, i: 0 }; }
    sug.list = list.map(function (x) { return H.titleOf(x.n); }); sug.start = caret - q.length; sug.caret = caret; sug.target = target; sug.i = Math.min(sug.i, sug.list.length - 1);
    sug.el.innerHTML = sug.list.map(function (t, i) { return '<button class="' + (i === sug.i ? 'on' : '') + '" data-i="' + i + '">' + esc(t) + '</button>'; }).join('');
    sug.el.style.left = Math.min(innerWidth - 260, at.x) + 'px'; sug.el.style.top = Math.min(innerHeight - 260, at.y + 6) + 'px';
  }
  function accept(i) {
    if (!sug) return; var title = sug.list[i], t = sug.target, rich = t.id === 'vrich', V = window.HNVisual;
    var text = rich ? V.blockText() : t.value, tail = text.slice(sug.caret, sug.caret + 2) === ']]' ? 2 : 0, ins = title + ']]';
    if (rich) V.blockReplace(sug.start, sug.caret + tail, ins);
    else { t.focus(); t.setRangeText(ins, sug.start, sug.caret + tail, 'end'); t.dispatchEvent(new Event('input', { bubbles: true })); }
    closeSug();
  }
  document.addEventListener('input', function (e) { var t = e.target; if (t && (t.id === 'body' || t.id === 'vbody' || t.id === 'vrich')) setTimeout(function () { trigger(t); }, 0); }, true);
  document.addEventListener('keydown', function (e) {
    if (!sug) return;
    if (e.key === 'ArrowDown') { e.preventDefault(); e.stopPropagation(); sug.i = (sug.i + 1) % sug.list.length; trigger(sug.target); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); e.stopPropagation(); sug.i = (sug.i + sug.list.length - 1) % sug.list.length; trigger(sug.target); }
    else if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); e.stopPropagation(); accept(sug.i); }
    else if (e.key === 'Escape') { e.stopPropagation(); closeSug(); }
  }, true);
  document.addEventListener('mousedown', function (e) { if (sug) { var b = e.target.closest && e.target.closest('.hn-sug button'); if (b) { e.preventDefault(); accept(+b.dataset.i); } else closeSug(); } }, true);

  // ---------- renaming keeps links working ----------
  document.addEventListener('focusin', function (e) { if (e.target && e.target.id === 'title') e.target.dataset.old = e.target.value; });
  document.addEventListener('change', function (e) {
    var t = e.target; if (!t || t.id !== 'title') return;
    var old = (t.dataset.old || '').trim(), nw = t.value.trim(); t.dataset.old = t.value; if (!old || !nw || old === nw) return;
    var rx = new RegExp('\\[\\[' + old.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '(?=[\\]|#])', 'gi'), n = 0;
    H.state().notes.forEach(function (o) { if (o.id === H.state().ui.sel) return; var nb = o.body.replace(rx, function () { return '[[' + nw; }); if (nb !== o.body) { o.body = nb; H.touch(o); n++; } });
    if (n) { cache = null; H.toast('Updated the links in ' + n + ' note' + (n === 1 ? '' : 's') + '!'); H.drawList(); }
  });

  // ---------- keys, ribbon buttons, commands ----------
  document.addEventListener('keydown', function (e) {
    var mod = e.metaKey || e.ctrlKey; if (!mod || e.altKey) return; var k = e.key.toLowerCase();
    if (k === 'o' && !e.shiftKey) { e.preventDefault(); e.stopImmediatePropagation(); switcher(); }
    else if (k === 'p' && !e.shiftKey) { e.preventDefault(); e.stopImmediatePropagation(); palette(); }
    else if (k === 'g' && e.shiftKey) { e.preventDefault(); e.stopImmediatePropagation(); graph(); }
    else if (k === 'f' && e.shiftKey) { e.preventDefault(); e.stopImmediatePropagation(); var r = document.querySelector('[data-r=find]'); if (r) r.click(); else { var q = document.getElementById('q'); if (q) q.focus(); } }
    else if (k === 'd' && e.shiftKey) { e.preventDefault(); e.stopImmediatePropagation(); daily(); }
  }, true);
  document.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('[data-r]'); if (!b) return; var k = b.dataset.r;
    if (k === 'graph') graph(); else if (k === 'daily') daily(); else if (k === 'switch') switcher(); else if (k === 'cmd') palette(); else if (k === 'random') random();
  });
  function mode(m) { return function () { var S = H.state(); S.ui.mode = m; H.save(); H.drawPage(true); }; }
  function setupCommands() {
    var click = function (sel) { return function () { var b = document.querySelector(sel); if (b) b.click(); }; };
    cmd('Quick switcher: open or create a note', switcher, 'Ctrl+O'); cmd('Open today\'s daily note', daily, 'Ctrl+Shift+D'); cmd('Open a random note', random);
    cmd('Open the graph of all notes', graph, 'Ctrl+Shift+G'); cmd('New note', function () { H.newNote(); }, 'Ctrl+N');
    cmd('Visual mode', mode('visual')); cmd('View mode', mode('view')); cmd('Source mode', mode('source'), 'Ctrl+/');
    cmd('Search all notes', click('[data-r=find]'), 'Ctrl+Shift+F'); cmd('Toggle the left sidebar', click('[data-r=left]')); cmd('Toggle the right sidebar', click('[data-r=right]'));
    cmd('Show tags', click('[data-r=tags]')); cmd('Focus mode', click('[data-a=focus]')); cmd('Version history of this note', function () { var b = document.querySelector('[data-a=hist]'); if (b) b.click(); else if (window.HNCloud && window.HNCloud.history) window.HNCloud.history(H.state().ui.sel); });
    cmd('Pin or unpin this note', click('[data-a=pin]')); cmd('Account and sync', click('[data-r=acct]'));
    cmd('Backlinks and links of this note', function () { var S = H.state(); S.ui.right = true; S.ui.rt = 'links'; H.save(); H.drawPage(); H.drawRside(); });
    cmd('Outline of this note', function () { var S = H.state(); S.ui.right = true; S.ui.rt = 'outline'; H.save(); H.drawPage(); H.drawRside(); });
    cmd('Turn this notebook into a book', function () { if (window.HNBooks) window.HNBooks.open(); });
  }
  function ribbon() {
    var r = document.getElementById('ribbon'); if (!r || r.querySelector('[data-r=graph]')) return;
    var sp = r.querySelector('.sp'), mk = function (k, i, t) { var b = document.createElement('button'); b.className = 'rb'; b.dataset.r = k; b.title = t; b.setAttribute('aria-label', t); b.innerHTML = H.ico(i, 19); return b; };
    ['graph:graph:Graph of your notes (Ctrl+Shift+G)', 'daily:cal:Today\'s daily note (Ctrl+Shift+D)', 'cmd:cmd:Command palette (Ctrl+P)'].reverse().forEach(function (s) { var p = s.split(':'); var b = mk(p[0], p[1], p[2]); var tags = r.querySelector('[data-r=tags]'); if (tags && tags.nextSibling) tags.parentNode.insertBefore(b, tags.nextSibling); else if (sp) r.insertBefore(b, sp); else r.append(b); });
  }
  function start() {
    H = window.Humidnotes; if (!H || !H.dialog || !window.HNKeydown) return;
    wrapRender(); setupCommands();
    window.HNLinks = { parse: parse, resolve: resolve, index: index, inline: inline, panelHtml: panelHtml, follow: follow, switcher: switcher, palette: palette, graph: graph, daily: daily, random: random, transform: function (t) { var f = []; var o = transform(t, f, 0, new Set()); return { text: o, found: f }; }, cmd: cmd, picker: picker, mentions: mentions };
    var ob = new MutationObserver(function () { ribbon(); }); ob.observe(document.body, { childList: true, subtree: true }); ribbon();
    if (H.state().notes.length) H.drawPage && H.drawPage();
  }
  if (window.Humidnotes) start(); else document.addEventListener('hn-ready', start);
})();
