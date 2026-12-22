# radix: js
# PluginScript: a small Python-like language for Radii plugins. Written for Radii Office (no outside code). A script can only use what the app hands it
# (toast, command, the document, the design...). It cannot reach the page, the network or the browser by itself, and it stops when it runs too long.
# Supported: numbers, strings (and f-strings), True/False/None, lists, dicts, if/elif/else, while, for, break/continue, def (defaults, keyword arguments, *args),
# lambda, return, try/except, raise, decorators (@command("Label")), list and dict comprehensions, slices, unpacking, in/not in/is, and/or/not, ternary, and a good
# set of Python methods and built-ins. Indentation makes blocks, exactly like Python. Uncopyright.
def fn_root_xnri(root):
    use strict
    PS = (root.PluginScript := root.PluginScript or {})
    @function
    def PSError(msg, line):
        this.message = msg
        this.line = line or 0
        this.ps = True
    @function
    def to_string():
        return ("Line " + this.line + ": " if this.line else "") + this.message
    PSError.prototype.toString = to_string
    # ================= the tokenizer =================
    KEYWORDS = {"def": 1, "return": 1, "if": 1, "elif": 1, "else": 1, "while": 1, "for": 1, "in": 1, "break": 1, "continue": 1, "pass": 1, "and": 1, "or": 1, "not": 1, "is": 1, "lambda": 1, "try": 1, "except": 1, "finally": 1, "raise": 1, "global": 1, "import": 1, "from": 1, "as": 1, "del": 1}
    OPS3 = ["**=", "//=", "..."]
    OPS2 = ["==", "!=", "<=", ">=", "+=", "-=", "*=", "/=", "%=", "//", "**", "->"]
    def tokenize(src):
        toks = []
        line = 1
        i = 0
        n = src.length
        indents = [0]
        depth = 0
        atStart = True
        def fn_t(t, v, extra):
            k = {"t": t, "v": v, "line": line}
            if extra:
                forin x in extra:
                    k[x] = extra[x]
            toks.push(k)
        push = fn_t
        src = src.replace(regex(r"\r\n?", "g"), "\n")
        n = src.length
        while i < n:
            if atStart and depth == 0:
                var w = 0
                var j = i
                while j < n and (src[j] == " " or src[j] == "\t"):
                    w += 4 if src[j] == "\t" else 1
                    j += 1
                if j >= n:
                    i = j
                    break
                if src[j] == "\n":
                    i = j + 1
                    line += 1
                    continue
                if src[j] == "#":
                    while j < n and src[j] != "\n":
                        j += 1
                    i = j
                    continue
                if w > indents[indents.length - 1]:
                    indents.push(w)
                    push("INDENT")
                else:
                    while w < indents[indents.length - 1]:
                        indents.pop()
                        push("DEDENT")
                        if w > indents[indents.length - 1]:
                            raise new PSError("The indentation does not line up", line)
                i = j
                atStart = False
            var c = src[i]
            if c == "\n":
                i += 1
                if depth == 0:
                    if toks.length and toks[toks.length - 1].t != "NEWLINE":
                        push("NEWLINE")
                    atStart = True
                line += 1
                continue
            if c == " " or c == "\t":
                i += 1
                continue
            if c == "#":
                while i < n and src[i] != "\n":
                    i += 1
                continue
            if c == "\\" and src[i + 1] == "\n":
                i += 2
                line += 1
                continue
            # strings, with the f / r / b prefixes
            var pm = regex("^([fFrRbB]{0,2})('''|\"\"\"|'|\")", "").exec(src.slice(i, i + 5))
            if pm and (pm[1] == "" or regex(r"^[fFrRbB]+$", "").test(pm[1])):
                var pre = pm[1].toLowerCase()
                var q = pm[2]
                var p = i + pm[1].length + q.length
                var out = ""
                var raw = pre.indexOf("r") >= 0
                var done = False
                while p < n:
                    if src.substr(p, q.length) == q:
                        p += q.length
                        done = True
                        break
                    var ch = src[p]
                    if ch == "\n" and q.length == 1:
                        raise new PSError("A string is not closed", line)
                    if ch == "\\" and not raw:
                        var e = src[p + 1]
                        p += 2
                        if e == "n":
                            out += "\n"
                        elif e == "t":
                            out += "\t"
                        elif e == "r":
                            out += "\r"
                        elif e == "0":
                            out += "\u0000"
                        elif e == "\n":
                            line += 1
                        elif e == "u":
                            out += String.fromCharCode(parseInt(src.substr(p, 4), 16))
                            p += 4
                        else:
                            out += e
                        continue
                    if ch == "\n":
                        line += 1
                    out += ch
                    p += 1
                if not done:
                    raise new PSError("A string is not closed", line)
                push("FSTR" if pre.indexOf("f") >= 0 else "STR", out)
                i = p
                continue
            var nm = regex(r"^(0[xX][0-9a-fA-F]+|\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?)", "").exec(src.slice(i, i + 40))
            if nm and (regex(r"\d", "").test(c) or c == "." and regex(r"\d", "").test(src[i + 1] or "")):
                push("NUM", parseFloat(nm[1].replace(regex(r"_", "g"), "")) or (parseInt(nm[1], 16) if regex(r"^0[xX]", "").test(nm[1]) else 0))
                i += nm[1].length
                continue
            var id = regex(r"^[A-Za-z_À-￿][A-Za-z0-9_À-￿]*", "").exec(src.slice(i, i + 80))
            if id:
                push("KW" if KEYWORDS[id[0]] else "NAME", id[0])
                i += id[0].length
                continue
            var o3 = src.substr(i, 3)
            var o2 = src.substr(i, 2)
            if OPS3.indexOf(o3) >= 0:
                push("OP", o3)
                i += 3
                continue
            if OPS2.indexOf(o2) >= 0:
                push("OP", o2)
                i += 2
                continue
            if "+-*/%<>=()[]{},:.@;".indexOf(c) >= 0:
                if "([{".indexOf(c) >= 0:
                    depth += 1
                elif ")]}".indexOf(c) >= 0:
                    depth = Math.max(0, depth - 1)
                push("OP", c)
                i += 1
                continue
            raise new PSError("I do not understand the character \"" + c + "\"", line)
        if toks.length and toks[toks.length - 1].t != "NEWLINE":
            push("NEWLINE")
        while indents.length > 1:
            indents.pop()
            push("DEDENT")
        push("EOF")
        return toks
    # ================= the parser =================
    def parse(src):
        toks = tokenize(src)
        p = 0
        def fn_2():
            return toks[p]
        def fn_3():
            return toks[(p++)]
        peek = fn_2
        next = fn_3
        def fn_v(v):
            t = toks[p]
            return t.t == "OP" and t.v == v
        def fn_v_2(v):
            t = toks[p]
            return t.t == "KW" and t.v == v
        isOp = fn_v
        isKw = fn_v_2
        def fn_m(m):
            raise new PSError(m, toks[p].line)
        err = fn_m
        def fn_v_3(v):
            if not isOp(v):
                err("I expected \"" + v + "\"")
            return next()
        eatOp = fn_v_3
        def fn_v_4(v):
            if not isKw(v):
                err("I expected \"" + v + "\"")
            return next()
        eatKw = fn_v_4
        def fn_v_5(v):
            if isOp(v):
                p += 1
                return True
            return False
        acceptOp = fn_v_5
        def fn_v_6(v):
            if isKw(v):
                p += 1
                return True
            return False
        acceptKw = fn_v_6
        def fn_4():
            if peek().t == "NEWLINE":
                p += 1
            elif peek().t != "EOF" and peek().t != "DEDENT":
                err("Something unexpected is at the end of this line")
        nl = fn_4
        def block():
            eatOp(":")
            if peek().t == "NEWLINE":
                next()
                if peek().t != "INDENT":
                    err("I expected an indented block here")
                next()
                var out = []
                while peek().t != "DEDENT" and peek().t != "EOF":
                    out.push(statement())
                if peek().t == "DEDENT":
                    next()
                return out
            s = simpleLine()
            return s
        def simpleLine():
            var out = [simple()]
            while acceptOp(";"):
                if peek().t == "NEWLINE":
                    break
                out.push(simple())
            nl()
            return out
        def statement():
            t = peek()
            line = t.line
            if t.t == "OP" and t.v == "@":
                # decorators
                var decs = []
                while isOp("@"):
                    next()
                    decs.push(expr())
                    nl()
                var d = statement()
                if d.t != "def":
                    err("A decorator goes above a def")
                d.decorators = decs
                return d
            if t.t == "KW":
                if t.v == "def":
                    next()
                    var name = next()
                    if name.t != "NAME":
                        err("A function needs a name")
                    eatOp("(")
                    var params = paramList(")")
                    eatOp(")")
                    if acceptOp("->"):
                        expr()
                    return {"t": "def", "name": name.v, "params": params, "body": block(), "line": line}
                if t.v == "if":
                    next()
                    var branches = [{"c": expr(), "b": block()}]
                    var els = None
                    while isKw("elif"):
                        next()
                        branches.push({"c": expr(), "b": block()})
                    if isKw("else"):
                        next()
                        els = block()
                    return {"t": "if", "branches": branches, "els": els, "line": line}
                if t.v == "while":
                    next()
                    var c = expr()
                    return {"t": "while", "c": c, "body": block(), "line": line}
                if t.v == "for":
                    next()
                    var target = targetList()
                    eatKw("in")
                    var it = exprList()
                    return {"t": "for", "target": target, "it": it, "body": block(), "line": line}
                if t.v == "try":
                    next()
                    var body = block()
                    var hs = []
                    var fin = None
                    while isKw("except"):
                        next()
                        var nm2 = None
                        if not isOp(":"):
                            if peek().t == "NAME" and toks[p + 1].t == "OP" and toks[p + 1].v == ":":
                                nm2 = next().v
                            else:
                                expr()
                                if acceptKw("as"):
                                    nm2 = next().v
                        hs.push({"name": nm2, "b": block()})
                    var els = None
                    if isKw("else"):
                        if not hs.length:
                            err("An else after try needs an except first")
                        next()
                        els = block()
                    if isKw("finally"):
                        next()
                        fin = block()
                    if not hs.length and not fin:
                        err("A try needs an except")
                    return {"t": "try", "body": body, "hs": hs, "els": els, "fin": fin, "line": line}
            s = simpleLine()
            return s[0] if s.length == 1 else {"t": "multi", "body": s, "line": line}
        def simple():
            t = peek()
            line = t.line
            if t.t == "KW":
                if t.v == "return":
                    next()
                    var v = None if peek().t == "NEWLINE" or isOp(";") else exprList()
                    return {"t": "return", "v": v, "line": line}
                if t.v == "break":
                    next()
                    return {"t": "break", "line": line}
                if t.v == "continue":
                    next()
                    return {"t": "continue", "line": line}
                if t.v == "pass":
                    next()
                    return {"t": "pass", "line": line}
                if t.v == "raise":
                    next()
                    var r = None if peek().t == "NEWLINE" else expr()
                    return {"t": "raise", "v": r, "line": line}
                if t.v == "global":
                    next()
                    var ns = [next().v]
                    while acceptOp(","):
                        ns.push(next().v)
                    return {"t": "global", "names": ns, "line": line}
                if t.v == "import" or t.v == "from":
                    while peek().t != "NEWLINE" and peek().t != "EOF":
                        next()
                    return {"t": "pass", "line": line}
                if t.v == "del":
                    next()
                    var dt = exprList()
                    return {"t": "del", "v": dt, "line": line}
            e = exprList()
            if isOp("="):
                var targets = [e]
                while acceptOp("="):
                    targets.push(exprList())
                var val = targets.pop()
                def each_tg(tg):
                    checkTarget(tg)
                targets.forEach(each_tg)
                return {"t": "assign", "targets": targets, "v": val, "line": line}
            aug = regex(r"^(\+|-|\*|\/|%|\/\/|\*\*)=$", "").exec(peek().v if peek().t == "OP" else "")
            if aug:
                next()
                checkTarget(e)
                return {"t": "aug", "op": aug[1], "target": e, "v": exprList(), "line": line}
            return {"t": "expr", "v": e, "line": line}
        def checkTarget(e):
            if e.t == "name" or e.t == "index" or e.t == "attr":
                return
            def all_x(x):
                checkTarget(x)
                return True
            if (e.t == "tuple" or e.t == "list") and e.items.every(all_x):
                return
            err("That cannot be assigned to")
        def targetList():
            items = [orExpr(1)]
            tup = False
            while acceptOp(","):
                tup = True
                if isKw("in"):
                    break
                items.push(orExpr(1))
            return {"t": "tuple", "items": items} if tup else items[0]
        def exprList():
            e = expr()
            if isOp(","):
                var items = [e]
                while acceptOp(","):
                    if peek().t == "NEWLINE" or isOp("=") or isOp(")") or isOp(":"):
                        break
                    items.push(expr())
                return {"t": "tuple", "items": items, "line": e.line}
            return e
        def paramList(end):
            ps = []
            while not isOp(end):
                if acceptOp("*"):
                    var rn = next()
                    ps.push({"name": rn.v, "rest": True})
                elif isOp("**"):
                    next()
                    var kn = next()
                    ps.push({"name": kn.v, "kw": True})
                else:
                    var nm = next()
                    if nm.t != "NAME":
                        err("I expected a parameter name")
                    var d = None
                    if acceptOp("="):
                        d = expr()
                    ps.push({"name": nm.v, "def": d})
                if not acceptOp(","):
                    break
            return ps
        def expr():
            if isKw("lambda"):
                var line = next().line
                var ps = paramList(":")
                eatOp(":")
                return {"t": "lambda", "params": ps, "body": expr(), "line": line}
            c = orExpr(0)
            if isKw("if"):
                next()
                var cond = orExpr(0)
                eatKw("else")
                var alt = expr()
                return {"t": "cond", "c": cond, "a": c, "b": alt, "line": c.line}
            return c
        # noIn = 1 while reading a "for x in" target, so the in is not taken as a comparison
        def orExpr(noIn):
            l = andExpr(noIn)
            while isKw("or"):
                next()
                l = {"t": "or", "a": l, "b": andExpr(noIn), "line": l.line}
            return l
        def andExpr(noIn):
            l = notExpr(noIn)
            while isKw("and"):
                next()
                l = {"t": "and", "a": l, "b": notExpr(noIn), "line": l.line}
            return l
        def notExpr(noIn):
            if isKw("not"):
                var line = next().line
                return {"t": "not", "a": notExpr(noIn), "line": line}
            return compare(noIn)
        def compare(noIn):
            l = arith()
            ops = []
            rest = []
            cfor ; ; :
                var t = peek()
                var op = None
                if t.t == "OP" and ["==", "!=", "<", ">", "<=", ">="].indexOf(t.v) >= 0:
                    op = t.v
                    next()
                elif t.t == "KW" and t.v == "in" and not noIn:
                    op = "in"
                    next()
                elif t.t == "KW" and t.v == "not" and toks[p + 1].t == "KW" and toks[p + 1].v == "in" and not noIn:
                    next()
                    next()
                    op = "not in"
                elif t.t == "KW" and t.v == "is":
                    next()
                    op = "is not" if acceptKw("not") else "is"
                if not op:
                    break
                ops.push(op)
                rest.push(arith())
            return {"t": "cmp", "first": l, "ops": ops, "rest": rest, "line": l.line} if ops.length else l
        def arith():
            l = term()
            while isOp("+") or isOp("-"):
                var op = next().v
                l = {"t": "bin", "op": op, "a": l, "b": term(), "line": l.line}
            return l
        def term():
            l = unary()
            while isOp("*") or isOp("/") or isOp("//") or isOp("%"):
                var op = next().v
                l = {"t": "bin", "op": op, "a": l, "b": unary(), "line": l.line}
            return l
        def unary():
            if isOp("-") or isOp("+"):
                var op = next()
                return {"t": "neg", "op": op.v, "a": unary(), "line": op.line}
            return power()
        def power():
            b = postfix()
            if isOp("**"):
                next()
                return {"t": "bin", "op": "**", "a": b, "b": unary(), "line": b.line}
            return b
        def args():
            list = []
            kws = []
            while not isOp(")"):
                if acceptOp("*"):
                    list.push({"t": "spread", "v": expr()})
                elif peek().t == "NAME" and toks[p + 1].t == "OP" and toks[p + 1].v == "=":
                    var k = next().v
                    next()
                    kws.push({"k": k, "v": expr()})
                else:
                    var e = expr()
                    if isKw("for"):
                        e = comp(e, None)
                    # f(x for x in xs)
                    list.push(e)
                if not acceptOp(","):
                    break
            return {"list": list, "kws": kws}
        def postfix():
            e = atom()
            cfor ; ; :
                if isOp("("):
                    var line = next().line
                    var a = args()
                    eatOp(")")
                    e = {"t": "call", "f": e, "args": a.list, "kws": a.kws, "line": line}
                elif isOp("["):
                    var l2 = next().line
                    var lo = None
                    var hi = None
                    var st = None
                    var sl = False
                    if not isOp(":"):
                        lo = expr()
                    if isOp(":"):
                        sl = True
                        next()
                        if not isOp("]") and not isOp(":"):
                            hi = expr()
                        if acceptOp(":"):
                            if not isOp("]"):
                                st = expr()
                    eatOp("]")
                    e = {"t": "slice", "o": e, "lo": lo, "hi": hi, "st": st, "line": l2} if sl else {"t": "index", "o": e, "i": lo, "line": l2}
                elif isOp("."):
                    next()
                    var nm = next()
                    if nm.t != "NAME" and nm.t != "KW":
                        err("I expected a name after the dot")
                    e = {"t": "attr", "o": e, "n": nm.v, "line": nm.line}
                else:
                    break
            return e
        def comp(elt, kv):
            # [x for x in xs if c]; the opening has been read
            clauses = []
            while isKw("for"):
                next()
                var tg = targetList()
                eatKw("in")
                var it = orExpr(0)
                var ifs = []
                while isKw("if"):
                    next()
                    ifs.push(orExpr(0))
                clauses.push({"target": tg, "it": it, "ifs": ifs})
            return {"t": "comp", "elt": elt, "kv": kv, "clauses": clauses, "line": elt.line}
        def fstring(s, line):
            parts = []
            i = 0
            lit = ""
            while i < s.length:
                var c = s[i]
                if c == "{" and s[i + 1] == "{":
                    lit += "{"
                    i += 2
                    continue
                if c == "}" and s[i + 1] == "}":
                    lit += "}"
                    i += 2
                    continue
                if c == "{":
                    if lit:
                        parts.push(lit)
                        lit = ""
                    var d = 1
                    var j = i + 1
                    var inq = ""
                    while j < s.length and d > 0:
                        var cj = s[j]
                        if inq:
                            if cj == inq:
                                inq = ""
                        elif cj == "\"" or cj == "'":
                            inq = cj
                        elif cj == "{":
                            d += 1
                        elif cj == "}":
                            d -= 1
                        j += 1
                    var inner = s.slice(i + 1, j - 1)
                    var spec = ""
                    var conv = ""
                    var m = regex(r"^(.*?)(?:!([rs]))?(?::([^:}]*))?$", "").exec(inner)
                    # keep a colon that belongs to the expression (a dict, a lambda or a slice) by only taking the last :spec when it looks like a format spec
                    var expSrc = inner
                    var sm = regex(r":([<>^]?[0-9]*\.?[0-9]*[a-z%]?)$", "").exec(inner)
                    if sm and not regex(r"[\[({]", "").test(inner.slice(inner.lastIndexOf(":"))) and inner.indexOf("lambda") < 0:
                        spec = sm[1]
                        expSrc = inner.slice(0, sm.index)
                    var cm = regex(r"!([rs])$", "").exec(expSrc)
                    if cm:
                        conv = cm[1]
                        expSrc = expSrc.slice(0, cm.index)
                    var sub = parse("(" + expSrc + ")\n")
                    if sub.length != 1 or sub[0].t != "expr":
                        raise new PSError("That f-string part is not an expression", line)
                    parts.push({"e": sub[0].v, "spec": spec, "conv": conv})
                    i = j
                    continue
                lit += c
                i += 1
            if lit:
                parts.push(lit)
            return parts
        def atom():
            t = next()
            line = t.line
            if t.t == "NUM":
                return {"t": "num", "v": t.v, "line": line}
            if t.t == "STR":
                var s = t.v
                while peek().t == "STR":
                    s += next().v
                return {"t": "str", "v": s, "line": line}
            if t.t == "FSTR":
                return {"t": "fstr", "parts": fstring(t.v, line), "line": line}
            if t.t == "NAME":
                return {"t": "name", "n": t.v, "line": line}
            if t.t == "KW":
                if t.v == "True":
                    return {"t": "num", "v": True, "line": line}
                if t.v == "False":
                    return {"t": "num", "v": False, "line": line}
            if t.t == "NAME" or t.t == "KW":
                # handled above or error below
                pass
            if t.t == "OP":
                if t.v == "(":
                    if acceptOp(")"):
                        return {"t": "tuple", "items": [], "line": line}
                    var e = expr()
                    if isKw("for"):
                        var cmp = comp(e, None)
                        eatOp(")")
                        cmp.gen = True
                        return cmp
                    if isOp(","):
                        var items = [e]
                        while acceptOp(","):
                            if isOp(")"):
                                break
                            items.push(expr())
                        eatOp(")")
                        return {"t": "tuple", "items": items, "line": line}
                    eatOp(")")
                    return e
                if t.v == "[":
                    if acceptOp("]"):
                        return {"t": "list", "items": [], "line": line}
                    var f = expr()
                    if isKw("for"):
                        var c2 = comp(f, None)
                        eatOp("]")
                        return c2
                    var its = [f]
                    while acceptOp(","):
                        if isOp("]"):
                            break
                        its.push(expr())
                    eatOp("]")
                    return {"t": "list", "items": its, "line": line}
                if t.v == "{":
                    if acceptOp("}"):
                        return {"t": "dict", "pairs": [], "line": line}
                    var k = expr()
                    if acceptOp(":"):
                        var v = expr()
                        if isKw("for"):
                            var c3 = comp(k, v)
                            eatOp("}")
                            return c3
                        var pairs = [[k, v]]
                        while acceptOp(","):
                            if isOp("}"):
                                break
                            var k2 = expr()
                            eatOp(":")
                            pairs.push([k2, expr()])
                        eatOp("}")
                        return {"t": "dict", "pairs": pairs, "line": line}
                    err("Dictionaries need \"key: value\" pairs")
            if t.t == "KW" and t.v == "None":
                return {"t": "none", "line": line}
            p -= 1
            err("I did not expect " + ("the end of the line" if t.t == "NEWLINE" else ("the end of the script" if t.t == "EOF" else "\"" + (t.t if t.v == undefined else t.v) + "\"")) + " here")
        out = []
        while peek().t != "EOF":
            if peek().t == "NEWLINE":
                next()
                continue
            out.push(statement())
        return out
    # None is a name in Python: treat it like a keyword-free literal
    origTokenize = tokenize
    def tokenize_2(s):
        def map_t(t):
            if t.t == "NAME" and t.v == "None":
                return {"t": "KW", "v": "None", "line": t.line}
            if t.t == "NAME" and (t.v == "True" or t.v == "False"):
                return {"t": "KW", "v": t.v, "line": t.line}
            return t
        return origTokenize(s).map(map_t)
    tokenize = tokenize_2
    # ================= the interpreter =================
    BLOCKED = {"constructor": 1, "__proto__": 1, "prototype": 1, "__defineGetter__": 1, "__defineSetter__": 1, "__lookupGetter__": 1, "__lookupSetter__": 1, "hasOwnProperty": 1, "toString": 1, "valueOf": 1, "isPrototypeOf": 1, "propertyIsEnumerable": 1, "toLocaleString": 1}
    def fn_o(o):
        return o is not null and typeof(o) == "object" and not Array.isArray(o) and Object.getPrototypeOf(o) is null
    isDict = fn_o
    def fn_5():
        return Object.create(None)
    newDict = fn_5
    def fn_v_7(v):
        return "NoneType" if v is null or v == undefined else ("bool" if typeof(v) == "boolean" else (("int" if Number.isInteger(v) else "float") if typeof(v) == "number" else ("str" if typeof(v) == "string" else ("list" if Array.isArray(v) else ("function" if typeof(v) == "function" else ("dict" if isDict(v) else "object"))))))
    typeName = fn_v_7
    def fn_v_8(v):
        if v is null or v == undefined or v == False or v == 0 or v == "":
            return False
        if Array.isArray(v):
            return v.length > 0
        if isDict(v):
            return Object.keys(v).length > 0
        return True
    truthy = fn_v_8
    def repr(v):
        if v is null or v == undefined:
            return "None"
        if v == True:
            return "True"
        if v == False:
            return "False"
        if typeof(v) == "string":
            return "'" + v.replace(regex("\\\\", "g"), "\\\\").replace(regex(r"'", "g"), "\\'").replace(regex(r"\n", "g"), "\\n") + "'"
        if typeof(v) == "number":
            return fmtNum(v)
        if Array.isArray(v):
            return "[" + v.map(repr).join(", ") + "]"
        if typeof(v) == "function":
            return "<function " + (v.psName or "builtin") + ">"
        if typeof(v) == "object":
            var ks = Object.keys(v)
            def map_k(k):
                return repr(k) + ": " + repr(v[k])
            return "{" + ks.map(map_k).join(", ") + "}"
        return String(v)
    def fmtNum(n):
        if not isFinite(n):
            return "nan" if n != n else ("inf" if n > 0 else "-inf")
        if Number.isInteger(n):
            return String(n)
        s = String(n)
        return s
    def str(v):
        if typeof(v) == "string":
            return v
        if v is null or v == undefined:
            return "None"
        if v == True:
            return "True"
        if v == False:
            return "False"
        if typeof(v) == "number":
            return fmtNum(v)
        return repr(v)
    def eq(a, b):
        if a == b:
            return True
        if a == undefined:
            a = None
        if b == undefined:
            b = None
        if a == b:
            return True
        if typeof(a) == "boolean" and typeof(b) == "number":
            return (1 if a else 0) == b
        if typeof(b) == "boolean" and typeof(a) == "number":
            return (1 if b else 0) == a
        if Array.isArray(a) and Array.isArray(b):
            if a.length != b.length:
                return False
            cfor var i = 0; i < a.length; i += 1:
                if not eq(a[i], b[i]):
                    return False
            return True
        if a and b and typeof(a) == "object" and typeof(b) == "object" and not Array.isArray(a) and not Array.isArray(b):
            var ka = Object.keys(a)
            var kb = Object.keys(b)
            if ka.length != kb.length:
                return False
            cfor var j = 0; j < ka.length; j += 1:
                if not eq(a[ka[j]], b[ka[j]]):
                    return False
            return True
        return False
    def cmp(a, b, line):
        if typeof(a) == "boolean":
            a = 1 if a else 0
        if typeof(b) == "boolean":
            b = 1 if b else 0
        if typeof(a) == "number" and typeof(b) == "number":
            return -1 if a < b else (1 if a > b else 0)
        if typeof(a) == "string" and typeof(b) == "string":
            return -1 if a < b else (1 if a > b else 0)
        if Array.isArray(a) and Array.isArray(b):
            cfor var i = 0; i < Math.min(a.length, b.length); i += 1:
                var c = cmp(a[i], b[i], line)
                if c:
                    return c
            return a.length - b.length
        raise new PSError("I cannot compare " + typeName(a) + " with " + typeName(b), line)
    @function
    def Scope(parent):
        this.vars = Object.create(None)
        this.parent = parent or None
        this.globals = None
    @function
    def lookup_2(n):
        cfor var s = this; s; s = s.parent:
            if n in s.vars:
                return s
        return None
    Scope.prototype.lookup = lookup_2
    def run(src, globals, opts):
        opts = opts or {}
        def fn_6():
            pass
        ast = parse(src)
        steps = 0
        MAX = opts.maxSteps or 4000000
        depth = 0
        MAXD = 150
        out = opts.print or (fn_6)
        root0 = new Scope(None)
        B = builtins()
        var name
        js(r"""for (name in B) root0.vars[name] = B[name];""")
        js(r"""for (name in (globals || {})) root0.vars[name] = globals[name];""")
        def fn_line(line):
            if (++steps) > MAX:
                raise new PSError("The script ran for too long and was stopped (a loop that never ends?)", line)
        tick = fn_line
        RET = {"k": "ret"}
        BRK = {"k": "brk"}
        CNT = {"k": "cnt"}
        def builtins():
            b = {}
            def fn_v_9(v, line):
                if Array.isArray(v):
                    return v
                if typeof(v) == "string":
                    return Array.from(v)
                if isDict(v):
                    return Object.keys(v)
                if v and typeof(v) == "object":
                    return Object.keys(v)
                raise new PSError(typeName(v) + " is not something you can loop over", line)
            iter = fn_v_9
            @function
            def print_2():
                out(Array.prototype.map.call(arguments, str).join(" "))
                return None
            b.print = print_2
            def len_2(v):
                if typeof(v) == "string" or Array.isArray(v):
                    return v.length
                if v and typeof(v) == "object":
                    return Object.keys(v).length
                raise new PSError("len() needs a string, list or dict")
            b.len = len_2
            def range_2(a, bb, c):
                s = 0
                var e
                st = 1
                if bb == undefined:
                    e = a
                else:
                    s = a
                    e = bb
                if c != undefined:
                    st = c
                if not st:
                    raise new PSError("range() step cannot be 0")
                r = []
                if Math.abs((e - s) / st) > 2e6:
                    raise new PSError("That range is too big")
                if st > 0:
                    cfor var i = s; i < e; i += st:
                        r.push(i)
                else:
                    cfor var j = s; j > e; j += st:
                        r.push(j)
                return r
            b.range = range_2
            def str_2(v):
                return "" if v == undefined else str(v)
            b.str = str_2
            b.repr = repr
            def int_2(v, base):
                if typeof(v) == "string":
                    var n = parseInt(v.trim(), base or 10)
                    if isNaN(n):
                        raise new PSError("int() cannot read \"" + v + "\"")
                    return n
                if typeof(v) == "boolean":
                    return 1 if v else 0
                if v == undefined:
                    return 0
                if typeof(v) != "number":
                    raise new PSError("int() needs a number or a string")
                return Math.ceil(v) if v < 0 else Math.floor(v)
            b.int = int_2
            def float_2(v):
                if typeof(v) == "string":
                    var n = parseFloat(v.trim())
                    if isNaN(n):
                        raise new PSError("float() cannot read \"" + v + "\"")
                    return n
                if v == undefined:
                    return 0
                return +v
            b.float = float_2
            def bool_2(v):
                return truthy(v)
            b.bool = bool_2
            def list_2(v):
                return [] if v == undefined else iter(v).slice()
            b.list = list_2
            b.tuple = b.list
            def dict_2(v):
                d = newDict()
                if v:
                    if Array.isArray(v):
                        def each_p(p):
                            d[p[0]] = p[1]
                        v.forEach(each_p)
                    else:
                        def each_k(k):
                            d[k] = v[k]
                        Object.keys(v).forEach(each_k)
                return d
            b.dict = dict_2
            def sum_2(v, s):
                t = 0 if s == undefined else s
                def each_x(x):
                    t += x
                iter(v).forEach(each_x)
                return t
            b.sum = sum_2
            def fn_name(name, sign):
                @function
                def fn_7():
                    a = arguments
                    list = iter(a[0]) if a.length == 1 else Array.prototype.slice.call(a)
                    kw = None
                    if list.length and list[list.length - 1] and typeof(list[list.length - 1]) == "object" and not Array.isArray(list[list.length - 1]) and Object.getPrototypeOf(list[list.length - 1]) == Object.prototype and a.length > 1:
                        kw = list.pop()
                    if not list.length:
                        raise new PSError(name + "() needs something to look at")
                    key = kw.key if kw and kw.key else None
                    best = list[0]
                    bk = key(best) if key else best
                    cfor var i = 1; i < list.length; i += 1:
                        var k = key(list[i]) if key else list[i]
                        if cmp(k, bk) * sign > 0:
                            best = list[i]
                            bk = k
                    return best
                return fn_7
            pick = fn_name
            b.min = pick("min", -1)
            b.max = pick("max", 1)
            b.abs = Math.abs
            def round_2(v, nd):
                if not nd:
                    return Math.round(v)
                f = Math.pow(10, nd)
                return Math.round(v * f) / f
            b.round = round_2
            def sorted_2(v, kw):
                l = iter(v).slice()
                return sortList(l, kw)
            b.sorted = sorted_2
            def reversed_2(v):
                return iter(v).slice().reverse()
            b.reversed = reversed_2
            def enumerate_2(v, s):
                def map_x(x, i):
                    return [i + (s or 0), x]
                return iter(v).map(map_x)
            b.enumerate = enumerate_2
            @function
            def zip_2():
                def call_fn_x(x):
                    return iter(x)
                def map_l(l):
                    return l.length
                ls = Array.prototype.map.call(arguments, call_fn_x)
                n = Math.min.apply(None, ls.map(map_l))
                r = []
                cfor var i = 0; i < n; i += 1:
                    def map_l_2(l):
                        return l[i]
                    r.push(ls.map(map_l_2))
                return r
            b.zip = zip_2
            def map_2(f, v):
                def map_x_2(x):
                    return f(x)
                return iter(v).map(map_x_2)
            b.map = map_2
            def filter_2(f, v):
                def keep_x(x):
                    return truthy(f(x)) if f else truthy(x)
                return iter(v).filter(keep_x)
            b.filter = filter_2
            def any_2(v):
                return iter(v).some(truthy)
            b.any = any_2
            def all_2(v):
                return iter(v).every(truthy)
            b.all = all_2
            b.type = typeName
            def chr_2(n):
                return String.fromCharCode(n)
            b.chr = chr_2
            def ord_2(s):
                return String(s).charCodeAt(0)
            b.ord = ord_2
            def isinstance_2(v, t):
                tn = typeName(v)
                def map_x_3(x):
                    return x and x.psName
                names = (t if Array.isArray(t) else [t]).map(map_x_3)
                return names.indexOf(tn) >= 0 or tn == "int" and names.indexOf("float") >= 0
            b.isinstance = isinstance_2
            def each_n(n):
                b[n].psName = n
            ["str", "int", "float", "bool", "list", "dict"].forEach(each_n)
            def exception(m):
                e = newDict()
                e.message = "" if m == undefined else str(m)
                return e
            b.Exception = exception
            b.sqrt = Math.sqrt
            b.sin = Math.sin
            b.cos = Math.cos
            b.tan = Math.tan
            b.atan2 = Math.atan2
            b.floor = Math.floor
            b.ceil = Math.ceil
            b.pow = Math.pow
            b.log = Math.log
            b.exp = Math.exp
            def radians_2(d):
                return d * Math.PI / 180
            b.radians = radians_2
            def degrees_2(r):
                return r * 180 / Math.PI
            b.degrees = degrees_2
            b.pi = Math.PI
            b.e = Math.E
            b.random = Math.random
            def randint_2(a, c):
                return a + Math.floor(Math.random() * (c - a + 1))
            b.randint = randint_2
            def uniform_2(a, c):
                return a + Math.random() * (c - a)
            b.uniform = uniform_2
            def choice_2(l):
                return l[Math.floor(Math.random() * l.length)]
            b.choice = choice_2
            def shuffle_2(l):
                cfor var i = l.length - 1; i > 0; i -= 1:
                    var j = Math.floor(Math.random() * (i + 1))
                    var t = l[i]
                    l[i] = l[j]
                    l[j] = t
                return l
            b.shuffle = shuffle_2
            def clamp_2(v, lo, hi):
                return Math.max(lo, Math.min(hi, v))
            b.clamp = clamp_2
            return b
        def sortList(l, kw):
            key = kw.key if kw and kw.key else None
            rev = kw and truthy(kw.reverse)
            def map_v(v, i):
                return {"v": v, "k": key(v) if key else v, "i": i}
            dec = l.map(map_v)
            def compare_a(a, c):
                r = cmp(a.k, c.k)
                return (-r if rev else r) or a.i - c.i
            dec.sort(compare_a)
            cfor var i = 0; i < l.length; i += 1:
                l[i] = dec[i].v
            return l
        def upper_2(s):
            return s.toUpperCase()
        def lower_2(s):
            return s.toLowerCase()
        def strip_2(s, c):
            return s.replace(RegExp("^[" + esc(c) + "]+|[" + esc(c) + "]+$", "g"), "") if c else s.trim()
        def lstrip_2(s):
            return s.replace(regex(r"^\s+", ""), "")
        def rstrip_2(s):
            return s.replace(regex(r"\s+$", ""), "")
        def split_2(s, sep, mx):
            if sep == undefined or sep is null:
                def keep_x_2(x):
                    return x != ""
                return s.split(regex(r"\s+", "")).filter(keep_x_2)
            parts = s.split(sep)
            if mx >= 0 and parts.length > mx + 1:
                parts = parts.slice(0, mx).concat([parts.slice(mx).join(sep)])
            return parts
        def join_2(s, l):
            def map_x_4(x):
                if typeof(x) != "string":
                    raise new PSError("join() needs strings (use str() first)")
                return x
            return l.map(map_x_4).join(s)
        def replace_2(s, a, b):
            return s.split(a).join(b)
        def startswith_2(s, p):
            def any_x(x):
                return s.startsWith(x)
            return p.some(any_x) if Array.isArray(p) else s.startsWith(p)
        def endswith_2(s, p):
            def any_x_2(x):
                return s.endsWith(x)
            return p.some(any_x_2) if Array.isArray(p) else s.endsWith(p)
        def find_2(s, x, st):
            return s.indexOf(x, st or 0)
        def index_2(s, x):
            i = s.indexOf(x)
            if i < 0:
                raise new PSError("That text was not found")
            return i
        def count_2(s, x):
            return s.length + 1 if x == "" else s.split(x).length - 1
        def title_2(s):
            def replace_w(w):
                return w[0].toUpperCase() + w.slice(1).toLowerCase()
            return s.replace(regex(r"\w\S*", "g"), replace_w)
        def capitalize_2(s):
            return s[0].toUpperCase() + s.slice(1).toLowerCase() if s else s
        def swapcase_2(s):
            def map_c(c):
                return c.toLowerCase() if c == c.toUpperCase() else c.toUpperCase()
            return Array.from(s).map(map_c).join("")
        def isdigit_2(s):
            return regex(r"^\d+$", "").test(s)
        def isalpha_2(s):
            return regex(r"^[A-Za-zÀ-￿]+$", "").test(s)
        def isalnum_2(s):
            return regex(r"^[A-Za-z0-9À-￿]+$", "").test(s)
        def isspace_2(s):
            return regex(r"^\s+$", "").test(s)
        def isupper_2(s):
            return s != s.toLowerCase() and s == s.toUpperCase()
        def islower_2(s):
            return s != s.toUpperCase() and s == s.toLowerCase()
        def splitlines_2(s):
            return s.split(regex(r"\r?\n", ""))
        def zfill_2(s, n):
            while s.length < n:
                s = "0" + s
            return s
        def ljust_2(s, n, c):
            while s.length < n:
                s += c or " "
            return s
        def rjust_2(s, n, c):
            while s.length < n:
                s = (c or " ") + s
            return s
        def center_2(s, n, c):
            l = True
            while s.length < n:
                s = s + (c or " ") if l else (c or " ") + s
                l = not l
            return s
        @function
        def format_2(s):
            a = Array.prototype.slice.call(arguments, 1)
            kw = a.pop() if a.length and a[a.length - 1] and typeof(a[a.length - 1]) == "object" and not Array.isArray(a[a.length - 1]) else {}
            i = 0
            def replace_m(m, k):
                v = a[(i++)] if k == "" else (a[+k] if regex(r"^\d+$", "").test(k) else kw[k])
                return str(v)
            return s.replace(regex(r"\{([^{}]*)\}", "g"), replace_m)
        def removeprefix_2(s, p):
            return s.slice(p.length) if s.startsWith(p) else s
        def removesuffix_2(s, p):
            return s.slice(0, -p.length) if p and s.endsWith(p) else s
        STR = {"upper": upper_2, "lower": lower_2, "strip": strip_2, "lstrip": lstrip_2, "rstrip": rstrip_2, "split": split_2, "join": join_2, "replace": replace_2, "startswith": startswith_2, "endswith": endswith_2, "find": find_2, "index": index_2, "count": count_2, "title": title_2, "capitalize": capitalize_2, "swapcase": swapcase_2, "isdigit": isdigit_2, "isalpha": isalpha_2, "isalnum": isalnum_2, "isspace": isspace_2, "isupper": isupper_2, "islower": islower_2, "splitlines": splitlines_2, "zfill": zfill_2, "ljust": ljust_2, "rjust": rjust_2, "center": center_2, "format": format_2, "removeprefix": removeprefix_2, "removesuffix": removesuffix_2}
        def append_2(l, v):
            l.push(v)
            return None
        def extend_2(l, v):
            def each_x_2(x):
                l.push(x)
            v.forEach(each_x_2)
            return None
        def insert_2(l, i, v):
            l.splice(i, 0, v)
            return None
        def pop_2(l, i):
            if not l.length:
                raise new PSError("pop from an empty list")
            return l.pop() if i == undefined else l.splice(l.length + i if i < 0 else i, 1)[0]
        def remove_2(l, v):
            cfor var i = 0; i < l.length; i += 1:
                if eq(l[i], v):
                    l.splice(i, 1)
                    return None
            raise new PSError("That value is not in the list")
        def index_3(l, v):
            cfor var i = 0; i < l.length; i += 1:
                if eq(l[i], v):
                    return i
            raise new PSError("That value is not in the list")
        def count_3(l, v):
            def keep_x_3(x):
                return eq(x, v)
            return l.filter(keep_x_3).length
        def sort_2(l, kw):
            sortList(l, kw)
            return None
        def reverse_2(l):
            l.reverse()
            return None
        def copy_2(l):
            return l.slice()
        def clear_2(l):
            l.length = 0
            return None
        LIST = {"append": append_2, "extend": extend_2, "insert": insert_2, "pop": pop_2, "remove": remove_2, "index": index_3, "count": count_3, "sort": sort_2, "reverse": reverse_2, "copy": copy_2, "clear": clear_2}
        def get_2(d, k, dflt):
            return d[k] if k in d else (None if dflt == undefined else dflt)
        def keys_2(d):
            return Object.keys(d)
        def values_2(d):
            def map_k_2(k):
                return d[k]
            return Object.keys(d).map(map_k_2)
        def items_2(d):
            def map_k_3(k):
                return [k, d[k]]
            return Object.keys(d).map(map_k_3)
        def update_2(d, o):
            def each_k_2(k):
                d[k] = o[k]
            Object.keys(o).forEach(each_k_2)
            return None
        def pop_3(d, k, dflt):
            if k in d:
                var v = d[k]
                del d[k]
                return v
            if dflt != undefined:
                return dflt
            raise new PSError("Key " + repr(k) + " is not in the dict")
        def setdefault_2(d, k, v):
            if not k in d:
                d[k] = None if v == undefined else v
            return d[k]
        def copy_3(d):
            n = newDict()
            def each_k_3(k):
                n[k] = d[k]
            Object.keys(d).forEach(each_k_3)
            return n
        def clear_3(d):
            def each_k_4(k):
                del d[k]
            Object.keys(d).forEach(each_k_4)
            return None
        DICT = {"get": get_2, "keys": keys_2, "values": values_2, "items": items_2, "update": update_2, "pop": pop_3, "setdefault": setdefault_2, "copy": copy_3, "clear": clear_3}
        def esc(s):
            return String(s).replace(regex(r"[\\\]\[^-]", "g"), "\\$&")
        # a method call on a built-in value: the value goes first
        def fn_t_2(t, n):
            return Object.prototype.hasOwnProperty.call(t, n)
        own = fn_t_2
        def method(o, n, line):
            if typeof(o) == "string" and own(STR, n):
                @function
                def fn_8():
                    return STR[n].apply(None, [o].concat(Array.prototype.slice.call(arguments)))
                return fn_8
            if Array.isArray(o) and own(LIST, n):
                @function
                def fn_9():
                    return LIST[n].apply(None, [o].concat(Array.prototype.slice.call(arguments)))
                return fn_9
            if isDict(o) and own(DICT, n):
                @function
                def fn_10():
                    return DICT[n].apply(None, [o].concat(Array.prototype.slice.call(arguments)))
                return fn_10
            return undefined
        def getAttr(o, n, line):
            if o is null or o == undefined:
                raise new PSError("None has no \"" + n + "\"", line)
            m = method(o, n, line)
            if m:
                return m
            if own(BLOCKED, n) or n[0] == "_" and n[1] == "_":
                raise new PSError("\"" + n + "\" is not allowed", line)
            if typeof(o) == "object" and (isDict(o) or Object.prototype.hasOwnProperty.call(o, n)):
                var v = o[n]
                if typeof(v) == "function":
                    return v.bind(o)
                return None if v == undefined else v
            if typeof(o) == "function" and n == "psName":
                return o.psName
            raise new PSError(typeName(o) + " has no \"" + n + "\"", line)
        def getItem(o, i, line):
            if Array.isArray(o) or typeof(o) == "string":
                if typeof(i) != "number":
                    raise new PSError("A list or string needs a number as the index", line)
                var k = o.length + i if i < 0 else i
                if k < 0 or k >= o.length:
                    raise new PSError("The index " + i + " is out of range", line)
                return o[k]
            if o and typeof(o) == "object":
                var key = String(i)
                if own(BLOCKED, key):
                    raise new PSError("\"" + key + "\" is not allowed", line)
                if not (isDict(o) or Object.prototype.hasOwnProperty.call(o, key)):
                    raise new PSError("The key " + repr(i) + " was not found", line)
                var v = o[key]
                return None if v == undefined else v
            raise new PSError(typeName(o) + " cannot be indexed", line)
        def setItem(o, i, v, line):
            if Array.isArray(o):
                if typeof(i) != "number":
                    raise new PSError("A list needs a number as the index", line)
                var k = o.length + i if i < 0 else i
                if k < 0 or k >= o.length:
                    raise new PSError("The index " + i + " is out of range", line)
                o[k] = v
                return
            if o and typeof(o) == "object":
                var key = String(i)
                if own(BLOCKED, key):
                    raise new PSError("\"" + key + "\" is not allowed", line)
                o[key] = v
                return
            raise new PSError(typeName(o) + " does not take items", line)
        def binop(op, a, b, line):
            switch op:
                case "+":
                    if typeof(a) == "string" and typeof(b) == "string":
                        return a + b
                    if Array.isArray(a) and Array.isArray(b):
                        return a.concat(b)
                    if (typeof(a) == "number" or typeof(a) == "boolean") and (typeof(b) == "number" or typeof(b) == "boolean"):
                        return +a + +b
                    raise new PSError("I cannot add " + typeName(a) + " and " + typeName(b) + (" (use str() to turn a number into text)" if typeof(a) == "string" or typeof(b) == "string" else ""), line)
                case "-":
                    num(a, b, line)
                    return a - b
                case "*":
                    if typeof(a) == "string" and typeof(b) == "number":
                        return a.repeat(Math.min(b, 1e6)) if b > 0 else ""
                    if typeof(b) == "string" and typeof(a) == "number":
                        return b.repeat(Math.min(a, 1e6)) if a > 0 else ""
                    if Array.isArray(a) and typeof(b) == "number":
                        var r = []
                        cfor var i = 0; i < b; i += 1:
                            r = r.concat(a)
                        return r
                    num(a, b, line)
                    return a * b
                case "/":
                    num(a, b, line)
                    if not b:
                        raise new PSError("You cannot divide by zero", line)
                    return a / b
                case "//":
                    num(a, b, line)
                    if not b:
                        raise new PSError("You cannot divide by zero", line)
                    return Math.floor(a / b)
                case "%":
                    if typeof(a) == "string":
                        return STR.format.apply(None, [a.replace(regex(r"%[sd]", "g"), "{}")].concat(b if Array.isArray(b) else [b]))
                    num(a, b, line)
                    if not b:
                        raise new PSError("You cannot divide by zero", line)
                    return (a % b + b) % b
                case "**":
                    num(a, b, line)
                    return Math.pow(a, b)
        def num(a, b, line):
            if typeof(a) != "number" and typeof(a) != "boolean" or typeof(b) != "number" and typeof(b) != "boolean":
                raise new PSError("I cannot do that with " + typeName(a) + " and " + typeName(b), line)
        def contains(c, v, line):
            if typeof(c) == "string":
                if typeof(v) != "string":
                    raise new PSError("\"in\" on text needs text on the left", line)
                return c.indexOf(v) >= 0
            if Array.isArray(c):
                def any_x_3(x):
                    return eq(x, v)
                return c.some(any_x_3)
            if c and typeof(c) == "object":
                return String(v) in c
            raise new PSError(typeName(c) + " does not support \"in\"", line)
        def fmtSpec(v, spec):
            if not spec:
                return str(v)
            m = regex(r"^([<>^]?)(0?)(\d*)(?:\.(\d+))?([a-z%]?)$", "").exec(spec)
            if not m:
                return str(v)
            m = [m[0], m[1], m[3], m[4], m[5], m[2]]
            var s
            if m[4] == "f" or m[3] != undefined and typeof(v) == "number":
                s = Number(v).toFixed(6 if m[3] == undefined else +m[3])
            elif m[4] == "d":
                s = String(Math.round(v))
            elif m[4] == "%":
                s = (v * 100).toFixed(6 if m[3] == undefined else +m[3]) + "%"
            else:
                s = str(v)
            w = +m[2] or 0
            if m[5] and s.length < w:
                var neg = s[0] == "-"
                var body = s.slice(1) if neg else s
                while body.length + (1 if neg else 0) < w:
                    body = "0" + body
                s = ("-" if neg else "") + body
            if s.length < w:
                var pad = w - s.length
                if m[1] == "<" or not m[1] and typeof(v) == "string":
                    s += " ".repeat(pad)
                elif m[1] == "^":
                    s = " ".repeat(pad >> 1) + s + " ".repeat(pad - (pad >> 1))
                else:
                    s = " ".repeat(pad) + s
            return s
        def iterate(v, line):
            if Array.isArray(v):
                return v.slice()
            if typeof(v) == "string":
                return Array.from(v)
            if isDict(v):
                return Object.keys(v)
            if v and typeof(v) == "object":
                return Object.keys(v)
            raise new PSError(typeName(v) + " is not something you can loop over", line)
        AG = Object.create(None)
        # names that always mean the top level ones (a page's state), so a function can write count += 1 without saying global
        if opts.autoGlobals:
            def each_n_2(n):
                AG[n] = True
            opts.autoGlobals.forEach(each_n_2)
        def assign(target, v, scope, line):
            if target.t == "name":
                if scope.globals and scope.globals[target.n] or AG[target.n]:
                    rootScope(scope).vars[target.n] = v
                else:
                    scope.vars[target.n] = v
                return
            if target.t == "index":
                setItem(ev(target.o, scope), ev(target.i, scope), v, line)
                return
            if target.t == "attr":
                var o = ev(target.o, scope)
                if o is null or typeof(o) != "object":
                    raise new PSError("You cannot set \"" + target.n + "\" here", line)
                if own(BLOCKED, target.n):
                    raise new PSError("\"" + target.n + "\" is not allowed", line)
                o[target.n] = v
                return
            items = target.items
            vals = iterate(v, line)
            if vals.length != items.length:
                raise new PSError("I expected " + items.length + " values but got " + vals.length, line)
            cfor var i = 0; i < items.length; i += 1:
                assign(items[i], vals[i], scope, line)
        def rootScope(s):
            while s.parent:
                s = s.parent
            return s
        def makeFn(node, scope, name):
            @function
            def fn_11():
                if depth == 0:
                    steps = 0
                # a command run later gets a fresh allowance of steps
                args = Array.prototype.slice.call(arguments)
                kw = None
                if fn.__kw:
                    kw = fn.__kw
                    fn.__kw = None
                return callPS(node, scope, args, kw, name)
            fn = fn_11
            fn.psName = name
            fn.psNode = node
            fn.psScope = scope
            return fn
        def callPS(node, defScope, args, kw, name):
            sc = new Scope(defScope)
            ps = node.params
            ai = 0
            var i
            depth += 1
            try:
                if depth > MAXD:
                    raise new PSError("Too many nested calls (a function that calls itself forever?)", node.line)
                cfor i = 0; i < ps.length; i += 1:
                    var pr = ps[i]
                    if pr.rest:
                        sc.vars[pr.name] = args.slice(ai)
                        ai = args.length
                        continue
                    if pr.kw:
                        var kd = newDict()
                        if kw:
                            def each_k_5(k):
                                def any_q(q):
                                    return q.name == k
                                if not ps.some(any_q):
                                    kd[k] = kw[k]
                            Object.keys(kw).forEach(each_k_5)
                        sc.vars[pr.name] = kd
                        continue
                    if ai < args.length:
                        sc.vars[pr.name] = args[(ai++)]
                    elif kw and pr.name in kw:
                        sc.vars[pr.name] = kw[pr.name]
                    elif pr.def:
                        sc.vars[pr.name] = ev(pr.def, defScope)
                    else:
                        raise new PSError((name or "The function") + " needs a value for \"" + pr.name + "\"", node.line)
                if node.t == "lambda":
                    return ev(node.body, sc)
                var r = execBlock(node.body, sc)
                return (None if RET.v == undefined else RET.v) if r == RET else None
            finally:
                depth -= 1
        def callValue(f, args, kws, line, thisObj):
            if typeof(f) != "function":
                raise new PSError(typeName(f) + " is not something you can call", line)
            var res
            try:
                if f.psNode:
                    var kw = None
                    if kws and Object.keys(kws).length:
                        kw = kws
                    res = callPS(f.psNode, f.psScope, args, kw, f.psName)
                else:
                    var a = args
                    if kws and Object.keys(kws).length:
                        a = args.concat([kws])
                    res = f.apply(thisObj, a)
            except Exception as e:
                if e and e.ps:
                    if not e.line:
                        e.line = line
                    raise e
                if isinstance(e, RangeError):
                    raise new PSError("That went too deep", line)
                raise new PSError(String(e.message), line) if e and e.message != undefined else e
            return None if res == undefined else res
        def ev(n, scope):
            tick(n.line)
            switch n.t:
                case "num":
                    return n.v
                case "str":
                    return n.v
                case "none":
                    return None
                case "fstr":
                    block:
                        var s = ""
                        cfor var i = 0; i < n.parts.length; i += 1:
                            var p = n.parts[i]
                            if typeof(p) == "string":
                                s += p
                            else:
                                var v = ev(p.e, scope)
                                s += repr(v) if p.conv == "r" else fmtSpec(v, p.spec)
                        return s
                case "name":
                    block:
                        var sc = scope.lookup(n.n)
                        if not sc:
                            raise new PSError("\"" + n.n + "\" is not defined", n.line)
                        return sc.vars[n.n]
                case "list":
                    def map_x_5(x):
                        return ev(x, scope)
                    return n.items.map(map_x_5)
                case "tuple":
                    def map_x_6(x):
                        return ev(x, scope)
                    return n.items.map(map_x_6)
                case "dict":
                    block:
                        var d = newDict()
                        def each_pr(pr):
                            var k = ev(pr[0], scope)
                            d[k if typeof(k) == "string" else str(k)] = ev(pr[1], scope)
                        n.pairs.forEach(each_pr)
                        return d
                case "bin":
                    return binop(n.op, ev(n.a, scope), ev(n.b, scope), n.line)
                case "neg":
                    block:
                        var a = ev(n.a, scope)
                        if typeof(a) != "number" and typeof(a) != "boolean":
                            raise new PSError("I cannot negate " + typeName(a), n.line)
                        return -a if n.op == "-" else +a
                case "not":
                    return not truthy(ev(n.a, scope))
                case "and":
                    block:
                        var l = ev(n.a, scope)
                        return ev(n.b, scope) if truthy(l) else l
                case "or":
                    block:
                        var l2 = ev(n.a, scope)
                        return l2 if truthy(l2) else ev(n.b, scope)
                case "cond":
                    return ev(n.a, scope) if truthy(ev(n.c, scope)) else ev(n.b, scope)
                case "cmp":
                    block:
                        var left = ev(n.first, scope)
                        cfor var k = 0; k < n.ops.length; k += 1:
                            var right = ev(n.rest[k], scope)
                            var op = n.ops[k]
                            var ok
                            if op == "==":
                                ok = eq(left, right)
                            elif op == "!=":
                                ok = not eq(left, right)
                            elif op == "<":
                                ok = cmp(left, right, n.line) < 0
                            elif op == ">":
                                ok = cmp(left, right, n.line) > 0
                            elif op == "<=":
                                ok = cmp(left, right, n.line) <= 0
                            elif op == ">=":
                                ok = cmp(left, right, n.line) >= 0
                            elif op == "in":
                                ok = contains(right, left, n.line)
                            elif op == "not in":
                                ok = not contains(right, left, n.line)
                            elif op == "is":
                                ok = left == right or left == None and right == None
                            else:
                                ok = not (left == right or left == None and right == None)
                            if not ok:
                                return False
                            left = right
                        return True
                case "attr":
                    return getAttr(ev(n.o, scope), n.n, n.line)
                case "index":
                    return getItem(ev(n.o, scope), ev(n.i, scope), n.line)
                case "slice":
                    block:
                        var o = ev(n.o, scope)
                        if typeof(o) != "string" and not Array.isArray(o):
                            raise new PSError(typeName(o) + " cannot be sliced", n.line)
                        var len = o.length
                        var st = ev(n.st, scope) if n.st else 1
                        if not st:
                            raise new PSError("A slice step cannot be 0", n.line)
                        def fn_x(x, d):
                            if x is null:
                                return d
                            if x < 0:
                                x += len
                            return Math.max(0 if st > 0 else -1, Math.min(len if st > 0 else len - 1, x))
                        var lo = ev(n.lo, scope) if n.lo else None
                        var hi = ev(n.hi, scope) if n.hi else None
                        var fix = fn_x
                        var from_ = fix(lo, 0 if st > 0 else len - 1)
                        var to = fix(hi, len if st > 0 else -1)
                        var out2 = []
                        if st > 0:
                            cfor var q = from_; q < to; q += st:
                                out2.push(o[q])
                        else:
                            cfor var q2 = from_; q2 > to; q2 += st:
                                out2.push(o[q2])
                        return out2.join("") if typeof(o) == "string" else out2
                case "lambda":
                    return makeFn(n, scope, "lambda")
                case "call":
                    block:
                        var f
                        var thisObj
                        if n.f.t == "attr":
                            var ob = ev(n.f.o, scope)
                            f = getAttr(ob, n.f.n, n.f.line)
                            thisObj = ob
                        else:
                            f = ev(n.f, scope)
                        var args = []
                        def each_a(a):
                            if a.t == "spread":
                                def each_x_3(x):
                                    args.push(x)
                                iterate(ev(a.v, scope), n.line).forEach(each_x_3)
                            else:
                                args.push(ev(a, scope))
                        n.args.forEach(each_a)
                        var kws = None
                        if n.kws.length:
                            kws = {}
                            def each_kv(kv):
                                kws[kv.k] = ev(kv.v, scope)
                            n.kws.forEach(each_kv)
                        return callValue(f, args, kws, n.line, thisObj)
                case "comp":
                    block:
                        var results = []
                        var dd = newDict() if n.kv else None
                        js(r"""(function go(ci, sc2) { if (ci === n.clauses.length) { if (dd) { var kk = ev(n.elt, sc2); dd[typeof kk === 'string' ? kk : str(kk)] = ev(n.kv, sc2); } else results.push(ev(n.elt, sc2)); return; }
            var cl = n.clauses[ci]; iterate(ev(cl.it, sc2), n.line).forEach(function (item) { tick(n.line); var inner = new Scope(sc2); assign(cl.target, item, inner, n.line); for (var z = 0; z < cl.ifs.length; z++) if (!truthy(ev(cl.ifs[z], inner))) return; go(ci + 1, inner); }); })(0, scope);""")
                        return dd or results
            raise new PSError("I do not know how to run \"" + n.t + "\"", n.line)
        def execBlock(list, scope):
            cfor var i = 0; i < list.length; i += 1:
                var r = exec(list[i], scope)
                if r:
                    return r
            return None
        def exec(n, scope):
            tick(n.line)
            switch n.t:
                case "expr":
                    ev(n.v, scope)
                    return None
                case "pass":
                    return None
                case "multi":
                    return execBlock(n.body, scope)
                case "assign":
                    block:
                        var v = ev(n.v, scope)
                        def each_t(t):
                            assign(t, v, scope, n.line)
                        n.targets.forEach(each_t)
                        return None
                case "aug":
                    block:
                        var cur = ev(n.target, scope)
                        var r = binop(n.op, cur, ev(n.v, scope), n.line)
                        if Array.isArray(cur) and n.op == "+" and Array.isArray(r):
                            cur.push.apply(cur, r.slice(cur.length))
                            r = cur
                        assign(n.target, r, scope, n.line)
                        return None
                case "def":
                    block:
                        var fn = makeFn(n, scope, n.name)
                        if n.decorators:
                            cfor var i = n.decorators.length - 1; i >= 0; i -= 1:
                                var dec = ev(n.decorators[i], scope)
                                var rr = callValue(dec, [fn], None, n.line)
                                if rr is not null:
                                    fn = rr
                        scope.vars[n.name] = fn
                        return None
                case "return":
                    RET.v = ev(n.v, scope) if n.v else None
                    return RET
                case "break":
                    return BRK
                case "continue":
                    return CNT
                case "global":
                    scope.globals = scope.globals or {}
                    def each_x_4(x):
                        scope.globals[x] = True
                    n.names.forEach(each_x_4)
                    return None
                case "del":
                    block:
                        var tg = n.v
                        def each_t_2(t):
                            if t.t == "index":
                                var o = ev(t.o, scope)
                                var k = ev(t.i, scope)
                                if Array.isArray(o):
                                    o.splice(o.length + k if k < 0 else k, 1)
                                else:
                                    del o[k]
                            elif t.t == "name":
                                del scope.vars[t.n]
                        (tg.items if tg.t == "tuple" else [tg]).forEach(each_t_2)
                        return None
                case "if":
                    block:
                        cfor var b = 0; b < n.branches.length; b += 1:
                            if truthy(ev(n.branches[b].c, scope)):
                                return execBlock(n.branches[b].b, scope)
                        return execBlock(n.els, scope) if n.els else None
                case "while":
                    block:
                        while truthy(ev(n.c, scope)):
                            tick(n.line)
                            var r1 = execBlock(n.body, scope)
                            if r1 == RET:
                                return r1
                            if r1 == BRK:
                                break
                        return None
                case "for":
                    block:
                        var items = iterate(ev(n.it, scope), n.line)
                        cfor var j = 0; j < items.length; j += 1:
                            tick(n.line)
                            assign(n.target, items[j], scope, n.line)
                            var r2 = execBlock(n.body, scope)
                            if r2 == RET:
                                return r2
                            if r2 == BRK:
                                break
                        return None
                case "raise":
                    block:
                        var val = ev(n.v, scope) if n.v else "Error"
                        raise new PSError(str(val.message) if val and typeof(val) == "object" and "message" in val else str(val), n.line)
                case "try":
                    block:
                        var res = None
                        try:
                            var finished = False
                            # the else block runs only when the try block ended without a problem (and without return or break)
                            try:
                                res = execBlock(n.body, scope)
                                finished = True
                            except Exception as e:
                                if not (e and e.ps) and not (e and e.message != undefined):
                                    raise e
                                if e and e.ps and regex(r"ran for too long", "").test(e.message):
                                    raise e
                                if not n.hs.length:
                                    raise e
                                var h0 = n.hs[0]
                                if h0.name:
                                    def fn_12():
                                        d = newDict()
                                        d.message = e.message
                                        return d
                                    scope.vars[h0.name] = fn_12()
                                res = execBlock(h0.b, scope)
                            if finished and n.els and not res:
                                res = execBlock(n.els, scope)
                        finally:
                            if n.fin:
                                var fr = execBlock(n.fin, scope)
                                if fr:
                                    res = fr
                        return res
            raise new PSError("I do not know how to run \"" + n.t + "\"", n.line)
        if opts.onScope:
            opts.onScope(root0)
        top = execBlock(ast, root0)
        # a running script can be given more code later (exec) or asked for the value of an expression (evalExpr); pieces of code are only read once
        cache = Object.create(None)
        def call_2(fn, args):
            return callValue(fn, args or [], None, 0)
        def declare_2(n):
            AG[n] = True
        def exec_2(code):
            a = cache["x" + code] or (cache["x" + code] := parse(code))
            steps = 0
            depth = 0
            return execBlock(a, root0)
        def eval_expr(code):
            a = cache["e" + code] or (cache["e" + code] := parse("__r__ = (" + code + ")"))
            steps = 0
            depth = 0
            execBlock(a, root0)
            v = root0.vars.__r__
            return None if v == undefined else v
        return {"scope": root0, "call": call_2, "declare": declare_2, "exec": exec_2, "evalExpr": eval_expr}
    PS.PSError = PSError
    PS.isDict = isDict
    PS.newDict = newDict
    PS.parse = parse
    PS.run = run
    PS.repr = repr
    # does this source look like PluginScript (and not JavaScript)?
    def looks_like(code):
        code = String(code or "")
        if regex(r"^\s*#\s*(language|lang)\s*[:=]\s*pluginscript", "im").test(code):
            return True
        if regex(r"^\s*\/\/\s*(language|lang)\s*[:=]\s*(js|javascript)", "im").test(code):
            return False
        if regex(r"\bapi\.", "").test(code) or regex(r"\bfunction\s*\(|=>|;\s*$", "m").test(code) and not regex(r"^\s*#", "m").test(code):
            return False
        return regex(r"^\s*#", "m").test(code) or regex(r"^\s*(helping |def |@command|command\(|on\(|for \w+ in |if .*:\s*$)", "m").test(code)
    PS.looksLike = looks_like
fn_root_xnri(window if typeof(window) != "undefined" else globalThis)
