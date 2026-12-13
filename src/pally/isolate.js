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
  PL.isoDraw = function (ctx, items, imgs, scale, drawEl) {
    items.forEach(function (it) {
      if (it.e) { drawEl(ctx, it.e, imgs); return; }
      if (!anyBlend(it)) { PL.isoDraw(ctx, it.kids, imgs, scale, drawEl); return; }   // nothing inside blends: no layer needed
      var off = document.createElement('canvas'); off.width = ctx.canvas.width; off.height = ctx.canvas.height; var c2 = off.getContext('2d'); c2.scale(scale, scale);
      PL.isoDraw(c2, it.kids, imgs, scale, drawEl);
      ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(off, 0, 0); ctx.restore();
    });
  };
  /* on screen: groups that hold a blended element get a wrapper that isolates them (a box of no size, so it never gets in the way of clicks) */
  PL.isoDom = function (p, box, nodes) {
    var tree = PL.isoPlan(p); if (!tree) return;
    (function place(items, parent) {
      items.forEach(function (it) {
        if (it.e) { if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); return; }
        if (!anyBlend(it)) { place(it.kids, parent); return; }
        var w = document.createElement('div'); w.className = 'isog'; w.style.cssText = 'position:absolute;left:0;top:0;width:0;height:0;isolation:isolate'; parent.appendChild(w); place(it.kids, w);
      });
    })(tree, box);
  };
})();
