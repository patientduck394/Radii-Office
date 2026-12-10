/* Pally Pen (Unlicense / CC0): draw your own shapes with points and curves, with snapping.
   Click for a corner point, click and drag for a smooth curve, click the first point to close the shape, Enter or double-click to leave it open.
   Snaps (hold Alt to switch them off for a moment): other things' corners, edges and centers, the page edges and center, the grid, your own points,
   and Shift keeps the line at 0, 45 or 90 degrees. Esc cancels, Backspace takes the last point back. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PLg = window.PL; if (!P || !X || !PLg) return;
  var $ = function (id) { return document.getElementById(id); };
  var NS = 'http://www.w3.org/2000/svg';
  var opt = { objects: true, grid: true, angle: true, symmetry: true, parallel: true, lines: true, mirror: true, equal: true }; try { var o = JSON.parse(localStorage.getItem('pally_pen_snap') || 'null'); if (o) opt = Object.assign(opt, o); } catch (e) { }
  var redo = [], savedUR = null;
  var active = false, layer = null, svg = null, nodes = [], closed = false, cur = null, drag = null, snapInfo = null, btn = null;

  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function scale() { var r = $('page').getBoundingClientRect(); return r.width / pg().w; }
  function toPage(e) { var r = $('page').getBoundingClientRect(), k = r.width / pg().w; return { x: (e.clientX - r.left) / k, y: (e.clientY - r.top) / k }; }

  /* ---------- snapping ---------- */
  function targets() {
    var p = pg(), xs = [0, p.w / 2, p.w], ys = [0, p.h / 2, p.h], pts = [];
    if (opt.objects) {
      p.els.forEach(function (e) { if (e.hidden) return; var l = e.x, r = e.x + e.w, t = e.y, b = e.y + e.h; xs.push(l, (l + r) / 2, r); ys.push(t, (t + b) / 2, b); pts.push([l, t], [r, t], [l, b], [r, b], [(l + r) / 2, (t + b) / 2]); });
    }
    nodes.forEach(function (n) { xs.push(n.x); ys.push(n.y); pts.push([n.x, n.y]); });
    return { xs: xs, ys: ys, pts: pts };
  }
  function snap0(pos, e, from) {
    snapInfo = { v: [], h: [], pt: null, why: '' }; if (e && e.altKey) return pos;
    var k = scale() || 1, tol = 9 / k, x = pos.x, y = pos.y, T = targets(), why = [];
    // the first point closes the shape
    if (nodes.length > 2 && Math.hypot(nodes[0].x - x, nodes[0].y - y) < 12 / k) { snapInfo.pt = [nodes[0].x, nodes[0].y]; snapInfo.why = 'Close the shape'; return { x: nodes[0].x, y: nodes[0].y, close: true }; }
    // angle: keep 0, 45 or 90 degrees from the previous point
    if (from && !(e && e.shiftKey) && opt.angle) { var dx0 = x - from.x, dy0 = y - from.y, a0 = Math.atan2(dy0, dx0), st0 = Math.PI / 4, ar0 = Math.round(a0 / st0) * st0; if (Math.hypot(dx0, dy0) > 12 / k && Math.abs(a0 - ar0) < 0.052) { var l0 = Math.hypot(dx0, dy0); x = from.x + Math.cos(ar0) * l0; y = from.y + Math.sin(ar0) * l0; if (Math.abs(x - from.x) < 1e-9) x = from.x; if (Math.abs(y - from.y) < 1e-9) y = from.y; why.push('Angle'); } }
    if (from && (e && e.shiftKey || false) && opt.angle) { var dx = x - from.x, dy = y - from.y, a = Math.atan2(dy, dx), st = Math.PI / 4, ar = Math.round(a / st) * st, len = Math.hypot(dx, dy); x = from.x + Math.cos(ar) * len; y = from.y + Math.sin(ar) * len; why.push('Angle'); }
    // mirror: the next point lands where an earlier point would be if the left part were flipped across a vertical or horizontal line through one of your points (an arch, a letter, a vase...). The curve handles flip too.
    if (opt.mirror !== false && nodes.length >= 3) {
      var mm = nodes.length, mb = null, mbd = tol * 30, mh2 = null, mhd = 260 / k;
      for (var mj = Math.ceil(mm / 2); mj <= mm - 1; mj++) {
        var mq = 2 * mj - mm; if (mq < 0 || mq >= mj) continue; var pj = nodes[mj], qn = nodes[mq];
        [['v', 2 * pj.x - qn.x, qn.y], ['h', qn.x, 2 * pj.y - qn.y]].forEach(function (cd) {
          var ddx = Math.abs(cd[1] - x), ddy = Math.abs(cd[2] - y), dd = Math.hypot(ddx, ddy); if (Math.hypot(cd[1] - qn.x, cd[2] - qn.y) < 10 / k) return;
          var ok = (ddx < tol * 2.4 && ddy < tol * 9) || (ddy < tol * 2.4 && ddx < tol * 9) || (ddx < tol * 1.3 && ddy < tol * 22) || (ddy < tol * 1.3 && ddx < tol * 22);
          if (!ok && dd < mhd && !mb) { mhd = dd; mh2 = { axis: cd[0], pj: pj, q: qn }; }
          if (ok && dd < mbd) { mbd = dd; mh2 = null; mb = { axis: cd[0], pj: pj, q: qn, x: cd[1], y: cd[2], mh: cd[0] === 'v' ? [qn.hx || 0, -(qn.hy || 0)] : [-(qn.hx || 0), qn.hy || 0] }; }
        });
      }
      if (!mb && mh2) snapInfo.mirHint = mh2;
      if (mb) { snapInfo.mir = { axis: mb.axis, pj: mb.pj, q: mb.q }; snapInfo.why = 'Mirror, same distance'; return { x: mb.x, y: mb.y, mh: mb.mh }; }
    }
    // symmetry: a point that mirrors one of your points across another one (an isosceles triangle, a vase, a heart...), wherever they are
    var xLock = false, yLock = false;
    if (opt.symmetry !== false && nodes.length >= 2) {
      var fb = null, fd = tol * 1.4, px = null, pdx = tol, py = null, pdy = tol;
      nodes.forEach(function (A) { nodes.forEach(function (P) {
        if (A === P) return; var mx = 2 * P.x - A.x, my = 2 * P.y - A.y;
        var d1 = Math.hypot(mx - x, A.y - y); if (d1 < fd) { fd = d1; fb = { kind: 'full', axis: 'v', A: A, P: P, x: mx, y: A.y }; }
        var d2 = Math.hypot(A.x - x, my - y); if (d2 < fd) { fd = d2; fb = { kind: 'full', axis: 'h', A: A, P: P, x: A.x, y: my }; }
        var e1 = Math.abs(mx - x); if (e1 < pdx) { pdx = e1; px = { kind: 'x', axis: 'v', A: A, P: P, x: mx }; }
        var e2 = Math.abs(my - y); if (e2 < pdy) { pdy = e2; py = { kind: 'y', axis: 'h', A: A, P: P, y: my }; }
      }); });
      if (fb) { snapInfo.sym = fb; snapInfo.why = 'Symmetric'; return { x: fb.x, y: fb.y }; }
      if (px) { x = px.x; xLock = true; snapInfo.sym = px; why.push('Symmetric'); } else if (py) { y = py.y; yLock = true; snapInfo.sym = py; why.push('Symmetric'); }
    }
    // parallel: a new side that is parallel to one you already drew (a parallelogram, a slanted bar), and the same length when it lines up exactly
    if (opt.parallel !== false && nodes.length >= 3) {
      var L = nodes[nodes.length - 1], pf = null, pfd = tol * 1.4, pdir = null, pdd = tol;
      for (var qi = 0; qi < nodes.length - 2; qi++) {
        var qa = nodes[qi], qb = nodes[qi + 1], vx = qb.x - qa.x, vy = qb.y - qa.y, vl = Math.hypot(vx, vy); if (vl < 10) continue;
        [1, -1].forEach(function (sg) { var cx = L.x + sg * vx, cy = L.y + sg * vy, d = Math.hypot(cx - x, cy - y); if (d < pfd) { pfd = d; pf = { a: qa, b: qb, x: cx, y: cy }; } });
        var ux = vx / vl, uy = vy / vl, rx = x - L.x, ry = y - L.y, t = rx * ux + ry * uy, perp = Math.abs(-rx * uy + ry * ux); if (perp < pdd && Math.abs(t) > 14 / k) { pdd = perp; pdir = { a: qa, b: qb, x: L.x + ux * t, y: L.y + uy * t }; }
      }
      if (pf) { snapInfo.par = { kind: 'full', a: pf.a, b: pf.b, L: L, x: pf.x, y: pf.y }; snapInfo.why = 'Parallel, same length'; return { x: pf.x, y: pf.y }; }
      if (pdir) { x = pdir.x; y = pdir.y; xLock = true; yLock = true; snapInfo.par = { kind: 'dir', a: pdir.a, b: pdir.b, L: L, x: x, y: y }; why.push('Parallel'); }
    }
    // same length: the new side is as long as a straight side you already drew (a square corner, a letter with equal stems)
    if (opt.equal !== false && nodes.length >= 2) {
      var EL = nodes[nodes.length - 1], ed = Math.hypot(x - EL.x, y - EL.y), ek = null, ekd = tol * 1.3;
      if (ed > 20 / k) for (var ei = 0; ei < nodes.length - 1; ei++) { var ea = nodes[ei], eb = nodes[ei + 1]; if (ea.hx || ea.hy || eb.hx || eb.hy) continue; var el = Math.hypot(eb.x - ea.x, eb.y - ea.y), dd2 = Math.abs(el - ed); if (el > 20 / k && dd2 < ekd) { ekd = dd2; ek = { a: ea, b: eb, len: el }; } }
      if (ek) { var ef = ek.len / ed; x = EL.x + (x - EL.x) * ef; y = EL.y + (y - EL.y) * ef; xLock = true; yLock = true; snapInfo.eq = { a: ek.a, b: ek.b, L: EL, x: x, y: y }; why.push('Same length'); }
    }
    // points first (they win), then lines
    var best = null, bd = tol; T.pts.forEach(function (q) { var d = Math.hypot(q[0] - x, q[1] - y); if (d < bd) { bd = d; best = q; } });
    if (best) { x = best[0]; y = best[1]; snapInfo.pt = best; why.push('Point'); }
    else {
      var bx = null, by = null, dxm = tol, dym = tol; if (!xLock && opt.lines !== false) T.xs.forEach(function (v) { var d = Math.abs(v - x); if (d < dxm) { dxm = d; bx = v; } }); if (!yLock && opt.lines !== false) T.ys.forEach(function (v) { var d = Math.abs(v - y); if (d < dym) { dym = d; by = v; } });
      if (bx != null) { x = bx; snapInfo.v.push(bx); why.push('Edge'); } if (by != null) { y = by; snapInfo.h.push(by); }
      if (opt.grid) { var g = window.PallyPro && PallyPro.gridSize ? PallyPro.gridSize() : 0; if (g) { if (bx == null && !xLock) { x = Math.round(x / g) * g; } if (by == null && !yLock) { y = Math.round(y / g) * g; } if ((bx == null && !xLock) || (by == null && !yLock)) why.push('Grid'); } }
    }
    snapInfo.why = why.join(' + '); return { x: x, y: y };
  }

  /* ---------- the preview ---------- */
  function d1(list, close, curPt) {
    var pn = list.map(function (n) { return [n.x, n.y, n.hx || 0, n.hy || 0]; });
    var d = PLg.pathD(pn, close, 1, 1);
    if (curPt && list.length && !close) { var a = list[list.length - 1]; d += (a.hx || a.hy) ? 'C' + (a.x + a.hx) + ' ' + (a.y + a.hy) + ' ' + curPt.x + ' ' + curPt.y + ' ' + curPt.x + ' ' + curPt.y : 'L' + curPt.x + ' ' + curPt.y; }
    return d;
  }
  /* the blue line also fixes the point before: if the last point sits on the mirror line but short of the mirror level, and you move to that level, it goes to the exact spot */
  function retroFind(pos, e) {
    if (opt.mirror === false || drag || (e && e.altKey) || nodes.length < 4) return null;
    var k = scale() || 1, tol = 9 / k, m = nodes.length, L = nodes[m - 1], best = null, bd = 1e9;
    for (var j = Math.ceil((m - 1) / 2); j <= m - 2; j++) {
      var qi = 2 * j - (m - 1); if (qi < 0 || qi >= j) continue; var pj = nodes[j], q = nodes[qi];
      [['v', 2 * pj.x - q.x, q.y], ['h', q.x, 2 * pj.y - q.y]].forEach(function (cd) {
        if (Math.hypot(cd[1] - q.x, cd[2] - q.y) < 10 / k) return; var off = Math.hypot(L.x - cd[1], L.y - cd[2]); if (off < 0.001 || off < 12 / k) return;
        var onLine = cd[0] === 'v' ? Math.abs(L.x - cd[1]) < tol * 2.4 && Math.abs(pos.y - cd[2]) < tol * 1.5 : Math.abs(L.y - cd[2]) < tol * 2.4 && Math.abs(pos.x - cd[1]) < tol * 1.5;
        if (onLine && off < bd) { bd = off; best = { n: L, axis: cd[0], pj: pj, q: q, x: cd[1], y: cd[2], mh: cd[0] === 'v' ? [q.hx || 0, -(q.hy || 0)] : [-(q.hx || 0), q.hy || 0] }; }
      });
    }
    return best;
  }
  function snap(pos, e, from) {
    var rt = retroFind(pos, e); if (!rt) return snap0(pos, e, from);
    var L = rt.n, o = [L.x, L.y, L.hx, L.hy]; L.x = rt.x; L.y = rt.y; L.hx = rt.mh[0]; L.hy = rt.mh[1];
    var r; try { r = snap0(pos, e, from); } finally { L.x = o[0]; L.y = o[1]; L.hx = o[2]; L.hy = o[3]; }
    rt.old = o; r.retro = rt; snapInfo.retro = rt; snapInfo.mir = { axis: rt.axis, pj: rt.pj, q: rt.q }; snapInfo.why = 'Mirror, previous point aligned'; return r;
  }
  function draw() {
    var rt = snapInfo && snapInfo.retro, sv = null; if (rt) { sv = [rt.n.x, rt.n.y, rt.n.hx, rt.n.hy]; rt.n.x = rt.x; rt.n.y = rt.y; rt.n.hx = rt.mh[0]; rt.n.hy = rt.mh[1]; }
    try { draw0(); } finally { if (sv) { rt.n.x = sv[0]; rt.n.y = sv[1]; rt.n.hx = sv[2]; rt.n.hy = sv[3]; } }
  }
  function draw0() {
    if (!svg) return; var p = pg(), k = scale() || 1, c = Math.max(1, 1 / k), h = '';
    h += '<path d="' + d1(nodes, closed, closed ? null : cur) + '" fill="rgba(255,122,26,.12)" stroke="#ff7a1a" stroke-width="' + 2 * c + '" stroke-linejoin="round" stroke-dasharray="' + (cur && !closed ? '0' : '0') + '"/>';
    if (snapInfo) { snapInfo.v.forEach(function (x) { h += '<line x1="' + x + '" y1="0" x2="' + x + '" y2="' + p.h + '" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>'; }); snapInfo.h.forEach(function (y) { h += '<line x1="0" y1="' + y + '" x2="' + p.w + '" y2="' + y + '" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>'; }); if (snapInfo.pt) h += '<circle cx="' + snapInfo.pt[0] + '" cy="' + snapInfo.pt[1] + '" r="' + 8 * c + '" fill="none" stroke="#ff2d78" stroke-width="' + 2 * c + '"/>'; }
    if (snapInfo && snapInfo.sym) {
      var S = snapInfo.sym, cy = '#22d3ee', da = ' stroke-dasharray="' + 6 * c + ' ' + 4 * c + '"', ln = function (x1, y1, x2, y2, w) { return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + cy + '" stroke-width="' + (w || 1.4) * c + '"' + da + '/>'; };
      if (S.axis === 'v') h += ln(S.P.x, 0, S.P.x, p.h); else h += ln(0, S.P.y, p.w, S.P.y);
      if (S.kind === 'full') { h += ln(S.A.x, S.A.y, S.x, S.y, 1.2) + '<circle cx="' + S.x + '" cy="' + S.y + '" r="' + 9 * c + '" fill="none" stroke="' + cy + '" stroke-width="' + 2 * c + '"/><circle cx="' + S.A.x + '" cy="' + S.A.y + '" r="' + 9 * c + '" fill="none" stroke="' + cy + '" stroke-width="' + 1.5 * c + '" opacity=".7"/>' + ln(S.P.x, S.P.y, S.P.x, S.P.y); }
      else if (S.kind === 'x') h += ln(S.x, 0, S.x, p.h); else h += ln(0, S.y, p.w, S.y);
    }
    if (snapInfo && (snapInfo.mir || snapInfo.mirHint)) {
      var M = snapInfo.mir || snapInfo.mirHint, bl = '#3b82f6', op = snapInfo.mir ? 1 : .5, bd = function (x1, y1, x2, y2) { return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + bl + '" stroke-width="' + 2.2 * c + '" stroke-dasharray="' + 7 * c + ' ' + 5 * c + '" stroke-linecap="round" opacity="' + op + '"/>'; };
      if (M.axis === 'v') h += bd(M.pj.x, -4000, M.pj.x, 8000) + bd(-4000, M.q.y, 8000, M.q.y); else h += bd(-4000, M.pj.y, 8000, M.pj.y) + bd(M.q.x, -4000, M.q.x, 8000);
    }
    if (snapInfo && snapInfo.eq) {
      var E = snapInfo.eq, vi = '#a855f7', vl = function (x1, y1, x2, y2) { return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + vi + '" stroke-width="' + 3 * c + '" stroke-dasharray="' + 10 * c + ' ' + 6 * c + '" stroke-linecap="round"/>'; };
      h += vl(E.a.x, E.a.y, E.b.x, E.b.y) + vl(E.L.x, E.L.y, E.x, E.y);
    }
    if (snapInfo && snapInfo.par) {
      var Q = snapInfo.par, gr = '#22c55e', dot = function (x1, y1, x2, y2) { return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + gr + '" stroke-width="' + 2.4 * c + '" stroke-linecap="round" stroke-dasharray="0.1 ' + 6.5 * c + '"/>'; };
      h += dot(Q.a.x, Q.a.y, Q.b.x, Q.b.y) + dot(Q.L.x, Q.L.y, Q.x, Q.y);
    }
    nodes.forEach(function (n, i) {
      if (n.hx || n.hy) { h += '<line x1="' + (n.x - n.hx) + '" y1="' + (n.y - n.hy) + '" x2="' + (n.x + n.hx) + '" y2="' + (n.y + n.hy) + '" stroke="#0a84ff" stroke-width="' + c + '"/><circle cx="' + (n.x + n.hx) + '" cy="' + (n.y + n.hy) + '" r="' + 4 * c + '" fill="#fff" stroke="#0a84ff" stroke-width="' + c + '"/><circle cx="' + (n.x - n.hx) + '" cy="' + (n.y - n.hy) + '" r="' + 4 * c + '" fill="#fff" stroke="#0a84ff" stroke-width="' + c + '"/>'; }
      h += '<rect x="' + (n.x - 5 * c) + '" y="' + (n.y - 5 * c) + '" width="' + 10 * c + '" height="' + 10 * c + '" rx="' + (i === 0 ? 5 * c : 1.5 * c) + '" fill="' + (i === 0 ? '#ff7a1a' : '#fff') + '" stroke="#ff7a1a" stroke-width="' + 2 * c + '"/>';
    });
    if (snapInfo && snapInfo.why && cur) h += '<text x="' + (cur.x + 14 * c) + '" y="' + (cur.y - 12 * c) + '" font-size="' + 12 * c + '" font-family="Inter, sans-serif" font-weight="700" fill="' + (snapInfo.mir ? '#2563eb' : snapInfo.eq ? '#9333ea' : snapInfo.par ? '#16a34a' : snapInfo.sym ? '#0891b2' : '#ff2d78') + '" paint-order="stroke" stroke="#fff" stroke-width="' + 3 * c + '">' + snapInfo.why + '</text>';
    svg.innerHTML = h;
  }

  /* ---------- finishing ---------- */
  function finish(keepOpen) {
    if (nodes.length < 2) { cancel(); return; }
    var isClosed = closed && !keepOpen, xs = [], ys = [];
    // tight box by sampling the curves
    var n = nodes.length, segs = isClosed ? n : n - 1;
    for (var i = 0; i < segs; i++) {
      var a = nodes[i], b = nodes[(i + 1) % n], c1 = [a.x + a.hx, a.y + a.hy], c2 = [b.x - b.hx, b.y - b.hy];
      for (var t = 0; t <= 1.0001; t += 1 / 24) { var u = 1 - t; xs.push(u * u * u * a.x + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t * t * t * b.x); ys.push(u * u * u * a.y + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t * t * t * b.y); }
    }
    var x1 = Math.min.apply(0, xs), x2 = Math.max.apply(0, xs), y1 = Math.min.apply(0, ys), y2 = Math.max.apply(0, ys), w = Math.max(1, x2 - x1), h = Math.max(1, y2 - y1);
    var pn = nodes.map(function (q) { return [(q.x - x1) / w, (q.y - y1) / h, q.hx / w, q.hy / h]; });
    var e = PLg.T.shape('path', x1, y1, w, h, isClosed ? '#ff7a1a' : null, { pn: pn, open: !isClosed, stroke: isClosed ? '#16181d' : '#ff7a1a', sw: isClosed ? 3 : 5 });
    off(); P.addEl(e, true);
  }
  function cancel() { off(); }
  /* undo and redo take points away and bring them back while the Pen is drawing */
  function syncUndo() { if (!active || !savedUR) return; var u = $('undo'), r = $('redo'); if (u) u.disabled = !(nodes.length || !savedUR.u); if (r) r.disabled = !(redo.length || !savedUR.r); }
  function ptUndo() { if (!active || !nodes.length) return false; redo.push(nodes.pop()); cur = null; syncUndo(); draw(); return true; }
  function ptRedo() { if (!active || !redo.length) return false; nodes.push(redo.pop()); syncUndo(); draw(); return true; }
  window.addEventListener('keydown', function (e) {
    if (!active || !(e.ctrlKey || e.metaKey) || e.altKey) return; var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return;
    var k = e.key.toLowerCase(), did = false; if (k === 'z' && !e.shiftKey) did = ptUndo(); else if ((k === 'z' && e.shiftKey) || k === 'y') did = ptRedo();
    if (did) { e.preventDefault(); e.stopImmediatePropagation(); }
  }, true);
  window.addEventListener('click', function (e) { if (!active || !e.target.closest) return; var b = e.target.closest('#undo, #redo'); if (!b) return; if (b.id === 'undo' ? ptUndo() : ptRedo()) { e.preventDefault(); e.stopImmediatePropagation(); } }, true);

  /* ---------- the tool ---------- */
  function on() {
    if (active) return; active = true; nodes = []; redo = []; savedUR = { u: $('undo') ? $('undo').disabled : true, r: $('redo') ? $('redo').disabled : true }; closed = false; cur = null; snapInfo = null; P.select([]);
    var page = $('page'); layer = document.createElement('div'); layer.className = 'pen-layer';
    svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'pen-svg'); svg.setAttribute('viewBox', '0 0 ' + pg().w + ' ' + pg().h); svg.setAttribute('preserveAspectRatio', 'none');
    layer.appendChild(svg); page.appendChild(layer); document.body.classList.add('pen-on'); tools();
    layer.addEventListener('pointerdown', down); layer.addEventListener('pointermove', move); layer.addEventListener('pointerup', up); layer.addEventListener('dblclick', function (e) { e.preventDefault(); if (nodes.length > 1) { nodes.pop(); finish(true); } });
    X.toast('Pen on! Click for points, drag for curves, click the first point to close!');
  }
  function off() { active = false; if (savedUR) { if ($('undo')) $('undo').disabled = savedUR.u; if ($('redo')) $('redo').disabled = savedUR.r; } savedUR = null; redo = []; if (layer) layer.remove(); layer = svg = null; nodes = []; drag = null; document.body.classList.remove('pen-on'); tools(); }
  function tools() { if (window.PallyTools) PallyTools.mark(active ? 'pen' : null); }
  function down(e) {
    if (e.button !== 0) return; e.preventDefault(); layer.setPointerCapture(e.pointerId);
    var from = nodes.length ? nodes[nodes.length - 1] : null, s = snap(toPage(e), e, from);
    if (s.close) { closed = true; finish(false); return; }
    if (s.retro) { var rn = s.retro.n; rn.x = s.retro.x; rn.y = s.retro.y; rn.hx = s.retro.mh[0]; rn.hy = s.retro.mh[1]; }
    var n = { x: s.x, y: s.y, hx: s.mh ? s.mh[0] : 0, hy: s.mh ? s.mh[1] : 0, mh: s.mh }; redo = []; nodes.push(n); drag = n; syncUndo(); draw();
  }
  function move(e) {
    var from = drag ? null : (nodes.length ? nodes[nodes.length - 1] : null), raw = toPage(e);
    if (drag) { var s2 = snap(raw, e, { x: drag.x, y: drag.y }); drag.hx = s2.x - drag.x; drag.hy = s2.y - drag.y; if (Math.hypot(drag.hx, drag.hy) < 3 / (scale() || 1)) { drag.hx = drag.mh ? drag.mh[0] : 0; drag.hy = drag.mh ? drag.mh[1] : 0; } else if (!e.altKey) {
        var hl = Math.hypot(drag.hx, drag.hy), ha = Math.atan2(drag.hy, drag.hx), hst = Math.PI / 4, hr = Math.round(ha / hst) * hst;
        if (Math.abs(ha - hr) < 0.09) { var hl2 = hl; nodes.forEach(function (o) { if (o !== drag) { var ol = Math.hypot(o.hx || 0, o.hy || 0); if (ol > 5 && Math.abs(ol - hl) < 9 / (scale() || 1)) hl2 = ol; } }); drag.hx = Math.cos(hr) * hl2; drag.hy = Math.sin(hr) * hl2; if (Math.abs(drag.hx) < 1e-9) drag.hx = 0; if (Math.abs(drag.hy) < 1e-9) drag.hy = 0; snapInfo = { v: [], h: [], pt: null, why: 'Handle angle' }; }
      } cur = { x: drag.x, y: drag.y }; draw(); return; }
    var s = snap(raw, e, from); cur = { x: s.x, y: s.y }; draw();
  }
  function up(e) { drag = null; try { layer.releasePointerCapture(e.pointerId); } catch (x) { } draw(); }
  document.addEventListener('keydown', function (e) {
    var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return;
    if (!active) { if (e.key.toLowerCase() === 'p' && !e.ctrlKey && !e.metaKey && !e.altKey) { e.preventDefault(); on(); } return; }
    if (e.key === 'Escape') { e.preventDefault(); cancel(); } else if (e.key === 'Enter') { e.preventDefault(); finish(true); } else if (e.key === 'Backspace' || e.key === 'Delete') { e.preventDefault(); ptUndo(); } else if (e.key === 'Shift' || e.key === 'Alt') { draw(); }
  }, true);

  var dock = document.querySelector('.pro-dock'); setTimeout(tools, 400);
  function snapPanel(a) {
    X.open(a, '<h5>Snap settings</h5><div class="snp"><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><rect x="8" y="12" width="26" height="24" rx="3" fill="#6b7280" opacity=".55"/><line x1="34" y1="3" x2="34" y2="45" stroke="#ff2d78" stroke-width="1.6" stroke-dasharray="4 3"/><circle cx="34" cy="12" r="3.4" fill="#fff"/><rect x="44" y="20" width="18" height="14" rx="3" fill="#6b7280" opacity=".35"/></svg></div><div class="snt"><b>Edge lines</b><small>Pink dashed lines that line up with page edges, centers and your own points. Turn off to draw without them!</small></div><label class="sw"><input type="checkbox" data-o="lines"' + (opt.lines !== false ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><rect x="10" y="10" width="30" height="26" rx="3" fill="#6b7280" opacity=".55"/><circle cx="40" cy="10" r="5.5" fill="none" stroke="#ff2d78" stroke-width="1.8"/><circle cx="40" cy="10" r="2" fill="#fff"/><circle cx="55" cy="30" r="2.6" fill="#fff" opacity=".6"/></svg></div><div class="snt"><b>Corners and centers</b><small>Snap to the corners and middles of other things!</small></div><label class="sw"><input type="checkbox" data-o="objects"' + (opt.objects ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><g fill="#9ca3af" opacity=".7"><circle cx="12" cy="8" r="1.5"/><circle cx="12" cy="22" r="1.5"/><circle cx="12" cy="36" r="1.5"/><circle cx="26" cy="8" r="1.5"/><circle cx="26" cy="22" r="1.5"/><circle cx="26" cy="36" r="1.5"/><circle cx="40" cy="8" r="1.5"/><circle cx="40" cy="22" r="1.5"/><circle cx="40" cy="36" r="1.5"/><circle cx="54" cy="8" r="1.5"/><circle cx="54" cy="22" r="1.5"/><circle cx="54" cy="36" r="1.5"/><circle cx="68" cy="8" r="1.5"/><circle cx="68" cy="22" r="1.5"/><circle cx="68" cy="36" r="1.5"/></g><circle cx="40" cy="22" r="4.4" fill="none" stroke="#ff2d78" stroke-width="1.8"/></svg></div><div class="snt"><b>Grid</b><small>Snap to the grid (turn it on in Grid)!</small></div><label class="sw"><input type="checkbox" data-o="grid"' + (opt.grid ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><line x1="14" y1="38" x2="58" y2="38" stroke="#6b7280" stroke-width="1.4" stroke-dasharray="3 3"/><line x1="14" y1="38" x2="52" y2="10" stroke="#ff8a1f" stroke-width="2.4" stroke-linecap="round"/><circle cx="14" cy="38" r="3.4" fill="#ff8a1f"/></svg></div><div class="snt"><b>Angles (Shift)</b><small>Lines click into exactly 0, 45 or 90 degrees when you are within 3 degrees, and Shift forces it!</small></div><label class="sw"><input type="checkbox" data-o="angle"' + (opt.angle ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><line x1="36" y1="3" x2="36" y2="45" stroke="#0891b2" stroke-width="1.8" stroke-dasharray="4 3"/><path d="M12 40L36 8L60 40" fill="none" stroke="#ff8a1f" stroke-width="2.2" stroke-linejoin="round"/><circle cx="12" cy="40" r="3" fill="#ff8a1f"/><circle cx="36" cy="8" r="3" fill="#fff"/></svg></div><div class="snt"><b>Symmetric (cyan)</b><small>A point that mirrors one of yours, so triangles come out perfectly isosceles!</small></div><label class="sw"><input type="checkbox" data-o="symmetry"' + (opt.symmetry !== false ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><path d="M10 40L24 10H62" fill="none" stroke="#ff8a1f" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round"/><line x1="10" y1="40" x2="24" y2="10" stroke="#22c55e" stroke-width="2.4" stroke-linecap="round" stroke-dasharray="0.1 5"/><line x1="48" y1="40" x2="62" y2="10" stroke="#22c55e" stroke-width="2.4" stroke-linecap="round" stroke-dasharray="0.1 5"/></svg></div><div class="snt"><b>Parallel sides (green)</b><small>A side that matches the direction of one you already drew, shown as a green dotted line!</small></div><label class="sw"><input type="checkbox" data-o="parallel"' + (opt.parallel !== false ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><path d="M16 40V12H48" fill="none" stroke="#ff8a1f" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round"/><line x1="16" y1="40" x2="16" y2="12" stroke="#a855f7" stroke-width="2.6" stroke-dasharray="7 4" stroke-linecap="round"/><line x1="16" y1="12" x2="48" y2="12" stroke="#a855f7" stroke-width="2.6" stroke-dasharray="7 4" stroke-linecap="round"/></svg></div><div class="snt"><b>Same length (purple)</b><small>A side as long as a straight side you already drew, with both sides outlined in purple dashes!</small></div><label class="sw"><input type="checkbox" data-o="equal"' + (opt.equal !== false ? ' checked' : '') + '><i></i></label></div><div class="snrow"><div class="snpv"><svg viewBox="0 0 72 48" width="72" height="48"><line x1="36" y1="2" x2="36" y2="46" stroke="#3b82f6" stroke-width="1.8" stroke-dasharray="5 4"/><path d="M10 40V20Q10 8 36 8" fill="none" stroke="#ff8a1f" stroke-width="2.2" stroke-linecap="round"/><path d="M36 8Q62 8 62 20V40" fill="none" stroke="#ff8a1f" stroke-width="2.2" stroke-linecap="round" stroke-dasharray="1 5"/><circle cx="62" cy="40" r="5" fill="none" stroke="#3b82f6" stroke-width="1.8"/></svg></div><div class="snt"><b>Mirror line (blue)</b><small>Place a point where your earlier points would land if flipped across a line, so arches and letters match on both sides, curve handles included!</small></div><label class="sw"><input type="checkbox" data-o="mirror"' + (opt.mirror !== false ? ' checked' : '') + '><i></i></label></div></div><p class="pro-none">Hold Alt while drawing to snap to nothing for a moment. Your own points always snap, and the first point closes the shape!</p>', function (p) { p.querySelectorAll('[data-o]').forEach(function (c) { c.onchange = function () { opt[c.dataset.o] = c.checked; try { localStorage.setItem('pally_pen_snap', JSON.stringify(opt)); } catch (e) { } }; }); });
  }
  var sb = X.btn('auto', 'Snaps', snapPanel);
  
  window.PallyPen = { snapSettings: snapPanel, start: on, stop: off, snap: opt, isOn: function () { return active; }, snapAt: function (pos, e) { var keep = nodes; nodes = []; var r = snap(pos, e, null); nodes = keep; var info = snapInfo; return { x: r.x, y: r.y, info: info }; } };
})();
