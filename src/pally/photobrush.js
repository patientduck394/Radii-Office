/* Pally Retouch (Unlicense / CC0): brushes that paint on the pixels of a picture: Dodge, Burn, Blur, Sharpen, Smudge, Clone, Heal and Red-eye.
   Shapes, paths and chips are turned into a picture first (their effects and photo settings stay on top), so the brushes work on vectors too.
   A floating bar holds the tool, size, hardness and strength. Done keeps the changes (one undo step), Cancel throws them away. */
(function () {
  'use strict';
  var X = window.PallyPro, P = window.Palette, PL = window.PL; if (!X || !P || !PL) return;
  var el = X.el, TOOLS = [['dodge', 'Dodge', 'Lighten where you paint'], ['burn', 'Burn', 'Darken where you paint'], ['blur', 'Blur', 'Soften'], ['sharpen', 'Sharpen', 'Make details crisper'], ['smudge', 'Smudge', 'Drag colors around'], ['clone', 'Clone', 'Alt-click to pick what to copy, then paint'], ['heal', 'Heal', 'Paint over a blemish and it blends away'], ['redeye', 'Red-eye', 'Click on a red eye']];
  var S = null;   // the session: { e, cv, cx, img, buf, W, H, undo, tool, size, hard, str, src, bar, ring }
  if (window.PHV_ALL && !PHV_ALL.retouch) PHV_ALL.retouch = '<path d="M14.5 4.5l5 5L10 19H5v-5z"/><path d="M12 7l5 5"/><path d="M4 21h8" opacity=".6"/>';
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  var clamp = function (v, a, b) { return v < a ? a : v > b ? b : v; };

  /* ---------- getting a picture to paint on ---------- */
  function loadImage(src) { return new Promise(function (ok, no) { var im = new Image(); im.onload = function () { ok(im); }; im.onerror = no; im.src = src; }); }
  async function rasterize(e) {
    var sc = Math.min(2, 2600 / Math.max(e.w, e.h, 1)), base = Object.assign({}, e, { x: 0, y: 0, rot: 0, flipX: false, flipY: false, opacity: 1, blend: 'normal', fxs: null, photo: null, shadow: null, blur: 0, hidden: false });
    var cv = await PL.renderPage({ w: Math.max(1, Math.round(e.w)), h: Math.max(1, Math.round(e.h)), bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [base] }, sc, function (k) { return P.IMG()[k && k.img ? k.img : k]; });
    var id = PL.uid(), url = cv.toDataURL('image/png'); P.IMG()[id] = url; PL.loadImg(id, url);
    var ne = { id: PL.uid(), type: 'image', img: id, x: e.x, y: e.y, w: e.w, h: e.h, rot: e.rot || 0, flipX: !!e.flipX, flipY: !!e.flipY, opacity: e.opacity == null ? 1 : e.opacity, blend: e.blend || 'normal', radius: 0, filter: null, name: e.name || 'Picture', fxs: e.fxs || null, photo: e.photo || null };
    var p = pg(), at = p.els.indexOf(e); p.els[at] = ne; P.drawPage(); P.select([ne.id]); return ne;
  }
  // the shape drawn on its own (no effects, no photo settings, no retouch), as a picture the brushes can start from
  async function baseSnapshot(e) {
    var sc = Math.min(2, 2600 / Math.max(e.w, e.h, 1)), base = Object.assign({}, e, { x: 0, y: 0, rot: 0, flipX: false, flipY: false, opacity: 1, blend: 'normal', fxs: null, photo: null, retouch: null, shadow: null, blur: 0, hidden: false });
    var cv = await PL.renderPage({ w: Math.max(1, Math.round(e.w)), h: Math.max(1, Math.round(e.h)), bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [base] }, sc, function (k) { return P.IMG()[k && k.img ? k.img : k]; });
    return cv.toDataURL('image/png');
  }
  async function start(tool) {
    if (S) { setTool(tool); return; }
    var e = X.sels()[0]; if (!e) { X.toast('Pick a picture, shape or path first!'); return; } if (e.type === 'text' || e.type === 'adjust' || e.type === 'group') { X.toast(e.type === 'text' ? 'Turn text into a path first (Text to path), then retouch it!' : 'Pick a picture, shape or path!'); return; }
    var vector = e.type !== 'image';   // a shape, path or chip stays what it is: the painting becomes a retouch effect on it
    if (e.type === 'image' && e.slice) { X.toast('Turning it into a picture so the brushes can paint on it...'); e = await rasterize(e); }
    var src = vector ? (e.retouch && e.retouch.img ? P.IMG()[e.retouch.img] : await baseSnapshot(e)) : (P.IMG()[e.img] || e.src); if (!src) { X.toast('That picture has nothing to paint on.'); return; }
    var im = await loadImage(src), k = Math.min(1, 3000 / Math.max(im.naturalWidth, im.naturalHeight)), W = Math.max(1, Math.round(im.naturalWidth * k)), H = Math.max(1, Math.round(im.naturalHeight * k));
    var cv = document.createElement('canvas'); cv.width = W; cv.height = H; var cx = cv.getContext('2d', { willReadFrequently: true }); cx.drawImage(im, 0, 0, W, H);
    var img = cx.getImageData(0, 0, W, H);
    S = { e: e, cv: cv, cx: cx, img: img, buf: img.data, W: W, H: H, undo: [], tool: tool || 'dodge', size: 40, hard: 0.5, str: 0.5, src: null, down: false, last: null, node: null, carry: null, vector: vector };
    var node = document.querySelector('#els [data-id="' + e.id + '"]'); S.node = node;
    if (node) { S.ov = document.createElement('canvas'); S.ov.width = W; S.ov.height = H; S.ov.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;border-radius:' + (e.radius || 0) + 'px'; S.ov.getContext('2d').drawImage(cv, 0, 0); node.appendChild(S.ov); [].slice.call(node.children).forEach(function (c) { if (c !== S.ov) { c.dataset.rtv = c.style.visibility || '-'; c.style.visibility = 'hidden'; } }); }
    buildBar(); document.addEventListener('pointerdown', down, true); document.addEventListener('pointermove', move, true); document.addEventListener('pointerup', up, true); document.addEventListener('keydown', keys, true);
    document.body.classList.add('retouching');
  }
  function end(keep) {
    if (!S) return; var s = S; S = null;
    document.removeEventListener('pointerdown', down, true); document.removeEventListener('pointermove', move, true); document.removeEventListener('pointerup', up, true); document.removeEventListener('keydown', keys, true);
    document.body.classList.remove('retouching'); if (s.bar) s.bar.remove(); if (s.ring) s.ring.remove(); if (s.ov) s.ov.remove(); if (s.node) [].slice.call(s.node.children).forEach(function (c) { if (c.dataset && c.dataset.rtv != null) { c.style.visibility = c.dataset.rtv === '-' ? '' : c.dataset.rtv; delete c.dataset.rtv; } });
    if (keep && s.undo.length) { s.cx.putImageData(s.img, 0, 0); var id = PL.uid(), url = s.cv.toDataURL('image/png'); P.IMG()[id] = url; PL.loadImg(id, url); if (s.vector) { s.e.retouch = { img: id }; P.drawPage(); P.select([s.e.id]); P.commit(); X.toast('Retouch kept! The shape is still a shape. Remove the retouch from the bar any time.'); } else { var keepOrig = s.e.orig || s.e.img; s.e.img = id; s.e.orig = keepOrig; delete s.e.src; P.drawPage(); P.select([s.e.id]); P.commit(); X.toast('Retouch kept!'); } }
    else { P.drawPage(); P.select([s.e.id]); }
  }

  /* ---------- the floating bar ---------- */
  function buildBar() {
    var bar = el('div', 'rt-bar'); S.bar = bar;
    bar.innerHTML = '<div class="rt-tools">' + TOOLS.map(function (t) { return '<button type="button" data-t="' + t[0] + '" title="' + t[2] + '">' + t[1] + '</button>'; }).join('') + '</div>' +
      '<label>Size<input type="range" id="rtsz" min="4" max="240" value="' + S.size + '"><output id="rtszo"></output></label><label>Hardness<input type="range" id="rthd" min="0" max="100" value="' + Math.round(S.hard * 100) + '"></label><label>Strength<input type="range" id="rtst" min="2" max="100" value="' + Math.round(S.str * 100) + '"></label>' +
      '<div class="rt-acts">' + (S.vector && S.e.retouch ? '<button type="button" id="rtremove" title="Take the retouch off. The shape stays a shape.">Remove retouch</button>' : '') + '<button type="button" id="rtundo">Undo stroke</button><button type="button" id="rtcancel">Cancel</button><button type="button" class="pri" id="rtdone">Done</button></div><p class="rt-hint" id="rthint"></p>';
    document.body.appendChild(bar); setTool(S.tool);
    bar.querySelector('.rt-tools').onclick = function (ev) { var b = ev.target.closest('button'); if (b) setTool(b.dataset.t); };
    var sz = bar.querySelector('#rtsz'), szo = bar.querySelector('#rtszo'); var upd = function () { S.size = +sz.value; szo.textContent = S.size; S.ring && ringSize(); }; sz.oninput = upd; upd();
    bar.querySelector('#rthd').oninput = function (e) { S.hard = e.target.value / 100; }; bar.querySelector('#rtst').oninput = function (e) { S.str = e.target.value / 100; };
    var rm = bar.querySelector('#rtremove'); if (rm) rm.onclick = function () { var e = S.e; end(false); delete e.retouch; P.drawPage(); P.select([e.id]); P.commit(); X.toast('Retouch removed!'); };
    bar.querySelector('#rtundo').onclick = undo; bar.querySelector('#rtcancel').onclick = function () { end(false); }; bar.querySelector('#rtdone').onclick = function () { end(true); };
    S.ring = el('div', 'rt-ring'); document.body.appendChild(S.ring);
  }
  function setTool(t) { S.tool = t; S.bar.querySelectorAll('.rt-tools button').forEach(function (b) { b.classList.toggle('on', b.dataset.t === t); }); var h = TOOLS.filter(function (x) { return x[0] === t; })[0]; S.bar.querySelector('#rthint').textContent = h ? h[2] + (t === 'clone' && !S.src ? ' (no source picked yet)' : '') : ''; }

  /* ---------- pointer to picture coordinates ---------- */
  function toImg(ev) {
    var e = S.e, r = document.getElementById('page').getBoundingClientRect(), z = r.width / pg().w, px = (ev.clientX - r.left) / z, py = (ev.clientY - r.top) / z;
    var a = -(e.rot || 0) * Math.PI / 180, dx = px - (e.x + e.w / 2), dy = py - (e.y + e.h / 2), lx = dx * Math.cos(a) - dy * Math.sin(a), ly = dx * Math.sin(a) + dy * Math.cos(a);
    if (e.flipX) lx = -lx; if (e.flipY) ly = -ly; lx += e.w / 2; ly += e.h / 2;
    return { x: lx / e.w * S.W, y: ly / e.h * S.H, inside: lx >= 0 && ly >= 0 && lx <= e.w && ly <= e.h, z: z };
  }
  function ringSize() { var e = S.e, r = document.getElementById('page').getBoundingClientRect(), z = r.width / pg().w, d = S.size / S.W * e.w * z; S.ring.style.width = S.ring.style.height = d + 'px'; }
  function brushR() { return Math.max(1, S.size / 2); }

  /* ---------- the brushes ---------- */
  function falloff(d, r) { var h = S.hard * r; if (d >= r) return 0; if (d <= h) return 1; var t = (r - d) / Math.max(1e-6, r - h); return t * t * (3 - 2 * t); }
  function region(cx, cy, r) { var x0 = clamp(Math.floor(cx - r), 0, S.W - 1), y0 = clamp(Math.floor(cy - r), 0, S.H - 1), x1 = clamp(Math.ceil(cx + r), 1, S.W), y1 = clamp(Math.ceil(cy + r), 1, S.H); return { x0: x0, y0: y0, w: Math.max(0, x1 - x0), h: Math.max(0, y1 - y0) }; }
  function grab(R, ox, oy) { var o = new Float32Array(R.w * R.h * 4), b = S.buf, i = 0; for (var y = 0; y < R.h; y++) for (var x = 0; x < R.w; x++) { var sx = clamp(R.x0 + x + (ox || 0), 0, S.W - 1), sy = clamp(R.y0 + y + (oy || 0), 0, S.H - 1), p = (sy * S.W + sx) * 4; o[i++] = b[p]; o[i++] = b[p + 1]; o[i++] = b[p + 2]; o[i++] = b[p + 3]; } return o; }
  function blurOf(a, w, h, k) {   // a separable box blur of a small region
    var t = new Float32Array(a.length), o = new Float32Array(a.length), c, x, y, i, n = 2 * k + 1;
    for (c = 0; c < 3; c++) { for (y = 0; y < h; y++) { var acc = 0; for (i = -k; i <= k; i++) acc += a[(y * w + clamp(i, 0, w - 1)) * 4 + c]; for (x = 0; x < w; x++) { t[(y * w + x) * 4 + c] = acc / n; acc += a[(y * w + clamp(x + k + 1, 0, w - 1)) * 4 + c] - a[(y * w + clamp(x - k, 0, w - 1)) * 4 + c]; } }
      for (x = 0; x < w; x++) { var ac = 0; for (i = -k; i <= k; i++) ac += t[(clamp(i, 0, h - 1) * w + x) * 4 + c]; for (y = 0; y < h; y++) { o[(y * w + x) * 4 + c] = ac / n; ac += t[(clamp(y + k + 1, 0, h - 1) * w + x) * 4 + c] - t[(clamp(y - k, 0, h - 1) * w + x) * 4 + c]; } } }
    for (i = 3; i < o.length; i += 4) o[i] = a[i]; return o;
  }
  function stamp(cx, cy) {
    var r = brushR(), R = region(cx, cy, r + 1); if (R.w < 1 || R.h < 1) return; var b = S.buf, W = S.W, t = S.tool, st = S.str, x, y, p, w, d;
    var cur = (t === 'blur' || t === 'sharpen' || t === 'smudge' || t === 'clone' || t === 'heal') ? grab(R) : null, bl = null, srcR = null;
    if (t === 'blur' || t === 'sharpen') bl = blurOf(cur, R.w, R.h, Math.max(1, Math.round(r / (t === 'blur' ? 5 : 8))));
    if (t === 'clone') { if (!S.src) return; srcR = grab(R, S.src.dx, S.src.dy); }
    if (t === 'heal') srcR = healSource(cx, cy, r, R);
    for (y = 0; y < R.h; y++) for (x = 0; x < R.w; x++) {
      d = Math.hypot(R.x0 + x - cx, R.y0 + y - cy); w = falloff(d, r); if (w <= 0) continue; p = ((R.y0 + y) * W + R.x0 + x) * 4; var q = (y * R.w + x) * 4;
      if (b[p + 3] === 0 && t !== 'clone' && t !== 'heal') continue;
      if (t === 'dodge') { var a = w * st * 0.3; b[p] += (255 - b[p]) * a; b[p + 1] += (255 - b[p + 1]) * a; b[p + 2] += (255 - b[p + 2]) * a; }
      else if (t === 'burn') { var a2 = w * st * 0.3; b[p] *= 1 - a2; b[p + 1] *= 1 - a2; b[p + 2] *= 1 - a2; }
      else if (t === 'blur') { var a3 = w * st; for (var c = 0; c < 3; c++) b[p + c] = cur[q + c] + (bl[q + c] - cur[q + c]) * a3; }
      else if (t === 'sharpen') { var a4 = w * st * 1.4; for (var c2 = 0; c2 < 3; c2++) b[p + c2] = cur[q + c2] + (cur[q + c2] - bl[q + c2]) * a4; }
      else if (t === 'smudge') { if (S.carry) { var a5 = w * (0.25 + st * 0.7); for (var c3 = 0; c3 < 4; c3++) b[p + c3] = cur[q + c3] + (S.carry[q + c3] - cur[q + c3]) * a5; } }
      else if (t === 'clone' || t === 'heal') { if (!srcR) continue; var a6 = w * (t === 'heal' ? Math.min(1, 0.55 + st * 0.6) : st * 1.1); a6 = Math.min(1, a6); for (var c4 = 0; c4 < 4; c4++) b[p + c4] = cur[q + c4] + (srcR[q + c4] - cur[q + c4]) * a6; }
      else if (t === 'redeye') { var rr = b[p], gg = b[p + 1], bb = b[p + 2], mx = Math.max(gg, bb); if (rr > mx * 1.35 + 18) { var nr = mx * 0.85, a7 = Math.min(1, w * (0.6 + st)); b[p] = rr + (nr - rr) * a7; b[p + 1] = gg * (1 - a7 * 0.25); b[p + 2] = bb * (1 - a7 * 0.25); } }
    }
    if (t === 'smudge') { var nc = grab(R); if (!S.carry || S.carry.length !== nc.length) S.carry = nc; else for (var i = 0; i < nc.length; i++) S.carry[i] = S.carry[i] * (1 - 0.4) + nc[i] * 0.4; }
    S.cx.putImageData(S.img, 0, 0, R.x0, R.y0, R.w, R.h); if (S.ov) S.ov.getContext('2d').drawImage(S.cv, R.x0, R.y0, R.w, R.h, R.x0, R.y0, R.w, R.h);
  }
  // the healing source: the neighbour spot whose surroundings look most like the spot under the brush, shifted to match its average color
  function healSource(cx, cy, r, R) {
    var best = null, bs = 1e18, ring = []; for (var a = 0; a < 16; a++) { var an = a / 16 * Math.PI * 2; ring.push([Math.cos(an) * r * 1.25, Math.sin(an) * r * 1.25]); }
    var px = function (x, y) { x = clamp(Math.round(x), 0, S.W - 1); y = clamp(Math.round(y), 0, S.H - 1); var p = (y * S.W + x) * 4; return [S.buf[p], S.buf[p + 1], S.buf[p + 2]]; };
    var dst = ring.map(function (q) { return px(cx + q[0], cy + q[1]); }), dm = [0, 0, 0]; dst.forEach(function (c) { dm[0] += c[0] / 16; dm[1] += c[1] / 16; dm[2] += c[2] / 16; });
    for (var k = 0; k < 12; k++) {
      var an2 = k / 12 * Math.PI * 2 + 0.3, dist = r * 2.9, ox = Math.cos(an2) * dist, oy = Math.sin(an2) * dist; if (cx + ox < r || cy + oy < r || cx + ox > S.W - r || cy + oy > S.H - r) continue;
      var err = 0, sm = [0, 0, 0]; ring.forEach(function (q, i) { var c = px(cx + ox + q[0], cy + oy + q[1]); err += Math.abs(c[0] - dst[i][0]) + Math.abs(c[1] - dst[i][1]) + Math.abs(c[2] - dst[i][2]); sm[0] += c[0] / 16; sm[1] += c[1] / 16; sm[2] += c[2] / 16; });
      if (err < bs) { bs = err; best = { ox: ox, oy: oy, sm: sm }; }
    }
    if (!best) return null; var s = grab(R, best.ox, best.oy), sh = [dm[0] - best.sm[0], dm[1] - best.sm[1], dm[2] - best.sm[2]];
    for (var i = 0; i < s.length; i += 4) { s[i] = clamp(s[i] + sh[0], 0, 255); s[i + 1] = clamp(s[i + 1] + sh[1], 0, 255); s[i + 2] = clamp(s[i + 2] + sh[2], 0, 255); } return s;
  }

  /* ---------- painting ---------- */
  function down(ev) {
    if (!S || ev.button) return; if (S.bar.contains(ev.target)) return; var pt = toImg(ev); if (!pt.inside) return;
    ev.preventDefault(); ev.stopPropagation();
    if (S.tool === 'clone' && ev.altKey) { S.src = { x: pt.x, y: pt.y, dx: 0, dy: 0, set: true }; S.bar.querySelector('#rthint').textContent = 'Source picked. Now paint where the copy should go.'; return; }
    if (S.tool === 'clone' && !S.src) { X.toast('Alt-click on the part you want to copy first!'); return; }
    S.down = true; S.undo.push(new Uint8ClampedArray(S.buf)); if (S.undo.length > 4) S.undo.shift(); S.last = pt; S.carry = null; S.cloneFrom = S.tool === 'clone' ? { x: pt.x, y: pt.y } : null;
    if (S.tool === 'clone') { S.src.dx = S.src.x - pt.x; S.src.dy = S.src.y - pt.y; }
    try { S.cv.setPointerCapture && 0; } catch (e) { /* none */ } stamp(pt.x, pt.y);
  }
  function move(ev) {
    if (!S) return; var pt = toImg(ev); if (S.ring) { S.ring.style.left = ev.clientX + 'px'; S.ring.style.top = ev.clientY + 'px'; ringSize(); S.ring.style.display = pt.inside || S.down ? 'block' : 'none'; }
    if (!S.down) return; ev.preventDefault(); ev.stopPropagation(); var dx = pt.x - S.last.x, dy = pt.y - S.last.y, dist = Math.hypot(dx, dy), step = Math.max(1, brushR() * 0.22), n = Math.floor(dist / step);
    if (S.tool === 'redeye') return;
    for (var i = 1; i <= n; i++) stamp(S.last.x + dx * i / n, S.last.y + dy * i / n); if (n >= 1) S.last = pt;
  }
  function up(ev) { if (!S || !S.down) return; S.down = false; S.carry = null; ev.stopPropagation(); }
  function undo() { if (!S || !S.undo.length) return; S.buf.set(S.undo.pop()); S.cx.putImageData(S.img, 0, 0); if (S.ov) S.ov.getContext('2d').drawImage(S.cv, 0, 0); }
  function keys(ev) { if (!S) return; if (ev.key === 'Escape') { ev.preventDefault(); end(false); } else if ((ev.metaKey || ev.ctrlKey) && ev.key.toLowerCase() === 'z') { ev.preventDefault(); ev.stopPropagation(); undo(); } else if (ev.key === 'Enter') { ev.preventDefault(); end(true); } }

  var b = X.btn('auto', 'Retouch', function () { start('dodge'); }); if (b && b.querySelector('svg')) b.querySelector('svg').innerHTML = PHV_ALL.retouch;
  window.PallyRetouch = { start: start, end: end };
})();
