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
    if (base.type !== 'shape') { X.toast('The lowest one has to be a shape or a line, because it becomes the frame!'); return; }
    rest.forEach(function (e) { e.clip = base.id; }); P.drawPage(); P.commit(); delete base.clipKeep; X.toast('Clipped! Only the part where they overlap shows. Ctrl+M again releases it, Ctrl+Shift+M shows the frame too!');
  }
  /* Ctrl+Shift+M: show or hide the frame itself (by default only the overlapping part shows, like Intersect) */
  function keepFrame() {
    var d = P.doc(), pg = d.pages[d.cur], l = X.sels(), fr = null;
    l.forEach(function (e) { if (!fr) fr = e.clip ? pg.els.filter(function (o) { return o.id === e.clip; })[0] : pg.els.some(function (o) { return o.clip === e.id; }) ? e : null; });
    if (!fr) { X.toast('Pick a clipped layer or its frame first!'); return; }
    fr.clipKeep = !fr.clipKeep; if (!fr.clipKeep) delete fr.clipKeep; P.drawPage(); P.commit(); X.toast(fr.clipKeep ? 'The frame stays visible now!' : 'Only the overlapping part shows now!');
  }
  mk('clip', 'Clip', function () { clipSel(); });
  document.addEventListener('keydown', function (e) {
    if (!(e.ctrlKey || e.metaKey) || e.altKey || String(e.key).toLowerCase() !== 'm') return; var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return;
    e.preventDefault(); if (e.shiftKey) keepFrame(); else clipSel();
  }, true);

  /* ---------- Erase fills: the picked shape cuts its own fill area out of the layers you tick behind it ---------- */
  /* the custom checkbox used by the erase menu and by the Layers list while an erasing shape is picked */
  function cbox(on, label, attrs) { return '<label class="pcb' + (on ? ' on' : '') + '"><input type="checkbox"' + (on ? ' checked' : '') + (attrs || '') + '><i><svg viewBox="0 0 16 16"><path d="M3.5 8.5l3 3 6-7"/></svg></i>' + (label ? '<span>' + label + '</span>' : '') + '</label>'; }
  function eraserOf() { var l = X.sels(); return l.length === 1 && l[0].type === 'shape' ? l[0] : null; }
  function ensure(e) { if (!e.erase) e.erase = { auto: true, skip: [], add: [], hide: false }; else if (!e.erase.auto && e.erase.ids) { var d = P.doc(), pg = d.pages[d.cur], ids = e.erase.ids; e.erase = { auto: true, skip: pg.els.filter(function (o) { return o !== e && pg.els.indexOf(o) < pg.els.indexOf(e) && ids.indexOf(o.id) < 0; }).map(function (o) { return o.id; }), add: ids.slice(), hide: !!e.erase.hide }; } e.erase.skip = e.erase.skip || []; e.erase.add = e.erase.add || []; return e.erase; }
  function nameOf(o) { return o.type === 'text' ? '“' + String(o.text || '').slice(0, 22) + '”' : o.type === 'image' ? 'Picture' : o.type === 'chip' ? (o.name || 'Chip') : ((PLg.SHAPES[o.shape] || { name: 'Shape' }).name); }
  var eraseOpen = null;   // the id of the shape whose Erase fills menu is open
  function redo() { P.drawPage(); P.commit(); if (window.PallyInspector) PallyInspector.render(); }
  /* layer o is ticked or unticked for the erasing shape e */
  function setTarget(e, o, on) {
    var er = ensure(e), has = function (k, id) { return er[k].indexOf(id) >= 0; }, drop = function (k, id) { er[k] = er[k].filter(function (x) { return x !== id; }); };
    if (on) { drop('skip', o.id); if (!PLg.overlaps(e, o) && !has('add', o.id)) er.add.push(o.id); } else { drop('add', o.id); if (!has('skip', o.id)) er.skip.push(o.id); }
    redo();
  }
  window.PallyErase = {
    /* the Layers list asks for a box for each layer behind the picked erasing shape */
    box: function (o) {
      var e = eraserOf(); if (!e || !e.erase || o === e || o.type === 'adjust') return ''; var d = P.doc(), pg = d.pages[d.cur]; if (pg.els.indexOf(o) >= pg.els.indexOf(e)) return '';
      var on = PLg.erases(e, o); return '<span class="ecb" title="' + (on ? 'This shape erases it. Click to stop.' : 'Click to erase this shape\'s area from this layer.') + '">' + cbox(on, '', ' data-ecb="' + o.id + '"') + '</span>';
    },
    badge: function (o) { return o.erase ? '<em class="ebadge" title="This shape erases part of the layers behind it">erases</em>' : o.clip ? '<em class="ebadge" title="Clipped inside the shape underneath">clipped</em>' : ''; },
    toggle: function (id, on) { var e = eraserOf(), d = P.doc(), o = d.pages[d.cur].els.filter(function (x) { return x.id === id; })[0]; if (e && o) setTarget(e, o, on); }
  };
  mk('erase', 'Erase fills', function (a) {
    var e = eraserOf();
    if (!e) { X.open(a, '<h5>Erase fills</h5><p class="pro-none">Pick one shape that sits in front of other layers. It will erase its own area from the layers behind it, and nothing else!</p>'); return; }
    eraseOpen = e.id; if (window.PallyInspector && PallyInspector.showLayers) PallyInspector.showLayers();
    var d = P.doc(), pg = d.pages[d.cur], at = pg.els.indexOf(e), behind = pg.els.slice(0, at).filter(function (o) { return o.type !== 'adjust'; }).reverse();
    var body = function () {
      var er = e.erase, on = !!er, rows = '';
      if (on) rows = behind.length ? behind.map(function (o) { var t = PLg.erases(e, o), touch = PLg.overlaps(e, o); return '<div class="pro-row erow' + (touch || t ? '' : ' dim') + '">' + cbox(t, nameOf(o) + (touch ? '' : ' <em>(not touching)</em>'), ' data-id="' + o.id + '"') + '</div>'; }).join('') : '<p class="pro-none">There is nothing behind this shape yet!</p>';
      return '<h5>Erase fills</h5><p class="pro-none">This shape erases its own area from the layers behind it. It follows the shape as you move it, so you do not have to tick things again. The same boxes appear in the Layers list!</p><div class="pro-row">' + cbox(on, 'Erase from the layers behind', ' id="aeon"') + '</div>' + (on ? '<div class="pro-row">' + cbox(!!er.hide, 'Hide this shape (use it only as an eraser)', ' id="aeh"') + '</div><h5>Erasing from</h5><div class="elist">' + rows + '</div>' : '');
    };
    X.open(a, body(), function (p) {
      var wire = function () {
        p.querySelector('#aeon').onchange = function (ev) { if (ev.target.checked) ensure(e); else delete e.erase; redo(); p.innerHTML = body(); wire(); };
        var h = p.querySelector('#aeh'); if (h) h.onchange = function () { e.erase.hide = h.checked; redo(); };
        p.querySelectorAll('[data-id]').forEach(function (c) { c.onchange = function () { var o = pg.els.filter(function (x) { return x.id === c.dataset.id; })[0]; if (o) { setTarget(e, o, c.checked); c.closest('.pcb').classList.toggle('on', c.checked); } }; });
        p.querySelectorAll('.pcb input').forEach(function (c) { c.addEventListener('change', function () { c.closest('.pcb').classList.toggle('on', c.checked); }); });
      };
      wire();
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
