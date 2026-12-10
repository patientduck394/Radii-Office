/* Pally Color Picker (Unlicense / CC0): a small popup (not the browser's window) with a color square, a hue slider, a hex box, swatches and an eyedropper.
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
  // open(anchor, startHex, onLive(hex), onDone(hex))
  function open(anchor, start, live, done) {
    close(); var hex = hexOk(start), hsv = toHsv(hex), h = hsv[0], s = hsv[1], v = hsv[2];
    pop = el('div', 'cpp'); pop.innerHTML = '<div class="cpsv"><i class="cph"></i></div><div class="cprow"><div class="cphue"><i></i></div><button class="cpeye" type="button" title="Pick a color from the screen"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M14 4l6 6M4 20l1-4 9-9 3 3-9 9zM13 5l-2-2"/></svg></button></div><div class="cphex"><i class="cpprev"></i><input type="text" maxlength="7" spellcheck="false"></div><div class="cpsw"></div>';
    document.body.appendChild(pop);
    var sv = pop.querySelector('.cpsv'), hh = pop.querySelector('.cph'), hue = pop.querySelector('.cphue'), hi = hue.querySelector('i'), hx = pop.querySelector('input'), pv = pop.querySelector('.cpprev'), sw = pop.querySelector('.cpsw');
    function paint(fire) { hex = toHex(h, s, v); sv.style.background = 'linear-gradient(to top, #000, transparent), linear-gradient(to right, #fff, hsl(' + h + ', 100%, 50%))'; hh.style.left = (s * 100) + '%'; hh.style.top = ((1 - v) * 100) + '%'; hh.style.background = hex; hi.style.left = (h / 360 * 100) + '%'; hi.style.background = 'hsl(' + h + ', 100%, 50%)'; pv.style.background = hex; if (document.activeElement !== hx) hx.value = hex.toUpperCase(); if (fire && live) live(hex); }
    function drag(node, fn) { node.onpointerdown = function (e) { e.preventDefault(); node.setPointerCapture(e.pointerId); var mv = function (m) { var r = node.getBoundingClientRect(); fn(Math.max(0, Math.min(1, (m.clientX - r.left) / r.width)), Math.max(0, Math.min(1, (m.clientY - r.top) / r.height))); paint(true); }; mv(e); node.onpointermove = mv; node.onpointerup = function () { node.onpointermove = null; commit(); }; }; }
    drag(sv, function (x, y) { s = x; v = 1 - y; }); drag(hue, function (x) { h = x * 360 - (x === 1 ? 0.01 : 0); });
    function commit() { if (done) done(hex); if (recent.indexOf(hex) < 0) { recent.unshift(hex); recent = recent.slice(0, 8); try { localStorage.setItem('pally_recent_colors', JSON.stringify(recent)); } catch (e) { } } }
    function setHex(c) { hex = hexOk(c); var t = toHsv(hex); h = t[0]; s = t[1]; v = t[2]; paint(true); }
    hx.oninput = function () { var t = hx.value.trim(); if (/^#?[0-9a-f]{6}$/i.test(t)) setHex(t[0] === '#' ? t : '#' + t); }; hx.onchange = function () { commit(); hx.value = hex.toUpperCase(); };
    var doc = (window.Palette && Palette.doc && Palette.doc().colorStyles) || []; DEF.concat(doc, recent).slice(0, 32).forEach(function (c) { var b = el('button', 'cpswb'); b.type = 'button'; b.style.background = c; b.title = c; b.onclick = function () { setHex(c); commit(); }; sw.appendChild(b); });
    pop.querySelector('.cpeye').onclick = function () { if (!window.EyeDropper) { hx.value = 'No eyedropper here'; return; } new EyeDropper().open().then(function (r) { setHex(r.sRGBHex); commit(); }).catch(function () { }); };
    paint(false);
    var r = anchor.getBoundingClientRect(), pw = 252, ph = pop.offsetHeight || 330, x = r.left, y = r.bottom + 8; if (x + pw > innerWidth - 10) x = Math.max(10, r.right - pw); if (r.left > innerWidth - 400) x = Math.max(10, r.left - pw - 10); if (y + ph > innerHeight - 10) y = Math.max(10, r.top - ph - 8); if (r.left > innerWidth - 400) y = Math.max(10, Math.min(innerHeight - ph - 10, r.top - 20));
    pop.style.left = x + 'px'; pop.style.top = y + 'px';
    off = function (e) { if (pop && !pop.contains(e.target) && !(e.target.closest && e.target.closest('.cpb'))) close(); }; setTimeout(function () { document.addEventListener('pointerdown', off, true); }, 0); document.addEventListener('keydown', keyOff, true);
  }
  // upgrade every native color input
  function upgrade(inp) {
    if (inp.dataset.cp) return; inp.dataset.cp = '1'; var b = el('button', 'cpb'); b.type = 'button'; b.style.background = hexOk(inp.value); b.title = 'Choose a color'; inp.parentNode.insertBefore(b, inp.nextSibling); inp.classList.add('cpnative');
    b._in = inp; b.onclick = function (e) { e.preventDefault(); e.stopPropagation(); open(b, inp.value, function (hex) { inp.value = hex; b.style.background = hex; inp.dispatchEvent(new Event('input', { bubbles: true })); var t = b.parentNode.querySelector('i'); if (t && /^#?[0-9a-f]{6}$/i.test(t.textContent.trim())) t.textContent = hex.toUpperCase(); }, function (hex) { inp.value = hex; inp.dispatchEvent(new Event('change', { bubbles: true })); }); };
  }
  function scan(root) { (root || document).querySelectorAll('input[type=color]:not([data-cp])').forEach(upgrade); }
  new MutationObserver(function (ms) { ms.forEach(function (m) { m.addedNodes.forEach(function (n) { if (n.nodeType !== 1) return; if (n.matches && n.matches('input[type=color]')) upgrade(n); else if (n.querySelectorAll) scan(n); }); }); }).observe(document.body, { childList: true, subtree: true });
  setInterval(function () { document.querySelectorAll('.cpb').forEach(function (b) { if (b._in && b._in.isConnected) { var c = hexOk(b._in.value); if (b._c !== c) { b._c = c; b.style.background = c; } } else if (!b._in || !b._in.isConnected) b.remove(); }); }, 300);
  scan();
  window.PallyColor = { open: open, close: close };
})();
