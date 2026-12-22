# radix: js strict wrap
# Imbuer, extras from the GitHub issues (part 4): a small SQL window for a data range (#12, #18).
# select a, b from staff.dr where pay > 100 order by pay desc    -> a new sheet with the answer
# insert into staff.dr (name, pay) values (A@(row), C@(row))     -> goes into the first empty row of the range
# update staff.dr set pay = pay * 2 where name = 'Amy'
# delete from staff.dr where pay < 50
# Column names are the aliases from Data Range, the header text, or letters. Values may be numbers, 'text' or cell references (A@(row) is the row of the button that ran it).
X = (window.ImbuerXL := window.ImbuerXL or {})
FE = window.FormulaEngine
def L(i):
    return FE.indexToCol(i)
X.sqlRow = 1
def findSheet(n):
    def find_s(s):
        return s.name.toLowerCase() == n.toLowerCase()
    return book.sheets.find(find_s)
def val(s, r, c):
    v = s.data[L(c) + r]
    if v == undefined or v == "":
        return ""
    if typeof(v) == "string" and v[0] == "=":
        i = book.sheets.indexOf(s)
        x = calc and calc.values[i] and calc.values[i][L(c) + r]
        return "" if x == undefined else x
    n = +v
    return n if v != "" and not isNaN(n) else v
def colIndex(s, d, name):
    name = name.trim().replace(regex("^[\"'`]|[\"'`]$", "g"), "")
    for k in Object.keys(s.dr.cols or {}):
        if (s.dr.cols[k].name or "").toLowerCase() == name.toLowerCase():
            return +k
    cfor let c = d.c0; c <= d.c1; c += 1:
        if String(s.data[L(c) + d.h] or "").toLowerCase() == name.toLowerCase():
            return c
    if regex(r"^[A-Za-z]{1,3}$", "").test(name):
        const c = FE.colToIndex(name.toUpperCase())
        if c >= d.c0 and c <= d.c1:
            return c
    raise Error("No column called \"" + name + "\"!")
# an expression with column names and cell references, worked out for one row
def evalExpr(txt, s, d, r):
    def replace_m(m, c, off):
        return c + (X.sqlRow + (+off.replace(regex(r"\s", "g"), "") if off else 0))
    t = txt.trim().replace(regex(r"\b([A-Za-z]{1,3})@\(\s*row\s*([+-]\s*\d+)?\s*\)", "gi"), replace_m)
    if r:
        def replace_w(w):
            if regex(r"^[A-Za-z]{1,3}\d+$", "").test(w):
                return w
            try:
                return L(colIndex(s, d, w)) + r
            except Exception as e:
                return w
        t = t.replace(regex(r"[A-Za-z_][A-Za-z0-9_]*", "g"), replace_w)
    if regex(r"^'.*'$", "").test(t):
        return t.slice(1, -1)
    v = FE.computeFormula("=" + t.replace(regex(r"'([^']*)'", "g"), "\"$1\""), s.data)
    return v
def cond(where, s, d):
    if not where:
        def fn():
            return True
        return fn
    parts = where.split(regex(r"\s+(and|or)\s+", "i"))
    tests = []
    cfor let i = 0; i < parts.length; i += 2:
        m = regex(r"^(.+?)\s*(>=|<=|!=|<>|=|>|<|\blike\b)\s*(.+)$", "i").exec(parts[i].trim())
        if not m:
            raise Error("I could not read \"" + parts[i] + "\"!")
        const c = colIndex(s, d, m[1])
        const op = m[2].toLowerCase()
        let want = m[3].trim().replace(regex(r"^'(.*)'$", ""), "$1").replace(regex(r'^"(.*)"$', ""), "$1")
        const wn = +want
        def push_fn_r(r):
            v = val(s, r, c)
            nv = typeof(v) == "number" and want != "" and not isNaN(wn)
            a = v if nv else String(v).toLowerCase()
            b = wn if nv else want.toLowerCase()
            return a == b if op == "=" else (a != b if op == "!=" or op == "<>" else (a > b if op == ">" else (a < b if op == "<" else (a >= b if op == ">=" else (a <= b if op == "<=" else RegExp("^" + b.replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&").replace(regex(r"%", "g"), ".*").replace(regex(r"_", "g"), ".") + "$").test(String(a)))))))
        tests.push(push_fn_r)
    def fn_r(r):
        res = tests[0](r)
        cfor let i = 1; i < tests.length; i += 1:
            const op = parts[i * 2 - 1].toLowerCase()
            res = res and tests[i](r) if op == "and" else res or tests[i](r)
        return res
    return fn_r
def split(t):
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
        if ch == "'" or ch == "\"":
            q = ch
            cur += ch
            continue
        if ch == "(":
            d += 1
        if ch == ")":
            d -= 1
        if ch == "," and not d:
            o.push(cur)
            cur = ""
        else:
            cur += ch
    if cur.trim():
        o.push(cur)
    return o
def sql_2(text):
    text = String(text).trim().replace(regex(r";\s*$", ""), "")
    let m
    def target(nm):
        const s = findSheet(nm.replace(regex(r"\.dr$", "i"), ""))
        if not s:
            raise Error("No sheet called " + nm + "!")
        if not s.dr:
            raise Error("\"" + s.name + "\" has no data range yet!")
        return {"s": s, "d": X.dr(s)}
    if (m := regex(r"^insert\s+into\s+([\w.]+)\s*\(([^)]*)\)\s*values\s*\((.*)\)$", "is").exec(text)):
        js(r"""const { s, d } = target(m[1]), cols = split(m[2]).map((c) => colIndex(s, d, c)), vals = split(m[3]);""")
        declare s, d, cols, vals
        if cols.length != vals.length:
            raise Error("There are " + cols.length + " columns but " + vals.length + " values!")
        cur = sh()
        here = s == cur
        row = d.first
        cfor ; row <= d.last; row += 1:
            empty = True
            cfor let c = d.c0; c <= d.c1; c += 1:
                if val(s, row, c) != "":
                    empty = False
                    break
            if empty:
                break
        def map_v(v):
            return evalExpr(v, cur, None, 0)
        out = vals.map(map_v)
        def change_fn():
            def each_c(c, i):
                const o = out[i]
                if o == "" or o == None:
                    del s.data[L(c) + row]
                else:
                    s.data[L(c) + row] = String(o)
            cols.forEach(each_c)
            if s.dr.f and row >= s.dr.f:
                s.dr.f = row + 1
        change(change_fn, {"rebuild": True})
        return "Added a row at " + row + "!"
    if (m := regex(r"^update\s+([\w.]+)\s+set\s+(.+?)(?:\s+where\s+(.+))?$", "is").exec(text)):
        js(r"""const { s, d } = target(m[1]), test = cond(m[3], s, d), sets = split(m[2]).map((x) => { const q = /^(.+?)=(.+)$/s.exec(x); if (!q) throw new Error('I could not read "' + x + '"!'); return { c: colIndex(s, d, q[1]), e: q[2] }; });""")
        declare s, d, test, sets
        n = 0
        writes = []
        cfor let r = d.first; r <= d.last; r += 1:
            if test(r):
                n += 1
                def each_q(q):
                    return writes.push([L(q.c) + r, evalExpr(q.e, s, d, r)])
                sets.forEach(each_q)
        def change_fn_2():
            def each_2([id, v]):
                if v == "" or v == None:
                    del s.data[id]
                else:
                    s.data[id] = String(v)
            return writes.forEach(each_2)
        change(change_fn_2, {"rebuild": True})
        return "Updated " + n + " row" + ("" if n == 1 else "s") + "!"
    if (m := regex(r"^delete\s+from\s+([\w.]+)(?:\s+where\s+(.+))?$", "is").exec(text)):
        js(r"""const { s, d } = target(m[1]), test = cond(m[2], s, d), gone = [];""")
        declare s, d, test, gone
        cfor let r = d.first; r <= d.last; r += 1:
            if test(r):
                gone.push(r)
        def change_fn_3():
            def each_r(r):
                cfor let c = d.c0; c <= d.c1; c += 1:
                    del s.data[L(c) + r]
            gone.forEach(each_r)
        change(change_fn_3, {"rebuild": True})
        return "Deleted " + gone.length + " row" + ("" if gone.length == 1 else "s") + " (the rows are emptied, sort or filter to tidy up)!"
    if (m := regex(r"^select\s+(.+?)\s+from\s+([\w.]+)(?:\s+where\s+(.+?))?(?:\s+order\s+by\s+(.+?))?(?:\s+limit\s+(\d+))?$", "is").exec(text)):
        js(r"""const { s, d } = target(m[2]), test = cond(m[3], s, d), all = m[1].trim() === '*', cols = all ? Array.from({ length: d.c1 - d.c0 + 1 }, (_, i) => d.c0 + i) : split(m[1]).map((c) => colIndex(s, d, c));""")
        declare s, d, test, all, cols
        rows = []
        cfor let r = d.first; r <= d.last; r += 1:
            if test(r):
                rows.push(r)
        if m[4]:
            o = regex(r"^(.+?)(?:\s+(asc|desc))?$", "i").exec(m[4].trim())
            oc = colIndex(s, d, o[1])
            dir = -1 if regex(r"desc", "i").test(o[2] or "") else 1
            def compare_a(a, b):
                x = val(s, a, oc)
                y = val(s, b, oc)
                return dir * (x - y if typeof(x) == "number" and typeof(y) == "number" else String(x).localeCompare(String(y), undefined, {"numeric": True}))
            rows.sort(compare_a)
        if m[5]:
            rows = rows.slice(0, +m[5])
        def map_c(c):
            return String(s.data[L(c) + d.h] or s.dr.cols[c] and s.dr.cols[c].name or L(c))
        def map_r(r):
            def map_c_2(c):
                return val(s, r, c)
            return cols.map(map_c_2)
        return {"head": cols.map(map_c), "rows": rows.map(map_r)}
    raise Error("I know select, insert into, update and delete!")
X.sql = sql_2
async def query_window():
    s = sh()
    ex = f"select * from {s.name}.dr" if s.dr else "select * from Sheet1.dr"
    def validate_2(el):
        msg = el.querySelector("#q-m")
        try:
            out = X.runSql(el.querySelector("#q-t").value)
            msg.textContent = out
            msg.style.color = "#15803d"
        except Exception as e:
            msg.textContent = e.message
            msg.style.color = "#b91c1c"
        return False
    r = await openDialog({"title": "Query Window", "width": 560, "body": ("<p class=\"dlg-hint\">Try: <b>" + String(escapeHtml(ex)) + " where ... order by ...</b>. A select makes a new sheet with the answer. Use insert, update and delete to change the data range (set one up with Data Range first). Several lines are fine: end each with a semicolon.</p><textarea class=\"dlg-input\" id=\"q-t\" rows=\"7\" spellcheck=\"false\" style=\"width:100%;font-family:ui-monospace,Menlo,monospace\">" + String(escapeHtml(ex + ";")) + "</textarea><p class=\"dlg-hint\" id=\"q-m\"></p>"), "buttons": [{"label": "Run", "value": "ok", "primary": True}, {"label": "Close", "value": None}], "validate": validate_2})
X.queryWindow = query_window
def run_sql(text):
    def map_x(x):
        return x.trim()
    stmts = String(text).split(regex(r";\s*(?=(?:insert|update|delete|select)\b)|;\s*$", "i")).map(map_x).filter(Boolean)
    msgs = []
    def each_st(st):
        out = X.sql(st)
        if typeof(out) == "string":
            msgs.push(out)
            return
        name = "Query"
        k = 1
        def any_x(x):
            return x.name == name + (k if k > 1 else "")
        while book.sheets.some(any_x):
            k += 1
        name = name + (k if k > 1 else "")
        ns = fixSheet(newSheet(name, Math.max(100, out.rows.length + 10), Math.max(26, out.head.length)))
        def each_h(h, c):
            ns.data[L(c) + 1] = h
            ns.styles[L(c) + 1] = {"bold": True, "bg": "#e0f2fe"}
        out.head.forEach(each_h)
        def each_row(row, i):
            def each_v(v, c):
                if v != "" and v != None:
                    ns.data[L(c) + (i + 2)] = String(v)
            return row.forEach(each_v)
        out.rows.forEach(each_row)
        ns.dr = {"h": 1, "f": 0, "cols": {}, "table": True}
        addSheet(ns, book.sheets.length)
        msgs.push("Made the sheet " + name + " with " + out.rows.length + " row" + ("" if out.rows.length == 1 else "s") + "!")
    stmts.forEach(each_st)
    if typeof(drawSheetTabs) == "function":
        drawSheetTabs()
    return msgs.join(" ")
X.runSql = run_sql
