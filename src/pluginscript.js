/* PluginScript: a small Python-like language for Radii plugins. Written for Radii Office (no outside code). A script can only use what the app hands it
   (toast, command, the document, the design...). It cannot reach the page, the network or the browser by itself, and it stops when it runs too long.
   Supported: numbers, strings (and f-strings), True/False/None, lists, dicts, if/elif/else, while, for, break/continue, def (defaults, keyword arguments, *args),
   lambda, return, try/except, raise, decorators (@command("Label")), list and dict comprehensions, slices, unpacking, in/not in/is, and/or/not, ternary, and a good
   set of Python methods and built-ins. Indentation makes blocks, exactly like Python. Uncopyright. */
(function (root) {
  'use strict';
  var PS = root.PluginScript = root.PluginScript || {};

  function PSError(msg, line) { this.message = msg; this.line = line || 0; this.ps = true; }
  PSError.prototype.toString = function () { return (this.line ? 'Line ' + this.line + ': ' : '') + this.message; };

  /* ================= the tokenizer ================= */
  var KEYWORDS = { 'def': 1, 'return': 1, 'if': 1, 'elif': 1, 'else': 1, 'while': 1, 'for': 1, 'in': 1, 'break': 1, 'continue': 1, 'pass': 1, 'and': 1, 'or': 1, 'not': 1, 'is': 1, 'lambda': 1, 'try': 1, 'except': 1, 'finally': 1, 'raise': 1, 'global': 1, 'import': 1, 'from': 1, 'as': 1, 'del': 1 };
  var OPS3 = ['**=', '//=', '...'], OPS2 = ['==', '!=', '<=', '>=', '+=', '-=', '*=', '/=', '%=', '//', '**', '->'];
  function tokenize(src) {
    var toks = [], line = 1, i = 0, n = src.length, indents = [0], depth = 0, atStart = true;
    var push = function (t, v, extra) { var k = { t: t, v: v, line: line }; if (extra) for (var x in extra) k[x] = extra[x]; toks.push(k); };
    src = src.replace(/\r\n?/g, '\n');
    n = src.length;
    while (i < n) {
      if (atStart && depth === 0) {
        var w = 0, j = i;
        while (j < n && (src[j] === ' ' || src[j] === '\t')) { w += src[j] === '\t' ? 4 : 1; j++; }
        if (j >= n) { i = j; break; }
        if (src[j] === '\n') { i = j + 1; line++; continue; }
        if (src[j] === '#') { while (j < n && src[j] !== '\n') j++; i = j; continue; }
        if (w > indents[indents.length - 1]) { indents.push(w); push('INDENT'); }
        else while (w < indents[indents.length - 1]) { indents.pop(); push('DEDENT'); if (w > indents[indents.length - 1]) throw new PSError('The indentation does not line up', line); }
        i = j; atStart = false;
      }
      var c = src[i];
      if (c === '\n') { i++; if (depth === 0) { if (toks.length && toks[toks.length - 1].t !== 'NEWLINE') push('NEWLINE'); atStart = true; } line++; continue; }
      if (c === ' ' || c === '\t') { i++; continue; }
      if (c === '#') { while (i < n && src[i] !== '\n') i++; continue; }
      if (c === '\\' && src[i + 1] === '\n') { i += 2; line++; continue; }
      /* strings, with the f / r / b prefixes */
      var pm = /^([fFrRbB]{0,2})('''|"""|'|")/.exec(src.slice(i, i + 5));
      if (pm && (pm[1] === '' || /^[fFrRbB]+$/.test(pm[1]))) {
        var pre = pm[1].toLowerCase(), q = pm[2], p = i + pm[1].length + q.length, out = '', raw = pre.indexOf('r') >= 0, done = false;
        while (p < n) {
          if (src.substr(p, q.length) === q) { p += q.length; done = true; break; }
          var ch = src[p];
          if (ch === '\n' && q.length === 1) throw new PSError('A string is not closed', line);
          if (ch === '\\' && !raw) {
            var e = src[p + 1]; p += 2;
            if (e === 'n') out += '\n'; else if (e === 't') out += '\t'; else if (e === 'r') out += '\r'; else if (e === '0') out += '\0'; else if (e === '\n') { line++; } else if (e === 'u') { out += String.fromCharCode(parseInt(src.substr(p, 4), 16)); p += 4; } else out += e;
            continue;
          }
          if (ch === '\n') line++;
          out += ch; p++;
        }
        if (!done) throw new PSError('A string is not closed', line);
        push(pre.indexOf('f') >= 0 ? 'FSTR' : 'STR', out); i = p; continue;
      }
      var nm = /^(0[xX][0-9a-fA-F]+|\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?)/.exec(src.slice(i, i + 40));
      if (nm && (/\d/.test(c) || (c === '.' && /\d/.test(src[i + 1] || '')))) { push('NUM', parseFloat(nm[1].replace(/_/g, '')) || (/^0[xX]/.test(nm[1]) ? parseInt(nm[1], 16) : 0)); i += nm[1].length; continue; }
      var id = /^[A-Za-z_À-￿][A-Za-z0-9_À-￿]*/.exec(src.slice(i, i + 80));
      if (id) { push(KEYWORDS[id[0]] ? 'KW' : 'NAME', id[0]); i += id[0].length; continue; }
      var o3 = src.substr(i, 3), o2 = src.substr(i, 2);
      if (OPS3.indexOf(o3) >= 0) { push('OP', o3); i += 3; continue; }
      if (OPS2.indexOf(o2) >= 0) { push('OP', o2); i += 2; continue; }
      if ('+-*/%<>=()[]{},:.@;'.indexOf(c) >= 0) { if ('([{'.indexOf(c) >= 0) depth++; else if (')]}'.indexOf(c) >= 0) depth = Math.max(0, depth - 1); push('OP', c); i++; continue; }
      throw new PSError('I do not understand the character "' + c + '"', line);
    }
    if (toks.length && toks[toks.length - 1].t !== 'NEWLINE') push('NEWLINE');
    while (indents.length > 1) { indents.pop(); push('DEDENT'); }
    push('EOF');
    return toks;
  }

  /* ================= the parser ================= */
  function parse(src) {
    var toks = tokenize(src), p = 0;
    var peek = function () { return toks[p]; }, next = function () { return toks[p++]; };
    var isOp = function (v) { var t = toks[p]; return t.t === 'OP' && t.v === v; }, isKw = function (v) { var t = toks[p]; return t.t === 'KW' && t.v === v; };
    var err = function (m) { throw new PSError(m, toks[p].line); };
    var eatOp = function (v) { if (!isOp(v)) err('I expected "' + v + '"'); return next(); };
    var eatKw = function (v) { if (!isKw(v)) err('I expected "' + v + '"'); return next(); };
    var acceptOp = function (v) { if (isOp(v)) { p++; return true; } return false; };
    var acceptKw = function (v) { if (isKw(v)) { p++; return true; } return false; };
    var nl = function () { if (peek().t === 'NEWLINE') p++; else if (peek().t !== 'EOF' && peek().t !== 'DEDENT') err('Something unexpected is at the end of this line'); };

    function block() {
      eatOp(':');
      if (peek().t === 'NEWLINE') {
        next(); if (peek().t !== 'INDENT') err('I expected an indented block here'); next();
        var out = []; while (peek().t !== 'DEDENT' && peek().t !== 'EOF') out.push(statement());
        if (peek().t === 'DEDENT') next(); return out;
      }
      var s = simpleLine(); return s;   // one-line block: if x: return 1
    }
    function simpleLine() { var out = [simple()]; while (acceptOp(';')) { if (peek().t === 'NEWLINE') break; out.push(simple()); } nl(); return out; }
    function statement() {
      var t = peek(), line = t.line;
      if (t.t === 'OP' && t.v === '@') {   // decorators
        var decs = []; while (isOp('@')) { next(); decs.push(expr()); nl(); }
        var d = statement(); if (d.t !== 'def') err('A decorator goes above a def'); d.decorators = decs; return d;
      }
      if (t.t === 'KW') {
        if (t.v === 'def') {
          next(); var name = next(); if (name.t !== 'NAME') err('A function needs a name'); eatOp('('); var params = paramList(')'); eatOp(')'); if (acceptOp('->')) expr();
          return { t: 'def', name: name.v, params: params, body: block(), line: line };
        }
        if (t.v === 'if') {
          next(); var branches = [{ c: expr(), b: block() }], els = null;
          while (isKw('elif')) { next(); branches.push({ c: expr(), b: block() }); }
          if (isKw('else')) { next(); els = block(); }
          return { t: 'if', branches: branches, els: els, line: line };
        }
        if (t.v === 'while') { next(); var c = expr(); return { t: 'while', c: c, body: block(), line: line }; }
        if (t.v === 'for') { next(); var target = targetList(); eatKw('in'); var it = exprList(); return { t: 'for', target: target, it: it, body: block(), line: line }; }
        if (t.v === 'try') {
          next(); var body = block(), hs = [], fin = null;
          while (isKw('except')) { next(); var nm2 = null; if (!isOp(':')) { if (peek().t === 'NAME' && toks[p + 1].t === 'OP' && toks[p + 1].v === ':') nm2 = next().v; else { expr(); if (acceptKw('as')) nm2 = next().v; } } hs.push({ name: nm2, b: block() }); }
          var els = null; if (isKw('else')) { if (!hs.length) err('An else after try needs an except first'); next(); els = block(); }
          if (isKw('finally')) { next(); fin = block(); }
          if (!hs.length && !fin) err('A try needs an except'); return { t: 'try', body: body, hs: hs, els: els, fin: fin, line: line };
        }
      }
      var s = simpleLine(); return s.length === 1 ? s[0] : { t: 'multi', body: s, line: line };
    }
    function simple() {
      var t = peek(), line = t.line;
      if (t.t === 'KW') {
        if (t.v === 'return') { next(); var v = (peek().t === 'NEWLINE' || isOp(';')) ? null : exprList(); return { t: 'return', v: v, line: line }; }
        if (t.v === 'break') { next(); return { t: 'break', line: line }; }
        if (t.v === 'continue') { next(); return { t: 'continue', line: line }; }
        if (t.v === 'pass') { next(); return { t: 'pass', line: line }; }
        if (t.v === 'raise') { next(); var r = (peek().t === 'NEWLINE') ? null : expr(); return { t: 'raise', v: r, line: line }; }
        if (t.v === 'global') { next(); var ns = [next().v]; while (acceptOp(',')) ns.push(next().v); return { t: 'global', names: ns, line: line }; }
        if (t.v === 'import' || t.v === 'from') { while (peek().t !== 'NEWLINE' && peek().t !== 'EOF') next(); return { t: 'pass', line: line }; }
        if (t.v === 'del') { next(); var dt = exprList(); return { t: 'del', v: dt, line: line }; }
      }
      var e = exprList();
      if (isOp('=')) {
        var targets = [e];
        while (acceptOp('=')) targets.push(exprList());
        var val = targets.pop(); targets.forEach(function (tg) { checkTarget(tg); });
        return { t: 'assign', targets: targets, v: val, line: line };
      }
      var aug = /^(\+|-|\*|\/|%|\/\/|\*\*)=$/.exec(peek().t === 'OP' ? peek().v : '');
      if (aug) { next(); checkTarget(e); return { t: 'aug', op: aug[1], target: e, v: exprList(), line: line }; }
      return { t: 'expr', v: e, line: line };
    }
    function checkTarget(e) { if (e.t === 'name' || e.t === 'index' || e.t === 'attr') return; if ((e.t === 'tuple' || e.t === 'list') && e.items.every(function (x) { checkTarget(x); return true; })) return; err('That cannot be assigned to'); }
    function targetList() { var items = [orExpr(1)]; var tup = false; while (acceptOp(',')) { tup = true; if (isKw('in')) break; items.push(orExpr(1)); } return tup ? { t: 'tuple', items: items } : items[0]; }
    function exprList() { var e = expr(); if (isOp(',')) { var items = [e]; while (acceptOp(',')) { if (peek().t === 'NEWLINE' || isOp('=') || isOp(')') || isOp(':')) break; items.push(expr()); } return { t: 'tuple', items: items, line: e.line }; } return e; }
    function paramList(end) {
      var ps = [];
      while (!isOp(end)) {
        if (acceptOp('*')) { var rn = next(); ps.push({ name: rn.v, rest: true }); }
        else if (isOp('**')) { next(); var kn = next(); ps.push({ name: kn.v, kw: true }); }
        else { var nm = next(); if (nm.t !== 'NAME') err('I expected a parameter name'); var d = null; if (acceptOp('=')) d = expr(); ps.push({ name: nm.v, def: d }); }
        if (!acceptOp(',')) break;
      }
      return ps;
    }
    function expr() {
      if (isKw('lambda')) { var line = next().line; var ps = paramList(':'); eatOp(':'); return { t: 'lambda', params: ps, body: expr(), line: line }; }
      var c = orExpr(0);
      if (isKw('if')) { next(); var cond = orExpr(0); eatKw('else'); var alt = expr(); return { t: 'cond', c: cond, a: c, b: alt, line: c.line }; }
      return c;
    }
    /* noIn = 1 while reading a "for x in" target, so the in is not taken as a comparison */
    function orExpr(noIn) { var l = andExpr(noIn); while (isKw('or')) { next(); l = { t: 'or', a: l, b: andExpr(noIn), line: l.line }; } return l; }
    function andExpr(noIn) { var l = notExpr(noIn); while (isKw('and')) { next(); l = { t: 'and', a: l, b: notExpr(noIn), line: l.line }; } return l; }
    function notExpr(noIn) { if (isKw('not')) { var line = next().line; return { t: 'not', a: notExpr(noIn), line: line }; } return compare(noIn); }
    function compare(noIn) {
      var l = arith(), ops = [], rest = [];
      for (;;) {
        var t = peek(), op = null;
        if (t.t === 'OP' && ['==', '!=', '<', '>', '<=', '>='].indexOf(t.v) >= 0) { op = t.v; next(); }
        else if (t.t === 'KW' && t.v === 'in' && !noIn) { op = 'in'; next(); }
        else if (t.t === 'KW' && t.v === 'not' && toks[p + 1].t === 'KW' && toks[p + 1].v === 'in' && !noIn) { next(); next(); op = 'not in'; }
        else if (t.t === 'KW' && t.v === 'is') { next(); op = acceptKw('not') ? 'is not' : 'is'; }
        if (!op) break; ops.push(op); rest.push(arith());
      }
      return ops.length ? { t: 'cmp', first: l, ops: ops, rest: rest, line: l.line } : l;
    }
    function arith() { var l = term(); while (isOp('+') || isOp('-')) { var op = next().v; l = { t: 'bin', op: op, a: l, b: term(), line: l.line }; } return l; }
    function term() { var l = unary(); while (isOp('*') || isOp('/') || isOp('//') || isOp('%')) { var op = next().v; l = { t: 'bin', op: op, a: l, b: unary(), line: l.line }; } return l; }
    function unary() { if (isOp('-') || isOp('+')) { var op = next(); return { t: 'neg', op: op.v, a: unary(), line: op.line }; } return power(); }
    function power() { var b = postfix(); if (isOp('**')) { next(); return { t: 'bin', op: '**', a: b, b: unary(), line: b.line }; } return b; }
    function args() {
      var list = [], kws = [];
      while (!isOp(')')) {
        if (acceptOp('*')) list.push({ t: 'spread', v: expr() });
        else if (peek().t === 'NAME' && toks[p + 1].t === 'OP' && toks[p + 1].v === '=') { var k = next().v; next(); kws.push({ k: k, v: expr() }); }
        else {
          var e = expr();
          if (isKw('for')) e = comp(e, null);   // f(x for x in xs)
          list.push(e);
        }
        if (!acceptOp(',')) break;
      }
      return { list: list, kws: kws };
    }
    function postfix() {
      var e = atom();
      for (;;) {
        if (isOp('(')) { var line = next().line; var a = args(); eatOp(')'); e = { t: 'call', f: e, args: a.list, kws: a.kws, line: line }; }
        else if (isOp('[')) {
          var l2 = next().line; var lo = null, hi = null, st = null, sl = false;
          if (!isOp(':')) lo = expr();
          if (isOp(':')) { sl = true; next(); if (!isOp(']') && !isOp(':')) hi = expr(); if (acceptOp(':')) { if (!isOp(']')) st = expr(); } }
          eatOp(']'); e = sl ? { t: 'slice', o: e, lo: lo, hi: hi, st: st, line: l2 } : { t: 'index', o: e, i: lo, line: l2 };
        }
        else if (isOp('.')) { next(); var nm = next(); if (nm.t !== 'NAME' && nm.t !== 'KW') err('I expected a name after the dot'); e = { t: 'attr', o: e, n: nm.v, line: nm.line }; }
        else break;
      }
      return e;
    }
    function comp(elt, kv) {   // [x for x in xs if c]; the opening has been read
      var clauses = [];
      while (isKw('for')) { next(); var tg = targetList(); eatKw('in'); var it = orExpr(0); var ifs = []; while (isKw('if')) { next(); ifs.push(orExpr(0)); } clauses.push({ target: tg, it: it, ifs: ifs }); }
      return { t: 'comp', elt: elt, kv: kv, clauses: clauses, line: elt.line };
    }
    function fstring(s, line) {
      var parts = [], i = 0, lit = '';
      while (i < s.length) {
        var c = s[i];
        if (c === '{' && s[i + 1] === '{') { lit += '{'; i += 2; continue; }
        if (c === '}' && s[i + 1] === '}') { lit += '}'; i += 2; continue; }
        if (c === '{') {
          if (lit) { parts.push(lit); lit = ''; }
          var d = 1, j = i + 1, inq = '';
          while (j < s.length && d > 0) { var cj = s[j]; if (inq) { if (cj === inq) inq = ''; } else if (cj === '"' || cj === "'") inq = cj; else if (cj === '{') d++; else if (cj === '}') d--; j++; }
          var inner = s.slice(i + 1, j - 1), spec = '', conv = '', m = /^(.*?)(?:!([rs]))?(?::([^:}]*))?$/.exec(inner);
          // keep a colon that belongs to the expression (a dict, a lambda or a slice) by only taking the last :spec when it looks like a format spec
          var expSrc = inner, sm = /:([<>^]?[0-9]*\.?[0-9]*[a-z%]?)$/.exec(inner);
          if (sm && !/[\[({]/.test(inner.slice(inner.lastIndexOf(':'))) && inner.indexOf('lambda') < 0) { spec = sm[1]; expSrc = inner.slice(0, sm.index); }
          var cm = /!([rs])$/.exec(expSrc); if (cm) { conv = cm[1]; expSrc = expSrc.slice(0, cm.index); }
          var sub = parse('(' + expSrc + ')\n'); if (sub.length !== 1 || sub[0].t !== 'expr') throw new PSError('That f-string part is not an expression', line);
          parts.push({ e: sub[0].v, spec: spec, conv: conv }); i = j; continue;
        }
        lit += c; i++;
      }
      if (lit) parts.push(lit);
      return parts;
    }
    function atom() {
      var t = next(), line = t.line;
      if (t.t === 'NUM') return { t: 'num', v: t.v, line: line };
      if (t.t === 'STR') { var s = t.v; while (peek().t === 'STR') s += next().v; return { t: 'str', v: s, line: line }; }
      if (t.t === 'FSTR') return { t: 'fstr', parts: fstring(t.v, line), line: line };
      if (t.t === 'NAME') return { t: 'name', n: t.v, line: line };
      if (t.t === 'KW') {
        if (t.v === 'True') return { t: 'num', v: true, line: line };
        if (t.v === 'False') return { t: 'num', v: false, line: line };
      }
      if (t.t === 'NAME' || t.t === 'KW') { /* handled above or error below */ }
      if (t.t === 'OP') {
        if (t.v === '(') {
          if (acceptOp(')')) return { t: 'tuple', items: [], line: line };
          var e = expr();
          if (isKw('for')) { var cmp = comp(e, null); eatOp(')'); cmp.gen = true; return cmp; }
          if (isOp(',')) { var items = [e]; while (acceptOp(',')) { if (isOp(')')) break; items.push(expr()); } eatOp(')'); return { t: 'tuple', items: items, line: line }; }
          eatOp(')'); return e;
        }
        if (t.v === '[') {
          if (acceptOp(']')) return { t: 'list', items: [], line: line };
          var f = expr();
          if (isKw('for')) { var c2 = comp(f, null); eatOp(']'); return c2; }
          var its = [f]; while (acceptOp(',')) { if (isOp(']')) break; its.push(expr()); } eatOp(']'); return { t: 'list', items: its, line: line };
        }
        if (t.v === '{') {
          if (acceptOp('}')) return { t: 'dict', pairs: [], line: line };
          var k = expr();
          if (acceptOp(':')) {
            var v = expr();
            if (isKw('for')) { var c3 = comp(k, v); eatOp('}'); return c3; }
            var pairs = [[k, v]]; while (acceptOp(',')) { if (isOp('}')) break; var k2 = expr(); eatOp(':'); pairs.push([k2, expr()]); } eatOp('}'); return { t: 'dict', pairs: pairs, line: line };
          }
          err('Dictionaries need "key: value" pairs');
        }
      }
      if (t.t === 'KW' && t.v === 'None') return { t: 'none', line: line };
      p--; err('I did not expect ' + (t.t === 'NEWLINE' ? 'the end of the line' : t.t === 'EOF' ? 'the end of the script' : '"' + (t.v === undefined ? t.t : t.v) + '"') + ' here');
    }
    var out = []; while (peek().t !== 'EOF') { if (peek().t === 'NEWLINE') { next(); continue; } out.push(statement()); }
    return out;
  }
  /* None is a name in Python: treat it like a keyword-free literal */
  var origTokenize = tokenize; tokenize = function (s) { return origTokenize(s).map(function (t) { if (t.t === 'NAME' && t.v === 'None') return { t: 'KW', v: 'None', line: t.line }; if (t.t === 'NAME' && (t.v === 'True' || t.v === 'False')) return { t: 'KW', v: t.v, line: t.line }; return t; }); };

  /* ================= the interpreter ================= */
  var BLOCKED = { constructor: 1, __proto__: 1, prototype: 1, __defineGetter__: 1, __defineSetter__: 1, __lookupGetter__: 1, __lookupSetter__: 1, hasOwnProperty: 1, toString: 1, valueOf: 1, isPrototypeOf: 1, propertyIsEnumerable: 1, toLocaleString: 1 };
  var isDict = function (o) { return o !== null && typeof o === 'object' && !Array.isArray(o) && Object.getPrototypeOf(o) === null; };
  var newDict = function () { return Object.create(null); };
  var typeName = function (v) { return v === null || v === undefined ? 'NoneType' : typeof v === 'boolean' ? 'bool' : typeof v === 'number' ? (Number.isInteger(v) ? 'int' : 'float') : typeof v === 'string' ? 'str' : Array.isArray(v) ? 'list' : typeof v === 'function' ? 'function' : isDict(v) ? 'dict' : 'object'; };
  var truthy = function (v) { if (v === null || v === undefined || v === false || v === 0 || v === '') return false; if (Array.isArray(v)) return v.length > 0; if (isDict(v)) return Object.keys(v).length > 0; return true; };
  function repr(v) {
    if (v === null || v === undefined) return 'None'; if (v === true) return 'True'; if (v === false) return 'False';
    if (typeof v === 'string') return "'" + v.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\n/g, '\\n') + "'";
    if (typeof v === 'number') return fmtNum(v);
    if (Array.isArray(v)) return '[' + v.map(repr).join(', ') + ']';
    if (typeof v === 'function') return '<function ' + (v.psName || 'builtin') + '>';
    if (typeof v === 'object') { var ks = Object.keys(v); return '{' + ks.map(function (k) { return repr(k) + ': ' + repr(v[k]); }).join(', ') + '}'; }
    return String(v);
  }
  function fmtNum(n) { if (!isFinite(n)) return n !== n ? 'nan' : n > 0 ? 'inf' : '-inf'; if (Number.isInteger(n)) return String(n); var s = String(n); return s; }
  function str(v) { if (typeof v === 'string') return v; if (v === null || v === undefined) return 'None'; if (v === true) return 'True'; if (v === false) return 'False'; if (typeof v === 'number') return fmtNum(v); return repr(v); }
  function eq(a, b) {
    if (a === b) return true; if (a === undefined) a = null; if (b === undefined) b = null; if (a === b) return true;
    if (typeof a === 'boolean' && typeof b === 'number') return (a ? 1 : 0) === b; if (typeof b === 'boolean' && typeof a === 'number') return (b ? 1 : 0) === a;
    if (Array.isArray(a) && Array.isArray(b)) { if (a.length !== b.length) return false; for (var i = 0; i < a.length; i++) if (!eq(a[i], b[i])) return false; return true; }
    if (a && b && typeof a === 'object' && typeof b === 'object' && !Array.isArray(a) && !Array.isArray(b)) { var ka = Object.keys(a), kb = Object.keys(b); if (ka.length !== kb.length) return false; for (var j = 0; j < ka.length; j++) if (!eq(a[ka[j]], b[ka[j]])) return false; return true; }
    return false;
  }
  function cmp(a, b, line) {
    if (typeof a === 'boolean') a = a ? 1 : 0; if (typeof b === 'boolean') b = b ? 1 : 0;
    if (typeof a === 'number' && typeof b === 'number') return a < b ? -1 : a > b ? 1 : 0;
    if (typeof a === 'string' && typeof b === 'string') return a < b ? -1 : a > b ? 1 : 0;
    if (Array.isArray(a) && Array.isArray(b)) { for (var i = 0; i < Math.min(a.length, b.length); i++) { var c = cmp(a[i], b[i], line); if (c) return c; } return a.length - b.length; }
    throw new PSError('I cannot compare ' + typeName(a) + ' with ' + typeName(b), line);
  }

  function Scope(parent) { this.vars = Object.create(null); this.parent = parent || null; this.globals = null; }
  Scope.prototype.lookup = function (n) { for (var s = this; s; s = s.parent) if (n in s.vars) return s; return null; };

  function run(src, globals, opts) {
    opts = opts || {};
    var ast = parse(src), steps = 0, MAX = opts.maxSteps || 4000000, depth = 0, MAXD = 150, out = opts.print || function () { };
    var root0 = new Scope(null), B = builtins(), name;
    for (name in B) root0.vars[name] = B[name];
    for (name in (globals || {})) root0.vars[name] = globals[name];
    var tick = function (line) { if (++steps > MAX) throw new PSError('The script ran for too long and was stopped (a loop that never ends?)', line); };
    var RET = { k: 'ret' }, BRK = { k: 'brk' }, CNT = { k: 'cnt' };

    function builtins() {
      var b = {};
      var iter = function (v, line) { if (Array.isArray(v)) return v; if (typeof v === 'string') return Array.from(v); if (isDict(v)) return Object.keys(v); if (v && typeof v === 'object') return Object.keys(v); throw new PSError(typeName(v) + ' is not something you can loop over', line); };
      b.print = function () { out(Array.prototype.map.call(arguments, str).join(' ')); return null; };
      b.len = function (v) { if (typeof v === 'string' || Array.isArray(v)) return v.length; if (v && typeof v === 'object') return Object.keys(v).length; throw new PSError('len() needs a string, list or dict'); };
      b.range = function (a, bb, c) { var s = 0, e, st = 1; if (bb === undefined) e = a; else { s = a; e = bb; } if (c !== undefined) st = c; if (!st) throw new PSError('range() step cannot be 0'); var r = []; if (Math.abs((e - s) / st) > 2e6) throw new PSError('That range is too big'); if (st > 0) for (var i = s; i < e; i += st) r.push(i); else for (var j = s; j > e; j += st) r.push(j); return r; };
      b.str = function (v) { return v === undefined ? '' : str(v); };
      b.repr = repr;
      b.int = function (v, base) { if (typeof v === 'string') { var n = parseInt(v.trim(), base || 10); if (isNaN(n)) throw new PSError('int() cannot read "' + v + '"'); return n; } if (typeof v === 'boolean') return v ? 1 : 0; if (v === undefined) return 0; if (typeof v !== 'number') throw new PSError('int() needs a number or a string'); return v < 0 ? Math.ceil(v) : Math.floor(v); };
      b.float = function (v) { if (typeof v === 'string') { var n = parseFloat(v.trim()); if (isNaN(n)) throw new PSError('float() cannot read "' + v + '"'); return n; } if (v === undefined) return 0; return +v; };
      b.bool = function (v) { return truthy(v); };
      b.list = function (v) { return v === undefined ? [] : iter(v).slice(); };
      b.tuple = b.list;
      b.dict = function (v) { var d = newDict(); if (v) { if (Array.isArray(v)) v.forEach(function (p) { d[p[0]] = p[1]; }); else Object.keys(v).forEach(function (k) { d[k] = v[k]; }); } return d; };
      b.sum = function (v, s) { var t = s === undefined ? 0 : s; iter(v).forEach(function (x) { t += x; }); return t; };
      var pick = function (name, sign) { return function () { var a = arguments, list = a.length === 1 ? iter(a[0]) : Array.prototype.slice.call(a); var kw = null; if (list.length && list[list.length - 1] && typeof list[list.length - 1] === 'object' && !Array.isArray(list[list.length - 1]) && Object.getPrototypeOf(list[list.length - 1]) === Object.prototype && a.length > 1) { kw = list.pop(); } if (!list.length) throw new PSError(name + '() needs something to look at'); var key = kw && kw.key ? kw.key : null, best = list[0], bk = key ? key(best) : best; for (var i = 1; i < list.length; i++) { var k = key ? key(list[i]) : list[i]; if (cmp(k, bk) * sign > 0) { best = list[i]; bk = k; } } return best; }; };
      b.min = pick('min', -1); b.max = pick('max', 1);
      b.abs = Math.abs; b.round = function (v, nd) { if (!nd) return Math.round(v); var f = Math.pow(10, nd); return Math.round(v * f) / f; };
      b.sorted = function (v, kw) { var l = iter(v).slice(); return sortList(l, kw); };
      b.reversed = function (v) { return iter(v).slice().reverse(); };
      b.enumerate = function (v, s) { return iter(v).map(function (x, i) { return [i + (s || 0), x]; }); };
      b.zip = function () { var ls = Array.prototype.map.call(arguments, function (x) { return iter(x); }), n = Math.min.apply(null, ls.map(function (l) { return l.length; })); var r = []; for (var i = 0; i < n; i++) r.push(ls.map(function (l) { return l[i]; })); return r; };
      b.map = function (f, v) { return iter(v).map(function (x) { return f(x); }); };
      b.filter = function (f, v) { return iter(v).filter(function (x) { return f ? truthy(f(x)) : truthy(x); }); };
      b.any = function (v) { return iter(v).some(truthy); }; b.all = function (v) { return iter(v).every(truthy); };
      b.type = typeName; b.chr = function (n) { return String.fromCharCode(n); }; b.ord = function (s) { return String(s).charCodeAt(0); };
      b.isinstance = function (v, t) { var tn = typeName(v); var names = (Array.isArray(t) ? t : [t]).map(function (x) { return x && x.psName; }); return names.indexOf(tn) >= 0 || (tn === 'int' && names.indexOf('float') >= 0); };
      ['str', 'int', 'float', 'bool', 'list', 'dict'].forEach(function (n) { b[n].psName = n; });
      b.Exception = function (m) { var e = newDict(); e.message = m === undefined ? '' : str(m); return e; };
      b.sqrt = Math.sqrt; b.sin = Math.sin; b.cos = Math.cos; b.tan = Math.tan; b.atan2 = Math.atan2; b.floor = Math.floor; b.ceil = Math.ceil; b.pow = Math.pow; b.log = Math.log; b.exp = Math.exp; b.radians = function (d) { return d * Math.PI / 180; }; b.degrees = function (r) { return r * 180 / Math.PI; };
      b.pi = Math.PI; b.e = Math.E; b.random = Math.random; b.randint = function (a, c) { return a + Math.floor(Math.random() * (c - a + 1)); }; b.uniform = function (a, c) { return a + Math.random() * (c - a); };
      b.choice = function (l) { return l[Math.floor(Math.random() * l.length)]; };
      b.shuffle = function (l) { for (var i = l.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = l[i]; l[i] = l[j]; l[j] = t; } return l; };
      b.clamp = function (v, lo, hi) { return Math.max(lo, Math.min(hi, v)); };
      return b;
    }
    function sortList(l, kw) {
      var key = kw && kw.key ? kw.key : null, rev = kw && truthy(kw.reverse);
      var dec = l.map(function (v, i) { return { v: v, k: key ? key(v) : v, i: i }; });
      dec.sort(function (a, c) { var r = cmp(a.k, c.k); return (rev ? -r : r) || a.i - c.i; });
      for (var i = 0; i < l.length; i++) l[i] = dec[i].v; return l;
    }
    var STR = {
      upper: function (s) { return s.toUpperCase(); }, lower: function (s) { return s.toLowerCase(); }, strip: function (s, c) { return c ? s.replace(new RegExp('^[' + esc(c) + ']+|[' + esc(c) + ']+$', 'g'), '') : s.trim(); }, lstrip: function (s) { return s.replace(/^\s+/, ''); }, rstrip: function (s) { return s.replace(/\s+$/, ''); },
      split: function (s, sep, mx) { if (sep === undefined || sep === null) return s.split(/\s+/).filter(function (x) { return x !== ''; }); var parts = s.split(sep); if (mx >= 0 && parts.length > mx + 1) parts = parts.slice(0, mx).concat([parts.slice(mx).join(sep)]); return parts; },
      join: function (s, l) { return l.map(function (x) { if (typeof x !== 'string') throw new PSError('join() needs strings (use str() first)'); return x; }).join(s); },
      replace: function (s, a, b) { return s.split(a).join(b); }, startswith: function (s, p) { return Array.isArray(p) ? p.some(function (x) { return s.startsWith(x); }) : s.startsWith(p); }, endswith: function (s, p) { return Array.isArray(p) ? p.some(function (x) { return s.endsWith(x); }) : s.endsWith(p); },
      find: function (s, x, st) { return s.indexOf(x, st || 0); }, index: function (s, x) { var i = s.indexOf(x); if (i < 0) throw new PSError('That text was not found'); return i; }, count: function (s, x) { return x === '' ? s.length + 1 : s.split(x).length - 1; },
      title: function (s) { return s.replace(/\w\S*/g, function (w) { return w[0].toUpperCase() + w.slice(1).toLowerCase(); }); }, capitalize: function (s) { return s ? s[0].toUpperCase() + s.slice(1).toLowerCase() : s; }, swapcase: function (s) { return Array.from(s).map(function (c) { return c === c.toUpperCase() ? c.toLowerCase() : c.toUpperCase(); }).join(''); },
      isdigit: function (s) { return /^\d+$/.test(s); }, isalpha: function (s) { return /^[A-Za-zÀ-￿]+$/.test(s); }, isalnum: function (s) { return /^[A-Za-z0-9À-￿]+$/.test(s); }, isspace: function (s) { return /^\s+$/.test(s); }, isupper: function (s) { return s !== s.toLowerCase() && s === s.toUpperCase(); }, islower: function (s) { return s !== s.toUpperCase() && s === s.toLowerCase(); },
      splitlines: function (s) { return s.split(/\r?\n/); }, zfill: function (s, n) { while (s.length < n) s = '0' + s; return s; }, ljust: function (s, n, c) { while (s.length < n) s += (c || ' '); return s; }, rjust: function (s, n, c) { while (s.length < n) s = (c || ' ') + s; return s; }, center: function (s, n, c) { var l = true; while (s.length < n) { s = l ? s + (c || ' ') : (c || ' ') + s; l = !l; } return s; },
      format: function (s) { var a = Array.prototype.slice.call(arguments, 1), kw = a.length && a[a.length - 1] && typeof a[a.length - 1] === 'object' && !Array.isArray(a[a.length - 1]) ? a.pop() : {}, i = 0; return s.replace(/\{([^{}]*)\}/g, function (m, k) { var v = k === '' ? a[i++] : /^\d+$/.test(k) ? a[+k] : kw[k]; return str(v); }); },
      removeprefix: function (s, p) { return s.startsWith(p) ? s.slice(p.length) : s; }, removesuffix: function (s, p) { return p && s.endsWith(p) ? s.slice(0, -p.length) : s; }
    };
    var LIST = {
      append: function (l, v) { l.push(v); return null; }, extend: function (l, v) { v.forEach(function (x) { l.push(x); }); return null; }, insert: function (l, i, v) { l.splice(i, 0, v); return null; }, pop: function (l, i) { if (!l.length) throw new PSError('pop from an empty list'); return i === undefined ? l.pop() : l.splice(i < 0 ? l.length + i : i, 1)[0]; },
      remove: function (l, v) { for (var i = 0; i < l.length; i++) if (eq(l[i], v)) { l.splice(i, 1); return null; } throw new PSError('That value is not in the list'); }, index: function (l, v) { for (var i = 0; i < l.length; i++) if (eq(l[i], v)) return i; throw new PSError('That value is not in the list'); }, count: function (l, v) { return l.filter(function (x) { return eq(x, v); }).length; },
      sort: function (l, kw) { sortList(l, kw); return null; }, reverse: function (l) { l.reverse(); return null; }, copy: function (l) { return l.slice(); }, clear: function (l) { l.length = 0; return null; }
    };
    var DICT = {
      get: function (d, k, dflt) { return k in d ? d[k] : (dflt === undefined ? null : dflt); }, keys: function (d) { return Object.keys(d); }, values: function (d) { return Object.keys(d).map(function (k) { return d[k]; }); }, items: function (d) { return Object.keys(d).map(function (k) { return [k, d[k]]; }); },
      update: function (d, o) { Object.keys(o).forEach(function (k) { d[k] = o[k]; }); return null; }, pop: function (d, k, dflt) { if (k in d) { var v = d[k]; delete d[k]; return v; } if (dflt !== undefined) return dflt; throw new PSError('Key ' + repr(k) + ' is not in the dict'); }, setdefault: function (d, k, v) { if (!(k in d)) d[k] = v === undefined ? null : v; return d[k]; }, copy: function (d) { var n = newDict(); Object.keys(d).forEach(function (k) { n[k] = d[k]; }); return n; }, clear: function (d) { Object.keys(d).forEach(function (k) { delete d[k]; }); return null; }
    };
    function esc(s) { return String(s).replace(/[\\\]\[^-]/g, '\\$&'); }
    /* a method call on a built-in value: the value goes first */
    var own = function (t, n) { return Object.prototype.hasOwnProperty.call(t, n); };
    function method(o, n, line) {
      if (typeof o === 'string' && own(STR, n)) return function () { return STR[n].apply(null, [o].concat(Array.prototype.slice.call(arguments))); };
      if (Array.isArray(o) && own(LIST, n)) return function () { return LIST[n].apply(null, [o].concat(Array.prototype.slice.call(arguments))); };
      if (isDict(o) && own(DICT, n)) return function () { return DICT[n].apply(null, [o].concat(Array.prototype.slice.call(arguments))); };
      return undefined;
    }
    function getAttr(o, n, line) {
      if (o === null || o === undefined) throw new PSError('None has no "' + n + '"', line);
      var m = method(o, n, line); if (m) return m;
      if (own(BLOCKED, n) || (n[0] === '_' && n[1] === '_')) throw new PSError('"' + n + '" is not allowed', line);
      if (typeof o === 'object' && (isDict(o) || Object.prototype.hasOwnProperty.call(o, n))) { var v = o[n]; if (typeof v === 'function') return v.bind(o); return v === undefined ? null : v; }
      if (typeof o === 'function' && n === 'psName') return o.psName;
      throw new PSError(typeName(o) + ' has no "' + n + '"', line);
    }
    function getItem(o, i, line) {
      if (Array.isArray(o) || typeof o === 'string') { if (typeof i !== 'number') throw new PSError('A list or string needs a number as the index', line); var k = i < 0 ? o.length + i : i; if (k < 0 || k >= o.length) throw new PSError('The index ' + i + ' is out of range', line); return o[k]; }
      if (o && typeof o === 'object') { var key = String(i); if (own(BLOCKED, key)) throw new PSError('"' + key + '" is not allowed', line); if (!(isDict(o) || Object.prototype.hasOwnProperty.call(o, key))) throw new PSError('The key ' + repr(i) + ' was not found', line); var v = o[key]; return v === undefined ? null : v; }
      throw new PSError(typeName(o) + ' cannot be indexed', line);
    }
    function setItem(o, i, v, line) {
      if (Array.isArray(o)) { if (typeof i !== 'number') throw new PSError('A list needs a number as the index', line); var k = i < 0 ? o.length + i : i; if (k < 0 || k >= o.length) throw new PSError('The index ' + i + ' is out of range', line); o[k] = v; return; }
      if (o && typeof o === 'object') { var key = String(i); if (own(BLOCKED, key)) throw new PSError('"' + key + '" is not allowed', line); o[key] = v; return; }
      throw new PSError(typeName(o) + ' does not take items', line);
    }
    function binop(op, a, b, line) {
      switch (op) {
        case '+': if (typeof a === 'string' && typeof b === 'string') return a + b; if (Array.isArray(a) && Array.isArray(b)) return a.concat(b); if ((typeof a === 'number' || typeof a === 'boolean') && (typeof b === 'number' || typeof b === 'boolean')) return +a + +b; throw new PSError('I cannot add ' + typeName(a) + ' and ' + typeName(b) + (typeof a === 'string' || typeof b === 'string' ? ' (use str() to turn a number into text)' : ''), line);
        case '-': num(a, b, line); return a - b;
        case '*': if (typeof a === 'string' && typeof b === 'number') return b > 0 ? a.repeat(Math.min(b, 1e6)) : ''; if (typeof b === 'string' && typeof a === 'number') return a > 0 ? b.repeat(Math.min(a, 1e6)) : ''; if (Array.isArray(a) && typeof b === 'number') { var r = []; for (var i = 0; i < b; i++) r = r.concat(a); return r; } num(a, b, line); return a * b;
        case '/': num(a, b, line); if (!b) throw new PSError('You cannot divide by zero', line); return a / b;
        case '//': num(a, b, line); if (!b) throw new PSError('You cannot divide by zero', line); return Math.floor(a / b);
        case '%': if (typeof a === 'string') return STR.format.apply(null, [a.replace(/%[sd]/g, '{}')].concat(Array.isArray(b) ? b : [b])); num(a, b, line); if (!b) throw new PSError('You cannot divide by zero', line); return ((a % b) + b) % b;
        case '**': num(a, b, line); return Math.pow(a, b);
      }
    }
    function num(a, b, line) { if ((typeof a !== 'number' && typeof a !== 'boolean') || (typeof b !== 'number' && typeof b !== 'boolean')) throw new PSError('I cannot do that with ' + typeName(a) + ' and ' + typeName(b), line); }
    function contains(c, v, line) { if (typeof c === 'string') { if (typeof v !== 'string') throw new PSError('"in" on text needs text on the left', line); return c.indexOf(v) >= 0; } if (Array.isArray(c)) return c.some(function (x) { return eq(x, v); }); if (c && typeof c === 'object') return String(v) in c; throw new PSError(typeName(c) + ' does not support "in"', line); }
    function fmtSpec(v, spec) {
      if (!spec) return str(v);
      var m = /^([<>^]?)(0?)(\d*)(?:\.(\d+))?([a-z%]?)$/.exec(spec); if (!m) return str(v); m = [m[0], m[1], m[3], m[4], m[5], m[2]];
      var s; if (m[4] === 'f' || (m[3] !== undefined && typeof v === 'number')) s = Number(v).toFixed(m[3] === undefined ? 6 : +m[3]); else if (m[4] === 'd') s = String(Math.round(v)); else if (m[4] === '%') s = (v * 100).toFixed(m[3] === undefined ? 6 : +m[3]) + '%'; else s = str(v);
      var w = +m[2] || 0; if (m[5] && s.length < w) { var neg = s[0] === '-'; var body = neg ? s.slice(1) : s; while (body.length + (neg ? 1 : 0) < w) body = '0' + body; s = (neg ? '-' : '') + body; } if (s.length < w) { var pad = w - s.length; if (m[1] === '<' || (!m[1] && typeof v === 'string')) s += ' '.repeat(pad); else if (m[1] === '^') s = ' '.repeat(pad >> 1) + s + ' '.repeat(pad - (pad >> 1)); else s = ' '.repeat(pad) + s; }
      return s;
    }
    function iterate(v, line) { if (Array.isArray(v)) return v.slice(); if (typeof v === 'string') return Array.from(v); if (isDict(v)) return Object.keys(v); if (v && typeof v === 'object') return Object.keys(v); throw new PSError(typeName(v) + ' is not something you can loop over', line); }

    var AG = Object.create(null);   // names that always mean the top level ones (a page's state), so a function can write count += 1 without saying global
    if (opts.autoGlobals) opts.autoGlobals.forEach(function (n) { AG[n] = true; });
    function assign(target, v, scope, line) {
      if (target.t === 'name') { if ((scope.globals && scope.globals[target.n]) || AG[target.n]) { rootScope(scope).vars[target.n] = v; } else scope.vars[target.n] = v; return; }
      if (target.t === 'index') { setItem(ev(target.o, scope), ev(target.i, scope), v, line); return; }
      if (target.t === 'attr') { var o = ev(target.o, scope); if (o === null || typeof o !== 'object') throw new PSError('You cannot set "' + target.n + '" here', line); if (own(BLOCKED, target.n)) throw new PSError('"' + target.n + '" is not allowed', line); o[target.n] = v; return; }
      var items = target.items, vals = iterate(v, line);
      if (vals.length !== items.length) throw new PSError('I expected ' + items.length + ' values but got ' + vals.length, line);
      for (var i = 0; i < items.length; i++) assign(items[i], vals[i], scope, line);
    }
    function rootScope(s) { while (s.parent) s = s.parent; return s; }
    function makeFn(node, scope, name) {
      var fn = function () {
        if (depth === 0) steps = 0;   // a command run later gets a fresh allowance of steps
        var args = Array.prototype.slice.call(arguments), kw = null;
        if (fn.__kw) { kw = fn.__kw; fn.__kw = null; }
        return callPS(node, scope, args, kw, name);
      };
      fn.psName = name; fn.psNode = node; fn.psScope = scope; return fn;
    }
    function callPS(node, defScope, args, kw, name) {
      var sc = new Scope(defScope), ps = node.params, ai = 0, i;
      depth++;
      try {
        if (depth > MAXD) throw new PSError('Too many nested calls (a function that calls itself forever?)', node.line);
        for (i = 0; i < ps.length; i++) {
          var pr = ps[i];
          if (pr.rest) { sc.vars[pr.name] = args.slice(ai); ai = args.length; continue; }
          if (pr.kw) { var kd = newDict(); if (kw) Object.keys(kw).forEach(function (k) { if (!ps.some(function (q) { return q.name === k; })) kd[k] = kw[k]; }); sc.vars[pr.name] = kd; continue; }
          if (ai < args.length) sc.vars[pr.name] = args[ai++];
          else if (kw && pr.name in kw) sc.vars[pr.name] = kw[pr.name];
          else if (pr.def) sc.vars[pr.name] = ev(pr.def, defScope);
          else throw new PSError((name || 'The function') + ' needs a value for "' + pr.name + '"', node.line);
        }
        if (node.t === 'lambda') return ev(node.body, sc);
        var r = execBlock(node.body, sc);
        return r === RET ? (RET.v === undefined ? null : RET.v) : null;
      } finally { depth--; }
    }
    function callValue(f, args, kws, line, thisObj) {
      if (typeof f !== 'function') throw new PSError(typeName(f) + ' is not something you can call', line);
      var res;
      try {
        if (f.psNode) { var kw = null; if (kws && Object.keys(kws).length) kw = kws; res = callPS(f.psNode, f.psScope, args, kw, f.psName); }
        else { var a = args; if (kws && Object.keys(kws).length) { a = args.concat([kws]); } res = f.apply(thisObj, a); }
      } catch (e) { if (e && e.ps) { if (!e.line) e.line = line; throw e; } if (e instanceof RangeError) throw new PSError('That went too deep', line); throw (e && e.message !== undefined ? new PSError(String(e.message), line) : e); }
      return res === undefined ? null : res;
    }
    function ev(n, scope) {
      tick(n.line);
      switch (n.t) {
        case 'num': return n.v; case 'str': return n.v; case 'none': return null;
        case 'fstr': { var s = ''; for (var i = 0; i < n.parts.length; i++) { var p = n.parts[i]; if (typeof p === 'string') s += p; else { var v = ev(p.e, scope); s += p.conv === 'r' ? repr(v) : fmtSpec(v, p.spec); } } return s; }
        case 'name': { var sc = scope.lookup(n.n); if (!sc) throw new PSError('"' + n.n + '" is not defined', n.line); return sc.vars[n.n]; }
        case 'list': return n.items.map(function (x) { return ev(x, scope); });
        case 'tuple': return n.items.map(function (x) { return ev(x, scope); });
        case 'dict': { var d = newDict(); n.pairs.forEach(function (pr) { var k = ev(pr[0], scope); d[typeof k === 'string' ? k : str(k)] = ev(pr[1], scope); }); return d; }
        case 'bin': return binop(n.op, ev(n.a, scope), ev(n.b, scope), n.line);
        case 'neg': { var a = ev(n.a, scope); if (typeof a !== 'number' && typeof a !== 'boolean') throw new PSError('I cannot negate ' + typeName(a), n.line); return n.op === '-' ? -a : +a; }
        case 'not': return !truthy(ev(n.a, scope));
        case 'and': { var l = ev(n.a, scope); return truthy(l) ? ev(n.b, scope) : l; }
        case 'or': { var l2 = ev(n.a, scope); return truthy(l2) ? l2 : ev(n.b, scope); }
        case 'cond': return truthy(ev(n.c, scope)) ? ev(n.a, scope) : ev(n.b, scope);
        case 'cmp': { var left = ev(n.first, scope); for (var k = 0; k < n.ops.length; k++) { var right = ev(n.rest[k], scope), op = n.ops[k], ok;
              if (op === '==') ok = eq(left, right); else if (op === '!=') ok = !eq(left, right); else if (op === '<') ok = cmp(left, right, n.line) < 0; else if (op === '>') ok = cmp(left, right, n.line) > 0; else if (op === '<=') ok = cmp(left, right, n.line) <= 0; else if (op === '>=') ok = cmp(left, right, n.line) >= 0;
              else if (op === 'in') ok = contains(right, left, n.line); else if (op === 'not in') ok = !contains(right, left, n.line); else if (op === 'is') ok = left === right || (left == null && right == null); else ok = !(left === right || (left == null && right == null));
              if (!ok) return false; left = right; } return true; }
        case 'attr': return getAttr(ev(n.o, scope), n.n, n.line);
        case 'index': return getItem(ev(n.o, scope), ev(n.i, scope), n.line);
        case 'slice': { var o = ev(n.o, scope); if (typeof o !== 'string' && !Array.isArray(o)) throw new PSError(typeName(o) + ' cannot be sliced', n.line); var len = o.length, st = n.st ? ev(n.st, scope) : 1; if (!st) throw new PSError('A slice step cannot be 0', n.line);
          var lo = n.lo ? ev(n.lo, scope) : null, hi = n.hi ? ev(n.hi, scope) : null, fix = function (x, d) { if (x === null) return d; if (x < 0) x += len; return Math.max(st > 0 ? 0 : -1, Math.min(st > 0 ? len : len - 1, x)); };
          var from = fix(lo, st > 0 ? 0 : len - 1), to = fix(hi, st > 0 ? len : -1), out2 = []; if (st > 0) for (var q = from; q < to; q += st) out2.push(o[q]); else for (var q2 = from; q2 > to; q2 += st) out2.push(o[q2]);
          return typeof o === 'string' ? out2.join('') : out2; }
        case 'lambda': return makeFn(n, scope, 'lambda');
        case 'call': {
          var f, thisObj;
          if (n.f.t === 'attr') { var ob = ev(n.f.o, scope); f = getAttr(ob, n.f.n, n.f.line); thisObj = ob; } else f = ev(n.f, scope);
          var args = []; n.args.forEach(function (a) { if (a.t === 'spread') iterate(ev(a.v, scope), n.line).forEach(function (x) { args.push(x); }); else args.push(ev(a, scope)); });
          var kws = null; if (n.kws.length) { kws = {}; n.kws.forEach(function (kv) { kws[kv.k] = ev(kv.v, scope); }); }
          return callValue(f, args, kws, n.line, thisObj);
        }
        case 'comp': { var results = [], dd = n.kv ? newDict() : null;
          (function go(ci, sc2) { if (ci === n.clauses.length) { if (dd) { var kk = ev(n.elt, sc2); dd[typeof kk === 'string' ? kk : str(kk)] = ev(n.kv, sc2); } else results.push(ev(n.elt, sc2)); return; }
            var cl = n.clauses[ci]; iterate(ev(cl.it, sc2), n.line).forEach(function (item) { tick(n.line); var inner = new Scope(sc2); assign(cl.target, item, inner, n.line); for (var z = 0; z < cl.ifs.length; z++) if (!truthy(ev(cl.ifs[z], inner))) return; go(ci + 1, inner); }); })(0, scope);
          return dd || results; }
      }
      throw new PSError('I do not know how to run "' + n.t + '"', n.line);
    }
    function execBlock(list, scope) { for (var i = 0; i < list.length; i++) { var r = exec(list[i], scope); if (r) return r; } return null; }
    function exec(n, scope) {
      tick(n.line);
      switch (n.t) {
        case 'expr': ev(n.v, scope); return null;
        case 'pass': return null;
        case 'multi': return execBlock(n.body, scope);
        case 'assign': { var v = ev(n.v, scope); n.targets.forEach(function (t) { assign(t, v, scope, n.line); }); return null; }
        case 'aug': { var cur = ev(n.target, scope), r = binop(n.op, cur, ev(n.v, scope), n.line); if (Array.isArray(cur) && n.op === '+' && Array.isArray(r)) { cur.push.apply(cur, r.slice(cur.length)); r = cur; } assign(n.target, r, scope, n.line); return null; }
        case 'def': { var fn = makeFn(n, scope, n.name); if (n.decorators) for (var i = n.decorators.length - 1; i >= 0; i--) { var dec = ev(n.decorators[i], scope); var rr = callValue(dec, [fn], null, n.line); if (rr !== null) fn = rr; } scope.vars[n.name] = fn; return null; }
        case 'return': RET.v = n.v ? ev(n.v, scope) : null; return RET;
        case 'break': return BRK; case 'continue': return CNT;
        case 'global': scope.globals = scope.globals || {}; n.names.forEach(function (x) { scope.globals[x] = true; }); return null;
        case 'del': { var tg = n.v; (tg.t === 'tuple' ? tg.items : [tg]).forEach(function (t) { if (t.t === 'index') { var o = ev(t.o, scope), k = ev(t.i, scope); if (Array.isArray(o)) o.splice(k < 0 ? o.length + k : k, 1); else delete o[k]; } else if (t.t === 'name') delete scope.vars[t.n]; }); return null; }
        case 'if': { for (var b = 0; b < n.branches.length; b++) if (truthy(ev(n.branches[b].c, scope))) return execBlock(n.branches[b].b, scope); return n.els ? execBlock(n.els, scope) : null; }
        case 'while': { while (truthy(ev(n.c, scope))) { tick(n.line); var r1 = execBlock(n.body, scope); if (r1 === RET) return r1; if (r1 === BRK) break; } return null; }
        case 'for': { var items = iterate(ev(n.it, scope), n.line); for (var j = 0; j < items.length; j++) { tick(n.line); assign(n.target, items[j], scope, n.line); var r2 = execBlock(n.body, scope); if (r2 === RET) return r2; if (r2 === BRK) break; } return null; }
        case 'raise': { var val = n.v ? ev(n.v, scope) : 'Error'; throw new PSError(val && typeof val === 'object' && 'message' in val ? str(val.message) : str(val), n.line); }
        case 'try': {
          var res = null;
          try {
            var finished = false;   // the else block runs only when the try block ended without a problem (and without return or break)
            try { res = execBlock(n.body, scope); finished = true; }
            catch (e) {
              if (!(e && e.ps) && !(e && e.message !== undefined)) throw e; if (e && e.ps && /ran for too long/.test(e.message)) throw e;
              if (!n.hs.length) throw e;
              var h0 = n.hs[0]; if (h0.name) scope.vars[h0.name] = (function () { var d = newDict(); d.message = e.message; return d; })(); res = execBlock(h0.b, scope);
            }
            if (finished && n.els && !res) res = execBlock(n.els, scope);
          } finally { if (n.fin) { var fr = execBlock(n.fin, scope); if (fr) res = fr; } }
          return res;
        }
      }
      throw new PSError('I do not know how to run "' + n.t + '"', n.line);
    }
    if (opts.onScope) opts.onScope(root0);
    var top = execBlock(ast, root0);
    // a running script can be given more code later (exec) or asked for the value of an expression (evalExpr); pieces of code are only read once
    var cache = Object.create(null);
    return {
      scope: root0,
      call: function (fn, args) { return callValue(fn, args || [], null, 0); },
      declare: function (n) { AG[n] = true; },
      exec: function (code) { var a = cache['x' + code] || (cache['x' + code] = parse(code)); steps = 0; depth = 0; return execBlock(a, root0); },
      evalExpr: function (code) { var a = cache['e' + code] || (cache['e' + code] = parse('__r__ = (' + code + ')')); steps = 0; depth = 0; execBlock(a, root0); var v = root0.vars.__r__; return v === undefined ? null : v; }
    };
  }

  PS.PSError = PSError;
  PS.isDict = isDict; PS.newDict = newDict;
  PS.parse = parse;
  PS.run = run;
  PS.repr = repr;
  /* does this source look like PluginScript (and not JavaScript)? */
  PS.looksLike = function (code) {
    code = String(code || ''); if (/^\s*#\s*(language|lang)\s*[:=]\s*pluginscript/im.test(code)) return true; if (/^\s*\/\/\s*(language|lang)\s*[:=]\s*(js|javascript)/im.test(code)) return false;
    if (/\bapi\./.test(code) || /\bfunction\s*\(|=>|;\s*$/m.test(code) && !/^\s*#/m.test(code)) return false;
    return /^\s*#/m.test(code) || /^\s*(helping |def |@command|command\(|on\(|for \w+ in |if .*:\s*$)/m.test(code);
  };
})(typeof window !== 'undefined' ? window : globalThis);
