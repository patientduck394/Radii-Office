/* Pally Warp editor (Unlicense): drag the points of the net on top of a text, picture or shape to bend it. Presets (Arc, Wave, Flag, Bulge...) fill the net for you.
   Double-click a point to put it back. Esc or Done leaves. The math is in warp.js. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !PL || !PL.warpField) return;
  var $ = function (id) { return document.getElementById(id); }, NS = 'http://www.w3.org/2000/svg';
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function scale() { var r = $('page').getBoundingClientRect(); return r.width / pg().w; }
  function toPage(e) { var r = $('page').getBoundingClientRect(), k = r.width / pg().w; return { x: (e.clientX - r.left) / k, y: (e.clientY - r.top) / k }; }
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
  function frame(e) { var r = (e.rot || 0) * Math.PI / 180; return { cx: e.x + e.w / 2, cy: e.y + e.h / 2, c: Math.cos(r), s: Math.sin(r), fx: e.flipX ? -1 : 1, fy: e.flipY ? -1 : 1 }; }
  function l2p(F, lx, ly) { var a = lx * F.fx, b = ly * F.fy; return [F.cx + a * F.c - b * F.s, F.cy + a * F.s + b * F.c]; }
  function p2l(F, px, py) { var dx = px - F.cx, dy = py - F.cy; return [(dx * F.c + dy * F.s) * F.fx, (-dx * F.s + dy * F.c) * F.fy]; }
  var active = false, el = null, layer = null, svg = null, bar = null, drag = null, hover = -1, preset = '', amt = 0.5;
  var kinds = { text: 1, image: 1, shape: 1 };

  function ensure(e) { if (!e.warp || !e.warp.p) { var n = 5, p = []; for (var i = 0; i < n * n * 2; i++) p.push(0); e.warp = { n: n, p: p, on: true }; } e.warp.on = true; }
  function pointPage(e, i, j) { var w = e.warp, n = w.n, k = (j * n + i) * 2, u = i / (n - 1) + w.p[k], v = j / (n - 1) + w.p[k + 1]; return l2p(frame(e), (u - 0.5) * e.w, (v - 0.5) * e.h); }

  function draw() {
    if (!svg || !el) { if (svg) svg.innerHTML = ''; return; }
    var k = scale() || 1, c = 1 / k, w = el.warp, n = w.n, h = '', i, j, t, F = frame(el);
    // the edge of the element as it is now
    var corners = [[0, 0], [1, 0], [1, 1], [0, 1]].map(function (q) { return l2p(F, (q[0] - 0.5) * el.w, (q[1] - 0.5) * el.h); });
    h += '<polygon points="' + corners.map(function (q) { return q[0] + ',' + q[1]; }).join(' ') + '" fill="none" stroke="#ffffff" stroke-opacity=".55" stroke-width="' + c + '" stroke-dasharray="' + 4 * c + ' ' + 4 * c + '"/>';
    // the net: smooth lines that follow the real surface
    function line(fn) { var d = ''; for (t = 0; t <= 40; t++) { var q = fn(t / 40); d += (t ? 'L' : 'M') + q[0] + ' ' + q[1]; } return d; }
    function at(u, v) { var d = PL.warpField(w, u, v); return l2p(F, (u + d[0] - 0.5) * el.w, (v + d[1] - 0.5) * el.h); }
    for (j = 0; j < n; j++) { var vv = j / (n - 1); h += '<path d="' + line(function (s) { return at(s, vv); }) + '" fill="none" stroke="#22d3ee" stroke-width="' + 1.3 * c + '" opacity=".9"/>'; }
    for (i = 0; i < n; i++) { var uu = i / (n - 1); h += '<path d="' + line(function (s) { return at(uu, s); }) + '" fill="none" stroke="#22d3ee" stroke-width="' + 1.3 * c + '" opacity=".9"/>'; }
    for (j = 0; j < n; j++) for (i = 0; i < n; i++) {
      var pp = pointPage(el, i, j), idx = j * n + i, on = drag && drag.i === idx, near = hover === idx, r = (on || near ? 7 : 5.5) * c, moved = Math.abs(w.p[idx * 2]) + Math.abs(w.p[idx * 2 + 1]) > 1e-4;
      h += '<rect x="' + (pp[0] - r) + '" y="' + (pp[1] - r) + '" width="' + r * 2 + '" height="' + r * 2 + '" rx="' + 1.5 * c + '" fill="' + (on ? '#ff8a1f' : moved ? '#ffd9b3' : '#ffffff') + '" stroke="#0b1220" stroke-width="' + 1.4 * c + '" transform="rotate(' + (el.rot || 0) + ' ' + pp[0] + ' ' + pp[1] + ')"/>';
    }
    svg.innerHTML = h;
  }
  function hit(pos) {
    var k = scale() || 1, tol = 11 / k, w = el.warp, n = w.n, best = -1, bd = tol;
    for (var j = 0; j < n; j++) for (var i = 0; i < n; i++) { var pp = pointPage(el, i, j), d = Math.hypot(pp[0] - pos.x, pp[1] - pos.y); if (d <= bd) { bd = d; best = j * n + i; } }
    return best;
  }
  function elementAt(pos) {
    var els = pg().els.slice().reverse();
    for (var i = 0; i < els.length; i++) { var e = els[i]; if (e.hidden || e.locked || !kinds[e.type]) continue; var F = frame(e), q = p2l(F, pos.x, pos.y); if (Math.abs(q[0]) <= e.w / 2 + 3 && Math.abs(q[1]) <= e.h / 2 + 3) return e; }
    return null;
  }
  function flush(commit) { P.drawPage(); draw(); if (commit) { P.commit(); P.select([el.id]); } syncBar(); }
  function down(e) {
    if (e.button !== 0) return; e.preventDefault(); var pos = toPage(e), i = el ? hit(pos) : -1;
    if (i >= 0) { layer.setPointerCapture(e.pointerId); drag = { i: i, moved: false }; draw(); return; }
    var o = elementAt(pos); if (o) select(o);
  }
  function move(e) {
    var pos = toPage(e); if (!el) return;
    if (!drag) { var h = hit(pos); if (h !== hover) { hover = h; draw(); layer.style.cursor = h >= 0 ? 'grab' : 'default'; } return; }
    drag.moved = true; var F = frame(el), q = p2l(F, pos.x, pos.y), w = el.warp, n = w.n, i = drag.i % n, j = Math.floor(drag.i / n);
    var u = (q[0] + el.w / 2) / el.w, v = (q[1] + el.h / 2) / el.h, dx = u - i / (n - 1), dy = v - j / (n - 1);
    if (e.shiftKey) { if (Math.abs(dx) > Math.abs(dy)) dy = 0; else dx = 0; }
    w.p[drag.i * 2] = Math.round(clamp(dx, -3, 3) * 10000) / 10000; w.p[drag.i * 2 + 1] = Math.round(clamp(dy, -3, 3) * 10000) / 10000; preset = ''; flush(false);
  }
  function up(e) { var m = drag && drag.moved; drag = null; try { layer.releasePointerCapture(e.pointerId); } catch (x) { } if (m) flush(true); else draw(); }
  function dbl(e) { var i = el ? hit(toPage(e)) : -1; if (i >= 0) { el.warp.p[i * 2] = 0; el.warp.p[i * 2 + 1] = 0; preset = ''; flush(true); } }

  function setPreset(kind) {
    preset = kind; if (!kind) return; var n = el.warp.n; el.warp.p = PL.warpPreset(kind, amt, n, el.w / Math.max(1, el.h)); el.warp.on = true; flush(true);
  }
  function syncBar() {
    if (!bar) return; var sel = bar.querySelector('[data-a=pre]'), r = bar.querySelector('[data-a=amt]'), g = bar.querySelector('[data-a=grid]'), who = bar.querySelector('em');
    sel.value = preset; r.disabled = !preset; r.value = Math.round(amt * 100); if (el) g.value = String(el.warp.n); who.textContent = el ? (el.type === 'text' ? 'Text' : el.type === 'image' ? 'Picture' : 'Shape') : 'Click something to warp it';
    bar.classList.toggle('has', !!el);
  }
  function select(o) { el = o; ensure(o); P.select([o.id]); preset = ''; hover = -1; syncBar(); draw(); }
  function start(target) {
    var ids = P.sel(), cand = target || pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0 && kinds[e.type]; })[0];
    if (active) { if (cand) select(cand); return; }
    active = true; el = null; drag = null; hover = -1; preset = ''; var page = $('page');
    layer = document.createElement('div'); layer.className = 'pen-layer'; layer.style.cursor = 'default';
    svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'pen-svg'); svg.setAttribute('viewBox', '0 0 ' + pg().w + ' ' + pg().h); svg.setAttribute('preserveAspectRatio', 'none'); layer.appendChild(svg); page.appendChild(layer); document.body.classList.add('pen-on', 'wp-on');
    layer.addEventListener('pointerdown', down); layer.addEventListener('pointermove', move); layer.addEventListener('pointerup', up); layer.addEventListener('pointercancel', up); layer.addEventListener('dblclick', dbl);
    bar = document.createElement('div'); bar.className = 'nebar wpbar';
    bar.innerHTML = '<b>Warp</b><em></em><i></i><select data-a="pre" title="A ready-made bend"><option value="">Custom</option>' + PL.WARPS.map(function (w) { return '<option value="' + w[0] + '">' + w[1] + '</option>'; }).join('') + '</select><label class="wpl" title="How strong the bend is">Amount <input type="range" data-a="amt" min="-100" max="100" step="1" value="50"></label><label class="wpl" title="How many points the net has">Points <select data-a="grid"><option value="3">3 x 3</option><option value="5">5 x 5</option><option value="7">7 x 7</option></select></label><i></i><button type="button" data-a="reset">Reset</button><button type="button" class="pri" data-a="done">Done</button>';
    $('work').appendChild(bar);
    bar.querySelector('[data-a=pre]').onchange = function (ev) { if (!el) return; if (!ev.target.value) { preset = ''; return; } setPreset(ev.target.value); };
    bar.querySelector('[data-a=amt]').oninput = function (ev) { amt = +ev.target.value / 100; if (el && preset) { el.warp.p = PL.warpPreset(preset, amt, el.warp.n, el.w / Math.max(1, el.h)); flush(false); } };
    bar.querySelector('[data-a=amt]').onchange = function () { if (el && preset) flush(true); };
    bar.querySelector('[data-a=grid]').onchange = function (ev) { if (!el) return; el.warp = PL.warpResample(el.warp, +ev.target.value); flush(true); };
    bar.querySelector('[data-a=reset]').onclick = function () { if (!el) return; el.warp.p = el.warp.p.map(function () { return 0; }); preset = ''; flush(true); };
    bar.querySelector('[data-a=done]').onclick = stop;
    if (cand) select(cand); else { syncBar(); X && X.toast && X.toast('Warp! Click a text, picture or shape to bend it!'); }
  }
  function cleanup(e) { if (e && e.warp && !PL.warpOn(e)) delete e.warp; }
  function stop() {
    if (!active) return; active = false; cleanup(el); if (layer) layer.remove(); if (bar) bar.remove(); layer = svg = bar = null; document.body.classList.remove('pen-on', 'wp-on');
    var was = el; el = null; drag = null; if (was) { P.drawPage(); P.commit(); P.select([was.id]); }
  }
  window.addEventListener('keydown', function (e) {
    if (!active) return; var t = e.target; if (t && (/^(INPUT|TEXTAREA)$/.test(t.tagName) || t.isContentEditable)) return;
    if ((e.ctrlKey || e.metaKey) && /^[zy]$/i.test(e.key)) { setTimeout(function () { if (!el) return; var f = pg().els.filter(function (o) { return o.id === el.id; })[0]; if (!f) { stop(); return; } el = f; ensure(el); syncBar(); draw(); }, 50); return; }
    if (e.key === 'Escape' || e.key === 'Enter') { e.preventDefault(); e.stopImmediatePropagation(); stop(); }
  }, true);
  window.PallyWarp = { start: start, stop: stop, isOn: function () { return active; }, remove: function (e) { delete e.warp; } };
})();
