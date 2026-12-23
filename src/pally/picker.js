/* Pally color picker (Unlicense / CC0): HSVA. A saturation and brightness square, a hue slider, an alpha (transparency) slider, a hex box that takes #RRGGBB or #RRGGBBAA, H S V A number boxes,
   an eyedropper, the colors used in the design and the default colors.
   PallyPicker.build(container, color, onChange(color, committed), { doc: [colors], palette: [colors], alpha: true })
   A color is written "#rrggbb" when it is solid and "#rrggbbaa" when it is see-through (the last two digits are the alpha). PallyPicker.parse() also reads rgb(), rgba() and short hex. */
(function () {
  'use strict';
  var PP = window.PallyPicker = {};
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
  var h2 = function (n) { return ('0' + Math.round(clamp(n, 0, 255)).toString(16)).slice(-2); };
  // any CSS-ish color -> { r, g, b, a } (a is 0 to 1), or null
  function parse(c) {
    c = String(c == null ? '' : c).trim().toLowerCase(); var m;
    if ((m = /^#([0-9a-f]{3,4})$/.exec(c))) { var s = m[1].split('').map(function (x) { return x + x; }).join(''); return { r: parseInt(s.slice(0, 2), 16), g: parseInt(s.slice(2, 4), 16), b: parseInt(s.slice(4, 6), 16), a: s.length > 6 ? parseInt(s.slice(6, 8), 16) / 255 : 1 }; }
    if ((m = /^#([0-9a-f]{6})([0-9a-f]{2})?$/.exec(c))) { var n = parseInt(m[1], 16); return { r: n >> 16, g: n >> 8 & 255, b: n & 255, a: m[2] ? parseInt(m[2], 16) / 255 : 1 }; }
    if ((m = /^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+)(%?))?\s*\)$/.exec(c))) return { r: +m[1], g: +m[2], b: +m[3], a: m[4] == null ? 1 : clamp(m[5] ? +m[4] / 100 : +m[4], 0, 1) };
    return null;
  }
  function fmt(r, g, b, a) { return '#' + h2(r) + h2(g) + h2(b) + (a == null || a >= 0.996 ? '' : h2(a * 255)); }
  function rgbToHsv(r, g, b) { r /= 255; g /= 255; b /= 255; var mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn, h = 0; if (d) { if (mx === r) h = ((g - b) / d) % 6; else if (mx === g) h = (b - r) / d + 2; else h = (r - g) / d + 4; h *= 60; if (h < 0) h += 360; } return [h, mx ? d / mx : 0, mx]; }
  function hsvToRgb(h, s, v) { var c = v * s, x = c * (1 - Math.abs((h / 60) % 2 - 1)), m = v - c, r = 0, g = 0, b = 0; if (h < 60) { r = c; g = x; } else if (h < 120) { r = x; g = c; } else if (h < 180) { g = c; b = x; } else if (h < 240) { g = x; b = c; } else if (h < 300) { r = x; b = c; } else { r = c; b = x; } return [(r + m) * 255, (g + m) * 255, (b + m) * 255]; }
  PP.parse = parse; PP.fmt = fmt; PP.toHsva = function (c) { var p = parse(c); if (!p) return null; var t = rgbToHsv(p.r, p.g, p.b); return [t[0], t[1], t[2], p.a]; };
  PP.fromHsva = function (h, s, v, a) { var r = hsvToRgb(h, s, v); return fmt(r[0], r[1], r[2], a); };
  PP.hexToRgb = function (h) { var p = parse(h); return p ? [p.r, p.g, p.b] : null; };
  // a swatch background that shows see-through colors over a checkerboard
  PP.CHECK = 'repeating-conic-gradient(#c3c7cf 0 25%, #fff 0 50%) 0 0 / 10px 10px';
  PP.paint = function (color) { var p = parse(color); return p && p.a < 0.996 ? 'linear-gradient(' + color + ',' + color + '), ' + PP.CHECK : (color || '#000'); };
  var RKEY = 'pally_recent_colors';
  function recent() { try { return JSON.parse(localStorage.getItem(RKEY) || '[]'); } catch (e) { return []; } }
  function remember(c) { try { var l = recent().filter(function (x) { return x !== c; }); l.unshift(c); localStorage.setItem(RKEY, JSON.stringify(l.slice(0, 12))); } catch (e) { /* no storage */ } }
  function el(tag, cls, html) { var e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
  PP.build = function (box, color, on, opts) {
    opts = opts || {}; var useA = opts.alpha !== false, p0 = parse(color) || { r: 124, g: 92, b: 255, a: 1 }, hsv = rgbToHsv(p0.r, p0.g, p0.b), al = useA ? p0.a : 1, cur = '';
    var root = el('div', 'cpk'); box.appendChild(root);
    var sv = el('div', 'cpk-sv'), svh = el('i', 'cpk-h'); sv.appendChild(svh); root.appendChild(sv);
    var hue = el('div', 'cpk-hue'), hueh = el('i', 'cpk-h'); hue.appendChild(hueh); root.appendChild(hue);
    var alb = el('div', 'cpk-alpha'), alg = el('b'), alh = el('i', 'cpk-h'); alb.appendChild(alg); alb.appendChild(alh); if (useA) root.appendChild(alb);
    var row = el('div', 'cpk-row'), prev = el('span', 'cpk-prev'), hex = el('input', 'cpk-hex'); hex.type = 'text'; hex.maxLength = useA ? 9 : 7; hex.spellcheck = false; hex.setAttribute('aria-label', useA ? 'Hex color, with transparency if you add two more digits' : 'Hex color'); row.appendChild(prev); row.appendChild(hex);
    if (window.EyeDropper) { var ey = el('button', 'cpk-eye', 'Pick from screen'); ey.type = 'button'; ey.title = 'Pick a color from anywhere on the screen'; ey.addEventListener('click', function () { new EyeDropper().open().then(function (r) { var q = parse(r.sRGBHex); if (q) { hsv = rgbToHsv(q.r, q.g, q.b); fire(true); } }).catch(function () { }); }); row.appendChild(ey); }
    root.appendChild(row);
    // H S V A number boxes
    var nums = el('div', 'cpk-hsva'), nb = {};
    [['h', 'H', 360], ['s', 'S', 100], ['v', 'V', 100], ['a', 'A', 100]].forEach(function (f) {
      if (f[0] === 'a' && !useA) return;
      var lab = el('label', '', '<span>' + f[1] + '</span>'), i = el('input'); i.type = 'number'; i.min = 0; i.max = f[2]; i.step = 1; i.setAttribute('aria-label', { h: 'Hue', s: 'Saturation', v: 'Value', a: 'Alpha, 0 is see-through and 100 is solid' }[f[0]]); nb[f[0]] = i; lab.appendChild(i); nums.appendChild(lab);
      i.addEventListener('input', function () { var n = parseFloat(i.value); if (isNaN(n)) return; n = clamp(n, 0, f[2]); if (f[0] === 'h') hsv[0] = n; else if (f[0] === 's') hsv[1] = n / 100; else if (f[0] === 'v') hsv[2] = n / 100; else al = n / 100; fire(false, true); });
      i.addEventListener('change', function () { fire(true); });
    });
    root.appendChild(nums);
    var rgbNow = function () { var r = hsvToRgb(hsv[0], hsv[1], hsv[2]); return r; };
    var paint = function (skipNums) {
      var r = rgbNow(), solid = fmt(r[0], r[1], r[2], 1); cur = fmt(r[0], r[1], r[2], al);
      sv.style.background = 'linear-gradient(to top,#000,rgba(0,0,0,0)),linear-gradient(to right,#fff,hsl(' + hsv[0] + ',100%,50%))'; svh.style.left = hsv[1] * 100 + '%'; svh.style.top = (1 - hsv[2]) * 100 + '%'; svh.style.background = solid;
      hueh.style.left = hsv[0] / 360 * 100 + '%'; hueh.style.background = 'hsl(' + hsv[0] + ',100%,50%)';
      alg.style.background = 'linear-gradient(to right, ' + fmt(r[0], r[1], r[2], 0) + ', ' + solid + '), ' + PP.CHECK; alh.style.left = al * 100 + '%'; alh.style.background = PP.paint(cur);
      prev.style.background = PP.paint(cur); if (document.activeElement !== hex) hex.value = cur.toUpperCase().replace('#', '#');
      if (!skipNums) { var set = function (k, v) { if (nb[k] && document.activeElement !== nb[k]) nb[k].value = Math.round(v); }; set('h', hsv[0]); set('s', hsv[1] * 100); set('v', hsv[2] * 100); set('a', al * 100); }
    };
    var fire = function (commit, skipNums) { paint(skipNums); on(cur, !!commit); if (commit) remember(cur); };
    var dragOn = function (node, fn) { node.addEventListener('pointerdown', function (ev) { ev.preventDefault(); node.setPointerCapture(ev.pointerId); var mv = function (e) { var b = node.getBoundingClientRect(); fn(clamp((e.clientX - b.left) / b.width, 0, 1), clamp((e.clientY - b.top) / b.height, 0, 1)); fire(false); }; mv(ev); var up = function () { node.removeEventListener('pointermove', mv); node.removeEventListener('pointerup', up); node.removeEventListener('pointercancel', up); fire(true); }; node.addEventListener('pointermove', mv); node.addEventListener('pointerup', up); node.addEventListener('pointercancel', up); }); };
    dragOn(sv, function (x, y) { hsv[1] = x; hsv[2] = 1 - y; }); dragOn(hue, function (x) { hsv[0] = x * 360 - (x === 1 ? 0.01 : 0); }); if (useA) dragOn(alb, function (x) { al = Math.round(x * 100) / 100; });
    var fromText = function (commit) { var q = parse(hex.value.trim()[0] === '#' ? hex.value.trim() : '#' + hex.value.trim()); if (!q) return false; hsv = rgbToHsv(q.r, q.g, q.b); if (useA) al = q.a; fire(commit); return true; };
    hex.addEventListener('input', function () { var t = hex.value.trim().replace('#', ''); if (/^([0-9a-f]{6}|[0-9a-f]{8})$/i.test(t) && (useA || t.length === 6)) fromText(false); });
    hex.addEventListener('change', function () { if (!fromText(true)) paint(); });
    hex.addEventListener('keydown', function (e) { if (e.key === 'Enter') hex.blur(); });
    var swatchRow = function (title, list) { if (!list || !list.length) return; root.appendChild(el('h5', '', title)); var g = el('div', 'cpk-sw'); list.forEach(function (c) { var b = el('button'); b.type = 'button'; b.style.background = PP.paint(c); b.title = c; b.addEventListener('click', function () { var q = parse(c); if (q) { hsv = rgbToHsv(q.r, q.g, q.b); if (useA) al = q.a; fire(true); } }); g.appendChild(b); }); root.appendChild(g); };
    swatchRow('Used in this design', opts.doc); swatchRow('Recent', recent()); swatchRow('Default colors', opts.palette);
    paint();
  };
})();
