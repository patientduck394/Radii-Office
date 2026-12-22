/* Pally: Remove background (Unlicense). No AI model, no upload: it works from the colors of the picture itself, in this browser.
   1. It reads the colors along the picture's edge (or the spots you click) as "the background".
   2. Every pixel close enough to those colors, joined to the outside, becomes see-through (or everywhere, if you choose that).
   3. Trim and Soften clean the edge, and the Erase and Restore brushes fix whatever is left.
   It works best on plain or smoothly shaded backgrounds. */
(function () {
  'use strict';
  var PB = {}; if (typeof window !== 'undefined') window.PallyBG = PB;

  // ---------- the pixel work (no screen needed, so it can be tested on its own) ----------
  function dist(r1, g1, b1, r2, g2, b2) { var rm = (r1 + r2) / 2, dr = r1 - r2, dg = g1 - g2, db = b1 - b2; return Math.sqrt((2 + rm / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rm) / 256) * db * db); }
  // the main colors along the edge, found by a small k-means
  PB.edgeColors = function (d, w, h) {
    var pts = [], t = 2, step = Math.max(1, Math.round(Math.max(w, h) / 220));
    function add(x, y) { var i = (y * w + x) * 4; if (d[i + 3] > 40) pts.push([d[i], d[i + 1], d[i + 2]]); }
    for (var x = 0; x < w; x += step) for (var k = 0; k < t; k++) { add(x, k); add(x, h - 1 - k); }
    for (var y = 0; y < h; y += step) for (var k2 = 0; k2 < t; k2++) { add(k2, y); add(w - 1 - k2, y); }
    if (!pts.length) return [[255, 255, 255]];
    var cs = [pts[0]], far = pts[0], best = -1, i, j;
    for (j = 1; j < 3; j++) { best = -1; for (i = 0; i < pts.length; i += 3) { var m = 1e9; for (var c = 0; c < cs.length; c++) m = Math.min(m, dist(pts[i][0], pts[i][1], pts[i][2], cs[c][0], cs[c][1], cs[c][2])); if (m > best) { best = m; far = pts[i]; } } if (best < 40) break; cs.push(far); }
    for (var it = 0; it < 6; it++) {
      var sum = cs.map(function () { return [0, 0, 0, 0]; });
      for (i = 0; i < pts.length; i++) { var bi = 0, bd = 1e9; for (var c2 = 0; c2 < cs.length; c2++) { var dd = dist(pts[i][0], pts[i][1], pts[i][2], cs[c2][0], cs[c2][1], cs[c2][2]); if (dd < bd) { bd = dd; bi = c2; } } sum[bi][0] += pts[i][0]; sum[bi][1] += pts[i][1]; sum[bi][2] += pts[i][2]; sum[bi][3]++; }
      cs = cs.map(function (c3, n) { var s = sum[n]; return s[3] ? [s[0] / s[3], s[1] / s[3], s[2] / s[3], s[3]] : c3; });
    }
    var tot = pts.length; return cs.filter(function (c4) { return (c4[3] || tot) / tot > 0.08; }).map(function (c5) { return [c5[0], c5[1], c5[2]]; });
  };
  // opts: { colors, tol (0-100), mode ('outside' | 'all'), trim (px), soft (px) }; manual: Uint8Array (1 erased, 2 restored) or null. Returns the alpha channel.
  PB.alpha = function (d, w, h, o, manual) {
    var n = w * h, thr = o.tol * 4.4, cs = o.colors, i, near = new Uint8Array(n), M = new Uint8Array(n);
    for (i = 0; i < n; i++) { var p = i * 4, m = 1e9; if (d[p + 3] < 8) { near[i] = 1; continue; } for (var c = 0; c < cs.length; c++) { var dd = dist(d[p], d[p + 1], d[p + 2], cs[c][0], cs[c][1], cs[c][2]); if (dd < m) m = dd; } near[i] = m <= thr ? 1 : 0; }
    if (o.mode === 'all') M.set(near);
    else {
      var stack = new Int32Array(n), sp = 0;
      var push = function (k) { if (near[k] && !M[k]) { M[k] = 1; stack[sp++] = k; } };
      for (var x = 0; x < w; x++) { push(x); push((h - 1) * w + x); } for (var y = 0; y < h; y++) { push(y * w); push(y * w + w - 1); }
      while (sp) { var k2 = stack[--sp], kx = k2 % w; if (kx > 0) push(k2 - 1); if (kx < w - 1) push(k2 + 1); if (k2 >= w) push(k2 - w); if (k2 < n - w) push(k2 + w); }
    }
    var A = new Float32Array(n); for (i = 0; i < n; i++) A[i] = M[i] ? 0 : 255;
    // trim: shave the edge of what is kept, which removes the light halo around cut-out objects
    for (var t = 0; t < (o.trim | 0); t++) { var B = new Float32Array(A); for (var yy = 1; yy < h - 1; yy++) for (var xx = 1; xx < w - 1; xx++) { var q = yy * w + xx; if (A[q] > 0 && (A[q - 1] === 0 || A[q + 1] === 0 || A[q - w] === 0 || A[q + w] === 0)) B[q] = 0; } A = B; }
    // soften: a box blur, run twice, so the edge fades instead of stepping
    var r = Math.round(o.soft || 0); if (r > 0) { A = blur(A, w, h, r); A = blur(A, w, h, r); }
    var out = new Uint8ClampedArray(n); for (i = 0; i < n; i++) out[i] = manual && manual[i] === 1 ? 0 : manual && manual[i] === 2 ? 255 : A[i];
    return out;
  };
  function blur(A, w, h, r) {
    var T = new Float32Array(A.length), O = new Float32Array(A.length), x, y, s, k, cnt = 2 * r + 1;
    for (y = 0; y < h; y++) { s = 0; for (k = -r; k <= r; k++) s += A[y * w + Math.min(w - 1, Math.max(0, k))]; for (x = 0; x < w; x++) { T[y * w + x] = s / cnt; s += A[y * w + Math.min(w - 1, x + r + 1)] - A[y * w + Math.max(0, x - r)]; } }
    for (x = 0; x < w; x++) { s = 0; for (k = -r; k <= r; k++) s += T[Math.min(h - 1, Math.max(0, k)) * w + x]; for (y = 0; y < h; y++) { O[y * w + x] = s / cnt; s += T[Math.min(h - 1, y + r + 1) * w + x] - T[Math.max(0, y - r) * w + x]; } }
    return O;
  }
  // o (optional): { key: [r,g,b] (the background color), spill: 0-100, w, h }. Spill cleanup: along the cut edge, a green (or blue, or red) screen leaves a tinted rim on the subject,
  // so on those edge pixels the key color's channel is pulled down to the next strongest channel
  PB.apply = function (srcData, A, o) {
    var out = new Uint8ClampedArray(srcData), n = A.length, i;
    for (i = 0; i < n; i++) out[i * 4 + 3] = Math.min(out[i * 4 + 3], A[i]);
    if (o && o.spill > 0 && o.key && o.w) {
      var w = o.w, h = o.h, kc = o.key, ch = kc[1] >= kc[0] && kc[1] >= kc[2] ? 1 : kc[2] >= kc[0] && kc[2] >= kc[1] ? 2 : 0, sorted = kc.slice().sort(function (a, b) { return b - a; });
      if (sorted[0] - sorted[1] >= 30) {   // only a clearly green, blue or red screen leaves spill; a gray or white background does not
        var rad = Math.max(4, Math.round(Math.max(w, h) / 150)), band = new Uint8Array(n), x, y, dx, dy, t = o.spill / 100;
        for (y = 0; y < h; y++) for (x = 0; x < w; x++) { var k = y * w + x; if (A[k] < 6) continue; var edge = A[k] < 250; if (!edge) for (dy = -rad; dy <= rad && !edge; dy += rad) for (dx = -rad; dx <= rad; dx += rad) { var xx = x + dx, yy = y + dy; if (xx < 0 || yy < 0 || xx >= w || yy >= h) continue; if (A[yy * w + xx] < 30) { edge = true; break; } } if (edge) band[k] = 1; }
        for (i = 0; i < n; i++) { if (!band[i]) continue; var p = i * 4, others = [0, 1, 2].filter(function (c) { return c !== ch; }), lim = Math.max(out[p + others[0]], out[p + others[1]]); if (out[p + ch] > lim) out[p + ch] = Math.round(out[p + ch] - (out[p + ch] - lim) * t); }
      }
    }
    return out;
  };
  // the manual layer at another size (for the full-size result)
  PB.scaleManual = function (m, w0, h0, w1, h1) { if (!m) return null; var o = new Uint8Array(w1 * h1); for (var y = 0; y < h1; y++) { var sy = Math.min(h0 - 1, Math.floor(y * h0 / h1)); for (var x = 0; x < w1; x++) o[y * w1 + x] = m[sy * w0 + Math.min(w0 - 1, Math.floor(x * w0 / w1))]; } return o; };

  // ---------- the window ----------
  var BACKS = [['Checker', ''], ['White', '#ffffff'], ['Black', '#0b0f14'], ['Orange', '#f97316'], ['Cyan', '#22d3ee']];
  PB.open = function (src, done) {
    if (typeof document === 'undefined') return;
    var im = new Image();
    im.onload = function () { build(im); };
    im.onerror = function () { alert('That picture could not be opened.'); };
    im.src = src;
    function build(img) {
      var FW = img.naturalWidth, FH = img.naturalHeight, k = Math.min(1, 900 / Math.max(FW, FH)), w = Math.max(1, Math.round(FW * k)), h = Math.max(1, Math.round(FH * k));
      var oc = document.createElement('canvas'); oc.width = w; oc.height = h; var ox = oc.getContext('2d', { willReadFrequently: true }); ox.drawImage(img, 0, 0, w, h);
      var orig = ox.getImageData(0, 0, w, h), od = orig.data;
      var st = { colors: PB.edgeColors(od, w, h), picked: false, tol: 18, trim: 1, soft: 1, spill: 80, mode: 'outside', tool: 'pick', brush: 36, back: 0, compare: false };
      var manual = new Uint8Array(w * h), undo = [], autoA = null;
      var back = el('div', 'dlg-back'), dlg = el('div', 'dlg bgr'); back.appendChild(dlg);
      dlg.innerHTML = '<h2>Remove background</h2><p class="bgsub">It reads the colors around the edge of the picture. Click the background to teach it a color, then trim and tidy.</p>' +
        '<div class="bgrow"><div class="bgview" id="bgview"><canvas id="bgc"></canvas></div><div class="bgside">' +
        '<div class="bgtools" id="bgtools"><button type="button" data-t="pick">Pick background</button><button type="button" data-t="erase">Erase</button><button type="button" data-t="restore">Restore</button></div>' +
        '<div class="bgcols" id="bgcols"></div>' +
        '<label class="bgl">Tolerance <b id="vtol"></b><input type="range" id="rtol" min="0" max="100" step="1"></label>' +
        '<label class="bgl">Trim the edge <b id="vtrim"></b><input type="range" id="rtrim" min="0" max="6" step="1"></label>' +
        '<label class="bgl">Soften <b id="vsoft"></b><input type="range" id="rsoft" min="0" max="8" step="1"></label>' +
        '<label class="bgl" title="A green or blue screen tints the edge of what you keep. This pulls that color back out of the edge.">Remove color fringe <b id="vspill"></b><input type="range" id="rspill" min="0" max="100" step="5"></label>' +
        '<label class="bgl" id="bgbrl">Brush size <b id="vbr"></b><input type="range" id="rbr" min="6" max="120" step="2"></label>' +
        '<div class="bgmode"><button type="button" data-m="outside">Only the outside</button><button type="button" data-m="all">Everywhere</button></div>' +
        '<div class="bgback" id="bgback"></div>' +
        '<div class="bgbtns"><button type="button" class="btn sm" id="bgauto">Auto again</button><button type="button" class="btn sm" id="bgundo">Undo brush</button><button type="button" class="btn sm" id="bgcmp" title="Hold to see the original">Hold: original</button></div>' +
        '</div></div><div class="row"><button type="button" class="btn" id="bgcancel">Cancel</button><button type="button" class="btn pri" id="bgok">Remove background</button></div>';
      document.body.appendChild(back);
      var q = function (id) { return dlg.querySelector('#' + id); }, cv = q('bgc'), cx = cv.getContext('2d'), view = q('bgview'); cv.width = w; cv.height = h;
      var res = document.createElement('canvas'); res.width = w; res.height = h; var rx = res.getContext('2d');
      function opts() { return { colors: st.colors, tol: st.tol, mode: st.mode, trim: st.trim, soft: st.soft }; }
      function recompute() { autoA = PB.alpha(od, w, h, opts(), null); paint(); }
      function paint() {
        var a = new Uint8ClampedArray(w * h); for (var i = 0; i < a.length; i++) a[i] = manual[i] === 1 ? 0 : manual[i] === 2 ? 255 : autoA[i];
        cx.clearRect(0, 0, w, h);
        if (st.compare) { cx.drawImage(oc, 0, 0); return; }
        rx.putImageData(new ImageData(PB.apply(od, a, { key: st.colors[0], spill: st.spill, w: w, h: h }), w, h), 0, 0); cx.drawImage(res, 0, 0);
      }
      var raf = 0; function later(f) { if (raf) return; raf = requestAnimationFrame(function () { raf = 0; f(); }); }
      function chrome() {
        [].forEach.call(dlg.querySelectorAll('#bgtools button'), function (b) { b.classList.toggle('on', b.dataset.t === st.tool); });
        [].forEach.call(dlg.querySelectorAll('.bgmode button'), function (b) { b.classList.toggle('on', b.dataset.m === st.mode); });
        q('vtol').textContent = st.tol; q('vtrim').textContent = st.trim + ' px'; q('vsoft').textContent = st.soft + ' px'; q('vspill').textContent = st.spill + '%'; q('rspill').value = st.spill; q('vbr').textContent = st.brush; q('rtol').value = st.tol; q('rtrim').value = st.trim; q('rsoft').value = st.soft; q('rbr').value = st.brush;
        q('bgbrl').style.display = st.tool === 'pick' ? 'none' : '';
        view.style.cursor = st.tool === 'pick' ? 'crosshair' : 'cell';
        var bk = BACKS[st.back]; view.style.background = bk[1] || ''; view.classList.toggle('checker', !bk[1]);
        var cols = q('bgcols'); cols.innerHTML = ''; st.colors.forEach(function (c, i) { var sw = el('button', 'bgsw'); sw.type = 'button'; sw.title = 'Background color ' + (i + 1) + ' (click to forget it)'; sw.style.background = 'rgb(' + Math.round(c[0]) + ',' + Math.round(c[1]) + ',' + Math.round(c[2]) + ')'; sw.addEventListener('click', function () { if (st.colors.length > 1) { st.colors.splice(i, 1); chrome(); recompute(); } }); cols.appendChild(sw); });
        var bb = q('bgback'); bb.innerHTML = '<span>Behind it</span>'; BACKS.forEach(function (b, i) { var sw = el('button', 'bgbk' + (i === st.back ? ' on' : '')); sw.type = 'button'; sw.title = b[0]; if (b[1]) sw.style.background = b[1]; else sw.classList.add('checker'); sw.addEventListener('click', function () { st.back = i; chrome(); }); bb.appendChild(sw); });
      }
      q('bgtools').addEventListener('click', function (e) { var b = e.target.closest('button'); if (b) { st.tool = b.dataset.t; chrome(); } });
      dlg.querySelector('.bgmode').addEventListener('click', function (e) { var b = e.target.closest('button'); if (b) { st.mode = b.dataset.m; chrome(); recompute(); } });
      [['rtol', 'tol'], ['rtrim', 'trim'], ['rsoft', 'soft'], ['rspill', 'spill'], ['rbr', 'brush']].forEach(function (p) { q(p[0]).addEventListener('input', function (e) { st[p[1]] = +e.target.value; chrome(); if (p[1] === 'spill') later(paint); else if (p[1] !== 'brush') later(recompute); }); });
      q('bgauto').addEventListener('click', function () { st.colors = PB.edgeColors(od, w, h); st.picked = false; st.tol = 18; st.mode = 'outside'; manual.fill(0); undo = []; chrome(); recompute(); });
      q('bgundo').addEventListener('click', function () { if (undo.length) { manual = undo.pop(); paint(); } });
      var cmp = q('bgcmp'); cmp.addEventListener('pointerdown', function () { st.compare = true; paint(); }); ['pointerup', 'pointerleave', 'pointercancel'].forEach(function (n) { cmp.addEventListener(n, function () { if (st.compare) { st.compare = false; paint(); } }); });
      // clicking and painting on the picture
      function at(e) { var r = cv.getBoundingClientRect(); return [(e.clientX - r.left) / r.width * w, (e.clientY - r.top) / r.height * h, w / r.width]; }
      var down = false, last = null;
      function stamp(p) { var rad = st.brush * p[2] / 2, v = st.tool === 'erase' ? 1 : 2, x0 = Math.max(0, Math.floor(p[0] - rad)), x1 = Math.min(w - 1, Math.ceil(p[0] + rad)), y0 = Math.max(0, Math.floor(p[1] - rad)), y1 = Math.min(h - 1, Math.ceil(p[1] + rad)); for (var y = y0; y <= y1; y++) for (var x = x0; x <= x1; x++) if ((x - p[0]) * (x - p[0]) + (y - p[1]) * (y - p[1]) <= rad * rad) manual[y * w + x] = v; }
      function stroke(p) { if (last) { var n = Math.ceil(Math.hypot(p[0] - last[0], p[1] - last[1]) / Math.max(1, st.brush * p[2] / 4)); for (var i = 1; i <= n; i++) stamp([last[0] + (p[0] - last[0]) * i / n, last[1] + (p[1] - last[1]) * i / n, p[2]]); } else stamp(p); last = p; later(paint); }
      cv.addEventListener('pointerdown', function (e) {
        var p = at(e); if (st.tool === 'pick') { var x = Math.max(0, Math.min(w - 1, Math.floor(p[0]))), y = Math.max(0, Math.min(h - 1, Math.floor(p[1]))), i = (y * w + x) * 4, c = [od[i], od[i + 1], od[i + 2]]; if (!st.picked) { st.colors = [c]; st.picked = true; } else if (st.colors.length < 5) st.colors.push(c); chrome(); recompute(); return; }
        down = true; last = null; undo.push(new Uint8Array(manual)); if (undo.length > 12) undo.shift(); cv.setPointerCapture(e.pointerId); stroke(p);
      });
      cv.addEventListener('pointermove', function (e) { if (down) stroke(at(e)); });
      ['pointerup', 'pointercancel'].forEach(function (n) { cv.addEventListener(n, function () { down = false; last = null; }); });
      var close = function () { document.removeEventListener('keydown', onKey, true); back.remove(); };
      function onKey(e) { if (e.key === 'Escape') { e.stopPropagation(); close(); } }
      document.addEventListener('keydown', onKey, true);
      q('bgcancel').addEventListener('click', close); back.addEventListener('pointerdown', function (e) { if (e.target === back) close(); });
      q('bgok').addEventListener('click', function () {
        var btn = q('bgok'); btn.disabled = true; btn.textContent = 'Working...';
        setTimeout(function () {
          var fc = document.createElement('canvas'); fc.width = FW; fc.height = FH; var fx = fc.getContext('2d', { willReadFrequently: true }); fx.drawImage(img, 0, 0); var fd = fx.getImageData(0, 0, FW, FH), s = FW / w;
          var A = PB.alpha(fd.data, FW, FH, { colors: st.colors, tol: st.tol, mode: st.mode, trim: Math.round(st.trim * s), soft: Math.round(st.soft * s) }, PB.scaleManual(manual, w, h, FW, FH));
          fx.putImageData(new ImageData(PB.apply(fd.data, A, { key: st.colors[0], spill: st.spill, w: FW, h: FH }), FW, FH), 0, 0); close(); done(fc.toDataURL('image/png'));
        }, 30);
      });
      chrome(); recompute();
    }
    function el(t, c) { var e = document.createElement(t); if (c) e.className = c; return e; }
  };
  if (typeof module !== 'undefined') module.exports = PB;
})();
