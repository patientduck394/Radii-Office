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
  function thin(p, tol) {   /* fewer points, same line */
    if (p.length < 3) return p; var keep = [p[0]], last = 0;
    for (var i = 2; i < p.length; i++) { var a = p[last], b = p[i], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1, far = false, off = 0; for (var j = last + 1; j < i; j++) off = Math.max(off, segD(p[j], a, b));   /* distance to the piece itself, so a line that goes out and comes straight back (the arm of an asterisk) keeps its tip */ far = off > tol || (off > 0.004 && l > 5.5);   /* bends keep a point every few px, straight parts stay long */ if (far) { keep.push(p[i - 1]); last = i - 1; } }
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
  function flat(e) {   /* the outline as page points, fine enough to find the curves again afterwards */
    var f = window.PallyOffset._flatten(e, 3); return f;
  }
  /* ---- from many short pieces back to real curves: long pieces stay straight lines, sharp turns stay corners, the rest is fitted with Bezier curves ---- */
  var LONG = 11, SHARP = 28 * Math.PI / 180, FIT = 0.3;
  var sub = function (a, b) { return [a[0] - b[0], a[1] - b[1]]; }, add = function (a, b) { return [a[0] + b[0], a[1] + b[1]]; }, mul = function (a, k) { return [a[0] * k, a[1] * k]; }, dot = function (a, b) { return a[0] * b[0] + a[1] * b[1]; }, len = function (a) { return Math.hypot(a[0], a[1]); }, unit = function (a) { var l = len(a) || 1; return [a[0] / l, a[1] / l]; };
  function bez(c, t) { var u = 1 - t; return [u * u * u * c[0][0] + 3 * u * u * t * c[1][0] + 3 * u * t * t * c[2][0] + t * t * t * c[3][0], u * u * u * c[0][1] + 3 * u * u * t * c[1][1] + 3 * u * t * t * c[2][1] + t * t * t * c[3][1]]; }
  function fitRun(p, t1, t2, out, depth) {
    var n = p.length, a = p[0], b = p[n - 1], d3 = len(sub(b, a)) / 3;
    if (n === 2) { out.push([a, add(a, mul(t1, d3)), add(b, mul(t2, d3)), b]); return; }
    var u = [0]; for (var i = 1; i < n; i++) u.push(u[i - 1] + len(sub(p[i], p[i - 1]))); u = u.map(function (x) { return x / u[n - 1]; });
    var c, worst, at;
    for (var round = 0; round < 6; round++) {
      var c00 = 0, c01 = 0, c11 = 0, x0 = 0, x1 = 0;
      for (var k = 0; k < n; k++) { var t = u[k], s = 1 - t, A1 = mul(t1, 3 * s * s * t), A2 = mul(t2, 3 * s * t * t), rest = sub(p[k], add(mul(a, s * s * s + 3 * s * s * t), mul(b, 3 * s * t * t + t * t * t))); c00 += dot(A1, A1); c01 += dot(A1, A2); c11 += dot(A2, A2); x0 += dot(A1, rest); x1 += dot(A2, rest); }
      var det = c00 * c11 - c01 * c01, al = det ? (x0 * c11 - x1 * c01) / det : d3, ar = det ? (c00 * x1 - c01 * x0) / det : d3; if (al < 1e-6 || ar < 1e-6) al = ar = d3;
      c = [a, add(a, mul(t1, al)), add(b, mul(t2, ar)), b]; worst = 0; at = n >> 1;
      for (var m = 1; m < n - 1; m++) { var e = len(sub(bez(c, u[m]), p[m])); if (e > worst) { worst = e; at = m; } }
      if (worst <= FIT) { out.push(c); return; }
      if (worst > FIT * 8) break;
      for (var q = 1; q < n - 1; q++) {   /* move each point's place on the curve closer (Newton's method) */
        var v = u[q], w = 1 - v, pt = sub(bez(c, v), p[q]), d1 = add(add(mul(sub(c[1], c[0]), 3 * w * w), mul(sub(c[2], c[1]), 6 * w * v)), mul(sub(c[3], c[2]), 3 * v * v)), d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), 6 * w), mul(add(sub(c[3], mul(c[2], 2)), c[1]), 6 * v)), den = dot(d1, d1) + dot(pt, d2);
        if (den) u[q] = Math.max(0, Math.min(1, v - dot(pt, d1) / den));
      }
    }
    if (depth > 24) { out.push(c); return; }
    var mid = unit(sub(p[at - 1], p[at + 1]));   /* split at the worst point, keeping the join smooth */
    fitRun(p.slice(0, at + 1), t1, mid, out, depth + 1); fitRun(p.slice(at), mul(mid, -1), t2, out, depth + 1);
  }
  /* drop doubled points and needle spikes (a step out and straight back) before looking for curves */
  function tidy(lp) {
    var o = lp.slice(), changed = true;
    while (changed && o.length > 3) {
      changed = false;
      for (var i = 0; i < o.length && o.length > 3; i++) {
        var n = o.length, a = o[(i - 1 + n) % n], b = o[i], c = o[(i + 1) % n], ab = sub(b, a), bc = sub(c, b), l1 = len(ab), l2 = len(bc);
        if (l1 < 0.3 || (dot(ab, bc) < -0.9 * l1 * l2 && Math.abs(ab[0] * bc[1] - ab[1] * bc[0]) / Math.max(l1, l2) < 0.4)) { o.splice(i, 1); i--; changed = true; }
      }
    }
    return o;
  }
  /* a closed loop of points -> Bezier pieces [start, control, control, end]; a straight piece has no controls */
  function curves(lp) {
    lp = tidy(lp);
    var n = lp.length, dir = [], L = [], turn = [];
    for (var i = 0; i < n; i++) { var d = sub(lp[(i + 1) % n], lp[i]); L.push(len(d)); dir.push(unit(d)); }
    for (var j = 0; j < n; j++) turn.push(Math.acos(Math.max(-1, Math.min(1, dot(dir[(j - 1 + n) % n], dir[j])))));
    var straight = L.map(function (l, k) { return (l > LONG && l > 2.5 * Math.min(L[(k - 1 + n) % n], L[(k + 1) % n])) || l > 60 || (turn[k] > SHARP && turn[(k + 1) % n] > SHARP); });
    var brk = function (k) { return turn[k] > SHARP || straight[k] || straight[(k - 1 + n) % n]; };
    var start = 0; while (start < n && !brk(start)) start++; var whole = start === n; if (whole) start = 0;
    var out = [];
    for (var s = 0; s < n;) {
      var a = (start + s) % n;
      if (straight[a]) { out.push([lp[a], null, null, lp[(a + 1) % n]]); s++; continue; }
      var run = [lp[a]], e = a; do { e = (e + 1) % n; run.push(lp[e]); s++; } while (s < n && !brk(e));
      /* leave a straight neighbour in its own direction so the join is smooth; at a corner use the run's own direction */
      var before = (a - 1 + n) % n, t1 = turn[a] <= SHARP && straight[before] ? dir[before] : dir[a];
      var last = (e - 1 + n) % n, t2 = mul(turn[e] <= SHARP && straight[e] ? dir[e] : dir[last], -1);
      if (whole) { t1 = unit(add(dir[n - 1], dir[0])); t2 = mul(t1, -1); }
      fitRun(run, t1, t2, out, 0);
    }
    return out;
  }
  /* path nodes [x, y, outX, outY, inX, inY] as fractions of the box; the in control point is the node minus "in" */
  function toPn(segs, x1, y1, w, h) {
    var m = segs.length;
    return segs.map(function (s, i) {
      var prev = segs[(i - 1 + m) % m], o = s[1] ? sub(s[1], s[0]) : [0, 0], inn = prev[2] ? sub(prev[3], prev[2]) : [0, 0];
      return [(s[0][0] - x1) / w, (s[0][1] - y1) / h, o[0] / w, o[1] / h, inn[0] / w, inn[1] / h];
    });
  }
  function nodes(lp, x1, y1, w, h) { return toPn(curves(lp), x1, y1, w, h); }
  function bounds(g) {
    var out = [g[0], g[3]];
    if (g[1]) [0, 1].forEach(function (k) {
      var a = -g[0][k] + 3 * g[1][k] - 3 * g[2][k] + g[3][k], b = 2 * (g[0][k] - 2 * g[1][k] + g[2][k]), c = g[1][k] - g[0][k], d = b * b - 4 * a * c, ts = [];
      if (Math.abs(a) < 1e-9) { if (b) ts.push(-c / b); } else if (d >= 0) ts.push((-b + Math.sqrt(d)) / (2 * a), (-b - Math.sqrt(d)) / (2 * a));
      ts.forEach(function (t) { if (t > 0 && t < 1) out.push(bez(g, t)); });
    });
    return out;
  }
  function strokeLoops(e) {
    var c = clone(e); if (c.shape !== 'compound' && (!window.PallyNode || !PallyNode.toPath(c))) return null;
    /* the offset math can come back empty for one way of thinning the points and work for another (a smooth arch with a thick stroke did), so a few ways are tried */
    var tries = [0.08, 0, 0.2, 0.5, 1];
    /* a line that comes close to itself (the middle bar of a B touches its spine) is widened piece by piece and joined, which keeps every hole; other lines use the faster offset */
    var lines = strokeLines(e, c, 0.3);
    /* dashes that overlap each other (a dash that runs across where a closed line starts) would leave holes if they were just laid on top of each other, so they are joined the same way */
    if (lines && (touchesItself(lines, e.sw) || (lines.length > 1 && e.dash))) { var u = strokeUnion(lines, e.sw / 2); if (u) return u; }
    for (var ti = 0; ti < tries.length; ti++) { var got = strokeLoopsAt(e, c, tries[ti]); if (got === false) return null; if (got) return got; }
    /* the offset gave nothing in every try: the line is traced from the distance picture instead */
    var fine = strokeLines(e, c, 0.08); return fine ? strokeUnion(fine, e.sw / 2) : null;
  }
  function strokeLines(e, c, tol) {
    var lines = [];
    (c.shape === 'compound' && c.subs ? c.subs.map(function (pn) { return Object.assign(clone(c), { shape: 'path', pn: pn, open: false }); }) : [c]).forEach(function (t) {
      var f = flat(t), pts = tol ? thin(f.pts, tol) : f.pts.slice(); if (f.closed && pts.length > 2) pts = pts.concat([pts[0]]); if (pts.length < 2) return;
      (e.dash && PL.dashArr ? dashed(pts, PL.dashArr(e)) : [pts]).forEach(function (l) { lines.push(l); });
    });
    return lines;
  }
  /* true when two parts of the line that are far apart along it come closer than the stroke is wide */
  function touchesItself(lines, sw) {
    var total = lines.reduce(function (n, l) { return n + l.length; }, 0); if (total > 1500) return false;
    for (var li = 0; li < lines.length; li++) {
      var l = lines[li], acc = [0]; for (var i = 1; i < l.length; i++) acc.push(acc[i - 1] + Math.hypot(l[i][0] - l[i - 1][0], l[i][1] - l[i - 1][1]));
      for (var a = 0; a < l.length; a++) for (var b = a + 2; b < l.length; b++) if (acc[b] - acc[a] > sw * 2.5 && Math.hypot(l[a][0] - l[b][0], l[a][1] - l[b][1]) < sw * 0.95) return true;
    }
    return false;
  }
  /* the stroke as a picture of distances: every cell of a fine grid knows how far it is from the line, and the edge of the stroke is traced where that distance equals half the width
     (marching squares). Holes come out by themselves, however the line crosses or touches itself. */
  function strokeUnion(lines, r) {
    var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; lines.forEach(function (l) { l.forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); }); });
    var step = Math.max(0.3, (Math.max(x2 - x1, y2 - y1) + 2 * r) / 1300), pad = r + step * 3, ox = x1 - pad, oy = y1 - pad;
    var nx = Math.ceil((x2 - x1 + 2 * pad) / step) + 1, ny = Math.ceil((y2 - y1 + 2 * pad) / step) + 1; if (nx * ny > 2200000) return null;
    var F = new Float32Array(nx * ny).fill(r * 4);
    lines.forEach(function (l) {
      for (var i = 0; i + 1 < l.length; i++) {
        var a = l[i], b = l[i + 1], dx = b[0] - a[0], dy = b[1] - a[1], l2 = dx * dx + dy * dy, reach = r + step * 2;
        var i0 = Math.max(0, Math.floor((Math.min(a[0], b[0]) - reach - ox) / step)), i1 = Math.min(nx - 1, Math.ceil((Math.max(a[0], b[0]) + reach - ox) / step));
        var j0 = Math.max(0, Math.floor((Math.min(a[1], b[1]) - reach - oy) / step)), j1 = Math.min(ny - 1, Math.ceil((Math.max(a[1], b[1]) + reach - oy) / step));
        for (var j = j0; j <= j1; j++) for (var k = i0; k <= i1; k++) {
          var px = ox + k * step, py = oy + j * step, t = l2 ? Math.max(0, Math.min(1, ((px - a[0]) * dx + (py - a[1]) * dy) / l2)) : 0, d = Math.hypot(px - a[0] - dx * t, py - a[1] - dy * t);
          if (d < F[j * nx + k]) F[j * nx + k] = d;
        }
      }
    });
    var V = function (i, j) { return F[j * nx + i] - r; };
    var pts = {}, adj = {};
    var cross = function (kind, i, j) {   /* where the edge of a cell is crossed: kind h = from (i,j) to (i+1,j), v = from (i,j) to (i,j+1) */
      var key = kind + i + ',' + j; if (pts[key]) return key;
      var i2 = kind === 'h' ? i + 1 : i, j2 = kind === 'h' ? j : j + 1, va = V(i, j), vb = V(i2, j2), t = va / (va - vb);
      pts[key] = [ox + (i + (i2 - i) * t) * step, oy + (j + (j2 - j) * t) * step]; return key;
    };
    var link = function (a, b) { (adj[a] = adj[a] || []).push(b); (adj[b] = adj[b] || []).push(a); };
    for (var j = 0; j + 1 < ny; j++) for (var i = 0; i + 1 < nx; i++) {
      var tl = V(i, j), tr = V(i + 1, j), br = V(i + 1, j + 1), bl = V(i, j + 1), ins = [tl < 0, tr < 0, br < 0, bl < 0];
      if (ins[0] === ins[1] && ins[1] === ins[2] && ins[2] === ins[3]) continue;
      var e = [];   /* crossings around the cell: top, right, bottom, left */
      if (ins[0] !== ins[1]) e.push(['t', cross('h', i, j)]); if (ins[1] !== ins[2]) e.push(['r', cross('v', i + 1, j)]); if (ins[3] !== ins[2]) e.push(['b', cross('h', i, j + 1)]); if (ins[0] !== ins[3]) e.push(['l', cross('v', i, j)]);
      if (e.length === 2) link(e[0][1], e[1][1]);
      else if (e.length === 4) {
        var mid = (tl + tr + br + bl) / 4 < 0, T = e[0][1], R = e[1][1], B = e[2][1], L = e[3][1];
        if (mid === ins[0]) { link(T, L); link(R, B); } else { link(T, R); link(L, B); }
      }
    }
    var seen = {}, loops = [];
    Object.keys(adj).forEach(function (k0) {
      if (seen[k0]) return; var loop = [], cur = k0, prev = null, guard = 0;
      while (cur && !seen[cur] && guard++ < 400000) { seen[cur] = 1; loop.push(pts[cur]); var nb = adj[cur], nx2 = null; for (var q = 0; q < nb.length; q++) if (nb[q] !== prev && !seen[nb[q]]) { nx2 = nb[q]; break; } prev = cur; cur = nx2; }
      if (loop.length > 3) loops.push(rdp(loop, Math.max(0.12, step * 0.45)));
    });
    return loops.filter(function (lp) { return lp.length > 2; });
  }
  /* fewer points on a closed loop, keeping it within tol of the original */
  function rdp(loop, tol) {
    var n = loop.length, far = 0, fd = -1; for (var i = 1; i < n; i++) { var d = Math.hypot(loop[i][0] - loop[0][0], loop[i][1] - loop[0][1]); if (d > fd) { fd = d; far = i; } }
    var part = function (a, b) {   /* points from index a to b (inclusive), simplified */
      var seg = []; for (var i = a; i <= b; i++) seg.push(loop[i % n]); var keep = new Array(seg.length).fill(false); keep[0] = keep[seg.length - 1] = true; var st = [[0, seg.length - 1]];
      while (st.length) { var q = st.pop(), s = q[0], e = q[1], mx = 0, mi = -1; for (var k = s + 1; k < e; k++) { var d2 = segD(seg[k], seg[s], seg[e]); if (d2 > mx) { mx = d2; mi = k; } } if (mi >= 0 && mx > tol) { keep[mi] = true; st.push([s, mi], [mi, e]); } }
      return seg.filter(function (_, k) { return keep[k]; });
    };
    var A = part(0, far), B = part(far, n);
    return A.slice(0, -1).concat(B.slice(0, -1));
  }
  function segD(p, a, b) { var dx = b[0] - a[0], dy = b[1] - a[1], l2 = dx * dx + dy * dy; if (!l2) return Math.hypot(p[0] - a[0], p[1] - a[1]); var t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l2)); return Math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dy * t); }
  function strokeLoopsAt(e, c, tol) {
    var lines = [];
    (c.shape === 'compound' && c.subs ? c.subs.map(function (pn) { return Object.assign(clone(c), { shape: 'path', pn: pn, open: false }); }) : [c]).forEach(function (t) {
      var f = flat(t), pts = tol ? thin(f.pts, tol) : f.pts.slice(); if (f.closed && pts.length > 2) pts = pts.concat([pts[0]]); if (pts.length < 2) return;
      (e.dash && PL.dashArr ? dashed(pts, PL.dashArr(e)) : [pts]).forEach(function (l) { lines.push(l); });
    });
    /* each line (or dash) is moved out by half the width; a closed outline has an outer and an inner edge */
    var r = e.sw / 2, loops = [], take = function (paths) { paths.forEach(function (l) { loops.push(l.map(function (q) { return [q.X, q.Y]; })); }); };
    var total = lines.reduce(function (n, l) { return n + l.length; }, 0); if (total > 6000) return false;
    lines.forEach(function (l) {
      var shut = l.length > 3 && Math.hypot(l[0][0] - l[l.length - 1][0], l[0][1] - l[l.length - 1][1]) < 1e-6;
      if (shut) {
        /* a closed line that touches or crosses itself (the middle of a B) has no clean "inside", so it is widened like an open line that comes back to its start; that keeps every hole */
        var whole = window.PallyOffset._points(l, false, r, 'round', true);
        if (whole && whole.length) take(whole);
        else { var ring = l.slice(0, -1); take(window.PallyOffset._points(ring, true, r, 'round', true)); take(window.PallyOffset._points(ring, true, -r, 'round', true)); }
      }
      else take(window.PallyOffset._points(l, false, r, 'round', true));
    });
    return loops.length ? loops : null;
  }
  /* a loop of curve pieces becomes points to work with, and every short edge remembers its curve and where on it it lies */
  function sample(segs) {
    var pts = [], src = [];
    segs.forEach(function (g) {
      var steps = 1;
      if (g[1]) steps = Math.max(12, Math.min(500, Math.ceil((len(sub(g[1], g[0])) + len(sub(g[2], g[1])) + len(sub(g[3], g[2]))) / 3)));
      for (var k = 0; k < steps; k++) { pts.push(k ? bez(g, k / steps) : g[0]); src.push({ c: g, a: k / steps, b: (k + 1) / steps }); }
    });
    pts.src = src; return pts;
  }
  /* the exact curve pieces of a shape, straight from its nodes: nothing is guessed */
  function exact(t) {
    var N = window.PallyOffset._nodes(t), n = N.length, out = [];
    for (var i = 0; i < (t.open ? n - 1 : n); i++) {
      var a = N[i], b = N[(i + 1) % n], p = [a.x, a.y], q = [b.x, b.y];
      if (!a.ox && !a.oy && !b.ix && !b.iy) { if (len(sub(q, p)) > 1e-6) out.push([p, null, null, q]); } else out.push([p, [a.x + a.ox, a.y + a.oy], [b.x - b.ix, b.y - b.iy], q]);
    }
    if (out.length && len(sub(out[0][0], out[out.length - 1][3])) > 1e-6) out.push([out[out.length - 1][3], null, null, out[0][0]]);
    return out;
  }
  function loopsOf(e) {
    if (strokeOnly(e)) { var l = strokeLoops(e); return l && l.map(function (lp) { return sample(curves(lp)); }); }
    var c = clone(e);
    if (c.shape === 'compound' && c.subs) {
      var parts = c.subs.map(function (pn) { return sample(exact(Object.assign(clone(c), { shape: 'path', pn: pn, open: false }))); }).filter(function (l) { return l.length > 2; });
      /* a combined path that is filled as one lump (Combine) has overlapping pieces that are NOT holes: join them first */
      if (c.nz && parts.length > 1) { try { var un = run('add', [parts]); if (un.length) return un.map(function (lp) { return sample(lp); }); } catch (err) { /* fall back to the pieces */ } }
      return parts;
    }
    if (c.type !== 'shape' || !window.PallyNode || !PallyNode.toPath(c)) return null;
    var one = sample(exact(c)); return one.length > 2 ? [one] : null;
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
    var L = []; operands.forEach(function (loops, oi) { loops.forEach(function (lp) { L.push({ o: oi, ids: lp.map(ident), src: lp.src }); }); });
    var E = []; L.forEach(function (lp, li) { lp.ids.forEach(function (id, i) { var to = lp.ids[(i + 1) % lp.ids.length]; if (to !== id) E.push({ l: li, a: id, b: to, s: lp.src[i], cut: [] }); }); });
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
        var from = L1 ? a : b, to = L1 ? b : a, key = from + '>' + to; if (seen[key]) continue; seen[key] = 1; var g = e.s, ta = g.a + (g.b - g.a) * seq[k][0], tb = g.a + (g.b - g.a) * seq[k + 1][0]; (out[from] = out[from] || []).push({ a: from, b: to, used: false, c: g.c, t0: L1 ? ta : tb, t1: L1 ? tb : ta });
      }
    });
    var loops = [], all = []; Object.keys(out).forEach(function (k) { out[k].forEach(function (s) { all.push(s); }); });
    all.forEach(function (s0) {
      if (s0.used) return; var chain = [], cur = s0, guard = 0, ok = false;
      while (cur && !cur.used && guard++ < 200000) {
        cur.used = true; chain.push(cur); if (cur.b === s0.a) { ok = true; break; }
        var cand = (out[cur.b] || []).filter(function (q) { return !q.used; }); if (!cand.length) break;
        if (cand.length > 1) { var ix = pts[cur.b][0] - pts[cur.a][0], iy = pts[cur.b][1] - pts[cur.a][1], best = -1e18, pick = cand[0]; cand.forEach(function (q) { var ox = pts[q.b][0] - pts[q.a][0], oy = pts[q.b][1] - pts[q.a][1], c = (ix * oy - iy * ox) / ((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1); if (c > best) { best = c; pick = q; } }); cur = pick; } else cur = cand[0];
      }
      if (ok && chain.length >= 2) loops.push(rebuild(chain, pts));
    });
    return loops.filter(function (l) { return l.length > 1; });
  }
  /* where on a curve a point lies, starting from a good guess */
  function nearest(c, p, t) {
    for (var i = 0; i < 8; i++) {
      var w = 1 - t, q = sub(bez(c, t), p), d1 = add(add(mul(sub(c[1], c[0]), 3 * w * w), mul(sub(c[2], c[1]), 6 * w * t)), mul(sub(c[3], c[2]), 3 * t * t)), d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), 6 * w), mul(add(sub(c[3], mul(c[2], 2)), c[1]), 6 * t)), den = dot(d1, d1) + dot(q, d2);
      if (!den) break; t = Math.max(0, Math.min(1, t - dot(q, d1) / den));
    }
    return t;
  }
  /* the part of a curve between two places on it (backwards when the second comes first) */
  function part(c, a, b) {
    var mix = function (p, q, t) { return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]; };
    var cut = function (g, t) { var p = mix(g[0], g[1], t), q = mix(g[1], g[2], t), r = mix(g[2], g[3], t), pq = mix(p, q, t), qr = mix(q, r, t), m = mix(pq, qr, t); return [[g[0], p, pq, m], [m, qr, r, g[3]]]; };
    var lo = Math.min(a, b), hi = Math.max(a, b), g = lo > 0 ? cut(c, lo)[1] : c;
    if (hi < 1) g = cut(g, lo < 1 ? (hi - lo) / (1 - lo) : 0)[0];
    return a <= b ? g : [g[3], g[2], g[1], g[0]];
  }
  /* short edges that follow one another on the same curve are one piece of it again */
  function rebuild(chain, pts) {
    var runs = [];
    chain.forEach(function (s) {
      var r = runs[runs.length - 1];
      if (r && r.c === s.c && (s.t1 > s.t0) === (r.t1 > r.t0) && Math.abs(s.t0 - r.t1) < 0.05) { r.t1 = s.t1; r.b = s.b; } else runs.push({ c: s.c, t0: s.t0, t1: s.t1, a: s.a, b: s.b });
    });
    var f = runs[0], l = runs[runs.length - 1];
    if (runs.length > 1 && l.c === f.c && (l.t1 > l.t0) === (f.t1 > f.t0) && Math.abs(f.t0 - l.t1) < 0.05) { f.t0 = l.t0; f.a = l.a; runs.pop(); }
    var segs = [];
    runs.forEach(function (r) {
      var p = pts[r.a], q = pts[r.b];
      if (!r.c[1]) { segs.push([p, null, null, q]); return; }
      var g = part(r.c, nearest(r.c, p, r.t0), nearest(r.c, q, r.t1)), d0 = sub(p, g[0]), d1 = sub(q, g[3]);
      segs.push([p, add(g[1], d0), add(g[2], d1), q]);
    });
    /* leave out crumbs, and join straight pieces that carry on in the same direction */
    for (var i = 0; i < segs.length && segs.length > 2; i++) {
      var g = segs[i], nx = segs[(i + 1) % segs.length];
      if (len(sub(g[3], g[0])) < 0.15 && (!g[1] || len(sub(g[1], g[0])) + len(sub(g[2], g[3])) < 0.3)) { var before = segs[(i - 1 + segs.length) % segs.length]; before[3] = g[3]; segs.splice(i, 1); i--; continue; }
      if (!g[1] && !nx[1]) { var u = sub(g[3], g[0]), v = sub(nx[3], nx[0]); if (dot(u, v) > 0 && Math.abs(u[0] * v[1] - u[1] * v[0]) / (len(add(u, v)) || 1) < 0.01) { segs[i] = [g[0], null, null, nx[3]]; segs.splice((i + 1) % segs.length, 1); i -= (i + 1) > segs.length ? 2 : 1; } }
    }
    return segs;
  }
  function area(p) { var a = 0, n = p.length; for (var i = 0; i < n; i++) { var q = p[(i + 1) % n]; a += p[i][0] * q[1] - q[0] * p[i][1]; } return a / 2; }
  /* writes the loops into an element: one loop is a normal path, several loops (holes, pieces) a compound shape */
  function write(e, loops) {
    var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; loops.forEach(function (l) { l.forEach(function (g) { bounds(g).forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); }); }); });
    var w = Math.max(1, x2 - x1), h = Math.max(1, y2 - y1), mk = function (l) { return toPn(l, x1, y1, w, h); };
    e.x = x1; e.y = y1; e.w = w; e.h = h; e.rot = 0; e.flipX = false; e.flipY = false; e.open = false; e.radius = 0;
    if (loops.length === 1) { e.shape = 'path'; e.pn = mk(loops[0]); delete e.subs; } else { e.shape = 'compound'; e.subs = loops.map(mk); delete e.pn; }
  }
  /* holes must run the opposite way round to the outline around them: the page does not care (it fills "every other layer"), but font tools such as Glyphr Studio only cut a hole
     where the direction is opposite. So loops are written outline-clockwise and hole-counterclockwise, however deep they sit in each other. */
  function reversePn(pn) { var o = []; for (var i = pn.length - 1; i >= 0; i--) { var n = pn[i]; o.push([n[0], n[1], -(n[4] || 0), -(n[5] || 0), -(n[2] || 0), -(n[3] || 0)]); } return o; }
  function orientSubs(subs, w, h) {
    var polys = subs.map(function (pn) { return pn.map(function (n) { return [n[0] * w, n[1] * h]; }); });
    return subs.map(function (pn, i) {
      var depth = 0, q = polys[i][0]; polys.forEach(function (pl, j) { if (j !== i && inside([pl], q[0], q[1])) depth++; });
      var a = 0, pl2 = polys[i]; for (var k = 0; k < pl2.length; k++) { var b = pl2[(k + 1) % pl2.length]; a += pl2[k][0] * b[1] - b[0] * pl2[k][1]; }
      var want = depth % 2 ? -1 : 1; return a && (a > 0 ? 1 : -1) !== want ? reversePn(pn) : pn;
    });
  }
  PL.SHAPES.compound = { name: 'Combined path', evenodd: true, d: function (w, h, r, e) { var subs = (e && e.subs) || []; if (e && e.nz) return subs.map(function (pn) { return PL.pathD(pn, true, w, h); }).join(''); return orientSubs(subs, w, h).map(function (pn) { return PL.pathD(pn, true, w, h); }).join(''); } };
  /* returns the new element or null when a shape cannot be turned into an outline (then the old picture way is used) */
  /* the exact outline (curves kept) of a closed shape, or null */
  function exactLoops(e) {
    var c = clone(e); if (c.type !== 'shape' || c.open) return null;
    if (c.shape === 'compound' && c.subs) return c.subs.map(function (pn) { return exact(Object.assign(clone(c), { shape: 'path', pn: pn, open: false })); }).filter(function (l) { return l.length > 1; });
    if (!window.PallyNode || !PallyNode.toPath(c)) return null; var one = exact(c); return one.length > 1 ? [one] : null;
  }
  function turnArea(segs) { var a = 0; segs.forEach(function (g) { a += g[0][0] * g[3][1] - g[3][0] * g[0][1]; }); return a / 2; }
  function flip(segs) { return segs.slice().reverse().map(function (g) { return [g[3], g[2], g[1], g[0]]; }); }
  /* Combine: every outline becomes a piece of one path (like Inkscape's Path > Combine). Nothing is cut where they cross; the result has the look of the top shape.
     All pieces run the same way round, so where they overlap the fill stays filled and the outlines all stay. */
  function combine(els) {
    var loops = []; for (var i = 0; i < els.length; i++) { var ls = exactLoops(els[i]); if (!ls) return null; ls.forEach(function (l) { loops.push(turnArea(l) < 0 ? flip(l) : l); }); }
    if (loops.length < 2) return null;
    var ne = clone(els[els.length - 1]); ne.id = PL.uid(); write(ne, loops); ne.nz = true; return ne;
  }
  /* Divide: every region that the shapes make together becomes its own shape (the pieces where shapes overlap, and the parts of each that stick out) */
  function divide(els) {
    var ops = els.map(loopsOf); if (ops.some(function (o) { return !o; })) return null;
    var cells = [], made = function (segs) { return segs.length ? { segs: segs, pts: segs.map(function (lp) { return sample(lp); }) } : null; };
    ops.forEach(function (B, bi) {
      var next = [];
      cells.forEach(function (c) {
        var I = made(run('intersect', [c.pts, B])), D = made(run('subtract', [c.pts, B]));
        if (I) next.push({ segs: I.segs, pts: I.pts, el: els[bi] }); if (D) next.push({ segs: D.segs, pts: D.pts, el: c.el });
      });
      var R = made(run('subtract', [B].concat(ops.slice(0, bi)))); if (R) next.push({ segs: R.segs, pts: R.pts, el: els[bi] });
      cells = next;
    });
    return cells.map(function (c) {
      var ne = clone(c.el); ne.id = PL.uid(); if (strokeOnly(c.el)) { ne.fill = ne.stroke; ne.sw = 0; delete ne.dash; } delete ne.nz; write(ne, c.segs); return ne;
    });
  }
  window.PallyBool = {
    combine: combine, divide: divide,
    run: run, loopsOf: loopsOf, strokeOnly: strokeOnly, nodes: nodes, _stroke: { lines: strokeLines, touches: touchesItself, union: strokeUnion },
    /* the stroke of a line or outline becomes a filled shape */
    outline: function (e) { if (!(e.sw > 0 && e.stroke) || !window.PallyOffset) return null; var loops = strokeLoops(e); if (!loops) return null; loops = loops.map(curves); var ne = clone(e); ne.id = PL.uid(); ne.fill = e.stroke; ne.sw = 0; delete ne.dash; write(ne, loops); return ne; },
    apply: function (op, els) {
      if (!window.PallyOffset) return null;
      if (op === 'combine') return combine(els);
      if (op === 'divide') return divide(els);
      if (op === 'minusback') { els = [els[els.length - 1]].concat(els.slice(0, -1)); op = 'subtract'; } var ops = els.map(loopsOf); if (ops.some(function (o) { return !o; })) return null;
      var loops = run(op, ops); if (!loops.length) return { empty: true };
      var ne = clone(els[0]); ne.id = PL.uid(); if (strokeOnly(els[0])) { ne.fill = ne.stroke; ne.sw = 0; delete ne.dash; } write(ne, loops); return ne;
    }
  };
})();
