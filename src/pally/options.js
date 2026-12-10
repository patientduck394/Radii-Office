/* Pally Options (Unlicense / CC0): the options bar under the title bar (Auto-select, Show Transform Controls, Snap, align and distribute, workspaces) and the units of the status line. */
(function () {
  'use strict';
  var P = window.Palette; if (!P) return;
  var $ = function (id) { return document.getElementById(id); };
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  function V(n) { var p = window.PHV_ALL && window.PHV_ALL[n]; return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (p || '') + '</svg>'; }
  function G(d) { return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><path d="' + d + '"/></svg>'; }
  var top = $('top'), bar = $('bar'); if (!top || !bar) return;
  var st = { auto: true, target: 'layer', tc: true, snap: true, ws: 'essentials' }; try { Object.assign(st, JSON.parse(localStorage.getItem('pally_opts') || '{}')); } catch (e) { }
  function save() { try { localStorage.setItem('pally_opts', JSON.stringify(st)); } catch (e) { } }
  var opts = el('div', 'opts'); opts.id = 'opts';
  function chk(id, label, on) { return '<label class="oc"><input type="checkbox" id="' + id + '"' + (on ? ' checked' : '') + '><span class="cbx2"></span>' + label + '</label>'; }
  var AL = [['l', 'M5 4v16M9 8h10M9 14h6', 'Align left'], ['c', 'M12 4v16M6 8h12M8 14h8', 'Align horizontal centers'], ['r', 'M19 4v16M5 8h10M9 14h6', 'Align right'], ['t', 'M4 5h16M8 9v10M14 9v6', 'Align top'], ['m', 'M4 12h16M8 6v12M14 8v8', 'Align vertical centers'], ['b', 'M4 19h16M8 5v10M14 9v6', 'Align bottom']];
  opts.innerHTML = '<span class="otool" id="otool">' + V('move') + '</span><i class="osep"></i>' + chk('oauto', 'Auto-Select', st.auto) + '<label class="osel"><select id="otarget"><option value="layer">Layer</option><option value="group">Group</option></select></label>' + chk('otc', 'Show Transform Controls', st.tc) + chk('osnap', 'Snap', st.snap) + '<button type="button" class="snapset" id="osnapset" title="Snap settings: edge lines, symmetric, parallel, grid and more" aria-label="Snap settings"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/></svg></button><i class="osep"></i><div class="oal">' + AL.map(function (a) { return '<button type="button" data-a="' + a[0] + '" title="' + a[2] + '">' + G(a[1]) + '</button>'; }).join('') + '</div><i class="osep"></i><div class="oal"><button type="button" data-d="x" title="Distribute horizontally">' + G('M4 5v14M20 5v14M12 8v8') + '</button><button type="button" data-d="y" title="Distribute vertically">' + G('M5 4h14M5 20h14M8 12h8') + '</button></div><span class="osp"></span><label class="osel ws"><select id="ows" title="Workspace"><option value="essentials">Essentials</option><option value="minimal">Minimal</option><option value="focus">Focus</option></select></label>';
  top.parentNode.insertBefore(opts, bar);
  function apply() {
    document.body.classList.toggle('noauto', !st.auto); document.body.classList.toggle('notc', !st.tc); window.PallyNoSnap = !st.snap;
    if (window.PallyPen && PallyPen.snap) { PallyPen.snap.objects = st.snap; PallyPen.snap.grid = st.snap; }
    document.body.classList.remove('ws-minimal', 'ws-focus'); if (st.ws !== 'essentials') document.body.classList.add('ws-' + st.ws);
    $('otarget').value = st.target; $('ows').value = st.ws; $('oauto').checked = st.auto; $('otc').checked = st.tc; $('osnap').checked = st.snap;
  }
  opts.querySelector('#oauto').onchange = function (e) { st.auto = e.target.checked; save(); apply(); };
  opts.querySelector('#otc').onchange = function (e) { st.tc = e.target.checked; save(); apply(); };
  opts.querySelector('#osnapset').onclick = function (e) { e.stopPropagation(); if (window.PallyPen && PallyPen.snapSettings) PallyPen.snapSettings(e.currentTarget); };
  opts.querySelector('#osnap').onchange = function (e) { st.snap = e.target.checked; save(); apply(); };
  opts.querySelector('#otarget').onchange = function (e) { st.target = e.target.value; save(); };
  opts.querySelector('#ows').onchange = function (e) { st.ws = e.target.value; save(); apply(); setTimeout(function () { P.fit && P.fit(); }, 380); };
  opts.querySelectorAll('[data-a]').forEach(function (b) { b.onclick = function () { if (window.PallyInspector) PallyInspector.align(b.dataset.a); }; });
  opts.querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { if (window.PallyTools && PallyTools.distribute) PallyTools.distribute(b.dataset.d); }; });
  // Auto-Select off: clicking another thing does not pick it (you can still drag what is picked); Target Group: picking one thing picks its whole group
  document.addEventListener('pointerdown', function (e) { var n = e.target.closest && e.target.closest('#els .el'); if (!n) return; if (!st.auto && P.sel().indexOf(n.dataset.id) < 0) { e.stopPropagation(); e.preventDefault(); return; } if (st.target === 'group') setTimeout(function () { var d = P.doc(), p = d.pages[d.cur], hit = p.els.filter(function (x) { return x.id === n.dataset.id; })[0]; if (hit && hit.g) P.select(p.els.filter(function (x) { return x.g === hit.g; }).map(function (x) { return x.id; })); }, 0); }, true);
  // the tool name at the left of the bar
  setInterval(function () { var t = window.PallyTools && document.querySelector('#rail [data-tool].on'); var o = $('otool'); if (o && t) { var k = t.dataset.tool; if (o.dataset.k !== k) { o.dataset.k = k; o.innerHTML = t.innerHTML; } } }, 250);
  // the status line: units
  var zi = document.querySelector('.zinfo'); var units = 'px'; try { units = localStorage.getItem('pally_units') || 'px'; } catch (e) { }
  var UN = { px: 1, in: 96, cm: 96 / 2.54, mm: 96 / 25.4, pt: 96 / 72 };
  if (zi) { var us = el('select', 'ounits'); us.title = 'Units'; us.innerHTML = Object.keys(UN).map(function (k) { return '<option' + (k === units ? ' selected' : '') + '>' + k + '</option>'; }).join(''); zi.parentNode.insertBefore(us, zi); us.onchange = function () { units = us.value; try { localStorage.setItem('pally_units', units); } catch (e) { } paint(); };
    var paint = function () { var d = P.doc(), p = d.pages[d.cur]; if (!p) return; var k = UN[units], f = function (v) { return units === 'px' ? Math.round(v) : (v / k).toFixed(units === 'in' ? 2 : 1); }; zi.textContent = p.wb ? 'Whiteboard · endless canvas' : f(p.w) + ' × ' + f(p.h) + ' ' + units + ' · RGB Color · 8 bit · ' + (p.sl ? 'Slide ' : 'Page ') + (d.cur + 1) + ' of ' + d.pages.length; }; setInterval(paint, 400); paint(); }
  apply();
})();
