/* Pally Node editor: edit the nodes and curve handles of any shape. Drag nodes and handles, click a line to add a node, double-click a node to
   switch between corner and smooth, Delete removes nodes, Alt breaks a handle. Rectangles, circles, stars and the other built in shapes turn into
   editable paths the first time you edit them. Unlicense. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  var $ = function (id) { return document.getElementById(id); }, NS = 'http://www.w3.org/2000/svg';
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function scale() { var r = $('page').getBoundingClientRect(); return r.width / pg().w; }
  function toPage(e) { var r = $('page').getBoundingClientRect(), k = r.width / pg().w; return { x: (e.clientX - r.left) / k, y: (e.clientY - r.top) / k }; }
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }

  /* ---------- turn any shape into nodes ---------- */
  function arcToCubics(x1, y1, rx, ry, phiDeg, fa, fs, x2, y2) {
    if (!rx || !ry) return [[x1, y1, x2, y2, x2, y2]]; var phi = phiDeg * Math.PI / 180, c = Math.cos(phi), s = Math.sin(phi);
    var dx = (x1 - x2) / 2, dy = (y1 - y2) / 2, x1p = c * dx + s * dy, y1p = -s * dx + c * dy; rx = Math.abs(rx); ry = Math.abs(ry);
    var lam = x1p * x1p / (rx * rx) + y1p * y1p / (ry * ry); if (lam > 1) { var sl = Math.sqrt(lam); rx *= sl; ry *= sl; }
    var num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p, den = rx * rx * y1p * y1p + ry * ry * x1p * x1p, co = (fa === fs ? -1 : 1) * Math.sqrt(Math.max(0, num / den));
    var cxp = co * rx * y1p / ry, cyp = -co * ry * x1p / rx, cx = c * cxp - s * cyp + (x1 + x2) / 2, cy = s * cxp + c * cyp + (y1 + y2) / 2;
    var ang = function (ux, uy, vx, vy) { var a = Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy); return a; };
    var t1 = ang(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry), dt = ang((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry);
    if (!fs && dt > 0) dt -= 2 * Math.PI; else if (fs && dt < 0) dt += 2 * Math.PI;
    var n = Math.max(1, Math.ceil(Math.abs(dt) / (Math.PI / 2) - 1e-9)), out = [], d = dt / n, k = 4 / 3 * Math.tan(d / 4);
    for (var i = 0; i < n; i++) {
      var a1 = t1 + i * d, a2 = a1 + d, p = function (a) { return [cx + rx * Math.cos(a) * c - ry * Math.sin(a) * s, cy + rx * Math.cos(a) * s + ry * Math.sin(a) * c]; }, dv = function (a) { return [-rx * Math.sin(a) * c - ry * Math.cos(a) * s, -rx * Math.sin(a) * s + ry * Math.cos(a) * c]; };
      var P1 = p(a1), P2 = p(a2), D1 = dv(a1), D2 = dv(a2); out.push([P1[0] + k * D1[0], P1[1] + k * D1[1], P2[0] - k * D2[0], P2[1] - k * D2[1], P2[0], P2[1]]);
    }
    return out;
  }
  function parseD(d) {
    var tok = d.match(/[MLHVCSQTAZmlhvcsqtaz]|-?\d*\.?\d+(?:e[-+]?\d+)?/gi) || [], i = 0, cmd = '', cx = 0, cy = 0, sx = 0, sy = 0, nodes = [], closed = false, lastC = null, started = false;
    var num = function () { return parseFloat(tok[i++]); }, isNum = function () { return i < tok.length && !/^[A-Za-z]$/.test(tok[i]); };
    var addSeg = function (c1x, c1y, c2x, c2y, x, y, line) { var a = nodes[nodes.length - 1]; if (!line) { a.o = [c1x - a.x, c1y - a.y]; } nodes.push({ x: x, y: y, o: [0, 0], i: line ? [0, 0] : [x - c2x, y - c2y] }); cx = x; cy = y; };
    while (i < tok.length) {
      if (/^[A-Za-z]$/.test(tok[i])) cmd = tok[i++]; var rel = cmd === cmd.toLowerCase(), C = cmd.toUpperCase();
      if (C === 'Z') { closed = true; cx = sx; cy = sy; continue; }
      if (C === 'M') { if (started) return null; var x = num(), y = num(); if (rel) { x += cx; y += cy; } cx = sx = x; cy = sy = y; nodes.push({ x: x, y: y, o: [0, 0], i: [0, 0] }); started = true; cmd = rel ? 'l' : 'L'; continue; }
      if (C === 'L') { var x = num(), y = num(); if (rel) { x += cx; y += cy; } addSeg(0, 0, 0, 0, x, y, true); lastC = null; }
      else if (C === 'H') { var x = num(); if (rel) x += cx; addSeg(0, 0, 0, 0, x, cy, true); }
      else if (C === 'V') { var y = num(); if (rel) y += cy; addSeg(0, 0, 0, 0, cx, y, true); }
      else if (C === 'C') { var a = num(), b = num(), c = num(), dd = num(), x = num(), y = num(); if (rel) { a += cx; b += cy; c += cx; dd += cy; x += cx; y += cy; } addSeg(a, b, c, dd, x, y); lastC = [c, dd]; }
      else if (C === 'S') { var c = num(), dd = num(), x = num(), y = num(); if (rel) { c += cx; dd += cy; x += cx; y += cy; } var rx1 = lastC ? 2 * cx - lastC[0] : cx, ry1 = lastC ? 2 * cy - lastC[1] : cy; addSeg(rx1, ry1, c, dd, x, y); lastC = [c, dd]; }
      else if (C === 'Q') { var qx = num(), qy = num(), x = num(), y = num(); if (rel) { qx += cx; qy += cy; x += cx; y += cy; } addSeg(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy), x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), x, y); }
      else if (C === 'A') { var rx = num(), ry = num(), ph = num(), fa = num(), fs = num(), x = num(), y = num(); if (rel) { x += cx; y += cy; } arcToCubics(cx, cy, rx, ry, ph, fa, fs, x, y).forEach(function (q) { addSeg(q[0], q[1], q[2], q[3], q[4], q[5]); }); }
      else return null;
      if (!isNum() && i >= tok.length) break;
    }
    if (nodes.length < 2) return null;
    if (closed) { var f = nodes[0], l = nodes[nodes.length - 1]; if (nodes.length > 2 && Math.hypot(f.x - l.x, f.y - l.y) < 0.01) { f.i = l.i; nodes.pop(); } }
    return { nodes: nodes, closed: closed };
  }
  function toPath(e) {
    if (e.shape === 'compound' && e.subs) return true;   // shapes with holes (and combined paths) keep all their outlines: each one is edited as its own loop
    if (e.shape === 'path' && e.pn) return true; var sh = PL.SHAPES[e.shape]; if (!sh || e.type !== 'shape') return false;
    var d = sh.d(e.w, e.h, e.radius, e), r = parseD(d); if (!r) return false;
    e.pn = r.nodes.map(function (n) { var row = [n.x / e.w, n.y / e.h, n.o[0] / e.w, n.o[1] / e.h]; if (Math.abs(n.i[0] - n.o[0]) > 1e-6 || Math.abs(n.i[1] - n.o[1]) > 1e-6) { row.push(n.i[0] / e.w, n.i[1] / e.h); } return row; }); e.open = !r.closed; e.shape = 'path'; return true;
  }

  /* ---------- the element frame: rotation and flips ---------- */
  function frame(e) { var r = (e.rot || 0) * Math.PI / 180; return { cx: e.x + e.w / 2, cy: e.y + e.h / 2, c: Math.cos(r), s: Math.sin(r), fx: e.flipX ? -1 : 1, fy: e.flipY ? -1 : 1 }; }
  function l2p(F, x, y) { x *= F.fx; y *= F.fy; return [F.cx + x * F.c - y * F.s, F.cy + x * F.s + y * F.c]; }
  function v2p(F, x, y) { x *= F.fx; y *= F.fy; return [x * F.c - y * F.s, x * F.s + y * F.c]; }
  function p2l(F, px, py) { var dx = px - F.cx, dy = py - F.cy; return [(dx * F.c + dy * F.s) * F.fx, (-dx * F.s + dy * F.c) * F.fy]; }
  function p2v(F, vx, vy) { return [(vx * F.c + vy * F.s) * F.fx, (-vx * F.s + vy * F.c) * F.fy]; }

  var active = false, layer = null, svg = null, el = null, nodes = [], closed = false, sel = [], drag = null, guides = [], bar = null, hover = null, sticky = false;
  var subClosed = [];
  function isCmp() { return !!(el && el.shape === 'compound' && el.subs); }
  /* the outlines being edited: a plain path is one group; a shape with holes has one group per outline */
  function groups() {
    var out = [], i = 0; while (i < nodes.length) { var k = nodes[i].sub || 0, j = i; while (j < nodes.length && (nodes[j].sub || 0) === k) j++; out.push({ s: i, c: j - i, sub: k, closed: isCmp() ? subClosed[k] !== false : closed }); i = j; } return out;
  }
  function grpOf(i) { var g = groups(); for (var k = 0; k < g.length; k++) if (i >= g[k].s && i < g[k].s + g[k].c) return g[k]; return g[0]; }
  function nextI(i) { var g = grpOf(i); return i + 1 < g.s + g.c ? i + 1 : (g.closed ? g.s : -1); }
  function prevI(i) { var g = grpOf(i); return i > g.s ? i - 1 : (g.closed ? g.s + g.c - 1 : -1); }
  function curClosed() { return isCmp() ? (nodes.length ? grpOf(sel.length ? sel[0] : 0).closed : true) : closed; }
  function loadNodes() {
    var e = el, F = frame(e); closed = !e.open;
    if (isCmp()) {
      nodes = []; subClosed = []; closed = true;
      e.subs.forEach(function (pn, k) { subClosed[k] = !(e.sopen && e.sopen[k]); PL.pnPix(pn, e.w, e.h, null).forEach(function (n) { var p = l2p(F, n[0] - e.w / 2, n[1] - e.h / 2), o = v2p(F, n[2], n[3]), i = v2p(F, n[4], n[5]); nodes.push({ x: p[0], y: p[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1], sub: k }); }); });
      return;
    }
    var rs = {}; if (e.rest && e.rest.i) e.rest.i.forEach(function (k) { rs[k] = 1; });
    nodes = PL.pnPix(e.pn, e.w, e.h, e.rest).map(function (n, k) { var p = l2p(F, n[0] - e.w / 2, n[1] - e.h / 2), o = v2p(F, n[2], n[3]), i = v2p(F, n[4], n[5]); return { x: p[0], y: p[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1], rest: !!rs[k] }; });
  }
  function bezier(a, b, t) { var u = 1 - t, p0 = [a.x, a.y], p1 = [a.x + a.ox, a.y + a.oy], p2 = [b.x - b.ix, b.y - b.iy], p3 = [b.x, b.y]; return [u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0], u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1]]; }
  function segs() { var out = []; groups().forEach(function (g) { for (var i = g.s; i < g.s + g.c - (g.closed ? 0 : 1); i++) out.push([nodes[i], nodes[i + 1 < g.s + g.c ? i + 1 : g.s], i]); }); return out; }
  function writeBack() {
    var e = el, F = frame(e), L = nodes.map(function (n) { var q = p2l(F, n.x, n.y), o = p2v(F, n.ox, n.oy), i = p2v(F, n.ix, n.iy); return { x: q[0], y: q[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1], sub: n.sub || 0 }; });
    var grps = groups(), x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9, any = false;
    grps.forEach(function (g) { var sc = g.closed ? g.c : g.c - 1; if (sc < 1) { x1 = Math.min(x1, L[g.s].x); x2 = Math.max(x2, L[g.s].x); y1 = Math.min(y1, L[g.s].y); y2 = Math.max(y2, L[g.s].y); any = true; return; }
      for (var s = 0; s < sc; s++) { var a = L[g.s + s], b = L[g.s + (s + 1) % g.c]; for (var t = 0; t <= 1.0001; t += 1 / 24) { var u = 1 - t, px = u * u * u * a.x + 3 * u * u * t * (a.x + a.ox) + 3 * u * t * t * (b.x - b.ix) + t * t * t * b.x, py = u * u * u * a.y + 3 * u * u * t * (a.y + a.oy) + 3 * u * t * t * (b.y - b.iy) + t * t * t * b.y; x1 = Math.min(x1, px); y1 = Math.min(y1, py); x2 = Math.max(x2, px); y2 = Math.max(y2, py); any = true; } } });
    if (!any) { x1 = x2 = L[0].x; y1 = y2 = L[0].y; }
    var bw = Math.max(1, x2 - x1), bh = Math.max(1, y2 - y1), cl = l2p(F, (x1 + x2) / 2, (y1 + y2) / 2);
    var rowsOf = function (list) { return list.map(function (q) { var row = [(q.x - x1) / bw, (q.y - y1) / bh, q.ox / bw, q.oy / bh]; if (Math.abs(q.ix - q.ox) > 1e-6 || Math.abs(q.iy - q.oy) > 1e-6) row.push(q.ix / bw, q.iy / bh); return row; }); };
    if (isCmp()) {
      e.subs = grps.map(function (g) { return rowsOf(L.slice(g.s, g.s + g.c)); });
      var op = grps.map(function (g) { return !g.closed; }); if (op.some(Boolean)) e.sopen = op; else delete e.sopen;
      e.w = bw; e.h = bh; e.x = cl[0] - bw / 2; e.y = cl[1] - bh / 2; return;
    }
    e.pn = rowsOf(L);
    var ri = []; nodes.forEach(function (q, k) { if (q.rest) ri.push(k); }); if (ri.length) e.rest = { w: bw, h: bh, i: ri }; else delete e.rest;
    e.w = bw; e.h = bh; e.x = cl[0] - bw / 2; e.y = cl[1] - bh / 2; e.open = !closed;
    // after the box changed, the page positions are the same, so only the stored frame has to be refreshed
  }
  function dStr() { var d = ''; groups().forEach(function (g) { d += 'M' + nodes[g.s].x + ' ' + nodes[g.s].y; for (var i = g.s; i < g.s + g.c - (g.closed ? 0 : 1); i++) { var a = nodes[i], b = nodes[i + 1 < g.s + g.c ? i + 1 : g.s]; if (!a.ox && !a.oy && !b.ix && !b.iy) d += 'L' + b.x + ' ' + b.y; else d += 'C' + (a.x + a.ox) + ' ' + (a.y + a.oy) + ' ' + (b.x - b.ix) + ' ' + (b.y - b.iy) + ' ' + b.x + ' ' + b.y; } d += g.closed ? 'Z' : ''; }); return d; }

  /* ---------- drawing the editor ---------- */
  function draw() {
    if (!svg) return; var k = scale() || 1, c = 1 / k, h = '';
    if (!el) { svg.innerHTML = ''; return; }
    h += '<path d="' + dStr() + '" fill="none" stroke="#3b82f6" stroke-width="' + 1.5 * c + '"/>';
    guides.forEach(function (g) { h += g.v != null ? '<line x1="' + g.v + '" y1="-20000" x2="' + g.v + '" y2="40000" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>' : '<line x1="-20000" y1="' + g.h + '" x2="40000" y2="' + g.h + '" stroke="#ff2d78" stroke-width="' + c + '" stroke-dasharray="' + 5 * c + ' ' + 4 * c + '"/>'; });
    nodes.forEach(function (n, i) {
      var on = sel.indexOf(i) >= 0, near = on || (hover && hover.kind === 'node' && hover.i === i);
      if (on) { [[n.ox, n.oy], [-n.ix, -n.iy]].forEach(function (hv) { if (hv[0] || hv[1]) h += '<line x1="' + n.x + '" y1="' + n.y + '" x2="' + (n.x + hv[0]) + '" y2="' + (n.y + hv[1]) + '" stroke="#3b82f6" stroke-width="' + 1.4 * c + '"/><circle cx="' + (n.x + hv[0]) + '" cy="' + (n.y + hv[1]) + '" r="' + 4.5 * c + '" fill="#fff" stroke="#3b82f6" stroke-width="' + 1.6 * c + '"/>'; }); }
      var r = (near ? 5.5 : 4.5) * c, smooth = Math.abs(n.ox - n.ix) < 1e-6 && Math.abs(n.oy - n.iy) < 1e-6 && (n.ox || n.oy);
      h += (smooth ? '<circle cx="' + n.x + '" cy="' + n.y + '" r="' + r * 1.05 + '"' : '<rect x="' + (n.x - r) + '" y="' + (n.y - r) + '" width="' + r * 2 + '" height="' + r * 2 + '" rx="' + c + '"') + ' fill="' + (on ? '#ff8a1f' : '#fff') + '" stroke="' + (on ? '#c2570a' : '#ff8a1f') + '" stroke-width="' + 2 * c + '"/>';
      if (n.rest) h += '<circle cx="' + n.x + '" cy="' + n.y + '" r="' + r * 1.9 + '" fill="none" stroke="#22d3ee" stroke-width="' + 1.6 * c + '" stroke-dasharray="' + 3 * c + ' ' + 2.5 * c + '"/>';
    });
    if (hover && hover.kind === 'seg') h += '<circle cx="' + hover.x + '" cy="' + hover.y + '" r="' + 5 * c + '" fill="#3b82f6" opacity=".7"/><path d="M' + (hover.x - 3 * c) + ' ' + hover.y + 'H' + (hover.x + 3 * c) + 'M' + hover.x + ' ' + (hover.y - 3 * c) + 'V' + (hover.y + 3 * c) + '" stroke="#fff" stroke-width="' + 1.6 * c + '"/>';
    svg.innerHTML = h;
  }

  /* ---------- hit testing ---------- */
  function hit(pos) {
    var k = scale() || 1, tol = 9 / k;
    for (var i = 0; i < nodes.length; i++) { if (sel.indexOf(i) < 0) continue; var n = nodes[i]; if (Math.hypot(pos.x - (n.x + n.ox), pos.y - (n.y + n.oy)) < tol && (n.ox || n.oy)) return { kind: 'out', i: i }; if (Math.hypot(pos.x - (n.x - n.ix), pos.y - (n.y - n.iy)) < tol && (n.ix || n.iy)) return { kind: 'in', i: i }; }
    for (var j = nodes.length - 1; j >= 0; j--) if (Math.hypot(pos.x - nodes[j].x, pos.y - nodes[j].y) < tol) return { kind: 'node', i: j };
    var best = null, bd = tol; segs().forEach(function (s) { for (var t = 0; t <= 1.0001; t += 1 / 40) { var p = bezier(s[0], s[1], t), d = Math.hypot(p[0] - pos.x, p[1] - pos.y); if (d < bd) { bd = d; best = { kind: 'seg', seg: s[2], t: t, x: p[0], y: p[1] }; } } });
    return best;
  }
  function elementAt(pos) {
    var els = pg().els.slice().reverse();
    for (var i = 0; i < els.length; i++) { var e = els[i]; if (e.hidden || e.locked || e.type !== 'shape') continue; var F = frame(e), q = p2l(F, pos.x, pos.y); if (Math.abs(q[0]) <= e.w / 2 + 3 && Math.abs(q[1]) <= e.h / 2 + 3) return e; }
    return null;
  }

  /* ---------- changing nodes ---------- */
  function insertNode(segI, t) {
    var a = nodes[segI], b = nodes[nextI(segI)], mix = function (p, q) { return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]; };
    var P0 = [a.x, a.y], P1 = [a.x + a.ox, a.y + a.oy], P2 = [b.x - b.ix, b.y - b.iy], P3 = [b.x, b.y], P01 = mix(P0, P1), P12 = mix(P1, P2), P23 = mix(P2, P3), P012 = mix(P01, P12), P123 = mix(P12, P23), M = mix(P012, P123);
    var straight = !a.ox && !a.oy && !b.ix && !b.iy, m = { x: M[0], y: M[1], ox: straight ? 0 : P123[0] - M[0], oy: straight ? 0 : P123[1] - M[1], ix: straight ? 0 : M[0] - P012[0], iy: straight ? 0 : M[1] - P012[1] };
    if (!straight) { a.ox = P01[0] - a.x; a.oy = P01[1] - a.y; b.ix = b.x - P23[0]; b.iy = b.y - P23[1]; }
    m.sub = a.sub; nodes.splice(segI + 1, 0, m); return segI + 1;
  }
  function removeSel() { if (!sel.length) return; var bad = groups().some(function (g) { return g.c - sel.filter(function (i) { return i >= g.s && i < g.s + g.c; }).length < 2; }); if (bad) { X.toast && X.toast('Every outline needs at least two points!'); return; } nodes = nodes.filter(function (n, i) { return sel.indexOf(i) < 0; }); sel = []; flush(true); }
  function makeRest() { if (!sel.length) return; var all = sel.every(function (i) { return nodes[i].rest; }); sel.forEach(function (i) { nodes[i].rest = !all; }); flush(true); X.toast && X.toast(all ? 'Those points stretch with the shape again!' : 'Resting points! They keep their size and stay put near the edge when you resize!'); }
  function makeCorner() { sel.forEach(function (i) { var n = nodes[i]; n.ox = n.oy = n.ix = n.iy = 0; }); flush(true); }
  function makeSmooth() {
    sel.forEach(function (i) { var n = nodes[i], pi = prevI(i), ni = nextI(i); if (pi < 0 || ni < 0) { var o = pi < 0 ? nodes[ni] : nodes[pi]; if (!o) return; var dx = (o.x - n.x) / 3, dy = (o.y - n.y) / 3; if (pi < 0) { n.ox = dx; n.oy = dy; n.ix = dx; n.iy = dy; } else { n.ox = -dx; n.oy = -dy; n.ix = -dx; n.iy = -dy; } return; } var ex = (nodes[ni].x - nodes[pi].x) / 6, ey = (nodes[ni].y - nodes[pi].y) / 6; n.ox = n.ix = ex; n.oy = n.iy = ey; }); flush(true);
  }
  function toggleClose() { if (isCmp()) { var g = grpOf(sel.length ? sel[0] : 0); subClosed[g.sub] = !g.closed; } else closed = !closed; flush(true); }
  function flush(commit) { writeBack(); P.drawPage(); draw(); if (commit) { P.commit(); P.select([el.id]); updateBar(); } }

  /* ---------- the pointer ---------- */
  function snapNode(pos, e, skip) {
    guides = []; if (e.altKey) return pos; var k = scale() || 1, tol = 8 / k, p = pg(), xs = [0, p.w / 2, p.w], ys = [0, p.h / 2, p.h], x = pos.x, y = pos.y;
    nodes.forEach(function (n, i) { if (skip.indexOf(i) < 0) { xs.push(n.x); ys.push(n.y); } });
    p.els.forEach(function (o) { if (o === el || o.hidden || o.type === 'adjust') return; xs.push(o.x, o.x + o.w / 2, o.x + o.w); ys.push(o.y, o.y + o.h / 2, o.y + o.h); });
    /* a point of another shape wins: the node lands exactly on it */
    var bestPt = null; p.els.forEach(function (o) { if (o === el || o.hidden || o.type === 'adjust' || !PL.vertsOf) return; PL.vertsOf(o).forEach(function (q) { var d = Math.hypot(q[0] - pos.x, q[1] - pos.y); if (d < tol && (!bestPt || d < bestPt.d)) bestPt = { d: d, q: q }; }); });
    nodes.forEach(function (n, i) { if (skip.indexOf(i) < 0) { var d = Math.hypot(n.x - pos.x, n.y - pos.y); if (d < tol && (!bestPt || d < bestPt.d)) bestPt = { d: d, q: [n.x, n.y] }; } });
    if (bestPt) { guides.push({ v: bestPt.q[0] }, { h: bestPt.q[1] }); return { x: bestPt.q[0], y: bestPt.q[1] }; }
    var bx = null, by = null, dx = tol, dy = tol; xs.forEach(function (v) { var d = Math.abs(v - x); if (d < dx) { dx = d; bx = v; } }); ys.forEach(function (v) { var d = Math.abs(v - y); if (d < dy) { dy = d; by = v; } });
    if (bx != null) { x = bx; guides.push({ v: bx }); } if (by != null) { y = by; guides.push({ h: by }); } return { x: x, y: y };
  }
  function down(e) {
    if (e.button !== 0) return; e.preventDefault(); layer.setPointerCapture(e.pointerId); var pos = toPage(e), h = el ? hit(pos) : null;
    if (h && (h.kind === 'out' || h.kind === 'in')) { drag = { kind: h.kind, i: h.i, broke: e.altKey }; return; }
    if (h && h.kind === 'node') { if (e.shiftKey) { var at = sel.indexOf(h.i); if (at >= 0) sel.splice(at, 1); else sel.push(h.i); } else if (sel.indexOf(h.i) < 0) sel = [h.i]; drag = { kind: 'move', sx: pos.x, sy: pos.y, base: sel.map(function (i) { return [i, nodes[i].x, nodes[i].y]; }), moved: false }; updateBar(); draw(); return; }
    if (h && h.kind === 'seg') { var ni = insertNode(h.seg, h.t); sel = [ni]; flush(false); drag = { kind: 'move', sx: pos.x, sy: pos.y, base: [[ni, nodes[ni].x, nodes[ni].y]], moved: false, fresh: true }; updateBar(); return; }
    var o = elementAt(pos); if (o) { if (!toPath(o)) { X.toast && X.toast('That shape has holes. Use the Release button in the bar to split it into paths you can edit!'); return; } select(o); return; }
    sel = []; draw(); updateBar();
  }
  function move(e) {
    var pos = toPage(e);
    if (!drag) { var h = el ? hit(pos) : null; var nh = h && (h.kind === 'seg' || h.kind === 'node') ? h : null; if ((nh && !hover) || (!nh && hover) || (nh && hover && (nh.kind !== hover.kind || nh.i !== hover.i || nh.seg !== hover.seg || Math.abs(nh.t - hover.t) > 0.01))) { hover = nh; draw(); } return; }
    if (drag.kind === 'move') {
      var dx = pos.x - drag.sx, dy = pos.y - drag.sy; if (!drag.moved && Math.hypot(dx, dy) < 2 / (scale() || 1) && !drag.fresh) return; drag.moved = true;
      if (e.shiftKey) { if (Math.abs(dx) > Math.abs(dy)) dy = 0; else dx = 0; }
      if (drag.base.length === 1) { var b = drag.base[0], s = snapNode({ x: b[1] + dx, y: b[2] + dy }, e, [b[0]]); nodes[b[0]].x = s.x; nodes[b[0]].y = s.y; } else { guides = []; drag.base.forEach(function (b) { nodes[b[0]].x = b[1] + dx; nodes[b[0]].y = b[2] + dy; }); }
      flush(false); return;
    }
    var n = nodes[drag.i], vx = pos.x - n.x, vy = pos.y - n.y; if (drag.kind === 'in') { vx = -vx; vy = -vy; }
    if (e.shiftKey) { var an = Math.atan2(vy, vx), st = Math.PI / 4, ar = Math.round(an / st) * st, ln = Math.hypot(vx, vy); vx = Math.cos(ar) * ln; vy = Math.sin(ar) * ln; }
    else { var an2 = Math.atan2(vy, vx), ar2 = Math.round(an2 / (Math.PI / 4)) * (Math.PI / 4); if (Math.abs(an2 - ar2) < 0.05) { var l2 = Math.hypot(vx, vy); vx = Math.cos(ar2) * l2; vy = Math.sin(ar2) * l2; } }
    if (Math.abs(vx) < 1e-9) vx = 0; if (Math.abs(vy) < 1e-9) vy = 0; guides = [];
    var linked = !(e.altKey || drag.broke); if (drag.kind === 'out') { var oldO = Math.hypot(n.ox, n.oy), oldI = Math.hypot(n.ix, n.iy), wasLinked = oldO < 1e-6 || oldI < 1e-6 || Math.abs(n.ox * n.iy - n.oy * n.ix) < 1e-4 * Math.max(1, oldO * oldI) && n.ox * n.ix + n.oy * n.iy > 0; n.ox = vx; n.oy = vy; if (linked && wasLinked) { var L = Math.hypot(vx, vy) || 1, li = oldI < 1e-6 ? L : oldI; n.ix = vx / L * li; n.iy = vy / L * li; } }
    else { var oldO2 = Math.hypot(n.ox, n.oy), oldI2 = Math.hypot(n.ix, n.iy), wasLinked2 = oldO2 < 1e-6 || oldI2 < 1e-6 || Math.abs(n.ox * n.iy - n.oy * n.ix) < 1e-4 * Math.max(1, oldO2 * oldI2) && n.ox * n.ix + n.oy * n.iy > 0; n.ix = vx; n.iy = vy; if (linked && wasLinked2) { var L2 = Math.hypot(vx, vy) || 1, lo = oldO2 < 1e-6 ? L2 : oldO2; n.ox = vx / L2 * lo; n.oy = vy / L2 * lo; } }
    flush(false);
  }
  function up(e) { if (drag && (drag.moved || drag.kind === 'in' || drag.kind === 'out' || drag.fresh)) { guides = []; flush(true); } drag = null; guides = []; try { layer.releasePointerCapture(e.pointerId); } catch (x) { } draw(); }
  function dbl(e) {
    var pos = toPage(e), h = el ? hit(pos) : null;
    /* double-click a round handle on a smooth node to take that handle away: the node keeps just the other one (a one-sided smooth node) */
    if (h && (h.kind === 'out' || h.kind === 'in')) { var hn = nodes[h.i]; if (h.kind === 'out') { hn.ox = 0; hn.oy = 0; } else { hn.ix = 0; hn.iy = 0; } drag = null; sel = [h.i]; flush(true); return; }
    if (h && h.kind === 'node') { var n = nodes[h.i]; sel = [h.i]; if (n.ox || n.oy || n.ix || n.iy) makeCorner(); else makeSmooth(); } else if (!h) { var o = elementAt(pos); if (!o) stop(); }
  }

  /* ---------- starting, stopping, the bar ---------- */
  function select(e) { el = e; P.select([e.id]); loadNodes(); sel = []; hover = null; updateBar(); draw(); }
  function updateBar() { if (!bar) return; bar.classList.toggle('has', !!el); bar.querySelector('[data-a=del]').disabled = !sel.length || nodes.length - sel.length < 2; bar.querySelector('[data-a=cor]').disabled = !sel.length; bar.querySelector('[data-a=smo]').disabled = !sel.length; var rb = bar.querySelector('[data-a=rest]'); rb.disabled = !sel.length; rb.classList.toggle('on', !!sel.length && sel.every(function (i) { return nodes[i].rest; })); bar.querySelector('[data-a=close] span').textContent = curClosed() ? 'Open path' : 'Close path'; bar.querySelector('em').textContent = el ? nodes.length + ' nodes' + (sel.length ? ', ' + sel.length + ' selected' : '') : 'Click a shape'; }
  function start(target) {
    if (active) { if (target) select(target); return; }
    var ids = P.sel(), cand = target || pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0 && e.type === 'shape'; })[0];
    active = true; el = null; nodes = []; sel = []; var page = $('page'); layer = document.createElement('div'); layer.className = 'pen-layer'; layer.style.cursor = 'default';
    svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'pen-svg'); svg.setAttribute('viewBox', '0 0 ' + pg().w + ' ' + pg().h); svg.setAttribute('preserveAspectRatio', 'none'); layer.appendChild(svg); page.appendChild(layer); document.body.classList.add('pen-on', 'ne-on');
    layer.addEventListener('pointerdown', down); layer.addEventListener('pointermove', move); layer.addEventListener('pointerup', up); layer.addEventListener('dblclick', dbl);
    bar = document.createElement('div'); bar.className = 'nebar'; bar.innerHTML = '<b>Node editor</b><em></em><i></i><button type="button" data-a="cor">Corner</button><button type="button" data-a="smo">Smooth</button><button type="button" data-a="rest" title="Resting point: the area around it will not stretch when you resize the shape">Resting point</button><button type="button" data-a="del">Delete node</button><button type="button" data-a="close"><span>Close path</span></button><button type="button" data-a="done" class="pri">Done</button>';
    $('work').appendChild(bar); bar.onclick = function (ev) { var b = ev.target.closest('button'); if (!b || b.disabled) return; var a = b.dataset.a; if (a === 'cor') makeCorner(); else if (a === 'smo') makeSmooth(); else if (a === 'rest') makeRest(); else if (a === 'del') removeSel(); else if (a === 'close' && el) toggleClose(); else if (a === 'done') { if (window.PallyTools) PallyTools.set('select'); else stop(); } };
    if (cand && toPath(cand)) { P.commit(); select(cand); } else { updateBar(); X.toast && X.toast('Node editor! Click a shape to edit its nodes!'); }
    if (window.PallyTools) PallyTools.mark('node'); draw();
  }
  function stop() { if (!active) return; active = false; if (layer) layer.remove(); if (bar) bar.remove(); layer = svg = bar = null; el = null; nodes = []; sel = []; drag = null; hover = null; guides = []; document.body.classList.remove('pen-on', 'ne-on'); if (window.PallyTools && document.querySelector('#rail .tool.on[data-tool=node]')) PallyTools.mark('select'); }
  function refresh() { if (!active || !el) return; var f = pg().els.filter(function (o) { return o.id === el.id; })[0]; if (!f || !(f.pn || f.subs)) { el = null; nodes = []; sel = []; updateBar(); draw(); return; } el = f; loadNodes(); sel = sel.filter(function (i) { return i < nodes.length; }); updateBar(); draw(); }
  window.addEventListener('keydown', function (e) {
    if (!active) return; var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return; var k = e.key;
    if ((e.ctrlKey || e.metaKey) && (k.toLowerCase() === 'z' || k.toLowerCase() === 'y')) { setTimeout(refresh, 40); return; }
    if ((e.ctrlKey || e.metaKey) && k.toLowerCase() === 'a' && el) { e.preventDefault(); e.stopImmediatePropagation(); sel = nodes.map(function (n, i) { return i; }); updateBar(); draw(); return; }
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    if (k === 'Escape' || k === 'Enter') { e.preventDefault(); e.stopImmediatePropagation(); if (window.PallyTools) PallyTools.set('select'); else stop(); }
    else if ((k === 'Delete' || k === 'Backspace') && el) { e.preventDefault(); e.stopImmediatePropagation(); removeSel(); }
    else if (/^Arrow/.test(k) && el && sel.length) { e.preventDefault(); e.stopImmediatePropagation(); var st = e.shiftKey ? 10 : 1, dx = k === 'ArrowLeft' ? -st : k === 'ArrowRight' ? st : 0, dy = k === 'ArrowUp' ? -st : k === 'ArrowDown' ? st : 0; sel.forEach(function (i) { nodes[i].x += dx; nodes[i].y += dy; }); flush(true); }
  }, true);
  window.addEventListener('click', function (e) { if (active && e.target.closest && e.target.closest('#undo, #redo')) setTimeout(refresh, 60); }, true);
  /* double-click a shape with the Select tool to edit its nodes */
  document.addEventListener('dblclick', function (e) {
    if (active || !e.target.closest) return; var n = e.target.closest('#els .el'); if (!n || n.dataset.id == null) return; var o = pg().els.filter(function (q) { return q.id === n.dataset.id; })[0]; if (!o || o.type !== 'shape') return;
    if (window.PallyDraw && PallyDraw.mode && PallyDraw.mode()) return; if (window.PallyPen && PallyPen.isOn && PallyPen.isOn()) return; e.preventDefault(); P.select([o.id]); if (window.PallyTools) PallyTools.set('node'); else start(o);
  });
  window.PallyNode = { _arc: arcToCubics, start: start, stop: stop, isOn: function () { return active; }, toPath: toPath };
})();
