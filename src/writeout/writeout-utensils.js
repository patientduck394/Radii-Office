/* Writeout Utensils: digital highlighters that you make. A highlighter is a drawn tool (marker, brush, lasso, stamp...) paired with a KEYDOWN STYLE, like the chip #C#text#, the
   colon style #:C:text: or the bang style !!#C#text#. Highlight words with it and the style is applied to them while the tool animates across the text. The result is the same
   Keydown formatting you would get by typing the tags, so it saves, prints and converts to Keydown text as usual. While highlighting is on, selecting text shows a "ready to mark" look. */
(function () {
    'use strict';
    var ed = document.getElementById('wysiwyg-canvas');
    if (!ed) return;
    var OS = window.OfficeShell || null;
    var KEYS = 'writeout_utensils', LIST = 'writeout_highlighters';
    var TINTS = [['red', '#ef4444'], ['orange', '#f97316'], ['gold', '#ea9f08'], ['yellow', '#ead708'], ['lime', '#84cc16'], ['green', '#10b981'], ['turquoise', '#30e5cd'], ['teal', '#06b6d4'], ['cyan', '#30d3e5'], ['blue', '#3b82f6'], ['purple', '#a855f7'], ['pink', '#ec4899'], ['slate', '#9ca3af']];
    // tool id, name, how it moves, what it throws off
    var U = [
        ['ch', 'Chisel marker', 'sweep', ''], ['fm', 'Fat marker', 'sweep', ''], ['gs', 'Gel split pen', 'sweep', ''], ['ft', 'Felt tip', 'zig', ''], ['pc', 'Pencil', 'zig', 'dust'], ['cr', 'Crayon', 'zig', 'crumb'],
        ['cl', 'Chalk', 'zig', 'chalk'], ['wc', 'Watercolor', 'brush', 'drip'], ['dr', 'Dry brush', 'brush', 'bristle'], ['nn', 'Neon tube', 'sweep', 'spark'], ['gl', 'Glow pen', 'sweep', 'ring'],
        ['ha', 'Halo', 'sweep', 'ring'], ['ls', 'Lasso', 'lasso', ''], ['gf', 'Spotlight', 'sweep', 'spark'], ['sm', 'Stamp', 'stamp', 'splat'], ['tp', 'Washi tape', 'sweep', ''], ['sb', 'Scribble pen', 'zig', ''],
        ['fp', 'Fountain pen', 'zig', 'drip'], ['cb', 'Brush pen', 'brush', 'drip'], ['cc', 'Charcoal', 'zig', 'crumb'], ['op', 'Oil pastel', 'zig', 'crumb'], ['sp', 'Spray can', 'sweep', 'mist'], ['pr', 'Paint roller', 'sweep', 'drip'],
        ['sg', 'Sponge', 'stamp', 'splat'], ['bd', 'Dabber', 'stamp', 'splat'], ['mw', 'Magic wand', 'sweep', 'spark'], ['gp', 'Gel pen', 'zig', ''], ['bp', 'Soft brush pen', 'brush', ''], ['ws', 'Wax seal', 'stamp', 'splat'],
        ['pp', 'Dropper', 'brush', 'drip'], ['qu', 'Quill', 'zig', 'drip']
    ];
    var ERASER = ['er', 'Eraser', 'zig', 'crumb'];
    // ---------- the tools: detailed upright drawings, tip at the bottom center (32, 60) ----------
    var mixc = function (c, t, f) { var a = rgbOf(c), b = rgbOf(t); if (!a || !b) return c; return hex([a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f]); };
    var lt = function (c, f) { return mixc(c, '#ffffff', f); }, dk = function (c, f) { return mixc(c, '#000000', f); };
    // a cylinder gradient (light on the left, shade on the right) and a flat one, with ids made unique per drawing
    var cyl = function (id, base) { return '<linearGradient id="' + id + '" x1="0" x2="1"><stop offset="0" stop-color="' + dk(base, 0.22) + '"/><stop offset=".28" stop-color="' + lt(base, 0.5) + '"/><stop offset=".55" stop-color="' + base + '"/><stop offset="1" stop-color="' + dk(base, 0.5) + '"/></linearGradient>'; };
    var vert = function (id, a, b) { return '<linearGradient id="' + id + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + a + '"/><stop offset="1" stop-color="' + b + '"/></linearGradient>'; };
    var glint = function (x, y, w, h) { return '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + (w / 2) + '" fill="#fff" opacity=".42"/>'; };
    var PALE = '#ededed', RING = '#c1c1c1';
    // the gel look from the reference drawing: a pale pill-shaped body with a grey rim, a see-through colored band clipped inside it (flat or domed with a glassy dot), and a gel tip that fades from the color to white
    var defsOf = function (K, c) { return '<linearGradient id="t' + K + '" x1="0" y1="0" x2="0" y2="1"><stop offset=".25" stop-color="' + c + '"/><stop offset="1" stop-color="#fff"/></linearGradient><linearGradient id="d' + K + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + c + '" stop-opacity=".85"/><stop offset=".95" stop-color="' + c + '" stop-opacity="0"/></linearGradient>'; };
    var bodyOf = function (K, x, y, w, h, r) { return '<clipPath id="k' + K + '"><rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + r + '"/></clipPath><rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + r + '" fill="' + PALE + '"/>'; };
    var rimOf = function (x, y, w, h, r) { return '<rect x="' + (x + 0.8) + '" y="' + (y + 0.8) + '" width="' + (w - 1.6) + '" height="' + (h - 1.6) + '" rx="' + Math.max(0, r - 0.8) + '" fill="none" stroke="' + RING + '" stroke-width="1.6"/>'; };
    var bandOf = function (K, c, x, y, w, h) { return '<rect x="' + (x - 2) + '" y="' + y + '" width="' + (w + 4) + '" height="' + h + '" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#k' + K + ')"/>'; };
    var domeOf = function (K, c, x, y, w, h) { return '<path d="M' + (x - 2) + ' ' + (y + 4) + 'Q' + (x + w / 2) + ' ' + (y - 3) + ' ' + (x + w + 2) + ' ' + (y + 4) + 'V' + (y + h) + 'H' + (x - 2) + 'Z" fill="url(#d' + K + ')" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" stroke-linejoin="round" clip-path="url(#k' + K + ')"/>'; };
    var tipOf = function (K, c, d, o) { return '<path d="' + d + '" fill="url(#t' + K + ')" fill-opacity="' + ((o && o < 0.5) ? o : 1) + '" stroke="' + dk(c, 0.1) + '" stroke-opacity=".85" stroke-width="1.5" stroke-linejoin="round"/>'; };
    var specOf = function (cx, cy, rx) { return '<ellipse cx="' + cx + '" cy="' + cy + '" rx="' + rx + '" ry="' + (rx * 0.55) + '" fill="#fff" transform="rotate(-18 ' + cx + ' ' + cy + ')"/>'; };
    var padOf = function (x, y, w, h, r) { return '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + r + '" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/>'; };
    var lineOf = function (d) { return '<path d="' + d + '" fill="none" stroke="' + RING + '" stroke-width="1.1" stroke-linecap="round"/>'; };
    // a pill body with a band and a tip: most tools are made from this
    var pill = function (K, c, o) {
        return '<defs>' + defsOf(K, c) + '</defs>' + (o.tip || '') + bodyOf(K, o.x, o.y, o.w, o.h, o.r) + (o.dome ? domeOf(K, c, o.x, o.by, o.w, o.bh) : bandOf(K, c, o.x, o.by, o.w, o.bh)) + (!o.cap ? '' : '<rect x="' + (o.x - 1) + '" y="' + (o.y - 1) + '" width="' + (o.w + 2) + '" height="' + Math.min(9, o.h * 0.2) + '" fill="' + c + '" fill-opacity=".9" clip-path="url(#k' + K + ')"/><rect x="' + o.x + '" y="' + (o.y + Math.min(9, o.h * 0.2) - 0.4) + '" width="' + o.w + '" height="1.2" fill="#fff" fill-opacity=".55" clip-path="url(#k' + K + ')"/>') + (o.band2 ? bandOf(K, c, o.x, o.band2[0], o.w, o.band2[1]) : '') + rimOf(o.x, o.y, o.w, o.h, o.r) + (o.extra || '');
    };
    var ART = {
        ch: function (c, K) { return pill(K, c, { x: 22, y: 2, w: 20, h: 50, r: 7, by: 18, bh: 11, tip: tipOf(K, c, 'M25.5 50V59.6L37 56.6V50Z'), extra: lineOf('M26 8h8') + lineOf('M26 41h12') }); },
        gs: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs><path d="M25.6 50c-.8 3.4-.2 7 1.2 8.4 2 1.4 7.6-.4 8.8-2.2 1-1.8-.4-6.2-.4-6.2Z" fill="url(#t' + K + ')" fill-opacity="1" stroke="' + dk(c, 0.22) + '" stroke-width="1.5" stroke-linejoin="round"/><path d="M28 49.6c0 0-1.4 8.8-.2 10.2 1.2 1.2 6.4-.8 7.4-2.4 1-1.4-.2-7.8-.2-7.8Z" fill="url(#t' + K + ')" fill-opacity="1" stroke="' + dk(c, 0.05) + '" stroke-width="1.5" stroke-linejoin="round"/>' + bodyOf(K, 22, 2, 20, 50, 7) + bandOf(K, c, 22, 17, 20, 11) + '<rect x="20" y="29.4" width="24" height="4" fill="' + c + '" fill-opacity=".3" clip-path="url(#k' + K + ')"/>' + rimOf(22, 2, 20, 50, 7) + specOf(36, 12, 1.8); },
        fm: function (c, K) { return pill(K, c, { x: 18, y: 2, w: 28, h: 48, r: 10, by: 16, bh: 14, dome: true, tip: tipOf(K, c, 'M23 48v8.4c0 2.2 1.4 3.6 3.4 3.6H37.6c2 0 3.4-1.4 3.4-3.6V48Z'), extra: lineOf('M24 9h10') + lineOf('M24 41h16') }); },
        ft: function (c, K) { return pill(K, c, { x: 26, y: 2, w: 12, h: 44, r: 6, by: 14, bh: 8, band2: [28, 4], tip: tipOf(K, c, 'M27.6 44.5L32 60l4.4-15.5Z'), extra: '<rect x="37" y="6" width="2.6" height="14" rx="1.3" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.2"/>' }); },
        pc: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M25 45L32 60l7-15Z') + '<rect x="25.4" y="1" width="13.2" height="8" rx="3" fill="#f6b1c2" stroke="#d98ba0" stroke-width="1.3"/>' + bodyOf(K, 25, 8, 14, 38, 2.5) + bandOf(K, c, 25, 17, 14, 12) + '<path d="M29 8v38M35 8v38" stroke="' + RING + '" stroke-width="1" opacity=".7"/>' + rimOf(25, 8, 14, 38, 2.5) + '<rect x="24.4" y="7.4" width="15.2" height="4" fill="#cfd3dd" stroke="' + RING + '" stroke-width="1.2"/>' + specOf(36, 34, 1.6); },
        cr: function (c, K) { return pill(K, c, { x: 24, y: 4, w: 16, h: 46, r: 3.5, by: 17, bh: 15, tip: tipOf(K, c, 'M24.8 49l2.4 8.6c.5 1.6 2 2.4 4.8 2.4s4.3-.8 4.8-2.4l2.4-8.6Z'), extra: '<path d="M27 21.6h10M27 25.6h10M27 29h6" stroke="#fff" stroke-width="1.4" stroke-linecap="round"/>' + '<path d="M24 4l3-2.6 5 2 5-2 3 2.6" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.4" stroke-linejoin="round"/>' }); },
        cl: function (c, K) { return pill(K, c, { x: 25, y: 3, w: 14, h: 49, r: 3, by: 8, bh: 9, tip: tipOf(K, c, 'M26 50l1.6 6 2.4 3.6 2-1.8 2.4 1.8 2.2-3.6 1.4-6Z'), extra: '<circle cx="30" cy="28" r=".9" fill="' + RING + '"/><circle cx="34.4" cy="35" r=".8" fill="' + RING + '"/><circle cx="31" cy="43" r=".9" fill="' + RING + '"/>' }); },
        wc: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M27.4 41c-.4 7 1.8 13 4.6 19 2.8-6 5-12 4.6-19Z') + bodyOf(K, 28, 1, 8, 34, 4) + rimOf(28, 1, 8, 34, 4) + padOf(26.4, 33, 11.2, 11, 2.4) + '<defs><clipPath id="f' + K + '"><rect x="26.4" y="33" width="11.2" height="11" rx="2.4"/></clipPath></defs><rect x="24" y="36" width="16" height="5" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#f' + K + ')"/>' + specOf(31, 12, 1.4); },
        dr: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M21.6 43h20.8l-1 8-2 1.6-1.6 5.6-2-1.8-1.6 2.6-1.4-2.2-1.8 2.4-1.6-2-2 1.4-1.6-5.4-1.2-1.4Z') + '<path d="M25.4 45v11M29 45v13M33 45v14M37 45v11" stroke="' + dk(c, 0.2) + '" stroke-width=".9" opacity=".5"/>' + bodyOf(K, 28, 1, 8, 30, 4) + rimOf(28, 1, 8, 30, 4) + padOf(20.4, 29, 23.2, 14, 2.6) + '<defs><clipPath id="f' + K + '"><rect x="20.4" y="29" width="23.2" height="14" rx="2.6"/></clipPath></defs><rect x="18" y="32.4" width="28" height="6" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#f' + K + ')"/>' + specOf(31, 10, 1.4); },
        nn: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M28 50l4 10 4-10Z') + bodyOf(K, 24, 1, 16, 50, 8) + '<rect x="28.4" y="6" width="7.2" height="40" rx="3.6" fill="' + c + '" fill-opacity=".8" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3"/><rect x="31" y="8.4" width="2.2" height="35" rx="1.1" fill="#fff"/>' + rimOf(24, 1, 16, 50, 8) + '<rect x="28" y="0" width="8" height="4" rx="1.6" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.2"/>'; },
        gl: function (c, K) { return pill(K, c, { x: 24, y: 2, w: 16, h: 46, r: 7.5, by: 11, bh: 14, dome: true, tip: tipOf(K, c, 'M27 46c0 6.4 1.8 10.4 5 14 3.2-3.6 5-7.6 5-14Z'), extra: '<path d="M32 15.4l1.5 3.3 3.5.4-2.6 2.4.7 3.5L32 23.4l-3.1 1.6.7-3.5-2.6-2.4 3.5-.4z" fill="#fff"/>' }); },
        ha: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs><ellipse cx="32" cy="56.6" rx="15" ry="4.4" fill="none" stroke="' + RING + '" stroke-width="4.6"/><ellipse cx="32" cy="56.6" rx="15" ry="4.4" fill="none" stroke="' + PALE + '" stroke-width="2.6"/><ellipse cx="32" cy="56.6" rx="15" ry="4.4" fill="none" stroke="' + c + '" stroke-width="2.6" stroke-opacity=".6"/>' + tipOf(K, c, 'M28 46l4 12 4-12Z') + bodyOf(K, 26, 1, 12, 46, 6) + bandOf(K, c, 26, 10, 12, 9) + rimOf(26, 1, 12, 46, 6) + specOf(35, 30, 1.6); },
        ls: function (c, K) { var rope = function (d, w) { return '<path d="' + d + '" fill="none" stroke-linecap="round" stroke-width="' + w + '"'; }; var loop = 'M32 36c-14 0-24-6-24-15S18 4 32 4s24 8 24 17-10 15-24 15z', tail = 'M32 40c-5 5 4 8 0 13-1 3-.4 4.4 0 7'; return '<defs>' + defsOf(K, c) + '</defs>' + rope(loop, 7.4) + ' stroke="' + RING + '"/>' + rope(loop, 5) + ' stroke="' + PALE + '"/>' + rope(loop, 5) + ' stroke="' + c + '" stroke-opacity=".6" stroke-dasharray="1.8 3.4"/>' + rope(tail, 7) + ' stroke="' + RING + '"/>' + rope(tail, 4.6) + ' stroke="' + PALE + '"/>' + padOf(26, 33, 12, 8, 3) + '<rect x="24" y="35" width="16" height="3.4" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.2"/>' + specOf(14, 12, 1.8); },
        gf: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M17 43L7 60h50L47 43Z', 0.34) + bodyOf(K, 25, 1, 14, 28, 4) + bandOf(K, c, 25, 8, 14, 9) + rimOf(25, 1, 14, 28, 4) + '<path d="M21 28h22l4.4 13H16.6Z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6" stroke-linejoin="round"/><ellipse cx="32" cy="42" rx="15.4" ry="3.6" fill="' + c + '" fill-opacity=".6" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.4"/>' + specOf(38, 41.6, 2.4); },
        sm: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M16 44h32v9c0 3.6-2.4 6-6 6H22c-3.6 0-6-2.4-6-6Z') + '<circle cx="32" cy="10" r="8.6" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/>' + specOf(28, 7, 2.6) + padOf(29, 17.6, 6, 15, 1.6) + bodyOf(K, 14, 31, 36, 14, 5) + bandOf(K, c, 14, 35, 36, 6) + rimOf(14, 31, 36, 14, 5); },
        tp: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M26 48h12v8.6l-2 1.4 2 2-2 .6-2-1.2-2 1.2-2-1.2-2 1.2-2-.6 2-2-2-1.4Z') + '<circle cx="32" cy="25" r="22" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/><circle cx="32" cy="25" r="15.4" fill="none" stroke="' + c + '" stroke-opacity=".55" stroke-width="7.6"/><circle cx="32" cy="25" r="19.2" fill="none" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.2"/><circle cx="32" cy="25" r="11.6" fill="none" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.2"/><circle cx="32" cy="25" r="8" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/>' + specOf(44, 12, 2.4); },
        sb: function (c, K) { return pill(K, c, { x: 26, y: 2, w: 12, h: 40, r: 6, by: 10, bh: 9, tip: '<path d="M27.4 40h9.2l-2 10h-5.2Z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.5" stroke-linejoin="round"/><path d="M29.6 50h4.8L33 57h-2z" fill="' + c + '" fill-opacity=".6" stroke="' + dk(c, 0.1) + '" stroke-width="1.2" stroke-linejoin="round"/><circle cx="32" cy="58.4" r="1.8" fill="' + c + '"/>', extra: '<rect x="37" y="5" width="2.6" height="16" rx="1.3" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.2"/>' + lineOf('M27.6 30h8.8M27.6 33h8.8M27.6 36h8.8') }); },
        fp: function (c, K) { return pill(K, c, { x: 25, y: 2, w: 14, h: 36, r: 6.5, by: 8, bh: 8, band2: [27, 3], tip: '<path d="M26 40c1 7 3 13 6 20 3-7 5-13 6-20Z" fill="url(#t' + K + ')" fill-opacity="1" stroke="' + dk(c, 0.1) + '" stroke-opacity=".85" stroke-width="1.5" stroke-linejoin="round"/><path d="M32 49v10" stroke="' + dk(c, 0.2) + '" stroke-width="1"/><circle cx="32" cy="48" r="1.3" fill="' + PALE + '" stroke="' + dk(c, 0.2) + '" stroke-width=".8"/>', extra: '<rect x="26.6" y="37" width="10.8" height="4" rx="1.4" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.3"/>' + specOf(35, 22, 1.8) }); },
        cb: function (c, K) { return pill(K, c, { x: 27, y: 2, w: 10, h: 36, r: 5, by: 9, bh: 7, tip: tipOf(K, c, 'M27.4 37h9.2c.6 6-1 13-4.6 23-3.6-10-5.2-17-4.6-23Z'), extra: lineOf('M28.4 22h7.2M28.4 26h7.2') }); },
        cc: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M25.6 49l1 5.6 2.6 5.4 2.4-2 2.6 2 2.2-5.4 1.4-5.6Z') + '<path d="M25.4 5l3-2.4 3.4 1.6 3.6-1.6 3 2.4.4 44.6H25z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6" stroke-linejoin="round"/><path d="M28 10l2 5M34 20l-2 4M30 32l3 4M35 40l-2 5" stroke="' + RING + '" stroke-width="1.1" stroke-linecap="round"/><rect x="25" y="26" width="14" height="9" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3"/>'; },
        op: function (c, K) { return pill(K, c, { x: 21, y: 8, w: 22, h: 42, r: 4.5, by: 22, bh: 14, tip: tipOf(K, c, 'M22 48.6h20l-3 11.4H25Z'), extra: '<path d="M21.8 8l4-2.6h12.4l4 2.6" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.5" stroke-linejoin="round"/>' + '<path d="M26 26h12M26 30h8" stroke="#fff" stroke-width="1.4" stroke-linecap="round"/>' }); },
        sp: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M32 52L21 60h22Z', 0.4) + padOf(28.6, 45, 6.8, 7, 1.6) + padOf(23.4, 2, 17.2, 11, 3.4) + bodyOf(K, 20.4, 12, 23.2, 34, 6) + domeOf(K, c, 20.4, 20, 23.2, 15) + rimOf(20.4, 12, 23.2, 34, 6) + '<path d="M26 26c2 3 3 4 6 7s4-4 6-7" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/>'; },
        pr: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M22 52h20l-3 8H25Z') + '<rect x="29.6" y="1" width="6.8" height="17" rx="3.4" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/><path d="M33 18v8h-9v8" fill="none" stroke="' + RING + '" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round"/>' + bodyOf(K, 10, 33, 44, 19, 9.5) + '<rect x="24" y="31" width="16" height="23" fill="' + c + '" fill-opacity=".55" stroke="' + dk(c, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#k' + K + ')"/>' + rimOf(10, 33, 44, 19, 9.5) + specOf(18, 39, 2.2); },
        sg: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M18 46c2 4 3 8 3 11 3 2 7 3 11 3 4 0 7-1 9-3l1-11Z') + '<path d="M15 22c0-6 6-9 10-7 4-3 10-3 12 0 5-2 11 1 11 7l1.6 22c0 3-1.6 4.6-4.6 4.6H19c-3 0-4.6-1.6-4.6-4.6Z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6" stroke-linejoin="round"/><ellipse cx="24" cy="26" rx="3" ry="2.2" fill="' + RING + '"/><ellipse cx="37" cy="23" rx="2.4" ry="1.8" fill="' + RING + '"/><ellipse cx="43" cy="33" rx="2.8" ry="2" fill="' + RING + '"/><ellipse cx="28" cy="38" rx="3.2" ry="2.2" fill="' + RING + '"/>' + specOf(21, 20, 2.4); },
        bd: function (c, K) { return pill(K, c, { x: 21, y: 10, w: 22, h: 34, r: 8, by: 20, bh: 14, dome: true, tip: tipOf(K, c, 'M24.6 42c0 8 3.4 12.4 7.4 18 4-5.6 7.4-10 7.4-18Z'), extra: '<rect x="25" y="1" width="14" height="10" rx="3.6" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/><rect x="25.6" y="40" width="12.8" height="5" rx="1.8" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.4"/>' }); },
        mw: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M32 42.6l3.6 7.6 8.2 1-6 5.6 1.6 8.2L32 60l-7.4 4.4 1.6-8.2-6-5.6 8.2-1z') + bodyOf(K, 29, 1, 6, 42, 3) + bandOf(K, c, 29, 8, 6, 7) + bandOf(K, c, 29, 30, 6, 4) + rimOf(29, 1, 6, 42, 3) + '<circle cx="19" cy="46" r="1.3" fill="' + c + '"/><circle cx="46" cy="44" r="1.1" fill="' + c + '"/><circle cx="46" cy="58" r="1.2" fill="' + c + '"/>' + specOf(30.4, 18, 1.2); },
        gp: function (c, K) { return pill(K, c, { x: 26, y: 2, w: 12, h: 34, r: 6, by: 8, bh: 22, tip: '<rect x="27" y="35" width="10" height="12" rx="3" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.5"/><circle cx="30" cy="39" r=".9" fill="' + RING + '"/><circle cx="34" cy="39" r=".9" fill="' + RING + '"/><circle cx="30" cy="43" r=".9" fill="' + RING + '"/><circle cx="34" cy="43" r=".9" fill="' + RING + '"/><path d="M28.4 47h7.2l-1.4 8h-4.4Z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.5" stroke-linejoin="round"/><circle cx="32" cy="57.6" r="2" fill="' + c + '" stroke="' + dk(c, 0.2) + '" stroke-width="1"/>', extra: '<rect x="37" y="5" width="2.6" height="12" rx="1.3" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.2"/>' + specOf(29.8, 14, 1.4) }); },
        bp: function (c, K) { return pill(K, c, { x: 26, y: 1, w: 12, h: 38, r: 6, by: 9, bh: 8, band2: [28, 3], tip: tipOf(K, c, 'M27.6 38h8.8c.6 6-1 13-4.4 22-3.4-9-5-16-4.4-22Z', 0.78), extra: specOf(35, 21, 1.6) }); },
        ws: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M32 37c-9 0-14 5-13 11.6.6 4.4 3.6 7 6.2 8.6l2 2.8 4-1.4 4.4 1.4 2.4-2.8c3.2-2 5.2-5 5.6-8.4C43.8 42 40 37 32 37Z', 0.7) + '<circle cx="32" cy="48" r="6.2" fill="none" stroke="' + dk(c, 0.15) + '" stroke-opacity=".85" stroke-width="1.3"/><path d="M32 43.6l1.4 3 3 .4-2.2 2 .6 3-2.8-1.5-2.8 1.5.6-3-2.2-2 3-.4z" fill="#fff" fill-opacity=".85"/><circle cx="32" cy="9" r="8" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/>' + specOf(28.4, 6.4, 2.4) + padOf(29, 16, 6, 14, 1.6) + padOf(21, 30, 22, 6.4, 3); },
        pp: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M28 40c0 6-.6 10-4 20h16c-3.4-10-4-14-4-20Z', 0.5) + '<path d="M32 1c-6 0-9 3-9 7 0 3 1.6 5 4 6v3h10v-3c2.4-1 4-3 4-6 0-4-3-7-9-7z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6"/>' + specOf(28, 6, 2.4) + '<rect x="25.6" y="16" width="12.8" height="4" rx="1.4" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.4"/>' + bodyOf(K, 27.4, 19, 9.2, 24, 3) + bandOf(K, c, 27.4, 26, 9.2, 12) + rimOf(27.4, 19, 9.2, 24, 3); },
        qu: function (c, K) { return '<defs>' + defsOf(K, c) + '</defs>' + tipOf(K, c, 'M26.4 42l5.4 8.4 4-3.4c-1 5-2.4 9-5 13-1.6-3-3-6-3.4-9z', 0.7) + '<path d="M31 1C20 4 15 13 15 23c0 7 3 12 7 16l8-6c5-7 8-15 8-25-1-3-4-6-7-7z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.6" stroke-linejoin="round"/><path d="M31 3C31 16 28 28 22 38" fill="none" stroke="' + RING + '" stroke-width="1.3"/><path d="M24 10l5 3M22 17l6 3M22 25l5 2" stroke="' + c + '" stroke-opacity=".7" stroke-width="2" stroke-linecap="round"/>' + specOf(37, 14, 2.4); },
        er: function (c, K) { var b = '#4f7cd1'; return '<defs>' + defsOf(K, '#f4a3b5') + '</defs>' + bodyOf(K, 16, 14, 32, 42, 8) + '<rect x="14" y="14" width="36" height="14" fill="' + b + '" fill-opacity=".6" stroke="' + dk(b, 0.12) + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#k' + K + ')"/><rect x="14" y="36" width="36" height="22" fill="#f4a3b5" fill-opacity=".7" stroke="#d9788f" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#k' + K + ')"/>' + rimOf(16, 14, 32, 42, 8) + '<path d="M22 20h14M22 24h8" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/>' + specOf(42, 46, 2.6); }
    };
    // ---------- many more gel tools, all built from the reference drawing: a rounded pale body, a rim, a colored band and a gel tip ----------
    // tips hang below the body (x, yb = bottom of the body, w = its width); each returns the path(s) of the tip, the front one last
    var TIPS = {
        chisel: function (x, yb, w) { return ['M' + (x + 3.5) + ' ' + (yb - 1) + 'V' + (yb + 9.4) + 'L' + (x + w - 3) + ' ' + (yb + 6.4) + 'V' + (yb - 1) + 'Z']; },
        bullet: function (x, yb, w) { return ['M' + (x + 3) + ' ' + (yb - 1) + 'V' + (yb + 4.6) + 'Q' + (x + 3) + ' ' + (yb + 10.4) + ' ' + (x + w / 2) + ' ' + (yb + 10.4) + 'Q' + (x + w - 3) + ' ' + (yb + 10.4) + ' ' + (x + w - 3) + ' ' + (yb + 4.6) + 'V' + (yb - 1) + 'Z']; },
        cone: function (x, yb, w) { return ['M' + (x + 4) + ' ' + (yb - 1) + 'L' + (x + w / 2) + ' ' + (yb + 11) + 'L' + (x + w - 4) + ' ' + (yb - 1) + 'Z']; },
        wide: function (x, yb, w) { return ['M' + (x + 1) + ' ' + (yb - 1) + 'V' + (yb + 7.4) + 'Q' + (x + w / 2) + ' ' + (yb + 11.4) + ' ' + (x + w - 1) + ' ' + (yb + 7.4) + 'V' + (yb - 1) + 'Z']; },
        brush: function (x, yb, w) { return ['M' + (x + 4) + ' ' + (yb - 1) + 'C' + (x + 4) + ' ' + (yb + 6) + ' ' + (x + w / 2 - 2) + ' ' + (yb + 8) + ' ' + (x + w / 2) + ' ' + (yb + 11) + 'C' + (x + w / 2 + 2) + ' ' + (yb + 8) + ' ' + (x + w - 4) + ' ' + (yb + 6) + ' ' + (x + w - 4) + ' ' + (yb - 1) + 'Z']; },
        fan: function (x, yb, w) { return ['M' + (x + 4) + ' ' + (yb - 1) + 'L' + (x + 0.5) + ' ' + (yb + 7.6) + 'Q' + (x + w / 2) + ' ' + (yb + 12.4) + ' ' + (x + w - 0.5) + ' ' + (yb + 7.6) + 'L' + (x + w - 4) + ' ' + (yb - 1) + 'Z']; },
        bevel: function (x, yb, w) { return ['M' + (x + 3) + ' ' + (yb - 1) + 'V' + (yb + 5.4) + 'L' + (x + w / 2) + ' ' + (yb + 10.4) + 'L' + (x + w - 3) + ' ' + (yb + 5.4) + 'V' + (yb - 1) + 'Z']; },
        round: function (x, yb, w) { return ['M' + (x + 4.4) + ' ' + (yb - 1) + 'Q' + (x + 2) + ' ' + (yb + 9) + ' ' + (x + w / 2) + ' ' + (yb + 10.4) + 'Q' + (x + w - 2) + ' ' + (yb + 9) + ' ' + (x + w - 4.4) + ' ' + (yb - 1) + 'Z']; },
        double: function (x, yb, w) { var f = 'M' + (x + 2.8) + ' ' + (yb - 1) + 'V' + (yb + 4.6) + 'Q' + (x + 2.8) + ' ' + (yb + 9.4) + ' ' + (x + 6.6) + ' ' + (yb + 9) + 'L' + (x + w - 7) + ' ' + (yb + 7) + 'Q' + (x + w - 5.4) + ' ' + (yb + 6) + ' ' + (x + w - 5.6) + ' ' + (yb + 3.6) + 'V' + (yb - 1) + 'Z'; return [f, f]; },
        drop: function (x, yb, w) { var cx = x + w / 2; return ['M' + cx + ' ' + (yb + 12) + 'C' + (x + 1.5) + ' ' + (yb + 6) + ' ' + (x + 3) + ' ' + (yb - 1) + ' ' + (x + 4) + ' ' + (yb - 1) + 'H' + (x + w - 4) + 'C' + (x + w - 3) + ' ' + (yb - 1) + ' ' + (x + w - 1.5) + ' ' + (yb + 6) + ' ' + cx + ' ' + (yb + 12) + 'Z']; },
        refdrop: function (x, yb, w) { var k = w / 30.45, f = function (v) { return +(v * k).toFixed(2); }; return ['M' + (x + f(6.88)) + ' ' + (yb + f(-2.86)) + 'V' + (yb + f(7.46)) + 'c0 0 ' + f(0.39) + ' ' + f(3.45) + ' ' + f(1.26) + ' ' + f(3.96) + 'c' + f(2.86) + ' ' + f(1.65) + ' ' + f(13.87) + ' ' + f(-2.54) + ' ' + f(13.87) + ' ' + f(-5.83) + 'V' + (yb + f(-2.86)) + 'Z']; },
        none: function () { return []; },
        spoon: function (x, yb, w) { return ['M' + (x + 4) + ' ' + (yb - 1) + 'Q' + (x + 0.5) + ' ' + (yb + 8) + ' ' + (x + w / 2) + ' ' + (yb + 11) + 'Q' + (x + w - 0.5) + ' ' + (yb + 8) + ' ' + (x + w - 4) + ' ' + (yb - 1) + 'Z']; }
    };
    // bands drawn inside the body (the body's clip path is k+K): flat, dome (glassy), double (a lighter strip under it), stripes, wave, dots, slant, glass (a long window)
    function bandsOf(kind, K, c, x, y, w, h, o) {
        o = o || {};
        var e = dk(c, 0.12), by = y + h * (o.byf || 0.34), st = ' stroke="' + e + '" stroke-opacity=".8" stroke-width="1.3" clip-path="url(#k' + K + ')"';
        if (kind === 'dome') return domeOf(K, c, x, by - 1, w, o.bh || 13);
        if (kind === 'double') return '<rect x="' + (x - 2) + '" y="' + (by + 10) + '" width="' + (w + 4) + '" height="4.4" fill="' + lt(c, 0.5) + '" clip-path="url(#k' + K + ')"/><rect x="' + (x - 2) + '" y="' + by + '" width="' + (w + 4) + '" height="10.6" fill="' + c + '" fill-opacity=".82"' + st + '/>';
        if (kind === 'stripes') return '<rect x="' + (x - 2) + '" y="' + (by - 3) + '" width="' + (w + 4) + '" height="4.4" fill="' + c + '" fill-opacity=".7"' + st + '/><rect x="' + (x - 2) + '" y="' + (by + 6) + '" width="' + (w + 4) + '" height="4.4" fill="' + c + '" fill-opacity=".7"' + st + '/>';
        if (kind === 'wave') return '<path d="M' + (x - 2) + ' ' + (by + 1) + 'q' + (w / 4 + 1) + ' -5 ' + (w / 2 + 1) + ' 0t' + (w / 2 + 1) + ' 0V' + (by + 12) + 'q' + (-w / 4 - 1) + ' -5 ' + (-w / 2 - 1) + ' 0t' + (-w / 2 - 1) + ' 0Z" fill="' + c + '" fill-opacity=".62"' + st + '/>';
        if (kind === 'dots') return '<rect x="' + (x - 2) + '" y="' + by + '" width="' + (w + 4) + '" height="11" fill="' + c + '" fill-opacity=".5"' + st + '/><circle cx="' + (x + w * 0.3) + '" cy="' + (by + 5.5) + '" r="1.3" fill="#fff"/><circle cx="' + (x + w * 0.55) + '" cy="' + (by + 5.5) + '" r="1.3" fill="#fff"/><circle cx="' + (x + w * 0.8) + '" cy="' + (by + 5.5) + '" r="1.3" fill="#fff"/>';
        if (kind === 'slant') return '<path d="M' + (x - 2) + ' ' + (by + 9) + 'L' + (x + w + 2) + ' ' + (by - 1) + 'V' + (by + 8) + 'L' + (x - 2) + ' ' + (by + 18) + 'Z" fill="' + c + '" fill-opacity=".62"' + st + '/>';
        if (kind === 'glass') return '<rect x="' + (x + w * 0.28) + '" y="' + (y + 6) + '" width="' + (w * 0.44) + '" height="' + (h - 12) + '" rx="' + (w * 0.22) + '" fill="url(#d' + K + ')" stroke="' + e + '" stroke-opacity=".8" stroke-width="1.2"/><rect x="' + (x + w * 0.4) + '" y="' + (y + 9) + '" width="1.8" height="' + (h - 18) + '" rx=".9" fill="#fff" opacity=".8"/>';
        return '<rect x="' + (x - 2) + '" y="' + by + '" width="' + (w + 4) + '" height="11" fill="' + c + '" fill-opacity=".58"' + st + '/>';
    }
    // Tip STYLES: besides the tip shape, the tip can be painted like the Keydown style the tool applies (a glossy drop for Gel Drops, a glassy sheen for Aero chips, a thick rim for Rim chips, dark glass for Dark Gel...).
    // Every style is the tip's own path painted in layers (bounding-box gradients, so it fits any shape), plus a clipped inner stroke for rims and glows.
    function styledTip(K, c, d, ts) {
        var P = function (extra) { return '<path d="' + d + '" ' + extra + '/>'; };
        var lin = function (id, stops) { return '<linearGradient id="' + id + K + '" x1="0" y1="0" x2="0" y2="1">' + stops.map(function (q) { return '<stop offset="' + q[0] + '" stop-color="' + q[1] + '"' + (q[2] != null ? ' stop-opacity="' + q[2] + '"' : '') + '/>'; }).join('') + '</linearGradient>'; };
        var rad = function (id, cx, cy, r, stops) { return '<radialGradient id="' + id + K + '" cx="' + cx + '" cy="' + cy + '" r="' + r + '">' + stops.map(function (q) { return '<stop offset="' + q[0] + '" stop-color="' + q[1] + '"' + (q[2] != null ? ' stop-opacity="' + q[2] + '"' : '') + '/>'; }).join('') + '</radialGradient>'; };
        var clip = '<clipPath id="tc' + K + '"><path d="' + d + '"/></clipPath>';
        var inner = function () { return ''; }; // no inner outline strokes on tips (they looked busy)
        var W = '#ffffff';
        if (ts === 'drop') return '<defs>' + rad('s', 0.5, 0.64, 0.66, [[0, lt(c, 0.78)], [0.42, c], [1, dk(c, 0.24)]]) + rad('g', 0.33, 0.3, 0.3, [[0, W, 0.95], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.3) + '" stroke-width="1.5" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"') + inner(W, 2.6, 0.4);
        if (ts === 'aero') return '<defs>' + lin('s', [[0, c], [0.6, c], [1, lt(c, 0.62)]]) + lin('g', [[0, W, 0.9], [0.42, W, 0.42], [0.43, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.42) + '" stroke-width="1.8" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"') + inner(W, 1.6, 0.35);
        if (ts === 'rim') return '<defs>' + lin('s', [[0, lt(c, 0.92)], [1, lt(c, 0.7)]]) + lin('g', [[0, W, 0.95], [0.3, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + c + '" stroke-width="2.8" stroke-linejoin="round"') + inner(W, 2.2, 0.85) + P('fill="url(#g' + K + ')"');
        if (ts === 'dark') return '<defs>' + lin('s', [[0, dk(c, 0.55)], [1, dk(c, 0.8)]]) + lin('g', [[0, W, 0.3], [0.4, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + lt(c, 0.25) + '" stroke-width="1.3" stroke-linejoin="round"') + inner(c, 3.4, 0.55) + P('fill="url(#g' + K + ')"');
        if (ts === 'aqua') return '<defs>' + lin('s', [[0, c], [0.62, lt(c, 0.7)], [1, W]]) + rad('g', 0.5, 0.2, 0.36, [[0, W, 0.85], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.22) + '" stroke-width="1.6" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"') + inner(W, 2, 0.5);
        if (ts === 'select') return '<defs>' + lin('s', [[0, lt(c, 0.82)], [0.6, lt(c, 0.66)], [0.61, c, 0.9], [1, c, 0.9]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.2) + '" stroke-width="1.5" stroke-linejoin="round"') + inner(W, 1.6, 0.6);
        if (ts === 'ring') return '<defs>' + lin('s', [[0, lt(c, 0.9)], [1, lt(c, 0.75)]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + c + '" stroke-width="3" stroke-linejoin="round"') + inner(W, 2, 0.8);
        if (ts === 'tide') return '<defs>' + lin('s', [[0, lt(c, 0.88)], [0.45, lt(c, 0.65)], [1, c]]) + lin('g', [[0, W, 0.9], [0.32, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.2) + '" stroke-width="1.6" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"') + inner(W, 1.6, 0.6);
        if (ts === 'well') return '<defs>' + lin('s', [[0, lt(c, 0.5)], [1, lt(c, 0.88)]]) + lin('g', [[0, '#000', 0.3], [0.4, '#000', 0], [1, '#000', 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + lt(c, 0.3) + '" stroke-width="1.4" stroke-linejoin="round"') + inner(c, 3.6, 0.35) + P('fill="url(#g' + K + ')"');
        if (ts === 'glint') return '<defs>' + lin('s', [[0, c], [1, dk(c, 0.2)]]) + '<linearGradient id="g' + K + '" x1="0" y1="0" x2="1" y2="0.4"><stop offset=".3" stop-color="#fff" stop-opacity="0"/><stop offset=".45" stop-color="#fff" stop-opacity=".8"/><stop offset=".55" stop-color="#fff" stop-opacity=".8"/><stop offset=".7" stop-color="#fff" stop-opacity="0"/></linearGradient>' + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.42) + '" stroke-width="1.8" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"');
        if (ts === 'backlit') return '<defs>' + lin('s', [[0, W], [1, lt(c, 0.88)]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + c + '" stroke-width="1.5" stroke-linejoin="round"') + inner(c, 4.2, 0.7);
        if (ts === 'ring2') return '<defs>' + lin('s', [[0, lt(c, 0.9)], [1, lt(c, 0.76)]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.2) + '" stroke-width="2.6" stroke-linejoin="round"') + inner(W, 2.4, 0.95) + inner(lt(c, 0.3), 4.2, 0.4);
        if (ts === 'obsidian') return '<defs>' + lin('s', [[0, mixc(c, '#1a1d27', 0.7)], [1, '#0b0d14']]) + lin('g', [[0, W, 0.24], [0.4, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + c + '" stroke-width="1.4" stroke-linejoin="round"') + inner(c, 3.4, 0.5) + P('fill="url(#g' + K + ')"');
        if (ts === 'pop') return '<defs>' + rad('s', 0.42, 0.34, 0.78, [[0, lt(c, 0.96)], [0.4, lt(c, 0.94)], [1, lt(c, 0.74)]]) + rad('g', 0.3, 0.3, 0.1, [[0, W, 1], [0.8, W, 1], [0.82, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="' + dk(c, 0.12) + '" stroke-width="1.9" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"');
        if (ts === 'prism') return '<defs>' + lin('s', [[0, W], [1, lt(c, 0.88)]]) + '<linearGradient id="sg' + K + '" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="' + c + '"/><stop offset="1" stop-color="' + mixc(c, '#ff4fb4', 0.6) + '"/></linearGradient>' + lin('g', [[0, W, 0.9], [0.3, W, 0], [1, W, 0]]) + clip + '</defs>' + P('fill="url(#s' + K + ')" stroke="url(#sg' + K + ')" stroke-width="2.6" stroke-linejoin="round"') + P('fill="url(#g' + K + ')"');
        return '';
    }
    function gelTool(o, c, K) {
        var x = o.x || 22, y = o.y == null ? 2 : o.y, w = o.w || 20, h = o.h || 47, r = o.r || 7, yb = y + h, tips = TIPS[o.tip || 'bullet'](x, yb, w);
        var out = '<defs>' + defsOf(K, c) + '</defs>' + (o.under ? o.under(c, K, x, y, w, h) : '');
        tips.forEach(function (d, i) { var back = tips.length > 1 && i < tips.length - 1; if (o.ts && !back) { var sty = styledTip(K, c, d, o.ts); if (sty) { out += sty; return; } } out += '<path d="' + d + '"' + (back ? ' transform="translate(3.4 1.6)"' : '') + ' fill="url(#t' + K + ')" fill-opacity="1" stroke="' + (back ? lt(c, 0.12) : dk(c, 0.14)) + '" stroke-opacity="1" stroke-width="' + (back ? 1.7 : 1.5) + '" stroke-linejoin="round"/>'; });
        out += bodyOf(K, x, y, w, h, r) + bandsOf(o.band || 'flat', K, c, x, y, w, h, o);
        if (o.cap) out += '<rect x="' + (x - 1) + '" y="' + (y - 1) + '" width="' + (w + 2) + '" height="' + o.cap + '" fill="' + c + '" fill-opacity=".85" clip-path="url(#k' + K + ')"/><rect x="' + x + '" y="' + (y + o.cap - 0.4) + '" width="' + w + '" height="1.2" fill="#fff" fill-opacity=".6" clip-path="url(#k' + K + ')"/>';
        if (o.lines) out += lineOf('M' + (x + 4) + ' ' + (y + 6) + 'h' + (w - 8)) + lineOf('M' + (x + 4) + ' ' + (yb - 6) + 'h' + (w - 8));
        out += rimOf(x, y, w, h, r);
        if (o.clip) out += '<rect x="' + (x + w + 0.6) + '" y="' + (y + 5) + '" width="2.8" height="15" rx="1.4" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.2"/>';
        out += (o.spec ? specOf(x + w - 4.4, y + 8, 1.7) : '') + (o.over ? o.over(c, K, x, y, w, h) : ''); // the small white ellipse is no longer on every tool, only where a tool asks for it (spec: true)
        return o.dark ? out.replace(/#ededed/g, '#1b2135').replace(/#c1c1c1/g, '#5f6d9c') : out;
    }
    var GENS = [
        ['gw', 'Gel wedge', { band: 'slant', tip: 'chisel', cap: 7 }, 'sweep', ''], ['gj', 'Gel jumbo', { x: 17, w: 30, r: 11, band: 'dome', tip: 'wide', h: 46 }, 'sweep', ''], ['gn', 'Gel needle', { x: 27, w: 10, r: 5, band: 'flat', tip: 'cone', h: 44 }, 'zig', ''],
        ['gf2', 'Gel fan', { x: 24, w: 16, band: 'double', tip: 'fan', cap: 6 }, 'brush', 'drip'], ['gp2', 'Gel spoon', { band: 'double', tip: 'spoon', lines: true }, 'sweep', ''], ['gv', 'Gel wave', { band: 'wave', tip: 'bullet', cap: 6 }, 'sweep', 'ring'],
        ['gd', 'Gel dots', { band: 'dots', tip: 'round' }, 'zig', 'spark'], ['gt', 'Gel twin', { band: 'stripes', tip: 'bevel', cap: 6 }, 'sweep', ''], ['gm', 'Gel mini', { x: 25, w: 14, y: 10, h: 36, r: 6, band: 'flat', tip: 'cone', cap: 6 }, 'zig', ''],
        ['gb', 'Gel barrel', { x: 19, w: 26, r: 10, band: 'stripes', tip: 'bullet', h: 44 }, 'sweep', ''], ['gc', 'Gel cap', { band: 'flat', tip: 'chisel', cap: 9, clip: true }, 'sweep', ''], ['gh', 'Gel brush', { x: 23, w: 18, band: 'dome', tip: 'brush', cap: 6 }, 'brush', 'drip'],
        ['gr', 'Gel round', { x: 21, w: 22, r: 11, band: 'flat', tip: 'round' }, 'sweep', 'ring'], ['gk', 'Gel block', { x: 18, w: 28, r: 6, band: 'double', tip: 'wide', h: 44 }, 'sweep', ''], ['gl2', 'Gel slant', { band: 'slant', tip: 'bevel' }, 'zig', ''],
        ['gg', 'Gel glass', { band: 'glass', tip: 'bullet' }, 'sweep', 'spark'], ['gi', 'Gel slim chisel', { x: 25, w: 14, r: 6, band: 'flat', tip: 'chisel', lines: true }, 'zig', ''], ['go', 'Gel pillow', { x: 20, w: 24, r: 12, y: 6, h: 42, band: 'dome', tip: 'fan' }, 'brush', ''],
        ['ge', 'Gel capsule', { x: 23, w: 18, r: 9, band: 'double', tip: 'bullet', cap: 8 }, 'sweep', 'ring'], ['gu', 'Gel tube', { x: 26, w: 12, r: 6, band: 'glass', tip: 'cone', h: 46 }, 'zig', 'spark'], ['gz', 'Gel twin drop', { band: 'dome', tip: 'double', cap: 7 }, 'brush', 'drip'],
        ['ga', 'Gel duo', { band: 'double', tip: 'double', clip: true }, 'sweep', ''], ['gx', 'Gel stripe', { band: 'stripes', tip: 'cone', x: 24, w: 16 }, 'zig', ''], ['gy', 'Gel big wedge', { x: 18, w: 28, r: 9, band: 'slant', tip: 'chisel', h: 44, cap: 8 }, 'sweep', ''], ['gq', 'Gel soft wave', { x: 20, w: 24, r: 10, band: 'wave', tip: 'spoon', h: 45 }, 'brush', 'drip']
    ];
    // tools made to match Keydown styles: each carries a feature of the style it paints (selection handles, a rim ring, glass sheen, a check badge, a wobbly ring, a bubble wand, a toast tail, a circle, a dark gloss, a drop, an aqua blob)
    var dkc = function (c) { return dk(c, 0.18); };
    var STYLE_TOOLS = [
        ['ks', 'Select pen', { ts: 'select', band: 'flat', tip: 'cone', x: 24, w: 16, over: function (c, K, x, y, w, h) { var by = y + h * 0.34; return '<path d="M' + x + ' ' + by + 'v-5" stroke="' + dkc(c) + '" stroke-width="1.4"/><circle cx="' + x + '" cy="' + (by - 6) + '" r="2.4" fill="' + c + '" stroke="' + dkc(c) + '" stroke-width="1.2"/><path d="M' + (x + w) + ' ' + (by + 11) + 'v5" stroke="' + dkc(c) + '" stroke-width="1.4"/><circle cx="' + (x + w) + '" cy="' + (by + 17) + '" r="2.4" fill="' + c + '" stroke="' + dkc(c) + '" stroke-width="1.2"/>'; } }, 'zig', ''],
        ['kr', 'Rim pen', { ts: 'rim', x: 20, w: 24, r: 10, band: 'stripes', tip: 'bullet', h: 45, over: function (c, K, x, y, w, h) { return '<rect x="' + (x + 3) + '" y="' + (y + 3) + '" width="' + (w - 6) + '" height="' + (h - 6) + '" rx="' + 7 + '" fill="none" stroke="' + c + '" stroke-opacity=".75" stroke-width="1.8"/>'; } }, 'sweep', 'ring'],
        ['ka', 'Aero marker', { ts: 'aero', band: 'dome', tip: 'bevel', over: function (c, K, x, y, w, h) { return '<path d="M' + (x + 1.5) + ' ' + (y + 8) + 'Q' + (x + 1.5) + ' ' + (y + 1.5) + ' ' + (x + 8) + ' ' + (y + 1.5) + 'H' + (x + w - 3) + 'L' + (x + 2) + ' ' + (y + 30) + 'Z" fill="#fff" fill-opacity=".5"/><path d="M' + (x + w - 2.4) + ' ' + (y + 8) + 'L' + (x + w - 2.4) + ' ' + (y + h - 8) + '" stroke="#fff" stroke-opacity=".6" stroke-width="1.6" stroke-linecap="round"/>'; } }, 'sweep', 'spark'],
        ['km', 'Aero mark pen', { band: 'flat', tip: 'chisel', over: function (c, K, x, y, w, h) { var cx = x + w / 2, cy = y + h - 12; return '<circle cx="' + cx + '" cy="' + cy + '" r="5.6" fill="' + c + '" stroke="' + dkc(c) + '" stroke-width="1.4"/><path d="M' + (cx - 2.8) + ' ' + cy + 'l2.2 2.4 3.6-4.6" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>'; } }, 'sweep', ''],
        ['kw', 'Wobble ring pen', { ts: 'ring', tip: 'round', band: 'none', over: function (c, K, x, y, w, h) { var by = y + h * 0.3, d = 'M' + (x - 1.5) + ' ' + by; for (var i = 0; i < 6; i++) d += 'q' + (w / 6 + 0.6) + ' ' + (i % 2 ? 3 : -3) + ' ' + ((w + 3) / 6) + ' 0'; d += 'v13'; for (var j = 0; j < 6; j++) d += 'q' + (-(w + 3) / 12 - 0.3) + ' ' + (j % 2 ? -3 : 3) + ' ' + (-(w + 3) / 6) + ' 0'; return '<path d="' + d + 'Z" fill="' + c + '" fill-opacity=".5" stroke="' + dkc(c) + '" stroke-width="1.5" stroke-linejoin="round" clip-path="url(#k' + K + ')"/>'; } }, 'brush', 'ring'],
        ['kb', 'Bubble wand', { x: 29, w: 6, r: 3, h: 38, tip: 'none', band: 'flat', under: function (c, K) { return '<circle cx="32" cy="48" r="10.5" fill="url(#t' + K + ')" fill-opacity=".38" stroke="' + dkc(c) + '" stroke-width="1.6"/><circle cx="32" cy="48" r="7.2" fill="none" stroke="#fff" stroke-opacity=".7" stroke-width="1.1"/><ellipse cx="27.6" cy="43.4" rx="3.2" ry="1.6" fill="#fff" transform="rotate(-35 27.6 43.4)"/><circle cx="46" cy="38" r="3.2" fill="none" stroke="' + dkc(c) + '" stroke-width="1.2"/><circle cx="17" cy="50" r="2.4" fill="none" stroke="' + dkc(c) + '" stroke-width="1.2"/>'; } }, 'sweep', 'ring'],
        ['kt', 'Toast pen', { ts: 'aero', x: 14, w: 36, y: 4, h: 36, r: 9, band: 'double', tip: 'wide', over: function (c, K, x, y, w, h) { return '<path d="M' + (x + 8) + ' ' + (y + h - 1) + 'l-3.6 7.4 8-5.4z" fill="' + PALE + '" stroke="' + RING + '" stroke-width="1.4" stroke-linejoin="round"/>'; } }, 'sweep', ''],
        ['kc', 'Circle mark pen', { x: 25, w: 14, r: 7, band: 'flat', tip: 'cone', over: function (c, K, x, y, w, h) { return '<ellipse cx="32" cy="' + (y + h + 5) + '" rx="12" ry="5" fill="none" stroke="' + c + '" stroke-width="2.2" stroke-opacity=".85"/><ellipse cx="32" cy="' + (y + h + 5) + '" rx="12" ry="5" fill="none" stroke="#fff" stroke-width=".8" stroke-opacity=".7"/>'; } }, 'lasso', ''],
        ['kd', 'Dark gel pen', { ts: 'dark', dark: true, band: 'dome', tip: 'bullet', cap: 7 }, 'sweep', 'spark'],
        ['kp', 'Gel drop pen', { ts: 'drop', x: 22, w: 20, r: 7, y: 2, h: 50, band: 'dome', tip: 'refdrop', nospec: true, byf: 0.28, bh: 12.4, over: function (c, K, x, y, w, h) { var k = w / 30.45, yb = y + h; return '<ellipse cx="' + (x + 15.4 * k) + '" cy="' + (yb + 7.4 * k) + '" rx="' + (1.8 * k + 0.4) + '" ry="' + (1 * k + 0.2) + '" fill="#fff" transform="rotate(-24 ' + (x + 15.4 * k) + ' ' + (yb + 7.4 * k) + ')"/>'; } }, 'brush', 'drip'],
        ['kq', 'Aqua blob pen', { ts: 'aqua', x: 21, w: 22, r: 11, band: 'double', tip: 'round', y: 4, h: 44, over: function (c, K, x, y, w, h) { return '<ellipse cx="' + (x + 6.6) + '" cy="' + (y + 7) + '" rx="4.6" ry="2.4" fill="#fff" fill-opacity=".9" transform="rotate(-30 ' + (x + 6.6) + ' ' + (y + 7) + ')"/><ellipse cx="' + (x + w / 2) + '" cy="' + (y + h - 6) + '" rx="' + (w / 2 - 4) + '" ry="3" fill="' + c + '" fill-opacity=".35"/>'; } }, 'sweep', 'ring']
    ];
    // tip shapes made for the newer Keydown chip families (every new tool gets a tip of its own, never a reused one)
    TIPS.wave = function (x, yb, w) { return ['M' + (x + 3) + ' ' + (yb - 1) + 'V' + (yb + 5) + 'Q' + (x + w * 0.3) + ' ' + (yb + 11) + ' ' + (x + w / 2) + ' ' + (yb + 6) + 'T' + (x + w - 3) + ' ' + (yb + 5) + 'V' + (yb - 1) + 'Z']; };
    TIPS.fish = function (x, yb, w) { return ['M' + (x + 2) + ' ' + (yb - 1) + 'V' + (yb + 10) + 'H' + (x + w / 2 - 3) + 'L' + (x + w / 2) + ' ' + (yb + 5) + 'L' + (x + w / 2 + 3) + ' ' + (yb + 10) + 'H' + (x + w - 2) + 'V' + (yb - 1) + 'Z']; };
    TIPS.shard = function (x, yb, w) { return ['M' + (x + 2) + ' ' + (yb - 1) + 'L' + (x + w - 6) + ' ' + (yb + 11.5) + 'L' + (x + w - 2) + ' ' + (yb + 3) + 'V' + (yb - 1) + 'Z']; };
    TIPS.flame = function (x, yb, w) { var m = x + w / 2; return ['M' + (x + 4) + ' ' + (yb - 1) + 'C' + (x + 2) + ' ' + (yb + 6) + ' ' + (m - 2) + ' ' + (yb + 8) + ' ' + m + ' ' + (yb + 12.5) + 'C' + (m + 2) + ' ' + (yb + 8) + ' ' + (x + w - 2) + ' ' + (yb + 6) + ' ' + (x + w - 4) + ' ' + (yb - 1) + 'Z']; };
    TIPS.donut = function (x, yb, w) { var cx = x + w / 2, cy = yb + 5.5, rx = w / 2 - 2, ry = 6.5, r2 = rx * 0.5, q2 = ry * 0.45; return ['M' + (cx - rx) + ' ' + cy + 'a' + rx + ' ' + ry + ' 0 1 1 ' + (2 * rx) + ' 0a' + rx + ' ' + ry + ' 0 1 1 ' + (-2 * rx) + ' 0ZM' + (cx - r2) + ' ' + cy + 'a' + r2 + ' ' + q2 + ' 0 1 0 ' + (2 * r2) + ' 0a' + r2 + ' ' + q2 + ' 0 1 0 ' + (-2 * r2) + ' 0Z']; };
    TIPS.facet = function (x, yb, w) { return ['M' + (x + 3) + ' ' + (yb - 1) + 'L' + (x + 0.5) + ' ' + (yb + 4.5) + 'L' + (x + w / 2) + ' ' + (yb + 11.5) + 'L' + (x + w - 0.5) + ' ' + (yb + 4.5) + 'L' + (x + w - 3) + ' ' + (yb - 1) + 'Z']; };
    TIPS.lean = function (x, yb, w) { return ['M' + (x + 4) + ' ' + (yb - 1) + 'L' + (x + w + 1) + ' ' + (yb - 1) + 'L' + (x + w - 4) + ' ' + (yb + 10) + 'L' + (x - 1) + ' ' + (yb + 10) + 'Z']; };
    TIPS.bubble = function (x, yb, w) { return ['M' + (x + 5) + ' ' + (yb - 1) + 'L' + (x + w - 5) + ' ' + (yb - 1) + 'C' + (x + w + 1) + ' ' + (yb + 2) + ' ' + (x + w + 1) + ' ' + (yb + 11) + ' ' + (x + w / 2) + ' ' + (yb + 12) + 'C' + (x - 1) + ' ' + (yb + 11) + ' ' + (x - 1) + ' ' + (yb + 2) + ' ' + (x + 5) + ' ' + (yb - 1) + 'Z']; };
    // tools made for the newer Keydown chip families (Tide, Well, Glint, Backlit, Ring, Obsidian, Prism): the tip is painted like the chip
    var NEWK = [
        ['za', 'Tide pen', { ts: 'tide', band: 'double', tip: 'wave' }, 'sweep', ''], ['zb', 'Well pen', { ts: 'well', band: 'flat', tip: 'fish' }, 'sweep', ''],
        ['zc', 'Glint pen', { ts: 'glint', band: 'glass', tip: 'shard' }, 'zig', 'spark'], ['zd', 'Backlit pen', { ts: 'backlit', band: 'flat', tip: 'flame' }, 'brush', 'ring'],
        ['ze', 'Ring pen', { ts: 'ring2', band: 'stripes', tip: 'donut' }, 'sweep', 'ring'], ['zf', 'Obsidian pen', { ts: 'obsidian', dark: true, band: 'dome', tip: 'facet' }, 'sweep', 'spark'],
        ['zg', 'Prism pen', { ts: 'prism', band: 'dome', tip: 'lean' }, 'zig', ''],
        ['zh', 'Pop pen', { ts: 'pop', band: 'glass', tip: 'bubble' }, 'sweep', 'ring']
    ];
    NEWK.forEach(function (g) { ART[g[0]] = function (c, K) { return gelTool(g[2], c, K); }; U.push([g[0], g[1], g[3], g[4]]); });
    STYLE_TOOLS.forEach(function (g) { ART[g[0]] = function (c, K) { return gelTool(g[2], c, K); }; U.push([g[0], g[1], g[3], g[4]]); });
    GENS.forEach(function (g) { ART[g[0]] = function (c, K) { return gelTool(g[2], c, K); }; U.push([g[0], g[1], g[3], g[4]]); });
    // the Gel split pen follows the third drawing of the reference: a bright opaque band with a lighter strip under it, and a two-layer tip
    ART.gs = function (c, K) { return gelTool({ band: 'double', tip: 'double' }, c, K); };

    // The Gel drop pen and the Gel split pen are copied straight from the reference drawing (highlighter examples.svg, the second and third pen): the same shapes, gradients and
    // layers, scaled to the tool's size and recolored from the tool's tint (the reference is cyan, #13e7ff).
    var REF_RIM2 = 'm 75.593321,75.357674 c -6.246223,0 -11.304736,5.060065 -11.304736,11.306287 v 55.277249 c 0,6.24622 5.058513,11.3068 11.304736,11.3068 h 9.837643 c 6.246223,0 11.306803,-5.06058 11.306803,-11.3068 V 86.663961 c 0,-6.246222 -5.06058,-11.306287 -11.306803,-11.306287 z m 0,1.999878 h 9.837643 c 5.172818,0 9.306925,4.133592 9.306925,9.306409 v 55.277249 c 0,5.17281 -4.134107,9.30692 -9.306925,9.30692 h -9.837643 c -5.172818,0 -9.304858,-4.13411 -9.304858,-9.30692 V 86.663961 c 0,-5.172817 4.13204,-9.306409 9.304858,-9.306409 z';
    var REF_RIM3 = 'm 117.92667,75.357674 c -6.24623,0 -11.30475,5.060065 -11.30475,11.306287 v 55.277249 c 0,6.24622 5.05852,11.3068 11.30475,11.3068 h 9.83764 c 6.24623,0 11.30681,-5.06058 11.30681,-11.3068 V 86.663961 c 0,-6.246222 -5.06058,-11.306287 -11.30681,-11.306287 z m 0,1.999878 h 9.83764 c 5.17283,0 9.30694,4.133592 9.30694,9.306409 v 55.277249 c 0,5.17281 -4.13411,9.30692 -9.30694,9.30692 h -9.83764 c -5.17283,0 -9.30487,-4.13411 -9.30487,-9.30692 V 86.663961 c 0,-5.172817 4.13204,-9.306409 9.30487,-9.306409 z';
    function refPen(kind, c, K) {
        var sc = 0.66, mid = kind === 'drop' ? 80.51 : 122.85, tx = 32 - mid * sc, ty = 1.2 - 75.36 * sc;
        var ST = dk(c, 0.17), E1 = lt(c, 0.06), C35 = lt(c, 0.35), C60 = lt(c, 0.62), C40 = lt(c, 0.4), C45 = lt(c, 0.45);
        var stop = function (o, col, op) { return '<stop offset="' + o + '" stop-color="' + col + '" stop-opacity="' + op + '"/>'; };
        var clip = '<clipPath id="rc' + K + '" clipPathUnits="userSpaceOnUse"><rect x="22.95426" y="76.35804" width="30.44953" height="75.889587" rx="10.305993" ry="10.305993"/></clipPath>';
        var out;
        if (kind === 'drop') {
            out = '<defs>' + clip +
                '<linearGradient id="ra' + K + '" x1="79.720993" y1="165.07774" x2="79.720993" y2="147.94209" gradientUnits="userSpaceOnUse">' + stop(0.12693499, c, 0.64940238) + stop(0.71362227, c, 0) + '</linearGradient>' +
                '<linearGradient id="rb' + K + '" x1="38.179024" y1="121.77905" x2="38.179024" y2="91.329529" gradientUnits="userSpaceOnUse">' + stop(0.09133127, c, 0.72310758) + stop(0.75386995, c, 0) + '</linearGradient></defs>' +
                '<g transform="translate(' + tx.toFixed(3) + ' ' + ty.toFixed(3) + ') scale(' + sc + ')">' +
                '<path fill="#ffffff" fill-opacity="1" d="m 72.167727,149.39182 -0.01455,10.31596 c 0,0 0.387417,3.44862 1.263859,3.95463 2.85774,1.64992 13.871779,-2.53621 13.871779,-5.83361 v -8.86147 z"/>' +
                '<path style="fill:url(#ra' + K + ');fill-opacity:0.522491;stroke:' + ST + ';stroke-width:2;stroke-linejoin:round;stroke-opacity:0.704152" d="m 72.167727,149.39182 -0.01455,10.31596 c 0,0 0.387417,3.44862 1.263859,3.95463 2.85774,1.64992 13.871779,-2.53621 13.871779,-5.83361 v -8.86147 z"/>' +
                '<rect style="fill:#ededed;fill-opacity:1;stroke:none" width="30.44953" height="75.889587" x="65.287598" y="76.35804" rx="10.305993" ry="10.305993"/>' +
                '<path clip-path="url(#rc' + K + ')" style="fill:url(#rb' + K + ');fill-opacity:0.522491;stroke:' + ST + ';stroke-width:2.28132;stroke-linejoin:round;stroke-opacity:0.704152" transform="matrix(1,0,0,0.76857979,42.333335,23.110173)" d="m 17.423916,100.86238 c 0,0 6.088284,-4.567661 20.638345,-4.567661 14.55006,0 19.853854,4.567661 19.853854,4.567661 v 15.95147 H 17.423916 Z"/>' +
                '<path style="fill:#c1c1c1;stroke-linejoin:round" d="' + REF_RIM2 + '"/>' +
                '<ellipse style="fill:#ffffff;fill-opacity:1;stroke:none" cx="0.84948814" cy="178.99921" rx="1.7907218" ry="0.98063332" transform="rotate(-27.403998)"/>' +
                '<ellipse style="fill:#ffffff;fill-opacity:1;stroke:none" cx="65.603264" cy="127.05316" rx="2.000056" ry="1.1200312" transform="rotate(-12.549582)"/></g>';
        } else {
            out = '<defs>' + clip +
                '<linearGradient id="re' + K + '" gradientUnits="userSpaceOnUse" gradientTransform="translate(84.666671)" x1="37.42268" y1="148.33633" x2="37.42268" y2="164.2081">' + stop(0, c, 0.99800795) + stop(0.93962848, '#ffffff', 1) + '</linearGradient>' +
                '<linearGradient id="rf' + K + '" gradientUnits="userSpaceOnUse" gradientTransform="translate(88.722739,2.7655012)" x1="37.42268" y1="148.33633" x2="37.42268" y2="164.2081">' + stop(0.43343651, C35, 1) + stop(0.93962848, '#ffffff', 1) + '</linearGradient></defs>' +
                '<g transform="translate(' + tx.toFixed(3) + ' ' + ty.toFixed(3) + ') scale(' + sc + ')">' +
                '<path fill="#ffffff" fill-opacity="1" d="m 120.45224,148.51622 c 0,0 -3.26678,16.01902 -1.2427,17.86905 2.02408,1.85003 12.29841,-1.75476 13.87179,-3.71694 1.57338,-1.96218 -0.87397,-14.48111 -0.87397,-14.48111 z"/>' +
                '<path style="fill:url(#rf' + K + ');fill-opacity:0.522491;stroke:' + E1 + ';stroke-width:2;stroke-linejoin:round;stroke-opacity:1" d="m 120.45224,148.51622 c 0,0 -3.26678,16.01902 -1.2427,17.86905 2.02408,1.85003 12.29841,-1.75476 13.87179,-3.71694 1.57338,-1.96218 -0.87397,-14.48111 -0.87397,-14.48111 z"/>' +
                '<path fill="#ffffff" fill-opacity="1" d="m 115.15347,149.25369 c 0,0 -2.02408,12.51605 0,14.36608 2.02408,1.85003 12.29841,-1.75476 13.87179,-3.71694 1.57338,-1.96218 0,-10.97814 0,-10.97814 z"/>' +
                '<path style="fill:url(#re' + K + ');fill-opacity:0.522491;stroke:' + ST + ';stroke-width:2;stroke-linejoin:round;stroke-opacity:1" d="m 115.15347,149.25369 c 0,0 -2.02408,12.51605 0,14.36608 2.02408,1.85003 12.29841,-1.75476 13.87179,-3.71694 1.57338,-1.96218 0,-10.97814 0,-10.97814 z"/>' +
                '<rect style="fill:#ededed;fill-opacity:1;stroke:none" width="30.44953" height="75.889587" x="107.6209" y="76.35804" rx="10.305993" ry="10.305993"/>' +
                '<rect clip-path="url(#rc' + K + ')" style="fill:' + C60 + ';fill-opacity:1;stroke:' + C40 + ';stroke-width:2.28132;stroke-linejoin:round" width="40.492199" height="15.951472" x="17.423916" y="100.86238" transform="matrix(1,0,0,0.76857979,84.666671,26.814339)"/>' +
                '<rect clip-path="url(#rc' + K + ')" style="fill:' + C45 + ';fill-opacity:1;stroke:' + ST + ';stroke-width:2.28132;stroke-linejoin:round;stroke-opacity:0.704152" width="40.492199" height="15.951472" x="17.423916" y="100.86238" transform="matrix(1,0,0,0.76857979,84.666671,22.051839)"/>' +
                '<path style="fill:#c1c1c1;stroke-linejoin:round" d="' + REF_RIM3 + '"/></g>';
        }
        return out;
    }
    ART.kp = function (c, K) { return refPen('drop', c, K); };
    ART.gs = function (c, K) { return refPen('split', c, K); };

    // The Aero marker (the tool of the Aero chips): the whole barrel is an Aero chip stood on its end, a glossy tube that is the color down to 60% of its height and melts into a light tint,
    // a deep edge that is darker at the top, a rounded white sheen across the top, a pale band, and a soft gray shadow underneath. Its nib is a glossy slanted blade, a tip shape of its own.
    TIPS.aeroblade = function (x, yb, w) { return ['M' + (x + 3) + ' ' + (yb - 1) + 'H' + (x + w - 3) + 'L' + (x + w - 1) + ' ' + (yb + 5.5) + 'L' + (x + w - 7.5) + ' ' + (yb + 11.5) + 'L' + (x + 2) + ' ' + (yb + 8.5) + 'Z']; };
    ART.ka = function (c, K) {
        var x = 22, y = 2, w = 20, h = 47, r = 8, yb = y + h, tip = TIPS.aeroblade(x, yb, w)[0];
        var stops = function (a) { return a.map(function (q) { return '<stop offset="' + q[0] + '" stop-color="' + q[1] + '"' + (q[2] != null ? ' stop-opacity="' + q[2] + '"' : '') + '/>'; }).join(''); };
        var defs = '<defs><linearGradient id="ba' + K + '" x1="0" y1="0" x2="0" y2="1">' + stops([[0, c], [0.6, c], [0.88, lt(c, 0.6)], [1, lt(c, 0.6)]]) + '</linearGradient>' +
            '<linearGradient id="bs' + K + '" x1="0" y1="0" x2="0" y2="1">' + stops([[0, dk(c, 0.62)], [1, dk(c, 0.28)]]) + '</linearGradient>' +
            '<linearGradient id="bh' + K + '" x1="0" y1="0" x2="0" y2="1">' + stops([[0, '#ffffff', 0.85], [0.3, '#ffffff', 0.85], [1, '#ffffff', 0.45]]) + '</linearGradient></defs>';
        return defs + styledTip(K + 't', c, tip, 'aero') +
            '<rect x="' + x + '" y="' + (y + 2.2) + '" width="' + w + '" height="' + h + '" rx="' + r + '" fill="#969696" fill-opacity=".5"/>' +
            '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + r + '" fill="url(#ba' + K + ')" stroke="url(#bs' + K + ')" stroke-width="2"/>' +
            '<rect x="' + (x + 1.4) + '" y="' + (y + 9.5) + '" width="' + (w - 2.8) + '" height="3.2" fill="#ffffff" fill-opacity=".3"/>' +
            '<rect x="' + (x + 2.6) + '" y="' + (y + 2.4) + '" width="' + (w - 5.2) + '" height="14" rx="6" fill="url(#bh' + K + ')"/>';
    };

    // doc = the tool drawn over the page (or as the cursor): its tip is see-through there, so the words show through; in the menus the tip fades to white
    function paint(id, c, K, doc) { var t = ART[id](c, K); return doc ? t.replace(/fill-opacity="1"/g, 'fill-opacity=".6"') : t; }
    var artN = 0;
    function art(id, tint, w) { var c = tint || '#3b82f6'; var K = 'u' + (++artN).toString(36); return '<svg viewBox="0 0 64 64" width="' + (w || 44) + '" height="' + (w || 44) + '" aria-hidden="true">' + paint(id, c, K) + '</svg>'; }
    var toolOf = function (id) { return id === 'er' ? ERASER : (U.filter(function (x) { return x[0] === id; })[0] || U[0]); };
    var el = function (t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
    var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
    var save = function () { try { if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); } catch (e) { } };
    // colors: the tool is tinted like the style it applies
    function rgbOf(c) { var m = /rgba?\(([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,\/]+([\d.]+%?))?/.exec(c || ''); if (m) return [+m[1], +m[2], +m[3], m[4] == null ? 1 : (/%$/.test(m[4]) ? parseFloat(m[4]) / 100 : +m[4])]; m = /^#([0-9a-f]{6})$/i.exec(c || ''); return m ? [parseInt(m[1].slice(0, 2), 16), parseInt(m[1].slice(2, 4), 16), parseInt(m[1].slice(4, 6), 16), 1] : null; }
    var hex = function (r) { return '#' + r.slice(0, 3).map(function (v) { return ('0' + Math.round(Math.max(0, Math.min(255, v))).toString(16)).slice(-2); }).join(''); };
    function edgeOf(c) { var r = rgbOf(c); return r ? hex([r[0] * 0.72, r[1] * 0.72, r[2] * 0.72]) : '#555555'; }

    /* ---------- the highlighters you make ---------- */
    // { id, name, tool, tint, s: { syn, tag, cls, pre, post, sample } }  (s = the Keydown style it applies)
    var hls = [], st = Object.assign({ cur: '', speed: 1, anim: true }, (function () { try { return JSON.parse(localStorage.getItem(KEYS) || '{}') || {}; } catch (e) { return {}; } })());
    st.on = false;
    try { hls = (JSON.parse(localStorage.getItem(LIST) || '[]') || []).filter(function (h) { return h && h.id && h.s; }); } catch (e) { hls = []; }
    var keep = function () { try { localStorage.setItem(KEYS, JSON.stringify({ cur: st.cur, speed: st.speed, anim: st.anim, seed3: !!st.seed3, seed4: !!st.seed4, seed5: !!st.seed5, seed6: !!st.seed6, seed7: !!st.seed7, groups: st.groups || [], grp: st.grp || '' })); localStorage.setItem(LIST, JSON.stringify(hls)); } catch (e) { } };
    st.groups = Array.isArray(st.groups) ? st.groups.filter(function (g) { return g && g.id && g.name; }) : [];
    // your utensils are saved the moment anything changes, when you leave the page, and a change made in another tab is picked up here, so an old tab can never put back what you deleted
    var reloadFrom = function () { try { var k = JSON.parse(localStorage.getItem(KEYS) || '{}') || {}; st.groups = Array.isArray(k.groups) ? k.groups : []; st.grp = k.grp || ''; st.cur = k.cur || st.cur; hls = (JSON.parse(localStorage.getItem(LIST) || '[]') || []).filter(function (h) { return h && h.id && h.s; }); if (st.cur !== 'eraser' && !hlOf(st.cur)) st.cur = hls[0] ? hls[0].id : ''; if (typeof refresh === 'function') refresh(); } catch (e) { } };
    window.addEventListener('storage', function (e) { if (e.key === LIST || e.key === KEYS) reloadFrom(); });
    window.addEventListener('pagehide', function () { keep(); });
    document.addEventListener('visibilitychange', function () { if (document.visibilityState === 'hidden') keep(); });
    var inGroup = function (h) { return !st.grp || h.g === st.grp; };
    var groupName = function (id) { var g = st.groups.filter(function (x) { return x.id === id; })[0]; return g ? g.name : ''; };
    var hlOf = function (id) { return hls.filter(function (h) { return h.id === id; })[0] || null; };
    var curHl = function () { return st.cur === 'eraser' ? null : (hlOf(st.cur) || hls[0] || null); };
    function tintNow() { var h = curHl(); return st.cur === 'eraser' ? '#f4a3b5' : (h && h.tint) || '#3b82f6'; }
    // what a style looks like: its real element (or the Keydown sample drawn by the converter)
    function sampleHtml(s, word) {
        var w = esc(word || 'Sample');
        try { if (s.tag && s.cls != null && s.cls !== '') return '<' + s.tag + ' class="' + esc(s.cls) + '" spellcheck="false">' + w + '</' + s.tag + '>'; } catch (e) { }
        try { if (window.kdDoc && s.pre != null) return window.kdDoc.inlineHtml(s.pre + (word || 'Sample') + s.post); } catch (e) { }
        return w;
    }
    // a style's own color: read it from the drawn sample (fill, else border, else text color)
    function autoTint(s) {
        var box = el('div'); box.style.cssText = 'position:fixed;left:-9999px;top:0;visibility:hidden'; box.innerHTML = sampleHtml(s); document.body.appendChild(box);
        var out = '#3b82f6';
        try {
            var t = box.querySelector('[class]') || box.firstElementChild;
            if (t) {
                // the real colors of a gel chip live in its gradients and shadows, not in its plain background, so every color the style paints counts: the most vivid wins
                var cs = getComputedStyle(t), cand = [rgbOf(cs.backgroundColor), parseFloat(cs.borderTopWidth) > 0 ? rgbOf(cs.borderTopColor) : null, rgbOf(cs.color)];
                var more = (cs.backgroundImage || '') + ' ' + (cs.boxShadow || '') + ' ' + (cs.textShadow || '');
                var re = /rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,\/]+([\d.]+%?))?\s*\)/g, mm;
                var re2 = /color\(srgb\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+%?))?\)/g;
                [cs.backgroundColor, cs.borderTopColor, cs.color, more].forEach(function (str) { var m2; re2.lastIndex = 0; while ((m2 = re2.exec(str || ''))) cand.push([+m2[1] * 255, +m2[2] * 255, +m2[3] * 255, m2[4] == null ? 1 : (/%$/.test(m2[4]) ? parseFloat(m2[4]) / 100 : +m2[4])]); });
                // a chip often keeps its main color in a custom property (--split-c, --chip, --c)
                ['--split-c', '--chip', '--c', '--hl-c'].forEach(function (v) { var val = (cs.getPropertyValue(v) || '').trim(), r0 = rgbOf(val); if (r0) cand.push(r0.slice(0, 3).concat([1])); });
                while ((mm = re.exec(more))) cand.push([+mm[1], +mm[2], +mm[3], mm[4] == null ? 1 : (/%$/.test(mm[4]) ? parseFloat(mm[4]) / 100 : +mm[4])]);
                var best = null, bs = -1;
                cand.filter(function (r) { return r && r[3] > 0.4; }).forEach(function (r) { var mx = Math.max(r[0], r[1], r[2]), mn = Math.min(r[0], r[1], r[2]), sc = (mx - mn) + mx * 1.1 - (mx < 110 ? 90 : 0) - (mn > 215 ? 160 : 0); if (sc > bs) { bs = sc; best = r; } });
                if (best) out = hex(best);
            }
        } catch (e) { }
        box.remove(); return out;
    }
    var starting = false;
    // one highlighter for each tool that was made for a Keydown style (Gel Selects, Rim chips, Aero chips, Aero Mark chips, Wobble Ring, Aero Bubble chips, Aero Toast, Circled Mark chips, Dark Gel chips, Gel Aqua chips)
    var WANT4 = [['#C#text#-', 'Gel Selects', 'ks'], ['!!#C#text#', 'Rim Chips', 'kr'], ['++C+text++', 'Aero Chips', 'ka'], ['++C?text++', 'Aero Mark', 'km'], ['#/C-text-', 'Wobble Ring', 'kw'], ['++C!text++', 'Aero Bubble', 'kb'], ['++C~text++', 'Aero Toast', 'kt'], ['++C2text++', 'Circled Mark', 'kc'], ['~CPT~text~CPT~', 'Dark Gel', 'kd'], ['#@C@text@', 'Gel Aqua', 'kq']];
    function seed5() {
        if (st.seed5) return;
        hls.forEach(function (h) { if (h.name === 'Gel Drops' && h.tool === 'fm') h.tool = 'kp'; });
        hls = hls.filter(function (h) { return !(h.name === 'Drop pen' && h.tool === 'kp'); });
        st.seed5 = true;
    }
    function seed4() {
        seed5();
        if (st.seed4) { seed6(); seed7(); if (hls.length && (!st.cur || (st.cur !== 'eraser' && !hlOf(st.cur)))) st.cur = hls[0].id; keep(); refresh(); return; }
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            WANT4.forEach(function (w) {
                if (hls.some(function (h) { return h.name === w[1]; })) return;
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0] || all.filter(function (y) { return (y.open + 'text' + y.close) === w[0].replace('C', 'TU'); })[0];
                if (!x) return;
                var s = { syn: x.open + 'text' + x.close, tag: x.tag, cls: x.cls, pre: x.open, post: x.close };
                hls.push({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(s), s: s });
            });
            st.seed4 = true;
        } catch (e) { }
        seed6(); seed7();
        if (hls.length && (!st.cur || (st.cur !== 'eraser' && !hlOf(st.cur)))) st.cur = hls[0].id; keep(); refresh();
    }
    // one highlighter for each tool made for the newer chip families; added once, and never again if you delete them
    var WANT6 = [['#!C!text!', 'Tide', 'za'], ['#~C~text~', 'Well', 'zb'], ['#|C|text|', 'Glint', 'zc'], ['#=C=text=', 'Backlit', 'zd'], ['#<C<text<', 'Ring', 'ze'], ['#_C_text_', 'Obsidian', 'zf'], ['#$C$text$', 'Prism', 'zg']];
    function seed6() {
        if (st.seed6 || !window.kdDoc || !window.kdDoc.styleCategories) return;
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            WANT6.forEach(function (w) {
                if (hls.some(function (h) { return h.name === w[1]; })) return;
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0];
                if (!x) return;
                var sy = { syn: w[0], tag: x.tag, cls: x.cls, pre: x.open, post: x.close };
                hls.push({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(sy), s: sy });
            });
            st.seed6 = true;
        } catch (e) { }
    }
    // Gel Pop (the clear bubble chip) joins everyone's pens once
    var WANT7 = [['#(;C(;text(;', 'Pop', 'zh']];
    function seed7() {
        if (st.seed7 || !window.kdDoc || !window.kdDoc.styleCategories) return;
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            WANT7.forEach(function (w) {
                if (hls.some(function (h) { return h.name === w[1]; })) return;
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0]; if (!x) return;
                var sy = { syn: w[0], tag: x.tag, cls: x.cls, pre: x.open, post: x.close };
                hls.unshift({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(sy), s: sy });
            });
            st.seed7 = true;
        } catch (e) { }
    }
    // a few starting highlighters, built from real Keydown styles (looked up by their syntax)
    function seed() {
        if (starting || (st.seed3 && st.seed4 && st.seed5 && st.seed6 && st.seed7) || !window.kdDoc || !window.kdDoc.styleCategories) return;
        starting = true;
        if (st.seed3) { seed4(); starting = false; return; }
        var want = [['#C#text#', 'Gel Bubbles', 'ch'], ['#+C+text+', 'Gel Drops', 'kp'], ['#:C:text:', 'Gel Splits', 'gs'], ['!!#C#text#', 'Cyan bang', 'nn'], ['#PK#text#', 'Pink bubble', 'cr'], ['#G#text#', 'Green bubble', 'wc'], ['#B#text#', 'Blue bubble', 'gl']];
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            var fresh = [];
            want.forEach(function (w) {
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0];
                if (!x) return;
                var have = hls.filter(function (h) { return h.s && h.s.syn === w[0] && h.tool === w[2]; })[0];
                if (have) { have.name = w[1]; return; }
                var s = { syn: w[0], tag: x.tag, cls: x.cls, pre: x.open, post: x.close };
                fresh.push({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(s), s: s });
            });
            // the three highlighters from the reference drawing (Gel Bubbles, Gel Drops, Gel Splits) go first
            var OLD = ['Cyan chip', 'Cyan colon', 'Pink chip', 'Green chip', 'Blue chip'];
            hls = hls.filter(function (h) { return OLD.indexOf(h.name) < 0; });
            hls = fresh.concat(hls.filter(function (h) { return !fresh.some(function (f) { return f.s.syn === h.s.syn && f.name === h.name; }); }));
            var FIRST = ['Gel Bubbles', 'Gel Drops', 'Gel Splits'];
            hls.sort(function (x, y) { var i = FIRST.indexOf(x.name), j = FIRST.indexOf(y.name); return (i < 0 ? 9 : i) - (j < 0 ? 9 : j); });
            st.seed3 = true;
            seed4();
            hls.forEach(function (h) { if (['Gel Bubbles', 'Gel Drops', 'Gel Splits', 'Cyan bang', 'Pink bubble', 'Green bubble', 'Blue bubble'].indexOf(h.name) >= 0) h.tint = autoTint(h.s); });
        } catch (e) { }
        starting = false;
        if (hls.length && (!st.cur || (st.cur !== 'eraser' && !hlOf(st.cur)))) st.cur = hls[0].id; keep(); refresh();
    }

    /* ---------- the "ready to mark" look while you select ---------- */
    var prep = el('div', 'wu-prep'); prep.setAttribute('aria-hidden', 'true'); document.body.appendChild(prep);
    var prepRaf = 0;
    function lineRects(range) {
        var rs = [].slice.call(range.getClientRects()).filter(function (r) { return r.width > 1.5 && r.height > 4; }).sort(function (a, b) { return a.top - b.top || a.left - b.left; });
        var lines = [];
        rs.forEach(function (r) {
            var cy = r.top + r.height / 2, L = null;
            for (var i = 0; i < lines.length; i++) { if (Math.abs((lines[i].top + lines[i].bottom) / 2 - cy) < Math.min(lines[i].bottom - lines[i].top, r.height) * 0.6) { L = lines[i]; break; } }
            if (L) { L.left = Math.min(L.left, r.left); L.right = Math.max(L.right, r.right); L.top = Math.min(L.top, r.top); L.bottom = Math.max(L.bottom, r.bottom); } else lines.push({ left: r.left, right: r.right, top: r.top, bottom: r.bottom });
        });
        return lines;
    }
    function selRange() { var s = window.getSelection(); if (!s || !s.rangeCount || s.isCollapsed || !ed.contains(s.anchorNode) || !ed.contains(s.focusNode)) return null; return s.getRangeAt(0); }
    function drawPrep() {
        prepRaf = 0; prep.textContent = '';
        if (!st.on) return;
        var r = selRange(); if (!r) return;
        var tn = tintNow(), c = [tn, edgeOf(tn)];
        lineRects(r).forEach(function (l, i) {
            var b = el('i', 'wu-prep-bar'); b.style.cssText = 'left:' + (l.left - 2) + 'px;top:' + (l.top - 1) + 'px;width:' + (l.right - l.left + 4) + 'px;height:' + (l.bottom - l.top + 2) + 'px;--c:' + c[1] + ';--e:' + c[2] + ';animation-delay:' + (i * 40) + 'ms';
            prep.appendChild(b);
        });
    }
    var drawSoon = function () { if (!prepRaf) prepRaf = requestAnimationFrame(drawPrep); };
    document.addEventListener('selectionchange', function () { if (st.on) drawSoon(); });
    window.addEventListener('scroll', function () { if (st.on) drawSoon(); }, true);
    window.addEventListener('resize', function () { if (st.on) drawSoon(); });

    /* ---------- applying a Keydown style to the selection ---------- */
    var banned = function (n) { var e = n.nodeType === 1 ? n : n.parentNode; if (!e || !e.closest) return true; if (e.closest('.wo-toc, .wo-footnotes, .wo-fn-ref, .wo-merge')) return true; var ce = e.closest('[contenteditable]'); return !!ce && ce !== ed && ce.getAttribute('contenteditable') === 'false'; };
    function textNodesIn(range) {
        var out = [], root = range.commonAncestorContainer.nodeType === 1 ? range.commonAncestorContainer : range.commonAncestorContainer.parentNode;
        var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { return range.intersectsNode(n) && n.nodeValue.trim() && !banned(n) ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_REJECT; } });
        var n; while ((n = w.nextNode())) out.push(n);
        return out;
    }
    var hasStyle = function (e) { if (!e || e === ed || e.nodeType !== 1 || !e.classList) return false; return hls.some(function (h) { return h.s.cls && h.s.cls.split(/\s+/).every(function (c) { return e.classList.contains(c); }); }); };
    // style elements (one per text piece, so a selection over several lines or paragraphs works)
    function styleRange(range, s) {
        var made = [];
        textNodesIn(range).forEach(function (n) {
            var node = n, start = 0, end = n.nodeValue.length;
            if (n === range.startContainer) start = range.startOffset;
            if (n === range.endContainer) end = range.endOffset;
            if (end <= start) return;
            if (end < node.nodeValue.length) node.splitText(end);
            if (start > 0) node = node.splitText(start);
            var p = node.parentNode, old = hasStyle(p) && p.textContent === node.nodeValue ? p : null;
            var e = document.createElement(s.tag || 'span'); if (s.cls) e.className = s.cls; e.setAttribute('spellcheck', 'false');
            if (old) { old.parentNode.insertBefore(e, old); e.appendChild(node); old.remove(); } else { p.insertBefore(e, node); e.appendChild(node); }
            made.push(e);
        });
        return made;
    }
    // A style picked from a syntax entry (like the core "Chip" #C#text#) has no element recorded: draw it once with the Keydown engine and read the element it makes
    function resolveStyle(st) {
        if (st.tag && st.cls) return true;
        try {
            var w = document.createElement('div'); w.innerHTML = window.kdDoc.inlineHtml(st.pre + 'W' + st.post);
            var e = w.firstElementChild;
            if (e && w.childNodes.length === 1 && e.textContent === 'W' && e.className && !e.querySelector('*')) { st.tag = e.tagName.toLowerCase(); st.cls = e.className; return true; }
        } catch (x) { }
        return false;
    }
    // The engine draws the style once around a marker word; every piece of text then gets a copy of that drawing with the piece put in the marker's place, so the
    // words are never read as Keydown and styles made of several elements (Poolside, Unique Styles, notched chips...) work too.
    var MARK = 'WuMarkQz';
    function templateOf(st) {
        try {
            var box = document.createElement('div'); box.innerHTML = window.kdDoc.inlineHtml(st.pre + MARK + st.post);
            var w = document.createTreeWalker(box, NodeFilter.SHOW_TEXT), hit = null, n;
            while ((n = w.nextNode())) { if (n.nodeValue.indexOf(MARK) >= 0) { hit = n; break; } }
            return hit ? box : null;
        } catch (x) { return null; }
    }
    function styleViaEngine(range, st) {
        var made = [], tpl = templateOf(st);
        if (!tpl) return made;
        textNodesIn(range).forEach(function (n) {
            var node = n, start = 0, end = n.nodeValue.length;
            if (n === range.startContainer) start = range.startOffset;
            if (n === range.endContainer) end = range.endOffset;
            if (end <= start) return;
            if (end < node.nodeValue.length) node.splitText(end);
            if (start > 0) node = node.splitText(start);
            var piece = node.nodeValue, box = tpl.cloneNode(true), w = document.createTreeWalker(box, NodeFilter.SHOW_TEXT), hit = null, t;
            while ((t = w.nextNode())) { if (t.nodeValue.indexOf(MARK) >= 0) { hit = t; break; } }
            if (!hit) return;
            hit.nodeValue = hit.nodeValue.replace(MARK, piece);
            [].slice.call(box.childNodes).forEach(function (k) { node.parentNode.insertBefore(k, node); if (k.nodeType === 1) { k.setAttribute('spellcheck', 'false'); made.push(k); } });
            node.remove();
        });
        return made;
    }
    function unstyle(range) {
        var out = [];
        [].slice.call(ed.querySelectorAll('[class]')).forEach(function (m) { if (hasStyle(m) && range.intersectsNode(m)) out.push(m); });
        return out;
    }
    function unwrap(m) { var p = m.parentNode; if (!p) return; while (m.firstChild) p.insertBefore(m.firstChild, m); m.remove(); p.normalize(); }

    /* ---------- the tool and its animation ---------- */
    var TILT = 28;
    function makeTool(u, tint) {
        var t = el('div', 'wu-tool wu-t-' + u[0]);
        t.innerHTML = art(u[0], tint, 96) + '<i class="wu-tip"></i>' + (u[0] === 'gf' ? '<i class="wu-beam"></i>' : '');
        document.body.appendChild(t); return t;
    }
    function tipPos(t) { var r = t.querySelector('.wu-tip').getBoundingClientRect(); return [r.left, r.top]; }
    function pose(x, y, rot, sc) { return 'translate(' + x.toFixed(1) + 'px,' + y.toFixed(1) + 'px) rotate(' + (rot == null ? TILT : rot) + 'deg) scale(' + (sc || 1) + ')'; }
    function path(kind, l, dur, u) {
        var h = l.bottom - l.top, cy = l.top + h * (u[0] === 'ch' || u[0] === 'fm' || u[0] === 'tp' ? 0.62 : u[0] === 'er' ? 0.55 : 0.78), x0 = l.left - 8, x1 = l.right + 4, w = x1 - x0, k = [], i, n;
        if (kind === 'sweep') { n = 6; for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + Math.sin(i * 1.7) * 1.6, TILT + Math.sin(i) * 2), offset: i / n }); }
        else if (kind === 'brush') { n = Math.max(6, Math.round(w / 26)); for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + Math.sin(i * 0.9) * 3.5, TILT + Math.sin(i * 0.9) * 9), offset: i / n }); }
        else if (kind === 'zig') { n = Math.max(6, Math.round(w / 14)); var a = Math.min(h * 0.34, 6); for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + (i % 2 ? -a : a), TILT + (i % 2 ? -4 : 4)), offset: i / n }); }
        else if (kind === 'lasso') { n = 28; var rx = w / 2 + 12, ry = h / 2 + 11, mx = (l.left + l.right) / 2, my = l.top + h / 2; for (i = 0; i <= n; i++) { var ang = Math.PI * 1.1 + (Math.PI * 2.3) * i / n; k.push({ transform: pose(mx + rx * Math.cos(ang), my + ry * Math.sin(ang), TILT + 18 * Math.sin(ang)), offset: i / n }); } }
        return k;
    }
    var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
    function spawn(kind, x, y, c) {
        var p = el('i', 'wu-p wu-p-' + kind);
        var dx = (Math.random() - 0.5) * (kind === 'mist' ? 60 : 26), dy;
        p.style.cssText = 'left:' + x + 'px;top:' + y + 'px;--c:' + c[1] + ';--dx:' + dx + 'px;';
        if (kind === 'drip') { dy = 24 + Math.random() * 22; p.style.setProperty('--dx', (Math.random() - 0.5) * 6 + 'px'); } else if (kind === 'spark' || kind === 'ring') dy = -16 - Math.random() * 16; else if (kind === 'mist') dy = 14 + Math.random() * 30; else dy = 10 + Math.random() * 18;
        p.style.setProperty('--dy', dy + 'px'); document.body.appendChild(p);
        setTimeout(function () { p.remove(); }, 900);
    }
    var playing = 0;
    function perform(lines, marks, u, erasing, tint) {
        var c = [tint, edgeOf(tint)], sp = st.speed || 1;
        if (!lines.length) return Promise.resolve();
        var anim = st.anim && !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        if (!anim) { marks.forEach(function (m) { m.classList.add('wu-settle'); }); return Promise.resolve(); }
        var tool = makeTool(u, tint), t = 0, plan = [];
        var keysFor = function (l, dur) {
            if (u[2] === 'stamp') { var cx = (l.left + l.right) / 2, cy = (l.top + l.bottom) / 2 + 6; return [{ transform: pose(cx, cy - 90, -6, 1.15), offset: 0 }, { transform: pose(cx, cy - 90, -6, 1.15), offset: 0.15 }, { transform: pose(cx, cy, 0, 1), offset: 0.5 }, { transform: pose(cx, cy, 0, 0.94), offset: 0.62 }, { transform: pose(cx, cy - 40, -4, 1.08), offset: 1 }]; }
            return path(u[2], l, dur, u);
        };
        // the numbers inside a pose, so the tool can glide from where it is to where it goes next
        var nums = function (tr) { var m = /translate\(([-\d.]+)px,([-\d.]+)px\) rotate\(([-\d.]+)deg\) scale\(([-\d.]+)\)/.exec(tr); return m ? [+m[1], +m[2], +m[3], +m[4]] : [0, 0, TILT, 1]; };
        var endT = null;
        lines.forEach(function (l) {
            var w = l.right - l.left, dur = u[2] === 'stamp' ? 520 / sp : clamp(w / (0.8 * sp), 260 / sp, 1300 / sp);
            plan.push({ l: l, start: t, dur: dur, keys: keysFor(l, dur) }); t += dur + 90 / sp;
        });
        // each mark is uncovered as the tool passes it
        marks.forEach(function (m) {
            var r = m.getClientRects()[0]; if (!r) return;
            var cy = r.top + r.height / 2, best = plan[0];
            plan.forEach(function (p) { if (Math.abs((p.l.top + p.l.bottom) / 2 - cy) < Math.abs((best.l.top + best.l.bottom) / 2 - cy)) best = p; });
            var lw = Math.max(1, best.l.right - best.l.left), fr = clamp((r.left - best.l.left) / lw, 0, 1), fw = clamp(r.width / lw, 0.04, 1);
            if (erasing) { m.style.setProperty('--wu-d', Math.round(best.dur * fw) + 'ms'); m.style.setProperty('--wu-l', Math.round(best.start + best.dur * fr) + 'ms'); m.classList.add('wu-out'); return; }
            m.style.setProperty('--wu-d', Math.round(u[2] === 'stamp' ? 200 : best.dur * fw) + 'ms'); m.style.setProperty('--wu-l', Math.round(u[2] === 'stamp' ? best.start + 250 / sp : best.start + best.dur * fr) + 'ms');
            m.classList.add(u[2] === 'stamp' ? 'wu-pop' : 'wu-rev');
            m.addEventListener('animationend', function f(e) { if (e.target !== m) return; m.removeEventListener('animationend', f); m.classList.remove('wu-rev', 'wu-pop'); m.style.removeProperty('--wu-d'); m.style.removeProperty('--wu-l'); if (!m.getAttribute('style')) m.removeAttribute('style'); m.classList.add('wu-settle'); setTimeout(function () { m.classList.remove('wu-settle'); if (!m.getAttribute('class')) m.removeAttribute('class'); save(); }, 700); });
        });
        tool.style.setProperty('--c', c[1]);
        var i = 0;
        return new Promise(function (done) {
            function next() {
                if (i >= plan.length) { finish(); return; }
                var p = plan[i++], keys = p.keys, first = keys[0].transform;
                var go = function () {
                    if (u[2] === 'stamp') { var cx = (p.l.left + p.l.right) / 2, cy = (p.l.top + p.l.bottom) / 2 + 6; setTimeout(function () { for (var s = 0; s < 8; s++) spawn('splat', cx + (Math.random() - 0.5) * 40, cy, c); }, p.dur * 0.5); }
                    var a = tool.animate(keys, { duration: p.dur, easing: u[2] === 'lasso' ? 'ease-in-out' : 'linear', fill: 'forwards' });
                    endT = keys[keys.length - 1].transform;
                    var iv = u[3] && u[2] !== 'stamp' ? setInterval(function () { var q = tipPos(tool); spawn(u[3], q[0], q[1], c); }, u[3] === 'ring' ? 130 : 45) : 0;
                    a.onfinish = function () { if (iv) clearInterval(iv); setTimeout(next, 30 / sp); };
                };
                if (endT && endT !== first) {   // glide to the next line instead of jumping
                    var A = nums(endT), B = nums(first), d = Math.hypot(B[0] - A[0], B[1] - A[1]);
                    tool.animate([{ transform: endT }, { transform: first }], { duration: clamp(d / 1.4, 140, 380) / sp, easing: 'cubic-bezier(.45,0,.2,1)', fill: 'forwards' }).onfinish = go;
                } else go();
            }
            function finish() {
                var q = nums(endT || plan[plan.length - 1].keys[0].transform);
                tool.animate([{ transform: pose(q[0], q[1], q[2], q[3]), opacity: 1 }, { transform: pose(q[0] + 36, q[1] - 46, TILT + 22), opacity: 0 }], { duration: 320, easing: 'ease-in', fill: 'forwards' }).onfinish = function () { tool.remove(); done(); };
            }
            // the tool arrives from the top corner of the first line
            var f = plan[0].l; endT = plan[0].keys[0].transform; tool.style.opacity = '0';
            tool.animate([{ opacity: 0, transform: pose(f.left - 60, f.top - 70, TILT + 20) }, { opacity: 1, transform: plan[0].keys[0].transform }], { duration: 260 / sp, easing: 'cubic-bezier(.2,.9,.3,1)', fill: 'forwards' }).onfinish = function () { tool.style.opacity = ''; next(); };
        });
    }
    function applyNow(force) {
        if ((!st.on && force !== true) || playing) return;
        var r = selRange(); if (!r) return;
        var erasing = st.cur === 'eraser', h = curHl();
        if (!erasing && !h) { OS && OS.toast && OS.toast('Make a highlighter first with New Highlighter!'); return; }
        var range = r.cloneRange(), u = erasing ? ERASER : toolOf(h.tool), tint = tintNow(), marks, lines = lineRects(range);
        if (erasing) { marks = unstyle(range); if (!marks.length) { OS && OS.toast && OS.toast('No highlighter styles there to erase!'); return; } }
        else {
            if (resolveStyle(h.s)) keep();
            marks = h.s.tag && h.s.cls ? styleRange(range, h.s) : styleViaEngine(range, h.s);
            if (!marks.length) { OS && OS.toast && OS.toast(textNodesIn(range).length ? 'That style could not be put on these words!' : 'Select some words in the page first (not a blank line or a picture)!'); return; }
        }
        window.getSelection().removeAllRanges(); prep.textContent = '';
        var quiet = !st.anim || (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
        if (quiet || !lines.length) { if (erasing) marks.forEach(unwrap); save(); return; }
        playing++;
        perform(lines, marks, u, erasing, tint).then(function () { if (erasing) marks.forEach(unwrap); playing--; save(); });
    }
    document.addEventListener('pointerup', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('#os-ribbon, #tw-tray, #tw-pill, .wu-dock, .wu-dlg, .os-menu, .os-dlg'))) return;
        setTimeout(applyNow, 20);
    });
    // Ctrl+H starts (or stops) highlighting with the utensils. It is caught first (capture phase, on the window, by the physical key too) and the browser's own action
    // (History in Firefox, Chrome and Edge on Windows and Linux, backspace on a Mac) is stopped. Cmd+H (hide the window on a Mac) belongs to the operating system and cannot be taken over by a page.
    window.addEventListener('keydown', function (e) {
        if (!e.ctrlKey || e.metaKey || e.altKey || e.shiftKey || (e.code !== 'KeyH' && e.key !== 'h' && e.key !== 'H')) return;
        if (e.target.closest && e.target.closest('input, select, .wu-dlg')) return;
        e.preventDefault(); e.stopImmediatePropagation(); if (!e.repeat) setOn(!st.on);
    }, true);
    document.addEventListener('keydown', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('.wu-dlg'))) return;
        if (e.key === 'Escape') { setOn(false); return; }
        if ((e.key === 'Enter' || e.key === 'm' || e.key === 'M') && !e.metaKey && !e.ctrlKey && selRange()) { e.preventDefault(); applyNow(); }
    }, true);

    /* ---------- Dark Keydown for the samples ---------- */
    // The samples sit on a dark surface in the dark layouts, so they use Dark Keydown (the dark/*.css sheets, where the see-through fades are white). Those sheets would
    // restyle the whole page, so only the rules of the styles shown here are copied, scoped under .wu-night, into one small style tag.
    var darkRules = null, darkWait = null, darkToks = {}, darkTag = document.createElement('style'); darkTag.id = 'wu-night-style'; document.head.appendChild(darkTag);
    var darkUi = function () { return document.body.classList.contains('nv-dark') || document.body.classList.contains('kd-dark-doc'); };
    var night = function () { return darkUi() ? ' wu-night' : ''; };
    function collectRules(rules, out, wrap) { [].forEach.call(rules, function (r) { if (r.type === 1) out.push({ sel: r.selectorText, css: r.style.cssText, wrap: wrap }); else if ((r.type === 4 || r.type === 12) && r.cssRules) collectRules(r.cssRules, out, (r.type === 4 ? '@media ' : '@supports ') + r.conditionText); }); }
    function splitSel(t) { var out = [], d = 0, cur = ''; for (var i = 0; i < t.length; i++) { var ch = t[i]; if (ch === '(' || ch === '[') d++; else if (ch === ')' || ch === ']') d--; if (ch === ',' && d === 0) { out.push(cur.trim()); cur = ''; } else cur += ch; } if (cur.trim()) out.push(cur.trim()); return out; }
    function renderDark() {
        if (!darkRules) return;
        var toks = Object.keys(darkToks); if (!toks.length) { darkTag.textContent = ''; return; }
        var re = new RegExp('\\.(?:' + toks.map(function (t) { return t.replace(/[^\w-]/g, '\\$&'); }).join('|') + ')(?![\\w-])'), plain = [], media = {};
        darkRules.forEach(function (r) {
            var keep = splitSel(r.sel).filter(function (p) { return re.test(p) && !/^(body|html|:root)/.test(p); }).map(function (p) { return '.wu-night ' + p; });
            if (!keep.length) return;
            var txt = keep.join(',') + '{' + r.css + '}';
            if (r.wrap) (media[r.wrap] = media[r.wrap] || []).push(txt); else plain.push(txt);
        });
        darkTag.textContent = plain.join('\n') + '\n' + Object.keys(media).map(function (k) { return k + '{' + media[k].join('') + '}'; }).join('\n');
    }
    function wantDark(clsList) {
        var add = false;
        clsList.forEach(function (c) { String(c || '').split(/\s+/).forEach(function (t) { if (t && !darkToks[t]) { darkToks[t] = 1; add = true; } }); });
        if (!darkUi()) return;
        if (darkRules) { if (add) renderDark(); return; }
        if (darkWait) return;
        darkWait = true;
        Promise.all(['dark/keydown.css', 'dark/annotate-hl.css', 'dark/poolside-embed.css'].map(function (f) { return fetch(f).then(function (r) { return r.ok ? r.text() : ''; }).catch(function () { return ''; }); })).then(function (texts) {
            var sh = null; try { sh = new CSSStyleSheet(); sh.replaceSync(texts.join('\n')); } catch (e) { sh = null; }
            darkRules = []; if (sh) collectRules(sh.cssRules, darkRules, ''); renderDark();
        });
    }

    /* ---------- the color menu (right-click a highlighter, or press its color dot) ---------- */
    var cmenu = null;
    function closeColorMenu() { if (!cmenu) return; var m = cmenu; cmenu = null; document.removeEventListener('mousedown', m._out, true); document.removeEventListener('keydown', m._esc, true); m.classList.add('out'); setTimeout(function () { m.remove(); }, 140); }
    function openColorMenu(h, x, y) {
        closeColorMenu();
        var cats = []; try { cats = window.kdDoc.styleCategories(); } catch (e) { }
        var cat = cats.filter(function (c) { return c.styles.some(function (t) { return t.cls === h.s.cls; }); })[0];
        if (!cat) { OS && OS.toast && OS.toast('This style has no other colors!'); return; }
        wantDark(cat.styles.map(function (t) { return t.cls; }));
        var m = el('div', 'wu-cmenu'); cmenu = m;
        m.innerHTML = '<div class="wu-cm-h">Color for <b>' + esc(h.name) + '</b><i>' + esc(cat.name) + '</i></div><div class="wu-cm-g"></div>';
        var g = m.querySelector('.wu-cm-g');
        cat.styles.forEach(function (t) {
            var b = el('button', 'wu-cm-i' + (t.cls === h.s.cls ? ' on' : ''), '<span class="wu-cm-s' + night() + '">' + sampleHtml({ tag: t.tag, cls: t.cls }, t.label) + '</span>'); b.type = 'button'; b.title = t.open + 'text' + t.close;
            b.onclick = function () { h.s = { syn: t.open + 'text' + t.close, tag: t.tag, cls: t.cls, pre: t.open, post: t.close }; h.tint = autoTint(h.s); keep(); closeColorMenu(); refresh(); };
            g.appendChild(b);
        });
        document.body.appendChild(m);
        var r = m.getBoundingClientRect(); m.style.left = Math.max(8, Math.min(x, innerWidth - r.width - 8)) + 'px'; m.style.top = Math.max(8, Math.min(y, innerHeight - r.height - 8)) + 'px';
        m._out = function (e) { if (!m.contains(e.target)) closeColorMenu(); }; m._esc = function (e) { if (e.key === 'Escape') { e.stopPropagation(); closeColorMenu(); } };
        document.addEventListener('mousedown', m._out, true); document.addEventListener('keydown', m._esc, true);
    }
    document.addEventListener('contextmenu', function (e) {
        var t = e.target.closest && e.target.closest('[data-hid]'); if (!t) return;
        var h = hlOf(t.getAttribute('data-hid')); if (!h) return;
        e.preventDefault(); openColorMenu(h, e.clientX, e.clientY);
    });

    /* ---------- the highlighter maker ---------- */
    var dlg = null;
    function closeMaker() { if (!dlg) return; var d = dlg; dlg = null; document.removeEventListener('keydown', d._esc, true); d.classList.add('out'); setTimeout(function () { d.remove(); }, 200); }
    function entryToStyle(e) {
        var pre, post;
        if (e.open != null) { pre = e.open; post = e.close || ''; }
        else { var i = e.syn.indexOf('Text'); if (i < 0) i = e.syn.indexOf('text'); if (i < 0) return null; pre = e.syn.slice(0, i); post = e.syn.slice(i + 4); }
        var out = { syn: e.syn, tag: e.cls != null && e.tag ? e.tag : '', cls: e.cls != null && e.tag ? e.cls : '', pre: pre, post: post, sample: e.sample };
        resolveStyle(out);
        return out;
    }
    function openMaker(editId) {
        closeMaker();
        var cur = editId ? hlOf(editId) : null;
        var draft = cur ? JSON.parse(JSON.stringify(cur)) : { id: 'h' + Math.random().toString(36).slice(2, 8), name: '', tool: 'ch', tint: '', s: null };
        var autoOn = !draft.tint || !cur;
        var back = el('div', 'wu-dlg'), box = el('div', 'wu-dlg-box'); back.appendChild(box); document.body.appendChild(back); dlg = back;
        back._esc = function (e) { if (e.key === 'Escape') { e.stopPropagation(); closeMaker(); } };
        document.addEventListener('keydown', back._esc, true);
        back.addEventListener('mousedown', function (e) { if (e.target === back) closeMaker(); });
        box.innerHTML = '<h3>' + (cur ? 'Edit highlighter' : 'New highlighter') + '</h3><p class="wu-sub">A highlighter is a tool plus a Keydown style. Pick a tool, then the style it paints on your words!</p>' +
            '<label class="wu-lab">Name</label><input class="wu-in" id="wu-name" maxlength="30" placeholder="My cyan chip" spellcheck="false">' +
            '<label class="wu-lab">Tool</label><div class="wu-tools"></div>' +
            '<label class="wu-lab">Keydown style <span>(search by name, color or syntax, like #C#text# or #:C:text:)</span></label><input class="wu-in" id="wu-q" placeholder="Search styles..." spellcheck="false" autocomplete="off">' +
            '<div class="wu-res"><p class="wu-sub">Loading every Keydown style...</p></div><div class="wu-pick"></div>' +
            '<label class="wu-lab">Tool color</label><div class="wu-tints"></div>' +
            '<div class="wu-btns"><button type="button" class="wu-b" id="wu-cancel">Cancel</button><button type="button" class="wu-b pri" id="wu-save">Save highlighter</button></div>';
        var nameIn = box.querySelector('#wu-name'), q = box.querySelector('#wu-q'), res = box.querySelector('.wu-res'), pick = box.querySelector('.wu-pick');
        nameIn.value = draft.name;
        var toolsEl = box.querySelector('.wu-tools'), tintsEl = box.querySelector('.wu-tints');
        function paintTools() { toolsEl.innerHTML = ''; U.forEach(function (u) { var b = el('button', 'wu-tc' + (draft.tool === u[0] ? ' on' : ''), '<span>' + art(u[0], draft.tint || '#3b82f6', 60) + '</span><i>' + u[1] + '</i>'); b.type = 'button'; b.onclick = function () { draft.tool = u[0]; paintTools(); }; toolsEl.appendChild(b); }); }
        function paintTints() {
            tintsEl.innerHTML = ''; var a = el('button', 'wu-tt auto' + (autoOn ? ' on' : ''), 'Match style'); a.type = 'button'; a.onclick = function () { autoOn = true; if (draft.s) draft.tint = autoTint(draft.s); paintTints(); paintTools(); }; tintsEl.appendChild(a);
            TINTS.forEach(function (t) { var b = el('button', 'wu-tt' + (!autoOn && draft.tint === t[1] ? ' on' : '')); b.type = 'button'; b.title = t[0]; b.style.background = t[1]; b.onclick = function () { autoOn = false; draft.tint = t[1]; paintTints(); paintTools(); }; tintsEl.appendChild(b); });
        }
        function paintPick() { if (draft.s) wantDark([draft.s.cls]); pick.innerHTML = draft.s ? '<span class="wu-sub">Chosen style:</span> <span class="wu-prev' + night() + '">' + sampleHtml(draft.s, 'Highlighted words') + '</span> <code>' + esc(draft.s.syn) + '</code>' : '<span class="wu-sub">No style chosen yet: click one above!</span>'; }
        var idx = null;
        function paintRes() {
            if (!idx) return;
            var words = q.value.toLowerCase().split(/\s+/).filter(Boolean), out = [];
            for (var i = 0; i < idx.length && out.length < 40; i++) { var e = idx[i]; if (!e.hay || e.src === 'docs' && !e.cls) continue; var ok = true; for (var k = 0; k < words.length; k++) if (e.hay.indexOf(words[k]) < 0) { ok = false; break; } var st0 = ok ? entryToStyle(e) : null; if (st0 && ((st0.tag && st0.cls) || templateOf(st0))) out.push(e); }
            res.innerHTML = '';
            if (!out.length) { res.innerHTML = '<p class="wu-sub">Nothing matches that, try another word!</p>'; return; }
            out.forEach(function (e) {
                var s = entryToStyle(e), b = el('button', 'wu-r' + (draft.s && draft.s.syn === s.syn ? ' on' : ''), '<span class="wu-rp' + night() + '">' + sampleHtml(s, 'Sample') + '</span><b>' + esc(e.name) + '</b><i>' + esc(e.cat || '') + '</i><code>' + esc(s.syn) + '</code>');
                wantDark([s.cls]); b.type = 'button'; b.onclick = function () { draft.s = s; if (autoOn) draft.tint = autoTint(s); if (!nameIn.value.trim()) nameIn.value = e.name; paintRes(); paintPick(); paintTools(); paintTints(); };
                res.appendChild(b);
            });
        }
        q.addEventListener('input', paintRes);
        if (window.kdDoc && window.kdDoc.recallIndex) window.kdDoc.recallIndex(function (list) { idx = list || []; paintRes(); }); else res.innerHTML = '<p class="wu-sub">The style list is not available.</p>';
        box.querySelector('#wu-cancel').onclick = closeMaker;
        box.querySelector('#wu-save').onclick = function () {
            if (!draft.s) { OS && OS.toast && OS.toast('Pick a Keydown style first!'); return; }
            draft.name = (nameIn.value || '').trim().slice(0, 30) || 'My highlighter';
            if (!draft.tint) draft.tint = autoTint(draft.s);
            var i = hls.map(function (h) { return h.id; }).indexOf(draft.id);
            if (i >= 0) { if (hls[i].g && !draft.g) draft.g = hls[i].g; hls[i] = draft; } else { if (st.grp && !draft.g) draft.g = st.grp; hls.push(draft); }
            st.cur = draft.id; keep(); closeMaker(); refresh(); if (!st.on) setOn(true);
        };
        paintTools(); paintTints(); paintPick(); setTimeout(function () { nameIn.focus(); }, 60);
    }
    function removeHl(id) { hls = hls.filter(function (h) { return h.id !== id; }); if (st.cur === id) st.cur = hls[0] ? hls[0].id : ''; keep(); refresh(); }

    /* ---------- mode, cursor and the ribbon pieces ---------- */
    var curStyle = el('style'); curStyle.id = 'wu-cursor'; document.head.appendChild(curStyle);
    function paintMode() {
        var tn = tintNow(), tool = st.cur === 'eraser' ? 'er' : (curHl() || { tool: 'ch' }).tool;
        var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="88" height="60" viewBox="-16 0 96 64"><g transform="rotate(' + TILT + ' 32 60)">' + paint(tool, tn, 'cur', true) + '</g></svg>';
        curStyle.textContent = 'body.wu-on #wysiwyg-canvas{cursor:url("data:image/svg+xml,' + encodeURIComponent(svg) + '") 44 55, crosshair !important}body.wu-on{--wu-c:' + tn + ';--wu-e:' + edgeOf(tn) + '}';
    }
    var pickers = [], dock = null;
    function refresh() { pickers.forEach(function (p) { p(); }); if (st.on) paintMode(); }
    function buildDock() {
        dock = el('div', 'wu-dock'); document.body.appendChild(dock);
        pickers.push(paintDock); paintDock();
    }
    function paintDock() {
        if (!dock) return; dock.innerHTML = '';
        if (st.groups.length) { var gs = el('select', 'wu-dkg'); gs.title = 'Utensil group'; var o0 = el('option', '', 'All'); o0.value = ''; gs.appendChild(o0); st.groups.forEach(function (g) { var o = el('option', '', esc(g.name)); o.value = g.id; gs.appendChild(o); }); gs.value = st.grp || ''; gs.onchange = function () { st.grp = gs.value; keep(); refresh(); }; dock.appendChild(gs); }
        hls.filter(inGroup).forEach(function (h) {
            var b = el('button', 'wu-dk' + (st.cur === h.id ? ' on' : ''), '<span>' + art(h.tool, h.tint, 46) + '</span><em>' + esc(h.name).slice(0, 16) + '</em><u class="wu-dot" style="background:' + h.tint + '"></u>'); b.type = 'button'; b.title = h.name + ': ' + h.s.syn + ' (right-click for colors)'; b.setAttribute('data-hid', h.id); wantDark([h.s.cls]);
            b.onclick = function () { st.cur = h.id; keep(); refresh(); }; dock.appendChild(b);
        });
        var add = el('button', 'wu-dk add', '+<em>New</em>'); add.type = 'button'; add.title = 'Make a new highlighter'; add.onclick = function () { openMaker(); }; dock.appendChild(add);
        var er = el('button', 'wu-dk' + (st.cur === 'eraser' ? ' on' : ''), '<span>' + art('er', '#f4a3b5', 46) + '</span><em>Eraser</em>'); er.type = 'button'; er.title = 'Select highlighted words to take their style away'; er.onclick = function () { st.cur = 'eraser'; keep(); refresh(); }; dock.appendChild(er);
        var done = el('button', 'wu-dk-done', 'Done'); done.type = 'button'; done.onclick = function () { setOn(false); }; dock.appendChild(done);
    }
    function dropDock() { if (!dock) return; var d = dock; dock = null; pickers = pickers.filter(function (p) { return p !== paintDock; }); d.classList.add('out'); setTimeout(function () { d.remove(); }, 220); }
    function setOn(v) {
        seed();
        if (v && !hls.length && !window.kdDoc) { OS && OS.toast && OS.toast('Keydown styles are still loading, try again in a moment!'); return; }
        st.on = !!v; document.body.classList.toggle('wu-on', st.on); prep.textContent = '';
        if (st.on && !dock) buildDock(); else if (!st.on) dropDock();
        if (st.on) { paintMode(); var h = curHl(); if (OS && OS.toast) OS.toast(h ? 'Select words to paint them with ' + h.name + '! Esc stops.' : 'Make a highlighter first!'); }
        refresh(); if (OS && OS.sync) OS.sync();
    }
    function buildPicker(c) {
        c.classList.add('wu-desk-row'); seed();
        var bar = el('div', 'wu-groups'); c.appendChild(bar);
        var row = el('div', 'wu-cards'); c.appendChild(row);
        var FOLDER = '<svg viewBox="0 0 24 24" width="14" height="14" aria-hidden="true"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg>';
        var newId = function () { return 'g' + Math.random().toString(36).slice(2, 7); };
        function newGroup(then) { var n = (prompt('Name of the new group:') || '').trim().slice(0, 24); if (!n) return null; var g = { id: newId(), name: n }; st.groups.push(g); keep(); if (then) then(g); return g; }
        function paintBar() {
            bar.innerHTML = '';
            var chip = function (label, id, count) { var b = el('button', 'wu-gchip' + ((st.grp || '') === id ? ' on' : ''), esc(label) + (count != null ? ' <i>' + count + '</i>' : '')); b.type = 'button'; b.onclick = function () { st.grp = id; keep(); refresh(); }; return b; };
            bar.appendChild(chip('All', '', hls.length));
            st.groups.forEach(function (g) { var b = chip(g.name, g.id, hls.filter(function (h) { return h.g === g.id; }).length); b.title = 'Right-click or double-click to rename or delete this group'; b.oncontextmenu = b.ondblclick = function (e) { e.preventDefault(); groupMenu(g, e.clientX, e.clientY); }; bar.appendChild(b); });
            var add = el('button', 'wu-gchip wu-gadd', '+ Group'); add.type = 'button'; add.title = 'Make a group of utensils'; add.onclick = function () { newGroup(function (g) { st.grp = g.id; keep(); refresh(); }); }; bar.appendChild(add);
        }
        var gmenu = null;
        function closeGm() { if (gmenu) { gmenu.remove(); gmenu = null; document.removeEventListener('mousedown', gmOut, true); } }
        function gmOut(e) { if (gmenu && !gmenu.contains(e.target)) closeGm(); }
        function popMenu(x, y, items) {
            closeGm(); var m = el('div', 'wu-gm'); gmenu = m;
            items.forEach(function (it) { if (it === '-') { m.appendChild(el('div', 'wu-gsep')); return; } var b = el('button', it.on ? 'on' : '', esc(it.label)); b.type = 'button'; b.onclick = function () { closeGm(); it.fn(); }; m.appendChild(b); });
            document.body.appendChild(m); var r = m.getBoundingClientRect(); m.style.left = Math.max(6, Math.min(x, innerWidth - r.width - 6)) + 'px'; m.style.top = Math.max(6, Math.min(y, innerHeight - r.height - 6)) + 'px';
            document.addEventListener('mousedown', gmOut, true);
        }
        function groupMenu(g, x, y) {
            popMenu(x, y, [{ label: 'Rename group...', fn: function () { var n = (prompt('New name for the group:', g.name) || '').trim().slice(0, 24); if (n) { g.name = n; keep(); refresh(); } } },
                { label: 'Delete group (keeps the utensils)', fn: function () { if (!confirm('Delete the group "' + g.name + '"? Its utensils stay, they just have no group.')) return; st.groups = st.groups.filter(function (q) { return q.id !== g.id; }); hls.forEach(function (h) { if (h.g === g.id) delete h.g; }); if (st.grp === g.id) st.grp = ''; keep(); refresh(); } }]);
        }
        function moveMenu(h, x, y) {
            var items = [{ label: 'No group', on: !h.g, fn: function () { delete h.g; keep(); refresh(); } }];
            st.groups.forEach(function (g) { items.push({ label: g.name, on: h.g === g.id, fn: function () { h.g = g.id; keep(); refresh(); } }); });
            items.push('-'); items.push({ label: 'New group...', fn: function () { newGroup(function (g) { h.g = g.id; keep(); refresh(); }); } });
            popMenu(x, y, items);
        }
        function paint() {
            paintBar(); row.innerHTML = '';
            hls.filter(inGroup).forEach(function (h) {
                var b = el('div', 'wu-card' + (st.cur === h.id ? ' on' : '')); b.setAttribute('role', 'button'); b.tabIndex = 0; b.title = h.name + ' (' + h.s.syn + ')';
                b.innerHTML = '<span class="wu-art">' + art(h.tool, h.tint, 68) + '</span><b>' + esc(h.name) + '</b><span class="wu-sam' + night() + '">' + sampleHtml(h.s, 'Sample') + '</span><u class="wu-col" title="Colors (or right-click)" style="background:' + h.tint + '"></u><u class="wu-grp" title="' + (h.g ? 'Group: ' + esc(groupName(h.g)) + ' (click to move)' : 'Move to a group') + '">' + FOLDER + '</u><u class="wu-edit" title="Edit">&#9998;</u><u class="wu-del" title="Delete">&times;</u>'; b.setAttribute('data-hid', h.id); wantDark([h.s.cls]);
                b.addEventListener('click', function (e) {
                    if (e.target.closest('.wu-col')) { var q = e.target.getBoundingClientRect(); openColorMenu(h, q.left, q.bottom + 4); return; }
                    if (e.target.closest('.wu-grp')) { var q2 = e.target.closest('.wu-grp').getBoundingClientRect(); moveMenu(h, q2.left, q2.bottom + 4); return; }
                    if (e.target.closest('.wu-del')) { if (confirm('Delete the highlighter "' + h.name + '"?')) removeHl(h.id); return; }
                    if (e.target.closest('.wu-edit')) { openMaker(h.id); return; }
                    st.cur = h.id; keep(); refresh(); if (!st.on) setOn(true);
                    b.classList.remove('hi'); void b.offsetWidth; b.classList.add('hi');
                });
                row.appendChild(b);
            });
            var er = el('button', 'wu-card' + (st.cur === 'eraser' ? ' on' : ''), '<span class="wu-art">' + art('er', '#f4a3b5', 68) + '</span><b>Eraser</b><span class="wu-sam">takes styles off</span>'); er.type = 'button';
            er.onclick = function () { st.cur = 'eraser'; keep(); refresh(); if (!st.on) setOn(true); }; row.appendChild(er);
            if (!hls.length) row.insertBefore(el('p', 'wu-empty', 'No highlighters yet. Press New Highlighter to make one!'), row.firstChild); else if (!hls.filter(inGroup).length) row.insertBefore(el('p', 'wu-empty', 'This group is empty. Use the folder button on a utensil to put it here!'), row.firstChild);
        }
        pickers.push(paint); paint();
    }
    function buildMotion(c) {
        var w = el('div', 'wu-motion');
        var seg = el('div', 'wu-seg'); [['Slow', 0.6], ['Normal', 1], ['Fast', 1.8]].forEach(function (s) { var b = el('button', '', s[0]); b.type = 'button'; b.addEventListener('click', function () { st.speed = s[1]; keep(); refresh(); }); seg.appendChild(b); });
        var lab = el('label', 'wu-chk', '<input type="checkbox"><span>Animated tools</span>'); var cb = lab.querySelector('input'); cb.checked = !!st.anim; cb.addEventListener('change', function () { st.anim = cb.checked; keep(); });
        w.append(seg, lab); c.appendChild(w);
        pickers.push(function () { [].forEach.call(seg.children, function (b, i) { b.classList.toggle('on', [0.6, 1, 1.8][i] === st.speed); }); cb.checked = !!st.anim; });
    }
    // (realistic mode's Supply Room hands out new pens through add, and ready() makes sure the starting pens exist)
    var addPen = function (name, tool, syn) {
        var have = hls.filter(function (h) { return h.name === name; })[0]; if (have) return have.id;
        var all = []; try { window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); }); } catch (e) { return null; }
        var x = all.filter(function (y) { return (y.open + 'text' + y.close) === syn; })[0]; if (!x) return null;
        var sy = { syn: syn, tag: x.tag, cls: x.cls, pre: x.open, post: x.close };
        var h = { id: 'h' + Math.random().toString(36).slice(2, 8), name: name, tool: tool, tint: autoTint(sy), s: sy }; hls.push(h); keep(); refresh(); return h.id;
    };
    var dropPen = function (id) { hls = hls.filter(function (h) { return h.id !== id; }); if (st.cur === id) st.cur = hls[0] ? hls[0].id : ''; keep(); refresh(); };
    window.WriteoutUtensils = { add: addPen, remove: dropPen, ready: function () { try { seed(); } catch (e) { } }, syntaxes: function () { var out = []; try { window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { out.push(x.open + 'text' + x.close); }); }); } catch (e) { } return out; }, applyWith: function (id) { var prev = st.cur; st.cur = id; try { applyNow(true); } finally { st.cur = prev; } }, tryStyle: function (st, range) { resolveStyle(st); var m = st.tag && st.cls ? styleRange(range, st) : styleViaEngine(range, st); return m.length; }, art: art, tools: function () { return U.map(function (u) { return u[0]; }); }, toggle: function () { setOn(!st.on); }, on: function () { return st.on; }, make: function () { openMaker(); }, buildPicker: buildPicker, buildMotion: buildMotion, state: st, list: function () { return hls.slice(); }, apply: applyNow };
})();
