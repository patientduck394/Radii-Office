/* Pally Keydown to Chip: draws a Keydown style (a chip, orb, badge, label...) with the real Keydown engine, reads what the browser decided about it
   (backgrounds, gradients, borders, shadows, the shine pieces, the text) and rebuilds it as separate Pally pieces inside one Chip element. Unlicense. */
(function () {
  'use strict';
  var PL = window.PL; if (!PL) return;
  var px = function (v) { var n = parseFloat(v); return isFinite(n) ? n : 0; };
  function splitTop(str, sep) { var out = [], d = 0, cur = ''; for (var i = 0; i < str.length; i++) { var c = str[i]; if (c === '(') d++; else if (c === ')') d--; if (c === sep && d === 0) { out.push(cur.trim()); cur = ''; } else cur += c; } if (cur.trim()) out.push(cur.trim()); return out; }
  var ccv = null, ccx = null, ccache = {};
  function rgba(c) {
    c = String(c); var m = /^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.%]+))?\s*\)$/.exec(c);
    if (m) { var a = m[4] == null ? 1 : (/%$/.test(m[4]) ? parseFloat(m[4]) / 100 : parseFloat(m[4])); return { r: +m[1], g: +m[2], b: +m[3], a: a }; }
    if (c === 'transparent') return { r: 0, g: 0, b: 0, a: 0 };
    if (ccache[c]) return ccache[c];
    // any other way of writing a color (color(srgb ...), oklch(...), names): let the browser convert it
    if (!ccx) { ccv = document.createElement('canvas'); ccv.width = ccv.height = 1; ccx = ccv.getContext('2d', { willReadFrequently: true }); }
    ccx.clearRect(0, 0, 1, 1); ccx.fillStyle = '#000'; ccx.fillStyle = c; ccx.fillRect(0, 0, 1, 1); var d = ccx.getImageData(0, 0, 1, 1).data, a2 = d[3] / 255;
    return ccache[c] = { r: d[0], g: d[1], b: d[2], a: a2 };
  }
  function hex2(n) { return ('0' + Math.round(Math.max(0, Math.min(255, n))).toString(16)).slice(-2); }
  function hexOf(c) { var o = rgba(c); return o ? '#' + hex2(o.r) + hex2(o.g) + hex2(o.b) : '#000000'; }
  function alphaOf(c) { var o = rgba(c); return o ? o.a : 1; }
  function clear(c) { var o = rgba(c); return !o || o.a < 0.004; }
  function css(c) { var o = rgba(c); if (!o) return c; return o.a >= 0.999 ? '#' + hex2(o.r) + hex2(o.g) + hex2(o.b) : 'rgba(' + Math.round(o.r) + ',' + Math.round(o.g) + ',' + Math.round(o.b) + ',' + +o.a.toFixed(3) + ')'; }
  var COLOR_RE = /^([a-zA-Z-]+\([^)]*\)|#[0-9a-fA-F]{3,8}|[a-zA-Z]+)\s*(.*)$/;
  /* ---- gradients ---- */
  function stopsOf(parts, len) {
    var st = parts.map(function (p) { var m = COLOR_RE.exec(p.trim()); if (!m) return null; var pos = null; (m[2] || '').split(/\s+/).filter(Boolean).forEach(function (t, i) { if (i) return; if (/%$/.test(t)) pos = parseFloat(t) / 100; else if (/px$/.test(t)) pos = parseFloat(t) / (len || 1); }); if (pos != null && !isFinite(pos)) pos = null; return [pos, css(m[1])]; }).filter(Boolean);
    if (st.length < 2) return null; if (st[0][0] == null) st[0][0] = 0; if (st[st.length - 1][0] == null) st[st.length - 1][0] = 1;
    for (var i = 1; i < st.length; i++) if (st[i][0] != null && st[i - 1][0] != null && st[i][0] < st[i - 1][0]) st[i][0] = st[i - 1][0];
    var i0 = 0; while (i0 < st.length) { if (st[i0][0] == null) { var j = i0; while (st[j][0] == null) j++; var a = st[i0 - 1][0], b = st[j][0]; for (var k = i0; k < j; k++) st[k][0] = a + (b - a) * (k - i0 + 1) / (j - i0 + 1); i0 = j; } i0++; }
    // a see-through stop borrows the color of its neighbor, because the browser mixes colors with transparency differently on a canvas
    st.forEach(function (s, i) { if (alphaOf(s[1]) < 0.004) { var nb = null; for (var d = 1; d < st.length && !nb; d++) { var a = st[i - d], b = st[i + d]; if (a && alphaOf(a[1]) >= 0.004) nb = a; else if (b && alphaOf(b[1]) >= 0.004) nb = b; } if (nb) { var o = rgba(nb[1]); s[1] = 'rgba(' + Math.round(o.r) + ',' + Math.round(o.g) + ',' + Math.round(o.b) + ',0)'; } } });
    return st.map(function (s) { return [+Math.max(0, Math.min(1, s[0])).toFixed(3), s[1]]; });
  }
  function parseGradient(layer, w, h) {
    var m = /^(repeating-)?(linear|radial|conic)-gradient\((.*)\)$/s.exec(layer.trim()); if (!m) return null; var kind = m[2], parts = splitTop(m[3], ',');
    if (kind === 'conic') { var cs = stopsOf(parts.filter(function (p, i) { return !(i === 0 && /^(from|at)\b/.test(p)); }), 1); return cs ? { solid: cs[0][1] } : null; }
    if (kind === 'linear') {
      var ang = 180, first = parts[0];
      if (/^to\s/.test(first)) { var d = first.replace(/^to\s+/, ''); ang = { 'top': 0, 'right': 90, 'bottom': 180, 'left': 270, 'top right': 45, 'right top': 45, 'bottom right': 135, 'right bottom': 135, 'bottom left': 225, 'left bottom': 225, 'top left': 315, 'left top': 315 }[d] || 180; parts.shift(); }
      else if (/^-?[\d.]+(deg|turn|rad|grad)$/.test(first)) { var v = parseFloat(first); ang = /turn$/.test(first) ? v * 360 : /rad$/.test(first) ? v * 180 / Math.PI : /grad$/.test(first) ? v * 0.9 : v; parts.shift(); }
      var r = ang * Math.PI / 180, len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r)), st = stopsOf(parts, len); if (!st) return null;
      return { a: Math.round(((ang % 360) + 360) % 360), c1: st[0][1], c2: st[st.length - 1][1], stops: st };
    }
    // radial
    var head = parts[0], shape = 'ellipse', size = 'farthest-corner', cx = w / 2, cy = h / 2, rx = null, ry = null;
    if (/^(circle|ellipse|closest|farthest|at\b|[\d.]+(px|%))/.test(head) && !COLOR_RE.test(head.replace(/^(circle|ellipse)/, '$1 ')) || /^(circle|ellipse|closest|farthest|at\b)/.test(head)) {
      parts.shift(); var atIdx = head.indexOf(' at '), pre = atIdx >= 0 ? head.slice(0, atIdx) : (/^at\b/.test(head) ? '' : head), pos = atIdx >= 0 ? head.slice(atIdx + 4) : (/^at\b/.test(head) ? head.slice(3) : '');
      if (/circle/.test(pre)) shape = 'circle'; var kw = /(closest-side|closest-corner|farthest-side|farthest-corner)/.exec(pre); if (kw) size = kw[1];
      var lens = pre.match(/[\d.]+(px|%)/g); if (lens) { rx = /%/.test(lens[0]) ? parseFloat(lens[0]) / 100 * w : parseFloat(lens[0]); ry = lens[1] ? (/%/.test(lens[1]) ? parseFloat(lens[1]) / 100 * h : parseFloat(lens[1])) : (shape === 'circle' ? rx : rx); if (!lens[1] && shape !== 'circle') ry = rx; }
      if (pos.trim()) { var pt = splitTop(pos.trim(), ' ').filter(Boolean), nm = { left: '0%', center: '50%', right: '100%', top: '0%', bottom: '100%' }; var X = nm[pt[0]] || pt[0], Y = pt[1] ? (nm[pt[1]] || pt[1]) : '50%'; if ((pt[0] === 'top' || pt[0] === 'bottom') && pt[1]) { Y = nm[pt[0]]; X = nm[pt[1]] || pt[1]; } cx = dimOf(X, w); cy = dimOf(Y, h); }
    }
    if (rx == null) {
      var l = cx, rr = w - cx, t = cy, b = h - cy, cs2 = Math.min(l, rr), cs3 = Math.min(t, b), fs = Math.max(l, rr), fs2 = Math.max(t, b);
      if (size === 'closest-side') { rx = shape === 'circle' ? Math.min(cs2, cs3) : cs2; ry = shape === 'circle' ? rx : cs3; }
      else if (size === 'farthest-side') { rx = shape === 'circle' ? Math.max(fs, fs2) : fs; ry = shape === 'circle' ? rx : fs2; }
      else if (size === 'closest-corner') { if (shape === 'circle') { rx = Math.hypot(cs2, cs3); ry = rx; } else { rx = cs2 * Math.SQRT2; ry = cs3 * Math.SQRT2; } }
      else { if (shape === 'circle') { rx = Math.hypot(fs, fs2); ry = rx; } else { rx = fs * Math.SQRT2; ry = fs2 * Math.SQRT2; } }
    }
    rx = Math.max(1, rx); ry = Math.max(1, ry || rx); var st2 = stopsOf(parts, rx); if (!st2) return null;
    return { kind: 'radial', a: 135, c1: st2[0][1], c2: st2[st2.length - 1][1], stops: st2, p0: [cx / w, cy / h], p1: [(cx + rx) / w, cy / h], rr: +(ry / rx).toFixed(4) };
  }
  /* ---- shadows ---- */
  function parseShadows(str) {
    if (!str || str === 'none') return []; var out = [];
    splitTop(str, ',').forEach(function (s) { var inset = /\binset\b/.test(s); s = s.replace(/\binset\b/, '').trim(); var cm = /([a-zA-Z-]+\([^)]*\)|#[0-9a-fA-F]{3,8})/.exec(s); if (!cm) return; var rest = s.replace(cm[1], '').trim().split(/\s+/).map(px); out.push({ inset: inset, x: rest[0] || 0, y: rest[1] || 0, b: rest[2] || 0, s: rest[3] || 0, c: hexOf(cm[1]), o: +alphaOf(cm[1]).toFixed(3) }); });
    return out;
  }
  /* repeating-linear-gradient(angle, a 0 4px, b 4px 8px) is one tile that repeats: turn it into a pattern fill */
  function repeatPattern(layer, w, h) {
    var m = /^repeating-linear-gradient\((.*)\)$/s.exec(layer.trim()); if (!m) return null; var parts = splitTop(m[1], ','), ang = 180, first = parts[0];
    if (/^to\s/.test(first)) { var d = first.replace(/^to\s+/, ''); ang = { 'top': 0, 'right': 90, 'bottom': 180, 'left': 270, 'top right': 45, 'right top': 45, 'bottom right': 135, 'right bottom': 135, 'bottom left': 225, 'left bottom': 225, 'top left': 315, 'left top': 315 }[d] || 180; parts.shift(); }
    else if (/^-?[\d.]+(deg|turn|rad|grad)$/.test(first)) { var v = parseFloat(first); ang = /turn$/.test(first) ? v * 360 : /rad$/.test(first) ? v * 180 / Math.PI : /grad$/.test(first) ? v * 0.9 : v; parts.shift(); }
    var r = ang * Math.PI / 180, len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r)) || 1, st = [];
    parts.forEach(function (p) { var cm = COLOR_RE.exec(p.trim()); if (!cm) return; var rest = (cm[2] || '').split(/\s+/).filter(Boolean), col = css(cm[1]); if (!rest.length) st.push([null, col]); else rest.slice(0, 2).forEach(function (t) { st.push([/%$/.test(t) ? parseFloat(t) / 100 * len : px(t), col]); }); });
    if (st.length < 2) return null; if (st[0][0] == null) st[0][0] = 0; var lastKnown = st.filter(function (s) { return s[0] != null; }).pop(); if (st[st.length - 1][0] == null) st[st.length - 1][0] = lastKnown[0];
    for (var i = 0; i < st.length; i++) if (st[i][0] == null) { var j = i; while (st[j][0] == null) j++; for (var q = i; q < j; q++) st[q][0] = st[i - 1][0] + (st[j][0] - st[i - 1][0]) * (q - i + 1) / (j - i + 1); i = j; }
    var period = st[st.length - 1][0] - st[0][0]; if (!(period > 0.5)) return null;
    var stops = st.map(function (s) { return [+Math.max(0, Math.min(1, (s[0] - st[0][0]) / period)).toFixed(4), s[1]]; }), dx = Math.sin(r), dy = -Math.cos(r), cd = (w / 2) * dx + (h / 2) * dy, ox = ((cd - len / 2 + st[0][0]) % period + period) % period;
    return { kind: 'pattern', tw: +period.toFixed(3), th: +Math.max(period, 4).toFixed(3), ox: +ox.toFixed(3), oy: 0, rot: +(ang - 90).toFixed(2), tile: [{ a: 90, c1: stops[0][1], c2: stops[stops.length - 1][1], stops: stops }] };
  }
  /* ---- the pieces of one styled element ---- */
  function fontName(stack) { var fam = String(stack || '').split(',')[0].replace(/["']/g, '').trim().toLowerCase(); var F = (PL.FONTS || []).filter(function (f) { return f[0].toLowerCase() === fam || String(f[1]).toLowerCase().split(',')[0].replace(/["']/g, '').trim() === fam; })[0]; return F ? F[0] : 'Inter'; }
  /* ---- a background layer, one by one ---- */
  /* lengths with calc(100% - 10px) and friends */
  function calcOf(expr, full) {
    var s = expr.replace(/^calc\(/, '(').replace(/\s+/g, ''), i = 0;
    function num() { var m = /^-?[\d.]+(%|px|em|rem)?/.exec(s.slice(i)); if (!m) return 0; i += m[0].length; var v = parseFloat(m[0]); return /%$/.test(m[0]) ? v / 100 * full : /r?em$/.test(m[0]) ? v * 16 : v; }
    function atom() { if (s[i] === '(') { i++; var v = sum(); i++; return v; } return num(); }
    function prod() { var v = atom(); while (s[i] === '*' || s[i] === '/') { var op = s[i++], b = atom(); v = op === '*' ? v * b : v / (b || 1); } return v; }
    function sum() { var v = prod(); while (s[i] === '+' || s[i] === '-') { var op = s[i++], b = prod(); v = op === '+' ? v + b : v - b; } return v; }
    var r = sum(); return isFinite(r) ? r : full;
  }
  function dimOf(v, full) { if (!v || v === 'auto') return full; if (/^calc\(/.test(v)) return calcOf(v, full); var n = /%$/.test(v) ? parseFloat(v) / 100 * full : px(v); return isFinite(n) ? n : full; }
  function posTok(t, full, tile) { var K = { left: '0%', top: '0%', center: '50%', right: '100%', bottom: '100%' }; t = K[t] || t || '0%'; if (/^calc\(/.test(t)) return calcOf(t, full - tile); var n = /%$/.test(t) ? (full - tile) * parseFloat(t) / 100 : px(t); return isFinite(n) ? n : 0; }
  function esc(s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  /* draw one background layer exactly as the browser does (repeats, conic, tiny pictures) into a picture the size of the box */
  function rasterLayer(layer, size, pos, rep, w, h) {
    var style = 'width:' + w + 'px;height:' + h + 'px;background-image:' + layer + ';background-size:' + size + ';background-position:' + pos + ';background-repeat:' + rep + ';';
    var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="' + Math.ceil(w * 2) + '" height="' + Math.ceil(h * 2) + '" viewBox="0 0 ' + w + ' ' + h + '"><foreignObject width="100%" height="100%"><div xmlns="http://www.w3.org/1999/xhtml" style="' + esc(style) + '"></div></foreignObject></svg>';
    return new Promise(function (ok) {
      var im = new Image(); im.onload = function () { try { var c = document.createElement('canvas'); c.width = Math.ceil(w * 2); c.height = Math.ceil(h * 2); c.getContext('2d').drawImage(im, 0, 0); ok(c.toDataURL('image/png')); } catch (e) { ok(null); } }; im.onerror = function () { ok(null); }; im.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    });
  }
  function polyPiece(pts, color) {
    var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; pts.forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); });
    var w = Math.max(0.5, x2 - x1), h = Math.max(0.5, y2 - y1);
    return { type: 'shape', shape: 'path', x: x1, y: y1, w: w, h: h, rot: 0, opacity: 1, fill: color, stroke: null, sw: 0, open: false, pn: pts.map(function (p) { return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]; }) };
  }
  function shapePieces(cs, box, notes) {
    var out = [], w = box.w, h = box.h; if (w < 0.5 || h < 0.5) return { fills: [], out: out };
    var rads = ['borderTopLeftRadius', 'borderTopRightRadius', 'borderBottomRightRadius', 'borderBottomLeftRadius'].map(function (k) { var v = String(cs[k]).split(' ')[0]; return /%/.test(v) ? parseFloat(v) / 100 * Math.min(w, h) : px(v); }), maxR = Math.min(w, h) / 2, radArr = rads.map(function (r) { return Math.min(r, maxR); });
    var sameR = radArr.every(function (r) { return Math.abs(r - radArr[0]) < 0.01; }), radius = sameR ? radArr[0] : radArr;
    var layers = splitTop(cs.backgroundImage || 'none', ',').filter(function (l) { return l && l !== 'none'; }), clipText = /text/.test(cs.webkitBackgroundClip || cs.backgroundClip || '');
    var sizes = splitTop(cs.backgroundSize || 'auto', ','), poss = splitTop(cs.backgroundPosition || '0% 0%', ','), reps = splitTop(cs.backgroundRepeat || 'repeat', ',');
    var bw = ['borderTopWidth', 'borderRightWidth', 'borderBottomWidth', 'borderLeftWidth'].map(function (k) { return cs[k.replace('Width', 'Style')] === 'none' ? 0 : px(cs[k]); }), bc = ['borderTopColor', 'borderRightColor', 'borderBottomColor', 'borderLeftColor'].map(function (k) { return cs[k]; }), bst = ['borderTopStyle', 'borderRightStyle', 'borderBottomStyle', 'borderLeftStyle'].map(function (k) { return cs[k]; });
    var uniform = bw[0] > 0 && bw.every(function (v) { return Math.abs(v - bw[0]) < 0.01; }) && bc.every(function (c) { return c === bc[0]; }) && !clear(bc[0]);
    var shadows = parseShadows(cs.boxShadow), drops = shadows.filter(function (s) { return !s.inset; }), inners = shadows.filter(function (s) { return s.inset; });
    var fills = []; if (!clear(cs.backgroundColor)) fills.push({ solid: css(cs.backgroundColor) });
    layers.slice().reverse().forEach(function (L, ri) {
      var i = layers.length - 1 - ri, sz = splitTop(sizes[i % sizes.length] || 'auto', ' ').filter(Boolean), tw = sz[0] === 'cover' || sz[0] === 'contain' ? w : dimOf(sz[0], w), th = sz[0] === 'cover' || sz[0] === 'contain' ? h : dimOf(sz[1] || 'auto', h), rep = (reps[i % reps.length] || 'repeat').split(/\s+/)[0];
      var ps = splitTop(poss[i % poss.length] || '0% 0%', ' ').filter(Boolean), px0 = posTok(ps[0], w, tw), py0 = posTok(ps[1], h, th);
      var tiled = (rep === 'repeat' || rep === 'space' || rep === 'round') && (tw < w - 0.5 || th < h - 0.5) || (rep === 'repeat-x' && tw < w - 0.5) || (rep === 'repeat-y' && th < h - 0.5);
      if (/^repeating-linear-gradient\(/.test(L)) { var rp = repeatPattern(L, tw, th); if (rp) { fills.push({ grad: rp, name: 'stripes', rect: [px0, py0, tw, th] }); return; } }
      if (tiled && rep === 'repeat' && !/^repeating-|conic-gradient|url\(/.test(L) && tw >= 2 && th >= 2) { var tg = parseGradient(L, tw, th); if (tg) { fills.push({ grad: { kind: 'pattern', tw: tw, th: th, ox: px0, oy: py0, rot: 0, tile: [tg.solid ? tg.solid : tg] }, name: 'pattern' }); return; } }
      var heavy = /^repeating-/.test(L) || /conic-gradient/.test(L) || /url\(\s*["']?data:/.test(L);
      if (/url\(/.test(L) && !/url\(\s*["']?data:/.test(L)) { notes.push('a picture background'); return; }
      if (tiled || heavy) { fills.push({ raster: { layer: L, size: sizes[i % sizes.length] || 'auto', pos: poss[i % poss.length] || '0% 0%', rep: reps[i % reps.length] || 'repeat' } }); return; }
      if (tw < 0.5 || th < 0.5) return;
      var g = parseGradient(L, tw, th); if (g && g.solid) fills.push({ solid: g.solid, rect: [px0, py0, tw, th] }); else if (g) fills.push({ grad: g, rect: [px0, py0, tw, th] });
    });
    if (clipText) return { fills: [], textFill: (fills.filter(function (f) { return f.grad; })[0] || {}).grad || (fills.filter(function (f) { return f.solid; })[0] || {}).solid || null, out: [] };
    var inset = uniform ? bw[0] : 0, bx = box.x + inset, by = box.y + inset, bwid = w - inset * 2, bhei = h - inset * 2, base = null, shrink = function (r) { return Array.isArray(r) ? r.map(function (v) { return Math.max(0, v - inset); }) : Math.max(0, r - inset); };
    var mk = function (fill, rect, extra) { var full = !rect || (Math.abs(rect[2] - w) < 0.6 && Math.abs(rect[3] - h) < 0.6 && Math.abs(rect[0]) < 0.6 && Math.abs(rect[1]) < 0.6); var p = Object.assign({ type: 'shape', shape: 'rect', x: full ? bx : box.x + rect[0], y: full ? by : box.y + rect[1], w: full ? bwid : rect[2], h: full ? bhei : rect[3], rot: 0, opacity: 1, radius: full ? shrink(radius) : 0, fill: fill, stroke: null, sw: 0 }, extra || {}); out.push(p); return p; };
    fills.forEach(function (f, i) {
      var p;
      if (f.raster) { p = { type: 'image', src: null, x: bx, y: by, w: bwid, h: bhei, rot: 0, opacity: 1, radius: shrink(radius), zoom: 1, ox: 0, oy: 0, name: 'Pattern' }; p._p = rasterLayer(f.raster.layer, f.raster.size, f.raster.pos, f.raster.rep, w, h); out.push(p); }
      else p = mk(f.grad || f.solid, f.rect, { name: i === 0 ? 'Background' : 'Background ' + (i + 1) + (f.name ? ' (' + f.name + ')' : '') });
      if (i === 0 && !f.rect) base = p;
    });
    if (!base) base = out.filter(function (p) { return p.type === 'shape'; })[0] || null;
    if (!fills.length && (drops.length || uniform)) base = mk(null);
    var innerHole = (w - bw[1] - bw[3] <= 0.6 && bw[1] + bw[3] > 0) || (h - bw[0] - bw[2] <= 0.6 && bw[0] + bw[2] > 0);
    if (uniform && !innerHole && base && base.type === 'shape') {
      // the border is its OWN piece, drawn on top of the background. (If the stroke sat on the background shape, a chip's inner shadow, which lives on that same background in the CSS,
      // would be mixed up with the border. In CSS the border hugs the outside of the box and the inner shadow starts inside it.)
      var bh2 = bw[0] / 2, ring = { type: 'shape', shape: 'rect', name: 'Border', x: box.x + bh2, y: box.y + bh2, w: Math.max(0.5, w - bw[0]), h: Math.max(0.5, h - bw[0]), rot: 0, opacity: 1, radius: Array.isArray(radius) ? radius.map(function (v) { return Math.max(0, v - bh2); }) : Math.max(0, radius - bh2), fill: null, stroke: css(bc[0]), sw: bw[0] };
      var ds = bst[0]; if (ds === 'dashed' || ds === 'dotted') ring.dash = ds; out.push(ring);
    }
    else if (innerHole && bw.some(function (v) { return v > 0; })) {
      // the old "border triangle" trick: a box with no inside, so each colored side is a triangle or a slanted bar
      var sides = [[[0, 0], [w, 0], [w - bw[1], bw[0]], [bw[3], bw[0]]], [[w, 0], [w, h], [w - bw[1], h - bw[2]], [w - bw[1], bw[0]]], [[w, h], [0, h], [bw[3], h - bw[2]], [w - bw[1], h - bw[2]]], [[0, h], [0, 0], [bw[3], bw[0]], [bw[3], h - bw[2]]]];
      sides.forEach(function (pts, k) { if (bw[k] > 0 && !clear(bc[k])) { var pc = polyPiece(pts.map(function (q) { return [box.x + q[0], box.y + q[1]]; }), css(bc[k])); pc.name = ['Border top', 'Border right', 'Border bottom', 'Border left'][k]; out.push(pc); } });
    }
    else if (!uniform && bw.some(function (v) { return v > 0; })) { var sd2 = [[0, 0, w, bw[0], 0], [w - bw[1], 0, bw[1], h, 1], [0, h - bw[2], w, bw[2], 2], [0, 0, bw[3], h, 3]]; sd2.forEach(function (sd) { var k = sd[4]; if (bw[k] > 0 && !clear(bc[k])) out.push({ type: 'shape', shape: 'rect', x: box.x + sd[0], y: box.y + sd[1], w: sd[2], h: sd[3], rot: 0, opacity: 1, radius: 0, fill: css(bc[k]), stroke: null, sw: 0, name: ['Border top', 'Border right', 'Border bottom', 'Border left'][k] }); }); }
    var shapesOnly = out.filter(function (p) { return p.type === 'shape' && p.fill && p.shape === 'rect'; });
    if (base && base.type === 'shape' && drops.length) base.fxs = (base.fxs || []).concat(drops.map(function (s) { return { k: 'drop', on: true, x: s.x, y: s.y, b: s.b, s: Math.max(0, s.s), c: s.c, o: s.o }; }));
    var top = shapesOnly.filter(function (p) { return p.w >= bwid - 1 && p.h >= bhei - 1; }).pop() || base;
    if (top && top.type === 'shape' && inners.length) top.fxs = (top.fxs || []).concat(inners.map(function (s) { return { k: 'inner', on: true, x: s.x, y: s.y, b: s.b, c: s.c, o: s.o }; }));
    if (cs.filter && cs.filter !== 'none') notes.push('a filter'); if (cs.backdropFilter && cs.backdropFilter !== 'none' || cs.webkitBackdropFilter && cs.webkitBackdropFilter !== 'none') notes.push('a blurred backdrop');
    return { fills: fills, out: out };
  }
  function wavePiece(x, y, w, color, thick) {
    var amp = Math.max(1.2, thick * 1.1), wl = Math.max(5, thick * 4), n = Math.max(4, Math.round(w / (wl / 4))), pts = []; for (var i = 0; i <= n; i++) pts.push([x + w * i / n, y + Math.sin(i / n * (w / wl) * Math.PI * 2) * amp]);
    var p = polyPiece(pts, null); p.open = true; p.stroke = color; p.sw = thick; p.fill = null; p.name = 'Wavy line'; return p;
  }
  function textPiece(node, root, cs, extra) {
    var txt = node.nodeValue.replace(/\s+/g, ' ').trim(); if (!txt) return null; var r = document.createRange(); r.selectNodeContents(node); var rc = r.getBoundingClientRect(), rr = root.getBoundingClientRect(); if (rc.width < 0.5) return null;
    var up = /uppercase/.test(cs.textTransform), size = px(cs.fontSize), fillC = cs.webkitTextFillColor, color = css(fillC && !clear(fillC) ? fillC : cs.color), wavy = /wavy/.test(cs.textDecorationStyle || ''), shadow = null, ts = null;
    if (cs.textShadow && cs.textShadow !== 'none') { var m = /([a-zA-Z-]+\([^)]*\))\s+(-?[\d.]+)px\s+(-?[\d.]+)px(?:\s+([\d.]+)px)?/.exec(cs.textShadow); if (m) shadow = { x: +m[2], y: +m[3], b: +(m[4] || 0), c: css(m[1]) }; }
    var room = Math.max(4, size * 0.6), p = { type: 'text', text: up ? txt.toUpperCase() : txt, x: rc.left - rr.left - room / 2, y: rc.top - rr.top, w: rc.width + room, h: rc.height, rot: 0, opacity: 1, font: fontName(cs.fontFamily), size: size, bold: parseInt(cs.fontWeight, 10) >= 600 || cs.fontWeight === 'bold', italic: cs.fontStyle === 'italic', underline: !wavy && /underline/.test(cs.textDecorationLine || cs.textDecoration || ''), align: 'center', color: color, ls: /normal/.test(cs.letterSpacing) ? 0 : px(cs.letterSpacing), lh: 1.2, upper: false };
    if (shadow) p.shadow = shadow; if (extra && extra.fill) p.color = extra.fill; if (wavy && /underline/.test(cs.textDecorationLine || '')) p.wave = { color: css(clear(cs.textDecorationColor) ? cs.color : cs.textDecorationColor), thick: px(cs.textDecorationThickness) || Math.max(1.5, size / 14) }; return p;
  }
  function pseudoPieces(el, which, root, notes) {
    var cs = getComputedStyle(el, which), content = cs.content; if (!content || content === 'none' || content === 'normal' || cs.display === 'none') return [];
    var rr = root.getBoundingClientRect(), er = el.getBoundingClientRect(), pos = cs.position, bl = px(getComputedStyle(el).borderLeftWidth), bt = px(getComputedStyle(el).borderTopWidth), w = px(cs.width), h = px(cs.height);
    var x = (er.left - rr.left) + bl + (pos === 'absolute' || pos === 'fixed' ? px(cs.left) : 0), y = (er.top - rr.top) + bt + (pos === 'absolute' || pos === 'fixed' ? px(cs.top) : 0);
    if (pos === 'absolute' && /auto/.test(cs.left) && !/auto/.test(cs.right)) x = (er.right - rr.left) - px(cs.right) - w;
    if (pos === 'absolute' && /auto/.test(cs.top) && !/auto/.test(cs.bottom)) y = (er.bottom - rr.top) - px(cs.bottom) - h;
    var m = /matrix\(([^)]*)\)/.exec(cs.transform || ''), rot = 0, sx = 1, sy = 1, tx = 0, ty = 0; if (m) { var v = m[1].split(',').map(parseFloat); sx = Math.hypot(v[0], v[1]); sy = Math.hypot(v[2], v[3]); rot = Math.atan2(v[1], v[0]) * 180 / Math.PI; tx = v[4]; ty = v[5]; }
    var out = [], box = { x: x + tx - (sx - 1) * w / 2, y: y + ty - (sy - 1) * h / 2, w: w * sx, h: h * sy }, pieces = (w > 0 && h > 0) ? shapePieces(cs, box, notes).out : [];
    pieces.forEach(function (p) { p.name = which + (p.name ? ' ' + p.name : ''); p.rot = rot; p.opacity = px(cs.opacity) || (cs.opacity === '0' ? 0 : 1); if (p.opacity === 0 && cs.opacity !== '0') p.opacity = 1; out.push(p); });
    var str = /^["'](.*)["']$/.exec(content); if (str && str[1].trim()) { var fake = document.createTextNode(str[1]); out.push({ name: which + ' text', type: 'text', text: str[1], x: box.x, y: box.y, w: Math.max(w, size0(cs) * str[1].length * 0.7), h: Math.max(h, size0(cs) * 1.3), rot: rot, opacity: 1, font: fontName(cs.fontFamily), size: size0(cs), bold: parseInt(cs.fontWeight, 10) >= 600, italic: false, underline: false, align: 'center', color: css(cs.color), ls: 0, lh: 1.2, upper: false }); }
    return out;
    function size0(c) { return px(c.fontSize) || 16; }
  }
  /* ---- the whole chip ---- */
  function visual(el, cs) { return !clear(cs.backgroundColor) || (cs.backgroundImage && cs.backgroundImage !== 'none') || ['Top', 'Right', 'Bottom', 'Left'].some(function (s) { return cs['border' + s + 'Style'] !== 'none' && px(cs['border' + s + 'Width']) > 0; }) || (cs.boxShadow && cs.boxShadow !== 'none'); }
  function pickRoot(box) { var el = box.firstElementChild; while (el) { var cs = getComputedStyle(el); if (visual(el, cs) || (getComputedStyle(el, '::before').content !== 'none' && getComputedStyle(el, '::before').content !== 'normal') || (getComputedStyle(el, '::after').content !== 'none' && getComputedStyle(el, '::after').content !== 'normal')) return el; if (!el.firstElementChild) return el; el = el.firstElementChild; } return box.firstElementChild || box; }
  /* some catalog codes are only the opening marker (=+Y+=text); the engine needs the closing marker too, so try the likely endings */
  PL.kdCandidates = function (code, text) {
    var t = text || 'Aa', i = code.indexOf('text'), out = [code.replace(/text/g, t)]; if (i < 0) return out; var open = code.slice(0, i), tail = code.slice(i + 4);
    if (!tail) { out.push(open + t + open); out.push(open + t + open.split('').reverse().join('')); out.push(open + t + open.replace(/^[^A-Z+]*/, '')); } return out.filter(function (x, n) { return out.indexOf(x) === n; });
  };
  PL.kdRender = function (code, text, into) { var c = PL.kdCandidates(code, text), html = ''; for (var i = 0; i < c.length; i++) { html = window.Keydown.render(c[i]); if (/<span[^>]*(class|style|data-kd-src)=/.test(html)) { if (into) into.innerHTML = html; return { html: html, src: c[i] }; } } if (into) into.innerHTML = window.Keydown.render(c[0]); return { html: into ? into.innerHTML : window.Keydown.render(c[0]), src: c[0] }; };
  /* the engine only brings the core styles; many families (Double Rule, Double Marker...) live in keydown.css, so load that sheet before drawing */
  var cssP = null;
  function kdSheet() {
    if (cssP) return cssP; var KT = window.KDText, base = (KT && KT.ENGINE ? KT.ENGINE.replace(/\/waterflow\/keydown-engine\.js.*$/, '') : '');
    cssP = new Promise(function (ok) { var l = document.createElement('link'); l.rel = 'stylesheet'; l.href = base + '/keydown.css?v=20261214l'; l.onload = function () { ok(); }; l.onerror = function () { ok(); }; document.head.appendChild(l); setTimeout(ok, 4000); }); return cssP;
  }
  /* The chip as the real CSS draws it: every element of the style is copied with the browser's own computed styles (and its ::before / ::after as real elements),
     text is made see-through (the chip's own text sits on top), and the result is turned into a picture. Nothing about the CSS is rewritten. */
  var EXACT_M = 24, EXACT_S = 3;
  function inlineStyle(from, to, pseudo) {
    var cs = getComputedStyle(from, pseudo || null), css = ''; for (var i = 0; i < cs.length; i++) { var n = cs[i]; css += n + ':' + cs.getPropertyValue(n) + ';'; } to.setAttribute('style', css);
  }
  function cloneExact(el) {
    var c = el.cloneNode(false); if (c.nodeType !== 1) return c; inlineStyle(el, c);
    ['::before', '::after'].forEach(function (ps) {
      var pcs = getComputedStyle(el, ps), ct = pcs.content; if (!ct || ct === 'none' || ct === 'normal') return;
      var sp = document.createElement('span'); inlineStyle(el, sp, ps); var txt = /^["']/.test(ct) ? ct.slice(1, -1) : ''; if (txt && txt !== '\\201C') sp.textContent = ''; sp.setAttribute('data-ps', ps); if (ps === '::before') c.insertBefore(sp, c.firstChild); else c.appendChild(sp);
    });
    [].forEach.call(el.childNodes, function (n) { if (n.nodeType === 1) c.appendChild(cloneExact(n)); else if (n.nodeType === 3) c.appendChild(document.createTextNode(n.textContent)); });
    // the picture only keeps shadows INSIDE the shape: an outside shadow is cut off at the picture's edge, and some browsers smear it into a grey block when the picture is scaled up
    var keepIn = (el.ownerDocument.defaultView.getComputedStyle(el).boxShadow || '').split(/,(?![^(]*\))/).filter(function (x) { return /inset/.test(x); }).join(',');
    var st = c.getAttribute('style') + 'color:transparent;-webkit-text-fill-color:transparent;text-shadow:none;visibility:visible;box-shadow:' + (keepIn || 'none') + ';'; c.setAttribute('style', st); return c;
  }
  function exactSvg(root, rr) {
    var m = EXACT_M, w = Math.ceil(rr.width + m * 2), h = Math.ceil(rr.height + m * 2), c = cloneExact(root), s = c.getAttribute('style') + 'display:block;box-sizing:border-box;width:' + rr.width + 'px;height:' + rr.height + 'px;margin:0;position:absolute;left:' + m + 'px;top:' + m + 'px;'; c.setAttribute('style', s);
    /* the picture is made EXACT_S times bigger by scaling the HTML itself (some browsers do not scale a foreignObject through the viewBox, and the chip then stays small in a big picture) */
    var wrap = document.createElementNS('http://www.w3.org/1999/xhtml', 'div'); wrap.setAttribute('style', 'position:relative;width:' + w + 'px;height:' + h + 'px;transform:scale(' + EXACT_S + ');transform-origin:0 0;'); wrap.appendChild(c);
    var xml = new XMLSerializer().serializeToString(wrap);
    return { w: w, h: h, m: m, svg: '<svg xmlns="http://www.w3.org/2000/svg" width="' + w * EXACT_S + '" height="' + h * EXACT_S + '" viewBox="0 0 ' + w * EXACT_S + ' ' + h * EXACT_S + '"><foreignObject x="0" y="0" width="' + w * EXACT_S + '" height="' + h * EXACT_S + '">' + xml + '</foreignObject></svg>' };
  }
  function rasterSvg(o) {
    return new Promise(function (ok) { var im = new Image(); im.onload = function () { try { var cv = document.createElement('canvas'); cv.width = o.w * EXACT_S; cv.height = o.h * EXACT_S; cv.getContext('2d').drawImage(im, 0, 0); ok(cv.toDataURL('image/png')); } catch (e) { ok(null); } }; im.onerror = function () { ok(null); }; im.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(o.svg); });
  }
  PL.kdSheet = kdSheet; PL._kdExact = { exactSvg: exactSvg, cloneExact: cloneExact };
  PL.kdChip = function (code, text, opts) {
    opts = opts || {}; var KT = window.KDText; if (!KT) return Promise.reject(new Error('Keydown is not here'));
    return KT.ready().then(kdSheet).then(function () {
      var stage = document.createElement('div'); stage.className = 'kd-stage'; stage.style.cssText = 'position:fixed;left:30px;top:30px;z-index:99999;font:32px/1.4 Inter,system-ui,sans-serif;color:' + (opts.dark ? '#f2f2f2' : '#14161f') + ';background:' + (opts.dark ? '#1d1d22' : '#fff') + ';padding:30px;visibility:hidden;white-space:nowrap'; document.body.appendChild(stage);
      try {
        PL.kdRender(code, text || 'Aa', stage); var root = pickRoot(stage), notes = [], rr = root.getBoundingClientRect(), W0 = Math.max(4, Math.round(rr.width * 100) / 100), H0 = Math.max(4, Math.round(rr.height * 100) / 100), parts = [], textFill = null;
        var walk = function (el) {
          var cs = getComputedStyle(el), box = { x: el === root ? 0 : el.getBoundingClientRect().left - rr.left, y: el === root ? 0 : el.getBoundingClientRect().top - rr.top, w: el === root ? W0 : el.getBoundingClientRect().width, h: el === root ? H0 : el.getBoundingClientRect().height };
          if (visual(el, cs)) { var sp = shapePieces(cs, box, notes); if (sp.textFill) textFill = sp.textFill; sp.out.forEach(function (p) { parts.push(p); }); }
          pseudoPieces(el, '::before', root, notes).forEach(function (p) { parts.push(p); });
          [].forEach.call(el.childNodes, function (n) { if (n.nodeType === 3) { var tp = textPiece(n, root, getComputedStyle(el), { fill: textFill && el !== root ? textFill : null }); if (tp) { if (textFill) tp.color = textFill; var wv = tp.wave; delete tp.wave; parts.push(tp); if (wv) parts.push(wavePiece(tp.x + tp.w / 2 - (tp.w - Math.max(4, tp.size * 0.6)) / 2, tp.y + tp.h * 0.88, tp.w - Math.max(4, tp.size * 0.6), wv.color, wv.thick)); } } else if (n.nodeType === 1) walk(n); });
          pseudoPieces(el, '::after', root, notes).forEach(function (p) { parts.push(p); });
        };
        walk(root); var exact = null; try { exact = exactSvg(root, rr); } catch (xe) { exact = null; }
        var rootOpacity = px(getComputedStyle(root).opacity), pend = parts.filter(function (p) { return p._p; }); var exactP = exact ? rasterSvg(exact) : Promise.resolve(null); return Promise.all(pend.map(function (p) { return p._p.then(function (src) { delete p._p; if (src) p.src = src; else p._drop = true; }); })).then(function () { parts = parts.filter(function (p) { return !p._drop; }); return exactP; }).then(function (src) { if (src && exact) exact.src = src; else exact = null; return finish(); });
        function finish() {
        if (!parts.length) throw new Error('That style has nothing to build a chip from');
        var shiftX = 0, shiftY = 0, mnx = 0, mny = 0, mxx = W0, mxy = H0; parts.forEach(function (p) { mnx = Math.min(mnx, p.x); mny = Math.min(mny, p.y); mxx = Math.max(mxx, p.x + p.w); mxy = Math.max(mxy, p.y + p.h); });
        if (mnx < -0.01 || mny < -0.01 || mxx > W0 + 0.01 || mxy > H0 + 0.01) { shiftX = mnx; shiftY = mny; parts.forEach(function (p) { p.x -= mnx; p.y -= mny; }); W0 = Math.round((mxx - mnx) * 100) / 100; H0 = Math.round((mxy - mny) * 100) / 100; }
        var sc = opts.scale || 1.25, name = opts.name || 'Chip', e = PL.chipNew({ W0: W0, H0: H0, w: Math.round(W0 * sc), h: Math.round(H0 * sc), parts: parts, name: name, kd: { sc0: sc, code: code, text: text || 'Aa', cls: root.className, notes: notes, off: [shiftX, shiftY], root: [rr.left, rr.top], exact: exact ? { src: exact.src, x: -shiftX - exact.m, y: -shiftY - exact.m, w: exact.w, h: exact.h, px: EXACT_S } : null } });
        if (rootOpacity && rootOpacity < 1) e.opacity = rootOpacity; return e; }
      } finally { stage.remove(); }
    });
  };
})();
