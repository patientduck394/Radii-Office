/* Pally Adjustments (Unlicense / CC0): adjustment layers (Hue / Saturation, Brightness / Contrast, Black and White, Invert, Sepia, Blur) that change everything beneath them.
   On screen an adjustment layer is a see-through box with a backdrop filter; in a downloaded picture the same filter is applied to what was drawn so far. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  PL.ADJ = {
    huesat: { name: 'Hue/Saturation', d: { hue: 0, sat: 0, light: 0, colorize: false } },
    bc: { name: 'Brightness/Contrast', d: { br: 0, co: 0 } },
    bw: { name: 'Black & White', d: { amt: 100, co: 10 } },
    invert: { name: 'Invert', d: { amt: 100 } },
    sepia: { name: 'Sepia', d: { amt: 80 } },
    blur: { name: 'Blur', d: { r: 6 } },
    clear: { name: 'Clear', d: {} }
  };
  PL.ADJLIST = ['huesat', 'bc', 'bw', 'invert', 'sepia', 'blur'];
  PL.adjCss = function (e) {
    var k = e.kind || 'huesat';
    if (k === 'huesat') return e.colorize ? 'sepia(1) hue-rotate(' + ((e.hue || 0) - 50) + 'deg) saturate(' + (1 + (e.sat || 0) / 50) + ') brightness(' + (1 + (e.light || 0) / 100) + ')' : 'hue-rotate(' + (e.hue || 0) + 'deg) saturate(' + Math.max(0, 1 + (e.sat || 0) / 100) + ') brightness(' + Math.max(0, 1 + (e.light || 0) / 100) + ')';
    if (k === 'bc') return 'brightness(' + Math.max(0, 1 + (e.br || 0) / 100) + ') contrast(' + Math.max(0, 1 + (e.co || 0) / 100) + ')';
    if (k === 'bw') return 'grayscale(' + (e.amt == null ? 100 : e.amt) / 100 + ') contrast(' + (1 + (e.co || 0) / 100) + ')';
    if (k === 'invert') return 'invert(' + (e.amt == null ? 100 : e.amt) / 100 + ')';
    if (k === 'sepia') return 'sepia(' + (e.amt == null ? 80 : e.amt) / 100 + ')';
    if (k === 'blur') return 'blur(' + (e.r || 0) + 'px)';
    return 'none';
  };
  PL.adjNew = function (kind, pg) { var k = PL.ADJ[kind] ? kind : 'huesat'; return Object.assign({ id: 'a' + Math.random().toString(36).slice(2, 9), type: 'adjust', kind: k, name: PL.ADJ[k].name, x: 0, y: 0, w: pg.w, h: pg.h, rot: 0, opacity: 1, locked: false, apply: 'below', pick: [] }, JSON.parse(JSON.stringify(PL.ADJ[k].d))); };
  // Which layers an adjustment changes. It never touches the page background. Everything below it (down to the nearest Clear layer), only the layer right below it,
  // or just the layers you picked. A Clear layer is a wall: adjustments above it do not reach the layers under it.
  function hasId(it, ids) { return it.e ? ids.indexOf(it.e.id) >= 0 : it.kids.some(function (k) { return hasId(k, ids); }); }
  PL.adjPlan = function (pg) {
    var items = []; pg.els.forEach(function (e) { if (e.hidden) return; items.push({ e: e }); });
    var isClear = function (it) { return it.e && it.e.type === 'adjust' && it.e.kind === 'clear'; };
    for (var i = 0; i < items.length; i++) {
      var e = items[i].e; if (!e || e.type !== 'adjust' || e.kind === 'clear') continue;
      var lo = 0; for (var j = i - 1; j >= 0; j--) if (isClear(items[j])) { lo = j + 1; break; }
      var cand = []; for (j = lo; j < i; j++) if (!isClear(items[j])) cand.push(j);
      if (e.apply === 'layer') cand = cand.slice(-1); else if (e.apply === 'pick') { var ids = e.pick || []; cand = cand.filter(function (k) { return hasId(items[k], ids); }); }
      if (!cand.length) { items.splice(i, 1); i--; continue; }
      var at = cand[cand.length - 1], grp = { adj: e, kids: cand.map(function (k) { return items[k]; }) }, gone = cand.concat([i]), out = [];
      for (j = 0; j < items.length; j++) { if (j === at) out.push(grp); else if (gone.indexOf(j) < 0) out.push(items[j]); }
      items = out; i = at;
    }
    return items.filter(function (it) { return !(it.e && it.e.type === 'adjust'); });
  };
  // the screen version: the layers an adjustment reaches are put in a wrapper that carries the filter
  PL.adjPaint = function (n, e) { n.className = 'el adj'; n.dataset.id = e.id; n.innerHTML = ''; n.style.cssText = 'display:none'; return n; };
  PL.adjDom = function (pg, box, nodes) {
    var plan = PL.adjPlan(pg); box.textContent = '';
    (function build(items, parent) { items.forEach(function (it) { if (it.adj) { var g = document.createElement('div'); g.className = 'adjg'; g.style.cssText = 'filter:' + PL.adjCss(it.adj) + ';opacity:' + (it.adj.opacity == null ? 1 : it.adj.opacity); build(it.kids, g); parent.appendChild(g); } else if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); }); })(plan, box);
    pg.els.forEach(function (e) { if (nodes[e.id] && !nodes[e.id].parentNode) box.appendChild(nodes[e.id]); });
  };
  // the picture version: each group is drawn alone on a clear sheet, then put back with the filter
  PL.adjDraw = function (ctx, items, imgs, pg, scale, drawEl) {
    items.forEach(function (it) {
      if (!it.adj) { drawEl(ctx, it.e, imgs); return; }
      var off = document.createElement('canvas'); off.width = ctx.canvas.width; off.height = ctx.canvas.height; var c2 = off.getContext('2d'); c2.scale(scale, scale); PL.adjDraw(c2, it.kids, imgs, pg, scale, drawEl);
      ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); if ('filter' in ctx) ctx.filter = PL.adjCss(it.adj); ctx.globalAlpha = it.adj.opacity == null ? 1 : it.adj.opacity; ctx.drawImage(off, 0, 0); ctx.restore();
    });
  };
})();
