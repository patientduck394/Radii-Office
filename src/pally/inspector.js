/* Pally Inspector (Unlicense / CC0): the right-hand panel. "Design" shows and edits what you picked (position, size, appearance, fill, stroke);
   with nothing picked it shows the page. "Layers" lists everything on the page. Built on window.Palette. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro; if (!P) return;
  var $ = function (id) { return document.getElementById(id); };
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  var main = $('main'); if (!main) return;
  var box = el('aside', 'insp'); box.id = 'insp'; main.appendChild(box);
  var tab = 'design', lastSig = '', swTab = 'swatches', lyTab = 'layers';
  function V(n, w) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (w || 1.6) + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function setIcon(btn, name) { if (btn) { var s = btn.querySelector('svg'); if (s) s.outerHTML = V(name); } }
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function sels() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  // the six-digit color inside any color (#rgb, #rrggbb, #rrggbbaa, rgba()), the alpha (0 to 1), and the text for a hex box (with the two alpha digits when it is see-through)
  function hex(c) { var p = typeof c === 'string' && window.PallyPicker ? PallyPicker.parse(c) : null; return p ? PallyPicker.fmt(p.r, p.g, p.b, 1) : '#888888'; }
  function al(c) { var p = typeof c === 'string' && window.PallyPicker ? PallyPicker.parse(c) : null; return p ? Math.round(p.a * 100) / 100 : 1; }
  // the page background's gradient button: it shows the gradient the page has now (whiteboards are one flat color)
  function bgbtn(p) { if (p.wb) return ''; var g = p.bg && p.bg.t === 'grad'; return '<button class="imini gbtn" data-bgp title="Gradient background"' + (g ? ' style="background:' + PL.cssGrad(p.bg, 34, 28) + ';color:transparent"' : '') + '>' + (window.Palette && Palette.ico ? Palette.ico('gradient', 15) : 'Gradient') + '</button>'; }
  // the gradient button (the same icon as the toolbar's) that opens the gradient popup for whatever is picked
  function gbtn(tip) { return '<button class="imini gbtn" data-gp title="' + tip + '">' + (window.Palette && Palette.ico ? Palette.ico('gradient', 15) : 'Gradient') + '</button>'; }
  function ftxt(c) { var p = typeof c === 'string' && window.PallyPicker ? PallyPicker.parse(c) : null; return p ? PallyPicker.fmt(p.r, p.g, p.b, p.a).slice(1).toUpperCase() : ''; }
  function sig() { var l = sels(); return (P.doc().name || '') + swTab + lyTab + '|' + P.sel().join(',') + '|' + JSON.stringify(l) + '|' + pg().els.length + '|' + pg().w + 'x' + pg().h + '|' + JSON.stringify(pg().bg) + '|' + (P.doc().cur) + '|' + JSON.stringify(pg().gp || {}) + JSON.stringify(pg().gn || {}); }
  function apply(props) { P.setProps(props); }
  function apply2(props, quiet) { var l = sels(); l.forEach(function (e) { Object.keys(props).forEach(function (k) { e[k] = props[k]; }); }); P.drawPage(); P.select(P.sel()); if (!quiet) P.commit(); }
  function num(label, key, v, dis, step) { return '<label class="ifd"><i>' + label + '</i><input type="number" data-k="' + key + '" value="' + (v == null ? '' : Math.round(v * 100) / 100) + '"' + (dis ? ' disabled' : '') + (step ? ' step="' + step + '"' : '') + '></label>'; }
  function section(t, body, plus) { return '<section class="isec"><h6>' + t + (plus || '') + '</h6>' + body + '</section>'; }
  var ALIGN = [['l', 'M5 4v16M9 8h10M9 14h6'], ['c', 'M12 4v16M6 8h12M8 14h8'], ['r', 'M19 4v16M5 8h10M9 14h6'], ['t', 'M4 5h16M8 9v10M14 9v6'], ['m', 'M4 12h16M8 6v12M14 8v8'], ['b', 'M4 19h16M8 5v10M14 9v6']];

  var PRESETS_HS = [['Custom', null], ['Vivid', { hue: 0, sat: 40, light: 0 }], ['Muted', { hue: 0, sat: -45, light: 0 }], ['Warm', { hue: -12, sat: 15, light: 4 }], ['Cool', { hue: 14, sat: 10, light: 0 }], ['Dusk', { hue: 160, sat: -10, light: -12 }], ['Faded', { hue: 0, sat: -30, light: 14 }]];
  function adjRow(label, key, e, min, max, cls, unit) { var v = e[key] == null ? 0 : e[key]; return '<div class="adr"><span>' + label + '</span><label class="adn"><input type="number" data-adn="' + key + '" value="' + Math.round(v) + '"><i>' + (unit || '') + '</i></label></div><input type="range" class="' + (cls || '') + '" data-adr="' + key + '" min="' + min + '" max="' + max + '" value="' + v + '">'; }
  function adjustPanel(e) {
    var A = window.PL.ADJ[e.kind] || { name: 'Adjustment' }, h = '<div class="adh"><span class="adi">' + V('settings') + '</span><b>' + A.name + ' Properties</b></div>', body = '';
    if (e.kind === 'clear') return h + '<div class="adbody"><p class="ihint" style="padding:0">A Clear layer is a wall. Adjustment layers placed above it do not change the layers below it. Put it right under the layers you want to protect!</p><div class="adt"><label class="sw"><input type="checkbox" data-adv' + (e.hidden ? '' : ' checked') + '><i></i></label><span>Clear is on</span></div></div>';
    if (e.kind === 'huesat') {
      var cur = 0; PRESETS_HS.forEach(function (p, i) { if (p[1] && p[1].hue === e.hue && p[1].sat === e.sat && p[1].light === e.light) cur = i; });
      body += '<div class="adr2"><span>Preset</span><select data-adp>' + PRESETS_HS.map(function (p, i) { return '<option value="' + i + '"' + (i === cur ? ' selected' : '') + '>' + p[0] + '</option>'; }).join('') + '</select></div><button class="adbtn" data-adsave>Save adjustment preset...</button><div class="adr2"><span>Color range</span><select disabled><option>Master</option></select></div>' + adjRow('Hue', 'hue', e, -180, 180, 'rbw', '') + adjRow('Saturation', 'sat', e, -100, 100, 'sat2', '') + adjRow('Lightness', 'light', e, -100, 100, 'lig2', '') + '<label class="oc adc"><input type="checkbox" data-adc="colorize"' + (e.colorize ? ' checked' : '') + '><span class="cbx2"></span>Colorize</label><div class="rbar"></div>';
    } else if (e.kind === 'bc') body += adjRow('Brightness', 'br', e, -100, 100, 'lig2', '') + adjRow('Contrast', 'co', e, -100, 100, '', '');
    else if (e.kind === 'bw') body += adjRow('Amount', 'amt', e, 0, 100, 'lig2', '%') + adjRow('Contrast', 'co', e, -50, 100, '', '');
    else if (e.kind === 'invert' || e.kind === 'sepia') body += adjRow('Amount', 'amt', e, 0, 100, 'lig2', '%');
    else if (e.kind === 'blur') body += adjRow('Radius', 'r', e, 0, 60, '', 'px');
    var pgp = pg(), idx = pgp.els.indexOf(e), below = pgp.els.slice(0, idx).filter(function (x) { return x.type !== 'adjust'; }).reverse(), ap = e.apply || 'below';
    body += '<div class="adapp"><span>Applies to</span><div class="pro-seg" data-adapp>' + [['below', 'Everything below'], ['layer', 'Layer below'], ['pick', 'Picked layers']].map(function (a) { return '<button data-v="' + a[0] + '"' + (ap === a[0] ? ' class="on"' : '') + '>' + a[1] + '</button>'; }).join('') + '</div></div>';
    if (ap === 'pick') body += '<div class="adpick">' + (below.length ? below.map(function (x) { return '<label class="oc"><input type="checkbox" data-adpk="' + x.id + '"' + ((e.pick || []).indexOf(x.id) >= 0 ? ' checked' : '') + '><span class="cbx2"></span>' + esc(nameOf(x)) + '</label>'; }).join('') : '<small class="ihint" style="padding:0">There are no layers below this one.</small>') + '</div>';
    body += '<p class="adnote">It never changes the page background.</p><div class="adt"><label class="sw"><input type="checkbox" data-adv' + (e.hidden ? '' : ' checked') + '><i></i></label><span>Adjustment visible</span></div>';
    return h + '<div class="adbody">' + body + '</div>';
  }
  function design() {
    var l = sels(), e = l[0], one = l.length === 1, h = '';
    if (one && e.type === 'adjust') return adjustPanel(e);
    if (!l.length) {
      var p = pg(), bg = (p.bg && p.bg.t === 'solid') ? p.bg.c : '#ffffff';
      h += section('Page', '<div class="irow">' + num('W', 'pw', p.w, true) + num('H', 'ph', p.h, true) + '<button class="imini" id="irs" title="Change the page size">Resize</button></div>');
      h += section('Background', '<div class="ifill"><input type="color" id="ibg" data-alpha data-a="' + al(bg) + '" value="' + hex(bg) + '"><input type="text" id="ibgt" value="' + ftxt(bg) + '" maxlength="8">' + bgbtn(p) + '</div>');
      var st = (P.doc().colorStyles || []); h += section('Color styles', '<div class="isw">' + (st.length ? st.map(function (c) { return '<i style="background:' + c + '" title="' + c + '"></i>'; }).join('') : '<small>Save colors from the Styles button below the canvas.</small>') + '</div>');
      h += '<p class="ihint">Pick something on the page to edit it here. Press <kbd>P</kbd> for the Pen!</p>'; return h;
    }
    var bb = { x: Math.min.apply(0, l.map(function (q) { return q.x; })), y: Math.min.apply(0, l.map(function (q) { return q.y; })), x2: Math.max.apply(0, l.map(function (q) { return q.x + q.w; })), y2: Math.max.apply(0, l.map(function (q) { return q.y + q.h; })) };
    var kind = e.type === 'text' ? 'Text' : e.type === 'image' ? 'Picture' : e.type === 'chip' ? (e.name || 'Chip') : e.shape === 'path' ? 'Path' : 'Shape';
    h += '<div class="ihead"><b>' + (one ? kind : l.length + ' things') + '</b><span>' + (one && e.locked ? 'Locked' : '') + '</span></div>';
    h += section('Position', '<div class="ialign">' + ALIGN.map(function (a) { return '<button data-al="' + a[0] + '" title="Align ' + { l: 'left', c: 'center', r: 'right', t: 'top', m: 'middle', b: 'bottom' }[a[0]] + '"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="' + a[1] + '"/></svg></button>'; }).join('') + '</div><div class="irow">' + num('X', 'x', one ? e.x : bb.x, !one) + num('Y', 'y', one ? e.y : bb.y, !one) + '</div><div class="irow">' + num('°', 'rot', one ? e.rot || 0 : 0, !one) + '<button class="imini" data-fl="x" title="Flip left to right">Flip H</button><button class="imini" data-fl="y" title="Flip top to bottom">Flip V</button></div>');
    h += section('Size', '<div class="irow">' + num('W', 'w', one ? e.w : bb.x2 - bb.x, !one) + num('H', 'h', one ? e.h : bb.y2 - bb.y, !one) + '</div>');
    h += section('Appearance', '<div class="irow">' + num('Opacity %', 'opacity', Math.round((e.opacity == null ? 1 : e.opacity) * 100), false) + (e.type !== 'text' ? num('Radius', 'radius', Array.isArray(e.radius) ? Math.max.apply(null, e.radius) : (e.radius || 0), e.shape === 'path') : '') + '</div><label class="ifd wide"><i>Blend</i><select data-k="blend">' + ['normal', 'multiply', 'screen', 'overlay', 'darken', 'lighten', 'color-dodge', 'color-burn', 'hard-light', 'soft-light', 'difference', 'exclusion', 'hue', 'saturation', 'color', 'luminosity'].map(function (b) { return '<option' + ((e.blend || 'normal') === b ? ' selected' : '') + '>' + b + '</option>'; }).join('') + '</select></label>');
    if (one && (e.type === 'shape' || e.type === 'image') && !e.open && PL.isTrans) {
      var on = PL.isTrans(e), dz = on ? '' : ' disabled', bo = PL.bgOf(e), tn = bo.tintFx ? bo.tintFx.c : '#ffffff';
      h += section('Glass', '<div class="irow"><label class="ifd"><i>Bg blur</i><input type="number" data-bg="blur" min="0" max="100" value="' + (bo.blurFx && bo.blurFx.on !== false ? bo.blurFx.r : 0) + '"' + dz + '></label><label class="ifd"><i>Tint %</i><input type="number" data-bg="tinto" min="0" max="100" step="5" value="' + (bo.tint ? Math.round(bo.tint.o * 100) : 0) + '"' + dz + '></label></div><div class="ifill"><input type="color" data-bg="tintc" value="' + hex(tn) + '"' + dz + '><input type="text" data-bg="tintt" value="' + (bo.tint ? ftxt(tn) : '') + '" placeholder="no tint" maxlength="6"' + dz + '></div>' + (on ? '<small class="ihint">These are effects too: open Effects to turn them on or off!</small>' : '<small class="ihint">Lower Opacity or the fill transparency to use these!</small>'));
    }
    if (e.type === 'text') {
      h += section('Text', '<div class="irow">' + num('Size', 'size', e.size, false) + '<button class="imini' + (e.bold ? ' on' : '') + '" data-tg="bold">Bold</button><button class="imini' + (e.italic ? ' on' : '') + '" data-tg="italic">Italic</button></div><div class="ialign two">' + ['left', 'center', 'right'].map(function (a) { return '<button data-ta="' + a + '"' + ((e.align || 'left') === a ? ' class="on"' : '') + '>' + a[0].toUpperCase() + a.slice(1) + '</button>'; }).join('') + '</div>');
      var gct = e.color && typeof e.color === 'object' ? e.color : null;
      h += section('Color', '<div class="ifill">' + (gct ? '<span class="gsw" style="background:' + PL.cssGrad(gct, 100, 100) + '"></span><span class="gtx">Gradient</span>' + gbtn('Change the gradient') + '<button class="imini" data-solid-t>Solid</button>' : '<input type="color" data-c="color" data-alpha data-a="' + al(e.color) + '" value="' + hex(e.color) + '"><input type="text" data-ct="color" value="' + ftxt(e.color) + '" maxlength="8">' + gbtn('Gradient text: fill the letters with a gradient')) + '</div>');
      var so = (e.fxs || []).filter(function (f) { return f.k === 'outline'; })[0];
      h += section('Stroke', so ? '<div class="ifill"><input type="color" data-stk="c" value="' + hex(so.c) + '"><input type="number" data-stk="w" min="0" max="80" step="1" value="' + so.w + '" title="Stroke width"><button class="imini" data-stk-off>Remove</button></div>' : '<div class="irow"><button class="imini" data-stk-add title="Draw a line around the letters">Add stroke</button></div>');
    } else if (e.type === 'shape') {
      var f = e.fill, grad = f && typeof f === 'object';
      h += section('Fill', e.open ? '<small class="ihint">Open paths have a line only.</small>' : '<div class="ifill">' + (grad ? '<span class="gsw" style="background:' + PL.cssGrad(f, 100, 100) + '"></span><span class="gtx">Gradient</span>' + gbtn('Change the gradient') + '<button class="imini" data-solid>Solid</button>' : '<input type="color" data-c="fill" data-alpha data-a="' + al(f) + '" value="' + hex(f) + '"><input type="text" data-ct="fill" value="' + (f ? ftxt(f) : '') + '" placeholder="none" maxlength="8"><button class="imini" data-nofill title="No fill">None</button>' + gbtn('Gradient fill')) + '</div>');
      h += section('Stroke', '<div class="ifill"><input type="color" data-c="stroke" data-alpha data-a="' + al(e.stroke) + '" value="' + hex(e.stroke) + '"><input type="text" data-ct="stroke" value="' + (typeof e.stroke === 'string' ? ftxt(e.stroke) : '') + '" placeholder="none" maxlength="8">' + num('Weight', 'sw', e.sw || 0, false, 1) + '</div>');
    }
    if (e.type === 'image') h += section('Picture', '<div class="irow"><button class="imini" data-rmbg title="Make the background see-through: green screen, white backdrop, any plain color">Remove background</button>' + (e.orig ? '<button class="imini" data-restorebg>Bring back the original</button>' : '') + '</div>');
    if (one && (e.type === 'text' || e.type === 'image' || e.type === 'shape')) { var wo = PL.warpOn && PL.warpOn(e); h += section('Warp', '<div class="irow"><button class="imini' + (wo ? ' on' : '') + '" data-warp-edit title="Bend it with a net of points you drag on the picture">' + (wo ? 'Edit warp' : 'Warp...') + '</button>' + (wo ? '<button class="imini" data-warp-clear>Remove warp</button>' : '') + '</div>'); }
    var fl = (e.fxs || []).map(function (f) { return '<span class="ifx' + (f.on === false ? ' off' : '') + '">' + (window.PL.FXKINDS[f.k] ? window.PL.FXKINDS[f.k].name : f.k) + '</span>'; }).join('');
    h += section('Effects', (fl ? '<div class="ifxl">' + fl + '</div>' : '') + '<div class="irow"><button class="imini" data-openfx>' + (fl ? 'Edit effects' : 'Add effects') + '</button></div>');
    if (one && window.PallyProto) h += PallyProto.panel(e);
    return h;
  }

  var DEF = ['#000000', '#ffffff', '#ff8a1f', '#ef4444', '#f59e0b', '#eab308', '#84cc16', '#10b981', '#06b6d4', '#3b82f6', '#6366f1', '#8b5cf6', '#ec4899', '#64748b', '#94a3b8', '#e2e8f0'];
  function curColor() { var e = sels()[0]; if (!e) return '#ff8a1f'; var c = e.type === 'text' ? e.color : e.fill; return typeof c === 'string' ? c : '#ff8a1f'; }
  function setColor(c) { var l = sels(); if (!l.length) { X && X.toast && X.toast('Pick something to paint first!'); return; } l.forEach(function (e) { if (e.type === 'text') e.color = c; else if (e.type === 'shape' && !e.open) e.fill = c; else if (e.type === 'shape' && e.open) e.stroke = c; }); P.drawPage(); P.select(P.sel()); P.commit(); }
  function hsl(c) { var r = parseInt(hex(c).slice(1, 3), 16) / 255, g = parseInt(hex(c).slice(3, 5), 16) / 255, b = parseInt(hex(c).slice(5, 7), 16) / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, h = 0, s = 0; if (mx !== mn) { var d = mx - mn; s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; } return [Math.round(h), Math.round(s * 100), Math.round(l * 100)]; }
  function fromHsl(h, s, l) { s /= 100; l /= 100; var k = function (n) { return (n + h / 30) % 12; }, a = s * Math.min(l, 1 - l), f = function (n) { return l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1))); }; var x = function (v) { return ('0' + Math.round(v * 255).toString(16)).slice(-2); }; return '#' + x(f(0)) + x(f(8)) + x(f(4)); }
  function swatches() {
    var st = P.doc().colorStyles || [], h = '<div class="swg">' + DEF.concat(st).map(function (c) { return '<button class="swb" data-sw="' + c + '" title="' + c + '" style="--c:' + c + '"></button>'; }).join('') + '<button class="swb add" data-swadd title="Save the color of the picked thing">+</button></div>'; return h;
  }
  function colorTab() {
    var c = curColor(), t = hsl(c);
    return '<div class="clr"><div class="clrrow"><span>Hue</span><input type="range" class="hue" data-hsl="0" min="0" max="360" value="' + t[0] + '"><b>' + t[0] + '</b></div><div class="clrrow"><span>Saturation</span><input type="range" class="sat" data-hsl="1" min="0" max="100" value="' + t[1] + '" style="--h:' + t[0] + '"><b>' + t[1] + '</b></div><div class="clrrow"><span>Lightness</span><input type="range" class="lig" data-hsl="2" min="0" max="100" value="' + t[2] + '" style="--h:' + t[0] + '"><b>' + t[2] + '</b></div><div class="ifill" style="margin-top:10px"><input type="color" data-pick value="' + hex(c) + '"><input type="text" data-hexin value="' + hex(c).toUpperCase().slice(1) + '" maxlength="6"></div></div>';
  }

  function navTab() { var z = $('zoom') ? +$('zoom').value : 100; return '<div class="nav"><canvas id="navc" width="250" height="150"></canvas></div><div class="navz"><button class="ib sm" data-nz="out" title="Zoom out">' + V('minus') + '</button><input type="range" id="navzr" min="1" max="400" value="' + z + '"><b id="navzp">' + z + '%</b><button class="ib sm" data-nz="in" title="Zoom in">' + V('plus') + '</button></div>'; }
  var navTimer = 0;
  function drawNav() {
    var c = $('navc'); if (!c || !window.PL || !PL.renderPage) return; var p = pg(), k = Math.min(250 / p.w, 150 / p.h), w = Math.max(1, Math.round(p.w * k)), h = Math.max(1, Math.round(p.h * k));
    PL.renderPage(p, k, function (id) { return (P.IMG() || {})[id]; }).then(function (cv) { var cc = $('navc'); if (!cc) return; cc.width = w; cc.height = h; cc.getContext('2d').drawImage(cv, 0, 0); }).catch(function () { });
  }
  function libTab() {
    var cs = (X && X.comps) ? X.comps() : {}, ks = Object.keys(cs);
    return ks.length ? '<div class="libl">' + ks.map(function (k) { return '<button class="lib" data-lib="' + k + '"><span class="th t">' + V('component') + '</span><b>' + esc(cs[k].name) + '</b><small>' + Math.round(cs[k].w) + ' × ' + Math.round(cs[k].h) + '</small></button>'; }).join('') + '</div>' : '<p class="ihint" style="padding:6px">Components you make with the Components tool live here. Click one to place a copy!</p>';
  }
  function thumb(e) { if (e.type === 'adjust') return e.kind === 'clear' ? '<span class="th adjth"><i style="background:#1e1e21;border-style:dashed"></i></span>' : '<span class="th adjth"><i></i></span>'; if (e.type === 'text') return '<span class="th t">T</span>'; if (e.type === 'image') { var src = e.src || (P.IMG() || {})[e.img]; return '<span class="th" style="background-image:url(' + (src ? src : '') + ')"></span>'; } if (e.type === 'chip') { var f0 = (e.parts || []).filter(function (p) { return p.type === 'shape' && p.fill; })[0]; e = { fill: f0 ? f0.fill : null, stroke: null, shape: 'rect' }; } var f = e.fill; var bg = typeof f === 'string' ? f : f && (f.c1 || f.kind === 'pattern') ? window.PL.cssGrad(f, 100, 100) : 'transparent'; return '<span class="th" style="background:' + bg + ';' + (e.stroke && typeof e.stroke === 'string' ? 'box-shadow:inset 0 0 0 2px ' + e.stroke + ';' : '') + (e.shape === 'circle' ? 'border-radius:50%' : '') + '"></span>'; }
  var kindF = 'all', collapsedG = {}, lyAnchor = null;
  function kindOf(e) { return e.type === 'text' ? 'text' : e.type === 'image' ? 'image' : e.type === 'adjust' ? 'adjust' : e.shape === 'path' ? 'path' : 'shape'; }
  function nameOf(e) { return e.name ? String(e.name).slice(0, 40) : e.type === 'adjust' ? 'Adjustment' : e.type === 'text' ? (e.text || 'Text').replace(/\s+/g, ' ').slice(0, 26) : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : ((window.PL.SHAPES[e.shape] || {}).name || 'Shape'); }
  function row(e, ids, ind) { var dp = ind === true ? 1 : (+ind || 0); return '<div class="lyr' + (ids.indexOf(e.id) >= 0 ? ' on' : '') + (e.hidden ? ' hid' : '') + (dp ? ' ind' : '') + '"' + (dp ? ' style="margin-left:' + dp * 16 + 'px"' : '') + ' draggable="true" data-id="' + e.id + '"><button class="eye" data-hid title="Hide or show">' + V('eye') + '</button>' + (window.PallyErase ? PallyErase.box(e) : '') + thumb(e) + '<span class="nm">' + esc(nameOf(e)) + '</span>' + (window.PallyErase ? PallyErase.badge(e) : '') + '<button class="lk' + (e.locked ? ' on' : '') + '" data-lk title="Lock or unlock">' + V(e.locked ? 'lock' : 'lock-open') + '</button></div>'; }
  function layers() {
    var p = pg(), ids = P.sel(), e0 = sels()[0], list = p.els.slice().reverse(), seenG = {}, gi = 0;
    var h = '<div class="lyk"><label class="ifd"><i>Kind</i><select id="lykind">' + [['all', 'All'], ['shape', 'Shapes'], ['path', 'Paths'], ['text', 'Text'], ['image', 'Pictures'], ['adjust', 'Adjustments']].map(function (k) { return '<option value="' + k[0] + '"' + (kindF === k[0] ? ' selected' : '') + '>' + k[1] + '</option>'; }).join('') + '</select></label></div>';
    h += '<div class="lybar"><label class="ifd"><i>Blend</i><select data-k="blend"' + (e0 && e0.type !== 'adjust' ? '' : ' disabled') + '>' + ['normal', 'multiply', 'screen', 'overlay', 'darken', 'lighten', 'color-dodge', 'color-burn', 'hard-light', 'soft-light', 'difference', 'exclusion', 'hue', 'saturation', 'color', 'luminosity'].map(function (b) { return '<option' + (e0 && (e0.blend || 'normal') === b ? ' selected' : '') + '>' + b + '</option>'; }).join('') + '</select></label><label class="ifd"><i>Opacity</i><input type="number" data-k="opacity" value="' + (e0 ? Math.round((e0.opacity == null ? 1 : e0.opacity) * 100) : 100) + '"' + (e0 ? '' : ' disabled') + '><i>%</i></label></div>';
    h += '<div class="lylock"><span>Lock</span><button data-lockall class="' + (e0 && e0.locked ? 'on' : '') + '" title="Lock everything about the picked layers">' + V('lock') + '</button><button data-lockpos class="' + (e0 && e0.lockPos ? 'on' : '') + '" title="Lock the position only">' + V('move') + '</button></div><div class="ilist" id="lylist">';
    if (PL.gRepair) PL.gRepair(p);
    var folderIdx = 0;
    var folder = function (g, depth) {
      var mem = list.filter(function (x) { return PL.gHas(p, x, g); }), col = !!collapsedG[g], anyOn = mem.some(function (x) { return ids.indexOf(x.id) >= 0; }), nm = (p.gn && p.gn[g]) || ('Group ' + (++folderIdx)), out = '';
      out += '<div class="lyr fold' + (anyOn ? ' on' : '') + (mem.every(function (x) { return x.hidden; }) ? ' hid' : '') + '" draggable="true" style="margin-left:' + depth * 16 + 'px" data-g="' + g + '"><button class="eye" data-ghid title="Hide or show the group">' + V('eye') + '</button><button class="chev' + (col ? ' c' : '') + '" data-gcol title="Open or close"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg></button><span class="th t">' + V('folder') + '</span><span class="nm" data-gname><b>' + esc(nm) + '</b></span></div>';
      if (col) return out; var seen = {};
      mem.forEach(function (m) {
        if (m.g === g) { out += row(m, ids, depth + 1); return; }
        var c = PL.gChain(p, m), k = c.indexOf(g), child = k > 0 ? c[k - 1] : null; if (!child || seen[child]) return; seen[child] = 1; out += folder(child, depth + 1);
      });
      return out;
    };
    var rootSeen = {};
    list.forEach(function (e) {
      if (kindF !== 'all' && kindOf(e) !== kindF) return;
      if (e.g && kindF === 'all') { var o = PL.gOuter(p, e); if (rootSeen[o]) return; rootSeen[o] = 1; h += folder(o, 0); return; }
      h += row(e, ids, false);
    });
    h += '</div>' + (p.els.length ? '' : '<p class="ihint">Nothing on this page yet. Draw something with the tools on the left!</p>');
    h += '<div class="lyact"><button data-la="group" title="Group the picked layers">' + V('folder') + '</button><button data-la="fx" title="Layer Style (effects)">' + V('sparkles') + '</button><button data-la="adj" title="New adjustment layer">' + V('contrast') + '</button><button data-la="new" title="New rectangle">' + V('plus') + '</button><button data-la="dup" title="Duplicate">' + V('copy') + '</button><button data-la="del" title="Delete">' + V('trash') + '</button></div>';
    return h;
  }
  function pagesTab() {
    var d = P.doc(), p = pg(), bg = (p.bg && p.bg.t === 'solid') ? p.bg.c : '#ffffff', h = '<div class="ihd"><b>Pages</b><button class="iadd" id="ipadd" title="Add a page">' + V('plus') + '</button></div><div class="ilist">';
    d.pages.forEach(function (q, i) { h += '<div class="lyr pgrow' + (i === d.cur ? ' on' : '') + '" data-pg="' + i + '"><span class="th t">' + (i + 1) + '</span><span class="nm">Page ' + (i + 1) + '</span></div>'; });
    return h + '</div>' + section('Page', '<div class="irow">' + num('W', 'pw', p.w, true) + num('H', 'ph', p.h, true) + '<button class="imini" id="irs" title="Change the page size">Resize</button></div><div class="ifill" style="margin-top:8px"><input type="color" id="ibg" value="' + hex(bg) + '"><input type="text" id="ibgt" value="' + hex(bg).toUpperCase().slice(1) + '" maxlength="6">' + bgbtn(p) + '</div>') + (window.PallyProto ? PallyProto.panel(null) : '');
  }
  /* ---------- the three places ---------- */
  var work = $('work'), props = el('div', 'props'); props.id = 'props'; props.innerHTML = '<div class="pph"><b>Properties</b><span class="ppk"></span><button class="ppb" data-pc title="Collapse">' + V('minus') + '</button></div><div class="ppb2"></div>'; document.body.appendChild(props);
  var propsBody = props.querySelector('.ppb2'), propsKind = props.querySelector('.ppk');
  box.innerHTML = '<section class="pn" id="pnsw"><div class="itabs"><button data-st="swatches">Swatches</button><button data-st="color">Color</button><button data-st="navigator">Navigator</button><button data-st="libraries">Libraries</button><i class="tab-ind"></i></div><div class="ibody"></div></section><section class="pn grow" id="pnly"><div class="itabs"><button data-lt="layers">Layers</button><button data-lt="pages">Pages</button><i class="tab-ind"></i></div><div class="ibody"></div></section>';
  var swBox = box.querySelector('#pnsw'), lyBox = box.querySelector('#pnly');
  function ind(panel) { var t = panel.querySelector('.itabs'), i = t.querySelector('.tab-ind'), b = t.querySelector('button.on'); if (b) { i.style.width = b.offsetWidth + 'px'; i.style.transform = 'translateX(' + b.offsetLeft + 'px)'; } }
  var collapsed = false; try { collapsed = localStorage.getItem('pally_props_collapsed') === '1'; } catch (e) { }
  function renderProps() { var has = sels().length > 0; props.classList.toggle('show', has); props.classList.toggle('collapsed', collapsed); if (has) { var l = sels(), e = l[0]; propsKind.textContent = l.length > 1 ? l.length + ' things' : e.type === 'adjust' ? 'Adjustment' : e.type === 'text' ? 'Text' : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : 'Shape'; propsBody.innerHTML = design().replace(/<div class="ihead">.*?<\/div>/, ''); wire(props); } }
  function renderSw() { swBox.querySelectorAll('[data-st]').forEach(function (b) { b.classList.toggle('on', b.dataset.st === swTab); }); swBox.querySelector('.ibody').innerHTML = swTab === 'swatches' ? swatches() : swTab === 'color' ? colorTab() : swTab === 'navigator' ? navTab() : libTab(); ind(swBox); wireSw(); }
  function renderLy() { lyBox.querySelectorAll('[data-lt]').forEach(function (b) { b.classList.toggle('on', b.dataset.lt === lyTab); }); lyBox.querySelector('.ibody').innerHTML = lyTab === 'layers' ? layers() : pagesTab(); ind(lyBox); wire(lyBox); wireLy(); }
  var dtab = el('div', 'doctab'); if (work) work.appendChild(dtab); var zi = el('span', 'zinfo'); var zb = $('zoombar'); if (zb) zb.appendChild(zi);
  function render() { renderProps(); renderSw(); renderLy(); var d = P.doc(), p = pg(); dtab.innerHTML = esc(d.name || 'Untitled design') + ' <i>' + (p.wb ? 'Whiteboard' : p.sl ? 'Slide ' + (d.cur + 1) + ' of ' + d.pages.length : p.w + ' × ' + p.h) + '</i>'; zi.textContent = p.wb ? 'Whiteboard · endless canvas' : p.w + ' × ' + p.h + ' px · ' + (p.sl ? 'Slide ' : 'Page ') + (d.cur + 1) + ' of ' + d.pages.length; lastSig = sig(); }
  swBox.querySelectorAll('[data-st]').forEach(function (b) { b.onclick = function () { swTab = b.dataset.st; renderSw(); }; });
  lyBox.querySelectorAll('[data-lt]').forEach(function (b) { b.onclick = function () { lyTab = b.dataset.lt; renderLy(); }; });
  props.querySelector('[data-pc]').onclick = function () { collapsed = !collapsed; props.classList.toggle('collapsed', collapsed); try { localStorage.setItem('pally_props_collapsed', collapsed ? '1' : '0'); } catch (e) { } };
  // drag the panel by its header: anywhere in the window, on top of the menus too
  (function () {
    var h = props.querySelector('.pph'), pos = null; try { pos = JSON.parse(localStorage.getItem('pally_props_pos2') || 'null'); } catch (e) { }
    function clamp() { var r = props.getBoundingClientRect(), x = Math.max(6, Math.min(innerWidth - Math.min(r.width, 300) - 6, r.left)), y = Math.max(6, Math.min(innerHeight - 50, r.top)); props.style.left = x + 'px'; props.style.top = y + 'px'; }
    function home() { var w = work ? work.getBoundingClientRect() : { right: innerWidth, top: 120 }; props.style.left = Math.max(6, w.right - 300 - 64) + 'px'; props.style.top = (w.top + 52) + 'px'; }
    if (pos) { props.style.left = pos.x + 'px'; props.style.top = pos.y + 'px'; } else home(); props.style.right = 'auto'; setTimeout(clamp, 0); window.addEventListener('resize', function () { if (!pos) home(); clamp(); });
    h.onpointerdown = function (ev) { if (ev.target.closest('button')) return; var r = props.getBoundingClientRect(), ox = ev.clientX - r.left, oy = ev.clientY - r.top; h.setPointerCapture(ev.pointerId); props.classList.add('drag');
      h.onpointermove = function (e) { props.style.left = Math.max(6, Math.min(innerWidth - r.width - 6, e.clientX - ox)) + 'px'; props.style.top = Math.max(6, Math.min(innerHeight - 50, e.clientY - oy)) + 'px'; };
      h.onpointerup = function () { h.onpointermove = null; props.classList.remove('drag'); pos = { x: parseInt(props.style.left, 10), y: parseInt(props.style.top, 10) }; try { localStorage.setItem('pally_props_pos2', JSON.stringify(pos)); } catch (e) { } }; };
    h.ondblclick = function () { pos = null; try { localStorage.removeItem('pally_props_pos2'); } catch (e) { } home(); };
  })();
  function wireSw() {
    swBox.querySelectorAll('[data-sw]').forEach(function (b) { b.onclick = function () { setColor(b.dataset.sw); }; });
    swBox.querySelectorAll('[data-lib]').forEach(function (b) { b.onclick = function () { var c = X.comps()[b.dataset.lib], p = pg(); X.place(b.dataset.lib, { x: Math.round(p.w / 2 - c.w / 2), y: Math.round(p.h / 2 - c.h / 2) }); }; });
    var zr = $('navzr'); if (zr) { var zz = $('zoom'); zr.oninput = function () { if (zz) { zz.value = zr.value; zz.dispatchEvent(new Event('input', { bubbles: true })); } $('navzp').textContent = zr.value + '%'; }; swBox.querySelectorAll('[data-nz]').forEach(function (b) { b.onclick = function () { var bt = $(b.dataset.nz === 'in' ? 'zin' : 'zout'); if (bt) bt.click(); setTimeout(function () { var v = zz ? zz.value : 100; zr.value = v; $('navzp').textContent = Math.round(v) + '%'; }, 60); }; }); drawNav(); }
    var add = swBox.querySelector('[data-swadd]'); if (add) add.onclick = function () { var c = curColor(), d = P.doc(); d.colorStyles = d.colorStyles || []; if (d.colorStyles.indexOf(c) < 0 && DEF.indexOf(c) < 0) d.colorStyles.push(c); P.commit(); renderSw(); };
    var rg = swBox.querySelectorAll('[data-hsl]'); rg.forEach(function (r) { r.oninput = function () { var v = []; rg.forEach(function (x) { v.push(+x.value); }); rg.forEach(function (x) { x.style.setProperty('--h', v[0]); x.nextSibling.textContent = x.value; }); var c = fromHsl(v[0], v[1], v[2]); var he = swBox.querySelector('[data-hexin]'), pk = swBox.querySelector('[data-pick]'); if (he) he.value = c.toUpperCase().slice(1); if (pk) pk.value = c; setColor(c); }; });
    var pk = swBox.querySelector('[data-pick]'); if (pk) pk.oninput = function () { setColor(pk.value); };
    var he = swBox.querySelector('[data-hexin]'); if (he) he.onchange = function () { var v = he.value.replace('#', ''); if (/^[0-9a-f]{6}$/i.test(v)) { setColor('#' + v); renderSw(); } };
  }
  function adjMenu(anchor) {
    if (!X || !X.open) return; X.open(anchor, '<h5>New adjustment layer</h5><div class="pro-list">' + PL.ADJLIST.map(function (k) { return '<button data-adj="' + k + '"><i></i>' + PL.ADJ[k].name + '</button>'; }).join('') + '<button data-adj="clear"><i style="background:#8a8a92"></i>Clear<small>stops effects above</small></button></div><p class="pro-none">With layers picked, the adjustment changes only those layers. With nothing picked it changes everything below it, never the page background. A Clear layer stops adjustments above it from reaching the layers under it!</p>', function (pp) { pp.querySelectorAll('[data-adj]').forEach(function (b) { b.onclick = function () { addAdjust(b.dataset.adj); X.closePop(); }; }); });
  }
  function addAdjust(kind) {
    var p = pg(), e = PL.adjNew(kind, p), ids = P.sel().filter(function (id) { var x = p.els.filter(function (q) { return q.id === id; })[0]; return x && x.type !== 'adjust'; }), at = p.els.length;
    if (ids.length) { var i = Math.max.apply(0, ids.map(function (id) { return p.els.map(function (x) { return x.id; }).indexOf(id); })); if (i >= 0) at = i + 1; if (kind !== 'clear') { e.apply = 'pick'; e.pick = ids.slice(); } }
    p.els.splice(at, 0, e); P.drawPage(); P.select([e.id]); P.commit(); render();
  }
  window.PallyAdjustAdd = addAdjust; window.PallyAdjustMenu = adjMenu;
  function wireLy() {
    lyBox.querySelectorAll('[data-ecb]').forEach(function (c) { var w = c.closest('.ecb'); ['click', 'mousedown', 'pointerdown', 'dragstart'].forEach(function (t) { w.addEventListener(t, function (ev) { ev.stopPropagation(); }); }); c.onchange = function () { PallyErase.toggle(c.dataset.ecb, c.checked); }; });
    var ks = lyBox.querySelector('#lykind'); if (ks) ks.onchange = function () { kindF = ks.value; renderLy(); };
    lyBox.querySelectorAll('[data-la]').forEach(function (b) { b.onclick = function () { var a = b.dataset.la; if (a === 'adj') adjMenu(b); else if (a === 'fx') { if (window.PallyLayerStyle) PallyLayerStyle(); } else if (a === 'group') { var l = sels(); if (l.length < 2) { X.toast('Pick two or more layers to group them!'); return; } PL.groupEls(pg(), l); PL.gNormalize(pg()); P.drawPage(); P.commit(); render(); } else if (a === 'new') { P.addShape('rect'); } else if (a === 'dup') document.dispatchEvent(new KeyboardEvent('keydown', { key: 'd', ctrlKey: true, bubbles: true })); else if (a === 'del') document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Delete', bubbles: true })); }; });
    lyBox.querySelectorAll('[data-lockall]').forEach(function (b) { b.onclick = function () { var l = sels(), to = !l.every(function (e) { return e.locked; }); l.forEach(function (e) { e.locked = to; }); P.drawPage(); P.commit(); render(); }; });
    lyBox.querySelectorAll('[data-lockpos]').forEach(function (b) { b.onclick = function () { var l = sels(), to = !l.every(function (e) { return e.lockPos; }); l.forEach(function (e) { e.lockPos = to; }); P.commit(); render(); }; });
    lyBox.querySelectorAll('.fold').forEach(function (r) { r.onclick = function (ev) {
      var g = r.dataset.g, p = pg(); if (ev.target.closest('[data-gcol]')) { collapsedG[g] = !collapsedG[g]; renderLy(); return; }
      var l = PL.gMembers(p, g); if (ev.target.closest('[data-ghid]')) { var to = !l.every(function (x) { return x.hidden; }); l.forEach(function (x) { x.hidden = to; }); P.drawPage(); P.commit(); render(); return; }
      var ids = l.map(function (x) { return x.id; }), cur = P.sel(); P.select(ev.shiftKey || ev.ctrlKey || ev.metaKey ? cur.concat(ids.filter(function (i) { return cur.indexOf(i) < 0; })) : ids);
    }; });
    wireRename(lyBox);
    var list = lyBox.querySelector('#lylist'); if (!list) return; var drag = null;
    var zone = function (r, ev) { var rc = r.getBoundingClientRect(), y = (ev.clientY - rc.top) / rc.height; return y < 0.25 ? 't' : y > 0.75 ? 'b' : 'in'; };
    var clearOver = function () { list.querySelectorAll('.lyr').forEach(function (x) { x.classList.remove('over-t', 'over-b', 'over-in'); }); };
    list.querySelectorAll('.lyr').forEach(function (r) {
      r.ondragstart = function (ev) { drag = r.dataset.g ? { g: r.dataset.g } : { id: r.dataset.id }; r.classList.add('dragging'); ev.dataTransfer.effectAllowed = 'move'; try { ev.dataTransfer.setData('text/plain', r.dataset.g || r.dataset.id); } catch (e) { } };
      r.ondragend = function () { r.classList.remove('dragging'); clearOver(); drag = null; };
      r.ondragover = function (ev) { ev.preventDefault(); var z = zone(r, ev); r.classList.toggle('over-t', z === 't'); r.classList.toggle('over-b', z === 'b'); r.classList.toggle('over-in', z === 'in'); };
      r.ondragleave = function () { r.classList.remove('over-t', 'over-b', 'over-in'); };
      r.ondrop = function (ev) { ev.preventDefault(); var z = zone(r, ev); clearOver(); if (!drag) return; var d = drag; drag = null; layerDrop(d, r.dataset.g ? { g: r.dataset.g } : { id: r.dataset.id }, z); };
    });
  }
  /* drag and drop in the layer list: beside a row reorders (and joins that row's group), onto the middle of a group puts it inside, onto the middle of a layer makes a group of the two */
  function layerDrop(d, t, z) {
    var p = pg(), byId = function (id) { return p.els.filter(function (x) { return x.id === id; })[0]; }; p.gp = p.gp || {}; p.gn = p.gn || {};
    var dragEls = d.g ? PL.gMembers(p, d.g) : [byId(d.id)].filter(Boolean); if (!dragEls.length) return;
    var tEls = t.g ? PL.gMembers(p, t.g) : [byId(t.id)].filter(Boolean); if (!tEls.length) return;
    var inside = function (g, of) { var n = 0; while (g && n++ < 60) { if (g === of) return true; g = p.gp[g]; } return false; };
    if (d.g && (d.g === t.g || (t.g && inside(t.g, d.g)))) { if (z === 'in') return; }
    if (!d.g && t.id === d.id) return; if (d.g && !t.g && dragEls.indexOf(tEls[0]) >= 0) return;
    if (d.g && t.id && PL.gHas(p, tEls[0], d.g)) return;
    /* where the dragged thing belongs afterwards: a group it moves into (or the group of the row it lands beside) */
    var joinG = null, makeNew = false;
    if (z === 'in') { if (t.g) joinG = t.g; else if (tEls[0].g) joinG = tEls[0].g; else makeNew = true; } else { joinG = t.g ? p.gp[t.g] || null : tEls[0].g || null; }
    if (joinG && d.g && inside(joinG, d.g)) return;
    /* the stack: take the dragged elements out, put them back next to the target (list is top first, so "above" means after in the array) */
    p.els = p.els.filter(function (x) { return dragEls.indexOf(x) < 0; });
    var tIdx = tEls.map(function (x) { return p.els.indexOf(x); }).filter(function (i) { return i >= 0; }), lo = Math.min.apply(null, tIdx), hi = Math.max.apply(null, tIdx), at = z === 't' ? hi + 1 : z === 'b' ? lo : hi + 1;
    p.els.splice(at, 0, ...dragEls);
    if (makeNew) { var G = PL.uid(); tEls.forEach(function (x) { if (!x.g) x.g = G; }); if (d.g) p.gp[d.g] = G; else dragEls[0].g = G; }
    else if (d.g) { if (joinG) p.gp[d.g] = joinG; else delete p.gp[d.g]; }
    else { if (joinG) dragEls[0].g = joinG; else delete dragEls[0].g; }
    PL.gNormalize(p); P.drawPage(); P.select(dragEls.map(function (x) { return x.id; })); P.commit(); renderLy();
  }
  /* double-click a name to change it */
  function wireRename(box) {
    box.querySelectorAll('.lyr:not(.pgrow) .nm').forEach(function (nm) {
      nm.ondblclick = function (ev) {
        ev.stopPropagation(); ev.preventDefault(); var r = nm.closest('.lyr'), g = r.dataset.g, p = pg(), e = g ? null : p.els.filter(function (x) { return x.id === r.dataset.id; })[0]; if (!g && !e) return;
        var cur = g ? ((p.gn && p.gn[g]) || nm.textContent) : nameOf(e), inp = document.createElement('input'); inp.type = 'text'; inp.className = 'lyrename'; inp.value = cur; inp.maxLength = 60; r.draggable = false; nm.textContent = ''; nm.appendChild(inp); inp.focus(); inp.select(); var done = false;
        var finish = function (ok) {
          if (done) return; done = true; var v = inp.value.trim().slice(0, 60);
          if (ok) { if (g) { p.gn = p.gn || {}; if (v) p.gn[g] = v; else delete p.gn[g]; } else if (v && v !== nameOf(e)) e.name = v; else if (!v) delete e.name; P.commit(); }
          renderLy();
        };
        inp.onkeydown = function (k) { k.stopPropagation(); if (k.key === 'Enter') finish(true); else if (k.key === 'Escape') finish(false); };
        inp.onblur = function () { finish(true); }; inp.onclick = function (k) { k.stopPropagation(); }; inp.ondblclick = function (k) { k.stopPropagation(); }; inp.onmousedown = function (k) { k.stopPropagation(); };
      };
    });
  }
  function alignSel(a) { var l = sels(), p = pg(); if (!l.length) return; var bb = l.length > 1 ? { x: Math.min.apply(0, l.map(function (q) { return q.x; })), y: Math.min.apply(0, l.map(function (q) { return q.y; })), x2: Math.max.apply(0, l.map(function (q) { return q.x + q.w; })), y2: Math.max.apply(0, l.map(function (q) { return q.y + q.h; })) } : { x: 0, y: 0, x2: p.w, y2: p.h }; l.forEach(function (e) { if (a === 'l') e.x = bb.x; if (a === 'c') e.x = Math.round((bb.x + bb.x2) / 2 - e.w / 2); if (a === 'r') e.x = bb.x2 - e.w; if (a === 't') e.y = bb.y; if (a === 'm') e.y = Math.round((bb.y + bb.y2) / 2 - e.h / 2); if (a === 'b') e.y = bb.y2 - e.h; }); P.drawPage(); P.select(P.sel()); P.commit(); render(); }
  function wire(box) {
    var ae = function () { return sels()[0]; };
    box.querySelectorAll('[data-adr]').forEach(function (r) { r.oninput = function () { var o = {}; o[r.dataset.adr] = +r.value; apply2(o, true); var n = box.querySelector('[data-adn="' + r.dataset.adr + '"]'); if (n) n.value = r.value; }; r.onchange = function () { P.commit(); }; });
    box.querySelectorAll('[data-adn]').forEach(function (n) { n.onchange = function () { var o = {}; o[n.dataset.adn] = +n.value; apply2(o); var r = box.querySelector('[data-adr="' + n.dataset.adn + '"]'); if (r) r.value = n.value; }; });
    box.querySelectorAll('[data-adc]').forEach(function (c) { c.onchange = function () { var o = {}; o[c.dataset.adc] = c.checked; apply2(o); }; });
    var av = box.querySelector('[data-adv]'); if (av) av.onchange = function () { apply2({ hidden: !av.checked }); };
    var aa = box.querySelector('[data-adapp]'); if (aa) aa.onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; var o = { apply: b.dataset.v }; if (b.dataset.v === 'pick' && !(ae().pick || []).length) { var pp = pg(), at = pp.els.indexOf(ae()); o.pick = pp.els.slice(0, at).filter(function (x) { return x.type !== 'adjust'; }).slice(-1).map(function (x) { return x.id; }); } apply2(o); render(); };
    box.querySelectorAll('[data-adpk]').forEach(function (c) { c.onchange = function () { var e = ae(), pk = (e.pick || []).slice(), i = pk.indexOf(c.dataset.adpk); if (c.checked && i < 0) pk.push(c.dataset.adpk); if (!c.checked && i >= 0) pk.splice(i, 1); apply2({ pick: pk }); }; });
    var ap = box.querySelector('[data-adp]'); if (ap) ap.onchange = function () { var p = PRESETS_HS[+ap.value][1]; if (p) { apply2(p); render(); } };
    var asv = box.querySelector('[data-adsave]'); if (asv) asv.onclick = function () { var e = ae(); PRESETS_HS.push(['Preset ' + PRESETS_HS.length, { hue: e.hue, sat: e.sat, light: e.light }]); X && X.toast && X.toast('Preset saved!'); render(); };
    box.querySelectorAll('input[type=number][data-k], select[data-k]').forEach(function (i) {
      i.onchange = function () { var k = i.dataset.k, v = i.tagName === 'SELECT' ? i.value : +i.value; if (i.tagName !== 'SELECT' && isNaN(v)) return; var o = {}; if (k === 'opacity') o.opacity = Math.max(0, Math.min(1, v / 100)); else if (k === 'w' || k === 'h') o[k] = Math.max(1, v); else if (k === 'sw' || k === 'radius' || k === 'size') o[k] = Math.max(0, v); else if (k === 'bgblur') o[k] = Math.max(0, Math.min(100, v)); else if (k === 'bgtinta') o[k] = Math.max(0, Math.min(100, v)); else o[k] = v; apply(o); };
    });
    box.querySelectorAll('[data-bg]').forEach(function (i) {
      var kind = i.dataset.bg, set = function (quiet) {
        var e = sels()[0], patch = {}, v = i.value; if (!e) return;
        if (kind === 'blur') patch.blur = Math.max(0, Math.min(100, +v || 0)); else if (kind === 'tinto') patch.tinto = Math.max(0, Math.min(100, +v || 0)) / 100;
        else if (kind === 'tintc') patch.tintc = hex(v); else { var t = v.trim().replace('#', ''); if (!/^[0-9a-f]{6}$/i.test(t)) return; patch.tintc = '#' + t.toLowerCase(); }
        if (kind === 'blur' && !patch.blur && !PL.bgOf(e).blurFx) return; P.setProps({ fxs: PL.bgSet(e, patch) }, !!quiet);
      };
      i.oninput = function () { set(true); }; i.onchange = function () { set(false); if (kind === 'tintt') render(); };
    });
    box.querySelectorAll('[data-c]').forEach(function (c) { c.oninput = function () { var o = {}, full = window.PallyColor ? PallyColor.val(c) : c.value; o[c.dataset.c] = full; apply(o); var t = box.querySelector('[data-ct=' + c.dataset.c + ']'); if (t) t.value = ftxt(full); }; });
    box.querySelectorAll('[data-ct]').forEach(function (t) { t.onchange = function () { var v = t.value.trim().replace('#', ''), o = {}; if (!v) o[t.dataset.ct] = null; else if (/^[0-9a-f]{6}([0-9a-f]{2})?$/i.test(v)) o[t.dataset.ct] = '#' + v.toLowerCase(); else return; apply(o); render(); }; });
    var nf = box.querySelector('[data-nofill]'); if (nf) nf.onclick = function () { apply({ fill: null }); render(); };
    box.querySelectorAll('[data-gp]').forEach(function (g) { g.onclick = function () { if (window.PallyGradPop) PallyGradPop(g); }; });
    var st2 = box.querySelector('[data-solid-t]'); if (st2) st2.onclick = function () { apply({ color: '#ffffff' }); render(); };
    var so = box.querySelector('[data-solid]'); if (so) so.onclick = function () { apply({ fill: '#ff8a1f' }); render(); };
    box.querySelectorAll('[data-tg]').forEach(function (b) { b.onclick = function () { var o = {}, e = sels()[0]; o[b.dataset.tg] = !e[b.dataset.tg]; apply(o); render(); }; });
    box.querySelectorAll('[data-ta]').forEach(function (b) { b.onclick = function () { apply({ align: b.dataset.ta }); render(); }; });
    box.querySelectorAll('[data-fl]').forEach(function (b) { b.onclick = function () { var e = sels()[0], o = {}; if (b.dataset.fl === 'x') o.flipX = !e.flipX; else o.flipY = !e.flipY; apply(o); }; });
    var sh = box.querySelector('[data-sh]'); if (sh) sh.onclick = function () { var e = sels()[0]; apply({ shadow: e.shadow ? null : { x: 0, y: 10, b: 28, c: 'rgba(0,0,0,.35)' } }); render(); };
    box.querySelectorAll('[data-al]').forEach(function (b) { b.onclick = function () { alignSel(b.dataset.al); }; });
    // (alignment lives in alignSel, shared with the options bar)
    var rmb = box.querySelector('[data-rmbg]'); if (rmb) rmb.onclick = function () { if (window.Palette && window.Palette.removeBg) window.Palette.removeBg(); };
    var rsb = box.querySelector('[data-restorebg]'); if (rsb) rsb.onclick = function () { if (window.Palette && window.Palette.restoreOriginal) window.Palette.restoreOriginal(); };
    var stkSet = function (fn) { var l = sels(); l.forEach(function (o) { var fx = (o.fxs || []).slice(), at = -1; fx.forEach(function (f, q) { if (f.k === 'outline') at = q; }); fn(fx, at); o.fxs = fx; }); P.drawPage(); P.commit(); P.select(l.map(function (o) { return o.id; })); };
    var stA = box.querySelector('[data-stk-add]'); if (stA) stA.onclick = function () { stkSet(function (fx, at) { if (at < 0) { var n = PL.fxNew('outline'); n.c = '#000000'; n.w = 6; fx.push(n); } }); };
    var stO = box.querySelector('[data-stk-off]'); if (stO) stO.onclick = function () { stkSet(function (fx, at) { if (at >= 0) fx.splice(at, 1); }); };
    box.querySelectorAll('[data-stk]').forEach(function (inp) { inp.onchange = function () { var key = inp.dataset.stk, v = key === 'w' ? Math.max(0, Math.min(80, +inp.value || 0)) : inp.value; stkSet(function (fx, at) { if (at >= 0) { fx[at] = Object.assign({}, fx[at]); fx[at][key] = v; } }); }; });
    var wpe = box.querySelector('[data-warp-edit]'); if (wpe) wpe.onclick = function () { if (window.PallyWarp) PallyWarp.start(sels()[0]); };
    var wpc = box.querySelector('[data-warp-clear]'); if (wpc) wpc.onclick = function () { var l = sels(); l.forEach(function (o) { delete o.warp; }); P.drawPage(); P.commit(); P.select(l.map(function (o) { return o.id; })); };
    var ofx = box.querySelector('[data-openfx]'); if (ofx) ofx.onclick = function () { var b = document.querySelector('#rail button[title=Effects]'); if (b) b.click(); };
    var rs = $('irs'); if (rs) rs.onclick = function () { $('resize').click(); };
    document.querySelectorAll('[data-bgp]').forEach(function (b) { b.onclick = function () { if (window.PallyBgPop) PallyBgPop(b); }; });
    var bg = $('ibg'); if (bg) bg.oninput = function () { var full = window.PallyColor ? PallyColor.val(bg) : bg.value; pg().bg = { t: 'solid', c: full }; P.drawPage(); $('ibgt').value = ftxt(full); }; if (bg) bg.onchange = function () { P.commit(); };
    var bt = $('ibgt'); if (bt) bt.onchange = function () { var v = bt.value.replace('#', ''); if (/^[0-9a-f]{6}([0-9a-f]{2})?$/i.test(v)) { pg().bg = { t: 'solid', c: '#' + v.toLowerCase() }; P.drawPage(); P.commit(); render(); } };
    box.querySelectorAll('[data-pg]').forEach(function (r) { r.onclick = function () { var b = $('pages').querySelectorAll('.pg')[+r.dataset.pg]; if (b) b.click(); setTimeout(render, 80); }; });
    var pa = $('ipadd'); if (pa) pa.onclick = function () { var b = $('pages').querySelector('.addpg'); if (b) b.click(); setTimeout(render, 120); };
    box.querySelectorAll('.lyr:not(.pgrow):not(.fold)').forEach(function (r) {
      r.onclick = function (ev) {
        var id = r.dataset.id; if (ev.target.closest('[data-hid],[data-lk],.lyrename')) return; var cur = P.sel();
        var anc0 = lyAnchor && lyBox.querySelector('.lyr[data-id="' + lyAnchor + '"]') ? lyAnchor : cur[cur.length - 1]; if (ev.shiftKey && anc0 && anc0 !== id) { /* every layer between the last one you clicked and this one, as the list shows them */
          var rows = [].map.call(lyBox.querySelectorAll('.lyr:not(.pgrow):not(.fold)'), function (x) { return x.dataset.id; }), a = rows.indexOf(anc0), b = rows.indexOf(id);
          if (a >= 0 && b >= 0) { var rng = rows.slice(Math.min(a, b), Math.max(a, b) + 1); P.select(ev.ctrlKey || ev.metaKey ? cur.concat(rng.filter(function (x) { return cur.indexOf(x) < 0; })) : rng); return; }
        }
        if (ev.ctrlKey || ev.metaKey || ev.shiftKey) { lyAnchor = id; P.select(cur.indexOf(id) >= 0 ? cur.filter(function (x) { return x !== id; }) : cur.concat(id)); return; }
        lyAnchor = id; P.select([id]);
      };
      r.querySelector('[data-hid]').onclick = function (ev) { ev.stopPropagation(); var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.hidden = !e.hidden; P.drawPage(); P.commit(); render(); };
      r.querySelector('[data-lk]').onclick = function (ev) { ev.stopPropagation(); var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.locked = !e.locked; P.drawPage(); P.commit(); render(); };
    });
    box.querySelectorAll('.isw i').forEach(function (i) { i.onclick = function () { /* page palette: just copies */ navigator.clipboard && navigator.clipboard.writeText(i.title); }; });    if (window.PallyProto) PallyProto.bind(box, render);
  }
  var draggingUI = false; document.addEventListener('pointerdown', function (e) { if (e.target.closest && e.target.closest('.props input[type=range], #insp input[type=range], .cpb')) draggingUI = true; }, true); document.addEventListener('pointerup', function () { setTimeout(function () { draggingUI = false; }, 60); }, true);
  setInterval(function () { var a = document.activeElement; if (draggingUI || (a && (props.contains(a) || box.contains(a)) && /^(INPUT|SELECT)$/.test(a.tagName))) return; var s; try { s = sig(); } catch (e) { return; } if (s !== lastSig) { lastSig = s; try { render(); } catch (err) { if (window.console) console.error(err); } if (swTab === 'navigator') { clearTimeout(navTimer); navTimer = setTimeout(drawNav, 350); } } }, 180);

  /* ---------- the strip at the right edge of the canvas: Properties, Adjustments, Character, Paragraph ---------- */
  var strip = el('div', 'rstrip'); if (work) work.appendChild(strip);
  function sbtn(icon, title, fn) { var b = el('button', '', V(icon)); b.type = 'button'; b.title = title; b.onclick = function (e) { e.stopPropagation(); fn(b); }; strip.appendChild(b); return b; }
  var closedProps = false; try { closedProps = localStorage.getItem('pally_props_closed') === '1'; } catch (e) { }
  props.classList.toggle('closed', closedProps);
  var pb = sbtn('settings', 'Properties', function (b) { closedProps = !closedProps; props.classList.toggle('closed', closedProps); b.classList.toggle('on', !closedProps); try { localStorage.setItem('pally_props_closed', closedProps ? '1' : '0'); } catch (e) { } }); pb.classList.toggle('on', !closedProps);
  sbtn('contrast', 'Adjustments', function (b) { adjMenu(b); });
  function texts() { return sels().filter(function (e) { return e.type === 'text'; }); }
  function setT(o, quiet) { texts().forEach(function (e) { Object.keys(o).forEach(function (k) { e[k] = o[k]; }); }); P.drawPage(); P.select(P.sel()); if (!quiet) P.commit(); }
  sbtn('type', 'Character', function (b) {
    var t = texts(); if (!t.length) { X.toast('Pick some text first!'); return; } var e = t[0], fonts = (window.PL.FONTS || []).map(function (f) { return f[0]; });
    X.open(b, '<h5>Character</h5><label>Font<select id="chf">' + fonts.map(function (f) { return '<option' + (e.font === f ? ' selected' : '') + '>' + f + '</option>'; }).join('') + '</select></label><label>Size<input type="number" id="chs" value="' + Math.round(e.size) + '"></label><div class="pro-row"><button id="chb" class="' + (e.bold ? 'on' : '') + '"><b>B</b></button><button id="chi" class="' + (e.italic ? 'on' : '') + '"><i>I</i></button><button id="chu" class="' + (e.upper ? 'on' : '') + '">AA</button></div><label>Color<input type="color" id="chc" value="' + hex(e.color) + '"></label>', function (p) {
      p.querySelector('#chf').onchange = function (ev) { setT({ font: ev.target.value }); }; p.querySelector('#chs').onchange = function (ev) { setT({ size: Math.max(4, +ev.target.value || 16) }); };
      [['chb', 'bold'], ['chi', 'italic'], ['chu', 'upper']].forEach(function (k) { p.querySelector('#' + k[0]).onclick = function (ev) { var on = !texts()[0][k[1]]; setT((function () { var o = {}; o[k[1]] = on; return o; })()); ev.currentTarget.classList.toggle('on', on); }; });
      p.querySelector('#chc').oninput = function (ev) { setT({ color: ev.target.value }, true); }; p.querySelector('#chc').onchange = function () { P.commit(); };
    });
  });
  sbtn('scroll-text', 'Paragraph', function (b) {
    var t = texts(); if (!t.length) { X.toast('Pick some text first!'); return; } var e = t[0];
    X.open(b, '<h5>Paragraph</h5><div class="pro-seg" id="pal">' + ['left', 'center', 'right'].map(function (a) { return '<button data-v="' + a + '"' + ((e.align || 'left') === a ? ' class="on"' : '') + '>' + a[0].toUpperCase() + a.slice(1) + '</button>'; }).join('') + '</div><label>Line height<input type="number" id="pal2" step="0.1" min="0.6" max="3" value="' + (e.lh || 1.2) + '"></label>', function (p) {
      p.querySelector('#pal').onclick = function (ev) { var bt = ev.target.closest('button'); if (!bt) return; p.querySelectorAll('#pal button').forEach(function (x) { x.classList.toggle('on', x === bt); }); setT({ align: bt.dataset.v }); }; p.querySelector('#pal2').onchange = function (ev) { setT({ lh: Math.max(0.6, +ev.target.value || 1.2) }); };
    });
  });
  var sh = document.getElementById('sharebtn'); if (sh) { var sp = sh.querySelector('span[data-i]'); if (sp) sp.innerHTML = V('users'); }
  render();
  window.PallyInspector = { render: render, align: alignSel, showLayers: function () { lyTab = 'layers'; renderLy(); } };
})();
