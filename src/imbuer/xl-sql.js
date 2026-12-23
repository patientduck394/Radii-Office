/* Imbuer, extras from the GitHub issues (part 4): a small SQL window for a data range (#12, #18).
   select a, b from staff.dr where pay > 100 order by pay desc    -> a new sheet with the answer
   insert into staff.dr (name, pay) values (A@(row), C@(row))     -> goes into the first empty row of the range
   update staff.dr set pay = pay * 2 where name = 'Amy'
   delete from staff.dr where pay < 50
   Column names are the aliases from Data Range, the header text, or letters. Values may be numbers, 'text' or cell references (A@(row) is the row of the button that ran it). */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, L = (i) => FE.indexToCol(i);
  X.sqlRow = 1;
  const findSheet = (n) => book.sheets.find((s) => s.name.toLowerCase() === n.toLowerCase());
  const val = (s, r, c) => { const v = s.data[L(c) + r]; if (v === undefined || v === '') return ''; if (typeof v === 'string' && v[0] === '=') { const i = book.sheets.indexOf(s), x = calc && calc.values[i] && calc.values[i][L(c) + r]; return x === undefined ? '' : x; } const n = +v; return v !== '' && !isNaN(n) ? n : v; };
  function colIndex(s, d, name) {
    name = name.trim().replace(/^["'`]|["'`]$/g, '');
    for (const k of Object.keys(s.dr.cols || {})) if ((s.dr.cols[k].name || '').toLowerCase() === name.toLowerCase()) return +k;
    for (let c = d.c0; c <= d.c1; c++) if (String(s.data[L(c) + d.h] || '').toLowerCase() === name.toLowerCase()) return c;
    if (/^[A-Za-z]{1,3}$/.test(name)) { const c = FE.colToIndex(name.toUpperCase()); if (c >= d.c0 && c <= d.c1) return c; }
    throw new Error('No column called "' + name + '"!');
  }
  // an expression with column names and cell references, worked out for one row
  function evalExpr(txt, s, d, r) {
    let t = txt.trim().replace(/\b([A-Za-z]{1,3})@\(\s*row\s*([+-]\s*\d+)?\s*\)/gi, (m, c, off) => c + (X.sqlRow + (off ? +off.replace(/\s/g, '') : 0)));
    if (r) t = t.replace(/[A-Za-z_][A-Za-z0-9_]*/g, (w) => { if (/^[A-Za-z]{1,3}\d+$/.test(w)) return w; try { return L(colIndex(s, d, w)) + r; } catch (e) { return w; } });
    if (/^'.*'$/.test(t)) return t.slice(1, -1);
    const v = FE.computeFormula('=' + t.replace(/'([^']*)'/g, '"$1"'), s.data);
    return v;
  }
  function cond(where, s, d) {
    if (!where) return () => true;
    const parts = where.split(/\s+(and|or)\s+/i), tests = [];
    for (let i = 0; i < parts.length; i += 2) {
      const m = /^(.+?)\s*(>=|<=|!=|<>|=|>|<|\blike\b)\s*(.+)$/i.exec(parts[i].trim()); if (!m) throw new Error('I could not read "' + parts[i] + '"!');
      const c = colIndex(s, d, m[1]), op = m[2].toLowerCase(); let want = m[3].trim().replace(/^'(.*)'$/, '$1').replace(/^"(.*)"$/, '$1'); const wn = +want;
      tests.push((r) => { const v = val(s, r, c), nv = typeof v === 'number' && want !== '' && !isNaN(wn); const a = nv ? v : String(v).toLowerCase(), b = nv ? wn : want.toLowerCase();
        return op === '=' ? a === b : op === '!=' || op === '<>' ? a !== b : op === '>' ? a > b : op === '<' ? a < b : op === '>=' ? a >= b : op === '<=' ? a <= b : new RegExp('^' + b.replace(/[.*+?^${}()|[\]\\]/g, '\\$&').replace(/%/g, '.*').replace(/_/g, '.') + '$').test(String(a)); });
    }
    return (r) => { let res = tests[0](r); for (let i = 1; i < tests.length; i++) { const op = parts[i * 2 - 1].toLowerCase(); res = op === 'and' ? res && tests[i](r) : res || tests[i](r); } return res; };
  }
  const split = (t) => { const o = []; let d = 0, q = '', cur = ''; for (const ch of t) { if (q) { cur += ch; if (ch === q) q = ''; continue; } if (ch === "'" || ch === '"') { q = ch; cur += ch; continue; } if (ch === '(') d++; if (ch === ')') d--; if (ch === ',' && !d) { o.push(cur); cur = ''; } else cur += ch; } if (cur.trim()) o.push(cur); return o; };
  X.sql = (text) => {
    text = String(text).trim().replace(/;\s*$/, ''); let m;
    const target = (nm) => { const s = findSheet(nm.replace(/\.dr$/i, '')); if (!s) throw new Error('No sheet called ' + nm + '!'); if (!s.dr) throw new Error('"' + s.name + '" has no data range yet!'); return { s, d: X.dr(s) }; };
    if ((m = /^insert\s+into\s+([\w.]+)\s*\(([^)]*)\)\s*values\s*\((.*)\)$/is.exec(text))) {
      const { s, d } = target(m[1]), cols = split(m[2]).map((c) => colIndex(s, d, c)), vals = split(m[3]);
      if (cols.length !== vals.length) throw new Error('There are ' + cols.length + ' columns but ' + vals.length + ' values!');
      const cur = sh(), here = s === cur; let row = d.first;
      for (; row <= d.last; row++) { let empty = true; for (let c = d.c0; c <= d.c1; c++) if (val(s, row, c) !== '') { empty = false; break; } if (empty) break; }
      const out = vals.map((v) => evalExpr(v, cur, null, 0));
      change(() => { cols.forEach((c, i) => { const o = out[i]; if (o === '' || o == null) delete s.data[L(c) + row]; else s.data[L(c) + row] = String(o); }); if (s.dr.f && row >= s.dr.f) s.dr.f = row + 1; }, { rebuild: true });
      return 'Added a row at ' + row + '!';
    }
    if ((m = /^update\s+([\w.]+)\s+set\s+(.+?)(?:\s+where\s+(.+))?$/is.exec(text))) {
      const { s, d } = target(m[1]), test = cond(m[3], s, d), sets = split(m[2]).map((x) => { const q = /^(.+?)=(.+)$/s.exec(x); if (!q) throw new Error('I could not read "' + x + '"!'); return { c: colIndex(s, d, q[1]), e: q[2] }; });
      let n = 0; const writes = [];
      for (let r = d.first; r <= d.last; r++) if (test(r)) { n++; sets.forEach((q) => writes.push([L(q.c) + r, evalExpr(q.e, s, d, r)])); }
      change(() => writes.forEach(([id, v]) => { if (v === '' || v == null) delete s.data[id]; else s.data[id] = String(v); }), { rebuild: true });
      return 'Updated ' + n + ' row' + (n === 1 ? '' : 's') + '!';
    }
    if ((m = /^delete\s+from\s+([\w.]+)(?:\s+where\s+(.+))?$/is.exec(text))) {
      const { s, d } = target(m[1]), test = cond(m[2], s, d), gone = []; for (let r = d.first; r <= d.last; r++) if (test(r)) gone.push(r);
      change(() => { gone.forEach((r) => { for (let c = d.c0; c <= d.c1; c++) { delete s.data[L(c) + r]; } }); }, { rebuild: true });
      return 'Deleted ' + gone.length + ' row' + (gone.length === 1 ? '' : 's') + ' (the rows are emptied, sort or filter to tidy up)!';
    }
    if ((m = /^select\s+(.+?)\s+from\s+([\w.]+)(?:\s+where\s+(.+?))?(?:\s+order\s+by\s+(.+?))?(?:\s+limit\s+(\d+))?$/is.exec(text))) {
      const { s, d } = target(m[2]), test = cond(m[3], s, d), all = m[1].trim() === '*', cols = all ? Array.from({ length: d.c1 - d.c0 + 1 }, (_, i) => d.c0 + i) : split(m[1]).map((c) => colIndex(s, d, c));
      let rows = []; for (let r = d.first; r <= d.last; r++) if (test(r)) rows.push(r);
      if (m[4]) { const o = /^(.+?)(?:\s+(asc|desc))?$/i.exec(m[4].trim()), oc = colIndex(s, d, o[1]), dir = /desc/i.test(o[2] || '') ? -1 : 1; rows.sort((a, b) => { const x = val(s, a, oc), y = val(s, b, oc); return dir * ((typeof x === 'number' && typeof y === 'number') ? x - y : String(x).localeCompare(String(y), undefined, { numeric: true })); }); }
      if (m[5]) rows = rows.slice(0, +m[5]);
      return { head: cols.map((c) => String(s.data[L(c) + d.h] || (s.dr.cols[c] && s.dr.cols[c].name) || L(c))), rows: rows.map((r) => cols.map((c) => val(s, r, c))) };
    }
    throw new Error('I know select, insert into, update and delete!');
  };
  X.queryWindow = async () => {
    const s = sh(), ex = s.dr ? `select * from ${s.name}.dr` : 'select * from Sheet1.dr';
    const r = await openDialog({ title: 'Query Window', width: 560, body: `<p class="dlg-hint">Try: <b>${escapeHtml(ex)} where ... order by ...</b>. A select makes a new sheet with the answer. Use insert, update and delete to change the data range (set one up with Data Range first). Several lines are fine: end each with a semicolon.</p><textarea class="dlg-input" id="q-t" rows="7" spellcheck="false" style="width:100%;font-family:ui-monospace,Menlo,monospace">${escapeHtml(ex + ';')}</textarea><p class="dlg-hint" id="q-m"></p>`, buttons: [{ label: 'Run', value: 'ok', primary: true }, { label: 'Close', value: null }],
      validate: (el) => { const msg = el.querySelector('#q-m'); try { const out = X.runSql(el.querySelector('#q-t').value); msg.textContent = out; msg.style.color = '#15803d'; } catch (e) { msg.textContent = e.message; msg.style.color = '#b91c1c'; } return false; } });
  };
  X.runSql = (text) => {
    const stmts = String(text).split(/;\s*(?=(?:insert|update|delete|select)\b)|;\s*$/i).map((x) => x.trim()).filter(Boolean); const msgs = [];
    stmts.forEach((st) => { const out = X.sql(st);
      if (typeof out === 'string') { msgs.push(out); return; }
      let name = 'Query', k = 1; while (book.sheets.some((x) => x.name === name + (k > 1 ? k : ''))) k++; name = name + (k > 1 ? k : '');
      const ns = fixSheet(newSheet(name, Math.max(100, out.rows.length + 10), Math.max(26, out.head.length)));
      out.head.forEach((h, c) => { ns.data[L(c) + 1] = h; ns.styles[L(c) + 1] = { bold: true, bg: '#e0f2fe' }; });
      out.rows.forEach((row, i) => row.forEach((v, c) => { if (v !== '' && v != null) ns.data[L(c) + (i + 2)] = String(v); }));
      ns.dr = { h: 1, f: 0, cols: {}, table: true };
      addSheet(ns, book.sheets.length); msgs.push('Made the sheet ' + name + ' with ' + out.rows.length + ' row' + (out.rows.length === 1 ? '' : 's') + '!'); });
    if (typeof drawSheetTabs === 'function') drawSheetTabs();
    return msgs.join(' ');
  };
})();
