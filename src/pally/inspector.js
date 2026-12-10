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
  var tab = 'design', lastSig = '';
  function V(n, w) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (w || 1.6) + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function setIcon(btn, name) { if (btn) { var s = btn.querySelector('svg'); if (s) s.outerHTML = V(name); } }
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function sels() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  function hex(c) { return typeof c === 'string' && /^#[0-9a-f]{6}$/i.test(c) ? c : typeof c === 'string' && /^#[0-9a-f]{3}$/i.test(c) ? '#' + c[1] + c[1] + c[2] + c[2] + c[3] + c[3] : '#888888'; }
  function sig() { var l = sels(); return tab + '|' + P.sel().join(',') + '|' + JSON.stringify(l) + '|' + pg().els.length + '|' + JSON.stringify(pg().bg) + '|' + (P.doc().cur); }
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
  function layers() {
    var d = P.doc(), p = pg(), ids = P.sel(), h = '<div class="ihd"><b>Pages</b><button class="iadd" id="ipadd" title="Add a page">' + V('plus') + '</button></div><div class="ilist">';
    d.pages.forEach(function (q, i) { h += '<div class="irow2 pgrow' + (i === d.cur ? ' on' : '') + '" data-pg="' + i + '"><span class="ico">' + V('copy') + '</span><span class="nm">Page ' + (i + 1) + '</span></div>'; });
    h += '</div><div class="ihd"><b>Layers</b></div><div class="ilist">';
    p.els.slice().reverse().forEach(function (e) {
      var name = e.type === 'text' ? (e.text || 'Text').replace(/\s+/g, ' ').slice(0, 26) : e.type === 'image' ? 'Picture' : e.shape === 'path' ? 'Path' : ((window.PL.SHAPES[e.shape] || {}).name || 'Shape');
      var ic = V(e.type === 'text' ? 'type' : e.type === 'image' ? 'image' : e.shape === 'path' ? 'spline' : 'shapes');
      h += '<div class="irow2' + (ids.indexOf(e.id) >= 0 ? ' on' : '') + '" data-id="' + e.id + '"><span class="ico">' + ic + '</span><span class="nm">' + esc(name) + '</span><button data-hid class="' + (e.hidden ? 'off' : '') + '" title="Hide or show">' + V('eye') + '</button><button data-lk title="Lock or unlock">' + V(e.locked ? 'lock' : 'lock-open') + '</button></div>';
    });
    return h + (p.els.length ? '' : '<p class="ihint">Nothing on this page yet. Add something from the left!</p>') + '</div>';
  }
  var tabsEl = null, bodyEl = null, indEl = null;
  function moveInd() { if (!tabsEl || !indEl) return; var b = tabsEl.querySelector('button.on'); if (!b) return; indEl.style.width = b.offsetWidth + 'px'; indEl.style.transform = 'translateX(' + b.offsetLeft + 'px)'; }
  function render() {
    if (!tabsEl) { box.innerHTML = '<div class="itabs"><button data-t="design">Design</button><button data-t="layers">Layers</button><i class="tab-ind"></i></div><div class="ibody"></div>'; tabsEl = box.querySelector('.itabs'); bodyEl = box.querySelector('.ibody'); indEl = tabsEl.querySelector('.tab-ind'); tabsEl.querySelectorAll('[data-t]').forEach(function (b) { b.onclick = function () { tab = b.dataset.t; render(); }; }); }
    tabsEl.querySelectorAll('[data-t]').forEach(function (b) { b.classList.toggle('on', b.dataset.t === tab); }); bodyEl.innerHTML = tab === 'design' ? design() : layers(); bodyEl.style.animation = 'none'; void bodyEl.offsetWidth; bodyEl.style.animation = ''; moveInd();
    lastSig = sig(); wire();
  }
  function wire() {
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
    box.querySelectorAll('.irow2:not(.pgrow)').forEach(function (r) {
      r.onclick = function (ev) { var id = r.dataset.id; if (ev.target.closest('[data-hid],[data-lk]')) return; var cur = P.sel(); P.select(ev.shiftKey ? (cur.indexOf(id) >= 0 ? cur.filter(function (x) { return x !== id; }) : cur.concat(id)) : [id]); };
      r.querySelector('[data-hid]').onclick = function () { var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.hidden = !e.hidden; P.drawPage(); P.commit(); render(); };
      r.querySelector('[data-lk]').onclick = function () { var e = pg().els.filter(function (x) { return x.id === r.dataset.id; })[0]; e.locked = !e.locked; P.drawPage(); P.commit(); render(); };
    });
    box.querySelectorAll('.isw i').forEach(function (i) { i.onclick = function () { /* page palette: just copies */ navigator.clipboard && navigator.clipboard.writeText(i.title); }; });
  }
  setInterval(function () { var a = document.activeElement; if (a && box.contains(a) && /^(INPUT|SELECT)$/.test(a.tagName) && a.type !== 'color') return; var s; try { s = sig(); } catch (e) { return; } if (s !== lastSig) render(); }, 180);
  // the dock: icon-only, in three tidy groups
  (function () { var dock = document.querySelector('.pro-dock'); if (!dock) return; var by = {}; [].forEach.call(dock.querySelectorAll('.pro-b'), function (b) { by[b.title] = b; });
    var IC = { 'Snaps': 'magnet', 'Auto layout': 'layout-grid', 'Components': 'component', 'Styles': 'palette', 'Blend': 'blend', 'Adjust': 'contrast', 'Shape math': 'combine', 'Grid': 'ruler', 'Inspect': 'code', 'Flowbin': 'share' };
    Object.keys(by).forEach(function (n) { if (IC[n]) setIcon(by[n], IC[n]); });
    var sh = document.getElementById('sharebtn'); if (sh) { var sp = sh.querySelector('span[data-i]'); if (sp) sp.innerHTML = V('users'); }
    var groups = [['Snaps', 'Grid'], ['Auto layout', 'Components', 'Styles'], ['Blend', 'Adjust', 'Shape math'], ['Inspect', 'Flowbin']];
    groups.forEach(function (g, gi) { if (gi) dock.appendChild(el('i', 'pro-sep')); g.forEach(function (n) { if (by[n]) dock.appendChild(by[n]); }); }); })();
  render();
  window.PallyInspector = { render: render };
})();
