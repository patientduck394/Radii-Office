/* Shared motion helpers for Vida and Pally (Unlicense): click ripples, and a stagger for lists that change on purpose (a new tab, a new tool). */
(function () {
  'use strict';
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  var RIP = '.btn, .ib, .tabs button, #rail button, .hrail button, .hp, .tile, .addpg';
  document.addEventListener('pointerdown', function (e) {
    var t = e.target.closest && e.target.closest(RIP); if (!t || t.disabled) return;
    var r = t.getBoundingClientRect(), s = document.createElement('span'); s.className = 'mo-ripple'; s.style.left = (e.clientX - r.left) + 'px'; s.style.top = (e.clientY - r.top) + 'px';
    t.classList.add('mo-rip'); t.appendChild(s); setTimeout(function () { s.remove(); }, 700);
  }, true);
  // watch the lists that should rise in when their content is swapped for something different (not when it is only refreshed)
  var seen = new WeakMap();
  function sig(el) { var h = el.querySelectorAll('.h, h3, h4, h2'); var out = ''; for (var i = 0; i < h.length && i < 4; i++) out += h[i].textContent + '|'; return out; }
  function stagger(el) { var kids = el.children, n = 0; for (var i = 0; i < kids.length && n < 16; i++) { var k = kids[i]; if (k.classList.contains('hide')) continue; k.style.setProperty('--i', n++); k.classList.remove('mo-in'); void k.offsetWidth; k.classList.add('mo-in'); } }
  window.MoStagger = stagger;
  // the tab that just became active pops, even when the whole row is rebuilt
  window.MoWatchOn = function (el) {
    if (!el) return; var last = '';
    new MutationObserver(function () { var on = el.querySelector('.on'); var t = on ? on.textContent : ''; if (t && t !== last) { last = t; on.classList.remove('mo-pop'); void on.offsetWidth; on.classList.add('mo-pop'); } }).observe(el, { childList: true, subtree: true, attributes: true, attributeFilter: ['class'] });
  };
  window.MoWatch = function (el) {
    if (!el) return; var timer = 0;
    new MutationObserver(function () { clearTimeout(timer); timer = setTimeout(function () { var s = sig(el); if (seen.get(el) !== s) { seen.set(el, s); stagger(el); } }, 30); }).observe(el, { childList: true });
  };
})();
