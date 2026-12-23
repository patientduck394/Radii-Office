/* WY (Wython): Python's look, JavaScript's engine. A .wy file is written with indentation, "def", "if/elif/else", "for x in xs" and "and/or/not",
   and it is turned into real JavaScript before it runs, so everything behaves like JS: the same numbers, strings, objects, arrays, methods
   (xs.push(1), s.toUpperCase()), Math, JSON, Promises and async/await. Only the writing is different.

   WY.compile(source, { globals: [...] }) gives { js, globals }. Wython never runs in the page itself: the browser runs the JavaScript
   inside a sealed frame (runner.html) that has no network, no cookies and no page access. Uncopyright. */
(function (root) {
  'use strict';
  function Err(msg, line) { var e = new Error(msg); e.line = line; return e; }

  // ----- reading the file into logical lines (strings, brackets and comments are understood) -----
  function logicalLines(src) {
    var phys = String(src == null ? '' : src).replace(/\r\n?/g, '\n').split('\n'), out = [], cur = null, depth = 0, str = null;
    phys.forEach(function (pl, li) {
      var i = 0, n = pl.length, text = '';
      if (!cur) {
        var ind = 0; while (i < n && (pl[i] === ' ' || pl[i] === '\t')) { ind += pl[i] === '\t' ? 4 : 1; i++; }
        if (i >= n || pl[i] === '#') return;
        cur = { indent: ind, text: '', line: li + 1 };
      }
      var cont = false;
      while (i < n) {
        var c = pl[i];
        if (str) {
          text += c;
          if (c === '\\' && i + 1 < n) { text += pl[i + 1]; i += 2; continue; }
          if (c === str.q && (!str.triple || (pl[i + 1] === str.q && pl[i + 2] === str.q))) { if (str.triple) { text += pl[i + 1] + pl[i + 2]; i += 2; } str = null; }
          i++; continue;
        }
        if (c === '#') break;
        if (c === '"' || c === "'") { var tr = pl[i + 1] === c && pl[i + 2] === c; str = { q: c, triple: tr }; text += tr ? c + c + c : c; i += tr ? 3 : 1; continue; }
        if (c === '(' || c === '[' || c === '{') depth++;
        if (c === ')' || c === ']' || c === '}') depth = Math.max(0, depth - 1);
        if (c === '\\' && i === n - 1) { cont = true; i++; continue; }
        text += c; i++;
      }
      if (str && !str.triple) { str = null; }   // a normal string ends with its line
      cur.text += text + (str ? '\n' : ' ');
      if (!str && depth === 0 && !cont) { if (cur.text.trim()) out.push({ indent: cur.indent, text: cur.text.trim(), line: cur.line }); cur = null; }
    });
    if (cur && cur.text.trim()) out.push({ indent: cur.indent, text: cur.text.trim(), line: cur.line });
    return out;
  }

  // ----- tokens -----
  var OPS = ['...', '**=', '//=', '===', '!==', '>>>', '**', '//', '==', '!=', '<=', '>=', '=>', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<', '>>', '&&', '||', '??', '?.', '->'];
  function jsStr(body, q) { return q + body + q; }
  function fstring(content, line, raw) {
    var out = '', i = 0, n = content.length;
    while (i < n) {
      var c = content[i];
      if (c === '{' && content[i + 1] === '{') { out += '{'; i += 2; continue; }
      if (c === '}' && content[i + 1] === '}') { out += '}'; i += 2; continue; }
      if (c === '{') {
        var d = 1, j = i + 1, q = null; while (j < n && d > 0) { var x = content[j]; if (q) { if (x === q) q = null; } else if (x === '"' || x === "'") q = x; else if (x === '{') d++; else if (x === '}') d--; j++; }
        if (d) throw Err('A "{" in an f-string is never closed', line);
        var inner = content.slice(i + 1, j - 1).replace(/![rsa]$/, '').replace(/:[^:'"\]\)]*$/, function (m) { return /^:\s*[.0-9,<>^=+\-#%a-z]*$/i.test(m) ? '' : m; });
        out += '${' + exprText(inner, line) + '}'; i = j; continue;
      }
      if (c === '`') { out += '\\`'; i++; continue; }
      if (c === '$' && content[i + 1] === '{') { out += '\\$'; i++; continue; }
      if (c === '\\' && raw) { out += '\\\\'; i++; continue; }
      if (c === '\\' && i + 1 < n) { out += c + content[i + 1]; i += 2; continue; }
      out += c; i++;
    }
    return '`' + out + '`';
  }
  function tokenize(s, line) {
    var t = [], i = 0, n = s.length, m;
    while (i < n) {
      var c = s[i];
      if (/\s/.test(c)) { i++; continue; }
      var pm = /^([fFrRbBuU]{1,2})(["'])/.exec(s.slice(i, i + 3)), q = null, prefix = '';
      if (pm) { prefix = pm[1].toLowerCase(); q = pm[2]; i += pm[1].length; } else if (c === '"' || c === "'") q = c;
      if (q) {
        var tri = s[i + 1] === q && s[i + 2] === q, j = i + (tri ? 3 : 1), body = '';
        while (j < n) {
          if (s[j] === '\\' && j + 1 < n) { body += s[j] + s[j + 1]; j += 2; continue; }
          if (s[j] === q && (!tri || (s[j + 1] === q && s[j + 2] === q))) break;
          body += s[j]; j++;
        }
        if (j >= n) throw Err('A string is never closed', line);
        i = j + (tri ? 3 : 1);
        var raw = prefix.indexOf('r') >= 0, v;
        if (prefix.indexOf('f') >= 0) v = fstring(body, line, raw);
        else { if (raw) body = body.replace(/\\/g, '\\\\'); if (tri) { v = '"' + body.replace(/\n/g, '\\n').replace(/(^|[^\\])"/g, '$1\\"').replace(/(^|[^\\])"/g, '$1\\"') + '"'; } else v = jsStr(body, q); }
        t.push({ t: 's', v: v, line: line }); continue;
      }
      if ((m = /^(0[xX][0-9a-fA-F_]+|[0-9][0-9_]*\.?[0-9_]*(?:[eE][+-]?[0-9]+)?|\.[0-9]+(?:[eE][+-]?[0-9]+)?)/.exec(s.slice(i)))) { t.push({ t: 'n', v: m[1].replace(/_/g, '').replace(/\.$/, '.0'), line: line }); i += m[1].length; continue; }
      if ((m = /^[A-Za-z_$][A-Za-z0-9_$]*/.exec(s.slice(i)))) { t.push({ t: 'i', v: m[0], line: line }); i += m[0].length; continue; }
      var op = null; for (var k = 0; k < OPS.length; k++) if (s.substr(i, OPS[k].length) === OPS[k]) { op = OPS[k]; break; }
      if (!op) op = c;
      if (op === '//' || op === '//=') throw Err('"//" is not used in Wython. Write Math.floor(a / b) for a rounded-down division', line);
      t.push({ t: 'o', v: op, line: line }); i += op.length;
    }
    return t;
  }
  var isO = function (x, v) { return x && x.t === 'o' && x.v === v; };
  var isW = function (x, v) { return x && x.t === 'i' && x.v === v; };

  // ----- brackets as groups, then the Python-isms of one expression -----
  function build(toks, line) {
    var stack = [{ items: [] }], PAIR = { '(': ')', '[': ']', '{': '}' };
    toks.forEach(function (x) {
      if (x.t === 'o' && PAIR[x.v]) { stack.push({ open: x.v, items: [], line: x.line }); return; }
      if (x.t === 'o' && (x.v === ')' || x.v === ']' || x.v === '}')) {
        var top = stack.pop(); if (!stack.length || PAIR[top.open] !== x.v) throw Err('A "' + x.v + '" does not match an opening bracket', x.line || line);
        stack[stack.length - 1].items.push({ g: true, open: top.open, close: x.v, inner: top.items }); return;
      }
      stack[stack.length - 1].items.push(x);
    });
    if (stack.length !== 1) throw Err('A "' + stack[stack.length - 1].open + '" is never closed', line);
    return stack[0].items;
  }
  function flat(items, out) {
    out = out || [];
    items.forEach(function (it) { if (it.g) { out.push({ t: 'o', v: it.open }); flat(it.inner, out); out.push({ t: 'o', v: it.close }); } else out.push(it); });
    return out;
  }
  var grp = function (open, inner) { return { g: true, open: open, close: open === '(' ? ')' : open === '[' ? ']' : '}', inner: inner }; };
  var tk = function (v, t) { return { t: t || 'o', v: v }; };
  function splitTop(items, sepV) { var parts = [[]]; items.forEach(function (x) { if (!x.g && x.t === 'o' && x.v === sepV) parts.push([]); else parts[parts.length - 1].push(x); }); return parts; }
  function findW(items, w, from) { for (var i = from || 0; i < items.length; i++) if (!items[i].g && items[i].t === 'i' && items[i].v === w) return i; return -1; }

  function walk(items, line) {
    items = items.map(function (it) {
      if (!it.g) return it;
      if (it.open === '[' && findW(it.inner, 'for') >= 0) return comprehension(it, line);
      return grp(it.open, walk(it.inner, line));
    });
    return ops(items, line);
  }
  function arrowParams(v) { return v.length === 1 ? [v[0]] : [grp('[', splitTop(v, ',').reduce(function (a, p, i) { if (i) a.push(tk(',')); return a.concat(p); }, []))]; }
  function comprehension(g, line) {
    var it = g.inner, fi = findW(it, 'for'), ii = findW(it, 'in', fi + 1);
    if (fi < 0 || ii < 0) throw Err('A list comprehension looks like [x * 2 for x in xs]', line);
    var ifi = findW(it, 'if', ii + 1), E = it.slice(0, fi), V = it.slice(fi + 1, ii), I = it.slice(ii + 1, ifi < 0 ? it.length : ifi), C = ifi < 0 ? null : it.slice(ifi + 1);
    var params = grp('(', arrowParams(V.filter(function (x) { return !(x.t === 'o' && x.v === ','); }).length === 1 ? V : V));
    var out = [tk('__iter', 'i'), grp('(', walk(I, line))];
    if (C) out.push(tk('.'), tk('filter', 'i'), grp('(', [params, tk('=>'), grp('(', walk(C, line))]));
    out.push(tk('.'), tk('map', 'i'), grp('(', [params, tk('=>'), grp('(', walk(E, line))]));
    return grp('(', out);
  }
  var LOGIC = { '&&': 1, '||': 1, '!': 1, '?': 1, ':': 1 };
  function ops(items, line) {
    // lambda x, y: body  ->  (x, y) => (body)
    for (var li = findW(items, 'lambda'); li >= 0; li = findW(items, 'lambda')) {
      var ci = -1; for (var k = li + 1; k < items.length; k++) if (isO(items[k], ':')) { ci = k; break; }
      if (ci < 0) throw Err('A lambda looks like: lambda x: x * 2', line);
      var end = items.length; for (k = ci + 1; k < items.length; k++) if (isO(items[k], ',')) { end = k; break; }
      var body = ops(items.slice(ci + 1, end), line);
      items = items.slice(0, li).concat([grp('(', items.slice(li + 1, ci)), tk('=>'), grp('(', body)], items.slice(end));
    }
    var segs = splitTop(items, ',');
    if (segs.length > 1) { var out = []; segs.forEach(function (s, i) { if (i) out.push(tk(',')); out = out.concat(seg(s, line)); }); return out; }
    return seg(items, line);
  }
  var curAsync = true;   // is the statement being compiled inside "async def" (or at the top of a file)?
  function seg(items, line) {
    // perform Name(args)  ->  (await __perform("Name", [args]))
    for (var pi = findW(items, 'perform'); pi >= 0; pi = findW(items, 'perform')) {
      if (!curAsync) throw Err('"perform" can only be used inside "async def" (a function that can pause while an effect is handled)', line);
      var j = pi + 1, nm = '';
      if (!items[j] || items[j].g || items[j].t !== 'i') throw Err('perform needs the name of an effect, like: perform Ask("Name?")', line);
      nm = items[j].v; j++;
      while (items[j] && isO(items[j], '.') && items[j + 1] && !items[j + 1].g && items[j + 1].t === 'i') { nm += '.' + items[j + 1].v; j += 2; }
      var args = [];
      if (items[j] && items[j].g && items[j].open === '(') { args = items[j].inner; j++; }
      items = items.slice(0, pi).concat([grp('(', [tk('await', 'i'), tk('__perform', 'i'), grp('(', [tk(JSON.stringify(nm), 's'), tk(','), grp('[', args)])])], items.slice(j));
    }
    if (!curAsync && findW(items, 'await') >= 0) throw Err('"await" can only be used inside "async def"', line);
    // a if c else b
    var ifi = -1; for (var i = 1; i < items.length; i++) if (isW(items[i], 'if')) { ifi = i; break; }
    if (ifi > 0) {
      var ei = findW(items, 'else', ifi + 1);
      if (ei > 0) return [grp('(', seg(items.slice(ifi + 1, ei), line)), tk('?'), grp('(', seg(items.slice(0, ifi), line)), tk(':'), grp('(', seg(items.slice(ei + 1), line))];
    }
    var a = [];
    for (i = 0; i < items.length; i++) {
      var x = items[i];
      if (x.g) { a.push(x); continue; }
      var nx = items[i + 1];
      if (isW(x, 'not') && isW(nx, 'in')) { a.push(tk('notin', 'i')); i++; continue; }
      if (isW(x, 'is') && isW(nx, 'not')) { a.push(tk('!==')); i++; continue; }
      if (x.t === 'i') {
        var map = { and: '&&', or: '||', not: '!', is: '===', True: 'true', False: 'false', None: 'null', self: 'this' };
        if (x.v in map) { a.push({ t: /^[a-z]/.test(map[x.v]) ? 'i' : 'o', v: map[x.v] }); continue; }
      }
      if (x.t === 'o' && x.v === '==') { a.push(tk('===')); continue; }
      if (x.t === 'o' && x.v === '!=') { a.push(tk('!==')); continue; }
      a.push(x);
    }
    // x in y  ->  __in(x, y)
    for (i = 0; i < a.length; i++) {
      if (a[i].g || a[i].t !== 'i' || (a[i].v !== 'in' && a[i].v !== 'notin')) continue;
      var s = i - 1; while (s >= 0 && !(!a[s].g && a[s].t === 'o' && LOGIC[a[s].v])) s--;
      var e = i + 1; while (e < a.length && !(!a[e].g && a[e].t === 'o' && LOGIC[a[e].v])) e++;
      var call = [tk('__in', 'i'), grp('(', a.slice(s + 1, i).concat([tk(',')], a.slice(i + 1, e)))];
      if (a[i].v === 'notin') call.unshift(tk('!'));
      a = a.slice(0, s + 1).concat([grp('(', call)], a.slice(e)); i = s + 1;
    }
    return a;
  }
  function toks2js(tokens) {
    var s = ''; tokens.forEach(function (x) { s += (s && !/[(\[.]$/.test(s) && x.v !== '.' && x.v !== ')' && x.v !== ']' && x.v !== ',' && x.v !== '(' && x.v !== '[' ? ' ' : (x.v === '(' || x.v === '[') && /[A-Za-z0-9_$\)\]]$/.test(s) ? '' : '') + x.v; });
    return s;
  }
  function jsOf(tokens, line) { return flat(walk(build(tokens, line), line)).map(function (x) { return x.v; }).join(' '); }
  function exprText(text, line) { return jsOf(tokenize(text, line), line); }
  // a comma list on the right of "=" or after "return" is an array (a tuple)
  function valueJs(tokens, line) {
    var items = walk(build(tokens, line), line), parts = splitTop(items, ',');
    if (parts.length > 1) return '[' + flat(items).map(function (x) { return x.v; }).join(' ') + ']';
    return flat(items).map(function (x) { return x.v; }).join(' ');
  }

  // ----- statements -----
  function depthSplit(toks, pred) { var d = 0; for (var i = 0; i < toks.length; i++) { var x = toks[i]; if (x.t === 'o') { if (x.v === '(' || x.v === '[' || x.v === '{') d++; else if (x.v === ')' || x.v === ']' || x.v === '}') d--; } if (d === 0 && pred(x, i)) return i; } return -1; }
  var AUG = { '+=': 1, '-=': 1, '*=': 1, '/=': 1, '%=': 1, '**=': 1, '&=': 1, '|=': 1, '^=': 1, '<<=': 1, '>>=': 1, '??=': 1 };
  function splitAssign(toks) {
    var first = toks[0]; if (first && first.t === 'i' && /^(let|const|var|return|raise|assert|del)$/.test(first.v)) return null;
    var idx = [], d = 0;
    for (var i = 0; i < toks.length; i++) { var x = toks[i]; if (x.t === 'o') { if ('([{'.indexOf(x.v) >= 0) d++; else if (')]}'.indexOf(x.v) >= 0) d--; else if (d === 0 && x.v === '=') idx.push(i); } }
    if (idx.length) { var tg = [], prev = 0; idx.forEach(function (j) { tg.push(toks.slice(prev, j)); prev = j + 1; }); return { targets: tg, rhs: toks.slice(prev) }; }
    var ai = depthSplit(toks, function (x, j) { return j > 0 && x.t === 'o' && AUG[x.v]; });
    if (ai > 0) return { aug: toks[ai].v, targets: [toks.slice(0, ai)], rhs: toks.slice(ai + 1) };
    return null;
  }
  function targetNames(tg) {
    var names = []; var parts = splitTop(build(tg, 0), ',');
    parts.forEach(function (p) { if (p.length === 1 && !p[0].g && p[0].t === 'i' && !/^(this|self)$/.test(p[0].v)) names.push(p[0].v); else if (p.length === 1 && p[0].g && p[0].open === '[') names = names.concat(targetNames(flat(p[0].inner))); });
    return names;
  }
  function kindOf(node) {
    var t = node.toks, a = t[0]; if (!a || a.t !== 'i') return 'stmt';
    if (a.v === 'async' && isW(t[1], 'def')) return 'def';
    if (a.v === 'handle' && t[1] && !isO(t[1], '(')) return 'handle';
    if (a.v === 'on' && t[1] && t[1].t === 'i') return 'on';
    if (a.v === 'return' && t.length > 1 && isO(t[t.length - 1], ':')) return 'retc';
    if (/^(def|class|if|elif|else|while|for|try|except|finally|with|function)$/.test(a.v)) return a.v === 'function' ? 'def' : a.v;
    return 'stmt';
  }
  function parseNodes(lines) {
    var root0 = { kids: [], indent: -1 }, stack = [root0];
    lines.forEach(function (l) {
      var node = { toks: tokenize(l.text, l.line), indent: l.indent, line: l.line, kids: [] };
      if (!node.toks.length) return;
      while (stack.length > 1 && stack[stack.length - 1].indent >= node.indent) stack.pop();
      stack[stack.length - 1].kids.push(node); stack.push(node);
    });
    return root0.kids;
  }
  // "if x: do()" on one line: the part after the colon becomes the body
  function splitHead(node) {
    var k = kindOf(node); if (k === 'stmt') return;
    var lam = 0, ci = depthSplit(node.toks, function (x) { if (isW(x, 'lambda')) lam++; if (isO(x, ':')) { if (lam > 0) { lam--; return false; } return true; } return false; });
    if (ci < 0) throw Err('"' + node.toks[0].v + '" lines end with a colon (:)', node.line);
    var rest = node.toks.slice(ci + 1); node.head = node.toks.slice(0, ci);
    if (rest.length) { node.kids.unshift({ toks: rest, indent: node.indent + 1, line: node.line, kids: [] }); }
  }
  function prep(nodes) { nodes.forEach(function (n) { splitHead(n); prep(n.kids); }); }

  function collect(nodes, acc) {
    nodes.forEach(function (n) {
      var k = kindOf(n);
      if (k === 'def' || k === 'class') { return; }
      if (k === 'handle') { var hh = n.head, ai = hh.length - 2; if (ai > 0 && isW(hh[ai], 'as') && hh[ai + 1]) acc[hh[ai + 1].v] = 1; return; }
      if (k === 'stmt') { var sa = splitAssign(n.toks); if (sa) sa.targets.forEach(function (tg) { targetNames(tg).forEach(function (nm) { acc[nm] = 1; }); }); return; }
      if (k === 'for') { var ii = findIn(n.head); if (ii > 0) targetNames(n.head.slice(1, ii)).forEach(function (nm) { acc[nm] = 1; }); }
      collect(n.kids, acc);
    });
    return acc;
  }
  function findIn(head) { return depthSplit(head, function (x) { return isW(x, 'in'); }); }

  function compile(src, opts) {
    opts = opts || {};
    var lines = logicalLines(src), nodes = parseNodes(lines); prep(nodes);
    var G = {}; (opts.globals || []).forEach(function (n) { G[n] = 1; });
    var top = collect(nodes, {}); Object.keys(top).forEach(function (n) { G[n] = 1; });
    nodes.forEach(function (n) { if ((kindOf(n) === 'def' || kindOf(n) === 'class') && n.head) { var nm = n.head[isW(n.head[0], 'async') ? 2 : 1]; if (nm) G[nm.v] = 1; } });
    var out = [], mapL = opts.lineMap || null;
    function emit(s, line) { out.push(s); if (mapL) mapL.push(line); }

    function body(kids, env) { gen(kids, env); }
    function gen(nodesL, env) {
      for (var i = 0; i < nodesL.length; i++) {
        var n = nodesL[i], k = kindOf(n), L = '__L=' + n.line + ';';
        curAsync = env.async !== false;
        try {
          if (k === 'handle') { handleBlock(n, env, L); continue; }
          if (k === 'on' || k === 'retc') throw Err('"' + n.toks[0].v + '" clauses belong inside a "handle ...:" block', n.line);
          if (k === 'stmt') { stmt(n, env); continue; }
          if (k === 'def') { fn(n, env); continue; }
          if (k === 'class') { cls(n, env); continue; }
          if (k === 'if') {
            emit(L + ' if (' + jsOf(n.head.slice(1), n.line) + ') {', n.line); body(n.kids, env);
            while (nodesL[i + 1] && /^(elif|else)$/.test(kindOf(nodesL[i + 1]))) {
              i++; var m = nodesL[i];
              if (kindOf(m) === 'elif') emit('} else if (' + jsOf(m.head.slice(1), m.line) + ') {', m.line); else emit('} else {', m.line);
              body(m.kids, env);
            }
            emit('}', n.line); continue;
          }
          if (k === 'elif' || k === 'else') throw Err('"' + n.toks[0].v + '" needs an "if" right before it', n.line);
          if (k === 'while') { emit(L + ' while (' + jsOf(n.head.slice(1), n.line) + ') { __tick();', n.line); body(n.kids, env); emit('}', n.line); continue; }
          if (k === 'for') {
            var ii = findIn(n.head); if (ii < 2) throw Err('A for loop looks like: for item in items:', n.line);
            var vars = n.head.slice(1, ii), tgt = splitTop(build(vars, n.line), ',').length > 1 ? '[' + flat(build(vars, n.line)).map(function (x) { return x.v; }).join(' ') + ']' : vars.map(function (x) { return x.v; }).join('');
            emit(L + ' for (' + tgt + ' of __iter(' + jsOf(n.head.slice(ii + 1), n.line) + ')) { __tick();', n.line); body(n.kids, env); emit('}', n.line); continue;
          }
          if (k === 'try') {
            emit(L + ' try {', n.line); body(n.kids, env);
            while (nodesL[i + 1] && /^(except|finally)$/.test(kindOf(nodesL[i + 1]))) {
              i++; var m2 = nodesL[i];
              if (kindOf(m2) === 'finally') emit('} finally {', m2.line);
              else {
                var h = m2.head.slice(1), asI = h.findIndex(function (x) { return isW(x, 'as'); }), name = '__e';
                if (asI >= 0 && h[asI + 1]) name = h[asI + 1].v; else if (h.length === 1 && h[0].t === 'i' && !/^[A-Z]/.test(h[0].v)) name = h[0].v;
                emit('} catch (' + name + ') {', m2.line);
              }
              body(m2.kids, env);
            }
            emit('}', n.line); continue;
          }
          if (k === 'except' || k === 'finally') throw Err('"' + n.toks[0].v + '" needs a "try" right before it', n.line);
          if (k === 'with') throw Err('"with" is not used in Wython', n.line);
        } catch (e) { if (e.line == null) e.line = n.line; throw e; }
      }
    }
    function openClause(header, ps, kids, env, line) {
      var pset = {}; ps.forEach(function (x) { pset[x.replace(/^\.\.\./, '').split(' ')[0]] = 1; });
      var acc = collect(kids, {}), hoist = Object.keys(acc).filter(function (nm) { return !pset[nm] && !G[nm] && !(env.locals && env.locals[nm]); });
      var locals = Object.create(env.locals || null); Object.keys(pset).concat(hoist).forEach(function (nm) { locals[nm] = 1; });
      emit(header, line); if (hoist.length) emit('let ' + hoist.join(', ') + ';', line);
      return { locals: locals, cls: false, async: true };
    }
    // handle greet() as result:  on Ask(prompt, resume): ...   return value: ...
    function handleBlock(n, env, L) {
      if (env.async === false) throw Err('"handle" can only be used inside "async def" (or at the top of a file)', n.line);
      var h = n.head, target = null, exprToks = h.slice(1), ai = h.length - 2;
      if (ai > 0 && isW(h[ai], 'as') && h[ai + 1]) { target = h[ai + 1].v; exprToks = h.slice(1, ai); }
      if (!exprToks.length) throw Err('handle needs something to run, like: handle greet() as result:', n.line);
      emit(L + (target ? target + ' = ' : '') + 'await __handle(function () { return ' + valueJs(exprToks, n.line) + '; }, {', n.line);
      n.kids.forEach(function (c) {
        var ck = kindOf(c);
        if (ck === 'on') {
          var ch = c.head, j = 1, nm = ch[j] && ch[j].v; if (!nm) throw Err('A clause looks like: on Ask(prompt, resume):', c.line); j++;
          while (ch[j] && isO(ch[j], '.') && ch[j + 1] && ch[j + 1].t === 'i') { nm += '.' + ch[j + 1].v; j += 2; }
          var ps = [];
          if (ch[j] && isO(ch[j], '(')) { var d = 0, ci = -1; for (var q = j; q < ch.length; q++) { if (isO(ch[q], '(')) d++; else if (isO(ch[q], ')')) { d--; if (d === 0) { ci = q; break; } } } if (ci < 0) throw Err('A "(" is never closed', c.line); ps = params(ch.slice(j + 1, ci), c.line, false); }
          var env2 = openClause(JSON.stringify(nm) + ': async function (' + ps.join(', ') + ') {', ps, c.kids, env, c.line); body(c.kids, env2); emit('},', c.line);
        } else if (ck === 'retc') {
          var vn = c.head[1] && c.head[1].v; if (!vn || c.head.length !== 2) throw Err('The final clause looks like: return value:', c.line);
          var env3 = openClause('"__return": async function (' + vn + ') {', [vn], c.kids, env, c.line); body(c.kids, env3); emit('},', c.line);
        } else throw Err('Inside "handle" write "on Effect(args, resume):" clauses and an optional "return value:" clause', c.line);
      });
      emit('});', n.line);
    }
    function params(toks, line, inClass) {
      var parts = splitTop(build(toks, line), ','), res = [];
      parts.forEach(function (p) {
        if (!p.length) return;
        var f = flat(p), name = f[0] && f[0].v;
        if (name === 'self' && inClass) return;
        if (name === '*' && f[1]) { res.push('...' + f[1].v); return; }
        if (name === '**') throw Err('Parameters with ** are not used in Wython', line);
        var colon = f.findIndex(function (x) { return x.t === 'o' && x.v === ':'; }), eq = f.findIndex(function (x) { return x.t === 'o' && x.v === '='; });
        var core = f.slice(0, colon >= 0 && (eq < 0 || colon < eq) ? colon : (eq >= 0 ? eq : f.length)).map(function (x) { return x.v; }).join('');
        res.push(eq >= 0 ? core + ' = ' + valueJs(f.slice(eq + 1), line) : core);
      });
      return res;
    }
    function fn(n, env) {
      var h = n.head, isAsync = isW(h[0], 'async'), p = isAsync ? 2 : 1, name = h[p] && h[p].v;
      if (!name || !h[p + 1] || !isO(h[p + 1], '(')) throw Err('A function looks like: def name(a, b):', n.line);
      var close = depthSplit(h.slice(p + 1), function (x, j) { return j > 0 && isO(x, ')'); });
      // find the matching paren index (depthSplit counts from depth 0 at "(" so look manually)
      var d = 0, ci = -1; for (var j = p + 1; j < h.length; j++) { if (isO(h[j], '(')) d++; else if (isO(h[j], ')')) { d--; if (d === 0) { ci = j; break; } } }
      if (ci < 0) throw Err('A "(" is never closed', n.line);
      var ps = params(h.slice(p + 2, ci), n.line, env.cls), pset = {}; ps.forEach(function (x) { pset[x.replace(/^\.\.\./, '').split(' ')[0]] = 1; });
      var hoistAcc = collect(n.kids, {}), hoist = Object.keys(hoistAcc).filter(function (nm) { return !pset[nm] && !G[nm] && !(env.locals && env.locals[nm]); });
      var locals = Object.create(env.locals || null); Object.keys(pset).concat(hoist).forEach(function (nm) { locals[nm] = 1; });
      var env2 = { locals: locals, cls: false, async: isAsync, fnDepth: (env.fnDepth || 0) + 1 };
      var head = (isAsync ? 'async ' : '');
      if (env.cls) { emit((isAsync ? 'async ' : '') + (name === '__init__' ? 'constructor' : name) + '(' + ps.join(', ') + ') {', n.line); }
      else if (!env.locals) emit('S.' + name + ' = ' + head + 'function ' + name + '(' + ps.join(', ') + ') {', n.line);
      else emit(head + 'function ' + name + '(' + ps.join(', ') + ') {', n.line);
      if (hoist.length) emit('let ' + hoist.join(', ') + ';', n.line);
      body(n.kids, env2); emit(env.cls || env.locals ? '}' : '};', n.line);
    }
    function cls(n, env) {
      var h = n.head, name = h[1] && h[1].v, base = null; if (!name) throw Err('A class looks like: class Name:', n.line);
      if (h[2] && isO(h[2], '(') && h[3] && !isO(h[3], ')')) base = h[3].v;
      emit((env.locals ? 'var ' + name + ' = ' : 'S.' + name + ' = ') + '__cls(class ' + name + (base ? ' extends ' + base : '') + ' {', n.line);
      n.kids.forEach(function (m) {
        var mk = kindOf(m);
        if (mk === 'def') fn(m, { locals: env.locals || null, cls: true });
        else if (mk === 'stmt') { var sa = splitAssign(m.toks); if (sa && !sa.aug && sa.targets.length === 1) emit(jsOf(sa.targets[0], m.line) + ' = ' + valueJs(sa.rhs, m.line) + ';', m.line); else if (!(isW(m.toks[0], 'pass'))) throw Err('Inside a class write "def" methods or "name = value" lines', m.line); }
        else throw Err('Inside a class write "def" methods or "name = value" lines', m.line);
      });
      emit('});', n.line);
    }
    function stmt(n, env) {
      var t = n.toks, a = t[0], L = '__L=' + n.line + '; ';
      if (a.t === 'i') {
        switch (a.v) {
          case 'pass': case 'global': case 'nonlocal': return;
          case 'effect': if (t[1] && t[1].t === 'i' && !(t[2] && isO(t[2], '='))) {
            var en = t[1].v, k2 = 2; while (t[k2] && isO(t[k2], '.') && t[k2 + 1] && t[k2 + 1].t === 'i') { en += '.' + t[k2 + 1].v; k2 += 2; }
            var ep = []; if (t[k2] && isO(t[k2], '(')) { var dd = 0, ce = -1; for (var z = k2; z < t.length; z++) { if (isO(t[z], '(')) dd++; else if (isO(t[z], ')')) { dd--; if (dd === 0) { ce = z; break; } } } if (ce < 0) throw Err('A "(" is never closed', n.line); ep = params(t.slice(k2 + 1, ce), n.line, false).map(function (x) { return x.split(' ')[0]; }); }
            emit(L + '__effect(' + JSON.stringify(en) + ', ' + JSON.stringify(ep) + ');', n.line); return;
          } break;
          case 'break': case 'continue': emit(a.v + ';', n.line); return;
          case 'import': case 'from': throw Err('Wython has nothing to import: everything you need is already here', n.line);
          case 'return': emit(L + 'return ' + (t.length > 1 ? valueJs(t.slice(1), n.line) : '') + ';', n.line); return;
          case 'raise': emit(L + 'throw ' + (t.length > 1 ? jsOf(t.slice(1), n.line) : '__e') + ';', n.line); return;
          case 'assert': emit(L + 'if (!(' + jsOf(t.slice(1), n.line) + ')) throw new Error("Assertion failed");', n.line); return;
          case 'del': throw Err('"del" is not used in Wython: write delete obj.key for an object key', n.line);
          case 'let': case 'const': case 'var': emit(L + t.map(function (x) { return x.v; }).join(' ') + ';', n.line); return;
        }
      }
      var sa = splitAssign(t);
      if (sa) {
        var rhs = valueJs(sa.rhs, n.line);
        if (sa.aug) { emit(L + jsOf(sa.targets[0], n.line) + ' ' + sa.aug + ' ' + rhs + ';', n.line); return; }
        var tgs = sa.targets.map(function (tg) { var parts = splitTop(build(tg, n.line), ','); return parts.length > 1 ? '[' + flat(walk(build(tg, n.line), n.line)).map(function (x) { return x.v; }).join(' ') + ']' : jsOf(tg, n.line); });
        emit(L + tgs.join(' = ') + ' = ' + rhs + ';', n.line); return;
      }
      emit(L + valueJs(t, n.line) + ';', n.line);
    }
    gen(nodes, { locals: null, cls: false, async: true });
    var names = Object.keys(G);
    return { js: '__g(' + JSON.stringify(names) + ');\n' + out.join('\n'), globals: names, lineOffset: 1 };
  }

  // a Node-only check: does the JavaScript parse? (the browser leaves this to the sealed runner)
  function verify(js) {
    try { /* eslint-disable-next-line no-new-func */ new Function('S', 'B', 'with(S){with(B){ (async function(){' + js + '\n}) }}'); return ''; } catch (e) { return String(e && e.message ? e.message : e); }
  }
  root.WY = { compile: compile, verify: verify, version: 1 };
})(typeof window !== 'undefined' ? window : globalThis);
