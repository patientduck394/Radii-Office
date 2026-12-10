/* Pally Inspector (Unlicense / CC0): the right-hand panel. "Design" shows and edits what you picked (position, size, appearance, fill, stroke);
   with nothing picked it shows the page. "Layers" lists everything on the page. Built on window.Palette. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro; if (!P) return;
  var $ = function (id) { return document.getElementById(id); };
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  var main = $('main'); if (!main) return;
  var box = el('aside', 'insp'); box.id = 'insp'; main.appendChild(box);
  var tab = 'design', lastSig = '', swTab = 'swatches', lyTab = 'layers';
  function V(n, w) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (w || 1.6) + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function setIcon(btn, name) { if (btn) { var s = btn.querySelector('svg'); if (s) s.outerHTML = V(name); } }
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function sels() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  function hex(c) { return typeof c === 'string' && /^#[0-9a-f]{6}$/i.test(c) ? c : typeof c === 'string' && /^#[0-9a-f]{3}$/i.test(c) ? '#' + c[1] + c[1] + c[2] + c[2] + c[3] + c[3] : '#888888'; }
  function sig() { var l = sels(); return (P.doc().name || '') + swTab + lyTab + '|' + P.sel().join(',') + '|' + JSON.stringify(l) + '|' + pg().els.length + '|' + JSON.stringify(pg().bg) + '|' + (P.doc().cur); }
  function apply(props) { P.setProps(props); }
  function num(label, key, v, dis, step) { return '<label class="ifd"><i>' + label + '</i><input type="number" data-k="' + key + '" value="' + (v == null ? '' : Math.round(v * 100) / 100) + '"' + (dis ? ' disabled' : '') + (step ? ' step="' + step + '"' : '') + '></label>'; }
  function section(t, body, plus) { return '<section class="isec"><h6>' + t + (plus || '') + '</h6>' + body + '</section>'; }
  var ALIGN = [['l', 'M5 4v16M9 8h10M9 14h6'], ['c', 'M12 4v16M6 8h12M8 14h8'], ['r', 'M19 4v16M5 8h10M9 14h6'], ['t', 'M4 5h16M8 9v10M14 9v6'], ['m', 'M4 12h16M8 6v12M14 8v8'], ['b', 'M4 19h16M8 5v10M14 9v6']];

  function design() {
    var l = sels(), e = l[0], one = l.length === 1, h = '';
    if (!l.length) {
      var p = pg(), bg = (p.bg && p.bg.t === 'solid') ? p.bg.c : '#ffffff';
      h += section('Page', '<div class="irow">' + num('W', 'pw', p.w, true) + num('H', 'ph', p.h, true) + '<button class="imini" id="irs" title="Change the page size">Resize</button></div>');
      h += section('Background', '<div class="ifill"><input type="color" id="ibg" value="' + hex(bg) + '"><input type="text" id="ibgt" value="' + hex(bg).toUpperCase().slice(1) + '" maxlength="6"></div>');
      var st = (P.doc().colorStyles || []); h += section('Color styles', '<div class="isw">' + (st.length ? st.map(function (c) { return '<i style="background:' + c + '" title="' + c + '"></i>'; }).join('') : '<small>Save colors from the Styles button below the canvas.</small>') + '</div>');
      h += '<p class="ihint">Pick something on the page to edit it here. Press <kbd>P</kbd> for the Pen!</p>'; return h;
    }
    var bb = { x: Math.min.apply(0, l.map(function (q) { return q.x; })), y: Math.min.apply(0, l.map(function (q) { return q.y; })), x2: Math.max.apply(0, l.map(function (q) { return q.x + q.w; })), y2: Math.max.apply(0, l.map(function (q) { return q.y + q.h; })) };
    var kind = e.type === 'text' ? 'Text' : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : 'Shape';
    h += '<div class="ihead"><b>' + (one ? kind : l.length + ' things') + '</b><span>' + (one && e.locked ? 'Locked' : '') + '</span></div>';
    h += section('Position', '<div class="ialign">' + ALIGN.map(function (a) { return '<button data-al="' + a[0] + '" title="Align ' + { l: 'left', c: 'center', r: 'right', t: 'top', m: 'middle', b: 'bottom' }[a[0]] + '"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="' + a[1] + '"/></svg></button>'; }).join('') + '</div><div class="irow">' + num('X', 'x', one ? e.x : bb.x, !one) + num('Y', 'y', one ? e.y : bb.y, !one) + '</div><div class="irow">' + num('°', 'rot', one ? e.rot || 0 : 0, !one) + '<button class="imini" data-fl="x" title="Flip left to right">Flip H</button><button class="imini" data-fl="y" title="Flip top to bottom">Flip V</button></div>');
    h += section('Size', '<div class="irow">' + num('W', 'w', one ? e.w : bb.x2 - bb.x, !one) + num('H', 'h', one ? e.h : bb.y2 - bb.y, !one) + '</div>');
    h += section('Appearance', '<div class="irow">' + num('Opacity %', 'opacity', Math.round((e.opacity == null ? 1 : e.opacity) * 100), false) + (e.type !== 'text' ? num('Radius', 'radius', e.radius || 0, e.shape === 'path') : '') + '</div><label class="ifd wide"><i>Blend</i><select data-k="blend">' + ['normal', 'multiply', 'screen', 'overlay', 'darken', 'lighten', 'color-dodge', 'color-burn', 'hard-light', 'soft-light', 'difference', 'exclusion', 'hue', 'saturation', 'color', 'luminosity'].map(function (b) { return '<option' + ((e.blend || 'normal') === b ? ' selected' : '') + '>' + b + '</option>'; }).join('') + '</select></label>');
    if (e.type === 'text') {
      h += section('Text', '<div class="irow">' + num('Size', 'size', e.size, false) + '<button class="imini' + (e.bold ? ' on' : '') + '" data-tg="bold">Bold</button><button class="imini' + (e.italic ? ' on' : '') + '" data-tg="italic">Italic</button></div><div class="ialign two">' + ['left', 'center', 'right'].map(function (a) { return '<button data-ta="' + a + '"' + ((e.align || 'left') === a ? ' class="on"' : '') + '>' + a[0].toUpperCase() + a.slice(1) + '</button>'; }).join('') + '</div>');
      h += section('Color', '<div class="ifill"><input type="color" data-c="color" value="' + hex(e.color) + '"><input type="text" data-ct="color" value="' + hex(e.color).toUpperCase().slice(1) + '" maxlength="6"></div>');
    } else if (e.type === 'shape') {
      var f = e.fill, grad = f && typeof f === 'object';
      h += section('Fill', e.open ? '<small class="ihint">Open paths have a line only.</small>' : '<div class="ifill">' + (grad ? '<span class="gsw" style="background:linear-gradient(' + (f.a || 0) + 'deg,' + f.c1 + ',' + f.c2 + ')"></span><span class="gtx">Gradient</span><button class="imini" data-solid>Solid</button>' : '<input type="color" data-c="fill" value="' + hex(f) + '"><input type="text" data-ct="fill" value="' + (f ? hex(f).toUpperCase().slice(1) : '') + '" placeholder="none" maxlength="6"><button class="imini" data-nofill title="No fill">None</button>') + '</div>');
      h += section('Stroke', '<div class="ifill"><input type="color" data-c="stroke" value="' + hex(e.stroke) + '"><input type="text" data-ct="stroke" value="' + (typeof e.stroke === 'string' ? hex(e.stroke).toUpperCase().slice(1) : '') + '" placeholder="none" maxlength="6">' + num('Weight', 'sw', e.sw || 0, false, 1) + '</div>');
    }
    var fl = (e.fxs || []).map(function (f) { return '<span class="ifx' + (f.on === false ? ' off' : '') + '">' + (window.PL.FXKINDS[f.k] ? window.PL.FXKINDS[f.k].name : f.k) + '</span>'; }).join('');
    h += section('Effects', (fl ? '<div class="ifxl">' + fl + '</div>' : '') + '<div class="irow"><button class="imini" data-openfx>' + (fl ? 'Edit effects' : 'Add effects') + '</button></div>');
    return h;
  }

  var DEF = ['#000000', '#ffffff', '#ff8a1f', '#ef4444', '#f59e0b', '#eab308', '#84cc16', '#10b981', '#06b6d4', '#3b82f6', '#6366f1', '#8b5cf6', '#ec4899', '#64748b', '#94a3b8', '#e2e8f0'];
  function curColor() { var e = sels()[0]; if (!e) return '#ff8a1f'; var c = e.type === 'text' ? e.color : e.fill; return typeof c === 'string' ? c : '#ff8a1f'; }
  function setColor(c) { var l = sels(); if (!l.length) { X && X.toast && X.toast('Pick something to paint first!'); return; } l.forEach(function (e) { if (e.type === 'text') e.color = c; else if (e.type === 'shape' && !e.open) e.fill = c; else if (e.type === 'shape' && e.open) e.stroke = c; }); P.drawPage(); P.select(P.sel()); P.commit(); }
  function hsl(c) { var r = parseInt(hex(c).slice(1, 3), 16) / 255, g = parseInt(hex(c).slice(3, 5), 16) / 255, b = parseInt(hex(c).slice(5, 7), 16) / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, h = 0, s = 0; if (mx !== mn) { var d = mx - mn; s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; } return [Math.round(h), Math.round(s * 100), Math.round(l * 100)]; }
  function fromHsl(h, s, l) { s /= 100; l /= 100; var k = function (n) { return (n + h / 30) % 12; }, a = s * Math.min(l, 1 - l), f = function (n) { return l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1))); }; var x = function (v) { return ('0' + Math.round(v * 255).toString(16)).slice(-2); }; return '#' + x(f(0)) + x(f(8)) + x(f(4)); }
  function swatches() {
    var st = P.doc().colorStyles || [], h = '<div class="swg">' + DEF.concat(st).map(function (c) { return '<button class="swb" data-sw="' + c + '" title="' + c + '" style="--c:' + c + '"></button>'; }).join('') + '<button class="swb add" data-swadd title="Save the color of the picked thing">+</button></div>'; return h;
  }
  function colorTab() {
    var c = curColor(), t = hsl(c);
    return '<div class="clr"><div class="clrrow"><span>Hue</span><input type="range" class="hue" data-hsl="0" min="0" max="360" value="' + t[0] + '"><b>' + t[0] + '</b></div><div class="clrrow"><span>Saturation</span><input type="range" class="sat" data-hsl="1" min="0" max="100" value="' + t[1] + '" style="--h:' + t[0] + '"><b>' + t[1] + '</b></div><div class="clrrow"><span>Lightness</span><input type="range" class="lig" data-hsl="2" min="0" max="100" value="' + t[2] + '" style="--h:' + t[0] + '"><b>' + t[2] + '</b></div><div class="ifill" style="margin-top:10px"><input type="color" data-pick value="' + hex(c) + '"><input type="text" data-hexin value="' + hex(c).toUpperCase().slice(1) + '" maxlength="6"></div></div>';
  }
  function thumb(e) { if (e.type === 'text') return '<span class="th t">T</span>'; if (e.type === 'image') { var src = (P.IMG() || {})[e.img]; return '<span class="th" style="background-image:url(' + (src ? src : '') + ')"></span>'; } var f = e.fill; var bg = typeof f === 'string' ? f : f && f.c1 ? 'linear-gradient(' + (f.a || 0) + 'deg,' + f.c1 + ',' + f.c2 + ')' : 'transparent'; return '<span class="th" style="background:' + bg + ';' + (e.stroke && typeof e.stroke === 'string' ? 'box-shadow:inset 0 0 0 2px ' + e.stroke + ';' : '') + (e.shape === 'circle' ? 'border-radius:50%' : '') + '"></span>'; }
  function layers() {
    var p = pg(), ids = P.sel(), e0 = sels()[0], h = '<div class="lybar"><label class="ifd"><i>Blend</i><select data-k="blend"' + (e0 ? '' : ' disabled') + '>' + ['normal', 'multiply', 'screen', 'overlay', 'darken', 'lighten', 'color-dodge', 'color-burn', 'hard-light', 'soft-light', 'difference', 'exclusion', 'hue', 'saturation', 'color', 'luminosity'].map(function (b) { return '<option' + (e0 && (e0.blend || 'normal') === b ? ' selected' : '') + '>' + b + '</option>'; }).join('') + '</select></label><label class="ifd" style="flex:0 0 96px"><i>Opacity</i><input type="number" data-k="opacity" value="' + (e0 ? Math.round((e0.opacity == null ? 1 : e0.opacity) * 100) : 100) + '"' + (e0 ? '' : ' disabled') + '><i>%</i></label></div><div class="ilist" id="lylist">';
    p.els.slice().reverse().forEach(function (e) {
      var name = e.type === 'text' ? (e.text || 'Text').replace(/\s+/g, ' ').slice(0, 26) : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : ((window.PL.SHAPES[e.shape] || {}).name || 'Shape');
      h += '<div class="lyr' + (ids.indexOf(e.id) >= 0 ? ' on' : '') + (e.hidden ? ' hid' : '') + '" draggable="true" data-id="' + e.id + '"><button class="eye" data-hid title="Hide or show">' + V('eye') + '</button>' + thumb(e) + '<span class="nm">' + esc(name) + '</span><button class="lk' + (e.locked ? ' on' : '') + '" data-lk title="Lock or unlock">' + V(e.locked ? 'lock' : 'lock-open') + '</button></div>';
    });
    return h + '</div>' + (p.els.length ? '' : '<p class="ihint">Nothing on this page yet. Draw something with the tools on the left!</p>');
  }
  function pagesTab() {
    var d = P.doc(), p = pg(), bg = (p.bg && p.bg.t === 'solid') ? p.bg.c : '#ffffff', h = '<div class="ihd"><b>Pages</b><button class="iadd" id="ipadd" title="Add a page">' + V('plus') + '</button></div><div class="ilist">';
    d.pages.forEach(function (q, i) { h += '<div class="lyr pgrow' + (i === d.cur ? ' on' : '') + '" data-pg="' + i + '"><span class="th t">' + (i + 1) + '</span><span class="nm">Page ' + (i + 1) + '</span></div>'; });
    return h + '</div>' + section('Page', '<div class="irow">' + num('W', 'pw', p.w, true) + num('H', 'ph', p.h, true) + '<button class="imini" id="irs" title="Change the page size">Resize</button></div><div class="ifill" style="margin-top:8px"><input type="color" id="ibg" value="' + hex(bg) + '"><input type="text" id="ibgt" value="' + hex(bg).toUpperCase().slice(1) + '" maxlength="6"></div>');
  }
  /* ---------- the three places ---------- */
  var work = $('work'), props = el('div', 'props'); props.id = 'props'; props.innerHTML = '<div class="pph"><b>Properties</b><span class="ppk"></span><button class="ppb" data-pc title="Collapse">' + V('minus') + '</button></div><div class="ppb2"></div>'; if (work) work.appendChild(props);
  var propsBody = props.querySelector('.ppb2'), propsKind = props.querySelector('.ppk');
  box.innerHTML = '<section class="pn" id="pnsw"><div class="itabs"><button data-st="swatches">Swatches</button><button data-st="color">Color</button><i class="tab-ind"></i></div><div class="ibody"></div></section><section class="pn grow" id="pnly"><div class="itabs"><button data-lt="layers">Layers</button><button data-lt="pages">Pages</button><i class="tab-ind"></i></div><div class="ibody"></div></section>';
  var swBox = box.querySelector('#pnsw'), lyBox = box.querySelector('#pnly');
  function ind(panel) { var t = panel.querySelector('.itabs'), i = t.querySelector('.tab-ind'), b = t.querySelector('button.on'); if (b) { i.style.width = b.offsetWidth + 'px'; i.style.transform = 'translateX(' + b.offsetLeft + 'px)'; } }
  var collapsed = false; try { collapsed = localStorage.getItem('pally_props_collapsed') === '1'; } catch (e) { }
  function renderProps() { var has = sels().length > 0; props.classList.toggle('show', has); props.classList.toggle('collapsed', collapsed); if (has) { var l = sels(), e = l[0]; propsKind.textContent = l.length > 1 ? l.length + ' things' : e.type === 'text' ? 'Text' : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : 'Shape'; propsBody.innerHTML = design().replace(/<div class="ihead">.*?<\/div>/, ''); wire(props); } }
  function renderSw() { swBox.querySelectorAll('[data-st]').forEach(function (b) { b.classList.toggle('on', b.dataset.st === swTab); }); swBox.querySelector('.ibody').innerHTML = swTab === 'swatches' ? swatches() : colorTab(); ind(swBox); wireSw(); }
  function renderLy() { lyBox.querySelectorAll('[data-lt]').forEach(function (b) { b.classList.toggle('on', b.dataset.lt === lyTab); }); lyBox.querySelector('.ibody').innerHTML = lyTab === 'layers' ? layers() : pagesTab(); ind(lyBox); wire(lyBox); wireLy(); }
  var dtab = el('div', 'doctab'); if (work) work.appendChild(dtab); var zi = el('span', 'zinfo'); var zb = $('zoombar'); if (zb) zb.appendChild(zi);
  function render() { renderProps(); renderSw(); renderLy(); var d = P.doc(), p = pg(); dtab.innerHTML = esc(d.name || 'Untitled design') + ' <i>' + p.w + ' × ' + p.h + '</i>'; zi.textContent = p.w + ' × ' + p.h + ' px · Page ' + (d.cur + 1) + ' of ' + d.pages.length; lastSig = sig(); }
  swBox.querySelectorAll('[data-st]').forEach(function (b) { b.onclick = function () { swTab = b.dataset.st; renderSw(); }; });
  lyBox.querySelectorAll('[data-lt]').forEach(function (b) { b.onclick = function () { lyTab = b.dataset.lt; renderLy(); }; });
  props.querySelector('[data-pc]').onclick = function () { collapsed = !collapsed; props.classList.toggle('collapsed', collapsed); try { localStorage.setItem('pally_props_collapsed', collapsed ? '1' : '0'); } catch (e) { } };
  // drag the panel by its header
  (function () { var h = props.querySelector('.pph'), pos = null; try { pos = JSON.parse(localStorage.getItem('pally_props_pos') || 'null'); } catch (e) { } if (pos) { props.style.left = pos.x + 'px'; props.style.top = pos.y + 'px'; props.style.right = 'auto'; }
    h.onpointerdown = function (ev) { if (ev.target.closest('button')) return; var r = props.getBoundingClientRect(), w = work.getBoundingClientRect(), ox = ev.clientX - r.left, oy = ev.clientY - r.top; h.setPointerCapture(ev.pointerId); props.classList.add('drag');
      h.onpointermove = function (e) { var x = Math.max(6, Math.min(w.width - r.width - 6, e.clientX - w.left - ox)), y = Math.max(6, Math.min(w.height - 60, e.clientY - w.top - oy)); props.style.left = x + 'px'; props.style.top = y + 'px'; props.style.right = 'auto'; };
      h.onpointerup = function () { h.onpointermove = null; props.classList.remove('drag'); try { localStorage.setItem('pally_props_pos', JSON.stringify({ x: parseInt(props.style.left, 10), y: parseInt(props.style.top, 10) })); } catch (e) { } }; }; })();
  function wireSw() {
    swBox.querySelectorAll('[data-sw]').forEach(function (b) { b.onclick = function () { setColor(b.dataset.sw); }; });
    var add = swBox.querySelector('[data-swadd]'); if (add) add.onclick = function () { var c = curColor(), d = P.doc(); d.colorStyles = d.colorStyles || []; if (d.colorStyles.indexOf(c) < 0 && DEF.indexOf(c) < 0) d.colorStyles.push(c); P.commit(); renderSw(); };
    var rg = swBox.querySelectorAll('[data-hsl]'); rg.forEach(function (r) { r.oninput = function () { var v = []; rg.forEach(function (x) { v.push(+x.value); }); rg.forEach(function (x) { x.style.setProperty('--h', v[0]); x.nextSibling.textContent = x.value; }); var c = fromHsl(v[0], v[1], v[2]); var he = swBox.querySelector('[data-hexin]'), pk = swBox.querySelector('[data-pick]'); if (he) he.value = c.toUpperCase().slice(1); if (pk) pk.value = c; setColor(c); }; });
    var pk = swBox.querySelector('[data-pick]'); if (pk) pk.oninput = function () { setColor(pk.value); };
    var he = swBox.querySelector('[data-hexin]'); if (he) he.onchange = function () { var v = he.value.replace('#', ''); if (/^[0-9a-f]{6}$/i.test(v)) { setColor('#' + v); renderSw(); } };
  }
  function wireLy() {
    var list = lyBox.querySelector('#lylist'); if (!list) return; var dragId = null;
    list.querySelectorAll('.lyr').forEach(function (r) {
      r.ondragstart = function (ev) { dragId = r.dataset.id; r.classList.add('dragging'); ev.dataTransfer.effectAllowed = 'move'; try { ev.dataTransfer.setData('text/plain', dragId); } catch (e) { } };
      r.ondragend = function () { r.classList.remove('dragging'); list.querySelectorAll('.lyr').forEach(function (x) { x.classList.remove('over-t', 'over-b'); }); };
      r.ondragover = function (ev) { ev.preventDefault(); var rc = r.getBoundingClientRect(), top = ev.clientY < rc.top + rc.height / 2; r.classList.toggle('over-t', top); r.classList.toggle('over-b', !top); };
      r.ondragleave = function () { r.classList.remove('over-t', 'over-b'); };
      r.ondrop = function (ev) { ev.preventDefault(); var rc = r.getBoundingClientRect(), top = ev.clientY < rc.top + rc.height / 2, p = pg(); if (!dragId || dragId === r.dataset.id) return; var from = p.els.filter(function (x) { return x.id === dragId; })[0]; if (!from) return; p.els = p.els.filter(function (x) { return x.id !== dragId; }); var at = p.els.map(function (x) { return x.id; }).indexOf(r.dataset.id); p.els.splice(top ? at + 1 : at, 0, from); P.drawPage(); P.select(P.sel()); P.commit(); renderLy(); };
    });
  }
  function wire(box) {
    box.querySelectorAll('input[type=number][data-k], select[data-k]').forEach(function (i) {
      i.onchange = function () { var k = i.dataset.k, v = i.tagName === 'SELECT' ? i.value : +i.value; if (i.tagName !== 'SELECT' && isNaN(v)) return; var o = {}; if (k === 'opacity') o.opacity = Math.max(0, Math.min(1, v / 100)); else if (k === 'w' || k === 'h') o[k] = Math.max(1, v); else if (k === 'sw' || k === 'radius' || k === 'size') o[k] = Math.max(0, v); else o[k] = v; apply(o); };
    });
    box.querySelectorAll('[data-c]').forEach(function (c) { c.oninput = function () { var o = {}; o[c.dataset.c] = c.value; apply(o); var t = box.querySelector('[data-ct=' + c.dataset.c + ']'); if (t) t.value = c.value.toUpperCase().slice(1); }; });
    box.querySelectorAll('[data-ct]').forEach(function (t) { t.onchange = function () { var v = t.value.trim().replace('#', ''), o = {}; if (!v) o[t.dataset.ct] = null; else if (/^[0-9a-f]{6}$/i.test(v)) o[t.dataset.ct] = '#' + v; else return; apply(o); render(); }; });
    var nf = box.querySelector('[data-nofill]'); if (nf) nf.onclick = function () { apply({ fill: null }); render(); };
    var so = box.querySelector('[data-solid]'); if (so) so.onclick = function () { apply({ fill: '#ff8a1f' }); render(); };
    box.querySelectorAll('[data-tg]').forEach(function (b) { b.onclick = function () { var o = {}, e = sels()[0]; o[b.dataset.tg] = !e[b.dataset.tg]; apply(o); render(); }; });
    box.querySelectorAll('[data-ta]').forEach(function (b) { b.onclick = function () { apply({ align: b.dataset.ta }); render(); }; });
    box.querySelectorAll('[data-fl]').forEach(function (b) { b.onclick = function () { var e = sels()[0], o = {}; if (b.dataset.fl === 'x') o.flipX = !e.flipX; else o.flipY = !e.flipY; apply(o); }; });
    var sh = box.querySelector('[data-sh]'); if (sh) sh.onclick = function () { var e = sels()[0]; apply({ shadow: e.shadow ? null : { x: 0, y: 10, b: 28, c: 'rgba(0,0,0,.35)' } }); render(); };
    box.querySelectorAll('[data-al]').forEach(function (b) { b.onclick = function () { var l = sels(), p = pg(), bb = l.length > 1 ? { x: Math.min.apply(0, l.map(function (q) { return q.x; })), y: Math.min.apply(0, l.map(function (q) { return q.y; })), x2: Math.max.apply(0, l.map(function (q) { return q.x + q.w; })), y2: Math.max.apply(0, l.map(function (q) { return q.y + q.h; })) } : { x: 0, y: 0, x2: p.w, y2: p.h }; l.forEach(function (e) { var a = b.dataset.al; if (a === 'l') e.x = bb.x; if (a === 'c') e.x = Math.round((bb.x + bb.x2) / 2 - e.w / 2); if (a === 'r') e.x = bb.x2 - e.w; if (a === 't') e.y = bb.y; if (a === 'm') e.y = Math.round((bb.y + bb.y2) / 2 - e.h / 2); if (a === 'b') e.y = bb.y2 - e.h; }); P.drawPage(); P.select(P.sel()); P.commit(); render(); }; });
    var ofx = box.querySelector('[data-openfx]'); if (ofx) ofx.onclick = function () { var b = document.querySelector('#rail button[title=Effects]'); if (b) b.click(); };
    var rs = $('irs'); if (rs) rs.onclick = function () { $('resize').click(); };
    var bg = $('ibg'); if (bg) bg.oninput = function () { pg().bg = { t: 'solid', c: bg.value }; P.drawPage(); $('ibgt').value = bg.value.toUpperCase().slice(1); }; if (bg) bg.onchange = function () { P.commit(); };
    var bt = $('ibgt'); if (bt) bt.onchange = function () { var v = bt.value.replace('#', ''); if (/^[0-9a-f]{6}$/i.test(v)) { pg().bg = { t: 'solid', c: '#' + v }; P.drawPage(); P.commit(); render(); } };
    box.querySelectorAll('[data-pg]').forEach(function (r) { r.onclick = function () { var b = $('pages').querySelectorAll('.pg')[+r.dataset.pg]; if (b) b.click(); setTimeout(render, 80); }; });
    var pa = $('ipadd'); if (pa) pa.onclick = function () { var b = $('pages').querySelector('.addpg'); if (b) b.click(); setTimeout(render, 120); };
    box.querySelectorAll('.lyr:not(.pgrow)').forEach(function (r) {
      r.onclick = function (ev) { var id = r.dataset.id; if (ev.target.closest('[data-hid],[data-lk]')) return; var cur = P.sel(); P.select(ev.shiftKey ? (cur.indexOf(id) >= 0 ? cur.filter(function (x) { return x !== id; }) : cur.concat(id)) : [id]); };
      r.querySelector('[data-hid]').onclick = function (ev) { ev.stopPropagation(); var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.hidden = !e.hidden; P.drawPage(); P.commit(); render(); };
      r.querySelector('[data-lk]').onclick = function (ev) { ev.stopPropagation(); var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.locked = !e.locked; P.drawPage(); P.commit(); render(); };
    });
    box.querySelectorAll('.isw i').forEach(function (i) { i.onclick = function () { /* page palette: just copies */ navigator.clipboard && navigator.clipboard.writeText(i.title); }; });
  }
  setInterval(function () { var a = document.activeElement; if (a && (props.contains(a) || box.contains(a)) && /^(INPUT|SELECT)$/.test(a.tagName) && a.type !== 'color' && a.type !== 'range') return; var s; try { s = sig(); } catch (e) { return; } if (s !== lastSig) render(); }, 180);
  var sh = document.getElementById('sharebtn'); if (sh) { var sp = sh.querySelector('span[data-i]'); if (sp) sp.innerHTML = V('users'); }
  render();
  window.PallyInspector = { render: render };
})();
