/* Pally SVG: Open SVG (a new design from the file) and Import SVG (puts the file into the design you are working on as a group).
   Written for Pally: the file is read with the browser's own XML reader, then every piece becomes a normal Pally element
   (shapes, paths, text, pictures, gradients), with <g> groups kept as nested Pally groups. Uncopyright. */
(function () {
  'use strict';
  var P = window.Palette, PL = window.PL, X = window.PallyPro; if (!P || !PL) return;
  /* ---------- small helpers ---------- */
  var M_ID = [1, 0, 0, 1, 0, 0];
  function mul(m, n) { return [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]]; }
  function ap(m, x, y) { return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]; }
  function lin(m, x, y) { return [m[0] * x + m[2] * y, m[1] * x + m[3] * y]; }
  function nums(s) { return ((s || '').match(/-?\d*\.?\d+(?:e[-+]?\d+)?/gi) || []).map(parseFloat); }
  function parseTransform(s) {
    var m = M_ID, re = /(matrix|translate|scale|rotate|skewX|skewY)\s*\(([^)]*)\)/g, t; if (!s) return m;
    while ((t = re.exec(s))) {
      var a = nums(t[2]), n;
      if (t[1] === 'matrix' && a.length >= 6) n = a.slice(0, 6);
      else if (t[1] === 'translate') n = [1, 0, 0, 1, a[0] || 0, a[1] || 0];
      else if (t[1] === 'scale') n = [a[0], 0, 0, a.length > 1 ? a[1] : a[0], 0, 0];
      else if (t[1] === 'rotate') { var r = (a[0] || 0) * Math.PI / 180, c = Math.cos(r), sn = Math.sin(r); n = [c, sn, -sn, c, 0, 0]; if (a.length >= 3) n = mul(mul([1, 0, 0, 1, a[1], a[2]], n), [1, 0, 0, 1, -a[1], -a[2]]); }
      else if (t[1] === 'skewX') n = [1, 0, Math.tan((a[0] || 0) * Math.PI / 180), 1, 0, 0];
      else n = [1, Math.tan((a[0] || 0) * Math.PI / 180), 0, 1, 0, 0];
      m = mul(m, n);
    }
    return m;
  }
  function len(v, ref, dflt) { if (v == null || v === '') return dflt; v = String(v).trim(); var n = parseFloat(v); if (isNaN(n)) return dflt; if (/%$/.test(v)) return ref ? n / 100 * ref : dflt; if (/mm$/.test(v)) return n * 3.7795; if (/cm$/.test(v)) return n * 37.795; if (/in$/.test(v)) return n * 96; if (/pt$/.test(v)) return n * 4 / 3; if (/pc$/.test(v)) return n * 16; if (/em$/.test(v)) return n * 16; return n; }
  var cc = null;
  function rgbOf(str) {
    if (!cc) cc = document.createElement('canvas').getContext('2d'); cc.fillStyle = '#010203'; cc.fillStyle = str; var v = cc.fillStyle;
    if (v === '#010203' && !/^#?010203$/i.test(str)) { cc.fillStyle = '#040506'; cc.fillStyle = str; v = cc.fillStyle; if (v === '#040506') return null; }
    if (v[0] === '#') return [parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16), 1];
    var m = /rgba?\(([^)]+)\)/.exec(v); if (!m) return null; var p = m[1].split(',').map(parseFloat); return [p[0], p[1], p[2], p.length > 3 ? p[3] : 1];
  }
  function hex2(n) { n = Math.max(0, Math.min(255, Math.round(n))); return (n < 16 ? '0' : '') + n.toString(16); }
  function colorOf(str, alpha) {
    var c = rgbOf(str); if (!c) return null; var a = c[3] * (alpha == null ? 1 : alpha);
    return a >= 0.999 ? '#' + hex2(c[0]) + hex2(c[1]) + hex2(c[2]) : 'rgba(' + Math.round(c[0]) + ',' + Math.round(c[1]) + ',' + Math.round(c[2]) + ',' + +a.toFixed(3) + ')';
  }
  /* ---------- paths ---------- */
  function node(x, y) { return { x: x, y: y, ox: 0, oy: 0, ix: 0, iy: 0 }; }
  function pathSubs(d) {
    var tok = (d || '').match(/[MLHVCSQTAZmlhvcsqtaz]|-?\d*\.?\d+(?:e[-+]?\d+)?/gi) || [], i = 0, cmd = '', cx = 0, cy = 0, sx = 0, sy = 0, subs = [], cur = null, lastC = null, lastQ = null;
    var num = function () { return parseFloat(tok[i++]); }, isNum = function () { return i < tok.length && !/^[A-Za-z]$/.test(tok[i]); }, flag = function () { var t = tok[i]; if (t != null && t.length > 1 && /^[01]/.test(t) && /^[01]+\d/.test(t) && false) return 0; return num(); };
    var begin = function (x, y) { cur = { nodes: [node(x, y)], closed: false }; subs.push(cur); cx = sx = x; cy = sy = y; };
    var seg = function (c1x, c1y, c2x, c2y, x, y) { var a = cur.nodes[cur.nodes.length - 1]; if (c1x != null) { a.ox = c1x - a.x; a.oy = c1y - a.y; var b = node(x, y); b.ix = x - c2x; b.iy = y - c2y; cur.nodes.push(b); } else cur.nodes.push(node(x, y)); cx = x; cy = y; };
    while (i < tok.length) {
      if (/^[A-Za-z]$/.test(tok[i])) cmd = tok[i++]; else if (!cmd) break; var rel = cmd === cmd.toLowerCase(), C = cmd.toUpperCase();
      if (C === 'Z') { if (cur) { cur.closed = true; var f = cur.nodes[0], l = cur.nodes[cur.nodes.length - 1]; if (cur.nodes.length > 1 && Math.hypot(f.x - l.x, f.y - l.y) < 1e-6) { f.ix = l.ix; f.iy = l.iy; cur.nodes.pop(); } } cx = sx; cy = sy; cur = null; lastC = lastQ = null; continue; }
      if (!cur && C !== 'M') begin(cx, cy);
      if (C === 'M') { var x = num(), y = num(); if (rel) { x += cx; y += cy; } begin(x, y); cmd = rel ? 'l' : 'L'; lastC = lastQ = null; continue; }
      if (C === 'L') { var x = num(), y = num(); if (rel) { x += cx; y += cy; } seg(null, 0, 0, 0, x, y); lastC = lastQ = null; }
      else if (C === 'H') { var x = num(); if (rel) x += cx; seg(null, 0, 0, 0, x, cy); lastC = lastQ = null; }
      else if (C === 'V') { var y = num(); if (rel) y += cy; seg(null, 0, 0, 0, cx, y); lastC = lastQ = null; }
      else if (C === 'C') { var a1 = num(), b1 = num(), a2 = num(), b2 = num(), x = num(), y = num(); if (rel) { a1 += cx; b1 += cy; a2 += cx; b2 += cy; x += cx; y += cy; } seg(a1, b1, a2, b2, x, y); lastC = [a2, b2]; lastQ = null; }
      else if (C === 'S') { var a2 = num(), b2 = num(), x = num(), y = num(); if (rel) { a2 += cx; b2 += cy; x += cx; y += cy; } var a1 = lastC ? 2 * cx - lastC[0] : cx, b1 = lastC ? 2 * cy - lastC[1] : cy; seg(a1, b1, a2, b2, x, y); lastC = [a2, b2]; lastQ = null; }
      else if (C === 'Q') { var qx = num(), qy = num(), x = num(), y = num(); if (rel) { qx += cx; qy += cy; x += cx; y += cy; } seg(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy), x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), x, y); lastQ = [qx, qy]; lastC = null; }
      else if (C === 'T') { var x = num(), y = num(); if (rel) { x += cx; y += cy; } var qx = lastQ ? 2 * cx - lastQ[0] : cx, qy = lastQ ? 2 * cy - lastQ[1] : cy; seg(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy), x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), x, y); lastQ = [qx, qy]; lastC = null; }
      else if (C === 'A') { var rx = num(), ry = num(), ph = num(), fa = flag(), fs = flag(), x = num(), y = num(); if (rel) { x += cx; y += cy; } if (!rx || !ry) seg(null, 0, 0, 0, x, y); else (window.PallyNode && PallyNode._arc ? PallyNode._arc(cx, cy, rx, ry, ph, fa, fs, x, y) : []).forEach(function (q) { seg(q[0], q[1], q[2], q[3], q[4], q[5]); }); lastC = lastQ = null; }
      else break;
      if (!isNum() && i >= tok.length) break;
    }
    return subs.filter(function (s) { return s.nodes.length > 1; });
  }
  var K = 0.5522847498;
  function ellipseSub(cx, cy, rx, ry) { var n = [node(cx, cy - ry), node(cx + rx, cy), node(cx, cy + ry), node(cx - rx, cy)]; n[0].ox = rx * K; n[0].ix = rx * K; n[1].oy = ry * K; n[1].iy = ry * K; n[2].ox = -rx * K; n[2].ix = -rx * K; n[3].oy = -ry * K; n[3].iy = -ry * K; return { nodes: n, closed: true }; }
  function rectSub(x, y, w, h, rx, ry) {
    if (!rx && !ry) return { nodes: [node(x, y), node(x + w, y), node(x + w, y + h), node(x, y + h)], closed: true };
    rx = Math.min(rx || ry, w / 2); ry = Math.min(ry || rx, h / 2); var n = [], k = K, add = function (px, py, ox, oy, ix, iy) { var q = node(px, py); q.ox = ox; q.oy = oy; q.ix = ix; q.iy = iy; n.push(q); };
    add(x + rx, y, 0, 0, rx * k, 0); add(x + w - rx, y, rx * k, 0, 0, 0); add(x + w, y + ry, 0, 0, 0, ry * k); add(x + w, y + h - ry, 0, ry * k, 0, 0); add(x + w - rx, y + h, 0, 0, -rx * k, 0); add(x + rx, y + h, -rx * k, 0, 0, 0); add(x, y + h - ry, 0, 0, 0, -ry * k); add(x, y + ry, 0, -ry * k, 0, 0);
    return { nodes: n, closed: true };
  }
  function xform(sub, m) { return { closed: sub.closed, nodes: sub.nodes.map(function (q) { var p = ap(m, q.x, q.y), o = lin(m, q.ox, q.oy), i = lin(m, q.ix, q.iy); return { x: p[0], y: p[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1] }; }) }; }
  function boundsOf(subs) {
    var x1 = 1e18, y1 = 1e18, x2 = -1e18, y2 = -1e18, add = function (x, y) { if (x < x1) x1 = x; if (x > x2) x2 = x; if (y < y1) y1 = y; if (y > y2) y2 = y; };
    subs.forEach(function (s) { var n = s.nodes, c = s.closed ? n.length : n.length - 1; for (var i = 0; i < n.length; i++) add(n[i].x, n[i].y); for (var j = 0; j < c; j++) { var a = n[j], b = n[(j + 1) % n.length]; if (a.ox || a.oy || b.ix || b.iy) for (var t = 1; t < 12; t++) { var u = t / 12, v = 1 - u; add(v * v * v * a.x + 3 * v * v * u * (a.x + a.ox) + 3 * v * u * u * (b.x - b.ix) + u * u * u * b.x, v * v * v * a.y + 3 * v * v * u * (a.y + a.oy) + 3 * v * u * u * (b.y - b.iy) + u * u * u * b.y); } } });
    return [x1, y1, x2, y2];
  }
  function pnOf(sub, x1, y1, w, h) { return sub.nodes.map(function (q) { var row = [(q.x - x1) / w, (q.y - y1) / h, q.ox / w, q.oy / h]; if (Math.abs(q.ix - q.ox) > 1e-9 || Math.abs(q.iy - q.oy) > 1e-9) row.push(q.ix / w, q.iy / h); return row; }); }
  /* ---------- the reader ---------- */
  function convert(text, opt) {
    opt = opt || {}; var doc = new DOMParser().parseFromString(text, 'image/svg+xml'), root = doc.documentElement;
    if (!root || root.nodeName.toLowerCase() !== 'svg' || doc.querySelector('parsererror')) throw new Error('That does not look like an SVG file');
    var byId = function (id) { try { return doc.querySelector('[id="' + String(id).replace(/"/g, '') + '"]'); } catch (e) { return null; } };
    var rules = []; [].forEach.call(doc.getElementsByTagName('style'), function (st) { var css = (st.textContent || '').replace(/\/\*[\s\S]*?\*\//g, ''), re = /([^{}@]+)\{([^}]*)\}/g, m; while ((m = re.exec(css))) rules.push([m[1].split(',').map(function (s) { return s.trim(); }).filter(Boolean), parseDecl(m[2])]); });
    function parseDecl(s) { var o = {}; (s || '').split(';').forEach(function (p) { var k = p.indexOf(':'); if (k > 0) o[p.slice(0, k).trim()] = p.slice(k + 1).replace(/!important/, '').trim(); }); return o; }
    var INH = ['fill', 'fill-opacity', 'fill-rule', 'stroke', 'stroke-width', 'stroke-opacity', 'stroke-dasharray', 'font-family', 'font-size', 'font-weight', 'font-style', 'text-anchor', 'color', 'visibility'], ALL = INH.concat(['opacity', 'display', 'stop-color', 'stop-opacity']);
    function styleOf(n, inh) {
      var s = {}; INH.forEach(function (k) { if (inh && inh[k] != null) s[k] = inh[k]; });
      ALL.forEach(function (k) { var v = n.getAttribute(k); if (v != null && v !== '') s[k] = v.trim(); });
      rules.forEach(function (r) { var hit = r[0].some(function (sel) { try { return n.matches(sel); } catch (e) { return false; } }); if (hit) Object.keys(r[1]).forEach(function (k) { s[k] = r[1][k]; }); });
      var inl = parseDecl(n.getAttribute('style')); Object.keys(inl).forEach(function (k) { s[k] = inl[k]; });
      if (s.fill === 'inherit' && inh) s.fill = inh.fill; return s;
    }
    var out = [], gp = {}, gn = {}, img = {}, skipped = {}, count = 0, MAX = 4000, uid = PL.uid;
    var skip = function (what) { skipped[what] = (skipped[what] || 0) + 1; };
    /* size */
    var vb = nums(root.getAttribute('viewBox')), W = len(root.getAttribute('width'), 0, 0), H = len(root.getAttribute('height'), 0, 0), vx = 0, vy = 0, vw, vh;
    if (vb.length === 4 && vb[2] > 0 && vb[3] > 0) { vx = vb[0]; vy = vb[1]; vw = vb[2]; vh = vb[3]; if (!W && !H) { W = vw; H = vh; } else if (!W) W = H * vw / vh; else if (!H) H = W * vh / vw; }
    else { vw = W || 300; vh = H || 150; W = vw; H = vh; }
    var sc = Math.min(W / vw, H / vh), m0 = mul([1, 0, 0, 1, (W - vw * sc) / 2, (H - vh * sc) / 2], mul([sc, 0, 0, sc, 0, 0], [1, 0, 0, 1, -vx, -vy]));
    if (opt.matrix) m0 = mul(opt.matrix, m0);
    /* gradients */
    function gradAttr(g, k) { var n = g, d = 0; while (n && d++ < 10) { var v = n.getAttribute(k); if (v != null && v !== '') return v; var h = n.getAttribute('href') || n.getAttribute('xlink:href'); n = h && h[0] === '#' ? byId(h.slice(1)) : null; } return null; }
    function gradStops(g) { var n = g, d = 0; while (n && d++ < 10) { var st = [].filter.call(n.children, function (c) { return c.nodeName.toLowerCase() === 'stop'; }); if (st.length) return st.map(function (s) { var cs = styleOf(s, null), off = cs.offset != null ? cs.offset : s.getAttribute('offset'), o = len(off, 1, 0); if (/%$/.test(String(off || ''))) o = parseFloat(off) / 100; o = Math.max(0, Math.min(1, o || 0)); var col = colorOf(cs['stop-color'] || '#000', cs['stop-opacity'] != null ? parseFloat(cs['stop-opacity']) : 1) || '#000000'; return [o, col]; }); var h = n.getAttribute('href') || n.getAttribute('xlink:href'); n = h && h[0] === '#' ? byId(h.slice(1)) : null; } return []; }
    function paintOf(val, alpha, box, m, ink) {
      if (val == null || val === 'none' || val === 'transparent') return null; val = String(val).trim();
      if (val === 'currentColor') val = ink || '#000000';
      var u = /^url\(\s*['"]?#([^'")]+)['"]?\s*\)/.exec(val);
      if (u) {
        var g = byId(u[1]); if (!g) { var f = /\)\s*(\S+)/.exec(val); return f ? colorOf(f[1], alpha) : null; } var tag = g.nodeName.toLowerCase(), stops = gradStops(g);
        if (tag === 'pattern' || !stops.length) { skip('patterns became a flat color'); return stops.length ? stops[0][1] : '#999999'; }
        if (alpha != null && alpha < 1) stops = stops.map(function (s) { var c = rgbOf(s[1]); return [s[0], 'rgba(' + c[0] + ',' + c[1] + ',' + c[2] + ',' + +(c[3] * alpha).toFixed(3) + ')']; });
        var obb = gradAttr(g, 'gradientUnits') !== 'userSpaceOnUse', w = Math.max(1e-6, box[2] - box[0]), h = Math.max(1e-6, box[3] - box[1]), gt = parseTransform(gradAttr(g, 'gradientTransform') || ''), res;
        if (tag === 'lineargradient') {
          var x1 = len(gradAttr(g, 'x1'), obb ? 1 : vw, 0), y1 = len(gradAttr(g, 'y1'), obb ? 1 : vh, 0), x2 = len(gradAttr(g, 'x2'), obb ? 1 : vw, obb ? 1 : vw), y2 = len(gradAttr(g, 'y2'), obb ? 1 : vh, 0), dx, dy;
          if (/%$/.test(gradAttr(g, 'x2') || '')) x2 = parseFloat(gradAttr(g, 'x2')) / 100 * (obb ? 1 : vw);
          if (obb) { var p1 = ap(gt, x1, y1), p2 = ap(gt, x2, y2); dx = (p2[0] - p1[0]) * w; dy = (p2[1] - p1[1]) * h; } else { var q1 = ap(mul(m, gt), x1, y1), q2 = ap(mul(m, gt), x2, y2); dx = q2[0] - q1[0]; dy = q2[1] - q1[1]; }
          if (!dx && !dy) dx = 1; var ang = Math.round(((Math.atan2(dx, -dy) * 180 / Math.PI) % 360 + 360) % 360);
          res = { a: ang, c1: stops[0][1], c2: stops[stops.length - 1][1], stops: stops };
        } else {
          var cx = len(gradAttr(g, 'cx'), obb ? 1 : vw, obb ? 0.5 : vw / 2), cy = len(gradAttr(g, 'cy'), obb ? 1 : vh, obb ? 0.5 : vh / 2), r = len(gradAttr(g, 'r'), obb ? 1 : Math.hypot(vw, vh) / Math.SQRT2, obb ? 0.5 : Math.hypot(vw, vh) / Math.SQRT2 / 2), p0, p1, rr;
          if (/%$/.test(gradAttr(g, 'cx') || '')) cx = parseFloat(gradAttr(g, 'cx')) / 100 * (obb ? 1 : vw); if (/%$/.test(gradAttr(g, 'cy') || '')) cy = parseFloat(gradAttr(g, 'cy')) / 100 * (obb ? 1 : vh); if (/%$/.test(gradAttr(g, 'r') || '')) r = parseFloat(gradAttr(g, 'r')) / 100 * (obb ? 1 : Math.hypot(vw, vh) / Math.SQRT2);
          if (obb) { var c0 = ap(gt, cx, cy); p0 = [c0[0], c0[1]]; p1 = [c0[0] + r, c0[1]]; rr = h / w; } else { var c1p = ap(mul(m, gt), cx, cy), sc2 = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) || 1, rp = r * sc2; p0 = [(c1p[0] - box[0]) / w, (c1p[1] - box[1]) / h]; p1 = [p0[0] + rp / w, p0[1]]; rr = 1; }
          res = { kind: 'radial', a: 135, c1: stops[0][1], c2: stops[stops.length - 1][1], stops: stops, p0: p0, p1: p1, rr: +rr.toFixed(4) };
        }
        if (gradAttr(g, 'spreadMethod') && gradAttr(g, 'spreadMethod') !== 'pad') skip('gradient repeats became plain gradients');
        return res;
      }
      return colorOf(val, alpha);
    }
    var fonts = (PL.FONTS || []).map(function (f) { return f[0]; });
    function fontOf(fam) { var parts = String(fam || '').split(',').map(function (s) { return s.replace(/["']/g, '').trim(); }); for (var i = 0; i < parts.length; i++) { var hit = fonts.filter(function (f) { return f.toLowerCase() === parts[i].toLowerCase(); })[0]; if (hit) return hit; if (/^(serif|georgia|times)/i.test(parts[i])) return 'Georgia'; if (/^(monospace|courier)/i.test(parts[i])) return 'Courier'; } return 'Inter'; }
    var mctx = null; function measure(text, size, bold, italic, font) { if (!mctx) mctx = document.createElement('canvas').getContext('2d'); mctx.font = (italic ? 'italic ' : '') + (bold ? '700 ' : '400 ') + size + 'px ' + ((PL.fontStack && PL.fontStack(font)) || 'Inter, sans-serif'); return mctx.measureText(text).width; }
    function dashOf(s, k) { var v = s['stroke-dasharray']; if (!v || v === 'none') return null; var a = nums(v); return a.length ? (a[0] <= (parseFloat(s['stroke-width']) || 1) * 1.2 ? 'dotted' : 'dashed') : null; }
    /* the walk */
    var curClip = null, curBlur = 0, clipMade = {};
    /* a clipPath becomes one hidden shape right underneath the clipped piece: Pally's own clipping (Ctrl+M) then trims the piece to it */
    function clipShape(cp, m, gid) {
      var key = cp.getAttribute('id') + '|' + m.map(function (v) { return +v.toFixed(4); }).join(','); if (clipMade[key]) return clipMade[key].el;
      if ((cp.getAttribute('clipPathUnits') || '') === 'objectBoundingBox') { skip('clips that depend on the shape size were ignored'); return null; }
      var subs = [], ctr = parseTransform(cp.getAttribute('transform')), add = function (list, tm) { list.forEach(function (q) { subs.push(xform(q, tm)); }); };
      [].forEach.call(cp.children, function (c) {
        var tag = c.nodeName.toLowerCase().replace(/^.*:/, ''), tm = mul(mul(m, ctr), parseTransform(c.getAttribute('transform'))), f = function (k, d) { return len(c.getAttribute(k), k === 'x' || k === 'width' || k === 'cx' || k === 'rx' ? vw : vh, d); }, l = null;
        if (tag === 'path') l = pathSubs(c.getAttribute('d'));
        else if (tag === 'rect') { var w = f('width', 0), h = f('height', 0); if (w > 0 && h > 0) { var rx = c.getAttribute('rx') != null ? f('rx', 0) : null, ry = c.getAttribute('ry') != null ? f('ry', 0) : null; if (rx == null) rx = ry || 0; if (ry == null) ry = rx; l = [rectSub(f('x', 0), f('y', 0), w, h, rx, ry)]; } }
        else if (tag === 'circle' || tag === 'ellipse') { var rx2 = tag === 'circle' ? f('r', 0) : f('rx', 0), ry2 = tag === 'circle' ? rx2 : f('ry', 0); if (rx2 > 0 && ry2 > 0) l = [ellipseSub(f('cx', 0), f('cy', 0), rx2, ry2)]; }
        else if (tag === 'polygon' || tag === 'polyline') { var pts = nums(c.getAttribute('points')), nn = []; for (var i = 0; i + 1 < pts.length; i += 2) nn.push(node(pts[i], pts[i + 1])); if (nn.length > 2) l = [{ nodes: nn, closed: true }]; }
        if (l) l.forEach(function (q) { q.closed = true; }), add(l, tm);
      });
      if (!subs.length) return null;
      var bb = boundsOf(subs), x1 = bb[0], y1 = bb[1], w = Math.max(1, bb[2] - bb[0]), h = Math.max(1, bb[3] - bb[1]), e;
      if (subs.length > 1) e = PL.T.shape('compound', x1, y1, w, h, null, { subs: subs.map(function (q) { return pnOf(q, x1, y1, w, h); }), open: false });
      else e = PL.T.shape('path', x1, y1, w, h, null, { pn: pnOf(subs[0], x1, y1, w, h), open: false });
      e.fill = '#000000'; e.stroke = null; e.sw = 0; e.name = 'clip ' + (cp.getAttribute('id') || '').slice(0, 30); if (gid) e.g = gid;
      clipMade[key] = { el: e, used: false }; return e;
    }
    function emit(e, gid) {
      if (count++ > MAX) { skip('shapes past the first ' + MAX); return; } if (gid) e.g = gid;
      if (curClip) {
        var ce = clipShape(curClip.node, curClip.m, gid);
        if (ce) {
          var plain = e.type === 'shape' && (!e.stroke || !(e.sw > 0)) && e.fill && window.PallyBool && window.PallyOffset, cut = null;
          if (plain) { try { cut = window.PallyBool.apply('intersect', [e, ce]); } catch (er) { cut = null; } }
          if (cut && cut.empty) return;
          if (cut) { cut.name = e.name; if (e.g) cut.g = e.g; if (e.fxs) cut.fxs = e.fxs; e = cut; }
          else { var rec = clipMade[Object.keys(clipMade).filter(function (k) { return clipMade[k].el === ce; })[0]]; if (rec && !rec.used) { rec.used = true; out.push(ce); } e.clip = ce.id; }
        }
      }
      if (curBlur > 0) e.fxs = (e.fxs || []).concat([{ k: 'blur', on: true, r: +curBlur.toFixed(2) }]);
      out.push(e);
    }
    function clipOfNode(n, s) { var v = n.getAttribute('clip-path') || s['clip-path']; var u = v && /url\(\s*['"]?#([^'")]+)/.exec(v); var t = u && byId(u[1]); return t && /clippath$/i.test(t.nodeName) ? t : null; }
    function blurOfNode(n, s, scl) {
      var v = n.getAttribute('filter') || s.filter; if (!v || v === 'none') return -1; var u = /url\(\s*['"]?#([^'")]+)/.exec(v), f = u && byId(u[1]); if (!f) return -1;
      var g = f.getElementsByTagName('feGaussianBlur')[0], r = 0; if (g) { var a = nums(g.getAttribute('stdDeviation')); r = (a[0] || 0) * scl; }
      if (f.children.length > (g ? 1 : 0)) skip('some filter effects other than blur were ignored'); return r;
    }
    function newGroup(n, parent) { var id = uid(); if (parent) gp[id] = parent; var nm = n.getAttribute('inkscape:label') || n.getAttribute('id'); if (nm) gn[id] = nm.slice(0, 40); return id; }
    function fillStroke(e, s, box, m, op, node) {
      var fo = s['fill-opacity'] != null ? parseFloat(s['fill-opacity']) : 1, so = s['stroke-opacity'] != null ? parseFloat(s['stroke-opacity']) : 1, ink = s.color ? colorOf(s.color) : '#000000';
      var fv = s.fill == null ? '#000000' : s.fill, fill = paintOf(fv, fo, box, m, ink), stroke = paintOf(s.stroke, so, box, m, ink), scl = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) || 1, sw = stroke ? len(s['stroke-width'], vw, 1) * scl : 0;
      e.fill = fill; e.stroke = stroke && typeof stroke === 'string' ? stroke : (stroke ? stroke.c1 : null); e.sw = e.stroke ? Math.max(0.1, +sw.toFixed(2)) : 0; var dsh = dashOf(s); if (dsh && e.stroke) e.dash = dsh; if (op < 1) e.opacity = +op.toFixed(3);
      var nm = node.getAttribute('inkscape:label') || node.getAttribute('id'); if (nm) e.name = nm.slice(0, 40); return e;
    }
    /* Pally draws the outline of a filled shape OUTSIDE its edge, but an SVG outline is centered on the edge: a filled box is pulled in by half the outline so it lands in the same place */
    function inset(e) { if (e.fill && e.stroke && e.sw > 0) { var d = Math.min(e.sw / 2, Math.min(e.w, e.h) / 2 - 0.5); if (d > 0) { e.x += d; e.y += d; e.w -= 2 * d; e.h -= 2 * d; if (e.radius) e.radius = Math.max(0, +(e.radius - d).toFixed(2)); } } return e; }
    /* a filled path with an outline becomes the fill and, above it, a centered outline (a pair in one group) */
    function splitOut(e, gid, op) {
      if (!(e.fill && e.stroke && e.sw > 0) || op < 0.999) { emit(e, gid); return; }
      var g2 = uid(); if (gid) gp[g2] = gid; gn[g2] = (e.name || 'Path').slice(0, 40);
      var ol = JSON.parse(JSON.stringify(e)); ol.id = uid(); ol.fill = null; ol.name = (e.name || 'Path').slice(0, 30) + ' outline';
      e.stroke = null; e.sw = 0; delete e.dash;
      emit(e, g2); emit(ol, g2);
    }
    function shapeEl(n, s, m, op, gid) {
      var tag = n.nodeName.toLowerCase(), a = m[0], b = m[1], c = m[2], d = m[3], sx = Math.hypot(a, b), sy = Math.hypot(c, d), det = a * d - b * c, skew = sx && sy ? (a * c + b * d) / (sx * sy) : 1, native = Math.abs(skew) < 1e-3 && det > 0, rot = Math.atan2(b, a) * 180 / Math.PI;
      var f = function (k, dflt) { return len(n.getAttribute(k), k === 'x' || k === 'width' || k === 'cx' || k === 'rx' ? vw : vh, dflt); };
      if (tag === 'rect') {
        var x = f('x', 0), y = f('y', 0), w = f('width', 0), h = f('height', 0); if (!(w > 0 && h > 0)) return; var rx = n.getAttribute('rx') != null ? f('rx', 0) : null, ry = n.getAttribute('ry') != null ? f('ry', 0) : null; if (rx == null) rx = ry || 0; if (ry == null) ry = rx;
        if (native && Math.abs(rx * sx - ry * sy) < 0.01) { var ce = ap(m, x + w / 2, y + h / 2), W2 = w * sx, H2 = h * sy, e = PL.T.shape(rx ? 'round' : 'rect', ce[0] - W2 / 2, ce[1] - H2 / 2, W2, H2, null, { rot: +rot.toFixed(3), radius: +(Math.min(rx * sx, W2 / 2, H2 / 2)).toFixed(2) }); var bx = [ce[0] - W2 / 2, ce[1] - H2 / 2, ce[0] + W2 / 2, ce[1] + H2 / 2]; fillStroke(e, s, bx, m, op, n); inset(e); emit(e, gid); return; }
        pathEl(n, s, m, op, gid, [rectSub(x, y, w, h, rx, ry)]); return;
      }
      if (tag === 'circle' || tag === 'ellipse') {
        var cx = f('cx', 0), cy = f('cy', 0), rx2 = tag === 'circle' ? f('r', 0) : f('rx', 0), ry2 = tag === 'circle' ? rx2 : f('ry', 0); if (!(rx2 > 0 && ry2 > 0)) return;
        if (native) { var cc2 = ap(m, cx, cy), W3 = 2 * rx2 * sx, H3 = 2 * ry2 * sy, e2 = PL.T.shape('circle', cc2[0] - W3 / 2, cc2[1] - H3 / 2, W3, H3, null, { rot: +rot.toFixed(3) }); fillStroke(e2, s, [cc2[0] - W3 / 2, cc2[1] - H3 / 2, cc2[0] + W3 / 2, cc2[1] + H3 / 2], m, op, n); inset(e2); emit(e2, gid); return; }
        pathEl(n, s, m, op, gid, [ellipseSub(cx, cy, rx2, ry2)]); return;
      }
      var subs;
      if (tag === 'line') { subs = [{ nodes: [node(f('x1', 0), f('y1', 0)), node(f('x2', 0), f('y2', 0))], closed: false }]; }
      else if (tag === 'polyline' || tag === 'polygon') { var pts = nums(n.getAttribute('points')), nn = []; for (var i = 0; i + 1 < pts.length; i += 2) nn.push(node(pts[i], pts[i + 1])); if (nn.length < 2) return; subs = [{ nodes: nn, closed: tag === 'polygon' }]; }
      else subs = pathSubs(n.getAttribute('d'));
      if (subs.length) pathEl(n, s, m, op, gid, subs);
    }
    function pathEl(n, s, m, op, gid, subsLocal) {
      var subs = subsLocal.map(function (q) { return xform(q, m); }), hasFill = !(s.fill === 'none') && !(s.fill == null && false);
      var fillOn = s.fill !== 'none' && s.fill !== 'transparent', strokeOn = !!s.stroke && s.stroke !== 'none' && s.stroke !== 'transparent' && !(parseFloat(s['stroke-width']) === 0);
      /* an open outline that also has a fill: the fill closes itself, but the stroke must stay open (a line, not a loop), so it becomes two pieces */
      var wasOpen = subs.map(function (q) { return !q.closed && q.nodes.length > 2 && fillOn && strokeOn; });
      if (fillOn) subs.forEach(function (q) { if (q.nodes.length > 2) q.closed = true; });
      var bb = boundsOf(subs), x1 = bb[0], y1 = bb[1], w = bb[2] - bb[0], h = bb[3] - bb[1]; if (w < 0.01) { x1 -= 0.5; w = 1; } if (h < 0.01) { y1 -= 0.5; h = 1; }
      var allClosed = subs.every(function (q) { return q.closed; }) && !wasOpen.some(Boolean);
      if (subs.length > 1 && fillOn && allClosed) {
        var e = PL.T.shape('compound', x1, y1, w, h, null, { subs: subs.map(function (q) { return pnOf(q, x1, y1, w, h); }), open: false }); fillStroke(e, s, [x1, y1, x1 + w, y1 + h], m, op, n); splitOut(e, gid, op); return;
      }
      subs.forEach(function (q, qi) {
        var b2 = boundsOf([q]), qx = b2[0], qy = b2[1], qw = b2[2] - b2[0], qh = b2[3] - b2[1]; if (qw < 0.01) { qx -= 0.5; qw = 1; } if (qh < 0.01) { qy -= 0.5; qh = 1; }
        var e2 = PL.T.shape('path', qx, qy, qw, qh, null, { pn: pnOf(q, qx, qy, qw, qh), open: !q.closed }); fillStroke(e2, s, [qx, qy, qx + qw, qy + qh], m, op, n);
        if (wasOpen[qi]) {
          e2.stroke = null; e2.sw = 0; delete e2.dash; emit(e2, gid);
          var e3 = PL.T.shape('path', qx, qy, qw, qh, null, { pn: pnOf(q, qx, qy, qw, qh), open: true }); fillStroke(e3, s, [qx, qy, qx + qw, qy + qh], m, op, n); e3.fill = null; if (e2.name) e3.name = e2.name + ' line'; emit(e3, gid); return;
        }
        if (e2.open) e2.fill = null; splitOut(e2, gid, op);
      });
    }
    function textEl(n, s, m, op, gid) {
      var size = len(s['font-size'], vh, 16), scl = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) || 1, px = size * scl, lines = [], cur = '', firstY = null, x0 = null, y0 = null;
      var walkT = function (t) { [].forEach.call(t.childNodes, function (c) { if (c.nodeType === 3) cur += c.textContent.replace(/\s+/g, ' '); else if (c.nodeType === 1 && /^(tspan|textpath|a)$/i.test(c.nodeName)) { var yy = c.getAttribute('y'); if (yy != null && firstY != null && parseFloat(yy) !== firstY && cur.trim()) { lines.push(cur); cur = ''; } if (yy != null && firstY == null) firstY = parseFloat(yy); if (x0 == null && c.getAttribute('x') != null) x0 = parseFloat(nums(c.getAttribute('x'))[0]); if (y0 == null && yy != null) y0 = parseFloat(nums(yy)[0]); walkT(c); } }); };
      var ya = n.getAttribute('y'); if (ya != null) { firstY = parseFloat(nums(ya)[0]); y0 = firstY; } if (n.getAttribute('x') != null) x0 = parseFloat(nums(n.getAttribute('x'))[0]); walkT(n); lines.push(cur); lines = lines.map(function (l) { return l.trim(); }).filter(function (l, i, a) { return l || i < a.length - 1; });
      var text = lines.join('\n').trim(); if (!text) return; var bold = /bold|[6-9]00/.test(s['font-weight'] || ''), italic = /italic|oblique/.test(s['font-style'] || ''), font = fontOf(s['font-family']), widest = Math.max.apply(null, lines.map(function (l) { return measure(l, px, bold, italic, font); })), w = Math.max(10, widest + 4), anchor = s['text-anchor'] || 'start', p = ap(m, x0 || 0, y0 || 0), rot = Math.atan2(m[1], m[0]) * 180 / Math.PI, h = px * 1.3 * lines.length;
      var left = anchor === 'middle' ? p[0] - w / 2 : anchor === 'end' ? p[0] - w : p[0];
      var e = PL.T.text(text, left, p[1] - px * 1.0, w, +px.toFixed(2), { bold: bold, italic: italic, font: font, align: anchor === 'middle' ? 'center' : anchor === 'end' ? 'right' : 'left', color: paintOf(s.fill == null ? '#000' : s.fill, s['fill-opacity'] != null ? parseFloat(s['fill-opacity']) : 1, [p[0], p[1], p[0] + w, p[1] + h], m, '#000') || '#000000', rot: +rot.toFixed(3) });
      if (typeof e.color !== 'string') e.color = e.color.c1 || '#000000'; e.h = h; if (op < 1) e.opacity = +op.toFixed(3); emit(e, gid);
    }
    function imageEl(n, s, m, op, gid) {
      var href = n.getAttribute('href') || n.getAttribute('xlink:href') || ''; if (!/^data:image\//i.test(href)) { skip('pictures that are not inside the file'); return; }
      var x = len(n.getAttribute('x'), vw, 0), y = len(n.getAttribute('y'), vh, 0), w = len(n.getAttribute('width'), vw, 0), h = len(n.getAttribute('height'), vh, 0); if (!(w > 0 && h > 0)) return;
      var sx = Math.hypot(m[0], m[1]), sy = Math.hypot(m[2], m[3]), ce = ap(m, x + w / 2, y + h / 2), id = uid(); img[id] = href;
      var e = { id: uid(), type: 'image', img: id, x: ce[0] - w * sx / 2, y: ce[1] - h * sy / 2, w: w * sx, h: h * sy, rot: +(Math.atan2(m[1], m[0]) * 180 / Math.PI).toFixed(3), opacity: op, radius: 0, filter: null }; emit(e, gid);
    }
    function walk(n, m, inh, gid, op0, depth) {
      if (depth > 60 || n.nodeType !== 1) return; var tag = n.nodeName.toLowerCase().replace(/^.*:/, '');
      if (/^(defs|symbol|clippath|mask|marker|pattern|lineargradient|radialgradient|style|script|title|desc|metadata|filter|foreignobject|namedview)$/.test(tag)) return;
      var s = styleOf(n, inh); if (s.display === 'none' || s.visibility === 'hidden') return;
      var tr = parseTransform(n.getAttribute('transform')), mm = mul(m, tr), op = op0 * (s.opacity != null ? Math.max(0, Math.min(1, parseFloat(s.opacity))) : 1);
      var prevClip = curClip, prevBlur = curBlur, ncp = clipOfNode(n, s);
      if (n.getAttribute('mask') || /mask\s*:/.test(n.getAttribute('style') || '')) skip('masks were ignored');
      if ((n.getAttribute('clip-path') || s['clip-path']) && !ncp && !/none/.test(n.getAttribute('clip-path') || s['clip-path'] || '')) skip('clips were ignored');
      if (ncp) { if (curClip) skip('clips inside clips: only the inner one is used'); curClip = { node: ncp, m: mm }; }
      var nbl = blurOfNode(n, s, Math.sqrt(Math.abs(mm[0] * mm[3] - mm[1] * mm[2])) || 1); if (nbl >= 0) curBlur = nbl;
      try {
      if (tag === 'g' || tag === 'a' || tag === 'switch' || tag === 'svg') {
        var mx = mm; if (tag === 'svg' && n !== root) mx = mul(mm, [1, 0, 0, 1, len(n.getAttribute('x'), vw, 0), len(n.getAttribute('y'), vh, 0)]);
        var gid2 = tag === 'g' && n.children.length ? newGroup(n, gid) : gid; [].forEach.call(n.children, function (c) { walk(c, mx, s, gid2, op, depth + 1); }); return;
      }
      if (tag === 'use') { var h = n.getAttribute('href') || n.getAttribute('xlink:href'), t = h && h[0] === '#' ? byId(h.slice(1)) : null; if (!t) return; var mu = mul(mm, [1, 0, 0, 1, len(n.getAttribute('x'), vw, 0), len(n.getAttribute('y'), vh, 0)]), gid3 = newGroup(n, gid); if (t.nodeName.toLowerCase() === 'symbol') [].forEach.call(t.children, function (c) { walk(c, mu, s, gid3, op, depth + 1); }); else walk(t, mu, s, gid3, op, depth + 1); return; }
      if (tag === 'text') { textEl(n, s, mm, op, gid); return; }
      if (tag === 'image') { imageEl(n, s, mm, op, gid); return; }
      if (/^(rect|circle|ellipse|line|polyline|polygon|path)$/.test(tag)) shapeEl(n, s, mm, op, gid);
      } finally { curClip = prevClip; curBlur = prevBlur; }
    }
    var inh0 = {}; walk(root, m0, inh0, null, 1, 0);
    /* wrap everything in one group (named after the file) and drop groups nobody lives in */
    var used = {}; out.forEach(function (e) { var g = e.g, n = 0; while (g && n++ < 60) { used[g] = 1; g = gp[g]; } });
    Object.keys(gp).forEach(function (g) { if (!used[g]) delete gp[g]; }); Object.keys(gn).forEach(function (g) { if (!used[g]) delete gn[g]; });
    var rootG = null; if (out.length > 1) { rootG = uid(); out.forEach(function (e) { if (!e.g) e.g = rootG; }); Object.keys(used).forEach(function (g) { if (!gp[g]) gp[g] = rootG; }); gn[rootG] = (opt.name || 'SVG').slice(0, 40); }
    return { w: Math.max(1, Math.round(W)), h: Math.max(1, Math.round(H)), els: out, gp: gp, gn: gn, img: img, skipped: skipped, rootG: rootG };
  }
  /* ---------- opening and importing ---------- */
  function say(t) { if (X && X.toast) X.toast(t); }
  function notes(r) { var k = Object.keys(r.skipped); return k.length ? ' (' + k.join(', ') + ')' : ''; }
  function openSvg(text, name) {
    var r = convert(text, { name: name }), k = Math.min(1, 6000 / Math.max(r.w, r.h)); if (k < 1) { r = convert(text, { name: name, matrix: [k, 0, 0, k, 0, 0] }); r.w = Math.round(r.w * k); r.h = Math.round(r.h * k); }
    if (!r.els.length) { say('Nothing in that SVG could be turned into shapes!'); return; }
    var pg = PL.page(r.w, r.h, { t: 'solid', c: '#ffffff' }, r.els); pg.gp = r.gp; pg.gn = r.gn;
    P.openDoc({ name: (name || 'SVG').replace(/\.svg$/i, '').slice(0, 60) || 'SVG', pages: [pg], cur: 0 }, r.img); say('Opened ' + (name || 'the SVG') + ' with ' + r.els.length + ' pieces!' + notes(r));
  }
  function importSvg(text, name) {
    var d = P.doc(), pg = d.pages[d.cur]; var probe = convert(text, { name: name }), w = probe.w, h = probe.h, u = Math.max(w, h), pm = Math.min(pg.w, pg.h), k = 1;
    if (u > Math.max(pg.w, pg.h) * 0.8) k = Math.max(pg.w, pg.h) * 0.8 / u; else if (u < pm * 0.2) k = pm * 0.4 / u;
    var ox = (pg.w - w * k) / 2, oy = (pg.h - h * k) / 2, r = convert(text, { name: name, matrix: [k, 0, 0, k, ox, oy] });
    if (!r.els.length) { say('Nothing in that SVG could be turned into shapes!'); return; }
    pg.gp = Object.assign(pg.gp || {}, r.gp); pg.gn = Object.assign(pg.gn || {}, r.gn);
    Object.keys(r.img).forEach(function (id) { P.IMG()[id] = r.img[id]; PL.loadImg(id, r.img[id]); });
    r.els.forEach(function (e) { pg.els.push(e); }); P.drawPage(); P.select(r.els.map(function (e) { return e.id; })); P.commit();
    say('Imported ' + (name || 'the SVG') + ' as a group of ' + r.els.length + ' pieces!' + notes(r));
  }
  function readFile(f, mode) { var fr = new FileReader(); fr.onload = function () { try { (mode === 'open' ? openSvg : importSvg)(String(fr.result), f.name); } catch (e) { say(e.message || 'That SVG did not work!'); } }; fr.readAsText(f); }
  var input = null;
  function pick(mode) { if (!input) { input = document.createElement('input'); input.type = 'file'; input.accept = '.svg,image/svg+xml'; input.hidden = true; document.body.appendChild(input); } input.value = ''; input.onchange = function () { if (input.files[0]) readFile(input.files[0], mode); }; input.click(); }
  window.PallySVG = { convert: convert, pick: pick, openText: openSvg, importText: importSvg };
  /* where the buttons live */
  function menu(a) {
    var html = '<h5>SVG</h5><p class="pro-none" style="margin-top:0">Pieces become normal Pally shapes, paths and text, and the file arrives as a group!</p><div class="pro-row"><button class="pro-go" id="svi">Import into this design</button></div><div class="pro-row"><button class="pro-go" id="svo">Open as a new design</button></div>';
    if (X && X.open) X.open(a, html, function (p) { p.querySelector('#svi').onclick = function () { X.closePop && X.closePop(); pick('import'); }; p.querySelector('#svo').onclick = function () { X.closePop && X.closePop(); pick('open'); }; });
  }
  if (X && X.btn) X.btn('auto', 'SVG', menu);
  document.addEventListener('drop', function (ev) { var f = ev.dataTransfer && ev.dataTransfer.files && ev.dataTransfer.files[0]; if (f && (/\.svg$/i.test(f.name) || f.type === 'image/svg+xml') && !$h()) { ev.preventDefault(); ev.stopPropagation(); readFile(f, 'import'); } }, true);
  function $h() { var h = document.getElementById('home'); return h && !h.hidden; }
  document.addEventListener('paste', function (ev) { var t = ev.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return; var txt = ev.clipboardData && ev.clipboardData.getData('text/plain'); if (txt && /^\s*(<\?xml[^>]*>\s*)?<svg[\s>]/i.test(txt) && !$h()) { ev.preventDefault(); ev.stopPropagation(); try { importSvg(txt, 'Pasted SVG'); } catch (e) { say(e.message); } } }, true);
  var ob = document.getElementById('open'); if (ob) ob.addEventListener('click', function (ev) { ev.stopImmediatePropagation(); menu2(ob); }, true);
  function menu2(btn) {
    var r = btn.getBoundingClientRect(), m = document.createElement('div'); m.className = 'ctxm'; m.style.cssText = 'position:fixed;z-index:99999;left:' + Math.min(r.left, innerWidth - 240) + 'px;top:' + (r.bottom + 6) + 'px;min-width:220px;padding:6px;border-radius:12px;background:var(--g3,#222);border:1px solid var(--g7,#444);display:grid;gap:2px';
    [['Open a design file', function () { document.getElementById('openfile').click(); }], ['Open an SVG as a new design', function () { pick('open'); }], ['Import an SVG into this design', function () { pick('import'); }]].forEach(function (it) { var b = document.createElement('button'); b.type = 'button'; b.textContent = it[0]; b.style.cssText = 'text-align:left;padding:9px 12px;border:0;border-radius:8px;background:transparent;color:inherit;font:inherit;cursor:pointer'; b.onmouseenter = function () { b.style.background = 'var(--g6,#333)'; }; b.onmouseleave = function () { b.style.background = 'transparent'; }; b.onclick = function () { m.remove(); it[1](); }; m.appendChild(b); });
    document.body.appendChild(m); setTimeout(function () { document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target)) { m.remove(); document.removeEventListener('pointerdown', off, true); } }, true); }, 0);
  }
})();
