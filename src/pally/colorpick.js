/* Pally Color Picker (Unlicense / CC0): a small popup (not the browser's window) with a color square, a hue slider, an alpha (transparency) slider, a hex box (#RRGGBB or #RRGGBBAA), H S V A boxes, swatches and an eyedropper.
   Inputs that carry data-alpha also keep their transparency: it is stored in input.dataset.a (0 to 1), and PallyColor.val(input) gives the whole color ("#rrggbb" or "#rrggbbaa").
   Every <input type="color"> in Pally is upgraded to a swatch button that opens it, and it still fires the input's own "input" and "change" events. */
(function () {
  'use strict';
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  var DEF = ['#000000', '#ffffff', '#ff8a1f', '#ef4444', '#f59e0b', '#eab308', '#84cc16', '#10b981', '#06b6d4', '#3b82f6', '#6366f1', '#8b5cf6', '#ec4899', '#64748b', '#94a3b8', '#e2e8f0'];
  var recent = []; try { recent = JSON.parse(localStorage.getItem('pally_recent_colors') || '[]'); } catch (e) { }
  function hexOk(c) { return /^#[0-9a-f]{6}$/i.test(c) ? c.toLowerCase() : /^#[0-9a-f]{3}$/i.test(c) ? ('#' + c[1] + c[1] + c[2] + c[2] + c[3] + c[3]).toLowerCase() : '#888888'; }
  function toHsv(hex) { var r = parseInt(hex.slice(1, 3), 16) / 255, g = parseInt(hex.slice(3, 5), 16) / 255, b = parseInt(hex.slice(5, 7), 16) / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn, h = 0; if (d) { h = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; if (h < 0) h += 360; } return [h, mx ? d / mx : 0, mx]; }
  function toHex(h, s, v) { var c = v * s, x = c * (1 - Math.abs((h / 60) % 2 - 1)), m = v - c, r = 0, g = 0, b = 0; if (h < 60) { r = c; g = x; } else if (h < 120) { r = x; g = c; } else if (h < 180) { g = c; b = x; } else if (h < 240) { g = x; b = c; } else if (h < 300) { r = x; b = c; } else { r = c; b = x; } var f = function (n) { return ('0' + Math.round((n + m) * 255).toString(16)).slice(-2); }; return '#' + f(r) + f(g) + f(b); }
  var pop = null, off = null;
  function close() { if (!pop) return; var p = pop; pop = null; p.classList.add('out'); setTimeout(function () { p.remove(); }, 150); document.removeEventListener('pointerdown', off, true); document.removeEventListener('keydown', keyOff, true); }
  function keyOff(e) { if (e.key === 'Escape') { e.stopPropagation(); close(); } }
  // open(anchor, startColor, onLive(color), onDone(color), withAlpha): colors are "#rrggbb", or "#rrggbbaa" when see-through
  function open(anchor, start, live, done, useA) {
    close(); var P = window.PallyPicker, p0 = (P && P.parse(start)) || { r: 136, g: 136, b: 136, a: 1 }, hex = toHex.apply(null, toHsv(P ? P.fmt(p0.r, p0.g, p0.b, 1) : '#888888')), hsv = toHsv(hex), h = hsv[0], s = hsv[1], v = hsv[2], al = useA ? p0.a : 1;
    var full = function () { return hex + (al < 0.996 ? ('0' + Math.round(al * 255).toString(16)).slice(-2) : ''); };
    pop = el('div', 'cpp'); pop.innerHTML = '<div class="cpsv"><i class="cph"></i></div><div class="cprow"><div class="cphue"><i></i></div><button class="cpeye" type="button" title="Pick a color from the screen"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M14 4l6 6M4 20l1-4 9-9 3 3-9 9zM13 5l-2-2"/></svg></button></div>' + (useA ? '<div class="cpalpha"><b></b><i></i></div>' : '') + '<div class="cphex"><i class="cpprev"></i><input class="cphx" type="text" maxlength="' + (useA ? 9 : 7) + '" spellcheck="false" aria-label="Hex color' + (useA ? ', with two more digits for transparency' : '') + '"></div><div class="cpnums"></div><div class="cpsw"></div>';
    document.body.appendChild(pop);
    var sv = pop.querySelector('.cpsv'), hh = pop.querySelector('.cph'), hue = pop.querySelector('.cphue'), hi = hue.querySelector('i'), hx = pop.querySelector('.cphx'), pv = pop.querySelector('.cpprev'), sw = pop.querySelector('.cpsw'), ab = pop.querySelector('.cpalpha'), nums = pop.querySelector('.cpnums'), nb = {};
    [['h', 'H', 360], ['s', 'S', 100], ['v', 'V', 100], ['a', 'A', 100]].forEach(function (f) {
      if (f[0] === 'a' && !useA) return; var lab = el('label', '', '<span>' + f[1] + '</span>'), i = el('input'); i.type = 'number'; i.min = 0; i.max = f[2]; i.step = 1; i.setAttribute('aria-label', { h: 'Hue', s: 'Saturation', v: 'Value', a: 'Alpha, 0 is see-through and 100 is solid' }[f[0]]); nb[f[0]] = i; lab.appendChild(i); nums.appendChild(lab);
      i.oninput = function () { var n = parseFloat(i.value); if (isNaN(n)) return; n = Math.max(0, Math.min(f[2], n)); if (f[0] === 'h') h = n; else if (f[0] === 's') s = n / 100; else if (f[0] === 'v') v = n / 100; else al = n / 100; paint(true, true); }; i.onchange = function () { commit(); };
    });
    if (!useA) nums.style.gridTemplateColumns = 'repeat(3, 1fr)';
    function paint(fire, skipNums) {
      hex = toHex(h, s, v); var chk = 'repeating-conic-gradient(#555 0 25%, #888 0 50%) 0 0 / 10px 10px';
      sv.style.background = 'linear-gradient(to top, #000, transparent), linear-gradient(to right, #fff, hsl(' + h + ', 100%, 50%))'; hh.style.left = (s * 100) + '%'; hh.style.top = ((1 - v) * 100) + '%'; hh.style.background = hex; hi.style.left = (h / 360 * 100) + '%'; hi.style.background = 'hsl(' + h + ', 100%, 50%)';
      var f = full(); pv.style.background = al < 0.996 ? 'linear-gradient(' + f + ',' + f + '), ' + chk : hex;
      if (ab) { ab.firstChild.style.background = 'linear-gradient(to right, ' + hex + '00, ' + hex + '), ' + chk; ab.lastChild.style.left = (al * 100) + '%'; ab.lastChild.style.background = al < 0.996 ? 'linear-gradient(' + f + ',' + f + '), ' + chk : hex; }
      if (document.activeElement !== hx) hx.value = f.toUpperCase();
      if (!skipNums) { var set = function (k, x) { if (nb[k] && document.activeElement !== nb[k]) nb[k].value = Math.round(x); }; set('h', h); set('s', s * 100); set('v', v * 100); set('a', al * 100); }
      if (fire && live) live(f);
    }
    function drag(node, fn) { node.onpointerdown = function (e) { e.preventDefault(); node.setPointerCapture(e.pointerId); var mv = function (m) { var r = node.getBoundingClientRect(); fn(Math.max(0, Math.min(1, (m.clientX - r.left) / r.width)), Math.max(0, Math.min(1, (m.clientY - r.top) / r.height))); paint(true); }; mv(e); node.onpointermove = mv; node.onpointerup = function () { node.onpointermove = null; commit(); }; }; }
    drag(sv, function (x, y) { s = x; v = 1 - y; }); drag(hue, function (x) { h = x * 360 - (x === 1 ? 0.01 : 0); }); if (ab) drag(ab, function (x) { al = Math.round(x * 100) / 100; });
    function commit() { var f = full(); if (done) done(f); if (recent.indexOf(f) < 0) { recent.unshift(f); recent = recent.slice(0, 8); try { localStorage.setItem('pally_recent_colors', JSON.stringify(recent)); } catch (e) { } } }
    function setCol(c) { var q = P && P.parse(c); if (!q) return; var t = toHsv(P.fmt(q.r, q.g, q.b, 1)); h = t[0]; s = t[1]; v = t[2]; if (useA) al = q.a; paint(true); }
    hx.oninput = function () { var t = hx.value.trim().replace('#', ''); if (/^([0-9a-f]{6}|[0-9a-f]{8})$/i.test(t) && (useA || t.length === 6)) setCol('#' + t); }; hx.onchange = function () { var t = hx.value.trim().replace('#', ''); if (/^([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(t) && (useA || t.length !== 8)) setCol('#' + t); commit(); hx.value = full().toUpperCase(); };
    var doc = (window.Palette && Palette.doc && Palette.doc().colorStyles) || []; DEF.concat(doc, recent).slice(0, 32).forEach(function (c) { var b = el('button', 'cpswb'); b.type = 'button'; b.style.background = P ? P.paint(c) : c; b.title = c; b.onclick = function () { setCol(c); commit(); }; sw.appendChild(b); });
    pop.querySelector('.cpeye').onclick = function () { if (!window.EyeDropper) { hx.value = 'No eyedropper here'; return; } new EyeDropper().open().then(function (r) { var q = P.parse(r.sRGBHex); if (q) { var t = toHsv(P.fmt(q.r, q.g, q.b, 1)); h = t[0]; s = t[1]; v = t[2]; paint(true); commit(); } }).catch(function () { }); };
    paint(false);
    var r = anchor.getBoundingClientRect(), pw = 252, ph = pop.offsetHeight || 330, x = r.left, y = r.bottom + 8; if (x + pw > innerWidth - 10) x = Math.max(10, r.right - pw); if (r.left > innerWidth - 400) x = Math.max(10, r.left - pw - 10); if (y + ph > innerHeight - 10) y = Math.max(10, r.top - ph - 8); if (r.left > innerWidth - 400) y = Math.max(10, Math.min(innerHeight - ph - 10, r.top - 20));
    pop.style.left = x + 'px'; pop.style.top = y + 'px';
    off = function (e) { if (pop && !pop.contains(e.target) && !(e.target.closest && e.target.closest('.cpb'))) close(); }; setTimeout(function () { document.addEventListener('pointerdown', off, true); }, 0); document.addEventListener('keydown', keyOff, true);
  }
  // upgrade every native color input
  // the whole color of an input: "#rrggbb", or "#rrggbbaa" when it keeps transparency (data-alpha) and is see-through
  function val(inp) { var a = inp.dataset.alpha !== undefined && inp.dataset.a != null && inp.dataset.a !== '' ? parseFloat(inp.dataset.a) : 1; if (isNaN(a)) a = 1; return hexOk(inp.value) + (a < 0.996 ? ('0' + Math.round(Math.max(0, a) * 255).toString(16)).slice(-2) : ''); }
  function paintBtn(b, inp) { var f = val(inp), P = window.PallyPicker; b.style.background = P ? P.paint(f) : hexOk(inp.value); }
  function upgrade(inp) {
    if (inp.dataset.cp) return; inp.dataset.cp = '1'; var b = el('button', 'cpb'); b.type = 'button'; b.title = 'Choose a color'; inp.parentNode.insertBefore(b, inp.nextSibling); inp.classList.add('cpnative'); paintBtn(b, inp);
    b._in = inp; b.onclick = function (e) { e.preventDefault(); e.stopPropagation(); var useA = inp.dataset.alpha !== undefined; open(b, val(inp), function (c) { inp.value = c.slice(0, 7); if (useA) inp.dataset.a = c.length > 7 ? String(Math.round(parseInt(c.slice(7, 9), 16) / 255 * 100) / 100) : '1'; paintBtn(b, inp); inp.dispatchEvent(new Event('input', { bubbles: true })); var t = b.parentNode.querySelector('i'); if (t && /^#?[0-9a-f]{6}$/i.test(t.textContent.trim())) t.textContent = c.slice(0, 7).toUpperCase(); }, function () { inp.dispatchEvent(new Event('change', { bubbles: true })); }, useA); };
  }
  function scan(root) { (root || document).querySelectorAll('input[type=color]:not([data-cp])').forEach(upgrade); }
  new MutationObserver(function (ms) { ms.forEach(function (m) { m.addedNodes.forEach(function (n) { if (n.nodeType !== 1) return; if (n.matches && n.matches('input[type=color]')) upgrade(n); else if (n.querySelectorAll) scan(n); }); }); }).observe(document.body, { childList: true, subtree: true });
  setInterval(function () { document.querySelectorAll('.cpb').forEach(function (b) { if (b._in && b._in.isConnected) { var c = val(b._in); if (b._c !== c) { b._c = c; paintBtn(b, b._in); } } else if (!b._in || !b._in.isConnected) b.remove(); }); }, 300);
  scan();
  window.PallyColor = { open: open, close: close, val: val };
})();
