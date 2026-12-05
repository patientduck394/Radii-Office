/* Omicron App Builder: the runtime. RT(project, rootElement, options) draws the nodes of an app and runs their block scripts. It is self-contained on purpose
   (no outside names), because the editor's preview and the downloaded HTML file both run exactly this function. */
function RT(P, root, opt) {
  'use strict';
  opt = opt || {};
  const NODES = {}, state = {}, els = {}, vars = JSON.parse(JSON.stringify(P.vars || {})), timers = {}, stacks = [];
  const MOD = { mlist: 1, mgrid: 1, mpad: 1, maspect: 1, msize: 1, mpos: 1 }, MODS = {};
  P.nodes.forEach((n) => { NODES[n.id] = n; state[n.id] = JSON.parse(JSON.stringify(n.props || {})); if (MOD[n.type] && n.parent) (MODS[n.parent] = MODS[n.parent] || []).push({ t: n.type, p: state[n.id] }); });
  const modp = (id, t) => { const m = (MODS[id] || []).find((x) => x.t === t); return m ? m.p : null; };
  const optNum = (v) => { if (v === '' || v == null) return null; const x = parseFloat(v); return isFinite(x) ? x : null; };
  // Scale (a share of the parent) plus Offset (pixels): "50% + 20px"
  const dim = (s, o) => { s = Math.round(num(s) * 10000) / 100; o = num(o); return s ? 'calc(' + s + '% + ' + o + 'px)' : o + 'px'; };
  const dpos = (s, o, lo, hi) => { let x = dim(s, o); if (lo != null && hi != null) x = 'clamp(' + lo + 'px, ' + x + ', ' + hi + 'px)'; else if (lo != null) x = 'max(' + lo + 'px, ' + x + ')'; else if (hi != null) x = 'min(' + hi + 'px, ' + x + ')'; return x; };
  // how a container places its children: free (Scale + Offset), or flow (a row/column), or grid. A ListLayout or GridLayout inside it wins; old projects have no "free" so they flow like before.
  function arrange(id) { const p = state[id] || {}, g = modp(id, 'mgrid'), l = modp(id, 'mlist'); if (g) return { mode: 'grid', m: g }; if (l) return { mode: 'flow', dir: l.dir, gap: l.gap, align: l.align, justify: l.justify }; if (p.free === true) return { mode: 'free' }; return { mode: 'flow', dir: p.dir, gap: p.gap, align: p.align, justify: p.justify }; }
  let alive = true, sigVal = null;
  const ROOT = P.nodes.find((n) => n.type === 'screen') || P.nodes[0];
  // Values: numbers, text, true/false (1 = true, 0 = false, and back), lists, and Offset Values ({ __ofs, s: scale 0..1, o: pixels }).
  const isOfs = (v) => !!v && typeof v === 'object' && v.__ofs === true;
  const mkOfs = (s, o) => ({ __ofs: true, s: s || 0, o: o || 0 });
  const num = (v) => { if (v === true) return 1; if (v == null || v === false) return 0; if (isOfs(v)) return v.o; if (Array.isArray(v)) return v.length; if (typeof v === 'string') { const t = v.trim().toLowerCase(); if (t === 'true') return 1; if (t === 'false') return 0; } const x = parseFloat(v); return isFinite(x) ? x : 0; };
  const bool = (v) => { if (v == null) return false; if (typeof v === 'boolean') return v; if (typeof v === 'number') return v !== 0 && !isNaN(v); if (Array.isArray(v)) return v.length > 0; if (isOfs(v)) return !!(v.s || v.o); const t = String(v).trim().toLowerCase(); return !(t === '' || t === '0' || t === 'false'); };
  const txt = (v) => (v == null ? '' : Array.isArray(v) ? v.map(txt).join(', ') : isOfs(v) ? Math.round(v.s * 10000) / 100 + '% + ' + v.o + 'px' : String(v));
  const asOfs = (v) => (isOfs(v) ? { xs: v.s, xo: v.o } : { xs: 0, xo: num(v) });
  const idOf = (ref, owner) => (ref === 'this' || ref == null ? owner : ref);
  // ---------- drawing ----------
  const mk = (tag, cls) => { const e = document.createElement(tag); if (cls) e.className = cls; return e; };
  // ---------- real HTML elements (heading, paragraph, link, list, table, image, video, audio, embed, select, textarea, radio, progress, divider, code) ----------
  const HTMLT = { heading: 1, paragraph: 1, link: 1, list: 1, table: 1, codeblock: 1, himage: 1, video: 1, audio: 1, embed: 1, htmlblock: 1, divider: 1, progress: 1, select: 1, textarea: 1, radio: 1 };
  const URL_OK = /^(https?:\/\/|mailto:|tel:|#)/i, HTTPS = /^https?:\/\//i, IMG_OK = /^(https?:\/\/|data:image\/(png|jpe?g|gif|webp|svg\+xml)[;,])/i;
  const TAGS = ' a abbr b blockquote br code dd del details div dl dt em h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strong sub summary sup table tbody td tfoot th thead tr u ul ', DROP = ' script style iframe object embed noscript template svg math link meta base form input button select textarea option audio video ';
  // a safe copy of some HTML: only these tags, only these attributes, only safe web addresses (so a shared app can never run code through an HTML block)
  function cleanInto(src, into) {
    const doc = new DOMParser().parseFromString('<!doctype html><body>' + src, 'text/html');
    const walk = (from, to) => { Array.from(from.childNodes).forEach((c) => {
      if (c.nodeType === 3) { to.appendChild(document.createTextNode(c.nodeValue)); return; }
      if (c.nodeType !== 1) return; const tag = c.tagName.toLowerCase();
      if (DROP.indexOf(' ' + tag + ' ') >= 0) return;
      if (TAGS.indexOf(' ' + tag + ' ') < 0) { walk(c, to); return; }
      const ne = document.createElement(tag);
      if (tag === 'a') { const h = c.getAttribute('href') || ''; if (URL_OK.test(h.trim())) { ne.setAttribute('href', h.trim()); if (HTTPS.test(h.trim())) { ne.target = '_blank'; ne.rel = 'noopener noreferrer'; } } }
      if (tag === 'img') { const s = c.getAttribute('src') || ''; if (IMG_OK.test(s.trim())) ne.setAttribute('src', s.trim()); ne.alt = c.getAttribute('alt') || ''; ['width', 'height'].forEach((k) => { const v = parseInt(c.getAttribute(k), 10); if (v > 0 && v < 4000) ne.setAttribute(k, v); }); }
      if (tag === 'td' || tag === 'th') ['colspan', 'rowspan'].forEach((k) => { const v = parseInt(c.getAttribute(k), 10); if (v > 0 && v < 100) ne.setAttribute(k, v); });
      if (c.getAttribute('title')) ne.title = c.getAttribute('title');
      walk(c, ne); to.appendChild(ne);
    }); };
    walk(doc.body, into);
  }
  const lines = (v) => txt(v).split(/\r?\n/).filter((l) => l.trim() !== '');
  function csvRows(v) { return txt(v).split(/\r?\n/).filter((l) => l.trim() !== '').map((l) => { const out = []; let cur = '', q = false; for (let i = 0; i < l.length; i++) { const c = l[i]; if (q) { if (c === '"' && l[i + 1] === '"') { cur += '"'; i++; } else if (c === '"') q = false; else cur += c; } else if (c === '"') q = true; else if (c === ',') { out.push(cur); cur = ''; } else cur += c; } out.push(cur); return out; }); }
  function buildHtml(n) {
    const t = n.type, p = state[n.id] || {}; let e;
    const ck = () => emit(n.id, 'clicked');
    if (t === 'heading') { e = mk('h' + Math.min(6, Math.max(1, Math.floor(num(p.level)) || 1)), 'rt-h'); e.addEventListener('click', ck); }
    else if (t === 'paragraph') { e = mk('p', 'rt-p'); e.addEventListener('click', ck); }
    else if (t === 'link') { e = mk('a', 'rt-a'); e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'list') { e = mk(p.ordered ? 'ol' : 'ul', 'rt-list'); e.addEventListener('click', ck); }
    else if (t === 'table') e = mk('table', 'rt-table');
    else if (t === 'codeblock') { e = mk('pre', 'rt-code'); }
    else if (t === 'himage') { e = mk('img', 'rt-img'); e.addEventListener('click', ck); }
    else if (t === 'video') e = mk('video', 'rt-media');
    else if (t === 'audio') e = mk('audio', 'rt-media');
    else if (t === 'embed') { e = mk('iframe', 'rt-embed'); e.setAttribute('sandbox', 'allow-scripts allow-forms allow-popups allow-presentation'); e.setAttribute('referrerpolicy', 'no-referrer'); e.loading = 'lazy'; }
    else if (t === 'htmlblock') e = mk('div', 'rt-htmlblock');
    else if (t === 'divider') e = mk('hr', 'rt-hr');
    else if (t === 'progress') e = mk('progress', 'rt-progress');
    else if (t === 'select') { e = mk('select', 'rt-select'); e.addEventListener('change', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); }
    else if (t === 'textarea') { e = mk('textarea', 'rt-textarea'); e.addEventListener('input', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); }
    else if (t === 'radio') e = mk('div', 'rt-radio');
    return e;
  }
  function paintHtml(id, n, p, e) {
    const t = n.type, col = p.color || '';
    if (t === 'heading') { const lv = Math.min(6, Math.max(1, Math.floor(num(p.level)) || 1)); if (e.tagName.toLowerCase() !== 'h' + lv) { const ne = buildHtml(n); e.replaceWith(ne); els[id] = ne; ne.dataset.nid = id; e = ne; } e.textContent = txt(p.text); e.style.color = col; e.style.textAlign = p.align || 'left'; }
    else if (t === 'paragraph') { e.textContent = txt(p.text); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; e.style.textAlign = p.align || 'left'; }
    else if (t === 'link') { e.textContent = txt(p.text); const h = txt(p.href).trim(); if (URL_OK.test(h)) { e.setAttribute('href', h); if (p.newtab !== false && HTTPS.test(h)) { e.target = '_blank'; e.rel = 'noopener noreferrer'; } else { e.removeAttribute('target'); } } else e.removeAttribute('href'); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'list') { const want = p.ordered ? 'OL' : 'UL'; if (e.tagName !== want) { const ne = buildHtml(n); e.replaceWith(ne); els[id] = ne; ne.dataset.nid = id; e = ne; } e.textContent = ''; lines(p.items).forEach((l) => { const li = mk('li'); li.textContent = l; e.appendChild(li); }); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'table') { const rows = csvRows(p.data); e.textContent = ''; rows.forEach((r, i) => { const hd = p.header !== false && i === 0, tr = mk('tr'); if (p.striped !== false && !hd && i % 2 === 0) tr.className = 'alt'; r.forEach((c) => { const cell = mk(hd ? 'th' : 'td'); cell.textContent = c; tr.appendChild(cell); }); const sec = hd ? (e.tHead || e.createTHead()) : (e.tBodies[0] || e.appendChild(mk('tbody'))); sec.appendChild(tr); }); e.style.fontSize = num(p.size || 15) + 'px'; e.style.color = col; }
    else if (t === 'codeblock') { e.textContent = ''; const c = mk('code'); c.textContent = txt(p.text); e.appendChild(c); e.style.fontSize = num(p.size || 14) + 'px'; e.style.color = col; e.style.background = p.bg || ''; }
    else if (t === 'himage') { const u = txt(p.src).trim(); if (IMG_OK.test(u)) e.setAttribute('src', u); else e.removeAttribute('src'); e.alt = txt(p.alt); e.style.objectFit = p.fit || 'contain'; e.style.borderRadius = num(p.radius) + 'px'; }
    else if (t === 'video' || t === 'audio') { const u = txt(p.src).trim(); if (HTTPS.test(u)) { if (e.getAttribute('src') !== u) e.setAttribute('src', u); } else e.removeAttribute('src'); e.controls = p.controls !== false; e.loop = !!p.loop; if (t === 'video') e.muted = !!p.muted; }
    else if (t === 'embed') { const u = txt(p.src).trim(); if (HTTPS.test(u)) { if (e.getAttribute('src') !== u && !opt.design) e.setAttribute('src', u); } else e.removeAttribute('src'); e.title = txt(p.title); }
    else if (t === 'htmlblock') { e.textContent = ''; cleanInto(txt(p.html), e); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'divider') { e.style.borderColor = col; e.style.background = col; }
    else if (t === 'progress') { e.max = Math.max(1, num(p.max == null ? 100 : p.max)); e.value = Math.max(0, num(p.value)); }
    else if (t === 'select') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-select' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); const opts = lines(p.options); e.textContent = ''; opts.forEach((o) => { const bar = o.indexOf('|'), op = mk('option'); op.textContent = bar >= 0 ? o.slice(0, bar) : o; op.value = bar >= 0 ? o.slice(bar + 1) : o; e.appendChild(op); }); e.value = txt(p.value); }
    else if (t === 'textarea') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-textarea' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); e.placeholder = txt(p.placeholder); if (e.value !== txt(p.value)) e.value = txt(p.value); }
    else if (t === 'radio') { const opts = lines(p.options), cur = txt(p.value); e.textContent = ''; opts.forEach((o) => { const lab = mk('label'), r = mk('input'); r.type = 'radio'; r.name = 'omi-r-' + id; r.value = o; r.checked = o === cur; r.addEventListener('change', () => { state[id].value = o; emit(id, 'changed', o); }); const sp = mk('span'); sp.textContent = o; lab.append(r, sp); e.appendChild(lab); }); e.style.color = col; }
    return e;
  }
  function build(n, parentEl) {
    let e;
    const t = n.type;
    if (t === 'screen' || t === 'box' || t === 'scroll') e = mk('div', 'rt-box');
    else if (t === 'label') e = mk('div', 'rt-label');
    else if (t === 'button') { e = mk('button', 'rt-button'); e.type = 'button'; e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'input') { e = mk('input', 'rt-input'); e.addEventListener('input', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); e.addEventListener('keydown', (k) => { if (k.key === 'Enter') emit(n.id, 'submitted', e.value); }); }
    else if (t === 'checkbox') { e = mk('label', 'rt-check'); const c = mk('input'); c.type = 'checkbox'; const s = mk('span'); e.append(c, s); c.addEventListener('change', () => { state[n.id].checked = c.checked; emit(n.id, 'toggled', c.checked); }); }
    else if (t === 'slider') { e = mk('input', 'rt-slider'); e.type = 'range'; e.addEventListener('input', () => { state[n.id].value = num(e.value); emit(n.id, 'changed', num(e.value)); }); }
    else if (t === 'picture') { e = mk('div', 'rt-picture'); }
    else if (HTMLT[t]) e = buildHtml(n);
    else e = null;          // a timer or a Suave script is not drawn
    els[n.id] = e;
    if (e) { e.dataset.nid = n.id; (parentEl || root).appendChild(e); }
    return e;
  }
  function place(n, e, p) {
    const pa = n.parent && NODES[n.parent] ? arrange(n.parent) : { mode: 'flow' }, free = pa.mode === 'free', sz = p.dim, ps = p.pos || {}, an = p.anchor || { x: 0, y: 0 }, rot = num(p.rot);
    e.style.position = free ? 'absolute' : '';
    if (sz) { e.style.width = dim(sz.xs, sz.xo); e.style.height = dim(sz.ys, sz.yo); e.style.flexShrink = '0'; } else if (free) { e.style.width = 'auto'; e.style.height = 'auto'; }
    const asp = modp(n.id, 'maspect'); if (asp && num(asp.ratio) > 0) { e.style.aspectRatio = String(num(asp.ratio)); if (sz) e.style.height = 'auto'; }
    const sc = modp(n.id, 'msize'); if (sc) { e.style.minWidth = num(sc.minW) > 0 ? num(sc.minW) + 'px' : ''; e.style.minHeight = num(sc.minH) > 0 ? num(sc.minH) + 'px' : ''; e.style.maxWidth = num(sc.maxW) > 0 ? num(sc.maxW) + 'px' : ''; e.style.maxHeight = num(sc.maxH) > 0 ? num(sc.maxH) + 'px' : ''; }
    const pc = modp(n.id, 'mpos') || {};
    if (free) { e.style.left = dpos(ps.xs, ps.xo, optNum(pc.minX), optNum(pc.maxX)); e.style.top = dpos(ps.ys, ps.yo, optNum(pc.minY), optNum(pc.maxY)); } else { e.style.left = ''; e.style.top = ''; }
    const tf = []; if (free && (an.x || an.y)) tf.push('translate(' + -an.x * 100 + '%, ' + -an.y * 100 + '%)'); if (rot) tf.push('rotate(' + rot + 'deg)');
    e.style.transform = tf.join(' '); e.style.transformOrigin = free ? an.x * 100 + '% ' + an.y * 100 + '%' : '';
    e.style.opacity = p.opacity == null || p.opacity === '' ? '' : Math.max(0, Math.min(1, num(p.opacity)));
  }
  const AL = { start: 'flex-start', end: 'flex-end', stretch: 'stretch', center: 'center' };
  function paint(id) {
    const n = NODES[id], p = state[id]; let e = els[id]; if (!e) return;
    e.style.display = '';
    const t = n.type;
    if (t === 'screen' || t === 'box' || t === 'scroll') {
      const a = arrange(id), pd = modp(id, 'mpad');
      const fs = p.fstyle ? String(p.fstyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-box' + (fs ? ' rt-fs-' + fs : ''); if (fs) e.style.setProperty('--ac', p.accent || '#4c97ff'); else e.style.removeProperty('--ac');
      e.style.position = 'relative'; e.style.background = fs ? '' : p.bg || 'transparent'; e.style.borderRadius = fs && !num(p.radius) ? '' : num(p.radius) + 'px'; e.style.overflow = t === 'scroll' ? 'auto' : t === 'screen' && a.mode === 'free' ? 'hidden' : '';
      e.style.padding = pd ? num(pd.top) + 'px ' + num(pd.right) + 'px ' + num(pd.bottom) + 'px ' + num(pd.left) + 'px' : a.mode === 'free' ? '0' : num(p.padding) + 'px';
      if (a.mode === 'free') { e.style.display = 'block'; e.style.gap = ''; e.style.alignItems = ''; e.style.justifyContent = ''; }
      else if (a.mode === 'grid') { e.style.display = 'grid'; e.style.gridTemplateColumns = 'repeat(' + Math.max(1, Math.floor(num(a.m.columns)) || 1) + ', minmax(0, 1fr))'; e.style.gap = num(a.m.gap) + 'px'; e.style.alignItems = a.m.align === 'stretch' ? 'stretch' : AL[a.m.align] || 'stretch'; e.style.justifyItems = 'stretch'; e.style.alignContent = 'start'; }
      else { e.style.display = 'flex'; e.style.flexDirection = a.dir === 'row' ? 'row' : 'column'; e.style.gap = num(a.gap) + 'px'; e.style.alignItems = AL[a.align] || 'center'; e.style.justifyContent = a.justify === 'center' ? 'center' : a.justify === 'end' ? 'flex-end' : a.justify === 'between' ? 'space-between' : 'flex-start'; }
      if (t === 'screen') { e.style.width = '100%'; if (a.mode === 'free') e.style.height = '100%'; else e.style.minHeight = '100%'; }
    }
    else if (t === 'label') {
      const ls = p.lstyle ? String(p.lstyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-label' + (ls ? ' rt-ls-' + ls : ''); if (ls) e.style.setProperty('--ac', p.accent || '#4c97ff'); else e.style.removeProperty('--ac');
      e.style.alignItems = p.align === 'left' ? 'flex-start' : p.align === 'right' ? 'flex-end' : p.align === 'justify' ? 'stretch' : 'center';
      // the text sits in one inner box, so the label can place it: left / center / right / justify across, top / middle / bottom down (the label needs a height for the vertical choice to show)
      const w = mk('div', 'rt-lt'); w.textContent = txt(p.text);
      if (p.kd && window.KdLite) {   // Dark Keydown (KdLite): the engine's styles with their see-through fades made white, so chips and gels look right on any screen color
        window.KdLite.render(txt(p.text)).then((node) => { if (!alive || e.firstChild !== w) return; node.querySelectorAll('[data-kd-fix]').forEach((x) => { x.style.removeProperty('color'); x.removeAttribute('data-kd-fix'); }); w.textContent = ''; w.appendChild(node); }).catch(() => { });
      }
      e.textContent = ''; e.appendChild(w); e.style.display = 'flex'; e.style.flexDirection = 'column'; e.style.justifyContent = p.valign === 'middle' ? 'center' : p.valign === 'bottom' ? 'flex-end' : 'flex-start';
      e.style.fontSize = num(p.size) + 'px'; e.style.color = p.color || ''; e.style.fontWeight = p.bold ? 800 : 500; e.style.textAlign = p.align || 'center'; }
    else if (t === 'button') { e.textContent = txt(p.text); e.style.background = p.bg || ''; e.style.color = p.color || ''; e.style.borderRadius = num(p.radius) + 'px'; e.disabled = p.enabled === false; e.style.fontSize = num(p.size || 16) + 'px'; }
    else if (t === 'input') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-input' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); const ty = /^(text|password|number|email|search|url)$/.test(p.type) ? p.type : 'text'; if (e.type !== ty) e.type = ty; e.placeholder = txt(p.placeholder); if (e.value !== txt(p.value)) e.value = txt(p.value); }
    else if (t === 'checkbox') { e.lastChild.textContent = txt(p.text); e.firstChild.checked = !!p.checked; }
    else if (t === 'slider') { e.min = num(p.min); e.max = num(p.max == null ? 100 : p.max); e.value = num(p.value); }
    else if (t === 'picture') { const u = txt(p.src); if (/^(https?:|data:image\/)/i.test(u)) { e.textContent = ''; e.style.backgroundImage = 'url("' + u.replace(/["\\\n\r]/g, '') + '")'; e.style.backgroundSize = 'contain'; e.style.backgroundRepeat = 'no-repeat'; e.style.backgroundPosition = 'center'; } else { e.style.backgroundImage = ''; e.textContent = txt(p.emoji); e.style.fontSize = num(p.size || 64) + 'px'; } }
    else if (HTMLT[t]) e = paintHtml(id, n, p, e);
    if (t !== 'screen') place(n, e, p);
    if (p.visible === false) e.style.display = 'none';
  }
  function needKd() { if (window.KdLite || window.__omiKd || !P.nodes.some((n) => n.type === 'label' && (n.props || {}).kd)) return; window.__omiKd = 1; window.__KeydownNoAuto = true; window.KD_ENGINE_URL = 'https://radii-office.com/Keydown.js?v=20261402d'; const sc = document.createElement('script'); sc.src = 'https://radii-office.com/docs/kd-dark.js?v=20261402c'; sc.onload = () => { P.nodes.forEach((n) => { if (n.type === 'label') paint(n.id); }); }; document.head.appendChild(sc); }
  const kids = (id) => P.nodes.filter((n) => n.parent === id && !MOD[n.type]);
  function buildTree(n, parentEl) { build(n, parentEl); paint(n.id); kids(n.id).forEach((k) => buildTree(k, els[n.id] || parentEl)); }
  // ---------- running scripts ----------
  P.nodes.forEach((n) => (n.script || []).forEach((st) => { if (st.blocks && st.blocks[0]) stacks.push({ owner: n.id, blocks: st.blocks }); }));
  const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
  const listOf = (name) => { if (!Array.isArray(vars[name])) vars[name] = []; return vars[name]; };
  // Sensing: keys and the mouse (a running app only; the editor's design view does not listen)
  const keys = {}, mouse = { x: 0, y: 0, down: false };
  const normKey = (k) => { k = String(k).trim().toLowerCase(); return k === 'space' || k === 'spacebar' ? ' ' : k === 'up' ? 'arrowup' : k === 'down' ? 'arrowdown' : k === 'left' ? 'arrowleft' : k === 'right' ? 'arrowright' : k === 'esc' ? 'escape' : k; };
  const unhook = [];
  function hook(target, name, fn, o) { target.addEventListener(name, fn, o); unhook.push(() => target.removeEventListener(name, fn, o)); }
  function ev(x, ctx) {
    if (x == null) return '';
    if (x.t === 'lit' || x.lit !== undefined) return x.lit !== undefined ? x.lit : x.v;
    switch (x.t) {
      case 'get': return (state[idOf(x.node, ctx.owner)] || {})[x.prop];
      case 'var': return vars[x.name];
      case 'sig': return ctx.sig;
      case 'math': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)); return x.op === '+' ? a + b : x.op === '-' ? a - b : x.op === '*' ? a * b : x.op === '/' ? (b ? a / b : 0) : x.op === '%' ? (b ? a % b : 0) : Math.pow(a, b); }
      case 'join': return txt(ev(x.a, ctx)) + txt(ev(x.b, ctx));
      case 'rand': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)), lo = Math.min(a, b), hi = Math.max(a, b); return Math.floor(lo + Math.random() * (hi - lo + 1)); }
      case 'round': return Math.round(num(ev(x.a, ctx)));
      case 'cmp': { const a = ev(x.a, ctx), b = ev(x.b, ctx); const bl = (v) => typeof v === 'boolean' || (typeof v === 'string' && /^(true|false)$/i.test(v.trim())); const eq = bl(a) || bl(b) ? bool(a) === bool(b) : txt(a) === txt(b) || (isFinite(parseFloat(a)) && isFinite(parseFloat(b)) && num(a) === num(b)); return x.op === '=' ? eq : x.op === '<' ? num(a) < num(b) : x.op === '>' ? num(a) > num(b) : x.op === '<=' ? num(a) <= num(b) : x.op === '>=' ? num(a) >= num(b) : !eq; }
      case 'logic': return x.op === 'and' ? bool(ev(x.a, ctx)) && bool(ev(x.b, ctx)) : bool(ev(x.a, ctx)) || bool(ev(x.b, ctx));
      case 'not': return !bool(ev(x.a, ctx));
      case 'tonum': return num(ev(x.a, ctx));
      case 'totext': return txt(ev(x.a, ctx));
      case 'contains': return txt(ev(x.a, ctx)).toLowerCase().includes(txt(ev(x.b, ctx)).toLowerCase());
      // Offset Values
      case 'ofs': return mkOfs(num(ev(x.a, ctx)) / 100, num(ev(x.b, ctx)));
      case 'px': return mkOfs(0, num(ev(x.a, ctx)));
      case 'pct': return mkOfs(num(ev(x.a, ctx)) / 100, 0);
      case 'ofsget': { const v = ev(x.a, ctx); return x.part === 'scale' ? (isOfs(v) ? Math.round(v.s * 10000) / 100 : 0) : isOfs(v) ? v.o : num(v); }
      // Sensing
      case 'keyp': return !!keys[normKey(txt(ev(x.a, ctx)))];
      case 'mdown': return mouse.down;
      case 'mousex': return Math.round(mouse.x);
      case 'mousey': return Math.round(mouse.y);
      case 'isvis': { const id = idOf(x.node, ctx.owner), e = els[id]; return (state[id] || {}).visible !== false && !!e && e.offsetParent !== null; }
      case 'dist': { const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b) return 0; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return Math.round(Math.hypot(p.left + p.width / 2 - q.left - q.width / 2, p.top + p.height / 2 - q.top - q.height / 2)); }
      case 'touch': { const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b || a === b) return false; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return p.left < q.right && p.right > q.left && p.top < q.bottom && p.bottom > q.top; }
      case 'scrw': return Math.round(root.clientWidth);
      case 'scrh': return Math.round(root.clientHeight);
      // Lists (a list lives in a variable)
      case 'lget': { const l = vars[x.name]; return Array.isArray(l) ? (l[Math.floor(num(ev(x.i, ctx))) - 1] == null ? '' : l[Math.floor(num(ev(x.i, ctx))) - 1]) : ''; }
      case 'llen': return Array.isArray(vars[x.name]) ? vars[x.name].length : 0;
      case 'lhas': { const l = vars[x.name], v = ev(x.v, ctx); return Array.isArray(l) && l.some((i) => txt(i) === txt(v)); }
      case 'len': return txt(ev(x.a, ctx)).length;
      // Suave (the Radii Office language) running inside the app
      case 'suaveval': return suaveEval(txt(x.code));
      case 'suavecall': { const fn = String(x.fn || '').trim(); if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(fn)) return ''; let a = ev(x.a, ctx); if (typeof a === 'string' && /^\s*-?\d+(\.\d+)?\s*$/.test(a)) a = parseFloat(a); return suaveEval(fn + '(' + (typeof a === 'number' ? (isFinite(a) ? String(a) : '0') : typeof a === 'boolean' ? String(a) : JSON.stringify(txt(a))) + ')'); }
    }
    return '';
  }
  // position / size take two Offset Values (or plain numbers, which count as pixels): x and y, or width and height
  function setGeo(id, prop, a, b) { const p = state[id]; if (!p) return; const x = asOfs(a), y = asOfs(b); if (prop === 'position') p.pos = { xs: x.xs, xo: x.xo, ys: y.xs, yo: y.xo }; else p.dim = { xs: x.xs, xo: x.xo, ys: y.xs, yo: y.xo }; paint(id); }
  function setProp(id, prop, v) { const p = state[id]; if (!p) return; p[prop] = v; paint(id); if (prop === 'running' && NODES[id].type === 'timer') timerSet(id); }
  function timerSet(id) { clearInterval(timers[id]); delete timers[id]; const p = state[id]; if (p.running) timers[id] = setInterval(() => { if (!alive) return; emit(id, 'tick'); if (p.repeat === false) { p.running = false; timerSet(id); } }, Math.max(20, num(p.interval) || 1000)); }
  function beep(f) { try { const A = window.AudioContext || window.webkitAudioContext, a = new A(), o = a.createOscillator(), g = a.createGain(); o.frequency.value = num(f) || 440; g.gain.value = 0.08; o.connect(g); g.connect(a.destination); o.start(); setTimeout(() => { o.stop(); a.close(); }, 180); } catch (e) {} }
  async function run(blocks, ctx) {
    for (const b of blocks) {
      if (!alive || ctx.halt) return;
      switch (b.t) {
        case 'set': { const id = idOf(b.node, ctx.owner); if (b.prop === 'position' || b.prop === 'size') setGeo(id, b.prop, ev(b.v, ctx), ev(b.v2, ctx)); else setProp(id, b.prop, ev(b.v, ctx)); break; }
        case 'change': { const id = idOf(b.node, ctx.owner); setProp(id, b.prop, num((state[id] || {})[b.prop]) + num(ev(b.v, ctx))); break; }
        case 'show': setProp(idOf(b.node, ctx.owner), 'visible', b.on !== false); break;
        case 'call': { const id = idOf(b.node, ctx.owner), n = NODES[id]; if (!n) break; if (b.method === 'start') setProp(id, 'running', true); else if (b.method === 'stop') setProp(id, 'running', false); else if (b.method === 'clear') setProp(id, 'value', ''); else if (b.method === 'focus' && els[id]) els[id].focus(); else if (b.method === 'click') emit(id, 'clicked'); break; }
        case 'emit': emitSignal(txt(b.name), ev(b.v, ctx)); break;
        case 'setvar': vars[b.name] = ev(b.v, ctx); varChanged(); break;
        case 'chgvar': vars[b.name] = num(vars[b.name]) + num(ev(b.v, ctx)); varChanged(); break;
        case 'wait': await sleep(Math.max(0, num(ev(b.v, ctx))) * 1000); break;
        case 'repeat': { const n = Math.min(10000, Math.max(0, Math.floor(num(ev(b.v, ctx))))); for (let i = 0; i < n && alive && !ctx.halt; i++) { await run(b.body || [], ctx); await sleep(0); } break; }
        case 'forever': while (alive && !ctx.halt) { await run(b.body || [], ctx); await sleep(16); } break;
        case 'if': if (bool(ev(b.cond, ctx))) await run(b.body || [], ctx); else await run(b.els || [], ctx); break;
        case 'say': { const m = txt(ev(b.v, ctx)); if (opt.say) opt.say(m); else alert(m); break; }
        case 'beep': beep(ev(b.v, ctx)); break;
        case 'suavecode': { const r = suaveEval(txt(b.code), true); if (r && typeof r.then === 'function') await r; break; }
        case 'until': while (alive && !ctx.halt && !bool(ev(b.cond, ctx))) { await run(b.body || [], ctx); await sleep(16); } break;
        case 'waituntil': while (alive && !ctx.halt && !bool(ev(b.cond, ctx))) await sleep(30); break;
        case 'stopall': alive = false; unhook.forEach((f) => f()); Object.keys(timers).forEach((k) => clearInterval(timers[k])); if (opt.stopped) opt.stopped(); return;
        case 'stop': ctx.halt = true; return;
        case 'newlist': vars[b.name] = []; varChanged(); break;
        case 'ladd': listOf(b.name).push(ev(b.v, ctx)); varChanged(); break;
        case 'ldel': { const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l.splice(i, 1); varChanged(); break; }
        case 'lset': { const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l[i] = ev(b.v, ctx); varChanged(); break; }
      }
    }
  }
  function fire(pred, sig) { stacks.forEach((st) => { const h = st.blocks[0]; if (pred(h, st)) run(st.blocks.slice(1), { owner: st.owner, sig: sig }).catch((e) => opt.error && opt.error(e)); }); }
  function emit(id, event, val) { if (opt.design) return; fire((h, st) => h.t === 'when' && idOf(h.node, st.owner) === id && h.event === event, val); }
  function emitSignal(name, val) { fire((h) => h.t === 'recv' && txt(h.name) === name, val); }
  // variable watchers (the little boxes on the stage)
  const watchEl = {};
  function watchers() { Object.keys(P.watch || {}).forEach((k) => { if (!P.watch[k]) return; if (!watchEl[k]) { const w = mk('div', 'rt-watch'); w.style.top = 6 + Object.keys(watchEl).length * 30 + 'px'; root.appendChild(w); watchEl[k] = w; } watchEl[k].textContent = k + ': ' + txt(vars[k]); }); }
  const varChanged = () => { watchers(); if (opt.onVar) opt.onVar(vars); };
  // ---------- Suave inside the app: SuaveScript nodes run at the start, and the Suave blocks run or ask for a value. Suave code can use node_get, node_set, app_emit, app_say, var_get and var_set. ----------
  const usesSuave = !opt.design && P.nodes.some((n) => n.type === 'suave' || JSON.stringify(n.script || []).indexOf('"t":"suave') >= 0);
  let SV = null;
  const PRELUDE = 'use std.js\nlet _o = js.global("OmiApp")\nfn node_get(name, prop) { js.call(_o, "get", name, prop) }\nfn node_set(name, prop, value) { js.call(_o, "set", name, prop, value); none }\nfn app_emit(name, value = none) { js.call(_o, "emit", name, value); none }\nfn app_say(text) { js.call(_o, "say", "{text}"); none }\nfn var_get(name) { js.call(_o, "getvar", name) }\nfn var_set(name, value) { js.call(_o, "setvar", name, value); none }\n';
  function loadSuave() {
    if (window.Suave && window.Suave.Suave) return Promise.resolve(window.Suave);
    if (window.__omiSuave) return window.__omiSuave;
    return (window.__omiSuave = new Promise((ok, no) => { const s = document.createElement('script'); s.src = opt.suaveUrl || window.OMI_SUAVE_URL || 'https://radii-office.com/omicron/apps/suave.js'; s.onload = () => (window.Suave ? ok(window.Suave) : no(new Error('Suave did not start'))); s.onerror = () => no(new Error('Suave could not be loaded. Check your connection.')); document.head.appendChild(s); }));
  }
  const idByName = (k) => { const n = P.nodes.find((x) => x.id === k) || P.nodes.find((x) => x.name === k); return n ? n.id : null; };
  function startSuave() {
    return loadSuave().then((api) => {
      const S = new api.Suave(); SV = { api: api, S: S };
      window.OmiApp = {
        get: (n, p) => { const id = idByName(n); return id ? ((state[id] || {})[p] == null ? '' : state[id][p]) : ''; },
        set: (n, p, v) => { const id = idByName(n); if (!id) throw new Error('There is no node called ' + n); setProp(id, p, v); return null; },
        emit: (name, v) => { emitSignal(String(name), v); return null; }, say: (t) => { if (opt.say) opt.say(String(t)); else alert(String(t)); return null; },
        getvar: (n) => (vars[n] == null ? '' : vars[n]), setvar: (n, v) => { vars[n] = v; varChanged(); return null; }
      };
      let chain = Promise.resolve(S.run(PRELUDE, 'omicron-prelude'));
      P.nodes.filter((n) => n.type === 'suave').forEach((n) => { chain = chain.then(() => S.run(String((state[n.id] || {}).code || ''), n.name || 'SuaveScript')); });
      return chain;
    });
  }
  function suaveEval(src, wantPromise) {
    if (!SV) return '';
    try { const r = SV.S.run(src, '<block>'); if (r && typeof r.then === 'function') return wantPromise ? r : ''; if (r == null) return ''; return typeof r === 'number' || typeof r === 'string' || typeof r === 'boolean' ? r : SV.api.rt.show(r); }
    catch (e) { if (opt.error) opt.error(new Error(SV.api.formatError ? SV.api.formatError(e, src, false) : String(e && e.message || e))); return ''; }
  }
  // ---------- go ----------
  root.textContent = '';
  if (ROOT) { buildTree(ROOT, root); needKd(); watchers(); }
  if (!opt.design) {
    const rel = (e) => { const r = root.getBoundingClientRect(); mouse.x = e.clientX - r.left; mouse.y = e.clientY - r.top; };
    hook(document, 'keydown', (e) => { const k = e.key.toLowerCase(); if (!keys[k]) { keys[k] = true; fire((h) => h.t === 'whenkey' && normKey(txt(h.key)) === k, k); } });
    hook(document, 'keyup', (e) => { keys[e.key.toLowerCase()] = false; });
    hook(document, 'pointermove', rel); hook(document, 'pointerdown', (e) => { rel(e); mouse.down = true; }); hook(document, 'pointerup', () => { mouse.down = false; });
    let sw = root.clientWidth, sh = root.clientHeight; const sized = () => { if (root.clientWidth !== sw || root.clientHeight !== sh) { sw = root.clientWidth; sh = root.clientHeight; fire((h) => h.t === 'whenscreen'); } };
    hook(window, 'resize', sized); if (window.ResizeObserver) { const ro = new ResizeObserver(sized); ro.observe(root); unhook.push(() => ro.disconnect()); }
  }
  const begin = () => { if (!alive) return; P.nodes.filter((n) => n.type === 'timer').forEach((n) => { if (state[n.id].running) timerSet(n.id); }); fire((h) => h.t === 'start'); };
  if (!opt.design) { if (usesSuave) startSuave().then(begin, (e) => { if (opt.error) opt.error(e); else console.error(e); begin(); }); else begin(); }
  const runStack = (owner, blocks) => { const bl = blocks[0] && ['start', 'when', 'recv'].includes(blocks[0].t) ? blocks.slice(1) : blocks; run(bl, { owner: owner, sig: null }).catch((e) => opt.error && opt.error(e)); };
  return { runStack: runStack, stop: () => { alive = false; if (window.OmiApp && SV) delete window.OmiApp; unhook.forEach((f) => f()); Object.keys(timers).forEach((k) => clearInterval(timers[k])); }, vars: () => vars, state: () => state, els: els };
}
if (typeof window !== 'undefined') window.OmiRT = RT;

(function () {
'use strict';
/* ---- 00-core.js ---- */
/* Omicron editor, part 1: helpers, icons, the registry of component and modifier types, and the project itself.
   A project is { name, vars, watch, nodes: [ { id, type, name, parent, props, script: [ { x, y, blocks: [] } ] } ] }.
   Components (frames, labels, buttons...) show up in the app. Modifiers (ListLayout, Padding...) are nodes too, but they only change the object they sit inside. */
// Suave (for SuaveScript nodes and the Suave blocks) is loaded on demand from next to this file when it is served as a plain script
try { if (!window.OMI_SUAVE_URL && document.currentScript && document.currentScript.src) window.OMI_SUAVE_URL = document.currentScript.src.replace(/[^\/]*$/, 'suave.js'); } catch (e) { /* inline bundle: the runtime falls back to the Radii Office address */ }
const app = document.getElementById('app');
const $ = (id) => document.getElementById(id);
const el = (t, c, h) => { const e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const clone = (o) => JSON.parse(JSON.stringify(o));
const DW = 1280, DH = 720;            // the design canvas: always 16:9, whatever size the editor panels are

// ---------- icons (all drawn with strokes, one family) ----------
const ICONS = {
  undo: '<path d="M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3"/>', redo: '<path d="m15 14 5-5-5-5M20 9H10a6 6 0 0 0 0 12h3"/>',
  play: '<path d="M7 4.5v15l12-7.5z"/>', stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', search: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/>',
  zoomin: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5M11 8.5v5M8.5 11h5"/>', zoomout: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5M8.5 11h5"/>',
  file: '<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/>', folder: '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
  save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7V4M8 20v-6h8v6"/>', download: '<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>',
  help: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17h.01"/>',
  chevR: '<path d="m9 6 6 6-6 6"/>', chevD: '<path d="m6 9 6 6 6-6"/>', chevL: '<path d="m15 6-6 6 6 6"/>', chevU: '<path d="m6 15 6-6 6 6"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', fit: '<path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/>',
  magnet: '<path d="M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3zM6 7h4M14 7h4"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
  design: '<rect x="3" y="4" width="18" height="12" rx="2.5"/><path d="M9 20h6M12 16v4"/>', logic: '<rect x="4" y="3" width="10" height="5" rx="1.5"/><rect x="8" y="10" width="12" height="5" rx="1.5"/><rect x="4" y="17" width="9" height="4" rx="1.5"/>',
  explorer: '<circle cx="12" cy="5.5" r="2.5"/><circle cx="6" cy="17" r="2.5"/><circle cx="18" cy="17" r="2.5"/><path d="M12 8v3M12 11H6v3.5M12 11h6v3.5"/>', props: '<path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2"/><circle cx="9" cy="17" r="2"/>',
  frame: '<rect x="4" y="5" width="16" height="14" rx="2.5"/>', label: '<path d="M5 6h14M12 6v13M9 19h6"/>', button: '<rect x="3" y="8" width="18" height="9" rx="4.5"/><path d="M9 12.5h6"/>',
  image: '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><circle cx="9" cy="10" r="1.6"/><path d="m4 17 5-4 4 3 3-2 4 3"/>', input: '<rect x="3" y="7" width="18" height="10" rx="2"/><path d="M8 10v4"/>',
  checkbox: '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="m8.5 12.5 2.5 2.5 4.5-5"/>', slider: '<path d="M3 12h18"/><circle cx="14" cy="12" r="3"/>',
  timer: '<circle cx="12" cy="13" r="7.5"/><path d="M12 9v4.5l3 1.5M9.5 3h5"/>', scroll: '<rect x="4" y="4" width="16" height="16" rx="2.5"/><path d="M17 8v6"/>',
  screen: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M9 20h6M12 16v4"/>',
  mlist: '<path d="M4 6h16M4 12h16M4 18h16"/>', mgrid: '<rect x="4" y="4" width="7" height="7" rx="1.2"/><rect x="13" y="4" width="7" height="7" rx="1.2"/><rect x="4" y="13" width="7" height="7" rx="1.2"/><rect x="13" y="13" width="7" height="7" rx="1.2"/>',
  mpad: '<rect x="3.5" y="3.5" width="17" height="17" rx="2"/><rect x="8" y="8" width="8" height="8" rx="1"/>', maspect: '<path d="M3 7h18v10H3z"/><path d="M7 11v2h2M17 13v-2h-2"/>',
  msize: '<path d="M4 5v14M20 5v14M7 12h10M10 9l-3 3 3 3M14 9l3 3-3 3"/>', mpos: '<circle cx="12" cy="12" r="3"/><path d="M12 3v4M12 17v4M3 12h4M17 12h4"/>',
  cUI: '<rect x="3.5" y="3.5" width="7.5" height="9" rx="1.5"/><rect x="13" y="3.5" width="7.5" height="5" rx="1.5"/><rect x="13" y="11" width="7.5" height="9.5" rx="1.5"/><rect x="3.5" y="15" width="7.5" height="5.5" rx="1.5"/>',
  cLayout: '<rect x="3.5" y="4" width="17" height="16" rx="2"/><path d="M3.5 10h17M10 10v10"/>', cMedia: '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><path d="m10 9.5 5 2.5-5 2.5z"/>',
  cInput: '<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="M7.5 10v4M11 12h6"/>', cUtility: '<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>',
  cModifiers: '<path d="M4 8h10M18 8h2M4 16h2M10 16h10"/><circle cx="16" cy="8" r="2"/><circle cx="8" cy="16" r="2"/>',
  cNavigation: '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>', cGame: '<rect x="3" y="8" width="18" height="9" rx="4.5"/><path d="M8 10.5v4M6 12.5h4M16 12h.01M18 13.5h.01"/>',
  cExtensions: '<path d="M9 4h4v3a2 2 0 1 1 0 4h-4v3a2 2 0 1 0 0 4H5V4z"/><path d="M13 11h6v9h-6"/>',
  Events: '<path d="M13 3 5 13h6l-1 8 8-10h-6z"/>', Control: '<path d="M4 12a8 8 0 0 1 14-5l2 2M20 12a8 8 0 0 1-14 5l-2-2M20 4v5h-5M4 20v-5h5"/>',
  Nodes: '<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>', Signals: '<path d="M5 12a7 7 0 0 1 14 0M8 12a4 4 0 0 1 8 0M12 12v8"/>',
  Variables: '<path d="M7 5c-2 3-2 11 0 14M17 5c2 3 2 11 0 14M10 9l4 6M14 9l-4 6"/>', Operators: '<path d="M8 5v8M4 9h8M14 8h6M4 19h16"/>', Output: '<path d="M4 5h16v11H9l-5 4z"/>',
  Sensing: '<path d="M5 3l14 8-6 2-3 6z"/>', Lists: '<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>', panelL: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M9 4v16"/>', panelR: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M15 4v16"/>',
  reset: '<path d="M4 12a8 8 0 1 0 3-6.2M4 4v4h4"/>',
  hammer: '<path d="M5 19.5 12.8 11.7"/><path d="M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z"/>',
  cHTML: '<path d="m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14"/>', Suave: '<path d="M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1"/>', cSuave: '<path d="M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1"/>',
  heading: '<path d="M5 5v14M5 12h10M15 5v14"/>', paragraph: '<path d="M4 6h16M4 10h16M4 14h16M4 18h9"/>', link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  list: '<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>', table: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 10h18M9 5v14"/>',
  code: '<path d="m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14"/>', embed: '<rect x="3" y="4" width="18" height="16" rx="2.5"/><path d="M3 9h18"/>', audio: '<path d="M4 10v4M8 7v10M12 4v16M16 8v8M20 11v2"/>',
  progress: '<rect x="3" y="9" width="18" height="6" rx="3"/><path d="M6 12h6"/>', select: '<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="m14 11 2 2 2-2"/>', radio: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.5"/>',
  divider: '<path d="M4 12h16"/>', textarea: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 9h10M7 13h6"/>', html: '<path d="M7 4 4 20M17 4l3 16M10 9h6M9 15h7"/>'
};
const ic = (n) => '<svg viewBox="0 0 24 24" aria-hidden="true">' + (ICONS[n] || '') + '</svg>';

// ---------- the registry: categories and types (extensions add to these with OmiBuilder.register) ----------
const TYPES = {}, SCHEMA = {};
const DESIGN_CATS = [
  { id: 'UI', name: 'UI', icon: 'cUI' }, { id: 'Layout', name: 'Layout', icon: 'cLayout' }, { id: 'Media', name: 'Media', icon: 'cMedia' }, { id: 'Input', name: 'Input', icon: 'cInput' },
  { id: 'HTML', name: 'HTML', icon: 'cHTML' }, { id: 'Navigation', name: 'Navigation', icon: 'cNavigation' }, { id: 'Game', name: 'Game', icon: 'cGame' }, { id: 'Utility', name: 'Utility', icon: 'cUtility' },
  { id: 'Modifiers', name: 'Modifiers', icon: 'cModifiers', neutral: true }, { id: 'Extensions', name: 'Extensions', icon: 'cExtensions' }
];
/* def: { name, cat, group, kind: 'component' | 'modifier', icon, tip, props, fresh (props only for new ones), events, container, geo: { w, h, always }, hidden, attach: 'container' | 'geo' (modifiers), schema } */
function register(id, def) { TYPES[id] = def; SCHEMA[id] = def.schema || []; if (def.icon && !ICONS[def.icon]) ICONS[def.icon] = ICONS.frame; return def; }
function registerCategory(c) { if (!DESIGN_CATS.some((x) => x.id === c.id)) DESIGN_CATS.push(c); if (c.icon && !ICONS[c.icon]) ICONS[c.icon] = ICONS.cExtensions; }
const designCats = () => DESIGN_CATS.filter((c) => Object.keys(TYPES).some((k) => !TYPES[k].hidden && TYPES[k].cat === c.id));
const isMod = (n) => !!(n && TYPES[n.type] && TYPES[n.type].kind === 'modifier');
const isCont = (n) => !!(n && TYPES[n.type] && TYPES[n.type].container);
const isGeo = (n) => !!(n && TYPES[n.type] && TYPES[n.type].geo);

/* Looks for text boxes and frames: pick one, and the accent color tints it. The ids are CSS class names in the runtime (.rt-ls-<id> and .rt-fs-<id>), so exported apps carry them. [id, name, previewOnDark] */
const LABEL_STYLES = [['', 'Plain'], ['heading', 'Heading'], ['caption', 'Caption'], ['marker', 'Highlighter'], ['badge', 'Badge'], ['pillline', 'Pill outline'], ['underline', 'Underline'], ['gradient', 'Gradient text'], ['shadow', 'Soft shadow'], ['neon', 'Neon', 1], ['outline', 'Outline text'], ['retro', 'Retro shadow'], ['emboss', 'Letterpress'], ['sticker', 'Sticker'], ['note', 'Sticky note'], ['quote', 'Quote'], ['code', 'Code', 1], ['glass', 'Glass', 1], ['ribbon', 'Ribbon'], ['gel', 'Gel pill']];
const FRAME_STYLES = [['', 'Plain'], ['card', 'Card'], ['glass', 'Glass', 1], ['outline', 'Outline'], ['dashed', 'Dashed'], ['soft', 'Soft tint'], ['gradient', 'Gradient'], ['gel', 'Gel'], ['neumorph', 'Raised'], ['inset', 'Pressed'], ['pop', 'Pop shadow'], ['banner', 'Banner'], ['stripes', 'Stripes'], ['dots', 'Dots'], ['grid', 'Grid paper'], ['neon', 'Neon', 1], ['paper', 'Lined paper'], ['stack', 'Card stack'], ['bubble', 'Speech bubble'], ['glow', 'Glow', 1], ['ticket', 'Ticket']];
// Looks for the fields people type in (Input, Text area, Dropdown): the id is a CSS class in the runtime (.rt-is-<id>), so exported apps keep it. [id, name]
const INPUT_STYLES = [['', 'Plain'], ['concrete', 'Concrete'], ['glass', 'Water glass'], ['pill', 'Pill'], ['underline', 'Underline'], ['outline', 'Outline'], ['soft', 'Soft tint'], ['inset', 'Pressed'], ['lane', 'Lane rope'], ['float', 'Float'], ['neon', 'Neon', 1], ['retro', 'Retro']];
const ISTYLE = ['istyle', 'Style', 'stylepick', 'Appearance', { styles: 'input' }], ACCENT_I = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.istyle }];
const LSTYLE = ['lstyle', 'Style', 'stylepick', 'Appearance', { styles: 'label' }], FSTYLE = ['fstyle', 'Style', 'stylepick', 'Appearance', { styles: 'frame' }];
const ACCENT_L = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.lstyle }], ACCENT_F = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.fstyle }];
const SIDES = [['dir', 'Direction', ['column', 'row'], 'Layout'], ['gap', 'Gap', 'num', 'Layout'], ['padding', 'Padding', 'num', 'Layout'], ['align', 'Align items', ['center', 'start', 'end', 'stretch'], 'Layout'], ['justify', 'Justify', ['start', 'center', 'end', 'between'], 'Layout']];
const stackOnly = { show: (p, n) => arrangeOf(n.id) === 'stack' };
const sideRows = () => SIDES.map((s) => s.concat([stackOnly]));
const OPACITY = ['opacity', 'Opacity', 'num', 'Appearance', { min: 0, max: 1, step: 0.1, def: 1 }];
const VISIBLE = ['visible', 'Visible', 'bool', 'Behavior'];

register('screen', { name: 'Screen', cat: 'UI', kind: 'component', icon: 'screen', hidden: true, container: true, tip: 'The whole app', props: { bg: '#ffffff', dir: 'column', gap: 12, padding: 18, align: 'center', justify: 'start' }, events: [],
  schema: [['bg', 'Background', 'color', 'Appearance'], ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows()) });
register('box', { name: 'Frame', cat: 'UI', group: 'Basic', kind: 'component', icon: 'frame', container: true, tip: 'A box that holds other objects', geo: { w: 260, h: 160, always: true },
  props: { dir: 'column', gap: 10, padding: 8, bg: '', radius: 0, align: 'center', justify: 'start', visible: true }, fresh: { free: true, bg: '#2f3b63', radius: 10 }, events: [],
  schema: [FSTYLE, ACCENT_F, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.fstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows(), [VISIBLE]) });
register('label', { name: 'Label', cat: 'UI', group: 'Basic', kind: 'component', icon: 'label', tip: 'Text on the screen', geo: { w: 240, h: 44 },
  props: { text: 'Hello!', size: 22, color: '#14161f', bold: true, align: 'center', kd: false, visible: true }, fresh: { color: '#ffffff', valign: 'middle' }, events: [],
  schema: [['text', 'Text', 'area', 'Appearance'], LSTYLE, ACCENT_L, ['kd', 'Keydown', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], ['bold', 'Bold', 'bool', 'Appearance'], ['align', 'Text align', ['left', 'center', 'right', 'justify'], 'Appearance'], ['valign', 'Vertical align', ['top', 'middle', 'bottom'], 'Appearance'], OPACITY, VISIBLE] });
register('button', { name: 'Button', cat: 'UI', group: 'Basic', kind: 'component', icon: 'button', tip: 'Something to press', geo: { w: 160, h: 52 },
  props: { text: 'Press me', bg: '#4c97ff', color: '#ffffff', radius: 12, size: 16, enabled: true, visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['bg', 'Background', 'color', 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], OPACITY, ['enabled', 'Interactable', 'bool', 'Behavior'], VISIBLE] });
register('picture', { name: 'Image', cat: 'Media', group: 'Pictures', kind: 'component', icon: 'image', tip: 'An emoji or a picture from a web address', geo: { w: 128, h: 128, always: true },
  props: { emoji: '🌈', src: '', size: 72, visible: true }, events: [],
  schema: [['emoji', 'Emoji', 'text', 'Appearance'], ['src', 'Picture address', 'text', 'Appearance'], ['size', 'Emoji size', 'num', 'Appearance', { min: 1 }], OPACITY, VISIBLE] });
register('scroll', { name: 'ScrollingFrame', cat: 'Layout', group: 'Containers', kind: 'component', icon: 'scroll', container: true, tip: 'A frame that scrolls when its contents are bigger', geo: { w: 280, h: 220, always: true },
  props: { dir: 'column', gap: 8, padding: 8, bg: '', radius: 0, align: 'stretch', justify: 'start', visible: true }, fresh: { bg: '#2f3b63', radius: 10 }, events: [],
  schema: [FSTYLE, ACCENT_F, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.fstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows(), [VISIBLE]) });
register('input', { name: 'Input', cat: 'Input', group: 'Basic', kind: 'component', icon: 'input', tip: 'A box people type in', geo: { w: 260, h: 44 }, props: { value: '', placeholder: 'Type here...', type: 'text', visible: true }, events: [['changed', 'changes'], ['submitted', 'is submitted (Enter)']],
  schema: [ISTYLE, ACCENT_I, ['value', 'Text', 'text', 'Appearance'], ['placeholder', 'Hint', 'text', 'Appearance'], ['type', 'Kind of text', ['text', 'password', 'number', 'email', 'search', 'url'], 'Behavior'], OPACITY, VISIBLE] });
register('checkbox', { name: 'Checkbox', cat: 'Input', group: 'Basic', kind: 'component', icon: 'checkbox', tip: 'A box to tick', geo: { w: 180, h: 32 }, props: { text: 'Tick me', checked: false, visible: true }, events: [['toggled', 'is toggled']],
  schema: [['text', 'Text', 'text', 'Appearance'], OPACITY, ['checked', 'Ticked', 'bool', 'Behavior'], VISIBLE] });
register('slider', { name: 'Slider', cat: 'Input', group: 'Basic', kind: 'component', icon: 'slider', tip: 'Slide to pick a number', geo: { w: 240, h: 28 }, props: { value: 50, min: 0, max: 100, visible: true }, events: [['changed', 'changes']],
  schema: [['value', 'Value', 'num', 'Behavior'], ['min', 'Min', 'num', 'Behavior'], ['max', 'Max', 'num', 'Behavior'], OPACITY, VISIBLE] });
register('timer', { name: 'Timer', cat: 'Utility', group: 'Basic', kind: 'component', icon: 'timer', tip: 'Ticks again and again (not shown in the app)', props: { interval: 1000, running: false, repeat: true }, events: [['tick', 'ticks']],
  schema: [['interval', 'Every (ms)', 'num', 'Behavior', { min: 20 }], ['running', 'Running', 'bool', 'Behavior'], ['repeat', 'Repeat', 'bool', 'Behavior']] });
// ---- real HTML elements: headings, paragraphs, links, lists, tables, pictures, forms, media and embeds (exported apps keep the real tags) ----
const TXT_ALIGN = ['align', 'Text align', ['left', 'center', 'right', 'justify'], 'Appearance'];
register('heading', { name: 'Heading', cat: 'HTML', group: 'Text', kind: 'component', icon: 'heading', tip: 'A real <h1> to <h6> heading', geo: { w: 420, h: 56 }, props: { text: 'A heading', level: '1', color: '#14161f', align: 'left', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['level', 'Level (h1 to h6)', ['1', '2', '3', '4', '5', '6'], 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], TXT_ALIGN, OPACITY, VISIBLE] });
register('paragraph', { name: 'Paragraph', cat: 'HTML', group: 'Text', kind: 'component', icon: 'paragraph', tip: 'A real <p> paragraph of text', geo: { w: 420, h: 90 }, props: { text: 'Some text for people to read.', size: 16, color: '#14161f', align: 'left', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], TXT_ALIGN, OPACITY, VISIBLE] });
register('link', { name: 'Link', cat: 'HTML', group: 'Text', kind: 'component', icon: 'link', tip: 'A real <a> link to a web address', geo: { w: 240, h: 36 }, props: { text: 'Radii Office', href: 'https://radii-office.com', newtab: true, size: 16, color: '#0b6bcb', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['href', 'Web address', 'text', 'Behavior'], ['newtab', 'Open in a new tab', 'bool', 'Behavior'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('list', { name: 'List', cat: 'HTML', group: 'Text', kind: 'component', icon: 'list', tip: 'A real <ul> or <ol> list: one item per line', geo: { w: 300, h: 130 }, props: { items: 'First item\nSecond item\nThird item', ordered: false, size: 16, color: '#14161f', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['items', 'Items (one per line)', 'area', 'Appearance'], ['ordered', 'Numbered', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('table', { name: 'Table', cat: 'HTML', group: 'Data', kind: 'component', icon: 'table', tip: 'A real <table> made from rows of comma separated values', geo: { w: 420, h: 150 }, props: { data: 'Name,Score\nAda,10\nGrace,12', header: true, striped: true, size: 15, color: '#14161f', visible: true }, events: [],
  schema: [['data', 'Data (CSV: one row per line)', 'area', 'Appearance'], ['header', 'First row is a header', 'bool', 'Appearance'], ['striped', 'Striped rows', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('codeblock', { name: 'Code block', cat: 'HTML', group: 'Text', kind: 'component', icon: 'code', tip: 'A real <pre><code> block for code', geo: { w: 420, h: 120 }, props: { text: 'print("Hello from Suave!")', size: 14, color: '#e2e8f0', bg: '#0f172a', visible: true }, events: [],
  schema: [['text', 'Code', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], ['bg', 'Background', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('himage', { name: 'HTML Image', cat: 'HTML', group: 'Media', kind: 'component', icon: 'image', tip: 'A real <img> picture from a web address', geo: { w: 240, h: 160 }, props: { src: '', alt: 'A picture', fit: 'contain', radius: 0, visible: true }, events: [['clicked', 'is clicked']],
  schema: [['src', 'Picture address (https)', 'text', 'Appearance'], ['alt', 'Description (alt text)', 'text', 'Behavior'], ['fit', 'Fit', ['contain', 'cover', 'fill'], 'Appearance'], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, VISIBLE] });
register('video', { name: 'Video', cat: 'HTML', group: 'Media', kind: 'component', icon: 'cMedia', tip: 'A real <video> player (https address)', geo: { w: 360, h: 220 }, props: { src: '', controls: true, loop: false, muted: false, visible: true }, events: [],
  schema: [['src', 'Video address (https)', 'text', 'Appearance'], ['controls', 'Show controls', 'bool', 'Behavior'], ['loop', 'Loop', 'bool', 'Behavior'], ['muted', 'Muted', 'bool', 'Behavior'], OPACITY, VISIBLE] });
register('audio', { name: 'Audio', cat: 'HTML', group: 'Media', kind: 'component', icon: 'audio', tip: 'A real <audio> player (https address)', geo: { w: 320, h: 54 }, props: { src: '', controls: true, loop: false, visible: true }, events: [],
  schema: [['src', 'Sound address (https)', 'text', 'Appearance'], ['controls', 'Show controls', 'bool', 'Behavior'], ['loop', 'Loop', 'bool', 'Behavior'], OPACITY, VISIBLE] });
register('embed', { name: 'Embed', cat: 'HTML', group: 'Media', kind: 'component', icon: 'embed', tip: 'A real <iframe> that shows another web page (locked in a sandbox)', geo: { w: 420, h: 280 }, props: { src: '', title: 'Embedded page', visible: true }, events: [],
  schema: [['src', 'Page address (https)', 'text', 'Appearance'], ['title', 'Title', 'text', 'Behavior'], OPACITY, VISIBLE] });
register('htmlblock', { name: 'HTML block', cat: 'HTML', group: 'Text', kind: 'component', icon: 'html', tip: 'Your own HTML. Safe tags only (no scripts)', geo: { w: 420, h: 150 }, props: { html: '<p>Write <b>HTML</b> here. Safe tags only.</p>', color: '#14161f', size: 16, visible: true }, events: [],
  schema: [['html', 'HTML', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('divider', { name: 'Divider', cat: 'HTML', group: 'Text', kind: 'component', icon: 'divider', tip: 'A real <hr> line', geo: { w: 420, h: 12 }, props: { color: '#cbd5e1', visible: true }, events: [],
  schema: [['color', 'Color', 'color', 'Appearance'], OPACITY, VISIBLE] });
register('progress', { name: 'Progress', cat: 'HTML', group: 'Form', kind: 'component', icon: 'progress', tip: 'A real <progress> bar', geo: { w: 280, h: 24 }, props: { value: 40, max: 100, visible: true }, events: [],
  schema: [['value', 'Value', 'num', 'Behavior'], ['max', 'Max', 'num', 'Behavior'], OPACITY, VISIBLE] });
register('select', { name: 'Dropdown', cat: 'HTML', group: 'Form', kind: 'component', icon: 'select', tip: 'A real <select> menu: one choice per line (or label|value)', geo: { w: 240, h: 40 }, props: { options: 'Red\nGreen\nBlue', value: 'Red', visible: true }, events: [['changed', 'changes']],
  schema: [ISTYLE, ACCENT_I, ['options', 'Choices (one per line)', 'area', 'Appearance'], ['value', 'Chosen value', 'text', 'Behavior'], OPACITY, VISIBLE] });
register('textarea', { name: 'Text area', cat: 'HTML', group: 'Form', kind: 'component', icon: 'textarea', tip: 'A real <textarea> for longer text', geo: { w: 320, h: 110 }, props: { value: '', placeholder: 'Write here...', visible: true }, events: [['changed', 'changes']],
  schema: [ISTYLE, ACCENT_I, ['value', 'Text', 'area', 'Appearance'], ['placeholder', 'Hint', 'text', 'Appearance'], OPACITY, VISIBLE] });
register('radio', { name: 'Radio group', cat: 'HTML', group: 'Form', kind: 'component', icon: 'radio', tip: 'Real radio buttons: one choice per line', geo: { w: 240, h: 100 }, props: { options: 'Small\nMedium\nLarge', value: 'Medium', color: '#14161f', visible: true }, events: [['changed', 'changes']],
  schema: [['options', 'Choices (one per line)', 'area', 'Appearance'], ['value', 'Chosen value', 'text', 'Behavior'], ['color', 'Text color', 'color', 'Appearance'], OPACITY, VISIBLE] });
// ---- Suave: run a Suave script inside the app (it can read and change nodes, send signals and use variables) ----
register('suave', { name: 'SuaveScript', cat: 'Utility', group: 'Code', kind: 'component', icon: 'cSuave', tip: 'Suave code that runs when the app starts (not shown in the app)', props: { code: '// Suave runs when the app starts.\napp_say("Hello from Suave!")\n\nfn double(n) { n * 2 }' }, events: [],
  schema: [['code', 'Suave code', 'area', 'Code']] });
// modifiers: they never draw anything, they change the object they are inside
register('mlist', { name: 'ListLayout', cat: 'Modifiers', group: 'Arranging', kind: 'modifier', icon: 'mlist', attach: 'container', tip: 'Lines up the objects inside, in a row or a column', props: { dir: 'column', gap: 10, align: 'center', justify: 'start' },
  schema: [['dir', 'Direction', ['column', 'row'], 'Layout'], ['gap', 'Gap', 'num', 'Layout'], ['align', 'Align items', ['center', 'start', 'end', 'stretch'], 'Layout'], ['justify', 'Justify', ['start', 'center', 'end', 'between'], 'Layout']] });
register('mgrid', { name: 'GridLayout', cat: 'Modifiers', group: 'Arranging', kind: 'modifier', icon: 'mgrid', attach: 'container', tip: 'Puts the objects inside into equal columns', props: { columns: 3, gap: 10, align: 'stretch' },
  schema: [['columns', 'Columns', 'num', 'Layout', { min: 1 }], ['gap', 'Gap', 'num', 'Layout'], ['align', 'Align items', ['stretch', 'start', 'center', 'end'], 'Layout']] });
register('mpad', { name: 'Padding', cat: 'Modifiers', group: 'Spacing', kind: 'modifier', icon: 'mpad', attach: 'container', tip: 'Adds space inside the edges of the object', props: { top: 12, right: 12, bottom: 12, left: 12 },
  schema: [['top', 'Top', 'num', 'Layout'], ['right', 'Right', 'num', 'Layout'], ['bottom', 'Bottom', 'num', 'Layout'], ['left', 'Left', 'num', 'Layout']] });
register('maspect', { name: 'AspectRatio', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'maspect', attach: 'geo', tip: 'Keeps width and height in proportion', props: { ratio: 1.78 },
  schema: [['ratio', 'Width / height', 'num', 'Layout', { min: 0.05, step: 0.1 }]] });
register('msize', { name: 'SizeConstraint', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'msize', attach: 'geo', tip: 'Sets the smallest and largest size of the object', props: { minW: 0, minH: 0, maxW: 0, maxH: 0 },
  schema: [['minW', 'Min width', 'num', 'Layout', { min: 0 }], ['minH', 'Min height', 'num', 'Layout', { min: 0 }], ['maxW', 'Max width', 'num', 'Layout', { min: 0 }], ['maxH', 'Max height', 'num', 'Layout', { min: 0 }]] });
register('mpos', { name: 'PositionConstraint', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'mpos', attach: 'geo', tip: 'Keeps the object between limits (leave empty for no limit)', props: { minX: '', maxX: '', minY: '', maxY: '' },
  schema: [['minX', 'Min X', 'opt', 'Layout'], ['maxX', 'Max X', 'opt', 'Layout'], ['minY', 'Min Y', 'opt', 'Layout'], ['maxY', 'Max Y', 'opt', 'Layout']] });
const METHODS = { timer: ['start', 'stop'], input: ['clear', 'focus'], button: ['click'] };

// ---------- the project ----------
let proj = null, sel = null, uidN = 1, mode = 'design', tab = 'explorer', hist = [], histI = -1, histLock = false;
const closed = new Set();             // explorer rows that are folded shut
const nodeOf = (id) => proj.nodes.find((n) => n.id === id);
const kidsOf = (id) => proj.nodes.filter((n) => n.parent === id);
const uniqueName = (base) => { let i = 1, n = base; while (proj.nodes.some((x) => x.name === n)) { i++; n = base + i; } return n; };
/* how the children of a container are placed: 'free' (Scale + Offset), 'stack' (the container's own row/column), 'list' or 'grid' (a modifier inside it decides) */
function arrangeOf(id) { const n = nodeOf(id); if (!n) return 'stack'; const ms = kidsOf(id).filter(isMod); if (ms.some((m) => m.type === 'mgrid')) return 'grid'; if (ms.some((m) => m.type === 'mlist')) return 'list'; return n.props.free === true ? 'free' : 'stack'; }
const own = () => { let n = nodeOf(sel); if (n && isMod(n)) n = nodeOf(n.parent); return (n || proj.nodes[0]).id; };      // the node whose script the Logic workspace shows
function addNode(type, parent, at) {
  const T = TYPES[type], n = { id: 'n' + (uidN++), type: type, name: uniqueName(T.name), parent: parent, props: Object.assign(clone(T.props), clone(T.fresh || {})), script: [] };
  if (T.geo && parent) {
    const free = arrangeOf(parent) === 'free', g = T.geo;
    if (free || g.always) n.props.dim = { xs: 0, xo: g.w, ys: 0, yo: g.h };
    if (free) { const k = kidsOf(parent).filter(isGeo).length % 8; n.props.anchor = { x: 0.5, y: 0.5 }; n.props.pos = at ? { xs: 0, xo: Math.round(at.x), ys: 0, yo: Math.round(at.y) } : { xs: 0.5, xo: k * 24, ys: 0.5, yo: k * 24 }; }
  }
  proj.nodes.push(n); sel = n.id; return n;
}
function blank() { uidN = 1; proj = { name: 'My app', vars: {}, watch: {}, nodes: [] }; const s = { id: 'n' + (uidN++), type: 'screen', name: 'Screen', parent: null, props: Object.assign(clone(TYPES.screen.props), { free: true }), script: [] }; proj.nodes.push(s); sel = s.id; return proj; }
function load(p) { proj = clone(p); proj.vars = proj.vars || {}; proj.watch = proj.watch || {}; uidN = 1 + Math.max(0, ...proj.nodes.map((n) => parseInt(n.id.slice(1), 10) || 0)); sel = proj.nodes[0].id; $('pname').value = proj.name || 'My app'; hist = []; histI = -1; snap(); renderAll(); }
const store = () => { try { localStorage.setItem('omicron_app_v1', JSON.stringify(proj)); } catch (e) { } };
function snap() { if (histLock) return; const j = JSON.stringify(proj); if (hist[histI] === j) return; hist = hist.slice(0, histI + 1); hist.push(j); if (hist.length > 80) hist.shift(); histI = hist.length - 1; undoState(); }
function undoState() { $('undo').disabled = histI <= 0; $('redo').disabled = histI >= hist.length - 1; }
function goHist(d) { const i = histI + d; if (i < 0 || i >= hist.length) return; histI = i; proj = JSON.parse(hist[i]); if (!nodeOf(sel)) sel = proj.nodes[0].id; store(); undoState(); renderAll(); }
let snapT = 0; const snapSoon = () => { clearTimeout(snapT); snapT = setTimeout(snap, 500); };
function delNode(id) { const gone = new Set([id]); let more = true; while (more) { more = false; proj.nodes.forEach((n) => { if (!gone.has(n.id) && gone.has(n.parent)) { gone.add(n.id); more = true; } }); } if (gone.has(proj.nodes[0].id)) return; const par = (nodeOf(id) || {}).parent; proj.nodes = proj.nodes.filter((n) => !gone.has(n.id)); if (gone.has(sel)) sel = par && nodeOf(par) ? par : proj.nodes[0].id; changed(); }
function moveNode(id, d) { const n = nodeOf(id); if (!n) return; const sibs = proj.nodes.filter((x) => x.parent === n.parent), i = sibs.indexOf(n), o = sibs[i + d]; if (!o) return; const a = proj.nodes.indexOf(n), b = proj.nodes.indexOf(o); proj.nodes[a] = o; proj.nodes[b] = n; changed(); }
function say(m) { const t = $('toast'); t.textContent = m; t.classList.add('on'); clearTimeout(say.t); say.t = setTimeout(() => t.classList.remove('on'), 2600); }

/* ---- 01-dom.js ---- */
/* Omicron editor, part 2: the shell. One set of panels for both workspaces: the contents of the category bar, toolbox and middle area change with Design / Logic. */
const tbtn = (id, icon, title, cls) => '<button class="tb ' + (cls || '') + '" id="' + id + '" title="' + title + '" aria-label="' + title + '">' + ic(icon) + '</button>';
app.className = 'omi'; app.dataset.mode = 'design';
app.innerHTML =
  '<header id="top">' +
    '<a class="brand" href="../" title="Back to Omicron"><span class="logo">' + '<svg viewBox="0 0 24 24"><path class="hn" d="M5 19.5 12.8 11.7"/><path class="hd" d="M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z"/></svg>' + '</span><b>Omicron</b></a><em class="beta">BETA</em>' +
    '<button class="pill file" id="filebtn" aria-haspopup="menu">File' + ic('chevD') + '</button>' +
    '<div class="grp">' + tbtn('new', 'file', 'New project') + tbtn('open', 'folder', 'Open a project file') + tbtn('save', 'save', 'Save a project file') + '</div>' +
    '<div class="grp">' + tbtn('undo', 'undo', 'Undo (Ctrl+Z)') + tbtn('redo', 'redo', 'Redo (Ctrl+Shift+Z)') + '</div>' +
    '<input id="pname" class="pname" value="My app" spellcheck="false" maxlength="40" aria-label="Project name">' +
    '<div class="sp"></div>' +
    '<div id="modes" class="seg" role="tablist"><button data-m="design" class="on" role="tab">' + ic('design') + 'Design</button><button data-m="logic" role="tab">' + ic('logic') + 'Logic</button></div>' +
    '<div class="sp"></div>' +
    '<div class="grp"><button class="tb run" id="test" title="Test the app (fills the window)" aria-label="Test">' + ic('play') + '<span>Test</span></button></div>' +
    tbtn('viewbtn', 'gear', 'Settings and layout', 'round') + tbtn('helpbtn', 'help', 'Help', 'round') +
  '</header>' +
  '<div id="main">' +
    '<nav id="cats" aria-label="Categories"></nav>' +
    '<aside id="toolbox" class="panel"><h2 id="tbtitle">Components</h2><label class="search">' + ic('search') + '<input id="q" placeholder="Search components..." autocomplete="off"></label><div id="tbody"></div></aside>' +
    '<div class="split" id="sp1" title="Drag to resize, double click to hide"></div>' +
    '<section id="ws" class="panel">' +
      '<div id="wsDesign" class="wsp">' +
        '<div id="dview"><div id="dpan"><div id="swrap"><div id="stage"><div id="screen" class="design"></div><div id="ov"></div></div></div></div></div>' +
        '<div id="zbar" class="floatbar">' + tbtn('zout', 'zoomout', 'Zoom out') + tbtn('zin', 'zoomin', 'Zoom in') + '<span id="zoomv">100%</span>' + tbtn('fitb', 'fit', 'Fit to window') + tbtn('snapb', 'magnet', 'Snap to guides') + '</div>' +
        '<div id="dinfo"></div>' +
      '</div>' +
      '<div id="wsLogic" class="wsp" hidden>' +
        '<div id="codebar"><div class="who" id="who"></div><div class="sp"></div>' + tbtn('bzout', 'minus', 'Smaller') + '<span id="bzoomv">100%</span>' + tbtn('bzin', 'plus', 'Bigger') + '</div>' +
        '<div id="canvas"><div id="canvas-in"></div><div class="empty" id="empty">Drag blocks here from the left. Blocks snap onto each other, and you can click a stack to run it in the preview!</div></div>' +
        '<div id="mini"><div class="mh"><b>Preview</b><span id="mst">Not running</span><i class="sp"></i>' + tbtn('mflag', 'play', 'Run the app here') + tbtn('mstop', 'stop', 'Stop') + tbtn('mtog', 'chevD', 'Show or hide the preview') + '</div><div id="mstage"><div id="mscreen"></div><div id="mtoast"></div></div></div>' +
      '</div>' +
    '</section>' +
    '<div class="split" id="sp2" title="Drag to resize, double click to hide"></div>' +
    '<aside id="right" class="panel"><div id="tabs" role="tablist"><button data-t="explorer" class="on" role="tab">' + ic('explorer') + 'Explorer</button><button data-t="props" role="tab">' + ic('props') + 'Properties</button></div><div id="pane"></div></aside>' +
  '</div>' +
  '<div id="testmode" hidden><div id="tbar"><b>Test mode</b><span id="tsize"></span><span class="sp"></span><span id="tnote">Resize the window to see how your app adapts</span><button class="tb run stopt" id="tstop" title="Close test mode (Esc)">' + ic('stop') + '<span>Close</span></button></div><div id="troot"></div></div>' +
  '<div id="toast"></div><input type="file" id="file" accept=".json,.omiapp,application/json" hidden>';

/* ---- 10-logic.js ---- */
let zoom = 1;   // zoom of the block canvas
const touch = () => store();
/* Omicron editor, part 3: the Logic workspace. The block editor is the old Scratch-style one, unchanged in how it works: blocks, snapping, scripts per node. */
  // ---------- blocks ----------
  const ORDER = ['Events', 'Control', 'Sensing', 'Nodes', 'Signals', 'Variables', 'Lists', 'Operators', 'Output', 'Suave'];
  const OPS = { math: ['+', '-', '*', '/', '%', '^'], cmp: ['=', '!=', '<', '>', '<=', '>='], logic: ['and', 'or'], ofspart: ['scale', 'offset'] };
  const SPEC = {
    start: { k: 'hat', cat: 'Events', parts: ['when the app starts'] },
    when: { k: 'hat', cat: 'Events', parts: ['when', { key: 'node', kind: 'node' }, { key: 'event', kind: 'event' }] },
    recv: { k: 'hat', cat: 'Signals', parts: ['when I receive', { key: 'name', kind: 'text', def: 'go' }] },
    wait: { k: 'stack', cat: 'Control', parts: ['wait', { key: 'v', kind: 'expr', def: 1 }, 'seconds'] },
    repeat: { k: 'c', cat: 'Control', parts: ['repeat', { key: 'v', kind: 'expr', def: 3 }] },
    forever: { k: 'c', cat: 'Control', cap: true, parts: ['forever'] },
    if: { k: 'c', cat: 'Control', els: true, parts: ['if', { key: 'cond', kind: 'bool' }, 'then'] },
    waituntil: { k: 'stack', cat: 'Control', parts: ['wait until', { key: 'cond', kind: 'bool' }] },
    until: { k: 'c', cat: 'Control', parts: ['repeat until', { key: 'cond', kind: 'bool' }] },
    stopall: { k: 'stack', cat: 'Control', cap: true, parts: ['stop all'] },
    set: { k: 'stack', cat: 'Nodes', parts: ['set', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'to', { key: 'v', kind: 'expr' }] },
    change: { k: 'stack', cat: 'Nodes', parts: ['change', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    show: { k: 'stack', cat: 'Nodes', parts: ['show', { key: 'node', kind: 'node' }] },
    hide: { k: 'stack', cat: 'Nodes', t: 'show', extra: { on: false }, parts: ['hide', { key: 'node', kind: 'node' }] },
    call: { k: 'stack', cat: 'Nodes', parts: ['tell', { key: 'node', kind: 'node' }, 'to', { key: 'method', kind: 'method' }] },
    get: { k: 'rep', cat: 'Nodes', parts: [{ key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }] },
    emit: { k: 'stack', cat: 'Signals', parts: ['send signal', { key: 'name', kind: 'text', def: 'go' }, 'with', { key: 'v', kind: 'expr' }] },
    sig: { k: 'rep', cat: 'Signals', parts: ['signal value'] },
    setvar: { k: 'stack', cat: 'Variables', parts: ['set', { key: 'name', kind: 'var' }, 'to', { key: 'v', kind: 'expr', def: 0 }] },
    chgvar: { k: 'stack', cat: 'Variables', parts: ['change', { key: 'name', kind: 'var' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    var: { k: 'rep', cat: 'Variables', parts: [{ key: 'name', kind: 'var' }] },
    math: { k: 'rep', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'math' }, { key: 'b', kind: 'expr', def: 0 }] },
    join: { k: 'rep', cat: 'Operators', parts: ['join', { key: 'a', kind: 'expr', def: 'Hello ' }, { key: 'b', kind: 'expr', def: 'world' }] },
    rand: { k: 'rep', cat: 'Operators', parts: ['pick random', { key: 'a', kind: 'expr', def: 1 }, 'to', { key: 'b', kind: 'expr', def: 10 }] },
    round: { k: 'rep', cat: 'Operators', parts: ['round', { key: 'a', kind: 'expr', def: 0 }] },
    len: { k: 'rep', cat: 'Operators', parts: ['length of', { key: 'a', kind: 'expr', def: '' }] },
    cmp: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'cmp' }, { key: 'b', kind: 'expr', def: 0 }] },
    logic: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'bool' }, { key: 'op', kind: 'op', ops: 'logic' }, { key: 'b', kind: 'bool' }] },
    not: { k: 'bool', cat: 'Operators', parts: ['not', { key: 'a', kind: 'bool' }] },
    say: { k: 'stack', cat: 'Output', parts: ['say', { key: 'v', kind: 'expr', def: 'Hello!' }] },
    // Suave: the language of Radii Office, running inside the app. In Suave code: node_get(name, prop), node_set(name, prop, value), app_emit(signal, value), app_say(text), var_get(name), var_set(name, value)
    suavecode: { k: 'stack', cat: 'Suave', parts: ['run Suave', { key: 'code', kind: 'text', def: 'app_say("Hello from Suave!")' }] },
    suaveval: { k: 'rep', cat: 'Suave', parts: ['Suave', { key: 'code', kind: 'text', def: '2 + 3' }] },
    suavecall: { k: 'rep', cat: 'Suave', parts: ['Suave function', { key: 'fn', kind: 'text', def: 'double' }, 'of', { key: 'a', kind: 'expr', def: 21 }] },
    // Events and Control extras
    whenkey: { k: 'hat', cat: 'Events', parts: ['when key', { key: 'key', kind: 'text', def: 'space' }, 'is pressed'] },
    whenscreen: { k: 'hat', cat: 'Events', parts: ['when the screen size changes'] },
    stopthis: { k: 'stack', cat: 'Control', cap: true, t: 'stop', parts: ['stop this script'] },
    // Sensing
    keyp: { k: 'bool', cat: 'Sensing', parts: ['key', { key: 'a', kind: 'expr', def: 'space' }, 'pressed?'] },
    mdown: { k: 'bool', cat: 'Sensing', parts: ['mouse button pressed?'] },
    mousex: { k: 'rep', cat: 'Sensing', parts: ['mouse x'] },
    mousey: { k: 'rep', cat: 'Sensing', parts: ['mouse y'] },
    isvis: { k: 'bool', cat: 'Sensing', parts: [{ key: 'node', kind: 'node' }, 'is visible?'] },
    dist: { k: 'rep', cat: 'Sensing', parts: ['distance from', { key: 'node', kind: 'node' }, 'to', { key: 'node2', kind: 'node' }] },
    touch: { k: 'bool', cat: 'Sensing', parts: [{ key: 'node', kind: 'node' }, 'touching', { key: 'node2', kind: 'node' }, '?'] },
    scrw: { k: 'rep', cat: 'Sensing', parts: ['screen width'] },
    scrh: { k: 'rep', cat: 'Sensing', parts: ['screen height'] },
    // Offset Values: a Scale (a share of the parent, in percent) plus an Offset (pixels), kept together as one value
    ofs: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: ['offset', { key: 'a', kind: 'expr', def: 50 }, '% +', { key: 'b', kind: 'expr', def: 20 }, 'px'] },
    px: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: [{ key: 'a', kind: 'expr', def: 100 }, 'px'] },
    pct: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: [{ key: 'a', kind: 'expr', def: 50 }, '% of parent'] },
    ofsget: { k: 'rep', cat: 'Nodes', col: 'Offset', parts: [{ key: 'part', kind: 'op', ops: 'ofspart' }, 'of', { key: 'a', kind: 'expr', def: 0 }] },
    // Lists (kept in variables)
    newlist: { k: 'stack', cat: 'Lists', parts: ['make', { key: 'name', kind: 'var' }, 'an empty list'] },
    ladd: { k: 'stack', cat: 'Lists', parts: ['add', { key: 'v', kind: 'expr', def: 'thing' }, 'to list', { key: 'name', kind: 'var' }] },
    ldel: { k: 'stack', cat: 'Lists', parts: ['delete item', { key: 'i', kind: 'expr', def: 1 }, 'of list', { key: 'name', kind: 'var' }] },
    lset: { k: 'stack', cat: 'Lists', parts: ['replace item', { key: 'i', kind: 'expr', def: 1 }, 'of', { key: 'name', kind: 'var' }, 'with', { key: 'v', kind: 'expr', def: 'thing' }] },
    lget: { k: 'rep', cat: 'Lists', parts: ['item', { key: 'i', kind: 'expr', def: 1 }, 'of list', { key: 'name', kind: 'var' }] },
    llen: { k: 'rep', cat: 'Lists', parts: ['length of list', { key: 'name', kind: 'var' }] },
    lhas: { k: 'bool', cat: 'Lists', parts: ['list', { key: 'name', kind: 'var' }, 'contains', { key: 'v', kind: 'expr', def: 'thing' }, '?'] },
    // Operators extras
    contains: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 'apple pie' }, 'contains', { key: 'b', kind: 'expr', def: 'pie' }, '?'] },
    tonum: { k: 'rep', cat: 'Operators', parts: ['convert', { key: 'a', kind: 'expr', def: '12' }, 'to number'] },
    totext: { k: 'rep', cat: 'Operators', parts: ['convert', { key: 'a', kind: 'expr', def: 12 }, 'to text'] },
    beep: { k: 'stack', cat: 'Output', parts: ['play beep', { key: 'v', kind: 'expr', def: 440 }, 'Hz'] }
  };
  // "set position of Button to x [ ] y [ ]" and "set size ... width [ ] height [ ]": two inputs, each takes a number (pixels) or an Offset Value
  const isVirt = (b) => b.t === 'set' && (b.prop === 'position' || b.prop === 'size');
  function partsOf(b, sp) {
    if (!isVirt(b)) return sp.parts;
    if (!b.v2) b.v2 = { lit: 0 };
    return ['set', sp.parts[1], 'of', sp.parts[3], b.prop === 'position' ? 'x' : 'width', sp.parts[5], b.prop === 'position' ? 'y' : 'height', { key: 'v2', kind: 'expr' }];
  }
  const specId = (b) => (b.t === 'show' ? (b.on === false ? 'hide' : 'show') : b.t === 'stop' ? 'stopthis' : b.t);
  const firstVar = () => Object.keys(proj.vars || {})[0] || '';
  function newBlock(id) {
    const sp = SPEC[id], b = Object.assign({ t: sp.t || id }, sp.extra || {});
    sp.parts.forEach((p) => {
      if (typeof p === 'string') return;
      if (p.kind === 'node') b[p.key] = 'this'; else if (p.kind === 'expr') b[p.key] = { lit: p.def == null ? '' : p.def }; else if (p.kind === 'bool') b[p.key] = null;
      else if (p.kind === 'op') b[p.key] = OPS[p.ops][0]; else if (p.kind === 'text') b[p.key] = p.def || ''; else if (p.kind === 'method') b[p.key] = 'start'; else if (p.kind === 'var') b[p.key] = firstVar(); else b[p.key] = '';
    });
    if (sp.k === 'c') { b.body = []; if (sp.els) b.els = []; }
    return b;
  }
  // ---------- drawing blocks ----------
  const nodeOptions = () => [['this', 'this node']].concat(proj.nodes.filter((n) => !isMod(n)).map((n) => [n.id, n.name]));
  const typeFor = (ref, owner) => { const n = nodeOf(ref === 'this' ? owner : ref); return n ? n.type : 'label'; };
  function sel2(list, cur, onch, labelOf) { const s = el('select'); list.forEach((v) => { const o = el('option', '', esc(labelOf ? labelOf(v) : v)); o.value = Array.isArray(v) ? v[0] : v; if (Array.isArray(v)) o.textContent = v[1]; s.appendChild(o); }); s.value = cur; s.addEventListener('change', () => onch(s.value)); return s; }
  const fitIn = (i) => { i.style.width = Math.max(3, Math.min(18, String(i.value).length + 1.4)) + 'ch'; return i; };
  function renderInput(p, b, owner, redo) {
    if (p.kind === 'node') return sel2(nodeOptions(), b[p.key], (v) => { b[p.key] = v; redo(); touch(); });
    if (p.kind === 'prop') { const ty = typeFor(b.node, owner), list = (SCHEMA[ty] || []).filter((x) => x[2] !== 'arrange').map((x) => x[0]); if (b.t === 'set' && TYPES[ty] && TYPES[ty].geo) list.push('position', 'size'); if (!list.includes(b[p.key])) b[p.key] = list[0]; return sel2(list, b[p.key], (v) => { b[p.key] = v; redo(); touch(); }); }
    if (p.kind === 'event') { const list = TYPES[typeFor(b.node, owner)].events; if (!list.some((x) => x[0] === b[p.key])) b[p.key] = list[0] ? list[0][0] : ''; const s = sel2(list.length ? list : [['', '(no events)']], b[p.key], (v) => { b[p.key] = v; touch(); }); return s; }
    if (p.kind === 'method') { const list = METHODS[typeFor(b.node, owner)] || ['click']; if (!list.includes(b[p.key])) b[p.key] = list[0]; return sel2(list, b[p.key], (v) => { b[p.key] = v; touch(); }); }
    if (p.kind === 'op') return sel2(OPS[p.ops], b[p.key], (v) => { b[p.key] = v; touch(); });
    if (p.kind === 'var') { const list = Object.keys(proj.vars); if (b[p.key] && !list.includes(b[p.key])) list.push(b[p.key]); if (!list.length) list.push(''); return sel2(list, b[p.key], (v) => { b[p.key] = v; touch(); }, (v) => v || '(make a variable)'); }
    if (p.kind === 'text') { const w = el('span', 'slot'), i = el('input'); i.value = b[p.key]; fitIn(i); i.addEventListener('input', () => { b[p.key] = i.value; fitIn(i); touch(); }); w.appendChild(i); return w; }
    const w = el('span', 'slot' + (p.kind === 'bool' ? ' bool' : '')); w.__set = (v) => { b[p.key] = v; redo(); touch(); }; w.__kind = p.kind;
    const v = b[p.key];
    if (v && v.t && v.t !== 'lit') w.appendChild(renderRep(v, owner, redo, (nv) => { b[p.key] = nv; redo(); touch(); }));
    else if (p.kind === 'expr') { const i = el('input'); i.value = v && v.lit != null ? v.lit : ''; fitIn(i); i.addEventListener('input', () => { b[p.key] = { lit: i.value }; fitIn(i); touch(); }); w.appendChild(i); }
    return w;
  }
  function renderRep(x, owner, redo, setSelf) {
    const sp = SPEC[x.t]; const r = el('span', 'rep' + (sp.k === 'bool' ? ' bool' : '') + (sp.shape ? ' ' + sp.shape : '')); r.style.setProperty('--c', 'var(--c-' + (sp.col || sp.cat) + ')');
    sp.parts.forEach((p) => { if (typeof p === 'string') r.appendChild(el('span', '', esc(p))); else r.appendChild(renderInput(p, x, owner, redo)); });
    r.__rep = { x: x, set: setSelf }; return r;
  }
  function renderBlock(b, list, i, owner, redo) {
    const id = specId(b), sp = SPEC[id];
    const e = el('div', 'blk' + (sp.k === 'hat' ? ' hat' : '') + (sp.k === 'c' ? ' cblk' : '') + (sp.cap ? ' cap' : '')); e.style.setProperty('--c', 'var(--c-' + (sp.col || sp.cat) + ')'); e.__blk = { list: list, i: i, b: b };
    const head = sp.k === 'c' ? el('div', 'head') : e;
    partsOf(b, sp).forEach((p) => { if (typeof p === 'string') head.appendChild(el('span', '', esc(p))); else head.appendChild(renderInput(p, b, owner, redo)); });
    if (sp.k === 'c') { e.appendChild(head); e.appendChild(renderBody(b.body, owner, redo)); if (sp.els) { e.appendChild(el('div', 'elsehead', 'else')); e.appendChild(renderBody(b.els, owner, redo)); } e.appendChild(el('div', 'foot')); }
    return e;
  }
  function renderBody(arr, owner, redo) { const c = el('div', 'cbody' + (arr.length ? '' : ' empty')); c.__list = arr; arr.forEach((b, i) => c.appendChild(renderBlock(b, arr, i, owner, redo))); return c; }
  function drawScript() {
    const cv = $('canvas-in'); cv.textContent = ''; cv.style.zoom = zoom; const n = nodeOf(own()); $('empty').style.display = n && n.script.length ? 'none' : '';
    $('bzoomv').textContent = Math.round(zoom * 100) + '%';
    if (!n) return;
    n.script.forEach((st) => { const s = el('div', 'stack'); s.style.left = st.x + 'px'; s.style.top = st.y + 'px'; s.__stack = st; st.blocks.forEach((b, i) => s.appendChild(renderBlock(b, st.blocks, i, n.id, drawScript))); cv.appendChild(s); });
    $('who').innerHTML = '<i class="wi">' + ic(TYPES[n.type].icon) + '</i>' + esc(n.name) + ' <em>' + TYPES[n.type].name + '</em>';
  }

  // ---------- dragging and snapping ----------
  let drag = null, press = null;
  const stackOfEl = (e) => { const s = e.closest('.stack'); return s ? s.__stack : null; };
  document.addEventListener('pointerdown', (e) => {
    if (mode !== 'logic' || e.button !== 0 || /^(INPUT|SELECT|OPTION|TEXTAREA)$/.test(e.target.tagName) || !app.contains(e.target)) return;
    const inPal = e.target.closest('#tbody'), src = e.target.closest('.blk, .rep');
    if (!src || !(inPal || e.target.closest('#canvas'))) return;
    const rep = e.target.closest('.rep');
    let origin = null;
    if (inPal) { const root = src.closest('.pal-blk'); const first = root && [...root.children].find((c) => c.__pal); if (!first) return; origin = { pal: first.__pal, isRep: first.classList.contains('rep'), rect: first.getBoundingClientRect() }; }
    else if (rep && rep.__rep) origin = { rep: rep.__rep, rect: rep.getBoundingClientRect() };
    else { const blk = e.target.closest('.blk'); if (!blk || !blk.__blk) return; origin = { blk: blk.__blk, rect: blk.getBoundingClientRect(), stack: stackOfEl(blk) }; }
    press = { x: e.clientX, y: e.clientY, origin: origin, id: e.pointerId };
    e.preventDefault();
  });
  document.addEventListener('pointermove', (e) => {
    if (press && !drag && Math.hypot(e.clientX - press.x, e.clientY - press.y) > 4) startDrag(e);
    if (drag) moveDrag(e);
  });
  document.addEventListener('pointerup', (e) => {
    if (drag) { endDrag(e); press = null; return; }
    if (press) { const o = press.origin; press = null; if (o.blk && o.stack) clickRun(o.stack); }
  });
  function startDrag(e) {
    const o = press.origin; let items, kind;
    const n = nodeOf(own());
    if (o.pal) { items = [o.pal.make()]; kind = o.isRep ? 'rep' : 'stack'; }
    else if (o.rep) { items = [o.rep.x]; kind = 'rep'; o.rep.set({ lit: '' }); }
    else { items = o.blk.list.splice(o.blk.i); kind = 'stack'; n.script = n.script.filter((s) => s.blocks.length); }
    drag = { items: items, kind: kind, ox: (press.x - o.rect.left) * (o.pal ? zoom : 1), oy: (press.y - o.rect.top) * (o.pal ? zoom : 1) };
    const g = el('div', 'ghost'); g.style.zoom = zoom;
    if (kind === 'rep') g.appendChild(renderRep(items[0], n.id, () => {}, () => {})); else { const w = el('div', 'stack'); w.style.position = 'static'; items.forEach((b, i) => w.appendChild(renderBlock(b, items, i, n.id, () => {}))); g.appendChild(w); }
    document.body.appendChild(g); drag.g = g; drag.bar = el('div', 'snapbar'); drag.bar.style.display = 'none'; document.body.appendChild(drag.bar);
    if (!o.pal) { drawScript(); }
    collect(); moveDrag(e);
  }
  function collect() {
    const t = [], cv = $('canvas-in'); drag.t = t; drag.slots = [];
    cv.querySelectorAll('.stack').forEach((s) => { const f = s.firstElementChild; if (f) { const r = f.getBoundingClientRect(); t.push({ kind: 'before', stack: s.__stack, x: r.left, y: r.top, hat: f.classList.contains('hat') }); } });
    cv.querySelectorAll('.blk').forEach((b) => { const bb = b.__blk; if (!bb) return; const sp = SPEC[specId(bb.b)]; if (sp.cap) return; const r = b.getBoundingClientRect(); t.push({ kind: 'after', list: bb.list, i: bb.i + 1, x: r.left, y: r.bottom }); });
    cv.querySelectorAll('.cbody').forEach((c) => { const r = c.getBoundingClientRect(); t.push({ kind: 'into', list: c.__list, i: 0, x: r.left, y: r.top }); });
    cv.querySelectorAll('.slot').forEach((s) => { if (s.__set) drag.slots.push(s); });
  }
  function moveDrag(e) {
    const g = drag.g; g.style.left = e.clientX - drag.ox + 'px'; g.style.top = e.clientY - drag.oy + 'px';
    document.querySelectorAll('.slot.hot').forEach((x) => x.classList.remove('hot')); drag.bar.style.display = 'none'; drag.target = null;
    const cvr = $('canvas').getBoundingClientRect(), overCanvas = e.clientX > cvr.left && e.clientX < cvr.right && e.clientY > cvr.top && e.clientY < cvr.bottom;
    // only dropping on the toolbox throws blocks away (like Scratch's palette); anywhere else they stay in the workspace
    const tr = $('toolbox').getBoundingClientRect(), overTool = e.clientX > tr.left && e.clientX < tr.right && e.clientY > tr.top && e.clientY < tr.bottom;
    $('toolbox').classList.toggle('dropdel', overTool);
    if (overTool) { drag.target = { del: true }; return; }
    if (!overCanvas) { drag.target = { free: true }; return; }
    if (drag.kind === 'rep') {
      let best = null, ba = 1e9;
      drag.slots.forEach((s) => { const r = s.getBoundingClientRect(); if (e.clientX > r.left - 8 && e.clientX < r.right + 8 && e.clientY > r.top - 8 && e.clientY < r.bottom + 8) { const a = r.width * r.height; if (a < ba) { ba = a; best = s; } } });
      if (best) { best.classList.add('hot'); drag.target = { slot: best }; }
      return;
    }
    const gr = g.getBoundingClientRect(), hatFirst = SPEC[specId(drag.items[0])].k === 'hat', capLast = !!SPEC[specId(drag.items[drag.items.length - 1])].cap;
    let best = null, bd = 34 * Math.max(1, zoom);
    drag.t.forEach((t) => {
      let d;
      if (t.kind === 'before') { if (capLast || t.hat) return; d = Math.hypot(gr.left - t.x, gr.bottom - t.y); }
      else { if (hatFirst) return; d = Math.hypot(gr.left - t.x, gr.top - t.y); }
      if (d < bd) { bd = d; best = t; }
    });
    if (best) { drag.target = best; const b = drag.bar; b.style.display = 'block'; b.style.left = best.x + 'px'; b.style.top = best.y - 3 + 'px'; }
    else drag.target = { free: true };
  }
  function endDrag(e) {
    $('toolbox').classList.remove('dropdel'); const d = drag; drag = null; const gr0 = d.g.getBoundingClientRect(); d.g.remove(); d.bar.remove();
    { const c = $('canvas').getBoundingClientRect(), w = gr0.width, h = gr0.height; var gr = { left: Math.max(c.left + 8, Math.min(gr0.left, c.right - Math.min(w, 120) - 8)), top: Math.max(c.top + 8, Math.min(gr0.top, c.bottom - Math.min(h, 60) - 8)), width: w, height: h, right: gr0.right, bottom: gr0.bottom }; } document.querySelectorAll('.slot.hot').forEach((x) => x.classList.remove('hot'));
    const n = nodeOf(own()), t = d.target;
    if (!t || t.del) { /* dropped on the palette or outside: the blocks are thrown away */ }
    else if (d.kind === 'rep') { if (t.slot) { t.slot.__set(d.items[0]); n.script = n.script.filter((s) => s.blocks.length); finish(); return; } }
    else if (t.list) t.list.splice(t.i, 0, ...d.items);
    else if (t.kind === 'before') { t.stack.blocks.unshift(...d.items); const c = cvPos(gr); t.stack.x = c.x; t.stack.y = c.y; }
    else if (t.free) { const c = cvPos(gr); n.script.push({ x: c.x, y: c.y, blocks: d.items }); }
    n.script = n.script.filter((s) => s.blocks.length); finish();
  }
  function cvPos(gr) { const r = $('canvas-in').getBoundingClientRect(); return { x: Math.max(6, Math.round((gr.left - r.left) / zoom)), y: Math.max(6, Math.round((gr.top - r.top) / zoom)) }; }
  function finish() { drawScript(); touch(); snap(); drawLogicBox(); drawMini(); }
  function clickRun(st) { const owner = own(); startMini(); setTimeout(() => { if (mini) mini.runStack(owner, st.blocks); }, 30); }
  // right click: duplicate or delete a block, clean up the canvas
  let ctx = null;
  const closeCtx = () => { if (ctx) { ctx.remove(); ctx = null; } };
  document.addEventListener('pointerdown', (e) => { if (ctx && !ctx.contains(e.target)) closeCtx(); }, true);
  $('canvas').addEventListener('contextmenu', (e) => {
    e.preventDefault(); closeCtx(); const n = nodeOf(own()), blk = e.target.closest('.blk'), m = el('div', 'ctx');
    const add = (t, f) => { const b = el('button', '', t); b.type = 'button'; b.addEventListener('click', () => { closeCtx(); f(); }); m.appendChild(b); };
    if (blk && blk.__blk) { const bb = blk.__blk, st = stackOfEl(blk);
      add('Duplicate', () => { const copy = clone(bb.list.slice(bb.i)); const r = blk.getBoundingClientRect(), c = cvPos({ left: r.left + 30, top: r.top + 30 }); n.script.push({ x: c.x, y: c.y, blocks: copy }); finish(); });
      add('Delete block', () => { bb.list.splice(bb.i, 1); n.script = n.script.filter((s) => s.blocks.length); finish(); });
      if (st && bb.list === st.blocks && bb.i === 0 && st.blocks.length > 1) add('Delete whole stack', () => { n.script = n.script.filter((s) => s !== st); finish(); });
    } else { add('Clean up blocks', () => { let y = 20; n.script.sort((a, b) => a.y - b.y).forEach((s) => { s.x = 20; s.y = y; const h = [...$('canvas-in').querySelectorAll('.stack')].find((q) => q.__stack === s); y += (h ? h.getBoundingClientRect().height / zoom : 60) + 24; }); finish(); }); add('Undo', () => goHist(-1)); add('Redo', () => goHist(1)); }
    document.body.appendChild(m); m.style.left = Math.min(e.clientX, innerWidth - 190) + 'px'; m.style.top = Math.min(e.clientY, innerHeight - 140) + 'px'; ctx = m;
  });

// ---------- Logic categories and toolbox: categories on the left, the blocks of the chosen category beside them ----------
const catSel = { design: 'UI', logic: 'Events' };
const blockText = (k) => k + ' ' + SPEC[k].parts.map((p) => (typeof p === 'string' ? p : p.key)).join(' ');
function drawLogicBox() {
  const p = $('tbody'), keep = p.scrollTop, q = $('q').value.trim().toLowerCase(); p.textContent = '';
  const cats = q ? ORDER : [catSel.logic];
  let any = false;
  cats.forEach((cat) => {
    const keys = Object.keys(SPEC).filter((k) => SPEC[k].cat === cat && (!q || blockText(k).toLowerCase().includes(q) || cat.toLowerCase().includes(q)));
    const vars = cat === 'Variables' && !q, lists = cat === 'Lists' && !q;
    if (!keys.length && !vars && !lists) return;
    any = true;
    const h = el('h3', 'bh', '<i></i>' + cat); h.style.setProperty('--cc', 'var(--c-' + cat + ')'); p.appendChild(h);
    if (vars) {
      const mk = el('button', 'mkvar', 'Make a variable'); mk.type = 'button'; mk.addEventListener('click', () => { const n = (prompt('Name of the new variable:') || '').trim().replace(/\s+/g, '_'); if (!n) return; if (!(n in proj.vars)) proj.vars[n] = 0; changed(); }); p.appendChild(mk);
      Object.keys(proj.vars).forEach((name) => { const w = el('div', 'pal-blk'); const cb = el('input'); cb.type = 'checkbox'; cb.checked = !!proj.watch[name]; cb.title = 'Show in the app'; cb.addEventListener('change', () => { proj.watch[name] = cb.checked; changed(false); }); const x = { t: 'var', name: name }; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => ({ t: 'var', name: name }) }; w.append(cb, r); p.appendChild(w); });
    }
    if (lists) {
      const mk = el('button', 'mkvar', 'Make a list'); mk.type = 'button'; mk.addEventListener('click', () => { const n = (prompt('Name of the new list:') || '').trim().replace(/\s+/g, '_'); if (!n) return; if (!(n in proj.vars)) proj.vars[n] = []; changed(); }); p.appendChild(mk);
      Object.keys(proj.vars).filter((n) => Array.isArray(proj.vars[n])).forEach((name) => { const w = el('div', 'pal-blk'); const x = { t: 'var', name: name }; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => ({ t: 'var', name: name }) }; w.appendChild(r); p.appendChild(w); });
    }
    keys.forEach((k) => {
      const w = el('div', 'pal-blk'), sp = SPEC[k];
      if (sp.k === 'rep' || sp.k === 'bool') { const x = newBlock(k); x.t = k; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => Object.assign(newBlock(k), { t: k }) }; w.appendChild(r); }
      else { const b = newBlock(k), e = renderBlock(b, [b], 0, own(), () => {}); e.__pal = { make: () => newBlock(k) }; w.appendChild(e); }
      p.appendChild(w);
    });
  });
  if (!any) p.appendChild(el('p', 'note', 'No blocks match that.'));
  p.scrollTop = keep;
}
$('bzin').addEventListener('click', () => { zoom = Math.min(1.6, +(zoom + 0.15).toFixed(2)); drawScript(); });
$('bzout').addEventListener('click', () => { zoom = Math.max(0.55, +(zoom - 0.15).toFixed(2)); drawScript(); });

/* ---- 20-design.js ---- */
/* Omicron editor, part 4: the Design workspace. The stage is always DW x DH design pixels (16:9). It is only scaled to fit the window, so resizing panels never changes the app being designed. */
const view = { z: 1, fit: true };
let multi = [], mq = null;   // multi: the ids selected together (marquee or Shift+click); mq: the marquee being dragged
const selIds = () => (multi.length > 1 ? multi : [sel]);
let designRt = null, Z = 1, snapOn = true, spaceDown = false, dd = null, rafId = 0;
const pick = (id) => $('screen').querySelector('[data-nid="' + id + '"]');
const parentFree = (n) => !!n && !!n.parent && arrangeOf(n.parent) === 'free';

function fitZoom() { const v = $('dview'), w = v.clientWidth - 70, h = v.clientHeight - 70; if (w <= 0 || h <= 0) return view.z; return Math.max(0.1, Math.min(2, Math.min(w / DW, h / DH))); }
function applyZoom() {
  Z = view.fit ? fitZoom() : view.z;
  const st = $('stage'), sw = $('swrap'); st.style.transform = 'scale(' + Z + ')'; st.style.setProperty('--z', Z);
  sw.style.width = Math.round(DW * Z) + 'px'; sw.style.height = Math.round(DH * Z) + 'px';
  $('zoomv').textContent = Math.round(Z * 100) + '%'; $('fitb').classList.toggle('on', view.fit); $('snapb').classList.toggle('on', snapOn);
  drawOverlay();
}
function zoomTo(z, keepFit) { view.fit = !!keepFit; view.z = Math.max(0.1, Math.min(4, z)); applyZoom(); }
function zoomStep(dir) { const steps = [0.1, 0.25, 0.33, 0.5, 0.67, 0.75, 1, 1.25, 1.5, 2, 3, 4]; const cur = Z; let nz; if (dir > 0) nz = steps.find((s) => s > cur + 0.01) || 4; else nz = [...steps].reverse().find((s) => s < cur - 0.01) || 0.1; zoomTo(nz); }

function drawDesign() {
  if (!proj) return;
  if (designRt) designRt.stop();
  designRt = OmiRT(clone(proj), $('screen'), { design: true, say: () => { }, error: () => { } });
  $('screen').className = 'design'; drawOverlay();
}
function relRect(e) { const sr = $('stage').getBoundingClientRect(), r = e.getBoundingClientRect(); return { x: (r.left - sr.left) / Z, y: (r.top - sr.top) / Z, w: r.width / Z, h: r.height / Z }; }
function hit(x, y) { for (const e of document.elementsFromPoint(x, y)) { if (e.dataset && e.dataset.nid && $('screen').contains(e)) return e.dataset.nid; } return null; }

const HANDLES = ['nw', 'n', 'ne', 'e', 'se', 's', 'sw', 'w'];
function canResize(n) { return isGeo(n) && !isMod(n) && (n.props.dim || parentFree(n)) && !n.props.rot; }
function drawOverlay() {
  const ov = $('ov'); ov.textContent = ''; if (mode !== 'design' || !proj) return;
  const n = nodeOf(sel); if (!n) return;
  const tid = isMod(n) ? n.parent : n.id, e = pick(tid);
  $('dinfo').textContent = designHint(n);
  if (!e) return;
  if (multi.length > 1) {
    multi.forEach((id, i) => { const t = pick(id); if (!t) return; const q = relRect(t), m = el('div', 'selbox multi' + (id === sel ? ' prime' : '')); m.style.cssText = 'left:' + q.x + 'px;top:' + q.y + 'px;width:' + q.w + 'px;height:' + q.h + 'px'; ov.appendChild(m); });
    $('dinfo').textContent = multi.length + ' objects selected: drag one to move them together, Shift+click adds or removes';
    return;
  }
  const r = relRect(e), b = el('div', 'selbox' + (isMod(n) ? ' mod' : '')); b.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px';
  b.appendChild(el('span', 'sellbl', esc(nodeOf(tid).name)));
  if (canResize(nodeOf(tid))) {
    const flowOnly = !parentFree(nodeOf(tid));
    HANDLES.filter((h) => !flowOnly || /^(e|s|se)$/.test(h)).forEach((h) => { const d = el('i', 'hnd h-' + h); d.dataset.h = h; d.style.left = (h.includes('w') ? 0 : h.includes('e') ? r.w : r.w / 2) + 'px'; d.style.top = (h.includes('n') ? 0 : h.includes('s') ? r.h : r.h / 2) + 'px'; b.appendChild(d); });
  }
  ov.appendChild(b);
}
function designHint(n) {
  if (!n) return '';
  if (isMod(n)) return TYPES[n.type].name + ' is a modifier: it changes ' + ((nodeOf(n.parent) || {}).name || 'its parent') + ' and is not drawn in the app';
  if (isGeo(n) && !parentFree(n)) return 'This object follows its container (' + arrangeOf(n.parent) + '). Set the container to Free to drag it around';
  return '';
}
function guides(list) { const ov = $('ov'); ov.querySelectorAll('.guide').forEach((g) => g.remove()); list.forEach((g) => { const d = el('i', 'guide ' + g.axis); if (g.axis === 'x') d.style.left = g.pos + 'px'; else d.style.top = g.pos + 'px'; ov.appendChild(d); }); }
/* dragging objects onto another container makes them its children (and dragging them out onto the Screen or a parent frees them): the container under the pointer, never the object itself or something inside it */
function dropContainer(x, y, ids) {
  const dragEls = ids.map(pick).filter(Boolean);
  for (const e of document.elementsFromPoint(x, y)) {
    if (!e.dataset || !e.dataset.nid || !$('screen').contains(e) || dragEls.some((d) => d === e || d.contains(e))) continue;
    const t = nodeOf(e.dataset.nid); if (!t || !isCont(t)) continue;
    if (ids.every((id) => canParent(nodeOf(id), t))) return t.id;
  }
  return null;
}
function dropHint(id) { $('ov').querySelectorAll('.droptgt').forEach((x) => x.remove()); const e = id && pick(id); if (!e) return; const q = relRect(e), b = el('div', 'droptgt'); b.style.cssText = 'left:' + q.x + 'px;top:' + q.y + 'px;width:' + q.w + 'px;height:' + q.h + 'px'; b.appendChild(el('span', 'sellbl', 'Drop inside ' + esc(nodeOf(id).name))); $('ov').appendChild(b); }
function reparentOnCanvas(ids, parentId) {
  ids.forEach((id) => {
    const n = nodeOf(id), e = pick(id), pe = pick(parentId); if (!n || !e || !pe) return;
    const q = relRect(e), pr = relRect(pe), an = n.props.anchor || { x: 0, y: 0 };
    n.props.dim = { xs: 0, xo: Math.round(q.w), ys: 0, yo: Math.round(q.h) };                       // sizes become plain pixels so nothing jumps in the new parent
    n.props.pos = { xs: 0, xo: Math.round(q.x - pr.x + an.x * q.w), ys: 0, yo: Math.round(q.y - pr.y + an.y * q.h) };
    n.parent = parentId; proj.nodes = proj.nodes.filter((x) => x !== n); proj.nodes.push(n);
  });
  closed.delete(parentId); sel = ids[ids.length - 1]; multi = ids.length > 1 ? ids : []; changed();
}
function redraw() { if (rafId) return; rafId = requestAnimationFrame(() => { rafId = 0; drawDesign(); if (dd && dd.guides) guides(dd.guides); if (dd && dd.kind === 'move') dropHint(dd.target); }); }

// ---------- picking, moving and resizing with the mouse ----------
$('ov').addEventListener('pointerdown', (e) => {
  if (e.button !== 0 || spaceDown) return;
  const h = e.target.dataset && e.target.dataset.h;
  if (h) return startResize(e, h);
  const id = hit(e.clientX, e.clientY), rootId = proj.nodes[0].id;
  if (e.shiftKey && id && id !== rootId) {                      // Shift+click adds or removes one object
    const cur = multi.length > 1 ? multi.slice() : [sel].filter((x) => x && x !== rootId), i = cur.indexOf(id);
    if (i >= 0) cur.splice(i, 1); else cur.push(id);
    multi = cur.length > 1 ? cur : []; sel = cur.length ? cur[cur.length - 1] : rootId; drawPane(); drawOverlay(); return;
  }
  if (!id || id === rootId) { startMarquee(e); return; }      // empty canvas: drag a selection rectangle
  if (!(multi.length > 1 && multi.includes(id))) { multi = []; if (id !== sel) select(id, true); }
  startMove(e);
});
$('ov').addEventListener('dblclick', () => { if (sel && nodeOf(sel) && nodeOf(sel).type !== 'screen') { tab = 'props'; drawPane(); } });
$('ov').addEventListener('pointermove', (e) => {
  if (dd) return; const ov = $('ov'); ov.querySelectorAll('.hovbox').forEach((x) => x.remove());
  const id = hit(e.clientX, e.clientY); if (!id || id === sel) return; const t = pick(id); if (!t) return;
  const r = relRect(t), b = el('div', 'hovbox'); b.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px'; ov.appendChild(b);
});
$('ov').addEventListener('pointerleave', () => { $('ov').querySelectorAll('.hovbox').forEach((x) => x.remove()); });
function startMove(e) {
  const ids = selIds().filter((id) => { const n = nodeOf(id); return n && !isMod(n) && isGeo(n) && parentFree(n); });
  const n = nodeOf(sel); if (!n || !ids.length) return;
  const targets = ids.map((id) => { const nn = nodeOf(id); nn.props.pos = nn.props.pos || { xs: 0, xo: 0, ys: 0, yo: 0 }; return { id: id, xo: nn.props.pos.xo, yo: nn.props.pos.yo }; });
  const lead = ids.includes(sel) ? sel : ids[0], t = pick(lead); if (!t) return;
  dd = { kind: 'move', lead: lead, targets: targets, multi: ids.length > 1, x: e.clientX, y: e.clientY, rect: relRect(t), prect: relRect(t.parentElement), sibs: [...t.parentElement.children].filter((c) => c !== t && c.dataset && c.dataset.nid && !ids.includes(c.dataset.nid)).map(relRect), moved: false, guides: [] };
  $('ov').querySelectorAll('.hovbox').forEach((x) => x.remove());
}
// marquee: drag a rectangle on the empty canvas; every visible object it touches is selected (a child is left out when its parent is in, so the group moves as one)
function startMarquee(e) {
  const sr = $('stage').getBoundingClientRect(); mq = { x0: (e.clientX - sr.left) / Z, y0: (e.clientY - sr.top) / Z, x: e.clientX, y: e.clientY, shift: e.shiftKey, base: e.shiftKey ? selIds().filter((x) => x !== proj.nodes[0].id) : [], moved: false };
}
function marqueeHits(r) {
  const rootId = proj.nodes[0].id, hits = [];
  $('screen').querySelectorAll('[data-nid]').forEach((e) => {
    const id = e.dataset.nid, n = nodeOf(id); if (id === rootId || !n || isMod(n) || !isGeo(n)) return;
    const c = getComputedStyle(e); if (c.display === 'none' || c.visibility === 'hidden') return;
    const q = relRect(e); if (q.w <= 0 || q.h <= 0) return;
    if (q.x < r.x + r.w && q.x + q.w > r.x && q.y < r.y + r.h && q.y + q.h > r.y) hits.push(id);
  });
  const set = new Set(hits), top = hits.filter((id) => { let p = nodeOf(id).parent; while (p) { if (set.has(p)) return false; p = (nodeOf(p) || {}).parent; } return true; });
  return top;
}
function startResize(e, h) {
  const n = nodeOf(sel); const tid = n && isMod(n) ? n.parent : sel, tn = nodeOf(tid), t = pick(tid); if (!tn || !t) return;
  const p = tn.props, r = relRect(t); if (!p.dim) p.dim = { xs: 0, xo: Math.round(r.w), ys: 0, yo: Math.round(r.h) };
  p.pos = p.pos || { xs: 0, xo: 0, ys: 0, yo: 0 };
  dd = { kind: 'size', h: h, id: tid, x: e.clientX, y: e.clientY, so: { xo: p.dim.xo, yo: p.dim.yo }, po: { xo: p.pos.xo, yo: p.pos.yo }, rect: r, moved: false, free: parentFree(tn), guides: [] };
  e.preventDefault(); e.stopPropagation();
}
window.addEventListener('pointermove', (e) => {
  if (mq) {
    if (!mq.moved && Math.hypot(e.clientX - mq.x, e.clientY - mq.y) < 4) return; mq.moved = true;
    const sr = $('stage').getBoundingClientRect(), x1 = (e.clientX - sr.left) / Z, y1 = (e.clientY - sr.top) / Z, r = { x: Math.min(mq.x0, x1), y: Math.min(mq.y0, y1), w: Math.abs(x1 - mq.x0), h: Math.abs(y1 - mq.y0) };
    const ids = Array.from(new Set(mq.base.concat(marqueeHits(r)))); multi = ids.length > 1 ? ids : []; sel = ids.length ? ids[ids.length - 1] : proj.nodes[0].id;
    drawOverlay(); const m = el('div', 'marq'); m.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px'; $('ov').appendChild(m);
    return;
  }
  if (!dd) return;
  let dx = (e.clientX - dd.x) / Z, dy = (e.clientY - dd.y) / Z;
  if (!dd.moved && Math.hypot(dx, dy) * Z < 3) return; dd.moved = true;
  if (dd.kind === 'move') {
    dd.guides = [];
    if (snapOn && !e.altKey && !dd.multi) {
      const T = 6 / Z, r = dd.rect, pr = dd.prect;
      const xs = [pr.x, pr.x + pr.w / 2, pr.x + pr.w], ys = [pr.y, pr.y + pr.h / 2, pr.y + pr.h];
      dd.sibs.forEach((s) => { xs.push(s.x, s.x + s.w / 2, s.x + s.w); ys.push(s.y, s.y + s.h / 2, s.y + s.h); });
      const best = (lines, a, size) => { let bd = T + 1, bs = null; [a, a + size / 2, a + size].forEach((edge) => lines.forEach((l) => { const d = l - edge; if (Math.abs(d) < Math.abs(bd)) { bd = d; bs = l; } })); return bs === null || Math.abs(bd) > T ? null : { d: bd, at: bs }; };
      const bx = best(xs, r.x + dx, r.w), by = best(ys, r.y + dy, r.h);
      if (bx) { dx += bx.d; dd.guides.push({ axis: 'x', pos: bx.at }); } if (by) { dy += by.d; dd.guides.push({ axis: 'y', pos: by.at }); }
    }
    dd.targets.forEach((t) => { const pp = nodeOf(t.id).props.pos; pp.xo = Math.round(t.xo + dx); pp.yo = Math.round(t.yo + dy); });
    const tg = dropContainer(e.clientX, e.clientY, dd.targets.map((t) => t.id)); dd.target = tg && tg !== nodeOf(dd.lead).parent ? tg : null;
  } else {
    const tn = nodeOf(dd.id), p = tn.props, h = dd.h, ax = (p.anchor || {}).x || 0, ay = (p.anchor || {}).y || 0;
    let w = dd.so.xo, ht = dd.so.yo, px = dd.po.xo, py = dd.po.yo;
    if (h.includes('e')) { w += dx; px += ax * dx; } if (h.includes('w')) { w -= dx; px += (1 - ax) * dx; }
    if (h.includes('s')) { ht += dy; py += ay * dy; } if (h.includes('n')) { ht -= dy; py += (1 - ay) * dy; }
    if (dd.rect.w + (w - dd.so.xo) < 8 || dd.rect.h + (ht - dd.so.yo) < 8) return;
    p.dim.xo = Math.round(w); p.dim.yo = Math.round(ht); if (dd.free) { p.pos.xo = Math.round(px); p.pos.yo = Math.round(py); }
  }
  store(); redraw();
});
window.addEventListener('pointerup', () => {
  if (mq) { const m = mq; mq = null; $('ov').querySelectorAll('.marq').forEach((x) => x.remove()); if (!m.moved) { multi = []; select(proj.nodes[0].id, true); } else { if (!multi.length && !m.base.length) { multi = []; sel = proj.nodes[0].id; } drawPane(); drawOverlay(); } return; }
  if (!dd) return; const d = dd; dd = null; $('ov').querySelectorAll('.guide').forEach((g) => g.remove());
  $('ov').querySelectorAll('.droptgt').forEach((x) => x.remove());
  if (d.moved && d.kind === 'move' && d.target) { reparentOnCanvas(d.targets.map((t) => t.id), d.target); return; }
  if (d.moved) { snap(); if (tab === 'props') drawPane(); drawOverlay(); }
});
// pan: hold Space and drag, or drag with the middle button
let pan = null;
$('dview').addEventListener('pointerdown', (e) => { if (e.button === 1 || (spaceDown && e.button === 0)) { e.preventDefault(); e.stopPropagation(); const v = $('dview'); pan = { x: e.clientX, y: e.clientY, l: v.scrollLeft, t: v.scrollTop }; v.classList.add('panning'); } }, true);
window.addEventListener('pointermove', (e) => { if (!pan) return; const v = $('dview'); v.scrollLeft = pan.l - (e.clientX - pan.x); v.scrollTop = pan.t - (e.clientY - pan.y); });
window.addEventListener('pointerup', () => { if (pan) { pan = null; $('dview').classList.remove('panning'); } });
$('dview').addEventListener('wheel', (e) => { if (!(e.ctrlKey || e.metaKey)) return; e.preventDefault(); zoomTo(Z * (e.deltaY < 0 ? 1.1 : 1 / 1.1)); }, { passive: false });
document.addEventListener('keydown', (e) => {
  if (mode !== 'design' || /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) || !$('testmode').hidden) return;
  if (e.code === 'Space') { spaceDown = true; $('dview').classList.add('grab'); e.preventDefault(); return; }
  const n = nodeOf(sel); if (!n) return;
  if ((e.key === 'Delete' || e.key === 'Backspace') && n.type !== 'screen') { e.preventDefault(); const ids = selIds().filter((x) => x !== proj.nodes[0].id); multi = []; ids.forEach((x) => { if (nodeOf(x)) delNode(x); }); return; }
  const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key];
  if (d) { const ids = selIds().filter((x) => { const q = nodeOf(x); return q && isGeo(q) && !isMod(q) && parentFree(q); }); if (ids.length) { e.preventDefault(); const k = e.shiftKey ? 10 : 1; ids.forEach((x) => { const q = nodeOf(x); q.props.pos = q.props.pos || { xs: 0, xo: 0, ys: 0, yo: 0 }; q.props.pos.xo += d[0] * k; q.props.pos.yo += d[1] * k; }); store(); snapSoon(); drawDesign(); if (tab === 'props') drawPane(); } }
});
document.addEventListener('keyup', (e) => { if (e.code === 'Space') { spaceDown = false; $('dview').classList.remove('grab'); } });
$('zin').addEventListener('click', () => zoomStep(1)); $('zout').addEventListener('click', () => zoomStep(-1));
$('fitb').addEventListener('click', () => { view.fit = true; applyZoom(); });
$('zoomv').addEventListener('click', () => zoomTo(1));
$('snapb').addEventListener('click', () => { snapOn = !snapOn; applyZoom(); say(snapOn ? 'Snapping to guides is on' : 'Snapping is off'); });
if (window.ResizeObserver) new ResizeObserver(() => { if (mode === 'design') { if (view.fit) applyZoom(); } }).observe($('dview'));

// ---------- picking things from the toolbox: click adds, dragging drops where you let go ----------
function targetFor(type, id) {
  const T = TYPES[type]; let n = nodeOf(id);
  while (n) {
    if (T.kind === 'modifier') { if (!isMod(n) && (T.attach === 'container' ? isCont(n) : isGeo(n))) return n.id; }
    else if (isCont(n)) return n.id;
    n = nodeOf(n.parent);
  }
  return T.kind === 'modifier' ? null : proj.nodes[0].id;
}
function addFromCard(type, dropId, at) {
  const T = TYPES[type], par = targetFor(type, dropId || sel);
  if (!par) { say(T.name + ' goes inside a ' + (T.attach === 'container' ? 'Frame or Screen' : 'component') + ': pick one first'); return; }
  if (T.kind === 'modifier') { const have = kidsOf(par).find((k) => k.type === type); if (have) { sel = have.id; say(nodeOf(par).name + ' already has a ' + T.name); renderAll(); return; } }
  let pos = null;
  if (at && T.geo) { const pe = pick(par); if (pe) { const pr = relRect(pe), sr = $('stage').getBoundingClientRect(); pos = { x: (at.x - sr.left) / Z - pr.x, y: (at.y - sr.top) / Z - pr.y }; } }
  addNode(type, par, pos); closed.delete(par); changed();
}
let cardDrag = null;
document.addEventListener('pointerdown', (e) => {
  const c = e.target.closest && e.target.closest('.ctype[data-type]'); if (!c || e.button !== 0 || mode !== 'design') return;
  cardDrag = { type: c.dataset.type, x: e.clientX, y: e.clientY, ghost: null, c: c };
});
window.addEventListener('pointermove', (e) => {
  if (!cardDrag) return;
  if (!cardDrag.ghost && Math.hypot(e.clientX - cardDrag.x, e.clientY - cardDrag.y) > 5) { const g = el('div', 'dragghost', ic(TYPES[cardDrag.type].icon) + esc(TYPES[cardDrag.type].name)); document.body.appendChild(g); app.appendChild(g); cardDrag.ghost = g; }
  if (cardDrag.ghost) { cardDrag.ghost.style.left = e.clientX + 12 + 'px'; cardDrag.ghost.style.top = e.clientY + 12 + 'px'; const r = $('dview').getBoundingClientRect(); $('dview').classList.toggle('dropon', e.clientX > r.left && e.clientX < r.right && e.clientY > r.top && e.clientY < r.bottom); }
});
window.addEventListener('pointerup', (e) => {
  if (!cardDrag) return; const d = cardDrag; cardDrag = null; $('dview').classList.remove('dropon');
  if (!d.ghost) { addFromCard(d.type, null, null); return; }
  d.ghost.remove(); const r = $('dview').getBoundingClientRect();
  if (e.clientX > r.left && e.clientX < r.right && e.clientY > r.top && e.clientY < r.bottom) { const sr = $('stage').getBoundingClientRect(); const inStage = e.clientX > sr.left && e.clientX < sr.right && e.clientY > sr.top && e.clientY < sr.bottom; const id = inStage ? hit(e.clientX, e.clientY) : null; addFromCard(d.type, id, inStage ? { x: e.clientX, y: e.clientY } : null); }
});

/* ---- 25-panels.js ---- */
/* Omicron editor, part 5: the panels. Category bar and toolbox (they follow the workspace), and the right panel with Explorer and Properties. Everything is built from the registry in part 1, so an extension that registers a type shows up here. */
function select(id, fromCanvas) {
  if (!nodeOf(id)) return; sel = id; multi = [];
  let p = nodeOf(id); while (p && p.parent) { p = nodeOf(p.parent); if (p) closed.delete(p.id); }
  drawPane(); drawOverlay(); if (mode === 'logic') { drawScript(); drawLogicBox(); drawMini(); }
  if (fromCanvas) { const r = document.querySelector('.xrow.on'); if (r && r.scrollIntoView) r.scrollIntoView({ block: 'nearest' }); }
}

// ---------- category bar ----------
function drawCats() {
  const box = $('cats'); box.textContent = '';
  const list = mode === 'design' ? designCats().map((c) => ({ id: c.id, name: c.name, icon: c.icon, neutral: c.neutral })) : ORDER.map((c) => ({ id: c, name: c, icon: c, color: 'var(--c-' + c + ')' }));
  if (!list.some((c) => c.id === catSel[mode])) catSel[mode] = list[0].id;
  list.forEach((c) => {
    const b = el('button', 'cat' + (c.id === catSel[mode] ? ' on' : '') + (c.neutral ? ' neutral' : ''), '<span class="ci">' + ic(c.icon) + '</span><span>' + esc(c.name) + '</span>'); b.type = 'button';
    if (c.color) b.style.setProperty('--cc', c.color); b.title = c.name;
    b.addEventListener('click', () => { catSel[mode] = c.id; $('q').value = ''; drawCats(); drawToolbox(); });
    box.appendChild(b);
  });
}

// ---------- toolbox ----------
const foldedSecs = new Set();
function drawToolbox() {
  $('tbtitle').textContent = mode === 'design' ? 'Components' : 'Blocks'; $('q').placeholder = mode === 'design' ? 'Search components...' : 'Search blocks...';
  if (mode === 'logic') return drawLogicBox();
  const body = $('tbody'), keep = body.scrollTop, q = $('q').value.trim().toLowerCase(); body.textContent = '';
  const all = Object.keys(TYPES).filter((k) => !TYPES[k].hidden);
  const cards = (keys, into) => { const g = el('div', 'cards'); keys.forEach((k) => { const T = TYPES[k], c = el('button', 'card ctype' + (T.kind === 'modifier' ? ' mod' : ''), '<span class="ci">' + ic(T.icon) + '</span><span class="cn">' + esc(T.name) + '</span>'); c.type = 'button'; c.dataset.type = k; c.title = T.name + ': ' + (T.tip || '') + (T.kind === 'modifier' ? ' (a modifier, not drawn in the app)' : ''); g.appendChild(c); }); into.appendChild(g); };
  if (q) {
    let any = false;
    designCats().forEach((c) => { const keys = all.filter((k) => TYPES[k].cat === c.id && (TYPES[k].name + ' ' + (TYPES[k].tip || '')).toLowerCase().includes(q)); if (!keys.length) return; any = true; body.appendChild(el('h3', 'sec static', esc(c.name))); cards(keys, body); });
    if (!any) body.appendChild(el('p', 'note', 'No components match that.'));
  } else {
    const cat = designCats().find((c) => c.id === catSel.design); if (!cat) return;
    if (cat.neutral) body.appendChild(el('p', 'note modnote', 'Modifiers are not drawn in your app. Each one changes the object it is inside, and shows up in the Explorer.'));
    const keys = all.filter((k) => TYPES[k].cat === cat.id), groups = [];
    keys.forEach((k) => { const g = TYPES[k].group || 'Basic'; if (!groups.includes(g)) groups.push(g); });
    groups.forEach((g) => {
      const id = cat.id + '/' + g, folded = foldedSecs.has(id), h = el('button', 'sec' + (folded ? ' fold' : ''), ic('chevD') + esc(g)); h.type = 'button';
      h.addEventListener('click', () => { if (folded) foldedSecs.delete(id); else foldedSecs.add(id); drawToolbox(); }); body.appendChild(h);
      if (!folded) cards(keys.filter((k) => (TYPES[k].group || 'Basic') === g), body);
    });
  }
  body.scrollTop = keep;
}
$('q').addEventListener('input', () => drawToolbox());

// ---------- right panel ----------
function drawPane() {
  const box = $('pane'), keep = box.scrollTop; box.textContent = ''; [...$('tabs').children].forEach((b) => b.classList.toggle('on', b.dataset.t === tab));
  if (tab === 'explorer') drawExplorer(box); else drawProps(box);
  box.scrollTop = keep;
}
$('tabs').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) { tab = b.dataset.t; drawPane(); } });

function drawExplorer(box) {
  const row = (n, depth) => {
    const kids = kidsOf(n.id), T = TYPES[n.type] || { name: n.type, icon: 'frame' }, shut = closed.has(n.id);
    const r = el('div', 'xrow' + (n.id === sel || multi.includes(n.id) ? ' on' : '') + (isMod(n) ? ' mod' : '')); r.style.paddingLeft = 6 + depth * 16 + 'px'; r.dataset.id = n.id;
    const tg = el('button', 'tg' + (kids.length ? '' : ' none'), kids.length ? ic(shut ? 'chevR' : 'chevD') : ''); tg.type = 'button'; tg.tabIndex = -1; tg.addEventListener('click', (e) => { e.stopPropagation(); if (shut) closed.delete(n.id); else closed.add(n.id); drawPane(); });
    r.appendChild(tg); r.appendChild(el('span', 'xi', ic(T.icon))); r.appendChild(el('span', 'xn', esc(n.name))); r.appendChild(el('span', 'xt', isMod(n) ? 'Modifier' : esc(T.name)));
    if (n.type !== 'screen') {
      const acts = el('span', 'xa'); [['chevU', 'Move up', () => moveNode(n.id, -1)], ['chevD', 'Move down', () => moveNode(n.id, 1)], ['trash', 'Delete', () => delNode(n.id)]].forEach(([i, t, f]) => { const b = el('button', '', ic(i)); b.type = 'button'; b.title = t; b.addEventListener('click', (e) => { e.stopPropagation(); f(); }); acts.appendChild(b); });
      r.appendChild(acts);
    }
    r.addEventListener('click', () => { if (xdnd && xdnd.moved) return; select(n.id); }); r.addEventListener('pointerdown', (e) => startXDrag(e, n)); box.appendChild(r);
    if (!shut) kids.forEach((k) => row(k, depth + 1));
  };
  row(proj.nodes[0], 0);
}

// ---------- properties ----------
const secFolded = new Set();
const liveUpdate = () => { store(); snapSoon(); if (mode === 'design') drawDesign(); drawMini(); };
function fieldRow(label, inp, cls) { const f = el('div', 'fld' + (cls ? ' ' + cls : '')); f.appendChild(el('label', '', esc(label))); f.appendChild(inp); return f; }
function numIn(get, set, o) { const i = el('input'); i.type = 'number'; if (o && o.step) i.step = o.step; if (o && o.min != null) i.min = o.min; if (o && o.max != null) i.max = o.max; i.value = get(); i.addEventListener('input', () => { const v = parseFloat(i.value); set(isFinite(v) ? v : 0); }); return i; }
function drawProps(box) {
  const n = nodeOf(sel); if (!n) return; const T = TYPES[n.type];
  const head = el('div', 'phead'); head.appendChild(el('span', 'pi' + (isMod(n) ? ' mod' : ''), ic(T.icon)));
  const ni = el('input', 'pname2'); ni.value = n.name; ni.setAttribute('aria-label', 'Name'); ni.addEventListener('change', () => { const v = ni.value.trim().replace(/\s+/g, '_') || n.name; n.name = proj.nodes.some((x) => x !== n && x.name === v) ? uniqueName(v) : v; changed(); }); head.appendChild(ni);
  if (n.type !== 'screen') { const dup = el('button', 'tb mini', ic('copy')); dup.type = 'button'; dup.title = 'Duplicate'; dup.addEventListener('click', () => duplicate(n.id)); head.appendChild(dup); }
  box.appendChild(head);
  box.appendChild(el('div', 'ptype' + (isMod(n) ? ' mod' : ''), isMod(n) ? 'Modifier on ' + esc((nodeOf(n.parent) || {}).name) + ': ' + esc(T.tip || '') : esc(T.name) + ' · Component'));
  const sections = {}; const order = ['Appearance', 'Layout', 'Behavior'];
  SCHEMA[n.type].forEach((d) => { const o = d[4] || {}; if (o.show && !o.show(n.props, n)) return; (sections[d[3] || 'Behavior'] = sections[d[3] || 'Behavior'] || []).push(d); });
  if (isGeo(n) && !isMod(n)) (sections.Layout = sections.Layout || []).unshift(['__geo']);
  order.concat(Object.keys(sections).filter((k) => !order.includes(k))).forEach((sec) => {
    const rows = sections[sec]; if (!rows || !rows.length) return;
    const folded = secFolded.has(sec), h = el('button', 'psec' + (folded ? ' fold' : ''), ic('chevD') + sec); h.type = 'button'; h.addEventListener('click', () => { if (folded) secFolded.delete(sec); else secFolded.add(sec); drawPane(); }); box.appendChild(h);
    if (folded) return;
    const wrap = el('div', 'pbody'); box.appendChild(wrap);
    rows.forEach((d) => { if (d[0] === '__geo') geoEditor(wrap, n); else wrap.appendChild(propField(n, d)); });
  });
  const ev = T.events || [];
  if (ev.length || !isMod(n)) box.appendChild(el('p', 'note', (ev.length ? 'This object can start scripts when it <b>' + ev.map((e) => e[1]).join('</b> or <b>') + '</b>. ' : '') + (isMod(n) ? '' : 'Open <b>Logic</b> to give it scripts.') + (n.type === 'label' ? ' Turn on <b>Keydown</b> to write the text in Keydown (<code>**bold**</code>, <code>#C#chips#</code>).' : '')));
}
function propField(n, d) {
  const [key, label, kind, , o0] = d, o = o0 || {}, p = n.props, redraw = () => liveUpdate(); let inp;
  const val = () => (p[key] == null ? (o.def != null ? o.def : '') : p[key]);
  if (Array.isArray(kind)) { inp = el('select'); kind.forEach((x) => { const op = el('option', '', x); op.value = x; if (p[key] === x) op.selected = true; inp.appendChild(op); }); inp.addEventListener('change', () => { p[key] = inp.value; redraw(); }); }
  else if (kind === 'bool') { const w = el('label', 'switch'); inp = el('input'); inp.type = 'checkbox'; inp.checked = key === 'visible' || key === 'enabled' ? p[key] !== false : !!p[key]; inp.addEventListener('change', () => { p[key] = inp.checked; redraw(); }); w.append(inp, el('i')); return fieldRow(label, w, 'row-sw'); }
  else if (kind === 'color') { const w = el('div', 'colorbox'); inp = el('input'); inp.type = 'color'; const hex = /^#[0-9a-f]{6}$/i.test(p[key] || '') ? p[key] : '#ffffff'; inp.value = hex; const t = el('input', 'hex'); t.value = (p[key] || '').toUpperCase(); t.placeholder = 'none'; t.spellcheck = false;
    inp.addEventListener('input', () => { p[key] = inp.value; t.value = inp.value.toUpperCase(); redraw(); }); t.addEventListener('change', () => { const v = t.value.trim(); if (v === '' || /^#[0-9a-f]{6}$/i.test(v)) { p[key] = v; if (v) inp.value = v; redraw(); } else t.value = (p[key] || '').toUpperCase(); }); w.append(inp, t); return fieldRow(label, w); }
  else if (kind === 'num') { inp = numIn(val, (v) => { p[key] = v; redraw(); }, o); }
  else if (kind === 'opt') { inp = el('input'); inp.type = 'number'; inp.placeholder = 'none'; inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value === '' ? '' : parseFloat(inp.value); redraw(); }); }
  else if (kind === 'area') { inp = el('textarea'); inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value; redraw(); }); }
  else if (kind === 'stylepick') {
    const list = o.styles === 'label' ? LABEL_STYLES : o.styles === 'input' ? INPUT_STYLES : FRAME_STYLES, key2 = key, g = el('div', 'stylepick');
    list.forEach((st) => {
      const t = el('button', 'sp-tile' + ((p[key2] || '') === st[0] ? ' on' : '') + (st[2] ? ' dk' : ''), '<span class="sp-pv"></span><em>' + esc(st[1]) + '</em>'); t.type = 'button'; t.title = st[1];
      const pv = t.firstChild, ac = p.accent || '#4c97ff';
      if (o.styles === 'label') { const d = el('div', 'rt-label' + (st[0] ? ' rt-ls-' + st[0] : ''), '<div class="rt-lt">Aa Text</div>'); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      else if (o.styles === 'input') { const d = el('div', 'rt-input' + (st[0] ? ' rt-is-' + st[0] : ''), 'Type here'); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      else { const d = el('div', 'rt-box' + (st[0] ? ' rt-fs-' + st[0] : '')); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      t.addEventListener('click', () => { p[key2] = st[0]; if (st[0] && !p.accent) p.accent = '#4c97ff'; changed(); });
      g.appendChild(t);
    });
    return fieldRow(label, g, 'fld-wide');
  }
  else if (kind === 'arrange') {
    const a = arrangeOf(n.id); if (a === 'list' || a === 'grid') { inp = el('div', 'static', 'Set by its ' + (a === 'list' ? 'ListLayout' : 'GridLayout')); return fieldRow(label, inp); }
    inp = el('select'); [['true', 'Free (scale + offset)'], ['false', 'Stack (row or column)']].forEach(([v, t]) => { const op = el('option', '', t); op.value = v; op.selected = (p.free === true) === (v === 'true'); inp.appendChild(op); }); inp.addEventListener('change', () => { p.free = inp.value === 'true'; changed(); });
  }
  else { inp = el('input'); inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value; redraw(); }); }
  return fieldRow(label, inp);
}
/* Position and Size: Scale is a share of the parent (50 = half), Offset is pixels. The result is scale% of the parent + offset px, for each direction. */
function geoEditor(wrap, n) {
  const p = n.props, free = parentFree(n), hasSize = !!p.dim;
  const udim = (title, key, ax, hint) => {
    const g = el('div', 'udim'); g.appendChild(el('div', 'ut', title + (hint ? '<small>' + hint + '</small>' : '')));
    ax.forEach(([lab, sk, ok]) => {
      const r = el('div', 'ur'), o = () => p[key] || (p[key] = key === 'dim' ? ensureSize(n) : { xs: 0, xo: 0, ys: 0, yo: 0 });
      r.appendChild(el('b', '', lab));
      const si = el('input'); si.type = 'number'; si.step = 5; si.title = lab + ' scale: a share of the parent, in percent'; si.value = p[key] ? Math.round(p[key][sk] * 10000) / 100 : ''; si.placeholder = key === 'dim' ? 'auto' : '0'; si.addEventListener('input', () => { o()[sk] = (parseFloat(si.value) || 0) / 100; liveUpdate(); drawOverlay(); });
      const oi = el('input'); oi.type = 'number'; oi.title = lab + ' offset: pixels'; oi.value = p[key] ? p[key][ok] : ''; oi.placeholder = key === 'dim' ? 'auto' : '0'; oi.addEventListener('input', () => { o()[ok] = parseFloat(oi.value) || 0; liveUpdate(); drawOverlay(); });
      r.append(si, el('span', 'u', '%'), oi, el('span', 'u', 'px')); g.appendChild(r);
    });
    return g;
  };
  if (free) wrap.appendChild(udim('Position', 'pos', [['X', 'xs', 'xo'], ['Y', 'ys', 'yo']], 'scale % of the parent + offset px'));
  else wrap.appendChild(el('p', 'note slim', 'Position comes from the container (' + arrangeOf(n.parent) + ').'));
  wrap.appendChild(udim('Size', 'dim', [['W', 'xs', 'xo'], ['H', 'ys', 'yo']], hasSize ? '' : 'automatic until you type'));
  if (hasSize) { const b = el('button', 'linkbtn', 'Back to automatic size'); b.type = 'button'; b.addEventListener('click', () => { delete p.dim; changed(); }); wrap.appendChild(b); }
  if (free) {
    const an = p.anchor || { x: 0, y: 0 }, a = el('div', 'anchor'); a.appendChild(el('span', 'al', 'Anchor'));
    const grid = el('div', 'agrid');
    [0, 0.5, 1].forEach((y) => [0, 0.5, 1].forEach((x) => { const b = el('button', (an.x === x && an.y === y) ? 'on' : ''); b.type = 'button'; b.title = 'Anchor point ' + x + ', ' + y; b.addEventListener('click', () => { p.anchor = { x: x, y: y }; changed(); }); grid.appendChild(b); }));
    a.appendChild(grid); a.appendChild(el('span', 'ah', 'The point of the object that sits on its position')); wrap.appendChild(a);
  }
  const ri = numIn(() => p.rot || 0, (v) => { p.rot = v; liveUpdate(); drawOverlay(); }, { step: 5 }); wrap.appendChild(fieldRow('Rotation (°)', ri));
}
function ensureSize(n) { const e = pick(n.id), r = e ? relRect(e) : { w: 100, h: 40 }; return { xs: 0, xo: Math.round(r.w), ys: 0, yo: Math.round(r.h) }; }
function duplicate(id) {
  const map = {}, add = (n, parent) => { const c = clone(n); c.id = 'n' + (uidN++); c.name = uniqueName(n.name.replace(/\d+$/, '') || n.name); c.parent = parent; if (c.props.pos && parent === n.parent) { c.props.pos.xo += 20; c.props.pos.yo += 20; } map[n.id] = c.id; proj.nodes.push(c); kidsOf(n.id).forEach((k) => add(k, c.id)); return c; };
  const n = nodeOf(id); if (!n || n.type === 'screen') return; const c = add(n, n.parent); sel = c.id; changed();
}

// ---------- Explorer drag and drop: drop ON a row to make the object its child, between rows to reorder, anywhere out of a container to move it up a level ----------
let xdnd = null;
/* may `src` live inside `parent`? (components go inside containers; a modifier only inside the kind of object it works on, once each; nothing inside itself) */
function canParent(src, parent) {
  if (!parent || src.id === parent.id) return false;
  for (let p = parent; p; p = nodeOf(p.parent)) if (p.id === src.id) return false;           // not inside its own descendants
  const T = TYPES[src.type];
  if (isMod(parent)) return false;
  if (T.kind === 'modifier') { if (!(T.attach === 'container' ? isCont(parent) : isGeo(parent))) return false; return !kidsOf(parent.id).some((k) => k.type === src.type && k.id !== src.id); }
  return isCont(parent);
}
function dropPlan(src, row, y) {
  const t = nodeOf(row.dataset.id); if (!t) return null; const r = row.getBoundingClientRect(), f = (y - r.top) / r.height;
  const rootId = proj.nodes[0].id;
  if (t.id === src.id) return null;
  const into = () => (canParent(src, t) ? { kind: 'into', parent: t, row: row } : null);
  if (t.id === rootId) return into();                                  // the Screen has no siblings: only "into"
  if (f < 0.27 || f > 0.73) {
    const par = nodeOf(t.parent); if (!canParent(src, par)) return null;
    return { kind: f < 0.27 ? 'before' : 'after', parent: par, ref: t, row: row };
  }
  return into();
}
function startXDrag(e, n) {
  if (e.button !== 0 || e.target.closest('button') || n.type === 'screen') return;
  xdnd = { id: n.id, x: e.clientY, moved: false, ghost: null, plan: null, sx: e.clientX };
  const mv = (ev) => {
    if (!xdnd.moved && Math.hypot(ev.clientX - xdnd.sx, ev.clientY - xdnd.x) < 6) return;
    if (!xdnd.moved) { xdnd.moved = true; const g = el('div', 'dragghost', ic(TYPES[n.type].icon) + esc(n.name)); app.appendChild(g); xdnd.ghost = g; document.body.classList.add('xdragging'); }
    xdnd.ghost.style.left = ev.clientX + 12 + 'px'; xdnd.ghost.style.top = ev.clientY + 10 + 'px';
    $('pane').querySelectorAll('.xdrop-into, .xdrop-bad').forEach((x) => x.classList.remove('xdrop-into', 'xdrop-bad')); $('pane').querySelectorAll('.xline').forEach((x) => x.remove());
    xdnd.plan = null;
    const under = document.elementFromPoint(ev.clientX, ev.clientY), row = under && under.closest('.xrow');
    if (row && $('pane').contains(row)) {
      const plan = dropPlan(n, row, ev.clientY); xdnd.plan = plan;
      if (!plan) row.classList.add('xdrop-bad');
      else if (plan.kind === 'into') row.classList.add('xdrop-into');
      else { const l = el('i', 'xline'); l.style.top = (plan.kind === 'before' ? row.offsetTop : row.offsetTop + row.offsetHeight) - 1 + 'px'; l.style.left = row.style.paddingLeft; $('pane').style.position = 'relative'; $('pane').appendChild(l); }
    }
  };
  const up = () => {
    window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); document.body.classList.remove('xdragging');
    const d = xdnd; if (d.ghost) d.ghost.remove();
    $('pane').querySelectorAll('.xdrop-into, .xdrop-bad').forEach((x) => x.classList.remove('xdrop-into', 'xdrop-bad')); $('pane').querySelectorAll('.xline').forEach((x) => x.remove());
    if (d.moved && d.plan) { const pl = d.plan; moveInTree(d.id, pl.parent.id, pl.kind === 'into' ? null : pl.ref.id, pl.kind); }
    setTimeout(() => { xdnd = null; }, 0);
  };
  window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up);
}
/* the real project changes: the node gets a new parent and a new place among its siblings (siblings are ordered by their place in proj.nodes) */
function moveInTree(id, parentId, refId, where) {
  const n = nodeOf(id); if (!n) return;
  const oldPar = n.parent; n.parent = parentId; proj.nodes = proj.nodes.filter((x) => x !== n);
  if (refId) { const i = proj.nodes.indexOf(nodeOf(refId)); proj.nodes.splice(where === 'after' ? i + 1 : i, 0, n); } else proj.nodes.push(n);
  if (n.parent !== oldPar && isGeo(n) && !n.props.dim && TYPES[n.type].geo.always) n.props.dim = { xs: 0, xo: TYPES[n.type].geo.w, ys: 0, yo: TYPES[n.type].geo.h };
  closed.delete(parentId); sel = id; multi = []; changed();
}

/* ---- 30-shell.js ---- */
/* Omicron editor, part 6: the shell behaviour. Panel layout (resize, hide, one saved layout per workspace), Design / Logic switching, the menus, the live preview, Test mode, files and samples. */
// ---------- panel layout: each workspace remembers its own widths and which panels are open ----------
const LAYOUT_DEFAULT = { design: { tw: 292, rw: 330, to: true, ro: true }, logic: { tw: 330, rw: 300, to: true, ro: true } };
let LAYOUT = clone(LAYOUT_DEFAULT);
try { const s = JSON.parse(localStorage.getItem('omicron_layout_v2') || 'null'); if (s) ['design', 'logic'].forEach((k) => { if (s[k]) LAYOUT[k] = Object.assign({}, LAYOUT_DEFAULT[k], s[k]); }); } catch (e) { }
const saveLayout = () => { try { localStorage.setItem('omicron_layout_v2', JSON.stringify(LAYOUT)); } catch (e) { } };
function applyLayout() {
  const L = LAYOUT[mode], m = $('main');
  m.style.setProperty('--tw', L.to ? L.tw + 'px' : '0px'); m.style.setProperty('--rw', L.ro ? L.rw + 'px' : '0px');
  m.classList.toggle('no-tool', !L.to); m.classList.toggle('no-right', !L.ro);
  afterResize();
}
function afterResize() { if (mode === 'design') requestAnimationFrame(applyZoom); }
function dragSplit(id, key, openKey, sign, min, max) {
  const sp = $(id);
  sp.addEventListener('pointerdown', (e) => {
    e.preventDefault(); const L = LAYOUT[mode], start = e.clientX, w0 = L[openKey] ? L[key] : 0; sp.setPointerCapture(e.pointerId); sp.classList.add('drag');
    const mv = (ev) => { const w = w0 + (ev.clientX - start) * sign; if (w < 110) { L[openKey] = false; } else { L[openKey] = true; L[key] = Math.max(min, Math.min(max, w)); } applyLayout(); };
    const up = () => { sp.classList.remove('drag'); sp.removeEventListener('pointermove', mv); sp.removeEventListener('pointerup', up); saveLayout(); };
    sp.addEventListener('pointermove', mv); sp.addEventListener('pointerup', up);
  });
  sp.addEventListener('dblclick', () => { const L = LAYOUT[mode]; L[openKey] = !L[openKey]; if (L[openKey] && L[key] < min) L[key] = min; applyLayout(); saveLayout(); });
}
dragSplit('sp1', 'tw', 'to', 1, 210, 520); dragSplit('sp2', 'rw', 'ro', -1, 250, 560);
function togglePanel(k) { const L = LAYOUT[mode]; L[k] = !L[k]; applyLayout(); saveLayout(); }

// ---------- Design / Logic: the same shell, different contents. Nothing is reloaded, the project stays as it is ----------
function setMode(m) {
  if (m === mode) return; mode = m; app.dataset.mode = m;
  $('wsDesign').hidden = m !== 'design'; $('wsLogic').hidden = m !== 'logic';
  [...$('modes').children].forEach((b) => b.classList.toggle('on', b.dataset.m === m));
  $('q').value = ''; applyLayout(); drawCats(); drawToolbox(); drawPane();
  if (m === 'design') { drawDesign(); applyZoom(); } else { drawScript(); drawMini(); }
  try { localStorage.setItem('omicron_mode', m); } catch (e) { }
}
$('modes').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) setMode(b.dataset.m); });

function renderAll() { drawCats(); drawToolbox(); drawPane(); if (mode === 'design') { drawDesign(); applyZoom(); } else { drawScript(); drawMini(); } }
function changed(full) { store(); snap(); stopMini(true); if (mode === 'design') drawDesign(); drawPane(); if (full !== false) { drawToolbox(); if (mode === 'logic') drawScript(); } drawMini(); }
$('pname').addEventListener('input', (e) => { proj.name = e.target.value; store(); });

// ---------- the live preview in Logic, and Test mode ----------
let mini = null, miniOpen = true, test = null;
const MW = 360;
function drawMini() {
  if (mode !== 'logic' || !proj) return; if (mini) return;
  const s = $('mscreen'); s.style.transform = 'scale(' + MW / DW + ')'; OmiRT(clone(proj), s, { design: true, say: () => { }, error: () => { } });
}
function startMini() {
  stopMini(true); const s = $('mscreen'); $('mini').classList.add('open'); if (!miniOpen) toggleMini();
  mini = OmiRT(clone(proj), s, { say: (m) => miniSay(m), error: (e) => miniSay('Oops: ' + e.message), stopped: () => stopMini() });
  $('mflag').classList.add('on'); $('mst').textContent = 'Running';
}
function stopMini(quiet) { if (mini) { mini.stop(); mini = null; } $('mflag').classList.remove('on'); $('mst').textContent = 'Not running'; if (!quiet) drawMini(); }
function miniSay(m) { const t = $('mtoast'); t.textContent = m; t.classList.add('on'); clearTimeout(miniSay.t); miniSay.t = setTimeout(() => t.classList.remove('on'), 2500); }
function toggleMini() { miniOpen = !miniOpen; $('mini').classList.toggle('shut', !miniOpen); $('mtog').innerHTML = ic(miniOpen ? 'chevD' : 'chevU'); }
$('mflag').addEventListener('click', startMini); $('mstop').addEventListener('click', () => stopMini()); $('mtog').addEventListener('click', toggleMini);

/* Test mode: the app fills the whole window and adapts to its size, like it will when it is really used. */
function openTest() {
  closeTest(); stopMini(true); $('testmode').hidden = false; const root = $('troot'); root.textContent = '';
  test = { rt: OmiRT(clone(proj), root, { say: (m) => say(m), error: (e) => say('Oops: ' + e.message), stopped: () => say('The app stopped') }) };
  const rep = () => { $('tsize').textContent = root.clientWidth + ' × ' + root.clientHeight + ' px'; }; rep();
  if (window.ResizeObserver) { test.ro = new ResizeObserver(rep); test.ro.observe(root); }
  const sc = proj.nodes[0]; root.style.background = (sc.props && sc.props.bg) || '#fff';
}
function closeTest() { if (!test) return; test.rt.stop(); if (test.ro) test.ro.disconnect(); test = null; $('troot').textContent = ''; $('testmode').hidden = true; }
$('test').addEventListener('click', () => { if (test) closeTest(); else openTest(); }); $('tstop').addEventListener('click', closeTest);
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && test) { closeTest(); return; }
  if (!app.contains(e.target) || /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) || test) return;
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'z') { e.preventDefault(); goHist(e.shiftKey ? 1 : -1); }
  else if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'y') { e.preventDefault(); goHist(1); }
});
$('undo').addEventListener('click', () => goHist(-1)); $('redo').addEventListener('click', () => goHist(1));

// ---------- the look: Poolside (default) or Twilight ----------
function setTheme(k) { if (k === 'dark') app.dataset.theme = 'dark'; else delete app.dataset.theme; try { localStorage.setItem('omicron_look', k); } catch (e) { /* private window */ } }
try { if (localStorage.getItem('omicron_look') === 'dark') app.dataset.theme = 'dark'; } catch (e) { /* private window */ }

// ---------- menus ----------
let openMenu = null;
const closeMenu = () => { if (openMenu) { openMenu.remove(); openMenu = null; } };
document.addEventListener('pointerdown', (e) => { if (openMenu && !openMenu.contains(e.target) && !e.target.closest('[aria-haspopup]') && !e.target.closest('#viewbtn,#helpbtn')) closeMenu(); }, true);
function showMenu(btn, items, cls) {
  const was = openMenu && openMenu.__btn === btn; closeMenu(); if (was) return;
  const m = el('div', 'menu ' + (cls || '')); m.__btn = btn;
  items.forEach((it) => {
    if (it === '-') { m.appendChild(el('hr')); return; }
    if (it.head) { m.appendChild(el('div', 'mh2', esc(it.head))); return; }
    if (it.text) { m.appendChild(el('div', 'mtext', it.text)); return; }
    const b = el('button', it.on ? 'chk' : '', (it.on != null ? '<i>' + (it.on ? '✓' : '') + '</i>' : '') + esc(it.label)); b.type = 'button'; b.addEventListener('click', () => { closeMenu(); it.run(); }); m.appendChild(b);
  });
  app.appendChild(m); const r = btn.getBoundingClientRect(); m.style.top = r.bottom + 8 + 'px'; m.style.left = Math.max(8, Math.min(r.left, innerWidth - 270)) + 'px'; openMenu = m;
}
$('filebtn').addEventListener('click', () => showMenu($('filebtn'), [
  { label: 'New project', run: newProject }, { label: 'Open project...', run: () => $('file').click() }, { label: 'Save project (download file)', run: saveFile }, { label: 'Download as a web page (HTML)', run: () => exportHtml(false) }, { label: 'Download as a web page with Suave inside (bigger)', run: () => exportHtml(true) }, '-', { head: 'Samples' }
].concat(Object.keys(SAMPLES).map((k) => ({ label: k, run: () => { load(SAMPLES[k]()); store(); } })))));
$('viewbtn').addEventListener('click', () => showMenu($('viewbtn'), [
  { head: 'Layout (' + (mode === 'design' ? 'Design' : 'Logic') + ')' },
  { label: 'Toolbox', on: LAYOUT[mode].to, run: () => togglePanel('to') }, { label: 'Explorer and Properties', on: LAYOUT[mode].ro, run: () => togglePanel('ro') },
  { label: 'Restore the default layout', run: () => { LAYOUT[mode] = clone(LAYOUT_DEFAULT[mode]); applyLayout(); saveLayout(); } }, '-',
  { head: 'Canvas' }, { label: 'Snap to guides', on: snapOn, run: () => { snapOn = !snapOn; applyZoom(); } }, { label: 'Fit canvas to window', run: () => { view.fit = true; if (mode === 'design') applyZoom(); } }, '-',
  { head: 'Look' }, { label: 'Poolside (light, like Vida)', on: app.dataset.theme !== 'dark', run: () => setTheme('pool') }, { label: 'Twilight (dark)', on: app.dataset.theme === 'dark', run: () => setTheme('dark') }
]));
$('helpbtn').addEventListener('click', () => showMenu($('helpbtn'), [
  { head: 'Design' }, { text: 'Click an object to select it. Drag it to move it, drag the squares to resize it. Arrow keys nudge it, Delete removes it.' },
  { text: 'Space + drag (or middle mouse) pans. Ctrl + scroll zooms.' }, { text: 'Position and Size are <b>Scale %</b> (a share of the parent) plus <b>Offset px</b>.' }, '-',
  { head: 'Logic' }, { text: 'Pick a category on the left, drag blocks into the middle. Click a stack to run it in the Preview.' }, '-',
  { head: 'Test' }, { text: 'Test fills the window with your app. Resize the window to see it adapt. Esc closes it.' }
], 'wide'));

// ---------- files ----------
function dl(blob, name) { const a = el('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); }
function newProject() { if (confirm('Start a new app? The one you have now stays saved only if you save it to a file.')) { blank(); hist = []; histI = -1; snap(); store(); $('pname').value = proj.name; renderAll(); } }
function saveFile() { dl(new Blob([JSON.stringify(proj, null, 1)], { type: 'application/json' }), (proj.name || 'app').replace(/[^\w -]+/g, '') + '.omiapp.json'); }
$('new').addEventListener('click', newProject); $('save').addEventListener('click', saveFile); $('open').addEventListener('click', () => $('file').click());
$('file').addEventListener('change', (e) => { const f = e.target.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { try { const o = JSON.parse(r.result); if (!o.nodes || !o.nodes.length) throw 0; load(o); store(); } catch (x) { say('That file is not an app from the builder.'); } }; r.readAsText(f); e.target.value = ''; });
async function exportHtml(inlineSuave) {
  const usesSuave = proj.nodes.some((n) => n.type === 'suave') || JSON.stringify(proj.nodes.map((n) => n.script || [])).indexOf('"t":"suave') >= 0;
  let sv = '';
  if (usesSuave) {
    if (inlineSuave) { try { const r = await fetch(window.OMI_SUAVE_URL || 'suave.js'); if (!r.ok) throw 0; sv = '<script>' + (await r.text()).replace(/<\/script/gi, '<\\/script') + '<\/script>'; } catch (e) { say('Could not get Suave to put inside the file. Check your connection and try again.'); return; } }
    else sv = '<script>window.OMI_SUAVE_URL="https://radii-office.com/omicron/apps/suave.js";<\/script>';
  }
  // the app's own styles: every rule about .rt-* parts (text box styles, frame styles, input styles that start with :is(...), HTML elements), but nothing about the editor itself
  const ours = (r) => { const t = r.cssText; if (r.cssRules && !r.selectorText) return /\.rt-/.test(t) && !/#screen|#mscreen|\.sp-pv|\.omi|#mstage/.test(t) && !(r.cssRules.length && Array.from(r.cssRules).some((x) => x.selectorText && !/\.rt-/.test(x.selectorText))); return /\.rt-/.test(r.selectorText || '') && !/#screen|#mscreen|\.sp-pv|\.omi|#mstage/.test(r.selectorText); };
  const css = Array.from(document.styleSheets).map((sh) => { try { return Array.from(sh.cssRules).filter(ours).map((r) => r.cssText).join('\n'); } catch (e) { return ''; } }).join('\n');
  // the same ground rules the editor's preview stands on, so every box, font and input measures exactly the same in the downloaded page
  const base = '*,*::before,*::after{box-sizing:border-box}:where(#app,#app *){font-family:"DM Sans",system-ui,sans-serif}:where(#app) :is(button,input,select,textarea){font:inherit;color:inherit}:where(#app) button{cursor:pointer}[hidden]{display:none!important}';
  const kd = proj.nodes.some((n) => n.type === 'label' && n.props.kd) ? '<script>window.__KeydownNoAuto=true;window.KD_ENGINE_URL="https://radii-office.com/Keydown.js?v=20261402d";<\/script><script src="https://radii-office.com/docs/kd-dark.js?v=20261402c"><\/script>' : '';
  const html = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(proj.name) + '</title><link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"><style>' + base + 'html,body{margin:0;height:100%;font:500 16px "DM Sans",system-ui,sans-serif;color:#14161f}#app{height:100%;overflow:auto;position:relative}' + css + '</style></head><body><div id="app"></div>' + kd + sv + '<script>window.__KeydownNoAuto=true;const PROJECT = ' + JSON.stringify(proj).replace(/</g, '\\u003c') + ';\n' + window.OmiRT.toString() + '\nconst root = document.getElementById("app"); RT(PROJECT, root, {}); const s = root.querySelector(".rt-box"); if (s) { s.style.background = PROJECT.nodes[0].props.bg || "#fff"; }<\/script></body></html>';
  dl(new Blob([html], { type: 'text/html' }), (proj.name || 'app').replace(/[^\w -]+/g, '') + '.html');
}

// ---------- samples: little apps that show the nodes talking to each other (the old ones flow like before; the last one uses Scale + Offset and modifiers) ----------
const SZ = (xo, yo, w, h) => ({ pos: { xs: 0, xo: xo, ys: 0, yo: yo }, dim: { xs: 0, xo: w, ys: 0, yo: h }, anchor: { x: 0, y: 0 } });
const S = (id, type, name, parent, props, script) => ({ id: id, type: type, name: name, parent: parent, props: Object.assign(clone(TYPES[type].props), props || {}), script: script || [] });
const hat = (t, o) => Object.assign({ t: t }, o);
const SAMPLES = {
  'Counter': () => ({ name: 'Counter', vars: {}, watch: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'label', 'Count', 'n1', { text: '0', size: 72 }), S('n3', 'box', 'Row', 'n1', { dir: 'row', gap: 12 }),
    S('n4', 'button', 'Plus', 'n3', { text: '+1' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'change', node: 'n2', prop: 'text', v: { lit: 1 } }] }]),
    S('n5', 'button', 'Reset', 'n3', { text: 'Reset', bg: '#7b859d' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n2', prop: 'text', v: { lit: 0 } }] }])] }),
  'Greeter': () => ({ name: 'Greeter', vars: {}, watch: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'picture', 'Wave', 'n1', { emoji: '👋' }), S('n3', 'input', 'Name', 'n1', { placeholder: 'Your name' }), S('n4', 'button', 'Go', 'n1', { text: 'Say hello' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n5', prop: 'text', v: { t: 'join', a: { lit: '**Hello,** ' }, b: { t: 'get', node: 'n3', prop: 'value' } } }, { t: 'emit', name: 'greeted', v: { lit: '' } }] }]), S('n5', 'label', 'Greeting', 'n1', { text: '', kd: true }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'greeted' }), { t: 'beep', v: { lit: 660 } }] }])] }),
  // a web page made of real HTML elements, with a Suave script that fills it in
  'HTML page + Suave': () => ({ name: 'HTML page', vars: { visits: 0 }, watch: {}, nodes: [
    S('n1', 'screen', 'Screen', null, { free: true, bg: '#ffffff' }),
    S('n2', 'heading', 'Title', 'n1', Object.assign({ text: 'My web page', level: '1', color: '#0c4a6e' }, SZ(40, 24, 640, 60))),
    S('n3', 'paragraph', 'Intro', 'n1', Object.assign({ text: 'This page is made of real HTML elements: a heading, a paragraph, a list, a table and a dropdown.', size: 18 }, SZ(40, 96, 640, 60))),
    S('n4', 'list', 'Things', 'n1', Object.assign({ items: 'Nodes\nBlocks\nHTML\nSuave', ordered: true, size: 18 }, SZ(40, 170, 240, 130))),
    S('n5', 'table', 'Scores', 'n1', Object.assign({ data: 'Name,Score\nAda,10\nGrace,12\nLinus,9', size: 16 }, SZ(320, 170, 360, 130))),
    S('n6', 'select', 'Color', 'n1', Object.assign({ options: 'Red\nGreen\nBlue', value: 'Green' }, SZ(40, 320, 220, 40))),
    S('n7', 'paragraph', 'Pick', 'n1', Object.assign({ text: 'Pick a color above.', size: 18, color: '#0b6bcb' }, SZ(320, 322, 360, 36)), [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'n6', event: 'changed' }, { t: 'set', node: 'this', prop: 'text', v: { t: 'join', a: { lit: 'You picked ' }, b: { t: 'sig' } } }] }]),
    S('n8', 'suave', 'Brain', 'n1', { code: '// Suave runs when the page starts and can change any node by its name.\nnode_set("Title", "text", "Hello from Suave!")\nnode_set("Intro", "text", "There are {4 * 5} reasons to love {\"web pages\".upper()}.")' })
  ] }),
  // Suave functions called from blocks
  'Suave calculator': () => ({ name: 'Suave calculator', vars: { answer: '' }, watch: { answer: true }, nodes: [
    S('n1', 'screen', 'Screen', null, { justify: 'center', bg: '#f1f5f9', gap: 14 }),
    S('n2', 'heading', 'Title', 'n1', { text: 'Suave calculator', level: '2', color: '#0f172a', align: 'center' }),
    S('n3', 'input', 'Number', 'n1', { value: '12', placeholder: 'A number' }),
    S('n4', 'button', 'Square', 'n1', { text: 'Square it', bg: '#14b8a6' }, [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'this', event: 'clicked' }, { t: 'set', node: 'n5', prop: 'text', v: { t: 'suavecall', fn: 'square', a: { t: 'get', node: 'n3', prop: 'value' } } }] }]),
    S('n5', 'label', 'Result', 'n1', { text: '...', color: '#0f172a', size: 34 }),
    S('n6', 'suave', 'Maths', 'n1', { code: 'fn square(n) { n * n }' })
  ] }),
  'Traffic light': () => ({ name: 'Traffic light', vars: { step: 0 }, watch: { step: true }, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center', bg: '#14161f' }), S('n2', 'label', 'Light', 'n1', { text: 'STOP', size: 54, color: '#ef4444' }), S('n3', 'timer', 'Clock', 'n1', { interval: 1500, running: true }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'tick' }), { t: 'chgvar', name: 'step', v: { lit: 1 } }, { t: 'if', cond: { t: 'cmp', op: '>', a: { t: 'var', name: 'step' }, b: { lit: 2 } }, body: [{ t: 'setvar', name: 'step', v: { lit: 0 } }], els: [] }, { t: 'emit', name: 'light', v: { t: 'var', name: 'step' } }] }]),
    S('n4', 'label', 'Message', 'n1', { text: '', color: '#cbd5e1', size: 18 }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'light' }), { t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 0 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'STOP' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#ef4444' } }], els: [{ t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 1 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'READY' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#f59e0b' } }], els: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'GO' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#10b981' } }] }] }, { t: 'set', node: 'this', prop: 'text', v: { t: 'join', a: { lit: 'step ' }, b: { t: 'sig' } } }] }])] }),
  'Free layout': () => {
    const g = (xs, xo, ys, yo, w, h, ax, ay) => ({ pos: { xs: xs, xo: xo, ys: ys, yo: yo }, dim: { xs: 0, xo: w, ys: 0, yo: h }, anchor: { x: ax == null ? 0.5 : ax, y: ay == null ? 0.5 : ay } });
    return { name: 'Free layout', vars: {}, watch: {}, nodes: [
      S('n1', 'screen', 'Screen', null, { free: true, bg: '#1b2140' }),
      S('n2', 'label', 'Title', 'n1', Object.assign({ text: 'Scale + Offset', size: 44, color: '#ffffff' }, g(0.5, 0, 0, 70, 560, 70))),
      S('n3', 'box', 'Card', 'n1', Object.assign({ free: true, bg: '#2f3b63', radius: 16 }, g(0.5, 0, 0.55, 0, 520, 300))),
      S('n4', 'label', 'Note', 'n3', Object.assign({ text: 'Centered with 50% + 0px', size: 22, color: '#dfe3f0' }, g(0.5, 0, 0, 56, 440, 40))),
      S('n5', 'button', 'Left', 'n3', Object.assign({ text: 'Left' }, g(0, 90, 1, -60, 140, 52))),
      S('n6', 'button', 'Right', 'n3', Object.assign({ text: 'Right', bg: '#7b859d' }, g(1, -90, 1, -60, 140, 52))),
      S('n7', 'maspect', 'AspectRatio', 'n3', { ratio: 1.73 })
    ] };
  }
};

// ---------- start ----------
window.OmiBuilder = { project: () => proj, load: load, blank: blank, SAMPLES: SAMPLES, register: register, registerCategory: registerCategory, setMode: setMode, test: openTest, closeTest: closeTest, select: (id) => select(id), run: startMini, stop: stopMini, layout: () => LAYOUT };
let saved = null; try { saved = JSON.parse(localStorage.getItem('omicron_app_v1') || 'null'); } catch (e) { }
let m0 = 'design'; try { m0 = localStorage.getItem('omicron_mode') === 'logic' ? 'logic' : 'design'; } catch (e) { }
if (saved && saved.nodes && saved.nodes.length) load(saved); else load(SAMPLES.Counter());
applyLayout(); if (m0 === 'logic') setMode('logic');

})();
