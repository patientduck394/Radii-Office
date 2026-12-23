/* Pally Effects (Unlicense / CC0): a real effect stack for shapes, paths and pictures, drawn with the canvas so the screen and the exported file match.
   e.fxs is a list of { k, on, ... }: drop, inner, oglow, iglow, outline, overlay, bevel, blur. Each is drawn from the element's own alpha shape. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  PL.FXKINDS = {
    drop: { name: 'Drop shadow', d: { x: 0, y: 10, b: 24, s: 0, c: '#000000', o: 0.35 } },
    inner: { name: 'Inner shadow', d: { x: 0, y: 6, b: 12, c: '#000000', o: 0.4 } },
    oglow: { name: 'Outer glow', d: { b: 24, i: 1, c: '#ff8a1f', o: 0.8 } },
    iglow: { name: 'Inner glow', d: { b: 16, c: '#ffffff', o: 0.7 } },
    outline: { name: 'Outline', d: { w: 6, c: '#ffffff', o: 1 } },
    overlay: { name: 'Color overlay', d: { c: '#ff8a1f', o: 0.5 } },
    bevel: { name: 'Bevel', d: { d: 6, b: 6, hi: '#ffffff', sh: '#000000', o: 0.55 } },
    blur: { name: 'Layer blur', d: { r: 6 } },
    lshadow: { name: 'Long shadow', d: { a: 45, l: 60, c: '#000000', o: 0.3 } },
    extrude: { name: '3D extrude', d: { a: 50, l: 18, c: '#1e293b', o: 1 } },
    istroke: { name: 'Inside stroke', d: { w: 5, c: '#ffffff', o: 1 } },
    glitch: { name: 'RGB glitch', d: { d: 7, c: '#00e5ff', c2: '#ff2bd6', o: 0.85 } },
    motion: { name: 'Motion blur', d: { a: 0, l: 36, o: 1 } },
    reflect: { name: 'Reflection', d: { g: 6, h: 55, o: 0.4 } },
    shine: { name: 'Gloss shine', d: { a: 120, w: 34, p: 40, o: 0.55, c: '#ffffff' } },
    pattern: { name: 'Pattern', d: { t: 1, s: 12, a: 45, c: '#000000', o: 0.2 } },
    grain: { name: 'Film grain', d: { amt: 0.3, s: 1, c: '#000000' } },
    pixel: { name: 'Pixelate', d: { s: 8 } },
    filter: { name: 'Color adjust', d: { br: 100, ct: 100, sa: 100, hue: 0, gray: 0 } },
    duotone: { name: 'Duotone', d: { c: '#1e1b4b', c2: '#fbbf24', o: 1 } },
    bgblur: { name: 'Background blur', d: { r: 12 } },
    bgtint: { name: 'Background tint', d: { c: '#ffffff', o: 0.35 } }
  };
  PL.FXLIST = ['drop', 'inner', 'oglow', 'iglow', 'outline', 'overlay', 'bevel', 'blur', 'lshadow', 'extrude', 'istroke', 'glitch', 'motion', 'reflect', 'shine', 'pattern', 'grain', 'pixel', 'filter', 'duotone', 'bgblur', 'bgtint'];
  PL.fxNew = function (k) { return Object.assign({ k: k, on: true }, JSON.parse(JSON.stringify(PL.FXKINDS[k].d))); };
  PL.hasFxs = function (e) { return !!(e && ((PL.warpOn && PL.warpOn(e)) || (e.fxs && e.fxs.some(function (f) { return f.on !== false && f.k !== 'bgblur' && f.k !== 'bgtint'; })) || (e.photo && PL.photoActive && PL.photoActive(e.photo)))); };
  // text used to have its own one-pick effects (e.fx); they are turned into stack effects (e.fxs) the first time the text is drawn
  PL.fxMigrate = function (e) {
    if (!e || e.type !== 'text' || !e.fx) return;
    var f = e.fx, add = null; delete e.fx;
    if (f.k === 'shadow' || f.k === 'lift') add = { k: 'drop', on: true, x: 0, y: f.d || 8, b: f.b || 14, s: 0, c: f.c || '#000000', o: f.w == null ? 0.4 : f.w };
    else if (f.k === 'outline' || f.k === 'hollow' || f.k === 'splice') add = { k: 'outline', on: true, w: f.w || 3, c: f.c || '#14161f', o: 1 };
    else if (f.k === 'glow' || f.k === 'neon') add = { k: 'oglow', on: true, b: f.b || 22, i: f.k === 'neon' ? 2 : 1, c: f.c || '#ffd23f', o: 0.9 };
    else if (f.k === 'glitch') add = { k: 'glitch', on: true, d: f.d || 5, c: f.c || '#00e5ff', c2: f.c2 || '#ff2bd6', o: 0.85 };
    else if (f.k === 'echo') add = { k: 'lshadow', on: true, a: 45, l: (f.d || 8) * 2, c: f.c || '#ff8a1f', o: 0.4 };
    if (add) e.fxs = (e.fxs || []).concat([add]);
  };
  function active(e) { return (e.fxs || []).filter(function (f) { return f.on !== false && PL.FXKINDS[f.k]; }); }
  PL.fxPad = function (e) {
    var p = 4; active(e).forEach(function (f) {
      var v = 0;
      if (f.k === 'drop') v = Math.max(Math.abs(f.x), Math.abs(f.y)) + f.b * 1.2 + (f.s || 0); else if (f.k === 'oglow') v = f.b * 1.4; else if (f.k === 'outline') v = f.w + 2; else if (f.k === 'blur') v = f.r * 3;
      else if (f.k === 'lshadow' || f.k === 'extrude') v = f.l + 2; else if (f.k === 'glitch') v = f.d + 2; else if (f.k === 'motion') v = f.l / 2 + 2; else if (f.k === 'reflect') v = e.h * f.h / 100 + f.g + 4;
      p = Math.max(p, v + 6);
    }); if (PL.warpPad) p = Math.max(p, PL.warpPad(e) + 6); return Math.ceil(p);
  };
  function mk(W, H) { var c = document.createElement('canvas'); c.width = W; c.height = H; return c; }
  function tint(B, color) { var c = mk(B.width, B.height), x = c.getContext('2d'); x.drawImage(B, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = color; x.fillRect(0, 0, c.width, c.height); return c; }
  function shifted(B, dx, dy, blur) {   // the alpha of B, moved and softened (drawn as a shadow so only the shadow shows)
    var c = mk(B.width, B.height), x = c.getContext('2d'), off = B.width + 50; x.shadowColor = '#000'; x.shadowBlur = Math.max(0, blur); x.shadowOffsetX = off + dx; x.shadowOffsetY = dy; x.drawImage(B, -off, 0); return c;
  }
  function dilate(B, r) { if (r <= 0.5) return B; var c = mk(B.width, B.height), x = c.getContext('2d'), n = Math.max(12, Math.min(48, Math.ceil(r * 4))); for (var i = 0; i < n; i++) { var a = i / n * Math.PI * 2; x.drawImage(B, Math.cos(a) * r, Math.sin(a) * r); } x.drawImage(B, 0, 0); return c; }
  function inner(B, dx, dy, blur, color, o, into) {
    var A = shifted(B, dx, dy, blur), I = mk(B.width, B.height), x = I.getContext('2d');
    x.fillStyle = color; x.fillRect(0, 0, I.width, I.height); x.globalCompositeOperation = 'destination-out'; x.drawImage(A, 0, 0); x.globalCompositeOperation = 'destination-in'; x.drawImage(B, 0, 0);
    into.globalAlpha = o; into.drawImage(I, 0, 0); into.globalAlpha = 1;
  }
  function rgbOf(c) { var m = /^#?([0-9a-f]{6})$/i.exec(String(c || '')); if (m) { var n = parseInt(m[1], 16); return [n >> 16 & 255, n >> 8 & 255, n & 255]; } m = /^#?([0-9a-f]{3})$/i.exec(String(c || '')); if (m) { var h = m[1]; return [parseInt(h[0] + h[0], 16), parseInt(h[1] + h[1], 16), parseInt(h[2] + h[2], 16)]; } m = /rgba?\(\s*(\d+)[ ,]+(\d+)[ ,]+(\d+)/.exec(String(c || '')); return m ? [+m[1], +m[2], +m[3]] : [0, 0, 0]; }
  function withA(c, a) { var r = rgbOf(c); return 'rgba(' + r[0] + ',' + r[1] + ',' + r[2] + ',' + a + ')'; }
  function filtered(B, css) { var c = mk(B.width, B.height), x = c.getContext('2d'); if ('filter' in x) x.filter = css; x.drawImage(B, 0, 0); return c; }
  function pixelate(B, size) { var s = Math.max(1, Math.round(size)), w = Math.max(1, Math.ceil(B.width / s)), h = Math.max(1, Math.ceil(B.height / s)), sm = mk(w, h), sx = sm.getContext('2d'); sx.drawImage(B, 0, 0, w, h); var c = mk(B.width, B.height), x = c.getContext('2d'); x.imageSmoothingEnabled = false; x.drawImage(sm, 0, 0, w, h, 0, 0, w * s, h * s); return c; }
  function duotone(B, c1, c2, o) {
    var c = mk(B.width, B.height), x = c.getContext('2d'); x.drawImage(B, 0, 0); var d = x.getImageData(0, 0, c.width, c.height), px = d.data, A = rgbOf(c1), D = rgbOf(c2);
    for (var i = 0; i < px.length; i += 4) { if (!px[i + 3]) continue; var l = (0.2126 * px[i] + 0.7152 * px[i + 1] + 0.0722 * px[i + 2]) / 255; px[i] = A[0] + (D[0] - A[0]) * l; px[i + 1] = A[1] + (D[1] - A[1]) * l; px[i + 2] = A[2] + (D[2] - A[2]) * l; }
    x.putImageData(d, 0, 0); if (o >= 0.999) return c; var out = mk(B.width, B.height), ox = out.getContext('2d'); ox.drawImage(B, 0, 0); ox.globalAlpha = o; ox.globalCompositeOperation = 'source-atop'; ox.drawImage(c, 0, 0); return out;
  }
  function trail(B, color, ang, len, q, step) { var T = mk(B.width, B.height), tx = T.getContext('2d'), tn = tint(B, color), a = ang * Math.PI / 180, n = Math.max(1, Math.round(len * q / (step || 1))); for (var i = n; i >= 0; i--) { var d = i / n * len * q; tx.drawImage(tn, Math.cos(a) * d, Math.sin(a) * d); } return T; }
  function seeded(seed) { var t = seed >>> 0; return function () { t += 0x6D2B79F5; var r = Math.imul(t ^ t >>> 15, 1 | t); r ^= r + Math.imul(r ^ r >>> 7, 61 | r); return ((r ^ r >>> 14) >>> 0) / 4294967296; }; }
  function patternTile(f, q) {
    var S = Math.max(2, f.s * q), T = Math.round(S * 2), c = mk(T, T), x = c.getContext('2d'); x.fillStyle = f.c; x.strokeStyle = f.c; x.lineWidth = Math.max(1, S * 0.35);
    var t = Math.round(f.t || 1); if (t === 2) { x.beginPath(); x.arc(T / 2, T / 2, S * 0.4, 0, 7); x.fill(); } else if (t === 3) { x.beginPath(); x.moveTo(0, T / 2); x.lineTo(T, T / 2); x.moveTo(T / 2, 0); x.lineTo(T / 2, T); x.stroke(); } else { x.fillRect(0, 0, T, S); }
    return c;
  }
  // draws the element with its effects at the current origin (the element's own top-left); drawEl is the plain renderer
  PL.fxStackDraw = function (ctx, e, imgs, drawEl) {
    var t = ctx.getTransform(), q = Math.max(1, Math.min(4, Math.hypot(t.a, t.b))), p = PL.fxPad(e), W = Math.ceil((e.w + 2 * p) * q), H = Math.ceil((e.h + 2 * p) * q);
    var B = mk(W, H), bc = B.getContext('2d'); bc.scale(q, q); bc.translate(p, p);
    drawEl(bc, Object.assign({}, e, { x: 0, y: 0, rot: 0, flipX: false, flipY: false, opacity: 1, blend: 'normal', shadow: null, fxs: null, photo: null, warp: null, blur: 0 }), imgs);
    if (e.photo && PL.photoProcess) B = PL.photoProcess(B, e.photo, q);
    if (PL.warpOn && PL.warpOn(e)) B = PL.warpApply(B, e, q, p);   // bend it before anything is drawn around it
    var R = mk(W, H), rc = R.getContext('2d'), list = active(e), blur = 0, skipBase = false;
    // changes to the picture itself come first, in the order of the stack
    list.forEach(function (f) {
      if (f.k === 'filter') B = filtered(B, 'brightness(' + f.br + '%) contrast(' + f.ct + '%) saturate(' + f.sa + '%) hue-rotate(' + f.hue + 'deg) grayscale(' + f.gray + '%)');
      else if (f.k === 'pixel') B = pixelate(B, f.s * q);
      else if (f.k === 'duotone') B = duotone(B, f.c, f.c2, f.o);
    });
    // under the picture
    list.forEach(function (f) {
      if (f.k === 'drop') { var m = tint(shifted(dilate(B, (f.s || 0) * q), f.x * q, f.y * q, f.b * q), f.c); rc.globalAlpha = f.o; rc.drawImage(m, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'oglow') { var g = tint(shifted(B, 0, 0, f.b * q), f.c); rc.globalAlpha = Math.min(1, f.o); for (var i = 0; i < Math.max(1, Math.round(f.i || 1)); i++) rc.drawImage(g, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'outline') { var d = tint(dilate(B, f.w * q), f.c); rc.globalAlpha = f.o; rc.drawImage(d, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'blur') blur += f.r;
      else if (f.k === 'lshadow') { var ls = trail(B, f.c, f.a, f.l, q, 1.5); rc.globalAlpha = f.o; rc.drawImage(ls, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'extrude') { var ex = trail(B, f.c, f.a, f.l, q, 1); rc.globalAlpha = f.o; rc.drawImage(ex, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'glitch') { var an = tint(B, f.c2), bn = tint(B, f.c); rc.globalAlpha = f.o; rc.drawImage(an, f.d * q, 0); rc.drawImage(bn, -f.d * q, 0); rc.globalAlpha = 1; }
      else if (f.k === 'reflect') {
        var rf = mk(W, H), rx = rf.getContext('2d'), top = (p + e.h + f.g) * q, hh = Math.max(1, e.h * f.h / 100 * q); rx.save(); rx.translate(0, (p + e.h) * q * 2 + f.g * q); rx.scale(1, -1); rx.drawImage(B, 0, 0); rx.restore();
        var gr = rx.createLinearGradient(0, top, 0, top + hh); gr.addColorStop(0, 'rgba(0,0,0,' + f.o + ')'); gr.addColorStop(1, 'rgba(0,0,0,0)'); rx.globalCompositeOperation = 'destination-in'; rx.fillStyle = gr; rx.fillRect(0, 0, W, H); rc.drawImage(rf, 0, 0);
      }
      else if (f.k === 'motion') skipBase = true;
    });
    list.forEach(function (f) {
      if (f.k !== 'motion') return; var n = Math.max(2, Math.min(28, Math.ceil(f.l * q / 2))), a = f.a * Math.PI / 180;
      for (var i = 0; i < n; i++) { var d = (i / (n - 1) - 0.5) * f.l * q; rc.globalAlpha = Math.min(1, f.o) / (i + 1) + (f.o < 1 ? 0 : 0); rc.drawImage(B, Math.cos(a) * d, Math.sin(a) * d); } rc.globalAlpha = 1;
    });
    if (!skipBase) rc.drawImage(B, 0, 0);
    // over the picture
    list.forEach(function (f) {
      if (f.k === 'overlay') { rc.globalAlpha = f.o; rc.globalCompositeOperation = 'source-atop'; rc.fillStyle = f.c; rc.fillRect(0, 0, W, H); rc.globalCompositeOperation = 'source-over'; rc.globalAlpha = 1; }
      else if (f.k === 'inner') inner(B, f.x * q, f.y * q, f.b * q, f.c, f.o, rc);
      else if (f.k === 'iglow') inner(B, 0, 0, f.b * q, f.c, f.o, rc);
      else if (f.k === 'bevel') { inner(B, f.d * q, f.d * q, f.b * q, f.hi, f.o, rc); inner(B, -f.d * q, -f.d * q, f.b * q, f.sh, f.o, rc); }
      else if (f.k === 'istroke') { var iv = mk(W, H), ix = iv.getContext('2d'); ix.fillStyle = '#000'; ix.fillRect(0, 0, W, H); ix.globalCompositeOperation = 'destination-out'; ix.drawImage(B, 0, 0); var ring = tint(dilate(iv, f.w * q), f.c), rx2 = ring.getContext('2d'); rx2.globalCompositeOperation = 'destination-in'; rx2.drawImage(B, 0, 0); rc.globalAlpha = f.o; rc.drawImage(ring, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'shine') {
        var ang = f.a * Math.PI / 180, ux = Math.cos(ang), uy = Math.sin(ang), bw = e.w * q, bh = e.h * q, L = Math.abs(bw * ux) + Math.abs(bh * uy) || 1, cx = (p * q + bw / 2) + ux * (f.p / 100 - 0.5) * L, cy = (p * q + bh / 2) + uy * (f.p / 100 - 0.5) * L, hw = f.w / 200 * L, g = rc.createLinearGradient(cx - ux * hw, cy - uy * hw, cx + ux * hw, cy + uy * hw);
        g.addColorStop(0, withA(f.c, 0)); g.addColorStop(0.5, withA(f.c, 1)); g.addColorStop(1, withA(f.c, 0)); rc.globalAlpha = f.o; rc.globalCompositeOperation = 'source-atop'; rc.fillStyle = g; rc.fillRect(0, 0, W, H); rc.globalCompositeOperation = 'source-over'; rc.globalAlpha = 1;
      }
      else if (f.k === 'pattern') { var pt = rc.createPattern(patternTile(f, q), 'repeat'); if (pt && pt.setTransform && window.DOMMatrix) pt.setTransform(new DOMMatrix().rotate(f.a)); rc.globalAlpha = f.o; rc.globalCompositeOperation = 'source-atop'; rc.fillStyle = pt || f.c; rc.fillRect(0, 0, W, H); rc.globalCompositeOperation = 'source-over'; rc.globalAlpha = 1; }
      else if (f.k === 'grain') {
        var tile = mk(128, 128), tx = tile.getContext('2d'), id = tx.createImageData(128, 128), rnd = seeded(20261210), cc = rgbOf(f.c); for (var gi = 0; gi < id.data.length; gi += 4) { var white = rnd() > 0.5; id.data[gi] = white ? 255 : cc[0]; id.data[gi + 1] = white ? 255 : cc[1]; id.data[gi + 2] = white ? 255 : cc[2]; id.data[gi + 3] = Math.round(255 * rnd()); }
        tx.putImageData(id, 0, 0); var gp = rc.createPattern(tile, 'repeat'); if (gp && gp.setTransform && window.DOMMatrix) gp.setTransform(new DOMMatrix().scale(Math.max(0.5, f.s * q))); rc.globalAlpha = f.amt; rc.globalCompositeOperation = 'source-atop'; rc.fillStyle = gp || '#888'; rc.fillRect(0, 0, W, H); rc.globalCompositeOperation = 'source-over'; rc.globalAlpha = 1;
      }
    });
    ctx.save(); if (blur > 0 && 'filter' in ctx) ctx.filter = 'blur(' + (blur * q) + 'px)';
    ctx.drawImage(R, -p, -p, W / q, H / q); ctx.restore();
  };
  // for the page on screen: a canvas that shows the element with its effects (the element node positions it)
  PL.fxCanvas = function (e, imgs) {
    var p = PL.fxPad(e), q = 2, c = document.createElement('canvas'); c.width = Math.ceil((e.w + 2 * p) * q); c.height = Math.ceil((e.h + 2 * p) * q);
    c.style.cssText = 'position:absolute;left:' + -p + 'px;top:' + -p + 'px;width:' + (e.w + 2 * p) + 'px;height:' + (e.h + 2 * p) + 'px;pointer-events:none';
    var ctx = c.getContext('2d'); ctx.scale(q, q); ctx.translate(p, p);
    PL.drawEl(ctx, Object.assign({}, e, { x: 0, y: 0, rot: 0, flipX: false, flipY: false, opacity: 1, blend: 'normal' }), imgs); return c;
  };
})();
