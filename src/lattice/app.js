// Lattice: the editor. The maths lives in engine.js.
(() => {
  'use strict';
  const E = window.LatticeEngine, $ = (s, r = document) => r.querySelector(s), NS = 'http://www.w3.org/2000/svg', KEY = 'lattice-diagram';
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const toast = (m) => { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2400); };
  const svg = $('#svg'), world = $('#world'), gEdges = $('#edges'), gNodes = $('#nodes'), gOver = $('#over');
  let D = { nodes: [], edges: [] }, view = { x: 60, y: 60, k: 1 }, tool = 'select', sel = null, selKind = null, hist = [], fut = [], drag = null, snap = true;
  const GRID = 20, snapv = (v) => (snap ? Math.round(v / GRID) * GRID : v);
  const theme = () => { const cs = getComputedStyle(document.documentElement); return { ink: cs.getPropertyValue('--ink').trim() || '#222', fill: cs.getPropertyValue('--sunk').trim() || '#fff', line: cs.getPropertyValue('--mute').trim() || '#666' }; };
  const exportTheme = { ink: '#1a1a1a', fill: '#ffffff', line: '#444444' };
  // ---------- saving and history ----------
  const COLORS = ['', '#ffd6d6', '#ffe8c7', '#fff4a8', '#d8f5c9', '#c9f3ef', '#cfe3ff', '#e5d6ff', '#ffd3ec', '#dfe5ea'];
  function persist() { try { localStorage.setItem(KEY, JSON.stringify({ name: $('#name').value, d: D })); } catch (e) { /* full */ } }
  function commit() { hist.push(JSON.stringify(D)); if (hist.length > 100) hist.shift(); fut = []; persist(); }
  function undo() { if (hist.length < 2) return; fut.push(hist.pop()); D = JSON.parse(hist[hist.length - 1]); sel = null; draw(); persist(); }
  function redo() { if (!fut.length) return; const s = fut.pop(); hist.push(s); D = JSON.parse(s); sel = null; draw(); persist(); }
  try { const st = JSON.parse(localStorage.getItem(KEY) || 'null'); if (st && st.d) { D = st.d; $('#name').value = st.name || ''; } } catch (e) { /* new */ }
  if (!D.nodes.length) D = E.fromText('Idea -> {Works?}\n{Works?} -> Ship it: yes\n{Works?} -> Rethink: no\nRethink -> Idea');
  hist.push(JSON.stringify(D));
  // ---------- drawing ----------
  const mk = (tag, attrs, html) => { const e = document.createElementNS(NS, tag); for (const k in attrs || {}) e.setAttribute(k, attrs[k]); if (html != null) e.innerHTML = html; return e; };
  const idx = () => Object.fromEntries(D.nodes.map((n) => [n.id, n]));
  function draw() {
    const th = theme(), ix = idx(); gEdges.innerHTML = ''; gNodes.innerHTML = ''; gOver.innerHTML = '';
    world.setAttribute('transform', 'translate(' + view.x + ' ' + view.y + ') scale(' + view.k + ')'); $('#zv').textContent = Math.round(view.k * 100) + '%';
    $('#gridrect').setAttribute('transform', ''); $('#grid').setAttribute('patternTransform', 'translate(' + view.x + ' ' + view.y + ') scale(' + view.k + ')');
    D.edges.forEach((e) => { const a = ix[e.from], b = ix[e.to]; if (!a || !b) return; const r = E.route(a, b, e.route); const g = mk('g', { class: 'edge' + (selKind === 'edge' && sel === e.id ? ' sel' : ''), 'data-id': e.id }); g.append(mk('path', { d: r.d, fill: 'none', stroke: th.line, 'stroke-width': 2 })); if (e.arrow) g.append(mk('polygon', { points: E.arrowHead(r.pts).map((p) => p.x + ',' + p.y).join(' '), fill: th.line })); g.append(mk('path', { d: r.d, class: 'hit' })); if (e.text) { const t = mk('text', { x: r.label.x, y: r.label.y - 6, 'text-anchor': 'middle', fill: th.ink, 'font-size': 13 }); t.textContent = e.text; const bg = mk('rect', { x: r.label.x - e.text.length * 3.6 - 3, y: r.label.y - 20, width: e.text.length * 7.2 + 6, height: 18, fill: getComputedStyle(document.documentElement).getPropertyValue('--paper'), opacity: 0.85 }); g.append(bg, t); } if (selKind === 'edge' && sel === e.id) g.firstChild.setAttribute('stroke', getComputedStyle(document.documentElement).getPropertyValue('--hi')); gEdges.append(g); });
    D.nodes.forEach((n) => { const g = mk('g', { class: 'node' + (selKind === 'node' && sel === n.id ? ' sel' : ''), 'data-id': n.id }); g.innerHTML = E.shape(n, th); String(n.text).split('\n').forEach((t, i, a) => { const x = mk('text', { x: n.x + n.w / 2, y: n.y + n.h / 2 + (i - (a.length - 1) / 2) * 17 + 5, 'text-anchor': 'middle', fill: n.kind === 'note' ? '#222' : th.ink, 'font-size': 14 }); x.textContent = t; g.append(x); }); const first = g.firstElementChild; if (first && selKind === 'node' && sel === n.id) { first.setAttribute('stroke', getComputedStyle(document.documentElement).getPropertyValue('--hi')); first.setAttribute('stroke-width', 3); } gNodes.append(g); });
    if (selKind === 'node') { const n = ix[sel]; if (n) { const hi = (c, x, y, cls, extra) => gOver.append(mk('circle', Object.assign({ cx: x, cy: y, r: 6, class: cls, 'data-h': c }, extra || {}))); [['nw', n.x, n.y], ['ne', n.x + n.w, n.y], ['sw', n.x, n.y + n.h], ['se', n.x + n.w, n.y + n.h]].forEach((h) => hi(h[0], h[1], h[2], 'handle')); [['t', n.x + n.w / 2, n.y - 16], ['b', n.x + n.w / 2, n.y + n.h + 16], ['l', n.x - 16, n.y + n.h / 2], ['r', n.x + n.w + 16, n.y + n.h / 2]].forEach((h) => hi('dot', h[1], h[2], 'dot', { 'data-from': n.id })); } }
    side();
  }
  // ---------- tools column ----------
  const ICON = { select: '<path d="M8 4l14 8-6 2-3 6z" fill="currentColor"/>', pan: '<path d="M6 12V8M10 12V5M14 12V6M18 12V9M6 12c0 6 3 8 7 8s6-3 6-8l-3 3" />', connect: '<circle cx="6" cy="16" r="3"/><circle cx="24" cy="6" r="3"/><path d="M9 14 21 8"/>', box: '<rect x="3" y="4" width="24" height="14" rx="2"/>', round: '<rect x="3" y="4" width="24" height="14" rx="7"/>', diamond: '<path d="M15 2 28 11 15 20 2 11z"/>', ellipse: '<ellipse cx="15" cy="11" rx="12" ry="8"/>', para: '<path d="M8 4h20l-6 14H2z"/>', cylinder: '<ellipse cx="15" cy="5" rx="10" ry="3"/><path d="M5 5v12c0 2 4 3 10 3s10-1 10-3V5"/>', note: '<path d="M4 3h16l6 6v10H4z"/>', text: '<path d="M6 5h18M15 5v14"/>' };
  const NAMEOF = { select: 'Select', pan: 'Pan', connect: 'Connect', box: 'Box', round: 'Round', diamond: 'Decision', ellipse: 'Oval', para: 'Data', cylinder: 'Store', note: 'Note', text: 'Text' };
  $('#tools').innerHTML = Object.keys(ICON).map((k, i) => (i === 3 ? '<hr>' : '') + '<button data-t="' + k + '" title="' + NAMEOF[k] + '"><svg viewBox="0 0 30 22">' + ICON[k] + '</svg>' + NAMEOF[k] + '</button>').join('');
  const setTool = (t) => { tool = t; document.querySelectorAll('#tools button').forEach((b) => b.classList.toggle('on', b.dataset.t === t)); svg.style.cursor = t === 'pan' ? 'grab' : t === 'select' ? 'default' : 'crosshair'; $('#hint').textContent = t === 'select' ? 'Drag shapes, drag the blue dots to connect, double-click to edit text.' : t === 'pan' ? 'Drag to move around.' : t === 'connect' ? 'Drag from one shape to another.' : 'Click the canvas to place a ' + NAMEOF[t].toLowerCase() + '.'; };
  $('#tools').addEventListener('click', (e) => { const b = e.target.closest('[data-t]'); if (b) setTool(b.dataset.t); }); setTool('select');
  // ---------- the side panel ----------
  function side() {
    const n = selKind === 'node' ? idx()[sel] : null, ed = selKind === 'edge' ? D.edges.find((x) => x.id === sel) : null; let h = '';
    if (n) h += '<div><h4>Shape</h4><div class="sw">' + COLORS.map((c) => '<button data-c="' + c + '" class="' + (n.color === c ? 'on' : '') + '" style="background:' + (c || 'var(--paper)') + '" title="' + (c || 'Default') + '"></button>').join('') + '</div></div><div><h4>Kind</h4><select data-k="kind">' + Object.keys(E.SIZE).map((k) => '<option value="' + k + '"' + (k === n.kind ? ' selected' : '') + '>' + NAMEOF[k] + '</option>').join('') + '</select></div><div class="row"><button class="b" data-a="dup">Duplicate</button> <button class="b" data-a="del">Delete</button></div>';
    if (ed) h += '<div><h4>Line</h4><select data-k="route"><option value="ortho"' + (ed.route === 'ortho' ? ' selected' : '') + '>Right angles</option><option value="straight"' + (ed.route === 'straight' ? ' selected' : '') + '>Straight</option><option value="curve"' + (ed.route === 'curve' ? ' selected' : '') + '>Curved</option></select></div><div><label><input type="checkbox" data-k="arrow"' + (ed.arrow ? ' checked' : '') + '> Arrow head</label></div><div class="row"><button class="b" data-a="flip">Reverse</button> <button class="b" data-a="del">Delete</button></div>';
    h += '<div><h4>Diagram from text</h4><textarea id="dsl" spellcheck="false" placeholder="Start -> Check -> {OK?}\n{OK?} -> Done: yes\n{OK?} -> Fix: no"></textarea><div class="row"><button class="b go" data-a="dslnew">Replace</button> <button class="b" data-a="dsladd">Add</button></div><p class="mute">(Round) [Box] {Decision?} ((Oval)) &lt;Note&gt; [(Store)] /Data/ and -> arrows, -- plain lines, ": label" after a line.</p></div><div><h4>Arrange</h4><div class="row"><button class="b" data-a="lay-down">Tidy top to bottom</button> <button class="b" data-a="lay-right">Tidy left to right</button></div><label><input type="checkbox" id="snap"' + (snap ? ' checked' : '') + '> Snap to grid</label></div>';
    const keep = $('#dsl') ? $('#dsl').value : ''; $('#side').innerHTML = h; if ($('#dsl')) $('#dsl').value = keep;
  }
  $('#side').addEventListener('click', (e) => {
    const c = e.target.closest('[data-c]'); if (c && selKind === 'node') { idx()[sel].color = c.dataset.c; commit(); draw(); return; }
    const a = e.target.closest('[data-a]'); if (!a) return; const x = a.dataset.a;
    if (x === 'del') delSel(); else if (x === 'dup' && selKind === 'node') { const n = idx()[sel], cp = E.node(Object.assign({}, n, { id: undefined, x: n.x + 30, y: n.y + 30 })); D.nodes.push(cp); sel = cp.id; commit(); draw(); } else if (x === 'flip' && selKind === 'edge') { const ed = D.edges.find((q) => q.id === sel); [ed.from, ed.to] = [ed.to, ed.from]; commit(); draw(); }
    else if (x === 'dslnew' || x === 'dsladd') { const t = $('#dsl').value; if (!t.trim()) return toast('Write a few lines first'); const nd = E.fromText(t); if (x === 'dslnew') D = nd; else { const ox = Math.max(0, ...D.nodes.map((n) => n.x + n.w)) + 80; nd.nodes.forEach((n) => { n.x += ox; }); D.nodes.push(...nd.nodes); D.edges.push(...nd.edges); } sel = null; commit(); draw(); fit(); }
    else if (x === 'lay-down' || x === 'lay-right') { E.layout(D, x === 'lay-down' ? 'down' : 'right'); commit(); draw(); fit(); }
  });
  $('#side').addEventListener('change', (e) => { const k = e.target.dataset.k; if (e.target.id === 'snap') { snap = e.target.checked; return; } if (!k) return; if (selKind === 'node' && k === 'kind') { const n = idx()[sel]; n.kind = e.target.value; const s = E.SIZE[n.kind]; n.w = s[0]; n.h = s[1]; } else if (selKind === 'edge') { const ed = D.edges.find((q) => q.id === sel); if (k === 'arrow') ed.arrow = e.target.checked; else ed[k] = e.target.value; } commit(); draw(); });
  function delSel() { if (!sel) return; if (selKind === 'node') { D.nodes = D.nodes.filter((n) => n.id !== sel); D.edges = D.edges.filter((e) => e.from !== sel && e.to !== sel); } else D.edges = D.edges.filter((e) => e.id !== sel); sel = null; commit(); draw(); }
  // ---------- pointer work ----------
  const pt = (ev) => { const r = svg.getBoundingClientRect(); return { x: (ev.clientX - r.left - view.x) / view.k, y: (ev.clientY - r.top - view.y) / view.k }; };
  const nodeAt = (p, skip) => { for (let i = D.nodes.length - 1; i >= 0; i--) { const n = D.nodes[i]; if (n.id !== skip && p.x >= n.x && p.x <= n.x + n.w && p.y >= n.y && p.y <= n.y + n.h) return n; } return null; };
  svg.addEventListener('pointerdown', (ev) => {
    ev.preventDefault(); if (!$('#edit').hidden) $('#edit').blur(); svg.setPointerCapture(ev.pointerId); const p = pt(ev), tg = ev.target;
    if (tool === 'pan' || ev.button === 1 || ev.spaceKey) { drag = { k: 'pan', sx: ev.clientX, sy: ev.clientY, vx: view.x, vy: view.y }; return; }
    const hd = tg.closest && tg.closest('[data-h]'); if (hd && selKind === 'node') { const n = idx()[sel]; if (hd.dataset.h === 'dot') drag = { k: 'link', from: n.id, p }; else drag = { k: 'resize', n, c: hd.dataset.h, o: { x: n.x, y: n.y, w: n.w, h: n.h } }; return; }
    const ng = tg.closest && tg.closest('.node'), eg = tg.closest && tg.closest('.edge');
    if (tool === 'connect') { const n = nodeAt(p); if (n) drag = { k: 'link', from: n.id, p }; return; }
    if (tool !== 'select') { const n = E.node({ kind: tool, x: snapv(p.x - E.SIZE[tool][0] / 2), y: snapv(p.y - E.SIZE[tool][1] / 2), text: tool === 'text' ? 'Text' : '' }); D.nodes.push(n); sel = n.id; selKind = 'node'; commit(); setTool('select'); draw(); startEdit(n); return; }
    if (ng) { sel = ng.dataset.id; selKind = 'node'; const n = idx()[sel]; drag = { k: 'move', n, ox: p.x - n.x, oy: p.y - n.y, moved: false }; draw(); return; }
    if (eg) { sel = eg.dataset.id; selKind = 'edge'; draw(); return; }
    sel = null; selKind = null; draw(); drag = { k: 'pan', sx: ev.clientX, sy: ev.clientY, vx: view.x, vy: view.y };
  });
  svg.addEventListener('pointermove', (ev) => {
    if (!drag) return; const p = pt(ev);
    if (drag.k === 'pan') { view.x = drag.vx + ev.clientX - drag.sx; view.y = drag.vy + ev.clientY - drag.sy; draw(); }
    else if (drag.k === 'move') { drag.n.x = snapv(p.x - drag.ox); drag.n.y = snapv(p.y - drag.oy); drag.moved = true; draw(); }
    else if (drag.k === 'resize') { const o = drag.o, n = drag.n, c = drag.c; let x = o.x, y = o.y, w = o.w, h = o.h; if (c.includes('e')) w = Math.max(40, snapv(p.x) - o.x); if (c.includes('s')) h = Math.max(24, snapv(p.y) - o.y); if (c.includes('w')) { const nx = Math.min(snapv(p.x), o.x + o.w - 40); w = o.x + o.w - nx; x = nx; } if (c.includes('n')) { const ny = Math.min(snapv(p.y), o.y + o.h - 24); h = o.y + o.h - ny; y = ny; } Object.assign(n, { x, y, w, h }); draw(); }
    else if (drag.k === 'link') { draw(); const a = idx()[drag.from], c = E.center(a), t = nodeAt(p, drag.from); gOver.append(mk('line', { x1: c.x, y1: c.y, x2: p.x, y2: p.y, stroke: getComputedStyle(document.documentElement).getPropertyValue('--hi'), 'stroke-width': 2, 'stroke-dasharray': '6 4' })); if (t) gOver.append(mk('rect', { x: t.x - 4, y: t.y - 4, width: t.w + 8, height: t.h + 8, fill: 'none', stroke: getComputedStyle(document.documentElement).getPropertyValue('--hi'), 'stroke-width': 2, rx: 8 })); }
  });
  svg.addEventListener('pointerup', (ev) => {
    if (!drag) return; const p = pt(ev), d = drag; drag = null;
    if (d.k === 'move' && d.moved) commit(); else if (d.k === 'resize') commit();
    else if (d.k === 'link') { const t = nodeAt(p, d.from); if (t) { D.edges.push(E.edge({ from: d.from, to: t.id })); commit(); } else if (Math.hypot(p.x - d.p.x, p.y - d.p.y) > 30) { const a = idx()[d.from], n = E.node({ kind: a.kind === 'text' ? 'box' : a.kind, x: snapv(p.x - a.w / 2), y: snapv(p.y - a.h / 2), text: '' }); D.nodes.push(n); D.edges.push(E.edge({ from: d.from, to: n.id })); sel = n.id; selKind = 'node'; commit(); draw(); startEdit(n); return; } draw(); }
  });
  svg.addEventListener('dblclick', (ev) => { const ng = ev.target.closest('.node'), eg = ev.target.closest('.edge'); if (ng) startEdit(idx()[ng.dataset.id]); else if (eg) startEdit(D.edges.find((e) => e.id === eg.dataset.id), true); else { const n = E.node({ kind: 'box', x: snapv(pt(ev).x - 70), y: snapv(pt(ev).y - 30) }); D.nodes.push(n); sel = n.id; selKind = 'node'; commit(); draw(); startEdit(n); } });
  svg.addEventListener('wheel', (ev) => { ev.preventDefault(); if (ev.ctrlKey || ev.metaKey || Math.abs(ev.deltaY) > 40) { const r = svg.getBoundingClientRect(), mx = ev.clientX - r.left, my = ev.clientY - r.top, k0 = view.k, k1 = Math.min(3, Math.max(0.2, k0 * Math.exp(-ev.deltaY * 0.0015))); view.x = mx - (mx - view.x) * (k1 / k0); view.y = my - (my - view.y) * (k1 / k0); view.k = k1; } else { view.x -= ev.deltaX; view.y -= ev.deltaY; } draw(); }, { passive: false });
  function fit() { if (!D.nodes.length) return; let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; D.nodes.forEach((n) => { x0 = Math.min(x0, n.x); y0 = Math.min(y0, n.y); x1 = Math.max(x1, n.x + n.w); y1 = Math.max(y1, n.y + n.h); }); const r = svg.getBoundingClientRect(), k = Math.min(1.5, Math.max(0.2, Math.min((r.width - 100) / (x1 - x0), (r.height - 100) / (y1 - y0)))); view.k = k; view.x = (r.width - (x1 - x0) * k) / 2 - x0 * k; view.y = (r.height - (y1 - y0) * k) / 2 - y0 * k; draw(); }
  $('#zin').onclick = () => { view.k = Math.min(3, view.k * 1.2); draw(); }; $('#zout').onclick = () => { view.k = Math.max(0.2, view.k / 1.2); draw(); }; $('#fit').onclick = fit;
  // ---------- editing text on the canvas ----------
  const edit = $('#edit');
  function startEdit(o, isEdge) {
    const ix = idx(); let cx, cy; if (isEdge) { const r = E.route(ix[o.from], ix[o.to], o.route); cx = r.label.x; cy = r.label.y; } else { cx = o.x + o.w / 2; cy = o.y + o.h / 2; }
    const r = svg.getBoundingClientRect(); edit.hidden = false; edit.style.left = Math.max(8, r.left + view.x + cx * view.k - 90) + 'px'; edit.style.top = (r.top + view.y + cy * view.k - 16) + 'px'; edit.style.width = '180px'; edit.value = o.text || ''; edit.focus(); edit.select();
    const done = (ok) => { edit.removeEventListener('keydown', kd); edit.removeEventListener('blur', bl); edit.hidden = true; if (ok) { o.text = edit.value; commit(); } draw(); }, kd = (e) => { if (e.key === 'Enter') done(true); else if (e.key === 'Escape') done(false); }, bl = () => done(true);
    edit.addEventListener('keydown', kd); edit.addEventListener('blur', bl);
  }
  // ---------- keys ----------
  document.addEventListener('keydown', (e) => {
    if (e.target.matches('input, textarea, select')) return; const mod = e.metaKey || e.ctrlKey;
    if (mod && e.key.toLowerCase() === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); } else if (mod && e.key.toLowerCase() === 'y') { e.preventDefault(); redo(); }
    else if ((e.key === 'Delete' || e.key === 'Backspace') && sel) { e.preventDefault(); delSel(); }
    else if (mod && e.key.toLowerCase() === 'd' && selKind === 'node') { e.preventDefault(); const n = idx()[sel], cp = E.node(Object.assign({}, n, { id: undefined, x: n.x + 30, y: n.y + 30 })); D.nodes.push(cp); sel = cp.id; commit(); draw(); }
    else if (selKind === 'node' && /^Arrow/.test(e.key)) { e.preventDefault(); const n = idx()[sel], s = e.shiftKey ? GRID : 5; if (e.key === 'ArrowLeft') n.x -= s; if (e.key === 'ArrowRight') n.x += s; if (e.key === 'ArrowUp') n.y -= s; if (e.key === 'ArrowDown') n.y += s; commit(); draw(); }
    else if (!mod) { const k = { v: 'select', h: 'pan', c: 'connect', b: 'box', r: 'round', d: 'diamond', o: 'ellipse', n: 'note', t: 'text' }[e.key.toLowerCase()]; if (k) setTool(k); }
  });
  // ---------- files ----------
  $('#undo').onclick = undo; $('#redo').onclick = redo; $('#name').addEventListener('input', persist);
  const dl = (name, data, type) => { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([data], { type })); a.download = name; document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 400); };
  const base = () => ($('#name').value.trim().replace(/[^\w\- ]+/g, '').replace(/\s+/g, '-') || 'diagram');
  $('#export').onclick = (ev) => { document.querySelectorAll('.pop').forEach((p) => p.remove()); const p = document.createElement('div'); p.className = 'pop'; const r = ev.currentTarget.getBoundingClientRect(); p.style.cssText = 'top:' + (r.bottom + 6) + 'px;right:12px'; [['SVG picture', () => dl(base() + '.svg', E.toSVG(D, exportTheme), 'image/svg+xml')], ['PNG picture', pngOut], ['Diagram file (.json)', () => dl(base() + '.lattice.json', JSON.stringify({ lattice: 1, name: $('#name').value, d: D }), 'application/json')], ['Text version', () => { const ix = idx(); dl(base() + '.txt', D.edges.map((e) => ix[e.from].text + (e.arrow ? ' -> ' : ' -- ') + ix[e.to].text + (e.text ? ': ' + e.text : '')).join('\n'), 'text/plain'); }]].forEach(([l, f]) => { const b = document.createElement('button'); b.textContent = l; b.onclick = () => { p.remove(); f(); }; p.append(b); }); document.body.append(p); setTimeout(() => document.addEventListener('click', () => p.remove(), { once: true }), 0); };
  function pngOut() { const s = E.toSVG(D, exportTheme), img = new Image(), vb = /viewBox="([^"]+)"/.exec(s)[1].split(' ').map(Number); img.onload = () => { const c = document.createElement('canvas'), k = 2; c.width = vb[2] * k; c.height = vb[3] * k; const g = c.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, c.width, c.height); g.drawImage(img, 0, 0, c.width, c.height); c.toBlob((b) => dl(base() + '.png', b, 'image/png')); }; img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(s.replace('<svg ', '<svg width="' + vb[2] + '" height="' + vb[3] + '" ')); }
  $('#import').onclick = () => { const i = document.createElement('input'); i.type = 'file'; i.accept = '.json,.txt'; i.onchange = () => { const f = i.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { try { const t = String(r.result); if (t.trim()[0] === '{') { const j = JSON.parse(t); if (!j.d || !Array.isArray(j.d.nodes)) throw new Error('not a Lattice file'); D = j.d; $('#name').value = j.name || ''; } else D = E.fromText(t); sel = null; commit(); draw(); fit(); toast('Imported ' + f.name); } catch (e) { toast('Could not read that: ' + e.message); } }; r.readAsText(f); }; i.click(); };
  $('#newd').onclick = () => { if (!confirm('Start a new diagram? Export the current one first if you want to keep it.')) return; D = { nodes: [], edges: [] }; sel = null; $('#name').value = ''; commit(); draw(); };
  $('#themebtn').onclick = (ev) => { document.querySelectorAll('.pop').forEach((p) => p.remove()); const p = document.createElement('div'); p.className = 'pop'; const r = ev.currentTarget.getBoundingClientRect(); p.style.cssText = 'top:' + (r.bottom + 6) + 'px;right:12px'; window.AppTheme.list.forEach((x) => { const b = document.createElement('button'); b.textContent = x.n; b.onclick = () => { window.AppTheme.set(x.id); p.remove(); setTimeout(draw, 50); }; p.append(b); }); document.body.append(p); setTimeout(() => document.addEventListener('click', () => p.remove(), { once: true }), 0); };
  addEventListener('resize', draw);
  draw(); setTimeout(fit, 50);
  window.LatticeApp = { get: () => D, draw, fit };
})();
