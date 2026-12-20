/* Pally glass: a background blur and a background tint for shapes and pictures. They only do something when the thing is see-through
   (Opacity under 100 or a fill with transparency), because otherwise nothing behind it can be seen. Unlicense. */
(function () {
  'use strict';
  var PL = window.PL; if (!PL) return;
  function alphaOf(c) { if (!c) return 1; if (typeof c === 'string') { var p = window.PallyPicker ? PallyPicker.parse(c) : null; return p ? p.a : 1; } return 1; }
  /* is there any transparency to see through? */
  PL.isTrans = function (e) {
    if (!e) return false; if (e.opacity != null && e.opacity < 0.999) return true;
    var f = e.fill; if (!f) return false;
    if (typeof f === 'string') return alphaOf(f) < 0.999;
    return PL.gradStops ? PL.gradStops(f).some(function (s) { return alphaOf(s[1]) < 0.999; }) : false;
  };
  PL.bgOn = function (e) { return !!e && (e.type === 'shape' || e.type === 'image') && !e.open && ((e.bgblur || 0) > 0 || (e.bgtint && (e.bgtinta == null || e.bgtinta > 0))); };
  PL.bgActive = function (e) { return PL.bgOn(e) && PL.isTrans(e); };
  function tintCss(e) {
    if (!e.bgtint) return ''; var p = window.PallyPicker ? PallyPicker.parse(e.bgtint) : null; if (!p) return '';
    var a = (e.bgtinta == null ? 35 : e.bgtinta) / 100 * (p.a == null ? 1 : p.a); return 'rgba(' + Math.round(p.r) + ',' + Math.round(p.g) + ',' + Math.round(p.b) + ',' + +a.toFixed(3) + ')';
  }
  function shapePath(e) { if (e.type === 'shape') return PL.shapeD(e); var r = Math.min(Array.isArray(e.radius) ? Math.max.apply(null, e.radius) : (e.radius || 0), e.w / 2, e.h / 2); return r > 0 ? 'M' + r + ' 0H' + (e.w - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + e.w + ' ' + r + 'V' + (e.h - r) + 'A' + r + ' ' + r + ' 0 0 1 ' + (e.w - r) + ' ' + e.h + 'H' + r + 'A' + r + ' ' + r + ' 0 0 1 0 ' + (e.h - r) + 'V' + r + 'A' + r + ' ' + r + ' 0 0 1 ' + r + ' 0Z' : 'M0 0H' + e.w + 'V' + e.h + 'H0Z'; }
  /* on screen: the element's own opacity and filter move to an inner layer, so the glass layer can see the page behind it */
  PL.bgDom = function (n, e) {
    if (!PL.bgActive(e)) return;
    var inner = document.createElement('div'); inner.className = 'bgi'; inner.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;opacity:' + n.style.opacity + ';' + (n.style.filter ? 'filter:' + n.style.filter + ';' : '');
    while (n.firstChild) inner.appendChild(n.firstChild);
    n.style.opacity = '1'; n.style.filter = '';
    var g = document.createElement('div'); g.className = 'bgb'; var eo = e.type === 'shape' && (PL.SHAPES[e.shape] || {}).evenodd, t = tintCss(e);
    g.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;clip-path:path(' + (eo ? "evenodd," : '') + "'" + shapePath(e) + "');" + ((e.bgblur || 0) > 0 ? '-webkit-backdrop-filter:blur(' + e.bgblur + 'px);backdrop-filter:blur(' + e.bgblur + 'px);' : '') + (t ? 'background:' + t + ';' : '');
    n.appendChild(g); n.appendChild(inner);
  };
  /* in a picture: copy what was drawn so far, blur the copy, and put it back inside the shape */
  PL.bgDraw = function (ctx, e) {
    if (!PL.bgActive(e) || !ctx.getTransform) return;
    var cv = ctx.canvas, T0 = ctx.getTransform(), sc = Math.hypot(T0.a, T0.b) || 1, blur = (e.bgblur || 0) * sc, snap = null;
    if (blur > 0) { snap = document.createElement('canvas'); snap.width = cv.width; snap.height = cv.height; var s2 = snap.getContext('2d'); if ('filter' in s2) s2.filter = 'blur(' + blur + 'px)'; s2.drawImage(cv, 0, 0); }
    ctx.save();
    ctx.translate(e.x + e.w / 2, e.y + e.h / 2); ctx.rotate((e.rot || 0) * Math.PI / 180); if (e.flipX || e.flipY) ctx.scale(e.flipX ? -1 : 1, e.flipY ? -1 : 1); ctx.translate(-e.w / 2, -e.h / 2);
    var eo = e.type === 'shape' && (PL.SHAPES[e.shape] || {}).evenodd; ctx.clip(new Path2D(shapePath(e)), eo ? 'evenodd' : 'nonzero');
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    if (snap) { ctx.clearRect(0, 0, cv.width, cv.height); ctx.drawImage(snap, 0, 0); }
    var t = tintCss(e); if (t) { ctx.fillStyle = t; ctx.fillRect(0, 0, cv.width, cv.height); }
    ctx.restore();
  };
})();
