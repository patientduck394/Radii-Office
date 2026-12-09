/* Pally color picker (Unlicense / CC0): a saturation and brightness square, a hue slider, a hex box, an eyedropper, the colors used in the design and the default colors.
   PallyPicker.build(container, color, onChange(hex, committed), { doc: [colors], palette: [colors] }) */
(function () {
  'use strict';
  var PP = window.PallyPicker = {};
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
  function hexToRgb(h) { var m = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(String(h || '').trim()); if (!m) return null; var s = m[1].length === 3 ? m[1].split('').map(function (c) { return c + c; }).join('') : m[1], n = parseInt(s, 16); return [n >> 16, n >> 8 & 255, n & 255]; }
  function rgbToHex(r, g, b) { return '#' + [r, g, b].map(function (v) { return ('0' + Math.round(v).toString(16)).slice(-2); }).join(''); }
  function rgbToHsv(r, g, b) { r /= 255; g /= 255; b /= 255; var mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn, h = 0; if (d) { if (mx === r) h = ((g - b) / d) % 6; else if (mx === g) h = (b - r) / d + 2; else h = (r - g) / d + 4; h *= 60; if (h < 0) h += 360; } return [h, mx ? d / mx : 0, mx]; }
  function hsvToRgb(h, s, v) { var c = v * s, x = c * (1 - Math.abs((h / 60) % 2 - 1)), m = v - c, r = 0, g = 0, b = 0; if (h < 60) { r = c; g = x; } else if (h < 120) { r = x; g = c; } else if (h < 180) { g = c; b = x; } else if (h < 240) { g = x; b = c; } else if (h < 300) { r = x; b = c; } else { r = c; b = x; } return [(r + m) * 255, (g + m) * 255, (b + m) * 255]; }
  var RKEY = 'pally_recent_colors';
  function recent() { try { return JSON.parse(localStorage.getItem(RKEY) || '[]'); } catch (e) { return []; } }
  function remember(c) { try { var l = recent().filter(function (x) { return x !== c; }); l.unshift(c); localStorage.setItem(RKEY, JSON.stringify(l.slice(0, 12))); } catch (e) { /* no storage */ } }
  function el(tag, cls, html) { var e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }
  PP.build = function (box, color, on, opts) {
    opts = opts || {}; var rgb = hexToRgb(color) || [124, 92, 255], hsv = rgbToHsv(rgb[0], rgb[1], rgb[2]), cur = rgbToHex(rgb[0], rgb[1], rgb[2]);
    var root = el('div', 'cpk'); box.appendChild(root);
    var sv = el('div', 'cpk-sv'), svh = el('i', 'cpk-h'); sv.appendChild(svh); root.appendChild(sv);
    var hue = el('div', 'cpk-hue'), hueh = el('i', 'cpk-h'); hue.appendChild(hueh); root.appendChild(hue);
    var row = el('div', 'cpk-row'), prev = el('span', 'cpk-prev'), hex = el('input', 'cpk-hex'); hex.type = 'text'; hex.maxLength = 7; hex.spellcheck = false; hex.setAttribute('aria-label', 'Hex color'); row.appendChild(prev); row.appendChild(hex);
    if (window.EyeDropper) { var ey = el('button', 'cpk-eye', 'Pick from screen'); ey.type = 'button'; ey.title = 'Pick a color from anywhere on the screen'; ey.addEventListener('click', function () { new EyeDropper().open().then(function (r) { set(hexToRgb(r.sRGBHex), true); }).catch(function () { }); }); row.appendChild(ey); }
    root.appendChild(row);
    var paint = function () { sv.style.background = 'linear-gradient(to top,#000,rgba(0,0,0,0)),linear-gradient(to right,#fff,hsl(' + hsv[0] + ',100%,50%))'; svh.style.left = hsv[1] * 100 + '%'; svh.style.top = (1 - hsv[2]) * 100 + '%'; svh.style.background = cur; hueh.style.left = hsv[0] / 360 * 100 + '%'; hueh.style.background = 'hsl(' + hsv[0] + ',100%,50%)'; prev.style.background = cur; if (document.activeElement !== hex) hex.value = cur; };
    var set = function (c, commit) { hsv = rgbToHsv(c[0], c[1], c[2]); fire(commit); };
    var fire = function (commit) { var r = hsvToRgb(hsv[0], hsv[1], hsv[2]); cur = rgbToHex(r[0], r[1], r[2]); paint(); on(cur, !!commit); if (commit) remember(cur); };
    var dragOn = function (node, fn) { node.addEventListener('pointerdown', function (ev) { ev.preventDefault(); node.setPointerCapture(ev.pointerId); var mv = function (e) { var b = node.getBoundingClientRect(); fn(clamp((e.clientX - b.left) / b.width, 0, 1), clamp((e.clientY - b.top) / b.height, 0, 1)); fire(false); }; mv(ev); var up = function () { node.removeEventListener('pointermove', mv); node.removeEventListener('pointerup', up); node.removeEventListener('pointercancel', up); fire(true); }; node.addEventListener('pointermove', mv); node.addEventListener('pointerup', up); node.addEventListener('pointercancel', up); }); };
    dragOn(sv, function (x, y) { hsv[1] = x; hsv[2] = 1 - y; }); dragOn(hue, function (x) { hsv[0] = x * 360; });
    hex.addEventListener('input', function () { var c = hexToRgb(hex.value); if (c && /^#[0-9a-f]{6}$/i.test(hex.value)) { hsv = rgbToHsv(c[0], c[1], c[2]); var r = hsvToRgb(hsv[0], hsv[1], hsv[2]); cur = rgbToHex(r[0], r[1], r[2]); paint(); on(cur, false); } });
    hex.addEventListener('change', function () { var c = hexToRgb(hex.value); if (c) set(c, true); else paint(); });
    hex.addEventListener('keydown', function (e) { if (e.key === 'Enter') hex.blur(); });
    var swatchRow = function (title, list) { if (!list || !list.length) return; root.appendChild(el('h5', '', title)); var g = el('div', 'cpk-sw'); list.forEach(function (c) { var b = el('button'); b.type = 'button'; b.style.background = c; b.title = c; b.addEventListener('click', function () { var r = hexToRgb(c); if (r) set(r, true); }); g.appendChild(b); }); root.appendChild(g); };
    swatchRow('Used in this design', opts.doc); swatchRow('Recent', recent()); swatchRow('Default colors', opts.palette);
    paint();
  };
  PP.hexToRgb = hexToRgb;
})();
