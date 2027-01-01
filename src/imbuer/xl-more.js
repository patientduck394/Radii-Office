/* Imbuer, extras from the GitHub issues (part 6).
   #13  B(row)  price(row)  debit(first):debit(row)  C(E3)  sheet.price  dr3        references in brackets move, and a column can be called by its name
   #12  =sum F5:F20 where any of A5:A20 = G(row)   =select B2:B9 where first of A2:A9 = D1   =if A1>5 then "yes" else "no"
   #19  column groups: s.dr.groups = [{ name, cols: [column indexes] }], so sum(grades(row)) works
   #21  banding: s.dr.brand = { rows: ''|'alt'|'pick', cols: ''|'alt'|'pick', r: {row: 1}, c: {column: 1}, color }
   #5   pseudo-merge (s.dr.merge), column formulas, unique columns, columns that take their values from another sheet (cols[c].formula / .unique / .src), a + row, grouping, summaries
   #20  Enter: prefs.enterMode 'lines' (Enter breaks the line, Alt+Enter submits) and prefs.enterMove 'right'
   #10  undo per sheet (prefs.sheetUndo) and back / forward between sheets */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, L = (i) => FE.indexToCol(i);
  const VARS = /\b(row|header|footer|first|last)\b/i;
  const FN = new Set(FE.functionList().map((f) => f.name.toLowerCase()));
  const AZ = (k) => /^[A-Za-z]{1,2}$/.test(k) && FE.colToIndex(k.toUpperCase()) < MAX_COLS;   // real columns only, so SUM or LOG is never taken for one
  const word = (t) => String(t == null ? '' : t).trim().replace(/\s+/g, '_').toLowerCase();
  const byName = (n) => book.sheets.find((s) => word(s.name) === word(n));
  const prefixOf = (s) => (/^[A-Za-z_]\w*$/.test(s.name) && !/^[A-Za-z]{1,3}\d+$/.test(s.name) ? s.name : "'" + s.name.replace(/'/g, "''") + "'") + '!';
  const outside = (f, fn) => f.split(/("(?:[^"]|"")*")/).map((p, i) => (i % 2 ? p : fn(p))).join('');   // text in "quotes" stays as it is

  // ---------- which columns a name stands for: a group, a column's own name, or the words in its header ----------
  X.colsFor = (s, key, letters) => {
    if (!s || !s.dr) return letters && AZ(key) ? [FE.colToIndex(key.toUpperCase())] : null;
    const k = word(key), g = (s.dr.groups || []).find((x) => word(x.name) === k); if (g) return g.cols.slice().sort((a, b) => a - b);
    for (const c of Object.keys(s.dr.cols || {})) if (s.dr.cols[c].name && word(s.dr.cols[c].name) === k) return [+c];
    for (let c = 0; c < s.cols; c++) { const t = s.data[L(c) + (s.dr.h || 1)]; if (typeof t === 'string' && t && t[0] !== '=' && word(t) === k) return [c]; }
    if (letters && AZ(key)) return [FE.colToIndex(key.toUpperCase())];
    return null;
  };
  const isCol = (s, key, ex) => (!FN.has(key.toLowerCase()) || VARS.test(ex)) && X.colsFor(s, key, true);

  // ---------- the SQL-like way to write a formula ----------
  const AGG = { sum: ['SUM', 'SUMIFS'], average: ['AVERAGE', 'AVERAGEIFS'], avg: ['AVERAGE', 'AVERAGEIFS'], max: ['MAX', 'MAXIFS'], min: ['MIN', 'MINIFS'], count: ['COUNTA', 'COUNTIFS'] };
  const COND = /^(?:(?:any|first|each)\s+of\s+)?(.+?)\s*(>=|<=|<>|!=|=|>|<)\s*(.+)$/i;
  function sqlWords(f) {
    const m0 = /^=\s*(sum|average|avg|max|min|count|select|if)\b(?!\s*\()/i.exec(f); if (!m0) return f;
    const strs = []; let t = f.slice(1).replace(/"(?:[^"]|"")*"/g, (q) => '\u0001' + (strs.push(q) - 1) + '\u0001').replace(/\s+/g, ' ').trim();
    const back = (x) => '=' + x.replace(/\u0001(\d+)\u0001/g, (m, i) => strs[+i]);
    const kind = m0[1].toLowerCase(); let m;
    if (kind === 'if') {
      const conv = (x) => {
        x = x.trim(); const open = /^\{(.*)\}$/.exec(x); if (open) x = open[1].trim();
        if (!/^if\b(?!\s*\()/i.test(x)) return x;
        // find the "then" and "else" that belong to this if
        const toks = [...x.matchAll(/\b(if|then|else)\b(?!\s*\()/gi)]; let depth = 0, th = null, el = null;
        for (const k of toks) { const w = k[1].toLowerCase(); if (w === 'if') depth++; else if (w === 'then') { if (depth === 1 && !th) th = k; } else if (depth === 1 && th && !el) el = k; else depth--; }
        if (!th) return x;
        const c = x.slice(2, th.index), a = x.slice(th.index + 4, el ? el.index : undefined), b = el ? x.slice(el.index + 4) : '\u0001e\u0001';
        return 'IF(' + c.trim() + ',' + conv(a) + ',' + (el ? conv(b) : '""') + ')';
      };
      const out = conv(t); return out === t ? f : back(out);
    }
    if (kind === 'select') {
      m = /^select (?:from )?(.+?) where (.+?)(?: with (absolute|exact|close|near) match)?$/i.exec(t); if (!m) return f;
      const c = COND.exec(m[2]); if (!c || c[2] !== '=') return f;
      return back('INDEX(' + m[1] + ',MATCH(' + c[3] + ',' + c[1] + ',' + (/close|near/i.test(m[3] || '') ? 1 : 0) + '))');
    }
    m = /^(\w+)(?: (.+?))?(?: where (.+))?$/i.exec(t); if (!m || (!m[2] && !m[3])) return f;
    let what = m[2], where = m[3]; if (what && /^where /i.test(what)) { where = what.slice(6) + (where ? ' where ' + where : ''); what = ''; }
    if (!where) return what ? back(AGG[kind][0] + '(' + what + ')') : f;
    const crit = []; for (const part of where.split(/ and /i)) { const c = COND.exec(part.trim()); if (!c) return f; crit.push(c[1].trim(), c[2] === '=' ? c[3] : '"' + (c[2] === '!=' ? '<>' : c[2]) + '"&(' + c[3] + ')'); }
    return back(AGG[kind][1] + '(' + (kind === 'count' ? '' : what + ',') + crit.join(',') + ')');
  }

  // ---------- names and brackets become ordinary references just before the sheet is worked out (what you typed is what is saved) ----------
  const NAME = /(?<![\w.$!@#'\u0001])(?:([A-Za-z_]\w*)\.)?(?:(dr)\.)?([A-Za-z_]\w*|\d+)(\s*@?\(([^()]*)\))?/gi;
  function cells(cols, one) { const same = cols.every((c, i) => !i || c === cols[i - 1] + 1); return same ? one(cols[0], cols[cols.length - 1]) : cols.map((c) => one(c, c)).join(','); }
  X.translate = (f, row, s, memo) => {
    if (typeof f !== 'string' || f[0] !== '=' || /^=[A-Z]{1,2}=/.test(f)) return f;
    f = sqlWords(f);
    const range = (t) => { if (!memo.has(t)) memo.set(t, X.dr(t)); return memo.get(t); };
    const walk = (p) => p.replace(NAME, (m, sn, dr, key, br, ex, off, all) => {
      const skip = () => (br ? m.slice(0, m.length - ex.length - 1) + walk(ex) + ')' : m);   // not a name of ours: look inside its brackets
      if (/^\d+$/.test(key) && !dr && !(sn && sn.toLowerCase() === 'dr')) return skip();
      if (sn && sn.toLowerCase() === 'dr' && !dr) { dr = 'dr'; sn = ''; }
      const t = sn ? byName(sn) : s; if (!t) return skip();
      let d3; if (!sn && !dr && t.dr && (d3 = /^dr(\d+)$/.exec(key))) { dr = 'dr'; key = d3[1]; }
      const next = all.slice(off + m.length); if (!br && /^\s*[(!.]/.test(next)) return skip();
      if (!dr && /^[A-Za-z]{1,3}\d+$/.test(key)) return skip();
      if (key.toLowerCase() === 'dr') return skip();
      let cols;
      if (/^\d+$/.test(key)) { if (!t.dr) return skip(); const d = range(t), c = d.c0 + +key - 1; cols = c <= d.c1 ? [c] : null; if (!cols) return '#REF!'; } else cols = X.colsFor(t, key, !!(dr || br));
      if (!cols || !cols.length) return skip();
      const pre = t === s ? '' : prefixOf(t);
      if (!br) { if (!t.dr || (!dr && FN.has(key.toLowerCase()) && /^\s*\(/.test(next))) return skip(); const d = range(t), end = Math.max(d.last, d.first); return cells(cols, (a, b) => pre + L(a) + d.first + ':' + L(b) + end); }
      if (!ex.trim() || (!sn && !dr && FN.has(key.toLowerCase()) && !VARS.test(ex))) return skip();
      const d = t.dr ? range(t) : null, V = { row, header: d ? d.h : null, first: d ? d.first : null, footer: d ? d.f || d.last + 1 : null, last: d ? d.last : null }; let lost = false;
      const e = ex.replace(new RegExp(VARS.source, 'gi'), (w) => { const v = V[w.toLowerCase()]; if (v == null) lost = true; return v; }); if (lost) return '#REF!';
      if (/^[\d+\-*\s]+$/.test(e)) { let v; try { v = Function('"use strict";return (' + e + ')')(); } catch (x) { return skip(); } return Number.isFinite(v) && v >= 1 ? cells(cols, (a, b) => pre + L(a) + Math.round(v) + (b > a ? ':' + L(b) + Math.round(v) : '')) : '#REF!'; }
      if (/^[A-Za-z0-9$+\-*\s]+$/.test(e)) return cols.map((c) => 'INDEX(' + pre + L(c) + ':' + L(c) + ',' + e + ')').join(',');   // C(E3): the row is in another cell
      return skip();
    });
    return outside(f, (p) => walk(p).replace(/((?:\w+|'(?:[^']|'')+')!)([A-Z]{1,3}\d+):\1([A-Z]{1,3}\d+)/g, '$1$2:$3'));
  };
  const ev = FE.evaluateWorkbook;
  FE.evaluateWorkbook = function (sheets) {
    const memo = new Map();
    return ev.call(this, sheets.map((w, i) => {
      const s = book.sheets[i]; if (!s || s.data !== w.data) return w; let data = w.data, ch = false;
      for (const id of Object.keys(data)) { const v = s.data[id]; if (typeof v !== 'string' || v[0] !== '=') continue; const t = X.translate(v, rcOf(id).r, s, memo); if (t !== v) { if (!ch) { data = Object.assign({}, data); ch = true; } data[id] = t; } }
      return ch ? Object.assign({}, w, { data }) : w;
    }));
  };
  // B(2) typed in row 1 is kept as B(row+1): a plain number in brackets is counted from the row it was typed in
  const sr = window.setRaw;
  window.setRaw = function (s, r, c, val) {
    if (typeof val === 'string' && val[0] === '=' && !/^=[A-Z]{1,2}=/.test(val)) val = outside(val, (p) => p.replace(/(?<![\w.$!@#'])((?:[A-Za-z_]\w*\.)*)([A-Za-z_]\w*)\(\s*(\d+)\s*\)/g, (m, pre, key, n) => {
      const t = pre && !/^dr\.$/i.test(pre) ? byName(pre.split('.')[0]) : s; if (!t || (!pre && FN.has(key.toLowerCase())) || !isCol(t, key, 'row')) return m;
      const k = +n - r; return pre + key + '(row' + (k > 0 ? '+' + k : k < 0 ? k : '') + ')';
    }));
    return sr.call(this, s, r, c, val);
  };
  // copying sideways moves the letter of a bracket reference, and "plain references stay fixed" leaves the rest alone
  const letters = (f, fn) => outside(String(f), (p) => p.replace(/(?<![\w.$!@#'])([A-Za-z]{1,3})(\s*@?\(([^()]*)\))/g, (m, c, br, ex) => (!ex.trim() || !AZ(c) || (!br.includes('@') && FN.has(c.toLowerCase()) && !VARS.test(ex)) || (sh().dr && X.colsFor(sh(), c) && !/@/.test(br)) ? m : fn(FE.colToIndex(c.toUpperCase()), br, m))));
  const sf = FE.shiftFormula, af = FE.adjustFormula;
  FE.shiftFormula = function (f, dr, dc) { let o = prefs.refStyle === 'brackets' ? String(f) : sf.call(FE, f, dr, dc); if (dc) o = letters(o, (c, br) => (c + dc < 0 ? '#REF!' : L(c + dc) + br)); return o; };
  FE.adjustFormula = function (f, o) { let t = af.call(FE, f, o); if (o.axis === 'col' && (!o.formulaSheet || o.formulaSheet === o.sheet)) t = letters(t, (c, br) => (o.count > 0 ? L(c >= o.at ? c + o.count : c) + br : c >= o.at && c < o.at - o.count ? '#REF!' : L(c >= o.at ? c + o.count : c) + br)); return t; };

  // ---------- the data range follows when rows or columns are inserted or deleted ----------
  const stc = window.structuralChange;
  window.structuralChange = function (axis, at, n) {
    const s = sh(), move = (i) => (n < 0 && i >= at && i < at - n ? null : i >= at ? i + n : i), o = stc.apply(this, arguments);
    if (s.react) s.react = shiftKeyed(s.react, axis, at, n);
    const d = s.dr; if (!d) return o;
    const keys = (m) => { const q = {}; for (const k of Object.keys(m || {})) { const i = move(+k); if (i != null) q[i] = m[k]; } return q; };
    if (axis === 'row') { const h = move(d.h || 1); if (h == null) { delete s.dr; return o; } d.h = h; if (d.f) d.f = move(d.f) || 0; if (d.brand) d.brand.r = keys(d.brand.r); } else { d.cols = keys(d.cols); if (d.merge) d.merge = keys(d.merge); if (d.brand) d.brand.c = keys(d.brand.c); if (d.groups) d.groups = d.groups.map((g) => ({ name: g.name, cols: g.cols.map(move).filter((c) => c != null) })).filter((g) => g.cols.length); }
    return o;
  };

  // ---------- how it looks: the header, banding, and equal neighbours that seem merged ----------
  let look = { key: null };
  const info = (s) => { if (look.calc !== calc || look.s !== s || look.dr !== s.dr) look = { calc, s, dr: s.dr, d: X.dr(s) }; return look.d; };
  const rgba = (hex, a) => { const n = parseInt(/^#[0-9a-f]{6}$/i.test(hex || '') ? hex.slice(1) : '0ea5b7', 16); return `rgba(${n >> 16},${(n >> 8) & 255},${n & 255},${a})`; };
  const cv = window.cellView;
  window.cellView = function (r, c) {
    const v = cv.apply(this, arguments), s = sh(); if (!s.dr) return v;
    const d = info(s); if (!d || c < d.c0 || c > d.c1 || r < d.h || r > Math.max(d.last, d.h)) return v;
    const b = s.dr.brand || {}, tint = (a) => { if (!/background-image/.test(v.style)) v.style += `background-image:linear-gradient(${rgba(b.color, a)},${rgba(b.color, a)});`; };
    if (r === d.h) { if (s.dr.table !== false) { tint(0.22); if (!/font-weight/.test(v.style)) v.style += 'font-weight:700;'; } return v; }
    const rowOn = b.rows === 'alt' ? (r - d.first) % 2 === 1 : b.rows === 'pick' && (b.r || {})[r], colOn = b.cols === 'alt' ? (c - d.c0) % 2 === 1 : b.cols === 'pick' && (b.c || {})[c];
    if (rowOn || colOn) tint(rowOn && colOn ? 0.24 : 0.14);
    if (s.dr.merge && s.dr.merge[c]) { const t = displayText(r, c); if (t !== '') { if (r > d.first && displayText(r - 1, c) === t) v.html = ''; if (r < d.last && displayText(r + 1, c) === t) v.style += 'border-bottom-color:transparent;'; } }
    return v;
  };
  X.setDr = (fn, rebuild) => { const s = sh(); change(() => { if (!s.dr) s.dr = { h: sel.act.r, f: 0, cols: {}, table: true }; s.dr = Object.assign({}, s.dr); fn(s.dr, s); }, { rebuild: !!rebuild, animate: false }); if (X.paint) X.paint(); if (X.panelDraw) X.panelDraw(); };
  X.setHeader = (r) => X.setDr((d) => { d.h = r; if (d.f && d.f <= r) d.f = 0; }, true);
  X.setFooter = (r) => { const s = sh(); if (!s.dr) { toast('Pick a header row first!'); return; } if (r && r <= s.dr.h) { toast('The footer goes below the header!'); return; } X.setDr((d) => { d.f = r; }, true); };
  X.brand = (axis, list, on) => X.setDr((d) => { const b = (d.brand = Object.assign({ rows: '', cols: '' }, d.brand)), k = axis === 'row' ? 'r' : 'c'; b[axis === 'row' ? 'rows' : 'cols'] = 'pick'; b[k] = Object.assign({}, b[k]); const all = list.every((i) => b[k][i]); list.forEach((i) => { if (on === undefined ? all : !on) delete b[k][i]; else b[k][i] = 1; }); });
  const span = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i);
  X.rowItems = () => { const s = sh(), R = rng(), out = [{ label: 'Use as Header Row', icon: 'table', run: () => X.setHeader(R.r0) }]; if (s.dr) { out.push({ label: s.dr.f === R.r0 ? 'Stop Using as Footer Row' : 'Use as Footer Row', icon: 'table', run: () => X.setFooter(s.dr.f === R.r0 ? 0 : R.r0) }); out.push({ label: 'Brand These Rows (on or off)', icon: 'format', run: () => X.brand('row', span(R.r0, R.r1)) }); } return out; };
  X.colItems = () => (sh().dr ? [{ label: 'Brand These Columns (on or off)', icon: 'format', run: () => { const R = rng(); X.brand('col', span(R.c0, R.c1)); } }] : []);

  // ---------- columns with rules: a formula for every row, no doubles, or values from another sheet ----------
  const valOf = (s, id) => { const i = book.sheets.indexOf(s), v = s.data[id]; return typeof v === 'string' && v[0] === '=' ? (calc.values[i] || {})[id] : v; };
  function fillCols(s) {
    if (!s || !s.dr) return; const cs = Object.keys(s.dr.cols || {}).filter((c) => s.dr.cols[c].formula); if (!cs.length) return;
    const d = X.dr(s), own = new Set(cs.map(Number));
    for (let r = d.first; r <= d.last; r++) { let any = false; for (let c = d.c0; c <= d.c1 && !any; c++) if (!own.has(c)) { const v = s.data[L(c) + r]; any = v !== undefined && v !== ''; } cs.forEach((c) => { const id = L(+c) + r, v = s.data[id]; if (any && (v === undefined || v === '')) sr(s, r, +c, '=' + s.dr.cols[c].formula.replace(/^=/, '')); }); }
  }
  X.setFormula = (c, f) => X.setDr((d, s) => { d.cols = Object.assign({}, d.cols); d.cols[c] = Object.assign({}, d.cols[c]); if (!f) { delete d.cols[c].formula; return; } const q = X.dr(s); let t = '=' + f.replace(/^=/, ''); const keep = s.data[L(c) + q.first]; window.setRaw(s, q.first, c, t); t = s.data[L(c) + q.first]; d.cols[c].formula = t; if (keep === undefined) delete s.data[L(c) + q.first]; for (let r = q.first; r <= q.last; r++) sr(s, r, c, t); });
  const chg = window.change;
  window.change = function (fn, opts) {
    const sid = sh().id, many = prefs.sheetUndo && book.sheets.length > 1, before = many ? new Map(book.sheets.map((s) => [s.id, JSON.stringify(s)])) : null;
    const o = chg.call(this, () => { fn(); fillCols(sh()); }, opts);
    if (many && undoStack.length) { const e = undoStack[undoStack.length - 1]; e.sid = sid; e.ids = book.sheets.map((s) => s.id).join(); e.hit = book.sheets.filter((s) => before.get(s.id) !== JSON.stringify(s)).map((s) => s.id); }
    return o;
  };
  const ce = window.commitEdit;
  window.commitEdit = function () {
    if (isEditing() && edit) {
      const s = book.sheets[edit.si], k = s.dr && (s.dr.cols || {})[edit.c];
      if (k && k.unique) { const d = X.dr(s), v = activeInput().value.trim(); if (v && v[0] !== '=' && edit.r >= d.first && (!d.f || edit.r < d.f)) for (let r = d.first; r <= d.last; r++) if (r !== edit.r && String(valOf(s, L(edit.c) + r) ?? '').trim().toLowerCase() === v.toLowerCase()) { toast(`"${v}" is already in row ${r}, and this column only takes each value once!`); return; } }
    }
    return ce.apply(this, arguments);
  };
  X.source = (s, c) => { const k = s.dr && (s.dr.cols || {})[c]; if (!k || !k.src) return null; const m = /^(.+?)\.(?:dr\.)?([^.]+)$/.exec(k.src), t = m && byName(m[1]), cs = t && t.dr && X.colsFor(t, m[2], true); return cs ? { t, c: cs[0], d: X.dr(t) } : null; };
  X.grab = async () => {
    const s = sh(), at = { r: sel.act.r, c: sel.act.c }, q = X.source(s, at.c); if (!q) { toast('This column has no source yet! Set one in the side panel, under Data.'); return; }
    const rows = span(q.d.first, Math.max(q.d.first, q.d.last)), head = span(q.d.c0, q.d.c1);
    const draw = (el, t) => { t = t.toLowerCase(); el.querySelector('tbody').innerHTML = rows.filter((r) => !t || head.some((c) => String(valOf(q.t, L(c) + r) ?? '').toLowerCase().includes(t))).slice(0, 300).map((r) => `<tr data-r="${r}" tabindex="0">${head.map((c) => `<td${c === q.c ? ' class="on"' : ''}>${escapeHtml(String(valOf(q.t, L(c) + r) ?? ''))}</td>`).join('')}</tr>`).join('') || '<tr><td>Nothing matches!</td></tr>'; };
    await openDialog({ title: 'Pick from ' + q.t.name, width: 560, buttons: [{ label: 'Open ' + q.t.name, value: 'go' }, { label: 'Cancel', value: null }], body: `<input class="dlg-input" id="gr-q" placeholder="Search…" style="width:100%"><div class="xl-grab"><table><thead><tr>${head.map((c) => `<th>${escapeHtml(String(q.t.data[L(c) + q.d.h] || L(c)))}</th>`).join('')}</tr></thead><tbody></tbody></table></div>`,
      onOpen: (el, done) => { draw(el, ''); el.querySelector('#gr-q').addEventListener('input', (e) => draw(el, e.target.value)); const take = (e) => { const tr = e.target.closest('[data-r]'); if (!tr) return; const v = valOf(q.t, L(q.c) + tr.dataset.r); change(() => sr(s, at.r, at.c, String(v ?? ''))); done('ok'); }; el.querySelector('tbody').addEventListener('click', take); el.querySelector('tbody').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); e.stopPropagation(); take(e); } }); } }).then((r) => { if (r.value === 'go') { const v = String(valOf(s, L(at.c) + at.r) ?? ''); switchSheet(book.sheets.indexOf(q.t)); const hit = v && rows.find((x) => String(valOf(q.t, L(q.c) + x) ?? '') === v); selectCell(hit || q.d.first, q.c); } });
  };
  // the other way round: send the value of this cell to the first empty row of a range that takes its values from here
  X.takers = () => { const s = sh(), out = []; if (!s.dr) return out; for (const t of book.sheets) for (const c of Object.keys((t.dr || {}).cols || {})) { const q = X.source(t, +c); if (q && q.t === s && q.c === sel.act.c) out.push({ t, c: +c }); } return out; };
  X.send = ({ t, c }) => { const s = sh(), v = valOf(s, idOf(sel.act.r, sel.act.c)); if (v === undefined || v === '') { toast('This cell is empty!'); return; } switchSheet(book.sheets.indexOf(t)); const r = newRow(t); change(() => sr(t, r, c, String(v))); selectCell(r, c); };

  // ---------- the + under the last row ----------
  function newRow(s) { let d = X.dr(s), r = d.last + 1; if (d.last === d.h) r = d.first; if (d.f && r >= d.f) { change(() => structuralChange('row', d.f, 1), { rebuild: true }); r = s.dr.f - 1; } if (r > s.rows) change(() => structuralChange('row', r, 1), { rebuild: true }); return r; }
  X.addRow = () => { const s = sh(); if (!s.dr) return; const r = newRow(s); selectCell(r, X.dr(s).c0); focusGrid(); };
  const pt = X.paint;
  X.paint = () => {
    pt && pt(); const s = sh(), host = document.getElementById('dr-layer'); if (!s.dr || !host) return; const d = info(s);
    if (s.dr.plus !== false && d.last < s.rows) { let q; try { q = cellRect(d.last + 1, d.c0); } catch (e) { q = null; } if (q && q.h) { const b = document.createElement('button'); b.className = 'dr-plus'; b.textContent = '+'; b.title = 'Add a row to the data range'; b.style.cssText = `left:${q.x + 3}px;top:${q.y + 2}px`; b.addEventListener('mousedown', (e) => e.stopPropagation()); b.addEventListener('click', (e) => { e.stopPropagation(); X.addRow(); }); if (!(d.f && d.f === d.last + 1)) host.appendChild(b); } }
    const a = sel.act, src = a.r >= d.first && (!d.f || a.r < d.f) && X.source(s, a.c); if (src && !isEditing()) { const q = cellRect(a.r, a.c), b = document.createElement('button'); b.className = 'dr-grab'; b.textContent = '↗'; b.title = 'Pick from ' + src.t.name; b.style.cssText = `left:${q.x + q.w - 20}px;top:${q.y + 2}px`; b.addEventListener('mousedown', (e) => e.stopPropagation()); b.addEventListener('click', (e) => { e.stopPropagation(); X.grab(); }); host.appendChild(b); }
    sortedNumbers();
  };
  const ds = window.drawSel; let dsT = 0; window.drawSel = function () { const o = ds.apply(this, arguments); if (sh().dr && Object.values(sh().dr.cols || {}).some((k) => k.src)) { clearTimeout(dsT); dsT = setTimeout(() => X.paint(), 30); } if (X.panelSel) X.panelSel(); return o; };

  // ---------- grouping: sort by a column and let equal values look merged ----------
  X.groupBy = (c) => { X.sortView(c, 1); X.setDr((d) => { d.merge = Object.assign({}, d.merge, { [c]: 1 }); }); };
  X.toggleMerge = (c) => X.setDr((d) => { d.merge = Object.assign({}, d.merge); if (d.merge[c]) delete d.merge[c]; else d.merge[c] = 1; });
  // while a sort is only a view, the rows keep their old numbers and formulas cannot be pulled
  function sortedNumbers() { const p = X.pending && X.pending(); for (let r = 1; r < rowHdrEls.length; r++) { const t = rowHdrEls[r] && rowHdrEls[r].firstChild; if (!t || t.nodeType !== 3) continue; const w = String(p && p.order && p.sheet === sh().id && p.order[r] || r); if (t.data !== w) t.data = w; } }
  const fl = window.applyFill; window.applyFill = function (S, T) { const p = X.pending && X.pending(), s = sh(), d = p && p.sheet === s.id && info(s); if (d && S.r0 >= d.first && S.r0 <= d.last && (T.r0 !== S.r0 || T.r1 !== S.r1) && span(S.r0, S.r1).some((r) => span(S.c0, S.c1).some((c) => String(s.data[idOf(r, c)] || '')[0] === '='))) { toast('This is a sorted view! Make the order permanent first, then pull the formula.'); return; } return fl.apply(this, arguments); };

  // ---------- totals per group, on a new sheet ----------
  X.summary = async () => {
    const s = sh(); if (!s.dr) { toast('Pick a header row first!'); return; } const d = X.dr(s), nm = (c) => String((s.dr.cols[c] || {}).name || s.data[L(c) + d.h] || L(c)), opt = (pick) => span(d.c0, d.c1).map((c) => `<option value="${c}"${c === pick ? ' selected' : ''}>${escapeHtml(nm(c))}</option>`).join('');
    const num = span(d.c0, d.c1).reverse().find((c) => c !== sel.act.c && span(d.first, d.last).some((r) => valOf(s, L(c) + r) !== '' && !isNaN(+valOf(s, L(c) + r)))) ?? d.c1;
    const r = await openDialog({ title: 'Summary by Group', width: 380, body: `<label class="dlg-field"><span>One row for each</span><select id="su-g">${opt(Math.max(d.c0, Math.min(d.c1, sel.act.c)))}</select></label><label class="dlg-field"><span>Work out</span><select id="su-f"><option value="sum">Total</option><option value="avg">Average</option><option value="max">Highest</option><option value="min">Lowest</option><option value="count">How many</option><option value="distinct">How many different ones</option></select></label><label class="dlg-field"><span>Of</span><select id="su-v">${opt(num)}</select></label><p class="dlg-hint">The answer goes on a new sheet, with its own data range.</p>` });
    if (r.value !== 'ok') return; const q = (x) => r.el.querySelector(x).value, g = L(+q('#su-g')), v = L(+q('#su-v')), fn = q('#su-f');
    try { toast(X.runSql(`select ${g}, ${fn === 'distinct' ? 'count(distinct ' + v + ')' : fn + '(' + v + ')'} from ${word(s.name)}.dr group by ${g}`)); } catch (e) { toast(e.message); }
  };

  // ---------- undo for each sheet on its own ----------
  const un = window.undo, re = window.redo, one = (from, to, what) => {
    const act = sh().id, ids = book.sheets.map((s) => s.id).join(), top = from[from.length - 1]; if (!top) return false;
    const old = JSON.parse(top.book); if (!top.sid || old.sheets.map((s) => s.id).join() !== ids) return null;   // sheets were added, removed or moved: the normal undo does that
    let i = from.length - 1; while (i >= 0 && !(from[i].hit && from[i].hit.includes(act))) i--;
    if (i < 0) { toast('Nothing to ' + what + ' on this sheet!'); return true; }
    const e = from[i], b = JSON.parse(e.book); if (b.sheets.map((s) => s.id).join() !== ids) return null;
    const here = snapshot(); here.sid = act; here.hit = e.hit; from.splice(i, 1); to.push(here);
    for (const id of e.hit) { const k = book.sheets.findIndex((s) => s.id === id), o = b.sheets.find((s) => s.id === id); if (k >= 0 && o) book.sheets[k] = fixSheet(o); }
    const S = JSON.parse(e.sel); if (b.sheets[b.active].id === act) { sel = S.sel; extras = S.extras || []; }
    recalc(); initGrid(); renderSheetTabs(); drawSel({ scroll: true }); persistSheets(); updateUndoButtons(); toast(what === 'undo' ? 'Undone on this sheet!' : 'Redone on this sheet!'); return true;
  };
  window.undo = function () { if (prefs.sheetUndo && mode === 'ready' && one(undoStack, redoStack, 'undo')) return; return un.apply(this, arguments); };
  window.redo = function () { if (prefs.sheetUndo && one(redoStack, undoStack, 'redo')) return; return re.apply(this, arguments); };

  // ---------- back and forward between sheets ----------
  const trail = { list: [], at: -1, busy: false };
  const note = () => { if (trail.busy) return; const id = sh().id; if (trail.list[trail.at] === id) return; trail.list = trail.list.slice(Math.max(0, trail.at - 40), trail.at + 1); trail.list.push(id); trail.at = trail.list.length - 1; arrows(); };
  X.hop = (d) => { let i = trail.at + d; while (trail.list[i] && !book.sheets.some((s) => s.id === trail.list[i])) i += d; if (!trail.list[i]) return; trail.at = i; trail.busy = true; try { const k = book.sheets.findIndex((s) => s.id === trail.list[i]); delete book.sheets[k].closed; switchSheet(k); } finally { trail.busy = false; } arrows(); };
  function arrows() { const b = document.getElementById('xl-back'), f = document.getElementById('xl-fwd'); if (b) b.disabled = trail.at <= 0; if (f) f.disabled = trail.at >= trail.list.length - 1; }
  const sw = window.switchSheet; window.switchSheet = function () { note(); const o = sw.apply(this, arguments); note(); if (X.panelDraw) X.panelDraw(); return o; };
  const svg = (p) => `<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${p}</svg>`;
  function buttons() {
    const tabs = document.getElementById('sheet-tabs'); if (!tabs || document.getElementById('xl-back')) return; const ref = document.getElementById('xl-browse') || tabs;
    const mk = (id, title, p, run) => { const b = document.createElement('button'); b.id = id; b.type = 'button'; b.className = 'xl-tb'; b.title = title; b.setAttribute('aria-label', title); b.innerHTML = svg(p); b.addEventListener('click', run); ref.parentNode.insertBefore(b, ref); return b; };
    mk('xl-side-btn', 'Side panel: formula, data range, sheets and options', '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M15 4v16"/>', () => X.panel()); mk('xl-back', 'Back to the sheet before', '<path d="M19 12H5m6-6-6 6 6 6"/>', () => X.hop(-1)); mk('xl-fwd', 'Forward again', '<path d="M5 12h14m-6-6 6 6-6 6"/>', () => X.hop(1)); note(); arrows();
  }
  setTimeout(() => { buttons(); try { recalc(); renderAll(false); X.paint(); } catch (e) { /* no sheet yet */ } }, 1000);
})();
