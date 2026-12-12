/* Radii Plugins: plugins that extend Writeout, Flowbin and Pally. One small core shared by the three apps; each app plugs in its own "host" (what a plugin may touch).
   A plugin is a piece of JavaScript. It runs inside the page, so it can do anything the app can do: only install plugins you trust! Plugins are kept in this
   browser (localStorage), can be turned on and off, and are removed cleanly (their commands, styles and listeners go away). Uncopyright. */
(function () {
  'use strict';
  var R = window.RadiiPlugins = window.RadiiPlugins || {};
  var apps = {}, MAX = 200 * 1024;
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
  var K = function (app) { return 'radii_plugins_' + app; };
  var load = function (app) { try { var l = JSON.parse(localStorage.getItem(K(app)) || '[]'); return Array.isArray(l) ? l : []; } catch (e) { return []; } };
  var save = function (app) { try { localStorage.setItem(K(app), JSON.stringify(apps[app].list.map(function (p) { return { id: p.id, name: p.name, version: p.version, description: p.description, author: p.author, code: p.code, enabled: p.enabled, added: p.added }; }))); } catch (e) { /* storage may be blocked */ } };
  var hash = function (s) { var h = 5381; for (var i = 0; i < s.length; i++) h = ((h << 5) + h + s.charCodeAt(i)) | 0; return (h >>> 0).toString(36); };

  /* a plugin can start with a header comment:  // ==Plugin==  // @name Word counter  // @description ...  // @version 1.0  // @author me  // ==/Plugin== */
  function readMeta(code) {
    var m = /==Plugin==([\s\S]*?)==\/Plugin==/.exec(code), meta = {};
    if (m) m[1].split('\n').forEach(function (l) { var x = /@(\w+)\s+(.*)$/.exec(l); if (x) meta[x[1]] = x[2].trim(); });
    return meta;
  }
  function toast(app, msg) { var a = apps[app]; if (a && a.host && a.host.toast) a.host.toast(msg); else { try { console.log('[plugins] ' + msg); } catch (e) { /* none */ } } }

  /* the object a plugin receives (api): the same for every app, plus what the app's host adds under api.<app> */
  function makeApi(a, p) {
    var scope = p.id;
    var api = {
      app: a.name, id: p.id, name: p.name,
      toast: function (m) { toast(a.name, String(m)); },
      /* a command shows in the app's Plugins menu: api.command({ id, label, hint, run }) */
      command: function (c) { if (!c || !c.label || typeof c.run !== 'function') throw new Error('A command needs a label and a run function'); var cid = scope + ':' + (c.id || c.label); a.cmds.set(cid, { id: cid, plugin: p.name, label: String(c.label), hint: c.hint ? String(c.hint) : '', run: c.run, key: c.key || '' }); p._cmds.push(cid); a.changed(); return cid; },
      on: function (ev, fn) { if (typeof fn !== 'function') return; (a.handlers[ev] = a.handlers[ev] || []).push({ plugin: p.id, fn: fn }); },
      style: function (css) { var s = document.createElement('style'); s.setAttribute('data-plugin', p.id); s.textContent = String(css || ''); document.head.appendChild(s); p._els.push(s); return s; },
      onUnload: function (fn) { if (typeof fn === 'function') p._off.push(fn); },
      storage: {
        get: function (k, d) { try { var v = localStorage.getItem('radii_pl_' + a.name + '_' + p.id + '_' + k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } },
        set: function (k, v) { try { localStorage.setItem('radii_pl_' + a.name + '_' + p.id + '_' + k, JSON.stringify(v)); } catch (e) { /* full */ } },
        remove: function (k) { try { localStorage.removeItem('radii_pl_' + a.name + '_' + p.id + '_' + k); } catch (e) { /* none */ } }
      },
      dialog: function (title, body, buttons) { return dialog(title, body, buttons); },
      prompt: function (q, d) { return window.prompt(q, d == null ? '' : d); },
      confirm: function (q) { return window.confirm(q); }
    };
    if (a.host && a.host.api) { var extra = a.host.api(api, p) || {}; Object.keys(extra).forEach(function (k) { api[k] = extra[k]; }); }
    return api;
  }
  /* PluginScript (a Python-like language, see pluginscript.js): what a script can call. The app's host adds its own functions with host.script(api). */
  function scriptGlobals(a, p, api) {
    var g = {};
    g.app = a.name; g.plugin_name = p.name;
    g.toast = function (m) { api.toast(m == null ? '' : String(m)); return null; };
    g.command = function (label, fn, o) {
      var reg = function (f, opts) { api.command({ label: String(label), hint: opts && opts.hint ? String(opts.hint) : '', run: function () { return f(); } }); return f; };
      if (typeof fn !== 'function') return function (f) { return reg(f, fn); };   // used as a decorator: @command("Label")
      reg(fn, o); return null;
    };
    g.on = function (ev, fn) { var reg = function (f) { api.on(String(ev), function (d) { f(d); }); return f; }; if (typeof fn !== 'function') return reg; reg(fn); return null; };
    g.style = function (css) { api.style(css); return null; };
    g.storage_get = function (k, d) { var v = api.storage.get(String(k), d === undefined ? null : d); return v; };
    g.storage_set = function (k, v) { api.storage.set(String(k), v); return null; };
    g.storage_remove = function (k) { api.storage.remove(String(k)); return null; };
    g.ask = function (q, d) { var v = window.prompt(String(q), d == null ? '' : String(d)); return v === null ? null : v; };
    g.confirm = function (q) { return window.confirm(String(q)); };
    g.dialog = function (title, text) { dialog(String(title), '<div style="white-space:pre-wrap">' + esc(String(text == null ? '' : text)) + '</div>', [{ label: 'OK', primary: true }]); return null; };
    g.today = function () { return new Date().toISOString().slice(0, 10); };
    g.now = function () { return new Date().toISOString().slice(0, 19).replace('T', ' '); };
    if (a.host && a.host.script) { var extra = a.host.script(api, p) || {}; Object.keys(extra).forEach(function (k) { g[k] = extra[k]; }); }
    return g;
  }
  function run(a, p) {
    p._cmds = []; p._els = []; p._off = []; p.error = '';
    try {
      var api = makeApi(a, p);
      if (window.PluginScript && PluginScript.looksLike(p.code)) {
        p.lang = 'PluginScript';
        PluginScript.run(p.code, scriptGlobals(a, p, api), { print: function (s) { try { console.log('[' + p.name + '] ' + s); } catch (e) { /* none */ } } });
      } else { p.lang = 'JavaScript'; new Function('api', 'Radii', '"use strict";\n' + p.code + '\n//# sourceURL=radii-plugin-' + p.id + '.js')(api, api); }
      p.running = true; }
    catch (e) { p.error = e && e.ps ? String(e) : (e && e.message) || String(e); p.running = false; unload(a, p); toast(a.name, 'The plugin ' + p.name + ' hit a problem: ' + p.error); }
  }
  function unload(a, p) {
    (p._off || []).forEach(function (f) { try { f(); } catch (e) { /* ignore */ } });
    (p._cmds || []).forEach(function (c) { a.cmds.delete(c); });
    (p._els || []).forEach(function (n) { n.remove(); });
    Object.keys(a.handlers).forEach(function (ev) { a.handlers[ev] = a.handlers[ev].filter(function (h) { return h.plugin !== p.id; }); });
    p._cmds = []; p._els = []; p._off = []; p.running = false; a.changed();
  }

  /* ---------- the public side ---------- */
  R.init = function (name, host) {
    var a = apps[name] = { name: name, host: host || {}, list: load(name), cmds: new Map(), handlers: {}, listeners: [], changed: function () { a.listeners.forEach(function (f) { try { f(); } catch (e) { /* ignore */ } }); } };
    a.list.forEach(function (p) { if (p.enabled !== false) run(a, p); });
    return R;
  };
  R.list = function (app) { return apps[app] ? apps[app].list : []; };
  R.commands = function (app) { return apps[app] ? Array.from(apps[app].cmds.values()) : []; };
  R.onChange = function (app, fn) { if (apps[app]) apps[app].listeners.push(fn); };
  R.emit = function (app, ev, data) { var a = apps[app]; if (!a || !a.handlers[ev]) return; a.handlers[ev].slice().forEach(function (h) { try { h.fn(data); } catch (e) { toast(app, 'A plugin failed on ' + ev + ': ' + ((e && e.message) || e)); } }); };
  R.install = function (app, code, fallbackName) {
    var a = apps[app]; if (!a) throw new Error('Plugins are not ready yet');
    code = String(code || ''); if (code.trim().length < 5) throw new Error('That plugin is empty');
    if (code.length > MAX) throw new Error('That plugin is too big (up to 200 KB)');
    var meta = readMeta(code), name = (meta.name || fallbackName || 'Plugin').slice(0, 60), id = name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 30) + '-' + hash(name);
    var old = a.list.filter(function (p) { return p.id === id; })[0];
    if (old) { unload(a, old); a.list = a.list.filter(function (p) { return p !== old; }); }
    var p = { id: id, name: name, version: meta.version || '1.0', description: meta.description || '', author: meta.author || '', code: code, enabled: true, added: Date.now() };
    a.list.push(p); save(app); run(a, p); a.changed(); return p;
  };
  R.setEnabled = function (app, id, on) { var a = apps[app], p = a && a.list.filter(function (x) { return x.id === id; })[0]; if (!p) return; p.enabled = !!on; if (on) run(a, p); else unload(a, p); save(app); a.changed(); };
  R.remove = function (app, id) { var a = apps[app], p = a && a.list.filter(function (x) { return x.id === id; })[0]; if (!p) return; unload(a, p); a.list = a.list.filter(function (x) { return x !== p; }); save(app); a.changed(); };
  R.runCommand = function (app, id) { var c = apps[app] && apps[app].cmds.get(id); if (!c) return; try { var r = c.run(); if (r && r.catch) r.catch(function (e) { toast(app, 'The command failed: ' + (e && e.ps ? String(e) : ((e && e.message) || e))); }); } catch (e) { toast(app, 'The command failed: ' + (e && e.ps ? String(e) : ((e && e.message) || e))); } };

  /* ---------- the Plugins window ---------- */
  var CSS = '.rpl-back{position:fixed;inset:0;z-index:2147483000;background:rgba(0,0,0,.45);display:grid;place-items:center;font:14px/1.45 system-ui,sans-serif}'
    + '.rpl-win{width:min(640px,94vw);max-height:88vh;display:flex;flex-direction:column;border-radius:16px;background:Canvas;color:CanvasText;border:1px solid color-mix(in srgb,CanvasText 22%,transparent);box-shadow:0 24px 70px rgba(0,0,0,.4);color-scheme:light dark}'
    + '.rpl-head{display:flex;align-items:center;justify-content:space-between;padding:14px 18px;border-bottom:1px solid color-mix(in srgb,CanvasText 16%,transparent)}.rpl-head b{font-size:16px}'
    + '.rpl-body{padding:14px 18px;overflow:auto;display:grid;gap:12px}.rpl-foot{display:flex;gap:8px;justify-content:flex-end;padding:12px 18px;border-top:1px solid color-mix(in srgb,CanvasText 16%,transparent)}'
    + '.rpl-btn{font:inherit;padding:7px 14px;border-radius:10px;border:1px solid color-mix(in srgb,CanvasText 28%,transparent);background:transparent;color:inherit;cursor:pointer}.rpl-btn:hover{background:color-mix(in srgb,CanvasText 10%,transparent)}.rpl-btn.pri{background:#2563eb;border-color:#2563eb;color:#fff}.rpl-btn.dng{color:#dc2626;border-color:#dc2626}'
    + '.rpl-warn{padding:10px 12px;border-radius:10px;background:color-mix(in srgb,#f59e0b 18%,transparent);border:1px solid color-mix(in srgb,#f59e0b 55%,transparent);font-size:13px}'
    + '.rpl-card{display:grid;gap:4px;padding:12px 14px;border-radius:12px;border:1px solid color-mix(in srgb,CanvasText 18%,transparent)}.rpl-row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}.rpl-row .grow{flex:1}.rpl-muted{opacity:.7;font-size:12.5px}.rpl-err{color:#dc2626;font-size:12.5px}'
    + '.rpl-win textarea,.rpl-win input[type=text]{font:12.5px/1.4 ui-monospace,Menlo,monospace;width:100%;box-sizing:border-box;padding:8px 10px;border-radius:10px;border:1px solid color-mix(in srgb,CanvasText 28%,transparent);background:color-mix(in srgb,CanvasText 5%,transparent);color:inherit}'
    + '.rpl-win h4{margin:6px 0 0;font-size:13px;opacity:.8;text-transform:uppercase;letter-spacing:.06em}';
  function ensureCss() { if (document.getElementById('rpl-css')) return; var s = document.createElement('style'); s.id = 'rpl-css'; s.textContent = CSS; document.head.appendChild(s); }
  function mk(tag, cls, html) { var n = document.createElement(tag); if (cls) n.className = cls; if (html != null) n.innerHTML = html; return n; }
  function dialog(title, body, buttons) {
    ensureCss();
    return new Promise(function (resolve) {
      var back = mk('div', 'rpl-back'), win = mk('div', 'rpl-win'), head = mk('div', 'rpl-head', '<b>' + esc(title) + '</b>'), x = mk('button', 'rpl-btn', 'Close'), bd = mk('div', 'rpl-body'), ft = mk('div', 'rpl-foot');
      var done = function (v) { back.remove(); document.removeEventListener('keydown', onKey, true); resolve(v); }, onKey = function (e) { if (e.key === 'Escape') { e.stopPropagation(); done(undefined); } };
      x.onclick = function () { done(undefined); }; head.appendChild(x);
      if (typeof body === 'string') bd.innerHTML = body; else if (body) bd.appendChild(body);
      (buttons || []).forEach(function (b) { var n = mk('button', 'rpl-btn' + (b.primary ? ' pri' : ''), esc(b.label)); n.onclick = function () { done(b.value === undefined ? b.label : b.value); }; ft.appendChild(n); });
      /* follow the app's look: a dark page gets the dark window */
      try { var m = /rgba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*([\d.]+))?/.exec(getComputedStyle(document.body).backgroundColor); var bgc = m && (m[4] === undefined || +m[4] > 0.2) ? m : /rgba?\((\d+),\s*(\d+),\s*(\d+)/.exec(getComputedStyle(document.documentElement).backgroundColor); if (bgc) win.style.colorScheme = (0.299 * bgc[1] + 0.587 * bgc[2] + 0.114 * bgc[3]) < 140 ? 'dark' : 'light'; } catch (e) { /* the default look */ }
      win.appendChild(head); win.appendChild(bd); if (buttons && buttons.length) win.appendChild(ft); back.appendChild(win);
      back.addEventListener('mousedown', function (e) { if (e.target === back) done(undefined); });
      document.addEventListener('keydown', onKey, true); document.body.appendChild(back);
    });
  }
  R.dialog = dialog;
  R.openManager = function (app) {
    var a = apps[app]; if (!a) return; ensureCss();
    var wrap = mk('div'), list = mk('div'), area = mk('div');
    var draw = function () {
      list.innerHTML = '';
      if (!a.list.length) list.appendChild(mk('div', 'rpl-muted', 'No plugins yet. Add one below, or start from an example!'));
      a.list.forEach(function (p) {
        var c = mk('div', 'rpl-card'), r = mk('div', 'rpl-row'), cb = mk('input'); cb.type = 'checkbox'; cb.checked = p.enabled !== false; cb.title = 'On or off';
        cb.onchange = function () { R.setEnabled(app, p.id, cb.checked); draw(); };
        r.appendChild(cb); r.appendChild(mk('b', 'grow', esc(p.name) + ' <span class="rpl-muted">v' + esc(p.version) + (p.author ? ' by ' + esc(p.author) : '') + (p.lang ? ' · ' + esc(p.lang) : '') + '</span>'));
        var vw = mk('button', 'rpl-btn', 'Code'); vw.onclick = function () { dialog(p.name + ' (code)', (function () { var t = mk('textarea'); t.rows = 16; t.readOnly = true; t.value = p.code; return t; })(), []); };
        var rm = mk('button', 'rpl-btn dng', 'Remove'); rm.onclick = function () { if (confirm('Remove the plugin ' + p.name + '?')) { R.remove(app, p.id); draw(); } };
        r.appendChild(vw); r.appendChild(rm); c.appendChild(r);
        if (p.description) c.appendChild(mk('div', 'rpl-muted', esc(p.description)));
        if (p.error) c.appendChild(mk('div', 'rpl-err', 'Problem: ' + esc(p.error)));
        else if (p.enabled !== false && p.running) c.appendChild(mk('div', 'rpl-muted', R.commands(app).filter(function (x) { return x.plugin === p.name; }).length + ' command(s) in the Plugins menu'));
        list.appendChild(c);
      });
    };
    var ta = mk('textarea'); ta.rows = 8; ta.placeholder = '# ==Plugin==\n# @name My plugin\n# @description What it does\n# @version 1.0\n# ==/Plugin==\n\n@command("Say hi")\ndef say_hi():\n    toast("Hi from my plugin!")\n\n# PluginScript is a Python-like language. JavaScript plugins work too.';
    var url = mk('input'); url.type = 'text'; url.placeholder = 'https://example.com/my-plugin.js (the site must allow it)';
    var add = mk('button', 'rpl-btn pri', 'Install'), file = mk('input'); file.type = 'file'; file.accept = '.js,text/javascript'; file.style.display = 'none';
    var trust = function (name) { return confirm('Install "' + name + '"?\n\nA plugin can do anything this app can do. Only install plugins you trust!'); };
    add.onclick = function () { try { var code = ta.value, nm = (readMeta(code).name || 'Plugin'); if (!trust(nm)) return; R.install(app, code, nm); ta.value = ''; draw(); } catch (e) { alert(e.message); } };
    file.onchange = function () { var f = file.files[0]; file.value = ''; if (!f) return; var fr = new FileReader(); fr.onload = function () { try { var nm = readMeta(String(fr.result)).name || f.name.replace(/\.js$/i, ''); if (!trust(nm)) return; R.install(app, String(fr.result), nm); draw(); } catch (e) { alert(e.message); } }; fr.readAsText(f); };
    var fromUrl = mk('button', 'rpl-btn', 'Install from this address'); fromUrl.onclick = function () { var u = url.value.trim(); if (!/^https:\/\//i.test(u)) return alert('Use an https:// address'); fetch(u).then(function (r) { if (!r.ok) throw new Error('That address answered ' + r.status); return r.text(); }).then(function (t) { var nm = readMeta(t).name || u.split('/').pop().replace(/\.js$/i, ''); if (!trust(nm)) return; R.install(app, t, nm); url.value = ''; draw(); }).catch(function (e) { alert('Could not get that plugin: ' + e.message); }); };
    var pick = mk('button', 'rpl-btn', 'Pick a .js file'); pick.onclick = function () { file.click(); };
    wrap.appendChild(mk('div', 'rpl-warn', 'A plugin is code that runs inside ' + esc(app) + '. It can read and change everything you can. <b>Only install plugins you trust!</b>'));
    wrap.appendChild(mk('h4', null, 'Your plugins')); wrap.appendChild(list);
    var presets = (a.host.presets && a.host.presets()) || [];
    if (presets.length) {
      wrap.appendChild(mk('h4', null, 'Presets'));
      wrap.appendChild(mk('div', 'rpl-muted', 'Ready-made plugin bundles, written in PluginScript. Add one and its commands show up in the Plugins menu. Press "Code" on it afterwards to read how it works!'));
      presets.forEach(function (e) { var have = a.list.some(function (x) { return x.name === e.name; }), c = mk('div', 'rpl-card'), r = mk('div', 'rpl-row'), b = mk('button', 'rpl-btn' + (have ? '' : ' pri'), have ? 'Added' : 'Add'); b.disabled = have; b.onclick = function () { R.install(app, e.code, e.name); draw(); wrap.querySelectorAll('.rpl-preset-btn').forEach(function () { }); b.textContent = 'Added'; b.disabled = true; b.className = 'rpl-btn'; }; r.appendChild(mk('b', 'grow', esc(e.name) + ' <span class="rpl-muted">' + esc(e.tag || '') + '</span>')); r.appendChild(b); c.appendChild(r); c.appendChild(mk('div', 'rpl-muted', esc(e.about))); wrap.appendChild(c); });
    }
    var ex = (a.host.examples && a.host.examples()) || [];
    if (ex.length) { wrap.appendChild(mk('h4', null, 'Small examples')); ex.forEach(function (e) { var c = mk('div', 'rpl-card'), r = mk('div', 'rpl-row'), b = mk('button', 'rpl-btn', 'Add'); b.onclick = function () { R.install(app, e.code, e.name); draw(); }; r.appendChild(mk('b', 'grow', esc(e.name))); r.appendChild(b); c.appendChild(r); c.appendChild(mk('div', 'rpl-muted', esc(e.about))); wrap.appendChild(c); }); }
    wrap.appendChild(mk('h4', null, 'Add a plugin')); wrap.appendChild(ta);
    var r2 = mk('div', 'rpl-row'); r2.appendChild(add); r2.appendChild(pick); r2.appendChild(file); wrap.appendChild(r2);
    wrap.appendChild(url); var r3 = mk('div', 'rpl-row'); r3.appendChild(fromUrl); wrap.appendChild(r3);
    var doc = a.host.docs ? a.host.docs() : ''; if (doc) wrap.appendChild(mk('div', 'rpl-muted', doc));
    draw(); dialog('Plugins for ' + app[0].toUpperCase() + app.slice(1), wrap, []);
  };
  /* a simple menu a host can use to show the commands of the plugins */
  R.commandMenu = function (app, anchor) {
    var cmds = R.commands(app); ensureCss();
    var items = cmds.map(function (c) { return { label: c.label, hint: c.plugin, run: function () { R.runCommand(app, c.id); } }; });
    items.push({ label: 'Manage plugins…', hint: '', run: function () { R.openManager(app); } });
    return items;
  };
})();
