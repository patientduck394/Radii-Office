/* Pally Animations (Unlicense / CC0): Figma-style interactions between pages. Every page is a state; a layer can say "on click / while hovering / after a delay / on a key,
   go to that page" and the layers that exist on both pages tween (Smart animate: position, size, turning, see-through, and a cross-fade when they look different).
   Play shows it in a full screen window, and "Interactive website (.html)" saves one single file that runs anywhere (hover, click, keys, links, easing, reduced motion).
   Data model: e.ix / page.ix = [ { on: 'click'|'hover'|'delay'|'key', ms, key, go: pageId|'next'|'prev'|'back'|'url', url, anim, dur, ease, delay } ]. */
(function () {
  'use strict';
  var P = window.Palette, PL = window.PL, X = window.PallyPro; if (!P || !PL) return;
  var $ = function (id) { return document.getElementById(id); };
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function toast(m) { if (X && X.toast) X.toast(m); }

  var ON = [['click', 'On click'], ['hover', 'While hovering'], ['delay', 'After a delay'], ['key', 'On a key press']];
  var ON_PAGE = [['click', 'On click anywhere'], ['delay', 'After a delay'], ['key', 'On a key press']];
  var ANIMS = [['smart', 'Smart animate'], ['dissolve', 'Dissolve'], ['instant', 'Instant'], ['pushl', 'Push left'], ['pushr', 'Push right'], ['pushu', 'Push up'], ['pushd', 'Push down'], ['slidel', 'Slide in from right'], ['slider', 'Slide in from left'], ['slideu', 'Slide in from bottom'], ['slided', 'Slide in from top']];
  var EASES = [['ease-out', 'Ease out'], ['ease-in', 'Ease in'], ['ease-in-out', 'Ease in and out'], ['ease', 'Ease'], ['linear', 'Linear'], ['back', 'Back (overshoots)'], ['bounce', 'Bounce'], ['elastic', 'Elastic'], ['spring', 'Spring']];

  /* ==================================================================================================================================================
     THE PLAYER. It is also copied word for word into the saved website, so it must not use anything from outside itself.
     D = { pages: [ { id, w, h, bc, bgi, ix, els: [ { k, x, y, w, h, rot, op, i, pd, tx, ix } ] } ], imgs: [ data URLs ], start } */
  function protoPlayer(D, root, opt) {
    opt = opt || {};
    var doc0 = root.ownerDocument || document, win = doc0.defaultView || window;
    var pages = D.pages, byId = {}, cur = -1, busy = false, queued = null, hist = [], timers = [], keyList = [], hov = null, raf = 0, dead = false, ptr = null;
    var reduce = !!(win.matchMedia && win.matchMedia('(prefers-reduced-motion: reduce)').matches);
    pages.forEach(function (p, i) { byId[p.id] = i; });
    var css = '.pp-view{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden;background:' + (opt.back || '#111') + ';-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}' +
      '.pp-stage{position:absolute;left:0;top:0;transform-origin:0 0;overflow:hidden}' +
      '.pp-bg,.pp-layer{position:absolute;left:0;top:0;width:100%;height:100%}' +
      '.pp-el{position:absolute;transform-origin:50% 50%;pointer-events:none}.pp-el.pp-hit{pointer-events:auto;cursor:pointer}' +
      '.pp-el img{position:absolute;display:block;pointer-events:none;max-width:none;-webkit-user-drag:none}';
    var st = doc0.createElement('style'); st.textContent = css; root.appendChild(st);
    var view = doc0.createElement('div'); view.className = 'pp-view'; var stage = doc0.createElement('div'); stage.className = 'pp-stage'; view.appendChild(stage); root.appendChild(view);

    /* easing */
    function bez(a, b, c, d) {
      return function (x) {
        if (x <= 0) return 0; if (x >= 1) return 1; var lo = 0, hi = 1, t = x;
        for (var n = 0; n < 24; n++) { var cx = 3 * a * t * (1 - t) * (1 - t) + 3 * c * t * t * (1 - t) + t * t * t; if (Math.abs(cx - x) < 1e-5) break; if (cx < x) lo = t; else hi = t; t = (lo + hi) / 2; }
        return 3 * b * t * (1 - t) * (1 - t) + 3 * d * t * t * (1 - t) + t * t * t;
      };
    }
    var EASE = {
      linear: function (t) { return t; }, ease: bez(0.25, 0.1, 0.25, 1), 'ease-in': bez(0.42, 0, 1, 1), 'ease-out': bez(0, 0, 0.58, 1), 'ease-in-out': bez(0.42, 0, 0.58, 1),
      back: function (t) { var s = 1.70158; t -= 1; return t * t * ((s + 1) * t + s) + 1; },
      bounce: function (t) { var n = 7.5625, d = 2.75; if (t < 1 / d) return n * t * t; if (t < 2 / d) { t -= 1.5 / d; return n * t * t + 0.75; } if (t < 2.5 / d) { t -= 2.25 / d; return n * t * t + 0.9375; } t -= 2.625 / d; return n * t * t + 0.984375; },
      elastic: function (t) { return t === 0 || t === 1 ? t : Math.pow(2, -10 * t) * Math.sin((t * 10 - 0.75) * (2 * Math.PI / 3)) + 1; },
      spring: function (t) { return t >= 1 ? 1 : 1 - Math.exp(-6.5 * t) * Math.cos(11 * t); }
    };
    var clamp = function (v) { return v < 0 ? 0 : v > 1 ? 1 : v; }, lerp = function (a, b, t) { return a + (b - a) * t; };

    function bgStyle(p) { return p.bgi >= 0 && p.bgi != null ? 'url("' + D.imgs[p.bgi] + '") 0 0/100% 100% no-repeat' : (p.bc || '#fff'); }
    function bgDiv(p) { var d = doc0.createElement('div'); d.className = 'pp-bg'; d.style.background = bgStyle(p); return d; }
    function pic(src, el) {
      var im = doc0.createElement('img'), w = Math.max(1, el.w), h = Math.max(1, el.h), pd = el.pd || 0; im.src = src; im.alt = ''; im.draggable = false;
      im.style.left = (-pd / w * 100) + '%'; im.style.top = (-pd / h * 100) + '%'; im.style.width = ((w + 2 * pd) / w * 100) + '%'; im.style.height = ((h + 2 * pd) / h * 100) + '%'; return im;
    }
    function setBox(d, b) {
      d.style.left = b.x + 'px'; d.style.top = b.y + 'px'; d.style.width = Math.max(1, b.w) + 'px'; d.style.height = Math.max(1, b.h) + 'px';
      d.style.transform = b.rot ? 'rotate(' + b.rot + 'deg)' : ''; d.style.opacity = clamp(b.op);
    }
    function elNode(el) { var d = doc0.createElement('div'); d.className = 'pp-el'; d.appendChild(pic(D.imgs[el.i], el)); setBox(d, el); return d; }
    function fit() {
      var p = pages[cur < 0 ? 0 : cur], vw = root.clientWidth || win.innerWidth, vh = root.clientHeight || win.innerHeight, k = Math.min(vw / p.w, vh / p.h);
      stage.style.width = p.w + 'px'; stage.style.height = p.h + 'px'; stage.style.transform = 'scale(' + k + ')';
      stage.style.left = Math.round((vw - p.w * k) / 2) + 'px'; stage.style.top = Math.round((vh - p.h * k) / 2) + 'px'; stage.dataset.k = k;
    }
    function clearTimers() { timers.forEach(clearTimeout); timers = []; }

    /* the live page: layers you can click, hover, wait on */
    function show(i) {
      clearTimers(); keyList = []; cur = i; var p = pages[i]; stage.innerHTML = ''; stage.appendChild(bgDiv(p)); fit();
      p.els.forEach(function (el) {
        var d = elNode(el), hit = false;
        (el.ix || []).forEach(function (x) {
          if (x.on === 'click') { hit = true; d.addEventListener('click', function (ev) { ev.stopPropagation(); fire(x, null); }); }
          else if (x.on === 'hover') { hit = true; d.addEventListener('mouseenter', function () { if (!hov) fire(x, { hover: el.k }); }); d.addEventListener('click', function (ev) { if (!hov) { ev.stopPropagation(); fire(x, { hover: el.k }); } }); }
          else if (x.on === 'delay') timers.push(setTimeout(function () { fire(x, null); }, x.ms >= 0 ? x.ms : 1000));
          else if (x.on === 'key') keyList.push(x);
        });
        if (hit) d.className += ' pp-hit'; stage.appendChild(d);
      });
      (p.ix || []).forEach(function (x) {
        if (x.on === 'delay') timers.push(setTimeout(function () { fire(x, null); }, x.ms >= 0 ? x.ms : 1000));
        else if (x.on === 'key') keyList.push(x);
      });
      stage.onclick = function () { (p.ix || []).forEach(function (x) { if (x.on === 'click') fire(x, null); }); };
    }

    function fire(x, extra) {
      if (dead) return; if (busy) { queued = { x: x, extra: extra }; return; }
      if (!(extra && extra.hover != null)) hov = null;
      var g = x.go, to = -1, back = false;
      if (g === 'url') { var u = String(x.url || ''); if (/^(https?:|mailto:|tel:|\/|#|\.)/i.test(u)) win.open(u, '_blank', 'noopener'); return; }
      if (g === 'next') to = cur + 1; else if (g === 'prev') to = cur - 1; else if (g === 'back') { to = hist.length ? hist.pop() : -1; back = true; } else if (g in byId) to = byId[g];
      if (to < 0 || to >= pages.length || to === cur) return;
      if (!back) hist.push(cur);
      var from = cur; busy = true; clearTimers();
      go(from, to, x, function () {
        busy = false;
        if (extra && extra.hover != null) hov = { k: extra.hover, from: from, x: x };
        if (queued) { var q = queued; queued = null; fire(q.x, q.extra); }
      });
    }

    /* the transition */
    var OPP = { pushl: 'pushr', pushr: 'pushl', pushu: 'pushd', pushd: 'pushu', slidel: 'slider', slider: 'slidel', slideu: 'slided', slided: 'slideu' };
    function runTween(dur, ease, frame, end) {
      var t0 = null; cancelAnimationFrame(raf);
      (function f(now) {
        if (dead) return; if (t0 === null) t0 = now; var r = dur <= 0 ? 1 : Math.min(1, (now - t0) / dur);
        frame(ease(r), r); if (r < 1) raf = requestAnimationFrame(f); else end();
      })(performance.now());
    }
    function go(a, b, x, done) {
      var A = pages[a], B = pages[b], anim = reduce ? 'instant' : (x.anim || 'smart'), dur = Math.max(0, x.dur >= 0 ? +x.dur : 300), ease = EASE[x.ease] || EASE['ease-out'], wait = Math.max(0, +x.delay || 0);
      var finish = function () { show(b); done(); };
      if (anim === 'instant' || dur === 0) { setTimeout(finish, wait); return; }
      var begin = function () {
        var keys = {}; stage.innerHTML = ''; stage.onclick = null;
        pages[b] && (function () { cur = b; fit(); cur = a; })();
        if (anim === 'smart') {
          var bgA = bgDiv(A), bgB = bgDiv(B); bgB.style.opacity = 0; stage.appendChild(bgA); stage.appendChild(bgB);
          var ma = {}; A.els.forEach(function (e) { ma[e.k] = e; }); var items = [], mb = {};
          B.els.forEach(function (eb, j) {
            mb[eb.k] = 1; var ea = ma[eb.k], d = doc0.createElement('div'); d.className = 'pp-el'; d.style.zIndex = 10000 + j;
            if (ea) {
              var ia = pic(D.imgs[ea.i], ea), ib = null; d.appendChild(ia); if (ea.i !== eb.i) { ib = pic(D.imgs[eb.i], eb); ib.style.opacity = 0; d.appendChild(ib); }
              items.push({ d: d, a: ea, b: eb, ia: ib ? ia : null, ib: ib, tx: ea.tx || eb.tx });
            } else { d.appendChild(pic(D.imgs[eb.i], eb)); items.push({ d: d, a: { x: eb.x, y: eb.y, w: eb.w, h: eb.h, rot: eb.rot, op: 0 }, b: eb }); }
            stage.appendChild(d);
          });
          A.els.forEach(function (ea, j) {
            if (mb[ea.k]) return; var d = doc0.createElement('div'); d.className = 'pp-el'; d.style.zIndex = j; d.appendChild(pic(D.imgs[ea.i], ea));
            items.push({ d: d, a: ea, b: { x: ea.x, y: ea.y, w: ea.w, h: ea.h, rot: ea.rot, op: 0 } }); stage.appendChild(d);
          });
          var frame = function (t) {
            bgB.style.opacity = clamp(t);
            items.forEach(function (it) {
              var s = it.a, e = it.b; setBox(it.d, { x: lerp(s.x, e.x, t), y: lerp(s.y, e.y, t), w: lerp(s.w, e.w, t), h: lerp(s.h, e.h, t), rot: lerp(s.rot || 0, e.rot || 0, t), op: lerp(s.op, e.op, t) });
              if (it.ib) { if (it.tx) { it.ia.style.opacity = clamp(1 - t); it.ib.style.opacity = clamp(t); } else { it.ia.style.opacity = t < 0.6 ? 1 : clamp(1 - (t - 0.6) / 0.4); it.ib.style.opacity = clamp(t); } }
            });
          };
          frame(0); runTween(dur, ease, frame, finish); return;
        }
        /* the other animations move or fade two whole pages */
        function layer(p) { var l = doc0.createElement('div'); l.className = 'pp-layer'; l.appendChild(bgDiv(p)); p.els.forEach(function (el) { l.appendChild(elNode(el)); }); return l; }
        var La = layer(A), Lb = layer(B); stage.appendChild(La); stage.appendChild(Lb);
        var W = B.w, H = B.h, dir = { l: [-1, 0], r: [1, 0], u: [0, -1], d: [0, 1] }, kind = anim.slice(0, 4) === 'push' ? 'push' : anim.slice(0, 5) === 'slide' ? 'slide' : 'dissolve';
        var v = dir[anim.charAt(anim.length - 1)] || [0, 0];
        if (kind === 'slide') v = [-v[0], -v[1]];   // "slide in from right" means the page moves left while it arrives
        var f2 = function (t) {
          if (kind === 'dissolve') { Lb.style.opacity = clamp(t); return; }
          var sx = v[0] * W, sy = v[1] * H;
          if (kind === 'push') { La.style.transform = 'translate(' + (sx * t) + 'px,' + (sy * t) + 'px)'; Lb.style.transform = 'translate(' + (-sx * (1 - t)) + 'px,' + (-sy * (1 - t)) + 'px)'; }
          else { Lb.style.transform = 'translate(' + (-sx * (1 - t)) + 'px,' + (-sy * (1 - t)) + 'px)'; }
        };
        if (kind === 'dissolve') Lb.style.opacity = 0; f2(0); runTween(dur, ease, f2, finish);
      };
      if (wait) setTimeout(begin, wait); else begin();
    }

    /* hover: when the pointer leaves the layer (on the page it left, or the one it went to), return */
    function hoverCheck() {
      if (!hov || busy || !ptr) return; var k = +stage.dataset.k || 1, r = stage.getBoundingClientRect(), px = (ptr.x - r.left) / k, py = (ptr.y - r.top) / k, inside = false;
      [pages[cur], pages[hov.from]].forEach(function (p) { p.els.forEach(function (e) { if (e.k === hov.k && px >= e.x && px <= e.x + e.w && py >= e.y && py <= e.y + e.h) inside = true; }); });
      if (inside) return; var h = hov; hov = null; var x = {}; for (var q in h.x) x[q] = h.x[q]; x.go = 'back'; x.anim = OPP[x.anim] || x.anim; fire(x, null);
    }
    view.addEventListener('mousemove', function (e) { ptr = { x: e.clientX, y: e.clientY }; hoverCheck(); });
    view.addEventListener('mouseleave', function () { ptr = { x: -1e6, y: -1e6 }; hoverCheck(); });
    function onKey(e) {
      var k = e.key === ' ' ? 'Space' : e.key; keyList.slice().forEach(function (x) { if (String(x.key || '').toLowerCase() === String(k).toLowerCase()) { e.preventDefault(); fire(x, null); } });
    }
    doc0.addEventListener('keydown', onKey); win.addEventListener('resize', fit);

    /* wait for the pictures, then start */
    var left = D.imgs.length, started = false;
    function begin() { if (started || dead) return; started = true; show(Math.max(0, Math.min(pages.length - 1, opt.start || D.start || 0))); }
    if (!left) begin(); else D.imgs.forEach(function (u) { var im = new Image(); im.onload = im.onerror = function () { if (--left <= 0) begin(); }; im.src = u; });
    setTimeout(begin, 4000);
    return { go: function (id) { if (id in byId) { clearTimers(); busy = false; show(byId[id]); } }, destroy: function () { dead = true; clearTimers(); cancelAnimationFrame(raf); doc0.removeEventListener('keydown', onKey); win.removeEventListener('resize', fit); st.remove(); view.remove(); } };
  }

  /* ==================================================================================================================================================
     turning the design into player data */
  function clean(ix) {
    return (ix || []).filter(function (x) { return x && x.on; }).map(function (x) {
      return { on: x.on, go: x.go || 'next', url: x.url || '', ms: x.ms >= 0 ? +x.ms : 1000, key: x.key || '', anim: x.anim || 'smart', dur: x.dur >= 0 ? +x.dur : 300, ease: x.ease || 'ease-out', delay: x.delay >= 0 ? +x.delay : 0 };
    });
  }
  function padFor(e, w, h) {
    var p = 6 + Math.max(w, h) * 0.06 + (e.sw || 0) * 1.2;
    if (e.shadow) p += (e.shadow.b || 0) * 2 + Math.abs(e.shadow.x || 0) + Math.abs(e.shadow.y || 0);
    if (PL.hasFxs && PL.hasFxs(e)) p += 70; if (e.blur) p += e.blur * 3;
    return Math.round(Math.min(220, p));
  }
  function anyInteraction(d) { return d.pages.some(function (p) { return (p.ix && p.ix.length) || p.els.some(function (e) { return e.ix && e.ix.length; }); }); }
  async function buildData(onStep) {
    var d = P.doc(), IMG = P.IMG() || {}, imgs = [], seen = {}, made = {}, imgSrc = function (id) { return IMG[id]; };
    var put = function (url) { if (seen[url] == null) { seen[url] = imgs.length; imgs.push(url); } return seen[url]; };
    var out = { name: d.name || 'Untitled design', start: d.cur || 0, pages: [], imgs: imgs };
    for (var pi = 0; pi < d.pages.length; pi++) {
      var p = d.pages[pi], pp = { id: p.id, w: Math.max(1, Math.round(p.w)), h: Math.max(1, Math.round(p.h)), bgi: -1, bc: '#ffffff', ix: clean(p.ix), els: [] }, counts = {};
      if (p.bg && p.bg.t === 'solid') pp.bc = p.bg.c;
      else { var bgc = await PL.renderPage(Object.assign({}, p, { els: [] }), Math.min(1.5, 2600 / Math.max(p.w, p.h)), imgSrc); pp.bgi = put(bgc.toDataURL('image/jpeg', 0.9)); }
      for (var j = 0; j < p.els.length; j++) {
        var e = p.els[j]; if (!e || e.hidden || e.type === 'adjust') continue;
        var w = Math.max(1, e.w || 1), h = Math.max(1, e.h || 1), pd = padFor(e, w, h);
        var sig = JSON.stringify(Object.assign({}, e, { x: 0, y: 0, rot: 0, opacity: 1, id: '', ix: null, name: '', sk: '', locked: false })) + '|' + pd, hit = made[sig];
        if (hit == null) {
          var s = Math.max(0.25, Math.min(2, 3000 / (Math.max(w, h) + 2 * pd)));
          var c = Object.assign({}, e, { x: pd, y: pd, w: w, h: h, rot: 0, opacity: 1, ix: undefined });
          var cv = await PL.renderPage({ id: 'x', w: w + 2 * pd, h: h + 2 * pd, bg: { t: 'solid', c: 'rgba(0,0,0,0)' }, els: [c] }, s, imgSrc);
          hit = made[sig] = put(cv.toDataURL('image/png'));
        }
        var base = (e.name && String(e.name)) || e.sk || e.id; counts[base] = (counts[base] || 0) + 1;
        pp.els.push({ k: base + '#' + counts[base], x: e.x, y: e.y, w: w, h: h, rot: e.rot || 0, op: e.opacity == null ? 1 : e.opacity, i: hit, pd: pd, tx: e.type === 'text' ? 1 : 0, ix: clean(e.ix) });
      }
      out.pages.push(pp); if (onStep) onStep(pi + 1, d.pages.length);
    }
    return out;
  }

  /* ---------- Play ---------- */
  var ov = null, ctl = null;
  function stop() { if (ctl) { ctl.destroy(); ctl = null; } if (ov) { ov.remove(); ov = null; } document.removeEventListener('keydown', onEsc, true); }
  function onEsc(e) { if (ov && e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); stop(); } }
  async function play() {
    if (ov) return;
    var d = P.doc(), has = d.pages.some(function (p) { return (p.ix && p.ix.length) || p.els.some(function (e) { return e.ix && e.ix.length; }); });
    if (!has) { toast('Pick a layer, open Prototype in its properties and press Add interaction first!'); return; }
    toast('Getting your animation ready!');
    var D; try { D = await buildData(); } catch (err) { toast('I could not get the animation ready: ' + (err && err.message ? err.message : err)); return; }
    if (ov) return;
    ov = document.createElement('div'); ov.className = 'ppov'; ov.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;z-index:9999;background:#000';
    var x = document.createElement('button'); x.type = 'button'; x.title = 'Leave (Esc)'; x.textContent = '×'; x.style.cssText = 'position:absolute;right:14px;top:12px;z-index:5;width:38px;height:38px;border:0;border-radius:50%;background:rgba(255,255,255,.18);color:#fff;font-size:24px;line-height:1;cursor:pointer';
    x.onclick = stop; ov.appendChild(x); document.body.appendChild(ov); document.addEventListener('keydown', onEsc, true);
    ctl = protoPlayer(D, ov, { back: '#0b0b0f', start: d.cur || 0 });
  }

  /* ---------- Website (.html) ---------- */
  async function exportHtml() {
    var d = P.doc();
    if (!d.pages.some(function (p) { return (p.ix && p.ix.length) || p.els.some(function (e) { return e.ix && e.ix.length; }); })) { toast('Add at least one interaction first: pick a layer, open Prototype and press Add interaction!'); return; }
    toast('Building your interactive website!');
    var D; try { D = await buildData(); } catch (err) { toast('I could not build it: ' + (err && err.message ? err.message : err)); return; }
    var first = D.pages[Math.min(D.start || 0, D.pages.length - 1)], back = first && first.bgi < 0 ? first.bc : '#0b0b0f';
    var html = '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(D.name) + '</title>' +
      '<style>html,body{margin:0;height:100%;overflow:hidden;background:' + back + '}body{position:relative}</style></head><body>\n' +
      '<script>var D=' + JSON.stringify(D).replace(/</g, '\\u003c').replace(/\u2028/g, '\\u2028').replace(/\u2029/g, '\\u2029') + ';(' + protoPlayer.toString() + ')(D,document.body,{back:' + JSON.stringify(back) + '});</' + 'script>\n</body></html>\n';
    var a = document.createElement('a'), name = (D.name || 'design').replace(/[^\w\- ]+/g, '').trim() || 'design';
    a.href = URL.createObjectURL(new Blob([html], { type: 'text/html' })); a.download = name + '.html'; document.body.appendChild(a); a.click();
    setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1500); toast('Downloaded ' + name + '.html! Open it in any browser or put it on a website!');
  }

  /* ==================================================================================================================================================
     the Prototype section in the properties panel (one layer picked) and in the Pages panel (the page itself) */
  function target(isPage) { var d = P.doc(); if (isPage) return d.pages[d.cur]; var ids = P.sel(); return ids.length === 1 ? d.pages[d.cur].els.filter(function (e) { return e.id === ids[0]; })[0] : null; }
  function opts(list, v) { return list.map(function (o) { return '<option value="' + o[0] + '"' + (o[0] === v ? ' selected' : '') + '>' + esc(o[1]) + '</option>'; }).join(''); }
  function goOptions(x) {
    var d = P.doc(), h = '', found = false;
    d.pages.forEach(function (p, i) { var sel = x.go === p.id; if (sel) found = true; h += '<option value="' + esc(p.id) + '"' + (sel ? ' selected' : '') + '>Page ' + (i + 1) + (i === d.cur ? ' (this page)' : '') + '</option>'; });
    var sp = [['next', 'Next page'], ['prev', 'Previous page'], ['back', 'Back to where you were'], ['url', 'Open a link']];
    sp.forEach(function (o) { if (o[0] === x.go) found = true; h += '<option value="' + o[0] + '"' + (o[0] === x.go ? ' selected' : '') + '>' + o[1] + '</option>'; });
    if (!found) h = '<option value="" selected disabled>That page is gone</option>' + h;
    return h;
  }
  function card(x, i, isPage) {
    var row = function (inner) { return '<div class="irow">' + inner + '</div>'; };
    var h = '<div class="pxc" data-pxi="' + i + '"' + (isPage ? ' data-pxp="1"' : '') + '>' + row('<label class="ifd"><i>When</i><select data-px="on">' + opts(isPage ? ON_PAGE : ON, x.on) + '</select></label>');
    if (x.on === 'delay') h += row('<label class="ifd"><i>Wait (ms)</i><input type="number" min="0" step="100" data-px="ms" value="' + (x.ms >= 0 ? x.ms : 1000) + '"></label>');
    if (x.on === 'key') h += row('<label class="ifd"><i>Key</i><input type="text" maxlength="14" placeholder="Enter, a, Space, ArrowRight" data-px="key" value="' + esc(x.key || '') + '"></label>');
    h += row('<label class="ifd"><i>Go to</i><select data-px="go">' + goOptions(x) + '</select></label>');
    if (x.go === 'url') h += row('<label class="ifd"><i>Link</i><input type="text" data-px="url" placeholder="https://" value="' + esc(x.url || '') + '"></label>');
    h += row('<label class="ifd"><i>Animation</i><select data-px="anim">' + opts(ANIMS, x.anim || 'smart') + '</select></label>');
    h += row('<label class="ifd"><i>Easing</i><select data-px="ease">' + opts(EASES, x.ease || 'ease-out') + '</select></label>');
    h += row('<label class="ifd"><i>Time (ms)</i><input type="number" min="0" step="50" data-px="dur" value="' + (x.dur >= 0 ? x.dur : 300) + '"></label><label class="ifd"><i>Start after</i><input type="number" min="0" step="50" data-px="delay" value="' + (x.delay >= 0 ? x.delay : 0) + '"></label>');
    return h + row('<button class="imini" data-px-del title="Remove this interaction">Remove</button>') + '</div>';
  }
  function panel(e) {
    var isPage = !e, t = e || target(true); if (!t) return '';
    var list = t.ix || [], h = '';
    list.forEach(function (x, i) { h += card(x, i, isPage); });
    h += '<div class="irow"><button class="imini" data-px-add>+ Add interaction</button>' + (isPage ? '' : '') + '</div>';
    h += '<div class="irow"><button class="imini" data-px-play title="Try the animations">Play</button><button class="imini" data-px-web title="Save one file that works on any website">Save website</button></div>';
    h += '<p class="ihint">' + (isPage ? 'Each page is a state. These happen on this page without touching anything!' : 'Layers with the same name, or copied from the same layer when you duplicate a page, animate smoothly between pages. Rename layers in the Layers list to match them up!') + '</p>';
    return '<section class="isec"><h6>Prototype' + (list.length ? ' · ' + list.length : '') + '</h6>' + h + '</section>';
  }
  function bind(box, rerender) {
    var add = box.querySelector('[data-px-add]'); if (!add && !box.querySelector('[data-px]') && !box.querySelector('[data-px-play]')) return;
    var isPageBox = !!box.querySelector('#ipadd');   // the Pages panel is the one with the page list
    var pick = function () { return isPageBox ? target(true) : target(false); };
    if (add) add.onclick = function () {
      var t = pick(); if (!t) return; t.ix = (t.ix || []).concat([{ on: isPageBox ? 'delay' : 'click', go: 'next', ms: 1000, anim: 'smart', dur: 300, ease: 'ease-out', delay: 0 }]);
      P.commit(); rerender();
    };
    box.querySelectorAll('[data-px-del]').forEach(function (b) { b.onclick = function () { var c = b.closest('[data-pxi]'), t = pick(); if (!t || !c) return; t.ix = (t.ix || []).filter(function (_, i) { return i !== +c.dataset.pxi; }); if (!t.ix.length) delete t.ix; P.commit(); rerender(); }; });
    box.querySelectorAll('[data-px]').forEach(function (i) {
      i.onchange = function () {
        var c = i.closest('[data-pxi]'), t = pick(); if (!t || !c || !t.ix) return; var x = t.ix[+c.dataset.pxi]; if (!x) return; var f = i.dataset.px, v = i.value;
        if (f === 'ms' || f === 'dur' || f === 'delay') v = Math.max(0, Math.round(+v || 0));
        x[f] = v; if (f === 'on' && v === 'delay' && !(x.ms >= 0)) x.ms = 1000;
        t.ix = t.ix.slice(); P.commit(); if (f === 'on' || f === 'go') rerender();
      };
    });
    var pl = box.querySelector('[data-px-play]'); if (pl) pl.onclick = function () { play(); };
    var wb = box.querySelector('[data-px-web]'); if (wb) wb.onclick = function () { exportHtml(); };
  }

  /* the Play button in the top bar */
  var b = $('protoplay'); if (b) b.addEventListener('click', function () { play(); });
  window.PallyProto = { play: play, exportHtml: exportHtml, panel: panel, bind: bind, buildData: buildData, player: protoPlayer, stop: stop };
})();
