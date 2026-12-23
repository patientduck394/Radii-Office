/* NWML: the page language of Nextweb. It looks like YAML but needs less: no dashes in front of components, the same key can repeat,
   "if" and "for" are real blocks, and a bare word on a line is a switch that turns something on. Example:

     title: Counter
     state:
       count: 0
     script: counter.wy
     body:
       heading: Count is {count}
       row:
         button: Add one
           on click: count += 1
       if count > 5:
         text: That is a lot!

   NWML.parse(text) gives the same page object the renderer has always drawn (title, state, body, ...).
   NWML.tree(text) is the shared line reader that NWSS (styles) uses as well. Uncopyright. */
(function (root) {
  'use strict';
  function Err(msg, line) { var e = new Error(msg); e.line = line; return e; }
  var Y = function () { return root.NextYAML; };

  // ----- one node per line, children by indentation -----
  function tree(text) {
    var raw = String(text == null ? '' : text).replace(/\r\n?/g, '\n').split('\n'), lines = [];
    raw.forEach(function (ln, i) {
      if (/\t/.test(ln.match(/^\s*/)[0])) throw Err('Use spaces to indent, not tabs', i + 1);
      var trimmed = ln.trim();
      if (!trimmed) { lines.push({ blank: true, line: i + 1, indent: 0, raw: '' }); return; }
      lines.push({ line: i + 1, indent: ln.length - ln.replace(/^ +/, '').length, text: trimmed, raw: ln, comment: trimmed.charAt(0) === '#' });
    });
    var real = lines.filter(function (l) { return !l.blank && !l.comment; });
    // the raw lines under each node (code blocks and "|" text are read from these)
    lines.forEach(function (l, i) {
      if (l.blank || l.comment) return;
      var sub = [], last = -1;
      for (var j = i + 1; j < lines.length; j++) {
        var m = lines[j]; if (m.blank) { sub.push(m); continue; }
        if (m.indent <= l.indent) break; sub.push(m); last = sub.length;
      }
      l.rawLines = sub.slice(0, last < 0 ? 0 : last);
    });
    var root0 = { children: [], indent: -1 }, stack = [root0];
    real.forEach(function (l) {
      var n = { line: l.line, indent: l.indent, text: l.text, rawLines: l.rawLines, children: [] };
      parseKV(n);
      while (stack.length > 1 && stack[stack.length - 1].indent >= n.indent) stack.pop();
      var parent = stack[stack.length - 1];
      if (parent !== root0 && parent.block) return;   // inside a "|" block: the parent reads its own raw lines
      parent.children.push(n); stack.push(n);
    });
    return root0.children;
  }
  // "key: value" | "key:" | "- item" | "word" (a switch) | "if x:" | "for a in b:" | "else:"
  function stripComment(s) { return s.replace(/\s+#(\s.*)?$/, ''); }
  function parseKV(n) {
    var t = n.text, m;
    if ((m = /^-\s+(.*)$/.exec(t)) || t === '-') { n.dash = true; n.valText = m ? stripComment(m[1]) : ''; n.val = n.valText; return; }
    if ((m = /^(if|elif)\s+(.+?)\s*:$/.exec(t))) { n.directive = m[1]; n.cond = stripComment(m[2]); return; }
    if ((m = /^for\s+(.+?)\s*:$/.exec(t))) { n.directive = 'for'; n.cond = m[1]; return; }
    if (/^else\s*:$/.test(t)) { n.directive = 'else'; return; }
    m = /^([A-Za-z_][A-Za-z0-9_ ]*?)\s*:(?:\s+(.*))?$/.exec(t);
    if (m) {
      n.key = m[1].trim(); var v = m[2] == null ? null : m[2];
      if (v !== null && /^[|>][+-]?\s*(#.*)?$/.test(v)) { n.block = v.charAt(0); n.val = null; n.valText = null; return; }
      n.valText = v === null ? null : stripComment(v); n.val = n.valText; return;
    }
    if (/:$/.test(t)) { n.key = t.slice(0, -1).trim(); n.valText = null; n.val = null; return; }
    n.key = t; n.flag = true;
  }
  // the lines of a block, with the extra indent taken off
  function blockText(n, fold) {
    var ls = n.rawLines || []; if (!ls.length) return '';
    var min = 1e9; ls.forEach(function (l) { if (!l.blank && l.indent < min) min = l.indent; });
    var out = ls.map(function (l) { return l.blank ? '' : l.raw.slice(min); });
    return fold ? out.join(' ').replace(/\s+/g, ' ').trim() : out.join('\n');
  }
  var norm = function (k) { return String(k).trim().toLowerCase().replace(/\s+/g, '_'); };

  // ----- plain values -----
  function scalar(text, line) {
    var s = String(text).trim(); if (s === '') return '';
    var Yaml = Y(); if (!Yaml) return s;
    try { var o = Yaml.parse('v: ' + s); return o && o.v !== undefined ? o.v : s; } catch (e) { return s; }
  }
  function data(n) {   // a node read as data: list, map or single value
    if (n.block) return blockText(n, n.block === '>');
    var kids = n.children;
    if (kids.length && kids.every(function (k) { return k.dash; })) return kids.map(function (k) { return dashData(k); });
    if (kids.length) { var o = {}; kids.forEach(function (k) { if (k.dash) throw Err('A list item here does not fit: put "- " items together under one name', k.line); o[norm(k.key || k.text)] = k.flag ? true : data(k); }); return o; }
    return n.valText == null ? null : scalar(n.valText);
  }
  function dashData(k) {
    var m = /^([A-Za-z_][A-Za-z0-9_ ]*?)\s*:(?:\s+(.*))?$/.exec(k.valText || '');
    if (m && !/^[\[{"']/.test(k.valText)) { var o = {}; o[norm(m[1])] = m[2] == null ? (k.children.length ? data({ children: k.children, rawLines: [] }) : null) : scalar(stripComment(m[2])); k.children.forEach(function (c) { o[norm(c.key || c.text)] = c.flag ? true : data(c); }); return o; }
    return scalar(k.valText || '');
  }

  // ----- components -----
  var COMP = { heading: 'text', text: 'text', button: 'text', link: 'text', image: 'src', icon: 'name', input: 'label', textarea: 'label', checkbox: 'label', select: 'label', slider: 'label', row: null, column: null, card: 'title', grid: null, box: null, group: null, list: null, table: null, divider: null, spacer: 'size', badge: 'text', chip: 'text', keydown: 'text', code: 'text', quote: 'text', progress: 'value' };
  var CONTAINER = { row: 1, column: 1, card: 1, grid: 1, box: 1, group: 1 };
  var TEXTY = { id: 1, 'class': 1, text: 1, label: 1, title: 1, placeholder: 1, alt: 1, to: 1, src: 1 };
  var CODE = function (k) { return /^on_/.test(k) || k === 'script_code'; };
  var RAWEXPR = { 'if': 1, 'for': 1, bind: 1, value: 1, items: 1, rows: 1, options: 1 };
  function kidText(n) { return n.block ? blockText(n, n.block === '>') : n.valText; }

  function propValue(n, key) {
    if (n.flag) return true;
    if (CODE(key)) return n.block || (n.valText == null && n.children.length) ? blockText(n, false) : (n.valText || '');
    if (key === 'style') { var st = {}; n.children.forEach(function (k) { st[norm(k.key || k.text)] = k.flag ? true : scalar(k.valText); }); return st; }
    if (n.block) return blockText(n, n.block === '>');
    if (n.children.length) return data(n);
    if (n.valText == null) return null;
    if (TEXTY[key] || RAWEXPR[key]) return n.valText;
    return scalar(n.valText);
  }
  function rowOf(k) {
    var t = k.valText || ''; if (/^\[/.test(t)) { var v = scalar(t); if (Array.isArray(v)) return v; }
    return t.split(',').map(function (x) { return scalar(x); });
  }
  function compOne(n) {
    var type = n.key, props = {};
    if (n.val != null && !n.flag && n.valText !== '' && COMP[type] !== null) props[COMP[type]] = (type === 'spacer' ? scalar(n.valText) : n.valText);
    else if (n.val != null && n.valText !== '' && COMP[type] === null && type !== 'divider' && type !== 'table' && type !== 'list' && !CONTAINER[type]) props.text = n.valText;
    if (n.block && COMP[type]) props[COMP[type] || 'text'] = blockText(n, n.block === '>');
    var kids = [], dashes = [];
    n.children.forEach(function (c) {
      if (c.dash) { dashes.push(c); return; }
      if (CONTAINER[type] && (c.directive || (c.key && COMP[c.key] !== undefined && !c.flag))) { kids.push(c); return; }
      if (c.directive) throw Err('"' + c.text + '" can only be used inside body or inside a row, column, card, grid, box or group', c.line);
      if (c.flag && !CODE(norm(c.key)) && COMP[c.key] !== undefined && CONTAINER[type]) { kids.push(c); return; }
      var key = norm(c.key); if (CODE(key) || key === 'on_load') { props[key] = propValue(c, key); return; }
      props[key] = propValue(c, key);
    });
    if (dashes.length) {
      var prop = type === 'list' ? 'items' : type === 'select' ? 'options' : type === 'table' ? 'rows' : null;
      if (!prop) throw Err('"- " items belong to a list, a table or a select', dashes[0].line);
      props[prop] = type === 'table' ? dashes.map(rowOf) : dashes.map(function (d) { return d.children.length || /^[A-Za-z_][\w ]*:\s/.test(d.valText) ? dashData(d) : scalar(d.valText); });
    }
    if (CONTAINER[type]) props.children = comps(kids, true);
    var o = {}; o[type] = props; return o;
  }
  function andc(a, b) { return a ? '(' + a + ') and (' + b + ')' : b; }
  function comps(nodes, inContainer) {
    var out = [], lastIf = null;
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i];
      if (n.dash) throw Err('A line starting with "-" is a list item, but this is a place for components', n.line);
      if (n.directive === 'if' || n.directive === 'elif' || n.directive === 'else') {
        var cond, nots = '';
        if (n.directive === 'if') { cond = n.cond; lastIf = [n.cond]; }
        else {
          if (!lastIf) throw Err('"' + n.directive + '" needs an "if" block right before it', n.line);
          nots = lastIf.map(function (c) { return 'not (' + c + ')'; }).join(' and ');
          if (n.directive === 'elif') { cond = '(' + n.cond + ') and ' + nots; lastIf.push(n.cond); } else { cond = nots; lastIf = null; }
        }
        comps(n.children, true).forEach(function (k) { var t = Object.keys(k)[0]; k[t]['if'] = andc(k[t]['if'], cond); out.push(k); });
        continue;
      }
      lastIf = null;
      if (n.directive === 'for') {
        var kids = comps(n.children, true);
        if (kids.length === 1 && !kids[0][Object.keys(kids[0])[0]]['for']) { kids[0][Object.keys(kids[0])[0]]['for'] = n.cond; out.push(kids[0]); }
        else out.push({ group: { 'for': n.cond, children: kids } });
        continue;
      }
      if (COMP[n.key] === undefined) throw Err('I do not know the component "' + n.key + '". Try one of: ' + Object.keys(COMP).join(', '), n.line);
      out.push(compOne(n));
    }
    return out;
  }

  // ----- keydown: custom styles. Each "style:" is an opener, optional closer and a class; "for" and "if" blocks can make them from lists -----
  function kdStyle(n) {
    var o = { opener: n.valText == null ? '' : n.valText };
    n.children.forEach(function (c) { var k = norm(c.key || c.text); if (k === 'closer' || k === 'class' || k === 'opener') o[k] = c.valText == null ? '' : c.valText; else if (k === 'cls') o['class'] = c.valText == null ? '' : c.valText; else throw Err('A style has an opener, a closer and a class, not "' + c.key + '"', c.line); });
    if (o.opener === '') throw Err('A style needs an opener, like: style: ==', n.line);
    if (!o['class']) throw Err('A style needs a class, like:   class: highlight', n.line);
    return { style: o };
  }
  function kdItems(nodes) {
    var out = [], lastIf = null;
    nodes.forEach(function (n) {
      if (n.dash) throw Err('Write styles as "style: opener" with the closer and class under it', n.line);
      if (n.directive === 'if' || n.directive === 'elif' || n.directive === 'else') {
        var cond, nots = '';
        if (n.directive === 'if') { cond = n.cond; lastIf = [n.cond]; }
        else { if (!lastIf) throw Err('"' + n.directive + '" needs an "if" block right before it', n.line); nots = lastIf.map(function (c) { return 'not (' + c + ')'; }).join(' and '); if (n.directive === 'elif') { cond = '(' + n.cond + ') and ' + nots; lastIf.push(n.cond); } else { cond = nots; lastIf = null; } }
        out.push({ 'if': cond, children: kdItems(n.children) }); return;
      }
      lastIf = null;
      if (n.directive === 'for') { out.push({ 'for': n.cond, children: kdItems(n.children) }); return; }
      if (norm(n.key) !== 'style') throw Err('Inside "keydown:" write "style: opener" lines (and for or if blocks around them)', n.line);
      out.push(kdStyle(n));
    });
    return out;
  }

  // ----- a whole file -----
  function parse(text) {
    var nodes = tree(text), page = {};
    nodes.forEach(function (n) {
      if (n.dash) throw Err('A page starts with names like "title:" and "body:", not "-"', n.line);
      if (n.directive) throw Err('"' + n.text + '" must be inside body:', n.line);
      var key = norm(n.key);
      switch (key) {
        case 'body': page.body = comps(n.children, true); break;
        case 'state': page.state = data(n) || {}; if (typeof page.state !== 'object' || Array.isArray(page.state)) throw Err('"state:" must be followed by indented lines like "count: 0"', n.line); break;
        case 'script': case 'style': {
          var inline = n.block || (n.valText == null && n.children.length), arr = page[key + '_list'] = page[key + '_list'] || [];
          if (inline) arr.push({ inline: blockText(n, false), line: n.line });
          else String(n.valText || '').split(',').forEach(function (f) { f = f.trim(); if (f) arr.push({ file: f, line: n.line }); });
          break;
        }
        case 'keydown': page.keydown = kdItems(n.children); break;
        case 'on_load': page.on_load = n.block || (n.valText == null && n.children.length) ? blockText(n, false) : n.valText; break;
        case 'nav': page.nav = n.children.map(function (k) { if (k.dash) { var d = dashData(k); return d && typeof d === 'object' ? { text: d.text, to: d.to } : { text: String(d), to: String(d).toLowerCase() }; } return { text: k.key, to: k.valText == null ? String(k.key).toLowerCase() : k.valText }; }); break;
        case 'chrome': page.chrome = n.flag ? true : scalar(n.valText) !== false && scalar(n.valText) !== 'off' && scalar(n.valText) !== 'no'; break;
        case 'title': case 'icon': case 'accent': case 'footer': case 'description': page[key] = n.valText == null ? '' : n.valText; break;
        default: throw Err('I do not know "' + n.key + '" at the top of a page. Pages can have: title, icon, state, script, style, keydown, on load, body', n.line);
      }
    });
    return page;
  }
  root.NWML = { parse: parse, tree: tree, comps: COMP, blockText: blockText, norm: norm, scalar: scalar };
})(typeof window !== 'undefined' ? window : globalThis);
