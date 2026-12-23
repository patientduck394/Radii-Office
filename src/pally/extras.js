/* Pally extras: turn lines into paths and strokes into shapes, give lines dashes and arrowheads, make charts and tables, and recolor a page. Uncopyright. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  var ICO = {
    convert: '<circle cx="5" cy="18" r="2"/><circle cx="19" cy="6" r="2"/><path d="M7 17C12 16 12 8 17 7"/>',
    chart: '<path d="M4 4v16h16M8 16v-5M12 16V7M16 16v-7"/>',
    table: '<path d="M4 5h16v14H4zM4 10h16M4 14.5h16M10 10v9"/>',
    recolor: '<path d="M12 3a9 9 0 1 0 0 18c2 0 2-1.5 1.5-2.5S14 16 16 16h2a3 3 0 0 0 3-3c0-5.5-4-10-9-10z"/><circle cx="8" cy="10" r="1"/><circle cx="12" cy="7.5" r="1"/><circle cx="16" cy="10" r="1"/>'
  };
  function mk(ic, label, fn) { var b = X.btn('auto', label, fn); b.querySelector('svg').innerHTML = ICO[ic]; return b; }
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function shapes() { return X.sels().filter(function (e) { return e.type === 'shape'; }); }
  function done(ids, msg) { P.drawPage(); P.select(ids); P.commit(); P.render && P.render(); X.toast(msg); }
  function swap(old, ne) { var p = pg(), i = p.els.indexOf(old); if (i >= 0) { if (old.g) ne.g = old.g; p.els[i] = ne; } }

  /* ---------- lines and paths ---------- */
  /* a Line is a thin filled box: it becomes a two point path with a stroke, so its ends can be moved and bent in the Node editor */
  function lineToPath(e) { if (e.shape !== 'line') return false; var half = Math.min(e.h / 2, e.w / 2) / e.w; e.shape = 'path'; e.pn = [[half, 0.5, 0, 0], [1 - half, 0.5, 0, 0]]; e.open = true; e.stroke = e.fill || '#16181d'; e.sw = e.h; e.fill = null; e.radius = 0; return true; }
  function convert() {
    var l = shapes(); if (!l.length) { X.toast('Select a line or a shape first!'); return; }
    var ids = [], n = 0; l.forEach(function (e) { if (lineToPath(e) || (e.shape !== 'path' && e.shape !== 'compound' && window.PallyNode && PallyNode.toPath(e))) n++; ids.push(e.id); });
    if (!n) { X.toast('Those are paths already!'); return; } done(ids, 'Converted to a path! Press A to edit its points!');
  }
  function outline() {
    var l = shapes().filter(function (e) { return e.shape === 'line' || (e.sw > 0 && e.stroke); }); if (!l.length) { X.toast('Select a line or something with a stroke!'); return; }
    var ids = [], fail = 0; l.forEach(function (e) {
      if (e.shape === 'line') { if (window.PallyNode && PallyNode.toPath(e)) ids.push(e.id); return; }
      var ne = window.PallyBool && PallyBool.outline(e); if (!ne) { fail++; return; } swap(e, ne); ids.push(ne.id);
    });
    if (!ids.length) { X.toast('That line is too detailed to turn into a shape!'); return; } done(ids, 'The stroke is a filled shape now!' + (fail ? ' Some were skipped!' : ''));
  }
  function setDash(v) {
    var l = shapes(); if (!l.length) { X.toast('Select a line first!'); return; }
    l.forEach(function (e) { lineToPath(e); if (!e.stroke) e.stroke = '#16181d'; if (!(e.sw > 0)) e.sw = 4; if (v) e.dash = v; else delete e.dash; });
    done(l.map(function (e) { return e.id; }), 'Line style changed!');
  }
  function arrowHeads(both) {
    var l = shapes().filter(function (e) { return e.shape === 'line' || (e.shape === 'path' && e.open); }); if (!l.length) { X.toast('Select a line first!'); return; }
    var ids = [], p = pg();
    l.forEach(function (e) {
      lineToPath(e); var t = clone(e); PallyNode.toPath(t); var pts = PallyOffset._flatten(t).pts; if (pts.length < 2) return;
      var head = function (tip, from) {
        var a = Math.atan2(tip[1] - from[1], tip[0] - from[0]), s = Math.max(14, e.sw * 3.2), cx = tip[0] - Math.cos(a) * s * 0.25, cy = tip[1] - Math.sin(a) * s * 0.25;
        var h = PL.T.shape('tri', Math.round(cx - s / 2), Math.round(cy - s / 2), Math.round(s), Math.round(s), e.stroke, { rot: Math.round((a * 180 / Math.PI + 90) * 10) / 10 }); p.els.splice(p.els.indexOf(e) + 1, 0, h); ids.push(h.id);
      };
      var back = function (list) { var tip = list[0], want = Math.max(4, e.sw); for (var i = 1; i < list.length; i++) if (Math.hypot(list[i][0] - tip[0], list[i][1] - tip[1]) >= want) return list[i]; return list[list.length - 1]; };
      var rev = pts.slice().reverse(); head(rev[0], back(rev)); if (both) head(pts[0], back(pts)); ids.push(e.id);
      if (PL.groupEls) PL.groupEls(p, p.els.filter(function (x) { return ids.indexOf(x.id) >= 0; }));
    });
    done(ids, 'Arrow added!');
  }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  mk('convert', 'Convert', function (a) {
    X.open(a, '<h5>Lines and paths</h5><div class="pro-row"><button class="pro-go" data-a="path">Convert to path</button><button class="pro-go" data-a="outline">Stroke to shape</button></div><h5>Line style</h5><div class="pro-seg"><button data-d="">Solid</button><button data-d="dashed">Dashed</button><button data-d="dotted">Dotted</button></div><div class="pro-row"><button class="pro-go" data-a="arrow">Add arrow</button><button class="pro-go" data-a="arrows">Arrows on both ends</button></div><p class="pro-none">Turn a line into a path to bend it, or turn a stroke into a shape to fill and combine it!</p>', function (p) {
      p.querySelectorAll('[data-a]').forEach(function (b) { b.onclick = function () { X.closePop(); ({ path: convert, outline: outline, arrow: function () { arrowHeads(false); }, arrows: function () { arrowHeads(true); } })[b.dataset.a](); }; });
      p.querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { setDash(b.dataset.d); }; });
    });
  });

  /* ---------- color sets for charts, tables and recoloring ---------- */
  var SETS = [['Candy', ['#ff5d8f', '#ffb703', '#37c9a7', '#4d8dff', '#9b5de5']], ['Ocean', ['#03045e', '#0077b6', '#00b4d8', '#90e0ef', '#caf0f8']], ['Forest', ['#1b4332', '#2d6a4f', '#52b788', '#d9a441', '#f4ecd8']], ['Sunset', ['#3d1e6d', '#8b2f97', '#e8488a', '#ff8a3d', '#ffd166']], ['Office', ['#1f2a44', '#3d5a80', '#98c1d9', '#ee6c4d', '#f4f4f1']], ['Mono', ['#111111', '#444444', '#777777', '#bbbbbb', '#eeeeee']]];
  var opt = { set: 0 };
  function setPicker() { return '<div class="ex-sets">' + SETS.map(function (s, i) { return '<button type="button" data-s="' + i + '" title="' + s[0] + '"' + (opt.set === i ? ' class="on"' : '') + '>' + s[1].map(function (c) { return '<i style="background:' + c + '"></i>'; }).join('') + '</button>'; }).join('') + '</div>'; }
  function wireSets(p, after) { p.querySelectorAll('[data-s]').forEach(function (b) { b.onclick = function () { opt.set = +b.dataset.s; p.querySelectorAll('[data-s]').forEach(function (x) { x.classList.toggle('on', x === b); }); if (after) after(); }; }); }
  function place(list, w, h, msg) {
    var p = pg(), page = p.wb ? { w: 1600, h: 1000 } : p, k = Math.min(1, page.w * 0.86 / w, page.h * 0.86 / h), ox = (page.w - w * k) / 2, oy = (page.h - h * k) / 2;
    if (p.wb) { var sc = document.getElementById('scroll'); ox += sc.scrollLeft / P.getZoom() * 0.5; oy += sc.scrollTop / P.getZoom() * 0.5; }
    list.forEach(function (e) { e.x = Math.round(ox + e.x * k); e.y = Math.round(oy + e.y * k); e.w = Math.max(2, Math.round(e.w * k)); e.h = Math.max(2, Math.round(e.h * k)); if (e.size) e.size = Math.max(8, Math.round(e.size * k)); if (e.sw) e.sw = Math.max(1, Math.round(e.sw * k)); p.els.push(e); });
    if (PL.groupEls) PL.groupEls(p, list); done(list.map(function (e) { return e.id; }), msg);
  }
  var T = function (text, x, y, w, size, o) { return PL.T.text(text, x, y, w, size, o); };
  function chart(kind, rows, title) {
    var cols = SETS[opt.set][1], els = [], W = 900, H = 600, max = Math.max.apply(null, rows.map(function (r) { return r[1]; })) || 1, sum = rows.reduce(function (a, r) { return a + r[1]; }, 0) || 1;
    if (title) els.push(T(title, 0, 0, W, 40, { bold: true, align: 'center' }));
    if (kind === 'bar') {
      var step = W / rows.length, bw = step * 0.62;
      rows.forEach(function (r, i) { var bh = Math.max(4, r[1] / max * 420); els.push(PL.T.shape('rect', i * step + (step - bw) / 2, 520 - bh, bw, bh, cols[i % cols.length], { radius: 10 })); els.push(T(String(r[1]), i * step, 520 - bh - 34, step, 24, { bold: true, align: 'center' })); els.push(T(r[0], i * step, 535, step, 22, { align: 'center' })); });
      els.push(PL.T.shape('rect', 0, 520, W, 3, '#9aa1aa'));
    } else if (kind === 'line') {
      var gap = W / Math.max(1, rows.length - 1 || 1), pts = rows.map(function (r, i) { return [40 + i * (W - 80) / Math.max(1, rows.length - 1), 510 - r[1] / max * 400]; });
      var ys = pts.map(function (q) { return q[1]; }), y0 = Math.min.apply(null, ys), y1 = Math.max.apply(null, ys), hh = Math.max(1, y1 - y0);
      els.push(PL.T.shape('rect', 0, 520, W, 3, '#9aa1aa'));
      els.push(PL.T.shape('path', 40, y0, W - 80, hh, null, { open: true, stroke: cols[0], sw: 6, pn: pts.map(function (q) { return [(q[0] - 40) / (W - 80), (q[1] - y0) / hh, 0, 0]; }) }));
      rows.forEach(function (r, i) { els.push(PL.T.shape('circle', pts[i][0] - 9, pts[i][1] - 9, 18, 18, cols[1])); els.push(T(String(r[1]), pts[i][0] - 60, pts[i][1] - 42, 120, 22, { bold: true, align: 'center' })); var lw = Math.min(gap, 80); els.push(T(r[0], pts[i][0] - lw / 2, 535, lw, 20, { align: 'center' })); });
    } else {
      var at = -Math.PI / 2, cx = 260, cy = 340, R = 230, hole = kind === 'donut' ? 125 : 0;
      rows.forEach(function (r, i) {
        var a2 = at + Math.min(0.9999, r[1] / sum) * Math.PI * 2, n = Math.max(3, Math.ceil((a2 - at) / 0.08)), poly = [];
        for (var k = 0; k <= n; k++) { var t = at + (a2 - at) * k / n; poly.push([cx + Math.cos(t) * R, cy + Math.sin(t) * R]); }
        if (hole) for (var j = n; j >= 0; j--) { var u = at + (a2 - at) * j / n; poly.push([cx + Math.cos(u) * hole, cy + Math.sin(u) * hole]); } else poly.push([cx, cy]);
        var xs = poly.map(function (q) { return q[0]; }), yy = poly.map(function (q) { return q[1]; }), x1 = Math.min.apply(null, xs), t1 = Math.min.apply(null, yy), w = Math.max(1, Math.max.apply(null, xs) - x1), h = Math.max(1, Math.max.apply(null, yy) - t1);
        els.push(PL.T.shape('path', x1, t1, w, h, cols[i % cols.length], { open: false, pn: poly.map(function (q) { return [(q[0] - x1) / w, (q[1] - t1) / h, 0, 0]; }) }));
        els.push(PL.T.shape('round', 540, 150 + i * 52, 30, 30, cols[i % cols.length], { radius: 8 })); els.push(T(r[0] + '  ' + Math.round(r[1] / sum * 100) + '%', 586, 150 + i * 52, 320, 26)); at = a2;
      });
    }
    place(els, W, H, 'Chart added! It is made of real shapes you can restyle!');
  }
  mk('chart', 'Chart', function (a) {
    X.open(a, '<h5>Chart maker</h5><input type="text" id="exct" placeholder="Title" value="My chart"><textarea id="excd" rows="6" spellcheck="false">Jan, 12\nFeb, 19\nMar, 15\nApr, 27</textarea>' + setPicker() + '<div class="pro-row"><button class="pro-go" data-k="bar">Bars</button><button class="pro-go" data-k="line">Line</button><button class="pro-go" data-k="pie">Pie</button><button class="pro-go" data-k="donut">Donut</button></div><p class="pro-none">One row each: a name, a comma and a number!</p>', function (p) {
      wireSets(p);
      p.querySelectorAll('[data-k]').forEach(function (b) { b.onclick = function () {
        var rows = p.querySelector('#excd').value.split('\n').map(function (l) { var i = l.lastIndexOf(','); return i < 0 ? null : [l.slice(0, i).trim(), Math.abs(parseFloat(l.slice(i + 1)))]; }).filter(function (r) { return r && isFinite(r[1]); }).slice(0, 12);
        if (!rows.length) { X.toast('Type rows like: Jan, 12!'); return; } var title = p.querySelector('#exct').value.trim(); X.closePop(); chart(b.dataset.k, rows, title);
      }; });
    });
  });
  mk('table', 'Table', function (a) {
    X.open(a, '<h5>Table maker</h5><textarea id="extd" rows="6" spellcheck="false">Task | Owner | Due\nDesign | Sam | Mon\nBuild | Ari | Wed\nShip | Lee | Fri</textarea>' + setPicker() + '<button class="pro-go" id="extgo">Add table</button><p class="pro-none">One row per line, with | between the cells. The first row is the header!</p>', function (p) {
      wireSets(p);
      p.querySelector('#extgo').onclick = function () {
        var rows = p.querySelector('#extd').value.split('\n').filter(function (l) { return l.trim(); }).slice(0, 14).map(function (l) { return l.split('|').map(function (c) { return c.trim(); }).slice(0, 8); });
        if (!rows.length) return; var n = Math.max.apply(null, rows.map(function (r) { return r.length; })), cw = Math.min(260, 900 / n), rh = 56, c = SETS[opt.set][1], els = [];
        rows.forEach(function (r, y) { els.push(PL.T.shape('rect', 0, y * rh, cw * n, rh - 3, y === 0 ? c[0] : y % 2 ? '#f4f5f7' : '#e8eaee', { radius: 6 })); for (var x = 0; x < n; x++) els.push(T(r[x] || '', x * cw + 16, y * rh + 14, cw - 24, 22, { bold: y === 0, color: y === 0 ? '#ffffff' : '#16181d' })); });
        X.closePop(); place(els, cw * n, rows.length * rh, 'Table added!');
      };
    });
  });
  /* swaps every flat color on the page for one from the set, keeping light colors light and dark colors dark */
  function lum(c) { var m = /^#([0-9a-f]{6})/i.exec(c); if (!m) return null; var v = parseInt(m[1], 16); return (0.299 * (v >> 16 & 255) + 0.587 * (v >> 8 & 255) + 0.114 * (v & 255)) / 255; }
  function recolor(shuffle) {
    var p = pg(), list = X.sels(); if (!list.length) list = p.els; var seen = [];
    var get = function (e) { return e.type === 'text' ? ['color'] : e.type === 'shape' ? ['fill', 'stroke'] : []; };
    list.forEach(function (e) { get(e).forEach(function (k) { if (typeof e[k] === 'string' && lum(e[k]) != null && seen.indexOf(e[k].toLowerCase()) < 0) seen.push(e[k].toLowerCase()); }); });
    if (!seen.length) { X.toast('There are no plain colors to change here!'); return; }
    var set = SETS[opt.set][1].slice().sort(function (a, b) { return lum(a) - lum(b); }), by = seen.slice().sort(function (a, b) { return lum(a) - lum(b); }), map = {}, turn = shuffle ? 1 + Math.floor(Math.random() * (set.length - 1)) : 0;
    by.forEach(function (c, i) { var at = by.length === 1 ? 2 : Math.round(i * (set.length - 1) / (by.length - 1)); map[c] = set[(at + turn) % set.length]; });
    list.forEach(function (e) { get(e).forEach(function (k) { if (typeof e[k] === 'string' && map[e[k].toLowerCase()]) e[k] = map[e[k].toLowerCase()]; }); });
    done(X.sels().map(function (e) { return e.id; }), 'Recolored!');
  }
  mk('recolor', 'Recolor', function (a) {
    X.open(a, '<h5>Recolor</h5>' + setPicker() + '<div class="pro-row"><button class="pro-go" id="exr">Apply colors</button><button class="pro-go" id="exs">Shuffle</button></div><p class="pro-none">Changes the selection, or the whole page when nothing is selected!</p>', function (p) { wireSets(p); p.querySelector('#exr').onclick = function () { recolor(false); }; p.querySelector('#exs').onclick = function () { recolor(true); }; });
  });
  var css = document.createElement('style'); css.textContent = '.ex-sets{display:grid;grid-template-columns:repeat(3,1fr);gap:6px;margin:8px 0}.ex-sets button{display:flex;height:24px;padding:0;border:2px solid transparent;border-radius:7px;overflow:hidden;cursor:pointer;background:none}.ex-sets button i{flex:1}.ex-sets button.on{border-color:#ff8a1f}.pro-pop textarea,.pro-pop input#exct{width:100%;box-sizing:border-box;margin-top:6px;padding:8px;border-radius:8px;border:1px solid rgba(128,128,128,.35);background:rgba(128,128,128,.12);color:inherit;font:13px ui-monospace,monospace}'; document.head.appendChild(css);
})();
