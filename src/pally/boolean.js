/* Pally Shape math on real paths: Add, Subtract, Intersect and Exclude cut every outline where it crosses the others, keep the pieces that border the result
   and join them into new outlines. No picture is made, so the result is still a shape with a fill, a stroke and effects. Written for Pally. Uncopyright. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  var TOL = 0.02, EPS = 0.01;
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  /* the outline of a shape as closed loops of page points (curves are cut into short pieces) */
  /* a line drawn with a stroke (an open path, or an outline with no fill) is not a shape yet: its stroke is turned into a real outline first */
  function strokeOnly(e) { return e.type === 'shape' && e.sw > 0 && !!e.stroke && (!!e.open || !e.fill); }
  function capsule(a, b, r) {
    var ang = Math.atan2(b[1] - a[1], b[0] - a[0]), out = [], N = 8;
    for (var i = 0; i <= N; i++) { var t = ang - Math.PI / 2 + Math.PI * i / N; out.push([b[0] + Math.cos(t) * r, b[1] + Math.sin(t) * r]); }
    for (var k = 0; k <= N; k++) { var u = ang + Math.PI / 2 + Math.PI * k / N; out.push([a[0] + Math.cos(u) * r, a[1] + Math.sin(u) * r]); }
    return out;
  }
  function thin(p, tol) {   /* fewer points, same line */
    if (p.length < 3) return p; var keep = [p[0]], last = 0;
    for (var i = 2; i < p.length; i++) { var a = p[last], b = p[i], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1, far = false; for (var j = last + 1; j < i; j++) if (Math.abs((p[j][0] - a[0]) * dy - (p[j][1] - a[1]) * dx) / l > tol) { far = true; break; } if (far) { keep.push(p[i - 1]); last = i - 1; } }
    keep.push(p[p.length - 1]); return keep;
  }
  function dashed(p, pat) {
    var out = [], cur = [p[0]], k = 0, left = pat[0], draw = true;
    for (var i = 1; i < p.length; i++) {
      var a = p[i - 1], b = p[i], len = Math.hypot(b[0] - a[0], b[1] - a[1]), at = 0;
      while (len - at > left) { at += left; var q = [a[0] + (b[0] - a[0]) * at / len, a[1] + (b[1] - a[1]) * at / len]; if (draw) { cur.push(q); out.push(cur); } cur = [q]; draw = !draw; k = (k + 1) % pat.length; left = pat[k]; }
      left -= len - at; cur.push(b);
    }
    if (draw && cur.length > 1) out.push(cur); return out;
  }
  function strokeLoops(e) {
    var c = clone(e); if (c.shape !== 'compound' && (!window.PallyNode || !PallyNode.toPath(c))) return null;
    var lines = [];
    (c.shape === 'compound' && c.subs ? c.subs.map(function (pn) { return Object.assign(clone(c), { shape: 'path', pn: pn, open: false }); }) : [c]).forEach(function (t) {
      var f = window.PallyOffset._flatten(t), pts = thin(f.pts, 0.15); if (f.closed && pts.length > 2) pts = pts.concat([pts[0]]); if (pts.length < 2) return;
      (e.dash && PL.dashArr ? dashed(pts, PL.dashArr(e)) : [pts]).forEach(function (l) { lines.push(l); });
    });
    var caps = []; lines.forEach(function (l) { for (var i = 1; i < l.length; i++) if (Math.hypot(l[i][0] - l[i - 1][0], l[i][1] - l[i - 1][1]) > 0.02) caps.push([capsule(l[i - 1], l[i], e.sw / 2)]); });
    if (!caps.length || caps.length > 500) return null; var loops = run('add', caps); return loops.length ? loops : null;
  }
  function loopsOf(e) {
    if (strokeOnly(e)) return strokeLoops(e);
    var c = clone(e); if (c.shape === 'compound' && c.subs) {
      var out = []; c.subs.forEach(function (pn) { var t = Object.assign(clone(c), { shape: 'path', pn: pn, open: false }); var f = window.PallyOffset._flatten(t); if (f.pts.length > 2) out.push(f.pts); }); return out;
    }
    if (c.type !== 'shape' || !window.PallyNode || !PallyNode.toPath(c)) return null;
    var f = window.PallyOffset._flatten(c); return f.pts.length > 2 ? [f.pts] : null;
  }
  function inside(loops, x, y) { var c = 0; loops.forEach(function (p) { var n = p.length; for (var i = 0, j = n - 1; i < n; j = i++) { var a = p[i], b = p[j]; if ((a[1] > y) !== (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]) c++; } }); return (c & 1) === 1; }
  function inter(a, b, c, d) {
    var rx = b[0] - a[0], ry = b[1] - a[1], sx = d[0] - c[0], sy = d[1] - c[1], den = rx * sy - ry * sx; if (Math.abs(den) < 1e-12) return null;
    var qx = c[0] - a[0], qy = c[1] - a[1], t = (qx * sy - qy * sx) / den, u = (qx * ry - qy * rx) / den; if (t < 0 || t > 1 || u < 0 || u > 1) return null; return [t, u];
  }
  function segPoint(p, a, b) { var dx = b[0] - a[0], dy = b[1] - a[1], l2 = dx * dx + dy * dy; if (!l2) return null; var t = ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l2; if (t <= 1e-9 || t >= 1 - 1e-9) return null; var qx = a[0] + dx * t - p[0], qy = a[1] + dy * t - p[1]; return qx * qx + qy * qy <= TOL * TOL ? t : null; }
  /* ops: add, subtract (first shape minus the rest), intersect, xor; operands is a list of loop lists */
  function run(op, operands) {
    var pts = [], grid = {};
    function ident(q) { var cx = Math.floor(q[0] / TOL), cy = Math.floor(q[1] / TOL); for (var gx = -1; gx <= 1; gx++) for (var gy = -1; gy <= 1; gy++) { var l = grid[(cx + gx) + ',' + (cy + gy)]; if (l) for (var i = 0; i < l.length; i++) { var p = pts[l[i]]; if (Math.hypot(p[0] - q[0], p[1] - q[1]) <= TOL) return l[i]; } } pts.push(q); var k = cx + ',' + cy; (grid[k] = grid[k] || []).push(pts.length - 1); return pts.length - 1; }
    var L = []; operands.forEach(function (loops, oi) { loops.forEach(function (lp) { var ids = lp.map(ident), clean = ids.filter(function (id, i) { return id !== ids[(i + 1) % ids.length]; }); if (clean.length > 2) L.push({ o: oi, ids: clean }); }); });
    var E = []; L.forEach(function (lp, li) { lp.ids.forEach(function (id, i) { E.push({ l: li, a: id, b: lp.ids[(i + 1) % lp.ids.length], cut: [] }); }); });
    var bb = E.map(function (e) { var p = pts[e.a], q = pts[e.b]; return [Math.min(p[0], q[0]) - TOL, Math.min(p[1], q[1]) - TOL, Math.max(p[0], q[0]) + TOL, Math.max(p[1], q[1]) + TOL]; });
    for (var i = 0; i < E.length; i++) for (var j = i + 1; j < E.length; j++) {
      var A = bb[i], B = bb[j]; if (A[2] < B[0] || B[2] < A[0] || A[3] < B[1] || B[3] < A[1]) continue;
      if (E[i].l === E[j].l && E[i].a !== E[j].a && E[i].b !== E[j].b && E[i].a !== E[j].b && E[i].b !== E[j].a) { /* same loop: still cut where it crosses itself */ }
      var a = pts[E[i].a], b = pts[E[i].b], c = pts[E[j].a], d = pts[E[j].b];
      var h = inter(a, b, c, d); if (h && h[0] > 1e-9 && h[0] < 1 - 1e-9 && h[1] > 1e-9 && h[1] < 1 - 1e-9) { var id = ident([a[0] + (b[0] - a[0]) * h[0], a[1] + (b[1] - a[1]) * h[0]]); E[i].cut.push([h[0], id]); E[j].cut.push([h[1], id]); }
      var t1 = segPoint(c, a, b); if (t1 != null) E[i].cut.push([t1, E[j].a]); var t2 = segPoint(d, a, b); if (t2 != null) E[i].cut.push([t2, E[j].b]);
      var t3 = segPoint(a, c, d); if (t3 != null) E[j].cut.push([t3, E[i].a]); var t4 = segPoint(b, c, d); if (t4 != null) E[j].cut.push([t4, E[i].b]);
    }
    var N = operands.length, f = function (x, y) {
      var fl = operands.map(function (lp) { return inside(lp, x, y); }), any = fl.some(Boolean);
      if (op === 'add') return any; if (op === 'intersect') return fl.every(Boolean); if (op === 'subtract') return fl[0] && !fl.slice(1).some(Boolean);
      return fl.filter(Boolean).length % 2 === 1;
    };
    var out = {}, seen = {};
    E.forEach(function (e) {
      var seq = [[0, e.a]].concat(e.cut.sort(function (p, q) { return p[0] - q[0]; })).concat([[1, e.b]]);
      for (var k = 0; k + 1 < seq.length; k++) {
        var a = seq[k][1], b = seq[k + 1][1]; if (a === b) continue; var p = pts[a], q = pts[b], dx = q[0] - p[0], dy = q[1] - p[1], len = Math.hypot(dx, dy); if (len < 1e-9) continue;
        var mx = (p[0] + q[0]) / 2, my = (p[1] + q[1]) / 2, nx = dy / len * EPS, ny = -dx / len * EPS, L1 = f(mx + nx, my + ny), L2 = f(mx - nx, my - ny); if (L1 === L2) continue;
        var from = L1 ? a : b, to = L1 ? b : a, key = from + '>' + to; if (seen[key]) continue; seen[key] = 1; (out[from] = out[from] || []).push({ a: from, b: to, used: false });
      }
    });
    var loops = [], all = []; Object.keys(out).forEach(function (k) { out[k].forEach(function (s) { all.push(s); }); });
    all.forEach(function (s0) {
      if (s0.used) return; var chain = [], cur = s0, guard = 0, ok = false;
      while (cur && !cur.used && guard++ < 200000) {
        cur.used = true; chain.push(cur.a); if (cur.b === s0.a) { ok = true; break; }
        var cand = (out[cur.b] || []).filter(function (q) { return !q.used; }); if (!cand.length) break;
        if (cand.length > 1) { var ix = pts[cur.b][0] - pts[cur.a][0], iy = pts[cur.b][1] - pts[cur.a][1], best = -1e18, pick = cand[0]; cand.forEach(function (q) { var ox = pts[q.b][0] - pts[q.a][0], oy = pts[q.b][1] - pts[q.a][1], c = (ix * oy - iy * ox) / ((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1); if (c > best) { best = c; pick = q; } }); cur = pick; } else cur = cand[0];
      }
      if (ok && chain.length >= 3) loops.push(chain.map(function (id) { return pts[id]; }));
    });
    /* drop points that sit on a straight line between their neighbours */
    return loops.map(function (lp) { var o = lp.filter(function (p, i) { var a = lp[(i - 1 + lp.length) % lp.length], b = lp[(i + 1) % lp.length], cr = (p[0] - a[0]) * (b[1] - p[1]) - (p[1] - a[1]) * (b[0] - p[0]), l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1; return Math.abs(cr) / l > 0.003; }); return o.length > 2 ? o : lp; }).filter(function (lp) { return Math.abs(area(lp)) > 0.05; });
  }
  function area(p) { var a = 0, n = p.length; for (var i = 0; i < n; i++) { var q = p[(i + 1) % n]; a += p[i][0] * q[1] - q[0] * p[i][1]; } return a / 2; }
  /* writes the loops into an element: one loop is a normal path, several loops (holes, pieces) a compound shape */
  function write(e, loops) {
    var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; loops.forEach(function (l) { l.forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); }); });
    var w = Math.max(1, x2 - x1), h = Math.max(1, y2 - y1), mk = function (l) { return l.map(function (p) { return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]; }); };
    e.x = x1; e.y = y1; e.w = w; e.h = h; e.rot = 0; e.flipX = false; e.flipY = false; e.open = false; e.radius = 0;
    if (loops.length === 1) { e.shape = 'path'; e.pn = mk(loops[0]); delete e.subs; } else { e.shape = 'compound'; e.subs = loops.map(mk); delete e.pn; }
  }
  PL.SHAPES.compound = { name: 'Combined path', evenodd: true, d: function (w, h, r, e) { return ((e && e.subs) || []).map(function (pn) { return PL.pathD(pn, true, w, h); }).join(''); } };
  /* returns the new element or null when a shape cannot be turned into an outline (then the old picture way is used) */
  window.PallyBool = {
    run: run, loopsOf: loopsOf, strokeOnly: strokeOnly,
    /* the stroke of a line or outline becomes a filled shape */
    outline: function (e) { if (!(e.sw > 0 && e.stroke) || !window.PallyOffset) return null; var loops = strokeLoops(e); if (!loops) return null; var ne = clone(e); ne.id = PL.uid(); ne.fill = e.stroke; ne.sw = 0; delete ne.dash; write(ne, loops); return ne; },
    apply: function (op, els) {
      if (!window.PallyOffset) return null; var ops = els.map(loopsOf); if (ops.some(function (o) { return !o; })) return null;
      var loops = run(op, ops); if (!loops.length) return { empty: true };
      var ne = clone(els[0]); ne.id = PL.uid(); if (strokeOnly(els[0])) { ne.fill = ne.stroke; ne.sw = 0; delete ne.dash; } write(ne, loops); return ne;
    }
  };
})();
