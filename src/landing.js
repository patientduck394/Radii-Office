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
  // the real Keydown engine draws the right side (loaded when the page is idle, because it is big); until it arrives, a tiny stand-in draws the basics
  var kd = null, cur = '';
  function loadKd() { if (kd !== null) return; kd = false; var sc = document.createElement('script'); sc.src = '/Keydown.js'; sc.async = true; sc.onload = function () { kd = !!(window.Keydown && window.Keydown.render); if (kd) show(cur); }; document.head.appendChild(sc); }
  if ('requestIdleCallback' in window) requestIdleCallback(loadKd, { timeout: 2500 }); else setTimeout(loadKd, 1200);
  // the real Keydown output lives in a shadow root with Keydown's own stylesheet, so its styles cannot leak into the page (and the page cannot change them)
  var sh = null, shBox = null;
  function shadow() {
    if (sh) return shBox; try { sh = outEl.attachShadow({ mode: 'open' }); } catch (e) { sh = false; return null; }
    sh.innerHTML = '<link rel="stylesheet" href="/opendb/dark/keydown.css"><link rel="stylesheet" href="/opendb/dark/annotate-hl.css"><style>:host{display:block}.lp-kdo{font:inherit;line-height:1.9;word-break:break-word}.lp-kdo em{color:inherit}</style><div class="lp-kdo"></div>'; shBox = sh.querySelector('.lp-kdo'); return shBox;
  }
  function real(t) { try { return String(window.Keydown.render(t)); } catch (e) { return null; } }
  function render(t) {
    return esc(t).split('\n').map(function (line) {
      return line.replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>').replace(/\*([^*]+)\*/g, '<i>$1</i>').replace(/#Y#([^#]+)#/g, '<mark>$1</mark>').replace(/\+\+C&#39;&#39;([^+]+)\+\+|\+\+C''([^+]+)\+\+/g, function (m, a, b) { return '<span class="chip">' + (a || b) + '</span>'; });
    }).join('<br>');
  }
  var LINES = ["Plan: **ship the quiz** by *Friday*!", "#Y#Remember:# bring the ++C''slides++ and a **big** smile", "Todo: *review* the ++C''Phosphor++ chat and **celebrate**", "#C#this is a bubble chip#", "#C#this is a highlight##", "#@C@this is an aqua chip@"];
  var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
  function show(t) { cur = t; inEl.textContent = t; var box = kd ? shadow() : null, r = box ? real(t) : null; if (box && r != null) { box.innerHTML = r; return; } outEl.innerHTML = render(t); }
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
