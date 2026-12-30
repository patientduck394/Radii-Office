/* Vida, part 3: the editor. Media bin, preview with on-canvas handles, transport, timeline, inspector with keyframes, export and files. */
(function () {
  'use strict';
  const V = window.Vida, clamp = V.clamp, esc = V.esc;
  const $ = (id) => document.getElementById(id);
  const el = (t, c, h) => { const e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
  const fmt = (t) => { t = Math.max(0, t); const m = Math.floor(t / 60), s = Math.floor(t % 60), cs = Math.floor((t * 100) % 100); return String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0') + '.' + String(cs).padStart(2, '0'); };
  const r2 = (v) => Math.round(v * 100) / 100;
  let toastT = 0; const toast = (m) => { const t = $('toast'); t.textContent = m; t.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove('on'), 2400); };
  document.querySelectorAll('[data-i]').forEach((e) => { e.innerHTML = V.icon(e.dataset.i); });

  // ---------- state ----------
  let sel = null, T = 0, playing = false, loop = false, lastNow = 0, pps = 80, snapOn = true, autoKey = false, vzoom = null, panX = 0, panY = 0, handOn = false, exporting = false, ltab = 'media';
  const ROWH = 46;
  const P = () => V.proj;
  const selClip = () => (sel ? V.clipOf(sel) : null);
  const cv = $('cv'), cx = cv.getContext('2d');

  // ---------- redraw plumbing ----------
  let rf = 0; const requestRender = () => { if (rf) return; rf = requestAnimationFrame(() => { rf = 0; renderNow(); }); };
  if (window.KDText) KDText.onReady(() => requestRender());   // a Keydown text picture finished: show it
  if (window.RadiiFonts) RadiiFonts.onChange(() => { try { renderNow(); if (typeof renderInspector === 'function') renderInspector(); } catch (e) { } });
  function renderNow() { V.drawFrame(cx, T); drawOverlay(); updateTime(); }
  V.onSeeked = requestRender;
  let snapTm = 0; const commitSoon = () => { V.autosave(); clearTimeout(snapTm); snapTm = setTimeout(() => V.snap(), 350); };
  const commit = () => { V.autosave(); V.snap(); };
  V.onHist = () => { $('undo').disabled = V.histI <= 0; $('redo').disabled = V.histI >= V.hist.length - 1; };
  V.onChange = () => { if (sel && !selClip()) sel = null; V.prefetchSound(); sizeStage(); buildKfPick(); buildTimeline(); renderInspector(); renderLeft(); renderNow(); V.autosave(); };

  // ---------- the stage ----------
  const isFull = () => document.fullscreenElement === $('viewport') || document.webkitFullscreenElement === $('viewport') || $('viewport').classList.contains('pfs');
  function stageScale() { const vp = $('viewport'); if (isFull()) return Math.max(0.05, Math.min(vp.clientWidth / P().w, vp.clientHeight / P().h)); const fit = Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h); return Math.max(0.05, vzoom == null ? fit : fit * vzoom); }
  function sizeStage() {
    const p = P(); if (cv.width !== p.w || cv.height !== p.h) { cv.width = p.w; cv.height = p.h; }
    const s = stageScale(), w = $('stagewrap'); w.style.width = Math.round(p.w * s) + 'px'; w.style.height = Math.round(p.h * s) + 'px'; $('vzoom').textContent = vzoom == null ? 'Fit' : Math.round(s * 100) + '%'; w.style.transform = isFull() ? 'translate(-50%,-50%)' : 'translate(-50%,-50%) translate(' + Math.round(panX) + 'px,' + Math.round(panY) + 'px)';
  }
  new ResizeObserver(() => { sizeStage(); drawOverlay(); }).observe($('viewport'));
  // ---------- the camera: move around, zoom to the cursor, jump to a spot (this changes what you see, never the video) ----------
  const ZMIN = 0.05, ZMAX = 16;
  const fitScale = () => { const vp = $('viewport'); return Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h); };
  function applyView() { sizeStage(); drawOverlay(); readout(); }
  // zoom to a new level, keeping the spot under (mx, my) (measured from the middle of the preview area) where it is
  function zoomTo(z, mx, my) {
    const fit = fitScale(), old = vzoom == null ? 1 : vzoom, nz = clamp(z, ZMIN, ZMAX), k = nz / old;
    panX = mx - (mx - panX) * k; panY = my - (my - panY) * k; vzoom = nz; if (Math.abs(nz - 1) < 1e-6 && Math.abs(panX) < 1 && Math.abs(panY) < 1) vzoom = null; applyView();
  }
  const zoomBy = (f, ev) => { const vp = $('viewport').getBoundingClientRect(); zoomTo((vzoom == null ? 1 : vzoom) * f, ev ? ev.clientX - vp.left - vp.width / 2 : 0, ev ? ev.clientY - vp.top - vp.height / 2 : 0); };
  const viewFit = () => { vzoom = null; panX = panY = 0; applyView(); };
  const viewActual = () => { vzoom = 1 / fitScale(); panX = panY = 0; applyView(); };   // one video pixel per screen pixel
  const viewCenter = () => { panX = panY = 0; applyView(); };
  // jump straight to a spot, in video pixels from the top left corner (the middle of the picture is width/2, height/2)
  function goTo(x, y, z) { if (z) vzoom = clamp(z, ZMIN, ZMAX); const s = stageScale(); panX = -(x - P().w / 2) * s; panY = -(y - P().h / 2) * s; applyView(); }
  const viewToSel = () => { const c = selClip(); if (!c) { toast('Pick a clip first!'); return; } const b = boxOf(c); const fit = fitScale(), vp = $('viewport'); const need = Math.min((vp.clientWidth * 0.8) / Math.max(40, b.w * kx(b)), (vp.clientHeight * 0.8) / Math.max(40, b.h * ky(b))); goTo(b.x, b.y, clamp(need / fit, ZMIN, ZMAX)); };
  $('vzoomin').onclick = () => zoomBy(1.25); $('vzoomout').onclick = () => zoomBy(1 / 1.25);
  $('vzoom').onclick = viewFit;   // the hand, zoom to the picked clip and actual size still work with the H, F and 1 keys
  function setHand(on) { handOn = on; const hb = $('vhand'); if (hb) hb.classList.toggle('on', on); $('viewport').classList.toggle('handing', on); }
  // wheel or two finger swipe moves around; Ctrl (or a pinch) zooms to the cursor; Shift swaps the swipe direction
  $('viewport').addEventListener('wheel', (e) => {
    if (e.target.closest && e.target.closest('input,select,textarea')) return; e.preventDefault();
    if (e.ctrlKey || e.metaKey) { zoomBy(Math.exp(-e.deltaY * (e.deltaMode ? 0.05 : 0.0025)), e); return; }
    const k = e.deltaMode === 1 ? 16 : 1; let dx = e.deltaX * k, dy = e.deltaY * k; if (e.shiftKey && !dx) { dx = dy; dy = 0; } panX -= dx; panY -= dy; applyView();
  }, { passive: false });
  // drag to move: the Hand tool, the middle mouse button, or any drag on the empty area around the picture
  $('viewport').addEventListener('pointerdown', (e) => {
    if (exporting || tool) return;
    const empty = e.target === $('viewport'), mid = e.button === 1;
    if (!(mid || (e.button === 0 && (handOn || empty)))) return;
    e.preventDefault(); e.stopImmediatePropagation(); const x0 = e.clientX, y0 = e.clientY, p0 = [panX, panY], vp = $('viewport'); vp.classList.add('panning'); try { vp.setPointerCapture(e.pointerId); } catch (er) { /* fine */ }
    const mv = (ev) => { panX = p0[0] + ev.clientX - x0; panY = p0[1] + ev.clientY - y0; applyView(); };
    const up = () => { vp.classList.remove('panning'); vp.removeEventListener('pointermove', mv); vp.removeEventListener('pointerup', up); vp.removeEventListener('pointercancel', up); };
    vp.addEventListener('pointermove', mv); vp.addEventListener('pointerup', up); vp.addEventListener('pointercancel', up);
  }, true);
  $('viewport').addEventListener('dblclick', (e) => { if (e.target === $('viewport')) viewFit(); });
  // where the pointer is, in video pixels (so far away spots can be read off exactly)
  function readout(ev) { const r = cv.getBoundingClientRect(); if (ev) { const s = r.width / P().w; $('vpos').textContent = Math.round((ev.clientX - r.left) / s) + ', ' + Math.round((ev.clientY - r.top) / s) + ' px'; } else if (!$('vpos').textContent) $('vpos').textContent = '0, 0 px'; }
  $('viewport').addEventListener('pointermove', readout);
  $('vpos').title = 'Where the pointer is on the video, in pixels. Click to jump somewhere!';
  $('vpos').onclick = () => { const v = prompt('Jump to a spot: x, y and optionally a zoom in percent (like 1200, 300, 200)', Math.round(P().w / 2) + ', ' + Math.round(P().h / 2)); if (!v) return; const n = v.split(/[ ,]+/).map(Number).filter((q) => Number.isFinite(q)); if (n.length < 2) { toast('Type two numbers, like 1200, 300!'); return; } goTo(n[0], n[1], n[2] ? (n[2] / 100) / fitScale() * 1 : 0); };

  // ---------- on-canvas selection: move, scale and rotate with handles ----------
  const kx = (b) => b.sc * (b.sx == null ? 1 : b.sx), ky = (b) => b.sc * (b.sy == null ? 1 : b.sy);   // how much the box is stretched across and down
  function boxOf(c) { const b = c._b; if (!b || T < c.start || T >= c.start + c.dur) return null; return b; }
  function drawOverlay() {
    const ov = $('ov'); ov.textContent = ''; if (isFull()) return; ov.style.cursor = tool ? 'crosshair' : ''; if (tool) { paintTool(ov); return; } const c = selClip(); if (!c || exporting) return; const b = boxOf(c); if (!b) return;
    if (V.cropEdit === c.id) { drawCropOverlay(ov, c, b); return; }
    const s = stageScale(), w = b.w * kx(b) * s, h = b.h * ky(b) * s, d = el('div', 'selbox'); d.style.cssText = 'left:' + (b.x * s - w / 2) + 'px;top:' + (b.y * s - h / 2) + 'px;width:' + w + 'px;height:' + h + 'px;transform:rotate(' + b.rot + 'deg)';
    [['nw', 0, 0], ['ne', 1, 0], ['sw', 0, 1], ['se', 1, 1], ['n', 0.5, 0], ['s', 0.5, 1], ['w', 0, 0.5], ['e', 1, 0.5]].forEach(([k, px, py]) => { const hd = el('i', 'hd ' + k); hd.dataset.h = k; hd.style.cssText = 'left:' + px * 100 + '%;top:' + py * 100 + '%'; d.appendChild(hd); });
    const rl = el('i', 'rotline'); rl.style.cssText = 'left:calc(50% - 1px);top:-26px;height:26px'; d.appendChild(rl); const rh = el('i', 'hd rot'); rh.dataset.h = 'rot'; rh.style.cssText = 'left:50%;top:-26px'; d.appendChild(rh);
    d.style.pointerEvents = 'none'; ov.appendChild(d);
  }
  // where the whole (uncropped) picture sits on the canvas: its middle, its size and its turn
  function fullBoxOf(c, b) {
    const cp = V.cropOf(c) || { l: 0, t: 0, r: 0, b: 0 }, fw = b.w / (1 - cp.l - cp.r), fh = b.h / (1 - cp.t - cp.b), a = b.rot * Math.PI / 180, ox = (cp.l - cp.r) / 2 * fw * kx(b), oy = (cp.t - cp.b) / 2 * fh * ky(b);
    return { x: b.x - (ox * Math.cos(a) - oy * Math.sin(a)), y: b.y - (ox * Math.sin(a) + oy * Math.cos(a)), w: fw, h: fh, rot: b.rot, kx: kx(b), ky: ky(b) };
  }
  function drawCropOverlay(ov, c, b) {
    const s = stageScale(), F = fullBoxOf(c, b), cp = V.cropOf(c) || { l: 0, t: 0, r: 0, b: 0 }, w = F.w * F.kx * s, h = F.h * F.ky * s;
    const d = el('div', 'selbox cropfull'); d.style.cssText = 'left:' + (F.x * s - w / 2) + 'px;top:' + (F.y * s - h / 2) + 'px;width:' + w + 'px;height:' + h + 'px;transform:rotate(' + F.rot + 'deg)';
    const k = el('div', 'croprect'); k.style.cssText = 'left:' + cp.l * 100 + '%;top:' + cp.t * 100 + '%;right:' + cp.r * 100 + '%;bottom:' + cp.b * 100 + '%'; d.appendChild(k);
    [['nw', 0, 0], ['ne', 1, 0], ['sw', 0, 1], ['se', 1, 1], ['n', 0.5, 0], ['s', 0.5, 1], ['w', 0, 0.5], ['e', 1, 0.5]].forEach(([n, px, py]) => { const hd = el('i', 'hd ' + n + ' crophd'); hd.dataset.h = 'c:' + n; hd.style.cssText = 'left:' + px * 100 + '%;top:' + py * 100 + '%'; k.appendChild(hd); });
    d.style.pointerEvents = 'none'; ov.appendChild(d);
  }
  function hitClip(px, py) {   // px, py in canvas pixels; the top-most clip under the point
    const p = P();
    for (let ti = 0; ti < p.tracks.length; ti++) {
      if (p.tracks[ti].hidden || p.tracks[ti].locked) continue;
      const list = p.clips.filter((c) => c.track === ti && c.type !== 'audio' && T >= c.start && T < c.start + c.dur && c._b);
      for (let i = list.length - 1; i >= 0; i--) {
        const c = list[i], b = c._b, a = -b.rot * Math.PI / 180, dx = px - b.x, dy = py - b.y, lx = (dx * Math.cos(a) - dy * Math.sin(a)) / Math.max(1e-3, kx(b)), ly = (dx * Math.sin(a) + dy * Math.cos(a)) / Math.max(1e-3, ky(b));
        if (Math.abs(lx) <= b.w / 2 && Math.abs(ly) <= b.h / 2) return c;
      }
    }
    return null;
  }
  let drag = null;
  // dragging a side handle stretches the clip one way only (Scale X or Scale Y)
  function stretchDrag(c, b, h, px, py) {
    const axis = h === 'w' || h === 'e' ? 'x' : 'y', a = b.rot * Math.PI / 180, ux = axis === 'x' ? Math.cos(a) : -Math.sin(a), uy = axis === 'x' ? Math.sin(a) : Math.cos(a);
    return { kind: 'sxy', c: c, axis: axis, d0: Math.abs((px - b.x) * ux + (py - b.y) * uy), s0: V.valueAt(c, axis === 'x' ? 'sx' : 'sy', T - c.start) };
  }
  // a new speed stretches or shrinks the clip so it shows the same piece of film. At 0 (a frozen frame) there is no such length, so it goes back to the length at normal speed
  function setSpeed(c, v) {
    if (v === c.speed) return;
    if (c.speed > 0) c.film = c.dur * c.speed;
    const film = c.film || c.dur; c.dur = v > 0 ? film / v : film; c.speed = v;
  }
  function setProp(c, prop, v) { const tl = clamp(T - c.start, 0, c.dur); if (autoKey || V.kfList(c, prop).length) V.setKey(c, prop, tl, v); else if (prop === 'speed') setSpeed(c, v); else if (prop.startsWith('fx_')) c.fx[prop.slice(3)] = v; else if (prop.startsWith('bend_')) { const bf = V.bendOf(c); if (bf) bf[prop.slice(5)] = v; } else if (prop === 'hp') c.hp = v <= V.FILTER_MIN ? 0 : v; else if (prop === 'lp') c.lp = v >= V.FILTER_MAX ? 0 : v; else if (prop === 'vol' || prop === 'round') c[prop] = v; else if ((prop === 'w' || prop === 'h') && c.shape) c.shape[prop] = Math.max(2, v); else c.p[prop] = v; }
  // ---------- full screen: just the picture on black, with a small bar that hides itself ----------
  let fsHide = 0;
  const fsShow = () => { const b = $('fsbar'); b.classList.add('show'); $('viewport').style.cursor = ''; clearTimeout(fsHide); fsHide = setTimeout(() => { if (playing) { b.classList.remove('show'); $('viewport').style.cursor = 'none'; } }, 2500); };
  function toggleFull() {
    const vp = $('viewport');
    if (vp.classList.contains('pfs')) { vp.classList.remove('pfs'); onFull(); return; }
    if (document.fullscreenElement === vp || document.webkitFullscreenElement === vp) { (document.exitFullscreen || document.webkitExitFullscreen).call(document); return; }
    if (V.cropEdit) { V.cropEdit = null; renderInspector(); }
    // when the browser does not allow real full screen (for example inside another page), the preview fills the window instead
    const fallback = () => { vp.classList.add('pfs'); onFull(); };
    const rq = vp.requestFullscreen || vp.webkitRequestFullscreen; if (!rq) { fallback(); return; }
    try { const r = rq.call(vp); if (r && r.catch) r.catch(fallback); } catch (e) { fallback(); }
  }
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && $('viewport').classList.contains('pfs')) { e.stopPropagation(); toggleFull(); } }, true);
  const onFull = () => {
    const f = isFull(); document.body.classList.toggle('fs', f);
    if (f) { fsShow(); fsTick(); } else { clearTimeout(fsHide); $('viewport').style.cursor = ''; $('fsbar').classList.remove('show'); }
    sizeStage(); drawOverlay(); renderNow();
  };
  document.addEventListener('fullscreenchange', onFull); document.addEventListener('webkitfullscreenchange', onFull);
  function fsTick() {
    if (!isFull()) return; const end = Math.max(V.endTime(), 0.01), sk = $('fsseek');
    if (document.activeElement !== sk) { sk.max = end; sk.value = Math.min(T, end); } $('fstime').textContent = fmt(T); $('fstotal').textContent = fmt(end);
    $('fsplay').innerHTML = V.icon(playing ? 'pause' : 'play'); requestAnimationFrame(fsTick);
  }
  $('vfull').onclick = toggleFull; $('fsexit').innerHTML = V.icon('fsexit'); $('fsexit').onclick = toggleFull; $('fsplay').onclick = (e) => { e.stopPropagation(); playing ? pause() : play(); fsShow(); };
  $('fsseek').addEventListener('input', () => { seek(parseFloat($('fsseek').value)); fsShow(); });
  $('viewport').addEventListener('mousemove', () => { if (isFull()) fsShow(); });
  $('ov').addEventListener('pointerdown', (e) => { if (!isFull()) return; e.stopImmediatePropagation(); e.preventDefault(); playing ? pause() : play(); fsShow(); }, true);
  document.addEventListener('keydown', (e) => { if (e.shiftKey && (e.key === 'F' || e.key === 'f') && !/INPUT|TEXTAREA|SELECT/.test((e.target || {}).tagName || '')) { e.preventDefault(); toggleFull(); } });
  $('ov').addEventListener('pointerdown', (e) => {
    if (e.button !== 0 || exporting) return; const r = cv.getBoundingClientRect(), s = r.width / P().w, px = (e.clientX - r.left) / s, py = (e.clientY - r.top) / s; const h = e.target.dataset && e.target.dataset.h, c = selClip();
    if (h && h.startsWith('c:') && c && c._b) { $('ov').setPointerCapture(e.pointerId); drag = { kind: 'crop', c: c, edge: h.slice(2), F: fullBoxOf(c, c._b), k0: Object.assign({ l: 0, t: 0, r: 0, b: 0 }, c.crop) }; return; }
    if (h && c && c._b) {
      const b = c._b; $('ov').setPointerCapture(e.pointerId);
      if (h === 'rot') drag = { kind: 'rot', c: c, a0: Math.atan2(py - b.y, px - b.x), r0: V.valueAt(c, 'rot', T - c.start) };
      else if (h.length === 1) drag = stretchDrag(c, b, h, px, py);
      else drag = { kind: 'sc', c: c, d0: Math.hypot(px - b.x, py - b.y), s0: V.valueAt(c, 'sc', T - c.start) };
      return;
    }
    // the little handle boxes have no pointer events of their own; test them by position
    if (c && c._b && V.cropEdit !== c.id) { const b = c._b, a = b.rot * Math.PI / 180, hw = b.w * kx(b) / 2, hh = b.h * ky(b) / 2, near = (lx, ly) => { const X = b.x + lx * Math.cos(a) - ly * Math.sin(a), Y = b.y + lx * Math.sin(a) + ly * Math.cos(a); return Math.hypot(px - X, py - Y) < 14 / s; };
      if (near(0, -hh - 26 / s)) { $('ov').setPointerCapture(e.pointerId); drag = { kind: 'rot', c: c, a0: Math.atan2(py - b.y, px - b.x), r0: V.valueAt(c, 'rot', T - c.start) }; return; }
      for (const [k, lx, ly] of [['w', -hw, 0], ['e', hw, 0], ['n', 0, -hh], ['s', 0, hh]]) if (near(lx, ly)) { $('ov').setPointerCapture(e.pointerId); drag = stretchDrag(c, b, k, px, py); return; }
      if (near(-hw, -hh) || near(hw, -hh) || near(-hw, hh) || near(hw, hh)) { $('ov').setPointerCapture(e.pointerId); drag = { kind: 'sc', c: c, d0: Math.hypot(px - b.x, py - b.y), s0: V.valueAt(c, 'sc', T - c.start) }; return; } }
    const hit = hitClip(px, py); if (!hit) { select(null); return; } if (hit.id !== sel) select(hit.id);
    $('ov').setPointerCapture(e.pointerId); drag = { kind: 'move', c: hit, x0: V.valueAt(hit, 'x', T - hit.start), y0: V.valueAt(hit, 'y', T - hit.start), px: px, py: py, moved: false };
  });
  $('ov').addEventListener('pointermove', (e) => {
    if (!drag) return; const r = cv.getBoundingClientRect(), s = r.width / P().w, px = (e.clientX - r.left) / s, py = (e.clientY - r.top) / s, c = drag.c;
    if (drag.kind === 'move') { let nx = drag.x0 + px - drag.px, ny = drag.y0 + py - drag.py; const tol = 8 / s; if (Math.abs(nx - P().w / 2) < tol) nx = P().w / 2; if (Math.abs(ny - P().h / 2) < tol) ny = P().h / 2; setProp(c, 'x', Math.round(nx)); setProp(c, 'y', Math.round(ny)); drag.moved = true; }
    else if (drag.kind === 'crop') {
      const F = drag.F, a = -F.rot * Math.PI / 180, dx = px - F.x, dy = py - F.y, lx = (dx * Math.cos(a) - dy * Math.sin(a)) / F.kx / F.w + 0.5, ly = (dx * Math.sin(a) + dy * Math.cos(a)) / F.ky / F.h + 0.5, k = c.crop || (c.crop = { l: 0, t: 0, r: 0, b: 0 }), ed = drag.edge, g = 0.05;
      if (ed.includes('w')) k.l = clamp(lx, 0, 1 - k.r - g); if (ed.includes('e')) k.r = clamp(1 - lx, 0, 1 - k.l - g); if (ed.includes('n')) k.t = clamp(ly, 0, 1 - k.b - g); if (ed.includes('s')) k.b = clamp(1 - ly, 0, 1 - k.t - g);
      if (e.shiftKey && ed.length === 2) { /* keep the shape it had */ }
      renderNow(); drawOverlay(); return;
    }
    else if (drag.kind === 'sxy') { const b = c._b, a = b.rot * Math.PI / 180, ux = drag.axis === 'x' ? Math.cos(a) : -Math.sin(a), uy = drag.axis === 'x' ? Math.sin(a) : Math.cos(a), now = Math.abs((px - b.x) * ux + (py - b.y) * uy); setProp(c, drag.axis === 'x' ? 'sx' : 'sy', r2(clamp(drag.s0 * now / Math.max(1, drag.d0), 0.02, 40))); }
    else if (drag.kind === 'sc') { const b = c._b; setProp(c, 'sc', r2(clamp(drag.s0 * Math.hypot(px - b.x, py - b.y) / Math.max(1, drag.d0), 0.02, 40))); }
    else { const b = c._b; let rot = drag.r0 + (Math.atan2(py - b.y, px - b.x) - drag.a0) * 180 / Math.PI; if (e.shiftKey) rot = Math.round(rot / 15) * 15; setProp(c, 'rot', Math.round(rot)); }
    renderNow(); refreshInspectorValues();
  });
  const endDrag = () => { if (!drag) return; drag = null; commit(); buildTimeline(); renderInspector(); };
  $('ov').addEventListener('pointerup', endDrag); $('ov').addEventListener('pointercancel', endDrag);


  // ---------- effects: add them from the FX tab, shape them in the Inspector ----------
  function addFx(type) {
    const c = selClip(); if (!c || c.type === 'audio') { toast('Select a picture, video, text or shape clip first'); return; }
    const f = V.fxNew(type, c); c.fxs = c.fxs || []; c.fxs.push(f); commit(); renderInspector(); renderNow(); toast(V.FX[type].name + ' added');
    const s = document.getElementById('fxsec'); if (s) s.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
    if (type === 'cutout') startTrace(c, f);
  }
  function fxSection(c) {
    const s = sec('Effects'); s.id = 'fxsec'; const list = c.fxs || [];
    if (!list.length) s.appendChild(el('p', 'note', 'No effects yet. Open the FX tab on the left and click one to add it to this clip.'));
    list.forEach((f, i) => { if (V.FX[f.type]) s.appendChild(fxCard(c, f, i)); });
    const add = el('button', 'btn', V.icon('fx_glow') + 'Add an effect'); add.onclick = () => { ltab = 'fx'; document.querySelectorAll('#ltabs button').forEach((x) => x.classList.toggle('on', x.dataset.t === 'fx')); renderLeft(); }; s.appendChild(add); rbody.appendChild(s);
  }
  function fxCard(c, f, i) {
    const d = V.FX[f.type], card = el('div', 'fxc' + (f.on === false ? ' off' : '')), head = el('div', 'fxh');
    head.appendChild(el('span', 'fxi', V.icon(d.icon))); head.appendChild(el('b', '', d.name)); head.appendChild(el('span', 'sp'));
    const on = el('input'); on.type = 'checkbox'; on.checked = f.on !== false; on.title = 'Turn this effect on or off'; on.onchange = () => { f.on = on.checked; card.classList.toggle('off', !f.on); commit(); renderNow(); }; head.appendChild(on);
    const mv = (dir) => () => { const j = i + dir; if (j < 0 || j >= c.fxs.length) return; [c.fxs[i], c.fxs[j]] = [c.fxs[j], c.fxs[i]]; commit(); renderInspector(); renderNow(); };
    const ub = el('button', 'ib', V.icon('down')); ub.style.transform = 'rotate(180deg)'; ub.title = 'Run earlier'; ub.onclick = mv(-1); const db = el('button', 'ib', V.icon('down')); db.title = 'Run later'; db.onclick = mv(1);
    const xb = el('button', 'ib', V.icon('x')); xb.title = 'Remove this effect'; xb.onclick = () => { const wasBend = f.type === 'bend' && c.p && f === V.bendOf(c); c.fxs.splice(i, 1); if (wasBend && c.kf) { const nb = V.bendOf(c); V.BENDKEYS.forEach((q) => { if (!nb) delete c.kf['bend_' + q[1]]; }); } commit(); renderInspector(); renderNow(); };
    head.append(ub, db, xb); card.appendChild(head); card.appendChild(el('p', 'note fxd', d.desc));
    d.ps.forEach((p) => {
      if (p.when && !p.when(f)) return;
      if (f.type === 'bend' && c.p && f === V.bendOf(c) && (p.k === 'angle' || p.k === 'start')) { card.appendChild(mediaRow(c, 'bend_' + p.k, { lo: p.min, hi: p.max, box: true, min: p.min, max: p.max })); return; }
      if (p.kind === 'num') { const n = num(r2(f[p.k]), (x) => { f[p.k] = clamp(x, p.min, p.max); s2.value = f[p.k]; touchC(); }, { step: p.step }), s2 = sld(f[p.k], p.min, p.max, p.step, (x) => { f[p.k] = x; n.value = r2(x); touchC(); }); n.classList.add('num'); const w = el('div', 'ctl'); w.append(s2, n); card.appendChild(fr(p.label, w)); }
      else if (p.kind === 'color') { const i2 = el('input'); i2.type = 'color'; i2.value = f[p.k]; i2.oninput = () => { f[p.k] = i2.value; touchC(); }; card.appendChild(fr(p.label, i2)); }
      else if (p.kind === 'bool') { const i2 = el('input'); i2.type = 'checkbox'; i2.checked = !!f[p.k]; i2.onchange = () => { f[p.k] = i2.checked; touchC(); if (d.ps.some((q) => q.when)) renderInspector(); }; card.appendChild(fr(p.label, i2)); }
      else if (p.kind === 'choice') card.appendChild(fr(p.label, sel2(p.options, f[p.k], (v) => { if (p.k === 'unit' && f.type === 'punch') { if (v === 'sec' && f.unit !== 'sec') f.every = Math.max(0.1, Math.min(10, Math.round(60 / (f.bpm || 120) * 100) / 100)); else if (v !== 'sec' && f.unit === 'sec') f.bpm = Math.max(6, Math.min(600, Math.round(60 / (f.every || 0.5)))); }
      if (p.k === 'unit' && (f.type === 'wiggle' || f.type === 'flip')) { const lo = f.type === 'flip' ? 6 : 18; if (v === 'sec' && f.unit !== 'sec') f.speed = Math.round((f.bpm || (f.type === 'flip' ? 90 : 107)) / 60 * 100) / 100; else if (v !== 'sec' && f.unit === 'sec') f.bpm = Math.max(lo, Math.min(480, Math.round((f.speed || (f.type === 'flip' ? 1.5 : 1.79)) * 60))); } f[p.k] = v; touchC(); if (d.ps.some((q) => q.when)) renderInspector(); })));
      else if (p.kind === 'text') { const i2 = el('input'); i2.type = 'text'; i2.maxLength = p.max || 60; i2.value = f[p.k] == null ? '' : f[p.k]; i2.oninput = () => { f[p.k] = i2.value; touchC(); }; card.appendChild(fr(p.label, i2)); }
    });
    if (d.pts) { const row = el('div', 'fxrow'); const tr = el('button', 'btn pri', V.icon('fx_cut') + 'Click points'); tr.title = 'Click around the shape to place a point at every corner'; tr.onclick = () => startTrace(c, f, 'points'); const fr2 = el('button', 'btn', 'Draw freehand'); fr2.title = 'Drag around the shape with the mouse'; fr2.onclick = () => startTrace(c, f, 'free'); const cl = el('button', 'btn', 'Clear'); cl.onclick = () => { f.pts = []; commit(); renderInspector(); renderNow(); }; row.append(tr, fr2); if (f.pts && f.pts.length >= 3) { const ed = el('button', 'btn', 'Edit points'); ed.title = 'Drag, add or delete the points of the outline'; ed.onclick = () => startEdit(c, f); row.appendChild(ed); } row.appendChild(cl); card.appendChild(row); card.appendChild(el('p', 'note fxd', f.pts && f.pts.length >= 3 ? f.pts.length + ' points traced. The outline follows the clip if you move or scale it.' : 'Nothing traced yet, so the whole clip shows. Press Click points and click around what you want to keep, one corner at a time. Backspace takes a point back, the orange dot or Enter finishes, Esc cancels. Edit points moves, adds (the small +) or deletes (Alt-click) points later.')); }
    if (d.pick) { const row = el('div', 'fxrow'); const pk = el('button', 'btn', V.icon('fx_key') + 'Pick the color from the picture'); pk.onclick = () => startPick(c, f); row.appendChild(pk); card.appendChild(row); }
    return card;
  }
  // ---------- the stage tools: trace a shape for Cutout, pick a color for Chroma Key ----------
  let tool = null;
  const toCanvas = (e) => { const r = cv.getBoundingClientRect(), s = r.width / P().w; return [(e.clientX - r.left) / s, (e.clientY - r.top) / s]; };
  const toLocal = (c, p) => { const b = c._b, a = -b.rot * Math.PI / 180, dx = p[0] - b.x, dy = p[1] - b.y; return [(dx * Math.cos(a) - dy * Math.sin(a)) / kx(b) / b.w, (dx * Math.sin(a) + dy * Math.cos(a)) / ky(b) / b.h]; };
  function rdp(pts, eps) { if (pts.length < 3) return pts; let dmax = 0, idx = 0; const a = pts[0], b = pts[pts.length - 1], dx = b[0] - a[0], dy = b[1] - a[1], L = Math.hypot(dx, dy) || 1; for (let i = 1; i < pts.length - 1; i++) { const d = Math.abs((pts[i][0] - a[0]) * dy - (pts[i][1] - a[1]) * dx) / L; if (d > dmax) { dmax = d; idx = i; } } if (dmax > eps) { const l = rdp(pts.slice(0, idx + 1), eps), r = rdp(pts.slice(idx), eps); return l.slice(0, -1).concat(r); } return [a, b]; }
  function startTrace(c, f, mode) {
    if (!c._b || T < c.start || T >= c.start + c.dur) { toast('Move the playhead onto the clip first, so you can see it'); return; }
    cancelTool(); f._tr = true; tool = { kind: 'trace', mode: mode || 'free', c: c, f: f, pts: [], down: false, moved: false, poly: mode === 'points', cur: null }; renderNow(); drawOverlay();
  }
  // the outline is stored in the clip's own space, so these two turn a stage point into one and back
  const fromLocal = (c, u) => { const b = c._b, r = b.rot * Math.PI / 180, dx = u[0] * b.w * kx(b), dy = u[1] * b.h * ky(b); return [b.x + dx * Math.cos(r) - dy * Math.sin(r), b.y + dx * Math.sin(r) + dy * Math.cos(r)]; };
  function startEdit(c, f) {
    if (!c._b || T < c.start || T >= c.start + c.dur) { toast('Move the playhead onto the clip first, so you can see it'); return; }
    if (!f.pts || f.pts.length < 3) { toast('Make an outline first'); return; }
    cancelTool(); tool = { kind: 'edit', c: c, f: f, drag: -1, changed: false }; drawOverlay();
  }
  const hitR = () => 12 / (cv.getBoundingClientRect().width / P().w);
  function editHit(p) { const t = tool, pts = t.f.pts.map((u) => fromLocal(t.c, u)), r = hitR(); for (let i = 0; i < pts.length; i++) if (Math.hypot(p[0] - pts[i][0], p[1] - pts[i][1]) <= r) return { pt: i }; for (let i = 0; i < pts.length; i++) { const q = pts[(i + 1) % pts.length], m = [(pts[i][0] + q[0]) / 2, (pts[i][1] + q[1]) / 2]; if (Math.hypot(p[0] - m[0], p[1] - m[1]) <= r) return { mid: i }; } return null; }
  function finishEdit() { const t = tool; if (!t) return; tool = null; if (t.changed) commit(); renderInspector(); renderNow(); drawOverlay(); }
  function startPick(c, f) { if (!c._b || T < c.start || T >= c.start + c.dur) { toast('Move the playhead onto the clip first'); return; } cancelTool(); tool = { kind: 'pick', c: c, f: f }; drawOverlay(); }
  function cancelTool() { if (!tool) return; if (tool.kind === 'edit') { finishEdit(); return; } if (tool.f) delete tool.f._tr; tool = null; renderNow(); drawOverlay(); }
  function finishTrace() {
    const t = tool; if (!t || t.pts.length < 3) { toast('Draw around the shape first (at least 3 points)'); return; }
    const pts = t.mode === 'points' ? t.pts : rdp(t.pts, 2.2 / (stageScale() > 0 ? 1 : 1)); t.f.pts = pts.map((p) => toLocal(t.c, p).map((v) => Math.round(v * 10000) / 10000)); delete t.f._tr; tool = null; commit(); renderInspector(); renderNow(); drawOverlay(); toast('Cutout made! Use Edit points to nudge any point, or Soft edge to feather it');
  }
  function paintTool(ov) {
    if (!tool) return; const s = stageScale(), w = P().w * s, h = P().h * s, NS = 'http://www.w3.org/2000/svg';
    const msg = tool.kind === 'edit' ? 'Drag a dot to move it. Click a small + to add a point. Alt-click or double-click a dot to delete it. Press Enter when you are done.' : tool.kind === 'pick' ? 'Click the color you want to remove. Esc cancels.' : tool.mode === 'points' ? (tool.pts.length < 3 ? 'Click to place a point at each corner of the shape (' + tool.pts.length + ' so far). Backspace takes the last one back. Esc cancels.' : tool.pts.length + ' points. Click the orange dot, double-click or press Enter to finish. Backspace takes the last point back.') : (tool.poly ? 'Click to add corners. Click the first dot, double-click or press Enter to finish. Esc cancels.' : 'Draw around the part to keep: drag freehand, or click corners. Esc cancels.');
    if (tool.kind === 'pick') ov.appendChild(el('div', 'stagehint', msg));   // Cutout has no hint bubble over the picture: its card explains the tools
    const mkSvg = () => { const svg = document.createElementNS(NS, 'svg'); svg.setAttribute('class', 'trace'); svg.setAttribute('width', w); svg.setAttribute('height', h); return svg; };
    const node = (svg, tag, attrs) => { const n = document.createElementNS(NS, tag); Object.keys(attrs).forEach((k) => n.setAttribute(k, attrs[k])); svg.appendChild(n); return n; };
    if (tool.kind === 'trace' && (tool.pts.length || tool.cur)) {
      const svg = mkSvg(), P0 = tool.pts, d = P0.map((p) => (p[0] * s) + ',' + (p[1] * s)).join(' ');
      if (tool.mode === 'points' && P0.length >= 3) node(svg, 'polygon', { points: d, class: 'tr-fill' });
      node(svg, 'polyline', { points: d, class: 'tr-bg' }); node(svg, 'polyline', { points: d, class: 'tr-fg' });
      if (tool.mode === 'points' && tool.cur && P0.length) { const last = P0[P0.length - 1], c = tool.cur; node(svg, 'line', { x1: last[0] * s, y1: last[1] * s, x2: c[0] * s, y2: c[1] * s, class: 'tr-rub' }); if (P0.length >= 2) node(svg, 'line', { x1: c[0] * s, y1: c[1] * s, x2: P0[0][0] * s, y2: P0[0][1] * s, class: 'tr-rub faint' }); }
      if (tool.mode === 'points') P0.forEach((p, i) => { if (i) node(svg, 'circle', { cx: p[0] * s, cy: p[1] * s, r: 5, class: 'tr-pt' }); });
      if (P0.length) node(svg, 'circle', { cx: P0[0][0] * s, cy: P0[0][1] * s, r: 7, class: 'tr-dot' });
      ov.appendChild(svg);
    } else if (tool.kind === 'edit') {
      const svg = mkSvg(), pts = tool.f.pts.map((u) => fromLocal(tool.c, u)), d = pts.map((p) => (p[0] * s) + ',' + (p[1] * s)).join(' ');
      node(svg, 'polygon', { points: d, class: 'tr-fill' }); node(svg, 'polygon', { points: d, class: 'tr-bg tr-poly' }); node(svg, 'polygon', { points: d, class: 'tr-fg tr-poly' });
      pts.forEach((p, i) => { const q = pts[(i + 1) % pts.length]; node(svg, 'circle', { cx: (p[0] + q[0]) / 2 * s, cy: (p[1] + q[1]) / 2 * s, r: 4.5, class: 'tr-mid' }); });
      pts.forEach((p, i) => node(svg, 'circle', { cx: p[0] * s, cy: p[1] * s, r: i === tool.drag ? 9 : 7, class: 'tr-pt big' }));
      ov.appendChild(svg);
    }
  }
  $('ov').addEventListener('pointerdown', (e) => {
    if (!tool || e.button !== 0) return; e.stopImmediatePropagation(); e.preventDefault(); const p = toCanvas(e);
    if (tool.kind === 'pick') {
      const t = tool; t.f._skip = true; const tmp = document.createElement('canvas'); tmp.width = P().w; tmp.height = P().h; const tc = tmp.getContext('2d', { willReadFrequently: true }); V.drawFrame(tc, T); delete t.f._skip;
      const d = tc.getImageData(clamp(Math.round(p[0]), 0, tmp.width - 1), clamp(Math.round(p[1]), 0, tmp.height - 1), 1, 1).data; t.f.color = '#' + [d[0], d[1], d[2]].map((v) => v.toString(16).padStart(2, '0')).join(''); tool = null; commit(); renderInspector(); renderNow(); drawOverlay(); toast('Key color picked'); return;
    }
    if (tool.kind === 'edit') {
      const hit = editHit(p), t = tool; if (!hit) return;
      if (hit.pt != null) { if (e.altKey) { if (t.f.pts.length > 3) { t.f.pts.splice(hit.pt, 1); t.changed = true; renderNow(); drawOverlay(); } else toast('An outline needs at least 3 points'); return; } t.drag = hit.pt; }
      else { t.f.pts.splice(hit.mid + 1, 0, toLocal(t.c, p).map((v) => Math.round(v * 10000) / 10000)); t.drag = hit.mid + 1; t.changed = true; }
      $('ov').setPointerCapture(e.pointerId); renderNow(); drawOverlay(); return;
    }
    const t = tool, first = t.pts[0];
    if (t.poly && first && t.pts.length >= 3 && Math.hypot(p[0] - first[0], p[1] - first[1]) < 14 / (cv.getBoundingClientRect().width / P().w)) { finishTrace(); return; }
    t.pts.push(p); if (t.mode === 'points') { drawOverlay(); return; } t.down = true; t.moved = false; $('ov').setPointerCapture(e.pointerId); drawOverlay();
  }, true);
  $('ov').addEventListener('pointermove', (e) => {
    if (tool && tool.kind === 'edit' && tool.drag >= 0) { e.stopImmediatePropagation(); const p = toCanvas(e); tool.f.pts[tool.drag] = toLocal(tool.c, p).map((v) => Math.round(v * 10000) / 10000); tool.changed = true; renderNow(); drawOverlay(); return; }
    if (tool && tool.kind === 'trace' && tool.mode === 'points') { e.stopImmediatePropagation(); tool.cur = toCanvas(e); drawOverlay(); return; }
    if (!tool || tool.kind !== 'trace' || !tool.down) return; e.stopImmediatePropagation(); const p = toCanvas(e), last = tool.pts[tool.pts.length - 1], sc = cv.getBoundingClientRect().width / P().w;
    if (Math.hypot(p[0] - last[0], p[1] - last[1]) * sc > 5) { tool.pts.push(p); tool.moved = true; drawOverlay(); }
  }, true);
  const toolUp = (e) => { if (tool && tool.kind === 'edit') { e.stopImmediatePropagation(); tool.drag = -1; drawOverlay(); return; } if (!tool || tool.kind !== 'trace' || tool.mode === 'points') return; e.stopImmediatePropagation(); tool.down = false; if (tool.moved && tool.pts.length >= 8) { finishTrace(); return; } tool.poly = true; drawOverlay(); };
  $('ov').addEventListener('pointerup', toolUp, true); $('ov').addEventListener('pointercancel', toolUp, true);
  $('ov').addEventListener('dblclick', (e) => { if (!tool) return; if (tool.kind === 'trace') { e.stopImmediatePropagation(); if (tool.mode === 'points' && tool.pts.length > 3) tool.pts.pop(); finishTrace(); } else if (tool.kind === 'edit') { e.stopImmediatePropagation(); const hit = editHit(toCanvas(e)); if (hit && hit.pt != null && tool.f.pts.length > 3) { tool.f.pts.splice(hit.pt, 1); tool.changed = true; renderNow(); drawOverlay(); } } }, true);
  document.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === 'Escape') { if (V.cropEdit && !/INPUT|TEXTAREA|SELECT/.test((e.target || {}).tagName || '')) { V.cropEdit = null; renderNow(); renderInspector(); drawOverlay(); } } });
  document.addEventListener('keydown', (e) => { if (!tool) return; if (e.key === 'Escape') { e.preventDefault(); e.stopImmediatePropagation(); cancelTool(); } else if (e.key === 'Enter' && tool.kind === 'trace') { e.preventDefault(); e.stopImmediatePropagation(); finishTrace(); } else if (e.key === 'Enter' && tool.kind === 'edit') { e.preventDefault(); e.stopImmediatePropagation(); finishEdit(); } else if ((e.key === 'Backspace' || e.key === 'Delete' || ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'z')) && tool.kind === 'trace') { e.preventDefault(); e.stopImmediatePropagation(); tool.pts.pop(); drawOverlay(); } }, true);

  // ---------- selection ----------
  function select(id) { if (tool && tool.c && tool.c.id !== id) cancelTool(); if (V.cropEdit && V.cropEdit !== id) { V.cropEdit = null; renderNow(); } sel = id; document.querySelectorAll('.clip').forEach((n) => n.classList.toggle('sel', n.dataset.id === id)); buildKfPick(); buildTimeline(); renderInspector(); drawOverlay(); }

  // ---------- transport ----------
  function updateTime() { $('time').textContent = fmt(T); $('total').textContent = '/ ' + fmt(V.endTime()); placePlayhead(); }
  // the little key buttons next to the camera rows light up when the playhead sits on a keyframe
  function paintCamKeys() { const cam = V.cam(false); if (!cam) return; document.querySelectorAll('.kfb[data-p]').forEach((b) => b.classList.toggle('on', !!V.keyAt(cam, b.dataset.p.split(',')[0], clamp(T, 0, cam.dur)))); }
  function seek(t, noSync) { T = clamp(t, 0, Math.max(V.endTime(), 0.001) + 3600); if (!playing) V.syncMedia(T, false); requestRender(); paintCamKeys(); if (!noSync) refreshInspectorValues(true); }
  function play() {
    if (exporting) return; if (playing) { pause(); return; }
    V.initAudio(); if (V.endTime() <= 0) { toast('Add something to the timeline first'); return; } if (T >= V.endTime() - 0.02) T = 0;
    playing = true; lastNow = performance.now(); $('play').innerHTML = V.icon('pause'); if (window.VidaBg) VidaBg.mode('orange'); document.body.classList.add('playing'); requestAnimationFrame(tick);
  }
  function pause() { playing = false; $('play').innerHTML = V.icon('play'); if (window.VidaBg) VidaBg.mode('cyan'); document.body.classList.remove('playing'); V.pauseAll(); requestRender(); }
  function tick(now) {
    if (!playing) return; const dt = Math.min(0.1, (now - lastNow) / 1000); lastNow = now; T += dt; const end = V.endTime();
    if (T >= end) { if (loop) { T = 0; } else { T = end; V.drawFrame(cx, T); drawOverlay(); updateTime(); pause(); return; } }
    V.syncMedia(T, true); V.drawFrame(cx, T); drawOverlay(); updateTime(); followPlayhead(); if ((selClip() && Object.keys(selClip().kf || {}).length) || sel === 'camera') refreshInspectorValues(); requestAnimationFrame(tick);
  }
  $('play').onclick = play; $('tostart').onclick = () => { pause(); seek(0); }; $('toend').onclick = () => { pause(); seek(V.endTime()); };
  $('loop').onclick = () => { loop = !loop; $('loop').classList.toggle('on', loop); };

  // ---------- adding things ----------
  function trackFree(ti, start, dur, ignoreId) { return !P().clips.some((c) => c.track === ti && c.id !== ignoreId && c.start < start + dur - 0.001 && c.start + c.dur > start + 0.001); }
  function pickTrack(type, start, dur) {
    const tr = P().tracks, n = tr.length;
    if (type === 'audio') { for (let i = n - 1; i >= 0; i--) if (/audio/i.test(tr[i].name) && trackFree(i, start, dur)) return i; }
    for (let i = n - 1; i >= 0; i--) { if (type !== 'audio' && /audio/i.test(tr[i].name)) continue; if (trackFree(i, start, dur)) return i; }
    P().clips.forEach((c) => { c.track++; }); tr.unshift({ id: V.uid(), name: 'Layer ' + (n + 1) }); return 0;
  }
  function addClip(c, at) { if (window.VidaBg) VidaBg.pulse(); c.start = at == null ? T : at; c.track = pickTrack(c.type, c.start, c.dur); P().clips.push(c); sel = c.id; commit(); buildTimeline(); renderInspector(); renderNow(); return c; }
  function addAssetClip(a, at) { const c = V.makeClip(a.type, { asset: a.id, dur: a.type === 'image' ? 5 : Math.max(0.2, a.dur || 5), name: a.name }); return addClip(c, at); }
  function addText(o) { const t = V.defaultText(); Object.assign(t, o || {}); return addClip(V.makeClip('text', { text: t, dur: 4, name: 'Text' })); }
  function addShape(kind, o) { const s = V.defaultShape(); s.kind = kind; if (kind === 'circle') { s.w = 260; s.h = 260; } if (kind === 'star') { s.w = 280; s.h = 280; s.fill = '#ff8a1f'; } if (kind === 'tri') { s.w = 280; s.h = 250; s.fill = '#ff8a1f'; } if (kind === 'line') { s.w = 500; s.h = 4; s.fill = '#ffffff'; } if (kind === 'heart') { s.w = 260; s.h = 240; s.fill = '#ff5d73'; } if (kind === 'arrow') { s.w = 420; s.h = 140; s.fill = '#ff8a1f'; } Object.assign(s, o || {}); return addClip(V.makeClip('shape', { shape: s, dur: 4, name: kind })); }

  // ---------- the left panel ----------
  document.querySelectorAll('#ltabs button').forEach((b) => { b.onclick = () => { ltab = b.dataset.t; document.querySelectorAll('#ltabs button').forEach((x) => x.classList.toggle('on', x === b)); renderLeft(); }; });
  function renderLeft() {
    const body = $('lbody'); body.textContent = '';
    if (ltab === 'media') {
      const d = el('div', 'drop', V.icon('upload') + '<b>Add media</b><span>Drop videos, pictures and sound here, or click</span>'); d.onclick = () => $('file').click();
      d.ondragover = (e) => { e.preventDefault(); d.classList.add('over'); }; d.ondragleave = () => d.classList.remove('over'); d.ondrop = (e) => { e.preventDefault(); d.classList.remove('over'); importFiles(e.dataTransfer.files); }; body.appendChild(d);
      const g = el('div', 'assets'); Object.values(V.assets).forEach((a) => {
        const t = el('div', 'asset'); t.title = a.name + ' (click to add at the playhead)';
        const th = el('div', 'th', a.type === 'audio' ? V.icon('audio') : ''); if (a.type === 'image') th.style.backgroundImage = 'url("' + a.url + '")'; else if (a.thumb) th.style.backgroundImage = 'url("' + a.thumb + '")'; t.appendChild(th);
        t.appendChild(el('div', 'nm', esc(a.name))); if (a.type !== 'image') t.appendChild(el('span', 'du', fmt(a.dur || 0).slice(0, 5)));
        const x = el('button', 'x', V.icon('x')); x.title = 'Remove from the bin'; x.onclick = (e) => { e.stopPropagation(); removeAsset(a.id); }; t.appendChild(x);
        t.onclick = () => addAssetClip(a); t.draggable = true; t.ondragstart = (e) => e.dataTransfer.setData('text/vida-asset', a.id); g.appendChild(t);
      }); body.appendChild(g);
      if (!Object.keys(V.assets).length) body.appendChild(el('p', 'note', 'Your files stay on this computer. They are saved in your browser, and inside the .vida file when you save a project.'));
    } else if (ltab === 'add') {
      body.appendChild(el('div', 'h', 'Text'));
      const g = el('div', 'grid2'); [['Title', { text: 'Big Title', size: 140 }], ['Subtitle', { text: 'A smaller line', size: 64, bold: false }], ['Caption', { text: 'Caption text', size: 48, bg: 'rgba(0,0,0,.6)', bold: false }], ['Outlined', { text: 'OUTLINE', size: 150, color: 'rgba(0,0,0,0)', stroke: 6, strokeColor: '#22d3ee', font: 'Display' }]].forEach(([n, o]) => { const t = el('button', 'tile', '<span class="pv">' + V.icon('text') + '</span>' + n); t.onclick = () => addText(o); g.appendChild(t); }); body.appendChild(g);
      body.appendChild(el('div', 'h', 'Shapes')); const s = el('div', 'grid2'); [['Rectangle', 'rect', 'rect'], ['Circle', 'circle', 'circle'], ['Triangle', 'tri', 'tri'], ['Star', 'star', 'star'], ['Heart', 'heart', 'heart'], ['Arrow', 'arrow', 'arrow'], ['Line', 'line', 'line']].forEach(([n, k, i]) => { const t = el('button', 'tile or', '<span class="pv">' + V.icon(i) + '</span>' + n); t.onclick = () => addShape(k); s.appendChild(t); }); body.appendChild(s);
      const kh = el('div', 'h', 'Animations'); kh.className += ' lite-only'; body.appendChild(kh); const kg = el('div', 'grid2 lite-only'); { const t = el('button', 'tile or', '<span class="pv">' + V.icon('keys') + '</span>Press U and O'); t.onclick = () => { const k = V.makeClip('keys', { keys: V.defaultKeys(), dur: 4.6, name: 'Press U and O' }); k.p.y = P().h * (P().h > P().w ? 0.5 : 0.62); k.p.sc = Math.min(1, P().w / 1000); addClip(k); }; kg.appendChild(t); } Object.keys(V.POPS || {}).forEach((id, i) => { const d = V.POPS[id], t = el('button', 'tile ' + (i % 2 ? 'or' : ''), '<span class="pv">' + V.icon(({ one: 'keys', three: 'keys', heart: 'heart', bell: 'bell', count: 'count', sub: 'sub', name: 'nametag', confetti: 'confetti' })[id] || 'keys') + '</span>' + d.name); t.onclick = () => { const k = V.makeClip('pop', { pop: V.defaultPop(id), dur: d.dur, name: d.name }); k.p.y = P().h * (P().h > P().w ? 0.5 : 0.62); k.p.sc = Math.min(1, P().w / 1000); addClip(k); }; kg.appendChild(t); }); body.appendChild(kg);
      body.appendChild(el('div', 'h', 'Backgrounds')); const b = el('div', 'grid2'); [['Cyan', '#0e7490'], ['Orange', '#c2410c'], ['Night', '#050a12'], ['White', '#f5fafc']].forEach(([n, col]) => { const t = el('button', 'tile', '<span class="pv" style="background:' + col + '"></span>' + n); t.onclick = () => addClip(V.makeClip('solid', { color: col, dur: 5, name: n + ' color' })); b.appendChild(t); }); body.appendChild(b);
    } else if (ltab === 'music') {
      if (window.VidaMango && VidaMango.musicPanel) VidaMango.musicPanel(body);
    } else if (ltab === 'fx') {
      ['Meme', 'Warp', 'Break', 'Cut', 'Look', 'Move', 'Edge'].forEach((grp) => {
        body.appendChild(el('div', 'h', grp)); const g = el('div', 'grid2');
        V.FX_ORDER.filter((k) => V.FX[k].group === grp).forEach((k) => { const d = V.FX[k], t = el('button', 'tile' + (grp === 'Break' || grp === 'Cut' || grp === 'Meme' ? ' or' : ''), '<span class="pv">' + V.icon(d.icon) + '</span>' + d.name); t.title = d.desc; t.onclick = () => addFx(k); g.appendChild(t); });
        body.appendChild(g);
      });
      body.appendChild(el('p', 'note', 'Select a clip on the timeline, then click an effect to add it. Effects run from the top of the list in the Inspector down, so their order matters. Explosion and Cutout have their own controls there.'));
    } else {
      body.appendChild(el('div', 'h', 'Motion templates'));
      const g = el('div', 'grid2'); TEMPLATES.forEach(([n, f]) => { const t = el('button', 'tile or', '<span class="pv">' + V.icon('motion') + '</span>' + n); t.onclick = f; g.appendChild(t); }); body.appendChild(g);
      body.appendChild(el('div', 'h', 'Quick motion for the selected clip')); const q = el('div', 'grid2'); QUICK.forEach(([n, f]) => { const t = el('button', 'tile', '<span class="pv">' + V.icon('key') + '</span>' + n); t.onclick = () => { const c = selClip(); if (!c) { toast('Select a clip first'); return; } f(c); commit(); buildTimeline(); renderInspector(); renderNow(); }; q.appendChild(t); }); body.appendChild(q);
      body.appendChild(el('p', 'note', 'Quick motion writes real keyframes, so you can open the Keyframes list in the inspector and change the times, values and easing.'));
    }
  }

  // ---------- motion templates and quick motion ----------
  const K = (c, prop, list) => list.forEach(([t, v, e]) => V.setKey(c, prop, t, v, e));
  const TEMPLATES = [
    ['Title pop', () => { const W = P().w, H = P().h; const a = addText({ text: 'Big Title', size: 150, color: '#ffffff' }); a.animIn = 'pop'; a.dur = 4; a.p.y = H / 2 - 20; const b = addShape('rect', { w: 460, h: 10, fill: '#ff8a1f', radius: 5 }); b.start = a.start + 0.35; b.dur = a.dur - 0.35; b.p.y = H / 2 + 95; b.animIn = 'slideRight'; b.track = a.track === 0 ? 1 : 0; commit(); buildTimeline(); renderNow(); }],
    ['Lower third', () => { const W = P().w, H = P().h; const bar = addShape('rect', { w: 560, h: 96, fill: '#22d3ee', fill2: '#0e7490', radius: 12 }); bar.p.x = 80 + 280; bar.p.y = H - 150; bar.animIn = 'slideLeft'; bar.animOut = 'slideLeft'; bar.dur = 5; const t = addText({ text: 'Name Surname', size: 46, align: 'left', color: '#ffffff', font: 'Rounded' }); t.p.x = 80 + 280; t.p.y = H - 150; t.start = bar.start + 0.3; t.dur = 4.4; t.animIn = 'slideLeft'; t.animOut = 'fade'; commit(); buildTimeline(); renderNow(); }],
    ['Logo reveal', () => { const H = P().h; const c = addShape('circle', { w: 300, h: 300, fill: '#22d3ee', fill2: '#0891b2' }); c.dur = 3; c.animIn = 'none'; K(c, 'sc', [[0, 0, 'backOut'], [0.7, 1, 'easeInOut']]); K(c, 'rot', [[0, -180, 'easeOut'], [0.7, 0, 'easeInOut']]); const t = addText({ text: 'LOGO', size: 110, color: '#ff8a1f', font: 'Display' }); t.dur = 2.4; t.start = c.start + 0.6; t.animIn = 'pop'; commit(); buildTimeline(); renderNow(); }],
    ['Kinetic words', () => { const H = P().h, words = ['MAKE', 'IT', 'MOVE']; words.forEach((w, i) => { const t = addText({ text: w, size: 150, color: i === 1 ? '#ff8a1f' : '#ffffff', font: 'Display' }); t.p.y = H / 2 - 150 + i * 150; t.start = T + i * 0.45; t.dur = 3.2 - i * 0.2; t.animIn = 'drop'; t.animOut = 'fade'; t.animDur = 0.7; }); commit(); buildTimeline(); renderNow(); }],
    ['Callout pulse', () => { const c = addShape('circle', { w: 180, h: 180, fill: 'rgba(0,0,0,0)', stroke: 10, strokeColor: '#ff8a1f' }); c.dur = 3; c.animIn = 'none'; c.loopAnim = 'pulse'; K(c, 'op', [[0, 0, 'easeOut'], [0.3, 1, 'easeInOut'], [2.6, 1, 'easeIn'], [3, 0, 'easeIn']]); commit(); buildTimeline(); renderNow(); }]
  ];
  const QUICK = [
    ['Slow zoom in', (c) => { K(c, 'sc', [[0, 1, 'easeInOut'], [c.dur, 1.18, 'easeInOut']]); }],
    ['Slow zoom out', (c) => { K(c, 'sc', [[0, 1.2, 'easeInOut'], [c.dur, 1, 'easeInOut']]); }],
    ['Pan across', (c) => { K(c, 'sc', [[0, 1.15, 'linear'], [c.dur, 1.15, 'linear']]); K(c, 'x', [[0, P().w / 2 - 60, 'easeInOut'], [c.dur, P().w / 2 + 60, 'easeInOut']]); }],
    ['Pop in', (c) => { K(c, 'sc', [[0, 0, 'backOut'], [0.5, 1, 'easeInOut']]); }],
    ['Bounce in', (c) => { const y = V.base(c, 'y'); K(c, 'y', [[0, y - P().h * 0.4, 'bounce'], [0.8, y, 'easeInOut']]); K(c, 'op', [[0, 0, 'easeOut'], [0.15, 1, 'easeInOut']]); }],
    ['Spin in', (c) => { K(c, 'rot', [[0, -360, 'easeOut'], [0.8, 0, 'easeInOut']]); K(c, 'sc', [[0, 0, 'easeOut'], [0.8, 1, 'easeInOut']]); }],
    ['Heartbeat', (c) => { const n = Math.max(1, Math.floor(c.dur / 0.8)); const ks = [[0, 1, 'easeOut']]; for (let i = 0; i < n; i++) { ks.push([i * 0.8 + 0.15, 1.12, 'easeIn']); ks.push([i * 0.8 + 0.4, 1, 'easeOut']); } K(c, 'sc', ks); }],
    ['Clear keyframes', (c) => { c.kf = {}; }]
  ];

  // ---------- media import ----------
  $('file').onchange = (e) => { importFiles(e.target.files); e.target.value = ''; };
  async function importFiles(files) { for (const f of files) { try { await importFile(f); } catch (x) { toast('Could not read ' + f.name); } } renderLeft(); }
  function importFile(file) {
    return new Promise((ok, no) => {
      const type = file.type.startsWith('video') ? 'video' : file.type.startsWith('image') ? 'image' : file.type.startsWith('audio') ? 'audio' : null; if (!type) { toast(file.name + ' is not a video, picture or sound'); return ok(); }
      const a = { id: V.uid(), name: file.name, type: type, blob: file, url: URL.createObjectURL(file), w: 0, h: 0, dur: 0 }; const done = () => { V.assets[a.id] = a; V.store.saveAsset(a); renderLeft(); ok(a); };
      if (type === 'image') { const im = new Image(); im.onload = () => { a.w = im.naturalWidth; a.h = im.naturalHeight; done(); }; im.onerror = no; im.src = a.url; }
      else { const m = document.createElement(type === 'video' ? 'video' : 'audio'); m.preload = 'metadata'; m.muted = true; const got = () => { a.dur = isFinite(m.duration) ? m.duration || 0 : 0; a.w = m.videoWidth || 0; a.h = m.videoHeight || 0; if (type === 'video') thumbOf(a).then(done); else done(); };
        // some recordings have no length written in them (it reads as endless, which froze the timeline): jumping far past the end makes the browser work it out
        m.onloadedmetadata = () => { if (isFinite(m.duration)) return got(); let t = 0; const ready = () => { if (!isFinite(m.duration) && t) return; clearTimeout(t); t = 0; m.ondurationchange = null; got(); }; t = setTimeout(() => { t = 0; ready(); }, 8000); m.ondurationchange = ready; m.currentTime = 1e101; }; m.onerror = no; m.src = a.url; }
    });
  }
  function thumbOf(a) { return new Promise((ok) => { const v = document.createElement('video'); v.muted = true; v.preload = 'auto'; v.src = a.url; v.onloadeddata = () => { v.currentTime = Math.min(0.5, (a.dur || 1) / 2); }; v.onseeked = () => { try { const c = document.createElement('canvas'); c.width = 160; c.height = Math.round(160 * (a.h || 90) / (a.w || 160)); c.getContext('2d').drawImage(v, 0, 0, c.width, c.height); a.thumb = c.toDataURL('image/jpeg', 0.7); } catch (e) { } ok(); }; v.onerror = () => ok(); setTimeout(ok, 4000); }); }
  function removeAsset(id) { if (P().clips.some((c) => c.asset === id) && !confirm('This file is used on the timeline. Remove it and its clips?')) return; P().clips.filter((c) => c.asset === id).forEach((c) => V.dropMedia(c.id)); P().clips = P().clips.filter((c) => c.asset !== id); URL.revokeObjectURL(V.assets[id].url); delete V.assets[id]; V.store.delAsset(id); commit(); renderLeft(); buildTimeline(); renderNow(); }
  window.addEventListener('dragover', (e) => e.preventDefault()); window.addEventListener('drop', (e) => { e.preventDefault(); if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length && !e.dataTransfer.getData('text/vida-asset')) importFiles(e.dataTransfer.files); });

  // ---------- the timeline ----------
  const names = $('tlnames'), scroll = $('tlscroll'), tracksEl = $('tracks'), ruler = $('ruler');
  function tlLen() { return Math.max(V.endTime() + 8, 30); }
  // ---------- which property's keyframes to look at: all of them, or just one (the rest turn gray and see-through) ----------
  let kfFocus = null; const grp = (pr) => (pr === 'x' || pr === 'y' ? 'pos' : pr), kfLabel = (g) => (g === 'pos' ? 'Position' : V.PROPS[g].label);
  function buildKfPick() {
    const host = $('kfpick'); if (!host) return; host.textContent = '';
    const c = selClip(), props = c ? [...new Set(Object.keys(c.kf || {}).filter((pr) => c.kf[pr].length && V.PROPS[pr]).map(grp))] : [];
    if (kfFocus && !props.includes(kfFocus)) kfFocus = null;
    const btn = el('button', 'tg kfpick', V.icon('key') + '<span>Keyframes: ' + esc(kfFocus ? kfLabel(kfFocus) : 'All') + '</span><i class="ez-car"></i>'); btn.type = 'button';
    btn.title = props.length ? 'Show the keyframes of one property at a time, so the lines do not mix' : 'Select a clip that has keyframes first'; btn.disabled = props.length < 2;
    if (props.length < 2) btn.title = props.length ? 'This clip animates only one property' : btn.title;
    let pop = null;
    const close = () => { if (!pop) return; pop.remove(); pop = null; document.removeEventListener('pointerdown', away, true); document.removeEventListener('keydown', key, true); };
    const away = (e) => { if (pop && !pop.contains(e.target) && !btn.contains(e.target)) close(); };
    const key = (e) => { if (!pop) return; const items = [...pop.querySelectorAll('.ez-item')], i = items.indexOf(document.activeElement); if (e.key === 'Escape') { e.preventDefault(); e.stopImmediatePropagation(); close(); btn.focus(); } else if (e.key === 'ArrowDown') { e.preventDefault(); e.stopImmediatePropagation(); (items[i + 1] || items[0]).focus(); } else if (e.key === 'ArrowUp') { e.preventDefault(); e.stopImmediatePropagation(); (items[i - 1] || items[items.length - 1]).focus(); } };
    btn.onclick = () => {
      if (pop) { close(); return; }
      pop = el('div', 'ez-pop kfpop'); pop.setAttribute('role', 'listbox');
      [[null, 'All properties', Object.keys(c.kf).reduce((n, pr) => n + (pr === 'y' && c.kf.x ? 0 : c.kf[pr].length), 0)]].concat(props.map((pr) => [pr, kfLabel(pr), pr === 'pos' ? Math.max((c.kf.x || []).length, (c.kf.y || []).length) : c.kf[pr].length])).forEach(([pr, label, n]) => {
        const it = el('button', 'ez-item' + (pr === kfFocus ? ' on' : ''), '<span>' + esc(label) + '</span><small class="kfn">' + n + (n === 1 ? ' keyframe' : ' keyframes') + '</small>'); it.type = 'button'; it.setAttribute('role', 'option');
        it.onclick = () => { kfFocus = pr; close(); buildKfPick(); buildTimeline(); }; pop.appendChild(it);
      });
      document.body.appendChild(pop); const r = btn.getBoundingClientRect(); pop.style.width = '250px'; pop.style.left = Math.max(8, Math.min(r.left, innerWidth - 258)) + 'px'; pop.style.bottom = (innerHeight - r.top + 6) + 'px'; pop.style.maxHeight = Math.max(140, r.top - 14) + 'px';
      const on = pop.querySelector('.ez-item.on'); if (on) on.focus({ preventScroll: true });
      document.addEventListener('pointerdown', away, true); document.addEventListener('keydown', key, true);
    };
    host.appendChild(btn);
  }
  // ---------- the camera layer: a collapsible row above the tracks, with a lane of keyframe diamonds for each thing it can change ----------
  const CAMROWS = [['Move', ['cx', 'cy']], ['Zoom', ['cz']], ['Rotation', ['cr']], ['Brightness', ['cb']], ['Contrast', ['cc']], ['Saturation', ['cs']], ['Blur', ['cbl']], ['Hue turn', ['ch']]];
  let camKey = null;   // the diamond that is picked: { prop, k }
  const CAMH = 30, CAMSUB = 24;
  function buildCameraRows() {
    const lane = $('camlane'), cam = V.cam(false), open = !cam || cam.open !== false; lane.textContent = '';
    // name column
    const hd = el('div', 'tname camname'); hd.style.height = CAMH + 'px';
    const tog = el('button', 'ib camtog' + (open ? ' open' : ''), V.icon('play')); tog.title = open ? 'Fold the camera (hides its layers)' : 'Open the camera to see its layers'; tog.onclick = (e) => { e.stopPropagation(); const c = V.cam(true); c.open = !open; commit(); buildTimeline(); };
    hd.append(tog, el('span', '', 'Camera'));
    const plus = el('button', 'ib camplus', V.icon('plus')); plus.title = 'Add a camera layer (an effect for the whole picture)'; plus.onclick = (e) => { e.stopPropagation(); camAddMenu(plus); }; hd.appendChild(plus);
    const on = el('button', 'ib' + (cam && cam.on === false ? ' on' : ''), V.icon(cam && cam.on === false ? 'eyeoff' : 'eye')); on.title = cam && cam.on === false ? 'Turn the camera on' : 'Turn the camera off'; on.onclick = (e) => { e.stopPropagation(); const c = V.cam(true); c.on = c.on === false; commit(); buildTimeline(); renderNow(); renderInspector(); }; hd.appendChild(on);
    hd.onclick = () => { const c = V.cam(); c.open = c.open === false; commit(); buildTimeline(); }; hd.title = 'The Camera group holds the camera layer and the effect layers you add. It is always there and cannot be deleted. Click to open or fold it'; names.appendChild(hd);
    const sumRow = el('div', 'camlr camhead'); sumRow.style.height = CAMH + 'px'; lane.appendChild(sumRow); sumRow.onclick = () => { const c = V.cam(); c.open = c.open === false; commit(); buildTimeline(); };
    const addAt = (e, props, row) => { const r = row.getBoundingClientRect(), t = Math.max(0, (e.clientX - r.left) / pps); const c = V.cam(true); props.forEach((pr) => { V.setKey(c, pr, t, V.valueAt(c, pr, t), null, true); }); seek(t); commit(); buildTimeline(); renderNow(); renderInspector(); };
    const dot = (row, pr, k, props) => {
      const d = el('i', 'camk' + (camKey && camKey.k === k ? ' on' : '')); d.style.left = k.t * pps + 'px'; d.title = V.PROPS[pr].label + ' at ' + r2(k.t) + 's. Drag to move it, Delete removes it';
      d.onpointerdown = (e) => {
        e.stopPropagation(); e.preventDefault(); const c = V.cam(true); camKey = { prop: pr, k: k, props: props }; if (sel !== 'camera') { sel = 'camera'; renderInspector(); } seek(k.t);
        const x0 = e.clientX, t0 = k.t, refs = (props || [pr]).map((q) => [q, V.kfList(c, q).find((z) => Math.abs(z.t - t0) < 1e-6)]).filter((z) => z[1]); let moved = false;
        const mv = (ev) => { moved = true; const nt = Math.max(0, t0 + (ev.clientX - x0) / pps); refs.forEach(([q, kk]) => { kk.t = nt; V.kfList(c, q).sort((a, b) => a.t - b.t); }); buildTimeline(); renderNow(); };
        const up = () => { window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); if (moved) { commit(); renderInspector(); } else buildTimeline(); };
        window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); buildTimeline();
      };
      row.appendChild(d);
    };
    let h = CAMH;
    // inside the dropdown, like the timeline: first the camera layer itself (a blue bar over the whole video, with its keyframe diamonds), then the effect layers
    if (open) {
      const nm = el('div', 'tname camlay camcore' + (sel === 'camera' ? ' sel' : '') + (cam.on === false ? ' off' : '')); nm.title = 'The camera layer: move, zoom, turn and filter the whole picture. Click to edit it in Properties';
      nm.appendChild(el('span', 'camli', V.icon('video'))); nm.appendChild(el('span', '', 'Camera'));
      const eye0 = el('button', 'ib', V.icon(cam.on === false ? 'eyeoff' : 'eye')); eye0.title = cam.on === false ? 'Turn the camera on' : 'Turn the camera off'; eye0.onclick = (e) => { e.stopPropagation(); cam.on = cam.on === false; commit(); buildTimeline(); renderNow(); renderInspector(); }; nm.appendChild(eye0);
      const lk = el('button', 'ib', V.icon('lock')); lk.title = 'The camera cannot be deleted'; lk.onclick = (e) => { e.stopPropagation(); camRefuse(); }; nm.appendChild(lk);
      nm.onclick = () => select('camera'); names.appendChild(nm);
      const row = el('div', 'trow camtrow'); row.onpointerdown = (e) => { if (e.target === row) select('camera'); };
      const bar = el('div', 'clip camclip core' + (sel === 'camera' ? ' sel' : '') + (cam.on === false ? ' off' : ''), '<span>Camera</span><i class="edge l"></i><i class="edge r"></i>'); bar.style.left = '0px'; bar.style.width = Math.max(30, cam.dur * pps) + 'px';
      const seen = {}; CAMROWS.forEach(([, props]) => V.kfList(cam, props[0]).forEach((k) => { const key = Math.round(k.t * 1000); if (!seen[key]) { seen[key] = 1; const d = el('i', 'camk sum'); d.style.left = k.t * pps + 'px'; d.title = 'A camera keyframe at ' + r2(k.t) + 's'; bar.appendChild(d); } }));
      bar.onpointerdown = (e) => { e.stopPropagation(); const r = bar.getBoundingClientRect(); seek(Math.max(0, Math.min(cam.dur, (e.clientX - r.left) / pps))); select('camera'); };
      row.appendChild(bar); lane.appendChild(row); h += ROWH;
    }
    // camera layers: effects that act on the whole picture, a blue bar each that you can drag and stretch
    if (open) cam.layers.forEach((f) => {
      const d = V.FX[f.type]; if (!d) return; const id = 'cl:' + f.id, isSel = sel === id;
      const nm = el('div', 'tname camlay' + (isSel ? ' sel' : '') + (f.on === false ? ' off' : '')); nm.title = d.name + ' camera layer. Click to edit it, Delete removes it';
      nm.appendChild(el('span', 'camli', V.icon(d.icon))); nm.appendChild(el('span', '', esc(d.name)));
      const eye = el('button', 'ib', V.icon(f.on === false ? 'eyeoff' : 'eye')); eye.title = f.on === false ? 'Turn this camera layer on' : 'Turn this camera layer off'; eye.onclick = (e) => { e.stopPropagation(); f.on = f.on === false; commit(); buildTimeline(); renderNow(); if (sel === id) renderInspector(); }; nm.appendChild(eye);
      const xb = el('button', 'ib', V.icon('x')); xb.title = 'Remove this camera layer'; xb.onclick = (e) => { e.stopPropagation(); removeCamLayer(f); }; nm.appendChild(xb);
      nm.onclick = () => select(id); names.appendChild(nm);
      const row = el('div', 'trow camtrow'); row.onpointerdown = (e) => { if (e.target === row) select(id); };
      const bar = el('div', 'clip camclip' + (isSel ? ' sel' : '') + (f.on === false ? ' off' : ''), '<span>' + esc(d.name) + '</span><i class="edge l" data-edge="l"></i><i class="edge r" data-edge="r"></i>');
      const lenOf = () => f.len || Math.max(0.2, cam.dur - (f.start || 0)); bar.style.left = (f.start || 0) * pps + 'px'; bar.style.width = Math.max(10, lenOf() * pps) + 'px';
      bar.onpointerdown = (e) => {
        if (e.button !== 0) return; e.stopPropagation(); e.preventDefault(); if (sel !== id) { sel = id; renderInspector(); }
        const edge = e.target.dataset && e.target.dataset.edge, x0 = e.clientX, s0 = f.start || 0, l0 = lenOf(); let moved = false;
        const mv = (ev) => { moved = true; const dt = (ev.clientX - x0) / pps; if (edge === 'r') f.len = Math.max(0.1, l0 + dt); else if (edge === 'l') { const ns = Math.max(0, Math.min(s0 + l0 - 0.1, s0 + dt)); f.len = l0 - (ns - s0); f.start = ns; } else f.start = Math.max(0, s0 + dt); f.start = r2(f.start); if (f.len) f.len = r2(f.len); buildTimeline(); renderNow(); };
        const up = () => { window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); if (moved) { commit(); renderInspector(); } else buildTimeline(); };
        window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); buildTimeline();
      };
      row.appendChild(bar); lane.appendChild(row); h += ROWH;
    });
    return h;
  }
  // the little menu behind the + on the Camera row: pick an effect and it becomes a camera layer
  function camAddMenu(anchor) {
    document.querySelectorAll('.camaddmenu').forEach((n) => n.remove());
    const m = el('div', 'camaddmenu'), r = anchor.getBoundingClientRect(); m.style.left = Math.max(6, r.left) + 'px'; m.style.top = Math.min(r.bottom + 4, innerHeight - 330) + 'px';
    m.appendChild(el('div', 'camaddh', 'Add a camera layer'));
    V.camFxTypes().forEach((t) => { const d = V.FX[t], b = el('button', '', V.icon(d.icon) + '<span>' + esc(d.name) + '</span>'); b.type = 'button'; b.title = d.desc; b.onclick = () => { m.remove(); const c = V.cam(); c.open = true; addCamLayer(t); }; m.appendChild(b); });
    document.body.appendChild(m);
    const away = (e) => { if (!m.contains(e.target) && e.target !== anchor) { m.remove(); document.removeEventListener('pointerdown', away, true); } }; setTimeout(() => document.addEventListener('pointerdown', away, true), 0);
    document.addEventListener('keydown', function k(e) { if (e.key === 'Escape') { m.remove(); document.removeEventListener('keydown', k, true); } }, true);
  }
  function camRefuse() { toast('The camera cannot be deleted. Every video has one! Turn it off with its eye if you do not want it'); const t = document.querySelector('.tname.camname'); if (t) { t.classList.remove('nope'); void t.offsetWidth; t.classList.add('nope'); } }
  function removeCamLayer(f) { const c = V.cam(); const i = c.layers.indexOf(f); if (i < 0) return; c.layers.splice(i, 1); if (sel === 'cl:' + f.id) sel = 'camera'; commit(); buildTimeline(); renderInspector(); renderNow(); }
  function addCamLayer(type) {
    const c = V.cam(), f = V.camLayerNew(type); if ('at' in f) f.at = 0; f.start = r2(Math.max(0, T)); c.layers.push(f); sel = 'cl:' + f.id; commit(); buildTimeline(); renderInspector(); renderNow(); toast(V.FX[type].name + ' added as a camera layer. It starts at the playhead and runs to the end: drag its blue bar or edges to change that');
  }
  function camLayerInspector(f) {
    const c = V.cam(), d = V.FX[f.type]; rbody.appendChild(el('div', 'h', V.icon(d.icon) + ' ' + esc(d.name) + ' (camera layer)'));
    rbody.appendChild(el('p', 'note', 'This effect acts on the whole picture, on top of everything the camera sees. Drag its blue bar on the timeline to move it, or drag its edges to change how long it lasts!'));
    const back = el('button', 'btn', V.icon('video') + 'Back to the camera'); back.type = 'button'; back.onclick = () => select('camera'); rbody.appendChild(back);
    const s = sec('Time'), st = num(r2(f.start || 0), (x) => { f.start = Math.max(0, x); touchC(); buildTimeline(); }, { step: 0.1 }), ln = num(r2(f.len || 0), (x) => { f.len = Math.max(0, x); touchC(); buildTimeline(); }, { step: 0.1 });
    st.classList.add('num'); ln.classList.add('num'); s.appendChild(fr('Starts at (s)', st)); s.appendChild(fr('Lasts (s, 0 = to the end)', ln)); rbody.appendChild(s);
    rbody.appendChild(fxCard({ fxs: c.layers }, f, c.layers.indexOf(f)));
    const rm = el('button', 'btn', V.icon('trash') + 'Remove this camera layer'); rm.type = 'button'; rm.onclick = () => removeCamLayer(f); rbody.appendChild(rm);
  }
  function camInspector() {
    const c = V.cam(); rbody.appendChild(el('div', 'h', V.icon('video') + ' camera'));
    rbody.appendChild(el('p', 'note', 'The camera is a blue layer that is always on the timeline. Open its dropdown there to see its camera layers, and use the + to add one. Move, zoom, turn or filter the camera here, and use the diamond beside a number to keyframe it at the playhead!'));
    const on = el('input'); on.type = 'checkbox'; on.checked = c.on !== false; on.onchange = () => { c.on = on.checked; commit(); buildTimeline(); renderNow(); }; rbody.appendChild(fr('Camera on', on));
    const pv = el('input'); pv.type = 'checkbox'; pv.checked = V.camPreview !== false; pv.onchange = () => { V.camPreview = pv.checked; renderNow(); }; rbody.appendChild(fr('Show it here', pv)); rbody.appendChild(el('p', 'note', 'Turn "Show it here" off to drag things around the picture without the camera moving them. The export always uses the camera!'));
    const g = (title, list) => { const s = sec(title); list.forEach(([pr, lo, hi]) => s.appendChild(propRow(c, pr, lo, hi))); rbody.appendChild(s); };
    g('Movement', [['cx', -P().w, P().w], ['cy', -P().h, P().h], ['cz', 0.1, 4], ['cr', -180, 180]]);
    g('Filter', [['cb', 0, 2], ['cc', 0, 2], ['cs', 0, 3], ['cbl', 0, 30], ['ch', -180, 180]]);
    const ls = sec('Camera layers'); ls.appendChild(el('p', 'note', 'A camera layer is an effect for the whole picture, like Zoom Punch. Pick one to add it at the playhead!'));
    if (c.layers.length) { const list = el('div', 'camlist'); c.layers.forEach((f) => { const d = V.FX[f.type]; if (!d) return; const b = el('button', 'btn' + (f.on === false ? ' off' : ''), V.icon(d.icon) + esc(d.name)); b.type = 'button'; b.onclick = () => select('cl:' + f.id); list.appendChild(b); }); ls.appendChild(list); }
    const grid = el('div', 'camadd'); V.camFxTypes().forEach((t) => { const d = V.FX[t], b = el('button', 'btn', V.icon(d.icon) + esc(d.name)); b.type = 'button'; b.title = d.desc; b.onclick = () => addCamLayer(t); grid.appendChild(b); }); ls.appendChild(grid); rbody.appendChild(ls);
    const rs = el('button', 'btn', V.icon('trash') + 'Delete the camera'); rs.type = 'button'; rs.onclick = camRefuse; rbody.appendChild(rs);
  }
  function buildTimeline() {
    buildKfPick();   // keyframes may have just been made or removed, so the focus list is refreshed too
    const p = P(), len = tlLen(); $('tlinner').style.width = Math.ceil(len * pps) + 'px'; $('tlinner').style.setProperty('--sec', pps + 'px');
    // ruler
    ruler.textContent = ''; const steps = [0.1, 0.25, 0.5, 1, 2, 5, 10, 15, 30, 60, 120], step = steps.find((s) => s * pps >= 70) || 120;
    const minor = step / (step >= 1 ? 5 : 2), per = Math.round(step / minor); for (let i = 0; i * minor <= len; i++) { const t = i * minor, major = i % per === 0; const k = el('div', 'tick' + (major ? '' : ' mn')); k.style.left = t * pps + 'px'; if (major) k.appendChild(el('b', '', fmt(Math.round(t * 100) / 100 + 1e-6).slice(0, step < 1 ? 8 : 5))); ruler.appendChild(k); }
    // names + tracks
    Array.from(names.children).forEach((n) => { if (n.id !== 'tlcorner') n.remove(); }); tracksEl.textContent = '';
    const camH = buildCameraRows();
    p.tracks.forEach((tr, ti) => {
      const nm = el('div', 'tname'); nm.dataset.t = ti; nm.appendChild(el('span', '', esc(tr.name)));
      const mk = (ic, title, f, on) => { const b = el('button', 'ib' + (on ? ' on' : ''), V.icon(ic)); b.title = title; b.onclick = f; nm.appendChild(b); };
      mk(tr.hidden ? 'eyeoff' : 'eye', tr.hidden ? 'Show this track' : 'Hide this track', () => { tr.hidden = !tr.hidden; commit(); buildTimeline(); renderNow(); }, tr.hidden);
      mk(tr.muted ? 'mute' : 'vol', tr.muted ? 'Unmute this track' : 'Mute this track', () => { tr.muted = !tr.muted; commit(); buildTimeline(); }, tr.muted);
      mk('lock', tr.locked ? 'Unlock this track' : 'Lock this track', () => { tr.locked = !tr.locked; commit(); buildTimeline(); }, tr.locked);
      nm.firstChild.ondblclick = () => { const n = prompt('Track name', tr.name); if (n) { tr.name = n; commit(); buildTimeline(); } }; names.appendChild(nm);
      const row = el('div', 'trow'); row.dataset.t = ti; row.ondragover = (e) => { if (e.dataTransfer.types.includes('text/vida-asset')) e.preventDefault(); };
      row.ondrop = (e) => { const id = e.dataTransfer.getData('text/vida-asset'); if (!id) return; e.preventDefault(); const x = e.clientX - row.getBoundingClientRect().left; const a = V.assets[id], c = V.makeClip(a.type, { asset: id, dur: a.type === 'image' ? 5 : Math.max(0.2, a.dur || 5), name: a.name }); c.start = Math.max(0, x / pps); c.track = ti; p.clips.push(c); sel = c.id; commit(); buildTimeline(); renderInspector(); renderNow(); };
      p.clips.filter((c) => c.track === ti).forEach((c) => row.appendChild(clipEl(c))); tracksEl.appendChild(row);
    });
    $('tlinner').style.minHeight = 28 + camH + p.tracks.length * ROWH + 'px'; placePlayhead();
  }
  // ---------- little audio lines on sound clips: the file is read once for its loudness, then bars are drawn from the part of the sound the clip uses ----------
  function peaksOf(a) {
    if (!a || !a.blob) return null;
    if (a.peaks) return a.peaks.data ? a.peaks : null;
    if (a.peaksBusy) return null;
    a.peaksBusy = true;
    (async () => {
      try {
        const AC = window.OfflineAudioContext || window.webkitOfflineAudioContext, ab = await new AC(1, 1, 44100).decodeAudioData(await a.blob.arrayBuffer()), ch = ab.getChannelData(0), per = 50, n = Math.max(1, Math.ceil(ab.duration * per)), size = Math.max(1, Math.floor(ch.length / n)), step = Math.max(1, (size / 48) | 0), data = new Float32Array(n);
        let top = 1e-6; for (let i = 0; i < n; i++) { let m = 0; const e = Math.min(ch.length, i * size + size); for (let j = i * size; j < e; j += step) { const v = Math.abs(ch[j]); if (v > m) m = v; } data[i] = m; if (m > top) top = m; }
        for (let i = 0; i < n; i++) data[i] = Math.pow(data[i] / top, 0.7);   // a little lift so quiet parts still show
        a.peaks = { data: data, per: per };
      } catch (e) { a.peaks = { none: true }; }
      a.peaksBusy = false; buildTimeline();
    })();
    return null;
  }
  function waveEl(c, a) {
    const cv = el('canvas', 'wave'), w = Math.max(4, c.dur * pps - 24), h = ROWH - 8, dpr = Math.min(2, window.devicePixelRatio || 1), pw = Math.min(4096, Math.ceil(w * dpr)), k = pw / w;
    cv.width = pw; cv.height = Math.ceil(h * dpr); const g = cv.getContext('2d'), pk = peaksOf(a), gap = Math.max(4, w / 1800 * 4); g.lineCap = 'round'; g.strokeStyle = '#0891b2'; g.lineWidth = 2 * Math.min(dpr, k);
    for (let x = 2; x < w - 1; x += gap) {
      let amp; if (pk) { const t = V.srcTime(c, (x / w) * c.dur), i = Math.floor(t * pk.per); amp = pk.data[Math.min(pk.data.length - 1, Math.max(0, i))]; } else amp = 0.18 + 0.1 * Math.sin(x * 0.7 + c.start * 5);   // quiet placeholder bars until the file has been read
      const bh = Math.max(3, amp * (h - 10)) * dpr, X = x * k, cy = cv.height / 2; g.beginPath(); g.moveTo(X, cy - bh / 2); g.lineTo(X, cy + bh / 2); g.stroke();
    }
    return cv;
  }
  // ---------- the easing graph between two keyframes: from a button on the row, a chip on the clip, or the Graph button above the timeline ----------
  const segAt = (c, prop, tl) => { const ks = V.kfList(c, prop); for (let i = 0; i < ks.length - 1; i++) if (tl >= ks[i].t - 1e-6 && tl < ks[i + 1].t - 1e-6) return { a: ks[i], b: ks[i + 1] }; return null; };
  function graphAtPlayhead() {
    const c = selClip(); if (!c) return toast('Select a clip that has keyframes first');
    const tl = clamp(T - c.start, 0, c.dur), found = Object.keys(c.kf || {}).map((pr) => ({ pr, s: segAt(c, pr, tl) })).filter((x) => x.s);
    if (!found.length) return toast('Move the playhead between two keyframes first (the orange diamonds)');
    easeDialog(c, found[0].pr, found[0].s.a, found.length > 1 ? found.map((x) => ({ pr: x.pr, k: x.s.a })) : null);   // several things change here: one curve shapes all of them together
  }
  $('graphbtn').onclick = graphAtPlayhead;
  function clipEl(c) {
    const d = el('div', 'clip ' + c.type + (c.id === sel ? ' sel' : '')); d.dataset.id = c.id; d.style.left = c.start * pps + 'px'; d.style.width = Math.max(8, c.dur * pps) + 'px';
    const a = V.assets[c.asset]; if (a && c.type === 'image') d.style.backgroundImage = 'url("' + a.url + '")'; else if (a && a.thumb) d.style.backgroundImage = 'url("' + a.thumb + '")';
    if (c.type === 'audio') d.appendChild(waveEl(c, a));
    d.appendChild(el('span', '', esc(c.type === 'text' ? c.text.text.split('\n')[0] : c.name || c.type))); d.appendChild(el('i', 'edge l')); d.appendChild(el('i', 'edge r'));
    if (c.id === sel) Object.keys(c.kf || {}).forEach((pr, pi) => {
      c.kf[pr].forEach((k) => { const dot = el('i', 'kdot' + (kfFocus && kfFocus !== grp(pr) ? ' dim' : '')); dot.style.left = k.t * pps + 'px'; d.appendChild(dot); });
      for (let i = 0; i < c.kf[pr].length - 1; i++) {
        const a0 = c.kf[pr][i], b0 = c.kf[pr][i + 1], wpx = (b0.t - a0.t) * pps; if (wpx < 30) continue;
        const ln = el('i', 'ksegline' + (a0.ep || (a0.e && a0.e !== 'easeInOut') ? ' has' : '') + (kfFocus && kfFocus !== grp(pr) ? ' dim' : '')); ln.title = a0.ep || (a0.e && a0.e !== 'easeInOut') ? V.PROPS[pr].label + ': a custom curve is set between these keyframes' : ''; ln.style.left = a0.t * pps + 'px'; ln.style.width = wpx + 'px'; d.appendChild(ln);
        // (the little graph buttons that used to sit here are gone: the Graph button and the inspector rows open the curve editor)
      }
    });
    d.addEventListener('pointerdown', (e) => clipDown(e, c, d)); return d;
  }
  // when Snap is on, the playhead also snaps to the start and end of every clip (and to 0); it returns the snapped time and whether it snapped
  function snapPlayhead(t) {
    if (!snapOn) return [t, false]; let best = t, bd = 8 / pps, hit = false;
    [0].concat(...P().clips.map((c) => [c.start, c.start + c.dur])).forEach((x) => { const dd = Math.abs(x - t); if (dd < bd) { bd = dd; best = x; hit = true; } });
    return [best, hit];
  }
  function snapTime(t, skipId, edgeToo) {
    if (!snapOn) return t; const tol = 8 / pps; let best = t, bd = tol; const cand = [0, T]; P().clips.forEach((c) => { if (c.id !== skipId) { cand.push(c.start, c.start + c.dur); } });
    cand.forEach((x) => { const dd = Math.abs(x - t); if (dd < bd) { bd = dd; best = x; } }); return best;
  }
  function clipDown(e, c, d) {
    if (e.button !== 0) return; e.stopPropagation(); if (P().tracks[c.track].locked) { select(c.id); return; }
    const edge = e.target.classList.contains('edge') ? (e.target.classList.contains('l') ? 'l' : 'r') : null; select(c.id);
    const o = { start: c.start, dur: c.dur, in: c.in, track: c.track }, x0 = e.clientX, y0 = e.clientY, a = V.assets[c.asset], maxSrc = a && c.type !== 'image' ? (a.dur || 1e9) : 1e9; let moved = false;
    const mv = (ev) => {
      moved = true; const dt = (ev.clientX - x0) / pps;
      if (edge === 'l') { let ns = snapTime(o.start + dt, c.id); let delta = ns - o.start; delta = clamp(delta, -o.start, o.dur - 0.1); if (c.type === 'video' || c.type === 'audio') delta = c.speed > 0 ? Math.max(delta, -o.in / c.speed) : delta; c.start = o.start + delta; c.dur = o.dur - delta; c.in = V.srcTime({ in: o.in, speed: c.speed, kf: c.kf }, delta); }
      else if (edge === 'r') { let ne = snapTime(o.start + o.dur + dt, c.id); let nd = Math.max(0.1, ne - o.start); if (c.type === 'video' || c.type === 'audio') { const rate = (V.srcTime(c, o.dur) - c.in) / o.dur; if (rate > 0) nd = Math.min(nd, (maxSrc - o.in) / rate); }; c.dur = nd; }
      else { let ns = Math.max(0, o.start + dt); const s1 = snapTime(ns, c.id), s2 = snapTime(ns + o.dur, c.id) - o.dur; ns = Math.abs(s1 - ns) <= Math.abs(s2 - ns) ? s1 : s2; c.start = Math.max(0, ns); const rows = tracksEl.getBoundingClientRect(); const ti = clamp(Math.floor((ev.clientY - rows.top) / ROWH), 0, P().tracks.length - 1); if (!P().tracks[ti].locked) c.track = ti; }
      buildTimeline(); updateTime(); requestRender();
    };
    const up = () => { window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); if (moved) { commit(); renderInspector(); } };
    window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up);
  }
  function placePlayhead() { $('playhead').style.left = T * pps + 'px'; }
  function followPlayhead() { const x = T * pps, l = scroll.scrollLeft, w = scroll.clientWidth; if (x > l + w - 40) scroll.scrollLeft = x - 80; else if (x < l) scroll.scrollLeft = Math.max(0, x - 80); }
  scroll.addEventListener('scroll', () => { names.scrollTop = scroll.scrollTop; });
  ruler.addEventListener('pointerdown', (e) => { pause(); const set = (ev) => { const r = $('tlinner').getBoundingClientRect(), [t, hit] = snapPlayhead((ev.clientX - r.left) / pps); $('playhead').classList.toggle('snapped', hit); seek(t); }; set(e); const mv = (ev) => set(ev), up = () => { $('playhead').classList.remove('snapped'); window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); }; window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); });
  tracksEl.addEventListener('pointerdown', (e) => { if (e.target.classList.contains('trow')) { select(null); const r = $('tlinner').getBoundingClientRect(); pause(); seek(snapPlayhead((e.clientX - r.left) / pps)[0]); } });
  $('tzoom').oninput = (e) => { pps = +e.target.value; buildTimeline(); }; $('tzin').onclick = () => { $('tzoom').value = pps = clamp(pps * 1.3, 10, 400); buildTimeline(); }; $('tzout').onclick = () => { $('tzoom').value = pps = clamp(pps / 1.3, 10, 400); buildTimeline(); };
  $('snap').onclick = () => { snapOn = !snapOn; $('snap').classList.toggle('on', snapOn); }; $('snap').classList.add('on');
  $('autokey').onclick = () => { autoKey = !autoKey; $('autokey').classList.toggle('on', autoKey); toast(autoKey ? 'Auto-key is on: changes at the playhead make keyframes' : 'Auto-key is off'); };
  $('addtrack').onclick = () => { P().tracks.unshift({ id: V.uid(), name: 'Layer ' + (P().tracks.length + 1) }); P().clips.forEach((c) => c.track++); commit(); buildTimeline(); };
  // split, duplicate, delete
  function splitAt() {
    pause(); let c = selClip(); if (!c || T <= c.start + 0.03 || T >= c.start + c.dur - 0.03) c = P().clips.filter((x) => T > x.start + 0.03 && T < x.start + x.dur - 0.03).sort((a, b) => a.track - b.track)[0]; if (!c) { toast('Put the playhead inside a clip to split it'); return; }
    const cut = T - c.start, b = JSON.parse(JSON.stringify(c)); b.id = V.uid(); b.start = T; b.dur = c.dur - cut; b.in = V.srcTime(c, cut); Object.keys(b.kf || {}).forEach((pr) => b.kf[pr].forEach((k) => { k.t -= cut; })); c.dur = cut; c.animOut = 'none'; c.fadeOut = 0; b.animIn = 'none'; b.fadeIn = 0;
    P().clips.push(b); sel = b.id; commit(); buildTimeline(); renderInspector(); renderNow();
  }
  function dupClip() { const c = selClip(); if (!c) return; const b = JSON.parse(JSON.stringify(c)); b.id = V.uid(); b.start = c.start + c.dur; b.track = pickTrack(c.type, b.start, b.dur); P().clips.push(b); sel = b.id; commit(); buildTimeline(); renderInspector(); renderNow(); }
  // ---------- copy, cut and paste: the clip is kept in the browser's own storage (with its picture, video or sound), so it can be pasted in this video or in any other one ----------
  const clipDB = () => new Promise((ok, no) => { const r = indexedDB.open('vida-clipboard', 1); r.onupgradeneeded = () => r.result.createObjectStore('kv'); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const clipPut = (v) => clipDB().then((db) => new Promise((ok, no) => { const t = db.transaction('kv', 'readwrite'); t.objectStore('kv').put(v, 'clip'); t.oncomplete = () => ok(); t.onerror = () => no(t.error); }));
  const clipGet = () => clipDB().then((db) => new Promise((ok, no) => { const q = db.transaction('kv', 'readonly').objectStore('kv').get('clip'); q.onsuccess = () => ok(q.result); q.onerror = () => no(q.error); }));
  async function copyClip(cut) {
    const c = selClip(); if (!c) { toast('Select a clip first'); return; }
    const a2 = c.asset ? V.assets[c.asset] : null, rec = { v: 1, clip: JSON.parse(JSON.stringify(c)), asset: a2 ? { id: a2.id, name: a2.name, type: a2.type, w: a2.w, h: a2.h, dur: a2.dur, blob: a2.blob } : null, from: P().name || '', at: Date.now() };
    try { await clipPut(rec); } catch (e) { toast('This browser would not keep the copied clip'); return; }
    toast((cut ? 'Cut ' : 'Copied ') + (c.name || c.type) + '. Press Ctrl+V to paste it here or in another video'); if (cut) delClip(); refreshPasteBtn();
  }
  async function pasteClip() {
    let rec = null; try { rec = await clipGet(); } catch (e) { /* no storage */ }
    if (!rec || !rec.clip) { toast('Copy a clip first (Ctrl+C)'); return; }
    const b = JSON.parse(JSON.stringify(rec.clip)); b.id = V.uid(); if (b.fxs) b.fxs.forEach((f) => { f.id = V.uid(); });
    if (rec.asset && rec.asset.blob) {
      let have = V.assets[rec.asset.id];
      if (!have || have.name !== rec.asset.name) { const na = { id: V.uid(), name: rec.asset.name, type: rec.asset.type, blob: rec.asset.blob, url: URL.createObjectURL(rec.asset.blob), w: rec.asset.w, h: rec.asset.h, dur: rec.asset.dur }; V.assets[na.id] = na; V.store.saveAsset(na); if (na.type === 'video') thumbOf(na).then(() => { renderLeft(); buildTimeline(); }); have = na; renderLeft(); }
      b.asset = have.id;
    } else if (b.asset) { toast('The picture or video of that clip is not available here'); return; }
    b.start = Math.max(0, T); b.track = pickTrack(b.type, b.start, b.dur); P().clips.push(b); sel = b.id; commit(); buildTimeline(); renderInspector(); renderNow(); toast('Pasted ' + (b.name || b.type) + ' at the playhead');
  }
  const refreshPasteBtn = () => { clipGet().then((r) => { const pb = document.getElementById('paste'); if (pb) { pb.disabled = !(r && r.clip); pb.title = r && r.clip ? 'Paste ' + (r.clip.name || r.clip.type) + ' at the playhead (Ctrl+V)' : 'Nothing copied yet (select a clip and press Ctrl+C)'; } }).catch(() => { }); };
  function delClip() { const c = selClip(); if (!c) return; V.dropMedia(c.id); P().clips = P().clips.filter((x) => x.id !== c.id); sel = null; commit(); buildTimeline(); renderInspector(); renderNow(); }
  $('split').onclick = splitAt; $('dup').onclick = dupClip; $('del').onclick = delClip;
  V.ICONS.paste = '<path d="M9 4h6v3H9zM7 6H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-1"/><path d="M9 13h6M9 17h4"/>'; V.ICONS.cut = '<circle cx="6" cy="6" r="2.6"/><circle cx="6" cy="18" r="2.6"/><path d="M8.2 7.6L20 17M8.2 16.4L20 7"/>';
  { const cb = $('copy'), cu = $('cut'), pb = $('paste'); cb.innerHTML = V.icon('copy'); cu.innerHTML = V.icon('cut'); pb.innerHTML = V.icon('paste'); cb.onclick = () => copyClip(false); cu.onclick = () => copyClip(true); pb.onclick = pasteClip; refreshPasteBtn(); addEventListener('focus', refreshPasteBtn); }
  // the timeline height
  $('vsplit').addEventListener('pointerdown', (e) => { const h0 = $('timeline').getBoundingClientRect().height, y0 = e.clientY; const mv = (ev) => { document.documentElement.style.setProperty('--tlh', clamp(h0 + (y0 - ev.clientY) + 18, 150, innerHeight - 260) + 'px'); sizeStage(); drawOverlay(); }; const up = () => { window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); }; window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up); });

  // ---------- the inspector ----------
  const rbody = $('rbody'); let valueRefs = [];
  function fr(label, ctl) { const r = el('div', 'fr'); r.appendChild(el('label', '', label)); r.appendChild(ctl); return r; }
  function num(v, f, o) { o = o || {}; const i = el('input'); i.type = 'number'; i.value = v; if (o.step) i.step = o.step; if (o.min != null) i.min = o.min; if (o.max != null) i.max = o.max; i.addEventListener('input', () => { const x = parseFloat(i.value); if (isFinite(x)) f(x); }); return i; }
  function sld(v, lo, hi, step, f) { const i = el('input'); i.type = 'range'; i.min = lo; i.max = hi; i.step = step; i.value = v; i.addEventListener('input', () => f(parseFloat(i.value))); return i; }
  function sel2(list, v, f) { const s = el('select'); list.forEach((o) => { const op = el('option', '', esc(o[1])); op.value = o[0]; if (o[0] === v) op.selected = true; s.appendChild(op); }); s.onchange = () => f(s.value); return s; }
  const touchC = () => { renderNow(); commitSoon(); };
  // a Media value: the same diamond and easing button as the Transform values
  function mediaRow(c, prop, o) {
    const def = V.PROPS[prop], log = !!def.log, now = () => clamp(T - c.start, 0, c.dur), ctl = el('div', 'ctl'), diamond = el('button', 'kf', V.icon('key')), gbtn = el('button', 'eseg', V.icon('curve'));
    const lg = (hz) => Math.log(hz / V.FILTER_MIN) / Math.log(V.FILTER_MAX / V.FILTER_MIN), hz = (t) => Math.round(V.FILTER_MIN * Math.pow(V.FILTER_MAX / V.FILTER_MIN, t));
    let n = null, sl = null;
    const show = (v) => { if (!n || document.activeElement === n) return; n.value = !log ? r2(v) : (prop === 'hp' ? v <= V.FILTER_MIN : v >= V.FILTER_MAX) ? 'Off' : v >= 1000 ? Math.round(v / 100) / 10 + ' kHz' : Math.round(v) + ' Hz'; };
    function setDiamond() { const t = now(); gbtn.style.display = segAt(c, prop, t) ? '' : 'none'; diamond.classList.toggle('has', V.kfList(c, prop).length > 0); diamond.classList.toggle('on', !!V.keyAt(c, prop, t)); }
    const put = (v) => { setProp(c, prop, v); if (prop === 'speed') buildTimeline(); touchC(); setDiamond(); refreshKeyList(); };
    const update = () => { const v = V.valueAt(c, prop, now()); sl.value = log ? lg(v) : v; show(v); setDiamond(); };
    sl = log ? sld(0, 0, 1, 0.005, (t) => { const v = hz(t); put(v); show(v); }) : sld(0, o.lo, o.hi, def.step, (x) => { put(x); show(x); });
    if (log) { n = el('input'); n.type = 'text'; n.readOnly = true; } else if (o.box) n = num(0, (x) => { let v = clamp(x, o.min, o.max); if (prop === 'speed' && v > 0) v = Math.max(0.05, v); put(v); sl.value = v; }, { step: def.step });
    gbtn.title = 'Easing graph between these two keyframes'; gbtn.onclick = () => { const g = segAt(c, prop, now()); if (g) easeDialog(c, prop, g.a); };
    diamond.title = 'Keyframe: ' + def.label + ' at the playhead';
    diamond.onclick = () => { const t = now(), ex = V.keyAt(c, prop, t); if (ex) V.delKey(c, prop, ex); else V.setKey(c, prop, t, V.valueAt(c, prop, t)); update(); touchC(); buildTimeline(); refreshKeyList(); };
    ctl.append(gbtn, diamond, sl); if (n) { n.classList.add('num'); ctl.appendChild(n); }
    update(); valueRefs.push(update);
    return fr(def.label, ctl);
  }
  function propRow(c, prop, lo, hi) {
    const def = V.PROPS[prop], tl = clamp(T - c.start, 0, c.dur), ctl = el('div', 'ctl'), diamond = el('button', 'kf', V.icon('key')), has = V.kfList(c, prop).length > 0;
    const v = V.valueAt(c, prop, tl), n = num(r2(v), (x) => { setProp(c, prop, x); sl.value = x; touchC(); setDiamond(); refreshKeyList(); }, { step: def.step }), sl = sld(v, lo, hi, def.step, (x) => { setProp(c, prop, x); n.value = r2(x); touchC(); setDiamond(); refreshKeyList(); });
    n.classList.add('num');
    const gbtn = el('button', 'eseg', V.icon('curve')); gbtn.title = 'Easing graph between these two keyframes'; gbtn.onclick = () => { const s = segAt(c, prop, clamp(T - c.start, 0, c.dur)); if (s) easeDialog(c, prop, s.a); };
    function setDiamond() { const sg = segAt(c, prop, clamp(T - c.start, 0, c.dur)); gbtn.style.display = sg ? '' : 'none'; const t = clamp(T - c.start, 0, c.dur); diamond.classList.toggle('has', V.kfList(c, prop).length > 0); diamond.classList.toggle('on', !!V.keyAt(c, prop, t)); }
    diamond.title = 'Keyframe: ' + def.label + ' at the playhead'; setDiamond();
    diamond.onclick = () => { const t = clamp(T - c.start, 0, c.dur), ex = V.keyAt(c, prop, t); if (ex) V.delKey(c, prop, ex); else V.setKey(c, prop, t, V.valueAt(c, prop, t)); setDiamond(); valueRefs.forEach((f) => f()); touchC(); buildTimeline(); refreshKeyList(); };
    ctl.append(gbtn, diamond, sl, n); valueRefs.push(() => { const t = clamp(T - c.start, 0, c.dur), x = V.valueAt(c, prop, t); if (document.activeElement !== n) n.value = r2(x); sl.value = x; setDiamond(); });
    return fr(def.label, ctl);
  }
  // ---------- crop: cut away the edges of a picture or video (sliders, ready-made shapes, or drag the edges on the canvas) ----------
  function cropSection(c) {
    const s = sec('Crop'), cr = () => c.crop || (c.crop = { l: 0, t: 0, r: 0, b: 0 });
    const on = V.cropEdit === c.id, tb = el('button', 'btn' + (on ? ' on' : ''), on ? 'Done cropping' : 'Crop on the picture'); tb.type = 'button';
    tb.onclick = () => { V.cropEdit = on ? null : c.id; renderInspector(); drawOverlay(); renderNow(); };
    s.appendChild(fr('Edges', tb));
    const rows = {};
    [['l', 'Left'], ['t', 'Top'], ['r', 'Right'], ['b', 'Bottom']].forEach(([k, label]) => {
      const w = el('div', 'ctl'), n = el('input'); n.type = 'text'; n.className = 'num'; n.readOnly = true; const show = () => { n.value = Math.round((c.crop && c.crop[k] || 0) * 100) + '%'; };
      const sl = sld((c.crop && c.crop[k]) || 0, 0, 0.9, 0.005, (v) => { const k2 = cr(); k2[k] = v; const tot = k === 'l' || k === 'r' ? k2.l + k2.r : k2.t + k2.b; if (tot > 0.95) { k2[k] = v - (tot - 0.95); sl.value = k2[k]; } show(); touchC(); drawOverlay(); });
      rows[k] = { sl: sl, show: show }; w.appendChild(sl); show(); w.appendChild(n); s.appendChild(fr(label, w));
    });
    const sync = () => { Object.keys(rows).forEach((k) => { rows[k].sl.value = (c.crop && c.crop[k]) || 0; rows[k].show(); }); touchC(); drawOverlay(); };
    const asp = el('div', 'ctl'); asp.style.cssText = 'flex-wrap:wrap;gap:4px';
    [['Free', null], ['1:1', 1], ['16:9', 16 / 9], ['9:16', 9 / 16], ['4:3', 4 / 3], ['3:4', 3 / 4]].forEach(([label, A]) => {
      const b = el('button', 'btn', label); b.type = 'button'; b.title = A ? 'Crop to ' + label + ', in the middle' : 'Remove the crop';
      b.onclick = () => {
        if (!A) { c.crop = null; } else { const z = V.sizeOf(c), F = z.w / z.h, k = cr(); k.l = k.r = k.t = k.b = 0; if (A > F) { k.t = k.b = (1 - F / A) / 2; } else { k.l = k.r = (1 - A / F) / 2; } }
        sync();
      };
      asp.appendChild(b);
    });
    s.appendChild(fr('Shape', asp)); rbody.appendChild(s);
  }
  function sec(t) { const d = el('div', 'sec'); d.appendChild(el('div', 'h', t)); return d; }
  function renderInspector() {
    valueRefs = []; rbody.textContent = ''; if (sel === 'camera') { camInspector(); return; } if (sel && sel.startsWith('cl:')) { const lf = V.cam().layers.find((q) => 'cl:' + q.id === sel); if (lf) { camLayerInspector(lf); return; } sel = 'camera'; buildTimeline(); camInspector(); return; } const c = selClip();
    if (!c) {
      const p = P(); rbody.appendChild(el('div', 'h', 'Project')); rbody.appendChild(el('p', 'note', 'Nothing is selected. Click a clip on the timeline or an object in the preview to edit it.')); rbody.appendChild(el('p', 'note cc0n', 'All of Vida\'s visual elements (the look, icons, animations, keycaps, effects and the Break games) are CC0: free for anyone to use, copy and change, no credit needed.'));
      rbody.appendChild(fr('Size', el('span', 'dim', p.w + ' × ' + p.h))); rbody.appendChild(fr('Frame rate', el('span', 'dim', p.fps + ' fps'))); rbody.appendChild(fr('Length', el('span', 'dim', fmt(V.endTime()))));
      const b = el('button', 'btn', V.icon('size') + 'Canvas settings'); b.onclick = canvasDialog; rbody.appendChild(b);
      rbody.appendChild(el('div', 'h', 'Shortcuts')); rbody.appendChild(el('p', 'note', 'Space play or pause. S split at the playhead. Left and Right step a frame (hold Shift for a second). Delete removes the clip. Ctrl+D duplicates. Ctrl+C, Ctrl+X and Ctrl+V copy, cut and paste a clip, even into another video. Ctrl+Z undoes. In the preview, drag to move, use the corners to scale and the orange dot to rotate. To look around: H is the Hand tool, the wheel or a two finger swipe moves the view, Ctrl and the wheel zoom to the pointer, + and - zoom, 0 fits, 1 is actual size, F zooms to the picked clip, and clicking the pixel numbers jumps to any spot.'));
      return;
    }
    const nameRow = el('div', 'h', V.icon(c.type === 'solid' ? 'solid' : c.type) + ' ' + esc(c.type) + ' clip'); nameRow.style.display = 'flex'; nameRow.style.gap = '6px'; nameRow.style.alignItems = 'center'; rbody.appendChild(nameRow);
    if (c.type !== 'audio') {
      rbody.appendChild(el('div', 'h', 'Transform'));
      rbody.appendChild(propRow(c, 'x', -P().w, P().w * 2)); rbody.appendChild(propRow(c, 'y', -P().h, P().h * 2)); rbody.appendChild(propRow(c, 'sc', 0, 4)); rbody.appendChild(propRow(c, 'sx', 0, 4)); rbody.appendChild(propRow(c, 'sy', 0, 4)); if (c.type === 'shape') { rbody.appendChild(propRow(c, 'w', 2, 1600)); rbody.appendChild(propRow(c, 'h', 2, 1600)); } rbody.appendChild(propRow(c, 'rot', -360, 360)); rbody.appendChild(propRow(c, 'op', 0, 1));
      const ak = el('p', 'note', 'The orange diamond makes a keyframe at the playhead. Move the playhead, change a value, and Vida animates between the keyframes.'); rbody.appendChild(ak);
    }
    // type-specific
    if (c.type === 'text') textSection(c); else if (c.type === 'shape') shapeSection(c); else if (c.type === 'keys') keysSection(c); else if (c.type === 'pop') popSection(c); else if (c.type === 'solid') { const s = sec('Color'); const i = el('input'); i.type = 'color'; i.value = c.color || '#22d3ee'; i.oninput = () => { c.color = i.value; touchC(); }; s.appendChild(fr('Fill', i)); rbody.appendChild(s); }
    else { const s = sec(c.type === 'audio' ? 'Sound' : 'Media'); s.appendChild(mediaRow(c, 'speed', { lo: 0, hi: 4, box: true, min: 0, max: 8 }));
      // high-pass (cuts the low rumble) and low-pass (cuts the hiss and the highs); the slider is spaced by pitch, so the middle feels even
      if (c.type !== 'image') { s.appendChild(mediaRow(c, 'hp', {})); s.appendChild(mediaRow(c, 'lp', {})); s.appendChild(mediaRow(c, 'vol', { lo: 0, hi: 2, box: true, min: 0, max: 2 })); }
      if (c.type !== 'audio') s.appendChild(mediaRow(c, 'round', { lo: 0, hi: 300 }));
      rbody.appendChild(s); }
    if (c.type === 'image' || c.type === 'video') cropSection(c);
    if (c.type !== 'audio') {
      const an = sec('Animation'); an.appendChild(fr('Intro', sel2(V.ANIMS, c.animIn, (v) => { c.animIn = v; touchC(); }))); an.appendChild(fr('Outro', sel2(V.ANIMS, c.animOut, (v) => { c.animOut = v; touchC(); }))); an.appendChild(fr('Loop', sel2(V.LOOPS, c.loopAnim, (v) => { c.loopAnim = v; touchC(); })));
      an.appendChild(fr('Speed of intro', sld(c.animDur, 0.1, 2.5, 0.05, (v) => { c.animDur = v; touchC(); }))); rbody.appendChild(an);
    }
    if (c.type !== 'audio') fxSection(c);
    const fd = sec('Fades'); fd.appendChild(fr('Fade in', sld(c.fadeIn, 0, Math.min(5, c.dur), 0.05, (v) => { c.fadeIn = v; touchC(); }))); fd.appendChild(fr('Fade out', sld(c.fadeOut, 0, Math.min(5, c.dur), 0.05, (v) => { c.fadeOut = v; touchC(); }))); rbody.appendChild(fd);
    if (c.type !== 'audio') {
      const fx = sec('Color and blur'); V.FXKEYS.forEach(([, k, lo, hi]) => fx.appendChild(mediaRow(c, 'fx_' + k, { lo: lo, hi: hi })));
      fx.appendChild(fr('Blend', sel2([['source-over', 'Normal'], ['screen', 'Screen'], ['multiply', 'Multiply'], ['overlay', 'Overlay'], ['lighter', 'Add'], ['difference', 'Difference'], ['hard-light', 'Hard light']], c.blend, (v) => { c.blend = v; touchC(); })));
      const rs = el('button', 'btn', 'Reset effects'); rs.onclick = () => { c.fx = V.defaultFx(); c.blend = 'source-over'; V.FXKEYS.forEach((f) => { if (c.kf) delete c.kf['fx_' + f[1]]; }); buildTimeline(); touchC(); renderInspector(); }; fx.appendChild(rs); rbody.appendChild(fx);
    }
    const tm = sec('Timing'); tm.appendChild(fr('Starts at', num(r2(c.start), (x) => { c.start = Math.max(0, x); buildTimeline(); touchC(); }, { step: 0.1 }))); tm.appendChild(fr('Length', num(r2(c.dur), (x) => { c.dur = Math.max(0.1, x); buildTimeline(); touchC(); }, { step: 0.1 }))); rbody.appendChild(tm);
    const kfs = sec('Keyframes'); kfs.id = 'kfsec'; rbody.appendChild(kfs); refreshKeyList();
  }
  function refreshKeyList() {
    const s = document.getElementById('kfsec'), c = selClip(); if (!s || !c) return; Array.from(s.querySelectorAll('.kfrow, .note')).forEach((n) => n.remove()); let any = false;
    Object.keys(c.kf || {}).forEach((pr) => c.kf[pr].forEach((k) => {
      any = true; const r = el('div', 'kfrow kfc'), hd = el('div', 'kfh'), bd = el('div', 'kfb');
      hd.appendChild(el('b', 'kfn', V.PROPS[pr].label.replace('Position ', '')));
      const tn = num(r2(k.t + c.start), (x) => { const tw = V.twinKey(c, pr, k), nt = Math.max(0, x - c.start); k.t = nt; c.kf[pr].sort((a, b) => a.t - b.t); if (tw) { tw.t = nt; c.kf[V.TWIN[pr]].sort((a, b) => a.t - b.t); } buildTimeline(); touchC(); }, { step: 0.05 }); tn.style.height = '26px'; tn.style.width = '62px'; const tw2 = el('span', 'kft'); tw2.append(el('i', '', 'at'), tn, el('i', '', 's')); hd.appendChild(el('span', 'sp')); hd.appendChild(tw2);
      const x = el('button', 'x', V.icon('x')); x.title = 'Delete this keyframe'; x.onclick = () => { V.delKey(c, pr, k); buildTimeline(); touchC(); renderInspector(); }; hd.appendChild(x);
      const vn = num(r2(k.v), (x2) => { k.v = x2; touchC(); }, { step: V.PROPS[pr].step }); vn.style.height = '32px'; vn.title = 'Value at this keyframe';
      const gb = el('button', 'egb'); gb.title = 'Open the easing graph'; gb.appendChild(miniCurve(k)); gb.onclick = () => easeDialog(c, pr, k);
      bd.appendChild(vn); bd.appendChild(easePick(k.e, (e) => { k.e = e; const tw = V.twinKey(c, pr, k); if (tw) { tw.e = e; tw.ep = k.ep ? JSON.parse(JSON.stringify(k.ep)) : null; } gb.replaceChildren(miniCurve(k)); touchC(); })); bd.appendChild(gb); r.appendChild(hd); r.appendChild(bd); s.appendChild(r);
    }));
    if (!any) s.appendChild(el('p', 'note', 'No keyframes yet. Click an orange diamond next to a value.'));
  }
  function refreshInspectorValues(force) { if (!force && document.activeElement && /INPUT|SELECT|TEXTAREA/.test(document.activeElement.tagName) && rbody.contains(document.activeElement)) { valueRefs.forEach((f) => f()); return; } valueRefs.forEach((f) => f()); }
  // ---------- gradient fill for text and shapes (with optional movement) ----------
  function gradBlock(host, o, seedA, seedB) {
    const wrap = el('div', 'gradbox'); host.appendChild(wrap);
    const draw = () => {
      wrap.textContent = ''; const g = o.grad, on = !!(g && g.on);
      const tg = el('button', 'btn sm gradtg' + (on ? ' on' : ''), V.icon('gradient') + (on ? 'Gradient fill is on' : 'Gradient fill')); tg.type = 'button'; tg.title = 'Fill with a gradient instead of one color';
      tg.onclick = () => { if (!o.grad) o.grad = V.defaultGrad(seedA(), seedB()); else o.grad.on = !o.grad.on; touchC(); draw(); }; wrap.appendChild(tg);
      if (!on) return;
      const cv = el('canvas', 'gradprev'); cv.width = 240; cv.height = 34; wrap.appendChild(cv); const cx = cv.getContext('2d'), t0 = performance.now();
      const tick = () => { if (!cv.isConnected) return; cx.clearRect(0, 0, 240, 34); cx.save(); cx.translate(120, 17); cx.fillStyle = V.gradient(cx, g, 240, 34, (performance.now() - t0) / 1000); cx.fillRect(-120, -17, 240, 34); cx.restore(); requestAnimationFrame(tick); }; tick();
      const pr = el('div', 'gradpre'); V.GRAD_PRESETS.forEach(([n, st]) => { const b = el('button', ''); b.type = 'button'; b.title = n; b.setAttribute('aria-label', n); b.style.background = 'linear-gradient(90deg,' + st.map((q) => q[1] + ' ' + Math.round(q[0] * 100) + '%').join(',') + ')'; b.onclick = () => { g.stops = st.map((q) => q.slice()); touchC(); draw(); }; pr.appendChild(b); }); wrap.appendChild(pr);
      wrap.appendChild(fr('Shape', sel2([['linear', 'Straight line'], ['radial', 'Circle from the middle']], g.type || 'linear', (v) => { g.type = v; touchC(); draw(); })));
      if ((g.type || 'linear') === 'linear') wrap.appendChild(fr('Angle', sld(g.angle || 0, 0, 360, 1, (v) => { g.angle = v; touchC(); })));
      const stopsEl = el('div', 'gradstops');
      g.stops.forEach((q, i) => {
        const row = el('div', 'gradstop'), ci = el('input'); ci.type = 'color'; ci.value = /^#[0-9a-f]{6}$/i.test(q[1]) ? q[1] : '#ffffff'; ci.oninput = () => { q[1] = ci.value; touchC(); };
        const ps = sld(q[0], 0, 1, 0.01, (v) => { q[0] = v; touchC(); }); ps.title = 'Where this color sits';
        const rm = el('button', 'btn sm', V.icon('trash')); rm.type = 'button'; rm.title = 'Remove this color'; rm.disabled = g.stops.length <= 2; rm.onclick = () => { g.stops.splice(i, 1); touchC(); draw(); };
        row.append(ci, ps, rm); stopsEl.appendChild(row);
      });
      wrap.appendChild(stopsEl);
      const add = el('button', 'btn sm', V.icon('plus') + 'Add a color'); add.type = 'button'; add.disabled = g.stops.length >= 6; add.onclick = () => { const l = g.stops[g.stops.length - 1]; g.stops.push([1, l[1]]); g.stops.forEach((q, i) => { q[0] = i / (g.stops.length - 1); }); touchC(); draw(); }; wrap.appendChild(add);
      wrap.appendChild(fr('Movement', sel2(V.GRAD_ANIMS, g.anim || 'none', (v) => { g.anim = v; touchC(); draw(); })));
      if (g.anim && g.anim !== 'none') { wrap.appendChild(fr('Speed', sld(g.speed == null ? 0.5 : g.speed, 0.05, 3, 0.05, (v) => { g.speed = v; touchC(); }))); wrap.appendChild(el('p', 'note', 'The moving gradient plays with the video and is in the export. The strip above shows how it moves!')); }
    };
    draw();
  }
  function textSection(c) {
    const t = c.text, s = sec('Text'); const ta = el('textarea'); ta.value = t.text; ta.oninput = () => { t.text = ta.value; buildTimeline(); touchC(); }; s.appendChild(fr('Words', ta));
    const kdb = el('input'); kdb.type = 'checkbox'; kdb.checked = !!t.kd; kdb.onchange = () => { t.kd = kdb.checked; touchC(); }; s.appendChild(fr('Keydown', kdb)); if (t.kd) s.appendChild(el('p', 'note', 'Write Keydown in Words: **bold**, #R#highlight#, =B=gel orb=B=, # Big title and more. It is drawn with the real Keydown styles.'));
    s.appendChild(fr('Font', (() => { const w = el('div', 'ctl'); w.appendChild(sel2(V.FONTS.map((f) => [f[0], f[0]]), t.font, (v) => { t.font = v; touchC(); })); const fb = el('button', 'btn sm', 'Fonts…'); fb.type = 'button'; fb.title = 'Add your own fonts'; fb.onclick = () => RadiiFonts.dialog(); w.appendChild(fb); return w; })())); s.appendChild(fr('Size', (() => { const w = el('div', 'ctl'); const n = num(t.size, (x) => { t.size = clamp(x, 6, 600); touchC(); }); w.appendChild(sld(t.size, 12, 400, 1, (x) => { t.size = x; n.value = x; touchC(); })); n.classList.add('num'); w.appendChild(n); return w; })()));
    const col = el('input'); col.type = 'color'; col.value = /^#/.test(t.color) ? t.color : '#ffffff'; col.oninput = () => { t.color = col.value; touchC(); }; s.appendChild(fr('Color', col)); if (t.kd) s.appendChild(el('p', 'note', 'Gradient fills work on plain text. Turn Keydown off to use one!')); else gradBlock(s, t, () => t.color, () => '#ff8a1f');
    const st = el('div', 'seg'); [['bold', 'B'], ['italic', 'I']].forEach(([k, l]) => { const b = el('button', t[k] ? 'on' : '', l); b.style.fontWeight = k === 'bold' ? 900 : 600; if (k === 'italic') b.style.fontStyle = 'italic'; b.onclick = () => { t[k] = !t[k]; b.classList.toggle('on', t[k]); touchC(); }; st.appendChild(b); }); ['left', 'center', 'right'].forEach((a) => { const b = el('button', t.align === a ? 'on' : '', a[0].toUpperCase()); b.title = 'Align ' + a; b.onclick = () => { t.align = a; Array.from(st.children).forEach((x) => { if (x.title && x.title.startsWith('Align')) x.classList.toggle('on', x === b); }); touchC(); }; st.appendChild(b); }); s.appendChild(fr('Style', st));
    s.appendChild(fr('Spacing', sld(t.spacing || 0, -5, 40, 0.5, (v) => { t.spacing = v; touchC(); }))); s.appendChild(fr('Outline', sld(t.stroke, 0, 30, 0.5, (v) => { t.stroke = v; touchC(); })));
    const sc = el('input'); sc.type = 'color'; sc.value = t.strokeColor; sc.oninput = () => { t.strokeColor = sc.value; touchC(); }; s.appendChild(fr('Outline color', sc)); s.appendChild(fr('Shadow', sld(t.shadow, 0, 60, 1, (v) => { t.shadow = v; touchC(); })));
    const bgOn = el('input'); bgOn.type = 'checkbox'; bgOn.checked = !!t.bg; const bgc = el('input'); bgc.type = 'color'; bgc.value = /^#/.test(t.bg) ? t.bg : '#000000'; const bgw = el('div', 'ctl'); bgw.append(bgOn, bgc); bgOn.onchange = () => { t.bg = bgOn.checked ? bgc.value : ''; touchC(); }; bgc.oninput = () => { if (bgOn.checked) { t.bg = bgc.value; touchC(); } }; s.appendChild(fr('Box', bgw)); rbody.appendChild(s);
  }
  function popSection(c) {
    const d = V.POPS[(c.pop || {}).kind] || V.POPS.one, k = c.pop = Object.assign(V.defaultPop((c.pop || {}).kind || 'one'), c.pop), s = sec(d.name);
    d.f.forEach((f) => { if (f[2] === 'n') s.appendChild(fr(f[1], sld(k[f[0]], 0.3, 8, 0.05, (v) => { k[f[0]] = v; touchC(); }))); else { const i = el('input'); if (f[2] === 'c') { i.type = 'color'; } else { i.type = 'text'; i.maxLength = 24; } i.value = k[f[0]]; i.oninput = () => { k[f[0]] = i.value; touchC(); }; s.appendChild(fr(f[1], i)); } });
    s.appendChild(el('p', 'note', 'Everything plays by itself from the start of this layer. Drag its ends to make it longer or shorter.')); rbody.appendChild(s);
  }
  function keysSection(c) {
    const k = c.keys = Object.assign(V.defaultKeys(), c.keys || {}), s = sec('Keycaps'), tx = (key, label) => { const i = el('input'); i.type = 'text'; i.value = k[key]; i.maxLength = 14; i.oninput = () => { k[key] = i.value; touchC(); }; s.appendChild(fr(label, i)); }, co = (key, label) => { const i = el('input'); i.type = 'color'; i.value = k[key]; i.oninput = () => { k[key] = i.value; touchC(); }; s.appendChild(fr(label, i)); };
    tx('title', 'Top words'); tx('a', 'First key'); tx('la', 'Its label'); tx('da', 'After the press'); co('ca', 'Its color'); s.appendChild(fr('Pressed at (s)', sld(k.t1, 0.3, 8, 0.05, (v) => { k.t1 = v; touchC(); })));
    tx('b', 'Second key'); tx('lb', 'Its label'); tx('db', 'After the press'); co('cb', 'Its color'); s.appendChild(fr('Pressed at (s)', sld(k.t2, 0.3, 8, 0.05, (v) => { k.t2 = v; touchC(); })));
    s.appendChild(el('p', 'note', 'Tip: in MangoTube U likes a video and O subscribes. The keys press themselves at the times above.')); rbody.appendChild(s);
  }
  function shapeSection(c) {
    const s0 = c.shape, s = sec('Shape'); s.appendChild(fr('Kind', sel2([['rect', 'Rectangle'], ['circle', 'Circle'], ['tri', 'Triangle'], ['star', 'Star'], ['heart', 'Heart'], ['arrow', 'Arrow'], ['line', 'Line']], s0.kind, (v) => { s0.kind = v; touchC(); })));
    const f1 = el('input'); f1.type = 'color'; f1.value = /^#/.test(s0.fill) ? s0.fill : '#22d3ee'; f1.oninput = () => { s0.fill = f1.value; touchC(); }; const f2 = el('input'); f2.type = 'color'; f2.value = /^#/.test(s0.fill2) ? s0.fill2 : '#ff8a1f'; const g2 = el('input'); g2.type = 'checkbox'; g2.checked = !!s0.fill2; f2.oninput = () => { if (g2.checked) { s0.fill2 = f2.value; touchC(); } }; g2.onchange = () => { s0.fill2 = g2.checked ? f2.value : ''; touchC(); };
    s.appendChild(fr('Fill', f1)); const gw = el('div', 'ctl'); gw.append(g2, f2); s.appendChild(fr('Gradient to', gw)); gradBlock(s, s0, () => s0.fill, () => s0.fill2 || '#ff8a1f'); s.appendChild(fr('Corners', sld(s0.radius, 0, 300, 1, (v) => { s0.radius = v; touchC(); }))); s.appendChild(fr('Outline', sld(s0.stroke, 0, 40, 0.5, (v) => { s0.stroke = v; touchC(); })));
    const sc = el('input'); sc.type = 'color'; sc.value = s0.strokeColor; sc.oninput = () => { s0.strokeColor = sc.value; touchC(); }; s.appendChild(fr('Outline color', sc)); rbody.appendChild(s);
  }


  // ---------- easing graphs: see the curve between two keyframes, pick a kind and shape it ----------
  function miniCurve(k) { const cv = el('canvas'); cv.width = 60; cv.height = 40; const g = cv.getContext('2d'), f = V.easeFn(k); let mn = 0, mx = 1; const pts = []; for (let i = 0; i <= 40; i++) { const v = f(i / 40); pts.push(v); mn = Math.min(mn, v); mx = Math.max(mx, v); }
    g.strokeStyle = '#cbd5e1'; g.lineWidth = 1; g.beginPath(); g.moveTo(4, 36); g.lineTo(56, 36); g.stroke(); g.strokeStyle = '#06b6d4'; g.lineWidth = 2.4; g.lineJoin = 'round'; g.beginPath(); pts.forEach((v, i) => { const x = 4 + i / 40 * 52, y = 34 - (v - mn) / (mx - mn || 1) * 28; i ? g.lineTo(x, y) : g.moveTo(x, y); }); g.stroke(); return cv; }
  // ---------- the curve picker: a dropdown made here (not the browser's), with a small graph of each curve on the right ----------
  // orange graph = an In curve, cyan graph = an Out curve, half and half = In and out
  const easeFnByName = (n) => { const t = V.EASE_TYPES[n]; return t ? (u) => t.fn(u, t.def) : (V.EASE[n] || V.EASE.linear); };
  const easeLabel = (n) => (V.EASE_NAMES.find((x) => x[0] === n) || [n, n])[1];
  const easeKind = {}; V.EASE_GROUPS.forEach(([g, names, kd]) => names.forEach((n) => { easeKind[n] = kd; }));
  let ezN = 0;
  function easeMini(n) {
    const f = easeFnByName(n), kd = easeKind[n] || '', id = 'ezg' + (++ezN); let d = '';
    for (let i = 0; i <= 40; i++) { const u = i / 40, v = clamp(f(u), -0.35, 1.35); d += (i ? 'L' : 'M') + (4 + u * 56).toFixed(1) + ' ' + (29 - ((v + 0.35) / 1.7) * 24).toFixed(1); }
    const stroke = kd === 'in' ? '#f97316' : kd === 'out' ? '#22d3ee' : kd === 'inout' ? 'url(#' + id + ')' : '#64748b';
    return '<svg class="ezm" viewBox="0 0 64 34" width="64" height="34" aria-hidden="true">' + (kd === 'inout' ? '<defs><linearGradient id="' + id + '" x1="0" x2="1"><stop offset=".42" stop-color="#f97316"/><stop offset=".58" stop-color="#22d3ee"/></linearGradient></defs>' : '') + '<rect x="4" y="5" width="56" height="24" rx="3" class="ezf"/><path d="' + d + '" fill="none" stroke="' + stroke + '" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  }
  function easePick(value, onChange) {
    const btn = el('button', 'ez-btn'); btn.type = 'button'; let pop = null;
    const paint = () => { btn.innerHTML = '<span class="ez-name">' + esc(easeLabel(value)) + '</span>' + easeMini(value) + '<i class="ez-car"></i>'; }; paint();
    const away = (e) => { if (pop && !pop.contains(e.target) && !btn.contains(e.target)) close(); };
    const key = (e) => {
      if (!pop) return; const items = [...pop.querySelectorAll('.ez-item')], i = items.indexOf(document.activeElement);
      if (e.key === 'Escape') { e.preventDefault(); e.stopImmediatePropagation(); close(); btn.focus(); }
      else if (e.key === 'ArrowDown') { e.preventDefault(); e.stopImmediatePropagation(); (items[i + 1] || items[0]).focus(); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); e.stopImmediatePropagation(); (items[i - 1] || items[items.length - 1]).focus(); }
    };
    function close() { if (!pop) return; pop.remove(); pop = null; document.removeEventListener('pointerdown', away, true); document.removeEventListener('keydown', key, true); }
    function open() {
      if (pop) { close(); return; }
      pop = el('div', 'ez-pop'); pop.setAttribute('role', 'listbox');
      V.EASE_GROUPS.forEach(([g, names, kd]) => { pop.appendChild(el('div', 'ez-grp ' + kd, esc(g))); names.forEach((n) => { const it = el('button', 'ez-item' + (n === value ? ' on' : ''), '<span>' + esc(easeLabel(n)) + '</span>' + easeMini(n)); it.type = 'button'; it.setAttribute('role', 'option'); it.onclick = () => { value = n; paint(); close(); onChange(n); }; pop.appendChild(it); }); });
      document.body.appendChild(pop);
      const r = btn.getBoundingClientRect(), h = Math.min(pop.scrollHeight, 360), below = innerHeight - r.bottom - 10, up = below < h && r.top > below;
      pop.style.width = Math.max(r.width, 300) + 'px'; pop.style.left = Math.max(8, Math.min(r.left, innerWidth - Math.max(r.width, 300) - 8)) + 'px'; pop.style.maxHeight = Math.max(160, Math.min(360, up ? r.top - 14 : below)) + 'px'; if (up) pop.style.bottom = (innerHeight - r.top + 6) + 'px'; else pop.style.top = (r.bottom + 6) + 'px';
      const on = pop.querySelector('.ez-item.on'); if (on) { pop.scrollTop = on.offsetTop - pop.clientHeight / 2 + 20; on.focus({ preventScroll: true }); }
      document.addEventListener('pointerdown', away, true); document.addEventListener('keydown', key, true);
    }
    btn.onclick = (e) => { e.stopPropagation(); open(); };
    return btn;
  }
  function easeDialog(c, pr, k, group) {
    const kl = V.kfList(c, pr), nb = kl[kl.indexOf(k) + 1] || k, together = group && group.length > 1;
    const same = together && group.every((g) => { const l = V.kfList(c, g.pr), n2 = l[l.indexOf(g.k) + 1]; return n2 && Math.abs(g.k.t - k.t) < 1e-6 && Math.abs(n2.t - nb.t) < 1e-6; });
    const title = together ? group.map((g) => V.PROPS[g.pr].label).join(' + ') + (same ? ': ' + r2(k.t + c.start) + 's to ' + r2(nb.t + c.start) + 's' : '') : V.PROPS[pr].label + ': ' + r2(k.t + c.start) + 's to ' + r2(nb.t + c.start) + 's';
    const m = modal('<h2>' + esc(title) + '</h2><p class="note" style="margin:0 0 8px">' + (together ? 'These ' + group.length + ' things change here, so one curve shapes all of them together. Pick a kind below and shape it.' : 'The curve decides how the value moves from ' + r2(k.v) + ' to ' + r2(nb.v) + '. Pick a kind below and shape it.') + '</p><canvas id="egc" width="900" height="520" style="width:100%;border-radius:16px;border:1px solid var(--line);background:#fff;touch-action:none;display:block;margin-bottom:10px"></canvas><div id="egf"></div><div class="row" style="flex-wrap:wrap"><button class="btn" id="egcp" title="Copy this curve so you can paste it on other keyframes, other properties or other layers">Copy this curve</button><button class="btn" id="egps" title="Give this stretch the copied curve">Paste curve here</button><button class="btn" id="egpa" title="Give every stretch between keyframes on this layer the copied curve">Paste on all of this layer</button><button class="btn" id="egd">Done</button></div>');
    m.style.width = 'min(640px, 94vw)'; const cv = m.querySelector('#egc'), g = cv.getContext('2d'), form = m.querySelector('#egf'), W = cv.width, H = cv.height, L = 70, R = 740, T0 = 44, B0 = H - 54; let drag = 0, range = [0, 1];
    const px = (u) => L + u * (R - L), py = (v) => B0 - (v - range[0]) / (range[1] - range[0]) * (B0 - T0), unx = (x) => (x - L) / (R - L), uny = (y) => range[0] + (B0 - y) / (B0 - T0) * (range[1] - range[0]);
    function buildForm() {
      form.innerHTML = ''; form.appendChild(fr('Kind', easePick(k.e, (v) => { if (v === 'bezier' && V.EASE_BEZ[k.e]) { const q = V.EASE_BEZ[k.e]; k.ep = { x1: q[0], y1: q[1], x2: q[2], y2: q[3] }; } k.e = v; buildForm(); buildTimelineSoon(); touchG(); })));
      const t = V.EASE_TYPES[k.e]; if (t) { const p = V.easeParams(k); t.ps.forEach(([key, label, lo, hi, st]) => { const w = el('div', 'ctl'), n = num(r2(p[key]), (x) => { k.ep = k.ep || {}; k.ep[key] = x; s.value = x; touchG(); }, { step: st }), s = sld(p[key], lo, hi, st, (x) => { k.ep = k.ep || {}; k.ep[key] = x; n.value = r2(x); touchG(); }); n.style.width = '58px'; w.append(s, n); form.appendChild(fr(label, w)); });
        const rs = el('button', 'btn', 'Reset this curve'); rs.onclick = () => { k.ep = null; buildForm(); touchG(); }; form.appendChild(rs); }
      else if (k.e === 'cyclic') { form.appendChild(el('p', 'note', 'One cycle is drawn by hand and repeated. Drag the yellow dots (the peak, and where the cycle ends) and the white handles (they bend the rise and the fall).')); const rs = el('button', 'btn', 'Reset this curve'); rs.onclick = () => { k.ep = null; buildForm(); touchG(); }; form.appendChild(rs); }
      else form.appendChild(el('p', 'note', V.EASE_BEZ[k.e] ? 'Drag the two orange handles on the graph to bend this curve into your own.' : 'Pick Custom curve, Wave, Spring, Steps or Power under Shape it yourself to design the curve.'));
    }
    const touchG = () => { if (together) group.forEach((g) => { if (g.k !== k) { g.k.e = k.e; g.k.ep = k.ep ? JSON.parse(JSON.stringify(k.ep)) : null; } }); touchC(); };
    const buildTimelineSoon = () => { try { buildTimeline(); } catch (e) { } };
    const t0 = performance.now();
    const hp = () => (k.e === 'bezier' ? V.easeParams(k) : V.EASE_BEZ[k.e] ? { x1: V.EASE_BEZ[k.e][0], y1: V.EASE_BEZ[k.e][1], x2: V.EASE_BEZ[k.e][2], y2: V.EASE_BEZ[k.e][3] } : null);
    // the Cyclic wave's handles, in graph units (time 0 to 1 across, value up): the first cycle is the one that is drawn by hand
    function cyHandles() {
      const p = V.easeParams(k), pk = p.peak * p.period, x0 = 0, xe = p.period;
      return { start: [0, 0], peak: [pk, p.amp], end: [xe, 0], rh1: [x0 + p.rx1 * pk, p.ry1 * p.amp], rh2: [x0 + p.rx2 * pk, p.ry2 * p.amp], fh1: [pk + p.fx1 * (xe - pk), (1 - p.fy1) * p.amp], fh2: [pk + p.fx2 * (xe - pk), (1 - p.fy2) * p.amp] };
    }
    function cyHit(q) { const hs = cyHandles(); let best = null, bd = 40; Object.keys(hs).forEach((n) => { if (n === 'start') return; const d = Math.hypot(px(hs[n][0]) - q.x, py(hs[n][1]) - q.y); if (d < bd) { bd = d; best = n; } }); return best; }
    function cyDrag(name, q) {
      const p = V.easeParams(k), u = unx(q.x), v = uny(q.y), pk = p.peak * p.period; k.ep = Object.assign({}, p);
      if (name === 'peak') { k.ep.peak = r2(clamp(u / Math.max(0.03, p.period), 0.05, 0.95)); k.ep.amp = r2(clamp(v, -2, 3)); }
      else if (name === 'end') k.ep.period = r2(clamp(u, 0.05, 1));
      else if (name === 'rh1' || name === 'rh2') { const kx = clamp(u / Math.max(0.01, pk), 0, 1), ky = p.amp ? clamp(v / p.amp, -1, 2) : 0; if (name === 'rh1') { k.ep.rx1 = r2(kx); k.ep.ry1 = r2(ky); } else { k.ep.rx2 = r2(kx); k.ep.ry2 = r2(ky); } }
      else { const kx = clamp((u - pk) / Math.max(0.01, p.period - pk), 0, 1), ky = p.amp ? clamp(1 - v / p.amp, -1, 2) : 0; if (name === 'fh1') { k.ep.fx1 = r2(kx); k.ep.fy1 = r2(ky); } else { k.ep.fx2 = r2(kx); k.ep.fy2 = r2(ky); } }
    }
    function frame(now) {
      if (!cv.isConnected) return; requestAnimationFrame(frame); const f = V.easeFn(k), pts = []; let mn = 0, mx = 1; for (let i = 0; i <= 200; i++) { const v = f(i / 200); pts.push(v); mn = Math.min(mn, v); mx = Math.max(mx, v); } const pad = (mx - mn) * 0.08; range = [mn - pad, mx + pad];
      g.clearRect(0, 0, W, H); g.fillStyle = '#f8fcfd'; g.fillRect(0, 0, W, H); g.strokeStyle = '#e2e8f0'; g.lineWidth = 1; g.font = '500 20px Inter, sans-serif'; g.fillStyle = '#94a3b8'; g.textAlign = 'right';
      for (let i = 0; i <= 4; i++) { const u = i / 4; g.beginPath(); g.moveTo(px(u), T0); g.lineTo(px(u), B0); g.stroke(); } const step = (range[1] - range[0]) > 2.4 ? 1 : 0.5; for (let v = Math.ceil(range[0] / step) * step; v <= range[1] + 1e-6; v += step) { g.beginPath(); g.moveTo(L, py(v)); g.lineTo(R, py(v)); g.strokeStyle = v === 0 || v === 1 ? '#cbd5e1' : '#e2e8f0'; g.stroke(); g.fillText(String(Math.round(v * 100) / 100), L - 10, py(v) + 7); }
      g.textAlign = 'center'; g.fillText('time between the two keyframes', (L + R) / 2, H - 14);
      g.strokeStyle = '#06b6d4'; g.lineWidth = 6; g.lineJoin = 'round'; g.beginPath(); pts.forEach((v, i) => { const x = px(i / 200), y = py(v); i ? g.lineTo(x, y) : g.moveTo(x, y); }); g.stroke();
      g.fillStyle = '#ffffff'; g.strokeStyle = '#f97316'; g.lineWidth = 5; [[0, 0], [1, 1]].forEach(([u, v]) => { g.beginPath(); g.arc(px(u), py(v), 11, 0, 7); g.fill(); g.stroke(); });
      if (k.e === 'cyclic') { const hs = cyHandles(); g.strokeStyle = 'rgba(100,116,139,.6)'; g.lineWidth = 2; g.setLineDash([5, 5]); const pp = V.easeParams(k); g.strokeRect(px(0), py(Math.max(pp.amp, 0)), px(pp.period) - px(0), Math.abs(py(0) - py(pp.amp))); g.setLineDash([]); g.strokeStyle = '#94a3b8'; g.lineWidth = 3; [[hs.start, hs.rh1], [hs.peak, hs.rh2], [hs.peak, hs.fh1], [hs.end, hs.fh2]].forEach(([a2, b2]) => { g.beginPath(); g.moveTo(px(a2[0]), py(a2[1])); g.lineTo(px(b2[0]), py(b2[1])); g.stroke(); }); g.fillStyle = '#10b981'; g.beginPath(); g.arc(px(hs.start[0]), py(hs.start[1]), 9, 0, 7); g.fill(); [hs.rh1, hs.rh2, hs.fh1, hs.fh2].forEach((h) => { g.fillStyle = '#ffffff'; g.strokeStyle = '#06b6d4'; g.lineWidth = 4; g.beginPath(); g.arc(px(h[0]), py(h[1]), 13, 0, 7); g.fill(); g.stroke(); }); [hs.peak, hs.end].forEach((h) => { g.fillStyle = '#facc15'; g.beginPath(); g.arc(px(h[0]), py(h[1]), 15, 0, 7); g.fill(); }); }
      { const p = hp(); if (p) { g.strokeStyle = '#fdba74'; g.lineWidth = 3; g.setLineDash([8, 6]); [[0, 0, p.x1, p.y1], [1, 1, p.x2, p.y2]].forEach(([a, b, x, y]) => { g.beginPath(); g.moveTo(px(a), py(b)); g.lineTo(px(x), py(y)); g.stroke(); }); g.setLineDash([]); [[p.x1, p.y1], [p.x2, p.y2]].forEach(([x, y]) => { g.fillStyle = '#f97316'; g.beginPath(); g.arc(px(x), py(y), 14, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(px(x), py(y), 5, 0, 7); g.fill(); }); } }
      const u = ((now - t0) / 1800) % 1.35, uu = Math.min(1, u), v = f(uu); g.fillStyle = '#f97316'; g.beginPath(); g.arc(px(uu), py(v), 10, 0, 7); g.fill(); g.strokeStyle = 'rgba(249,115,22,.35)'; g.lineWidth = 2; g.setLineDash([4, 6]); g.beginPath(); g.moveTo(px(uu), py(v)); g.lineTo(R + 10, py(v)); g.stroke(); g.setLineDash([]);
      g.fillStyle = '#e2e8f0'; g.fillRect(R + 50, T0, 10, B0 - T0); g.fillStyle = '#06b6d4'; g.beginPath(); g.arc(R + 55, py(v), 18, 0, 7); g.fill(); g.fillStyle = '#fff'; g.font = '700 16px Inter, sans-serif'; g.fillText('', R + 55, py(v));
    }
    requestAnimationFrame(frame);
    function pt(e) { const r = cv.getBoundingClientRect(); return { x: (e.clientX - r.left) / r.width * W, y: (e.clientY - r.top) / r.height * H }; }
    let cyName = '';
    cv.addEventListener('pointerdown', (e) => { if (k.e === 'cyclic') { const n = cyHit(pt(e)); if (n) { cyName = n; cv.setPointerCapture(e.pointerId); } return; } const p = hp(); if (!p) return; const q = pt(e); const d1 = Math.hypot(px(p.x1) - q.x, py(p.y1) - q.y), d2 = Math.hypot(px(p.x2) - q.x, py(p.y2) - q.y); if (Math.min(d1, d2) < 40) { if (k.e !== 'bezier') { k.e = 'bezier'; k.ep = { x1: p.x1, y1: p.y1, x2: p.x2, y2: p.y2 }; buildForm(); touchG(); } drag = d1 <= d2 ? 1 : 2; cv.setPointerCapture(e.pointerId); } });
    cv.addEventListener('pointermove', (e) => { if (cyName) { cyDrag(cyName, pt(e)); buildForm(); touchG(); return; } if (!drag) return; const q = pt(e); k.ep = Object.assign({}, V.easeParams(k)); const x = clamp(unx(q.x), 0, 1), y = clamp(uny(q.y), -1, 2); if (drag === 1) { k.ep.x1 = r2(x); k.ep.y1 = r2(y); } else { k.ep.x2 = r2(x); k.ep.y2 = r2(y); } buildForm(); touchG(); });
    cv.addEventListener('pointerup', () => { drag = 0; cyName = ''; });
    // copy and paste curves: the copied curve (its kind and every setting) waits in V.curveClip, even after you switch to another layer or project
    const cpB = m.querySelector('#egcp'), psB = m.querySelector('#egps'), paB = m.querySelector('#egpa');
    const clipKind = () => { const q = V.curveClip; return q ? (V.EASE_NAMES.find((n) => n[0] === q.e) || [0, q.e])[1] : ''; };
    const syncBtns = () => { psB.disabled = paB.disabled = !V.curveClip; psB.title = V.curveClip ? 'Give this stretch the copied curve (' + clipKind() + ')' : 'Copy a curve first'; paB.title = V.curveClip ? 'Give every stretch between keyframes on this layer the copied curve (' + clipKind() + ')' : 'Copy a curve first'; };
    const give = (kk) => { kk.e = V.curveClip.e; kk.ep = V.curveClip.ep ? JSON.parse(JSON.stringify(V.curveClip.ep)) : null; };
    cpB.onclick = () => { V.curveClip = { e: k.e, ep: k.ep ? JSON.parse(JSON.stringify(k.ep)) : null }; try { localStorage.setItem('vida.curveClip', JSON.stringify(V.curveClip)); } catch (e) { /* private mode */ } syncBtns(); toast('Curve copied (' + clipKind() + '). Open another stretch, even on another layer, and paste it!'); };
    psB.onclick = () => { if (!V.curveClip) return; give(k); buildForm(); buildTimelineSoon(); touchG(); toast('Curve pasted!'); };
    paB.onclick = () => { if (!V.curveClip) return; let n = 0; Object.keys(c.kf || {}).forEach((q) => { const l = V.kfList(c, q); for (let i = 0; i < l.length - 1; i++) { give(l[i]); n++; } }); buildForm(); buildTimelineSoon(); touchC(); toast('Curve pasted on ' + n + (n === 1 ? ' stretch' : ' stretches') + ' of this layer!'); };
    if (!V.curveClip) { try { V.curveClip = JSON.parse(localStorage.getItem('vida.curveClip') || 'null'); } catch (e) { V.curveClip = null; } }
    syncBtns();
    m.querySelector('#egd').onclick = () => { closeModal(); refreshKeyList(); };
    buildForm();
  }

  // ---------- canvas settings ----------
  function modal(html) { const m = $('modal'); m.hidden = false; m.innerHTML = '<div class="card">' + html + '</div>'; m.onclick = (e) => { if (e.target === m) closeModal(); }; return m.firstChild; }
  function closeModal() { $('modal').hidden = true; $('modal').innerHTML = ''; }
  function canvasDialog() {
    const p = P(), c = modal('<h2>Canvas</h2><div class="presets" id="szs"></div><div id="szf"></div><div class="row"><button class="btn" id="mc">Close</button></div>');
    const szs = c.querySelector('#szs'), f = c.querySelector('#szf');
    V.SIZES.forEach(([n, w, h, d]) => { const b = el('button', p.w === w && p.h === h ? 'on' : '', n); b.title = d; b.onclick = () => { setCanvas(w, h); canvasDialog(); }; szs.appendChild(b); });
    f.appendChild(fr('Width', num(p.w, (x) => { }, { step: 2 }))); f.appendChild(fr('Height', num(p.h, () => { }, { step: 2 }))); const ins = f.querySelectorAll('input'); ins[0].onchange = () => setCanvas(clamp(Math.round(+ins[0].value) || p.w, 64, 4096), p.h); ins[1].onchange = () => setCanvas(p.w, clamp(Math.round(+ins[1].value) || p.h, 64, 4096));
    f.appendChild(fr('Frame rate', sel2([['24', '24 fps'], ['25', '25 fps'], ['30', '30 fps'], ['60', '60 fps']], String(p.fps), (v) => { p.fps = +v; commit(); })));
    const bg = el('input'); bg.type = 'color'; bg.value = p.bg; bg.oninput = () => { p.bg = bg.value; renderNow(); commitSoon(); }; f.appendChild(fr('Background', bg));
    // the Vida watermark: the logo and the wordmark in a corner of the video. Off by default.
    { const wm = p.watermark = p.watermark || { on: false, pos: 'br', show: 'both', size: 7, opacity: 0.85 }, box = el('div', 'wmbox'), on = el('input'); on.type = 'checkbox'; on.checked = !!wm.on;
      const rows = el('div', 'wmrows'); const upd = () => { rows.hidden = !wm.on; renderNow(); commitSoon(); };
      on.onchange = () => { wm.on = on.checked; upd(); f.querySelector('.wmbox').classList.toggle('on', wm.on); };
      f.appendChild(el('div', 'h', 'Watermark')); box.classList.toggle('on', !!wm.on); box.appendChild(fr('Vida watermark', on)); box.appendChild(el('p', 'note', 'Puts the Vida logo and name in a corner of your video, in the preview and in the export. It is off unless you turn it on.'));
      rows.appendChild(fr('Corner', sel2([['tl', 'Top left'], ['tr', 'Top right'], ['bl', 'Bottom left'], ['br', 'Bottom right']], wm.pos, (v) => { wm.pos = v; upd(); })));
      rows.appendChild(fr('Show', sel2([['both', 'Logo and name'], ['logo', 'Logo only'], ['word', 'Name only']], wm.show || 'both', (v) => { wm.show = v; upd(); })));
      rows.appendChild(fr('Size', sld(wm.size || 7, 3, 20, 0.5, (v) => { wm.size = v; renderNow(); commitSoon(); })));
      rows.appendChild(fr('Opacity', sld(wm.opacity == null ? 0.85 : wm.opacity, 0.1, 1, 0.05, (v) => { wm.opacity = v; renderNow(); commitSoon(); })));
      const sh = wm.shadow = wm.shadow || { on: true, color: '#000000', blur: 18, dist: 5, angle: 90, opacity: 0.35 }, shRows = el('div', 'wmsh'), shOn = el('input'); shOn.type = 'checkbox'; shOn.checked = sh.on !== false;
      const shUpd = () => { shRows.hidden = sh.on === false; renderNow(); commitSoon(); }; shOn.onchange = () => { sh.on = shOn.checked; shUpd(); }; rows.appendChild(el('div', 'h', 'Shadow')); rows.appendChild(fr('Shadow', shOn));
      const shc = el('input'); shc.type = 'color'; shc.value = sh.color || '#000000'; shc.oninput = () => { sh.color = shc.value; renderNow(); commitSoon(); }; shRows.appendChild(fr('Color', shc));
      shRows.appendChild(fr('Softness', sld(sh.blur == null ? 18 : sh.blur, 0, 80, 1, (v) => { sh.blur = v; renderNow(); commitSoon(); }))); shRows.appendChild(fr('Distance', sld(sh.dist == null ? 5 : sh.dist, 0, 50, 0.5, (v) => { sh.dist = v; renderNow(); commitSoon(); })));
      shRows.appendChild(fr('Direction', sld(sh.angle == null ? 90 : sh.angle, 0, 360, 1, (v) => { sh.angle = v; renderNow(); commitSoon(); }))); shRows.appendChild(fr('Strength', sld(sh.opacity == null ? 0.35 : sh.opacity, 0, 1, 0.05, (v) => { sh.opacity = v; renderNow(); commitSoon(); })));
      shRows.hidden = sh.on === false; rows.appendChild(shRows);
      rows.hidden = !wm.on; box.appendChild(rows); f.appendChild(box); } c.querySelector('#mc').onclick = closeModal;
  }
  function setCanvas(w, h) { const p = P(), sx = w / p.w, sy = h / p.h, k = Math.min(sx, sy); p.clips.forEach((c) => { c.p.x *= sx; c.p.y *= sy; Object.keys(c.kf || {}).forEach((pr) => { if (pr === 'x') c.kf[pr].forEach((q) => { q.v *= sx; }); if (pr === 'y') c.kf[pr].forEach((q) => { q.v *= sy; }); }); }); p.w = w; p.h = h; commit(); sizeStage(); renderInspector(); renderNow(); }
  $('settings').onclick = canvasDialog;

  // ---------- export ----------
  $('export').onclick = () => {
    if (V.endTime() <= 0) { toast('Add something to the timeline first'); return; } pause();
    const c = modal('<h2>Export video</h2><p class="note" id="exnote"></p><div class="presets" id="exq"></div><div class="presets" id="exs"></div><div class="bar" hidden id="exbar"><i></i></div><p class="note" id="exmsg"></p><div class="row"><button class="btn" id="exc">Cancel</button><button class="btn" id="exf">Save a still frame (PNG)</button><button class="btn" id="exm" title="Record the video, then send it straight to MangoTube">Export and send to MangoTube</button><button class="btn pri" id="exg">Start export</button></div>');
    let bits = 8e6; const q = c.querySelector('#exq'); [['Good', 5e6], ['Better', 8e6], ['Best', 14e6]].forEach(([n, b], i) => { const x = el('button', i === 1 ? 'on' : '', n); x.onclick = () => { bits = b; Array.from(q.children).forEach((y) => y.classList.toggle('on', y === x)); }; q.appendChild(x); });
    // two ways to export: Fast draws every frame at its exact time and encodes it (not tied to the clock, so a slow moment cannot make the video stutter), Real time records the preview as it plays
    fastMode = V.fastExport ? 'mp4' : ''; const sp = c.querySelector('#exs'), nt = c.querySelector('#exnote');
    const noteFor = () => { nt.textContent = fastMode ? 'Fast export draws every frame at its exact time, so it is smooth even if your computer lags, and it usually finishes much faster than the video is long. ' + (fastMode === 'mp4' ? 'It makes an MP4 file (plays almost everywhere).' : 'It makes a WebM file (plays in Chrome, Firefox, Edge and most phones).') : 'Real time records the preview as it plays, so it takes as long as your video. Keep this tab open and in front. It makes an MP4 file where the browser can.'; };
    if (V.fastExport) [['Fast (MP4)', 'mp4'], ['Fast (WebM)', 'webm'], ['Real time', '']].forEach(([n, m]) => { const x = el('button', m === fastMode ? 'on' : '', n); x.onclick = () => { fastMode = m; Array.from(sp.children).forEach((y) => y.classList.toggle('on', y === x)); noteFor(); }; sp.appendChild(x); }); noteFor();
    c.querySelector('#exc').onclick = () => { if (exporting) cancelExport = true; else closeModal(); };
    c.querySelector('#exf').onclick = () => { V.drawFrame(cx, T); cv.toBlob((b) => download(b, (P().name || 'frame') + '.png'), 'image/png'); };
    c.querySelector('#exg').onclick = () => runExport(bits, c);
    c.querySelector('#exm').onclick = () => runExport(bits, c, true);
    if (window.VidaMango && VidaMango.lite) VidaMango.dressExport(c);
    if (window.VidaMango && VidaMango.linked) { const m = c.querySelector('#exm'); m.classList.add('pri'); c.querySelector('#exg').classList.remove('pri'); }
  };
  let cancelExport = false, fastMode = 'mp4';   // 'mp4' and 'webm' are the fast ways, '' is real time
  function download(blob, name) { const a = el('a'); a.href = URL.createObjectURL(blob); a.download = name.replace(/[^\w .-]+/g, ''); document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); }
  // fast export: see export.js
  async function runFast(bits, card, toMango) {
    const bar = card.querySelector('#exbar'), msg = card.querySelector('#exmsg'), fps = Math.max(1, P().fps || 30), end = V.endTime();
    exporting = V.exporting = true; cancelExport = false; if (window.VidaBg) { VidaBg.mode('orange'); VidaBg.paused = true; } $('ov').textContent = ''; bar.hidden = false; ['#exg', '#exm', '#exf'].forEach((q) => { const b = card.querySelector(q); if (b) b.disabled = true; });
    const waitFor = (e) => new Promise((ok) => { const evs = ['seeked', 'canplay', 'loadeddata'], h = () => { evs.forEach((n) => e.removeEventListener(n, h)); clearTimeout(tm); ok(); }, tm = setTimeout(h, 1500); evs.forEach((n) => e.addEventListener(n, h)); });
    const ready = async (T) => {   // every video clip that is showing must have finished moving to its frame
      for (const c of P().clips) {
        if (c.type !== 'video' || T < c.start - 0.001 || T >= c.start + c.dur) continue; const e = V.mediaEl(c); if (!e) continue;
        for (let k = 0; k < 4 && (e.seeking || e.readyState < 2); k++) await waitFor(e);
      }
    };
    let blob = null, err = null;
    try {
      T = 0; V.pauseAll();
      blob = await V.fastExport({
        canvas: cv, width: cv.width, height: cv.height, fps, end, bits, format: fastMode,
        draw: async (t) => { T = t; V.syncMedia(t, false); await ready(t); V.drawFrame(cx, t); },
        onProgress: (f, text) => { bar.firstChild.style.width = Math.round(f * 100) + '%'; msg.textContent = text; updateTime(); },
        cancelled: () => cancelExport
      });
    } catch (e) { err = e; }
    V.pauseAll(); exporting = V.exporting = false; if (window.VidaBg) { VidaBg.paused = false; VidaBg.mode('cyan'); }
    if (err) { console.error(err); msg.textContent = 'Fast export did not work on this computer, so Vida switches to real-time recording...'; ['#exg', '#exm', '#exf'].forEach((q) => { const b = card.querySelector(q); if (b) b.disabled = false; }); bar.firstChild.style.width = '0%'; fastMode = ''; return false; }
    if (!blob || cancelExport) { msg.textContent = 'Export cancelled.'; closeModal(); renderNow(); return true; }
    const ext = fastMode === 'mp4' ? 'mp4' : 'webm';
    if (toMango && window.VidaMango) { const end2 = V.endTime(); V.drawFrame(cx, Math.min(1, end2 / 4)); const thumb = await new Promise((r) => cv.toBlob(r, 'image/jpeg', 0.82)); closeModal(); seek(0); VidaMango.deliver({ blob, ext, name: P().name || 'My video', duration: end2, w: P().w, h: P().h, thumb }); return true; }
    download(blob, (P().name || 'video') + '.' + ext); closeModal(); toast('Exported ' + ext.toUpperCase() + ' (' + Math.round(blob.size / 1048576 * 10) / 10 + ' MB)'); seek(0); return true;
  }
  async function runExport(bits, card, toMango) {
    if (fastMode && V.fastExport && await V.fastExportOk(cv.width, cv.height, Math.max(1, P().fps || 30), bits, fastMode) && (await V.fastAudioOk(fastMode) || !V.proj.clips.some((c) => c.type === 'audio' || c.type === 'video'))) { if (await runFast(bits, card, toMango)) return; }
    if (!window.MediaRecorder) { toast('This browser cannot record video. Try Chrome, Edge or Firefox.'); return; }
    V.initAudio(); exporting = V.exporting = true; cancelExport = false; if (window.VidaBg) { VidaBg.mode('orange'); VidaBg.paused = true; } $('ov').textContent = ''; const bar = card.querySelector('#exbar'), msg = card.querySelector('#exmsg'); bar.hidden = false; card.querySelector('#exg').disabled = true; card.querySelector('#exm').disabled = true; card.querySelector('#exf').disabled = true;
    const end = V.endTime(), stream = cv.captureStream(P().fps); if (V.recDest) V.recDest.stream.getAudioTracks().forEach((t) => stream.addTrack(t));
    const mimes = ['video/mp4;codecs=avc1.42E01E,mp4a.40.2', 'video/webm;codecs=vp9,opus', 'video/webm;codecs=vp8,opus', 'video/webm'], mime = mimes.find((m) => MediaRecorder.isTypeSupported(m)) || '';
    const rec = new MediaRecorder(stream, { mimeType: mime, videoBitsPerSecond: bits }), chunks = []; rec.ondataavailable = (e) => { if (e.data && e.data.size) chunks.push(e.data); };
    const stopped = new Promise((ok) => { rec.onstop = ok; });
    T = 0; V.syncMedia(0, false); V.drawFrame(cx, 0); await new Promise((r) => setTimeout(r, 450)); rec.start(250); const t0 = performance.now(); msg.textContent = 'Recording...';
    // the export records in real time. If you switch to another tab the browser stops drawing, so the recording is paused until you come back (no frozen or skipped part in the video)
    let hiddenAt = 0, shift = 0, paused = 0;
    const onVis = () => {
      if (document.hidden) { if (rec.state === 'recording') { rec.pause(); hiddenAt = performance.now(); V.pauseAll(); paused++; msg.textContent = 'Paused while Vida is in the background. Come back to this tab to keep recording.'; } }
      else if (hiddenAt) { shift += performance.now() - hiddenAt; hiddenAt = 0; if (rec.state === 'paused') rec.resume(); msg.textContent = 'Recording...'; }
    };
    document.addEventListener('visibilitychange', onVis);
    await new Promise((ok) => { const step = (now) => { if (hiddenAt) { requestAnimationFrame(step); return; } const t = (performance.now() - t0 - shift) / 1000; T = Math.min(t, end); V.syncMedia(T, true); V.drawFrame(cx, T); updateTime(); bar.firstChild.style.width = Math.min(100, T / end * 100) + '%'; if (cancelExport || t >= end) ok(); else requestAnimationFrame(step); }; requestAnimationFrame(step); });
    document.removeEventListener('visibilitychange', onVis); if (rec.state === 'paused') rec.resume(); rec.stop(); V.pauseAll(); await stopped; exporting = V.exporting = false; if (window.VidaBg) { VidaBg.paused = false; VidaBg.mode('cyan'); }
    if (cancelExport) { msg.textContent = 'Export cancelled.'; closeModal(); renderNow(); return; }
    const blob = new Blob(chunks, { type: mime.split(';')[0] || 'video/webm' }), ext = /mp4/.test(blob.type) ? 'mp4' : 'webm'; if (toMango && window.VidaMango) { const end2 = V.endTime(); V.drawFrame(cx, Math.min(1, end2 / 4)); const thumb = await new Promise((r) => cv.toBlob(r, 'image/jpeg', 0.82)); closeModal(); seek(0); VidaMango.deliver({ blob, ext, name: P().name || 'My video', duration: end2, w: P().w, h: P().h, thumb }); return; }
    download(blob, (P().name || 'video') + '.' + ext); closeModal(); toast('Exported ' + ext.toUpperCase() + ' (' + Math.round(blob.size / 1048576 * 10) / 10 + ' MB)'); seek(0);
  }

  // ---------- files ----------
  $('save').onclick = async () => { toast('Packing the project...'); let j; try { j = await V.toFile(); } catch (err) { toast(err && err.userMessage ? err.message : 'Saving failed: ' + ((err && err.message) || 'a file could not be read') + '. Free up some disk space and try again.'); return; } download(new Blob([j], { type: 'application/json' }), (P().name || 'project') + '.vida'); toast('Saved ' + Math.round(j.length / 1048576 * 10) / 10 + ' MB'); };
  $('open').onclick = () => $('openfile').click();
  $('openfile').onchange = (e) => { const f = e.target.files[0]; e.target.value = ''; if (!f) return; const r = new FileReader(); r.onload = () => { try { const o = JSON.parse(r.result); if (o.format !== 'vida') throw 0; if (window.RadiiFonts && o.fonts) RadiiFonts.adopt(o.fonts); loadProject(o.project, o.assets || []); toast('Opened ' + f.name); } catch (x) { toast('That is not a Vida project'); } }; r.readAsText(f); };
  function loadProject(proj, assets) {
    pause(); Object.keys(V.assets).forEach((id) => { URL.revokeObjectURL(V.assets[id].url); }); P().clips.forEach((c) => V.dropMedia(c.id)); V.assets = {}; V.store.clear();
    assets.forEach((a) => { const blob = a.blob || V.fromData(a.data); const x = { id: a.id, name: a.name, type: a.type, blob: blob, url: URL.createObjectURL(blob), w: a.w, h: a.h, dur: a.dur }; V.assets[a.id] = x; V.store.saveAsset(x); if (x.type === 'video') thumbOf(x).then(() => { renderLeft(); buildTimeline(); }); });
    V.proj = proj; sel = null; T = 0; $('title').value = proj.name; V.hist = []; V.histI = -1; V.snap(); V.onChange('load'); V.store.saveProj();
  }
  $('break').onclick = () => { pause(); if (window.VidaGames) VidaGames.open(); };
  // Tiv (the code editor) can show Vida in a frame or a tab and hand a .vida file over: #tiv-copy=1
  if (/[#&]tiv-copy=1/.test(location.hash)) {
    const ORIGINS = ['https://tiv.radii-office.com']; const tivo = /[#&]tivo=([^&]*)/.exec(location.hash); if (/^(localhost|127\.0\.0\.1)$/.test(location.hostname) && tivo) ORIGINS.push(decodeURIComponent(tivo[1]));
    let got = false;
    addEventListener('message', (e) => { if (got || ORIGINS.indexOf(e.origin) < 0 || !e.data || e.data.type !== 'tiv-file' || typeof e.data.text !== 'string') return; got = true; try { const o = JSON.parse(e.data.text); if (o.format !== 'vida') throw 0; if (window.RadiiFonts && o.fonts) RadiiFonts.adopt(o.fonts); loadProject(o.project, o.assets || []); toast('Opened ' + String(e.data.name || 'the project') + ' from Tiv (a copy: Save writes a file)'); } catch (err) { toast('That is not a Vida project file.'); } });
    const target = window.opener || (window.parent !== window ? window.parent : null); let n = 0; const ping = () => { if (!target || got || ++n > 60) return; ORIGINS.forEach((o) => { try { target.postMessage({ type: 'tiv-ready' }, o); } catch (er) { /* gone */ } }); setTimeout(ping, 500); }; ping();
  }
  $('title').oninput = (e) => { P().name = e.target.value; commitSoon(); };
  $('undo').onclick = () => { V.undo(); $('title').value = P().name; }; $('redo').onclick = () => { V.redo(); $('title').value = P().name; };

  // ---------- keyboard ----------
  document.addEventListener('keydown', (e) => {
    if (/^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) || exporting || !$('modal').hidden) return;
    const mod = e.ctrlKey || e.metaKey, k = e.key;
    if (!mod && !e.altKey && (k === 'h' || k === 'H')) { setHand(!handOn); } else if (!mod && (k === '=' || k === '+')) { e.preventDefault(); zoomBy(1.25); } else if (!mod && k === '-') { e.preventDefault(); zoomBy(1 / 1.25); } else if (!mod && k === '0') { viewFit(); } else if (!mod && k === '1') { viewActual(); } else if (!mod && (k === 'f' || k === 'F')) { viewToSel(); }
    else if (k === ' ') { e.preventDefault(); play(); } else if (mod && k.toLowerCase() === 'z') { e.preventDefault(); e.shiftKey ? $('redo').click() : $('undo').click(); } else if (mod && k.toLowerCase() === 'y') { e.preventDefault(); $('redo').click(); }
    else if (mod && k.toLowerCase() === 'c') { e.preventDefault(); copyClip(false); } else if (mod && k.toLowerCase() === 'x') { e.preventDefault(); copyClip(true); } else if (mod && k.toLowerCase() === 'v') { e.preventDefault(); pasteClip(); }
    else if (mod && k.toLowerCase() === 'd') { e.preventDefault(); dupClip(); } else if (k === 's' || k === 'S') { if (!mod) splitAt(); } else if (k === 'Delete' || k === 'Backspace') { e.preventDefault(); if (sel === 'camera' && camKey) { const c = V.cam(false); (camKey.props || [camKey.prop]).forEach((pr) => { const kk = V.kfList(c, pr).find((z) => Math.abs(z.t - camKey.k.t) < 1e-6); if (kk) V.delKey(c, pr, kk, true); }); camKey = null; commit(); buildTimeline(); renderNow(); renderInspector(); } else if (sel === 'camera') camRefuse(); else if (sel && sel.startsWith('cl:')) { const lf = V.cam().layers.find((q) => 'cl:' + q.id === sel); if (lf) removeCamLayer(lf); } else delClip(); }
    else if (k === 'ArrowLeft') { e.preventDefault(); pause(); seek(T - (e.shiftKey ? 1 : 1 / P().fps)); } else if (k === 'ArrowRight') { e.preventDefault(); pause(); seek(T + (e.shiftKey ? 1 : 1 / P().fps)); } else if (k === 'Home') { pause(); seek(0); } else if (k === 'End') { pause(); seek(V.endTime()); }
  });

  // ---------- start: bring back what the last visit left behind ----------
  // if the browser cannot keep a file for the next visit, say so right away (it would otherwise disappear after a refresh without warning)
  let failT = 0; V.store.fail = (a, err) => { if (Date.now() - failT < 8000) return; failT = Date.now(); toast('Could not keep "' + ((a && a.name) || 'a file') + '" for next time (' + ((err && err.message) || 'the browser could not write it') + '). It works now, but save the video to the Hub or a file before you close this tab, and free up some disk space.'); };
  async function init() {
    V.snap(); renderLeft(); sizeStage(); buildTimeline(); renderInspector(); renderNow(); $('undo').disabled = true; $('redo').disabled = true;
    // Mango shows Vida in a hidden frame to turn a Hub video into a file: then nothing here is restored or saved, so your own work is never touched
    if (window.parent !== window && /[?&]mango=(render|lite)(&|$)/.test(location.search)) { V.store.saveAsset = V.store.saveProj = V.store.clear = () => Promise.resolve(); V.autosave = () => {}; return; }
    const saved = await V.store.load();
    if (saved.proj) { try { const proj = JSON.parse(saved.proj); if (proj && proj.clips) { saved.assets.forEach((a) => { const x = { id: a.id, name: a.name, type: a.type, blob: a.blob, url: URL.createObjectURL(a.blob), w: a.w, h: a.h, dur: a.dur }; V.assets[a.id] = x; if (x.type === 'video') thumbOf(x).then(() => { renderLeft(); buildTimeline(); }); }); V.proj = proj; $('title').value = proj.name; V.hist = []; V.histI = -1; V.snap(); V.onChange('restore'); } } catch (e) { } }
  }
  window.VidaApp = { loadProject, modal, closeModal, toast, newVideo: () => loadProject(V.newProject(), []), select, seek, play, pause, addText, addShape, addAssetClip, importFile, importFiles, splitAt, TEMPLATES, QUICK, get T() { return T; }, get sel() { return sel; }, runExport };
  init();
})();
