# radix: js
# Flowbin formulas (Unlicense / CC0): a "formula" column computes a value from the other columns of the same row.
# Example:  {Value} * 2   if({Stage} == "Done", "Shipped", concat("Due in ", daysUntil({Due}), " days"))
# A safe small interpreter (no eval): numbers, text in quotes, {Column} names, + - * / % ^, comparisons, and, or, not, and the functions below.
def fn_root_1d8y(root):
    use strict
    FB = root.Flowbin
    def num(v):
        if v == "" or v == None:
            return 0
        n = Number(v)
        return 0 if isNaN(n) else n
    str = lambda v: "" if v == None else (v.join(", ") if Array.isArray(v) else (("true" if v else "false") if typeof(v) == "boolean" else String(v)))
    days = lambda a, b: Math.round((new Date(FB.parseDate(a) + "T12:00:00") - new Date(FB.parseDate(b) + "T12:00:00")) / 86400000)
    def fn_a(a, d):
        p = Math.pow(10, d or 0)
        return Math.round(num(a) * p) / p
    def fn_d(d):
        x = FB.parseDate(d)
        return new Date(x + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": "numeric"}) if x else ""
    FN = {"if": lambda c, a, b: a if c else b, "and": lambda *a: a.every(Boolean), "or": lambda *a: a.some(Boolean), "not": lambda a: not a, "concat": lambda *a: a.map(str).join(""), "round": fn_a, "floor": lambda a: Math.floor(num(a)), "ceil": lambda a: Math.ceil(num(a)), "abs": lambda a: Math.abs(num(a)), "min": lambda *a: Math.min(*a.map(num)), "max": lambda *a: Math.max(*a.map(num)), "sum": lambda *a: a.reduce(lambda s, x: s + num(x), 0), "avg": lambda *a: a.reduce(lambda s, x: s + num(x), 0) / a.length if a.length else 0, "len": lambda a: str(a).length, "upper": lambda a: str(a).toUpperCase(), "lower": lambda a: str(a).toLowerCase(), "trim": lambda a: str(a).trim(), "contains": lambda a, b: str(a).toLowerCase().includes(str(b).toLowerCase()), "replace": lambda a, b, c: str(a).split(str(b)).join(str(c)), "empty": lambda a: a == None or a == "" or Array.isArray(a) and not a.length or a == False, "today": lambda: FB.today(), "daysUntil": lambda d: days(d, FB.today()) if FB.parseDate(d) else "", "daysBetween": lambda a, b: days(b, a) if FB.parseDate(a) and FB.parseDate(b) else "", "formatDate": fn_d, "number": lambda a: num(a), "text": lambda a: str(a), "clamp": lambda a, lo, hi: Math.min(Math.max(num(a), num(lo)), num(hi)), "year": lambda d: +FB.parseDate(d).slice(0, 4) if FB.parseDate(d) else "", "month": lambda d: +FB.parseDate(d).slice(5, 7) if FB.parseDate(d) else "", "pad": lambda a, n: str(a).padStart(num(n), "0")}
    def tokenize(src):
        t = []
        i = 0
        while i < src.length:
            const c = src[i]
            if regex(r"\s", "").test(c):
                i += 1
                continue
            if c == "{":
                const j = src.indexOf("}", i)
                if j < 0:
                    raise new Error("Missing }")
                t.push({"k": "prop", "v": src.slice(i + 1, j).trim()})
                i = j + 1
                continue
            if c == "\"" or c == "'":
                let j = i + 1
                let s = ""
                while j < src.length and src[j] != c:
                    if src[j] == "\\":
                        j += 1
                    s += src[j]
                    j += 1
                if j >= src.length:
                    raise new Error("Missing quote")
                t.push({"k": "str", "v": s})
                i = j + 1
                continue
            const m = regex(r"^(\d+\.?\d*|\.\d+)", "").exec(src.slice(i))
            if m:
                t.push({"k": "num", "v": parseFloat(m[1])})
                i += m[1].length
                continue
            const id = regex(r"^[A-Za-z_][A-Za-z0-9_]*", "").exec(src.slice(i))
            if id:
                t.push({"k": "id", "v": id[0]})
                i += id[0].length
                continue
            const op = regex(r"^(==|!=|<=|>=|&&|\|\||[+\-*\/%^<>(),!])", "").exec(src.slice(i))
            if op:
                t.push({"k": "op", "v": op[1]})
                i += op[1].length
                continue
            raise new Error("Unexpected \"" + c + "\"")
        return t
    def parse(src):
        t = tokenize(src)
        p = 0
        peek = lambda: t[p]
        eat = lambda: t[(p++)]
        isOp = lambda v: t[p] and t[p].k == "op" and t[p].v == v
        def prim():
            x = eat()
            if not x:
                raise new Error("Incomplete formula")
            if x.k == "num":
                return {"n": "n", "v": x.v}
            if x.k == "str":
                return {"n": "s", "v": x.v}
            if x.k == "prop":
                return {"n": "p", "v": x.v}
            if x.k == "id":
                if isOp("("):
                    eat()
                    const args = []
                    if not isOp(")"):
                        do:
                            args.push(expr())
                        while isOp(",") and eat()
                    if not isOp(")"):
                        raise new Error("Missing )")
                    eat()
                    if not FN[x.v]:
                        raise new Error("Unknown function " + x.v)
                    return {"n": "f", "v": x.v, "a": args}
                if x.v == "true":
                    return {"n": "s", "v": True}
                if x.v == "false":
                    return {"n": "s", "v": False}
                if x.v == "prop":
                    raise new Error("Use {Name} for columns")
                raise new Error("Unknown word " + x.v)
            if x.k == "op" and x.v == "(":
                const e = expr()
                if not isOp(")"):
                    raise new Error("Missing )")
                eat()
                return e
            if x.k == "op" and (x.v == "-" or x.v == "!"):
                return {"n": "u", "v": x.v, "a": prim()}
            raise new Error("Unexpected " + x.v)
        def pow():
            a = prim()
            while isOp("^"):
                eat()
                a = {"n": "b", "v": "^", "a": a, "b": prim()}
            return a
        def bin(next, ops):
            def fn_3():
                a = next()
                while peek() and peek().k == "op" and ops.includes(peek().v):
                    const o = eat().v
                    a = {"n": "b", "v": o, "a": a, "b": next()}
                return a
            return fn_3
        mul = bin(pow, ["*", "/", "%"])
        add = bin(mul, ["+", "-"])
        cmp = bin(add, ["<", ">", "<=", ">="])
        eq = bin(cmp, ["==", "!="])
        and_ = bin(eq, ["&&"])
        or_ = bin(and_, ["||"])
        expr = or_
        tree = expr()
        if p < t.length:
            raise new Error("Unexpected " + t[p].v)
        return tree
    cache = new Map()
    def run(n, get):
        switch n.n:
            case "n", "s":
                return n.v
            case "p":
                return get(n.v)
            case "u":
                return -num(run(n.a, get)) if n.v == "-" else not run(n.a, get)
            case "f":
                block:
                    if n.v == "if":
                        return run(n.a[1] or {"n": "s", "v": ""}, get) if run(n.a[0], get) else run(n.a[2] or {"n": "s", "v": ""}, get)
                    return FN[n.v](*n.a.map(lambda x: run(x, get)))
            case "b":
                block:
                    const a = run(n.a, get)
                    if n.v == "&&":
                        return a and run(n.b, get)
                    if n.v == "||":
                        return a or run(n.b, get)
                    const b = run(n.b, get)
                    switch n.v:
                        case "+":
                            return str(a) + str(b) if typeof(a) == "string" or typeof(b) == "string" else num(a) + num(b)
                        case "-":
                            return num(a) - num(b)
                        case "*":
                            return num(a) * num(b)
                        case "/":
                            return "" if num(b) == 0 else num(a) / num(b)
                        case "%":
                            return "" if num(b) == 0 else num(a) % num(b)
                        case "^":
                            return Math.pow(num(a), num(b))
                        case "==":
                            return str(a).toLowerCase() == str(b).toLowerCase()
                        case "!=":
                            return str(a).toLowerCase() != str(b).toLowerCase()
                        case "<":
                            return a < b or num(a) < num(b) and typeof(a) != "string"
                        case ">":
                            return a > b or num(a) > num(b) and typeof(a) != "string"
                        case "<=":
                            return a <= b
                        case ">=":
                            return a >= b
        return ""
    # the value of a formula column for one row ('' with an error text kept in .error)
    def evaluate(db, prop, row):
        src = String(prop.expr or "").trim()
        if not src:
            return {"value": ""}
        try:
            let tree = cache.get(src)
            if not tree:
                tree = parse(src)
                if cache.size > 300:
                    cache.clear()
                cache.set(src, tree)
            def fn_name(name):
                p = FB.propBy(db, name)
                if not p:
                    raise new Error("No column named " + name)
                if p.type == "formula":
                    return ""
                const v = row.cells[p.id]
                return row.cells.title or "" if p.type == "title" else v
            const get = fn_name
            let v = run(tree, get)
            if typeof(v) == "number" and not isFinite(v):
                v = ""
            if typeof(v) == "number":
                v = Math.round(v * 1e6) / 1e6
            return {"value": v}
        except Exception as e:
            return {"value": "", "error": e.message}
    FB.formula = {"evaluate": evaluate, "parse": parse, "FN": Object.keys(FN)}
    # the value of ANY cell as the app sees it (formula columns are computed)
    # links to rows of another database show as the titles of those rows; a rollup computes from the linked rows
    def linked(db, relProp, row):
        t = FB.get(relProp.db)
        if not t or t.type != "database":
            return []
        ids = row.cells[relProp.id] or []
        return ids.map(lambda id: t.rows.find(lambda r: r.id == id)).filter(Boolean)
    def rollup(db, prop, row):
        rel = db.props.find(lambda p: p.id == prop.rel)
        if not rel:
            return ""
        t = FB.get(rel.db)
        if not t:
            return ""
        rows = linked(db, rel, row)
        tp = t.props.find(lambda p: p.id == prop.target) or t.props[0]
        vals = rows.map(lambda r: r.cells.title if tp.type == "title" else FB.cellVal(t, tp, r))
        nums = vals.map(lambda v: NaN if v == "" or v == None else Number(v)).filter(lambda n: not isNaN(n))
        r2 = lambda n: Math.round(n * 100) / 100
        switch prop.fn:
            case "count":
                return rows.length
            case "sum":
                return r2(nums.reduce(lambda s, x: s + x, 0))
            case "avg":
                return r2(nums.reduce(lambda s, x: s + x, 0) / nums.length) if nums.length else ""
            case "min":
                return Math.min(*nums) if nums.length else ""
            case "max":
                return Math.max(*nums) if nums.length else ""
            case "percent":
                return Math.round(vals.filter(Boolean).length / rows.length * 100) + "%" if rows.length else ""
            case "list":
                return vals.filter(lambda v: v != "" and v != None).map(lambda v: v.join(", ") if Array.isArray(v) else String(v))
        return ""
    def fn_db(db, prop, row):
        if prop.type == "formula":
            return evaluate(db, prop, row).value
        if prop.type == "relation":
            return linked(db, prop, row).map(lambda r: r.cells.title or "Untitled")
        if prop.type == "rollup":
            return rollup(db, prop, row)
        return row.cells[prop.id]
    FB.cellVal = fn_db
    FB.linkedRows = linked
fn_root_1d8y(window if typeof(window) != "undefined" else globalThis)
