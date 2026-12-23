/* Palette: shapes, fills and the canvas renderer. The page on screen (DOM) and the picture you download (canvas) are drawn from the same data and the same shape paths. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  // ---------- shapes: each makes an SVG path string in pixels for a box of w x h ----------
  var rad = function (d) { return d * Math.PI / 180; };
  function poly(pts) { return 'M' + pts.map(function (p) { return p[0].toFixed(2) + ' ' + p[1].toFixed(2); }).join('L') + 'Z'; }
  function ngon(n, w, h, off) { var p = []; for (var i = 0; i < n; i++) { var a = rad(-90 + (360 / n) * i + (off || 0)); p.push([w / 2 + Math.cos(a) * w / 2, h / 2 + Math.sin(a) * h / 2]); } return poly(p); }
  function star(n, w, h, inner) { var p = []; for (var i = 0; i < n * 2; i++) { var a = rad(-90 + (180 / n) * i), r = i % 2 ? inner : 1; p.push([w / 2 + Math.cos(a) * w / 2 * r, h / 2 + Math.sin(a) * h / 2 * r]); } return poly(p); }
  function sc(d, w, h) { var k = 0; return d.replace(/-?\d*\.?\d+/g, function (m) { var v = parseFloat(m) * (k % 2 ? h : w) / 100; k++; return v.toFixed(2); }); }
  function rrArr(w, h, a) {   // four different corners: [top left, top right, bottom right, bottom left]
    var m = Math.min(w, h) / 2, c = a.map(function (v) { return Math.max(0, Math.min(v || 0, m)); }), s = function (x, y, r, sx, sy) { return r ? 'A' + r + ' ' + r + ' 0 0 1 ' + x + ' ' + y : ''; };
    return 'M' + c[0] + ' 0H' + (w - c[1]) + s(w, c[1], c[1]) + 'V' + (h - c[2]) + s(w - c[2], h, c[2]) + 'H' + c[3] + s(0, h - c[3], c[3]) + 'V' + c[0] + s(c[0], 0, c[0]) + 'Z';
  }
  function rr(w, h, r) { if (Array.isArray(r)) return rrArr(w, h, r); r = Math.max(0, Math.min(r || 0, w / 2, h / 2)); if (!r) return 'M0 0H' + w + 'V' + h + 'H0Z'; return 'M' + r + ' 0H' + (w - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + w + ' ' + r + 'V' + (h - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + (w - r) + ' ' + h + 'H' + r + 'A' + r + ' ' + r + ' 0 0 1 0 ' + (h - r) + 'V' + r + 'A' + r + ' ' + r + ' 0 0 1 ' + r + ' 0Z'; }
  /* a squircle: a square whose corners ease in smoothly (the curve starts earlier than a plain round corner), like app icons. radius = the nominal corner size; an array gives [top left, top right, bottom right, bottom left] */
  var SQ = 1.52866483;
  function squircleD(w, h, r) {
    var m = Math.min(w, h) / 2, a = Array.isArray(r) ? r : [r, r, r, r], c = a.map(function (v) { return Math.max(0, Math.min(v == null ? 0 : v, m / SQ)); }), f = function (n) { return +n.toFixed(3); };
    var T = function (k, x, y) { return k === 0 ? [x, y] : k === 1 ? [w - y, x] : k === 2 ? [w - x, h - y] : [y, h - x]; };
    var corner = function (k) {
      var q = c[k]; if (!q) { var P = k === 0 ? [0, 0] : k === 1 ? [w, 0] : k === 2 ? [w, h] : [0, h]; return 'L' + f(P[0]) + ' ' + f(P[1]); }
      var seq = [[0, SQ * q], [0, 1.08849296 * q], [0, 0.86840694 * q], [0.07491139 * q, 0.63149379 * q], [0.16905956 * q, 0.37282383 * q], [0.37282383 * q, 0.16905956 * q], [0.63149379 * q, 0.07491139 * q], [0.86840694 * q, 0], [1.08849296 * q, 0], [SQ * q, 0]], s = '';
      // the first point is where the corner begins (already reached by the straight edge before it)
      s += 'L' + T(k, seq[0][0], seq[0][1]).map(f).join(' ');
      for (var i = 1; i + 2 < seq.length + 0; i += 3) { var p1 = T(k, seq[i][0], seq[i][1]), p2 = T(k, seq[i + 1][0], seq[i + 1][1]), p3 = T(k, seq[i + 2][0], seq[i + 2][1]); s += 'C' + p1.map(f).join(' ') + ' ' + p2.map(f).join(' ') + ' ' + p3.map(f).join(' '); }
      return s;
    };
    return 'M' + f(SQ * c[0]) + ' 0' + 'H' + f(w - SQ * c[1]) + corner(1) + 'V' + f(h - SQ * c[2]) + corner(2) + 'H' + f(SQ * c[3]) + corner(3) + 'V' + f(SQ * c[0]) + corner(0) + 'Z';
  }
  PL.squircleD = squircleD;
  var SHAPES = {
    rect: { name: 'Square', d: function (w, h, r) { return rr(w, h, r); } },
    squircle: { name: 'Squircle', d: function (w, h, r) { return squircleD(w, h, r == null ? Math.min(w, h) * 0.22 : r); } },
    round: { name: 'Rounded', d: function (w, h, r) { return rr(w, h, r == null ? Math.min(w, h) * 0.22 : r); } },
    circle: { name: 'Circle', d: function (w, h) { return 'M0 ' + h / 2 + 'A' + w / 2 + ' ' + h / 2 + ' 0 1 1 ' + w + ' ' + h / 2 + 'A' + w / 2 + ' ' + h / 2 + ' 0 1 1 0 ' + h / 2 + 'Z'; } },
    tri: { name: 'Triangle', d: function (w, h) { return poly([[w / 2, 0], [w, h], [0, h]]); } },
    diamond: { name: 'Diamond', d: function (w, h) { return poly([[w / 2, 0], [w, h / 2], [w / 2, h], [0, h / 2]]); } },
    pent: { name: 'Pentagon', d: function (w, h) { return ngon(5, w, h); } },
    hex: { name: 'Hexagon', d: function (w, h) { return ngon(6, w, h, 30); } },
    star: { name: 'Star', d: function (w, h) { return star(5, w, h, 0.42); } },
    burst: { name: 'Burst', d: function (w, h) { return star(12, w, h, 0.78); } },
    arrow: { name: 'Arrow', d: function (w, h) { return poly([[0, h * 0.33], [w * 0.6, h * 0.33], [w * 0.6, 0], [w, h / 2], [w * 0.6, h], [w * 0.6, h * 0.67], [0, h * 0.67]]); } },
    heart: { name: 'Heart', d: function (w, h) { return sc('M50 92C20 70 4 52 4 33C4 17 16 8 29 8C39 8 46 13 50 21C54 13 61 8 71 8C84 8 96 17 96 33C96 52 80 70 50 92Z', w, h); } },
    cross: { name: 'Plus', d: function (w, h) { var a = w * 0.34, b = h * 0.34; return poly([[a, 0], [w - a, 0], [w - a, b], [w, b], [w, h - b], [w - a, h - b], [w - a, h], [a, h], [a, h - b], [0, h - b], [0, b], [a, b]]); } },
    bubble: { name: 'Speech', d: function (w, h) { var r = Math.min(w, h) * 0.2, b = h * 0.82; return 'M' + r + ' 0H' + (w - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + w + ' ' + r + 'V' + (b - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + (w - r) + ' ' + b + 'H' + w * 0.34 + 'L' + w * 0.16 + ' ' + h + 'L' + w * 0.2 + ' ' + b + 'H' + r + 'A' + r + ' ' + r + ' 0 0 1 0 ' + (b - r) + 'V' + r + 'A' + r + ' ' + r + ' 0 0 1 ' + r + ' 0Z'; } },
    ring: { name: 'Ring', evenodd: true, d: function (w, h) { var t = Math.min(w, h) * 0.22; return SHAPES.circle.d(w, h) + 'M' + t + ' ' + h / 2 + 'A' + (w / 2 - t) + ' ' + (h / 2 - t) + ' 0 1 0 ' + (w - t) + ' ' + h / 2 + 'A' + (w / 2 - t) + ' ' + (h / 2 - t) + ' 0 1 0 ' + t + ' ' + h / 2 + 'Z'; } },
    blob: { name: 'Blob', d: function (w, h) { return sc('M50 4C70 2 94 16 96 42C98 66 80 96 52 96C26 96 4 78 4 52C4 26 28 6 50 4Z', w, h); } },
    cloud: { name: 'Cloud', d: function (w, h) { return sc('M26 82C10 82 4 70 6 60C8 50 16 44 24 44C24 28 38 18 52 22C60 14 76 16 80 30C92 30 98 42 96 54C94 70 84 82 72 82Z', w, h); } },
    drop: { name: 'Drop', d: function (w, h) { return sc('M50 4C50 4 90 44 90 66C90 86 72 96 50 96C28 96 10 86 10 66C10 44 50 4 50 4Z', w, h); } },
    line: { name: 'Line', d: function (w, h) { return 'M0 0H' + w + 'V' + h + 'H0Z'; } }
  };
  PL.SHAPES = SHAPES;
  // a Pen path: nodes [x, y, hx, hy] as fractions of the box (hx, hy = the outgoing handle, the incoming one mirrors it)
  /* resting points: nodes (and their handles) marked in the Node editor keep their size and their distance from the nearest edge when the shape is resized, so round corners and notches do not stretch. rest = { w, h, i: [node numbers] } where w and h are the box size the fractions were written at. */
  PL.pnPix = function (pn, w, h, rest) {
    var set = {}; if (rest && rest.i) rest.i.forEach(function (k) { set[k] = 1; });
    return pn.map(function (n, k) {
      var rw = set[k] ? rest.w : w, rh = set[k] ? rest.h : h, x = n[0] * rw, y = n[1] * rh;
      if (set[k]) { x = n[0] < 0.5 ? x : w - (1 - n[0]) * rw; y = n[1] < 0.5 ? y : h - (1 - n[1]) * rh; }
      var ix = n.length > 4 ? n[4] : n[2], iy = n.length > 4 ? n[5] : n[3];
      return [x, y, n[2] * rw, n[3] * rh, ix * rw, iy * rh];
    });
  };
  PL.pathD = function (pn, closed, w, h, rest) {
    if (!pn || !pn.length) return ''; var f = function (n) { return +n.toFixed(2); }, q = PL.pnPix(pn, w, h, rest), d = 'M' + f(q[0][0]) + ' ' + f(q[0][1]), n = q.length;
    /* a node is [x, y, outX, outY] (the in handle mirrors the out handle) or [x, y, outX, outY, inX, inY] when the two handles differ; the in control point is node minus in */
    for (var i = 1; i < n + (closed ? 1 : 0); i++) { var a = q[i - 1], b = q[i % n]; if (!a[2] && !a[3] && !b[4] && !b[5]) d += 'L' + f(b[0]) + ' ' + f(b[1]); else d += 'C' + f(a[0] + a[2]) + ' ' + f(a[1] + a[3]) + ' ' + f(b[0] - b[4]) + ' ' + f(b[1] - b[5]) + ' ' + f(b[0]) + ' ' + f(b[1]); }
    return d + (closed ? 'Z' : '');
  };
  /* a combined path (what shape math and Text to Path make): several outlines in one shape, holes included. Defined here so every renderer draws it, not only the editor. */
  /* Combine (a combined path with nz): the outline is drawn centered over the fill, so the outlines of the pieces stay visible where they overlap */
  /* a combined path that has open lines in it is drawn like a line: the outline is centered with round ends, and the fill (if any) sits behind it */
  PL.lineMode = function (e) { return e.shape === 'compound' && !!e.sopen && e.sopen.some(Boolean); };
  PL.strokeOver = function (e) { return e.shape === 'compound' && !!e.nz && !!e.fill && e.sw > 0 && !!e.stroke && !e.open && !PL.lineMode(e); };
  PL.evenOdd = function (e) { var s = SHAPES[e.shape] || {}; return !!s.evenodd && !(e.shape === 'compound' && e.nz); };
  SHAPES.compound = { name: 'Combined path', evenodd: true, d: function (w, h, r, e) { return ((e && e.subs) || []).map(function (pn, i) { return PL.pathD(pn, !(e.sopen && e.sopen[i]), w, h); }).join(''); } };
  SHAPES.path = { name: 'Path', d: function (w, h, r, e) { return PL.pathD(e && e.pn, e && !e.open, w, h, e && e.rest); } };
  PL.shapeD = function (e) { var s = SHAPES[e.shape] || SHAPES.rect; return s.d(Math.max(1, e.w), Math.max(1, e.h), e.radius, e); };
  // ---------- gradients ----------
  // A gradient is { a, c1, c2 } and may also carry stops [[offset 0..1, color], ...] and a line p0/p1 ([x, y] as fractions of the box, they can sit outside it).
  PL.gradStops = function (g) { var s = g && g.stops && g.stops.length > 1 ? g.stops.map(function (x) { return [+x[0], x[1]]; }) : [[0, g.c1], [1, g.c2]]; s.sort(function (p, q) { return p[0] - q[0]; }); return s; };
  PL.gradLine = function (a, w, h, g) {
    if (g && g.p0 && g.p1) return [g.p0[0] * w, g.p0[1] * h, g.p1[0] * w, g.p1[1] * h];
    var r = rad(a || 0), len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r)), dx = Math.sin(r) * len / 2, dy = -Math.cos(r) * len / 2; return [w / 2 - dx, h / 2 - dy, w / 2 + dx, h / 2 + dy];
  };
  /* A radial gradient has g.kind = 'radial', a center p0 and a point p1 on its edge (fractions of the box), and g.rr, the height of the ellipse as a share of its width (1 = a circle). */
  PL.radialGeo = function (g, w, h) { var cx = w / 2, cy = h / 2, px = cx + Math.max(w, h) / 2, py = cy; if (g.p0 && g.p1) { cx = g.p0[0] * w; cy = g.p0[1] * h; px = g.p1[0] * w; py = g.p1[1] * h; } return { cx: cx, cy: cy, R: Math.hypot(px - cx, py - cy) || 1, ang: Math.atan2(py - cy, px - cx), rr: g.rr > 0 ? g.rr : 1 }; };
  /* A pattern fill repeats a small tile. { kind: 'pattern', tw, th, ox, oy, rot, tile } where tile is a color, a gradient, or a list of those (top first), all measured inside the tile. */
  PL.tileList = function (g) { var t = g.tile; return t == null ? [] : Array.isArray(t) ? t : [t]; };
  /* a pattern with a gradient: g.fg (shapes) and g.bgg (background) are ordinary gradients that flow across the whole picture, and g.pp.name says which shapes cut the shapes' gradient out (the same shapes the tile makes) */
  PL.patShapes = function (name, tw, th) {
    var w2 = tw / 2, h2 = th / 2;
    if (name === 'dots') return '<circle cx="' + w2 + '" cy="' + h2 + '" r="' + Math.min(tw, th) * 0.3 + '"/>';
    if (name === 'grid') return '<rect width="' + tw * 0.1 + '" height="' + th + '"/><rect width="' + tw + '" height="' + th * 0.1 + '"/>';
    if (name === 'checker') return '<rect x="' + w2 + '" width="' + w2 + '" height="' + h2 + '"/><rect y="' + h2 + '" width="' + w2 + '" height="' + h2 + '"/>';
    return '<rect width="' + w2 + '" height="' + th + '"/>';
  };
  PL.patMaskSrc = function (name, tw, th) { return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + tw + '" height="' + th + '" viewBox="0 0 ' + tw + ' ' + th + '"><g fill="#000">' + PL.patShapes(name, tw, th) + '</g></svg>'); };
  function chk2(t) { return !t.c2 || t.c2 === 'none' ? 'rgba(0,0,0,0)' : t.c2; }
  PL.cssGrad = function (g, w, h) {
    if (g.kind === 'pattern' && (g.fg || g.bgg)) { if (!(w && h)) return PL.cssGrad(g.fg || g.bgg, w, h); return 'url("data:image/svg+xml;charset=utf-8,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + w + '" height="' + h + '">' + PL.svgGradDef('p', g, w, h) + '<rect width="' + w + '" height="' + h + '" fill="url(#p)"/></svg>') + '") 0 0 / ' + w + 'px ' + h + 'px no-repeat'; }
    if (g.kind === 'pattern') { var layers = PL.tileList(g).map(function (t) { var css = typeof t === 'string' ? 'linear-gradient(' + t + ',' + t + ')' : t && t.src ? 'url("' + t.src + '")' : t && t.chk ? 'conic-gradient(' + t.c1 + ' 0 25%, ' + chk2(t) + ' 0 50%, ' + t.c1 + ' 0 75%, ' + chk2(t) + ' 0)' : PL.cssGrad(t, g.tw, g.th); return css + ' ' + (g.ox || 0) + 'px ' + (g.oy || 0) + 'px / ' + g.tw + 'px ' + g.th + 'px repeat'; }); return layers.join(','); }
    var st = PL.gradStops(g);
    if (g.kind === 'radial') { var G = PL.radialGeo(g, w, h), swap = Math.abs(Math.sin(G.ang)) > 0.7071, rx = swap ? G.R * G.rr : G.R, ry = swap ? G.R : G.R * G.rr, f2 = function (n) { return +n.toFixed(2); }; return 'radial-gradient(' + f2(rx) + 'px ' + f2(ry) + 'px at ' + f2(G.cx) + 'px ' + f2(G.cy) + 'px,' + st.map(function (s) { return s[1] + ' ' + +(s[0] * 100).toFixed(2) + '%'; }).join(',') + ')'; }
    if (!(g.p0 && g.p1 && w && h)) return 'linear-gradient(' + (g.a || 0) + 'deg,' + st.map(function (s) { return s[1] + ' ' + +(s[0] * 100).toFixed(2) + '%'; }).join(',') + ')';
    // a line that sits anywhere: pick the CSS angle of that line and place each stop along CSS's own line through the middle of the box
    var l = PL.gradLine(g.a, w, h, g), dx = l[2] - l[0], dy = l[3] - l[1], len = Math.sqrt(dx * dx + dy * dy) || 1, ux = dx / len, uy = dy / len, ang = Math.atan2(ux, -uy) * 180 / Math.PI, r = rad(ang), L = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r)) || 1;
    return 'linear-gradient(' + +ang.toFixed(2) + 'deg,' + st.map(function (s) { var px = l[0] + dx * s[0], py = l[1] + dy * s[0], pos = ((px - w / 2) * ux + (py - h / 2) * uy + L / 2) / L * 100; return s[1] + ' ' + +pos.toFixed(2) + '%'; }).join(',') + ')';
  };
  PL.svgGradDef = function (id, g, w, h) {
    if (g.kind === 'pattern' && (g.fg || g.bgg)) {
      var pp = g.pp || {}, tw = g.tw, th = g.th, strip = function (x) { return x.replace(/^<defs>|<\/defs>$/g, ''); }, inner = '', bgFill = pp.bg && pp.bg !== 'none' ? pp.bg : 'none', fgFill = pp.c1 || '#000';
      if (g.bgg) { inner += strip(PL.svgGradDef(id + 'b', g.bgg, w, h)); bgFill = 'url(#' + id + 'b)'; }
      if (g.fg) { inner += strip(PL.svgGradDef(id + 'f', g.fg, w, h)); fgFill = 'url(#' + id + 'f)'; }
      inner += '<pattern id="' + id + 's" patternUnits="userSpaceOnUse" x="' + (g.ox || 0) + '" y="' + (g.oy || 0) + '" width="' + tw + '" height="' + th + '"' + (g.rot ? ' patternTransform="rotate(' + g.rot + ')"' : '') + '><g fill="#fff">' + PL.patShapes(pp.name, tw, th) + '</g></pattern>';
      inner += '<mask id="' + id + 'm" maskUnits="userSpaceOnUse" x="0" y="0" width="' + w + '" height="' + h + '"><rect width="' + w + '" height="' + h + '" fill="url(#' + id + 's)"/></mask>';
      return '<defs>' + inner + '<pattern id="' + id + '" patternUnits="userSpaceOnUse" x="0" y="0" width="' + w + '" height="' + h + '"><rect width="' + w + '" height="' + h + '" fill="' + bgFill + '"/><rect width="' + w + '" height="' + h + '" fill="' + fgFill + '" mask="url(#' + id + 'm)"/></pattern></defs>';
    }
    if (g.kind === 'pattern') {
      var inner = '', body = '', list = PL.tileList(g).slice().reverse();
      list.forEach(function (t, i) { var tid = id + 't' + i; if (typeof t === 'string') body += '<rect width="' + g.tw + '" height="' + g.th + '" fill="' + t + '"/>'; else if (t && t.chk) body += '<rect x="' + g.tw / 2 + '" width="' + g.tw / 2 + '" height="' + g.th / 2 + '" fill="' + t.c1 + '"/><rect y="' + g.th / 2 + '" width="' + g.tw / 2 + '" height="' + g.th / 2 + '" fill="' + t.c1 + '"/>' + (t.c2 && t.c2 !== 'none' ? '<rect width="' + g.tw / 2 + '" height="' + g.th / 2 + '" fill="' + t.c2 + '"/><rect x="' + g.tw / 2 + '" y="' + g.th / 2 + '" width="' + g.tw / 2 + '" height="' + g.th / 2 + '" fill="' + t.c2 + '"/>' : ''); else if (t && t.src) body += '<image href="' + t.src + '" width="' + g.tw + '" height="' + g.th + '" preserveAspectRatio="none"/>'; else { inner += PL.svgGradDef(tid, t, g.tw, g.th).replace(/^<defs>|<\/defs>$/g, ''); body += '<rect width="' + g.tw + '" height="' + g.th + '" fill="url(#' + tid + ')"/>'; } });
      return '<defs>' + inner + '<pattern id="' + id + '" patternUnits="userSpaceOnUse" x="' + (g.ox || 0) + '" y="' + (g.oy || 0) + '" width="' + g.tw + '" height="' + g.th + '"' + (g.rot ? ' patternTransform="rotate(' + g.rot + ')"' : '') + '>' + body + '</pattern></defs>';
    }
    var stops = PL.gradStops(g).map(function (s) { return '<stop offset="' + s[0] + '" stop-color="' + s[1] + '"/>'; }).join('');
    if (g.kind === 'radial') { var G = PL.radialGeo(g, w, h), deg = G.ang * 180 / Math.PI; return '<defs><radialGradient id="' + id + '" gradientUnits="userSpaceOnUse" cx="' + G.cx + '" cy="' + G.cy + '" r="' + G.R + '" gradientTransform="translate(' + G.cx + ' ' + G.cy + ') rotate(' + deg + ') scale(1 ' + G.rr + ') translate(' + -G.cx + ' ' + -G.cy + ')">' + stops + '</radialGradient></defs>'; }
    var l = PL.gradLine(g.a, w, h, g); return '<defs><linearGradient id="' + id + '" gradientUnits="userSpaceOnUse" x1="' + l[0] + '" y1="' + l[1] + '" x2="' + l[2] + '" y2="' + l[3] + '">' + stops + '</linearGradient></defs>'; };
  // ---------- the canvas renderer ----------
  var CACHE = PL.imgCache = PL.imgCache || {};
  PL.loadImg = function (id, src) { if (CACHE[id] && CACHE[id].src === src) return CACHE[id].p; var im = new Image(), p = new Promise(function (ok) { im.onload = function () { ok(im); }; im.onerror = function () { ok(null); }; }); im.src = src; CACHE[id] = { src: src, p: p, im: im }; return p; };
  var TILEIMG = {};
  function tileImage(src) { var c = TILEIMG[src]; if (c) return c.done ? c.im : null; var im = new Image(); c = TILEIMG[src] = { im: im, done: false }; im.onload = function () { c.done = true; if (PL.onTileLoad) PL.onTileLoad(); }; im.src = src; return null; }
  function maskedPattern(ctx, f, w, h) {
    var t = ctx.getTransform ? ctx.getTransform() : null, sc = t ? Math.max(0.5, Math.min(3, Math.hypot(t.a, t.b))) : 1, pp = f.pp || {}, tw = Math.max(1, f.tw || 8), th = Math.max(1, f.th || 8);
    while (w * sc * h * sc > 12e6 && sc > 0.3) sc *= 0.8;
    var off = document.createElement('canvas'); off.width = Math.max(1, Math.ceil(w * sc)); off.height = Math.max(1, Math.ceil(h * sc)); var oc = off.getContext('2d'); oc.scale(sc, sc);
    if (f.bgg) { oc.fillStyle = fillStyle(oc, f.bgg, w, h); oc.fillRect(0, 0, w, h); } else if (pp.bg && pp.bg !== 'none') { oc.fillStyle = pp.bg; oc.fillRect(0, 0, w, h); }
    var im = tileImage(PL.patMaskSrc(pp.name, tw, th));
    if (im) {
      var tc = document.createElement('canvas'); tc.width = off.width; tc.height = off.height; var x = tc.getContext('2d'); x.scale(sc, sc);
      x.fillStyle = f.fg ? fillStyle(x, f.fg, w, h) : (pp.c1 || '#000'); x.fillRect(0, 0, w, h);
      var mt = document.createElement('canvas'); mt.width = Math.max(1, Math.ceil(tw * sc)); mt.height = Math.max(1, Math.ceil(th * sc)); mt.getContext('2d').drawImage(im, 0, 0, mt.width, mt.height);
      var mp = x.createPattern(mt, 'repeat'); if (mp && mp.setTransform && window.DOMMatrix) mp.setTransform(new DOMMatrix().rotate(f.rot || 0).translate(f.ox || 0, f.oy || 0).scale(1 / sc));
      x.globalCompositeOperation = 'destination-in'; x.fillStyle = mp; x.fillRect(0, 0, w, h); oc.drawImage(tc, 0, 0, w, h);
    }
    var pat = ctx.createPattern(off, 'no-repeat'); if (pat && pat.setTransform && window.DOMMatrix) pat.setTransform(new DOMMatrix().scale(1 / sc)); return pat || 'transparent';
  }
  function patternFill(ctx, f, w, h) {
    if (f.fg || f.bgg) return maskedPattern(ctx, f, w, h);
    var t = ctx.getTransform ? ctx.getTransform() : null, sc = t ? Math.max(0.5, Math.min(4, Math.hypot(t.a, t.b))) : 1, tw = Math.max(1, f.tw || 8), th = Math.max(1, f.th || 8), off = document.createElement('canvas'); off.width = Math.max(1, Math.ceil(tw * sc)); off.height = Math.max(1, Math.ceil(th * sc)); var oc = off.getContext('2d'); oc.scale(sc, sc);
    PL.tileList(f).slice().reverse().forEach(function (tl) { if (tl && tl.src) { var im = tileImage(tl.src); if (im) oc.drawImage(im, 0, 0, tw, th); } else if (tl && tl.chk) { oc.fillStyle = tl.c1; oc.fillRect(tw / 2, 0, tw / 2, th / 2); oc.fillRect(0, th / 2, tw / 2, th / 2); if (tl.c2 && tl.c2 !== 'none') { oc.fillStyle = tl.c2; oc.fillRect(0, 0, tw / 2, th / 2); oc.fillRect(tw / 2, th / 2, tw / 2, th / 2); } } else { oc.fillStyle = fillStyle(oc, tl, tw, th); oc.fillRect(0, 0, tw, th); } });
    var pat = ctx.createPattern(off, 'repeat'); if (pat && pat.setTransform && window.DOMMatrix) pat.setTransform(new DOMMatrix().rotate(f.rot || 0).translate(f.ox || 0, f.oy || 0).scale(1 / sc)); return pat || 'transparent';
  }
  function fillStyle(ctx, f, w, h) {
    if (f && typeof f === 'object') {
      if (f.kind === 'pattern') return patternFill(ctx, f, w, h);
      if (f.kind === 'radial') {
        var G = PL.radialGeo(f, w, h), stops = PL.gradStops(f); if (![G.cx, G.cy, G.R, G.rr].every(isFinite)) return f.c1 || '#000';
        if (Math.abs(G.rr - 1) < 0.001) { var rg = ctx.createRadialGradient(G.cx, G.cy, 0, G.cx, G.cy, G.R); stops.forEach(function (s) { rg.addColorStop(isFinite(s[0]) ? Math.max(0, Math.min(1, s[0])) : 0, s[1]); }); return rg; }
        // an ellipse: paint it once on a small sheet, then use the sheet as the fill
        var t = ctx.getTransform ? ctx.getTransform() : null, sc = t ? Math.max(0.1, Math.hypot(t.a, t.b)) : 1, off = document.createElement('canvas'); off.width = Math.max(1, Math.ceil(w * sc)); off.height = Math.max(1, Math.ceil(h * sc)); var oc = off.getContext('2d'); oc.scale(sc, sc); oc.translate(G.cx, G.cy); oc.rotate(G.ang); oc.scale(1, G.rr); var g2 = oc.createRadialGradient(0, 0, 0, 0, 0, G.R); stops.forEach(function (s) { g2.addColorStop(isFinite(s[0]) ? Math.max(0, Math.min(1, s[0])) : 0, s[1]); }); oc.fillStyle = g2; oc.fillRect(-(w + h) * 3, -(w + h) * 3, (w + h) * 6, (w + h) * 6);
        var pat = ctx.createPattern(off, 'no-repeat'); if (pat && pat.setTransform && window.DOMMatrix) pat.setTransform(new DOMMatrix().scale(1 / sc)); return pat || '#000';
      }
      var l = PL.gradLine(f.a, w, h, f); if (!l.every(isFinite)) return f.c1 || '#000'; var g = ctx.createLinearGradient(l[0], l[1], l[2], l[3]); PL.gradStops(f).forEach(function (s) { g.addColorStop(isFinite(s[0]) ? Math.max(0, Math.min(1, s[0])) : 0, s[1]); }); return g;
    }
    return f || '#000';
  }
  PL.dashArr = function (e) { var w = Math.max(1, e.sw || 1) * 2; return e.dash === 'dotted' ? [0.01, w * 1.9] : [w * 3, w * 2]; };
  function wrap(ctx, text, maxW) { var out = []; String(text).split('\n').forEach(function (para) { var words = para.split(' '), line = ''; words.forEach(function (wd, i) { var t = line ? line + ' ' + wd : wd; if (ctx.measureText(t).width > maxW && line) { out.push(line); line = wd; } else line = t; }); out.push(line); }); return out; }
  PL.fontCss = function (e) { return (e.italic ? 'italic ' : '') + (e.bold ? '700 ' : '400 ') + e.size + 'px ' + PL.fontStack(e.font); };
  PL.fontStack = function (f) { var F = PL.FONTS.filter(function (x) { return x[0] === f; })[0]; return F ? F[1] : f; };
  function drawEl0(ctx, e, imgs) {
    if (PL.bgDraw && PL.bgOn && PL.bgOn(e)) PL.bgDraw(ctx, e);
    ctx.save();
    ctx.translate(e.x + e.w / 2, e.y + e.h / 2); ctx.rotate(rad(e.rot || 0)); if (e.flipX || e.flipY) ctx.scale(e.flipX ? -1 : 1, e.flipY ? -1 : 1); ctx.translate(-e.w / 2, -e.h / 2);
    ctx.globalAlpha = e.opacity == null ? 1 : e.opacity; if (PL.fxBlur) PL.fxBlur(ctx, e); if (e.blend && e.blend !== 'normal') ctx.globalCompositeOperation = e.blend;
    if (e.type === 'chip' && PL.chipDraw) { PL.chipDraw(ctx, e, imgs, drawEl); ctx.restore(); return; }
    if (e.type === 'text' && e.fx && PL.fxMigrate) PL.fxMigrate(e);
    if ((!(e.type === 'text' && e.kd) || (PL.warpOn && PL.warpOn(e))) && PL.hasFxs && PL.hasFxs(e) && PL.fxStackDraw) { PL.fxStackDraw(ctx, e, imgs, drawEl); ctx.restore(); return; }
    if (e.shadow) { ctx.shadowColor = e.shadow.c; ctx.shadowBlur = e.shadow.b; ctx.shadowOffsetX = e.shadow.x; ctx.shadowOffsetY = e.shadow.y; }
    if (e.type === 'shape') {
      var p = new Path2D(PL.shapeD(e)), s = SHAPES[e.shape] || SHAPES.rect;
      if (PL.fxPre) PL.fxPre(ctx, e, function () { if (e.fill) { ctx.fillStyle = fillStyle(ctx, e.fill, e.w, e.h); ctx.fill(p, PL.evenOdd(e) ? 'evenodd' : 'nonzero'); } });
      // the outline goes around the shape (outside the edge) and the fill is drawn in front of it
      if (e.open || PL.lineMode(e)) { if (!e.open && e.fill) { ctx.fillStyle = fillStyle(ctx, e.fill, e.w, e.h); ctx.fill(p, 'nonzero'); } if (e.sw > 0 && e.stroke) { ctx.lineWidth = e.sw; ctx.lineCap = e.dash === 'dashed' ? 'butt' : 'round'; ctx.lineJoin = 'round'; if (e.dash) ctx.setLineDash(PL.dashArr(e)); ctx.strokeStyle = typeof e.stroke === 'object' ? fillStyle(ctx, e.stroke, e.w, e.h) : e.stroke; ctx.stroke(p); ctx.setLineDash([]); } } else
      if (e.sw > 0 && e.stroke && !e.fill) { ctx.save(); ctx.shadowColor = 'transparent'; ctx.lineWidth = e.sw; ctx.strokeStyle = typeof e.stroke === 'object' ? fillStyle(ctx, e.stroke, e.w, e.h) : e.stroke; ctx.lineJoin = 'round'; if (e.dash) { ctx.lineCap = e.dash === 'dotted' ? 'round' : 'butt'; ctx.setLineDash(PL.dashArr(e)); } ctx.stroke(p); ctx.restore(); } else
      if (e.sw > 0 && e.stroke && !PL.strokeOver(e)) { var S = Math.ceil(e.sw * 2) + 4, clipP = new Path2D(); clipP.rect(-S, -S, e.w + 2 * S, e.h + 2 * S); clipP.addPath(p); ctx.save(); ctx.shadowColor = 'transparent'; ctx.clip(clipP, 'evenodd'); ctx.lineWidth = e.sw * 2; ctx.strokeStyle = typeof e.stroke === 'object' ? fillStyle(ctx, e.stroke, e.w, e.h) : e.stroke; ctx.lineJoin = 'round'; if (e.dash) { ctx.lineCap = e.dash === 'dotted' ? 'round' : 'butt'; ctx.setLineDash(PL.dashArr(e)); } ctx.stroke(p); ctx.restore(); }
      if (e.fill && !e.open && !PL.lineMode(e)) { ctx.fillStyle = fillStyle(ctx, e.fill, e.w, e.h); ctx.fill(p, PL.evenOdd(e) ? 'evenodd' : 'nonzero'); }
      if (PL.strokeOver(e)) { ctx.save(); ctx.shadowColor = 'transparent'; ctx.lineWidth = e.sw * 2; ctx.strokeStyle = typeof e.stroke === 'object' ? fillStyle(ctx, e.stroke, e.w, e.h) : e.stroke; ctx.lineJoin = 'round'; if (e.dash) { ctx.lineCap = e.dash === 'dotted' ? 'round' : 'butt'; ctx.setLineDash(PL.dashArr(e)); } ctx.stroke(p); ctx.restore(); }
    } else if (e.type === 'image' && e.slice && imgs && imgs[e.id]) {
      /* a stretchable picture (a chip's look): corners keep their size, the middle stretches */
      var Sl = e.slice, imS = imgs[e.id], px = Sl.px || 1, sL = Sl.l * px, sR = Sl.r * px, sT = Sl.t * px, sB = Sl.b * px, dL = Sl.l * Sl.k, dR = Sl.r * Sl.k, dT = Sl.t * Sl.k, dB = Sl.b * Sl.k;
      if (dL + dR > e.w) { var f1 = e.w / (dL + dR); dL *= f1; dR *= f1; } if (dT + dB > e.h) { var f2 = e.h / (dT + dB); dT *= f2; dB *= f2; }
      /* the nine pieces are put together on a whole-pixel canvas first (their edges meet exactly), then that is drawn once: no seams where translucent edges would overlap */
      var tf = ctx.getTransform ? ctx.getTransform() : null, dsc = tf ? Math.max(1, Math.hypot(tf.a, tf.b)) : 1, OW = Math.max(1, Math.round(e.w * dsc)), OH = Math.max(1, Math.round(e.h * dsc)), off = document.createElement('canvas'); off.width = OW; off.height = OH; var oc = off.getContext('2d');
      var xs = [0, sL, imS.width - sR, imS.width], ys = [0, sT, imS.height - sB, imS.height], xd = [0, Math.round(dL * dsc), OW - Math.round(dR * dsc), OW], yd = [0, Math.round(dT * dsc), OH - Math.round(dB * dsc), OH];
      for (var gy = 0; gy < 3; gy++) for (var gx = 0; gx < 3; gx++) { var sw2 = xs[gx + 1] - xs[gx], sh2 = ys[gy + 1] - ys[gy], dw2 = xd[gx + 1] - xd[gx], dh2 = yd[gy + 1] - yd[gy]; if (sw2 > 0 && sh2 > 0 && dw2 > 0 && dh2 > 0) oc.drawImage(imS, xs[gx], ys[gy], sw2, sh2, xd[gx], yd[gy], dw2, dh2); }
      ctx.drawImage(off, 0, 0, e.w, e.h);
    } else if (e.type === 'image') {
      var im = imgs && imgs[e.id];
      if (im) {
        var paintImg = function () {
          ctx.save(); ctx.clip(new Path2D(rr(e.w, e.h, e.radius || 0)));
          if (e.filter && 'filter' in ctx) ctx.filter = PL.filterCss(e.filter);
          var k = Math.max(e.w / im.width, e.h / im.height), dw = im.width * k, dh = im.height * k, z = e.zoom || 1; dw *= z; dh *= z;
          ctx.drawImage(im, (e.w - dw) / 2 + (e.ox || 0), (e.h - dh) / 2 + (e.oy || 0), dw, dh); ctx.restore();
        };
        if (PL.fxPre) PL.fxPre(ctx, e, paintImg); paintImg();
      }
    } else if (e.type === 'text' && e.kd && imgs && imgs[e.id]) {
      ctx.drawImage(imgs[e.id].canvas, 0, 0, e.w, imgs[e.id].h);
    } else if (e.type === 'text') {
      var txt = e.upper ? String(e.text).toUpperCase() : String(e.text);
      ctx.font = PL.fontCss(e); ctx.fillStyle = fillStyle(ctx, e.color, e.w, e.h); ctx.textBaseline = 'middle'; ctx.textAlign = 'left';
      if ('letterSpacing' in ctx) ctx.letterSpacing = (e.ls || 0) + 'px';
      var lines = wrap(ctx, txt, e.w), lh = e.size * (e.lh || 1.2);
      lines.forEach(function (ln, i) {
        ctx.textBaseline = 'alphabetic'; /* the font's ascent and descent are measured from the baseline, so measure with it */
        var mt = ctx.measureText(ln), tw = mt.width, x = e.align === 'center' ? (e.w - tw) / 2 : e.align === 'right' ? e.w - tw : 0, y = i * lh + lh / 2, uy = y + e.size * 0.42;
        /* the page puts the text's own box (ascent + descent) in the middle of the line, so the picture does the same: that keeps downloaded text exactly where you see it */
        if (mt.fontBoundingBoxAscent != null && mt.fontBoundingBoxDescent != null) { var A = mt.fontBoundingBoxAscent, D = mt.fontBoundingBoxDescent; y = i * lh + (lh - (A + D)) / 2 + A; uy = y + e.size * 0.1; } else ctx.textBaseline = 'middle';
        ctx.fillText(ln, x, y);
        if (e.underline) { ctx.fillRect(x, uy, tw, Math.max(1, e.size / 18)); }
      });
    }
    ctx.restore();
  }
  /* Erase fills: a shape with e.erase = { ids: [layers behind it], hide } cuts its own fill area out of exactly those layers (nothing else), without changing any of them.
     The canvas draws each target on its own sheet and punches the erasers out; the editor does the same with a mask made from the same shapes. */
  /* the area a shape covers for erasing and clipping: its fill, or, for a line (open path, or a shape with no fill), the thickness of its outline */
  PL.areaOf = function (o) {
    var sw = o.sw > 0 && o.stroke ? o.sw : 0;
    if (o.open) {   // a line that comes back to where it began (a leaf, a loop) also covers the space inside it
      var pn = o.pn, loop = false; if (pn && pn.length > 2) { var f = pn[0], l = pn[pn.length - 1], gap = Math.hypot((f[0] - l[0]) * o.w, (f[1] - l[1]) * o.h); loop = gap <= Math.max(o.w, o.h) * 0.2 + (sw || 1) * 1.5; }
      return { fill: loop, stroke: sw || 1 };
    }
    if (PL.lineMode && PL.lineMode(o)) return { fill: !!o.fill, stroke: sw || 1 };
    if (!o.fill && sw) return { fill: true, stroke: sw };
    return { fill: true, stroke: 0 };
  };
  /* where a layer sits on the page, as a plain box (turned shapes get the box around them); used to tell what an eraser is covering */
  PL.boxOf = function (e) {
    var cx = e.x + e.w / 2, cy = e.y + e.h / 2, r = (e.rot || 0) * Math.PI / 180, c = Math.abs(Math.cos(r)), s = Math.abs(Math.sin(r)), m = (e.sw > 0 && e.stroke ? e.sw : 0), w = e.w * c + e.h * s + m * 2, h = e.w * s + e.h * c + m * 2;
    return { x1: cx - w / 2, y1: cy - h / 2, x2: cx + w / 2, y2: cy + h / 2 };
  };
  PL.overlaps = function (a, b) { var p = PL.boxOf(a), q = PL.boxOf(b); return p.x1 < q.x2 && p.x2 > q.x1 && p.y1 < q.y2 && p.y2 > q.y1; };
  /* e.erase = { auto: true, skip: [ids], add: [ids], hide }: the shape erases from every layer behind it that it covers, now and as it moves, except the ones skipped.
     (An older e.erase = { ids } erases only the listed layers.) */
  PL.erases = function (o, t) {
    var er = o.erase; if (!er || o === t) return false;
    if (er.auto) { if ((er.skip || []).indexOf(t.id) >= 0) return false; if ((er.add || []).indexOf(t.id) >= 0) return true; return PL.overlaps(o, t); }
    return !!(er.ids && er.ids.indexOf(t.id) >= 0);
  };
  PL.erasersFor = function (pg, t) {
    if (!pg || !t || t.type === 'adjust') return []; var at = -1; pg.els.forEach(function (o, i) { if (o.id === t.id) at = i; }); if (at < 0) return [];
    return pg.els.filter(function (o, i) { return i > at && !o.hidden && o.type === 'shape' && o.erase && PL.erases(o, t); });
  };
  /* Clipping (Ctrl+M): t.clip = the id of the shape underneath it; only the part of t that lies inside that shape shows (like trimming) */
  PL.clipOf = function (pg, t) {
    if (!pg || !t || !t.clip || t.type === 'adjust') return null; var at = -1, bi = -1, b = null; pg.els.forEach(function (o, i) { if (o.id === t.id) at = i; if (o.id === t.clip) { bi = i; b = o; } });   // by id, because a copy of a layer may be what gets drawn
    return b && b.type === 'shape' && !b.hidden && bi < at ? b : null;
  };
  PL.eraseMap = function (pg) { var m = {}; pg.els.forEach(function (t) { var l = PL.erasersFor(pg, t); if (l.length) m[t.id] = l; }); return m; };
  /* Intersect behaviour: a frame that other layers are clipped into is not drawn itself, only what overlaps it is (unless it is set to stay visible) */
  PL.clipHidden = function (pg, e) { return !!(pg && e && e.type === 'shape' && !e.clipKeep && pg.els.some(function (o) { return o.clip === e.id && !o.hidden; })); };
  PL.eraseHidden = function (e) { return !!(e.erase && e.erase.hide && (e.erase.auto || (e.erase.ids && e.erase.ids.length))); };
  PL.areaG = function (o, col) { var rd = function (n) { return +n.toFixed(3); }, ar = PL.areaOf(o); return '<g transform="translate(' + rd(o.x + o.w / 2) + ' ' + rd(o.y + o.h / 2) + ') rotate(' + rd(o.rot || 0) + ') scale(' + (o.flipX ? -1 : 1) + ' ' + (o.flipY ? -1 : 1) + ') translate(' + rd(-o.w / 2) + ' ' + rd(-o.h / 2) + ')"><path d="' + PL.shapeD(o) + '"' + (PL.evenOdd(o) ? ' fill-rule="evenodd"' : '') + ' fill="' + (ar.fill ? col : 'none') + '"' + (ar.stroke ? ' stroke="' + col + '" stroke-width="' + ar.stroke + '" stroke-linecap="round" stroke-linejoin="round"' : '') + '/></g>'; };
  PL.eraseCss = function (pg, t) {
    var er = PL.erasersFor(pg, t), cb = PL.clipOf(pg, t); if (!er.length && !cb) return ''; var m = 160, W = Math.ceil(t.w + 2 * m), H = Math.ceil(t.h + 2 * m), rd = function (n) { return +n.toFixed(3); };
    var outer = 'translate(' + rd(t.w / 2) + ' ' + rd(t.h / 2) + ') scale(' + (t.flipX ? -1 : 1) + ' ' + (t.flipY ? -1 : 1) + ') rotate(' + rd(-(t.rot || 0)) + ') translate(' + rd(-(t.x + t.w / 2)) + ' ' + rd(-(t.y + t.h / 2)) + ')';
    var shapeG = PL.areaG;
    var box = 'x="' + -m + '" y="' + -m + '" width="' + W + '" height="' + H + '"', body = '<rect ' + box + ' fill="' + (cb ? '#000' : '#fff') + '"/>';
    if (cb) body += '<g transform="' + outer + '">' + shapeG(cb, '#fff') + '</g>';
    if (er.length) body += '<g transform="' + outer + '">' + er.map(function (o) { return shapeG(o, '#000'); }).join('') + '</g>';
    var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="' + W + '" height="' + H + '" viewBox="' + -m + ' ' + -m + ' ' + W + ' ' + H + '"><defs><mask id="k" maskUnits="userSpaceOnUse" ' + box + '>' + body + '</mask></defs><rect ' + box + ' fill="#fff" mask="url(#k)"/></svg>';
    var u = 'url("data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg) + '")';
    return '-webkit-mask-image:' + u + ';mask-image:' + u + ';-webkit-mask-repeat:no-repeat;mask-repeat:no-repeat;-webkit-mask-size:' + W + 'px ' + H + 'px;mask-size:' + W + 'px ' + H + 'px;-webkit-mask-position:' + -m + 'px ' + -m + 'px;mask-position:' + -m + 'px ' + -m + 'px;-webkit-mask-clip:no-clip;mask-clip:no-clip;';
  };
  function drawEl(ctx, e, imgs) {
    if (PL.eraseHidden(e) || (PL._pg && PL.clipHidden(PL._pg, e))) return;
    var og = PL._pg && PL._pg.els.filter(function (o) { return o.id === e.id; })[0], same = og && og.x === e.x && og.y === e.y && (og.rot || 0) === (e.rot || 0) && og.w === e.w && og.h === e.h;   // only the layer drawn in its real place is erased or clipped
    var er = same && PL._er && PL._er[e.id], cb = same ? PL.clipOf(PL._pg, e) : null;
    if (((!er || !er.length) && !cb) || !ctx.getTransform) { drawEl0(ctx, e, imgs); return; }
    er = er || [];
    var cv = ctx.canvas, tr = ctx.getTransform(), tmp = document.createElement('canvas'); tmp.width = cv.width; tmp.height = cv.height; var tc = tmp.getContext('2d'); tc.setTransform(tr);
    drawEl0(tc, e, imgs);
    var sil = function (o) { tc.save(); tc.translate(o.x + o.w / 2, o.y + o.h / 2); tc.rotate(rad(o.rot || 0)); if (o.flipX || o.flipY) tc.scale(o.flipX ? -1 : 1, o.flipY ? -1 : 1); tc.translate(-o.w / 2, -o.h / 2); try { var pp = new Path2D(PL.shapeD(o)), ar = PL.areaOf(o); if (ar.fill) tc.fill(pp, PL.evenOdd(o) ? 'evenodd' : 'nonzero'); if (ar.stroke) { tc.strokeStyle = '#000'; tc.lineWidth = ar.stroke; tc.lineCap = 'round'; tc.lineJoin = 'round'; tc.stroke(pp); } } catch (x) { } tc.restore(); };
    if (cb) {   // the frame (its fill and its outline together) is drawn on its own sheet, then only what lies inside it is kept
      var fr = document.createElement('canvas'); fr.width = tmp.width; fr.height = tmp.height; var fc = fr.getContext('2d'); fc.setTransform(tr); fc.fillStyle = '#000';
      var tcSave = tc; tc = fc; sil(cb); tc = tcSave;
      tc.save(); tc.setTransform(1, 0, 0, 1, 0, 0); tc.globalCompositeOperation = 'destination-in'; tc.drawImage(fr, 0, 0); tc.restore();
    }
    tc.globalCompositeOperation = 'destination-out'; tc.globalAlpha = 1; tc.fillStyle = '#000';
    er.forEach(sil);
    ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(tmp, 0, 0); ctx.restore();
  }
  PL.drawEl = drawEl;
  PL.filterCss = function (f) { return 'brightness(' + (f.br == null ? 100 : f.br) + '%) contrast(' + (f.co == null ? 100 : f.co) + '%) saturate(' + (f.sa == null ? 100 : f.sa) + '%) grayscale(' + (f.gs || 0) + '%) blur(' + (f.bl || 0) + 'px) sepia(' + (f.se || 0) + '%)' + (f.hu ? ' hue-rotate(' + f.hu + 'deg)' : '') + (f.iv ? ' invert(' + f.iv + '%)' : ''); };
  PL.paintBg = function (ctx, pg) { var b = pg.bg || { t: 'solid', c: '#fff' }; ctx.fillStyle = b.t === 'grad' ? fillStyle(ctx, b, pg.w, pg.h) : b.c; ctx.fillRect(0, 0, pg.w, pg.h); };
  // a whole page as a canvas (scale 1 = the page's own pixels); images are loaded first
  /* safeText: a text element with safe:true keeps its words inside their box. Settings on the element: lines (most lines to show, the rest is cut with ...), fit (shrink the text until it fits the box, down to minsize),
     valign (top, middle or bottom: where the text sits in the box; text that is too tall spills the other way, so "bottom" lets it go up), grow (down, up or both: the box gets taller instead of spilling) and push (things that
     would be covered are moved out of the way). Shrinking comes first, then cutting at the line limit, then growing. It works on a copy of the page, so the design itself is never changed. */
  PL.safeLayout = function (pg) {
    if (!pg || !pg.els || !pg.els.some(function (e) { return e && e.type === 'text' && e.safe && !e.kd; })) return pg;
    var cv = document.createElement('canvas'), ctx = cv.getContext('2d'), els = pg.els.slice(), copied = {};
    function own(i) { if (!copied[i]) { els[i] = Object.assign({}, els[i]); copied[i] = 1; } return els[i]; }
    var order = []; pg.els.forEach(function (e, i) { if (e && e.type === 'text' && e.safe && !e.kd) order.push(i); });
    order.sort(function (a, b) { return (pg.els[a].y || 0) - (pg.els[b].y || 0); });
    order.forEach(function (i) {
      var e = own(i), txt = e.upper ? String(e.text == null ? '' : e.text).toUpperCase() : String(e.text == null ? '' : e.text);
      var w = Math.max(1, e.w || 1), boxH = Math.max(1, e.h || 1), size = Math.max(1, e.size || 16), lhk = e.lh || 1.2;
      var maxL = e.lines > 0 ? Math.floor(e.lines) : 1e9, minS = e.minsize > 0 ? e.minsize : Math.max(6, Math.round(size * 0.4));
      function setFont(sz) { ctx.font = PL.fontCss({ italic: e.italic, bold: e.bold, size: sz, font: e.font }); if ('letterSpacing' in ctx) ctx.letterSpacing = (e.ls || 0) + 'px'; }
      function measure(sz) { setFont(sz); var ls = wrap(ctx, txt, w); return { lines: ls, h: ls.length * sz * lhk }; }
      var m = measure(size);
      if (e.fit) { while (size > minS && !(m.lines.length <= maxL && m.h <= boxH + 0.5)) { size = Math.max(minS, size - 1); m = measure(size); } }
      var lines = m.lines;
      if (lines.length > maxL) {
        lines = lines.slice(0, maxL);
        if (e.ellipsis !== false) { setFont(size); var last = lines[maxL - 1].replace(/\s+$/, ''); while (last && ctx.measureText(last + '…').width > w) { var sp = last.lastIndexOf(' '); last = (sp > 0 ? last.slice(0, sp) : last.slice(0, -1)).replace(/\s+$/, ''); } lines[maxL - 1] = last + '…'; }
      }
      var lh = size * lhk, need = lines.length * lh, baseY = e.y || 0, baseH = boxH, extra = 0;
      if (e.grow && need > boxH + 0.5) {
        extra = need - boxH;
        if (e.grow === 'up') e.y = baseY - extra; else if (e.grow === 'both') e.y = baseY - extra / 2;
        boxH = need;
        if (e.push) {
          var bx0 = e.x || 0, bx1 = bx0 + w, upShare = e.grow === 'up' ? extra : e.grow === 'both' ? extra / 2 : 0, downShare = e.grow === 'down' ? extra : e.grow === 'both' ? extra / 2 : 0;
          els.forEach(function (o, j) {
            if (j === i || !o || o.hidden || o.type === 'adjust') return;
            var ox0 = o.x || 0, ox1 = ox0 + (o.w || 0); if (Math.min(ox1, bx1) - Math.max(ox0, bx0) <= 0) return;
            if (downShare && (o.y || 0) >= baseY + baseH - 1) own(j).y = (o.y || 0) + downShare;
            else if (upShare && (o.y || 0) + (o.h || 0) <= baseY + 1) own(j).y = (o.y || 0) - upShare;
          });
        }
      }
      var off = e.valign === 'middle' ? (boxH - need) / 2 : e.valign === 'bottom' ? boxH - need : 0;   // too tall for the box? the number is negative and the text spills the other way
      e.size = size; e.text = lines.join('\n'); e.y = (e.y || 0) + off; e.h = need;
    });
    return Object.assign({}, pg, { els: els });
  };
  PL.renderPage = async function (pg, scale, imgSrc) {
    pg = PL.safeLayout(pg);
    var cv = document.createElement('canvas'); cv.width = Math.max(1, Math.round(pg.w * scale)); cv.height = Math.max(1, Math.round(pg.h * scale));
    var ctx = cv.getContext('2d'); ctx.scale(scale, scale);
    var imgs = {};

    for (var j = 0; j < pg.els.length; j++) { var t = pg.els[j]; if (t.type === 'text' && t.kd && window.KDText) { try { imgs[t.id] = await KDText.raster(String(t.upper ? String(t.text).toUpperCase() : t.text), { w: t.w, size: t.size, color: t.color, font: PL.fontStack(t.font), bold: t.bold, italic: t.italic, align: t.align, lh: t.lh || 1.2, scale: Math.max(1, Math.min(3, scale)) }); } catch (x) { /* falls back to plain text */ } } }
    for (var jj = 0; jj < pg.els.length; jj++) {
      var t2 = pg.els[jj];
      if (t2.type === 'image' && !imgs[t2.id]) { var isrc = t2.src || (imgSrc ? (imgSrc(t2) || imgSrc(t2.img)) : null); if (isrc) { try { imgs[t2.id] = await PL.loadImg(t2.src ? t2.id : (t2.img || t2.id), isrc); } catch (x) { } } }
      else if (t2.type === 'chip' && PL.chipParts) { var ps = PL.chipParts(t2); for (var q = 0; q < ps.length; q++) if (ps[q].type === 'image' && ps[q].src) { try { imgs[ps[q].id] = await PL.loadImg(ps[q].id, ps[q].src); } catch (x) { } } }
    }
    PL._er = PL.eraseMap(pg); PL._pg = pg;
    PL.paintBg(ctx, pg);
    var iso = PL.isoPlan && PL.isoPlan(pg);   // blend modes only mix inside their own group
    if (PL.adjPlan && pg.els.some(function (e) { return e.type === 'adjust'; })) PL.adjDraw(ctx, PL.adjPlan(pg), imgs, pg, scale, drawEl); else if (iso) PL.isoDraw(ctx, iso, imgs, scale, drawEl, pg); else pg.els.forEach(function (e) { if (!e.hidden && e.type !== 'adjust') drawEl(ctx, e, imgs); });
    PL._er = null; PL._pg = null;
    return cv;
  };
  PL.FONTS = [
    ['Inter', '"Inter","Helvetica Neue",Helvetica,Arial,system-ui,sans-serif'], ['Georgia', 'Georgia,"Times New Roman",serif'], ['Palatino', '"Palatino Linotype",Palatino,"Book Antiqua",serif'],
    ['Impact', 'Impact,"Arial Narrow Bold",sans-serif'], ['Trebuchet', '"Trebuchet MS",Verdana,sans-serif'], ['Verdana', 'Verdana,Geneva,sans-serif'], ['Futura', 'Futura,"Century Gothic","Trebuchet MS",sans-serif'],
    ['Didot', 'Didot,"Bodoni MT","Times New Roman",serif'], ['Optima', 'Optima,Candara,"Segoe UI",sans-serif'], ['Baskerville', 'Baskerville,"Baskerville Old Face",Georgia,serif'], ['Courier', '"Courier New",Courier,monospace'],
    ['Rounded', 'ui-rounded,"SF Pro Rounded","Arial Rounded MT Bold",Nunito,system-ui,sans-serif'], ['Handwriting', '"Bradley Hand","Segoe Print","Comic Sans MS",cursive'], ['Marker', '"Marker Felt","Chalkboard SE","Comic Sans MS",cursive'],
    ['Kubasta', 'Kubasta,"Trebuchet MS",sans-serif'], ['Monogram', 'Monogram,"Courier New",monospace'], ['Dyslexic', 'OpenDyslexic,"Comic Sans MS",sans-serif'], ['Iosevka', '"Iosevka Term",ui-monospace,Menlo,monospace']
  ];
  if (window.RadiiFonts) RadiiFonts.attach(PL.FONTS);
})();
