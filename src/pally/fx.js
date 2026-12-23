/* Pally effects (Unlicense / CC0): outline, shadow, glow, neon, echo, splice, glitch, hollow, lift, background and blur.
   The page on screen (CSS) and the picture you download (canvas) are drawn from the same data: e.fx = { k, c, c2, w, b, d, r }. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  var P = {
    none: { name: 'None', all: true },
    shadow: { name: 'Shadow', all: true, d: { c: '#000000', w: 0.45, b: 14, d: 8 } },
    lift: { name: 'Lift', all: true, d: { c: '#000000', w: 0.3, b: 18, d: 10 } },
    outline: { name: 'Outline', all: true, d: { c: '#14161f', w: 4 } },
    glow: { name: 'Glow', all: true, d: { c: '#ffd23f', b: 24 } },
    neon: { name: 'Neon', all: true, d: { c: '#ff2bd6', b: 22 } },
    hollow: { name: 'Hollow', text: true, d: { c: '#14161f', w: 3 } },
    splice: { name: 'Splice', text: true, d: { c: '#14161f', c2: '#ff7f11', w: 3, d: 8 } },
    echo: { name: 'Echo', text: true, d: { c: '#ff8a1f', d: 8 } },
    glitch: { name: 'Glitch', text: true, d: { c: '#00e5ff', c2: '#ff2bd6', d: 5 } },
    bg: { name: 'Background', text: true, d: { c: '#ffe066', r: 14 } }
  };
  PL.FX = P;
  PL.fxOrder = ['none', 'shadow', 'lift', 'outline', 'glow', 'neon', 'hollow', 'splice', 'echo', 'glitch', 'bg'];
  var rgba = function (hex, a) { var m = /^#?([0-9a-f]{6})$/i.exec(String(hex || '')); if (!m) return hex || 'rgba(0,0,0,' + a + ')'; var n = parseInt(m[1], 16); return 'rgba(' + (n >> 16) + ',' + (n >> 8 & 255) + ',' + (n & 255) + ',' + a + ')'; };
  PL.fxMake = function (k) { var p = P[k]; return !p || k === 'none' ? null : Object.assign({ k: k }, p.d); };
  // ----- the page on screen -----
  PL.fxFilters = function (e) {   // for shapes and pictures (and a blur for everything)
    var f = [], fx = e.fx;
    if (fx && e.type !== 'text') {
      if (fx.k === 'shadow' || fx.k === 'lift') f.push('drop-shadow(' + (fx.d * 0.2) + 'px ' + fx.d + 'px ' + fx.b + 'px ' + rgba(fx.c, fx.w) + ')');
      else if (fx.k === 'outline') { var w = fx.w; [[w, 0], [-w, 0], [0, w], [0, -w], [w * 0.7, w * 0.7], [-w * 0.7, -w * 0.7], [w * 0.7, -w * 0.7], [-w * 0.7, w * 0.7]].forEach(function (o) { f.push('drop-shadow(' + o[0] + 'px ' + o[1] + 'px 0 ' + fx.c + ')'); }); }
      else if (fx.k === 'glow') { f.push('drop-shadow(0 0 ' + fx.b / 2 + 'px ' + fx.c + ')'); f.push('drop-shadow(0 0 ' + fx.b + 'px ' + fx.c + ')'); }
      else if (fx.k === 'neon') { f.push('drop-shadow(0 0 ' + fx.b / 4 + 'px #ffffff)'); f.push('drop-shadow(0 0 ' + fx.b / 2 + 'px ' + fx.c + ')'); f.push('drop-shadow(0 0 ' + fx.b + 'px ' + fx.c + ')'); }
    }
    if (e.blur > 0) f.push('blur(' + e.blur + 'px)');
    return f;
  };
  PL.fxTextCss = function (e) {
    var fx = e.fx; if (!fx || e.type !== 'text') return '';
    switch (fx.k) {
      case 'shadow': case 'lift': return 'text-shadow:0 ' + fx.d + 'px ' + fx.b + 'px ' + rgba(fx.c, fx.w) + ';';
      case 'outline': return '-webkit-text-stroke:' + fx.w * 2 + 'px ' + fx.c + ';paint-order:stroke fill;';
      case 'hollow': return 'color:transparent;-webkit-text-fill-color:transparent;background:none;-webkit-text-stroke:' + fx.w + 'px ' + fx.c + ';';
      case 'splice': return 'color:transparent;-webkit-text-fill-color:transparent;background:none;-webkit-text-stroke:' + fx.w + 'px ' + fx.c + ';text-shadow:' + fx.d + 'px ' + fx.d + 'px 0 ' + fx.c2 + ';';
      case 'echo': return 'text-shadow:' + fx.d + 'px ' + fx.d + 'px 0 ' + rgba(fx.c, 0.6) + ',' + fx.d * 2 + 'px ' + fx.d * 2 + 'px 0 ' + rgba(fx.c, 0.3) + ';';
      case 'glitch': return 'text-shadow:' + -fx.d + 'px 0 0 ' + fx.c + ',' + fx.d + 'px 0 0 ' + fx.c2 + ';';
      case 'glow': return 'text-shadow:0 0 ' + fx.b / 3 + 'px ' + fx.c + ',0 0 ' + fx.b + 'px ' + fx.c + ',0 0 ' + fx.b * 2 + 'px ' + fx.c + ';';
      case 'neon': return 'text-shadow:0 0 ' + fx.b / 6 + 'px #fff,0 0 ' + fx.b / 3 + 'px ' + fx.c + ',0 0 ' + fx.b + 'px ' + fx.c + ',0 0 ' + fx.b * 1.8 + 'px ' + fx.c + ';';
      case 'bg': return 'background:' + fx.c + ';border-radius:' + fx.r + 'px;padding:' + Math.round(e.size * 0.12) + 'px ' + Math.round(e.size * 0.3) + 'px;box-sizing:border-box;';
    }
    return '';
  };
  // ----- the picture you download -----
  var sil = function (ctx, c, w, draw) {   // a flat colored copy of the drawing in 8 directions (works for shapes and pictures)
    var far = 20000, dirs = [[w, 0], [-w, 0], [0, w], [0, -w], [w * 0.7, w * 0.7], [-w * 0.7, -w * 0.7], [w * 0.7, -w * 0.7], [-w * 0.7, w * 0.7]];
    dirs.forEach(function (o) { ctx.save(); ctx.shadowColor = c; ctx.shadowBlur = 0; ctx.shadowOffsetX = far + o[0]; ctx.shadowOffsetY = o[1]; ctx.translate(-far, 0); draw(); ctx.restore(); });
  };
  // before a shape or picture is drawn: glow, shadow and outline (draw = a function that paints it once)
  PL.fxPre = function (ctx, e, draw) {
    var fx = e.fx; if (!fx || e.type === 'text') return false;
    if (fx.k === 'outline') { sil(ctx, fx.c, fx.w, draw); return false; }
    if (fx.k === 'glow' || fx.k === 'neon') { ctx.save(); ctx.shadowColor = fx.c; ctx.shadowBlur = fx.b * (fx.k === 'neon' ? 1.4 : 1); ctx.shadowOffsetX = 0; ctx.shadowOffsetY = 0; draw(); draw(); ctx.restore(); return false; }
    if (fx.k === 'shadow' || fx.k === 'lift') { ctx.shadowColor = rgba(fx.c, fx.w); ctx.shadowBlur = fx.b; ctx.shadowOffsetX = fx.d * 0.2; ctx.shadowOffsetY = fx.d; }
    return false;
  };
  PL.fxBlur = function (ctx, e) { if (e.blur > 0 && 'filter' in ctx) ctx.filter = 'blur(' + e.blur + 'px)'; };
  PL.fxBox = function (ctx, e) { var fx = e.fx; if (!fx || fx.k !== 'bg' || e.type !== 'text') return; var r = Math.min(fx.r, e.w / 2, e.h / 2); ctx.save(); ctx.fillStyle = fx.c; ctx.beginPath(); if (ctx.roundRect) ctx.roundRect(0, 0, e.w, e.h, r); else ctx.rect(0, 0, e.w, e.h); ctx.fill(); ctx.restore(); };
  // one line of text, with its effect
  PL.fxLine = function (ctx, e, ln, x, y) {
    var fx = e.fx, fill = ctx.fillStyle; ctx.lineJoin = 'round';
    var stroke = function (c, w, dx, dy) { ctx.save(); ctx.strokeStyle = c; ctx.lineWidth = w; ctx.strokeText(ln, x + (dx || 0), y + (dy || 0)); ctx.restore(); };
    var copy = function (c, dx, dy, a) { ctx.save(); ctx.fillStyle = c; ctx.globalAlpha *= a == null ? 1 : a; ctx.fillText(ln, x + dx, y + dy); ctx.restore(); };
    if (!fx || fx.k === 'none' || fx.k === 'bg') { ctx.fillText(ln, x, y); return; }
    switch (fx.k) {
      case 'shadow': case 'lift': ctx.save(); ctx.shadowColor = rgba(fx.c, fx.w); ctx.shadowBlur = fx.b; ctx.shadowOffsetY = fx.d; ctx.fillText(ln, x, y); ctx.restore(); return;
      case 'outline': stroke(fx.c, fx.w * 2); ctx.fillText(ln, x, y); return;
      case 'hollow': stroke(fx.c, fx.w); return;
      case 'splice': stroke(fx.c2, fx.w, fx.d, fx.d); stroke(fx.c, fx.w); return;
      case 'echo': copy(fx.c, fx.d * 2, fx.d * 2, 0.3); copy(fx.c, fx.d, fx.d, 0.6); ctx.fillText(ln, x, y); return;
      case 'glitch': copy(fx.c, -fx.d, 0); copy(fx.c2, fx.d, 0); ctx.fillText(ln, x, y); return;
      case 'glow': case 'neon': ctx.save(); ctx.shadowColor = fx.c; ctx.shadowBlur = fx.b * (fx.k === 'neon' ? 1.4 : 1); ctx.fillText(ln, x, y); ctx.fillText(ln, x, y); ctx.restore(); if (fx.k === 'neon') { ctx.save(); ctx.shadowColor = '#ffffff'; ctx.shadowBlur = fx.b / 5; ctx.fillText(ln, x, y); ctx.restore(); } ctx.fillText(ln, x, y); return;
    }
    ctx.fillText(ln, x, y);
  };
  // the little picture of an effect on its button
  PL.fxPreviewCss = function (k) { var fx = PL.fxMake(k), e = { type: 'text', size: 26, fx: fx }; return fx ? PL.fxTextCss(e) : ''; };
})();
