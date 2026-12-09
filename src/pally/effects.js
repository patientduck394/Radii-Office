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
    blur: { name: 'Layer blur', d: { r: 6 } }
  };
  PL.FXLIST = ['drop', 'inner', 'oglow', 'iglow', 'outline', 'overlay', 'bevel', 'blur'];
  PL.fxNew = function (k) { return Object.assign({ k: k, on: true }, JSON.parse(JSON.stringify(PL.FXKINDS[k].d))); };
  PL.hasFxs = function (e) { return !!(e && e.fxs && e.fxs.some(function (f) { return f.on !== false; })); };
  function active(e) { return (e.fxs || []).filter(function (f) { return f.on !== false && PL.FXKINDS[f.k]; }); }
  PL.fxPad = function (e) { var p = 4; active(e).forEach(function (f) { var v = 0; if (f.k === 'drop') v = Math.max(Math.abs(f.x), Math.abs(f.y)) + f.b * 1.2 + (f.s || 0); else if (f.k === 'oglow') v = f.b * 1.4; else if (f.k === 'outline') v = f.w + 2; else if (f.k === 'blur') v = f.r * 3; p = Math.max(p, v + 6); }); return Math.ceil(p); };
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
  // draws the element with its effects at the current origin (the element's own top-left); drawEl is the plain renderer
  PL.fxStackDraw = function (ctx, e, imgs, drawEl) {
    var t = ctx.getTransform(), q = Math.max(1, Math.min(4, Math.hypot(t.a, t.b))), p = PL.fxPad(e), W = Math.ceil((e.w + 2 * p) * q), H = Math.ceil((e.h + 2 * p) * q);
    var B = mk(W, H), bc = B.getContext('2d'); bc.scale(q, q); bc.translate(p, p);
    drawEl(bc, Object.assign({}, e, { x: 0, y: 0, rot: 0, flipX: false, flipY: false, opacity: 1, blend: 'normal', shadow: null, fxs: null, blur: 0 }), imgs);
    var R = mk(W, H), rc = R.getContext('2d'), list = active(e), blur = 0;
    // under the picture
    list.forEach(function (f) {
      if (f.k === 'drop') { var m = tint(shifted(dilate(B, (f.s || 0) * q), f.x * q, f.y * q, f.b * q), f.c); rc.globalAlpha = f.o; rc.drawImage(m, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'oglow') { var g = tint(shifted(B, 0, 0, f.b * q), f.c); rc.globalAlpha = Math.min(1, f.o); for (var i = 0; i < Math.max(1, Math.round(f.i || 1)); i++) rc.drawImage(g, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'outline') { var d = tint(dilate(B, f.w * q), f.c); rc.globalAlpha = f.o; rc.drawImage(d, 0, 0); rc.globalAlpha = 1; }
      else if (f.k === 'blur') blur += f.r;
    });
    rc.drawImage(B, 0, 0);
    // over the picture
    list.forEach(function (f) {
      if (f.k === 'overlay') { rc.globalAlpha = f.o; rc.globalCompositeOperation = 'source-atop'; rc.fillStyle = f.c; rc.fillRect(0, 0, W, H); rc.globalCompositeOperation = 'source-over'; rc.globalAlpha = 1; }
      else if (f.k === 'inner') inner(B, f.x * q, f.y * q, f.b * q, f.c, f.o, rc);
      else if (f.k === 'iglow') inner(B, 0, 0, f.b * q, f.c, f.o, rc);
      else if (f.k === 'bevel') { inner(B, f.d * q, f.d * q, f.b * q, f.hi, f.o, rc); inner(B, -f.d * q, -f.d * q, f.b * q, f.sh, f.o, rc); }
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
