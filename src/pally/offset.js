/* Pally Offset path: Inset (shrink) and Outset (grow) any shape by a distance. The geometry is written for Pally (no outside library): the outline is cut
   into short straight pieces, every piece is moved sideways, corners are joined with arcs or points, the curve that crosses itself is cut at every crossing
   and only the pieces that really are the right distance from the original are kept. The result is a normal path you can keep editing with the Node editor. Unlicense. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  function frame(e) { var r = (e.rot || 0) * Math.PI / 180; return { cx: e.x + e.w / 2, cy: e.y + e.h / 2, c: Math.cos(r), s: Math.sin(r), fx: e.flipX ? -1 : 1, fy: e.flipY ? -1 : 1 }; }
  function l2p(F, x, y) { x *= F.fx; y *= F.fy; return [F.cx + x * F.c - y * F.s, F.cy + x * F.s + y * F.c]; }
  function v2p(F, x, y) { x *= F.fx; y *= F.fy; return [x * F.c - y * F.s, x * F.s + y * F.c]; }
  /* the outline as page points, curves cut into short straight pieces */
  function pageNodes(e) { var F = frame(e); return e.pn.map(function (n) { var p = l2p(F, n[0] * e.w - e.w / 2, n[1] * e.h - e.h / 2), o = v2p(F, n[2] * e.w, n[3] * e.h), i = n.length > 4 ? v2p(F, n[4] * e.w, n[5] * e.h) : o; return { x: p[0], y: p[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1] }; }); }
  function flatten(e, fine) {
    var N = pageNodes(e);
    var closed = !e.open, out = [], n = N.length, sc = closed ? n : n - 1;
    for (var s = 0; s < sc; s++) {
      var a = N[s], b = N[(s + 1) % n]; if (out.length === 0) out.push([a.x, a.y]);
      if (!a.ox && !a.oy && !b.ix && !b.iy) { out.push([b.x, b.y]); continue; }
      var ch = Math.hypot(b.x - a.x, b.y - a.y) + Math.hypot(a.ox, a.oy) + Math.hypot(b.ix, b.iy), steps = Math.max(8, Math.min(fine ? 600 : 96, Math.ceil(ch / (fine || 5))));
      for (var t = 1; t <= steps; t++) { var u = t / steps, v = 1 - u; out.push([v * v * v * a.x + 3 * v * v * u * (a.x + a.ox) + 3 * v * u * u * (b.x - b.ix) + u * u * u * b.x, v * v * v * a.y + 3 * v * v * u * (a.y + a.oy) + 3 * v * u * u * (b.y - b.iy) + u * u * u * b.y]); }
    }
    if (closed && out.length > 1) { var f = out[0], l = out[out.length - 1]; if (Math.hypot(f[0] - l[0], f[1] - l[1]) < 1e-6) out.pop(); }
    return { pts: out, closed: closed };
  }
  /* ---- the geometry ---- */
  var ARC = 0.05;
  function areaOf(p) { var a = 0, n = p.length; for (var i = 0; i < n; i++) { var q = p[(i + 1) % n]; a += p[i][0] * q[1] - q[0] * p[i][1]; } return a / 2; }
  function clean(p, closed) { var o = []; p.forEach(function (q) { var l = o[o.length - 1]; if (!l || Math.hypot(q[0] - l[0], q[1] - l[1]) > 1e-6) o.push(q); }); if (closed && o.length > 1) { var f = o[0], l = o[o.length - 1]; if (Math.hypot(f[0] - l[0], f[1] - l[1]) <= 1e-6) o.pop(); } return o; }
  function segDist(px, py, ax, ay, bx, by) { var dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy, t = l2 ? Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / l2)) : 0; return Math.hypot(px - (ax + dx * t), py - (ay + dy * t)); }
  function distTo(p, closed, x, y) { var n = p.length, best = 1e18, last = closed ? n : n - 1; for (var i = 0; i < last; i++) { var q = p[(i + 1) % n], d = segDist(x, y, p[i][0], p[i][1], q[0], q[1]); if (d < best) best = d; } return best; }
  /* the moved outline, with joins; t > 0 outward, t < 0 inward; p must have a positive area (or be a doubled open line) */
  function rawOffset(p, t, join, open) {
    var n = p.length, out = [], r = Math.abs(t), sgn = t >= 0 ? 1 : -1, step = Math.min(2 * Math.acos(Math.max(0, 1 - ARC / Math.max(r, ARC * 2))), 7 / Math.max(r, 1));
    var nor = function (a, b) { var dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1; return [dy / l, -dx / l, dx / l, dy / l]; };
    for (var i = 0; i < n; i++) {
      var p0 = p[(i - 1 + n) % n], p1 = p[i], p2 = p[(i + 1) % n], A = nor(p0, p1), B = nor(p1, p2), cross = A[2] * B[3] - A[3] * B[2], dot = A[0] * B[0] + A[1] * B[1];
      var a = [p1[0] + A[0] * t, p1[1] + A[1] * t], b = [p1[0] + B[0] * t, p1[1] + B[1] * t];
      var turnaround = open && Math.abs(cross) < 1e-9 && dot < 0, gap = turnaround || (sgn > 0 ? cross > 1e-12 : cross < -1e-12);
      out.push(a);
      if (gap && Math.hypot(a[0] - b[0], a[1] - b[1]) > 1e-9) {
        if (join === 'round' || turnaround) { var a1 = Math.atan2(A[1] * t, A[0] * t), a2 = Math.atan2(B[1] * t, B[0] * t), dl = a2 - a1; while (dl > Math.PI) dl -= 2 * Math.PI; while (dl < -Math.PI) dl += 2 * Math.PI; if (turnaround) dl = sgn > 0 ? Math.PI : -Math.PI; var k = Math.max(1, Math.ceil(Math.abs(dl) / step)); for (var j = 1; j < k; j++) { var an = a1 + dl * j / k; out.push([p1[0] + Math.cos(an) * r, p1[1] + Math.sin(an) * r]); } }
        else if (join === 'miter') { var den = 1 + dot; if (den > 1e-9) { var mx = (A[0] + B[0]) / den * t, my = (A[1] + B[1]) / den * t; if (Math.hypot(mx, my) <= 4 * r) out.push([p1[0] + mx, p1[1] + my]); } }
      }
      if (Math.hypot(a[0] - b[0], a[1] - b[1]) > 1e-9) out.push(b);
    }
    return clean(out, true);
  }
  function segInter(a, b, c, d) { var rx = b[0] - a[0], ry = b[1] - a[1], sx = d[0] - c[0], sy = d[1] - c[1], den = rx * sy - ry * sx; if (Math.abs(den) < 1e-12) return null; var qx = c[0] - a[0], qy = c[1] - a[1], t = (qx * sy - qy * sx) / den, u = (qx * ry - qy * rx) / den; if (t < -1e-9 || t > 1 + 1e-9 || u < -1e-9 || u > 1 + 1e-9) return null; return [t, u]; }
  /* cut the moved outline wherever it crosses itself, keep the pieces that are the right distance from the original, join them into loops */
  function cleanOffset(raw, orig, origClosed, t) {
    var m = raw.length, pts = [], splits = [], keyOf = {}, ident = function (q) { var H = 0.004, cx = Math.floor(q[0] / H), cy = Math.floor(q[1] / H); for (var gx = -1; gx <= 1; gx++) for (var gy = -1; gy <= 1; gy++) { var list = keyOf[(cx + gx) + ',' + (cy + gy)]; if (list) for (var li = 0; li < list.length; li++) { var pp = pts[list[li]]; if (Math.abs(pp[0] - q[0]) < 0.002 && Math.abs(pp[1] - q[1]) < 0.002) return list[li]; } } var id = pts.length; pts.push([q[0], q[1]]); (keyOf[cx + ',' + cy] = keyOf[cx + ',' + cy] || []).push(id); return id; }, vid = raw.map(ident);
    for (var i = 0; i < m; i++) splits.push([]);
    var bb = raw.map(function (q, i) { var q2 = raw[(i + 1) % m]; return [Math.min(q[0], q2[0]), Math.min(q[1], q2[1]), Math.max(q[0], q2[0]), Math.max(q[1], q2[1])]; });
    for (var i2 = 0; i2 < m; i2++) for (var j = i2 + 2; j < m; j++) {
      if (i2 === 0 && j === m - 1) continue; var A = bb[i2], B = bb[j]; if (A[2] < B[0] || B[2] < A[0] || A[3] < B[1] || B[3] < A[1]) continue;
      var hit = segInter(raw[i2], raw[(i2 + 1) % m], raw[j], raw[(j + 1) % m]); if (!hit) continue;
      var pt = [raw[i2][0] + (raw[(i2 + 1) % m][0] - raw[i2][0]) * hit[0], raw[i2][1] + (raw[(i2 + 1) % m][1] - raw[i2][1]) * hit[0]], id = ident(pt); splits[i2].push([hit[0], id]); splits[j].push([hit[1], id]);
    }
    var segs = [], tol = ARC * 1.5 + 1e-3, r = Math.abs(t);
    for (var e = 0; e < m; e++) {
      var seq = [[0, vid[e]]].concat(splits[e].sort(function (x, y) { return x[0] - y[0]; })).concat([[1, vid[(e + 1) % m]]]);
      for (var k = 0; k + 1 < seq.length; k++) { var a = seq[k][1], b = seq[k + 1][1]; if (a === b) continue; var mx = (pts[a][0] + pts[b][0]) / 2, my = (pts[a][1] + pts[b][1]) / 2; if (distTo(orig, origClosed, mx, my) >= r - tol) segs.push({ a: a, b: b, used: false }); }
    }
    var from = {}; segs.forEach(function (s, i) { (from[s.a] = from[s.a] || []).push(i); });
    var loops = [], near = 0.5;
    var nextFrom = function (id, ptc) { var c = (from[id] || []).map(function (i) { return segs[i]; }).filter(function (q) { return !q.used; }); if (c.length) return c; var best = null, bd = near; segs.forEach(function (q) { if (q.used) return; var d = Math.hypot(pts[q.a][0] - ptc[0], pts[q.a][1] - ptc[1]); if (d < bd) { bd = d; best = q; } }); return best ? [best] : []; };
    segs.forEach(function (s0) {
      if (s0.used) return; var chain = [], cur = s0, guard = 0, closedOk = false;
      while (cur && !cur.used && guard++ < 100000) {
        cur.used = true; chain.push(cur.a); var end = pts[cur.b], st = pts[s0.a];
        if (cur.b === s0.a || (chain.length > 2 && Math.hypot(end[0] - st[0], end[1] - st[1]) < near)) { closedOk = true; break; }
        var nx = nextFrom(cur.b, end);
        if (nx.length > 1) { var ix = pts[cur.b][0] - pts[cur.a][0], iy = pts[cur.b][1] - pts[cur.a][1], bestC = -1e18, pick = nx[0]; nx.forEach(function (q) { var ox = pts[q.b][0] - pts[q.a][0], oy = pts[q.b][1] - pts[q.a][1], c = (ix * oy - iy * ox) / ((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1); if (c > bestC) { bestC = c; pick = q; } }); cur = pick; } else cur = nx[0];
      }
      if (closedOk && chain.length >= 3) loops.push(chain.map(function (id) { return pts[id]; }));
    });
    return loops;
  }
  function simplify(p, tol) {
    var n = p.length; if (n < 8) return p; var keep = new Array(n).fill(false); keep[0] = true; keep[n - 1] = true; var st = [[0, n - 1]];
    while (st.length) { var s = st.pop(), a = s[0], b = s[1], mx = 0, mi = -1; for (var i = a + 1; i < b; i++) { var d = segDist(p[i][0], p[i][1], p[a][0], p[a][1], p[b][0], p[b][1]); if (d > mx) { mx = d; mi = i; } } if (mi >= 0 && mx > tol) { keep[mi] = true; st.push([a, mi], [mi, b]); } }
    return p.filter(function (q, i) { return keep[i]; });
  }
  /* returns the closed polygons (page points) left after moving the outline by d (positive = outward) */
  function offsetPaths(e, d, join) { var f = flatten(e, 3); return offsetPoints(f.pts, f.closed, d, join, false); }
  /* the same for a ready list of points; "all" keeps every loop, which the outline of a wide line needs (its holes) */
  function offsetPoints(list, closed, d, join, all) {
    var pts = clean(list, closed); if (pts.length < 2) return [];
    var orig = pts, work;
    if (closed) { if (pts.length < 3) return []; work = areaOf(pts) < 0 ? pts.slice().reverse() : pts.slice(); }
    else { if (d < 0) return []; var back = pts.slice(1, -1).reverse(); work = pts.concat(back); }
    var raw = rawOffset(work, d, join, !closed); if (raw.length < 3) return [];
    var loops = cleanOffset(raw, orig, closed, d).map(function (l) { return simplify(l.concat([l[0]]), 0.02).slice(0, -1); }).filter(function (l) { return l.length >= 3; });
    var sgn = closed ? 1 : 0; loops = loops.filter(function (l) { var a = areaOf(l); return Math.abs(a) > 1 && (!closed || a > 0 || d > 0); });
    loops.sort(function (a, b) { return Math.abs(areaOf(b)) - Math.abs(areaOf(a)); });
    if (d > 0 && loops.length > 1 && !all) loops = [loops[0]];
    return loops.map(function (l) { return l.map(function (q) { return { X: q[0], Y: q[1] }; }); });
  }
  function writePath(e, poly) {
    var pts = poly.map(function (p) { return [p.X, p.Y]; }), x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; pts.forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); });
    var w = Math.max(1, x2 - x1), h = Math.max(1, y2 - y1); e.pn = window.PallyBool ? PallyBool.nodes(pts, x1, y1, w, h) : pts.map(function (p) { return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]; }); e.x = x1; e.y = y1; e.w = w; e.h = h; e.rot = 0; e.flipX = false; e.flipY = false; e.open = false; e.shape = 'path';
  }
  function apply(d, join, keep) {
    var ids = P.sel(), list = pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0 && e.type === 'shape'; });
    if (!list.length) { X.toast('Select a shape first!'); return; }
    return Promise.resolve().then(function () {
      var made = [], failed = 0, empty = 0, p = pg();
      list.forEach(function (orig) {
        var e = keep ? clone(orig) : orig; if (keep) e.id = PL.uid(); if (!window.PallyNode || !PallyNode.toPath(e)) { failed++; return; }
        var polys = offsetPaths(e, d, join); if (!polys.length) { empty++; return; }
        writePath(e, polys[0]); if (keep) { p.els.splice(p.els.indexOf(orig) + 1, 0, e); } made.push(e.id);
        for (var i = 1; i < polys.length; i++) { var c = clone(e); c.id = PL.uid(); writePath(c, polys[i]); p.els.splice(p.els.indexOf(e) + 1, 0, c); made.push(c.id); }
      });
      if (!made.length) { X.toast(empty ? 'Nothing is left. The distance is too big for this shape!' : 'That shape cannot be changed this way yet!'); return; }
      P.drawPage(); P.commit(); P.select(made); P.render && P.render(); X.toast((d > 0 ? 'Outset' : 'Inset') + ' done!' + (failed ? ' Some shapes were skipped.' : ''));
    }).catch(function (err) { X.toast(err.message || 'That did not work!'); });
  }
  var KEY = 'pally_offset', st = { d: 20, join: 'round', keep: false }; try { Object.assign(st, JSON.parse(localStorage.getItem(KEY) || '{}')); } catch (e) { }
  function panel(a) {
    X.open(a, '<h5>Inset and outset</h5><p class="pro-none" style="margin-top:0">Moves the outline of the selected shape inward or outward!</p><label>Distance (px)<input type="number" id="ofd" min="0.5" step="1" value="' + st.d + '"></label>'
      + '<div class="pro-seg" id="ofj">' + [['round', 'Round'], ['miter', 'Sharp'], ['square', 'Cut']].map(function (j) { return '<button type="button" data-v="' + j[0] + '"' + (st.join === j[0] ? ' class="on"' : '') + '>' + j[1] + '</button>'; }).join('') + '</div>'
      + '<label>Keep the original<input type="checkbox" id="ofk"' + (st.keep ? ' checked' : '') + '></label><div class="pro-row"><button class="pro-go" id="ofo">Outset (grow)</button><button class="pro-go" id="ofi">Inset (shrink)</button></div>',
      function (p) {
        var save = function () { st.d = Math.max(0.5, +p.querySelector('#ofd').value || 20); st.keep = p.querySelector('#ofk').checked; try { localStorage.setItem(KEY, JSON.stringify(st)); } catch (e) { } };
        p.querySelector('#ofj').onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; st.join = b.dataset.v; p.querySelectorAll('#ofj button').forEach(function (x) { x.classList.toggle('on', x === b); }); save(); };
        p.querySelector('#ofo').onclick = function () { save(); apply(st.d, st.join, st.keep); }; p.querySelector('#ofi').onclick = function () { save(); apply(-st.d, st.join, st.keep); };
      });
  }
  X.btn('auto', 'Offset path', panel);
  window.PallyOffset = { apply: apply, panel: panel, _paths: offsetPaths, _points: offsetPoints, _flatten: flatten, _nodes: pageNodes };
})();
