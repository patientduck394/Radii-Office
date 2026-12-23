/* NextScript: a Python-like language for making websites. Uncopyright.
   One .ns file holds the page, its styles (NWSS), its custom Keydown styles and its logic.
   NS.compile(source) -> { ok, errors, title, program, css }, and NS.page(result, libs) -> a whole single-file website.
   How it works: the page: blocks are rewritten into Wython functions that build the screen, and everything is translated to JavaScript by WY. */
(function (root) {
  'use strict';
  var CONTAINERS = { box: 1, row: 1, column: 1, card: 1, grid: 1, header: 1, footer: 1, nav: 1, list: 1, group: 1 };
  var LEAVES = { title: 1, heading: 1, text: 1, button: 1, link: 1, image: 1, input: 1, textarea: 1, checkbox: 1, slider: 1, select: 1, keydown: 1, divider: 1, spacer: 1, badge: 1, progress: 1, quote: 1, code: 1, item: 1 };
  var BOUND = { input: 1, textarea: 1, checkbox: 1, slider: 1, select: 1 };
  var fail = function (line, msg) { var e = new Error(msg); e.line = line; throw e; };

  // ----- reading: lines with their indent; strings and brackets may run over several lines; style, keystyle and keydown blocks stay raw -----
  function scan(text, st) {
    for (var i = 0; i < text.length; i++) {
      var c = text[i];
      if (st.q) { if (c === '\\') { i++; continue; } if (st.triple ? text.substr(i, 3) === st.q + st.q + st.q : c === st.q) { if (st.triple) i += 2; st.q = ''; } continue; }
      if (c === '#') return text.slice(0, i);
      if (c === '"' || c === "'") { st.q = c; st.triple = text.substr(i, 3) === c + c + c; if (st.triple) i += 2; continue; }
      if (c === '(' || c === '[' || c === '{') st.depth++; else if (c === ')' || c === ']' || c === '}') st.depth--;
    }
    if (st.q && !st.triple) st.q = '';
    return text;
  }
  var indentOf = function (l) { var m = /^[ \t]*/.exec(l)[0]; return m.replace(/\t/g, '    ').length; };
  function read(src) {
    var lines = String(src).replace(/\r\n?/g, '\n').split('\n'), top = { indent: -1, kids: [] }, stack = [top];
    for (var i = 0; i < lines.length; i++) {
      var first = lines[i];
      if (!first.trim() || first.trim()[0] === '#') continue;
      var ind = indentOf(first), st = { q: '', triple: false, depth: 0 }, start = i, parts = [scan(first.replace(/^[ \t]+/, ''), st)];
      while ((st.q || st.depth > 0) && i + 1 < lines.length) parts.push(scan(lines[++i], st));
      if (st.q) fail(start + 1, 'A string is never closed');
      var node = { indent: ind, text: parts.join('\n').replace(/\s+$/, ''), line: start + 1, kids: [] };
      if (/^(style:|keystyle\s.*:|keydown(\.[\w-]+)*\s*:)$/.test(node.text)) {
        var raw = [], min = 1e9;
        while (i + 1 < lines.length && (!lines[i + 1].trim() || indentOf(lines[i + 1]) > ind)) { var l = lines[++i].replace(/\t/g, '    '); raw.push(l); if (l.trim()) min = Math.min(min, indentOf(l)); }
        while (raw.length && !raw[raw.length - 1].trim()) raw.pop();
        node.raw = raw.map(function (l) { return l.slice(min === 1e9 ? 0 : min); }).join('\n');
      }
      while (stack[stack.length - 1].indent >= ind) stack.pop();
      stack[stack.length - 1].kids.push(node); stack.push(node);
    }
    return top.kids;
  }
  function splitArgs(s, line) {
    var out = [], cur = '', depth = 0, q = '', triple = false;
    for (var i = 0; i < s.length; i++) {
      var c = s[i];
      if (q) { cur += c; if (c === '\\') { cur += s[++i] || ''; continue; } if (triple ? s.substr(i, 3) === q + q + q : c === q) { if (triple) { cur += q + q; i += 2; } q = ''; } continue; }
      if (c === '"' || c === "'") { q = c; triple = s.substr(i, 3) === c + c + c; cur += triple ? c + c + c : c; if (triple) i += 2; continue; }
      if ('([{'.indexOf(c) >= 0) depth++; if (')]}'.indexOf(c) >= 0) depth--;
      if (c === ',' && !depth) { out.push(cur.trim()); cur = ''; continue; }
      cur += c;
    }
    if (cur.trim()) out.push(cur.trim());
    return out;
  }
  function element(text) {
    var m = /^([a-z]+)((?:\.[A-Za-z0-9_-]+)*)([\s\S]*)$/.exec(text);
    if (!m || !(CONTAINERS[m[1]] || LEAVES[m[1]])) return null;
    var rest = m[3], block = /:\s*$/.test(rest);
    if (rest && !/^[\s:]/.test(rest)) return null;                 // list(x), text+=1 and friends are code
    if (block) rest = rest.replace(/:\s*$/, '');
    rest = rest.trim();
    if (/^([-+*\/%]?=)(?!=)|^\(|^\[\s*[\w'"]*\s*\]\s*=/.test(rest)) return null;
    return { kind: m[1], cls: m[2] ? m[2].slice(1).split('.') : [], rest: rest, block: block };
  }

  // ----- writing Wython -----
  function compile(src) {
    var res = { ok: false, errors: [], title: 'My NextScript site', program: null, css: '' };
    try {
      var nodes = read(src), py = [], map = [], styleText = '', keys = [], pages = [], saved = [], handlers = 0;
      var put = function (ind, text, line) { String(text).split('\n').forEach(function (t, k) { py.push((k ? '' : new Array(ind + 1).join('    ')) + t); map.push(line + k); }); };
      var plain = function (node, ind) { put(ind, node.text, node.line); node.kids.forEach(function (k) { plain(k, ind + 1); }); };
      var ui = function (list, ind, loops) {
        list.forEach(function (n) {
          var t = n.text, ctl = /^(if|elif|for|while)\s[\s\S]*:$|^else\s*:$/.exec(t);
          if (ctl) {
            put(ind, t, n.line);
            var f = /^for\s+([\s\S]+?)\s+in\s/.exec(t), more = f ? f[1].replace(/[()\s]/g, '').split(',') : [];
            if (n.kids.length) ui(n.kids, ind + 1, loops.concat(more)); else put(ind + 1, 'pass', n.line);
            return;
          }
          var el = element(t);
          if (!el) { if (!n.kids.length && /^[A-Za-z_]\w*(\s+["'\d]|\s*$)/.test(t) && !/^(pass|break|continue|return)\b/.test(t)) fail(n.line, 'I do not know "' + t.split(/\s/)[0] + '" as something to show'); if (n.kids.length) fail(n.line, 'I do not know "' + t.split(/[\s(:.]/)[0] + '" as something to show'); put(ind, t, n.line); return; }
          var pos = [], kw = [], bind = 'None';
          var rest = el.rest, named = BOUND[el.kind] && /^([A-Za-z_]\w*)(?:\s*,\s*|\s+(?![=(\[.])|$)([\s\S]*)$/.exec(rest);
          if (named) { pos.push(named[1]); rest = named[2]; }
          splitArgs(rest, n.line).forEach(function (a) { var k = /^([A-Za-z_]\w*)\s*=(?!=)\s*([\s\S]+)$/.exec(a); if (k) kw.push('"' + k[1] + '": ' + k[2]); else pos.push(a); });
          if (BOUND[el.kind]) {
            var v = pos.shift();
            if (!v || !/^[A-Za-z_]\w*$/.test(v)) fail(n.line, el.kind + ' needs the name of a value first, like: ' + el.kind + ' name');
            bind = '"' + v + '"';
          }
          var cls = JSON.stringify(el.cls), args = '[' + pos.join(', ') + ']', opts = '{' + kw.join(', ') + '}';
          if (n.raw !== undefined) { put(ind, '__el("keydown", ' + cls + ', [' + JSON.stringify(n.raw) + '], {"fill": True}, None, None)', n.line); return; }
          if (CONTAINERS[el.kind]) {
            put(ind, '__open("' + el.kind + '", ' + cls + ', ' + args + ', ' + opts + ')', n.line);
            ui(n.kids, ind, loops);
            put(ind, '__close()', n.line);
            return;
          }
          var handler = 'None';
          if (el.kind === 'button' && n.kids.length) {
            var mk = '__mk' + (++handlers), params = loops.join(', ');
            put(ind, 'def ' + mk + '(' + params + '):', n.line);
            put(ind + 1, 'async def __h():', n.line);
            n.kids.forEach(function (k) { plain(k, ind + 2); });
            put(ind + 1, 'return __h', n.line);
            handler = mk + '(' + params + ')';
          } else if (n.kids.length) fail(n.line, el.kind + ' cannot have things inside it');
          put(ind, '__el("' + el.kind + '", ' + cls + ', ' + args + ', ' + opts + ', ' + handler + ', ' + bind + ')', n.line);
        });
      };
      var after = [], timers = 0;
      nodes.forEach(function (n) {
        var t = n.text, m;
        if ((m = /^app\s+(["'])(.*)\1$/.exec(t))) { res.title = m[2]; return; }
        if (t === 'style:') { styleText += n.raw + '\n'; return; }
        if ((m = /^keystyle\s+([A-Za-z][\w-]*)\s+(["'])([^"'\n]{1,12})\2(?:\s+(["'])([^"'\n]{1,12})\4)?\s*:$/.exec(t))) {
          var name = m[1].toLowerCase(); keys.push({ opener: m[3], closer: m[5] || m[3], cls: name });
          styleText += '.' + name + ':\n' + n.raw.split('\n').map(function (l) { return '    ' + l; }).join('\n') + '\n'; return;
        }
        if (/^keystyle\b/.test(t)) fail(n.line, 'A custom Keydown style looks like: keystyle fire "!!":');
        if ((m = /^page(?:\s+(["'])([\w-]+)\1)?\s*:$/.exec(t))) {
          var pn = m[2] || 'home', fnName = '__page_' + pages.length;
          put(0, 'def ' + fnName + '():', n.line);
          if (n.kids.length) ui(n.kids, 1, []); else put(1, 'pass', n.line);
          pages.push(pn); after.push(['__route(' + JSON.stringify(pn) + ', ' + fnName + ')', n.line]); return;
        }
        if ((m = /^every\s+(\d+(?:\.\d+)?)\s*(ms|s)\s*:$/.exec(t)) || /^on\s+start\s*:$/.test(t)) {
          var tn = '__t' + (++timers);
          put(0, 'async def ' + tn + '():', n.line); n.kids.forEach(function (k) { plain(k, 1); }); if (!n.kids.length) put(1, 'pass', n.line);
          after.push([m ? '__every(' + (m[2] === 's' ? m[1] * 1000 : +m[1]) + ', ' + tn + ')' : '__start(' + tn + ')', n.line]); return;
        }
        if ((m = /^(state|saved)\s+([A-Za-z_]\w*)\s*=\s*([\s\S]+)$/.exec(t))) {
          if (/^(new|delete|var|let|const|function|this|typeof|void|switch|case|default|catch|finally|throw|return|class|extends|super|export|import|in|of|instanceof|yield|await|static|enum|S|B)$/.test(m[2])) fail(n.line, '"' + m[2] + '" is a word the browser keeps for itself, so pick another name');
          put(0, m[1] === 'saved' ? m[2] + ' = __load("' + m[2] + '", ' + m[3] + ')' : m[2] + ' = ' + m[3], n.line);
          if (m[1] === 'saved') saved.push(m[2]); return;
        }
        plain(n, 0);
      });
      if (!pages.length) fail(1, 'Your site needs a "page:" block');
      after.forEach(function (a) { put(0, a[0], a[1]); });
      var sheet = root.NWSS.compile(styleText);
      sheet.problems.forEach(function (p) { res.errors.push('Style: ' + p.replace(/^Line \d+: /, '')); });
      var js;
      try { js = root.WY.compile(py.join('\n'), {}).js; } catch (e) { e.line = map[(e.line || 1) - 1]; throw e; }
      res.css = sheet.css; res.program = { js: js, pages: pages, saved: saved, keys: keys, title: res.title }; res.python = py.join('\n'); res.ok = true;
    } catch (e) { res.errors.push((e.line ? 'Line ' + e.line + ': ' : '') + e.message); }
    return res;
  }

  var BASE = [
    'html,body{margin:0;background:#101418;color:#e8eef2;font:16px/1.55 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}',
    '.nw-site{min-height:100vh}.nw-page{max-width:760px;margin:0 auto;padding:28px 20px 60px;display:flex;flex-direction:column;gap:12px}',
    '.nw-site .c-row{display:flex;gap:10px;flex-wrap:wrap;align-items:center}.nw-site .c-column,.nw-site .c-box,.nw-site .c-group{display:flex;flex-direction:column;gap:10px}',
    '.nw-site .c-grid{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(200px,1fr))}.nw-site .c-card{background:#182028;border:1px solid #26323d;border-radius:14px;padding:16px;display:flex;flex-direction:column;gap:10px}',
    '.nw-site .c-title{font-size:2.2em;margin:0}.nw-site .c-heading{font-size:1.35em;margin:6px 0 0}.nw-site .c-text{margin:0}',
    '.nw-site .c-button{font:inherit;font-weight:600;background:#4f9cf9;color:#06121f;border:0;border-radius:10px;padding:8px 16px;cursor:pointer;align-self:flex-start}.nw-site .c-button:active{transform:scale(.97)}',
    '.nw-site .c-input,.nw-site .c-textarea,.nw-site .c-select{font:inherit;background:#0b0f13;color:inherit;border:1px solid #2d3a46;border-radius:10px;padding:8px 12px}.nw-site .c-checkbox{display:flex;gap:8px;align-items:center}',
    '.nw-site .c-badge{display:inline-block;background:#26323d;border-radius:99px;padding:2px 10px;font-size:.85em;align-self:flex-start}.nw-site .c-divider{border:0;border-top:1px solid #2d3a46;width:100%}.nw-site .c-spacer{height:20px}',
    '.nw-site .c-image{max-width:100%;border-radius:12px}.nw-site .c-link{color:#7cc4ff}.nw-site .c-quote{border-left:4px solid #4f9cf9;margin:0;padding:2px 14px}.nw-site .c-code{background:#0b0f13;border-radius:10px;padding:12px;overflow:auto}',
    '.nw-site .c-keydown blockquote{color:inherit!important}.nw-site .nw-head{display:flex;gap:14px;align-items:center}.ns-error{background:#3a1417;border:1px solid #a33;color:#ffd7d7;border-radius:10px;padding:10px 14px;white-space:pre-wrap}',
  ].join('\n');
  var safeJs = function (s) { return String(s).replace(/<\/(script)/gi, '<\\/$1').replace(/<!--/g, '<\\!--'); };
  var html = function (s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
  // libs: { wyruntime, keydown, run } as source text
  function page(res, libs) {
    return '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">\n<title>' + html(res.title) + '</title>\n<!-- Made with NextScript -->\n<style>\n' + BASE + '\n' + res.css.replace(/<\/style/gi, '') + '</style></head>\n<body><div class="nw-site"><main class="nw-page" id="ns"></main></div>\n' +
      [libs.wyruntime, libs.keydown, libs.run, 'NSRUN(' + JSON.stringify(res.program) + ');'].map(function (s) { return '<script>\n' + safeJs(s) + '\n</script>'; }).join('\n') + '\n</body></html>\n';
  }
  root.NS = { compile: compile, page: page, version: 1 };
})(typeof window !== 'undefined' ? window : globalThis);
