/* Pally SVG export: the page becomes a real vector file (shapes and paths stay paths, text stays text, gradients and patterns stay gradients and patterns,
   pictures are embedded). Written for Pally. Uncopyright. */
(function () {
  'use strict';
  var PL = window.PL; if (!PL) return;
  var esc = function (s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); };
  var n2 = function (v) { return +(+v).toFixed(3); };
  var mctx = null;
  function metrics(font, text) { if (!mctx) mctx = document.createElement('canvas').getContext('2d'); mctx.font = font; return mctx.measureText(text); }
  function wrapLines(e, txt) {
    var out = []; String(txt).split('\n').forEach(function (para) { var words = para.split(' '), line = ''; words.forEach(function (wd) { var t = line ? line + ' ' + wd : wd; if (metrics(PL.fontCss(e), t).width > e.w && line) { out.push(line); line = wd; } else line = t; }); out.push(line); }); return out;
  }
  function paint(val, id, w, h, defs) {
    if (!val) return 'none'; if (typeof val === 'string') return val;
    var d = PL.svgGradDef(id, val, w, h); defs.push(d.replace(/^<defs>|<\/defs>$/g, '')); return 'url(#' + id + ')';
  }
  /* effects that have a real SVG form; the rest are listed as skipped */
  function filterOf(e, id, defs, skipped) {
    var parts = [], fx = (e.fxs || []).filter(function (f) { return f && f.on !== false; });
    if (e.shadow && e.shadow.c) parts.push('<feDropShadow dx="' + n2(e.shadow.x) + '" dy="' + n2(e.shadow.y) + '" stdDeviation="' + n2(e.shadow.b / 2) + '" flood-color="' + esc(e.shadow.c) + '"/>');
    fx.forEach(function (f) {
      if (f.k === 'drop') parts.push('<feDropShadow dx="' + n2(f.x || 0) + '" dy="' + n2(f.y || 0) + '" stdDeviation="' + n2((f.b || 0) / 2) + '" flood-color="' + esc(f.c || '#000') + '" flood-opacity="' + n2(f.o == null ? 0.5 : f.o) + '"/>');
      else if (f.k === 'oglow') parts.push('<feDropShadow dx="0" dy="0" stdDeviation="' + n2((f.b || 0) / 2) + '" flood-color="' + esc(f.c || '#fff') + '" flood-opacity="' + n2(f.o == null ? 1 : f.o) + '"/>');
      else if (f.k === 'blur') parts.push('<feGaussianBlur stdDeviation="' + n2(f.r || 0) + '"/>');
      else skipped[f.k] = 1;
    });
    if (!parts.length) return '';
    defs.push('<filter id="' + id + '" x="-50%" y="-50%" width="200%" height="200%" color-interpolation-filters="sRGB">' + parts.join('') + '</filter>'); return ' filter="url(#' + id + ')"';
  }
  var uid = 0;
  /* one element (its own box at 0,0) -> svg text */
  async function one(e, ctx, inChip) {
    if (e.hidden || e.type === 'adjust') return '';
    var id = 'x' + (++uid), defs = [], body = '', w = Math.max(0.01, e.w), h = Math.max(0.01, e.h);
    if (e.type === 'shape') {
      var sd = PL.shapeD(e), eo = PL.evenOdd(e) ? ' fill-rule="evenodd"' : '', fill = paint(e.fill, 'f' + id, w, h, defs), stroke = e.stroke ? paint(e.stroke, 's' + id, w, h, defs) : 'none';
      if (e.open) body = e.sw > 0 && e.stroke ? '<path d="' + sd + '" fill="none" stroke="' + esc(stroke) + '" stroke-width="' + n2(e.sw) + '" stroke-linecap="' + (e.dash === 'dashed' ? 'butt' : 'round') + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).map(n2).join(' ') + '"' : '') + '/>' : '';
      else if (PL.lineMode(e)) {
        if (e.fill) body += '<path d="' + sd + '" fill="' + esc(fill) + '"' + eo + '/>';
        if (e.sw > 0 && e.stroke) body += '<path d="' + sd + '" fill="none" stroke="' + esc(stroke) + '" stroke-width="' + n2(e.sw) + '" stroke-linecap="round" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).map(n2).join(' ') + '"' : '') + '/>';
      }
      else {
        if (e.sw > 0 && e.stroke && !e.fill) body += '<path d="' + sd + '" fill="none" stroke="' + esc(stroke) + '" stroke-width="' + n2(e.sw) + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).map(n2).join(' ') + '"' + (e.dash === 'dotted' ? ' stroke-linecap="round"' : '') : '') + '/>';
        else
        if (e.sw > 0 && e.stroke && !PL.strokeOver(e)) { var S = Math.ceil(e.sw * 2) + 4, mid = 'm' + id; defs.push('<mask id="' + mid + '" maskUnits="userSpaceOnUse" x="' + -S + '" y="' + -S + '" width="' + n2(w + 2 * S) + '" height="' + n2(h + 2 * S) + '"><rect x="' + -S + '" y="' + -S + '" width="' + n2(w + 2 * S) + '" height="' + n2(h + 2 * S) + '" fill="#fff"/><path d="' + sd + '" fill="#000"' + eo + '/></mask>'); body += '<path d="' + sd + '" fill="none" stroke="' + esc(stroke) + '" stroke-width="' + n2(e.sw * 2) + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).map(n2).join(' ') + '"' + (e.dash === 'dotted' ? ' stroke-linecap="round"' : '') : '') + ' mask="url(#' + mid + ')"/>'; }
        body += '<path d="' + sd + '" fill="' + esc(fill) + '"' + eo + '/>';
        if (PL.strokeOver(e)) body += '<path d="' + sd + '" fill="none" stroke="' + esc(stroke) + '" stroke-width="' + n2(e.sw * 2) + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).map(n2).join(' ') + '"' : '') + '/>';
      }
    } else if (e.type === 'text') {
      var up = e.upper ? String(e.text).toUpperCase() : String(e.text);
      if (e.kd && window.KDText) { try { var r = await KDText.raster(up, { w: e.w, size: e.size, color: e.color, font: PL.fontStack(e.font), bold: e.bold, italic: e.italic, align: e.align, lh: e.lh || 1.2, scale: 2 }); body = '<image href="' + r.canvas.toDataURL('image/png') + '" width="' + n2(e.w) + '" height="' + n2(r.h) + '"/>'; } catch (x) { body = ''; } }
      else {
        var lines = wrapLines(e, up), lh = e.size * (e.lh || 1.2), fcss = PL.fontCss(e), fillT = paint(e.color, 't' + id, w, h, defs), anchor = e.align === 'center' ? 'middle' : e.align === 'right' ? 'end' : 'start', x = e.align === 'center' ? w / 2 : e.align === 'right' ? w : 0;
        lines.forEach(function (ln, i) { var m = metrics(fcss, ln), A = m.fontBoundingBoxAscent != null ? m.fontBoundingBoxAscent : e.size * 0.8, D = m.fontBoundingBoxDescent != null ? m.fontBoundingBoxDescent : e.size * 0.2, y = i * lh + (lh - (A + D)) / 2 + A; body += '<text x="' + n2(x) + '" y="' + n2(y) + '" text-anchor="' + anchor + '" xml:space="preserve">' + esc(ln) + '</text>'; });
        body = '<g font-family="' + esc(PL.fontStack(e.font)) + '" font-size="' + n2(e.size) + '" font-weight="' + (e.bold ? 700 : 400) + '" font-style="' + (e.italic ? 'italic' : 'normal') + '"' + (e.ls ? ' letter-spacing="' + n2(e.ls) + '"' : '') + (e.underline ? ' text-decoration="underline"' : '') + ' fill="' + esc(fillT) + '">' + body + '</g>';
      }
    } else if (e.type === 'image') {
      var src = e.src || (ctx.imgSrc ? (ctx.imgSrc(e) || ctx.imgSrc(e.img)) : null); if (!src) return '';
      var cid = 'c' + id, flt = e.filter && PL.filterCss ? ' style="filter:' + esc(PL.filterCss(e.filter)) + '"' : '';
      if (e.radius) { defs.push('<clipPath id="' + cid + '"><path d="' + (PL.SHAPES.rect.d(w, h, e.radius)) + '"/></clipPath>'); body = '<g clip-path="url(#' + cid + ')">'; }
      body += '<image href="' + src + '" width="' + n2(w) + '" height="' + n2(h) + '" preserveAspectRatio="none"' + flt + '/>' + (e.radius ? '</g>' : '');
    } else if (e.type === 'chip' && PL.chipParts) {
      var parts = PL.chipParts(e), inner = ''; for (var i = 0; i < parts.length; i++) inner += await one(parts[i], ctx, true); body = inner;
    } else return '';
    if (!body) return '';
    var sk = ctx.skipped, f = filterOf(e, 'fl' + id, defs, sk), cx = e.x + w / 2, cy = e.y + h / 2, tr = inChip ? 'translate(' + n2(cx) + ' ' + n2(cy) + ')' : 'translate(' + n2(cx) + ' ' + n2(cy) + ')';
    tr += (e.rot ? ' rotate(' + n2(e.rot) + ')' : '') + (e.flipX || e.flipY ? ' scale(' + (e.flipX ? -1 : 1) + ' ' + (e.flipY ? -1 : 1) + ')' : '') + ' translate(' + n2(-w / 2) + ' ' + n2(-h / 2) + ')';
    if (e.type === 'chip') { /* a chip's parts already sit inside the chip's own box */ }
    var style = (e.blend && e.blend !== 'normal' ? ' style="mix-blend-mode:' + e.blend + '"' : '');
    return (defs.length ? '<defs>' + defs.join('') + '</defs>' : '') + '<g transform="' + tr + '"' + (e.opacity != null && e.opacity < 1 ? ' opacity="' + n2(e.opacity) + '"' : '') + f + style + (e.name ? ' data-name="' + esc(e.name) + '"' : '') + '>' + body + '</g>';
  }
  // #rrggbbaa colors are written the way every vector editor reads them: the six digits plus fill-opacity (stroke-opacity, stop-opacity, flood-opacity)
  function alphaAttrs(svg) {
    return svg.replace(/\b(fill|stroke|stop-color|flood-color)="#([0-9a-fA-F]{6})([0-9a-fA-F]{2})"/g, function (m, k, rgb, aa) { var o = k === 'stop-color' ? 'stop-opacity' : k === 'flood-color' ? 'flood-opacity' : k + '-opacity'; return k + '="#' + rgb + '" ' + o + '="' + (Math.round(parseInt(aa, 16) / 255 * 1000) / 1000) + '"'; });
  }
  async function make(pg, opt) {
    opt = opt || {}; var ctx = { imgSrc: opt.imgSrc, skipped: {} }, defs = [], bg = '', pgd = pg.gp || {};
    if (opt.bg !== false) { var b = pg.bg || { t: 'solid', c: '#ffffff' }; if (b.t === 'grad') { var d = PL.svgGradDef('pbg', b, pg.w, pg.h); defs.push(d.replace(/^<defs>|<\/defs>$/g, '')); bg = '<rect width="' + pg.w + '" height="' + pg.h + '" fill="url(#pbg)"/>'; } else bg = '<rect width="' + pg.w + '" height="' + pg.h + '" fill="' + esc(b.c || '#ffffff') + '"/>'; }
    var out = '';
    for (var i = 0; i < pg.els.length; i++) {
      var te = pg.els[i]; if ((PL.eraseHidden && PL.eraseHidden(te)) || (PL.clipHidden && PL.clipHidden(pg, te))) continue;
      var er = PL.erasersFor ? PL.erasersFor(pg, te) : [], cb = PL.clipOf ? PL.clipOf(pg, te) : null, piece = await one(te, ctx, false);
      if (piece && (er.length || cb)) {   // erasing and clipping become a mask on the layer, drawn in page coordinates
        var mid = 'em' + i; defs.push('<mask id="' + mid + '" maskUnits="userSpaceOnUse" x="0" y="0" width="' + n2(pg.w) + '" height="' + n2(pg.h) + '"><rect width="' + n2(pg.w) + '" height="' + n2(pg.h) + '" fill="' + (cb ? '#000' : '#fff') + '"/>' + (cb ? PL.areaG(cb, '#fff') : '') + er.map(function (o) { return PL.areaG(o, '#000'); }).join('') + '</mask>');
        piece = '<g mask="url(#' + mid + ')">' + piece + '</g>';
      }
      out += piece;
    }
    var skipped = Object.keys(ctx.skipped);
    return alphaAttrs('<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="' + n2(pg.w) + '" height="' + n2(pg.h) + '" viewBox="0 0 ' + n2(pg.w) + ' ' + n2(pg.h) + '">' + (skipped.length ? '<!-- Pally could not write these effects as vectors: ' + skipped.join(', ') + ' -->' : '') + (defs.length ? '<defs>' + defs.join('') + '</defs>' : '') + bg + out + '</svg>');
  }
  window.PallySVGOut = { make: make };
})();
