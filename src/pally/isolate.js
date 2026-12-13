/* Pally Blend isolation (Unlicense / CC0): a blend mode only mixes with its SIBLINGS, the things in the same group (the page itself counts as the group of everything that
   is not in a group). A group is drawn on its own clear layer first and then put on the page as one piece, so what is inside a group can never blend with what is outside.
   Used by the page on screen (every group gets an isolated wrapper) and by every picture of the page (PNG, PDF, thumbnails, bots). */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  var blended = function (e) { return !!(e && !e.hidden && e.blend && e.blend !== 'normal'); };
  /* the elements as a tree: { e } for a loose element, { g, kids } for a group (inner groups are nested) */
  PL.isoTree = function (p, els) {
    var chain = function (e) { var c = []; if (PL.gChain) c = PL.gChain(p, e).slice().reverse(); else if (e.g) c = [e.g]; return c; };   // outer group first
    function build(list, parent) {
      var out = [], taken = {};
      list.forEach(function (e, i) {
        if (taken[i]) return; var c = chain(e), at = parent ? c.indexOf(parent) + 1 : 0, next = c[at];
        if (!next) { out.push({ e: e }); return; }
        var sub = []; list.forEach(function (x, j) { if (!taken[j] && chain(x).indexOf(next) >= 0) { taken[j] = 1; sub.push(x); } });
        out.push({ g: next, kids: build(sub, next) });
      });
      return out;
    }
    return build(els, null);
  };
  var anyBlend = function (it) { return it.e ? blended(it.e) : it.kids.some(anyBlend); };
  /* null when nothing needs a layer (no blended element sits inside a group), so ordinary pages are drawn the plain way */
  PL.isoPlan = function (p) {
    if (!p || !p.els || !p.els.some(function (e) { return e.g && blended(e); })) return null;
    var tree = PL.isoTree(p, p.els.filter(function (e) { return !e.hidden && e.type !== 'adjust'; }));
    return tree.some(function (it) { return it.g && anyBlend(it); }) ? tree : null;
  };
  /* an isolated group is drawn twice: once on a clear layer (that gives its shape, the "where is something" mask) and once on a layer that starts with the PAGE BACKGROUND,
     so a blend mode inside the group always mixes with the background color too. The background layer is kept only where the group has something, and goes on the page as one piece. */
  PL.isoDraw = function (ctx, items, imgs, scale, drawEl, pg) {
    items.forEach(function (it) {
      if (it.e) { drawEl(ctx, it.e, imgs); return; }
      if (!anyBlend(it)) { PL.isoDraw(ctx, it.kids, imgs, scale, drawEl, pg); return; }   // nothing inside blends: no layer needed
      var W = ctx.canvas.width, H = ctx.canvas.height, mk = function () { var c = document.createElement('canvas'); c.width = W; c.height = H; var x = c.getContext('2d'); x.scale(scale, scale); return { c: c, x: x }; };
      var shape = mk(); PL.isoDraw(shape.x, it.kids, imgs, scale, drawEl, pg);
      var look = mk(); if (pg && PL.paintBg) PL.paintBg(look.x, pg); PL.isoDraw(look.x, it.kids, imgs, scale, drawEl, pg);
      look.x.save(); look.x.setTransform(1, 0, 0, 1, 0, 0); look.x.globalCompositeOperation = 'destination-in'; look.x.drawImage(shape.c, 0, 0); look.x.restore();
      ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(look.c, 0, 0); ctx.restore();
    });
  };
  /* on screen: a group that holds a blended element gets an isolating wrapper that has the page background at the bottom and is cut to the group's shape (a mask picture) */
  PL.isoDom = function (p, box, nodes) {
    var tree = PL.isoPlan(p); if (!tree) return; var bg = p.bg || { t: 'solid', c: '#fff' };
    var bgCss = bg.t === 'grad' && PL.cssGrad ? PL.cssGrad(bg, p.w, p.h) : (bg.c || '#fff');
    (function place(items, parent) {
      items.forEach(function (it) {
        if (it.e) { if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); return; }
        if (!anyBlend(it)) { place(it.kids, parent); return; }
        var w = document.createElement('div'), mask = ''; w.className = 'isog';
        try {
          var cv = document.createElement('canvas'); cv.width = Math.max(1, Math.round(p.w)); cv.height = Math.max(1, Math.round(p.h)); var cx = cv.getContext('2d'), imgs = {};
          (function pics(list) { list.forEach(function (x) { if (x.e) { var ci = PL.imgCache && x.e.type === 'image' && PL.imgCache[x.e.img]; if (ci && ci.im && ci.im.complete) imgs[x.e.id] = ci.im; } else pics(x.kids); }); })(it.kids);
          PL.isoDraw(cx, it.kids, imgs, 1, PL.drawEl, p); mask = 'url(' + cv.toDataURL('image/png') + ')';
        } catch (e) { mask = ''; }
        w.style.cssText = 'position:absolute;left:0;top:0;width:' + p.w + 'px;height:' + p.h + 'px;isolation:isolate;pointer-events:none' + (mask ? ';-webkit-mask-image:' + mask + ';mask-image:' + mask + ';-webkit-mask-size:100% 100%;mask-size:100% 100%' : '');
        var back = document.createElement('div'); back.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;background:' + bgCss; w.appendChild(back);
        parent.appendChild(w); place(it.kids, w);
      });
    })(tree, box);
  };
})();
