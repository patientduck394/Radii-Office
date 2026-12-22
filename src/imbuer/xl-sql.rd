# radix: js wrap
# Imbuer, extras from the GitHub issues (part 4): a small SQL window for a data range (#12, #18).
# select a, b from staff.dr where pay > 100 order by pay desc    -> a new sheet with the answer
# insert into staff.dr (name, pay) values (A@(row), C@(row))     -> goes into the first empty row of the range
# update staff.dr set pay = pay * 2 where name = 'Amy'
# delete from staff.dr where pay < 50
# Column names are the aliases from Data Range, the header text, or letters. Values may be numbers, 'text' or cell references (A@(row) is the row of the button that ran it).
js("'use strict'")
js(r"""const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, L = (i) => FE.indexToCol(i);""")
declare X, FE, L
X.sqlRow = 1
findSheet = lambda n: book.sheets.find(lambda s: s.name.toLowerCase() == n.toLowerCase())
@arrow
def _cbd3pe_1(s, r, c):
    v = s.data[L(c) + r]
    if (v == undefined) or (v == ""):
        return ""
    if ((typeof(v)) == "string") and (v[0] == "="):
        const i = book.sheets.indexOf(s)
        const x = (calc and calc.values[i]) and calc.values[i][L(c) + r]
        return "" if (x == undefined) else x
    n = +v
    return n if ((v != "") and (not isNaN(n))) else v
val = _cbd3pe_1
def colIndex(s, d, name):
    name = name.trim().replace(regex("^[\"'`]|[\"'`]$", "g"), "")
    for k in Object.keys(s.dr.cols or {}):
        if (s.dr.cols[k].name or "").toLowerCase() == name.toLowerCase():
            return +k
    cfor let c = d.c0; c <= d.c1; c += 1:
        if String(s.data[L(c) + d.h] or "").toLowerCase() == name.toLowerCase():
            return c
    if regex("^[A-Za-z]{1,3}$", "").test(name):
        const c = FE.colToIndex(name.toUpperCase())
        if (c >= d.c0) and (c <= d.c1):
            return c
    raise new Error(("No column called \"" + name) + "\"!")
# an expression with column names and cell references, worked out for one row
def evalExpr(txt, s, d, r):
    t = txt.trim().replace(regex("\\b([A-Za-z]{1,3})@\\(\\s*row\\s*([+-]\\s*\\d+)?\\s*\\)", "gi"), lambda m, c, off: c + (X.sqlRow + ((+off.replace(regex("\\s", "g"), "")) if off else 0)))
    if r:
        @arrow
        def _cbd3pe_2(w):
            if regex("^[A-Za-z]{1,3}\\d+$", "").test(w):
                return w
            try:
                return L(colIndex(s, d, w)) + r
            except Exception as e:
                return w
        t = t.replace(regex("[A-Za-z_][A-Za-z0-9_]*", "g"), _cbd3pe_2)
    if regex("^'.*'$", "").test(t):
        return t.slice(1, -1)
    v = FE.computeFormula("=" + t.replace(regex("'([^']*)'", "g"), "\"$1\""), s.data)
    return v
def cond(where, s, d):
    if not where:
        return lambda: True
    parts = where.split(regex("\\s+(and|or)\\s+", "i"))
    tests = []
    cfor let i = 0; i < parts.length; i += 2:
        const m = regex("^(.+?)\\s*(>=|<=|!=|<>|=|>|<|\\blike\\b)\\s*(.+)$", "i").exec(parts[i].trim())
        if not m:
            raise new Error(("I could not read \"" + parts[i]) + "\"!")
        const c = colIndex(s, d, m[1])
        const op = m[2].toLowerCase()
        let want = m[3].trim().replace(regex("^'(.*)'$", ""), "$1").replace(regex("^\"(.*)\"$", ""), "$1")
        const wn = +want
        @arrow
        def _cbd3pe_3(r):
            v = val(s, r, c)
            nv = (((typeof(v)) == "number") and (want != "")) and (not isNaN(wn))
            a = v if nv else String(v).toLowerCase()
            b = wn if nv else want.toLowerCase()
            return (a == b) if (op == "=") else ((a != b) if ((op == "!=") or (op == "<>")) else ((a > b) if (op == ">") else ((a < b) if (op == "<") else ((a >= b) if (op == ">=") else ((a <= b) if (op == "<=") else new RegExp(("^" + b.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&").replace(regex("%", "g"), ".*").replace(regex("_", "g"), ".")) + "$").test(String(a)))))))
        tests.push(_cbd3pe_3)
    @arrow
    def _cbd3pe_4(r):
        res = tests[0](r)
        cfor let i = 1; i < tests.length; i += 1:
            const op = parts[(i * 2) - 1].toLowerCase()
            res = (res and tests[i](r)) if (op == "and") else (res or tests[i](r))
        return res
    return _cbd3pe_4
@arrow
def _cbd3pe_5(t):
    o = []
    d = 0
    q = ""
    cur = ""
    for ch in t:
        if q:
            cur += ch
            if ch == q:
                q = ""
            continue
        if (ch == "'") or (ch == "\""):
            q = ch
            cur += ch
            continue
        if ch == "(":
            d += 1
        if ch == ")":
            d -= 1
        if (ch == ",") and (not d):
            o.push(cur)
            cur = ""
        else:
            cur += ch
    if cur.trim():
        o.push(cur)
    return o
split = _cbd3pe_5
@arrow
def _cbd3pe_6(text):
    text = String(text).trim().replace(regex(";\\s*$", ""), "")
    let m
    @arrow
    def _cbd3pe_7(nm):
        const s = findSheet(nm.replace(regex("\\.dr$", "i"), ""))
        if not s:
            raise new Error(("No sheet called " + nm) + "!")
        if not s.dr:
            raise new Error(("\"" + s.name) + "\" has no data range yet!")
        return {"s": s, "d": X.dr(s)}
    target = _cbd3pe_7
    js(r"""if ((m = /^insert\s+into\s+([\w.]+)\s*\(([^)]*)\)\s*values\s*\((.*)\)$/is.exec(text))) {
      const { s, d } = target(m[1]), cols = split(m[2]).map((c) => colIndex(s, d, c)), vals = split(m[3]);
      if (cols.length !== vals.length) throw new Error('There are ' + cols.length + ' columns but ' + vals.length + ' values!');
      const cur = sh(), here = s === cur; let row = d.first;
      for (; row <= d.last; row++) { let empty = true; for (let c = d.c0; c <= d.c1; c++) if (val(s, row, c) !== '') { empty = false; break; } if (empty) break; }
      const out = vals.map((v) => evalExpr(v, cur, null, 0));
      change(() => { cols.forEach((c, i) => { const o = out[i]; if (o === '' || o == null) delete s.data[L(c) + row]; else s.data[L(c) + row] = String(o); }); if (s.dr.f && row >= s.dr.f) s.dr.f = row + 1; }, { rebuild: true });
      return 'Added a row at ' + row + '!';
    }""")
    js(r"""if ((m = /^update\s+([\w.]+)\s+set\s+(.+?)(?:\s+where\s+(.+))?$/is.exec(text))) {
      const { s, d } = target(m[1]), test = cond(m[3], s, d), sets = split(m[2]).map((x) => { const q = /^(.+?)=(.+)$/s.exec(x); if (!q) throw new Error('I could not read "' + x + '"!'); return { c: colIndex(s, d, q[1]), e: q[2] }; });
      let n = 0; const writes = [];
      for (let r = d.first; r <= d.last; r++) if (test(r)) { n++; sets.forEach((q) => writes.push([L(q.c) + r, evalExpr(q.e, s, d, r)])); }
      change(() => writes.forEach(([id, v]) => { if (v === '' || v == null) delete s.data[id]; else s.data[id] = String(v); }), { rebuild: true });
      return 'Updated ' + n + ' row' + (n === 1 ? '' : 's') + '!';
    }""")
    js(r"""if ((m = /^delete\s+from\s+([\w.]+)(?:\s+where\s+(.+))?$/is.exec(text))) {
      const { s, d } = target(m[1]), test = cond(m[2], s, d), gone = []; for (let r = d.first; r <= d.last; r++) if (test(r)) gone.push(r);
      change(() => { gone.forEach((r) => { for (let c = d.c0; c <= d.c1; c++) { delete s.data[L(c) + r]; } }); }, { rebuild: true });
      return 'Deleted ' + gone.length + ' row' + (gone.length === 1 ? '' : 's') + ' (the rows are emptied, sort or filter to tidy up)!';
    }""")
    js(r"""if ((m = /^select\s+(.+?)\s+from\s+([\w.]+)(?:\s+where\s+(.+?))?(?:\s+order\s+by\s+(.+?))?(?:\s+limit\s+(\d+))?$/is.exec(text))) {
      const { s, d } = target(m[2]), test = cond(m[3], s, d), all = m[1].trim() === '*', cols = all ? Array.from({ length: d.c1 - d.c0 + 1 }, (_, i) => d.c0 + i) : split(m[1]).map((c) => colIndex(s, d, c));
      let rows = []; for (let r = d.first; r <= d.last; r++) if (test(r)) rows.push(r);
      if (m[4]) { const o = /^(.+?)(?:\s+(asc|desc))?$/i.exec(m[4].trim()), oc = colIndex(s, d, o[1]), dir = /desc/i.test(o[2] || '') ? -1 : 1; rows.sort((a, b) => { const x = val(s, a, oc), y = val(s, b, oc); return dir * ((typeof x === 'number' && typeof y === 'number') ? x - y : String(x).localeCompare(String(y), undefined, { numeric: true })); }); }
      if (m[5]) rows = rows.slice(0, +m[5]);
      return { head: cols.map((c) => String(s.data[L(c) + d.h] || (s.dr.cols[c] && s.dr.cols[c].name) || L(c))), rows: rows.map((r) => cols.map((c) => val(s, r, c))) };
    }""")
    raise new Error("I know select, insert into, update and delete!")
X.sql = _cbd3pe_6
@arrow
async def _cbd3pe_8():
    s = sh()
    ex = f"select * from {s.name}.dr" if s.dr else "select * from Sheet1.dr"
    @arrow
    def _cbd3pe_9(el):
        msg = el.querySelector("#q-m")
        try:
            const out = X.runSql(el.querySelector("#q-t").value)
            msg.textContent = out
            msg.style.color = "#15803d"
        except Exception as e:
            msg.textContent = e.message
            msg.style.color = "#b91c1c"
        return False
    r = await openDialog({"title": "Query Window", "width": 560, "body": ("<p class=\"dlg-hint\">Try: <b>" + String(escapeHtml(ex)) + " where ... order by ...</b>. A select makes a new sheet with the answer. Use insert, update and delete to change the data range (set one up with Data Range first). Several lines are fine: end each with a semicolon.</p><textarea class=\"dlg-input\" id=\"q-t\" rows=\"7\" spellcheck=\"false\" style=\"width:100%;font-family:ui-monospace,Menlo,monospace\">" + String(escapeHtml(ex + ";")) + "</textarea><p class=\"dlg-hint\" id=\"q-m\"></p>"), "buttons": [{"label": "Run", "value": "ok", "primary": True}, {"label": "Close", "value": None}], "validate": _cbd3pe_9})
X.queryWindow = _cbd3pe_8
@arrow
def _cbd3pe_10(text):
    stmts = String(text).split(regex(";\\s*(?=(?:insert|update|delete|select)\\b)|;\\s*$", "i")).map(lambda x: x.trim()).filter(Boolean)
    msgs = []
    @arrow
    def _cbd3pe_11(st):
        out = X.sql(st)
        if (typeof(out)) == "string":
            msgs.push(out)
            return
        name = "Query"
        k = 1
        while book.sheets.some(lambda x: x.name == (name + (k if (k > 1) else ""))):
            k += 1
        name = name + (k if (k > 1) else "")
        ns = fixSheet(newSheet(name, Math.max(100, out.rows.length + 10), Math.max(26, out.head.length)))
        @arrow
        def _cbd3pe_12(h, c):
            ns.data[L(c) + 1] = h
            ns.styles[L(c) + 1] = {"bold": True, "bg": "#e0f2fe"}
        out.head.forEach(_cbd3pe_12)
        @arrow
        def _cbd3pe_14(row, i):
            @arrow
            def _cbd3pe_15(v, c):
                if (v != "") and (v != None):
                    ns.data[L(c) + (i + 2)] = String(v)
            return row.forEach(_cbd3pe_15)
        out.rows.forEach(_cbd3pe_14)
        ns.dr = {"h": 1, "f": 0, "cols": {}, "table": True}
        addSheet(ns, book.sheets.length)
        msgs.push(((((("Made the sheet " + name) + " with ") + out.rows.length) + " row") + ("" if (out.rows.length == 1) else "s")) + "!")
    stmts.forEach(_cbd3pe_11)
    if (typeof(drawSheetTabs)) == "function":
        drawSheetTabs()
    return msgs.join(" ")
X.runSql = _cbd3pe_10
