/* NextScript's runtime: it goes inside every finished website. It runs the translated program, draws the page from it, and draws again after anything happens. Uncopyright. */
window.NSRUN = function (program) {
  'use strict';
  var root = document.getElementById('ns'), S = {}, routes = {}, current = 'home', stack = [], starts = [], timers = [], drawing = false, counter = 0;
  var B = window.WYRT.make(S, function (kind, text) { try { console.log(text); parent.postMessage({ ns: 'log', text: String(text) }, '*'); } catch (e) { /* alone */ } });
  var STORE = 'ns:' + program.title + ':';
  var showError = function (e) { var d = document.createElement('div'); d.className = 'ns-error'; d.textContent = 'Problem: ' + (e && e.message ? e.message : e); root.prepend(d); try { parent.postMessage({ ns: 'error', text: d.textContent }, '*'); } catch (x) { /* alone */ } };
  var load = function (name, fallback) { try { var v = localStorage.getItem(STORE + name); return v === null ? fallback : JSON.parse(v); } catch (e) { return fallback; } };
  var keep = function () { program.saved.forEach(function (n) { try { localStorage.setItem(STORE + n, JSON.stringify(S[n])); } catch (e) { /* storage is off */ } }); };
  var act = function (fn) { return Promise.resolve().then(fn).then(function () { B.__resetTicks(); keep(); draw(); }).catch(function (e) { B.__resetTicks(); draw(); showError(e); }); };
  var str = function (v) { return v === undefined || v === null ? '' : typeof v === 'string' ? v : B.str(v); };
  var fill = function (text) { return text.replace(/\{([A-Za-z_]\w*(?:\.\w+|\[\d+\])*)\}/g, function (m, path) { var v = S; path.replace(/\[(\d+)\]/g, '.$1').split('.').forEach(function (p) { v = v === null || v === undefined ? v : v[p]; }); return v === undefined ? m : str(v); }); };
  var el = function (tag, cls, kind) { var n = document.createElement(tag); n.className = ['c-' + kind].concat(cls.map(function (c) { return 'u-' + c.toLowerCase(); })).join(' '); return n; };
  var add = function (n) { stack[stack.length - 1].appendChild(n); return n; };
  var go = function (name) { if (!routes[name]) return; current = name; try { location.hash = name === 'home' ? '' : name; } catch (e) { /* a sealed preview */ } if (!drawing) draw(); };
  var safeUrl = function (u) { return /^(https?:|mailto:|#|\.{0,2}\/|[\w-]+(\.[\w-]+)*(\/|$))/i.test(u) && !/^\s*javascript:/i.test(u); };
  function keydown(n, text) {
    var frag = window.NWKd.render(text, program.keys);
    if (frag) n.appendChild(frag);
    else { n.textContent = text; window.NWKd.ready(function () { draw(); }); }
  }
  B.__load = load; B.__route = function (name, fn) { routes[name] = fn; }; B.__start = function (fn) { starts.push(fn); };
  B.__every = function (ms, fn) { timers.push([Math.max(50, ms), fn]); }; B.go = go;
  B.__open = function (kind, cls, args, kw) {
    var tag = { header: 'header', footer: 'footer', nav: 'nav', list: 'ul' }[kind] || 'div', n = el(tag, cls, kind);
    if (kind === 'header') n.classList.add('nw-head'); if (kind === 'footer') n.classList.add('nw-foot');
    if (args.length) { var h = document.createElement('div'); h.className = 'c-heading'; h.textContent = str(args[0]); n.appendChild(h); }
    add(n); stack.push(n);
  };
  B.__close = function () { if (stack.length > 1) stack.pop(); };
  B.__el = function (kind, cls, args, kw, handler, bind) {
    var first = str(args[0]), n, id = 'ns' + (++counter);
    if (kind === 'title' || kind === 'heading') { n = el(kind === 'title' ? 'h1' : 'h2', cls, kind); n.textContent = first; }
    else if (kind === 'text' || kind === 'badge' || kind === 'quote' || kind === 'item') { n = el({ text: 'p', badge: 'span', quote: 'blockquote', item: 'li' }[kind], cls, kind === 'item' ? 'text' : kind); n.textContent = args.map(str).join(' '); }
    else if (kind === 'code') { n = el('pre', cls, 'code'); n.textContent = first; }
    else if (kind === 'button') { n = el('button', cls, 'button'); n.type = 'button'; n.textContent = first; if (handler) n.addEventListener('click', function () { act(handler); }); }
    else if (kind === 'link') { var to = str(args[1] === undefined ? args[0] : args[1]); n = el('a', cls, 'link'); n.textContent = first; if (safeUrl(to)) n.href = to; if (to.charAt(0) === '#') n.addEventListener('click', function (e) { e.preventDefault(); go(to.slice(1) || 'home'); }); else { n.target = '_blank'; n.rel = 'noopener noreferrer'; } }
    else if (kind === 'image') { n = el('img', cls, 'image'); if (safeUrl(first) || /^data:image\//.test(first)) n.src = first; n.alt = str(args[1]); }
    else if (kind === 'divider') n = el('hr', cls, 'divider');
    else if (kind === 'spacer') n = el('div', cls, 'spacer');
    else if (kind === 'progress') { n = el('progress', cls, 'progress'); n.max = args[1] === undefined ? 100 : args[1]; n.value = args[0] || 0; }
    else if (kind === 'keydown') { n = el('div', cls, 'keydown'); keydown(n, kw.fill ? fill(first) : first); }
    else if (kind === 'checkbox') { n = el('label', cls, 'checkbox'); var box = document.createElement('input'); box.type = 'checkbox'; box.checked = !!S[bind]; box.dataset.ns = id; box.addEventListener('change', function () { S[bind] = box.checked; act(function () {}); }); n.appendChild(box); n.appendChild(document.createTextNode(first)); }
    else {
      n = el(kind === 'textarea' ? 'textarea' : kind === 'select' ? 'select' : 'input', cls, kind === 'slider' ? 'slider' : kind);
      n.dataset.ns = id;
      if (kind === 'select') (args[0] || []).forEach(function (o) { var op = document.createElement('option'); op.value = op.textContent = str(o); n.appendChild(op); });
      else if (kind === 'slider') { n.type = 'range'; n.min = args[0] === undefined ? 0 : args[0]; n.max = args[1] === undefined ? 100 : args[1]; }
      else n.placeholder = first;
      n.value = str(S[bind]);
      n.addEventListener(kind === 'select' ? 'change' : 'input', function () { S[bind] = kind === 'slider' ? Number(n.value) : n.value; keep(); draw(); });
    }
    if (kw.id) n.id = String(kw.id);
    add(n);
  };
  function draw() {
    var a = document.activeElement, focus = a && a.dataset && a.dataset.ns, from = null, to = null, y = window.scrollY;
    try { from = a.selectionStart; to = a.selectionEnd; } catch (e) { /* not a text box */ }
    drawing = true; counter = 0; root.textContent = ''; stack = [root];
    try { (routes[current] || routes.home || function () {})(); } catch (e) { showError(e); }
    drawing = false; B.__resetTicks();
    if (focus) { var n = root.querySelector('[data-ns="' + focus + '"]'); if (n) { n.focus(); try { if (from !== null) n.setSelectionRange(from, to); } catch (e) { /* none */ } } }
    window.scrollTo(0, y);
  }
  var make = new Function('S', 'B', 'with(S){with(B){ return (async function () {' + program.js + '\n})(); }}');
  make(S, B).then(function () {
    var h = ''; try { h = location.hash.slice(1); } catch (e) { /* sealed */ }
    current = routes[h] ? h : routes.home ? 'home' : program.pages[0];
    draw();
    starts.forEach(act);
    timers.forEach(function (t) { setInterval(function () { act(t[1]); }, t[0]); });
  }).catch(showError);
  window.addEventListener('hashchange', function () { var h = location.hash.slice(1) || 'home'; if (routes[h] && h !== current) { current = h; draw(); } });
};
