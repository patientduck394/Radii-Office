// Vida for phones: the tab bar, the sheets and the More menu (the layout itself is in mobile.css, switched on by html.vm)!
(function () {
  'use strict';
  var d = document.documentElement;
  function sync() { var land = innerHeight < 480 && innerWidth > innerHeight; d.classList.toggle('vm', d.hasAttribute('data-os-phone') || innerWidth <= 760 || land); d.classList.toggle('vl', d.classList.contains('vm') && land); }
  sync(); addEventListener('resize', sync); addEventListener('orientationchange', sync);
  function boot() {
    var app = document.getElementById('app'), V = window.Vida; if (!app || !V) return;
    var bar = document.createElement('nav'); bar.id = 'vmbar'; bar.setAttribute('aria-label', 'Vida tools');
    var more = document.createElement('div'); more.id = 'vmmore';
    var back = document.createElement('div'); back.id = 'vmback'; back.hidden = true;
    function ico(n) { return V.icon(n); }
    function item(id, icon, label) { var b = document.createElement('button'); b.type = 'button'; b.id = id; b.innerHTML = ico(icon) + '<span>' + label + '</span>'; return b; }
    var bLib = item('vmlib', 'gradient', 'Library'), bIns = item('vminsp', 'eye', 'Edit'), bSplit = item('vmsplit', 'split', 'Split'), bDup = item('vmdup', 'copy', 'Copy'), bDel = item('vmdel', 'trash', 'Delete'), bMore = item('vmmoreb', 'plus', 'More');
    [bLib, bIns, bSplit, bDup, bDel, bMore].forEach(function (b) { bar.appendChild(b); });
    app.appendChild(bar); app.appendChild(back); app.appendChild(more);
    var left = document.getElementById('left'), right = document.getElementById('right');
    function closeAll() { [left, right, more].forEach(function (x) { x.classList.remove('vmopen'); }); [bLib, bIns, bMore].forEach(function (b) { b.classList.remove('on'); }); back.hidden = true; }
    function open(el, btn) { var was = el.classList.contains('vmopen'); closeAll(); if (was) return; el.classList.add('vmopen'); btn.classList.add('on'); back.hidden = false; }
    bLib.onclick = function () { open(left, bLib); }; bIns.onclick = function () { open(right, bIns); }; bMore.onclick = function () { open(more, bMore); }; back.onclick = closeAll;
    function proxy(btn, id) { btn.onclick = function () { closeAll(); var t = document.getElementById(id); if (t) t.click(); }; }
    proxy(bSplit, 'split'); proxy(bDup, 'dup'); proxy(bDel, 'del');
    [['settings', 'size', 'Canvas'], ['hub', 'hub', 'Storage Hub'], ['open', 'open', 'Open'], ['save', 'save', 'Save'], ['loop', 'loop', 'Loop'], ['break', 'ball', 'Games']].forEach(function (x) {
      var b = item('vm-' + x[0], x[1], x[2]); b.onclick = function () { closeAll(); var t = document.getElementById(x[0]); if (t) t.click(); }; more.appendChild(b);
    });
    // after adding something from the Library the sheet gets out of the way so you can see it land
    left.addEventListener('click', function (e) { if (e.target.closest('.tile, .asset, .preset, [data-add]')) setTimeout(closeAll, 120); });
    // selecting a clip makes the Edit tab light up so you know there is something to edit
    setInterval(function () { var has = right.querySelector('.fr, .kfrow') != null; bIns.style.color = has ? '' : '#94a3b8'; }, 600);
    // double tap on the preview or Edit: nothing special; the keyboard no longer covers the sheet because the viewport is dvh-based
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeAll(); });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { setTimeout(boot, 0); }); else setTimeout(boot, 0);
})();
