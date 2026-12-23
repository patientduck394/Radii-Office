/* Pally Command search (Unlicense / CC0): press Ctrl K (or /) to find any tool or command by name. Arrow keys move, Enter runs, Esc closes. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro; if (!P || !X) return;
  var $ = function (id) { return document.getElementById(id); };
  function V(n) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function click(sel) { var b = document.querySelector(sel); if (b) b.click(); }
  function tool(t) { return function () { if (window.PallyTools) PallyTools.set(t); }; }
  function railBtn(title) { return function () { var b = document.querySelector('#rail button[title="' + title + '"]'); if (b) b.click(); }; }
  function key(k, o) { return function () { document.dispatchEvent(new KeyboardEvent('keydown', Object.assign({ key: k, bubbles: true }, o || {}))); }; }
  function cmds() {
    var c = [
      ['Select', 'move', 'V', tool('select')], ['Hand', 'hand', 'H', tool('hand')], ['Pen', 'spline', 'P', tool('pen')], ['Rectangle', 'square', 'R', tool('rect')], ['Ellipse', 'circle', 'O', tool('ellipse')], ['Line', 'minus', 'L', tool('line')], ['Text', 'type', 'T', tool('text')], ['Eyedropper', 'pipette', 'I', tool('eyedrop')], ['Image', 'image', 'U', function () { click('#file') || (document.getElementById('file') && document.getElementById('file').click()); }],
      ['Layer Style (effects)', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle(); }],
      ['Drop Shadow', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('drop'); }], ['Inner Shadow', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('inner'); }], ['Outer Glow', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('oglow'); }], ['Inner Glow', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('iglow'); }], ['Outline effect', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('outline'); }], ['Color Overlay', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('overlay'); }], ['Bevel and Emboss', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('bevel'); }], ['Gaussian Blur', 'sparkles', '', function () { if (window.PallyLayerStyle) PallyLayerStyle('blur'); }],
      ['Transform', 'maximize', '', railBtn('Transform')], ['Arrange', 'blocks', '', railBtn('Arrange')], ['Repeat', 'repeat', '', railBtn('Repeat')], ['Mask', 'crop', '', railBtn('Mask')], ['Adjust picture', 'contrast', '', railBtn('Adjust')], ['Blend modes', 'blend', '', railBtn('Blend')], ['Shape math', 'combine', '', railBtn('Shape math')], ['Erase fills', 'eraser', '', railBtn('Erase fills')], ['Clip (Ctrl+M)', 'crop', '', railBtn('Clip')],
      ['Auto layout', 'layout-grid', 'Ctrl Shift A', railBtn('Auto layout')], ['Components', 'component', 'Ctrl Alt K', railBtn('Components')], ['Color styles', 'palette', '', railBtn('Styles')], ['Grid and guides', 'ruler', '', railBtn('Grid')], ['Pen snaps', 'magnet', '', railBtn('Snaps')], ['Inspect (copy CSS)', 'code', '', railBtn('Inspect')], ['Send to Flowbin', 'share', '', railBtn('Flowbin')],
      ['Photo edit (light, color, curves)', 'camera', '', function () { var b = document.querySelector('#rail button[title="Photo"]'); if (b) b.click(); }], ['Text to path', 'spline', '', function () { if (window.PallyTextPath) PallyTextPath.convert(); }], ['Node editor (A)', 'contrast', '', function () { if (window.PallyTools) PallyTools.set('node'); }], ['New whiteboard', 'contrast', '', function () { if (Palette.newWhiteboard) Palette.newWhiteboard(); }], ['New slides', 'contrast', '', function () { if (Palette.newSlides) Palette.newSlides(); }], ['Present slides (F5)', 'contrast', '', function () { if (window.PallySlides) PallySlides.present(); }], ['Slide background', 'contrast', '', function () { if (window.PallySlides) PallySlides.background(); }], ['Add a slide', 'contrast', '', function () { if (window.PallySlides) PallySlides.add(); }], ['Change my name', 'contrast', '', function () { if (window.PallyLive) PallyLive.namePanel(document.getElementById('sharebtn') || document.body); }], ['Stop sharing this design', 'contrast', '', function () { if (window.PallyLive) { if (PallyLive.isShared()) PallyLive.stop(); else if (window.PallyPro && PallyPro.toast) PallyPro.toast('This design is not shared right now!'); } }], ['Download with no background (transparent PNG)', 'contrast', '', function () { Palette.download('pngt'); }], ['Inset / Outset path', 'contrast', '', function () { if (window.PallyOffset) PallyOffset.panel(document.getElementById('rail') || document.body); }], ['Keydown Insert (ask Lib)', 'contrast', '', function () { if (window.PallyChip) PallyChip.open(); }], ['Disassemble chip', 'contrast', '', function () { if (window.PallyChip) PallyChip.disassemble(); }], ['Snap settings', 'contrast', '', function () { var b = document.getElementById('osnapset'); if (b && window.PallyPen) PallyPen.snapSettings(b); }], ['Themes and layout', 'contrast', '', function () { if (window.PallyThemes) PallyThemes.open(); }], ['Show panel grips (move panels)', 'contrast', '', function () { if (window.PallyThemes) PallyThemes.arrange(true); }], ['Put panels back', 'contrast', '', function () { if (window.PallyThemes) PallyThemes.reset(); }], ['Hue/Saturation layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('huesat'); }], ['Brightness/Contrast layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('bc'); }], ['Black and White layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('bw'); }], ['Invert layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('invert'); }], ['Sepia layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('sepia'); }], ['Blur layer', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('blur'); }], ['Clear layer (stops adjustments above)', 'contrast', '', function () { if (window.PallyAdjustAdd) PallyAdjustAdd('clear'); }],
      ['Brush', 'paintbrush', 'B', tool('brush')], ['Eraser', 'eraser', 'E', tool('eraser')], ['Crop the page', 'frame', 'C', tool('crop')], ['Zoom', 'search', 'Z', tool('zoom')],
      ['Play animations (prototype)', 'play', '', function () { if (window.PallyProto) PallyProto.play(); }], ['Interactive website (.html)', 'download', '', function () { if (window.PallyProto) PallyProto.exportHtml(); }], ['Undo', 'undo', 'Ctrl Z', function () { P.undo(); }], ['Redo', 'redo', 'Ctrl Shift Z', function () { P.redo(); }], ['Share live', 'users', '', function () { click('#sharebtn'); }], ['Resize the page', 'expand', '', function () { click('#resize'); }], ['Open a design file', 'folder', '', function () { click('#open'); }],
      ['Download PNG', 'download', '', function () { P.download('png'); }], ['Download PNG 2x', 'download', '', function () { P.download('png2'); }], ['Download JPG', 'download', '', function () { P.download('jpg'); }], ['Download all pages as PDF', 'download', '', function () { P.download('pdf'); }], ['Save the design file', 'download', '', function () { P.download('json'); }],
      ['Fit the page', 'scan', '', function () { click('#fit'); }], ['Zoom in', 'plus', '', function () { click('#zin'); }], ['Zoom out', 'minus', '', function () { click('#zout'); }],
      ['Select all', 'copy', 'Ctrl A', key('a', { ctrlKey: true })], ['Duplicate', 'copy', 'Ctrl D', key('d', { ctrlKey: true })], ['Group', 'group', 'Ctrl G', key('g', { ctrlKey: true })], ['Ungroup', 'ungroup', 'Ctrl Shift G', key('g', { ctrlKey: true, shiftKey: true })], ['Delete', 'trash', 'Delete', key('Delete')],
      ['Add a page', 'plus', '', function () { click('#pages .addpg'); }], ['Go to Home', 'house', '', function () { click('#gohome'); }]
    ];
    return c;
  }
  function score(name, q) { name = name.toLowerCase(); if (!q) return 1; if (name === q) return 100; if (name.indexOf(q) === 0) return 80; if (name.split(/\s+/).some(function (w) { return w.indexOf(q) === 0; })) return 60; if (name.indexOf(q) >= 0) return 40; var i = 0; for (var k = 0; k < name.length && i < q.length; k++) if (name[k] === q[i]) i++; return i === q.length ? 10 : 0; }
  var open = false, back = null, sel = 0, shown = [];
  function close() { if (!back) return; var b = back; back = null; open = false; b.classList.remove('in'); b.classList.add('out'); setTimeout(function () { b.remove(); }, 180); document.removeEventListener('keydown', onKey, true); }
  function show() {
    if (open) return; open = true; back = document.createElement('div'); back.className = 'cmdk-back';
    back.innerHTML = '<div class="cmdk" role="dialog" aria-label="Command search"><div class="cmdk-in">' + V('search') + '<input type="text" placeholder="Search tools and commands" spellcheck="false" autocomplete="off"><button class="cmdk-x" type="button">esc</button></div><div class="cmdk-h"></div><div class="cmdk-l"></div><div class="cmdk-f">↑↓ to navigate · ↵ to run · esc to close</div></div>';
    document.body.appendChild(back); requestAnimationFrame(function () { back.classList.add('in'); });
    var inp = back.querySelector('input'); inp.focus(); render(''); inp.addEventListener('input', function () { sel = 0; render(inp.value.trim().toLowerCase()); });
    back.addEventListener('pointerdown', function (e) { if (e.target === back) close(); }); back.querySelector('.cmdk-x').onclick = close; document.addEventListener('keydown', onKey, true);
  }
  function render(q) {
    var all = cmds().map(function (c) { return { c: c, s: score(c[0], q) }; }).filter(function (x) { return x.s > 0; }).sort(function (a, b) { return b.s - a.s; }); shown = all.map(function (x) { return x.c; }).slice(0, 40);
    back.querySelector('.cmdk-h').textContent = q ? 'Search results' : 'Tools and commands';
    var l = back.querySelector('.cmdk-l'); l.innerHTML = shown.length ? shown.map(function (c, i) { return '<div class="cmdk-i' + (i === sel ? ' on' : '') + '" data-i="' + i + '" style="--i:' + Math.min(i, 12) + '">' + V(c[1]) + '<b>' + c[0] + '</b>' + (c[2] ? '<kbd>' + c[2] + '</kbd>' : '') + '</div>'; }).join('') : '<div class="cmdk-none">Nothing matches that</div>';
    l.querySelectorAll('.cmdk-i').forEach(function (r) { r.onmouseenter = function () { sel = +r.dataset.i; mark(); }; r.onclick = function () { run(+r.dataset.i); }; });
  }
  function mark() { back.querySelectorAll('.cmdk-i').forEach(function (r, i) { r.classList.toggle('on', i === sel); }); var on = back.querySelector('.cmdk-i.on'); if (on && on.scrollIntoView) on.scrollIntoView({ block: 'nearest' }); }
  function run(i) { var c = shown[i]; if (!c) return; close(); setTimeout(function () { try { c[3](); } catch (e) { } }, 120); }
  function onKey(e) {
    if (!open) return;
    if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); close(); }
    else if (e.key === 'ArrowDown') { e.preventDefault(); sel = Math.min(shown.length - 1, sel + 1); mark(); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); sel = Math.max(0, sel - 1); mark(); }
    else if (e.key === 'Enter') { e.preventDefault(); e.stopPropagation(); run(sel); }
  }
  document.addEventListener('keydown', function (e) {
    var t = e.target, typing = t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable);
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); open ? close() : show(); }
    else if (e.key === '/' && !typing && !e.ctrlKey && !e.metaKey && !open) { e.preventDefault(); show(); }
  });
  // a small search button in the top bar
  var top = $('top'), dl = $('resize');
  if (top && dl) { var b = document.createElement('button'); b.className = 'btn'; b.type = 'button'; b.title = 'Search tools and commands (Ctrl K)'; b.innerHTML = V('search') + '<span class="kk">Search</span><kbd class="kk2">Ctrl K</kbd>'; b.onclick = show; top.insertBefore(b, dl.previousElementSibling && dl.previousElementSibling.className === 'vr' ? dl.previousElementSibling : dl); }
  window.PallyCommand = { open: show };
})();
