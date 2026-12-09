/* Pally Draw (Unlicense / CC0): the drawing tools of the left toolbar: Hand, Rectangle, Ellipse, Line, Text and the Eyedropper.
   Drag on the page to draw (Shift keeps a square or circle, Alt draws from the center). Snaps follow the Pen's snap settings (Alt switches them off). */
(function () {
  'use strict';
  var P = window.Palette, PLg = window.PL, X = window.PallyPro; if (!P || !PLg) return;
  var $ = function (id) { return document.getElementById(id); };
  var NS = 'http://www.w3.org/2000/svg';
  var mode = null, layer = null, svg = null, start = null, cur = null, dragEv = null, pan = null;
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function toPage(e) { var r = $('page').getBoundingClientRect(), k = r.width / pg().w; return { x: (e.clientX - r.left) / k, y: (e.clientY - r.top) / k }; }
  function snapped(e) { var p = toPage(e); if (window.PallyPen && PallyPen.snapAt) { var s = PallyPen.snapAt(p, e); return { x: s.x, y: s.y, info: s.info }; } return { x: p.x, y: p.y, info: null }; }
  function toast(m) { if (X && X.toast) X.toast(m); }
  function geom() {
    var a = start, b = cur, x1 = a.x, y1 = a.y, x2 = b.x, y2 = b.y;
    if (mode === 'line') { if (dragEv && dragEv.shiftKey) { var ang = Math.round(Math.atan2(y2 - y1, x2 - x1) / (Math.PI / 4)) * Math.PI / 4, len = Math.hypot(x2 - x1, y2 - y1); x2 = x1 + Math.cos(ang) * len; y2 = y1 + Math.sin(ang) * len; } return { x1: x1, y1: y1, x2: x2, y2: y2 }; }
    var w = x2 - x1, h = y2 - y1; if (dragEv && dragEv.shiftKey) { var m = Math.max(Math.abs(w), Math.abs(h)); w = Math.sign(w || 1) * m; h = Math.sign(h || 1) * m; }
    if (dragEv && dragEv.altKey) { x1 = a.x - w; y1 = a.y - h; w *= 2; h *= 2; }
    return { x: Math.min(x1, x1 + w), y: Math.min(y1, y1 + h), w: Math.abs(w), h: Math.abs(h) };
  }
  function draw() {
    if (!svg) return; var k = ($('page').getBoundingClientRect().width / pg().w) || 1, c = 1 / k, h = '', info = cur && cur.info;
    if (info) { info.v.forEach(function (x) { h += '<line x1="' + x + '" y1="0" x2="' + x + '" y2="' + pg().h + '" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>'; }); info.h.forEach(function (y) { h += '<line x1="0" y1="' + y + '" x2="' + pg().w + '" y2="' + y + '" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>'; }); }
    if (start && cur) { var g = geom();
      if (mode === 'line') h += '<line x1="' + g.x1 + '" y1="' + g.y1 + '" x2="' + g.x2 + '" y2="' + g.y2 + '" stroke="#ff8a1f" stroke-width="' + 2 * c + '"/>';
      else if (mode === 'ellipse') h += '<ellipse cx="' + (g.x + g.w / 2) + '" cy="' + (g.y + g.h / 2) + '" rx="' + g.w / 2 + '" ry="' + g.h / 2 + '" fill="rgba(255,138,31,.15)" stroke="#ff8a1f" stroke-width="' + 2 * c + '"/>';
      else h += '<rect x="' + g.x + '" y="' + g.y + '" width="' + g.w + '" height="' + g.h + '" fill="rgba(255,138,31,.15)" stroke="#ff8a1f" stroke-width="' + 2 * c + '"/>';
      var lab = mode === 'line' ? Math.round(Math.hypot(g.x2 - g.x1, g.y2 - g.y1)) + ' px' : Math.round(g.w) + ' x ' + Math.round(g.h);
      h += '<text x="' + (cur.x + 12 * c) + '" y="' + (cur.y + 22 * c) + '" font-size="' + 12 * c + '" font-family="Inter, sans-serif" font-weight="700" fill="#fff" paint-order="stroke" stroke="#000" stroke-width="' + 3 * c + '">' + lab + '</text>'; }
    svg.innerHTML = h;
  }
  function finishShape() {
    var u = Math.min(pg().w, pg().h), e, g = geom();
    if (mode === 'line') {
      var len = Math.hypot(g.x2 - g.x1, g.y2 - g.y1), ang = Math.atan2(g.y2 - g.y1, g.x2 - g.x1) * 180 / Math.PI;
      if (len < 6) { len = u * 0.3; ang = 0; g = { x1: start.x, y1: start.y, x2: start.x + len, y2: start.y }; }
      var th = Math.max(4, Math.round(u * 0.008)), mx = (g.x1 + g.x2) / 2, my = (g.y1 + g.y2) / 2;
      e = PLg.T.shape('line', Math.round(mx - len / 2), Math.round(my - th / 2), Math.round(len), th, '#ff8a1f', { rot: Math.round(ang * 10) / 10 });
    } else {
      var w = g.w, h = g.h; if (w < 6 && h < 6) { w = h = Math.round(u * 0.2); g = { x: start.x - w / 2, y: start.y - h / 2, w: w, h: h }; }
      e = PLg.T.shape(mode === 'ellipse' ? 'circle' : 'rect', Math.round(g.x), Math.round(g.y), Math.max(2, Math.round(w)), Math.max(2, Math.round(h)), '#ff8a1f', {});
    }
    stop(); P.addEl(e, true);
  }
  function down(e) {
    if (e.button !== 0) return; e.preventDefault(); layer.setPointerCapture(e.pointerId);
    if (mode === 'hand') { var sc = $('scroll'); pan = { x: e.clientX, y: e.clientY, l: sc.scrollLeft, t: sc.scrollTop }; return; }
    if (mode === 'text') { var p = snapped(e); stop(); P.addText('body'); var d = P.doc(), q = d.pages[d.cur], t = q.els[q.els.length - 1]; if (t) { t.x = Math.round(p.x); t.y = Math.round(p.y); P.drawPage(); P.select([t.id]); P.commit(); } return; }
    start = snapped(e); cur = start; dragEv = e; draw();
  }
  function move(e) {
    if (mode === 'hand') { if (pan) { var sc = $('scroll'); sc.scrollLeft = pan.l - (e.clientX - pan.x); sc.scrollTop = pan.t - (e.clientY - pan.y); } return; }
    cur = snapped(e); dragEv = e; draw();
  }
  function up(e) { if (mode === 'hand') { pan = null; return; } if (start) finishShape(); }
  function startMode(m) {
    stop(); if (m === 'eyedrop') { eyedrop(); return; }
    mode = m; var page = $('page'); layer = document.createElement('div'); layer.className = 'pen-layer draw-layer'; layer.style.cursor = m === 'hand' ? 'grab' : m === 'text' ? 'text' : 'crosshair';
    svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'pen-svg'); svg.setAttribute('viewBox', '0 0 ' + pg().w + ' ' + pg().h); svg.setAttribute('preserveAspectRatio', 'none'); layer.appendChild(svg); page.appendChild(layer);
    layer.addEventListener('pointerdown', down); layer.addEventListener('pointermove', move); layer.addEventListener('pointerup', up); document.body.classList.add('pen-on');
  }
  function stop() { if (layer) layer.remove(); layer = svg = null; start = cur = dragEv = pan = null; if (mode) { mode = null; if (!(window.PallyPen && PallyPen.isOn && PallyPen.isOn())) document.body.classList.remove('pen-on'); if (window.PallyTools) PallyTools.mark(null); } }
  function eyedrop() {
    if (!window.EyeDropper) { toast('This browser has no eyedropper. Try Chrome or Edge!'); if (window.PallyTools) PallyTools.mark(null); return; }
    new EyeDropper().open().then(function (r) { var l = P.sel().length ? P.sel() : []; var d = P.doc(), p = d.pages[d.cur]; var any = false; p.els.forEach(function (e) { if (l.indexOf(e.id) < 0) return; any = true; if (e.type === 'text') e.color = r.sRGBHex; else if (e.type === 'shape') e.fill = r.sRGBHex; }); if (any) { P.drawPage(); P.select(l); P.commit(); toast('Painted ' + r.sRGBHex.toUpperCase() + '!'); } else { try { navigator.clipboard.writeText(r.sRGBHex); } catch (x) { } toast('Picked ' + r.sRGBHex.toUpperCase() + ' and copied it!'); } }).catch(function () { }).then(function () { if (window.PallyTools) PallyTools.mark(null); });
  }
  document.addEventListener('keydown', function (e) { if (mode && e.key === 'Escape') { stop(); } }, true);
  window.PallyDraw = { start: startMode, stop: stop, mode: function () { return mode; } };
})();
