/* The landing page: the app category tabs and the live Keydown typing demo. Uncopyright. */
(function () {
  'use strict';
  // ----- the tabs filter the apps -----
  var tabs = [].slice.call(document.querySelectorAll('.lp-tab')), apps = [].slice.call(document.querySelectorAll('.lp-app'));
  tabs.forEach(function (t) {
    t.addEventListener('click', function () {
      var cat = t.getAttribute('data-cat');
      tabs.forEach(function (x) { var on = x === t; x.classList.toggle('on', on); x.setAttribute('aria-pressed', String(on)); });
      apps.forEach(function (a, i) { var show = cat === 'all' || a.getAttribute('data-cat') === cat; a.hidden = !show; if (show) { a.style.animation = 'none'; void a.offsetWidth; a.style.animation = 'lpin .4s both'; a.style.animationDelay = (i % 8) * 30 + 'ms'; } });
    });
  });
  // ----- a few Keydown rules, drawn as someone types them -----
  var inEl = document.getElementById('lp-in'), outEl = document.getElementById('lp-out');
  if (!inEl || !outEl) return;
  var esc = function (s) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); };
  function render(t) {
    return esc(t).split('\n').map(function (line) {
      return line.replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>').replace(/\*([^*]+)\*/g, '<i>$1</i>').replace(/#Y#([^#]+)#/g, '<mark>$1</mark>').replace(/\+\+C&#39;&#39;([^+]+)\+\+|\+\+C''([^+]+)\+\+/g, function (m, a, b) { return '<span class="chip">' + (a || b) + '</span>'; });
    }).join('<br>');
  }
  var LINES = ["Plan: **ship the quiz** by *Friday*!", "#Y#Remember:# bring the ++C''slides++ and a **big** smile", "Todo: *review* the ++C''Phosphor++ chat and **celebrate**"];
  var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
  function show(t) { inEl.textContent = t; outEl.innerHTML = render(t); }
  if (reduce) { show(LINES.join('\n')); return; }
  var li = 0, ci = 0, dir = 1, wait = 0;
  function tick() {
    var line = LINES[li];
    if (wait > 0) { wait--; return; }
    ci += dir; show(line.slice(0, Math.max(0, ci)));
    if (dir === 1 && ci >= line.length) { dir = -1; wait = 30; }
    else if (dir === -1 && ci <= 0) { dir = 1; li = (li + 1) % LINES.length; wait = 6; }
    if (dir === -1) ci -= 1;
  }
  var timer = setInterval(tick, 55);
  document.addEventListener('visibilitychange', function () { if (document.hidden) { clearInterval(timer); timer = 0; } else if (!timer) timer = setInterval(tick, 55); });
})();
