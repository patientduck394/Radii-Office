/* Pally Pro, Affinity side: blend modes, picture adjustments with presets, shape math (Add, Subtract, Intersect, Exclude), and grid + guides.
   Uses the dock from figma.js. Uncopyright. */
(function () {
  'use strict';
  var X = window.PallyPro, P = window.Palette, PLg = window.PL; if (!X || !P) return;
  var $ = function (id) { return document.getElementById(id); };
  var ICO = { clip: '<path d="M5 5h14v14H5z" opacity=".4"/><path d="M9 9h10v10H9z"/>', erase: '<path d="M4 16 13 7l6 6-6 6H8z"/><path d="M10 19h10"/>', blend: '<circle cx="9" cy="12" r="6"/><circle cx="15" cy="12" r="6"/>', adj: '<path d="M5 6h14M5 12h14M5 18h14"/><circle cx="9" cy="6" r="2" fill="currentColor"/><circle cx="15" cy="12" r="2" fill="currentColor"/><circle cx="8" cy="18" r="2" fill="currentColor"/>', bool: '<circle cx="9" cy="12" r="5.5"/><rect x="11" y="6.5" width="10" height="11" rx="2"/>', grid: '<path d="M4 4h16v16H4zM4 9.3h16M4 14.7h16M9.3 4v16M14.7 4v16"/>' };
  function mk(ic, label, fn) { var b = X.btn('auto', label, fn); b.querySelector('svg').innerHTML = ICO[ic]; return b; }
  function redraw() { P.drawPage(); P.select(X.sels().map(function (e) { return e.id; })); }

  /* ---------- Blend modes ---------- */
  var BLENDS = [['normal', 'Normal'], ['multiply', 'Multiply'], ['screen', 'Screen'], ['overlay', 'Overlay'], ['darken', 'Darken'], ['lighten', 'Lighten'], ['color-dodge', 'Color dodge'], ['color-burn', 'Color burn'], ['hard-light', 'Hard light'], ['soft-light', 'Soft light'], ['difference', 'Difference'], ['exclusion', 'Exclusion'], ['hue', 'Hue'], ['saturation', 'Saturation'], ['color', 'Color'], ['luminosity', 'Luminosity']];
  mk('blend', 'Blend', function (a) {
    var l = X.sels(); if (!l.length) { X.toast('Pick something first!'); return; } var cur = l[0].blend || 'normal', op = l[0].opacity == null ? 1 : l[0].opacity;
    X.open(a, '<h5>Blend mode</h5><div class="pro-list af-bl">' + BLENDS.map(function (b) { return '<button data-b="' + b[0] + '"' + (b[0] === cur ? ' class="on"' : '') + '><i></i>' + b[1] + '</button>'; }).join('') + '</div><label>Opacity <input type="range" min="0" max="100" value="' + Math.round(op * 100) + '" id="afo"><b id="afov">' + Math.round(op * 100) + '%</b></label>', function (p) {
      p.querySelectorAll('[data-b]').forEach(function (b) { b.onclick = function () { X.sels().forEach(function (e) { e.blend = b.dataset.b; }); p.querySelectorAll('[data-b]').forEach(function (x) { x.classList.toggle('on', x === b); }); redraw(); P.commit(); }; });
      var r = p.querySelector('#afo'); r.oninput = function () { p.querySelector('#afov').textContent = r.value + '%'; X.sels().forEach(function (e) { e.opacity = r.value / 100; }); redraw(); }; r.onchange = function () { P.commit(); };
    });
  });

  /* ---------- Adjustments (live, on pictures) ---------- */
  var ADJ = [['br', 'Brightness', 0, 200, 100], ['co', 'Contrast', 0, 200, 100], ['sa', 'Saturation', 0, 300, 100], ['hu', 'Hue', -180, 180, 0], ['se', 'Sepia', 0, 100, 0], ['gs', 'Black and white', 0, 100, 0], ['iv', 'Invert', 0, 100, 0], ['bl', 'Blur', 0, 20, 0]];
  var LOOKS = [['Original', {}], ['Vivid', { sa: 160, co: 115 }], ['Mono', { gs: 100, co: 110 }], ['Fade', { co: 85, br: 108, sa: 85 }], ['Warm', { se: 35, sa: 120 }], ['Cool', { hu: -20, sa: 110 }], ['Noir', { gs: 100, co: 140, br: 90 }], ['Dream', { bl: 1.5, br: 110, sa: 120 }]];
  mk('adj', 'Adjust', function (a) {
    var l = X.sels().filter(function (e) { return e.type === 'image'; }); if (!l.length) { X.toast('Pick a picture to adjust!'); return; }
    var f = Object.assign({}, l[0].filter || {});
    X.open(a, '<h5>Adjustments <small>live</small></h5><div class="af-looks">' + LOOKS.map(function (k, i) { return '<button data-l="' + i + '">' + k[0] + '</button>'; }).join('') + '</div>' + ADJ.map(function (k) { return '<label>' + k[1] + '<input type="range" data-k="' + k[0] + '" min="' + k[2] + '" max="' + k[3] + '" value="' + (f[k[0]] != null ? f[k[0]] : k[4]) + '"></label>'; }).join('') + '<button class="pro-go" id="afr">Reset</button>', function (p) {
      function apply(o) { l.forEach(function (e) { e.filter = Object.assign({}, o); }); redraw(); }
      p.querySelectorAll('input[data-k]').forEach(function (r) { r.oninput = function () { f[r.dataset.k] = +r.value; apply(f); }; r.onchange = function () { P.commit(); }; });
      p.querySelectorAll('[data-l]').forEach(function (b) { b.onclick = function () { f = Object.assign({}, LOOKS[+b.dataset.l][1]); ADJ.forEach(function (k) { p.querySelector('[data-k=' + k[0] + ']').value = f[k[0]] != null ? f[k[0]] : k[4]; }); apply(f); P.commit(); }; });
      p.querySelector('#afr').onclick = function () { f = {}; ADJ.forEach(function (k) { p.querySelector('[data-k=' + k[0] + ']').value = k[4]; }); l.forEach(function (e) { e.filter = null; }); redraw(); P.commit(); };
    });
  });

  /* ---------- Shape math: the bottom shape is the base, the others act on it. Shapes and lines stay paths; pictures become one picture. ---------- */
  function drawOne(e, d) {
    var pg = { w: d.pg.w, h: d.pg.h, bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [Object.assign({}, e, { opacity: 1, blend: 'normal', shadow: null, hidden: false })] };
    return PLg.renderPage(pg, 1, function (k) { return P.IMG()[k]; });
  }
  function boolOp(op) {
    var l = X.sels().filter(function (e) { return e.type !== 'text'; }); if (l.length < 2) { X.toast('Pick two or more shapes!'); return; }
    var d = P.doc(), pg = d.pages[d.cur], order = pg.els; l.sort(function (a, b) { return order.indexOf(a) - order.indexOf(b); });
    if (window.PallyBool && l.every(function (e) { return e.type === 'shape'; })) {
      var ne0 = null; try { ne0 = PallyBool.apply(op, l); } catch (err) { ne0 = null; }
      if (ne0 && ne0.empty) { X.toast('Nothing is left of those shapes!'); return; }
      if (Array.isArray(ne0)) {   // Divide: many pieces
        if (!ne0.length) { X.toast('Nothing is left of those shapes!'); return; }
        var idsD = l.map(function (e) { return e.id; }), atD = Math.max.apply(null, l.map(function (e) { return pg.els.indexOf(e); })) - (l.length - 1);
        pg.els = pg.els.filter(function (e) { return idsD.indexOf(e.id) < 0; }); var args = [Math.max(0, Math.min(atD, pg.els.length)), 0].concat(ne0); Array.prototype.splice.apply(pg.els, args);
        P.drawPage(); P.select(ne0.map(function (e) { return e.id; })); P.commit(); X.toast('Divided into ' + ne0.length + ' pieces! They are still paths!'); return;
      }
      if (ne0) { var ids0 = l.map(function (e) { return e.id; }), at = Math.max.apply(null, l.map(function (e) { return pg.els.indexOf(e); })) - (l.length - 1); pg.els = pg.els.filter(function (e) { return ids0.indexOf(e.id) < 0; }); pg.els.splice(Math.max(0, Math.min(at, pg.els.length)), 0, ne0); P.drawPage(); P.select([ne0.id]); P.commit(); X.toast((op === 'minusback' ? 'Minus back' : op[0].toUpperCase() + op.slice(1)) + ' done! It is still a path!'); return; }
      if (op === 'combine' || op === 'divide' || op === 'minusback') { X.toast(op === 'combine' ? 'Combine works on shapes and lines, not pictures!' : 'That did not work on these shapes!'); return; }
    }
    if (op === 'combine' || op === 'divide' || op === 'minusback') { X.toast('This one needs shapes, not pictures!'); return; }
    var b = X.bbox(l), pad = 2, W = Math.ceil(b.w + pad * 2), H = Math.ceil(b.h + pad * 2);
    var out = document.createElement('canvas'); out.width = W; out.height = H; var cx = out.getContext('2d');
    var chain = Promise.resolve(); var first = true;
    l.forEach(function (e) {
      chain = chain.then(function () { return drawOne(e, { pg: pg }); }).then(function (cv) {
        var sx = b.x - pad, sy = b.y - pad;
        if (first) { cx.drawImage(cv, sx, sy, W, H, 0, 0, W, H); first = false; return; }
        cx.globalCompositeOperation = op === 'add' ? 'source-over' : op === 'subtract' ? 'destination-out' : op === 'intersect' ? 'destination-in' : 'xor';
        cx.drawImage(cv, sx, sy, W, H, 0, 0, W, H); cx.globalCompositeOperation = 'source-over';
      });
    });
    chain.then(function () {
      var src = out.toDataURL('image/png'), id = 'bo' + X.uid(); P.IMG()[id] = src; PLg.loadImg(id, src);
      var ids = l.map(function (e) { return e.id; }); pg.els = pg.els.filter(function (e) { return ids.indexOf(e.id) < 0; });
      var ne = { id: 'e' + X.uid(), type: 'image', img: id, x: Math.round(b.x - pad), y: Math.round(b.y - pad), w: W, h: H, rot: 0, opacity: 1, radius: 0, filter: null };
      pg.els.push(ne); P.drawPage(); P.select([ne.id]); P.commit(); X.toast(op[0].toUpperCase() + op.slice(1) + ' done! It is a picture now!');
    }).catch(function () { X.toast('That did not work on these shapes!'); });
  }
  mk('bool', 'Shape math', function (a) {
    X.open(a, '<h5>Shape math</h5><div class="af-bool"><button data-o="add"><svg viewBox="0 0 40 40"><circle cx="15" cy="20" r="11"/><circle cx="25" cy="20" r="11"/></svg>Add</button><button data-o="subtract"><svg viewBox="0 0 40 40"><path d="M15 9a11 11 0 1 0 6 20 11 11 0 0 1 0-20z"/></svg>Subtract</button><button data-o="intersect"><svg viewBox="0 0 40 40"><path d="M20 10a11 11 0 0 1 0 20 11 11 0 0 1 0-20z"/></svg>Intersect</button><button data-o="xor"><svg viewBox="0 0 40 40"><path fill-rule="evenodd" d="M15 9a11 11 0 1 0 0 22 11 11 0 0 0 5-1.2A11 11 0 0 0 25 31a11 11 0 1 0 0-22 11 11 0 0 0-5 1.2A11 11 0 0 0 15 9z"/></svg>Exclude</button><button data-o="combine"><svg viewBox="0 0 40 40"><path d="M7 7h16v10h10v16H17V23H7z"/></svg>Combine</button><button data-o="divide"><svg viewBox="0 0 40 40"><path d="M8 8h13v13H8z"/><path d="M23 14h9v9h-9zM14 23h9v9h-9z" opacity=".55"/></svg>Divide</button><button data-o="minusback"><svg viewBox="0 0 40 40"><path fill-rule="evenodd" d="M6 6h20v20H6zM17 17h17v17H17z" opacity=".9"/></svg>Minus back</button></div><p class="pro-none">The lowest shape is the base. Add, Subtract, Intersect or Exclude with the shapes above it. Lines work too, so a line can cut right through a shape. Combine joins the outlines into one path without cutting them (overlaps stay filled), Divide makes every overlapping region its own shape, and Minus back cuts the lower shapes out of the top one. Shapes stay shapes!</p>', function (p) { p.querySelectorAll('[data-o]').forEach(function (b) { b.onclick = function () { X.closePop(); boolOp(b.dataset.o); }; }); });
  });

  /* ---------- Clipping (Ctrl+M): the lowest picked shape is the frame, and everything picked above it shows only inside that frame ---------- */
  function clipSel() {
    var l = X.sels().filter(function (e) { return e.type !== 'adjust'; }), d = P.doc(), pg = d.pages[d.cur];
    if (l.length < 2) { X.toast('Pick two or more things, with a shape at the bottom to be the frame!'); return; }
    l.sort(function (a, b) { return pg.els.indexOf(a) - pg.els.indexOf(b); });
    var base = l[0], rest = l.slice(1);
    if (rest.every(function (e) { return e.clip === base.id; })) { rest.forEach(function (e) { delete e.clip; }); P.drawPage(); P.commit(); X.toast('Clipping released!'); return; }
    if (base.type !== 'shape' || base.open) { X.toast('The lowest one has to be a closed shape, because it becomes the frame!'); return; }
    rest.forEach(function (e) { e.clip = base.id; }); P.drawPage(); P.commit(); X.toast('Clipped! Everything above the bottom shape now shows only inside it. Press Ctrl+M again to release!');
  }
  mk('clip', 'Clip', function () { clipSel(); });
  document.addEventListener('keydown', function (e) {
    if (!(e.ctrlKey || e.metaKey) || e.altKey || e.shiftKey || String(e.key).toLowerCase() !== 'm') return; var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return;
    e.preventDefault(); clipSel();
  }, true);

  /* ---------- Erase fills: the picked shape cuts its own fill area out of the layers you tick behind it ---------- */
  mk('erase', 'Erase fills', function (a) {
    var l = X.sels(), e = l.length === 1 && l[0].type === 'shape' ? l[0] : null;
    if (!e) { X.open(a, '<h5>Erase fills</h5><p class="pro-none">Pick one shape that sits in front of other layers. It will erase its own fill area from the layers you choose, and nothing else!</p>'); return; }
    var d = P.doc(), pg = d.pages[d.cur], at = pg.els.indexOf(e), behind = pg.els.slice(0, at).filter(function (o) { return o.type !== 'adjust'; }).reverse(), on = (e.erase && e.erase.ids) || [];
    var nameOf = function (o) { return o.type === 'text' ? '“' + String(o.text || '').slice(0, 22) + '”' : o.type === 'image' ? 'Picture' : o.type === 'chip' ? (o.name || 'Chip') : ((PLg.SHAPES[o.shape] || { name: 'Shape' }).name); };
    var rows = behind.length ? behind.map(function (o, i) { return '<label class="pro-row"><input type="checkbox" data-id="' + o.id + '"' + (on.indexOf(o.id) >= 0 ? ' checked' : '') + '> ' + nameOf(o) + ' <em>layer ' + (behind.length - i) + '</em></label>'; }).join('') : '<p class="pro-none">There is nothing behind this shape yet!</p>';
    X.open(a, '<h5>Erase fills</h5><p class="pro-none">This shape erases its fill area from the layers you tick. The other layers stay whole, and nothing is deleted!</p>' + rows + (behind.length ? '<div class="pro-row"><button class="pro-go" data-a="all">Tick all</button><button class="pro-go" data-a="none">Tick none</button></div>' : '') + '<label class="pro-row"><input type="checkbox" id="aeh"' + (e.erase && e.erase.hide ? ' checked' : '') + '> Hide this shape (use it only as an eraser)</label>', function (p) {
      var save = function () { var ids = [].map.call(p.querySelectorAll('[data-id]:checked'), function (c) { return c.dataset.id; }); if (ids.length) e.erase = { ids: ids, hide: p.querySelector('#aeh').checked }; else delete e.erase; P.drawPage(); P.commit(); };
      p.querySelectorAll('[data-id], #aeh').forEach(function (c) { c.onchange = save; });
      var all = p.querySelector('[data-a=all]'), none = p.querySelector('[data-a=none]'); if (all) all.onclick = function () { p.querySelectorAll('[data-id]').forEach(function (c) { c.checked = true; }); save(); }; if (none) none.onclick = function () { p.querySelectorAll('[data-id]').forEach(function (c) { c.checked = false; }); save(); };
    });
  });

  /* ---------- Grid and guides ---------- */
  var st = { grid: 0, guides: false, margin: false }, ov = null;
  function paintGuides() {
    var page = $('page'); if (!page) return; if (ov) ov.remove(); ov = null; if (!st.grid && !st.guides && !st.margin) return;
    ov = X.el('div', 'pro-grid'); var d = P.doc(), pg = d.pages[d.cur], bg = [];
    if (st.grid) bg.push('linear-gradient(to right, rgba(10,132,255,.5) 1px, transparent 1px)', 'linear-gradient(to bottom, rgba(10,132,255,.5) 1px, transparent 1px)');
    ov.style.backgroundImage = bg.join(','); ov.style.backgroundSize = st.grid + 'px ' + st.grid + 'px';
    var h = ''; if (st.guides) h += '<i class="v" style="left:50%"></i><i class="h" style="top:50%"></i><i class="v" style="left:33.333%"></i><i class="v" style="left:66.666%"></i><i class="h" style="top:33.333%"></i><i class="h" style="top:66.666%"></i>';
    if (st.margin) h += '<b style="inset:' + Math.round(Math.min(pg.w, pg.h) * 0.05) + 'px"></b>';
    ov.innerHTML = h; page.appendChild(ov);
  }
  mk('grid', 'Grid', function (a) {
    X.open(a, '<h5>Grid and guides</h5><div class="pro-seg" data-k="g">' + [0, 8, 16, 32, 64].map(function (n) { return '<button data-v="' + n + '"' + (st.grid === n ? ' class="on"' : '') + '>' + (n ? n : 'Off') + '</button>'; }).join('') + '</div><label>Center and thirds <input type="checkbox" id="afg"' + (st.guides ? ' checked' : '') + '></label><label>Safe margin <input type="checkbox" id="afm"' + (st.margin ? ' checked' : '') + '></label>', function (p) {
      p.querySelector('[data-k=g]').onclick = function (e) { var b = e.target.closest('button'); if (!b) return; st.grid = +b.dataset.v; p.querySelectorAll('[data-k=g] button').forEach(function (x) { x.classList.toggle('on', x === b); }); paintGuides(); };
      p.querySelector('#afg').onchange = function (e) { st.guides = e.target.checked; paintGuides(); }; p.querySelector('#afm').onchange = function (e) { st.margin = e.target.checked; paintGuides(); };
    });
  });
  X.gridSize = function () { return st.grid; };
  var drawPageOrig = P.drawPage; setInterval(function () { if (ov && $('page') && !$('page').contains(ov)) paintGuides(); }, 600);
})();
