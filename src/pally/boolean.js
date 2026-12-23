(() => {
  'use strict';
  let P, X, PL, TOL, EPS, LONG, SHARP, FIT, sub, add, mul, dot, len, unit;
  P = window.Palette;
  X = window.PallyPro;
  PL = window.PL;
  if (((!P) || (!X)) || (!PL)) {
    return;
  }
  TOL = 0.02;
  EPS = 0.01;
  function clone(o) {
    return JSON.parse(JSON.stringify(o));
  }
  function strokeOnly(e) {
    return (((e.type === "shape") && (e.sw > 0)) && (!(!e.stroke))) && (((!(!e.open)) || (!e.fill)));
  }
  function thin(p, tol) {
    let keep, last;
    if (p.length < 3) {
      return p;
    }
    keep = [p[0]];
    last = 0;
    for (var i = 2; i < p.length; i += 1) {
      var a = p[last];
      var b = p[i];
      var dx = b[0] - a[0];
      var dy = b[1] - a[1];
      var l = Math.hypot(dx, dy) || 1;
      var far = false;
      var off = 0;
      for (var j = last + 1; j < i; j += 1) {
        off = Math.max(off, segD(p[j], a, b));
      }
      far = (off > tol) || ((off > 0.004) && (l > 5.5));
      if (far) {
        keep.push(p[(i - 1)]);
        last = i - 1;
      }
    }
    keep.push(p[(p.length - 1)]);
    return keep;
  }
  function dashed(p, pat) {
    let out, cur, k, left, draw;
    out = [];
    cur = [p[0]];
    k = 0;
    left = pat[0];
    draw = true;
    for (var i = 1; i < p.length; i += 1) {
      var a = p[(i - 1)];
      var b = p[i];
      var len = Math.hypot((b[0] - a[0]), (b[1] - a[1]));
      var at = 0;
      while ((len - at) > left) {
        at += left;
        var q = [(a[0] + ((((b[0] - a[0])) * at) / len)), (a[1] + ((((b[1] - a[1])) * at) / len))];
        if (draw) {
          cur.push(q);
          out.push(cur);
        }
        cur = [q];
        draw = !draw;
        k = ((k + 1)) % pat.length;
        left = pat[k];
      }
      left -= len - at;
      cur.push(b);
    }
    if (draw && (cur.length > 1)) {
      out.push(cur);
    }
    return out;
  }
  function flat(e) {
    let f;
    f = window.PallyOffset._flatten(e, 3);
    return f;
  }
  LONG = 11;
  SHARP = (28 * Math.PI) / 180;
  FIT = 0.3;
  function fn_a(a, b) {
    return [(a[0] - b[0]), (a[1] - b[1])];
  }
  function fn_a_2(a, b) {
    return [(a[0] + b[0]), (a[1] + b[1])];
  }
  function fn_a_3(a, k) {
    return [(a[0] * k), (a[1] * k)];
  }
  function fn_a_4(a, b) {
    return (a[0] * b[0]) + (a[1] * b[1]);
  }
  function fn_a_5(a) {
    return Math.hypot(a[0], a[1]);
  }
  function fn_a_6(a) {
    let l;
    l = len(a) || 1;
    return [(a[0] / l), (a[1] / l)];
  }
  sub = fn_a;
  add = fn_a_2;
  mul = fn_a_3;
  dot = fn_a_4;
  len = fn_a_5;
  unit = fn_a_6;
  function bez(c, t) {
    let u;
    u = 1 - t;
    return [((((((u * u) * u) * c[0][0]) + ((((3 * u) * u) * t) * c[1][0])) + ((((3 * u) * t) * t) * c[2][0])) + (((t * t) * t) * c[3][0])), ((((((u * u) * u) * c[0][1]) + ((((3 * u) * u) * t) * c[1][1])) + ((((3 * u) * t) * t) * c[2][1])) + (((t * t) * t) * c[3][1]))];
  }
  function fitRun(p, t1, t2, out, depth) {
    let n, a, b, d3, u, mid;
    n = p.length;
    a = p[0];
    b = p[(n - 1)];
    d3 = len(sub(b, a)) / 3;
    if (n === 2) {
      out.push([a, add(a, mul(t1, d3)), add(b, mul(t2, d3)), b]);
      return;
    }
    u = [0];
    for (var i = 1; i < n; i += 1) {
      u.push((u[(i - 1)] + len(sub(p[i], p[(i - 1)]))));
    }
    function map_x(x) {
      return x / u[(n - 1)];
    }
    u = u.map(map_x);
    var c;
    var worst;
    var at;
    for (var round = 0; round < 6; round += 1) {
      var c00 = 0;
      var c01 = 0;
      var c11 = 0;
      var x0 = 0;
      var x1 = 0;
      for (var k = 0; k < n; k += 1) {
        var t = u[k];
        var s = 1 - t;
        var A1 = mul(t1, (((3 * s) * s) * t));
        var A2 = mul(t2, (((3 * s) * t) * t));
        var rest = sub(p[k], add(mul(a, (((s * s) * s) + (((3 * s) * s) * t))), mul(b, ((((3 * s) * t) * t) + ((t * t) * t)))));
        c00 += dot(A1, A1);
        c01 += dot(A1, A2);
        c11 += dot(A2, A2);
        x0 += dot(A1, rest);
        x1 += dot(A2, rest);
      }
      var det = (c00 * c11) - (c01 * c01);
      var al = det ? ((((x0 * c11) - (x1 * c01))) / det) : d3;
      var ar = det ? ((((c00 * x1) - (c01 * x0))) / det) : d3;
      if ((al < 1e-6) || (ar < 1e-6)) {
        al = ar = d3;
      }
      c = [a, add(a, mul(t1, al)), add(b, mul(t2, ar)), b];
      worst = 0;
      at = n >> 1;
      for (var m = 1; m < (n - 1); m += 1) {
        var e = len(sub(bez(c, u[m]), p[m]));
        if (e > worst) {
          worst = e;
          at = m;
        }
      }
      if (worst <= FIT) {
        out.push(c);
        return;
      }
      if (worst > (FIT * 8)) {
        break;
      }
      for (var q = 1; q < (n - 1); q += 1) {
        var v = u[q];
        var w = 1 - v;
        var pt = sub(bez(c, v), p[q]);
        var d1 = add(add(mul(sub(c[1], c[0]), ((3 * w) * w)), mul(sub(c[2], c[1]), ((6 * w) * v))), mul(sub(c[3], c[2]), ((3 * v) * v)));
        var d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), (6 * w)), mul(add(sub(c[3], mul(c[2], 2)), c[1]), (6 * v)));
        var den = dot(d1, d1) + dot(pt, d2);
        if (den) {
          u[q] = Math.max(0, Math.min(1, (v - (dot(pt, d1) / den))));
        }
      }
    }
    if (depth > 24) {
      out.push(c);
      return;
    }
    mid = unit(sub(p[(at - 1)], p[(at + 1)]));
    fitRun(p.slice(0, (at + 1)), t1, mid, out, (depth + 1));
    fitRun(p.slice(at), mul(mid, (-1)), t2, out, (depth + 1));
  }
  function tidy(lp) {
    let o, changed;
    o = lp.slice();
    changed = true;
    while (changed && (o.length > 3)) {
      changed = false;
      for (var i = 0; (i < o.length) && (o.length > 3); i += 1) {
        var n = o.length;
        var a = o[((((i - 1) + n)) % n)];
        var b = o[i];
        var c = o[(((i + 1)) % n)];
        var ab = sub(b, a);
        var bc = sub(c, b);
        var l1 = len(ab);
        var l2 = len(bc);
        if ((l1 < 0.3) || ((dot(ab, bc) < (((-0.9) * l1) * l2)) && ((Math.abs(((ab[0] * bc[1]) - (ab[1] * bc[0]))) / Math.max(l1, l2)) < 0.4))) {
          o.splice(i, 1);
          i -= 1;
          changed = true;
        }
      }
    }
    return o;
  }
  function curves(lp) {
    let n, dir, L, turn, straight, brk, start, whole, out;
    lp = tidy(lp);
    n = lp.length;
    dir = [];
    L = [];
    turn = [];
    for (var i = 0; i < n; i += 1) {
      var d = sub(lp[(((i + 1)) % n)], lp[i]);
      L.push(len(d));
      dir.push(unit(d));
    }
    for (var j = 0; j < n; j += 1) {
      turn.push(Math.acos(Math.max((-1), Math.min(1, dot(dir[((((j - 1) + n)) % n)], dir[j])))));
    }
    function map_l(l, k) {
      return (((l > LONG) && (l > (2.5 * Math.min(L[((((k - 1) + n)) % n)], L[(((k + 1)) % n)])))) || (l > 60)) || ((turn[k] > SHARP) && (turn[(((k + 1)) % n)] > SHARP));
    }
    straight = L.map(map_l);
    function fn_k(k) {
      return ((turn[k] > SHARP) || straight[k]) || straight[((((k - 1) + n)) % n)];
    }
    brk = fn_k;
    start = 0;
    while ((start < n) && (!brk(start))) {
      start += 1;
    }
    whole = start === n;
    if (whole) {
      start = 0;
    }
    out = [];
    for (var s = 0; s < n; ) {
      var a = ((start + s)) % n;
      if (straight[a]) {
        out.push([lp[a], null, null, lp[(((a + 1)) % n)]]);
        s += 1;
        continue;
      }
      var run = [lp[a]];
      var e = a;
      do {
        e = ((e + 1)) % n;
        run.push(lp[e]);
        s += 1;
      } while ((s < n) && (!brk(e)));
      var before = (((a - 1) + n)) % n;
      var t1 = ((turn[a] <= SHARP) && straight[before]) ? dir[before] : dir[a];
      var last = (((e - 1) + n)) % n;
      var t2 = mul((((turn[e] <= SHARP) && straight[e]) ? dir[e] : dir[last]), (-1));
      if (whole) {
        t1 = unit(add(dir[(n - 1)], dir[0]));
        t2 = mul(t1, (-1));
      }
      fitRun(run, t1, t2, out, 0);
    }
    return out;
  }
  function toPn(segs, x1, y1, w, h) {
    let m;
    m = segs.length;
    function map_s(s, i) {
      let prev, o, inn;
      prev = segs[((((i - 1) + m)) % m)];
      o = s[1] ? sub(s[1], s[0]) : [0, 0];
      inn = prev[2] ? sub(prev[3], prev[2]) : [0, 0];
      return [(((s[0][0] - x1)) / w), (((s[0][1] - y1)) / h), (o[0] / w), (o[1] / h), (inn[0] / w), (inn[1] / h)];
    }
    return segs.map(map_s);
  }
  function nodes(lp, x1, y1, w, h) {
    return toPn(curves(lp), x1, y1, w, h);
  }
  function bounds(g) {
    let out;
    out = [g[0], g[3]];
    if (g[1]) {
      function each_k(k) {
        let a, b, c, d, ts;
        a = (((-g[0][k]) + (3 * g[1][k])) - (3 * g[2][k])) + g[3][k];
        b = 2 * (((g[0][k] - (2 * g[1][k])) + g[2][k]));
        c = g[1][k] - g[0][k];
        d = (b * b) - ((4 * a) * c);
        ts = [];
        if (Math.abs(a) < 1e-9) {
          if (b) {
            ts.push(((-c) / b));
          }
        } else if (d >= 0) {
          ts.push(((((-b) + Math.sqrt(d))) / ((2 * a))), ((((-b) - Math.sqrt(d))) / ((2 * a))));
        }
        function each_t(t) {
          if ((t > 0) && (t < 1)) {
            out.push(bez(g, t));
          }
        }
        ts.forEach(each_t);
      }
      [0, 1].forEach(each_k);
    }
    return out;
  }
  function strokeLoops(e) {
    let c, tries, lines, fine;
    c = clone(e);
    if ((c.shape !== "compound") && (((!window.PallyNode) || (!PallyNode.toPath(c))))) {
      return null;
    }
    tries = [0.08, 0, 0.2, 0.5, 1];
    lines = strokeLines(e, c, 0.3);
    if (lines && ((touchesItself(lines, e.sw) || ((lines.length > 1) && e.dash)))) {
      var u = strokeUnion(lines, (e.sw / 2));
      if (u) {
        return u;
      }
    }
    for (var ti = 0; ti < tries.length; ti += 1) {
      var got = strokeLoopsAt(e, c, tries[ti]);
      if (got === false) {
        return null;
      }
      if (got) {
        return got;
      }
    }
    fine = strokeLines(e, c, 0.08);
    return fine ? strokeUnion(fine, (e.sw / 2)) : null;
  }
  function strokeLines(e, c, tol) {
    let lines;
    lines = [];
    function map_pn(pn) {
      return Object.assign(clone(c), {shape: "path", pn: pn, open: false});
    }
    function each_t_2(t) {
      let f, pts;
      f = flat(t);
      pts = tol ? thin(f.pts, tol) : f.pts.slice();
      if (f.closed && (pts.length > 2)) {
        pts = pts.concat([pts[0]]);
      }
      if (pts.length < 2) {
        return;
      }
      function each_l(l) {
        lines.push(l);
      }
      (((e.dash && PL.dashArr) ? dashed(pts, PL.dashArr(e)) : [pts])).forEach(each_l);
    }
    ((((c.shape === "compound") && c.subs) ? c.subs.map(map_pn) : [c])).forEach(each_t_2);
    return lines;
  }
  function touchesItself(lines, sw) {
    let total;
    function reduce_n(n, l) {
      return n + l.length;
    }
    total = lines.reduce(reduce_n, 0);
    if (total > 1500) {
      return false;
    }
    for (var li = 0; li < lines.length; li += 1) {
      var l = lines[li];
      var acc = [0];
      for (var i = 1; i < l.length; i += 1) {
        acc.push((acc[(i - 1)] + Math.hypot((l[i][0] - l[(i - 1)][0]), (l[i][1] - l[(i - 1)][1]))));
      }
      for (var a = 0; a < l.length; a += 1) {
        for (var b = a + 2; b < l.length; b += 1) {
          if (((acc[b] - acc[a]) > (sw * 2.5)) && (Math.hypot((l[a][0] - l[b][0]), (l[a][1] - l[b][1])) < (sw * 0.95))) {
            return true;
          }
        }
      }
    }
    return false;
  }
  function strokeUnion(lines, r) {
    let x1, y1, x2, y2, step, pad, ox, oy, nx, ny, F, V, pts, adj, cross, link, seen, loops;
    x1 = 1e9;
    y1 = 1e9;
    x2 = -1e9;
    y2 = -1e9;
    function each_l_2(l) {
      function each_p(p) {
        x1 = Math.min(x1, p[0]);
        y1 = Math.min(y1, p[1]);
        x2 = Math.max(x2, p[0]);
        y2 = Math.max(y2, p[1]);
      }
      l.forEach(each_p);
    }
    lines.forEach(each_l_2);
    step = Math.max(0.3, (((Math.max((x2 - x1), (y2 - y1)) + (2 * r))) / 1300));
    pad = r + (step * 3);
    ox = x1 - pad;
    oy = y1 - pad;
    nx = Math.ceil(((((x2 - x1) + (2 * pad))) / step)) + 1;
    ny = Math.ceil(((((y2 - y1) + (2 * pad))) / step)) + 1;
    if ((nx * ny) > 2200000) {
      return null;
    }
    F = new Float32Array((nx * ny)).fill((r * 4));
    function each_l_3(l) {
      for (var i = 0; (i + 1) < l.length; i += 1) {
        var a = l[i];
        var b = l[(i + 1)];
        var dx = b[0] - a[0];
        var dy = b[1] - a[1];
        var l2 = (dx * dx) + (dy * dy);
        var reach = r + (step * 2);
        var i0 = Math.max(0, Math.floor(((((Math.min(a[0], b[0]) - reach) - ox)) / step)));
        var i1 = Math.min((nx - 1), Math.ceil(((((Math.max(a[0], b[0]) + reach) - ox)) / step)));
        var j0 = Math.max(0, Math.floor(((((Math.min(a[1], b[1]) - reach) - oy)) / step)));
        var j1 = Math.min((ny - 1), Math.ceil(((((Math.max(a[1], b[1]) + reach) - oy)) / step)));
        for (var j = j0; j <= j1; j += 1) {
          for (var k = i0; k <= i1; k += 1) {
            var px = ox + (k * step);
            var py = oy + (j * step);
            var t = l2 ? Math.max(0, Math.min(1, ((((((px - a[0])) * dx) + (((py - a[1])) * dy))) / l2))) : 0;
            var d = Math.hypot(((px - a[0]) - (dx * t)), ((py - a[1]) - (dy * t)));
            if (d < F[((j * nx) + k)]) {
              F[((j * nx) + k)] = d;
            }
          }
        }
      }
    }
    lines.forEach(each_l_3);
    function fn_i(i, j) {
      return F[((j * nx) + i)] - r;
    }
    V = fn_i;
    pts = {};
    adj = {};
    function fn_kind(kind, i, j) {
      let key, i2, j2, va, vb, t;
      key = ((kind + i) + ",") + j;
      if (pts[key]) {
        return key;
      }
      i2 = (kind === "h") ? (i + 1) : i;
      j2 = (kind === "h") ? j : (j + 1);
      va = V(i, j);
      vb = V(i2, j2);
      t = va / ((va - vb));
      pts[key] = [(ox + (((i + (((i2 - i)) * t))) * step)), (oy + (((j + (((j2 - j)) * t))) * step))];
      return key;
    }
    cross = fn_kind;
    function fn_a_7(a, b) {
      (adj[a] = adj[a] || []).push(b);
      (adj[b] = adj[b] || []).push(a);
    }
    link = fn_a_7;
    for (var j = 0; (j + 1) < ny; j += 1) {
      for (var i = 0; (i + 1) < nx; i += 1) {
        var tl = V(i, j);
        var tr = V((i + 1), j);
        var br = V((i + 1), (j + 1));
        var bl = V(i, (j + 1));
        var ins = [(tl < 0), (tr < 0), (br < 0), (bl < 0)];
        if (((ins[0] === ins[1]) && (ins[1] === ins[2])) && (ins[2] === ins[3])) {
          continue;
        }
        var e = [];
        if (ins[0] !== ins[1]) {
          e.push(["t", cross("h", i, j)]);
        }
        if (ins[1] !== ins[2]) {
          e.push(["r", cross("v", (i + 1), j)]);
        }
        if (ins[3] !== ins[2]) {
          e.push(["b", cross("h", i, (j + 1))]);
        }
        if (ins[0] !== ins[3]) {
          e.push(["l", cross("v", i, j)]);
        }
        if (e.length === 2) {
          link(e[0][1], e[1][1]);
        } else if (e.length === 4) {
          var mid = (((((tl + tr) + br) + bl)) / 4) < 0;
          var T = e[0][1];
          var R = e[1][1];
          var B = e[2][1];
          var L = e[3][1];
          if (mid === ins[0]) {
            link(T, L);
            link(R, B);
          } else {
            link(T, R);
            link(L, B);
          }
        }
      }
    }
    seen = {};
    loops = [];
    function each_k0(k0) {
      let loop, cur, prev, guard;
      if (seen[k0]) {
        return;
      }
      loop = [];
      cur = k0;
      prev = null;
      guard = 0;
      while ((cur && (!seen[cur])) && (((guard++)) < 400000)) {
        seen[cur] = 1;
        loop.push(pts[cur]);
        var nb = adj[cur];
        var nx2 = null;
        for (var q = 0; q < nb.length; q += 1) {
          if ((nb[q] !== prev) && (!seen[nb[q]])) {
            nx2 = nb[q];
            break;
          }
        }
        prev = cur;
        cur = nx2;
      }
      if (loop.length > 3) {
        loops.push(rdp(loop, Math.max(0.12, (step * 0.45))));
      }
    }
    Object.keys(adj).forEach(each_k0);
    function keep_lp(lp) {
      return lp.length > 2;
    }
    return loops.filter(keep_lp);
  }
  function rdp(loop, tol) {
    let n, far, fd, A, B;
    n = loop.length;
    far = 0;
    fd = -1;
    for (var i = 1; i < n; i += 1) {
      var d = Math.hypot((loop[i][0] - loop[0][0]), (loop[i][1] - loop[0][1]));
      if (d > fd) {
        fd = d;
        far = i;
      }
    }
    function fn_a_8(a, b) {
      let seg, keep, st;
      seg = [];
      for (var i = a; i <= b; i += 1) {
        seg.push(loop[(i % n)]);
      }
      keep = Array(seg.length).fill(false);
      keep[0] = keep[(seg.length - 1)] = true;
      st = [[0, (seg.length - 1)]];
      while (st.length) {
        var q = st.pop();
        var s = q[0];
        var e = q[1];
        var mx = 0;
        var mi = -1;
        for (var k = s + 1; k < e; k += 1) {
          var d2 = segD(seg[k], seg[s], seg[e]);
          if (d2 > mx) {
            mx = d2;
            mi = k;
          }
        }
        if ((mi >= 0) && (mx > tol)) {
          keep[mi] = true;
          st.push([s, mi], [mi, e]);
        }
      }
      function keep_2(_, k) {
        return keep[k];
      }
      return seg.filter(keep_2);
    }
    var part = fn_a_8;
    A = part(0, far);
    B = part(far, n);
    return A.slice(0, (-1)).concat(B.slice(0, (-1)));
  }
  function segD(p, a, b) {
    let dx, dy, l2, t;
    dx = b[0] - a[0];
    dy = b[1] - a[1];
    l2 = (dx * dx) + (dy * dy);
    if (!l2) {
      return Math.hypot((p[0] - a[0]), (p[1] - a[1]));
    }
    t = Math.max(0, Math.min(1, ((((((p[0] - a[0])) * dx) + (((p[1] - a[1])) * dy))) / l2)));
    return Math.hypot(((p[0] - a[0]) - (dx * t)), ((p[1] - a[1]) - (dy * t)));
  }
  function strokeLoopsAt(e, c, tol) {
    let lines, r, loops, take, total;
    lines = [];
    function map_pn_2(pn) {
      return Object.assign(clone(c), {shape: "path", pn: pn, open: false});
    }
    function each_t_3(t) {
      let f, pts;
      f = flat(t);
      pts = tol ? thin(f.pts, tol) : f.pts.slice();
      if (f.closed && (pts.length > 2)) {
        pts = pts.concat([pts[0]]);
      }
      if (pts.length < 2) {
        return;
      }
      function each_l_4(l) {
        lines.push(l);
      }
      (((e.dash && PL.dashArr) ? dashed(pts, PL.dashArr(e)) : [pts])).forEach(each_l_4);
    }
    ((((c.shape === "compound") && c.subs) ? c.subs.map(map_pn_2) : [c])).forEach(each_t_3);
    function fn_paths(paths) {
      function each_l_5(l) {
        function map_q(q) {
          return [q.X, q.Y];
        }
        loops.push(l.map(map_q));
      }
      paths.forEach(each_l_5);
    }
    r = e.sw / 2;
    loops = [];
    take = fn_paths;
    function reduce_n_2(n, l) {
      return n + l.length;
    }
    total = lines.reduce(reduce_n_2, 0);
    if (total > 6000) {
      return false;
    }
    function each_l_6(l) {
      let shut;
      shut = (l.length > 3) && (Math.hypot((l[0][0] - l[(l.length - 1)][0]), (l[0][1] - l[(l.length - 1)][1])) < 1e-6);
      if (shut) {
        var whole = window.PallyOffset._points(l, false, r, "round", true);
        if (whole && whole.length) {
          take(whole);
        } else {
          var ring = l.slice(0, (-1));
          take(window.PallyOffset._points(ring, true, r, "round", true));
          take(window.PallyOffset._points(ring, true, (-r), "round", true));
        }
      } else {
        take(window.PallyOffset._points(l, false, r, "round", true));
      }
    }
    lines.forEach(each_l_6);
    return loops.length ? loops : null;
  }
  function sample(segs) {
    let pts, src;
    pts = [];
    src = [];
    function each_g(g) {
      let steps;
      steps = 1;
      if (g[1]) {
        steps = Math.max(12, Math.min(500, Math.ceil(((((len(sub(g[1], g[0])) + len(sub(g[2], g[1]))) + len(sub(g[3], g[2])))) / 3))));
      }
      for (var k = 0; k < steps; k += 1) {
        pts.push((k ? bez(g, (k / steps)) : g[0]));
        src.push({c: g, a: (k / steps), b: (((k + 1)) / steps)});
      }
    }
    segs.forEach(each_g);
    pts.src = src;
    return pts;
  }
  function exact(t) {
    let N, n, out;
    N = window.PallyOffset._nodes(t);
    n = N.length;
    out = [];
    for (var i = 0; i < ((t.open ? (n - 1) : n)); i += 1) {
      var a = N[i];
      var b = N[(((i + 1)) % n)];
      var p = [a.x, a.y];
      var q = [b.x, b.y];
      if ((((!a.ox) && (!a.oy)) && (!b.ix)) && (!b.iy)) {
        if (len(sub(q, p)) > 1e-6) {
          out.push([p, null, null, q]);
        }
      } else {
        out.push([p, [(a.x + a.ox), (a.y + a.oy)], [(b.x - b.ix), (b.y - b.iy)], q]);
      }
    }
    if (out.length && (len(sub(out[0][0], out[(out.length - 1)][3])) > 1e-6)) {
      out.push([out[(out.length - 1)][3], null, null, out[0][0]]);
    }
    return out;
  }
  function loopsOf(e) {
    let c, one;
    if (strokeOnly(e)) {
      var l = strokeLoops(e);
      function map_lp(lp) {
        return sample(curves(lp));
      }
      return l && l.map(map_lp);
    }
    c = clone(e);
    if ((c.shape === "compound") && c.subs) {
      function map_pn_3(pn) {
        return sample(exact(Object.assign(clone(c), {shape: "path", pn: pn, open: false})));
      }
      function keep_l(l) {
        return l.length > 2;
      }
      var parts = c.subs.map(map_pn_3).filter(keep_l);
      if (c.nz && (parts.length > 1)) {
        try {
          var un = run("add", [parts]);
          if (un.length) {
            function map_lp_2(lp) {
              return sample(lp);
            }
            return un.map(map_lp_2);
          }
        } catch (__e1) {
          {
            const err = __e1;
          }
        }
      }
      return parts;
    }
    if (((c.type !== "shape") || (!window.PallyNode)) || (!PallyNode.toPath(c))) {
      return null;
    }
    one = sample(exact(c));
    return (one.length > 2) ? [one] : null;
  }
  function inside(loops, x, y) {
    let c;
    c = 0;
    function each_p_2(p) {
      let n;
      n = p.length;
      for (var i = 0, j = n - 1; i < n; j = (i++)) {
        var a = p[i];
        var b = p[j];
        if ((((a[1] > y)) !== ((b[1] > y))) && (x < (((((b[0] - a[0])) * ((y - a[1]))) / ((b[1] - a[1]))) + a[0]))) {
          c += 1;
        }
      }
    }
    loops.forEach(each_p_2);
    return (c & 1) === 1;
  }
  function inter(a, b, c, d) {
    let rx, ry, sx, sy, den, qx, qy, t, u;
    rx = b[0] - a[0];
    ry = b[1] - a[1];
    sx = d[0] - c[0];
    sy = d[1] - c[1];
    den = (rx * sy) - (ry * sx);
    if (Math.abs(den) < 1e-12) {
      return null;
    }
    qx = c[0] - a[0];
    qy = c[1] - a[1];
    t = (((qx * sy) - (qy * sx))) / den;
    u = (((qx * ry) - (qy * rx))) / den;
    if ((((t < 0) || (t > 1)) || (u < 0)) || (u > 1)) {
      return null;
    }
    return [t, u];
  }
  function segPoint(p, a, b) {
    let dx, dy, l2, t, qx, qy;
    dx = b[0] - a[0];
    dy = b[1] - a[1];
    l2 = (dx * dx) + (dy * dy);
    if (!l2) {
      return null;
    }
    t = (((((p[0] - a[0])) * dx) + (((p[1] - a[1])) * dy))) / l2;
    if ((t <= 1e-9) || (t >= (1 - 1e-9))) {
      return null;
    }
    qx = (a[0] + (dx * t)) - p[0];
    qy = (a[1] + (dy * t)) - p[1];
    return (((qx * qx) + (qy * qy)) <= (TOL * TOL)) ? t : null;
  }
  function run(op, operands) {
    let pts, grid, L, E, bb, N, f, out, seen, loops, all;
    pts = [];
    grid = {};
    function ident(q) {
      let cx, cy, k;
      cx = Math.floor((q[0] / TOL));
      cy = Math.floor((q[1] / TOL));
      for (var gx = -1; gx <= 1; gx += 1) {
        for (var gy = -1; gy <= 1; gy += 1) {
          var l = grid[(((cx + gx) + ",") + ((cy + gy)))];
          if (l) {
            for (var i = 0; i < l.length; i += 1) {
              var p = pts[l[i]];
              if (Math.hypot((p[0] - q[0]), (p[1] - q[1])) <= TOL) {
                return l[i];
              }
            }
          }
        }
      }
      pts.push(q);
      k = (cx + ",") + cy;
      (grid[k] = grid[k] || []).push((pts.length - 1));
      return pts.length - 1;
    }
    L = [];
    function each_loops(loops, oi) {
      function each_lp(lp) {
        L.push({o: oi, ids: lp.map(ident), src: lp.src});
      }
      loops.forEach(each_lp);
    }
    operands.forEach(each_loops);
    E = [];
    function each_lp_2(lp, li) {
      function each_id(id, i) {
        let to;
        to = lp.ids[(((i + 1)) % lp.ids.length)];
        if (to !== id) {
          E.push({l: li, a: id, b: to, s: lp.src[i], cut: []});
        }
      }
      lp.ids.forEach(each_id);
    }
    L.forEach(each_lp_2);
    function map_e(e) {
      let p, q;
      p = pts[e.a];
      q = pts[e.b];
      return [(Math.min(p[0], q[0]) - TOL), (Math.min(p[1], q[1]) - TOL), (Math.max(p[0], q[0]) + TOL), (Math.max(p[1], q[1]) + TOL)];
    }
    bb = E.map(map_e);
    for (var i = 0; i < E.length; i += 1) {
      for (var j = i + 1; j < E.length; j += 1) {
        var A = bb[i];
        var B = bb[j];
        if ((((A[2] < B[0]) || (B[2] < A[0])) || (A[3] < B[1])) || (B[3] < A[1])) {
          continue;
        }
        if (((((E[i].l === E[j].l) && (E[i].a !== E[j].a)) && (E[i].b !== E[j].b)) && (E[i].a !== E[j].b)) && (E[i].b !== E[j].a)) {
        }
        var a = pts[E[i].a];
        var b = pts[E[i].b];
        var c = pts[E[j].a];
        var d = pts[E[j].b];
        var h = inter(a, b, c, d);
        if ((((h && (h[0] > 1e-9)) && (h[0] < (1 - 1e-9))) && (h[1] > 1e-9)) && (h[1] < (1 - 1e-9))) {
          var id = ident([(a[0] + (((b[0] - a[0])) * h[0])), (a[1] + (((b[1] - a[1])) * h[0]))]);
          E[i].cut.push([h[0], id]);
          E[j].cut.push([h[1], id]);
        }
        var t1 = segPoint(c, a, b);
        if (t1 != null) {
          E[i].cut.push([t1, E[j].a]);
        }
        var t2 = segPoint(d, a, b);
        if (t2 != null) {
          E[i].cut.push([t2, E[j].b]);
        }
        var t3 = segPoint(a, c, d);
        if (t3 != null) {
          E[j].cut.push([t3, E[i].a]);
        }
        var t4 = segPoint(b, c, d);
        if (t4 != null) {
          E[j].cut.push([t4, E[i].b]);
        }
      }
    }
    function fn_x(x, y) {
      let fl, any;
      function map_lp_3(lp) {
        return inside(lp, x, y);
      }
      fl = operands.map(map_lp_3);
      any = fl.some(Boolean);
      if (op === "add") {
        return any;
      }
      if (op === "intersect") {
        return fl.every(Boolean);
      }
      if (op === "subtract") {
        return fl[0] && (!fl.slice(1).some(Boolean));
      }
      return (fl.filter(Boolean).length % 2) === 1;
    }
    N = operands.length;
    f = fn_x;
    out = {};
    seen = {};
    function each_e(e) {
      let seq;
      function compare_p(p, q) {
        return p[0] - q[0];
      }
      seq = [[0, e.a]].concat(e.cut.sort(compare_p)).concat([[1, e.b]]);
      for (var k = 0; (k + 1) < seq.length; k += 1) {
        var a = seq[k][1];
        var b = seq[(k + 1)][1];
        if (a === b) {
          continue;
        }
        var p = pts[a];
        var q = pts[b];
        var dx = q[0] - p[0];
        var dy = q[1] - p[1];
        var len = Math.hypot(dx, dy);
        if (len < 1e-9) {
          continue;
        }
        var mx = ((p[0] + q[0])) / 2;
        var my = ((p[1] + q[1])) / 2;
        var nx = (dy / len) * EPS;
        var ny = ((-dx) / len) * EPS;
        var L1 = f((mx + nx), (my + ny));
        var L2 = f((mx - nx), (my - ny));
        if (L1 === L2) {
          continue;
        }
        var from_ = L1 ? a : b;
        var to = L1 ? b : a;
        var key = (from_ + ">") + to;
        if (seen[key]) {
          continue;
        }
        seen[key] = 1;
        var g = e.s;
        var ta = g.a + (((g.b - g.a)) * seq[k][0]);
        var tb = g.a + (((g.b - g.a)) * seq[(k + 1)][0]);
        (out[from_] = out[from_] || []).push({a: from_, b: to, used: false, c: g.c, t0: (L1 ? ta : tb), t1: (L1 ? tb : ta)});
      }
    }
    E.forEach(each_e);
    loops = [];
    all = [];
    function each_k_2(k) {
      function each_s(s) {
        all.push(s);
      }
      out[k].forEach(each_s);
    }
    Object.keys(out).forEach(each_k_2);
    function each_s0(s0) {
      let chain, cur, guard, ok;
      if (s0.used) {
        return;
      }
      chain = [];
      cur = s0;
      guard = 0;
      ok = false;
      while ((cur && (!cur.used)) && (((guard++)) < 200000)) {
        cur.used = true;
        chain.push(cur);
        if (cur.b === s0.a) {
          ok = true;
          break;
        }
        function keep_q(q) {
          return !q.used;
        }
        var cand = ((out[cur.b] || [])).filter(keep_q);
        if (!cand.length) {
          break;
        }
        if (cand.length > 1) {
          var ix = pts[cur.b][0] - pts[cur.a][0];
          var iy = pts[cur.b][1] - pts[cur.a][1];
          var best = -1e18;
          var pick = cand[0];
          function each_q(q) {
            let ox, oy;
            ox = pts[q.b][0] - pts[q.a][0];
            oy = pts[q.b][1] - pts[q.a][1];
            var c = (((ix * oy) - (iy * ox))) / (((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1));
            if (c > best) {
              best = c;
              pick = q;
            }
          }
          cand.forEach(each_q);
          cur = pick;
        } else {
          cur = cand[0];
        }
      }
      if (ok && (chain.length >= 2)) {
        loops.push(rebuild(chain, pts));
      }
    }
    all.forEach(each_s0);
    function keep_l_2(l) {
      return l.length > 1;
    }
    return loops.filter(keep_l_2);
  }
  function nearest(c, p, t) {
    for (var i = 0; i < 8; i += 1) {
      var w = 1 - t;
      var q = sub(bez(c, t), p);
      var d1 = add(add(mul(sub(c[1], c[0]), ((3 * w) * w)), mul(sub(c[2], c[1]), ((6 * w) * t))), mul(sub(c[3], c[2]), ((3 * t) * t)));
      var d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), (6 * w)), mul(add(sub(c[3], mul(c[2], 2)), c[1]), (6 * t)));
      var den = dot(d1, d1) + dot(q, d2);
      if (!den) {
        break;
      }
      t = Math.max(0, Math.min(1, (t - (dot(q, d1) / den))));
    }
    return t;
  }
  function part(c, a, b) {
    let mix, cut, lo, hi, g;
    function fn_p(p, q, t) {
      return [(p[0] + (((q[0] - p[0])) * t)), (p[1] + (((q[1] - p[1])) * t))];
    }
    mix = fn_p;
    function fn_g(g, t) {
      let p, q, r, pq, qr, m;
      p = mix(g[0], g[1], t);
      q = mix(g[1], g[2], t);
      r = mix(g[2], g[3], t);
      pq = mix(p, q, t);
      qr = mix(q, r, t);
      m = mix(pq, qr, t);
      return [[g[0], p, pq, m], [m, qr, r, g[3]]];
    }
    cut = fn_g;
    lo = Math.min(a, b);
    hi = Math.max(a, b);
    g = (lo > 0) ? cut(c, lo)[1] : c;
    if (hi < 1) {
      g = cut(g, ((lo < 1) ? (((hi - lo)) / ((1 - lo))) : 0))[0];
    }
    return (a <= b) ? g : [g[3], g[2], g[1], g[0]];
  }
  function rebuild(chain, pts) {
    let runs, f, l, segs;
    runs = [];
    function each_s_2(s) {
      let r;
      r = runs[(runs.length - 1)];
      if (((r && (r.c === s.c)) && (((s.t1 > s.t0)) === ((r.t1 > r.t0)))) && (Math.abs((s.t0 - r.t1)) < 0.05)) {
        r.t1 = s.t1;
        r.b = s.b;
      } else {
        runs.push({c: s.c, t0: s.t0, t1: s.t1, a: s.a, b: s.b});
      }
    }
    chain.forEach(each_s_2);
    f = runs[0];
    l = runs[(runs.length - 1)];
    if ((((runs.length > 1) && (l.c === f.c)) && (((l.t1 > l.t0)) === ((f.t1 > f.t0)))) && (Math.abs((f.t0 - l.t1)) < 0.05)) {
      f.t0 = l.t0;
      f.a = l.a;
      runs.pop();
    }
    segs = [];
    function each_r(r) {
      let p, q, d0, d1;
      p = pts[r.a];
      q = pts[r.b];
      if (!r.c[1]) {
        segs.push([p, null, null, q]);
        return;
      }
      var g = part(r.c, nearest(r.c, p, r.t0), nearest(r.c, q, r.t1));
      d0 = sub(p, g[0]);
      d1 = sub(q, g[3]);
      segs.push([p, add(g[1], d0), add(g[2], d1), q]);
    }
    runs.forEach(each_r);
    for (var i = 0; (i < segs.length) && (segs.length > 2); i += 1) {
      var g = segs[i];
      var nx = segs[(((i + 1)) % segs.length)];
      if ((len(sub(g[3], g[0])) < 0.15) && (((!g[1]) || ((len(sub(g[1], g[0])) + len(sub(g[2], g[3]))) < 0.3)))) {
        var before = segs[((((i - 1) + segs.length)) % segs.length)];
        before[3] = g[3];
        segs.splice(i, 1);
        i -= 1;
        continue;
      }
      if ((!g[1]) && (!nx[1])) {
        var u = sub(g[3], g[0]);
        var v = sub(nx[3], nx[0]);
        if ((dot(u, v) > 0) && ((Math.abs(((u[0] * v[1]) - (u[1] * v[0]))) / ((len(add(u, v)) || 1))) < 0.01)) {
          segs[i] = [g[0], null, null, nx[3]];
          segs.splice((((i + 1)) % segs.length), 1);
          i -= ((i + 1) > segs.length) ? 2 : 1;
        }
      }
    }
    return segs;
  }
  function area(p) {
    let a, n;
    a = 0;
    n = p.length;
    for (var i = 0; i < n; i += 1) {
      var q = p[(((i + 1)) % n)];
      a += (p[i][0] * q[1]) - (q[0] * p[i][1]);
    }
    return a / 2;
  }
  function write(e, loops, opens) {
    opens = opens || [];
    let x1, y1, x2, y2, w, h, mk;
    x1 = 1e9;
    y1 = 1e9;
    x2 = -1e9;
    y2 = -1e9;
    function each_l_7(l) {
      function each_g_2(g) {
        function each_p_3(p) {
          x1 = Math.min(x1, p[0]);
          y1 = Math.min(y1, p[1]);
          x2 = Math.max(x2, p[0]);
          y2 = Math.max(y2, p[1]);
        }
        bounds(g).forEach(each_p_3);
      }
      l.forEach(each_g_2);
    }
    loops.forEach(each_l_7);
    opens.forEach(each_l_7);
    function fn_l(l) {
      return toPn(l, x1, y1, w, h);
    }
    w = Math.max(1, (x2 - x1));
    h = Math.max(1, (y2 - y1));
    mk = fn_l;
    e.x = x1;
    e.y = y1;
    e.w = w;
    e.h = h;
    e.rot = 0;
    e.flipX = false;
    e.flipY = false;
    e.open = false;
    e.radius = 0;
    delete e.sopen;
    if ((loops.length + opens.length) === 1) {
      e.shape = "path";
      if (opens.length) { e.pn = toPnOpen(opens[0], x1, y1, w, h); e.open = true; } else { e.pn = mk(loops[0]); }
      delete e.subs;
    } else {
      e.shape = "compound";
      e.subs = loops.map(mk).concat(opens.map(function (s) { return toPnOpen(s, x1, y1, w, h); }));
      if (opens.length) { e.sopen = loops.map(function () { return false; }).concat(opens.map(function () { return true; })); }
      delete e.pn;
    }
  }
  function reversePn(pn) {
    let o;
    o = [];
    for (var i = pn.length - 1; i >= 0; i -= 1) {
      var n = pn[i];
      o.push([n[0], n[1], (-((n[4] || 0))), (-((n[5] || 0))), (-((n[2] || 0))), (-((n[3] || 0)))]);
    }
    return o;
  }
  function orientSubs(subs, w, h) {
    let polys;
    function map_pn_4(pn) {
      function map_n(n) {
        return [(n[0] * w), (n[1] * h)];
      }
      return pn.map(map_n);
    }
    polys = subs.map(map_pn_4);
    function map_pn_5(pn, i) {
      let depth, q, a, pl2, want;
      depth = 0;
      q = polys[i][0];
      function each_pl(pl, j) {
        if ((j !== i) && inside([pl], q[0], q[1])) {
          depth += 1;
        }
      }
      polys.forEach(each_pl);
      a = 0;
      pl2 = polys[i];
      for (var k = 0; k < pl2.length; k += 1) {
        var b = pl2[(((k + 1)) % pl2.length)];
        a += (pl2[k][0] * b[1]) - (b[0] * pl2[k][1]);
      }
      want = (depth % 2) ? (-1) : 1;
      return (a && ((((a > 0) ? 1 : (-1))) !== want)) ? reversePn(pn) : pn;
    }
    return subs.map(map_pn_5);
  }
  function d_2(w, h, r, e) {
    let subs;
    subs = (e && e.subs) || [];
    if (e && e.nz) {
      function map_pn_6(pn, i) {
        return PL.pathD(pn, !(e.sopen && e.sopen[i]), w, h);
      }
      return subs.map(map_pn_6).join("");
    }
    function map_pn_7(pn) {
      return PL.pathD(pn, true, w, h);
    }
    return orientSubs(subs, w, h).map(map_pn_7).join("");
  }
  PL.SHAPES.compound = {name: "Combined path", evenodd: true, d: d_2};
  function exactLoops(e) {
    let c, one;
    c = clone(e);
    if ((c.type !== "shape") || c.open) {
      return null;
    }
    if ((c.shape === "compound") && c.subs) {
      function map_pn_8(pn) {
        return exact(Object.assign(clone(c), {shape: "path", pn: pn, open: false}));
      }
      function keep_l_3(l) {
        return l.length > 1;
      }
      return c.subs.map(map_pn_8).filter(keep_l_3);
    }
    if (window.PallyNode && PallyNode.toPath(c)) {
      one = exact(c);
      return (one.length > 1) ? [one] : null;
    }
    return outlineLoops(e);
  }
  function outlineLoops(e) {
    let sh, d, r, c, s, fx, fy, cx, cy, loops, el, total, n, pts, q, x, y, segs;
    sh = PL.SHAPES[e.shape];
    if ((!sh) || (e.type !== "shape")) {
      return null;
    }
    d = String((sh.d(e.w, e.h, e.radius, e) || ""));
    if ((!d) || (d.indexOf("m") >= 0)) {
      return null;
    }
    r = (((e.rot || 0)) * Math.PI) / 180;
    c = Math.cos(r);
    s = Math.sin(r);
    fx = e.flipX ? (-1) : 1;
    fy = e.flipY ? (-1) : 1;
    cx = e.x + (e.w / 2);
    cy = e.y + (e.h / 2);
    loops = [];
    for (let piece of d.split(/(?=M)/)) {
      if (!piece.trim()) {
        continue;
      }
      if (!/z\s*$/i.test(piece.trim())) {
        return null;
      }
      el = document.createElementNS("http://www.w3.org/2000/svg", "path");
      el.setAttribute("d", piece);
      total = el.getTotalLength();
      if (!(total > 0)) {
        continue;
      }
      n = Math.max(24, Math.min(400, Math.round((total / 3))));
      pts = [];
      for (let k = 0; k < n; k += 1) {
        q = el.getPointAtLength(((total * k) / n));
        x = ((q.x - (e.w / 2))) * fx;
        y = ((q.y - (e.h / 2))) * fy;
        pts.push([((cx + (x * c)) - (y * s)), ((cy + (x * s)) + (y * c))]);
      }
      segs = [];
      for (let k = 0; k < n; k += 1) {
        segs.push([pts[k], null, null, pts[(((k + 1)) % n)]]);
      }
      loops.push(segs);
    }
    return loops.length ? loops : null;
  }
  function turnArea(segs) {
    let a;
    a = 0;
    function each_g_3(g) {
      a += (g[0][0] * g[3][1]) - (g[3][0] * g[0][1]);
    }
    segs.forEach(each_g_3);
    return a / 2;
  }
  function flip(segs) {
    function map_g(g) {
      return [g[3], g[2], g[1], g[0]];
    }
    return segs.slice().reverse().map(map_g);
  }
  /* open lines keep their ends: the segments of an open path with no closing piece */
  function exactOpen(t) {
    let N, out;
    N = window.PallyOffset._nodes(t);
    out = [];
    for (var i = 0; i < N.length - 1; i += 1) {
      var a = N[i], b = N[i + 1], p = [a.x, a.y], q = [b.x, b.y];
      if ((((!a.ox) && (!a.oy)) && (!b.ix)) && (!b.iy)) {
        if (len(sub(q, p)) > 1e-6) { out.push([p, null, null, q]); }
      } else {
        out.push([p, [(a.x + a.ox), (a.y + a.oy)], [(b.x - b.ix), (b.y - b.iy)], q]);
      }
    }
    return out;
  }
  function toPnOpen(segs, x1, y1, w, h) {
    let o;
    o = segs.map(function (s, i) {
      let prev, out, inn;
      prev = i ? segs[i - 1] : null;
      out = s[1] ? sub(s[1], s[0]) : [0, 0];
      inn = (prev && prev[2]) ? sub(prev[3], prev[2]) : [0, 0];
      return [((s[0][0] - x1) / w), ((s[0][1] - y1) / h), (out[0] / w), (out[1] / h), (inn[0] / w), (inn[1] / h)];
    });
    let last = segs[segs.length - 1];
    o.push([((last[3][0] - x1) / w), ((last[3][1] - y1) / h), 0, 0, (last[2] ? (last[3][0] - last[2][0]) / w : 0), (last[2] ? (last[3][1] - last[2][1]) / h : 0)]);
    return o;
  }
  /* an open line as segments (or null when it is not an open line) */
  function openSegs(e) {
    let c;
    if ((e.type !== "shape") || !window.PallyOffset) { return null; }
    c = clone(e);
    if ((c.shape === "path") && c.pn) { /* already a path */ }
    else if (!(window.PallyNode && PallyNode.toPath(c))) { return null; }
    if (!c.open) { return null; }
    let s = exactOpen(c);
    return s.length ? s : null;
  }
  function combine(els) {
    let loops, opens, ne, base, lineEl;
    loops = [];
    opens = [];
    for (var i = 0; i < els.length; i += 1) {
      var e = els[i];
      if ((e.type === "shape") && (e.shape === "compound") && e.subs && e.sopen && e.sopen.some(Boolean)) {
        for (var k = 0; k < e.subs.length; k += 1) {
          var piece = Object.assign(clone(e), {shape: "path", pn: e.subs[k], open: !!e.sopen[k]});
          delete piece.subs;
          if (piece.open) { var os = openSegs(piece); if (!os) { return null; } opens.push(os); lineEl = lineEl || e; }
          else { var cl = exactLoops(piece); if (!cl) { return null; } cl.forEach(function (l) { loops.push(((turnArea(l) < 0) ? flip(l) : l)); }); }
        }
        continue;
      }
      var o1 = openSegs(e);
      if (o1) {
        opens.push(o1);
        lineEl = lineEl || e;
        continue;
      }
      var ls = exactLoops(e);
      if (!ls) { return null; }
      function each_l_8(l) {
        loops.push(((turnArea(l) < 0) ? flip(l) : l));
      }
      ls.forEach(each_l_8);
    }
    if ((loops.length + opens.length) < 2) {
      return null;
    }
    base = els[(els.length - 1)];
    ne = clone(base);
    ne.id = PL.uid();
    write(ne, loops, opens);
    ne.nz = true;
    if (opens.length && !((ne.stroke) && (ne.sw > 0)) && lineEl) {   // lines need an outline to be seen: borrow the first line's
      ne.stroke = lineEl.stroke || '#14161f';
      ne.sw = lineEl.sw > 0 ? lineEl.sw : 4;
      if (lineEl.dash) { ne.dash = lineEl.dash; }
    }
    return ne;
  }
  function divide(els) {
    let ops, cells, made;
    ops = els.map(loopsOf);
    function any_o(o) {
      return !o;
    }
    if (ops.some(any_o)) {
      return null;
    }
    function fn_segs(segs) {
      function map_lp_4(lp) {
        return sample(lp);
      }
      return segs.length ? {segs: segs, pts: segs.map(map_lp_4)} : null;
    }
    cells = [];
    made = fn_segs;
    function each_B(B, bi) {
      let next, R;
      next = [];
      function each_c(c) {
        let I, D;
        I = made(run("intersect", [c.pts, B]));
        D = made(run("subtract", [c.pts, B]));
        if (I) {
          next.push({segs: I.segs, pts: I.pts, el: els[bi]});
        }
        if (D) {
          next.push({segs: D.segs, pts: D.pts, el: c.el});
        }
      }
      cells.forEach(each_c);
      R = made(run("subtract", [B].concat(ops.slice(0, bi))));
      if (R) {
        next.push({segs: R.segs, pts: R.pts, el: els[bi]});
      }
      cells = next;
    }
    ops.forEach(each_B);
    function map_c(c) {
      let ne;
      ne = clone(c.el);
      ne.id = PL.uid();
      if (strokeOnly(c.el)) {
        ne.fill = ne.stroke;
        ne.sw = 0;
        delete ne.dash;
      }
      delete ne.nz;
      write(ne, c.segs);
      return ne;
    }
    return cells.map(map_c);
  }
  function outline_2(e) {
    let loops, ne;
    if ((!(((e.sw > 0) && e.stroke))) || (!window.PallyOffset)) {
      return null;
    }
    loops = strokeLoops(e);
    if (!loops) {
      return null;
    }
    loops = loops.map(curves);
    ne = clone(e);
    ne.id = PL.uid();
    ne.fill = e.stroke;
    ne.sw = 0;
    delete ne.dash;
    write(ne, loops);
    return ne;
  }
  function apply_2(op, els) {
    let ops, loops, ne;
    if (!window.PallyOffset) {
      return null;
    }
    if (op === "combine") {
      return combine(els);
    }
    if (op === "divide") {
      return divide(els);
    }
    if (op === "minusback") {
      els = [els[(els.length - 1)]].concat(els.slice(0, (-1)));
      op = "subtract";
    }
    ops = els.map(loopsOf);
    function any_o_2(o) {
      return !o;
    }
    if (ops.some(any_o_2)) {
      return null;
    }
    loops = run(op, ops);
    if (!loops.length) {
      return {empty: true};
    }
    ne = clone(els[0]);
    ne.id = PL.uid();
    if (strokeOnly(els[0])) {
      ne.fill = ne.stroke;
      ne.sw = 0;
      delete ne.dash;
    }
    write(ne, loops);
    return ne;
  }
  window.PallyBool = {combine: combine, divide: divide, run: run, loopsOf: loopsOf, strokeOnly: strokeOnly, nodes: nodes, _stroke: {lines: strokeLines, touches: touchesItself, union: strokeUnion}, outline: outline_2, apply: apply_2};
})();
