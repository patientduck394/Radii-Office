function OmiRipple() {
'use strict';
/* ---- ripple 1-parse.js ---- */
/* Ripple, part 1: the lexer and the parser. Ripple is a Python-like language: indentation makes blocks, colons start them, and
   def / class / if / elif / else / for / while / try / except / with / lambda / f-strings / comprehensions all work the way you expect. */
const SynErr = (msg, line, col) => { const e = new Error(msg); e.rpSyntax = true; e.line = line || 1; e.col = col || 0; return e; };
const KW = new Set(['False', 'None', 'True', 'and', 'as', 'assert', 'async', 'await', 'break', 'class', 'continue', 'def', 'del', 'elif', 'else', 'except', 'finally', 'for', 'from', 'global', 'if', 'import', 'in', 'is', 'lambda', 'nonlocal', 'not', 'or', 'pass', 'raise', 'return', 'try', 'while', 'with', 'yield']);
const OPS3 = ['**=', '//=', '>>=', '<<=', '...'], OPS2 = ['->', ':=', '==', '!=', '<=', '>=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '@=', '**', '//', '<<', '>>'];
const ESC = { n: '\n', t: '\t', r: '\r', '0': '\0', a: '\x07', b: '\b', f: '\f', v: '\v', '\\': '\\', "'": "'", '"': '"' };
function unesc(s, line) {
  return s.replace(/\\(x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|U[0-9a-fA-F]{8}|\n|.)/gs, (m, c) => {
    if (c === '\n') return '';
    if (c[0] === 'x' && c.length === 3) return String.fromCharCode(parseInt(c.slice(1), 16));
    if (c[0] === 'u' && c.length === 5) return String.fromCharCode(parseInt(c.slice(1), 16));
    if (c[0] === 'U' && c.length === 9) return String.fromCodePoint(parseInt(c.slice(1), 16));
    return ESC[c] !== undefined ? ESC[c] : m;
  });
}
// the pieces of an f-string: text, and {expression!conversion:spec}
function fparts(body, raw, line, spec) {
  const parts = []; let lit = '', i = 0; const n = body.length;
  const flush = () => { if (lit) { parts.push({ s: raw ? lit : unesc(lit, line) }); lit = ''; } };
  while (i < n) {
    const c = body[i];
    if (c === '{') {
      if (body[i + 1] === '{' && !spec) { lit += '{'; i += 2; continue; }
      let j = i + 1, d = 0, q = null;
      for (; j < n; j++) { const x = body[j]; if (q) { if (x === '\\') j++; else if (x === q) q = null; continue; } if (x === '"' || x === "'") q = x; else if ('([{'.includes(x)) d++; else if (')]}'.includes(x)) { if (x === '}' && d === 0) break; d--; } }
      if (j >= n) throw SynErr("f-string: expecting '}'", line);
      let inner = body.slice(i + 1, j), conv = null, sp = null;
      // split off !r and :spec at the top level
      let dd = 0, qq = null, cut = -1, cut2 = -1;
      for (let k = 0; k < inner.length; k++) { const x = inner[k]; if (qq) { if (x === qq) qq = null; continue; } if (x === '"' || x === "'") qq = x; else if ('([{'.includes(x)) dd++; else if (')]}'.includes(x)) dd--; else if (dd === 0) { if (x === '!' && inner[k + 1] !== '=' && cut < 0 && cut2 < 0) cut = k; else if (x === ':' && cut2 < 0) { cut2 = k; break; } } }
      if (cut2 >= 0) { sp = inner.slice(cut2 + 1); inner = inner.slice(0, cut2); }
      if (cut >= 0) { conv = inner.slice(cut + 1).trim(); inner = inner.slice(0, cut); }
      let dbg = null; const mm = /^(.*[^=!<>])=\s*$/s.exec(inner); if (mm && !/[=!<>]=\s*$/.test(inner)) { dbg = inner; inner = mm[1]; if (!conv && sp == null) conv = 'r'; }
      flush(); if (dbg != null) parts.push({ s: dbg });
      parts.push({ src: inner, line: line, conv: conv, spec: sp != null ? fparts(sp, raw, line, true) : null });
      i = j + 1; continue;
    }
    if (c === '}') { if (body[i + 1] === '}') { lit += '}'; i += 2; continue; } throw SynErr("f-string: single '}' is not allowed", line); }
    lit += c; i++;
  }
  flush(); return parts;
}
function lex(src) {
  src = src.replace(/\r\n?/g, '\n'); const toks = [], ind = [0], n = src.length; let i = 0, line = 1, ls = 0, depth = 0, bol = true;
  const push = (t, v, x) => { const k = { t: t, v: v, line: line, col: i - ls }; if (x) Object.assign(k, x); toks.push(k); return k; };
  while (i < n) {
    if (bol && depth === 0) {
      let j = i, w = 0; while (j < n && (src[j] === ' ' || src[j] === '\t')) { w += src[j] === '\t' ? 8 - (w % 8) : 1; j++; }
      if (j >= n) { i = j; break; }
      if (src[j] === '\n' || src[j] === '#') { while (j < n && src[j] !== '\n') j++; i = j; if (i < n) { i++; line++; ls = i; } continue; }
      i = j;
      if (w > ind[ind.length - 1]) { ind.push(w); push('indent'); }
      else while (w < ind[ind.length - 1]) { ind.pop(); push('dedent'); if (w > ind[ind.length - 1]) throw SynErr('unindent does not match any outer indentation level', line, 0); }
      bol = false;
    }
    const c = src[i];
    if (c === ' ' || c === '\t') { i++; continue; }
    if (c === '#') { while (i < n && src[i] !== '\n') i++; continue; }
    if (c === '\n') { i++; if (depth === 0 && toks.length && toks[toks.length - 1].t !== 'nl') toks.push({ t: 'nl', line: line, col: 0 }); line++; ls = i; if (depth === 0) bol = true; continue; }
    if (c === '\\' && src[i + 1] === '\n') { i += 2; line++; ls = i; continue; }
    // strings (with their prefix)
    const sm = /^([rRbBuUfF]{0,2})('''|"""|'|")/.exec(src.slice(i, i + 5));
    if (sm && /^[rRbBuUfF]*$/.test(sm[1]) && (sm[1] === '' || /^(r|b|u|f|rb|br|fr|rf)$/i.test(sm[1]))) {
      const pre = sm[1].toLowerCase(), q = sm[2], raw = pre.includes('r'), isf = pre.includes('f'), startLine = line, col = i - ls; i += sm[0].length; let body = '';
      for (;;) {
        if (i >= n) throw SynErr('unterminated string literal', startLine, col);
        if (src.startsWith(q, i)) { i += q.length; break; }
        const x = src[i];
        if (x === '\n') { if (q.length === 1) throw SynErr('unterminated string literal', startLine, col); line++; ls = i + 1; }
        if (x === '\\' && i + 1 < n) { body += x + src[i + 1]; if (src[i + 1] === '\n') { line++; ls = i + 2; } i += 2; continue; }
        body += x; i++;
      }
      if (isf) toks.push({ t: 'fstr', parts: fparts(body, raw, startLine), line: startLine, col: col });
      else toks.push({ t: 'str', v: raw ? body : unesc(body, startLine), line: startLine, col: col });
      continue;
    }
    if (/[A-Za-z_]/.test(c) || c.charCodeAt(0) > 127) { let j = i + 1; while (j < n && (/[A-Za-z0-9_]/.test(src[j]) || src.charCodeAt(j) > 127)) j++; const w = src.slice(i, j); push(KW.has(w) ? 'kw' : 'name', w); i = j; continue; }
    if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1] || ''))) {
      const m = /^(0[xX][0-9a-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|(?:[0-9][0-9_]*)?\.?[0-9_]*(?:[eE][+-]?[0-9]+)?)/.exec(src.slice(i));
      let t = m[0]; if (/^[0-9][0-9_]*\.$/.test(t) && /[A-Za-z_]/.test(src[i + t.length] || '')) t = t.slice(0, -1);   // 1.real is not a thing, but 1..x is not either: keep the dot for attributes
      const txt = t.replace(/_/g, ''); const v = /^0[bB]/.test(txt) ? parseInt(txt.slice(2), 2) : /^0[oO]/.test(txt) ? parseInt(txt.slice(2), 8) : /^0[xX]/.test(txt) ? parseInt(txt, 16) : parseFloat(txt);
      if (isNaN(v)) throw SynErr('invalid number', line, i - ls); push('num', v); i += t.length; continue;
    }
    const s3 = src.substr(i, 3), s2 = src.substr(i, 2);
    if (OPS3.includes(s3)) { push('op', s3); i += 3; continue; }
    if (OPS2.includes(s2)) { push('op', s2); i += 2; continue; }
    if ('+-*/%@&|^~<>()[]{},:.;='.includes(c)) { if ('([{'.includes(c)) depth++; else if (')]}'.includes(c)) depth = Math.max(0, depth - 1); push('op', c); i++; continue; }
    throw SynErr("unexpected character '" + c + "'", line, i - ls);
  }
  if (toks.length && toks[toks.length - 1].t !== 'nl') toks.push({ t: 'nl', line: line, col: 0 });
  while (ind.length > 1) { ind.pop(); toks.push({ t: 'dedent', line: line, col: 0 }); }
  toks.push({ t: 'eof', line: line, col: 0 }); return toks;
}
const AUG = new Set(['+=', '-=', '*=', '/=', '//=', '%=', '**=', '>>=', '<<=', '&=', '|=', '^=', '@=']);
function parseProgram(src, asExpr) {
  const toks = lex(src); let p = 0;
  const tk = () => toks[p], isOp = (v) => toks[p].t === 'op' && toks[p].v === v, isKw = (v) => toks[p].t === 'kw' && toks[p].v === v;
  const eatOp = (v) => (isOp(v) ? (p++, true) : false), eatKw = (v) => (isKw(v) ? (p++, true) : false);
  const bad = (m, t) => { t = t || toks[p]; return SynErr(m || 'invalid syntax', t.line, t.col); };
  const wantOp = (v, m) => { if (!isOp(v)) throw bad(m || "expected '" + v + "'"); return toks[p++]; };
  const wantName = (m) => { if (toks[p].t !== 'name') throw bad(m || 'expected a name'); return toks[p++].v; };
  const sub = (s, line) => { const q = parseProgram('(' + s + ')', true); (function fix(o) { if (o && typeof o === 'object') { if (o.line != null) o.line = line; for (const k in o) if (k !== 'line') fix(o[k]); } })(q); return q; };
  // ----- expressions -----
  function exprStart() { const t = toks[p]; return t.t === 'name' || t.t === 'num' || t.t === 'str' || t.t === 'fstr' || (t.t === 'kw' && /^(None|True|False|not|lambda|await)$/.test(t.v)) || (t.t === 'op' && /^[\(\[\{\-\+~\*]$|^\.\.\.$/.test(t.v)); }
  function testlist(star) {   // a, b, c  -> a tuple when there is a comma
    const first = item(star); if (!isOp(',')) return first;
    const els = [first], line = first.line; while (eatOp(',')) { if (!exprStart()) break; els.push(item(star)); }
    return { k: 'tuple', els: els, line: line };
  }
  function item(star) { if (star && isOp('*')) { const t = toks[p++]; return { k: 'star', v: bitor(), line: t.line }; } return test(); }
  function test() {
    if (isKw('lambda')) return lambda();
    const c = orTest();
    if (isKw('if')) { const t = toks[p++]; const cond = orTest(); if (!eatKw('else')) throw bad("expected 'else' in the conditional expression"); const o = test(); return { k: 'ifx', c: cond, a: c, b: o, line: t.line }; }
    if (isOp(':=') && c.k === 'name') { const t = toks[p++]; return { k: 'walrus', name: c.v, v: test(), line: t.line }; }
    return c;
  }
  function lambda() { const t = toks[p++]; const params = paramList(':'); wantOp(':'); return { k: 'lambda', params: params, body: test(), line: t.line }; }
  function orTest() { let l = andTest(); while (isKw('or')) { const t = toks[p++]; l = { k: 'or', l: l, r: andTest(), line: t.line }; } return l; }
  function andTest() { let l = notTest(); while (isKw('and')) { const t = toks[p++]; l = { k: 'and', l: l, r: notTest(), line: t.line }; } return l; }
  function notTest() { if (isKw('not')) { const t = toks[p++]; return { k: 'not', v: notTest(), line: t.line }; } return comparison(); }
  function comparison() {
    const first = bitor(); const ops = [], rest = []; let line = first.line;
    for (;;) {
      const t = toks[p]; let op = null;
      if (t.t === 'op' && /^(<|>|==|>=|<=|!=)$/.test(t.v)) { op = t.v; p++; }
      else if (isKw('in')) { op = 'in'; p++; }
      else if (isKw('not') && toks[p + 1].t === 'kw' && toks[p + 1].v === 'in') { op = 'not in'; p += 2; }
      else if (isKw('is')) { p++; op = eatKw('not') ? 'is not' : 'is'; }
      else break;
      ops.push(op); rest.push(bitor()); line = t.line;
    }
    return ops.length ? { k: 'cmp', first: first, ops: ops, rest: rest, line: line } : first;
  }
  const LV = [['|'], ['^'], ['&'], ['<<', '>>'], ['+', '-'], ['*', '/', '//', '%', '@']];
  function lvl(i) { if (i === LV.length) return factor(); let l = lvl(i + 1); while (toks[p].t === 'op' && LV[i].includes(toks[p].v)) { const o = toks[p++]; l = { k: 'bin', op: o.v, l: l, r: lvl(i + 1), line: o.line }; } return l; }
  function bitor() { return lvl(0); }
  function factor() { const t = toks[p]; if (t.t === 'op' && (t.v === '-' || t.v === '+' || t.v === '~')) { p++; return { k: 'un', op: t.v, v: factor(), line: t.line }; } return power(); }
  function power() { const l = awaitX(); if (isOp('**')) { const t = toks[p++]; return { k: 'bin', op: '**', l: l, r: factor(), line: t.line }; } return l; }
  function awaitX() { if (isKw('await')) { const t = toks[p++]; return { k: 'await', v: awaitX(), line: t.line }; } return trailers(atom()); }
  function trailers(e) {
    for (;;) {
      const t = toks[p];
      if (t.t !== 'op') return e;
      if (t.v === '.') { p++; const nm = toks[p]; if (nm.t !== 'name' && nm.t !== 'kw') throw bad('expected a name after the dot'); p++; e = { k: 'attr', o: e, name: nm.v, line: nm.line }; }
      else if (t.v === '(') { p++; e = callArgs(e, t); }
      else if (t.v === '[') { p++; e = { k: 'index', o: e, i: subscript(), line: t.line }; wantOp(']'); }
      else return e;
    }
  }
  function callArgs(f, t) {
    const args = [], kw = [];
    while (!isOp(')')) {
      if (isOp('*')) { const s = toks[p++]; args.push({ k: 'star', v: test(), line: s.line }); }
      else if (isOp('**')) { p++; kw.push({ dstar: true, v: test() }); }
      else if (toks[p].t === 'name' && toks[p + 1].t === 'op' && toks[p + 1].v === '=') { const nm = toks[p].v; p += 2; kw.push({ name: nm, v: test() }); }
      else { const e = test(); if (isKw('for')) args.push(comp('list', e, t)); else args.push(e); }
      if (!eatOp(',')) break;
    }
    wantOp(')', "expected ')' to close the call"); return { k: 'call', f: f, args: args, kw: kw, line: t.line };
  }
  function subscript() {
    const one = () => { const t = toks[p]; let lo = null, hi = null, st = null; if (!isOp(':')) lo = test(); if (!isOp(':')) return lo; p++; if (!isOp(':') && !isOp(']') && !isOp(',')) hi = test(); if (eatOp(':')) { if (!isOp(']') && !isOp(',')) st = test(); } return { k: 'slice', lo: lo, hi: hi, st: st, line: t.line }; };
    const f = one(); if (!isOp(',')) return f; const els = [f]; while (eatOp(',')) { if (isOp(']')) break; els.push(one()); } return { k: 'tuple', els: els, line: f.line };
  }
  function compFor() {
    const fors = [];
    while (isKw('for') || (isKw('async') && toks[p + 1].v === 'for')) {
      if (isKw('async')) p++; p++; const target = targetList(); if (!eatKw('in')) throw bad("expected 'in'"); const it = orTest(); const conds = []; while (isKw('if')) { p++; conds.push(orTestNoCond()); }
      fors.push({ target: target, it: it, conds: conds });
    }
    return fors;
  }
  const orTestNoCond = () => { const c = orTest(); return c; };
  function comp(kind, el, t, el2) { return { k: 'comp', kind: kind, el: el, el2: el2, fors: compFor(), line: t.line }; }
  function atom() {
    const t = toks[p];
    if (t.t === 'num') { p++; return { k: 'num', v: t.v, line: t.line }; }
    if (t.t === 'str' || t.t === 'fstr') {
      const parts = []; while (toks[p].t === 'str' || toks[p].t === 'fstr') { const x = toks[p++]; if (x.t === 'str') parts.push({ s: x.v }); else x.parts.forEach((q) => parts.push(q)); }
      const conv = (ps) => ps.map((q) => q.s != null ? q : { e: sub(q.src, q.line || t.line), conv: q.conv, spec: q.spec ? conv(q.spec) : null });
      if (parts.every((q) => q.s != null)) return { k: 'str', v: parts.map((q) => q.s).join(''), line: t.line };
      return { k: 'fstr', parts: conv(parts), line: t.line };
    }
    if (t.t === 'name') { p++; return { k: 'name', v: t.v, line: t.line }; }
    if (t.t === 'kw') {
      if (t.v === 'None') { p++; return { k: 'const', v: null, line: t.line }; } if (t.v === 'True') { p++; return { k: 'const', v: true, line: t.line }; } if (t.v === 'False') { p++; return { k: 'const', v: false, line: t.line }; }
      if (t.v === 'yield') throw SynErr('yield is not supported in Ripple yet (use a list instead)', t.line, t.col);
    }
    if (t.t === 'op') {
      if (t.v === '...') { p++; return { k: 'const', v: null, line: t.line }; }
      if (t.v === '(') {
        p++; if (eatOp(')')) return { k: 'tuple', els: [], line: t.line };
        const f = item(true); if (isKw('for')) { const c = comp('list', f, t); wantOp(')'); return c; }
        if (isOp(',')) { const els = [f]; while (eatOp(',')) { if (isOp(')')) break; els.push(item(true)); } wantOp(')', "expected ')'"); return { k: 'tuple', els: els, line: t.line }; }
        wantOp(')', "expected ')' to close the bracket"); return f.k === 'star' ? { k: 'tuple', els: [f], line: t.line } : { k: 'paren', v: f, line: t.line };
      }
      if (t.v === '[') {
        p++; if (eatOp(']')) return { k: 'list', els: [], line: t.line };
        const f = item(true); if (isKw('for')) { const c = comp('list', f, t); wantOp(']'); return c; }
        const els = [f]; while (eatOp(',')) { if (isOp(']')) break; els.push(item(true)); } wantOp(']', "expected ']' to close the list"); return { k: 'list', els: els, line: t.line };
      }
      if (t.v === '{') {
        p++; if (eatOp('}')) return { k: 'dict', items: [], line: t.line };
        if (isOp('**')) { p++; const first = { dstar: true, v: bitor() }; return dictRest([first], t); }
        const f = item(true);
        if (isOp(':')) { p++; const v = test(); if (isKw('for')) { const c = comp('dict', f, t, v); wantOp('}'); return c; } return dictRest([{ k: f, v: v }], t); }
        if (isKw('for')) { const c = comp('set', f, t); wantOp('}'); return c; }
        const els = [f]; while (eatOp(',')) { if (isOp('}')) break; els.push(item(true)); } wantOp('}', "expected '}' to close the set"); return { k: 'set', els: els, line: t.line };
      }
    }
    throw bad(t.t === 'nl' || t.t === 'eof' ? 'unexpected end of the line' : t.t === 'dedent' || t.t === 'indent' ? 'unexpected indent' : 'invalid syntax');
  }
  function dictRest(items, t) {
    while (eatOp(',')) { if (isOp('}')) break; if (isOp('**')) { p++; items.push({ dstar: true, v: bitor() }); continue; } const k = test(); wantOp(':', "expected ':' after the dictionary key"); items.push({ k: k, v: test() }); }
    wantOp('}', "expected '}' to close the dictionary"); return { k: 'dict', items: items, line: t.line };
  }
  function targetList() {   // for a, b in ...   (stops before 'in')
    const first = tgtItem(); if (!isOp(',')) return toTarget(first);
    const els = [first]; while (eatOp(',')) { if (isKw('in') || isOp('=')) break; els.push(tgtItem()); } return toTarget({ k: 'tuple', els: els, line: first.line });
  }
  function tgtItem() { if (isOp('*')) { const t = toks[p++]; return { k: 'star', v: bitor(), line: t.line }; } return bitor(); }
  function toTarget(e) {
    if (e.k === 'paren') return toTarget(e.v);
    if (e.k === 'name' || e.k === 'attr' || e.k === 'index') return e;
    if (e.k === 'tuple' || e.k === 'list') return { k: 'tuple', els: e.els.map(toTarget), line: e.line };
    if (e.k === 'star') return { k: 'star', v: toTarget(e.v), line: e.line };
    throw SynErr('cannot assign to this: it is not a name, attribute or item', e.line);
  }
  function paramList(end) {
    const ps = []; let seenStar = false;
    while (!isOp(end)) {
      if (isOp('/')) { p++; if (!eatOp(',')) break; continue; }
      if (isOp('*')) { p++; if (toks[p].t === 'name') { ps.push({ name: toks[p++].v, star: '*' }); if (end === ')' && isOp(':')) { p++; test(); } } seenStar = true; if (!eatOp(',')) break; continue; }
      if (isOp('**')) { p++; ps.push({ name: wantName(), star: '**' }); if (end === ')' && isOp(':')) { p++; test(); } if (!eatOp(',')) break; continue; }
      const name = wantName('expected a parameter name'); let def; if (end === ')' && isOp(':')) { p++; test(); }
      if (eatOp('=')) def = test(); ps.push({ name: name, def: def, kwonly: seenStar }); if (!eatOp(',')) break;
    }
    return ps;
  }
  // ----- statements -----
  function endSimple() { if (toks[p].t === 'nl') { p++; return; } if (toks[p].t === 'eof' || toks[p].t === 'dedent') return; throw bad(); }
  function suite() {
    wantOp(':', "expected ':' at the end of this line");
    if (toks[p].t === 'nl') {
      p++; if (toks[p].t !== 'indent') throw bad('expected an indented block here');
      p++; const body = []; while (toks[p].t !== 'dedent' && toks[p].t !== 'eof') { if (toks[p].t === 'indent') throw bad('unexpected indent'); stmt(body); }
      if (toks[p].t === 'dedent') p++; return body;
    }
    const body = []; simple(body); return body;
  }
  function stmt(out) {
    const t = toks[p];
    if (t.t === 'nl') { p++; return; }
    if (t.t === 'op' && t.v === '@') {
      const decos = []; while (isOp('@')) { p++; decos.push(test()); if (toks[p].t !== 'nl') throw bad(); p++; }
      if (isKw('async')) p++;
      if (!isKw('def') && !isKw('class')) throw bad("a decorator must sit above a 'def' or a 'class'");
      const d = isKw('def') ? defn() : classdef(); d.decos = decos; out.push(d); return;
    }
    if (t.t === 'kw') {
      switch (t.v) {
        case 'if': { p++; const tests = [test()], blocks = [suite()]; let els = null; while (isKw('elif')) { p++; tests.push(test()); blocks.push(suite()); } if (eatKw('else')) els = suite(); out.push({ k: 'if', tests: tests, blocks: blocks, els: els, line: t.line }); return; }
        case 'while': { p++; const c = test(), body = suite(); let els = null; if (eatKw('else')) els = suite(); out.push({ k: 'while', c: c, body: body, els: els, line: t.line }); return; }
        case 'for': { p++; const tg = targetList(); if (!eatKw('in')) throw bad("expected 'in' in this for loop"); const it = testlist(true), body = suite(); let els = null; if (eatKw('else')) els = suite(); out.push({ k: 'for', target: tg, it: it, body: body, els: els, line: t.line }); return; }
        case 'async': { p++; if (!isKw('def') && !isKw('for') && !isKw('with')) throw bad(); stmt(out); return; }
        case 'def': out.push(defn()); return;
        case 'class': out.push(classdef()); return;
        case 'try': return void out.push(tryst());
        case 'with': { p++; const items = []; do { const e = test(); let as = null; if (eatKw('as')) as = toTarget(bitor()); items.push({ e: e, as: as }); } while (eatOp(',')); out.push({ k: 'with', items: items, body: suite(), line: t.line }); return; }
      }
    }
    simple(out);
  }
  function simple(out) {
    for (;;) { out.push(simpleOne()); if (eatOp(';')) { if (toks[p].t === 'nl') break; continue; } break; }
    endSimple();
  }
  function dotted() { let s = wantName('expected a module name'); while (isOp('.')) { p++; s += '.' + wantName(); } return s; }
  function simpleOne() {
    const t = toks[p];
    if (t.t === 'kw') {
      switch (t.v) {
        case 'pass': p++; return { k: 'pass', line: t.line };
        case 'break': p++; return { k: 'break', line: t.line };
        case 'continue': p++; return { k: 'continue', line: t.line };
        case 'return': { p++; let v = null; if (toks[p].t !== 'nl' && toks[p].t !== 'eof' && !isOp(';')) v = testlist(true); return { k: 'return', v: v, line: t.line }; }
        case 'raise': { p++; let e = null, from = null; if (toks[p].t !== 'nl' && toks[p].t !== 'eof') { e = test(); if (eatKw('from')) from = test(); } return { k: 'raise', e: e, from: from, line: t.line }; }
        case 'global': case 'nonlocal': { p++; const names = [wantName()]; while (eatOp(',')) names.push(wantName()); return { k: t.v, names: names, line: t.line }; }
        case 'del': { p++; const ts = [toTarget(bitor())]; while (eatOp(',')) ts.push(toTarget(bitor())); return { k: 'del', targets: ts, line: t.line }; }
        case 'assert': { p++; const c = test(); let m = null; if (eatOp(',')) m = test(); return { k: 'assert', c: c, m: m, line: t.line }; }
        case 'import': { p++; const items = []; do { const nm = dotted(); let as = null; if (eatKw('as')) as = wantName(); items.push({ name: nm, as: as }); } while (eatOp(',')); return { k: 'import', items: items, line: t.line }; }
        case 'from': {
          p++; const mod = dotted(); if (!eatKw('import')) throw bad("expected 'import'"); const names = [];
          if (eatOp('*')) names.push({ name: '*' }); else { const par = eatOp('('); do { if (par && isOp(')')) break; const nm = wantName(); let as = null; if (eatKw('as')) as = wantName(); names.push({ name: nm, as: as }); } while (eatOp(',')); if (par) wantOp(')'); }
          return { k: 'from', mod: mod, names: names, line: t.line };
        }
        case 'else': case 'elif': case 'except': case 'finally': throw bad("'" + t.v + "' without a matching 'if' or 'try'");
      }
    }
    const first = testlist(true);
    if (isOp('=')) {
      const targets = [toTarget(first)]; let value = null;
      while (eatOp('=')) { value = testlist(true); if (isOp('=')) targets.push(toTarget(value)); }
      return { k: 'assign', targets: targets, v: value, line: t.line };
    }
    if (toks[p].t === 'op' && AUG.has(toks[p].v)) { const o = toks[p++]; if (first.k !== 'name' && first.k !== 'attr' && first.k !== 'index') throw SynErr('this cannot be changed with ' + o.v, o.line, o.col); return { k: 'aug', target: first, op: o.v.slice(0, -1), v: testlist(false), line: o.line }; }
    if (isOp(':') && (first.k === 'name' || first.k === 'attr' || first.k === 'index')) { p++; test(); if (eatOp('=')) { return { k: 'assign', targets: [first], v: testlist(true), line: t.line }; } return { k: 'pass', line: t.line }; }
    return { k: 'expr', v: first, line: t.line };
  }
  function defn() {
    const t = toks[p++]; const name = wantName('expected a function name'); wantOp('(', "expected '(' after the function name"); const params = paramList(')'); wantOp(')');
    if (eatOp('->')) test();
    return { k: 'def', name: name, params: params, body: suite(), line: t.line };
  }
  function classdef() {
    const t = toks[p++]; const name = wantName('expected a class name'); const bases = [];
    if (eatOp('(')) { while (!isOp(')')) { if (toks[p].t === 'name' && toks[p + 1].t === 'op' && toks[p + 1].v === '=') { p += 2; test(); } else bases.push(test()); if (!eatOp(',')) break; } wantOp(')'); }
    return { k: 'class', name: name, bases: bases, body: suite(), line: t.line };
  }
  function tryst() {
    const t = toks[p++]; const body = suite(); const handlers = []; let els = null, fin = null;
    while (isKw('except')) { const h = toks[p++]; let type = null, name = null; if (!isOp(':')) { type = test(); if (eatKw('as')) name = wantName(); } handlers.push({ type: type, name: name, body: suite(), line: h.line }); }
    if (handlers.length && eatKw('else')) els = suite(); if (eatKw('finally')) fin = suite();
    if (!handlers.length && !fin) throw bad("a 'try' needs an 'except' or a 'finally'");
    return { k: 'try', body: body, handlers: handlers, els: els, fin: fin, line: t.line };
  }
  if (asExpr) { const e = testlist(true); if (toks[p].t === 'nl') p++; if (toks[p].t !== 'eof') throw bad(); return e; }
  const body = []; while (toks[p].t !== 'eof') { if (toks[p].t === 'indent') throw bad('unexpected indent'); if (toks[p].t === 'dedent') { p++; continue; } stmt(body); }
  return { k: 'module', body: body };
}

/* ---- ripple 2-core.js ---- */
/* Ripple, part 2: the values (classes, instances, dicts, sets, ranges...), errors, and the methods of the built-in types. */
const TICK = { tick: 1 }, BRK = { c: 1 }, CNT = { c: 2 };
let cur = null;                          // the task that is running right now (its call stack gives the traceback)
class Raise { constructor(exc) { this.exc = exc; } }
class PyClass { constructor(name, bases, attrs) { this.name = name; this.bases = bases || []; this.attrs = attrs || Object.create(null); this.mro = null; } }
class PyInst { constructor(cls) { this.cls = cls; this.d = Object.create(null); } }
class PyFunc { constructor(name, params, body, closure, file, lam) { this.name = name; this.params = params; this.body = body; this.closure = closure; this.file = file; this.lam = lam; this.cls = null; this.defs = null; this.doc = null; } }
class BFn { constructor(name, fn, gen) { this.name = name; this.fn = fn; this.gen = !!gen; } }
class BType extends BFn { constructor(name, fn, chk, gen) { super(name, fn, gen); this.chk = chk; } }
class Bound { constructor(self, fn) { this.self = self; this.fn = fn; } }
class Prop { constructor(fget, fset) { this.fget = fget; this.fset = fset; } }
class SMethod { constructor(fn) { this.fn = fn; } }
class CMethod { constructor(fn) { this.fn = fn; } }
class SuperP { constructor(inst, cls) { this.inst = inst; this.cls = cls; } }
class Range { constructor(a, b, s) { this.a = a; this.b = b; this.s = s; } get len() { return Math.max(0, this.s > 0 ? Math.ceil((this.b - this.a) / this.s) : Math.ceil((this.a - this.b) / -this.s)); } }
class PyIter { constructor(arr) { this.arr = arr; this.i = 0; } }
class Module { constructor(name, attrs) { this.name = name; this.attrs = attrs; } }
const isTuple = (v) => Array.isArray(v) && v.__t === true;
const mkT = (a) => { a.__t = true; return a; };
const isHost = (v) => v !== null && typeof v === 'object' && v.__host === true;
function nk(k) {                          // the key a dict or set really uses (True is 1, tuples compare by what they hold)
  if (typeof k === 'boolean') return +k;
  if (Array.isArray(k)) { if (!k.__t) throw err('TypeError', "unhashable type: 'list'"); return '\u0000T' + k.map((x) => { const y = nk(x); return typeof y + ':' + String(y); }).join('\u0001'); }
  if (k instanceof Dict) throw err('TypeError', "unhashable type: 'dict'"); if (k instanceof PySet) throw err('TypeError', "unhashable type: 'set'");
  return k;
}
class Dict {
  constructor() { this.m = new Map(); }
  get(k) { const e = this.m.get(nk(k)); return e ? e[1] : undefined; }
  set(k, v) { const key = nk(k), e = this.m.get(key); if (e) e[1] = v; else this.m.set(key, [k, v]); }
  has(k) { return this.m.has(nk(k)); }
  del(k) { return this.m.delete(nk(k)); }
  keys() { return Array.from(this.m.values(), (e) => e[0]); }
  vals() { return Array.from(this.m.values(), (e) => e[1]); }
  items() { return Array.from(this.m.values(), (e) => mkT([e[0], e[1]])); }
  get size() { return this.m.size; }
}
class PySet {
  constructor(a) { this.m = new Map(); if (a) a.forEach((x) => this.add(x)); }
  add(x) { const k = nk(x); if (!this.m.has(k)) this.m.set(k, x); }
  has(x) { return this.m.has(nk(x)); }
  del(x) { return this.m.delete(nk(x)); }
  vals() { return Array.from(this.m.values()); }
  get size() { return this.m.size; }
}
const mkDict = (pairs) => { const d = new Dict(); (pairs || []).forEach(([k, v]) => d.set(k, v)); return d; };
// ---------- classes and errors ----------
const mroOf = (c) => { if (c.mro) return c.mro; const out = []; const visit = (x) => { const i = out.indexOf(x); if (i >= 0) out.splice(i, 1); out.push(x); x.bases.forEach(visit); }; visit(c); return (c.mro = out); };
const findAttr = (c, name) => { const m = mroOf(c); for (let i = 0; i < m.length; i++) { const v = m[i].attrs[name]; if (v !== undefined) return v; } return undefined; };
const isSub = (c, base) => mroOf(c).indexOf(base) >= 0;
const OBJECT = new PyClass('object', []);
const EXC = {};
function mkExc(name, base) { const c = new PyClass(name, [base || OBJECT]); EXC[name] = c; return c; }
const BASEEXC = mkExc('BaseException'); BASEEXC.attrs.__init__ = new BFn('__init__', (a) => { a[0].d.args = mkT(a.slice(1)); return null; });
const EXCEPTION = mkExc('Exception', BASEEXC);
[['ArithmeticError'], ['ZeroDivisionError', 'ArithmeticError'], ['OverflowError', 'ArithmeticError'], ['AssertionError'], ['AttributeError'], ['ImportError'], ['ModuleNotFoundError', 'ImportError'], ['LookupError'], ['IndexError', 'LookupError'], ['KeyError', 'LookupError'], ['NameError'], ['UnboundLocalError', 'NameError'], ['OSError'], ['RuntimeError'], ['RecursionError', 'RuntimeError'], ['NotImplementedError', 'RuntimeError'], ['StopIteration'], ['SyntaxError'], ['TypeError'], ['ValueError'], ['UnicodeError', 'ValueError'], ['TimeoutError', 'OSError']].forEach(([n, b]) => mkExc(n, b ? EXC[b] : EXCEPTION));
EXC.KeyboardInterrupt = mkExc('KeyboardInterrupt', BASEEXC);
function makeExc(name, msg) { const i = new PyInst(EXC[name] || EXC.RuntimeError); i.d.args = mkT(msg === undefined ? [] : [msg]); return i; }
const err = (name, msg) => new Raise(makeExc(name, msg));
function excText(exc) { const a = exc.d.args || []; return a.length === 0 ? '' : a.length === 1 ? (typeof a[0] === 'string' ? a[0] : reprSync(a[0])) : reprSync(mkT(a)); }
// ---------- names of types, truthiness ----------
function typeName(v) {
  if (v === null || v === undefined) return 'NoneType'; const t = typeof v;
  if (t === 'number') return Number.isInteger(v) ? 'int' : 'float'; if (t === 'boolean') return 'bool'; if (t === 'string') return 'str';
  if (Array.isArray(v)) return v.__t ? 'tuple' : 'list'; if (v instanceof Dict) return 'dict'; if (v instanceof PySet) return 'set'; if (v instanceof Range) return 'range';
  if (v instanceof PyInst) return v.cls.name; if (v instanceof PyClass || v instanceof BType) return 'type'; if (v instanceof PyFunc || v instanceof BFn || v instanceof Bound) return 'function'; if (v instanceof Module) return 'module';
  if (isHost(v)) return v.$type ? v.$type() : 'object'; return 'object';
}
function truthy(v) {
  if (v === null || v === undefined || v === false || v === 0 || v === '') return false;
  if (v === true) return true;
  if (typeof v === 'number') return !isNaN(v);
  if (Array.isArray(v)) return v.length > 0; if (v instanceof Dict || v instanceof PySet) return v.size > 0; if (v instanceof Range) return v.len > 0;
  if (v instanceof PyInst) { let f = findAttr(v.cls, '__bool__'); if (f) return truthy(run0(callv(f, [v]))); f = findAttr(v.cls, '__len__'); if (f) return run0(callv(f, [v])) > 0; }
  return true;
}
// ---------- showing values: str() and repr() (a value with a __str__ or __repr__ is asked) ----------
function numStr(x) { if (x !== x) return 'nan'; if (x === Infinity) return 'inf'; if (x === -Infinity) return '-inf'; if (Object.is(x, -0)) return '-0'; return String(x); }
function strRepr(s) { const q = s.includes("'") && !s.includes('"') ? '"' : "'"; let o = q; for (const ch of s) { const c = ch.codePointAt(0); o += ch === q ? '\\' + q : ch === '\\' ? '\\\\' : ch === '\n' ? '\\n' : ch === '\t' ? '\\t' : ch === '\r' ? '\\r' : c < 32 || c === 127 ? '\\x' + (c < 16 ? '0' : '') + c.toString(16) : ch; } return o + q; }
function* rep(v, depth) {
  depth = depth || 0; if (depth > 30) return '...';
  if (v === null || v === undefined) return 'None'; const t = typeof v;
  if (t === 'string') return strRepr(v); if (t === 'number') return numStr(v); if (t === 'boolean') return v ? 'True' : 'False';
  if (Array.isArray(v)) { const p = []; for (const x of v) p.push(yield* rep(x, depth + 1)); return v.__t ? '(' + p.join(', ') + (p.length === 1 ? ',' : '') + ')' : '[' + p.join(', ') + ']'; }
  if (v instanceof Dict) { const p = []; for (const [k, x] of v.m.values()) p.push((yield* rep(k, depth + 1)) + ': ' + (yield* rep(x, depth + 1))); return '{' + p.join(', ') + '}'; }
  if (v instanceof PySet) { if (!v.size) return 'set()'; const p = []; for (const x of v.m.values()) p.push(yield* rep(x, depth + 1)); return '{' + p.join(', ') + '}'; }
  if (v instanceof Range) return 'range(' + v.a + ', ' + v.b + (v.s !== 1 ? ', ' + v.s : '') + ')';
  if (v instanceof PyInst) {
    const f = findAttr(v.cls, '__repr__'); if (f) return yield* callv(f, [v]);
    if (isSub(v.cls, BASEEXC)) return v.cls.name + '(' + (v.d.args || []).map(reprSync).join(', ') + ')';
    return '<' + v.cls.name + ' object>';
  }
  if (v instanceof PyClass) return "<class '" + v.name + "'>"; if (v instanceof BType) return "<class '" + v.name + "'>";
  if (v instanceof PyFunc) return '<function ' + v.name + '>'; if (v instanceof BFn) return '<built-in function ' + v.name + '>'; if (v instanceof Bound) return '<bound method ' + (v.fn.name || '') + '>';
  if (v instanceof Module) return "<module '" + v.name + "'>"; if (v instanceof PyIter) return '<iterator>';
  if (isHost(v)) return v.$repr ? v.$repr() : '<' + typeName(v) + '>';
  return String(v);
}
function* str(v) {
  if (typeof v === 'string') return v; if (v === null || v === undefined || typeof v !== 'object') return yield* rep(v);
  if (v instanceof PyInst) {
    const f = findAttr(v.cls, '__str__'); if (f) return yield* callv(f, [v]);
    if (isSub(v.cls, BASEEXC)) return excText(v);
  }
  return yield* rep(v);
}
const run0 = (g) => { let r = g.next(); while (!r.done) r = g.next(); return r.value; };     // finish a generator that never has to wait
const reprSync = (v) => run0(rep(v)), strSync = (v) => run0(str(v));
// ---------- tiny helpers for the built-in methods ----------
const G = (f) => { f.gen = true; return f; };
const need = (a, lo, hi, nm) => { if (a.length < lo || a.length > hi) throw err('TypeError', nm + '() takes ' + (lo === hi ? 'exactly ' + lo : 'from ' + lo + ' to ' + hi) + ' argument' + (hi === 1 ? '' : 's') + ' (' + a.length + ' given)'); };
const intArg = (v, nm) => { if (typeof v === 'boolean') return +v; if (typeof v !== 'number' || !Number.isInteger(v)) throw err('TypeError', (nm || 'index') + ' must be an integer, not ' + typeName(v)); return v; };
const kwGet = (k, name, d) => (k && k[name] !== undefined ? k[name] : d);
function normIdx(i, len, what) { i = intArg(i); if (i < 0) i += len; if (i < 0 || i >= len) throw err('IndexError', what + ' index out of range'); return i; }
function sliceBounds(len, lo, hi, st) {
  st = st == null ? 1 : intArg(st, 'slice step'); if (st === 0) throw err('ValueError', 'slice step cannot be zero');
  const clamp = (x, dflt, lowB, highB) => { if (x == null) return dflt; x = intArg(x, 'slice index'); if (x < 0) x += len; return Math.max(lowB, Math.min(highB, x)); };
  if (st > 0) return { a: clamp(lo, 0, 0, len), b: clamp(hi, len, 0, len), s: st };
  return { a: clamp(lo, len - 1, -1, len - 1), b: lo === undefined && hi == null ? -1 : clamp(hi, -1, -1, len - 1), s: st };
}
function sliceIdx(len, lo, hi, st) { const { a, b, s } = sliceBounds(len, lo, hi, st), out = []; if (s > 0) for (let i = a; i < b; i += s) out.push(i); else for (let i = a; i > b; i += s) out.push(i); return out; }
// the python % and // for numbers
const pmod = (a, b) => { if (b === 0) throw err('ZeroDivisionError', 'modulo by zero'); const r = a % b; return r !== 0 && (r < 0) !== (b < 0) ? r + b : r; };
const fdiv = (a, b) => { if (b === 0) throw err('ZeroDivisionError', 'integer division or modulo by zero'); return Math.floor(a / b); };
function pyRound(x, nd) { if (nd == null || nd === undefined) { const r = Math.round(x); return (Math.abs(x % 1) === 0.5 ? 2 * Math.round(x / 2) : r) + 0; } const f = Math.pow(10, nd); const v = Math.round(Math.abs(x) * f) / f; return Math.sign(x) * (isFinite(v) ? Number(v.toFixed(Math.max(0, nd))) : v) + 0; }
// ---------- format specs: f"{x:>8.2f}" and "{:,}".format(n) ----------
function fmtSpec(v, spec) {
  if (!spec) return strSync(v);
  const m = /^(?:(.)?([<>^=]))?([+\- ])?(#)?(0)?(\d+)?([,_])?(?:\.(\d+))?([bcdeEfFgGnosxX%])?$/s.exec(spec); if (!m) throw err('ValueError', "invalid format specifier '" + spec + "'");
  let fill = m[1], align = m[2]; const sign = m[3] || '-', alt = m[4], zero = m[5], width = m[6] ? +m[6] : 0, grp = m[7], prec = m[8] != null ? +m[8] : null; let type = m[9];
  let body, isNum = typeof v === 'number' || typeof v === 'boolean'; if (typeof v === 'boolean' && !type) isNum = false;
  if (isNum) {
    let x = +v, neg = x < 0 || Object.is(x, -0); x = Math.abs(x);
    if (!type) type = Number.isInteger(x) && prec == null ? 'd' : prec != null ? 'g' : 'r';
    if (type === 'd' || type === 'n') { if (!Number.isInteger(x)) throw err('ValueError', "Unknown format code 'd' for object of type 'float'"); body = String(x); }
    else if (type === 'f' || type === 'F') body = x.toFixed(prec == null ? 6 : prec);
    else if (type === 'e' || type === 'E') { body = x.toExponential(prec == null ? 6 : prec).replace(/e([+-])(\d)$/, 'e$10$2'); if (type === 'E') body = body.toUpperCase(); }
    else if (type === 'g' || type === 'G') { const p = prec == null ? 6 : Math.max(1, prec); const e = x === 0 ? 0 : Math.floor(Math.log10(x)); body = e < -4 || e >= p ? x.toExponential(p - 1).replace(/\.?0+e/, 'e').replace(/e([+-])(\d)$/, 'e$10$2') : String(parseFloat(x.toPrecision(p))); }
    else if (type === '%') body = (x * 100).toFixed(prec == null ? 6 : prec) + '%';
    else if (type === 'x') body = (alt ? '0x' : '') + x.toString(16); else if (type === 'X') body = (alt ? '0X' : '') + x.toString(16).toUpperCase(); else if (type === 'o') body = (alt ? '0o' : '') + x.toString(8); else if (type === 'b') body = (alt ? '0b' : '') + x.toString(2);
    else if (type === 'c') body = String.fromCodePoint(x); else if (type === 'r') body = numStr(x);
    else throw err('ValueError', "Unknown format code '" + type + "' for object of type '" + typeName(v) + "'");
    if (grp && /^[0-9]/.test(body)) { const [ip, fp] = body.split('.'); body = ip.replace(/\B(?=(\d{3})+(?!\d))/g, grp) + (fp != null ? '.' + fp : ''); }
    const sg = neg ? '-' : sign === '+' ? '+' : sign === ' ' ? ' ' : '';
    if (zero && !align) { fill = '0'; align = '='; } if (!align) align = '>'; if (!fill) fill = ' ';
    const len = sg.length + body.length; const pad = Math.max(0, width - len);
    if (align === '=') return sg + fill.repeat(pad) + body; if (align === '<') return sg + body + fill.repeat(pad); if (align === '^') { const l = pad >> 1; return fill.repeat(l) + sg + body + fill.repeat(pad - l); }
    return fill.repeat(pad) + sg + body;
  }
  body = strSync(v); if (type && type !== 's') throw err('ValueError', "Unknown format code '" + type + "' for object of type '" + typeName(v) + "'");
  if (prec != null) body = body.slice(0, prec); if (!fill) fill = zero ? '0' : ' '; if (!align) align = '<';
  const pad = Math.max(0, width - body.length); if (align === '>') return fill.repeat(pad) + body; if (align === '^') { const l = pad >> 1; return fill.repeat(l) + body + fill.repeat(pad - l); } return body + fill.repeat(pad);
}
function* fmtValue(v, conv, spec) {
  if (conv === 'r' || conv === 'a') v = yield* rep(v); else if (conv === 's') v = yield* str(v);
  if (v instanceof PyInst && spec) { const f = findAttr(v.cls, '__format__'); if (f) return yield* callv(f, [v, spec]); }
  return fmtSpec(v, spec);
}
// "%d items" % x
function* pctFormat(f, args) {
  const arr = isTuple(args) ? args : [args]; let ai = 0;
  const named = args instanceof Dict;
  let out = '';
  const re = /%(?:\(([^)]*)\))?([#0\- +]*)(\*|\d+)?(?:\.(\d+))?([diouxXeEfFgGcrsa%])/g; let last = 0, m;
  while ((m = re.exec(f))) {
    out += f.slice(last, m.index); last = re.lastIndex; const t = m[5]; if (t === '%') { out += '%'; continue; }
    const v = named && m[1] != null ? args.get(m[1]) : arr[ai++]; if (v === undefined && !(named && m[1] != null)) throw err('TypeError', 'not enough arguments for format string');
    const flags = m[2] || '', w = m[3] === '*' ? arr[ai - 1] : m[3] || '', prec = m[4];
    let s;
    if (t === 's') s = yield* str(v); else if (t === 'r' || t === 'a') s = yield* rep(v); else if (t === 'c') s = typeof v === 'number' ? String.fromCodePoint(v) : String(v);
    else { const sp = (flags.includes('+') ? '+' : flags.includes(' ') ? ' ' : '') + (flags.includes('0') && !flags.includes('-') ? '0' : '') + (w ? (flags.includes('-') ? '<' : '>') + w : '') + (prec != null ? '.' + prec : '') + (t === 'i' || t === 'u' ? 'd' : t); out += fmtSpec(typeof v === 'number' ? (t === 'd' || t === 'i' || t === 'u' ? Math.trunc(v) : v) : +v, sp.replace(/^([+ ]?)(0?)([<>])/, '$1$2$3').replace(/^([+ ]?)0>/, '$10')); continue; }
    if (prec != null && t === 's') s = s.slice(0, +prec); if (w) s = flags.includes('-') ? s.padEnd(+w) : s.padStart(+w); out += s;
  }
  return out + f.slice(last);
}
// "{} and {name:>5}".format(...)
function* strFormat(f, a, k) {
  let auto = 0, out = '', i = 0;
  while (i < f.length) {
    const c = f[i];
    if (c === '{') { if (f[i + 1] === '{') { out += '{'; i += 2; continue; } const j = f.indexOf('}', i); if (j < 0) throw err('ValueError', "Single '{' encountered in format string");
      let field = f.slice(i + 1, j), conv = null, spec = ''; const ci = field.indexOf(':'); if (ci >= 0) { spec = field.slice(ci + 1); field = field.slice(0, ci); } const bi = field.indexOf('!'); if (bi >= 0) { conv = field.slice(bi + 1); field = field.slice(0, bi); }
      if (spec.includes('{')) spec = spec.replace(/\{(\w*)\}/g, (_, nm) => strSync(nm === '' ? a[auto++] : /^\d+$/.test(nm) ? a[+nm] : k[nm]));
      const base = field.split(/[.\[]/)[0]; let v = base === '' ? a[auto++] : /^\d+$/.test(base) ? a[+base] : k && k[base];
      if (v === undefined) throw err(base === '' || /^\d+$/.test(base) ? 'IndexError' : 'KeyError', base === '' || /^\d+$/.test(base) ? 'Replacement index ' + (base === '' ? auto - 1 : base) + ' out of range for positional args tuple' : strRepr(base));
      const rest = field.slice(base.length); const re = /\.(\w+)|\[(\w+)\]/g; let mm; while ((mm = re.exec(rest))) v = mm[1] ? yield* getAttr(v, mm[1]) : yield* getItem(v, /^\d+$/.test(mm[2]) ? +mm[2] : mm[2]);
      out += yield* fmtValue(v, conv, spec); i = j + 1; continue; }
    if (c === '}') { if (f[i + 1] === '}') { out += '}'; i += 2; continue; } throw err('ValueError', "Single '}' encountered in format string"); }
    out += c; i++;
  }
  return out;
}
// ---------- list-ifying: for loops, list(), join, sorted ... ----------
function* toList(v) {
  if (Array.isArray(v)) return v; if (typeof v === 'string') return Array.from(v); if (v instanceof Dict) return v.keys(); if (v instanceof PySet) return v.vals();
  if (v instanceof Range) { const n = v.len; if (n > 5e6) throw err('MemoryError' in EXC ? 'MemoryError' : 'RuntimeError', 'range is too big to make a list'); const o = new Array(n); for (let i = 0; i < n; i++) o[i] = v.a + i * v.s; return o; }
  if (v instanceof PyIter) { const r = v.arr.slice(v.i); v.i = v.arr.length; return r; }
  if (v instanceof PyInst) {
    const it = findAttr(v.cls, '__iter__'); if (it) { const r = yield* callv(it, [v]); if (r === v) { const nx = findAttr(v.cls, '__next__'); if (!nx) throw err('TypeError', 'iter() returned an object with no __next__'); const out = []; for (;;) { try { out.push(yield* callv(nx, [v])); } catch (e) { if (e instanceof Raise && isSub(e.exc.cls, EXC.StopIteration)) break; throw e; } if (out.length > 5e6) throw err('RuntimeError', 'this iterator never stops'); } return out; } return yield* toList(r); }
    const gi = findAttr(v.cls, '__getitem__'); if (gi) { const out = []; for (let i = 0; ; i++) { try { out.push(yield* callv(gi, [v, i])); } catch (e) { if (e instanceof Raise && isSub(e.exc.cls, EXC.IndexError)) break; throw e; } } return out; }
  }
  if (isHost(v) && v.$iter) return v.$iter();
  throw err('TypeError', "'" + typeName(v) + "' object is not iterable");
}
// sorting: a stable merge sort that can ask a user's __lt__ or key function
function* msort(arr, lt) {
  if (arr.length < 2) return arr.slice();
  const mid = arr.length >> 1, l = yield* msort(arr.slice(0, mid), lt), r = yield* msort(arr.slice(mid), lt), out = []; let i = 0, j = 0;
  while (i < l.length && j < r.length) { if (yield* lt(r[j], l[i])) out.push(r[j++]); else out.push(l[i++]); }
  while (i < l.length) out.push(l[i++]); while (j < r.length) out.push(r[j++]); return out;
}
function* sortBy(items, key, reverse) {
  const keys = []; for (const x of items) keys.push(key ? yield* callv(key, [x]) : x);
  const idx = items.map((_, i) => i); const sorted = yield* msort(idx, function* (a, b) { return yield* order('<', keys[a], keys[b]); });
  if (reverse) { // reversed but stable for equal keys
    const out = []; let i = 0; const n = sorted.length; const groups = []; while (i < n) { let j = i + 1; while (j < n && !(yield* order('<', keys[sorted[i]], keys[sorted[j]]))) j++; groups.push(sorted.slice(i, j)); i = j; } groups.reverse().forEach((g) => g.forEach((x) => out.push(items[x]))); return out;
  }
  return sorted.map((i) => items[i]);
}
// ---------- the methods of str, list, dict, set, tuple ----------
const pyStrip = (s, chars, l, r) => { if (chars == null) return l && r ? s.trim() : l ? s.replace(/^\s+/, '') : s.replace(/\s+$/, ''); let a = 0, b = s.length; if (l) while (a < b && chars.includes(s[a])) a++; if (r) while (b > a && chars.includes(s[b - 1])) b--; return s.slice(a, b); };
const strArg = (v, nm) => { if (typeof v !== 'string') throw err('TypeError', nm + ' must be str, not ' + typeName(v)); return v; };
const STR = {
  upper: (s) => s.toUpperCase(), lower: (s) => s.toLowerCase(), casefold: (s) => s.toLowerCase(), swapcase: (s) => Array.from(s, (c) => (c === c.toUpperCase() ? c.toLowerCase() : c.toUpperCase())).join(''),
  title: (s) => s.toLowerCase().replace(/(^|[^A-Za-z'])([a-z])/g, (m, a, b) => a + b.toUpperCase()), capitalize: (s) => s.charAt(0).toUpperCase() + s.slice(1).toLowerCase(),
  strip: (s, a) => pyStrip(s, a[0], true, true), lstrip: (s, a) => pyStrip(s, a[0], true, false), rstrip: (s, a) => pyStrip(s, a[0], false, true),
  split: (s, a, k) => { const sep = a[0] !== undefined ? a[0] : kwGet(k, 'sep', null), mx = a[1] !== undefined ? a[1] : kwGet(k, 'maxsplit', -1); if (sep === null) { const parts = s.trim() === '' ? [] : s.trim().split(/\s+/); if (mx >= 0 && parts.length > mx + 1) { const head = parts.slice(0, mx); let rest = s.trim(); for (const h of head) rest = rest.slice(rest.indexOf(h) + h.length).replace(/^\s+/, ''); return head.concat([rest]); } return parts; } if (sep === '') throw err('ValueError', 'empty separator'); const parts = s.split(sep); if (mx >= 0 && parts.length > mx + 1) return parts.slice(0, mx).concat([parts.slice(mx).join(sep)]); return parts; },
  rsplit: (s, a, k) => { const sep = a[0] !== undefined ? a[0] : null, mx = a[1] !== undefined ? a[1] : kwGet(k, 'maxsplit', -1); if (sep === null) return STR.split(s, [null, mx], null); const parts = s.split(sep); if (mx >= 0 && parts.length > mx + 1) return [parts.slice(0, parts.length - mx).join(sep)].concat(parts.slice(parts.length - mx)); return parts; },
  splitlines: (s) => s.split(/\r?\n/).filter((x, i, arr) => !(i === arr.length - 1 && x === '')),
  join: G(function* (s, a) { const items = yield* toList(a[0]); for (const x of items) if (typeof x !== 'string') throw err('TypeError', 'sequence item: expected str instance, ' + typeName(x) + ' found'); return items.join(s); }),
  replace: (s, a) => { strArg(a[0], 'replace() argument 1'); const n = a[2] === undefined ? -1 : a[2]; if (n < 0) return s.split(a[0]).join(a[1]); let out = '', i = 0, c = 0; while (c < n) { const j = s.indexOf(a[0], i); if (j < 0) break; out += s.slice(i, j) + a[1]; i = j + a[0].length; c++; } return out + s.slice(i); },
  startswith: (s, a) => (Array.isArray(a[0]) ? a[0].some((p) => s.startsWith(p, a[1] || 0)) : s.startsWith(strArg(a[0], 'startswith() argument'), a[1] || 0)), endswith: (s, a) => (Array.isArray(a[0]) ? a[0].some((p) => s.endsWith(p)) : s.endsWith(strArg(a[0], 'endswith() argument'))),
  find: (s, a) => s.indexOf(a[0], a[1] || 0), rfind: (s, a) => s.lastIndexOf(a[0]), index: (s, a) => { const i = s.indexOf(a[0], a[1] || 0); if (i < 0) throw err('ValueError', 'substring not found'); return i; }, rindex: (s, a) => { const i = s.lastIndexOf(a[0]); if (i < 0) throw err('ValueError', 'substring not found'); return i; },
  count: (s, a) => (a[0] === '' ? s.length + 1 : s.split(a[0]).length - 1),
  isdigit: (s) => /^[0-9]+$/.test(s), isnumeric: (s) => /^[0-9]+$/.test(s), isdecimal: (s) => /^[0-9]+$/.test(s), isalpha: (s) => /^[A-Za-zÀ-￿]+$/.test(s), isalnum: (s) => /^[A-Za-z0-9À-￿]+$/.test(s), isspace: (s) => /^\s+$/.test(s),
  isupper: (s) => s !== s.toLowerCase() && s === s.toUpperCase(), islower: (s) => s !== s.toUpperCase() && s === s.toLowerCase(), isidentifier: (s) => /^[A-Za-z_][A-Za-z0-9_]*$/.test(s), istitle: (s) => s !== '' && STR.title(s) === s,
  zfill: (s, a) => { const w = a[0]; const sg = /^[+-]/.test(s) ? s[0] : ''; const b = sg ? s.slice(1) : s; return sg + b.padStart(w - sg.length, '0'); },
  center: (s, a) => { const w = a[0], f = a[1] || ' ', pad = Math.max(0, w - s.length), l = pad >> 1; return f.repeat(l) + s + f.repeat(pad - l); }, ljust: (s, a) => s.padEnd(a[0], a[1] || ' '), rjust: (s, a) => s.padStart(a[0], a[1] || ' '),
  format: G(function* (s, a, k) { return yield* strFormat(s, a, k || {}); }), format_map: G(function* (s, a) { const k = {}; a[0].keys().forEach((x) => { k[x] = a[0].get(x); }); return yield* strFormat(s, [], k); }),
  partition: (s, a) => { const i = s.indexOf(a[0]); return i < 0 ? mkT([s, '', '']) : mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)]); }, rpartition: (s, a) => { const i = s.lastIndexOf(a[0]); return i < 0 ? mkT(['', '', s]) : mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)]); },
  removeprefix: (s, a) => (s.startsWith(a[0]) ? s.slice(a[0].length) : s), removesuffix: (s, a) => (a[0] && s.endsWith(a[0]) ? s.slice(0, -a[0].length) : s), expandtabs: (s, a) => s.replace(/\t/g, ' '.repeat(a[0] || 8)), __len__: (s) => s.length
};
const LIST = {
  append: (l, a) => { if (l.__t) throw err('AttributeError', "'tuple' object has no attribute 'append'"); need(a, 1, 1, 'append'); l.push(a[0]); return null; },
  extend: G(function* (l, a) { const it = yield* toList(a[0]); const c = it.slice(); for (const x of c) l.push(x); return null; }),
  insert: (l, a) => { let i = intArg(a[0]); if (i < 0) i = Math.max(0, l.length + i); l.splice(Math.min(i, l.length), 0, a[1]); return null; },
  pop: (l, a) => { if (!l.length) throw err('IndexError', 'pop from empty list'); const i = a.length ? normIdx(a[0], l.length, 'pop') : l.length - 1; return l.splice(i, 1)[0]; },
  remove: G(function* (l, a) { for (let i = 0; i < l.length; i++) if (yield* eqv(l[i], a[0])) { l.splice(i, 1); return null; } throw err('ValueError', 'list.remove(x): x not in list'); }),
  index: G(function* (l, a) { for (let i = a[1] || 0; i < l.length; i++) if (yield* eqv(l[i], a[0])) return i; throw err('ValueError', 'list.index(x): x not in list'); }),
  count: G(function* (l, a) { let n = 0; for (const x of l) if (yield* eqv(x, a[0])) n++; return n; }),
  sort: G(function* (l, a, k) { const s = yield* sortBy(l, kwGet(k, 'key', null), truthy(kwGet(k, 'reverse', false))); s.forEach((x, i) => { l[i] = x; }); return null; }),
  reverse: (l) => { l.reverse(); return null; }, copy: (l) => (l.__t ? l : l.slice()), clear: (l) => { l.length = 0; return null; }
};
const TUPLE = { index: LIST.index, count: LIST.count };
const DICT = {
  get: (d, a) => { const v = d.get(a[0]); return v === undefined ? (a.length > 1 ? a[1] : null) : v; },
  keys: (d) => d.keys(), values: (d) => d.vals(), items: (d) => d.items(),
  pop: (d, a) => { const v = d.get(a[0]); if (v === undefined) { if (a.length > 1) return a[1]; throw err('KeyError', reprSync(a[0])); } d.del(a[0]); return v; },
  popitem: (d) => { const it = d.items(); if (!it.length) throw err('KeyError', 'popitem(): dictionary is empty'); const e = it[it.length - 1]; d.del(e[0]); return e; },
  setdefault: (d, a) => { const v = d.get(a[0]); if (v !== undefined) return v; const x = a.length > 1 ? a[1] : null; d.set(a[0], x); return x; },
  update: G(function* (d, a, k) { if (a[0] instanceof Dict) a[0].items().forEach((e) => d.set(e[0], e[1])); else if (a[0] != null) for (const e of yield* toList(a[0])) d.set(e[0], e[1]); if (k) Object.keys(k).forEach((x) => d.set(x, k[x])); return null; }),
  copy: (d) => { const n = new Dict(); d.items().forEach((e) => n.set(e[0], e[1])); return n; }, clear: (d) => { d.m.clear(); return null; }
};
const SETM = {
  add: (s, a) => { s.add(a[0]); return null; }, remove: (s, a) => { if (!s.del(a[0])) throw err('KeyError', reprSync(a[0])); return null; }, discard: (s, a) => { s.del(a[0]); return null; }, pop: (s) => { const v = s.vals(); if (!v.length) throw err('KeyError', 'pop from an empty set'); s.del(v[0]); return v[0]; },
  clear: (s) => { s.m.clear(); return null; }, copy: (s) => new PySet(s.vals()),
  update: G(function* (s, a) { for (const o of a) for (const x of yield* toList(o)) s.add(x); return null; }),
  union: G(function* (s, a) { const r = new PySet(s.vals()); for (const o of a) for (const x of yield* toList(o)) r.add(x); return r; }),
  intersection: G(function* (s, a) { let r = new PySet(s.vals()); for (const o of a) { const t = new PySet(yield* toList(o)); r = new PySet(r.vals().filter((x) => t.has(x))); } return r; }),
  difference: G(function* (s, a) { const r = new PySet(s.vals()); for (const o of a) for (const x of yield* toList(o)) r.del(x); return r; }),
  symmetric_difference: G(function* (s, a) { const t = new PySet(yield* toList(a[0])); return new PySet(s.vals().filter((x) => !t.has(x)).concat(t.vals().filter((x) => !s.has(x)))); }),
  issubset: G(function* (s, a) { const t = new PySet(yield* toList(a[0])); return s.vals().every((x) => t.has(x)); }), issuperset: G(function* (s, a) { const t = yield* toList(a[0]); return t.every((x) => s.has(x)); }),
  isdisjoint: G(function* (s, a) { const t = yield* toList(a[0]); return !t.some((x) => s.has(x)); })
};
const NUMM = { is_integer: (n) => Number.isInteger(n), bit_length: (n) => (n === 0 ? 0 : Math.floor(Math.log2(Math.abs(n))) + 1), conjugate: (n) => n, __abs__: (n) => Math.abs(n) };

/* ---- ripple 3-interp.js ---- */
/* Ripple, part 3: the interpreter. Every piece that may have to wait (a call, sleep, input, fetch) is a generator, so a running program
   is a task that gives the page back its turn often: loops never freeze the window, and Stop always works. */
class Slice { constructor(lo, hi, st) { this.lo = lo; this.hi = hi; this.st = st; } }
class Scope {
  constructor(parent, kind) { this.v = Object.create(null); this.parent = parent; this.kind = kind; this.glob = null; this.nl = null; this.fn = null; this.exc = null; this.fr = parent ? parent.fr : null; this.file = parent ? parent.file : 'main'; }
}
let IP = null, steps = 0;
const dbg = { on: false, bps: new Set(), mode: 'run', depth: 0, paused: null, last: null };
const rootOf = (sc) => { while (sc.parent) sc = sc.parent; return sc; };
function lookup(sc, name) {
  for (let s = sc; s; s = s.parent) { const x = s.v[name]; if (x !== undefined) return x; }
  const b = BI[name]; if (b !== undefined) return b;
  throw err('NameError', "name '" + name + "' is not defined");
}
function setName(sc, name, val) {
  if (sc.glob && sc.glob.has(name)) { rootOf(sc).v[name] = val; return; }
  if (sc.nl && sc.nl.has(name)) { for (let s = sc.parent; s; s = s.parent) if (s.v[name] !== undefined) { s.v[name] = val; return; } throw err('SyntaxError', "no binding for nonlocal '" + name + "' found"); }
  sc.v[name] = val === undefined ? null : val;
}
// ---------- calling ----------
function bindArgs(f, sc, args, kw) {
  const ps = f.params, v = sc.v; let ai = 0, kwargs = null, used = 0; const nm = f.name + '()';
  for (let i = 0; i < ps.length; i++) {
    const p = ps[i];
    if (p.star === '**') { kwargs = new Dict(); continue; }
    if (p.star === '*') { v[p.name] = mkT(args.slice(ai)); ai = args.length; continue; }
    if (!p.kwonly && ai < args.length) { if (kw && kw[p.name] !== undefined) throw err('TypeError', nm + " got multiple values for argument '" + p.name + "'"); v[p.name] = args[ai++]; }
    else if (kw && kw[p.name] !== undefined) { v[p.name] = kw[p.name]; used++; }
    else if (p.def !== undefined) v[p.name] = f.defs[i];
    else { const miss = ps.filter((q, j) => !q.star && q.def === undefined && !(!q.kwonly && j < args.length) && !(kw && kw[q.name] !== undefined)).map((q) => "'" + q.name + "'"); throw err('TypeError', nm + ' missing ' + miss.length + ' required ' + (ps.some((q) => q.kwonly && miss.includes("'" + q.name + "'")) ? 'keyword-only' : 'positional') + ' argument' + (miss.length === 1 ? '' : 's') + ': ' + (miss.length < 3 ? miss.join(' and ') : miss.slice(0, -1).join(', ') + ', and ' + miss[miss.length - 1])); }
  }
  if (ai < args.length) { const max = ps.filter((p) => !p.star && !p.kwonly).length; throw err('TypeError', nm + ' takes ' + max + ' positional argument' + (max === 1 ? '' : 's') + ' but ' + args.length + ' ' + (args.length === 1 ? 'was' : 'were') + ' given'); }
  const nkw = kw ? Object.keys(kw).length : 0;
  if (nkw > used) { if (!kwargs) { const bad = Object.keys(kw).find((k) => !ps.some((p) => p.name === k && !p.star)); throw err('TypeError', nm + " got an unexpected keyword argument '" + bad + "'"); } Object.keys(kw).forEach((k) => { if (!ps.some((p) => p.name === k && !p.star)) kwargs.set(k, kw[k]); }); }
  if (kwargs) { const p = ps.find((x) => x.star === '**'); v[p.name] = kwargs; }
}
function* callFunc(f, args, kw) {
  const sc = new Scope(f.closure, 'fn'); sc.fn = f; sc.file = f.file; bindArgs(f, sc, args, kw);
  const st = cur ? cur.stack : []; if (st.length > 600) throw err('RecursionError', 'maximum recursion depth exceeded');
  const fr = { fn: f.name, file: f.file, line: f.lam ? f.body.line : f.body[0] ? f.body[0].line : 0 }; sc.fr = fr; st.push(fr);
  try {
    if (f.lam) return yield* ev(f.body, sc);
    const r = yield* execBlock(f.body, sc); return r && r.c === 3 ? r.v : null;
  } catch (e) { if (e instanceof Raise) (e.exc.tb || (e.exc.tb = [])).push({ fn: f.name, file: f.file, line: fr.line }); throw e; }
  finally { st.pop(); }
}
function* callv(f, args, kw) {
  if (f instanceof PyFunc) return yield* callFunc(f, args, kw);
  if (f instanceof BFn) { let r = f.gen ? yield* f.fn(args, kw || null) : f.fn(args, kw || null); if (r && typeof r.then === 'function') r = yield r; return r === undefined ? null : r; }
  if (f instanceof Bound) return yield* callv(f.fn, [f.self].concat(args), kw);
  if (f instanceof PyClass) return yield* instantiate(f, args, kw);
  if (f instanceof PyInst) { const c = findAttr(f.cls, '__call__'); if (c) return yield* callv(c, [f].concat(args), kw); }
  if (isHost(f) && f.$call) { let r = f.$call(args, kw || null); if (r && typeof r.then === 'function') r = yield r; return r === undefined ? null : r; }
  throw err('TypeError', "'" + typeName(f) + "' object is not callable");
}
function* instantiate(cls, args, kw) {
  const o = new PyInst(cls); if (isSub(cls, BASEEXC)) o.d.args = mkT(args.slice());
  const init = findAttr(cls, '__init__'); if (init) yield* callv(init, [o].concat(args), kw);
  return o;
}
// ---------- attributes ----------
function* bindAttr(c, o) {
  if (c instanceof PyFunc || c instanceof BFn) return new Bound(o, c);
  if (c instanceof Prop) return yield* callv(c.fget, [o]);
  if (c instanceof SMethod) return c.fn; if (c instanceof CMethod) return new Bound(o.cls, c.fn);
  return c;
}
const wrapM = (tbl, name, self) => { const m = tbl[name]; return new BFn(name, (a, k) => m(self, a, k), !!m.gen); };
function* getAttr(o, name) {
  if (o instanceof PyInst) {
    const d = o.d[name]; if (d !== undefined) return d;
    const c = findAttr(o.cls, name); if (c !== undefined) return yield* bindAttr(c, o);
    const ga = findAttr(o.cls, '__getattr__'); if (ga) return yield* callv(ga, [o, name]);
    if (name === '__class__') return o.cls; if (name === '__dict__') { const d2 = new Dict(); Object.keys(o.d).forEach((k) => d2.set(k, o.d[k])); return d2; }
    throw err('AttributeError', "'" + o.cls.name + "' object has no attribute '" + name + "'");
  }
  if (typeof o === 'string') { if (STR[name]) return wrapM(STR, name, o); }
  else if (Array.isArray(o)) { const t = o.__t ? TUPLE : LIST; if (t[name]) return wrapM(t, name, o); }
  else if (o instanceof Dict) { if (DICT[name]) return wrapM(DICT, name, o); }
  else if (o instanceof PySet) { if (SETM[name]) return wrapM(SETM, name, o); }
  else if (typeof o === 'number' || typeof o === 'boolean') { if (NUMM[name]) return wrapM(NUMM, name, +o); if (name === 'real') return +o; if (name === 'imag') return 0; }
  else if (o instanceof PyClass) {
    if (name === '__name__') return o.name;
    const c = findAttr(o, name); if (c !== undefined) { if (c instanceof CMethod) return new Bound(o, c.fn); if (c instanceof SMethod) return c.fn; if (c instanceof Prop) return c; return c; }
  }
  else if (o instanceof BType) { if (name === '__name__') return o.name; if (o.methods && o.methods[name]) { const m = o.methods[name]; return new BFn(name, (a, k) => m(a[0], a.slice(1), k), !!m.gen); } if (o.statics && o.statics[name]) return o.statics[name]; }
  else if (o instanceof Module) { const v = o.attrs[name]; if (v !== undefined) return v; throw err('AttributeError', "module '" + o.name + "' has no attribute '" + name + "'"); }
  else if (o instanceof SuperP) {
    const m = mroOf(o.inst.cls); let i = m.indexOf(o.cls) + 1;
    for (; i < m.length; i++) { const c = m[i].attrs[name]; if (c !== undefined) return yield* bindAttr(c, o.inst); }
    throw err('AttributeError', "'super' object has no attribute '" + name + "'");
  }
  else if (o instanceof PyFunc || o instanceof BFn) { if (name === '__name__') return o.name; if (name === '__doc__') return o.doc || null; }
  else if (o instanceof Bound) { if (name === '__name__') return o.fn.name; if (name === '__self__') return o.self; }
  else if (o instanceof Range) { if (name === 'start') return o.a; if (name === 'stop') return o.b; if (name === 'step') return o.s; }
  else if (o instanceof Prop) { if (name === 'setter') return new BFn('setter', (a) => new Prop(o.fget, a[0])); if (name === 'getter') return new BFn('getter', (a) => new Prop(a[0], o.fset)); }
  else if (isHost(o)) { const v = o.$get(name); if (v !== undefined) return v; }
  if (o === null || o === undefined) throw err('AttributeError', "'NoneType' object has no attribute '" + name + "'");
  throw err('AttributeError', "'" + typeName(o) + "' object has no attribute '" + name + "'");
}
function* setAttr(o, name, v) {
  if (o instanceof PyInst) { const c = findAttr(o.cls, name); if (c instanceof Prop) { if (!c.fset) throw err('AttributeError', "can't set attribute '" + name + "'"); yield* callv(c.fset, [o, v]); return; } const sa = findAttr(o.cls, '__setattr__'); if (sa && !(sa instanceof BFn)) { yield* callv(sa, [o, name, v]); return; } o.d[name] = v; return; }
  if (o instanceof PyClass) { o.attrs[name] = v; return; }
  if (isHost(o)) { let r = o.$set(name, v); if (r && typeof r.then === 'function') yield r; return; }
  throw err('AttributeError', "can't set attribute '" + name + "' on '" + typeName(o) + "'");
}
// ---------- items: a[i], a[i:j], a[k] = v ----------
function* getItem(o, i) {
  if (Array.isArray(o)) { if (i instanceof Slice) { const r = sliceIdx(o.length, i.lo, i.hi, i.st).map((x) => o[x]); return o.__t ? mkT(r) : r; } return o[normIdx(i, o.length, o.__t ? 'tuple' : 'list')]; }
  if (typeof o === 'string') { if (i instanceof Slice) return sliceIdx(o.length, i.lo, i.hi, i.st).map((x) => o[x]).join(''); return o[normIdx(i, o.length, 'string')]; }
  if (o instanceof Dict) { const v = o.get(i); if (v !== undefined) return v; if (o.dflt) { const d = yield* callv(o.dflt, []); o.set(i, d); return d; } throw err('KeyError', yield* rep(i)); }
  if (o instanceof Range) { if (i instanceof Slice) { const ix = sliceIdx(o.len, i.lo, i.hi, i.st); return ix.map((k) => o.a + k * o.s); } return o.a + normIdx(i, o.len, 'range') * o.s; }
  if (o instanceof PyInst) { const f = findAttr(o.cls, '__getitem__'); if (f) return yield* callv(f, [o, i]); }
  if (isHost(o) && o.$item) { const v = o.$item(i); if (v !== undefined) return v; throw err('KeyError', yield* rep(i)); }
  throw err('TypeError', "'" + typeName(o) + "' object is not subscriptable");
}
function* setItem(o, i, v) {
  if (Array.isArray(o) && !o.__t) { if (i instanceof Slice) { const idx = sliceIdx(o.length, i.lo, i.hi, i.st), items = (yield* toList(v)).slice(); if (i.st == null || i.st === 1) { const { a, b } = sliceBounds(o.length, i.lo, i.hi, 1); o.splice(a, Math.max(0, b - a), ...items); } else { if (items.length !== idx.length) throw err('ValueError', 'attempt to assign sequence of size ' + items.length + ' to extended slice of size ' + idx.length); idx.forEach((x, k) => { o[x] = items[k]; }); } return; } o[normIdx(i, o.length, 'list assignment')] = v; return; }
  if (o instanceof Dict) { o.set(i, v); return; }
  if (o instanceof PyInst) { const f = findAttr(o.cls, '__setitem__'); if (f) { yield* callv(f, [o, i, v]); return; } }
  if (isHost(o) && o.$setItem) { let r = o.$setItem(i, v); if (r && typeof r.then === 'function') yield r; return; }
  throw err('TypeError', "'" + typeName(o) + "' object does not support item assignment");
}
function* delItem(o, i) {
  if (Array.isArray(o) && !o.__t) { if (i instanceof Slice) { sliceIdx(o.length, i.lo, i.hi, i.st).sort((a, b) => b - a).forEach((x) => o.splice(x, 1)); return; } o.splice(normIdx(i, o.length, 'list assignment'), 1); return; }
  if (o instanceof Dict) { if (!o.del(i)) throw err('KeyError', yield* rep(i)); return; }
  if (o instanceof PyInst) { const f = findAttr(o.cls, '__delitem__'); if (f) { yield* callv(f, [o, i]); return; } }
  throw err('TypeError', "'" + typeName(o) + "' object doesn't support item deletion");
}
// ---------- operators ----------
const DUN = { '+': ['__add__', '__radd__'], '-': ['__sub__', '__rsub__'], '*': ['__mul__', '__rmul__'], '/': ['__truediv__', '__rtruediv__'], '//': ['__floordiv__', '__rfloordiv__'], '%': ['__mod__', '__rmod__'], '**': ['__pow__', '__rpow__'], '@': ['__matmul__', '__rmatmul__'], '&': ['__and__', '__rand__'], '|': ['__or__', '__ror__'], '^': ['__xor__', '__rxor__'], '<<': ['__lshift__', '__rlshift__'], '>>': ['__rshift__', '__rrshift__'] };
const ORD = { '<': ['__lt__', '__gt__'], '>': ['__gt__', '__lt__'], '<=': ['__le__', '__ge__'], '>=': ['__ge__', '__le__'] };
function bitop(op, a, b) {
  if (Math.abs(a) < 2147483648 && Math.abs(b) < 2147483648) return op === '&' ? a & b : op === '|' ? a | b : op === '^' ? a ^ b : op === '<<' ? a * Math.pow(2, b) : Math.floor(a / Math.pow(2, b));
  const x = BigInt(Math.trunc(a)), y = BigInt(Math.trunc(b)); return Number(op === '&' ? x & y : op === '|' ? x | y : op === '^' ? x ^ y : op === '<<' ? x << y : x >> y);
}
function numop(op, a, b) {
  switch (op) {
    case '+': return a + b; case '-': return a - b; case '*': return a * b;
    case '/': if (b === 0) throw err('ZeroDivisionError', 'division by zero'); return a / b;
    case '//': return fdiv(a, b); case '%': return pmod(a, b);
    case '**': if (a === 0 && b < 0) throw err('ZeroDivisionError', '0.0 cannot be raised to a negative power'); return Math.pow(a, b);
    case '&': case '|': case '^': case '<<': case '>>': return bitop(op, a, b);
  }
  return undefined;
}
function* binop(op, a, b) {
  const ta = typeof a, tb = typeof b;
  if ((ta === 'number' || ta === 'boolean') && (tb === 'number' || tb === 'boolean')) { const r = numop(op, +a, +b); if (r !== undefined) return r; }
  if (ta === 'string') { if (op === '+' && tb === 'string') return a + b; if (op === '*' && tb === 'number') return b > 0 ? a.repeat(b) : ''; if (op === '%') return yield* pctFormat(a, b); }
  else if (tb === 'string' && op === '*' && ta === 'number') return a > 0 ? b.repeat(a) : '';
  if (Array.isArray(a)) {
    if (op === '+' && Array.isArray(b)) { const r = a.concat(b); return a.__t && b.__t ? mkT(r) : r; }
    if (op === '*' && tb === 'number') { let r = []; for (let i = 0; i < b; i++) r = r.concat(a); return a.__t ? mkT(r) : r; }
  } else if (Array.isArray(b) && op === '*' && ta === 'number') { let r = []; for (let i = 0; i < a; i++) r = r.concat(b); return b.__t ? mkT(r) : r; }
  if (a instanceof PySet && b instanceof PySet) {
    if (op === '|') return new PySet(a.vals().concat(b.vals())); if (op === '&') return new PySet(a.vals().filter((x) => b.has(x))); if (op === '-') return new PySet(a.vals().filter((x) => !b.has(x)));
    if (op === '^') return new PySet(a.vals().filter((x) => !b.has(x)).concat(b.vals().filter((x) => !a.has(x))));
  }
  if (a instanceof Dict && b instanceof Dict && op === '|') { const r = new Dict(); a.items().concat(b.items()).forEach((e) => r.set(e[0], e[1])); return r; }
  const d = DUN[op];
  if (a instanceof PyInst) { const f = findAttr(a.cls, d[0]); if (f) { const r = yield* callv(f, [a, b]); if (r !== NotImpl) return r; } }
  if (b instanceof PyInst) { const f = findAttr(b.cls, d[1]); if (f) { const r = yield* callv(f, [b, a]); if (r !== NotImpl) return r; } }
  if (isHost(a) && a.$binop) { const r = a.$binop(op, b); if (r !== undefined) return r; }
  throw err('TypeError', (op === '+' && ta === 'string' ? 'can only concatenate str (not "' + typeName(b) + '") to str' : "unsupported operand type(s) for " + op + ": '" + typeName(a) + "' and '" + typeName(b) + "'"));
}
const NotImpl = { notimpl: 1 };
function* eqv(a, b) {
  if (a === b) return true;
  const ta = typeof a, tb = typeof b;
  if (ta === 'number' || ta === 'boolean') { if (tb === 'number' || tb === 'boolean') return +a === +b; }
  else if (a === null || a === undefined || ta === 'string') { if (!(b instanceof PyInst)) return (a == null && b == null); }
  else if (Array.isArray(a)) { if (!Array.isArray(b) || a.length !== b.length || !!a.__t !== !!b.__t) return false; for (let i = 0; i < a.length; i++) if (!(yield* eqv(a[i], b[i]))) return false; return true; }
  else if (a instanceof Dict) { if (!(b instanceof Dict) || a.size !== b.size) return false; for (const [k, v] of a.m.values()) { const o = b.get(k); if (o === undefined || !(yield* eqv(v, o))) return false; } return true; }
  else if (a instanceof PySet) { if (!(b instanceof PySet) || a.size !== b.size) return false; return a.vals().every((x) => b.has(x)); }
  else if (a instanceof Range) { return b instanceof Range && a.len === b.len && (a.len === 0 || (a.a === b.a && a.s === b.s)); }
  if (a instanceof PyInst) { const f = findAttr(a.cls, '__eq__'); if (f) { const r = yield* callv(f, [a, b]); if (r !== NotImpl) return truthy(r); } }
  if (b instanceof PyInst) { const f = findAttr(b.cls, '__eq__'); if (f) { const r = yield* callv(f, [b, a]); if (r !== NotImpl) return truthy(r); } }
  return false;
}
function* order(op, a, b) {
  const ta = typeof a, tb = typeof b;
  if ((ta === 'number' || ta === 'boolean') && (tb === 'number' || tb === 'boolean')) { a = +a; b = +b; return op === '<' ? a < b : op === '>' ? a > b : op === '<=' ? a <= b : a >= b; }
  if (ta === 'string' && tb === 'string') return op === '<' ? a < b : op === '>' ? a > b : op === '<=' ? a <= b : a >= b;
  if (Array.isArray(a) && Array.isArray(b)) {
    const n = Math.min(a.length, b.length);
    for (let i = 0; i < n; i++) if (!(yield* eqv(a[i], b[i]))) return yield* order(op, a[i], b[i]);
    return op === '<' ? a.length < b.length : op === '>' ? a.length > b.length : op === '<=' ? a.length <= b.length : a.length >= b.length;
  }
  if (a instanceof PySet && b instanceof PySet) { const sub = a.vals().every((x) => b.has(x)), sup = b.vals().every((x) => a.has(x)); return op === '<=' ? sub : op === '>=' ? sup : op === '<' ? sub && a.size < b.size : sup && a.size > b.size; }
  const d = ORD[op];
  if (a instanceof PyInst) { const f = findAttr(a.cls, d[0]); if (f) { const r = yield* callv(f, [a, b]); if (r !== NotImpl) return truthy(r); } }
  if (b instanceof PyInst) { const f = findAttr(b.cls, d[1]); if (f) { const r = yield* callv(f, [b, a]); if (r !== NotImpl) return truthy(r); } }
  throw err('TypeError', "'" + op + "' not supported between instances of '" + typeName(a) + "' and '" + typeName(b) + "'");
}
function* contains(c, x) {
  if (typeof c === 'string') { if (typeof x !== 'string') throw err('TypeError', "'in <string>' requires string as left operand, not " + typeName(x)); return c.includes(x); }
  if (Array.isArray(c)) { for (let i = 0; i < c.length; i++) if (yield* eqv(c[i], x)) return true; return false; }
  if (c instanceof Dict || c instanceof PySet) return c.has(x);
  if (c instanceof Range) { const n = +x; return typeof x === 'number' && Number.isInteger(n) && (c.s > 0 ? n >= c.a && n < c.b : n <= c.a && n > c.b) && (n - c.a) % c.s === 0; }
  if (c instanceof PyInst) { const f = findAttr(c.cls, '__contains__'); if (f) return truthy(yield* callv(f, [c, x])); }
  if (isHost(c) && c.$has) return !!c.$has(x);
  const l = yield* toList(c); for (const y of l) if (yield* eqv(y, x)) return true; return false;
}
function* unop(op, v) {
  if (typeof v === 'number' || typeof v === 'boolean') return op === '-' ? -v : op === '+' ? +v : -v - 1;
  if (v instanceof PyInst) { const f = findAttr(v.cls, op === '-' ? '__neg__' : op === '+' ? '__pos__' : '__invert__'); if (f) return yield* callv(f, [v]); }
  throw err('TypeError', "bad operand type for unary " + op + ": '" + typeName(v) + "'");
}
// ---------- assignment targets ----------
function* assign(t, v, sc) {
  switch (t.k) {
    case 'name': setName(sc, t.v, v); return;
    case 'attr': yield* setAttr(yield* ev(t.o, sc), t.name, v); return;
    case 'index': { const o = yield* ev(t.o, sc); yield* setItem(o, yield* idx(t.i, sc), v); return; }
    case 'tuple': {
      const vals = yield* toList(v), si = t.els.findIndex((e) => e.k === 'star'), n = t.els.length;
      if (si < 0) { if (vals.length !== n) throw err('ValueError', vals.length < n ? 'not enough values to unpack (expected ' + n + ', got ' + vals.length + ')' : 'too many values to unpack (expected ' + n + ')'); for (let i = 0; i < n; i++) yield* assign(t.els[i], vals[i], sc); return; }
      if (vals.length < n - 1) throw err('ValueError', 'not enough values to unpack (expected at least ' + (n - 1) + ', got ' + vals.length + ')');
      const after = n - si - 1; for (let i = 0; i < si; i++) yield* assign(t.els[i], vals[i], sc);
      yield* assign(t.els[si].v, vals.slice(si, vals.length - after), sc); for (let i = 0; i < after; i++) yield* assign(t.els[si + 1 + i], vals[vals.length - after + i], sc); return;
    }
  }
  throw err('SyntaxError', 'cannot assign here');
}
function* idx(i, sc) { if (i.k === 'slice') return new Slice(i.lo ? yield* ev(i.lo, sc) : undefined, i.hi ? yield* ev(i.hi, sc) : undefined, i.st ? yield* ev(i.st, sc) : undefined); if (i.k === 'tuple' && i.els.some((e) => e.k === 'slice')) { const o = []; for (const e of i.els) o.push(yield* idx(e, sc)); return mkT(o); } return yield* ev(i, sc); }
// ---------- expressions ----------
function* fstring(parts, sc) {
  let out = '';
  for (const p of parts) { if (p.s != null) out += p.s; else { const v = yield* ev(p.e, sc); const spec = p.spec ? yield* fstring(p.spec, sc) : ''; out += yield* fmtValue(v, p.conv, spec); } }
  return out;
}
function* evArgs(n, sc) {
  const args = []; for (const a of n.args) { if (a.k === 'star') { const l = yield* toList(yield* ev(a.v, sc)); for (const x of l) args.push(x); } else args.push(yield* ev(a, sc)); }
  let kw = null; if (n.kw.length) { kw = Object.create(null); for (const k of n.kw) { if (k.dstar) { const d = yield* ev(k.v, sc); if (!(d instanceof Dict)) throw err('TypeError', 'argument after ** must be a mapping'); d.items().forEach((e) => { kw[e[0]] = e[1]; }); } else kw[k.name] = yield* ev(k.v, sc); } }
  return { args: args, kw: kw };
}
function* comp(n, sc) {
  const cs = new Scope(sc, 'comp'), out = n.kind === 'dict' ? new Dict() : n.kind === 'set' ? new PySet() : [];
  function* loop(i) {
    if (i === n.fors.length) { if (n.kind === 'dict') out.set(yield* ev(n.el, cs), yield* ev(n.el2, cs)); else if (n.kind === 'set') out.add(yield* ev(n.el, cs)); else out.push(yield* ev(n.el, cs)); return; }
    const f = n.fors[i], it = yield* ev(f.it, i === 0 ? sc : cs), arr = it instanceof Range ? null : yield* toList(it);
    const len = arr ? arr.length : it.len;
    for (let j = 0; j < (arr ? arr.length : len); j++) {
      yield* assign(f.target, arr ? arr[j] : it.a + j * it.s, cs); let ok = true;
      for (const c of f.conds) if (!truthy(yield* ev(c, cs))) { ok = false; break; }
      if (ok) yield* loop(i + 1);
    }
  }
  yield* loop(0); return out;
}
function* ev(n, sc) {
  switch (n.k) {
    case 'num': case 'str': case 'const': return n.v;
    case 'name': { for (let s = sc; s; s = s.parent) { const x = s.v[n.v]; if (x !== undefined) return x; } return lookup(sc, n.v); }
    case 'paren': return yield* ev(n.v, sc);
    case 'fstr': return yield* fstring(n.parts, sc);
    case 'bin': {
      const a = yield* ev(n.l, sc), b = yield* ev(n.r, sc);
      if (typeof a === 'number' && typeof b === 'number') { const r = numop(n.op, a, b); if (r !== undefined) { return r; } }
      sc.fr.line = n.line; return yield* binop(n.op, a, b);
    }
    case 'un': return yield* unop(n.op, yield* ev(n.v, sc));
    case 'not': return !truthy(yield* ev(n.v, sc));
    case 'and': { const a = yield* ev(n.l, sc); return truthy(a) ? yield* ev(n.r, sc) : a; }
    case 'or': { const a = yield* ev(n.l, sc); return truthy(a) ? a : yield* ev(n.r, sc); }
    case 'ifx': return truthy(yield* ev(n.c, sc)) ? yield* ev(n.a, sc) : yield* ev(n.b, sc);
    case 'cmp': {
      let a = yield* ev(n.first, sc);
      for (let i = 0; i < n.ops.length; i++) {
        const op = n.ops[i], b = yield* ev(n.rest[i], sc); let r;
        if (typeof a === 'number' && typeof b === 'number' && op.length <= 2 && op !== 'in' && op !== 'is') r = op === '<' ? a < b : op === '>' ? a > b : op === '==' ? a === b : op === '!=' ? a !== b : op === '<=' ? a <= b : a >= b;
        else { sc.fr.line = n.line; r = op === '==' ? yield* eqv(a, b) : op === '!=' ? !(yield* eqv(a, b)) : op === 'in' ? yield* contains(b, a) : op === 'not in' ? !(yield* contains(b, a)) : op === 'is' ? a === b || (a == null && b == null) : op === 'is not' ? !(a === b || (a == null && b == null)) : yield* order(op, a, b); }
        if (!r) return false; a = b;
      }
      return true;
    }
    case 'attr': { const o = yield* ev(n.o, sc); sc.fr.line = n.line; return yield* getAttr(o, n.name); }
    case 'index': { const o = yield* ev(n.o, sc), i = yield* idx(n.i, sc); sc.fr.line = n.line; return yield* getItem(o, i); }
    case 'call': {
      const fn = n.f;
      if (fn.k === 'name' && fn.v === 'super' && n.args.length === 0) { let s = sc; while (s && !(s.fn && s.fn.cls)) s = s.parent; if (!s) throw err('RuntimeError', 'super(): no class here'); const self = s.v[s.fn.params[0].name]; return new SuperP(self, s.fn.cls); }
      const f = yield* ev(fn, sc), { args, kw } = yield* evArgs(n, sc); sc.fr.line = n.line;
      return yield* callv(f, args, kw);
    }
    case 'list': { const o = []; for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) o.push(x); } else o.push(yield* ev(e, sc)); } return o; }
    case 'tuple': { const o = []; for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) o.push(x); } else o.push(yield* ev(e, sc)); } return mkT(o); }
    case 'set': { const s = new PySet(); for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) s.add(x); } else s.add(yield* ev(e, sc)); } return s; }
    case 'dict': { const d = new Dict(); for (const it of n.items) { if (it.dstar) { const o = yield* ev(it.v, sc); if (!(o instanceof Dict)) throw err('TypeError', "'" + typeName(o) + "' object is not a mapping"); o.items().forEach((e) => d.set(e[0], e[1])); } else { const k = yield* ev(it.k, sc); d.set(k, yield* ev(it.v, sc)); } } return d; }
    case 'comp': return yield* comp(n, sc);
    case 'lambda': { const f = new PyFunc('<lambda>', n.params, n, sc, sc.file, true); f.body = n.body; f.defs = []; for (let i = 0; i < n.params.length; i++) if (n.params[i].def) f.defs[i] = yield* ev(n.params[i].def, sc); return f; }
    case 'walrus': { const v = yield* ev(n.v, sc); let s = sc; while (s.kind === 'comp') s = s.parent; setName(s, n.name, v); return v; }
    case 'await': { let v = yield* ev(n.v, sc); if (v && typeof v.then === 'function') v = yield v; return v; }
    case 'slice': return new Slice(n.lo ? yield* ev(n.lo, sc) : undefined, n.hi ? yield* ev(n.hi, sc) : undefined, n.st ? yield* ev(n.st, sc) : undefined);
    case 'star': throw err('SyntaxError', "can't use a starred expression here");
  }
  throw err('RuntimeError', 'cannot run this kind of expression: ' + n.k);
}
// ---------- statements ----------
const NONE_FN = new BFn('__init__', () => null);
function* execBlock(body, sc) { for (let i = 0; i < body.length; i++) { const r = yield* exec(body[i], sc); if (r) return r; } return undefined; }
function dbgCheck(n, sc) {
  const key = sc.file + ':' + n.line, depth = cur ? cur.stack.length : 0; let stop = false;
  if (dbg.mode === 'into') stop = true; else if (dbg.mode === 'over' && depth <= dbg.depth) stop = true; else if (dbg.mode === 'out' && depth < dbg.depth) stop = true;
  if (!stop && dbg.bps.has(key)) stop = true; if (!stop) return null;
  dbg.mode = 'run';
  return new Promise((res) => { dbg.paused = { file: sc.file, line: n.line, scope: sc, depth: depth, stack: cur ? cur.stack.map((f) => ({ fn: f.fn, file: f.file, line: f.line })) : [], resume: (mode) => { dbg.paused = null; dbg.mode = mode || 'run'; dbg.depth = depth; res(); } }; if (IP && IP.opts.onPause) IP.opts.onPause(dbg.paused); });
}
function* exec(n, sc) {
  sc.fr.line = n.line;
  if (++steps > 4000) { steps = 0; yield TICK; }
  if (dbg.on) { const p = dbgCheck(n, sc); if (p) yield p; }
  switch (n.k) {
    case 'expr': yield* ev(n.v, sc); return undefined;
    case 'assign': { const v = yield* ev(n.v, sc); for (const t of n.targets) yield* assign(t, v, sc); return undefined; }
    case 'aug': {
      const t = n.target; let o, i, cur0;
      if (t.k === 'name') cur0 = yield* ev(t, sc); else if (t.k === 'attr') { o = yield* ev(t.o, sc); cur0 = yield* getAttr(o, t.name); } else { o = yield* ev(t.o, sc); i = yield* idx(t.i, sc); cur0 = yield* getItem(o, i); }
      const r = yield* ev(n.v, sc); let nv;
      if (typeof cur0 === 'number' && typeof r === 'number') { nv = numop(n.op, cur0, r); if (nv === undefined) nv = yield* binop(n.op, cur0, r); }
      else if (Array.isArray(cur0) && !cur0.__t && n.op === '+') { for (const x of yield* toList(r)) cur0.push(x); nv = cur0; }
      else { if (cur0 instanceof PyInst) { const f = findAttr(cur0.cls, '__i' + DUN[n.op][0].slice(2)); if (f) { nv = yield* callv(f, [cur0, r]); } } if (nv === undefined) nv = yield* binop(n.op, cur0, r); }
      if (t.k === 'name') setName(sc, t.v, nv); else if (t.k === 'attr') yield* setAttr(o, t.name, nv); else yield* setItem(o, i, nv); return undefined;
    }
    case 'if': { for (let i = 0; i < n.tests.length; i++) if (truthy(yield* ev(n.tests[i], sc))) return yield* execBlock(n.blocks[i], sc); if (n.els) return yield* execBlock(n.els, sc); return undefined; }
    case 'while': {
      while (truthy(yield* ev(n.c, sc))) { const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } if (++steps > 4000) { steps = 0; yield TICK; } }
      if (n.els) return yield* execBlock(n.els, sc); return undefined;
    }
    case 'for': {
      const it = yield* ev(n.it, sc);
      if (it instanceof Range) {
        const len = it.len; for (let j = 0; j < len; j++) { yield* assign(n.target, it.a + j * it.s, sc); const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } }
      } else {
        const arr = yield* toList(it); for (let j = 0; j < arr.length; j++) { yield* assign(n.target, arr[j], sc); const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } }
      }
      if (n.els) return yield* execBlock(n.els, sc); return undefined;
    }
    case 'break': return BRK; case 'continue': return CNT; case 'pass': return undefined;
    case 'return': return { c: 3, v: n.v ? yield* ev(n.v, sc) : null };
    case 'def': {
      const f = new PyFunc(n.name, n.params, n.body, sc.kind === 'class' ? sc.parent : sc, sc.file, false); f.defs = [];
      for (let i = 0; i < n.params.length; i++) if (n.params[i].def) f.defs[i] = yield* ev(n.params[i].def, sc);
      const b0 = n.body[0]; if (b0 && b0.k === 'expr' && b0.v.k === 'str') f.doc = b0.v.v;
      let v = f; if (n.decos) for (let i = n.decos.length - 1; i >= 0; i--) v = yield* callv(yield* ev(n.decos[i], sc), [v]);
      setName(sc, n.name, v); return undefined;
    }
    case 'class': {
      const bases = []; for (const b of n.bases) { const c = yield* ev(b, sc); if (!(c instanceof PyClass)) throw err('TypeError', 'a class can only inherit from another class'); bases.push(c); }
      const cs = new Scope(sc, 'class'); const r = yield* execBlock(n.body, cs); if (r && r.c === 3) return r;
      const cls = new PyClass(n.name, bases.length ? bases : [OBJECT], cs.v);
      Object.keys(cs.v).forEach((k) => { let a = cs.v[k]; if (a instanceof SMethod || a instanceof CMethod) a = a.fn; if (a instanceof Prop) { if (a.fget instanceof PyFunc) a.fget.cls = cls; if (a.fset instanceof PyFunc) a.fset.cls = cls; } if (a instanceof PyFunc) a.cls = cls; });
      let v = cls; if (n.decos) for (let i = n.decos.length - 1; i >= 0; i--) v = yield* callv(yield* ev(n.decos[i], sc), [v]);
      setName(sc, n.name, v); return undefined;
    }
    case 'try': {
      let result;
      try {
        let raised = null;
        try { result = yield* execBlock(n.body, sc); }
        catch (e) {
          const ex = toRaise(e); if (!ex) throw e;
          let handled = false;
          for (const h of n.handlers) {
            let ok = !h.type;
            if (!ok) { const t = yield* ev(h.type, sc); const ts = Array.isArray(t) ? t : [t]; ok = ts.some((c) => c instanceof PyClass && isSub(ex.exc.cls, c)); }
            if (ok) {
              if (h.name) setName(sc, h.name, ex.exc); const saved = sc.exc; sc.exc = ex; ex.exc.tb = null;
              try { result = yield* execBlock(h.body, sc); } finally { sc.exc = saved; }
              handled = true; break;
            }
          }
          if (!handled) throw ex; raised = true;
        }
        if (!raised && n.els && !(result)) result = yield* execBlock(n.els, sc);
      } finally {
        if (n.fin) { const r2 = yield* execBlock(n.fin, sc); if (r2) return r2; }
      }
      return result;
    }
    case 'raise': {
      if (!n.e) { if (!sc.exc) throw err('RuntimeError', 'No active exception to re-raise'); throw sc.exc; }
      let v = yield* ev(n.e, sc); if (v instanceof PyClass) v = yield* instantiate(v, []);
      if (!(v instanceof PyInst) || !isSub(v.cls, BASEEXC)) throw err('TypeError', 'exceptions must derive from BaseException');
      throw new Raise(v);
    }
    case 'assert': { if (!truthy(yield* ev(n.c, sc))) { const m = n.m ? yield* ev(n.m, sc) : undefined; throw new Raise(makeExc('AssertionError', m)); } return undefined; }
    case 'global': { sc.glob = sc.glob || new Set(); n.names.forEach((x) => sc.glob.add(x)); return undefined; }
    case 'nonlocal': { sc.nl = sc.nl || new Set(); n.names.forEach((x) => sc.nl.add(x)); return undefined; }
    case 'del': {
      for (const t of n.targets) { if (t.k === 'name') { if (sc.v[t.v] === undefined) throw err('NameError', "name '" + t.v + "' is not defined"); delete sc.v[t.v]; } else if (t.k === 'index') yield* delItem(yield* ev(t.o, sc), yield* idx(t.i, sc)); else if (t.k === 'attr') { const o = yield* ev(t.o, sc); if (o instanceof PyInst) delete o.d[t.name]; } }
      return undefined;
    }
    case 'import': { for (const it of n.items) { const first = it.name.split('.')[0]; const m = yield* IP.importMod(it.as ? it.name : first); setName(sc, it.as || first, m); } return undefined; }
    case 'from': {
      const m = yield* IP.importMod(n.mod);
      for (const it of n.names) { if (it.name === '*') { Object.keys(m.attrs).forEach((k) => { if (!k.startsWith('_')) setName(sc, k, m.attrs[k]); }); continue; } const v = m.attrs[it.name]; if (v === undefined) throw err('ImportError', "cannot import name '" + it.name + "' from '" + n.mod + "'"); setName(sc, it.as || it.name, v); }
      return undefined;
    }
    case 'with': {
      const entered = [];
      try {
        for (const it of n.items) { const c = yield* ev(it.e, sc); let v = c; if (c instanceof PyInst) { const en = findAttr(c.cls, '__enter__'); if (en) v = yield* callv(en, [c]); } entered.push(c); if (it.as) yield* assign(it.as, v, sc); }
        return yield* execBlock(n.body, sc);
      } finally { for (let i = entered.length - 1; i >= 0; i--) { const c = entered[i]; if (c instanceof PyInst) { const ex = findAttr(c.cls, '__exit__'); if (ex) yield* callv(ex, [c, null, null, null]); } } }
    }
  }
  throw err('RuntimeError', 'cannot run this kind of statement: ' + n.k);
}
function toRaise(e) {
  if (e instanceof Raise) return e;
  if (e instanceof RangeError) return err('RecursionError', 'maximum recursion depth exceeded');
  if (e && e.rpSyntax) return err('SyntaxError', e.message);
  if (e && e.rpAbort) return null;
  if (e instanceof Error) return err('RuntimeError', 'internal error: ' + e.message);
  return null;
}

/* ---- ripple 4-lib.js ---- */
/* Ripple, part 4: the built-in functions, the little standard library (math, random, time, json, re, string, datetime, collections), and the Interp object the app talks to. */
const BI = Object.create(null);
const fn = (name, f, gen) => new BFn(name, f, gen);
const def = (name, f, gen) => { BI[name] = fn(name, f, gen); };
const mkType = (name, call, chk, methods, gen, statics) => { const t = new BType(name, call, chk, gen); t.methods = methods; t.statics = statics; BI[name] = t; return t; };
function host(spec) {
  const h = { __host: true, spec: spec, $get: spec.get || (() => undefined), $set: spec.set || ((n) => { throw err('AttributeError', "can't set '" + n + "'"); }), $type: () => spec.type || 'object', $repr: spec.repr || null };
  ['item', 'setItem', 'call', 'iter', 'has', 'len', 'binop'].forEach((k) => { if (spec[k]) h['$' + k] = spec[k]; }); return h;
}
const hashId = new WeakMap(); let idN = 1000;
const toInt = (v, base) => {
  if (typeof v === 'number') { if (!isFinite(v)) throw err(isNaN(v) ? 'ValueError' : 'OverflowError', isNaN(v) ? 'cannot convert float NaN to integer' : 'cannot convert float infinity to integer'); return Math.trunc(v); } if (typeof v === 'boolean') return +v;
  if (typeof v === 'string') { const s = v.trim().replace(/_/g, ''); const b = base || 10; const ok = b === 10 ? /^[+-]?\d+$/.test(s) : b === 16 ? /^[+-]?(0[xX])?[0-9a-fA-F]+$/.test(s) : b === 2 ? /^[+-]?(0[bB])?[01]+$/.test(s) : b === 8 ? /^[+-]?(0[oO])?[0-7]+$/.test(s) : /^[+-]?[0-9a-zA-Z]+$/.test(s); const n = ok ? parseInt(s.replace(/^([+-]?)0[xXbBoO]/, '$1'), b) : NaN; if (isNaN(n)) throw err('ValueError', 'invalid literal for int() with base ' + b + ': ' + strRepr(v)); return n; }
  if (v instanceof PyInst) { const f = findAttr(v.cls, '__int__'); if (f) return run0(callv(f, [v])); }
  throw err('TypeError', "int() argument must be a string, a bytes-like object or a real number, not '" + typeName(v) + "'");
};
const toFloat = (v) => {
  if (typeof v === 'number') return v; if (typeof v === 'boolean') return +v;
  if (typeof v === 'string') { const s = v.trim().replace(/_/g, '').toLowerCase(); if (/^[+-]?(inf|infinity)$/.test(s)) return s[0] === '-' ? -Infinity : Infinity; if (s === 'nan') return NaN; if (!/^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$/.test(s)) throw err('ValueError', 'could not convert string to float: ' + strRepr(v)); return parseFloat(s); }
  if (v instanceof PyInst) { const f = findAttr(v.cls, '__float__'); if (f) return run0(callv(f, [v])); }
  throw err('TypeError', "float() argument must be a string or a number, not '" + typeName(v) + "'");
};
const T_INT = mkType('int', (a, k) => (a.length ? toInt(a[0], a[1] !== undefined ? a[1] : kwGet(k, 'base')) : 0), (v) => typeof v === 'number' && Number.isInteger(v), NUMM);
const T_FLOAT = mkType('float', (a) => (a.length ? toFloat(a[0]) : 0), (v) => typeof v === 'number' && !Number.isInteger(v), NUMM);
const T_BOOL = mkType('bool', (a) => (a.length ? truthy(a[0]) : false), (v) => typeof v === 'boolean', null);
const T_STR = mkType('str', function* (a) { return a.length ? yield* str(a[0]) : ''; }, (v) => typeof v === 'string', STR, true);
const T_LIST = mkType('list', function* (a) { return a.length ? (yield* toList(a[0])).slice() : []; }, (v) => Array.isArray(v) && !v.__t, LIST, true);
const T_TUPLE = mkType('tuple', function* (a) { return mkT(a.length ? (yield* toList(a[0])).slice() : []); }, (v) => isTuple(v), TUPLE, true);
const T_DICT = mkType('dict', function* (a, k) { const d = new Dict(); if (a.length) { if (a[0] instanceof Dict) a[0].items().forEach((e) => d.set(e[0], e[1])); else for (const e of yield* toList(a[0])) { const p = yield* toList(e); if (p.length !== 2) throw err('ValueError', 'dictionary update sequence element has the wrong length'); d.set(p[0], p[1]); } } if (k) Object.keys(k).forEach((x) => d.set(x, k[x])); return d; }, (v) => v instanceof Dict, DICT, true, { fromkeys: fn('fromkeys', (a) => { const d = new Dict(); run0(toList(a[0])).forEach((x) => d.set(x, a.length > 1 ? a[1] : null)); return d; }) });
const T_SET = mkType('set', function* (a) { return new PySet(a.length ? yield* toList(a[0]) : []); }, (v) => v instanceof PySet, SETM, true);
mkType('frozenset', function* (a) { return new PySet(a.length ? yield* toList(a[0]) : []); }, (v) => v instanceof PySet, SETM, true);
mkType('range', (a) => { need(a, 1, 3, 'range'); const n = a.map((x) => intArg(x, 'range() argument')); const r = n.length === 1 ? new Range(0, n[0], 1) : new Range(n[0], n[1], n[2] === undefined ? 1 : n[2]); if (r.s === 0) throw err('ValueError', 'range() arg 3 must not be zero'); return r; }, (v) => v instanceof Range, {});
mkType('object', () => new PyInst(OBJECT), () => true, {});
OBJECT.attrs.__init__ = NONE_FN;
Object.keys(EXC).forEach((k) => { BI[k] = EXC[k]; });
BI.NotImplemented = NotImpl; BI.Ellipsis = null;
BI.staticmethod = fn('staticmethod', (a) => new SMethod(a[0])); BI.classmethod = fn('classmethod', (a) => new CMethod(a[0])); BI.property = fn('property', (a) => new Prop(a[0], a[1] || null)); BI.super = fn('super', () => { throw err('RuntimeError', 'super() only works inside a method'); });
def('print', function* (a, k) { const sep = kwGet(k, 'sep', ' '), end = kwGet(k, 'end', '\n'); const p = []; for (const x of a) p.push(yield* str(x)); if (IP && IP.opts.out) IP.opts.out(p.join(sep === null ? ' ' : sep) + (end === null ? '\n' : end), 'out'); return null; }, true);
def('len', (a) => { need(a, 1, 1, 'len'); const v = a[0]; if (typeof v === 'string' || Array.isArray(v)) return v.length; if (v instanceof Dict || v instanceof PySet) return v.size; if (v instanceof Range) return v.len; if (isHost(v) && v.$len) return v.$len(); if (v instanceof PyInst) { const f = findAttr(v.cls, '__len__'); if (f) return run0(callv(f, [v])); } throw err('TypeError', "object of type '" + typeName(v) + "' has no len()"); });
def('abs', (a) => { const v = a[0]; if (typeof v === 'number' || typeof v === 'boolean') return Math.abs(v); if (v instanceof PyInst) { const f = findAttr(v.cls, '__abs__'); if (f) return run0(callv(f, [v])); } throw err('TypeError', "bad operand type for abs(): '" + typeName(v) + "'"); });
def('round', (a, k) => { const nd = a.length > 1 ? a[1] : kwGet(k, 'ndigits', undefined); if (typeof a[0] !== 'number' && typeof a[0] !== 'boolean') throw err('TypeError', "type " + typeName(a[0]) + " doesn't define __round__ method"); return pyRound(+a[0], nd === null ? undefined : nd); });
def('min', function* (a, k) { return yield* minmax('min', a, k, '<'); }, true); def('max', function* (a, k) { return yield* minmax('max', a, k, '>'); }, true);
function* minmax(nm, a, k, op) {
  const items = a.length === 1 ? yield* toList(a[0]) : a, key = kwGet(k, 'key', null);
  if (!items.length) { if (k && k.default !== undefined) return k.default; throw err('ValueError', nm + '() arg is an empty sequence'); }
  let best = items[0], bk = key ? yield* callv(key, [best]) : best;
  for (let i = 1; i < items.length; i++) { const kx = key ? yield* callv(key, [items[i]]) : items[i]; if (yield* order(op, kx, bk)) { best = items[i]; bk = kx; } }
  return best;
}
def('sum', function* (a, k) { const items = yield* toList(a[0]); let t = a.length > 1 ? a[1] : kwGet(k, 'start', 0); if (typeof t === 'number' && items.every((x) => typeof x === 'number')) { let c = 0; for (const x of items) { const s = t + x; c += Math.abs(t) >= Math.abs(x) ? (t - s) + x : (x - s) + t; t = s; } return isFinite(t) ? t + c : t; } for (const x of items) t = yield* binop('+', t, x); return t; }, true);
def('sorted', function* (a, k) { return yield* sortBy((yield* toList(a[0])).slice(), kwGet(k, 'key', null), truthy(kwGet(k, 'reverse', false))); }, true);
def('reversed', function* (a) { return (yield* toList(a[0])).slice().reverse(); }, true);
def('enumerate', function* (a, k) { const st = a.length > 1 ? a[1] : kwGet(k, 'start', 0); return (yield* toList(a[0])).map((x, i) => mkT([i + st, x])); }, true);
def('zip', function* (a) { const ls = []; for (const x of a) ls.push(yield* toList(x)); const n = ls.length ? Math.min(...ls.map((l) => l.length)) : 0; const o = []; for (let i = 0; i < n; i++) o.push(mkT(ls.map((l) => l[i]))); return o; }, true);
def('map', function* (a) { const ls = []; for (const x of a.slice(1)) ls.push(yield* toList(x)); const n = Math.min(...ls.map((l) => l.length)), o = []; for (let i = 0; i < n; i++) o.push(yield* callv(a[0], ls.map((l) => l[i]))); return o; }, true);
def('filter', function* (a) { const o = []; for (const x of yield* toList(a[1])) if (truthy(a[0] === null ? x : yield* callv(a[0], [x]))) o.push(x); return o; }, true);
def('any', function* (a) { for (const x of yield* toList(a[0])) if (truthy(x)) return true; return false; }, true); def('all', function* (a) { for (const x of yield* toList(a[0])) if (!truthy(x)) return false; return true; }, true);
def('repr', function* (a) { return yield* rep(a[0]); }, true); def('format', function* (a) { return yield* fmtValue(a[0], null, a[1] || ''); }, true);
def('chr', (a) => String.fromCodePoint(intArg(a[0]))); def('ord', (a) => { if (typeof a[0] !== 'string' || [...a[0]].length !== 1) throw err('TypeError', 'ord() expected a character'); return a[0].codePointAt(0); });
def('hex', (a) => (a[0] < 0 ? '-0x' + (-a[0]).toString(16) : '0x' + a[0].toString(16))); def('bin', (a) => (a[0] < 0 ? '-0b' + (-a[0]).toString(2) : '0b' + a[0].toString(2))); def('oct', (a) => (a[0] < 0 ? '-0o' + (-a[0]).toString(8) : '0o' + a[0].toString(8)));
def('divmod', (a) => mkT([fdiv(a[0], a[1]), pmod(a[0], a[1])]));
def('pow', (a) => { if (a.length > 2) { let r = 1n, b = BigInt(a[0]) % BigInt(a[2]), e = BigInt(a[1]); const m = BigInt(a[2]); while (e > 0n) { if (e & 1n) r = (r * b) % m; b = (b * b) % m; e >>= 1n; } return Number(r); } return numop('**', a[0], a[1]); });
def('isinstance', (a) => { const v = a[0], t = a[1]; const one = (c) => (c instanceof BType ? c.chk(v) : c instanceof PyClass ? (v instanceof PyInst ? isSub(v.cls, c) : c === OBJECT) : false); return Array.isArray(t) ? t.some(one) : one(t); });
def('issubclass', (a) => { const one = (c) => a[0] instanceof PyClass && c instanceof PyClass && isSub(a[0], c); return Array.isArray(a[1]) ? a[1].some(one) : one(a[1]); });
const typeObjs = {}; def('type', (a) => { const v = a[0]; if (v instanceof PyInst) return v.cls; const n = typeName(v); return BI[n] || typeObjs[n] || (typeObjs[n] = new BType(n, () => null, () => false, null)); });
def('callable', (a) => a[0] instanceof PyFunc || a[0] instanceof BFn || a[0] instanceof Bound || a[0] instanceof PyClass || (a[0] instanceof PyInst && !!findAttr(a[0].cls, '__call__')) || (isHost(a[0]) && !!a[0].$call));
def('hasattr', function* (a) { try { yield* getAttr(a[0], a[1]); return true; } catch (e) { if (e instanceof Raise && isSub(e.exc.cls, EXC.AttributeError)) return false; throw e; } }, true);
def('getattr', function* (a) { try { return yield* getAttr(a[0], a[1]); } catch (e) { if (a.length > 2 && e instanceof Raise && isSub(e.exc.cls, EXC.AttributeError)) return a[2]; throw e; } }, true);
def('setattr', function* (a) { yield* setAttr(a[0], a[1], a[2]); return null; }, true); def('delattr', (a) => { if (a[0] instanceof PyInst) delete a[0].d[a[1]]; return null; });
def('id', (a) => { const v = a[0]; if (v === null || typeof v !== 'object') return typeof v === 'number' ? v : 1; if (!hashId.has(v)) hashId.set(v, ++idN); return hashId.get(v); });
def('iter', function* (a) { return new PyIter((yield* toList(a[0])).slice()); }, true);
def('next', function* (a) { const it = a[0]; if (it instanceof PyIter) { if (it.i < it.arr.length) return it.arr[it.i++]; if (a.length > 1) return a[1]; throw new Raise(makeExc('StopIteration')); } if (it instanceof PyInst) { const f = findAttr(it.cls, '__next__'); if (f) return yield* callv(f, [it]); } throw err('TypeError', "'" + typeName(it) + "' object is not an iterator"); }, true);
def('input', (a) => (IP && IP.opts.ask ? IP.opts.ask(a.length ? strSync(a[0]) : '') : ''));
def('dir', (a) => { const v = a[0]; let n = []; if (v instanceof PyInst) n = Object.keys(v.d).concat(...mroOf(v.cls).map((c) => Object.keys(c.attrs))); else if (v instanceof PyClass) n = [].concat(...mroOf(v).map((c) => Object.keys(c.attrs))); else if (v instanceof Module) n = Object.keys(v.attrs); else if (isHost(v) && v.spec.keys) n = v.spec.keys(); else if (typeof v === 'string') n = Object.keys(STR); else if (Array.isArray(v)) n = Object.keys(v.__t ? TUPLE : LIST); else if (v instanceof Dict) n = Object.keys(DICT); else if (v instanceof PySet) n = Object.keys(SETM); return Array.from(new Set(n)).filter((x) => !x.startsWith('__')).sort(); });
def('vars', (a) => { const d = new Dict(); if (a[0] instanceof PyInst) Object.keys(a[0].d).forEach((k) => d.set(k, a[0].d[k])); return d; });
def('eval', function* (a) { if (typeof a[0] !== 'string') throw err('TypeError', 'eval() arg 1 must be a string'); let ast; try { ast = parseProgram(a[0].trim(), true); } catch (e) { if (e && e.rpSyntax) throw err('SyntaxError', e.message); throw e; } return yield* ev(ast, IP.G); }, true);
def('exit', () => { throw Object.assign(new Error('exit'), { rpAbort: true, rpExit: true }); }); BI.quit = BI.exit;
// ---------- a seeded random numbers source ----------
let seedState = (Math.random() * 4294967296) >>> 0;
const rnd = () => { seedState = (seedState + 0x6D2B79F5) >>> 0; let t = seedState; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
// ---------- python <-> plain JavaScript values (json, fetch, storage) ----------
function toJs(v) {
  if (v === null || v === undefined) return null; if (typeof v !== 'object') return v;
  if (Array.isArray(v)) return v.map(toJs); if (v instanceof PySet) return v.vals().map(toJs);
  if (v instanceof Dict) { const o = {}; v.items().forEach((e) => { o[typeof e[0] === 'string' ? e[0] : strSync(e[0])] = toJs(e[1]); }); return o; }
  if (v instanceof PyInst) { const o = {}; Object.keys(v.d).forEach((k) => { o[k] = toJs(v.d[k]); }); return o; }
  throw err('TypeError', 'Object of type ' + typeName(v) + ' is not JSON serializable');
}
function fromJs(v) {
  if (v === null || v === undefined) return null; if (typeof v !== 'object') return v;
  if (Array.isArray(v)) return v.map(fromJs); const d = new Dict(); Object.keys(v).forEach((k) => d.set(k, fromJs(v[k]))); return d;
}
// ---------- the standard library ----------
const mf = (f) => (a) => f(...a.map((x) => (typeof x === 'boolean' ? +x : x)));
const num1 = (nm, f) => fn(nm, (a) => { if (typeof a[0] !== 'number' && typeof a[0] !== 'boolean') throw err('TypeError', 'must be real number, not ' + typeName(a[0])); return f(+a[0]); });
const gcd = (a, b) => { a = Math.abs(a); b = Math.abs(b); while (b) { [a, b] = [b, a % b]; } return a; };
const MATH = {
  pi: Math.PI, e: Math.E, tau: 2 * Math.PI, inf: Infinity, nan: NaN,
  sqrt: num1('sqrt', (x) => { if (x < 0) throw err('ValueError', 'math domain error'); return Math.sqrt(x); }), sin: num1('sin', Math.sin), cos: num1('cos', Math.cos), tan: num1('tan', Math.tan), asin: num1('asin', Math.asin), acos: num1('acos', Math.acos), atan: num1('atan', Math.atan),
  sinh: num1('sinh', Math.sinh), cosh: num1('cosh', Math.cosh), tanh: num1('tanh', Math.tanh), exp: num1('exp', Math.exp), floor: num1('floor', Math.floor), ceil: num1('ceil', Math.ceil), trunc: num1('trunc', Math.trunc), fabs: num1('fabs', Math.abs),
  log2: num1('log2', (x) => { if (x <= 0) throw err('ValueError', 'math domain error'); return Math.log2(x); }), log10: num1('log10', (x) => { if (x <= 0) throw err('ValueError', 'math domain error'); return Math.log10(x); }),
  log: fn('log', (a) => { if (a[0] <= 0) throw err('ValueError', 'math domain error'); return a.length > 1 ? Math.log(a[0]) / Math.log(a[1]) : Math.log(a[0]); }),
  atan2: fn('atan2', mf(Math.atan2)), pow: fn('pow', mf(Math.pow)), hypot: fn('hypot', mf(Math.hypot)), fmod: fn('fmod', mf((a, b) => a % b)), copysign: fn('copysign', mf((a, b) => Math.sign(b) * Math.abs(a))),
  degrees: num1('degrees', (x) => (x * 180) / Math.PI), radians: num1('radians', (x) => (x * Math.PI) / 180), isnan: num1('isnan', isNaN), isinf: num1('isinf', (x) => x === Infinity || x === -Infinity), isfinite: num1('isfinite', isFinite),
  factorial: fn('factorial', (a) => { const n = intArg(a[0]); if (n < 0) throw err('ValueError', 'factorial() not defined for negative values'); let r = 1; for (let i = 2; i <= n; i++) r *= i; return r; }),
  gcd: fn('gcd', (a) => a.reduce((x, y) => gcd(x, y), 0)), lcm: fn('lcm', (a) => a.reduce((x, y) => (x && y ? Math.abs(x * y) / gcd(x, y) : 0), 1)),
  comb: fn('comb', (a) => { let r = 1; const n = a[0], k = Math.min(a[1], n - a[1]); for (let i = 1; i <= k; i++) r = (r * (n - k + i)) / i; return Math.round(r); }), perm: fn('perm', (a) => { let r = 1; for (let i = 0; i < (a[1] === undefined ? a[0] : a[1]); i++) r *= a[0] - i; return r; }),
  prod: fn('prod', (a) => run0(toList(a[0])).reduce((x, y) => x * y, 1)), isclose: fn('isclose', (a, k) => { const rt = kwGet(k, 'rel_tol', 1e-9), at = kwGet(k, 'abs_tol', 0); return Math.abs(a[0] - a[1]) <= Math.max(rt * Math.max(Math.abs(a[0]), Math.abs(a[1])), at); })
};
const RANDOM = {
  random: fn('random', () => rnd()), seed: fn('seed', (a) => { let s = 0; const t = String(a[0]); for (let i = 0; i < t.length; i++) s = (Math.imul(s, 31) + t.charCodeAt(i)) >>> 0; seedState = s; return null; }),
  randint: fn('randint', (a) => { const lo = intArg(a[0]), hi = intArg(a[1]); if (hi < lo) throw err('ValueError', 'empty range for randint()'); return lo + Math.floor(rnd() * (hi - lo + 1)); }),
  randrange: fn('randrange', (a) => { const r = a.length === 1 ? new Range(0, a[0], 1) : new Range(a[0], a[1], a[2] || 1); if (r.len <= 0) throw err('ValueError', 'empty range for randrange()'); return r.a + Math.floor(rnd() * r.len) * r.s; }),
  uniform: fn('uniform', (a) => a[0] + rnd() * (a[1] - a[0])), gauss: fn('gauss', (a) => { const u = 1 - rnd(), v = rnd(); return (a[0] || 0) + (a[1] === undefined ? 1 : a[1]) * Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v); }),
  choice: fn('choice', function* (a) { const l = yield* toList(a[0]); if (!l.length) throw err('IndexError', 'Cannot choose from an empty sequence'); return l[Math.floor(rnd() * l.length)]; }, true),
  choices: fn('choices', function* (a, k) { const l = yield* toList(a[0]), n = kwGet(k, 'k', 1), o = []; for (let i = 0; i < n; i++) o.push(l[Math.floor(rnd() * l.length)]); return o; }, true),
  shuffle: fn('shuffle', (a) => { const l = a[0]; for (let i = l.length - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [l[i], l[j]] = [l[j], l[i]]; } return null; }),
  sample: fn('sample', function* (a) { const l = (yield* toList(a[0])).slice(), n = a[1]; if (n > l.length) throw err('ValueError', 'Sample larger than population or is negative'); for (let i = l.length - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [l[i], l[j]] = [l[j], l[i]]; } return l.slice(0, n); }, true)
};
const T0 = Date.now();
const TIME = {
  time: fn('time', () => Date.now() / 1000), monotonic: fn('monotonic', () => (Date.now() - T0) / 1000), perf_counter: fn('perf_counter', () => (typeof performance !== 'undefined' ? performance.now() : Date.now() - T0) / 1000),
  sleep: fn('sleep', (a) => { const ms = Math.max(0, +a[0]) * 1000; return new Promise((ok) => setTimeout(() => ok(null), ms)); }),
  ctime: fn('ctime', () => new Date().toString())
};
BI.sleep = TIME.sleep;
function walkJson(v) { return fromJs(v); }
const JSONM = {
  loads: fn('loads', (a) => { try { return walkJson(JSON.parse(strArg(a[0], 'the JSON text'))); } catch (e) { if (e instanceof Raise) throw e; throw err('ValueError', 'Invalid JSON: ' + e.message); } }),
  dumps: fn('dumps', (a, k) => { const ind = kwGet(k, 'indent', null); const sk = truthy(kwGet(k, 'sort_keys', false)); let o = toJs(a[0]); if (sk) { const sort = (x) => (Array.isArray(x) ? x.map(sort) : x && typeof x === 'object' ? Object.keys(x).sort().reduce((r, y) => { r[y] = sort(x[y]); return r; }, {}) : x); o = sort(o); } const dump = (x, lvl) => { if (x === null) return 'null'; if (typeof x === 'string') return JSON.stringify(x); if (typeof x === 'number') return isFinite(x) ? String(x) : (isNaN(x) ? 'NaN' : x > 0 ? 'Infinity' : '-Infinity'); if (typeof x === 'boolean') return x ? 'true' : 'false'; const pad = ind === null ? '' : '\n' + ' '.repeat(ind * (lvl + 1)), end = ind === null ? '' : '\n' + ' '.repeat(ind * lvl), sep = ind === null ? ', ' : ',' + pad; if (Array.isArray(x)) return x.length ? '[' + pad + x.map((y) => dump(y, lvl + 1)).join(sep) + end + ']' : '[]'; const ks = Object.keys(x); return ks.length ? '{' + pad + ks.map((k) => JSON.stringify(k) + ': ' + dump(x[k], lvl + 1)).join(sep) + end + '}' : '{}'; }; return dump(o, 0); })
};
function reFlags(f) { return ((f & 2) ? 'i' : '') + ((f & 8) ? 'm' : '') + ((f & 16) ? 's' : ''); }
const reSrc = (s) => s.replace(/\(\?P<(\w+)>/g, '(?<$1>').replace(/\(\?P=(\w+)\)/g, '\\k<$1>').replace(/\\Z/g, '$').replace(/\\A/g, '^');
function matchObj(m, str) {
  if (!m) return null;
  return host({ type: 'Match', repr: () => '<re.Match object; span=(' + m.index + ', ' + (m.index + m[0].length) + '), match=' + strRepr(m[0]) + '>',
    item: (i) => { const v = typeof i === 'number' ? m[i] : m.groups && m.groups[i]; return v === undefined ? (typeof i === 'number' && i >= m.length ? undefined : null) : v; },
    get: (n) => {
      const grp = (i) => { const v = typeof i === 'string' ? (m.groups ? m.groups[i] : undefined) : m[i]; return v === undefined ? null : v; };
      if (n === 'group') return fn('group', (a) => (a.length <= 1 ? grp(a.length ? a[0] : 0) : mkT(a.map(grp))));
      if (n === 'groups') return fn('groups', () => mkT(m.slice(1).map((x) => (x === undefined ? null : x)))); if (n === 'groupdict') return fn('groupdict', () => { const d = new Dict(); if (m.groups) Object.keys(m.groups).forEach((k) => d.set(k, m.groups[k] === undefined ? null : m.groups[k])); return d; });
      if (n === 'start') return fn('start', () => m.index); if (n === 'end') return fn('end', () => m.index + m[0].length); if (n === 'span') return fn('span', () => mkT([m.index, m.index + m[0].length])); if (n === 'string') return str;
      return undefined;
    } });
}
function mkRe(pat, flags) {
  let rx; try { rx = new RegExp(reSrc(pat), reFlags(flags || 0) + 'g'); } catch (e) { throw err('ValueError', 'bad regular expression: ' + e.message); }
  const one = (s, anch) => { const r = new RegExp(anch === 'full' ? '^(?:' + rx.source + ')$' : anch === 'start' ? '^(?:' + rx.source + ')' : rx.source, rx.flags.replace('g', '')); return matchObj(r.exec(s), s); };
  const sub = function* (a, k) { const rep0 = a[0], s = a[1]; const cnt = a[2] !== undefined ? a[2] : kwGet(k, 'count', 0); let n = 0; const parts = []; let last = 0; rx.lastIndex = 0; let m;
    while ((m = rx.exec(s)) && (!cnt || n < cnt)) { parts.push(s.slice(last, m.index)); if (typeof rep0 === 'string') parts.push(rep0.replace(/\\(\d+)|\\g<(\w+)>/g, (_, d, nm) => (d ? m[+d] : m.groups[nm]) || '').replace(/\\n/g, '\n')); else parts.push(yield* callv(rep0, [matchObj(m, s)])); last = m.index + m[0].length; n++; if (m[0] === '') rx.lastIndex++; }
    parts.push(s.slice(last)); return parts.join(''); };
  return host({ type: 'Pattern', get: (n) => ({
    search: fn('search', (a) => one(a[0])), match: fn('match', (a) => one(a[0], 'start')), fullmatch: fn('fullmatch', (a) => one(a[0], 'full')),
    findall: fn('findall', (a) => { const o = []; let m; rx.lastIndex = 0; while ((m = rx.exec(a[0]))) { o.push(m.length === 1 ? m[0] : m.length === 2 ? (m[1] === undefined ? '' : m[1]) : mkT(m.slice(1).map((x) => (x === undefined ? '' : x)))); if (m[0] === '') rx.lastIndex++; } return o; }),
    sub: fn('sub', sub, true), split: fn('split', (a) => a[0].split(new RegExp(rx.source, rx.flags.replace('g', ''))).map((x) => (x === undefined ? null : x))), pattern: pat
  })[n] });
}
const reCall = (m) => fn(m, (a, k) => mkRe(a[0], a[2] !== undefined ? a[2] : kwGet(k, 'flags', 0)).$get(m).fn(a.slice(1)));
const REM = { IGNORECASE: 2, I: 2, MULTILINE: 8, M: 8, DOTALL: 16, S: 16, compile: fn('compile', (a, k) => mkRe(a[0], a[1] !== undefined ? a[1] : kwGet(k, 'flags', 0))), search: reCall('search'), match: reCall('match'), fullmatch: reCall('fullmatch'), findall: reCall('findall'), split: reCall('split'),
  sub: fn('sub', function* (a, k) { const p = mkRe(a[0], a[3] !== undefined ? a[3] : kwGet(k, 'flags', 0)); return yield* p.$get('sub').fn(a.slice(1, 3).concat(a[3] !== undefined && typeof a[3] === 'number' && false ? [] : []), k); }, true), escape: fn('escape', (a) => a[0].replace(/[.*+?^${}()|[\]\\]/g, '\\$&')) };
const STRM = { ascii_lowercase: 'abcdefghijklmnopqrstuvwxyz', ascii_uppercase: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', ascii_letters: 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ', digits: '0123456789', hexdigits: '0123456789abcdefABCDEF', punctuation: '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~', whitespace: ' \t\n\r\x0b\x0c', printable: '' };
const DAYS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'], MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const p2 = (n) => String(n).padStart(2, '0');
function dtObj(d, dateOnly) {
  const strf = (f) => f.replace(/%([YymdHMSIpAaBbjfwZ%])/g, (_, c) => ({ Y: d.getFullYear(), y: p2(d.getFullYear() % 100), m: p2(d.getMonth() + 1), d: p2(d.getDate()), H: p2(d.getHours()), M: p2(d.getMinutes()), S: p2(d.getSeconds()), I: p2(d.getHours() % 12 || 12), p: d.getHours() < 12 ? 'AM' : 'PM', A: DAYS[d.getDay()], a: DAYS[d.getDay()].slice(0, 3), B: MONTHS[d.getMonth()], b: MONTHS[d.getMonth()].slice(0, 3), j: String(Math.floor((d - new Date(d.getFullYear(), 0, 0)) / 864e5)).padStart(3, '0'), f: '000000', w: d.getDay(), Z: '', '%': '%' })[c]);
  const iso = () => d.getFullYear() + '-' + p2(d.getMonth() + 1) + '-' + p2(d.getDate()) + (dateOnly ? '' : 'T' + p2(d.getHours()) + ':' + p2(d.getMinutes()) + ':' + p2(d.getSeconds()));
  return host({ type: dateOnly ? 'date' : 'datetime', repr: () => (dateOnly ? 'date(' : 'datetime(') + iso() + ')', get: (n) => ({ year: d.getFullYear(), month: d.getMonth() + 1, day: d.getDate(), hour: d.getHours(), minute: d.getMinutes(), second: d.getSeconds(), strftime: fn('strftime', (a) => strf(a[0])), isoformat: fn('isoformat', () => iso()), weekday: fn('weekday', () => (d.getDay() + 6) % 7), timestamp: fn('timestamp', () => d.getTime() / 1000) })[n] });
}
const DATETIME = { datetime: host({ type: 'type', get: (n) => ({ now: fn('now', () => dtObj(new Date())), today: fn('today', () => dtObj(new Date())), fromtimestamp: fn('fromtimestamp', (a) => dtObj(new Date(a[0] * 1000))) })[n] }), date: host({ type: 'type', get: (n) => ({ today: fn('today', () => dtObj(new Date(), true)) })[n] }) };
const COLL = { defaultdict: fn('defaultdict', function* (a) { const d = new Dict(); d.dflt = a[0] || null; if (a[1]) for (const e of yield* toList(a[1])) d.set(e[0], e[1]); return d; }, true) };
// ---------- Interp: what the app talks to ----------
const ABORT = { rpAbort: true };
class Interp {
  constructor(opts) {
    IP = this; this.opts = opts || {}; this.units = this.opts.units || {}; this.loaded = {}; this.G = new Scope(null, 'module'); this.G.fr = { fn: '<module>', file: 'main', line: 0 }; this.stopped = false; this.running = 0; this.dbg = dbg;
    const mk = (name, attrs) => new Module(name, attrs); const mods = { math: mk('math', MATH), random: mk('random', RANDOM), time: mk('time', TIME), json: mk('json', JSONM), re: mk('re', REM), string: mk('string', STRM), datetime: mk('datetime', DATETIME), collections: mk('collections', COLL) };
    this.mods = Object.assign(mods, this.opts.modules || {});
  }
  getModule(name) { const m = this.mods[name]; if (m) return m; throw err('ModuleNotFoundError', "No module named '" + name + "'"); }
  // the other code units of a project are modules: import helpers, from helpers import double
  *importMod(name) {
    const m = this.mods[name]; if (m) return m; if (this.loaded[name]) return this.loaded[name];
    if (this.units[name] !== undefined) {
      const ast = this.parse(this.units[name], name), sc = new Scope(null, 'module'); sc.file = name; sc.fr = { fn: '<module>', file: name, line: 0 };
      const mod = new Module(name, sc.v); this.loaded[name] = mod;
      try { yield* execBlock(ast.body, sc); } catch (e) { delete this.loaded[name]; if (e instanceof Raise) (e.exc.tb || (e.exc.tb = [])).push({ fn: '<module>', file: name, line: sc.fr.line }); throw e; }
      return mod;
    }
    throw err('ModuleNotFoundError', "No module named '" + name + "'");
  }
  eachGlobal(f) { const seen = (o) => Object.keys(o).forEach((k) => { if (o[k] !== undefined) f(k, o[k]); }); seen(this.G.v); Object.keys(this.loaded).forEach((n) => seen(this.loaded[n].attrs)); }
  // for blocks: run an expression or call a function right now (it cannot wait for sleep, input or fetch)
  evalSync(src, fnName, args) {
    const self = this, ast = fnName ? null : parseProgram(src, true), task = { stack: [], label: 'block' };
    const g = (function* () { if (fnName) return yield* callv(lookup(self.G, fnName), args || []); return yield* ev(ast, self.G); })();
    const prev = cur; cur = task;
    try { let r = g.next(); while (!r.done) { if (r.value && typeof r.value.then === 'function') throw err('RuntimeError', 'a block cannot wait here (sleep, input or fetch): use a "run code" block or an event handler'); r = g.next(); } return r.value; }
    finally { cur = prev; }
  }
  parse(src, file) { try { return parseProgram(src); } catch (e) { if (e && e.rpSyntax) e.file = file || 'main'; throw e; } }
  check(src) { try { parseProgram(src); return null; } catch (e) { if (e && e.rpSyntax) return { message: e.message, line: e.line, col: e.col }; throw e; } }
  spawn(mk, label) {
    const task = { stack: [], label: label }, gen = mk(), self = this; this.running++;
    return new Promise((resolve, reject) => {
      let sliceStart = Date.now();
      const done = (f, v) => { self.running--; f(v); };
      const step = (mode, val) => {
        for (;;) {
          if (self.stopped) return done(reject, ABORT);
          const prev = cur; cur = task; let r;
          try { r = mode === 'throw' ? gen.throw(val) : gen.next(val); } catch (e) { cur = prev; return done(reject, e); }
          cur = prev;
          if (r.done) return done(resolve, r.value);
          const y = r.value;
          if (y === TICK) { if (Date.now() - sliceStart > 8) { setTimeout(() => { sliceStart = Date.now(); step('next'); }, 0); return; } mode = 'next'; val = undefined; continue; }
          if (y && typeof y.then === 'function') { y.then((v) => { sliceStart = Date.now(); step('next', v); }, (e) => step('throw', e instanceof Raise ? e : err(e && e.name === 'AbortError' ? 'TimeoutError' : 'OSError', String(e && e.message || e)))); return; }
          mode = 'next'; val = y;
        }
      };
      step('next');
    });
  }
  runUnit(src, file) {
    const ast = this.parse(src, file), G = this.G, fr = { fn: '<module>', file: file, line: 0 };
    return this.spawn(function* () { G.file = file; G.fr = fr; try { yield* execBlock(ast.body, G); } catch (e) { if (e instanceof Raise) { (e.exc.tb || (e.exc.tb = [])).push({ fn: '<module>', file: file, line: fr.line }); } throw e; } }, file);
  }
  callFunction(f, args) { return this.spawn(function* () { return yield* callv(f, args || []); }, 'call'); }
  fire(f, args) { return this.callFunction(f, args).catch((e) => this.report(e)); }
  report(e) { if (this.stopped || (e && e.rpAbort)) return; const info = this.formatError(e); if (info && this.opts.error) this.opts.error(info); }
  getGlobal(name) { const v = this.G.v[name]; return v === undefined ? undefined : v; }
  setGlobal(name, v) { this.G.v[name] = v; }
  evalLine(src, scope) {
    let ast, isExpr = true; try { ast = parseProgram(src, true); } catch (e1) { try { ast = parseProgram(src); isExpr = false; } catch (e2) { throw e2; } }
    const sc = scope || this.G;
    return this.spawn(function* () { if (isExpr) { const v = yield* ev(ast, sc); return v === null ? { text: null } : { text: yield* rep(v) }; } yield* execBlock(ast.body, sc); return { text: null }; }, 'console');
  }
  scopeVars(scope) {
    const out = []; const seen = new Set();
    for (let s = scope || this.G; s; s = s.parent) { const isG = !s.parent; Object.keys(s.v).forEach((k) => { if (seen.has(k) || k.startsWith('__')) return; const v = s.v[k]; if (v instanceof PyFunc || v instanceof PyClass || v instanceof BFn || v instanceof Module || isHost(v)) return; seen.add(k); let t; try { t = reprSync(v); } catch (e) { t = '?'; } out.push({ name: k, value: t.length > 200 ? t.slice(0, 200) + '...' : t, type: typeName(v), scope: isG ? 'global' : 'local' }); }); }
    return out;
  }
  formatError(e) {
    if (e && e.rpSyntax) { const file = e.file || 'main'; return { type: 'SyntaxError', message: e.message, file: file, line: e.line, col: e.col, tb: [], text: '  File "' + file + '", line ' + e.line + '\nSyntaxError: ' + e.message }; }
    const r = toRaise(e); if (!r) return null; const ex = r.exc, tb = (ex.tb || []).slice(), msg = excText(ex), type = ex.cls.name;
    const lines = ['Traceback (most recent call last):'].concat(tb.slice().reverse().map((f) => '  File "' + f.file + '", line ' + f.line + ', in ' + f.fn));
    return { type: type, message: msg, file: tb.length ? tb[0].file : null, line: tb.length ? tb[0].line : null, tb: tb, text: (tb.length ? lines.join('\n') + '\n' : '') + type + (msg ? ': ' + msg : '') };
  }
  stop() { this.stopped = true; if (dbg.paused) dbg.paused.resume('run'); dbg.paused = null; }
  setBreakpoints(list) { dbg.bps = new Set(list); dbg.on = dbg.bps.size > 0 || dbg.mode !== 'run'; }
  debug(on) { dbg.on = !!on; }
}
// ---------- the linter: names that are used but never made (typos) ----------
function lintNames(ast, known) {
  const defined = new Set(Object.keys(BI)), used = [];
  const target = (t) => { if (!t) return; if (t.k === 'name') defined.add(t.v); else if (t.k === 'tuple' || t.k === 'list') t.els.forEach(target); else if (t.k === 'star') target(t.v); };
  (function walk(n) {
    if (!n || typeof n !== 'object') return;
    if (Array.isArray(n)) { n.forEach(walk); return; }
    switch (n.k) {
      case 'name': used.push(n); return;
      case 'assign': n.targets.forEach(target); break; case 'for': target(n.target); break; case 'with': n.items.forEach((i) => target(i.as)); break;
      case 'def': defined.add(n.name); n.params.forEach((p) => defined.add(p.name)); break; case 'class': defined.add(n.name); break;
      case 'lambda': n.params.forEach((p) => defined.add(p.name)); break; case 'walrus': defined.add(n.name); break;
      case 'comp': n.fors.forEach((f) => target(f.target)); break;
      case 'try': n.handlers.forEach((h) => { if (h.name) defined.add(h.name); }); break;
      case 'import': n.items.forEach((i) => defined.add(i.as || i.name.split('.')[0])); break; case 'from': n.names.forEach((i) => defined.add(i.as || i.name)); break;
      case 'global': case 'nonlocal': n.names.forEach((x) => defined.add(x)); break; case 'aug': break;
    }
    for (const k in n) if (k !== 'line' && n[k] && typeof n[k] === 'object') walk(n[k]);
  })(ast);
  (known || []).forEach((k) => defined.add(k));
  const out = [], seen = new Set(); used.forEach((u) => { if (!defined.has(u.v) && !seen.has(u.v + u.line)) { seen.add(u.v + u.line); out.push({ line: u.line, name: u.v, message: "Name '" + u.v + "' is not defined" }); } }); return out;
}
return { Interp: Interp, parse: parseProgram, lex: lex, KW: Array.from(KW), builtins: () => Object.keys(BI), host: host, fn: fn, toJs: toJs, fromJs: fromJs, mkDict: mkDict, mkTuple: mkT, Dict: Dict, Raise: Raise, err: err, lint: lintNames, Module: Module, PyFunc: PyFunc, PyInst: PyInst, PyClass: PyClass, BFn: BFn, Bound: Bound, rep: (v) => reprSync(v), str: (v) => strSync(v), typeName: typeName, truthy: truthy, kwGet: kwGet, toListSync: (v) => run0(toList(v)), methodNames: { str: Object.keys(STR), list: Object.keys(LIST), dict: Object.keys(DICT), set: Object.keys(SETM) } };

}
if (typeof window !== 'undefined') window.OmiRipple = OmiRipple;
if (typeof module !== 'undefined') module.exports = OmiRipple;

/* Omicron App Builder: the app kit. OmiKit(E) gives the runtime the big pieces real apps are made of: a Document editor (Keydown pages), a Ribbon, pop-up Menus, Tabs, an Outline,
   windows and questions, a documents library, files, printing and live text. It is self-contained (only E and the browser), because exported apps carry exactly this function.
   One idea ties it together: COMMANDS. A ribbon button, a menu line, a shortcut and a block all run the same short text, like "bold", "align:center" or "export:docx". */
function OmiKit(E) {
  'use strict';
  const { mk, txt, num, bool, state, els, NODES, P, opt, emit, emitSignal, setProp, root, vSvg, hook, idByName, paint, relive, live } = E;
  const RADII = 'https://radii-office.com/', design = !!opt.design;
  const DOCS = {}, RIBS = {}, TABS = {}, OUTS = {}, MENUS = {};
  const el = (tag, cls, text) => { const e = mk(tag, cls); if (text != null) e.textContent = text; return e; };
  const btn = (cls, text, run, tip) => { const b = el('button', cls, text); b.type = 'button'; if (tip) b.title = tip; b.addEventListener('mousedown', (e) => e.preventDefault()); if (run) b.addEventListener('click', run); return b; };
  const ico = (name, s) => { const i = mk('span', 'rt-ki'); i.innerHTML = name ? vSvg(name, s || 18, 1.8) : ''; return i; };
  const un = (s) => String(s || '').replace(/\\n/g, '\n').replace(/\\p/g, '|');
  const LS = { get: (k, d) => { try { const s = localStorage.getItem('omiapp:' + (P.name || 'app') + ':' + k); return s == null ? d : JSON.parse(s); } catch (e) { return d; } }, set: (k, v) => { try { if (v == null) localStorage.removeItem('omiapp:' + (P.name || 'app') + ':' + k); else localStorage.setItem('omiapp:' + (P.name || 'app') + ':' + k, JSON.stringify(v)); } catch (e) { /* full or blocked */ } } };
  const MAC = /Mac|iPhone|iPad/.test(navigator.platform || '');

  // ---------- themes: colors every kit piece shares. Frames and labels can use them too: var(--kbg), var(--kpanel), var(--kfg), var(--kdim), var(--kac), var(--kline), var(--kdeep) ----------
  const THEMES = { carbon: ['#151618', '#1e2023', '#e6e7e9', '#9a9da3', '#22d3ee', '#2b2d30', '#0e0f11', '#0a0b0c'], twilight: ['#1a1d2e', '#242840', '#e8eaf6', '#9aa3c7', '#8ab2ff', '#30365a', '#12141f', '#0d0f18'], graphite: ['#26282c', '#32353a', '#eceef1', '#a7acb5', '#f59e0b', '#3d4147', '#1c1e21', '#17181b'], forest: ['#14201b', '#1d2d26', '#e3f2ea', '#8fae9f', '#34d399', '#274036', '#0d1612', '#0a110e'],
    paper: ['#ffffff', '#f1f5f9', '#0f172a', '#64748b', '#0891b2', '#e2e8f0', '#eef2f6', '#f8fafc'], poolside: ['#f4fdff', '#dff7fd', '#0b2a44', '#5b8296', '#06b6d4', '#b6e6f2', '#dff5fb', '#ecfbff'], dawn: ['#fff8f3', '#fdebdf', '#3b1f14', '#9a7565', '#f97316', '#f3d5c3', '#fbeee5', '#fff4ec'] };
  if (P.font) { root.classList.add('rt-kf'); root.style.fontFamily = '"' + String(P.font).replace(/["\\;]/g, '') + '", system-ui, sans-serif'; setTimeout(() => needFont(P.font), 0); }
  function theme(name, keep) { const t = THEMES[name] || THEMES.carbon; ['--kbg', '--kpanel', '--kfg', '--kdim', '--kac', '--kline', '--kdeep', '--kfoot'].forEach((k, i) => root.style.setProperty(k, t[i])); K.theme = THEMES[name] ? name : 'carbon'; if (keep !== false && !design) LS.set('theme', K.theme); }

  // ---------- windows, questions and little messages ----------
  function toast(m) { let t = root.querySelector(':scope > .rt-toast'); if (!t) { t = mk('div', 'rt-toast'); t.setAttribute('role', 'status'); root.appendChild(t); } t.textContent = txt(m); t.classList.add('on'); clearTimeout(t.__t); t.__t = setTimeout(() => t.classList.remove('on'), 2600); }
  const wins = [];
  function win(title, body, o) {
    o = o || {}; const back = document.activeElement, w = mk('div', 'rt-win' + (o.cls ? ' ' + o.cls : '')), b = mk('div', 'rt-win-box'); w.setAttribute('role', 'dialog'); w.setAttribute('aria-modal', 'true'); w.setAttribute('aria-label', title);
    const head = mk('div', 'rt-win-h'), x = btn('rt-kb', '', () => close(), 'Close'); x.appendChild(ico('x', 16)); head.append(el('b', '', title), x); const main = mk('div', 'rt-win-b'), foot = mk('div', 'rt-win-f');
    if (body) main.appendChild(body); b.append(head, main); if (o.buttons) { o.buttons.forEach((q) => foot.appendChild(btn('rt-kbtn' + (q.main ? ' main' : ''), q.label, () => { if (!q.run || q.run() !== false) close(); }))); b.appendChild(foot); }
    w.appendChild(b); w.addEventListener('mousedown', (e) => { if (e.target === w) close(); });
    const api = { el: w, body: main, close: close }; function close() { if (!w.parentNode) return; w.remove(); const i = wins.indexOf(api); if (i >= 0) wins.splice(i, 1); if (o.onClose) o.onClose(); try { if (back && back.focus) back.focus({ preventScroll: true }); } catch (e) { /* gone */ } }
    wins.push(api); root.appendChild(w); setTimeout(() => { const f = w.querySelector('input:not([type=color]), textarea, select') || b.querySelector('.main') || x; if (f) f.focus(); }, 0); return api;
  }
  // a small form: fields are [key, label, kind, default, choices]. Gives the answers, or null when it was closed
  function form(title, fields, ok) {
    return new Promise((done) => {
      const f = mk('form', 'rt-form'), ins = {}; let sent = false;
      fields.forEach(([k, label, kind, def, ch]) => {
        if (kind === 'note') { f.appendChild(el('p', 'rt-knote', label)); return; }
        const l = mk('label', kind === 'check' ? 'chk' : ''); let i; if (kind === 'area') { i = mk('textarea'); i.rows = 5; } else if (kind === 'select') { i = mk('select'); ch.forEach((c) => { const op = el('option', '', Array.isArray(c) ? c[1] : c); op.value = Array.isArray(c) ? c[0] : c; i.appendChild(op); }); } else { i = mk('input'); i.type = kind === 'check' ? 'checkbox' : kind || 'text'; }
        if (kind === 'check') i.checked = !!def; else if (def != null) i.value = def; ins[k] = i; if (kind === 'check') l.append(i, el('span', '', label)); else l.append(el('span', '', label), i); f.appendChild(l);
      });
      const val = () => { const o = {}; Object.keys(ins).forEach((k) => { o[k] = ins[k].type === 'checkbox' ? ins[k].checked : ins[k].value; }); return o; };
      const w = win(title, f, { buttons: [{ label: 'Cancel' }, { label: ok || 'OK', main: true, run: () => { sent = true; done(val()); } }], onClose: () => { if (!sent) done(null); } });
      f.addEventListener('submit', (e) => { e.preventDefault(); sent = true; done(val()); w.close(); });
    });
  }
  const ask = (q, def) => form(txt(q), [['v', '', 'text', def || '']]).then((r) => (r ? r.v : ''));
  const confirmBox = (q) => form('Are you sure?', [['n', txt(q), 'note']], 'Yes').then((r) => !!r);

  // ---------- files ----------
  function pick(accept, how) { return new Promise((done) => { const i = mk('input'); i.type = 'file'; if (accept) i.accept = accept; i.style.display = 'none'; document.body.appendChild(i); const end = (v) => { i.remove(); done(v); }; i.addEventListener('cancel', () => end(null)); i.addEventListener('change', () => { const f = i.files[0]; if (!f) return end(null); const r = new FileReader(); r.onload = () => end({ name: f.name, type: f.type, size: f.size, text: r.result }); r.onerror = () => end(null); if (how === 'url') r.readAsDataURL(f); else r.readAsText(f); }); i.click(); }); }
  function save(name, data, type) { const a = mk('a'); a.href = URL.createObjectURL(data instanceof Blob ? data : new Blob([data], { type: type || 'text/plain;charset=utf-8' })); a.download = txt(name) || 'file.txt'; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); }
  function copyText(s) { const old = () => { const t = mk('textarea'); t.value = s; t.style.cssText = 'position:fixed;left:-999px'; document.body.appendChild(t); t.select(); try { document.execCommand('copy'); } catch (e) { /* no */ } t.remove(); }; try { return navigator.clipboard.writeText(s).catch(old); } catch (e) { old(); return Promise.resolve(); } }

  // ---------- the documents library (kept in this browser, one list per app) ----------
  const mem = {}; let dbp = null; const APPK = (P.name || 'app') + '/';
  const db = () => dbp || (dbp = new Promise((ok) => { try { const r = indexedDB.open('omi-docs', 1); r.onupgradeneeded = () => r.result.createObjectStore('docs'); r.onsuccess = () => ok(r.result); r.onerror = () => ok(null); } catch (e) { ok(null); } }));
  const tx = (kind, fn) => db().then((d) => (d ? new Promise((ok, no) => { const t = d.transaction('docs', kind), q = fn(t.objectStore('docs')); t.oncomplete = () => ok(q && q.result); t.onerror = () => no(t.error); }) : null));
  const LIB = {
    list: () => tx('readonly', (s) => s.getAll(IDBKeyRange.bound(APPK, APPK + '\uffff'))).then((r) => (r || Object.values(mem)).slice().sort((a, b) => b.at - a.at)),
    get: (id) => tx('readonly', (s) => s.get(APPK + id)).then((r) => r || mem[id] || null),
    put: (d) => { mem[d.id] = d; return tx('readwrite', (s) => s.put(d, APPK + d.id)); },
    del: (id) => { delete mem[id]; return tx('readwrite', (s) => s.delete(APPK + id)); }
  };
  const newId = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
  const when = (t) => { const d = new Date(t), n = new Date(); return (d.toDateString() === n.toDateString() ? 'today' : d.toLocaleDateString()) + ' ' + d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' }); };

  // ---------- lists of commands written as text (menus and ribbons) ----------
  /* A menu line:  icon | Label | command | shortcut     (or  Label | command,  or just  Label).   ---  is a line,  # Words  is a heading,  two more spaces in front = inside the line above */
  function parseMenu(s) {
    const top = { kids: [] }, st = [[-1, top]];
    String(s || '').split('\n').forEach((ln) => {
      if (!ln.trim()) return; const ind = /^ */.exec(ln)[0].length, t = ln.trim(); while (st.length > 1 && ind <= st[st.length - 1][0]) st.pop(); const into = st[st.length - 1][1].kids;
      if (/^-{3,}$/.test(t)) { into.push({ sep: true }); return; } if (/^# /.test(t)) { into.push({ head: t.slice(2) }); return; }
      const f = t.split('|').map((x) => x.trim()), it = f.length >= 3 ? { icon: f[0], label: f[1], cmd: un(f[2]), key: f[3] || '' } : f.length === 2 ? { icon: '', label: f[0], cmd: un(f[1]), key: '' } : { icon: '', label: t, cmd: t, key: '' };
      it.kids = []; into.push(it); st.push([ind, it]);
    });
    return top.kids;
  }
  /* A ribbon:  # Tab   ## Group   then  ! big button   - small button   . icon only   ? list to pick from   n number   ~ color   x tick box   / next row.   Lines with more space in front are that button's menu. */
  function parseRibbon(s) {
    const tabs = []; let tab = null, grp = null, it = null, menu = [];
    const flush = () => { if (it && menu.length) it.menu = parseMenu(menu.join('\n')); menu = []; };
    String(s || '').split('\n').forEach((ln) => {
      if (!ln.trim()) return; if (/^\s{2,}\S/.test(ln)) { menu.push(ln.slice(2)); return; } flush(); const t = ln.trim(); let m;
      if ((m = /^## (.*)/.exec(t))) { if (!tab) tabs.push(tab = { name: 'Home', groups: [] }); tab.groups.push(grp = { name: m[1], items: [] }); it = null; return; } if ((m = /^# (.*)/.exec(t))) { tabs.push(tab = { name: m[1], groups: [] }); grp = it = null; return; }
      if (!tab) tabs.push(tab = { name: 'Home', groups: [] }); if (!grp) tab.groups.push(grp = { name: '', items: [] });
      if (t === '/') { grp.items.push({ k: '/' }); it = null; return; }
      const k = '!-.?~xn'.indexOf(t[0]) >= 0 && /\s/.test(t[1] || '') ? t[0] : '-', f = (k === t[0] && /\s/.test(t[1] || '') ? t.slice(1) : t).split('|').map((x) => x.trim());
      if (k === '?') it = { k: k, label: f[0], cmd: f[1] || '', list: (f[2] || '').split(',').map((q) => { const e = q.indexOf('='); return e < 0 ? [q.trim(), q.trim()] : [q.slice(0, e).trim(), q.slice(e + 1).trim()]; }), width: num(f[3]) || 110 };
      else if (k === 'x' || k === 'n') it = { k: k, label: f[0], cmd: f[1] || '' };
      else it = f.length >= 3 ? { k: k, icon: f[0], label: f[1], cmd: un(f[2]), tip: f[3] || f[1] } : { k: k, icon: '', label: f[0], cmd: un(f[1] == null ? f[0] : f[1]), tip: f[2] || f[0] };
      grp.items.push(it);
    });
    flush(); return tabs;
  }
  let openPop = null;
  const closePop = () => { if (openPop) { openPop.remove(); openPop = null; } };
  function popup(items, at, run, sub) {
    if (!sub) closePop(); const m = mk('div', 'rt-pop'); m.setAttribute('role', 'menu');
    items.forEach((it) => {
      if (it.sep) { m.appendChild(mk('hr')); return; } if (it.head) { m.appendChild(el('h4', '', it.head)); return; } if (it.node) { m.appendChild(it.node); return; }
      const on = it.cmd && isOn(it.cmd), b = btn('rt-pi' + (on ? ' on' : ''), '', null); b.setAttribute('role', 'menuitem'); b.append(ico(it.icon || (on ? 'check' : ''), 16), el('span', 'l', live(it.label))); if (it.sample) { b.lastChild.textContent = ''; b.lastChild.appendChild(it.sample); } if (it.key) b.appendChild(el('kbd', '', keyName(it.key)));
      if (it.kids && it.kids.length) { b.appendChild(ico('play', 9)); let sm = null; const open = () => { m.querySelectorAll('.rt-pop').forEach((q) => q.remove()); const r = b.getBoundingClientRect(); sm = popup(it.kids, { x: r.right - 4, y: r.top - 6, left: r.left + 4 }, run, m); }; b.addEventListener('pointerenter', open); b.addEventListener('click', (e) => { e.stopPropagation(); open(); }); }
      else { b.addEventListener('pointerenter', () => m.querySelectorAll('.rt-pop').forEach((q) => q.remove())); b.addEventListener('click', (e) => { e.stopPropagation(); closePop(); if (it.run) it.run(); else run(it.cmd, it); }); }
      m.appendChild(b);
    });
    (sub || root).appendChild(m); if (!sub) openPop = m;
    const rr = root.getBoundingClientRect(), z = root.offsetWidth ? rr.width / root.offsetWidth : 1, w = m.offsetWidth, h = m.offsetHeight; let x = at.x, y = at.y;
    if (x + w * z > rr.right - 6) x = at.left != null ? at.left - w * z : rr.right - 6 - w * z; if (y + h * z > rr.bottom - 6) y = Math.max(rr.top + 6, (at.top != null ? at.top - h * z : rr.bottom - 6 - h * z)); m.style.left = Math.max(4, (Math.max(rr.left, x) - rr.left) / z) + 'px'; m.style.top = (y - rr.top) / z + 'px';
    if (sub) m.style.position = 'fixed'; if (sub && z === 1) { m.style.left = x + 'px'; m.style.top = y + 'px'; } return m;
  }
  const keyName = (k) => String(k).split('+').map((q) => (/^(mod|ctrl|cmd)$/i.test(q) ? (MAC ? '\u2318' : 'Ctrl') : /^shift$/i.test(q) ? (MAC ? '\u21e7' : 'Shift') : /^(alt|option)$/i.test(q) ? (MAC ? '\u2325' : 'Alt') : q.length === 1 ? q.toUpperCase() : q)).join(MAC ? '' : '+');
  const keyHit = (e, k) => { const q = String(k).toLowerCase().split('+').map((x) => x.trim()), key = q.pop() || '+', has = (...n) => n.some((x) => q.includes(x)); return (e.key.toLowerCase() === key || (e.code || '').toLowerCase() === 'key' + key || (e.code || '').toLowerCase() === 'digit' + key) && has('mod', 'ctrl', 'cmd') === (e.ctrlKey || e.metaKey) && has('shift') === e.shiftKey && has('alt', 'option') === e.altKey; };

  // ---------- running a command ----------
  const docFor = (id) => { const t = id && state[id] && state[id].target ? idByName(state[id].target) : null; if (t && DOCS[t]) return DOCS[t]; if (id && DOCS[id]) return DOCS[id]; return last && DOCS[last.id] ? last : Object.values(DOCS)[0] || null; };
  let last = null;
  const isOn = (cmd, id) => { const d = docFor(id), i = cmd.indexOf(':'), a = i < 0 ? cmd : cmd.slice(0, i), v = i < 0 ? '' : cmd.slice(i + 1); if (a === 'theme') return K.theme === v; if (a === 'toggle') { const n = idByName(v); return !!n && state[n].visible !== false; } return d ? d.isOn(a, v) : false; };
  async function command(cmd, id, val) {
    cmd = txt(cmd).trim(); if (!cmd) return; const i = cmd.indexOf(':'), a = i < 0 ? cmd : cmd.slice(0, i), v = val !== undefined && val !== '' ? val : i < 0 ? '' : cmd.slice(i + 1);
    if (id && NODES[id] && NODES[id].type !== 'document') { const full = i < 0 && val !== undefined && val !== '' ? cmd + ':' + txt(val) : cmd; setTimeout(() => { if (state[id]) emit(id, 'command', full); }, 0); } emitSignal(cmd, v);
    const n = v ? idByName(txt(v)) : null;
    switch (a) {
      case 'show': case 'open': if (n) { if (NODES[n].type === 'menu') openMenu(n); else { setProp(n, 'visible', true); emit(n, 'opened'); } refresh(); return; } break;
      case 'hide': case 'close': if (n) { setProp(n, 'visible', false); emit(n, 'closed'); refresh(); return; } break;
      case 'toggle': if (n) { setProp(n, 'visible', state[n].visible === false); refresh(); return; } break;
      case 'click': if (n) { emit(n, 'clicked'); return; } break;
      case 'set': { const m = /^([^.=]+)\.(\w+)=([\s\S]*)$/.exec(v), t = m && idByName(m[1].trim()); if (t) setProp(t, m[2], m[3]); return; }
      case 'theme': theme(txt(v)); refresh(); return;
      case 'palette': palette(id); return;
      case 'fullscreen': try { if (document.fullscreenElement) document.exitFullscreen(); else document.documentElement.requestFullscreen(); } catch (e) { /* not allowed */ } return;
      case 'web': if (/^(https?:|mailto:)/i.test(v)) window.open(v, '_blank', 'noopener'); return;
      case 'say': toast(v); return;
    }
    const d = docFor(id); if (d) { try { await d.run(a, v); } catch (e) { if (opt.error) opt.error(e); else console.error(e); } } refresh();
  }
  function palette(id) {
    const box = mk('div', 'rt-pal'), q = mk('input'), list = mk('div', 'rt-pal-l'), all = []; q.placeholder = 'Jump to anything'; box.append(q, list);
    const add = (it, where) => { if (it.sep || it.head || it.k === '/') return; if (it.cmd && !(it.k === '?' || it.k === 'n' || it.k === '~')) all.push({ l: (it.label || it.tip || it.cmd).replace(/\\n/g, ' '), w: where, icon: it.icon, cmd: it.cmd }); (it.menu || it.kids || []).forEach((k) => add(k, where + ' > ' + (it.label || it.tip || ''))); };
    Object.values(RIBS).forEach((r) => r.tabs.forEach((t) => t.groups.forEach((g) => g.items.forEach((it) => add(it, t.name + (g.name ? ' > ' + g.name : '')))))); Object.values(MENUS).forEach((m) => parseMenu(state[m].items).forEach((it) => add(it, NODES[m].name)));
    const w = win('Commands', box, { cls: 'pal' }); let at = 0, hits = [];
    const draw = () => { const s = q.value.trim().toLowerCase(); hits = all.filter((x) => (x.l + ' ' + x.w).toLowerCase().includes(s)).slice(0, 60); at = Math.min(at, Math.max(0, hits.length - 1)); list.textContent = ''; hits.forEach((h, i) => { const b = btn('rt-pi' + (i === at ? ' on' : ''), '', () => { w.close(); command(h.cmd, id); }); b.append(ico(h.icon, 16), el('span', 'l', h.l), el('em', '', h.w)); list.appendChild(b); }); if (!hits.length) list.appendChild(el('p', 'rt-knote', 'Nothing matches that.')); const o = list.children[at]; if (o && o.scrollIntoView) o.scrollIntoView({ block: 'nearest' }); };
    q.addEventListener('input', () => { at = 0; draw(); }); q.addEventListener('keydown', (e) => { if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); at = Math.max(0, Math.min(hits.length - 1, at + (e.key === 'ArrowDown' ? 1 : -1))); draw(); } else if (e.key === 'Enter' && hits[at]) { e.preventDefault(); w.close(); command(hits[at].cmd, id); } }); draw();
  }

  // ---------- the Ribbon ----------
  function paintRibbon(id, p, e) {
    const r = RIBS[id] || (RIBS[id] = { open: null, cur: 0 }); const key = [p.items, p.logo, p.right, p.tray, p.logocmd].join('\u0001'); e.className = 'rt-ribbon' + (p.tray === 'docked' ? ' docked' : ''); if (p.accent) e.style.setProperty('--kac', p.accent); else e.style.removeProperty('--kac');
    if (r.key !== key) {
      r.key = key; r.tabs = parseRibbon(p.items); e.textContent = ''; const bar = mk('div', 'rt-rb-bar'); bar.setAttribute('role', 'tablist');
      if (p.logo) { const L = btn('rt-rb-logo', '', () => command(p.logocmd || 'file', id), 'File'); if (/^(https?:|data:image)/.test(p.logo)) { const im = mk('img'); im.src = p.logo; im.alt = ''; L.appendChild(im); } else { L.classList.add('v'); L.appendChild(ico(p.logo, 18)); } bar.appendChild(L); }
      r.btns = r.tabs.map((t, i) => { const b = btn('rt-rb-tab', t.name, () => { const shut = r.cur === i && r.open && p.tray !== 'docked'; r.cur = i; r.open = !shut; drawTray(id); }); b.setAttribute('role', 'tab'); bar.appendChild(b); return b; });
      bar.appendChild(mk('span', 'sp')); r.title = el('span', 'rt-rb-title'); bar.appendChild(r.title); parseMenu(p.right).forEach((it) => { const b = btn('rt-kb', '', () => { if (it.kids.length) { const q = b.getBoundingClientRect(); popup(it.kids, { x: q.left, y: q.bottom + 4 }, (c) => command(c, id)); } else command(it.cmd, id); }, it.label); b.appendChild(ico(it.icon, 18)); bar.appendChild(b); });
      r.tray = mk('div', 'rt-rb-tray'); r.more = btn('rt-rb-more', '', () => r.tray.scrollBy({ left: r.tray.clientWidth * 0.7, behavior: 'smooth' }), 'More buttons'); r.more.innerHTML = '<svg viewBox="0 0 6 10" width="7" height="11" fill="none" stroke="currentColor" stroke-width="1.7"><path d="m1 1 4 4-4 4"/></svg>'; r.tray.addEventListener('wheel', (ev) => { if (!ev.deltaX && ev.deltaY && r.tray.scrollWidth > r.tray.clientWidth) { ev.preventDefault(); r.tray.scrollLeft += ev.deltaY; } }, { passive: false }); r.fits = () => { r.more.hidden = !r.open || r.tray.scrollLeft + r.tray.clientWidth >= r.tray.scrollWidth - 4; }; r.tray.addEventListener('scroll', r.fits, { passive: true }); if (window.ResizeObserver) { const ro = new ResizeObserver(() => r.fits()); ro.observe(r.tray); } e.append(bar, r.tray, r.more); if (r.open == null) r.open = p.tray === 'docked'; r.cur = Math.min(r.cur, Math.max(0, r.tabs.length - 1)); drawTray(id);
    }
    r.title.textContent = live(txt(p.title)); e.style.position = e.style.position || 'relative';
  }
  function drawTray(id) {
    const r = RIBS[id], t = r.tabs[r.cur]; r.btns.forEach((b, i) => { b.classList.toggle('on', i === r.cur && r.open); b.setAttribute('aria-selected', String(i === r.cur && r.open)); }); r.tray.textContent = ''; r.tray.scrollLeft = 0; r.ctl = []; r.tray.style.display = r.open && t ? '' : 'none'; if (!t) return; setTimeout(r.fits, 0);
    t.groups.forEach((g) => {
      const G = mk('div', 'rt-rb-g'), I = mk('div', 'rt-rb-i'); let rows = null, row = null; const small = (x) => { if (!rows) { rows = mk('div', 'rt-rb-rows'); I.appendChild(rows); row = null; } if (!row) { row = mk('div', 'rt-rb-row'); rows.appendChild(row); } row.appendChild(x); };
      g.items.forEach((it) => {
        if (it.k === '/') { row = null; return; }
        if (it.k === '?') { const s = mk('select'); s.title = it.label; s.setAttribute('aria-label', it.label); s.style.width = it.width + 'px'; it.list.forEach((o) => { const q = el('option', '', o[0]); q.value = o[1]; s.appendChild(q); }); s.addEventListener('change', () => command(it.cmd, id, s.value)); r.ctl.push({ e: s, it: it }); small(s); return; }
        if (it.k === 'n') { const w = mk('span', 'rt-rb-n'), i = mk('input'); i.type = 'number'; i.title = it.label; i.setAttribute('aria-label', it.label); const go = (d) => { const v = Math.max(1, (num(i.value) || 16) + d); i.value = v; command(it.cmd, id, String(v)); }; i.addEventListener('change', () => go(0)); w.append(btn('', '\u2212', () => go(-1)), i, btn('', '+', () => go(1))); r.ctl.push({ e: i, it: it }); small(w); return; }
        if (it.k === 'x') { const l = mk('label', 'rt-rb-x'), i = mk('input'); i.type = 'checkbox'; i.addEventListener('change', () => command(it.cmd, id)); l.append(i, el('span', '', it.label)); r.ctl.push({ e: i, it: it }); small(l); return; }
        if (it.k === '~') { const l = mk('label', 'rt-rb-c'); l.title = it.label; const i = mk('input'); i.type = 'color'; i.value = '#ef4444'; l.style.setProperty('--c', i.value); i.addEventListener('input', () => l.style.setProperty('--c', i.value)); i.addEventListener('change', () => command(it.cmd, id, i.value)); l.append(ico(it.icon || 'baseline', 18), i); small(l); return; }
        const big = it.k === '!', w = mk('span', 'rt-rb-w' + (big ? ' big' : '')), drop = (b) => { const q = b.getBoundingClientRect(); popup(it.menu, { x: w.getBoundingClientRect().left, y: q.bottom + 4, top: q.top }, (c) => command(c, id)); };
        const b = btn('rt-rb-b' + (big ? ' big' : it.k === '.' ? ' ic' : ''), '', () => (it.cmd || !it.menu ? command(it.cmd, id) : drop(b)), it.tip); if (/^(h[1-6]|normal)$/.test(it.icon)) { const s = el('span', 'rt-rb-s ' + it.icon, 'AaBb'); b.appendChild(s); } else if (it.icon) b.appendChild(ico(it.icon, big ? 22 : 17)); if (it.k !== '.' || !it.icon) b.appendChild(el('span', 'l', it.label.replace(/\\n/g, '\n')));
        w.appendChild(b); if (it.menu) { if (it.cmd) { const a = btn('rt-rb-a', '', () => drop(b), it.label + ': more'); a.innerHTML = '<svg viewBox="0 0 10 6" width="8" height="5" fill="none" stroke="currentColor" stroke-width="1.6"><path d="m1 1 4 4 4-4"/></svg>'; w.appendChild(a); } else b.insertAdjacentHTML('beforeend', '<svg class="dn" viewBox="0 0 10 6" width="8" height="5" fill="none" stroke="currentColor" stroke-width="1.6"><path d="m1 1 4 4 4-4"/></svg>'); }
        if (it.cmd) r.ctl.push({ e: b, it: it }); if (big) { rows = null; I.appendChild(w); } else small(w);
      });
      G.append(I, el('span', 'rt-rb-gl', g.name)); r.tray.appendChild(G);
    });
    refreshRibbon(id);
  }
  function refreshRibbon(id) { const r = RIBS[id], d = docFor(id); if (!r || !r.ctl) return; r.ctl.forEach(({ e, it }) => { if (it.k === '?' || it.k === 'n') { const v = d ? d.value(it.cmd) : ''; if (v !== '' && document.activeElement !== e) e.value = it.k === 'n' ? Math.round(num(v)) : v; } else if (it.k === 'x') e.checked = isOn(it.cmd, id); else { const on = isOn(it.cmd, id); e.classList.toggle('on', on); e.setAttribute('aria-pressed', String(on)); } }); }
  let refT = 0; const refresh = () => { if (refT) return; refT = setTimeout(() => { refT = 0; Object.keys(RIBS).forEach((id) => { if (state[id]) refreshRibbon(id); }); relive(); Object.keys(OUTS).forEach(drawOutline); }, 30); };

  // ---------- Tabs (also a switch, pills, or a side list) ----------
  function paintTabs(id, p, e) {
    const v = live(txt(p.value)), items = parseMenu(p.items); e.className = 'rt-ktabs rt-ktabs-' + String(p.look || 'tabs').replace(/[^a-z]/g, ''); if (p.accent) e.style.setProperty('--kac', p.accent); else e.style.removeProperty('--kac'); e.textContent = ''; e.setAttribute('role', 'tablist'); TABS[id] = 1;
    items.forEach((it) => { if (it.sep) return; if (it.head) { e.appendChild(el('h4', '', it.head)); return; } const on = it.cmd === v, b = btn('rt-tab' + (on ? ' on' : ''), '', () => { if (txt(state[id].value).indexOf('{{') < 0) state[id].value = it.cmd; paint(id); emit(id, 'changed', it.cmd); if (p.command) command(String(p.command).replace('{value}', it.cmd), id); }); b.setAttribute('role', 'tab'); b.setAttribute('aria-selected', String(on)); if (it.icon) b.appendChild(ico(it.icon, 16)); b.appendChild(el('span', '', it.label));
      if (p.closable) { const x = el('span', 'x', '\u00d7'); x.title = 'Close ' + it.label; x.addEventListener('click', (ev) => { ev.stopPropagation(); const left = items.filter((q) => q !== it); state[id].items = left.map((q) => (q.icon || '') + ' | ' + q.label + ' | ' + q.cmd).join('\n'); if (on && left[0]) state[id].value = left[0].cmd; paint(id); emit(id, 'closed', it.cmd); }); b.appendChild(x); } e.appendChild(b); });
    if (p.addable) e.appendChild(btn('rt-tab add', '+', () => emit(id, 'added'), 'Add'));
  }

  // ---------- pop-up menus ----------
  function openMenu(id, at) { const p = state[id]; if (!p) return; const q = p.attach && idByName(p.attach) && els[idByName(p.attach)]; if (!at) { if (q && p.trigger !== 'right click') { const r = q.getBoundingClientRect(); at = { x: r.left, y: r.bottom + 4, top: r.top }; } else at = E.mouseAt(); } popup(parseMenu(p.items), at, (c, it) => { emit(id, 'picked', c); command(c, id); }); }

  // ---------- the Outline: pages and headings of a document ----------
  function drawOutline(id) {
    const p = state[id], e = els[id], d = docFor(id); if (!p || !e) return; if (p.accent) e.style.setProperty('--kac', p.accent); const hs = d ? d.headings() : [], pg = d ? d.pages : 1, key = JSON.stringify([p.show, hs.map((h) => [h.n, h.t]), pg, d && d.page]); if (e.__key === key) return; e.__key = key; e.className = 'rt-outline'; e.textContent = '';
    if (p.show !== 'headings') { const h = mk('div', 'rt-ol-h'); h.append(el('b', '', 'Pages'), (() => { const b = btn('rt-kb ln', '', () => command('newpage', id), 'Add a page'); b.appendChild(ico('plus', 14)); return b; })()); e.appendChild(h); for (let i = 1; i <= pg; i++) e.appendChild(btn('rt-ol-p' + (d && d.page === i ? ' on' : ''), 'Page ' + i, () => d && d.goPage(i))); }
    if (p.show !== 'pages') { const h = mk('div', 'rt-ol-h'); h.append(el('b', '', 'Outline')); e.appendChild(h); hs.forEach((x, i) => { const b = btn('rt-ol-i', x.t, () => d.goHeading(i)); b.style.paddingLeft = 10 + (x.n - 1) * 14 + 'px'; e.appendChild(b); }); if (!hs.length) e.appendChild(el('p', 'rt-knote', 'No headings yet.')); }
  }
  // ---------- the Document: a page you write on. The text is Keydown; Visual shows the formatted page, Source shows the text ----------
  const PAPER = { letter: [816, 1056], a4: [794, 1123], legal: [816, 1344], a5: [559, 794], tabloid: [1056, 1632] };
  const META = ['paper', 'orient', 'margin', 'layout', 'header', 'footer', 'numbers', 'numfmt', 'watermark', 'border', 'spacing', 'dark', 'plain', 'look', 'accent', 'font', 'size', 'goal', 'page', 'ink', 'floats'];
  const FONTS = { 'JetBrains Mono': 1, Roboto: 1, 'Space Grotesk': 1, 'Comic Neue': 1, 'DM Sans': 1, Inter: 1, Lora: 1, Merriweather: 1, 'Playfair Display': 1, 'Open Sans': 1, Lato: 1, Montserrat: 1, 'Source Serif 4': 1, 'EB Garamond': 1, 'IBM Plex Sans': 1, 'IBM Plex Mono': 1 };
  const fontOn = {}; function needFont(f) { f = String(f || '').replace(/["']/g, '').split(',')[0].trim(); if (!FONTS[f] || fontOn[f]) return; fontOn[f] = 1; const l = mk('link'); l.rel = 'stylesheet'; l.href = 'https://fonts.googleapis.com/css2?family=' + f.replace(/ /g, '+') + ':ital,wght@0,400;0,700;1,400&display=swap'.replace('ital,wght@0,400;0,700;1,400', /Comic|Lato/.test(f) ? 'wght@400;700' : 'wght@400;500;600;700'); document.head.appendChild(l); }
  const PAIR = { bold: '**', italic: '*', underline: '__', strike: ['-_', '_-'], code: '`' };
  const TAGS = ['sc', 'sub', 'sup', 'dots', 'dim', 'upper', 'lower', 'title', 'mark', 'kbd', 'mono', 'overline', 'dunder', 'boxed', 'spaced', 'glow', 'shadow', 'outline', 'rainbow', 'redact', 'blink', 'flip', 'caps', 'wide', 'drop', 'ins', 'del'];
  const PRE = { p: '', normal: '', h1: '# ', h2: '## ', h3: '### ', h4: '#### ', h5: '##### ', h6: '###### ', mega: '#= ', subtext: '-# ', quote: '> ', bullets: '- ', dots: '* ', numbers: '1. ', todo: '- [ ] ', callout: '!> ', pull: '>> ' };
  const LEAD = /^(\{align=\w+\} )?((?:\| ?)*)(#{1,6}=? |#= |-# |[*+\-.~=] (?:\[[ xX]\] )?|\d+[.)] |(?:!>|\?>|>>|%>|>) ?)?/;
  const BLOCKS = { chart: '::chart bar Sales\n| Q1 | 12 |\n| Q2 | 18 |\n| Q3 | 9 |\n::end', progress: '::progress 70% Launch readiness', countdown: '::countdown 2027-12-31 New year', rating: '::rating 4/5 Great food', steps: '::steps Setup\n* [x] Install it\n* Set it up\n* Try it out\n::end', stats: '::stats This month\n| Visitors | 12,040 | +12% |\n| Sales | $4.2k | -3% |\n::end', fold: '::fold Click to open\nThe hidden words go here.\n::end', timeline: '::timeline Our story\n* 2019 - Started\n* 2022 - First hire\n::end', poll: '::poll Favorite color?\n* Blue\n* Green\n* Orange\n::end', quiz: '::quiz 2 + 2 = ?\n* 3\n* [x] 4\n* 5\n::end', timer: '::timer 5:00 Break', map: '::map 38.72, -9.14 13 Lisbon', toc: '::toc 3 Contents', cover: '::cover My Report | A subtitle | Your name | 2027', box: '::box blue A title\nThe words go here.\n::end', note: '::note Good to know\nThe words go here.\n::end', warning: '::warning Careful\nThe words go here.\n::end', columns: '::columns 2\nLeft side.\n|||\nRight side.\n::end', tabs: '::tabs\n@tab First\nOne.\n@tab Second\nTwo.\n::end', faq: '::faq\nQ: A question?\nA: The answer.\n::end', cards: '::cards 3 Features\n- Fast - It is quick.\n- Small - It is light.\n- Free - It costs nothing.\n::end', pullquote: '::pullquote Someone wise\nA line worth remembering.\n::end', theorem: '::theorem Name\nThe statement.\n::end', abstract: '::abstract\nA short summary of the work.\n::end', checklist: '::checklist Packing\n- [ ] Passport\n- [x] Tickets\n::end', proscons: '::proscons Should we?\n+ It is cheap\n- It is slow\n::end', agenda: '::agenda Meeting\n- 09:00 Welcome (10 min)\n- 09:10 Updates (20 min)\n::end', glossary: '::glossary Terms\nKeydown: text that formats itself\n::end', footnotes: '::footnotes Notes', signatures: '::signatures Alice | Bob', contact: '::contact Ada Lovelace\nada@example.com\n+1 555 0100\n::end', stamp: '::stamp DRAFT red', codeblock: '```js\nconsole.log("Hello");\n```', blank: '::blank', lorem: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer nec odio praesent libero sed cursus ante dapibus diam. Sed nisi nulla quis sem at nibh elementum imperdiet duis sagittis ipsum.' };
  const TEMPLATES = { 'Meeting notes': '# Meeting notes\n**Date:** \n**People:** \n\n## Agenda\n- First topic\n- Second topic\n\n## Decisions\n- \n\n## To do\n- [ ] ', 'Letter': '{align=right} Your name\n{align=right} Your address\n\nDear ,\n\nI am writing to \n\nKind regards,\n\nYour name', 'Report': '::cover My report | A subtitle | Your name | 2027\n::pagebreak\n::toc 3 Contents\n::pagebreak\n# Introduction\n\n# Method\n\n# Results\n\n# Conclusion\n', 'Weekly planner': '# This week\n| Day | Plan | Done |\n|---|---|---|\n| Monday |  |  |\n| Tuesday |  |  |\n| Wednesday |  |  |\n| Thursday |  |  |\n| Friday |  |  |', 'Resume': '# Your name\nyou@example.com\n\n## Experience\n### Job title\n- What you did\n\n## Education\n### School\n\n## Skills\n- ', 'Essay': '{align=center} # Title\n{align=center} Your name\n\nOpening paragraph.\n\nMain point.\n\nClosing paragraph.' };
  const SYMBOLS = '\u2190\u2191\u2192\u2193\u2194\u21d2\u21d4\u2026\u2014\u2013\u2022\u00b7\u00a9\u00ae\u2122\u00a7\u00b6\u2020\u2021\u00b0\u00b1\u00d7\u00f7\u2260\u2248\u2264\u2265\u221e\u221a\u2211\u220f\u222b\u2202\u2207\u2208\u2209\u2229\u222a\u2282\u2283\u2200\u2203\u00ac\u2227\u2228\u03b1\u03b2\u03b3\u03b4\u03b5\u03b6\u03b7\u03b8\u03bb\u03bc\u03c0\u03c1\u03c3\u03c4\u03c6\u03c7\u03c8\u03c9\u0393\u0394\u0398\u039b\u03a0\u03a3\u03a6\u03a8\u03a9\u20ac\u00a3\u00a5\u00a2\u20b9\u20bf\u00bd\u00bc\u00be\u2153\u2154\u00b2\u00b3\u2713\u2717\u2605\u2606\u2660\u2663\u2665\u2666\u266a\u00e0\u00e1\u00e2\u00e4\u00e3\u00e5\u00e6\u00e7\u00e8\u00e9\u00ea\u00eb\u00ed\u00f1\u00f3\u00f6\u00f8\u00fa\u00fc\u00df\u00bf\u00a1\u00ab\u00bb'.split('');
  const FIXES = { teh: 'the', adn: 'and', dont: "don't", cant: "can't", wont: "won't", im: "I'm", i: 'I', ive: "I've", recieve: 'receive', seperate: 'separate', definately: 'definitely', thier: 'their', alot: 'a lot', wich: 'which', becuase: 'because', '(c)': '\u00a9', '(r)': '\u00ae', '(tm)': '\u2122', '->': '\u2192', '<-': '\u2190', '...': '\u2026' };
  const words = (s) => (String(s).match(/[\p{L}\p{N}]+(?:['\u2019-][\p{L}\p{N}]+)*/gu) || []).length;
  const ROMAN = (n) => { let o = ''; [[1000, 'm'], [900, 'cm'], [500, 'd'], [400, 'cd'], [100, 'c'], [90, 'xc'], [50, 'l'], [40, 'xl'], [10, 'x'], [9, 'ix'], [5, 'v'], [4, 'iv'], [1, 'i']].forEach(([v, r]) => { while (n >= v) { o += r; n -= v; } }); return o; };
  let kdReady = null;
  function needEngine() { if (window.Keydown && window.kdDoc) return Promise.resolve(); if (kdReady) return kdReady; return (kdReady = new Promise((ok, no) => { E.needKd(); let n = 0; const t = setInterval(() => { if (window.Keydown && window.kdDoc) { clearInterval(t); ok(); } else if (window.KdLite && !window.__omiKdL) { window.__omiKdL = 1; window.KdLite.render('x').catch(() => { }); } else if (++n > 600) { clearInterval(t); no(new Error('Keydown could not be loaded. Check your connection.')); } }, 60); })); }
  const enc = (s) => new TextEncoder().encode(s), b64 = (u) => { let o = ''; new Uint8Array(u).forEach((c) => { o += String.fromCharCode(c); }); return btoa(o); }, ub64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
  const keyOf = (pw, salt) => crypto.subtle.importKey('raw', enc(pw), 'PBKDF2', false, ['deriveKey']).then((k) => crypto.subtle.deriveKey({ name: 'PBKDF2', salt: salt, iterations: 200000, hash: 'SHA-256' }, k, { name: 'AES-GCM', length: 256 }, false, ['encrypt', 'decrypt']));
  async function lock(pw, o) { const salt = crypto.getRandomValues(new Uint8Array(16)), iv = crypto.getRandomValues(new Uint8Array(12)), c = await crypto.subtle.encrypt({ name: 'AES-GCM', iv: iv }, await keyOf(pw, salt), enc(JSON.stringify(o))); return { salt: b64(salt), iv: b64(iv), data: b64(c) }; }
  async function unlock(pw, x) { return JSON.parse(new TextDecoder().decode(await crypto.subtle.decrypt({ name: 'AES-GCM', iv: ub64(x.iv) }, await keyOf(pw, ub64(x.salt)), ub64(x.data)))); }

  function buildDoc(n) {
    const id = n.id, e = mk('div', 'rt-doc'), D = { id: id, el: e, pages: 1, page: 1, text: null, hist: [], hi: -1, on: new Set(), vals: {}, rec: null };
    const scroll = mk('div', 'rt-doc-scroll'), wrap = mk('div', 'rt-doc-wrap'), stage = mk('div', 'rt-doc-stage'), sheets = mk('div', 'rt-doc-sheets'), ed = mk('div', 'rt-doc-ed rt-kf'), rule = mk('style'), srcw = mk('div', 'rt-doc-src'), hl = mk('pre'), ta = mk('textarea'), find = mk('div', 'rt-doc-find'), fl = mk('div', 'rt-doc-fl');
    ed.id = 'omi-ed-' + id; rule.className = 'rt-doc-rule'; ta.spellcheck = false; ta.setAttribute('aria-label', 'Keydown source'); ed.setAttribute('role', 'textbox'); ed.setAttribute('aria-multiline', 'true'); ed.setAttribute('aria-label', 'Document'); find.hidden = true;
    srcw.append(hl, ta); stage.append(sheets, ed, fl); wrap.appendChild(stage); scroll.append(wrap, srcw); e.append(rule, scroll, find); DOCS[id] = D; D.ed = ed; D.stage = stage; D.scroll = scroll; if (!last) last = D;
    const S = () => state[id] || {}, src = () => S().mode === 'source', SIZE = () => { const b = PAPER[S().paper] || PAPER.letter; return S().orient === 'landscape' ? [b[1], b[0]] : b; }, MARG = () => (S().margin == null || S().margin === '' ? 96 : num(S().margin)), GAP = 26;
    const draw = (t) => window.Keydown.render(String(t == null ? '' : t)), up = () => { try { window.Keydown.upgrade(ed); } catch (x) { /* drawn as it is */ } try { if (window.KeydownNext) window.KeydownNext.apply(ed, { editing: true }); } catch (x) { /* no live blocks */ } };
    const toText = () => window.Keydown.toText(ed).replace(/\u200b/g, '');
    const blocks = () => Array.from(ed.children);

    // ---- the selection (kept while a list or a window has the focus) ----
    let range = null;
    const keep = () => { const s = window.getSelection(); if (s.rangeCount && ed.contains(s.anchorNode) && ed.contains(s.focusNode)) { range = s.getRangeAt(0).cloneRange(); last = D; } };
    const back = () => { ed.focus({ preventScroll: true }); const s = window.getSelection(); if (range && ed.contains(range.startContainer) && ed.contains(range.endContainer)) { s.removeAllRanges(); s.addRange(range); } else { const r = document.createRange(); r.selectNodeContents(ed); r.collapse(false); s.removeAllRanges(); s.addRange(r); range = r.cloneRange(); } return window.getSelection().getRangeAt(0); };
    const setR = (r) => { const s = window.getSelection(); s.removeAllRanges(); s.addRange(r); range = r.cloneRange(); };
    const caretIn = (node, end) => { const r = document.createRange(); r.selectNodeContents(node); r.collapse(!end); setR(r); };
    const topOf = (node) => { let x = node; if (x === ed) return null; while (x && x.parentNode !== ed) x = x.parentNode; return x; };
    const chosen = (r) => { const all = blocks(); if (r.collapsed) { let t = topOf(r.startContainer); if (!t && r.startContainer === ed) t = ed.children[Math.min(r.startOffset, ed.children.length - 1)]; return t && t.nodeType === 1 ? [t] : []; } return all.filter((b) => r.intersectsNode(b) && !(r.endOffset === 0 && r.endContainer === b)); };
    const tidy = () => { Array.from(ed.childNodes).forEach((c) => { if (c.nodeType === 3 && c.nodeValue.trim()) { const d = mk('div'); c.replaceWith(d); d.appendChild(c); } }); if (!ed.firstChild) ed.innerHTML = '<div><br></div>'; };

    // ---- history: whole-page steps, so every command can be undone the same way as typing ----
    const path = (node, off) => { const p = [off]; while (node && node !== ed) { p.unshift(Array.prototype.indexOf.call(node.parentNode.childNodes, node)); node = node.parentNode; } return node ? p : null; };
    const at = (p) => { if (!p) return null; let n2 = ed; for (let i = 0; i < p.length - 1; i++) { if (!n2.childNodes[p[i]]) break; n2 = n2.childNodes[p[i]]; } return [n2, Math.min(p[p.length - 1], n2.nodeType === 3 ? n2.nodeValue.length : n2.childNodes.length)]; };
    const snap = () => { const html = ed.innerHTML; if (D.hist[D.hi] && D.hist[D.hi].html === html) return; D.hist.length = D.hi + 1; D.hist.push({ html: html, s: range && path(range.startContainer, range.startOffset), e: range && path(range.endContainer, range.endOffset) }); if (D.hist.length > 120) D.hist.shift(); D.hi = D.hist.length - 1; };
    const step = (d) => { flush(); const h = D.hist[D.hi + d]; if (!h) return; D.hi += d; ed.innerHTML = h.html; up(); const a = at(h.s), b = at(h.e); if (a && b) { const r = document.createRange(); try { r.setStart(a[0], a[1]); r.setEnd(b[0], b[1]); ed.focus({ preventScroll: true }); setR(r); } catch (x) { /* the place is gone */ } } changed(false); };

    // ---- after every change: the text, the numbers, the pages, the save ----
    let ct = 0, pt = 0, st = 0;
    const flush = () => { if (ct) { clearTimeout(ct); ct = 0; sync(true); } };
    const changed = (h) => { clearTimeout(ct); ct = setTimeout(() => { ct = 0; sync(h !== false); }, h === 'now' ? 0 : 260); if (h === 'now') flush(); };
    function sync(h) { if (!state[id] || src()) return; if (h) snap(); const t = toText(); const dif = t !== D.text; D.text = S().text = t; ed.classList.toggle('empty', !t.trim() && !ed.querySelector('img,table,hr,[data-kd-src]')); stats(); pageSoon(); if (dif) { emit(id, 'changed', t); saveSoon(); } }
    function stats() { const t = src() ? ta.value : ed.innerText || ed.textContent, s = S(); s.words = words(t); s.characters = t.replace(/\n/g, '').length; s.paragraphs = t.split(/\n+/).filter((x) => x.trim()).length; s.minutes = Math.max(s.words ? 1 : 0, Math.round(s.words / 230)); s.pages = D.pages; s.goalpct = num(s.goal) ? Math.min(100, Math.round(s.words / num(s.goal) * 100)) : 0; refresh(); }
    const pageSoon = () => { clearTimeout(pt); pt = setTimeout(layout, 60); };
    const saveSoon = () => { if (design || S().autosave === false) return; S().saved = 'Saving'; clearTimeout(st); st = setTimeout(() => store(), 700); };
    const meta = () => { const o = {}; META.forEach((k) => { if (S()[k] !== undefined) o[k] = S()[k]; }); return o; };
    async function store(name) {
      if (design) return; clearTimeout(st); if (!D.rec) D.rec = { id: newId(), made: Date.now(), versions: [], sources: [], seed: D.seed }; const r = D.rec, b = { text: D.text || '', meta: meta(), versions: r.versions || [], sources: r.sources || [] };
      const o = { id: r.id, made: r.made, seed: r.seed, at: Date.now(), name: txt(S().title) || 'Untitled', size: b.text.length }; if (D.pw) o.locked = await lock(D.pw, b); else Object.assign(o, b);
      try { await LIB.put(o); LS.set('last', r.id); S().saved = 'Saved'; } catch (x) { S().saved = 'Not saved'; toast('Could not save: this browser has no room left or blocks storage.'); } emit(id, 'saved', o.name); refresh(); if (name) toast(name);
    }
    async function openRec(rid) {
      D.shown = null;
      const o = await LIB.get(rid); if (!o) return false; let b = o; if (o.locked) { const pw = await form('This document is protected', [['v', 'Password', 'password', '']], 'Open'); if (!pw) return false; try { b = await unlock(pw.v, o.locked); D.pw = pw.v; } catch (x) { toast('That password is not right.'); return openRec(rid); } } else D.pw = '';
      D.rec = { id: o.id, made: o.made, seed: o.seed, versions: b.versions || [], sources: b.sources || [] }; Object.assign(S(), b.meta || {}); S().title = o.name; setText(b.text, true); LS.set('last', o.id); paint(id); emit(id, 'opened', o.name); return true;
    }
    function setText(t, fresh) { t = txt(t).replace(/\r\n?/g, '\n'); D.text = S().text = t; ta.value = t; paintSrc(); if (!window.Keydown || !D.ready) return; ed.innerHTML = t.trim() ? draw(t) : '<div><br></div>'; tidy(); up(); range = null; if (fresh) { D.hist = []; D.hi = -1; } snap(); ed.classList.toggle('empty', !t.trim()); stats(); layout(); }
    D.setText = setText; D.openRec = openRec; D.relay = () => layout();

    // ---- pages: one flowing page is laid over sheets, and a block that would cross the end of a sheet starts on the next one ----
    const sheetNo = (i) => { const f = S().numfmt; return f === 'roman' ? ROMAN(i) : f === 'ROMAN' ? ROMAN(i).toUpperCase() : f === 'letters' ? String.fromCharCode(96 + ((i - 1) % 26) + 1) : String(i); };
    const fill = (s, i) => txt(s).replace(/\{(page|pages|title|date|words)\}/g, (m, k) => (k === 'page' ? sheetNo(i) : k === 'pages' ? D.pages : k === 'title' ? txt(S().title) : k === 'date' ? new Date().toLocaleDateString() : S().words || 0));
    function layout(gap) {
      if (!state[id] || !D.ready) return; const g = typeof gap === 'number' ? gap : D.pp ? 0 : GAP, s = S(), [W, H] = SIZE(), m = Math.min(MARG(), W / 3), paged = s.layout !== 'continuous' && s.layout !== 'pageless';
      ed.style.padding = m + 'px'; ed.style.width = stage.style.width = W + 'px'; ed.style.minHeight = H + 'px'; rule.textContent = ''; let pages = 1, css = '';
      if (paged) {
        const kids = blocks(), pos = kids.map((k) => [k.offsetTop, k.offsetHeight, k.classList.contains('kd-pagebreak')]), full = H - 2 * m; let push = 0, pg = 0, force = false, prevEnd = m;
        kids.forEach((k, i) => { const [top, h, brk] = pos[i]; let y = top + push; while (y >= (pg + 1) * (H + g)) pg++; const end = pg * (H + g) + H - m, start = pg * (H + g) + m; if ((force && y > start + 1) || (y + h > end + 1 && y > start + 1 && h <= full)) { const to = (pg + 1) * (H + g) + m, d = to - y, lead = top - (i ? pos[i - 1][0] + pos[i - 1][1] : m); push += d; pg++; css += '#' + ed.id + '>:nth-child(' + (i + 1) + '){margin-top:' + (lead + d) + 'px!important}'; y = to; } force = brk; prevEnd = y + h; while (prevEnd > pg * (H + g) + H - m + 1 && h > full) { pg++; if (pg > 999) break; } });
        if (force) pg++; pages = pg + 1; rule.textContent = css; ed.style.minHeight = pages * H + (pages - 1) * g + 'px';
      }
      D.pages = s.pages = pages; const tall = paged ? pages * H + (pages - 1) * g : Math.max(H, ed.offsetHeight); sheets.textContent = ''; stage.classList.toggle('pageless', s.layout === 'pageless');
      for (let i = 1; i <= pages; i++) { const q = mk('div', 'rt-sheet' + (s.border ? ' b-' + String(s.border).replace(/[^a-z]/g, '') : '')); q.style.cssText = 'top:' + (i - 1) * (H + g) + 'px;height:' + (paged ? H : tall) + 'px'; q.style.setProperty('--m', m + 'px'); if (s.watermark) q.appendChild(el('span', 'wm', txt(s.watermark))); if (s.header) q.appendChild(el('span', 'hd', fill(s.header, i))); const ft = s.footer ? fill(s.footer, i) : s.numbers && paged ? sheetNo(i) : ''; if (ft) q.appendChild(el('span', 'ft', ft)); sheets.appendChild(q); }
      const z = zoomOf(); stage.style.transform = z === 1 ? '' : 'scale(' + z + ')'; wrap.style.width = W * z + 'px'; wrap.style.height = tall * z + 'px'; stage.style.height = tall + 'px'; if (gap == null) { floats(); findPage(); refresh(); }
    }
    // pictures on top of the text: drag to move, pull the corner to resize, press the cross to remove
    const floats = () => { fl.textContent = ''; (Array.isArray(S().floats) ? S().floats : []).forEach((f, i) => { const b = mk('div', 'rt-fl'), im = mk('img'); im.src = f.src; im.alt = f.name || 'Picture'; im.draggable = false; b.style.cssText = 'left:' + f.x + 'px;top:' + f.y + 'px;width:' + f.w + 'px'; const x = btn('x', '\u00d7', () => { S().floats = S().floats.filter((q) => q !== f); floats(); saveSoon(); }, 'Remove the picture'), h = mk('i'); b.append(im, x, h); b.addEventListener('pointerdown', (ev) => { if (ev.target === x) return; ev.preventDefault(); const z = zoomOf(), sx = ev.clientX, sy = ev.clientY, o = Object.assign({}, f), size = ev.target === h; b.setPointerCapture(ev.pointerId); b.onpointermove = (e2) => { if (size) f.w = Math.max(24, Math.round(o.w + (e2.clientX - sx) / z)); else { f.x = Math.round(o.x + (e2.clientX - sx) / z); f.y = Math.round(o.y + (e2.clientY - sy) / z); } b.style.left = f.x + 'px'; b.style.top = f.y + 'px'; b.style.width = f.w + 'px'; }; b.onpointerup = () => { b.onpointermove = b.onpointerup = null; saveSoon(); }; }); fl.appendChild(b); }); };
    D.floats = floats;
    const zoomOf = () => { const z = S().zoom; if (z === 'width') return Math.max(0.2, (scroll.clientWidth - 48) / SIZE()[0]); return Math.max(0.2, Math.min(4, num(z) > 8 ? num(z) / 100 : num(z) || 1)); };
    const findPage = () => { if (D.pages < 2) { D.page = 1; } else { const q = (scroll.scrollTop + scroll.clientHeight * 0.4) / zoomOf(); D.page = Math.max(1, Math.min(D.pages, 1 + Math.floor(q / (SIZE()[1] + GAP)))); } S().current = D.page; };
    scroll.addEventListener('scroll', () => { const o = D.page; findPage(); if (o !== D.page) refresh(); }, { passive: true });
    D.goPage = (i) => scroll.scrollTo({ top: (i - 1) * (SIZE()[1] + GAP) * zoomOf() + 20, behavior: 'smooth' });
    const heads = () => Array.from(ed.querySelectorAll('h1,h2,h3,h4,h5,h6')).filter((h) => h.textContent.trim() && !h.closest('[contenteditable=false]'));
    D.headings = () => (src() ? ta.value.split('\n').map((l) => /^(?:\{align=\w+\} )?(#{1,6})=? (.+)/.exec(l)).filter(Boolean).map((m) => ({ n: m[1].length, t: m[2] })) : heads().map((h) => ({ n: +h.tagName[1], t: h.textContent.trim() })));
    D.goHeading = (i) => { const h = heads()[i]; if (h) { h.scrollIntoView({ behavior: 'smooth', block: 'start' }); caretIn(h, true); } };

    // ---- Source: the same page as text, with soft colors behind it ----
    function paintSrc() { const q = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;'); let code = false; hl.innerHTML = ta.value.split('\n').map((l) => { let h = q(l); if (/^```/.test(l)) { code = !code; return '<i class="k">' + h + '</i>'; } if (code) return '<i class="c">' + h + '</i>'; if (/^(\{align=\w+\} )?#{1,6}=? /.test(l)) return '<i class="h">' + h + '</i>'; if (/^::/.test(l)) return '<i class="k">' + h + '</i>'; h = h.replace(/(\*\*[^*]+\*\*|__[^_]+__|`[^`]+`|-_.+?_-|~_.+?_~)/g, '<i class="b">$1</i>').replace(/(#[A-Z]{1,3}[#.(:][^#\n]{1,60}#?#?|\{\/?[a-z][^}\n]{0,80}\})/g, '<i class="t">$1</i>'); return h.replace(/^(\s*(?:[*+\-.~=]|\d+[.)]|(?:!|\?|>|%)?&gt;|>) )/, '<i class="k">$1</i>'); }).join('\n') + '\n'; }
    ta.addEventListener('input', () => { D.text = S().text = ta.value; paintSrc(); stats(); emit(id, 'changed', ta.value); saveSoon(); }); ta.addEventListener('focus', () => { last = D; });
    ta.addEventListener('keydown', (ev) => { if (ev.key === 'Tab') { ev.preventDefault(); document.execCommand('insertText', false, '| '); } });
    const wrapSrc = (a, z) => { const s = ta.selectionStart, e2 = ta.selectionEnd, mid = ta.value.slice(s, e2); ta.focus(); if (mid && ta.value.slice(s - a.length, s) === a && ta.value.slice(e2, e2 + z.length) === z) { ta.setSelectionRange(s - a.length, e2 + z.length); document.execCommand('insertText', false, mid); ta.setSelectionRange(s - a.length, e2 - a.length); return; } document.execCommand('insertText', false, a + (mid || 'text') + z); ta.setSelectionRange(s + a.length, s + a.length + (mid || 'text').length); };
    const linesSrc = (fn) => { const v = ta.value, s = v.lastIndexOf('\n', ta.selectionStart - 1) + 1; let e2 = v.indexOf('\n', ta.selectionEnd); if (e2 < 0) e2 = v.length; ta.focus(); ta.setSelectionRange(s, e2); const o = v.slice(s, e2).split('\n').map(fn).join('\n'); document.execCommand('insertText', false, o); ta.setSelectionRange(s, s + o.length); };

    // ---- changing the page ----
    const inline = (t) => { const d = mk('div'); let h = ''; try { h = window.kdDoc.inlineHtml(t); } catch (x) { h = ''; } if (!h || h.indexOf('<') < 0) { d.innerHTML = draw(t); if (d.children.length === 1 && /^(DIV|P)$/.test(d.firstElementChild.tagName)) { const k = d.firstElementChild; d.textContent = ''; d.append(...Array.from(k.childNodes)); } } else d.innerHTML = h; return Array.from(d.childNodes); };
    const wordAt = (r) => { const t = r.startContainer; if (t.nodeType !== 3) return false; const v = t.nodeValue; let a = r.startOffset, z = a; while (a > 0 && /[\p{L}\p{N}'\u2019]/u.test(v[a - 1])) a--; while (z < v.length && /[\p{L}\p{N}'\u2019]/u.test(v[z])) z++; if (a === z) return false; r.setStart(t, a); r.setEnd(t, z); return true; };
    const fragText = (r) => { const d = mk('div'); d.appendChild(r.cloneContents()); return window.Keydown.toText(d).replace(/\n+$/, ''); };
    const tagNear = (open) => { let x = range && range.startContainer; if (x && x.nodeType === 1 && x.childNodes[range.startOffset]) x = x.childNodes[range.startOffset]; if (x && x.nodeType === 3 && !range.collapsed && range.startOffset === x.nodeValue.length && x.nextSibling) x = x.nextSibling; while (x && x !== ed) { if (x.nodeType === 1 && x.dataset && x.dataset.kdOpen === open) return x; x = x.parentNode; } return null; };
    const unwrap = (x) => { const k = Array.from(x.childNodes); x.replaceWith(...k); return k; };
    function wrapKd(a, z) {
      if (src()) return wrapSrc(a, z); const r = back(), near = tagNear(a); if (near) { const k = unwrap(near); if (k.length) { const q = document.createRange(); q.setStartBefore(k[0]); q.setEndAfter(k[k.length - 1]); setR(q); } return changed('now'); }
      if (r.collapsed && !wordAt(r)) { const nodes = inline(a + 'text' + z); put(nodes, r); const q = document.createRange(); q.selectNodeContents(nodes[nodes.length - 1]); setR(q); return changed('now'); }
      const bs = chosen(r), parts = bs.length > 1 ? bs.map((b) => { const q = document.createRange(); q.selectNodeContents(b); if (b.contains(r.startContainer)) q.setStart(r.startContainer, r.startOffset); if (b.contains(r.endContainer)) q.setEnd(r.endContainer, r.endOffset); return q; }) : [r]; let first = null, lastN = null;
      parts.forEach((q) => { const t = fragText(q), m = bs.length > 1 ? LEAD.exec(t)[0] : ''; if (!t.slice(m.length).trim()) return; const lead = /^\s*/.exec(t.slice(m.length))[0], tail = /\s*$/.exec(t)[0], nodes = inline(a + t.slice(m.length).trim() + z); q.deleteContents(); const all = (lead ? [document.createTextNode(lead)] : []).concat(nodes, tail ? [document.createTextNode(tail)] : []); put(all, q); first = first || nodes[0]; lastN = nodes[nodes.length - 1]; });
      if (first) { const q = document.createRange(); q.setStartBefore(first); q.setEndAfter(lastN); setR(q); } up(); changed('now');
    }
    const put = (nodes, r) => { const f = document.createDocumentFragment(); nodes.forEach((x) => f.appendChild(x)); r.insertNode(f); };
    // font, size, color, weight: every piece of text in the selection gets its own style
    function styleText(css, v) {
      if (src()) return wrapSrc('[', ']{' + ({ fontFamily: 'font=', fontSize: 'size=', color: 'color=', fontWeight: 'weight=' }[css]) + v + '}'); const r = back(); if (r.collapsed && !wordAt(r)) { if (css === 'fontFamily') S().font = v; else if (css === 'fontSize') S().size = num(v); else if (css === 'color') S().ink = v; else { toast('Select some words first.'); return; } paint(id); return; }
      const w = document.createTreeWalker(r.commonAncestorContainer.nodeType === 3 ? r.commonAncestorContainer.parentNode : r.commonAncestorContainer, NodeFilter.SHOW_TEXT), ts = []; while (w.nextNode()) if (r.intersectsNode(w.currentNode) && w.currentNode.nodeValue) ts.push(w.currentNode); const so = [r.startContainer, r.startOffset], eo = [r.endContainer, r.endOffset], out = [];
      ts.forEach((t) => { let a = t === so[0] ? so[1] : 0, z = t === eo[0] ? eo[1] : t.nodeValue.length; if (a >= z) return; let x = t; if (z < x.nodeValue.length) x.splitText(z); if (a > 0) x = x.splitText(a); const p = x.parentNode; if (p !== ed && p.tagName === 'SPAN' && p.childNodes.length === 1 && !p.dataset.kdOpen && p.style.length) { p.style[css] = v; out.push(p); } else { const s = mk('span'); s.style[css] = v; x.replaceWith(s); s.appendChild(x); out.push(s); } });
      if (out.length) { const q = document.createRange(); q.setStartBefore(out[0]); q.setEndAfter(out[out.length - 1]); setR(q); } changed('now');
    }
    // heading, list, quote...: the chosen lines are written again with another beginning
    function eachLine(f0) { let li = 0; const fn = (l) => f0(l, li++); if (src()) return linesSrc(fn); const r = back(); tidy(); const bs = chosen(r); if (!bs.length) return; const d = mk('div'); bs.forEach((b) => d.appendChild(b.cloneNode(true))); const t = window.Keydown.toText(d).replace(/\n+$/, ''), o = t.split('\n').map(fn).join('\n'), q = mk('div'); q.innerHTML = draw(o) || '<div><br></div>'; if (!q.children.length) q.innerHTML = '<div><br></div>'; const kids = Array.from(q.childNodes); let blank = false; kids.forEach((k) => { if (k.nodeType === 1 && !k.textContent && !k.querySelector('br,img,span')) { const into = k.matches('ul,ol') ? k.querySelector('li') || k : k; into.appendChild(mk('br')); blank = true; } }); bs[0].before(...kids); bs.forEach((b) => b.remove()); up(); const z = kids.filter((k) => k.nodeType === 1).pop(); if (z) { const li = z.querySelector('li:last-child') || z; caretIn(li, !blank); } changed('now'); }
    function block(kind) { const pre = PRE[kind]; if (pre == null) return; let n2 = 0; eachLine((l) => { const m = LEAD.exec(l), same = pre && (m[3] || '').replace(/^\d+/, '1') === pre, rest = l.slice(m[0].length); n2++; if (!l.trim() && n2 > 1) return l; return (m[1] || '') + (m[2] || '') + (same ? '' : kind === 'numbers' ? n2 + '. ' : pre) + rest; }); }
    const align = (v) => { if (src()) return linesSrc((l) => (v === 'left' ? '' : '{align=' + v + '} ') + l.replace(/^\{align=\w+\} /, '')); chosen(back()).forEach((b) => { b.style.textAlign = v === 'left' ? '' : v; }); changed('now'); };
    const indent = (d) => eachLine((l) => { const m = /^(\{align=\w+\} )?([\s\S]*)$/.exec(l); return (m[1] || '') + (d > 0 ? '| ' + m[2] : m[2].replace(/^\| ?/, '')); });
    function insert(t, asBlock) {
      t = txt(t); if (src()) { ta.focus(); const b = asBlock || /^::|\n/.test(t), s = ta.selectionStart; document.execCommand('insertText', false, (b && s && ta.value[s - 1] !== '\n' ? '\n' : '') + t + (b ? '\n' : '')); return; }
      const r = back(); tidy(); if (asBlock || /\n|^::|^\$\$|^```|^#{1,6} |^\|/.test(t)) { const q = mk('div'); q.innerHTML = draw(t); const kids = Array.from(q.childNodes), here = topOf(r.endContainer) || ed.lastElementChild; here.after(...kids); let z = kids[kids.length - 1]; if (!here.textContent.trim() && !here.querySelector('img,table,[contenteditable=false]') && here.getAttribute('contenteditable') !== 'false') here.remove(); let nx = z.nextElementSibling; if (!nx) { nx = mk('div'); nx.appendChild(mk('br')); z.after(nx); } up(); caretIn(nx, false); } else { r.deleteContents(); const nodes = inline(t); put(nodes, r); const q = document.createRange(); q.setStartAfter(nodes[nodes.length - 1]); q.collapse(true); setR(q); up(); } changed('now');
    }
    D.insert = insert;
    const plainSel = () => (src() ? ta.value.slice(ta.selectionStart, ta.selectionEnd) : range ? range.toString() : ''); D.selected = plainSel;

    // ---- tracked changes: new words sit in {ins}, removed words in {del} ----
    const TR = (r, kind) => { const t = fragText(r); if (!t) return null; const nodes = inline('{' + kind + '}' + t + '{/' + kind + '}'); r.deleteContents(); put(nodes, r); return nodes; };
    const inTag = (k, x) => { let q = x || (range && range.startContainer); while (q && q !== ed) { if (q.nodeType === 1 && q.dataset.kdOpen === '{' + k + '}') return q; q = q.parentNode; } return null; };
    function tracked(ev) {
      if (!D.track || src() || ev.isComposing) return; const ty = ev.inputType, ins = /^insert(Text|FromPaste|ReplacementText)$/.test(ty), del = /^delete/.test(ty); if (!ins && !del) return; keep(); const r = window.getSelection().getRangeAt(0);
      if (del || !r.collapsed) { let q = r.cloneRange(); if (r.collapsed) { const g = ev.getTargetRanges ? ev.getTargetRanges()[0] : null; if (!g) return; q = document.createRange(); q.setStart(g.startContainer, g.startOffset); q.setEnd(g.endContainer, g.endOffset); } if (topOf(q.startContainer) !== topOf(q.endContainer)) return; if (inTag('ins', q.startContainer) && inTag('ins', q.startContainer) === inTag('ins', q.endContainer)) { if (del) return; } else { ev.preventDefault(); const gone = inTag('del', q.startContainer); const nodes = gone ? [gone] : TR(q, 'del'); if (nodes) { const c = document.createRange(), fw = /Forward/.test(ty); if (fw || ins) c.setStartAfter(nodes[nodes.length - 1]); else c.setStartBefore(nodes[0]); c.collapse(true); setR(c); } if (del) { changed(); return; } } }
      const data = ev.data != null ? ev.data : ev.dataTransfer ? ev.dataTransfer.getData('text/plain') : ''; if (!data || (inTag('ins') && !ev.defaultPrevented)) return; ev.preventDefault(); const nodes = inline('{ins}' + (data === ' ' ? '\u00a0' : data) + '{/ins}'); const rr = window.getSelection().getRangeAt(0), dl = inTag('del', rr.startContainer); if (dl) { rr.setStartAfter(dl); rr.collapse(true); } put(nodes, rr); caretIn(nodes[0], true); changed();
    }
    const settle = (yes) => { const a = ed.querySelectorAll('[data-kd-open="{ins}"]'), b = ed.querySelectorAll('[data-kd-open="{del}"]'), n2 = a.length + b.length; (yes ? a : b).forEach(unwrap); (yes ? b : a).forEach((x) => x.remove()); changed('now'); toast(n2 ? n2 + (yes ? ' changes accepted' : ' changes rejected') : 'There are no tracked changes.'); };

    // ---- find and replace ----
    let F = { q: '', hits: [], i: -1 };
    const mapText = () => { const w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT), m = []; let s = '', lastB = null; while (w.nextNode()) { const t = w.currentNode, b = topOf(t); if (lastB && b !== lastB) s += '\n'; lastB = b; m.push([s.length, t]); s += t.nodeValue; } return { s: s, m: m }; };
    const rangeOf = (M, a, z) => { const f = (p, end) => { for (let i = M.m.length - 1; i >= 0; i--) if (M.m[i][0] < p || (!end && M.m[i][0] === p)) return [M.m[i][1], Math.min(p - M.m[i][0], M.m[i][1].nodeValue.length)]; return [M.m[0][1], 0]; }, r = document.createRange(), x = f(a), y = f(z, true); r.setStart(x[0], x[1]); r.setEnd(y[0], y[1]); return r; };
    const paintHits = (name, rs) => { if (window.CSS && CSS.highlights && window.Highlight) { if (rs.length) CSS.highlights.set(name, new Highlight(...rs)); else CSS.highlights.delete(name); } };
    function search(q, whole) { F = { q: q, hits: [], i: -1, c: whole }; if (!q) { paintHits('omi-find', []); return 0; } const rx = new RegExp((whole ? '\\b' : '') + q.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + (whole ? '\\b' : ''), 'gi'), s = src() ? { s: ta.value } : mapText(); let m; while ((m = rx.exec(s.s)) && F.hits.length < 5000) F.hits.push(src() ? [m.index, m.index + m[0].length] : rangeOf(s, m.index, m.index + m[0].length)); if (!src()) paintHits('omi-find', F.hits); return F.hits.length; }
    function hop(d) { if (!F.hits.length) return; F.i = (F.i + d + F.hits.length) % F.hits.length; const h = F.hits[F.i]; if (src()) { ta.setSelectionRange(h[0], h[1]); const ln = ta.value.slice(0, h[0]).split('\n').length; scroll.scrollTop = Math.max(0, ln * 22 - scroll.clientHeight / 2); return; } range = h.cloneRange(); const b = h.getBoundingClientRect(), c = scroll.getBoundingClientRect(); if (b.top < c.top + 40 || b.bottom > c.bottom - 40) scroll.scrollTop += b.top - c.top - c.height / 2; paintHits('omi-find-on', [h]); }
    const swap = (to, all) => { const q = F.q, c = F.c; if (!F.hits.length) return 0; let n2 = 0; if (src()) { const hs = all ? F.hits.slice() : [F.hits[Math.max(0, F.i)]]; ta.focus(); hs.reverse().forEach((h) => { ta.setSelectionRange(h[0], h[1]); document.execCommand('insertText', false, to); n2++; }); } else { const hs = all ? F.hits.slice() : [F.hits[Math.max(0, F.i)]]; hs.reverse().forEach((h) => { h.deleteContents(); if (to) h.insertNode(document.createTextNode(to)); n2++; }); ed.normalize(); changed('now'); } search(q, c); hop(1); return n2; };
    D.find = search; D.replaceAll = (a, b) => { search(a); return swap(b, true); };
    function findBar(rep) { find.hidden = false; find.textContent = ''; const q = mk('input'), w = mk('input'), n2 = el('span', 'n', ''), x = btn('rt-kb', '', () => shut(), 'Close'); x.appendChild(ico('x', 15)); q.placeholder = 'Find'; w.placeholder = 'Replace with'; q.value = plainSel().slice(0, 80) || F.q || ''; const go = () => { const c = search(q.value); n2.textContent = q.value ? (c ? F.i + 1 || 1 : 0) + ' of ' + c : ''; if (c && F.i < 0) hop(1); }, mv = (d) => { hop(d); n2.textContent = F.hits.length ? F.i + 1 + ' of ' + F.hits.length : '0 of 0'; }, shut = () => { find.hidden = true; paintHits('omi-find', []); paintHits('omi-find-on', []); if (!src()) back(); };
      q.addEventListener('input', go); find.onkeydown = (ev) => { if (ev.key === 'Escape') { ev.stopPropagation(); shut(); } else if (ev.key === 'Enter') { ev.preventDefault(); mv(ev.shiftKey ? -1 : 1); } }; find.append(q, n2, btn('rt-kbtn', 'Previous', () => mv(-1)), btn('rt-kbtn', 'Next', () => mv(1))); if (rep) find.append(w, btn('rt-kbtn', 'Replace', () => { swap(w.value); go(); }), btn('rt-kbtn', 'Replace all', () => { const c = swap(w.value, true); toast(c + ' replaced'); go(); })); find.appendChild(x); go(); q.focus(); q.select(); }

    // ---- windows that come with the document ----
    const numField = (rx) => { let m, hi = 0; const t = D.text || ''; while ((m = rx.exec(t))) hi = Math.max(hi, +m[1]); return hi + 1; };
    const listWin = (title, rows, empty) => { const b = mk('div', 'rt-klist'); rows.forEach((r) => { const q = btn('rt-pi', '', () => { w.close(); r.run(); }); q.append(ico(r.icon, 16), el('span', 'l', r.label), el('em', '', r.note || '')); b.appendChild(q); }); if (!rows.length) b.appendChild(el('p', 'rt-knote', empty)); const w = win(title, b); return w; };
    function stylesWin() {
      const box = mk('div', 'rt-pal'), q = mk('input'), list = mk('div', 'rt-styles'); q.placeholder = 'Search every Keydown style'; box.append(q, list); const cats = window.kdDoc.styleCategories(); const w = win('Keydown styles', box, { cls: 'wide' });
      const go = () => { const s = q.value.trim().toLowerCase(); list.textContent = ''; let n2 = 0; cats.forEach((c) => { const hit = c.styles.filter((x) => x.open && (!s || (c.name + ' ' + x.label + ' ' + x.open).toLowerCase().includes(s))).slice(0, s ? 40 : 12); if (!hit.length || n2 > 240) return; list.appendChild(el('h4', '', c.name)); const g = mk('div', 'g keydown-doc'); hit.forEach((x) => { n2++; const b = btn('', '', () => { w.close(); wrapKd(x.open, x.close); }, x.open + 'words' + x.close); const t = mk(x.tag || 'span', x.cls); t.textContent = x.label || 'words'; b.appendChild(t); g.appendChild(b); }); list.appendChild(g); }); if (!n2) list.appendChild(el('p', 'rt-knote', 'No style matches that.')); }; q.addEventListener('input', go); go();
    }
    async function fileScreen(tab) {
      const w = mk('div', 'rt-file'), nav = mk('nav'), main = mk('main'); w.append(nav, main); const shut = () => w.remove(); let cur = tab || 'home'; flush();
      const kinds = [['kd', 'Keydown (.kd)', 'The document itself'], ['docx', 'Word (.docx)', 'Opens in Microsoft Word'], ['odt', 'OpenDocument (.odt)', 'Opens in LibreOffice'], ['pdf', 'PDF', 'Through the print window'], ['epub', 'E-book (.epub)', 'For e-readers'], ['txt', 'Plain text (.txt)', 'Only the words'], ['html', 'Web page (.html)', 'One file'], ['web', 'Website (.zip)', 'A page and its styles'], ['md', 'Markdown (.md)', 'For notes apps and code sites'], ['svg', 'Picture (.svg)', 'Sharp at any size'], ['jpeg', 'Picture (.jpeg)', 'A snapshot of the pages']];
      const go = async (k) => { cur = k; nav.querySelectorAll('button').forEach((b) => b.classList.toggle('on', b.dataset.k === k)); main.textContent = ''; const cards = mk('div', 'cards'), card = (icon, t, s, run) => { const b = btn('', '', () => run()); b.append(ico(icon, 26), el('b', '', t), el('span', '', s)); cards.appendChild(b); };
        if (k === 'home' || k === 'new' || k === 'open') { const hr = new Date().getHours(); main.appendChild(el('h1', '', k === 'home' ? (hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening') : k === 'new' ? 'New' : 'Open')); card('file', 'Blank document', 'Start fresh', () => { shut(); D.run('new'); }); if (k === 'new') Object.keys(TEMPLATES).forEach((t) => card('file', t, 'Template', () => { shut(); D.run('new', TEMPLATES[t]).then(() => { S().title = t; store(); }); })); else card('folder', 'Open a file', 'Keydown, Markdown or text', () => { D.run('openfile').then((ok) => ok && shut()); }); main.appendChild(cards);
          if (k !== 'new') { main.appendChild(el('h2', '', 'Your documents')); const l = mk('div', 'docs'), all = await LIB.list(); all.forEach((o) => { const r = mk('div', 'doc' + (D.rec && D.rec.id === o.id ? ' on' : '')), b = btn('m', '', () => { openRec(o.id).then((ok) => ok && shut()); }); b.append(ico(o.locked ? 'lock' : 'file', 20), el('b', '', o.name), el('span', '', (D.rec && D.rec.id === o.id ? 'Open now, edited ' : 'Edited ') + when(o.at))); const act = (icon, tip, f) => { const x = btn('rt-kb', '', f, tip); x.appendChild(ico(icon, 16)); r.appendChild(x); }; r.appendChild(b);
            act('pencil', 'Rename', async () => { const v = await ask('Name', o.name); if (!v) return; if (D.rec && D.rec.id === o.id) { S().title = v; await store(); paint(id); } else { o.name = v; await LIB.put(o); } go(k); }); act('copy', 'Duplicate', async () => { await LIB.put(Object.assign({}, o, { id: newId(), name: o.name + ' copy', at: Date.now() })); go(k); }); act('trash', 'Delete', async () => { if (!(await confirmBox('Delete "' + o.name + '"? This cannot be undone.'))) return; await LIB.del(o.id); if (D.rec && D.rec.id === o.id) { D.rec = null; await D.run('new'); } go(k); }); l.appendChild(r); }); if (!all.length) l.appendChild(el('p', 'rt-knote', 'Nothing here yet.')); main.appendChild(l); } }
        else if (k === 'versions') { main.appendChild(el('h1', '', 'Version history')); card('save', 'Save a version', 'Keep a named copy of how it is now', async () => { await D.run('saveversion'); go(k); }); main.appendChild(cards); const l = mk('div', 'docs'); ((D.rec && D.rec.versions) || []).slice().reverse().forEach((v) => { const r = mk('div', 'doc'), b = btn('m', '', async () => { if (await confirmBox('Go back to "' + v.name + '"? The page as it is now is kept as a version first.')) { D.rec.versions.push({ at: Date.now(), name: 'Before going back', text: D.text, meta: meta() }); Object.assign(S(), v.meta); setText(v.text); paint(id); store(); shut(); } }); b.append(ico('clock', 20), el('b', '', v.name), el('span', '', when(v.at) + ', ' + words(v.text) + ' words')); r.appendChild(b); l.appendChild(r); }); if (!l.firstChild) l.appendChild(el('p', 'rt-knote', 'No versions yet.')); main.appendChild(l); }
        else if (k === 'export') { main.appendChild(el('h1', '', 'Export')); kinds.forEach((x) => card('download', x[1], x[2], () => D.run('export', x[0]))); main.appendChild(cards); }
        else if (k === 'info') { main.appendChild(el('h1', '', txt(S().title) || 'Untitled')); const t = mk('table'); [['Words', S().words], ['Characters', S().characters], ['Paragraphs', S().paragraphs], ['Pages', D.pages], ['Reading time', S().minutes + ' min'], ['Protected', D.pw ? 'Yes' : 'No'], ['Created', D.rec ? when(D.rec.made) : 'Not saved yet']].forEach((x) => { const r = mk('tr'); r.append(el('td', '', x[0]), el('td', '', String(x[1]))); t.appendChild(r); }); main.appendChild(t); } };
      const N = (k, icon, label, f) => { const b = btn('', '', f || (() => go(k))); b.dataset.k = k; b.append(ico(icon, 18), el('span', '', label)); nav.appendChild(b); }; N('back', 'arrow-left', 'Back', shut); N('home', 'house', 'Home'); N('new', 'file', 'New'); N('open', 'folder', 'Open'); N('versions', 'clock', 'Version history'); N('copy', 'save', 'Save a copy', () => D.run('export', 'kd')); N('export', 'download', 'Export'); N('print', 'printer', 'Print', () => { shut(); D.run('print'); }); N('info', 'info', 'Info');
      w.addEventListener('keydown', (ev) => { if (ev.key === 'Escape' && !wins.length) { ev.stopPropagation(); shut(); } }); w.tabIndex = -1; root.appendChild(w); w.focus(); go(cur);
    }

    // ---- printing: the pages are laid out with no gap between them, so the paper shows exactly what the screen shows ----
    function printHtml() {
      const s = S(), [W, H] = SIZE(), paged = s.layout !== 'continuous' && s.layout !== 'pageless', keepL = s.layout; if (!paged) s.layout = 'pages'; layout(0); const css = Array.from(document.styleSheets).map((x) => { try { return x.ownerNode && (x.ownerNode.id === 'keydown-js-styles' || /^kd|keydown/i.test(x.ownerNode.id || '')) ? x.ownerNode.textContent : Array.from(x.cssRules).filter((r) => /\.rt-(doc|sheet|fl|print)|@font-face|\.kdx?-|\.rt-table/.test(r.cssText)).map((r) => r.cssText).join('\n'); } catch (q) { return ''; } }).join('\n'), links = Array.from(document.querySelectorAll('link[href*="fonts.googleapis"]')).map((l) => l.outerHTML).join(''), body = stage.outerHTML, rl = rule.textContent; s.layout = keepL; layout();
      const c = mk('div'); c.innerHTML = body; c.firstChild.style.transform = ''; c.querySelectorAll('[contenteditable]').forEach((x) => x.removeAttribute('contenteditable')); return '<!doctype html><html><head><meta charset="utf-8"><title>' + txt(s.title).replace(/[<&]/g, '') + '</title>' + links + '<style>' + css.replace(/<\/style/gi, '') + '\n' + rl + '\n@page{size:' + W / 96 + 'in ' + H / 96 + 'in;margin:0}*,*::before,*::after{box-sizing:border-box}html,body{margin:0;padding:0;background:#fff;-webkit-print-color-adjust:exact;print-color-adjust:exact}.rt-doc-stage{margin:0!important}.rt-sheet{box-shadow:none!important;border-radius:0!important}.kd-pagebreak{visibility:hidden}.rt-doc{overflow:visible!important;background:none!important}</style></head><body class="rt-print"><div class="rt-doc ready' + (s.dark ? ' dark' : '') + (s.plain ? ' plain' : '') + (s.look === 'humidnotes' ? ' hnk' : '') + '" style="--hnk-a:' + accent() + ';' + e.style.cssText.replace(/"/g, "'").replace(/(position|left|top|width|height|transform|display)[^;]*;/g, '') + '">' + c.innerHTML + '</div></body></html>';
    }
    D.printHtml = printHtml;
    function print() { const f = mk('iframe'); f.style.cssText = 'position:fixed;right:0;bottom:0;width:0;height:0;border:0'; f.srcdoc = printHtml(); f.onload = () => { const go = () => { try { f.contentWindow.focus(); f.contentWindow.print(); } catch (x) { toast('This browser did not open the print window.'); } setTimeout(() => f.remove(), 60000); }; (f.contentDocument.fonts ? f.contentDocument.fonts.ready : Promise.resolve()).then(() => setTimeout(go, 80)); }; document.body.appendChild(f); }
    const fname = () => (txt(S().title) || 'document').replace(/[^\p{L}\p{N} _-]+/gu, '').trim().slice(0, 60) || 'document';
    // the accent as a real color: an exported page does not know the app's theme
    const accent = () => txt(S().accent) || getComputedStyle(e).getPropertyValue('--kac').trim() || '#2563eb';
    async function exporter() { if (!window.OmiExport) await new Promise((ok, no) => { const s = mk('script'); s.src = (window.OMI_SUAVE_URL || RADII + 'omicron/apps/suave.js').replace('suave.js', 'export.js'); s.onload = ok; s.onerror = () => no(new Error('The exporter could not be loaded. Check your connection.')); document.head.appendChild(s); }); return window.OmiExport(ed); }
    async function exportAs(k) {
      if (src()) await D.run('mode', 'visual'); flush(); const n2 = fname(), h = ed.innerHTML; if (k === 'pdf' || k === 'print') return print(); if (k === 'kd') return save(n2 + '.kd', D.text); if (k === 'txt') return save(n2 + '.txt', ed.innerText); if (k === 'md') return save(n2 + '.md', D.text.replace(/\{align=\w+\} /g, '').replace(/\{\/?[a-z]+[^}]*\}/g, '').replace(/#[A-Z]{1,3}#([^#\n]*)##?/g, '**$1**')); if (k === 'html') return save(n2 + '.html', printHtml(), 'text/html');
      const X = await exporter(); if (k === 'docx') return save(n2 + '.docx', X.docx(h), 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'); if (k === 'odt') return save(n2 + '.odt', X.odt(h), 'application/vnd.oasis.opendocument.text'); if (k === 'epub') return save(n2 + '.epub', X.epub(n2, h), 'application/epub+zip'); if (k === 'web') return save(n2 + '.zip', X.web(n2, h, (document.getElementById('keydown-js-styles') || {}).textContent || ''), 'application/zip'); if (k === 'svg') return save(n2 + '.svg', X.svg(), 'image/svg+xml'); if (k === 'jpeg') return X.jpeg(((document.getElementById('keydown-js-styles') || {}).textContent || '') + '\n' + Array.from(document.styleSheets).map((q) => { try { return Array.from(q.cssRules).filter((r) => /\.kdx?-|\.rt-table|\.hnk/.test(r.selectorText || '') && r.cssText.length < 4000).map((r) => r.cssText).join('\n'); } catch (z) { return ''; } }).join('\n'), '<div class="rt-doc' + (S().look === 'humidnotes' ? ' hnk' : '') + '" style="--hnk-a:' + accent() + ';--ink:' + getComputedStyle(ed).color + '"><div class="keydown-doc rt-doc-ed" style="position:absolute;inset:0;box-sizing:border-box;' + ('font-family:' + D.ed.style.fontFamily + ';font-size:' + D.ed.style.fontSize + ';line-height:' + D.ed.style.lineHeight + ';color:' + getComputedStyle(ed).color + ';background:' + getComputedStyle(e).getPropertyValue('--page') + ';padding:' + D.ed.style.padding).replace(/"/g, "'") + '"><style>' + rule.textContent.split('#' + ed.id + '>').join('.keydown-doc>') + '.kd-pagebreak{visibility:hidden}</style>' + h + '</div></div>', (b) => (b ? save(n2 + '.jpeg', b) : toast('This browser could not make the picture.'))); toast('There is no export called ' + k + '.');
    }
    D.exporter = exporter;

    // ---- the commands ----
    const setM = (k, v) => { S()[k] = v; paint(id); layout(); stats(); emit(id, 'changed', D.text); saveSoon(); }, cyc = (k) => setM(k, !bool(S()[k]));
    const C = {
      undo: () => (src() ? document.execCommand('undo') : step(-1)), redo: () => (src() ? document.execCommand('redo') : step(1)), cut: () => { if (src()) ta.focus(); else back(); document.execCommand('cut'); changed(); }, copy: () => { if (src()) ta.focus(); else back(); document.execCommand('copy'); }, paste: async () => { try { const t = await navigator.clipboard.readText(); if (t) insert(t); } catch (x) { toast('Press ' + keyName('mod+v') + ' to paste: this browser keeps the clipboard private.'); } }, selectall: () => { if (src()) { ta.focus(); ta.select(); } else { back(); const r = document.createRange(); r.selectNodeContents(ed); setR(r); } },
      exit: () => { if (src()) return; back(); try { window.kdDoc.exitFormatting(ed); } catch (x) { /* nothing to leave */ } }, clear: () => { if (src()) return; const r = back(); if (r.collapsed) { eachLine((l) => l.slice(LEAD.exec(l)[0].length)); return; } if (chosen(r).length > 1) { eachLine((l) => { const m = LEAD.exec(l)[0], d = mk('div'); d.innerHTML = draw(l.slice(m.length)); return d.textContent; }); return; } const t = r.toString(), x = document.createTextNode(t); r.deleteContents(); let a = r.startContainer, top = topOf(a); if (top && top.matches('ul,ol,table,blockquote')) { const q = (a.nodeType === 1 ? a : a.parentElement).closest('li,td,th,blockquote>*'); if (q && ed.contains(q)) top = q; } while (a && a !== top && a.parentNode !== top) a = a.parentNode; if (a && a !== top && a.nodeType === 1) { const q = document.createRange(); q.setStart(r.startContainer, r.startOffset); q.setEndAfter(a); const tail = q.extractContents(); a.after(x, tail); [a, x.nextSibling].forEach((n2) => { if (n2 && n2.nodeType === 1 && !n2.textContent && !n2.querySelector('img')) n2.remove(); }); } else r.insertNode(x); const q = document.createRange(); q.selectNodeContents(x); setR(q); changed('now'); },
      wavy: () => wrapKd('~_', '_~'), wrap: (v) => { const q = txt(v), i = q.indexOf('...'); if (i < 0) wrapKd(q, q); else wrapKd(q.slice(0, i), q.slice(i + 3)); }, chip: (v) => wrapKd('{chip ' + (v || 'cyan pill') + '}', '{/chip}'), highlight: (v) => wrapKd('#' + (v || 'Y') + '#', '##'), bubble: (v) => wrapKd('#' + (v || 'C') + '#', '#'), ink: (v) => wrapKd('#' + (v || 'R') + '(', ')'),
      font: (v) => { needFont(v); styleText('fontFamily', v); }, size: (v) => styleText('fontSize', num(v) + 'px'), color: (v) => styleText('color', v), weight: (v) => styleText('fontWeight', v), bigger: () => C.size(num(D.vals.size || S().size || 16) + 1), smaller: () => C.size(Math.max(6, num(D.vals.size || S().size || 16) - 1)),
      style: block, block: block, align: align, indent: () => indent(1), outdent: () => indent(-1),
      sort: (v) => { if (src()) return; const bs = chosen(back()), t = []; bs.forEach((b) => t.push(...(b.matches('ul,ol') ? Array.from(b.children) : [b]))); if (t.length < 2) { toast('Select the lines to sort first.'); return; } const q = t.slice().sort((a, b) => a.textContent.trim().localeCompare(b.textContent.trim(), undefined, { numeric: true })); if (v === 'za') q.reverse(); const m = mk('span'); t[0].before(m); q.forEach((x) => m.before(x)); m.remove(); changed('now'); },
      case: (v) => { const r = src() ? null : back(), f = (s) => (v === 'upper' ? s.toUpperCase() : v === 'lower' ? s.toLowerCase() : v === 'title' ? s.toLowerCase().replace(/(^|[\s-])\p{L}/gu, (c) => c.toUpperCase()) : s.toLowerCase().replace(/(^\s*|[.!?]\s+)\p{L}/gu, (c) => c.toUpperCase())); if (src()) { const s = plainSel(); document.execCommand('insertText', false, f(s)); return; } const w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT), ts = []; while (w.nextNode()) if (r.intersectsNode(w.currentNode)) ts.push(w.currentNode); ts.forEach((t) => { const a = t === r.startContainer ? r.startOffset : 0, z = t === r.endContainer ? r.endOffset : t.nodeValue.length; t.nodeValue = t.nodeValue.slice(0, a) + f(t.nodeValue.slice(a, z)) + t.nodeValue.slice(z); }); changed('now'); },
      insert: (v) => insert(BLOCKS[v] || un(v), !!BLOCKS[v] && v !== 'lorem'), text: (v) => insert(v), newpage: () => insert('::pagebreak', true), divider: (v) => insert(v ? '::divider{' + v + '}' : '::divider', true), blank: (v) => insert('::blank' + (v ? '{' + v + '}' : ''), true), toc: () => insert(BLOCKS.toc, true), date: () => insert(new Date().toLocaleDateString([], { dateStyle: 'long' })), timestamp: () => insert(new Date().toLocaleString()),
      table: async (v) => { let m = /^(\d+)x(\d+)$/.exec(v || ''); if (!m) { const r = await form('Insert a table', [['c', 'Columns', 'number', 3], ['r', 'Rows', 'number', 3]], 'Insert'); if (!r) return; m = [0, r.c, r.r]; } const c = Math.max(1, Math.min(20, num(m[1]))), q = Math.max(1, Math.min(100, num(m[2]))), row = (s) => '|' + (' ' + s + ' |').repeat(c); insert([row('Title'), row('---')].concat(Array(q).fill(row(' '))).join('\n'), true); },
      picture: async (v) => { if (v) return insert('![Picture](' + v + ')', true); const f = await pick('image/*', 'url'); if (f) insert('![' + f.name.replace(/\.[^.]+$/, '').replace(/[\[\]]/g, '') + '](' + f.text + ')', true); }, webpicture: async () => { const r = await form('Picture from the web', [['u', 'Address (https)', 'url', 'https://'], ['a', 'Description', 'text', '']], 'Insert'); if (r && /^https:\/\//.test(r.u)) insert('![' + r.a + '](' + r.u + ')', true); },
      link: async () => { const s = plainSel(), r = await form('Link', [['t', 'Words', 'text', s], ['u', 'Address', 'text', 'https://']], 'Insert'); if (r && r.u) insert('[' + (r.t || r.u) + '](' + r.u + ')'); }, equation: async (v) => { const r = v && v !== 'inline' ? { t: v, c: true } : await form('Equation', [['t', 'LaTeX, like \\frac{a}{b}', 'text', 'x^2 + y^2 = z^2'], ['c', 'On its own line', 'check', v !== 'inline']], 'Insert'); if (r && r.t) { insert(r.c ? '$$' + r.t + '$$' : '$' + r.t + '$', r.c); try { window.kdMathRefresh && window.kdMathRefresh(ed); } catch (x) { /* drawn later */ } } },
      badge: async () => { const r = await form('Badge', [['t', 'Words', 'text', 'New'], ['c', 'Color', 'select', 'cyan', ['cyan', 'blue', 'green', 'orange', 'red', 'pink', 'purple', 'gray']], ['s', 'Style', 'select', 'soft', ['soft', 'solid', 'outline', 'gel', 'glass']], ['i', 'Icon', 'text', 'star']], 'Insert'); if (r) insert('{badge ' + r.t + ' | ' + r.c + ' | ' + r.s + (r.i ? ' | ' + r.i : '') + '}'); },
      symbols: () => { const g = mk('div', 'rt-sym'), w = win('Symbols', g); SYMBOLS.forEach((c) => g.appendChild(btn('', c, () => { w.close(); insert(c); }))); }, styles: stylesWin, dropcap: () => eachLine((l) => { const m = LEAD.exec(l)[0], r = l.slice(m.length); return /^\{drop\}/.test(r) ? m + r.replace(/\{\/?drop\}/g, '') : r ? m + '{drop}' + r[0] + '{/drop}' + r.slice(1) : l; }),
      templates: () => { const mine = LS.get('templates', {}); listWin('Templates', Object.keys(TEMPLATES).map((t) => ({ icon: 'file', label: t, run: () => insert(TEMPLATES[t], true) })).concat(Object.keys(mine).map((t) => ({ icon: 'star', label: t, note: 'Yours', run: () => insert(mine[t], true) })), [{ icon: 'plus', label: 'Save the selection as a template', run: async () => { const s = range && !range.collapsed ? fragText(range) : D.text, n2 = await ask('Name of the template'); if (n2 && s) { mine[n2] = s; LS.set('templates', mine); toast('Template saved'); } } }])); },
      footnote: async (v) => { const t = v || (await ask('Note')); if (!t) return; const n2 = numField(/\[\^(\d+)\]/g); insert('[^' + n2 + ']'); const q = mk('div'); q.innerHTML = draw('[^' + n2 + ']: ' + t); ed.append(...Array.from(q.childNodes)); up(); changed('now'); },
      caption: async (v) => { const k = v || 'Figure', t = await ask(k + ' caption'); if (t == null) return; const n2 = numField(new RegExp(k + ' (\\d+)\\.', 'g')); insert('{align=center} *' + k + ' ' + n2 + '. ' + t + '*', true); }, captions: () => { const t = (D.text.match(/^.*\*(?:Figure|Table|Equation) \d+\. [^*]*\*$/gm) || []).map((l) => '- ' + l.replace(/^\{align=\w+\} |\*/g, '')); if (t.length) insert('## Figures and tables\n' + t.join('\n'), true); else toast('There are no captions yet.'); },
      crossref: () => listWin('Link to a place in this document', D.headings().map((h) => ({ icon: 'link', label: h.t, note: 'Heading ' + h.n, run: () => insert('[' + h.t + '](#' + h.t.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '-') + ')') })), 'Add a heading first.'),
      addsource: async () => { const r = await form('Source', [['a', 'Author (Last, First)', 'text', ''], ['t', 'Title', 'text', ''], ['y', 'Year', 'text', ''], ['p', 'Publisher or website', 'text', ''], ['u', 'Address', 'text', '']], 'Add'); if (r && (r.a || r.t)) { if (!D.rec) await store(); D.rec.sources.push(r); store(); toast('Source added'); return r; } }, cite: () => listWin('Insert a citation', (((D.rec || {}).sources) || []).map((s) => ({ icon: 'quote', label: s.a + ' (' + s.y + ')', note: s.t, run: () => insert('(' + (s.a.split(',')[0] || s.t) + ', ' + (s.y || 'n.d.') + ')') })).concat([{ icon: 'plus', label: 'New source', run: async () => { const s = await C.addsource(); if (s) insert('(' + (s.a.split(',')[0] || s.t) + ', ' + (s.y || 'n.d.') + ')'); } }])),
      sources: () => listWin('Sources', (((D.rec || {}).sources) || []).map((s, i) => ({ icon: 'trash', label: s.a + ' (' + s.y + '). ' + s.t, note: 'Press to remove', run: () => { D.rec.sources.splice(i, 1); store(); } })).concat([{ icon: 'plus', label: 'New source', run: () => C.addsource() }])), bibliography: (v) => { const k = v || 'apa', l = (((D.rec || {}).sources) || []).slice().sort((a, b) => a.a.localeCompare(b.a)).map((s) => '- ' + (k === 'mla' ? s.a + '. *' + s.t + '*. ' + s.p + ', ' + s.y + '. ' + s.u : k === 'chicago' ? s.a + '. *' + s.t + '*. ' + s.p + ', ' + s.y + '. ' + s.u : s.a + ' (' + (s.y || 'n.d.') + '). *' + s.t + '*. ' + s.p + '. ' + s.u).replace(/\s+/g, ' ').replace(/\. \./g, '.').trim()); if (l.length) insert('::bibliography ' + (k === 'mla' ? 'Works Cited' : 'References') + '\n' + l.join('\n') + '\n::end', true); else toast('Add a source first.'); },
      field: async () => { const f = await ask('Field name', 'name'); if (f) insert('\u00ab' + f + '\u00bb'); }, mailmerge: async () => { if (!/\u00ab[^\u00bb]+\u00bb/.test(D.text)) { toast('Put a merge field in the letter first.'); return; } const f = await pick('.csv,.json,.tsv'); if (!f) return; let rows; if (/\.json$/i.test(f.name)) rows = JSON.parse(f.text); else { const g = E.csvRows(f.text), h = g.shift() || []; rows = g.map((r) => h.reduce((o, k, i) => { o[k.trim()] = r[i] || ''; return o; }, {})); } const t = rows.slice(0, 500).map((r) => D.text.replace(/\u00ab([^\u00bb]+)\u00bb/g, (m, k) => (r[k.trim()] == null ? '' : r[k.trim()]))).join('\n::pagebreak\n'), old = txt(S().title); await C.new(t); S().title = old + ' (merged)'; store(); toast(rows.length + ' letters made'); },
      comment: async (v) => { if (!src() && (!range || range.collapsed)) { toast('Select the words to comment on first.'); return; } const r = range && range.cloneRange(), t = v || (await ask('Comment')); if (!t) return; range = r; wrapKd('{tip yellow|' + t.replace(/[|{}]/g, ' ') + '}', '{/tip}'); }, comments: () => { const m = [...(D.text || '').matchAll(/\{tip [^|}]*\|([^}]*)\}([\s\S]*?)\{\/tip\}/g)]; listWin('Comments', m.map((x) => ({ icon: 'message-square', label: x[1], note: x[2].slice(0, 40), run: () => { search(x[2].replace(/[*_`]/g, '')); hop(1); } })), 'No comments yet.'); }, showcomments: () => cyc('hidecomments'),
      track: () => { D.track = !D.track; toast(D.track ? 'Changes are being tracked' : 'Tracking is off'); }, accept: () => settle(true), reject: () => settle(false), nextchange: () => { const all = Array.from(ed.querySelectorAll('[data-kd-open="{ins}"],[data-kd-open="{del}"]')); if (!all.length) { toast('There are no tracked changes.'); return; } D.ci = ((D.ci == null ? -1 : D.ci) + 1) % all.length; const r = document.createRange(); r.selectNodeContents(all[D.ci]); back(); setR(r); all[D.ci].scrollIntoView({ block: 'center' }); }, markup: (v) => { e.classList.toggle('simple', v === 'simple'); },
      find: () => findBar(false), replace: () => findBar(true), findtext: (v) => { search(txt(v)); hop(1); },
      wordcount: () => { stats(); fileScreen('info'); }, readability: () => { const t = ed.innerText, sn = (t.match(/[^.!?\n]+[.!?]*/g) || []).filter((x) => words(x)), w = Math.max(1, words(t)), sy = (t.toLowerCase().match(/[a-z]+/g) || []).reduce((n2, x) => n2 + Math.max(1, (x.replace(/e$/, '').match(/[aeiouy]+/g) || []).length), 0), f = Math.round(206.835 - 1.015 * (w / Math.max(1, sn.length)) - 84.6 * (sy / w)), g = Math.max(1, Math.round(0.39 * (w / Math.max(1, sn.length)) + 11.8 * (sy / w) - 15.59)), b = mk('div'); b.append(el('h3', '', f >= 80 ? 'Very easy to read' : f >= 60 ? 'Easy to read' : f >= 40 ? 'A bit hard to read' : 'Hard to read'), el('p', '', 'Reading ease ' + f + ', about school grade ' + g + ', ' + Math.max(1, Math.round(w / 230)) + ' min to read.')); const long = sn.map((x) => [words(x), x.trim()]).sort((a, q) => q[0] - a[0]).slice(0, 3); long.forEach((l) => b.appendChild(el('p', 'rt-knote', l[0] + ' words: ' + l[1].slice(0, 160)))); win('Readability', b); },
      goal: async (v) => { const g = v || (await ask('How many words do you want to write?', S().goal || 500)); if (g !== '') setM('goal', num(g)); }, longsentences: () => { D.long = !D.long; marks(); }, autocorrect: () => { LS.set('autocorrect', LS.get('autocorrect', true) ? false : true); },
      readaloud: () => { const sy = window.speechSynthesis; if (!sy) { toast('This browser cannot read aloud.'); return; } if (D.speak) { D.speak = 0; sy.cancel(); return; } const t = (plainSel() || ed.innerText).match(/[^.!?\n]+[.!?]*/g) || [], me = (D.speak = Date.now()); const next = () => { const s = t.shift(); if (!s || D.speak !== me) { D.speak = 0; paintHits('omi-find-on', []); return; } const u = new SpeechSynthesisUtterance(s); u.onend = next; search(s.trim()); paintHits('omi-find', []); if (F.hits[0]) paintHits('omi-find-on', [F.hits[0]]); sy.speak(u); }; next(); },
      unformat: () => { if (src()) return; try { window.kdDoc.unformat(ed); } catch (x) { /* as it was */ } changed('now'); }, reformat: () => { if (src()) return; try { window.kdDoc.reformat(ed); } catch (x) { /* drawn again below */ } changed('now'); setText(D.text); toast('The page is formatted again'); }, ink: (v) => (v ? wrapKd('#' + v + '(', ')') : C.draw()), draw: () => { if (src()) return; if (window.AnnotateInk) window.AnnotateInk.start(ed, { onStop: () => changed('now') }); },
      highlighter: (v) => { D.pen = D.pen === v ? '' : v || ''; e.classList.toggle('pen', !!D.pen); toast(D.pen ? 'Select words to mark them. Esc stops.' : 'The highlighter is off'); },
      mode: (v) => { const to = v === 'source' ? 'source' : v === 'toggle' ? (src() ? 'visual' : 'source') : 'visual'; if (to === S().mode) return; if (to === 'source') { flush(); S().mode = to; ta.value = D.text || ''; D.shown = ta.value; paintSrc(); } else { const t = ta.value; S().mode = to; if (t !== D.shown) setText(t); D.shown = null; } paint(id); emit(id, 'mode', to); refresh(); if (to === 'source') ta.focus({ preventScroll: true }); else layout(); },
      layout: (v) => setM('layout', v), paper: (v) => setM('paper', v), orient: (v) => setM('orient', v), margin: async (v) => { const q = v === 'custom' || !v ? await ask('Margin in pixels (96 is one inch)', S().margin || 96) : v; if (q !== '') setM('margin', num(q)); }, spacing: (v) => setM('spacing', num(v)), zoom: (v) => setM('zoom', v === 'width' ? 'width' : v === 'in' ? Math.min(4, zoomOf() + 0.1) : v === 'out' ? Math.max(0.2, zoomOf() - 0.1) : num(v)), numbers: () => cyc('numbers'), numfmt: (v) => { S().numbers = true; setM('numfmt', v); },
      header: async () => { const r = await form('Header and footer', [['n', 'You can use {page}, {pages}, {title} and {date}.', 'note'], ['h', 'Header', 'text', S().header || ''], ['f', 'Footer', 'text', S().footer || '']], 'Save'); if (r) { S().header = r.h; setM('footer', r.f); } }, watermark: async (v) => { const w = v === 'none' ? '' : v || (await ask('Watermark', S().watermark || 'DRAFT')); setM('watermark', w); }, border: (v) => setM('border', v === 'none' ? '' : v), dark: () => cyc('dark'), plain: () => cyc('plain'), look: (v) => setM('look', v === 'humidnotes' || v === 'keydown' ? v : S().look === 'humidnotes' ? 'keydown' : 'humidnotes'), preview: (v) => { e.dataset.see = v && v !== 'none' ? v : ''; }, codetheme: (v) => { LS.set('code', v); e.dataset.code = v; },
      focus: () => { const on = root.classList.toggle('rt-focus'); e.classList.toggle('focus', on); if (on) toast('Press Esc to leave Focus'); setTimeout(layout, 50); },
      save: () => store('Saved'), rename: async (v) => { const t = v || (await ask('Name of this document', S().title)); if (t) { S().title = t; await store(); paint(id); } }, new: async (t) => { flush(); if (D.rec) await store(); D.rec = null; D.pw = ''; const w = P.nodes.find((q) => q.id === id), base = (w && w.props) || {}; META.forEach((k) => { S()[k] = base[k]; }); S().title = 'Untitled'; S().mode = 'visual'; setText(typeof t === 'string' ? t : '', true); paint(id); await store(); emit(id, 'opened', 'Untitled'); if (!design) back(); },
      openfile: async () => { const f = await pick('.kd,.md,.txt,.html,text/*'); if (!f) return false; let t = f.text; if (/\.html?$/i.test(f.name)) { const q = new DOMParser().parseFromString(t, 'text/html'); q.querySelectorAll('script,style,iframe,object').forEach((x) => x.remove()); t = window.Keydown.toText(q.body); } else { try { const o = window.kdDoc.fromFileText ? window.kdDoc.fromFileText(t) : null; if (typeof o === 'string') t = o; else if (o && typeof o.text === 'string') t = o.text; } catch (x) { /* plain text */ } } await C.new(t); S().title = f.name.replace(/\.[^.]+$/, ''); await store(); paint(id); return true; }, import: () => C.openfile(),
      file: (v) => fileScreen(v || 'home'), library: () => fileScreen('open'), versions: () => fileScreen('versions'), saveversion: async (v) => { const n2 = v || (await ask('Name of this version', 'Version ' + (((D.rec || {}).versions || []).length + 1))); if (!n2) return; if (!D.rec) await store(); flush(); D.rec.versions.push({ at: Date.now(), name: n2, text: D.text, meta: meta() }); if (D.rec.versions.length > 40) D.rec.versions.shift(); await store('Version saved'); },
      export: exportAs, print: () => exportAs('print'), protect: async () => { if (!(window.crypto && crypto.subtle)) { toast('This browser cannot lock documents here.'); return; } const r = await form(D.pw ? 'Change or remove the password' : 'Protect this document', [['n', 'The document is scrambled with this password in this browser. If you forget it, the document cannot be opened again.', 'note'], ['v', 'Password (empty removes it)', 'password', '']], 'Save'); if (r) { D.pw = r.v; await store(D.pw ? 'Protected' : 'Not protected any more'); } },
      shortcuts: () => { const t = mk('table', 'rt-keys'); KEYS.forEach((k) => { const r = mk('tr'), c = mk('td'); c.appendChild(el('kbd', '', keyName(k[0]))); r.append(c, el('td', '', k[2])); t.appendChild(r); }); win('Keyboard shortcuts', t); }, settext: (v) => setText(v)
    };
    // the rest of what a big writing app has
    const bms = () => Array.from((D.text || '').matchAll(/\{mark flag [^}|]*\|([^}]*)\}/g)).map((m) => m[1]);
    Object.assign(C, {
      tooltip: async (v) => { const keep2 = range && range.cloneRange(), r = await form('Note on these words', [['t', 'Note', 'text', ''], ['c', 'Color', 'select', v || 'red', ['red', 'orange', 'yellow', 'green', 'cyan', 'blue', 'purple', 'pink']], ['l', 'Line', 'select', 'dashed', ['dashed', 'dotted', 'wavy', 'solid']]], 'Add'); if (!r || !r.t) return; range = keep2; wrapKd('{tip ' + r.c + ' ' + r.l + '|' + r.t.replace(/[|{}]/g, ' ') + '}', '{/tip}'); },
      bar: (v) => eachLine((l) => { const b = l.replace(/^\{bar [^}]*\} ?/, ''); return v === 'none' ? b : '{bar ' + (v || 'cyan') + '} ' + b; }),
      marginmark: async (v) => { const t = v || (await ask('Words in the margin', 'Important')); if (t) eachLine((l, i) => (i ? l : '{mark text red|' + t.replace(/[|{}]/g, ' ') + '} ' + l.replace(/^\{mark [^}]*\} ?/, ''))); },
      bookmark: async (v) => { const t = v || (await ask('Name of this place')); if (!t) return; eachLine((l, i) => (i ? l : '{mark flag cyan|' + t.replace(/[|{}]/g, ' ') + '} ' + l)); toast('Bookmark added'); },
      bookmarks: () => listWin('Bookmarks', bms().map((t) => ({ icon: 'bookmark', label: t, run: () => { const q = Array.from(ed.querySelectorAll('[data-kd-src^="{mark flag"]')).map((x) => topOf(x)).find((x) => x && x.querySelector('[data-kd-src]').dataset.kdSrc.includes('|' + t + '}')); if (q) q.scrollIntoView({ block: 'center', behavior: 'smooth' }); } })), 'No bookmarks yet.'),
      quickparts: () => { const mine = LS.get('parts', {}); listWin('Quick parts', Object.keys(mine).map((t) => ({ icon: 'quote', label: t, note: mine[t].slice(0, 40), run: () => insert(mine[t]) })).concat([{ icon: 'plus', label: 'Save the selected text as a quick part', run: async () => { const s = range && !range.collapsed ? fragText(range) : ''; if (!s) { toast('Select some text first.'); return; } const n2 = await ask('Name', s.slice(0, 24)); if (n2) { mine[n2] = s; LS.set('parts', mine); toast('Quick part saved'); } } }].concat(Object.keys(mine).length ? [{ icon: 'trash', label: 'Remove them all', run: () => LS.set('parts', {}) }] : []))); },
      attach: async () => { const f = await pick('', 'url'); if (!f) return; if (f.size > 3e6) { toast('Files up to 3 MB fit inside a document.'); return; } insert('![' + f.name.replace(/[\[\]]/g, '') + '](' + f.text + ')', true); },
      overlay: async () => { const f = await pick('image/*', 'url'); if (!f) return; const y = Math.round(scroll.scrollTop / zoomOf()) + 120; S().floats = (Array.isArray(S().floats) ? S().floats : []).concat([{ src: f.text, name: f.name, x: 120, y: y, w: 260 }]); floats(); saveSoon(); },
      emoji: () => { const b = mk('div', 'rt-emo'), cv = mk('canvas'), g = cv.getContext('2d'), col = mk('input'), sz = mk('input'); cv.width = cv.height = 256; col.type = 'color'; col.value = '#f59e0b'; sz.type = 'range'; sz.min = 4; sz.max = 48; sz.value = 18; let on = false; const pt2 = (ev) => { const q = cv.getBoundingClientRect(); return [(ev.clientX - q.left) / q.width * 256, (ev.clientY - q.top) / q.height * 256]; }; cv.addEventListener('pointerdown', (ev) => { on = true; cv.setPointerCapture(ev.pointerId); g.lineCap = g.lineJoin = 'round'; g.strokeStyle = col.value; g.lineWidth = +sz.value; g.beginPath(); g.moveTo(...pt2(ev)); g.lineTo(...pt2(ev)); g.stroke(); }); cv.addEventListener('pointermove', (ev) => { if (on) { g.lineTo(...pt2(ev)); g.stroke(); } }); cv.addEventListener('pointerup', () => { on = false; }); const row = mk('div', 'r'); row.append(col, sz, btn('rt-kbtn', 'Clear', () => g.clearRect(0, 0, 256, 256))); b.append(cv, row); const w = win('Draw an emoji', b, { buttons: [{ label: 'Put it in the text', main: true, run: () => { const s = mk('canvas'); s.width = s.height = 64; s.getContext('2d').drawImage(cv, 0, 0, 64, 64); back(); const r = window.getSelection().getRangeAt(0), im = mk('img'); im.src = s.toDataURL('image/png'); im.alt = 'emoji'; im.style.cssText = 'width:1.3em;height:1.3em;vertical-align:-.25em'; r.insertNode(im); const q = document.createRange(); q.setStartAfter(im); q.collapse(true); setR(q); changed('now'); } }] }); },
      recall: () => { const b = mk('div', 'rt-pal'), q = mk('input'), l = mk('div', 'rt-pal-l'), w = win('Recall any Keydown', b, { cls: 'wide' }); q.placeholder = 'Search what Keydown can do, like chart, wavy or footnote'; b.append(q, l); let all = []; const go = () => { const s = q.value.trim().toLowerCase().split(/\s+/).filter(Boolean); l.textContent = ''; all.filter((x) => s.every((t) => x.s.includes(t))).slice(0, 80).forEach((x) => { const p2 = btn('rt-pi', '', () => { w.close(); if (x.close) wrapKd(x.open, x.close); else insert(x.code, /^::|\n/.test(x.code)); }); p2.append(el('span', 'l', x.name), el('em', '', x.code.split('\n')[0].slice(0, 60))); l.appendChild(p2); }); if (!l.firstChild) l.appendChild(el('p', 'rt-knote', all.length ? 'Nothing matches that.' : 'Loading...')); }; window.kdDoc.styleCategories().forEach((c) => c.styles.forEach((x) => { if (x.open) all.push({ name: c.name + ': ' + x.label, open: x.open, close: x.close, code: x.open + 'words' + x.close, s: (c.name + ' ' + x.label + ' ' + x.open).toLowerCase() }); })); Object.keys(BLOCKS).forEach((k) => all.push({ name: k[0].toUpperCase() + k.slice(1) + ' block', code: BLOCKS[k], s: (k + ' block ' + BLOCKS[k]).toLowerCase() })); TAGS.forEach((t) => all.push({ name: 'Text effect: ' + t, open: '{' + t + '}', close: '{/' + t + '}', code: '{' + t + '}words{/' + t + '}', s: 'text effect ' + t })); q.addEventListener('input', go); go(); q.focus(); },
      refs: () => { C.reformat(); toast('Contents and links are up to date'); }, updatetoc: () => C.refs(), marks: () => { const m = [...(D.text || '').matchAll(/#([A-Z]{1,3})[#(:]([^#)\n]{1,80})/g)]; listWin('All marks', m.map((x) => ({ icon: 'highlighter', label: x[2], note: x[1], run: () => { search(x[2]); hop(1); } })), 'Nothing is marked yet.'); },
      newpen: async () => { const r = await form('New highlighter', [['n', 'Name', 'text', 'My pen'], ['k', 'Kind', 'select', 'Highlight', ['Highlight', 'Ink', 'Gel']], ['c', 'Color', 'select', 'Y', [['Y', 'Yellow'], ['O', 'Orange'], ['R', 'Red'], ['PK', 'Pink'], ['PR', 'Purple'], ['B', 'Blue'], ['C', 'Cyan'], ['G', 'Green']]]], 'Save'); if (!r) return; const o = LS.get('pens', []); o.push([r.n, r.k === 'Ink' ? '#' + r.c + '(...)' : r.k === 'Gel' ? '#' + r.c + '#...#' : '#' + r.c + '#...##']); LS.set('pens', o); C.highlighter(o[o.length - 1][1]); }, pens: () => listWin('My highlighters', LS.get('pens', []).map((q) => ({ icon: 'highlighter', label: q[0], run: () => C.highlighter(q[1]) })).concat([{ icon: 'plus', label: 'New highlighter', run: () => C.newpen() }])),
      printpreview: () => { D.pp = !D.pp; e.classList.toggle('pp', D.pp); layout(); }, scene: async () => { const u = await ask('Address of a 3D scene (.zr, .glb or .gltf)', 'https://'); if (u && /^https?:/.test(u)) insert('::scene 3D scene\n' + u + '\n::end', true); }, helpdeck: () => { const b = mk('div'); [['Write', 'Click the page and type. The Write tab has fonts, lists and styles.'], ['Commands', 'Press ' + keyName('mod+k') + ' and type what you want, like table or heading.'], ['Visual and Source', 'The switch at the bottom shows the page or its Keydown text.'], ['Your documents', 'Press the logo. Everything is saved by itself in this browser.'], ['Take it with you', 'Press the logo, then Export, for Word, PDF and more.']].forEach((x) => b.append(el('h3', '', x[0]), el('p', '', x[1]))); win('Help', b); }
    });
    const KEYS = [['mod+b', 'bold', 'Bold'], ['mod+i', 'italic', 'Italic'], ['mod+u', 'underline', 'Underline'], ['mod+shift+x', 'strike', 'Strikethrough'], ['mod+z', 'undo', 'Undo'], ['mod+shift+z', 'redo', 'Redo'], ['mod+y', 'redo', 'Redo'], ['mod+f', 'find', 'Find'], ['mod+h', 'replace', 'Find and replace'], ['mod+s', 'save', 'Save'], ['mod+p', 'print', 'Print'], ['mod+k', 'palette', 'Jump to any command'], ['mod+enter', 'newpage', 'New page'], ['mod+shift+e', 'exit', 'Leave the formatting'], ['mod+alt+1', 'style:h1', 'Heading 1'], ['mod+alt+2', 'style:h2', 'Heading 2'], ['mod+alt+3', 'style:h3', 'Heading 3'], ['mod+alt+0', 'style:p', 'Normal text'], ['mod+j', 'styles', 'Keydown styles'], ['mod+shift+m', 'comment', 'Comment'], ['mod+shift+s', 'mode:toggle', 'Visual or Source']];
    D.cmds = Object.keys(C).concat(Object.keys(PAIR), TAGS);
    D.run = (a, v) => {
      if (!D.ready && a !== 'settext') return needEngine().then(() => D.run(a, v)); last = D;
      if (PAIR[a]) { const q = PAIR[a]; if (src()) return wrapSrc(Array.isArray(q) ? q[0] : q, Array.isArray(q) ? q[1] : q); if (a === 'code') { const r = back(); let c = r.startContainer; while (c && c !== ed && c.nodeName !== 'CODE') c = c.parentNode; if (c && c !== ed) { unwrap(c); return changed('now'); } return wrapKd('`', '`'); } back(); try { document.execCommand('styleWithCSS', false, false); } catch (x) { /* old browser */ } document.execCommand(a === 'strike' ? 'strikeThrough' : a); keep(); changed(); look(); return; }
      if (C[a]) return C[a](v); if (TAGS.includes(a)) return wrapKd('{' + a + '}', '{/' + a + '}'); if (BLOCKS[a]) return insert(BLOCKS[a], true); return undefined;
    };
    D.isOn = (a, v) => { const s = S(); if (v === '') { if (['dark', 'plain', 'numbers'].includes(a)) return bool(s[a]); if (a === 'look') return s.look === 'humidnotes'; if (a === 'track') return !!D.track; if (a === 'printpreview') return !!D.pp; if (a === 'readaloud') return !!D.speak; if (a === 'longsentences') return !!D.long; if (a === 'autocorrect') return LS.get('autocorrect', true); if (a === 'showcomments') return !bool(s.hidecomments); if (a === 'focus') return e.classList.contains('focus'); return D.on.has(a); } if (a === 'mode') return (s.mode || 'visual') === v; if (a === 'look') return (s.look || 'keydown') === v; if (a === 'zoom') return String(s.zoom || 1) === v; if (a === 'highlighter') return D.pen === v; if (a === 'preview') return (e.dataset.see || 'none') === v; if (a === 'layout') return (s.layout || 'pages') === v; if (['paper', 'orient', 'margin', 'spacing', 'numfmt', 'border'].includes(a)) return String(s[a] || (a === 'paper' ? 'letter' : a === 'orient' ? 'portrait' : a === 'margin' ? 96 : '')) === v; return D.on.has(a + ':' + v); };
    D.value = (k) => (k === 'zoom' ? String(Math.round(zoomOf() * 100) / 100) : k === 'paper' || k === 'layout' ? txt(S()[k]) : D.vals[k] != null ? D.vals[k] : k === 'font' ? txt(S().font) : k === 'size' ? String(num(S().size) || 16) : k === 'weight' ? '400' : '');
    // what the caret is standing in: this lights up the ribbon
    function look() {
      if (src() || !range) { D.on = new Set(); return; } const on = new Set(), v = {}; let x = range.startContainer; if (x.nodeType === 1 && x.childNodes[range.startOffset]) x = x.childNodes[range.startOffset]; const top = topOf(x), m = { B: 'bold', STRONG: 'bold', I: 'italic', EM: 'italic', U: 'underline', S: 'strike', STRIKE: 'strike', DEL: 'strike', CODE: 'code', SUB: 'sub', SUP: 'sup', UL: 'style:bullets', BLOCKQUOTE: 'style:quote' }; const el0 = x.nodeType === 1 ? x : x.parentElement; let y = x;
      while (y && y !== ed) { if (y.nodeType === 1) { if (m[y.nodeName]) on.add(m[y.nodeName]); if (/^H[1-6]$/.test(y.nodeName)) on.add('style:h' + y.nodeName[1]); if (y.dataset.kdOpen) on.add(y.dataset.kdOpen.replace(/[{}]/g, '').split(/[ |]/)[0]); } y = y.parentNode; } if (on.has('code') && el0.closest('pre')) on.delete('code'); if (on.has('italic') && el0.closest('blockquote') && !el0.closest('i,em')) on.delete('italic');
      if (top && top.nodeType === 1) { on.add('align:' + (top.style.textAlign || 'left')); if (!Array.from(on).some((q) => /^style:/.test(q))) on.add(/^\d+[.)] /.test(top.textContent) ? 'style:numbers' : 'style:p'); } try { ['bold', 'italic', 'underline'].forEach((q) => { if (range.collapsed && document.activeElement === ed && !/^h/.test(top ? top.nodeName.toLowerCase() : '')) { if (document.queryCommandState(q)) on.add(q); else on.delete(q); } }); } catch (q) { /* fine */ }
      if (el0 && ed.contains(el0)) { const cs = getComputedStyle(el0); v.font = cs.fontFamily.split(',')[0].replace(/["']/g, '').trim(); v.size = String(Math.round(parseFloat(cs.fontSize))); v.weight = cs.fontWeight; } D.on = on; D.vals = v; const s = S(); s.selected = range.toString(); s.block = Array.from(on).filter((q) => /^style:/.test(q)).map((q) => q.slice(6))[0] || ''; refresh();
    }
    function marks() { if (!D.long) { paintHits('omi-long', []); return; } const M = mapText(), rs = []; const rx = /[^.!?\n]+[.!?]*/g; let m; while ((m = rx.exec(M.s))) if (words(m[0]) > 25) rs.push(rangeOf(M, m.index, m.index + m[0].length)); paintHits('omi-long', rs); toast(rs.length === 1 ? '1 long sentence' : rs.length + ' long sentences'); }

    // ---- listening to the page ----
    ed.addEventListener('beforeinput', (ev) => { if (ev.inputType === 'historyUndo' || ev.inputType === 'historyRedo') { ev.preventDefault(); step(ev.inputType === 'historyUndo' ? -1 : 1); return; } if (/^format(Bold|Italic|Underline)$/.test(ev.inputType)) { ev.preventDefault(); return; } tracked(ev); if (ev.defaultPrevented || ev.inputType !== 'insertText' || !/^[\s.,!?;:]$/.test(ev.data || '') || !LS.get('autocorrect', true)) return; const s = window.getSelection(), t = s.anchorNode; if (!t || t.nodeType !== 3 || !s.isCollapsed || (t.parentElement && t.parentElement.closest('code,pre'))) return; const m = /(\S+)$/.exec(t.nodeValue.slice(0, s.anchorOffset)); if (!m) return; const low = m[1].toLowerCase(), f = Object.prototype.hasOwnProperty.call(FIXES, low) ? FIXES[low] : null; if (!f || f === m[1]) return; const fix = /^[A-Z]/.test(m[1]) && /^[a-z]/.test(f) ? f[0].toUpperCase() + f.slice(1) : f, a = s.anchorOffset - m[1].length; t.nodeValue = t.nodeValue.slice(0, a) + fix + t.nodeValue.slice(s.anchorOffset); const r = document.createRange(); r.setStart(t, a + fix.length); r.collapse(true); setR(r); });
    ed.addEventListener('input', () => { keep(); changed(); });
    ed.addEventListener('keydown', (ev) => {
      keep();
      if (ev.key === 'Escape' && D.pen) { C.highlighter(D.pen); return; } if (ev.key === 'Tab' && !ev.target.closest('table') && !(range && topOf(range.startContainer) && topOf(range.startContainer).matches('table'))) { ev.preventDefault(); indent(ev.shiftKey ? -1 : 1); return; }
      // a numbered line goes on by itself, and an empty one ends the list
      if (ev.key === 'Enter' && !ev.shiftKey && !ev.isComposing && range && range.collapsed) { const b = topOf(range.startContainer), m = b && b.nodeName === 'DIV' && /^(\d+)([.)])[ \u00a0](.*)$/.exec(b.textContent); if (m) { ev.preventDefault(); ev.stopImmediatePropagation(); if (!m[3].trim()) { b.textContent = ''; b.appendChild(mk('br')); caretIn(b, false); } else { const t = range.cloneRange(); t.setEnd(b, b.childNodes.length); const f = t.extractContents(), d = mk('div'); d.append(document.createTextNode(+m[1] + 1 + m[2] + '\u00a0'), f); b.after(d); const r = document.createRange(); r.setStart(d.firstChild, d.firstChild.nodeValue.length); r.collapse(true); setR(r); } changed(); } }
    }, true);
    ed.addEventListener('mouseup', () => { if (D.pen) setTimeout(() => { keep(); if (range && !range.collapsed) { const p = D.pen, i = p.indexOf('...'); wrapKd(i < 0 ? p : p.slice(0, i), i < 0 ? p : p.slice(i + 3)); const r = range.cloneRange(); r.collapse(false); setR(r); } }, 0); });
    ed.addEventListener('click', (ev) => { const a = ev.target.closest('a[href]'); if (!a) { if (ev.target.closest('.kd-tick,[contenteditable=false]')) changed(); return; } const h = a.getAttribute('href'); if (h[0] === '#' && !/^#fn/.test(h)) { ev.preventDefault(); const i = D.headings().findIndex((q) => '#' + q.t.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '-') === h); if (i >= 0) D.goHeading(i); } else if ((ev.metaKey || ev.ctrlKey) && /^https?:/.test(h)) { ev.preventDefault(); window.open(h, '_blank', 'noopener'); } });
    if (!design) {
      hook(document, 'selectionchange', () => { const s = window.getSelection(); if (s.rangeCount && ed.contains(s.anchorNode)) { keep(); clearTimeout(D.lt); D.lt = setTimeout(() => { look(); emit(id, 'selected', S().selected); }, 40); } });
      hook(document, 'keydown', (ev) => { if (last !== D && Object.keys(DOCS).length > 1) return; if (ev.key === 'Escape' && e.classList.contains('focus')) { C.focus(); return; } const inside = e.contains(ev.target) || !/^(INPUT|TEXTAREA|SELECT)$/.test(ev.target.tagName); if (!inside || wins.length || root.querySelector(':scope > .rt-file')) return; if (src() && /^(z|y)$/i.test(ev.key)) return; const k = KEYS.find((q) => keyHit(ev, q[0])); if (k) { ev.preventDefault(); ev.stopPropagation(); command(k[1], id); } }, true);
      hook(window, 'beforeunload', () => { if (ct) flush(); if (st) store(); }); if (window.ResizeObserver) { const ro = new ResizeObserver(() => { if (S().zoom === 'width') pageSoon(); }); ro.observe(scroll); }
    }
    D.seed = txt(S().text).length + ':' + txt(S().text).slice(0, 80) + txt(S().text).slice(-40);
    needEngine().then(async () => {
      if (!state[id]) return; window.Keydown.injectStyles && window.Keydown.injectStyles(document); D.ready = true; ed.classList.add('keydown-doc');
      if (!design) { D.api = window.Keydown.editor(ed, { value: '', spellcheck: S().spell !== false }); const lastId = S().autosave === false ? null : LS.get('last', null), o = lastId ? await LIB.get(lastId) : null; if (!(o && o.seed === D.seed && (await openRec(lastId)))) { setText(S().text, true); } } else { ed.removeAttribute('contenteditable'); setText(S().text, true); }
      e.classList.add('ready'); paint(id); layout(); if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => { if (state[id]) layout(); }); emit(id, 'ready');
    }).catch((x) => { ed.textContent = x.message; });
    return e;
  }
  function paintDoc(id, p, e) {
    const D = DOCS[id]; if (!D) return; e.className = 'rt-doc' + (D.ready ? ' ready' : '') + (p.mode === 'source' ? ' source' : '') + (p.dark ? ' dark' : '') + (p.plain ? ' plain' : '') + (p.look === 'humidnotes' ? ' hnk' : '') + (p.hidecomments ? ' nocom' : '') + (e.classList.contains('focus') ? ' focus' : '') + (e.classList.contains('simple') ? ' simple' : '') + (D.pp ? ' pp' : '') + (e.classList.contains('pen') ? ' pen' : '') + (p.readonly ? ' ro' : ''); e.dataset.code = LS.get('code', p.code || 'carbon');
    if (p.accent) e.style.setProperty('--hnk-a', p.accent); else e.style.removeProperty('--hnk-a');
    needFont(p.font); e.style.setProperty('--desk', p.desk || 'var(--kdeep)'); e.style.setProperty('--page', p.dark ? '#17191d' : p.page || '#ffffff'); e.style.setProperty('--ink', p.dark ? '#e6e7e9' : p.ink || '#334155'); D.ed.style.fontFamily = '"' + String(p.font || 'JetBrains Mono').replace(/["\\]/g, '') + '", system-ui, sans-serif'; D.ed.style.fontSize = (num(p.size) || 16) + 'px'; D.ed.style.lineHeight = String(num(p.spacing) || 1.7); D.ed.dataset.hint = txt(p.placeholder); D.ed.spellcheck = p.spell !== false; if (D.ready && !design) D.ed.contentEditable = p.readonly ? 'false' : 'true';
    if (D.ready && txt(p.text) !== D.text) D.setText(p.text); else if (D.ready) { clearTimeout(D.lay); D.lay = setTimeout(() => { if (state[id]) DOCS[id] && D.relay(); }, 0); }
  }

  const K = {
    THEMES: THEMES, theme: 'carbon', setTheme: theme, command: command, toast: toast, ask: ask, confirm: confirmBox, form: form, win: win, pick: pick, save: save, copy: copyText, lib: LIB, docs: DOCS, openMenu: openMenu, refresh: refresh, popup: popup, parseMenu: parseMenu, keyHit: keyHit, answer: '', file: null, item: '', arg: '',
    TYPES: { document: 1, ribbon: 1, tabs: 1, menu: 1, outline: 1 },
    build: (n) => (n.type === 'document' ? buildDoc(n) : n.type === 'menu' ? (MENUS[n.id] = n.id, null) : mk('div', 'rt-' + n.type)),
    paint: (n, p, e) => { if (n.type === 'document') paintDoc(n.id, p, e); else if (n.type === 'ribbon') paintRibbon(n.id, p, e); else if (n.type === 'tabs') paintTabs(n.id, p, e); else if (n.type === 'outline') { OUTS[n.id] = 1; e.__key = null; drawOutline(n.id); } },
    isOn: isOn, gone: (id) => { [DOCS, RIBS, TABS, OUTS, MENUS].forEach((m) => { delete m[id]; }); }, docFor: docFor
  };
  theme(design ? (P.theme || 'paper') : LS.get('theme', P.theme || 'paper'), false);
  if (!design) {
    hook(document, 'pointerdown', (e) => { if (openPop && !openPop.contains(e.target)) closePop(); Object.keys(RIBS).forEach((id) => { const r = RIBS[id], q = els[id]; if (q && r.open && state[id].tray !== 'docked' && !q.contains(e.target) && !e.target.closest('.rt-pop, .rt-win')) { const d = e.target.closest('.rt-doc'); if (!d) { r.open = false; drawTray(id); } } }); });
    hook(document, 'keydown', (e) => { if (e.key === 'Escape') { if (openPop) { closePop(); e.preventDefault(); } else if (wins.length) { e.preventDefault(); wins[wins.length - 1].close(); } } }, true);
    hook(document, 'contextmenu', (e) => { Object.keys(MENUS).forEach((id) => { const p = state[id]; if (!p || p.trigger !== 'right click') return; const t = p.attach ? els[idByName(p.attach)] : root; if (t && t.contains(e.target)) { e.preventDefault(); openMenu(id, { x: e.clientX, y: e.clientY }); } }); });
    hook(document, 'click', (e) => { Object.keys(MENUS).forEach((id) => { const p = state[id]; if (!p || p.trigger !== 'click' || !p.attach) return; const t = els[idByName(p.attach)]; if (t && t.contains(e.target)) openMenu(id); }); });
  }
  return K;
}
if (typeof window !== 'undefined') window.OmiKit = OmiKit;

/* Omicron App Builder: the runtime. RT(project, rootElement, options) draws the nodes of an app and runs their block scripts. It is self-contained on purpose
   (no outside names), because the editor's preview and the downloaded HTML file both run exactly this function. */
function RT(P, root, opt) {
  'use strict';
  opt = opt || {};
  const NODES = {}, state = {}, els = {}, vars = JSON.parse(JSON.stringify(P.vars || {})), timers = {}, stacks = [];
  const MOD = { mlist: 1, mgrid: 1, mpad: 1, maspect: 1, msize: 1, mpos: 1 }, MODS = {};
  P.nodes.forEach((n) => { NODES[n.id] = n; state[n.id] = JSON.parse(JSON.stringify(n.props || {})); if (MOD[n.type] && n.parent) (MODS[n.parent] = MODS[n.parent] || []).push({ t: n.type, p: state[n.id] }); });
  const modp = (id, t) => { const m = (MODS[id] || []).find((x) => x.t === t); return m ? m.p : null; };
  const optNum = (v) => { if (v === '' || v == null) return null; const x = parseFloat(v); return isFinite(x) ? x : null; };
  // Scale (a share of the parent) plus Offset (pixels): "50% + 20px"
  const dim = (s, o) => { s = Math.round(num(s) * 10000) / 100; o = num(o); return s ? 'calc(' + s + '% + ' + o + 'px)' : o + 'px'; };
  const dpos = (s, o, lo, hi) => { let x = dim(s, o); if (lo != null && hi != null) x = 'clamp(' + lo + 'px, ' + x + ', ' + hi + 'px)'; else if (lo != null) x = 'max(' + lo + 'px, ' + x + ')'; else if (hi != null) x = 'min(' + hi + 'px, ' + x + ')'; return x; };
  // how a container places its children: free (Scale + Offset), or flow (a row/column), or grid. A ListLayout or GridLayout inside it wins; old projects have no "free" so they flow like before.
  function arrange(id) { const p = state[id] || {}, g = modp(id, 'mgrid'), l = modp(id, 'mlist'); if (g) return { mode: 'grid', m: g }; if (l) return { mode: 'flow', dir: l.dir, gap: l.gap, align: l.align, justify: l.justify }; if (p.free === true) return { mode: 'free' }; return { mode: 'flow', dir: p.dir, gap: p.gap, align: p.align, justify: p.justify }; }
  let alive = true, sigVal = null;
  const ROOT = P.nodes.find((n) => n.type === 'screen') || P.nodes[0];
  // Values: numbers, text, true/false (1 = true, 0 = false, and back), lists, and Offset Values ({ __ofs, s: scale 0..1, o: pixels }).
  const isOfs = (v) => !!v && typeof v === 'object' && v.__ofs === true;
  const isVec = (v) => !!v && typeof v === 'object' && v.__vec === true;
  const mkVec = (x, y) => ({ __vec: true, x: x, y: y });
  const mkOfs = (s, o) => ({ __ofs: true, s: s || 0, o: o || 0 });
  const num = (v) => { if (v === true) return 1; if (v == null || v === false) return 0; if (isVec(v)) return v.x; if (isOfs(v)) return v.o; if (Array.isArray(v)) return v.length; if (typeof v === 'string') { const t = v.trim().toLowerCase(); if (t === 'true') return 1; if (t === 'false') return 0; } const x = parseFloat(v); return isFinite(x) ? x : 0; };
  const bool = (v) => { if (v == null) return false; if (typeof v === 'boolean') return v; if (typeof v === 'number') return v !== 0 && !isNaN(v); if (Array.isArray(v)) return v.length > 0; if (isOfs(v)) return !!(v.s || v.o); const t = String(v).trim().toLowerCase(); return !(t === '' || t === '0' || t === 'false'); };
  const txt = (v) => (v == null ? '' : Array.isArray(v) ? v.map(txt).join(', ') : isVec(v) ? v.x + ', ' + v.y : isOfs(v) ? Math.round(v.s * 10000) / 100 + '% + ' + v.o + 'px' : String(v));
  const asOfs = (v) => (isOfs(v) ? { xs: v.s, xo: v.o } : { xs: 0, xo: num(v) });
  const idOf = (ref, owner) => (ref === 'this' || ref == null ? owner : ref);
  // ---------- drawing ----------
  const mk = (tag, cls) => { const e = document.createElement(tag); if (cls) e.className = cls; return e; };
  // ---------- real HTML elements (heading, paragraph, link, list, table, image, video, audio, embed, select, textarea, radio, progress, divider, code) ----------
  const HTMLT = { heading: 1, paragraph: 1, link: 1, list: 1, table: 1, codeblock: 1, himage: 1, video: 1, audio: 1, embed: 1, htmlblock: 1, divider: 1, progress: 1, select: 1, textarea: 1, radio: 1 };
  const URL_OK = /^(https?:\/\/|mailto:|tel:|#)/i, HTTPS = /^https?:\/\//i, IMG_OK = /^(https?:\/\/|data:image\/(png|jpe?g|gif|webp|svg\+xml)[;,])/i;
  const TAGS = ' a abbr b blockquote br code dd del details div dl dt em h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strong sub summary sup table tbody td tfoot th thead tr u ul ', DROP = ' script style iframe object embed noscript template svg math link meta base form input button select textarea option audio video ';
  // a safe copy of some HTML: only these tags, only these attributes, only safe web addresses (so a shared app can never run code through an HTML block)
  function cleanInto(src, into) {
    const doc = new DOMParser().parseFromString('<!doctype html><body>' + src, 'text/html');
    const walk = (from, to) => { Array.from(from.childNodes).forEach((c) => {
      if (c.nodeType === 3) { to.appendChild(document.createTextNode(c.nodeValue)); return; }
      if (c.nodeType !== 1) return; const tag = c.tagName.toLowerCase();
      if (DROP.indexOf(' ' + tag + ' ') >= 0) return;
      if (TAGS.indexOf(' ' + tag + ' ') < 0) { walk(c, to); return; }
      const ne = document.createElement(tag);
      if (tag === 'a') { const h = c.getAttribute('href') || ''; if (URL_OK.test(h.trim())) { ne.setAttribute('href', h.trim()); if (HTTPS.test(h.trim())) { ne.target = '_blank'; ne.rel = 'noopener noreferrer'; } } }
      if (tag === 'img') { const s = c.getAttribute('src') || ''; if (IMG_OK.test(s.trim())) ne.setAttribute('src', s.trim()); ne.alt = c.getAttribute('alt') || ''; ['width', 'height'].forEach((k) => { const v = parseInt(c.getAttribute(k), 10); if (v > 0 && v < 4000) ne.setAttribute(k, v); }); }
      if (tag === 'td' || tag === 'th') ['colspan', 'rowspan'].forEach((k) => { const v = parseInt(c.getAttribute(k), 10); if (v > 0 && v < 100) ne.setAttribute(k, v); });
      if (c.getAttribute('title')) ne.title = c.getAttribute('title');
      walk(c, ne); to.appendChild(ne);
    }); };
    walk(doc.body, into);
  }
  const lines = (v) => txt(v).split(/\r?\n/).filter((l) => l.trim() !== '');
  function csvRows(v) { return txt(v).split(/\r?\n/).filter((l) => l.trim() !== '').map((l) => { const out = []; let cur = '', q = false; for (let i = 0; i < l.length; i++) { const c = l[i]; if (q) { if (c === '"' && l[i + 1] === '"') { cur += '"'; i++; } else if (c === '"') q = false; else cur += c; } else if (c === '"') q = true; else if (c === ',') { out.push(cur); cur = ''; } else cur += c; } out.push(cur); return out; }); }
  function buildHtml(n) {
    const t = n.type, p = state[n.id] || {}; let e;
    const ck = () => emit(n.id, 'clicked');
    if (t === 'heading') { e = mk('h' + Math.min(6, Math.max(1, Math.floor(num(p.level)) || 1)), 'rt-h'); e.addEventListener('click', ck); }
    else if (t === 'paragraph') { e = mk('p', 'rt-p'); e.addEventListener('click', ck); }
    else if (t === 'link') { e = mk('a', 'rt-a'); e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'list') { e = mk(p.ordered ? 'ol' : 'ul', 'rt-list'); e.addEventListener('click', ck); }
    else if (t === 'table') e = mk('table', 'rt-table');
    else if (t === 'codeblock') { e = mk('pre', 'rt-code'); }
    else if (t === 'himage') { e = mk('img', 'rt-img'); e.addEventListener('click', ck); }
    else if (t === 'video') e = mk('video', 'rt-media');
    else if (t === 'audio') e = mk('audio', 'rt-media');
    else if (t === 'embed') { e = mk('iframe', 'rt-embed'); e.setAttribute('sandbox', 'allow-scripts allow-forms allow-popups allow-presentation'); e.setAttribute('referrerpolicy', 'no-referrer'); e.loading = 'lazy'; }
    else if (t === 'htmlblock') e = mk('div', 'rt-htmlblock');
    else if (t === 'divider') e = mk('hr', 'rt-hr');
    else if (t === 'progress') e = mk('progress', 'rt-progress');
    else if (t === 'select') { e = mk('select', 'rt-select'); e.addEventListener('change', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); }
    else if (t === 'textarea') { e = mk('textarea', 'rt-textarea'); e.addEventListener('input', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); }
    else if (t === 'radio') e = mk('div', 'rt-radio');
    return e;
  }
  function paintHtml(id, n, p, e) {
    const t = n.type, col = p.color || '';
    if (t === 'heading') { const lv = Math.min(6, Math.max(1, Math.floor(num(p.level)) || 1)); if (e.tagName.toLowerCase() !== 'h' + lv) { const ne = buildHtml(n); e.replaceWith(ne); els[id] = ne; ne.dataset.nid = id; e = ne; } e.textContent = txt(p.text); e.style.color = col; e.style.textAlign = p.align || 'left'; }
    else if (t === 'paragraph') { e.textContent = txt(p.text); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; e.style.textAlign = p.align || 'left'; }
    else if (t === 'link') { e.textContent = txt(p.text); const h = txt(p.href).trim(); if (URL_OK.test(h)) { e.setAttribute('href', h); if (p.newtab !== false && HTTPS.test(h)) { e.target = '_blank'; e.rel = 'noopener noreferrer'; } else { e.removeAttribute('target'); } } else e.removeAttribute('href'); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'list') { const want = p.ordered ? 'OL' : 'UL'; if (e.tagName !== want) { const ne = buildHtml(n); e.replaceWith(ne); els[id] = ne; ne.dataset.nid = id; e = ne; } e.textContent = ''; lines(p.items).forEach((l) => { const li = mk('li'); li.textContent = l; e.appendChild(li); }); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'table') { const rows = csvRows(p.data); e.textContent = ''; rows.forEach((r, i) => { const hd = p.header !== false && i === 0, tr = mk('tr'); if (p.striped !== false && !hd && i % 2 === 0) tr.className = 'alt'; r.forEach((c) => { const cell = mk(hd ? 'th' : 'td'); cell.textContent = c; tr.appendChild(cell); }); const sec = hd ? (e.tHead || e.createTHead()) : (e.tBodies[0] || e.appendChild(mk('tbody'))); sec.appendChild(tr); }); e.style.fontSize = num(p.size || 15) + 'px'; e.style.color = col; }
    else if (t === 'codeblock') { e.textContent = ''; const c = mk('code'); c.textContent = txt(p.text); e.appendChild(c); e.style.fontSize = num(p.size || 14) + 'px'; e.style.color = col; e.style.background = p.bg || ''; }
    else if (t === 'himage') { const u = txt(p.src).trim(); if (IMG_OK.test(u)) e.setAttribute('src', u); else e.removeAttribute('src'); e.alt = txt(p.alt); e.style.objectFit = p.fit || 'contain'; e.style.borderRadius = num(p.radius) + 'px'; }
    else if (t === 'video' || t === 'audio') { const u = txt(p.src).trim(); if (HTTPS.test(u)) { if (e.getAttribute('src') !== u) e.setAttribute('src', u); } else e.removeAttribute('src'); e.controls = p.controls !== false; e.loop = !!p.loop; if (t === 'video') e.muted = !!p.muted; }
    else if (t === 'embed') { const u = txt(p.src).trim(); if (HTTPS.test(u)) { if (e.getAttribute('src') !== u && !opt.design) e.setAttribute('src', u); } else e.removeAttribute('src'); e.title = txt(p.title); }
    else if (t === 'htmlblock') { e.textContent = ''; cleanInto(txt(p.html), e); e.style.fontSize = num(p.size || 16) + 'px'; e.style.color = col; }
    else if (t === 'divider') { e.style.borderColor = col; e.style.background = col; }
    else if (t === 'progress') { e.max = Math.max(1, num(p.max == null ? 100 : p.max)); e.value = Math.max(0, num(p.value)); }
    else if (t === 'select') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-select' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); const opts = lines(p.options); e.textContent = ''; opts.forEach((o) => { const bar = o.indexOf('|'), op = mk('option'); op.textContent = bar >= 0 ? o.slice(0, bar) : o; op.value = bar >= 0 ? o.slice(bar + 1) : o; e.appendChild(op); }); e.value = txt(p.value);  e.style.background = p.bg || ''; e.style.color = p.color || ''; e.style.borderColor = p.bg && !p.istyle ? 'color-mix(in srgb, ' + p.bg + ' 72%, ' + (p.color || '#8a8f98') + ')' : ''; }
    else if (t === 'textarea') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-textarea' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); e.placeholder = txt(p.placeholder); if (e.value !== txt(p.value)) e.value = txt(p.value);  e.style.background = p.bg || ''; e.style.color = p.color || ''; e.style.borderColor = p.bg && !p.istyle ? 'color-mix(in srgb, ' + p.bg + ' 72%, ' + (p.color || '#8a8f98') + ')' : ''; }
    else if (t === 'radio') { const opts = lines(p.options), cur = txt(p.value); e.textContent = ''; opts.forEach((o) => { const lab = mk('label'), r = mk('input'); r.type = 'radio'; r.name = 'omi-r-' + id; r.value = o; r.checked = o === cur; r.addEventListener('change', () => { state[id].value = o; emit(id, 'changed', o); }); const sp = mk('span'); sp.textContent = o; lab.append(r, sp); e.appendChild(lab); }); e.style.color = col; }
    return e;
  }
  // ---------- canvas: a drawing canvas (pen + eraser) or a text canvas (Keydown) ----------
  const cvs = {};
  function cvRedraw(st) {
    const c = st.cv; if (!c) return; const w = st.el.clientWidth, h = st.el.clientHeight; if (!w || !h) return;
    const dpr = Math.min(2, window.devicePixelRatio || 1); if (c.width !== Math.round(w * dpr) || c.height !== Math.round(h * dpr)) { c.width = Math.round(w * dpr); c.height = Math.round(h * dpr); c.style.width = w + 'px'; c.style.height = h + 'px'; }
    const g = c.getContext('2d'); g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, w, h); g.lineCap = 'round'; g.lineJoin = 'round';
    st.strokes.forEach((s) => {
      g.globalCompositeOperation = s.e ? 'destination-out' : 'source-over'; g.strokeStyle = s.c; g.fillStyle = s.c; g.lineWidth = s.w;
      if (s.pts.length === 1) { g.beginPath(); g.arc(s.pts[0][0], s.pts[0][1], s.w / 2, 0, 7); g.fill(); return; }
      g.beginPath(); s.pts.forEach((q, i) => (i ? g.lineTo(q[0], q[1]) : g.moveTo(q[0], q[1]))); g.stroke();
    });
    g.globalCompositeOperation = 'source-over';
  }
  // ---------- the text canvas editor: the page you see is the page you edit, and only the piece your caret touches "breaks open" into its Keydown marks ----------
  const KTOK = /\[\[[^\[\]\n]+\]\]|`[^`\n]+`|\*\*[^*\n]+\*\*|__[^_\n]+__|~~[^~\n]+~~|~_[^\n]+?_~|-_[^\n]+?_-|(?<![*\w])\*[^*\s][^*\n]*\*(?!\*)|%[a-z]+\.[A-Za-z0-9]+\([^)\n]*\)|#[A-Z]{1,3}\.[a-z]+\([^)\n]*\)|#[A-Z]{1,3}\([^)\n]*\)|#[A-Z]{1,3}#[^#\n]*#[#_~=\]\-]?|\[[^\]\n]+\]\([^)\n]+\)|\{badge[^}\n]*\}/g;
  const KNOT = /^\s*(```|~~~|::|\||@@|\$\$|\{[a-z]|<|---|===|\+\+\+|\[\[)|^ {4,}\S|^\t/;
  const kEsc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  function kLine(l) {
    let m;
    if (KNOT.test(l)) return { t: 'raw', mk: '', c: l };
    if ((m = /^(#{1,6}=? )(.*)$/.exec(l))) return { t: 'h' + m[1].replace(/[^#]/g, '').length, mk: m[1], c: m[2] };
    if ((m = /^(-# )(.*)$/.exec(l))) return { t: 'sub', mk: m[1], c: m[2] };
    if ((m = /^(\s*[*+\-.~=] )(.*)$/.exec(l))) return { t: 'li', mk: m[1], c: m[2] };
    if ((m = /^((?:!>|\?>|>>|%>|>) ?)(.*)$/.exec(l))) return { t: 'q', mk: m[1], c: m[2] };
    return { t: 'p', mk: '', c: l };
  }
  function kTokens(text) {
    const out = []; let m; KTOK.lastIndex = 0;
    const KD = window.kdDoc, LT = window.KdLite;
    while ((m = KTOK.exec(text))) {
      let html = '';
      try { if (KD && KD.inlineHtml && LT) { const d = new DOMParser().parseFromString('<!doctype html><body>' + KD.inlineHtml(m[0]), 'text/html'); LT.clean(d.body); html = d.body.innerHTML; } } catch (e) { html = ''; }
      if (html && html.indexOf('<') >= 0 && html !== kEsc(m[0])) out.push({ s: m.index, e: m.index + m[0].length, raw: m[0], html: html });
      else KTOK.lastIndex = m.index + 1;
    }
    return out;
  }
  function kSig(value, c, d) {
    if (d == null || d < c) d = c;
    let pos = 0, out = []; const lines = value.split('\n');
    for (let k = 0; k < lines.length; k++) {
      if (d >= pos && c <= pos + lines[k].length) {
        const info = kLine(lines[k]), base = pos + info.mk.length;
        const ts = info.t === 'raw' ? [] : kTokens(info.c).filter((x) => d >= base + x.s && c <= base + x.e);
        out.push(k + ':' + (ts.length ? ts.map((x) => x.s).join(',') : -1));
      }
      pos += lines[k].length + 1;
    }
    return out.join('|');
  }
  function kRender(root, value, caret, end) {
    if (end == null || end < caret) end = caret;
    root.textContent = ''; let pos = 0;
    const all = value.split('\n');
    all.forEach((ln, li) => {
      const div = document.createElement('div'), info = kLine(ln), on = caret != null && end >= pos && caret <= pos + ln.length, base = pos + info.mk.length;
      div.className = 'vl vl-' + info.t + (on ? ' on' : '');
      if (info.t === 'q') { const qm = info.mk.trim(); div.className += ' ' + ({ '!>': 'vq-bang', '?>': 'vq-ask', '>>': 'vq-pull', '%>': 'vq-grad' }[qm] || 'vq-plain'); }
      if (info.t === 'raw' && /^\s*\|/.test(ln)) { const sep = /^\s*\|[\s:|-]+\|?\s*$/.test(ln) && /-/.test(ln); div.className += ' vl-tbl' + (sep ? ' vl-tsep' : ''); const nx = all[li + 1] || '', isTbl = (t) => /^\s*\|/.test(t); if (!sep && /^\s*\|[\s:|-]+\|?\s*$/.test(nx) && /-/.test(nx)) div.className += ' vl-th'; if (!isTbl(nx)) div.className += ' vl-tend'; }
      if (info.mk) {
        const mkr = document.createElement('span');
        if (on) { mkr.className = 'vm on'; mkr.textContent = info.mk; } else { mkr.className = 'vm'; mkr.contentEditable = 'false'; mkr.dataset.raw = info.mk; if (info.t === 'li') mkr.textContent = { '-': '\u2013', '*': '\u2022', '+': '+', '.': '\u25CB', '~': '\u25C6', '=': '=' }[info.mk.trim()] || '\u2022'; }
        div.append(mkr);
      }
      let at = 0, cc = info.c, base2 = base;
      const bx = !on && info.t === 'li' ? /^\[([ xX])\] /.exec(info.c) : null;
      if (bx) { const tk0 = document.createElement('span'); tk0.className = 'vtick' + (bx[1] === ' ' ? '' : ' done'); tk0.contentEditable = 'false'; tk0.dataset.raw = bx[0]; tk0.setAttribute('role', 'checkbox'); tk0.setAttribute('aria-checked', bx[1] === ' ' ? 'false' : 'true'); div.append(tk0); cc = info.c.slice(4); base2 = base + 4; if (bx[1] !== ' ') div.classList.add('vl-done'); div.classList.add('vl-todo'); } else if (!on && info.t === 'li' && /^\[[ xX]\] /.test(info.c)) div.classList.add('vl-todo');
      (info.t === 'raw' ? [] : kTokens(cc)).forEach((tk) => {
        if (tk.s > at) div.append(document.createTextNode(cc.slice(at, tk.s)));
        const sp = document.createElement('span'), touch = on && end >= base2 + tk.s && caret <= base2 + tk.e;
        if (touch) { sp.className = 'vt on'; sp.textContent = tk.raw; } else { sp.className = 'vt'; sp.contentEditable = 'false'; sp.dataset.raw = tk.raw; sp.innerHTML = tk.html; }
        div.append(sp); at = tk.e;
      });
      if (at < cc.length) div.append(document.createTextNode(cc.slice(at)));
      if (!ln) div.append(document.createElement('br'));
      root.append(div); pos += ln.length + 1;
    });
  }
  const kText = (n) => (n.nodeType === 3 ? n.nodeValue : n.nodeType !== 1 || n.nodeName === 'BR' ? '' : n.dataset && n.dataset.raw != null ? n.dataset.raw : Array.from(n.childNodes).map(kText).join(''));
  const kSerial = (root) => Array.from(root.childNodes).map(kText).join('\n');
  function kRawPos(root, node, off) {
    let pos = 0; const kids = Array.from(root.childNodes);
    if (node === root) { for (let k = 0; k < off && k < kids.length; k++) pos += kText(kids[k]).length + 1; return pos; }
    for (let k = 0; k < kids.length; k++) {
      const ln = kids[k];
      if (ln === node || ln.contains(node)) {
        let n = 0, done = false;
        (function walk(x) {
          if (done) return;
          if (x === node) { if (x.nodeType === 3) n += off; else for (let q = 0; q < off; q++) n += kText(x.childNodes[q]).length; done = true; return; }
          if (x.nodeType === 3) { n += x.nodeValue.length; return; }
          if (x.dataset && x.dataset.raw != null) { n += x.dataset.raw.length; if (x.contains(node)) done = true; return; }
          x.childNodes.forEach(walk);
        })(ln);
        return pos + n;
      }
      pos += kText(ln).length + 1;
    }
    return pos;
  }
  function kPoint(root, off) {
    const kids = Array.from(root.childNodes); let pos = 0;
    for (let k = 0; k < kids.length; k++) {
      const ln = kids[k], len = kText(ln).length;
      if (off <= pos + len || k === kids.length - 1) {
        const col = Math.max(0, Math.min(len, off - pos)); let acc = 0, hit = null;
        (function walk(x) {
          if (hit) return;
          if (x.nodeType === 3) { const L = x.nodeValue.length; if (col <= acc + L) hit = [x, col - acc]; else acc += L; return; }
          if (x.nodeType !== 1 || x.nodeName === 'BR') return;
          if (x.dataset && x.dataset.raw != null) { const R2 = x.dataset.raw.length, par = x.parentNode, ix = Array.prototype.indexOf.call(par.childNodes, x); if (col <= acc) hit = [par, ix]; else if (col <= acc + R2) hit = [par, ix + 1]; else acc += R2; return; }
          x.childNodes.forEach(walk);
        })(ln);
        return hit || [ln, ln.childNodes.length && ln.lastChild.nodeName !== 'BR' ? ln.childNodes.length : 0];
      }
      pos += len + 1;
    }
    return [root, 0];
  }
  // one editor per text canvas: its text is a plain string (r.value); the formatted look is only drawn from it
  function mkRich(id, st) {
    const root = mk('div', 'rt-cv-edit rt-cv-rich'); root.contentEditable = 'true'; root.spellcheck = false; root.setAttribute('role', 'textbox'); root.setAttribute('aria-multiline', 'true'); root.style.display = 'none';
    const r = { root: root, value: '', last: [0, 0], sig: '', composing: false, hist: [], hi: -1 }; root.__rich = r;
    const setSel = (a, b) => { const s = window.getSelection(), g = document.createRange(), p = kPoint(root, a), q = b == null || b === a ? p : kPoint(root, b); g.setStart(p[0], p[1]); g.setEnd(q[0], q[1]); s.removeAllRanges(); s.addRange(g); r.last = [Math.min(a, b == null ? a : b), Math.max(a, b == null ? a : b)]; };
    const getSel = () => { const s = window.getSelection(); if (s.rangeCount && root.contains(s.anchorNode) && root.contains(s.focusNode)) { const a = kRawPos(root, s.anchorNode, s.anchorOffset), b = kRawPos(root, s.focusNode, s.focusOffset); r.last = [Math.min(a, b), Math.max(a, b)]; } return r.last; };
    const draw = (c, keep) => { kRender(root, r.value, c); r.sig = kSig(r.value, c); if (keep !== false && document.activeElement === root) setSel(c); else r.last = [c, c]; };
    const put = (value, c, hist) => {
      r.value = value; draw(c);
      if (hist !== false) { r.hist.length = r.hi + 1; r.hist.push({ v: value, c: c }); r.hi = r.hist.length - 1; if (r.hist.length > 200) { r.hist.shift(); r.hi--; } }
      if (state[id]) { state[id].text = value; emit(id, 'changed', value); }
    };
    r.set = (value, c) => { r.value = value; draw(c == null ? value.length : c); r.hist = [{ v: value, c: r.last[0] }]; r.hi = 0; };
    root.addEventListener('input', () => { if (prog || r.composing) return; const sl = getSel(); put(kSerial(root), sl[1]); });
    root.addEventListener('compositionstart', () => { r.composing = true; });
    root.addEventListener('compositionend', () => { r.composing = false; const sl = getSel(); put(kSerial(root), sl[1]); });
    const insertAt = (ins, a, b) => put(r.value.slice(0, a) + ins + r.value.slice(b), a + ins.length);
    const undo = (d) => { const k = r.hi + d; if (k < 0 || k >= r.hist.length) return; r.hi = k; const h = r.hist[k]; put(h.v, h.c, false); };
    root.addEventListener('beforeinput', (e) => {
      if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
        e.preventDefault(); const sl = getSel(), v = r.value, ls = v.lastIndexOf('\n', sl[0] - 1) + 1; let le = v.indexOf('\n', sl[0]); if (le < 0) le = v.length;
        const info = kLine(v.slice(ls, le)); let ins = '\n';
        if (info.t === 'li' || info.t === 'q') {
          if (!info.c.trim() && sl[0] >= ls + info.mk.length) { put(v.slice(0, ls) + v.slice(le), ls); return; }
          ins = '\n' + info.mk + (/^\[[ xX]\] /.test(info.c) ? '[ ] ' : '');
        }
        insertAt(ins, sl[0], sl[1]);
      } else if (e.inputType === 'historyUndo') { e.preventDefault(); undo(-1); } else if (e.inputType === 'historyRedo') { e.preventDefault(); undo(1); }
    });
    root.addEventListener('paste', (e) => { e.preventDefault(); const t = (e.clipboardData || window.clipboardData).getData('text/plain').replace(/\r\n?/g, '\n'), sl = getSel(); if (t) insertAt(t, sl[0], sl[1]); });
    root.addEventListener('drop', (e) => e.preventDefault());
    root.addEventListener('keydown', (e) => {
      if (e.isComposing) return; const mod = e.metaKey || e.ctrlKey, k = e.key.toLowerCase();
      if ((k === 'arrowup' || k === 'arrowdown') && !mod && !e.altKey && !e.shiftKey) { e.preventDefault(); vMove(k === 'arrowdown' ? 1 : -1); return; }   // up and down follow the rows you SEE, not the logical lines
      if (k !== 'shift' && k !== 'control' && k !== 'alt' && k !== 'meta') r.gx = null;
      if (mod && !e.altKey && (k === 'b' || k === 'i')) { e.preventDefault(); caretWrap(root, k === 'b' ? '**' : '*', k === 'b' ? '**' : '*'); }
      else if (mod && k === 'z') { e.preventDefault(); undo(e.shiftKey ? 1 : -1); } else if (mod && k === 'y') { e.preventDefault(); undo(1); }
      else if (e.key === 'Escape') { e.preventDefault(); root.blur(); }
    });
    // Up and Down move one visual row and keep the column you started from (the browser's own move jumps by logical lines once pieces open and close)
    const vMove = (dir) => {
      const sel = window.getSelection(); if (!sel.rangeCount || !root.contains(sel.focusNode)) return;
      const cur = getSel()[1], rg = sel.getRangeAt(0).cloneRange(); rg.collapse(dir < 0);
      let rc = Array.from(rg.getClientRects()).filter((q) => q.height)[0];
      if (!rc) { const nd = sel.focusNode, el = nd.nodeType === 1 ? nd : nd.parentNode; rc = el.getBoundingClientRect(); }
      if (r.gx == null) r.gx = rc.left;
      const box = root.getBoundingClientRect(), cs = getComputedStyle(root), fs = parseFloat(cs.fontSize) || 16, lh = Math.max(rc.height, parseFloat(cs.lineHeight) || fs * 1.5);
      const at = (y) => { let n = null, o = 0; if (document.caretPositionFromPoint) { const q = document.caretPositionFromPoint(r.gx, y); if (q) { n = q.offsetNode; o = q.offset; } } else if (document.caretRangeFromPoint) { const q = document.caretRangeFromPoint(r.gx, y); if (q) { n = q.startContainer; o = q.startOffset; } } return n && root.contains(n) ? kRawPos(root, n, o) : null; };
      let to = null;
      for (let t = 0; t < 4 && to == null; t++) {
        const y = dir > 0 ? rc.bottom + lh * (0.55 + t * 0.5) : rc.top - lh * (0.55 + t * 0.5);
        if (y < box.top || y > box.bottom) break;
        const q = at(y); if (q != null && q !== cur) to = q;
      }
      if (to == null) to = dir > 0 ? r.value.length : 0;   // no row beyond: the very end or start
      setSel(to);
      const nr = window.getSelection().rangeCount ? Array.from(window.getSelection().getRangeAt(0).getClientRects())[0] : null;
      if (nr) { if (nr.bottom > box.bottom - 4) root.scrollTop += nr.bottom - box.bottom + lh; else if (nr.top < box.top + 4) root.scrollTop -= box.top - nr.top + lh; }
    };
    // a click on a closed piece breaks it open with the caret inside it (it used to select the whole piece instead)
    root.addEventListener('mousedown', () => { r.gx = null; });
    root.addEventListener('click', (e) => {
      const tick = e.target.closest && e.target.closest('.vtick');
      if (tick && root.contains(tick) && !r.composing) { const par = tick.parentNode, a = kRawPos(root, par, Array.prototype.indexOf.call(par.childNodes, tick)), v = r.value; if (/^\[[ xX]\]/.test(v.slice(a, a + 3))) { const sl = getSel(); put(v.slice(0, a + 1) + (v[a + 1] === ' ' ? 'x' : ' ') + v.slice(a + 2), sl[1]); } return; }
      const t = e.target.closest && e.target.closest('.vt:not(.on)'); if (!t || !root.contains(t) || r.composing) return;
      const raw = t.dataset.raw || '', par = t.parentNode, a = kRawPos(root, par, Array.prototype.indexOf.call(par.childNodes, t)), rc = t.getBoundingClientRect();
      const f = rc.width ? Math.max(0, Math.min(1, (e.clientX - rc.left) / rc.width)) : 1, c = a + Math.max(0, Math.min(raw.length, Math.round(f * raw.length)));
      root.focus(); r.sig = kSig(r.value, c); kRender(root, r.value, c); setSel(c);
    });
    // moving the caret decides which piece is open
    const onSel = () => {
      if (!alive) { document.removeEventListener('selectionchange', onSel); return; }
      if (r.composing || document.activeElement !== root) return; const sl = getSel();
      const sig = kSig(r.value, sl[0], sl[1]); if (sig === r.sig) return; r.sig = sig; kRender(root, r.value, sl[0], sl[1]); setSel(sl[0], sl[1]);
    };
    document.addEventListener('selectionchange', onSel);
    // the same members a text box has, so every caret block and user.caret.* works on it
    Object.defineProperties(root, {
      tagName: { value: 'TEXTAREA' }, value: { get: () => r.value },
      selectionStart: { get: () => getSel()[0] }, selectionEnd: { get: () => getSel()[1] },
      setSelectionRange: { value: (a, b) => { setSel(a, b); if (b == null || b === a) { const sg = kSig(r.value, a); if (sg !== r.sig) { r.sig = sg; kRender(root, r.value, a); setSel(a); } } } },
      setRangeText: { value: (s, a, b, mode) => { const sl = getSel(); a = a == null ? sl[0] : a; b = b == null ? sl[1] : b; const v = r.value.slice(0, a) + s + r.value.slice(b); put(v, mode === 'start' ? a : a + s.length); if (mode === 'select') setSel(a, a + s.length); } }
    });
    return r;
  }
  function cvText(id, p, st) {
    const v = st.view, key = txt(p.text);
    v.className = 'rt-cv-view' + (p.headers === 'styled' ? '' : ' rt-cv-plain');
    v.style.padding = num(p.pad) + 'px'; v.style.fontSize = num(p.size || 17) + 'px'; v.style.color = p.color || '#eef1fb';
    if (st.rich) { const rr = st.rich.root; rr.style.fontSize = v.style.fontSize; rr.style.color = v.style.color; rr.style.padding = v.style.padding; if (st.rich.value !== key) st.rich.set(key, document.activeElement === rr ? st.rich.last[1] : undefined); }
    if (st.key === key || (st.rich && st.rich.root.style.display !== 'none' && st.key)) return;
    const tok = (st.tok = (st.tok || 0) + 1);
    if (window.KdLite) {
      st.key = key;
      window.KdLite.render(txt(p.text)).then((node) => { if (!alive || st.tok !== tok || !st.view) return; node.querySelectorAll('[data-kd-fix]').forEach((x) => { x.style.removeProperty('color'); x.removeAttribute('data-kd-fix'); }); v.textContent = ''; v.appendChild(node); }).catch(() => { });
    } else {
      needKd(true); v.textContent = txt(p.text);
      if (!st.poll) st.poll = setInterval(() => { if (!alive) clearInterval(st.poll); else if (window.KdLite) { clearInterval(st.poll); st.poll = 0; st.key = null; paint(id); } }, 150);
    }
  }
  // Vadivam icons: window.PHV_ALL holds the line drawings (the editor loads the whole set, an exported app carries only the icons it uses)
  const vSvg = (name, s, w) => { const set = window.PHV_ALL || {}, inner = set[String(name == null ? '' : name).trim().toLowerCase()] || ''; return '<svg width="' + s + '" height="' + s + '" style="pointer-events:none;width:' + s + 'px;height:' + s + 'px;max-width:none" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + w + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + inner + '</svg>'; };
  function paintCanvas(id, p, e) {
    const st = cvs[id] || (cvs[id] = { strokes: [], el: e }), mode = p.mode === 'text' ? 'text' : 'draw';
    e.className = 'rt-canvas rt-cv-' + mode + (mode === 'text' && p.look !== 'classic' ? ' rt-cv-hn' : ''); if (mode === 'text') { e.style.setProperty('--hn', p.accent || '#5eead4'); e.style.setProperty('--hn-ink', '#0b1020'); } e.style.background = mode === 'text' ? p.tbg || '#1b2033' : p.bg || '#ffffff'; e.style.borderRadius = num(p.radius) + 'px';
    if (st.mode !== mode) {
      st.mode = mode; e.textContent = ''; st.cv = st.view = st.rich = null; st.key = null;
      if (mode === 'draw') {
        const c = (st.cv = mk('canvas')); e.appendChild(c);
        if (opt.design) e.dataset.hint = 'Drawing canvas';
        else {
          const pos = (ev) => { const r = c.getBoundingClientRect(); return [(ev.clientX - r.left) * (st.el.clientWidth / (r.width || 1)), (ev.clientY - r.top) * (st.el.clientHeight / (r.height || 1))]; };
          c.addEventListener('pointerdown', (ev) => { const q = state[id]; if (q.canDraw === false || ev.button) return; ev.preventDefault(); c.setPointerCapture(ev.pointerId); st.cur = { c: q.pen || '#1b2033', w: Math.max(1, num(q.penSize) || 4), e: q.tool === 'eraser', pts: [pos(ev)] }; if (st.cur.e) st.cur.w *= 3; st.strokes.push(st.cur); cvRedraw(st); });
          c.addEventListener('pointermove', (ev) => { if (!st.cur) return; st.cur.pts.push(pos(ev)); cvRedraw(st); });
          const up = () => { if (!st.cur) return; st.cur = null; emit(id, 'drawn'); };
          c.addEventListener('pointerup', up); c.addEventListener('pointercancel', up);
        }
        if (window.ResizeObserver) { st.ro = new ResizeObserver(() => cvRedraw(st)); st.ro.observe(e); }
      } else {
        delete e.dataset.hint; if (st.ro) { st.ro.disconnect(); st.ro = null; }
        const v = (st.view = mk('div', 'rt-cv-view')); e.appendChild(v);
      }
    }
    if (mode === 'text' && p.editable && !st.rich && !opt.design) {
      const rc = (st.rich = mkRich(id, st)), ro = rc.root; e.appendChild(ro);
      const v = st.view; v.addEventListener('click', () => { if (state[id].editable === false) return; rc.set(txt(state[id].text)); ro.style.display = 'block'; v.style.visibility = 'hidden'; ro.focus(); rc.root.dispatchEvent(new Event('focus')); const n = rc.value.length; const g = document.createRange(), q = kPoint(ro, n); g.setStart(q[0], q[1]); g.collapse(true); const s = window.getSelection(); s.removeAllRanges(); s.addRange(g); rc.last = [n, n]; });
      ro.addEventListener('blur', () => { ro.style.display = 'none'; v.style.visibility = ''; st.key = null; paint(id); });
    }
    if (mode === 'text') e.style.cursor = p.editable && !opt.design ? 'text' : '';
    if (mode === 'draw') { e.style.touchAction = 'none'; e.style.cursor = p.canDraw === false || opt.design ? '' : 'crosshair'; cvRedraw(st); } else cvText(id, p, st);
  }
  function cvCall(id, m) {
    const st = cvs[id], p = state[id]; if (!st) return;
    if (p.mode === 'text') { if (m === 'clear') setProp(id, 'text', ''); return; }
    if (m === 'clear') st.strokes.length = 0; else if (m === 'undo') st.strokes.pop(); cvRedraw(st);
  }
  // ---------- the app kit (documents, ribbons, menus, tabs, outlines, windows, files): see kit.js ----------
  let KIT = null; const mouseC = { x: 0, y: 0 };
  // live text: {{Page.words}} shows a property of an object and {{score}} shows a variable, and both stay up to date
  const LIVE = /\{\{\s*([A-Za-z_][\w -]*?)\s*(?:\.\s*(\w+)\s*)?\}\}/g;
  const live = (s) => (typeof s !== 'string' || s.indexOf('{{') < 0 ? s : s.replace(LIVE, (m, a, b) => { if (b) { const id = idByName(a); return id && state[id] ? txt(state[id][b]) : m; } return a in vars ? txt(vars[a]) : m; }));
  const LIVEP = ['text', 'value', 'title', 'html', 'items'];
  function relive() { if (!root) return; P.nodes.forEach((n) => { const p = state[n.id]; if (!p || !els[n.id] || n.type === 'document') return; let k = ''; LIVEP.forEach((q) => { if (typeof p[q] === 'string' && p[q].indexOf('{{') >= 0) k += live(p[q]) + '\u0001'; }); if (k && els[n.id].__live !== k) { els[n.id].__live = k; paint(n.id); } }); }
  function build(n, parentEl) {
    let e;
    const t = n.type;
    if (t === 'screen' || t === 'box' || t === 'scroll' || t === 'dialog') e = mk('div', 'rt-box');
    else if (KIT && KIT.TYPES[t]) e = KIT.build(n);
    else if (t === 'label') e = mk('div', 'rt-label');
    else if (t === 'button') { e = mk('button', 'rt-button'); e.type = 'button'; e.addEventListener('mousedown', (ev) => ev.preventDefault()); e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'input') { e = mk('input', 'rt-input'); e.addEventListener('input', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); e.addEventListener('keydown', (k) => { if (k.key === 'Enter') emit(n.id, 'submitted', e.value); }); }
    else if (t === 'checkbox') { e = mk('label', 'rt-check'); const c = mk('input'); c.type = 'checkbox'; const s = mk('span'); e.append(c, s); c.addEventListener('change', () => { state[n.id].checked = c.checked; emit(n.id, 'toggled', c.checked); }); }
    else if (t === 'slider') { e = mk('input', 'rt-slider'); e.type = 'range'; e.addEventListener('input', () => { state[n.id].value = num(e.value); emit(n.id, 'changed', num(e.value)); }); }
    else if (t === 'picture') { e = mk('div', 'rt-picture'); }
    else if (t === 'vicon') { e = mk('div', 'rt-vicon'); }
    else if (t === 'orb') { e = mk('button', 'rt-orb'); e.type = 'button'; e.addEventListener('mousedown', (ev) => ev.preventDefault()); e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'canvas') e = mk('div', 'rt-canvas');
    else if (HTMLT[t]) e = buildHtml(n);
    else e = null;          // a timer or a Suave script is not drawn
    els[n.id] = e;
    if (e) { e.dataset.nid = n.id; (parentEl || root).appendChild(e); }
    return e;
  }
  function place(n, e, p) {
    const pa = n.parent && NODES[n.parent] ? arrange(n.parent) : { mode: 'flow' }, free = pa.mode === 'free' || (p.unrestrained === true && !!n.parent), sz = p.dim, ps = p.pos || {}, an = p.anchor || { x: 0, y: 0 }, rot = num(p.rot);
    e.style.position = free ? 'absolute' : '';
    e.style.alignSelf = !free && p.selfAlign ? AL[p.selfAlign] || '' : '';
    const so = !free && p.selfAlign && p.selfOfs ? p.selfOfs : null; e.style.marginLeft = so && so.x ? so.x + 'px' : ''; e.style.marginTop = so && so.y ? so.y + 'px' : '';
    if (sz) { e.style.width = dim(sz.xs, sz.xo); e.style.height = dim(sz.ys, sz.yo); e.style.flexShrink = '0'; } else if (free) { e.style.width = 'auto'; e.style.height = 'auto'; }
    const asp = modp(n.id, 'maspect'); if (asp && num(asp.ratio) > 0) { e.style.aspectRatio = String(num(asp.ratio)); if (sz) e.style.height = 'auto'; }
    const sc = modp(n.id, 'msize'); if (sc) { e.style.minWidth = num(sc.minW) > 0 ? num(sc.minW) + 'px' : ''; e.style.minHeight = num(sc.minH) > 0 ? num(sc.minH) + 'px' : ''; e.style.maxWidth = num(sc.maxW) > 0 ? num(sc.maxW) + 'px' : ''; e.style.maxHeight = num(sc.maxH) > 0 ? num(sc.maxH) + 'px' : ''; }
    const pc = modp(n.id, 'mpos') || {};
    if (free) { e.style.left = dpos(ps.xs, ps.xo, optNum(pc.minX), optNum(pc.maxX)); e.style.top = dpos(ps.ys, ps.yo, optNum(pc.minY), optNum(pc.maxY)); } else { e.style.left = ''; e.style.top = ''; }
    const tf = []; if (free && (an.x || an.y)) tf.push('translate(' + -an.x * 100 + '%, ' + -an.y * 100 + '%)'); if (rot) tf.push('rotate(' + rot + 'deg)');
    e.style.transform = tf.join(' '); e.style.transformOrigin = free ? an.x * 100 + '% ' + an.y * 100 + '%' : '';
    { const bl = Math.max(0, Math.min(60, num(p.blur) || 0)); e.style.backdropFilter = e.style.webkitBackdropFilter = bl ? 'blur(' + bl + 'px)' : ''; }
    e.style.opacity = p.opacity == null || p.opacity === '' ? '' : Math.max(0, Math.min(1, num(p.opacity)));
  }
  const AL = { start: 'flex-start', end: 'flex-end', stretch: 'stretch', center: 'center' };
  function paint(id) {
    const n = NODES[id], p = state[id]; let e = els[id]; if (!e) return;
    e.style.display = '';
    const t = n.type;
    if (KIT && KIT.TYPES[t]) KIT.paint(n, p, e);
    else if (t === 'screen' || t === 'box' || t === 'scroll' || t === 'dialog') {
      const a = arrange(id), pd = modp(id, 'mpad');
      const fs = p.fstyle ? String(p.fstyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-box' + (fs ? ' rt-fs-' + fs : '') + (t === 'dialog' ? ' rt-dialog' : ''); if (fs) e.style.setProperty('--ac', p.accent || '#4c97ff'); else e.style.removeProperty('--ac');
      e.style.position = 'relative'; e.style.background = fs ? '' : p.bg || 'transparent'; e.style.borderRadius = fs && !num(p.radius) ? '' : num(p.radius) + 'px'; e.style.overflow = t === 'scroll' ? 'auto' : t === 'screen' && a.mode === 'free' ? 'hidden' : '';
      e.style.padding = pd ? num(pd.top) + 'px ' + num(pd.right) + 'px ' + num(pd.bottom) + 'px ' + num(pd.left) + 'px' : a.mode === 'free' ? '0' : num(p.padding) + 'px';
      if (a.mode === 'free') { e.style.display = 'block'; e.style.gap = ''; e.style.alignItems = ''; e.style.justifyContent = ''; }
      else if (a.mode === 'grid') { e.style.display = 'grid'; e.style.gridTemplateColumns = 'repeat(' + Math.max(1, Math.floor(num(a.m.columns)) || 1) + ', minmax(0, 1fr))'; e.style.gap = num(a.m.gap) + 'px'; e.style.alignItems = a.m.align === 'stretch' ? 'stretch' : AL[a.m.align] || 'stretch'; e.style.justifyItems = 'stretch'; e.style.alignContent = 'start'; }
      else { e.style.display = 'flex'; e.style.flexDirection = a.dir === 'row' ? 'row' : 'column'; e.style.gap = num(a.gap) + 'px'; e.style.alignItems = AL[a.align] || 'center'; e.style.justifyContent = a.justify === 'center' ? 'center' : a.justify === 'end' ? 'flex-end' : a.justify === 'between' ? 'space-between' : 'flex-start'; }
      if (t === 'screen') { e.style.width = '100%'; if (a.mode === 'free') e.style.height = '100%'; else e.style.minHeight = '100%'; }
    }
    else if (t === 'label') {
      const ls = p.lstyle ? String(p.lstyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-label' + (ls ? ' rt-ls-' + ls : ''); if (ls) e.style.setProperty('--ac', p.accent || '#4c97ff'); else e.style.removeProperty('--ac');
      e.style.alignItems = p.align === 'left' ? 'flex-start' : p.align === 'right' ? 'flex-end' : p.align === 'justify' ? 'stretch' : 'center';
      // the text sits in one inner box, so the label can place it: left / center / right / justify across, top / middle / bottom down (the label needs a height for the vertical choice to show)
      const w = mk('div', 'rt-lt'); w.textContent = live(txt(p.text));
      if (p.kd && window.KdLite) {   // Dark Keydown (KdLite): the engine's styles with their see-through fades made white, so chips and gels look right on any screen color
        window.KdLite.render(txt(p.text)).then((node) => { if (!alive || e.firstChild !== w) return; node.querySelectorAll('[data-kd-fix]').forEach((x) => { x.style.removeProperty('color'); x.removeAttribute('data-kd-fix'); }); w.textContent = ''; w.appendChild(node); }).catch(() => { });
      }
      e.textContent = ''; e.appendChild(w); e.style.display = 'flex'; e.style.flexDirection = 'column'; e.style.justifyContent = p.valign === 'middle' ? 'center' : p.valign === 'bottom' ? 'flex-end' : 'flex-start';
      e.style.fontSize = num(p.size) + 'px'; e.style.color = p.color || ''; e.style.fontWeight = p.bold ? 800 : 500; e.style.textAlign = p.align || 'center'; }
    else if (t === 'orb') { const os = String(p.ostyle || 'pearl').replace(/[^a-z0-9-]/g, ''), sz = num(p.size) || 22; e.className = 'rt-orb rt-os-' + os + (os.indexOf('k-') === 0 ? ' rt-os-kind' : ''); e.style.setProperty('--ac', p.accent || '#19c3e6'); e.style.color = p.color || ''; e.disabled = p.enabled === false; e.style.fontSize = sz + 'px'; e.style.width = e.style.height = (num(p.dia) || 52) + 'px'; if (p.icon) { e.innerHTML = vSvg(p.icon, sz, 1.8); } else { e.textContent = txt(p.text); } }
    else if (t === 'vicon') { e.innerHTML = vSvg(p.name, num(p.size) || 40, num(p.stroke) || 1.6); e.style.color = p.color || ''; }
    else if (t === 'button') { const ic = p.icon ? vSvg(p.icon, Math.round((num(p.size) || 16) * 1.2), 1.8) : ''; if (ic) { e.innerHTML = ic; const sp = document.createElement('span'); sp.textContent = live(txt(p.text)); if (txt(p.text)) e.appendChild(sp); e.style.display = 'inline-flex'; e.style.alignItems = 'center'; e.style.justifyContent = 'center'; e.style.gap = txt(p.text) ? '8px' : ''; } else { e.textContent = live(txt(p.text)); e.style.display = ''; e.style.gap = ''; } const bs = p.bstyle ? String(p.bstyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-button' + (bs ? ' rt-bs-' + bs : ''); if (bs) e.style.setProperty('--ac', p.accent || '#4c97ff'); else e.style.removeProperty('--ac'); e.style.background = bs ? '' : (p.accent && (!p.bg || p.bg === '#4c97ff') ? p.accent : p.bg || ''); e.style.color = bs ? '' : p.color || ''; e.style.borderRadius = bs ? '' : num(p.radius) + 'px'; e.disabled = p.enabled === false; e.style.fontSize = num(p.size || 16) + 'px';  const al = p.align === 'left' || p.align === 'right' ? p.align : 'center'; e.style.textAlign = al; if (e.style.display === 'inline-flex') e.style.justifyContent = al === 'left' ? 'flex-start' : al === 'right' ? 'flex-end' : 'center';  const pd = (k, a, b) => { const v = p[k]; if (v === '' || v == null || isNaN(parseFloat(v))) { e.style.removeProperty(a); e.style.removeProperty(b); } else { e.style.setProperty(a, parseFloat(v) + 'px', 'important'); e.style.setProperty(b, parseFloat(v) + 'px', 'important'); } }; pd('padx', 'padding-left', 'padding-right'); pd('pady', 'padding-top', 'padding-bottom'); }
    else if (t === 'input') { const is = p.istyle ? String(p.istyle).replace(/[^a-z0-9-]/g, '') : ''; e.className = 'rt-input' + (is ? ' rt-is-' + is : ''); if (is) e.style.setProperty('--ac', p.accent || '#06b6d4'); else e.style.removeProperty('--ac'); const ty = /^(text|password|number|email|search|url)$/.test(p.type) ? p.type : 'text'; if (e.type !== ty) e.type = ty; e.placeholder = txt(p.placeholder); if (e.value !== txt(p.value)) e.value = txt(p.value);  e.style.background = p.bg || ''; e.style.color = p.color || ''; e.style.borderColor = p.bg && !p.istyle ? 'color-mix(in srgb, ' + p.bg + ' 72%, ' + (p.color || '#8a8f98') + ')' : ''; }
    else if (t === 'checkbox') { e.lastChild.textContent = txt(p.text); e.firstChild.checked = !!p.checked; }
    else if (t === 'slider') { e.min = num(p.min); e.max = num(p.max == null ? 100 : p.max); e.value = num(p.value); }
    else if (t === 'picture') { const u = txt(p.src); if (/^(https?:|data:image\/)/i.test(u)) { e.textContent = ''; e.style.backgroundImage = 'url("' + u.replace(/["\\\n\r]/g, '') + '")'; e.style.backgroundSize = 'contain'; e.style.backgroundRepeat = 'no-repeat'; e.style.backgroundPosition = 'center'; } else { e.style.backgroundImage = ''; e.textContent = txt(p.emoji); e.style.fontSize = num(p.size || 64) + 'px'; } }
    else if (t === 'canvas') paintCanvas(id, p, e);
    else if (HTMLT[t]) e = paintHtml(id, n, p, e);
    if (t !== 'screen') place(n, e, p);
    if (p.visible === false) e.style.display = 'none';
  }
  function needKd(force) { if (window.KdLite || window.__omiKd || !(force || P.nodes.some((n) => (n.type === 'canvas' && (n.props || {}).mode === 'text') || (n.type === 'label' && (n.props || {}).kd)))) return; window.__omiKd = 1; window.__KeydownNoAuto = true; window.KD_ENGINE_URL = 'https://radii-office.com/Keydown.js?v=20270101k'; const sc = document.createElement('script'); sc.src = 'https://radii-office.com/docs/kd-dark.js?v=20261402c'; sc.onload = () => { P.nodes.forEach((n) => { if (n.type === 'label' || n.type === 'canvas') paint(n.id); }); }; document.head.appendChild(sc); }
  const kids = (id) => P.nodes.filter((n) => n.parent === id && !MOD[n.type]);
  function buildTree(n, parentEl) { build(n, parentEl); paint(n.id); kids(n.id).forEach((k) => buildTree(k, els[n.id] || parentEl)); }
  // ---------- running scripts ----------
  P.nodes.forEach((n) => (n.script || []).forEach((st) => { if (st.blocks && st.blocks[0]) stacks.push({ owner: n.id, blocks: st.blocks }); }));
  const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
  const listOf = (name) => { if (!Array.isArray(vars[name])) vars[name] = []; return vars[name]; };
  // Sensing: keys and the mouse (a running app only; the editor's design view does not listen)
  const keys = {}, mouse = { x: 0, y: 0, down: false };
  const normKey = (k) => { k = String(k).trim().toLowerCase(); return k === 'space' || k === 'spacebar' ? ' ' : k === 'up' ? 'arrowup' : k === 'down' ? 'arrowdown' : k === 'left' ? 'arrowleft' : k === 'right' ? 'arrowright' : k === 'esc' ? 'escape' : k; };
  const unhook = [];
  function hook(target, name, fn, o) { target.addEventListener(name, fn, o); unhook.push(() => target.removeEventListener(name, fn, o)); }
  // ---------- the user's caret (text cursor) ----------
  let cEl = null, prog = false;
  const canCaret = (e) => !!e && (e.tagName === 'TEXTAREA' || e.tagName === 'INPUT') && e.selectionStart != null;
  // wrap the selection in a pair of marks (like ** and **); with nothing selected the marks go in and the caret lands between them
  const caretWrap = (el, a, z) => { const s = el.selectionStart, e = el.selectionEnd, mid = el.value.slice(s, e); el.setRangeText(a + mid + z, s, e, 'end'); if (s === e) el.setSelectionRange(s + a.length, s + a.length); else el.setSelectionRange(s + a.length, s + a.length + mid.length); try { el.focus({ preventScroll: true }); } catch (x) { } caretInput(el); };
  const caretInput = (el) => { prog = true; try { el.dispatchEvent(new Event('input', { bubbles: true })); } finally { prog = false; } try { el.focus({ preventScroll: true }); } catch (e) { } };
  function caretLoc(el) {
    if (el.__rich) { const rr = root.getBoundingClientRect(), p0 = kPoint(el, el.selectionEnd), g = document.createRange(); g.setStart(p0[0], p0[1]); g.collapse(true); let q = g.getClientRects()[0]; if (!q || (!q.width && !q.height && !q.top)) { const ln = p0[0].nodeType === 1 ? p0[0] : p0[0].parentElement; q = (ln.closest('.vl') || el).getBoundingClientRect(); } return mkVec(Math.round(q.left - rr.left), Math.round(q.top - rr.top)); }
    const r = root.getBoundingClientRect(), b = el.getBoundingClientRect(), cs = getComputedStyle(el), i = el.selectionEnd == null ? 0 : el.selectionEnd;
    const m = document.createElement('div'), ta = el.tagName === 'TEXTAREA';
    ['fontFamily', 'fontSize', 'fontWeight', 'fontStyle', 'letterSpacing', 'lineHeight', 'textTransform', 'textIndent', 'wordSpacing', 'paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft', 'borderTopWidth', 'borderRightWidth', 'borderBottomWidth', 'borderLeftWidth', 'boxSizing', 'tabSize'].forEach((k) => { m.style[k] = cs[k]; });
    m.style.cssText += ';position:fixed;visibility:hidden;left:-9999px;top:0;overflow:hidden;width:' + b.width + 'px;white-space:' + (ta ? 'pre-wrap' : 'pre') + ';word-wrap:break-word;';
    m.textContent = el.value.slice(0, i); const s = document.createElement('span'); s.textContent = el.value.slice(i) || '.'; m.appendChild(s); document.body.appendChild(m);
    const x = b.left + s.offsetLeft - el.scrollLeft, y = b.top + s.offsetTop - el.scrollTop; m.remove();
    return mkVec(Math.round(x - r.left), Math.round(y - r.top));
  }
  function ev(x, ctx) {
    if (x == null) return '';
    if (x.t === 'lit' || x.lit !== undefined) return x.lit !== undefined ? x.lit : x.v;
    switch (x.t) {
      case 'get': return (state[idOf(x.node, ctx.owner)] || {})[x.prop];
      case 'var': return vars[x.name];
      case 'sig': return ctx.sig;
      case 'math': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)); return x.op === '+' ? a + b : x.op === '-' ? a - b : x.op === '*' ? a * b : x.op === '/' ? (b ? a / b : 0) : x.op === '%' ? (b ? a % b : 0) : Math.pow(a, b); }
      case 'join': return txt(ev(x.a, ctx)) + txt(ev(x.b, ctx));
      case 'rand': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)), lo = Math.min(a, b), hi = Math.max(a, b); return Math.floor(lo + Math.random() * (hi - lo + 1)); }
      case 'round': return Math.round(num(ev(x.a, ctx)));
      case 'cmp': { const a = ev(x.a, ctx), b = ev(x.b, ctx); const bl = (v) => typeof v === 'boolean' || (typeof v === 'string' && /^(true|false)$/i.test(v.trim())); const eq = bl(a) || bl(b) ? bool(a) === bool(b) : txt(a) === txt(b) || (isFinite(parseFloat(a)) && isFinite(parseFloat(b)) && num(a) === num(b)); return x.op === '=' ? eq : x.op === '<' ? num(a) < num(b) : x.op === '>' ? num(a) > num(b) : x.op === '<=' ? num(a) <= num(b) : x.op === '>=' ? num(a) >= num(b) : !eq; }
      case 'logic': return x.op === 'and' ? bool(ev(x.a, ctx)) && bool(ev(x.b, ctx)) : bool(ev(x.a, ctx)) || bool(ev(x.b, ctx));
      case 'not': return !bool(ev(x.a, ctx));
      case 'tonum': return num(ev(x.a, ctx));
      case 'totext': return txt(ev(x.a, ctx));
      case 'contains': return txt(ev(x.a, ctx)).toLowerCase().includes(txt(ev(x.b, ctx)).toLowerCase());
      // Offset Values
      case 'ofs': return mkOfs(num(ev(x.a, ctx)) / 100, num(ev(x.b, ctx)));
      case 'px': return mkOfs(0, num(ev(x.a, ctx)));
      case 'pct': return mkOfs(num(ev(x.a, ctx)) / 100, 0);
      case 'ofsget': { const v = ev(x.a, ctx); return x.part === 'scale' ? (isOfs(v) ? Math.round(v.s * 10000) / 100 : 0) : isOfs(v) ? v.o : num(v); }
      // Sensing
      case 'iteminfo': { const k = copyRoot(ctx.owner); return k ? infoOf[k] : ''; }
      case 'caretloc': return canCaret(cEl) ? caretLoc(cEl) : mkVec(0, 0);
      case 'caretpos': return canCaret(cEl) ? cEl.selectionEnd + 1 : 0;
      case 'caretsel': return canCaret(cEl) ? cEl.value.slice(cEl.selectionStart, cEl.selectionEnd) : '';
      case 'vecget': { const v = ev(x.a, ctx); return isVec(v) ? (x.part === 'y' ? v.y : v.x) : x.part === 'y' ? 0 : num(v); }
      case 'keyp': return !!keys[normKey(txt(ev(x.a, ctx)))];
      case 'mdown': return mouse.down;
      case 'mousex': return Math.round(mouse.x);
      case 'mousey': return Math.round(mouse.y);
      case 'isvis': { const id = idOf(x.node, ctx.owner), e = els[id]; return (state[id] || {}).visible !== false && !!e && e.offsetParent !== null; }
      case 'dist': { const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b) return 0; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return Math.round(Math.hypot(p.left + p.width / 2 - q.left - q.width / 2, p.top + p.height / 2 - q.top - q.height / 2)); }
      case 'touch': { const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b || a === b) return false; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return p.left < q.right && p.right > q.left && p.top < q.bottom && p.bottom > q.top; }
      case 'scrw': return Math.round(root.clientWidth);
      case 'scrh': return Math.round(root.clientHeight);
      // Lists (a list lives in a variable)
      case 'lget': { const l = vars[x.name]; return Array.isArray(l) ? (l[Math.floor(num(ev(x.i, ctx))) - 1] == null ? '' : l[Math.floor(num(ev(x.i, ctx))) - 1]) : ''; }
      case 'llen': return Array.isArray(vars[x.name]) ? vars[x.name].length : 0;
      case 'lhas': { const l = vars[x.name], v = ev(x.v, ctx); return Array.isArray(l) && l.some((i) => txt(i) === txt(v)); }
      case 'len': return txt(ev(x.a, ctx)).length;
      // Suave (the Radii Office language) running inside the app
      case 'pyval': return rpSync(txt(x.code));
      case 'pycall': { const fn = String(x.fn || '').trim(); let a = ev(x.a, ctx); if (typeof a === 'string' && /^\s*-?\d+(\.\d+)?\s*$/.test(a)) a = parseFloat(a); return rpSync(null, fn, [a]); }
      case 'suaveval': return suaveEval(txt(x.code));
      case 'suavecall': { const fn = String(x.fn || '').trim(); if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(fn)) return ''; let a = ev(x.a, ctx); if (typeof a === 'string' && /^\s*-?\d+(\.\d+)?\s*$/.test(a)) a = parseFloat(a); return suaveEval(fn + '(' + (typeof a === 'number' ? (isFinite(a) ? String(a) : '0') : typeof a === 'boolean' ? String(a) : JSON.stringify(txt(a))) + ')'); }
      // the app kit: text, files, questions, storage, copies of anything
      case 'mine': return ctx.arg === undefined ? '' : ctx.arg;
      case 'eachitem': return ctx.item === undefined ? '' : ctx.item;
      case 'eachno': return ctx.no || 0;
      case 'answer': return KIT ? KIT.answer : '';
      case 'filepart': { const f = KIT && KIT.file; return !f ? '' : x.part === 'name' ? f.name : x.part === 'size' ? f.size : f.text; }
      case 'loadval': { try { const s = localStorage.getItem(storeKey(txt(ev(x.a, ctx)))); return s === null ? ev(x.b, ctx) : JSON.parse(s); } catch (e) { return ev(x.b, ctx); } }
      case 'replacetx': return txt(ev(x.a, ctx)).split(txt(ev(x.b, ctx))).join(txt(ev(x.c, ctx)));
      case 'parttx': { const s = Array.from(txt(ev(x.a, ctx))), a = Math.max(1, Math.round(num(ev(x.b, ctx)))), z = Math.round(num(ev(x.c, ctx))); return s.slice(a - 1, z).join(''); }
      case 'splittx': { const s = txt(ev(x.b, ctx)), t = txt(ev(x.a, ctx)); return x.by === 'lines' ? t.split(/\r?\n/) : x.by === 'words' ? t.split(/\s+/).filter(Boolean) : t.split(s); }
      case 'casetx': { const s = txt(ev(x.a, ctx)); return x.how === 'UPPER' ? s.toUpperCase() : x.how === 'lower' ? s.toLowerCase() : x.how === 'Title' ? s.toLowerCase().replace(/(^|\s)\S/g, (c) => c.toUpperCase()) : s.trim(); }
      case 'jointx': { const l = ev(x.a, ctx); return Array.isArray(l) ? l.map(txt).join(txt(ev(x.b, ctx))) : txt(l); }
      case 'whereis': return txt(ev(x.b, ctx)).toLowerCase().indexOf(txt(ev(x.a, ctx)).toLowerCase()) + 1;
      case 'now': { const d = new Date(); return x.part === 'date' ? d.toLocaleDateString() : x.part === 'time' ? d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' }) : x.part === 'seconds' ? Math.floor(d / 1000) : x.part === 'weekday' ? d.toLocaleDateString([], { weekday: 'long' }) : x.part === 'hour' ? d.getHours() : x.part === 'day' ? d.getDate() : x.part === 'month' ? d.getMonth() + 1 : d.getFullYear(); }
      case 'isoncmd': return !!KIT && KIT.isOn(txt(ev(x.a, ctx)));
    }
    return '';
  }
  // position / size take two Offset Values (or plain numbers, which count as pixels): x and y, or width and height
  function setGeo(id, prop, a, b) { const p = state[id]; if (!p) return; const x = asOfs(a), y = asOfs(b); if (prop === 'position') p.pos = { xs: x.xs, xo: x.xo, ys: y.xs, yo: y.xo }; else p.dim = { xs: x.xs, xo: x.xo, ys: y.xs, yo: y.xo }; paint(id); }
  function setProp(id, prop, v) { const p = state[id]; if (!p) return; p[prop] = v; paint(id); if (NODES[id].type !== 'timer') relive(); if (prop === 'running' && NODES[id].type === 'timer') timerSet(id); }
  function timerSet(id) { clearInterval(timers[id]); delete timers[id]; const p = state[id]; if (p.running) timers[id] = setInterval(() => { if (!alive) return; emit(id, 'tick'); if (p.repeat === false) { p.running = false; timerSet(id); } }, Math.max(20, num(p.interval) || 1000)); }
  function beep(f) { try { const A = window.AudioContext || window.webkitAudioContext, a = new A(), o = a.createOscillator(), g = a.createGain(); o.frequency.value = num(f) || 440; g.gain.value = 0.08; o.connect(g); g.connect(a.destination); o.start(); setTimeout(() => { o.stop(); a.close(); }, 180); } catch (e) {} }
  async function run(blocks, ctx) {
    for (const b of blocks) {
      if (!alive || ctx.halt) return;
      switch (b.t) {
        case 'set': { const id = idOf(b.node, ctx.owner); if (b.prop === 'position' || b.prop === 'size') setGeo(id, b.prop, ev(b.v, ctx), ev(b.v2, ctx)); else setProp(id, b.prop, ev(b.v, ctx)); break; }
        case 'change': { const id = idOf(b.node, ctx.owner); setProp(id, b.prop, num((state[id] || {})[b.prop]) + num(ev(b.v, ctx))); break; }
        case 'show': setProp(idOf(b.node, ctx.owner), 'visible', b.on !== false); break;
        case 'call': { const id = idOf(b.node, ctx.owner), n = NODES[id]; if (!n) break; if (n.type === 'canvas') cvCall(id, b.method); else if (n.type === 'document') { if (KIT && KIT.docs[id]) { await KIT.docs[id].run(b.method, ''); KIT.refresh(); } } else if (n.type === 'menu') { if (KIT) KIT.openMenu(id); } else if (b.method === 'open' || b.method === 'show') { setProp(id, 'visible', true); emit(id, 'opened'); } else if (b.method === 'close' || b.method === 'hide') { setProp(id, 'visible', false); emit(id, 'closed'); } else if (b.method === 'start') setProp(id, 'running', true); else if (b.method === 'stop') setProp(id, 'running', false); else if (b.method === 'clear') setProp(id, 'value', ''); else if (b.method === 'focus' && els[id]) els[id].focus(); else if (b.method === 'click') emit(id, 'clicked'); break; }
        case 'emit': emitSignal(txt(b.name), ev(b.v, ctx)); break;
        case 'setvar': vars[b.name] = ev(b.v, ctx); varChanged(); break;
        case 'chgvar': vars[b.name] = num(vars[b.name]) + num(ev(b.v, ctx)); varChanged(); break;
        case 'wait': await sleep(Math.max(0, num(ev(b.v, ctx))) * 1000); break;
        case 'repeat': { const n = Math.min(10000, Math.max(0, Math.floor(num(ev(b.v, ctx))))); for (let i = 0; i < n && alive && !ctx.halt; i++) { await run(b.body || [], ctx); await sleep(0); } break; }
        case 'forever': while (alive && !ctx.halt) { await run(b.body || [], ctx); await sleep(16); } break;
        case 'if': if (bool(ev(b.cond, ctx))) await run(b.body || [], ctx); else await run(b.els || [], ctx); break;
        case 'say': { const m = txt(ev(b.v, ctx)); if (opt.say) opt.say(m); else alert(m); break; }
        case 'append': { const t = idOf(b.node, ctx.owner), c = idOf(b.node2, ctx.owner); if (!opt.design) cloneInto(t, c, ev(b.v, ctx)); break; }
        case 'clearcopies': { const c = idOf(b.node, ctx.owner); kids(c).filter((k) => copies.has(k.id)).forEach((k) => removeNode(k.id)); break; }
        case 'rmcopy': { const k = copyRoot(idOf(b.node, ctx.owner)); if (k) removeNode(k); break; }
        case 'caretins': { const el = cEl; if (!canCaret(el)) break; const s = txt(ev(b.v, ctx)); el.setRangeText(s, el.selectionStart, el.selectionEnd, b.where === 'before' ? 'end' : 'start'); caretInput(el); break; }
        case 'caretmove': { const el = cEl; if (!canCaret(el)) break; const p = Math.max(0, Math.min(el.value.length, el.selectionEnd + Math.round(num(ev(b.n, ctx))))); el.setSelectionRange(p, p); try { el.focus({ preventScroll: true }); } catch (e) { } break; }
        case 'caretwrap': { const el = cEl; if (!canCaret(el)) break; const a = txt(ev(b.v, ctx)); caretWrap(el, a, b.v2 === undefined ? a : txt(ev(b.v2, ctx))); break; }
        case 'caretgo': { const el = cEl; if (!canCaret(el)) break; const w = b.where, v = el.value, c = el.selectionEnd, nl = v.indexOf('\n', c), p = w === 'end' ? v.length : w === 'start of the line' ? v.lastIndexOf('\n', c - 1) + 1 : w === 'end of the line' ? (nl < 0 ? v.length : nl) : 0; el.setSelectionRange(p, p); try { el.focus({ preventScroll: true }); } catch (e) { } break; }
        case 'caretat': { const el = cEl; if (!canCaret(el)) break; const p = Math.max(0, Math.min(el.value.length, Math.round(num(ev(b.n, ctx))) - 1)); el.setSelectionRange(p, p); try { el.focus({ preventScroll: true }); } catch (e) { } break; }
        case 'caretdel': { const el = cEl; if (!canCaret(el)) break; const n = Math.max(0, Math.round(num(ev(b.n, ctx)))), c = el.selectionEnd, a0 = b.where === 'before' ? Math.max(0, c - n) : c, z = b.where === 'before' ? c : Math.min(el.value.length, c + n); el.setRangeText('', a0, z, 'end'); caretInput(el); break; }
        case 'caretselect': { const el = cEl; if (!canCaret(el)) break; const n = Math.max(0, Math.round(num(ev(b.n, ctx)))), c = el.selectionEnd; if (b.where === 'before') el.setSelectionRange(Math.max(0, c - n), c); else el.setSelectionRange(c, Math.min(el.value.length, c + n)); try { el.focus({ preventScroll: true }); } catch (e) { } break; }
        case 'beep': beep(ev(b.v, ctx)); break;
        // the app kit
        case 'cmd': if (KIT) await KIT.command(txt(ev(b.v, ctx)), ctx.owner); break;
        case 'docdo': { const id = idOf(b.node, ctx.owner); if (KIT && KIT.docs[id]) { await KIT.docs[id].run(b.cmd, txt(ev(b.v, ctx))); KIT.refresh(); } break; }
        case 'toast': if (KIT) KIT.toast(ev(b.v, ctx)); break;
        case 'askq': if (KIT) KIT.answer = await KIT.ask(ev(b.v, ctx)); break;
        case 'yesno': if (KIT) { KIT.answer = await KIT.confirm(ev(b.v, ctx)); await run(KIT.answer ? b.body || [] : b.els || [], ctx); } break;
        case 'saveval': try { localStorage.setItem(storeKey(txt(ev(b.k, ctx))), JSON.stringify(ev(b.v, ctx))); } catch (e) { if (opt.error) opt.error(new Error('Could not save: the storage is full or blocked')); } break;
        case 'forgetval': try { localStorage.removeItem(storeKey(txt(ev(b.v, ctx)))); } catch (e) { /* blocked */ } break;
        case 'pickfile': if (KIT) { KIT.file = await KIT.pick(txt(ev(b.v, ctx)), b.how === 'picture' ? 'url' : 'text'); await run(KIT.file ? b.body || [] : b.els || [], ctx); } break;
        case 'savefile': if (KIT) KIT.save(txt(ev(b.n, ctx)), txt(ev(b.v, ctx))); break;
        case 'copytx': if (KIT) await KIT.copy(txt(ev(b.v, ctx))); break;
        case 'openweb': { const u = txt(ev(b.v, ctx)); if (/^(https?:|mailto:|tel:)/i.test(u)) window.open(u, '_blank', 'noopener'); break; }
        case 'themeset': if (KIT) { KIT.setTheme(b.name); KIT.refresh(); } break;
        case 'pagetitle': document.title = txt(ev(b.v, ctx)); break;
        case 'setlist': { const v = ev(b.v, ctx); vars[b.name] = Array.isArray(v) ? v.slice() : txt(v) === '' ? [] : [v]; varChanged(); break; }
        case 'each': { const v = ev(b.v, ctx), l = Array.isArray(v) ? v.slice(0, 10000) : Array.isArray(vars[txt(v)]) ? vars[txt(v)].slice(0, 10000) : []; let k = 0; for (const q of l) { if (!alive || ctx.halt) return; const c2 = Object.assign({}, ctx, { item: q, no: ++k }); await run(b.body || [], c2); if (c2.halt) ctx.halt = true; if (k % 50 === 0) await sleep(0); } break; }
        case 'callmine': { const nm = txt(b.name).trim(), a = ev(b.v, ctx); if ((ctx.deep || 0) > 200) { if (opt.error) opt.error(new Error('My block "' + nm + '" calls itself too many times')); break; } for (const st of stacks.slice()) if (st.blocks[0].t === 'mydef' && txt(st.blocks[0].name).trim() === nm) await run(st.blocks.slice(1), { owner: st.owner, sig: ctx.sig, arg: a, deep: (ctx.deep || 0) + 1 }); break; }
        case 'suavecode': { const r = suaveEval(txt(b.code), true); if (r && typeof r.then === 'function') await r; break; }
        case 'pycode': await rpRun(txt(b.code)); break;
        case 'until': while (alive && !ctx.halt && !bool(ev(b.cond, ctx))) { await run(b.body || [], ctx); await sleep(16); } break;
        case 'waituntil': while (alive && !ctx.halt && !bool(ev(b.cond, ctx))) await sleep(30); break;
        case 'stopall': alive = false; rpStop(); unhook.forEach((f) => f()); Object.keys(timers).forEach((k) => clearInterval(timers[k])); if (opt.stopped) opt.stopped(); return;
        case 'stop': ctx.halt = true; return;
        case 'newlist': vars[b.name] = []; varChanged(); break;
        case 'ladd': listOf(b.name).push(ev(b.v, ctx)); varChanged(); break;
        case 'ldel': { const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l.splice(i, 1); varChanged(); break; }
        case 'lset': { const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l[i] = ev(b.v, ctx); varChanged(); break; }
      }
    }
  }
  function fire(pred, sig) { stacks.forEach((st) => { const h = st.blocks[0]; if (pred(h, st)) run(st.blocks.slice(1), { owner: st.owner, sig: sig }).catch((e) => opt.error && opt.error(e)); }); }
  function emit(id, event, val) { if (opt.design) return; codeFire(id, event, val); fire((h, st) => h.t === 'when' && idOf(h.node, st.owner) === id && h.event === event, val); }
  function emitSignal(name, val) { if (rpSig[name] && alive) rpSig[name].slice().forEach((f) => callRp(f, [val])); fire((h) => h.t === 'recv' && txt(h.name) === name, val); }
  // variable watchers (the little boxes on the stage)
  const watchEl = {};
  function watchers() { Object.keys(P.watch || {}).forEach((k) => { if (!P.watch[k]) return; if (!watchEl[k]) { const w = mk('div', 'rt-watch'); w.style.top = 6 + Object.keys(watchEl).length * 30 + 'px'; root.appendChild(w); watchEl[k] = w; } watchEl[k].textContent = k + ': ' + txt(vars[k]); }); }
  const varChanged = () => { watchers(); relive(); if (opt.onVar) opt.onVar(vars); };
  // ---------- Suave inside the app: SuaveScript nodes run at the start, and the Suave blocks run or ask for a value. Suave code can use node_get, node_set, app_emit, app_say, var_get and var_set. ----------
  const usesSuave = !opt.design && P.nodes.some((n) => n.type === 'suave' || JSON.stringify(n.script || []).indexOf('"t":"suave') >= 0);
  let SV = null;
  const PRELUDE = 'use std.js\nlet _o = js.global("OmiApp")\nfn node_get(name, prop) { js.call(_o, "get", name, prop) }\nfn node_set(name, prop, value) { js.call(_o, "set", name, prop, value); none }\nfn app_emit(name, value = none) { js.call(_o, "emit", name, value); none }\nfn app_say(text) { js.call(_o, "say", "{text}"); none }\nfn var_get(name) { js.call(_o, "getvar", name) }\nfn var_set(name, value) { js.call(_o, "setvar", name, value); none }\n';
  function loadSuave() {
    if (window.Suave && window.Suave.Suave) return Promise.resolve(window.Suave);
    if (window.__omiSuave) return window.__omiSuave;
    return (window.__omiSuave = new Promise((ok, no) => { const s = document.createElement('script'); s.src = opt.suaveUrl || window.OMI_SUAVE_URL || 'https://radii-office.com/omicron/apps/suave.js'; s.onload = () => (window.Suave ? ok(window.Suave) : no(new Error('Suave did not start'))); s.onerror = () => no(new Error('Suave could not be loaded. Check your connection.')); document.head.appendChild(s); }));
  }
  const idByName = (k) => { const n = P.nodes.find((x) => x.id === k) || P.nodes.find((x) => x.name === k); return n ? n.id : null; };
  function startSuave() {
    return loadSuave().then((api) => {
      const S = new api.Suave(); SV = { api: api, S: S };
      window.OmiApp = {
        get: (n, p) => { const id = idByName(n); return id ? ((state[id] || {})[p] == null ? '' : state[id][p]) : ''; },
        set: (n, p, v) => { const id = idByName(n); if (!id) throw new Error('There is no node called ' + n); setProp(id, p, v); return null; },
        emit: (name, v) => { emitSignal(String(name), v); return null; }, say: (t) => { if (opt.say) opt.say(String(t)); else alert(String(t)); return null; },
        getvar: (n) => (vars[n] == null ? '' : vars[n]), setvar: (n, v) => { vars[n] = v; varChanged(); return null; }
      };
      let chain = Promise.resolve(S.run(PRELUDE, 'omicron-prelude'));
      P.nodes.filter((n) => n.type === 'suave').forEach((n) => { chain = chain.then(() => S.run(String((state[n.id] || {}).code || ''), n.name || 'SuaveScript')); });
      return chain;
    });
  }
  function suaveEval(src, wantPromise) {
    if (!SV) return '';
    try { const r = SV.S.run(src, '<block>'); if (r && typeof r.then === 'function') return wantPromise ? r : ''; if (r == null) return ''; return typeof r === 'number' || typeof r === 'string' || typeof r === 'boolean' ? r : SV.api.rt.show(r); }
    catch (e) { if (opt.error) opt.error(new Error(SV.api.formatError ? SV.api.formatError(e, src, false) : String(e && e.message || e))); return ''; }
  }
  // ---------- Ripple, the Python-like language, running inside the app ----------
  // Code units (project.code) run when the app starts. Every node is an object in the code, named like the node (Title, Button1...). Events are wired by name (def Button1_clicked():) or with Button1.on("clicked", fn).
  const units = !opt.design && Array.isArray(P.code) ? P.code.filter((u) => u && /^[ \t]*[^#\s]/m.test(String(u.code || ''))) : [];
  const usesRipple = units.length > 0 && typeof OmiRipple === 'function';
  const blockCode = !opt.design && typeof OmiRipple === 'function' && JSON.stringify(P.nodes.map((n) => n.script || [])).indexOf('"t":"py') >= 0;
  let RP = null, IP2 = null, dynN = 0; const rpTimers = [], rpH = {}, rpSig = {}, rpHost = {}, rpName = {}, rpKey = [], rpTyped = [];
  const EVENTS = ['clicked', 'changed', 'submitted', 'toggled', 'tick', 'command', 'picked', 'opened', 'closed', 'added', 'selected', 'saved', 'ready', 'mode'];
  const HIDDEN = { pos: 1, dim: 1, anchor: 1, free: 1, selfAlign: 1, selfOfs: 1 };
  const PYKW = 'False None True and as assert async await break class continue def del elif else except finally for from global if import in is lambda nonlocal not or pass raise return try while with yield'.split(' ');
  const ident = (name) => { let s = String(name || 'Node').replace(/[^A-Za-z0-9_]/g, '_'); if (/^[0-9]/.test(s)) s = '_' + s; if (PYKW.includes(s)) s += '_'; return s; };
  const lev = (a, b) => { const d = []; for (let i = 0; i <= a.length; i++) { d[i] = [i]; } for (let j = 1; j <= b.length; j++) d[0][j] = j; for (let i = 1; i <= a.length; i++) for (let j = 1; j <= b.length; j++) d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1)); return d[a.length][b.length]; };
  const didYouMean = (w, list) => { let best = null, bd = 99; list.forEach((x) => { const d = lev(w.toLowerCase(), x.toLowerCase()); if (d < bd) { bd = d; best = x; } }); return best && bd <= Math.max(2, Math.floor(w.length / 3)) ? ". Did you mean '" + best + "'?" : ''; };
  const plain = (v) => (v !== null && typeof v === 'object' && !Array.isArray(v) ? RP.str(v) : v === undefined ? '' : v);
  function faultBox(info) {
    console.error(info.text);
    if (opt.design) return; let b = document.getElementById('omi-fault'); if (!b) { b = document.createElement('pre'); b.id = 'omi-fault'; b.style.cssText = 'position:fixed;left:8px;right:8px;bottom:8px;max-height:40%;overflow:auto;margin:0;padding:10px 12px;border-radius:10px;background:#3b0d12;color:#fecaca;font:12px/1.5 ui-monospace,Menlo,monospace;z-index:99999;white-space:pre-wrap;box-shadow:0 6px 24px rgba(0,0,0,.35)'; b.title = 'Click to close'; b.onclick = () => b.remove(); document.body.appendChild(b); }
    b.textContent = info.text + '\n\n(click to close)';
  }
  const faultInfo = (i) => { if (!i) return; if (opt.fault) opt.fault(i); else if (opt.error) opt.error(new Error(i.text)); else faultBox(i); };
  const reportRp = (e) => { if (!IP2) return; faultInfo(IP2.formatError(e)); };
  const argCount = (f) => { const g = f instanceof RP.Bound ? f.fn : f, ps = g.params || []; return ps.some((p) => p.star === '*') ? 99 : Math.max(0, ps.filter((p) => !p.star && !p.kwonly).length - (f instanceof RP.Bound ? 1 : 0)); };
  const callRp = (f, args) => { if (!IP2 || !alive) return; IP2.fire(f, args.slice(0, argCount(f))); };
  function codeFire(id, event, val) { const l = rpH[id + ':' + event]; if (l && alive) l.slice().forEach((f) => callRp(f, event === 'clicked' || event === 'tick' ? [] : [val])); }
  function addHandler(id, event, f) { if (!EVENTS.includes(event)) throw RP.err('ValueError', "'" + event + "' is not an event" + didYouMean(event, EVENTS) + ' (events: ' + EVENTS.join(', ') + ')'); if (!(f instanceof RP.PyFunc || f instanceof RP.Bound)) throw RP.err('TypeError', 'on() needs a function'); (rpH[id + ':' + event] = rpH[id + ':' + event] || []).push(f); }
  const uniqueNm = (b) => { let i = 1, n = b; while (P.nodes.some((x) => x.name === n)) { i++; n = b + i; } return n; };
  function kidsHosts(id) { return kids(id).map((k) => nodeHost(k.id)); }
  function propNames(id) { return Object.keys(state[id] || {}).filter((k) => !HIDDEN[k] && k !== 'unrestrained').concat(['x', 'y', 'width', 'height', 'unrestrained']); }
  function geoGet(id, k) { const p = state[id], e = els[id]; if (k === 'x') return p.pos ? p.pos.xo || 0 : e ? e.offsetLeft : 0; if (k === 'y') return p.pos ? p.pos.yo || 0 : e ? e.offsetTop : 0; if (k === 'width') return p.dim ? p.dim.xo || 0 : e ? e.offsetWidth : 0; return p.dim ? p.dim.yo || 0 : e ? e.offsetHeight : 0; }
  function geoSet(id, k, v) {
    const p = state[id], e = els[id], x = num(v);
    if (k === 'x' || k === 'y') { p.pos = p.pos || { xs: 0, xo: 0, ys: 0, yo: 0 }; p.pos[k === 'x' ? 'xo' : 'yo'] = x; if (!p.anchor) p.anchor = { x: 0, y: 0 }; }
    else { p.dim = p.dim || { xs: 0, xo: e ? e.offsetWidth : 100, ys: 0, yo: e ? e.offsetHeight : 40 }; p.dim[k === 'width' ? 'xo' : 'yo'] = x; }
    paint(id);
  }
  function unrestrain(id, on) {
    const p = state[id], e = els[id]; if (!p) return;
    if (on && e && !p.pos) { p.pos = { xs: 0, xo: e.offsetLeft, ys: 0, yo: e.offsetTop }; if (!p.dim) p.dim = { xs: 0, xo: e.offsetWidth, ys: 0, yo: e.offsetHeight }; p.anchor = p.anchor || { x: 0, y: 0 }; }
    setProp(id, 'unrestrained', on);
  }
  function nodeHost(id) {
    if (rpHost[id]) return rpHost[id];
    const n = NODES[id], S = () => state[id], fnm = (name, f) => RP.fn(name, f);
    const meth = {
      click: fnm('click', () => { emit(id, 'clicked'); return null; }), focus: fnm('focus', () => { if (els[id] && els[id].focus) els[id].focus(); return null; }), clear: fnm('clear', () => { setProp(id, 'value', ''); return null; }),
      start: fnm('start', () => { setProp(id, 'running', true); return null; }), stop: fnm('stop', () => { setProp(id, 'running', false); return null; }), show: fnm('show', () => { setProp(id, 'visible', true); return null; }), hide: fnm('hide', () => { setProp(id, 'visible', false); return null; }),
      move: fnm('move', (a) => { geoSet(id, 'x', a[0]); geoSet(id, 'y', a[1]); return null; }), resize: fnm('resize', (a) => { geoSet(id, 'width', a[0]); geoSet(id, 'height', a[1]); return null; }),
      on: fnm('on', (a) => { if (a.length > 1) { addHandler(id, a[0], a[1]); return null; } return RP.fn('on-decorator', (b) => { addHandler(id, a[0], b[0]); return b[0]; }); }),
      copy: fnm('copy', (a) => { const cid = a[0] && a[0].spec ? Object.keys(rpHost).find((k) => rpHost[k] === a[0]) : null; if (!cid) throw RP.err('TypeError', 'copy() needs the container to put the copy in, like Template.copy(List, "info")'); const nid = cloneInto(id, cid, a.length > 1 ? RP.toJs(a[1]) : ''); return nid ? nodeHost(nid) : null; }),
      clear_copies: fnm('clear_copies', () => { kids(id).filter((k) => copies.has(k.id)).forEach((k) => removeNode(k.id)); return null; }),
      remove: fnm('remove', () => { removeNode(id); return null; }), add: fnm('add', (a, k) => createNode(String(a[0]), id, k)), find: fnm('find', (a) => { const m = P.nodes.find((x) => x.name === a[0] && !MOD[x.type]); return m ? nodeHost(m.id) : null; })
    };
    if (KIT && (KIT.TYPES[n.type] || n.type === 'dialog')) {
      meth.open = fnm('open', () => { if (n.type === 'menu') KIT.openMenu(id); else { setProp(id, 'visible', true); emit(id, 'opened'); } return null; }); meth.close = fnm('close', () => { setProp(id, 'visible', false); emit(id, 'closed'); return null; });
      if (n.type === 'document') { meth.do = fnm('do', (a) => Promise.resolve(KIT.docs[id].run(String(a[0]).split(':')[0], a.length > 1 ? RP.str(a[1]) : String(a[0]).indexOf(':') >= 0 ? String(a[0]).slice(String(a[0]).indexOf(':') + 1) : '')).then(() => { KIT.refresh(); return null; })); meth.insert = fnm('insert', (a) => { KIT.docs[id].insert(RP.str(a[0])); return null; }); meth.find = fnm('find', (a) => KIT.docs[id].find(RP.str(a[0]))); meth.replace = fnm('replace', (a) => KIT.docs[id].replaceAll(RP.str(a[0]), RP.str(a[1]))); meth.headings = fnm('headings', () => KIT.docs[id].headings().map((h2) => h2.t)); }
    }
    const h = RP.host({
      type: n.type, repr: () => '<' + n.type + ' ' + n.name + '>', keys: () => Object.keys(meth).concat(propNames(id), ['name', 'type', 'parent', 'children', 'info']),
      get: (k) => {
        if (meth[k]) return meth[k]; if (k === 'name') return n.name; if (k === 'type') return n.type;
        if (k === 'parent') return n.parent && NODES[n.parent] ? nodeHost(n.parent) : null; if (k === 'children') return kidsHosts(id);
        if (k === 'info') { const c = copyRoot(id); return c ? RP.fromJs(infoOf[c]) : null; }
        if (k === 'unrestrained') return S().unrestrained === true;
        if (k === 'x' || k === 'y' || k === 'width' || k === 'height') return geoGet(id, k);
        if (!HIDDEN[k] && Object.prototype.hasOwnProperty.call(S(), k)) { const v = S()[k]; return isOfs(v) ? v.o : v === undefined ? null : v; }
        throw RP.err('AttributeError', "'" + n.name + "' (a " + n.type + ") has no property '" + k + "'" + didYouMean(k, propNames(id).concat(Object.keys(meth))));
      },
      set: (k, v) => {
        if (k === 'x' || k === 'y' || k === 'width' || k === 'height') { geoSet(id, k, v); return; }
        if (k === 'unrestrained') { unrestrain(id, bool(v)); return; }
        if (k === 'name' || k === 'type' || k === 'parent' || k === 'children' || meth[k]) throw RP.err('AttributeError', "'" + k + "' cannot be changed this way");
        if (!HIDDEN[k] && (Object.prototype.hasOwnProperty.call(S(), k) || k === 'visible' || k === 'enabled' || k === 'opacity' || k === 'rot')) { setProp(id, k, v === undefined ? null : v); return; }
        throw RP.err('AttributeError', "'" + n.name + "' (a " + n.type + ") has no property '" + k + "'" + didYouMean(k, propNames(id)));
      }
    });
    return (rpHost[id] = h);
  }
  function regIdent(n) { let s = ident(n.name), i = 1; while (rpName[s] && rpName[s] !== n.id) { i++; s = ident(n.name) + '_' + i; } rpName[s] = n.id; IP2.setGlobal(s, nodeHost(n.id)); return s; }
  function createNode(type, parentId, props) {
    const T = (P.defaults || {})[String(type).toLowerCase()]; if (!T) throw RP.err('ValueError', "unknown component type '" + type + "'. Try: " + Object.keys(P.defaults || {}).filter((k) => !MOD[k]).join(', '));
    const pid = parentId && NODES[parentId] ? parentId : ROOT.id; props = props ? Object.assign({}, props) : {};
    const nm = props.name ? String(props.name) : uniqueNm(String(type)[0].toUpperCase() + String(type).slice(1).toLowerCase()); delete props.name;
    const geo = {}; ['x', 'y', 'width', 'height'].forEach((k) => { if (props[k] !== undefined) { geo[k] = props[k]; delete props[k]; } });
    Object.keys(props).forEach((k) => { props[k] = RP.toJs(props[k]); });
    const n = { id: 'r' + (++dynN), type: String(type).toLowerCase(), name: nm, parent: pid, props: Object.assign(JSON.parse(JSON.stringify(T)), props), script: [] };
    P.nodes.push(n); NODES[n.id] = n; state[n.id] = JSON.parse(JSON.stringify(n.props)); buildTree(n, els[pid]); paint(pid);
    Object.keys(geo).forEach((k) => geoSet(n.id, k, geo[k]));
    regIdent(n); return nodeHost(n.id);
  }
  // ---------- copies: add a copy of a template object (and everything inside it) into a container, with info ----------
  const copies = new Set(), infoOf = {};
  function cloneInto(tid, cid, info) {
    const T = NODES[tid], C = NODES[cid]; if (!T || !C || tid === cid) return;
    const sub = [], walk = (id) => P.nodes.filter((n) => n.parent === id).forEach((k) => { sub.push(k); walk(k.id); }); walk(tid);
    if (sub.some((k) => k.id === cid)) return;
    const src = [T].concat(sub), map = {}; src.forEach((n) => { map[n.id] = 'r' + (++dynN); });
    const list = Array.isArray(info) ? info : null, idx = (copies.size ? 0 : 0) + kids(cid).filter((k) => copies.has(k.id)).length + 1;
    const fill = (s) => (typeof s !== 'string' || s.indexOf('{') < 0 ? s : s.replace(/\{(info|index|\d+)\}/g, (m, k) => (k === 'info' ? txt(info) : k === 'index' ? String(idx) : list ? txt(list[parseInt(k, 10) - 1]) : parseInt(k, 10) === 1 ? txt(info) : '')));
    const made = src.map((n) => {
      let js = JSON.stringify(n.script || []); Object.keys(map).forEach((o) => { js = js.split('"node":"' + o + '"').join('"node":"' + map[o] + '"').split('"node2":"' + o + '"').join('"node2":"' + map[o] + '"'); });
      const nn = { id: map[n.id], type: n.type, name: uniqueNm(n.name), parent: n === T ? cid : map[n.parent], props: JSON.parse(JSON.stringify(n.props || {})), script: JSON.parse(js) };
      Object.keys(nn.props).forEach((k) => { nn.props[k] = fill(nn.props[k]); }); if (n === T) nn.props.visible = true;
      P.nodes.push(nn); return nn;
    });
    made.forEach((nn) => { NODES[nn.id] = nn; state[nn.id] = JSON.parse(JSON.stringify(nn.props)); infoOf[nn.id] = info; if (MOD[nn.type] && nn.parent) (MODS[nn.parent] = MODS[nn.parent] || []).push({ t: nn.type, p: state[nn.id] }); (nn.script || []).forEach((st) => { if (st.blocks && st.blocks[0]) stacks.push({ owner: nn.id, blocks: st.blocks }); }); });
    copies.add(made[0].id); buildTree(made[0], els[cid]); paint(cid); if (window.KdLite === undefined) needKd();
    return made[0].id;
  }
  const copyRoot = (id) => { let n = NODES[id]; while (n && !copies.has(n.id)) n = n.parent ? NODES[n.parent] : null; return n ? n.id : null; };
  function removeNode(id) {
    const gone = new Set([id]); let more = true; while (more) { more = false; P.nodes.forEach((n) => { if (!gone.has(n.id) && gone.has(n.parent)) { gone.add(n.id); more = true; } }); }
    if (KIT) gone.forEach((g) => KIT.gone(g));
    gone.forEach((g) => { if (els[g] && els[g].parentNode) els[g].remove(); Object.keys(rpName).forEach((k) => { if (rpName[k] === g) { delete rpName[k]; if (IP2) delete IP2.G.v[k]; } }); delete els[g]; delete rpHost[g]; Object.keys(rpH).forEach((k) => { if (k.indexOf(g + ':') === 0) delete rpH[k]; }); delete NODES[g]; delete state[g]; });
    P.nodes = P.nodes.filter((n) => !gone.has(n.id));
    for (let i = stacks.length - 1; i >= 0; i--) if (gone.has(stacks[i].owner)) stacks.splice(i, 1);
    gone.forEach((g) => { copies.delete(g); delete infoOf[g]; });
  }
  const kitFns = () => { const S2 = (v) => RP.str(v); return {
    toast: RP.fn('toast', (a) => { KIT.toast(S2(a[0])); return null; }), ask: RP.fn('ask', (a) => KIT.ask(S2(a[0]), a.length > 1 ? S2(a[1]) : '')), confirm: RP.fn('confirm', (a) => KIT.confirm(S2(a[0]))), command: RP.fn('command', (a) => KIT.command(S2(a[0])).then(() => null)), copy: RP.fn('copy', (a) => KIT.copy(S2(a[0])).then(() => null)), theme: RP.fn('theme', (a) => { KIT.setTheme(S2(a[0])); KIT.refresh(); return null; }),
    open_file: RP.fn('open_file', (a) => KIT.pick(a.length ? S2(a[0]) : '').then((f) => (f ? RP.fromJs({ name: f.name, text: f.text, size: f.size }) : null))), save_file: RP.fn('save_file', (a) => { KIT.save(S2(a[0]), S2(a[1])); return null; }), shortcut: RP.fn('shortcut', (a) => { const k = S2(a[0]), reg = (f) => { rpShort.push([k, f]); }; if (a.length > 1) { reg(a[1]); return null; } return RP.fn('shortcut-decorator', (b) => { reg(b[0]); return b[0]; }); }) }; };
  const rpShort = [];
  const storeKey = (k) => 'omiapp:' + (P.name || 'app') + ':' + k;
  const timerHost = (stop) => RP.host({ type: 'Timer', get: (k) => (k === 'cancel' ? RP.fn('cancel', () => { stop(); return null; }) : undefined) });
  const httpFetch = (method) => RP.fn(method, (a, k) => {
    const url = String(a[0]); if (!/^https:\/\//i.test(url) && !/^http:\/\/(localhost|127\.0\.0\.1)/i.test(url)) throw RP.err('ValueError', 'http only talks to https:// addresses');
    const init = { method: method.toUpperCase(), credentials: 'omit', referrerPolicy: 'no-referrer', headers: {} }; const hd = RP.kwGet(k, 'headers', null); if (hd) Object.assign(init.headers, RP.toJs(hd));
    const js = RP.kwGet(k, 'json', undefined), dt = a.length > 1 ? a[1] : RP.kwGet(k, 'data', undefined);
    if (js !== undefined) { init.body = JSON.stringify(RP.toJs(js)); init.headers['Content-Type'] = 'application/json'; } else if (dt !== undefined) init.body = typeof dt === 'string' ? dt : JSON.stringify(RP.toJs(dt));
    const ac = new AbortController(), to = setTimeout(() => ac.abort(), 20000); init.signal = ac.signal;
    return fetch(url, init).then((r) => r.text().then((t) => { clearTimeout(to); return RP.host({ type: 'Response', repr: () => '<Response ' + r.status + '>', get: (n) => ({ status: r.status, ok: r.ok, text: t, url: r.url, json: RP.fn('json', () => { try { return RP.fromJs(JSON.parse(t)); } catch (e) { throw RP.err('ValueError', 'the answer is not JSON'); } }) })[n] }); }), (e) => { clearTimeout(to); throw RP.err('OSError', 'could not reach ' + url + (e && e.name === 'AbortError' ? ' (it took too long)' : '')); });
  });
  function startRipple() {
    RP = OmiRipple();
    const mods = {};
    const sayFn = RP.fn('say', (a) => { const m = a.map((x) => RP.str(x)).join(' '); if (opt.say) opt.say(m); else alert(m); return null; });
    IP2 = new RP.Interp({
      out: (t, kind) => { if (opt.print) opt.print(t, kind || 'out'); else console.log(t.replace(/\n$/, '')); },
      error: faultInfo, ask: (p) => (opt.ask ? opt.ask(p) : Promise.resolve(window.prompt ? window.prompt(p) || '' : '')),
      units: units.slice(1).reduce((o, u) => { o[String(u.name || 'unit').replace(/\.(py|rpl)$/, '')] = u.code; return o; }, {}), modules: mods, onPause: opt.onPause
    });
    // names the code can use anywhere
    const varsHost = RP.host({ type: 'vars', repr: () => RP.str(RP.fromJs(vars)), get: (k) => (k === 'keys' ? RP.fn('keys', () => Object.keys(vars)) : vars[k] === undefined ? null : vars[k]), set: (k, v) => { vars[k] = v; varChanged(); }, item: (k) => (vars[k] === undefined ? null : vars[k]), setItem: (k, v) => { vars[k] = v; varChanged(); }, has: (k) => k in vars, iter: () => Object.keys(vars), len: () => Object.keys(vars).length });
    const storage = RP.host({ type: 'storage', get: (k) => ({
      get: RP.fn('get', (a) => { try { const s = localStorage.getItem(storeKey(a[0])); return s === null ? (a.length > 1 ? a[1] : null) : RP.fromJs(JSON.parse(s)); } catch (e) { return a.length > 1 ? a[1] : null; } }),
      set: RP.fn('set', (a) => { try { localStorage.setItem(storeKey(a[0]), JSON.stringify(RP.toJs(a[1]))); } catch (e) { throw RP.err('OSError', 'could not save (the storage is full or blocked)'); } return null; }),
      delete: RP.fn('delete', (a) => { try { localStorage.removeItem(storeKey(a[0])); } catch (e) { /* blocked */ } return null; }),
      keys: RP.fn('keys', () => { const o = [], p = storeKey(''); try { for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (k.indexOf(p) === 0) o.push(k.slice(p.length)); } } catch (e) { /* blocked */ } return o; })
    })[k] });
    const after = RP.fn('after', (a) => { const f = a[1]; const t = setTimeout(() => callRp(f, []), Math.max(0, num(a[0])) * 1000); rpTimers.push(() => clearTimeout(t)); return timerHost(() => clearTimeout(t)); });
    const every = RP.fn('every', (a) => { const f = a[1]; const t = setInterval(() => callRp(f, []), Math.max(0.02, num(a[0])) * 1000); rpTimers.push(() => clearInterval(t)); return timerHost(() => clearInterval(t)); });
    const emitFn = RP.fn('emit', (a) => { emitSignal(String(a[0]), a.length > 1 ? a[1] : null); return null; });
    const appH = RP.host({ type: 'app', repr: () => '<app ' + (P.name || '') + '>', keys: () => ['say', 'emit', 'on', 'after', 'every', 'vars', 'storage', 'node', 'nodes', 'create', 'width', 'height', 'title', 'stop', 'beep'], get: (k) => ({
      ...(KIT ? kitFns() : {}), say: sayFn, emit: emitFn, after: after, every: every, vars: varsHost, storage: storage, width: root.clientWidth, height: root.clientHeight, title: P.name || '', beep: RP.fn('beep', (a) => { beep(a.length ? a[0] : 440); return null; }), stop: RP.fn('stop', () => { rpStop(); return null; }),
      on: RP.fn('on', (a) => { const reg = (name, f) => { (rpSig[name] = rpSig[name] || []).push(f); }; if (a.length > 1) { reg(String(a[0]), a[1]); return null; } return RP.fn('on-decorator', (b) => { reg(String(a[0]), b[0]); return b[0]; }); }),
      node: RP.fn('node', (a) => { const m = P.nodes.find((x) => x.name === a[0] && !MOD[x.type]); if (!m) throw RP.err('ValueError', "there is no node called '" + a[0] + "'" + didYouMean(String(a[0]), P.nodes.map((x) => x.name))); return nodeHost(m.id); }),
      nodes: P.nodes.filter((x) => !MOD[x.type]).map((x) => nodeHost(x.id)), create: RP.fn('create', (a, k) => createNode(String(a[0]), a[1] && a[1].spec ? Object.keys(rpHost).find((id) => rpHost[id] === a[1]) : null, k))
    })[k] });
    const cOk = () => canCaret(cEl), vb = (w, d) => (w == null ? d : String(w).toLowerCase());
    const cFocus = () => { try { cEl.focus({ preventScroll: true }); } catch (e) { } };
    // start(line=True) / end(line=True) or line_start() / line_end(): the edge of the line the caret is on, not the whole text
    const lineGo = (a, kw) => { const v = a.length ? a[0] : RP.kwGet(kw, 'line', false); return v === true || v === 'line'; };
    const lineEdge = (el, d) => { const c = el.selectionEnd, v = el.value; if (d < 0) return v.lastIndexOf('\n', c - 1) + 1; const n = v.indexOf('\n', c); return n < 0 ? v.length : n; };
    const caretH = RP.host({ type: 'caret', repr: () => '<user.caret>', keys: () => ['loc', 'x', 'y', 'pos', 'line', 'column', 'selected', 'text', 'insert', 'wrap', 'move', 'start', 'end', 'line_start', 'line_end', 'to', 'delete', 'select'], get: (k) => {
      switch (k) {
        case 'loc': { if (!cOk()) return [0, 0]; const v = caretLoc(cEl); return [v.x, v.y]; }
        case 'x': return cOk() ? caretLoc(cEl).x : 0; case 'y': return cOk() ? caretLoc(cEl).y : 0;
        case 'pos': return cOk() ? cEl.selectionEnd : 0; case 'text': return cOk() ? cEl.value : ''; case 'selected': return cOk() ? cEl.value.slice(cEl.selectionStart, cEl.selectionEnd) : '';
        case 'insert': return RP.fn('insert', (a, kw) => { if (!cOk()) return null; const w = vb(a[1] !== undefined ? a[1] : RP.kwGet(kw, 'where', null), 'after'); cEl.setRangeText(String(RP.str(a[0])), cEl.selectionStart, cEl.selectionEnd, w === 'before' ? 'end' : 'start'); caretInput(cEl); return null; });
        case 'wrap': return RP.fn('wrap', (a, kw) => { if (!cOk()) return null; const x = String(RP.str(a[0])), y = a[1] !== undefined ? String(RP.str(a[1])) : RP.kwGet(kw, 'after', null) != null ? String(RP.str(RP.kwGet(kw, 'after', null))) : x; caretWrap(cEl, x, y); return null; });
        case 'move': return RP.fn('move', (a) => { if (!cOk()) return null; const p = Math.max(0, Math.min(cEl.value.length, cEl.selectionEnd + Math.round(num(a[0])))); cEl.setSelectionRange(p, p); cFocus(); return null; });
        case 'line': return cOk() ? cEl.value.slice(0, cEl.selectionEnd).split('\n').length : 1;
        case 'column': return cOk() ? cEl.selectionEnd - (cEl.value.lastIndexOf('\n', cEl.selectionEnd - 1) + 1) : 0;
        case 'start': return RP.fn('start', (a, kw) => { if (cOk()) { const p = lineGo(a, kw) ? lineEdge(cEl, -1) : 0; cEl.setSelectionRange(p, p); cFocus(); } return null; });
        case 'end': return RP.fn('end', (a, kw) => { if (cOk()) { const p = lineGo(a, kw) ? lineEdge(cEl, 1) : cEl.value.length; cEl.setSelectionRange(p, p); cFocus(); } return null; });
        case 'line_start': return RP.fn('line_start', () => { if (cOk()) { const p = lineEdge(cEl, -1); cEl.setSelectionRange(p, p); cFocus(); } return null; });
        case 'line_end': return RP.fn('line_end', () => { if (cOk()) { const p = lineEdge(cEl, 1); cEl.setSelectionRange(p, p); cFocus(); } return null; });
        case 'to': return RP.fn('to', (a) => { if (!cOk()) return null; const p = Math.max(0, Math.min(cEl.value.length, Math.round(num(a[0])))); cEl.setSelectionRange(p, p); cFocus(); return null; });
        case 'delete': return RP.fn('delete', (a, kw) => { if (!cOk()) return null; const n = Math.max(0, Math.round(num(a.length ? a[0] : 1))), w = vb(a[1] !== undefined ? a[1] : RP.kwGet(kw, 'where', null), 'before'), c = cEl.selectionEnd; cEl.setRangeText('', w === 'before' ? Math.max(0, c - n) : c, w === 'before' ? c : Math.min(cEl.value.length, c + n), 'end'); caretInput(cEl); return null; });
        case 'select': return RP.fn('select', (a, kw) => { if (!cOk()) return null; const n = Math.max(0, Math.round(num(a[0]))), w = vb(a[1] !== undefined ? a[1] : RP.kwGet(kw, 'where', null), 'after'), c = cEl.selectionEnd; if (w === 'before') cEl.setSelectionRange(Math.max(0, c - n), c); else cEl.setSelectionRange(c, Math.min(cEl.value.length, c + n)); cFocus(); return null; });
      }
      return undefined;
    }, set: (k, v) => {
      // user.caret.pos = 12 moves the caret; user.caret.line = 3 goes to the start of line 3; user.caret.column = 4 moves along the line
      if (!cOk()) return; const val = cEl.value, n = Math.round(num(v));
      let p;
      if (k === 'pos') p = n;
      else if (k === 'line') { const ls = val.split('\n'); const L = Math.max(1, Math.min(ls.length, n)); p = 0; for (let i = 0; i < L - 1; i++) p += ls[i].length + 1; }
      else if (k === 'column') { const a = val.lastIndexOf('\n', cEl.selectionEnd - 1) + 1, nx = val.indexOf('\n', a), e2 = nx < 0 ? val.length : nx; p = a + Math.max(0, Math.min(e2 - a, n)); }
      else throw new Error("can't set '" + k + "'");
      p = Math.max(0, Math.min(val.length, p)); cEl.setSelectionRange(p, p); cFocus();
    } });
    IP2.setGlobal('user', RP.host({ type: 'user', repr: () => '<user>', keys: () => ['caret'], get: (k) => (k === 'caret' ? caretH : undefined) }));
    IP2.setGlobal('app', appH); IP2.setGlobal('vars', varsHost); IP2.setGlobal('storage', storage); IP2.setGlobal('say', sayFn); IP2.setGlobal('emit', emitFn); IP2.setGlobal('after', after); IP2.setGlobal('every', every);
    mods.http = new RP.Module('http', { get: httpFetch('get'), post: httpFetch('post'), put: httpFetch('put'), delete: httpFetch('delete') }); IP2.setGlobal('http', mods.http);
    P.nodes.filter((n) => !MOD[n.type]).forEach((n) => regIdent(n));
    if (opt.debug) { IP2.setBreakpoints(opt.debug.breakpoints || []); }
    const first = units[0], file = String(first.name || 'main').replace(/\.(py|rpl)$/, '');
    return IP2.runUnit(first.code, file).then(() => {
      // wire the handlers named like their node: def Button1_clicked(): ..., def on_key(key): ..., def on_signal_go(value): ...
      IP2.eachGlobal((k, v) => {
        if (!(v instanceof RP.PyFunc)) return; let m;
        if ((m = /^(.+)_(clicked|changed|submitted|toggled|tick|command|picked|opened|closed|added|selected|saved|ready|mode)$/.exec(k)) && rpName[m[1]]) addHandler(rpName[m[1]], m[2], v);
        else if (k === 'on_key') rpKey.push(v); else if (k === 'on_typed') rpTyped.push(v); else if ((m = /^on_signal_(.+)$/.exec(k))) (rpSig[m[1]] = rpSig[m[1]] || []).push(v);
      });
    });
  }
  function rpStop() { if (IP2) IP2.stop(); rpTimers.forEach((f) => f()); rpTimers.length = 0; }
  const rpRun = (src) => { if (!IP2) return Promise.resolve(); return IP2.evalLine(src).then(() => { }, (e) => reportRp(e)); };
  function rpSync(src, fnName, args) { if (!IP2) return ''; try { return plain(IP2.evalSync(src, fnName, args)); } catch (e) { reportRp(e); return ''; } }
  const startBlockCode = () => { RP = OmiRipple(); IP2 = new RP.Interp({ out: (t, k) => { if (opt.print) opt.print(t, k || 'out'); else console.log(t.replace(/\n$/, '')); }, error: faultInfo }); P.nodes.filter((n) => !MOD[n.type]).forEach((n) => regIdent(n)); };
  // ---------- go ----------
  root.textContent = '';
  if (typeof OmiKit === 'function') KIT = OmiKit({ mk: mk, txt: txt, num: num, bool: bool, state: state, els: els, NODES: NODES, P: P, opt: opt, emit: emit, emitSignal: emitSignal, setProp: setProp, root: root, vSvg: vSvg, hook: hook, idByName: (k) => idByName(k), paint: paint, relive: relive, live: live, csvRows: csvRows, needKd: () => needKd(true), mouseAt: () => ({ x: mouseC.x, y: mouseC.y }) });
  P.nodes.forEach((n) => { if (n.type === 'dialog' && !opt.design && !state[n.id].atstart) state[n.id].visible = false; });
  if (ROOT) { buildTree(ROOT, root); needKd(); watchers(); relive(); }
  if (!opt.design) {
    hook(document, 'keydown', (e) => { if (!KIT || ['Shift', 'Control', 'Alt', 'Meta'].includes(e.key)) return; let hit = false; stacks.forEach((st) => { const h = st.blocks[0]; if (h.t === 'whenshort' && KIT.keyHit(e, txt(h.key))) hit = true; }); rpShort.forEach((q) => { if (KIT.keyHit(e, q[0])) { hit = true; callRp(q[1], []); } }); if (hit) { e.preventDefault(); fire((h) => h.t === 'whenshort' && KIT.keyHit(e, txt(h.key))); } });
    const rel = (e) => { mouseC.x = e.clientX; mouseC.y = e.clientY; const r = root.getBoundingClientRect(); mouse.x = e.clientX - r.left; mouse.y = e.clientY - r.top; };
    hook(document, 'keydown', (e) => { const k = e.key.toLowerCase(); if (!keys[k]) { keys[k] = true; fire((h) => h.t === 'whenkey' && normKey(txt(h.key)) === k, k); rpKey.forEach((f) => callRp(f, [e.key])); } });
    hook(document, 'focusin', (e) => { if (canCaret(e.target) && root.contains(e.target)) cEl = e.target; });
    hook(document, 'input', (e) => { if (!prog && canCaret(e.target) && root.contains(e.target)) { cEl = e.target; fire((h) => h.t === 'whentyped', e.target.value); rpTyped.forEach((f) => callRp(f, [e.target.value])); } });
    hook(document, 'keyup', (e) => { keys[e.key.toLowerCase()] = false; });
    hook(document, 'pointermove', rel); hook(document, 'pointerdown', (e) => { rel(e); mouse.down = true; }); hook(document, 'pointerup', () => { mouse.down = false; });
    let sw = root.clientWidth, sh = root.clientHeight; const sized = () => { if (root.clientWidth !== sw || root.clientHeight !== sh) { sw = root.clientWidth; sh = root.clientHeight; fire((h) => h.t === 'whenscreen'); } };
    hook(window, 'resize', sized); if (window.ResizeObserver) { const ro = new ResizeObserver(sized); ro.observe(root); unhook.push(() => ro.disconnect()); }
  }
  const begin = () => { if (!alive) return; P.nodes.filter((n) => n.type === 'timer').forEach((n) => { if (state[n.id].running) timerSet(n.id); }); fire((h) => h.t === 'start'); };
  const bootFail = (e) => { if (e && e.rpAbort) return; if (IP2 && IP2.formatError(e)) reportRp(e); else if (opt.error) opt.error(e); else console.error(e); };
  if (!opt.design) { let boot = Promise.resolve(); if (usesSuave) boot = boot.then(() => startSuave()); if (usesRipple) boot = boot.then(() => startRipple()); else if (blockCode) startBlockCode(); boot.then(begin, (e) => { bootFail(e); begin(); }); }
  const runStack = (owner, blocks) => { const bl = blocks[0] && ['start', 'when', 'recv'].includes(blocks[0].t) ? blocks.slice(1) : blocks; run(bl, { owner: owner, sig: null }).catch((e) => opt.error && opt.error(e)); };
  return { kit: KIT, runStack: runStack, stop: () => { alive = false; rpStop(); if (window.OmiApp && SV) delete window.OmiApp; unhook.forEach((f) => f()); Object.keys(timers).forEach((k) => clearInterval(timers[k])); }, vars: () => vars, state: () => state, els: els, ripple: () => IP2, rp: () => RP };
}
if (typeof window !== 'undefined') window.OmiRT = RT;

(function () {
'use strict';
/* ---- 00-core.js ---- */
/* Omicron editor, part 1: helpers, icons, the registry of component and modifier types, and the project itself.
   A project is { name, vars, watch, nodes: [ { id, type, name, parent, props, script: [ { x, y, blocks: [] } ] } ] }.
   Components (frames, labels, buttons...) show up in the app. Modifiers (ListLayout, Padding...) are nodes too, but they only change the object they sit inside. */
// Suave (for SuaveScript nodes and the Suave blocks) is loaded on demand from next to this file when it is served as a plain script
try { if (!window.OMI_SUAVE_URL && document.currentScript && document.currentScript.src) window.OMI_SUAVE_URL = document.currentScript.src.replace(/[^\/]*$/, 'suave.js'); } catch (e) { /* inline bundle: the runtime falls back to the Radii Office address */ }
const app = document.getElementById('app');
const $ = (id) => document.getElementById(id);
const el = (t, c, h) => { const e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const clone = (o) => JSON.parse(JSON.stringify(o));
const DW = 1280, DH = 720;            // the design canvas: always 16:9, whatever size the editor panels are

// ---------- icons (all drawn with strokes, one family) ----------
// a few text-format icons the Vadivam set does not have, drawn in the same style (24 grid, round line ends) and added to the same table
{ const VX = { bold: '<path d="M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7.5a3.5 3.5 0 0 1 0 7H7z"/>', heading: '<path d="M5 5v14M19 5v14M5 12h14"/>', 'align-left': '<path d="M4 6h16M4 10h10M4 14h16M4 18h10"/>', 'align-center': '<path d="M4 6h16M7 10h10M4 14h16M7 18h10"/>', 'align-right': '<path d="M4 6h16M10 10h10M4 14h16M10 18h10"/>', 'align-justify': '<path d="M4 6h16M4 10h16M4 14h16M4 18h16"/>', orb: '<circle cx="12" cy="12" r="8"/><path d="M8.5 9.5a4.5 4.5 0 0 1 3-2.5"/><circle cx="9.5" cy="8.8" r=".6"/>', chip: '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M8 12h8"/>', 'chip-glossy': '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M7 10.5h6"/><path d="M7 13.5h10"/>', keydown: '<path d="M4 4h16v16H4z" stroke-linejoin="round"/><path d="M9 8v8M9 12l4-4M9 12l4 4"/><path d="M16 16h0"/>', 'kd-highlight': '<path d="M4 15l8-8 5 5-8 8H4z"/><path d="M13 6l2-2 5 5-2 2"/><path d="M4 21h16"/>', 'kd-wavy': '<path d="M4 17c1.5-2 3-2 4.5 0s3 2 4.5 0 3-2 4.5 0 2.5 1 2.5 1"/><path d="M8 5v8M16 5v8M8 9h8"/>', 'kd-spoiler': '<rect x="3" y="7" width="18" height="10" rx="3"/><path d="M7 12h.01M11 12h.01M15 12h.01"/>', 'kd-subtext': '<path d="M5 6h14"/><path d="M5 11h9" opacity=".6"/><path d="M5 16h6" opacity=".6"/>', 'kd-callout': '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="M7 9v6"/><path d="M11 10h6M11 14h4"/>', 'kd-toggle': '<path d="M7 9l5 6 5-6"/><rect x="3" y="4" width="18" height="16" rx="3"/>', 'kd-divider': '<path d="M3 12h4M10 12h4M17 12h4"/><path d="M12 6l1 3-1 0M12 18v-3"/>', 'kd-footnote': '<path d="M5 8h10M5 13h14M5 18h8"/><path d="M18 5v4M16.5 6.5l3 1"/>', 'kd-ink': '<path d="M12 3c3 4 6 7 6 11a6 6 0 0 1-12 0c0-4 3-7 6-11z"/><path d="M9.5 14a2.5 2.5 0 0 0 2.5 2.5"/>', 'kd-badge': '<rect x="3" y="7" width="12" height="10" rx="5"/><circle cx="8" cy="12" r="1.5"/><path d="M18 9.5l2 2.5-2 2.5"/>', 'kd-emoji': '<circle cx="12" cy="12" r="8"/><path d="M9 10h.01M15 10h.01M8.5 14a4.5 4.5 0 0 0 7 0"/>', 'kd-math': '<path d="M17 5H8l5 7-5 7h9"/><path d="M4 21c1.2 0 2-.8 2-2"/>', 'kd-caret': '<path d="M12 4v16M9 4h6M9 20h6"/>', 'kd-indent': '<path d="M4 6h16M4 18h16M11 10h9M11 14h9M4 9l3 3-3 3"/>', 'kd-checkbox': '<rect x="4" y="4" width="16" height="16" rx="4"/><path d="M8.5 12.5l2.5 2.5 4.5-5"/>', 'kd-chip-row': '<rect x="2" y="4" width="9" height="6" rx="3"/><rect x="13" y="4" width="9" height="6" rx="3"/><rect x="2" y="14" width="13" height="6" rx="3"/>' }; window.PHV_ALL = Object.assign(window.PHV_ALL || {}, VX); }
const ICONS = {
  undo: '<path d="M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3"/>', redo: '<path d="m15 14 5-5-5-5M20 9H10a6 6 0 0 0 0 12h3"/>',
  play: '<path d="M7 4.5v15l12-7.5z"/>', stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', search: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/>',
  zoomin: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5M11 8.5v5M8.5 11h5"/>', zoomout: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5M8.5 11h5"/>',
  file: '<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/>', folder: '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
  save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7V4M8 20v-6h8v6"/>', download: '<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>',
  help: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17h.01"/>',
  chevR: '<path d="m9 6 6 6-6 6"/>', chevD: '<path d="m6 9 6 6 6-6"/>', chevL: '<path d="m15 6-6 6 6 6"/>', chevU: '<path d="m6 15 6-6 6 6"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', fit: '<path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/>',
  magnet: '<path d="M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3zM6 7h4M14 7h4"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
  design: '<rect x="3" y="4" width="18" height="12" rx="2.5"/><path d="M9 20h6M12 16v4"/>', logic: '<rect x="4" y="3" width="10" height="5" rx="1.5"/><rect x="8" y="10" width="12" height="5" rx="1.5"/><rect x="4" y="17" width="9" height="4" rx="1.5"/>',
  explorer: '<circle cx="12" cy="5.5" r="2.5"/><circle cx="6" cy="17" r="2.5"/><circle cx="18" cy="17" r="2.5"/><path d="M12 8v3M12 11H6v3.5M12 11h6v3.5"/>', props: '<path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2"/><circle cx="9" cy="17" r="2"/>',
  frame: '<rect x="4" y="5" width="16" height="14" rx="2.5"/>', label: '<path d="M5 6h14M12 6v13M9 19h6"/>', button: '<rect x="3" y="8" width="18" height="9" rx="4.5"/><path d="M9 12.5h6"/>',
  image: '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><circle cx="9" cy="10" r="1.6"/><path d="m4 17 5-4 4 3 3-2 4 3"/>', input: '<rect x="3" y="7" width="18" height="10" rx="2"/><path d="M8 10v4"/>',
  checkbox: '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="m8.5 12.5 2.5 2.5 4.5-5"/>', slider: '<path d="M3 12h18"/><circle cx="14" cy="12" r="3"/>',
  timer: '<circle cx="12" cy="13" r="7.5"/><path d="M12 9v4.5l3 1.5M9.5 3h5"/>', scroll: '<rect x="4" y="4" width="16" height="16" rx="2.5"/><path d="M17 8v6"/>',
  screen: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M9 20h6M12 16v4"/>',
  mlist: '<path d="M4 6h16M4 12h16M4 18h16"/>', mgrid: '<rect x="4" y="4" width="7" height="7" rx="1.2"/><rect x="13" y="4" width="7" height="7" rx="1.2"/><rect x="4" y="13" width="7" height="7" rx="1.2"/><rect x="13" y="13" width="7" height="7" rx="1.2"/>',
  mpad: '<rect x="3.5" y="3.5" width="17" height="17" rx="2"/><rect x="8" y="8" width="8" height="8" rx="1"/>', maspect: '<path d="M3 7h18v10H3z"/><path d="M7 11v2h2M17 13v-2h-2"/>',
  msize: '<path d="M4 5v14M20 5v14M7 12h10M10 9l-3 3 3 3M14 9l3 3-3 3"/>', mpos: '<circle cx="12" cy="12" r="3"/><path d="M12 3v4M12 17v4M3 12h4M17 12h4"/>',
  cUI: '<rect x="3.5" y="3.5" width="7.5" height="9" rx="1.5"/><rect x="13" y="3.5" width="7.5" height="5" rx="1.5"/><rect x="13" y="11" width="7.5" height="9.5" rx="1.5"/><rect x="3.5" y="15" width="7.5" height="5.5" rx="1.5"/>',
  cLayout: '<rect x="3.5" y="4" width="17" height="16" rx="2"/><path d="M3.5 10h17M10 10v10"/>', cMedia: '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><path d="m10 9.5 5 2.5-5 2.5z"/>',
  cInput: '<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="M7.5 10v4M11 12h6"/>', cUtility: '<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>',
  cModifiers: '<path d="M4 8h10M18 8h2M4 16h2M10 16h10"/><circle cx="16" cy="8" r="2"/><circle cx="8" cy="16" r="2"/>',
  cNavigation: '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>', cGame: '<rect x="3" y="8" width="18" height="9" rx="4.5"/><path d="M8 10.5v4M6 12.5h4M16 12h.01M18 13.5h.01"/>',
  cExtensions: '<path d="M9 4h4v3a2 2 0 1 1 0 4h-4v3a2 2 0 1 0 0 4H5V4z"/><path d="M13 11h6v9h-6"/>',
  Events: '<path d="M13 3 5 13h6l-1 8 8-10h-6z"/>', Control: '<path d="M4 12a8 8 0 0 1 14-5l2 2M20 12a8 8 0 0 1-14 5l-2-2M20 4v5h-5M4 20v-5h5"/>',
  Nodes: '<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>', Signals: '<path d="M5 12a7 7 0 0 1 14 0M8 12a4 4 0 0 1 8 0M12 12v8"/>',
  Variables: '<path d="M7 5c-2 3-2 11 0 14M17 5c2 3 2 11 0 14M10 9l4 6M14 9l-4 6"/>', Operators: '<path d="M8 5v8M4 9h8M14 8h6M4 19h16"/>', Output: '<path d="M4 5h16v11H9l-5 4z"/>',
  App: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 9h18M7 6.5h.01M10 6.5h.01M8 13h8M8 16h5"/>', Text: '<path d="M5 7V5h14v2M12 5v14M9 19h6"/>', Functions: '<path d="M15 5c-3-1-4 1-4.500 4L9 17c-.5 2.500-2 3-4 2M7 11h7M15 12l5 6M20 12l-5 6"/>',
  Sensing: '<path d="M5 3l14 8-6 2-3 6z"/>', Lists: '<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>', panelL: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M9 4v16"/>', panelR: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M15 4v16"/>',
  reset: '<path d="M4 12a8 8 0 1 0 3-6.2M4 4v4h4"/>',
  hammer: '<path d="M5 19.5 12.8 11.7"/><path d="M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z"/>',
  cHTML: '<path d="m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14"/>', Suave: '<path d="M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1"/>', cSuave: '<path d="M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1"/>',
  terminal: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="m7 9 3 3-3 3M13 15h4"/>', warn: '<path d="M12 3 2.5 20h19z"/><path d="M12 10v4.5M12 17.5v.1"/>', bug: '<rect x="8" y="8" width="8" height="12" rx="4"/><path d="M9 8a3 3 0 0 1 6 0M4 12h4M16 12h4M5 18l3-2M19 18l-3-2M5 6l3 2M19 6l-3 2"/>',
  stepover: '<path d="M4 14a8 8 0 0 1 16 0"/><path d="m16 11 4 3-4 3"/><circle cx="12" cy="19" r="1.2"/>', stepin: '<path d="M12 4v10"/><path d="m8 10 4 4 4-4"/><circle cx="12" cy="19" r="1.2"/>', stepout: '<path d="M12 14V4"/><path d="m8 8 4-4 4 4"/><circle cx="12" cy="19" r="1.2"/>',
  Code: '<path d="m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14"/>',
  heading: '<path d="M5 5v14M5 12h10M15 5v14"/>', paragraph: '<path d="M4 6h16M4 10h16M4 14h16M4 18h9"/>', link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  list: '<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>', table: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 10h18M9 5v14"/>',
  code: '<path d="m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14"/>', embed: '<rect x="3" y="4" width="18" height="16" rx="2.5"/><path d="M3 9h18"/>', audio: '<path d="M4 10v4M8 7v10M12 4v16M16 8v8M20 11v2"/>',
  progress: '<rect x="3" y="9" width="18" height="6" rx="3"/><path d="M6 12h6"/>', select: '<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="m14 11 2 2 2-2"/>', radio: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.5"/>',
  canvas: '<rect x="3" y="4" width="18" height="16" rx="2.5"/><path d="M6.5 15c2-5 3.5 1 5.5-3s3 1 5.5-2"/>',
  divider: '<path d="M4 12h16"/>', textarea: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 9h10M7 13h6"/>', html: '<path d="M7 4 4 20M17 4l3 16M10 9h6M9 15h7"/>'
};
const ic = (n) => '<svg viewBox="0 0 24 24" aria-hidden="true">' + (ICONS[n] || '') + '</svg>';

// ---------- the registry: categories and types (extensions add to these with OmiBuilder.register) ----------
const TYPES = {}, SCHEMA = {};
const DESIGN_CATS = [
  { id: 'UI', name: 'UI', icon: 'cUI' }, { id: 'Apps', name: 'App kit', icon: 'screen' }, { id: 'Layout', name: 'Layout', icon: 'cLayout' }, { id: 'Media', name: 'Media', icon: 'cMedia' }, { id: 'Input', name: 'Input', icon: 'cInput' },
  { id: 'HTML', name: 'HTML', icon: 'cHTML' }, { id: 'Navigation', name: 'Navigation', icon: 'cNavigation' }, { id: 'Game', name: 'Game', icon: 'cGame' }, { id: 'Utility', name: 'Utility', icon: 'cUtility' },
  { id: 'Modifiers', name: 'Modifiers', icon: 'cModifiers', neutral: true }, { id: 'Extensions', name: 'Extensions', icon: 'cExtensions' }
];
/* def: { name, cat, group, kind: 'component' | 'modifier', icon, tip, props, fresh (props only for new ones), events, container, geo: { w, h, always }, hidden, attach: 'container' | 'geo' (modifiers), schema } */
function register(id, def) { TYPES[id] = def; SCHEMA[id] = def.schema || []; if (def.icon && !ICONS[def.icon]) ICONS[def.icon] = ICONS.frame; return def; }
function registerCategory(c) { if (!DESIGN_CATS.some((x) => x.id === c.id)) DESIGN_CATS.push(c); if (c.icon && !ICONS[c.icon]) ICONS[c.icon] = ICONS.cExtensions; }
const designCats = () => DESIGN_CATS.filter((c) => Object.keys(TYPES).some((k) => !TYPES[k].hidden && TYPES[k].cat === c.id));
const isMod = (n) => !!(n && TYPES[n.type] && TYPES[n.type].kind === 'modifier');
const isCont = (n) => !!(n && TYPES[n.type] && TYPES[n.type].container);
const isGeo = (n) => !!(n && TYPES[n.type] && TYPES[n.type].geo);

/* Looks for text boxes and frames: pick one, and the accent color tints it. The ids are CSS class names in the runtime (.rt-ls-<id> and .rt-fs-<id>), so exported apps carry them. [id, name, previewOnDark] */
const LABEL_STYLES = [['', 'Plain'], ['heading', 'Heading'], ['caption', 'Caption'], ['marker', 'Highlighter'], ['badge', 'Badge'], ['pillline', 'Pill outline'], ['underline', 'Underline'], ['gradient', 'Gradient text'], ['shadow', 'Soft shadow'], ['neon', 'Neon', 1], ['outline', 'Outline text'], ['retro', 'Retro shadow'], ['emboss', 'Letterpress'], ['sticker', 'Sticker'], ['note', 'Sticky note'], ['quote', 'Quote'], ['code', 'Code', 1], ['glass', 'Glass', 1], ['ribbon', 'Ribbon'], ['gel', 'Gel pill']];
const FRAME_STYLES = [['', 'Plain'], ['card', 'Card'], ['glass', 'Glass', 1], ['outline', 'Outline'], ['dashed', 'Dashed'], ['soft', 'Soft tint'], ['gradient', 'Gradient'], ['gel', 'Gel'], ['neumorph', 'Raised'], ['inset', 'Pressed'], ['pop', 'Pop shadow'], ['banner', 'Banner'], ['stripes', 'Stripes'], ['dots', 'Dots'], ['grid', 'Grid paper'], ['neon', 'Neon', 1], ['paper', 'Lined paper'], ['stack', 'Card stack'], ['bubble', 'Speech bubble'], ['glow', 'Glow', 1], ['ticket', 'Ticket']];
// Looks for the fields people type in (Input, Text area, Dropdown): the id is a CSS class in the runtime (.rt-is-<id>), so exported apps keep it. [id, name]
const INPUT_STYLES = [['', 'Plain'], ['concrete', 'Concrete'], ['glass', 'Water glass'], ['pill', 'Pill'], ['underline', 'Underline'], ['outline', 'Outline'], ['soft', 'Soft tint'], ['inset', 'Pressed'], ['lane', 'Lane rope'], ['float', 'Float'], ['neon', 'Neon', 1], ['retro', 'Retro']];
// Looks for buttons: the id is a CSS class in the runtime (.rt-bs-<id>), so exported apps keep it. [id, name, previewOnDark]
const BUTTON_STYLES = [['', 'Plain'], ['pill', 'Pill'], ['outline', 'Outline'], ['soft', 'Soft tint'], ['gel', 'Gel'], ['glass', 'Glass', 1], ['neumorph', 'Raised'], ['inset', 'Pressed'], ['pop', 'Pop shadow'], ['retro', 'Retro'], ['neon', 'Neon', 1], ['gradient', 'Gradient'], ['keycap', 'Keycap'], ['underline', 'Link'], ['ghost', 'Ghost'], ['sticker', 'Sticker']];
const ORB_STYLES = [['k-bubble', 'Bubble'], ['k-drop', 'Drop'], ['k-split', 'Split'], ['k-rim', 'Rim'], ['k-aero', 'Aero'], ['k-orb', 'Orb'], ['k-pop', 'Pop'], ['k-toast', 'Toast'], ['k-circled', 'Circled'], ['k-mark', 'Mark'], ['k-wobble', 'Wobble'], ['k-dark', 'Dark'], ['k-aqua', 'Aqua'], ['k-tide', 'Tide'], ['k-well', 'Well'], ['k-glint', 'Glint'], ['k-backlit', 'Backlit'], ['k-prism', 'Prism'], ['k-select', 'Select'], ['glow', 'Glow'], ['pearl', 'Pearl'], ['glass', 'Glass ring'], ['frost', 'Frost'], ['deep', 'Deep', 1], ['aqua', 'Aqua'], ['dew', 'Dewdrop'], ['candy', 'Candy'], ['flat', 'Flat'], ['gelorb', 'Gel Orb'], ['bubble', 'Gel Bubble'], ['gelaero', 'Gel Aero'], ['sorbet', 'Sorbet']];
const BSTYLE = ['bstyle', 'Style', 'stylepick', 'Appearance', { styles: 'button' }], ACCENT_B = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.bstyle }];
const ISTYLE = ['istyle', 'Style', 'stylepick', 'Appearance', { styles: 'input' }], ACCENT_I = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.istyle }];
const LSTYLE = ['lstyle', 'Style', 'stylepick', 'Appearance', { styles: 'label' }], FSTYLE = ['fstyle', 'Style', 'stylepick', 'Appearance', { styles: 'frame' }];
const ACCENT_L = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.lstyle }], ACCENT_F = ['accent', 'Accent color', 'color', 'Appearance', { show: (p) => !!p.fstyle }];
const SIDES = [['dir', 'Direction', ['column', 'row'], 'Layout'], ['gap', 'Gap', 'num', 'Layout'], ['padding', 'Padding', 'num', 'Layout'], ['align', 'Align items', ['center', 'start', 'end', 'stretch'], 'Layout'], ['justify', 'Justify', ['start', 'center', 'end', 'between'], 'Layout']];
const stackOnly = { show: (p, n) => arrangeOf(n.id) === 'stack' };
const sideRows = () => SIDES.map((s) => s.concat([stackOnly]));
const OPACITY = ['opacity', 'Opacity', 'num', 'Appearance', { min: 0, max: 1, step: 0.1, def: 1 }];
const BLUR = ['blur', 'Background blur', 'num', 'Appearance', { min: 0, max: 60, step: 1, def: 0 }];
const VISIBLE = ['visible', 'Visible', 'bool', 'Behavior'];

register('screen', { name: 'Screen', cat: 'UI', kind: 'component', icon: 'screen', hidden: true, container: true, tip: 'The whole app', props: { bg: '#ffffff', dir: 'column', gap: 12, padding: 18, align: 'center', justify: 'start' }, events: [],
  schema: [['bg', 'Background', 'color', 'Appearance'], ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows()) });
register('box', { name: 'Frame', cat: 'UI', group: 'Basic', kind: 'component', icon: 'frame', container: true, tip: 'A box that holds other objects', geo: { w: 260, h: 160, always: true },
  props: { dir: 'column', gap: 10, padding: 8, bg: '', radius: 0, align: 'center', justify: 'start', visible: true }, fresh: { free: true, bg: '#2f3b63', radius: 10 }, events: [],
  schema: [FSTYLE, ACCENT_F, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.fstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, BLUR, ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows(), [VISIBLE]) });
register('label', { name: 'Label', cat: 'UI', group: 'Basic', kind: 'component', icon: 'label', tip: 'Text on the screen', geo: { w: 240, h: 44 },
  props: { text: 'Hello!', size: 22, color: '#14161f', bold: true, align: 'center', kd: false, visible: true }, fresh: { color: '#ffffff', valign: 'middle' }, events: [],
  schema: [['text', 'Text', 'area', 'Appearance'], LSTYLE, ACCENT_L, ['kd', 'Keydown', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], ['bold', 'Bold', 'bool', 'Appearance'], ['align', 'Text align', ['left', 'center', 'right', 'justify'], 'Appearance'], ['valign', 'Vertical align', ['top', 'middle', 'bottom'], 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('button', { name: 'Button', cat: 'UI', group: 'Basic', kind: 'component', icon: 'button', tip: 'Something to press', geo: { w: 160, h: 52 },
  props: { text: 'Press me', align: 'center', icon: '', bg: '#4c97ff', color: '#ffffff', radius: 12, size: 16, enabled: true, visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['align', 'Text align', ['left', 'center', 'right'], 'Appearance'], ['padx', 'Padding left and right (px)', 'opt', 'Appearance', { min: 0 }], ['pady', 'Padding top and bottom (px)', 'opt', 'Appearance', { min: 0 }], ['icon', 'Icon (optional)', 'vicon', 'Appearance'], BSTYLE, ACCENT_B, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.bstyle }], ['color', 'Text color', 'color', 'Appearance', { show: (p) => !p.bstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0, show: (p) => !p.bstyle }], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], OPACITY, BLUR, ['enabled', 'Interactable', 'bool', 'Behavior'], VISIBLE] });
register('orb', { name: 'Orb', cat: 'UI', group: 'Basic', kind: 'component', icon: 'button', tip: 'A glossy Keydown orb: a round gel button you can press', geo: { w: 56, h: 56 },
  props: { ostyle: 'pearl', accent: '#19c3e6', icon: '', text: '', dia: 52, size: 22, color: '', enabled: true, visible: true }, events: [['clicked', 'is clicked']],
  schema: [['ostyle', 'Orb style', 'stylepick', 'Appearance', { styles: 'orb' }], ['accent', 'Orb color', 'color', 'Appearance'], ['dia', 'Orb size', 'num', 'Appearance', { min: 12 }], ['icon', 'Icon (optional)', 'vicon', 'Appearance'], ['text', 'Text (optional)', 'text', 'Appearance'], ['size', 'Icon / text size', 'num', 'Appearance', { min: 4 }], ['color', 'Icon / text color', 'color', 'Appearance'], ['enabled', 'Can be pressed', 'bool', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('canvas', { name: 'Canvas', cat: 'Media', group: 'Pictures', kind: 'component', icon: 'canvas', tip: 'A drawing canvas (pen and eraser) or a text canvas that shows Dark Keydown', geo: { w: 360, h: 240, always: true },
  props: { mode: 'draw', bg: '', radius: 12, pen: '#1b2033', penSize: 4, tool: 'pen', canDraw: true, text: '# Hello!\n\nWrite **Keydown** here.', tbg: '#1b2033', headers: 'plain', look: 'humidnotes', accent: '#5eead4', color: '', size: 17, pad: 16, editable: false, visible: true }, events: [['drawn', 'gets a stroke (draw canvas)'], ['changed', 'text changes (text canvas)']],
  schema: [['mode', 'Kind of canvas', ['draw', 'text'], 'Canvas'], ['bg', 'Background', 'color', 'Appearance', { show: (p) => p.mode !== 'text' }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }],
    ['pen', 'Pen color', 'color', 'Drawing', { show: (p) => p.mode !== 'text' }], ['penSize', 'Pen size', 'num', 'Drawing', { min: 1, show: (p) => p.mode !== 'text' }], ['tool', 'Tool', ['pen', 'eraser'], 'Drawing', { show: (p) => p.mode !== 'text' }], ['canDraw', 'People can draw', 'bool', 'Drawing', { show: (p) => p.mode !== 'text' }],
    ['text', 'Text', 'area', 'Text', { show: (p) => p.mode === 'text' }], ['tbg', 'Background color', 'color', 'Text', { show: (p) => p.mode === 'text' }], ['headers', 'Headers', ['plain', 'styled'], 'Text', { show: (p) => p.mode === 'text' }], ['look', 'Look', ['humidnotes', 'classic'], 'Text', { show: (p) => p.mode === 'text' }], ['accent', 'Accent color', 'color', 'Text', { show: (p) => p.mode === 'text' && p.look !== 'classic' }], ['color', 'Text color', 'color', 'Text', { show: (p) => p.mode === 'text' }], ['size', 'Text size', 'num', 'Text', { min: 1, show: (p) => p.mode === 'text' }], ['pad', 'Padding', 'num', 'Text', { min: 0, show: (p) => p.mode === 'text' }], ['editable', 'People can edit', 'bool', 'Text', { show: (p) => p.mode === 'text' }],
    OPACITY, BLUR, VISIBLE] });
register('vicon', { name: 'Icon', cat: 'Media', group: 'Pictures', kind: 'component', icon: 'image', tip: 'A Vadivam icon (pick one from the library)', geo: { w: 64, h: 64, always: true },
  props: { name: 'star', size: 40, color: '#ffffff', stroke: 1.6, visible: true }, events: [],
  schema: [['name', 'Icon', 'vicon', 'Appearance'], ['size', 'Icon size', 'num', 'Appearance', { min: 4 }], ['color', 'Color', 'color', 'Appearance'], ['stroke', 'Line thickness', 'num', 'Appearance', { min: 0.5, max: 4, step: 0.1 }], OPACITY, BLUR, VISIBLE] });
register('picture', { name: 'Image', cat: 'Media', group: 'Pictures', kind: 'component', icon: 'image', tip: 'An emoji or a picture from a web address', geo: { w: 128, h: 128, always: true },
  props: { emoji: '🌈', src: '', size: 72, visible: true }, events: [],
  schema: [['emoji', 'Emoji', 'text', 'Appearance'], ['src', 'Picture address', 'text', 'Appearance'], ['size', 'Emoji size', 'num', 'Appearance', { min: 1 }], OPACITY, BLUR, VISIBLE] });
register('scroll', { name: 'ScrollingFrame', cat: 'Layout', group: 'Containers', kind: 'component', icon: 'scroll', container: true, tip: 'A frame that scrolls when its contents are bigger', geo: { w: 280, h: 220, always: true },
  props: { dir: 'column', gap: 8, padding: 8, bg: '', radius: 0, align: 'stretch', justify: 'start', visible: true }, fresh: { bg: '#2f3b63', radius: 10 }, events: [],
  schema: [FSTYLE, ACCENT_F, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.fstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, BLUR, ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows(), [VISIBLE]) });
register('input', { name: 'Input', cat: 'Input', group: 'Basic', kind: 'component', icon: 'input', tip: 'A box people type in', geo: { w: 260, h: 44 }, props: { value: '', placeholder: 'Type here...', type: 'text', visible: true }, events: [['changed', 'changes'], ['submitted', 'is submitted (Enter)']],
  schema: [ISTYLE, ACCENT_I, ['bg', 'Background color', 'color', 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], ['value', 'Text', 'text', 'Appearance'], ['placeholder', 'Hint', 'text', 'Appearance'], ['type', 'Kind of text', ['text', 'password', 'number', 'email', 'search', 'url'], 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('checkbox', { name: 'Checkbox', cat: 'Input', group: 'Basic', kind: 'component', icon: 'checkbox', tip: 'A box to tick', geo: { w: 180, h: 32 }, props: { text: 'Tick me', checked: false, visible: true }, events: [['toggled', 'is toggled']],
  schema: [['text', 'Text', 'text', 'Appearance'], OPACITY, BLUR, ['checked', 'Ticked', 'bool', 'Behavior'], VISIBLE] });
register('slider', { name: 'Slider', cat: 'Input', group: 'Basic', kind: 'component', icon: 'slider', tip: 'Slide to pick a number', geo: { w: 240, h: 28 }, props: { value: 50, min: 0, max: 100, visible: true }, events: [['changed', 'changes']],
  schema: [['value', 'Value', 'num', 'Behavior'], ['min', 'Min', 'num', 'Behavior'], ['max', 'Max', 'num', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('timer', { name: 'Timer', cat: 'Utility', group: 'Basic', kind: 'component', icon: 'timer', tip: 'Ticks again and again (not shown in the app)', props: { interval: 1000, running: false, repeat: true }, events: [['tick', 'ticks']],
  schema: [['interval', 'Every (ms)', 'num', 'Behavior', { min: 20 }], ['running', 'Running', 'bool', 'Behavior'], ['repeat', 'Repeat', 'bool', 'Behavior']] });
// ---- real HTML elements: headings, paragraphs, links, lists, tables, pictures, forms, media and embeds (exported apps keep the real tags) ----
const TXT_ALIGN = ['align', 'Text align', ['left', 'center', 'right', 'justify'], 'Appearance'];
register('heading', { name: 'Heading', cat: 'HTML', group: 'Text', kind: 'component', icon: 'heading', tip: 'A real <h1> to <h6> heading', geo: { w: 420, h: 56 }, props: { text: 'A heading', level: '1', color: '#14161f', align: 'left', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['level', 'Level (h1 to h6)', ['1', '2', '3', '4', '5', '6'], 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], TXT_ALIGN, OPACITY, BLUR, VISIBLE] });
register('paragraph', { name: 'Paragraph', cat: 'HTML', group: 'Text', kind: 'component', icon: 'paragraph', tip: 'A real <p> paragraph of text', geo: { w: 420, h: 90 }, props: { text: 'Some text for people to read.', size: 16, color: '#14161f', align: 'left', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], TXT_ALIGN, OPACITY, BLUR, VISIBLE] });
register('link', { name: 'Link', cat: 'HTML', group: 'Text', kind: 'component', icon: 'link', tip: 'A real <a> link to a web address', geo: { w: 240, h: 36 }, props: { text: 'Radii Office', href: 'https://radii-office.com', newtab: true, size: 16, color: '#0b6bcb', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['text', 'Text', 'text', 'Appearance'], ['href', 'Web address', 'text', 'Behavior'], ['newtab', 'Open in a new tab', 'bool', 'Behavior'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('list', { name: 'List', cat: 'HTML', group: 'Text', kind: 'component', icon: 'list', tip: 'A real <ul> or <ol> list: one item per line', geo: { w: 300, h: 130 }, props: { items: 'First item\nSecond item\nThird item', ordered: false, size: 16, color: '#14161f', visible: true }, events: [['clicked', 'is clicked']],
  schema: [['items', 'Items (one per line)', 'area', 'Appearance'], ['ordered', 'Numbered', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('table', { name: 'Table', cat: 'HTML', group: 'Data', kind: 'component', icon: 'table', tip: 'A real <table> made from rows of comma separated values', geo: { w: 420, h: 150 }, props: { data: 'Name,Score\nAda,10\nGrace,12', header: true, striped: true, size: 15, color: '#14161f', visible: true }, events: [],
  schema: [['data', 'Data (CSV: one row per line)', 'area', 'Appearance'], ['header', 'First row is a header', 'bool', 'Appearance'], ['striped', 'Striped rows', 'bool', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('codeblock', { name: 'Code block', cat: 'HTML', group: 'Text', kind: 'component', icon: 'code', tip: 'A real <pre><code> block for code', geo: { w: 420, h: 120 }, props: { text: 'print("Hello from Suave!")', size: 14, color: '#e2e8f0', bg: '#0f172a', visible: true }, events: [],
  schema: [['text', 'Code', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], ['bg', 'Background', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('himage', { name: 'HTML Image', cat: 'HTML', group: 'Media', kind: 'component', icon: 'image', tip: 'A real <img> picture from a web address', geo: { w: 240, h: 160 }, props: { src: '', alt: 'A picture', fit: 'contain', radius: 0, visible: true }, events: [['clicked', 'is clicked']],
  schema: [['src', 'Picture address (https)', 'text', 'Appearance'], ['alt', 'Description (alt text)', 'text', 'Behavior'], ['fit', 'Fit', ['contain', 'cover', 'fill'], 'Appearance'], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], OPACITY, BLUR, VISIBLE] });
register('video', { name: 'Video', cat: 'HTML', group: 'Media', kind: 'component', icon: 'cMedia', tip: 'A real <video> player (https address)', geo: { w: 360, h: 220 }, props: { src: '', controls: true, loop: false, muted: false, visible: true }, events: [],
  schema: [['src', 'Video address (https)', 'text', 'Appearance'], ['controls', 'Show controls', 'bool', 'Behavior'], ['loop', 'Loop', 'bool', 'Behavior'], ['muted', 'Muted', 'bool', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('audio', { name: 'Audio', cat: 'HTML', group: 'Media', kind: 'component', icon: 'audio', tip: 'A real <audio> player (https address)', geo: { w: 320, h: 54 }, props: { src: '', controls: true, loop: false, visible: true }, events: [],
  schema: [['src', 'Sound address (https)', 'text', 'Appearance'], ['controls', 'Show controls', 'bool', 'Behavior'], ['loop', 'Loop', 'bool', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('embed', { name: 'Embed', cat: 'HTML', group: 'Media', kind: 'component', icon: 'embed', tip: 'A real <iframe> that shows another web page (locked in a sandbox)', geo: { w: 420, h: 280 }, props: { src: '', title: 'Embedded page', visible: true }, events: [],
  schema: [['src', 'Page address (https)', 'text', 'Appearance'], ['title', 'Title', 'text', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('htmlblock', { name: 'HTML block', cat: 'HTML', group: 'Text', kind: 'component', icon: 'html', tip: 'Your own HTML. Safe tags only (no scripts)', geo: { w: 420, h: 150 }, props: { html: '<p>Write <b>HTML</b> here. Safe tags only.</p>', color: '#14161f', size: 16, visible: true }, events: [],
  schema: [['html', 'HTML', 'area', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 1 }], ['color', 'Text color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('divider', { name: 'Divider', cat: 'HTML', group: 'Text', kind: 'component', icon: 'divider', tip: 'A real <hr> line', geo: { w: 420, h: 12 }, props: { color: '#cbd5e1', visible: true }, events: [],
  schema: [['color', 'Color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('progress', { name: 'Progress', cat: 'HTML', group: 'Form', kind: 'component', icon: 'progress', tip: 'A real <progress> bar', geo: { w: 280, h: 24 }, props: { value: 40, max: 100, visible: true }, events: [],
  schema: [['value', 'Value', 'num', 'Behavior'], ['max', 'Max', 'num', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('select', { name: 'Dropdown', cat: 'HTML', group: 'Form', kind: 'component', icon: 'select', tip: 'A real <select> menu: one choice per line (or label|value)', geo: { w: 240, h: 40 }, props: { options: 'Red\nGreen\nBlue', value: 'Red', visible: true }, events: [['changed', 'changes']],
  schema: [ISTYLE, ACCENT_I, ['bg', 'Background color', 'color', 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], ['options', 'Choices (one per line)', 'area', 'Appearance'], ['value', 'Chosen value', 'text', 'Behavior'], OPACITY, BLUR, VISIBLE] });
register('textarea', { name: 'Text area', cat: 'HTML', group: 'Form', kind: 'component', icon: 'textarea', tip: 'A real <textarea> for longer text', geo: { w: 320, h: 110 }, props: { value: '', placeholder: 'Write here...', visible: true }, events: [['changed', 'changes']],
  schema: [ISTYLE, ACCENT_I, ['bg', 'Background color', 'color', 'Appearance'], ['color', 'Text color', 'color', 'Appearance'], ['value', 'Text', 'area', 'Appearance'], ['placeholder', 'Hint', 'text', 'Appearance'], OPACITY, BLUR, VISIBLE] });
register('radio', { name: 'Radio group', cat: 'HTML', group: 'Form', kind: 'component', icon: 'radio', tip: 'Real radio buttons: one choice per line', geo: { w: 240, h: 100 }, props: { options: 'Small\nMedium\nLarge', value: 'Medium', color: '#14161f', visible: true }, events: [['changed', 'changes']],
  schema: [['options', 'Choices (one per line)', 'area', 'Appearance'], ['value', 'Chosen value', 'text', 'Behavior'], ['color', 'Text color', 'color', 'Appearance'], OPACITY, BLUR, VISIBLE] });
// ---- Suave: run a Suave script inside the app (it can read and change nodes, send signals and use variables) ----
register('suave', { name: 'SuaveScript', cat: 'Utility', group: 'Code', kind: 'component', icon: 'cSuave', tip: 'Suave code that runs when the app starts (not shown in the app)', props: { code: '// Suave runs when the app starts.\napp_say("Hello from Suave!")\n\nfn double(n) { n * 2 }' }, events: [],
  schema: [['code', 'Suave code', 'area', 'Code']] });
// ---- the app kit: what big apps are made of ----
const INFO = (k, l) => [k, l, 'info', 'Info', { show: () => false }], KITACC = ['accent', 'Accent color (empty: from the theme)', 'color', 'Appearance'];
const RIBBON0 = '# Write\n## Font\n? Font | font | JetBrains Mono, Inter, Lora, Roboto | 130\nn Size | size\n/\n. bold | Bold | bold\n. italic | Italic | italic\n. underline | Underline | underline\n~ baseline | Text color | color\n## Styles\n! normal | Normal | style:p\n! h1 | Heading 1 | style:h1\n! h2 | Heading 2 | style:h2\n# Insert\n## Things\n! table | Table | table\n! image | Picture | picture\n! link | Link | link\n! blocks | Blocks |\n  Chart | chart\n  Steps | steps\n  Note | note';
register('document', { name: 'Document', cat: 'Apps', group: 'Documents', kind: 'component', icon: 'paragraph', tip: 'A page people write on: real pages, every Keydown style, tables, pictures, tracked changes, find, export and a library', geo: { w: 720, h: 480, always: true },
  props: { text: '', title: 'Untitled', mode: 'visual', layout: 'pages', paper: 'letter', orient: 'portrait', margin: 96, font: 'JetBrains Mono', size: 16, spacing: 1.7, zoom: 1, page: '', ink: '', desk: '', look: 'keydown', accent: '', placeholder: 'Start typing your rich document text here...', header: '', footer: '', numbers: false, watermark: '', border: '', dark: false, plain: false, readonly: false, autosave: true, spell: true, goal: 0, words: 0, characters: 0, paragraphs: 0, pages: 1, current: 1, minutes: 0, goalpct: 0, selected: '', block: '', saved: '', visible: true },
  events: [['changed', 'text changes'], ['selected', 'selection changes'], ['saved', 'is saved'], ['opened', 'opens a document'], ['mode', 'switches Visual / Source'], ['ready', 'is ready']],
  schema: [['title', 'Name of the document', 'text', 'Document'], ['text', 'Starting text (Keydown)', 'area', 'Document'], ['placeholder', 'Hint', 'text', 'Document'], ['mode', 'Mode', ['visual', 'source'], 'Document'], ['autosave', 'Save by itself (library)', 'bool', 'Document'], ['readonly', 'Only for reading', 'bool', 'Document'], ['spell', 'Check spelling', 'bool', 'Document'], ['goal', 'Word goal', 'num', 'Document'],
    ['layout', 'Layout', ['pages', 'continuous', 'pageless'], 'Page'], ['paper', 'Paper', ['letter', 'a4', 'legal', 'a5', 'tabloid'], 'Page'], ['orient', 'Direction', ['portrait', 'landscape'], 'Page'], ['margin', 'Margin (px)', 'num', 'Page', { min: 0 }], ['header', 'Header ({page}, {title}...)', 'text', 'Page'], ['footer', 'Footer', 'text', 'Page'], ['numbers', 'Page numbers', 'bool', 'Page'], ['watermark', 'Watermark', 'text', 'Page'], ['border', 'Border', ['', 'thin', 'double', 'dashed', 'accent'], 'Page'], ['zoom', 'Zoom (1 is 100%)', 'num', 'Page', { min: 0.2, max: 4, step: 0.1 }],
    ['font', 'Font', 'text', 'Appearance'], ['size', 'Text size', 'num', 'Appearance', { min: 6 }], ['spacing', 'Line spacing', 'num', 'Appearance', { min: 0.8, step: 0.1 }], ['page', 'Paper color', 'color', 'Appearance'], ['ink', 'Text color', 'color', 'Appearance'], ['desk', 'Color around the page', 'color', 'Appearance'], ['dark', 'Dark page', 'bool', 'Appearance'], ['plain', 'Plain headings', 'bool', 'Appearance'], ['look', 'Keydown look', ['keydown', 'humidnotes'], 'Appearance'], ['accent', 'Accent for the Humidnotes look (empty: from the theme)', 'color', 'Appearance'], OPACITY, VISIBLE,
    INFO('words'), INFO('characters'), INFO('paragraphs'), INFO('pages'), INFO('current'), INFO('minutes'), INFO('goalpct'), INFO('selected'), INFO('block'), INFO('saved')] });
register('ribbon', { name: 'Ribbon', cat: 'Apps', group: 'Commands', kind: 'component', icon: 'cNavigation', tip: 'Tabs full of buttons, like Word. Each button runs a command', geo: { w: 720, h: 40, always: true },
  props: { items: '', target: '', logo: 'file', logocmd: 'file', title: '{{Document.title}}', right: 'search | Jump to anything | palette', tray: 'overlay', accent: '', visible: true }, fresh: { items: RIBBON0 }, events: [['command', 'runs a command']],
  schema: [['items', 'Tabs and buttons', 'area', 'Ribbon'], ['target', 'Document it works on', 'nodepick', 'Ribbon'], ['tray', 'Buttons', ['overlay', 'docked'], 'Ribbon'], ['logo', 'Logo (icon name or picture address)', 'text', 'Ribbon'], ['logocmd', 'Logo runs', 'text', 'Ribbon'], ['title', 'Title', 'text', 'Ribbon'], ['right', 'Buttons at the right', 'area', 'Ribbon'], KITACC, VISIBLE] });
register('tabs', { name: 'Tabs', cat: 'Apps', group: 'Commands', kind: 'component', icon: 'cUI', tip: 'Tabs, a switch, pills or a side list: one thing is chosen', geo: { w: 320, h: 40 }, props: { items: 'file | First | first\nstar | Second | second', value: 'first', look: 'tabs', command: '', target: '', closable: false, addable: false, accent: '', visible: true }, events: [['changed', 'changes'], ['closed', 'tab is closed'], ['added', 'plus is pressed']],
  schema: [['items', 'Tabs (icon | Label | value)', 'area', 'Tabs'], ['value', 'Chosen value', 'text', 'Tabs'], ['look', 'Look', ['tabs', 'switch', 'pills', 'list'], 'Tabs'], ['command', 'Run a command, like mode:{value}', 'text', 'Tabs'], ['target', 'Document it works on', 'nodepick', 'Tabs'], ['closable', 'Tabs can be closed', 'bool', 'Tabs'], ['addable', 'Plus button', 'bool', 'Tabs'], KITACC, OPACITY, VISIBLE] });
register('menu', { name: 'Menu', cat: 'Apps', group: 'Commands', kind: 'component', icon: 'list', tip: 'A pop-up menu: opens on a click, a right click or from a block (not shown until then)', props: { items: 'copy | Copy | copy | mod+c\nscissors | Cut | cut | mod+x\n---\nMore | \n  Bold | bold\n  Italic | italic', attach: '', trigger: 'right click', target: '' }, events: [['picked', 'has a line picked']],
  schema: [['items', 'Lines (icon | Label | command | shortcut)', 'area', 'Menu'], ['attach', 'Opens from', 'nodepick', 'Menu'], ['trigger', 'Opens on', ['right click', 'click', 'only blocks'], 'Menu'], ['target', 'Document it works on', 'nodepick', 'Menu']] });
register('outline', { name: 'Outline', cat: 'Apps', group: 'Documents', kind: 'component', icon: 'list', tip: 'The pages and headings of a document: press one to go there', geo: { w: 220, h: 320, always: true }, props: { target: '', show: 'pages and headings', accent: '', visible: true }, events: [], schema: [['target', 'Document', 'nodepick', 'Behavior'], ['show', 'Shows', ['pages and headings', 'pages', 'headings'], 'Behavior'], KITACC, OPACITY, VISIBLE] });
register('dialog', { name: 'Dialog', cat: 'Apps', group: 'Windows', kind: 'component', icon: 'frame', container: true, tip: 'A window above the app. It opens with a block, a command (open:Name) or code', geo: { w: 420, h: 280, always: true }, props: { dir: 'column', gap: 10, padding: 18, bg: 'var(--kbg)', radius: 14, align: 'stretch', justify: 'start', visible: true, atstart: false }, events: [['opened', 'opens'], ['closed', 'closes']],
  schema: [FSTYLE, ACCENT_F, ['bg', 'Background', 'color', 'Appearance', { show: (p) => !p.fstyle }], ['radius', 'Corner radius', 'num', 'Appearance', { min: 0 }], ['atstart', 'Open when the app starts', 'bool', 'Behavior'], ['free', 'Arrange children', 'arrange', 'Layout']].concat(sideRows()) });
// modifiers: they never draw anything, they change the object they are inside
register('mlist', { name: 'ListLayout', cat: 'Modifiers', group: 'Arranging', kind: 'modifier', icon: 'mlist', attach: 'container', tip: 'Lines up the objects inside, in a row or a column', props: { dir: 'column', gap: 10, align: 'center', justify: 'start' },
  schema: [['dir', 'Direction', ['column', 'row'], 'Layout'], ['gap', 'Gap', 'num', 'Layout'], ['align', 'Align items', ['center', 'start', 'end', 'stretch'], 'Layout'], ['justify', 'Justify', ['start', 'center', 'end', 'between'], 'Layout']] });
register('mgrid', { name: 'GridLayout', cat: 'Modifiers', group: 'Arranging', kind: 'modifier', icon: 'mgrid', attach: 'container', tip: 'Puts the objects inside into equal columns', props: { columns: 3, gap: 10, align: 'stretch' },
  schema: [['columns', 'Columns', 'num', 'Layout', { min: 1 }], ['gap', 'Gap', 'num', 'Layout'], ['align', 'Align items', ['stretch', 'start', 'center', 'end'], 'Layout']] });
register('mpad', { name: 'Padding', cat: 'Modifiers', group: 'Spacing', kind: 'modifier', icon: 'mpad', attach: 'container', tip: 'Adds space inside the edges of the object', props: { top: 12, right: 12, bottom: 12, left: 12 },
  schema: [['top', 'Top', 'num', 'Layout'], ['right', 'Right', 'num', 'Layout'], ['bottom', 'Bottom', 'num', 'Layout'], ['left', 'Left', 'num', 'Layout']] });
register('maspect', { name: 'AspectRatio', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'maspect', attach: 'geo', tip: 'Keeps width and height in proportion', props: { ratio: 1.78 },
  schema: [['ratio', 'Width / height', 'num', 'Layout', { min: 0.05, step: 0.1 }]] });
register('msize', { name: 'SizeConstraint', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'msize', attach: 'geo', tip: 'Sets the smallest and largest size of the object', props: { minW: 0, minH: 0, maxW: 0, maxH: 0 },
  schema: [['minW', 'Min width', 'num', 'Layout', { min: 0 }], ['minH', 'Min height', 'num', 'Layout', { min: 0 }], ['maxW', 'Max width', 'num', 'Layout', { min: 0 }], ['maxH', 'Max height', 'num', 'Layout', { min: 0 }]] });
register('mpos', { name: 'PositionConstraint', cat: 'Modifiers', group: 'Limits', kind: 'modifier', icon: 'mpos', attach: 'geo', tip: 'Keeps the object between limits (leave empty for no limit)', props: { minX: '', maxX: '', minY: '', maxY: '' },
  schema: [['minX', 'Min X', 'opt', 'Layout'], ['maxX', 'Max X', 'opt', 'Layout'], ['minY', 'Min Y', 'opt', 'Layout'], ['maxY', 'Max Y', 'opt', 'Layout']] });
const METHODS = { document: ['save', 'print', 'file', 'undo', 'redo'], menu: ['open'], dialog: ['open', 'close'], ribbon: ['show', 'hide'], tabs: ['show', 'hide'], outline: ['show', 'hide'], canvas: ['clear', 'undo'], timer: ['start', 'stop'], input: ['clear', 'focus'], button: ['click'] };

// ---------- the project ----------
let proj = null, sel = null, uidN = 1, mode = 'design', tab = 'explorer', hist = [], histI = -1, histLock = false;
const closed = new Set();             // explorer rows that are folded shut
const nodeOf = (id) => proj.nodes.find((n) => n.id === id);
const kidsOf = (id) => proj.nodes.filter((n) => n.parent === id);
const uniqueName = (base) => { let i = 1, n = base; while (proj.nodes.some((x) => x.name === n)) { i++; n = base + i; } return n; };
/* how the children of a container are placed: 'free' (Scale + Offset), 'stack' (the container's own row/column), 'list' or 'grid' (a modifier inside it decides) */
function arrangeOf(id) { const n = nodeOf(id); if (!n) return 'stack'; const ms = kidsOf(id).filter(isMod); if (ms.some((m) => m.type === 'mgrid')) return 'grid'; if (ms.some((m) => m.type === 'mlist')) return 'list'; return n.props.free === true ? 'free' : 'stack'; }
const own = () => { let n = nodeOf(sel); if (n && isMod(n)) n = nodeOf(n.parent); return (n || proj.nodes[0]).id; };      // the node whose script the Logic workspace shows
function addNode(type, parent, at) {
  const T = TYPES[type], n = { id: 'n' + (uidN++), type: type, name: uniqueName(T.name), parent: parent, props: Object.assign(clone(T.props), clone(T.fresh || {})), script: [] };
  if (T.geo && parent) {
    const free = arrangeOf(parent) === 'free', g = T.geo;
    if (free || g.always) n.props.dim = { xs: 0, xo: g.w, ys: 0, yo: g.h };
    if (free) { const k = kidsOf(parent).filter(isGeo).length % 8; n.props.anchor = { x: 0.5, y: 0.5 }; n.props.pos = at ? { xs: 0, xo: Math.round(at.x), ys: 0, yo: Math.round(at.y) } : { xs: 0.5, xo: k * 24, ys: 0.5, yo: k * 24 }; }
  }
  proj.nodes.push(n); sel = n.id; return n;
}
function blank() { uidN = 1; proj = { name: 'My app', vars: {}, watch: {}, code: [], breaks: [], nodes: [] }; const s = { id: 'n' + (uidN++), type: 'screen', name: 'Screen', parent: null, props: Object.assign(clone(TYPES.screen.props), { free: true }), script: [] }; proj.nodes.push(s); sel = s.id; return proj; }
function load(p) { proj = clone(p); proj.vars = proj.vars || {}; proj.watch = proj.watch || {}; proj.code = proj.code || []; proj.breaks = proj.breaks || []; uidN = 1 + Math.max(0, ...proj.nodes.map((n) => parseInt(n.id.slice(1), 10) || 0)); sel = proj.nodes[0].id; $('pname').value = proj.name || 'My app'; hist = []; histI = -1; snap(); renderAll(); }
const store = () => { try { localStorage.setItem('omicron_app_v1', JSON.stringify(proj)); } catch (e) { } };
const noCode = () => JSON.stringify(proj, (k, v) => (k === 'code' || k === 'breaks' ? undefined : v));
function snap() { if (histLock) return; const j = noCode(); if (hist[histI] === j) return; hist = hist.slice(0, histI + 1); hist.push(j); if (hist.length > 80) hist.shift(); histI = hist.length - 1; undoState(); }
function undoState() { $('undo').disabled = histI <= 0; $('redo').disabled = histI >= hist.length - 1; }
function goHist(d) { const i = histI + d; if (i < 0 || i >= hist.length) return; histI = i; const keepCode = proj.code, keepBreaks = proj.breaks; proj = JSON.parse(hist[i]); proj.code = keepCode || []; proj.breaks = keepBreaks || []; if (!nodeOf(sel)) sel = proj.nodes[0].id; store(); undoState(); renderAll(); }
let snapT = 0; const snapSoon = () => { clearTimeout(snapT); snapT = setTimeout(snap, 500); };
function delNode(id) { const gone = new Set([id]); let more = true; while (more) { more = false; proj.nodes.forEach((n) => { if (!gone.has(n.id) && gone.has(n.parent)) { gone.add(n.id); more = true; } }); } if (gone.has(proj.nodes[0].id)) return; const par = (nodeOf(id) || {}).parent; proj.nodes = proj.nodes.filter((n) => !gone.has(n.id)); if (gone.has(sel)) sel = par && nodeOf(par) ? par : proj.nodes[0].id; changed(); }
function moveNode(id, d) { const n = nodeOf(id); if (!n) return; const sibs = proj.nodes.filter((x) => x.parent === n.parent), i = sibs.indexOf(n), o = sibs[i + d]; if (!o) return; const a = proj.nodes.indexOf(n), b = proj.nodes.indexOf(o); proj.nodes[a] = o; proj.nodes[b] = n; changed(); }
function say(m) { const t = $('toast'); t.textContent = m; t.classList.add('on'); clearTimeout(say.t); say.t = setTimeout(() => t.classList.remove('on'), 2600); }

/* ---- 01-dom.js ---- */
/* Omicron editor, part 2: the shell. One set of panels for both workspaces: the contents of the category bar, toolbox and middle area change with Design / Logic. */
const tbtn = (id, icon, title, cls) => '<button class="tb ' + (cls || '') + '" id="' + id + '" title="' + title + '" aria-label="' + title + '">' + ic(icon) + '</button>';
app.className = 'omi'; app.dataset.mode = 'design';
app.innerHTML =
  '<header id="top">' +
    '<a class="brand" href="../" title="Back to Omicron"><span class="logo">' + '<svg viewBox="0 0 24 24"><path class="hn" d="M5 19.5 12.8 11.7"/><path class="hd" d="M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z"/></svg>' + '</span><b>Omicron</b></a><em class="beta">BETA</em>' +
    '<button class="pill file" id="filebtn" aria-haspopup="menu">File' + ic('chevD') + '</button>' +
    '<div class="grp">' + tbtn('new', 'file', 'New project') + tbtn('open', 'folder', 'Open a project file') + tbtn('save', 'save', 'Save a project file') + '</div>' +
    '<div class="grp">' + tbtn('undo', 'undo', 'Undo (Ctrl+Z)') + tbtn('redo', 'redo', 'Redo (Ctrl+Shift+Z)') + '</div>' +
    '<input id="pname" class="pname" value="My app" spellcheck="false" maxlength="40" aria-label="Project name">' +
    '<div class="sp"></div>' +
    '<div id="modes" class="seg" role="tablist"><button data-m="design" class="on" role="tab">' + ic('design') + 'Design</button><button data-m="logic" role="tab">' + ic('logic') + 'Logic</button><button data-m="code" role="tab">' + ic('Code') + 'Code</button></div>' +
    '<div class="sp"></div>' +
    '<div class="grp"><button class="tb run" id="test" title="Test the app (fills the window)" aria-label="Test">' + ic('play') + '<span>Test</span></button></div>' +
    tbtn('viewbtn', 'gear', 'Settings and layout', 'round') + tbtn('helpbtn', 'help', 'Help', 'round') +
  '</header>' +
  '<div id="main">' +
    '<nav id="cats" aria-label="Categories"></nav>' +
    '<aside id="toolbox" class="panel"><h2 id="tbtitle">Components</h2><label class="search">' + ic('search') + '<input id="q" placeholder="Search components..." autocomplete="off"></label><div id="tbody"></div></aside>' +
    '<div class="split" id="sp1" title="Drag to resize, double click to hide"></div>' +
    '<section id="ws" class="panel">' +
      '<div id="wsDesign" class="wsp">' +
        '<div id="dview"><div id="dpan"><div id="swrap"><div id="stage"><div id="screen" class="design"></div><div id="ov"></div></div></div></div></div>' +
        '<div id="zbar" class="floatbar">' + tbtn('zout', 'zoomout', 'Zoom out') + tbtn('zin', 'zoomin', 'Zoom in') + '<span id="zoomv">100%</span>' + tbtn('fitb', 'fit', 'Fit to window') + tbtn('snapb', 'magnet', 'Snap to guides') + '</div>' +
        '<div id="dinfo"></div>' +
      '</div>' +
      '<div id="wsCode" class="wsp" hidden></div>' +
      '<div id="wsLogic" class="wsp" hidden>' +
        '<div id="codebar"><div class="who" id="who"></div><div class="sp"></div>' + tbtn('bzout', 'minus', 'Smaller') + '<span id="bzoomv">100%</span>' + tbtn('bzin', 'plus', 'Bigger') + '</div>' +
        '<div id="canvas"><div id="canvas-in"></div><div class="empty" id="empty">Drag blocks here from the left. Blocks snap onto each other, and you can click a stack to run it in the preview!</div></div>' +
        '<div id="mini"><div class="mh"><b>Preview</b><span id="mst">Not running</span><i class="sp"></i>' + tbtn('mflag', 'play', 'Run the app here') + tbtn('mstop', 'stop', 'Stop') + tbtn('mtog', 'chevD', 'Show or hide the preview') + '</div><div id="mstage"><div id="mscreen"></div><div id="mtoast"></div></div></div>' +
      '</div>' +
    '</section>' +
    '<div class="split" id="sp2" title="Drag to resize, double click to hide"></div>' +
    '<aside id="right" class="panel"><div id="tabs" role="tablist"><button data-t="explorer" class="on" role="tab">' + ic('explorer') + 'Explorer</button><button data-t="props" role="tab">' + ic('props') + 'Properties</button></div><div id="pane"></div></aside>' +
  '</div>' +
  '<div id="testmode" hidden><div id="tbar"><b>Test mode</b><span id="tsize"></span><span class="sp"></span><span id="tnote">The same 1280 × 720 stage as the Design view, fitted to your window</span><button class="tb run stopt" id="tstop" title="Close test mode (Esc)">' + ic('stop') + '<span>Close</span></button></div><div id="troot"></div></div>' +
  '<div id="toast"></div><input type="file" id="file" accept=".json,.omiapp,application/json" hidden>';

/* ---- 10-logic.js ---- */
let zoom = 1;   // zoom of the block canvas
const touch = () => store();
/* Omicron editor, part 3: the Logic workspace. The block editor is the old Scratch-style one, unchanged in how it works: blocks, snapping, scripts per node. */
  // ---------- blocks ----------
  const ORDER = ['Events', 'Control', 'Functions', 'Sensing', 'Nodes', 'App', 'Text', 'Signals', 'Variables', 'Lists', 'Operators', 'Output', 'Code', 'Suave'];
  const DOCCMDS = 'bold italic underline wavy strike code sub sup sc style align font size color weight highlight bubble wrap insert text table picture link equation newpage divider toc footnote caption comment track accept reject find replace findtext undo redo clear mode layout paper orient margin zoom watermark border dark header goal settext new rename save file openfile export print saveversion versions protect readaloud readability focus'.split(' ');
  const OPS = { doccmd: DOCCMDS, filepart: ['text', 'name', 'size'], filehow: ['text', 'picture'], splitby: ['lines', 'words', 'this text'], casehow: ['UPPER', 'lower', 'Title', 'trimmed'], nowpart: ['date', 'time', 'weekday', 'hour', 'day', 'month', 'year', 'seconds'], themes: ['carbon', 'twilight', 'graphite', 'forest', 'paper', 'poolside', 'dawn'], math: ['+', '-', '*', '/', '%', '^'], cmp: ['=', '!=', '<', '>', '<=', '>='], logic: ['and', 'or'], ofspart: ['scale', 'offset'], caretside: ['after', 'before'], vecpart: ['x', 'y'], caretgo: ['start', 'end', 'start of the line', 'end of the line'] };
  const SPEC = {
    start: { k: 'hat', cat: 'Events', parts: ['when the app starts'] },
    when: { k: 'hat', cat: 'Events', parts: ['when', { key: 'node', kind: 'node' }, { key: 'event', kind: 'event' }] },
    recv: { k: 'hat', cat: 'Signals', parts: ['when I receive', { key: 'name', kind: 'text', def: 'go' }] },
    wait: { k: 'stack', cat: 'Control', parts: ['wait', { key: 'v', kind: 'expr', def: 1 }, 'seconds'] },
    repeat: { k: 'c', cat: 'Control', parts: ['repeat', { key: 'v', kind: 'expr', def: 3 }] },
    forever: { k: 'c', cat: 'Control', cap: true, parts: ['forever'] },
    if: { k: 'c', cat: 'Control', els: true, parts: ['if', { key: 'cond', kind: 'bool' }, 'then'] },
    waituntil: { k: 'stack', cat: 'Control', parts: ['wait until', { key: 'cond', kind: 'bool' }] },
    until: { k: 'c', cat: 'Control', parts: ['repeat until', { key: 'cond', kind: 'bool' }] },
    stopall: { k: 'stack', cat: 'Control', cap: true, parts: ['stop all'] },
    set: { k: 'stack', cat: 'Nodes', parts: ['set', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'to', { key: 'v', kind: 'expr' }] },
    change: { k: 'stack', cat: 'Nodes', parts: ['change', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    show: { k: 'stack', cat: 'Nodes', parts: ['show', { key: 'node', kind: 'node' }] },
    hide: { k: 'stack', cat: 'Nodes', t: 'show', extra: { on: false }, parts: ['hide', { key: 'node', kind: 'node' }] },
    call: { k: 'stack', cat: 'Nodes', parts: ['tell', { key: 'node', kind: 'node' }, 'to', { key: 'method', kind: 'method' }] },
    get: { k: 'rep', cat: 'Nodes', parts: [{ key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }] },
    emit: { k: 'stack', cat: 'Signals', parts: ['send signal', { key: 'name', kind: 'text', def: 'go' }, 'with', { key: 'v', kind: 'expr' }] },
    sig: { k: 'rep', cat: 'Signals', parts: ['signal value'] },
    setvar: { k: 'stack', cat: 'Variables', parts: ['set', { key: 'name', kind: 'var' }, 'to', { key: 'v', kind: 'expr', def: 0 }] },
    chgvar: { k: 'stack', cat: 'Variables', parts: ['change', { key: 'name', kind: 'var' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    var: { k: 'rep', cat: 'Variables', parts: [{ key: 'name', kind: 'var' }] },
    math: { k: 'rep', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'math' }, { key: 'b', kind: 'expr', def: 0 }] },
    join: { k: 'rep', cat: 'Operators', parts: ['join', { key: 'a', kind: 'expr', def: 'Hello ' }, { key: 'b', kind: 'expr', def: 'world' }] },
    rand: { k: 'rep', cat: 'Operators', parts: ['pick random', { key: 'a', kind: 'expr', def: 1 }, 'to', { key: 'b', kind: 'expr', def: 10 }] },
    round: { k: 'rep', cat: 'Operators', parts: ['round', { key: 'a', kind: 'expr', def: 0 }] },
    len: { k: 'rep', cat: 'Operators', parts: ['length of', { key: 'a', kind: 'expr', def: '' }] },
    cmp: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'cmp' }, { key: 'b', kind: 'expr', def: 0 }] },
    logic: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'bool' }, { key: 'op', kind: 'op', ops: 'logic' }, { key: 'b', kind: 'bool' }] },
    not: { k: 'bool', cat: 'Operators', parts: ['not', { key: 'a', kind: 'bool' }] },
    say: { k: 'stack', cat: 'Output', parts: ['say', { key: 'v', kind: 'expr', def: 'Hello!' }] },
    // Suave: the language of Radii Office, running inside the app. In Suave code: node_get(name, prop), node_set(name, prop, value), app_emit(signal, value), app_say(text), var_get(name), var_set(name, value)
    // Code (Ripple, the Python-like language): run a line, ask for a value, call a function from the Code workspace
    pycode: { k: 'stack', cat: 'Code', parts: ['run code', { key: 'code', kind: 'text', def: 'print("Hello!")' }] },
    pyval: { k: 'rep', cat: 'Code', parts: ['code value', { key: 'code', kind: 'text', def: '2 + 3' }] },
    pycall: { k: 'rep', cat: 'Code', parts: ['call function', { key: 'fn', kind: 'text', def: 'double' }, 'of', { key: 'a', kind: 'expr', def: 21 }] },
    suavecode: { k: 'stack', cat: 'Suave', parts: ['run Suave', { key: 'code', kind: 'text', def: 'app_say("Hello from Suave!")' }] },
    suaveval: { k: 'rep', cat: 'Suave', parts: ['Suave', { key: 'code', kind: 'text', def: '2 + 3' }] },
    suavecall: { k: 'rep', cat: 'Suave', parts: ['Suave function', { key: 'fn', kind: 'text', def: 'double' }, 'of', { key: 'a', kind: 'expr', def: 21 }] },
    // Events and Control extras
    whenkey: { k: 'hat', cat: 'Events', parts: ['when key', { key: 'key', kind: 'text', def: 'space' }, 'is pressed'] },
    whenscreen: { k: 'hat', cat: 'Events', parts: ['when the screen size changes'] },
    stopthis: { k: 'stack', cat: 'Control', cap: true, t: 'stop', parts: ['stop this script'] },
    // Sensing
    keyp: { k: 'bool', cat: 'Sensing', parts: ['key', { key: 'a', kind: 'expr', def: 'space' }, 'pressed?'] },
    mdown: { k: 'bool', cat: 'Sensing', parts: ['mouse button pressed?'] },
    mousex: { k: 'rep', cat: 'Sensing', parts: ['mouse x'] },
    mousey: { k: 'rep', cat: 'Sensing', parts: ['mouse y'] },
    // The user's text cursor (caret) in the box they are typing in: add text, move it, delete, select
    whentyped: { k: 'hat', cat: 'Events', parts: ['when the user types'] },
    caretloc: { k: 'rep', cat: 'Sensing', parts: ['user.caret.loc'] },
    caretpos: { k: 'rep', cat: 'Sensing', parts: ['user.caret.pos'] },
    caretsel: { k: 'rep', cat: 'Sensing', parts: ['user.caret.selected'] },
    vecget: { k: 'rep', cat: 'Sensing', parts: [{ key: 'part', kind: 'op', ops: 'vecpart' }, 'of vector', { key: 'a', kind: 'expr', def: 0 }] },
    caretins: { k: 'stack', cat: 'Sensing', parts: ['add', { key: 'v', kind: 'expr', def: 'Hi' }, { key: 'where', kind: 'op', ops: 'caretside' }, 'the caret'] },
    caretwrap: { k: 'stack', cat: 'Sensing', parts: ['wrap the selection (or the caret) in', { key: 'v', kind: 'expr', def: '**' }, 'and', { key: 'v2', kind: 'expr', def: '**' }] },
    caretmove: { k: 'stack', cat: 'Sensing', parts: ['move the caret by', { key: 'n', kind: 'expr', def: 1 }, 'characters'] },
    caretgo: { k: 'stack', cat: 'Sensing', parts: ['put the caret at the', { key: 'where', kind: 'op', ops: 'caretgo' }] },
    caretat: { k: 'stack', cat: 'Sensing', parts: ['put the caret at position', { key: 'n', kind: 'expr', def: 1 }] },
    caretdel: { k: 'stack', cat: 'Sensing', parts: ['delete', { key: 'n', kind: 'expr', def: 1 }, 'characters', { key: 'where', kind: 'op', ops: 'caretside' }, 'the caret'] },
    caretselect: { k: 'stack', cat: 'Sensing', parts: ['select', { key: 'n', kind: 'expr', def: 3 }, 'characters', { key: 'where', kind: 'op', ops: 'caretside' }, 'the caret'] },
    // Scroll boxes and lists: add copies of a template object (keep the template hidden)
    append: { k: 'stack', cat: 'Nodes', parts: ['add a copy of', { key: 'node', kind: 'node' }, 'into', { key: 'node2', kind: 'node' }, 'with info', { key: 'v', kind: 'expr', def: 'Hello' }] },
    clearcopies: { k: 'stack', cat: 'Nodes', parts: ['remove all copies in', { key: 'node', kind: 'node' }] },
    rmcopy: { k: 'stack', cat: 'Nodes', parts: ['remove the copy', { key: 'node', kind: 'node' }] },
    iteminfo: { k: 'rep', cat: 'Nodes', parts: ['info of this copy'] },
    isvis: { k: 'bool', cat: 'Sensing', parts: [{ key: 'node', kind: 'node' }, 'is visible?'] },
    dist: { k: 'rep', cat: 'Sensing', parts: ['distance from', { key: 'node', kind: 'node' }, 'to', { key: 'node2', kind: 'node' }] },
    touch: { k: 'bool', cat: 'Sensing', parts: [{ key: 'node', kind: 'node' }, 'touching', { key: 'node2', kind: 'node' }, '?'] },
    scrw: { k: 'rep', cat: 'Sensing', parts: ['screen width'] },
    scrh: { k: 'rep', cat: 'Sensing', parts: ['screen height'] },
    // Offset Values: a Scale (a share of the parent, in percent) plus an Offset (pixels), kept together as one value
    ofs: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: ['offset', { key: 'a', kind: 'expr', def: 50 }, '% +', { key: 'b', kind: 'expr', def: 20 }, 'px'] },
    px: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: [{ key: 'a', kind: 'expr', def: 100 }, 'px'] },
    pct: { k: 'rep', shape: 'ofs', cat: 'Nodes', col: 'Offset', parts: [{ key: 'a', kind: 'expr', def: 50 }, '% of parent'] },
    ofsget: { k: 'rep', cat: 'Nodes', col: 'Offset', parts: [{ key: 'part', kind: 'op', ops: 'ofspart' }, 'of', { key: 'a', kind: 'expr', def: 0 }] },
    // Lists (kept in variables)
    newlist: { k: 'stack', cat: 'Lists', parts: ['make', { key: 'name', kind: 'var' }, 'an empty list'] },
    ladd: { k: 'stack', cat: 'Lists', parts: ['add', { key: 'v', kind: 'expr', def: 'thing' }, 'to list', { key: 'name', kind: 'var' }] },
    ldel: { k: 'stack', cat: 'Lists', parts: ['delete item', { key: 'i', kind: 'expr', def: 1 }, 'of list', { key: 'name', kind: 'var' }] },
    lset: { k: 'stack', cat: 'Lists', parts: ['replace item', { key: 'i', kind: 'expr', def: 1 }, 'of', { key: 'name', kind: 'var' }, 'with', { key: 'v', kind: 'expr', def: 'thing' }] },
    lget: { k: 'rep', cat: 'Lists', parts: ['item', { key: 'i', kind: 'expr', def: 1 }, 'of list', { key: 'name', kind: 'var' }] },
    llen: { k: 'rep', cat: 'Lists', parts: ['length of list', { key: 'name', kind: 'var' }] },
    lhas: { k: 'bool', cat: 'Lists', parts: ['list', { key: 'name', kind: 'var' }, 'contains', { key: 'v', kind: 'expr', def: 'thing' }, '?'] },
    // Operators extras
    contains: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 'apple pie' }, 'contains', { key: 'b', kind: 'expr', def: 'pie' }, '?'] },
    tonum: { k: 'rep', cat: 'Operators', parts: ['convert', { key: 'a', kind: 'expr', def: '12' }, 'to number'] },
    totext: { k: 'rep', cat: 'Operators', parts: ['convert', { key: 'a', kind: 'expr', def: 12 }, 'to text'] },
    // the app kit: commands, documents, questions, files, storage
    cmd: { k: 'stack', cat: 'App', parts: ['run command', { key: 'v', kind: 'expr', def: 'palette' }] },
    docdo: { k: 'stack', cat: 'App', parts: ['in document', { key: 'node', kind: 'node' }, 'do', { key: 'cmd', kind: 'op', ops: 'doccmd' }, 'with', { key: 'v', kind: 'expr', def: '' }] },
    isoncmd: { k: 'bool', cat: 'App', parts: ['command', { key: 'a', kind: 'expr', def: 'bold' }, 'is on?'] },
    whenshort: { k: 'hat', cat: 'Events', parts: ['when shortcut', { key: 'key', kind: 'text', def: 'mod+s' }, 'is pressed'] },
    toast: { k: 'stack', cat: 'App', parts: ['show message', { key: 'v', kind: 'expr', def: 'Saved' }] },
    askq: { k: 'stack', cat: 'App', parts: ['ask', { key: 'v', kind: 'expr', def: 'What is your name?' }, 'and wait'] },
    answer: { k: 'rep', cat: 'App', parts: ['answer'] },
    yesno: { k: 'c', cat: 'App', els: true, parts: ['if people say yes to', { key: 'v', kind: 'expr', def: 'Delete this?' }] },
    saveval: { k: 'stack', cat: 'App', parts: ['remember', { key: 'v', kind: 'expr', def: 'hello' }, 'as', { key: 'k', kind: 'expr', def: 'note' }] },
    loadval: { k: 'rep', cat: 'App', parts: ['remembered', { key: 'a', kind: 'expr', def: 'note' }, 'or', { key: 'b', kind: 'expr', def: '' }] },
    forgetval: { k: 'stack', cat: 'App', parts: ['forget', { key: 'v', kind: 'expr', def: 'note' }] },
    pickfile: { k: 'c', cat: 'App', els: true, parts: ['let people open a', { key: 'how', kind: 'op', ops: 'filehow' }, 'file', { key: 'v', kind: 'expr', def: '.txt,.md,.kd' }] },
    filepart: { k: 'rep', cat: 'App', parts: ['opened file', { key: 'part', kind: 'op', ops: 'filepart' }] },
    savefile: { k: 'stack', cat: 'App', parts: ['download', { key: 'v', kind: 'expr', def: 'Hello' }, 'as file', { key: 'n', kind: 'expr', def: 'hello.txt' }] },
    copytx: { k: 'stack', cat: 'App', parts: ['copy', { key: 'v', kind: 'expr', def: 'Hello' }] },
    openweb: { k: 'stack', cat: 'App', parts: ['open web page', { key: 'v', kind: 'expr', def: 'https://radii-office.com' }] },
    themeset: { k: 'stack', cat: 'App', parts: ['use the colors', { key: 'name', kind: 'op', ops: 'themes' }] },
    pagetitle: { k: 'stack', cat: 'App', parts: ['name the browser tab', { key: 'v', kind: 'expr', def: 'My app' }] },
    // My blocks: name a stack, then run it from anywhere with a value
    mydef: { k: 'hat', cat: 'Functions', parts: ['define', { key: 'name', kind: 'text', def: 'my block' }] },
    callmine: { k: 'stack', cat: 'Functions', parts: ['do', { key: 'name', kind: 'text', def: 'my block' }, 'with', { key: 'v', kind: 'expr', def: '' }] },
    mine: { k: 'rep', cat: 'Functions', parts: ['given value'] },
    each: { k: 'c', cat: 'Lists', parts: ['for each item of', { key: 'v', kind: 'expr', def: 'list' }] },
    eachitem: { k: 'rep', cat: 'Lists', parts: ['this item'] },
    eachno: { k: 'rep', cat: 'Lists', parts: ['number of this item'] },
    setlist: { k: 'stack', cat: 'Lists', parts: ['make list', { key: 'name', kind: 'var' }, 'from', { key: 'v', kind: 'expr', def: '' }] },
    // text
    splittx: { k: 'rep', cat: 'Text', parts: ['split', { key: 'a', kind: 'expr', def: 'a,b,c' }, 'by', { key: 'by', kind: 'op', ops: 'splitby' }, { key: 'b', kind: 'expr', def: ',' }] },
    jointx: { k: 'rep', cat: 'Text', parts: ['list', { key: 'a', kind: 'expr', def: '' }, 'as text with', { key: 'b', kind: 'expr', def: ', ' }, 'between'] },
    replacetx: { k: 'rep', cat: 'Text', parts: ['in', { key: 'a', kind: 'expr', def: 'red car' }, 'replace', { key: 'b', kind: 'expr', def: 'red' }, 'with', { key: 'c', kind: 'expr', def: 'blue' }] },
    parttx: { k: 'rep', cat: 'Text', parts: ['letters of', { key: 'a', kind: 'expr', def: 'Omicron' }, 'from', { key: 'b', kind: 'expr', def: 1 }, 'to', { key: 'c', kind: 'expr', def: 3 }] },
    casetx: { k: 'rep', cat: 'Text', parts: [{ key: 'a', kind: 'expr', def: 'hello' }, 'in', { key: 'how', kind: 'op', ops: 'casehow' }] },
    whereis: { k: 'rep', cat: 'Text', parts: ['place of', { key: 'a', kind: 'expr', def: 'pie' }, 'in', { key: 'b', kind: 'expr', def: 'apple pie' }] },
    now: { k: 'rep', cat: 'Text', parts: ['current', { key: 'part', kind: 'op', ops: 'nowpart' }] },
    beep: { k: 'stack', cat: 'Output', parts: ['play beep', { key: 'v', kind: 'expr', def: 440 }, 'Hz'] }
  };
  // "set position of Button to x [ ] y [ ]" and "set size ... width [ ] height [ ]": two inputs, each takes a number (pixels) or an Offset Value
  const isVirt = (b) => b.t === 'set' && (b.prop === 'position' || b.prop === 'size');
  function partsOf(b, sp) {
    if (!isVirt(b)) return sp.parts;
    if (!b.v2) b.v2 = { lit: 0 };
    return ['set', sp.parts[1], 'of', sp.parts[3], b.prop === 'position' ? 'x' : 'width', sp.parts[5], b.prop === 'position' ? 'y' : 'height', { key: 'v2', kind: 'expr' }];
  }
  const specId = (b) => (b.t === 'show' ? (b.on === false ? 'hide' : 'show') : b.t === 'stop' ? 'stopthis' : b.t);
  const firstVar = () => Object.keys(proj.vars || {})[0] || '';
  function newBlock(id) {
    const sp = SPEC[id], b = Object.assign({ t: sp.t || id }, sp.extra || {});
    sp.parts.forEach((p) => {
      if (typeof p === 'string') return;
      if (p.kind === 'node') b[p.key] = 'this'; else if (p.kind === 'expr') b[p.key] = { lit: p.def == null ? '' : p.def }; else if (p.kind === 'bool') b[p.key] = null;
      else if (p.kind === 'op') b[p.key] = OPS[p.ops][0]; else if (p.kind === 'text') b[p.key] = p.def || ''; else if (p.kind === 'method') b[p.key] = 'start'; else if (p.kind === 'var') b[p.key] = firstVar(); else b[p.key] = '';
    });
    if (sp.k === 'c') { b.body = []; if (sp.els) b.els = []; }
    return b;
  }
  // ---------- drawing blocks ----------
  const nodeOptions = () => [['this', 'this node']].concat(proj.nodes.filter((n) => !isMod(n)).map((n) => [n.id, n.name]));
  const typeFor = (ref, owner) => { const n = nodeOf(ref === 'this' ? owner : ref); return n ? n.type : 'label'; };
  function sel2(list, cur, onch, labelOf) { const s = el('select'); list.forEach((v) => { const o = el('option', '', esc(labelOf ? labelOf(v) : v)); o.value = Array.isArray(v) ? v[0] : v; if (Array.isArray(v)) o.textContent = v[1]; s.appendChild(o); }); s.value = cur; s.addEventListener('change', () => onch(s.value)); return s; }
  const fitIn = (i) => { i.style.width = Math.max(3, Math.min(18, String(i.value).length + 1.4)) + 'ch'; return i; };
  function renderInput(p, b, owner, redo) {
    if (p.kind === 'node') return sel2(nodeOptions(), b[p.key], (v) => { b[p.key] = v; redo(); touch(); });
    if (p.kind === 'prop') { const ty = typeFor(b.node, owner), list = (SCHEMA[ty] || []).filter((x) => x[2] !== 'arrange').map((x) => x[0]); if (b.t === 'set' && TYPES[ty] && TYPES[ty].geo) list.push('position', 'size'); if (!list.includes(b[p.key])) b[p.key] = list[0]; return sel2(list, b[p.key], (v) => { b[p.key] = v; redo(); touch(); }); }
    if (p.kind === 'event') { const list = TYPES[typeFor(b.node, owner)].events; if (!list.some((x) => x[0] === b[p.key])) b[p.key] = list[0] ? list[0][0] : ''; const s = sel2(list.length ? list : [['', '(no events)']], b[p.key], (v) => { b[p.key] = v; touch(); }); return s; }
    if (p.kind === 'method') { const list = METHODS[typeFor(b.node, owner)] || ['click']; if (!list.includes(b[p.key])) b[p.key] = list[0]; return sel2(list, b[p.key], (v) => { b[p.key] = v; touch(); }); }
    if (p.kind === 'op') return sel2(OPS[p.ops], b[p.key], (v) => { b[p.key] = v; touch(); });
    if (p.kind === 'var') { const list = Object.keys(proj.vars); if (b[p.key] && !list.includes(b[p.key])) list.push(b[p.key]); if (!list.length) list.push(''); return sel2(list, b[p.key], (v) => { b[p.key] = v; touch(); }, (v) => v || '(make a variable)'); }
    if (p.kind === 'text') { const w = el('span', 'slot'), i = el('input'); i.value = b[p.key]; fitIn(i); i.addEventListener('input', () => { b[p.key] = i.value; fitIn(i); touch(); }); w.appendChild(i); return w; }
    const w = el('span', 'slot' + (p.kind === 'bool' ? ' bool' : '')); w.__set = (v) => { b[p.key] = v; redo(); touch(); }; w.__kind = p.kind;
    const v = b[p.key];
    if (v && v.t && v.t !== 'lit') w.appendChild(renderRep(v, owner, redo, (nv) => { b[p.key] = nv; redo(); touch(); }));
    else if (p.kind === 'expr') { const i = el('input'); i.value = v && v.lit != null ? v.lit : ''; fitIn(i); i.addEventListener('input', () => { b[p.key] = { lit: i.value }; fitIn(i); touch(); }); w.appendChild(i); }
    return w;
  }
  function renderRep(x, owner, redo, setSelf) {
    const sp = SPEC[x.t]; const r = el('span', 'rep' + (sp.k === 'bool' ? ' bool' : '') + (sp.shape ? ' ' + sp.shape : '')); r.style.setProperty('--c', 'var(--c-' + (sp.col || sp.cat) + ')');
    sp.parts.forEach((p) => { if (typeof p === 'string') r.appendChild(el('span', '', esc(p))); else r.appendChild(renderInput(p, x, owner, redo)); });
    r.__rep = { x: x, set: setSelf }; return r;
  }
  function renderBlock(b, list, i, owner, redo) {
    const id = specId(b), sp = SPEC[id];
    const e = el('div', 'blk' + (sp.k === 'hat' ? ' hat' : '') + (sp.k === 'c' ? ' cblk' : '') + (sp.cap ? ' cap' : '')); e.style.setProperty('--c', 'var(--c-' + (sp.col || sp.cat) + ')'); e.__blk = { list: list, i: i, b: b };
    const head = sp.k === 'c' ? el('div', 'head') : e;
    partsOf(b, sp).forEach((p) => { if (typeof p === 'string') head.appendChild(el('span', '', esc(p))); else head.appendChild(renderInput(p, b, owner, redo)); });
    if (sp.k === 'c') { e.appendChild(head); e.appendChild(renderBody(b.body, owner, redo)); if (sp.els) { e.appendChild(el('div', 'elsehead', 'else')); e.appendChild(renderBody(b.els, owner, redo)); } e.appendChild(el('div', 'foot')); }
    return e;
  }
  function renderBody(arr, owner, redo) { const c = el('div', 'cbody' + (arr.length ? '' : ' empty')); c.__list = arr; arr.forEach((b, i) => c.appendChild(renderBlock(b, arr, i, owner, redo))); return c; }
  function drawScript() {
    const cv = $('canvas-in'); cv.textContent = ''; cv.style.zoom = zoom; const n = nodeOf(own()); $('empty').style.display = n && n.script.length ? 'none' : '';
    $('bzoomv').textContent = Math.round(zoom * 100) + '%';
    if (!n) return;
    n.script.forEach((st) => { const s = el('div', 'stack'); s.style.left = st.x + 'px'; s.style.top = st.y + 'px'; s.__stack = st; st.blocks.forEach((b, i) => s.appendChild(renderBlock(b, st.blocks, i, n.id, drawScript))); cv.appendChild(s); });
    $('who').innerHTML = '<i class="wi">' + ic(TYPES[n.type].icon) + '</i>' + esc(n.name) + ' <em>' + TYPES[n.type].name + '</em>';
  }

  // ---------- dragging and snapping ----------
  let drag = null, press = null;
  const stackOfEl = (e) => { const s = e.closest('.stack'); return s ? s.__stack : null; };
  document.addEventListener('pointerdown', (e) => {
    if (mode !== 'logic' || e.button !== 0 || /^(INPUT|SELECT|OPTION|TEXTAREA)$/.test(e.target.tagName) || !app.contains(e.target)) return;
    const inPal = e.target.closest('#tbody'), src = e.target.closest('.blk, .rep');
    if (!src || !(inPal || e.target.closest('#canvas'))) return;
    const rep = e.target.closest('.rep');
    let origin = null;
    if (inPal) { const root = src.closest('.pal-blk'); const first = root && [...root.children].find((c) => c.__pal); if (!first) return; origin = { pal: first.__pal, isRep: first.classList.contains('rep'), rect: first.getBoundingClientRect() }; }
    else if (rep && rep.__rep) origin = { rep: rep.__rep, rect: rep.getBoundingClientRect() };
    else { const blk = e.target.closest('.blk'); if (!blk || !blk.__blk) return; origin = { blk: blk.__blk, rect: blk.getBoundingClientRect(), stack: stackOfEl(blk) }; }
    press = { x: e.clientX, y: e.clientY, origin: origin, id: e.pointerId };
    e.preventDefault();
  });
  document.addEventListener('pointermove', (e) => {
    if (press && !drag && Math.hypot(e.clientX - press.x, e.clientY - press.y) > 4) startDrag(e);
    if (drag) moveDrag(e);
  });
  document.addEventListener('pointerup', (e) => {
    if (drag) { endDrag(e); press = null; return; }
    if (press) { const o = press.origin; press = null; if (o.blk && o.stack) clickRun(o.stack); }
  });
  function startDrag(e) {
    const o = press.origin; let items, kind;
    const n = nodeOf(own());
    if (o.pal) { items = [o.pal.make()]; kind = o.isRep ? 'rep' : 'stack'; }
    else if (o.rep) { items = [o.rep.x]; kind = 'rep'; o.rep.set({ lit: '' }); }
    else { items = o.blk.list.splice(o.blk.i); kind = 'stack'; n.script = n.script.filter((s) => s.blocks.length); }
    drag = { items: items, kind: kind, ox: (press.x - o.rect.left) * (o.pal ? zoom : 1), oy: (press.y - o.rect.top) * (o.pal ? zoom : 1) };
    const g = el('div', 'ghost'); g.style.zoom = zoom;
    if (kind === 'rep') g.appendChild(renderRep(items[0], n.id, () => {}, () => {})); else { const w = el('div', 'stack'); w.style.position = 'static'; items.forEach((b, i) => w.appendChild(renderBlock(b, items, i, n.id, () => {}))); g.appendChild(w); }
    document.body.appendChild(g); drag.g = g; drag.bar = el('div', 'snapbar'); drag.bar.style.display = 'none'; document.body.appendChild(drag.bar);
    if (!o.pal) { drawScript(); }
    collect(); moveDrag(e);
  }
  function collect() {
    const t = [], cv = $('canvas-in'); drag.t = t; drag.slots = [];
    cv.querySelectorAll('.stack').forEach((s) => { const f = s.firstElementChild; if (f) { const r = f.getBoundingClientRect(); t.push({ kind: 'before', stack: s.__stack, x: r.left, y: r.top, hat: f.classList.contains('hat') }); } });
    cv.querySelectorAll('.blk').forEach((b) => { const bb = b.__blk; if (!bb) return; const sp = SPEC[specId(bb.b)]; if (sp.cap) return; const r = b.getBoundingClientRect(); t.push({ kind: 'after', list: bb.list, i: bb.i + 1, x: r.left, y: r.bottom }); });
    cv.querySelectorAll('.cbody').forEach((c) => { const r = c.getBoundingClientRect(); t.push({ kind: 'into', list: c.__list, i: 0, x: r.left, y: r.top }); });
    cv.querySelectorAll('.slot').forEach((s) => { if (s.__set) drag.slots.push(s); });
  }
  function moveDrag(e) {
    const g = drag.g; g.style.left = e.clientX - drag.ox + 'px'; g.style.top = e.clientY - drag.oy + 'px';
    document.querySelectorAll('.slot.hot').forEach((x) => x.classList.remove('hot')); drag.bar.style.display = 'none'; drag.target = null;
    const cvr = $('canvas').getBoundingClientRect(), overCanvas = e.clientX > cvr.left && e.clientX < cvr.right && e.clientY > cvr.top && e.clientY < cvr.bottom;
    // only dropping on the toolbox throws blocks away (like Scratch's palette); anywhere else they stay in the workspace
    const tr = $('toolbox').getBoundingClientRect(), overTool = e.clientX > tr.left && e.clientX < tr.right && e.clientY > tr.top && e.clientY < tr.bottom;
    $('toolbox').classList.toggle('dropdel', overTool);
    if (overTool) { drag.target = { del: true }; return; }
    if (!overCanvas) { drag.target = { free: true }; return; }
    if (drag.kind === 'rep') {
      let best = null, ba = 1e9;
      drag.slots.forEach((s) => { const r = s.getBoundingClientRect(); if (e.clientX > r.left - 8 && e.clientX < r.right + 8 && e.clientY > r.top - 8 && e.clientY < r.bottom + 8) { const a = r.width * r.height; if (a < ba) { ba = a; best = s; } } });
      if (best) { best.classList.add('hot'); drag.target = { slot: best }; }
      return;
    }
    const gr = g.getBoundingClientRect(), hatFirst = SPEC[specId(drag.items[0])].k === 'hat', capLast = !!SPEC[specId(drag.items[drag.items.length - 1])].cap;
    let best = null, bd = 34 * Math.max(1, zoom);
    drag.t.forEach((t) => {
      let d;
      if (t.kind === 'before') { if (capLast || t.hat) return; d = Math.hypot(gr.left - t.x, gr.bottom - t.y); }
      else { if (hatFirst) return; d = Math.hypot(gr.left - t.x, gr.top - t.y); }
      if (d < bd) { bd = d; best = t; }
    });
    if (best) { drag.target = best; const b = drag.bar; b.style.display = 'block'; b.style.left = best.x + 'px'; b.style.top = best.y - 3 + 'px'; }
    else drag.target = { free: true };
  }
  function endDrag(e) {
    $('toolbox').classList.remove('dropdel'); const d = drag; drag = null; const gr0 = d.g.getBoundingClientRect(); d.g.remove(); d.bar.remove();
    { const c = $('canvas').getBoundingClientRect(), w = gr0.width, h = gr0.height; var gr = { left: Math.max(c.left + 8, Math.min(gr0.left, c.right - Math.min(w, 120) - 8)), top: Math.max(c.top + 8, Math.min(gr0.top, c.bottom - Math.min(h, 60) - 8)), width: w, height: h, right: gr0.right, bottom: gr0.bottom }; } document.querySelectorAll('.slot.hot').forEach((x) => x.classList.remove('hot'));
    const n = nodeOf(own()), t = d.target;
    if (!t || t.del) { /* dropped on the palette or outside: the blocks are thrown away */ }
    else if (d.kind === 'rep') { if (t.slot) { t.slot.__set(d.items[0]); n.script = n.script.filter((s) => s.blocks.length); finish(); return; } }
    else if (t.list) t.list.splice(t.i, 0, ...d.items);
    else if (t.kind === 'before') { t.stack.blocks.unshift(...d.items); const c = cvPos(gr); t.stack.x = c.x; t.stack.y = c.y; }
    else if (t.free) { const c = cvPos(gr); n.script.push({ x: c.x, y: c.y, blocks: d.items }); }
    n.script = n.script.filter((s) => s.blocks.length); finish();
  }
  function cvPos(gr) { const r = $('canvas-in').getBoundingClientRect(); return { x: Math.max(6, Math.round((gr.left - r.left) / zoom)), y: Math.max(6, Math.round((gr.top - r.top) / zoom)) }; }
  function finish() { drawScript(); touch(); snap(); drawLogicBox(); drawMini(); }
  function clickRun(st) { const owner = own(); startMini(); setTimeout(() => { if (mini) mini.runStack(owner, st.blocks); }, 30); }
  // right click: duplicate or delete a block, clean up the canvas
  let ctx = null;
  const closeCtx = () => { if (ctx) { ctx.remove(); ctx = null; } };
  document.addEventListener('pointerdown', (e) => { if (ctx && !ctx.contains(e.target)) closeCtx(); }, true);
  $('canvas').addEventListener('contextmenu', (e) => {
    e.preventDefault(); closeCtx(); const n = nodeOf(own()), blk = e.target.closest('.blk'), m = el('div', 'ctx');
    const add = (t, f) => { const b = el('button', '', t); b.type = 'button'; b.addEventListener('click', () => { closeCtx(); f(); }); m.appendChild(b); };
    if (blk && blk.__blk) { const bb = blk.__blk, st = stackOfEl(blk);
      add('Duplicate', () => { const copy = clone(bb.list.slice(bb.i)); const r = blk.getBoundingClientRect(), c = cvPos({ left: r.left + 30, top: r.top + 30 }); n.script.push({ x: c.x, y: c.y, blocks: copy }); finish(); });
      add('Delete block', () => { bb.list.splice(bb.i, 1); n.script = n.script.filter((s) => s.blocks.length); finish(); });
      if (st && bb.list === st.blocks && bb.i === 0 && st.blocks.length > 1) add('Delete whole stack', () => { n.script = n.script.filter((s) => s !== st); finish(); });
    } else { add('Clean up blocks', () => { let y = 20; n.script.sort((a, b) => a.y - b.y).forEach((s) => { s.x = 20; s.y = y; const h = [...$('canvas-in').querySelectorAll('.stack')].find((q) => q.__stack === s); y += (h ? h.getBoundingClientRect().height / zoom : 60) + 24; }); finish(); }); add('Undo', () => goHist(-1)); add('Redo', () => goHist(1)); }
    document.body.appendChild(m); m.style.left = Math.min(e.clientX, innerWidth - 190) + 'px'; m.style.top = Math.min(e.clientY, innerHeight - 140) + 'px'; ctx = m;
  });

  // copy, cut, paste and duplicate blocks from the keyboard: click a block to pick it (it takes the blocks under it in its stack, like Duplicate in the right-click menu)
  let picked = null;
  $('canvas').addEventListener('pointerdown', (e) => { document.querySelectorAll('.blk.picked').forEach((x) => x.classList.remove('picked')); const b = e.target.closest('.blk'); picked = b && b.__blk ? b.__blk : null; if (b && picked) b.classList.add('picked'); }, true);
  const logicKey = (e) => mode === 'logic' && $('testmode').hidden && !/^(INPUT|TEXTAREA)$/.test((e.target || {}).tagName) && !(e.target && e.target.isContentEditable);
  const dropAt = (blocks) => { const n = nodeOf(own()); if (!n || !blocks.length) return; const r = $('canvas').getBoundingClientRect(), c = cvPos({ left: r.left + 70 + (n.script.length % 6) * 24, top: r.top + 70 + (n.script.length % 6) * 24 }); n.script.push({ x: c.x, y: c.y, blocks: blocks }); finish(); say('Pasted ' + blocks.length + (blocks.length === 1 ? ' block' : ' blocks')); };
  const pickedBlocks = () => (picked && picked.list && picked.list[picked.i] ? clone(picked.list.slice(picked.i)) : null);
  document.addEventListener('copy', (e) => { if (!logicKey(e) || String(window.getSelection && window.getSelection())) return; const bl = pickedBlocks(); if (!bl) return; e.preventDefault(); e.clipboardData.setData('text/plain', 'OMICRON:' + JSON.stringify({ omicron: 'blocks', blocks: bl })); say('Copied ' + bl.length + (bl.length === 1 ? ' block' : ' blocks')); });
  document.addEventListener('cut', (e) => { if (!logicKey(e)) return; const bl = pickedBlocks(); if (!bl) return; e.preventDefault(); e.clipboardData.setData('text/plain', 'OMICRON:' + JSON.stringify({ omicron: 'blocks', blocks: bl })); const n = nodeOf(own()); picked.list.splice(picked.i); picked = null; n.script = n.script.filter((s) => s.blocks.length); finish(); });
  document.addEventListener('paste', (e) => { if (!logicKey(e)) return; const t = (e.clipboardData && e.clipboardData.getData('text/plain')) || ''; if (t.indexOf('OMICRON:') !== 0) return; let d; try { d = JSON.parse(t.slice(8)); } catch (x) { return; } if (!d || d.omicron !== 'blocks' || !Array.isArray(d.blocks)) return; e.preventDefault(); dropAt(d.blocks); });
  document.addEventListener('keydown', (e) => { if (logicKey(e) && (e.metaKey || e.ctrlKey) && !e.shiftKey && !e.altKey && e.key.toLowerCase() === 'd') { const bl = pickedBlocks(); e.preventDefault(); if (bl) dropAt(bl); } });

// ---------- Logic categories and toolbox: categories on the left, the blocks of the chosen category beside them ----------
const catSel = { design: 'UI', logic: 'Events', code: 'snip' };
const blockText = (k) => k + ' ' + SPEC[k].parts.map((p) => (typeof p === 'string' ? p : p.key)).join(' ');
function drawLogicBox() {
  const p = $('tbody'), keep = p.scrollTop, q = $('q').value.trim().toLowerCase(); p.textContent = '';
  const cats = q ? ORDER : [catSel.logic];
  let any = false;
  cats.forEach((cat) => {
    const keys = Object.keys(SPEC).filter((k) => SPEC[k].cat === cat && (!q || blockText(k).toLowerCase().includes(q) || cat.toLowerCase().includes(q)));
    const vars = cat === 'Variables' && !q, lists = cat === 'Lists' && !q;
    if (!keys.length && !vars && !lists) return;
    any = true;
    const h = el('h3', 'bh', '<i></i>' + cat); h.style.setProperty('--cc', 'var(--c-' + cat + ')'); p.appendChild(h);
    if (vars) {
      const mk = el('button', 'mkvar', 'Make a variable'); mk.type = 'button'; mk.addEventListener('click', () => { const n = (prompt('Name of the new variable:') || '').trim().replace(/\s+/g, '_'); if (!n) return; if (!(n in proj.vars)) proj.vars[n] = 0; changed(); }); p.appendChild(mk);
      Object.keys(proj.vars).forEach((name) => { const w = el('div', 'pal-blk'); const cb = el('input'); cb.type = 'checkbox'; cb.checked = !!proj.watch[name]; cb.title = 'Show in the app'; cb.addEventListener('change', () => { proj.watch[name] = cb.checked; changed(false); }); const x = { t: 'var', name: name }; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => ({ t: 'var', name: name }) }; w.append(cb, r); p.appendChild(w); });
    }
    if (lists) {
      const mk = el('button', 'mkvar', 'Make a list'); mk.type = 'button'; mk.addEventListener('click', () => { const n = (prompt('Name of the new list:') || '').trim().replace(/\s+/g, '_'); if (!n) return; if (!(n in proj.vars)) proj.vars[n] = []; changed(); }); p.appendChild(mk);
      Object.keys(proj.vars).filter((n) => Array.isArray(proj.vars[n])).forEach((name) => { const w = el('div', 'pal-blk'); const x = { t: 'var', name: name }; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => ({ t: 'var', name: name }) }; w.appendChild(r); p.appendChild(w); });
    }
    keys.forEach((k) => {
      const w = el('div', 'pal-blk'), sp = SPEC[k];
      if (sp.k === 'rep' || sp.k === 'bool') { const x = newBlock(k); x.t = k; const r = renderRep(x, own(), () => {}, () => {}); r.__pal = { make: () => Object.assign(newBlock(k), { t: k }) }; w.appendChild(r); }
      else { const b = newBlock(k), e = renderBlock(b, [b], 0, own(), () => {}); e.__pal = { make: () => newBlock(k) }; w.appendChild(e); }
      p.appendChild(w);
    });
  });
  if (!any) p.appendChild(el('p', 'note', 'No blocks match that.'));
  p.scrollTop = keep;
}
$('bzin').addEventListener('click', () => { zoom = Math.min(1.6, +(zoom + 0.15).toFixed(2)); drawScript(); });
$('bzout').addEventListener('click', () => { zoom = Math.max(0.55, +(zoom - 0.15).toFixed(2)); drawScript(); });

/* ---- 20-design.js ---- */
/* Omicron editor, part 4: the Design workspace. The stage is always DW x DH design pixels (16:9). It is only scaled to fit the window, so resizing panels never changes the app being designed. */
const view = { z: 1, fit: true };
let multi = [], mq = null;   // multi: the ids selected together (marquee or Shift+click); mq: the marquee being dragged
const selIds = () => (multi.length > 1 ? multi : [sel]);
let designRt = null, Z = 1, snapOn = true, spaceDown = false, dd = null, rafId = 0;
const pick = (id) => $('screen').querySelector('[data-nid="' + id + '"]');
const parentFree = (n) => !!n && !!n.parent && (n.props.unrestrained === true || arrangeOf(n.parent) === 'free');

function fitZoom() { const v = $('dview'), w = v.clientWidth - 70, h = v.clientHeight - 70; if (w <= 0 || h <= 0) return view.z; return Math.max(0.1, Math.min(2, Math.min(w / DW, h / DH))); }
function applyZoom() {
  Z = view.fit ? fitZoom() : view.z;
  const st = $('stage'), sw = $('swrap'); st.style.transform = 'scale(' + Z + ')'; st.style.setProperty('--z', Z);
  sw.style.width = Math.round(DW * Z) + 'px'; sw.style.height = Math.round(DH * Z) + 'px';
  $('zoomv').textContent = Math.round(Z * 100) + '%'; $('fitb').classList.toggle('on', view.fit); $('snapb').classList.toggle('on', snapOn);
  drawOverlay();
}
function zoomTo(z, keepFit) { view.fit = !!keepFit; view.z = Math.max(0.1, Math.min(4, z)); applyZoom(); }
function zoomStep(dir) { const steps = [0.1, 0.25, 0.33, 0.5, 0.67, 0.75, 1, 1.25, 1.5, 2, 3, 4]; const cur = Z; let nz; if (dir > 0) nz = steps.find((s) => s > cur + 0.01) || 4; else nz = [...steps].reverse().find((s) => s < cur - 0.01) || 0.1; zoomTo(nz); }

function drawDesign() {
  if (!proj) return;
  if (designRt) designRt.stop();
  designRt = OmiRT(clone(proj), $('screen'), { design: true, say: () => { }, error: () => { } });
  $('screen').className = 'design'; drawOverlay();
}
function relRect(e) { const sr = $('stage').getBoundingClientRect(), r = e.getBoundingClientRect(); return { x: (r.left - sr.left) / Z, y: (r.top - sr.top) / Z, w: r.width / Z, h: r.height / Z }; }
// buttons and inputs ignore the mouse in the design view (so they do not fire), but they must still be pickable: allow it for just this look-up
function efp(x, y) { const s = $('screen'); s.classList.add('pick'); try { return document.elementsFromPoint(x, y); } finally { s.classList.remove('pick'); } }
function hit(x, y) { for (const e of efp(x, y)) { if (e.dataset && e.dataset.nid && $('screen').contains(e)) return e.dataset.nid; } return null; }

const HANDLES = ['nw', 'n', 'ne', 'e', 'se', 's', 'sw', 'w'];
function canResize(n) { return isGeo(n) && !isMod(n) && (n.props.dim || parentFree(n)) && !n.props.rot; }
function drawOverlay() {
  const ov = $('ov'); ov.textContent = ''; if (mode !== 'design' || !proj) return;
  const n = nodeOf(sel); if (!n) return;
  const tid = isMod(n) ? n.parent : n.id, e = pick(tid);
  $('dinfo').textContent = designHint(n);
  if (!e) return;
  if (multi.length > 1) {
    multi.forEach((id, i) => { const t = pick(id); if (!t) return; const q = relRect(t), m = el('div', 'selbox multi' + (id === sel ? ' prime' : '')); m.style.cssText = 'left:' + q.x + 'px;top:' + q.y + 'px;width:' + q.w + 'px;height:' + q.h + 'px'; ov.appendChild(m); });
    $('dinfo').textContent = multi.length + ' objects selected: drag one to move them together, Shift+click adds or removes';
    return;
  }
  const r = relRect(e), b = el('div', 'selbox' + (isMod(n) ? ' mod' : '')); b.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px';
  b.appendChild(el('span', 'sellbl', esc(nodeOf(tid).name)));
  if (canResize(nodeOf(tid))) {
    const flowOnly = !parentFree(nodeOf(tid));
    HANDLES.filter((h) => !flowOnly || /^(e|s|se)$/.test(h)).forEach((h) => { const d = el('i', 'hnd h-' + h); d.dataset.h = h; d.style.left = (h.includes('w') ? 0 : h.includes('e') ? r.w : r.w / 2) + 'px'; d.style.top = (h.includes('n') ? 0 : h.includes('s') ? r.h : r.h / 2) + 'px'; b.appendChild(d); });
  }
  ov.appendChild(b);
}
function designHint(n) {
  if (!n) return '';
  if (isMod(n)) return TYPES[n.type].name + ' is a modifier: it changes ' + ((nodeOf(n.parent) || {}).name || 'its parent') + ' and is not drawn in the app';
  if (isGeo(n) && !parentFree(n)) return 'This object follows its container (' + arrangeOf(n.parent) + '). Set the container to Free to drag it around';
  return '';
}
function guides(list) { const ov = $('ov'); ov.querySelectorAll('.guide').forEach((g) => g.remove()); list.forEach((g) => { const d = el('i', 'guide ' + g.axis); if (g.axis === 'x') d.style.left = g.pos + 'px'; else d.style.top = g.pos + 'px'; ov.appendChild(d); }); }
/* dragging objects onto another container makes them its children (and dragging them out onto the Screen or a parent frees them): the container under the pointer, never the object itself or something inside it */
function dropContainer(x, y, ids) {
  const dragEls = ids.map(pick).filter(Boolean);
  for (const e of efp(x, y)) {
    if (!e.dataset || !e.dataset.nid || !$('screen').contains(e) || dragEls.some((d) => d === e || d.contains(e))) continue;
    const t = nodeOf(e.dataset.nid); if (!t || !isCont(t)) continue;
    if (ids.every((id) => canParent(nodeOf(id), t))) return t.id;
  }
  return null;
}
function dropHint(id) { $('ov').querySelectorAll('.droptgt').forEach((x) => x.remove()); const e = id && pick(id); if (!e) return; const q = relRect(e), b = el('div', 'droptgt'); b.style.cssText = 'left:' + q.x + 'px;top:' + q.y + 'px;width:' + q.w + 'px;height:' + q.h + 'px'; b.appendChild(el('span', 'sellbl', 'Drop inside ' + esc(nodeOf(id).name))); $('ov').appendChild(b); }
function reparentOnCanvas(ids, parentId) {
  ids.forEach((id) => {
    const n = nodeOf(id), e = pick(id), pe = pick(parentId); if (!n || !e || !pe) return;
    const q = relRect(e), pr = relRect(pe), an = n.props.anchor || { x: 0, y: 0 };
    n.props.dim = { xs: 0, xo: Math.round(q.w), ys: 0, yo: Math.round(q.h) };                       // sizes become plain pixels so nothing jumps in the new parent
    n.props.pos = { xs: 0, xo: Math.round(q.x - pr.x + an.x * q.w), ys: 0, yo: Math.round(q.y - pr.y + an.y * q.h) };
    n.parent = parentId; proj.nodes = proj.nodes.filter((x) => x !== n); proj.nodes.push(n);
  });
  closed.delete(parentId); sel = ids[ids.length - 1]; multi = ids.length > 1 ? ids : []; changed();
}
function redraw() { if (rafId) return; rafId = requestAnimationFrame(() => { rafId = 0; drawDesign(); if (dd && dd.guides) guides(dd.guides); if (dd && dd.kind === 'move') dropHint(dd.target); }); }

// ---------- picking, moving and resizing with the mouse ----------
$('ov').addEventListener('pointerdown', (e) => {
  if (e.button !== 0 || spaceDown) return;
  const h = e.target.dataset && e.target.dataset.h;
  if (h) return startResize(e, h);
  const id = hit(e.clientX, e.clientY), rootId = proj.nodes[0].id;
  if (e.shiftKey && id && id !== rootId) {                      // Shift+click adds or removes one object
    const cur = multi.length > 1 ? multi.slice() : [sel].filter((x) => x && x !== rootId), i = cur.indexOf(id);
    if (i >= 0) cur.splice(i, 1); else cur.push(id);
    multi = cur.length > 1 ? cur : []; sel = cur.length ? cur[cur.length - 1] : rootId; drawPane(); drawOverlay(); return;
  }
  if (!id || id === rootId) { startMarquee(e); return; }      // empty canvas: drag a selection rectangle
  if (!(multi.length > 1 && multi.includes(id))) { multi = []; if (id !== sel) select(id, true); }
  startMove(e);
});
$('ov').addEventListener('dblclick', () => { if (sel && nodeOf(sel) && nodeOf(sel).type !== 'screen') { tab = 'props'; drawPane(); } });
$('ov').addEventListener('pointermove', (e) => {
  if (dd) return; const ov = $('ov'); ov.querySelectorAll('.hovbox').forEach((x) => x.remove());
  const id = hit(e.clientX, e.clientY); if (!id || id === sel) return; const t = pick(id); if (!t) return;
  const r = relRect(t), b = el('div', 'hovbox'); b.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px'; ov.appendChild(b);
});
$('ov').addEventListener('pointerleave', () => { $('ov').querySelectorAll('.hovbox').forEach((x) => x.remove()); });
function startMove(e) {
  const ids = selIds().filter((id) => { const n = nodeOf(id); return n && !isMod(n) && isGeo(n) && parentFree(n); });
  const n = nodeOf(sel); if (!n || !ids.length) return;
  const targets = ids.map((id) => { const nn = nodeOf(id); nn.props.pos = nn.props.pos || { xs: 0, xo: 0, ys: 0, yo: 0 }; return { id: id, xo: nn.props.pos.xo, yo: nn.props.pos.yo }; });
  const lead = ids.includes(sel) ? sel : ids[0], t = pick(lead); if (!t) return;
  dd = { kind: 'move', lead: lead, targets: targets, multi: ids.length > 1, x: e.clientX, y: e.clientY, rect: relRect(t), prect: relRect(t.parentElement), sibs: [...t.parentElement.children].filter((c) => c !== t && c.dataset && c.dataset.nid && !ids.includes(c.dataset.nid)).map(relRect), moved: false, guides: [] };
  $('ov').querySelectorAll('.hovbox').forEach((x) => x.remove());
}
// marquee: drag a rectangle on the empty canvas; every visible object it touches is selected (a child is left out when its parent is in, so the group moves as one)
function startMarquee(e) {
  const sr = $('stage').getBoundingClientRect(); mq = { x0: (e.clientX - sr.left) / Z, y0: (e.clientY - sr.top) / Z, x: e.clientX, y: e.clientY, shift: e.shiftKey, base: e.shiftKey ? selIds().filter((x) => x !== proj.nodes[0].id) : [], moved: false };
}
function marqueeHits(r) {
  const rootId = proj.nodes[0].id, hits = [];
  $('screen').querySelectorAll('[data-nid]').forEach((e) => {
    const id = e.dataset.nid, n = nodeOf(id); if (id === rootId || !n || isMod(n) || !isGeo(n)) return;
    const c = getComputedStyle(e); if (c.display === 'none' || c.visibility === 'hidden') return;
    const q = relRect(e); if (q.w <= 0 || q.h <= 0) return;
    if (q.x < r.x + r.w && q.x + q.w > r.x && q.y < r.y + r.h && q.y + q.h > r.y) hits.push(id);
  });
  const set = new Set(hits), top = hits.filter((id) => { let p = nodeOf(id).parent; while (p) { if (set.has(p)) return false; p = (nodeOf(p) || {}).parent; } return true; });
  return top;
}
function startResize(e, h) {
  const n = nodeOf(sel); const tid = n && isMod(n) ? n.parent : sel, tn = nodeOf(tid), t = pick(tid); if (!tn || !t) return;
  const p = tn.props, r = relRect(t); if (!p.dim) p.dim = { xs: 0, xo: Math.round(r.w), ys: 0, yo: Math.round(r.h) };
  // inside a centered stack, an object grows from its middle, so its edge slides the wrong way: pin it to the start of the cross axis so the edge you do not drag stays put
  const pn = tn.parent && !parentFree(tn) ? nodeOf(tn.parent) : null;
  if (pn && arrangeOf(pn.id) === 'stack' && !p.selfAlign && (pn.props.align === 'center' || pn.props.align === 'end' || pn.props.align == null)) { const col = pn.props.dir !== 'row'; if (col ? h.includes('e') : h.includes('s')) { const pe = t.parentElement, pc = pe ? getComputedStyle(pe) : null; p.selfAlign = 'start'; if (pe) { const tr = t.getBoundingClientRect(), pr = pe.getBoundingClientRect(), zz = Z || 1; p.selfOfs = col ? { x: Math.round((tr.left - pr.left) / zz - pe.clientLeft - (parseFloat(pc.paddingLeft) || 0)), y: 0 } : { x: 0, y: Math.round((tr.top - pr.top) / zz - pe.clientTop - (parseFloat(pc.paddingTop) || 0)) }; } } }
  p.pos = p.pos || { xs: 0, xo: 0, ys: 0, yo: 0 };
  dd = { kind: 'size', h: h, id: tid, x: e.clientX, y: e.clientY, so: { xo: p.dim.xo, yo: p.dim.yo }, po: { xo: p.pos.xo, yo: p.pos.yo }, rect: r, moved: false, free: parentFree(tn), guides: [] };
  e.preventDefault(); e.stopPropagation();
}
window.addEventListener('pointermove', (e) => {
  if (mq) {
    if (!mq.moved && Math.hypot(e.clientX - mq.x, e.clientY - mq.y) < 4) return; mq.moved = true;
    const sr = $('stage').getBoundingClientRect(), x1 = (e.clientX - sr.left) / Z, y1 = (e.clientY - sr.top) / Z, r = { x: Math.min(mq.x0, x1), y: Math.min(mq.y0, y1), w: Math.abs(x1 - mq.x0), h: Math.abs(y1 - mq.y0) };
    const ids = Array.from(new Set(mq.base.concat(marqueeHits(r)))); multi = ids.length > 1 ? ids : []; sel = ids.length ? ids[ids.length - 1] : proj.nodes[0].id;
    drawOverlay(); const m = el('div', 'marq'); m.style.cssText = 'left:' + r.x + 'px;top:' + r.y + 'px;width:' + r.w + 'px;height:' + r.h + 'px'; $('ov').appendChild(m);
    return;
  }
  if (!dd) return;
  let dx = (e.clientX - dd.x) / Z, dy = (e.clientY - dd.y) / Z;
  if (!dd.moved && Math.hypot(dx, dy) * Z < 3) return; dd.moved = true;
  if (dd.kind === 'move') {
    dd.guides = [];
    if (snapOn && !e.altKey && !dd.multi) {
      const T = 6 / Z, r = dd.rect, pr = dd.prect;
      const xs = [pr.x, pr.x + pr.w / 2, pr.x + pr.w], ys = [pr.y, pr.y + pr.h / 2, pr.y + pr.h];
      dd.sibs.forEach((s) => { xs.push(s.x, s.x + s.w / 2, s.x + s.w); ys.push(s.y, s.y + s.h / 2, s.y + s.h); });
      const best = (lines, a, size) => { let bd = T + 1, bs = null; [a, a + size / 2, a + size].forEach((edge) => lines.forEach((l) => { const d = l - edge; if (Math.abs(d) < Math.abs(bd)) { bd = d; bs = l; } })); return bs === null || Math.abs(bd) > T ? null : { d: bd, at: bs }; };
      const bx = best(xs, r.x + dx, r.w), by = best(ys, r.y + dy, r.h);
      if (bx) { dx += bx.d; dd.guides.push({ axis: 'x', pos: bx.at }); } if (by) { dy += by.d; dd.guides.push({ axis: 'y', pos: by.at }); }
    }
    dd.targets.forEach((t) => { const pp = nodeOf(t.id).props.pos; pp.xo = Math.round(t.xo + dx); pp.yo = Math.round(t.yo + dy); });
    const tg = dropContainer(e.clientX, e.clientY, dd.targets.map((t) => t.id)); dd.target = tg && tg !== nodeOf(dd.lead).parent ? tg : null;
  } else {
    const tn = nodeOf(dd.id), p = tn.props, h = dd.h, ax = (p.anchor || {}).x || 0, ay = (p.anchor || {}).y || 0;
    let w = dd.so.xo, ht = dd.so.yo, px = dd.po.xo, py = dd.po.yo;
    if (h.includes('e')) { w += dx; px += ax * dx; } if (h.includes('w')) { w -= dx; px += (1 - ax) * dx; }
    if (h.includes('s')) { ht += dy; py += ay * dy; } if (h.includes('n')) { ht -= dy; py += (1 - ay) * dy; }
    if (dd.rect.w + (w - dd.so.xo) < 8 || dd.rect.h + (ht - dd.so.yo) < 8) return;
    p.dim.xo = Math.round(w); p.dim.yo = Math.round(ht); if (dd.free) { p.pos.xo = Math.round(px); p.pos.yo = Math.round(py); }
  }
  store(); redraw();
});
window.addEventListener('pointerup', () => {
  if (mq) { const m = mq; mq = null; $('ov').querySelectorAll('.marq').forEach((x) => x.remove()); if (!m.moved) { multi = []; select(proj.nodes[0].id, true); } else { if (!multi.length && !m.base.length) { multi = []; sel = proj.nodes[0].id; } drawPane(); drawOverlay(); } return; }
  if (!dd) return; const d = dd; dd = null; $('ov').querySelectorAll('.guide').forEach((g) => g.remove());
  $('ov').querySelectorAll('.droptgt').forEach((x) => x.remove());
  if (d.moved && d.kind === 'move' && d.target) { reparentOnCanvas(d.targets.map((t) => t.id), d.target); return; }
  if (d.moved) { snap(); if (tab === 'props') drawPane(); drawOverlay(); }
});
// pan: hold Space and drag, or drag with the middle button
let pan = null;
$('dview').addEventListener('pointerdown', (e) => { if (e.button === 1 || (spaceDown && e.button === 0)) { e.preventDefault(); e.stopPropagation(); const v = $('dview'); pan = { x: e.clientX, y: e.clientY, l: v.scrollLeft, t: v.scrollTop }; v.classList.add('panning'); } }, true);
window.addEventListener('pointermove', (e) => { if (!pan) return; const v = $('dview'); v.scrollLeft = pan.l - (e.clientX - pan.x); v.scrollTop = pan.t - (e.clientY - pan.y); });
window.addEventListener('pointerup', () => { if (pan) { pan = null; $('dview').classList.remove('panning'); } });
$('dview').addEventListener('wheel', (e) => { if (!(e.ctrlKey || e.metaKey)) return; e.preventDefault(); zoomTo(Z * (e.deltaY < 0 ? 1.1 : 1 / 1.1)); }, { passive: false });
document.addEventListener('keydown', (e) => {
  if (mode !== 'design' || /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) || !$('testmode').hidden) return;
  if (e.code === 'Space') { spaceDown = true; $('dview').classList.add('grab'); e.preventDefault(); return; }
  const n = nodeOf(sel); if (!n) return;
  if ((e.metaKey || e.ctrlKey) && !e.shiftKey && !e.altKey && e.key.toLowerCase() === 'd') { e.preventDefault(); duplicateSel(); return; }
  if ((e.metaKey || e.ctrlKey) && !e.shiftKey && !e.altKey && e.key.toLowerCase() === 'x') { const tops = topSel(); if (tops.length) { e.preventDefault(); const pk = packNodes(tops); clipMem = pk; try { navigator.clipboard.writeText(clipTag + JSON.stringify(pk)).catch(() => { }); } catch (x) { } const ids = tops.map((q) => q.id); multi = []; ids.forEach((x) => { if (nodeOf(x)) delNode(x); }); say('Cut ' + ids.length + (ids.length === 1 ? ' object' : ' objects')); } return; }
  if ((e.key === 'Delete' || e.key === 'Backspace') && n.type !== 'screen') { e.preventDefault(); const ids = selIds().filter((x) => x !== proj.nodes[0].id); multi = []; ids.forEach((x) => { if (nodeOf(x)) delNode(x); }); return; }
  const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key];
  if (d) { const ids = selIds().filter((x) => { const q = nodeOf(x); return q && isGeo(q) && !isMod(q) && parentFree(q); }); if (ids.length) { e.preventDefault(); const k = e.shiftKey ? 10 : 1; ids.forEach((x) => { const q = nodeOf(x); q.props.pos = q.props.pos || { xs: 0, xo: 0, ys: 0, yo: 0 }; q.props.pos.xo += d[0] * k; q.props.pos.yo += d[1] * k; }); store(); snapSoon(); drawDesign(); if (tab === 'props') drawPane(); } }
});
document.addEventListener('keyup', (e) => { if (e.code === 'Space') { spaceDown = false; $('dview').classList.remove('grab'); } });
$('zin').addEventListener('click', () => zoomStep(1)); $('zout').addEventListener('click', () => zoomStep(-1));
$('fitb').addEventListener('click', () => { view.fit = true; applyZoom(); });
$('zoomv').addEventListener('click', () => zoomTo(1));
$('snapb').addEventListener('click', () => { snapOn = !snapOn; applyZoom(); say(snapOn ? 'Snapping to guides is on' : 'Snapping is off'); });
if (window.ResizeObserver) new ResizeObserver(() => { if (mode === 'design') { if (view.fit) applyZoom(); } }).observe($('dview'));

// ---------- picking things from the toolbox: click adds, dragging drops where you let go ----------
function targetFor(type, id) {
  const T = TYPES[type]; let n = nodeOf(id);
  while (n) {
    if (T.kind === 'modifier') { if (!isMod(n) && (T.attach === 'container' ? isCont(n) : isGeo(n))) return n.id; }
    else if (isCont(n)) return n.id;
    n = nodeOf(n.parent);
  }
  return T.kind === 'modifier' ? null : proj.nodes[0].id;
}
function addFromCard(type, dropId, at) {
  const T = TYPES[type], par = targetFor(type, dropId || sel);
  if (!par) { say(T.name + ' goes inside a ' + (T.attach === 'container' ? 'Frame or Screen' : 'component') + ': pick one first'); return; }
  if (T.kind === 'modifier') { const have = kidsOf(par).find((k) => k.type === type); if (have) { sel = have.id; say(nodeOf(par).name + ' already has a ' + T.name); renderAll(); return; } }
  let pos = null;
  if (at && T.geo) { const pe = pick(par); if (pe) { const pr = relRect(pe), sr = $('stage').getBoundingClientRect(); pos = { x: (at.x - sr.left) / Z - pr.x, y: (at.y - sr.top) / Z - pr.y }; } }
  addNode(type, par, pos); closed.delete(par); changed();
}
let cardDrag = null;
document.addEventListener('pointerdown', (e) => {
  const c = e.target.closest && e.target.closest('.ctype[data-type]'); if (!c || e.button !== 0 || mode !== 'design') return;
  cardDrag = { type: c.dataset.type, x: e.clientX, y: e.clientY, ghost: null, c: c };
});
window.addEventListener('pointermove', (e) => {
  if (!cardDrag) return;
  if (!cardDrag.ghost && Math.hypot(e.clientX - cardDrag.x, e.clientY - cardDrag.y) > 5) { const g = el('div', 'dragghost', ic(TYPES[cardDrag.type].icon) + esc(TYPES[cardDrag.type].name)); document.body.appendChild(g); app.appendChild(g); cardDrag.ghost = g; }
  if (cardDrag.ghost) { cardDrag.ghost.style.left = e.clientX + 12 + 'px'; cardDrag.ghost.style.top = e.clientY + 12 + 'px'; const r = $('dview').getBoundingClientRect(); $('dview').classList.toggle('dropon', e.clientX > r.left && e.clientX < r.right && e.clientY > r.top && e.clientY < r.bottom); }
});
window.addEventListener('pointerup', (e) => {
  if (!cardDrag) return; const d = cardDrag; cardDrag = null; $('dview').classList.remove('dropon');
  if (!d.ghost) { addFromCard(d.type, null, null); return; }
  d.ghost.remove(); const r = $('dview').getBoundingClientRect();
  if (e.clientX > r.left && e.clientX < r.right && e.clientY > r.top && e.clientY < r.bottom) { const sr = $('stage').getBoundingClientRect(); const inStage = e.clientX > sr.left && e.clientX < sr.right && e.clientY > sr.top && e.clientY < sr.bottom; const id = inStage ? hit(e.clientX, e.clientY) : null; addFromCard(d.type, id, inStage ? { x: e.clientX, y: e.clientY } : null); }
});

/* ---- 25-panels.js ---- */
/* Omicron editor, part 5: the panels. Category bar and toolbox (they follow the workspace), and the right panel with Explorer and Properties. Everything is built from the registry in part 1, so an extension that registers a type shows up here. */
function select(id, fromCanvas) {
  if (!nodeOf(id)) return; sel = id; multi = [];
  let p = nodeOf(id); while (p && p.parent) { p = nodeOf(p.parent); if (p) closed.delete(p.id); }
  drawPane(); drawOverlay(); if (mode === 'logic') { drawScript(); drawLogicBox(); drawMini(); } if (mode === 'code') drawCodeBox();
  if (fromCanvas) { const r = document.querySelector('.xrow.on'); if (r && r.scrollIntoView) r.scrollIntoView({ block: 'nearest' }); }
}

// ---------- category bar ----------
function drawCats() {
  const box = $('cats'); box.textContent = '';
  const list = mode === 'design' ? designCats().map((c) => ({ id: c.id, name: c.name, icon: c.icon, neutral: c.neutral })) : mode === 'code' ? [{ id: 'snip', name: 'Snippets', icon: 'code' }, { id: 'obj', name: 'Objects', icon: 'explorer' }, { id: 'ref', name: 'Reference', icon: 'help' }] : ORDER.map((c) => ({ id: c, name: c, icon: c, color: 'var(--c-' + c + ')' }));
  if (!list.some((c) => c.id === catSel[mode])) catSel[mode] = list[0].id;
  list.forEach((c) => {
    const b = el('button', 'cat' + (c.id === catSel[mode] ? ' on' : '') + (c.neutral ? ' neutral' : ''), '<span class="ci">' + ic(c.icon) + '</span><span>' + esc(c.name) + '</span>'); b.type = 'button';
    if (c.color) b.style.setProperty('--cc', c.color); b.title = c.name;
    b.addEventListener('click', () => { catSel[mode] = c.id; $('q').value = ''; drawCats(); drawToolbox(); });
    box.appendChild(b);
  });
}

// ---------- toolbox ----------
const foldedSecs = new Set();
function drawToolbox() {
  if (mode === 'code') return drawCodeBox();
  $('tbtitle').textContent = mode === 'design' ? 'Components' : 'Blocks'; $('q').placeholder = mode === 'design' ? 'Search components...' : 'Search blocks...';
  if (mode === 'logic') return drawLogicBox();
  const body = $('tbody'), keep = body.scrollTop, q = $('q').value.trim().toLowerCase(); body.textContent = '';
  const all = Object.keys(TYPES).filter((k) => !TYPES[k].hidden);
  const cards = (keys, into) => { const g = el('div', 'cards'); keys.forEach((k) => { const T = TYPES[k], c = el('button', 'card ctype' + (T.kind === 'modifier' ? ' mod' : ''), '<span class="ci">' + ic(T.icon) + '</span><span class="cn">' + esc(T.name) + '</span>'); c.type = 'button'; c.dataset.type = k; c.title = T.name + ': ' + (T.tip || '') + (T.kind === 'modifier' ? ' (a modifier, not drawn in the app)' : ''); g.appendChild(c); }); into.appendChild(g); };
  if (q) {
    let any = false;
    designCats().forEach((c) => { const keys = all.filter((k) => TYPES[k].cat === c.id && (TYPES[k].name + ' ' + (TYPES[k].tip || '')).toLowerCase().includes(q)); if (!keys.length) return; any = true; body.appendChild(el('h3', 'sec static', esc(c.name))); cards(keys, body); });
    if (!any) body.appendChild(el('p', 'note', 'No components match that.'));
  } else {
    const cat = designCats().find((c) => c.id === catSel.design); if (!cat) return;
    if (cat.neutral) body.appendChild(el('p', 'note modnote', 'Modifiers are not drawn in your app. Each one changes the object it is inside, and shows up in the Explorer.'));
    const keys = all.filter((k) => TYPES[k].cat === cat.id), groups = [];
    keys.forEach((k) => { const g = TYPES[k].group || 'Basic'; if (!groups.includes(g)) groups.push(g); });
    groups.forEach((g) => {
      const id = cat.id + '/' + g, folded = foldedSecs.has(id), h = el('button', 'sec' + (folded ? ' fold' : ''), ic('chevD') + esc(g)); h.type = 'button';
      h.addEventListener('click', () => { if (folded) foldedSecs.delete(id); else foldedSecs.add(id); drawToolbox(); }); body.appendChild(h);
      if (!folded) cards(keys.filter((k) => (TYPES[k].group || 'Basic') === g), body);
    });
  }
  body.scrollTop = keep;
}
$('q').addEventListener('input', () => drawToolbox());

// ---------- right panel ----------
function drawPane() {
  const box = $('pane'), keep = box.scrollTop; box.textContent = ''; [...$('tabs').children].forEach((b) => b.classList.toggle('on', b.dataset.t === tab));
  if (tab === 'explorer') drawExplorer(box); else drawProps(box);
  box.scrollTop = keep;
}
$('tabs').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) { tab = b.dataset.t; drawPane(); } });

function drawExplorer(box) {
  const row = (n, depth) => {
    const kids = kidsOf(n.id), T = TYPES[n.type] || { name: n.type, icon: 'frame' }, shut = closed.has(n.id);
    const r = el('div', 'xrow' + (n.id === sel || multi.includes(n.id) ? ' on' : '') + (isMod(n) ? ' mod' : '')); r.style.paddingLeft = 6 + depth * 16 + 'px'; r.dataset.id = n.id;
    const tg = el('button', 'tg' + (kids.length ? '' : ' none'), kids.length ? ic(shut ? 'chevR' : 'chevD') : ''); tg.type = 'button'; tg.tabIndex = -1; tg.addEventListener('click', (e) => { e.stopPropagation(); if (shut) closed.delete(n.id); else closed.add(n.id); drawPane(); });
    r.appendChild(tg); r.appendChild(el('span', 'xi', ic(T.icon))); r.appendChild(el('span', 'xn', esc(n.name))); r.appendChild(el('span', 'xt', isMod(n) ? 'Modifier' : esc(T.name)));
    if (n.type !== 'screen') {
      const acts = el('span', 'xa'); [['chevU', 'Move up', () => moveNode(n.id, -1)], ['chevD', 'Move down', () => moveNode(n.id, 1)], ['trash', 'Delete', () => delNode(n.id)]].forEach(([i, t, f]) => { const b = el('button', '', ic(i)); b.type = 'button'; b.title = t; b.addEventListener('click', (e) => { e.stopPropagation(); f(); }); acts.appendChild(b); });
      r.appendChild(acts);
    }
    r.addEventListener('click', () => { if (xdnd && xdnd.moved) return; select(n.id); }); r.addEventListener('pointerdown', (e) => startXDrag(e, n)); box.appendChild(r);
    if (!shut) kids.forEach((k) => row(k, depth + 1));
  };
  row(proj.nodes[0], 0);
}

// ---------- properties ----------
const secFolded = new Set();
const liveUpdate = () => { store(); snapSoon(); if (mode === 'design') drawDesign(); drawMini(); };
function fieldRow(label, inp, cls) { const f = el('div', 'fld' + (cls ? ' ' + cls : '')); f.appendChild(el('label', '', esc(label))); f.appendChild(inp); return f; }
function numIn(get, set, o) { const i = el('input'); i.type = 'number'; if (o && o.step) i.step = o.step; if (o && o.min != null) i.min = o.min; if (o && o.max != null) i.max = o.max; i.value = get(); i.addEventListener('input', () => { const v = parseFloat(i.value); set(isFinite(v) ? v : 0); }); return i; }
function drawProps(box) {
  const n = nodeOf(sel); if (!n) return; const T = TYPES[n.type];
  const head = el('div', 'phead'); head.appendChild(el('span', 'pi' + (isMod(n) ? ' mod' : ''), ic(T.icon)));
  const ni = el('input', 'pname2'); ni.value = n.name; ni.setAttribute('aria-label', 'Name'); ni.addEventListener('change', () => { const v = ni.value.trim().replace(/\s+/g, '_') || n.name; n.name = proj.nodes.some((x) => x !== n && x.name === v) ? uniqueName(v) : v; changed(); }); head.appendChild(ni);
  if (n.type !== 'screen') { const dup = el('button', 'tb mini', ic('copy')); dup.type = 'button'; dup.title = 'Duplicate'; dup.addEventListener('click', () => duplicate(n.id)); head.appendChild(dup); }
  box.appendChild(head);
  box.appendChild(el('div', 'ptype' + (isMod(n) ? ' mod' : ''), isMod(n) ? 'Modifier on ' + esc((nodeOf(n.parent) || {}).name) + ': ' + esc(T.tip || '') : esc(T.name) + ' · Component'));
  const sections = {}; const order = ['Appearance', 'Layout', 'Behavior'];
  SCHEMA[n.type].forEach((d) => { const o = d[4] || {}; if (o.show && !o.show(n.props, n)) return; (sections[d[3] || 'Behavior'] = sections[d[3] || 'Behavior'] || []).push(d); });
  if (isGeo(n) && !isMod(n)) (sections.Layout = sections.Layout || []).unshift(['__geo']);
  order.concat(Object.keys(sections).filter((k) => !order.includes(k))).forEach((sec) => {
    const rows = sections[sec]; if (!rows || !rows.length) return;
    const folded = secFolded.has(sec), h = el('button', 'psec' + (folded ? ' fold' : ''), ic('chevD') + sec); h.type = 'button'; h.addEventListener('click', () => { if (folded) secFolded.delete(sec); else secFolded.add(sec); drawPane(); }); box.appendChild(h);
    if (folded) return;
    const wrap = el('div', 'pbody'); box.appendChild(wrap);
    rows.forEach((d) => { if (d[0] === '__geo') geoEditor(wrap, n); else wrap.appendChild(propField(n, d)); });
  });
  const ev = T.events || [];
  if (ev.length && !isMod(n)) {
    const eh = el('button', 'psec', ic('chevD') + 'Events (code)'); eh.type = 'button'; eh.style.cursor = 'default'; box.appendChild(eh); const eb = el('div', 'pbody evs');
    ev.forEach((e) => { const fname = identOfName(n.name) + '_' + e[0], has = units().some((u) => new RegExp('^def[ \\t]+' + fname + '\\(', 'm').test(u.code)); const r = el('div', 'evrow'); r.appendChild(el('span', 'evn', '<b>' + esc(e[1]) + '</b><em>' + esc(fname) + '()</em>')); const b = el('button', 'evb' + (has ? ' has' : ''), ic('Code') + (has ? 'Go to code' : 'Write code')); b.type = 'button'; b.title = has ? 'Jump to ' + fname : 'Add def ' + fname + '() to your code'; b.addEventListener('click', () => writeHandler(n.id, e[0])); r.appendChild(b); eb.appendChild(r); });
    box.appendChild(eb);
  }
  if (ev.length || !isMod(n)) box.appendChild(el('p', 'note', (ev.length ? 'This object can start scripts when it <b>' + ev.map((e) => e[1]).join('</b> or <b>') + '</b>. ' : '') + (isMod(n) ? '' : 'Open <b>Logic</b> to give it scripts.') + (n.type === 'label' ? ' Turn on <b>Keydown</b> to write the text in Keydown (<code>**bold**</code>, <code>#C#chips#</code>).' : '')));
}
function propField(n, d) {
  const [key, label, kind, , o0] = d, o = o0 || {}, p = n.props, redraw = () => liveUpdate(); let inp;
  const val = () => (p[key] == null ? (o.def != null ? o.def : '') : p[key]);
  if (kind === 'nodepick') { inp = el('select'); [['', key === 'target' ? 'The first document' : 'Nothing']].concat(proj.nodes.filter((x) => x !== n && (key === 'target' ? x.type === 'document' : !isMod(x))).map((x) => [x.name, x.name])).forEach((x) => { const op = el('option', '', esc(x[1])); op.value = x[0]; if ((p[key] || '') === x[0]) op.selected = true; inp.appendChild(op); }); inp.addEventListener('change', () => { p[key] = inp.value; redraw(); }); }
  else if (Array.isArray(kind)) { inp = el('select'); kind.forEach((x) => { const op = el('option', '', x); op.value = x; if (p[key] === x) op.selected = true; inp.appendChild(op); }); inp.addEventListener('change', () => { p[key] = inp.value; redraw(); }); }
  else if (kind === 'bool') { const w = el('label', 'switch'); inp = el('input'); inp.type = 'checkbox'; inp.checked = key === 'visible' || key === 'enabled' ? p[key] !== false : !!p[key]; inp.addEventListener('change', () => { p[key] = inp.checked; redraw(); }); w.append(inp, el('i')); return fieldRow(label, w, 'row-sw'); }
  else if (kind === 'color') { const w = el('div', 'colorbox'); inp = el('input'); inp.type = 'color'; const hex = /^#[0-9a-f]{6}$/i.test(p[key] || '') ? p[key] : '#ffffff'; inp.value = hex; const t = el('input', 'hex'); t.value = (p[key] || '').toUpperCase(); t.placeholder = 'none'; t.spellcheck = false;
    inp.addEventListener('input', () => { p[key] = inp.value; t.value = inp.value.toUpperCase(); redraw(); }); t.addEventListener('change', () => { const v = t.value.trim(); if (v === '' || /^#[0-9a-f]{6}$/i.test(v)) { p[key] = v; if (v) inp.value = v; redraw(); } else t.value = (p[key] || '').toUpperCase(); }); w.append(inp, t); return fieldRow(label, w); }
  else if (kind === 'vicon') {
    const w = el('div', 'vpick'); inp = el('input'); inp.placeholder = 'type to search, like star'; inp.spellcheck = false; inp.value = p[key] || '';
    const grid = el('div', 'vgrid'); grid.hidden = true; const set = window.PHV_ALL || {}, all = Object.keys(set);
    const draw = () => { const q = inp.value.trim().toLowerCase(); grid.textContent = ''; const hits = all.filter((k) => !q || k.indexOf(q) >= 0).slice(0, 96); if (!hits.length) grid.appendChild(el('p', 'note slim vnone', all.length ? 'No icon is named "' + esc(q) + '". Try a different word. For text there are bold, italic, underline, strikethrough, heading, type and align-left.' : 'The icon library did not load.')); hits.forEach((k) => { const b = el('button', 'vtile' + (p[key] === k ? ' on' : ''), '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">' + set[k] + '</svg>'); b.type = 'button'; b.title = k; b.addEventListener('click', () => { p[key] = k; inp.value = k; redraw(); grid.hidden = true; }); grid.appendChild(b); }); };
    inp.addEventListener('focus', () => { grid.hidden = false; draw(); }); inp.addEventListener('input', () => { draw(); const v = inp.value.trim().toLowerCase(); if (set[v] || v === '') { p[key] = v; redraw(); } });
    w.append(inp, grid); if (!window.__vpickClose) { window.__vpickClose = true; document.addEventListener('pointerdown', (e) => { document.querySelectorAll('.vgrid').forEach((g) => { if (!g.parentNode.contains(e.target)) g.hidden = true; }); }); }
    return fieldRow(label, w);
  }
  else if (kind === 'num') { inp = numIn(val, (v) => { p[key] = v; redraw(); }, o); }
  else if (kind === 'opt') { inp = el('input'); inp.type = 'number'; inp.placeholder = 'none'; inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value === '' ? '' : parseFloat(inp.value); redraw(); }); }
  else if (kind === 'area') { inp = el('textarea'); inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value; redraw(); }); }
  else if (kind === 'stylepick') {
    const list = o.styles === 'label' ? LABEL_STYLES : o.styles === 'input' ? INPUT_STYLES : o.styles === 'button' ? BUTTON_STYLES : o.styles === 'orb' ? ORB_STYLES : FRAME_STYLES, key2 = key, g = el('div', 'stylepick');
    list.forEach((st) => {
      const t = el('button', 'sp-tile' + ((p[key2] || '') === st[0] ? ' on' : '') + (st[2] ? ' dk' : ''), '<span class="sp-pv"></span><em>' + esc(st[1]) + '</em>'); t.type = 'button'; t.title = st[1];
      const pv = t.firstChild, ac = p.accent || '#4c97ff';
      if (o.styles === 'label') { const d = el('div', 'rt-label' + (st[0] ? ' rt-ls-' + st[0] : ''), '<div class="rt-lt">Aa Text</div>'); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      else if (o.styles === 'button') { const d = el('button', 'rt-button' + (st[0] ? ' rt-bs-' + st[0] : ''), 'Button'); d.type = 'button'; d.tabIndex = -1; d.style.pointerEvents = 'none'; d.style.setProperty('--ac', ac); pv.appendChild(d); }
      else if (o.styles === 'orb') { const d = el('div', 'rt-orb rt-os-' + st[0] + (st[0].indexOf('k-') === 0 ? ' rt-os-kind' : '')); d.style.setProperty('--ac', p.accent || '#19c3e6'); d.style.width = d.style.height = '34px'; pv.appendChild(d); }
      else if (o.styles === 'input') { const d = el('div', 'rt-input' + (st[0] ? ' rt-is-' + st[0] : ''), 'Type here'); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      else { const d = el('div', 'rt-box' + (st[0] ? ' rt-fs-' + st[0] : '')); d.style.setProperty('--ac', ac); pv.appendChild(d); }
      t.addEventListener('click', () => { p[key2] = st[0]; if (o.styles !== 'orb' && st[0] && !p.accent) p.accent = '#4c97ff'; changed(); });
      g.appendChild(t);
    });
    return fieldRow(label, g, 'fld-wide');
  }
  else if (kind === 'arrange') {
    const a = arrangeOf(n.id); if (a === 'list' || a === 'grid') { inp = el('div', 'static', 'Set by its ' + (a === 'list' ? 'ListLayout' : 'GridLayout')); return fieldRow(label, inp); }
    inp = el('select'); [['true', 'Free (scale + offset)'], ['false', 'Stack (row or column)']].forEach(([v, t]) => { const op = el('option', '', t); op.value = v; op.selected = (p.free === true) === (v === 'true'); inp.appendChild(op); }); inp.addEventListener('change', () => { p.free = inp.value === 'true'; changed(); });
  }
  else { inp = el('input'); inp.value = p[key] == null ? '' : p[key]; inp.addEventListener('input', () => { p[key] = inp.value; redraw(); }); }
  return fieldRow(label, inp);
}
/* Position and Size: Scale is a share of the parent (50 = half), Offset is pixels. The result is scale% of the parent + offset px, for each direction. */
function geoEditor(wrap, n) {
  const p = n.props, free = parentFree(n), hasSize = !!p.dim;
  const udim = (title, key, ax, hint) => {
    const g = el('div', 'udim'); g.appendChild(el('div', 'ut', title + (hint ? '<small>' + hint + '</small>' : '')));
    ax.forEach(([lab, sk, ok]) => {
      const r = el('div', 'ur'), o = () => p[key] || (p[key] = key === 'dim' ? ensureSize(n) : { xs: 0, xo: 0, ys: 0, yo: 0 });
      r.appendChild(el('b', '', lab));
      const si = el('input'); si.type = 'number'; si.step = 5; si.title = lab + ' scale: a share of the parent, in percent'; si.value = p[key] ? Math.round(p[key][sk] * 10000) / 100 : ''; si.placeholder = key === 'dim' ? 'auto' : '0'; si.addEventListener('input', () => { o()[sk] = (parseFloat(si.value) || 0) / 100; liveUpdate(); drawOverlay(); });
      const oi = el('input'); oi.type = 'number'; oi.title = lab + ' offset: pixels'; oi.value = p[key] ? p[key][ok] : ''; oi.placeholder = key === 'dim' ? 'auto' : '0'; oi.addEventListener('input', () => { o()[ok] = parseFloat(oi.value) || 0; liveUpdate(); drawOverlay(); });
      r.append(si, el('span', 'u', '%'), oi, el('span', 'u', 'px')); g.appendChild(r);
    });
    return g;
  };
  if (n.parent && arrangeOf(n.parent) !== 'free' && isGeo(n) && !isMod(n)) {
    const lb = el('label', 'unr'), cb = el('input'); cb.type = 'checkbox'; cb.checked = p.unrestrained === true; lb.append(cb, el('span', '', 'Unrestrained: move it freely, ignoring the container\'s layout and padding'));
    cb.addEventListener('change', () => {
      p.unrestrained = cb.checked;
      if (cb.checked) { const de = $('screen').querySelector('[data-nid="' + n.id + '"]'); if (de) { p.pos = { xs: 0, xo: de.offsetLeft, ys: 0, yo: de.offsetTop }; if (!p.dim) p.dim = { xs: 0, xo: de.offsetWidth, ys: 0, yo: de.offsetHeight }; } else if (!p.pos) p.pos = { xs: 0, xo: 0, ys: 0, yo: 0 }; if (!p.anchor) p.anchor = { x: 0, y: 0 }; }
      changed();
    });
    wrap.appendChild(lb);
  }
  if (free) wrap.appendChild(udim('Position', 'pos', [['X', 'xs', 'xo'], ['Y', 'ys', 'yo']], 'scale % of the parent + offset px'));
  else wrap.appendChild(el('p', 'note slim', 'Position comes from the container (' + arrangeOf(n.parent) + ').'));
  wrap.appendChild(udim('Size', 'dim', [['W', 'xs', 'xo'], ['H', 'ys', 'yo']], hasSize ? '' : 'automatic until you type'));
  if (hasSize) { const b = el('button', 'linkbtn', 'Back to automatic size'); b.type = 'button'; b.addEventListener('click', () => { delete p.dim; changed(); }); wrap.appendChild(b); }
  if (free) {
    const an = p.anchor || { x: 0, y: 0 }, a = el('div', 'anchor'); a.appendChild(el('span', 'al', 'Anchor'));
    const grid = el('div', 'agrid');
    [0, 0.5, 1].forEach((y) => [0, 0.5, 1].forEach((x) => { const b = el('button', (an.x === x && an.y === y) ? 'on' : ''); b.type = 'button'; b.title = 'Anchor point ' + x + ', ' + y; b.addEventListener('click', () => { p.anchor = { x: x, y: y }; changed(); }); grid.appendChild(b); }));
    a.appendChild(grid); a.appendChild(el('span', 'ah', 'The point of the object that sits on its position')); wrap.appendChild(a);
  }
  const ri = numIn(() => p.rot || 0, (v) => { p.rot = v; liveUpdate(); drawOverlay(); }, { step: 5 }); wrap.appendChild(fieldRow('Rotation (°)', ri));
}
function ensureSize(n) { const e = pick(n.id), r = e ? relRect(e) : { w: 100, h: 40 }; return { xs: 0, xo: Math.round(r.w), ys: 0, yo: Math.round(r.h) }; }
// ---------- copy, cut, paste and duplicate for objects (their children and scripts come along; the copies get their own names and ids) ----------
function topSel() { const ids = selIds().filter((x) => nodeOf(x) && nodeOf(x).type !== 'screen'), set = new Set(ids); return ids.filter((id) => { let q = nodeOf(id).parent; while (q) { if (set.has(q)) return false; q = (nodeOf(q) || {}).parent; } return true; }).map((id) => nodeOf(id)); }
function packNodes(tops) { const pool = [], walk = (n) => { pool.push(clone(n)); kidsOf(n.id).forEach(walk); }; tops.forEach(walk); return { omicron: 'nodes', roots: tops.map((n) => n.id), nodes: pool }; }
function unpackNodes(d, parentOf, offset) {      // parentOf(rootNode) says where each top copy goes; returns the new top nodes
  const map = {}, made = [], tops = [], kids = (id) => d.nodes.filter((n) => n.parent === id);
  const add = (n, parent, top) => { const c = clone(n); c.id = 'n' + (uidN++); c.name = uniqueName(n.name.replace(/\d+$/, '') || n.name); c.parent = parent; if (top && offset && c.props && c.props.pos) { c.props.pos.xo += offset; c.props.pos.yo += offset; } map[n.id] = c.id; proj.nodes.push(c); made.push(c); kids(n.id).forEach((k) => add(k, c.id, false)); return c; };
  d.roots.forEach((rid) => { const n = d.nodes.find((x) => x.id === rid); if (!n) return; const par = parentOf(n); if (par === undefined) return; tops.push(add(n, par, true)); });
  made.forEach((c) => { if (c.script && c.script.length) { let s = JSON.stringify(c.script); Object.keys(map).forEach((o) => { s = s.split('"' + o + '"').join('"' + map[o] + '"'); }); c.script = JSON.parse(s); } });
  return tops;
}
function duplicate(id) { const n = nodeOf(id); if (!n || n.type === 'screen') return; const tops = unpackNodes(packNodes([n]), (x) => x.parent, 20); if (tops.length) { sel = tops[0].id; multi = []; changed(); } }
function duplicateSel() { const tops = topSel(); if (!tops.length) return; const out = []; tops.forEach((n) => out.push(...unpackNodes(packNodes([n]), (x) => x.parent, 20))); if (out.length) { sel = out[0].id; multi = out.length > 1 ? out.map((c) => c.id) : []; changed(); } }
function pasteNodes(d) {
  const t = nodeOf(sel), rootId = proj.nodes[0].id, srcPar = {}; d.nodes.forEach((n) => { srcPar[n.id] = n.parent; });
  const into = t && isCont(t) && !isMod(t) && !d.roots.includes(t.id) ? t.id : t && t.parent ? t.parent : rootId;
  const pt = nodeOf(into); const made = unpackNodes(d, (n) => (canParent(n, pt) ? into : undefined), 0);
  made.forEach((c) => { if (srcPar[d.roots[made.indexOf(c)]] === c.parent && c.props && c.props.pos) { c.props.pos.xo += 20; c.props.pos.yo += 20; } });
  if (made.length) { sel = made[0].id; multi = made.length > 1 ? made.map((c) => c.id) : []; changed(); } else say('That cannot go inside the selected object.');
}
const clipTag = 'OMICRON:'; let clipMem = null;
document.addEventListener('copy', (e) => { copyCut(e, false); }); document.addEventListener('cut', (e) => { copyCut(e, true); });
function copyCut(e, cut) {
  if (mode !== 'design' || (typeof test !== 'undefined' && test) || !$('testmode').hidden || /^(INPUT|TEXTAREA|SELECT)$/.test((e.target || {}).tagName) || (e.target && e.target.isContentEditable)) return;
  if (window.getSelection && String(window.getSelection())) return;
  const tops = topSel(); if (!tops.length) return; e.preventDefault(); clipMem = packNodes(tops); e.clipboardData.setData('text/plain', clipTag + JSON.stringify(clipMem));
  if (cut) { const ids = tops.map((n) => n.id); multi = []; ids.forEach((x) => { if (nodeOf(x)) delNode(x); }); say('Cut ' + ids.length + (ids.length === 1 ? ' object' : ' objects')); } else say('Copied ' + tops.length + (tops.length === 1 ? ' object' : ' objects'));
}
document.addEventListener('paste', (e) => {
  if (mode !== 'design' || !$('testmode').hidden || /^(INPUT|TEXTAREA|SELECT)$/.test((e.target || {}).tagName) || (e.target && e.target.isContentEditable)) return;
  const t = (e.clipboardData && e.clipboardData.getData('text/plain')) || ''; let d = null;
  if (t.indexOf(clipTag) === 0) { try { d = JSON.parse(t.slice(clipTag.length)); } catch (x) { return; } } else if (!t && clipMem) d = clipMem; if (!d || d.omicron !== 'nodes' || !Array.isArray(d.nodes)) return;
  e.preventDefault(); pasteNodes(d);
});

// ---------- Explorer drag and drop: drop ON a row to make the object its child, between rows to reorder, anywhere out of a container to move it up a level ----------
let xdnd = null;
/* may `src` live inside `parent`? (components go inside containers; a modifier only inside the kind of object it works on, once each; nothing inside itself) */
function canParent(src, parent) {
  if (!parent || src.id === parent.id) return false;
  for (let p = parent; p; p = nodeOf(p.parent)) if (p.id === src.id) return false;           // not inside its own descendants
  const T = TYPES[src.type];
  if (isMod(parent)) return false;
  if (T.kind === 'modifier') { if (!(T.attach === 'container' ? isCont(parent) : isGeo(parent))) return false; return !kidsOf(parent.id).some((k) => k.type === src.type && k.id !== src.id); }
  return isCont(parent);
}
function dropPlan(src, row, y) {
  const t = nodeOf(row.dataset.id); if (!t) return null; const r = row.getBoundingClientRect(), f = (y - r.top) / r.height;
  const rootId = proj.nodes[0].id;
  if (t.id === src.id) return null;
  const into = () => (canParent(src, t) ? { kind: 'into', parent: t, row: row } : null);
  if (t.id === rootId) return into();                                  // the Screen has no siblings: only "into"
  if (f < 0.27 || f > 0.73) {
    const par = nodeOf(t.parent); if (!canParent(src, par)) return null;
    return { kind: f < 0.27 ? 'before' : 'after', parent: par, ref: t, row: row };
  }
  return into();
}
function startXDrag(e, n) {
  if (e.button !== 0 || e.target.closest('button') || n.type === 'screen') return;
  xdnd = { id: n.id, x: e.clientY, moved: false, ghost: null, plan: null, sx: e.clientX };
  const mv = (ev) => {
    if (!xdnd.moved && Math.hypot(ev.clientX - xdnd.sx, ev.clientY - xdnd.x) < 6) return;
    if (!xdnd.moved) { xdnd.moved = true; const g = el('div', 'dragghost', ic(TYPES[n.type].icon) + esc(n.name)); app.appendChild(g); xdnd.ghost = g; document.body.classList.add('xdragging'); }
    xdnd.ghost.style.left = ev.clientX + 12 + 'px'; xdnd.ghost.style.top = ev.clientY + 10 + 'px';
    $('pane').querySelectorAll('.xdrop-into, .xdrop-bad').forEach((x) => x.classList.remove('xdrop-into', 'xdrop-bad')); $('pane').querySelectorAll('.xline').forEach((x) => x.remove());
    xdnd.plan = null;
    const under = document.elementFromPoint(ev.clientX, ev.clientY), row = under && under.closest('.xrow');
    if (row && $('pane').contains(row)) {
      const plan = dropPlan(n, row, ev.clientY); xdnd.plan = plan;
      if (!plan) row.classList.add('xdrop-bad');
      else if (plan.kind === 'into') row.classList.add('xdrop-into');
      else { const l = el('i', 'xline'); l.style.top = (plan.kind === 'before' ? row.offsetTop : row.offsetTop + row.offsetHeight) - 1 + 'px'; l.style.left = row.style.paddingLeft; $('pane').style.position = 'relative'; $('pane').appendChild(l); }
    }
  };
  const up = () => {
    window.removeEventListener('pointermove', mv); window.removeEventListener('pointerup', up); document.body.classList.remove('xdragging');
    const d = xdnd; if (d.ghost) d.ghost.remove();
    $('pane').querySelectorAll('.xdrop-into, .xdrop-bad').forEach((x) => x.classList.remove('xdrop-into', 'xdrop-bad')); $('pane').querySelectorAll('.xline').forEach((x) => x.remove());
    if (d.moved && d.plan) { const pl = d.plan; moveInTree(d.id, pl.parent.id, pl.kind === 'into' ? null : pl.ref.id, pl.kind); }
    setTimeout(() => { xdnd = null; }, 0);
  };
  window.addEventListener('pointermove', mv); window.addEventListener('pointerup', up);
}
/* the real project changes: the node gets a new parent and a new place among its siblings (siblings are ordered by their place in proj.nodes) */
function moveInTree(id, parentId, refId, where) {
  const n = nodeOf(id); if (!n) return;
  const oldPar = n.parent; n.parent = parentId; proj.nodes = proj.nodes.filter((x) => x !== n);
  if (refId) { const i = proj.nodes.indexOf(nodeOf(refId)); proj.nodes.splice(where === 'after' ? i + 1 : i, 0, n); } else proj.nodes.push(n);
  if (n.parent !== oldPar && isGeo(n) && !n.props.dim && TYPES[n.type].geo.always) n.props.dim = { xs: 0, xo: TYPES[n.type].geo.w, ys: 0, yo: TYPES[n.type].geo.h };
  closed.delete(parentId); sel = id; multi = []; changed();
}

/* ---- 27-code.js ---- */
/* Omicron editor, part 5b: the Code workspace. Ripple (the Python-like language) gets a real editor: colours, autocomplete, errors as you type,
   breakpoints and stepping, a console with an immediate window, live variables, and the running app beside it. */
const RPL = typeof OmiRipple === 'function' ? OmiRipple() : null;      // only for checking, colouring and names (it never runs the app)
const hasCodeText = (c) => /^[ \t]*[^#\s]/m.test(String(c || ''));
const KW_SET = new Set(RPL ? RPL.KW : []), BI_SET = new Set(RPL ? RPL.builtins() : []);
const APP_NAMES = ['app', 'user', 'vars', 'storage', 'http', 'say', 'emit', 'after', 'every'];
const APP_MEMBERS = { toast: 'a small message that goes away', ask: 'ask a question and get the answer', confirm: 'a yes or no question', command: 'run a command, like "bold" or "open:Dialog"', copy: 'copy text', theme: 'change the colors: carbon, paper, poolside...', open_file: 'let people open a file: name, text, size', save_file: 'download text as a file', shortcut: 'run a function on a key, like "mod+s"', say: 'show a message', emit: 'send a signal to blocks and code', on: 'listen for a signal', after: 'run a function after some seconds', every: 'run a function again and again', vars: 'the variables the blocks use', storage: 'save things for next time', node: 'find a node by name', nodes: 'all the nodes', create: 'make a new component while running', width: 'app width in px', height: 'app height in px', title: 'the project name', stop: 'stop the app', beep: 'play a beep' };
const NODE_METHODS = { click: 'press it', focus: 'put the cursor in it', clear: 'empty it', start: 'start a timer', stop: 'stop a timer', show: 'make it visible', hide: 'hide it', move: 'move(x, y)', resize: 'resize(width, height)', on: 'on("clicked", function)', remove: 'delete it', add: 'add("label", text="Hi")', find: 'find a child by name' };
const NODE_ALWAYS = ['x', 'y', 'width', 'height', 'name', 'type', 'parent', 'children', 'visible'];
const MOD_MEMBERS = (() => { const o = {}; if (!RPL) return o; try { const ip = new RPL.Interp({}); Object.keys(ip.mods).forEach((m) => { o[m] = Object.keys(ip.mods[m].attrs); }); } catch (e) { /* no completions for modules */ } o.http = ['get', 'post', 'put', 'delete']; o.storage = ['get', 'set', 'delete', 'keys']; o.user = ['caret']; o.caret = ['loc', 'x', 'y', 'pos', 'selected', 'text', 'insert', 'move', 'start', 'end', 'to', 'delete', 'select']; return o; })();
const identOfName = (name) => { let s = String(name || 'Node').replace(/[^A-Za-z0-9_]/g, '_'); if (/^[0-9]/.test(s)) s = '_' + s; if (KW_SET.has(s)) s += '_'; return s; };
const CE = { unit: null, running: null, paused: null, bottom: 'console', problems: [], bh: 230, repl: null, hist: [], hi: 0, askResolve: null, errLine: null, tokens: [], line: 1, side: true, built: false, pop: null, sideW: 400, liveT: 0 };
try { CE.bh = Math.max(120, Math.min(600, +localStorage.getItem('omicron_code_bh') || 230)); CE.sideW = Math.max(240, Math.min(900, +localStorage.getItem('omicron_code_sw') || 400)); } catch (e) { /* private window */ }
const STARTER = '# Welcome to Ripple, a Python-like language for your app!\n# Every component is an object named like it is in the Explorer.\n# Try:  Title.text = "Hello from code!"\n#\n# Click a component, open Properties, and press "Write code" next to an event.\n';
function units() { if (!proj.code) proj.code = []; return proj.code; }
function ensureUnit() { const u = units(); if (!u.length) u.push({ id: 'u1', name: 'main', code: STARTER }); if (!u.some((x) => x.id === CE.unit)) CE.unit = u[0].id; return u.find((x) => x.id === CE.unit); }
const curUnit = () => ensureUnit();
const unitByName = (n) => units().find((u) => u.name === n);
const nodeIdents = () => proj.nodes.filter((n) => !isMod(n)).map((n) => ({ id: n.id, ident: identOfName(n.name), n: n }));
// ---------- running copy of the project (the runtime needs the default values of every component type to create new ones) ----------
function runCopy() { const p = clone(proj); p.defaults = {}; Object.keys(TYPES).forEach((k) => { if (TYPES[k].kind === 'component' || TYPES[k].kind === undefined) p.defaults[k] = clone(TYPES[k].props || {}); }); return p; }
// ---------- building the workspace (once) ----------
function buildCodeUI() {
  if (CE.built) return; CE.built = true;
  const ws = $('wsCode');
  ws.innerHTML =
    '<div id="ctop"><div id="ctabs"></div><div class="sp"></div>' +
      '<button class="cbtn run" id="crun" title="Run the app (F5)">' + ic('play') + '<span>Run</span></button><button class="cbtn stop" id="cstop" title="Stop (Shift+F5)" disabled>' + ic('stop') + '<span>Stop</span></button><i class="csep"></i>' +
      '<button class="cbtn dbg" id="ccont" title="Continue (F5)" disabled>' + ic('play') + '</button><button class="cbtn dbg" id="cover" title="Step over (F10)" disabled>' + ic('stepover') + '</button><button class="cbtn dbg" id="cinto" title="Step into (F11)" disabled>' + ic('stepin') + '</button><button class="cbtn dbg" id="cout2" title="Step out (Shift+F11)" disabled>' + ic('stepout') + '</button><i class="csep"></i>' +
      '<button class="cbtn" id="cfindb" title="Find and replace (Ctrl+F)">' + ic('search') + '</button><button class="cbtn" id="cside" title="Show or hide the app preview">' + ic('panelR') + '</button></div>' +
    '<div id="cbody"><div id="cedit"><div id="cgut"><div id="cgin"></div></div><div id="cscroll"><div id="chlw"><pre id="chl" aria-hidden="true"></pre></div><textarea id="cta" spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off" aria-label="Code editor"></textarea></div>' +
      '<div id="cfind" hidden><input id="cfq" placeholder="Find" autocomplete="off"><input id="cfr" placeholder="Replace with" autocomplete="off"><button class="cbtn" id="cfn" title="Next (Enter)">Next</button><button class="cbtn" id="cfa" title="Replace all">Replace all</button><span id="cfc"></span><button class="cbtn" id="cfx" title="Close (Esc)">' + ic('plus') + '</button></div><div id="cpop" hidden></div></div>' +
      '<div class="split" id="csp2" title="Drag to resize"></div><div id="cprev"><div class="mh"><b>App</b><span id="cst">Not running</span></div><div id="cstage"><div id="cscreen"></div><div id="ctoast"></div></div></div></div>' +
    '<div class="split h" id="csp1" title="Drag to resize"></div>' +
    '<div id="cbot"><div id="cbtabs"><button data-b="console" class="on">' + ic('terminal') + 'Console</button><button data-b="problems">' + ic('warn') + 'Problems <em id="cpn">0</em></button><button data-b="vars">' + ic('bug') + 'Variables</button><div class="sp"></div><button id="cclear" title="Clear the console">' + ic('trash') + 'Clear</button></div>' +
      '<div id="cout"></div><label id="cin"><span>&rsaquo;</span><input id="cinput" placeholder="Immediate window: type Python and press Enter (for example  2 + 2  or  Title.text = &quot;Hi&quot;)" autocomplete="off" spellcheck="false"></label></div>';
  const ta = $('cta');
  ta.addEventListener('input', onEdit); ta.addEventListener('scroll', syncScroll); ta.addEventListener('keydown', onKey); ta.addEventListener('click', () => { closePop(); caretInfo(); }); ta.addEventListener('keyup', (e) => { if (/Arrow|Home|End|Page/.test(e.key)) { closePop(); caretInfo(); } });
  ta.addEventListener('blur', () => setTimeout(closePop, 120));
  ta.addEventListener('paste', (e) => { const t = (e.clipboardData || window.clipboardData).getData('text'); if (t && /\t/.test(t)) { e.preventDefault(); insertText(t.replace(/\t/g, '    ')); } });
  $('cgut').addEventListener('click', (e) => { const g = e.target.closest('.gl'); if (g) toggleBreak(+g.dataset.n); });
  $('cgut').addEventListener('wheel', (e) => { ta.scrollTop += e.deltaY; e.preventDefault(); }, { passive: false });
  $('crun').addEventListener('click', () => runCode()); $('cstop').addEventListener('click', () => stopCode());
  $('ccont').addEventListener('click', () => stepP('run')); $('cover').addEventListener('click', () => stepP('over')); $('cinto').addEventListener('click', () => stepP('into')); $('cout2').addEventListener('click', () => stepP('out'));
  $('cfindb').addEventListener('click', () => openFind()); $('cside').addEventListener('click', () => { CE.side = !CE.side; $('cprev').hidden = !CE.side; $('csp2').hidden = !CE.side; fitPreview(); });
  $('cfq').addEventListener('input', () => findNext(false)); $('cfq').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); findNext(true, e.shiftKey); } if (e.key === 'Escape') closeFind(); });
  $('cfr').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); replaceOne(); } if (e.key === 'Escape') closeFind(); });
  $('cfn').addEventListener('click', () => findNext(true)); $('cfa').addEventListener('click', replaceAll); $('cfx').addEventListener('click', closeFind);
  $('cbtabs').addEventListener('click', (e) => { const b = e.target.closest('button'); if (!b) return; if (b.id === 'cclear') { $('cout').textContent = ''; CE.cur = null; return; } if (b.dataset.b) { CE.bottom = b.dataset.b; drawBottom(); } });
  $('cinput').addEventListener('keydown', onConsoleKey);
  const dragH = (id, get, set, axis, min, max, key) => { const h = $(id); h.addEventListener('pointerdown', (e) => { e.preventDefault(); h.setPointerCapture(e.pointerId); const s0 = axis === 'y' ? e.clientY : e.clientX, v0 = get(); const mv = (ev) => { set(Math.max(min, Math.min(max, v0 + (axis === 'y' ? s0 - ev.clientY : s0 - ev.clientX)))); fitPreview(); }; const up = () => { h.removeEventListener('pointermove', mv); h.removeEventListener('pointerup', up); try { localStorage.setItem(key, String(get())); } catch (x) { /* private */ } }; h.addEventListener('pointermove', mv); h.addEventListener('pointerup', up); }); };
  dragH('csp1', () => CE.bh, (v) => { CE.bh = v; ws.style.setProperty('--cbh', v + 'px'); }, 'y', 100, 640, 'omicron_code_bh');
  dragH('csp2', () => CE.sideW, (v) => { CE.sideW = v; ws.style.setProperty('--csw', v + 'px'); }, 'x', 220, 900, 'omicron_code_sw');
  ws.style.setProperty('--cbh', CE.bh + 'px'); ws.style.setProperty('--csw', CE.sideW + 'px');
  if (window.ResizeObserver) new ResizeObserver(() => fitPreview()).observe($('cprev'));
  $('ctabs').addEventListener('click', (e) => {
    const t = e.target.closest('.ctab'), x = e.target.closest('.cx'), add = e.target.closest('.cadd');
    if (add) { newUnit(); return; }
    if (x) { e.stopPropagation(); delUnit(x.parentNode.dataset.id); return; }
    if (t) { CE.unit = t.dataset.id; loadUnit(); }
  });
  $('ctabs').addEventListener('dblclick', (e) => { const t = e.target.closest('.ctab'); if (t) renameUnit(t.dataset.id); });
}
// ---------- units: the files of the project ----------
function drawTabs() {
  const box = $('ctabs'); box.textContent = '';
  units().forEach((u, i) => { const t = el('button', 'ctab' + (u.id === CE.unit ? ' on' : ''), ic('code') + '<span>' + esc(u.name) + '.py</span>' + (i > 0 ? '<i class="cx" title="Delete this unit">&times;</i>' : '')); t.type = 'button'; t.dataset.id = u.id; t.title = i === 0 ? 'The first unit runs when the app starts. Double-click to rename.' : 'A module: other code can  import ' + u.name; box.appendChild(t); });
  const a = el('button', 'cadd', ic('plus')); a.type = 'button'; a.title = 'Add a code unit (a module you can import)'; box.appendChild(a);
}
function newUnit() { const raw = (prompt('Name of the new unit (letters, digits and _). Other code can then  import name') || '').trim(); if (!raw) return; const nm = raw.replace(/\.py$/, ''); if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(nm) || unitByName(nm)) { say('That name is not allowed or is already used.'); return; } const u = { id: 'u' + (Date.now() % 1e7), name: nm, code: '# ' + nm + ': import it with  import ' + nm + '\n\ndef hello():\n    return "Hello from ' + nm + '"\n' }; units().push(u); CE.unit = u.id; store(); loadUnit(); }
function renameUnit(id) { const u = units().find((x) => x.id === id); if (!u) return; const raw = (prompt('New name for this unit:', u.name) || '').trim().replace(/\.py$/, ''); if (!raw || raw === u.name) return; if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(raw) || unitByName(raw)) { say('That name is not allowed or is already used.'); return; } u.name = raw; store(); drawTabs(); checkAll(); }
function delUnit(id) { const u = units().find((x) => x.id === id); if (!u || units()[0] === u) return; if (!confirm('Delete the unit "' + u.name + '"?')) return; proj.code = units().filter((x) => x !== u); CE.unit = proj.code[0].id; store(); loadUnit(); }
function loadUnit() { const u = curUnit(); const ta = $('cta'); ta.value = u.code; drawTabs(); highlight(); checkAll(); syncScroll(); }
// ---------- highlighting ----------
const HL_RE = /(#[^\n]*)|([rRbBuUfF]{0,2}(?:"""[\s\S]*?(?:"""|$)|'''[\s\S]*?(?:'''|$)))|([rRbBuUfF]{0,2}"(?:\\.|[^"\\\n])*(?:"|(?=\n)|$)|[rRbBuUfF]{0,2}'(?:\\.|[^'\\\n])*(?:'|(?=\n)|$))|(\b0[xXbBoO][0-9a-fA-F_]+\b|\b\d[\d_]*(?:\.\d*)?(?:[eE][+-]?\d+)?\b|\.\d+\b)|(@[A-Za-z_][\w.]*)|([A-Za-z_]\w*)/g;
function tokenize(text) {
  const out = []; const nd = new Set(nodeIdents().map((x) => x.ident)); let last = 0, prevWord = '', m; HL_RE.lastIndex = 0;
  while ((m = HL_RE.exec(text))) {
    if (m.index > last) out.push([last, m.index, '']);
    let cls = m[1] ? 'com' : m[2] || m[3] ? 'str' : m[4] ? 'num' : m[5] ? 'deco' : '';
    if (m[6]) { const w = m[6], before = text[m.index - 1]; cls = KW_SET.has(w) ? (/^(True|False|None)$/.test(w) ? 'const' : 'kw') : prevWord === 'def' ? 'fn' : prevWord === 'class' ? 'cls' : before === '.' ? 'at' : w === 'self' || w === 'cls' ? 'self' : nd.has(w) ? 'nd' : APP_NAMES.includes(w) ? 'app' : BI_SET.has(w) ? 'bi' : ''; prevWord = w; } else if (!m[1] && m[0].trim()) prevWord = '';
    out.push([m.index, m.index + m[0].length, cls]); last = m.index + m[0].length; if (m[0].length === 0) HL_RE.lastIndex++;
  }
  if (last < text.length) out.push([last, text.length, '']); return out;
}
function highlight() {
  const ta = $('cta'), text = ta.value, toks = tokenize(text); CE.tokens = toks;
  const lines = ['']; let li = 0;
  toks.forEach(([a, b, c]) => { const parts = text.slice(a, b).split('\n'); parts.forEach((p, i) => { if (i > 0) { li++; lines[li] = ''; } if (p) lines[li] += c ? '<span class="t-' + c + '">' + esc(p) + '</span>' : esc(p); }); });
  const u = curUnit(), pl = CE.paused && CE.paused.file === u.name ? CE.paused.line : 0, el0 = CE.errLine && CE.errLine.file === u.name ? CE.errLine.line : 0;
  const bad = {}; CE.problems.forEach((p) => { if (p.unit === u.name) bad[p.line] = bad[p.line] === 'error' ? 'error' : p.kind; });
  $('chl').innerHTML = lines.map((h, i) => '<span class="l' + (i + 1 === pl ? ' paused' : '') + (i + 1 === el0 ? ' errl' : '') + (bad[i + 1] ? ' p-' + bad[i + 1] : '') + (i + 1 === CE.line ? ' cur' : '') + '">' + (h || ' ') + '</span>').join('');
  drawGutter(lines.length, pl, bad);
}
function drawGutter(n, pl, bad) {
  const u = curUnit(), bp = new Set(breaks().filter((b) => b.startsWith(u.name + ':')).map((b) => +b.split(':')[1])); const g = $('cgin'); let h = '';
  for (let i = 1; i <= n; i++) h += '<div class="gl' + (bp.has(i) ? ' bp' : '') + (i === pl ? ' pa' : '') + (bad && bad[i] ? ' p-' + bad[i] : '') + '" data-n="' + i + '"><i></i><b>' + i + '</b></div>';
  g.innerHTML = h; g.style.transform = 'translateY(' + -$('cta').scrollTop + 'px)';
}
function syncScroll() { const ta = $('cta'); $('chl').style.transform = 'translate(' + -ta.scrollLeft + 'px,' + -ta.scrollTop + 'px)'; $('cgin').style.transform = 'translateY(' + -ta.scrollTop + 'px)'; closePop(); }
function caretInfo() { const ta = $('cta'), l = ta.value.slice(0, ta.selectionStart).split('\n').length; if (l !== CE.line) { CE.line = l; const cur = $('chl').querySelector('.cur'); if (cur) cur.classList.remove('cur'); const ls = $('chl').children[l - 1]; if (ls) ls.classList.add('cur'); } }
function breaks() { if (!proj.breaks) proj.breaks = []; return proj.breaks; }
function toggleBreak(n) { const u = curUnit(), k = u.name + ':' + n, b = breaks(), i = b.indexOf(k); if (i >= 0) b.splice(i, 1); else b.push(k); store(); highlight(); if (CE.running && CE.running.ripple()) CE.running.ripple().setBreakpoints(b); }
// ---------- editing ----------
function insertText(t) { const ta = $('cta'); ta.focus(); let ok = false; try { ok = document.execCommand('insertText', false, t); } catch (e) { ok = false; } if (!ok) { ta.setRangeText(t, ta.selectionStart, ta.selectionEnd, 'end'); ta.dispatchEvent(new Event('input', { bubbles: true })); } }
function replaceRange(a, b, t, selA, selB) { const ta = $('cta'); ta.focus(); ta.setSelectionRange(a, b); insertText(t); if (selA != null) ta.setSelectionRange(selA, selB == null ? selA : selB); }
let editT = 0;
function onEdit() {
  const ta = $('cta'), u = curUnit(), before = u.code; u.code = ta.value; store();
  // breakpoints move with the lines when lines are added or removed above them
  const dl = ta.value.split('\n').length - before.split('\n').length; if (dl !== 0 && breaks().length) { const at = ta.value.slice(0, ta.selectionStart).split('\n').length; proj.breaks = breaks().map((k) => { const [n, l] = k.split(':'); return n === u.name && +l > at - (dl > 0 ? dl : 0) ? n + ':' + Math.max(1, +l + dl) : k; }); }
  CE.errLine = null; highlight(); caretInfo(); clearTimeout(editT); editT = setTimeout(() => { checkAll(); }, 450); popFor();
}
function lineInfo() { const ta = $('cta'), v = ta.value, s = ta.selectionStart, ls = v.lastIndexOf('\n', s - 1) + 1; let le = v.indexOf('\n', ta.selectionEnd); if (le < 0) le = v.length; return { v: v, s: s, ls: ls, le: le }; }
function onKey(e) {
  const ta = $('cta'), mod = e.metaKey || e.ctrlKey;
  if (CE.pop) { if (e.key === 'ArrowDown') { e.preventDefault(); movePop(1); return; } if (e.key === 'ArrowUp') { e.preventDefault(); movePop(-1); return; } if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); acceptPop(); return; } if (e.key === 'Escape') { e.preventDefault(); closePop(); return; } }
  if (e.key === 'F5' || (mod && e.key === 'Enter')) { e.preventDefault(); if (e.shiftKey) stopCode(); else if (CE.paused) stepP('run'); else runCode(); return; }
  if (e.key === 'F9') { e.preventDefault(); toggleBreak(CE.line); return; } if (e.key === 'F10') { e.preventDefault(); stepP('over'); return; } if (e.key === 'F11') { e.preventDefault(); stepP(e.shiftKey ? 'out' : 'into'); return; }
  if (mod && e.key.toLowerCase() === 's') { e.preventDefault(); store(); say('Saved in this browser. Use File > Save to keep a file.'); return; }
  if (mod && e.key.toLowerCase() === 'f') { e.preventDefault(); openFind(); return; }
  if (mod && e.code === 'Space') { e.preventDefault(); popFor(true); return; }
  if (mod && e.key === '/') { e.preventDefault(); toggleComment(); return; }
  if (mod && e.key.toLowerCase() === 'd') { e.preventDefault(); const L = lineInfo(); replaceRange(L.le, L.le, '\n' + L.v.slice(L.ls, L.le)); return; }
  if (e.key === 'Tab') {
    e.preventDefault(); const L = lineInfo(), ta2 = ta;
    if (ta2.selectionStart !== ta2.selectionEnd || e.shiftKey) {
      const block = L.v.slice(L.ls, L.le), lines = block.split('\n'); const out = lines.map((l) => (e.shiftKey ? l.replace(/^ {1,4}/, '') : '    ' + l)).join('\n'); const a = ta2.selectionStart, b = ta2.selectionEnd;
      replaceRange(L.ls, L.le, out); const d0 = e.shiftKey ? -Math.min(4, (lines[0].match(/^ */) || [''])[0].length) : 4; ta2.setSelectionRange(Math.max(L.ls, a + d0), L.ls + out.length - (b >= L.le ? 0 : 0)); return;
    }
    const col = ta2.selectionStart - L.ls; insertText(' '.repeat(4 - (col % 4))); return;
  }
  if (e.key === 'Enter' && !mod) {
    const L = lineInfo(), before = L.v.slice(L.ls, ta.selectionStart); const ind = (before.match(/^ */) || [''])[0]; const more = /[:(\[{]\s*$/.test(before) && !/#/.test(before.replace(/(["']).*?\1/g, '')) ? '    ' : '';
    const nxt = L.v[ta.selectionStart], pair = { '(': ')', '[': ']', '{': '}' }[before.trim().slice(-1)];
    if (pair && nxt === pair && ta.selectionStart === ta.selectionEnd) { e.preventDefault(); const p = ta.selectionStart; insertText('\n' + ind + '    \n' + ind); ta.setSelectionRange(p + 1 + ind.length + 4, p + 1 + ind.length + 4); return; }
    e.preventDefault(); insertText('\n' + ind + more); return;
  }
  if (e.key === 'Backspace' && ta.selectionStart === ta.selectionEnd && !mod) {
    const L = lineInfo(), before = L.v.slice(L.ls, ta.selectionStart);
    if (before.length && /^ +$/.test(before)) { e.preventDefault(); const k = before.length % 4 || 4; replaceRange(ta.selectionStart - k, ta.selectionStart, ''); return; }
    const p = ta.selectionStart, pr = L.v[p - 1], nx = L.v[p]; if (pr && nx && { '(': ')', '[': ']', '{': '}', '"': '"', "'": "'" }[pr] === nx) { e.preventDefault(); replaceRange(p - 1, p + 1, ''); return; }
  }
  if (!mod && !e.altKey && e.key.length === 1) {
    const p = ta.selectionStart, nx = ta.value[p], sel = ta.selectionStart !== ta.selectionEnd;
    if (')]}'.includes(e.key) && nx === e.key && !sel) { e.preventDefault(); ta.setSelectionRange(p + 1, p + 1); return; }
    if ((e.key === '"' || e.key === "'") && !sel) { const pr = ta.value[p - 1]; if (nx === e.key) { e.preventDefault(); ta.setSelectionRange(p + 1, p + 1); return; } if (!/[\w"']/.test(pr || ' ') && (!nx || /[\s)\]},:]/.test(nx))) { e.preventDefault(); insertText(e.key + e.key); ta.setSelectionRange(p + 1, p + 1); return; } }
    const close = { '(': ')', '[': ']', '{': '}' }[e.key];
    if (close) { if (sel) { e.preventDefault(); const t = ta.value.slice(ta.selectionStart, ta.selectionEnd); const a = ta.selectionStart; insertText(e.key + t + close); ta.setSelectionRange(a + 1, a + 1 + t.length); return; } if (!nx || /[\s)\]},:]/.test(nx)) { e.preventDefault(); insertText(e.key + close); ta.setSelectionRange(p + 1, p + 1); return; } }
  }
}
function toggleComment() {
  const ta = $('cta'), L = lineInfo(), lines = L.v.slice(L.ls, L.le).split('\n'), all = lines.every((l) => !l.trim() || /^\s*#/.test(l));
  const out = lines.map((l) => (!l.trim() ? l : all ? l.replace(/^(\s*)# ?/, '$1') : l.replace(/^(\s*)/, '$1# '))).join('\n'); const a = ta.selectionStart; replaceRange(L.ls, L.le, out); ta.setSelectionRange(L.ls, L.ls + out.length); void a;
}
function goTo(unitName, line) {
  const u = unitByName(unitName) || units()[0]; if (!u) return; if (mode !== 'code') setMode('code'); buildCodeUI(); if (CE.unit !== u.id) { CE.unit = u.id; loadUnit(); }
  const ta = $('cta'), v = ta.value.split('\n'); let pos = 0; for (let i = 0; i < Math.min(line - 1, v.length); i++) pos += v[i].length + 1; ta.focus(); ta.setSelectionRange(pos, pos + (v[line - 1] || '').length);
  ta.scrollTop = Math.max(0, (line - 6) * 20); syncScroll(); caretInfo();
}
// ---------- autocomplete ----------
function wordAt() { const ta = $('cta'), v = ta.value, p = ta.selectionStart; const m = /[A-Za-z_]\w*$/.exec(v.slice(Math.max(0, p - 60), p)); const w = m ? m[0] : ''; return { w: w, start: p - w.length, p: p, v: v }; }
function inStringOrComment(p) { for (const [a, b, c] of CE.tokens) if (p > a && p <= b && (c === 'com' || c === 'str')) { const t = $('cta').value.slice(a, b); return !(c === 'str' && /^[fF]/.test(t) && false); } return false; }
function userNames(v) {
  const o = new Set(); let m; const re = /^[ \t]*(?:def|class)[ \t]+([A-Za-z_]\w*)|^[ \t]*([A-Za-z_]\w*)[ \t]*(?::[^=\n]+)?=(?!=)|\bfor[ \t]+([A-Za-z_]\w*)|\bas[ \t]+([A-Za-z_]\w*)|^[ \t]*import[ \t]+([A-Za-z_]\w*)|^[ \t]*from[ \t]+\w+[ \t]+import[ \t]+(.+)$/gm;
  while ((m = re.exec(v))) { if (m[6]) m[6].split(',').forEach((x) => o.add(x.trim().split(/\s+as\s+/).pop())); else o.add(m[1] || m[2] || m[3] || m[4] || m[5]); }
  const pr = /def[ \t]+\w+\(([^)]*)\)/g; while ((m = pr.exec(v))) m[1].split(',').forEach((x) => { const n = x.replace(/[*:=].*$/, '').replace(/\*/g, '').trim(); if (n) o.add(n); });
  return Array.from(o).filter(Boolean);
}
function allUserNames() { const o = new Set(); units().forEach((u) => userNames(u.code).forEach((x) => o.add(x))); return Array.from(o); }
function sigOf(name) { const re = new RegExp('^[ \\t]*def[ \\t]+' + name + '\\(([^)]*)\\)', 'm'); for (const u of units()) { const m = re.exec(u.code); if (m) return '(' + m[1] + ')'; } return ''; }
function popFor(force) {
  const ta = $('cta'); if (ta.selectionStart !== ta.selectionEnd) return closePop();
  const { w, start, p, v } = wordAt(); if (inStringOrComment(p)) return closePop();
  const before = v.slice(0, start), line = before.slice(before.lastIndexOf('\n') + 1), last = before.slice(-1);
  let items = [];
  const add = (label, kind, detail, ins) => items.push({ label: label, kind: kind, detail: detail || '', ins: ins || label });
  const imp = /^[ \t]*(?:import|from)[ \t]+(\w*)$/.exec(line + w), frm = /^[ \t]*from[ \t]+(\w+)[ \t]+import[ \t]+(?:[\w, ]*,[ \t]*)?$/.exec(line);
  if (last === '.' && !/^\s*(from|import)\b/.test(line)) {
    const m = /([A-Za-z_][\w]*)((?:\.[A-Za-z_]\w*)*)\.$/.exec(before); if (!m) return closePop(); const root = m[1], chain = m[2];
    const nd = nodeIdents().find((x) => x.ident === root);
    if (!chain && root === 'app') Object.keys(APP_MEMBERS).forEach((k) => add(k, /^(say|emit|on|after|every|node|create|stop|beep)$/.test(k) ? 'fn' : 'prop', APP_MEMBERS[k]));
    else if (!chain && root === 'vars') { Object.keys(proj.vars || {}).forEach((k) => add(k, 'prop', 'variable')); add('keys', 'fn', ''); }
    else if (!chain && MOD_MEMBERS[root]) MOD_MEMBERS[root].forEach((k) => add(k, /^[A-Z_]+$/.test(k) || /^(pi|e|tau|inf|nan)$/.test(k) ? 'const' : 'fn', root));
    else if (root === 'self' && !chain) { const seen = new Set(); let mm; const re = /self\.([A-Za-z_]\w*)\s*(?:[+\-*\/]?=(?!=)|:)/g; while ((mm = re.exec(v))) seen.add(mm[1]); const dm = /^[ \t]+def[ \t]+([A-Za-z_]\w*)\(self/gm; while ((mm = dm.exec(v))) seen.add(mm[1]); seen.forEach((k) => add(k, 'prop', 'self')); }
    else if (nd && (!chain || /^\.(parent|children)$/.test(chain) || true)) {
      const T = TYPES[nd.n.type]; Object.keys(NODE_METHODS).forEach((k) => add(k, 'fn', NODE_METHODS[k])); Object.keys(T.props || {}).filter((k) => !/^(pos|dim|anchor|free)$/.test(k)).forEach((k) => add(k, 'prop', T.name)); NODE_ALWAYS.forEach((k) => { if (!items.some((i) => i.label === k)) add(k, 'prop', ''); });
    } else { ['str', 'list', 'dict', 'set'].forEach((t) => (RPL ? RPL.methodNames[t] : []).forEach((k) => { if (!items.some((i) => i.label === k)) add(k, 'fn', t); })); }
  } else if (frm) { (MOD_MEMBERS[frm[1]] || []).forEach((k) => add(k, 'fn', frm[1])); const um = unitByName(frm[1]); if (um) userNames(um.code).forEach((k) => add(k, 'prop', um.name)); }
  else if (imp) { Object.keys(MOD_MEMBERS).filter((k) => !/^(storage)$/.test(k)).forEach((k) => add(k, 'mod', 'module')); units().slice(1).forEach((u) => add(u.name, 'mod', 'your unit')); }
  else {
    if (!w && !force) return closePop();
    KW_SET.forEach((k) => add(k, 'kw', 'keyword')); BI_SET.forEach((k) => { if (!/^[A-Z]/.test(k) || /^(Exception|ValueError|TypeError|KeyError|IndexError|RuntimeError)$/.test(k)) add(k, 'fn', 'built-in'); });
    allUserNames().forEach((k) => add(k, 'prop', 'in your code' + (sigOf(k) ? ' ' + sigOf(k) : ''))); nodeIdents().forEach((x) => add(x.ident, 'node', TYPES[x.n.type].name)); APP_NAMES.forEach((k) => add(k, 'app', 'app'));
  }
  const q = w.toLowerCase(), seen = new Set();
  items = items.filter((i) => { if (seen.has(i.label)) return false; seen.add(i.label); const l = i.label.toLowerCase(); return !q || l.startsWith(q) || (q.length > 1 && l.includes(q)); }).sort((a, b) => { const as = a.label.toLowerCase().startsWith(q) ? 0 : 1, bs = b.label.toLowerCase().startsWith(q) ? 0 : 1; return as - bs || a.label.length - b.label.length || a.label.localeCompare(b.label); }).slice(0, 14);
  if (!items.length || (items.length === 1 && items[0].label === w)) return closePop();
  showPop(items, start, w);
}
const KIND_ICON = { kw: 'k', fn: 'ƒ', prop: 'p', node: 'o', app: 'a', mod: 'm', const: 'c' };
function showPop(items, start, w) {
  const pop = $('cpop'), ta = $('cta'); pop.textContent = '';
  items.forEach((it, i) => { const r = el('div', 'pi' + (i === 0 ? ' on' : ''), '<i class="k-' + it.kind + '">' + (KIND_ICON[it.kind] || '·') + '</i><b>' + esc(it.label) + '</b><em>' + esc(it.detail) + '</em>'); r.addEventListener('mousedown', (e) => { e.preventDefault(); CE.pop.i = i; acceptPop(); }); pop.appendChild(r); });
  CE.pop = { items: items, i: 0, start: start, w: w };
  const v = ta.value.slice(0, start), ln = v.split('\n'), row = ln.length - 1, col = ln[row].length, cw = charW();
  pop.hidden = false; const ed = $('cedit').getBoundingClientRect(); const x = 14 + col * cw - ta.scrollLeft, y = 14 + (row + 1) * 20 - ta.scrollTop;
  pop.style.left = Math.max(4, Math.min(x + 52, ed.width - 290)) + 'px'; pop.style.top = Math.min(y + 2, ed.height - 40) + 'px'; if (y > ed.height - 260) pop.style.top = Math.max(4, y - 20 - pop.offsetHeight) + 'px';
}
let CW = 0; function charW() { if (CW) return CW; const s = el('span', '', 'mmmmmmmmmm'); s.style.cssText = 'position:absolute;visibility:hidden;white-space:pre;font:13px/20px \'JetBrains Mono\',ui-monospace,Menlo,Consolas,monospace'; document.body.appendChild(s); CW = s.getBoundingClientRect().width / 10 || 7.8; s.remove(); return CW; }
try { document.fonts && document.fonts.ready.then(() => { CW = 0; }); } catch (e) {}
function closePop() { CE.pop = null; const p = $('cpop'); if (p) p.hidden = true; }
function movePop(d) { const P = CE.pop; if (!P) return; P.i = (P.i + d + P.items.length) % P.items.length; [...$('cpop').children].forEach((c, i) => c.classList.toggle('on', i === P.i)); const c = $('cpop').children[P.i]; if (c && c.scrollIntoView) c.scrollIntoView({ block: 'nearest' }); }
function acceptPop() { const P = CE.pop; if (!P) return; const it = P.items[P.i], ta = $('cta'); const end = ta.selectionStart; let ins = it.ins; if (it.kind === 'fn' && !/^[A-Z]/.test(it.label) && !/^\s*(import|from)\b/.test(ta.value.slice(ta.value.lastIndexOf('\n', P.start) + 1, P.start))) ins += '()'; closePop(); replaceRange(P.start, end, ins); if (ins.endsWith('()')) { const p = P.start + ins.length - 1; ta.setSelectionRange(p, p); } }
// ---------- find and replace ----------
function openFind() { const f = $('cfind'); f.hidden = false; const ta = $('cta'); const sel = ta.value.slice(ta.selectionStart, ta.selectionEnd); if (sel && !sel.includes('\n')) $('cfq').value = sel; $('cfq').focus(); $('cfq').select(); findNext(false); }
function closeFind() { $('cfind').hidden = true; $('cta').focus(); }
function findNext(advance, back) {
  const ta = $('cta'), q = $('cfq').value, v = ta.value; if (!q) { $('cfc').textContent = ''; return; }
  const idx = []; let i = -1; while ((i = v.indexOf(q, i + 1)) >= 0) idx.push(i); $('cfc').textContent = idx.length + (idx.length === 1 ? ' match' : ' matches'); if (!idx.length) return;
  const from = advance ? (back ? ta.selectionStart - 1 : ta.selectionEnd) : ta.selectionStart; let pick = back ? [...idx].reverse().find((x) => x < from) : idx.find((x) => x >= from); if (pick == null) pick = back ? idx[idx.length - 1] : idx[0];
  ta.setSelectionRange(pick, pick + q.length); const line = v.slice(0, pick).split('\n').length; if ((line - 1) * 20 < ta.scrollTop || line * 20 > ta.scrollTop + ta.clientHeight - 20) ta.scrollTop = Math.max(0, (line - 5) * 20); syncScroll(); caretInfo();
}
function replaceOne() { const ta = $('cta'), q = $('cfq').value; if (!q) return; if (ta.value.slice(ta.selectionStart, ta.selectionEnd) === q) replaceRange(ta.selectionStart, ta.selectionEnd, $('cfr').value); findNext(true); }
function replaceAll() { const ta = $('cta'), q = $('cfq').value; if (!q) return; const n = ta.value.split(q).length - 1; replaceRange(0, ta.value.length, ta.value.split(q).join($('cfr').value)); $('cfc').textContent = n + ' replaced'; }
// ---------- checking while you type ----------
function checkAll() {
  if (!RPL) return; const probs = [], known = APP_NAMES.concat(nodeIdents().map((x) => x.ident));
  units().forEach((u) => {
    let ast = null; try { ast = RPL.parse(u.code); } catch (e) { if (e && e.rpSyntax) probs.push({ unit: u.name, line: e.line, col: e.col, kind: 'error', message: 'SyntaxError: ' + e.message }); else throw e; }
    if (ast) RPL.lint(ast, known).forEach((w) => probs.push({ unit: u.name, line: w.line, kind: 'warning', message: w.message }));
  });
  CE.problems = probs; const n = probs.length; const b = $('cpn'); if (b) { b.textContent = n; b.className = probs.some((p) => p.kind === 'error') ? 'bad' : n ? 'warn' : ''; }
  highlight(); if (CE.bottom === 'problems') drawBottom();
}
// ---------- the console ----------
function conLine(kind, text, loc, nolog) {
  let e = null; if (!nolog) { CE.log = CE.log || []; e = { k: kind, t: text, loc: loc }; CE.log.push(e); if (CE.log.length > 1500) CE.log.shift(); }
  const out = $('cout'); if (!out || CE.bottom !== 'console') return { e: e };
  const stick = out.scrollTop + out.clientHeight >= out.scrollHeight - 24;
  const d = el('div', 'cl ' + kind); if (loc) { d.classList.add('go'); d.addEventListener('click', () => goTo(loc.file, loc.line)); d.title = 'Jump to ' + loc.file + ', line ' + loc.line; } d.textContent = text; out.appendChild(d);
  while (out.children.length > 1500) out.removeChild(out.firstChild); if (stick) out.scrollTop = out.scrollHeight; return { d: d, e: e };
}
function conWrite(text, kind) {
  const parts = String(text).split('\n'), out = $('cout');
  parts.forEach((p, i) => {
    if (i === parts.length - 1 && p === '') { CE.cur = null; return; }
    if (!CE.cur) CE.cur = conLine(kind === 'err' ? 'err' : 'out', ''); const c = CE.cur; if (c.e) c.e.t += p; if (c.d) c.d.textContent += p; if (i < parts.length - 1) CE.cur = null;
  });
  if (out && CE.bottom === 'console') out.scrollTop = out.scrollHeight;
}
function conFault(info) {
  CE.cur = null; if (CE.bottom !== 'console') { CE.bottom = 'console'; drawBottom(); }
  const first = info.text.split('\n'); first.forEach((ln, i) => { const m = /^\s*File "([^"]+)", line (\d+)/.exec(ln); conLine(i === first.length - 1 ? 'err bold' : 'err', ln, m ? { file: m[1], line: +m[2] } : null); });
  if (info.file && info.line) { CE.errLine = { file: info.file, line: info.line }; if (mode === 'code') highlight(); }
}
function drawBottom() {
  [...$('cbtabs').children].forEach((b) => { if (b.dataset.b) b.classList.toggle('on', b.dataset.b === CE.bottom); });
  const out = $('cout'); $('cin').hidden = CE.bottom === 'problems' && false; clearInterval(CE.liveT);
  if (CE.bottom === 'console') { out.className = ''; out.textContent = ''; CE.cur = null; (CE.log || []).forEach((l) => conLine(l.k, l.t, l.loc, true)); out.scrollTop = out.scrollHeight; return; }
  CE.log = CE.log || []; out.className = 'panel2';
  if (CE.bottom === 'problems') {
    out.textContent = ''; if (!CE.problems.length) { out.appendChild(el('p', 'note', 'No problems found. Nice!')); return; }
    CE.problems.forEach((p) => { const r = el('div', 'pr ' + p.kind, '<i></i><b>' + esc(p.message) + '</b><em>' + esc(p.unit) + '.py : line ' + p.line + '</em>'); r.addEventListener('click', () => goTo(p.unit, p.line)); out.appendChild(r); }); return;
  }
  if (CE.bottom === 'vars') { drawVars(); CE.liveT = setInterval(() => { if (CE.bottom === 'vars' && !CE.paused) drawVars(); }, 700); }
}
function drawVars() {
  const out = $('cout'); if (CE.bottom !== 'vars') return; const ip = CE.running && CE.running.ripple(); out.textContent = '';
  if (!ip) { out.appendChild(el('p', 'note', 'Run the app (F5) to watch its variables here. Click a line number in the editor to set a breakpoint, and the app will stop there.')); return; }
  if (CE.paused) { const st = el('div', 'stk', '<b>Paused</b> in ' + esc(CE.paused.file) + ', line ' + CE.paused.line); out.appendChild(st); CE.paused.stack.slice().reverse().forEach((f) => { const r = el('div', 'pr', '<i></i><b>' + esc(f.fn) + '</b><em>' + esc(f.file) + '.py : line ' + f.line + '</em>'); r.addEventListener('click', () => goTo(f.file, f.line)); out.appendChild(r); }); }
  const vs = ip.scopeVars(CE.paused ? CE.paused.scope : null); if (!vs.length) { out.appendChild(el('p', 'note', 'No variables yet.')); return; }
  const t = el('table', 'vt', '<tr><th>Name</th><th>Value</th><th>Type</th></tr>'); vs.forEach((v) => { const r = el('tr', v.scope); r.innerHTML = '<td>' + esc(v.name) + '</td><td>' + esc(v.value) + '</td><td>' + esc(v.type) + '</td>'; t.appendChild(r); }); out.appendChild(t);
}
function onConsoleKey(e) {
  const inp = $('cinput');
  if (e.key === 'ArrowUp') { e.preventDefault(); if (CE.hi > 0) CE.hi--; inp.value = CE.hist[CE.hi] || ''; return; } if (e.key === 'ArrowDown') { e.preventDefault(); if (CE.hi < CE.hist.length) CE.hi++; inp.value = CE.hist[CE.hi] || ''; return; }
  if (e.key !== 'Enter') return; const src = inp.value; inp.value = '';
  if (CE.askResolve) { const r = CE.askResolve; CE.askResolve = null; inp.placeholder = CE.askHold; conLine('in', src); r(src); return; }
  if (!src.trim()) return; CE.hist.push(src); CE.hi = CE.hist.length; CE.bottom = 'console'; drawBottom(); conLine('in', '›  ' + src);
  let ip = CE.running && CE.running.ripple(), scope;
  if (ip) { if (CE.paused) scope = CE.paused.scope; } else { if (!CE.repl) { const R = OmiRipple(); CE.repl = new R.Interp({ out: (t, k) => conWrite(t, k), error: (i) => conFault(i) }); CE.replR = R; } ip = CE.repl; }
  let p; try { p = ip.evalLine(src, scope); } catch (x) { const i = ip.formatError(x); conLine('err', i ? i.text : String(x)); return; }
  p.then((r) => { if (r && r.text != null) conLine('res', r.text); if (CE.paused) drawVars(); }, (x) => { const i = ip.formatError(x); if (i) conLine('err', i.text); });
}
// ---------- running, stopping, stepping ----------
function appOpts(extra) {
  return Object.assign({
    print: (t, k) => conWrite(t, k), fault: (i) => { conFault(i); }, say: (m) => codeSay(m), error: (e) => { conLine('err', 'Oops: ' + e.message); codeSay('Oops: ' + e.message); },
    ask: (p) => new Promise((ok) => { if (mode !== 'code') { ok(window.prompt(p) || ''); return; } CE.bottom = 'console'; drawBottom(); conLine('out', p); CE.askHold = $('cinput').placeholder; $('cinput').placeholder = 'The app asks: ' + p; $('cinput').focus(); CE.askResolve = ok; })
  }, extra || {});
}
function codeSay(m) { const t = $('ctoast'); if (!t) return; t.textContent = m; t.classList.add('on'); clearTimeout(codeSay.t); codeSay.t = setTimeout(() => t.classList.remove('on'), 2600); }
function fitPreview() { const s = $('cscreen'), box = $('cstage'); if (!s || !box || box.offsetParent === null) return; const w = $('cprev').clientWidth - 16; if (w < 40) return; const sc = w / DW; box.style.width = w + 'px'; box.style.height = Math.round(DH * sc) + 'px'; s.style.transform = 'scale(' + sc + ')'; }
function drawCodePreview() { if (CE.running || !CE.built) return; const s = $('cscreen'); fitPreview(); OmiRT(runCopy(), s, { design: true, say: () => { }, error: () => { } }); }
function runCode() {
  if (!RPL) { say('The Ripple language did not load.'); return; }
  checkAll(); const errs = CE.problems.filter((p) => p.kind === 'error');
  if (errs.length) { CE.bottom = 'problems'; drawBottom(); goTo(errs[0].unit, errs[0].line); say('Fix the error first: ' + errs[0].message); return; }
  stopCode(true); closeTest(); stopMini(true); CE.errLine = null; CE.log = []; CE.cur = null; CE.bottom = 'console'; drawBottom(); conLine('info', '— Running ' + (proj.name || 'app') + ' —');
  fitPreview(); const s = $('cscreen'); $('cst').textContent = 'Running'; $('cstop').disabled = false; $('crun').classList.add('on');
  CE.running = OmiRT(runCopy(), s, appOpts({ debug: { breakpoints: breaks() }, onPause: onPause, stopped: () => { conLine('info', '— The app stopped itself —'); stopCode(true); } }));
}
function stopCode(quiet) {
  if (CE.running) { CE.running.stop(); CE.running = null; if (!quiet) conLine('info', '— Stopped —'); }
  CE.paused = null; if (CE.askResolve) { CE.askResolve(''); CE.askResolve = null; if ($('cinput')) $('cinput').placeholder = CE.askHold || ''; }
  if (!CE.built) return; $('cst').textContent = 'Not running'; $('cstop').disabled = true; $('crun').classList.remove('on'); setDbgButtons(false); if (!quiet) { drawCodePreview(); highlight(); }
}
function onPause(p) {
  CE.paused = p; setDbgButtons(true); $('cst').textContent = 'Paused'; if (mode !== 'code') setMode('code'); goTo(p.file, p.line); CE.bottom = 'vars'; drawBottom(); highlight();
}
function stepP(m) { const p = CE.paused; if (!p) return; CE.paused = null; setDbgButtons(false); $('cst').textContent = 'Running'; p.resume(m); highlight(); }
function setDbgButtons(on) { ['ccont', 'cover', 'cinto', 'cout2'].forEach((i) => { if ($(i)) $(i).disabled = !on; }); }
// ---------- the left panel in the Code workspace: snippets, objects, reference ----------
const SNIPPETS = [
  ['When a button is clicked', 'def Button_clicked():\n    Label.text = "You clicked me!"\n'], ['When text changes', 'def Input_changed(value):\n    Label.text = "You typed: " + value\n'],
  ['Count up (global)', 'count = 0\n\ndef Button_clicked():\n    global count\n    count += 1\n    Label.text = str(count)\n'], ['If / elif / else', 'if score > 90:\n    grade = "A"\nelif score > 80:\n    grade = "B"\nelse:\n    grade = "C"\n'],
  ['For loop', 'for i in range(5):\n    print(i)\n'], ['While loop', 'n = 0\nwhile n < 3:\n    print(n)\n    n += 1\n'], ['Function', 'def greet(name, punctuation="!"):\n    return "Hello, " + name + punctuation\n'],
  ['Class', 'class Player:\n    def __init__(self, name):\n        self.name = name\n        self.score = 0\n\n    def add(self, points):\n        self.score += points\n        return self.score\n'], ['Try / except', 'try:\n    n = int(Input.value)\nexcept ValueError:\n    say("Please type a number")\n'],
  ['List comprehension', 'squares = [x * x for x in range(10) if x % 2 == 0]\n'], ['Dictionary', 'ages = {"Ann": 31, "Bo": 27}\nfor name, age in ages.items():\n    print(f"{name} is {age}")\n'], ['f-string', 'name = "Ada"\nprint(f"Hello {name}, 2 + 2 = {2 + 2}")\n'],
  ['Repeat every second', 'def tick():\n    Label.text = str(int(Label.text) + 1)\n\nevery(1, tick)\n'], ['Do something later', 'def later():\n    say("Time is up!")\n\nafter(3, later)\n'], ['Wait (sleep)', 'def Button_clicked():\n    Label.text = "Wait..."\n    sleep(2)\n    Label.text = "Done!"\n'],
  ['Make a component', 'item = Box.add("label", text="New!", size=20)\n'], ['Bold button (wrap the selection)','def Bold_clicked():\n    # with text selected it goes inside the stars; with nothing selected the caret lands between them\n    user.caret.wrap("**")\n'], ['Type at the user\'s caret','user.caret.insert(":)")             # after the caret (it stays put)\nuser.caret.insert("Hi ", "before")   # before it (the caret ends after the text)\nuser.caret.move(-2)\nprint(user.caret.loc, user.caret.pos)  # [x, y] in px, and the index\nuser.caret.delete(1)\n\ndef on_typed(text):\n    print("typed", text)\n'], ['Copies in a scroll box','Row.hide()                  # the template\nitem = Row.copy(List, "Milk")   # {info}, {index} in its texts get filled in\nprint(item.info)\nitem.remove()\nList.clear_copies()\n'], ['Unrestrained','Label.unrestrained = True\nLabel.move(120, 40)\n'], ['Save and load', 'storage.set("name", "Ada")\nname = storage.get("name", "nobody")\n'], ['Send a signal', 'emit("go", 42)\n\ndef on_signal_go(value):\n    print("got", value)\n'],
  ['Get data from the web', 'def Button_clicked():\n    r = http.get("https://api.github.com/zen")\n    Label.text = r.text\n'], ['Random number', 'import random\nn = random.randint(1, 6)\n'], ['Key pressed', 'def on_key(key):\n    if key == "ArrowUp":\n        Label.text = "Up!"\n']
];
const REFERENCE = [
  ['Language', [['Variables', 'x = 5\nname = "Ada"\nok = True\nnothing = None\n'], ['Lists', 'fruits = ["apple", "kiwi"]\nfruits.append("fig")\nprint(fruits[0], len(fruits), fruits[-1])\n'], ['Dictionaries', 'd = {"a": 1}\nd["b"] = 2\nprint(d.get("c", 0), list(d.keys()))\n'], ['Slices', 's = "hello"\nprint(s[1:3], s[::-1], s[-2:])\n'], ['Lambda and sorting', 'words = ["pear", "fig", "apple"]\nprint(sorted(words, key=len))\nprint(list(map(lambda w: w.upper(), words)))\n'], ['Unpacking', 'a, b = 1, 2\nfirst, *rest = [1, 2, 3]\n'], ['Inheritance', 'class Dog(Animal):\n    def speak(self):\n        return super().speak() + " Woof!"\n'], ['Raise an error', 'if x < 0:\n    raise ValueError("x must be positive")\n'], ['import another unit', 'import helpers\nfrom helpers import hello\n']]],
  ['Objects (your components)', [['Read and set properties', 'Title.text = "Hi"\nTitle.color = "#ef4444"\nprint(Input.value)\n'], ['Move and resize', 'Box.move(40, 80)\nBox.resize(300, 120)\nBox.x = 100\n'], ['Show / hide', 'Panel.hide()\nPanel.show()\nPanel.visible = False\n'], ['Events by name', 'def Button_clicked():   # Name_event\n    pass\n'], ['Events with on()', '@Button.on("clicked")\ndef pressed():\n    pass\n\nSlider.on("changed", lambda v: print(v))\n'], ['Find a component', 'btn = app.node("Button")\nprint(btn.type, btn.name)\n'], ['Make components while running', 'row = List.add("label", text="Item", size=18)\nrow.remove()\n']]],
  ['App', [['Messages', 'say("Hello!")\n'], ['Variables shared with blocks', 'vars.score = 10\nprint(vars["score"])\n'], ['Signals', 'emit("go", 1)\napp.on("go", lambda v: print(v))\n'], ['Timers', 'every(1, tick)\nafter(5, finish)\n'], ['Storage', 'storage.set("k", [1, 2])\nprint(storage.get("k"))\n'], ['Web requests', 'r = http.get("https://example.com/data.json")\nprint(r.status, r.json())\n'], ['Beep', 'app.beep(660)\n'], ['Ask and confirm', 'name = app.ask("Your name?")\nif app.confirm("Save it?"):\n    app.toast("Saved, " + name)\n'], ['Shortcut', '@app.shortcut("mod+s")\ndef save():\n    app.toast("Saved")\n'], ['Open and save files', 'f = app.open_file(".txt")\nif f:\n    app.save_file("copy.txt", f.text)\n'], ['Use a Document', 'Document.do("bold")\nDocument.insert("# A heading")\nprint(Document.words, Document.headings())\nDocument.do("export:docx")\n']]],
  ['Modules', [['math', 'import math\nprint(math.sqrt(16), math.pi, math.floor(2.7))\n'], ['random', 'import random\nrandom.choice(["a", "b"])\nrandom.randint(1, 10)\n'], ['json', 'import json\ntext = json.dumps({"a": [1, 2]}, indent=2)\ndata = json.loads(text)\n'], ['re', 'import re\nm = re.search(r"(\\d+)", "room 42")\nprint(m.group(1))\n'], ['time and datetime', 'import time\nfrom datetime import datetime\nprint(datetime.now().strftime("%H:%M"))\n']]]
];
function drawCodeBox() {
  const p = $('tbody'), keep = p.scrollTop, q = $('q').value.trim().toLowerCase(); p.textContent = ''; $('tbtitle').textContent = 'Code'; $('q').placeholder = 'Search snippets and help...';
  const sel0 = catSel.code, sec = (t) => p.appendChild(el('h3', 'sec static', esc(t)));
  const card = (title, sub, code) => { const b = el('button', 'snip', '<b>' + esc(title) + '</b>' + (sub ? '<em>' + esc(sub) + '</em>' : '') + '<pre>' + esc(code.trim().split('\n').slice(0, 3).join('\n')) + '</pre>'); b.type = 'button'; b.title = 'Click to put this into your code'; b.addEventListener('click', () => insertSnippet(code)); p.appendChild(b); };
  if (sel0 === 'snip' || q) { if (!q) sec('Snippets'); SNIPPETS.filter((s) => !q || (s[0] + s[1]).toLowerCase().includes(q)).forEach((s) => card(s[0], '', s[1])); }
  if (sel0 === 'ref' || q) REFERENCE.forEach(([t, items]) => { const m = items.filter((s) => !q || (s[0] + s[1]).toLowerCase().includes(q)); if (!m.length) return; sec(t); m.forEach((s) => card(s[0], '', s[1])); });
  if (sel0 === 'obj' && !q) {
    sec('Your components'); p.appendChild(el('p', 'note modnote', 'Click a name to put it in your code. Use the arrow to see what it can do.'));
    nodeIdents().forEach((x) => {
      const T = TYPES[x.n.type], row = el('div', 'orow'), b = el('button', 'obtn', '<span class="ci">' + ic(T.icon) + '</span><b>' + esc(x.ident) + '</b><em>' + esc(T.name) + '</em>'); b.type = 'button'; b.addEventListener('click', () => { insertText(x.ident); select(x.id); }); row.appendChild(b);
      const sub = el('div', 'osub'); sub.hidden = !CE.open || CE.open !== x.id; const tg = el('button', 'otg', ic(sub.hidden ? 'chevR' : 'chevD')); tg.type = 'button'; tg.addEventListener('click', () => { CE.open = CE.open === x.id ? null : x.id; drawCodeBox(); }); row.insertBefore(tg, b);
      if (!sub.hidden) { Object.keys(T.props || {}).filter((k) => !/^(pos|dim|anchor|free)$/.test(k)).concat(NODE_ALWAYS.slice(0, 4)).forEach((k) => { const c = el('button', 'ochip', esc(k)); c.type = 'button'; c.addEventListener('click', () => insertText(x.ident + '.' + k)); sub.appendChild(c); }); Object.keys(NODE_METHODS).forEach((k) => { const c = el('button', 'ochip fn', esc(k) + '()'); c.type = 'button'; c.addEventListener('click', () => insertText(x.ident + '.' + k + '()')); sub.appendChild(c); }); }
      p.appendChild(row); p.appendChild(sub);
    });
  }
  p.scrollTop = keep;
}
function insertSnippet(code) { if (mode !== 'code') return; const ta = $('cta'), L = lineInfo(), ind = (L.v.slice(L.ls, ta.selectionStart).match(/^ */) || [''])[0]; const text = code.replace(/\n$/, '').split('\n').map((l, i) => (i ? ind + l : l)).join('\n'); insertText(text + '\n'); }
// ---------- from the Properties panel: write code for an event ----------
function eventStub(n, ev) { const id = identOfName(n.name), arg = { changed: 'value', submitted: 'value', toggled: 'checked' }[ev] || ''; return 'def ' + id + '_' + ev + '(' + arg + '):\n    pass\n'; }
function writeHandler(nodeId, ev) {
  const n = nodeOf(nodeId); if (!n) return; const fname = identOfName(n.name) + '_' + ev;
  ensureUnit(); const re = new RegExp('^def[ \\t]+' + fname + '\\(', 'm'); const hit = units().find((u) => re.test(u.code));
  if (hit) { const line = hit.code.slice(0, hit.code.search(re)).split('\n').length; if (mode !== 'code') setMode('code'); goTo(hit.name, line); return; }
  const u = units()[0]; u.code = u.code.replace(/\s*$/, '') + '\n\n\n' + eventStub(n, ev); store(); if (mode !== 'code') setMode('code'); CE.unit = u.id; loadUnit();
  const lines = u.code.split('\n').length; goTo(u.name, lines - 1); const ta = $('cta'); const L = lineInfo(); void L; ta.setSelectionRange(ta.value.length - 1, ta.value.length - 1);
}
function drawCode() {
  buildCodeUI(); ensureUnit(); const u = curUnit(), ta = $('cta'); if (ta.value !== u.code) ta.value = u.code; drawTabs(); highlight(); checkAll(); drawBottom(); $('cprev').hidden = !CE.side; $('csp2').hidden = !CE.side;
  requestAnimationFrame(() => { fitPreview(); drawCodePreview(); syncScroll(); });
}

/* ---- 30-shell.js ---- */
/* Omicron editor, part 6: the shell behaviour. Panel layout (resize, hide, one saved layout per workspace), Design / Logic switching, the menus, the live preview, Test mode, files and samples. */
// ---------- panel layout: each workspace remembers its own widths and which panels are open ----------
const LAYOUT_DEFAULT = { design: { tw: 292, rw: 330, to: true, ro: true }, logic: { tw: 330, rw: 300, to: true, ro: true }, code: { tw: 300, rw: 330, to: true, ro: true } };
let LAYOUT = clone(LAYOUT_DEFAULT);
try { const s = JSON.parse(localStorage.getItem('omicron_layout_v2') || 'null'); if (s) ['design', 'logic', 'code'].forEach((k) => { if (s[k]) LAYOUT[k] = Object.assign({}, LAYOUT_DEFAULT[k], s[k]); }); } catch (e) { }
const saveLayout = () => { try { localStorage.setItem('omicron_layout_v2', JSON.stringify(LAYOUT)); } catch (e) { } };
function applyLayout() {
  const L = LAYOUT[mode], m = $('main');
  m.style.setProperty('--tw', L.to ? L.tw + 'px' : '0px'); m.style.setProperty('--rw', L.ro ? L.rw + 'px' : '0px');
  m.classList.toggle('no-tool', !L.to); m.classList.toggle('no-right', !L.ro);
  afterResize();
}
function afterResize() { if (mode === 'design') requestAnimationFrame(applyZoom); }
function dragSplit(id, key, openKey, sign, min, max) {
  const sp = $(id);
  sp.addEventListener('pointerdown', (e) => {
    e.preventDefault(); const L = LAYOUT[mode], start = e.clientX, w0 = L[openKey] ? L[key] : 0; sp.setPointerCapture(e.pointerId); sp.classList.add('drag');
    const mv = (ev) => { const w = w0 + (ev.clientX - start) * sign; if (w < 110) { L[openKey] = false; } else { L[openKey] = true; L[key] = Math.max(min, Math.min(max, w)); } applyLayout(); };
    const up = () => { sp.classList.remove('drag'); sp.removeEventListener('pointermove', mv); sp.removeEventListener('pointerup', up); saveLayout(); };
    sp.addEventListener('pointermove', mv); sp.addEventListener('pointerup', up);
  });
  sp.addEventListener('dblclick', () => { const L = LAYOUT[mode]; L[openKey] = !L[openKey]; if (L[openKey] && L[key] < min) L[key] = min; applyLayout(); saveLayout(); });
}
dragSplit('sp1', 'tw', 'to', 1, 210, 520); dragSplit('sp2', 'rw', 'ro', -1, 250, 560);
function togglePanel(k) { const L = LAYOUT[mode]; L[k] = !L[k]; applyLayout(); saveLayout(); }

// ---------- Design / Logic: the same shell, different contents. Nothing is reloaded, the project stays as it is ----------
function setMode(m) {
  if (m === mode) return; if (mode === 'code') stopCode(true); mode = m; app.dataset.mode = m;
  $('wsDesign').hidden = m !== 'design'; $('wsLogic').hidden = m !== 'logic'; $('wsCode').hidden = m !== 'code';
  [...$('modes').children].forEach((b) => b.classList.toggle('on', b.dataset.m === m));
  $('q').value = ''; applyLayout(); drawCats(); drawToolbox(); drawPane();
  if (m === 'design') { drawDesign(); applyZoom(); } else if (m === 'code') drawCode(); else { drawScript(); drawMini(); }
  try { localStorage.setItem('omicron_mode', m); } catch (e) { }
}
$('modes').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) setMode(b.dataset.m); });

function renderAll() { drawCats(); drawToolbox(); drawPane(); if (mode === 'design') { drawDesign(); applyZoom(); } else if (mode === 'code') { stopCode(true); drawCode(); } else { drawScript(); drawMini(); } }
function changed(full) { store(); snap(); stopMini(true); if (mode === 'design') drawDesign(); drawPane(); if (full !== false) { drawToolbox(); if (mode === 'logic') drawScript(); } drawMini(); if (mode === 'code') drawCodePreview(); }
$('pname').addEventListener('input', (e) => { proj.name = e.target.value; store(); });

// ---------- the live preview in Logic, and Test mode ----------
let mini = null, miniOpen = true, test = null;
const MW = 360;
function drawMini() {
  if (mode !== 'logic' || !proj) return; if (mini) return;
  const s = $('mscreen'); s.style.transform = 'scale(' + MW / DW + ')'; OmiRT(clone(proj), s, { design: true, say: () => { }, error: () => { } });
}
function startMini() {
  stopMini(true); const s = $('mscreen'); $('mini').classList.add('open'); if (!miniOpen) toggleMini();
  mini = OmiRT(runCopy(), s, appOpts({ say: (m) => miniSay(m), error: (e) => miniSay('Oops: ' + e.message), fault: (i) => { conFault(i); miniSay('Oops: ' + (i.message || i.type)); }, stopped: () => stopMini() }));
  $('mflag').classList.add('on'); $('mst').textContent = 'Running';
}
function stopMini(quiet) { if (mini) { mini.stop(); mini = null; } $('mflag').classList.remove('on'); $('mst').textContent = 'Not running'; if (!quiet) drawMini(); }
function miniSay(m) { const t = $('mtoast'); t.textContent = m; t.classList.add('on'); clearTimeout(miniSay.t); miniSay.t = setTimeout(() => t.classList.remove('on'), 2500); }
function toggleMini() { miniOpen = !miniOpen; $('mini').classList.toggle('shut', !miniOpen); $('mtog').innerHTML = ic(miniOpen ? 'chevD' : 'chevU'); }
$('mflag').addEventListener('click', startMini); $('mstop').addEventListener('click', () => stopMini()); $('mtog').addEventListener('click', toggleMini);

/* Test mode: the same stage as Design, fitted to the window. */
function openTest() {
  closeTest(); stopMini(true); stopCode(true); $('testmode').hidden = false; const root = $('troot'); root.textContent = '';
  // the same DW x DH stage as the Design view, only scaled to fit, so Test always matches what you designed
  const sc = proj.nodes[0], bg = (sc.props && sc.props.bg) || '#fff';
  const wrap = el('div'), stage = el('div'); wrap.style.cssText = 'position:relative;flex:none;overflow:hidden;box-shadow:0 8px 40px rgba(0,0,0,.35)'; stage.style.cssText = 'position:absolute;left:0;top:0;width:' + DW + 'px;height:' + DH + 'px;transform-origin:0 0;overflow:hidden;background:' + bg; wrap.appendChild(stage); root.appendChild(wrap);
  root.style.cssText = 'display:flex;align-items:center;justify-content:center;background:#10131c;overflow:hidden';
  const fit = () => { const k = Math.max(0.1, Math.min(root.clientWidth / DW, root.clientHeight / DH)); wrap.style.width = Math.round(DW * k) + 'px'; wrap.style.height = Math.round(DH * k) + 'px'; stage.style.transform = 'scale(' + k + ')'; $('tsize').textContent = DW + ' × ' + DH + ' px, shown at ' + Math.round(k * 100) + '%'; };
  test = { rt: OmiRT(runCopy(), stage, appOpts({ say: (m) => say(m), error: (e) => say('Oops: ' + e.message), fault: (i) => { conFault(i); say('Oops: ' + (i.message || i.type) + ' (see the Console in Code)'); }, stopped: () => say('The app stopped') })) };
  fit(); if (window.ResizeObserver) { test.ro = new ResizeObserver(fit); test.ro.observe(root); }
}
function closeTest() { if (!test) return; test.rt.stop(); if (test.ro) test.ro.disconnect(); test = null; $('troot').textContent = ''; $('testmode').hidden = true; }
$('test').addEventListener('click', () => { if (test) closeTest(); else openTest(); }); $('tstop').addEventListener('click', closeTest);
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && test) { if (!test.rt.kit || !Object.keys(test.rt.kit.docs).length) closeTest(); /* big apps use Esc themselves: the Close button ends the test */ return; }
  if (!(app.contains(e.target) || e.target === document.body) || /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) || e.target.isContentEditable || test) return;
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'z') { e.preventDefault(); goHist(e.shiftKey ? 1 : -1); }
  else if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'y') { e.preventDefault(); goHist(1); }
});
$('undo').addEventListener('click', () => goHist(-1)); $('redo').addEventListener('click', () => goHist(1));

// ---------- the look: Poolside (default) or Twilight ----------
function setTheme(k) { if (k === 'dark') app.dataset.theme = 'dark'; else delete app.dataset.theme; try { localStorage.setItem('omicron_look', k); } catch (e) { /* private window */ } }
try { if (localStorage.getItem('omicron_look') === 'dark') app.dataset.theme = 'dark'; } catch (e) { /* private window */ }

// ---------- menus ----------
let openMenu = null;
const closeMenu = () => { if (openMenu) { openMenu.remove(); openMenu = null; } };
document.addEventListener('pointerdown', (e) => { if (openMenu && !openMenu.contains(e.target) && !e.target.closest('[aria-haspopup]') && !e.target.closest('#viewbtn,#helpbtn')) closeMenu(); }, true);
function showMenu(btn, items, cls) {
  const was = openMenu && openMenu.__btn === btn; closeMenu(); if (was) return;
  const m = el('div', 'menu ' + (cls || '')); m.__btn = btn;
  items.forEach((it) => {
    if (it === '-') { m.appendChild(el('hr')); return; }
    if (it.head) { m.appendChild(el('div', 'mh2', esc(it.head))); return; }
    if (it.text) { m.appendChild(el('div', 'mtext', it.text)); return; }
    const b = el('button', it.on ? 'chk' : '', (it.on != null ? '<i>' + (it.on ? '✓' : '') + '</i>' : '') + esc(it.label)); b.type = 'button'; b.addEventListener('click', () => { closeMenu(); it.run(); }); m.appendChild(b);
  });
  app.appendChild(m); const r = btn.getBoundingClientRect(); m.style.top = r.bottom + 8 + 'px'; m.style.left = Math.max(8, Math.min(r.left, innerWidth - 270)) + 'px'; openMenu = m;
}
$('filebtn').addEventListener('click', () => showMenu($('filebtn'), [
  { label: 'New project', run: newProject }, { label: 'Open project...', run: () => $('file').click() }, { label: 'Save project (download file)', run: saveFile }, { label: 'Run the code (F5)', run: () => { setMode('code'); runCode(); } }, { label: 'Download as a web page (HTML)', run: () => exportHtml(false) }, { label: 'Download as a web page with Suave inside (bigger)', run: () => exportHtml(true) }, '-', { head: 'Samples' }
].concat(Object.keys(SAMPLES).map((k) => ({ label: k, run: () => { load(SAMPLES[k]()); store(); } })))));
$('viewbtn').addEventListener('click', () => showMenu($('viewbtn'), [
  { head: 'Layout (' + (mode === 'design' ? 'Design' : mode === 'code' ? 'Code' : 'Logic') + ')' },
  { label: 'Toolbox', on: LAYOUT[mode].to, run: () => togglePanel('to') }, { label: 'Explorer and Properties', on: LAYOUT[mode].ro, run: () => togglePanel('ro') },
  { label: 'Restore the default layout', run: () => { LAYOUT[mode] = clone(LAYOUT_DEFAULT[mode]); applyLayout(); saveLayout(); } }, '-',
  { head: 'Canvas' }, { label: 'Snap to guides', on: snapOn, run: () => { snapOn = !snapOn; applyZoom(); } }, { label: 'Fit canvas to window', run: () => { view.fit = true; if (mode === 'design') applyZoom(); } }, '-',
  { head: 'Look' }, { label: 'Poolside (light, like Vida)', on: app.dataset.theme !== 'dark', run: () => setTheme('pool') }, { label: 'Twilight (dark)', on: app.dataset.theme === 'dark', run: () => setTheme('dark') }
]));
$('helpbtn').addEventListener('click', () => showMenu($('helpbtn'), [
  { head: 'Design' }, { text: 'Click an object to select it. Drag it to move it, drag the squares to resize it. Arrow keys nudge it, Delete removes it.' },
  { text: 'Space + drag (or middle mouse) pans. Ctrl + scroll zooms.' }, { text: 'Position and Size are <b>Scale %</b> (a share of the parent) plus <b>Offset px</b>.' }, '-',
  { head: 'Logic' }, { text: 'Pick a category on the left, drag blocks into the middle. Click a stack to run it in the Preview.' }, '-',
  { head: 'Code (Ripple, a Python-like language)' }, { text: 'Every component is an object named like in the Explorer: <b>Title.text = "Hi"</b>. Name a function <b>Button_clicked</b> and it runs when that button is pressed. <b>F5</b> runs, click a line number for a breakpoint, <b>F10</b> / <b>F11</b> step. The box under the editor is an immediate window.' }, '-',
  { head: 'Test' }, { text: 'Test shows your app on the same 1280 × 720 stage as the Design view (fitted to your window), so what you see in Design is what you get. Esc closes it.' }
], 'wide'));

// ---------- files ----------
function dl(blob, name) { const a = el('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); }
function newProject() { if (confirm('Start a new app? The one you have now stays saved only if you save it to a file.')) { blank(); hist = []; histI = -1; snap(); store(); $('pname').value = proj.name; renderAll(); } }
function saveFile() { dl(new Blob([JSON.stringify(proj, null, 1)], { type: 'application/json' }), (proj.name || 'app').replace(/[^\w -]+/g, '') + '.omiapp.json'); }
$('new').addEventListener('click', newProject); $('save').addEventListener('click', saveFile); $('open').addEventListener('click', () => $('file').click());
$('file').addEventListener('change', (e) => { const f = e.target.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { try { const o = JSON.parse(r.result); if (!o.nodes || !o.nodes.length) throw 0; load(o); store(); } catch (x) { say('That file is not an app from the builder.'); } }; r.readAsText(f); e.target.value = ''; });
async function exportHtml(inlineSuave) {
  const usesSuave = proj.nodes.some((n) => n.type === 'suave') || JSON.stringify(proj.nodes.map((n) => n.script || [])).indexOf('"t":"suave') >= 0;
  let sv = '';
  const KITT = ['document', 'ribbon', 'tabs', 'menu', 'outline', 'dialog'], KITB = /"t":"(cmd|docdo|isoncmd|whenshort|toast|askq|answer|yesno|saveval|loadval|forgetval|pickfile|filepart|savefile|copytx|openweb|themeset)"/, usesKit = proj.nodes.some((n) => KITT.includes(n.type)) || KITB.test(JSON.stringify(proj.nodes.map((n) => n.script || []))) || units().some((u) => /app\.(toast|ask|confirm|command|copy|theme|open_file|save_file|shortcut)/.test(u.code));
  if (usesSuave) {
    if (inlineSuave) { try { const r = await fetch(window.OMI_SUAVE_URL || 'suave.js'); if (!r.ok) throw 0; sv = '<script>' + (await r.text()).replace(/<\/script/gi, '<\\/script') + '<\/script>'; } catch (e) { say('Could not get Suave to put inside the file. Check your connection and try again.'); return; } }
    else sv = '<script>window.OMI_SUAVE_URL="https://radii-office.com/omicron/apps/suave.js";<\/script>';
  }
  // the app's own styles: every rule about .rt-* parts (text box styles, frame styles, input styles that start with :is(...), HTML elements), but nothing about the editor itself
  const ours = (r) => { const t = r.cssText; if (/^::highlight\(omi/.test(t) || /^:where\(\.rt-kf/.test(t)) return usesKit; if (r.cssRules && !r.selectorText) return /\.rt-/.test(t) && !/#screen|#mscreen|\.sp-pv|\.omi|#mstage/.test(t) && !(r.cssRules.length && Array.from(r.cssRules).some((x) => x.selectorText && !/\.rt-/.test(x.selectorText))); return /\.rt-/.test(r.selectorText || '') && !/#screen|#mscreen|\.sp-pv|\.omi|#mstage/.test(r.selectorText); };
  const css = Array.from(document.styleSheets).map((sh) => { try { return Array.from(sh.cssRules).filter(ours).map((r) => r.cssText).join('\n'); } catch (e) { return ''; } }).join('\n');
  // the same ground rules the editor's preview stands on, so every box, font and input measures exactly the same in the downloaded page
  const base = '*,*::before,*::after{box-sizing:border-box}:where(#app,#app *:not(.rt-kf,.rt-kf *)){font-family:"DM Sans",system-ui,sans-serif}:where(#app) :is(button,input,select,textarea){font:inherit;color:inherit}:where(#app) button{cursor:pointer}[hidden]{display:none!important}';
  const kd = proj.nodes.some((n) => (n.type === 'canvas' && n.props.mode === 'text') || n.type === 'document' || (n.type === 'label' && n.props.kd)) ? '<script>window.__KeydownNoAuto=true;window.KD_ENGINE_URL="https://radii-office.com/Keydown.js?v=20270101k";<\/script><script src="https://radii-office.com/docs/kd-dark.js?v=20261402c"><\/script>' : '';
  // Vadivam icons: an exported app carries only the icons it mentions (any word in the project that is an icon name), so it needs nothing from the internet
  let vi = ''; { const set = window.PHV_ALL || {}, words = new Set(((JSON.stringify(proj.nodes).replace(/\\n/g, ' ') + ' x check play plus file folder lock pencil copy trash clock save download arrow-left house printer info star link quote message-square search table ').toLowerCase().match(/[a-z][a-z0-9-]*/g) || [])), used = {}; let any = false; Object.keys(set).forEach((k) => { if (words.has(k)) { used[k] = set[k]; any = true; } }); if (any && proj.nodes.some((n) => n.type === 'vicon' || KITT.includes(n.type) || (n.type === 'button' && n.props.icon) || JSON.stringify(n.script || []).indexOf('icon') >= 0)) vi = '<script>window.PHV_ALL=' + JSON.stringify(used).replace(/</g, '\\u003c') + ';<\/script>'; }
  const needRp = !!RPL && (units().some((u) => hasCodeText(u.code)) || JSON.stringify(proj.nodes.map((n) => n.script || [])).indexOf('"t":"py') >= 0);
  const html = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(proj.name) + '</title><link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet"><style>' + base + 'html,body{margin:0;height:100%;font:500 16px "DM Sans",system-ui,sans-serif;color:#14161f}#app{height:100%;overflow:auto;position:relative}' + css + '</style></head><body><div id="app"></div>' + kd + vi + sv + '<script>window.__KeydownNoAuto=true;const PROJECT = ' + JSON.stringify(runCopy()).replace(/</g, '\\u003c') + ';\n' + (needRp ? window.OmiRipple.toString() + '\n' : '') + (usesKit ? window.OmiKit.toString() + '\n' : '') + window.OmiRT.toString() + '\nconst root = document.getElementById("app"); RT(PROJECT, root, {}); const s = root.querySelector(".rt-box"); if (s) { s.style.background = PROJECT.nodes[0].props.bg || "#fff"; }<\/script></body></html>';
  dl(new Blob([html], { type: 'text/html' }), (proj.name || 'app').replace(/[^\w -]+/g, '') + '.html');
}

// ---------- samples: little apps that show the nodes talking to each other (the old ones flow like before; the last one uses Scale + Offset and modifiers) ----------
const SZ = (xo, yo, w, h) => ({ pos: { xs: 0, xo: xo, ys: 0, yo: yo }, dim: { xs: 0, xo: w, ys: 0, yo: h }, anchor: { x: 0, y: 0 } });
const S = (id, type, name, parent, props, script) => ({ id: id, type: type, name: name, parent: parent, props: Object.assign(clone(TYPES[type].props), props || {}), script: script || [] });
const hat = (t, o) => Object.assign({ t: t }, o);
const SAMPLES = {
  'Counter': () => ({ name: 'Counter', vars: {}, watch: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'label', 'Count', 'n1', { text: '0', size: 72 }), S('n3', 'box', 'Row', 'n1', { dir: 'row', gap: 12 }),
    S('n4', 'button', 'Plus', 'n3', { text: '+1' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'change', node: 'n2', prop: 'text', v: { lit: 1 } }] }]),
    S('n5', 'button', 'Reset', 'n3', { text: 'Reset', bg: '#7b859d' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n2', prop: 'text', v: { lit: 0 } }] }])] }),
  'Greeter': () => ({ name: 'Greeter', vars: {}, watch: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'picture', 'Wave', 'n1', { emoji: '👋' }), S('n3', 'input', 'Name', 'n1', { placeholder: 'Your name' }), S('n4', 'button', 'Go', 'n1', { text: 'Say hello' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n5', prop: 'text', v: { t: 'join', a: { lit: '**Hello,** ' }, b: { t: 'get', node: 'n3', prop: 'value' } } }, { t: 'emit', name: 'greeted', v: { lit: '' } }] }]), S('n5', 'label', 'Greeting', 'n1', { text: '', kd: true }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'greeted' }), { t: 'beep', v: { lit: 660 } }] }])] }),
  // a web page made of real HTML elements, with a Suave script that fills it in
  'HTML page + Suave': () => ({ name: 'HTML page', vars: { visits: 0 }, watch: {}, nodes: [
    S('n1', 'screen', 'Screen', null, { free: true, bg: '#ffffff' }),
    S('n2', 'heading', 'Title', 'n1', Object.assign({ text: 'My web page', level: '1', color: '#0c4a6e' }, SZ(40, 24, 640, 60))),
    S('n3', 'paragraph', 'Intro', 'n1', Object.assign({ text: 'This page is made of real HTML elements: a heading, a paragraph, a list, a table and a dropdown.', size: 18 }, SZ(40, 96, 640, 60))),
    S('n4', 'list', 'Things', 'n1', Object.assign({ items: 'Nodes\nBlocks\nHTML\nSuave', ordered: true, size: 18 }, SZ(40, 170, 240, 130))),
    S('n5', 'table', 'Scores', 'n1', Object.assign({ data: 'Name,Score\nAda,10\nGrace,12\nLinus,9', size: 16 }, SZ(320, 170, 360, 130))),
    S('n6', 'select', 'Color', 'n1', Object.assign({ options: 'Red\nGreen\nBlue', value: 'Green' }, SZ(40, 320, 220, 40))),
    S('n7', 'paragraph', 'Pick', 'n1', Object.assign({ text: 'Pick a color above.', size: 18, color: '#0b6bcb' }, SZ(320, 322, 360, 36)), [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'n6', event: 'changed' }, { t: 'set', node: 'this', prop: 'text', v: { t: 'join', a: { lit: 'You picked ' }, b: { t: 'sig' } } }] }]),
    S('n8', 'suave', 'Brain', 'n1', { code: '// Suave runs when the page starts and can change any node by its name.\nnode_set("Title", "text", "Hello from Suave!")\nnode_set("Intro", "text", "There are {4 * 5} reasons to love {\"web pages\".upper()}.")' })
  ] }),
  // Suave functions called from blocks
  'Suave calculator': () => ({ name: 'Suave calculator', vars: { answer: '' }, watch: { answer: true }, nodes: [
    S('n1', 'screen', 'Screen', null, { justify: 'center', bg: '#f1f5f9', gap: 14 }),
    S('n2', 'heading', 'Title', 'n1', { text: 'Suave calculator', level: '2', color: '#0f172a', align: 'center' }),
    S('n3', 'input', 'Number', 'n1', { value: '12', placeholder: 'A number' }),
    S('n4', 'button', 'Square', 'n1', { text: 'Square it', bg: '#14b8a6' }, [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'this', event: 'clicked' }, { t: 'set', node: 'n5', prop: 'text', v: { t: 'suavecall', fn: 'square', a: { t: 'get', node: 'n3', prop: 'value' } } }] }]),
    S('n5', 'label', 'Result', 'n1', { text: '...', color: '#0f172a', size: 34 }),
    S('n6', 'suave', 'Maths', 'n1', { code: 'fn square(n) { n * n }' })
  ] }),
  // ----- samples written in Ripple, the Python-like language (open the Code workspace to read them) -----
  'Python: Todo list': () => ({ name: 'Todo list', vars: {}, watch: {}, code: [{ id: 'u1', name: 'main', code: '# A todo list in Ripple, a Python-like language.\n# Tick a task to finish it. Your list is saved for next time (storage).\n\ntasks = storage.get("tasks", ["Try Omicron Apps", "Write some code"])\n\ndef show():\n    for old in Tasks.children:\n        old.remove()\n    for i, text in enumerate(tasks):\n        box = Tasks.add("checkbox", text=text)\n        box.on("toggled", finisher(i))\n    Info.text = f"{len(tasks)} task(s) left"\n\ndef finisher(i):\n    def done(checked):\n        if checked:\n            tasks.pop(i)\n            storage.set("tasks", tasks)\n            show()\n    return done\n\ndef add_task():\n    text = Task.value.strip()\n    if text:\n        tasks.append(text)\n        storage.set("tasks", tasks)\n        Task.clear()\n        show()\n\ndef Add_clicked():\n    add_task()\n\ndef Task_submitted(value):\n    add_task()\n\nshow()\n' }], nodes: [
    S('n1', 'screen', 'Screen', null, { bg: '#f8fafc', gap: 12, justify: 'start', padding: 28 }), S('n2', 'label', 'Title', 'n1', { text: 'My tasks', size: 34, color: '#0f172a' }),
    S('n3', 'box', 'Entry', 'n1', { dir: 'row', gap: 8 }), S('n4', 'input', 'Task', 'n3', { placeholder: 'What needs doing?' }), S('n5', 'button', 'Add', 'n3', { text: 'Add', bg: '#14b8a6' }),
    S('n6', 'box', 'Tasks', 'n1', { dir: 'column', gap: 6, padding: 14, bg: '#ffffff', radius: 14, align: 'start' }), S('n7', 'label', 'Info', 'n1', { text: '', size: 15, color: '#64748b', bold: false })] }),
  'Python: Notes': () => { const g = (xs, xo, ys, yo, w, h, wxs, hys) => ({ pos: { xs: xs, xo: xo, ys: ys, yo: yo }, dim: { xs: wxs || 0, xo: w, ys: hys || 0, yo: h }, anchor: { x: 0, y: 0 } });
    return { name: 'Notes', vars: {}, watch: {}, code: [{ id: 'u1', name: 'main', code: "# Notes: a sidebar with your notes and a Keydown editor. Notes are saved on this device (storage).\n\nnotes = storage.get(\"notes\", [{\"title\": \"Welcome\", \"body\": \"# Hello!\\n\\nWrite **Keydown** here. Press New note to add more.\"}])\ncurrent = 0\n\ndef save():\n    storage.set(\"notes\", notes)\n\ndef opener(i):\n    def go():\n        pick(i)\n    return go\n\ndef show_list():\n    for old in List.children:\n        old.remove()\n    for i, note in enumerate(notes):\n        b = List.add(\"button\", text=note[\"title\"] or \"Untitled\", bstyle=(\"gel\" if i == current else \"soft\"), accent=\"#19c3e6\", size=15)\n        b.on(\"clicked\", opener(i))\n\ndef pick(i):\n    global current\n    current = i\n    Title.value = notes[i][\"title\"]\n    Body.text = notes[i][\"body\"]\n    show_list()\n\ndef New_clicked():\n    notes.insert(0, {\"title\": \"New note\", \"body\": \"\"})\n    save()\n    pick(0)\n\ndef Delete_clicked():\n    global current\n    notes.pop(current)\n    if not notes:\n        notes.append({\"title\": \"New note\", \"body\": \"\"})\n    save()\n    pick(0)\n\ndef Title_changed(value=None):\n    notes[current][\"title\"] = Title.value\n    save()\n    show_list()\n\ndef Body_changed(value=None):\n    notes[current][\"body\"] = Body.text\n    save()\n\npick(0)\n" }], nodes: [
    S('n1', 'screen', 'Screen', null, { free: true, bg: '#0f1117' }),
    S('n2', 'box', 'Sidebar', 'n1', Object.assign({ dir: 'column', gap: 8, padding: 12, align: 'stretch', bg: '#171a23', radius: 0 }, g(0, 0, 0, 0, 280, 0, 0, 1))),
    S('n3', 'label', 'Heading', 'n2', { text: 'Notes', size: 22, color: '#ffffff', align: 'left' }),
    S('n4', 'button', 'New', 'n2', { text: 'New note', bstyle: 'gel', accent: '#ff9b3d' }),
    S('n5', 'box', 'List', 'n2', { dir: 'column', gap: 6, padding: 0, align: 'stretch', bg: '' }),
    S('n6', 'input', 'Title', 'n1', Object.assign({ placeholder: 'Title' }, g(0, 300, 0, 16, -330, 48, 1, 0))),
    S('n7', 'button', 'Delete', 'n1', Object.assign({ text: 'Delete', bstyle: 'soft', accent: '#ff9b3d' }, g(1, -110, 0, 16, 90, 48))),
    S('n8', 'canvas', 'Body', 'n1', Object.assign({ mode: 'text', editable: true, text: '', tbg: '#171a23', radius: 14 }, g(0, 300, 0, 76, -330, -96, 1, 1)))
  ] }; },
  'Python: Calculator': () => ({ name: 'Calculator', vars: {}, watch: {}, code: [{ id: 'u1', name: 'main', code: '# A calculator. The buttons are made by a loop, and eval() does the maths.\n# You can also use the keyboard (on_key).\n\nexpr = ""\n\ndef press(key):\n    global expr\n    if key == "C":\n        expr = ""\n    elif key == "=":\n        try:\n            expr = str(eval(expr))\n        except Exception:\n            expr = "Error"\n    else:\n        if expr == "Error":\n            expr = ""\n        expr += key\n    Display.text = expr or "0"\n\nfor key in ["7", "8", "9", "/", "4", "5", "6", "*", "1", "2", "3", "-", "0", ".", "=", "+"]:\n    color = "#f59e0b" if key in "/*-+=" else "#334155"\n    b = Keys.add("button", text=key, size=26, bg=color, radius=14)\n    b.on("clicked", lambda key=key: press(key))\n\nclear = Keys.add("button", text="C", size=26, bg="#ef4444", radius=14)\nclear.on("clicked", lambda: press("C"))\n\ndef on_key(key):\n    if key in "0123456789.+-*/":\n        press(key)\n    elif key == "Enter":\n        press("=")\n    elif key == "Escape":\n        press("C")\n' }], nodes: [
    S('n1', 'screen', 'Screen', null, { bg: '#0f172a', gap: 14, justify: 'center', align: 'stretch', padding: 28 }), S('n2', 'label', 'Display', 'n1', { text: '0', size: 46, color: '#ffffff', align: 'right' }),
    S('n3', 'box', 'Keys', 'n1', { gap: 8, align: 'stretch' }), S('n4', 'mgrid', 'Grid', 'n3', { columns: 4, gap: 8, align: 'stretch' })] }),
  'Python: Stopwatch': () => ({ name: 'Stopwatch', vars: {}, watch: {}, code: [{ id: 'u1', name: 'main', code: '# A stopwatch. every(0.1, tick) calls tick ten times a second.\n\nelapsed = 0.0\nrunning = False\n\ndef show():\n    minutes = int(elapsed // 60)\n    seconds = elapsed % 60\n    Time.text = f"{minutes:02d}:{seconds:04.1f}"\n\ndef tick():\n    global elapsed\n    if running:\n        elapsed += 0.1\n        show()\n\ndef Start_clicked():\n    global running\n    running = True\n\ndef Stop_clicked():\n    global running\n    running = False\n\ndef Reset_clicked():\n    global elapsed, running\n    elapsed = 0.0\n    running = False\n    show()\n\nevery(0.1, tick)\nshow()\n' }], nodes: [
    S('n1', 'screen', 'Screen', null, { bg: '#14161f', gap: 18, justify: 'center' }), S('n2', 'label', 'Time', 'n1', { text: '00:00.0', size: 76, color: '#ffffff' }),
    S('n3', 'box', 'Row', 'n1', { dir: 'row', gap: 12 }), S('n4', 'button', 'Start', 'n3', { text: 'Start', bg: '#10b981' }), S('n5', 'button', 'Stop', 'n3', { text: 'Stop', bg: '#ef4444' }), S('n6', 'button', 'Reset', 'n3', { text: 'Reset', bg: '#64748b' })] }),
  'Python: Guess the number': () => ({ name: 'Guess the number', vars: {}, watch: {}, code: [{ id: 'u1', name: 'main', code: '# A guessing game: a class, random numbers, and try / except.\nimport random\n\nclass Game:\n    def __init__(self):\n        self.reset()\n\n    def reset(self):\n        self.secret = random.randint(1, 100)\n        self.tries = 0\n\n    def guess(self, n):\n        self.tries += 1\n        if n < self.secret:\n            return "Too low!"\n        if n > self.secret:\n            return "Too high!"\n        return f"Yes! It was {self.secret}. You needed {self.tries} tries."\n\ngame = Game()\nHint.text = "I am thinking of a number from 1 to 100"\n\ndef Go_clicked():\n    try:\n        n = int(Guess.value)\n    except ValueError:\n        Hint.text = "Please type a whole number"\n        return\n    Hint.text = game.guess(n)\n    Tries.text = f"Tries: {game.tries}"\n    if n == game.secret:\n        game.reset()\n    Guess.clear()\n' }], nodes: [
    S('n1', 'screen', 'Screen', null, { bg: '#eef2ff', gap: 14, justify: 'center' }), S('n2', 'label', 'Hint', 'n1', { text: '', size: 24, color: '#312e81' }), S('n3', 'input', 'Guess', 'n1', { placeholder: 'Your guess' }),
    S('n4', 'button', 'Go', 'n1', { text: 'Guess!', bg: '#6366f1' }), S('n5', 'label', 'Tries', 'n1', { text: 'Tries: 0', size: 16, color: '#64748b', bold: false })] }),
  'Traffic light': () => ({ name: 'Traffic light', vars: { step: 0 }, watch: { step: true }, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center', bg: '#14161f' }), S('n2', 'label', 'Light', 'n1', { text: 'STOP', size: 54, color: '#ef4444' }), S('n3', 'timer', 'Clock', 'n1', { interval: 1500, running: true }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'tick' }), { t: 'chgvar', name: 'step', v: { lit: 1 } }, { t: 'if', cond: { t: 'cmp', op: '>', a: { t: 'var', name: 'step' }, b: { lit: 2 } }, body: [{ t: 'setvar', name: 'step', v: { lit: 0 } }], els: [] }, { t: 'emit', name: 'light', v: { t: 'var', name: 'step' } }] }]),
    S('n4', 'label', 'Message', 'n1', { text: '', color: '#cbd5e1', size: 18 }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'light' }), { t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 0 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'STOP' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#ef4444' } }], els: [{ t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 1 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'READY' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#f59e0b' } }], els: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'GO' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#10b981' } }] }] }, { t: 'set', node: 'this', prop: 'text', v: { t: 'join', a: { lit: 'step ' }, b: { t: 'sig' } } }] }])] }),
  'Free layout': () => {
    const g = (xs, xo, ys, yo, w, h, ax, ay) => ({ pos: { xs: xs, xo: xo, ys: ys, yo: yo }, dim: { xs: 0, xo: w, ys: 0, yo: h }, anchor: { x: ax == null ? 0.5 : ax, y: ay == null ? 0.5 : ay } });
    return { name: 'Free layout', vars: {}, watch: {}, nodes: [
      S('n1', 'screen', 'Screen', null, { free: true, bg: '#1b2140' }),
      S('n2', 'label', 'Title', 'n1', Object.assign({ text: 'Scale + Offset', size: 44, color: '#ffffff' }, g(0.5, 0, 0, 70, 560, 70))),
      S('n3', 'box', 'Card', 'n1', Object.assign({ free: true, bg: '#2f3b63', radius: 16 }, g(0.5, 0, 0.55, 0, 520, 300))),
      S('n4', 'label', 'Note', 'n3', Object.assign({ text: 'Centered with 50% + 0px', size: 22, color: '#dfe3f0' }, g(0.5, 0, 0, 56, 440, 40))),
      S('n5', 'button', 'Left', 'n3', Object.assign({ text: 'Left' }, g(0, 90, 1, -60, 140, 52))),
      S('n6', 'button', 'Right', 'n3', Object.assign({ text: 'Right', bg: '#7b859d' }, g(1, -90, 1, -60, 140, 52))),
      S('n7', 'maspect', 'AspectRatio', 'n3', { ratio: 1.73 })
    ] };
  }
};


/* ---- 31-writeout.js ---- */
/* Omicron editor: the "Writeout" sample. Writeout, rebuilt out of Omicron pieces only: a Ribbon, a Document, an Outline, a switch, a status line, a right-click menu and blocks. Change anything you like. */
const WRITEOUT_RIBBON = `# Write
## Clipboard
- clipboard | Paste | paste
- scissors | Cut | cut
- copy | Copy | copy
/
- eraser | Exit Formatting | exit
- undo | Undo | undo
- redo | Redo | redo
## Font
? Font | font | JetBrains Mono, Roboto, Space Grotesk, Comic Neue, DM Sans, Inter, Lora, Merriweather, Playfair Display, Open Sans, Lato, Montserrat, Source Serif 4, EB Garamond, IBM Plex Sans, IBM Plex Mono | 132
n Font size | size
? Weight | weight | Light=300, Normal=400, Medium=500, Semi Bold=600, Bold=700, Extra Bold=800, Black=900 | 92
/
. bold | Bold | bold | Bold
. italic | Italic | italic | Italic
. underline | Underline | underline | Underline
  Red | wrap:[R]__...__
  Orange | wrap:[O]__...__
  Green | wrap:[G]__...__
  Blue | wrap:[B]__...__
  Purple | wrap:[PR]__...__
  ---
  Wavy | wavy
. strikethrough | Strikethrough | strike | Strikethrough
. code | Code | code | Inline code
. superscript | Superscript | sup | Superscript
. subscript | Subscript | sub | Subscript
. sparkles | Text effects | | Text effects
  Small caps | sc
  Emphasis dots | dots
  Dim | dim
  Capitals | upper
  Wide | spaced
  Glow | glow
  Shadow | shadow
  Outline | outline
  Rainbow | rainbow
  Redact | redact
  Boxed | boxed
  Overline | overline
  Keyboard key | kbd
  Blink | blink
  Flip | flip
. message-square | Tooltip underline | tooltip | Underline with a note
~ baseline | Font color | color
. highlighter | Highlight | highlight:Y | Highlight
  Yellow | highlight:Y
  Orange | highlight:O
  Red | highlight:R
  Pink | highlight:PK
  Green | highlight:G
  Cyan | highlight:C
  Blue | highlight:B
. bubbles | Gel chips | bubble:C | Gel chips
  Red | bubble:R
  Orange | bubble:O
  Yellow | bubble:Y
  Green | bubble:G
  Cyan | bubble:C
  Blue | bubble:B
  Purple | bubble:PR
  Pink | bubble:PK
  ---
  Gel orb, red | wrap:=R=...=R=
  Gel orb, orange | wrap:=O=...=O=
  Gel orb, green | wrap:=G=...=G=
  Gel orb, cyan | wrap:=C=...=C=
  Gel orb, blue | wrap:=B=...=B=
. tag | Chips | | Chips
  Pill | chip:cyan pill
  Tag | chip:red tag
  Ticket | chip:orange ticket
  Arrow | chip:blue arrow
  Stamp | chip:red stamp
  Sticker | chip:yellow sticker
. type | Change case | | Change case
  UPPERCASE | case:upper
  lowercase | case:lower
  Title Case | case:title
  Sentence case | case:sentence
## Paragraph
. list | Bullets | style:bullets | Bullets
. list-checks | Checklist | style:todo | Checklist
. hash | Numbers | style:numbers | Numbering
. arrow-left | Outdent | outdent | Decrease indent
. arrow-right | Indent | indent | Increase indent
/
. align-left | Left | align:left | Align left
. align-center | Center | align:center | Center
. align-right | Right | align:right | Align right
. align-justify | Justify | align:justify | Justify
. quote | Quote | style:quote | Quote
. arrow-down | Sort | sort:az | Sort A to Z
  Sort A to Z | sort:az
  Sort Z to A | sort:za
## Styles
! normal | Normal | style:p
! h1 | Heading 1 | style:h1
! h2 | Heading 2 | style:h2
! h3 | Heading 3 | style:h3
! sparkle | Keydown\\nStyles | styles
! search | Recall\\nKeydown | recall
! layers | More | |
  Heading 4 | style:h4
  Heading 5 | style:h5
  Heading 6 | style:h6
  Mega header | style:mega
  Subtext | style:subtext
  Callout | style:callout
  Pull quote | style:pull
## Editing
- search | Find | find
- replace | Replace | replace
/
- pointer | Select all | selectall
- eraser | Clear formatting | clear
## More
! bookmark | Margin\\nMarks | |
  Cyan bar | bar:cyan
  Red bar | bar:red
  Orange dashed bar | bar:orange dashed
  Gel bar | bar:blue gel
  No bar | bar:none
  ---
  Words in the margin | marginmark
# Insert
## Pages
! file | New\\nPage | newpage
- minus | Divider | |
  Plain | divider
  Wavy | divider:wavy
  Gel | divider:gel
  Notched | divider:notched
  Poolside | divider:poolside
/
- square | Blank space | |
  Box | blank
  Lines | blank:lines
  Grid | blank:grid
  Dots | blank:dots
## Tables
! table | Table | table
  2 x 2 | table:2x2
  3 x 3 | table:3x3
  4 x 4 | table:4x4
  5 x 3 | table:5x3
  ---
  Choose a size... | table
## Illustrations
! image | Picture | picture
  From this computer | picture
  From the web | webpicture
! paintbrush | Ink\\nDrawing | draw
- layers | Image on top | overlay
- paperclip | File | attach
/
- box | 3D scene | scene
## Links
- link | Link | link
- bookmark | Bookmark | bookmark
  Add a bookmark | bookmark
  All bookmarks | bookmarks
/
- route | Cross-reference | crossref
## Header & Footer
! frame | Header &\\nFooter | header
## Text
- type | Drop cap | dropcap
- calendar | Date | date
/
- scroll-text | Lorem ipsum | lorem
- notebook | Quick parts | quickparts
- clock | Timestamp | timestamp
## Symbols
! omega | Symbols | symbols
! sparkle | Custom\\nEmoji | emoji
! sigma | Equation | equation
  On its own line | equation
  Inside the text | equation:inline
  ---
  Fraction | equation:\\frac{a}{b}
  Square root | equation:\\sqrt{x}
  Sum | equation:\\sum_{i=1}^{n} i
  Integral | equation:\\int_0^1 x\\,dx
## Keydown
! blocks | Cards &\\nBlocks | |
  Progress bar | progress
  Countdown | countdown
  Star rating | rating
  Steps | steps
  Stat tiles | stats
  Foldout | fold
  Timeline | timeline
  ---
  Chart | chart
  Poll | poll
  Quiz question | quiz
  Timer | timer
  Map | map
  ---
  Document
    Cover page | cover
    Box | box
    Note box | note
    Warning box | warning
    Columns | columns
    Tabs | tabs
    FAQ | faq
    Cards | cards
    Pull quote | pullquote
    Theorem | theorem
    Abstract | abstract
    Checklist | checklist
    Pros and cons | proscons
    Agenda | agenda
    Glossary | glossary
    Footnotes list | footnotes
    Signature lines | signatures
    Contact card | contact
    Stamp | stamp
! code | Code\\nBlock | codeblock
! badge | Badge | badge
! notebook | Templates | templates
# Page
## Page Setup
! frame | Margins | |
  Normal (1 in) | margin:96
  Narrow (0.5 in) | margin:48
  Moderate (0.75 in) | margin:72
  Wide (1.5 in) | margin:144
  None | margin:0
  ---
  Custom... | margin:custom
! smartphone | Orientation | |
  Portrait | orient:portrait
  Landscape | orient:landscape
! ruler | Size | |
  Letter | paper:letter
  A4 | paper:a4
  Legal | paper:legal
  A5 | paper:a5
  Tabloid | paper:tabloid
## Pages
! files | Pages\\nView | layout:pages
! printer | Print\\nPreview | printpreview
! eye | Color\\nPreview | |
  Normal | preview:none
  Black and white | preview:gray
  Red-blind | preview:red
  Green-blind | preview:green
  Blue-blind | preview:blue
! hash | Page Number\\nFormat | |
  1, 2, 3 | numfmt:1
  i, ii, iii | numfmt:roman
  I, II, III | numfmt:ROMAN
  a, b, c | numfmt:letters
x Page Numbers | numbers
## Page Background
! moon | Dark\\nDocument | dark
! droplet | Watermark | |
  DRAFT | watermark:DRAFT
  CONFIDENTIAL | watermark:CONFIDENTIAL
  SAMPLE | watermark:SAMPLE
  Your own... | watermark
  None | watermark:none
! square | Page\\nBorder | |
  Thin | border:thin
  Double | border:double
  Dashed | border:dashed
  Accent | border:accent
  None | border:none
## Paragraph
! list | Line\\nSpacing | |
  1.0 | spacing:1
  1.15 | spacing:1.15
  1.5 | spacing:1.5
  1.7 | spacing:1.7
  2.0 | spacing:2
  2.5 | spacing:2.5
- arrow-right | Indent | indent
/
- arrow-left | Outdent | outdent
## Headers
! type | Plain\\nHeaders | plain
# Cite
## Table of Contents
! list | Table of\\nContents | toc
- refresh-cw | Update table | updatetoc
## Footnotes
! hash | Insert\\nFootnote | footnote
## Cross-references
! link | Cross-\\nreference | crossref
- refresh-cw | Update refs | refs
## Captions
! tag | Insert\\nCaption | |
  Figure | caption:Figure
  Table | caption:Table
  Equation | caption:Equation
- list | Table of figures | captions
## Citations
! quote | Insert\\nCitation | cite
! library | Sources | sources
! book | Bibliography | |
  APA | bibliography:apa
  MLA | bibliography:mla
  Chicago | bibliography:chicago
## Mail Merge
! mails | Mail\\nMerge | mailmerge
! paperclip | Merge\\nField | field
# Review
## Proofing
! hash | Word\\nCount | wordcount
! search | Find &\\nReplace | replace
x AutoCorrect | autocorrect
## Comments
! message-square | New\\nComment | comment
- list | All comments | comments
/
x Show comments | showcomments
## Tracking
! pen | Track\\nChanges | track
- check | Accept all | accept
- x | Reject all | reject
/
- arrow-right | Next change | nextchange
! eye | Markup | |
  All markup | markup:all
  Simple (hide deletions) | markup:simple
## Speech
! volume-2 | Read\\nAloud | readaloud
## Keydown
! code | Un-\\nformat | unformat
! check | Re-\\nformat | reformat
## Annotator
! highlighter | Annotator | |
  Yellow pen | highlighter:#Y#...##
  Pink pen | highlighter:#PK#...##
  Green pen | highlighter:#G#...##
  Blue ink | highlighter:#B(...)
  Red ink | highlighter:#R(...)
  ---
  Stop | highlighter
! paintbrush | Ink\\nDrawing | draw
! list | All\\nMarks | marks
## Writing
! glasses | Readability | readability
! goal | Word\\nGoal | goal
x Mark long sentences | longsentences
## History
! save | Save\\nVersion | saveversion
! clock | Version\\nHistory | versions
## Protect
! lock | Protect\\nDocument | protect
# View
## Editing
! pencil | Visual | mode:visual
! code | Source | mode:source
! palette | Code\\nTheme | |
  Carbon | codetheme:carbon
  Monokai | codetheme:monokai
  Poolside | codetheme:poolside
  Light | codetheme:light
## Views
! files | Pages | layout:pages
! globe | Continuous | layout:continuous
! maximize | Pageless | layout:pageless
! focus | Focus | focus
## Show
x Navigation pane | toggle:Side
/
x Status bar | toggle:Status
## Zoom
! search | Zoom | |
  50% | zoom:0.5
  75% | zoom:0.75
  90% | zoom:0.9
  100% | zoom:1
  125% | zoom:1.25
  150% | zoom:1.5
  200% | zoom:2
! square | 100% | zoom:1
! maximize | Page\\nWidth | zoom:width
## Appearance
! palette | Theme | |
  Carbon | theme:carbon
  Twilight | theme:twilight
  Graphite | theme:graphite
  Forest | theme:forest
  Paper | theme:paper
  Poolside | theme:poolside
  Dawn | theme:dawn
! fullscreen | Full\\nScreen | fullscreen
# Utensils
## Highlight
! highlighter | Yellow | highlighter:#Y#...##
! highlighter | Cyan gel | highlighter:#C#...#
! highlighter | Red ink | highlighter:#R(...)
! x | Stop | highlighter
## Mine
! plus | New\\nHighlighter | newpen
! highlighter | My\\nHighlighters | pens
# Help
## Help
! info | Help\\nDeck | helpdeck
! keyboard | Shortcuts | shortcuts
! book | Keydown\\nGuide | web:https://radii-office.com/docs.html#/keydown-start
! search | Every\\ncommand | palette`;
SAMPLES['Writeout (the whole app)'] = () => {
  const g = (xs, xo, ys, yo, ws, w, hs, h) => ({ pos: { xs: xs, xo: xo, ys: ys, yo: yo }, dim: { xs: ws, xo: w, ys: hs, yo: h }, anchor: { x: 0, y: 0 } });
  const st = (x, extra) => Object.assign({ size: 11.5, color: 'var(--kdim)', bold: true, align: 'left', valign: 'middle' }, extra, { text: x }), B = (...blocks) => [{ x: 20, y: 20, blocks: blocks }], rule = (o) => Object.assign({ free: true, bg: 'var(--kline)' }, o);
  return { name: 'Writeout', theme: 'carbon', font: 'Inter', vars: {}, watch: {}, code: [], breaks: [], nodes: [
    S('n1', 'screen', 'Screen', null, { free: true, bg: 'var(--kdeep)' }, [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'n6', event: 'changed' }, { t: 'if', cond: { t: 'cmp', op: '>', a: { t: 'get', node: 'n6', prop: 'goal' }, b: { lit: 0 } }, body: [{ t: 'show', node: 'n13' }], els: [{ t: 'show', node: 'n13', on: false }] }] }]),
    S('n6', 'document', 'Page', 'n1', Object.assign({ title: 'Main', size: 16.32 }, g(0, 236, 0, 40, 1, -236, 1, -66))),
    S('n2', 'box', 'Side', 'n1', Object.assign({ free: true, bg: 'var(--kbg)' }, g(0, 0, 0, 40, 0, 236, 1, -66)), [{ x: 20, y: 20, blocks: [{ t: 'when', node: 'n4', event: 'command' }, { t: 'if', cond: { t: 'isvis', node: 'n2' }, body: [{ t: 'set', node: 'n6', prop: 'position', v: { lit: 236 }, v2: { lit: 40 } }, { t: 'set', node: 'n6', prop: 'size', v: { t: 'ofs', a: { lit: 100 }, b: { lit: -236 } }, v2: { t: 'ofs', a: { lit: 100 }, b: { lit: -66 } } }], els: [{ t: 'set', node: 'n6', prop: 'position', v: { lit: 0 }, v2: { lit: 40 } }, { t: 'set', node: 'n6', prop: 'size', v: { t: 'ofs', a: { lit: 100 }, b: { lit: 0 } }, v2: { t: 'ofs', a: { lit: 100 }, b: { lit: -66 } } }] }] }]),
    S('n3', 'label', 'Navigation', 'n2', Object.assign(st('Navigation', { size: 13, color: 'var(--kfg)' }), g(0, 26, 0, 20, 1, -50, 0, 30))),
    S('n5', 'outline', 'Outline', 'n2', Object.assign({ target: 'Page' }, g(0, 22, 0, 54, 1, -44, 1, -60))),
    S('n14', 'box', 'SideLine', 'n2', rule(g(1, -1, 0, 0, 0, 1, 1, 0))),
    S('n7', 'box', 'Status', 'n1', Object.assign({ free: false, dir: 'row', gap: 12, padding: 0, align: 'center', justify: 'start', bg: 'var(--kfoot)' }, g(0, 0, 1, -26, 1, 0, 0, 26))),
    S('n17', 'box', 'StatusPad', 'n7', { bg: 'transparent', padding: 0, dim: { xs: 0, xo: 0, ys: 0, yo: 1 } }),
    S('n8', 'label', 'PageNumber', 'n7', Object.assign(st('Page {{Page.current}} of {{Page.pages}}'), { dim: { xs: 0, xo: 96, ys: 1, yo: 0 } })),
    S('n18', 'box', 'Line1', 'n7', { bg: 'var(--kline)', padding: 0, dim: { xs: 0, xo: 1, ys: 0, yo: 13 } }),
    S('n9', 'label', 'Words', 'n7', Object.assign(st('{{Page.words}} words'), { dim: { xs: 0, xo: 74, ys: 1, yo: 0 } })),
    S('n19', 'box', 'Line2', 'n7', { bg: 'var(--kline)', padding: 0, dim: { xs: 0, xo: 1, ys: 0, yo: 13 } }),
    S('n10', 'label', 'Characters', 'n7', Object.assign(st('{{Page.characters}} characters'), { dim: { xs: 0, xo: 108, ys: 1, yo: 0 } })),
    S('n20', 'box', 'Line3', 'n7', { bg: 'var(--kline)', padding: 0, dim: { xs: 0, xo: 1, ys: 0, yo: 13 } }),
    S('n11', 'label', 'Name', 'n7', Object.assign(st('{{Page.title}}'), { dim: { xs: 0, xo: 150, ys: 1, yo: 0 } })),
    S('n15', 'label', 'SavedNote', 'n7', Object.assign(st('{{Page.saved}}'), { dim: { xs: 0, xo: 80, ys: 1, yo: 0 } })),
    S('n13', 'label', 'Goal', 'n7', Object.assign(st('{{Page.goalpct}}% of {{Page.goal}} words', { color: 'var(--kac)' }), { visible: false, dim: { xs: 0, xo: 150, ys: 1, yo: 0 } })),
    S('n21', 'box', 'StatusLine', 'n1', rule(Object.assign(g(0, 0, 1, -26, 1, 0, 0, 1), { bg: '#0e7490' }))),
    S('n12', 'tabs', 'Mode', 'n1', Object.assign({ look: 'switch', items: 'pencil | Visual | visual\ncode | Source | source', value: '{{Page.mode}}', command: 'mode:{value}', target: 'Page' }, g(1, -200, 1, -49, 0, 186, 0, 37))),
    S('n4', 'ribbon', 'Ribbon', 'n1', Object.assign({ items: WRITEOUT_RIBBON, target: 'Page', logo: 'https://radii-office.com/writeout/favicon-96.png', title: '{{Page.title}}', right: 'search | Jump to anything | palette\nellipsis | More | \n  # Theme\n  Carbon | theme:carbon\n  Twilight | theme:twilight\n  Paper | theme:paper\n  Poolside | theme:poolside\n  ---\n  Shortcuts | shortcuts\n  Full screen | fullscreen' }, g(0, 0, 0, 0, 1, 0, 0, 40))),
    S('n16', 'menu', 'RightClick', 'n1', { attach: 'Page', target: 'Page', items: 'scissors | Cut | cut | mod+x\ncopy | Copy | copy | mod+c\nclipboard | Paste | paste | mod+v\n---\nbold | Bold | bold | mod+b\nitalic | Italic | italic | mod+i\nunderline | Underline | underline | mod+u\n---\nsparkle | Keydown styles | styles | mod+j\nmessage-square | Comment | comment | mod+shift+m\nlink | Link | link\n---\ntype | Turn into | |\n  Normal | style:p\n  Heading 1 | style:h1\n  Heading 2 | style:h2\n  Heading 3 | style:h3\n  Quote | style:quote\n  Checklist | style:todo' })
  ] };
};

/* ---- 32-start.js ---- */
/* Omicron editor, last part: the public handle and the start. */
// ---------- start ----------
window.OmiBuilder = { project: () => proj, load: load, blank: blank, SAMPLES: SAMPLES, register: register, registerCategory: registerCategory, setMode: setMode, test: openTest, closeTest: closeTest, select: (id) => select(id), run: startMini, stop: stopMini, layout: () => LAYOUT, code: () => CE, runCode: runCode, stopCode: stopCode, goTo: goTo, unitsOf: units, ripple: () => RPL };
let saved = null; try { saved = JSON.parse(localStorage.getItem('omicron_app_v1') || 'null'); } catch (e) { }
let m0 = 'design'; try { { const mm = localStorage.getItem('omicron_mode'); m0 = mm === 'logic' || mm === 'code' ? mm : 'design'; } } catch (e) { }
if (saved && saved.nodes && saved.nodes.length) load(saved); else load(SAMPLES.Counter());
applyLayout(); if (m0 !== 'design') setMode(m0);

})();
