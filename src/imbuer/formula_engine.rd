# radix: js strict
# formula_engine.js — the live Imbuer formula engine! Plain JavaScript, browsers run it as-is!
# Excel-style formulas: + - * / ^ & % and comparisons, strings, booleans,
# $absolute refs, ranges (A1:B5, A:A, 1:1), cross-sheet refs (Sheet2!A1,
# 'My Sheet'!A1:B2) and ~100 functions (math, stats, logic, text, lookup, date)!
# Errors behave like Excel (#DIV/0!, #VALUE!, #REF!, #NAME?, #N/A, #NUM!, #CIRC!)!
# The legacy API (computeFormula, evaluateSheet, getRangeValues, columnStats)
# is kept so older callers keep working!
def fn_root_puv0(root):
    # ---------- cell ids ----------
    def colToIndex(col):
        idx = 0
        up = String(col).toUpperCase()
        cfor let i = 0; i < up.length; i += 1:
            idx = idx * 26 + (up.charCodeAt(i) - 65 + 1)
        return idx - 1
    def indexToCol(idx):
        name = ""
        c = idx
        while c >= 0:
            name = String.fromCharCode(c % 26 + 65) + name
            c = Math.floor(c / 26) - 1
        return name
    def parseCellRef(ref):
        m = regex(r"^([A-Za-z]+)(\d+)$", "").exec(String(ref).trim())
        if not m:
            return None
        return {"col": colToIndex(m[1]), "row": parseInt(m[2], 10)}
    def cellId(col, row):
        return indexToCol(col) + String(row)
    # ---------- errors ----------
    class FErr:
        def constructor(code):
            this.code = code
        def toString():
            return this.code
    ERR = {"DIV0": FErr("#DIV/0!"), "VALUE": FErr("#VALUE!"), "REF": FErr("#REF!"), "NAME": FErr("#NAME?"), "NA": FErr("#N/A"), "NUM": FErr("#NUM!"), "CIRC": FErr("#CIRC!"), "PARSE": FErr("#ERROR!")}
    ERROR_CODES = {}
    for k in Object.keys(ERR):
        ERROR_CODES[ERR[k].code] = ERR[k]
    def isErr(v):
        return isinstance(v, FErr)
    def fail(e):
        raise e
    # ---------- literals typed into cells ----------
    DAY_MS = 86400000
    EPOCH = Date.UTC(1899, 11, 30)
    def dateToSerial(y, m, d):
        return Math.round((Date.UTC(y, m - 1, d) - EPOCH) / DAY_MS)
    def serialToDate(serial):
        return Date(EPOCH + Math.floor(serial) * DAY_MS)
    # Parses what a person typed: numbers, 12%, $1,234.50, TRUE, dates, 'text!
    def parseLiteral(raw):
        if raw == undefined or raw is null:
            return {"value": None}
        if typeof(raw) == "number":
            return {"value": raw}
        if typeof(raw) == "boolean":
            return {"value": raw}
        s = String(raw)
        if s == "":
            return {"value": None}
        if s[0] == "'":
            return {"value": s.slice(1), "fmt": "text"}
        t = s.trim()
        if regex(r"^[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?$", "").test(t):
            return {"value": parseFloat(t)}
        if regex(r"^[-+]?\d{1,3}(,\d{3})+(\.\d+)?$", "").test(t):
            return {"value": parseFloat(t.replace(regex(r",", "g"), "")), "fmt": "comma"}
        m = regex(r"^([-+]?)\$\s?(\d{1,3}(,\d{3})*|\d+)(\.\d+)?$", "").exec(t)
        if m:
            return {"value": parseFloat(m[1] + m[2].replace(regex(r",", "g"), "") + (m[4] or "")), "fmt": "currency"}
        m = regex(r"^([-+]?(\d+\.?\d*|\.\d+))\s?%$", "").exec(t)
        if m:
            return {"value": parseFloat(m[1]) / 100, "fmt": "percent"}
        up = t.toUpperCase()
        if up == "TRUE":
            return {"value": True}
        if up == "FALSE":
            return {"value": False}
        if ERROR_CODES[up]:
            return {"value": ERROR_CODES[up]}
        m = regex(r"^(\d{4})-(\d{1,2})-(\d{1,2})$", "").exec(t)
        if m and +m[2] >= 1 and +m[2] <= 12 and +m[3] >= 1 and +m[3] <= 31:
            return {"value": dateToSerial(+m[1], +m[2], +m[3]), "fmt": "date"}
        m = regex(r"^(\d{1,2})\/(\d{1,2})\/(\d{2}|\d{4})$", "").exec(t)
        if m and +m[1] >= 1 and +m[1] <= 12 and +m[2] >= 1 and +m[2] <= 31:
            y = 2000 + +m[3] if m[3].length == 2 else +m[3]
            return {"value": dateToSerial(y, +m[1], +m[2]), "fmt": "date"}
        m = regex(r"^(\d{1,2}):(\d{2})(:(\d{2}))?\s*([AaPp][Mm])?$", "").exec(t)
        if m and +m[2] < 60:
            h = +m[1]
            if m[5]:
                pm = regex(r"p", "i").test(m[5])
                if h == 12:
                    h = 0
                if pm:
                    h += 12
            if h < 24:
                return {"value": (h * 3600 + +m[2] * 60 + (+m[4] if m[4] else 0)) / 86400, "fmt": "time"}
        return {"value": s}
    # Keydown gel-orb text like "=Y=hello=Y=" starts with "=" but is text, not a formula!
    def isFormulaText(raw):
        if typeof(raw) != "string" or raw.length < 2 or raw[0] != "=":
            return False
        return not regex(r"^=[A-Z]{1,2}=", "").test(raw)
    SHEET_PFX = "(?:'((?:[^']|'')+)'|([A-Za-z_\\u00C0-\\uFFFF][\\w.\\u00C0-\\uFFFF]*))!"
    CELL = "(\\$?)([A-Za-z]{1,3})(\\$?)(\\d+)"
    RE_RANGE = RegExp("^(?:" + SHEET_PFX + ")?" + CELL + "(?::" + CELL + ")?")
    RE_COLS = RegExp("^(?:" + SHEET_PFX + ")?(\\$?)([A-Za-z]{1,3}):(\\$?)([A-Za-z]{1,3})(?![\\w(])")
    RE_ROWS = RegExp("^(?:" + SHEET_PFX + ")?(\\$?)(\\d+):(\\$?)(\\d+)")
    MAX_COL = 16383
    def tokenize(src):
        out = []
        i = 0
        def push(t, v, s, e, ref):
            out.push({"t": t, "v": v, "s": s, "e": e, "text": src.slice(s, e), "ref": ref})
        while i < src.length:
            ch = src[i]
            if regex(r"\s", "").test(ch):
                i += 1
                continue
            rest = src.slice(i)
            if ch == "\"":
                j = i + 1
                str = ""
                cfor ; ; :
                    if j >= src.length:
                        push("bad", None, i, src.length)
                        return out
                    if src[j] == "\"":
                        if src[j + 1] == "\"":
                            str += "\""
                            j += 2
                            continue
                        break
                    str += src[(j++)]
                push("str", str, i, j + 1)
                i = j + 1
                continue
            if ch == "#":
                const m = regex(r"^#(DIV\/0!|VALUE!|REF!|NAME\?|N\/A|NUM!|CIRC!|ERROR!|NULL!)", "i").exec(rest)
                if m:
                    push("err", m[0].toUpperCase(), i, i + m[0].length)
                    i += m[0].length
                    continue
            # References come first (they can start with digits or quotes)!
            let m = RE_ROWS.exec(rest)
            if m and (i == 0 or not regex(r"[\w.]", "").test(src[i - 1])):
                const sheet = m[1].replace(regex(r"''", "g"), "'") if m[1] != undefined else (m[2] if m[2] != undefined else None)
                const a = +m[4]
                const b = +m[6]
                if a >= 1 and b >= 1:
                    push("ref", None, i, i + m[0].length, {"sheet": sheet, "kind": "rows", "r0": Math.min(a, b), "r1": Math.max(a, b), "c0": 0, "c1": MAX_COL, "ar0": not not m[3], "ar1": not not m[5], "ac0": False, "ac1": False})
                    i += m[0].length
                    continue
            m = RE_COLS.exec(rest)
            if m and (i == 0 or not regex(r"[\w.]", "").test(src[i - 1])):
                const sheet = m[1].replace(regex(r"''", "g"), "'") if m[1] != undefined else (m[2] if m[2] != undefined else None)
                const a = colToIndex(m[4])
                const b = colToIndex(m[6])
                push("ref", None, i, i + m[0].length, {"sheet": sheet, "kind": "cols", "r0": 1, "r1": 1048576, "c0": Math.min(a, b), "c1": Math.max(a, b), "ar0": False, "ar1": False, "ac0": not not m[3], "ac1": not not m[5]})
                i += m[0].length
                continue
            m = RE_RANGE.exec(rest)
            if m and (i == 0 or not regex(r"[\w.]", "").test(src[i - 1])) and not regex(r"^[\w.(]", "").test(src.slice(i + m[0].length)):
                const sheet = m[1].replace(regex(r"''", "g"), "'") if m[1] != undefined else (m[2] if m[2] != undefined else None)
                c0 = colToIndex(m[4])
                r0 = +m[6]
                if c0 <= MAX_COL and r0 >= 1:
                    if m[8] != undefined:
                        c1 = colToIndex(m[8])
                        r1 = +m[10]
                        push("ref", None, i, i + m[0].length, {"sheet": sheet, "kind": "range", "r0": Math.min(r0, r1), "r1": Math.max(r0, r1), "c0": Math.min(c0, c1), "c1": Math.max(c0, c1), "ar0": not not m[5], "ac0": not not m[3], "ar1": not not m[9], "ac1": not not m[7]})
                    else:
                        push("ref", None, i, i + m[0].length, {"sheet": sheet, "kind": "cell", "r0": r0, "r1": r0, "c0": c0, "c1": c0, "ar0": not not m[5], "ac0": not not m[3], "ar1": not not m[5], "ac1": not not m[3]})
                    i += m[0].length
                    continue
            m = regex(r"^(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?", "").exec(rest)
            if m:
                push("num", parseFloat(m[0]), i, i + m[0].length)
                i += m[0].length
                continue
            m = regex(r"^[A-Za-z_][\w.]*", "").exec(rest)
            if m:
                push("ident", m[0].toUpperCase(), i, i + m[0].length)
                i += m[0].length
                continue
            two = rest.slice(0, 2)
            if two == "<>" or two == "<=" or two == ">=":
                push("op", two, i, i + 2)
                i += 2
                continue
            if "+-*/^&=<>%".indexOf(ch) >= 0:
                push("op", ch, i, i + 1)
                i += 1
                continue
            if ch == "(":
                push("lp", ch, i, i + 1)
                i += 1
                continue
            if ch == ")":
                push("rp", ch, i, i + 1)
                i += 1
                continue
            if ch == "," or ch == ";":
                push("comma", ch, i, i + 1)
                i += 1
                continue
            push("bad", ch, i, i + 1)
            i += 1
        return out
    class Parser:
        def constructor(toks):
            this.pos = 0
            this.toks = toks
        def peek():
            return this.toks[this.pos]
        def isOp(*ops):
            t = this.peek()
            return not not t and t.t == "op" and ops.indexOf(t.v) >= 0
        def parse():
            n = this.cmp()
            if this.pos != this.toks.length:
                fail(ERR.PARSE)
            return n
        def cmp():
            l = this.cat()
            while this.isOp("=", "<>", "<", ">", "<=", ">="):
                op = this.toks[(this.pos++)].v
                l = {"t": "bin", "op": op, "l": l, "r": this.cat()}
            return l
        def cat():
            l = this.add()
            while this.isOp("&"):
                this.pos += 1
                l = {"t": "bin", "op": "&", "l": l, "r": this.add()}
            return l
        def add():
            l = this.mul()
            while this.isOp("+", "-"):
                op = this.toks[(this.pos++)].v
                l = {"t": "bin", "op": op, "l": l, "r": this.mul()}
            return l
        def mul():
            l = this.pow()
            while this.isOp("*", "/"):
                op = this.toks[(this.pos++)].v
                l = {"t": "bin", "op": op, "l": l, "r": this.pow()}
            return l
        def pow():
            l = this.unary()
            while this.isOp("^"):
                this.pos += 1
                l = {"t": "bin", "op": "^", "l": l, "r": this.unary()}
            return l
        def unary():
            if this.isOp("-"):
                this.pos += 1
                return {"t": "neg", "v": this.unary()}
            if this.isOp("+"):
                this.pos += 1
                return this.unary()
            n = this.primary()
            while this.isOp("%"):
                this.pos += 1
                n = {"t": "pct", "v": n}
            return n
        def primary():
            t = this.toks[(this.pos++)]
            if not t:
                fail(ERR.PARSE)
            switch t.t:
                case "num":
                    return {"t": "num", "v": t.v}
                case "str":
                    return {"t": "str", "v": t.v}
                case "err":
                    return {"t": "err", "v": ERROR_CODES[t.v] or ERR.PARSE}
                case "ref":
                    return {"t": "ref", "ref": t.ref}
                case "lp":
                    block:
                        n = this.cmp()
                        c = this.toks[(this.pos++)]
                        if not c or c.t != "rp":
                            fail(ERR.PARSE)
                        return n
                case "ident":
                    block:
                        nx = this.peek()
                        if nx and nx.t == "lp":
                            this.pos += 1
                            args = []
                            close = this.peek()
                            if close and close.t == "rp":
                                this.pos += 1
                                return {"t": "fn", "name": t.v, "args": args}
                            cfor ; ; :
                                p = this.peek()
                                if p and (p.t == "comma" or p.t == "rp"):
                                    args.push({"t": "empty"})
                                else:
                                    args.push(this.cmp())
                                d = this.toks[(this.pos++)]
                                if not d:
                                    fail(ERR.PARSE)
                                if d.t == "rp":
                                    break
                                if d.t != "comma":
                                    fail(ERR.PARSE)
                            return {"t": "fn", "name": t.v, "args": args}
                        if t.v == "TRUE":
                            return {"t": "bool", "v": True}
                        if t.v == "FALSE":
                            return {"t": "bool", "v": False}
                        return {"t": "name", "v": t.v}
            return fail(ERR.PARSE)
    parseCache = Map()
    def parseFormula(src):
        hit = parseCache.get(src)
        if hit:
            return hit
        let res
        try:
            toks = tokenize(src)
            def any_t(t):
                return t.t == "bad"
            if toks.some(any_t):
                res = ERR.PARSE
            else:
                res = Parser(toks).parse()
        except Exception as e:
            res = e if isErr(e) else ERR.PARSE
        if parseCache.size > 5000:
            parseCache.clear()
        parseCache.set(src, res)
        return res
    def isRange(v):
        return not not v and v.ref == True and Array.isArray(v.m)
    class Ctx:
        def constructor(sheets):
            this.cache = Map()
            this.visiting = Set()
            this.hints = []
            this.sheets = sheets
            cfor let i = 0; i < sheets.length; i += 1:
                this.hints.push({})
        def sheetIndex(name, cur):
            if name is null:
                return cur
            low = name.toLowerCase()
            cfor let i = 0; i < this.sheets.length; i += 1:
                if this.sheets[i].name.toLowerCase() == low:
                    return i
            return -1
        def cell(si, r, c):
            id = cellId(c, r)
            key = si + "|" + id
            if this.cache.has(key):
                return this.cache.get(key)
            raw = this.sheets[si].data[id]
            let val
            if raw == undefined or raw is null or raw == "":
                val = None
            elif isFormulaText(raw):
                if this.visiting.has(key):
                    return ERR.CIRC
                this.visiting.add(key)
                node = parseFormula(raw.slice(1))
                try:
                    if isErr(node):
                        val = node
                    else:
                        val = this.evalNode(node, si)
                        if isRange(val):
                            val = implicit(val)
                        if val is null:
                            val = 0
                        hint = dateHint(node)
                        if hint:
                            this.hints[si][id] = hint
                except Exception as e:
                    val = e if isErr(e) else ERR.VALUE
                this.visiting.delete(key)
                if typeof(val) == "number" and not isFinite(val):
                    val = ERR.NUM
            else:
                val = parseLiteral(raw).value
            this.cache.set(key, val)
            return val
        def evalNode(n, si):
            switch n.t:
                case "num", "str", "bool":
                    return n.v
                case "err":
                    return fail(n.v)
                case "empty":
                    return None
                case "name":
                    return fail(ERR.NAME)
                case "ref":
                    block:
                        tsi = this.sheetIndex(n.ref.sheet, si)
                        if tsi < 0:
                            return fail(ERR.REF)
                        sh = this.sheets[tsi]
                        if n.ref.kind == "cell":
                            v = this.cell(tsi, n.ref.r0, n.ref.c0)
                            return v
                        maxR = Math.min(n.ref.r1, Math.max(sh.rows or 0, maxRowOf(sh)))
                        maxC = Math.min(n.ref.c1, Math.max((sh.cols or 0) - 1, maxColOf(sh)))
                        m = []
                        cfor let r = n.ref.r0; r <= maxR; r += 1:
                            row = []
                            cfor let c = n.ref.c0; c <= maxC; c += 1:
                                row.push(this.cell(tsi, r, c))
                            m.push(row)
                        return {"m": m, "ref": True}
                case "neg":
                    return -toNum(this.scalar(n.v, si))
                case "pct":
                    return toNum(this.scalar(n.v, si)) / 100
                case "bin":
                    return this.bin(n.op, n.l, n.r, si)
                case "fn":
                    block:
                        f = FN[n.name]
                        if not f:
                            return fail(ERR.NAME)
                        return f.run(n.args, this, si)
        def scalar(n, si):
            v = this.evalNode(n, si)
            if isRange(v):
                v = implicit(v)
            if isErr(v):
                fail(v)
            return v
        def bin(op, ln, rn, si):
            l = this.scalar(ln, si)
            r = this.scalar(rn, si)
            switch op:
                case "+":
                    return toNum(l) + toNum(r)
                case "-":
                    return toNum(l) - toNum(r)
                case "*":
                    return toNum(l) * toNum(r)
                case "/":
                    block:
                        d = toNum(r)
                        if d == 0:
                            fail(ERR.DIV0)
                        return toNum(l) / d
                case "^":
                    block:
                        v = Math.pow(toNum(l), toNum(r))
                        if not isFinite(v):
                            fail(ERR.NUM)
                        return v
                case "&":
                    return toStr(l) + toStr(r)
                default:
                    block:
                        c = compare(l, r)
                        switch op:
                            case "=":
                                return c == 0
                            case "<>":
                                return c != 0
                            case "<":
                                return c < 0
                            case ">":
                                return c > 0
                            case "<=":
                                return c <= 0
                            case ">=":
                                return c >= 0
            return fail(ERR.VALUE)
    def maxRowOf(sh):
        max = 0
        for k in Object.keys(sh.data):
            m = regex(r"\d+$", "").exec(k)
            if m and +m[0] > max:
                max = +m[0]
        return max
    def maxColOf(sh):
        max = 0
        for k in Object.keys(sh.data):
            m = regex(r"^[A-Z]+", "").exec(k)
            if m:
                c = colToIndex(m[0])
                if c > max:
                    max = c
        return max
    def implicit(r):
        if r.m.length == 0 or r.m[0].length == 0:
            return None
        return r.m[0][0]
    def dateHint(n):
        if n.t != "fn":
            return None
        if n.name == "NOW":
            return "datetime"
        if ["TODAY", "DATE", "EDATE", "EOMONTH", "WORKDAY", "DATEVALUE"].indexOf(n.name) >= 0:
            return "date"
        if n.name == "TIME":
            return "time"
        return None
    # ---------- coercion ----------
    def toNum(v):
        if typeof(v) == "number":
            return v
        if v is null or v == undefined:
            return 0
        if typeof(v) == "boolean":
            return 1 if v else 0
        if isErr(v):
            return fail(v)
        s = String(v).trim()
        if s == "":
            return 0
        lit = parseLiteral(s)
        if typeof(lit.value) == "number":
            return lit.value
        return fail(ERR.VALUE)
    def toStr(v):
        if v is null or v == undefined:
            return ""
        if typeof(v) == "boolean":
            return "TRUE" if v else "FALSE"
        if typeof(v) == "number":
            return numText(v)
        if isErr(v):
            return fail(v)
        return String(v)
    def numText(n):
        if Number.isInteger(n):
            return String(n)
        return String(parseFloat(n.toPrecision(15)))
    def toBool(v):
        if typeof(v) == "boolean":
            return v
        if typeof(v) == "number":
            return v != 0
        if v is null or v == undefined:
            return False
        if isErr(v):
            return fail(v)
        s = String(v).toUpperCase()
        if s == "TRUE":
            return True
        if s == "FALSE":
            return False
        return fail(ERR.VALUE)
    def typeRank(v):
        if typeof(v) == "number" or v is null:
            return 0
        if typeof(v) == "string":
            return 1
        return 2
    def compare(a, b):
        if a is null and typeof(b) == "string":
            a = ""
        if b is null and typeof(a) == "string":
            b = ""
        if a is null and typeof(b) == "boolean":
            a = False
        if b is null and typeof(a) == "boolean":
            b = False
        ra = typeRank(a)
        rb = typeRank(b)
        if ra != rb:
            return ra - rb
        if ra == 0:
            const x = 0 if a is null else a
            const y = 0 if b is null else b
            return 0 if x == y else (-1 if x < y else 1)
        if ra == 1:
            const x = a.toLowerCase()
            const y = b.toLowerCase()
            return 0 if x == y else (-1 if x < y else 1)
        return 0 if a == b else (1 if a else -1)
    FN = {}
    def def_(names, cat, sig, desc, run):
        for n in names.split(" "):
            FN[n] = {"run": run, "cat": cat, "sig": sig.replace(regex(r"^\w[\w.]*", ""), n), "desc": desc}
    # Every value an argument holds, flattened (ranges keep their blanks as null)!
    def each(args, ctx, si, cb):
        for a in args:
            if a.t == "empty":
                continue
            v = ctx.evalNode(a, si)
            if isRange(v):
                for row in v.m:
                    for x in row:
                        cb(x, True)
            else:
                cb(v, a.t == "ref")
    def nums(args, ctx, si):
        out = []
        def each_fn_v(v, fromRef):
            if isErr(v):
                fail(v)
            if typeof(v) == "number":
                out.push(v)
            elif not fromRef and v is not null:
                out.push(toNum(v))
        each(args, ctx, si, each_fn_v)
        return out
    def arg(args, i, ctx, si, dflt):
        a = args[i]
        if not a or a.t == "empty":
            if dflt == undefined:
                fail(ERR.VALUE)
            return dflt
        return ctx.scalar(a, si)
    def argNum(args, i, ctx, si, dflt):
        return toNum(arg(args, i, ctx, si, dflt))
    def argStr(args, i, ctx, si, dflt):
        return toStr(arg(args, i, ctx, si, dflt))
    def matrix(args, i, ctx, si):
        a = args[i]
        if not a:
            return fail(ERR.VALUE)
        v = ctx.evalNode(a, si)
        if isRange(v):
            return v.m
        return [[v]]
    def flatM(m):
        o = []
        for r in m:
            for x in r:
                o.push(x)
        return o
    def need(args, min, max=255):
        if args.length < min or args.length > max:
            fail(ERR.VALUE)
    # Criteria like ">5", "<>x", "app*", 10 for the *IF functions!
    def criterion(c):
        if typeof(c) == "number" or typeof(c) == "boolean":
            def fn_v(v):
                return compare(None if v is null else v, c) == 0 and v is not null
            return fn_v
        s = toStr(c)
        m = regex(r"^(<=|>=|<>|<|>|=)?([\s\S]*)$", "").exec(s)
        op = m[1] or "="
        rhsRaw = m[2]
        lit = parseLiteral(rhsRaw)
        rhsNum = lit.value if typeof(lit.value) == "number" else None
        wild = regex(r"[*?]", "").test(rhsRaw)
        re = RegExp("^" + rhsRaw.replace(regex(r"[.+^${}()|[\]\\]", "g"), "\\$&").replace(regex(r"\*", "g"), "[\\s\\S]*").replace(regex(r"\?", "g"), ".") + "$", "i") if wild else None
        def fn_v_2(v):
            if isErr(v):
                return False
            if op == "=" or op == "<>":
                let eq
                if rhsRaw == "":
                    eq = v is null or v == ""
                elif rhsNum is not null:
                    eq = v == rhsNum if typeof(v) == "number" else typeof(v) == "string" and parseLiteral(v).value == rhsNum
                elif re:
                    eq = typeof(v) == "string" and re.test(v)
                else:
                    eq = v is not null and toStrSafe(v).toLowerCase() == rhsRaw.toLowerCase()
                return eq if op == "=" else not eq
            if rhsNum is not null:
                if typeof(v) != "number":
                    return False
                return v < rhsNum if op == "<" else (v > rhsNum if op == ">" else (v <= rhsNum if op == "<=" else v >= rhsNum))
            if typeof(v) != "string":
                return False
            cmp = compare(v, rhsRaw)
            return cmp < 0 if op == "<" else (cmp > 0 if op == ">" else (cmp <= 0 if op == "<=" else cmp >= 0))
        return fn_v_2
    def toStrSafe(v):
        try:
            return toStr(v)
        except Exception as e:
            return ""
    def ifsCollect(args, start, ctx, si, shape):
        # Pairs of (range, criterion) from `start`; returns a mask over the flattened shape!
        mask = None
        cfor let i = start; i + 1 < args.length; i += 2:
            m = matrix(args, i, ctx, si)
            if shape and (m.length != shape.length or (m[0] or []).length != (shape[0] or []).length):
                fail(ERR.VALUE)
            const test = criterion(arg(args, i + 1, ctx, si, ""))
            flat = flatM(m)
            if not mask:
                def map_2():
                    return True
                mask = flat.map(map_2)
            def each_v(v, k):
                if not test(v):
                    mask[k] = False
            flat.forEach(each_v)
        return mask or []
    def roundTo(n, d, mode):
        f = Math.pow(10, d)
        x = n * f
        let r
        if mode == "round":
            r = Math.sign(x) * Math.round(Math.abs(x) + 1e-9)
        elif mode == "up":
            r = Math.sign(x) * Math.ceil(Math.abs(x) - 1e-9)
        else:
            r = Math.sign(x) * Math.floor(Math.abs(x) + 1e-9)
        return r / f
    def variance(xs, sample):
        n = xs.length
        if n < (2 if sample else 1):
            fail(ERR.DIV0)
        def reduce_a(a, b):
            return a + b
        mean = xs.reduce(reduce_a, 0) / n
        def reduce_a_2(a, b):
            return a + (b - mean) * (b - mean)
        return xs.reduce(reduce_a_2, 0) / (n - 1 if sample else n)
    # ---------- functions: math ----------
    def def_fn_a(a, c, s):
        def reduce_x(x, y):
            return x + y
        return nums(a, c, s).reduce(reduce_x, 0)
    def_("SUM", "Math", "SUM(number1, [number2], ...)", "Adds all the numbers!", def_fn_a)
    def def_fn_a_2(a, c, s):
        def reduce_x_2(x, y):
            return x * y
        return nums(a, c, s).reduce(reduce_x_2, 1)
    def_("PRODUCT", "Math", "PRODUCT(number1, [number2], ...)", "Multiplies all the numbers!", def_fn_a_2)
    def def_fn_a_3(a, c, s):
        def map_3(_, i):
            return flatM(matrix(a, i, c, s))
        ms = a.map(map_3)
        n = ms[0].length
        def any_m(m):
            return m.length != n
        if ms.some(any_m):
            fail(ERR.VALUE)
        tot = 0
        cfor let i = 0; i < n; i += 1:
            p = 1
            for m in ms:
                p *= m[i] if typeof(m[i]) == "number" else 0
            tot += p
        return tot
    def_("SUMPRODUCT", "Math", "SUMPRODUCT(array1, [array2], ...)", "Multiplies matching items and adds the products!", def_fn_a_3)
    def def_fn_a_4(a, c, s):
        need(a, 2, 3)
        rng = flatM(matrix(a, 0, c, s))
        sum = flatM(matrix(a, 2, c, s)) if a[2] else rng
        test = criterion(arg(a, 1, c, s, ""))
        t = 0
        def each_v_2(v, i):
            if test(v) and typeof(sum[i]) == "number":
                t += sum[i]
        rng.forEach(each_v_2)
        return t
    def_("SUMIF", "Math", "SUMIF(range, criteria, [sum_range])", "Adds the cells that meet a condition!", def_fn_a_4)
    def def_fn_a_5(a, c, s):
        shape = matrix(a, 0, c, s)
        vals = flatM(shape)
        mask = ifsCollect(a, 1, c, s, shape)
        def reduce_t(t, v, i):
            return t + (v if mask[i] and typeof(v) == "number" else 0)
        return vals.reduce(reduce_t, 0)
    def_("SUMIFS", "Math", "SUMIFS(sum_range, criteria_range1, criteria1, ...)", "Adds the cells that meet every condition!", def_fn_a_5)
    def def_fn_a_6(a, c, s):
        return Math.abs(argNum(a, 0, c, s))
    def_("ABS", "Math", "ABS(number)", "The number without its sign!", def_fn_a_6)
    def def_fn_a_7(a, c, s):
        return roundTo(argNum(a, 0, c, s), argNum(a, 1, c, s, 0), "round")
    def_("ROUND", "Math", "ROUND(number, digits)", "Rounds to a number of digits!", def_fn_a_7)
    def def_fn_a_8(a, c, s):
        return roundTo(argNum(a, 0, c, s), argNum(a, 1, c, s, 0), "up")
    def_("ROUNDUP", "Math", "ROUNDUP(number, digits)", "Rounds away from zero!", def_fn_a_8)
    def def_fn_a_9(a, c, s):
        return roundTo(argNum(a, 0, c, s), argNum(a, 1, c, s, 0), "down")
    def_("ROUNDDOWN", "Math", "ROUNDDOWN(number, digits)", "Rounds toward zero!", def_fn_a_9)
    def def_fn_a_10(a, c, s):
        return Math.floor(argNum(a, 0, c, s))
    def_("INT", "Math", "INT(number)", "Rounds down to the nearest whole number!", def_fn_a_10)
    def def_fn_a_11(a, c, s):
        return roundTo(argNum(a, 0, c, s), argNum(a, 1, c, s, 0), "down")
    def_("TRUNC", "Math", "TRUNC(number, [digits])", "Cuts off the decimal part!", def_fn_a_11)
    def def_fn_a_12(a, c, s):
        n = argNum(a, 0, c, s)
        d = argNum(a, 1, c, s)
        if d == 0:
            fail(ERR.DIV0)
        return n - d * Math.floor(n / d)
    def_("MOD", "Math", "MOD(number, divisor)", "The remainder after dividing!", def_fn_a_12)
    def def_fn_a_13(a, c, s):
        return Math.pow(argNum(a, 0, c, s), argNum(a, 1, c, s))
    def_("POWER", "Math", "POWER(number, power)", "Raises a number to a power!", def_fn_a_13)
    def def_fn_a_14(a, c, s):
        n = argNum(a, 0, c, s)
        if n < 0:
            fail(ERR.NUM)
        return Math.sqrt(n)
    def_("SQRT", "Math", "SQRT(number)", "The square root!", def_fn_a_14)
    def def_fn_a_15(a, c, s):
        return Math.exp(argNum(a, 0, c, s))
    def_("EXP", "Math", "EXP(number)", "e raised to a power!", def_fn_a_15)
    def def_fn_a_16(a, c, s):
        n = argNum(a, 0, c, s)
        if n <= 0:
            fail(ERR.NUM)
        return Math.log(n)
    def_("LN", "Math", "LN(number)", "The natural logarithm!", def_fn_a_16)
    def def_fn_a_17(a, c, s):
        n = argNum(a, 0, c, s)
        b = argNum(a, 1, c, s, 10)
        if n <= 0 or b <= 0 or b == 1:
            fail(ERR.NUM)
        return Math.log(n) / Math.log(b)
    def_("LOG", "Math", "LOG(number, [base])", "The logarithm in a base (10 by default)!", def_fn_a_17)
    def def_fn_a_18(a, c, s):
        n = argNum(a, 0, c, s)
        if n <= 0:
            fail(ERR.NUM)
        return Math.log10(n)
    def_("LOG10", "Math", "LOG10(number)", "The base-10 logarithm!", def_fn_a_18)
    def def_fn():
        return Math.PI
    def_("PI", "Math", "PI()", "The number pi!", def_fn)
    def def_fn_2():
        return Math.random()
    def_("RAND", "Math", "RAND()", "A random number from 0 to 1!", def_fn_2)
    def def_fn_a_19(a, c, s):
        lo = Math.ceil(argNum(a, 0, c, s))
        hi = Math.floor(argNum(a, 1, c, s))
        if hi < lo:
            fail(ERR.NUM)
        return lo + Math.floor(Math.random() * (hi - lo + 1))
    def_("RANDBETWEEN", "Math", "RANDBETWEEN(bottom, top)", "A random whole number between two numbers!", def_fn_a_19)
    def def_fn_a_20(a, c, s):
        n = argNum(a, 0, c, s)
        m = argNum(a, 1, c, s, 1)
        return 0 if m == 0 else Math.ceil(n / m - 1e-12) * m
    def_("CEILING", "Math", "CEILING(number, [significance])", "Rounds up to a multiple!", def_fn_a_20)
    def def_fn_a_21(a, c, s):
        n = argNum(a, 0, c, s)
        m = argNum(a, 1, c, s, 1)
        if m == 0:
            fail(ERR.DIV0)
        return Math.floor(n / m + 1e-12) * m
    def_("FLOOR", "Math", "FLOOR(number, [significance])", "Rounds down to a multiple!", def_fn_a_21)
    def def_fn_a_22(a, c, s):
        n = argNum(a, 0, c, s)
        m = argNum(a, 1, c, s)
        return 0 if m == 0 else Math.round(n / m) * m
    def_("MROUND", "Math", "MROUND(number, multiple)", "Rounds to the nearest multiple!", def_fn_a_22)
    def def_fn_a_23(a, c, s):
        return Math.sign(argNum(a, 0, c, s))
    def_("SIGN", "Math", "SIGN(number)", "1, 0 or -1 depending on the sign!", def_fn_a_23)
    def def_fn_a_24(a, c, s):
        n = Math.floor(argNum(a, 0, c, s))
        if n < 0:
            fail(ERR.NUM)
        f = 1
        cfor let i = 2; i <= n; i += 1:
            f *= i
        return f
    def_("FACT", "Math", "FACT(number)", "The factorial!", def_fn_a_24)
    def def_fn_a_25(a, c, s):
        def g(x, y):
            return g(y, x % y) if y else x
        def map_x(x):
            return Math.floor(Math.abs(x))
        def reduce_x_3(x, y):
            return g(x, y)
        return nums(a, c, s).map(map_x).reduce(reduce_x_3, 0)
    def_("GCD", "Math", "GCD(number1, [number2], ...)", "The greatest common divisor!", def_fn_a_25)
    def def_fn_a_26(a, c, s):
        def g(x, y):
            return g(y, x % y) if y else x
        def map_x_2(x):
            return Math.floor(Math.abs(x))
        def reduce_x_4(x, y):
            return x * y / g(x, y) if x and y else 0
        return nums(a, c, s).map(map_x_2).reduce(reduce_x_4, 1)
    def_("LCM", "Math", "LCM(number1, [number2], ...)", "The least common multiple!", def_fn_a_26)
    def def_fn_a_27(a, c, s):
        n = argNum(a, 0, c, s)
        v = Math.ceil(Math.abs(n) / 2) * 2
        return -v if n < 0 else v
    def_("EVEN", "Math", "EVEN(number)", "Rounds up to the next even number!", def_fn_a_27)
    def def_fn_a_28(a, c, s):
        n = argNum(a, 0, c, s)
        v = Math.ceil(Math.abs(n))
        if v % 2 == 0:
            v += 1
        return -v if n < 0 else v
    def_("ODD", "Math", "ODD(number)", "Rounds up to the next odd number!", def_fn_a_28)
    def def_fn_a_29(a, c, s):
        return argNum(a, 0, c, s) * 180 / Math.PI
    def_("DEGREES", "Math", "DEGREES(angle)", "Radians to degrees!", def_fn_a_29)
    def def_fn_a_30(a, c, s):
        return argNum(a, 0, c, s) * Math.PI / 180
    def_("RADIANS", "Math", "RADIANS(angle)", "Degrees to radians!", def_fn_a_30)
    def def_fn_a_31(a, c, s):
        return Math.sin(argNum(a, 0, c, s))
    def_("SIN", "Math", "SIN(angle)", "The sine of an angle in radians!", def_fn_a_31)
    def def_fn_a_32(a, c, s):
        return Math.cos(argNum(a, 0, c, s))
    def_("COS", "Math", "COS(angle)", "The cosine of an angle in radians!", def_fn_a_32)
    def def_fn_a_33(a, c, s):
        return Math.tan(argNum(a, 0, c, s))
    def_("TAN", "Math", "TAN(angle)", "The tangent of an angle in radians!", def_fn_a_33)
    # ---------- functions: statistics ----------
    def def_fn_a_34(a, c, s):
        xs = nums(a, c, s)
        if not xs.length:
            fail(ERR.DIV0)
        def reduce_x_5(x, y):
            return x + y
        return xs.reduce(reduce_x_5, 0) / xs.length
    def_("AVERAGE AVG", "Statistical", "AVERAGE(number1, [number2], ...)", "The average (mean)!", def_fn_a_34)
    def def_fn_a_35(a, c, s):
        rng = flatM(matrix(a, 0, c, s))
        av = flatM(matrix(a, 2, c, s)) if a[2] else rng
        test = criterion(arg(a, 1, c, s, ""))
        t = 0
        n = 0
        def each_v_3(v, i):
            if test(v) and typeof(av[i]) == "number":
                t += av[i]
                n += 1
        rng.forEach(each_v_3)
        if not n:
            fail(ERR.DIV0)
        return t / n
    def_("AVERAGEIF", "Statistical", "AVERAGEIF(range, criteria, [average_range])", "The average of cells that meet a condition!", def_fn_a_35)
    def def_fn_a_36(a, c, s):
        shape = matrix(a, 0, c, s)
        vals = flatM(shape)
        mask = ifsCollect(a, 1, c, s, shape)
        t = 0
        n = 0
        def each_v_4(v, i):
            if mask[i] and typeof(v) == "number":
                t += v
                n += 1
        vals.forEach(each_v_4)
        if not n:
            fail(ERR.DIV0)
        return t / n
    def_("AVERAGEIFS", "Statistical", "AVERAGEIFS(average_range, criteria_range1, criteria1, ...)", "The average of cells that meet every condition!", def_fn_a_36)
    def def_fn_a_37(a, c, s):
        def compare_x(x, y):
            return x - y
        xs = nums(a, c, s).sort(compare_x)
        if not xs.length:
            fail(ERR.NUM)
        h = Math.floor(xs.length / 2)
        return xs[h] if xs.length % 2 else (xs[h - 1] + xs[h]) / 2
    def_("MEDIAN", "Statistical", "MEDIAN(number1, [number2], ...)", "The middle number!", def_fn_a_37)
    def def_fn_a_38(a, c, s):
        xs = nums(a, c, s)
        cnt = Map()
        best = None
        bn = 1
        for x in xs:
            const k = (cnt.get(x) or 0) + 1
            cnt.set(x, k)
            if k > bn:
                bn = k
                best = x
        if best is null:
            fail(ERR.NA)
        return best
    def_("MODE", "Statistical", "MODE(number1, [number2], ...)", "The most common number!", def_fn_a_38)
    def def_fn_a_39(a, c, s):
        xs = nums(a, c, s)
        return Math.min(*xs) if xs.length else 0
    def_("MIN", "Statistical", "MIN(number1, [number2], ...)", "The smallest number!", def_fn_a_39)
    def def_fn_a_40(a, c, s):
        xs = nums(a, c, s)
        return Math.max(*xs) if xs.length else 0
    def_("MAX", "Statistical", "MAX(number1, [number2], ...)", "The largest number!", def_fn_a_40)
    def def_fn_a_41(a, c, s):
        shape = matrix(a, 0, c, s)
        mask = ifsCollect(a, 1, c, s, shape)
        def keep_v(v, i):
            return mask[i] and typeof(v) == "number"
        xs = flatM(shape).filter(keep_v)
        return Math.min(*xs) if xs.length else 0
    def_("MINIFS", "Statistical", "MINIFS(min_range, criteria_range1, criteria1, ...)", "The smallest number that meets every condition!", def_fn_a_41)
    def def_fn_a_42(a, c, s):
        shape = matrix(a, 0, c, s)
        mask = ifsCollect(a, 1, c, s, shape)
        def keep_v_2(v, i):
            return mask[i] and typeof(v) == "number"
        xs = flatM(shape).filter(keep_v_2)
        return Math.max(*xs) if xs.length else 0
    def_("MAXIFS", "Statistical", "MAXIFS(max_range, criteria_range1, criteria1, ...)", "The largest number that meets every condition!", def_fn_a_42)
    def def_fn_a_43(a, c, s):
        n = 0
        def each_fn_v_2(v, fromRef):
            if typeof(v) == "number":
                n += 1
            elif not fromRef and v is not null and not isErr(v) and typeof(parseLiteral(v).value) == "number":
                n += 1
        each(a, c, s, each_fn_v_2)
        return n
    def_("COUNT", "Statistical", "COUNT(value1, [value2], ...)", "Counts the cells that hold numbers!", def_fn_a_43)
    def def_fn_a_44(a, c, s):
        n = 0
        def each_fn_v_3(v):
            if v is not null and v != "":
                n += 1
        each(a, c, s, each_fn_v_3)
        return n
    def_("COUNTA", "Statistical", "COUNTA(value1, [value2], ...)", "Counts the cells that are not empty!", def_fn_a_44)
    def def_fn_a_45(a, c, s):
        def keep_v_3(v):
            return v is null or v == ""
        return flatM(matrix(a, 0, c, s)).filter(keep_v_3).length
    def_("COUNTBLANK", "Statistical", "COUNTBLANK(range)", "Counts the empty cells!", def_fn_a_45)
    def def_fn_a_46(a, c, s):
        need(a, 2, 2)
        test = criterion(arg(a, 1, c, s, ""))
        return flatM(matrix(a, 0, c, s)).filter(test).length
    def_("COUNTIF", "Statistical", "COUNTIF(range, criteria)", "Counts the cells that meet a condition!", def_fn_a_46)
    def def_fn_a_47(a, c, s):
        return ifsCollect(a, 0, c, s, None).filter(Boolean).length
    def_("COUNTIFS", "Statistical", "COUNTIFS(criteria_range1, criteria1, ...)", "Counts the cells that meet every condition!", def_fn_a_47)
    def def_fn_a_48(a, c, s):
        return Math.sqrt(variance(nums(a, c, s), True))
    def_("STDEV STDEV.S", "Statistical", "STDEV(number1, [number2], ...)", "Standard deviation of a sample!", def_fn_a_48)
    def def_fn_a_49(a, c, s):
        return Math.sqrt(variance(nums(a, c, s), False))
    def_("STDEV.P STDEVP", "Statistical", "STDEV.P(number1, [number2], ...)", "Standard deviation of a whole population!", def_fn_a_49)
    def def_fn_a_50(a, c, s):
        return variance(nums(a, c, s), True)
    def_("VAR VAR.S", "Statistical", "VAR(number1, [number2], ...)", "Variance of a sample!", def_fn_a_50)
    def def_fn_a_51(a, c, s):
        return variance(nums(a, c, s), False)
    def_("VAR.P VARP", "Statistical", "VAR.P(number1, [number2], ...)", "Variance of a whole population!", def_fn_a_51)
    def def_fn_a_52(a, c, s):
        def keep_v_4(v):
            return typeof(v) == "number"
        def compare_x_2(x, y):
            return y - x
        xs = flatM(matrix(a, 0, c, s)).filter(keep_v_4).sort(compare_x_2)
        const k = Math.floor(argNum(a, 1, c, s))
        if k < 1 or k > xs.length:
            fail(ERR.NUM)
        return xs[k - 1]
    def_("LARGE", "Statistical", "LARGE(array, k)", "The k-th largest number!", def_fn_a_52)
    def def_fn_a_53(a, c, s):
        def keep_v_5(v):
            return typeof(v) == "number"
        def compare_x_3(x, y):
            return x - y
        xs = flatM(matrix(a, 0, c, s)).filter(keep_v_5).sort(compare_x_3)
        const k = Math.floor(argNum(a, 1, c, s))
        if k < 1 or k > xs.length:
            fail(ERR.NUM)
        return xs[k - 1]
    def_("SMALL", "Statistical", "SMALL(array, k)", "The k-th smallest number!", def_fn_a_53)
    def def_fn_a_54(a, c, s):
        n = argNum(a, 0, c, s)
        def keep_v_6(v):
            return typeof(v) == "number"
        xs = flatM(matrix(a, 1, c, s)).filter(keep_v_6)
        asc = argNum(a, 2, c, s, 0) != 0
        if xs.indexOf(n) < 0:
            fail(ERR.NA)
        def keep_x(x):
            return x < n if asc else x > n
        return 1 + xs.filter(keep_x).length
    def_("RANK RANK.EQ", "Statistical", "RANK(number, ref, [order])", "The rank of a number in a list!", def_fn_a_54)
    def def_fn_a_55(a, c, s):
        x = flatM(matrix(a, 0, c, s))
        y = flatM(matrix(a, 1, c, s))
        if x.length != y.length:
            fail(ERR.NA)
        px = []
        py = []
        def each_v_5(v, i):
            if typeof(v) == "number" and typeof(y[i]) == "number":
                px.push(v)
                py.push(y[i])
        x.forEach(each_v_5)
        if px.length < 2:
            fail(ERR.DIV0)
        def reduce_p(p, q):
            return p + q
        def reduce_p_2(p, q):
            return p + q
        mx = px.reduce(reduce_p, 0) / px.length
        my = py.reduce(reduce_p_2, 0) / py.length
        sxy = 0
        sxx = 0
        syy = 0
        def each_v_6(v, i):
            sxy += (v - mx) * (py[i] - my)
            sxx += (v - mx) ** 2
            syy += (py[i] - my) ** 2
        px.forEach(each_v_6)
        if not sxx or not syy:
            fail(ERR.DIV0)
        return sxy / Math.sqrt(sxx * syy)
    def_("CORREL", "Statistical", "CORREL(array1, array2)", "How closely two lists move together (-1 to 1)!", def_fn_a_55)
    # ---------- functions: logic ----------
    def def_fn_a_56(a, c, s):
        need(a, 1, 3)
        t = toBool(arg(a, 0, c, s))
        if t:
            return c.scalar(a[1], s) if a[1] and a[1].t != "empty" else (0 if a[1] else True)
        return (0 if a[2].t == "empty" else c.scalar(a[2], s)) if a.length > 2 else False
    def_("IF", "Logical", "IF(test, value_if_true, [value_if_false])", "Picks a value depending on a test!", def_fn_a_56)
    def def_fn_a_57(a, c, s):
        cfor let i = 0; i + 1 < a.length; i += 2:
            if toBool(arg(a, i, c, s)):
                return c.scalar(a[i + 1], s)
        return fail(ERR.NA)
    def_("IFS", "Logical", "IFS(test1, value1, [test2, value2], ...)", "The value for the first test that is TRUE!", def_fn_a_57)
    def def_fn_a_58(a, c, s):
        try:
            return c.scalar(a[0], s)
        except Exception as e:
            if isErr(e):
                return arg(a, 1, c, s, "")
            raise e
    def_("IFERROR", "Logical", "IFERROR(value, value_if_error)", "A fallback when something errors!", def_fn_a_58)
    def def_fn_a_59(a, c, s):
        try:
            return c.scalar(a[0], s)
        except Exception as e:
            if e == ERR.NA:
                return arg(a, 1, c, s, "")
            raise e
    def_("IFNA", "Logical", "IFNA(value, value_if_na)", "A fallback for #N/A!", def_fn_a_59)
    def def_fn_a_60(a, c, s):
        r = True
        any = False
        def each_fn_v_4(v):
            if v is null:
                return
            any = True
            if not toBool(v):
                r = False
        each(a, c, s, each_fn_v_4)
        if not any:
            fail(ERR.VALUE)
        return r
    def_("AND", "Logical", "AND(logical1, [logical2], ...)", "TRUE when everything is TRUE!", def_fn_a_60)
    def def_fn_a_61(a, c, s):
        r = False
        any = False
        def each_fn_v_5(v):
            if v is null:
                return
            any = True
            if toBool(v):
                r = True
        each(a, c, s, each_fn_v_5)
        if not any:
            fail(ERR.VALUE)
        return r
    def_("OR", "Logical", "OR(logical1, [logical2], ...)", "TRUE when anything is TRUE!", def_fn_a_61)
    def def_fn_a_62(a, c, s):
        n = 0
        def each_fn_v_6(v):
            if v is not null and toBool(v):
                n += 1
        each(a, c, s, each_fn_v_6)
        return n % 2 == 1
    def_("XOR", "Logical", "XOR(logical1, [logical2], ...)", "TRUE when an odd number of things are TRUE!", def_fn_a_62)
    def def_fn_a_63(a, c, s):
        return not toBool(arg(a, 0, c, s))
    def_("NOT", "Logical", "NOT(logical)", "Flips TRUE and FALSE!", def_fn_a_63)
    def def_fn_3():
        return True
    def_("TRUE", "Logical", "TRUE()", "The value TRUE!", def_fn_3)
    def def_fn_4():
        return False
    def_("FALSE", "Logical", "FALSE()", "The value FALSE!", def_fn_4)
    def def_fn_a_64(a, c, s):
        v = arg(a, 0, c, s)
        i = 1
        cfor ; i + 1 < a.length; i += 2:
            if compare(v, arg(a, i, c, s)) == 0:
                return c.scalar(a[i + 1], s)
        if i < a.length:
            return c.scalar(a[i], s)
        return fail(ERR.NA)
    def_("SWITCH", "Logical", "SWITCH(value, match1, result1, ..., [default])", "Matches a value against a list!", def_fn_a_64)
    def def_fn_a_65(a, c, s):
        i = Math.floor(argNum(a, 0, c, s))
        if i < 1 or i >= a.length:
            fail(ERR.VALUE)
        return c.scalar(a[i], s)
    def_("CHOOSE", "Logical", "CHOOSE(index, value1, [value2], ...)", "Picks a value by its position!", def_fn_a_65)
    # ---------- functions: info ----------
    def def_fn_a_66(a, c, s):
        v = c.evalNode(a[0], s)
        return (implicit(v) if isRange(v) else v) is null
    def_("ISBLANK", "Information", "ISBLANK(value)", "TRUE for an empty cell!", def_fn_a_66)
    def def_fn_a_67(a, c, s):
        try:
            return typeof(c.scalar(a[0], s)) == "number"
        except Exception as e:
            return False
    def_("ISNUMBER", "Information", "ISNUMBER(value)", "TRUE for a number!", def_fn_a_67)
    def def_fn_a_68(a, c, s):
        try:
            return typeof(c.scalar(a[0], s)) == "string"
        except Exception as e:
            return False
    def_("ISTEXT", "Information", "ISTEXT(value)", "TRUE for text!", def_fn_a_68)
    def def_fn_a_69(a, c, s):
        try:
            return typeof(c.scalar(a[0], s)) == "boolean"
        except Exception as e:
            return False
    def_("ISLOGICAL", "Information", "ISLOGICAL(value)", "TRUE for TRUE or FALSE!", def_fn_a_69)
    def def_fn_a_70(a, c, s):
        try:
            c.scalar(a[0], s)
            return False
        except Exception as e:
            return isErr(e)
    def_("ISERROR", "Information", "ISERROR(value)", "TRUE for any error!", def_fn_a_70)
    def def_fn_a_71(a, c, s):
        try:
            c.scalar(a[0], s)
            return False
        except Exception as e:
            return e == ERR.NA
    def_("ISNA", "Information", "ISNA(value)", "TRUE for #N/A!", def_fn_a_71)
    def def_fn_a_72(a, c, s):
        return Math.floor(Math.abs(argNum(a, 0, c, s))) % 2 == 0
    def_("ISEVEN", "Information", "ISEVEN(number)", "TRUE for an even number!", def_fn_a_72)
    def def_fn_a_73(a, c, s):
        return Math.floor(Math.abs(argNum(a, 0, c, s))) % 2 == 1
    def_("ISODD", "Information", "ISODD(number)", "TRUE for an odd number!", def_fn_a_73)
    def def_fn_5():
        return fail(ERR.NA)
    def_("NA", "Information", "NA()", "The #N/A error!", def_fn_5)
    # ---------- functions: text ----------
    def def_fn_a_74(a, c, s):
        out = ""
        def each_fn_v_7(v):
            out += toStr(v)
        each(a, c, s, each_fn_v_7)
        return out
    def_("CONCAT CONCATENATE", "Text", "CONCAT(text1, [text2], ...)", "Joins text together!", def_fn_a_74)
    def def_fn_a_75(a, c, s):
        d = argStr(a, 0, c, s, "")
        skip = toBool(arg(a, 1, c, s, True))
        parts = []
        def each_fn_v_8(v):
            t = toStr(v)
            if not (skip and t == ""):
                parts.push(t)
        each(a.slice(2), c, s, each_fn_v_8)
        return parts.join(d)
    def_("TEXTJOIN", "Text", "TEXTJOIN(delimiter, ignore_empty, text1, ...)", "Joins text with a separator!", def_fn_a_75)
    def def_fn_a_76(a, c, s):
        return argStr(a, 0, c, s).length
    def_("LEN", "Text", "LEN(text)", "The number of characters!", def_fn_a_76)
    def def_fn_a_77(a, c, s):
        return argStr(a, 0, c, s).slice(0, Math.max(0, argNum(a, 1, c, s, 1)))
    def_("LEFT", "Text", "LEFT(text, [count])", "Characters from the start!", def_fn_a_77)
    def def_fn_a_78(a, c, s):
        t = argStr(a, 0, c, s)
        n = Math.max(0, argNum(a, 1, c, s, 1))
        return t.slice(-n) if n else ""
    def_("RIGHT", "Text", "RIGHT(text, [count])", "Characters from the end!", def_fn_a_78)
    def def_fn_a_79(a, c, s):
        st = argNum(a, 1, c, s)
        if st < 1:
            fail(ERR.VALUE)
        return argStr(a, 0, c, s).substr(st - 1, Math.max(0, argNum(a, 2, c, s)))
    def_("MID", "Text", "MID(text, start, count)", "Characters from the middle!", def_fn_a_79)
    def def_fn_a_80(a, c, s):
        return argStr(a, 0, c, s).toUpperCase()
    def_("UPPER", "Text", "UPPER(text)", "Makes text UPPERCASE!", def_fn_a_80)
    def def_fn_a_81(a, c, s):
        return argStr(a, 0, c, s).toLowerCase()
    def_("LOWER", "Text", "LOWER(text)", "Makes text lowercase!", def_fn_a_81)
    def def_fn_a_82(a, c, s):
        def replace_m(m, p, l):
            return p + l.toUpperCase()
        return argStr(a, 0, c, s).toLowerCase().replace(regex(r"(^|[^A-Za-z])([a-z])", "g"), replace_m)
    def_("PROPER", "Text", "PROPER(text)", "Capitalizes Each Word!", def_fn_a_82)
    def def_fn_a_83(a, c, s):
        return argStr(a, 0, c, s).replace(regex(r" +", "g"), " ").trim()
    def_("TRIM", "Text", "TRIM(text)", "Removes extra spaces!", def_fn_a_83)
    def def_fn_a_84(a, c, s):
        t = argStr(a, 0, c, s)
        o = argStr(a, 1, c, s)
        n = argStr(a, 2, c, s)
        if not o:
            return t
        if a[3]:
            const k = argNum(a, 3, c, s)
            idx = -1
            cfor let i = 0; i < k; i += 1:
                idx = t.indexOf(o, idx + 1)
                if idx < 0:
                    return t
            return t.slice(0, idx) + n + t.slice(idx + o.length)
        return t.split(o).join(n)
    def_("SUBSTITUTE", "Text", "SUBSTITUTE(text, old, new, [instance])", "Swaps text for other text!", def_fn_a_84)
    def def_fn_a_85(a, c, s):
        t = argStr(a, 0, c, s)
        st = argNum(a, 1, c, s)
        n = argNum(a, 2, c, s)
        return t.slice(0, st - 1) + argStr(a, 3, c, s) + t.slice(st - 1 + n)
    def_("REPLACE", "Text", "REPLACE(text, start, count, new_text)", "Replaces characters by position!", def_fn_a_85)
    def def_fn_a_86(a, c, s):
        i = argStr(a, 1, c, s).indexOf(argStr(a, 0, c, s), argNum(a, 2, c, s, 1) - 1)
        if i < 0:
            fail(ERR.VALUE)
        return i + 1
    def_("FIND", "Text", "FIND(find_text, within_text, [start])", "Where text appears (case-sensitive)!", def_fn_a_86)
    def def_fn_a_87(a, c, s):
        pat = argStr(a, 0, c, s)
        re = RegExp(pat.replace(regex(r"[.+^${}()|[\]\\]", "g"), "\\$&").replace(regex(r"\*", "g"), "[\\s\\S]*").replace(regex(r"\?", "g"), "."), "i")
        const from_ = argNum(a, 2, c, s, 1) - 1
        m = re.exec(argStr(a, 1, c, s).slice(from_))
        if not m:
            fail(ERR.VALUE)
        return m.index + from_ + 1
    def_("SEARCH", "Text", "SEARCH(find_text, within_text, [start])", "Where text appears (any case, wildcards)!", def_fn_a_87)
    def def_fn_a_88(a, c, s):
        return argStr(a, 0, c, s).repeat(Math.max(0, Math.min(10000, Math.floor(argNum(a, 1, c, s)))))
    def_("REPT", "Text", "REPT(text, times)", "Repeats text!", def_fn_a_88)
    def def_fn_a_89(a, c, s):
        return argStr(a, 0, c, s) == argStr(a, 1, c, s)
    def_("EXACT", "Text", "EXACT(text1, text2)", "TRUE when two texts match exactly!", def_fn_a_89)
    def def_fn_a_90(a, c, s):
        return toNum(argStr(a, 0, c, s))
    def_("VALUE", "Text", "VALUE(text)", "Turns text into a number!", def_fn_a_90)
    def def_fn_a_91(a, c, s):
        return String.fromCharCode(argNum(a, 0, c, s))
    def_("CHAR", "Text", "CHAR(number)", "The character for a code!", def_fn_a_91)
    def def_fn_a_92(a, c, s):
        t = argStr(a, 0, c, s)
        if not t:
            fail(ERR.VALUE)
        return t.charCodeAt(0)
    def_("CODE", "Text", "CODE(text)", "The code of the first character!", def_fn_a_92)
    def def_fn_a_93(a, c, s):
        return formatPattern(arg(a, 0, c, s), argStr(a, 1, c, s))
    def_("TEXT", "Text", "TEXT(value, format)", "Formats a number as text (like \"0.00\" or \"yyyy-mm-dd\")!", def_fn_a_93)
    # ---------- functions: lookup ----------
    def def_fn_a_94(a, c, s):
        v = arg(a, 0, c, s)
        t = matrix(a, 1, c, s)
        col = Math.floor(argNum(a, 2, c, s))
        approx = toBool(arg(a, 3, c, s, True)) if a[3] else True
        if col < 1 or col > (t[0] or []).length:
            fail(ERR.REF)
        def map_r(r):
            return r[0]
        i = lookupIndex(v, t.map(map_r), approx)
        return t[i][col - 1]
    def_("VLOOKUP", "Lookup", "VLOOKUP(value, table, column, [approximate])", "Finds a row by its first column!", def_fn_a_94)
    def def_fn_a_95(a, c, s):
        v = arg(a, 0, c, s)
        t = matrix(a, 1, c, s)
        row = Math.floor(argNum(a, 2, c, s))
        approx = toBool(arg(a, 3, c, s, True)) if a[3] else True
        if row < 1 or row > t.length:
            fail(ERR.REF)
        i = lookupIndex(v, t[0] or [], approx)
        return t[row - 1][i]
    def_("HLOOKUP", "Lookup", "HLOOKUP(value, table, row, [approximate])", "Finds a column by its first row!", def_fn_a_95)
    def def_fn_a_96(a, c, s):
        v = arg(a, 0, c, s)
        look = flatM(matrix(a, 1, c, s))
        ret = flatM(matrix(a, 2, c, s))
        cfor let i = 0; i < look.length; i += 1:
            if look[i] is not null and compare(look[i], v) == 0:
                return fail(ERR.NA) if ret[i] == undefined else ret[i]
        if a[3] and a[3].t != "empty":
            return c.scalar(a[3], s)
        return fail(ERR.NA)
    def_("XLOOKUP", "Lookup", "XLOOKUP(value, lookup_array, return_array, [if_not_found])", "Finds a match and returns the matching item!", def_fn_a_96)
    def def_fn_a_97(a, c, s):
        v = arg(a, 0, c, s)
        list = flatM(matrix(a, 1, c, s))
        type = argNum(a, 2, c, s, 1)
        if type == 0:
            def fn_x(x):
                return x is not null and compare(x, v) == 0
            test = criterion(v) if typeof(v) == "string" else (fn_x)
            cfor let i = 0; i < list.length; i += 1:
                if test(list[i]):
                    return i + 1
            return fail(ERR.NA)
        best = -1
        cfor let i = 0; i < list.length; i += 1:
            if list[i] is null:
                continue
            cmp = compare(list[i], v)
            if cmp <= 0 if type > 0 else cmp >= 0:
                best = i
            else:
                break
        if best < 0:
            fail(ERR.NA)
        return best + 1
    def_("MATCH", "Lookup", "MATCH(value, range, [type])", "The position of a value in a list!", def_fn_a_97)
    def def_fn_a_98(a, c, s):
        m = matrix(a, 0, c, s)
        r = Math.floor(argNum(a, 1, c, s, 0))
        col = Math.floor(argNum(a, 2, c, s, 0))
        if m.length == 1 and a.length == 2:
            col = r
            r = 1
        if r == 0:
            r = 1
        if col == 0:
            col = 1
        if r < 1 or r > m.length or col < 1 or col > (m[0] or []).length:
            fail(ERR.REF)
        return m[r - 1][col - 1]
    def_("INDEX", "Lookup", "INDEX(range, row, [column])", "The value at a position in a range!", def_fn_a_98)
    def def_fn_a_99(a):
        if not a[0] or a[0].t != "ref":
            return fail(ERR.VALUE)
        return a[0].ref.r0
    def_("ROW", "Lookup", "ROW([reference])", "The row number of a reference!", def_fn_a_99)
    def def_fn_a_100(a):
        if not a[0] or a[0].t != "ref":
            return fail(ERR.VALUE)
        return a[0].ref.c0 + 1
    def_("COLUMN", "Lookup", "COLUMN([reference])", "The column number of a reference!", def_fn_a_100)
    def def_fn_a_101(a, c, s):
        return matrix(a, 0, c, s).length
    def_("ROWS", "Lookup", "ROWS(range)", "How many rows a range has!", def_fn_a_101)
    def def_fn_a_102(a, c, s):
        return (matrix(a, 0, c, s)[0] or []).length
    def_("COLUMNS", "Lookup", "COLUMNS(range)", "How many columns a range has!", def_fn_a_102)
    def lookupIndex(v, list, approx):
        if not approx:
            def fn_x_2(x):
                return x is not null and compare(x, v) == 0
            test = criterion(v) if typeof(v) == "string" else (fn_x_2)
            cfor let i = 0; i < list.length; i += 1:
                if test(list[i]):
                    return i
            return fail(ERR.NA)
        best = -1
        cfor let i = 0; i < list.length; i += 1:
            if list[i] is null:
                continue
            if compare(list[i], v) <= 0:
                best = i
            else:
                break
        if best < 0:
            fail(ERR.NA)
        return best
    # ---------- functions: date & time ----------
    def nowSerial():
        d = Date()
        return (Date.UTC(d.getFullYear(), d.getMonth(), d.getDate(), d.getHours(), d.getMinutes(), d.getSeconds()) - EPOCH) / DAY_MS
    def def_fn_6():
        return Math.floor(nowSerial())
    def_("TODAY", "Date", "TODAY()", "Today's date!", def_fn_6)
    def def_fn_7():
        return nowSerial()
    def_("NOW", "Date", "NOW()", "The date and time right now!", def_fn_7)
    def def_fn_a_103(a, c, s):
        y = Math.floor(argNum(a, 0, c, s))
        m = Math.floor(argNum(a, 1, c, s))
        d = Math.floor(argNum(a, 2, c, s))
        return Math.round((Date.UTC(y + 1900 if y < 1900 else y, m - 1, d) - EPOCH) / DAY_MS)
    def_("DATE", "Date", "DATE(year, month, day)", "Builds a date!", def_fn_a_103)
    def def_fn_a_104(a, c, s):
        v = (argNum(a, 0, c, s) * 3600 + argNum(a, 1, c, s) * 60 + argNum(a, 2, c, s)) / 86400
        return v - Math.floor(v)
    def_("TIME", "Date", "TIME(hour, minute, second)", "Builds a time!", def_fn_a_104)
    def def_fn_a_105(a, c, s):
        lit = parseLiteral(argStr(a, 0, c, s))
        if lit.fmt != "date":
            fail(ERR.VALUE)
        return lit.value
    def_("DATEVALUE", "Date", "DATEVALUE(text)", "Turns date text into a date!", def_fn_a_105)
    def def_fn_a_106(a, c, s):
        return serialToDate(argNum(a, 0, c, s)).getUTCFullYear()
    def_("YEAR", "Date", "YEAR(date)", "The year of a date!", def_fn_a_106)
    def def_fn_a_107(a, c, s):
        return serialToDate(argNum(a, 0, c, s)).getUTCMonth() + 1
    def_("MONTH", "Date", "MONTH(date)", "The month of a date (1-12)!", def_fn_a_107)
    def def_fn_a_108(a, c, s):
        return serialToDate(argNum(a, 0, c, s)).getUTCDate()
    def_("DAY", "Date", "DAY(date)", "The day of the month!", def_fn_a_108)
    def def_fn_a_109(a, c, s):
        d = serialToDate(argNum(a, 0, c, s)).getUTCDay()
        t = argNum(a, 1, c, s, 1)
        if t == 2:
            return 7 if d == 0 else d
        if t == 3:
            return 6 if d == 0 else d - 1
        return d + 1
    def_("WEEKDAY", "Date", "WEEKDAY(date, [type])", "The day of the week (Sunday = 1)!", def_fn_a_109)
    def def_fn_a_110(a, c, s):
        return Math.floor(argNum(a, 0, c, s) % 1 * 24 + 1e-9)
    def_("HOUR", "Date", "HOUR(time)", "The hour (0-23)!", def_fn_a_110)
    def def_fn_a_111(a, c, s):
        return Math.floor((argNum(a, 0, c, s) % 1 * 1440 + 1e-9) % 60)
    def_("MINUTE", "Date", "MINUTE(time)", "The minute (0-59)!", def_fn_a_111)
    def def_fn_a_112(a, c, s):
        return Math.round(argNum(a, 0, c, s) % 1 * 86400) % 60
    def_("SECOND", "Date", "SECOND(time)", "The second (0-59)!", def_fn_a_112)
    def def_fn_a_113(a, c, s):
        return Math.floor(argNum(a, 0, c, s)) - Math.floor(argNum(a, 1, c, s))
    def_("DAYS", "Date", "DAYS(end_date, start_date)", "Days between two dates!", def_fn_a_113)
    def def_fn_a_114(a, c, s):
        d = serialToDate(argNum(a, 0, c, s))
        m = Math.floor(argNum(a, 1, c, s))
        y = d.getUTCFullYear()
        mo = d.getUTCMonth() + m
        last = Date(Date.UTC(y, mo + 1, 0)).getUTCDate()
        return Math.round((Date.UTC(y, mo, Math.min(d.getUTCDate(), last)) - EPOCH) / DAY_MS)
    def_("EDATE", "Date", "EDATE(start_date, months)", "A date some months away!", def_fn_a_114)
    def def_fn_a_115(a, c, s):
        d = serialToDate(argNum(a, 0, c, s))
        m = Math.floor(argNum(a, 1, c, s))
        return Math.round((Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + m + 1, 0) - EPOCH) / DAY_MS)
    def_("EOMONTH", "Date", "EOMONTH(start_date, months)", "The last day of a month some months away!", def_fn_a_115)
    def def_fn_a_116(a, c, s):
        x = Math.floor(argNum(a, 0, c, s))
        y = Math.floor(argNum(a, 1, c, s))
        sign = 1
        if y < x:
            t = x
            x = y
            y = t
            sign = -1
        n = 0
        cfor let d = x; d <= y and d - x < 100000; d += 1:
            w = serialToDate(d).getUTCDay()
            if w != 0 and w != 6:
                n += 1
        return n * sign
    def_("NETWORKDAYS", "Date", "NETWORKDAYS(start_date, end_date)", "Weekdays between two dates (inclusive)!", def_fn_a_116)
    # ---------- TEXT() patterns ----------
    MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    DAYS_N = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    def formatPattern(v, pat):
        if regex(r"[ymdhs]", "i").test(pat.replace(regex(r'"[^"]*"', "g"), "")):
            const n = toNum(v)
            d = Date(EPOCH + Math.round(n * DAY_MS))
            def fn_x_3(x, w=2):
                return String(x).padStart(w, "0")
            pad = fn_x_3
            def replace_tok(tok):
                lo = tok.toLowerCase()
                if tok[0] == "\"":
                    return tok.slice(1, -1)
                if lo == "yyyy":
                    return String(d.getUTCFullYear())
                if lo == "yy":
                    return pad(d.getUTCFullYear() % 100)
                if lo == "mmmm":
                    return MONTHS[d.getUTCMonth()]
                if lo == "mmm":
                    return MONTHS[d.getUTCMonth()].slice(0, 3)
                if lo == "mm":
                    return pad(d.getUTCMinutes()) if regex(r"h", "i").test(pat) and not regex(r"[dy]", "i").test(pat) else pad(d.getUTCMonth() + 1)
                if lo == "m":
                    return String(d.getUTCMonth() + 1)
                if lo == "dddd":
                    return DAYS_N[d.getUTCDay()]
                if lo == "ddd":
                    return DAYS_N[d.getUTCDay()].slice(0, 3)
                if lo == "dd":
                    return pad(d.getUTCDate())
                if lo == "d":
                    return String(d.getUTCDate())
                if lo == "hh":
                    return pad((d.getUTCHours() + 11) % 12 + 1 if regex(r"am\/pm", "i").test(pat) else d.getUTCHours())
                if lo == "h":
                    return String((d.getUTCHours() + 11) % 12 + 1 if regex(r"am\/pm", "i").test(pat) else d.getUTCHours())
                if lo == "ss":
                    return pad(d.getUTCSeconds())
                if lo == "s":
                    return String(d.getUTCSeconds())
                return "AM" if d.getUTCHours() < 12 else "PM"
            return pat.replace(regex(r'yyyy|yy|mmmm|mmm|mm|m|dddd|ddd|dd|d|hh|h|ss|s|AM\/PM|"[^"]*"', "gi"), replace_tok)
        if typeof(v) != "number":
            lit = parseLiteral(v)
            if typeof(lit.value) != "number":
                return toStr(v)
            v = lit.value
        m = regex(r"^([^0#]*)([#,0]*)(\.(0+|#+))?(%?)(.*)$", "").exec(pat)
        if not m or not m[2]:
            return toStr(v)
        let n = v
        if m[5]:
            n *= 100
        dec = m[4].length if m[4] else 0
        comma = m[2].indexOf(",") >= 0
        s = Math.abs(n).toFixed(dec)
        if m[4] and m[4][0] == "#":
            s = String(parseFloat(s))
        if comma:
            p = s.split(".")
            p[0] = p[0].replace(regex(r"\B(?=(\d{3})+(?!\d))", "g"), ",")
            s = p.join(".")
        minInt = (m[2].match(regex(r"0", "g")) or []).length
        ip = s.split(".")[0].replace(regex(r",", "g"), "")
        if ip.length < minInt:
            s = "0".repeat(minInt - ip.length) + s
        return ("-" if n < 0 else "") + m[1] + s + m[5] + m[6]
    # ---------- public: workbook evaluation ----------
    def evaluateWorkbook(sheets):
        ctx = Ctx(sheets)
        values = []
        def each_sh(sh, si):
            out = {}
            for id in Object.keys(sh.data):
                p = parseCellRef(id)
                if not p:
                    continue
                out[id] = ctx.cell(si, p.row, p.col)
            values.push(out)
        sheets.forEach(each_sh)
        return {"values": values, "hints": ctx.hints}
    # ---------- public: formula rewriting ----------
    def refText(ref, sheetText):
        def col(c, abs):
            return ("$" if abs else "") + indexToCol(c)
        def row(r, abs):
            return ("$" if abs else "") + r
        if ref.kind == "cell":
            return sheetText + col(ref.c0, ref.ac0) + row(ref.r0, ref.ar0)
        if ref.kind == "range":
            return sheetText + col(ref.c0, ref.ac0) + row(ref.r0, ref.ar0) + ":" + col(ref.c1, ref.ac1) + row(ref.r1, ref.ar1)
        if ref.kind == "cols":
            return sheetText + col(ref.c0, ref.ac0) + ":" + col(ref.c1, ref.ac1)
        return sheetText + row(ref.r0, ref.ar0) + ":" + row(ref.r1, ref.ar1)
    def sheetPrefix(tok):
        bang = tok.text.lastIndexOf("!")
        return tok.text.slice(0, bang + 1) if bang >= 0 else ""
    def quoteSheet(name):
        return name + "!" if regex(r"^[A-Za-z_][\w.]*$", "").test(name) and not regex(r"^[A-Za-z]{1,3}\d+$", "").test(name) else "'" + name.replace(regex(r"'", "g"), "''") + "'!"
    def rewrite(formula, fn):
        s = String(formula)
        if not isFormulaText(s):
            return s
        body = s.slice(1)
        toks = tokenize(body)
        out = ""
        last = 0
        for t in toks:
            if t.t != "ref" or not t.ref:
                continue
            rep = fn(t, t.ref)
            if rep is null:
                continue
            out += body.slice(last, t.s) + rep
            last = t.e
        return "=" + out + body.slice(last)
    # Relative refs move with the formula (fill handle, copy/paste)!
    def shiftFormula(formula, dr, dc):
        if not dr and not dc:
            return String(formula)
        def rewrite_fn_tok(tok, ref):
            r = {**ref}
            if ref.kind != "cols":
                if not r.ar0:
                    r.r0 += dr
                if not r.ar1:
                    r.r1 += dr
            if ref.kind != "rows":
                if not r.ac0:
                    r.c0 += dc
                if not r.ac1:
                    r.c1 += dc
            if r.r0 < 1 or r.r1 < 1 or r.c0 < 0 or r.c1 < 0:
                return sheetPrefix(tok) + "#REF!"
            return refText(r, sheetPrefix(tok))
        return rewrite(formula, rewrite_fn_tok)
    # Keeps refs pointing at the same data when rows/columns are inserted or deleted!
    # axis "row": `at` is 1-based; axis "col": `at` is 0-based; count > 0 inserts, < 0 deletes!
    def adjustFormula(formula, opts):
        js(r"""const { axis, at, count } = opts;""")
        declare axis, at, count
        def rewrite_fn_tok_2(tok, ref):
            target = opts.formulaSheet if ref.sheet is null else ref.sheet
            if target.toLowerCase() != opts.sheet.toLowerCase():
                return None
            if axis == "row" and ref.kind == "cols":
                return None
            if axis == "col" and ref.kind == "rows":
                return None
            a = ref.r0 if axis == "row" else ref.c0
            b = ref.r1 if axis == "row" else ref.c1
            if count > 0:
                if a >= at:
                    a += count
                if b >= at:
                    b += count
            else:
                n = -count
                end = at + n - 1
                if a >= at and b <= end:
                    return sheetPrefix(tok) + "#REF!"
                if a > end:
                    a -= n
                elif a >= at:
                    a = at
                if b > end:
                    b -= n
                elif b >= at:
                    b = at - 1
            r = {**ref}
            if axis == "row":
                r.r0 = a
                r.r1 = b
            else:
                r.c0 = a
                r.c1 = b
            txt = refText(r, sheetPrefix(tok))
            return None if txt == tok.text else txt
        return rewrite(formula, rewrite_fn_tok_2)
    # Moving (or cutting) a block drags every reference into it along, like Excel!
    def moveRefs(formula, opts):
        def rewrite_fn_tok_3(tok, ref):
            target = opts.formulaSheet if ref.sheet is null else ref.sheet
            if target.toLowerCase() != opts.sheet.toLowerCase():
                return None
            if ref.kind == "rows" or ref.kind == "cols":
                return None
            if ref.r0 < opts.r0 or ref.r1 > opts.r1 or ref.c0 < opts.c0 or ref.c1 > opts.c1:
                return None
            r = {**ref, "r0": ref.r0 + opts.dr, "r1": ref.r1 + opts.dr, "c0": ref.c0 + opts.dc, "c1": ref.c1 + opts.dc}
            if r.r0 < 1 or r.c0 < 0:
                return sheetPrefix(tok) + "#REF!"
            return refText(r, sheetPrefix(tok))
        return rewrite(formula, rewrite_fn_tok_3)
    def renameSheetInFormula(formula, oldName, newName):
        def rewrite_fn_tok_4(tok, ref):
            if ref.sheet is null or ref.sheet.toLowerCase() != oldName.toLowerCase():
                return None
            return quoteSheet(newName) + tok.text.slice(tok.text.lastIndexOf("!") + 1)
        return rewrite(formula, rewrite_fn_tok_4)
    # Every reference in a formula with its text position (for colored highlights)!
    def refsIn(formula):
        s = String(formula)
        if s[0] != "=":
            return []
        def keep_t(t):
            return t.t == "ref"
        def map_t(t):
            return {"s": t.s + 1, "e": t.e + 1, "ref": t.ref, "text": t.text}
        return tokenize(s.slice(1)).filter(keep_t).map(map_t)
    def tokensOf(formula):
        s = String(formula)
        if s[0] != "=":
            return []
        def map_t_2(t):
            return {**t, "s": t.s + 1, "e": t.e + 1}
        return tokenize(s.slice(1)).map(map_t_2)
    def isValidFormula(formula):
        s = String(formula)
        if s[0] != "=":
            return True
        return not isErr(parseFormula(s.slice(1)))
    def functionList():
        def map_name(name):
            return {"name": name, "cat": FN[name].cat, "sig": FN[name].sig, "desc": FN[name].desc}
        return Object.keys(FN).sort().map(map_name)
    # ---------- legacy API (kept for older callers) ----------
    def getRangeValues(data, startRef, endRef):
        s = parseCellRef(startRef)
        e = parseCellRef(endRef)
        if not s or not e:
            return []
        c0 = Math.min(s.col, e.col)
        c1 = Math.max(s.col, e.col)
        r0 = Math.min(s.row, e.row)
        r1 = Math.max(s.row, e.row)
        vals = []
        cfor let r = r0; r <= r1; r += 1:
            cfor let c = c0; c <= c1; c += 1:
                # Missing cells count as 0!
                raw = "0" if data[cellId(c, r)] == undefined else data[cellId(c, r)]
                if String(raw).startsWith("="):
                    continue
                # unresolved formula: skip!
                n = parseFloat(String(raw).trim())
                if not isNaN(n):
                    vals.push(n)
        return vals
    # =====================================================================
    # MORE FUNCTIONS: the finance, statistics, engineering, text and date
    # functions from Excel, Numbers and LibreOffice Calc that Imbuer was missing!
    # =====================================================================
    def num(a, i, c, s, d):
        return argNum(a, i, c, s, d)
    def numList(a, i, c, s):
        def keep_v_7(v):
            return typeof(v) == "number"
        return flatM(matrix(a, i, c, s)).filter(keep_v_7)
    def badNum(cond):
        if cond:
            fail(ERR.NUM)
    def sumOf(xs):
        def reduce_p_3(p, q):
            return p + q
        return xs.reduce(reduce_p_3, 0)
    def meanOf(xs):
        if not xs.length:
            fail(ERR.DIV0)
        return sumOf(xs) / xs.length
    # two lists of the same size, only the pairs where both are numbers
    def pairList(a, c, s):
        x = flatM(matrix(a, 0, c, s))
        y = flatM(matrix(a, 1, c, s))
        if x.length != y.length:
            fail(ERR.NA)
        px = []
        py = []
        def each_v_7(v, i):
            if typeof(v) == "number" and typeof(y[i]) == "number":
                px.push(v)
                py.push(y[i])
        x.forEach(each_v_7)
        return [px, py]
    # ---------- math & trigonometry ----------
    def trig1(name, desc, fn, lo, hi):
        def def_fn_a_117(a, c, s):
            x = num(a, 0, c, s)
            if lo != undefined:
                badNum(x < lo or x > hi)
            r = fn(x)
            if not isFinite(r):
                fail(ERR.NUM)
            return r
        return def_(name, "Math", name + "(number)", desc, def_fn_a_117)
    trig1("ACOS", "The arccosine, in radians!", Math.acos, -1, 1)
    trig1("ASIN", "The arcsine, in radians!", Math.asin, -1, 1)
    trig1("ATAN", "The arctangent, in radians!", Math.atan)
    trig1("ACOSH", "The inverse hyperbolic cosine!", Math.acosh, 1, Infinity)
    trig1("ASINH", "The inverse hyperbolic sine!", Math.asinh)
    trig1("ATANH", "The inverse hyperbolic tangent!", Math.atanh, -0.999999999999999, 0.999999999999999)
    trig1("COSH", "The hyperbolic cosine!", Math.cosh)
    trig1("SINH", "The hyperbolic sine!", Math.sinh)
    trig1("TANH", "The hyperbolic tangent!", Math.tanh)
    def trig1_fn_x(x):
        return 1 / Math.tan(x)
    trig1("COT", "The cotangent!", trig1_fn_x)
    def trig1_fn_x_2(x):
        return 1 / Math.cos(x)
    trig1("SEC", "The secant!", trig1_fn_x_2)
    def trig1_fn_x_3(x):
        return 1 / Math.sin(x)
    trig1("CSC", "The cosecant!", trig1_fn_x_3)
    def def_fn_a_118(a, c, s):
        x = num(a, 0, c, s)
        y = num(a, 1, c, s)
        if x == 0 and y == 0:
            fail(ERR.DIV0)
        return Math.atan2(y, x)
    def_("ATAN2", "Math", "ATAN2(x_num, y_num)", "The angle of a point, in radians!", def_fn_a_118)
    def factorial(n):
        r = 1
        cfor let i = 2; i <= n; i += 1:
            r *= i
        return r
    def def_fn_a_119(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        const k = Math.floor(num(a, 1, c, s))
        badNum(n < 0 or k < 0 or k > n)
        r = 1
        cfor let i = 1; i <= Math.min(k, n - k); i += 1:
            r = r * (n - i + 1) / i
        return Math.round(r)
    def_("COMBIN", "Math", "COMBIN(n, k)", "How many ways to choose k things from n!", def_fn_a_119)
    def def_fn_a_120(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        const k = Math.floor(num(a, 1, c, s))
        badNum(n < 0 or k < 0 or n == 0 and k > 0)
        if n == 0 and k == 0:
            return 1
        m = n + k - 1
        r = 1
        cfor let i = 1; i <= Math.min(k, m - k); i += 1:
            r = r * (m - i + 1) / i
        return Math.round(r)
    def_("COMBINA", "Math", "COMBINA(n, k)", "Combinations with repeats allowed!", def_fn_a_120)
    def def_fn_a_121(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        const k = Math.floor(num(a, 1, c, s))
        badNum(n < 0 or k < 0 or k > n)
        r = 1
        cfor let i = 0; i < k; i += 1:
            r *= n - i
        return r
    def_("PERMUT", "Math", "PERMUT(n, k)", "How many ordered ways to pick k of n!", def_fn_a_121)
    def def_fn_a_122(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        badNum(n < -1)
        r = 1
        cfor let i = n; i > 1; i -= 2:
            r *= i
        return r
    def_("FACTDOUBLE", "Math", "FACTDOUBLE(number)", "The double factorial (n!!)!", def_fn_a_122)
    def def_fn_a_123(a, c, s):
        xs = nums(a, c, s).map(Math.floor)
        def any_x(x):
            return x < 0
        badNum(xs.some(any_x))
        def reduce_p_4(p, q):
            return p * factorial(q)
        return Math.round(factorial(sumOf(xs)) / xs.reduce(reduce_p_4, 1))
    def_("MULTINOMIAL", "Math", "MULTINOMIAL(number1, [number2], ...)", "The multinomial coefficient!", def_fn_a_123)
    def def_fn_a_124(a, c, s):
        def map_x_3(x):
            return x * x
        return sumOf(nums(a, c, s).map(map_x_3))
    def_("SUMSQ", "Math", "SUMSQ(number1, [number2], ...)", "The sum of the squares!", def_fn_a_124)
    def def_fn_a_125(a, c, s):
        x, y = pairList(a, c, s)
        def map_v(v, i):
            return v * v - y[i] * y[i]
        return sumOf(x.map(map_v))
    def_("SUMX2MY2", "Math", "SUMX2MY2(array_x, array_y)", "The sum of x squared minus y squared!", def_fn_a_125)
    def def_fn_a_126(a, c, s):
        x, y = pairList(a, c, s)
        def map_v_2(v, i):
            return v * v + y[i] * y[i]
        return sumOf(x.map(map_v_2))
    def_("SUMX2PY2", "Math", "SUMX2PY2(array_x, array_y)", "The sum of x squared plus y squared!", def_fn_a_126)
    def def_fn_a_127(a, c, s):
        x, y = pairList(a, c, s)
        def map_v_3(v, i):
            return (v - y[i]) ** 2
        return sumOf(x.map(map_v_3))
    def_("SUMXMY2", "Math", "SUMXMY2(array_x, array_y)", "The sum of (x minus y) squared!", def_fn_a_127)
    def def_fn_a_128(a, c, s):
        d = num(a, 1, c, s)
        if d == 0:
            fail(ERR.DIV0)
        return Math.trunc(num(a, 0, c, s) / d)
    def_("QUOTIENT", "Math", "QUOTIENT(numerator, denominator)", "The whole-number part of a division!", def_fn_a_128)
    def def_fn_a_129(a, c, s):
        x = num(a, 0, c, s)
        badNum(x < 0)
        return Math.sqrt(x * Math.PI)
    def_("SQRTPI", "Math", "SQRTPI(number)", "The square root of a number times pi!", def_fn_a_129)
    ROMAN_T = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
    def def_fn_a_130(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        if n < 0 or n > 3999:
            fail(ERR.VALUE)
        r = ""
        for v, t in ROMAN_T:
            while n >= v:
                r += t
                n -= v
        return r
    def_("ROMAN", "Math", "ROMAN(number)", "A number in Roman numerals!", def_fn_a_130)
    def def_fn_a_131(a, c, s):
        t = argStr(a, 0, c, s).trim().toUpperCase()
        if t == "":
            return 0
        if not regex(r"^-?[MDCLXVI]+$", "").test(t):
            fail(ERR.VALUE)
        val = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}
        neg = t[0] == "-"
        u = t.slice(1) if neg else t
        r = 0
        cfor let i = 0; i < u.length; i += 1:
            v = val[u[i]]
            n = val[u[i + 1]] or 0
            r += -v if v < n else v
        return -r if neg else r
    def_("ARABIC", "Math", "ARABIC(text)", "Roman numerals as a number!", def_fn_a_131)
    def def_fn_a_132(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        r = Math.floor(num(a, 1, c, s))
        badNum(n < 0 or r < 2 or r > 36)
        return n.toString(r).toUpperCase().padStart(Math.floor(num(a, 2, c, s, 0)), "0")
    def_("BASE", "Math", "BASE(number, radix, [min_length])", "A number as text in another base (2 to 36)!", def_fn_a_132)
    def def_fn_a_133(a, c, s):
        t = argStr(a, 0, c, s).trim().toUpperCase()
        r = Math.floor(num(a, 1, c, s))
        badNum(r < 2 or r > 36)
        digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ".slice(0, r)
        v = 0
        for ch in t:
            d = digits.indexOf(ch)
            if d < 0:
                fail(ERR.NUM)
            v = v * r + d
        return v
    def_("DECIMAL", "Math", "DECIMAL(text, radix)", "Text in another base as a number!", def_fn_a_133)
    def def_fn_a_134(a, c, s):
        x = num(a, 0, c, s)
        sig = Math.abs(num(a, 1, c, s, 1))
        mode = num(a, 2, c, s, 0)
        if sig == 0:
            return 0
        if x >= 0:
            return Math.ceil(x / sig - 1e-12) * sig
        return -Math.ceil(-x / sig - 1e-12) * sig if mode else -Math.floor(-x / sig + 1e-12) * sig
    def_("CEILING.MATH", "Math", "CEILING.MATH(number, [significance], [mode])", "Rounds up to a multiple!", def_fn_a_134)
    def def_fn_a_135(a, c, s):
        x = num(a, 0, c, s)
        sig = Math.abs(num(a, 1, c, s, 1))
        mode = num(a, 2, c, s, 0)
        if sig == 0:
            return 0
        if x >= 0:
            return Math.floor(x / sig + 1e-12) * sig
        return -Math.floor(-x / sig + 1e-12) * sig if mode else -Math.ceil(-x / sig - 1e-12) * sig
    def_("FLOOR.MATH", "Math", "FLOOR.MATH(number, [significance], [mode])", "Rounds down to a multiple!", def_fn_a_135)
    # ---------- bits and number bases ----------
    def bitArg(a, i, c, s):
        v = Math.floor(num(a, i, c, s))
        badNum(v < 0 or v > 281474976710655)
        return v
    def def_fn_a_136(a, c, s):
        return Number(BigInt(bitArg(a, 0, c, s)) & BigInt(bitArg(a, 1, c, s)))
    def_("BITAND", "Engineering", "BITAND(number1, number2)", "Bits that are on in both!", def_fn_a_136)
    def def_fn_a_137(a, c, s):
        return Number(BigInt(bitArg(a, 0, c, s)) | BigInt(bitArg(a, 1, c, s)))
    def_("BITOR", "Engineering", "BITOR(number1, number2)", "Bits that are on in either!", def_fn_a_137)
    def def_fn_a_138(a, c, s):
        return Number(BigInt(bitArg(a, 0, c, s)) ^ BigInt(bitArg(a, 1, c, s)))
    def_("BITXOR", "Engineering", "BITXOR(number1, number2)", "Bits that are on in just one!", def_fn_a_138)
    def def_fn_a_139(a, c, s):
        r = bitArg(a, 0, c, s) * Math.pow(2, Math.floor(num(a, 1, c, s)))
        badNum(r > 281474976710655)
        return Math.floor(r)
    def_("BITLSHIFT", "Engineering", "BITLSHIFT(number, shift)", "Shifts the bits left!", def_fn_a_139)
    def def_fn_a_140(a, c, s):
        return Math.floor(bitArg(a, 0, c, s) / Math.pow(2, Math.floor(num(a, 1, c, s))))
    def_("BITRSHIFT", "Engineering", "BITRSHIFT(number, shift)", "Shifts the bits right!", def_fn_a_140)
    BASES = {"BIN": [2, 10], "OCT": [8, 10], "DEC": [10, 0], "HEX": [16, 10]}
    def toBase(n, base, bits, places):
        lim = Math.pow(2, bits - 1)
        badNum(n < -lim or n >= lim)
        v = n + Math.pow(2, bits) if n < 0 else n
        t = v.toString(base).toUpperCase()
        if places != undefined:
            badNum(t.length > places or places < 1 or places > 10)
            t = t.padStart(places, "0")
        return t
    def fromBase(t, base, bits):
        t = String(t).trim()
        digits = "0123456789ABCDEF".slice(0, base)
        def any_ch(ch):
            return digits.indexOf(ch) < 0
        badNum(t == "" or t.length > 10 or [*t.toUpperCase()].some(any_ch))
        v = parseInt(t, base)
        lim = Math.pow(2, bits - 1)
        if v >= lim and t.length == 10:
            v -= Math.pow(2, bits)
        return v
    BITS = {2: 10, 8: 30, 16: 40}
    for from_ in ["BIN", "OCT", "DEC", "HEX"]:
        for to in ["BIN", "OCT", "DEC", "HEX"]:
            if from_ == to:
                continue
            const fb = 2 if from_ == "BIN" else (8 if from_ == "OCT" else (16 if from_ == "HEX" else 10))
            const tb = 2 if to == "BIN" else (8 if to == "OCT" else (16 if to == "HEX" else 10))
            def def_fn_a_141(a, c, s):
                raw = Math.trunc(num(a, 0, c, s)) if from_ == "DEC" else fromBase("0" if arg(a, 0, c, s) is null else toStr(arg(a, 0, c, s)), fb, BITS[fb])
                if to == "DEC":
                    return raw
                return toBase(raw, tb, BITS[tb], Math.floor(num(a, 1, c, s)) if a[1] and a[1].t != "empty" else undefined)
            def_(from_ + "2" + to, "Engineering", from_ + "2" + to + "(number" + ("" if to == "DEC" else ", [places]") + ")", "Converts " + from_.toLowerCase() + " to " + to.toLowerCase() + "!", def_fn_a_141)
    def def_fn_a_142(a, c, s):
        return 1 if num(a, 0, c, s) == num(a, 1, c, s, 0) else 0
    def_("DELTA", "Engineering", "DELTA(number1, [number2])", "1 if two numbers are equal, else 0!", def_fn_a_142)
    def def_fn_a_143(a, c, s):
        return 1 if num(a, 0, c, s) >= num(a, 1, c, s, 0) else 0
    def_("GESTEP", "Engineering", "GESTEP(number, [step])", "1 if a number is at least the step, else 0!", def_fn_a_143)
    # ---------- the normal curve (erf, gamma) ----------
    def erf(x):
        ax = Math.abs(x)
        if ax > 6:
            return Math.sign(x)
        if ax < 2.5:
            sum = ax
            term = ax
            cfor let n = 1; n < 200; n += 1:
                term *= -ax * ax / n
                d = term / (2 * n + 1)
                sum += d
                if Math.abs(d) < 1e-17:
                    break
            return Math.sign(x) * 2 / Math.sqrt(Math.PI) * sum
        # continued fraction for erfc
        f = 0
        cfor let k = 60; k >= 1; k -= 1:
            f = k / 2 / (ax + f)
        return Math.sign(x) * (1 - Math.exp(-ax * ax) / Math.sqrt(Math.PI) / (ax + f))
    def normCdf(z):
        return 0.5 * (1 + erf(z / Math.SQRT2))
    def normInv(p):
        badNum(p <= 0 or p >= 1)
        a1 = [-39.69683028665376, 220.9460984245205, -275.9285104469687, 138.357751867269, -30.66479806614716, 2.506628277459239]
        b1 = [-54.47609879822406, 161.5858368580409, -155.6989798598866, 66.80131188771972, -13.28068155288572]
        c1 = [-0.007784894002430293, -0.3223964580411365, -2.400758277161838, -2.549732539343734, 4.374664141464968, 2.938163982698783]
        d1 = [0.007784695709041462, 0.3224671290700398, 2.445134137142996, 3.754408661907416]
        let x
        lo = 0.02425
        if p < lo:
            const q = Math.sqrt(-2 * Math.log(p))
            x = (((((c1[0] * q + c1[1]) * q + c1[2]) * q + c1[3]) * q + c1[4]) * q + c1[5]) / ((((d1[0] * q + d1[1]) * q + d1[2]) * q + d1[3]) * q + 1)
        elif p > 1 - lo:
            const q = Math.sqrt(-2 * Math.log(1 - p))
            x = -(((((c1[0] * q + c1[1]) * q + c1[2]) * q + c1[3]) * q + c1[4]) * q + c1[5]) / ((((d1[0] * q + d1[1]) * q + d1[2]) * q + d1[3]) * q + 1)
        else:
            const q = p - 0.5
            r = q * q
            x = (((((a1[0] * r + a1[1]) * r + a1[2]) * r + a1[3]) * r + a1[4]) * r + a1[5]) * q / (((((b1[0] * r + b1[1]) * r + b1[2]) * r + b1[3]) * r + b1[4]) * r + 1)
        cfor let i = 0; i < 3; i += 1:
            e = normCdf(x) - p
            u = e * Math.sqrt(2 * Math.PI) * Math.exp(x * x / 2)
            x = x - u / (1 + x * u / 2)
        return x
    def gammaLn(x):
        g = [76.18009172947146, -86.50532032941677, 24.01409824083091, -1.231739572450155, 0.001208650973866179, -0.000005395239384953]
        y = x
        tmp = x + 5.5
        tmp -= (x + 0.5) * Math.log(tmp)
        ser = 1.000000000190015
        for gj in g:
            ser += gj / (++y)
        return -tmp + Math.log(2.5066282746310005 * ser / x)
    def def_fn_a_144(a, c, s):
        return erf(num(a, 0, c, s))
    def_("ERF", "Engineering", "ERF(x)", "The error function!", def_fn_a_144)
    def def_fn_a_145(a, c, s):
        x = num(a, 0, c, s)
        badNum(x <= 0)
        return gammaLn(x)
    def_("GAMMALN", "Statistical", "GAMMALN(x)", "The natural log of the gamma function!", def_fn_a_145)
    def def_fn_a_146(a, c, s):
        z = num(a, 0, c, s)
        return normCdf(z) if toBool(arg(a, 1, c, s, True)) else Math.exp(-z * z / 2) / Math.sqrt(2 * Math.PI)
    def_("NORM.S.DIST", "Statistical", "NORM.S.DIST(z, cumulative)", "The standard normal curve!", def_fn_a_146)
    def def_fn_a_147(a, c, s):
        x = num(a, 0, c, s)
        m = num(a, 1, c, s)
        sd = num(a, 2, c, s)
        badNum(sd <= 0)
        z = (x - m) / sd
        return normCdf(z) if toBool(arg(a, 3, c, s, True)) else Math.exp(-z * z / 2) / (sd * Math.sqrt(2 * Math.PI))
    def_("NORM.DIST", "Statistical", "NORM.DIST(x, mean, standard_dev, cumulative)", "The normal curve!", def_fn_a_147)
    def def_fn_a_148(a, c, s):
        return normInv(num(a, 0, c, s))
    def_("NORM.S.INV", "Statistical", "NORM.S.INV(probability)", "The z-score for a probability!", def_fn_a_148)
    def def_fn_a_149(a, c, s):
        sd = num(a, 2, c, s)
        badNum(sd <= 0)
        return num(a, 1, c, s) + sd * normInv(num(a, 0, c, s))
    def_("NORM.INV", "Statistical", "NORM.INV(probability, mean, standard_dev)", "The value for a probability on a normal curve!", def_fn_a_149)
    def def_fn_a_150(a, c, s):
        sd = num(a, 2, c, s)
        badNum(sd <= 0)
        return (num(a, 0, c, s) - num(a, 1, c, s)) / sd
    def_("STANDARDIZE", "Statistical", "STANDARDIZE(x, mean, standard_dev)", "How many standard deviations from the mean!", def_fn_a_150)
    def def_fn_a_151(a, c, s):
        al = num(a, 0, c, s)
        sd = num(a, 1, c, s)
        n = Math.floor(num(a, 2, c, s))
        badNum(al <= 0 or al >= 1 or sd <= 0 or n < 1)
        return -normInv(al / 2) * sd / Math.sqrt(n)
    def_("CONFIDENCE.NORM", "Statistical", "CONFIDENCE.NORM(alpha, standard_dev, size)", "The margin of a confidence interval!", def_fn_a_151)
    def def_fn_a_152(a, c, s):
        x = num(a, 0, c, s)
        l = num(a, 1, c, s)
        badNum(x < 0 or l <= 0)
        return 1 - Math.exp(-l * x) if toBool(arg(a, 2, c, s, True)) else l * Math.exp(-l * x)
    def_("EXPON.DIST", "Statistical", "EXPON.DIST(x, lambda, cumulative)", "The exponential curve!", def_fn_a_152)
    def def_fn_a_153(a, c, s):
        x = Math.floor(num(a, 0, c, s))
        m = num(a, 1, c, s)
        badNum(x < 0 or m < 0)
        def pmf(k):
            return Math.exp(-m + k * Math.log(m or 1e-300) - gammaLn(k + 1))
        if not toBool(arg(a, 2, c, s, True)):
            return (1 if x == 0 else 0) if m == 0 else pmf(x)
        t = 0
        cfor let k = 0; k <= x; k += 1:
            t += (1 if k == 0 else 0) if m == 0 else pmf(k)
        return t
    def_("POISSON.DIST", "Statistical", "POISSON.DIST(x, mean, cumulative)", "The Poisson curve!", def_fn_a_153)
    def def_fn_a_154(a, c, s):
        x = Math.floor(num(a, 0, c, s))
        n = Math.floor(num(a, 1, c, s))
        p = num(a, 2, c, s)
        badNum(x < 0 or x > n or p < 0 or p > 1)
        def pmf(k):
            return Math.exp(gammaLn(n + 1) - gammaLn(k + 1) - gammaLn(n - k + 1)) * Math.pow(p, k) * Math.pow(1 - p, n - k)
        if not toBool(arg(a, 3, c, s, True)):
            return pmf(x)
        t = 0
        cfor let k = 0; k <= x; k += 1:
            t += pmf(k)
        return t
    def_("BINOM.DIST", "Statistical", "BINOM.DIST(successes, trials, probability, cumulative)", "The binomial curve!", def_fn_a_154)
    def def_fn_a_155(a, c, s):
        x = num(a, 0, c, s)
        badNum(x <= -1 or x >= 1)
        return Math.atanh(x)
    def_("FISHER", "Statistical", "FISHER(x)", "The Fisher transformation!", def_fn_a_155)
    def def_fn_a_156(a, c, s):
        return Math.tanh(num(a, 0, c, s))
    def_("FISHERINV", "Statistical", "FISHERINV(y)", "The inverse Fisher transformation!", def_fn_a_156)
    # ---------- statistics ----------
    def def_fn_a_157(a, c, s):
        return Math.sqrt(variance(nums(a, c, s), True))
    def_("STDEV.S", "Statistical", "STDEV.S(number1, [number2], ...)", "The standard deviation of a sample!", def_fn_a_157)
    def def_fn_a_158(a, c, s):
        return variance(nums(a, c, s), True)
    def_("VAR.S", "Statistical", "VAR.S(number1, [number2], ...)", "The variance of a sample!", def_fn_a_158)
    def def_fn_a_159(a, c, s):
        xs = nums(a, c, s)
        def any_x_2(x):
            return x <= 0
        badNum(not xs.length or xs.some(any_x_2))
        return Math.exp(meanOf(xs.map(Math.log)))
    def_("GEOMEAN", "Statistical", "GEOMEAN(number1, [number2], ...)", "The geometric mean!", def_fn_a_159)
    def def_fn_a_160(a, c, s):
        xs = nums(a, c, s)
        def any_x_3(x):
            return x <= 0
        badNum(not xs.length or xs.some(any_x_3))
        def map_x_4(x):
            return 1 / x
        return xs.length / sumOf(xs.map(map_x_4))
    def_("HARMEAN", "Statistical", "HARMEAN(number1, [number2], ...)", "The harmonic mean!", def_fn_a_160)
    def def_fn_a_161(a, c, s):
        xs = nums(a, c, s)
        m = meanOf(xs)
        def map_x_5(x):
            return Math.abs(x - m)
        return meanOf(xs.map(map_x_5))
    def_("AVEDEV", "Statistical", "AVEDEV(number1, [number2], ...)", "The average distance from the mean!", def_fn_a_161)
    def def_fn_a_162(a, c, s):
        xs = nums(a, c, s)
        m = meanOf(xs)
        def map_x_6(x):
            return (x - m) ** 2
        return sumOf(xs.map(map_x_6))
    def_("DEVSQ", "Statistical", "DEVSQ(number1, [number2], ...)", "The sum of squared distances from the mean!", def_fn_a_162)
    def def_fn_a_163(a, c, s):
        xs = nums(a, c, s)
        n = xs.length
        if n < 3:
            fail(ERR.DIV0)
        m = meanOf(xs)
        sd = Math.sqrt(variance(xs, True))
        if sd == 0:
            fail(ERR.DIV0)
        def map_x_7(x):
            return ((x - m) / sd) ** 3
        return n / ((n - 1) * (n - 2)) * sumOf(xs.map(map_x_7))
    def_("SKEW", "Statistical", "SKEW(number1, [number2], ...)", "How lopsided the data is!", def_fn_a_163)
    def def_fn_a_164(a, c, s):
        xs = nums(a, c, s)
        n = xs.length
        if n < 4:
            fail(ERR.DIV0)
        m = meanOf(xs)
        sd = Math.sqrt(variance(xs, True))
        if sd == 0:
            fail(ERR.DIV0)
        def map_x_8(x):
            return ((x - m) / sd) ** 4
        return n * (n + 1) / ((n - 1) * (n - 2) * (n - 3)) * sumOf(xs.map(map_x_8)) - 3 * (n - 1) ** 2 / ((n - 2) * (n - 3))
    def_("KURT", "Statistical", "KURT(number1, [number2], ...)", "How peaked the data is!", def_fn_a_164)
    def def_fn_a_165(a, c, s):
        def compare_p(p, q):
            return p - q
        xs = numList(a, 0, c, s).sort(compare_p)
        pc = num(a, 1, c, s)
        badNum(pc < 0 or pc >= 1 or not xs.length)
        cut = Math.floor(xs.length * pc / 2)
        return meanOf(xs.slice(cut, xs.length - cut))
    def_("TRIMMEAN", "Statistical", "TRIMMEAN(array, percent)", "The mean without the highest and lowest values!", def_fn_a_165)
    def percentile(xs, k, exc):
        def compare_p_2(p, q):
            return p - q
        xs = xs.slice().sort(compare_p_2)
        n = xs.length
        badNum(not n)
        if exc:
            badNum(k <= 0 or k >= 1)
            const pos = k * (n + 1)
            badNum(pos < 1 or pos > n)
            const lo = Math.floor(pos)
            const f = pos - lo
            return xs[n - 1] if lo >= n else xs[lo - 1] + f * (xs[lo] - xs[lo - 1])
        badNum(k < 0 or k > 1)
        const pos = k * (n - 1)
        const lo = Math.floor(pos)
        const f = pos - lo
        return xs[n - 1] if lo + 1 >= n else xs[lo] + f * (xs[lo + 1] - xs[lo])
    def def_fn_a_166(a, c, s):
        return percentile(numList(a, 0, c, s), num(a, 1, c, s), False)
    def_("PERCENTILE PERCENTILE.INC", "Statistical", "PERCENTILE(array, k)", "The value at a percentile (0 to 1)!", def_fn_a_166)
    def def_fn_a_167(a, c, s):
        return percentile(numList(a, 0, c, s), num(a, 1, c, s), True)
    def_("PERCENTILE.EXC", "Statistical", "PERCENTILE.EXC(array, k)", "The value at a percentile, leaving out 0 and 1!", def_fn_a_167)
    def def_fn_a_168(a, c, s):
        q = Math.floor(num(a, 1, c, s))
        badNum(q < 0 or q > 4)
        return percentile(numList(a, 0, c, s), q / 4, False)
    def_("QUARTILE QUARTILE.INC", "Statistical", "QUARTILE(array, quart)", "A quartile (0 to 4) of the data!", def_fn_a_168)
    def def_fn_a_169(a, c, s):
        q = Math.floor(num(a, 1, c, s))
        badNum(q < 1 or q > 3)
        return percentile(numList(a, 0, c, s), q / 4, True)
    def_("QUARTILE.EXC", "Statistical", "QUARTILE.EXC(array, quart)", "A quartile (1 to 3), leaving out the extremes!", def_fn_a_169)
    def def_fn_a_170(a, c, s):
        def compare_p_3(p, q):
            return p - q
        xs = numList(a, 0, c, s).sort(compare_p_3)
        x = num(a, 1, c, s)
        sig = Math.floor(num(a, 2, c, s, 3))
        badNum(not xs.length or x < xs[0] or x > xs[xs.length - 1])
        let r
        def find_index_v(v):
            return v >= x
        i = xs.findIndex(find_index_v)
        if xs[i] == x:
            r = i / (xs.length - 1)
        else:
            r = (i - 1 + (x - xs[i - 1]) / (xs[i] - xs[i - 1])) / (xs.length - 1)
        f = Math.pow(10, sig)
        return Math.floor(r * f + 1e-9) / f
    def_("PERCENTRANK PERCENTRANK.INC", "Statistical", "PERCENTRANK(array, x, [significance])", "The percentile rank of a value!", def_fn_a_170)
    modeAlias = FN.MODE
    rankAlias = FN.RANK
    if modeAlias:
        def_("MODE.SNGL", "Statistical", "MODE.SNGL(number1, [number2], ...)", "The most common number!", modeAlias.run)
    if rankAlias:
        def_("RANK.EQ", "Statistical", "RANK.EQ(number, ref, [order])", "The rank of a number in a list!", rankAlias.run)
    def def_fn_a_171(a, c, s):
        y, x = pairList(a, c, s)
        if x.length < 2:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        n = 0
        d = 0
        def each_v_8(v, i):
            n += (v - mx) * (y[i] - my)
            d += (v - mx) ** 2
        x.forEach(each_v_8)
        if d == 0:
            fail(ERR.DIV0)
        return n / d
    def_("SLOPE", "Statistical", "SLOPE(known_ys, known_xs)", "The slope of the best-fit line!", def_fn_a_171)
    def def_fn_a_172(a, c, s):
        y, x = pairList(a, c, s)
        if x.length < 2:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        n = 0
        d = 0
        def each_v_9(v, i):
            n += (v - mx) * (y[i] - my)
            d += (v - mx) ** 2
        x.forEach(each_v_9)
        if d == 0:
            fail(ERR.DIV0)
        return my - n / d * mx
    def_("INTERCEPT", "Statistical", "INTERCEPT(known_ys, known_xs)", "Where the best-fit line crosses y!", def_fn_a_172)
    def def_fn_a_173(a, c, s):
        y, x = pairList(a, c, s)
        if x.length < 2:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        sxy = 0
        sxx = 0
        syy = 0
        def each_v_10(v, i):
            sxy += (v - mx) * (y[i] - my)
            sxx += (v - mx) ** 2
            syy += (y[i] - my) ** 2
        x.forEach(each_v_10)
        if not sxx or not syy:
            fail(ERR.DIV0)
        return sxy * sxy / (sxx * syy)
    def_("RSQ", "Statistical", "RSQ(known_ys, known_xs)", "How well the best-fit line explains the data (0 to 1)!", def_fn_a_173)
    def def_fn_a_174(a, c, s):
        x0 = num(a, 0, c, s)
        y, x = pairList(a.slice(1), c, s)
        if x.length < 2:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        n = 0
        d = 0
        def each_v_11(v, i):
            n += (v - mx) * (y[i] - my)
            d += (v - mx) ** 2
        x.forEach(each_v_11)
        if d == 0:
            fail(ERR.DIV0)
        sl = n / d
        return my + sl * (x0 - mx)
    def_("FORECAST FORECAST.LINEAR", "Statistical", "FORECAST(x, known_ys, known_xs)", "Predicts a value from a trend line!", def_fn_a_174)
    def def_fn_a_175(a, c, s):
        y, x = pairList(a, c, s)
        if x.length < 3:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        sxy = 0
        sxx = 0
        syy = 0
        def each_v_12(v, i):
            sxy += (v - mx) * (y[i] - my)
            sxx += (v - mx) ** 2
            syy += (y[i] - my) ** 2
        x.forEach(each_v_12)
        if not sxx:
            fail(ERR.DIV0)
        return Math.sqrt((syy - sxy * sxy / sxx) / (x.length - 2))
    def_("STEYX", "Statistical", "STEYX(known_ys, known_xs)", "The typical error of the best-fit line!", def_fn_a_175)
    def def_fn_a_176(a, c, s):
        x, y = pairList(a, c, s)
        mx = meanOf(x)
        my = meanOf(y)
        def map_v_4(v, i):
            return (v - mx) * (y[i] - my)
        return sumOf(x.map(map_v_4)) / x.length
    def_("COVARIANCE.P", "Statistical", "COVARIANCE.P(array1, array2)", "How two lists vary together (whole population)!", def_fn_a_176)
    def def_fn_a_177(a, c, s):
        x, y = pairList(a, c, s)
        if x.length < 2:
            fail(ERR.DIV0)
        mx = meanOf(x)
        my = meanOf(y)
        def map_v_5(v, i):
            return (v - mx) * (y[i] - my)
        return sumOf(x.map(map_v_5)) / (x.length - 1)
    def_("COVARIANCE.S", "Statistical", "COVARIANCE.S(array1, array2)", "How two lists vary together (a sample)!", def_fn_a_177)
    def def_fn_a_178(a, c, s):
        f = Math.floor(num(a, 0, c, s)) % 100
        xs = nums(a.slice(1), c, s)
        switch f:
            case 1:
                return meanOf(xs)
            case 2, 3:
                return xs.length
            case 4:
                return Math.max(*xs) if xs.length else 0
            case 5:
                return Math.min(*xs) if xs.length else 0
            case 6:
                def reduce_p_5(p, q):
                    return p * q
                return xs.reduce(reduce_p_5, 1)
            case 7:
                return Math.sqrt(variance(xs, True))
            case 8:
                return Math.sqrt(variance(xs, False))
            case 9:
                return sumOf(xs)
            case 10:
                return variance(xs, True)
            case 11:
                return variance(xs, False)
            default:
                return fail(ERR.VALUE)
    def_("SUBTOTAL", "Math", "SUBTOTAL(function_num, ref1, [ref2], ...)", "A total with a function number (1 average, 2 count, 4 max, 5 min, 9 sum, +100 too)!", def_fn_a_178)
    # ---------- finance ----------
    def pmt(rate, nper, pv, fv, type):
        if rate == 0:
            return -(pv + fv) / nper
        f = Math.pow(1 + rate, nper)
        return -(pv * f + fv) * rate / ((1 + rate * type) * (f - 1))
    def fvf(rate, nper, pm, pv, type):
        if rate == 0:
            return -(pv + pm * nper)
        f = Math.pow(1 + rate, nper)
        return -(pv * f + pm * (1 + rate * type) * (f - 1) / rate)
    def finArgs(a, c, s, i):
        return [num(a, i, c, s, 0), num(a, i + 1, c, s, 0)]
    def def_fn_a_179(a, c, s):
        n = num(a, 1, c, s)
        if n == 0:
            fail(ERR.NUM)
        return pmt(num(a, 0, c, s), n, num(a, 2, c, s), num(a, 3, c, s, 0), 1 if num(a, 4, c, s, 0) else 0)
    def_("PMT", "Financial", "PMT(rate, nper, pv, [fv], [type])", "The payment for a loan or savings plan!", def_fn_a_179)
    def def_fn_a_180(a, c, s):
        return fvf(num(a, 0, c, s), num(a, 1, c, s), num(a, 2, c, s), num(a, 3, c, s, 0), 1 if num(a, 4, c, s, 0) else 0)
    def_("FV", "Financial", "FV(rate, nper, pmt, [pv], [type])", "What an investment is worth later!", def_fn_a_180)
    def def_fn_a_181(a, c, s):
        r = num(a, 0, c, s)
        n = num(a, 1, c, s)
        pm = num(a, 2, c, s)
        fv = num(a, 3, c, s, 0)
        t = 1 if num(a, 4, c, s, 0) else 0
        if r == 0:
            return -(fv + pm * n)
        f = Math.pow(1 + r, n)
        return -(fv + pm * (1 + r * t) * (f - 1) / r) / f
    def_("PV", "Financial", "PV(rate, nper, pmt, [fv], [type])", "What a stream of payments is worth now!", def_fn_a_181)
    def def_fn_a_182(a, c, s):
        r = num(a, 0, c, s)
        pm = num(a, 1, c, s)
        pv = num(a, 2, c, s)
        fv = num(a, 3, c, s, 0)
        t = 1 if num(a, 4, c, s, 0) else 0
        if r == 0:
            if pm == 0:
                fail(ERR.NUM)
            return -(pv + fv) / pm
        const k = pm * (1 + r * t) / r
        num1 = k - fv
        den = k + pv
        badNum(not num1 / den > 0 or not r > -1)
        return Math.log(num1 / den) / Math.log(1 + r)
    def_("NPER", "Financial", "NPER(rate, pmt, pv, [fv], [type])", "How many payments it takes!", def_fn_a_182)
    def def_fn_a_183(a, c, s):
        n = num(a, 0, c, s)
        pm = num(a, 1, c, s)
        pv = num(a, 2, c, s)
        fv = num(a, 3, c, s, 0)
        t = 1 if num(a, 4, c, s, 0) else 0
        r = num(a, 5, c, s, 0.1)
        cfor let i = 0; i < 100; i += 1:
            f = fvf(r, n, pm, pv, t) - fv
            h = 1e-6
            d = (fvf(r + h, n, pm, pv, t) - fvf(r - h, n, pm, pv, t)) / (2 * h)
            if not d:
                break
            nr = r - f / d
            if not isFinite(nr):
                fail(ERR.NUM)
            if Math.abs(nr - r) < 1e-12:
                return nr
            r = nr
        return fail(ERR.NUM)
    def_("RATE", "Financial", "RATE(nper, pmt, pv, [fv], [type], [guess])", "The interest rate per period!", def_fn_a_183)
    def def_fn_a_184(a, c, s):
        r = num(a, 0, c, s)
        per = Math.floor(num(a, 1, c, s))
        n = Math.floor(num(a, 2, c, s))
        pv = num(a, 3, c, s)
        fv = num(a, 4, c, s, 0)
        t = 1 if num(a, 5, c, s, 0) else 0
        badNum(per < 1 or per > n)
        return ipmtCalc(r, per, n, pv, fv, t)
    def_("IPMT", "Financial", "IPMT(rate, per, nper, pv, [fv], [type])", "The interest part of a payment!", def_fn_a_184)
    # interest in period `per` (negative when you pay it, like Excel)
    def ipmtCalc(r, per, n, pv, fv, t):
        p = pmt(r, n, pv, fv, t)
        if not t:
            return fvf(r, per - 1, p, pv, 0) * r
        if per == 1:
            return 0
        return r * (fvf(r, per - 2, p, pv, 1) - p)
    def def_fn_a_185(a, c, s):
        r = num(a, 0, c, s)
        per = Math.floor(num(a, 1, c, s))
        n = Math.floor(num(a, 2, c, s))
        pv = num(a, 3, c, s)
        fv = num(a, 4, c, s, 0)
        t = 1 if num(a, 5, c, s, 0) else 0
        badNum(per < 1 or per > n)
        return pmt(r, n, pv, fv, t) - ipmtCalc(r, per, n, pv, fv, t)
    def_("PPMT", "Financial", "PPMT(rate, per, nper, pv, [fv], [type])", "The principal part of a payment!", def_fn_a_185)
    def def_fn_a_186(a, c, s):
        r = num(a, 0, c, s)
        if r == -1:
            fail(ERR.DIV0)
        xs = nums(a.slice(1), c, s)
        def reduce_t_2(t, v, i):
            return t + v / Math.pow(1 + r, i + 1)
        return xs.reduce(reduce_t_2, 0)
    def_("NPV", "Financial", "NPV(rate, value1, [value2], ...)", "The present value of future cash flows!", def_fn_a_186)
    def irrOf(xs, guess):
        def any_x_4(x):
            return x > 0
        def any_x_5(x):
            return x < 0
        badNum(not xs.some(any_x_4) or not xs.some(any_x_5))
        r = guess
        cfor let i = 0; i < 200; i += 1:
            let f = 0
            let d = 0
            def each_v_13(v, k):
                f += v / Math.pow(1 + r, k)
                d -= k * v / Math.pow(1 + r, k + 1)
            xs.forEach(each_v_13)
            if not d:
                break
            nr = r - f / d
            if not isFinite(nr) or nr <= -1:
                break
            if Math.abs(nr - r) < 1e-12:
                return nr
            r = nr
        cfor let lo = -0.99, hi = 10, k = 0; k < 300; k += 1:
            def reduce_t_3(t, v, j):
                return t + v / Math.pow(1 + mid, j)
            def reduce_t_4(t, v, j):
                return t + v / Math.pow(1 + lo, j)
            const mid = (lo + hi) / 2
            fm = xs.reduce(reduce_t_3, 0)
            fl = xs.reduce(reduce_t_4, 0)
            if fl * fm <= 0:
                hi = mid
            else:
                lo = mid
            if hi - lo < 1e-14:
                return mid
        return fail(ERR.NUM)
    def def_fn_a_187(a, c, s):
        return irrOf(numList(a, 0, c, s), num(a, 1, c, s, 0.1))
    def_("IRR", "Financial", "IRR(values, [guess])", "The internal rate of return!", def_fn_a_187)
    def def_fn_a_188(a, c, s):
        xs = numList(a, 0, c, s)
        fr = num(a, 1, c, s)
        rr = num(a, 2, c, s)
        n = xs.length
        badNum(n < 2)
        def reduce_t_5(t, v, i):
            return t + (v * Math.pow(1 + rr, n - 1 - i) if v > 0 else 0)
        def reduce_t_6(t, v, i):
            return t + (v / Math.pow(1 + fr, i) if v < 0 else 0)
        pos = xs.reduce(reduce_t_5, 0)
        neg = xs.reduce(reduce_t_6, 0)
        if not pos or not neg:
            fail(ERR.DIV0)
        return Math.pow(-pos / neg, 1 / (n - 1)) - 1
    def_("MIRR", "Financial", "MIRR(values, finance_rate, reinvest_rate)", "The modified internal rate of return!", def_fn_a_188)
    def xCash(a, c, s):
        def keep_x_2(x):
            return typeof(x) == "number"
        v = numList(a, 1, c, s)
        d = flatM(matrix(a, 2, c, s)).filter(keep_x_2)
        if v.length != d.length or v.length < 2:
            fail(ERR.NUM)
        def map_x_9(x):
            return Math.floor(x) - Math.floor(d[0])
        return [v, d.map(map_x_9)]
    def def_fn_a_189(a, c, s):
        r = num(a, 0, c, s)
        v, d = xCash(a, c, s)
        def reduce_t_7(t, x, i):
            return t + x / Math.pow(1 + r, d[i] / 365)
        return v.reduce(reduce_t_7, 0)
    def_("XNPV", "Financial", "XNPV(rate, values, dates)", "Present value of cash flows on certain dates!", def_fn_a_189)
    def def_fn_a_190(a, c, s):
        def keep_x_3(x):
            return typeof(x) == "number"
        vv = numList(a, 0, c, s)
        dd = flatM(matrix(a, 1, c, s)).filter(keep_x_3)
        if vv.length != dd.length:
            fail(ERR.NUM)
        def any_x_6(x):
            return x > 0
        def any_x_7(x):
            return x < 0
        badNum(not vv.some(any_x_6) or not vv.some(any_x_7))
        def map_x_10(x):
            return (x - dd[0]) / 365
        t = dd.map(map_x_10)
        r = num(a, 2, c, s, 0.1)
        cfor let i = 0; i < 200; i += 1:
            let f = 0
            let d = 0
            def each_v_14(v, k):
                f += v / Math.pow(1 + r, t[k])
                d -= t[k] * v / Math.pow(1 + r, t[k] + 1)
            vv.forEach(each_v_14)
            if not d:
                break
            nr = r - f / d
            if not isFinite(nr) or nr <= -1:
                break
            if Math.abs(nr - r) < 1e-12:
                return nr
            r = nr
        return fail(ERR.NUM)
    def_("XIRR", "Financial", "XIRR(values, dates, [guess])", "The internal rate of return for dated cash flows!", def_fn_a_190)
    def def_fn_a_191(a, c, s):
        l = num(a, 2, c, s)
        if l == 0:
            fail(ERR.DIV0)
        return (num(a, 0, c, s) - num(a, 1, c, s)) / l
    def_("SLN", "Financial", "SLN(cost, salvage, life)", "Straight-line depreciation per period!", def_fn_a_191)
    def def_fn_a_192(a, c, s):
        cost = num(a, 0, c, s)
        sal = num(a, 1, c, s)
        life = num(a, 2, c, s)
        per = num(a, 3, c, s)
        badNum(life <= 0 or per < 1 or per > life)
        return (cost - sal) * (life - per + 1) * 2 / (life * (life + 1))
    def_("SYD", "Financial", "SYD(cost, salvage, life, per)", "Sum-of-years' digits depreciation!", def_fn_a_192)
    def def_fn_a_193(a, c, s):
        cost = num(a, 0, c, s)
        sal = num(a, 1, c, s)
        life = num(a, 2, c, s)
        per = num(a, 3, c, s)
        f = num(a, 4, c, s, 2)
        badNum(life <= 0 or per < 1 or per > life or cost < 0 or sal < 0)
        book = cost
        d = 0
        cfor let p = 1; p <= per; p += 1:
            d = Math.min(book * f / life, Math.max(0, book - sal))
            book -= d
        return d
    def_("DDB", "Financial", "DDB(cost, salvage, life, period, [factor])", "Double-declining balance depreciation!", def_fn_a_193)
    def def_fn_a_194(a, c, s):
        n = Math.floor(num(a, 1, c, s))
        r = num(a, 0, c, s)
        badNum(r <= 0 or n < 1)
        return Math.pow(1 + r / n, n) - 1
    def_("EFFECT", "Financial", "EFFECT(nominal_rate, periods)", "The effective yearly interest rate!", def_fn_a_194)
    def def_fn_a_195(a, c, s):
        n = Math.floor(num(a, 1, c, s))
        r = num(a, 0, c, s)
        badNum(r <= 0 or n < 1)
        return n * (Math.pow(1 + r, 1 / n) - 1)
    def_("NOMINAL", "Financial", "NOMINAL(effect_rate, periods)", "The nominal yearly interest rate!", def_fn_a_195)
    def def_fn_a_196(a, c, s):
        r = num(a, 0, c, s)
        n = Math.floor(num(a, 1, c, s))
        pv = num(a, 2, c, s)
        st = Math.floor(num(a, 3, c, s))
        en = Math.floor(num(a, 4, c, s))
        t = 1 if num(a, 5, c, s) else 0
        badNum(r <= 0 or n <= 0 or pv <= 0 or st < 1 or en < st or en > n)
        tot = 0
        cfor let p = st; p <= en; p += 1:
            tot += ipmtCalc(r, p, n, pv, 0, t)
        return tot
    def_("CUMIPMT", "Financial", "CUMIPMT(rate, nper, pv, start, end, type)", "Interest paid between two periods!", def_fn_a_196)
    def def_fn_a_197(a, c, s):
        r = num(a, 0, c, s)
        n = Math.floor(num(a, 1, c, s))
        pv = num(a, 2, c, s)
        st = Math.floor(num(a, 3, c, s))
        en = Math.floor(num(a, 4, c, s))
        t = 1 if num(a, 5, c, s) else 0
        badNum(r <= 0 or n <= 0 or pv <= 0 or st < 1 or en < st or en > n)
        tot = 0
        cfor let p = st; p <= en; p += 1:
            tot += pmt(r, n, pv, 0, t) - ipmtCalc(r, p, n, pv, 0, t)
        return tot
    def_("CUMPRINC", "Financial", "CUMPRINC(rate, nper, pv, start, end, type)", "Principal paid between two periods!", def_fn_a_197)
    def def_fn_a_198(a, c, s):
        def reduce_t_8(t, r):
            return t * (1 + r)
        return numList(a, 1, c, s).reduce(reduce_t_8, num(a, 0, c, s))
    def_("FVSCHEDULE", "Financial", "FVSCHEDULE(principal, schedule)", "A value grown by a list of rates!", def_fn_a_198)
    # ---------- text ----------
    def def_fn_a_199(a, c, s):
        return argStr(a, 0, c, s).replace(regex(r"[\u0000-\u001f]", "g"), "")
    def_("CLEAN", "Text", "CLEAN(text)", "Removes non-printing characters!", def_fn_a_199)
    def def_fn_a_200(a, c, s):
        r = ""
        def each_fn_v_9(v):
            r += toStr(v)
        each(a, c, s, each_fn_v_9)
        return r
    def_("CONCATENATE", "Text", "CONCATENATE(text1, [text2], ...)", "Joins text together!", def_fn_a_200)
    def withCommas(n, d):
        f = Math.abs(n).toFixed(d)
        i, dec = f.split(".")
        return ("-" if n < 0 else "") + i.replace(regex(r"\B(?=(\d{3})+(?!\d))", "g"), ",") + ("." + dec if dec else "")
    def def_fn_a_201(a, c, s):
        d = Math.max(0, Math.floor(num(a, 1, c, s, 2)))
        n = Math.round(num(a, 0, c, s) * Math.pow(10, d) + 1e-9 * Math.sign(num(a, 0, c, s))) / Math.pow(10, d)
        return n.toFixed(d) if toBool(arg(a, 2, c, s, False)) else withCommas(n, d)
    def_("FIXED", "Text", "FIXED(number, [decimals], [no_commas])", "A number as text with set decimals!", def_fn_a_201)
    def def_fn_a_202(a, c, s):
        d = Math.max(0, Math.floor(num(a, 1, c, s, 2)))
        n = num(a, 0, c, s)
        t = withCommas(Math.abs(n), d)
        return "-$" + t if n < 0 else "$" + t
    def_("DOLLAR", "Text", "DOLLAR(number, [decimals])", "A number as text with a $ sign!", def_fn_a_202)
    def def_fn_a_203(a, c, s):
        t = argStr(a, 0, c, s).replace(regex(r"\s", "g"), "")
        dec = argStr(a, 1, c, s, ".")
        grp = argStr(a, 2, c, s, ",")
        if t == "":
            return 0
        if grp:
            t = t.split(grp).join("")
        if dec != ".":
            t = t.split(dec).join(".")
        pct = 0
        while t.endsWith("%"):
            pct += 1
            t = t.slice(0, -1)
        v = Number(t)
        if not isFinite(v) or t == "":
            fail(ERR.VALUE)
        return v / Math.pow(100, pct)
    def_("NUMBERVALUE", "Text", "NUMBERVALUE(text, [decimal_separator], [group_separator])", "Text as a number, whatever the separators!", def_fn_a_203)
    def splitAt(text, delim, inst, ci):
        if delim == "":
            return None
        hay = text.toLowerCase() if ci else text
        nd = delim.toLowerCase() if ci else delim
        idx = []
        p = 0
        cfor ; ; :
            i = hay.indexOf(nd, p)
            if i < 0:
                break
            idx.push(i)
            p = i + nd.length
        if not inst or Math.abs(inst) > idx.length:
            return None
        return idx[inst - 1] if inst > 0 else idx[idx.length + inst]
    def def_fn_a_204(a, c, s):
        t = argStr(a, 0, c, s)
        d = argStr(a, 1, c, s)
        i = Math.floor(num(a, 2, c, s, 1))
        at = splitAt(t, d, i, num(a, 3, c, s, 0) == 1)
        if at is null:
            if a[4] and a[4].t != "empty":
                return c.scalar(a[4], s)
            return fail(ERR.NA)
        return t.slice(0, at)
    def_("TEXTBEFORE", "Text", "TEXTBEFORE(text, delimiter, [instance], [match_mode], [if_not_found])", "The text before a delimiter!", def_fn_a_204)
    def def_fn_a_205(a, c, s):
        t = argStr(a, 0, c, s)
        d = argStr(a, 1, c, s)
        i = Math.floor(num(a, 2, c, s, 1))
        at = splitAt(t, d, i, num(a, 3, c, s, 0) == 1)
        if at is null:
            if a[4] and a[4].t != "empty":
                return c.scalar(a[4], s)
            return fail(ERR.NA)
        return t.slice(at + d.length)
    def_("TEXTAFTER", "Text", "TEXTAFTER(text, delimiter, [instance], [match_mode], [if_not_found])", "The text after a delimiter!", def_fn_a_205)
    def def_fn_a_206(a, c, s):
        n = Math.floor(num(a, 0, c, s))
        if n < 1 or n > 1114111:
            fail(ERR.VALUE)
        return String.fromCodePoint(n)
    def_("UNICHAR", "Text", "UNICHAR(number)", "The character for a Unicode number!", def_fn_a_206)
    def def_fn_a_207(a, c, s):
        t = argStr(a, 0, c, s)
        if not t:
            fail(ERR.VALUE)
        return t.codePointAt(0)
    def_("UNICODE", "Text", "UNICODE(text)", "The Unicode number of the first character!", def_fn_a_207)
    def def_fn_a_208(a, c, s):
        v = arg(a, 0, c, s, "")
        return v if typeof(v) == "string" else ""
    def_("T", "Text", "T(value)", "The value if it is text, else nothing!", def_fn_a_208)
    def def_fn_a_209(a, c, s):
        v = arg(a, 0, c, s, 0)
        return v if typeof(v) == "number" else ((1 if v else 0) if typeof(v) == "boolean" else 0)
    def_("N", "Info", "N(value)", "The value as a number!", def_fn_a_209)
    def rx(p, f):
        try:
            return RegExp(p, f)
        except Exception as e:
            return fail(ERR.VALUE)
    def def_fn_a_210(a, c, s):
        return rx(argStr(a, 1, c, s), "i" if num(a, 2, c, s, 0) == 1 else "").test(argStr(a, 0, c, s))
    def_("REGEXTEST", "Text", "REGEXTEST(text, pattern, [case_sensitivity])", "TRUE if the text matches a pattern!", def_fn_a_210)
    def def_fn_a_211(a, c, s):
        m = rx(argStr(a, 1, c, s), "i" if num(a, 2, c, s, 0) == 1 else "").exec(argStr(a, 0, c, s))
        return m[0] if m else fail(ERR.NA)
    def_("REGEXEXTRACT", "Text", "REGEXEXTRACT(text, pattern, [case_sensitivity])", "The first part of the text that matches a pattern!", def_fn_a_211)
    def def_fn_a_212(a, c, s):
        o = Math.floor(num(a, 3, c, s, 0))
        re = rx(argStr(a, 1, c, s), ("g" if o == 0 else "") + ("i" if num(a, 4, c, s, 0) == 1 else ""))
        return argStr(a, 0, c, s).replace(re, argStr(a, 2, c, s))
    def_("REGEXREPLACE", "Text", "REGEXREPLACE(text, pattern, replacement, [occurrence], [case_sensitivity])", "Replaces what matches a pattern!", def_fn_a_212)
    # ---------- dates ----------
    def ymd(n):
        d = serialToDate(n)
        return [d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()]
    def def_fn_a_213(a, c, s):
        s0 = Math.floor(num(a, 0, c, s))
        e0 = Math.floor(num(a, 1, c, s))
        u = argStr(a, 2, c, s).toUpperCase()
        badNum(e0 < s0)
        y1, m1, d1 = ymd(s0)
        y2, m2, d2 = ymd(e0)
        months = (y2 - y1) * 12 + (m2 - m1) - (1 if d2 < d1 else 0)
        if u == "Y":
            return Math.floor(months / 12)
        if u == "M":
            return months
        if u == "D":
            return e0 - s0
        if u == "YM":
            return (months % 12 + 12) % 12
        if u == "MD":
            dd = d2 - d1
            if dd < 0:
                dd += Date(Date.UTC(y2, m2 - 1, 0)).getUTCDate()
            return dd
        if u == "YD":
            sy = Math.floor(months / 12)
            base = Date.UTC(y1 + sy, m1 - 1, d1)
            return Math.round((EPOCH + e0 * DAY_MS - base) / DAY_MS)
        return fail(ERR.NUM)
    def_("DATEDIF", "Date", "DATEDIF(start_date, end_date, unit)", "The gap between two dates in years (Y), months (M), days (D), or YM, YD, MD!", def_fn_a_213)
    def weekNum(n, mode):
        const [y] = ymd(n)
        jan1 = dateToSerial(y, 1, 1)
        startDay = 1 if mode == 2 or mode == 11 else (2 if mode == 12 else (3 if mode == 13 else (4 if mode == 14 else (5 if mode == 15 else (6 if mode == 16 else (0 if mode == 17 else 0))))))
        wd1 = serialToDate(jan1).getUTCDay()
        offset = (wd1 - startDay + 7) % 7
        return Math.floor((n - jan1 + offset) / 7) + 1
    def def_fn_a_214(a, c, s):
        t = Math.floor(num(a, 1, c, s, 1))
        if t == 21:
            return isoWeek(Math.floor(num(a, 0, c, s)))
        return weekNum(Math.floor(num(a, 0, c, s)), t)
    def_("WEEKNUM", "Date", "WEEKNUM(date, [type])", "The week of the year!", def_fn_a_214)
    def isoWeek(n):
        d = serialToDate(n)
        day = (d.getUTCDay() + 6) % 7
        th = Date(d.getTime() + (3 - day) * DAY_MS)
        y = th.getUTCFullYear()
        jan4 = Date.UTC(y, 0, 4)
        w1 = jan4 - (Date(jan4).getUTCDay() + 6) % 7 * DAY_MS
        return Math.floor((th.getTime() - w1) / (7 * DAY_MS)) + 1
    def def_fn_a_215(a, c, s):
        return isoWeek(Math.floor(num(a, 0, c, s)))
    def_("ISOWEEKNUM", "Date", "ISOWEEKNUM(date)", "The ISO week of the year!", def_fn_a_215)
    def holidays(a, i, c, s):
        def keep_x_4(x):
            return typeof(x) == "number"
        return Set(flatM(matrix(a, i, c, s)).filter(keep_x_4).map(Math.floor)) if a[i] and a[i].t != "empty" else Set()
    def def_fn_a_216(a, c, s):
        d = Math.floor(num(a, 0, c, s))
        n = Math.trunc(num(a, 1, c, s))
        hol = holidays(a, 2, c, s)
        step = -1 if n < 0 else 1
        while n != 0:
            d += step
            w = serialToDate(d).getUTCDay()
            if w != 0 and w != 6 and not hol.has(d):
                n -= step
        return d
    def_("WORKDAY", "Date", "WORKDAY(start_date, days, [holidays])", "A date some working days away!", def_fn_a_216)
    def def_fn_a_217(a, c, s):
        x = Math.floor(num(a, 0, c, s))
        y = Math.floor(num(a, 1, c, s))
        sign = 1
        hol = holidays(a, 2, c, s)
        if y < x:
            t = x
            x = y
            y = t
            sign = -1
        n = 0
        cfor let d = x; d <= y and d - x < 100000; d += 1:
            w = serialToDate(d).getUTCDay()
            if w != 0 and w != 6 and not hol.has(d):
                n += 1
        return n * sign
    def_("NETWORKDAYS.HOL", "Date", "NETWORKDAYS.HOL(start_date, end_date, holidays)", "Working days between two dates, minus holidays!", def_fn_a_217)
    def def_fn_a_218(a, c, s):
        y1, m1, d1 = ymd(Math.floor(num(a, 0, c, s)))
        y2, m2, d2 = ymd(Math.floor(num(a, 1, c, s)))
        eu = toBool(arg(a, 2, c, s, False))
        if eu:
            if d1 == 31:
                d1 = 30
            if d2 == 31:
                d2 = 30
        else:
            def fn_y(y, m, d):
                return d == Date(Date.UTC(y, m, 0)).getUTCDate()
            last = fn_y
            if m1 == 2 and last(y1, m1, d1):
                d1 = 30
            if d1 == 31:
                d1 = 30
            if d2 == 31 and d1 >= 30:
                d2 = 30
        return (y2 - y1) * 360 + (m2 - m1) * 30 + (d2 - d1)
    def_("DAYS360", "Date", "DAYS360(start_date, end_date, [method])", "Days between dates on a 360-day year!", def_fn_a_218)
    def def_fn_a_219(a, c, s):
        s0 = Math.floor(num(a, 0, c, s))
        e0 = Math.floor(num(a, 1, c, s))
        basis = Math.floor(num(a, 2, c, s, 0))
        if e0 < s0:
            t = s0
            s0 = e0
            e0 = t
        y1, m1, d1 = ymd(s0)
        y2, m2, d2 = ymd(e0)
        if basis == 0 or basis == 4:
            dd1 = d1
            dd2 = d2
            if basis == 4:
                if dd1 == 31:
                    dd1 = 30
                if dd2 == 31:
                    dd2 = 30
            else:
                def fn_y_2(y, m, d):
                    return d == Date(Date.UTC(y, m, 0)).getUTCDate()
                last = fn_y_2
                if m1 == 2 and last(y1, m1, d1):
                    dd1 = 30
                    if m2 == 2 and last(y2, m2, d2):
                        dd2 = 30
                if dd1 == 31:
                    dd1 = 30
                if dd2 == 31 and dd1 >= 30:
                    dd2 = 30
            return ((y2 - y1) * 360 + (m2 - m1) * 30 + (dd2 - dd1)) / 360
        if basis == 2:
            return (e0 - s0) / 360
        if basis == 3:
            return (e0 - s0) / 365
        if basis == 1:
            def fn_y_3(y):
                return y % 4 == 0 and y % 100 != 0 or y % 400 == 0
            leap = fn_y_3
            days = 0
            n = 0
            cfor let y = y1; y <= y2; y += 1:
                days += 366 if leap(y) else 365
                n += 1
            return (e0 - s0) / (days / n)
        return fail(ERR.NUM)
    def_("YEARFRAC", "Date", "YEARFRAC(start_date, end_date, [basis])", "The part of a year between two dates!", def_fn_a_219)
    def def_fn_a_220(a, c, s):
        m = regex(r"^\s*(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM)?\s*$", "i").exec(argStr(a, 0, c, s))
        if not m:
            fail(ERR.VALUE)
        h = +m[1]
        if m[4]:
            h = h % 12 + (12 if m[4].toUpperCase() == "PM" else 0)
        return (h * 3600 + +m[2] * 60 + (+m[3] or 0)) / 86400
    def_("TIMEVALUE", "Date", "TIMEVALUE(text)", "Time text as a fraction of a day!", def_fn_a_220)
    # ---------- information, lookup ----------
    def def_fn_a_221(a, c, s):
        link = argStr(a, 0, c, s)
        return arg(a, 1, c, s, "") if a[1] and a[1].t != "empty" else link
    def_("HYPERLINK", "Lookup", "HYPERLINK(link_location, [friendly_name])", "A cell that opens a link (Ctrl/Cmd+click)!", def_fn_a_221)
    def def_fn_a_222(a, c, s):
        return typeof(arg(a, 0, c, s, None)) != "string"
    def_("ISNONTEXT", "Info", "ISNONTEXT(value)", "TRUE if the value is not text!", def_fn_a_222)
    def def_fn_a_223(a, c, s):
        try:
            arg(a, 0, c, s, None)
            return False
        except Exception as e:
            return isErr(e) and e != ERR.NA
    def_("ISERR", "Info", "ISERR(value)", "TRUE for any error except #N/A!", def_fn_a_223)
    def def_fn_a_224(a, c, s):
        try:
            v = arg(a, 0, c, s, None)
            return 2 if typeof(v) == "string" else (4 if typeof(v) == "boolean" else 1)
        except Exception as e:
            if isErr(e):
                return 16
            raise e
    def_("TYPE", "Info", "TYPE(value)", "1 number, 2 text, 4 logical, 16 error!", def_fn_a_224)
    def def_fn_a_225(a, c, s):
        try:
            arg(a, 0, c, s, None)
            return fail(ERR.NA)
        except Exception as e:
            const k = {"#NULL!": 1, "#DIV/0!": 2, "#VALUE!": 3, "#REF!": 4, "#NAME?": 5, "#NUM!": 6, "#N/A": 7}[e and e.code]
            if k:
                return k
            raise e
    def_("ERROR.TYPE", "Info", "ERROR.TYPE(error_val)", "A number for each kind of error!", def_fn_a_225)
    def def_fn_a_226(a, c, s):
        v = arg(a, 0, c, s)
        list = flatM(matrix(a, 1, c, s))
        mode = Math.floor(num(a, 2, c, s, 0))
        back = num(a, 3, c, s, 1) < 0
        def map_4(_, i):
            return i
        idx = list.map(map_4)
        if back:
            idx.reverse()
        if mode == 2:
            t = criterion(argStr(a, 0, c, s))
            for i in idx:
                if t(list[i]):
                    return i + 1
            return fail(ERR.NA)
        best = -1
        for i in idx:
            x = list[i]
            if x is null:
                continue
            cmp = compare(x, v)
            if cmp == 0:
                return i + 1
            if mode == -1 and cmp < 0 and (best < 0 or compare(x, list[best]) > 0):
                best = i
            if mode == 1 and cmp > 0 and (best < 0 or compare(x, list[best]) < 0):
                best = i
        return best + 1 if best >= 0 else fail(ERR.NA)
    def_("XMATCH", "Lookup", "XMATCH(value, lookup_array, [match_mode], [search_mode])", "The position of a value in a list!", def_fn_a_226)
    def def_fn_a_227(a, c, s):
        v = arg(a, 0, c, s)
        look = flatM(matrix(a, 1, c, s))
        res = flatM(matrix(a, 2, c, s)) if a[2] and a[2].t != "empty" else look
        at = -1
        cfor let i = 0; i < look.length; i += 1:
            if look[i] is null:
                continue
            if compare(look[i], v) <= 0:
                at = i
            else:
                break
        return fail(ERR.NA) if at < 0 or at >= res.length else res[at]
    def_("LOOKUP", "Lookup", "LOOKUP(value, lookup_vector, [result_vector])", "Finds the last value at or below the one you give!", def_fn_a_227)
    def colLetters(n):
        t = ""
        cfor ; n > 0; n = Math.floor((n - 1) / 26):
            t = String.fromCharCode(65 + (n - 1) % 26) + t
        return t
    def def_fn_a_228(a, c, s):
        r = Math.floor(num(a, 0, c, s))
        col = Math.floor(num(a, 1, c, s))
        t = Math.floor(num(a, 2, c, s, 1))
        badNum(r < 1 or col < 1 or t < 1 or t > 4)
        addr = ("$" if t == 1 or t == 2 else "") + colLetters(col) + ("$" if t == 1 or t == 3 else "") + r
        sh = argStr(a, 4, c, s) if a[4] and a[4].t != "empty" else ""
        return (("'" + sh + "'" if regex(r"[^A-Za-z0-9_]", "").test(sh) else sh) + "!" if sh else "") + addr
    def_("ADDRESS", "Lookup", "ADDRESS(row, column, [abs_num], [a1], [sheet])", "A cell's address as text!", def_fn_a_228)
    def plain(v):
        return v.code if isErr(v) else v
    def evaluateSheet(data):
        res = evaluateWorkbook([{"name": "Sheet1", "data": data or {}}]).values[0]
        out = {}
        for k in Object.keys(res):
            out[k] = plain(res[k])
        return out
    def computeFormula(formula, data):
        s = String(formula)
        if not s.startsWith("="):
            return formula
        ctx = Ctx([{"name": "Sheet1", "data": data or {}}])
        node = parseFormula(s.slice(1))
        if isErr(node):
            return node.code
        try:
            v = ctx.evalNode(node, 0)
            if isRange(v):
                v = implicit(v)
            return plain(0 if v is null else v)
        except Exception as e:
            return e.code if isErr(e) else "#VALUE!"
    def columnStats(values):
        if not values or values.length == 0:
            return {"count": 0, "sum": 0, "mean": 0, "min": 0, "max": 0}
        def reduce_a_3(a, b):
            return a + b
        sum = values.reduce(reduce_a_3, 0)
        return {"count": values.length, "sum": sum, "mean": sum / values.length, "min": Math.min(*values), "max": Math.max(*values)}
    FormulaEngine = {"colToIndex": colToIndex, "indexToCol": indexToCol, "parseCellRef": parseCellRef, "cellId": cellId, "getRangeValues": getRangeValues, "computeFormula": computeFormula, "evaluateSheet": evaluateSheet, "columnStats": columnStats, "evaluateWorkbook": evaluateWorkbook, "parseLiteral": parseLiteral, "formatPattern": formatPattern, "isErr": isErr, "shiftFormula": shiftFormula, "adjustFormula": adjustFormula, "moveRefs": moveRefs, "renameSheetInFormula": renameSheetInFormula, "refsIn": refsIn, "tokensOf": tokensOf, "isValidFormula": isValidFormula, "isFormulaText": isFormulaText, "functionList": functionList, "dateToSerial": dateToSerial, "serialToDate": serialToDate}
    if typeof(module) != "undefined" and module.exports:
        module.exports = FormulaEngine
    root.FormulaEngine = FormulaEngine
fn_root_puv0(window if typeof(window) != "undefined" else globalThis)
