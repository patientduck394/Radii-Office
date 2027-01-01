/* Palette: a design studio in the browser. Pages of text, shapes and pictures that you place, resize, rotate and style, with templates, gradients, layers and downloads.
   Data model: doc = { name, pages: [{ id, w, h, bg, els: [ {id, type: 'text'|'shape'|'image', x, y, w, h, rot, opacity, ...} ] }], cur }. Pictures live in IMG (id -> data URL) so history stays small. */
(function () {
  'use strict';
  var PL = window.PL, $ = function (id) { return document.getElementById(id); };
  var ICON = {
    kd: '<path d="M8 8l-4 4 4 4M16 8l4 4-4 4M13.5 6l-3 12"/>',
    cutout: '<circle cx="6" cy="6" r="2.6"/><circle cx="6" cy="18" r="2.6"/><path d="M8 7.5L20 18M8 16.5L20 6"/>', restore: '<path d="M4 12a8 8 0 1 0 3-6.2M4 4v4h4"/>',
    undo: '<path d="M9 7H4v5"/><path d="M4 12a8 8 0 1 1 3 6"/>', redo: '<path d="M15 7h5v5"/><path d="M20 12a8 8 0 1 0-3 6"/>', size: '<rect x="4" y="4" width="16" height="16" rx="4"/><path d="M9 15l6-6M10 9h5v5"/>', open: '<path d="M4 8a2 2 0 0 1 2-2h4l2 2h6a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z"/>', download: '<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>',
    templates: '<rect x="4" y="4" width="7" height="9" rx="2"/><rect x="13" y="4" width="7" height="5" rx="2"/><rect x="13" y="11" width="7" height="9" rx="2"/><rect x="4" y="15" width="7" height="5" rx="2"/>', elements: '<circle cx="8.5" cy="9" r="4"/><rect x="12" y="12" width="8" height="8" rx="2"/><path d="M4 20l4-6 4 6z"/>', text: '<path d="M5 6V4h14v2M12 4v16M9 20h6"/>', upload: '<path d="M12 16V5M7 9l5-5 5 5M5 20h14"/>', bg: '<path d="M12 3c5 0 9 3.6 9 8 0 3-2.4 4-4.5 4-1.3 0-2 .8-2 1.8 0 1.6-1 3.2-3 3.2-4.5 0-8-3.6-8-8.5S7 3 12 3z"/><circle cx="8" cy="11" r="1"/><circle cx="12" cy="8" r="1"/><circle cx="16" cy="11" r="1"/>', layers: '<path d="M12 4l9 5-9 5-9-5z"/><path d="M3 14l9 5 9-5"/>',
    plus: '<path d="M12 5v14M5 12h14"/>', trash: '<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>', copy: '<rect x="9" y="9" width="11" height="11" rx="3"/><path d="M5 15V7a3 3 0 0 1 3-3h8"/>', lock: '<rect x="5" y="11" width="14" height="9" rx="3"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>', unlock: '<rect x="5" y="11" width="14" height="9" rx="3"/><path d="M8 11V8a4 4 0 0 1 7.5-1.5"/>', eye: '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="2.8"/>', eyeoff: '<path d="M4 4l16 16M9.5 6a9 9 0 0 1 2.5-.5c6 0 9.5 6.5 9.5 6.5a16 16 0 0 1-3 3.7M6.3 8A16 16 0 0 0 2.5 12S6 18.5 12 18.5a8 8 0 0 0 3-.6"/>',
    bold: '<path d="M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7a3.5 3.5 0 0 1 0 7H7z"/>', italic: '<path d="M10 5h8M6 19h8M14 5l-4 14"/>', underline: '<path d="M7 5v6a5 5 0 0 0 10 0V5M5 20h14"/>', alignL: '<path d="M4 6h16M4 10h10M4 14h16M4 18h10"/>', alignC: '<path d="M4 6h16M7 10h10M4 14h16M7 18h10"/>', alignR: '<path d="M4 6h16M10 10h10M4 14h16M10 18h10"/>', caps: '<path d="M4 18l5-12 5 12M5.8 14h6.4M15 18l3-7 3 7M16 16h4"/>',
    front: '<rect x="4" y="9" width="11" height="11" rx="3"/><path d="M9 5h9a2 2 0 0 1 2 2v9"/>', back: '<rect x="9" y="4" width="11" height="11" rx="3"/><path d="M15 20H6a2 2 0 0 1-2-2V9"/>', up: '<path d="M12 19V6M6 11l6-6 6 6"/>', down: '<path d="M12 5v13M6 13l6 6 6-6"/>', flipH: '<path d="M12 4v16M8 7 3 17h5zM16 7l5 10h-5z"/>', flipV: '<path d="M4 12h16M7 8l10-5v5zM7 16l10 5v-5z"/>',
    zoomIn: '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5M11 8.5v5M8.5 11h5"/>', zoomOut: '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5M8.5 11h5"/>', close: '<path d="M6 6l12 12M18 6 6 18"/>', shadow: '<rect x="5" y="5" width="11" height="11" rx="3"/><path d="M9 19h9a2 2 0 0 0 2-2V8"/>', sliders: '<path d="M5 8h9M18 8h1M5 16h1M10 16h9"/><circle cx="16" cy="8" r="2"/><circle cx="8" cy="16" r="2"/>', align: '<path d="M4 4v16M8 7h12M8 13h7"/>', pos: '<path d="M12 3v18M3 12h18M9 6l3-3 3 3M9 18l3 3 3-3M6 9l-3 3 3 3M18 9l3 3-3 3"/>', opacity: '<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z"/>', stroke: '<rect x="5" y="5" width="14" height="14" rx="4" stroke-dasharray="3 3"/>', gradient: '<rect x="3.5" y="3.5" width="17" height="17" rx="4.5"/><g fill="currentColor" stroke="none"><circle cx="8" cy="8" r=".7"/><circle cx="12" cy="8" r="1"/><circle cx="16" cy="8" r="1.3"/><circle cx="8" cy="12" r="1"/><circle cx="12" cy="12" r="1.35"/><circle cx="16" cy="12" r="1.7"/><circle cx="8" cy="16" r="1.3"/><circle cx="12" cy="16" r="1.7"/><circle cx="16" cy="16" r="2.1"/></g>', gradpattern: '<rect x="3.5" y="3.5" width="17" height="17" rx="4.5"/><path d="M3.5 15.5l12-12M8.5 20.5l12-12M13 20.5l7.500-7.500" opacity=".7"/>', gradradial: '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="5.4" opacity=".6"/><circle cx="12" cy="12" r="2.2" fill="currentColor" stroke="none"/>', gradlinear: '<rect x="3.5" y="3.5" width="17" height="17" rx="4.5"/><path d="M8 20l9-16M12.5 20l6.5-12" opacity=".55"/><path d="M5 14.5l5-9" opacity=".3"/>', radius: '<path d="M5 19V9a4 4 0 0 1 4-4h10"/>'
  };
  // Vadivam icons where the set has one, Pally's own small drawings for the rest
  var VMAP = { check: 'check', nofill: 'ban', present: 'presentation', camera: 'camera', heart: 'heart', image: 'image', spline: 'spline', magnet: 'magnet', pointer: 'pointer', users: 'users', home: 'house', search: 'search', fontA: 'type', undo: 'undo', redo: 'redo', open: 'folder', download: 'download', templates: 'layout-grid', elements: 'shapes', text: 'type', upload: 'upload', bg: 'palette', layers: 'layers', plus: 'plus', trash: 'trash', copy: 'copy', lock: 'lock', unlock: 'lock-open', eye: 'eye', cutout: 'scissors', restore: 'undo', size: 'expand', shadow: 'droplets', opacity: 'droplet', sliders: 'settings', radius: 'square', close: 'x', kd: 'code', italic: 'italic', underline: 'underline', bold: 'bold', pos: 'move', stroke: 'pen', up: 'arrow-up', down: 'arrow-down', fx: 'sparkles', group: 'boxes', ungroup: 'ungroup', pickColor: 'pipette', play: 'play' };
  ICON.fx = ICON.fx || '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 16v4M17 18h4"/>'; ICON.group = ICON.group || '<rect x="4" y="4" width="9" height="9" rx="2"/><rect x="11" y="11" width="9" height="9" rx="2"/>'; ICON.ungroup = ICON.ungroup || '<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>';
  var ico = function (n) { var v = window.PHV_ALL && VMAP[n] && window.PHV_ALL[VMAP[n]]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (v ? 1.6 : 1.7) + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (v || ICON[n] || '') + '</svg>'; };
  var hydrate = function (root) { [].forEach.call((root || document).querySelectorAll('[data-i]'), function (e) { if (!e.firstChild || e.dataset.done !== '1') { e.insertAdjacentHTML('afterbegin', ico(e.dataset.i)); e.dataset.done = '1'; } }); };
  var el = function (t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
  var rad = function (d) { return d * Math.PI / 180; };
  var toast = function (t) { var d = el('div', 'toast', esc(t)); document.body.appendChild(d); setTimeout(function () { d.remove(); }, 2300); };

  // ---------- state ----------
  var doc = { name: 'Untitled design', pages: [PL.page(1080, 1080)], cur: 0 }, IMG = {}, uploads = [];
  var sel = [], Z = 1, PAD = 2400, clip = [], tool = 'elements', hist = [], hpos = -1;
  var pg = function () { return doc.pages[doc.cur]; };
  var E = function (id) { return pg().els.filter(function (e) { return e.id === id; })[0]; };
  var selEls = function () { return sel.map(E).filter(Boolean); };
  var imgSrc = function (e) { return IMG[e.img]; };

  // ---------- history and saving ----------
  var snap = function () { return JSON.stringify({ name: doc.name, pages: doc.pages, cur: doc.cur }); };
  function commit() { var s = snap(); if (hist[hpos] === s) return; hist = hist.slice(0, hpos + 1); hist.push(s); if (hist.length > 120) hist.shift(); hpos = hist.length - 1; changed(); }
  function restore(s) { var o = JSON.parse(s); doc.name = o.name; doc.pages = o.pages; doc.cur = clamp(o.cur, 0, o.pages.length - 1); sel = sel.filter(function (id) { return !!E(id); }); $('title').value = doc.name; renderAll(); changed(true); }
  function undo() { if (hpos > 0) { hpos--; restore(hist[hpos]); } } function redo() { if (hpos < hist.length - 1) { hpos++; restore(hist[hpos]); } }
  var saveT = 0, thumbT = 0;
  function changed(quiet) { $('undo').disabled = hpos <= 0; $('redo').disabled = hpos >= hist.length - 1; clearTimeout(saveT); saveT = setTimeout(save, 600); clearTimeout(thumbT); thumbT = setTimeout(drawPages, 350); }
  function idb() { return new Promise(function (ok, no) { var r = indexedDB.open('palette', 1); r.onupgradeneeded = function () { r.result.createObjectStore('kv'); }; r.onsuccess = function () { ok(r.result); }; r.onerror = function () { no(r.error); }; }); }
  var curId = PL.uid(), designs = [], thumbT2 = 0;
  /* tells the live sharing part that another design is now open (each design has its own links, and a live room belongs to ONE design) */
  function designOpened() { try { window.dispatchEvent(new CustomEvent('pally-design', { detail: { id: curId } })); } catch (e) { /* fine */ } }
  async function kvPut(k, v) { var d = await idb(); return new Promise(function (ok) { var t = d.transaction('kv', 'readwrite'); t.objectStore('kv').put(v, k); t.oncomplete = ok; t.onerror = ok; }); }
  async function kvGet(k) { var d = await idb(); return new Promise(function (ok) { var q = d.transaction('kv').objectStore('kv').get(k); q.onsuccess = function () { ok(q.result || null); }; q.onerror = function () { ok(null); }; }); }
  async function kvDel(k) { var d = await idb(); return new Promise(function (ok) { var t = d.transaction('kv', 'readwrite'); t.objectStore('kv').delete(k); t.oncomplete = ok; t.onerror = ok; }); }
  function entry() { var e = designs.filter(function (x) { return x.id === curId; })[0]; if (!e) { e = { id: curId }; designs.unshift(e); } return e; }
  async function save() {
    try {
      var p = doc.pages[0], e = entry(); e.name = doc.name || 'Untitled design'; e.w = p.w; e.h = p.h; e.wb = !!p.wb; e.sl = !!p.sl; e.updated = Date.now(); e.pages = doc.pages.length;
      await kvPut('d:' + curId, JSON.stringify({ doc: doc, IMG: IMG, uploads: uploads, fonts: RadiiFonts.used(fontNames()) }));
      await kvPut('designs', JSON.stringify(designs));
      clearTimeout(thumbT2); thumbT2 = setTimeout(makeThumb, 1200);
    } catch (e) { }
  }
  function fontNames() { var o = []; doc.pages.forEach(function (p) { p.els.forEach(function (e) { if (e.type === 'text' && e.font) o.push(e.font); }); }); return o; }
  /* a whiteboard has no edges: pictures, thumbnails and PDFs use a page cropped around what is on it */
  function wbCrop(p) {
    if (!p.wb) return p; var els = p.els.filter(function (e) { return e.type !== 'adjust' && !e.hidden; }), x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9, m = 80;
    els.forEach(function (e) { x1 = Math.min(x1, e.x); y1 = Math.min(y1, e.y); x2 = Math.max(x2, e.x + e.w); y2 = Math.max(y2, e.y + e.h); });
    if (!els.length) { x1 = 0; y1 = 0; x2 = 1200; y2 = 800; m = 0; }
    var bx = Math.floor(x1 - m), by = Math.floor(y1 - m), bw = Math.ceil(x2 - x1 + m * 2), bh = Math.ceil(y2 - y1 + m * 2), b = p.bg || { t: 'solid', c: '#1d1d22' };
    return Object.assign({}, p, { wb: false, w: bw, h: bh, bg: b.t === 'grad' ? { t: 'solid', c: b.c1 || '#1d1d22' } : b, els: p.els.map(function (e) { return Object.assign({}, e, { x: e.x - bx, y: e.y - by }); }) });
  }
  function wbColor() { var b = pg().bg || {}; return b.t === 'grad' ? (b.c1 || '#1d1d22') : (b.c || '#1d1d22'); }
  async function makeThumb() { try { var p = wbCrop(doc.pages[0]), k = 360 / Math.max(p.w, p.h), cv = await PL.renderPage(p, k, imgSrc), c2 = document.createElement('canvas'); c2.width = cv.width; c2.height = cv.height; var x = c2.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, c2.width, c2.height); x.drawImage(cv, 0, 0); entry().thumb = c2.toDataURL('image/jpeg', 0.72); await kvPut('designs', JSON.stringify(designs)); } catch (e) { } }
  async function loadDesigns() {
    var raw = await kvGet('designs'); designs = raw ? JSON.parse(raw) : [];
    if (!designs.length) { var old = await kvGet('doc'); if (old) { var o = JSON.parse(old); if (o && o.doc && o.doc.pages) { var id = PL.uid(); await kvPut('d:' + id, old); designs = [{ id: id, name: o.doc.name || 'Untitled design', w: o.doc.pages[0].w, h: o.doc.pages[0].h, updated: Date.now(), pages: o.doc.pages.length }]; await kvPut('designs', JSON.stringify(designs)); } } }
    return designs;
  }
  async function openDesign(id) {
    var raw = await kvGet('d:' + id); if (!raw) { toast('That design could not be found.'); return; }
    var o = JSON.parse(raw); if (o.fonts) await RadiiFonts.adopt(o.fonts);
    curId = id; designOpened(); doc = o.doc; IMG = o.IMG || {}; uploads = o.uploads || []; Object.keys(IMG).forEach(function (k) { PL.loadImg(k, IMG[k]); }); sel = []; hist = [snap()]; hpos = 0; $('title').value = doc.name || ''; renderAll(); fit(); changedQuiet();
  }
  function changedQuiet() { $('undo').disabled = true; $('redo').disabled = true; }
  async function deleteDesign(id) { designs = designs.filter(function (x) { return x.id !== id; }); await kvDel('d:' + id); await kvPut('designs', JSON.stringify(designs)); }
  async function load() { try { var d = await idb(); return await new Promise(function (ok) { var q = d.transaction('kv').objectStore('kv').get('doc'); q.onsuccess = function () { ok(q.result ? JSON.parse(q.result) : null); }; q.onerror = function () { ok(null); }; }); } catch (e) { return null; } }

  // ---------- drawing the page ----------
  var nodes = {};
  function elStyle(e) { var s = 'left:' + e.x + 'px;top:' + e.y + 'px;width:' + e.w + 'px;' + (e.type === 'text' ? 'min-height:' + e.size * (e.lh || 1.2) + 'px;' : 'height:' + e.h + 'px;') + 'transform:rotate(' + (e.rot || 0) + 'deg)' + (e.flipX || e.flipY ? ' scale(' + (e.flipX ? -1 : 1) + ',' + (e.flipY ? -1 : 1) + ')' : '') + ';opacity:' + (e.opacity == null ? 1 : e.opacity) + ';'; var fl = []; if (e.shadow) fl.push('drop-shadow(' + e.shadow.x + 'px ' + e.shadow.y + 'px ' + e.shadow.b + 'px ' + e.shadow.c + ')'); if (PL.fxFilters) fl = fl.concat(PL.fxFilters(e)); if (fl.length) s += 'filter:' + fl.join(' ') + ';'; if (e.blend && e.blend !== 'normal') s += 'mix-blend-mode:' + e.blend + ';'; if (e.hidden) s += 'display:none;'; if ((PL.eraseHidden && PL.eraseHidden(e)) || (PL.clipHidden && PL.clipHidden(pg(), e))) s += 'opacity:.2;'; if (PL.eraseCss && e.type !== 'adjust') s += PL.eraseCss(pg(), e); return s; }
  function paintEl(n, e) {
    if (e.type === 'adjust' && PL.adjPaint) { PL.adjPaint(n, e); return n; }
    n.style.cssText = elStyle(e); n.className = 'el ' + (e.type === 'text' ? 'txt ' : '') + (e.locked ? 'locked' : ''); n.dataset.id = e.id;
    if (e.type === 'text') {
      n.textContent = e.text; if (e.kd && window.KDText) { n.classList.add('kd'); KDText.ready().then(function () { if (n.isConnected && !n.classList.contains('edit')) { n.innerHTML = KDText.html(e.text); measure(); drawSel(); } }, function () { }); } var f = 'font:' + PL.fontCss(e).replace(/^(italic )?(700 |400 )/, function (m) { return m; }) + ';';
      n.style.cssText += 'font-family:' + PL.fontStack(e.font) + ';font-size:' + e.size + 'px;font-weight:' + (e.bold ? 700 : 400) + ';font-style:' + (e.italic ? 'italic' : 'normal') + ';text-decoration:' + (e.underline ? 'underline' : 'none') + ';text-align:' + e.align + ';letter-spacing:' + (e.ls || 0) + 'px;line-height:' + (e.lh || 1.2) + ';text-transform:' + (e.upper ? 'uppercase' : 'none') + ';' + (e.color && typeof e.color === 'object' ? 'background:' + PL.cssGrad(e.color, e.w, e.h) + ';-webkit-background-clip:text;background-clip:text;color:transparent;-webkit-text-fill-color:transparent;' : 'color:' + e.color + ';') + '';
    } else if (e.type === 'shape') {
      var gid = 'g' + e.id, def = '', fill = e.fill ? 'none' : 'none';
      if (e.fill && typeof e.fill === 'object') { def = PL.svgGradDef(gid, e.fill, e.w, e.h); fill = 'url(#' + gid + ')'; } else if (e.fill) fill = e.fill;
      var eo = PL.evenOdd(e) ? ' fill-rule="evenodd"' : '', sd = PL.shapeD(e), out = '';
      var strokePaint = e.stroke; if (e.stroke && typeof e.stroke === 'object') { var sid = 's' + e.id; def += PL.svgGradDef(sid, e.stroke, e.w, e.h); strokePaint = 'url(#' + sid + ')'; }
      // the outline sits around the shape (outside the edge), and the fill is in front of it
      if (e.open || PL.lineMode(e)) { out = (!e.open && e.fill ? '<path d="' + sd + '" fill="' + fill + '"' + eo + '/>' : '') + (e.sw > 0 && e.stroke ? '<path d="' + sd + '" fill="none" stroke="' + strokePaint + '" stroke-width="' + e.sw + '" stroke-linecap="round" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).join(' ') + '"' + (e.dash === 'dashed' ? ' style="stroke-linecap:butt"' : '') : '') + '/>' : ''); fill = 'none'; } else
      if (e.sw > 0 && e.stroke && !e.fill) { /* no fill: the outline is just a line on the edge, with no mask */ out = '<path d="' + sd + '" fill="none" stroke="' + strokePaint + '" stroke-width="' + e.sw + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).join(' ') + '"' + (e.dash === 'dotted' ? ' stroke-linecap="round"' : '') : '') + '/>'; } else
      if (e.sw > 0 && e.stroke && !PL.strokeOver(e)) { var S = Math.ceil(e.sw * 2) + 4, mid = 'm' + e.id; out = '<mask id="' + mid + '" maskUnits="userSpaceOnUse" x="' + -S + '" y="' + -S + '" width="' + (e.w + 2 * S) + '" height="' + (e.h + 2 * S) + '"><rect x="' + -S + '" y="' + -S + '" width="' + (e.w + 2 * S) + '" height="' + (e.h + 2 * S) + '" fill="#fff"/><path d="' + sd + '" fill="#000"' + eo + '/></mask><path d="' + sd + '" fill="none" stroke="' + strokePaint + '" stroke-width="' + e.sw * 2 + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).join(' ') + '"' + (e.dash === 'dotted' ? ' stroke-linecap="round"' : '') : '') + ' mask="url(#' + mid + ')"/>'; }
      n.innerHTML = '<svg width="' + e.w + '" height="' + e.h + '" viewBox="0 0 ' + e.w + ' ' + e.h + '" style="overflow:visible">' + def + out + '<path d="' + sd + '" fill="' + fill + '"' + eo + '/>' + (PL.strokeOver(e) ? '<path d="' + sd + '" fill="none" stroke="' + strokePaint + '" stroke-width="' + e.sw * 2 + '" stroke-linejoin="round"' + (e.dash ? ' stroke-dasharray="' + PL.dashArr(e).join(' ') + '"' : '') + '/>' : '') + '</svg>';
    } else if (e.type === 'image' && e.slice) {
      var Sc = e.slice, bw = [Sc.t * Sc.k, Sc.r * Sc.k, Sc.b * Sc.k, Sc.l * Sc.k], tot = [bw[1] + bw[3], bw[0] + bw[2]];
      if (tot[0] > e.w) { var g1 = e.w / tot[0]; bw[1] *= g1; bw[3] *= g1; } if (tot[1] > e.h) { var g2 = e.h / tot[1]; bw[0] *= g2; bw[2] *= g2; }
      n.innerHTML = '<div style="width:100%;height:100%;box-sizing:border-box;border-style:solid;border-width:' + bw.map(function (v) { return v.toFixed(2) + 'px'; }).join(' ') + ';border-image:url(' + (e.src || '') + ') ' + [Sc.t, Sc.r, Sc.b, Sc.l].map(function (v) { return Math.round(v * (Sc.px || 1)); }).join(' ') + ' fill / ' + bw.map(function (v) { return v.toFixed(2) + 'px'; }).join(' ') + ' stretch"></div>';
    } else if (e.type === 'image') {
      n.innerHTML = '<img alt="" draggable="false" src="' + (e.src || IMG[e.img] || '') + '" style="' + (e.filter ? 'filter:' + PL.filterCss(e.filter) + ';' : '') + 'border-radius:' + (e.radius || 0) + 'px">';
    }
    if (e.type === 'chip' && PL.chipDom) { PL.chipDom(n, e, paintEl); return n; }
    if (e.type === 'text' && e.fx && PL.fxMigrate) PL.fxMigrate(e);
    if (e.type === 'text' && !e.kd && PL.hasFxs && PL.hasFxs(e) && !n.classList.contains('edit')) {
      /* the words stay in the page (so they keep their size and can be edited) but are hidden; a canvas on top shows them with their effects */
      n.style.color = 'transparent'; n.style.webkitTextFillColor = 'transparent'; n.style.background = 'none'; n.style.webkitBackgroundClip = 'border-box'; n.style.backgroundClip = 'border-box';
      var tc = PL.fxCanvas(Object.assign({}, e, { h: Math.max(e.h || 0, n.offsetHeight || 0) }), {}); tc.className = 'fxov'; n.appendChild(tc);
    }
    if (e.type === 'text' && e.kd && PL.warpOn && PL.warpOn(e) && window.KDText && !n.classList.contains('edit')) {
      /* Keydown text is made of web page parts, so a warped copy is drawn from its picture and the real words stay hidden underneath */
      n.classList.add('warped'); var kt = String(e.upper ? String(e.text).toUpperCase() : e.text), ev = e;
      KDText.ready().then(function () { return KDText.raster(kt, { w: ev.w, size: ev.size, color: ev.color, font: PL.fontStack(ev.font), bold: ev.bold, italic: ev.italic, align: ev.align, lh: ev.lh || 1.2, scale: 2 }); }).then(function (r) {
        if (!n.isConnected || n.classList.contains('edit')) return; var m = {}; m[ev.id] = r; var old = n.querySelector('.fxov'); if (old) old.remove();
        var kc = PL.fxCanvas(Object.assign({}, ev, { h: Math.max(ev.h || 0, r.h || 0) }), m); kc.className = 'fxov'; n.appendChild(kc);
      }).catch(function () { });
    }
    if (e.type !== 'text' && PL.hasFxs && PL.hasFxs(e)) {
      var imgs = {}, ci = PL.imgCache && e.type === 'image' && PL.imgCache[e.img]; if (ci && ci.im && ci.im.complete) imgs[e.id] = ci.im;
      if (e.type === 'shape' || imgs[e.id]) { n.innerHTML = ''; n.appendChild(PL.fxCanvas(e, imgs)); }
    }
    if (PL.bgDom && PL.bgOn && PL.bgOn(e)) PL.bgDom(n, e);
    return n;
  }
  function drawPage() {
    var p = pg(), box = $('els'); box.textContent = ''; nodes = {};
    var b = p.bg || { t: 'solid', c: '#fff' }; $('page').style.background = b.t === 'grad' ? PL.cssGrad(b, p.w, p.h) : b.c;
    document.body.classList.toggle('wb', !!p.wb); document.body.classList.toggle('sl', !!p.sl);
    var wkEl = $('work'); if (p.wb) { wkEl.style.backgroundColor = b.t === 'grad' ? (b.c1 || '#1d1d22') : b.c; $('page').style.background = 'transparent'; } else wkEl.style.backgroundColor = '';
    p.els.forEach(function (e) { var n = paintEl(el('div'), e); box.appendChild(n); nodes[e.id] = n; });
    if (PL.adjDom && p.els.some(function (e) { return e.type === 'adjust'; })) PL.adjDom(p, box, nodes); else if (PL.isoDom) PL.isoDom(p, box, nodes);
    measure(); layoutPage();
  }
  function measure() { var p = pg(); p.els.forEach(function (e) { if (e.type === 'text' && nodes[e.id]) { var h = nodes[e.id].offsetHeight; if (h && Math.abs(h - e.h) > 0.5) e.h = h; } }); }
  function layoutPage() {
    var p = pg(), pageEl = $('page'); pageEl.style.width = p.w + 'px'; pageEl.style.height = p.h + 'px'; pageEl.style.transform = 'translate(' + PAD + 'px,' + PAD + 'px) scale(' + Z + ')'; pageEl.style.left = '0'; pageEl.style.top = '0';
    var h = $('holder'); h.style.width = p.w * Z + PAD * 2 + 'px'; h.style.height = p.h * Z + PAD * 2 + 'px'; $('zoom').value = Math.round(Z * 100); $('zv').textContent = (Z < 0.1 ? +(Z * 100).toFixed(1) : Math.round(Z * 100)) + '%';
    var o = $('over'); o.style.cssText = 'left:' + PAD + 'px;top:' + PAD + 'px;width:' + p.w * Z + 'px;height:' + p.h * Z + 'px';
  }
  function setZoom(z) { var s = $('scroll'), p = pg(), cx = (s.scrollLeft + s.clientWidth / 2 - PAD) / Z, cy = (s.scrollTop + s.clientHeight / 2 - PAD) / Z; Z = clamp(z, 0.01, 4); layoutPage(); s.scrollLeft = cx * Z + PAD - s.clientWidth / 2; s.scrollTop = cy * Z + PAD - s.clientHeight / 2; drawSel(); }
  function wbFit() { var s = $('scroll'), p = pg(), els = p.els.filter(function (e) { return e.type !== 'adjust' && !e.hidden; }), x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; els.forEach(function (e) { x1 = Math.min(x1, e.x); y1 = Math.min(y1, e.y); x2 = Math.max(x2, e.x + e.w); y2 = Math.max(y2, e.y + e.h); }); if (!els.length) { x1 = p.w / 2 - 600; x2 = p.w / 2 + 600; y1 = p.h / 2 - 350; y2 = p.h / 2 + 350; Z = 1; } else Z = clamp(Math.min((s.clientWidth - 140) / Math.max(1, x2 - x1), (s.clientHeight - 140) / Math.max(1, y2 - y1)), 0.01, 1.5); layoutPage(); s.scrollLeft = PAD + (x1 + x2) / 2 * Z - s.clientWidth / 2; s.scrollTop = PAD + (y1 + y2) / 2 * Z - s.clientHeight / 2; drawSel(); }
  function fit() { var s = $('scroll'), p = pg(); if (p.wb) { wbFit(); return; } Z = clamp(Math.min((s.clientWidth - 90) / p.w, (s.clientHeight - 90) / p.h), 0.01, 2); layoutPage(); s.scrollLeft = Math.max(0, PAD - (s.clientWidth - p.w * Z) / 2); s.scrollTop = Math.max(0, PAD - (s.clientHeight - p.h * Z) / 2); drawSel(); }
  // ---------- selection box and handles ----------
  function bboxOf(list) { var x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; list.forEach(function (e) { var cx = e.x + e.w / 2, cy = e.y + e.h / 2, a = rad(e.rot || 0), cs = Math.abs(Math.cos(a)), sn = Math.abs(Math.sin(a)), hw = (e.w * cs + e.h * sn) / 2, hh = (e.w * sn + e.h * cs) / 2; x0 = Math.min(x0, cx - hw); y0 = Math.min(y0, cy - hh); x1 = Math.max(x1, cx + hw); y1 = Math.max(y1, cy + hh); }); return { x: x0, y: y0, w: x1 - x0, h: y1 - y0 }; }
  /* the four corner radii of a shape, whatever way they are stored */
  function radiiOf(e) { if (Array.isArray(e.radius)) return [0, 1, 2, 3].map(function (i) { return +e.radius[i] || 0; }); var v = e.radius == null ? (e.shape === 'round' || e.shape === 'squircle' ? Math.min(e.w, e.h) * 0.22 : 0) : e.radius; return [v, v, v, v]; }
  function startRadius(ev, k) {
    var e = selEls()[0]; if (!e) return; var m = Math.min(e.w, e.h) / 2 / (e.shape === 'squircle' ? 1.52866483 : 1), a = rad(e.rot || 0), c = Math.cos(a), s = Math.sin(a), cx = e.x + e.w / 2, cy = e.y + e.h / 2, fx = e.flipX ? -1 : 1, fy = e.flipY ? -1 : 1, base = radiiOf(e);
    drag(function (mv) {
      var p = pt(mv), dx = p.x - cx, dy = p.y - cy, lx = (dx * c + dy * s) * fx + e.w / 2, ly = (-dx * s + dy * c) * fy + e.h / 2, ix = (k === 0 || k === 3) ? lx : e.w - lx, iy = k < 2 ? ly : e.h - ly, r = Math.round(Math.max(0, Math.min(m, (ix + iy) / 2)) * 10) / 10;
      if (mv.ctrlKey || mv.metaKey) { var arr = Array.isArray(e.radius) ? e.radius.slice() : base.slice(); arr[k] = r; e.radius = arr; } else e.radius = r;
      drawPage(); drawSel(); if (typeof drawBar === 'function') drawBar();
    }, function () { commit(); });
  }
  function drawSel() {
    var o = $('over'); [].slice.call(o.querySelectorAll('.sel,.hov,.marq,.gedit')).forEach(function (n) { n.remove(); });
    var list = selEls().filter(function (e) { return !e.hidden; }); if (!list.length) return;
    var s = el('div', 'sel'), single = list.length === 1, e0 = list[0];
    if (single) { s.style.cssText = 'left:' + e0.x * Z + 'px;top:' + e0.y * Z + 'px;width:' + e0.w * Z + 'px;height:' + e0.h * Z + 'px;transform:rotate(' + (e0.rot || 0) + 'deg)'; }
    else { var b = bboxOf(list); s.classList.add('multi'); s.style.cssText = 'left:' + b.x * Z + 'px;top:' + b.y * Z + 'px;width:' + b.w * Z + 'px;height:' + b.h * Z + 'px'; }
    if (single && !e0.locked) {
      var H = { nw: [0, 0], n: [50, 0], ne: [100, 0], e: [100, 50], se: [100, 100], s: [50, 100], sw: [0, 100], w: [0, 50] };
      Object.keys(H).forEach(function (k) { if (e0.type === 'text' && (k === 'n' || k === 's')) return; var h = el('div', 'h'); h.dataset.h = k; h.style.left = H[k][0] + '%'; h.style.top = H[k][1] + '%'; h.style.cursor = (k.length === 2 ? (k === 'nw' || k === 'se' ? 'nwse' : 'nesw') : (k === 'n' || k === 's' ? 'ns' : 'ew')) + '-resize'; s.appendChild(h); });
      s.appendChild(el('div', 'stem')); var r = el('div', 'h rot', ico('redo')); r.dataset.h = 'rot'; r.style.left = '50%'; r.style.top = '-22px'; r.style.background = '#fff'; r.style.color = '#7c5cff'; s.appendChild(r);
      s.appendChild(el('div', 'tag', Math.round(e0.w) + ' x ' + Math.round(e0.h)));
      /* round dots in the corners: drag to round all four, hold Ctrl (or Cmd) to round only the one you grab */
      if (/^(rect|round|squircle)$/.test(e0.shape) && !e0.open) { var rs0 = radiiOf(e0); for (var ck = 0; ck < 4; ck++) { var cd = el('div', 'cr'); cd.dataset.cr = ck; cd.title = 'Drag to round the corners. Hold Ctrl to round just this one.'; var rin = Math.max(rs0[ck], 12 / Z); cd.style.left = ((ck === 0 || ck === 3) ? rin : e0.w - rin) * Z + 'px'; cd.style.top = (ck < 2 ? rin : e0.h - rin) * Z + 'px'; s.appendChild(cd); } }
    }
    if (!single && list.some(function (x) { return !x.locked; })) {
      var HM = { nw: [0, 0], n: [50, 0], ne: [100, 0], e: [100, 50], se: [100, 100], s: [50, 100], sw: [0, 100], w: [0, 50] };
      Object.keys(HM).forEach(function (k) { var h = el('div', 'h'); h.dataset.h = k; h.style.left = HM[k][0] + '%'; h.style.top = HM[k][1] + '%'; h.style.cursor = (k.length === 2 ? (k === 'nw' || k === 'se' ? 'nwse' : 'nesw') : (k === 'n' || k === 's' ? 'ns' : 'ew')) + '-resize'; s.appendChild(h); });
      var bb = bboxOf(list); s.appendChild(el('div', 'tag', Math.round(bb.w) + ' x ' + Math.round(bb.h)));
    }
    o.appendChild(s); drawGradNodes();
  }
  // resizing several things at once (grouped ones too): the whole selection is scaled like one picture
  function startResizeMulti(ev, h, list) {
    list = list.filter(function (e) { return !e.locked && !e.hidden; }); if (!list.length) return;
    var b0 = bboxOf(list), p0 = pt(ev), corner = h.length === 2, snap = list.map(function (e) { return { e: e, x: e.x, y: e.y, w: e.w, h: e.h, size: e.size, cx: e.x + e.w / 2, cy: e.y + e.h / 2 }; });
    drag(function (m) {
      var p1 = pt(m), dx = p1.x - p0.x, dy = p1.y - p0.y, L = b0.x, R = b0.x + b0.w, T = b0.y, B = b0.y + b0.h, alt = m.altKey, prop = corner || m.shiftKey, bcx = b0.x + b0.w / 2, bcy = b0.y + b0.h / 2;
      if (h.indexOf('e') >= 0) { R += dx; if (alt) L -= dx; } if (h.indexOf('w') >= 0) { L += dx; if (alt) R -= dx; } if (h.indexOf('s') >= 0) { B += dy; if (alt) T -= dy; } if (h.indexOf('n') >= 0) { T += dy; if (alt) B -= dy; }
      if (R - L < 24) { if (alt) { L = bcx - 12; R = bcx + 12; } else if (h.indexOf('e') >= 0) R = L + 24; else L = R - 24; } if (B - T < 24) { if (alt) { T = bcy - 12; B = bcy + 12; } else if (h.indexOf('s') >= 0) B = T + 24; else T = B - 24; }
      if (prop) {
        var k = corner ? Math.max((R - L) / b0.w, (B - T) / b0.h) : (h === 'e' || h === 'w') ? (R - L) / b0.w : (B - T) / b0.h; if (!isFinite(k) || k <= 0) k = 0.05; var nw = b0.w * k, nh = b0.h * k;
        if (alt) { L = bcx - nw / 2; R = bcx + nw / 2; T = bcy - nh / 2; B = bcy + nh / 2; }
        else { if (h.indexOf('e') >= 0) R = L + nw; else if (h.indexOf('w') >= 0) L = R - nw; else { L = bcx - nw / 2; R = bcx + nw / 2; } if (h.indexOf('s') >= 0) B = T + nh; else if (h.indexOf('n') >= 0) T = B - nh; else { T = bcy - nh / 2; B = bcy + nh / 2; } }
      }
      var sx = (R - L) / b0.w, sy = (B - T) / b0.h;
      snap.forEach(function (s) {
        var e = s.e, ncx = L + (s.cx - b0.x) * sx, ncy = T + (s.cy - b0.y) * sy;
        e.w = Math.max(4, s.w * sx);
        if (e.type === 'text') { e.size = Math.max(6, +(s.size * (prop ? sx : 1)).toFixed(1)); e.x = ncx - e.w / 2; e.y = T + (s.y - b0.y) * sy; }
        else { e.h = Math.max(4, s.h * sy); e.x = ncx - e.w / 2; e.y = ncy - e.h / 2; }
        redrawOne(e);
      });
      measure(); drawSel();
    }, function () { commit(); drawBar(); });
  }
  // the pink snap lines: shown only while something is being dragged. They are wiped when the drag ends for any reason (a lost pointer, a key press, a redraw, or just time passing with no drag).
  var dragging = false, guideT = 0;
  function guidesShow(lines) { var g = $('guides'); g.textContent = ''; clearTimeout(guideT); lines.forEach(function (l) { if (l[0] === 'gx' || l[0] === 'gy') { gapMark(g, l); return; } var d = el('div', 'gl ' + l[0]); d.style[l[0] === 'v' ? 'left' : 'top'] = l[1] + 'px'; d.style[l[0] === 'v' ? 'width' : 'height'] = (1.5 / Z) + 'px'; g.appendChild(d); }); if (lines.length) guideT = setTimeout(function () { if (!dragging) guidesShow([]); }, 900); }
  // an equal-gap marker: a pink bar with a tick at each end and the size of the gap in the middle. l = ['gx', from, to, y] (a gap along x) or ['gy', from, to, x]
  function gapMark(g, l) {
    var hz = l[0] === 'gx', w = 1.5 / Z, tk = 9 / Z, a = Math.min(l[1], l[2]), len = Math.abs(l[2] - l[1]);
    var bar = el('div', 'gl gapbar'); bar.style.cssText = 'left:' + (hz ? a : l[3]) + 'px;top:' + (hz ? l[3] : a) + 'px;width:' + (hz ? len : w) + 'px;height:' + (hz ? w : len) + 'px;';
    [0, len].forEach(function (o) { var t = el('div', 'gl gaptick'); t.style.cssText = hz ? 'left:' + (a + o - w / 2) + 'px;top:' + (l[3] - tk / 2 + w / 2) + 'px;width:' + w + 'px;height:' + tk + 'px;' : 'left:' + (l[3] - tk / 2 + w / 2) + 'px;top:' + (a + o - w / 2) + 'px;width:' + tk + 'px;height:' + w + 'px;'; g.appendChild(t); });
    var lab = el('div', 'gaplab'); lab.textContent = String(Math.round(len)); lab.style.cssText = 'left:' + (hz ? a + len / 2 : l[3]) + 'px;top:' + (hz ? l[3] : a + len / 2) + 'px;font-size:' + (11 / Z) + 'px;padding:' + (1 / Z) + 'px ' + (5 / Z) + 'px;border-radius:' + (8 / Z) + 'px;';
    g.appendChild(bar); g.appendChild(lab);
  }
  // snapping to equal gaps: the box you drag lands so the space next to it is the same as a space already between two other shapes (or so the spaces on both sides of it match)
  function gapSnap(others, b, thr, hz) {
    var lo = hz ? 'x' : 'y', sz = hz ? 'w' : 'h', ol = hz ? 'y' : 'x', os = hz ? 'h' : 'w', m0 = b[lo], mo0 = b[ol], mo1 = b[ol] + b[os];
    var list = others.filter(function (o) { return o[ol] < mo1 && o[ol] + o[os] > mo0 && o[sz] > 0; }).map(function (o) { return { a: o[lo], z: o[lo] + o[sz], c: o[ol] + o[os] / 2 }; }).sort(function (p, q) { return p.a - q.a; });
    var best = null, mc = (mo0 + mo1) / 2, mid = function (p, q) { return (p + q) / 2; };
    function cand(pos, marks) { var d = pos - m0; if (Math.abs(d) < thr && (!best || Math.abs(d) < Math.abs(best.d))) best = { d: d, marks: marks }; }
    for (var i = 0; i + 1 < list.length; i++) {
      var A = list[i], B = list[i + 1], g = B.a - A.z, pc = mid(A.c, B.c); if (g < 1) continue;
      cand(B.z + g, [[A.z, B.a, pc], [B.z, B.z + g, mid(B.c, mc)]]);
      cand(A.a - g - b[sz], [[A.a - g, A.a, mid(A.c, mc)], [A.z, B.a, pc]]);
      if (g >= b[sz]) { var ps = A.z + (g - b[sz]) / 2; cand(ps, [[A.z, ps, mid(A.c, mc)], [ps + b[sz], B.a, mid(B.c, mc)]]); }
    }
    if (!best) return null;
    return { d: best.d, lines: best.marks.map(function (m) { return [hz ? 'gx' : 'gy', m[0], m[1], m[2]]; }) };
  }
  ['pointerup', 'pointercancel', 'blur', 'keydown', 'pointerdown'].forEach(function (t) { window.addEventListener(t, function () { if (t === 'pointerdown' || !dragging) guidesShow([]); else if (t === 'pointerup' || t === 'pointercancel' || t === 'blur') setTimeout(function () { dragging = false; guidesShow([]); }, 0); }, true); });

  // ---------- pointer work: move, resize, rotate, marquee ----------
  function pt(ev) { var r = $('page').getBoundingClientRect(); return { x: (ev.clientX - r.left) / Z, y: (ev.clientY - r.top) / Z }; }
  function drag(onMove, onEnd) { dragging = true; var mv = function (e) { onMove(e); }, up = function (e) { dragging = false; document.removeEventListener('pointermove', mv, true); document.removeEventListener('pointerup', up, true); document.removeEventListener('pointercancel', up, true); try { if (onEnd) onEnd(e); } finally { guidesShow([]); } }; document.addEventListener('pointermove', mv, true); document.addEventListener('pointerup', up, true); document.addEventListener('pointercancel', up, true); }
  /* the corner points of an element in page coordinates (path nodes for paths, box corners for everything else) */
  PL.vertsOf = function (e) {
    var r = (e.rot || 0) * Math.PI / 180, c = Math.cos(r), s = Math.sin(r), fx = e.flipX ? -1 : 1, fy = e.flipY ? -1 : 1, cx = e.x + e.w / 2, cy = e.y + e.h / 2;
    var L = e.type === 'shape' && e.pn && !e.subs ? e.pn.map(function (n) { return [n[0] * e.w - e.w / 2, n[1] * e.h - e.h / 2]; }) : [[-e.w / 2, -e.h / 2], [e.w / 2, -e.h / 2], [e.w / 2, e.h / 2], [-e.w / 2, e.h / 2]];
    return L.map(function (q) { var x = q[0] * fx, y = q[1] * fy; return [cx + x * c - y * s, cy + x * s + y * c]; });
  };
  function snapMove(list, dx, dy, start) {
    if (window.PallyNoSnap) return [dx, dy];
    /* corner to corner first: a point of what you drag lands exactly on a point of another shape, so two shapes meet with no gap */
    var pgx = pg(), thrP = 8 / Z, mineV = [], theirV = [];
    list.forEach(function (e) { PL.vertsOf(e).forEach(function (q) { mineV.push(q); }); });
    pgx.els.forEach(function (o) { if (sel.indexOf(o.id) >= 0 || o.hidden || o.type === 'adjust') return; PL.vertsOf(o).forEach(function (q) { theirV.push(q); }); });
    var bestP = null; mineV.forEach(function (m) { theirV.forEach(function (t) { var ex = t[0] - (m[0] + dx), ey = t[1] - (m[1] + dy), d = Math.hypot(ex, ey); if (d < thrP && (!bestP || d < bestP.d)) bestP = { d: d, ex: ex, ey: ey, t: t }; }); });
    if (bestP) { guidesShow([['v', bestP.t[0]], ['h', bestP.t[1]]]); return [dx + bestP.ex, dy + bestP.ey]; }
    var p = pg(), thr = 6 / Z, b = { x: start.x + dx, y: start.y + dy, w: start.w, h: start.h }, xs = [], ys = [], lines = [];
    xs.push(0, p.w / 2, p.w); ys.push(0, p.h / 2, p.h);
    p.els.forEach(function (o) { if (sel.indexOf(o.id) >= 0 || o.hidden) return; xs.push(o.x, o.x + o.w / 2, o.x + o.w); ys.push(o.y, o.y + o.h / 2, o.y + o.h); });
    var mine = [b.x, b.x + b.w / 2, b.x + b.w], mineY = [b.y, b.y + b.h / 2, b.y + b.h], bx = null, by = null;
    mine.forEach(function (m) { xs.forEach(function (t) { var d = t - m; if (Math.abs(d) < thr && (bx == null || Math.abs(d) < Math.abs(bx.d))) bx = { d: d, t: t }; }); });
    mineY.forEach(function (m) { ys.forEach(function (t) { var d = t - m; if (Math.abs(d) < thr && (by == null || Math.abs(d) < Math.abs(by.d))) by = { d: d, t: t }; }); });
    // each way, the nearest snap wins: an equal gap or an aligned edge (if both land in the same place, both guides show)
    var others = p.els.filter(function (o) { return sel.indexOf(o.id) < 0 && !o.hidden && o.type !== 'adjust'; });
    var gx = gapSnap(others, { x: start.x + dx, y: start.y + dy, w: start.w, h: start.h }, thr, true);
    if (gx && (!bx || Math.abs(gx.d) <= Math.abs(bx.d))) { if (bx && Math.abs(bx.d - gx.d) < 0.5) lines.push(['v', bx.t]); dx += gx.d; gx.lines.forEach(function (l) { lines.push(l); }); }
    else if (bx) { dx += bx.d; lines.push(['v', bx.t]); }
    var gy = gapSnap(others, { x: start.x + dx, y: start.y + dy, w: start.w, h: start.h }, thr, false);
    if (gy && (!by || Math.abs(gy.d) <= Math.abs(by.d))) { if (by && Math.abs(by.d - gy.d) < 0.5) lines.push(['h', by.t]); dy += gy.d; gy.lines.forEach(function (l) { lines.push(l); }); }
    else if (by) { dy += by.d; lines.push(['h', by.t]); }
    guidesShow(lines); return [dx, dy];
  }
  function startMove(ev, hit) {
    var list = selEls().filter(function (e) { return !e.locked && !e.lockPos; }); if (!list.length) return;
    var p0 = pt(ev), starts = list.map(function (e) { return [e.id, e.x, e.y]; }), b0 = bboxOf(list), moved = false;
    drag(function (m) { var p1 = pt(m), dx = p1.x - p0.x, dy = p1.y - p0.y; if (!moved && Math.abs(dx) + Math.abs(dy) < 3 / Z) return; moved = true; var s = m.altKey ? [dx, dy] : snapMove(list, dx, dy, b0); starts.forEach(function (st) { var e = E(st[0]); e.x = st[1] + s[0]; e.y = st[2] + s[1]; var n = nodes[e.id]; if (n) { n.style.left = e.x + 'px'; n.style.top = e.y + 'px'; } }); liveMasks(starts.map(function (st) { return st[0]; })); drawSel(); },
      function () { guidesShow([]); if (moved) commit(); });
  }
  function startResize(ev, h, e) {
    var s = { x: e.x, y: e.y, w: e.w, h: e.h, rot: e.rot || 0, size: e.size }, c0 = { x: s.x + s.w / 2, y: s.y + s.h / 2 }, a = rad(s.rot), ca = Math.cos(a), sa = Math.sin(a), p0 = pt(ev), corner = h.length === 2;
    drag(function (m) {
      var alt = m.altKey, ratio = (corner && e.type !== 'shape' && e.type !== 'chip') || m.shiftKey;
      var p1 = pt(m), dx = p1.x - p0.x, dy = p1.y - p0.y, lx = dx * ca + dy * sa, ly = -dx * sa + dy * ca, L = -s.w / 2, R = s.w / 2, T = -s.h / 2, B = s.h / 2;
      if (h.indexOf('e') >= 0) { R += lx; if (alt) L -= lx; } if (h.indexOf('w') >= 0) { L += lx; if (alt) R -= lx; } if (h.indexOf('s') >= 0) { B += ly; if (alt) T -= ly; } if (h.indexOf('n') >= 0) { T += ly; if (alt) B -= ly; }
      var mn = e.type === 'text' ? 24 : 12;
      if (R - L < mn) { if (alt) { L = -mn / 2; R = mn / 2; } else if (h.indexOf('e') >= 0) R = L + mn; else L = R - mn; }
      if (e.type !== 'text' && B - T < 12) { if (alt) { T = -6; B = 6; } else if (h.indexOf('s') >= 0) B = T + 12; else T = B - 12; }
      if (ratio && e.type !== 'text' || ratio && corner) {
        var k = corner ? Math.max((R - L) / s.w, (B - T) / s.h) : (h === 'e' || h === 'w') ? (R - L) / s.w : (B - T) / s.h; if (!isFinite(k) || k <= 0) k = 0.05; var nw = s.w * k, nh = s.h * k;
        if (alt) { L = -nw / 2; R = nw / 2; T = -nh / 2; B = nh / 2; }
        else { if (h.indexOf('e') >= 0) R = L + nw; else if (h.indexOf('w') >= 0) L = R - nw; else { L = -nw / 2; R = nw / 2; } if (h.indexOf('s') >= 0) B = T + nh; else if (h.indexOf('n') >= 0) T = B - nh; else { T = -nh / 2; B = nh / 2; } }
      }
      var nw2 = R - L, nh2 = B - T, cx = (L + R) / 2, cy = (T + B) / 2, gx = c0.x + cx * ca - cy * sa, gy = c0.y + cx * sa + cy * ca;
      e.w = nw2; e.x = gx - nw2 / 2; if (e.type === 'text') { if (corner) e.size = Math.max(6, +(s.size * nw2 / s.w).toFixed(1)); } else { e.h = nh2; e.y = gy - nh2 / 2; }
      if (e.type === 'text') { e.y = s.y; if (h.indexOf('n') >= 0) e.y = s.y; }
      redrawOne(e); if (e.type === 'text') { measure(); } drawSel();
    }, function () { commit(); });
  }
  function startRotate(ev, e) {
    var c = { x: e.x + e.w / 2, y: e.y + e.h / 2 };
    drag(function (m) { var p = pt(m), ang = Math.atan2(p.y - c.y, p.x - c.x) * 180 / Math.PI + 90; if (m.shiftKey) ang = Math.round(ang / 15) * 15; else { var r = Math.round(ang / 45) * 45; if (Math.abs(ang - r) < 3) ang = r; } e.rot = ((Math.round(ang * 10) / 10) % 360 + 360) % 360; if (e.rot > 180) e.rot -= 360; redrawOne(e); drawSel(); }, function () { commit(); drawBar(); });
  }
  /* erasing and clipping follow the shapes while they are dragged or changed: every layer that depends on a moving one gets its mask made again */
  function liveMasks(ids) {
    var p = pg(); if (!PL.eraseCss || !p.els.some(function (o) { return o.erase || o.clip; })) return; var moved = {}; ids.forEach(function (i) { moved[i] = 1; });
    var anyEr = p.els.some(function (o) { return moved[o.id] && o.erase; });
    p.els.forEach(function (o) { var n = nodes[o.id]; if (!n || o.type === 'adjust') return; if (moved[o.id] || (o.clip && moved[o.clip]) || anyEr) n.style.cssText = elStyle(o); });
  }
  function redrawOne(e) { var old = nodes[e.id]; if (!old) return; var n = paintEl(el('div'), e); old.replaceWith(n); nodes[e.id] = n; liveMasks([e.id]); }
  function startMarquee(ev) {
    var p0 = pt(ev), box = el('div', 'marq'); $('over').appendChild(box); var add = ev.shiftKey, base = add ? sel.slice() : [], moved = false;
    if (!add) { sel = []; drawSel(); drawBar(); renderLayers(); }
    drag(function (m) { var p1 = pt(m), x = Math.min(p0.x, p1.x), y = Math.min(p0.y, p1.y), w = Math.abs(p1.x - p0.x), h = Math.abs(p1.y - p0.y); if (w + h > 3) moved = true; box.style.cssText = 'left:' + x * Z + 'px;top:' + y * Z + 'px;width:' + w * Z + 'px;height:' + h * Z + 'px'; sel = base.concat(pg().els.filter(function (e) { var b = bboxOf([e]); return !e.hidden && b.x < x + w && b.x + b.w > x && b.y < y + h && b.y + b.h > y; }).map(function (e) { return e.id; })); drawSelOnly(); }, function () { box.remove(); drawSel(); drawBar(); renderLayers(); });
  }
  function drawSelOnly() { var m = $('over').querySelector('.marq'); drawSel(); if (m) $('over').appendChild(m); }
  var hitCtx = null;
  function strokeHit(ev) {
    var p = pg(), q = pt(ev), tol = 4 / Z; if (!hitCtx) hitCtx = document.createElement('canvas').getContext('2d');
    for (var i = p.els.length - 1; i >= 0; i--) {
      var e = p.els[i]; if (e.hidden || e.type !== 'shape' || !e.stroke || !(e.sw > 0)) continue;
      var r = (e.rot || 0) * Math.PI / 180, c = Math.cos(r), s = Math.sin(r), dx = q.x - (e.x + e.w / 2), dy = q.y - (e.y + e.h / 2), lx = (dx * c + dy * s) * (e.flipX ? -1 : 1) + e.w / 2, ly = (-dx * s + dy * c) * (e.flipY ? -1 : 1) + e.h / 2;
      if (lx < -e.sw * 2 - 12 || ly < -e.sw * 2 - 12 || lx > e.w + e.sw * 2 + 12 || ly > e.h + e.sw * 2 + 12) continue;
      var path; try { path = new Path2D(PL.shapeD(e)); } catch (x) { continue; }
      hitCtx.lineWidth = (e.open || !e.fill ? e.sw : e.sw * 2) + tol * 2; hitCtx.lineJoin = 'round'; hitCtx.lineCap = 'round';
      if (hitCtx.isPointInStroke(path, lx, ly)) return e;
    }
    return null;
  }
  // pressing on the page
  $('scroll').addEventListener('pointerdown', function (ev) {
    if (ev.button !== 0) return; var t = ev.target;
    if (t.closest('.edit')) return;
    var crh = t.closest('.cr'); if (crh && selEls().length === 1) { ev.preventDefault(); startRadius(ev, +crh.dataset.cr); return; }
    var h = t.closest('.h'); if (h && selEls().length > 1) { ev.preventDefault(); startResizeMulti(ev, h.dataset.h, selEls()); return; } if (h) { var e = selEls()[0]; if (!e) return; ev.preventDefault(); if (h.dataset.h === 'rot') startRotate(ev, e); else startResize(ev, h.dataset.h, e); return; }
    var n = t.closest('.el');
    /* a stroke counts as part of the shape: if the press lands on an outline (even outside the box), that shape is picked, unless something above it is under the pointer */
    var sh = strokeHit(ev); if (sh && nodes[sh.id]) { var ni = n ? pg().els.map(function (x) { return x.id; }).indexOf(n.dataset.id) : -1, si = pg().els.indexOf(sh); if (!n || si > ni) n = nodes[sh.id]; }
    if (n && !n.isConnected) n = nodes[n.dataset.id];   /* the page was just redrawn because typing ended */
    if (n) { var id = n.dataset.id, gi = ev.altKey ? [id] : grpIds(id); if (ev.shiftKey) { sel = sel.indexOf(id) >= 0 ? sel.filter(function (x) { return gi.indexOf(x) < 0; }) : sel.concat(gi.filter(function (x) { return sel.indexOf(x) < 0; })); } else if (sel.indexOf(id) < 0) sel = gi; ev.preventDefault(); drawSel(); drawBar(); renderLayers(); if (sel.indexOf(id) >= 0) startMove(ev, n); return; }
    ev.preventDefault(); startMarquee(ev);
  });
  $('scroll').addEventListener('dblclick', function (ev) {
    var n = ev.target.closest('.el.txt'); if (!n) return; var e = E(n.dataset.id); if (!e || e.locked) return; sel = [e.id]; drawSel();
    n.classList.add('edit'); var ov = n.querySelector('.fxov'); if (ov) { ov.remove(); n.style.webkitTextFillColor = ''; n.style.color = (e.color && typeof e.color === 'string') ? e.color : ''; } if (e.kd) n.textContent = e.text; try { n.contentEditable = 'plaintext-only'; } catch (x) { } if (n.contentEditable !== 'plaintext-only') n.contentEditable = 'true'; n.focus();
    var r = document.createRange(); r.selectNodeContents(n); var s = getSelection(); s.removeAllRanges(); s.addRange(r);
    var over = false, done = function () { if (over) return; over = true; n.removeEventListener('blur', done); document.removeEventListener('pointerdown', away, true); e.text = n.innerText.replace(/\n$/, '') || ' '; n.classList.remove('edit'); n.contentEditable = 'false'; getSelection().removeAllRanges(); commit(); drawPage(); drawSel(); renderLayers(); };
    /* a press anywhere else ends the typing. It cannot wait for the browser to move the focus, because the page keeps the press to itself (preventDefault) */
    var away = function (p) { if (n.contains(p.target)) return; n.blur(); done(); };
    document.addEventListener('pointerdown', away, true);
    n.addEventListener('blur', done); n.addEventListener('keydown', function (k) { if (k.key === 'Escape') { k.stopPropagation(); n.blur(); } });
  });
  $('scroll').addEventListener('wheel', function (ev) { if (ev.ctrlKey || ev.metaKey) { ev.preventDefault(); setZoom(Z * (ev.deltaY < 0 ? 1.1 : 1 / 1.1)); } }, { passive: false });
  $('scroll').addEventListener('contextmenu', function (ev) { var n = ev.target.closest('.el'); if (!n) return; ev.preventDefault(); var id = n.dataset.id; if (sel.indexOf(id) < 0) { sel = [id]; drawSel(); drawBar(); } menuAt(ev.clientX, ev.clientY, elementMenu()); });

  // ---------- editing actions ----------
  function addEl(e, keepPos) { var p = pg(); if (!keepPos) { if (p.wb) { var sc = $('scroll'); e.x = Math.round((sc.scrollLeft + sc.clientWidth / 2 - PAD) / Z - e.w / 2); e.y = Math.round((sc.scrollTop + sc.clientHeight / 2 - PAD) / Z - e.h / 2); } else { e.x = Math.round(p.w / 2 - e.w / 2); e.y = Math.round(p.h / 2 - e.h / 2); } } p.els.push(e); sel = [e.id]; drawPage(); drawSel(); drawBar(); renderLayers(); commit(); return e; }
  var U = function () { if (!pg().wb) return Math.min(pg().w, pg().h); var sc = $('scroll'); return sc && Z > 0 ? clamp(Math.round(Math.min(sc.clientWidth, sc.clientHeight * 1.4) / Z), 120, 20000) : 1000; };   // on a whiteboard new things are sized for what you can see now
  function addText(kind) { var u = U(), o = { heading: [u * 0.11, true, 'Add a heading'], sub: [u * 0.06, true, 'Add a subheading'], body: [u * 0.035, false, 'Add a little bit of body text'] }[kind]; var e = PL.T.text(o[2], 0, 0, Math.min(pg().wb ? 1e9 : pg().w * 0.8, u * 0.9), Math.round(o[0]), { bold: o[1], color: contrastInk() }); e.h = e.size * 1.3; return addEl(e); }
  function contrastInk() { var b = pg().bg || {}, c = b.t === 'grad' ? b.c1 : b.c || '#fff'; var m = /^#([0-9a-f]{6})$/i.exec(c); if (!m) return '#14161f'; var v = parseInt(m[1], 16), l = (0.299 * (v >> 16) + 0.587 * ((v >> 8) & 255) + 0.114 * (v & 255)); return l < 140 ? '#ffffff' : '#14161f'; }
  function addShape(shape, fill) { var u = U(), w = shape === 'line' ? u * 0.4 : u * 0.28, h = shape === 'line' ? Math.max(4, u * 0.01) : u * 0.28; return addEl(PL.T.shape(shape, 0, 0, Math.round(w), Math.round(h), fill || '#ff8a1f', {})); }
  function addEmoji(ch) { var u = U(), e = PL.T.text(ch, 0, 0, u * 0.2, Math.round(u * 0.16), { font: 'Inter', align: 'center' }); e.h = e.size * 1.3; return addEl(e); }
  function addImage(src, w0, h0, at) { var id = PL.uid(); IMG[id] = src; uploads.push(id); var u = U(), k = Math.min(u * 0.7 / Math.max(w0, h0), 1), w = Math.round(w0 * k), h = Math.round(h0 * k); var e = { id: PL.uid(), type: 'image', img: id, x: 0, y: 0, w: w, h: h, rot: 0, opacity: 1, radius: 0, filter: null }; if (at) { e.x = Math.round(at.x - w / 2); e.y = Math.round(at.y - h / 2); } PL.loadImg(id, src); addEl(e, !!at); }
  function readImage(file, at) { return new Promise(function (ok) { var fr = new FileReader(); fr.onload = function () { var im = new Image(); im.onload = function () { var max = 1800, k = Math.min(1, max / Math.max(im.width, im.height)), src = fr.result; if (k < 1 || file.size > 1500000) { var c = document.createElement('canvas'); c.width = Math.round(im.width * k); c.height = Math.round(im.height * k); c.getContext('2d').drawImage(im, 0, 0, c.width, c.height); src = c.toDataURL(/png|gif|svg/.test(file.type) ? 'image/png' : 'image/jpeg', 0.88); } addImage(src, im.width * k, im.height * k, at); ok(); }; im.onerror = ok; im.src = fr.result; }; fr.readAsDataURL(file); }); }
  function setProps(props, quiet) { selEls().forEach(function (e) { Object.keys(props).forEach(function (k) { e[k] = props[k]; }); redrawOne(e); }); measure(); drawSel(); if (!quiet) commit(); }
  function del() { var ids = sel.slice(); pg().els = pg().els.filter(function (e) { return ids.indexOf(e.id) < 0 || e.locked; }); sel = []; drawPage(); drawSel(); drawBar(); renderLayers(); commit(); }
  function dup() { var out = [], made = []; selEls().forEach(function (e) { var c = JSON.parse(JSON.stringify(e)); c.id = PL.uid(); c.x += 24; c.y += 24; made.push(c); pg().els.push(c); out.push(c.id); }); remapGroups(made); sel = out; drawPage(); drawSel(); drawBar(); renderLayers(); commit(); }
  function copy() { clip = selEls().map(function (e) { return JSON.parse(JSON.stringify(e)); }); if (clip.length) toast('Copied!'); }
  function paste() { if (!clip.length) return; var out = [], made = []; clip.forEach(function (e) { var c = JSON.parse(JSON.stringify(e)); c.id = PL.uid(); c.x += 24; c.y += 24; made.push(c); pg().els.push(c); out.push(c.id); }); remapGroups(made); clip = clip.map(function (e) { var c = JSON.parse(JSON.stringify(e)); c.x += 24; c.y += 24; return c; }); sel = out; drawPage(); drawSel(); drawBar(); renderLayers(); commit(); }
  // Paste style (Cmd/Ctrl+Shift+V): the look of the copied object goes onto the selected ones, with the same shadow and effect distances and directions
  // (the numbers are copied as they are) and the same gradient placement (gradients are measured in fractions of the box, so they land the same way on the new object)
  // a gradient keeps its real size (never shrunk to fit) and, on pieces that touch the copied object, its place on the page: its line is worked out in pixels from the copied object, then measured again against the new object
  // (fractions of the box that may sit outside it), so the pieces of a logo that get the same style still share one gradient across the whole logo
  function carryGrad(g, src, d) {
    var c = JSON.parse(JSON.stringify(g)); if (!g || typeof g !== 'object' || g.kind === 'pattern' || !(src.w > 0) || !(src.h > 0) || !(d.w > 0) || !(d.h > 0)) return c;
    // touching or overlapping the copied object (parts of one logo): the gradient stays at its place on the page.
    // far away from it: the gradient keeps its full size and is centered on the new object, so it never ends up shrunk, stretched or out of sight
    var over = d.x < src.x + src.w && d.x + d.w > src.x && d.y < src.y + src.h && d.y + d.h > src.y;
    function to(x, y) { return over ? [(x + src.x - d.x) / d.w, (y + src.y - d.y) / d.h] : [(x - src.w / 2 + d.w / 2) / d.w, (y - src.h / 2 + d.h / 2) / d.h]; }
    if (g.kind === 'radial') { var G = PL.radialGeo(g, src.w, src.h); c.p0 = to(G.cx, G.cy); c.p1 = to(G.cx + Math.cos(G.ang) * G.R, G.cy + Math.sin(G.ang) * G.R); }
    else { var l = PL.gradLine(g.a, src.w, src.h, g); c.p0 = to(l[0], l[1]); c.p1 = to(l[2], l[3]); }
    return c;
  }
  var STYLE_KEYS = ['stroke', 'sw', 'dash', 'opacity', 'blend', 'shadow', 'fxs', 'blur', 'fx'];
  function pasteStyle() {
    var src = clip[0]; if (!src) { toast('Copy something first, then select what should get its style!'); return; }
    var list = selEls().filter(function (e) { return !e.locked; }); if (!list.length) { toast('Select something to paste the style onto!'); return; }
    var look = src.type === 'text' ? src.color : src.fill;
    list.forEach(function (d) {
      if (d.id === src.id) return;
      var key = d.type === 'text' ? 'color' : d.type === 'shape' ? 'fill' : null;
      if (key && look != null) d[key] = carryGrad(look, src, d);
      else if (key && look == null && d.type === 'shape') d.fill = null;
      STYLE_KEYS.forEach(function (k) { if (d.type === 'text' && (k === 'stroke' || k === 'sw' || k === 'dash')) return; if (src[k] === undefined) delete d[k]; else d[k] = k === 'stroke' ? carryGrad(src[k], src, d) : JSON.parse(JSON.stringify(src[k])); });
      if (d.type === 'text' && src.type === 'text') ['font', 'bold', 'italic', 'underline', 'align', 'lh', 'ls'].forEach(function (k) { if (src[k] !== undefined) d[k] = src[k]; });
      if (d.type === 'image' && src.type === 'image' && src.photo !== undefined) d.photo = JSON.parse(JSON.stringify(src.photo));
    });
    drawPage(); drawSel(); drawBar(); renderLayers(); commit(); toast('Style pasted!');
  }
  function order(how) { var p = pg(), list = selEls(); if (!list.length) return; var ids = list.map(function (e) { return e.id; }); if (how === 'front') { p.els = p.els.filter(function (e) { return ids.indexOf(e.id) < 0; }).concat(list); } else if (how === 'back') { p.els = list.concat(p.els.filter(function (e) { return ids.indexOf(e.id) < 0; })); } else { var arr = p.els; for (var i = how === 'up' ? arr.length - 2 : 1; how === 'up' ? i >= 0 : i < arr.length; i += how === 'up' ? -1 : 1) { var j = i + (how === 'up' ? 1 : -1); if (ids.indexOf(arr[i].id) >= 0 && ids.indexOf(arr[j].id) < 0) { var t = arr[i]; arr[i] = arr[j]; arr[j] = t; } } } drawPage(); drawSel(); renderLayers(); commit(); }
  function alignTo(how) { var p = pg(), list = selEls(); if (!list.length) return; var b = list.length > 1 ? bboxOf(list) : { x: 0, y: 0, w: p.w, h: p.h }; if (list.length === 1) { b = { x: 0, y: 0, w: p.w, h: p.h }; } list.forEach(function (e) { if (how === 'l') e.x = b.x; if (how === 'c') e.x = b.x + (b.w - e.w) / 2; if (how === 'r') e.x = b.x + b.w - e.w; if (how === 't') e.y = b.y; if (how === 'm') e.y = b.y + (b.h - e.h) / 2; if (how === 'b') e.y = b.y + b.h - e.h; }); drawPage(); drawSel(); commit(); }
  function toggleLock() { var l = selEls(); var to = !l.every(function (e) { return e.locked; }); l.forEach(function (e) { e.locked = to; }); drawPage(); drawSel(); drawBar(); renderLayers(); commit(); }

  // ---------- menus and popovers ----------
  var openMenu = null;
  function closeMenu() { closeColorPop(); if (openMenu) { openMenu.remove(); openMenu = null; document.removeEventListener('pointerdown', outside, true); } }
  function outside(e) { if (openMenu && !openMenu.contains(e.target) && !(e.target.closest && e.target.closest('.dlg-back, .cpkpop, .gedit'))) { closeMenu(); if (gradEdit) { gradEdit = null; drawGradNodes(); } } }
  function showMenu(m, x, y) { closeMenu(); document.body.appendChild(m); var r = m.getBoundingClientRect(); m.style.left = clamp(x, 8, innerWidth - r.width - 8) + 'px'; m.style.top = clamp(y, 8, innerHeight - r.height - 8) + 'px'; openMenu = m; setTimeout(function () { document.addEventListener('pointerdown', outside, true); }, 0); }
  function menuAt(x, y, items) { var m = el('div', 'menu'); items.forEach(function (it) { if (it === '-') { m.appendChild(el('hr')); return; } if (it.sub) { m.appendChild(el('div', 'sub', esc(it.sub))); return; } var b = el('button', '', (it.icon ? ico(it.icon) : '') + '<span>' + esc(it.label) + '</span>'); b.type = 'button'; b.addEventListener('click', function () { closeMenu(); it.run(); }); m.appendChild(b); }); showMenu(m, x, y); }
  function menuFor(btn, items) { var r = btn.getBoundingClientRect(); menuAt(r.left, r.bottom + 6, items); }
  function popFor(btn, build) { var m = el('div', 'menu pop'); build(m); var r = btn.getBoundingClientRect(); showMenu(m, r.left, r.bottom + 6); return m; }
  function elementMenu() { return [{ label: 'Copy', icon: 'copy', run: copy }, { label: 'Paste style (Cmd/Ctrl+Shift+V)', icon: 'copy', run: pasteStyle }, { label: 'Duplicate', icon: 'copy', run: dup }, '-', { label: 'Bring to front', icon: 'front', run: function () { order('front'); } }, { label: 'Send to back', icon: 'back', run: function () { order('back'); } }, '-', { label: 'Lock or unlock', icon: 'lock', run: toggleLock }, { label: 'Delete', icon: 'trash', run: del }]; }
  function slider(m, label, min, max, step, val, on, fmt) { var r = el('div', 'row', '<label>' + label + '</label>'), i = el('input'), o = el('output'); i.type = 'range'; i.min = min; i.max = max; i.step = step; i.value = val; o.textContent = fmt ? fmt(+val) : val; i.addEventListener('input', function () { o.textContent = fmt ? fmt(+i.value) : i.value; on(+i.value, false); }); i.addEventListener('change', function () { on(+i.value, true); }); r.append(i, o); m.appendChild(r); return i; }

  // ---------- the bar above the page ----------
  function grp() { var g = el('div', 'grp'); $('bar').appendChild(g); return g; }
  function ibtn(g, icon, title, fn, on) { var b = el('button', 'ib' + (on ? ' on' : ''), ico(icon)); b.type = 'button'; b.title = title; b.addEventListener('click', function (e) { fn(b, e); }); g.appendChild(b); return b; }
  function docColors() { var o = {}; doc.pages.forEach(function (p) { if (p.bg && p.bg.c) o[p.bg.c] = 1; p.els.forEach(function (e) { [e.color, e.fill, e.stroke].forEach(function (c) { if (typeof c === 'string' && /^#[0-9a-f]{6}([0-9a-f]{2})?$/i.test(c)) o[c.toLowerCase()] = 1; else if (c && typeof c === 'object') { if (c.c1) o[c.c1] = 1; if (c.c2) o[c.c2] = 1; } }); if (e.fx && e.fx.c) o[e.fx.c] = 1; }); }); return Object.keys(o).slice(0, 16); }
  function pickerFor(box, val, fn) { if (window.PallyPicker) PallyPicker.build(box, /^#[0-9a-f]{6}([0-9a-f]{2})?$/i.test(val) ? val : '#000000', fn, { doc: docColors(), palette: PL.COLORS }); }
  // the custom color picker is a small popover next to the swatch (it keeps any open menu open and scrolls when the screen is short)
  var colorPopEl = null, colorPopOff = null;
  function closeColorPop() { if (colorPopEl) { colorPopEl.remove(); colorPopEl = null; } if (colorPopOff) { colorPopOff(); colorPopOff = null; } }
  function colorDialog(val, fn, title, anchor) {
    closeColorPop(); var cur = /^#[0-9a-f]{6}([0-9a-f]{2})?$/i.test(val) ? val : '#000000', m = el('div', 'menu pop cpkpop'), wrap = el('div', 'cpkwrap');
    m.appendChild(el('div', 'cpktitle', esc(title || 'Color'))); m.appendChild(wrap); pickerFor(wrap, cur, fn);
    document.body.appendChild(m); colorPopEl = m; m.style.maxHeight = innerHeight - 16 + 'px';
    var r = anchor ? anchor.getBoundingClientRect() : { left: innerWidth / 2, right: innerWidth / 2, top: 80, bottom: 80 }, w = m.offsetWidth, h = m.offsetHeight;
    var x = r.right + 10 + w <= innerWidth - 8 ? r.right + 10 : (r.left - 10 - w >= 8 ? r.left - 10 - w : clamp(r.left, 8, innerWidth - w - 8)), y = clamp(r.top - 8, 8, Math.max(8, innerHeight - h - 8));
    if (x < r.right && x + w > r.left && r.bottom + 8 + h <= innerHeight) { x = clamp(r.left, 8, innerWidth - w - 8); y = r.bottom + 8; }
    m.style.left = x + 'px'; m.style.top = y + 'px';
    var out = function (e) { if (!m.contains(e.target) && !(anchor && anchor.contains(e.target))) closeColorPop(); }, esc2 = function (e) { if (e.key === 'Escape') closeColorPop(); };
    setTimeout(function () { document.addEventListener('pointerdown', out, true); document.addEventListener('keydown', esc2, true); }, 0);
    colorPopOff = function () { document.removeEventListener('pointerdown', out, true); document.removeEventListener('keydown', esc2, true); };
    return m;
  }
  // a color swatch that opens the picker popup
  function colorIn(g, val, fn, title) {
    var b = el('button', 'cswatch'); b.type = 'button'; b.title = title || 'Color'; b.setAttribute('aria-label', title || 'Color'); b.style.background = window.PallyPicker ? PallyPicker.paint(/^#[0-9a-f]{6}([0-9a-f]{2})?$/i.test(val) ? val : '#000000') : val; b.dataset.v = val;
    b.addEventListener('click', function () { if (colorPopEl && colorPopEl._for === b) { closeColorPop(); return; } closeMenu(); var pm = colorDialog(b.dataset.v, function (v, ok) { b.dataset.v = v; b.style.background = PallyPicker.paint(v); fn(v, ok); }, title, b); pm._for = b; });
    g.appendChild(b); return b;
  }
  // a labelled color row for menus that hold several colors, it opens the same popup
  function inlineColor(m, label, val, fn) {
    var r = el('div', 'row', '<label>' + label + '</label>'), b = el('button', 'cswatch'); b.type = 'button'; b.style.background = (window.PallyPicker ? PallyPicker.paint(val) : val); b.dataset.v = val;
    b.addEventListener('click', function () { if (colorPopEl && colorPopEl._for === b) { closeColorPop(); return; } var pm = colorDialog(b.dataset.v, function (v, ok) { b.dataset.v = v; b.style.background = (window.PallyPicker ? PallyPicker.paint(v) : v); fn(v, ok); }, label, b); pm._for = b; });
    r.appendChild(b); m.appendChild(r); return b;
  }
  function numIn(g, val, min, max, fn, title) { var i = el('input'); i.type = 'number'; i.min = min; i.max = max; i.value = Math.round(val * 10) / 10; i.title = title || ''; i.addEventListener('input', function () { if (i.value !== '') fn(+i.value, false); }); i.addEventListener('change', function () { fn(clamp(+i.value || min, min, max), true); }); g.appendChild(i); return i; }

  // ---------- effects, groups and pages ----------
  function fxMenu(m, list) {
    var e = list[0], kind = list.every(function (x) { return x.type === list[0].type; }) ? list[0].type : 'mixed';
    var draw = function () {
      m.textContent = ''; m.appendChild(el('h4', '', 'Effects'));
      var grid = el('div', 'fxgrid'); var cur = (e.fx && e.fx.k) || 'none';
      PL.fxOrder.forEach(function (k) { var P = PL.FX[k]; if (P.text && kind !== 'text') return; var b = el('button', 'fxb' + (cur === k ? ' on' : '')); b.type = 'button'; var pv = el('span', 'fxp', k === 'none' ? 'Ag' : 'Ag'); if (kind === 'text' || kind === 'mixed') { if (k === 'bg') pv.style.cssText = PL.fxPreviewCss(k); else pv.style.cssText = PL.fxPreviewCss(k); } else if (k !== 'none') { pv.innerHTML = '<span style="display:inline-block;width:26px;height:26px;border-radius:7px;background:#7c5cff"></span>'; var f = PL.fxFilters({ type: 'shape', fx: PL.fxMake(k), blur: 0 }); pv.firstChild.style.filter = f.join(' '); } b.appendChild(pv); b.appendChild(el('span', '', P.name)); b.addEventListener('click', function () { setProps({ fx: PL.fxMake(k) }); e = selEls()[0]; draw(); }); grid.appendChild(b); });
      m.appendChild(grid);
      var fx = e.fx; if (fx) {
        var sub = el('div', 'fxsub'); m.appendChild(sub); var upd = function (key) { return function (v, ok) { var n = Object.assign({}, e.fx); n[key] = v; setProps({ fx: n }, !ok); }; };
        if (fx.c != null) inlineColor(sub, fx.k === 'splice' ? 'Outline' : fx.k === 'glitch' ? 'Color 1' : 'Color', fx.c, upd('c')); if (fx.c2 != null) inlineColor(sub, fx.k === 'splice' ? 'Shadow' : 'Color 2', fx.c2, upd('c2'));
        if (fx.w != null && (fx.k === 'outline' || fx.k === 'hollow' || fx.k === 'splice')) slider(sub, 'Thickness', 1, 20, 1, fx.w, upd('w'));
        if (fx.w != null && (fx.k === 'shadow' || fx.k === 'lift')) slider(sub, 'Strength', 5, 100, 1, Math.round(fx.w * 100), function (v, ok) { upd('w')(v / 100, ok); }, function (v) { return v + '%'; });
        if (fx.d != null) slider(sub, 'Distance', 1, 40, 1, fx.d, upd('d')); if (fx.b != null) slider(sub, 'Blur', 0, 60, 1, fx.b, upd('b')); if (fx.r != null) slider(sub, 'Corners', 0, 80, 1, fx.r, upd('r'));
      }
      var sub2 = el('div', 'fxsub'); m.appendChild(sub2); slider(sub2, 'Blur the whole thing', 0, 30, 1, e.blur || 0, function (v, ok) { setProps({ blur: v }, !ok); });
    };
    draw();
  }
  /* groups can sit inside groups: an element knows its innermost group (e.g), and the page keeps gp (group -> the group it is inside) and gn (names) */
  PL.gChain = function (p, e) { var out = [], g = e && e.g, gp = p.gp || {}, n = 0; while (g && n++ < 50) { out.push(g); g = gp[g]; } return out; };
  PL.gHas = function (p, e, g) { return PL.gChain(p, e).indexOf(g) >= 0; };
  PL.gMembers = function (p, g) { return p.els.filter(function (x) { return PL.gHas(p, x, g); }); };
  PL.gOuter = function (p, e) { var c = PL.gChain(p, e); return c.length ? c[c.length - 1] : null; };
  /* put the elements into a new group; things that are already in groups go in as whole groups, so the old groups stay inside the new one */
  PL.groupEls = function (p, list) { var g = PL.uid(), done = {}, outers = list.map(function (e) { return PL.gOuter(p, e); }); p.gp = p.gp || {}; /* find every outer group first, so changing one does not change what the next one finds */ list.forEach(function (e, i) { var o = outers[i]; if (!o) e.g = g; else if (!done[o]) { done[o] = 1; p.gp[o] = g; } }); return g; };
  /* take the outermost group of the picked things apart (their inner groups survive) */
  PL.ungroupEls = function (p, list) {
    p.gp = p.gp || {}; var gone = {}; list.forEach(function (e) { var o = PL.gOuter(p, e); if (o) gone[o] = 1; });
    Object.keys(gone).forEach(function (o) { var up = p.gp[o]; p.els.forEach(function (x) { if (x.g === o) { if (up) x.g = up; else delete x.g; } }); Object.keys(p.gp).forEach(function (k) { if (p.gp[k] === o) { if (up) p.gp[k] = up; else delete p.gp[k]; } }); delete p.gp[o]; if (p.gn) delete p.gn[o]; });
    return Object.keys(gone).length;
  };
  /* keep every group's members next to each other in the stack (the group sits where its first member was) */
  PL.gNormalize = function (p) {
    var out = [], placed = {}; p.els.forEach(function (e) { var o = PL.gOuter(p, e); if (!o) { out.push(e); return; } if (placed[o]) return; placed[o] = 1; p.els.forEach(function (x) { if (PL.gOuter(p, x) === o) out.push(x); }); }); p.els = out;
  };
  function grpIds(id) { var e = E(id), p = pg(); if (!e || !e.g) return [id]; var o = PL.gOuter(p, e); return PL.gMembers(p, o).map(function (x) { return x.id; }); }
  /* a combined path (from Shape math) becomes one normal, editable path per outline */
  function releaseCompound() {
    var e = selEls()[0]; if (!e || e.shape !== 'compound' || !e.subs) return; var p = pg(), at = p.els.indexOf(e), made = [];
    e.subs.forEach(function (pn, si) { var c = JSON.parse(JSON.stringify(e)); delete c.subs; c.id = PL.uid(); c.shape = 'path'; c.pn = JSON.parse(JSON.stringify(pn)); c.open = !!(e.sopen && e.sopen[si]); delete c.sopen; made.push(c); });
    p.els.splice.apply(p.els, [at, 1].concat(made)); sel = made.map(function (c) { return c.id; }); renderAll(); commit(); toast('Released! Each outline is its own path now.');
  }
  function group() { var l = selEls(); if (l.length < 2) { toast('Pick two or more things to group them!'); return; } PL.groupEls(pg(), l); PL.gNormalize(pg()); drawSel(); drawBar(); renderLayers(); commit(); toast('Grouped! Click one and they all move together.'); }
  function ungroup() { var l = selEls(); if (!l.some(function (e) { return e.g; })) return; PL.ungroupEls(pg(), l); drawSel(); drawBar(); renderLayers(); commit(); toast('Ungrouped!'); }
  /* copies get their own groups, with the same nesting and names */
  /* repair: a group that (through its parents) ends up inside itself would freeze the page, so cut such links (older saves may have them) */
  PL.gRepair = function (p) { var gp = p.gp; if (!gp) return; Object.keys(gp).forEach(function (k) { var g = k, n = 0; while (g && n++ < 200) { g = gp[g]; if (g === k) { delete gp[k]; break; } } if (n >= 200) delete gp[k]; }); };
  function remapGroups(list) {
    var p = pg(), map = {}, mk = function (g) { if (!map[g]) map[g] = PL.uid(); return map[g]; }; p.gp = p.gp || {}; p.gn = p.gn || {}; PL.gRepair(p);
    list.forEach(function (c) { var g = c.g, n = 0; while (g && n++ < 100) { mk(g); g = p.gp[g]; } if (c.g) c.g = map[c.g]; });
    Object.keys(map).forEach(function (o) { if (p.gp[o] && map[p.gp[o]]) p.gp[map[o]] = map[p.gp[o]]; if (p.gn[o]) p.gn[map[o]] = p.gn[o] + ' copy'; });
  }
  function dupPage(i) { var p = JSON.parse(JSON.stringify(doc.pages[i])); p.id = PL.uid(); var m = {}; p.els.forEach(function (e) { e.sk = e.sk || e.id; e.id = PL.uid(); if (e.g) { m[e.g] = m[e.g] || PL.uid(); e.g = m[e.g]; } }); if (p.gp || p.gn) { var gp2 = {}, gn2 = {}; Object.keys(p.gp || {}).forEach(function (k) { m[k] = m[k] || PL.uid(); m[p.gp[k]] = m[p.gp[k]] || PL.uid(); gp2[m[k]] = m[p.gp[k]]; }); Object.keys(p.gn || {}).forEach(function (k) { if (m[k]) gn2[m[k]] = p.gn[k]; }); p.gp = gp2; p.gn = gn2; } doc.pages.splice(i + 1, 0, p); doc.cur = i + 1; sel = []; commitAll(); toast('Page duplicated!'); }
  function movePage(i, d) { var j = i + d; if (j < 0 || j >= doc.pages.length) return; var t = doc.pages[i]; doc.pages[i] = doc.pages[j]; doc.pages[j] = t; doc.cur = j; commitAll(); }
  function drawBar() {
    var b = $('bar'); b.textContent = ''; var list = selEls(), e = list[0];
    if (!list.length) { var g0 = grp(); g0.appendChild(el('span', 'lab', 'Background')); colorIn(g0, (pg().bg || {}).c || '#ffffff', function (v, c) { pg().bg = { t: 'solid', c: v }; drawPage(); if (c) commit(); }, 'Page color'); if (!pg().wb) ibtn(g0, 'gradient', 'Gradient background', function (btn) { window.PallyBgPop(btn); }); var g1 = grp(); g1.appendChild(el('span', 'hint', pg().w + ' x ' + pg().h + ' px. Click something to edit it, or add from the left.')); return; }
    var kind = list.every(function (x) { return x.type === list[0].type; }) ? list[0].type : 'mixed';
    if (kind === 'text') {
      var g = grp(), fs = el('select'); PL.FONTS.forEach(function (f) { var o = el('option', '', f[0]); o.value = f[0]; o.style.fontFamily = f[1]; if (f[0] === e.font) o.selected = true; fs.appendChild(o); }); fs.addEventListener('change', function () { setProps({ font: fs.value }); }); g.appendChild(fs); var fb = el('button', 'btn sm', 'Fonts…'); fb.type = 'button'; fb.title = 'Add your own fonts'; fb.addEventListener('click', function () { RadiiFonts.dialog(); }); g.appendChild(fb);
      numIn(g, e.size, 6, 600, function (v, c) { setProps({ size: v }, !c); }, 'Font size');
      ibtn(g, 'kd', 'Keydown: write with Keydown tags, like **bold**, #R#highlight# or =B=gel=B=', function () { var on = !e.kd; setProps({ kd: on }); if (on) toast('Keydown is on. Double-click the text and write Keydown!'); drawBar(); }, !!e.kd);
      var g2 = grp(); colorIn(g2, typeof e.color === 'string' ? e.color : '#000000', function (v, c) { setProps({ color: v }, !c); }, 'Text color');
      ibtn(g2, 'bold', 'Bold', function () { setProps({ bold: !e.bold }); drawBar(); }, e.bold); ibtn(g2, 'italic', 'Italic', function () { setProps({ italic: !e.italic }); drawBar(); }, e.italic); ibtn(g2, 'underline', 'Underline', function () { setProps({ underline: !e.underline }); drawBar(); }, e.underline); ibtn(g2, 'caps', 'Capital letters', function () { setProps({ upper: !e.upper }); drawBar(); }, e.upper);
      var g3 = grp(); [['l', 'alignL', 'left'], ['c', 'alignC', 'center'], ['r', 'alignR', 'right']].forEach(function (a) { ibtn(g3, a[1], 'Align ' + a[2], function () { setProps({ align: a[2] }); drawBar(); }, e.align === a[2]); });
      ibtn(g3, 'sliders', 'Spacing', function (btn) { popFor(btn, function (m) { slider(m, 'Letters', -10, 40, 0.5, e.ls || 0, function (v, c) { setProps({ ls: v }, !c); }); slider(m, 'Lines', 0.7, 2.4, 0.05, e.lh || 1.2, function (v, c) { setProps({ lh: v }, !c); }); }); });
      var gradT = function (btn) { popFor(btn, function (m) { var c = typeof e.color === 'object' ? e.color : { a: 90, c1: '#7c5cff', c2: '#00d4ff' }; gradRows(m, c, function (v, ok) { setProps({ color: v }, !ok); }, 'color'); }); }; window.PallyGradPop = gradT;   // (the Properties panel has the same button and opens the same popup)
      ibtn(g3, 'gradient', 'Gradient text', gradT);
    }
    if (kind === 'chip') {
      var gch = grp(), dbtn = el('button', 'btn pri', 'Disassemble'); dbtn.type = 'button'; dbtn.title = 'Break this chip into pieces you can move and change'; dbtn.addEventListener('click', function () { if (window.PallyChip) PallyChip.disassemble(); });
      var ebtn = el('button', 'btn', 'Edit words'); ebtn.type = 'button'; ebtn.addEventListener('click', function () { if (window.PallyChip) PallyChip.editText(ebtn); });
      var sbtn = el('button', 'btn', 'Change style'); sbtn.type = 'button'; sbtn.addEventListener('click', function () { if (window.PallyChip) PallyChip.restyle(); });
      gch.appendChild(dbtn); gch.appendChild(ebtn); gch.appendChild(sbtn);
    }
    if (kind === 'shape') {
      var g4 = grp(); g4.appendChild(el('span', 'lab', 'Fill')); colorIn(g4, typeof e.fill === 'string' ? e.fill : (e.fill && e.fill.c1) || '#7c5cff', function (v, c) { setProps({ fill: v }, !c); }, 'Fill color');
      /* no fill: turns the fill off (an outline-only shape) and back on with the color you had */
      ibtn(g4, 'nofill', e.fill ? 'No fill' : 'Put the fill back', function () { selEls().forEach(function (x) { if (x.fill) { x._fill0 = x.fill; x.fill = null; if (!x.stroke || !(x.sw > 0)) { x.stroke = typeof x._fill0 === 'string' ? x._fill0 : (x._fill0.c1 || '#14161f'); x.sw = Math.max(x.sw || 0, 4); } } else x.fill = x._fill0 || '#ff8a1f'; redrawOne(x); }); measure(); drawSel(); drawBar(); renderLayers(); commit(); }, !e.fill);
      var gradF = function (btn) { popFor(btn, function (m) { var c = e.fill && typeof e.fill === 'object' ? e.fill : { a: 135, c1: '#7c5cff', c2: '#00d4ff' }; gradRows(m, c, function (v, ok) { setProps({ fill: v }, !ok); }, 'fill'); }); }; window.PallyGradPop = gradF;
      ibtn(g4, 'gradient', 'Gradient fill', gradF);
      var g5 = grp(); g5.appendChild(el('span', 'lab', 'Outline')); colorIn(g5, typeof e.stroke === 'string' ? e.stroke : (e.stroke && e.stroke.c1) || '#14161f', function (v, c) { setProps({ stroke: v, sw: e.sw || 4 }, !c); }, 'Outline color'); ibtn(g5, 'gradient', 'Gradient outline', function (btn) { popFor(btn, function (m) { var c = e.stroke && typeof e.stroke === 'object' ? e.stroke : { a: 135, c1: '#7c5cff', c2: '#00d4ff' }; gradRows(m, c, function (v, ok) { setProps({ stroke: v, sw: e.sw || 6 }, !ok); }, 'stroke'); }); }); numIn(g5, e.sw || 0, 0, 80, function (v, c) { setProps({ sw: v, stroke: e.stroke || '#14161f' }, !c); }, 'Outline width');
      if (e.shape === 'rect' || e.shape === 'round' || e.shape === 'squircle') { var g6 = grp(); g6.appendChild(el('span', 'lab', 'Corners')); numIn(g6, Array.isArray(e.radius) ? Math.max.apply(null, e.radius) : (e.radius == null ? (e.shape === 'rect' ? 0 : Math.round(Math.min(e.w, e.h) * 0.22)) : e.radius), 0, 1000, function (v, c) { setProps({ radius: v }, !c); }, 'Corner radius'); }
    }
    if (kind === 'image') {
      var g7 = grp(); ibtn(g7, 'sliders', 'Picture filters', function (btn) { popFor(btn, function (m) { var f = Object.assign({ br: 100, co: 100, sa: 100, gs: 0, bl: 0, se: 0 }, e.filter || {}); var set = function (k) { return function (v, c) { f[k] = v; setProps({ filter: Object.assign({}, f) }, !c); }; }; slider(m, 'Brightness', 40, 180, 1, f.br, set('br')); slider(m, 'Contrast', 40, 180, 1, f.co, set('co')); slider(m, 'Color', 0, 220, 1, f.sa, set('sa')); slider(m, 'Black and white', 0, 100, 1, f.gs, set('gs')); slider(m, 'Warmth', 0, 100, 1, f.se, set('se')); slider(m, 'Blur', 0, 20, 0.5, f.bl, set('bl')); var rs = el('button', 'btn sm', 'Reset'); rs.addEventListener('click', function () { setProps({ filter: null }); closeMenu(); }); m.appendChild(rs); }); });
      ibtn(g7, 'cutout', 'Remove background', removeBg); if (e.orig) ibtn(g7, 'restore', 'Bring the original picture back', restoreOriginal);
      ibtn(g7, 'flipH', 'Flip left to right', function () { setProps({ flipX: !e.flipX }); }); ibtn(g7, 'flipV', 'Flip top to bottom', function () { setProps({ flipY: !e.flipY }); });
      var g8 = grp(); g8.appendChild(el('span', 'lab', 'Corners')); numIn(g8, e.radius || 0, 0, 2000, function (v, c) { setProps({ radius: v }, !c); }, 'Corner radius');
    }
    var gc = grp();
    ibtn(gc, 'opacity', 'Transparency and shadow', function (btn) { popFor(btn, function (m) { slider(m, 'Opacity', 0, 100, 1, Math.round((e.opacity == null ? 1 : e.opacity) * 100), function (v, c) { setProps({ opacity: v / 100 }, !c); }, function (v) { return v + '%'; }); var sh = e.shadow || { x: 0, y: 8, b: 20, c: 'rgba(0,0,0,.35)' }; var tog = el('label', 'row', '<label style="width:auto"><input type="checkbox"> Shadow</label>'); tog.querySelector('input').checked = !!e.shadow; tog.querySelector('input').addEventListener('change', function (ev) { setProps({ shadow: ev.target.checked ? sh : null }); }); m.appendChild(tog); slider(m, 'Blur', 0, 80, 1, sh.b, function (v, c) { sh.b = v; setProps({ shadow: Object.assign({}, sh) }, !c); }); slider(m, 'Distance', 0, 60, 1, sh.y, function (v, c) { sh.y = v; sh.x = Math.round(v / 3); setProps({ shadow: Object.assign({}, sh) }, !c); }); }); });
    ibtn(gc, 'fx', 'Effects: shadow, outline, glow, neon and more', function (btn) { var rb = $('rail') && $('rail').querySelector('[title=Effects]'); if (rb) rb.click(); else popFor(btn, function (m) { fxMenu(m, list); }); });
    ibtn(gc, 'pos', 'Position and size', function (btn) { popFor(btn, function (m) { var one = list.length === 1 ? e : Object.assign(bboxOf(list), { rot: 0 }); [['x', 'X'], ['y', 'Y'], ['w', 'Width'], ['h', 'Height'], ['rot', 'Rotate']].forEach(function (f) { var r = el('div', 'row', '<label>' + f[1] + '</label>'), i = el('input'); i.type = 'number'; i.value = Math.round((one[f[0]] || 0) * 10) / 10; i.addEventListener('change', function () { if (list.length === 1) { e[f[0]] = +i.value; if (e.type === 'text' && f[0] === 'h') e.h = measureOf(e); redrawOne(e); measure(); drawSel(); commit(); } }); if (list.length > 1 && f[0] !== 'x' && f[0] !== 'y') i.disabled = true; r.appendChild(i); m.appendChild(r); }); }); });
    ibtn(gc, 'align', 'Align to the page', function (btn) { menuFor(btn, [{ label: 'Left', icon: 'alignL', run: function () { alignTo('l'); } }, { label: 'Center', icon: 'alignC', run: function () { alignTo('c'); } }, { label: 'Right', icon: 'alignR', run: function () { alignTo('r'); } }, '-', { label: 'Top', icon: 'up', run: function () { alignTo('t'); } }, { label: 'Middle', icon: 'pos', run: function () { alignTo('m'); } }, { label: 'Bottom', icon: 'down', run: function () { alignTo('b'); } }]); });
    ibtn(gc, 'layers', 'Order', function (btn) { menuFor(btn, [{ label: 'Bring to front', icon: 'front', run: function () { order('front'); } }, { label: 'Bring forward', icon: 'up', run: function () { order('up'); } }, { label: 'Send backward', icon: 'down', run: function () { order('down'); } }, { label: 'Send to back', icon: 'back', run: function () { order('back'); } }]); });
    var gd = grp(); if (list.some(function (x) { return x.type === 'text' && !x.kd; })) ibtn(gd, 'spline', 'Turn the text into a path (the letters become the parts of one path)', function () { if (window.PallyTextPath) PallyTextPath.convert(list.filter(function (x) { return x.type === 'text'; })); else toast('Text to path is not loaded.'); });
    if (list.length === 1 && list[0].shape === 'compound') ibtn(gd, 'ungroup', 'Release the combined path into separate paths', releaseCompound); if (list.length > 1) ibtn(gd, 'group', 'Group (Ctrl+G)', group); if (list.some(function (x) { return x.g; })) ibtn(gd, 'ungroup', 'Ungroup (Ctrl+Shift+G)', ungroup); ibtn(gd, 'copy', 'Duplicate (Ctrl+D)', dup); ibtn(gd, list.every(function (x) { return x.locked; }) ? 'lock' : 'unlock', 'Lock', toggleLock, list.every(function (x) { return x.locked; })); ibtn(gd, 'trash', 'Delete', del);
  }
  // Remove background: the cut-out replaces the picture, and the original is kept so it can come back
  function removeBg() {
    var e = selEls().filter(function (x) { return x.type === 'image'; })[0]; if (!e) return;
    if (!window.PallyBG) { toast('The background remover is not loaded.'); return; }
    PallyBG.open(imgSrc(e), function (url) { var id = PL.uid(); IMG[id] = url; PL.loadImg(id, url); var keep = e.orig || e.img; e.img = id; e.orig = keep; redrawOne(e); measure(); drawSel(); drawBar(); commit(); toast('Background removed! Use the arrow button to bring the original back.'); });
  }
  function restoreOriginal() { var e = selEls().filter(function (x) { return x.type === 'image' && x.orig; })[0]; if (!e) return; e.img = e.orig; e.orig = null; redrawOne(e); measure(); drawSel(); drawBar(); commit(); toast('The original is back.'); }
  function measureOf(e) { var n = nodes[e.id]; return n ? n.offsetHeight : e.h; }
  // ---------- gradient stops: a list in the menu and nodes on the picture ----------
  var gradEdit = null;   // { id, key }: the element and property ('fill', 'stroke', 'color') whose gradient shows its nodes on the picture
  function gget(e, key) { var o = e; String(key).split('.').forEach(function (k) { o = o && typeof o === 'object' ? o[k] : undefined; }); return o; }
  function gcopy(g) { return JSON.parse(JSON.stringify(g)); }
  function gnorm(g) { if (g && g.kind === 'pattern') return g; var s = PL.gradStops(g); g.stops = s.map(function (x) { return [x[0], x[1]]; }); g.c1 = s[0][1]; g.c2 = s[s.length - 1][1]; return g; }
  function gline(g, e) { var l = PL.gradLine(g.a, e.w, e.h, g); return { x0: l[0], y0: l[1], x1: l[2], y1: l[3] }; }
  function gensure(g, e) { if (!g.p0 || !g.p1) { if (g.kind === 'radial') { var G = PL.radialGeo({}, e.w, e.h); g.p0 = [G.cx / e.w, G.cy / e.h]; g.p1 = [(G.cx + G.R) / e.w, G.cy / e.h]; } else { var l = PL.gradLine(g.a, e.w, e.h); g.p0 = [l[0] / e.w, l[1] / e.h]; g.p1 = [l[2] / e.w, l[3] / e.h]; } } return g; }
  function gangle(g, e) { var l = gline(g, e), a = Math.atan2(l.x1 - l.x0, -(l.y1 - l.y0)) * 180 / Math.PI; return Math.round(((a % 360) + 360) % 360); }
  function toPage(e, lx, ly) { var a = rad(e.rot || 0), c = Math.cos(a), s = Math.sin(a), dx = lx - e.w / 2, dy = ly - e.h / 2; return { x: e.x + e.w / 2 + dx * c - dy * s, y: e.y + e.h / 2 + dx * s + dy * c }; }
  function toLocal(e, p) { var a = rad(e.rot || 0), c = Math.cos(a), s = Math.sin(a), dx = p.x - (e.x + e.w / 2), dy = p.y - (e.y + e.h / 2); return { x: dx * c + dy * s + e.w / 2, y: -dx * s + dy * c + e.h / 2 }; }
  function gcolorAt(g, t) { var st = PL.gradStops(g), i = 0; while (i < st.length - 2 && st[i + 1][0] < t) i++; var a = st[i], b = st[i + 1], k = b[0] === a[0] ? 0 : clamp((t - a[0]) / (b[0] - a[0]), 0, 1), A = PallyPicker.hexToRgb(a[1]) || [0, 0, 0], B = PallyPicker.hexToRgb(b[1]) || [0, 0, 0]; return '#' + [0, 1, 2].map(function (n) { return ('0' + Math.round(A[n] + (B[n] - A[n]) * k).toString(16)).slice(-2); }).join(''); }
  function gapply(g, live) { var e = E(gradEdit.id); if (!e) return; var o = {}, kp = String(gradEdit.key).split('.'); if (kp.length > 1) { var top = gcopy(e[kp[0]]); top[kp[1]] = gcopy(g); o[kp[0]] = top; } else o[gradEdit.key] = gcopy(g); if (gradEdit.key === 'stroke') o.sw = e.sw || 6; setProps(o, live); }
  function drawGradNodes() {
    var o = $('over'); [].slice.call(o.querySelectorAll('.gedit')).forEach(function (n) { n.remove(); });
    var ge = gradEdit; if (!ge) return; var e = E(ge.id); if (!e || sel.length !== 1 || sel[0] !== e.id || e.hidden || e.locked) return;
    var g = gget(e, ge.key); if (!g || typeof g !== 'object' || g.kind === 'pattern') return; g = gcopy(g); gnorm(g); gensure(g, e);
    var l = gline(g, e), A = toPage(e, l.x0, l.y0), B = toPage(e, l.x1, l.y1), box = el('div', 'gedit'), ns = 'http://www.w3.org/2000/svg';
    var svg = document.createElementNS(ns, 'svg'); svg.setAttribute('class', 'gsvg');
    var mk = function (cls, w) { var ln = document.createElementNS(ns, 'line'); ln.setAttribute('x1', A.x * Z); ln.setAttribute('y1', A.y * Z); ln.setAttribute('x2', B.x * Z); ln.setAttribute('y2', B.y * Z); ln.setAttribute('class', cls); if (w) ln.setAttribute('stroke-width', w); svg.appendChild(ln); return ln; };
    var radial = g.kind === 'radial', rr = g.rr > 0 ? g.rr : 1, bl = Math.hypot(B.x - A.x, B.y - A.y) || 1, ux = (B.x - A.x) / bl, uy = (B.y - A.y) / bl, deg = Math.atan2(B.y - A.y, B.x - A.x) * 180 / Math.PI;
    if (radial) { var elp = function (cls, w) { var en = document.createElementNS(ns, 'ellipse'); en.setAttribute('cx', A.x * Z); en.setAttribute('cy', A.y * Z); en.setAttribute('rx', bl * Z); en.setAttribute('ry', bl * rr * Z); en.setAttribute('transform', 'rotate(' + deg + ' ' + A.x * Z + ' ' + A.y * Z + ')'); en.setAttribute('class', cls); en.setAttribute('fill', 'none'); if (w) en.setAttribute('stroke-width', w); svg.appendChild(en); }; elp('gl-dark', 4); elp('gl-light', 2); }
    mk('gl-dark', 4); mk('gl-light', 2); var hit = mk('gl-hit', 18); box.appendChild(svg);
    if (radial) {
      var Pr = { x: A.x - uy * bl * rr, y: A.y + ux * bl * rr }, rn = el('div', 'gn gr'); rn.style.left = Pr.x * Z + 'px'; rn.style.top = Pr.y * Z + 'px'; rn.title = 'Drag to make the circle taller or flatter';
      rn.addEventListener('pointerdown', function (ev) { ev.preventDefault(); ev.stopPropagation(); var w = gcopy(g); drag(function (m) { var p1 = pt(m), dd = Math.abs((p1.x - A.x) * -uy + (p1.y - A.y) * ux); w.rr = +clamp(dd / bl, 0.05, 6).toFixed(3); if (Math.abs(w.rr - 1) < 0.03) w.rr = 1; gapply(w, true); }, function () { gapply(w, false); if (gradRefresh) gradRefresh(); }); });
      box.appendChild(rn);
    }
    hit.addEventListener('pointerdown', function (ev) { ev.preventDefault(); ev.stopPropagation(); var w = gcopy(g), p = toLocal(e, pt(ev)), ux = (l.x1 - l.x0), uy = (l.y1 - l.y0), t = clamp(((p.x - l.x0) * ux + (p.y - l.y0) * uy) / (ux * ux + uy * uy || 1), 0.03, 0.97), col = gcolorAt(w, t), at = 0; while (at < w.stops.length && w.stops[at][0] < t) at++; w.stops.splice(at, 0, [+t.toFixed(3), col]); gnorm(w); gapply(w, false); });
    g.stops.forEach(function (s, i) {
      var P = { x: A.x + (B.x - A.x) * s[0], y: A.y + (B.y - A.y) * s[0] }, end = i === 0 || i === g.stops.length - 1, n = el('div', 'gn' + (end ? ' end' : '')); n.style.left = P.x * Z + 'px'; n.style.top = P.y * Z + 'px'; n.style.background = s[1]; n.dataset.i = i; n.title = end ? (g.kind === 'radial' ? (i === 0 ? 'Drag to move the center, click to change the color' : 'Drag to change the size and turn the circle, click to change the color') : 'Drag to angle the gradient or move it farther away, click to change the color') : 'Drag along the line, click to change the color, double-click to remove';
      n.addEventListener('pointerdown', function (ev) {
        ev.preventDefault(); ev.stopPropagation(); var w = gcopy(g), p0 = pt(ev), moved = false, lo = i > 0 ? w.stops[i - 1][0] + 0.01 : 0, hi = i < w.stops.length - 1 ? w.stops[i + 1][0] - 0.01 : 1;
        drag(function (m) {
          var p1 = pt(m); if (Math.abs(p1.x - p0.x) + Math.abs(p1.y - p0.y) < 3 / Z && !moved) return; moved = true; var q = toLocal(e, p1);
          if (end) {
            var other = i === 0 ? { x: l.x1, y: l.y1 } : { x: l.x0, y: l.y0 };
            if (m.shiftKey) { var dx = q.x - other.x, dy = q.y - other.y, r = Math.sqrt(dx * dx + dy * dy), an = Math.round(Math.atan2(dy, dx) / (Math.PI / 12)) * Math.PI / 12; q = { x: other.x + Math.cos(an) * r, y: other.y + Math.sin(an) * r }; }
            var f = [q.x / e.w, q.y / e.h]; if (g.kind === 'radial' && i === 0) { w.p0 = f; w.p1 = [g.p1[0] + (f[0] - g.p0[0]), g.p1[1] + (f[1] - g.p0[1])]; } else if (i === 0) w.p0 = f; else w.p1 = f;
            var L2 = gline(w, e); w.a = Math.round(((Math.atan2(L2.x1 - L2.x0, -(L2.y1 - L2.y0)) * 180 / Math.PI) % 360 + 360) % 360);
          } else { var ux = l.x1 - l.x0, uy = l.y1 - l.y0; w.stops[i][0] = +clamp(((q.x - l.x0) * ux + (q.y - l.y0) * uy) / (ux * ux + uy * uy || 1), lo, hi).toFixed(3); }
          gapply(w, true);
        }, function () {
          if (moved) { gapply(w, false); if (openMenu && gradEdit) { /* the menu list is rebuilt by its own refresh */ } if (gradRefresh) gradRefresh(); return; }
          var nn = $('over').querySelector('.gn[data-i="' + i + '"]'); if (!nn) return;
          var pm = colorDialog(w.stops[i][1], function (v, ok) { w.stops[i][1] = v; gnorm(w); gapply(w, !ok); if (gradRefresh) gradRefresh(); }, 'Stop color', nn);
          if (!end) { var rm = el('button', 'btn', 'Remove this stop'); rm.type = 'button'; rm.style.marginTop = '10px'; rm.addEventListener('click', function () { w.stops.splice(i, 1); gnorm(w); closeColorPop(); gapply(w, false); if (gradRefresh) gradRefresh(); }); pm.appendChild(rm); }
        });
      });
      n.addEventListener('dblclick', function (ev) { if (end) return; ev.stopPropagation(); var w = gcopy(g); w.stops.splice(i, 1); gnorm(w); gapply(w, false); if (gradRefresh) gradRefresh(); });
      box.appendChild(n);
    });
    o.appendChild(box);
  }
  var gradRefresh = null;
  /* ---------- pattern fills: a small tile (stripes, dots, grid, or anything a style needs) repeated over the shape ---------- */
  var PAT = { stripes: { name: 'Stripes', tw: 18, th: 18, rot: 45 }, dots: { name: 'Dots', tw: 20, th: 20, rot: 0 }, grid: { name: 'Grid', tw: 24, th: 24, rot: 0 }, checker: { name: 'Checker', tw: 32, th: 32, rot: 0 } };
  function patTile(pp, tw, th) {
    var c1 = pp.c1 || '#ff8a1f', c2 = pp.grad ? (pp.c2 || '#7c5cff') : c1, none = 'rgba(0,0,0,0)', line = function (a, w) { return { a: a, c1: c1, c2: none, stops: [[0, c1], [w, c2], [w, none], [1, none]] }; }, out;
    if (pp.name === 'dots') out = [{ kind: 'radial', a: 135, c1: c1, c2: none, rr: 1, p0: [0.5, 0.5], p1: [0.8, 0.5], stops: [[0, c1], [0.94, c2], [1, none]] }];
    else if (pp.name === 'grid') out = [line(90, 0.1), line(180, 0.1)];
    else if (pp.name === 'checker') out = [{ chk: 1, c1: c1, c2: pp.grad ? c2 : none }];
    else out = [line(90, 0.5)];
    if (pp.bg && pp.bg !== 'none') out.push(pp.bg); return out;
  }
  function makePattern(name, c1, old) {
    var P0 = PAT[name] || PAT.stripes, pp = { name: name, c1: c1 || '#ff8a1f', c2: '#7c5cff', grad: false, bg: '#ffffff' };
    var f = { kind: 'pattern', tw: P0.tw, th: P0.th, ox: 0, oy: 0, rot: P0.rot, pp: pp }; f.tile = patTile(pp, f.tw, f.th); return f;
  }
  function firstColor(g) { if (!g) return '#ff8a1f'; if (typeof g === 'string') return g; if (g.kind === 'pattern') return (g.pp && g.pp.c1) || '#ff8a1f'; return g.c1 || '#ff8a1f'; }
  function kindButtons(m, c, on, key, e0) {
    var row = el('div', 'gkind'), cur0 = c.kind === 'pattern' ? 'pattern' : c.kind === 'radial' ? 'radial' : 'linear';
    [['linear', 'Linear', 'gradlinear'], ['radial', 'Radial', 'gradradial'], ['pattern', 'Pattern', 'gradpattern']].filter(function (k) { return !(k[0] === 'pattern' && String(key).indexOf('.') > 0); }).forEach(function (k) {
      var b = el('button', cur0 === k[0] ? 'on' : '', ico(k[2]) + '<span>' + k[1] + '</span>'); b.type = 'button';
      b.addEventListener('click', function () {
        var ee = e0 ? (E(e0.id) || e0) : null, cur = (ee && typeof gget(ee, key) === 'object' && gget(ee, key)) ? gcopy(gget(ee, key)) : gcopy(c), kind = cur.kind === 'pattern' ? 'pattern' : cur.kind === 'radial' ? 'radial' : 'linear'; if (kind === k[0]) return;
        var col = firstColor(cur), nxt;
        if (k[0] === 'pattern') nxt = makePattern('stripes', col);
        else if (kind === 'pattern') { nxt = { a: 135, c1: col, c2: '#00d4ff', stops: [[0, col], [1, '#00d4ff']] }; if (k[0] === 'radial') { nxt.kind = 'radial'; nxt.rr = 1; } if (ee) gensure(nxt, ee); }
        else { nxt = cur; if (k[0] === 'radial') { nxt.kind = 'radial'; nxt.rr = 1; } else { delete nxt.kind; delete nxt.rr; } delete nxt.p0; delete nxt.p1; if (ee) gensure(nxt, ee); gnorm(nxt); }
        on(gcopy(nxt), false); m.textContent = ''; gradRows(m, nxt, on, key);
      });
      row.appendChild(b);
    });
    return row;
  }
  var patTab = 'fg';
  function patternRows(m, c, on, key, e0) {
    var pp = c.pp, apply = function (ok, redo, keep) { if (!keep && e0 && E(e0.id)) { var lv = gget(E(e0.id), key); if (lv && lv.kind === 'pattern') { if (lv.fg) c.fg = lv.fg; else delete c.fg; if (lv.bgg) c.bgg = lv.bgg; else delete c.bgg; } } if (pp) c.tile = patTile(pp, c.tw, c.th); c.pp = pp; on(gcopy(c), ok); if (redo) { m.textContent = ''; gradRows(m, c, on, key); } };
    m.appendChild(kindButtons(m, c, on, key, e0));
    if (pp) {
      var pr = el('div', 'gkind'); Object.keys(PAT).forEach(function (k) { var b = el('button', pp.name === k ? 'on' : '', '<span>' + PAT[k].name + '</span>'); b.type = 'button'; b.addEventListener('click', function () { var P0 = PAT[k]; pp.name = k; c.tw = P0.tw; c.th = P0.th; c.rot = P0.rot; apply(false, true); }); pr.appendChild(b); }); m.appendChild(pr);
      var sw = function (label, prop) { var r = el('div', 'row gs'), b = el('button', 'cswatch'); b.type = 'button'; b.style.background = pp[prop] === 'none' ? 'transparent' : pp[prop]; b.title = label; b.addEventListener('click', function () { var pm = colorDialog(pp[prop] === 'none' ? '#ffffff' : pp[prop], function (v, ok) { pp[prop] = v; b.style.background = (window.PallyPicker ? PallyPicker.paint(v) : v); apply(!ok); }, label, b); }); r.appendChild(b); r.appendChild(el('span', 'gpos', label)); if (prop === 'bg') { var nb = el('button', 'btn', 'None'); nb.type = 'button'; nb.addEventListener('click', function () { pp.bg = 'none'; apply(false, true); }); r.appendChild(nb); } m.appendChild(r); };
      /* the shapes and the background each get their own color or gradient; a gradient flows smoothly across the whole picture (with stops and dots on it), and the pattern cuts it into shapes */
      var tabs = el('div', 'gkind'), part = patTab === 'bg' ? 'bg' : 'fg', gkey = part === 'bg' ? 'bgg' : 'fg', solidKey = part === 'bg' ? 'bg' : 'c1';
      [['fg', 'Shapes'], ['bg', 'Background']].forEach(function (t) { var b = el('button', part === t[0] ? 'on' : '', '<span>' + t[1] + '</span>'); b.type = 'button'; b.addEventListener('click', function () { patTab = t[0]; m.textContent = ''; gradRows(m, c, on, key); }); tabs.appendChild(b); }); m.appendChild(tabs);
      var isG = !!c[gkey], gl = el('label', 'row gs'); gl.innerHTML = '<input type="checkbox"' + (isG ? ' checked' : '') + '><span class="gpos">Gradient (with stops)</span>';
      gl.querySelector('input').addEventListener('change', function (ev) {
        if (ev.target.checked) { var c1 = pp[solidKey] && pp[solidKey] !== 'none' ? pp[solidKey] : '#ffffff', g0 = { a: 135, c1: c1, c2: part === 'bg' ? '#bfe9ff' : '#7c5cff', stops: [[0, c1], [1, part === 'bg' ? '#bfe9ff' : '#7c5cff']] }; if (e0) gensure(g0, E(e0.id) || e0); c[gkey] = g0; } else delete c[gkey];
        apply(false, true, true);
      });
      m.appendChild(gl);
      if (isG) { var sub = el('div', 'fxsub'); m.appendChild(sub); gradRows(sub, c[gkey], function (v, ok) { c[gkey] = v; apply(ok, false, true); }, 'fill.' + gkey); }
      else { gradEdit = null; sw(part === 'bg' ? 'Background' : 'Pattern color', solidKey); }
    } else m.appendChild(el('p', 'ghint', 'This pattern came from a style, so its tile is shown as it is. Pick Stripes, Dots, Grid or Checker above to make your own!'));
    slider(m, 'Tile width', 4, 200, 1, Math.round(c.tw), function (v, ok) { c.tw = v; apply(ok); }); slider(m, 'Tile height', 4, 200, 1, Math.round(c.th), function (v, ok) { c.th = v; apply(ok); });
    slider(m, 'Turn', 0, 180, 1, Math.round(c.rot || 0), function (v, ok) { c.rot = v; apply(ok); }, function (v) { return v + '°'; }); slider(m, 'Move across', 0, 200, 1, Math.round(c.ox || 0), function (v, ok) { c.ox = v; apply(ok); }); slider(m, 'Move down', 0, 200, 1, Math.round(c.oy || 0), function (v, ok) { c.oy = v; apply(ok); });
    apply(true);
  }
  function gradRows(m, c, on, key) {
    var e0 = selEls()[0]; if (c.kind === 'pattern') { gradEdit = null; patternRows(m, c, on, key, e0); return; } gnorm(c); if (e0) gensure(c, e0); gradEdit = e0 ? { id: e0.id, key: key } : null;
    var kindRow = kindButtons(m, c, on, key, e0); m.appendChild(kindRow);
    var list = el('div', 'gstops'), tools = el('div', 'gtools');
    var now = function () { var v = e0 && E(e0.id) ? gget(E(e0.id), key) : null; return v && typeof v === 'object' && v.kind !== 'pattern' ? v : c; };
    var apply = function (ok) { gnorm(c); on(gcopy(c), ok); };
    var pre = PL.gradPresets(now, function (stops) { c = gcopy(now()); c.stops = stops; apply(true); build(); }); m.appendChild(pre.node); m.appendChild(list);   // a preset changes the colors only
    var build = function () {
      list.textContent = ''; c = (e0 && E(e0.id) && typeof gget(E(e0.id), key) === 'object') ? gcopy(gget(E(e0.id), key)) : c; gnorm(c); if (e0) gensure(c, E(e0.id) || e0);
      c.stops.forEach(function (s, i) {
        var end = i === 0 || i === c.stops.length - 1, r = el('div', 'row gs'), sw = el('button', 'cswatch'), num = el('input'), rm = el('button', 'gx', ico('close'));
        sw.type = 'button'; sw.style.background = (window.PallyPicker ? PallyPicker.paint(s[1]) : s[1]); sw.dataset.v = s[1]; sw.title = 'Stop color';
        sw.addEventListener('click', function () { if (colorPopEl && colorPopEl._for === sw) { closeColorPop(); return; } var pm = colorDialog(sw.dataset.v, function (v, ok) { sw.dataset.v = v; sw.style.background = (window.PallyPicker ? PallyPicker.paint(v) : v); c.stops[i][1] = v; apply(ok); }, 'Stop ' + (i + 1), sw); pm._for = sw; });
        num.type = 'number'; num.min = 0; num.max = 100; num.value = Math.round(s[0] * 100); num.disabled = end; num.title = 'Where along the line, in percent';
        num.addEventListener('change', function () { var lo = i > 0 ? c.stops[i - 1][0] * 100 + 1 : 0, hi = i < c.stops.length - 1 ? c.stops[i + 1][0] * 100 - 1 : 100; c.stops[i][0] = clamp(+num.value || 0, lo, hi) / 100; apply(true); build(); });
        rm.type = 'button'; rm.title = 'Remove this stop'; rm.disabled = end; rm.addEventListener('click', function () { c.stops.splice(i, 1); apply(true); build(); });
        r.appendChild(sw); r.appendChild(el('span', 'gpos', end ? (c.kind === 'radial' ? (i === 0 ? 'Center' : 'Edge') : (i === 0 ? 'Start' : 'End')) : 'Stop')); r.appendChild(num); r.appendChild(el('span', 'gpc', '%')); r.appendChild(rm); list.appendChild(r);
      });
      tools.textContent = '';
      var add = el('button', 'btn', '+ Add a stop'); add.type = 'button'; add.addEventListener('click', function () { var best = 0, bi = 0; for (var k = 0; k < c.stops.length - 1; k++) if (c.stops[k + 1][0] - c.stops[k][0] > best) { best = c.stops[k + 1][0] - c.stops[k][0]; bi = k; } var t = (c.stops[bi][0] + c.stops[bi + 1][0]) / 2; c.stops.splice(bi + 1, 0, [+t.toFixed(3), gcolorAt(c, t)]); apply(true); build(); });
      var rev = el('button', 'btn', 'Reverse'); rev.type = 'button'; rev.addEventListener('click', function () { c.stops = c.stops.map(function (s) { return [+(1 - s[0]).toFixed(3), s[1]]; }).reverse(); apply(true); build(); });
      var rst = el('button', 'btn', 'Reset line'); rst.type = 'button'; rst.title = 'Put the line back across the middle of the picture'; rst.addEventListener('click', function () { delete c.p0; delete c.p1; if (e0) gensure(c, E(e0.id) || e0); apply(true); build(); });
      tools.appendChild(add); tools.appendChild(rev); tools.appendChild(rst);
      pre.mark(); var pr = m.closest('.menu'); if (pr) { var bx = pr.getBoundingClientRect(); if (bx.bottom > innerHeight - 8) pr.style.top = Math.max(8, innerHeight - 8 - bx.height) + 'px'; }
    };
    build(); m.appendChild(tools); gradRefresh = function () { if (document.body.contains(m)) build(); };
    if (c.kind === 'radial') { slider(m, 'Height', 5, 300, 5, Math.round((c.rr > 0 ? c.rr : 1) * 100), function (v, ok) { var ee = E(e0.id) || e0; c = (typeof gget(ee, key) === 'object') ? gcopy(gget(ee, key)) : c; c.rr = v / 100; apply(ok); }, function (v) { return v + '%'; }); } else {
        var ang = slider(m, 'Angle', 0, 360, 5, e0 ? gangle(c, E(e0.id) || e0) : c.a, function (v, ok) { var ee = E(e0.id) || e0; c = (typeof gget(ee, key) === 'object') ? gcopy(gget(ee, key)) : c; gensure(c, ee); var l = gline(c, ee), mx = (l.x0 + l.x1) / 2, my = (l.y0 + l.y1) / 2, len = Math.sqrt(Math.pow(l.x1 - l.x0, 2) + Math.pow(l.y1 - l.y0, 2)) / 2, r = rad(v), dx = Math.sin(r) * len, dy = -Math.cos(r) * len; c.p0 = [(mx - dx) / ee.w, (my - dy) / ee.h]; c.p1 = [(mx + dx) / ee.w, (my + dy) / ee.h]; c.a = v; apply(ok); }, function (v) { return v + '°'; });
    }
    m.appendChild(el('p', 'ghint', c.kind === 'radial' ? 'Drag the center dot to move it, the edge dot to resize or turn it, and the square to make it taller or flatter. Click the line to add a stop!' : 'Drag the dots on the picture. Click the line to add a stop. Drag an end dot farther away to stretch the gradient, or hold Shift to snap its angle.'));
    apply(true);   // opening the menu makes it a gradient with its nodes on the picture
  }

  // ---------- a gradient as the page background: the same presets, with a kind, an angle and a flip ----------
  window.PallyBgPop = function (btn) {
    popFor(btn, function (m) {
      var b0 = pg().bg || {}, g = b0.t === 'grad' ? gcopy(b0) : { t: 'grad', a: 135, c1: '#7c5cff', c2: '#00d4ff' }; g.t = 'grad';
      var put = function (ok) { gnorm(g); pg().bg = gcopy(g); drawPage(); if (ok) { commit(); drawBar(); if (window.PallyInspector) PallyInspector.render(); } }, isG = function () { return (pg().bg || {}).t === 'grad'; };
      var draw = function () {
        m.textContent = ''; var row = el('div', 'gkind'), rad0 = g.kind === 'radial';
        [['', 'Linear', 'gradlinear'], ['radial', 'Radial', 'gradradial']].forEach(function (k) { var on = (g.kind || '') === k[0], b = el('button', on ? 'on' : '', ico(k[2]) + '<span>' + k[1] + '</span>'); b.type = 'button'; b.addEventListener('click', function () { if (k[0]) { g.kind = 'radial'; g.rr = 1; } else { delete g.kind; delete g.rr; } delete g.p0; delete g.p1; if (!isFinite(g.a)) g.a = 135; if (isG()) put(true); draw(); }); row.appendChild(b); });
        m.appendChild(row); var pre = PL.gradPresets(function () { return isG() ? g : { kind: g.kind }; }, function (stops) { g.stops = stops; put(true); }); m.appendChild(pre.node);
        if (!rad0) slider(m, 'Angle', 0, 360, 5, g.p0 && g.p1 ? gangle(g, pg()) : g.a || 0, function (v, ok) { delete g.p0; delete g.p1; g.a = v; put(ok); }, function (v) { return v + '°'; });
        var t = el('div', 'gtools'), rev = el('button', 'btn', 'Reverse'); rev.type = 'button'; rev.addEventListener('click', function () { g.stops = PL.gradStops(g).map(function (s) { return [+(1 - s[0]).toFixed(3), s[1]]; }).reverse(); put(true); pre.mark(); }); t.appendChild(rev); m.appendChild(t);
      };
      draw();
    });
  };

  // ---------- the left toolbar ----------
  function drawRail() { var r = $('rail'); r.textContent = ''; if (window.PallyRail) window.PallyRail(r); }
  function renderLayers() {
    var box = $('layers'); if (!box) return; box.textContent = ''; var p = pg();
    if (!p.els.length) box.appendChild(el('p', '', '<span style="color:var(--dim)">Nothing on this page yet.</span>'));
    p.els.slice().reverse().forEach(function (e) { var r = el('div', 'layer' + (sel.indexOf(e.id) >= 0 ? ' on' : '')), th = el('span', 'thumb', e.type === 'text' ? 'T' : e.type === 'image' ? '' : ''); if (e.type === 'image' && IMG[e.img]) th.innerHTML = '<img alt="" src="' + IMG[e.img] + '" style="width:100%;height:100%;object-fit:cover;border-radius:6px">'; if (e.type === 'shape') th.innerHTML = '<svg viewBox="0 0 24 24" width="18" height="18"><path d="' + PL.SHAPES[e.shape].d(20, 20, 4) + '" transform="translate(2 2)" fill="' + (typeof e.fill === 'string' ? e.fill : (e.fill && e.fill.c1) || '#7c5cff') + '"/></svg>';
      var nm = el('span', 'nm', esc(e.type === 'text' ? e.text.slice(0, 28) : e.type === 'image' ? 'Picture' : e.type === 'chip' ? (e.name || 'Chip') : (PL.SHAPES[e.shape] || { name: 'Shape' }).name)); nm.addEventListener('click', function (ev) { sel = ev.shiftKey ? sel.concat(e.id) : [e.id]; drawSel(); drawBar(); renderLayers(); });
      var eye = el('button', 'ib sm', ico(e.hidden ? 'eyeoff' : 'eye')); eye.type = 'button'; eye.title = 'Show or hide'; eye.addEventListener('click', function () { e.hidden = !e.hidden; drawPage(); drawSel(); renderLayers(); commit(); });
      var lk = el('button', 'ib sm' + (e.locked ? ' on' : ''), ico(e.locked ? 'lock' : 'unlock')); lk.type = 'button'; lk.title = 'Lock'; lk.addEventListener('click', function () { e.locked = !e.locked; drawPage(); drawSel(); renderLayers(); commit(); });
      r.append(th, nm, eye, lk); box.appendChild(r); });
  }
  // ---------- pages strip ----------
  var thumbCache = {};
  async function drawPages() {
    var f = $('pages'), keep = f.scrollLeft; f.textContent = '';
    doc.pages.forEach(function (p, i) { var b = el('button', 'pg' + (i === doc.cur ? ' on' : '')); b.type = 'button'; b.title = 'Page ' + (i + 1); var cv = document.createElement('canvas'); cv.width = 10; cv.height = 10; b.appendChild(cv); b.appendChild(el('span', 'n', String(i + 1)));
      var dp = el('button', 'x dup', ico('copy')); dp.type = 'button'; dp.title = 'Duplicate this page'; dp.addEventListener('click', function (ev) { ev.stopPropagation(); dupPage(i); }); b.appendChild(dp);
      if (doc.pages.length > 1) { var x = el('button', 'x', ico('close')); x.type = 'button'; x.title = 'Delete this page'; x.addEventListener('click', function (ev) { ev.stopPropagation(); delPage(i); }); b.appendChild(x); }
      b.addEventListener('click', function () { gotoPage(i); }); f.appendChild(b);
      var wp0 = wbCrop(p); PL.renderPage(wp0, Math.min(150 / wp0.w, 84 / wp0.h) * 1.6, imgSrc).then(function (c) { cv.width = c.width; cv.height = c.height; cv.getContext('2d').drawImage(c, 0, 0); }); });
    var a = el('button', 'addpg', ico('plus')); a.type = 'button'; a.title = 'Add a page'; a.addEventListener('click', addPage); f.appendChild(a); f.scrollLeft = keep;
  }
  function gotoPage(i) { doc.cur = i; sel = []; drawPage(); drawSel(); drawBar(); renderLayers(); fit(); drawPages(); }
  function addPage() { var p = pg(), n = PL.page(p.w, p.h, JSON.parse(JSON.stringify(p.bg))); if (p.sl) n.sl = true; doc.pages.splice(doc.cur + 1, 0, n); doc.cur++; sel = []; commitAll(); }
  function delPage(i) { if (doc.pages.length < 2) return; doc.pages.splice(i, 1); doc.cur = clamp(doc.cur, 0, doc.pages.length - 1); sel = []; commitAll(); }
  function commitAll() { drawPage(); drawSel(); drawBar(); renderLayers(); fit(); commit(); drawPages(); }

  // ---------- dialogs: new design / resize ----------
  function dialog(build) { var back = el('div', 'dlg-back'), d = el('div', 'dlg'); back.appendChild(d); build(d, function () { back.remove(); }); back.addEventListener('pointerdown', function (e) { if (e.target === back) back.remove(); }); document.body.appendChild(back); return back; }
  function sizeDialog(isNew) {
    dialog(function (d, close) {
      d.innerHTML = '<h2>' + (isNew ? 'What will you design?' : 'Resize the page') + '</h2><p>' + (isNew ? 'Pick a size to start, or a template from the left afterwards.' : 'Pick a new size. Nothing gets stretched: the page grows or shrinks from its bottom right corner.') + '</p>';
      var g = el('div', 'sizes'); PL.SIZES.forEach(function (s) { var b = el('button', '', '<b>' + s[0] + '</b><small>' + s[1] + ' x ' + s[2] + ' px</small>'); b.type = 'button'; b.addEventListener('click', function () { applySize(s[1], s[2], isNew); close(); }); g.appendChild(b); }); d.appendChild(g);
      var r = el('div', 'row', '<span style="color:var(--dim)">Custom</span>'), w = el('input'), h = el('input'); w.type = h.type = 'number'; w.value = pg().w; h.value = pg().h; w.min = h.min = 50; w.max = h.max = 8000; var go = el('button', 'btn pri', isNew ? 'Create' : 'Resize'); go.type = 'button'; go.addEventListener('click', function () { applySize(clamp(+w.value || 1080, 50, 8000), clamp(+h.value || 1080, 50, 8000), isNew); close(); }); r.append(w, el('span', '', 'x'), h, go); d.appendChild(r);
      if (isNew) { var tp = el('div', 'row'); var rs = el('button', 'btn', 'Open a saved design'); rs.type = 'button'; rs.addEventListener('click', function () { close(); $('openfile').click(); }); tp.appendChild(rs); d.appendChild(tp); }
    });
  }
  function applySize(w, h, fresh) { var p = pg(); if (fresh) { hideHome(); curId = PL.uid(); designOpened(); doc.name = 'Untitled design'; $('title').value = doc.name; IMG = {}; uploads = []; doc.pages = [PL.page(w, h)]; doc.cur = 0; } else { /* only the page changes: the top left corner and everything on it stay put, so longer means more room on the right */ p.w = w; p.h = h; } sel = []; var sc = $('scroll'), keep = fresh ? null : [Z, sc.scrollLeft, sc.scrollTop]; commitAll(); if (keep) { Z = keep[0]; layoutPage(); sc.scrollLeft = keep[1]; sc.scrollTop = keep[2]; drawSel(); } }

  // ---------- download, open ----------
  function download(kind) {
    var base = (doc.name || 'design').replace(/[^\w -]+/g, '').trim() || 'design';
    if (kind === 'json') { var blob = new Blob([JSON.stringify({ format: 'pally', version: 1, doc: doc, IMG: usedImages(), uploads: [], fonts: RadiiFonts.used(fontNames()) })], { type: 'application/json' }); save2(blob, base + '.pally'); return; }
    if (kind === 'pdf') { printPdf(); return; }
    if (kind === 'svg' || kind === 'svgt') { if (!window.PallySVGOut) return; PallySVGOut.make(wbCrop(pg()), { bg: kind === 'svg', imgSrc: imgSrc }).then(function (s) { save2(new Blob([s], { type: 'image/svg+xml' }), base + (doc.pages.length > 1 ? '-' + (doc.cur + 1) : '') + (kind === 'svgt' ? '-transparent' : '') + '.svg'); }).catch(function (x) { toast('That did not work: ' + (x.message || x)); }); return; }
    var tr = kind === 'pngt' || kind === 'pngt2', scale = kind === 'png2' || kind === 'pngt2' ? 2 : 1, mime = kind === 'jpg' ? 'image/jpeg' : 'image/png';
    PL.renderPage(tr ? Object.assign({}, wbCrop(pg()), { bg: { t: 'solid', c: 'rgba(0,0,0,0)' } }) : wbCrop(pg()), scale, imgSrc).then(function (cv) { if (kind === 'jpg') { var c2 = document.createElement('canvas'); c2.width = cv.width; c2.height = cv.height; var x = c2.getContext('2d'); x.fillStyle = pg().wb ? wbColor() : '#fff'; x.fillRect(0, 0, c2.width, c2.height); x.drawImage(cv, 0, 0); cv = c2; } cv.toBlob(function (b) { save2(b, base + (doc.pages.length > 1 ? '-' + (doc.cur + 1) : '') + (tr ? '-transparent' : '') + (kind === 'jpg' ? '.jpg' : '.png')); }, mime, 0.92); });
  }
  function usedImages() { var o = {}; doc.pages.forEach(function (p) { p.els.forEach(function (e) { if (e.type === 'image' && IMG[e.img]) o[e.img] = IMG[e.img]; if (e.type === 'image' && e.orig && IMG[e.orig]) o[e.orig] = IMG[e.orig]; }); }); return o; }
  function save2(blob, name) { var a = el('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1500); toast('Downloaded ' + name + '!'); }
  async function printPdf() { var w = window.open('', '_blank'); if (!w) { toast('Allow pop-ups to print or save as PDF.'); return; } var imgs = []; for (var i = 0; i < doc.pages.length; i++) { var wp = wbCrop(doc.pages[i]), cv = await PL.renderPage(wp, 1.5, imgSrc); imgs.push([cv.toDataURL('image/png'), wp.w, wp.h]); } w.document.write('<!doctype html><title>' + esc(doc.name) + '</title><style>@page{margin:0;size:' + imgs[0][1] + 'px ' + imgs[0][2] + 'px}body{margin:0}img{display:block;width:' + imgs[0][1] + 'px;height:' + imgs[0][2] + 'px;page-break-after:always}</style>' + imgs.map(function (m) { return '<img src="' + m[0] + '">'; }).join('')); w.document.close(); setTimeout(function () { w.focus(); w.print(); }, 500); }
  function openFile(f) { var fr = new FileReader(); fr.onload = function () { try { var o = JSON.parse(fr.result); if (!o || (o.format !== 'pally' && o.format !== 'palette')) throw new Error('not a design'); if (o.fonts) RadiiFonts.adopt(o.fonts); curId = PL.uid(); designOpened(); hideHome(); doc = o.doc; IMG = o.IMG || {}; uploads = []; doc.cur = 0; sel = []; $('title').value = doc.name; Object.keys(IMG).forEach(function (k) { PL.loadImg(k, IMG[k]); }); hist = []; hpos = -1; commitAll(); toast('Opened ' + doc.name + '!'); } catch (e) { toast('That file is not a Palette design.'); } }; fr.readAsText(f); }

  // ---------- wiring ----------
  $('undo').addEventListener('click', undo); $('redo').addEventListener('click', redo); $('resize').addEventListener('click', function () { sizeDialog(false); });
  $('open').addEventListener('click', function () { $('openfile').click(); }); $('openfile').addEventListener('change', function (e) { if (e.target.files[0]) openFile(e.target.files[0]); e.target.value = ''; });
  $('download').addEventListener('click', function (e) { menuFor(e.currentTarget, [{ sub: 'This page' }, { label: 'Picture (PNG)', icon: 'download', run: function () { download('png'); } }, { label: 'Large picture (PNG, 2x)', icon: 'download', run: function () { download('png2'); } }, { label: 'No background (transparent PNG)', icon: 'download', run: function () { download('pngt'); } }, { label: 'No background, large (PNG, 2x)', icon: 'download', run: function () { download('pngt2'); } }, { label: 'Photo (JPG)', icon: 'download', run: function () { download('jpg'); } }, { label: 'Vector (SVG)', icon: 'download', run: function () { download('svg'); } }, { label: 'Vector, no background (SVG)', icon: 'download', run: function () { download('svgt'); } }, '-', { label: 'Interactive website (.html)', icon: 'download', run: function () { if (window.PallyProto) PallyProto.exportHtml(); } }, { label: 'All pages as PDF', icon: 'download', run: function () { download('pdf'); } }, { label: 'Design file (.palette)', icon: 'download', run: function () { download('json'); } }]); });
  $('title').addEventListener('input', function (e) { doc.name = e.target.value; clearTimeout(saveT); saveT = setTimeout(save, 600); }); $('title').addEventListener('change', commit);
  $('file').addEventListener('change', function (e) { [].forEach.call(e.target.files, function (f) { readImage(f); }); e.target.value = ''; });
  $('zin').addEventListener('click', function () { setZoom(Z * 1.15); }); $('zout').addEventListener('click', function () { setZoom(Z / 1.15); }); $('zoom').addEventListener('input', function (e) { setZoom(+e.target.value / 100); }); $('fit').addEventListener('click', fit);
  document.addEventListener('paste', function (e) { var items = (e.clipboardData || {}).items || []; var any = false; [].forEach.call(items, function (it) { if (it.kind === 'file' && /^image\//.test(it.type)) { any = true; readImage(it.getAsFile()); } }); if (any) e.preventDefault(); });
  $('scroll').addEventListener('dragover', function (e) { e.preventDefault(); }); $('scroll').addEventListener('drop', function (e) { e.preventDefault(); var at = pt(e); [].forEach.call(e.dataTransfer.files, function (f) { if (/^image\//.test(f.type)) readImage(f, at); }); });
  document.addEventListener('keydown', function (e) {
    var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return; var mod = e.ctrlKey || e.metaKey, k = e.key.toLowerCase();
    if (mod && k === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); } else if (mod && k === 'y') { e.preventDefault(); redo(); } else if (mod && k === 'c') { copy(); } else if (mod && k === 'v' && e.shiftKey) { e.preventDefault(); pasteStyle(); } else if (mod && k === 'v') { if (clip.length) { e.preventDefault(); paste(); } } else if (mod && k === 'x') { copy(); del(); } else if (mod && k === 'd') { e.preventDefault(); dup(); } else if (mod && k === 'g') { e.preventDefault(); e.shiftKey ? ungroup() : group(); } else if (mod && k === 'a') { e.preventDefault(); sel = pg().els.filter(function (x) { return !x.hidden; }).map(function (x) { return x.id; }); drawSel(); drawBar(); renderLayers(); }
    else if (k === 'delete' || k === 'backspace') { if (sel.length) { e.preventDefault(); del(); } } else if (k === 'escape') { sel = []; drawSel(); drawBar(); renderLayers(); closeMenu(); } else if (mod && k === ']') { e.preventDefault(); order(e.shiftKey ? 'front' : 'up'); } else if (mod && k === '[') { e.preventDefault(); order(e.shiftKey ? 'back' : 'down'); }
    else if (k.indexOf('arrow') === 0 && sel.length) { e.preventDefault(); var d = e.shiftKey ? 10 : 1; selEls().forEach(function (x) { if (x.locked) return; if (k === 'arrowleft') x.x -= d; if (k === 'arrowright') x.x += d; if (k === 'arrowup') x.y -= d; if (k === 'arrowdown') x.y += d; redrawOne(x); }); drawSel(); clearTimeout(nudgeT); nudgeT = setTimeout(commit, 400); }
  });
  var nudgeT = 0;
  window.addEventListener('resize', function () { layoutPage(); drawSel(); });
  function renderAll() { drawRail(); drawPage(); drawSel(); drawBar(); drawPages(); }
  window.Palette = { unit: function () { return U(); }, curId: function () { return curId; }, openDoc: function (d, img) { curId = PL.uid(); designOpened(); doc = d; IMG = img || {}; uploads = []; Object.keys(IMG).forEach(function (k) { PL.loadImg(k, IMG[k]); }); sel = []; hist = []; hpos = -1; $('title').value = doc.name || ''; hideHome(); commitAll(); fit(); }, setZoom: function (z) { setZoom(z); }, getZoom: function () { return Z; }, newWhiteboard: newWhiteboard, newSlides: newSlides, setDoc: function (d, img) { doc = d; IMG = img || {}; uploads = []; Object.keys(IMG).forEach(function (k) { PL.loadImg(k, IMG[k]); }); sel = []; hist = [snap()]; hpos = 0; $('title').value = doc.name || ''; hideHome(); renderAll(); fit(); }, redrawQuiet: function () { drawPage(); drawSel(); renderLayers(); drawPages(); }, doc: function () { return doc; }, IMG: function () { return IMG; }, sel: function () { return sel; }, select: function (ids) { sel = ids; drawSel(); drawBar(); renderLayers(); }, addText: addText, addShape: addShape, addEl: addEl, undo: undo, redo: redo, commit: commit, fit: fit, drawPage: drawPage, download: download, setProps: setProps, render: renderAll, applySize: applySize };
  window.Palette.ico = ico; window.Palette.removeBg = removeBg; window.Palette.restoreOriginal = restoreOriginal;
  // ---------- Home: the first screen (create, search, templates, your designs) ----------
  ICON.home = '<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>'; ICON.folder = '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>'; ICON.fontA = '<path d="M5 19l5-14 5 14M7 14h6M17 9h3M18.5 9v10"/>'; ICON.search = '<circle cx="11" cy="11" r="6.5"/><path d="M20 20l-4.2-4.2"/>'; ICON.x = '<path d="M6 6l12 12M18 6L6 18"/>';
  var homeView = 'home', homeQ = '', homeFresh = true, homeSelecting = false, homeSel = {};
  function ago(t) { var s = Math.max(1, (Date.now() - t) / 1000); if (s < 60) return 'just now'; if (s < 3600) return Math.round(s / 60) + ' min ago'; if (s < 86400) return Math.round(s / 3600) + ' h ago'; return Math.round(s / 86400) + ' d ago'; }
  // a size tile: a detailed little picture of the design (see create.js), its name and its size
  var KIND_ICON = { ig: 'heart', igstory: 'heart', tiktok: 'heart', pin: 'heart', xpost: 'heart', fb: 'heart', fbcover: 'heart', yt: 'copy', ytbanner: 'copy', pres: 'present', photo: 'camera', poster: 'text', flyer: 'text', card: 'text', postcard: 'text', a4: 'text', resume: 'text', cover: 'text' };
  function typeTile(s, i, kind) {
    var b = el('button', 'ht');
    b.type = 'button'; b.title = s[0] + ' (' + s[1] + ' x ' + s[2] + ' px)'; b.innerHTML = '<span class="hti"><span class="rat" style="aspect-ratio:' + s[1] + '/' + s[2] + '">' + ico(KIND_ICON[kind] || 'image') + '</span></span><b>' + esc(s[0]) + '</b><small>' + s[1] + ' × ' + s[2] + ' px</small>';
    b.addEventListener('click', function () { newDesign(s[1], s[2]); }); return b;
  }
  // start from one of your pictures: the page takes the picture's shape and the picture fills it
  function pickPhoto() {
    var inp = document.createElement('input'); inp.type = 'file'; inp.accept = 'image/*';
    inp.addEventListener('change', function () {
      var f = inp.files[0]; if (!f) return; var url = URL.createObjectURL(f), im = new Image();
      im.onload = function () {
        var k = Math.min(1, 4000 / Math.max(im.width, im.height)), w = Math.max(50, Math.round(im.width * k)), h = Math.max(50, Math.round(im.height * k)); URL.revokeObjectURL(url);
        applySize(w, h, true);
        readImage(f).then(function () { var p = pg(), e = p.els[p.els.length - 1]; if (e && e.type === 'image') { e.x = 0; e.y = 0; e.w = p.w; e.h = p.h; } hist = [snap()]; hpos = 0; renderAll(); fit(); changed(); });
      };
      im.onerror = function () { URL.revokeObjectURL(url); alert('That file could not be opened as a picture.'); }; im.src = url;
    });
    inp.click();
  }
  function newDesign(w, h, tpl) { applySize(w, h, true); if (tpl) { doc.name = tpl[0]; $('title').value = doc.name; doc.pages[0] = Object.assign(tpl[2](w, h), { id: doc.pages[0].id }); } hideHome(); hist = [snap()]; hpos = 0; renderAll(); fit(); changed(); }
  function newWhiteboard() { applySize(20000, 20000, true); var p = pg(); p.wb = true; p.bg = { t: 'solid', c: '#1d1d22' }; doc.name = 'Untitled whiteboard'; $('title').value = doc.name; hideHome(); hist = [snap()]; hpos = 0; renderAll(); fit(); changed(); }
  function newSlides(first) {
    applySize(1920, 1080, true); var p = pg(); p.sl = true; doc.name = 'Untitled slides'; $('title').value = doc.name;
    p.els = [PL.T.text('Click to add a title', 160, 380, 1600, 128, { bold: true, align: 'center', color: '#14161f' }), PL.T.text('Add a subtitle', 160, 600, 1600, 56, { align: 'center', color: '#6b7280' })]; p.els.forEach(function (e) { e.h = e.size * 1.3; });
    hideHome(); hist = [snap()]; hpos = 0; renderAll(); fit(); changed();
  }
  function designCard(d) {
    var c = el('div', 'dc'), b = el('button', 'dct'); b.type = 'button'; b.style.aspectRatio = '4/3';
    if (d.thumb) b.innerHTML = '<img alt="" src="' + d.thumb + '">'; else b.innerHTML = '<span class="dcn">' + esc((d.name || 'U').slice(0, 1).toUpperCase()) + '</span>';
    var mark = null;
    if (homeSelecting) { mark = el('span', 'dcsel', ico('check')); c.classList.toggle('picked', !!homeSel[d.id]); }
    b.addEventListener('click', async function () {
      if (homeSelecting) { homeSel[d.id] = !homeSel[d.id]; homeFresh = false; renderHome(); return; }
      await openDesign(d.id); hideHome(); setTimeout(fit, 30);
    });
    var x = el('button', 'dcx', ico('x')); x.type = 'button'; x.title = 'Delete this design'; x.addEventListener('click', async function (e) { e.stopPropagation(); if (confirm('Delete "' + (d.name || 'Untitled') + '"?')) { await deleteDesign(d.id); renderHome(); } });
    c.appendChild(b); if (mark) c.appendChild(mark); else c.appendChild(x); if (d.shared && !homeSelecting) c.appendChild(el('span', 'dcshared', 'Shared')); c.appendChild(el('b', 'dcname', esc(d.name || 'Untitled design'))); c.appendChild(el('span', 'dcmeta', (d.wb ? 'Whiteboard' : d.sl ? 'Slides · ' + (d.pages || 1) : esc(d.w + ' x ' + d.h)) + ' · ' + ago(d.updated || Date.now()))); return c;
  }
  function tplGrid(list) {
    var g = el('div', 'tg'); list.forEach(function (tp) { var s = PL.SIZES[tp[1]], b = el('button', 'tgt'); b.type = 'button'; b.title = tp[0]; var cv = document.createElement('canvas'); PL.renderPage(tp[2](s[1], s[2]), Math.min(220 / s[1], 220 / s[2]), function () { return null; }).then(function (c) { cv.width = c.width; cv.height = c.height; cv.getContext('2d').drawImage(c, 0, 0); }); b.appendChild(cv); var w = el('div', 'tgc'); w.appendChild(b); w.appendChild(el('b', 'dcname', esc(tp[0]))); b.addEventListener('click', function () { newDesign(s[1], s[2], tp); }); g.appendChild(w); }); return g;
  }
  // share several saved designs at once: each gets its own live copy, and every link ends up in one list
  async function shareSelected(list) {
    if (!window.PallyLive || !PallyLive.shareMany) { toast('Sharing is not ready yet.'); return; }
    var items = [];
    for (var i = 0; i < list.length; i++) { var raw = await kvGet('d:' + list[i].id); if (!raw) continue; var o = JSON.parse(raw); items.push({ id: list[i].id, name: o.doc.name || list[i].name || 'Untitled design', doc: Object.assign({}, o.doc, { cur: 0 }), IMG: o.IMG || {} }); }
    if (!items.length) { toast('Those designs could not be found.'); return; }
    PallyLive.shareMany(items, async function (results) {
      results.forEach(function (r) { var e = designs.filter(function (x) { return x.id === r.id; })[0]; if (e && r.link) e.shared = { id: r.link.id, view: r.link.view, edit: r.link.edit, at: Date.now() }; });
      try { await kvPut('designs', JSON.stringify(designs)); } catch (e) { }
      homeSelecting = false; homeSel = {}; homeFresh = false; renderHome();
    });
  }
  function renderHome() {
    var H = $('home'), q = homeQ.trim().toLowerCase(); H.innerHTML = '';
    var left = el('section', 'hl'), right = el('section', 'hr2');
    left.innerHTML = '<div class="hbl" style="--d:0"><h1>Pally Studio <small>by Radii Office</small></h1><p>Create a new design or open an existing file.</p></div>';
    var btns = el('div', 'hbtns hbl'); btns.style.setProperty('--d', 1);
    var nb = el('button', 'hbtn pri', ico('plus') + '<span>New design</span><kbd>Ctrl N</kbd>'); nb.type = 'button'; nb.addEventListener('click', function () { sizeDialog(true); });
    var ob = el('button', 'hbtn', ico('open') + '<span>Open...</span><kbd>Ctrl O</kbd>'); ob.type = 'button'; ob.addEventListener('click', function () { $('openfile').click(); });
    var wbb = el('button', 'hbtn', ico('plus') + '<span>New whiteboard</span>'); wbb.type = 'button'; wbb.addEventListener('click', newWhiteboard); var slb = el('button', 'hbtn', ico('plus') + '<span>New slides</span>'); slb.type = 'button'; slb.addEventListener('click', function () { newSlides(); });
    var svb = el('button', 'hbtn', ico('open') + '<span>Open SVG...</span>'); svb.type = 'button'; svb.addEventListener('click', function () { if (window.PallySVG) PallySVG.pick('open'); }); btns.appendChild(nb); btns.appendChild(slb); btns.appendChild(wbb); btns.appendChild(ob); btns.appendChild(svb); left.appendChild(btns);
    var hint = el('p', 'hhint hbl', ico('image') + 'Drop a picture or a design file anywhere to open it.'); hint.style.setProperty('--d', 2); left.appendChild(hint);
    var qs = el('div', 'hq hbl'); qs.style.setProperty('--d', 3); qs.appendChild(el('h3', '', 'Quick start'));
    var flat = []; PallyCreate.CATS.forEach(function (c) { (c.sizes || []).forEach(function (z) { flat.push(z); }); });
    ['Presentation 16:9', 'Instagram post', 'Instagram story', 'YouTube thumbnail', 'Poster', 'Business card', 'A4 document', 'Photo 6 x 4'].forEach(function (n) { var z = flat.filter(function (f) { return f[0] === n; })[0]; if (!z) return; var b = el('button', 'hqb', '<b>' + esc(z[0]) + '</b><small>' + z[1] + ' × ' + z[2] + ' px</small>'); b.type = 'button'; b.addEventListener('click', function () { if (z[0] === 'Presentation 16:9') newSlides(); else newDesign(z[1], z[2]); }); qs.appendChild(b); });
    left.appendChild(qs);
    var head = el('div', 'hrh hbl'); head.style.setProperty('--d', 1);
    var tabs = el('div', 'hrt'); [['recent', 'Open recent'], ['templates', 'Templates']].forEach(function (t) { var b = el('button', homeView === t[0] || (t[0] === 'recent' && homeView !== 'templates') ? 'on' : '', t[1]); b.type = 'button'; b.addEventListener('click', function () { homeView = t[0]; homeFresh = true; renderHome(); }); tabs.appendChild(b); }); head.appendChild(tabs);
    var mine = designs.slice().sort(function (a, b) { return (b.updated || 0) - (a.updated || 0); }).filter(function (d) { return !q || (d.name || '').toLowerCase().indexOf(q) >= 0; });
    var tpls = PL.TEMPLATES.filter(function (t) { return !q || t[0].toLowerCase().indexOf(q) >= 0; });
    var cnt = el('span', 'hrc', homeView === 'templates' ? tpls.length + ' templates' : mine.length + (mine.length === 1 ? ' design' : ' designs')); head.appendChild(cnt);
    if (homeView !== 'templates' && mine.length) { var sbt = el('button', 'hsel' + (homeSelecting ? ' on' : ''), homeSelecting ? 'Done' : 'Select'); sbt.type = 'button'; sbt.title = 'Pick several designs to share at once'; sbt.addEventListener('click', function () { homeSelecting = !homeSelecting; homeSel = {}; homeFresh = false; renderHome(); }); head.appendChild(sbt); }
    right.appendChild(head);
    if (homeSelecting && homeView !== 'templates') {
      var picked = mine.filter(function (d) { return homeSel[d.id]; }), bar = el('div', 'hselbar');
      bar.appendChild(el('span', '', picked.length + ' selected'));
      var all = el('button', '', picked.length === mine.length ? 'Select none' : 'Select all'); all.type = 'button'; all.addEventListener('click', function () { var on = picked.length !== mine.length; homeSel = {}; if (on) mine.forEach(function (d) { homeSel[d.id] = true; }); homeFresh = false; renderHome(); }); bar.appendChild(all);
      var sh = el('button', 'go', 'Share ' + picked.length + (picked.length === 1 ? ' design' : ' designs')); sh.type = 'button'; sh.disabled = !picked.length; sh.addEventListener('click', function () { shareSelected(picked); }); bar.appendChild(sh);
      right.appendChild(bar);
    }
    var sb = el('label', 'hsrch hbl', ico('search')); sb.style.setProperty('--d', 2); var inp = el('input'); inp.type = 'search'; inp.placeholder = homeView === 'templates' ? 'Search templates' : 'Search recent files'; inp.value = homeQ; inp.setAttribute('aria-label', 'Search'); sb.appendChild(inp); right.appendChild(sb);
    inp.addEventListener('input', function () { homeQ = inp.value; var pos = inp.selectionStart; homeFresh = false; renderHome(); var n = $('home').querySelector('.hsrch input'); n.focus(); n.setSelectionRange(pos, pos); });
    var body = el('div', 'hgrid');
    if (homeView === 'templates') body.appendChild(tpls.length ? tplGrid(tpls) : el('p', 'hnone', 'No templates match that.'));
    else if (mine.length) { var g = el('div', 'dg'); mine.forEach(function (d) { g.appendChild(designCard(d)); }); body.appendChild(g); }
    else body.appendChild(el('div', 'hempty', '<b>' + (q ? 'Nothing matches that' : 'Your designs show up here') + '</b>' + (q ? '' : 'Press New design or pick a quick start to begin.')));
    right.appendChild(body); H.appendChild(left); H.appendChild(right);
    [].forEach.call(H.querySelectorAll('.dc, .tgc'), function (c, i) { c.style.setProperty('--d', Math.min(i, 14) + 3); c.classList.add('hbl'); });
    if (homeFresh) { homeFresh = false; H.classList.remove('go'); void H.offsetWidth; H.classList.add('go'); } else H.classList.add('go', 'still');
  }
  document.addEventListener('keydown', function (e) { if (!$('home').hidden && (e.ctrlKey || e.metaKey)) { var k = e.key.toLowerCase(); if (k === 'n') { e.preventDefault(); sizeDialog(true); } else if (k === 'o') { e.preventDefault(); $('openfile').click(); } } });
  function showHome() { homeFresh = true; renderHome(); $('home').hidden = false; }
  function hideHome() { $('home').hidden = true; }
  $('gohome').addEventListener('click', async function () { await save(); await loadDesigns(); homeView = 'home'; showHome(); });
  window.Pally = window.Palette;
  // start: show Home (your designs are listed there), with an empty page waiting behind it
  (async function () {
    hydrate(); drawRail(); await RadiiFonts.ready(); await loadDesigns(); renderAll(); hist = [snap()]; hpos = 0; changedQuiet(); setTimeout(fit, 30);
    RadiiFonts.onChange(function () { drawPage(); drawBar(); });
    showHome();
  })();
})();
