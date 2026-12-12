/* Pally Chip: one element that holds several pieces (a base, shine, border, text...). It resizes like a single thing, and Disassemble turns it into a group of
   normal shapes and text you can move and change one by one. The pieces are stored for the chip's design size (W0 x H0) and scaled to the box. Unlicense. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  var SCALE_FX = { drop: ['x', 'y', 'b', 's'], inner: ['x', 'y', 'b'], oglow: ['b'], iglow: ['b'], outline: ['w'], bevel: ['d', 'b'], blur: ['r'], lshadow: ['l'], extrude: ['l'], istroke: ['w'], glitch: ['d'], motion: ['l'], reflect: ['g'], pattern: ['s'], pixel: ['s'] };
  /* the pieces, scaled to the chip's box. Positions are relative to the chip's top-left corner (no ids: they are not elements). */
  /* assembled, a chip made from a real style shows the style's own look (a picture drawn by the real CSS) with its text on top; taken apart, the pieces are used */
  PL.chipParts = function (e, apart) {
    var W0 = e.W0 || e.w, H0 = e.H0 || e.h, sx = e.w / W0, sy = e.h / H0, ks = Math.min(sx, sy), out = [], ex = !apart && e.kd && e.kd.exact;
    /* assembled, a chip made from a real style STRETCHES: its corners and text keep their size and only the middle grows (that is how you make it longer or wider).
       sc0 is the size the chip was made at; everything is drawn at that size, and the extra width and height are added in the middle */
    var sc0 = ex ? (e.kd.sc0 || (e.kd.sc0 = (Math.abs(sx - sy) < 0.02 ? sx : ks))) : 0, dw = ex ? e.w - W0 * sc0 : 0, dh = ex ? e.h - H0 * sc0 : 0;
    if (ex) {
      var capX = Math.max(4, Math.min(W0 / 2 - 2, H0 / 2 + 4)), capY = Math.max(4, Math.min(H0 / 2 - 2, H0 / 2 + 2)), M = 24;
      out.push({ type: 'image', src: ex.src, name: 'Style look', x: ex.x * sc0, y: ex.y * sc0, w: Math.max(2, ex.w * sc0 + dw), h: Math.max(2, ex.h * sc0 + dh), rot: 0, opacity: 1, radius: 0, id: e.id + '.x', slice: { l: M + capX, r: M + capX, t: M + capY, b: M + capY, k: sc0, px: ex.px || 3 } });
    }
    (e.parts || []).forEach(function (p, i) {
      if (ex && p.type !== 'text') return;
      if (ex && p.type === 'text') {
        var t0 = Object.assign({}, p); if (p.shadow) t0.shadow = clone(p.shadow);
        t0.size = Math.max(1, +(p.size * sc0).toFixed(2)); t0.w = p.w * sc0; t0.h = t0.size * 1.3; if (t0.ls) t0.ls = p.ls * sc0;
        t0.x = (p.x + p.w / 2) * sc0 + dw / 2 - t0.w / 2; t0.y = (p.y + p.h / 2) * sc0 + dh / 2 - t0.h / 2; t0.id = e.id + '.' + i; out.push(t0); return;
      }
      var q = Object.assign({}, p); if (p.fxs) q.fxs = clone(p.fxs); if (p.shadow) q.shadow = clone(p.shadow); q.x = p.x * sx; q.y = p.y * sy; q.w = p.w * sx; q.h = p.h * sy;
      if (q.type === 'text') { q.size = Math.max(1, +(p.size * ks).toFixed(2)); q.w = p.w * ks; q.h = q.size * 1.3; q.x = (p.x + p.w / 2) * sx - q.w / 2; q.y = (p.y + p.h / 2) * sy - q.h / 2; if (q.ls) q.ls = p.ls * ks; if (q.shadow) { q.shadow.x *= ks; q.shadow.y *= ks; q.shadow.b *= ks; } }
      else { if (Array.isArray(p.radius)) q.radius = p.radius.map(function (v) { return v * ks; }); else if (q.radius != null) q.radius = p.radius * ks; if (q.sw) q.sw = p.sw * ks; }
      (q.fxs || []).forEach(function (f) { (SCALE_FX[f.k] || []).forEach(function (k) { if (f[k] != null) f[k] = f[k] * ks; }); });
      q.id = e.id + '.' + i; out.push(q);
    });
    return out;
  };
  /* canvas: the chip is drawn in its own frame (drawEl has already moved to the chip's top-left corner) */
  PL.chipDraw = function (ctx, e, imgs, drawEl) { PL.chipParts(e).forEach(function (p) { drawEl(ctx, p, imgs); }); };
  /* page on screen: the pieces go inside the chip's box */
  PL.chipDom = function (n, e, paint) {
    n.textContent = ''; PL.chipParts(e).forEach(function (p) { var c = paint(document.createElement('div'), p); c.className = 'cp' + (p.type === 'text' ? ' ptxt' : ''); c.removeAttribute('data-id'); c.style.pointerEvents = 'none'; n.appendChild(c); });
  };
  /* the pieces as normal elements on the page (what Disassemble makes) */
  PL.chipExpand = function (e) {
    var rad = (e.rot || 0) * Math.PI / 180, c = Math.cos(rad), s = Math.sin(rad), cx = e.x + e.w / 2, cy = e.y + e.h / 2, fx = e.flipX ? -1 : 1, fy = e.flipY ? -1 : 1, g = PL.uid();
    return PL.chipParts(e, true).map(function (p) {
      var q = clone(p), mx = (p.x + p.w / 2 - e.w / 2) * fx, my = (p.y + p.h / 2 - e.h / 2) * fy, X = cx + mx * c - my * s, Y = cy + mx * s + my * c;
      q.id = PL.uid(); q.x = X - q.w / 2; q.y = Y - q.h / 2; q.rot = ((p.rot || 0) * fx * fy + (e.rot || 0)) % 360; if (fx < 0) q.flipX = !p.flipX; if (fy < 0) q.flipY = !p.flipY; q.opacity = (p.opacity == null ? 1 : p.opacity) * (e.opacity == null ? 1 : e.opacity); q.g = g; q.blend = e.blend || p.blend; q.name = p.name || (p.type === 'text' ? p.text : 'Piece'); return q;
    });
  };
  PL.chipNew = function (o) {
    var e = Object.assign({ id: PL.uid(), type: 'chip', x: 0, y: 0, w: o.W0, h: o.H0, rot: 0, opacity: 1, name: 'Chip' }, o); return e;
  };
})();
