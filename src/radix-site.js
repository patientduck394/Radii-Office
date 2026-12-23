// Radix Sites runtime: runs a site written like a BotScript app (Python-like, with @decorators) and draws it.
// The page holds the script; this file gives the script its functions (title, button, edit, store_get...) and wires the events. Uncopyright.
(function () {
  'use strict';
  var PS = window.PluginScript;
  var cfg = window.RADIX_SITE || { code: '' };
  var app, store = null, nextId = 1, els = Object.create(null), handlers = { open: [], click: [], enter: [], change: [], every: [] }, banner = null;
  var KEY = 'radix-site:' + location.pathname.replace(/\.html$/, '').replace(/\/$/, '') + ':';
  var COLORS = { orange: '#ff8a1f', blue: '#3b82f6', green: '#22c55e', red: '#ef4444', purple: '#8b5cf6', pink: '#ec4899', teal: '#14b8a6', yellow: '#eab308' };

  /* ---- the look (the script never writes any of this) ---- */
  var css = ':root{--bg:#12161c;--card:#1b212a;--ink:#eef1f5;--soft:#8d99a8;--line:#2b3440;--accent:#ff8a1f}' +
    ':root[data-look=light]{--bg:#f6f7f9;--card:#fff;--ink:#1b2430;--soft:#667385;--line:#dfe3e8}' +
    '*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif}' +
    'main{max-width:560px;margin:0 auto;padding:48px 20px;display:flex;flex-direction:column;gap:14px}' +
    'h1{margin:0;font-size:34px}h2{margin:0;font-size:22px}p{margin:0;color:var(--soft);white-space:pre-wrap}' +
    'input{width:100%;padding:12px 14px;font:inherit;color:var(--ink);background:var(--card);border:1px solid var(--line);border-radius:10px}' +
    'input:focus{outline:2px solid var(--accent);border-color:transparent}' +
    'button{padding:12px 18px;font:inherit;font-weight:600;color:#fff;background:var(--accent);border:0;border-radius:10px;cursor:pointer}button:hover{filter:brightness(1.08)}' +
    'ul{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:8px}' +
    'li{padding:12px 14px;background:var(--card);border:1px solid var(--line);border-radius:10px;cursor:pointer}li:hover{border-color:var(--accent)}' +
    'a{color:var(--accent)}hr{width:100%;border:0;border-top:1px solid var(--line)}img{max-width:100%;border-radius:10px}' +
    '.box{display:flex;flex-direction:column;gap:10px;padding:16px;background:var(--card);border:1px solid var(--line);border-radius:14px}' +
    '.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap}.row>input{flex:2;min-width:140px;width:auto}.row>select{flex:1;width:auto;min-width:120px}[hidden]{display:none!important}' +
    'textarea,select{width:100%;padding:12px 14px;font:inherit;color:var(--ink);background:var(--card);border:1px solid var(--line);border-radius:10px}textarea{min-height:240px;resize:vertical;font-family:ui-monospace,Menlo,monospace;font-size:15px}' +
    'li.on{border-color:var(--accent);background:color-mix(in srgb,var(--accent) 14%,var(--card))}' +
    '.columns{display:grid;grid-template-columns:minmax(220px,1fr) 2fr;gap:16px;align-items:start}@media(max-width:700px){.columns{grid-template-columns:1fr}}' +
    '.preview{padding:14px;background:var(--card);border:1px solid var(--line);border-radius:12px;min-height:60px;color:var(--ink);overflow:auto}' +
    '.oops{position:fixed;left:12px;right:12px;bottom:12px;padding:12px 16px;background:#7a1f1f;color:#fff;border-radius:10px;font:15px/1.4 ui-monospace,monospace;z-index:9}';
  var st = document.createElement('style'); st.textContent = css; document.head.appendChild(st);

  /* ---- little helpers ---- */
  function fail(msg) { throw new Error(msg); }
  function oops(e) {
    var msg = String((e && e.toString && e.ps ? e.toString() : (e && e.message) || e));
    try { console.error(msg); } catch (x) {}
    if (!banner) { banner = document.createElement('div'); banner.className = 'oops'; document.body.appendChild(banner); }
    banner.textContent = msg;
  }
  function safeUrl(u) { u = String(u == null ? '' : u).trim(); if (/^(https?:|mailto:|\/|\.\/|\.\.\/|#|[A-Za-z0-9_-]+(\/|\.|$))/i.test(u) && !/^\s*(javascript|data|vbscript):/i.test(u)) return u; fail('That address is not allowed: ' + u.slice(0, 60)); }
  function safeImage(u) { u = String(u == null ? '' : u).trim(); if (/^data:image\/(png|jpe?g|gif|webp);base64,/i.test(u)) return u; return safeUrl(u); }
  function add(el, kind) { var id = nextId++; els[id] = { el: el, kind: kind }; app.appendChild(el); return id; }
  function get(id, kinds) { var e = els[id]; if (!e) fail('There is no such thing on the page (it may have been deleted).'); if (kinds && kinds.indexOf(e.kind) < 0) fail('That is a ' + e.kind + ', but this needs a ' + kinds.join(' or ') + '.'); return e; }
  function make(tag, text, cls) { var el = document.createElement(tag); if (text != null) el.textContent = String(text); if (cls) el.className = cls; return el; }
  function toPS(v, depth) {
    depth = depth || 0;
    if (depth > 8 || v == null) return null;
    if (Array.isArray(v)) return v.map(function (x) { return toPS(x, depth + 1); });
    if (typeof v === 'object') { var d = PS.newDict(); Object.keys(v).forEach(function (k) { d[k] = toPS(v[k], depth + 1); }); return d; }
    return v;
  }
  function plain(v, depth) {
    depth = depth || 0;
    if (depth > 8 || v == null || typeof v === 'function') return null;
    if (Array.isArray(v)) return v.map(function (x) { return plain(x, depth + 1); });
    if (typeof v === 'object') { var o = {}; Object.keys(v).forEach(function (k) { o[k] = plain(v[k], depth + 1); }); return o; }
    return v;
  }
  function call(f, arg) {
    try {
      var needs = f && f.psNode && f.psNode.params ? f.psNode.params.length : 0;
      if (needs) f(arg); else f();
    } catch (e) { oops(e); }
  }
  function ev(fields) { var d = PS.newDict(); Object.keys(fields || {}).forEach(function (k) { d[k] = fields[k]; }); return d; }

  /* ---- what a script can use ---- */
  var g = {};
  g.page = function (name) { document.title = String(name); return null; };
  g.look = function (name) { name = String(name); if (name !== 'dark' && name !== 'light') fail('look is "dark" or "light"'); document.documentElement.setAttribute('data-look', name); return null; };
  g.wide = function () { app.style.maxWidth = '1100px'; return null; };
  g.accent = function (c) { c = String(c); document.documentElement.style.setProperty('--accent', COLORS[c] || (/^#[0-9a-f]{3,8}$/i.test(c) ? c : fail('accent is a color name (orange, blue, green...) or a hex color like "#ff8a1f"'))); return null; };
  g.title = function (t) { return add(make('h1', t), 'text'); };
  g.heading = function (t) { return add(make('h2', t), 'text'); };
  g.text = function (t) { return add(make('p', t), 'text'); };
  g.image = function (u) { var el = make('img'); el.src = safeImage(u); el.alt = ''; return add(el, 'image'); };
  g.link = function (t, u) { var el = make('a', t); el.href = safeUrl(u); return add(el, 'link'); };
  g.line = function () { return add(make('hr'), 'line'); };
  g.input = function (hint) { var el = make('input'); el.placeholder = hint == null ? '' : String(hint); el.autocomplete = 'off'; return add(el, 'input'); };
  g.button = function (label) { return add(make('button', label == null ? 'OK' : label), 'button'); };
  g.items = function () { return add(make('ul'), 'items'); };
  g.textbox = function (hint) { var el = make('textarea'); el.placeholder = hint == null ? '' : String(hint); return add(el, 'textbox'); };
  g.menu = function () { var el = make('select'); Array.prototype.slice.call(arguments).forEach(function (o) { el.appendChild(make('option', o)); }); return add(el, 'choice'); };
  g.preview = function () { return add(make('div', null, 'preview'), 'preview'); };
  g.columns = function () { var el = make('div', null, 'columns'), id = add(el, 'columns'); Array.prototype.slice.call(arguments).forEach(function (c) { el.appendChild(get(c).el); }); return id; };
  function holder(cls) {
    return function () {
      var el = make('div', null, cls), id = add(el, cls);
      Array.prototype.slice.call(arguments).forEach(function (c) { var x = get(c); el.appendChild(x.el); });
      return id;
    };
  }
  g.row = holder('row'); g.box = holder('box');
  g.edit = function (id, t) { var e = get(id); if (e.kind === 'input' || e.kind === 'textbox' || e.kind === 'choice') e.el.value = String(t); else if (e.kind === 'image') e.el.src = safeImage(t); else e.el.textContent = String(t); return id; };
  g.read = function (id) { return get(id, ['input', 'textbox', 'choice']).el.value; };
  g.clear = function (id) { var e = get(id, ['input', 'textbox', 'items', 'preview']); if (e.kind === 'input' || e.kind === 'textbox') e.el.value = ''; else e.el.textContent = ''; return null; };
  g.focus = function (id) { get(id, ['input', 'textbox', 'button']).el.focus(); return null; };
  g.fill = function (id, list) {
    var e = get(id, ['items']); if (!Array.isArray(list)) fail('fill needs a list, like fill(shown, ["a", "b"])');
    e.el.textContent = '';
    list.slice(0, 2000).forEach(function (v, i) { var li = make('li', v && typeof v === 'object' && v.text != null ? v.text : (typeof v === 'object' ? JSON.stringify(plain(v)) : v)); li.dataset.i = i; e.el.appendChild(li); });
    e.list = list.slice(0, 2000); return id;
  };
  g.options = function (id, list) { var e = get(id, ['choice']), keep = e.el.value; e.el.textContent = ''; list.forEach(function (o) { e.el.appendChild(make('option', o)); }); if (list.indexOf(keep) >= 0) e.el.value = keep; return id; };
  g.mark = function (id, n) { var e = get(id, ['items']); Array.prototype.forEach.call(e.el.children, function (li, i) { li.classList.toggle('on', i === n); }); return id; };
  g.keydown = function (id, text) {
    var e = get(id, ['preview']); text = String(text == null ? '' : text);
    loadKeydown(function (K) {
      if (!K) { e.el.textContent = text; return; }
      var doc = new DOMParser().parseFromString('<!doctype html><body>' + K.render(text), 'text/html');
      doc.querySelectorAll('script,iframe,object,embed,link[rel=import]').forEach(function (x) { x.remove(); });
      doc.querySelectorAll('*').forEach(function (x) { Array.prototype.slice.call(x.attributes).forEach(function (a) { if (/^on/i.test(a.name) || /^\s*javascript:/i.test(a.value)) x.removeAttribute(a.name); }); });
      e.el.textContent = ''; while (doc.body.firstChild) e.el.appendChild(document.adoptNode(doc.body.firstChild));
      doc.head.querySelectorAll('style').forEach(function (st) { e.el.appendChild(document.adoptNode(st)); });
    });
    return id;
  };
  var kdLoading = null;
  function loadKeydown(cb) {
    if (window.Keydown) return cb(window.Keydown);
    if (!kdLoading) kdLoading = new Promise(function (ok) { window.__KeydownNoAuto = true; var sc = document.createElement('script'); sc.src = '/Keydown.js'; sc.onload = function () { ok(window.Keydown || null); }; sc.onerror = function () { ok(null); }; document.head.appendChild(sc); });
    kdLoading.then(cb);
  }
  g.ask = function (q) { return confirm(String(q)); };
  g.clock = function () { return Date.now(); };
  g.delete = function (id) { var e = get(id); e.el.remove(); delete els[id]; return null; };
  g.hide = function (id) { get(id).el.hidden = true; return null; };
  g.show = function (id) { get(id).el.hidden = false; return null; };
  g.say = function (t) { alert(String(t)); return null; };
  g.go = function (u) { location.href = safeUrl(u); return null; };
  g.log = function () { try { console.log.apply(console, Array.prototype.slice.call(arguments).map(function (x) { return typeof x === 'string' ? x : JSON.stringify(plain(x)); })); } catch (x) {} return null; };
  g.random = function () { return Math.random(); };
  g.randint = function (a, b) { a = Math.ceil(Number(a)); b = Math.floor(Number(b)); if (!(b >= a)) fail('randint needs a low and a high number!'); return a + Math.floor(Math.random() * (b - a + 1)); };
  g.choice = function (l) { if (!Array.isArray(l) || !l.length) fail('choice needs a list with something in it!'); return l[Math.floor(Math.random() * l.length)]; };
  g.shuffle = function (l) { var c = l.slice(); for (var i = c.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)); var t = c[i]; c[i] = c[j]; c[j] = t; } return c; };
  g.now = function () { return new Date().toISOString().slice(0, 19).replace('T', ' '); };
  g.today = function () { return new Date().toISOString().slice(0, 10); };
  g.timestamp = function () { return Math.floor(Date.now() / 1000); };

  /* what the site remembers (in this browser, like store_* in a BotScript app) */
  function keyOf(k) { k = String(k); if (!k || k.length > 80) fail('A store key is 1 to 80 letters.'); return KEY + k; }
  g.store_get = function (k, d) { try { var s = localStorage.getItem(keyOf(k)); return s == null ? (d === undefined ? null : d) : toPS(JSON.parse(s)); } catch (e) { return d === undefined ? null : d; } };
  g.store_set = function (k, v) { var s = JSON.stringify(plain(v)); if (s.length > 100000) fail('That is too much to remember (100,000 letters at most).'); try { localStorage.setItem(keyOf(k), s); } catch (e) { fail('This browser would not save that.'); } return v; };
  g.store_add = function (k, n) { var cur = g.store_get(k, 0); if (typeof cur !== 'number') fail('store_add needs a number, but "' + k + '" holds something else.'); var v = cur + (n === undefined ? 1 : Number(n)); g.store_set(k, v); return v; };
  g.store_remove = function (k) { try { localStorage.removeItem(keyOf(k)); } catch (e) {} return null; };
  g.shared_get = function (k, d) { try { var v = localStorage.getItem(String(k)); return v == null ? (d === undefined ? null : d) : toPS(JSON.parse(v)); } catch (e) { return d === undefined ? null : d; } };
  g.shared_set = function (k, v) { try { localStorage.setItem(String(k), JSON.stringify(plain(v))); } catch (e) { fail('This browser would not save that.'); } return v; };
  g.store_keys = function () { var out = []; try { for (var i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); if (k.indexOf(KEY) === 0) out.push(k.slice(KEY.length)); } } catch (e) {} return out.sort(); };

  /* ---- events: @on("open"), @click(thing), @enter(box), @change(box), @every(seconds) ---- */
  function decorator(list, extra) { return function (f) { list.push(Object.assign({ fn: f }, extra)); return f; }; }
  g.on = function (what) { what = String(what); if (what !== 'open') fail('on works with "open", like @on("open")'); return decorator(handlers.open, {}); };
  g.click = function (id) { get(id, ['button', 'items', 'text', 'image', 'link']); return decorator(handlers.click, { id: id }); };
  g.enter = function (id) { get(id, ['input']); return decorator(handlers.enter, { id: id }); };
  g.change = function (id) { get(id, ['input', 'textbox', 'choice']); return decorator(handlers.change, { id: id }); };
  g.every = function (s) { s = Number(s); if (!(s >= 0.2)) fail('every needs a number of seconds (0.2 or more)'); return decorator(handlers.every, { s: s }); };

  function wire() {
    handlers.click.forEach(function (h) {
      var e = els[h.id]; if (!e) return;
      e.el.addEventListener('click', function (event) {
        if (e.kind === 'items') {
          var li = event.target.closest('li'); if (!li) return;
          var i = +li.dataset.i, v = e.list ? e.list[i] : li.textContent;
          call(h.fn, ev({ index: i, text: li.textContent, item: toPS(v) }));
        } else call(h.fn, ev({}));
      });
    });
    handlers.enter.forEach(function (h) { var e = els[h.id]; if (e) e.el.addEventListener('keydown', function (k) { if (k.key === 'Enter') call(h.fn, ev({ text: e.el.value })); }); });
    handlers.change.forEach(function (h) { var e = els[h.id]; if (e) e.el.addEventListener(e.kind === 'choice' ? 'change' : 'input', function () { call(h.fn, ev({ text: e.el.value })); }); });
    handlers.every.forEach(function (h) { setInterval(function () { call(h.fn, ev({})); }, h.s * 1000); });
    handlers.open.forEach(function (h) { call(h.fn, ev({})); });
  }

  function start() {
    app = document.createElement('main'); document.body.appendChild(app);
    if (!PS) { oops(new Error('The page language is missing (pluginscript.js did not load).')); return; }
    try { PS.run(String(cfg.code), g, { maxSteps: 2000000, print: g.log }); } catch (e) { oops(e); return; }
    wire();
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
