/* Pally Slides: a slide strip, slide layouts, backgrounds for one or all slides, and a full screen Present mode. Unlicense. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  var $ = function (id) { return document.getElementById(id); }, work = $('work'); if (!work) return;
  var ICO = {
    play: '<path d="M7 5l12 7-12 7z" fill="currentColor"/>',
    bg: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 15l5-4 4 3 3-2 6 4"/>',
    add: '<rect x="3" y="5" width="18" height="14" rx="2.5"/><path d="M12 9v6M9 12h6"/>'
  };
  var bar = document.createElement('div'); bar.className = 'slbar';
  var mk = function (ic, label, id) { return '<button type="button" id="' + id + '" title="' + label + '"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' + ICO[ic] + '</svg><span>' + label + '</span></button>'; };
  bar.innerHTML = mk('play', 'Present', 'slpres') + '<i></i>' + mk('bg', 'Background', 'slbg') + mk('add', 'Add slide', 'sladd') + '<em id="slcount"></em>';
  work.appendChild(bar);

  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  function lumOf(bg) { var c = bg && bg.t === 'grad' ? bg.c1 : bg && bg.c; c = (c || '#ffffff').replace('#', ''); if (c.length === 3) c = c.replace(/./g, '$&$&'); var n = parseInt(c, 16) || 0; return (0.2126 * (n >> 16 & 255) + 0.7152 * (n >> 8 & 255) + 0.0722 * (n & 255)) / 255; }
  function cur() { var d = P.doc(); return d.pages[d.cur]; }

  /* ---------- backgrounds ---------- */
  var SOLID = ['#ffffff', '#f6f1e7', '#e8eefc', '#fde68a', '#bbf7d0', '#fbcfe8', '#ff8a1f', '#14161f', '#1b1030', '#0b1b24'];
  var GRAD = [{ t: 'grad', a: 160, c1: '#00d4ff', c2: '#1d4ed8' }, { t: 'grad', a: 135, c1: '#ff8a1f', c2: '#ec4899' }, { t: 'grad', a: 180, c1: '#2a1b5c', c2: '#7c5cff' }, { t: 'grad', a: 160, c1: '#10b981', c2: '#064e3b' }, { t: 'grad', a: 120, c1: '#fef3c7', c2: '#fdba74' }, { t: 'grad', a: 200, c1: '#0f172a', c2: '#334155' }, { t: 'grad', kind: 'radial', rr: 1, c1: '#ffffff', c2: '#a5b4fc', p0: [0.5, 0.5], p1: [1.05, 0.5] }, { t: 'grad', kind: 'radial', rr: 1, c1: '#fb923c', c2: '#7c2d12', p0: [0.3, 0.3], p1: [1.1, 0.3] }, { t: 'grad', kind: 'radial', rr: 1, c1: '#38bdf8', c2: '#0b1b24', p0: [0.5, 0.45], p1: [1.0, 0.45] }];
  function gradCss(g) { return PL.cssGrad(g, 100, 100); }
  var INK = ['#14161f', '#ffffff'], DIM = ['#6b7280', '#c4c4ca'];
  function applyBg(bg, all) {
    var d = P.doc(), list = all ? d.pages : [d.pages[d.cur]], dark = lumOf(bg) < .5;
    list.forEach(function (p) { p.bg = clone(bg); p.els.forEach(function (e) { if (e.type !== 'text') return; var c = (e.color || '').toLowerCase(); if (INK.indexOf(c) >= 0) e.color = dark ? '#ffffff' : '#14161f'; else if (DIM.indexOf(c) >= 0) e.color = dark ? '#c4c4ca' : '#6b7280'; }); }); P.drawPage(); P.commit(); if (P.redrawQuiet) P.redrawQuiet(); }
  var scopeAll = false;
  function bgPanel(a) {
    var p = cur(), now = p.bg && p.bg.t === 'solid' ? p.bg.c : '#ffffff';
    X.open(a, '<h5>Slide background</h5><div class="pro-seg slscope"><button type="button" data-s="one" class="' + (scopeAll ? '' : 'on') + '">This slide</button><button type="button" data-s="all" class="' + (scopeAll ? 'on' : '') + '">All slides</button></div>'
      + '<div class="slsw">' + SOLID.map(function (c, i) { return '<button type="button" data-i="s' + i + '" style="background:' + c + '" title="' + c + '"></button>'; }).join('') + GRAD.map(function (g, i) { return '<button type="button" data-i="g' + i + '" style="background:' + gradCss(g) + '"></button>'; }).join('') + '</div>'
      + '<label class="slcust">Your own color<input type="color" id="slc" value="' + now + '"></label><p class="pro-none">Pick This slide or All slides first, then a color!</p>',
      function (pop) {
        pop.querySelectorAll('.slscope button').forEach(function (b) { b.onclick = function () { scopeAll = b.dataset.s === 'all'; pop.querySelectorAll('.slscope button').forEach(function (x) { x.classList.toggle('on', x === b); }); }; });
        pop.querySelectorAll('.slsw button').forEach(function (b) { b.onclick = function () { var k = b.dataset.i; applyBg(k[0] === 's' ? { t: 'solid', c: SOLID[+k.slice(1)] } : GRAD[+k.slice(1)], scopeAll); }; });
        var c = pop.querySelector('#slc'); c.addEventListener('input', function () { applyBg({ t: 'solid', c: c.value }, scopeAll); });
      });
  }

  /* ---------- slide layouts ---------- */
  function addSlide(kind) {
    var d = P.doc(), c = cur(), np = PL.page(c.w, c.h, clone(c.bg)); np.sl = true;
    var dark = lumOf(c.bg) < .5, ink = dark ? '#ffffff' : '#14161f', dim = dark ? '#c4c4ca' : '#6b7280', T = PL.T.text, W = c.w, H = c.h;
    var t = function (text, x, y, w, size, o, lines) { var e = T(text, x, y, w, size, o); e.h = size * (e.lh || 1.2) * (lines || 1) + 10; return e; };
    if (kind === 'title') np.els = [t('Click to add a title', W * .083, H * .35, W * .834, 128, { bold: true, align: 'center', color: ink }), t('Add a subtitle', W * .083, H * .56, W * .834, 56, { align: 'center', color: dim })];
    else if (kind === 'content') np.els = [t('Slide title', W * .0625, H * .08, W * .875, 84, { bold: true, color: ink }), t('Click to add text\n• A first point\n• A second point\n• A third point', W * .0625, H * .26, W * .875, 52, { color: ink, lh: 1.55 }, 4)];
    else if (kind === 'two') np.els = [t('Slide title', W * .0625, H * .08, W * .875, 84, { bold: true, color: ink }), t('Left side\n• A point\n• Another point', W * .0625, H * .26, W * .42, 46, { color: ink, lh: 1.55 }, 3), t('Right side\n• A point\n• Another point', W * .52, H * .26, W * .42, 46, { color: ink, lh: 1.55 }, 3)];
    else if (kind === 'section') np.els = [t('Section title', W * .083, H * .38, W * .75, 150, { bold: true, color: ink }), t('A short line about it', W * .083, H * .62, W * .75, 52, { color: dim })];
    d.pages.splice(d.cur + 1, 0, np); d.cur++; P.render(); P.commit(); P.fit();
  }
  var LAY = [['title', 'Title slide'], ['content', 'Title and text'], ['two', 'Two columns'], ['section', 'Section'], ['blank', 'Blank']];
  function addPanel(a) {
    X.open(a, '<h5>Add a slide</h5><div class="pro-list">' + LAY.map(function (l) { return '<button type="button" data-l="' + l[0] + '"><i></i>' + l[1] + '</button>'; }).join('') + '</div>', function (pop) { pop.querySelectorAll('[data-l]').forEach(function (b) { b.onclick = function () { addSlide(b.dataset.l); }; }); });
  }

  /* ---------- present ---------- */
  var ov = null, idx = 0, cache = {};
  function showSlide(i) {
    var d = P.doc(); idx = Math.max(0, Math.min(d.pages.length - 1, i)); var p = d.pages[idx], cv = ov.querySelector('canvas'), k = Math.min(innerWidth / p.w, innerHeight / p.h), dpr = Math.min(2, window.devicePixelRatio || 1);
    cv.style.width = Math.round(p.w * k) + 'px'; cv.style.height = Math.round(p.h * k) + 'px'; ov.querySelector('.plc').textContent = (idx + 1) + ' / ' + d.pages.length;
    var key = idx + ':' + Math.round(k * dpr * 100) + ':' + p.id;
    var draw = function (img) { cv.width = img.width; cv.height = img.height; cv.getContext('2d').drawImage(img, 0, 0); cv.classList.remove('in'); void cv.offsetWidth; cv.classList.add('in'); };
    if (cache[key]) draw(cache[key]); else PL.renderPage(p, k * dpr, function (id) { return P.IMG()[id]; }).then(function (img) { cache[key] = img; if (ov && idx === i) draw(img); });
  }
  function onKey(e) {
    if (!ov) return; var k = e.key; e.preventDefault(); e.stopImmediatePropagation();
    if (k === 'Escape') stop(); else if (k === 'ArrowRight' || k === 'ArrowDown' || k === ' ' || k === 'PageDown' || k === 'Enter') { if (idx >= P.doc().pages.length - 1) stop(); else showSlide(idx + 1); } else if (k === 'ArrowLeft' || k === 'ArrowUp' || k === 'PageUp' || k === 'Backspace') showSlide(idx - 1); else if (k === 'Home') showSlide(0); else if (k === 'End') showSlide(P.doc().pages.length - 1);
  }
  function start(from) {
    if (ov) return; var d = P.doc(); cache = {}; ov = document.createElement('div'); ov.className = 'present'; ov.innerHTML = '<canvas></canvas><div class="plc"></div><button type="button" class="plx" title="Leave (Esc)">×</button>'; document.body.appendChild(ov);
    ov.addEventListener('click', function (e) { if (e.target.closest('.plx')) { stop(); return; } if (e.clientX < innerWidth / 3) showSlide(idx - 1); else if (idx >= d.pages.length - 1) stop(); else showSlide(idx + 1); });
    window.addEventListener('keydown', onKey, true); window.addEventListener('resize', onResize);
    try { if (ov.requestFullscreen) ov.requestFullscreen().catch(function () { }); } catch (e) { } document.addEventListener('fullscreenchange', onFs);
    showSlide(from == null ? d.cur : from);
  }
  function onResize() { if (ov) showSlide(idx); } function onFs() { if (ov && !document.fullscreenElement) stop(); }
  function stop() { if (!ov) return; window.removeEventListener('keydown', onKey, true); window.removeEventListener('resize', onResize); document.removeEventListener('fullscreenchange', onFs); try { if (document.fullscreenElement) document.exitFullscreen(); } catch (e) { } ov.remove(); ov = null; }

  $('slpres').onclick = function () { start(); }; $('slbg').onclick = function (e) { bgPanel(e.currentTarget); }; $('sladd').onclick = function (e) { addPanel(e.currentTarget); };
  setInterval(function () { var d = P.doc(), p = d.pages[d.cur], c = $('slcount'); if (c) c.textContent = p && p.sl ? 'Slide ' + (d.cur + 1) + ' of ' + d.pages.length : ''; }, 400);
  document.addEventListener('keydown', function (e) { if (e.key === 'F5' && document.body.classList.contains('sl')) { e.preventDefault(); start(); } });
  window.PallySlides = { present: start, addSlide: addSlide, background: function () { bgPanel($('slbg')); }, add: function () { addPanel($('sladd')); } };
})();
