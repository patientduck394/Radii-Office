// Boardly: the whiteboard page. Geometry lives in engine.js.
(() => {
  'use strict';
  const B = window.BoardlyEngine, $ = (s, r = document) => r.querySelector(s), NS = 'http://www.w3.org/2000/svg', KEY = 'boardly-board';
  const toast = (m) => { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2200); };
  const svg = $('#svg'), world = $('#world'), gObjs = $('#objs'), gLive = $('#live'), gSel = $('#selbox');
  const params = new URLSearchParams(location.search), EMBED = params.get('embed') === '1', TOKEN = (location.hash.match(/t=([\w-]+)/) || [])[1] || '';
  let O = [], view = { x: 0, y: 0, k: 1 }, tool = 'pen', color = '', size = 4, sel = [], hist = [], fut = [], drag = null;
  const INK = () => getComputedStyle(document.documentElement).getPropertyValue('--ink').trim() || '#222';
  const COLORS = ['', '#ff4d4d', '#ff9b3d', '#ffd23d', '#3ddc84', '#22c4d8', '#4d8bff', '#a259ff', '#ff6bd6'];
  // ---------- saving ----------
  const persist = () => { if (EMBED) return; try { localStorage.setItem(KEY, JSON.stringify({ name: $('#name').value, o: O })); } catch (e) { /* full */ } };
  const commit = () => { hist.push(JSON.stringify(O)); if (hist.length > 120) hist.shift(); fut = []; persist(); };
  const undo = () => { if (hist.length < 2) return; fut.push(hist.pop()); O = JSON.parse(hist[hist.length - 1]); sel = []; draw(); persist(); };
  const redo = () => { if (!fut.length) return; const s = fut.pop(); hist.push(s); O = JSON.parse(s); sel = []; draw(); persist(); };
  if (!EMBED) { try { const st = JSON.parse(localStorage.getItem(KEY) || 'null'); if (st && Array.isArray(st.o)) { O = st.o; $('#name').value = st.name || ''; } } catch (e) { /* new */ } }
  hist.push(JSON.stringify(O));
  // ---------- drawing ----------
  function draw() {
    world.setAttribute('transform', 'translate(' + view.x + ' ' + view.y + ') scale(' + view.k + ')'); $('#bg').setAttribute('fill', 'url(#dots)'); $('#dots').setAttribute('patternTransform', 'translate(' + view.x + ' ' + view.y + ') scale(' + view.k + ')'); $('#zv').textContent = Math.round(view.k * 100) + '%';
    const ink = INK(); gObjs.innerHTML = O.map((o) => '<g data-id="' + o.id + '">' + B.markup(o, ink) + '</g>').join('');
    gSel.innerHTML = sel.map((id) => { const o = O.find((x) => x.id === id); if (!o) return ''; const b = B.bounds(o); return '<rect x="' + (b.x0 - 4) + '" y="' + (b.y0 - 4) + '" width="' + (b.x1 - b.x0 + 8) + '" height="' + (b.y1 - b.y0 + 8) + '" fill="none" stroke="' + getComputedStyle(document.documentElement).getPropertyValue('--hi') + '" stroke-width="' + 1.5 / view.k + '" stroke-dasharray="' + 6 / view.k + ' ' + 4 / view.k + '"/>'; }).join('');
  }
  // ---------- the toolbar ----------
  const ICON = { select: '<path d="M6 3l14 9-6 1.5L11 20z" fill="currentColor"/>', hand: '<path d="M7 12V7M11 12V4M15 12V5M19 12V8M7 12c0 6 3 8 7 8s6-3 6-8l-3 3"/>', pen: '<path d="M4 20l3-1L19 7l-2-2L5 17z"/>', hl: '<path d="M5 18l4-1 9-9-3-3-9 9z"/><path d="M4 21h16" opacity=".5"/>', eraser: '<path d="M4 16l8-9 8 6-6 7H8z"/>', line: '<path d="M5 19 19 5"/>', arrow: '<path d="M5 19 19 5M10 5h9v9"/>', rect: '<rect x="4" y="6" width="18" height="12" rx="2"/>', ellipse: '<ellipse cx="13" cy="12" rx="9" ry="6"/>', text: '<path d="M5 6h16M13 6v14"/>', sticky: '<path d="M4 4h18v12l-6 6H4z"/><path d="M16 22v-6h6"/>' };
  const NAME = { select: 'Select', hand: 'Hand', pen: 'Pen', hl: 'Marker', eraser: 'Eraser', line: 'Line', arrow: 'Arrow', rect: 'Box', ellipse: 'Oval', text: 'Text', sticky: 'Sticky' };
  $('#bar').innerHTML = Object.keys(ICON).map((k) => '<button data-t="' + k + '" title="' + NAME[k] + '"><svg viewBox="0 0 26 24">' + ICON[k] + '</svg>' + NAME[k] + '</button>').join('') + '<span class="sep"></span>' + COLORS.map((c) => '<button class="sw" data-c="' + c + '" style="background:' + (c || 'var(--ink)') + '" title="' + (c || 'Default ink') + '"></button>').join('') + '<span class="sep"></span><input type="range" id="size" min="2" max="16" value="4" aria-label="Thickness">';
  const setTool = (t) => { tool = t; document.querySelectorAll('#bar [data-t]').forEach((b) => b.classList.toggle('on', b.dataset.t === t)); svg.style.cursor = t === 'hand' ? 'grab' : t === 'select' ? 'default' : t === 'eraser' ? 'cell' : 'crosshair'; if (t !== 'select') { sel = []; draw(); } };
  const setColor = (c) => { color = c; document.querySelectorAll('#bar .sw').forEach((b) => b.classList.toggle('on', b.dataset.c === c)); if (sel.length) { sel.forEach((id) => { const o = O.find((x) => x.id === id); if (o) o.c = c; }); commit(); draw(); } };
  $('#bar').addEventListener('click', (e) => { const t = e.target.closest('[data-t]'); if (t) setTool(t.dataset.t); const c = e.target.closest('[data-c]'); if (c) setColor(c.dataset.c); });
  $('#size').addEventListener('input', (e) => { size = +e.target.value; });
  setTool('pen'); setColor('');
  // ---------- pointer work ----------
  const pt = (ev) => { const r = svg.getBoundingClientRect(); return { x: (ev.clientX - r.left - view.x) / view.k, y: (ev.clientY - r.top - view.y) / view.k }; };
  const top = (p) => { for (let i = O.length - 1; i >= 0; i--) if (B.hit(O[i], p.x, p.y, 6 / view.k)) return O[i]; return null; };
  const pointers = new Map(); let pinch = null;
  svg.addEventListener('pointerdown', (ev) => {
    ev.preventDefault(); if (!$('#edit').hidden) $('#edit').blur(); svg.setPointerCapture(ev.pointerId); pointers.set(ev.pointerId, { x: ev.clientX, y: ev.clientY });
    if (pointers.size === 2) { const [a, b] = [...pointers.values()]; pinch = { d: Math.hypot(a.x - b.x, a.y - b.y), k: view.k, cx: (a.x + b.x) / 2, cy: (a.y + b.y) / 2, vx: view.x, vy: view.y }; drag = null; gLive.innerHTML = ''; return; }
    const p = pt(ev);
    if (tool === 'hand' || ev.button === 1) { drag = { k: 'pan', sx: ev.clientX, sy: ev.clientY, vx: view.x, vy: view.y }; return; }
    if (tool === 'pen' || tool === 'hl') { drag = { k: 'ink', o: { id: B.uid(), t: tool, c: color, s: size, pts: [[p.x, p.y]] } }; return; }
    if (tool === 'eraser') { drag = { k: 'erase', gone: false }; eraseAt(p); return; }
    if (tool === 'line' || tool === 'arrow') { drag = { k: 'shape', o: { id: B.uid(), t: tool, c: color, s: size, x1: p.x, y1: p.y, x2: p.x, y2: p.y } }; return; }
    if (tool === 'rect' || tool === 'ellipse') { drag = { k: 'shape', sx: p.x, sy: p.y, o: { id: B.uid(), t: tool, c: color, s: size, x: p.x, y: p.y, w: 0, h: 0 } }; return; }
    if (tool === 'text') { newText(p, 'text'); return; } if (tool === 'sticky') { newText(p, 'sticky'); return; }
    if (tool === 'select') { const o = top(p); if (o) { if (!sel.includes(o.id)) sel = ev.shiftKey ? sel.concat(o.id) : [o.id]; drag = { k: 'move', last: p, moved: false }; } else { sel = []; drag = { k: 'pan', sx: ev.clientX, sy: ev.clientY, vx: view.x, vy: view.y }; } draw(); }
  });
  svg.addEventListener('pointermove', (ev) => {
    if (pointers.has(ev.pointerId)) pointers.set(ev.pointerId, { x: ev.clientX, y: ev.clientY });
    if (pinch && pointers.size >= 2) { const [a, b] = [...pointers.values()], d = Math.hypot(a.x - b.x, a.y - b.y), k = Math.min(4, Math.max(0.1, pinch.k * d / pinch.d)), r = svg.getBoundingClientRect(), mx = pinch.cx - r.left, my = pinch.cy - r.top; view.x = mx - (mx - pinch.vx) * (k / pinch.k) + ((a.x + b.x) / 2 - pinch.cx); view.y = my - (my - pinch.vy) * (k / pinch.k) + ((a.y + b.y) / 2 - pinch.cy); view.k = k; draw(); return; }
    if (!drag) return; const p = pt(ev);
    if (drag.k === 'pan') { view.x = drag.vx + ev.clientX - drag.sx; view.y = drag.vy + ev.clientY - drag.sy; draw(); }
    else if (drag.k === 'ink') { const l = drag.o.pts[drag.o.pts.length - 1]; if (Math.hypot(p.x - l[0], p.y - l[1]) * view.k > 1.5) { drag.o.pts.push([p.x, p.y]); gLive.innerHTML = B.markup(drag.o, INK()); } }
    else if (drag.k === 'erase') eraseAt(p);
    else if (drag.k === 'shape') { const o = drag.o; if (o.x1 != null) { o.x2 = p.x; o.y2 = p.y; if (ev.shiftKey) { const dx = p.x - o.x1, dy = p.y - o.y1; if (Math.abs(dx) > Math.abs(dy) * 2) o.y2 = o.y1; else if (Math.abs(dy) > Math.abs(dx) * 2) o.x2 = o.x1; } } else { o.x = Math.min(drag.sx, p.x); o.y = Math.min(drag.sy, p.y); o.w = Math.abs(p.x - drag.sx); o.h = Math.abs(p.y - drag.sy); if (ev.shiftKey) { o.h = o.w; } } gLive.innerHTML = B.markup(o, INK()); }
    else if (drag.k === 'move') { const dx = p.x - drag.last.x, dy = p.y - drag.last.y; sel.forEach((id) => B.move(O.find((x) => x.id === id), dx, dy)); drag.last = p; drag.moved = true; draw(); }
  });
  const end = (ev) => {
    pointers.delete(ev.pointerId); if (pinch) { if (pointers.size < 2) pinch = null; return; } if (!drag) return; const d = drag; drag = null; gLive.innerHTML = '';
    if (d.k === 'ink') { if (d.o.pts.length > 2) d.o.pts = B.simplify(d.o.pts, 0.7 / view.k); O.push(d.o); commit(); draw(); }
    else if (d.k === 'shape') { const o = d.o, tiny = o.x1 != null ? Math.hypot(o.x2 - o.x1, o.y2 - o.y1) < 4 : o.w < 4 && o.h < 4; if (!tiny) { O.push(o); commit(); } draw(); }
    else if (d.k === 'erase' && d.gone) { commit(); draw(); } else if (d.k === 'move' && d.moved) commit();
  };
  svg.addEventListener('pointerup', end); svg.addEventListener('pointercancel', end);
  function eraseAt(p) { const n = O.length; const rad = 10 / view.k; O = O.filter((o) => !B.hit(o, p.x, p.y, rad)); if (O.length !== n) { drag.gone = true; draw(); } }
  svg.addEventListener('wheel', (ev) => { ev.preventDefault(); if (ev.ctrlKey || ev.metaKey) { const r = svg.getBoundingClientRect(), mx = ev.clientX - r.left, my = ev.clientY - r.top, k0 = view.k, k1 = Math.min(4, Math.max(0.1, k0 * Math.exp(-ev.deltaY * 0.01))); view.x = mx - (mx - view.x) * (k1 / k0); view.y = my - (my - view.y) * (k1 / k0); view.k = k1; } else { view.x -= ev.deltaX; view.y -= ev.deltaY; } draw(); }, { passive: false });
  function fit() { if (!O.length) { view = { x: 0, y: 0, k: 1 }; return draw(); } let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; O.forEach((o) => { const b = B.bounds(o); x0 = Math.min(x0, b.x0); y0 = Math.min(y0, b.y0); x1 = Math.max(x1, b.x1); y1 = Math.max(y1, b.y1); }); const r = svg.getBoundingClientRect(), k = Math.min(2, Math.max(0.1, Math.min((r.width - 120) / (x1 - x0), (r.height - 200) / (y1 - y0)))); view.k = k; view.x = (r.width - (x1 - x0) * k) / 2 - x0 * k; view.y = (r.height - (y1 - y0) * k) / 2 - y0 * k - 20; draw(); }
  $('#zin').onclick = () => { view.k = Math.min(4, view.k * 1.25); draw(); }; $('#zout').onclick = () => { view.k = Math.max(0.1, view.k / 1.25); draw(); }; $('#fit').onclick = fit;
  // ---------- text and sticky notes ----------
  const edit = $('#edit');
  function newText(p, kind) { const o = kind === 'sticky' ? { id: B.uid(), t: 'sticky', c: color || '#ffe66d', x: p.x - 90, y: p.y - 60, w: 180, h: 130, text: '' } : { id: B.uid(), t: 'text', c: color, s: Math.max(4, size), x: p.x, y: p.y, w: 120, h: 30, text: '' }; editText(o, true); }
  function editText(o, isNew) {
    const r = svg.getBoundingClientRect(); edit.hidden = false; edit.style.left = Math.max(6, r.left + view.x + o.x * view.k) + 'px'; edit.style.top = (r.top + view.y + o.y * view.k) + 'px'; edit.style.width = Math.max(180, (o.w || 120) * view.k) + 'px'; edit.style.height = o.t === 'sticky' ? Math.max(100, o.h * view.k) + 'px' : '60px'; edit.value = o.text; edit.focus();
    const done = () => { edit.removeEventListener('blur', done); edit.removeEventListener('keydown', kd); edit.hidden = true; const t = edit.value; if (t.trim()) { o.text = t; if (o.t === 'text') { const fs = Math.max(12, o.s * 4), ls = t.split('\n'); o.w = Math.max(...ls.map((l) => l.length)) * fs * 0.6; o.h = ls.length * fs * 1.25; } if (isNew) O.push(o); commit(); } else if (!isNew) { O = O.filter((x) => x.id !== o.id); commit(); } draw(); }, kd = (e) => { if (e.key === 'Escape') { edit.value = isNew ? '' : o.text; edit.blur(); } if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) edit.blur(); };
    edit.addEventListener('blur', done); edit.addEventListener('keydown', kd);
  }
  svg.addEventListener('dblclick', (ev) => { const o = top(pt(ev)); if (o && (o.t === 'text' || o.t === 'sticky')) editText(o, false); });
  // ---------- keys ----------
  document.addEventListener('keydown', (e) => {
    if (e.target.matches('input, textarea')) return; const mod = e.metaKey || e.ctrlKey, k = e.key.toLowerCase();
    if (mod && k === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); } else if (mod && k === 'y') { e.preventDefault(); redo(); }
    else if ((e.key === 'Delete' || e.key === 'Backspace') && sel.length) { e.preventDefault(); O = O.filter((o) => !sel.includes(o.id)); sel = []; commit(); draw(); }
    else if (mod && k === 'd' && sel.length) { e.preventDefault(); const cps = sel.map((id) => { const o = JSON.parse(JSON.stringify(O.find((x) => x.id === id))); o.id = B.uid(); B.move(o, 20, 20); return o; }); O.push(...cps); sel = cps.map((o) => o.id); commit(); draw(); }
    else if (e.key === ' ') { /* hold space to pan is handled by the hand tool */ }
    else if (!mod) { const m = { v: 'select', h: 'hand', p: 'pen', m: 'hl', e: 'eraser', l: 'line', a: 'arrow', r: 'rect', o: 'ellipse', t: 'text', s: 'sticky' }[k]; if (m) setTool(m); }
  });
  // ---------- files ----------
  $('#undo').onclick = undo; $('#redo').onclick = redo; $('#name').addEventListener('input', persist);
  const dl = (name, data, type) => { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([data], { type })); a.download = name; document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 400); };
  const base = () => ($('#name').value.trim().replace(/[^\w\- ]+/g, '').replace(/\s+/g, '-') || 'board');
  function pngOut(cb) { const s = B.toSVG(O, '#ffffff', '#222222'), vb = /viewBox="([^"]+)"/.exec(s)[1].split(' ').map(Number), k = Math.min(3, 4000 / Math.max(vb[2], vb[3])), img = new Image(); img.onload = () => { const c = document.createElement('canvas'); c.width = Math.round(vb[2] * k); c.height = Math.round(vb[3] * k); c.getContext('2d').drawImage(img, 0, 0, c.width, c.height); c.toBlob(cb, 'image/png'); }; img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(s.replace('<svg ', '<svg width="' + vb[2] + '" height="' + vb[3] + '" ')); }
  const menu = (btn, items) => { document.querySelectorAll('.pop').forEach((p) => p.remove()); const p = document.createElement('div'); p.className = 'pop'; const r = btn.getBoundingClientRect(); p.style.cssText = 'top:' + (r.bottom + 6) + 'px;right:12px'; items.forEach(([l, f]) => { const b = document.createElement('button'); b.textContent = l; b.onclick = () => { p.remove(); f(); }; p.append(b); }); document.body.append(p); setTimeout(() => document.addEventListener('click', () => p.remove(), { once: true }), 0); };
  $('#export').onclick = (ev) => menu(ev.currentTarget, [['PNG picture', () => pngOut((b) => dl(base() + '.png', b, 'image/png'))], ['SVG picture', () => dl(base() + '.svg', B.toSVG(O, '#ffffff', '#222222'), 'image/svg+xml')], ['Board file (.json)', () => dl(base() + '.boardly.json', JSON.stringify({ boardly: 1, name: $('#name').value, o: O }), 'application/json')]]);
  $('#import').onclick = () => { const i = document.createElement('input'); i.type = 'file'; i.accept = '.json'; i.onchange = () => { const f = i.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { try { const j = JSON.parse(String(r.result)); if (!Array.isArray(j.o)) throw new Error('not a Boardly file'); O = j.o; $('#name').value = j.name || ''; sel = []; commit(); draw(); fit(); toast('Imported ' + f.name); } catch (e) { toast('Could not read that: ' + e.message); } }; r.readAsText(f); }; i.click(); };
  $('#clear').onclick = () => { if (!O.length || !confirm('Clear the whole board? You can still press Undo.')) return; O = []; sel = []; commit(); draw(); };
  $('#themebtn').onclick = (ev) => menu(ev.currentTarget, window.AppTheme.list.map((x) => [x.n, () => { window.AppTheme.set(x.id); setTimeout(draw, 50); }]));
  // ---------- embedded in another app (Flowbin pages, Writeout): the page sends the board, the board sends it back ----------
  if (EMBED) {
    $('#done').hidden = false; $('#cancel').hidden = false; $('#export').hidden = false; $('#top').classList.add('embed');
    const post = (m) => parent.postMessage(Object.assign({ bd: m.bd, t: TOKEN }, m), location.origin);
    addEventListener('message', (e) => { if (e.origin !== location.origin || !e.data || e.data.bd !== 'load' || e.data.t !== TOKEN) return; try { const j = typeof e.data.board === 'string' ? JSON.parse(e.data.board) : e.data.board; if (j && Array.isArray(j.o)) { O = j.o; hist = [JSON.stringify(O)]; draw(); fit(); } } catch (er) { /* keep an empty board */ } });
    $('#done').onclick = () => pngOut((b) => { const r = new FileReader(); r.onload = () => post({ bd: 'done', board: JSON.stringify({ boardly: 1, o: O }), picture: r.result }); r.readAsDataURL(b); });
    $('#cancel').onclick = () => post({ bd: 'cancel' });
    post({ bd: 'ready' });
  }
  addEventListener('resize', draw);
  draw(); if (O.length) setTimeout(fit, 30);
  window.BoardlyApp = { objects: () => O, draw, fit };
})();
