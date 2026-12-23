/* Pally Photo panel (Unlicense / CC0): live photo editing for the selected pictures, shapes, paths and chips (vectors included, they are drawn first and then adjusted).
   Looks, Auto, histogram, light, color, detail, effects, levels and curves. The settings live in e.photo (see photoengine.js) so nothing is ever lost: set them back to zero and
   the original is back. */
(function () {
  'use strict';
  var X = window.PallyPro, P = window.Palette, PL = window.PL; if (!X || !P || !PL || !PL.photoProcess) return;
  var el = X.el;
  if (window.PHV_ALL && !PHV_ALL.photo) PHV_ALL.photo = '<path d="M4 8.5A1.5 1.5 0 0 1 5.5 7h2l1.2-2h6.6l1.2 2h2A1.5 1.5 0 0 1 20 8.5v9a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 17.5z"/><circle cx="12" cy="13" r="3.6"/>';
  var GROUPS = [
    ['Light', [['ex', 'Exposure', -2, 2, 0.05], ['br', 'Brightness', -100, 100, 1], ['co', 'Contrast', -100, 100, 1], ['hi', 'Highlights', -100, 100, 1], ['sh', 'Shadows', -100, 100, 1], ['wh', 'Whites', -100, 100, 1], ['bl', 'Blacks', -100, 100, 1]]],
    ['Color', [['temp', 'Temperature', -100, 100, 1], ['tint', 'Tint', -100, 100, 1], ['vib', 'Vibrance', -100, 100, 1], ['sat', 'Saturation', -100, 100, 1], ['hue', 'Hue', -180, 180, 1]]],
    ['Detail', [['clar', 'Clarity', -100, 100, 1], ['shp', 'Sharpen', 0, 100, 1], ['nr', 'Noise reduction', 0, 100, 1]]],
    ['Effects', [['fade', 'Fade', 0, 100, 1], ['vig', 'Vignette', -100, 100, 1], ['vigs', 'Vignette size', 0, 100, 1], ['grain', 'Grain', 0, 100, 1]]],
    ['Levels', [['lb', 'Black point', 0, 250, 1], ['lg', 'Midtones', 0.3, 3, 0.01], ['lw', 'White point', 5, 255, 1]]]
  ];
  var copied = null, open = { Light: true, Color: true, Detail: false, Effects: false, Levels: false, Curves: false };
  function targets() { return X.sels().filter(function (e) { return e.type !== 'text' && e.type !== 'adjust' && e.type !== 'group' && e.type !== 'embed'; }); }
  function paramsOf(e) { return Object.assign(PL.photoNew(), JSON.parse(JSON.stringify(e.photo || {}))); }
  var raf = 0;
  function put(list, params, commit) {
    var on = PL.photoActive(params);
    list.forEach(function (e) { e.photo = on ? JSON.parse(JSON.stringify(params)) : null; });
    if (!raf) raf = requestAnimationFrame(function () { raf = 0; P.drawPage(); P.select(X.sels().map(function (e) { return e.id; })); }); if (commit) P.commit();
  }

  function panel(anchor) {
    var list = targets();
    if (!list.length) { var tx = X.sels().filter(function (e) { return e.type === 'text'; }).length; X.toast(tx ? 'Text cannot take photo edits yet. Use Text to path first, then edit it like any shape!' : 'Pick a picture, a shape or a path first!'); return; }
    var params = paramsOf(list[0]);
    X.open(anchor, '<h5>Photo <small>' + list.length + (list.length === 1 ? ' layer' : ' layers') + '</small></h5><div class="ph-root"></div>', function (p) {
      p.style.width = '330px'; p.style.maxHeight = '80vh'; p.style.overflowY = 'auto';
      var root = p.querySelector('.ph-root'), histC, histT = 0, sliders = {};
      function hist() {
        clearTimeout(histT); histT = setTimeout(function () {
          var e = list[0]; if (!histC || !histC.isConnected) return; var sc = Math.min(1, 220 / Math.max(e.w, e.h, 1));
          PL.renderPage({ w: Math.max(1, Math.round(e.w)), h: Math.max(1, Math.round(e.h)), bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [Object.assign({}, e, { x: 0, y: 0, rot: 0, opacity: 1, blend: 'normal', hidden: false, shadow: null })] }, sc, function (k) { return P.IMG()[k && k.img ? k.img : k]; }).then(function (cv) {
            var d = cv.getContext('2d').getImageData(0, 0, cv.width, cv.height).data, H = [new Uint32Array(256), new Uint32Array(256), new Uint32Array(256)], i, mx = 1;
            for (i = 0; i < d.length; i += 4) { if (d[i + 3] < 128) continue; H[0][d[i]]++; H[1][d[i + 1]]++; H[2][d[i + 2]]++; }
            for (i = 1; i < 255; i++) mx = Math.max(mx, H[0][i], H[1][i], H[2][i]);
            var c = histC.getContext('2d'), W = histC.width, Hh = histC.height; c.clearRect(0, 0, W, Hh); c.globalCompositeOperation = 'lighter';
            ['rgba(255,70,70,.55)', 'rgba(70,255,110,.55)', 'rgba(80,140,255,.6)'].forEach(function (col, ch) { c.fillStyle = col; for (var x = 0; x < 256; x++) { var hh = Math.min(1, H[ch][x] / mx) * (Hh - 2); c.fillRect(x * W / 256, Hh - hh, W / 256 + 0.6, hh); } }); c.globalCompositeOperation = 'source-over';
          });
        }, 140);
      }
      function set(patch, commit) { Object.assign(params, patch); put(list, params, commit); hist(); }
      function reload(p2) { params = p2; put(list, params, true); build(); }
      function section(title, body) {
        var sec = el('section', 'ph-sec' + (open[title] ? ' open' : '')), hd = el('button', 'ph-hd', '<span>' + title + '</span><i></i>'); hd.type = 'button';
        hd.onclick = function () { open[title] = !open[title]; sec.classList.toggle('open', open[title]); };
        sec.appendChild(hd); var bd = el('div', 'ph-bd'); sec.appendChild(bd); body(bd); return sec;
      }
      function slider(bd, s) {
        var row = el('label', 'ph-row', '<span>' + s[1] + '</span><input type="range" min="' + s[2] + '" max="' + s[3] + '" step="' + s[4] + '"><output></output>'), r = row.querySelector('input'), o = row.querySelector('output');
        r.value = params[s[0]]; var show = function () { o.textContent = s[0] === 'ex' || s[0] === 'lg' ? (+r.value).toFixed(2) : Math.round(+r.value); }; show();
        r.oninput = function () { show(); var u = {}; u[s[0]] = +r.value; set(u); }; r.onchange = function () { P.commit(); };
        row.ondblclick = function () { r.value = PL.PHOTO_DEFAULT[s[0]]; show(); var u = {}; u[s[0]] = +r.value; set(u, true); }; sliders[s[0]] = r;
        bd.appendChild(row);
      }
      function curves(bd) {
        var ch = 'm', cv = el('canvas', 'ph-curve'); cv.width = 240; cv.height = 240; var tabs = el('div', 'ph-tabs', '<button type="button" data-c="m" class="on">RGB</button><button type="button" data-c="r">R</button><button type="button" data-c="g">G</button><button type="button" data-c="b">B</button><button type="button" data-c="x" title="Straighten all curves">Reset</button>');
        bd.appendChild(tabs); bd.appendChild(cv);
        var pts = function () { var c = params.curves || (params.curves = {}); return c[ch] || (c[ch] = [[0, 0], [255, 255]]); }, dragI = -1;
        function draw() {
          var c = cv.getContext('2d'), W = cv.width; c.clearRect(0, 0, W, W); c.strokeStyle = 'rgba(255,255,255,.12)'; c.lineWidth = 1; for (var g = 1; g < 4; g++) { c.beginPath(); c.moveTo(g * W / 4, 0); c.lineTo(g * W / 4, W); c.moveTo(0, g * W / 4); c.lineTo(W, g * W / 4); c.stroke(); }
          c.strokeStyle = 'rgba(255,255,255,.22)'; c.beginPath(); c.moveTo(0, W); c.lineTo(W, 0); c.stroke();
          var L = PL.curveLut(pts()), col = { m: '#ffffff', r: '#ff6a6a', g: '#5dff8a', b: '#6aa0ff' }[ch]; c.strokeStyle = col; c.lineWidth = 2; c.beginPath(); for (var x = 0; x < 256; x++) { var X2 = x / 255 * W, Y2 = W - L[x] / 255 * W; x ? c.lineTo(X2, Y2) : c.moveTo(X2, Y2); } c.stroke();
          c.fillStyle = col; pts().forEach(function (q) { c.beginPath(); c.arc(q[0] / 255 * W, W - q[1] / 255 * W, 5, 0, 7); c.fill(); });
        }
        function pos(ev) { var r = cv.getBoundingClientRect(); return [clampN((ev.clientX - r.left) / r.width * 255, 0, 255), clampN(255 - (ev.clientY - r.top) / r.height * 255, 0, 255)]; }
        function clampN(v, a, b) { return v < a ? a : v > b ? b : v; }
        cv.onpointerdown = function (ev) { var q = pos(ev), l = pts(), best = -1, bd = 14; l.forEach(function (pt, i) { var dd = Math.hypot(pt[0] - q[0], pt[1] - q[1]); if (dd < bd) { bd = dd; best = i; } }); if (best < 0) { l.push(q); l.sort(function (a, b) { return a[0] - b[0]; }); best = l.indexOf(q); } dragI = best; cv.setPointerCapture(ev.pointerId); draw(); };
        cv.onpointermove = function (ev) { if (dragI < 0) return; var q = pos(ev), l = pts(), pt = l[dragI]; var end = dragI === 0 || dragI === l.length - 1; if (!end) { var lo = l[dragI - 1][0] + 2, hi = l[dragI + 1][0] - 2; pt[0] = clampN(q[0], lo, hi); } pt[1] = q[1]; set({ curves: params.curves }); draw(); };
        cv.onpointerup = function () { if (dragI >= 0) { dragI = -1; P.commit(); } };
        cv.ondblclick = function (ev) { var q = pos(ev), l = pts(); for (var i = 1; i < l.length - 1; i++) if (Math.hypot(l[i][0] - q[0], l[i][1] - q[1]) < 12) { l.splice(i, 1); set({ curves: params.curves }, true); draw(); return; } };
        tabs.onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; if (b.dataset.c === 'x') { params.curves = null; set({ curves: null }, true); draw(); return; } ch = b.dataset.c; tabs.querySelectorAll('button').forEach(function (x) { x.classList.toggle('on', x === b); }); draw(); };
        draw();
      }
      function build() {
        root.textContent = ''; sliders = {};
        histC = el('canvas', 'ph-hist'); histC.width = 300; histC.height = 70; root.appendChild(histC);
        var looks = el('div', 'ph-looks'); PL.PHOTO_LOOKS.forEach(function (l) { var b = el('button', '', l[0]); b.type = 'button'; b.onclick = function () { reload(PL.photoLook(l[0])); }; looks.appendChild(b); }); root.appendChild(looks);
        var acts = el('div', 'ph-acts', '<button type="button" id="phauto" title="Set the levels and add a little life">Auto</button><button type="button" id="phcmp" title="Hold to see the original">Compare</button><button type="button" id="phcopy">Copy</button><button type="button" id="phpaste">Paste</button><button type="button" id="phreset">Reset</button>'); root.appendChild(acts);
        acts.querySelector('#phauto').onclick = function () {
          var e = list[0], sc = Math.min(1, 420 / Math.max(e.w, e.h, 1));
          PL.renderPage({ w: Math.max(1, Math.round(e.w)), h: Math.max(1, Math.round(e.h)), bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [Object.assign({}, e, { x: 0, y: 0, rot: 0, opacity: 1, blend: 'normal', hidden: false, shadow: null, photo: null })] }, sc, function (k) { return P.IMG()[k && k.img ? k.img : k]; }).then(function (cv) { reload(PL.photoAuto(cv)); X.toast('Auto done! Adjust it from there.'); });
        };
        var cmp = acts.querySelector('#phcmp'), hold = function (off) { list.forEach(function (e) { e.photo = off ? null : (PL.photoActive(params) ? JSON.parse(JSON.stringify(params)) : null); }); P.drawPage(); P.select(X.sels().map(function (e) { return e.id; })); };
        cmp.onpointerdown = function () { hold(true); }; cmp.onpointerup = cmp.onpointerleave = function () { hold(false); };
        acts.querySelector('#phcopy').onclick = function () { copied = JSON.parse(JSON.stringify(params)); X.toast('Copied! Pick other layers and press Paste.'); };
        acts.querySelector('#phpaste').onclick = function () { if (!copied) { X.toast('Copy the settings of a layer first!'); return; } reload(Object.assign(PL.photoNew(), JSON.parse(JSON.stringify(copied)))); };
        acts.querySelector('#phreset').onclick = function () { reload(PL.photoNew()); };
        GROUPS.forEach(function (g) { root.appendChild(section(g[0], function (bd) { g[1].forEach(function (s) { slider(bd, s); }); })); });
        root.appendChild(section('Curves', curves));
        root.appendChild(el('p', 'ph-note', 'Works on pictures, shapes, paths and chips. Double-click a slider to zero it. Everything stays editable, nothing is baked in.'));
        hist();
      }
      build();
    });
  }
  var b = X.btn('auto', 'Photo', panel); if (b && b.querySelector('svg')) b.querySelector('svg').innerHTML = (window.PHV_ALL && PHV_ALL.photo) || '';
  window.PallyPhoto = { open: panel };
})();
