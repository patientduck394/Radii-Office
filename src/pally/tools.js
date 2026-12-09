/* Pally Tools (Unlicense / CC0): the left toolbar. Drawing tools (Select, Hand, Pen, Rectangle, Ellipse, Line, Text, Eyedropper) and the tool panels
   (Effects, Transform, Arrange, Repeat, Mask, Adjust, Blend, Shape math, Auto layout, Components, Styles, Grid, Snaps, Inspect, Flowbin).
   The panels open next to the toolbar. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PLg = window.PL; if (!P || !X) return;
  var $ = function (id) { return document.getElementById(id); };
  var el = X.el, uid = X.uid;
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function sels() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  function V(n) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function apply(o) { P.setProps(o); }
  function redraw() { P.drawPage(); P.select(P.sel()); }
  function bbox(l) { return X.bbox(l); }
  function copyOf(e) { return JSON.parse(JSON.stringify(e)); }
  function range(label, key, v, min, max, step, unit) { return '<label>' + label + '<input type="range" data-r="' + key + '" min="' + min + '" max="' + max + '" step="' + (step || 1) + '" value="' + v + '"><b>' + v + (unit || '') + '</b></label>'; }
  function bindRanges(p, fn, commit) { p.querySelectorAll('input[data-r]').forEach(function (r) { r.oninput = function () { r.nextSibling.textContent = r.value + (r.dataset.u || ''); fn(r.dataset.r, +r.value); }; r.onchange = function () { if (commit) commit(); }; }); }

  /* ---------- the current tool ---------- */
  var current = 'select';
  function mark(name) { current = name || (window.PallyDraw && PallyDraw.mode()) || (window.PallyPen && PallyPen.isOn && PallyPen.isOn() ? 'pen' : 'select'); [].forEach.call(document.querySelectorAll('#rail [data-tool]'), function (b) { b.classList.toggle('on', b.dataset.tool === current); }); }
  function set(name) {
    if (window.PallyPen && PallyPen.isOn()) PallyPen.stop(); if (window.PallyDraw) PallyDraw.stop();
    if (name === 'pen') PallyPen.start(); else if (name !== 'select' && window.PallyDraw) PallyDraw.start(name);
    mark(name === 'eyedrop' ? null : name === 'select' ? 'select' : name);
  }
  document.addEventListener('keydown', function (e) {
    var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable) || e.ctrlKey || e.metaKey || e.altKey) return;
    var k = e.key.toLowerCase(), m = { v: 'select', h: 'hand', r: 'rect', o: 'ellipse', l: 'line', t: 'text', i: 'eyedrop', u: 'image' }[k]; if (m === 'image') { e.preventDefault(); var f = $('file'); if (f) f.click(); } else if (m) { e.preventDefault(); set(m); }
  });

  /* ---------- Effects ---------- */
  var SHADOWS = [['None', null], ['Soft', { x: 0, y: 10, b: 28, c: 'rgba(0,0,0,.35)' }], ['Hard', { x: 8, y: 8, b: 0, c: 'rgba(0,0,0,.55)' }], ['Float', { x: 0, y: 24, b: 40, c: 'rgba(0,0,0,.3)' }], ['Long', { x: 22, y: 22, b: 0, c: 'rgba(0,0,0,.3)' }], ['Close', { x: 0, y: 3, b: 6, c: 'rgba(0,0,0,.4)' }]];
  X.btn('auto', 'Effects', function (a) {
    var l = sels(); if (!l.length) { X.toast('Pick something to add an effect to!'); return; }
    var e = l[0], sh = e.shadow || { x: 0, y: 8, b: 20, c: 'rgba(0,0,0,.35)' };
    var h = '<h5>Effects</h5><div class="af-looks">' + SHADOWS.map(function (s, i) { return '<button data-s="' + i + '">' + s[0] + '</button>'; }).join('') + '</div>' + range('Shadow X', 'x', sh.x, -60, 60) + range('Shadow Y', 'y', sh.y, -60, 60) + range('Shadow blur', 'b', sh.b, 0, 80) + range('Blur', 'blur', e.blur || 0, 0, 30);
    if (e.type === 'text') h += '<h5 style="margin-top:12px">Text effects</h5><div class="af-looks">' + PLg.fxOrder.map(function (k) { return '<button data-fx="' + k + '"' + ((e.fx && e.fx.k) === k || (!e.fx && k === 'none') ? ' style="border-color:var(--acc);color:var(--acc)"' : '') + '>' + (k === 'none' ? 'None' : (PLg.FX[k] || {}).name || k) + '</button>'; }).join('') + '</div>';
    X.open(a, h, function (p) {
      var cur = Object.assign({}, sh);
      p.querySelectorAll('[data-s]').forEach(function (b) { b.onclick = function () { apply({ shadow: SHADOWS[+b.dataset.s][1] ? Object.assign({}, SHADOWS[+b.dataset.s][1]) : null }); X.closePop(); }; });
      bindRanges(p, function (k, v) { if (k === 'blur') apply({ blur: v }); else { cur[k] = v; apply({ shadow: Object.assign({}, cur) }); } });
      p.querySelectorAll('[data-fx]').forEach(function (b) { b.onclick = function () { apply({ fx: b.dataset.fx === 'none' ? null : PLg.fxMake(b.dataset.fx) }); X.closePop(); }; });
    });
  });

  /* ---------- Transform ---------- */
  X.btn('auto', 'Transform', function (a) {
    var l = sels(); if (!l.length) { X.toast('Pick something to transform!'); return; }
    X.open(a, '<h5>Transform</h5><div class="pro-row"><button data-t="r-90">Rotate -90</button><button data-t="r90">Rotate 90</button><button data-t="r180">Rotate 180</button></div><div class="pro-row"><button data-t="fx">Flip left to right</button><button data-t="fy">Flip top to bottom</button></div>' + range('Scale', 'sc', 100, 10, 300, 1, '%') + '<label>Rotation<input type="number" id="trot" value="' + Math.round(l[0].rot || 0) + '"></label><button class="pro-go" id="treset">Reset rotation and flips</button>', function (p) {
      p.querySelectorAll('[data-t]').forEach(function (b) { b.onclick = function () { var t = b.dataset.t; l = sels(); l.forEach(function (e) { if (t[0] === 'r') e.rot = ((e.rot || 0) + parseInt(t.slice(1), 10) + 360) % 360; else if (t === 'fx') e.flipX = !e.flipX; else e.flipY = !e.flipY; }); redraw(); P.commit(); }; });
      var base = null; bindRanges(p, function (k, v) { if (!base) base = sels().map(function (e) { return { e: e, x: e.x + e.w / 2, y: e.y + e.h / 2, w: e.w, h: e.h, s: e.size }; }); base.forEach(function (b) { b.e.w = Math.max(2, Math.round(b.w * v / 100)); b.e.h = Math.max(2, Math.round(b.h * v / 100)); if (b.s) b.e.size = Math.round(b.s * v / 100); b.e.x = Math.round(b.x - b.e.w / 2); b.e.y = Math.round(b.y - b.e.h / 2); }); redraw(); }, function () { base = null; P.commit(); });
      p.querySelector('#trot').onchange = function (ev) { apply({ rot: +ev.target.value || 0 }); };
      p.querySelector('#treset').onclick = function () { apply({ rot: 0, flipX: false, flipY: false }); X.closePop(); };
    });
  });

  /* ---------- Arrange ---------- */
  function moveZ(how) { var p = pg(), ids = P.sel(), l = sels(); if (!l.length) return; var rest = p.els.filter(function (e) { return ids.indexOf(e.id) < 0; });
    if (how === 'front') p.els = rest.concat(l); else if (how === 'back') p.els = l.concat(rest);
    else { var idx = p.els.indexOf(l[how === 'up' ? l.length - 1 : 0]); var arr = p.els.slice(); l.forEach(function (e) { arr.splice(arr.indexOf(e), 1); }); var at = Math.max(0, Math.min(arr.length, idx + (how === 'up' ? 1 - (l.length - 1) : -1))); arr.splice.apply(arr, [at, 0].concat(l)); p.els = arr; }
    P.drawPage(); P.select(ids); P.commit(); }
  function distribute(axis) { var l = sels().slice().sort(function (a, b) { return axis === 'x' ? a.x - b.x : a.y - b.y; }); if (l.length < 3) { X.toast('Pick three or more things to distribute!'); return; } var b = bbox(l), tot = l.reduce(function (s, e) { return s + (axis === 'x' ? e.w : e.h); }, 0), gap = ((axis === 'x' ? b.w : b.h) - tot) / (l.length - 1), pos = axis === 'x' ? b.x : b.y; l.forEach(function (e) { if (axis === 'x') { e.x = Math.round(pos); pos += e.w + gap; } else { e.y = Math.round(pos); pos += e.h + gap; } }); redraw(); P.commit(); }
  function pageAlign(how) { var p = pg(); sels().forEach(function (e) { if (how === 'l') e.x = 0; if (how === 'c') e.x = Math.round(p.w / 2 - e.w / 2); if (how === 'r') e.x = p.w - e.w; if (how === 't') e.y = 0; if (how === 'm') e.y = Math.round(p.h / 2 - e.h / 2); if (how === 'b') e.y = p.h - e.h; }); redraw(); P.commit(); }
  X.btn('auto', 'Arrange', function (a) {
    if (!sels().length) { X.toast('Pick something to arrange!'); return; }
    X.open(a, '<h5>Arrange</h5><div class="pro-row"><button data-z="front">To front</button><button data-z="up">Forward</button></div><div class="pro-row"><button data-z="down">Backward</button><button data-z="back">To back</button></div><h5 style="margin-top:12px">Align to the page</h5><div class="pro-row"><button data-a="l">Left</button><button data-a="c">Center</button><button data-a="r">Right</button></div><div class="pro-row"><button data-a="t">Top</button><button data-a="m">Middle</button><button data-a="b">Bottom</button></div><h5 style="margin-top:12px">Space evenly</h5><div class="pro-row"><button data-d="x">Across</button><button data-d="y">Down</button></div><div class="pro-row"><button data-g="1">Group</button><button data-g="0">Ungroup</button><button data-k="1">Lock</button></div>', function (p) {
      p.querySelectorAll('[data-z]').forEach(function (b) { b.onclick = function () { moveZ(b.dataset.z); }; }); p.querySelectorAll('[data-a]').forEach(function (b) { b.onclick = function () { pageAlign(b.dataset.a); }; }); p.querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { distribute(b.dataset.d); }; });
      p.querySelector('[data-g="1"]').onclick = function () { var l = sels(); if (l.length < 2) { X.toast('Pick two or more things to group!'); return; } var g = uid(); l.forEach(function (e) { e.g = g; }); redraw(); P.commit(); X.closePop(); };
      p.querySelector('[data-g="0"]').onclick = function () { sels().forEach(function (e) { delete e.g; }); redraw(); P.commit(); X.closePop(); };
      p.querySelector('[data-k="1"]').onclick = function () { var l = sels(), to = !l.every(function (e) { return e.locked; }); l.forEach(function (e) { e.locked = to; }); redraw(); P.commit(); X.closePop(); };
    });
  });

  /* ---------- Repeat ---------- */
  function repeat(o) {
    var l = sels(); if (!l.length) return; var b = bbox(l), p = pg(), made = [], n = o.count;
    for (var i = 1; i < n; i++) {
      var dx = 0, dy = 0, rot = 0;
      if (o.mode === 'row') dx = i * (b.w + o.gap); else if (o.mode === 'column') dy = i * (b.h + o.gap);
      else if (o.mode === 'grid') { var c = Math.max(1, o.cols); dx = (i % c) * (b.w + o.gap); dy = Math.floor(i / c) * (b.h + o.gap); }
      else if (o.mode === 'circle') { var a = i * 2 * Math.PI / n, r = o.radius; dx = Math.sin(a) * r; dy = r - Math.cos(a) * r; rot = o.turn ? a * 180 / Math.PI : 0; }
      var g = uid(); l.forEach(function (e) { var c2 = copyOf(e); c2.id = 'e' + uid(); c2.x = Math.round(e.x + dx); c2.y = Math.round(e.y + dy); if (rot) c2.rot = ((e.rot || 0) + rot) % 360; if (e.g) c2.g = g + e.g; p.els.push(c2); made.push(c2.id); });
    }
    P.drawPage(); P.select(made); P.commit();
  }
  function mirror(axis) { var l = sels(), b = bbox(l), p = pg(), made = []; if (!l.length) return; l.forEach(function (e) { var c = copyOf(e); c.id = 'e' + uid(); if (axis === 'x') { c.x = Math.round(b.x + b.w + (b.x + b.w - (e.x + e.w))); c.flipX = !e.flipX; } else { c.y = Math.round(b.y + b.h + (b.y + b.h - (e.y + e.h))); c.flipY = !e.flipY; } delete c.g; p.els.push(c); made.push(c.id); }); P.drawPage(); P.select(made); P.commit(); }
  X.btn('auto', 'Repeat', function (a) {
    if (!sels().length) { X.toast('Pick something to repeat!'); return; }
    X.open(a, '<h5>Repeat</h5><div class="pro-seg" data-k="m"><button class="on" data-v="row">Row</button><button data-v="column">Column</button><button data-v="grid">Grid</button><button data-v="circle">Circle</button></div>' + range('Copies', 'count', 5, 2, 40) + range('Gap', 'gap', 20, 0, 200) + range('Columns', 'cols', 3, 1, 10) + range('Radius', 'radius', 240, 40, 700) + '<label>Turn each copy<input type="checkbox" id="rturn" checked></label><button class="pro-go" id="rgo">Repeat</button><div class="pro-row"><button data-mi="x">Mirror right</button><button data-mi="y">Mirror down</button></div>', function (p) {
      var o = { mode: 'row', count: 5, gap: 20, cols: 3, radius: 240, turn: true };
      p.querySelector('[data-k=m]').onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; p.querySelectorAll('[data-k=m] button').forEach(function (x) { x.classList.toggle('on', x === b); }); o.mode = b.dataset.v; };
      bindRanges(p, function (k, v) { o[k] = v; }); p.querySelector('#rturn').onchange = function (ev) { o.turn = ev.target.checked; };
      p.querySelector('#rgo').onclick = function () { repeat(o); X.closePop(); }; p.querySelectorAll('[data-mi]').forEach(function (b) { b.onclick = function () { mirror(b.dataset.mi); X.closePop(); }; });
    });
  });

  /* ---------- Mask ---------- */
  X.btn('auto', 'Mask', function (a) {
    var l = sels().filter(function (e) { return e.type === 'image' || e.type === 'shape'; }); if (!l.length) { X.toast('Pick a picture or a shape to mask!'); return; }
    X.open(a, '<h5>Mask</h5><div class="af-bool"><button data-m="circle">Circle</button><button data-m="pill">Pill</button><button data-m="round">Rounded</button><button data-m="square">Square</button></div>' + range('Corners', 'rad', Math.round(l[0].radius || 0), 0, 300) + '<div class="pro-row"><button data-sq="1">Make it square</button></div>', function (p) {
      p.querySelectorAll('[data-m]').forEach(function (b) { b.onclick = function () { sels().forEach(function (e) { var m = Math.min(e.w, e.h); e.radius = b.dataset.m === 'circle' || b.dataset.m === 'pill' ? Math.round(m / 2) : b.dataset.m === 'round' ? Math.round(m * 0.18) : 0; }); redraw(); P.commit(); }; });
      bindRanges(p, function (k, v) { sels().forEach(function (e) { e.radius = v; }); redraw(); }, function () { P.commit(); });
      p.querySelector('[data-sq]').onclick = function () { sels().forEach(function (e) { var m = Math.min(e.w, e.h); e.x += (e.w - m) / 2; e.y += (e.h - m) / 2; e.w = e.h = m; }); redraw(); P.commit(); };
    });
  });

  /* ---------- the left toolbar ---------- */
  var DRAW = [['select', 'Select (V)', 'move'], ['hand', 'Hand (H)', 'hand'], ['pen', 'Pen (P)', 'spline'], ['rect', 'Rectangle (R)', 'square'], ['ellipse', 'Ellipse (O)', 'circle'], ['line', 'Line (L)', 'minus'], ['text', 'Text (T)', 'type'], ['image', 'Image (U)', 'image'], ['eyedrop', 'Eyedropper (I)', 'pipette']];
  var IC = { 'Effects': 'sparkles', 'Transform': 'maximize', 'Arrange': 'blocks', 'Repeat': 'repeat', 'Mask': 'crop', 'Adjust': 'contrast', 'Blend': 'blend', 'Shape math': 'combine', 'Auto layout': 'layout-grid', 'Components': 'component', 'Styles': 'palette', 'Grid': 'ruler', 'Snaps': 'magnet', 'Inspect': 'code', 'Flowbin': 'share' };
  var ORDER = [['Effects', 'Transform', 'Arrange', 'Repeat', 'Mask', 'Adjust', 'Blend', 'Shape math'], ['Auto layout', 'Components', 'Styles', 'Grid', 'Snaps', 'Inspect', 'Flowbin']];
  window.PallyRail = function (rail) {
    DRAW.forEach(function (t) { var b = el('button', 'tool' + (t[0] === current ? ' on' : ''), V(t[2])); b.type = 'button'; b.title = t[1]; b.dataset.tool = t[0]; b.addEventListener('click', function (ev) { ev.stopPropagation(); X.closePop(); if (t[0] === 'image') { set('select'); var f = $('file'); if (f) f.click(); return; } set(t[0]); }); rail.appendChild(b); });
    var by = {}; X.reg.forEach(function (r) { by[r.label] = r; });
    ORDER.forEach(function (g) { rail.appendChild(el('hr', 'rsep')); g.forEach(function (n) { var r = by[n]; if (!r) return; var b = el('button', '', V(IC[n] || 'sparkles')); b.type = 'button'; b.title = n; b.addEventListener('click', function (ev) { ev.stopPropagation(); r.fn(b); }); rail.appendChild(b); }); });
  };
  window.PallyTools = { set: set, mark: mark };
  setTimeout(function () { if (P.render) P.render(); }, 30);
})();
