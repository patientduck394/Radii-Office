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
        ['ch', 'Chisel marker', 'sweep', ''], ['fm', 'Fat marker', 'sweep', ''], ['ft', 'Felt tip', 'zig', ''], ['pc', 'Pencil', 'zig', 'dust'], ['cr', 'Crayon', 'zig', 'crumb'],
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
    var SL = '#59647a', SLD = '#2d3445', MET = '#c3c9d6', WOOD = '#9a6a3c';
    var ART = {
        ch: function (c, K) { return '<defs>' + cyl('a' + K, SL) + cyl('b' + K, c) + cyl('m' + K, MET) + '</defs><rect x="23" y="5" width="18" height="35" rx="5.5" fill="url(#a' + K + ')"/><rect x="23" y="5" width="18" height="11" rx="5.5" fill="url(#b' + K + ')"/><rect x="23" y="14" width="18" height="2" fill="' + dk(c, 0.45) + '" opacity=".6"/><rect x="26" y="20" width="12" height="10" rx="1.6" fill="#fff" opacity=".9"/><path d="M28 23.5h8M28 26.5h5.5" stroke="' + SL + '" stroke-width="1.1" stroke-linecap="round"/><circle cx="35" cy="26.6" r="1.2" fill="' + c + '"/><rect x="23" y="34" width="18" height="3" fill="' + SLD + '"/><rect x="25" y="37" width="14" height="4" fill="url(#m' + K + ')"/><path d="M26 41h12l-1.8 9L32 60l-4.2-10z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.35) + '" stroke-width=".9"/><path d="M28.4 43h2.8l-1 12z" fill="#fff" opacity=".45"/>' + glint(26, 7, 2.4, 26); },
        fm: function (c, K) { return '<defs>' + cyl('a' + K, SL) + cyl('b' + K, c) + '</defs><rect x="18" y="4" width="28" height="33" rx="8" fill="url(#a' + K + ')"/><rect x="18" y="4" width="28" height="12" rx="8" fill="url(#b' + K + ')"/><path d="M18 16h28" stroke="' + dk(c, 0.5) + '" stroke-width="1.6"/><rect x="22" y="21" width="20" height="11" rx="2" fill="#fff" opacity=".9"/><path d="M25 25h14M25 28.5h9" stroke="' + SL + '" stroke-width="1.3" stroke-linecap="round"/><path d="M22 37h20c-.5 8-4 14-10 23-6-9-9.5-15-10-23z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.35) + '" stroke-width="1"/><ellipse cx="28" cy="46" rx="2" ry="6" fill="#fff" opacity=".4"/>' + glint(22, 7, 3, 25); },
        ft: function (c, K) { return '<defs>' + cyl('a' + K, '#3d4558') + cyl('b' + K, c) + cyl('m' + K, MET) + '</defs><rect x="27.5" y="3" width="9" height="41" rx="4" fill="url(#a' + K + ')"/><rect x="27.5" y="3" width="9" height="11" rx="4" fill="url(#b' + K + ')"/><rect x="36" y="6" width="2.4" height="15" rx="1.2" fill="' + MET + '"/><path d="M27.5 28h9M27.5 30.6h9M27.5 33.2h9M27.5 35.8h9" stroke="#1e2431" stroke-width=".9" opacity=".6"/><path d="M28.4 44h7.2l-1.2 6h-4.8z" fill="url(#m' + K + ')"/><path d="M29.6 50h4.8L32 60z" fill="' + dk(c, 0.15) + '" stroke="' + dk(c, 0.4) + '" stroke-width=".8"/>' + glint(29.4, 5, 1.8, 36); },
        pc: function (c, K) { return '<defs>' + vert('w' + K, '#f1d3a6', '#d7ae7a') + cyl('m' + K, '#b7bdc9') + '</defs><rect x="26" y="1.5" width="12" height="6.5" rx="2.2" fill="#f2a1b4"/><rect x="26" y="1.5" width="12" height="2.6" rx="1.3" fill="#fff" opacity=".35"/><rect x="25.6" y="7.6" width="12.8" height="6" fill="url(#m' + K + ')"/><path d="M25.6 9.4h12.8M25.6 11.6h12.8" stroke="#6f7686" stroke-width=".7" opacity=".7"/><rect x="26" y="13.6" width="4.4" height="31" fill="#f6cf4d"/><rect x="30.4" y="13.6" width="3.6" height="31" fill="#f0bf2c"/><rect x="34" y="13.6" width="4" height="31" fill="#d49c17"/><path d="M30.2 20v14" stroke="#7a5600" stroke-width="1.6" stroke-linecap="round" opacity=".55"/><path d="M26 44.6l6-8 6 8c-1.6 5-3.6 8-6 9-2.4-1-4.4-4-6-9z" fill="url(#w' + K + ')"/><path d="M29.6 53.4c.8 3.4 1.6 5 2.4 6.6.8-1.6 1.6-3.2 2.4-6.6-1.4.8-3.4.8-4.8 0z" fill="' + c + '" stroke="' + dk(c, 0.4) + '" stroke-width=".7"/>'; },
        cr: function (c, K) { return '<defs>' + cyl('b' + K, c) + '</defs><rect x="25" y="6" width="14" height="48" rx="1.6" fill="url(#b' + K + ')"/><rect x="25" y="12" width="14" height="30" fill="' + dk(c, 0.3) + '"/><rect x="25" y="12" width="14" height="30" fill="url(#b' + K + ')" opacity=".35"/><path d="M25 12h14M25 42h14" stroke="#fff" stroke-width="1.6" opacity=".85"/><rect x="27.5" y="18" width="9" height="18" rx="1" fill="#fff" opacity=".88"/><path d="M29 22h6M29 25.5h6M29 29h4" stroke="' + dk(c, 0.2) + '" stroke-width="1.1" stroke-linecap="round"/><path d="M25 6l3-2.2 4 2 4-2 3 2.2z" fill="' + lt(c, 0.25) + '"/><path d="M25 54h14l-2.4 6h-9.2z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.35) + '" stroke-width=".8"/>' + glint(27, 8, 2, 44); },
        cl: function (c, K) { return '<defs>' + cyl('w' + K, '#f4f2ea') + '</defs><path d="M26.6 6.5l2.2-1.6 2.6 1.2 2.4-1.2 2.4 1.5.4 49.6-3.2 3.6-3.6-.6-3.4 1.8-1.4-3.2z" fill="url(#w' + K + ')" stroke="#d7d3c4" stroke-width=".8"/><rect x="26.8" y="8" width="10.4" height="9" fill="' + c + '" opacity=".85"/><path d="M26.8 17h10.4" stroke="' + dk(c, 0.3) + '" stroke-width="1"/><circle cx="30" cy="26" r=".8" fill="#cfcab8"/><circle cx="34" cy="33" r=".7" fill="#cfcab8"/><circle cx="31" cy="42" r=".9" fill="#cfcab8"/><circle cx="33.5" cy="49" r=".7" fill="#cfcab8"/><path d="M29 59c-3 .6-5-1-6.6-.2M35 59c3 .6 5-.8 6.6 0" stroke="' + c + '" stroke-width="1.4" stroke-linecap="round" opacity=".7" fill="none"/>' + glint(28.6, 10, 1.8, 40); },
        wc: function (c, K) { return '<defs>' + cyl('h' + K, WOOD) + cyl('m' + K, MET) + '<radialGradient id="p' + K + '" cx=".4" cy=".3"><stop offset="0" stop-color="' + lt(c, 0.5) + '"/><stop offset="1" stop-color="' + c + '"/></radialGradient></defs><path d="M30 2h4l.8 30h-5.6z" fill="url(#h' + K + ')"/><rect x="28.6" y="31" width="6.8" height="2.6" fill="#2d3445"/><rect x="27.6" y="33.4" width="8.8" height="13" rx="1.6" fill="url(#m' + K + ')"/><path d="M27.6 37h8.8M27.6 40h8.8M27.6 43h8.8" stroke="#7d8496" stroke-width=".7"/><path d="M27.2 46.4h9.6c.4 6-2 10.6-4.8 13.6-2.8-3-5.2-7.6-4.8-13.6z" fill="url(#p' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".8"/><path d="M30 48c-.4 4 .4 7 2 9" stroke="#fff" stroke-width="1.2" opacity=".5" stroke-linecap="round" fill="none"/>' + glint(30.6, 4, 1.4, 24); },
        dr: function (c, K) { return '<defs>' + cyl('h' + K, WOOD) + cyl('m' + K, MET) + '</defs><path d="M29.6 2h4.8l.6 28h-6z" fill="url(#h' + K + ')"/><rect x="21" y="29" width="22" height="3" fill="#2d3445"/><rect x="21" y="31.6" width="22" height="12" rx="1.4" fill="url(#m' + K + ')"/><path d="M21 35.4h22M21 39.4h22" stroke="#7d8496" stroke-width=".8"/><path d="M21 43.6h22l-.6 8-1.4 1.2-1.6 5.4-2 1.8-1.6-2-1.6 2.2-1.4-2-1.8 2-1.6-2-2 1.8-1.4-4.6-1.8-1.2z" fill="' + c + '" stroke="' + dk(c, 0.4) + '" stroke-width=".8"/><path d="M25.4 45v13M29 45v14M33 45v15M37 45v13" stroke="' + dk(c, 0.45) + '" stroke-width=".8" opacity=".6"/>' + glint(31.4, 3, 1.4, 22); },
        nn: function (c, K) { return '<defs><linearGradient id="g' + K + '" x1="0" x2="1"><stop offset="0" stop-color="' + c + '" stop-opacity=".55"/><stop offset=".5" stop-color="' + lt(c, 0.8) + '"/><stop offset="1" stop-color="' + c + '" stop-opacity=".55"/></linearGradient>' + cyl('m' + K, '#6b7384') + '</defs><rect x="27" y="2" width="10" height="4" rx="1.4" fill="url(#m' + K + ')"/><path d="M32 2V0" stroke="#aeb4c2" stroke-width="1.4"/><rect x="26" y="6" width="12" height="46" rx="6" fill="url(#g' + K + ')" stroke="' + lt(c, 0.5) + '" stroke-width="1.2"/><rect x="30.2" y="8" width="3.6" height="42" rx="1.8" fill="#fff"/><path d="M26 18h12M26 34h12" stroke="' + dk(c, 0.3) + '" stroke-width=".7" opacity=".45"/><rect x="27.6" y="50" width="8.8" height="5" rx="1" fill="url(#m' + K + ')"/><path d="M29.6 55h4.8L32 60z" fill="#3b4252"/>'; },
        gl: function (c, K) { return '<defs>' + cyl('b' + K, c) + '<linearGradient id="t' + K + '" x1="0" x2="1"><stop offset="0" stop-color="#8d96ab" stop-opacity=".9"/><stop offset=".3" stop-color="#e6ebf5" stop-opacity=".95"/><stop offset="1" stop-color="#6e778c" stop-opacity=".9"/></linearGradient><radialGradient id="r' + K + '"><stop offset="0" stop-color="#fff"/><stop offset=".4" stop-color="' + lt(c, 0.5) + '"/><stop offset="1" stop-color="' + c + '" stop-opacity="0"/></radialGradient></defs><rect x="25.5" y="3" width="13" height="42" rx="5.5" fill="url(#t' + K + ')" stroke="#aeb6c8" stroke-width=".8"/><rect x="25.5" y="3" width="13" height="10" rx="5" fill="url(#b' + K + ')"/><rect x="38" y="6" width="2.2" height="16" rx="1.1" fill="' + MET + '"/><path d="M32 17l1.5 3.5 3.5.5-2.6 2.4.7 3.6L32 25l-3.1 2 .7-3.6-2.6-2.4 3.5-.5z" fill="' + c + '" opacity=".95"/><path d="M28.5 45h7l-1.4 6h-4.2z" fill="url(#t' + K + ')"/><circle cx="32" cy="55" r="7" fill="url(#r' + K + ')"/><circle cx="32" cy="58.6" r="2.4" fill="#fff"/>' + glint(28, 5, 1.8, 34); },
        ha: function (c, K) { return '<defs>' + cyl('a' + K, '#434c60') + cyl('b' + K, c) + cyl('m' + K, '#d3d8e3') + '</defs><rect x="27.5" y="2" width="9" height="42" rx="4" fill="url(#a' + K + ')"/><rect x="27.5" y="2" width="9" height="11" rx="4" fill="url(#b' + K + ')"/><rect x="27.5" y="26" width="9" height="3" fill="url(#b' + K + ')"/><path d="M28.6 44h6.8l-1.6 6h-3.6z" fill="url(#m' + K + ')"/><path d="M29.8 50h4.4L32 57z" fill="#3b4252"/><ellipse cx="32" cy="57" rx="13" ry="4" fill="none" stroke="' + c + '" stroke-width="2.6" opacity=".35"/><ellipse cx="32" cy="57" rx="13" ry="4" fill="none" stroke="' + lt(c, 0.5) + '" stroke-width="1.4"/><ellipse cx="32" cy="57" rx="9" ry="2.6" fill="none" stroke="' + c + '" stroke-width="1" opacity=".7"/>' + glint(29.4, 4, 1.8, 36); },
        ls: function (c, K) { return '<defs><linearGradient id="r' + K + '" x1="0" x2="1" y1="0" y2="1"><stop offset="0" stop-color="' + lt(c, 0.5) + '"/><stop offset="1" stop-color="' + dk(c, 0.3) + '"/></linearGradient></defs><ellipse cx="32" cy="22" rx="17" ry="15" fill="none" stroke="' + dk(c, 0.45) + '" stroke-width="6.4"/><ellipse cx="32" cy="22" rx="17" ry="15" fill="none" stroke="url(#r' + K + ')" stroke-width="5"/><ellipse cx="32" cy="22" rx="17" ry="15" fill="none" stroke="' + dk(c, 0.5) + '" stroke-width="5" stroke-dasharray="1.6 3.4" opacity=".55"/><rect x="26" y="34" width="12" height="7" rx="3" fill="#8a5a33" stroke="#5b3a1e" stroke-width=".8"/><path d="M28 36h8M28 39h8" stroke="#5b3a1e" stroke-width=".7" opacity=".7"/><path d="M32 41c-5 6 4 9-.4 14-1 2.4-.4 3.6.4 5" fill="none" stroke="' + dk(c, 0.45) + '" stroke-width="5.4" stroke-linecap="round"/><path d="M32 41c-5 6 4 9-.4 14-1 2.4-.4 3.6.4 5" fill="none" stroke="url(#r' + K + ')" stroke-width="4" stroke-linecap="round"/>'; },
        gf: function (c, K) { return '<defs>' + cyl('a' + K, '#59627a') + cyl('b' + K, c) + '<radialGradient id="l' + K + '" cx=".5" cy=".4"><stop offset="0" stop-color="#fffbe0"/><stop offset="1" stop-color="' + lt(c, 0.3) + '"/></radialGradient><linearGradient id="z' + K + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + lt(c, 0.7) + '" stop-opacity=".7"/><stop offset="1" stop-color="' + c + '" stop-opacity="0"/></linearGradient></defs><rect x="25" y="1.5" width="14" height="6" rx="3" fill="url(#b' + K + ')"/><rect x="25.5" y="7" width="13" height="22" rx="3" fill="url(#a' + K + ')"/><path d="M25.5 12h13M25.5 15h13M25.5 18h13M25.5 21h13M25.5 24h13" stroke="#2f3646" stroke-width=".8" opacity=".6"/><path d="M22 29h20l3.4 15H18.6z" fill="url(#a' + K + ')"/><rect x="18" y="43" width="28" height="3.4" rx="1.2" fill="url(#b' + K + ')"/><ellipse cx="32" cy="46.4" rx="12.4" ry="3" fill="url(#l' + K + ')"/><path d="M19.6 47.6L10 60h44L44.4 47.6z" fill="url(#z' + K + ')"/>' + glint(27, 9, 2, 17); },
        sm: function (c, K) { return '<defs>' + cyl('w' + K, '#a8743e') + cyl('b' + K, c) + '</defs><path d="M32 2c-6 0-9.4 3.4-9.4 7.6 0 3 2 5 4.6 6.2h9.6c2.6-1.2 4.6-3.2 4.6-6.2C41.4 5.4 38 2 32 2z" fill="url(#w' + K + ')"/><path d="M28.4 15.8h7.2l1.2 4.6h-9.6z" fill="url(#w' + K + ')"/><rect x="29" y="20" width="6" height="14" fill="url(#w' + K + ')"/><path d="M29 24h6M29 28h6" stroke="#6b4423" stroke-width=".8" opacity=".6"/><rect x="14" y="33" width="36" height="6" rx="2.6" fill="url(#w' + K + ')"/><rect x="15" y="39" width="34" height="14" rx="2.4" fill="#2f3646"/><rect x="15" y="39" width="34" height="4" fill="#fff" opacity=".14"/><rect x="14" y="52" width="36" height="8" rx="2.6" fill="url(#b' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".9"/><path d="M20 55.4h24M20 58h24" stroke="' + dk(c, 0.5) + '" stroke-width=".8" opacity=".5"/>' + glint(26, 3, 2, 8); },
        tp: function (c, K) { return '<defs>' + cyl('b' + K, c) + '</defs><circle cx="32" cy="26" r="23" fill="url(#b' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width="1.3"/><circle cx="32" cy="26" r="23" fill="none" stroke="#fff" stroke-width="1" stroke-dasharray="1.6 3" opacity=".5"/><circle cx="32" cy="26" r="16" fill="none" stroke="' + dk(c, 0.3) + '" stroke-width="1" opacity=".5"/><circle cx="32" cy="26" r="9.4" fill="#f4f1e6" stroke="#cfc9b6" stroke-width="1.2"/><circle cx="32" cy="26" r="4.2" fill="#8a8574" opacity=".4"/><path d="M16 14l4 3M44 14l-4 3M20 40l3-3M44 38l-3-2" stroke="#fff" stroke-width="2" stroke-linecap="round" opacity=".55"/><path d="M26 46.6h12v8l-1.6 1.4 1.6 1.6-1.6 1.4L36.4 60l-2-1.4-2.4 1.4-2.4-1.4-2 1.4-1.6-1.4 1.6-1.6-1.6-1.4z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".9"/><path d="M29 49v6M32 49v7M35 49v6" stroke="#fff" stroke-width="1" opacity=".5"/>'; },
        sb: function (c, K) { return '<defs>' + cyl('a' + K, '#2f3646') + cyl('m' + K, '#aab1c0') + cyl('b' + K, c) + '</defs><rect x="28.6" y="0" width="6.8" height="5" rx="1.6" fill="url(#b' + K + ')"/><rect x="27" y="4.6" width="10" height="40" rx="4" fill="url(#a' + K + ')"/><rect x="36" y="7" width="3" height="17" rx="1.5" fill="url(#m' + K + ')"/><rect x="27" y="26" width="10" height="3" fill="url(#b' + K + ')"/><path d="M27.6 33h8.8M27.6 35.4h8.8M27.6 37.8h8.8M27.6 40.2h8.8" stroke="#0f131c" stroke-width=".9" opacity=".6"/><path d="M28 44.6h8l-1.4 6.8h-5.2z" fill="url(#m' + K + ')"/><path d="M29.6 51.4h4.8L33.2 57h-2.4z" fill="#7f8798"/><circle cx="32" cy="58.4" r="1.8" fill="' + c + '" stroke="' + dk(c, 0.4) + '" stroke-width=".5"/>' + glint(29.6, 7, 1.8, 35); },
        fp: function (c, K) { return '<defs>' + cyl('a' + K, '#27304a') + cyl('g' + K, '#e6c25a') + cyl('n' + K, '#d7dbe6') + '</defs><rect x="26.4" y="2" width="11.2" height="36" rx="5" fill="url(#a' + K + ')"/><rect x="36" y="5" width="2.4" height="16" rx="1.2" fill="url(#g' + K + ')"/><rect x="26" y="20" width="12" height="2.6" fill="url(#g' + K + ')"/><rect x="26" y="37" width="12" height="3.4" rx="1" fill="url(#g' + K + ')"/><path d="M27.6 40.4h8.8l-.6 5c-2 1.2-5.6 1.2-7.6 0z" fill="url(#a' + K + ')"/><path d="M26.6 46c1.2 5 3 9 5.4 14 2.4-5 4.2-9 5.4-14-3.2 1.4-7.6 1.4-10.8 0z" fill="url(#n' + K + ')" stroke="#9aa2b6" stroke-width=".8"/><path d="M32 50.4V60" stroke="#6f778a" stroke-width=".8"/><circle cx="32" cy="50" r="1.2" fill="#6f778a"/><path d="M40 52c1.2 2 1.4 3.6 0 4.8-1.4-1.2-1.2-2.8 0-4.8z" fill="' + c + '"/>' + glint(28.4, 4, 1.8, 30); },
        cb: function (c, K) { return '<defs>' + cyl('h' + K, '#c9a45e') + cyl('b' + K, dk(c, 0.1)) + '</defs><path d="M30 1h4l.8 33h-5.6z" fill="url(#h' + K + ')"/><path d="M29.2 12h5.6M29.2 22h5.6" stroke="#8a6a2e" stroke-width="1.2"/><rect x="27.6" y="33" width="8.8" height="3.4" rx="1" fill="#2d3445"/><path d="M27.8 36.4h8.4c1 6-.4 13-4.2 23.6-3.8-10.6-5.2-17.6-4.2-23.6z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.5) + '" stroke-width=".8"/><path d="M30 39c-.4 6 .4 12 2 18" stroke="#fff" stroke-width="1.2" opacity=".4" stroke-linecap="round" fill="none"/>' + glint(30.6, 3, 1.4, 28); },
        cc: function (c, K) { return '<defs>' + cyl('a' + K, '#2a2c33') + '</defs><path d="M25.6 4.4l3-1.6 3.4 1.2 3.6-1.2 2.8 1.8.4 46.6-2.6 4.8-3.4-.6-3.8 3.6-2.2-3.4-1.4-3z" fill="url(#a' + K + ')"/><path d="M27 10l1.8 5M31 22l-2 4M34 14l1.4 6M29.6 36l2.4 4M33.6 42l-1.6 5" stroke="#52555f" stroke-width=".9" stroke-linecap="round"/><path d="M26 44c2 1 4 .4 6 1.4s4 0 6 .6" stroke="' + c + '" stroke-width="2" stroke-linecap="round" fill="none" opacity=".8"/><path d="M27 58c-2.6 1-4.6 0-6 .8M37 58c2.6 1 4.6 0 6 .8" stroke="#3d3f48" stroke-width="1.6" stroke-linecap="round" opacity=".7" fill="none"/>' + glint(28, 8, 1.6, 36); },
        op: function (c, K) { return '<defs>' + cyl('b' + K, c) + '</defs><rect x="22" y="6" width="20" height="44" rx="3" fill="url(#b' + K + ')"/><rect x="22" y="14" width="20" height="26" fill="#f6f2e4" opacity=".92"/><path d="M22 14h20M22 40h20" stroke="' + dk(c, 0.3) + '" stroke-width="1.2"/><rect x="25" y="19" width="14" height="16" rx="1.4" fill="' + c + '" opacity=".9"/><path d="M27.4 24h9.2M27.4 28h9.2M27.4 32h6" stroke="#fff" stroke-width="1.2" stroke-linecap="round" opacity=".9"/><path d="M22 6l3.4-2.4h13.2L42 6z" fill="' + lt(c, 0.3) + '"/><path d="M22 50h20l-3 10h-14z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.35) + '" stroke-width=".9"/><path d="M26 52l-1 6M32 52v7M38 52l1 6" stroke="' + dk(c, 0.35) + '" stroke-width=".8" opacity=".6"/>' + glint(25, 8, 2.4, 36); },
        sp: function (c, K) { return '<defs>' + cyl('a' + K, '#aab2c2') + cyl('b' + K, c) + cyl('k' + K, '#3d4558') + '</defs><rect x="22" y="5" width="20" height="9" rx="3" fill="url(#k' + K + ')"/><rect x="21" y="13" width="22" height="30" rx="2" fill="url(#a' + K + ')"/><rect x="21" y="19" width="22" height="18" fill="url(#b' + K + ')"/><path d="M26 24c3 4 3 6 6 9s3-5 6-9" fill="none" stroke="#fff" stroke-width="1.6" opacity=".8" stroke-linecap="round"/><path d="M21 43l4 4h14l4-4z" fill="url(#a' + K + ')"/><rect x="27" y="47" width="10" height="5" rx="1" fill="url(#k' + K + ')"/><rect x="29.6" y="52" width="4.8" height="4" fill="#cfd4df"/><circle cx="32" cy="57" r="1.2" fill="#2d3445"/><path d="M32 58l-7 4M32 58l0 3.6M32 58l7 4" stroke="' + c + '" stroke-width="1.6" stroke-linecap="round" opacity=".55"/>' + glint(24, 15, 2, 27); },
        pr: function (c, K) { return '<defs>' + cyl('b' + K, c) + cyl('h' + K, '#d96a3c') + '</defs><rect x="30.6" y="2" width="5" height="18" rx="2.5" fill="url(#h' + K + ')"/><path d="M33 20v8h-9" fill="none" stroke="#8d95a8" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round"/><path d="M24 28v6" stroke="#8d95a8" stroke-width="2.2" stroke-linecap="round"/><rect x="12" y="36" width="40" height="18" rx="9" fill="url(#b' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width="1"/><path d="M18 36v18M24 36v18M30 36v18M36 36v18M42 36v18" stroke="' + dk(c, 0.5) + '" stroke-width=".7" opacity=".35"/><ellipse cx="14.6" cy="45" rx="2.8" ry="9" fill="' + dk(c, 0.2) + '"/><path d="M26 54h12l-3 6h-6z" fill="' + c + '" opacity=".6"/>' + glint(18, 38, 20, 3); },
        sg: function (c, K) { return '<defs>' + cyl('s' + K, '#f3d24a') + '</defs><path d="M16 22c0-6 6-8 10-6 4-3 10-3 12 0 5-2 10 1 10 6l2 20c0 4-2 6-5 6l-1 6c-4 3-8 0-12 1-3 1-7 2-9-1l-3-7c-3 0-4-3-4-6z" fill="url(#s' + K + ')" stroke="#c9a416" stroke-width="1"/><ellipse cx="24" cy="26" rx="3" ry="2.2" fill="#c9a416" opacity=".55"/><ellipse cx="36" cy="22" rx="2.4" ry="1.8" fill="#c9a416" opacity=".55"/><ellipse cx="42" cy="32" rx="2.8" ry="2" fill="#c9a416" opacity=".55"/><ellipse cx="28" cy="38" rx="3.2" ry="2.2" fill="#c9a416" opacity=".55"/><ellipse cx="39" cy="44" rx="2.2" ry="1.6" fill="#c9a416" opacity=".55"/><path d="M18 45c2 2 3 4 3 8 3 3 7 4 11 4 4 0 7-1 9-4l1-7" fill="' + c + '" opacity=".78"/><ellipse cx="26" cy="52" rx="2" ry="1.4" fill="#fff" opacity=".4"/><path d="M20 20c3-3 8-3 10-2" stroke="#fff" stroke-width="2" stroke-linecap="round" opacity=".55" fill="none"/>'; },
        bd: function (c, K) { return '<defs>' + cyl('b' + K, c) + cyl('k' + K, '#2f3646') + '<radialGradient id="d' + K + '" cx=".4" cy=".35"><stop offset="0" stop-color="' + lt(c, 0.5) + '"/><stop offset="1" stop-color="' + dk(c, 0.15) + '"/></radialGradient></defs><rect x="25" y="2" width="14" height="9" rx="3" fill="url(#k' + K + ')"/><path d="M22 14c0-2 2-3 4-3h12c2 0 4 1 4 3l1 24c0 3-2 5-5 5H26c-3 0-5-2-5-5z" fill="url(#b' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".9"/><rect x="24" y="19" width="16" height="14" rx="2" fill="#fff" opacity=".9"/><circle cx="32" cy="26" r="4.4" fill="' + c + '"/><circle cx="32" cy="26" r="2" fill="#fff" opacity=".85"/><rect x="25.6" y="43" width="12.8" height="5" rx="1.6" fill="url(#k' + K + ')"/><path d="M24.6 48c0 8 3.4 12 7.4 12s7.4-4 7.4-12z" fill="url(#d' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".9"/><circle cx="29.5" cy="53" r="1.2" fill="#fff" opacity=".5"/>' + glint(24, 15, 2, 24); },
        mw: function (c, K) { return '<defs>' + cyl('a' + K, '#2b2f42') + cyl('g' + K, '#e6c25a') + '<radialGradient id="r' + K + '"><stop offset="0" stop-color="#fff"/><stop offset=".45" stop-color="' + lt(c, 0.4) + '"/><stop offset="1" stop-color="' + c + '" stop-opacity="0"/></radialGradient></defs><rect x="29.4" y="1" width="5.2" height="44" rx="2.6" fill="url(#a' + K + ')"/><rect x="28.8" y="3" width="6.4" height="5" rx="1.2" fill="url(#g' + K + ')"/><rect x="28.8" y="38" width="6.4" height="3" rx="1" fill="url(#g' + K + ')"/><path d="M30.6 12v22" stroke="#fff" stroke-width=".9" opacity=".4"/><circle cx="32" cy="54" r="9" fill="url(#r' + K + ')"/><path d="M32 46.6l2.4 5.2 5.6.6-4.2 3.8 1.2 5.6L32 58.8l-5 3 1.2-5.6-4.2-3.8 5.6-.6z" fill="' + c + '" stroke="' + dk(c, 0.35) + '" stroke-width=".8"/><path d="M32 49l1.3 3-.9 1.2z" fill="#fff" opacity=".7"/><circle cx="22" cy="46" r="1.2" fill="#fff"/><circle cx="43" cy="50" r="1" fill="#fff"/><circle cx="40" cy="60" r="1.1" fill="#fff"/>'; },
        gp: function (c, K) { return '<defs>' + cyl('b' + K, c) + cyl('m' + K, '#b9bfcc') + '<linearGradient id="t' + K + '" x1="0" x2="1"><stop offset="0" stop-color="#a8b0c4" stop-opacity=".55"/><stop offset=".3" stop-color="#fff" stop-opacity=".85"/><stop offset="1" stop-color="#7d869b" stop-opacity=".55"/></linearGradient></defs><rect x="26.4" y="2" width="11.2" height="30" rx="5" fill="url(#t' + K + ')" stroke="#9aa3b8" stroke-width=".8"/><rect x="29.6" y="8" width="4.8" height="22" rx="2.4" fill="url(#b' + K + ')" opacity=".95"/><rect x="26.4" y="2" width="11.2" height="7" rx="3.6" fill="url(#b' + K + ')"/><rect x="37" y="5" width="2.4" height="12" rx="1.2" fill="url(#m' + K + ')"/><rect x="27" y="31" width="10" height="14" rx="3" fill="#3b4254"/><circle cx="30" cy="35" r=".8" fill="#6c7488"/><circle cx="34" cy="35" r=".8" fill="#6c7488"/><circle cx="30" cy="39" r=".8" fill="#6c7488"/><circle cx="34" cy="39" r=".8" fill="#6c7488"/><circle cx="32" cy="42.4" r=".8" fill="#6c7488"/><path d="M28.4 45h7.2l-1.2 7h-4.8z" fill="url(#m' + K + ')"/><path d="M29.8 52h4.4L32.6 58h-1.2z" fill="#8d95a8"/><circle cx="32" cy="59" r="1.4" fill="' + c + '"/>' + glint(28.4, 4, 1.8, 26); },
        bp: function (c, K) { return '<defs>' + cyl('a' + K, '#222733') + cyl('b' + K, c) + '</defs><rect x="26.6" y="1" width="10.8" height="38" rx="4.6" fill="url(#a' + K + ')"/><rect x="26.6" y="1" width="10.8" height="9" rx="4.4" fill="url(#b' + K + ')"/><rect x="26.6" y="26" width="10.8" height="2.6" fill="url(#b' + K + ')"/><path d="M28 39.6h8l-.8 5H28.8z" fill="#aab2c2"/><path d="M28.6 44.6h6.8c.6 5-1 10-3.4 15.4-2.4-5.4-4-10.4-3.4-15.4z" fill="#1d212b" stroke="#000" stroke-width=".5"/><path d="M30.6 47c-.2 4 .6 8 1.6 11" stroke="#fff" stroke-width="1" opacity=".35" fill="none" stroke-linecap="round"/><path d="M28.8 13h6.4" stroke="#fff" stroke-width="1" opacity=".5"/>' + glint(28.6, 3, 1.8, 33); },
        ws: function (c, K) { return '<defs>' + cyl('g' + K, '#d9b455') + cyl('b' + K, c) + '<radialGradient id="w' + K + '" cx=".4" cy=".35"><stop offset="0" stop-color="' + lt(c, 0.35) + '"/><stop offset="1" stop-color="' + dk(c, 0.3) + '"/></radialGradient></defs><path d="M32 1c-5 0-8 2.6-8 6 0 2.6 1.8 4.4 4 5.2h8c2.2-.8 4-2.6 4-5.2 0-3.4-3-6-8-6z" fill="url(#g' + K + ')"/><path d="M29 12.2h6l1 4.4h-8z" fill="url(#g' + K + ')"/><rect x="29.2" y="16.6" width="5.6" height="16" fill="url(#g' + K + ')"/><path d="M29.2 20h5.6M29.2 24h5.6M29.2 28h5.6" stroke="#8a6a1e" stroke-width=".8" opacity=".6"/><rect x="21" y="32" width="22" height="5" rx="2.4" fill="url(#g' + K + ')"/><path d="M32 38c-8 0-13 5-12 11 .6 4 3.6 7 6 8.4l2 2.6 4-1.4 4.4 1.4 2.4-3c3-1.8 5-4.6 5.4-7.6C44.8 42.8 39.8 38 32 38z" fill="url(#w' + K + ')" stroke="' + dk(c, 0.45) + '" stroke-width=".9"/><circle cx="32" cy="49" r="6.4" fill="none" stroke="' + lt(c, 0.4) + '" stroke-width="1.2" opacity=".8"/><path d="M32 44.6l1.4 3 3.2.4-2.4 2.2.6 3.2-2.8-1.6-2.8 1.6.6-3.2-2.4-2.2 3.2-.4z" fill="' + lt(c, 0.5) + '" opacity=".9"/>'; },
        pp: function (c, K) { return '<defs>' + cyl('b' + K, '#3b4254') + '<linearGradient id="t' + K + '" x1="0" x2="1"><stop offset="0" stop-color="#9aa6bd" stop-opacity=".6"/><stop offset=".3" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#7a859c" stop-opacity=".6"/></linearGradient></defs><path d="M32 1c-6 0-9 3-9 7 0 3 1.6 5 4 6v3h10v-3c2.4-1 4-3 4-6 0-4-3-7-9-7z" fill="url(#b' + K + ')"/><rect x="26" y="16" width="12" height="3" rx="1" fill="#aab2c2"/><path d="M28 19h8v22c0 5-1.4 9-4 19-2.6-10-4-14-4-19z" fill="url(#t' + K + ')" stroke="#9aa3b8" stroke-width=".8"/><path d="M29.4 28h5.2v13c0 4-.8 7-2.6 12-1.8-5-2.6-8-2.6-12z" fill="' + c + '" opacity=".9"/><path d="M30.6 30v10" stroke="#fff" stroke-width="1.2" opacity=".6" stroke-linecap="round"/>' + glint(28.8, 22, 1.4, 14); },
        qu: function (c, K) { return '<defs>' + cyl('n' + K, '#d7dbe6') + '<linearGradient id="v' + K + '" x1="0" x2="1"><stop offset="0" stop-color="' + dk(c, 0.15) + '"/><stop offset=".5" stop-color="' + lt(c, 0.4) + '"/><stop offset="1" stop-color="' + dk(c, 0.3) + '"/></linearGradient></defs><path d="M30 1c-7 4-12 12-12 22 0 6 2 10 5 13l7-6c4-6 6-14 6-24-1-2-3-4-6-5z" fill="url(#v' + K + ')" stroke="' + dk(c, 0.4) + '" stroke-width=".9"/><path d="M30 3C30 14 28 24 24 34M27 10l-5 4M28 16l-6 3M27 23l-5 2M26 29l-4 1M30 9l4-4M30 15l5-3" stroke="' + dk(c, 0.4) + '" stroke-width=".8" fill="none" opacity=".75"/><path d="M24 36l9-8-1.6 4.4 3-.6L24 46c-.6 3 0 6 1.4 10l3 4 .4-5c1.2-5 3.4-9 4.6-12l-2 1c1.6-4 2-8 .6-12z" fill="url(#n' + K + ')" stroke="#aab2c2" stroke-width=".7"/><path d="M28.6 52.4L30 60l1.6-7.4z" fill="#3b4252"/>'; },
        er: function (c, K) { return '<defs>' + cyl('p' + K, '#f4a3b5') + cyl('b' + K, '#4f7cd1') + '</defs><rect x="16" y="13" width="32" height="42" rx="6.5" fill="url(#p' + K + ')" stroke="#d9788f" stroke-width="1"/><rect x="16" y="13" width="32" height="15" rx="6.5" fill="url(#b' + K + ')"/><path d="M16 28h32" stroke="#2f4f94" stroke-width="1.4"/><path d="M22 18h20" stroke="#fff" stroke-width="2.4" opacity=".85" stroke-linecap="round"/><path d="M22 22.6h12" stroke="#fff" stroke-width="1.6" opacity=".7" stroke-linecap="round"/><path d="M19 44c3 2 6-1 9 1s5 0 8 1" stroke="#d9788f" stroke-width="1" fill="none" opacity=".6"/><circle cx="24" cy="38" r="1" fill="#e07c95" opacity=".6"/><circle cx="38" cy="36" r="1.2" fill="#e07c95" opacity=".6"/>' + glint(19, 16, 2.4, 36); }
    };
    var artN = 0;
    function art(id, tint, w) { var c = tint || '#3b82f6'; var K = 'u' + (++artN).toString(36); return '<svg viewBox="0 0 64 64" width="' + (w || 44) + '" height="' + (w || 44) + '" aria-hidden="true">' + ART[id](c, K) + '</svg>'; }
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
    var keep = function () { try { localStorage.setItem(KEYS, JSON.stringify({ cur: st.cur, speed: st.speed, anim: st.anim })); localStorage.setItem(LIST, JSON.stringify(hls)); } catch (e) { } };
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
                var cs = getComputedStyle(t), cand = [rgbOf(cs.backgroundColor), parseFloat(cs.borderTopWidth) > 0 ? rgbOf(cs.borderTopColor) : null, rgbOf(cs.color)].filter(function (r) { return r && r[3] > 0.2; }), best = null, bs = -1;
                cand.forEach(function (r) { var sc = (Math.max(r[0], r[1], r[2]) - Math.min(r[0], r[1], r[2])) + Math.max(r[0], r[1], r[2]) * 0.15; if (sc > bs) { bs = sc; best = r; } });
                if (best) out = hex(best);
            }
        } catch (e) { }
        box.remove(); return out;
    }
    var starting = false;
    // a few starting highlighters, built from real Keydown styles (looked up by their syntax)
    function seed() {
        if (hls.length || starting || !window.kdDoc || !window.kdDoc.styleCategories) return;
        starting = true;
        var want = [['#C#text#', 'Cyan chip', 'ch'], ['#:C:text:', 'Cyan colon', 'fm'], ['!!#C#text#', 'Cyan bang', 'nn'], ['#PK#text#', 'Pink chip', 'cr'], ['#G#text#', 'Green chip', 'wc'], ['#B#text#', 'Blue chip', 'gl']];
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            want.forEach(function (w) {
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0];
                if (x) { var s = { syn: w[0], tag: x.tag, cls: x.cls, pre: x.open, post: x.close }; hls.push({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(s), s: s }); }
            });
        } catch (e) { }
        starting = false;
        if (hls.length) { if (!st.cur) st.cur = hls[0].id; keep(); refresh(); }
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
    var banned = function (n) { var e = n.nodeType === 1 ? n : n.parentNode; return !e || !e.closest || !!e.closest('.wo-toc, .wo-footnotes, .wo-fn-ref, .wo-merge, [contenteditable="false"]:not(#wysiwyg-canvas)'); };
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
    // styles that are not a plain element (some Poolside and docs styles) are typed in as their tags and formatted like Recall does
    function typeStyle(range, s) {
        var sel = window.getSelection(); sel.removeAllRanges(); sel.addRange(range);
        var txt = range.toString();
        document.execCommand('insertText', false, s.pre + txt + s.post);
        try { if (window.kdDoc) window.kdDoc.formatLine(ed); } catch (e) { }
        return [];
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
    function perform(range, marks, u, erasing, tint) {
        var lines = lineRects(range), c = [tint, edgeOf(tint)], sp = st.speed || 1;
        if (!lines.length) return Promise.resolve();
        var anim = st.anim && !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        if (!anim) { marks.forEach(function (m) { m.classList.add('wu-settle'); }); return Promise.resolve(); }
        var tool = makeTool(u, tint), t = 0, plan = [];
        lines.forEach(function (l) {
            var w = l.right - l.left, dur = u[2] === 'stamp' ? 520 / sp : clamp(w / (0.8 * sp), 260 / sp, 1300 / sp);
            plan.push({ l: l, start: t, dur: dur }); t += dur + 90 / sp;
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
                var p = plan[i++], keys;
                if (u[2] === 'stamp') {
                    var cx = (p.l.left + p.l.right) / 2, cy = (p.l.top + p.l.bottom) / 2 + 6;
                    keys = [{ transform: pose(cx, cy - 90, -6, 1.15), offset: 0 }, { transform: pose(cx, cy - 90, -6, 1.15), offset: 0.15 }, { transform: pose(cx, cy, 0, 1), offset: 0.5 }, { transform: pose(cx, cy, 0, 0.94), offset: 0.62 }, { transform: pose(cx, cy - 40, -4, 1.08), offset: 1 }];
                    setTimeout(function () { for (var s = 0; s < 8; s++) spawn('splat', cx + (Math.random() - 0.5) * 40, cy, c); }, p.dur * 0.5);
                } else keys = path(u[2], p.l, p.dur, u);
                var a = tool.animate(keys, { duration: p.dur, easing: u[2] === 'lasso' ? 'ease-in-out' : 'linear', fill: 'forwards' });
                var iv = u[3] && u[2] !== 'stamp' ? setInterval(function () { var q = tipPos(tool); spawn(u[3], q[0], q[1], c); }, u[3] === 'ring' ? 130 : 45) : 0;
                a.onfinish = function () { if (iv) clearInterval(iv); setTimeout(next, 90 / sp); };
            }
            function finish() {
                var last = tool.getAnimations().slice(-1)[0], q = tipPos(tool);
                tool.animate([{ opacity: 1, transform: pose(q[0], q[1]) }, { opacity: 0, transform: pose(q[0] + 36, q[1] - 46, TILT + 22) }], { duration: 320, easing: 'ease-in', fill: 'forwards' }).onfinish = function () { tool.remove(); done(); };
            }
            // the tool arrives from the top corner of the first line
            var f = plan[0].l; tool.style.opacity = '0';
            tool.animate([{ opacity: 0, transform: pose(f.left - 60, f.top - 70, TILT + 20) }, { opacity: 1, transform: pose(f.left - 8, (f.top + f.bottom) / 2, TILT) }], { duration: 220 / sp, easing: 'cubic-bezier(.2,.9,.3,1)', fill: 'forwards' }).onfinish = function () { tool.style.opacity = ''; next(); };
        });
    }
    function applyNow() {
        if (!st.on || playing) return;
        var r = selRange(); if (!r) return;
        var erasing = st.cur === 'eraser', h = curHl();
        if (!erasing && !h) { OS && OS.toast && OS.toast('Make a highlighter first with New Highlighter!'); return; }
        var range = r.cloneRange(), u = erasing ? ERASER : toolOf(h.tool), tint = tintNow(), marks;
        if (erasing) { marks = unstyle(range); if (!marks.length) { OS && OS.toast && OS.toast('No highlighter styles there to erase!'); return; } }
        else marks = h.s.tag && h.s.cls != null && h.s.cls !== '' ? styleRange(range, h.s) : typeStyle(range, h.s);
        var lines = lineRects(range);
        window.getSelection().removeAllRanges(); prep.textContent = '';
        var quiet = !st.anim || (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
        if (quiet || !lines.length) { if (erasing) marks.forEach(unwrap); save(); return; }
        playing++;
        perform(range, marks, u, erasing, tint).then(function () { if (erasing) marks.forEach(unwrap); playing--; save(); });
    }
    document.addEventListener('pointerup', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('#os-ribbon, #tw-tray, #tw-pill, .wu-dock, .wu-dlg, .os-menu, .os-dlg'))) return;
        setTimeout(applyNow, 20);
    });
    document.addEventListener('keydown', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('.wu-dlg'))) return;
        if (e.key === 'Escape') { setOn(false); return; }
        if ((e.key === 'Enter' || e.key === 'm' || e.key === 'M') && !e.metaKey && !e.ctrlKey && selRange()) { e.preventDefault(); applyNow(); }
    }, true);

    /* ---------- the highlighter maker ---------- */
    var dlg = null;
    function closeMaker() { if (!dlg) return; var d = dlg; dlg = null; document.removeEventListener('keydown', d._esc, true); d.classList.add('out'); setTimeout(function () { d.remove(); }, 200); }
    function entryToStyle(e) {
        var pre, post;
        if (e.open != null) { pre = e.open; post = e.close || ''; }
        else { var i = e.syn.indexOf('Text'); if (i < 0) i = e.syn.indexOf('text'); if (i < 0) return null; pre = e.syn.slice(0, i); post = e.syn.slice(i + 4); }
        return { syn: e.syn, tag: e.cls != null && e.tag ? e.tag : '', cls: e.cls != null && e.tag ? e.cls : '', pre: pre, post: post, sample: e.sample };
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
        function paintPick() { pick.innerHTML = draft.s ? '<span class="wu-sub">Chosen style:</span> <span class="wu-prev">' + sampleHtml(draft.s, 'Highlighted words') + '</span> <code>' + esc(draft.s.syn) + '</code>' : '<span class="wu-sub">No style chosen yet: click one above!</span>'; }
        var idx = null;
        function paintRes() {
            if (!idx) return;
            var words = q.value.toLowerCase().split(/\s+/).filter(Boolean), out = [];
            for (var i = 0; i < idx.length && out.length < 40; i++) { var e = idx[i]; if (!e.hay || e.src === 'docs' && !e.cls) continue; var ok = true; for (var k = 0; k < words.length; k++) if (e.hay.indexOf(words[k]) < 0) { ok = false; break; } if (ok && entryToStyle(e)) out.push(e); }
            res.innerHTML = '';
            if (!out.length) { res.innerHTML = '<p class="wu-sub">Nothing matches that, try another word!</p>'; return; }
            out.forEach(function (e) {
                var s = entryToStyle(e), b = el('button', 'wu-r' + (draft.s && draft.s.syn === s.syn ? ' on' : ''), '<span class="wu-rp">' + sampleHtml(s, 'Sample') + '</span><b>' + esc(e.name) + '</b><i>' + esc(e.cat || '') + '</i><code>' + esc(s.syn) + '</code>');
                b.type = 'button'; b.onclick = function () { draft.s = s; if (autoOn) draft.tint = autoTint(s); if (!nameIn.value.trim()) nameIn.value = e.name; paintRes(); paintPick(); paintTools(); paintTints(); };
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
            if (i >= 0) hls[i] = draft; else hls.push(draft);
            st.cur = draft.id; keep(); closeMaker(); refresh(); if (!st.on) setOn(true);
        };
        paintTools(); paintTints(); paintPick(); setTimeout(function () { nameIn.focus(); }, 60);
    }
    function removeHl(id) { hls = hls.filter(function (h) { return h.id !== id; }); if (st.cur === id) st.cur = hls[0] ? hls[0].id : ''; keep(); refresh(); }

    /* ---------- mode, cursor and the ribbon pieces ---------- */
    var curStyle = el('style'); curStyle.id = 'wu-cursor'; document.head.appendChild(curStyle);
    function paintMode() {
        var tn = tintNow(), tool = st.cur === 'eraser' ? 'er' : (curHl() || { tool: 'ch' }).tool;
        var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="88" height="60" viewBox="-16 0 96 64"><g transform="rotate(' + TILT + ' 32 60)">' + ART[tool](tn, 'cur') + '</g></svg>';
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
        hls.forEach(function (h) {
            var b = el('button', 'wu-dk' + (st.cur === h.id ? ' on' : ''), '<span>' + art(h.tool, h.tint, 46) + '</span><em>' + sampleHtml(h.s, esc(h.name).slice(0, 14)) + '</em>'); b.type = 'button'; b.title = h.name + ': ' + h.s.syn;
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
        var row = el('div', 'wu-cards'); c.appendChild(row);
        function paint() {
            row.innerHTML = '';
            hls.forEach(function (h) {
                var b = el('div', 'wu-card' + (st.cur === h.id ? ' on' : '')); b.setAttribute('role', 'button'); b.tabIndex = 0; b.title = h.name + ' (' + h.s.syn + ')';
                b.innerHTML = '<span class="wu-art">' + art(h.tool, h.tint, 68) + '</span><b>' + esc(h.name) + '</b><span class="wu-sam">' + sampleHtml(h.s, 'Sample') + '</span><u class="wu-edit" title="Edit">&#9998;</u><u class="wu-del" title="Delete">&times;</u>';
                b.addEventListener('click', function (e) {
                    if (e.target.closest('.wu-del')) { if (confirm('Delete the highlighter "' + h.name + '"?')) removeHl(h.id); return; }
                    if (e.target.closest('.wu-edit')) { openMaker(h.id); return; }
                    st.cur = h.id; keep(); refresh(); if (!st.on) setOn(true);
                    b.classList.remove('hi'); void b.offsetWidth; b.classList.add('hi');
                });
                row.appendChild(b);
            });
            var er = el('button', 'wu-card' + (st.cur === 'eraser' ? ' on' : ''), '<span class="wu-art">' + art('er', '#f4a3b5', 68) + '</span><b>Eraser</b><span class="wu-sam">takes styles off</span>'); er.type = 'button';
            er.onclick = function () { st.cur = 'eraser'; keep(); refresh(); if (!st.on) setOn(true); }; row.appendChild(er);
            if (!hls.length) row.insertBefore(el('p', 'wu-empty', 'No highlighters yet. Press New Highlighter to make one!'), row.firstChild);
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
    window.WriteoutUtensils = { art: art, tools: function () { return U.map(function (u) { return u[0]; }); }, toggle: function () { setOn(!st.on); }, on: function () { return st.on; }, make: function () { openMaker(); }, buildPicker: buildPicker, buildMotion: buildMotion, state: st, list: function () { return hls.slice(); }, apply: applyNow };
})();
