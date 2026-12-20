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
  var save = function (app) { try { localStorage.setItem(K(app), JSON.stringify(apps[app].list.map(function (p) { return { id: p.id, name: p.name, version: p.version, description: p.description, author: p.author, license: p.license, code: p.code, enabled: p.enabled, added: p.added }; }))); } catch (e) { /* storage may be blocked */ } };
  var hash = function (s) { var h = 5381; for (var i = 0; i < s.length; i++) h = ((h << 5) + h + s.charCodeAt(i)) | 0; return (h >>> 0).toString(36); };

  /* a plugin can start with a header comment:  // ==Plugin==  // @name Word counter  // @description ...  // @version 1.0  // @author me  // ==/Plugin== */
  function readMeta(code) {
    var m = /==Plugin==([\s\S]*?)==\/Plugin==/.exec(code), meta = {};
    if (m) m[1].split('\n').forEach(function (l) { var x = /@(\w+)[ \t]*=?[ \t]*(.*)$/.exec(l); if (x) meta[x[1]] = x[2].trim(); });
    return meta;
  }
  /* PluginScript plugins start with one line saying which app they help (required):   helping Writeout   or   helping Writeout, Pally
     The line is taken out before the script runs (its place is kept empty so error line numbers stay right). */
  var APP_NAMES = { writeout: 'Writeout', flowbin: 'Flowbin', pally: 'Pally' };
  function readHelping(code) {
    var m = /^helping[ \t]+([^\n#]*?)[ \t]*(#[^\n]*)?$/m.exec(String(code));
    if (!m) return { apps: [], names: [], code: code, problem: 'Add a line near the top that says which app your plugin helps, for example:  helping Writeout' };
    var parts = m[1].split(/\s*(?:,|\band\b)\s*/).filter(Boolean), apps = [], names = [], bad = null;
    parts.forEach(function (x) { var k = x.toLowerCase(); if (APP_NAMES[k]) { if (apps.indexOf(k) < 0) { apps.push(k); names.push(APP_NAMES[k]); } } else if (!bad) bad = x; });
    if (bad || !apps.length) return { apps: [], names: [], code: code, problem: 'I do not know the app "' + (bad || '') + '" in your helping line. The apps are Writeout, Flowbin and Pally.' };
    return { apps: apps, names: names, code: String(code).replace(m[0], ''), problem: '' };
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
      /* a Keydown style made from CSS, known in every document of the app:  api.keydownStyle('[[', ']]', 'background:#ff4400; &::before{content:"★ "}')  or just a name: api.keydownStyle('hot', css) makes {hot}text{/hot} */
      keydownStyle: function (open, close, css) {
        var KN = window.KeydownNext; if (!KN || !KN.defineStyle) throw new Error('Keydown styles need Keydown Next, and this app does not have it');
        if (css === undefined) { css = close; close = null; }
        open = String(open); if (!close && /^[A-Za-z][\w-]*$/.test(open)) { close = '{/' + open + '}'; open = '{' + open + '}'; }
        KN.defineStyle(open, close || open, css); p._kd = p._kd || []; p._kd.push(open); p._off.push(function () { try { KN.removeStyle(open); } catch (e) { /* gone */ } });
        return open;
      },
      /* the inline form that carries its CSS:  [text]{css='...'} */
      keydownCss: function (text, css) { return '[' + String(text) + ']{css="' + String(css).replace(/"/g, "'").replace(/\n/g, ' ') + '"}'; },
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
    /* Keydown styles from CSS:  keydown_style("hot", "background:#ff4400; color:#fff; &::before{content:'★ '}")  then {hot}text{/hot} works in every document.
       keydown_style("[[", "]]", css) picks your own markers. keydown_css("text", css) gives the text  [text]{css="..."}  that carries its own CSS. */
    g.keydown_style = function (a1, a2, a3) { return a3 === undefined ? api.keydownStyle(a1, a2) : api.keydownStyle(a1, a2, a3); };
    g.keydown_unstyle = function (open) { var KN = window.KeydownNext; if (KN && KN.removeStyle) KN.removeStyle(String(open)); return null; };
    g.keydown_css = function (text, css) { return api.keydownCss(text, css); };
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
        var h = readHelping(p.code);   // every PluginScript plugin says which app it helps, like:  helping Writeout
        if (h.problem) throw new Error(h.problem);
        if (h.apps.indexOf(a.name) < 0) { p.error = 'This plugin helps ' + h.names.join(' and ') + ', so it stays off in ' + a.name.charAt(0).toUpperCase() + a.name.slice(1) + '.'; p.running = false; p.skipped = true; return; }
        p.skipped = false;
        PluginScript.run(h.code, scriptGlobals(a, p, api), { print: function (s) { try { console.log('[' + p.name + '] ' + s); } catch (e) { /* none */ } } });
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
    var p = { id: id, name: name, version: meta.version || '1.0', description: meta.description || '', author: meta.author || '', license: meta.license || '', code: code, enabled: true, added: Date.now() };
    a.list.push(p); save(app); run(a, p); a.changed(); return p;
  };
  R.setEnabled = function (app, id, on) { var a = apps[app], p = a && a.list.filter(function (x) { return x.id === id; })[0]; if (!p) return; p.enabled = !!on; if (on) run(a, p); else unload(a, p); save(app); a.changed(); };
  R.remove = function (app, id) { var a = apps[app], p = a && a.list.filter(function (x) { return x.id === id; })[0]; if (!p) return; unload(a, p); a.list = a.list.filter(function (x) { return x !== p; }); save(app); a.changed(); };
  R.runCommand = function (app, id) { var c = apps[app] && apps[app].cmds.get(id); if (!c) return; try { var r = c.run(); if (r && r.catch) r.catch(function (e) { toast(app, 'The command failed: ' + (e && e.ps ? String(e) : ((e && e.message) || e))); }); } catch (e) { toast(app, 'The command failed: ' + (e && e.ps ? String(e) : ((e && e.message) || e))); } };

  /* ---------- syntax highlighting (own tokenizer: PluginScript and JavaScript) ---------- */
  var PY_KW = 'helping def return if elif else while for in break continue pass and or not is lambda try except finally raise global import from as del', JS_KW = 'function var let const return if else for while do break continue new this typeof instanceof try catch finally throw switch case default in of class extends async await';
  var PY_BI = 'print len range str int float bool list dict sum min max abs round sorted reversed enumerate zip map filter any all type isinstance sqrt sin cos tan floor ceil pi random randint choice shuffle clamp ask confirm toast command on dialog storage_get storage_set storage_remove today now style Exception keydown_style keydown_unstyle keydown_css';
  var wordRe = function (s) { return new RegExp('^(?:' + s.split(' ').join('|') + ')$'); }, RE_PYKW = wordRe(PY_KW), RE_JSKW = wordRe(JS_KW), RE_PYBI = wordRe(PY_BI);
  function hlEsc(s) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }
  function span(c, s) { return '<span class="rpl-' + c + '">' + hlEsc(s) + '</span>'; }
  function highlight(code, lang) {
    var js = lang === 'JavaScript', out = '', re = js ? /(\/\/[^\n]*|\/\*[\s\S]*?\*\/)|(`(?:\\.|[^`\\])*`|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*')|(\b\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?\b)|([A-Za-z_$][\w$]*)|([\s\S])/g : /(#[^\n]*)|("""[\s\S]*?"""|'''[\s\S]*?'''|[fFrRbB]{0,2}"(?:\\.|[^"\\\n])*"|[fFrRbB]{0,2}'(?:\\.|[^'\\\n])*')|(@[A-Za-z_]\w*)|(\b\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?\b)|([A-Za-z_]\w*)|([\s\S])/g, m, prevWord = '';
    while ((m = re.exec(code))) {
      if (m[1] !== undefined) { out += '<span class="rpl-c">' + hlEsc(m[1]).replace(/(@\w+)/g, '<span class="rpl-meta">$1</span>') + '</span>'; continue; }
      if (m[2] !== undefined) { var isF = !js && /^[fF]/.test(m[2]) || (js && m[2][0] === '`'); out += isF ? '<span class="rpl-s">' + hlEsc(m[2]).replace(/(\{[^{}\n]*\}|\$\{[^}\n]*\})/g, '</span><span class="rpl-i">$1</span><span class="rpl-s">') + '</span>' : span('s', m[2]); continue; }
      if (!js && m[3] !== undefined) { out += span('d', m[3]); prevWord = ''; continue; }
      var numI = js ? 3 : 4, idI = js ? 4 : 5, chI = js ? 5 : 6;
      if (m[numI] !== undefined) { out += span('n', m[numI]); continue; }
      if (m[idI] !== undefined) {
        var w = m[idI], next = code.charAt(re.lastIndex), nextNonSpace = code.slice(re.lastIndex).match(/^\s*(.)/);
        if (js ? RE_JSKW.test(w) : RE_PYKW.test(w)) { out += span('k', w); prevWord = w; continue; }
        if (/^(True|False|None|true|false|null|undefined)$/.test(w)) { out += span('b', w); prevWord = ''; continue; }
        if (!js && prevWord === 'def') { out += span('f', w); prevWord = ''; continue; }
        if (js && prevWord === 'function') { out += span('f', w); prevWord = ''; continue; }
        if (!js && RE_PYBI.test(w)) { out += span('bi', w); prevWord = ''; continue; }
        if (js && (w === 'api' || w === 'Radii' || w === 'window' || w === 'document')) { out += span('bi', w); prevWord = ''; continue; }
        if (nextNonSpace && nextNonSpace[1] === '(') { out += span('fc', w); prevWord = ''; continue; }
        out += hlEsc(w); prevWord = ''; continue;
      }
      out += hlEsc(m[chI]); if (/\S/.test(m[chI])) prevWord = '';
    }
    return out;
  }
  R.highlight = highlight;

  /* ---------- the Plugins window ---------- */
  var ICON = { puzzle: '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M10 4a2 2 0 1 1 4 0v1h3a2 2 0 0 1 2 2v3h-1a2 2 0 1 0 0 4h1v3a2 2 0 0 1-2 2h-3v-1a2 2 0 1 0-4 0v1H7a2 2 0 0 1-2-2v-3h1a2 2 0 1 0 0-4H5V7a2 2 0 0 1 2-2h3z"/></svg>', x: '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>', code: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 8l-4 4 4 4M16 8l4 4-4 4M13.5 6l-3 12"/></svg>', trash: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-12M9 7V4h6v3"/></svg>', plus: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>', check: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 13l4 4L19 7"/></svg>', copy: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V6a2 2 0 0 1 2-2h8"/></svg>', up: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 16V5M7 9l5-5 5 5M5 20h14"/></svg>', link: '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/></svg>' };
  var CSS = ''
    + '.rpl-back{--ac:#4f8cff;--bg:light-dark(#fff,#16171b);--bg2:light-dark(#f4f5f8,#1e2026);--bg3:light-dark(#eaecf2,#272a32);--ln:light-dark(#e1e4ec,#2c2f38);--tx:light-dark(#14161c,#eceef3);--dim:light-dark(#646a7a,#9aa0b0);position:fixed;inset:0;z-index:2147483000;background:rgba(8,10,16,.55);-webkit-backdrop-filter:blur(6px);backdrop-filter:blur(6px);display:grid;place-items:center;font:14px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif;animation:rplFade .18s ease-out}'
    + '@keyframes rplFade{from{opacity:0}}@keyframes rplPop{from{opacity:0;transform:translateY(12px) scale(.98)}}'
    + '.rpl-win{width:min(900px,96vw);height:min(780px,92vh);display:flex;flex-direction:column;border-radius:22px;background:var(--bg);color:var(--tx);border:1px solid var(--ln);box-shadow:0 30px 90px rgba(0,0,0,.5),0 0 0 1px rgba(255,255,255,.02) inset;overflow:hidden;animation:rplPop .26s cubic-bezier(.2,.9,.3,1)}'
    + '.rpl-win.sm{height:auto;max-height:90vh;width:min(560px,94vw)}'
    + '.rpl-head{display:flex;align-items:center;gap:14px;padding:18px 22px 14px}.rpl-logo{width:44px;height:44px;border-radius:14px;display:grid;place-items:center;color:#fff;background:linear-gradient(135deg,#4f8cff,#9b6bff);box-shadow:0 6px 18px rgba(79,140,255,.35)}'
    + '.rpl-head h2{margin:0;font-size:19px;letter-spacing:-.01em}.rpl-head small{display:block;color:var(--dim);font-size:12.5px;margin-top:1px}.rpl-grow{flex:1;min-width:0}'
    + '.rpl-x{width:36px;height:36px;border-radius:12px;border:1px solid var(--ln);background:var(--bg2);color:var(--dim);display:grid;place-items:center;cursor:pointer;transition:.15s}.rpl-x:hover{color:var(--tx);background:var(--bg3)}'
    + '.rpl-tabs{display:flex;gap:6px;padding:0 22px 14px;border-bottom:1px solid var(--ln);overflow-x:auto}.rpl-tab{font:inherit;font-weight:600;font-size:13px;padding:8px 14px;border-radius:999px;border:1px solid transparent;background:transparent;color:var(--dim);cursor:pointer;white-space:nowrap;transition:.15s}.rpl-tab:hover{color:var(--tx);background:var(--bg2)}.rpl-tab.on{background:var(--ac);color:#fff;box-shadow:0 4px 14px rgba(79,140,255,.35)}.rpl-tab em{font-style:normal;opacity:.75;margin-left:5px;font-weight:500}'
    + '.rpl-body{flex:1;overflow:auto;padding:18px 22px 24px;display:grid;gap:14px;align-content:start}.rpl-foot{display:flex;gap:8px;justify-content:flex-end;padding:12px 22px;border-top:1px solid var(--ln)}'
    + '.rpl-warn{display:flex;gap:10px;align-items:flex-start;padding:11px 14px;border-radius:14px;background:light-dark(#fff6e0,#2a2312);border:1px solid light-dark(#f2d58a,#5b4a1b);color:light-dark(#6b4a00,#f0d58f);font-size:13px}'
    + '.rpl-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(360px,1fr));gap:12px}'
    + '.rpl-card{display:grid;grid-template-columns:auto 1fr auto;gap:4px 14px;align-items:center;padding:14px;border-radius:18px;border:1px solid var(--ln);background:var(--bg2);transition:.15s}.rpl-card:hover{border-color:color-mix(in srgb,var(--ac) 45%,var(--ln));transform:translateY(-1px);box-shadow:0 10px 30px rgba(0,0,0,.12)}.rpl-card.off{opacity:.62}'
    + '.rpl-av{grid-row:span 2;width:48px;height:48px;border-radius:15px;display:grid;place-items:center;color:#fff;font-weight:800;font-size:17px;letter-spacing:-.02em;text-shadow:0 1px 2px rgba(0,0,0,.25)}'
    + '.rpl-ttl{display:flex;gap:8px;align-items:center;flex-wrap:wrap;min-width:0}.rpl-ttl b{font-size:15px}.rpl-desc{grid-column:2/4;color:var(--dim);font-size:13px}.rpl-meta-row{grid-column:2/4;display:flex;gap:6px;flex-wrap:wrap;margin-top:2px}'
    + '.rpl-chip{display:inline-flex;align-items:center;gap:4px;padding:2px 9px;border-radius:999px;font-size:11.5px;font-weight:600;background:var(--bg3);color:var(--dim);border:1px solid var(--ln)}.rpl-chip.ps{background:light-dark(#e8f0ff,#1a2a4d);color:light-dark(#2457c5,#8fb3ff);border-color:transparent}.rpl-chip.js{background:light-dark(#fff3d6,#3a3115);color:light-dark(#8a6200,#ffd978);border-color:transparent}.rpl-chip.lic{background:light-dark(#e6f7ec,#16301f);color:light-dark(#1b7a3d,#7ee2a0);border-color:transparent}.rpl-chip.cmd{background:transparent;font-family:ui-monospace,Menlo,monospace;font-weight:500}'
    + '.rpl-act{display:flex;gap:6px;align-items:center}.rpl-btn{font:inherit;font-weight:600;font-size:13px;display:inline-flex;align-items:center;gap:6px;padding:8px 14px;border-radius:12px;border:1px solid var(--ln);background:var(--bg);color:var(--tx);cursor:pointer;transition:.15s;white-space:nowrap}.rpl-btn:hover{background:var(--bg3)}.rpl-btn:disabled{opacity:.55;cursor:default}.rpl-btn.pri{background:var(--ac);border-color:var(--ac);color:#fff;box-shadow:0 4px 14px rgba(79,140,255,.35)}.rpl-btn.pri:hover{filter:brightness(1.08)}.rpl-btn.pri:disabled{box-shadow:none;background:var(--bg3);color:var(--dim);border-color:var(--ln)}.rpl-btn.dng{color:#e5484d}.rpl-btn.dng:hover{background:rgba(229,72,77,.12)}.rpl-btn.ic{padding:8px 10px}'
    + '.rpl-sw{position:relative;width:42px;height:24px;flex:none}.rpl-sw input{position:absolute;inset:0;opacity:0;margin:0;cursor:pointer;z-index:1}.rpl-sw i{position:absolute;inset:0;border-radius:999px;background:var(--bg3);border:1px solid var(--ln);transition:.18s}.rpl-sw i::after{content:"";position:absolute;left:2px;top:2px;width:18px;height:18px;border-radius:50%;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.35);transition:.18s}.rpl-sw input:checked+i{background:var(--ac);border-color:var(--ac)}.rpl-sw input:checked+i::after{transform:translateX(18px)}'
    + '.rpl-err{grid-column:2/4;color:#e5484d;font-size:12.5px}.rpl-empty{text-align:center;color:var(--dim);padding:34px 10px;border:1.5px dashed var(--ln);border-radius:18px}.rpl-empty b{display:block;color:var(--tx);font-size:15px;margin-bottom:4px}'
    + '.rpl-h{margin:4px 0 -2px;font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:.08em;color:var(--dim)}.rpl-note{color:var(--dim);font-size:13px}'
    + '.rpl-ed{position:relative;border-radius:16px;border:1px solid var(--ln);background:light-dark(#fbfbfd,#0f1014);overflow:hidden}.rpl-ed:focus-within{border-color:var(--ac);box-shadow:0 0 0 3px color-mix(in srgb,var(--ac) 25%,transparent)}'
    + '.rpl-ed pre,.rpl-ed textarea{margin:0;padding:14px 16px 14px 56px;font:12.5px/1.6 ui-monospace,"SF Mono",Menlo,Consolas,monospace;tab-size:4;white-space:pre;border:0;width:100%;box-sizing:border-box;letter-spacing:0}.rpl-ed pre{position:absolute;inset:0;overflow:hidden;pointer-events:none;color:var(--tx)}.rpl-ed textarea{position:relative;display:block;background:transparent;color:transparent;caret-color:var(--tx);resize:none;outline:none;overflow:auto;min-height:230px}.rpl-ed textarea::selection{background:color-mix(in srgb,var(--ac) 35%,transparent);color:transparent}'
    + '.rpl-gut{position:absolute;left:0;top:0;bottom:0;width:42px;padding:14px 8px 14px 0;box-sizing:border-box;text-align:right;color:var(--dim);opacity:.55;font:12.5px/1.6 ui-monospace,"SF Mono",Menlo,monospace;background:light-dark(#f3f4f8,#14151a);border-right:1px solid var(--ln);overflow:hidden;white-space:pre;user-select:none;pointer-events:none}'
    + '.rpl-view{border-radius:16px;border:1px solid var(--ln);background:light-dark(#fbfbfd,#0f1014);overflow:auto;max-height:62vh;position:relative}.rpl-view pre{margin:0;padding:14px 16px 14px 56px;font:12.5px/1.6 ui-monospace,"SF Mono",Menlo,monospace;white-space:pre;tab-size:4;color:var(--tx)}'
    + '.rpl-c{color:light-dark(#8a909e,#6b7285);font-style:italic}.rpl-meta{color:light-dark(#b05a00,#ffb454);font-style:normal;font-weight:600}.rpl-s{color:light-dark(#18794e,#8fd694)}.rpl-i{color:light-dark(#9a3da8,#e19cf0)}.rpl-n{color:light-dark(#b25a00,#ffb26b)}.rpl-k{color:light-dark(#a626a4,#d291f0);font-weight:600}.rpl-b{color:light-dark(#b25a00,#ffb26b);font-weight:600}.rpl-f{color:light-dark(#0b5fd8,#7db5ff);font-weight:600}.rpl-fc{color:light-dark(#0b5fd8,#7db5ff)}.rpl-bi{color:light-dark(#0b7285,#6ad6e4)}.rpl-d{color:light-dark(#9a3da8,#e19cf0);font-weight:600}'
    + '.rpl-in{font:inherit;width:100%;box-sizing:border-box;padding:10px 12px;border-radius:12px;border:1px solid var(--ln);background:var(--bg2);color:var(--tx)}.rpl-in:focus{outline:none;border-color:var(--ac);box-shadow:0 0 0 3px color-mix(in srgb,var(--ac) 25%,transparent)}'
    + '.rpl-row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}.rpl-doc{padding:12px 14px;border-radius:14px;background:var(--bg2);border:1px solid var(--ln);font-size:12.5px;color:var(--dim)}.rpl-doc code{font-family:ui-monospace,Menlo,monospace;color:var(--tx)}'
    + '.rpl-toast{position:absolute;left:50%;bottom:18px;transform:translateX(-50%);padding:8px 14px;border-radius:12px;background:var(--tx);color:var(--bg);font-weight:600;font-size:13px;animation:rplPop .2s}';
  function ensureCss() { var s = document.getElementById('rpl-css'); if (!s) { s = document.createElement('style'); s.id = 'rpl-css'; document.head.appendChild(s); } if (s.textContent !== CSS) s.textContent = CSS; }
  function mk(tag, cls, html) { var n = document.createElement(tag); if (cls) n.className = cls; if (html != null) n.innerHTML = html; return n; }
  var HUES = [[217, 262], [168, 205], [338, 12], [28, 48], [262, 312], [142, 175], [195, 228], [8, 345]];
  function avatar(name) { var h = hash(name), pair = HUES[parseInt(h, 36) % HUES.length], words = String(name).split(/\s+/).filter(Boolean), ini = ((words[0] || '?')[0] + (words[1] ? words[1][0] : (words[0] || '')[1] || '')).toUpperCase(); return '<div class="rpl-av" style="background:linear-gradient(135deg,hsl(' + pair[0] + ' 80% 58%),hsl(' + pair[1] + ' 78% 52%))">' + esc(ini) + '</div>'; }
  function cmdNames(code) { var out = [], re = /(?:@command|command)\s*\(\s*(?:label\s*=\s*)?["']([^"']+)["']|label\s*:\s*["']([^"']+)["']/g, m; while ((m = re.exec(code)) && out.length < 12) out.push(m[1] || m[2]); return out; }
  function langOf(code) { return window.PluginScript && PluginScript.looksLike(code) ? 'PluginScript' : 'JavaScript'; }
  function dialog(title, body, buttons, opts) {
    ensureCss(); opts = opts || {};
    return new Promise(function (resolve) {
      var back = mk('div', 'rpl-back'), win = mk('div', 'rpl-win sm'), head = mk('div', 'rpl-head'), x = mk('button', 'rpl-x', ICON.x), bd = mk('div', 'rpl-body'), ft = mk('div', 'rpl-foot');
      var done = function (v) { back.remove(); document.removeEventListener('keydown', onKey, true); resolve(v); }, onKey = function (e) { if (e.key === 'Escape') { e.stopPropagation(); done(undefined); } };
      head.innerHTML = '<div class="rpl-grow"><h2>' + esc(title) + '</h2></div>'; x.onclick = function () { done(undefined); }; head.appendChild(x);
      if (typeof body === 'string') bd.innerHTML = body; else if (body) bd.appendChild(body);
      (buttons || []).forEach(function (b) { var n = mk('button', 'rpl-btn' + (b.primary ? ' pri' : ''), esc(b.label)); n.onclick = function () { done(b.value === undefined ? b.label : b.value); }; ft.appendChild(n); });
      win.appendChild(head); win.appendChild(bd); if (buttons && buttons.length) win.appendChild(ft); back.appendChild(win);
      back.addEventListener('mousedown', function (e) { if (e.target === back) done(undefined); });
      document.addEventListener('keydown', onKey, true); document.body.appendChild(back);
    });
  }
  R.dialog = dialog;
  /* a read-only, highlighted view of some code, with line numbers and a Copy button */
  function codeView(title, code, lang) {
    ensureCss();
    var wrap = mk('div'), box = mk('div', 'rpl-view'), gut = mk('div', 'rpl-gut'), pre = mk('pre'); pre.innerHTML = highlight(code, lang) + '\n'; var n = code.split('\n').length; gut.textContent = Array.apply(null, Array(n)).map(function (_, i) { return i + 1; }).join('\n');
    gut.style.position = 'sticky'; gut.style.float = 'left'; gut.style.height = 'auto'; gut.style.minHeight = '100%'; box.appendChild(gut); box.appendChild(pre); wrap.appendChild(box);
    var copy = mk('button', 'rpl-btn', ICON.copy + 'Copy code'); copy.onclick = function () { (navigator.clipboard ? navigator.clipboard.writeText(code) : Promise.reject()).then(function () { copy.innerHTML = ICON.check + 'Copied!'; }, function () { copy.textContent = 'Press Ctrl+C'; }); };
    var d = dialog(title, wrap, []); var wins = document.querySelectorAll('.rpl-win.sm'), w = wins[wins.length - 1]; if (w) { w.classList.remove('sm'); w.style.height = 'auto'; w.style.maxHeight = '88vh'; var ft = mk('div', 'rpl-foot'); ft.appendChild(copy); w.appendChild(ft); } return d;
  }
  R.openManager = function (app) {
    var a = apps[app]; if (!a) return; ensureCss();
    var tab = 'installed', presets = (a.host.presets && a.host.presets()) || [], examples = (a.host.examples && a.host.examples()) || [], appName = app[0].toUpperCase() + app.slice(1);
    var back = mk('div', 'rpl-back'), win = mk('div', 'rpl-win'), head = mk('div', 'rpl-head'), tabs = mk('div', 'rpl-tabs'), body = mk('div', 'rpl-body');
    var done = function () { back.remove(); document.removeEventListener('keydown', onKey, true); }, onKey = function (e) { if (e.key === 'Escape' && !document.querySelector('.rpl-back ~ .rpl-back')) { e.stopPropagation(); done(); } };
    var x = mk('button', 'rpl-x', ICON.x); x.onclick = done;
    head.innerHTML = '<div class="rpl-logo">' + ICON.puzzle + '</div><div class="rpl-grow"><h2>Plugins</h2><small>Extend ' + esc(appName) + ' with your own commands</small></div>'; head.appendChild(x);
    win.appendChild(head); win.appendChild(tabs); win.appendChild(body); back.appendChild(win);
    back.addEventListener('mousedown', function (e) { if (e.target === back) done(); }); document.addEventListener('keydown', onKey, true);
    var flash = function (m) { var t = mk('div', 'rpl-toast', esc(m)); win.appendChild(t); setTimeout(function () { t.remove(); }, 2200); };
    var trust = function (name) { return confirm('Install "' + name + '"?\n\nA plugin can do anything this app can do. Only install plugins you trust!'); };
    var warn = function () { return mk('div', 'rpl-warn', '<span>⚠</span><span>A plugin is code that runs inside ' + esc(appName) + '. It can read and change everything you can. <b>Only install plugins you trust!</b></span>'); };
    function pluginCard(p) {
      var c = mk('div', 'rpl-card' + (p.enabled === false ? ' off' : '')), t = mk('div', 'rpl-ttl'), act = mk('div', 'rpl-act'), cmds = R.commands(app).filter(function (x) { return x.plugin === p.name; });
      c.innerHTML = avatar(p.name); t.innerHTML = '<b>' + esc(p.name) + '</b><span class="rpl-chip ' + (p.lang === 'PluginScript' ? 'ps' : 'js') + '">' + esc(p.lang || langOf(p.code)) + '</span><span class="rpl-chip">v' + esc(p.version) + '</span>' + (p.license ? '<span class="rpl-chip lic">' + esc(p.license) + '</span>' : '');
      c.appendChild(t);
      var sw = mk('label', 'rpl-sw', '<input type="checkbox"' + (p.enabled !== false ? ' checked' : '') + '><i></i>'); sw.title = 'Turn on or off'; sw.firstChild.onchange = function () { R.setEnabled(app, p.id, sw.firstChild.checked); draw(); };
      var vw = mk('button', 'rpl-btn ic', ICON.code + '<span>Code</span>'); vw.onclick = function () { codeView(p.name, p.code, p.lang || langOf(p.code)); };
      var rm = mk('button', 'rpl-btn dng ic', ICON.trash); rm.title = 'Remove'; rm.onclick = function () { if (confirm('Remove the plugin ' + p.name + '?')) { R.remove(app, p.id); draw(); } };
      act.appendChild(vw); act.appendChild(rm); act.appendChild(sw); c.appendChild(act);
      if (p.description) c.appendChild(mk('div', 'rpl-desc', esc(p.description) + (p.author ? ' <span style="opacity:.7">· by ' + esc(p.author) + '</span>' : '')));
      if (p.error) c.appendChild(mk('div', 'rpl-err', 'Problem: ' + esc(p.error)));
      else if (cmds.length) c.appendChild(mk('div', 'rpl-meta-row', cmds.slice(0, 8).map(function (x) { return '<span class="rpl-chip cmd">' + esc(x.label) + '</span>'; }).join('') + (cmds.length > 8 ? '<span class="rpl-chip">+' + (cmds.length - 8) + ' more</span>' : '')));
      return c;
    }
    function offerCard(e, kind) {
      var have = a.list.some(function (x) { return x.name === e.name; }), c = mk('div', 'rpl-card'), t = mk('div', 'rpl-ttl'), meta = readMeta(e.code), lang = langOf(e.code);
      c.innerHTML = avatar(e.name); t.innerHTML = '<b>' + esc(e.name) + '</b><span class="rpl-chip ' + (lang === 'PluginScript' ? 'ps' : 'js') + '">' + esc(lang) + '</span>' + (e.tag ? '<span class="rpl-chip">' + esc(e.tag) + '</span>' : '') + (meta.license ? '<span class="rpl-chip lic">' + esc(meta.license) + '</span>' : ''); c.appendChild(t);
      var act = mk('div', 'rpl-act'), vw = mk('button', 'rpl-btn ic', ICON.code + '<span>Code</span>'), add = mk('button', 'rpl-btn' + (have ? '' : ' pri'), have ? ICON.check + 'Added' : ICON.plus + 'Add');
      vw.onclick = function () { codeView(e.name, e.code, lang); }; add.disabled = have; add.onclick = function () { try { R.install(app, e.code, e.name); flash(e.name + ' added!'); draw(); } catch (er) { alert(er.message); } };
      act.appendChild(vw); act.appendChild(add); c.appendChild(act); c.appendChild(mk('div', 'rpl-desc', esc(e.about || '')));
      var names = cmdNames(e.code); if (names.length) c.appendChild(mk('div', 'rpl-meta-row', names.slice(0, 6).map(function (n) { return '<span class="rpl-chip cmd">' + esc(n) + '</span>'; }).join('') + (names.length > 6 ? '<span class="rpl-chip">+' + (names.length - 6) + '</span>' : '')));
      return c;
    }
    function addTab() {
      var box = mk('div'), ed = mk('div', 'rpl-ed'), gut = mk('div', 'rpl-gut'), pre = mk('pre'), ta = mk('textarea');
      ta.spellcheck = false; ta.setAttribute('wrap', 'off'); ta.placeholder = '# ==Plugin==\n# @name My plugin\n# @description What it does\n# @version 1.0\n# @license = Unlicense\n# ==/Plugin==\n\nhelping ' + (APP_NAMES[app] || 'Writeout') + '\n\n@command("Say hi")\ndef say_hi():\n    toast("Hi from my plugin!")\n';
      var sync = function () { var v = ta.value, lang = langOf(v); pre.innerHTML = highlight(v, lang) + '\n'; var n = Math.max(v.split('\n').length, 14); gut.textContent = Array.apply(null, Array(n)).map(function (_, i) { return i + 1; }).join('\n'); pre.scrollTop = ta.scrollTop; pre.scrollLeft = ta.scrollLeft; gut.scrollTop = ta.scrollTop; lg.textContent = v.trim() ? langOf(v) : 'PluginScript or JavaScript'; };
      var lg = mk('span', 'rpl-chip ps', 'PluginScript or JavaScript');
      ta.addEventListener('input', sync); ta.addEventListener('scroll', function () { pre.scrollTop = ta.scrollTop; pre.scrollLeft = ta.scrollLeft; gut.scrollTop = ta.scrollTop; });
      ta.addEventListener('keydown', function (e) { if (e.key === 'Tab') { e.preventDefault(); var s = ta.selectionStart; ta.value = ta.value.slice(0, s) + '    ' + ta.value.slice(ta.selectionEnd); ta.selectionStart = ta.selectionEnd = s + 4; sync(); } });
      ed.appendChild(pre); ed.appendChild(gut); ed.appendChild(ta); box.appendChild(ed); sync();
      var r1 = mk('div', 'rpl-row'), inst = mk('button', 'rpl-btn pri', ICON.plus + 'Install this plugin'), pick = mk('button', 'rpl-btn', ICON.up + 'Pick a file'), file = mk('input'); file.type = 'file'; file.accept = '.js,.ps,.txt,text/javascript,text/plain'; file.style.display = 'none';
      inst.onclick = function () { try { var code = ta.value, nm = readMeta(code).name || 'Plugin'; if (!trust(nm)) return; R.install(app, code, nm); ta.value = ''; sync(); flash('Installed ' + nm + '!'); tab = 'installed'; draw(); } catch (e) { alert(e.message); } };
      file.onchange = function () { var f = file.files[0]; file.value = ''; if (!f) return; var fr = new FileReader(); fr.onload = function () { ta.value = String(fr.result); sync(); flash('Loaded ' + f.name + '. Press Install when you are ready!'); }; fr.readAsText(f); }; pick.onclick = function () { file.click(); };
      r1.appendChild(inst); r1.appendChild(pick); r1.appendChild(file); r1.appendChild(lg);
      var url = mk('input', 'rpl-in'); url.type = 'text'; url.placeholder = 'https://example.com/my-plugin.js (the site has to allow it)';
      var r2 = mk('div', 'rpl-row'), fu = mk('button', 'rpl-btn', ICON.link + 'Load from this address');
      fu.onclick = function () { var u = url.value.trim(); if (!/^https:\/\//i.test(u)) return alert('Use an https:// address'); fetch(u).then(function (r) { if (!r.ok) throw new Error('That address answered ' + r.status); return r.text(); }).then(function (t) { ta.value = t; sync(); url.value = ''; flash('Loaded! Read it, then press Install.'); }).catch(function (e) { alert('Could not get that plugin: ' + e.message); }); };
      r2.appendChild(url); r2.appendChild(fu); r2.firstChild.style.flex = '1';
      var frag = mk('div', 'rpl-body'); frag.style.padding = '0'; frag.appendChild(warn()); frag.appendChild(mk('div', 'rpl-h', 'Write or paste a plugin')); frag.appendChild(box); frag.appendChild(r1); frag.appendChild(mk('div', 'rpl-h', 'Or load one')); frag.appendChild(r2);
      var doc = a.host.docs ? a.host.docs() : ''; frag.appendChild(mk('div', 'rpl-doc', '<b>PluginScript</b> is a Python-like language. Start your plugin with a header like <code># @license = Unlicense</code>.' + (doc ? '<br><br>' + esc(doc) : '')));
      return frag;
    }
    function draw() {
      tabs.innerHTML = ''; var defs = [['installed', 'Installed', a.list.length], ['presets', 'Presets', presets.length], ['examples', 'Small examples', examples.length], ['add', 'Add a plugin', null]];
      defs.forEach(function (d) { if ((d[0] === 'presets' || d[0] === 'examples') && !d[2]) return; var b = mk('button', 'rpl-tab' + (tab === d[0] ? ' on' : ''), esc(d[1]) + (d[2] != null ? '<em>' + d[2] + '</em>' : '')); b.onclick = function () { tab = d[0]; draw(); }; tabs.appendChild(b); });
      body.innerHTML = '';
      if (tab === 'installed') {
        body.appendChild(warn());
        if (!a.list.length) { var em = mk('div', 'rpl-empty', '<b>No plugins yet</b>Add a ready-made preset, or write your own!'); var go = mk('button', 'rpl-btn pri', ICON.plus + 'Browse presets'); go.style.marginTop = '12px'; go.onclick = function () { tab = presets.length ? 'presets' : 'add'; draw(); }; em.appendChild(go); body.appendChild(em); }
        else { var g = mk('div', 'rpl-grid'); a.list.forEach(function (p) { g.appendChild(pluginCard(p)); }); body.appendChild(g); }
      } else if (tab === 'presets' || tab === 'examples') {
        body.appendChild(mk('div', 'rpl-note', tab === 'presets' ? 'Ready-made plugin bundles written in PluginScript. Press <b>Code</b> to read how one works before you add it!' : 'Tiny plugins that show how the pieces fit together.'));
        var g2 = mk('div', 'rpl-grid'); (tab === 'presets' ? presets : examples).forEach(function (e) { g2.appendChild(offerCard(e, tab)); }); body.appendChild(g2);
      } else body.appendChild(addTab());
    }
    R.onChange(app, function () { if (document.body.contains(back) && tab === 'installed') { var st = body.scrollTop; draw(); body.scrollTop = st; } });
    document.body.appendChild(back); draw();
  };
  /* a simple menu a host can use to show the commands of the plugins */
  R.commandMenu = function (app, anchor) {
    var cmds = R.commands(app); ensureCss();
    var items = cmds.map(function (c) { return { label: c.label, hint: c.plugin, run: function () { R.runCommand(app, c.id); } }; });
    items.push({ label: 'Manage plugins…', hint: '', run: function () { R.openManager(app); } });
    return items;
  };
})();
