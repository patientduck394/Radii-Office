/* Pally themes: color themes you can make yourself, five layouts, and panels you can drag anywhere. Unlicense. */
(function () {
  'use strict';
  var root = document.documentElement;
  var STOPS = [0x14, 0x18, 0x1c, 0x1f, 0x22, 0x26, 0x2b, 0x30, 0x36, 0x3c, 0x45, 0x55, 0x7d, 0x8a, 0xa8, 0xc4, 0xd4];
  var DEFAULT = { id: 'graphite', name: 'Graphite', mode: 'dark', bg: '#18181b', acc: '#ff8a1f', rk: 1, font: 'inter' };
  var PRESETS = [
    DEFAULT,
    { id: 'midnight', name: 'Midnight', mode: 'dark', bg: '#0f1424', acc: '#5b8cff', rk: 1, font: 'inter' },
    { id: 'oled', name: 'Black', mode: 'dark', bg: '#050505', acc: '#a78bfa', rk: 1, font: 'inter' },
    { id: 'forest', name: 'Forest', mode: 'dark', bg: '#111a15', acc: '#34d399', rk: 1, font: 'inter' },
    { id: 'rose', name: 'Rose', mode: 'dark', bg: '#1d1418', acc: '#fb5c93', rk: 1.2, font: 'rounded' },
    { id: 'ocean', name: 'Ocean', mode: 'dark', bg: '#0b1b24', acc: '#22d3ee', rk: 1, font: 'inter' },
    { id: 'crimson', name: 'Crimson', mode: 'dark', bg: '#1b1011', acc: '#ef4444', rk: .6, font: 'inter' },
    { id: 'terminal', name: 'Terminal', mode: 'dark', bg: '#0a120a', acc: '#4ade80', rk: 0, font: 'mono' },
    { id: 'paper', name: 'Paper', mode: 'light', bg: '#f1f1f3', acc: '#2563eb', rk: 1, font: 'inter' },
    { id: 'sand', name: 'Sand', mode: 'light', bg: '#f3eee3', acc: '#e8741a', rk: 1.2, font: 'inter' },
    { id: 'mint', name: 'Mint', mode: 'light', bg: '#ecf5f0', acc: '#0f9f6e', rk: 1, font: 'rounded' },
    { id: 'lavender', name: 'Lavender', mode: 'light', bg: '#efecf9', acc: '#7c3aed', rk: 1.3, font: 'rounded' },
    { id: 'journal', name: 'Journal', mode: 'light', bg: '#f7f4ec', acc: '#b45309', rk: .4, font: 'serif' }
  ];
  var LAYOUTS = [
    { id: 'classic', name: 'Classic', svg: '<rect x="1" y="1" width="6" height="30" rx="2"/><rect x="9" y="1" width="30" height="30" rx="2" class="w"/><rect x="41" y="1" width="12" height="30" rx="2"/>' },
    { id: 'mirror', name: 'Mirror', svg: '<rect x="1" y="1" width="12" height="30" rx="2"/><rect x="15" y="1" width="30" height="30" rx="2" class="w"/><rect x="47" y="1" width="6" height="30" rx="2"/>' },
    { id: 'float', name: 'Floating', svg: '<rect x="1" y="1" width="52" height="30" rx="2" class="w"/><rect x="3" y="4" width="5" height="24" rx="2"/><rect x="40" y="4" width="12" height="24" rx="2"/>' },
    { id: 'top', name: 'Top bar', svg: '<rect x="1" y="1" width="52" height="6" rx="2"/><rect x="1" y="9" width="37" height="22" rx="2" class="w"/><rect x="40" y="9" width="13" height="22" rx="2"/>' },
    { id: 'focus', name: 'Focus', svg: '<rect x="1" y="1" width="6" height="30" rx="2"/><rect x="9" y="1" width="44" height="30" rx="2" class="w"/><rect x="48" y="4" width="3" height="24" rx="1.5"/>' }
  ];
  var st = { theme: DEFAULT, layout: 'classic' }, custom = [], setNames = [];
  function lsGet(k, d) { try { var v = JSON.parse(localStorage.getItem(k)); return v == null ? d : v; } catch (e) { return d; } }
  function lsSet(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { } }

  /* ---------- colors ---------- */
  function hex2rgb(h) { h = (h || '#000').replace('#', ''); if (h.length === 3) h = h.replace(/./g, '$&$&'); var n = parseInt(h, 16) || 0; return [n >> 16 & 255, n >> 8 & 255, n & 255]; }
  function rgb2hsl(r, g, b) { r /= 255; g /= 255; b /= 255; var mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, h = 0, s = 0, d = mx - mn; if (d) { s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; } return [h, s, l]; }
  function hsl(h, s, l) { l = Math.max(0, Math.min(1, l)); s = Math.max(0, Math.min(1, s)); var a = s * Math.min(l, 1 - l), f = function (n) { var k = (n + h / 30) % 12, c = l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1)); return Math.round(c * 255); }; return '#' + [f(0), f(8), f(4)].map(function (v) { return (v < 16 ? '0' : '') + v.toString(16); }).join(''); }
  function lum(rgb) { return (0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]) / 255; }
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
  var LIGHT_D = [-0.03, 0, 0.012, 0.03, 0.04, -0.012, -0.04, -0.075, -0.11, -0.15, -0.21, -0.34];
  var LIGHT_ABS = [0.5, 0.45, 0.34, 0.22, 0.13];
  function build(t) {
    var v = {}, bg = hex2rgb(t.bg), H = rgb2hsl(bg[0], bg[1], bg[2]), h = H[0], s = Math.min(H[1], .7), Lb = H[2], light = t.mode === 'light', g = [];
    STOPS.forEach(function (x, i) {
      var l = x / 255, sat, out;
      if (!light) { var f = clamp((0.5 - l) / 0.406, 0, 1); out = l + (Lb - 0.094) * f; sat = s * (0.3 + 0.7 * f); }
      else if (i < 12) { out = clamp(Lb + LIGHT_D[i], 0, 1); sat = s * (0.5 + 0.5 * (i < 5 ? 1 : .8)); }
      else { out = LIGHT_ABS[i - 12]; sat = s * .35; }
      g.push(hsl(h, sat, out)); v['--g' + i] = g[i];
    });
    var ink = t.ink || (light ? hsl(h, s * .5, .09) : hsl(h, s * .25, .95)), acc = t.acc || '#ff8a1f', ar = hex2rgb(acc), AH = rgb2hsl(ar[0], ar[1], ar[2]), onDark = lum(ar) > .5, on = onDark ? '#14110d' : '#ffffff';
    v['--bg'] = g[1]; v['--work'] = g[1]; v['--panel'] = g[3]; v['--card'] = g[3]; v['--side'] = g[0]; v['--line'] = g[7]; v['--hover'] = g[6]; v['--input'] = g[4]; v['--ink'] = ink; v['--dim'] = g[13];
    v['--acc'] = acc; v['--acc2'] = acc; v['--cy'] = acc; v['--cy2'] = acc; v['--pro-acc'] = acc; v['--on-acc'] = on; v['--acc-rgb'] = ar.join(' '); v['--on-rgb'] = hex2rgb(on).join(' ');
    v['--acc-hi'] = hsl(AH[0], AH[1], clamp(AH[2] + .08, 0, .95)); v['--acc-pale'] = hsl(AH[0], AH[1], clamp(AH[2] + .3, 0, .93));
    var soft = 'rgb(' + ar.join(' ') + ' / .14)'; v['--cybg'] = soft; v['--acc-soft'] = soft; v['--pro-acc-soft'] = soft;
    v['--pro-line'] = g[7]; v['--pro-ink'] = ink; v['--pro-dim'] = g[13]; v['--pro-card'] = g[3]; v['--pro-card2'] = g[6];
    var rk = t.rk == null ? 1 : t.rk; v['--rk'] = String(rk); v['--r'] = Math.round(10 * rk) + 'px'; v['--rs'] = Math.round(6 * rk) + 'px'; v['--rc'] = Math.round(10 * rk) + 'px'; v['--rm'] = Math.round(14 * rk) + 'px'; v['--rl'] = Math.round(18 * rk) + 'px';
    v['--shadow'] = light ? '0 12px 40px rgba(30,30,50,.22)' : '0 12px 40px rgba(0,0,0,.7)'; v['color-scheme'] = light ? 'light' : 'dark';
    v['--_bg'] = bg; return v;
  }
  function applyTheme(t, keep) {
    var vars = build(t); setNames.forEach(function (n) { root.style.removeProperty(n); }); setNames = [];
    if (t.id !== 'graphite' || (t.rk != null && t.rk !== 1) || t.acc !== DEFAULT.acc || t.mode !== 'dark' || t.bg !== DEFAULT.bg || t.ink) { Object.keys(vars).forEach(function (n) { if (n === '--_bg') return; root.style.setProperty(n, vars[n]); setNames.push(n); }); }
    if (t.font && t.font !== 'inter') root.setAttribute('data-font', t.font); else root.removeAttribute('data-font');
    root.setAttribute('data-theme-mode', t.mode); root.style.colorScheme = t.mode;
    var meta = document.querySelector('meta[name=theme-color]'); if (meta) meta.setAttribute('content', vars['--g0']);
    st.theme = t; if (!keep) lsSet('pally_theme2', { theme: t, layout: st.layout });
  }
  function applyLayout(id, keep) { if (!keep && id !== st.layout && window.__pallyFreeReset) window.__pallyFreeReset(); st.layout = id; if (id === 'classic') root.removeAttribute('data-layout'); else root.setAttribute('data-layout', id); if (!keep) lsSet('pally_theme2', { theme: st.theme, layout: id }); setTimeout(clampFree, 50); }

  /* start with the saved look before anything is drawn */
  var saved = lsGet('pally_theme2', null); custom = lsGet('pally_themes_custom', []);
  if (saved && saved.theme) { st.theme = saved.theme; st.layout = saved.layout || 'classic'; }
  applyTheme(st.theme, true); applyLayout(st.layout, true);

  /* ---------- movable panels ---------- */
  var PANELS = ['rail', 'insp', 'bar', 'opts', 'top'], free = lsGet('pally_ui_pos', {});
  function $(id) { return document.getElementById(id); }
  var pill = null;
  function pillSync() {
    var any = PANELS.some(function (id) { return free[id]; });
    if (any && !pill) { pill = document.createElement('button'); pill.type = 'button'; pill.className = 'resetpill'; pill.textContent = 'Put panels back'; pill.title = 'Move every panel back to its place (Ctrl+Shift+0)'; pill.onclick = function () { resetPanels(); }; document.body.appendChild(pill); }
    if (pill) pill.hidden = !any;
  }
  function setCols() { pillSync(); var m = $('main'); if (!m) return; if (free.rail) m.style.setProperty('--cr', '0px'); else m.style.removeProperty('--cr'); if (free.insp) m.style.setProperty('--ci', '0px'); else m.style.removeProperty('--ci'); }
  function place(el, id) { var p = free[id]; if (!p) return; el.classList.add('free'); el.style.left = p.x + 'px'; el.style.top = p.y + 'px'; el.style.width = p.w + 'px'; if (p.h) { el.style.height = p.h + 'px'; el.style.maxHeight = Math.max(160, innerHeight - p.y - 8) + 'px'; } }
  function dock(id) { var el = $(id); delete free[id]; lsSet('pally_ui_pos', free); if (el) { el.classList.remove('free'); ['left', 'top', 'width', 'height', 'maxHeight'].forEach(function (k) { el.style[k] = ''; }); } setCols(); }
  function clampFree() { PANELS.forEach(function (id) { var el = $(id), p = free[id]; if (!el || !p) return; p.x = clamp(p.x, 6 - p.w + 60, innerWidth - 60); p.y = clamp(p.y, 0, innerHeight - 40); el.style.left = p.x + 'px'; el.style.top = p.y + 'px'; }); }
  function gripFor(id) {
    var el = $(id); if (!el || el.querySelector(':scope > .grip')) return; el.classList.add('arr'); if (getComputedStyle(el).position === 'static') el.style.position = el.style.position || '';
    var g = document.createElement('span'); g.className = 'grip'; g.title = 'Drag to move this panel. Double-click to put it back!'; el.appendChild(g);
    g.addEventListener('dblclick', function () { dock(id); });
    g.addEventListener('pointerdown', function (ev) {
      ev.preventDefault(); ev.stopPropagation(); var r = el.getBoundingClientRect();
      if (!free[id]) { free[id] = { x: r.left, y: r.top, w: Math.min(r.width, id === 'rail' || id === 'insp' ? 400 : innerWidth - 40), h: (id === 'rail' || id === 'insp') ? Math.min(r.height, innerHeight - 20) : 0 }; place(el, id); setCols(); }
      var p = free[id], sx = ev.clientX, sy = ev.clientY, ox = p.x, oy = p.y; el.classList.add('dragging'); g.setPointerCapture(ev.pointerId);
      var mv = function (e) { p.x = clamp(ox + e.clientX - sx, 60 - p.w, innerWidth - 60); p.y = clamp(oy + e.clientY - sy, 0, innerHeight - 40); el.style.left = p.x + 'px'; el.style.top = p.y + 'px'; if (p.h) el.style.maxHeight = Math.max(160, innerHeight - p.y - 8) + 'px'; };
      var up = function () { el.classList.remove('dragging'); g.removeEventListener('pointermove', mv); g.removeEventListener('pointerup', up); g.removeEventListener('pointercancel', up); lsSet('pally_ui_pos', free); };
      g.addEventListener('pointermove', mv); g.addEventListener('pointerup', up); g.addEventListener('pointercancel', up);
    });
  }
  function setupPanels() { PANELS.forEach(function (id) { var el = $(id); if (!el) return; gripFor(id); if (free[id]) place(el, id); }); setCols(); }
  function resetPanels() { PANELS.forEach(function (id) { if (free[id]) dock(id); }); free = {}; lsSet('pally_ui_pos', free); setCols(); }
  window.__pallyFreeReset = function () { resetPanels(); };
  window.addEventListener('resize', clampFree);
  document.addEventListener('keydown', function (e) { if ((e.ctrlKey || e.metaKey) && e.shiftKey && (e.key === '0' || e.key === ')' || e.code === 'Digit0')) { e.preventDefault(); resetPanels(); } });

  /* ---------- the window ---------- */
  var win = null, editing = null, backup = null;
  function card(t, mine) {
    var v = build(t), b = document.createElement('button'); b.type = 'button'; b.className = 'thc' + (st.theme.id === t.id ? ' on' : ''); b.dataset.id = t.id;
    b.innerHTML = '<div class="pv" style="background:' + v['--g1'] + '"><i style="background:' + v['--g0'] + '"></i><div class="m" style="background:' + v['--g3'] + ';border-radius:4px"><u style="background:' + v['--ink'] + '"></u><u style="background:' + v['--g9'] + '"></u></div><i style="background:' + v['--g3'] + ';border:1px solid ' + v['--g7'] + '"></i><b style="position:absolute;right:7px;bottom:6px;width:12px;height:12px;border-radius:50%;background:' + t.acc + '"></b></div><span>' + esc(t.name) + '</span>' + (mine ? '<em class="del" title="Delete this theme">×</em>' : '');
    return b;
  }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function render() {
    if (!win) return; var b = win.querySelector('.thb');
    var lay = LAYOUTS.map(function (l) { return '<button type="button" data-l="' + l.id + '"' + (st.layout === l.id ? ' class="on"' : '') + '><svg viewBox="0 0 54 32" fill="var(--g9)">' + l.svg.replace(/class="w"/g, 'fill="var(--g5)"') + '</svg>' + l.name + '</button>'; }).join('');
    b.innerHTML = '<h6>Layout</h6><div class="thlay">' + lay + '</div><p class="note">Layouts move the tool strip and the inspector. Drag a panel by its small grip to put it anywhere!</p>'
      + '<h6>Themes</h6><div class="thgrid" id="thp"></div><h6>My themes</h6><div class="thgrid" id="thm2"></div>'
      + '<div class="the" id="the" hidden></div>'
      + '<h6>Panels</h6><div class="thbtns"><button class="tb" id="tharr" type="button">' + (root.hasAttribute('data-arrange') ? 'Hide grips' : 'Show grips on every panel') + '</button><button class="tb" id="thres" type="button">Put panels back</button></div>'
      + '<h6>Share</h6><div class="thbtns"><button class="tb" id="thexp" type="button">Export my themes</button><button class="tb" id="thimp" type="button">Import themes</button></div>';
    var gp = b.querySelector('#thp'); PRESETS.forEach(function (t) { gp.appendChild(card(t, false)); });
    var gm = b.querySelector('#thm2'); custom.forEach(function (t) { gm.appendChild(card(t, true)); }); var nb = document.createElement('button'); nb.type = 'button'; nb.className = 'thc thnew'; nb.id = 'thnew'; nb.textContent = '+ New theme'; gm.appendChild(nb);
    b.querySelectorAll('[data-l]').forEach(function (x) { x.onclick = function () { applyLayout(x.dataset.l); render(); }; });
    gp.onclick = gm.onclick = function (ev) {
      var c = ev.target.closest('.thc'); if (!c || c.id === 'thnew') return; var id = c.dataset.id, all = PRESETS.concat(custom), t = all.filter(function (x) { return x.id === id; })[0]; if (!t) return;
      if (ev.target.classList.contains('del')) { custom = custom.filter(function (x) { return x.id !== id; }); lsSet('pally_themes_custom', custom); if (st.theme.id === id) applyTheme(DEFAULT); render(); return; }
      applyTheme(t); render(); if (custom.indexOf(t) >= 0) openEditor(t); };
    nb.onclick = function () { openEditor(null); };
    b.querySelector('#tharr').onclick = function () { if (root.hasAttribute('data-arrange')) root.removeAttribute('data-arrange'); else root.setAttribute('data-arrange', ''); render(); };
    b.querySelector('#thres').onclick = function () { resetPanels(); };
    b.querySelector('#thexp').onclick = function () { var blob = new Blob([JSON.stringify({ pallyThemes: custom.length ? custom : [st.theme] }, null, 1)], { type: 'application/json' }), a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'pally-themes.json'; a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); }, 2000); };
    b.querySelector('#thimp').onclick = function () { var f = document.createElement('input'); f.type = 'file'; f.accept = '.json,application/json'; f.onchange = function () { var r = new FileReader(); r.onload = function () { try { var j = JSON.parse(r.result), list = j.pallyThemes || (j.bg ? [j] : []); list.forEach(function (t) { if (t && t.bg && t.acc) { t.id = 'c' + Math.random().toString(36).slice(2, 8); t.name = String(t.name || 'Imported').slice(0, 24); t.mode = t.mode === 'light' ? 'light' : 'dark'; custom.push(t); } }); lsSet('pally_themes_custom', custom); render(); } catch (e) { } }; r.readAsText(f.files[0]); }; f.click(); };
    if (editing) openEditor(editing, true);
  }
  function openEditor(t, keepDraft) {
    var box = win.querySelector('#the'); var isNew = !t || PRESETS.indexOf(t) >= 0 || custom.indexOf(t) < 0;
    var d = keepDraft ? editing : Object.assign({}, t || st.theme, { id: t && custom.indexOf(t) >= 0 ? t.id : 'c' + Math.random().toString(36).slice(2, 8), name: t && custom.indexOf(t) >= 0 ? t.name : 'My theme' });
    if (!keepDraft) backup = st.theme; editing = d; box.hidden = false;
    box.innerHTML = '<label class="row">Name<input type="text" id="en" maxlength="24" value="' + esc(d.name) + '"></label>'
      + '<label class="row">Mode<span class="seg" id="em"><button type="button" data-m="dark"' + (d.mode === 'dark' ? ' class="on"' : '') + '>Dark</button><button type="button" data-m="light"' + (d.mode === 'light' ? ' class="on"' : '') + '>Light</button></span></label>'
      + '<label class="row">Background<input class="swc" type="color" id="eb" value="' + d.bg + '"></label><label class="row">Accent<input class="swc" type="color" id="ea" value="' + d.acc + '"></label>'
      + '<label class="row">Roundness<input type="range" id="er" min="0" max="1.8" step=".1" value="' + (d.rk == null ? 1 : d.rk) + '"></label>'
      + '<label class="row">Font<select id="ef"><option value="inter">Inter</option><option value="system">System</option><option value="rounded">Rounded</option><option value="serif">Serif</option><option value="mono">Mono</option></select></label>'
      + '<div class="thbtns"><button class="tb pri" id="es" type="button">Save theme</button><button class="tb" id="ec" type="button">Cancel</button></div>';
    box.querySelector('#ef').value = d.font || 'inter';
    var go = function () { d.name = box.querySelector('#en').value.trim() || 'My theme'; d.bg = box.querySelector('#eb').value; d.acc = box.querySelector('#ea').value; d.rk = parseFloat(box.querySelector('#er').value); d.font = box.querySelector('#ef').value; applyTheme(d, true); };
    box.addEventListener('input', go); box.addEventListener('change', go);
    box.querySelector('#em').onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; d.mode = b.dataset.m; var dk = b.dataset.m === 'dark'; box.querySelector('#eb').value = d.bg = dk ? '#18181b' : '#f1f1f3'; box.querySelectorAll('#em button').forEach(function (x) { x.classList.toggle('on', x === b); }); applyTheme(d, true); box.querySelector('#eb').dispatchEvent(new Event('input', { bubbles: true })); };
    box.querySelector('#es').onclick = function () { go(); var i = custom.map(function (x) { return x.id; }).indexOf(d.id); if (i >= 0) custom[i] = d; else custom.push(d); lsSet('pally_themes_custom', custom); editing = null; applyTheme(d); render(); };
    box.querySelector('#ec').onclick = function () { editing = null; applyTheme(backup || DEFAULT); render(); };
    box.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
  }
  function open() {
    if (!win) {
      win = document.createElement('div'); win.className = 'thm'; win.innerHTML = '<div class="thh"><b>Themes and layout</b><button type="button" title="Close" aria-label="Close">×</button></div><div class="thb"></div>'; document.body.appendChild(win);
      win.querySelector('.thh button').onclick = close;
      var hd = win.querySelector('.thh'); hd.addEventListener('pointerdown', function (ev) { if (ev.target.closest('button')) return; var r = win.getBoundingClientRect(), sx = ev.clientX, sy = ev.clientY; hd.setPointerCapture(ev.pointerId); var mv = function (e) { win.style.left = clamp(r.left + e.clientX - sx, 0, innerWidth - 80) + 'px'; win.style.top = clamp(r.top + e.clientY - sy, 0, innerHeight - 40) + 'px'; win.style.right = 'auto'; }; var up = function () { hd.removeEventListener('pointermove', mv); hd.removeEventListener('pointerup', up); }; hd.addEventListener('pointermove', mv); hd.addEventListener('pointerup', up); });
    }
    win.hidden = false; render();
  }
  function close() { if (win) win.hidden = true; if (editing) { editing = null; applyTheme(backup || st.theme); } }
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && win && !win.hidden) close(); });

  function mount() {
    setupPanels(); var top = $('top');
    if (top && !$('themebtn')) { var b = document.createElement('button'); b.id = 'themebtn'; b.type = 'button'; b.className = 'btn'; b.title = 'Themes, layouts and movable panels'; b.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.8 1.8-1.6 0-1.5-1.3-1.7-1.3-3 0-1 .8-1.6 1.8-1.6H17a4 4 0 0 0 4-4C21 6.5 17 3 12 3z"/><circle cx="7.5" cy="11" r="1.1"/><circle cx="10.5" cy="7" r="1.1"/><circle cx="15" cy="7.5" r="1.1"/></svg>Themes'; var rs = $('resize'); top.insertBefore(b, rs || null); b.onclick = function () { win && !win.hidden ? close() : open(); }; }
  }
  var tries = 0; (function tick() { mount(); if (++tries < 12) setTimeout(tick, 500); })();
  document.addEventListener('DOMContentLoaded', mount);
  window.PallyThemes = { open: open, close: close, layouts: LAYOUTS, presets: PRESETS, apply: function (id) { var t = PRESETS.concat(custom).filter(function (x) { return x.id === id; })[0]; if (t) applyTheme(t); }, layout: applyLayout, arrange: function (on) { if (on) root.setAttribute('data-arrange', ''); else root.removeAttribute('data-arrange'); }, reset: resetPanels };
})();
