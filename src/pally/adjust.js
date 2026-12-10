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
    blur: { name: 'Blur', d: { r: 6 } }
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
  // where the adjustment works: the whole page, or just the layer right under it
  PL.adjBox = function (pg, e) {
    if (e.clip) { var i = pg.els.indexOf(e); for (var j = i - 1; j >= 0; j--) { var b = pg.els[j]; if (b.type !== 'adjust') return { x: b.x, y: b.y, w: b.w, h: b.h }; } }
    return { x: 0, y: 0, w: pg.w, h: pg.h };
  };
  PL.adjNew = function (kind, pg) { var k = PL.ADJ[kind] ? kind : 'huesat'; return Object.assign({ id: 'a' + Math.random().toString(36).slice(2, 9), type: 'adjust', kind: k, name: PL.ADJ[k].name, x: 0, y: 0, w: pg.w, h: pg.h, rot: 0, opacity: 1, locked: false }, JSON.parse(JSON.stringify(PL.ADJ[k].d))); };
  // the picture version: the filtered copy of everything drawn so far goes back on top
  PL.drawAdjust = function (ctx, cv, e, pg, scale) {
    if (!('filter' in ctx)) return; var b = PL.adjBox(pg, e), c2 = document.createElement('canvas'); c2.width = cv.width; c2.height = cv.height; c2.getContext('2d').drawImage(cv, 0, 0);
    ctx.save(); ctx.beginPath(); ctx.rect(b.x, b.y, b.w, b.h); ctx.clip(); ctx.globalAlpha = e.opacity == null ? 1 : e.opacity; ctx.filter = PL.adjCss(e); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(c2, 0, 0); ctx.restore();
  };
  // the screen version: a node whose backdrop is filtered
  PL.adjPaint = function (n, e, pg) {
    var b = PL.adjBox(pg, e); n.className = 'el adj' + (e.hidden ? ' off' : ''); n.dataset.id = e.id; n.innerHTML = '';
    n.style.cssText = 'left:' + b.x + 'px;top:' + b.y + 'px;width:' + b.w + 'px;height:' + b.h + 'px;opacity:' + (e.opacity == null ? 1 : e.opacity) + ';pointer-events:none;--adj:' + PL.adjCss(e) + ';' + (e.hidden ? 'display:none;' : '');
  };
})();
