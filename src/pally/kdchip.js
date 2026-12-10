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
    var st = parts.map(function (p) { var m = COLOR_RE.exec(p.trim()); if (!m) return null; var pos = null; (m[2] || '').split(/\s+/).filter(Boolean).forEach(function (t, i) { if (i) return; if (/%$/.test(t)) pos = parseFloat(t) / 100; else if (/px$/.test(t)) pos = parseFloat(t) / (len || 1); }); return [pos, css(m[1])]; }).filter(Boolean);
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
      if (pos.trim()) { var pt = pos.trim().split(/\s+/), nm = { left: '0%', center: '50%', right: '100%', top: '0%', bottom: '100%' }; var X = nm[pt[0]] || pt[0], Y = pt[1] ? (nm[pt[1]] || pt[1]) : '50%'; if ((pt[0] === 'top' || pt[0] === 'bottom') && pt[1]) { Y = nm[pt[0]]; X = nm[pt[1]] || pt[1]; } cx = /%$/.test(X) ? parseFloat(X) / 100 * w : parseFloat(X); cy = /%$/.test(Y) ? parseFloat(Y) / 100 * h : parseFloat(Y); }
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
  /* ---- the pieces of one styled element ---- */
  function fontName(stack) { var fam = String(stack || '').split(',')[0].replace(/["']/g, '').trim().toLowerCase(); var F = (PL.FONTS || []).filter(function (f) { return f[0].toLowerCase() === fam || String(f[1]).toLowerCase().split(',')[0].replace(/["']/g, '').trim() === fam; })[0]; return F ? F[0] : 'Inter'; }
  function shapePieces(cs, box, notes) {
    var out = [], w = box.w, h = box.h; if (w < 0.5 || h < 0.5) return { fills: [], out: out };
    var rads = ['borderTopLeftRadius', 'borderTopRightRadius', 'borderBottomRightRadius', 'borderBottomLeftRadius'].map(function (k) { var v = cs[k]; return /%/.test(v) ? parseFloat(v) / 100 * Math.min(w, h) : px(v); }), radius = Math.min(Math.max.apply(0, rads), Math.min(w, h) / 2);
    var layers = splitTop(cs.backgroundImage || 'none', ',').filter(function (l) { return l && l !== 'none'; }), clipText = /text/.test(cs.webkitBackgroundClip || cs.backgroundClip || '');
    var bw = ['borderTopWidth', 'borderRightWidth', 'borderBottomWidth', 'borderLeftWidth'].map(function (k) { return cs[k.replace('Width', 'Style')] === 'none' ? 0 : px(cs[k]); }), bc = ['borderTopColor', 'borderRightColor', 'borderBottomColor', 'borderLeftColor'].map(function (k) { return cs[k]; });
    var uniform = bw[0] > 0 && bw.every(function (v) { return Math.abs(v - bw[0]) < 0.01; }) && bc.every(function (c) { return c === bc[0]; }) && !clear(bc[0]);
    var shadows = parseShadows(cs.boxShadow), drops = shadows.filter(function (s) { return !s.inset; }), inners = shadows.filter(function (s) { return s.inset; });
    var fills = []; if (!clear(cs.backgroundColor)) fills.push(css(cs.backgroundColor));
    layers.slice().reverse().forEach(function (L) { var g = parseGradient(L, w, h); if (g && g.solid) fills.push(g.solid); else if (g) fills.push(g); else if (/url\(/.test(L)) notes.push('a picture background'); });
    if (clipText) return { fills: fills, textFill: fills.filter(function (f) { return typeof f === 'object'; })[0] || null, out: [] };
    var inset = uniform ? bw[0] : 0, bx = box.x + inset, by = box.y + inset, bwid = w - inset * 2, bhei = h - inset * 2, base = null;
    var mkShape = function (fill, extra) { var p = Object.assign({ type: 'shape', shape: 'rect', x: bx, y: by, w: bwid, h: bhei, rot: 0, opacity: 1, radius: Math.max(0, radius - inset), fill: fill, stroke: null, sw: 0 }, extra || {}); out.push(p); return p; };
    fills.forEach(function (f, i) { var p = mkShape(f); if (i === 0) base = p; if (i === fills.length - 1) { /* the top layer carries the inside shadows */ } });
    if (!fills.length && (drops.length || uniform)) base = mkShape(null);
    if (base && uniform) { base.stroke = css(bc[0]); base.sw = bw[0]; if (!fills.length) base.fill = null; }
    else if (!uniform && bw.some(function (v) { return v > 0; })) { var sides = [[0, 0, w, bw[0], 0], [w - bw[1], 0, bw[1], h, 1], [0, h - bw[2], w, bw[2], 2], [0, 0, bw[3], h, 3]]; sides.forEach(function (sd) { var k = sd[4]; if (bw[k] > 0 && !clear(bc[k])) out.push({ type: 'shape', shape: 'rect', x: box.x + sd[0], y: box.y + sd[1], w: sd[2], h: sd[3], rot: 0, opacity: 1, radius: 0, fill: css(bc[k]), stroke: null, sw: 0 }); }); }
    if (base && drops.length) base.fxs = (base.fxs || []).concat(drops.map(function (s) { return { k: 'drop', on: true, x: s.x, y: s.y, b: s.b, s: Math.max(0, s.s), c: s.c, o: s.o }; }));
    var top = out.filter(function (p) { return p.type === 'shape' && p.fill; }).pop() || base;
    if (top && inners.length) top.fxs = (top.fxs || []).concat(inners.map(function (s) { return { k: 'inner', on: true, x: s.x, y: s.y, b: s.b, c: s.c, o: s.o }; }));
    if (cs.filter && cs.filter !== 'none') notes.push('a filter'); if (cs.backdropFilter && cs.backdropFilter !== 'none' || cs.webkitBackdropFilter && cs.webkitBackdropFilter !== 'none') notes.push('a blurred backdrop');
    return { fills: fills, out: out };
  }
  function textPiece(node, root, cs, extra) {
    var txt = node.nodeValue.replace(/\s+/g, ' ').trim(); if (!txt) return null; var r = document.createRange(); r.selectNodeContents(node); var rc = r.getBoundingClientRect(), rr = root.getBoundingClientRect(); if (rc.width < 0.5) return null;
    var up = /uppercase/.test(cs.textTransform), size = px(cs.fontSize), color = css(cs.color), shadow = null, ts = null;
    if (cs.textShadow && cs.textShadow !== 'none') { var m = /([a-zA-Z-]+\([^)]*\))\s+(-?[\d.]+)px\s+(-?[\d.]+)px(?:\s+([\d.]+)px)?/.exec(cs.textShadow); if (m) shadow = { x: +m[2], y: +m[3], b: +(m[4] || 0), c: css(m[1]) }; }
    var room = Math.max(4, size * 0.6), p = { type: 'text', text: up ? txt.toUpperCase() : txt, x: rc.left - rr.left - room / 2, y: rc.top - rr.top, w: rc.width + room, h: rc.height, rot: 0, opacity: 1, font: fontName(cs.fontFamily), size: size, bold: parseInt(cs.fontWeight, 10) >= 600 || cs.fontWeight === 'bold', italic: cs.fontStyle === 'italic', underline: /underline/.test(cs.textDecorationLine || cs.textDecoration || ''), align: 'center', color: color, ls: /normal/.test(cs.letterSpacing) ? 0 : px(cs.letterSpacing), lh: 1.2, upper: false };
    if (shadow) p.shadow = shadow; if (extra && extra.fill) p.color = extra.fill; return p;
  }
  function pseudoPieces(el, which, root, notes) {
    var cs = getComputedStyle(el, which), content = cs.content; if (!content || content === 'none' || content === 'normal' || cs.display === 'none') return [];
    var rr = root.getBoundingClientRect(), er = el.getBoundingClientRect(), pos = cs.position, bl = px(getComputedStyle(el).borderLeftWidth), bt = px(getComputedStyle(el).borderTopWidth), w = px(cs.width), h = px(cs.height);
    var x = (er.left - rr.left) + bl + (pos === 'absolute' || pos === 'fixed' ? px(cs.left) : 0), y = (er.top - rr.top) + bt + (pos === 'absolute' || pos === 'fixed' ? px(cs.top) : 0);
    if (pos === 'absolute' && /auto/.test(cs.left) && !/auto/.test(cs.right)) x = (er.right - rr.left) - px(cs.right) - w;
    if (pos === 'absolute' && /auto/.test(cs.top) && !/auto/.test(cs.bottom)) y = (er.bottom - rr.top) - px(cs.bottom) - h;
    var m = /matrix\(([^)]*)\)/.exec(cs.transform || ''), rot = 0, sx = 1, sy = 1, tx = 0, ty = 0; if (m) { var v = m[1].split(',').map(parseFloat); sx = Math.hypot(v[0], v[1]); sy = Math.hypot(v[2], v[3]); rot = Math.atan2(v[1], v[0]) * 180 / Math.PI; tx = v[4]; ty = v[5]; }
    var out = [], box = { x: x + tx - (sx - 1) * w / 2, y: y + ty - (sy - 1) * h / 2, w: w * sx, h: h * sy }, pieces = (w > 0 && h > 0) ? shapePieces(cs, box, notes).out : [];
    pieces.forEach(function (p) { p.rot = rot; p.opacity = px(cs.opacity) || (cs.opacity === '0' ? 0 : 1); if (p.opacity === 0 && cs.opacity !== '0') p.opacity = 1; out.push(p); });
    var str = /^["'](.*)["']$/.exec(content); if (str && str[1].trim()) { var fake = document.createTextNode(str[1]); out.push({ type: 'text', text: str[1], x: box.x, y: box.y, w: Math.max(w, size0(cs) * str[1].length * 0.7), h: Math.max(h, size0(cs) * 1.3), rot: rot, opacity: 1, font: fontName(cs.fontFamily), size: size0(cs), bold: parseInt(cs.fontWeight, 10) >= 600, italic: false, underline: false, align: 'center', color: css(cs.color), ls: 0, lh: 1.2, upper: false }); }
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
  PL.kdChip = function (code, text, opts) {
    opts = opts || {}; var KT = window.KDText; if (!KT) return Promise.reject(new Error('Keydown is not here'));
    return KT.ready().then(function () {
      var stage = document.createElement('div'); stage.style.cssText = 'position:fixed;left:30px;top:30px;z-index:99999;font:32px/1.4 Inter,system-ui,sans-serif;color:#14161f;background:#fff;padding:30px;visibility:hidden;white-space:nowrap'; document.body.appendChild(stage);
      try {
        PL.kdRender(code, text || 'Aa', stage); var root = pickRoot(stage), notes = [], rr = root.getBoundingClientRect(), W0 = Math.max(4, Math.round(rr.width * 100) / 100), H0 = Math.max(4, Math.round(rr.height * 100) / 100), parts = [], textFill = null;
        var walk = function (el) {
          var cs = getComputedStyle(el), box = { x: el === root ? 0 : el.getBoundingClientRect().left - rr.left, y: el === root ? 0 : el.getBoundingClientRect().top - rr.top, w: el === root ? W0 : el.getBoundingClientRect().width, h: el === root ? H0 : el.getBoundingClientRect().height };
          if (visual(el, cs)) { var sp = shapePieces(cs, box, notes); if (sp.textFill) textFill = sp.textFill; sp.out.forEach(function (p) { parts.push(p); }); }
          pseudoPieces(el, '::before', root, notes).forEach(function (p) { parts.push(p); });
          [].forEach.call(el.childNodes, function (n) { if (n.nodeType === 3) { var tp = textPiece(n, root, getComputedStyle(el), { fill: textFill && el !== root ? textFill : null }); if (tp) { if (textFill) tp.color = textFill; parts.push(tp); } } else if (n.nodeType === 1) walk(n); });
          pseudoPieces(el, '::after', root, notes).forEach(function (p) { parts.push(p); });
        };
        walk(root);
        if (!parts.length) throw new Error('That style has nothing to build a chip from');
        var mnx = 0, mny = 0, mxx = W0, mxy = H0; parts.forEach(function (p) { mnx = Math.min(mnx, p.x); mny = Math.min(mny, p.y); mxx = Math.max(mxx, p.x + p.w); mxy = Math.max(mxy, p.y + p.h); });
        if (mnx < -0.01 || mny < -0.01 || mxx > W0 + 0.01 || mxy > H0 + 0.01) { parts.forEach(function (p) { p.x -= mnx; p.y -= mny; }); W0 = Math.round((mxx - mnx) * 100) / 100; H0 = Math.round((mxy - mny) * 100) / 100; }
        var rcs = getComputedStyle(root), sc = opts.scale || 1.25, name = opts.name || 'Chip', e = PL.chipNew({ W0: W0, H0: H0, w: Math.round(W0 * sc), h: Math.round(H0 * sc), parts: parts, name: name, kd: { code: code, text: text || 'Aa', cls: root.className, notes: notes } });
        if (px(rcs.opacity) && px(rcs.opacity) < 1) e.opacity = px(rcs.opacity); return e;
      } finally { stage.remove(); }
    });
  };
})();
