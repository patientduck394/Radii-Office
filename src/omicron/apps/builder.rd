# radix: js
def OmiRipple():
    use strict
    # ---- ripple 1-parse.js ----
    # Ripple, part 1: the lexer and the parser. Ripple is a Python-like language: indentation makes blocks, colons start them, and
    # def / class / if / elif / else / for / while / try / except / with / lambda / f-strings / comprehensions all work the way you expect.
    def SynErr(msg, line, col):
        e = Error(msg)
        e.rpSyntax = True
        e.line = line or 1
        e.col = col or 0
        return e
    KW = Set(["False", "None", "True", "and", "as", "assert", "async", "await", "break", "class", "continue", "def", "del", "elif", "else", "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal", "not", "or", "pass", "raise", "return", "try", "while", "with", "yield"])
    OPS3 = ["**=", "//=", ">>=", "<<=", "..."]
    OPS2 = ["->", ":=", "==", "!=", "<=", ">=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "@=", "**", "//", "<<", ">>"]
    ESC = {"n": "\n", "t": "\t", "r": "\r", "0": "\u0000", "a": "\u0007", "b": "\b", "f": "\f", "v": "\u000b", "\\": "\\", "'": "'", "\"": "\""}
    def unesc(s, line):
        def replace_m(m, c):
            if c == "\n":
                return ""
            if c[0] == "x" and c.length == 3:
                return String.fromCharCode(parseInt(c.slice(1), 16))
            if c[0] == "u" and c.length == 5:
                return String.fromCharCode(parseInt(c.slice(1), 16))
            if c[0] == "U" and c.length == 9:
                return String.fromCodePoint(parseInt(c.slice(1), 16))
            return ESC[c] if ESC[c] != undefined else m
        return s.replace(regex(r"\\(x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|U[0-9a-fA-F]{8}|\n|.)", "gs"), replace_m)
    # the pieces of an f-string: text, and {expression!conversion:spec}
    def fparts(body, raw, line, spec):
        parts = []
        lit = ""
        i = 0
        n = body.length
        def flush():
            if lit:
                parts.push({"s": lit if raw else unesc(lit, line)})
                lit = ""
        while i < n:
            c = body[i]
            if c == "{":
                if body[i + 1] == "{" and not spec:
                    lit += "{"
                    i += 2
                    continue
                j = i + 1
                d = 0
                q = None
                cfor ; j < n; j += 1:
                    const x = body[j]
                    if q:
                        if x == "\\":
                            j += 1
                        elif x == q:
                            q = None
                        continue
                    if x == "\"" or x == "'":
                        q = x
                    elif "([{".includes(x):
                        d += 1
                    elif ")]}".includes(x):
                        if x == "}" and d == 0:
                            break
                        d -= 1
                if j >= n:
                    raise SynErr("f-string: expecting '}'", line)
                inner = body.slice(i + 1, j)
                conv = None
                sp = None
                # split off !r and :spec at the top level
                dd = 0
                qq = None
                cut = -1
                cut2 = -1
                cfor let k = 0; k < inner.length; k += 1:
                    const x = inner[k]
                    if qq:
                        if x == qq:
                            qq = None
                        continue
                    if x == "\"" or x == "'":
                        qq = x
                    elif "([{".includes(x):
                        dd += 1
                    elif ")]}".includes(x):
                        dd -= 1
                    elif dd == 0:
                        if x == "!" and inner[k + 1] != "=" and cut < 0 and cut2 < 0:
                            cut = k
                        elif x == ":" and cut2 < 0:
                            cut2 = k
                            break
                if cut2 >= 0:
                    sp = inner.slice(cut2 + 1)
                    inner = inner.slice(0, cut2)
                if cut >= 0:
                    conv = inner.slice(cut + 1).trim()
                    inner = inner.slice(0, cut)
                let dbg = None
                mm = regex(r"^(.*[^=!<>])=\s*$", "s").exec(inner)
                if mm and not regex(r"[=!<>]=\s*$", "").test(inner):
                    dbg = inner
                    inner = mm[1]
                    if not conv and sp == None:
                        conv = "r"
                flush()
                if dbg != None:
                    parts.push({"s": dbg})
                parts.push({"src": inner, "line": line, "conv": conv, "spec": fparts(sp, raw, line, True) if sp != None else None})
                i = j + 1
                continue
            if c == "}":
                if body[i + 1] == "}":
                    lit += "}"
                    i += 2
                    continue
                raise SynErr("f-string: single '}' is not allowed", line)
            lit += c
            i += 1
        flush()
        return parts
    def lex(src):
        src = src.replace(regex(r"\r\n?", "g"), "\n")
        toks = []
        ind = [0]
        n = src.length
        i = 0
        line = 1
        ls = 0
        depth = 0
        bol = True
        def push(t, v, x):
            k = {"t": t, "v": v, "line": line, "col": i - ls}
            if x:
                Object.assign(k, x)
            toks.push(k)
            return k
        while i < n:
            if bol and depth == 0:
                let j = i
                let w = 0
                while j < n and (src[j] == " " or src[j] == "\t"):
                    w += 8 - w % 8 if src[j] == "\t" else 1
                    j += 1
                if j >= n:
                    i = j
                    break
                if src[j] == "\n" or src[j] == "#":
                    while j < n and src[j] != "\n":
                        j += 1
                    i = j
                    if i < n:
                        i += 1
                        line += 1
                        ls = i
                    continue
                i = j
                if w > ind[ind.length - 1]:
                    ind.push(w)
                    push("indent")
                else:
                    while w < ind[ind.length - 1]:
                        ind.pop()
                        push("dedent")
                        if w > ind[ind.length - 1]:
                            raise SynErr("unindent does not match any outer indentation level", line, 0)
                bol = False
            c = src[i]
            if c == " " or c == "\t":
                i += 1
                continue
            if c == "#":
                while i < n and src[i] != "\n":
                    i += 1
                continue
            if c == "\n":
                i += 1
                if depth == 0 and toks.length and toks[toks.length - 1].t != "nl":
                    toks.push({"t": "nl", "line": line, "col": 0})
                line += 1
                ls = i
                if depth == 0:
                    bol = True
                continue
            if c == "\\" and src[i + 1] == "\n":
                i += 2
                line += 1
                ls = i
                continue
            # strings (with their prefix)
            sm = regex("^([rRbBuUfF]{0,2})('''|\"\"\"|'|\")", "").exec(src.slice(i, i + 5))
            if sm and regex(r"^[rRbBuUfF]*$", "").test(sm[1]) and (sm[1] == "" or regex(r"^(r|b|u|f|rb|br|fr|rf)$", "i").test(sm[1])):
                pre = sm[1].toLowerCase()
                q = sm[2]
                raw = pre.includes("r")
                isf = pre.includes("f")
                startLine = line
                col = i - ls
                i += sm[0].length
                body = ""
                cfor ; ; :
                    if i >= n:
                        raise SynErr("unterminated string literal", startLine, col)
                    if src.startsWith(q, i):
                        i += q.length
                        break
                    const x = src[i]
                    if x == "\n":
                        if q.length == 1:
                            raise SynErr("unterminated string literal", startLine, col)
                        line += 1
                        ls = i + 1
                    if x == "\\" and i + 1 < n:
                        body += x + src[i + 1]
                        if src[i + 1] == "\n":
                            line += 1
                            ls = i + 2
                        i += 2
                        continue
                    body += x
                    i += 1
                if isf:
                    toks.push({"t": "fstr", "parts": fparts(body, raw, startLine), "line": startLine, "col": col})
                else:
                    toks.push({"t": "str", "v": body if raw else unesc(body, startLine), "line": startLine, "col": col})
                continue
            if regex(r"[A-Za-z_]", "").test(c) or c.charCodeAt(0) > 127:
                let j = i + 1
                while j < n and (regex(r"[A-Za-z0-9_]", "").test(src[j]) or src.charCodeAt(j) > 127):
                    j += 1
                const w = src.slice(i, j)
                push("kw" if KW.has(w) else "name", w)
                i = j
                continue
            if regex(r"[0-9]", "").test(c) or c == "." and regex(r"[0-9]", "").test(src[i + 1] or ""):
                m = regex(r"^(0[xX][0-9a-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|(?:[0-9][0-9_]*)?\.?[0-9_]*(?:[eE][+-]?[0-9]+)?)", "").exec(src.slice(i))
                let t = m[0]
                if regex(r"^[0-9][0-9_]*\.$", "").test(t) and regex(r"[A-Za-z_]", "").test(src[i + t.length] or ""):
                    t = t.slice(0, -1)
                # 1.real is not a thing, but 1..x is not either: keep the dot for attributes
                txt = t.replace(regex(r"_", "g"), "")
                const v = parseInt(txt.slice(2), 2) if regex(r"^0[bB]", "").test(txt) else (parseInt(txt.slice(2), 8) if regex(r"^0[oO]", "").test(txt) else (parseInt(txt, 16) if regex(r"^0[xX]", "").test(txt) else parseFloat(txt)))
                if isNaN(v):
                    raise SynErr("invalid number", line, i - ls)
                push("num", v)
                i += t.length
                continue
            s3 = src.substr(i, 3)
            s2 = src.substr(i, 2)
            if OPS3.includes(s3):
                push("op", s3)
                i += 3
                continue
            if OPS2.includes(s2):
                push("op", s2)
                i += 2
                continue
            if "+-*/%@&|^~<>()[]{},:.;=".includes(c):
                if "([{".includes(c):
                    depth += 1
                elif ")]}".includes(c):
                    depth = Math.max(0, depth - 1)
                push("op", c)
                i += 1
                continue
            raise SynErr("unexpected character '" + c + "'", line, i - ls)
        if toks.length and toks[toks.length - 1].t != "nl":
            toks.push({"t": "nl", "line": line, "col": 0})
        while ind.length > 1:
            ind.pop()
            toks.push({"t": "dedent", "line": line, "col": 0})
        toks.push({"t": "eof", "line": line, "col": 0})
        return toks
    AUG = Set(["+=", "-=", "*=", "/=", "//=", "%=", "**=", ">>=", "<<=", "&=", "|=", "^=", "@="])
    def parseProgram(src, asExpr):
        toks = lex(src)
        p = 0
        def tk():
            return toks[p]
        def isOp(v):
            return toks[p].t == "op" and toks[p].v == v
        def isKw(v):
            return toks[p].t == "kw" and toks[p].v == v
        def eatOp(v):
            return js("(isOp(v) ? (p++, true) : false)")
        def eatKw(v):
            return js("(isKw(v) ? (p++, true) : false)")
        def bad(m, t):
            t = t or toks[p]
            return SynErr(m or "invalid syntax", t.line, t.col)
        def wantOp(v, m):
            if not isOp(v):
                raise bad(m or "expected '" + v + "'")
            return toks[(p++)]
        def wantName(m):
            if toks[p].t != "name":
                raise bad(m or "expected a name")
            return toks[(p++)].v
        def sub(s, line):
            q = parseProgram("(" + s + ")", True)
            js(r"""(function fix(o) { if (o && typeof o === 'object') { if (o.line != null) o.line = line; for (const k in o) if (k !== 'line') fix(o[k]); } })(q);""")
            return q
        # ----- expressions -----
        def exprStart():
            t = toks[p]
            return t.t == "name" or t.t == "num" or t.t == "str" or t.t == "fstr" or t.t == "kw" and regex(r"^(None|True|False|not|lambda|await)$", "").test(t.v) or t.t == "op" and regex(r"^[\(\[\{\-\+~\*]$|^\.\.\.$", "").test(t.v)
        def testlist(star):
            # a, b, c  -> a tuple when there is a comma
            first = item(star)
            if not isOp(","):
                return first
            els = [first]
            line = first.line
            while eatOp(","):
                if not exprStart():
                    break
                els.push(item(star))
            return {"k": "tuple", "els": els, "line": line}
        def item(star):
            if star and isOp("*"):
                t = toks[(p++)]
                return {"k": "star", "v": bitor(), "line": t.line}
            return test()
        def test():
            if isKw("lambda"):
                return lambda_()
            c = orTest()
            if isKw("if"):
                const t = toks[(p++)]
                cond = orTest()
                if not eatKw("else"):
                    raise bad("expected 'else' in the conditional expression")
                o = test()
                return {"k": "ifx", "c": cond, "a": c, "b": o, "line": t.line}
            if isOp(":=") and c.k == "name":
                const t = toks[(p++)]
                return {"k": "walrus", "name": c.v, "v": test(), "line": t.line}
            return c
        def lambda_():
            t = toks[(p++)]
            params = paramList(":")
            wantOp(":")
            return {"k": "lambda", "params": params, "body": test(), "line": t.line}
        def orTest():
            l = andTest()
            while isKw("or"):
                t = toks[(p++)]
                l = {"k": "or", "l": l, "r": andTest(), "line": t.line}
            return l
        def andTest():
            l = notTest()
            while isKw("and"):
                t = toks[(p++)]
                l = {"k": "and", "l": l, "r": notTest(), "line": t.line}
            return l
        def notTest():
            if isKw("not"):
                t = toks[(p++)]
                return {"k": "not", "v": notTest(), "line": t.line}
            return comparison()
        def comparison():
            first = bitor()
            ops = []
            rest = []
            line = first.line
            cfor ; ; :
                t = toks[p]
                op = None
                if t.t == "op" and regex(r"^(<|>|==|>=|<=|!=)$", "").test(t.v):
                    op = t.v
                    p += 1
                elif isKw("in"):
                    op = "in"
                    p += 1
                elif isKw("not") and toks[p + 1].t == "kw" and toks[p + 1].v == "in":
                    op = "not in"
                    p += 2
                elif isKw("is"):
                    p += 1
                    op = "is not" if eatKw("not") else "is"
                else:
                    break
                ops.push(op)
                rest.push(bitor())
                line = t.line
            return {"k": "cmp", "first": first, "ops": ops, "rest": rest, "line": line} if ops.length else first
        LV = [["|"], ["^"], ["&"], ["<<", ">>"], ["+", "-"], ["*", "/", "//", "%", "@"]]
        def lvl(i):
            if i == LV.length:
                return factor()
            l = lvl(i + 1)
            while toks[p].t == "op" and LV[i].includes(toks[p].v):
                o = toks[(p++)]
                l = {"k": "bin", "op": o.v, "l": l, "r": lvl(i + 1), "line": o.line}
            return l
        def bitor():
            return lvl(0)
        def factor():
            t = toks[p]
            if t.t == "op" and (t.v == "-" or t.v == "+" or t.v == "~"):
                p += 1
                return {"k": "un", "op": t.v, "v": factor(), "line": t.line}
            return power()
        def power():
            l = awaitX()
            if isOp("**"):
                t = toks[(p++)]
                return {"k": "bin", "op": "**", "l": l, "r": factor(), "line": t.line}
            return l
        def awaitX():
            if isKw("await"):
                t = toks[(p++)]
                return {"k": "await", "v": awaitX(), "line": t.line}
            return trailers(atom())
        def trailers(e):
            cfor ; ; :
                t = toks[p]
                if t.t != "op":
                    return e
                if t.v == ".":
                    p += 1
                    nm = toks[p]
                    if nm.t != "name" and nm.t != "kw":
                        raise bad("expected a name after the dot")
                    p += 1
                    e = {"k": "attr", "o": e, "name": nm.v, "line": nm.line}
                elif t.v == "(":
                    p += 1
                    e = callArgs(e, t)
                elif t.v == "[":
                    p += 1
                    e = {"k": "index", "o": e, "i": subscript(), "line": t.line}
                    wantOp("]")
                else:
                    return e
        def callArgs(f, t):
            args = []
            kw = []
            while not isOp(")"):
                if isOp("*"):
                    s = toks[(p++)]
                    args.push({"k": "star", "v": test(), "line": s.line})
                elif isOp("**"):
                    p += 1
                    kw.push({"dstar": True, "v": test()})
                elif toks[p].t == "name" and toks[p + 1].t == "op" and toks[p + 1].v == "=":
                    nm = toks[p].v
                    p += 2
                    kw.push({"name": nm, "v": test()})
                else:
                    const e = test()
                    if isKw("for"):
                        args.push(comp("list", e, t))
                    else:
                        args.push(e)
                if not eatOp(","):
                    break
            wantOp(")", "expected ')' to close the call")
            return {"k": "call", "f": f, "args": args, "kw": kw, "line": t.line}
        def subscript():
            def one():
                t = toks[p]
                lo = None
                hi = None
                st = None
                if not isOp(":"):
                    lo = test()
                if not isOp(":"):
                    return lo
                p += 1
                if not isOp(":") and not isOp("]") and not isOp(","):
                    hi = test()
                if eatOp(":"):
                    if not isOp("]") and not isOp(","):
                        st = test()
                return {"k": "slice", "lo": lo, "hi": hi, "st": st, "line": t.line}
            f = one()
            if not isOp(","):
                return f
            els = [f]
            while eatOp(","):
                if isOp("]"):
                    break
                els.push(one())
            return {"k": "tuple", "els": els, "line": f.line}
        def compFor():
            fors = []
            while isKw("for") or isKw("async") and toks[p + 1].v == "for":
                if isKw("async"):
                    p += 1
                p += 1
                target = targetList()
                if not eatKw("in"):
                    raise bad("expected 'in'")
                it = orTest()
                conds = []
                while isKw("if"):
                    p += 1
                    conds.push(orTestNoCond())
                fors.push({"target": target, "it": it, "conds": conds})
            return fors
        def orTestNoCond():
            c = orTest()
            return c
        def comp(kind, el, t, el2):
            return {"k": "comp", "kind": kind, "el": el, "el2": el2, "fors": compFor(), "line": t.line}
        def atom():
            t = toks[p]
            if t.t == "num":
                p += 1
                return {"k": "num", "v": t.v, "line": t.line}
            if t.t == "str" or t.t == "fstr":
                parts = []
                while toks[p].t == "str" or toks[p].t == "fstr":
                    x = toks[(p++)]
                    if x.t == "str":
                        parts.push({"s": x.v})
                    else:
                        def each_q(q):
                            return parts.push(q)
                        x.parts.forEach(each_q)
                def fn_ps(ps):
                    def map_q(q):
                        return q if q.s != None else {"e": sub(q.src, q.line or t.line), "conv": q.conv, "spec": conv(q.spec) if q.spec else None}
                    return ps.map(map_q)
                conv = fn_ps
                def all_q(q):
                    return q.s != None
                if parts.every(all_q):
                    def map_q_2(q):
                        return q.s
                    return {"k": "str", "v": parts.map(map_q_2).join(""), "line": t.line}
                return {"k": "fstr", "parts": conv(parts), "line": t.line}
            if t.t == "name":
                p += 1
                return {"k": "name", "v": t.v, "line": t.line}
            if t.t == "kw":
                if t.v == "None":
                    p += 1
                    return {"k": "const", "v": None, "line": t.line}
                if t.v == "True":
                    p += 1
                    return {"k": "const", "v": True, "line": t.line}
                if t.v == "False":
                    p += 1
                    return {"k": "const", "v": False, "line": t.line}
                if t.v == "yield":
                    raise SynErr("yield is not supported in Ripple yet (use a list instead)", t.line, t.col)
            if t.t == "op":
                if t.v == "...":
                    p += 1
                    return {"k": "const", "v": None, "line": t.line}
                if t.v == "(":
                    p += 1
                    if eatOp(")"):
                        return {"k": "tuple", "els": [], "line": t.line}
                    const f = item(True)
                    if isKw("for"):
                        const c = comp("list", f, t)
                        wantOp(")")
                        return c
                    if isOp(","):
                        const els = [f]
                        while eatOp(","):
                            if isOp(")"):
                                break
                            els.push(item(True))
                        wantOp(")", "expected ')'")
                        return {"k": "tuple", "els": els, "line": t.line}
                    wantOp(")", "expected ')' to close the bracket")
                    return {"k": "tuple", "els": [f], "line": t.line} if f.k == "star" else {"k": "paren", "v": f, "line": t.line}
                if t.v == "[":
                    p += 1
                    if eatOp("]"):
                        return {"k": "list", "els": [], "line": t.line}
                    const f = item(True)
                    if isKw("for"):
                        const c = comp("list", f, t)
                        wantOp("]")
                        return c
                    const els = [f]
                    while eatOp(","):
                        if isOp("]"):
                            break
                        els.push(item(True))
                    wantOp("]", "expected ']' to close the list")
                    return {"k": "list", "els": els, "line": t.line}
                if t.v == "{":
                    p += 1
                    if eatOp("}"):
                        return {"k": "dict", "items": [], "line": t.line}
                    if isOp("**"):
                        p += 1
                        first = {"dstar": True, "v": bitor()}
                        return dictRest([first], t)
                    const f = item(True)
                    if isOp(":"):
                        p += 1
                        v = test()
                        if isKw("for"):
                            const c = comp("dict", f, t, v)
                            wantOp("}")
                            return c
                        return dictRest([{"k": f, "v": v}], t)
                    if isKw("for"):
                        const c = comp("set", f, t)
                        wantOp("}")
                        return c
                    const els = [f]
                    while eatOp(","):
                        if isOp("}"):
                            break
                        els.push(item(True))
                    wantOp("}", "expected '}' to close the set")
                    return {"k": "set", "els": els, "line": t.line}
            raise bad("unexpected end of the line" if t.t == "nl" or t.t == "eof" else ("unexpected indent" if t.t == "dedent" or t.t == "indent" else "invalid syntax"))
        def dictRest(items, t):
            while eatOp(","):
                if isOp("}"):
                    break
                if isOp("**"):
                    p += 1
                    items.push({"dstar": True, "v": bitor()})
                    continue
                k = test()
                wantOp(":", "expected ':' after the dictionary key")
                items.push({"k": k, "v": test()})
            wantOp("}", "expected '}' to close the dictionary")
            return {"k": "dict", "items": items, "line": t.line}
        def targetList():
            # for a, b in ...   (stops before 'in')
            first = tgtItem()
            if not isOp(","):
                return toTarget(first)
            els = [first]
            while eatOp(","):
                if isKw("in") or isOp("="):
                    break
                els.push(tgtItem())
            return toTarget({"k": "tuple", "els": els, "line": first.line})
        def tgtItem():
            if isOp("*"):
                t = toks[(p++)]
                return {"k": "star", "v": bitor(), "line": t.line}
            return bitor()
        def toTarget(e):
            if e.k == "paren":
                return toTarget(e.v)
            if e.k == "name" or e.k == "attr" or e.k == "index":
                return e
            if e.k == "tuple" or e.k == "list":
                return {"k": "tuple", "els": e.els.map(toTarget), "line": e.line}
            if e.k == "star":
                return {"k": "star", "v": toTarget(e.v), "line": e.line}
            raise SynErr("cannot assign to this: it is not a name, attribute or item", e.line)
        def paramList(end):
            ps = []
            seenStar = False
            while not isOp(end):
                if isOp("/"):
                    p += 1
                    if not eatOp(","):
                        break
                    continue
                if isOp("*"):
                    p += 1
                    if toks[p].t == "name":
                        ps.push({"name": toks[(p++)].v, "star": "*"})
                        if end == ")" and isOp(":"):
                            p += 1
                            test()
                    seenStar = True
                    if not eatOp(","):
                        break
                    continue
                if isOp("**"):
                    p += 1
                    ps.push({"name": wantName(), "star": "**"})
                    if end == ")" and isOp(":"):
                        p += 1
                        test()
                    if not eatOp(","):
                        break
                    continue
                name = wantName("expected a parameter name")
                let def_
                if end == ")" and isOp(":"):
                    p += 1
                    test()
                if eatOp("="):
                    def_ = test()
                ps.push({"name": name, "def": def_, "kwonly": seenStar})
                if not eatOp(","):
                    break
            return ps
        # ----- statements -----
        def endSimple():
            if toks[p].t == "nl":
                p += 1
                return
            if toks[p].t == "eof" or toks[p].t == "dedent":
                return
            raise bad()
        def suite():
            wantOp(":", "expected ':' at the end of this line")
            if toks[p].t == "nl":
                p += 1
                if toks[p].t != "indent":
                    raise bad("expected an indented block here")
                p += 1
                const body = []
                while toks[p].t != "dedent" and toks[p].t != "eof":
                    if toks[p].t == "indent":
                        raise bad("unexpected indent")
                    stmt(body)
                if toks[p].t == "dedent":
                    p += 1
                return body
            const body = []
            simple(body)
            return body
        def stmt(out):
            t = toks[p]
            if t.t == "nl":
                p += 1
                return
            if t.t == "op" and t.v == "@":
                decos = []
                while isOp("@"):
                    p += 1
                    decos.push(test())
                    if toks[p].t != "nl":
                        raise bad()
                    p += 1
                if isKw("async"):
                    p += 1
                if not isKw("def") and not isKw("class"):
                    raise bad("a decorator must sit above a 'def' or a 'class'")
                d = defn() if isKw("def") else classdef()
                d.decos = decos
                out.push(d)
                return
            if t.t == "kw":
                switch t.v:
                    case "if":
                        block:
                            p += 1
                            tests = [test()]
                            blocks = [suite()]
                            let els = None
                            while isKw("elif"):
                                p += 1
                                tests.push(test())
                                blocks.push(suite())
                            if eatKw("else"):
                                els = suite()
                            out.push({"k": "if", "tests": tests, "blocks": blocks, "els": els, "line": t.line})
                            return
                    case "while":
                        block:
                            p += 1
                            c = test()
                            const body = suite()
                            let els = None
                            if eatKw("else"):
                                els = suite()
                            out.push({"k": "while", "c": c, "body": body, "els": els, "line": t.line})
                            return
                    case "for":
                        block:
                            p += 1
                            tg = targetList()
                            if not eatKw("in"):
                                raise bad("expected 'in' in this for loop")
                            it = testlist(True)
                            const body = suite()
                            let els = None
                            if eatKw("else"):
                                els = suite()
                            out.push({"k": "for", "target": tg, "it": it, "body": body, "els": els, "line": t.line})
                            return
                    case "async":
                        block:
                            p += 1
                            if not isKw("def") and not isKw("for") and not isKw("with"):
                                raise bad()
                            stmt(out)
                            return
                    case "def":
                        out.push(defn())
                        return
                    case "class":
                        out.push(classdef())
                        return
                    case "try":
                        return void out.push(tryst())
                    case "with":
                        block:
                            p += 1
                            items = []
                            do:
                                const e = test()
                                as_ = None
                                if eatKw("as"):
                                    as_ = toTarget(bitor())
                                items.push({"e": e, "as": as_})
                            while eatOp(",")
                            out.push({"k": "with", "items": items, "body": suite(), "line": t.line})
                            return
            simple(out)
        def simple(out):
            cfor ; ; :
                out.push(simpleOne())
                if eatOp(";"):
                    if toks[p].t == "nl":
                        break
                    continue
                break
            endSimple()
        def dotted():
            s = wantName("expected a module name")
            while isOp("."):
                p += 1
                s += "." + wantName()
            return s
        def simpleOne():
            t = toks[p]
            if t.t == "kw":
                switch t.v:
                    case "pass":
                        p += 1
                        return {"k": "pass", "line": t.line}
                    case "break":
                        p += 1
                        return {"k": "break", "line": t.line}
                    case "continue":
                        p += 1
                        return {"k": "continue", "line": t.line}
                    case "return":
                        block:
                            p += 1
                            v = None
                            if toks[p].t != "nl" and toks[p].t != "eof" and not isOp(";"):
                                v = testlist(True)
                            return {"k": "return", "v": v, "line": t.line}
                    case "raise":
                        block:
                            p += 1
                            let e = None
                            from_ = None
                            if toks[p].t != "nl" and toks[p].t != "eof":
                                e = test()
                                if eatKw("from"):
                                    from_ = test()
                            return {"k": "raise", "e": e, "from": from_, "line": t.line}
                    case "global", "nonlocal":
                        block:
                            p += 1
                            const names = [wantName()]
                            while eatOp(","):
                                names.push(wantName())
                            return {"k": t.v, "names": names, "line": t.line}
                    case "del":
                        block:
                            p += 1
                            ts = [toTarget(bitor())]
                            while eatOp(","):
                                ts.push(toTarget(bitor()))
                            return {"k": "del", "targets": ts, "line": t.line}
                    case "assert":
                        block:
                            p += 1
                            c = test()
                            m = None
                            if eatOp(","):
                                m = test()
                            return {"k": "assert", "c": c, "m": m, "line": t.line}
                    case "import":
                        block:
                            p += 1
                            items = []
                            do:
                                const nm = dotted()
                                let as_ = None
                                if eatKw("as"):
                                    as_ = wantName()
                                items.push({"name": nm, "as": as_})
                            while eatOp(",")
                            return {"k": "import", "items": items, "line": t.line}
                    case "from":
                        block:
                            p += 1
                            mod = dotted()
                            if not eatKw("import"):
                                raise bad("expected 'import'")
                            const names = []
                            if eatOp("*"):
                                names.push({"name": "*"})
                            else:
                                par = eatOp("(")
                                do:
                                    if par and isOp(")"):
                                        break
                                    const nm = wantName()
                                    let as_ = None
                                    if eatKw("as"):
                                        as_ = wantName()
                                    names.push({"name": nm, "as": as_})
                                while eatOp(",")
                                if par:
                                    wantOp(")")
                            return {"k": "from", "mod": mod, "names": names, "line": t.line}
                    case "else", "elif", "except", "finally":
                        raise bad("'" + t.v + "' without a matching 'if' or 'try'")
            first = testlist(True)
            if isOp("="):
                targets = [toTarget(first)]
                value = None
                while eatOp("="):
                    value = testlist(True)
                    if isOp("="):
                        targets.push(toTarget(value))
                return {"k": "assign", "targets": targets, "v": value, "line": t.line}
            if toks[p].t == "op" and AUG.has(toks[p].v):
                o = toks[(p++)]
                if first.k != "name" and first.k != "attr" and first.k != "index":
                    raise SynErr("this cannot be changed with " + o.v, o.line, o.col)
                return {"k": "aug", "target": first, "op": o.v.slice(0, -1), "v": testlist(False), "line": o.line}
            if isOp(":") and (first.k == "name" or first.k == "attr" or first.k == "index"):
                p += 1
                test()
                if eatOp("="):
                    return {"k": "assign", "targets": [first], "v": testlist(True), "line": t.line}
                return {"k": "pass", "line": t.line}
            return {"k": "expr", "v": first, "line": t.line}
        def defn():
            t = toks[(p++)]
            name = wantName("expected a function name")
            wantOp("(", "expected '(' after the function name")
            params = paramList(")")
            wantOp(")")
            if eatOp("->"):
                test()
            return {"k": "def", "name": name, "params": params, "body": suite(), "line": t.line}
        def classdef():
            t = toks[(p++)]
            name = wantName("expected a class name")
            bases = []
            if eatOp("("):
                while not isOp(")"):
                    if toks[p].t == "name" and toks[p + 1].t == "op" and toks[p + 1].v == "=":
                        p += 2
                        test()
                    else:
                        bases.push(test())
                    if not eatOp(","):
                        break
                wantOp(")")
            return {"k": "class", "name": name, "bases": bases, "body": suite(), "line": t.line}
        def tryst():
            t = toks[(p++)]
            const body = suite()
            handlers = []
            els = None
            fin = None
            while isKw("except"):
                h = toks[(p++)]
                type = None
                name = None
                if not isOp(":"):
                    type = test()
                    if eatKw("as"):
                        name = wantName()
                handlers.push({"type": type, "name": name, "body": suite(), "line": h.line})
            if handlers.length and eatKw("else"):
                els = suite()
            if eatKw("finally"):
                fin = suite()
            if not handlers.length and not fin:
                raise bad("a 'try' needs an 'except' or a 'finally'")
            return {"k": "try", "body": body, "handlers": handlers, "els": els, "fin": fin, "line": t.line}
        if asExpr:
            e = testlist(True)
            if toks[p].t == "nl":
                p += 1
            if toks[p].t != "eof":
                raise bad()
            return e
        body = []
        while toks[p].t != "eof":
            if toks[p].t == "indent":
                raise bad("unexpected indent")
            if toks[p].t == "dedent":
                p += 1
                continue
            stmt(body)
        return {"k": "module", "body": body}
    # ---- ripple 2-core.js ----
    # Ripple, part 2: the values (classes, instances, dicts, sets, ranges...), errors, and the methods of the built-in types.
    TICK = {"tick": 1}
    BRK = {"c": 1}
    CNT = {"c": 2}
    cur = None
    # the task that is running right now (its call stack gives the traceback)
    class Raise:
        def constructor(exc):
            this.exc = exc
    class PyClass:
        def constructor(name, bases, attrs):
            this.name = name
            this.bases = bases or []
            this.attrs = attrs or Object.create(None)
            this.mro = None
    class PyInst:
        def constructor(cls):
            this.cls = cls
            this.d = Object.create(None)
    class PyFunc:
        def constructor(name, params, body, closure, file, lam):
            this.name = name
            this.params = params
            this.body = body
            this.closure = closure
            this.file = file
            this.lam = lam
            this.cls = None
            this.defs = None
            this.doc = None
    class BFn:
        def constructor(name, fn, gen):
            this.name = name
            this.fn = fn
            this.gen = not not gen
    class BType(BFn):
        def constructor(name, fn, chk, gen):
            super(name, fn, gen)
            this.chk = chk
    class Bound:
        def constructor(self, fn):
            this.self = self
            this.fn = fn
    class Prop:
        def constructor(fget, fset):
            this.fget = fget
            this.fset = fset
    class SMethod:
        def constructor(fn):
            this.fn = fn
    class CMethod:
        def constructor(fn):
            this.fn = fn
    class SuperP:
        def constructor(inst, cls):
            this.inst = inst
            this.cls = cls
    class Range:
        def constructor(a, b, s):
            this.a = a
            this.b = b
            this.s = s
        @property
        def len():
            return Math.max(0, Math.ceil((this.b - this.a) / this.s) if this.s > 0 else Math.ceil((this.a - this.b) / -this.s))
    class PyIter:
        def constructor(arr):
            this.arr = arr
            this.i = 0
    class Module:
        def constructor(name, attrs):
            this.name = name
            this.attrs = attrs
    def isTuple(v):
        return Array.isArray(v) and v.__t == True
    def mkT(a):
        a.__t = True
        return a
    def isHost(v):
        return v is not null and typeof(v) == "object" and v.__host == True
    def nk(k):
        # the key a dict or set really uses (True is 1, tuples compare by what they hold)
        if typeof(k) == "boolean":
            return +k
        if Array.isArray(k):
            if not k.__t:
                raise err("TypeError", "unhashable type: 'list'")
            def map_x(x):
                y = nk(x)
                return typeof(y) + ":" + String(y)
            return "\u0000T" + k.map(map_x).join("\u0001")
        if isinstance(k, Dict):
            raise err("TypeError", "unhashable type: 'dict'")
        if isinstance(k, PySet):
            raise err("TypeError", "unhashable type: 'set'")
        return k
    js(r"""class Dict {
  constructor() { this.m = new Map(); }
  get(k) { const e = this.m.get(nk(k)); return e ? e[1] : undefined; }
  set(k, v) { const key = nk(k), e = this.m.get(key); if (e) e[1] = v; else this.m.set(key, [k, v]); }
  has(k) { return this.m.has(nk(k)); }
  del(k) { return this.m.delete(nk(k)); }
  keys() { return Array.from(this.m.values(), (e) => e[0]); }
  vals() { return Array.from(this.m.values(), (e) => e[1]); }
  items() { return Array.from(this.m.values(), (e) => mkT([e[0], e[1]])); }
  get size() { return this.m.size; }
}""")
    declare Dict
    js(r"""class PySet {
  constructor(a) { this.m = new Map(); if (a) a.forEach((x) => this.add(x)); }
  add(x) { const k = nk(x); if (!this.m.has(k)) this.m.set(k, x); }
  has(x) { return this.m.has(nk(x)); }
  del(x) { return this.m.delete(nk(x)); }
  vals() { return Array.from(this.m.values()); }
  get size() { return this.m.size; }
}""")
    declare PySet
    def mkDict(pairs):
        d = new Dict()
        def each_2([k, v]):
            return d.set(k, v)
        (pairs or []).forEach(each_2)
        return d
    # ---------- classes and errors ----------
    def mroOf(c):
        if c.mro:
            return c.mro
        out = []
        def visit(x):
            i = out.indexOf(x)
            if i >= 0:
                out.splice(i, 1)
            out.push(x)
            x.bases.forEach(visit)
        visit(c)
        return (c.mro := out)
    def findAttr(c, name):
        m = mroOf(c)
        cfor let i = 0; i < m.length; i += 1:
            v = m[i].attrs[name]
            if v != undefined:
                return v
        return undefined
    def isSub(c, base):
        return mroOf(c).indexOf(base) >= 0
    OBJECT = PyClass("object", [])
    EXC = {}
    def mkExc(name, base):
        c = PyClass(name, [base or OBJECT])
        EXC[name] = c
        return c
    BASEEXC = mkExc("BaseException")
    def fn_a(a):
        a[0].d.args = mkT(a.slice(1))
        return None
    BASEEXC.attrs.__init__ = BFn("__init__", fn_a)
    EXCEPTION = mkExc("Exception", BASEEXC)
    def each_3([n, b]):
        return mkExc(n, EXC[b] if b else EXCEPTION)
    [["ArithmeticError"], ["ZeroDivisionError", "ArithmeticError"], ["OverflowError", "ArithmeticError"], ["AssertionError"], ["AttributeError"], ["ImportError"], ["ModuleNotFoundError", "ImportError"], ["LookupError"], ["IndexError", "LookupError"], ["KeyError", "LookupError"], ["NameError"], ["UnboundLocalError", "NameError"], ["OSError"], ["RuntimeError"], ["RecursionError", "RuntimeError"], ["NotImplementedError", "RuntimeError"], ["StopIteration"], ["SyntaxError"], ["TypeError"], ["ValueError"], ["UnicodeError", "ValueError"], ["TimeoutError", "OSError"]].forEach(each_3)
    EXC.KeyboardInterrupt = mkExc("KeyboardInterrupt", BASEEXC)
    def makeExc(name, msg):
        i = PyInst(EXC[name] or EXC.RuntimeError)
        i.d.args = mkT([] if msg == undefined else [msg])
        return i
    def err(name, msg):
        return Raise(makeExc(name, msg))
    def excText(exc):
        a = exc.d.args or []
        return "" if a.length == 0 else ((a[0] if typeof(a[0]) == "string" else reprSync(a[0])) if a.length == 1 else reprSync(mkT(a)))
    # ---------- names of types, truthiness ----------
    def typeName(v):
        if v is null or v == undefined:
            return "NoneType"
        t = typeof(v)
        if t == "number":
            return "int" if Number.isInteger(v) else "float"
        if t == "boolean":
            return "bool"
        if t == "string":
            return "str"
        if Array.isArray(v):
            return "tuple" if v.__t else "list"
        if isinstance(v, Dict):
            return "dict"
        if isinstance(v, PySet):
            return "set"
        if isinstance(v, Range):
            return "range"
        if isinstance(v, PyInst):
            return v.cls.name
        if isinstance(v, PyClass) or isinstance(v, BType):
            return "type"
        if isinstance(v, PyFunc) or isinstance(v, BFn) or isinstance(v, Bound):
            return "function"
        if isinstance(v, Module):
            return "module"
        if isHost(v):
            return v.$type() if v.$type else "object"
        return "object"
    def truthy(v):
        if v is null or v == undefined or v == False or v == 0 or v == "":
            return False
        if v == True:
            return True
        if typeof(v) == "number":
            return not isNaN(v)
        if Array.isArray(v):
            return v.length > 0
        if isinstance(v, Dict) or isinstance(v, PySet):
            return v.size > 0
        if isinstance(v, Range):
            return v.len > 0
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__bool__")
            if f:
                return truthy(run0(callv(f, [v])))
            f = findAttr(v.cls, "__len__")
            if f:
                return run0(callv(f, [v])) > 0
        return True
    # ---------- showing values: str() and repr() (a value with a __str__ or __repr__ is asked) ----------
    def numStr(x):
        if x != x:
            return "nan"
        if x == Infinity:
            return "inf"
        if x == -Infinity:
            return "-inf"
        if Object.is(x, -0):
            return "-0"
        return String(x)
    def strRepr(s):
        q = "\"" if s.includes("'") and not s.includes("\"") else "'"
        o = q
        for ch in s:
            c = ch.codePointAt(0)
            o += "\\" + q if ch == q else ("\\\\" if ch == "\\" else ("\\n" if ch == "\n" else ("\\t" if ch == "\t" else ("\\r" if ch == "\r" else ("\\x" + ("0" if c < 16 else "") + c.toString(16) if c < 32 or c == 127 else ch)))))
        return o + q
    def rep(v, depth):
        depth = depth or 0
        if depth > 30:
            return "..."
        if v is null or v == undefined:
            return "None"
        t = typeof(v)
        if t == "string":
            return strRepr(v)
        if t == "number":
            return numStr(v)
        if t == "boolean":
            return "True" if v else "False"
        if Array.isArray(v):
            const p = []
            for x in v:
                p.push(yield from rep(x, depth + 1))
            return "(" + p.join(", ") + ("," if p.length == 1 else "") + ")" if v.__t else "[" + p.join(", ") + "]"
        if isinstance(v, Dict):
            const p = []
            for k, x in v.m.values():
                p.push((yield from rep(k, depth + 1)) + ": " + (yield from rep(x, depth + 1)))
            return "{" + p.join(", ") + "}"
        if isinstance(v, PySet):
            if not v.size:
                return "set()"
            const p = []
            for x in v.m.values():
                p.push(yield from rep(x, depth + 1))
            return "{" + p.join(", ") + "}"
        if isinstance(v, Range):
            return "range(" + v.a + ", " + v.b + (", " + v.s if v.s != 1 else "") + ")"
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__repr__")
            if f:
                return yield from callv(f, [v])
            if isSub(v.cls, BASEEXC):
                return v.cls.name + "(" + (v.d.args or []).map(reprSync).join(", ") + ")"
            return "<" + v.cls.name + " object>"
        if isinstance(v, PyClass):
            return "<class '" + v.name + "'>"
        if isinstance(v, BType):
            return "<class '" + v.name + "'>"
        if isinstance(v, PyFunc):
            return "<function " + v.name + ">"
        if isinstance(v, BFn):
            return "<built-in function " + v.name + ">"
        if isinstance(v, Bound):
            return "<bound method " + (v.fn.name or "") + ">"
        if isinstance(v, Module):
            return "<module '" + v.name + "'>"
        if isinstance(v, PyIter):
            return "<iterator>"
        if isHost(v):
            return v.$repr() if v.$repr else "<" + typeName(v) + ">"
        return String(v)
    def str(v):
        if typeof(v) == "string":
            return v
        if v is null or v == undefined or typeof(v) != "object":
            return yield from rep(v)
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__str__")
            if f:
                return yield from callv(f, [v])
            if isSub(v.cls, BASEEXC):
                return excText(v)
        return yield from rep(v)
    def run0(g):
        r = g.next()
        while not r.done:
            r = g.next()
        return r.value
    # finish a generator that never has to wait
    def reprSync(v):
        return run0(rep(v))
    def strSync(v):
        return run0(str(v))
    # ---------- tiny helpers for the built-in methods ----------
    def G(f):
        f.gen = True
        return f
    def need(a, lo, hi, nm):
        if a.length < lo or a.length > hi:
            raise err("TypeError", nm + "() takes " + ("exactly " + lo if lo == hi else "from " + lo + " to " + hi) + " argument" + ("" if hi == 1 else "s") + " (" + a.length + " given)")
    def intArg(v, nm):
        if typeof(v) == "boolean":
            return +v
        if typeof(v) != "number" or not Number.isInteger(v):
            raise err("TypeError", (nm or "index") + " must be an integer, not " + typeName(v))
        return v
    def kwGet(k, name, d):
        return k[name] if k and k[name] != undefined else d
    def normIdx(i, len, what):
        i = intArg(i)
        if i < 0:
            i += len
        if i < 0 or i >= len:
            raise err("IndexError", what + " index out of range")
        return i
    def sliceBounds(len, lo, hi, st):
        st = 1 if st == None else intArg(st, "slice step")
        if st == 0:
            raise err("ValueError", "slice step cannot be zero")
        def clamp(x, dflt, lowB, highB):
            if x == None:
                return dflt
            x = intArg(x, "slice index")
            if x < 0:
                x += len
            return Math.max(lowB, Math.min(highB, x))
        if st > 0:
            return {"a": clamp(lo, 0, 0, len), "b": clamp(hi, len, 0, len), "s": st}
        return {"a": clamp(lo, len - 1, -1, len - 1), "b": -1 if lo == undefined and hi == None else clamp(hi, -1, -1, len - 1), "s": st}
    def sliceIdx(len, lo, hi, st):
        js(r"""const { a, b, s } = sliceBounds(len, lo, hi, st), out = [];""")
        declare a, b, s, out
        if s > 0:
            cfor let i = a; i < b; i += s:
                out.push(i)
        else:
            cfor let i = a; i > b; i += s:
                out.push(i)
        return out
    # the python % and // for numbers
    def pmod(a, b):
        if b == 0:
            raise err("ZeroDivisionError", "modulo by zero")
        r = a % b
        return r + b if r != 0 and (r < 0) != (b < 0) else r
    def fdiv(a, b):
        if b == 0:
            raise err("ZeroDivisionError", "integer division or modulo by zero")
        return Math.floor(a / b)
    def pyRound(x, nd):
        if nd == None or nd == undefined:
            r = Math.round(x)
            return (2 * Math.round(x / 2) if Math.abs(x % 1) == 0.5 else r) + 0
        f = Math.pow(10, nd)
        v = Math.round(Math.abs(x) * f) / f
        return Math.sign(x) * (Number(v.toFixed(Math.max(0, nd))) if isFinite(v) else v) + 0
    # ---------- format specs: f"{x:>8.2f}" and "{:,}".format(n) ----------
    def fmtSpec(v, spec):
        if not spec:
            return strSync(v)
        m = regex(r"^(?:(.)?([<>^=]))?([+\- ])?(#)?(0)?(\d+)?([,_])?(?:\.(\d+))?([bcdeEfFgGnosxX%])?$", "s").exec(spec)
        if not m:
            raise err("ValueError", "invalid format specifier '" + spec + "'")
        fill = m[1]
        align = m[2]
        sign = m[3] or "-"
        alt = m[4]
        zero = m[5]
        width = +m[6] if m[6] else 0
        grp = m[7]
        prec = +m[8] if m[8] != None else None
        type = m[9]
        let body
        isNum = typeof(v) == "number" or typeof(v) == "boolean"
        if typeof(v) == "boolean" and not type:
            isNum = False
        if isNum:
            x = +v
            neg = x < 0 or Object.is(x, -0)
            x = Math.abs(x)
            if not type:
                type = "d" if Number.isInteger(x) and prec == None else ("g" if prec != None else "r")
            if type == "d" or type == "n":
                if not Number.isInteger(x):
                    raise err("ValueError", "Unknown format code 'd' for object of type 'float'")
                body = String(x)
            elif type == "f" or type == "F":
                body = x.toFixed(6 if prec == None else prec)
            elif type == "e" or type == "E":
                body = x.toExponential(6 if prec == None else prec).replace(regex(r"e([+-])(\d)$", ""), "e$10$2")
                if type == "E":
                    body = body.toUpperCase()
            elif type == "g" or type == "G":
                p = 6 if prec == None else Math.max(1, prec)
                e = 0 if x == 0 else Math.floor(Math.log10(x))
                body = x.toExponential(p - 1).replace(regex(r"\.?0+e", ""), "e").replace(regex(r"e([+-])(\d)$", ""), "e$10$2") if e < -4 or e >= p else String(parseFloat(x.toPrecision(p)))
            elif type == "%":
                body = (x * 100).toFixed(6 if prec == None else prec) + "%"
            elif type == "x":
                body = ("0x" if alt else "") + x.toString(16)
            elif type == "X":
                body = ("0X" if alt else "") + x.toString(16).toUpperCase()
            elif type == "o":
                body = ("0o" if alt else "") + x.toString(8)
            elif type == "b":
                body = ("0b" if alt else "") + x.toString(2)
            elif type == "c":
                body = String.fromCodePoint(x)
            elif type == "r":
                body = numStr(x)
            else:
                raise err("ValueError", "Unknown format code '" + type + "' for object of type '" + typeName(v) + "'")
            if grp and regex(r"^[0-9]", "").test(body):
                const [ip, fp] = body.split(".")
                body = ip.replace(regex(r"\B(?=(\d{3})+(?!\d))", "g"), grp) + ("." + fp if fp != None else "")
            sg = "-" if neg else ("+" if sign == "+" else (" " if sign == " " else ""))
            if zero and not align:
                fill = "0"
                align = "="
            if not align:
                align = ">"
            if not fill:
                fill = " "
            len = sg.length + body.length
            const pad = Math.max(0, width - len)
            if align == "=":
                return sg + fill.repeat(pad) + body
            if align == "<":
                return sg + body + fill.repeat(pad)
            if align == "^":
                const l = pad >> 1
                return fill.repeat(l) + sg + body + fill.repeat(pad - l)
            return fill.repeat(pad) + sg + body
        body = strSync(v)
        if type and type != "s":
            raise err("ValueError", "Unknown format code '" + type + "' for object of type '" + typeName(v) + "'")
        if prec != None:
            body = body.slice(0, prec)
        if not fill:
            fill = "0" if zero else " "
        if not align:
            align = "<"
        const pad = Math.max(0, width - body.length)
        if align == ">":
            return fill.repeat(pad) + body
        if align == "^":
            const l = pad >> 1
            return fill.repeat(l) + body + fill.repeat(pad - l)
        return body + fill.repeat(pad)
    def fmtValue(v, conv, spec):
        if conv == "r" or conv == "a":
            v = yield from rep(v)
        elif conv == "s":
            v = yield from str(v)
        if isinstance(v, PyInst) and spec:
            f = findAttr(v.cls, "__format__")
            if f:
                return yield from callv(f, [v, spec])
        return fmtSpec(v, spec)
    # "%d items" % x
    def pctFormat(f, args):
        arr = args if isTuple(args) else [args]
        ai = 0
        named = isinstance(args, Dict)
        out = ""
        re = regex(r"%(?:\(([^)]*)\))?([#0\- +]*)(\*|\d+)?(?:\.(\d+))?([diouxXeEfFgGcrsa%])", "g")
        last = 0
        let m
        while (m := re.exec(f)):
            out += f.slice(last, m.index)
            last = re.lastIndex
            t = m[5]
            if t == "%":
                out += "%"
                continue
            v = args.get(m[1]) if named and m[1] != None else arr[(ai++)]
            if v == undefined and not (named and m[1] != None):
                raise err("TypeError", "not enough arguments for format string")
            flags = m[2] or ""
            w = arr[ai - 1] if m[3] == "*" else m[3] or ""
            prec = m[4]
            let s
            if t == "s":
                s = yield from str(v)
            elif t == "r" or t == "a":
                s = yield from rep(v)
            elif t == "c":
                s = String.fromCodePoint(v) if typeof(v) == "number" else String(v)
            else:
                sp = ("+" if flags.includes("+") else (" " if flags.includes(" ") else "")) + ("0" if flags.includes("0") and not flags.includes("-") else "") + (("<" if flags.includes("-") else ">") + w if w else "") + ("." + prec if prec != None else "") + ("d" if t == "i" or t == "u" else t)
                out += fmtSpec((Math.trunc(v) if t == "d" or t == "i" or t == "u" else v) if typeof(v) == "number" else +v, sp.replace(regex(r"^([+ ]?)(0?)([<>])", ""), "$1$2$3").replace(regex(r"^([+ ]?)0>", ""), "$10"))
                continue
            if prec != None and t == "s":
                s = s.slice(0, +prec)
            if w:
                s = s.padEnd(+w) if flags.includes("-") else s.padStart(+w)
            out += s
        return out + f.slice(last)
    # "{} and {name:>5}".format(...)
    def strFormat(f, a, k):
        auto = 0
        out = ""
        i = 0
        while i < f.length:
            c = f[i]
            if c == "{":
                if f[i + 1] == "{":
                    out += "{"
                    i += 2
                    continue
                j = f.indexOf("}", i)
                if j < 0:
                    raise err("ValueError", "Single '{' encountered in format string")
                field = f.slice(i + 1, j)
                conv = None
                spec = ""
                ci = field.indexOf(":")
                if ci >= 0:
                    spec = field.slice(ci + 1)
                    field = field.slice(0, ci)
                bi = field.indexOf("!")
                if bi >= 0:
                    conv = field.slice(bi + 1)
                    field = field.slice(0, bi)
                if spec.includes("{"):
                    def replace_2(_, nm):
                        return strSync(a[(auto++)] if nm == "" else (a[+nm] if regex(r"^\d+$", "").test(nm) else k[nm]))
                    spec = spec.replace(regex(r"\{(\w*)\}", "g"), replace_2)
                base = field.split(regex(r"[.\[]", ""))[0]
                v = a[(auto++)] if base == "" else (a[+base] if regex(r"^\d+$", "").test(base) else k and k[base])
                if v == undefined:
                    raise err("IndexError" if base == "" or regex(r"^\d+$", "").test(base) else "KeyError", "Replacement index " + (auto - 1 if base == "" else base) + " out of range for positional args tuple" if base == "" or regex(r"^\d+$", "").test(base) else strRepr(base))
                rest = field.slice(base.length)
                re = regex(r"\.(\w+)|\[(\w+)\]", "g")
                let mm
                while (mm := re.exec(rest)):
                    v = (yield from getAttr(v, mm[1])) if mm[1] else (yield from getItem(v, +mm[2] if regex(r"^\d+$", "").test(mm[2]) else mm[2]))
                out += yield from fmtValue(v, conv, spec)
                i = j + 1
                continue
            if c == "}":
                if f[i + 1] == "}":
                    out += "}"
                    i += 2
                    continue
                raise err("ValueError", "Single '}' encountered in format string")
            out += c
            i += 1
        return out
    # ---------- list-ifying: for loops, list(), join, sorted ... ----------
    def toList(v):
        if Array.isArray(v):
            return v
        if typeof(v) == "string":
            return Array.from(v)
        if isinstance(v, Dict):
            return v.keys()
        if isinstance(v, PySet):
            return v.vals()
        if isinstance(v, Range):
            n = v.len
            if n > 5e6:
                raise err("MemoryError" if "MemoryError" in EXC else "RuntimeError", "range is too big to make a list")
            o = Array(n)
            cfor let i = 0; i < n; i += 1:
                o[i] = v.a + i * v.s
            return o
        if isinstance(v, PyIter):
            const r = v.arr.slice(v.i)
            v.i = v.arr.length
            return r
        if isinstance(v, PyInst):
            it = findAttr(v.cls, "__iter__")
            if it:
                const r = yield from callv(it, [v])
                if r == v:
                    nx = findAttr(v.cls, "__next__")
                    if not nx:
                        raise err("TypeError", "iter() returned an object with no __next__")
                    const out = []
                    cfor ; ; :
                        try:
                            out.push(yield from callv(nx, [v]))
                        except Exception as e:
                            if isinstance(e, Raise) and isSub(e.exc.cls, EXC.StopIteration):
                                break
                            raise e
                        if out.length > 5e6:
                            raise err("RuntimeError", "this iterator never stops")
                    return out
                return yield from toList(r)
            gi = findAttr(v.cls, "__getitem__")
            if gi:
                const out = []
                cfor let i = 0; ; i += 1:
                    try:
                        out.push(yield from callv(gi, [v, i]))
                    except Exception as e:
                        if isinstance(e, Raise) and isSub(e.exc.cls, EXC.IndexError):
                            break
                        raise e
                return out
        if isHost(v) and v.$iter:
            return v.$iter()
        raise err("TypeError", "'" + typeName(v) + "' object is not iterable")
    # sorting: a stable merge sort that can ask a user's __lt__ or key function
    def msort(arr, lt):
        if arr.length < 2:
            return arr.slice()
        mid = arr.length >> 1
        l = yield from msort(arr.slice(0, mid), lt)
        r = yield from msort(arr.slice(mid), lt)
        out = []
        i = 0
        j = 0
        while i < l.length and j < r.length:
            if yield from lt(r[j], l[i]):
                out.push(r[(j++)])
            else:
                out.push(l[(i++)])
        while i < l.length:
            out.push(l[(i++)])
        while j < r.length:
            out.push(r[(j++)])
        return out
    def sortBy(items, key, reverse):
        keys = []
        for x in items:
            keys.push((yield from callv(key, [x])) if key else x)
        def map_2(_, i):
            return i
        const idx = items.map(map_2)
        def msort_fn_a(a, b):
            return yield from order("<", keys[a], keys[b])
        sorted = yield from msort(idx, msort_fn_a)
        if reverse:
            # reversed but stable for equal keys
            out = []
            i = 0
            n = sorted.length
            groups = []
            while i < n:
                j = i + 1
                while j < n and not (yield from order("<", keys[sorted[i]], keys[sorted[j]])):
                    j += 1
                groups.push(sorted.slice(i, j))
                i = j
            def each_g(g):
                def each_x_2(x):
                    return out.push(items[x])
                return g.forEach(each_x_2)
            groups.reverse().forEach(each_g)
            return out
        def map_i(i):
            return items[i]
        return sorted.map(map_i)
    # ---------- the methods of str, list, dict, set, tuple ----------
    def pyStrip(s, chars, l, r):
        if chars == None:
            return s.trim() if l and r else (s.replace(regex(r"^\s+", ""), "") if l else s.replace(regex(r"\s+$", ""), ""))
        a = 0
        b = s.length
        if l:
            while a < b and chars.includes(s[a]):
                a += 1
        if r:
            while b > a and chars.includes(s[b - 1]):
                b -= 1
        return s.slice(a, b)
    def strArg(v, nm):
        if typeof(v) != "string":
            raise err("TypeError", nm + " must be str, not " + typeName(v))
        return v
    def upper_2(s):
        return s.toUpperCase()
    def lower_2(s):
        return s.toLowerCase()
    def casefold_2(s):
        return s.toLowerCase()
    def swapcase_2(s):
        def from_fn_c(c):
            return c.toLowerCase() if c == c.toUpperCase() else c.toUpperCase()
        return Array.from(s, from_fn_c).join("")
    def title_2(s):
        def replace_m_2(m, a, b):
            return a + b.toUpperCase()
        return s.toLowerCase().replace(regex(r"(^|[^A-Za-z'])([a-z])", "g"), replace_m_2)
    def capitalize_2(s):
        return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
    def strip_2(s, a):
        return pyStrip(s, a[0], True, True)
    def lstrip_2(s, a):
        return pyStrip(s, a[0], True, False)
    def rstrip_2(s, a):
        return pyStrip(s, a[0], False, True)
    def split_2(s, a, k):
        sep = a[0] if a[0] != undefined else kwGet(k, "sep", None)
        mx = a[1] if a[1] != undefined else kwGet(k, "maxsplit", -1)
        if sep is null:
            const parts = [] if s.trim() == "" else s.trim().split(regex(r"\s+", ""))
            if mx >= 0 and parts.length > mx + 1:
                head = parts.slice(0, mx)
                rest = s.trim()
                for h in head:
                    rest = rest.slice(rest.indexOf(h) + h.length).replace(regex(r"^\s+", ""), "")
                return head.concat([rest])
            return parts
        if sep == "":
            raise err("ValueError", "empty separator")
        const parts = s.split(sep)
        if mx >= 0 and parts.length > mx + 1:
            return parts.slice(0, mx).concat([parts.slice(mx).join(sep)])
        return parts
    def rsplit_2(s, a, k):
        sep = a[0] if a[0] != undefined else None
        mx = a[1] if a[1] != undefined else kwGet(k, "maxsplit", -1)
        if sep is null:
            return STR.split(s, [None, mx], None)
        parts = s.split(sep)
        if mx >= 0 and parts.length > mx + 1:
            return [parts.slice(0, parts.length - mx).join(sep)].concat(parts.slice(parts.length - mx))
        return parts
    def splitlines_2(s):
        def keep_x(x, i, arr):
            return not (i == arr.length - 1 and x == "")
        return s.split(regex(r"\r?\n", "")).filter(keep_x)
    def g_fn_s(s, a):
        items = yield from toList(a[0])
        for x in items:
            if typeof(x) != "string":
                raise err("TypeError", "sequence item: expected str instance, " + typeName(x) + " found")
        return items.join(s)
    def replace_3(s, a):
        strArg(a[0], "replace() argument 1")
        n = -1 if a[2] == undefined else a[2]
        if n < 0:
            return s.split(a[0]).join(a[1])
        out = ""
        i = 0
        c = 0
        while c < n:
            j = s.indexOf(a[0], i)
            if j < 0:
                break
            out += s.slice(i, j) + a[1]
            i = j + a[0].length
            c += 1
        return out + s.slice(i)
    def startswith_2(s, a):
        def any_p(p):
            return s.startsWith(p, a[1] or 0)
        return a[0].some(any_p) if Array.isArray(a[0]) else s.startsWith(strArg(a[0], "startswith() argument"), a[1] or 0)
    def endswith_2(s, a):
        def any_p_2(p):
            return s.endsWith(p)
        return a[0].some(any_p_2) if Array.isArray(a[0]) else s.endsWith(strArg(a[0], "endswith() argument"))
    def find_2(s, a):
        return s.indexOf(a[0], a[1] or 0)
    def rfind_2(s, a):
        return s.lastIndexOf(a[0])
    def index_2(s, a):
        i = s.indexOf(a[0], a[1] or 0)
        if i < 0:
            raise err("ValueError", "substring not found")
        return i
    def rindex_2(s, a):
        i = s.lastIndexOf(a[0])
        if i < 0:
            raise err("ValueError", "substring not found")
        return i
    def count_2(s, a):
        return s.length + 1 if a[0] == "" else s.split(a[0]).length - 1
    def isdigit_2(s):
        return regex(r"^[0-9]+$", "").test(s)
    def isnumeric_2(s):
        return regex(r"^[0-9]+$", "").test(s)
    def isdecimal_2(s):
        return regex(r"^[0-9]+$", "").test(s)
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
    def isidentifier_2(s):
        return regex(r"^[A-Za-z_][A-Za-z0-9_]*$", "").test(s)
    def istitle_2(s):
        return s != "" and STR.title(s) == s
    def zfill_2(s, a):
        w = a[0]
        sg = s[0] if regex(r"^[+-]", "").test(s) else ""
        b = s.slice(1) if sg else s
        return sg + b.padStart(w - sg.length, "0")
    def center_2(s, a):
        w = a[0]
        f = a[1] or " "
        pad = Math.max(0, w - s.length)
        l = pad >> 1
        return f.repeat(l) + s + f.repeat(pad - l)
    def ljust_2(s, a):
        return s.padEnd(a[0], a[1] or " ")
    def rjust_2(s, a):
        return s.padStart(a[0], a[1] or " ")
    def g_fn_s_2(s, a, k):
        return yield from strFormat(s, a, k or {})
    def g_fn_s_3(s, a):
        k = {}
        def each_x_3(x):
            k[x] = a[0].get(x)
        a[0].keys().forEach(each_x_3)
        return yield from strFormat(s, [], k)
    def partition_2(s, a):
        i = s.indexOf(a[0])
        return mkT([s, "", ""]) if i < 0 else mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)])
    def rpartition_2(s, a):
        i = s.lastIndexOf(a[0])
        return mkT(["", "", s]) if i < 0 else mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)])
    def removeprefix_2(s, a):
        return s.slice(a[0].length) if s.startsWith(a[0]) else s
    def removesuffix_2(s, a):
        return s.slice(0, -a[0].length) if a[0] and s.endsWith(a[0]) else s
    def expandtabs_2(s, a):
        return s.replace(regex(r"\t", "g"), " ".repeat(a[0] or 8))
    def __len___2(s):
        return s.length
    STR = {"upper": upper_2, "lower": lower_2, "casefold": casefold_2, "swapcase": swapcase_2, "title": title_2, "capitalize": capitalize_2, "strip": strip_2, "lstrip": lstrip_2, "rstrip": rstrip_2, "split": split_2, "rsplit": rsplit_2, "splitlines": splitlines_2, "join": G(g_fn_s), "replace": replace_3, "startswith": startswith_2, "endswith": endswith_2, "find": find_2, "rfind": rfind_2, "index": index_2, "rindex": rindex_2, "count": count_2, "isdigit": isdigit_2, "isnumeric": isnumeric_2, "isdecimal": isdecimal_2, "isalpha": isalpha_2, "isalnum": isalnum_2, "isspace": isspace_2, "isupper": isupper_2, "islower": islower_2, "isidentifier": isidentifier_2, "istitle": istitle_2, "zfill": zfill_2, "center": center_2, "ljust": ljust_2, "rjust": rjust_2, "format": G(g_fn_s_2), "format_map": G(g_fn_s_3), "partition": partition_2, "rpartition": rpartition_2, "removeprefix": removeprefix_2, "removesuffix": removesuffix_2, "expandtabs": expandtabs_2, "__len__": __len___2}
    def append_2(l, a):
        if l.__t:
            raise err("AttributeError", "'tuple' object has no attribute 'append'")
        need(a, 1, 1, "append")
        l.push(a[0])
        return None
    def g_fn_l(l, a):
        it = yield from toList(a[0])
        c = it.slice()
        for x in c:
            l.push(x)
        return None
    def insert_2(l, a):
        i = intArg(a[0])
        if i < 0:
            i = Math.max(0, l.length + i)
        l.splice(Math.min(i, l.length), 0, a[1])
        return None
    def pop_2(l, a):
        if not l.length:
            raise err("IndexError", "pop from empty list")
        i = normIdx(a[0], l.length, "pop") if a.length else l.length - 1
        return l.splice(i, 1)[0]
    def g_fn_l_2(l, a):
        cfor let i = 0; i < l.length; i += 1:
            if yield from eqv(l[i], a[0]):
                l.splice(i, 1)
                return None
        raise err("ValueError", "list.remove(x): x not in list")
    def g_fn_l_3(l, a):
        cfor let i = a[1] or 0; i < l.length; i += 1:
            if yield from eqv(l[i], a[0]):
                return i
        raise err("ValueError", "list.index(x): x not in list")
    def g_fn_l_4(l, a):
        n = 0
        for x in l:
            if yield from eqv(x, a[0]):
                n += 1
        return n
    def g_fn_l_5(l, a, k):
        s = yield from sortBy(l, kwGet(k, "key", None), truthy(kwGet(k, "reverse", False)))
        def each_x_4(x, i):
            l[i] = x
        s.forEach(each_x_4)
        return None
    def reverse_2(l):
        l.reverse()
        return None
    def copy_2(l):
        return l if l.__t else l.slice()
    def clear_2(l):
        l.length = 0
        return None
    LIST = {"append": append_2, "extend": G(g_fn_l), "insert": insert_2, "pop": pop_2, "remove": G(g_fn_l_2), "index": G(g_fn_l_3), "count": G(g_fn_l_4), "sort": G(g_fn_l_5), "reverse": reverse_2, "copy": copy_2, "clear": clear_2}
    TUPLE = {"index": LIST.index, "count": LIST.count}
    def get_2(d, a):
        v = d.get(a[0])
        return (a[1] if a.length > 1 else None) if v == undefined else v
    def keys_2(d):
        return d.keys()
    def values_2(d):
        return d.vals()
    def items_2(d):
        return d.items()
    def pop_3(d, a):
        v = d.get(a[0])
        if v == undefined:
            if a.length > 1:
                return a[1]
            raise err("KeyError", reprSync(a[0]))
        d.del(a[0])
        return v
    def popitem_2(d):
        it = d.items()
        if not it.length:
            raise err("KeyError", "popitem(): dictionary is empty")
        e = it[it.length - 1]
        d.del(e[0])
        return e
    def setdefault_2(d, a):
        v = d.get(a[0])
        if v != undefined:
            return v
        x = a[1] if a.length > 1 else None
        d.set(a[0], x)
        return x
    def g_fn_d(d, a, k):
        if isinstance(a[0], Dict):
            def each_e(e):
                return d.set(e[0], e[1])
            a[0].items().forEach(each_e)
        elif a[0] != None:
            for e in yield from toList(a[0]):
                d.set(e[0], e[1])
        if k:
            def each_x_5(x):
                return d.set(x, k[x])
            Object.keys(k).forEach(each_x_5)
        return None
    def copy_3(d):
        n = new Dict()
        def each_e_2(e):
            return n.set(e[0], e[1])
        d.items().forEach(each_e_2)
        return n
    def clear_3(d):
        d.m.clear()
        return None
    DICT = {"get": get_2, "keys": keys_2, "values": values_2, "items": items_2, "pop": pop_3, "popitem": popitem_2, "setdefault": setdefault_2, "update": G(g_fn_d), "copy": copy_3, "clear": clear_3}
    def add_2(s, a):
        s.add(a[0])
        return None
    def remove_2(s, a):
        if not s.del(a[0]):
            raise err("KeyError", reprSync(a[0]))
        return None
    def discard_2(s, a):
        s.del(a[0])
        return None
    def pop_4(s):
        v = s.vals()
        if not v.length:
            raise err("KeyError", "pop from an empty set")
        s.del(v[0])
        return v[0]
    def clear_4(s):
        s.m.clear()
        return None
    def copy_4(s):
        return new PySet(s.vals())
    def g_fn_s_4(s, a):
        for o in a:
            for x in yield from toList(o):
                s.add(x)
        return None
    def g_fn_s_5(s, a):
        r = new PySet(s.vals())
        for o in a:
            for x in yield from toList(o):
                r.add(x)
        return r
    def g_fn_s_6(s, a):
        r = new PySet(s.vals())
        for o in a:
            const t = new PySet(yield from toList(o))
            def keep_x_2(x):
                return t.has(x)
            r = new PySet(r.vals().filter(keep_x_2))
        return r
    def g_fn_s_7(s, a):
        r = new PySet(s.vals())
        for o in a:
            for x in yield from toList(o):
                r.del(x)
        return r
    def g_fn_s_8(s, a):
        t = new PySet(yield from toList(a[0]))
        def keep_x_3(x):
            return not t.has(x)
        def keep_x_4(x):
            return not s.has(x)
        return new PySet(s.vals().filter(keep_x_3).concat(t.vals().filter(keep_x_4)))
    def g_fn_s_9(s, a):
        t = new PySet(yield from toList(a[0]))
        def all_x(x):
            return t.has(x)
        return s.vals().every(all_x)
    def g_fn_s_10(s, a):
        t = yield from toList(a[0])
        def all_x_2(x):
            return s.has(x)
        return t.every(all_x_2)
    def g_fn_s_11(s, a):
        t = yield from toList(a[0])
        def any_x(x):
            return s.has(x)
        return not t.some(any_x)
    SETM = {"add": add_2, "remove": remove_2, "discard": discard_2, "pop": pop_4, "clear": clear_4, "copy": copy_4, "update": G(g_fn_s_4), "union": G(g_fn_s_5), "intersection": G(g_fn_s_6), "difference": G(g_fn_s_7), "symmetric_difference": G(g_fn_s_8), "issubset": G(g_fn_s_9), "issuperset": G(g_fn_s_10), "isdisjoint": G(g_fn_s_11)}
    def is_integer_2(n):
        return Number.isInteger(n)
    def bit_length_2(n):
        return 0 if n == 0 else Math.floor(Math.log2(Math.abs(n))) + 1
    def conjugate_2(n):
        return n
    def __abs___2(n):
        return Math.abs(n)
    NUMM = {"is_integer": is_integer_2, "bit_length": bit_length_2, "conjugate": conjugate_2, "__abs__": __abs___2}
    # ---- ripple 3-interp.js ----
    # Ripple, part 3: the interpreter. Every piece that may have to wait (a call, sleep, input, fetch) is a generator, so a running program
    # is a task that gives the page back its turn often: loops never freeze the window, and Stop always works.
    class Slice:
        def constructor(lo, hi, st):
            this.lo = lo
            this.hi = hi
            this.st = st
    class Scope:
        def constructor(parent, kind):
            this.v = Object.create(None)
            this.parent = parent
            this.kind = kind
            this.glob = None
            this.nl = None
            this.fn = None
            this.exc = None
            this.fr = parent.fr if parent else None
            this.file = parent.file if parent else "main"
    IP = None
    steps = 0
    dbg = {"on": False, "bps": Set(), "mode": "run", "depth": 0, "paused": None, "last": None}
    def rootOf(sc):
        while sc.parent:
            sc = sc.parent
        return sc
    def lookup(sc, name):
        cfor let s = sc; s; s = s.parent:
            x = s.v[name]
            if x != undefined:
                return x
        b = BI[name]
        if b != undefined:
            return b
        raise err("NameError", "name '" + name + "' is not defined")
    def setName(sc, name, val):
        if sc.glob and sc.glob.has(name):
            rootOf(sc).v[name] = val
            return
        if sc.nl and sc.nl.has(name):
            cfor let s = sc.parent; s; s = s.parent:
                if s.v[name] != undefined:
                    s.v[name] = val
                    return
            raise err("SyntaxError", "no binding for nonlocal '" + name + "' found")
        sc.v[name] = None if val == undefined else val
    # ---------- calling ----------
    def bindArgs(f, sc, args, kw):
        ps = f.params
        v = sc.v
        ai = 0
        kwargs = None
        used = 0
        nm = f.name + "()"
        cfor let i = 0; i < ps.length; i += 1:
            const p = ps[i]
            if p.star == "**":
                kwargs = new Dict()
                continue
            if p.star == "*":
                v[p.name] = mkT(args.slice(ai))
                ai = args.length
                continue
            if not p.kwonly and ai < args.length:
                if kw and kw[p.name] != undefined:
                    raise err("TypeError", nm + " got multiple values for argument '" + p.name + "'")
                v[p.name] = args[(ai++)]
            elif kw and kw[p.name] != undefined:
                v[p.name] = kw[p.name]
                used += 1
            elif p.def != undefined:
                v[p.name] = f.defs[i]
            else:
                def keep_q(q, j):
                    return not q.star and q.def == undefined and not (not q.kwonly and j < args.length) and not (kw and kw[q.name] != undefined)
                def map_q_3(q):
                    return "'" + q.name + "'"
                const miss = ps.filter(keep_q).map(map_q_3)
                def any_q(q):
                    return q.kwonly and miss.includes("'" + q.name + "'")
                raise err("TypeError", nm + " missing " + miss.length + " required " + ("keyword-only" if ps.some(any_q) else "positional") + " argument" + ("" if miss.length == 1 else "s") + ": " + (miss.join(" and ") if miss.length < 3 else miss.slice(0, -1).join(", ") + ", and " + miss[miss.length - 1]))
        if ai < args.length:
            def keep_p(p):
                return not p.star and not p.kwonly
            max = ps.filter(keep_p).length
            raise err("TypeError", nm + " takes " + max + " positional argument" + ("" if max == 1 else "s") + " but " + args.length + " " + ("was" if args.length == 1 else "were") + " given")
        nkw = Object.keys(kw).length if kw else 0
        if nkw > used:
            if not kwargs:
                def find_k(k):
                    def any_p_3(p):
                        return p.name == k and not p.star
                    return not ps.some(any_p_3)
                bad = Object.keys(kw).find(find_k)
                raise err("TypeError", nm + " got an unexpected keyword argument '" + bad + "'")
            def each_k(k):
                def any_p_4(p):
                    return p.name == k and not p.star
                if not ps.some(any_p_4):
                    kwargs.set(k, kw[k])
            Object.keys(kw).forEach(each_k)
        if kwargs:
            def find_x(x):
                return x.star == "**"
            const p = ps.find(find_x)
            v[p.name] = kwargs
    def callFunc(f, args, kw):
        sc = Scope(f.closure, "fn")
        sc.fn = f
        sc.file = f.file
        bindArgs(f, sc, args, kw)
        st = cur.stack if cur else []
        if st.length > 600:
            raise err("RecursionError", "maximum recursion depth exceeded")
        fr = {"fn": f.name, "file": f.file, "line": f.body.line if f.lam else (f.body[0].line if f.body[0] else 0)}
        sc.fr = fr
        st.push(fr)
        try:
            if f.lam:
                return yield from ev(f.body, sc)
            r = yield from execBlock(f.body, sc)
            return r.v if r and r.c == 3 else None
        except Exception as e:
            if isinstance(e, Raise):
                (e.exc.tb or (e.exc.tb := [])).push({"fn": f.name, "file": f.file, "line": fr.line})
            raise e
        finally:
            st.pop()
    def callv(f, args, kw):
        if isinstance(f, PyFunc):
            return yield from callFunc(f, args, kw)
        if isinstance(f, BFn):
            let r = (yield from f.fn(args, kw or None)) if f.gen else f.fn(args, kw or None)
            if r and typeof(r.then) == "function":
                r = yield r
            return None if r == undefined else r
        if isinstance(f, Bound):
            return yield from callv(f.fn, [f.self].concat(args), kw)
        if isinstance(f, PyClass):
            return yield from instantiate(f, args, kw)
        if isinstance(f, PyInst):
            c = findAttr(f.cls, "__call__")
            if c:
                return yield from callv(c, [f].concat(args), kw)
        if isHost(f) and f.$call:
            let r = f.$call(args, kw or None)
            if r and typeof(r.then) == "function":
                r = yield r
            return None if r == undefined else r
        raise err("TypeError", "'" + typeName(f) + "' object is not callable")
    def instantiate(cls, args, kw):
        o = PyInst(cls)
        if isSub(cls, BASEEXC):
            o.d.args = mkT(args.slice())
        init = findAttr(cls, "__init__")
        if init:
            yield from callv(init, [o].concat(args), kw)
        return o
    # ---------- attributes ----------
    def bindAttr(c, o):
        if isinstance(c, PyFunc) or isinstance(c, BFn):
            return Bound(o, c)
        if isinstance(c, Prop):
            return yield from callv(c.fget, [o])
        if isinstance(c, SMethod):
            return c.fn
        if isinstance(c, CMethod):
            return Bound(o.cls, c.fn)
        return c
    def wrapM(tbl, name, self):
        m = tbl[name]
        def fn_a_2(a, k):
            return m(self, a, k)
        return BFn(name, fn_a_2, not not m.gen)
    def getAttr(o, name):
        if isinstance(o, PyInst):
            d = o.d[name]
            if d != undefined:
                return d
            const c = findAttr(o.cls, name)
            if c != undefined:
                return yield from bindAttr(c, o)
            ga = findAttr(o.cls, "__getattr__")
            if ga:
                return yield from callv(ga, [o, name])
            if name == "__class__":
                return o.cls
            if name == "__dict__":
                d2 = new Dict()
                def each_k_2(k):
                    return d2.set(k, o.d[k])
                Object.keys(o.d).forEach(each_k_2)
                return d2
            raise err("AttributeError", "'" + o.cls.name + "' object has no attribute '" + name + "'")
        if typeof(o) == "string":
            if STR[name]:
                return wrapM(STR, name, o)
        elif Array.isArray(o):
            t = TUPLE if o.__t else LIST
            if t[name]:
                return wrapM(t, name, o)
        elif isinstance(o, Dict):
            if DICT[name]:
                return wrapM(DICT, name, o)
        elif isinstance(o, PySet):
            if SETM[name]:
                return wrapM(SETM, name, o)
        elif typeof(o) == "number" or typeof(o) == "boolean":
            if NUMM[name]:
                return wrapM(NUMM, name, +o)
            if name == "real":
                return +o
            if name == "imag":
                return 0
        elif isinstance(o, PyClass):
            if name == "__name__":
                return o.name
            const c = findAttr(o, name)
            if c != undefined:
                if isinstance(c, CMethod):
                    return Bound(o, c.fn)
                if isinstance(c, SMethod):
                    return c.fn
                if isinstance(c, Prop):
                    return c
                return c
        elif isinstance(o, BType):
            if name == "__name__":
                return o.name
            if o.methods and o.methods[name]:
                const m = o.methods[name]
                def fn_a_3(a, k):
                    return m(a[0], a.slice(1), k)
                return BFn(name, fn_a_3, not not m.gen)
            if o.statics and o.statics[name]:
                return o.statics[name]
        elif isinstance(o, Module):
            const v = o.attrs[name]
            if v != undefined:
                return v
            raise err("AttributeError", "module '" + o.name + "' has no attribute '" + name + "'")
        elif isinstance(o, SuperP):
            const m = mroOf(o.inst.cls)
            i = m.indexOf(o.cls) + 1
            cfor ; i < m.length; i += 1:
                const c = m[i].attrs[name]
                if c != undefined:
                    return yield from bindAttr(c, o.inst)
            raise err("AttributeError", "'super' object has no attribute '" + name + "'")
        elif isinstance(o, PyFunc) or isinstance(o, BFn):
            if name == "__name__":
                return o.name
            if name == "__doc__":
                return o.doc or None
        elif isinstance(o, Bound):
            if name == "__name__":
                return o.fn.name
            if name == "__self__":
                return o.self
        elif isinstance(o, Range):
            if name == "start":
                return o.a
            if name == "stop":
                return o.b
            if name == "step":
                return o.s
        elif isinstance(o, Prop):
            if name == "setter":
                def fn_a_4(a):
                    return Prop(o.fget, a[0])
                return BFn("setter", fn_a_4)
            if name == "getter":
                def fn_a_5(a):
                    return Prop(a[0], o.fset)
                return BFn("getter", fn_a_5)
        elif isHost(o):
            const v = o.$get(name)
            if v != undefined:
                return v
        if o is null or o == undefined:
            raise err("AttributeError", "'NoneType' object has no attribute '" + name + "'")
        raise err("AttributeError", "'" + typeName(o) + "' object has no attribute '" + name + "'")
    def setAttr(o, name, v):
        if isinstance(o, PyInst):
            c = findAttr(o.cls, name)
            if isinstance(c, Prop):
                if not c.fset:
                    raise err("AttributeError", "can't set attribute '" + name + "'")
                yield from callv(c.fset, [o, v])
                return
            sa = findAttr(o.cls, "__setattr__")
            if sa and not isinstance(sa, BFn):
                yield from callv(sa, [o, name, v])
                return
            o.d[name] = v
            return
        if isinstance(o, PyClass):
            o.attrs[name] = v
            return
        if isHost(o):
            r = o.$set(name, v)
            if r and typeof(r.then) == "function":
                yield r
            return
        raise err("AttributeError", "can't set attribute '" + name + "' on '" + typeName(o) + "'")
    # ---------- items: a[i], a[i:j], a[k] = v ----------
    def getItem(o, i):
        if Array.isArray(o):
            if isinstance(i, Slice):
                def map_x_2(x):
                    return o[x]
                r = sliceIdx(o.length, i.lo, i.hi, i.st).map(map_x_2)
                return mkT(r) if o.__t else r
            return o[normIdx(i, o.length, "tuple" if o.__t else "list")]
        if typeof(o) == "string":
            if isinstance(i, Slice):
                def map_x_3(x):
                    return o[x]
                return sliceIdx(o.length, i.lo, i.hi, i.st).map(map_x_3).join("")
            return o[normIdx(i, o.length, "string")]
        if isinstance(o, Dict):
            const v = o.get(i)
            if v != undefined:
                return v
            if o.dflt:
                d = yield from callv(o.dflt, [])
                o.set(i, d)
                return d
            raise err("KeyError", yield from rep(i))
        if isinstance(o, Range):
            if isinstance(i, Slice):
                ix = sliceIdx(o.len, i.lo, i.hi, i.st)
                def map_k(k):
                    return o.a + k * o.s
                return ix.map(map_k)
            return o.a + normIdx(i, o.len, "range") * o.s
        if isinstance(o, PyInst):
            f = findAttr(o.cls, "__getitem__")
            if f:
                return yield from callv(f, [o, i])
        if isHost(o) and o.$item:
            const v = o.$item(i)
            if v != undefined:
                return v
            raise err("KeyError", yield from rep(i))
        raise err("TypeError", "'" + typeName(o) + "' object is not subscriptable")
    def setItem(o, i, v):
        if Array.isArray(o) and not o.__t:
            if isinstance(i, Slice):
                const idx = sliceIdx(o.length, i.lo, i.hi, i.st)
                items = (yield from toList(v)).slice()
                if i.st == None or i.st == 1:
                    js(r"""const { a, b } = sliceBounds(o.length, i.lo, i.hi, 1);""")
                    declare a, b
                    o.splice(a, Math.max(0, b - a), *items)
                else:
                    if items.length != idx.length:
                        raise err("ValueError", "attempt to assign sequence of size " + items.length + " to extended slice of size " + idx.length)
                    def each_x_6(x, k):
                        o[x] = items[k]
                    idx.forEach(each_x_6)
                return
            o[normIdx(i, o.length, "list assignment")] = v
            return
        if isinstance(o, Dict):
            o.set(i, v)
            return
        if isinstance(o, PyInst):
            f = findAttr(o.cls, "__setitem__")
            if f:
                yield from callv(f, [o, i, v])
                return
        if isHost(o) and o.$setItem:
            r = o.$setItem(i, v)
            if r and typeof(r.then) == "function":
                yield r
            return
        raise err("TypeError", "'" + typeName(o) + "' object does not support item assignment")
    def delItem(o, i):
        if Array.isArray(o) and not o.__t:
            if isinstance(i, Slice):
                def compare_a(a, b):
                    return b - a
                def each_x_7(x):
                    return o.splice(x, 1)
                sliceIdx(o.length, i.lo, i.hi, i.st).sort(compare_a).forEach(each_x_7)
                return
            o.splice(normIdx(i, o.length, "list assignment"), 1)
            return
        if isinstance(o, Dict):
            if not o.del(i):
                raise err("KeyError", yield from rep(i))
            return
        if isinstance(o, PyInst):
            f = findAttr(o.cls, "__delitem__")
            if f:
                yield from callv(f, [o, i])
                return
        raise err("TypeError", "'" + typeName(o) + "' object doesn't support item deletion")
    # ---------- operators ----------
    DUN = {"+": ["__add__", "__radd__"], "-": ["__sub__", "__rsub__"], "*": ["__mul__", "__rmul__"], "/": ["__truediv__", "__rtruediv__"], "//": ["__floordiv__", "__rfloordiv__"], "%": ["__mod__", "__rmod__"], "**": ["__pow__", "__rpow__"], "@": ["__matmul__", "__rmatmul__"], "&": ["__and__", "__rand__"], "|": ["__or__", "__ror__"], "^": ["__xor__", "__rxor__"], "<<": ["__lshift__", "__rlshift__"], ">>": ["__rshift__", "__rrshift__"]}
    ORD = {"<": ["__lt__", "__gt__"], ">": ["__gt__", "__lt__"], "<=": ["__le__", "__ge__"], ">=": ["__ge__", "__le__"]}
    def bitop(op, a, b):
        if Math.abs(a) < 2147483648 and Math.abs(b) < 2147483648:
            return a & b if op == "&" else (a | b if op == "|" else (a ^ b if op == "^" else (a * Math.pow(2, b) if op == "<<" else Math.floor(a / Math.pow(2, b)))))
        x = BigInt(Math.trunc(a))
        y = BigInt(Math.trunc(b))
        return Number(x & y if op == "&" else (x | y if op == "|" else (x ^ y if op == "^" else (x << y if op == "<<" else x >> y))))
    def numop(op, a, b):
        switch op:
            case "+":
                return a + b
            case "-":
                return a - b
            case "*":
                return a * b
            case "/":
                if b == 0:
                    raise err("ZeroDivisionError", "division by zero")
                return a / b
            case "//":
                return fdiv(a, b)
            case "%":
                return pmod(a, b)
            case "**":
                if a == 0 and b < 0:
                    raise err("ZeroDivisionError", "0.0 cannot be raised to a negative power")
                return Math.pow(a, b)
            case "&", "|", "^", "<<", ">>":
                return bitop(op, a, b)
        return undefined
    def binop(op, a, b):
        ta = typeof(a)
        tb = typeof(b)
        if (ta == "number" or ta == "boolean") and (tb == "number" or tb == "boolean"):
            const r = numop(op, +a, +b)
            if r != undefined:
                return r
        if ta == "string":
            if op == "+" and tb == "string":
                return a + b
            if op == "*" and tb == "number":
                return a.repeat(b) if b > 0 else ""
            if op == "%":
                return yield from pctFormat(a, b)
        elif tb == "string" and op == "*" and ta == "number":
            return b.repeat(a) if a > 0 else ""
        if Array.isArray(a):
            if op == "+" and Array.isArray(b):
                const r = a.concat(b)
                return mkT(r) if a.__t and b.__t else r
            if op == "*" and tb == "number":
                let r = []
                cfor let i = 0; i < b; i += 1:
                    r = r.concat(a)
                return mkT(r) if a.__t else r
        elif Array.isArray(b) and op == "*" and ta == "number":
            let r = []
            cfor let i = 0; i < a; i += 1:
                r = r.concat(b)
            return mkT(r) if b.__t else r
        if isinstance(a, PySet) and isinstance(b, PySet):
            if op == "|":
                return new PySet(a.vals().concat(b.vals()))
            if op == "&":
                def keep_x_5(x):
                    return b.has(x)
                return new PySet(a.vals().filter(keep_x_5))
            if op == "-":
                def keep_x_6(x):
                    return not b.has(x)
                return new PySet(a.vals().filter(keep_x_6))
            if op == "^":
                def keep_x_7(x):
                    return not b.has(x)
                def keep_x_8(x):
                    return not a.has(x)
                return new PySet(a.vals().filter(keep_x_7).concat(b.vals().filter(keep_x_8)))
        if isinstance(a, Dict) and isinstance(b, Dict) and op == "|":
            const r = new Dict()
            def each_e_3(e):
                return r.set(e[0], e[1])
            a.items().concat(b.items()).forEach(each_e_3)
            return r
        d = DUN[op]
        if isinstance(a, PyInst):
            const f = findAttr(a.cls, d[0])
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return r
        if isinstance(b, PyInst):
            const f = findAttr(b.cls, d[1])
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return r
        if isHost(a) and a.$binop:
            const r = a.$binop(op, b)
            if r != undefined:
                return r
        raise err("TypeError", "can only concatenate str (not \"" + typeName(b) + "\") to str" if op == "+" and ta == "string" else "unsupported operand type(s) for " + op + ": '" + typeName(a) + "' and '" + typeName(b) + "'")
    NotImpl = {"notimpl": 1}
    def eqv(a, b):
        if a == b:
            return True
        ta = typeof(a)
        tb = typeof(b)
        if ta == "number" or ta == "boolean":
            if tb == "number" or tb == "boolean":
                return +a == +b
        elif a is null or a == undefined or ta == "string":
            if not isinstance(b, PyInst):
                return a == None and b == None
        elif Array.isArray(a):
            if not Array.isArray(b) or a.length != b.length or (not not a.__t) != (not not b.__t):
                return False
            cfor let i = 0; i < a.length; i += 1:
                if not (yield from eqv(a[i], b[i])):
                    return False
            return True
        elif isinstance(a, Dict):
            if not isinstance(b, Dict) or a.size != b.size:
                return False
            for k, v in a.m.values():
                o = b.get(k)
                if o == undefined or not (yield from eqv(v, o)):
                    return False
            return True
        elif isinstance(a, PySet):
            if not isinstance(b, PySet) or a.size != b.size:
                return False
            def all_x_3(x):
                return b.has(x)
            return a.vals().every(all_x_3)
        elif isinstance(a, Range):
            return isinstance(b, Range) and a.len == b.len and (a.len == 0 or a.a == b.a and a.s == b.s)
        if isinstance(a, PyInst):
            const f = findAttr(a.cls, "__eq__")
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return truthy(r)
        if isinstance(b, PyInst):
            const f = findAttr(b.cls, "__eq__")
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return truthy(r)
        return False
    def order(op, a, b):
        ta = typeof(a)
        tb = typeof(b)
        if (ta == "number" or ta == "boolean") and (tb == "number" or tb == "boolean"):
            a = +a
            b = +b
            return a < b if op == "<" else (a > b if op == ">" else (a <= b if op == "<=" else a >= b))
        if ta == "string" and tb == "string":
            return a < b if op == "<" else (a > b if op == ">" else (a <= b if op == "<=" else a >= b))
        if Array.isArray(a) and Array.isArray(b):
            n = Math.min(a.length, b.length)
            cfor let i = 0; i < n; i += 1:
                if not (yield from eqv(a[i], b[i])):
                    return yield from order(op, a[i], b[i])
            return a.length < b.length if op == "<" else (a.length > b.length if op == ">" else (a.length <= b.length if op == "<=" else a.length >= b.length))
        if isinstance(a, PySet) and isinstance(b, PySet):
            def all_x_4(x):
                return b.has(x)
            def all_x_5(x):
                return a.has(x)
            sub = a.vals().every(all_x_4)
            sup = b.vals().every(all_x_5)
            return sub if op == "<=" else (sup if op == ">=" else (sub and a.size < b.size if op == "<" else sup and a.size > b.size))
        d = ORD[op]
        if isinstance(a, PyInst):
            const f = findAttr(a.cls, d[0])
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return truthy(r)
        if isinstance(b, PyInst):
            const f = findAttr(b.cls, d[1])
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return truthy(r)
        raise err("TypeError", "'" + op + "' not supported between instances of '" + typeName(a) + "' and '" + typeName(b) + "'")
    def contains(c, x):
        if typeof(c) == "string":
            if typeof(x) != "string":
                raise err("TypeError", "'in <string>' requires string as left operand, not " + typeName(x))
            return c.includes(x)
        if Array.isArray(c):
            cfor let i = 0; i < c.length; i += 1:
                if yield from eqv(c[i], x):
                    return True
            return False
        if isinstance(c, Dict) or isinstance(c, PySet):
            return c.has(x)
        if isinstance(c, Range):
            n = +x
            return typeof(x) == "number" and Number.isInteger(n) and (n >= c.a and n < c.b if c.s > 0 else n <= c.a and n > c.b) and (n - c.a) % c.s == 0
        if isinstance(c, PyInst):
            f = findAttr(c.cls, "__contains__")
            if f:
                return truthy(yield from callv(f, [c, x]))
        if isHost(c) and c.$has:
            return not not c.$has(x)
        l = yield from toList(c)
        for y in l:
            if yield from eqv(y, x):
                return True
        return False
    def unop(op, v):
        if typeof(v) == "number" or typeof(v) == "boolean":
            return -v if op == "-" else (+v if op == "+" else -v - 1)
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__neg__" if op == "-" else ("__pos__" if op == "+" else "__invert__"))
            if f:
                return yield from callv(f, [v])
        raise err("TypeError", "bad operand type for unary " + op + ": '" + typeName(v) + "'")
    # ---------- assignment targets ----------
    def assign(t, v, sc):
        switch t.k:
            case "name":
                setName(sc, t.v, v)
                return
            case "attr":
                yield from setAttr(yield from ev(t.o, sc), t.name, v)
                return
            case "index":
                block:
                    o = yield from ev(t.o, sc)
                    yield from setItem(o, yield from idx(t.i, sc), v)
                    return
            case "tuple":
                block:
                    def find_index_e(e):
                        return e.k == "star"
                    vals = yield from toList(v)
                    si = t.els.findIndex(find_index_e)
                    n = t.els.length
                    if si < 0:
                        if vals.length != n:
                            raise err("ValueError", "not enough values to unpack (expected " + n + ", got " + vals.length + ")" if vals.length < n else "too many values to unpack (expected " + n + ")")
                        cfor let i = 0; i < n; i += 1:
                            yield from assign(t.els[i], vals[i], sc)
                        return
                    if vals.length < n - 1:
                        raise err("ValueError", "not enough values to unpack (expected at least " + (n - 1) + ", got " + vals.length + ")")
                    after = n - si - 1
                    cfor let i = 0; i < si; i += 1:
                        yield from assign(t.els[i], vals[i], sc)
                    yield from assign(t.els[si].v, vals.slice(si, vals.length - after), sc)
                    cfor let i = 0; i < after; i += 1:
                        yield from assign(t.els[si + 1 + i], vals[vals.length - after + i], sc)
                    return
        raise err("SyntaxError", "cannot assign here")
    def idx(i, sc):
        if i.k == "slice":
            return Slice((yield from ev(i.lo, sc)) if i.lo else undefined, (yield from ev(i.hi, sc)) if i.hi else undefined, (yield from ev(i.st, sc)) if i.st else undefined)
        def any_e(e):
            return e.k == "slice"
        if i.k == "tuple" and i.els.some(any_e):
            o = []
            for e in i.els:
                o.push(yield from idx(e, sc))
            return mkT(o)
        return yield from ev(i, sc)
    # ---------- expressions ----------
    def fstring(parts, sc):
        out = ""
        for p in parts:
            if p.s != None:
                out += p.s
            else:
                v = yield from ev(p.e, sc)
                spec = (yield from fstring(p.spec, sc)) if p.spec else ""
                out += yield from fmtValue(v, p.conv, spec)
        return out
    def evArgs(n, sc):
        args = []
        for a in n.args:
            if a.k == "star":
                l = yield from toList(yield from ev(a.v, sc))
                for x in l:
                    args.push(x)
            else:
                args.push(yield from ev(a, sc))
        kw = None
        if n.kw.length:
            kw = Object.create(None)
            for k in n.kw:
                if k.dstar:
                    d = yield from ev(k.v, sc)
                    if not isinstance(d, Dict):
                        raise err("TypeError", "argument after ** must be a mapping")
                    def each_e_4(e):
                        kw[e[0]] = e[1]
                    d.items().forEach(each_e_4)
                else:
                    kw[k.name] = yield from ev(k.v, sc)
        return {"args": args, "kw": kw}
    def comp(n, sc):
        cs = Scope(sc, "comp")
        out = new Dict() if n.kind == "dict" else (new PySet() if n.kind == "set" else [])
        def loop(i):
            if i == n.fors.length:
                if n.kind == "dict":
                    out.set(yield from ev(n.el, cs), yield from ev(n.el2, cs))
                elif n.kind == "set":
                    out.add(yield from ev(n.el, cs))
                else:
                    out.push(yield from ev(n.el, cs))
                return
            f = n.fors[i]
            it = yield from ev(f.it, sc if i == 0 else cs)
            arr = None if isinstance(it, Range) else (yield from toList(it))
            len = arr.length if arr else it.len
            cfor let j = 0; j < (arr.length if arr else len); j += 1:
                yield from assign(f.target, arr[j] if arr else it.a + j * it.s, cs)
                ok = True
                for c in f.conds:
                    if not truthy(yield from ev(c, cs)):
                        ok = False
                        break
                if ok:
                    yield from loop(i + 1)
        yield from loop(0)
        return out
    def ev(n, sc):
        switch n.k:
            case "num", "str", "const":
                return n.v
            case "name":
                block:
                    cfor let s = sc; s; s = s.parent:
                        const x = s.v[n.v]
                        if x != undefined:
                            return x
                    return lookup(sc, n.v)
            case "paren":
                return yield from ev(n.v, sc)
            case "fstr":
                return yield from fstring(n.parts, sc)
            case "bin":
                block:
                    const a = yield from ev(n.l, sc)
                    const b = yield from ev(n.r, sc)
                    if typeof(a) == "number" and typeof(b) == "number":
                        const r = numop(n.op, a, b)
                        if r != undefined:
                            return r
                    sc.fr.line = n.line
                    return yield from binop(n.op, a, b)
            case "un":
                return yield from unop(n.op, yield from ev(n.v, sc))
            case "not":
                return not truthy(yield from ev(n.v, sc))
            case "and":
                block:
                    const a = yield from ev(n.l, sc)
                    return (yield from ev(n.r, sc)) if truthy(a) else a
            case "or":
                block:
                    const a = yield from ev(n.l, sc)
                    return a if truthy(a) else (yield from ev(n.r, sc))
            case "ifx":
                return (yield from ev(n.a, sc)) if truthy(yield from ev(n.c, sc)) else (yield from ev(n.b, sc))
            case "cmp":
                block:
                    let a = yield from ev(n.first, sc)
                    cfor let i = 0; i < n.ops.length; i += 1:
                        op = n.ops[i]
                        const b = yield from ev(n.rest[i], sc)
                        let r
                        if typeof(a) == "number" and typeof(b) == "number" and op.length <= 2 and op != "in" and op != "is":
                            r = a < b if op == "<" else (a > b if op == ">" else (a == b if op == "==" else (a != b if op == "!=" else (a <= b if op == "<=" else a >= b))))
                        else:
                            sc.fr.line = n.line
                            r = (yield from eqv(a, b)) if op == "==" else (not (yield from eqv(a, b)) if op == "!=" else ((yield from contains(b, a)) if op == "in" else (not (yield from contains(b, a)) if op == "not in" else (a == b or a == None and b == None if op == "is" else (not (a == b or a == None and b == None) if op == "is not" else (yield from order(op, a, b)))))))
                        if not r:
                            return False
                        a = b
                    return True
            case "attr":
                block:
                    const o = yield from ev(n.o, sc)
                    sc.fr.line = n.line
                    return yield from getAttr(o, n.name)
            case "index":
                block:
                    const o = yield from ev(n.o, sc)
                    const i = yield from idx(n.i, sc)
                    sc.fr.line = n.line
                    return yield from getItem(o, i)
            case "call":
                block:
                    const fn = n.f
                    if fn.k == "name" and fn.v == "super" and n.args.length == 0:
                        let s = sc
                        while s and not (s.fn and s.fn.cls):
                            s = s.parent
                        if not s:
                            raise err("RuntimeError", "super(): no class here")
                        self = s.v[s.fn.params[0].name]
                        return SuperP(self, s.fn.cls)
                    js(r"""const f = yield* ev(fn, sc), { args, kw } = yield* evArgs(n, sc);""")
                    declare f, args, kw
                    sc.fr.line = n.line
                    return yield from callv(f, args, kw)
            case "list":
                block:
                    const o = []
                    for e in n.els:
                        if e.k == "star":
                            for x in yield from toList(yield from ev(e.v, sc)):
                                o.push(x)
                        else:
                            o.push(yield from ev(e, sc))
                    return o
            case "tuple":
                block:
                    const o = []
                    for e in n.els:
                        if e.k == "star":
                            for x in yield from toList(yield from ev(e.v, sc)):
                                o.push(x)
                        else:
                            o.push(yield from ev(e, sc))
                    return mkT(o)
            case "set":
                block:
                    const s = new PySet()
                    for e in n.els:
                        if e.k == "star":
                            for x in yield from toList(yield from ev(e.v, sc)):
                                s.add(x)
                        else:
                            s.add(yield from ev(e, sc))
                    return s
            case "dict":
                block:
                    d = new Dict()
                    for it in n.items:
                        if it.dstar:
                            const o = yield from ev(it.v, sc)
                            if not isinstance(o, Dict):
                                raise err("TypeError", "'" + typeName(o) + "' object is not a mapping")
                            def each_e_5(e):
                                return d.set(e[0], e[1])
                            o.items().forEach(each_e_5)
                        else:
                            k = yield from ev(it.k, sc)
                            d.set(k, yield from ev(it.v, sc))
                    return d
            case "comp":
                return yield from comp(n, sc)
            case "lambda":
                block:
                    const f = PyFunc("<lambda>", n.params, n, sc, sc.file, True)
                    f.body = n.body
                    f.defs = []
                    cfor let i = 0; i < n.params.length; i += 1:
                        if n.params[i].def:
                            f.defs[i] = yield from ev(n.params[i].def, sc)
                    return f
            case "walrus":
                block:
                    const v = yield from ev(n.v, sc)
                    let s = sc
                    while s.kind == "comp":
                        s = s.parent
                    setName(s, n.name, v)
                    return v
            case "await":
                block:
                    let v = yield from ev(n.v, sc)
                    if v and typeof(v.then) == "function":
                        v = yield v
                    return v
            case "slice":
                return Slice((yield from ev(n.lo, sc)) if n.lo else undefined, (yield from ev(n.hi, sc)) if n.hi else undefined, (yield from ev(n.st, sc)) if n.st else undefined)
            case "star":
                raise err("SyntaxError", "can't use a starred expression here")
        raise err("RuntimeError", "cannot run this kind of expression: " + n.k)
    # ---------- statements ----------
    def fn_2():
        return None
    NONE_FN = BFn("__init__", fn_2)
    def execBlock(body, sc):
        cfor let i = 0; i < body.length; i += 1:
            r = yield from exec(body[i], sc)
            if r:
                return r
        return undefined
    def dbgCheck(n, sc):
        key = sc.file + ":" + n.line
        depth = cur.stack.length if cur else 0
        stop = False
        if dbg.mode == "into":
            stop = True
        elif dbg.mode == "over" and depth <= dbg.depth:
            stop = True
        elif dbg.mode == "out" and depth < dbg.depth:
            stop = True
        if not stop and dbg.bps.has(key):
            stop = True
        if not stop:
            return None
        dbg.mode = "run"
        def fn_res(res):
            def map_f(f):
                return {"fn": f.fn, "file": f.file, "line": f.line}
            def resume_2(mode):
                dbg.paused = None
                dbg.mode = mode or "run"
                dbg.depth = depth
                res()
            dbg.paused = {"file": sc.file, "line": n.line, "scope": sc, "depth": depth, "stack": cur.stack.map(map_f) if cur else [], "resume": resume_2}
            if IP and IP.opts.onPause:
                IP.opts.onPause(dbg.paused)
        return Promise(fn_res)
    def exec(n, sc):
        sc.fr.line = n.line
        if (++steps) > 4000:
            steps = 0
            yield TICK
        if dbg.on:
            p = dbgCheck(n, sc)
            if p:
                yield p
        switch n.k:
            case "expr":
                yield from ev(n.v, sc)
                return undefined
            case "assign":
                block:
                    const v = yield from ev(n.v, sc)
                    for t in n.targets:
                        yield from assign(t, v, sc)
                    return undefined
            case "aug":
                block:
                    const t = n.target
                    let o
                    let i
                    let cur0
                    if t.k == "name":
                        cur0 = yield from ev(t, sc)
                    elif t.k == "attr":
                        o = yield from ev(t.o, sc)
                        cur0 = yield from getAttr(o, t.name)
                    else:
                        o = yield from ev(t.o, sc)
                        i = yield from idx(t.i, sc)
                        cur0 = yield from getItem(o, i)
                    const r = yield from ev(n.v, sc)
                    let nv
                    if typeof(cur0) == "number" and typeof(r) == "number":
                        nv = numop(n.op, cur0, r)
                        if nv == undefined:
                            nv = yield from binop(n.op, cur0, r)
                    elif Array.isArray(cur0) and not cur0.__t and n.op == "+":
                        for x in yield from toList(r):
                            cur0.push(x)
                        nv = cur0
                    else:
                        if isinstance(cur0, PyInst):
                            const f = findAttr(cur0.cls, "__i" + DUN[n.op][0].slice(2))
                            if f:
                                nv = yield from callv(f, [cur0, r])
                        if nv == undefined:
                            nv = yield from binop(n.op, cur0, r)
                    if t.k == "name":
                        setName(sc, t.v, nv)
                    elif t.k == "attr":
                        yield from setAttr(o, t.name, nv)
                    else:
                        yield from setItem(o, i, nv)
                    return undefined
            case "if":
                block:
                    cfor let i = 0; i < n.tests.length; i += 1:
                        if truthy(yield from ev(n.tests[i], sc)):
                            return yield from execBlock(n.blocks[i], sc)
                    if n.els:
                        return yield from execBlock(n.els, sc)
                    return undefined
            case "while":
                block:
                    while truthy(yield from ev(n.c, sc)):
                        const r = yield from execBlock(n.body, sc)
                        if r:
                            if r == BRK:
                                return undefined
                            if r != CNT:
                                return r
                        if (++steps) > 4000:
                            steps = 0
                            yield TICK
                    if n.els:
                        return yield from execBlock(n.els, sc)
                    return undefined
            case "for":
                block:
                    const it = yield from ev(n.it, sc)
                    if isinstance(it, Range):
                        len = it.len
                        cfor let j = 0; j < len; j += 1:
                            yield from assign(n.target, it.a + j * it.s, sc)
                            const r = yield from execBlock(n.body, sc)
                            if r:
                                if r == BRK:
                                    return undefined
                                if r != CNT:
                                    return r
                    else:
                        arr = yield from toList(it)
                        cfor let j = 0; j < arr.length; j += 1:
                            yield from assign(n.target, arr[j], sc)
                            const r = yield from execBlock(n.body, sc)
                            if r:
                                if r == BRK:
                                    return undefined
                                if r != CNT:
                                    return r
                    if n.els:
                        return yield from execBlock(n.els, sc)
                    return undefined
            case "break":
                return BRK
            case "continue":
                return CNT
            case "pass":
                return undefined
            case "return":
                return {"c": 3, "v": (yield from ev(n.v, sc)) if n.v else None}
            case "def":
                block:
                    const f = PyFunc(n.name, n.params, n.body, sc.parent if sc.kind == "class" else sc, sc.file, False)
                    f.defs = []
                    cfor let i = 0; i < n.params.length; i += 1:
                        if n.params[i].def:
                            f.defs[i] = yield from ev(n.params[i].def, sc)
                    b0 = n.body[0]
                    if b0 and b0.k == "expr" and b0.v.k == "str":
                        f.doc = b0.v.v
                    let v = f
                    if n.decos:
                        cfor let i = n.decos.length - 1; i >= 0; i -= 1:
                            v = yield from callv(yield from ev(n.decos[i], sc), [v])
                    setName(sc, n.name, v)
                    return undefined
            case "class":
                block:
                    bases = []
                    for b in n.bases:
                        const c = yield from ev(b, sc)
                        if not isinstance(c, PyClass):
                            raise err("TypeError", "a class can only inherit from another class")
                        bases.push(c)
                    cs = Scope(sc, "class")
                    const r = yield from execBlock(n.body, cs)
                    if r and r.c == 3:
                        return r
                    cls = PyClass(n.name, bases if bases.length else [OBJECT], cs.v)
                    def each_k_3(k):
                        a = cs.v[k]
                        if isinstance(a, SMethod) or isinstance(a, CMethod):
                            a = a.fn
                        if isinstance(a, Prop):
                            if isinstance(a.fget, PyFunc):
                                a.fget.cls = cls
                            if isinstance(a.fset, PyFunc):
                                a.fset.cls = cls
                        if isinstance(a, PyFunc):
                            a.cls = cls
                    Object.keys(cs.v).forEach(each_k_3)
                    let v = cls
                    if n.decos:
                        cfor let i = n.decos.length - 1; i >= 0; i -= 1:
                            v = yield from callv(yield from ev(n.decos[i], sc), [v])
                    setName(sc, n.name, v)
                    return undefined
            case "try":
                block:
                    let result
                    try:
                        raised = None
                        try:
                            result = yield from execBlock(n.body, sc)
                        except Exception as e:
                            const ex = toRaise(e)
                            if not ex:
                                raise e
                            handled = False
                            for h in n.handlers:
                                ok = not h.type
                                if not ok:
                                    const t = yield from ev(h.type, sc)
                                    ts = t if Array.isArray(t) else [t]
                                    def any_c(c):
                                        return isinstance(c, PyClass) and isSub(ex.exc.cls, c)
                                    ok = ts.some(any_c)
                                if ok:
                                    if h.name:
                                        setName(sc, h.name, ex.exc)
                                    saved = sc.exc
                                    sc.exc = ex
                                    ex.exc.tb = None
                                    try:
                                        result = yield from execBlock(h.body, sc)
                                    finally:
                                        sc.exc = saved
                                    handled = True
                                    break
                            if not handled:
                                raise ex
                            raised = True
                        if not raised and n.els and not result:
                            result = yield from execBlock(n.els, sc)
                    finally:
                        if n.fin:
                            r2 = yield from execBlock(n.fin, sc)
                            if r2:
                                return r2
                    return result
            case "raise":
                block:
                    if not n.e:
                        if not sc.exc:
                            raise err("RuntimeError", "No active exception to re-raise")
                        raise sc.exc
                    let v = yield from ev(n.e, sc)
                    if isinstance(v, PyClass):
                        v = yield from instantiate(v, [])
                    if not isinstance(v, PyInst) or not isSub(v.cls, BASEEXC):
                        raise err("TypeError", "exceptions must derive from BaseException")
                    raise Raise(v)
            case "assert":
                block:
                    if not truthy(yield from ev(n.c, sc)):
                        const m = (yield from ev(n.m, sc)) if n.m else undefined
                        raise Raise(makeExc("AssertionError", m))
                    return undefined
            case "global":
                block:
                    sc.glob = sc.glob or Set()
                    def each_x_8(x):
                        return sc.glob.add(x)
                    n.names.forEach(each_x_8)
                    return undefined
            case "nonlocal":
                block:
                    sc.nl = sc.nl or Set()
                    def each_x_9(x):
                        return sc.nl.add(x)
                    n.names.forEach(each_x_9)
                    return undefined
            case "del":
                block:
                    for t in n.targets:
                        if t.k == "name":
                            if sc.v[t.v] == undefined:
                                raise err("NameError", "name '" + t.v + "' is not defined")
                            del sc.v[t.v]
                        elif t.k == "index":
                            yield from delItem(yield from ev(t.o, sc), yield from idx(t.i, sc))
                        elif t.k == "attr":
                            const o = yield from ev(t.o, sc)
                            if isinstance(o, PyInst):
                                del o.d[t.name]
                    return undefined
            case "import":
                block:
                    for it in n.items:
                        first = it.name.split(".")[0]
                        const m = yield from IP.importMod(it.name if it.as else first)
                        setName(sc, it.as or first, m)
                    return undefined
            case "from":
                block:
                    const m = yield from IP.importMod(n.mod)
                    for it in n.names:
                        if it.name == "*":
                            def each_k_4(k):
                                if not k.startsWith("_"):
                                    setName(sc, k, m.attrs[k])
                            Object.keys(m.attrs).forEach(each_k_4)
                            continue
                        const v = m.attrs[it.name]
                        if v == undefined:
                            raise err("ImportError", "cannot import name '" + it.name + "' from '" + n.mod + "'")
                        setName(sc, it.as or it.name, v)
                    return undefined
            case "with":
                block:
                    entered = []
                    try:
                        for it in n.items:
                            const c = yield from ev(it.e, sc)
                            let v = c
                            if isinstance(c, PyInst):
                                en = findAttr(c.cls, "__enter__")
                                if en:
                                    v = yield from callv(en, [c])
                            entered.push(c)
                            if it.as:
                                yield from assign(it.as, v, sc)
                        return yield from execBlock(n.body, sc)
                    finally:
                        cfor let i = entered.length - 1; i >= 0; i -= 1:
                            const c = entered[i]
                            if isinstance(c, PyInst):
                                const ex = findAttr(c.cls, "__exit__")
                                if ex:
                                    yield from callv(ex, [c, None, None, None])
        raise err("RuntimeError", "cannot run this kind of statement: " + n.k)
    def toRaise(e):
        if isinstance(e, Raise):
            return e
        if isinstance(e, RangeError):
            return err("RecursionError", "maximum recursion depth exceeded")
        if e and e.rpSyntax:
            return err("SyntaxError", e.message)
        if e and e.rpAbort:
            return None
        if isinstance(e, Error):
            return err("RuntimeError", "internal error: " + e.message)
        return None
    # ---- ripple 4-lib.js ----
    # Ripple, part 4: the built-in functions, the little standard library (math, random, time, json, re, string, datetime, collections), and the Interp object the app talks to.
    BI = Object.create(None)
    def fn(name, f, gen):
        return BFn(name, f, gen)
    def def_(name, f, gen):
        BI[name] = fn(name, f, gen)
    def mkType(name, call, chk, methods, gen, statics):
        t = BType(name, call, chk, gen)
        t.methods = methods
        t.statics = statics
        BI[name] = t
        return t
    def host(spec):
        def fn_3():
            return undefined
        def fn_n(n):
            raise err("AttributeError", "can't set '" + n + "'")
        def _type():
            return spec.type or "object"
        h = {"__host": True, "spec": spec, "$get": spec.get or (fn_3), "$set": spec.set or (fn_n), "$type": _type, "$repr": spec.repr or None}
        def each_k_5(k):
            if spec[k]:
                h["$" + k] = spec[k]
        ["item", "setItem", "call", "iter", "has", "len", "binop"].forEach(each_k_5)
        return h
    hashId = WeakMap()
    idN = 1000
    def toInt(v, base):
        if typeof(v) == "number":
            if not isFinite(v):
                raise err("ValueError" if isNaN(v) else "OverflowError", "cannot convert float NaN to integer" if isNaN(v) else "cannot convert float infinity to integer")
            return Math.trunc(v)
        if typeof(v) == "boolean":
            return +v
        if typeof(v) == "string":
            s = v.trim().replace(regex(r"_", "g"), "")
            b = base or 10
            ok = regex(r"^[+-]?\d+$", "").test(s) if b == 10 else (regex(r"^[+-]?(0[xX])?[0-9a-fA-F]+$", "").test(s) if b == 16 else (regex(r"^[+-]?(0[bB])?[01]+$", "").test(s) if b == 2 else (regex(r"^[+-]?(0[oO])?[0-7]+$", "").test(s) if b == 8 else regex(r"^[+-]?[0-9a-zA-Z]+$", "").test(s))))
            n = parseInt(s.replace(regex(r"^([+-]?)0[xXbBoO]", ""), "$1"), b) if ok else NaN
            if isNaN(n):
                raise err("ValueError", "invalid literal for int() with base " + b + ": " + strRepr(v))
            return n
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__int__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", "int() argument must be a string, a bytes-like object or a real number, not '" + typeName(v) + "'")
    def toFloat(v):
        if typeof(v) == "number":
            return v
        if typeof(v) == "boolean":
            return +v
        if typeof(v) == "string":
            s = v.trim().replace(regex(r"_", "g"), "").toLowerCase()
            if regex(r"^[+-]?(inf|infinity)$", "").test(s):
                return -Infinity if s[0] == "-" else Infinity
            if s == "nan":
                return NaN
            if not regex(r"^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$", "").test(s):
                raise err("ValueError", "could not convert string to float: " + strRepr(v))
            return parseFloat(s)
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__float__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", "float() argument must be a string or a number, not '" + typeName(v) + "'")
    def mk_type_fn_a(a, k):
        return toInt(a[0], a[1] if a[1] != undefined else kwGet(k, "base")) if a.length else 0
    def mk_type_fn_v(v):
        return typeof(v) == "number" and Number.isInteger(v)
    T_INT = mkType("int", mk_type_fn_a, mk_type_fn_v, NUMM)
    def mk_type_fn_a_2(a):
        return toFloat(a[0]) if a.length else 0
    def mk_type_fn_v_2(v):
        return typeof(v) == "number" and not Number.isInteger(v)
    T_FLOAT = mkType("float", mk_type_fn_a_2, mk_type_fn_v_2, NUMM)
    def mk_type_fn_a_3(a):
        return truthy(a[0]) if a.length else False
    def mk_type_fn_v_3(v):
        return typeof(v) == "boolean"
    T_BOOL = mkType("bool", mk_type_fn_a_3, mk_type_fn_v_3, None)
    def mk_type_fn_a_4(a):
        return (yield from str(a[0])) if a.length else ""
    def mk_type_fn_v_4(v):
        return typeof(v) == "string"
    T_STR = mkType("str", mk_type_fn_a_4, mk_type_fn_v_4, STR, True)
    def mk_type_fn_a_5(a):
        return (yield from toList(a[0])).slice() if a.length else []
    def mk_type_fn_v_5(v):
        return Array.isArray(v) and not v.__t
    T_LIST = mkType("list", mk_type_fn_a_5, mk_type_fn_v_5, LIST, True)
    def mk_type_fn_a_6(a):
        return mkT((yield from toList(a[0])).slice() if a.length else [])
    def mk_type_fn_v_6(v):
        return isTuple(v)
    T_TUPLE = mkType("tuple", mk_type_fn_a_6, mk_type_fn_v_6, TUPLE, True)
    def mk_type_fn_a_7(a, k):
        d = new Dict()
        if a.length:
            if isinstance(a[0], Dict):
                def each_e_6(e):
                    return d.set(e[0], e[1])
                a[0].items().forEach(each_e_6)
            else:
                for e in yield from toList(a[0]):
                    p = yield from toList(e)
                    if p.length != 2:
                        raise err("ValueError", "dictionary update sequence element has the wrong length")
                    d.set(p[0], p[1])
        if k:
            def each_x_10(x):
                return d.set(x, k[x])
            Object.keys(k).forEach(each_x_10)
        return d
    def mk_type_fn_v_7(v):
        return isinstance(v, Dict)
    def fn_fn_a(a):
        d = new Dict()
        def each_x_11(x):
            return d.set(x, a[1] if a.length > 1 else None)
        run0(toList(a[0])).forEach(each_x_11)
        return d
    T_DICT = mkType("dict", mk_type_fn_a_7, mk_type_fn_v_7, DICT, True, {"fromkeys": fn("fromkeys", fn_fn_a)})
    def mk_type_fn_a_8(a):
        return new PySet((yield from toList(a[0])) if a.length else [])
    def mk_type_fn_v_8(v):
        return isinstance(v, PySet)
    T_SET = mkType("set", mk_type_fn_a_8, mk_type_fn_v_8, SETM, True)
    def mk_type_fn_a_9(a):
        return new PySet((yield from toList(a[0])) if a.length else [])
    def mk_type_fn_v_9(v):
        return isinstance(v, PySet)
    mkType("frozenset", mk_type_fn_a_9, mk_type_fn_v_9, SETM, True)
    def mk_type_fn_a_10(a):
        need(a, 1, 3, "range")
        def map_x_4(x):
            return intArg(x, "range() argument")
        n = a.map(map_x_4)
        r = Range(0, n[0], 1) if n.length == 1 else Range(n[0], n[1], 1 if n[2] == undefined else n[2])
        if r.s == 0:
            raise err("ValueError", "range() arg 3 must not be zero")
        return r
    def mk_type_fn_v_10(v):
        return isinstance(v, Range)
    mkType("range", mk_type_fn_a_10, mk_type_fn_v_10, {})
    def mk_type_fn():
        return PyInst(OBJECT)
    def mk_type_fn_2():
        return True
    mkType("object", mk_type_fn, mk_type_fn_2, {})
    OBJECT.attrs.__init__ = NONE_FN
    def each_k_6(k):
        BI[k] = EXC[k]
    Object.keys(EXC).forEach(each_k_6)
    BI.NotImplemented = NotImpl
    BI.Ellipsis = None
    def fn_fn_a_2(a):
        return SMethod(a[0])
    BI.staticmethod = fn("staticmethod", fn_fn_a_2)
    def fn_fn_a_3(a):
        return CMethod(a[0])
    BI.classmethod = fn("classmethod", fn_fn_a_3)
    def fn_fn_a_4(a):
        return Prop(a[0], a[1] or None)
    BI.property = fn("property", fn_fn_a_4)
    def fn_fn():
        raise err("RuntimeError", "super() only works inside a method")
    BI.super = fn("super", fn_fn)
    def def_fn_a(a, k):
        sep = kwGet(k, "sep", " ")
        end = kwGet(k, "end", "\n")
        p = []
        for x in a:
            p.push(yield from str(x))
        if IP and IP.opts.out:
            IP.opts.out(p.join(" " if sep is null else sep) + ("\n" if end is null else end), "out")
        return None
    def_("print", def_fn_a, True)
    def def_fn_a_2(a):
        need(a, 1, 1, "len")
        v = a[0]
        if typeof(v) == "string" or Array.isArray(v):
            return v.length
        if isinstance(v, Dict) or isinstance(v, PySet):
            return v.size
        if isinstance(v, Range):
            return v.len
        if isHost(v) and v.$len:
            return v.$len()
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__len__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", "object of type '" + typeName(v) + "' has no len()")
    def_("len", def_fn_a_2)
    def def_fn_a_3(a):
        v = a[0]
        if typeof(v) == "number" or typeof(v) == "boolean":
            return Math.abs(v)
        if isinstance(v, PyInst):
            f = findAttr(v.cls, "__abs__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", "bad operand type for abs(): '" + typeName(v) + "'")
    def_("abs", def_fn_a_3)
    def def_fn_a_4(a, k):
        nd = a[1] if a.length > 1 else kwGet(k, "ndigits", undefined)
        if typeof(a[0]) != "number" and typeof(a[0]) != "boolean":
            raise err("TypeError", "type " + typeName(a[0]) + " doesn't define __round__ method")
        return pyRound(+a[0], undefined if nd is null else nd)
    def_("round", def_fn_a_4)
    def def_fn_a_5(a, k):
        return yield from minmax("min", a, k, "<")
    def_("min", def_fn_a_5, True)
    def def_fn_a_6(a, k):
        return yield from minmax("max", a, k, ">")
    def_("max", def_fn_a_6, True)
    def minmax(nm, a, k, op):
        items = (yield from toList(a[0])) if a.length == 1 else a
        key = kwGet(k, "key", None)
        if not items.length:
            if k and k.default != undefined:
                return k.default
            raise err("ValueError", nm + "() arg is an empty sequence")
        best = items[0]
        bk = (yield from callv(key, [best])) if key else best
        cfor let i = 1; i < items.length; i += 1:
            kx = (yield from callv(key, [items[i]])) if key else items[i]
            if yield from order(op, kx, bk):
                best = items[i]
                bk = kx
        return best
    def def_fn_a_7(a, k):
        items = yield from toList(a[0])
        t = a[1] if a.length > 1 else kwGet(k, "start", 0)
        def all_x_6(x):
            return typeof(x) == "number"
        if typeof(t) == "number" and items.every(all_x_6):
            c = 0
            for x in items:
                s = t + x
                c += t - s + x if Math.abs(t) >= Math.abs(x) else x - s + t
                t = s
            return t + c if isFinite(t) else t
        for x in items:
            t = yield from binop("+", t, x)
        return t
    def_("sum", def_fn_a_7, True)
    def def_fn_a_8(a, k):
        return yield from sortBy((yield from toList(a[0])).slice(), kwGet(k, "key", None), truthy(kwGet(k, "reverse", False)))
    def_("sorted", def_fn_a_8, True)
    def def_fn_a_9(a):
        return (yield from toList(a[0])).slice().reverse()
    def_("reversed", def_fn_a_9, True)
    def def_fn_a_10(a, k):
        st = a[1] if a.length > 1 else kwGet(k, "start", 0)
        def map_x_5(x, i):
            return mkT([i + st, x])
        return (yield from toList(a[0])).map(map_x_5)
    def_("enumerate", def_fn_a_10, True)
    def def_fn_a_11(a):
        ls = []
        for x in a:
            ls.push(yield from toList(x))
        def map_l(l):
            return l.length
        n = Math.min(*ls.map(map_l)) if ls.length else 0
        o = []
        cfor let i = 0; i < n; i += 1:
            def map_l_2(l):
                return l[i]
            o.push(mkT(ls.map(map_l_2)))
        return o
    def_("zip", def_fn_a_11, True)
    def def_fn_a_12(a):
        ls = []
        for x in a.slice(1):
            ls.push(yield from toList(x))
        def map_l_3(l):
            return l.length
        n = Math.min(*ls.map(map_l_3))
        o = []
        cfor let i = 0; i < n; i += 1:
            def map_l_4(l):
                return l[i]
            o.push(yield from callv(a[0], ls.map(map_l_4)))
        return o
    def_("map", def_fn_a_12, True)
    def def_fn_a_13(a):
        o = []
        for x in yield from toList(a[1]):
            if truthy(x if a[0] is null else (yield from callv(a[0], [x]))):
                o.push(x)
        return o
    def_("filter", def_fn_a_13, True)
    def def_fn_a_14(a):
        for x in yield from toList(a[0]):
            if truthy(x):
                return True
        return False
    def_("any", def_fn_a_14, True)
    def def_fn_a_15(a):
        for x in yield from toList(a[0]):
            if not truthy(x):
                return False
        return True
    def_("all", def_fn_a_15, True)
    def def_fn_a_16(a):
        return yield from rep(a[0])
    def_("repr", def_fn_a_16, True)
    def def_fn_a_17(a):
        return yield from fmtValue(a[0], None, a[1] or "")
    def_("format", def_fn_a_17, True)
    def def_fn_a_18(a):
        return String.fromCodePoint(intArg(a[0]))
    def_("chr", def_fn_a_18)
    def def_fn_a_19(a):
        if typeof(a[0]) != "string" or [*a[0]].length != 1:
            raise err("TypeError", "ord() expected a character")
        return a[0].codePointAt(0)
    def_("ord", def_fn_a_19)
    def def_fn_a_20(a):
        return "-0x" + (-a[0]).toString(16) if a[0] < 0 else "0x" + a[0].toString(16)
    def_("hex", def_fn_a_20)
    def def_fn_a_21(a):
        return "-0b" + (-a[0]).toString(2) if a[0] < 0 else "0b" + a[0].toString(2)
    def_("bin", def_fn_a_21)
    def def_fn_a_22(a):
        return "-0o" + (-a[0]).toString(8) if a[0] < 0 else "0o" + a[0].toString(8)
    def_("oct", def_fn_a_22)
    def def_fn_a_23(a):
        return mkT([fdiv(a[0], a[1]), pmod(a[0], a[1])])
    def_("divmod", def_fn_a_23)
    def def_fn_a_24(a):
        if a.length > 2:
            js(r"""let r = 1n, b = BigInt(a[0]) % BigInt(a[2]), e = BigInt(a[1]);""")
            declare r, b, e
            m = BigInt(a[2])
            js(r"""while (e > 0n) { if (e & 1n) r = (r * b) % m; b = (b * b) % m; e >>= 1n; }""")
            return Number(r)
        return numop("**", a[0], a[1])
    def_("pow", def_fn_a_24)
    def def_fn_a_25(a):
        v = a[0]
        t = a[1]
        def one(c):
            return c.chk(v) if isinstance(c, BType) else ((isSub(v.cls, c) if isinstance(v, PyInst) else c == OBJECT) if isinstance(c, PyClass) else False)
        return t.some(one) if Array.isArray(t) else one(t)
    def_("isinstance", def_fn_a_25)
    def def_fn_a_26(a):
        def one(c):
            return isinstance(a[0], PyClass) and isinstance(c, PyClass) and isSub(a[0], c)
        return a[1].some(one) if Array.isArray(a[1]) else one(a[1])
    def_("issubclass", def_fn_a_26)
    typeObjs = {}
    def def_fn_a_27(a):
        v = a[0]
        if isinstance(v, PyInst):
            return v.cls
        n = typeName(v)
        def fn_4():
            return None
        def fn_5():
            return False
        return BI[n] or typeObjs[n] or (typeObjs[n] := BType(n, fn_4, fn_5, None))
    def_("type", def_fn_a_27)
    def def_fn_a_28(a):
        return isinstance(a[0], PyFunc) or isinstance(a[0], BFn) or isinstance(a[0], Bound) or isinstance(a[0], PyClass) or isinstance(a[0], PyInst) and not not findAttr(a[0].cls, "__call__") or isHost(a[0]) and not not a[0].$call
    def_("callable", def_fn_a_28)
    def def_fn_a_29(a):
        try:
            yield from getAttr(a[0], a[1])
            return True
        except Exception as e:
            if isinstance(e, Raise) and isSub(e.exc.cls, EXC.AttributeError):
                return False
            raise e
    def_("hasattr", def_fn_a_29, True)
    def def_fn_a_30(a):
        try:
            return yield from getAttr(a[0], a[1])
        except Exception as e:
            if a.length > 2 and isinstance(e, Raise) and isSub(e.exc.cls, EXC.AttributeError):
                return a[2]
            raise e
    def_("getattr", def_fn_a_30, True)
    def def_fn_a_31(a):
        yield from setAttr(a[0], a[1], a[2])
        return None
    def_("setattr", def_fn_a_31, True)
    def def_fn_a_32(a):
        if isinstance(a[0], PyInst):
            del a[0].d[a[1]]
        return None
    def_("delattr", def_fn_a_32)
    def def_fn_a_33(a):
        v = a[0]
        if v is null or typeof(v) != "object":
            return v if typeof(v) == "number" else 1
        if not hashId.has(v):
            hashId.set(v, (++idN))
        return hashId.get(v)
    def_("id", def_fn_a_33)
    def def_fn_a_34(a):
        return PyIter((yield from toList(a[0])).slice())
    def_("iter", def_fn_a_34, True)
    def def_fn_a_35(a):
        it = a[0]
        if isinstance(it, PyIter):
            if it.i < it.arr.length:
                return it.arr[(it.i++)]
            if a.length > 1:
                return a[1]
            raise Raise(makeExc("StopIteration"))
        if isinstance(it, PyInst):
            f = findAttr(it.cls, "__next__")
            if f:
                return yield from callv(f, [it])
        raise err("TypeError", "'" + typeName(it) + "' object is not an iterator")
    def_("next", def_fn_a_35, True)
    def def_fn_a_36(a):
        return IP.opts.ask(strSync(a[0]) if a.length else "") if IP and IP.opts.ask else ""
    def_("input", def_fn_a_36)
    def def_fn_a_37(a):
        v = a[0]
        n = []
        if isinstance(v, PyInst):
            def map_c(c):
                return Object.keys(c.attrs)
            n = Object.keys(v.d).concat(*mroOf(v.cls).map(map_c))
        elif isinstance(v, PyClass):
            def map_c_2(c):
                return Object.keys(c.attrs)
            n = [].concat(*mroOf(v).map(map_c_2))
        elif isinstance(v, Module):
            n = Object.keys(v.attrs)
        elif isHost(v) and v.spec.keys:
            n = v.spec.keys()
        elif typeof(v) == "string":
            n = Object.keys(STR)
        elif Array.isArray(v):
            n = Object.keys(TUPLE if v.__t else LIST)
        elif isinstance(v, Dict):
            n = Object.keys(DICT)
        elif isinstance(v, PySet):
            n = Object.keys(SETM)
        def keep_x_9(x):
            return not x.startsWith("__")
        return Array.from(Set(n)).filter(keep_x_9).sort()
    def_("dir", def_fn_a_37)
    def def_fn_a_38(a):
        d = new Dict()
        if isinstance(a[0], PyInst):
            def each_k_7(k):
                return d.set(k, a[0].d[k])
            Object.keys(a[0].d).forEach(each_k_7)
        return d
    def_("vars", def_fn_a_38)
    def def_fn_a_39(a):
        if typeof(a[0]) != "string":
            raise err("TypeError", "eval() arg 1 must be a string")
        let ast
        try:
            ast = parseProgram(a[0].trim(), True)
        except Exception as e:
            if e and e.rpSyntax:
                raise err("SyntaxError", e.message)
            raise e
        return yield from ev(ast, IP.G)
    def_("eval", def_fn_a_39, True)
    def def_fn():
        raise Object.assign(Error("exit"), {"rpAbort": True, "rpExit": True})
    def_("exit", def_fn)
    BI.quit = BI.exit
    # ---------- a seeded random numbers source ----------
    seedState = Math.random() * 4294967296 >>> 0
    def rnd():
        seedState = seedState + 0x6D2B79F5 >>> 0
        t = seedState
        t = Math.imul(t ^ t >>> 15, t | 1)
        t ^= t + Math.imul(t ^ t >>> 7, t | 61)
        return ((t ^ t >>> 14) >>> 0) / 4294967296
    # ---------- python <-> plain JavaScript values (json, fetch, storage) ----------
    def toJs(v):
        if v is null or v == undefined:
            return None
        if typeof(v) != "object":
            return v
        if Array.isArray(v):
            return v.map(toJs)
        if isinstance(v, PySet):
            return v.vals().map(toJs)
        if isinstance(v, Dict):
            const o = {}
            def each_e_7(e):
                o[e[0] if typeof(e[0]) == "string" else strSync(e[0])] = toJs(e[1])
            v.items().forEach(each_e_7)
            return o
        if isinstance(v, PyInst):
            const o = {}
            def each_k_8(k):
                o[k] = toJs(v.d[k])
            Object.keys(v.d).forEach(each_k_8)
            return o
        raise err("TypeError", "Object of type " + typeName(v) + " is not JSON serializable")
    def fromJs(v):
        if v is null or v == undefined:
            return None
        if typeof(v) != "object":
            return v
        if Array.isArray(v):
            return v.map(fromJs)
        d = new Dict()
        def each_k_9(k):
            return d.set(k, fromJs(v[k]))
        Object.keys(v).forEach(each_k_9)
        return d
    # ---------- the standard library ----------
    def mf(f):
        def fn_a_6(a):
            def map_x_6(x):
                return +x if typeof(x) == "boolean" else x
            return f(*a.map(map_x_6))
        return fn_a_6
    def num1(nm, f):
        def fn_fn_a_5(a):
            if typeof(a[0]) != "number" and typeof(a[0]) != "boolean":
                raise err("TypeError", "must be real number, not " + typeName(a[0]))
            return f(+a[0])
        return fn(nm, fn_fn_a_5)
    def gcd(a, b):
        a = Math.abs(a)
        b = Math.abs(b)
        while b:
            a, b = [b, a % b]
        return a
    def num1_fn_x(x):
        if x < 0:
            raise err("ValueError", "math domain error")
        return Math.sqrt(x)
    def num1_fn_x_2(x):
        if x <= 0:
            raise err("ValueError", "math domain error")
        return Math.log2(x)
    def num1_fn_x_3(x):
        if x <= 0:
            raise err("ValueError", "math domain error")
        return Math.log10(x)
    def fn_fn_a_6(a):
        if a[0] <= 0:
            raise err("ValueError", "math domain error")
        return Math.log(a[0]) / Math.log(a[1]) if a.length > 1 else Math.log(a[0])
    def mf_fn_a(a, b):
        return a % b
    def mf_fn_a_2(a, b):
        return Math.sign(b) * Math.abs(a)
    def num1_fn_x_4(x):
        return x * 180 / Math.PI
    def num1_fn_x_5(x):
        return x * Math.PI / 180
    def num1_fn_x_6(x):
        return x == Infinity or x == -Infinity
    def fn_fn_a_7(a):
        n = intArg(a[0])
        if n < 0:
            raise err("ValueError", "factorial() not defined for negative values")
        r = 1
        cfor let i = 2; i <= n; i += 1:
            r *= i
        return r
    def fn_fn_a_8(a):
        def reduce_x(x, y):
            return gcd(x, y)
        return a.reduce(reduce_x, 0)
    def fn_fn_a_9(a):
        def reduce_x_2(x, y):
            return Math.abs(x * y) / gcd(x, y) if x and y else 0
        return a.reduce(reduce_x_2, 1)
    def fn_fn_a_10(a):
        r = 1
        n = a[0]
        k = Math.min(a[1], n - a[1])
        cfor let i = 1; i <= k; i += 1:
            r = r * (n - k + i) / i
        return Math.round(r)
    def fn_fn_a_11(a):
        r = 1
        cfor let i = 0; i < (a[0] if a[1] == undefined else a[1]); i += 1:
            r *= a[0] - i
        return r
    def fn_fn_a_12(a):
        def reduce_x_3(x, y):
            return x * y
        return run0(toList(a[0])).reduce(reduce_x_3, 1)
    def fn_fn_a_13(a, k):
        rt = kwGet(k, "rel_tol", 1e-9)
        at = kwGet(k, "abs_tol", 0)
        return Math.abs(a[0] - a[1]) <= Math.max(rt * Math.max(Math.abs(a[0]), Math.abs(a[1])), at)
    MATH = {"pi": Math.PI, "e": Math.E, "tau": 2 * Math.PI, "inf": Infinity, "nan": NaN, "sqrt": num1("sqrt", num1_fn_x), "sin": num1("sin", Math.sin), "cos": num1("cos", Math.cos), "tan": num1("tan", Math.tan), "asin": num1("asin", Math.asin), "acos": num1("acos", Math.acos), "atan": num1("atan", Math.atan), "sinh": num1("sinh", Math.sinh), "cosh": num1("cosh", Math.cosh), "tanh": num1("tanh", Math.tanh), "exp": num1("exp", Math.exp), "floor": num1("floor", Math.floor), "ceil": num1("ceil", Math.ceil), "trunc": num1("trunc", Math.trunc), "fabs": num1("fabs", Math.abs), "log2": num1("log2", num1_fn_x_2), "log10": num1("log10", num1_fn_x_3), "log": fn("log", fn_fn_a_6), "atan2": fn("atan2", mf(Math.atan2)), "pow": fn("pow", mf(Math.pow)), "hypot": fn("hypot", mf(Math.hypot)), "fmod": fn("fmod", mf(mf_fn_a)), "copysign": fn("copysign", mf(mf_fn_a_2)), "degrees": num1("degrees", num1_fn_x_4), "radians": num1("radians", num1_fn_x_5), "isnan": num1("isnan", isNaN), "isinf": num1("isinf", num1_fn_x_6), "isfinite": num1("isfinite", isFinite), "factorial": fn("factorial", fn_fn_a_7), "gcd": fn("gcd", fn_fn_a_8), "lcm": fn("lcm", fn_fn_a_9), "comb": fn("comb", fn_fn_a_10), "perm": fn("perm", fn_fn_a_11), "prod": fn("prod", fn_fn_a_12), "isclose": fn("isclose", fn_fn_a_13)}
    def fn_fn_2():
        return rnd()
    def fn_fn_a_14(a):
        s = 0
        t = String(a[0])
        cfor let i = 0; i < t.length; i += 1:
            s = Math.imul(s, 31) + t.charCodeAt(i) >>> 0
        seedState = s
        return None
    def fn_fn_a_15(a):
        lo = intArg(a[0])
        hi = intArg(a[1])
        if hi < lo:
            raise err("ValueError", "empty range for randint()")
        return lo + Math.floor(rnd() * (hi - lo + 1))
    def fn_fn_a_16(a):
        r = Range(0, a[0], 1) if a.length == 1 else Range(a[0], a[1], a[2] or 1)
        if r.len <= 0:
            raise err("ValueError", "empty range for randrange()")
        return r.a + Math.floor(rnd() * r.len) * r.s
    def fn_fn_a_17(a):
        return a[0] + rnd() * (a[1] - a[0])
    def fn_fn_a_18(a):
        u = 1 - rnd()
        v = rnd()
        return (a[0] or 0) + (1 if a[1] == undefined else a[1]) * Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v)
    def fn_fn_a_19(a):
        l = yield from toList(a[0])
        if not l.length:
            raise err("IndexError", "Cannot choose from an empty sequence")
        return l[Math.floor(rnd() * l.length)]
    def fn_fn_a_20(a, k):
        l = yield from toList(a[0])
        n = kwGet(k, "k", 1)
        o = []
        cfor let i = 0; i < n; i += 1:
            o.push(l[Math.floor(rnd() * l.length)])
        return o
    def fn_fn_a_21(a):
        l = a[0]
        cfor let i = l.length - 1; i > 0; i -= 1:
            j = Math.floor(rnd() * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return None
    def fn_fn_a_22(a):
        l = (yield from toList(a[0])).slice()
        n = a[1]
        if n > l.length:
            raise err("ValueError", "Sample larger than population or is negative")
        cfor let i = l.length - 1; i > 0; i -= 1:
            j = Math.floor(rnd() * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return l.slice(0, n)
    RANDOM = {"random": fn("random", fn_fn_2), "seed": fn("seed", fn_fn_a_14), "randint": fn("randint", fn_fn_a_15), "randrange": fn("randrange", fn_fn_a_16), "uniform": fn("uniform", fn_fn_a_17), "gauss": fn("gauss", fn_fn_a_18), "choice": fn("choice", fn_fn_a_19, True), "choices": fn("choices", fn_fn_a_20, True), "shuffle": fn("shuffle", fn_fn_a_21), "sample": fn("sample", fn_fn_a_22, True)}
    T0 = Date.now()
    def fn_fn_3():
        return Date.now() / 1000
    def fn_fn_4():
        return (Date.now() - T0) / 1000
    def fn_fn_5():
        return (performance.now() if typeof(performance) != "undefined" else Date.now() - T0) / 1000
    def fn_fn_a_23(a):
        ms = Math.max(0, +a[0]) * 1000
        def fn_ok(ok):
            def later_2():
                return ok(None)
            return setTimeout(later_2, ms)
        return Promise(fn_ok)
    def fn_fn_6():
        return Date().toString()
    TIME = {"time": fn("time", fn_fn_3), "monotonic": fn("monotonic", fn_fn_4), "perf_counter": fn("perf_counter", fn_fn_5), "sleep": fn("sleep", fn_fn_a_23), "ctime": fn("ctime", fn_fn_6)}
    BI.sleep = TIME.sleep
    def walkJson(v):
        return fromJs(v)
    def fn_fn_a_24(a):
        try:
            return walkJson(JSON.parse(strArg(a[0], "the JSON text")))
        except Exception as e:
            if isinstance(e, Raise):
                raise e
            raise err("ValueError", "Invalid JSON: " + e.message)
    def fn_fn_a_25(a, k):
        ind = kwGet(k, "indent", None)
        sk = truthy(kwGet(k, "sort_keys", False))
        o = toJs(a[0])
        if sk:
            def fn_x(x):
                def reduce_r(r, y):
                    r[y] = sort(x[y])
                    return r
                return x.map(sort) if Array.isArray(x) else (Object.keys(x).sort().reduce(reduce_r, {}) if x and typeof(x) == "object" else x)
            sort = fn_x
            o = sort(o)
        def dump(x, lvl):
            if x is null:
                return "null"
            if typeof(x) == "string":
                return JSON.stringify(x)
            if typeof(x) == "number":
                return String(x) if isFinite(x) else ("NaN" if isNaN(x) else ("Infinity" if x > 0 else "-Infinity"))
            if typeof(x) == "boolean":
                return "true" if x else "false"
            pad = "" if ind is null else "\n" + " ".repeat(ind * (lvl + 1))
            end = "" if ind is null else "\n" + " ".repeat(ind * lvl)
            sep = ", " if ind is null else "," + pad
            if Array.isArray(x):
                def map_y(y):
                    return dump(y, lvl + 1)
                return "[" + pad + x.map(map_y).join(sep) + end + "]" if x.length else "[]"
            ks = Object.keys(x)
            def map_k_2(k):
                return JSON.stringify(k) + ": " + dump(x[k], lvl + 1)
            return "{" + pad + ks.map(map_k_2).join(sep) + end + "}" if ks.length else "{}"
        return dump(o, 0)
    JSONM = {"loads": fn("loads", fn_fn_a_24), "dumps": fn("dumps", fn_fn_a_25)}
    def reFlags(f):
        return ("i" if f & 2 else "") + ("m" if f & 8 else "") + ("s" if f & 16 else "")
    def reSrc(s):
        return s.replace(regex(r"\(\?P<(\w+)>", "g"), "(?<$1>").replace(regex(r"\(\?P=(\w+)\)", "g"), "\\k<$1>").replace(regex(r"\\Z", "g"), "$").replace(regex(r"\\A", "g"), "^")
    def matchObj(m, str):
        if not m:
            return None
        def repr_2():
            return "<re.Match object; span=(" + m.index + ", " + (m.index + m[0].length) + "), match=" + strRepr(m[0]) + ">"
        def item_2(i):
            v = m[i] if typeof(i) == "number" else m.groups and m.groups[i]
            return (undefined if typeof(i) == "number" and i >= m.length else None) if v == undefined else v
        def get_3(n):
            def grp(i):
                v = (m.groups[i] if m.groups else undefined) if typeof(i) == "string" else m[i]
                return None if v == undefined else v
            if n == "group":
                def fn_fn_a_26(a):
                    return grp(a[0] if a.length else 0) if a.length <= 1 else mkT(a.map(grp))
                return fn("group", fn_fn_a_26)
            if n == "groups":
                def fn_fn_7():
                    def map_x_7(x):
                        return None if x == undefined else x
                    return mkT(m.slice(1).map(map_x_7))
                return fn("groups", fn_fn_7)
            if n == "groupdict":
                def fn_fn_8():
                    d = new Dict()
                    if m.groups:
                        def each_k_10(k):
                            return d.set(k, None if m.groups[k] == undefined else m.groups[k])
                        Object.keys(m.groups).forEach(each_k_10)
                    return d
                return fn("groupdict", fn_fn_8)
            if n == "start":
                def fn_fn_9():
                    return m.index
                return fn("start", fn_fn_9)
            if n == "end":
                def fn_fn_10():
                    return m.index + m[0].length
                return fn("end", fn_fn_10)
            if n == "span":
                def fn_fn_11():
                    return mkT([m.index, m.index + m[0].length])
                return fn("span", fn_fn_11)
            if n == "string":
                return str
            return undefined
        return host({"type": "Match", "repr": repr_2, "item": item_2, "get": get_3})
    def mkRe(pat, flags):
        let rx
        try:
            rx = RegExp(reSrc(pat), reFlags(flags or 0) + "g")
        except Exception as e:
            raise err("ValueError", "bad regular expression: " + e.message)
        def one(s, anch):
            r = RegExp("^(?:" + rx.source + ")$" if anch == "full" else ("^(?:" + rx.source + ")" if anch == "start" else rx.source), rx.flags.replace("g", ""))
            return matchObj(r.exec(s), s)
        def sub(a, k):
            rep0 = a[0]
            s = a[1]
            cnt = a[2] if a[2] != undefined else kwGet(k, "count", 0)
            n = 0
            parts = []
            last = 0
            rx.lastIndex = 0
            let m
            while (m := rx.exec(s)) and (not cnt or n < cnt):
                parts.push(s.slice(last, m.index))
                if typeof(rep0) == "string":
                    def replace_4(_, d, nm):
                        return (m[+d] if d else m.groups[nm]) or ""
                    parts.push(rep0.replace(regex(r"\\(\d+)|\\g<(\w+)>", "g"), replace_4).replace(regex(r"\\n", "g"), "\n"))
                else:
                    parts.push(yield from callv(rep0, [matchObj(m, s)]))
                last = m.index + m[0].length
                n += 1
                if m[0] == "":
                    rx.lastIndex += 1
            parts.push(s.slice(last))
            return parts.join("")
        def get_4(n):
            def fn_fn_a_27(a):
                return one(a[0])
            def fn_fn_a_28(a):
                return one(a[0], "start")
            def fn_fn_a_29(a):
                return one(a[0], "full")
            def fn_fn_a_30(a):
                o = []
                let m
                rx.lastIndex = 0
                while (m := rx.exec(a[0])):
                    def map_x_8(x):
                        return "" if x == undefined else x
                    o.push(m[0] if m.length == 1 else (("" if m[1] == undefined else m[1]) if m.length == 2 else mkT(m.slice(1).map(map_x_8))))
                    if m[0] == "":
                        rx.lastIndex += 1
                return o
            def fn_fn_a_31(a):
                def map_x_9(x):
                    return None if x == undefined else x
                return a[0].split(RegExp(rx.source, rx.flags.replace("g", ""))).map(map_x_9)
            return {"search": fn("search", fn_fn_a_27), "match": fn("match", fn_fn_a_28), "fullmatch": fn("fullmatch", fn_fn_a_29), "findall": fn("findall", fn_fn_a_30), "sub": fn("sub", sub, True), "split": fn("split", fn_fn_a_31), "pattern": pat}[n]
        return host({"type": "Pattern", "get": get_4})
    def reCall(m):
        def fn_fn_a_32(a, k):
            return mkRe(a[0], a[2] if a[2] != undefined else kwGet(k, "flags", 0)).$get(m).fn(a.slice(1))
        return fn(m, fn_fn_a_32)
    def fn_fn_a_33(a, k):
        return mkRe(a[0], a[1] if a[1] != undefined else kwGet(k, "flags", 0))
    def fn_fn_a_34(a, k):
        p = mkRe(a[0], a[3] if a[3] != undefined else kwGet(k, "flags", 0))
        return yield from p.$get("sub").fn(a.slice(1, 3).concat([] if a[3] != undefined and typeof(a[3]) == "number" and False else []), k)
    def fn_fn_a_35(a):
        return a[0].replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&")
    REM = {"IGNORECASE": 2, "I": 2, "MULTILINE": 8, "M": 8, "DOTALL": 16, "S": 16, "compile": fn("compile", fn_fn_a_33), "search": reCall("search"), "match": reCall("match"), "fullmatch": reCall("fullmatch"), "findall": reCall("findall"), "split": reCall("split"), "sub": fn("sub", fn_fn_a_34, True), "escape": fn("escape", fn_fn_a_35)}
    STRM = {"ascii_lowercase": "abcdefghijklmnopqrstuvwxyz", "ascii_uppercase": "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "ascii_letters": "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", "digits": "0123456789", "hexdigits": "0123456789abcdefABCDEF", "punctuation": "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~", "whitespace": " \t\n\r\u000b\f", "printable": ""}
    DAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    def p2(n):
        return String(n).padStart(2, "0")
    def dtObj(d, dateOnly):
        def strf(f):
            def replace_5(_, c):
                return {"Y": d.getFullYear(), "y": p2(d.getFullYear() % 100), "m": p2(d.getMonth() + 1), "d": p2(d.getDate()), "H": p2(d.getHours()), "M": p2(d.getMinutes()), "S": p2(d.getSeconds()), "I": p2(d.getHours() % 12 or 12), "p": "AM" if d.getHours() < 12 else "PM", "A": DAYS[d.getDay()], "a": DAYS[d.getDay()].slice(0, 3), "B": MONTHS[d.getMonth()], "b": MONTHS[d.getMonth()].slice(0, 3), "j": String(Math.floor((d - Date(d.getFullYear(), 0, 0)) / 864e5)).padStart(3, "0"), "f": "000000", "w": d.getDay(), "Z": "", "%": "%"}[c]
            return f.replace(regex(r"%([YymdHMSIpAaBbjfwZ%])", "g"), replace_5)
        def iso():
            return d.getFullYear() + "-" + p2(d.getMonth() + 1) + "-" + p2(d.getDate()) + ("" if dateOnly else "T" + p2(d.getHours()) + ":" + p2(d.getMinutes()) + ":" + p2(d.getSeconds()))
        def repr_3():
            return ("date(" if dateOnly else "datetime(") + iso() + ")"
        def get_5(n):
            def fn_fn_a_36(a):
                return strf(a[0])
            def fn_fn_12():
                return iso()
            def fn_fn_13():
                return (d.getDay() + 6) % 7
            def fn_fn_14():
                return d.getTime() / 1000
            return {"year": d.getFullYear(), "month": d.getMonth() + 1, "day": d.getDate(), "hour": d.getHours(), "minute": d.getMinutes(), "second": d.getSeconds(), "strftime": fn("strftime", fn_fn_a_36), "isoformat": fn("isoformat", fn_fn_12), "weekday": fn("weekday", fn_fn_13), "timestamp": fn("timestamp", fn_fn_14)}[n]
        return host({"type": "date" if dateOnly else "datetime", "repr": repr_3, "get": get_5})
    def get_6(n):
        def fn_fn_15():
            return dtObj(Date())
        def fn_fn_16():
            return dtObj(Date())
        def fn_fn_a_37(a):
            return dtObj(Date(a[0] * 1000))
        return {"now": fn("now", fn_fn_15), "today": fn("today", fn_fn_16), "fromtimestamp": fn("fromtimestamp", fn_fn_a_37)}[n]
    def get_7(n):
        def fn_fn_17():
            return dtObj(Date(), True)
        return {"today": fn("today", fn_fn_17)}[n]
    DATETIME = {"datetime": host({"type": "type", "get": get_6}), "date": host({"type": "type", "get": get_7})}
    def fn_fn_a_38(a):
        d = new Dict()
        d.dflt = a[0] or None
        if a[1]:
            for e in yield from toList(a[1]):
                d.set(e[0], e[1])
        return d
    COLL = {"defaultdict": fn("defaultdict", fn_fn_a_38, True)}
    # ---------- Interp: what the app talks to ----------
    ABORT = {"rpAbort": True}
    class Interp:
        def constructor(opts):
            IP = this
            this.opts = opts or {}
            this.units = this.opts.units or {}
            this.loaded = {}
            this.G = Scope(None, "module")
            this.G.fr = {"fn": "<module>", "file": "main", "line": 0}
            this.stopped = False
            this.running = 0
            this.dbg = dbg
            def mk(name, attrs):
                return Module(name, attrs)
            mods = {"math": mk("math", MATH), "random": mk("random", RANDOM), "time": mk("time", TIME), "json": mk("json", JSONM), "re": mk("re", REM), "string": mk("string", STRM), "datetime": mk("datetime", DATETIME), "collections": mk("collections", COLL)}
            this.mods = Object.assign(mods, this.opts.modules or {})
        def getModule(name):
            m = this.mods[name]
            if m:
                return m
            raise err("ModuleNotFoundError", "No module named '" + name + "'")
        # the other code units of a project are modules: import helpers, from helpers import double
        def importMod(name):
            m = this.mods[name]
            if m:
                return m
            if this.loaded[name]:
                return this.loaded[name]
            if this.units[name] != undefined:
                ast = this.parse(this.units[name], name)
                sc = Scope(None, "module")
                sc.file = name
                sc.fr = {"fn": "<module>", "file": name, "line": 0}
                mod = Module(name, sc.v)
                this.loaded[name] = mod
                try:
                    yield from execBlock(ast.body, sc)
                except Exception as e:
                    del this.loaded[name]
                    if isinstance(e, Raise):
                        (e.exc.tb or (e.exc.tb := [])).push({"fn": "<module>", "file": name, "line": sc.fr.line})
                    raise e
                return mod
            raise err("ModuleNotFoundError", "No module named '" + name + "'")
        def eachGlobal(f):
            def seen(o):
                def each_k_11(k):
                    if o[k] != undefined:
                        f(k, o[k])
                return Object.keys(o).forEach(each_k_11)
            seen(this.G.v)
            def each_n(n):
                return seen(this.loaded[n].attrs)
            Object.keys(this.loaded).forEach(each_n)
        # for blocks: run an expression or call a function right now (it cannot wait for sleep, input or fetch)
        def evalSync(src, fnName, args):
            self = this
            ast = None if fnName else parseProgram(src, True)
            task = {"stack": [], "label": "block"}
            def fn_6():
                if fnName:
                    return yield from callv(lookup(self.G, fnName), args or [])
                return yield from ev(ast, self.G)
            g = fn_6()
            prev = cur
            cur = task
            try:
                r = g.next()
                while not r.done:
                    if r.value and typeof(r.value.then) == "function":
                        raise err("RuntimeError", "a block cannot wait here (sleep, input or fetch): use a \"run code\" block or an event handler")
                    r = g.next()
                return r.value
            finally:
                cur = prev
        def parse(src, file):
            try:
                return parseProgram(src)
            except Exception as e:
                if e and e.rpSyntax:
                    e.file = file or "main"
                raise e
        def check(src):
            try:
                parseProgram(src)
                return None
            except Exception as e:
                if e and e.rpSyntax:
                    return {"message": e.message, "line": e.line, "col": e.col}
                raise e
        def spawn(mk, label):
            task = {"stack": [], "label": label}
            gen = mk()
            self = this
            this.running += 1
            def fn_resolve(resolve, reject):
                sliceStart = Date.now()
                def done(f, v):
                    self.running -= 1
                    f(v)
                def step(mode, val):
                    cfor ; ; :
                        if self.stopped:
                            return done(reject, ABORT)
                        prev = cur
                        cur = task
                        let r
                        try:
                            r = gen.throw(val) if mode == "throw" else gen.next(val)
                        except Exception as e:
                            cur = prev
                            return done(reject, e)
                        cur = prev
                        if r.done:
                            return done(resolve, r.value)
                        y = r.value
                        if y == TICK:
                            if Date.now() - sliceStart > 8:
                                def later_3():
                                    sliceStart = Date.now()
                                    step("next")
                                setTimeout(later_3, 0)
                                return
                            mode = "next"
                            val = undefined
                            continue
                        if y and typeof(y.then) == "function":
                            def then_v(v):
                                sliceStart = Date.now()
                                step("next", v)
                            def then_e(e):
                                return step("throw", e if isinstance(e, Raise) else err("TimeoutError" if e and e.name == "AbortError" else "OSError", String(e and e.message or e)))
                            y.then(then_v, then_e)
                            return
                        mode = "next"
                        val = y
                step("next")
            return Promise(fn_resolve)
        def runUnit(src, file):
            ast = this.parse(src, file)
            const G = this.G
            fr = {"fn": "<module>", "file": file, "line": 0}
            def spawn_fn():
                G.file = file
                G.fr = fr
                try:
                    yield from execBlock(ast.body, G)
                except Exception as e:
                    if isinstance(e, Raise):
                        (e.exc.tb or (e.exc.tb := [])).push({"fn": "<module>", "file": file, "line": fr.line})
                    raise e
            return this.spawn(spawn_fn, file)
        def callFunction(f, args):
            def spawn_fn_2():
                return yield from callv(f, args or [])
            return this.spawn(spawn_fn_2, "call")
        def fire(f, args):
            def on_error(e):
                return this.report(e)
            return this.callFunction(f, args).catch(on_error)
        def report(e):
            if this.stopped or e and e.rpAbort:
                return
            info = this.formatError(e)
            if info and this.opts.error:
                this.opts.error(info)
        def getGlobal(name):
            v = this.G.v[name]
            return undefined if v == undefined else v
        def setGlobal(name, v):
            this.G.v[name] = v
        def evalLine(src, scope):
            let ast
            isExpr = True
            try:
                ast = parseProgram(src, True)
            except Exception as e1:
                try:
                    ast = parseProgram(src)
                    isExpr = False
                except Exception as e2:
                    raise e2
            sc = scope or this.G
            def spawn_fn_3():
                if isExpr:
                    v = yield from ev(ast, sc)
                    return {"text": None} if v is null else {"text": yield from rep(v)}
                yield from execBlock(ast.body, sc)
                return {"text": None}
            return this.spawn(spawn_fn_3, "console")
        def scopeVars(scope):
            out = []
            seen = Set()
            cfor let s = scope or this.G; s; s = s.parent:
                const isG = not s.parent
                def each_k_12(k):
                    if seen.has(k) or k.startsWith("__"):
                        return
                    v = s.v[k]
                    if isinstance(v, PyFunc) or isinstance(v, PyClass) or isinstance(v, BFn) or isinstance(v, Module) or isHost(v):
                        return
                    seen.add(k)
                    let t
                    try:
                        t = reprSync(v)
                    except Exception as e:
                        t = "?"
                    out.push({"name": k, "value": t.slice(0, 200) + "..." if t.length > 200 else t, "type": typeName(v), "scope": "global" if isG else "local"})
                Object.keys(s.v).forEach(each_k_12)
            return out
        def formatError(e):
            if e and e.rpSyntax:
                file = e.file or "main"
                return {"type": "SyntaxError", "message": e.message, "file": file, "line": e.line, "col": e.col, "tb": [], "text": "  File \"" + file + "\", line " + e.line + "\nSyntaxError: " + e.message}
            r = toRaise(e)
            if not r:
                return None
            ex = r.exc
            tb = (ex.tb or []).slice()
            msg = excText(ex)
            type = ex.cls.name
            def map_f_2(f):
                return "  File \"" + f.file + "\", line " + f.line + ", in " + f.fn
            lines = ["Traceback (most recent call last):"].concat(tb.slice().reverse().map(map_f_2))
            return {"type": type, "message": msg, "file": tb[0].file if tb.length else None, "line": tb[0].line if tb.length else None, "tb": tb, "text": (lines.join("\n") + "\n" if tb.length else "") + type + (": " + msg if msg else "")}
        def stop():
            this.stopped = True
            if dbg.paused:
                dbg.paused.resume("run")
            dbg.paused = None
        def setBreakpoints(list):
            dbg.bps = Set(list)
            dbg.on = dbg.bps.size > 0 or dbg.mode != "run"
        def debug(on):
            dbg.on = not not on
    # ---------- the linter: names that are used but never made (typos) ----------
    def lintNames(ast, known):
        defined = Set(Object.keys(BI))
        used = []
        def target(t):
            if not t:
                return
            if t.k == "name":
                defined.add(t.v)
            elif t.k == "tuple" or t.k == "list":
                t.els.forEach(target)
            elif t.k == "star":
                target(t.v)
        js(r"""(function walk(n) {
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
  })(ast);""")
        def each_k_13(k):
            return defined.add(k)
        (known or []).forEach(each_k_13)
        out = []
        seen = Set()
        def each_u(u):
            if not defined.has(u.v) and not seen.has(u.v + u.line):
                seen.add(u.v + u.line)
                out.push({"line": u.line, "name": u.v, "message": "Name '" + u.v + "' is not defined"})
        used.forEach(each_u)
        return out
    def builtins_2():
        return Object.keys(BI)
    def rep_2(v):
        return reprSync(v)
    def str_2(v):
        return strSync(v)
    def to_list_sync(v):
        return run0(toList(v))
    return {"Interp": Interp, "parse": parseProgram, "lex": lex, "KW": Array.from(KW), "builtins": builtins_2, "host": host, "fn": fn, "toJs": toJs, "fromJs": fromJs, "mkDict": mkDict, "mkTuple": mkT, "Dict": Dict, "Raise": Raise, "err": err, "lint": lintNames, "Module": Module, "PyFunc": PyFunc, "PyInst": PyInst, "PyClass": PyClass, "BFn": BFn, "Bound": Bound, "rep": rep_2, "str": str_2, "typeName": typeName, "truthy": truthy, "kwGet": kwGet, "toListSync": to_list_sync, "methodNames": {"str": Object.keys(STR), "list": Object.keys(LIST), "dict": Object.keys(DICT), "set": Object.keys(SETM)}}
if typeof(window) != "undefined":
    window.OmiRipple = OmiRipple
if typeof(module) != "undefined":
    module.exports = OmiRipple
# Omicron App Builder: the runtime. RT(project, rootElement, options) draws the nodes of an app and runs their block scripts. It is self-contained on purpose
# (no outside names), because the editor's preview and the downloaded HTML file both run exactly this function.
def RT(P, root, opt):
    use strict
    opt = opt or {}
    NODES = {}
    state = {}
    els = {}
    vars = JSON.parse(JSON.stringify(P.vars or {}))
    timers = {}
    stacks = []
    MOD = {"mlist": 1, "mgrid": 1, "mpad": 1, "maspect": 1, "msize": 1, "mpos": 1}
    MODS = {}
    def each_n_2(n):
        NODES[n.id] = n
        state[n.id] = JSON.parse(JSON.stringify(n.props or {}))
        if MOD[n.type] and n.parent:
            (MODS[n.parent] := MODS[n.parent] or []).push({"t": n.type, "p": state[n.id]})
    P.nodes.forEach(each_n_2)
    def modp(id, t):
        def find_x_2(x):
            return x.t == t
        m = (MODS[id] or []).find(find_x_2)
        return m.p if m else None
    def optNum(v):
        if v == "" or v == None:
            return None
        x = parseFloat(v)
        return x if isFinite(x) else None
    # Scale (a share of the parent) plus Offset (pixels): "50% + 20px"
    def dim(s, o):
        s = Math.round(num(s) * 10000) / 100
        o = num(o)
        return "calc(" + s + "% + " + o + "px)" if s else o + "px"
    def dpos(s, o, lo, hi):
        x = dim(s, o)
        if lo != None and hi != None:
            x = "clamp(" + lo + "px, " + x + ", " + hi + "px)"
        elif lo != None:
            x = "max(" + lo + "px, " + x + ")"
        elif hi != None:
            x = "min(" + hi + "px, " + x + ")"
        return x
    # how a container places its children: free (Scale + Offset), or flow (a row/column), or grid. A ListLayout or GridLayout inside it wins; old projects have no "free" so they flow like before.
    def arrange(id):
        p = state[id] or {}
        g = modp(id, "mgrid")
        l = modp(id, "mlist")
        if g:
            return {"mode": "grid", "m": g}
        if l:
            return {"mode": "flow", "dir": l.dir, "gap": l.gap, "align": l.align, "justify": l.justify}
        if p.free == True:
            return {"mode": "free"}
        return {"mode": "flow", "dir": p.dir, "gap": p.gap, "align": p.align, "justify": p.justify}
    alive = True
    sigVal = None
    def find_n(n):
        return n.type == "screen"
    ROOT = P.nodes.find(find_n) or P.nodes[0]
    # Values: numbers, text, true/false (1 = true, 0 = false, and back), lists, and Offset Values ({ __ofs, s: scale 0..1, o: pixels }).
    def isOfs(v):
        return not not v and typeof(v) == "object" and v.__ofs == True
    def mkOfs(s, o):
        return {"__ofs": True, "s": s or 0, "o": o or 0}
    def num(v):
        if v == True:
            return 1
        if v == None or v == False:
            return 0
        if isOfs(v):
            return v.o
        if Array.isArray(v):
            return v.length
        if typeof(v) == "string":
            t = v.trim().toLowerCase()
            if t == "true":
                return 1
            if t == "false":
                return 0
        x = parseFloat(v)
        return x if isFinite(x) else 0
    def bool(v):
        if v == None:
            return False
        if typeof(v) == "boolean":
            return v
        if typeof(v) == "number":
            return v != 0 and not isNaN(v)
        if Array.isArray(v):
            return v.length > 0
        if isOfs(v):
            return not not (v.s or v.o)
        t = String(v).trim().toLowerCase()
        return not (t == "" or t == "0" or t == "false")
    def txt(v):
        return "" if v == None else (v.map(txt).join(", ") if Array.isArray(v) else (Math.round(v.s * 10000) / 100 + "% + " + v.o + "px" if isOfs(v) else String(v)))
    def asOfs(v):
        return {"xs": v.s, "xo": v.o} if isOfs(v) else {"xs": 0, "xo": num(v)}
    def idOf(ref, owner):
        return owner if ref == "this" or ref == None else ref
    # ---------- drawing ----------
    def mk(tag, cls):
        e = document.createElement(tag)
        if cls:
            e.className = cls
        return e
    # ---------- real HTML elements (heading, paragraph, link, list, table, image, video, audio, embed, select, textarea, radio, progress, divider, code) ----------
    HTMLT = {"heading": 1, "paragraph": 1, "link": 1, "list": 1, "table": 1, "codeblock": 1, "himage": 1, "video": 1, "audio": 1, "embed": 1, "htmlblock": 1, "divider": 1, "progress": 1, "select": 1, "textarea": 1, "radio": 1}
    URL_OK = regex(r"^(https?:\/\/|mailto:|tel:|#)", "i")
    HTTPS = regex(r"^https?:\/\/", "i")
    IMG_OK = regex(r"^(https?:\/\/|data:image\/(png|jpe?g|gif|webp|svg\+xml)[;,])", "i")
    TAGS = " a abbr b blockquote br code dd del details div dl dt em h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strong sub summary sup table tbody td tfoot th thead tr u ul "
    DROP = " script style iframe object embed noscript template svg math link meta base form input button select textarea option audio video "
    # a safe copy of some HTML: only these tags, only these attributes, only safe web addresses (so a shared app can never run code through an HTML block)
    def cleanInto(src, into):
        doc = DOMParser().parseFromString("<!doctype html><body>" + src, "text/html")
        def walk(from_, to):
            def each_c(c):
                if c.nodeType == 3:
                    to.appendChild(document.createTextNode(c.nodeValue))
                    return
                if c.nodeType != 1:
                    return
                tag = c.tagName.toLowerCase()
                if DROP.indexOf(" " + tag + " ") >= 0:
                    return
                if TAGS.indexOf(" " + tag + " ") < 0:
                    walk(c, to)
                    return
                ne = document.createElement(tag)
                if tag == "a":
                    h = c.getAttribute("href") or ""
                    if URL_OK.test(h.trim()):
                        ne.setAttribute("href", h.trim())
                        if HTTPS.test(h.trim()):
                            ne.target = "_blank"
                            ne.rel = "noopener noreferrer"
                if tag == "img":
                    s = c.getAttribute("src") or ""
                    if IMG_OK.test(s.trim()):
                        ne.setAttribute("src", s.trim())
                    ne.alt = c.getAttribute("alt") or ""
                    def each_k_14(k):
                        v = parseInt(c.getAttribute(k), 10)
                        if v > 0 and v < 4000:
                            ne.setAttribute(k, v)
                    ["width", "height"].forEach(each_k_14)
                if tag == "td" or tag == "th":
                    def each_k_15(k):
                        v = parseInt(c.getAttribute(k), 10)
                        if v > 0 and v < 100:
                            ne.setAttribute(k, v)
                    ["colspan", "rowspan"].forEach(each_k_15)
                if c.getAttribute("title"):
                    ne.title = c.getAttribute("title")
                walk(c, ne)
                to.appendChild(ne)
            Array.from(from_.childNodes).forEach(each_c)
        walk(doc.body, into)
    def lines(v):
        def keep_l(l):
            return l.trim() != ""
        return txt(v).split(regex(r"\r?\n", "")).filter(keep_l)
    def csvRows(v):
        def keep_l_2(l):
            return l.trim() != ""
        def map_l_5(l):
            out = []
            cur = ""
            q = False
            cfor let i = 0; i < l.length; i += 1:
                c = l[i]
                if q:
                    if c == "\"" and l[i + 1] == "\"":
                        cur += "\""
                        i += 1
                    elif c == "\"":
                        q = False
                    else:
                        cur += c
                elif c == "\"":
                    q = True
                elif c == ",":
                    out.push(cur)
                    cur = ""
                else:
                    cur += c
            out.push(cur)
            return out
        return txt(v).split(regex(r"\r?\n", "")).filter(keep_l_2).map(map_l_5)
    def buildHtml(n):
        t = n.type
        p = state[n.id] or {}
        let e
        def ck():
            return emit(n.id, "clicked")
        if t == "heading":
            e = mk("h" + Math.min(6, Math.max(1, Math.floor(num(p.level)) or 1)), "rt-h")
            e.addEventListener("click", ck)
        elif t == "paragraph":
            e = mk("p", "rt-p")
            e.addEventListener("click", ck)
        elif t == "link":
            e = mk("a", "rt-a")
            def on_click():
                return emit(n.id, "clicked")
            e.addEventListener("click", on_click)
        elif t == "list":
            e = mk("ol" if p.ordered else "ul", "rt-list")
            e.addEventListener("click", ck)
        elif t == "table":
            e = mk("table", "rt-table")
        elif t == "codeblock":
            e = mk("pre", "rt-code")
        elif t == "himage":
            e = mk("img", "rt-img")
            e.addEventListener("click", ck)
        elif t == "video":
            e = mk("video", "rt-media")
        elif t == "audio":
            e = mk("audio", "rt-media")
        elif t == "embed":
            e = mk("iframe", "rt-embed")
            e.setAttribute("sandbox", "allow-scripts allow-forms allow-popups allow-presentation")
            e.setAttribute("referrerpolicy", "no-referrer")
            e.loading = "lazy"
        elif t == "htmlblock":
            e = mk("div", "rt-htmlblock")
        elif t == "divider":
            e = mk("hr", "rt-hr")
        elif t == "progress":
            e = mk("progress", "rt-progress")
        elif t == "select":
            e = mk("select", "rt-select")
            def on_change():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("change", on_change)
        elif t == "textarea":
            e = mk("textarea", "rt-textarea")
            def on_input():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("input", on_input)
        elif t == "radio":
            e = mk("div", "rt-radio")
        return e
    def paintHtml(id, n, p, e):
        t = n.type
        col = p.color or ""
        if t == "heading":
            lv = Math.min(6, Math.max(1, Math.floor(num(p.level)) or 1))
            if e.tagName.toLowerCase() != "h" + lv:
                const ne = buildHtml(n)
                e.replaceWith(ne)
                els[id] = ne
                ne.dataset.nid = id
                e = ne
            e.textContent = txt(p.text)
            e.style.color = col
            e.style.textAlign = p.align or "left"
        elif t == "paragraph":
            e.textContent = txt(p.text)
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
            e.style.textAlign = p.align or "left"
        elif t == "link":
            e.textContent = txt(p.text)
            h = txt(p.href).trim()
            if URL_OK.test(h):
                e.setAttribute("href", h)
                if p.newtab != False and HTTPS.test(h):
                    e.target = "_blank"
                    e.rel = "noopener noreferrer"
                else:
                    e.removeAttribute("target")
            else:
                e.removeAttribute("href")
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
        elif t == "list":
            want = "OL" if p.ordered else "UL"
            if e.tagName != want:
                const ne = buildHtml(n)
                e.replaceWith(ne)
                els[id] = ne
                ne.dataset.nid = id
                e = ne
            e.textContent = ""
            def each_l(l):
                li = mk("li")
                li.textContent = l
                e.appendChild(li)
            lines(p.items).forEach(each_l)
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
        elif t == "table":
            rows = csvRows(p.data)
            e.textContent = ""
            def each_r(r, i):
                hd = p.header != False and i == 0
                tr = mk("tr")
                if p.striped != False and not hd and i % 2 == 0:
                    tr.className = "alt"
                def each_c_2(c):
                    cell = mk("th" if hd else "td")
                    cell.textContent = c
                    tr.appendChild(cell)
                r.forEach(each_c_2)
                sec = e.tHead or e.createTHead() if hd else e.tBodies[0] or e.appendChild(mk("tbody"))
                sec.appendChild(tr)
            rows.forEach(each_r)
            e.style.fontSize = num(p.size or 15) + "px"
            e.style.color = col
        elif t == "codeblock":
            e.textContent = ""
            c = mk("code")
            c.textContent = txt(p.text)
            e.appendChild(c)
            e.style.fontSize = num(p.size or 14) + "px"
            e.style.color = col
            e.style.background = p.bg or ""
        elif t == "himage":
            const u = txt(p.src).trim()
            if IMG_OK.test(u):
                e.setAttribute("src", u)
            else:
                e.removeAttribute("src")
            e.alt = txt(p.alt)
            e.style.objectFit = p.fit or "contain"
            e.style.borderRadius = num(p.radius) + "px"
        elif t == "video" or t == "audio":
            const u = txt(p.src).trim()
            if HTTPS.test(u):
                if e.getAttribute("src") != u:
                    e.setAttribute("src", u)
            else:
                e.removeAttribute("src")
            e.controls = p.controls != False
            e.loop = not not p.loop
            if t == "video":
                e.muted = not not p.muted
        elif t == "embed":
            const u = txt(p.src).trim()
            if HTTPS.test(u):
                if e.getAttribute("src") != u and not opt.design:
                    e.setAttribute("src", u)
            else:
                e.removeAttribute("src")
            e.title = txt(p.title)
        elif t == "htmlblock":
            e.textContent = ""
            cleanInto(txt(p.html), e)
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
        elif t == "divider":
            e.style.borderColor = col
            e.style.background = col
        elif t == "progress":
            e.max = Math.max(1, num(100 if p.max == None else p.max))
            e.value = Math.max(0, num(p.value))
        elif t == "select":
            const is_ = String(p.istyle).replace(regex(r"[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-select" + (" rt-is-" + is_ if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            const opts = lines(p.options)
            e.textContent = ""
            def each_o(o):
                bar = o.indexOf("|")
                op = mk("option")
                op.textContent = o.slice(0, bar) if bar >= 0 else o
                op.value = o.slice(bar + 1) if bar >= 0 else o
                e.appendChild(op)
            opts.forEach(each_o)
            e.value = txt(p.value)
        elif t == "textarea":
            const is_ = String(p.istyle).replace(regex(r"[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-textarea" + (" rt-is-" + is_ if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            e.placeholder = txt(p.placeholder)
            if e.value != txt(p.value):
                e.value = txt(p.value)
        elif t == "radio":
            const opts = lines(p.options)
            cur = txt(p.value)
            e.textContent = ""
            def each_o_2(o):
                lab = mk("label")
                r = mk("input")
                r.type = "radio"
                r.name = "omi-r-" + id
                r.value = o
                r.checked = o == cur
                def on_change_2():
                    state[id].value = o
                    emit(id, "changed", o)
                r.addEventListener("change", on_change_2)
                sp = mk("span")
                sp.textContent = o
                lab.append(r, sp)
                e.appendChild(lab)
            opts.forEach(each_o_2)
            e.style.color = col
        return e
    def build(n, parentEl):
        let e
        t = n.type
        if t == "screen" or t == "box" or t == "scroll":
            e = mk("div", "rt-box")
        elif t == "label":
            e = mk("div", "rt-label")
        elif t == "button":
            e = mk("button", "rt-button")
            e.type = "button"
            def on_click_2():
                return emit(n.id, "clicked")
            e.addEventListener("click", on_click_2)
        elif t == "input":
            e = mk("input", "rt-input")
            def on_input_2():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("input", on_input_2)
            def on_keydown(k):
                if k.key == "Enter":
                    emit(n.id, "submitted", e.value)
            e.addEventListener("keydown", on_keydown)
        elif t == "checkbox":
            e = mk("label", "rt-check")
            c = mk("input")
            c.type = "checkbox"
            s = mk("span")
            e.append(c, s)
            def on_change_3():
                state[n.id].checked = c.checked
                emit(n.id, "toggled", c.checked)
            c.addEventListener("change", on_change_3)
        elif t == "slider":
            e = mk("input", "rt-slider")
            e.type = "range"
            def on_input_3():
                state[n.id].value = num(e.value)
                emit(n.id, "changed", num(e.value))
            e.addEventListener("input", on_input_3)
        elif t == "picture":
            e = mk("div", "rt-picture")
        elif HTMLT[t]:
            e = buildHtml(n)
        else:
            e = None
        # a timer or a Suave script is not drawn
        els[n.id] = e
        if e:
            e.dataset.nid = n.id
            (parentEl or root).appendChild(e)
        return e
    def place(n, e, p):
        pa = arrange(n.parent) if n.parent and NODES[n.parent] else {"mode": "flow"}
        free = pa.mode == "free"
        sz = p.dim
        ps = p.pos or {}
        an = p.anchor or {"x": 0, "y": 0}
        rot = num(p.rot)
        e.style.position = "absolute" if free else ""
        if sz:
            e.style.width = dim(sz.xs, sz.xo)
            e.style.height = dim(sz.ys, sz.yo)
            e.style.flexShrink = "0"
        elif free:
            e.style.width = "auto"
            e.style.height = "auto"
        asp = modp(n.id, "maspect")
        if asp and num(asp.ratio) > 0:
            e.style.aspectRatio = String(num(asp.ratio))
            if sz:
                e.style.height = "auto"
        sc = modp(n.id, "msize")
        if sc:
            e.style.minWidth = num(sc.minW) + "px" if num(sc.minW) > 0 else ""
            e.style.minHeight = num(sc.minH) + "px" if num(sc.minH) > 0 else ""
            e.style.maxWidth = num(sc.maxW) + "px" if num(sc.maxW) > 0 else ""
            e.style.maxHeight = num(sc.maxH) + "px" if num(sc.maxH) > 0 else ""
        pc = modp(n.id, "mpos") or {}
        if free:
            e.style.left = dpos(ps.xs, ps.xo, optNum(pc.minX), optNum(pc.maxX))
            e.style.top = dpos(ps.ys, ps.yo, optNum(pc.minY), optNum(pc.maxY))
        else:
            e.style.left = ""
            e.style.top = ""
        tf = []
        if free and (an.x or an.y):
            tf.push("translate(" + -an.x * 100 + "%, " + -an.y * 100 + "%)")
        if rot:
            tf.push("rotate(" + rot + "deg)")
        e.style.transform = tf.join(" ")
        e.style.transformOrigin = an.x * 100 + "% " + an.y * 100 + "%" if free else ""
        e.style.opacity = "" if p.opacity == None or p.opacity == "" else Math.max(0, Math.min(1, num(p.opacity)))
    AL = {"start": "flex-start", "end": "flex-end", "stretch": "stretch", "center": "center"}
    def paint(id):
        n = NODES[id]
        p = state[id]
        e = els[id]
        if not e:
            return
        e.style.display = ""
        t = n.type
        if t == "screen" or t == "box" or t == "scroll":
            a = arrange(id)
            pd = modp(id, "mpad")
            fs = String(p.fstyle).replace(regex(r"[^a-z0-9-]", "g"), "") if p.fstyle else ""
            e.className = "rt-box" + (" rt-fs-" + fs if fs else "")
            if fs:
                e.style.setProperty("--ac", p.accent or "#4c97ff")
            else:
                e.style.removeProperty("--ac")
            e.style.position = "relative"
            e.style.background = "" if fs else p.bg or "transparent"
            e.style.borderRadius = "" if fs and not num(p.radius) else num(p.radius) + "px"
            e.style.overflow = "auto" if t == "scroll" else ("hidden" if t == "screen" and a.mode == "free" else "")
            e.style.padding = num(pd.top) + "px " + num(pd.right) + "px " + num(pd.bottom) + "px " + num(pd.left) + "px" if pd else ("0" if a.mode == "free" else num(p.padding) + "px")
            if a.mode == "free":
                e.style.display = "block"
                e.style.gap = ""
                e.style.alignItems = ""
                e.style.justifyContent = ""
            elif a.mode == "grid":
                e.style.display = "grid"
                e.style.gridTemplateColumns = "repeat(" + Math.max(1, Math.floor(num(a.m.columns)) or 1) + ", minmax(0, 1fr))"
                e.style.gap = num(a.m.gap) + "px"
                e.style.alignItems = "stretch" if a.m.align == "stretch" else AL[a.m.align] or "stretch"
                e.style.justifyItems = "stretch"
                e.style.alignContent = "start"
            else:
                e.style.display = "flex"
                e.style.flexDirection = "row" if a.dir == "row" else "column"
                e.style.gap = num(a.gap) + "px"
                e.style.alignItems = AL[a.align] or "center"
                e.style.justifyContent = "center" if a.justify == "center" else ("flex-end" if a.justify == "end" else ("space-between" if a.justify == "between" else "flex-start"))
            if t == "screen":
                e.style.width = "100%"
                if a.mode == "free":
                    e.style.height = "100%"
                else:
                    e.style.minHeight = "100%"
        elif t == "label":
            ls = String(p.lstyle).replace(regex(r"[^a-z0-9-]", "g"), "") if p.lstyle else ""
            e.className = "rt-label" + (" rt-ls-" + ls if ls else "")
            if ls:
                e.style.setProperty("--ac", p.accent or "#4c97ff")
            else:
                e.style.removeProperty("--ac")
            e.style.alignItems = "flex-start" if p.align == "left" else ("flex-end" if p.align == "right" else ("stretch" if p.align == "justify" else "center"))
            # the text sits in one inner box, so the label can place it: left / center / right / justify across, top / middle / bottom down (the label needs a height for the vertical choice to show)
            w = mk("div", "rt-lt")
            w.textContent = txt(p.text)
            if p.kd and window.KdLite:
                # Dark Keydown (KdLite): the engine's styles with their see-through fades made white, so chips and gels look right on any screen color
                def then_node(node):
                    if not alive or e.firstChild != w:
                        return
                    def each_x_12(x):
                        x.style.removeProperty("color")
                        x.removeAttribute("data-kd-fix")
                    node.querySelectorAll("[data-kd-fix]").forEach(each_x_12)
                    w.textContent = ""
                    w.appendChild(node)
                def on_error_2():
                    pass
                window.KdLite.render(txt(p.text)).then(then_node).catch(on_error_2)
            e.textContent = ""
            e.appendChild(w)
            e.style.display = "flex"
            e.style.flexDirection = "column"
            e.style.justifyContent = "center" if p.valign == "middle" else ("flex-end" if p.valign == "bottom" else "flex-start")
            e.style.fontSize = num(p.size) + "px"
            e.style.color = p.color or ""
            e.style.fontWeight = 800 if p.bold else 500
            e.style.textAlign = p.align or "center"
        elif t == "button":
            e.textContent = txt(p.text)
            e.style.background = p.bg or ""
            e.style.color = p.color or ""
            e.style.borderRadius = num(p.radius) + "px"
            e.disabled = p.enabled == False
            e.style.fontSize = num(p.size or 16) + "px"
        elif t == "input":
            is_ = String(p.istyle).replace(regex(r"[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-input" + (" rt-is-" + is_ if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            ty = p.type if regex(r"^(text|password|number|email|search|url)$", "").test(p.type) else "text"
            if e.type != ty:
                e.type = ty
            e.placeholder = txt(p.placeholder)
            if e.value != txt(p.value):
                e.value = txt(p.value)
        elif t == "checkbox":
            e.lastChild.textContent = txt(p.text)
            e.firstChild.checked = not not p.checked
        elif t == "slider":
            e.min = num(p.min)
            e.max = num(100 if p.max == None else p.max)
            e.value = num(p.value)
        elif t == "picture":
            u = txt(p.src)
            if regex(r"^(https?:|data:image\/)", "i").test(u):
                e.textContent = ""
                e.style.backgroundImage = "url(\"" + u.replace(regex(r'["\\\n\r]', "g"), "") + "\")"
                e.style.backgroundSize = "contain"
                e.style.backgroundRepeat = "no-repeat"
                e.style.backgroundPosition = "center"
            else:
                e.style.backgroundImage = ""
                e.textContent = txt(p.emoji)
                e.style.fontSize = num(p.size or 64) + "px"
        elif HTMLT[t]:
            e = paintHtml(id, n, p, e)
        if t != "screen":
            place(n, e, p)
        if p.visible == False:
            e.style.display = "none"
    def needKd():
        def any_n(n):
            return n.type == "label" and (n.props or {}).kd
        if window.KdLite or window.__omiKd or not P.nodes.some(any_n):
            return
        window.__omiKd = 1
        window.__KeydownNoAuto = True
        window.KD_ENGINE_URL = "https://radii-office.com/Keydown.js?v=20261222a"
        sc = document.createElement("script")
        sc.src = "https://radii-office.com/docs/kd-dark.js?v=20261219p"
        def onload_2():
            def each_n_3(n):
                if n.type == "label":
                    paint(n.id)
            P.nodes.forEach(each_n_3)
        sc.onload = onload_2
        document.head.appendChild(sc)
    def kids(id):
        def keep_n(n):
            return n.parent == id and not MOD[n.type]
        return P.nodes.filter(keep_n)
    def buildTree(n, parentEl):
        build(n, parentEl)
        paint(n.id)
        def each_k_16(k):
            return buildTree(k, els[n.id] or parentEl)
        kids(n.id).forEach(each_k_16)
    # ---------- running scripts ----------
    def each_n_4(n):
        def each_st(st):
            if st.blocks and st.blocks[0]:
                stacks.push({"owner": n.id, "blocks": st.blocks})
        return (n.script or []).forEach(each_st)
    P.nodes.forEach(each_n_4)
    def sleep(ms):
        def fn_ok_2(ok):
            return setTimeout(ok, ms)
        return Promise(fn_ok_2)
    def listOf(name):
        if not Array.isArray(vars[name]):
            vars[name] = []
        return vars[name]
    # Sensing: keys and the mouse (a running app only; the editor's design view does not listen)
    keys = {}
    mouse = {"x": 0, "y": 0, "down": False}
    def normKey(k):
        k = String(k).trim().toLowerCase()
        return " " if k == "space" or k == "spacebar" else ("arrowup" if k == "up" else ("arrowdown" if k == "down" else ("arrowleft" if k == "left" else ("arrowright" if k == "right" else ("escape" if k == "esc" else k)))))
    unhook = []
    def hook(target, name, fn, o):
        target.addEventListener(name, fn, o)
        def push_fn():
            return target.removeEventListener(name, fn, o)
        unhook.push(push_fn)
    def ev(x, ctx):
        if x == None:
            return ""
        if x.t == "lit" or x.lit != undefined:
            return x.lit if x.lit != undefined else x.v
        switch x.t:
            case "get":
                return (state[idOf(x.node, ctx.owner)] or {})[x.prop]
            case "var":
                return vars[x.name]
            case "sig":
                return ctx.sig
            case "math":
                block:
                    const a = num(ev(x.a, ctx))
                    const b = num(ev(x.b, ctx))
                    return a + b if x.op == "+" else (a - b if x.op == "-" else (a * b if x.op == "*" else ((a / b if b else 0) if x.op == "/" else ((a % b if b else 0) if x.op == "%" else Math.pow(a, b)))))
            case "join":
                return txt(ev(x.a, ctx)) + txt(ev(x.b, ctx))
            case "rand":
                block:
                    const a = num(ev(x.a, ctx))
                    const b = num(ev(x.b, ctx))
                    lo = Math.min(a, b)
                    hi = Math.max(a, b)
                    return Math.floor(lo + Math.random() * (hi - lo + 1))
            case "round":
                return Math.round(num(ev(x.a, ctx)))
            case "cmp":
                block:
                    const a = ev(x.a, ctx)
                    const b = ev(x.b, ctx)
                    def fn_v(v):
                        return typeof(v) == "boolean" or typeof(v) == "string" and regex(r"^(true|false)$", "i").test(v.trim())
                    bl = fn_v
                    eq = bool(a) == bool(b) if bl(a) or bl(b) else txt(a) == txt(b) or isFinite(parseFloat(a)) and isFinite(parseFloat(b)) and num(a) == num(b)
                    return eq if x.op == "=" else (num(a) < num(b) if x.op == "<" else (num(a) > num(b) if x.op == ">" else (num(a) <= num(b) if x.op == "<=" else (num(a) >= num(b) if x.op == ">=" else not eq))))
            case "logic":
                return bool(ev(x.a, ctx)) and bool(ev(x.b, ctx)) if x.op == "and" else bool(ev(x.a, ctx)) or bool(ev(x.b, ctx))
            case "not":
                return not bool(ev(x.a, ctx))
            case "tonum":
                return num(ev(x.a, ctx))
            case "totext":
                return txt(ev(x.a, ctx))
            case "contains":
                return txt(ev(x.a, ctx)).toLowerCase().includes(txt(ev(x.b, ctx)).toLowerCase())
            case "ofs":
                # Offset Values
                return mkOfs(num(ev(x.a, ctx)) / 100, num(ev(x.b, ctx)))
            case "px":
                return mkOfs(0, num(ev(x.a, ctx)))
            case "pct":
                return mkOfs(num(ev(x.a, ctx)) / 100, 0)
            case "ofsget":
                block:
                    const v = ev(x.a, ctx)
                    return (Math.round(v.s * 10000) / 100 if isOfs(v) else 0) if x.part == "scale" else (v.o if isOfs(v) else num(v))
            case "keyp":
                # Sensing
                return not not keys[normKey(txt(ev(x.a, ctx)))]
            case "mdown":
                return mouse.down
            case "mousex":
                return Math.round(mouse.x)
            case "mousey":
                return Math.round(mouse.y)
            case "isvis":
                block:
                    id = idOf(x.node, ctx.owner)
                    e = els[id]
                    return (state[id] or {}).visible != False and not not e and e.offsetParent is not null
            case "dist":
                block:
                    const a = els[idOf(x.node, ctx.owner)]
                    const b = els[idOf(x.node2, ctx.owner)]
                    if not a or not b:
                        return 0
                    const p = a.getBoundingClientRect()
                    const q = b.getBoundingClientRect()
                    return Math.round(Math.hypot(p.left + p.width / 2 - q.left - q.width / 2, p.top + p.height / 2 - q.top - q.height / 2))
            case "touch":
                block:
                    const a = els[idOf(x.node, ctx.owner)]
                    const b = els[idOf(x.node2, ctx.owner)]
                    if not a or not b or a == b:
                        return False
                    const p = a.getBoundingClientRect()
                    const q = b.getBoundingClientRect()
                    return p.left < q.right and p.right > q.left and p.top < q.bottom and p.bottom > q.top
            case "scrw":
                return Math.round(root.clientWidth)
            case "scrh":
                return Math.round(root.clientHeight)
            case "lget":
                # Lists (a list lives in a variable)
                block:
                    const l = vars[x.name]
                    return ("" if l[Math.floor(num(ev(x.i, ctx))) - 1] == None else l[Math.floor(num(ev(x.i, ctx))) - 1]) if Array.isArray(l) else ""
            case "llen":
                return vars[x.name].length if Array.isArray(vars[x.name]) else 0
            case "lhas":
                block:
                    const l = vars[x.name]
                    const v = ev(x.v, ctx)
                    def any_i(i):
                        return txt(i) == txt(v)
                    return Array.isArray(l) and l.some(any_i)
            case "len":
                return txt(ev(x.a, ctx)).length
            case "pyval":
                # Suave (the Radii Office language) running inside the app
                return rpSync(txt(x.code))
            case "pycall":
                block:
                    const fn = String(x.fn or "").trim()
                    let a = ev(x.a, ctx)
                    if typeof(a) == "string" and regex(r"^\s*-?\d+(\.\d+)?\s*$", "").test(a):
                        a = parseFloat(a)
                    return rpSync(None, fn, [a])
            case "suaveval":
                return suaveEval(txt(x.code))
            case "suavecall":
                block:
                    const fn = String(x.fn or "").trim()
                    if not regex(r"^[A-Za-z_][A-Za-z0-9_]*$", "").test(fn):
                        return ""
                    let a = ev(x.a, ctx)
                    if typeof(a) == "string" and regex(r"^\s*-?\d+(\.\d+)?\s*$", "").test(a):
                        a = parseFloat(a)
                    return suaveEval(fn + "(" + ((String(a) if isFinite(a) else "0") if typeof(a) == "number" else (String(a) if typeof(a) == "boolean" else JSON.stringify(txt(a)))) + ")")
        return ""
    # position / size take two Offset Values (or plain numbers, which count as pixels): x and y, or width and height
    def setGeo(id, prop, a, b):
        p = state[id]
        if not p:
            return
        x = asOfs(a)
        y = asOfs(b)
        if prop == "position":
            p.pos = {"xs": x.xs, "xo": x.xo, "ys": y.xs, "yo": y.xo}
        else:
            p.dim = {"xs": x.xs, "xo": x.xo, "ys": y.xs, "yo": y.xo}
        paint(id)
    def setProp(id, prop, v):
        p = state[id]
        if not p:
            return
        p[prop] = v
        paint(id)
        if prop == "running" and NODES[id].type == "timer":
            timerSet(id)
    def timerSet(id):
        clearInterval(timers[id])
        del timers[id]
        p = state[id]
        if p.running:
            def every_2():
                if not alive:
                    return
                emit(id, "tick")
                if p.repeat == False:
                    p.running = False
                    timerSet(id)
            timers[id] = setInterval(every_2, Math.max(20, num(p.interval) or 1000))
    def beep(f):
        try:
            A = window.AudioContext or window.webkitAudioContext
            a = new A()
            o = a.createOscillator()
            g = a.createGain()
            o.frequency.value = num(f) or 440
            g.gain.value = 0.08
            o.connect(g)
            g.connect(a.destination)
            o.start()
            def later_4():
                o.stop()
                a.close()
            setTimeout(later_4, 180)
        except Exception as e:
            pass
    async def run(blocks, ctx):
        for b in blocks:
            if not alive or ctx.halt:
                return
            switch b.t:
                case "set":
                    block:
                        const id = idOf(b.node, ctx.owner)
                        if b.prop == "position" or b.prop == "size":
                            setGeo(id, b.prop, ev(b.v, ctx), ev(b.v2, ctx))
                        else:
                            setProp(id, b.prop, ev(b.v, ctx))
                        break
                case "change":
                    block:
                        const id = idOf(b.node, ctx.owner)
                        setProp(id, b.prop, num((state[id] or {})[b.prop]) + num(ev(b.v, ctx)))
                        break
                case "show":
                    setProp(idOf(b.node, ctx.owner), "visible", b.on != False)
                    break
                case "call":
                    block:
                        const id = idOf(b.node, ctx.owner)
                        const n = NODES[id]
                        if not n:
                            break
                        if b.method == "start":
                            setProp(id, "running", True)
                        elif b.method == "stop":
                            setProp(id, "running", False)
                        elif b.method == "clear":
                            setProp(id, "value", "")
                        elif b.method == "focus" and els[id]:
                            els[id].focus()
                        elif b.method == "click":
                            emit(id, "clicked")
                        break
                case "emit":
                    emitSignal(txt(b.name), ev(b.v, ctx))
                    break
                case "setvar":
                    vars[b.name] = ev(b.v, ctx)
                    varChanged()
                    break
                case "chgvar":
                    vars[b.name] = num(vars[b.name]) + num(ev(b.v, ctx))
                    varChanged()
                    break
                case "wait":
                    await sleep(Math.max(0, num(ev(b.v, ctx))) * 1000)
                    break
                case "repeat":
                    block:
                        const n = Math.min(10000, Math.max(0, Math.floor(num(ev(b.v, ctx)))))
                        cfor let i = 0; i < n and alive and not ctx.halt; i += 1:
                            await run(b.body or [], ctx)
                            await sleep(0)
                        break
                case "forever":
                    while alive and not ctx.halt:
                        await run(b.body or [], ctx)
                        await sleep(16)
                    break
                case "if":
                    if bool(ev(b.cond, ctx)):
                        await run(b.body or [], ctx)
                    else:
                        await run(b.els or [], ctx)
                    break
                case "say":
                    block:
                        m = txt(ev(b.v, ctx))
                        if opt.say:
                            opt.say(m)
                        else:
                            alert(m)
                        break
                case "beep":
                    beep(ev(b.v, ctx))
                    break
                case "suavecode":
                    block:
                        r = suaveEval(txt(b.code), True)
                        if r and typeof(r.then) == "function":
                            await r
                        break
                case "pycode":
                    await rpRun(txt(b.code))
                    break
                case "until":
                    while alive and not ctx.halt and not bool(ev(b.cond, ctx)):
                        await run(b.body or [], ctx)
                        await sleep(16)
                    break
                case "waituntil":
                    while alive and not ctx.halt and not bool(ev(b.cond, ctx)):
                        await sleep(30)
                    break
                case "stopall":
                    alive = False
                    rpStop()
                    def each_f(f):
                        return f()
                    unhook.forEach(each_f)
                    def each_k_17(k):
                        return clearInterval(timers[k])
                    Object.keys(timers).forEach(each_k_17)
                    if opt.stopped:
                        opt.stopped()
                    return
                case "stop":
                    ctx.halt = True
                    return
                case "newlist":
                    vars[b.name] = []
                    varChanged()
                    break
                case "ladd":
                    listOf(b.name).push(ev(b.v, ctx))
                    varChanged()
                    break
                case "ldel":
                    block:
                        const l = listOf(b.name)
                        const i = Math.floor(num(ev(b.i, ctx))) - 1
                        if i >= 0 and i < l.length:
                            l.splice(i, 1)
                        varChanged()
                        break
                case "lset":
                    block:
                        const l = listOf(b.name)
                        const i = Math.floor(num(ev(b.i, ctx))) - 1
                        if i >= 0 and i < l.length:
                            l[i] = ev(b.v, ctx)
                        varChanged()
                        break
    def fire(pred, sig):
        def each_st_2(st):
            h = st.blocks[0]
            if pred(h, st):
                def on_error_3(e):
                    return opt.error and opt.error(e)
                run(st.blocks.slice(1), {"owner": st.owner, "sig": sig}).catch(on_error_3)
        stacks.forEach(each_st_2)
    def emit(id, event, val):
        if opt.design:
            return
        codeFire(id, event, val)
        def fire_fn_h(h, st):
            return h.t == "when" and idOf(h.node, st.owner) == id and h.event == event
        fire(fire_fn_h, val)
    def emitSignal(name, val):
        if rpSig[name] and alive:
            def each_f_2(f):
                return callRp(f, [val])
            rpSig[name].slice().forEach(each_f_2)
        def fire_fn_h_2(h):
            return h.t == "recv" and txt(h.name) == name
        fire(fire_fn_h_2, val)
    # variable watchers (the little boxes on the stage)
    watchEl = {}
    def watchers():
        def each_k_18(k):
            if not P.watch[k]:
                return
            if not watchEl[k]:
                w = mk("div", "rt-watch")
                w.style.top = 6 + Object.keys(watchEl).length * 30 + "px"
                root.appendChild(w)
                watchEl[k] = w
            watchEl[k].textContent = k + ": " + txt(vars[k])
        Object.keys(P.watch or {}).forEach(each_k_18)
    def varChanged():
        watchers()
        if opt.onVar:
            opt.onVar(vars)
    # ---------- Suave inside the app: SuaveScript nodes run at the start, and the Suave blocks run or ask for a value. Suave code can use node_get, node_set, app_emit, app_say, var_get and var_set. ----------
    def any_n_2(n):
        return n.type == "suave" or JSON.stringify(n.script or []).indexOf("\"t\":\"suave") >= 0
    usesSuave = not opt.design and P.nodes.some(any_n_2)
    SV = None
    PRELUDE = "use std.js\nlet _o = js.global(\"OmiApp\")\nfn node_get(name, prop) { js.call(_o, \"get\", name, prop) }\nfn node_set(name, prop, value) { js.call(_o, \"set\", name, prop, value); none }\nfn app_emit(name, value = none) { js.call(_o, \"emit\", name, value); none }\nfn app_say(text) { js.call(_o, \"say\", \"{text}\"); none }\nfn var_get(name) { js.call(_o, \"getvar\", name) }\nfn var_set(name, value) { js.call(_o, \"setvar\", name, value); none }\n"
    def loadSuave():
        if window.Suave and window.Suave.Suave:
            return Promise.resolve(window.Suave)
        if window.__omiSuave:
            return window.__omiSuave
        def fn_ok_3(ok, no):
            s = document.createElement("script")
            s.src = opt.suaveUrl or window.OMI_SUAVE_URL or "https://radii-office.com/omicron/apps/suave.js"
            def onload_3():
                return ok(window.Suave) if window.Suave else no(Error("Suave did not start"))
            s.onload = onload_3
            def onerror_2():
                return no(Error("Suave could not be loaded. Check your connection."))
            s.onerror = onerror_2
            document.head.appendChild(s)
        return (window.__omiSuave := Promise(fn_ok_3))
    def idByName(k):
        def find_x_3(x):
            return x.id == k
        def find_x_4(x):
            return x.name == k
        n = P.nodes.find(find_x_3) or P.nodes.find(find_x_4)
        return n.id if n else None
    def startSuave():
        def then_api(api):
            S = new api.Suave()
            SV = {"api": api, "S": S}
            def get_8(n, p):
                id = idByName(n)
                return ("" if (state[id] or {})[p] == None else state[id][p]) if id else ""
            def set_2(n, p, v):
                id = idByName(n)
                if not id:
                    raise Error("There is no node called " + n)
                setProp(id, p, v)
                return None
            def emit_2(name, v):
                emitSignal(String(name), v)
                return None
            def say_2(t):
                if opt.say:
                    opt.say(String(t))
                else:
                    alert(String(t))
                return None
            def getvar_2(n):
                return "" if vars[n] == None else vars[n]
            def setvar_2(n, v):
                vars[n] = v
                varChanged()
                return None
            window.OmiApp = {"get": get_8, "set": set_2, "emit": emit_2, "say": say_2, "getvar": getvar_2, "setvar": setvar_2}
            chain = Promise.resolve(S.run(PRELUDE, "omicron-prelude"))
            def keep_n_2(n):
                return n.type == "suave"
            def each_n_5(n):
                def then_2():
                    return S.run(String((state[n.id] or {}).code or ""), n.name or "SuaveScript")
                chain = chain.then(then_2)
            P.nodes.filter(keep_n_2).forEach(each_n_5)
            return chain
        return loadSuave().then(then_api)
    def suaveEval(src, wantPromise):
        if not SV:
            return ""
        try:
            r = SV.S.run(src, "<block>")
            if r and typeof(r.then) == "function":
                return r if wantPromise else ""
            if r == None:
                return ""
            return r if typeof(r) == "number" or typeof(r) == "string" or typeof(r) == "boolean" else SV.api.rt.show(r)
        except Exception as e:
            if opt.error:
                opt.error(Error(SV.api.formatError(e, src, False) if SV.api.formatError else String(e and e.message or e)))
            return ""
    # ---------- Ripple, the Python-like language, running inside the app ----------
    # Code units (project.code) run when the app starts. Every node is an object in the code, named like the node (Title, Button1...). Events are wired by name (def Button1_clicked():) or with Button1.on("clicked", fn).
    def keep_u(u):
        return u and regex(r"^[ \t]*[^#\s]", "m").test(String(u.code or ""))
    units = P.code.filter(keep_u) if not opt.design and Array.isArray(P.code) else []
    usesRipple = units.length > 0 and typeof(OmiRipple) == "function"
    def map_n(n):
        return n.script or []
    blockCode = not opt.design and typeof(OmiRipple) == "function" and JSON.stringify(P.nodes.map(map_n)).indexOf("\"t\":\"py") >= 0
    RP = None
    IP2 = None
    dynN = 0
    rpTimers = []
    rpH = {}
    rpSig = {}
    rpHost = {}
    rpName = {}
    rpKey = []
    EVENTS = ["clicked", "changed", "submitted", "toggled", "tick"]
    HIDDEN = {"pos": 1, "dim": 1, "anchor": 1, "free": 1}
    PYKW = "False None True and as assert async await break class continue def del elif else except finally for from global if import in is lambda nonlocal not or pass raise return try while with yield".split(" ")
    def ident(name):
        s = String(name or "Node").replace(regex(r"[^A-Za-z0-9_]", "g"), "_")
        if regex(r"^[0-9]", "").test(s):
            s = "_" + s
        if PYKW.includes(s):
            s += "_"
        return s
    def lev(a, b):
        d = []
        cfor let i = 0; i <= a.length; i += 1:
            d[i] = [i]
        cfor let j = 1; j <= b.length; j += 1:
            d[0][j] = j
        cfor let i = 1; i <= a.length; i += 1:
            cfor let j = 1; j <= b.length; j += 1:
                d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (0 if a[i - 1] == b[j - 1] else 1))
        return d[a.length][b.length]
    def didYouMean(w, list):
        best = None
        bd = 99
        def each_x_13(x):
            d = lev(w.toLowerCase(), x.toLowerCase())
            if d < bd:
                bd = d
                best = x
        list.forEach(each_x_13)
        return ". Did you mean '" + best + "'?" if best and bd <= Math.max(2, Math.floor(w.length / 3)) else ""
    def plain(v):
        return RP.str(v) if v is not null and typeof(v) == "object" and not Array.isArray(v) else ("" if v == undefined else v)
    def faultBox(info):
        console.error(info.text)
        if opt.design:
            return
        b = document.getElementById("omi-fault")
        if not b:
            b = document.createElement("pre")
            b.id = "omi-fault"
            b.style.cssText = "position:fixed;left:8px;right:8px;bottom:8px;max-height:40%;overflow:auto;margin:0;padding:10px 12px;border-radius:10px;background:#3b0d12;color:#fecaca;font:12px/1.5 ui-monospace,Menlo,monospace;z-index:99999;white-space:pre-wrap;box-shadow:0 6px 24px rgba(0,0,0,.35)"
            b.title = "Click to close"
            def onclick_2():
                return b.remove()
            b.onclick = onclick_2
            document.body.appendChild(b)
        b.textContent = info.text + "\n\n(click to close)"
    def faultInfo(i):
        if not i:
            return
        if opt.fault:
            opt.fault(i)
        elif opt.error:
            opt.error(Error(i.text))
        else:
            faultBox(i)
    def reportRp(e):
        if not IP2:
            return
        faultInfo(IP2.formatError(e))
    def argCount(f):
        g = f.fn if isinstance(f, RP.Bound) else f
        ps = g.params or []
        def any_p_5(p):
            return p.star == "*"
        def keep_p_2(p):
            return not p.star and not p.kwonly
        return 99 if ps.some(any_p_5) else Math.max(0, ps.filter(keep_p_2).length - (1 if isinstance(f, RP.Bound) else 0))
    def callRp(f, args):
        if not IP2 or not alive:
            return
        IP2.fire(f, args.slice(0, argCount(f)))
    def codeFire(id, event, val):
        l = rpH[id + ":" + event]
        if l and alive:
            def each_f_3(f):
                return callRp(f, [] if event == "clicked" or event == "tick" else [val])
            l.slice().forEach(each_f_3)
    def addHandler(id, event, f):
        if not EVENTS.includes(event):
            raise RP.err("ValueError", "'" + event + "' is not an event" + didYouMean(event, EVENTS) + " (events: " + EVENTS.join(", ") + ")")
        if not (isinstance(f, RP.PyFunc) or isinstance(f, RP.Bound)):
            raise RP.err("TypeError", "on() needs a function")
        (rpH[id + ":" + event] := rpH[id + ":" + event] or []).push(f)
    def uniqueNm(b):
        i = 1
        n = b
        def any_x_2(x):
            return x.name == n
        while P.nodes.some(any_x_2):
            i += 1
            n = b + i
        return n
    def kidsHosts(id):
        def map_k_3(k):
            return nodeHost(k.id)
        return kids(id).map(map_k_3)
    def propNames(id):
        def keep_k(k):
            return not HIDDEN[k]
        return Object.keys(state[id] or {}).filter(keep_k).concat(["x", "y", "width", "height"])
    def geoGet(id, k):
        p = state[id]
        e = els[id]
        if k == "x":
            return p.pos.xo or 0 if p.pos else (e.offsetLeft if e else 0)
        if k == "y":
            return p.pos.yo or 0 if p.pos else (e.offsetTop if e else 0)
        if k == "width":
            return p.dim.xo or 0 if p.dim else (e.offsetWidth if e else 0)
        return p.dim.yo or 0 if p.dim else (e.offsetHeight if e else 0)
    def geoSet(id, k, v):
        p = state[id]
        e = els[id]
        x = num(v)
        if k == "x" or k == "y":
            p.pos = p.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
            p.pos["xo" if k == "x" else "yo"] = x
            if not p.anchor:
                p.anchor = {"x": 0, "y": 0}
        else:
            p.dim = p.dim or {"xs": 0, "xo": e.offsetWidth if e else 100, "ys": 0, "yo": e.offsetHeight if e else 40}
            p.dim["xo" if k == "width" else "yo"] = x
        paint(id)
    def nodeHost(id):
        if rpHost[id]:
            return rpHost[id]
        n = NODES[id]
        def S():
            return state[id]
        def fnm(name, f):
            return RP.fn(name, f)
        def fnm_fn():
            emit(id, "clicked")
            return None
        def fnm_fn_2():
            if els[id] and els[id].focus:
                els[id].focus()
            return None
        def fnm_fn_3():
            setProp(id, "value", "")
            return None
        def fnm_fn_4():
            setProp(id, "running", True)
            return None
        def fnm_fn_5():
            setProp(id, "running", False)
            return None
        def fnm_fn_6():
            setProp(id, "visible", True)
            return None
        def fnm_fn_7():
            setProp(id, "visible", False)
            return None
        def fnm_fn_a(a):
            geoSet(id, "x", a[0])
            geoSet(id, "y", a[1])
            return None
        def fnm_fn_a_2(a):
            geoSet(id, "width", a[0])
            geoSet(id, "height", a[1])
            return None
        def fnm_fn_a_3(a):
            if a.length > 1:
                addHandler(id, a[0], a[1])
                return None
            def fn_fn_b(b):
                addHandler(id, a[0], b[0])
                return b[0]
            return RP.fn("on-decorator", fn_fn_b)
        def fnm_fn_8():
            removeNode(id)
            return None
        def fnm_fn_a_4(a, k):
            return createNode(String(a[0]), id, k)
        def fnm_fn_a_5(a):
            def find_x_5(x):
                return x.name == a[0] and not MOD[x.type]
            m = P.nodes.find(find_x_5)
            return nodeHost(m.id) if m else None
        meth = {"click": fnm("click", fnm_fn), "focus": fnm("focus", fnm_fn_2), "clear": fnm("clear", fnm_fn_3), "start": fnm("start", fnm_fn_4), "stop": fnm("stop", fnm_fn_5), "show": fnm("show", fnm_fn_6), "hide": fnm("hide", fnm_fn_7), "move": fnm("move", fnm_fn_a), "resize": fnm("resize", fnm_fn_a_2), "on": fnm("on", fnm_fn_a_3), "remove": fnm("remove", fnm_fn_8), "add": fnm("add", fnm_fn_a_4), "find": fnm("find", fnm_fn_a_5)}
        def repr_4():
            return "<" + n.type + " " + n.name + ">"
        def keys_3():
            return Object.keys(meth).concat(propNames(id), ["name", "type", "parent", "children"])
        def get_9(k):
            if meth[k]:
                return meth[k]
            if k == "name":
                return n.name
            if k == "type":
                return n.type
            if k == "parent":
                return nodeHost(n.parent) if n.parent and NODES[n.parent] else None
            if k == "children":
                return kidsHosts(id)
            if k == "x" or k == "y" or k == "width" or k == "height":
                return geoGet(id, k)
            if not HIDDEN[k] and Object.prototype.hasOwnProperty.call(S(), k):
                v = S()[k]
                return v.o if isOfs(v) else (None if v == undefined else v)
            raise RP.err("AttributeError", "'" + n.name + "' (a " + n.type + ") has no property '" + k + "'" + didYouMean(k, propNames(id).concat(Object.keys(meth))))
        def set_3(k, v):
            if k == "x" or k == "y" or k == "width" or k == "height":
                geoSet(id, k, v)
                return
            if k == "name" or k == "type" or k == "parent" or k == "children" or meth[k]:
                raise RP.err("AttributeError", "'" + k + "' cannot be changed this way")
            if not HIDDEN[k] and (Object.prototype.hasOwnProperty.call(S(), k) or k == "visible" or k == "enabled" or k == "opacity" or k == "rot"):
                setProp(id, k, None if v == undefined else v)
                return
            raise RP.err("AttributeError", "'" + n.name + "' (a " + n.type + ") has no property '" + k + "'" + didYouMean(k, propNames(id)))
        h = RP.host({"type": n.type, "repr": repr_4, "keys": keys_3, "get": get_9, "set": set_3})
        return (rpHost[id] := h)
    def regIdent(n):
        s = ident(n.name)
        i = 1
        while rpName[s] and rpName[s] != n.id:
            i += 1
            s = ident(n.name) + "_" + i
        rpName[s] = n.id
        IP2.setGlobal(s, nodeHost(n.id))
        return s
    def createNode(type, parentId, props):
        T = (P.defaults or {})[String(type).toLowerCase()]
        if not T:
            def keep_k_2(k):
                return not MOD[k]
            raise RP.err("ValueError", "unknown component type '" + type + "'. Try: " + Object.keys(P.defaults or {}).filter(keep_k_2).join(", "))
        pid = parentId if parentId and NODES[parentId] else ROOT.id
        props = Object.assign({}, props) if props else {}
        nm = String(props.name) if props.name else uniqueNm(String(type)[0].toUpperCase() + String(type).slice(1).toLowerCase())
        del props.name
        geo = {}
        def each_k_19(k):
            if props[k] != undefined:
                geo[k] = props[k]
                del props[k]
        ["x", "y", "width", "height"].forEach(each_k_19)
        def each_k_20(k):
            props[k] = RP.toJs(props[k])
        Object.keys(props).forEach(each_k_20)
        n = {"id": "r" + (++dynN), "type": String(type).toLowerCase(), "name": nm, "parent": pid, "props": Object.assign(JSON.parse(JSON.stringify(T)), props), "script": []}
        P.nodes.push(n)
        NODES[n.id] = n
        state[n.id] = JSON.parse(JSON.stringify(n.props))
        buildTree(n, els[pid])
        paint(pid)
        def each_k_21(k):
            return geoSet(n.id, k, geo[k])
        Object.keys(geo).forEach(each_k_21)
        regIdent(n)
        return nodeHost(n.id)
    def removeNode(id):
        gone = Set([id])
        more = True
        while more:
            more = False
            def each_n_6(n):
                if not gone.has(n.id) and gone.has(n.parent):
                    gone.add(n.id)
                    more = True
            P.nodes.forEach(each_n_6)
        def each_g_2(g):
            if els[g] and els[g].parentNode:
                els[g].remove()
            def each_k_22(k):
                if rpName[k] == g:
                    del rpName[k]
                    if IP2:
                        del IP2.G.v[k]
            Object.keys(rpName).forEach(each_k_22)
            del els[g]
            del rpHost[g]
            def each_k_23(k):
                if k.indexOf(g + ":") == 0:
                    del rpH[k]
            Object.keys(rpH).forEach(each_k_23)
            del NODES[g]
            del state[g]
        gone.forEach(each_g_2)
        def keep_n_3(n):
            return not gone.has(n.id)
        P.nodes = P.nodes.filter(keep_n_3)
    def storeKey(k):
        return "omiapp:" + (P.name or "app") + ":" + k
    def timerHost(stop):
        def get_10(k):
            def fn_fn_18():
                stop()
                return None
            return RP.fn("cancel", fn_fn_18) if k == "cancel" else undefined
        return RP.host({"type": "Timer", "get": get_10})
    def httpFetch(method):
        def fn_fn_a_39(a, k):
            url = String(a[0])
            if not regex(r"^https:\/\/", "i").test(url) and not regex(r"^http:\/\/(localhost|127\.0\.0\.1)", "i").test(url):
                raise RP.err("ValueError", "http only talks to https:// addresses")
            init = {"method": method.toUpperCase(), "credentials": "omit", "referrerPolicy": "no-referrer", "headers": {}}
            hd = RP.kwGet(k, "headers", None)
            if hd:
                Object.assign(init.headers, RP.toJs(hd))
            js_ = RP.kwGet(k, "json", undefined)
            dt = a[1] if a.length > 1 else RP.kwGet(k, "data", undefined)
            if js_ != undefined:
                init.body = JSON.stringify(RP.toJs(js_))
                init.headers["Content-Type"] = "application/json"
            elif dt != undefined:
                init.body = dt if typeof(dt) == "string" else JSON.stringify(RP.toJs(dt))
            def later_5():
                return ac.abort()
            ac = AbortController()
            to = setTimeout(later_5, 20000)
            init.signal = ac.signal
            def then_r(r):
                def then_t(t):
                    clearTimeout(to)
                    def repr_5():
                        return "<Response " + r.status + ">"
                    def get_11(n):
                        def fn_fn_19():
                            try:
                                return RP.fromJs(JSON.parse(t))
                            except Exception as e:
                                raise RP.err("ValueError", "the answer is not JSON")
                        return {"status": r.status, "ok": r.ok, "text": t, "url": r.url, "json": RP.fn("json", fn_fn_19)}[n]
                    return RP.host({"type": "Response", "repr": repr_5, "get": get_11})
                return r.text().then(then_t)
            def then_e_2(e):
                clearTimeout(to)
                raise RP.err("OSError", "could not reach " + url + (" (it took too long)" if e and e.name == "AbortError" else ""))
            return fetch(url, init).then(then_r, then_e_2)
        return RP.fn(method, fn_fn_a_39)
    def startRipple():
        RP = OmiRipple()
        mods = {}
        def fn_fn_a_40(a):
            def map_x_10(x):
                return RP.str(x)
            m = a.map(map_x_10).join(" ")
            if opt.say:
                opt.say(m)
            else:
                alert(m)
            return None
        sayFn = RP.fn("say", fn_fn_a_40)
        def out_2(t, kind):
            if opt.print:
                opt.print(t, kind or "out")
            else:
                console.log(t.replace(regex(r"\n$", ""), ""))
        def ask_2(p):
            return opt.ask(p) if opt.ask else Promise.resolve(window.prompt(p) or "" if window.prompt else "")
        def reduce_o(o, u):
            o[String(u.name or "unit").replace(regex(r"\.(py|rpl)$", ""), "")] = u.code
            return o
        IP2 = new RP.Interp({"out": out_2, "error": faultInfo, "ask": ask_2, "units": units.slice(1).reduce(reduce_o, {}), "modules": mods, "onPause": opt.onPause})
        # names the code can use anywhere
        def repr_6():
            return RP.str(RP.fromJs(vars))
        def get_12(k):
            def fn_fn_20():
                return Object.keys(vars)
            return RP.fn("keys", fn_fn_20) if k == "keys" else (None if vars[k] == undefined else vars[k])
        def set_4(k, v):
            vars[k] = v
            varChanged()
        def item_3(k):
            return None if vars[k] == undefined else vars[k]
        def set_item(k, v):
            vars[k] = v
            varChanged()
        def has_2(k):
            return k in vars
        def iter_2():
            return Object.keys(vars)
        def len_2():
            return Object.keys(vars).length
        varsHost = RP.host({"type": "vars", "repr": repr_6, "get": get_12, "set": set_4, "item": item_3, "setItem": set_item, "has": has_2, "iter": iter_2, "len": len_2})
        def get_13(k):
            def fn_fn_a_41(a):
                try:
                    s = localStorage.getItem(storeKey(a[0]))
                    return (a[1] if a.length > 1 else None) if s is null else RP.fromJs(JSON.parse(s))
                except Exception as e:
                    return a[1] if a.length > 1 else None
            def fn_fn_a_42(a):
                try:
                    localStorage.setItem(storeKey(a[0]), JSON.stringify(RP.toJs(a[1])))
                except Exception as e:
                    raise RP.err("OSError", "could not save (the storage is full or blocked)")
                return None
            def fn_fn_a_43(a):
                try:
                    localStorage.removeItem(storeKey(a[0]))
                except Exception as e:
                    # blocked
                    pass
                return None
            def fn_fn_21():
                o = []
                p = storeKey("")
                try:
                    cfor let i = 0; i < localStorage.length; i += 1:
                        const k = localStorage.key(i)
                        if k.indexOf(p) == 0:
                            o.push(k.slice(p.length))
                except Exception as e:
                    # blocked
                    pass
                return o
            return {"get": RP.fn("get", fn_fn_a_41), "set": RP.fn("set", fn_fn_a_42), "delete": RP.fn("delete", fn_fn_a_43), "keys": RP.fn("keys", fn_fn_21)}[k]
        storage = RP.host({"type": "storage", "get": get_13})
        def fn_fn_a_44(a):
            f = a[1]
            def later_6():
                return callRp(f, [])
            t = setTimeout(later_6, Math.max(0, num(a[0])) * 1000)
            def push_fn_2():
                return clearTimeout(t)
            rpTimers.push(push_fn_2)
            def timer_host_fn():
                return clearTimeout(t)
            return timerHost(timer_host_fn)
        after = RP.fn("after", fn_fn_a_44)
        def fn_fn_a_45(a):
            f = a[1]
            def every_3():
                return callRp(f, [])
            t = setInterval(every_3, Math.max(0.02, num(a[0])) * 1000)
            def push_fn_3():
                return clearInterval(t)
            rpTimers.push(push_fn_3)
            def timer_host_fn_2():
                return clearInterval(t)
            return timerHost(timer_host_fn_2)
        every = RP.fn("every", fn_fn_a_45)
        def fn_fn_a_46(a):
            emitSignal(String(a[0]), a[1] if a.length > 1 else None)
            return None
        emitFn = RP.fn("emit", fn_fn_a_46)
        def repr_7():
            return "<app " + (P.name or "") + ">"
        def keys_4():
            return ["say", "emit", "on", "after", "every", "vars", "storage", "node", "nodes", "create", "width", "height", "title", "stop", "beep"]
        def get_14(k):
            def fn_fn_a_47(a):
                beep(a[0] if a.length else 440)
                return None
            def fn_fn_22():
                rpStop()
                return None
            def fn_fn_a_48(a):
                def reg(name, f):
                    (rpSig[name] := rpSig[name] or []).push(f)
                if a.length > 1:
                    reg(String(a[0]), a[1])
                    return None
                def fn_fn_b_2(b):
                    reg(String(a[0]), b[0])
                    return b[0]
                return RP.fn("on-decorator", fn_fn_b_2)
            def fn_fn_a_49(a):
                def find_x_6(x):
                    return x.name == a[0] and not MOD[x.type]
                m = P.nodes.find(find_x_6)
                if not m:
                    def map_x_11(x):
                        return x.name
                    raise RP.err("ValueError", "there is no node called '" + a[0] + "'" + didYouMean(String(a[0]), P.nodes.map(map_x_11)))
                return nodeHost(m.id)
            def keep_x_10(x):
                return not MOD[x.type]
            def map_x_12(x):
                return nodeHost(x.id)
            def fn_fn_a_50(a, k):
                def find_id(id):
                    return rpHost[id] == a[1]
                return createNode(String(a[0]), Object.keys(rpHost).find(find_id) if a[1] and a[1].spec else None, k)
            return {"say": sayFn, "emit": emitFn, "after": after, "every": every, "vars": varsHost, "storage": storage, "width": root.clientWidth, "height": root.clientHeight, "title": P.name or "", "beep": RP.fn("beep", fn_fn_a_47), "stop": RP.fn("stop", fn_fn_22), "on": RP.fn("on", fn_fn_a_48), "node": RP.fn("node", fn_fn_a_49), "nodes": P.nodes.filter(keep_x_10).map(map_x_12), "create": RP.fn("create", fn_fn_a_50)}[k]
        appH = RP.host({"type": "app", "repr": repr_7, "keys": keys_4, "get": get_14})
        IP2.setGlobal("app", appH)
        IP2.setGlobal("vars", varsHost)
        IP2.setGlobal("storage", storage)
        IP2.setGlobal("say", sayFn)
        IP2.setGlobal("emit", emitFn)
        IP2.setGlobal("after", after)
        IP2.setGlobal("every", every)
        mods.http = new RP.Module("http", {"get": httpFetch("get"), "post": httpFetch("post"), "put": httpFetch("put"), "delete": httpFetch("delete")})
        IP2.setGlobal("http", mods.http)
        def keep_n_4(n):
            return not MOD[n.type]
        def each_n_7(n):
            return regIdent(n)
        P.nodes.filter(keep_n_4).forEach(each_n_7)
        if opt.debug:
            IP2.setBreakpoints(opt.debug.breakpoints or [])
        first = units[0]
        file = String(first.name or "main").replace(regex(r"\.(py|rpl)$", ""), "")
        def then_3():
            # wire the handlers named like their node: def Button1_clicked(): ..., def on_key(key): ..., def on_signal_go(value): ...
            def each_global_fn_k(k, v):
                if not isinstance(v, RP.PyFunc):
                    return
                let m
                if (m := regex(r"^(.+)_(clicked|changed|submitted|toggled|tick)$", "").exec(k)) and rpName[m[1]]:
                    addHandler(rpName[m[1]], m[2], v)
                elif k == "on_key":
                    rpKey.push(v)
                elif (m := regex(r"^on_signal_(.+)$", "").exec(k)):
                    (rpSig[m[1]] := rpSig[m[1]] or []).push(v)
            IP2.eachGlobal(each_global_fn_k)
        return IP2.runUnit(first.code, file).then(then_3)
    def rpStop():
        if IP2:
            IP2.stop()
        def each_f_4(f):
            return f()
        rpTimers.forEach(each_f_4)
        rpTimers.length = 0
    def rpRun(src):
        if not IP2:
            return Promise.resolve()
        def then_4():
            pass
        def then_e_3(e):
            return reportRp(e)
        return IP2.evalLine(src).then(then_4, then_e_3)
    def rpSync(src, fnName, args):
        if not IP2:
            return ""
        try:
            return plain(IP2.evalSync(src, fnName, args))
        except Exception as e:
            reportRp(e)
            return ""
    def startBlockCode():
        RP = OmiRipple()
        def out_3(t, k):
            if opt.print:
                opt.print(t, k or "out")
            else:
                console.log(t.replace(regex(r"\n$", ""), ""))
        IP2 = new RP.Interp({"out": out_3, "error": faultInfo})
        def keep_n_5(n):
            return not MOD[n.type]
        def each_n_8(n):
            return regIdent(n)
        P.nodes.filter(keep_n_5).forEach(each_n_8)
    # ---------- go ----------
    root.textContent = ""
    if ROOT:
        buildTree(ROOT, root)
        needKd()
        watchers()
    if not opt.design:
        def fn_e(e):
            r = root.getBoundingClientRect()
            mouse.x = e.clientX - r.left
            mouse.y = e.clientY - r.top
        rel = fn_e
        def hook_fn_e(e):
            k = e.key.toLowerCase()
            if not keys[k]:
                keys[k] = True
                def fire_fn_h_3(h):
                    return h.t == "whenkey" and normKey(txt(h.key)) == k
                fire(fire_fn_h_3, k)
                def each_f_5(f):
                    return callRp(f, [e.key])
                rpKey.forEach(each_f_5)
        hook(document, "keydown", hook_fn_e)
        def hook_fn_e_2(e):
            keys[e.key.toLowerCase()] = False
        hook(document, "keyup", hook_fn_e_2)
        hook(document, "pointermove", rel)
        def hook_fn_e_3(e):
            rel(e)
            mouse.down = True
        hook(document, "pointerdown", hook_fn_e_3)
        def hook_fn():
            mouse.down = False
        hook(document, "pointerup", hook_fn)
        sw = root.clientWidth
        sh = root.clientHeight
        def fn_7():
            if root.clientWidth != sw or root.clientHeight != sh:
                sw = root.clientWidth
                sh = root.clientHeight
                def fire_fn_h_4(h):
                    return h.t == "whenscreen"
                fire(fire_fn_h_4)
        sized = fn_7
        hook(window, "resize", sized)
        if window.ResizeObserver:
            ro = ResizeObserver(sized)
            ro.observe(root)
            def push_fn_4():
                return ro.disconnect()
            unhook.push(push_fn_4)
    def begin():
        if not alive:
            return
        def keep_n_6(n):
            return n.type == "timer"
        def each_n_9(n):
            if state[n.id].running:
                timerSet(n.id)
        P.nodes.filter(keep_n_6).forEach(each_n_9)
        def fire_fn_h_5(h):
            return h.t == "start"
        fire(fire_fn_h_5)
    def bootFail(e):
        if e and e.rpAbort:
            return
        if IP2 and IP2.formatError(e):
            reportRp(e)
        elif opt.error:
            opt.error(e)
        else:
            console.error(e)
    if not opt.design:
        boot = Promise.resolve()
        if usesSuave:
            def then_5():
                return startSuave()
            boot = boot.then(then_5)
        if usesRipple:
            def then_6():
                return startRipple()
            boot = boot.then(then_6)
        elif blockCode:
            startBlockCode()
        def then_e_4(e):
            bootFail(e)
            begin()
        boot.then(begin, then_e_4)
    def runStack(owner, blocks):
        bl = blocks.slice(1) if blocks[0] and ["start", "when", "recv"].includes(blocks[0].t) else blocks
        def on_error_4(e):
            return opt.error and opt.error(e)
        run(bl, {"owner": owner, "sig": None}).catch(on_error_4)
    def stop_2():
        alive = False
        rpStop()
        if window.OmiApp and SV:
            del window.OmiApp
        def each_f_6(f):
            return f()
        unhook.forEach(each_f_6)
        def each_k_24(k):
            return clearInterval(timers[k])
        Object.keys(timers).forEach(each_k_24)
    def vars_2():
        return vars
    def state_2():
        return state
    def ripple_2():
        return IP2
    def rp_2():
        return RP
    return {"runStack": runStack, "stop": stop_2, "vars": vars_2, "state": state_2, "els": els, "ripple": ripple_2, "rp": rp_2}
if typeof(window) != "undefined":
    window.OmiRT = RT
def fn_wlg8():
    use strict
    # ---- 00-core.js ----
    # Omicron editor, part 1: helpers, icons, the registry of component and modifier types, and the project itself.
    # A project is { name, vars, watch, nodes: [ { id, type, name, parent, props, script: [ { x, y, blocks: [] } ] } ] }.
    # Components (frames, labels, buttons...) show up in the app. Modifiers (ListLayout, Padding...) are nodes too, but they only change the object they sit inside.
    # Suave (for SuaveScript nodes and the Suave blocks) is loaded on demand from next to this file when it is served as a plain script
    try:
        if not window.OMI_SUAVE_URL and document.currentScript and document.currentScript.src:
            window.OMI_SUAVE_URL = document.currentScript.src.replace(regex(r"[^\/]*$", ""), "suave.js")
    except Exception as e:
        # inline bundle: the runtime falls back to the Radii Office address
        pass
    app = document.getElementById("app")
    def $(id):
        return document.getElementById(id)
    def el(t, c, h):
        const e = document.createElement(t)
        if c:
            e.className = c
        if h != None:
            e.innerHTML = h
        return e
    def esc(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    DW = 1280
    DH = 720
    # the design canvas: always 16:9, whatever size the editor panels are
    # ---------- icons (all drawn with strokes, one family) ----------
    ICONS = {"undo": "<path d=\"M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3\"/>", "redo": "<path d=\"m15 14 5-5-5-5M20 9H10a6 6 0 0 0 0 12h3\"/>", "play": "<path d=\"M7 4.5v15l12-7.5z\"/>", "stop": "<rect x=\"6\" y=\"6\" width=\"12\" height=\"12\" rx=\"2\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "minus": "<path d=\"M5 12h14\"/>", "search": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5\"/>", "zoomin": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M11 8.5v5M8.5 11h5\"/>", "zoomout": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M8.5 11h5\"/>", "file": "<path d=\"M6 3h8l4 4v14H6z\"/><path d=\"M14 3v4h4\"/>", "folder": "<path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>", "save": "<path d=\"M5 4h11l3 3v13H5z\"/><path d=\"M8 4v5h7V4M8 20v-6h8v6\"/>", "download": "<path d=\"M12 4v11M7 11l5 5 5-5M5 20h14\"/>", "gear": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1\"/>", "help": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17h.01\"/>", "chevR": "<path d=\"m9 6 6 6-6 6\"/>", "chevD": "<path d=\"m6 9 6 6 6-6\"/>", "chevL": "<path d=\"m15 6-6 6 6 6\"/>", "chevU": "<path d=\"m6 15 6-6 6 6\"/>", "trash": "<path d=\"M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3\"/>", "fit": "<path d=\"M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5\"/>", "magnet": "<path d=\"M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3zM6 7h4M14 7h4\"/>", "copy": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2\"/>", "design": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"M9 20h6M12 16v4\"/>", "logic": "<rect x=\"4\" y=\"3\" width=\"10\" height=\"5\" rx=\"1.5\"/><rect x=\"8\" y=\"10\" width=\"12\" height=\"5\" rx=\"1.5\"/><rect x=\"4\" y=\"17\" width=\"9\" height=\"4\" rx=\"1.5\"/>", "explorer": "<circle cx=\"12\" cy=\"5.5\" r=\"2.5\"/><circle cx=\"6\" cy=\"17\" r=\"2.5\"/><circle cx=\"18\" cy=\"17\" r=\"2.5\"/><path d=\"M12 8v3M12 11H6v3.5M12 11h6v3.5\"/>", "props": "<path d=\"M4 7h9M17 7h3M4 17h3M11 17h9\"/><circle cx=\"15\" cy=\"7\" r=\"2\"/><circle cx=\"9\" cy=\"17\" r=\"2\"/>", "frame": "<rect x=\"4\" y=\"5\" width=\"16\" height=\"14\" rx=\"2.5\"/>", "label": "<path d=\"M5 6h14M12 6v13M9 19h6\"/>", "button": "<rect x=\"3\" y=\"8\" width=\"18\" height=\"9\" rx=\"4.5\"/><path d=\"M9 12.5h6\"/>", "image": "<rect x=\"3.5\" y=\"5\" width=\"17\" height=\"14\" rx=\"2.5\"/><circle cx=\"9\" cy=\"10\" r=\"1.6\"/><path d=\"m4 17 5-4 4 3 3-2 4 3\"/>", "input": "<rect x=\"3\" y=\"7\" width=\"18\" height=\"10\" rx=\"2\"/><path d=\"M8 10v4\"/>", "checkbox": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"3\"/><path d=\"m8.5 12.5 2.5 2.5 4.5-5\"/>", "slider": "<path d=\"M3 12h18\"/><circle cx=\"14\" cy=\"12\" r=\"3\"/>", "timer": "<circle cx=\"12\" cy=\"13\" r=\"7.5\"/><path d=\"M12 9v4.5l3 1.5M9.5 3h5\"/>", "scroll": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"2.5\"/><path d=\"M17 8v6\"/>", "screen": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"12\" rx=\"2\"/><path d=\"M9 20h6M12 16v4\"/>", "mlist": "<path d=\"M4 6h16M4 12h16M4 18h16\"/>", "mgrid": "<rect x=\"4\" y=\"4\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"13\" y=\"4\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"4\" y=\"13\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"13\" y=\"13\" width=\"7\" height=\"7\" rx=\"1.2\"/>", "mpad": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"2\"/><rect x=\"8\" y=\"8\" width=\"8\" height=\"8\" rx=\"1\"/>", "maspect": "<path d=\"M3 7h18v10H3z\"/><path d=\"M7 11v2h2M17 13v-2h-2\"/>", "msize": "<path d=\"M4 5v14M20 5v14M7 12h10M10 9l-3 3 3 3M14 9l3 3-3 3\"/>", "mpos": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M12 3v4M12 17v4M3 12h4M17 12h4\"/>", "cUI": "<rect x=\"3.5\" y=\"3.5\" width=\"7.5\" height=\"9\" rx=\"1.5\"/><rect x=\"13\" y=\"3.5\" width=\"7.5\" height=\"5\" rx=\"1.5\"/><rect x=\"13\" y=\"11\" width=\"7.5\" height=\"9.5\" rx=\"1.5\"/><rect x=\"3.5\" y=\"15\" width=\"7.5\" height=\"5.5\" rx=\"1.5\"/>", "cLayout": "<rect x=\"3.5\" y=\"4\" width=\"17\" height=\"16\" rx=\"2\"/><path d=\"M3.5 10h17M10 10v10\"/>", "cMedia": "<rect x=\"3.5\" y=\"5\" width=\"17\" height=\"14\" rx=\"2.5\"/><path d=\"m10 9.5 5 2.5-5 2.5z\"/>", "cInput": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"M7.5 10v4M11 12h6\"/>", "cUtility": "<path d=\"M4 8l8-4 8 4v8l-8 4-8-4z\"/><path d=\"M4 8l8 4 8-4M12 12v8\"/>", "cModifiers": "<path d=\"M4 8h10M18 8h2M4 16h2M10 16h10\"/><circle cx=\"16\" cy=\"8\" r=\"2\"/><circle cx=\"8\" cy=\"16\" r=\"2\"/>", "cNavigation": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"m15.5 8.5-2 5-5 2 2-5z\"/>", "cGame": "<rect x=\"3\" y=\"8\" width=\"18\" height=\"9\" rx=\"4.5\"/><path d=\"M8 10.5v4M6 12.5h4M16 12h.01M18 13.5h.01\"/>", "cExtensions": "<path d=\"M9 4h4v3a2 2 0 1 1 0 4h-4v3a2 2 0 1 0 0 4H5V4z\"/><path d=\"M13 11h6v9h-6\"/>", "Events": "<path d=\"M13 3 5 13h6l-1 8 8-10h-6z\"/>", "Control": "<path d=\"M4 12a8 8 0 0 1 14-5l2 2M20 12a8 8 0 0 1-14 5l-2-2M20 4v5h-5M4 20v-5h5\"/>", "Nodes": "<path d=\"M4 8l8-4 8 4v8l-8 4-8-4z\"/><path d=\"M4 8l8 4 8-4M12 12v8\"/>", "Signals": "<path d=\"M5 12a7 7 0 0 1 14 0M8 12a4 4 0 0 1 8 0M12 12v8\"/>", "Variables": "<path d=\"M7 5c-2 3-2 11 0 14M17 5c2 3 2 11 0 14M10 9l4 6M14 9l-4 6\"/>", "Operators": "<path d=\"M8 5v8M4 9h8M14 8h6M4 19h16\"/>", "Output": "<path d=\"M4 5h16v11H9l-5 4z\"/>", "Sensing": "<path d=\"M5 3l14 8-6 2-3 6z\"/>", "Lists": "<path d=\"M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01\"/>", "eye": "<path d=\"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "panelL": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M9 4v16\"/>", "panelR": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M15 4v16\"/>", "reset": "<path d=\"M4 12a8 8 0 1 0 3-6.2M4 4v4h4\"/>", "hammer": "<path d=\"M5 19.5 12.8 11.7\"/><path d=\"M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z\"/>", "cHTML": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "Suave": "<path d=\"M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1\"/>", "cSuave": "<path d=\"M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1\"/>", "terminal": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"3\"/><path d=\"m7 9 3 3-3 3M13 15h4\"/>", "warn": "<path d=\"M12 3 2.5 20h19z\"/><path d=\"M12 10v4.5M12 17.5v.1\"/>", "bug": "<rect x=\"8\" y=\"8\" width=\"8\" height=\"12\" rx=\"4\"/><path d=\"M9 8a3 3 0 0 1 6 0M4 12h4M16 12h4M5 18l3-2M19 18l-3-2M5 6l3 2M19 6l-3 2\"/>", "stepover": "<path d=\"M4 14a8 8 0 0 1 16 0\"/><path d=\"m16 11 4 3-4 3\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "stepin": "<path d=\"M12 4v10\"/><path d=\"m8 10 4 4 4-4\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "stepout": "<path d=\"M12 14V4\"/><path d=\"m8 8 4-4 4 4\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "Code": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "heading": "<path d=\"M5 5v14M5 12h10M15 5v14\"/>", "paragraph": "<path d=\"M4 6h16M4 10h16M4 14h16M4 18h9\"/>", "link": "<path d=\"M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1\"/>", "list": "<path d=\"M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01\"/>", "table": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2\"/><path d=\"M3 10h18M9 5v14\"/>", "code": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "embed": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2.5\"/><path d=\"M3 9h18\"/>", "audio": "<path d=\"M4 10v4M8 7v10M12 4v16M16 8v8M20 11v2\"/>", "progress": "<rect x=\"3\" y=\"9\" width=\"18\" height=\"6\" rx=\"3\"/><path d=\"M6 12h6\"/>", "select": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"m14 11 2 2 2-2\"/>", "radio": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><circle cx=\"12\" cy=\"12\" r=\"3.5\"/>", "divider": "<path d=\"M4 12h16\"/>", "textarea": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M7 9h10M7 13h6\"/>", "html": "<path d=\"M7 4 4 20M17 4l3 16M10 9h6M9 15h7\"/>"}
    def ic(n):
        return "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\">" + (ICONS[n] or "") + "</svg>"
    # ---------- the registry: categories and types (extensions add to these with OmiBuilder.register) ----------
    TYPES = {}
    SCHEMA = {}
    DESIGN_CATS = [{"id": "UI", "name": "UI", "icon": "cUI"}, {"id": "Layout", "name": "Layout", "icon": "cLayout"}, {"id": "Media", "name": "Media", "icon": "cMedia"}, {"id": "Input", "name": "Input", "icon": "cInput"}, {"id": "HTML", "name": "HTML", "icon": "cHTML"}, {"id": "Navigation", "name": "Navigation", "icon": "cNavigation"}, {"id": "Game", "name": "Game", "icon": "cGame"}, {"id": "Utility", "name": "Utility", "icon": "cUtility"}, {"id": "Modifiers", "name": "Modifiers", "icon": "cModifiers", "neutral": True}, {"id": "Extensions", "name": "Extensions", "icon": "cExtensions"}]
    # def: { name, cat, group, kind: 'component' | 'modifier', icon, tip, props, fresh (props only for new ones), events, container, geo: { w, h, always }, hidden, attach: 'container' | 'geo' (modifiers), schema }
    def register(id, def_):
        TYPES[id] = def_
        SCHEMA[id] = def_.schema or []
        if def_.icon and not ICONS[def_.icon]:
            ICONS[def_.icon] = ICONS.frame
        return def_
    def registerCategory(c):
        def any_x_3(x):
            return x.id == c.id
        if not DESIGN_CATS.some(any_x_3):
            DESIGN_CATS.push(c)
        if c.icon and not ICONS[c.icon]:
            ICONS[c.icon] = ICONS.cExtensions
    def designCats():
        def keep_c(c):
            def any_k(k):
                return not TYPES[k].hidden and TYPES[k].cat == c.id
            return Object.keys(TYPES).some(any_k)
        return DESIGN_CATS.filter(keep_c)
    def isMod(n):
        return not not (n and TYPES[n.type] and TYPES[n.type].kind == "modifier")
    def isCont(n):
        return not not (n and TYPES[n.type] and TYPES[n.type].container)
    def isGeo(n):
        return not not (n and TYPES[n.type] and TYPES[n.type].geo)
    # Looks for text boxes and frames: pick one, and the accent color tints it. The ids are CSS class names in the runtime (.rt-ls-<id> and .rt-fs-<id>), so exported apps carry them. [id, name, previewOnDark]
    LABEL_STYLES = [["", "Plain"], ["heading", "Heading"], ["caption", "Caption"], ["marker", "Highlighter"], ["badge", "Badge"], ["pillline", "Pill outline"], ["underline", "Underline"], ["gradient", "Gradient text"], ["shadow", "Soft shadow"], ["neon", "Neon", 1], ["outline", "Outline text"], ["retro", "Retro shadow"], ["emboss", "Letterpress"], ["sticker", "Sticker"], ["note", "Sticky note"], ["quote", "Quote"], ["code", "Code", 1], ["glass", "Glass", 1], ["ribbon", "Ribbon"], ["gel", "Gel pill"]]
    FRAME_STYLES = [["", "Plain"], ["card", "Card"], ["glass", "Glass", 1], ["outline", "Outline"], ["dashed", "Dashed"], ["soft", "Soft tint"], ["gradient", "Gradient"], ["gel", "Gel"], ["neumorph", "Raised"], ["inset", "Pressed"], ["pop", "Pop shadow"], ["banner", "Banner"], ["stripes", "Stripes"], ["dots", "Dots"], ["grid", "Grid paper"], ["neon", "Neon", 1], ["paper", "Lined paper"], ["stack", "Card stack"], ["bubble", "Speech bubble"], ["glow", "Glow", 1], ["ticket", "Ticket"]]
    # Looks for the fields people type in (Input, Text area, Dropdown): the id is a CSS class in the runtime (.rt-is-<id>), so exported apps keep it. [id, name]
    INPUT_STYLES = [["", "Plain"], ["concrete", "Concrete"], ["glass", "Water glass"], ["pill", "Pill"], ["underline", "Underline"], ["outline", "Outline"], ["soft", "Soft tint"], ["inset", "Pressed"], ["lane", "Lane rope"], ["float", "Float"], ["neon", "Neon", 1], ["retro", "Retro"]]
    def show_2(p):
        return not not p.istyle
    ISTYLE = ["istyle", "Style", "stylepick", "Appearance", {"styles": "input"}]
    ACCENT_I = ["accent", "Accent color", "color", "Appearance", {"show": show_2}]
    LSTYLE = ["lstyle", "Style", "stylepick", "Appearance", {"styles": "label"}]
    FSTYLE = ["fstyle", "Style", "stylepick", "Appearance", {"styles": "frame"}]
    def show_3(p):
        return not not p.lstyle
    def show_4(p):
        return not not p.fstyle
    ACCENT_L = ["accent", "Accent color", "color", "Appearance", {"show": show_3}]
    ACCENT_F = ["accent", "Accent color", "color", "Appearance", {"show": show_4}]
    SIDES = [["dir", "Direction", ["column", "row"], "Layout"], ["gap", "Gap", "num", "Layout"], ["padding", "Padding", "num", "Layout"], ["align", "Align items", ["center", "start", "end", "stretch"], "Layout"], ["justify", "Justify", ["start", "center", "end", "between"], "Layout"]]
    def show_5(p, n):
        return arrangeOf(n.id) == "stack"
    stackOnly = {"show": show_5}
    def sideRows():
        def map_s(s):
            return s.concat([stackOnly])
        return SIDES.map(map_s)
    OPACITY = ["opacity", "Opacity", "num", "Appearance", {"min": 0, "max": 1, "step": 0.1, "def": 1}]
    VISIBLE = ["visible", "Visible", "bool", "Behavior"]
    register("screen", {"name": "Screen", "cat": "UI", "kind": "component", "icon": "screen", "hidden": True, "container": True, "tip": "The whole app", "props": {"bg": "#ffffff", "dir": "column", "gap": 12, "padding": 18, "align": "center", "justify": "start"}, "events": [], "schema": [["bg", "Background", "color", "Appearance"], ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows())})
    def show_6(p):
        return not p.fstyle
    register("box", {"name": "Frame", "cat": "UI", "group": "Basic", "kind": "component", "icon": "frame", "container": True, "tip": "A box that holds other objects", "geo": {"w": 260, "h": 160, "always": True}, "props": {"dir": "column", "gap": 10, "padding": 8, "bg": "", "radius": 0, "align": "center", "justify": "start", "visible": True}, "fresh": {"free": True, "bg": "#2f3b63", "radius": 10}, "events": [], "schema": [FSTYLE, ACCENT_F, ["bg", "Background", "color", "Appearance", {"show": show_6}], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], OPACITY, ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows(), [VISIBLE])})
    register("label", {"name": "Label", "cat": "UI", "group": "Basic", "kind": "component", "icon": "label", "tip": "Text on the screen", "geo": {"w": 240, "h": 44}, "props": {"text": "Hello!", "size": 22, "color": "#14161f", "bold": True, "align": "center", "kd": False, "visible": True}, "fresh": {"color": "#ffffff", "valign": "middle"}, "events": [], "schema": [["text", "Text", "area", "Appearance"], LSTYLE, ACCENT_L, ["kd", "Keydown", "bool", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], ["bold", "Bold", "bool", "Appearance"], ["align", "Text align", ["left", "center", "right", "justify"], "Appearance"], ["valign", "Vertical align", ["top", "middle", "bottom"], "Appearance"], OPACITY, VISIBLE]})
    register("button", {"name": "Button", "cat": "UI", "group": "Basic", "kind": "component", "icon": "button", "tip": "Something to press", "geo": {"w": 160, "h": 52}, "props": {"text": "Press me", "bg": "#4c97ff", "color": "#ffffff", "radius": 12, "size": 16, "enabled": True, "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["text", "Text", "text", "Appearance"], ["bg", "Background", "color", "Appearance"], ["color", "Text color", "color", "Appearance"], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], ["size", "Text size", "num", "Appearance", {"min": 1}], OPACITY, ["enabled", "Interactable", "bool", "Behavior"], VISIBLE]})
    register("picture", {"name": "Image", "cat": "Media", "group": "Pictures", "kind": "component", "icon": "image", "tip": "An emoji or a picture from a web address", "geo": {"w": 128, "h": 128, "always": True}, "props": {"emoji": "🌈", "src": "", "size": 72, "visible": True}, "events": [], "schema": [["emoji", "Emoji", "text", "Appearance"], ["src", "Picture address", "text", "Appearance"], ["size", "Emoji size", "num", "Appearance", {"min": 1}], OPACITY, VISIBLE]})
    def show_7(p):
        return not p.fstyle
    register("scroll", {"name": "ScrollingFrame", "cat": "Layout", "group": "Containers", "kind": "component", "icon": "scroll", "container": True, "tip": "A frame that scrolls when its contents are bigger", "geo": {"w": 280, "h": 220, "always": True}, "props": {"dir": "column", "gap": 8, "padding": 8, "bg": "", "radius": 0, "align": "stretch", "justify": "start", "visible": True}, "fresh": {"bg": "#2f3b63", "radius": 10}, "events": [], "schema": [FSTYLE, ACCENT_F, ["bg", "Background", "color", "Appearance", {"show": show_7}], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], OPACITY, ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows(), [VISIBLE])})
    register("input", {"name": "Input", "cat": "Input", "group": "Basic", "kind": "component", "icon": "input", "tip": "A box people type in", "geo": {"w": 260, "h": 44}, "props": {"value": "", "placeholder": "Type here...", "type": "text", "visible": True}, "events": [["changed", "changes"], ["submitted", "is submitted (Enter)"]], "schema": [ISTYLE, ACCENT_I, ["value", "Text", "text", "Appearance"], ["placeholder", "Hint", "text", "Appearance"], ["type", "Kind of text", ["text", "password", "number", "email", "search", "url"], "Behavior"], OPACITY, VISIBLE]})
    register("checkbox", {"name": "Checkbox", "cat": "Input", "group": "Basic", "kind": "component", "icon": "checkbox", "tip": "A box to tick", "geo": {"w": 180, "h": 32}, "props": {"text": "Tick me", "checked": False, "visible": True}, "events": [["toggled", "is toggled"]], "schema": [["text", "Text", "text", "Appearance"], OPACITY, ["checked", "Ticked", "bool", "Behavior"], VISIBLE]})
    register("slider", {"name": "Slider", "cat": "Input", "group": "Basic", "kind": "component", "icon": "slider", "tip": "Slide to pick a number", "geo": {"w": 240, "h": 28}, "props": {"value": 50, "min": 0, "max": 100, "visible": True}, "events": [["changed", "changes"]], "schema": [["value", "Value", "num", "Behavior"], ["min", "Min", "num", "Behavior"], ["max", "Max", "num", "Behavior"], OPACITY, VISIBLE]})
    register("timer", {"name": "Timer", "cat": "Utility", "group": "Basic", "kind": "component", "icon": "timer", "tip": "Ticks again and again (not shown in the app)", "props": {"interval": 1000, "running": False, "repeat": True}, "events": [["tick", "ticks"]], "schema": [["interval", "Every (ms)", "num", "Behavior", {"min": 20}], ["running", "Running", "bool", "Behavior"], ["repeat", "Repeat", "bool", "Behavior"]]})
    # ---- real HTML elements: headings, paragraphs, links, lists, tables, pictures, forms, media and embeds (exported apps keep the real tags) ----
    TXT_ALIGN = ["align", "Text align", ["left", "center", "right", "justify"], "Appearance"]
    register("heading", {"name": "Heading", "cat": "HTML", "group": "Text", "kind": "component", "icon": "heading", "tip": "A real <h1> to <h6> heading", "geo": {"w": 420, "h": 56}, "props": {"text": "A heading", "level": "1", "color": "#14161f", "align": "left", "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["text", "Text", "text", "Appearance"], ["level", "Level (h1 to h6)", ["1", "2", "3", "4", "5", "6"], "Appearance"], ["color", "Text color", "color", "Appearance"], TXT_ALIGN, OPACITY, VISIBLE]})
    register("paragraph", {"name": "Paragraph", "cat": "HTML", "group": "Text", "kind": "component", "icon": "paragraph", "tip": "A real <p> paragraph of text", "geo": {"w": 420, "h": 90}, "props": {"text": "Some text for people to read.", "size": 16, "color": "#14161f", "align": "left", "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["text", "Text", "area", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], TXT_ALIGN, OPACITY, VISIBLE]})
    register("link", {"name": "Link", "cat": "HTML", "group": "Text", "kind": "component", "icon": "link", "tip": "A real <a> link to a web address", "geo": {"w": 240, "h": 36}, "props": {"text": "Radii Office", "href": "https://radii-office.com", "newtab": True, "size": 16, "color": "#0b6bcb", "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["text", "Text", "text", "Appearance"], ["href", "Web address", "text", "Behavior"], ["newtab", "Open in a new tab", "bool", "Behavior"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], OPACITY, VISIBLE]})
    register("list", {"name": "List", "cat": "HTML", "group": "Text", "kind": "component", "icon": "list", "tip": "A real <ul> or <ol> list: one item per line", "geo": {"w": 300, "h": 130}, "props": {"items": "First item\nSecond item\nThird item", "ordered": False, "size": 16, "color": "#14161f", "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["items", "Items (one per line)", "area", "Appearance"], ["ordered", "Numbered", "bool", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], OPACITY, VISIBLE]})
    register("table", {"name": "Table", "cat": "HTML", "group": "Data", "kind": "component", "icon": "table", "tip": "A real <table> made from rows of comma separated values", "geo": {"w": 420, "h": 150}, "props": {"data": "Name,Score\nAda,10\nGrace,12", "header": True, "striped": True, "size": 15, "color": "#14161f", "visible": True}, "events": [], "schema": [["data", "Data (CSV: one row per line)", "area", "Appearance"], ["header", "First row is a header", "bool", "Appearance"], ["striped", "Striped rows", "bool", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], OPACITY, VISIBLE]})
    register("codeblock", {"name": "Code block", "cat": "HTML", "group": "Text", "kind": "component", "icon": "code", "tip": "A real <pre><code> block for code", "geo": {"w": 420, "h": 120}, "props": {"text": "print(\"Hello from Suave!\")", "size": 14, "color": "#e2e8f0", "bg": "#0f172a", "visible": True}, "events": [], "schema": [["text", "Code", "area", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], ["bg", "Background", "color", "Appearance"], OPACITY, VISIBLE]})
    register("himage", {"name": "HTML Image", "cat": "HTML", "group": "Media", "kind": "component", "icon": "image", "tip": "A real <img> picture from a web address", "geo": {"w": 240, "h": 160}, "props": {"src": "", "alt": "A picture", "fit": "contain", "radius": 0, "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["src", "Picture address (https)", "text", "Appearance"], ["alt", "Description (alt text)", "text", "Behavior"], ["fit", "Fit", ["contain", "cover", "fill"], "Appearance"], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], OPACITY, VISIBLE]})
    register("video", {"name": "Video", "cat": "HTML", "group": "Media", "kind": "component", "icon": "cMedia", "tip": "A real <video> player (https address)", "geo": {"w": 360, "h": 220}, "props": {"src": "", "controls": True, "loop": False, "muted": False, "visible": True}, "events": [], "schema": [["src", "Video address (https)", "text", "Appearance"], ["controls", "Show controls", "bool", "Behavior"], ["loop", "Loop", "bool", "Behavior"], ["muted", "Muted", "bool", "Behavior"], OPACITY, VISIBLE]})
    register("audio", {"name": "Audio", "cat": "HTML", "group": "Media", "kind": "component", "icon": "audio", "tip": "A real <audio> player (https address)", "geo": {"w": 320, "h": 54}, "props": {"src": "", "controls": True, "loop": False, "visible": True}, "events": [], "schema": [["src", "Sound address (https)", "text", "Appearance"], ["controls", "Show controls", "bool", "Behavior"], ["loop", "Loop", "bool", "Behavior"], OPACITY, VISIBLE]})
    register("embed", {"name": "Embed", "cat": "HTML", "group": "Media", "kind": "component", "icon": "embed", "tip": "A real <iframe> that shows another web page (locked in a sandbox)", "geo": {"w": 420, "h": 280}, "props": {"src": "", "title": "Embedded page", "visible": True}, "events": [], "schema": [["src", "Page address (https)", "text", "Appearance"], ["title", "Title", "text", "Behavior"], OPACITY, VISIBLE]})
    register("htmlblock", {"name": "HTML block", "cat": "HTML", "group": "Text", "kind": "component", "icon": "html", "tip": "Your own HTML. Safe tags only (no scripts)", "geo": {"w": 420, "h": 150}, "props": {"html": "<p>Write <b>HTML</b> here. Safe tags only.</p>", "color": "#14161f", "size": 16, "visible": True}, "events": [], "schema": [["html", "HTML", "area", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], OPACITY, VISIBLE]})
    register("divider", {"name": "Divider", "cat": "HTML", "group": "Text", "kind": "component", "icon": "divider", "tip": "A real <hr> line", "geo": {"w": 420, "h": 12}, "props": {"color": "#cbd5e1", "visible": True}, "events": [], "schema": [["color", "Color", "color", "Appearance"], OPACITY, VISIBLE]})
    register("progress", {"name": "Progress", "cat": "HTML", "group": "Form", "kind": "component", "icon": "progress", "tip": "A real <progress> bar", "geo": {"w": 280, "h": 24}, "props": {"value": 40, "max": 100, "visible": True}, "events": [], "schema": [["value", "Value", "num", "Behavior"], ["max", "Max", "num", "Behavior"], OPACITY, VISIBLE]})
    register("select", {"name": "Dropdown", "cat": "HTML", "group": "Form", "kind": "component", "icon": "select", "tip": "A real <select> menu: one choice per line (or label|value)", "geo": {"w": 240, "h": 40}, "props": {"options": "Red\nGreen\nBlue", "value": "Red", "visible": True}, "events": [["changed", "changes"]], "schema": [ISTYLE, ACCENT_I, ["options", "Choices (one per line)", "area", "Appearance"], ["value", "Chosen value", "text", "Behavior"], OPACITY, VISIBLE]})
    register("textarea", {"name": "Text area", "cat": "HTML", "group": "Form", "kind": "component", "icon": "textarea", "tip": "A real <textarea> for longer text", "geo": {"w": 320, "h": 110}, "props": {"value": "", "placeholder": "Write here...", "visible": True}, "events": [["changed", "changes"]], "schema": [ISTYLE, ACCENT_I, ["value", "Text", "area", "Appearance"], ["placeholder", "Hint", "text", "Appearance"], OPACITY, VISIBLE]})
    register("radio", {"name": "Radio group", "cat": "HTML", "group": "Form", "kind": "component", "icon": "radio", "tip": "Real radio buttons: one choice per line", "geo": {"w": 240, "h": 100}, "props": {"options": "Small\nMedium\nLarge", "value": "Medium", "color": "#14161f", "visible": True}, "events": [["changed", "changes"]], "schema": [["options", "Choices (one per line)", "area", "Appearance"], ["value", "Chosen value", "text", "Behavior"], ["color", "Text color", "color", "Appearance"], OPACITY, VISIBLE]})
    # ---- Suave: run a Suave script inside the app (it can read and change nodes, send signals and use variables) ----
    register("suave", {"name": "SuaveScript", "cat": "Utility", "group": "Code", "kind": "component", "icon": "cSuave", "tip": "Suave code that runs when the app starts (not shown in the app)", "props": {"code": "// Suave runs when the app starts.\napp_say(\"Hello from Suave!\")\n\nfn double(n) { n * 2 }"}, "events": [], "schema": [["code", "Suave code", "area", "Code"]]})
    # modifiers: they never draw anything, they change the object they are inside
    register("mlist", {"name": "ListLayout", "cat": "Modifiers", "group": "Arranging", "kind": "modifier", "icon": "mlist", "attach": "container", "tip": "Lines up the objects inside, in a row or a column", "props": {"dir": "column", "gap": 10, "align": "center", "justify": "start"}, "schema": [["dir", "Direction", ["column", "row"], "Layout"], ["gap", "Gap", "num", "Layout"], ["align", "Align items", ["center", "start", "end", "stretch"], "Layout"], ["justify", "Justify", ["start", "center", "end", "between"], "Layout"]]})
    register("mgrid", {"name": "GridLayout", "cat": "Modifiers", "group": "Arranging", "kind": "modifier", "icon": "mgrid", "attach": "container", "tip": "Puts the objects inside into equal columns", "props": {"columns": 3, "gap": 10, "align": "stretch"}, "schema": [["columns", "Columns", "num", "Layout", {"min": 1}], ["gap", "Gap", "num", "Layout"], ["align", "Align items", ["stretch", "start", "center", "end"], "Layout"]]})
    register("mpad", {"name": "Padding", "cat": "Modifiers", "group": "Spacing", "kind": "modifier", "icon": "mpad", "attach": "container", "tip": "Adds space inside the edges of the object", "props": {"top": 12, "right": 12, "bottom": 12, "left": 12}, "schema": [["top", "Top", "num", "Layout"], ["right", "Right", "num", "Layout"], ["bottom", "Bottom", "num", "Layout"], ["left", "Left", "num", "Layout"]]})
    register("maspect", {"name": "AspectRatio", "cat": "Modifiers", "group": "Limits", "kind": "modifier", "icon": "maspect", "attach": "geo", "tip": "Keeps width and height in proportion", "props": {"ratio": 1.78}, "schema": [["ratio", "Width / height", "num", "Layout", {"min": 0.05, "step": 0.1}]]})
    register("msize", {"name": "SizeConstraint", "cat": "Modifiers", "group": "Limits", "kind": "modifier", "icon": "msize", "attach": "geo", "tip": "Sets the smallest and largest size of the object", "props": {"minW": 0, "minH": 0, "maxW": 0, "maxH": 0}, "schema": [["minW", "Min width", "num", "Layout", {"min": 0}], ["minH", "Min height", "num", "Layout", {"min": 0}], ["maxW", "Max width", "num", "Layout", {"min": 0}], ["maxH", "Max height", "num", "Layout", {"min": 0}]]})
    register("mpos", {"name": "PositionConstraint", "cat": "Modifiers", "group": "Limits", "kind": "modifier", "icon": "mpos", "attach": "geo", "tip": "Keeps the object between limits (leave empty for no limit)", "props": {"minX": "", "maxX": "", "minY": "", "maxY": ""}, "schema": [["minX", "Min X", "opt", "Layout"], ["maxX", "Max X", "opt", "Layout"], ["minY", "Min Y", "opt", "Layout"], ["maxY", "Max Y", "opt", "Layout"]]})
    METHODS = {"timer": ["start", "stop"], "input": ["clear", "focus"], "button": ["click"]}
    # ---------- the project ----------
    proj = None
    sel = None
    uidN = 1
    mode = "design"
    tab = "explorer"
    hist = []
    histI = -1
    histLock = False
    closed = Set()
    # explorer rows that are folded shut
    def nodeOf(id):
        def find_n_2(n):
            return n.id == id
        return proj.nodes.find(find_n_2)
    def kidsOf(id):
        def keep_n_7(n):
            return n.parent == id
        return proj.nodes.filter(keep_n_7)
    def uniqueName(base):
        i = 1
        n = base
        def any_x_4(x):
            return x.name == n
        while proj.nodes.some(any_x_4):
            i += 1
            n = base + i
        return n
    # how the children of a container are placed: 'free' (Scale + Offset), 'stack' (the container's own row/column), 'list' or 'grid' (a modifier inside it decides)
    def arrangeOf(id):
        n = nodeOf(id)
        if not n:
            return "stack"
        ms = kidsOf(id).filter(isMod)
        def any_m(m):
            return m.type == "mgrid"
        if ms.some(any_m):
            return "grid"
        def any_m_2(m):
            return m.type == "mlist"
        if ms.some(any_m_2):
            return "list"
        return "free" if n.props.free == True else "stack"
    def own():
        n = nodeOf(sel)
        if n and isMod(n):
            n = nodeOf(n.parent)
        return (n or proj.nodes[0]).id
    # the node whose script the Logic workspace shows
    def addNode(type, parent, at):
        T = TYPES[type]
        n = {"id": "n" + (uidN++), "type": type, "name": uniqueName(T.name), "parent": parent, "props": Object.assign(clone(T.props), clone(T.fresh or {})), "script": []}
        if T.geo and parent:
            free = arrangeOf(parent) == "free"
            g = T.geo
            if free or g.always:
                n.props.dim = {"xs": 0, "xo": g.w, "ys": 0, "yo": g.h}
            if free:
                k = kidsOf(parent).filter(isGeo).length % 8
                n.props.anchor = {"x": 0.5, "y": 0.5}
                n.props.pos = {"xs": 0, "xo": Math.round(at.x), "ys": 0, "yo": Math.round(at.y)} if at else {"xs": 0.5, "xo": k * 24, "ys": 0.5, "yo": k * 24}
        proj.nodes.push(n)
        sel = n.id
        return n
    def blank():
        uidN = 1
        proj = {"name": "My app", "vars": {}, "watch": {}, "code": [], "breaks": [], "nodes": []}
        const s = {"id": "n" + (uidN++), "type": "screen", "name": "Screen", "parent": None, "props": Object.assign(clone(TYPES.screen.props), {"free": True}), "script": []}
        proj.nodes.push(s)
        sel = s.id
        return proj
    def load(p):
        proj = clone(p)
        proj.vars = proj.vars or {}
        proj.watch = proj.watch or {}
        proj.code = proj.code or []
        proj.breaks = proj.breaks or []
        def map_n_2(n):
            return parseInt(n.id.slice(1), 10) or 0
        uidN = 1 + Math.max(0, *proj.nodes.map(map_n_2))
        sel = proj.nodes[0].id
        $("pname").value = proj.name or "My app"
        hist = []
        histI = -1
        snap()
        renderAll()
    def store():
        try:
            localStorage.setItem("omicron_app_v1", JSON.stringify(proj))
        except Exception as e:
            pass
    def noCode():
        def stringify_fn_k(k, v):
            return undefined if k == "code" or k == "breaks" else v
        return JSON.stringify(proj, stringify_fn_k)
    def snap():
        if histLock:
            return
        j = noCode()
        if hist[histI] == j:
            return
        hist = hist.slice(0, histI + 1)
        hist.push(j)
        if hist.length > 80:
            hist.shift()
        histI = hist.length - 1
        undoState()
    def undoState():
        $("undo").disabled = histI <= 0
        $("redo").disabled = histI >= hist.length - 1
    def goHist(d):
        i = histI + d
        if i < 0 or i >= hist.length:
            return
        histI = i
        keepCode = proj.code
        keepBreaks = proj.breaks
        proj = JSON.parse(hist[i])
        proj.code = keepCode or []
        proj.breaks = keepBreaks or []
        if not nodeOf(sel):
            sel = proj.nodes[0].id
        store()
        undoState()
        renderAll()
    snapT = 0
    def snapSoon():
        clearTimeout(snapT)
        snapT = setTimeout(snap, 500)
    def delNode(id):
        gone = Set([id])
        more = True
        while more:
            more = False
            def each_n_10(n):
                if not gone.has(n.id) and gone.has(n.parent):
                    gone.add(n.id)
                    more = True
            proj.nodes.forEach(each_n_10)
        if gone.has(proj.nodes[0].id):
            return
        par = (nodeOf(id) or {}).parent
        def keep_n_8(n):
            return not gone.has(n.id)
        proj.nodes = proj.nodes.filter(keep_n_8)
        if gone.has(sel):
            sel = par if par and nodeOf(par) else proj.nodes[0].id
        changed()
    def moveNode(id, d):
        n = nodeOf(id)
        if not n:
            return
        def keep_x_11(x):
            return x.parent == n.parent
        sibs = proj.nodes.filter(keep_x_11)
        i = sibs.indexOf(n)
        o = sibs[i + d]
        if not o:
            return
        a = proj.nodes.indexOf(n)
        b = proj.nodes.indexOf(o)
        proj.nodes[a] = o
        proj.nodes[b] = n
        changed()
    def say(m):
        t = $("toast")
        t.textContent = m
        t.classList.add("on")
        clearTimeout(say.t)
        def later_7():
            return t.classList.remove("on")
        say.t = setTimeout(later_7, 2600)
    # ---- 01-dom.js ----
    # Omicron editor, part 2: the shell. One set of panels for both workspaces: the contents of the category bar, toolbox and middle area change with Design / Logic.
    def tbtn(id, icon, title, cls):
        return "<button class=\"tb " + (cls or "") + "\" id=\"" + id + "\" title=\"" + title + "\" aria-label=\"" + title + "\">" + ic(icon) + "</button>"
    app.className = "omi"
    app.dataset.mode = "design"
    app.innerHTML = "<header id=\"top\">" + "<a class=\"brand\" href=\"../\" title=\"Back to Omicron\"><span class=\"logo\">" + "<svg viewBox=\"0 0 24 24\"><path class=\"hn\" d=\"M5 19.5 12.8 11.7\"/><path class=\"hd\" d=\"M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z\"/></svg>" + "</span><b>Omicron</b></a><em class=\"beta\">BETA</em>" + "<button class=\"pill file\" id=\"filebtn\" aria-haspopup=\"menu\">File" + ic("chevD") + "</button>" + "<div class=\"grp\">" + tbtn("new", "file", "New project") + tbtn("open", "folder", "Open a project file") + tbtn("save", "save", "Save a project file") + "</div>" + "<div class=\"grp\">" + tbtn("undo", "undo", "Undo (Ctrl+Z)") + tbtn("redo", "redo", "Redo (Ctrl+Shift+Z)") + "</div>" + "<input id=\"pname\" class=\"pname\" value=\"My app\" spellcheck=\"false\" maxlength=\"40\" aria-label=\"Project name\">" + "<div class=\"sp\"></div>" + "<div id=\"modes\" class=\"seg\" role=\"tablist\"><button data-m=\"design\" class=\"on\" role=\"tab\">" + ic("design") + "Design</button><button data-m=\"logic\" role=\"tab\">" + ic("logic") + "Logic</button><button data-m=\"code\" role=\"tab\">" + ic("Code") + "Code</button></div>" + "<div class=\"sp\"></div>" + "<div class=\"grp\"><button class=\"tb run\" id=\"test\" title=\"Test the app (fills the window)\" aria-label=\"Test\">" + ic("play") + "<span>Test</span></button></div>" + tbtn("viewbtn", "gear", "Settings and layout", "round") + tbtn("helpbtn", "help", "Help", "round") + "</header>" + "<div id=\"main\">" + "<nav id=\"cats\" aria-label=\"Categories\"></nav>" + "<aside id=\"toolbox\" class=\"panel\"><h2 id=\"tbtitle\">Components</h2><label class=\"search\">" + ic("search") + "<input id=\"q\" placeholder=\"Search components...\" autocomplete=\"off\"></label><div id=\"tbody\"></div></aside>" + "<div class=\"split\" id=\"sp1\" title=\"Drag to resize, double click to hide\"></div>" + "<section id=\"ws\" class=\"panel\">" + "<div id=\"wsDesign\" class=\"wsp\">" + "<div id=\"dview\"><div id=\"dpan\"><div id=\"swrap\"><div id=\"stage\"><div id=\"screen\" class=\"design\"></div><div id=\"ov\"></div></div></div></div></div>" + "<div id=\"zbar\" class=\"floatbar\">" + tbtn("zout", "zoomout", "Zoom out") + tbtn("zin", "zoomin", "Zoom in") + "<span id=\"zoomv\">100%</span>" + tbtn("fitb", "fit", "Fit to window") + tbtn("snapb", "magnet", "Snap to guides") + "</div>" + "<div id=\"dinfo\"></div>" + "</div>" + "<div id=\"wsCode\" class=\"wsp\" hidden></div>" + "<div id=\"wsLogic\" class=\"wsp\" hidden>" + "<div id=\"codebar\"><div class=\"who\" id=\"who\"></div><div class=\"sp\"></div>" + tbtn("bzout", "minus", "Smaller") + "<span id=\"bzoomv\">100%</span>" + tbtn("bzin", "plus", "Bigger") + "</div>" + "<div id=\"canvas\"><div id=\"canvas-in\"></div><div class=\"empty\" id=\"empty\">Drag blocks here from the left. Blocks snap onto each other, and you can click a stack to run it in the preview!</div></div>" + "<div id=\"mini\"><div class=\"mh\"><b>Preview</b><span id=\"mst\">Not running</span><i class=\"sp\"></i>" + tbtn("mflag", "play", "Run the app here") + tbtn("mstop", "stop", "Stop") + tbtn("mtog", "chevD", "Show or hide the preview") + "</div><div id=\"mstage\"><div id=\"mscreen\"></div><div id=\"mtoast\"></div></div></div>" + "</div>" + "</section>" + "<div class=\"split\" id=\"sp2\" title=\"Drag to resize, double click to hide\"></div>" + "<aside id=\"right\" class=\"panel\"><div id=\"tabs\" role=\"tablist\"><button data-t=\"explorer\" class=\"on\" role=\"tab\">" + ic("explorer") + "Explorer</button><button data-t=\"props\" role=\"tab\">" + ic("props") + "Properties</button></div><div id=\"pane\"></div></aside>" + "</div>" + "<div id=\"testmode\" hidden><div id=\"tbar\"><b>Test mode</b><span id=\"tsize\"></span><span class=\"sp\"></span><span id=\"tnote\">Resize the window to see how your app adapts</span><button class=\"tb run stopt\" id=\"tstop\" title=\"Close test mode (Esc)\">" + ic("stop") + "<span>Close</span></button></div><div id=\"troot\"></div></div>" + "<div id=\"toast\"></div><input type=\"file\" id=\"file\" accept=\".json,.omiapp,application/json\" hidden>"
    # ---- 10-logic.js ----
    zoom = 1
    # zoom of the block canvas
    def touch():
        return store()
    # Omicron editor, part 3: the Logic workspace. The block editor is the old Scratch-style one, unchanged in how it works: blocks, snapping, scripts per node.
    # ---------- blocks ----------
    ORDER = ["Events", "Control", "Sensing", "Nodes", "Signals", "Variables", "Lists", "Operators", "Output", "Code", "Suave"]
    OPS = {"math": ["+", "-", "*", "/", "%", "^"], "cmp": ["=", "!=", "<", ">", "<=", ">="], "logic": ["and", "or"], "ofspart": ["scale", "offset"]}
    SPEC = {"start": {"k": "hat", "cat": "Events", "parts": ["when the app starts"]}, "when": {"k": "hat", "cat": "Events", "parts": ["when", {"key": "node", "kind": "node"}, {"key": "event", "kind": "event"}]}, "recv": {"k": "hat", "cat": "Signals", "parts": ["when I receive", {"key": "name", "kind": "text", "def": "go"}]}, "wait": {"k": "stack", "cat": "Control", "parts": ["wait", {"key": "v", "kind": "expr", "def": 1}, "seconds"]}, "repeat": {"k": "c", "cat": "Control", "parts": ["repeat", {"key": "v", "kind": "expr", "def": 3}]}, "forever": {"k": "c", "cat": "Control", "cap": True, "parts": ["forever"]}, "if": {"k": "c", "cat": "Control", "els": True, "parts": ["if", {"key": "cond", "kind": "bool"}, "then"]}, "waituntil": {"k": "stack", "cat": "Control", "parts": ["wait until", {"key": "cond", "kind": "bool"}]}, "until": {"k": "c", "cat": "Control", "parts": ["repeat until", {"key": "cond", "kind": "bool"}]}, "stopall": {"k": "stack", "cat": "Control", "cap": True, "parts": ["stop all"]}, "set": {"k": "stack", "cat": "Nodes", "parts": ["set", {"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}, "to", {"key": "v", "kind": "expr"}]}, "change": {"k": "stack", "cat": "Nodes", "parts": ["change", {"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}, "by", {"key": "v", "kind": "expr", "def": 1}]}, "show": {"k": "stack", "cat": "Nodes", "parts": ["show", {"key": "node", "kind": "node"}]}, "hide": {"k": "stack", "cat": "Nodes", "t": "show", "extra": {"on": False}, "parts": ["hide", {"key": "node", "kind": "node"}]}, "call": {"k": "stack", "cat": "Nodes", "parts": ["tell", {"key": "node", "kind": "node"}, "to", {"key": "method", "kind": "method"}]}, "get": {"k": "rep", "cat": "Nodes", "parts": [{"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}]}, "emit": {"k": "stack", "cat": "Signals", "parts": ["send signal", {"key": "name", "kind": "text", "def": "go"}, "with", {"key": "v", "kind": "expr"}]}, "sig": {"k": "rep", "cat": "Signals", "parts": ["signal value"]}, "setvar": {"k": "stack", "cat": "Variables", "parts": ["set", {"key": "name", "kind": "var"}, "to", {"key": "v", "kind": "expr", "def": 0}]}, "chgvar": {"k": "stack", "cat": "Variables", "parts": ["change", {"key": "name", "kind": "var"}, "by", {"key": "v", "kind": "expr", "def": 1}]}, "var": {"k": "rep", "cat": "Variables", "parts": [{"key": "name", "kind": "var"}]}, "math": {"k": "rep", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": 0}, {"key": "op", "kind": "op", "ops": "math"}, {"key": "b", "kind": "expr", "def": 0}]}, "join": {"k": "rep", "cat": "Operators", "parts": ["join", {"key": "a", "kind": "expr", "def": "Hello "}, {"key": "b", "kind": "expr", "def": "world"}]}, "rand": {"k": "rep", "cat": "Operators", "parts": ["pick random", {"key": "a", "kind": "expr", "def": 1}, "to", {"key": "b", "kind": "expr", "def": 10}]}, "round": {"k": "rep", "cat": "Operators", "parts": ["round", {"key": "a", "kind": "expr", "def": 0}]}, "len": {"k": "rep", "cat": "Operators", "parts": ["length of", {"key": "a", "kind": "expr", "def": ""}]}, "cmp": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": 0}, {"key": "op", "kind": "op", "ops": "cmp"}, {"key": "b", "kind": "expr", "def": 0}]}, "logic": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "bool"}, {"key": "op", "kind": "op", "ops": "logic"}, {"key": "b", "kind": "bool"}]}, "not": {"k": "bool", "cat": "Operators", "parts": ["not", {"key": "a", "kind": "bool"}]}, "say": {"k": "stack", "cat": "Output", "parts": ["say", {"key": "v", "kind": "expr", "def": "Hello!"}]}, "pycode": {"k": "stack", "cat": "Code", "parts": ["run code", {"key": "code", "kind": "text", "def": "print(\"Hello!\")"}]}, "pyval": {"k": "rep", "cat": "Code", "parts": ["code value", {"key": "code", "kind": "text", "def": "2 + 3"}]}, "pycall": {"k": "rep", "cat": "Code", "parts": ["call function", {"key": "fn", "kind": "text", "def": "double"}, "of", {"key": "a", "kind": "expr", "def": 21}]}, "suavecode": {"k": "stack", "cat": "Suave", "parts": ["run Suave", {"key": "code", "kind": "text", "def": "app_say(\"Hello from Suave!\")"}]}, "suaveval": {"k": "rep", "cat": "Suave", "parts": ["Suave", {"key": "code", "kind": "text", "def": "2 + 3"}]}, "suavecall": {"k": "rep", "cat": "Suave", "parts": ["Suave function", {"key": "fn", "kind": "text", "def": "double"}, "of", {"key": "a", "kind": "expr", "def": 21}]}, "whenkey": {"k": "hat", "cat": "Events", "parts": ["when key", {"key": "key", "kind": "text", "def": "space"}, "is pressed"]}, "whenscreen": {"k": "hat", "cat": "Events", "parts": ["when the screen size changes"]}, "stopthis": {"k": "stack", "cat": "Control", "cap": True, "t": "stop", "parts": ["stop this script"]}, "keyp": {"k": "bool", "cat": "Sensing", "parts": ["key", {"key": "a", "kind": "expr", "def": "space"}, "pressed?"]}, "mdown": {"k": "bool", "cat": "Sensing", "parts": ["mouse button pressed?"]}, "mousex": {"k": "rep", "cat": "Sensing", "parts": ["mouse x"]}, "mousey": {"k": "rep", "cat": "Sensing", "parts": ["mouse y"]}, "isvis": {"k": "bool", "cat": "Sensing", "parts": [{"key": "node", "kind": "node"}, "is visible?"]}, "dist": {"k": "rep", "cat": "Sensing", "parts": ["distance from", {"key": "node", "kind": "node"}, "to", {"key": "node2", "kind": "node"}]}, "touch": {"k": "bool", "cat": "Sensing", "parts": [{"key": "node", "kind": "node"}, "touching", {"key": "node2", "kind": "node"}, "?"]}, "scrw": {"k": "rep", "cat": "Sensing", "parts": ["screen width"]}, "scrh": {"k": "rep", "cat": "Sensing", "parts": ["screen height"]}, "ofs": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": ["offset", {"key": "a", "kind": "expr", "def": 50}, "% +", {"key": "b", "kind": "expr", "def": 20}, "px"]}, "px": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": [{"key": "a", "kind": "expr", "def": 100}, "px"]}, "pct": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": [{"key": "a", "kind": "expr", "def": 50}, "% of parent"]}, "ofsget": {"k": "rep", "cat": "Nodes", "col": "Offset", "parts": [{"key": "part", "kind": "op", "ops": "ofspart"}, "of", {"key": "a", "kind": "expr", "def": 0}]}, "newlist": {"k": "stack", "cat": "Lists", "parts": ["make", {"key": "name", "kind": "var"}, "an empty list"]}, "ladd": {"k": "stack", "cat": "Lists", "parts": ["add", {"key": "v", "kind": "expr", "def": "thing"}, "to list", {"key": "name", "kind": "var"}]}, "ldel": {"k": "stack", "cat": "Lists", "parts": ["delete item", {"key": "i", "kind": "expr", "def": 1}, "of list", {"key": "name", "kind": "var"}]}, "lset": {"k": "stack", "cat": "Lists", "parts": ["replace item", {"key": "i", "kind": "expr", "def": 1}, "of", {"key": "name", "kind": "var"}, "with", {"key": "v", "kind": "expr", "def": "thing"}]}, "lget": {"k": "rep", "cat": "Lists", "parts": ["item", {"key": "i", "kind": "expr", "def": 1}, "of list", {"key": "name", "kind": "var"}]}, "llen": {"k": "rep", "cat": "Lists", "parts": ["length of list", {"key": "name", "kind": "var"}]}, "lhas": {"k": "bool", "cat": "Lists", "parts": ["list", {"key": "name", "kind": "var"}, "contains", {"key": "v", "kind": "expr", "def": "thing"}, "?"]}, "contains": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": "apple pie"}, "contains", {"key": "b", "kind": "expr", "def": "pie"}, "?"]}, "tonum": {"k": "rep", "cat": "Operators", "parts": ["convert", {"key": "a", "kind": "expr", "def": "12"}, "to number"]}, "totext": {"k": "rep", "cat": "Operators", "parts": ["convert", {"key": "a", "kind": "expr", "def": 12}, "to text"]}, "beep": {"k": "stack", "cat": "Output", "parts": ["play beep", {"key": "v", "kind": "expr", "def": 440}, "Hz"]}}
    # "set position of Button to x [ ] y [ ]" and "set size ... width [ ] height [ ]": two inputs, each takes a number (pixels) or an Offset Value
    def isVirt(b):
        return b.t == "set" and (b.prop == "position" or b.prop == "size")
    def partsOf(b, sp):
        if not isVirt(b):
            return sp.parts
        if not b.v2:
            b.v2 = {"lit": 0}
        return ["set", sp.parts[1], "of", sp.parts[3], "x" if b.prop == "position" else "width", sp.parts[5], "y" if b.prop == "position" else "height", {"key": "v2", "kind": "expr"}]
    def specId(b):
        return ("hide" if b.on == False else "show") if b.t == "show" else ("stopthis" if b.t == "stop" else b.t)
    def firstVar():
        return Object.keys(proj.vars or {})[0] or ""
    def newBlock(id):
        sp = SPEC[id]
        b = Object.assign({"t": sp.t or id}, sp.extra or {})
        def each_p(p):
            if typeof(p) == "string":
                return
            if p.kind == "node":
                b[p.key] = "this"
            elif p.kind == "expr":
                b[p.key] = {"lit": "" if p.def == None else p.def}
            elif p.kind == "bool":
                b[p.key] = None
            elif p.kind == "op":
                b[p.key] = OPS[p.ops][0]
            elif p.kind == "text":
                b[p.key] = p.def or ""
            elif p.kind == "method":
                b[p.key] = "start"
            elif p.kind == "var":
                b[p.key] = firstVar()
            else:
                b[p.key] = ""
        sp.parts.forEach(each_p)
        if sp.k == "c":
            b.body = []
            if sp.els:
                b.els = []
        return b
    # ---------- drawing blocks ----------
    def nodeOptions():
        def keep_n_9(n):
            return not isMod(n)
        def map_n_3(n):
            return [n.id, n.name]
        return [["this", "this node"]].concat(proj.nodes.filter(keep_n_9).map(map_n_3))
    def typeFor(ref, owner):
        n = nodeOf(owner if ref == "this" else ref)
        return n.type if n else "label"
    def sel2(list, cur, onch, labelOf):
        const s = el("select")
        def each_v(v):
            o = el("option", "", esc(labelOf(v) if labelOf else v))
            o.value = v[0] if Array.isArray(v) else v
            if Array.isArray(v):
                o.textContent = v[1]
            s.appendChild(o)
        list.forEach(each_v)
        s.value = cur
        def on_change_4():
            return onch(s.value)
        s.addEventListener("change", on_change_4)
        return s
    def fitIn(i):
        i.style.width = Math.max(3, Math.min(18, String(i.value).length + 1.4)) + "ch"
        return i
    def renderInput(p, b, owner, redo):
        if p.kind == "node":
            def sel2_fn_v(v):
                b[p.key] = v
                redo()
                touch()
            return sel2(nodeOptions(), b[p.key], sel2_fn_v)
        if p.kind == "prop":
            def keep_x_12(x):
                return x[2] != "arrange"
            def map_x_13(x):
                return x[0]
            ty = typeFor(b.node, owner)
            const list = (SCHEMA[ty] or []).filter(keep_x_12).map(map_x_13)
            if b.t == "set" and TYPES[ty] and TYPES[ty].geo:
                list.push("position", "size")
            if not list.includes(b[p.key]):
                b[p.key] = list[0]
            def sel2_fn_v_2(v):
                b[p.key] = v
                redo()
                touch()
            return sel2(list, b[p.key], sel2_fn_v_2)
        if p.kind == "event":
            const list = TYPES[typeFor(b.node, owner)].events
            def any_x_5(x):
                return x[0] == b[p.key]
            if not list.some(any_x_5):
                b[p.key] = list[0][0] if list[0] else ""
            def sel2_fn_v_3(v):
                b[p.key] = v
                touch()
            const s = sel2(list if list.length else [["", "(no events)"]], b[p.key], sel2_fn_v_3)
            return s
        if p.kind == "method":
            const list = METHODS[typeFor(b.node, owner)] or ["click"]
            if not list.includes(b[p.key]):
                b[p.key] = list[0]
            def sel2_fn_v_4(v):
                b[p.key] = v
                touch()
            return sel2(list, b[p.key], sel2_fn_v_4)
        if p.kind == "op":
            def sel2_fn_v_5(v):
                b[p.key] = v
                touch()
            return sel2(OPS[p.ops], b[p.key], sel2_fn_v_5)
        if p.kind == "var":
            const list = Object.keys(proj.vars)
            if b[p.key] and not list.includes(b[p.key]):
                list.push(b[p.key])
            if not list.length:
                list.push("")
            def sel2_fn_v_6(v):
                b[p.key] = v
                touch()
            def sel2_fn_v_7(v):
                return v or "(make a variable)"
            return sel2(list, b[p.key], sel2_fn_v_6, sel2_fn_v_7)
        if p.kind == "text":
            const w = el("span", "slot")
            const i = el("input")
            i.value = b[p.key]
            fitIn(i)
            def on_input_4():
                b[p.key] = i.value
                fitIn(i)
                touch()
            i.addEventListener("input", on_input_4)
            w.appendChild(i)
            return w
        const w = el("span", "slot" + (" bool" if p.kind == "bool" else ""))
        def __set_2(v):
            b[p.key] = v
            redo()
            touch()
        w.__set = __set_2
        w.__kind = p.kind
        v = b[p.key]
        if v and v.t and v.t != "lit":
            def render_rep_fn_nv(nv):
                b[p.key] = nv
                redo()
                touch()
            w.appendChild(renderRep(v, owner, redo, render_rep_fn_nv))
        elif p.kind == "expr":
            const i = el("input")
            i.value = v.lit if v and v.lit != None else ""
            fitIn(i)
            def on_input_5():
                b[p.key] = {"lit": i.value}
                fitIn(i)
                touch()
            i.addEventListener("input", on_input_5)
            w.appendChild(i)
        return w
    def renderRep(x, owner, redo, setSelf):
        sp = SPEC[x.t]
        r = el("span", "rep" + (" bool" if sp.k == "bool" else "") + (" " + sp.shape if sp.shape else ""))
        r.style.setProperty("--c", "var(--c-" + (sp.col or sp.cat) + ")")
        def each_p_2(p):
            if typeof(p) == "string":
                r.appendChild(el("span", "", esc(p)))
            else:
                r.appendChild(renderInput(p, x, owner, redo))
        sp.parts.forEach(each_p_2)
        r.__rep = {"x": x, "set": setSelf}
        return r
    def renderBlock(b, list, i, owner, redo):
        id = specId(b)
        sp = SPEC[id]
        const e = el("div", "blk" + (" hat" if sp.k == "hat" else "") + (" cblk" if sp.k == "c" else "") + (" cap" if sp.cap else ""))
        e.style.setProperty("--c", "var(--c-" + (sp.col or sp.cat) + ")")
        e.__blk = {"list": list, "i": i, "b": b}
        head = el("div", "head") if sp.k == "c" else e
        def each_p_3(p):
            if typeof(p) == "string":
                head.appendChild(el("span", "", esc(p)))
            else:
                head.appendChild(renderInput(p, b, owner, redo))
        partsOf(b, sp).forEach(each_p_3)
        if sp.k == "c":
            e.appendChild(head)
            e.appendChild(renderBody(b.body, owner, redo))
            if sp.els:
                e.appendChild(el("div", "elsehead", "else"))
                e.appendChild(renderBody(b.els, owner, redo))
            e.appendChild(el("div", "foot"))
        return e
    def renderBody(arr, owner, redo):
        c = el("div", "cbody" + ("" if arr.length else " empty"))
        c.__list = arr
        def each_b(b, i):
            return c.appendChild(renderBlock(b, arr, i, owner, redo))
        arr.forEach(each_b)
        return c
    def drawScript():
        cv = $("canvas-in")
        cv.textContent = ""
        cv.style.zoom = zoom
        n = nodeOf(own())
        $("empty").style.display = "none" if n and n.script.length else ""
        $("bzoomv").textContent = Math.round(zoom * 100) + "%"
        if not n:
            return
        def each_st_3(st):
            const s = el("div", "stack")
            s.style.left = st.x + "px"
            s.style.top = st.y + "px"
            s.__stack = st
            def each_b_2(b, i):
                return s.appendChild(renderBlock(b, st.blocks, i, n.id, drawScript))
            st.blocks.forEach(each_b_2)
            cv.appendChild(s)
        n.script.forEach(each_st_3)
        $("who").innerHTML = "<i class=\"wi\">" + ic(TYPES[n.type].icon) + "</i>" + esc(n.name) + " <em>" + TYPES[n.type].name + "</em>"
    # ---------- dragging and snapping ----------
    drag = None
    press = None
    def stackOfEl(e):
        const s = e.closest(".stack")
        return s.__stack if s else None
    def on_pointerdown(e):
        if mode != "logic" or e.button != 0 or regex(r"^(INPUT|SELECT|OPTION|TEXTAREA)$", "").test(e.target.tagName) or not app.contains(e.target):
            return
        inPal = e.target.closest("#tbody")
        src = e.target.closest(".blk, .rep")
        if not src or not (inPal or e.target.closest("#canvas")):
            return
        rep = e.target.closest(".rep")
        origin = None
        if inPal:
            root = src.closest(".pal-blk")
            def find_c(c):
                return c.__pal
            first = root and [*root.children].find(find_c)
            if not first:
                return
            origin = {"pal": first.__pal, "isRep": first.classList.contains("rep"), "rect": first.getBoundingClientRect()}
        elif rep and rep.__rep:
            origin = {"rep": rep.__rep, "rect": rep.getBoundingClientRect()}
        else:
            blk = e.target.closest(".blk")
            if not blk or not blk.__blk:
                return
            origin = {"blk": blk.__blk, "rect": blk.getBoundingClientRect(), "stack": stackOfEl(blk)}
        press = {"x": e.clientX, "y": e.clientY, "origin": origin, "id": e.pointerId}
        e.preventDefault()
    document.addEventListener("pointerdown", on_pointerdown)
    def on_pointermove(e):
        if press and not drag and Math.hypot(e.clientX - press.x, e.clientY - press.y) > 4:
            startDrag(e)
        if drag:
            moveDrag(e)
    document.addEventListener("pointermove", on_pointermove)
    def on_pointerup(e):
        if drag:
            endDrag(e)
            press = None
            return
        if press:
            o = press.origin
            press = None
            if o.blk and o.stack:
                clickRun(o.stack)
    document.addEventListener("pointerup", on_pointerup)
    def startDrag(e):
        o = press.origin
        let items
        let kind
        n = nodeOf(own())
        if o.pal:
            items = [o.pal.make()]
            kind = "rep" if o.isRep else "stack"
        elif o.rep:
            items = [o.rep.x]
            kind = "rep"
            o.rep.set({"lit": ""})
        else:
            items = o.blk.list.splice(o.blk.i)
            kind = "stack"
            def keep_s(s):
                return s.blocks.length
            n.script = n.script.filter(keep_s)
        drag = {"items": items, "kind": kind, "ox": (press.x - o.rect.left) * (zoom if o.pal else 1), "oy": (press.y - o.rect.top) * (zoom if o.pal else 1)}
        g = el("div", "ghost")
        g.style.zoom = zoom
        if kind == "rep":
            def render_rep_fn():
                pass
            def render_rep_fn_2():
                pass
            g.appendChild(renderRep(items[0], n.id, render_rep_fn, render_rep_fn_2))
        else:
            w = el("div", "stack")
            w.style.position = "static"
            def each_b_3(b, i):
                def render_block_fn():
                    pass
                return w.appendChild(renderBlock(b, items, i, n.id, render_block_fn))
            items.forEach(each_b_3)
            g.appendChild(w)
        document.body.appendChild(g)
        drag.g = g
        drag.bar = el("div", "snapbar")
        drag.bar.style.display = "none"
        document.body.appendChild(drag.bar)
        if not o.pal:
            drawScript()
        collect()
        moveDrag(e)
    def collect():
        t = []
        cv = $("canvas-in")
        drag.t = t
        drag.slots = []
        def each_s(s):
            f = s.firstElementChild
            if f:
                r = f.getBoundingClientRect()
                t.push({"kind": "before", "stack": s.__stack, "x": r.left, "y": r.top, "hat": f.classList.contains("hat")})
        cv.querySelectorAll(".stack").forEach(each_s)
        def each_b_4(b):
            bb = b.__blk
            if not bb:
                return
            sp = SPEC[specId(bb.b)]
            if sp.cap:
                return
            r = b.getBoundingClientRect()
            t.push({"kind": "after", "list": bb.list, "i": bb.i + 1, "x": r.left, "y": r.bottom})
        cv.querySelectorAll(".blk").forEach(each_b_4)
        def each_c_3(c):
            r = c.getBoundingClientRect()
            t.push({"kind": "into", "list": c.__list, "i": 0, "x": r.left, "y": r.top})
        cv.querySelectorAll(".cbody").forEach(each_c_3)
        def each_s_2(s):
            if s.__set:
                drag.slots.push(s)
        cv.querySelectorAll(".slot").forEach(each_s_2)
    def moveDrag(e):
        g = drag.g
        g.style.left = e.clientX - drag.ox + "px"
        g.style.top = e.clientY - drag.oy + "px"
        def each_x_14(x):
            return x.classList.remove("hot")
        document.querySelectorAll(".slot.hot").forEach(each_x_14)
        drag.bar.style.display = "none"
        drag.target = None
        cvr = $("canvas").getBoundingClientRect()
        overCanvas = e.clientX > cvr.left and e.clientX < cvr.right and e.clientY > cvr.top and e.clientY < cvr.bottom
        # only dropping on the toolbox throws blocks away (like Scratch's palette); anywhere else they stay in the workspace
        tr = $("toolbox").getBoundingClientRect()
        overTool = e.clientX > tr.left and e.clientX < tr.right and e.clientY > tr.top and e.clientY < tr.bottom
        $("toolbox").classList.toggle("dropdel", overTool)
        if overTool:
            drag.target = {"del": True}
            return
        if not overCanvas:
            drag.target = {"free": True}
            return
        if drag.kind == "rep":
            let best = None
            ba = 1e9
            def each_s_3(s):
                r = s.getBoundingClientRect()
                if e.clientX > r.left - 8 and e.clientX < r.right + 8 and e.clientY > r.top - 8 and e.clientY < r.bottom + 8:
                    a = r.width * r.height
                    if a < ba:
                        ba = a
                        best = s
            drag.slots.forEach(each_s_3)
            if best:
                best.classList.add("hot")
                drag.target = {"slot": best}
            return
        gr = g.getBoundingClientRect()
        hatFirst = SPEC[specId(drag.items[0])].k == "hat"
        capLast = not not SPEC[specId(drag.items[drag.items.length - 1])].cap
        let best = None
        bd = 34 * Math.max(1, zoom)
        def each_t(t):
            let d
            if t.kind == "before":
                if capLast or t.hat:
                    return
                d = Math.hypot(gr.left - t.x, gr.bottom - t.y)
            else:
                if hatFirst:
                    return
                d = Math.hypot(gr.left - t.x, gr.top - t.y)
            if d < bd:
                bd = d
                best = t
        drag.t.forEach(each_t)
        if best:
            drag.target = best
            b = drag.bar
            b.style.display = "block"
            b.style.left = best.x + "px"
            b.style.top = best.y - 3 + "px"
        else:
            drag.target = {"free": True}
    def endDrag(e):
        $("toolbox").classList.remove("dropdel")
        d = drag
        drag = None
        gr0 = d.g.getBoundingClientRect()
        d.g.remove()
        d.bar.remove()
        block:
            const c = $("canvas").getBoundingClientRect()
            w = gr0.width
            h = gr0.height
            var gr = {"left": Math.max(c.left + 8, Math.min(gr0.left, c.right - Math.min(w, 120) - 8)), "top": Math.max(c.top + 8, Math.min(gr0.top, c.bottom - Math.min(h, 60) - 8)), "width": w, "height": h, "right": gr0.right, "bottom": gr0.bottom}
        def each_x_15(x):
            return x.classList.remove("hot")
        document.querySelectorAll(".slot.hot").forEach(each_x_15)
        n = nodeOf(own())
        t = d.target
        if not t or t.del:
            # dropped on the palette or outside: the blocks are thrown away
            pass
        elif d.kind == "rep":
            if t.slot:
                t.slot.__set(d.items[0])
                def keep_s_2(s):
                    return s.blocks.length
                n.script = n.script.filter(keep_s_2)
                finish()
                return
        elif t.list:
            t.list.splice(t.i, 0, *d.items)
        elif t.kind == "before":
            t.stack.blocks.unshift(*d.items)
            const c = cvPos(gr)
            t.stack.x = c.x
            t.stack.y = c.y
        elif t.free:
            const c = cvPos(gr)
            n.script.push({"x": c.x, "y": c.y, "blocks": d.items})
        def keep_s_3(s):
            return s.blocks.length
        n.script = n.script.filter(keep_s_3)
        finish()
    def cvPos(gr):
        r = $("canvas-in").getBoundingClientRect()
        return {"x": Math.max(6, Math.round((gr.left - r.left) / zoom)), "y": Math.max(6, Math.round((gr.top - r.top) / zoom))}
    def finish():
        drawScript()
        touch()
        snap()
        drawLogicBox()
        drawMini()
    def clickRun(st):
        owner = own()
        startMini()
        def later_8():
            if mini:
                mini.runStack(owner, st.blocks)
        setTimeout(later_8, 30)
    # right click: duplicate or delete a block, clean up the canvas
    ctx = None
    def closeCtx():
        if ctx:
            ctx.remove()
            ctx = None
    def on_pointerdown_2(e):
        if ctx and not ctx.contains(e.target):
            closeCtx()
    document.addEventListener("pointerdown", on_pointerdown_2, True)
    def on_contextmenu(e):
        e.preventDefault()
        closeCtx()
        n = nodeOf(own())
        blk = e.target.closest(".blk")
        m = el("div", "ctx")
        def add(t, f):
            b = el("button", "", t)
            b.type = "button"
            def on_click_3():
                closeCtx()
                f()
            b.addEventListener("click", on_click_3)
            m.appendChild(b)
        if blk and blk.__blk:
            bb = blk.__blk
            st = stackOfEl(blk)
            def add_fn():
                copy = clone(bb.list.slice(bb.i))
                r = blk.getBoundingClientRect()
                c = cvPos({"left": r.left + 30, "top": r.top + 30})
                n.script.push({"x": c.x, "y": c.y, "blocks": copy})
                finish()
            add("Duplicate", add_fn)
            def add_fn_2():
                bb.list.splice(bb.i, 1)
                def keep_s_4(s):
                    return s.blocks.length
                n.script = n.script.filter(keep_s_4)
                finish()
            add("Delete block", add_fn_2)
            if st and bb.list == st.blocks and bb.i == 0 and st.blocks.length > 1:
                def add_fn_3():
                    def keep_s_5(s):
                        return s != st
                    n.script = n.script.filter(keep_s_5)
                    finish()
                add("Delete whole stack", add_fn_3)
        else:
            def add_fn_4():
                y = 20
                def compare_a_2(a, b):
                    return a.y - b.y
                def each_s_4(s):
                    s.x = 20
                    s.y = y
                    def find_q(q):
                        return q.__stack == s
                    h = [*$("canvas-in").querySelectorAll(".stack")].find(find_q)
                    y += (h.getBoundingClientRect().height / zoom if h else 60) + 24
                n.script.sort(compare_a_2).forEach(each_s_4)
                finish()
            add("Clean up blocks", add_fn_4)
            def add_fn_5():
                return goHist(-1)
            add("Undo", add_fn_5)
            def add_fn_6():
                return goHist(1)
            add("Redo", add_fn_6)
        document.body.appendChild(m)
        m.style.left = Math.min(e.clientX, innerWidth - 190) + "px"
        m.style.top = Math.min(e.clientY, innerHeight - 140) + "px"
        ctx = m
    $("canvas").addEventListener("contextmenu", on_contextmenu)
    # ---------- Logic categories and toolbox: categories on the left, the blocks of the chosen category beside them ----------
    catSel = {"design": "UI", "logic": "Events", "code": "snip"}
    def blockText(k):
        def map_p(p):
            return p if typeof(p) == "string" else p.key
        return k + " " + SPEC[k].parts.map(map_p).join(" ")
    def drawLogicBox():
        p = $("tbody")
        keep = p.scrollTop
        q = $("q").value.trim().toLowerCase()
        p.textContent = ""
        cats = ORDER if q else [catSel.logic]
        any = False
        def each_cat(cat):
            def keep_k_3(k):
                return SPEC[k].cat == cat and (not q or blockText(k).toLowerCase().includes(q) or cat.toLowerCase().includes(q))
            keys = Object.keys(SPEC).filter(keep_k_3)
            vars = cat == "Variables" and not q
            lists = cat == "Lists" and not q
            if not keys.length and not vars and not lists:
                return
            any = True
            h = el("h3", "bh", "<i></i>" + cat)
            h.style.setProperty("--cc", "var(--c-" + cat + ")")
            p.appendChild(h)
            if vars:
                const mk = el("button", "mkvar", "Make a variable")
                mk.type = "button"
                def on_click_4():
                    n = (prompt("Name of the new variable:") or "").trim().replace(regex(r"\s+", "g"), "_")
                    if not n:
                        return
                    if not n in proj.vars:
                        proj.vars[n] = 0
                    changed()
                mk.addEventListener("click", on_click_4)
                p.appendChild(mk)
                def each_name(name):
                    w = el("div", "pal-blk")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not not proj.watch[name]
                    cb.title = "Show in the app"
                    def on_change_5():
                        proj.watch[name] = cb.checked
                        changed(False)
                    cb.addEventListener("change", on_change_5)
                    x = {"t": "var", "name": name}
                    def render_rep_fn_3():
                        pass
                    def render_rep_fn_4():
                        pass
                    r = renderRep(x, own(), render_rep_fn_3, render_rep_fn_4)
                    def make_2():
                        return {"t": "var", "name": name}
                    r.__pal = {"make": make_2}
                    w.append(cb, r)
                    p.appendChild(w)
                Object.keys(proj.vars).forEach(each_name)
            if lists:
                const mk = el("button", "mkvar", "Make a list")
                mk.type = "button"
                def on_click_5():
                    n = (prompt("Name of the new list:") or "").trim().replace(regex(r"\s+", "g"), "_")
                    if not n:
                        return
                    if not n in proj.vars:
                        proj.vars[n] = []
                    changed()
                mk.addEventListener("click", on_click_5)
                p.appendChild(mk)
                def keep_n_10(n):
                    return Array.isArray(proj.vars[n])
                def each_name_2(name):
                    w = el("div", "pal-blk")
                    x = {"t": "var", "name": name}
                    def render_rep_fn_5():
                        pass
                    def render_rep_fn_6():
                        pass
                    r = renderRep(x, own(), render_rep_fn_5, render_rep_fn_6)
                    def make_3():
                        return {"t": "var", "name": name}
                    r.__pal = {"make": make_3}
                    w.appendChild(r)
                    p.appendChild(w)
                Object.keys(proj.vars).filter(keep_n_10).forEach(each_name_2)
            def each_k_25(k):
                w = el("div", "pal-blk")
                sp = SPEC[k]
                if sp.k == "rep" or sp.k == "bool":
                    x = newBlock(k)
                    x.t = k
                    def render_rep_fn_7():
                        pass
                    def render_rep_fn_8():
                        pass
                    r = renderRep(x, own(), render_rep_fn_7, render_rep_fn_8)
                    def make_4():
                        return Object.assign(newBlock(k), {"t": k})
                    r.__pal = {"make": make_4}
                    w.appendChild(r)
                else:
                    def render_block_fn_2():
                        pass
                    b = newBlock(k)
                    const e = renderBlock(b, [b], 0, own(), render_block_fn_2)
                    def make_5():
                        return newBlock(k)
                    e.__pal = {"make": make_5}
                    w.appendChild(e)
                p.appendChild(w)
            keys.forEach(each_k_25)
        cats.forEach(each_cat)
        if not any:
            p.appendChild(el("p", "note", "No blocks match that."))
        p.scrollTop = keep
    def on_click_6():
        zoom = Math.min(1.6, +(zoom + 0.15).toFixed(2))
        drawScript()
    $("bzin").addEventListener("click", on_click_6)
    def on_click_7():
        zoom = Math.max(0.55, +(zoom - 0.15).toFixed(2))
        drawScript()
    $("bzout").addEventListener("click", on_click_7)
    # ---- 20-design.js ----
    # Omicron editor, part 4: the Design workspace. The stage is always DW x DH design pixels (16:9). It is only scaled to fit the window, so resizing panels never changes the app being designed.
    view = {"z": 1, "fit": True}
    multi = []
    mq = None
    # multi: the ids selected together (marquee or Shift+click); mq: the marquee being dragged
    def selIds():
        return multi if multi.length > 1 else [sel]
    designRt = None
    Z = 1
    snapOn = True
    spaceDown = False
    dd = None
    rafId = 0
    def pick(id):
        return $("screen").querySelector("[data-nid=\"" + id + "\"]")
    def parentFree(n):
        return not not n and not not n.parent and arrangeOf(n.parent) == "free"
    def fitZoom():
        v = $("dview")
        w = v.clientWidth - 70
        h = v.clientHeight - 70
        if w <= 0 or h <= 0:
            return view.z
        return Math.max(0.1, Math.min(2, Math.min(w / DW, h / DH)))
    def applyZoom():
        Z = fitZoom() if view.fit else view.z
        st = $("stage")
        sw = $("swrap")
        st.style.transform = "scale(" + Z + ")"
        st.style.setProperty("--z", Z)
        sw.style.width = Math.round(DW * Z) + "px"
        sw.style.height = Math.round(DH * Z) + "px"
        $("zoomv").textContent = Math.round(Z * 100) + "%"
        $("fitb").classList.toggle("on", view.fit)
        $("snapb").classList.toggle("on", snapOn)
        drawOverlay()
    def zoomTo(z, keepFit):
        view.fit = not not keepFit
        view.z = Math.max(0.1, Math.min(4, z))
        applyZoom()
    def zoomStep(dir):
        steps = [0.1, 0.25, 0.33, 0.5, 0.67, 0.75, 1, 1.25, 1.5, 2, 3, 4]
        cur = Z
        let nz
        if dir > 0:
            def find_s(s):
                return s > cur + 0.01
            nz = steps.find(find_s) or 4
        else:
            def find_s_2(s):
                return s < cur - 0.01
            nz = [*steps].reverse().find(find_s_2) or 0.1
        zoomTo(nz)
    def drawDesign():
        if not proj:
            return
        if designRt:
            designRt.stop()
        def say_3():
            pass
        def error_2():
            pass
        designRt = OmiRT(clone(proj), $("screen"), {"design": True, "say": say_3, "error": error_2})
        $("screen").className = "design"
        drawOverlay()
    def relRect(e):
        sr = $("stage").getBoundingClientRect()
        r = e.getBoundingClientRect()
        return {"x": (r.left - sr.left) / Z, "y": (r.top - sr.top) / Z, "w": r.width / Z, "h": r.height / Z}
    def hit(x, y):
        for e in document.elementsFromPoint(x, y):
            if e.dataset and e.dataset.nid and $("screen").contains(e):
                return e.dataset.nid
        return None
    HANDLES = ["nw", "n", "ne", "e", "se", "s", "sw", "w"]
    def canResize(n):
        return isGeo(n) and not isMod(n) and (n.props.dim or parentFree(n)) and not n.props.rot
    def drawOverlay():
        ov = $("ov")
        ov.textContent = ""
        if mode != "design" or not proj:
            return
        n = nodeOf(sel)
        if not n:
            return
        tid = n.parent if isMod(n) else n.id
        const e = pick(tid)
        $("dinfo").textContent = designHint(n)
        if not e:
            return
        if multi.length > 1:
            def each_id(id, i):
                t = pick(id)
                if not t:
                    return
                q = relRect(t)
                m = el("div", "selbox multi" + (" prime" if id == sel else ""))
                m.style.cssText = "left:" + q.x + "px;top:" + q.y + "px;width:" + q.w + "px;height:" + q.h + "px"
                ov.appendChild(m)
            multi.forEach(each_id)
            $("dinfo").textContent = multi.length + " objects selected: drag one to move them together, Shift+click adds or removes"
            return
        r = relRect(e)
        b = el("div", "selbox" + (" mod" if isMod(n) else ""))
        b.style.cssText = "left:" + r.x + "px;top:" + r.y + "px;width:" + r.w + "px;height:" + r.h + "px"
        b.appendChild(el("span", "sellbl", esc(nodeOf(tid).name)))
        if canResize(nodeOf(tid)):
            flowOnly = not parentFree(nodeOf(tid))
            def keep_h(h):
                return not flowOnly or regex(r"^(e|s|se)$", "").test(h)
            def each_h(h):
                d = el("i", "hnd h-" + h)
                d.dataset.h = h
                d.style.left = (0 if h.includes("w") else (r.w if h.includes("e") else r.w / 2)) + "px"
                d.style.top = (0 if h.includes("n") else (r.h if h.includes("s") else r.h / 2)) + "px"
                b.appendChild(d)
            HANDLES.filter(keep_h).forEach(each_h)
        ov.appendChild(b)
    def designHint(n):
        if not n:
            return ""
        if isMod(n):
            return TYPES[n.type].name + " is a modifier: it changes " + ((nodeOf(n.parent) or {}).name or "its parent") + " and is not drawn in the app"
        if isGeo(n) and not parentFree(n):
            return "This object follows its container (" + arrangeOf(n.parent) + "). Set the container to Free to drag it around"
        return ""
    def guides(list):
        ov = $("ov")
        def each_g_3(g):
            return g.remove()
        ov.querySelectorAll(".guide").forEach(each_g_3)
        def each_g_4(g):
            d = el("i", "guide " + g.axis)
            if g.axis == "x":
                d.style.left = g.pos + "px"
            else:
                d.style.top = g.pos + "px"
            ov.appendChild(d)
        list.forEach(each_g_4)
    # dragging objects onto another container makes them its children (and dragging them out onto the Screen or a parent frees them): the container under the pointer, never the object itself or something inside it
    def dropContainer(x, y, ids):
        dragEls = ids.map(pick).filter(Boolean)
        for e in document.elementsFromPoint(x, y):
            def any_d(d):
                return d == e or d.contains(e)
            if not e.dataset or not e.dataset.nid or not $("screen").contains(e) or dragEls.some(any_d):
                continue
            const t = nodeOf(e.dataset.nid)
            if not t or not isCont(t):
                continue
            def all_id(id):
                return canParent(nodeOf(id), t)
            if ids.every(all_id):
                return t.id
        return None
    def dropHint(id):
        def each_x_16(x):
            return x.remove()
        $("ov").querySelectorAll(".droptgt").forEach(each_x_16)
        const e = id and pick(id)
        if not e:
            return
        q = relRect(e)
        b = el("div", "droptgt")
        b.style.cssText = "left:" + q.x + "px;top:" + q.y + "px;width:" + q.w + "px;height:" + q.h + "px"
        b.appendChild(el("span", "sellbl", "Drop inside " + esc(nodeOf(id).name)))
        $("ov").appendChild(b)
    def reparentOnCanvas(ids, parentId):
        def each_id_2(id):
            n = nodeOf(id)
            const e = pick(id)
            pe = pick(parentId)
            if not n or not e or not pe:
                return
            q = relRect(e)
            pr = relRect(pe)
            an = n.props.anchor or {"x": 0, "y": 0}
            n.props.dim = {"xs": 0, "xo": Math.round(q.w), "ys": 0, "yo": Math.round(q.h)}
            # sizes become plain pixels so nothing jumps in the new parent
            n.props.pos = {"xs": 0, "xo": Math.round(q.x - pr.x + an.x * q.w), "ys": 0, "yo": Math.round(q.y - pr.y + an.y * q.h)}
            n.parent = parentId
            def keep_x_13(x):
                return x != n
            proj.nodes = proj.nodes.filter(keep_x_13)
            proj.nodes.push(n)
        ids.forEach(each_id_2)
        closed.delete(parentId)
        sel = ids[ids.length - 1]
        multi = ids if ids.length > 1 else []
        changed()
    def redraw():
        if rafId:
            return
        def frame_2():
            rafId = 0
            drawDesign()
            if dd and dd.guides:
                guides(dd.guides)
            if dd and dd.kind == "move":
                dropHint(dd.target)
        rafId = requestAnimationFrame(frame_2)
    # ---------- picking, moving and resizing with the mouse ----------
    def on_pointerdown_3(e):
        if e.button != 0 or spaceDown:
            return
        h = e.target.dataset and e.target.dataset.h
        if h:
            return startResize(e, h)
        id = hit(e.clientX, e.clientY)
        rootId = proj.nodes[0].id
        if e.shiftKey and id and id != rootId:
            # Shift+click adds or removes one object
            def keep_x_14(x):
                return x and x != rootId
            cur = multi.slice() if multi.length > 1 else [sel].filter(keep_x_14)
            i = cur.indexOf(id)
            if i >= 0:
                cur.splice(i, 1)
            else:
                cur.push(id)
            multi = cur if cur.length > 1 else []
            sel = cur[cur.length - 1] if cur.length else rootId
            drawPane()
            drawOverlay()
            return
        if not id or id == rootId:
            startMarquee(e)
            return
        # empty canvas: drag a selection rectangle
        if not (multi.length > 1 and multi.includes(id)):
            multi = []
            if id != sel:
                select(id, True)
        startMove(e)
    $("ov").addEventListener("pointerdown", on_pointerdown_3)
    def on_dblclick():
        if sel and nodeOf(sel) and nodeOf(sel).type != "screen":
            tab = "props"
            drawPane()
    $("ov").addEventListener("dblclick", on_dblclick)
    def on_pointermove_2(e):
        if dd:
            return
        ov = $("ov")
        def each_x_17(x):
            return x.remove()
        ov.querySelectorAll(".hovbox").forEach(each_x_17)
        id = hit(e.clientX, e.clientY)
        if not id or id == sel:
            return
        t = pick(id)
        if not t:
            return
        r = relRect(t)
        b = el("div", "hovbox")
        b.style.cssText = "left:" + r.x + "px;top:" + r.y + "px;width:" + r.w + "px;height:" + r.h + "px"
        ov.appendChild(b)
    $("ov").addEventListener("pointermove", on_pointermove_2)
    def on_pointerleave():
        def each_x_18(x):
            return x.remove()
        $("ov").querySelectorAll(".hovbox").forEach(each_x_18)
    $("ov").addEventListener("pointerleave", on_pointerleave)
    def startMove(e):
        def keep_id(id):
            const n = nodeOf(id)
            return n and not isMod(n) and isGeo(n) and parentFree(n)
        ids = selIds().filter(keep_id)
        n = nodeOf(sel)
        if not n or not ids.length:
            return
        def map_id(id):
            nn = nodeOf(id)
            nn.props.pos = nn.props.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
            return {"id": id, "xo": nn.props.pos.xo, "yo": nn.props.pos.yo}
        targets = ids.map(map_id)
        lead = sel if ids.includes(sel) else ids[0]
        t = pick(lead)
        if not t:
            return
        def keep_c_2(c):
            return c != t and c.dataset and c.dataset.nid and not ids.includes(c.dataset.nid)
        dd = {"kind": "move", "lead": lead, "targets": targets, "multi": ids.length > 1, "x": e.clientX, "y": e.clientY, "rect": relRect(t), "prect": relRect(t.parentElement), "sibs": [*t.parentElement.children].filter(keep_c_2).map(relRect), "moved": False, "guides": []}
        def each_x_19(x):
            return x.remove()
        $("ov").querySelectorAll(".hovbox").forEach(each_x_19)
    # marquee: drag a rectangle on the empty canvas; every visible object it touches is selected (a child is left out when its parent is in, so the group moves as one)
    def startMarquee(e):
        sr = $("stage").getBoundingClientRect()
        def keep_x_15(x):
            return x != proj.nodes[0].id
        mq = {"x0": (e.clientX - sr.left) / Z, "y0": (e.clientY - sr.top) / Z, "x": e.clientX, "y": e.clientY, "shift": e.shiftKey, "base": selIds().filter(keep_x_15) if e.shiftKey else [], "moved": False}
    def marqueeHits(r):
        rootId = proj.nodes[0].id
        hits = []
        def each_e_8(e):
            id = e.dataset.nid
            n = nodeOf(id)
            if id == rootId or not n or isMod(n) or not isGeo(n):
                return
            c = getComputedStyle(e)
            if c.display == "none" or c.visibility == "hidden":
                return
            q = relRect(e)
            if q.w <= 0 or q.h <= 0:
                return
            if q.x < r.x + r.w and q.x + q.w > r.x and q.y < r.y + r.h and q.y + q.h > r.y:
                hits.push(id)
        $("screen").querySelectorAll("[data-nid]").forEach(each_e_8)
        def keep_id_2(id):
            p = nodeOf(id).parent
            while p:
                if set.has(p):
                    return False
                p = (nodeOf(p) or {}).parent
            return True
        set = Set(hits)
        top = hits.filter(keep_id_2)
        return top
    def startResize(e, h):
        n = nodeOf(sel)
        tid = n.parent if n and isMod(n) else sel
        tn = nodeOf(tid)
        t = pick(tid)
        if not tn or not t:
            return
        p = tn.props
        r = relRect(t)
        if not p.dim:
            p.dim = {"xs": 0, "xo": Math.round(r.w), "ys": 0, "yo": Math.round(r.h)}
        p.pos = p.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
        dd = {"kind": "size", "h": h, "id": tid, "x": e.clientX, "y": e.clientY, "so": {"xo": p.dim.xo, "yo": p.dim.yo}, "po": {"xo": p.pos.xo, "yo": p.pos.yo}, "rect": r, "moved": False, "free": parentFree(tn), "guides": []}
        e.preventDefault()
        e.stopPropagation()
    def on_pointermove_3(e):
        if mq:
            if not mq.moved and Math.hypot(e.clientX - mq.x, e.clientY - mq.y) < 4:
                return
            mq.moved = True
            sr = $("stage").getBoundingClientRect()
            x1 = (e.clientX - sr.left) / Z
            y1 = (e.clientY - sr.top) / Z
            const r = {"x": Math.min(mq.x0, x1), "y": Math.min(mq.y0, y1), "w": Math.abs(x1 - mq.x0), "h": Math.abs(y1 - mq.y0)}
            ids = Array.from(Set(mq.base.concat(marqueeHits(r))))
            multi = ids if ids.length > 1 else []
            sel = ids[ids.length - 1] if ids.length else proj.nodes[0].id
            drawOverlay()
            m = el("div", "marq")
            m.style.cssText = "left:" + r.x + "px;top:" + r.y + "px;width:" + r.w + "px;height:" + r.h + "px"
            $("ov").appendChild(m)
            return
        if not dd:
            return
        dx = (e.clientX - dd.x) / Z
        dy = (e.clientY - dd.y) / Z
        if not dd.moved and Math.hypot(dx, dy) * Z < 3:
            return
        dd.moved = True
        if dd.kind == "move":
            dd.guides = []
            if snapOn and not e.altKey and not dd.multi:
                T = 6 / Z
                const r = dd.rect
                pr = dd.prect
                xs = [pr.x, pr.x + pr.w / 2, pr.x + pr.w]
                ys = [pr.y, pr.y + pr.h / 2, pr.y + pr.h]
                def each_s_5(s):
                    xs.push(s.x, s.x + s.w / 2, s.x + s.w)
                    ys.push(s.y, s.y + s.h / 2, s.y + s.h)
                dd.sibs.forEach(each_s_5)
                def fn_lines(lines, a, size):
                    bd = T + 1
                    bs = None
                    def each_edge(edge):
                        def each_l_2(l):
                            d = l - edge
                            if Math.abs(d) < Math.abs(bd):
                                bd = d
                                bs = l
                        return lines.forEach(each_l_2)
                    [a, a + size / 2, a + size].forEach(each_edge)
                    return None if bs is null or Math.abs(bd) > T else {"d": bd, "at": bs}
                best = fn_lines
                bx = best(xs, r.x + dx, r.w)
                by = best(ys, r.y + dy, r.h)
                if bx:
                    dx += bx.d
                    dd.guides.push({"axis": "x", "pos": bx.at})
                if by:
                    dy += by.d
                    dd.guides.push({"axis": "y", "pos": by.at})
            def each_t_2(t):
                pp = nodeOf(t.id).props.pos
                pp.xo = Math.round(t.xo + dx)
                pp.yo = Math.round(t.yo + dy)
            dd.targets.forEach(each_t_2)
            def map_t(t):
                return t.id
            tg = dropContainer(e.clientX, e.clientY, dd.targets.map(map_t))
            dd.target = tg if tg and tg != nodeOf(dd.lead).parent else None
        else:
            tn = nodeOf(dd.id)
            p = tn.props
            h = dd.h
            ax = (p.anchor or {}).x or 0
            ay = (p.anchor or {}).y or 0
            w = dd.so.xo
            ht = dd.so.yo
            px = dd.po.xo
            py = dd.po.yo
            if h.includes("e"):
                w += dx
                px += ax * dx
            if h.includes("w"):
                w -= dx
                px += (1 - ax) * dx
            if h.includes("s"):
                ht += dy
                py += ay * dy
            if h.includes("n"):
                ht -= dy
                py += (1 - ay) * dy
            if dd.rect.w + (w - dd.so.xo) < 8 or dd.rect.h + (ht - dd.so.yo) < 8:
                return
            p.dim.xo = Math.round(w)
            p.dim.yo = Math.round(ht)
            if dd.free:
                p.pos.xo = Math.round(px)
                p.pos.yo = Math.round(py)
        store()
        redraw()
    window.addEventListener("pointermove", on_pointermove_3)
    def on_pointerup_2():
        if mq:
            m = mq
            mq = None
            def each_x_20(x):
                return x.remove()
            $("ov").querySelectorAll(".marq").forEach(each_x_20)
            if not m.moved:
                multi = []
                select(proj.nodes[0].id, True)
            else:
                if not multi.length and not m.base.length:
                    multi = []
                    sel = proj.nodes[0].id
                drawPane()
                drawOverlay()
            return
        if not dd:
            return
        d = dd
        dd = None
        def each_g_5(g):
            return g.remove()
        $("ov").querySelectorAll(".guide").forEach(each_g_5)
        def each_x_21(x):
            return x.remove()
        $("ov").querySelectorAll(".droptgt").forEach(each_x_21)
        if d.moved and d.kind == "move" and d.target:
            def map_t_2(t):
                return t.id
            reparentOnCanvas(d.targets.map(map_t_2), d.target)
            return
        if d.moved:
            snap()
            if tab == "props":
                drawPane()
            drawOverlay()
    window.addEventListener("pointerup", on_pointerup_2)
    # pan: hold Space and drag, or drag with the middle button
    pan = None
    def on_pointerdown_4(e):
        if e.button == 1 or spaceDown and e.button == 0:
            e.preventDefault()
            e.stopPropagation()
            v = $("dview")
            pan = {"x": e.clientX, "y": e.clientY, "l": v.scrollLeft, "t": v.scrollTop}
            v.classList.add("panning")
    $("dview").addEventListener("pointerdown", on_pointerdown_4, True)
    def on_pointermove_4(e):
        if not pan:
            return
        v = $("dview")
        v.scrollLeft = pan.l - (e.clientX - pan.x)
        v.scrollTop = pan.t - (e.clientY - pan.y)
    window.addEventListener("pointermove", on_pointermove_4)
    def on_pointerup_3():
        if pan:
            pan = None
            $("dview").classList.remove("panning")
    window.addEventListener("pointerup", on_pointerup_3)
    def on_wheel(e):
        if not (e.ctrlKey or e.metaKey):
            return
        e.preventDefault()
        zoomTo(Z * (1.1 if e.deltaY < 0 else 1 / 1.1))
    $("dview").addEventListener("wheel", on_wheel, {"passive": False})
    def on_keydown_2(e):
        if mode != "design" or regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName) or not $("testmode").hidden:
            return
        if e.code == "Space":
            spaceDown = True
            $("dview").classList.add("grab")
            e.preventDefault()
            return
        n = nodeOf(sel)
        if not n:
            return
        if (e.key == "Delete" or e.key == "Backspace") and n.type != "screen":
            e.preventDefault()
            def keep_x_16(x):
                return x != proj.nodes[0].id
            const ids = selIds().filter(keep_x_16)
            multi = []
            def each_x_22(x):
                if nodeOf(x):
                    delNode(x)
            ids.forEach(each_x_22)
            return
        d = {"ArrowLeft": [-1, 0], "ArrowRight": [1, 0], "ArrowUp": [0, -1], "ArrowDown": [0, 1]}[e.key]
        if d:
            def keep_x_17(x):
                q = nodeOf(x)
                return q and isGeo(q) and not isMod(q) and parentFree(q)
            const ids = selIds().filter(keep_x_17)
            if ids.length:
                e.preventDefault()
                k = 10 if e.shiftKey else 1
                def each_x_23(x):
                    q = nodeOf(x)
                    q.props.pos = q.props.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
                    q.props.pos.xo += d[0] * k
                    q.props.pos.yo += d[1] * k
                ids.forEach(each_x_23)
                store()
                snapSoon()
                drawDesign()
                if tab == "props":
                    drawPane()
    document.addEventListener("keydown", on_keydown_2)
    def on_keyup(e):
        if e.code == "Space":
            spaceDown = False
            $("dview").classList.remove("grab")
    document.addEventListener("keyup", on_keyup)
    def on_click_8():
        return zoomStep(1)
    $("zin").addEventListener("click", on_click_8)
    def on_click_9():
        return zoomStep(-1)
    $("zout").addEventListener("click", on_click_9)
    def on_click_10():
        view.fit = True
        applyZoom()
    $("fitb").addEventListener("click", on_click_10)
    def on_click_11():
        return zoomTo(1)
    $("zoomv").addEventListener("click", on_click_11)
    def on_click_12():
        snapOn = not snapOn
        applyZoom()
        say("Snapping to guides is on" if snapOn else "Snapping is off")
    $("snapb").addEventListener("click", on_click_12)
    if window.ResizeObserver:
        def fn_8():
            if mode == "design":
                if view.fit:
                    applyZoom()
        ResizeObserver(fn_8).observe($("dview"))
    # ---------- picking things from the toolbox: click adds, dragging drops where you let go ----------
    def targetFor(type, id):
        T = TYPES[type]
        n = nodeOf(id)
        while n:
            if T.kind == "modifier":
                if not isMod(n) and (isCont(n) if T.attach == "container" else isGeo(n)):
                    return n.id
            elif isCont(n):
                return n.id
            n = nodeOf(n.parent)
        return None if T.kind == "modifier" else proj.nodes[0].id
    def addFromCard(type, dropId, at):
        T = TYPES[type]
        par = targetFor(type, dropId or sel)
        if not par:
            say(T.name + " goes inside a " + ("Frame or Screen" if T.attach == "container" else "component") + ": pick one first")
            return
        if T.kind == "modifier":
            def find_k_2(k):
                return k.type == type
            have = kidsOf(par).find(find_k_2)
            if have:
                sel = have.id
                say(nodeOf(par).name + " already has a " + T.name)
                renderAll()
                return
        pos = None
        if at and T.geo:
            pe = pick(par)
            if pe:
                pr = relRect(pe)
                sr = $("stage").getBoundingClientRect()
                pos = {"x": (at.x - sr.left) / Z - pr.x, "y": (at.y - sr.top) / Z - pr.y}
        addNode(type, par, pos)
        closed.delete(par)
        changed()
    cardDrag = None
    def on_pointerdown_5(e):
        c = e.target.closest and e.target.closest(".ctype[data-type]")
        if not c or e.button != 0 or mode != "design":
            return
        cardDrag = {"type": c.dataset.type, "x": e.clientX, "y": e.clientY, "ghost": None, "c": c}
    document.addEventListener("pointerdown", on_pointerdown_5)
    def on_pointermove_5(e):
        if not cardDrag:
            return
        if not cardDrag.ghost and Math.hypot(e.clientX - cardDrag.x, e.clientY - cardDrag.y) > 5:
            g = el("div", "dragghost", ic(TYPES[cardDrag.type].icon) + esc(TYPES[cardDrag.type].name))
            document.body.appendChild(g)
            app.appendChild(g)
            cardDrag.ghost = g
        if cardDrag.ghost:
            cardDrag.ghost.style.left = e.clientX + 12 + "px"
            cardDrag.ghost.style.top = e.clientY + 12 + "px"
            r = $("dview").getBoundingClientRect()
            $("dview").classList.toggle("dropon", e.clientX > r.left and e.clientX < r.right and e.clientY > r.top and e.clientY < r.bottom)
    window.addEventListener("pointermove", on_pointermove_5)
    def on_pointerup_4(e):
        if not cardDrag:
            return
        d = cardDrag
        cardDrag = None
        $("dview").classList.remove("dropon")
        if not d.ghost:
            addFromCard(d.type, None, None)
            return
        d.ghost.remove()
        r = $("dview").getBoundingClientRect()
        if e.clientX > r.left and e.clientX < r.right and e.clientY > r.top and e.clientY < r.bottom:
            sr = $("stage").getBoundingClientRect()
            inStage = e.clientX > sr.left and e.clientX < sr.right and e.clientY > sr.top and e.clientY < sr.bottom
            id = hit(e.clientX, e.clientY) if inStage else None
            addFromCard(d.type, id, {"x": e.clientX, "y": e.clientY} if inStage else None)
    window.addEventListener("pointerup", on_pointerup_4)
    # ---- 25-panels.js ----
    # Omicron editor, part 5: the panels. Category bar and toolbox (they follow the workspace), and the right panel with Explorer and Properties. Everything is built from the registry in part 1, so an extension that registers a type shows up here.
    def select(id, fromCanvas):
        if not nodeOf(id):
            return
        sel = id
        multi = []
        p = nodeOf(id)
        while p and p.parent:
            p = nodeOf(p.parent)
            if p:
                closed.delete(p.id)
        drawPane()
        drawOverlay()
        if mode == "logic":
            drawScript()
            drawLogicBox()
            drawMini()
        if mode == "code":
            drawCodeBox()
        if fromCanvas:
            r = document.querySelector(".xrow.on")
            if r and r.scrollIntoView:
                r.scrollIntoView({"block": "nearest"})
    # ---------- category bar ----------
    def drawCats():
        box = $("cats")
        box.textContent = ""
        def map_c_3(c):
            return {"id": c.id, "name": c.name, "icon": c.icon, "neutral": c.neutral}
        def map_c_4(c):
            return {"id": c, "name": c, "icon": c, "color": "var(--c-" + c + ")"}
        list = designCats().map(map_c_3) if mode == "design" else ([{"id": "snip", "name": "Snippets", "icon": "code"}, {"id": "obj", "name": "Objects", "icon": "explorer"}, {"id": "ref", "name": "Reference", "icon": "help"}] if mode == "code" else ORDER.map(map_c_4))
        def any_c_2(c):
            return c.id == catSel[mode]
        if not list.some(any_c_2):
            catSel[mode] = list[0].id
        def each_c_4(c):
            b = el("button", "cat" + (" on" if c.id == catSel[mode] else "") + (" neutral" if c.neutral else ""), "<span class=\"ci\">" + ic(c.icon) + "</span><span>" + esc(c.name) + "</span>")
            b.type = "button"
            if c.color:
                b.style.setProperty("--cc", c.color)
            b.title = c.name
            def on_click_13():
                catSel[mode] = c.id
                $("q").value = ""
                drawCats()
                drawToolbox()
            b.addEventListener("click", on_click_13)
            box.appendChild(b)
        list.forEach(each_c_4)
    # ---------- toolbox ----------
    foldedSecs = Set()
    def drawToolbox():
        if mode == "code":
            return drawCodeBox()
        $("tbtitle").textContent = "Components" if mode == "design" else "Blocks"
        $("q").placeholder = "Search components..." if mode == "design" else "Search blocks..."
        if mode == "logic":
            return drawLogicBox()
        body = $("tbody")
        keep = body.scrollTop
        q = $("q").value.trim().toLowerCase()
        body.textContent = ""
        def keep_k_4(k):
            return not TYPES[k].hidden
        all = Object.keys(TYPES).filter(keep_k_4)
        def cards(keys, into):
            g = el("div", "cards")
            def each_k_26(k):
                T = TYPES[k]
                c = el("button", "card ctype" + (" mod" if T.kind == "modifier" else ""), "<span class=\"ci\">" + ic(T.icon) + "</span><span class=\"cn\">" + esc(T.name) + "</span>")
                c.type = "button"
                c.dataset.type = k
                c.title = T.name + ": " + (T.tip or "") + (" (a modifier, not drawn in the app)" if T.kind == "modifier" else "")
                g.appendChild(c)
            keys.forEach(each_k_26)
            into.appendChild(g)
        if q:
            any = False
            def each_c_5(c):
                def keep_k_5(k):
                    return TYPES[k].cat == c.id and (TYPES[k].name + " " + (TYPES[k].tip or "")).toLowerCase().includes(q)
                const keys = all.filter(keep_k_5)
                if not keys.length:
                    return
                any = True
                body.appendChild(el("h3", "sec static", esc(c.name)))
                cards(keys, body)
            designCats().forEach(each_c_5)
            if not any:
                body.appendChild(el("p", "note", "No components match that."))
        else:
            def find_c_2(c):
                return c.id == catSel.design
            cat = designCats().find(find_c_2)
            if not cat:
                return
            if cat.neutral:
                body.appendChild(el("p", "note modnote", "Modifiers are not drawn in your app. Each one changes the object it is inside, and shows up in the Explorer."))
            def keep_k_6(k):
                return TYPES[k].cat == cat.id
            keys = all.filter(keep_k_6)
            groups = []
            def each_k_27(k):
                g = TYPES[k].group or "Basic"
                if not groups.includes(g):
                    groups.push(g)
            keys.forEach(each_k_27)
            def each_g_6(g):
                id = cat.id + "/" + g
                folded = foldedSecs.has(id)
                h = el("button", "sec" + (" fold" if folded else ""), ic("chevD") + esc(g))
                h.type = "button"
                def on_click_14():
                    if folded:
                        foldedSecs.delete(id)
                    else:
                        foldedSecs.add(id)
                    drawToolbox()
                h.addEventListener("click", on_click_14)
                body.appendChild(h)
                if not folded:
                    def keep_k_7(k):
                        return (TYPES[k].group or "Basic") == g
                    cards(keys.filter(keep_k_7), body)
            groups.forEach(each_g_6)
        body.scrollTop = keep
    def on_input_6():
        return drawToolbox()
    $("q").addEventListener("input", on_input_6)
    # ---------- right panel ----------
    def drawPane():
        box = $("pane")
        keep = box.scrollTop
        box.textContent = ""
        def each_b_5(b):
            return b.classList.toggle("on", b.dataset.t == tab)
        [*$("tabs").children].forEach(each_b_5)
        if tab == "explorer":
            drawExplorer(box)
        else:
            drawProps(box)
        box.scrollTop = keep
    def on_click_15(e):
        b = e.target.closest("button")
        if b:
            tab = b.dataset.t
            drawPane()
    $("tabs").addEventListener("click", on_click_15)
    def drawExplorer(box):
        def row(n, depth):
            kids = kidsOf(n.id)
            T = TYPES[n.type] or {"name": n.type, "icon": "frame"}
            shut = closed.has(n.id)
            r = el("div", "xrow" + (" on" if n.id == sel or multi.includes(n.id) else "") + (" mod" if isMod(n) else ""))
            r.style.paddingLeft = 6 + depth * 16 + "px"
            r.dataset.id = n.id
            tg = el("button", "tg" + ("" if kids.length else " none"), ic("chevR" if shut else "chevD") if kids.length else "")
            tg.type = "button"
            tg.tabIndex = -1
            def on_click_16(e):
                e.stopPropagation()
                if shut:
                    closed.delete(n.id)
                else:
                    closed.add(n.id)
                drawPane()
            tg.addEventListener("click", on_click_16)
            r.appendChild(tg)
            r.appendChild(el("span", "xi", ic(T.icon)))
            r.appendChild(el("span", "xn", esc(n.name)))
            r.appendChild(el("span", "xt", "Modifier" if isMod(n) else esc(T.name)))
            if n.type != "screen":
                acts = el("span", "xa")
                def fn_9():
                    return moveNode(n.id, -1)
                def fn_10():
                    return moveNode(n.id, 1)
                def fn_11():
                    return delNode(n.id)
                def each_4([i, t, f]):
                    b = el("button", "", ic(i))
                    b.type = "button"
                    b.title = t
                    def on_click_17(e):
                        e.stopPropagation()
                        f()
                    b.addEventListener("click", on_click_17)
                    acts.appendChild(b)
                [["chevU", "Move up", fn_9], ["chevD", "Move down", fn_10], ["trash", "Delete", fn_11]].forEach(each_4)
                r.appendChild(acts)
            def on_click_18():
                if xdnd and xdnd.moved:
                    return
                select(n.id)
            r.addEventListener("click", on_click_18)
            def on_pointerdown_6(e):
                return startXDrag(e, n)
            r.addEventListener("pointerdown", on_pointerdown_6)
            box.appendChild(r)
            if not shut:
                def each_k_28(k):
                    return row(k, depth + 1)
                kids.forEach(each_k_28)
        row(proj.nodes[0], 0)
    # ---------- properties ----------
    secFolded = Set()
    def liveUpdate():
        store()
        snapSoon()
        if mode == "design":
            drawDesign()
        drawMini()
    def fieldRow(label, inp, cls):
        f = el("div", "fld" + (" " + cls if cls else ""))
        f.appendChild(el("label", "", esc(label)))
        f.appendChild(inp)
        return f
    def numIn(get, set, o):
        i = el("input")
        i.type = "number"
        if o and o.step:
            i.step = o.step
        if o and o.min != None:
            i.min = o.min
        if o and o.max != None:
            i.max = o.max
        i.value = get()
        def on_input_7():
            v = parseFloat(i.value)
            set(v if isFinite(v) else 0)
        i.addEventListener("input", on_input_7)
        return i
    def drawProps(box):
        n = nodeOf(sel)
        if not n:
            return
        T = TYPES[n.type]
        head = el("div", "phead")
        head.appendChild(el("span", "pi" + (" mod" if isMod(n) else ""), ic(T.icon)))
        ni = el("input", "pname2")
        ni.value = n.name
        ni.setAttribute("aria-label", "Name")
        def on_change_6():
            v = ni.value.trim().replace(regex(r"\s+", "g"), "_") or n.name
            def any_x_6(x):
                return x != n and x.name == v
            n.name = uniqueName(v) if proj.nodes.some(any_x_6) else v
            changed()
        ni.addEventListener("change", on_change_6)
        head.appendChild(ni)
        if n.type != "screen":
            dup = el("button", "tb mini", ic("copy"))
            dup.type = "button"
            dup.title = "Duplicate"
            def on_click_19():
                return duplicate(n.id)
            dup.addEventListener("click", on_click_19)
            head.appendChild(dup)
        box.appendChild(head)
        box.appendChild(el("div", "ptype" + (" mod" if isMod(n) else ""), "Modifier on " + esc((nodeOf(n.parent) or {}).name) + ": " + esc(T.tip or "") if isMod(n) else esc(T.name) + " · Component"))
        sections = {}
        order = ["Appearance", "Layout", "Behavior"]
        def each_d(d):
            o = d[4] or {}
            if o.show and not o.show(n.props, n):
                return
            (sections[d[3] or "Behavior"] := sections[d[3] or "Behavior"] or []).push(d)
        SCHEMA[n.type].forEach(each_d)
        if isGeo(n) and not isMod(n):
            (sections.Layout := sections.Layout or []).unshift(["__geo"])
        def keep_k_8(k):
            return not order.includes(k)
        def each_sec(sec):
            rows = sections[sec]
            if not rows or not rows.length:
                return
            folded = secFolded.has(sec)
            h = el("button", "psec" + (" fold" if folded else ""), ic("chevD") + sec)
            h.type = "button"
            def on_click_20():
                if folded:
                    secFolded.delete(sec)
                else:
                    secFolded.add(sec)
                drawPane()
            h.addEventListener("click", on_click_20)
            box.appendChild(h)
            if folded:
                return
            wrap = el("div", "pbody")
            box.appendChild(wrap)
            def each_d_2(d):
                if d[0] == "__geo":
                    geoEditor(wrap, n)
                else:
                    wrap.appendChild(propField(n, d))
            rows.forEach(each_d_2)
        order.concat(Object.keys(sections).filter(keep_k_8)).forEach(each_sec)
        ev = T.events or []
        if ev.length and not isMod(n):
            eh = el("button", "psec", ic("chevD") + "Events (code)")
            eh.type = "button"
            eh.style.cursor = "default"
            box.appendChild(eh)
            eb = el("div", "pbody evs")
            def each_e_9(e):
                def any_u(u):
                    return RegExp("^def[ \\t]+" + fname + "\\(", "m").test(u.code)
                fname = identOfName(n.name) + "_" + e[0]
                has = units().some(any_u)
                r = el("div", "evrow")
                r.appendChild(el("span", "evn", "<b>" + esc(e[1]) + "</b><em>" + esc(fname) + "()</em>"))
                b = el("button", "evb" + (" has" if has else ""), ic("Code") + ("Go to code" if has else "Write code"))
                b.type = "button"
                b.title = "Jump to " + fname if has else "Add def " + fname + "() to your code"
                def on_click_21():
                    return writeHandler(n.id, e[0])
                b.addEventListener("click", on_click_21)
                r.appendChild(b)
                eb.appendChild(r)
            ev.forEach(each_e_9)
            box.appendChild(eb)
        if ev.length or not isMod(n):
            def map_e(e):
                return e[1]
            box.appendChild(el("p", "note", ("This object can start scripts when it <b>" + ev.map(map_e).join("</b> or <b>") + "</b>. " if ev.length else "") + ("" if isMod(n) else "Open <b>Logic</b> to give it scripts.") + (" Turn on <b>Keydown</b> to write the text in Keydown (<code>**bold**</code>, <code>#C#chips#</code>)." if n.type == "label" else "")))
    def propField(n, d):
        js(r"""const [key, label, kind, , o0] = d, o = o0 || {}, p = n.props, redraw = () => liveUpdate();""")
        declare key, label, kind, o0, o, p, redraw
        let inp
        def val():
            return (o.def if o.def != None else "") if p[key] == None else p[key]
        if Array.isArray(kind):
            inp = el("select")
            def each_x_24(x):
                op = el("option", "", x)
                op.value = x
                if p[key] == x:
                    op.selected = True
                inp.appendChild(op)
            kind.forEach(each_x_24)
            def on_change_7():
                p[key] = inp.value
                redraw()
            inp.addEventListener("change", on_change_7)
        elif kind == "bool":
            const w = el("label", "switch")
            inp = el("input")
            inp.type = "checkbox"
            inp.checked = p[key] != False if key == "visible" or key == "enabled" else not not p[key]
            def on_change_8():
                p[key] = inp.checked
                redraw()
            inp.addEventListener("change", on_change_8)
            w.append(inp, el("i"))
            return fieldRow(label, w, "row-sw")
        elif kind == "color":
            const w = el("div", "colorbox")
            inp = el("input")
            inp.type = "color"
            hex = p[key] if regex(r"^#[0-9a-f]{6}$", "i").test(p[key] or "") else "#ffffff"
            inp.value = hex
            t = el("input", "hex")
            t.value = (p[key] or "").toUpperCase()
            t.placeholder = "none"
            t.spellcheck = False
            def on_input_8():
                p[key] = inp.value
                t.value = inp.value.toUpperCase()
                redraw()
            inp.addEventListener("input", on_input_8)
            def on_change_9():
                v = t.value.trim()
                if v == "" or regex(r"^#[0-9a-f]{6}$", "i").test(v):
                    p[key] = v
                    if v:
                        inp.value = v
                    redraw()
                else:
                    t.value = (p[key] or "").toUpperCase()
            t.addEventListener("change", on_change_9)
            w.append(inp, t)
            return fieldRow(label, w)
        elif kind == "num":
            def num_in_fn_v(v):
                p[key] = v
                redraw()
            inp = numIn(val, num_in_fn_v, o)
        elif kind == "opt":
            inp = el("input")
            inp.type = "number"
            inp.placeholder = "none"
            inp.value = "" if p[key] == None else p[key]
            def on_input_9():
                p[key] = "" if inp.value == "" else parseFloat(inp.value)
                redraw()
            inp.addEventListener("input", on_input_9)
        elif kind == "area":
            inp = el("textarea")
            inp.value = "" if p[key] == None else p[key]
            def on_input_10():
                p[key] = inp.value
                redraw()
            inp.addEventListener("input", on_input_10)
        elif kind == "stylepick":
            list = LABEL_STYLES if o.styles == "label" else (INPUT_STYLES if o.styles == "input" else FRAME_STYLES)
            key2 = key
            g = el("div", "stylepick")
            def each_st_4(st):
                const t = el("button", "sp-tile" + (" on" if (p[key2] or "") == st[0] else "") + (" dk" if st[2] else ""), "<span class=\"sp-pv\"></span><em>" + esc(st[1]) + "</em>")
                t.type = "button"
                t.title = st[1]
                pv = t.firstChild
                ac = p.accent or "#4c97ff"
                if o.styles == "label":
                    const d = el("div", "rt-label" + (" rt-ls-" + st[0] if st[0] else ""), "<div class=\"rt-lt\">Aa Text</div>")
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                elif o.styles == "input":
                    const d = el("div", "rt-input" + (" rt-is-" + st[0] if st[0] else ""), "Type here")
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                else:
                    const d = el("div", "rt-box" + (" rt-fs-" + st[0] if st[0] else ""))
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                def on_click_22():
                    p[key2] = st[0]
                    if st[0] and not p.accent:
                        p.accent = "#4c97ff"
                    changed()
                t.addEventListener("click", on_click_22)
                g.appendChild(t)
            list.forEach(each_st_4)
            return fieldRow(label, g, "fld-wide")
        elif kind == "arrange":
            a = arrangeOf(n.id)
            if a == "list" or a == "grid":
                inp = el("div", "static", "Set by its " + ("ListLayout" if a == "list" else "GridLayout"))
                return fieldRow(label, inp)
            inp = el("select")
            def each_5([v, t]):
                op = el("option", "", t)
                op.value = v
                op.selected = (p.free == True) == (v == "true")
                inp.appendChild(op)
            [["true", "Free (scale + offset)"], ["false", "Stack (row or column)"]].forEach(each_5)
            def on_change_10():
                p.free = inp.value == "true"
                changed()
            inp.addEventListener("change", on_change_10)
        else:
            inp = el("input")
            inp.value = "" if p[key] == None else p[key]
            def on_input_11():
                p[key] = inp.value
                redraw()
            inp.addEventListener("input", on_input_11)
        return fieldRow(label, inp)
    # Position and Size: Scale is a share of the parent (50 = half), Offset is pixels. The result is scale% of the parent + offset px, for each direction.
    def geoEditor(wrap, n):
        p = n.props
        free = parentFree(n)
        hasSize = not not p.dim
        def udim(title, key, ax, hint):
            g = el("div", "udim")
            g.appendChild(el("div", "ut", title + ("<small>" + hint + "</small>" if hint else "")))
            def each_6([lab, sk, ok]):
                r = el("div", "ur")
                def o():
                    return p[key] or (p[key] := ensureSize(n) if key == "dim" else {"xs": 0, "xo": 0, "ys": 0, "yo": 0})
                r.appendChild(el("b", "", lab))
                si = el("input")
                si.type = "number"
                si.step = 5
                si.title = lab + " scale: a share of the parent, in percent"
                si.value = Math.round(p[key][sk] * 10000) / 100 if p[key] else ""
                si.placeholder = "auto" if key == "dim" else "0"
                def on_input_12():
                    o()[sk] = (parseFloat(si.value) or 0) / 100
                    liveUpdate()
                    drawOverlay()
                si.addEventListener("input", on_input_12)
                oi = el("input")
                oi.type = "number"
                oi.title = lab + " offset: pixels"
                oi.value = p[key][ok] if p[key] else ""
                oi.placeholder = "auto" if key == "dim" else "0"
                def on_input_13():
                    o()[ok] = parseFloat(oi.value) or 0
                    liveUpdate()
                    drawOverlay()
                oi.addEventListener("input", on_input_13)
                r.append(si, el("span", "u", "%"), oi, el("span", "u", "px"))
                g.appendChild(r)
            ax.forEach(each_6)
            return g
        if free:
            wrap.appendChild(udim("Position", "pos", [["X", "xs", "xo"], ["Y", "ys", "yo"]], "scale % of the parent + offset px"))
        else:
            wrap.appendChild(el("p", "note slim", "Position comes from the container (" + arrangeOf(n.parent) + ")."))
        wrap.appendChild(udim("Size", "dim", [["W", "xs", "xo"], ["H", "ys", "yo"]], "" if hasSize else "automatic until you type"))
        if hasSize:
            b = el("button", "linkbtn", "Back to automatic size")
            b.type = "button"
            def on_click_23():
                del p.dim
                changed()
            b.addEventListener("click", on_click_23)
            wrap.appendChild(b)
        if free:
            an = p.anchor or {"x": 0, "y": 0}
            a = el("div", "anchor")
            a.appendChild(el("span", "al", "Anchor"))
            grid = el("div", "agrid")
            def each_y(y):
                def each_x_25(x):
                    const b = el("button", "on" if an.x == x and an.y == y else "")
                    b.type = "button"
                    b.title = "Anchor point " + x + ", " + y
                    def on_click_24():
                        p.anchor = {"x": x, "y": y}
                        changed()
                    b.addEventListener("click", on_click_24)
                    grid.appendChild(b)
                return [0, 0.5, 1].forEach(each_x_25)
            [0, 0.5, 1].forEach(each_y)
            a.appendChild(grid)
            a.appendChild(el("span", "ah", "The point of the object that sits on its position"))
            wrap.appendChild(a)
        def num_in_fn():
            return p.rot or 0
        def num_in_fn_v_2(v):
            p.rot = v
            liveUpdate()
            drawOverlay()
        ri = numIn(num_in_fn, num_in_fn_v_2, {"step": 5})
        wrap.appendChild(fieldRow("Rotation (°)", ri))
    def ensureSize(n):
        const e = pick(n.id)
        r = relRect(e) if e else {"w": 100, "h": 40}
        return {"xs": 0, "xo": Math.round(r.w), "ys": 0, "yo": Math.round(r.h)}
    def duplicate(id):
        map = {}
        def add(n, parent):
            const c = clone(n)
            c.id = "n" + (uidN++)
            c.name = uniqueName(n.name.replace(regex(r"\d+$", ""), "") or n.name)
            c.parent = parent
            if c.props.pos and parent == n.parent:
                c.props.pos.xo += 20
                c.props.pos.yo += 20
            map[n.id] = c.id
            proj.nodes.push(c)
            def each_k_29(k):
                return add(k, c.id)
            kidsOf(n.id).forEach(each_k_29)
            return c
        n = nodeOf(id)
        if not n or n.type == "screen":
            return
        c = add(n, n.parent)
        sel = c.id
        changed()
    # ---------- Explorer drag and drop: drop ON a row to make the object its child, between rows to reorder, anywhere out of a container to move it up a level ----------
    xdnd = None
    # may `src` live inside `parent`? (components go inside containers; a modifier only inside the kind of object it works on, once each; nothing inside itself)
    def canParent(src, parent):
        if not parent or src.id == parent.id:
            return False
        cfor let p = parent; p; p = nodeOf(p.parent):
            if p.id == src.id:
                return False
        # not inside its own descendants
        T = TYPES[src.type]
        if isMod(parent):
            return False
        if T.kind == "modifier":
            if not (isCont(parent) if T.attach == "container" else isGeo(parent)):
                return False
            def any_k_2(k):
                return k.type == src.type and k.id != src.id
            return not kidsOf(parent.id).some(any_k_2)
        return isCont(parent)
    def dropPlan(src, row, y):
        t = nodeOf(row.dataset.id)
        if not t:
            return None
        r = row.getBoundingClientRect()
        f = (y - r.top) / r.height
        rootId = proj.nodes[0].id
        if t.id == src.id:
            return None
        def into():
            return {"kind": "into", "parent": t, "row": row} if canParent(src, t) else None
        if t.id == rootId:
            return into()
        # the Screen has no siblings: only "into"
        if f < 0.27 or f > 0.73:
            par = nodeOf(t.parent)
            if not canParent(src, par):
                return None
            return {"kind": "before" if f < 0.27 else "after", "parent": par, "ref": t, "row": row}
        return into()
    def startXDrag(e, n):
        if e.button != 0 or e.target.closest("button") or n.type == "screen":
            return
        xdnd = {"id": n.id, "x": e.clientY, "moved": False, "ghost": None, "plan": None, "sx": e.clientX}
        def mv(ev):
            if not xdnd.moved and Math.hypot(ev.clientX - xdnd.sx, ev.clientY - xdnd.x) < 6:
                return
            if not xdnd.moved:
                xdnd.moved = True
                g = el("div", "dragghost", ic(TYPES[n.type].icon) + esc(n.name))
                app.appendChild(g)
                xdnd.ghost = g
                document.body.classList.add("xdragging")
            xdnd.ghost.style.left = ev.clientX + 12 + "px"
            xdnd.ghost.style.top = ev.clientY + 10 + "px"
            def each_x_26(x):
                return x.classList.remove("xdrop-into", "xdrop-bad")
            $("pane").querySelectorAll(".xdrop-into, .xdrop-bad").forEach(each_x_26)
            def each_x_27(x):
                return x.remove()
            $("pane").querySelectorAll(".xline").forEach(each_x_27)
            xdnd.plan = None
            under = document.elementFromPoint(ev.clientX, ev.clientY)
            row = under and under.closest(".xrow")
            if row and $("pane").contains(row):
                plan = dropPlan(n, row, ev.clientY)
                xdnd.plan = plan
                if not plan:
                    row.classList.add("xdrop-bad")
                elif plan.kind == "into":
                    row.classList.add("xdrop-into")
                else:
                    l = el("i", "xline")
                    l.style.top = (row.offsetTop if plan.kind == "before" else row.offsetTop + row.offsetHeight) - 1 + "px"
                    l.style.left = row.style.paddingLeft
                    $("pane").style.position = "relative"
                    $("pane").appendChild(l)
        def up():
            window.removeEventListener("pointermove", mv)
            window.removeEventListener("pointerup", up)
            document.body.classList.remove("xdragging")
            d = xdnd
            if d.ghost:
                d.ghost.remove()
            def each_x_28(x):
                return x.classList.remove("xdrop-into", "xdrop-bad")
            $("pane").querySelectorAll(".xdrop-into, .xdrop-bad").forEach(each_x_28)
            def each_x_29(x):
                return x.remove()
            $("pane").querySelectorAll(".xline").forEach(each_x_29)
            if d.moved and d.plan:
                pl = d.plan
                moveInTree(d.id, pl.parent.id, None if pl.kind == "into" else pl.ref.id, pl.kind)
            def later_9():
                xdnd = None
            setTimeout(later_9, 0)
        window.addEventListener("pointermove", mv)
        window.addEventListener("pointerup", up)
    # the real project changes: the node gets a new parent and a new place among its siblings (siblings are ordered by their place in proj.nodes)
    def moveInTree(id, parentId, refId, where):
        n = nodeOf(id)
        if not n:
            return
        oldPar = n.parent
        n.parent = parentId
        def keep_x_18(x):
            return x != n
        proj.nodes = proj.nodes.filter(keep_x_18)
        if refId:
            i = proj.nodes.indexOf(nodeOf(refId))
            proj.nodes.splice(i + 1 if where == "after" else i, 0, n)
        else:
            proj.nodes.push(n)
        if n.parent != oldPar and isGeo(n) and not n.props.dim and TYPES[n.type].geo.always:
            n.props.dim = {"xs": 0, "xo": TYPES[n.type].geo.w, "ys": 0, "yo": TYPES[n.type].geo.h}
        closed.delete(parentId)
        sel = id
        multi = []
        changed()
    # ---- 27-code.js ----
    # Omicron editor, part 5b: the Code workspace. Ripple (the Python-like language) gets a real editor: colours, autocomplete, errors as you type,
    # breakpoints and stepping, a console with an immediate window, live variables, and the running app beside it.
    RPL = OmiRipple() if typeof(OmiRipple) == "function" else None
    # only for checking, colouring and names (it never runs the app)
    def hasCodeText(c):
        return regex(r"^[ \t]*[^#\s]", "m").test(String(c or ""))
    KW_SET = Set(RPL.KW if RPL else [])
    BI_SET = Set(RPL.builtins() if RPL else [])
    APP_NAMES = ["app", "vars", "storage", "http", "say", "emit", "after", "every"]
    APP_MEMBERS = {"say": "show a message", "emit": "send a signal to blocks and code", "on": "listen for a signal", "after": "run a function after some seconds", "every": "run a function again and again", "vars": "the variables the blocks use", "storage": "save things for next time", "node": "find a node by name", "nodes": "all the nodes", "create": "make a new component while running", "width": "app width in px", "height": "app height in px", "title": "the project name", "stop": "stop the app", "beep": "play a beep"}
    NODE_METHODS = {"click": "press it", "focus": "put the cursor in it", "clear": "empty it", "start": "start a timer", "stop": "stop a timer", "show": "make it visible", "hide": "hide it", "move": "move(x, y)", "resize": "resize(width, height)", "on": "on(\"clicked\", function)", "remove": "delete it", "add": "add(\"label\", text=\"Hi\")", "find": "find a child by name"}
    NODE_ALWAYS = ["x", "y", "width", "height", "name", "type", "parent", "children", "visible"]
    def fn_12():
        o = {}
        if not RPL:
            return o
        try:
            ip = new RPL.Interp({})
            def each_m(m):
                o[m] = Object.keys(ip.mods[m].attrs)
            Object.keys(ip.mods).forEach(each_m)
        except Exception as e:
            # no completions for modules
            pass
        o.http = ["get", "post", "put", "delete"]
        o.storage = ["get", "set", "delete", "keys"]
        return o
    MOD_MEMBERS = fn_12()
    def identOfName(name):
        let s = String(name or "Node").replace(regex(r"[^A-Za-z0-9_]", "g"), "_")
        if regex(r"^[0-9]", "").test(s):
            s = "_" + s
        if KW_SET.has(s):
            s += "_"
        return s
    CE = {"unit": None, "running": None, "paused": None, "bottom": "console", "problems": [], "bh": 230, "repl": None, "hist": [], "hi": 0, "askResolve": None, "errLine": None, "tokens": [], "line": 1, "side": True, "built": False, "pop": None, "sideW": 400, "liveT": 0}
    try:
        CE.bh = Math.max(120, Math.min(600, +localStorage.getItem("omicron_code_bh") or 230))
        CE.sideW = Math.max(240, Math.min(900, +localStorage.getItem("omicron_code_sw") or 400))
    except Exception as e:
        # private window
        pass
    STARTER = "# Welcome to Ripple, a Python-like language for your app!\n# Every component is an object named like it is in the Explorer.\n# Try:  Title.text = \"Hello from code!\"\n#\n# Click a component, open Properties, and press \"Write code\" next to an event.\n"
    def units():
        if not proj.code:
            proj.code = []
        return proj.code
    def ensureUnit():
        u = units()
        if not u.length:
            u.push({"id": "u1", "name": "main", "code": STARTER})
        def any_x_7(x):
            return x.id == CE.unit
        if not u.some(any_x_7):
            CE.unit = u[0].id
        def find_x_7(x):
            return x.id == CE.unit
        return u.find(find_x_7)
    def curUnit():
        return ensureUnit()
    def unitByName(n):
        def find_u(u):
            return u.name == n
        return units().find(find_u)
    def nodeIdents():
        def keep_n_11(n):
            return not isMod(n)
        def map_n_4(n):
            return {"id": n.id, "ident": identOfName(n.name), "n": n}
        return proj.nodes.filter(keep_n_11).map(map_n_4)
    # ---------- running copy of the project (the runtime needs the default values of every component type to create new ones) ----------
    def runCopy():
        p = clone(proj)
        p.defaults = {}
        def each_k_30(k):
            if TYPES[k].kind == "component" or TYPES[k].kind == undefined:
                p.defaults[k] = clone(TYPES[k].props or {})
        Object.keys(TYPES).forEach(each_k_30)
        return p
    # ---------- building the workspace (once) ----------
    def buildCodeUI():
        if CE.built:
            return
        CE.built = True
        ws = $("wsCode")
        ws.innerHTML = "<div id=\"ctop\"><div id=\"ctabs\"></div><div class=\"sp\"></div>" + "<button class=\"cbtn run\" id=\"crun\" title=\"Run the app (F5)\">" + ic("play") + "<span>Run</span></button><button class=\"cbtn stop\" id=\"cstop\" title=\"Stop (Shift+F5)\" disabled>" + ic("stop") + "<span>Stop</span></button><i class=\"csep\"></i>" + "<button class=\"cbtn dbg\" id=\"ccont\" title=\"Continue (F5)\" disabled>" + ic("play") + "</button><button class=\"cbtn dbg\" id=\"cover\" title=\"Step over (F10)\" disabled>" + ic("stepover") + "</button><button class=\"cbtn dbg\" id=\"cinto\" title=\"Step into (F11)\" disabled>" + ic("stepin") + "</button><button class=\"cbtn dbg\" id=\"cout2\" title=\"Step out (Shift+F11)\" disabled>" + ic("stepout") + "</button><i class=\"csep\"></i>" + "<button class=\"cbtn\" id=\"cfindb\" title=\"Find and replace (Ctrl+F)\">" + ic("search") + "</button><button class=\"cbtn\" id=\"cside\" title=\"Show or hide the app preview\">" + ic("panelR") + "</button></div>" + "<div id=\"cbody\"><div id=\"cedit\"><div id=\"cgut\"><div id=\"cgin\"></div></div><div id=\"cscroll\"><div id=\"chlw\"><pre id=\"chl\" aria-hidden=\"true\"></pre></div><textarea id=\"cta\" spellcheck=\"false\" autocapitalize=\"off\" autocomplete=\"off\" autocorrect=\"off\" wrap=\"off\" aria-label=\"Code editor\"></textarea></div>" + "<div id=\"cfind\" hidden><input id=\"cfq\" placeholder=\"Find\" autocomplete=\"off\"><input id=\"cfr\" placeholder=\"Replace with\" autocomplete=\"off\"><button class=\"cbtn\" id=\"cfn\" title=\"Next (Enter)\">Next</button><button class=\"cbtn\" id=\"cfa\" title=\"Replace all\">Replace all</button><span id=\"cfc\"></span><button class=\"cbtn\" id=\"cfx\" title=\"Close (Esc)\">" + ic("plus") + "</button></div><div id=\"cpop\" hidden></div></div>" + "<div class=\"split\" id=\"csp2\" title=\"Drag to resize\"></div><div id=\"cprev\"><div class=\"mh\"><b>App</b><span id=\"cst\">Not running</span></div><div id=\"cstage\"><div id=\"cscreen\"></div><div id=\"ctoast\"></div></div></div></div>" + "<div class=\"split h\" id=\"csp1\" title=\"Drag to resize\"></div>" + "<div id=\"cbot\"><div id=\"cbtabs\"><button data-b=\"console\" class=\"on\">" + ic("terminal") + "Console</button><button data-b=\"problems\">" + ic("warn") + "Problems <em id=\"cpn\">0</em></button><button data-b=\"vars\">" + ic("bug") + "Variables</button><div class=\"sp\"></div><button id=\"cclear\" title=\"Clear the console\">" + ic("trash") + "Clear</button></div>" + "<div id=\"cout\"></div><label id=\"cin\"><span>&rsaquo;</span><input id=\"cinput\" placeholder=\"Immediate window: type Python and press Enter (for example  2 + 2  or  Title.text = &quot;Hi&quot;)\" autocomplete=\"off\" spellcheck=\"false\"></label></div>"
        ta = $("cta")
        ta.addEventListener("input", onEdit)
        ta.addEventListener("scroll", syncScroll)
        ta.addEventListener("keydown", onKey)
        def on_click_25():
            closePop()
            caretInfo()
        ta.addEventListener("click", on_click_25)
        def on_keyup_2(e):
            if regex(r"Arrow|Home|End|Page", "").test(e.key):
                closePop()
                caretInfo()
        ta.addEventListener("keyup", on_keyup_2)
        def on_blur():
            return setTimeout(closePop, 120)
        ta.addEventListener("blur", on_blur)
        def on_paste(e):
            t = (e.clipboardData or window.clipboardData).getData("text")
            if t and regex(r"\t", "").test(t):
                e.preventDefault()
                insertText(t.replace(regex(r"\t", "g"), "    "))
        ta.addEventListener("paste", on_paste)
        def on_click_26(e):
            g = e.target.closest(".gl")
            if g:
                toggleBreak(+g.dataset.n)
        $("cgut").addEventListener("click", on_click_26)
        def on_wheel_2(e):
            ta.scrollTop += e.deltaY
            e.preventDefault()
        $("cgut").addEventListener("wheel", on_wheel_2, {"passive": False})
        def on_click_27():
            return runCode()
        $("crun").addEventListener("click", on_click_27)
        def on_click_28():
            return stopCode()
        $("cstop").addEventListener("click", on_click_28)
        def on_click_29():
            return stepP("run")
        $("ccont").addEventListener("click", on_click_29)
        def on_click_30():
            return stepP("over")
        $("cover").addEventListener("click", on_click_30)
        def on_click_31():
            return stepP("into")
        $("cinto").addEventListener("click", on_click_31)
        def on_click_32():
            return stepP("out")
        $("cout2").addEventListener("click", on_click_32)
        def on_click_33():
            return openFind()
        $("cfindb").addEventListener("click", on_click_33)
        def on_click_34():
            CE.side = not CE.side
            $("cprev").hidden = not CE.side
            $("csp2").hidden = not CE.side
            fitPreview()
        $("cside").addEventListener("click", on_click_34)
        def on_input_14():
            return findNext(False)
        $("cfq").addEventListener("input", on_input_14)
        def on_keydown_3(e):
            if e.key == "Enter":
                e.preventDefault()
                findNext(True, e.shiftKey)
            if e.key == "Escape":
                closeFind()
        $("cfq").addEventListener("keydown", on_keydown_3)
        def on_keydown_4(e):
            if e.key == "Enter":
                e.preventDefault()
                replaceOne()
            if e.key == "Escape":
                closeFind()
        $("cfr").addEventListener("keydown", on_keydown_4)
        def on_click_35():
            return findNext(True)
        $("cfn").addEventListener("click", on_click_35)
        $("cfa").addEventListener("click", replaceAll)
        $("cfx").addEventListener("click", closeFind)
        def on_click_36(e):
            b = e.target.closest("button")
            if not b:
                return
            if b.id == "cclear":
                $("cout").textContent = ""
                CE.cur = None
                return
            if b.dataset.b:
                CE.bottom = b.dataset.b
                drawBottom()
        $("cbtabs").addEventListener("click", on_click_36)
        $("cinput").addEventListener("keydown", onConsoleKey)
        def dragH(id, get, set, axis, min, max, key):
            h = $(id)
            def on_pointerdown_7(e):
                e.preventDefault()
                h.setPointerCapture(e.pointerId)
                s0 = e.clientY if axis == "y" else e.clientX
                v0 = get()
                def mv(ev):
                    set(Math.max(min, Math.min(max, v0 + (s0 - ev.clientY if axis == "y" else s0 - ev.clientX))))
                    fitPreview()
                def up():
                    h.removeEventListener("pointermove", mv)
                    h.removeEventListener("pointerup", up)
                    try:
                        localStorage.setItem(key, String(get()))
                    except Exception as x:
                        # private
                        pass
                h.addEventListener("pointermove", mv)
                h.addEventListener("pointerup", up)
            h.addEventListener("pointerdown", on_pointerdown_7)
        def drag_h_fn():
            return CE.bh
        def drag_h_fn_v(v):
            CE.bh = v
            ws.style.setProperty("--cbh", v + "px")
        dragH("csp1", drag_h_fn, drag_h_fn_v, "y", 100, 640, "omicron_code_bh")
        def drag_h_fn_2():
            return CE.sideW
        def drag_h_fn_v_2(v):
            CE.sideW = v
            ws.style.setProperty("--csw", v + "px")
        dragH("csp2", drag_h_fn_2, drag_h_fn_v_2, "x", 220, 900, "omicron_code_sw")
        ws.style.setProperty("--cbh", CE.bh + "px")
        ws.style.setProperty("--csw", CE.sideW + "px")
        if window.ResizeObserver:
            def fn_13():
                return fitPreview()
            ResizeObserver(fn_13).observe($("cprev"))
        def on_click_37(e):
            t = e.target.closest(".ctab")
            x = e.target.closest(".cx")
            add = e.target.closest(".cadd")
            if add:
                newUnit()
                return
            if x:
                e.stopPropagation()
                delUnit(x.parentNode.dataset.id)
                return
            if t:
                CE.unit = t.dataset.id
                loadUnit()
        $("ctabs").addEventListener("click", on_click_37)
        def on_dblclick_2(e):
            t = e.target.closest(".ctab")
            if t:
                renameUnit(t.dataset.id)
        $("ctabs").addEventListener("dblclick", on_dblclick_2)
    # ---------- units: the files of the project ----------
    def drawTabs():
        box = $("ctabs")
        box.textContent = ""
        def each_u_2(u, i):
            t = el("button", "ctab" + (" on" if u.id == CE.unit else ""), ic("code") + "<span>" + esc(u.name) + ".py</span>" + ("<i class=\"cx\" title=\"Delete this unit\">&times;</i>" if i > 0 else ""))
            t.type = "button"
            t.dataset.id = u.id
            t.title = "The first unit runs when the app starts. Double-click to rename." if i == 0 else "A module: other code can  import " + u.name
            box.appendChild(t)
        units().forEach(each_u_2)
        a = el("button", "cadd", ic("plus"))
        a.type = "button"
        a.title = "Add a code unit (a module you can import)"
        box.appendChild(a)
    def newUnit():
        raw = (prompt("Name of the new unit (letters, digits and _). Other code can then  import name") or "").trim()
        if not raw:
            return
        nm = raw.replace(regex(r"\.py$", ""), "")
        if not regex(r"^[A-Za-z_][A-Za-z0-9_]*$", "").test(nm) or unitByName(nm):
            say("That name is not allowed or is already used.")
            return
        u = {"id": "u" + Date.now() % 1e7, "name": nm, "code": "# " + nm + ": import it with  import " + nm + "\n\ndef hello():\n    return \"Hello from " + nm + "\"\n"}
        units().push(u)
        CE.unit = u.id
        store()
        loadUnit()
    def renameUnit(id):
        def find_x_8(x):
            return x.id == id
        u = units().find(find_x_8)
        if not u:
            return
        raw = (prompt("New name for this unit:", u.name) or "").trim().replace(regex(r"\.py$", ""), "")
        if not raw or raw == u.name:
            return
        if not regex(r"^[A-Za-z_][A-Za-z0-9_]*$", "").test(raw) or unitByName(raw):
            say("That name is not allowed or is already used.")
            return
        u.name = raw
        store()
        drawTabs()
        checkAll()
    def delUnit(id):
        def find_x_9(x):
            return x.id == id
        u = units().find(find_x_9)
        if not u or units()[0] == u:
            return
        if not confirm("Delete the unit \"" + u.name + "\"?"):
            return
        def keep_x_19(x):
            return x != u
        proj.code = units().filter(keep_x_19)
        CE.unit = proj.code[0].id
        store()
        loadUnit()
    def loadUnit():
        u = curUnit()
        ta = $("cta")
        ta.value = u.code
        drawTabs()
        highlight()
        checkAll()
        syncScroll()
    # ---------- highlighting ----------
    HL_RE = regex("(#[^\\n]*)|([rRbBuUfF]{0,2}(?:\"\"\"[\\s\\S]*?(?:\"\"\"|$)|'''[\\s\\S]*?(?:'''|$)))|([rRbBuUfF]{0,2}\"(?:\\\\.|[^\"\\\\\\n])*(?:\"|(?=\\n)|$)|[rRbBuUfF]{0,2}'(?:\\\\.|[^'\\\\\\n])*(?:'|(?=\\n)|$))|(\\b0[xXbBoO][0-9a-fA-F_]+\\b|\\b\\d[\\d_]*(?:\\.\\d*)?(?:[eE][+-]?\\d+)?\\b|\\.\\d+\\b)|(@[A-Za-z_][\\w.]*)|([A-Za-z_]\\w*)", "g")
    def tokenize(text):
        out = []
        def map_x_14(x):
            return x.ident
        nd = Set(nodeIdents().map(map_x_14))
        last = 0
        prevWord = ""
        let m
        HL_RE.lastIndex = 0
        while (m := HL_RE.exec(text)):
            if m.index > last:
                out.push([last, m.index, ""])
            cls = "com" if m[1] else ("str" if m[2] or m[3] else ("num" if m[4] else ("deco" if m[5] else "")))
            if m[6]:
                w = m[6]
                before = text[m.index - 1]
                cls = ("const" if regex(r"^(True|False|None)$", "").test(w) else "kw") if KW_SET.has(w) else ("fn" if prevWord == "def" else ("cls" if prevWord == "class" else ("at" if before == "." else ("self" if w == "self" or w == "cls" else ("nd" if nd.has(w) else ("app" if APP_NAMES.includes(w) else ("bi" if BI_SET.has(w) else "")))))))
                prevWord = w
            elif not m[1] and m[0].trim():
                prevWord = ""
            out.push([m.index, m.index + m[0].length, cls])
            last = m.index + m[0].length
            if m[0].length == 0:
                HL_RE.lastIndex += 1
        if last < text.length:
            out.push([last, text.length, ""])
        return out
    def highlight():
        ta = $("cta")
        text = ta.value
        toks = tokenize(text)
        CE.tokens = toks
        lines = [""]
        li = 0
        def each_7([a, b, c]):
            parts = text.slice(a, b).split("\n")
            def each_p_4(p, i):
                if i > 0:
                    li += 1
                    lines[li] = ""
                if p:
                    lines[li] += "<span class=\"t-" + c + "\">" + esc(p) + "</span>" if c else esc(p)
            parts.forEach(each_p_4)
        toks.forEach(each_7)
        u = curUnit()
        pl = CE.paused.line if CE.paused and CE.paused.file == u.name else 0
        el0 = CE.errLine.line if CE.errLine and CE.errLine.file == u.name else 0
        bad = {}
        def each_p_5(p):
            if p.unit == u.name:
                bad[p.line] = "error" if bad[p.line] == "error" else p.kind
        CE.problems.forEach(each_p_5)
        def map_h(h, i):
            return "<span class=\"l" + (" paused" if i + 1 == pl else "") + (" errl" if i + 1 == el0 else "") + (" p-" + bad[i + 1] if bad[i + 1] else "") + (" cur" if i + 1 == CE.line else "") + "\">" + (h or " ") + "</span>"
        $("chl").innerHTML = lines.map(map_h).join("")
        drawGutter(lines.length, pl, bad)
    def drawGutter(n, pl, bad):
        def keep_b(b):
            return b.startsWith(u.name + ":")
        def map_b(b):
            return +b.split(":")[1]
        u = curUnit()
        bp = Set(breaks().filter(keep_b).map(map_b))
        g = $("cgin")
        h = ""
        cfor let i = 1; i <= n; i += 1:
            h += "<div class=\"gl" + (" bp" if bp.has(i) else "") + (" pa" if i == pl else "") + (" p-" + bad[i] if bad and bad[i] else "") + "\" data-n=\"" + i + "\"><i></i><b>" + i + "</b></div>"
        g.innerHTML = h
        g.style.transform = "translateY(" + -$("cta").scrollTop + "px)"
    def syncScroll():
        ta = $("cta")
        $("chl").style.transform = "translate(" + -ta.scrollLeft + "px," + -ta.scrollTop + "px)"
        $("cgin").style.transform = "translateY(" + -ta.scrollTop + "px)"
        closePop()
    def caretInfo():
        ta = $("cta")
        l = ta.value.slice(0, ta.selectionStart).split("\n").length
        if l != CE.line:
            CE.line = l
            cur = $("chl").querySelector(".cur")
            if cur:
                cur.classList.remove("cur")
            ls = $("chl").children[l - 1]
            if ls:
                ls.classList.add("cur")
    def breaks():
        if not proj.breaks:
            proj.breaks = []
        return proj.breaks
    def toggleBreak(n):
        u = curUnit()
        k = u.name + ":" + n
        b = breaks()
        i = b.indexOf(k)
        if i >= 0:
            b.splice(i, 1)
        else:
            b.push(k)
        store()
        highlight()
        if CE.running and CE.running.ripple():
            CE.running.ripple().setBreakpoints(b)
    # ---------- editing ----------
    def insertText(t):
        ta = $("cta")
        ta.focus()
        ok = False
        try:
            ok = document.execCommand("insertText", False, t)
        except Exception as e:
            ok = False
        if not ok:
            ta.setRangeText(t, ta.selectionStart, ta.selectionEnd, "end")
            ta.dispatchEvent(Event("input", {"bubbles": True}))
    def replaceRange(a, b, t, selA, selB):
        ta = $("cta")
        ta.focus()
        ta.setSelectionRange(a, b)
        insertText(t)
        if selA != None:
            ta.setSelectionRange(selA, selA if selB == None else selB)
    editT = 0
    def onEdit():
        ta = $("cta")
        u = curUnit()
        before = u.code
        u.code = ta.value
        store()
        # breakpoints move with the lines when lines are added or removed above them
        const dl = ta.value.split("\n").length - before.split("\n").length
        if dl != 0 and breaks().length:
            at = ta.value.slice(0, ta.selectionStart).split("\n").length
            def map_k_4(k):
                n, l = k.split(":")
                return n + ":" + Math.max(1, +l + dl) if n == u.name and +l > at - (dl if dl > 0 else 0) else k
            proj.breaks = breaks().map(map_k_4)
        CE.errLine = None
        highlight()
        caretInfo()
        clearTimeout(editT)
        def later_10():
            checkAll()
        editT = setTimeout(later_10, 450)
        popFor()
    def lineInfo():
        ta = $("cta")
        v = ta.value
        const s = ta.selectionStart
        ls = v.lastIndexOf("\n", s - 1) + 1
        le = v.indexOf("\n", ta.selectionEnd)
        if le < 0:
            le = v.length
        return {"v": v, "s": s, "ls": ls, "le": le}
    def onKey(e):
        ta = $("cta")
        mod = e.metaKey or e.ctrlKey
        if CE.pop:
            if e.key == "ArrowDown":
                e.preventDefault()
                movePop(1)
                return
            if e.key == "ArrowUp":
                e.preventDefault()
                movePop(-1)
                return
            if e.key == "Enter" or e.key == "Tab":
                e.preventDefault()
                acceptPop()
                return
            if e.key == "Escape":
                e.preventDefault()
                closePop()
                return
        if e.key == "F5" or mod and e.key == "Enter":
            e.preventDefault()
            if e.shiftKey:
                stopCode()
            elif CE.paused:
                stepP("run")
            else:
                runCode()
            return
        if e.key == "F9":
            e.preventDefault()
            toggleBreak(CE.line)
            return
        if e.key == "F10":
            e.preventDefault()
            stepP("over")
            return
        if e.key == "F11":
            e.preventDefault()
            stepP("out" if e.shiftKey else "into")
            return
        if mod and e.key.toLowerCase() == "s":
            e.preventDefault()
            store()
            say("Saved in this browser. Use File > Save to keep a file.")
            return
        if mod and e.key.toLowerCase() == "f":
            e.preventDefault()
            openFind()
            return
        if mod and e.code == "Space":
            e.preventDefault()
            popFor(True)
            return
        if mod and e.key == "/":
            e.preventDefault()
            toggleComment()
            return
        if mod and e.key.toLowerCase() == "d":
            e.preventDefault()
            const L = lineInfo()
            replaceRange(L.le, L.le, "\n" + L.v.slice(L.ls, L.le))
            return
        if e.key == "Tab":
            e.preventDefault()
            const L = lineInfo()
            ta2 = ta
            if ta2.selectionStart != ta2.selectionEnd or e.shiftKey:
                block = L.v.slice(L.ls, L.le)
                lines = block.split("\n")
                def map_l_6(l):
                    return l.replace(regex(r"^ {1,4}", ""), "") if e.shiftKey else "    " + l
                out = lines.map(map_l_6).join("\n")
                const a = ta2.selectionStart
                b = ta2.selectionEnd
                replaceRange(L.ls, L.le, out)
                d0 = -Math.min(4, (lines[0].match(regex(r"^ *", "")) or [""])[0].length) if e.shiftKey else 4
                ta2.setSelectionRange(Math.max(L.ls, a + d0), L.ls + out.length - (0 if b >= L.le else 0))
                return
            col = ta2.selectionStart - L.ls
            insertText(" ".repeat(4 - col % 4))
            return
        if e.key == "Enter" and not mod:
            const L = lineInfo()
            const before = L.v.slice(L.ls, ta.selectionStart)
            ind = (before.match(regex(r"^ *", "")) or [""])[0]
            more = "    " if regex(r"[:(\[{]\s*$", "").test(before) and not regex(r"#", "").test(before.replace(regex("([\"']).*?\\1", "g"), "")) else ""
            nxt = L.v[ta.selectionStart]
            pair = {"(": ")", "[": "]", "{": "}"}[before.trim().slice(-1)]
            if pair and nxt == pair and ta.selectionStart == ta.selectionEnd:
                e.preventDefault()
                const p = ta.selectionStart
                insertText("\n" + ind + "    \n" + ind)
                ta.setSelectionRange(p + 1 + ind.length + 4, p + 1 + ind.length + 4)
                return
            e.preventDefault()
            insertText("\n" + ind + more)
            return
        if e.key == "Backspace" and ta.selectionStart == ta.selectionEnd and not mod:
            const L = lineInfo()
            const before = L.v.slice(L.ls, ta.selectionStart)
            if before.length and regex(r"^ +$", "").test(before):
                e.preventDefault()
                k = before.length % 4 or 4
                replaceRange(ta.selectionStart - k, ta.selectionStart, "")
                return
            const p = ta.selectionStart
            const pr = L.v[p - 1]
            const nx = L.v[p]
            if pr and nx and {"(": ")", "[": "]", "{": "}", "\"": "\"", "'": "'"}[pr] == nx:
                e.preventDefault()
                replaceRange(p - 1, p + 1, "")
                return
        if not mod and not e.altKey and e.key.length == 1:
            const p = ta.selectionStart
            const nx = ta.value[p]
            const sel = ta.selectionStart != ta.selectionEnd
            if ")]}".includes(e.key) and nx == e.key and not sel:
                e.preventDefault()
                ta.setSelectionRange(p + 1, p + 1)
                return
            if (e.key == "\"" or e.key == "'") and not sel:
                const pr = ta.value[p - 1]
                if nx == e.key:
                    e.preventDefault()
                    ta.setSelectionRange(p + 1, p + 1)
                    return
                if not regex("[\\w\"']", "").test(pr or " ") and (not nx or regex(r"[\s)\]},:]", "").test(nx)):
                    e.preventDefault()
                    insertText(e.key + e.key)
                    ta.setSelectionRange(p + 1, p + 1)
                    return
            close = {"(": ")", "[": "]", "{": "}"}[e.key]
            if close:
                if sel:
                    e.preventDefault()
                    t = ta.value.slice(ta.selectionStart, ta.selectionEnd)
                    const a = ta.selectionStart
                    insertText(e.key + t + close)
                    ta.setSelectionRange(a + 1, a + 1 + t.length)
                    return
                if not nx or regex(r"[\s)\]},:]", "").test(nx):
                    e.preventDefault()
                    insertText(e.key + close)
                    ta.setSelectionRange(p + 1, p + 1)
                    return
    def toggleComment():
        def all_l(l):
            return not l.trim() or regex(r"^\s*#", "").test(l)
        ta = $("cta")
        L = lineInfo()
        lines = L.v.slice(L.ls, L.le).split("\n")
        all = lines.every(all_l)
        def map_l_7(l):
            return l if not l.trim() else (l.replace(regex(r"^(\s*)# ?", ""), "$1") if all else l.replace(regex(r"^(\s*)", ""), "$1# "))
        out = lines.map(map_l_7).join("\n")
        a = ta.selectionStart
        replaceRange(L.ls, L.le, out)
        ta.setSelectionRange(L.ls, L.ls + out.length)
        void a
    def goTo(unitName, line):
        u = unitByName(unitName) or units()[0]
        if not u:
            return
        if mode != "code":
            setMode("code")
        buildCodeUI()
        if CE.unit != u.id:
            CE.unit = u.id
            loadUnit()
        ta = $("cta")
        v = ta.value.split("\n")
        pos = 0
        cfor let i = 0; i < Math.min(line - 1, v.length); i += 1:
            pos += v[i].length + 1
        ta.focus()
        ta.setSelectionRange(pos, pos + (v[line - 1] or "").length)
        ta.scrollTop = Math.max(0, (line - 6) * 20)
        syncScroll()
        caretInfo()
    # ---------- autocomplete ----------
    def wordAt():
        ta = $("cta")
        v = ta.value
        p = ta.selectionStart
        m = regex(r"[A-Za-z_]\w*$", "").exec(v.slice(Math.max(0, p - 60), p))
        w = m[0] if m else ""
        return {"w": w, "start": p - w.length, "p": p, "v": v}
    def inStringOrComment(p):
        for a, b, c in CE.tokens:
            if p > a and p <= b and (c == "com" or c == "str"):
                t = $("cta").value.slice(a, b)
                return not (c == "str" and regex(r"^[fF]", "").test(t) and False)
        return False
    def userNames(v):
        o = Set()
        let m
        re = regex(r"^[ \t]*(?:def|class)[ \t]+([A-Za-z_]\w*)|^[ \t]*([A-Za-z_]\w*)[ \t]*(?::[^=\n]+)?=(?!=)|\bfor[ \t]+([A-Za-z_]\w*)|\bas[ \t]+([A-Za-z_]\w*)|^[ \t]*import[ \t]+([A-Za-z_]\w*)|^[ \t]*from[ \t]+\w+[ \t]+import[ \t]+(.+)$", "gm")
        while (m := re.exec(v)):
            if m[6]:
                def each_x_30(x):
                    return o.add(x.trim().split(regex(r"\s+as\s+", "")).pop())
                m[6].split(",").forEach(each_x_30)
            else:
                o.add(m[1] or m[2] or m[3] or m[4] or m[5])
        pr = regex(r"def[ \t]+\w+\(([^)]*)\)", "g")
        while (m := pr.exec(v)):
            def each_x_31(x):
                n = x.replace(regex(r"[*:=].*$", ""), "").replace(regex(r"\*", "g"), "").trim()
                if n:
                    o.add(n)
            m[1].split(",").forEach(each_x_31)
        return Array.from(o).filter(Boolean)
    def allUserNames():
        o = Set()
        def each_u_3(u):
            def each_x_32(x):
                return o.add(x)
            return userNames(u.code).forEach(each_x_32)
        units().forEach(each_u_3)
        return Array.from(o)
    def sigOf(name):
        re = RegExp("^[ \\t]*def[ \\t]+" + name + "\\(([^)]*)\\)", "m")
        for u in units():
            m = re.exec(u.code)
            if m:
                return "(" + m[1] + ")"
        return ""
    def popFor(force):
        ta = $("cta")
        if ta.selectionStart != ta.selectionEnd:
            return closePop()
        js(r"""const { w, start, p, v } = wordAt();""")
        declare w, start, p, v
        if inStringOrComment(p):
            return closePop()
        before = v.slice(0, start)
        line = before.slice(before.lastIndexOf("\n") + 1)
        last = before.slice(-1)
        items = []
        def add(label, kind, detail, ins):
            return items.push({"label": label, "kind": kind, "detail": detail or "", "ins": ins or label})
        imp = regex(r"^[ \t]*(?:import|from)[ \t]+(\w*)$", "").exec(line + w)
        frm = regex(r"^[ \t]*from[ \t]+(\w+)[ \t]+import[ \t]+(?:[\w, ]*,[ \t]*)?$", "").exec(line)
        if last == "." and not regex(r"^\s*(from|import)\b", "").test(line):
            m = regex(r"([A-Za-z_][\w]*)((?:\.[A-Za-z_]\w*)*)\.$", "").exec(before)
            if not m:
                return closePop()
            root = m[1]
            chain = m[2]
            def find_x_10(x):
                return x.ident == root
            nd = nodeIdents().find(find_x_10)
            if not chain and root == "app":
                def each_k_31(k):
                    return add(k, "fn" if regex(r"^(say|emit|on|after|every|node|create|stop|beep)$", "").test(k) else "prop", APP_MEMBERS[k])
                Object.keys(APP_MEMBERS).forEach(each_k_31)
            elif not chain and root == "vars":
                def each_k_32(k):
                    return add(k, "prop", "variable")
                Object.keys(proj.vars or {}).forEach(each_k_32)
                add("keys", "fn", "")
            elif not chain and MOD_MEMBERS[root]:
                def each_k_33(k):
                    return add(k, "const" if regex(r"^[A-Z_]+$", "").test(k) or regex(r"^(pi|e|tau|inf|nan)$", "").test(k) else "fn", root)
                MOD_MEMBERS[root].forEach(each_k_33)
            elif root == "self" and not chain:
                const seen = Set()
                let mm
                re = regex(r"self\.([A-Za-z_]\w*)\s*(?:[+\-*\/]?=(?!=)|:)", "g")
                while (mm := re.exec(v)):
                    seen.add(mm[1])
                dm = regex(r"^[ \t]+def[ \t]+([A-Za-z_]\w*)\(self", "gm")
                while (mm := dm.exec(v)):
                    seen.add(mm[1])
                def each_k_34(k):
                    return add(k, "prop", "self")
                seen.forEach(each_k_34)
            elif nd and (not chain or regex(r"^\.(parent|children)$", "").test(chain) or True):
                T = TYPES[nd.n.type]
                def each_k_35(k):
                    return add(k, "fn", NODE_METHODS[k])
                Object.keys(NODE_METHODS).forEach(each_k_35)
                def keep_k_9(k):
                    return not regex(r"^(pos|dim|anchor|free)$", "").test(k)
                def each_k_36(k):
                    return add(k, "prop", T.name)
                Object.keys(T.props or {}).filter(keep_k_9).forEach(each_k_36)
                def each_k_37(k):
                    def any_i_2(i):
                        return i.label == k
                    if not items.some(any_i_2):
                        add(k, "prop", "")
                NODE_ALWAYS.forEach(each_k_37)
            else:
                def each_t_3(t):
                    def each_k_38(k):
                        def any_i_3(i):
                            return i.label == k
                        if not items.some(any_i_3):
                            add(k, "fn", t)
                    return (RPL.methodNames[t] if RPL else []).forEach(each_k_38)
                ["str", "list", "dict", "set"].forEach(each_t_3)
        elif frm:
            def each_k_39(k):
                return add(k, "fn", frm[1])
            (MOD_MEMBERS[frm[1]] or []).forEach(each_k_39)
            um = unitByName(frm[1])
            if um:
                def each_k_40(k):
                    return add(k, "prop", um.name)
                userNames(um.code).forEach(each_k_40)
        elif imp:
            def keep_k_10(k):
                return not regex(r"^(storage)$", "").test(k)
            def each_k_41(k):
                return add(k, "mod", "module")
            Object.keys(MOD_MEMBERS).filter(keep_k_10).forEach(each_k_41)
            def each_u_4(u):
                return add(u.name, "mod", "your unit")
            units().slice(1).forEach(each_u_4)
        else:
            if not w and not force:
                return closePop()
            def each_k_42(k):
                return add(k, "kw", "keyword")
            KW_SET.forEach(each_k_42)
            def each_k_43(k):
                if not regex(r"^[A-Z]", "").test(k) or regex(r"^(Exception|ValueError|TypeError|KeyError|IndexError|RuntimeError)$", "").test(k):
                    add(k, "fn", "built-in")
            BI_SET.forEach(each_k_43)
            def each_k_44(k):
                return add(k, "prop", "in your code" + (" " + sigOf(k) if sigOf(k) else ""))
            allUserNames().forEach(each_k_44)
            def each_x_33(x):
                return add(x.ident, "node", TYPES[x.n.type].name)
            nodeIdents().forEach(each_x_33)
            def each_k_45(k):
                return add(k, "app", "app")
            APP_NAMES.forEach(each_k_45)
        q = w.toLowerCase()
        const seen = Set()
        def keep_i(i):
            if seen.has(i.label):
                return False
            seen.add(i.label)
            l = i.label.toLowerCase()
            return not q or l.startsWith(q) or q.length > 1 and l.includes(q)
        def compare_a_3(a, b):
            as_ = 0 if a.label.toLowerCase().startsWith(q) else 1
            bs = 0 if b.label.toLowerCase().startsWith(q) else 1
            return as_ - bs or a.label.length - b.label.length or a.label.localeCompare(b.label)
        items = items.filter(keep_i).sort(compare_a_3).slice(0, 14)
        if not items.length or items.length == 1 and items[0].label == w:
            return closePop()
        showPop(items, start, w)
    KIND_ICON = {"kw": "k", "fn": "ƒ", "prop": "p", "node": "o", "app": "a", "mod": "m", "const": "c"}
    def showPop(items, start, w):
        pop = $("cpop")
        ta = $("cta")
        pop.textContent = ""
        def each_it(it, i):
            r = el("div", "pi" + (" on" if i == 0 else ""), "<i class=\"k-" + it.kind + "\">" + (KIND_ICON[it.kind] or "·") + "</i><b>" + esc(it.label) + "</b><em>" + esc(it.detail) + "</em>")
            def on_mousedown(e):
                e.preventDefault()
                CE.pop.i = i
                acceptPop()
            r.addEventListener("mousedown", on_mousedown)
            pop.appendChild(r)
        items.forEach(each_it)
        CE.pop = {"items": items, "i": 0, "start": start, "w": w}
        v = ta.value.slice(0, start)
        ln = v.split("\n")
        row = ln.length - 1
        col = ln[row].length
        cw = charW()
        pop.hidden = False
        ed = $("cedit").getBoundingClientRect()
        x = 14 + col * cw - ta.scrollLeft
        y = 14 + (row + 1) * 20 - ta.scrollTop
        pop.style.left = Math.max(4, Math.min(x + 52, ed.width - 290)) + "px"
        pop.style.top = Math.min(y + 2, ed.height - 40) + "px"
        if y > ed.height - 260:
            pop.style.top = Math.max(4, y - 20 - pop.offsetHeight) + "px"
    CW = 0
    def charW():
        if CW:
            return CW
        const s = el("span", "", "mmmmmmmmmm")
        s.style.cssText = "position:absolute;visibility:hidden;white-space:pre;font:13px/20px ui-monospace,Menlo,Consolas,monospace"
        document.body.appendChild(s)
        CW = s.getBoundingClientRect().width / 10 or 7.8
        s.remove()
        return CW
    def closePop():
        CE.pop = None
        p = $("cpop")
        if p:
            p.hidden = True
    def movePop(d):
        P = CE.pop
        if not P:
            return
        P.i = (P.i + d + P.items.length) % P.items.length
        def each_c_6(c, i):
            return c.classList.toggle("on", i == P.i)
        [*$("cpop").children].forEach(each_c_6)
        c = $("cpop").children[P.i]
        if c and c.scrollIntoView:
            c.scrollIntoView({"block": "nearest"})
    def acceptPop():
        P = CE.pop
        if not P:
            return
        it = P.items[P.i]
        ta = $("cta")
        end = ta.selectionStart
        ins = it.ins
        if it.kind == "fn" and not regex(r"^[A-Z]", "").test(it.label) and not regex(r"^\s*(import|from)\b", "").test(ta.value.slice(ta.value.lastIndexOf("\n", P.start) + 1, P.start)):
            ins += "()"
        closePop()
        replaceRange(P.start, end, ins)
        if ins.endsWith("()"):
            p = P.start + ins.length - 1
            ta.setSelectionRange(p, p)
    # ---------- find and replace ----------
    def openFind():
        f = $("cfind")
        f.hidden = False
        ta = $("cta")
        const sel = ta.value.slice(ta.selectionStart, ta.selectionEnd)
        if sel and not sel.includes("\n"):
            $("cfq").value = sel
        $("cfq").focus()
        $("cfq").select()
        findNext(False)
    def closeFind():
        $("cfind").hidden = True
        $("cta").focus()
    def findNext(advance, back):
        ta = $("cta")
        q = $("cfq").value
        v = ta.value
        if not q:
            $("cfc").textContent = ""
            return
        idx = []
        i = -1
        while (i := v.indexOf(q, i + 1)) >= 0:
            idx.push(i)
        $("cfc").textContent = idx.length + (" match" if idx.length == 1 else " matches")
        if not idx.length:
            return
        from_ = (ta.selectionStart - 1 if back else ta.selectionEnd) if advance else ta.selectionStart
        def find_x_11(x):
            return x < from_
        def find_x_12(x):
            return x >= from_
        let pick = [*idx].reverse().find(find_x_11) if back else idx.find(find_x_12)
        if pick == None:
            pick = idx[idx.length - 1] if back else idx[0]
        ta.setSelectionRange(pick, pick + q.length)
        line = v.slice(0, pick).split("\n").length
        if (line - 1) * 20 < ta.scrollTop or line * 20 > ta.scrollTop + ta.clientHeight - 20:
            ta.scrollTop = Math.max(0, (line - 5) * 20)
        syncScroll()
        caretInfo()
    def replaceOne():
        ta = $("cta")
        q = $("cfq").value
        if not q:
            return
        if ta.value.slice(ta.selectionStart, ta.selectionEnd) == q:
            replaceRange(ta.selectionStart, ta.selectionEnd, $("cfr").value)
        findNext(True)
    def replaceAll():
        ta = $("cta")
        q = $("cfq").value
        if not q:
            return
        n = ta.value.split(q).length - 1
        replaceRange(0, ta.value.length, ta.value.split(q).join($("cfr").value))
        $("cfc").textContent = n + " replaced"
    # ---------- checking while you type ----------
    def checkAll():
        if not RPL:
            return
        def map_x_15(x):
            return x.ident
        probs = []
        known = APP_NAMES.concat(nodeIdents().map(map_x_15))
        def each_u_5(u):
            ast = None
            try:
                ast = RPL.parse(u.code)
            except Exception as e:
                if e and e.rpSyntax:
                    probs.push({"unit": u.name, "line": e.line, "col": e.col, "kind": "error", "message": "SyntaxError: " + e.message})
                else:
                    raise e
            if ast:
                def each_w(w):
                    return probs.push({"unit": u.name, "line": w.line, "kind": "warning", "message": w.message})
                RPL.lint(ast, known).forEach(each_w)
        units().forEach(each_u_5)
        CE.problems = probs
        n = probs.length
        b = $("cpn")
        if b:
            b.textContent = n
            def any_p_6(p):
                return p.kind == "error"
            b.className = "bad" if probs.some(any_p_6) else ("warn" if n else "")
        highlight()
        if CE.bottom == "problems":
            drawBottom()
    # ---------- the console ----------
    def conLine(kind, text, loc, nolog):
        let e = None
        if not nolog:
            CE.log = CE.log or []
            e = {"k": kind, "t": text, "loc": loc}
            CE.log.push(e)
            if CE.log.length > 1500:
                CE.log.shift()
        out = $("cout")
        if not out or CE.bottom != "console":
            return {"e": e}
        stick = out.scrollTop + out.clientHeight >= out.scrollHeight - 24
        d = el("div", "cl " + kind)
        if loc:
            d.classList.add("go")
            def on_click_38():
                return goTo(loc.file, loc.line)
            d.addEventListener("click", on_click_38)
            d.title = "Jump to " + loc.file + ", line " + loc.line
        d.textContent = text
        out.appendChild(d)
        while out.children.length > 1500:
            out.removeChild(out.firstChild)
        if stick:
            out.scrollTop = out.scrollHeight
        return {"d": d, "e": e}
    def conWrite(text, kind):
        parts = String(text).split("\n")
        out = $("cout")
        def each_p_6(p, i):
            if i == parts.length - 1 and p == "":
                CE.cur = None
                return
            if not CE.cur:
                CE.cur = conLine("err" if kind == "err" else "out", "")
            c = CE.cur
            if c.e:
                c.e.t += p
            if c.d:
                c.d.textContent += p
            if i < parts.length - 1:
                CE.cur = None
        parts.forEach(each_p_6)
        if out and CE.bottom == "console":
            out.scrollTop = out.scrollHeight
    def conFault(info):
        CE.cur = None
        if CE.bottom != "console":
            CE.bottom = "console"
            drawBottom()
        first = info.text.split("\n")
        def each_ln(ln, i):
            m = regex(r'^\s*File "([^"]+)", line (\d+)', "").exec(ln)
            conLine("err bold" if i == first.length - 1 else "err", ln, {"file": m[1], "line": +m[2]} if m else None)
        first.forEach(each_ln)
        if info.file and info.line:
            CE.errLine = {"file": info.file, "line": info.line}
            if mode == "code":
                highlight()
    def drawBottom():
        def each_b_6(b):
            if b.dataset.b:
                b.classList.toggle("on", b.dataset.b == CE.bottom)
        [*$("cbtabs").children].forEach(each_b_6)
        out = $("cout")
        $("cin").hidden = CE.bottom == "problems" and False
        clearInterval(CE.liveT)
        if CE.bottom == "console":
            out.className = ""
            out.textContent = ""
            CE.cur = None
            def each_l_3(l):
                return conLine(l.k, l.t, l.loc, True)
            (CE.log or []).forEach(each_l_3)
            out.scrollTop = out.scrollHeight
            return
        CE.log = CE.log or []
        out.className = "panel2"
        if CE.bottom == "problems":
            out.textContent = ""
            if not CE.problems.length:
                out.appendChild(el("p", "note", "No problems found. Nice!"))
                return
            def each_p_7(p):
                r = el("div", "pr " + p.kind, "<i></i><b>" + esc(p.message) + "</b><em>" + esc(p.unit) + ".py : line " + p.line + "</em>")
                def on_click_39():
                    return goTo(p.unit, p.line)
                r.addEventListener("click", on_click_39)
                out.appendChild(r)
            CE.problems.forEach(each_p_7)
            return
        if CE.bottom == "vars":
            drawVars()
            def every_4():
                if CE.bottom == "vars" and not CE.paused:
                    drawVars()
            CE.liveT = setInterval(every_4, 700)
    def drawVars():
        out = $("cout")
        if CE.bottom != "vars":
            return
        ip = CE.running and CE.running.ripple()
        out.textContent = ""
        if not ip:
            out.appendChild(el("p", "note", "Run the app (F5) to watch its variables here. Click a line number in the editor to set a breakpoint, and the app will stop there."))
            return
        if CE.paused:
            st = el("div", "stk", "<b>Paused</b> in " + esc(CE.paused.file) + ", line " + CE.paused.line)
            out.appendChild(st)
            def each_f_7(f):
                r = el("div", "pr", "<i></i><b>" + esc(f.fn) + "</b><em>" + esc(f.file) + ".py : line " + f.line + "</em>")
                def on_click_40():
                    return goTo(f.file, f.line)
                r.addEventListener("click", on_click_40)
                out.appendChild(r)
            CE.paused.stack.slice().reverse().forEach(each_f_7)
        vs = ip.scopeVars(CE.paused.scope if CE.paused else None)
        if not vs.length:
            out.appendChild(el("p", "note", "No variables yet."))
            return
        t = el("table", "vt", "<tr><th>Name</th><th>Value</th><th>Type</th></tr>")
        def each_v_2(v):
            r = el("tr", v.scope)
            r.innerHTML = "<td>" + esc(v.name) + "</td><td>" + esc(v.value) + "</td><td>" + esc(v.type) + "</td>"
            t.appendChild(r)
        vs.forEach(each_v_2)
        out.appendChild(t)
    def onConsoleKey(e):
        inp = $("cinput")
        if e.key == "ArrowUp":
            e.preventDefault()
            if CE.hi > 0:
                CE.hi -= 1
            inp.value = CE.hist[CE.hi] or ""
            return
        if e.key == "ArrowDown":
            e.preventDefault()
            if CE.hi < CE.hist.length:
                CE.hi += 1
            inp.value = CE.hist[CE.hi] or ""
            return
        if e.key != "Enter":
            return
        src = inp.value
        inp.value = ""
        if CE.askResolve:
            r = CE.askResolve
            CE.askResolve = None
            inp.placeholder = CE.askHold
            conLine("in", src)
            r(src)
            return
        if not src.trim():
            return
        CE.hist.push(src)
        CE.hi = CE.hist.length
        CE.bottom = "console"
        drawBottom()
        conLine("in", "›  " + src)
        ip = CE.running and CE.running.ripple()
        let scope
        if ip:
            if CE.paused:
                scope = CE.paused.scope
        else:
            if not CE.repl:
                R = OmiRipple()
                def out_4(t, k):
                    return conWrite(t, k)
                def error_3(i):
                    return conFault(i)
                CE.repl = new R.Interp({"out": out_4, "error": error_3})
                CE.replR = R
            ip = CE.repl
        let p
        try:
            p = ip.evalLine(src, scope)
        except Exception as x:
            i = ip.formatError(x)
            conLine("err", i.text if i else String(x))
            return
        def then_r_2(r):
            if r and r.text != None:
                conLine("res", r.text)
            if CE.paused:
                drawVars()
        def then_x(x):
            const i = ip.formatError(x)
            if i:
                conLine("err", i.text)
        p.then(then_r_2, then_x)
    # ---------- running, stopping, stepping ----------
    def appOpts(extra):
        def print_2(t, k):
            return conWrite(t, k)
        def fault_2(i):
            conFault(i)
        def say_4(m):
            return codeSay(m)
        def error_4(e):
            conLine("err", "Oops: " + e.message)
            codeSay("Oops: " + e.message)
        def ask_3(p):
            def fn_ok_4(ok):
                if mode != "code":
                    ok(window.prompt(p) or "")
                    return
                CE.bottom = "console"
                drawBottom()
                conLine("out", p)
                CE.askHold = $("cinput").placeholder
                $("cinput").placeholder = "The app asks: " + p
                $("cinput").focus()
                CE.askResolve = ok
            return Promise(fn_ok_4)
        return Object.assign({"print": print_2, "fault": fault_2, "say": say_4, "error": error_4, "ask": ask_3}, extra or {})
    def codeSay(m):
        t = $("ctoast")
        if not t:
            return
        t.textContent = m
        t.classList.add("on")
        clearTimeout(codeSay.t)
        def later_11():
            return t.classList.remove("on")
        codeSay.t = setTimeout(later_11, 2600)
    def fitPreview():
        const s = $("cscreen")
        box = $("cstage")
        if not s or not box or box.offsetParent is null:
            return
        w = $("cprev").clientWidth - 16
        if w < 40:
            return
        sc = w / DW
        box.style.width = w + "px"
        box.style.height = Math.round(DH * sc) + "px"
        s.style.transform = "scale(" + sc + ")"
    def drawCodePreview():
        if CE.running or not CE.built:
            return
        const s = $("cscreen")
        fitPreview()
        def say_5():
            pass
        def error_5():
            pass
        OmiRT(runCopy(), s, {"design": True, "say": say_5, "error": error_5})
    def runCode():
        if not RPL:
            say("The Ripple language did not load.")
            return
        checkAll()
        def keep_p_3(p):
            return p.kind == "error"
        errs = CE.problems.filter(keep_p_3)
        if errs.length:
            CE.bottom = "problems"
            drawBottom()
            goTo(errs[0].unit, errs[0].line)
            say("Fix the error first: " + errs[0].message)
            return
        stopCode(True)
        closeTest()
        stopMini(True)
        CE.errLine = None
        CE.log = []
        CE.cur = None
        CE.bottom = "console"
        drawBottom()
        conLine("info", "— Running " + (proj.name or "app") + " —")
        fitPreview()
        const s = $("cscreen")
        $("cst").textContent = "Running"
        $("cstop").disabled = False
        $("crun").classList.add("on")
        def stopped_2():
            conLine("info", "— The app stopped itself —")
            stopCode(True)
        CE.running = OmiRT(runCopy(), s, appOpts({"debug": {"breakpoints": breaks()}, "onPause": onPause, "stopped": stopped_2}))
    def stopCode(quiet):
        if CE.running:
            CE.running.stop()
            CE.running = None
            if not quiet:
                conLine("info", "— Stopped —")
        CE.paused = None
        if CE.askResolve:
            CE.askResolve("")
            CE.askResolve = None
            if $("cinput"):
                $("cinput").placeholder = CE.askHold or ""
        if not CE.built:
            return
        $("cst").textContent = "Not running"
        $("cstop").disabled = True
        $("crun").classList.remove("on")
        setDbgButtons(False)
        if not quiet:
            drawCodePreview()
            highlight()
    def onPause(p):
        CE.paused = p
        setDbgButtons(True)
        $("cst").textContent = "Paused"
        if mode != "code":
            setMode("code")
        goTo(p.file, p.line)
        CE.bottom = "vars"
        drawBottom()
        highlight()
    def stepP(m):
        p = CE.paused
        if not p:
            return
        CE.paused = None
        setDbgButtons(False)
        $("cst").textContent = "Running"
        p.resume(m)
        highlight()
    def setDbgButtons(on):
        def each_i(i):
            if $(i):
                $(i).disabled = not on
        ["ccont", "cover", "cinto", "cout2"].forEach(each_i)
    # ---------- the left panel in the Code workspace: snippets, objects, reference ----------
    SNIPPETS = [["When a button is clicked", "def Button_clicked():\n    Label.text = \"You clicked me!\"\n"], ["When text changes", "def Input_changed(value):\n    Label.text = \"You typed: \" + value\n"], ["Count up (global)", "count = 0\n\ndef Button_clicked():\n    global count\n    count += 1\n    Label.text = str(count)\n"], ["If / elif / else", "if score > 90:\n    grade = \"A\"\nelif score > 80:\n    grade = \"B\"\nelse:\n    grade = \"C\"\n"], ["For loop", "for i in range(5):\n    print(i)\n"], ["While loop", "n = 0\nwhile n < 3:\n    print(n)\n    n += 1\n"], ["Function", "def greet(name, punctuation=\"!\"):\n    return \"Hello, \" + name + punctuation\n"], ["Class", "class Player:\n    def __init__(self, name):\n        self.name = name\n        self.score = 0\n\n    def add(self, points):\n        self.score += points\n        return self.score\n"], ["Try / except", "try:\n    n = int(Input.value)\nexcept ValueError:\n    say(\"Please type a number\")\n"], ["List comprehension", "squares = [x * x for x in range(10) if x % 2 == 0]\n"], ["Dictionary", "ages = {\"Ann\": 31, \"Bo\": 27}\nfor name, age in ages.items():\n    print(f\"{name} is {age}\")\n"], ["f-string", "name = \"Ada\"\nprint(f\"Hello {name}, 2 + 2 = {2 + 2}\")\n"], ["Repeat every second", "def tick():\n    Label.text = str(int(Label.text) + 1)\n\nevery(1, tick)\n"], ["Do something later", "def later():\n    say(\"Time is up!\")\n\nafter(3, later)\n"], ["Wait (sleep)", "def Button_clicked():\n    Label.text = \"Wait...\"\n    sleep(2)\n    Label.text = \"Done!\"\n"], ["Make a component", "item = Box.add(\"label\", text=\"New!\", size=20)\n"], ["Save and load", "storage.set(\"name\", \"Ada\")\nname = storage.get(\"name\", \"nobody\")\n"], ["Send a signal", "emit(\"go\", 42)\n\ndef on_signal_go(value):\n    print(\"got\", value)\n"], ["Get data from the web", "def Button_clicked():\n    r = http.get(\"https://api.github.com/zen\")\n    Label.text = r.text\n"], ["Random number", "import random\nn = random.randint(1, 6)\n"], ["Key pressed", "def on_key(key):\n    if key == \"ArrowUp\":\n        Label.text = \"Up!\"\n"]]
    REFERENCE = [["Language", [["Variables", "x = 5\nname = \"Ada\"\nok = True\nnothing = None\n"], ["Lists", "fruits = [\"apple\", \"kiwi\"]\nfruits.append(\"fig\")\nprint(fruits[0], len(fruits), fruits[-1])\n"], ["Dictionaries", "d = {\"a\": 1}\nd[\"b\"] = 2\nprint(d.get(\"c\", 0), list(d.keys()))\n"], ["Slices", "s = \"hello\"\nprint(s[1:3], s[::-1], s[-2:])\n"], ["Lambda and sorting", "words = [\"pear\", \"fig\", \"apple\"]\nprint(sorted(words, key=len))\nprint(list(map(lambda w: w.upper(), words)))\n"], ["Unpacking", "a, b = 1, 2\nfirst, *rest = [1, 2, 3]\n"], ["Inheritance", "class Dog(Animal):\n    def speak(self):\n        return super().speak() + \" Woof!\"\n"], ["Raise an error", "if x < 0:\n    raise ValueError(\"x must be positive\")\n"], ["import another unit", "import helpers\nfrom helpers import hello\n"]]], ["Objects (your components)", [["Read and set properties", "Title.text = \"Hi\"\nTitle.color = \"#ef4444\"\nprint(Input.value)\n"], ["Move and resize", "Box.move(40, 80)\nBox.resize(300, 120)\nBox.x = 100\n"], ["Show / hide", "Panel.hide()\nPanel.show()\nPanel.visible = False\n"], ["Events by name", "def Button_clicked():   # Name_event\n    pass\n"], ["Events with on()", "@Button.on(\"clicked\")\ndef pressed():\n    pass\n\nSlider.on(\"changed\", lambda v: print(v))\n"], ["Find a component", "btn = app.node(\"Button\")\nprint(btn.type, btn.name)\n"], ["Make components while running", "row = List.add(\"label\", text=\"Item\", size=18)\nrow.remove()\n"]]], ["App", [["Messages", "say(\"Hello!\")\n"], ["Variables shared with blocks", "vars.score = 10\nprint(vars[\"score\"])\n"], ["Signals", "emit(\"go\", 1)\napp.on(\"go\", lambda v: print(v))\n"], ["Timers", "every(1, tick)\nafter(5, finish)\n"], ["Storage", "storage.set(\"k\", [1, 2])\nprint(storage.get(\"k\"))\n"], ["Web requests", "r = http.get(\"https://example.com/data.json\")\nprint(r.status, r.json())\n"], ["Beep", "app.beep(660)\n"]]], ["Modules", [["math", "import math\nprint(math.sqrt(16), math.pi, math.floor(2.7))\n"], ["random", "import random\nrandom.choice([\"a\", \"b\"])\nrandom.randint(1, 10)\n"], ["json", "import json\ntext = json.dumps({\"a\": [1, 2]}, indent=2)\ndata = json.loads(text)\n"], ["re", "import re\nm = re.search(r\"(\\d+)\", \"room 42\")\nprint(m.group(1))\n"], ["time and datetime", "import time\nfrom datetime import datetime\nprint(datetime.now().strftime(\"%H:%M\"))\n"]]]]
    def drawCodeBox():
        p = $("tbody")
        keep = p.scrollTop
        q = $("q").value.trim().toLowerCase()
        p.textContent = ""
        $("tbtitle").textContent = "Code"
        $("q").placeholder = "Search snippets and help..."
        sel0 = catSel.code
        def sec(t):
            return p.appendChild(el("h3", "sec static", esc(t)))
        def card(title, sub, code):
            b = el("button", "snip", "<b>" + esc(title) + "</b>" + ("<em>" + esc(sub) + "</em>" if sub else "") + "<pre>" + esc(code.trim().split("\n").slice(0, 3).join("\n")) + "</pre>")
            b.type = "button"
            b.title = "Click to put this into your code"
            def on_click_41():
                return insertSnippet(code)
            b.addEventListener("click", on_click_41)
            p.appendChild(b)
        if sel0 == "snip" or q:
            if not q:
                sec("Snippets")
            def keep_s_6(s):
                return not q or (s[0] + s[1]).toLowerCase().includes(q)
            def each_s_6(s):
                return card(s[0], "", s[1])
            SNIPPETS.filter(keep_s_6).forEach(each_s_6)
        if sel0 == "ref" or q:
            def each_8([t, items]):
                def keep_s_7(s):
                    return not q or (s[0] + s[1]).toLowerCase().includes(q)
                m = items.filter(keep_s_7)
                if not m.length:
                    return
                sec(t)
                def each_s_7(s):
                    return card(s[0], "", s[1])
                m.forEach(each_s_7)
            REFERENCE.forEach(each_8)
        if sel0 == "obj" and not q:
            sec("Your components")
            p.appendChild(el("p", "note modnote", "Click a name to put it in your code. Use the arrow to see what it can do."))
            def each_x_34(x):
                T = TYPES[x.n.type]
                row = el("div", "orow")
                b = el("button", "obtn", "<span class=\"ci\">" + ic(T.icon) + "</span><b>" + esc(x.ident) + "</b><em>" + esc(T.name) + "</em>")
                b.type = "button"
                def on_click_42():
                    insertText(x.ident)
                    select(x.id)
                b.addEventListener("click", on_click_42)
                row.appendChild(b)
                sub = el("div", "osub")
                sub.hidden = not CE.open or CE.open != x.id
                tg = el("button", "otg", ic("chevR" if sub.hidden else "chevD"))
                tg.type = "button"
                def on_click_43():
                    CE.open = None if CE.open == x.id else x.id
                    drawCodeBox()
                tg.addEventListener("click", on_click_43)
                row.insertBefore(tg, b)
                if not sub.hidden:
                    def keep_k_11(k):
                        return not regex(r"^(pos|dim|anchor|free)$", "").test(k)
                    def each_k_46(k):
                        c = el("button", "ochip", esc(k))
                        c.type = "button"
                        def on_click_44():
                            return insertText(x.ident + "." + k)
                        c.addEventListener("click", on_click_44)
                        sub.appendChild(c)
                    Object.keys(T.props or {}).filter(keep_k_11).concat(NODE_ALWAYS.slice(0, 4)).forEach(each_k_46)
                    def each_k_47(k):
                        c = el("button", "ochip fn", esc(k) + "()")
                        c.type = "button"
                        def on_click_45():
                            return insertText(x.ident + "." + k + "()")
                        c.addEventListener("click", on_click_45)
                        sub.appendChild(c)
                    Object.keys(NODE_METHODS).forEach(each_k_47)
                p.appendChild(row)
                p.appendChild(sub)
            nodeIdents().forEach(each_x_34)
        p.scrollTop = keep
    def insertSnippet(code):
        if mode != "code":
            return
        ta = $("cta")
        L = lineInfo()
        ind = (L.v.slice(L.ls, ta.selectionStart).match(regex(r"^ *", "")) or [""])[0]
        def map_l_8(l, i):
            return ind + l if i else l
        text = code.replace(regex(r"\n$", ""), "").split("\n").map(map_l_8).join("\n")
        insertText(text + "\n")
    # ---------- from the Properties panel: write code for an event ----------
    def eventStub(n, ev):
        id = identOfName(n.name)
        arg = {"changed": "value", "submitted": "value", "toggled": "checked"}[ev] or ""
        return "def " + id + "_" + ev + "(" + arg + "):\n    pass\n"
    def writeHandler(nodeId, ev):
        n = nodeOf(nodeId)
        if not n:
            return
        fname = identOfName(n.name) + "_" + ev
        ensureUnit()
        re = RegExp("^def[ \\t]+" + fname + "\\(", "m")
        def find_u_2(u):
            return re.test(u.code)
        const hit = units().find(find_u_2)
        if hit:
            line = hit.code.slice(0, hit.code.search(re)).split("\n").length
            if mode != "code":
                setMode("code")
            goTo(hit.name, line)
            return
        u = units()[0]
        u.code = u.code.replace(regex(r"\s*$", ""), "") + "\n\n\n" + eventStub(n, ev)
        store()
        if mode != "code":
            setMode("code")
        CE.unit = u.id
        loadUnit()
        lines = u.code.split("\n").length
        goTo(u.name, lines - 1)
        ta = $("cta")
        L = lineInfo()
        void L
        ta.setSelectionRange(ta.value.length - 1, ta.value.length - 1)
    def drawCode():
        buildCodeUI()
        ensureUnit()
        u = curUnit()
        ta = $("cta")
        if ta.value != u.code:
            ta.value = u.code
        drawTabs()
        highlight()
        checkAll()
        drawBottom()
        $("cprev").hidden = not CE.side
        $("csp2").hidden = not CE.side
        def frame_3():
            fitPreview()
            drawCodePreview()
            syncScroll()
        requestAnimationFrame(frame_3)
    # ---- 30-shell.js ----
    # Omicron editor, part 6: the shell behaviour. Panel layout (resize, hide, one saved layout per workspace), Design / Logic switching, the menus, the live preview, Test mode, files and samples.
    # ---------- panel layout: each workspace remembers its own widths and which panels are open ----------
    LAYOUT_DEFAULT = {"design": {"tw": 292, "rw": 330, "to": True, "ro": True}, "logic": {"tw": 330, "rw": 300, "to": True, "ro": True}, "code": {"tw": 300, "rw": 330, "to": True, "ro": True}}
    LAYOUT = clone(LAYOUT_DEFAULT)
    try:
        s = JSON.parse(localStorage.getItem("omicron_layout_v2") or "null")
        if s:
            def each_k_48(k):
                if s[k]:
                    LAYOUT[k] = Object.assign({}, LAYOUT_DEFAULT[k], s[k])
            ["design", "logic", "code"].forEach(each_k_48)
    except Exception as e:
        pass
    def saveLayout():
        try:
            localStorage.setItem("omicron_layout_v2", JSON.stringify(LAYOUT))
        except Exception as e:
            pass
    def applyLayout():
        L = LAYOUT[mode]
        m = $("main")
        m.style.setProperty("--tw", L.tw + "px" if L.to else "0px")
        m.style.setProperty("--rw", L.rw + "px" if L.ro else "0px")
        m.classList.toggle("no-tool", not L.to)
        m.classList.toggle("no-right", not L.ro)
        afterResize()
    def afterResize():
        if mode == "design":
            requestAnimationFrame(applyZoom)
    def dragSplit(id, key, openKey, sign, min, max):
        sp = $(id)
        def on_pointerdown_8(e):
            e.preventDefault()
            L = LAYOUT[mode]
            start = e.clientX
            w0 = L[key] if L[openKey] else 0
            sp.setPointerCapture(e.pointerId)
            sp.classList.add("drag")
            def mv(ev):
                w = w0 + (ev.clientX - start) * sign
                if w < 110:
                    L[openKey] = False
                else:
                    L[openKey] = True
                    L[key] = Math.max(min, Math.min(max, w))
                applyLayout()
            def up():
                sp.classList.remove("drag")
                sp.removeEventListener("pointermove", mv)
                sp.removeEventListener("pointerup", up)
                saveLayout()
            sp.addEventListener("pointermove", mv)
            sp.addEventListener("pointerup", up)
        sp.addEventListener("pointerdown", on_pointerdown_8)
        def on_dblclick_3():
            L = LAYOUT[mode]
            L[openKey] = not L[openKey]
            if L[openKey] and L[key] < min:
                L[key] = min
            applyLayout()
            saveLayout()
        sp.addEventListener("dblclick", on_dblclick_3)
    dragSplit("sp1", "tw", "to", 1, 210, 520)
    dragSplit("sp2", "rw", "ro", -1, 250, 560)
    def togglePanel(k):
        L = LAYOUT[mode]
        L[k] = not L[k]
        applyLayout()
        saveLayout()
    # ---------- Design / Logic: the same shell, different contents. Nothing is reloaded, the project stays as it is ----------
    def setMode(m):
        if m == mode:
            return
        if mode == "code":
            stopCode(True)
        mode = m
        app.dataset.mode = m
        $("wsDesign").hidden = m != "design"
        $("wsLogic").hidden = m != "logic"
        $("wsCode").hidden = m != "code"
        def each_b_7(b):
            return b.classList.toggle("on", b.dataset.m == m)
        [*$("modes").children].forEach(each_b_7)
        $("q").value = ""
        applyLayout()
        drawCats()
        drawToolbox()
        drawPane()
        if m == "design":
            drawDesign()
            applyZoom()
        elif m == "code":
            drawCode()
        else:
            drawScript()
            drawMini()
        try:
            localStorage.setItem("omicron_mode", m)
        except Exception as e:
            pass
    def on_click_46(e):
        b = e.target.closest("button")
        if b:
            setMode(b.dataset.m)
    $("modes").addEventListener("click", on_click_46)
    def renderAll():
        drawCats()
        drawToolbox()
        drawPane()
        if mode == "design":
            drawDesign()
            applyZoom()
        elif mode == "code":
            stopCode(True)
            drawCode()
        else:
            drawScript()
            drawMini()
    def changed(full):
        store()
        snap()
        stopMini(True)
        if mode == "design":
            drawDesign()
        drawPane()
        if full != False:
            drawToolbox()
            if mode == "logic":
                drawScript()
        drawMini()
        if mode == "code":
            drawCodePreview()
    def on_input_15(e):
        proj.name = e.target.value
        store()
    $("pname").addEventListener("input", on_input_15)
    # ---------- the live preview in Logic, and Test mode ----------
    mini = None
    miniOpen = True
    test = None
    MW = 360
    def drawMini():
        if mode != "logic" or not proj:
            return
        if mini:
            return
        const s = $("mscreen")
        s.style.transform = "scale(" + MW / DW + ")"
        def say_6():
            pass
        def error_6():
            pass
        OmiRT(clone(proj), s, {"design": True, "say": say_6, "error": error_6})
    def startMini():
        stopMini(True)
        const s = $("mscreen")
        $("mini").classList.add("open")
        if not miniOpen:
            toggleMini()
        def say_7(m):
            return miniSay(m)
        def error_7(e):
            return miniSay("Oops: " + e.message)
        def fault_3(i):
            conFault(i)
            miniSay("Oops: " + (i.message or i.type))
        def stopped_3():
            return stopMini()
        mini = OmiRT(runCopy(), s, appOpts({"say": say_7, "error": error_7, "fault": fault_3, "stopped": stopped_3}))
        $("mflag").classList.add("on")
        $("mst").textContent = "Running"
    def stopMini(quiet):
        if mini:
            mini.stop()
            mini = None
        $("mflag").classList.remove("on")
        $("mst").textContent = "Not running"
        if not quiet:
            drawMini()
    def miniSay(m):
        t = $("mtoast")
        t.textContent = m
        t.classList.add("on")
        clearTimeout(miniSay.t)
        def later_12():
            return t.classList.remove("on")
        miniSay.t = setTimeout(later_12, 2500)
    def toggleMini():
        miniOpen = not miniOpen
        $("mini").classList.toggle("shut", not miniOpen)
        $("mtog").innerHTML = ic("chevD" if miniOpen else "chevU")
    $("mflag").addEventListener("click", startMini)
    def on_click_47():
        return stopMini()
    $("mstop").addEventListener("click", on_click_47)
    $("mtog").addEventListener("click", toggleMini)
    # Test mode: the app fills the whole window and adapts to its size, like it will when it is really used.
    def openTest():
        closeTest()
        stopMini(True)
        stopCode(True)
        $("testmode").hidden = False
        root = $("troot")
        root.textContent = ""
        def say_8(m):
            return say(m)
        def error_8(e):
            return say("Oops: " + e.message)
        def fault_4(i):
            conFault(i)
            say("Oops: " + (i.message or i.type) + " (see the Console in Code)")
        def stopped_4():
            return say("The app stopped")
        test = {"rt": OmiRT(runCopy(), root, appOpts({"say": say_8, "error": error_8, "fault": fault_4, "stopped": stopped_4}))}
        def rep():
            $("tsize").textContent = root.clientWidth + " × " + root.clientHeight + " px"
        rep()
        if window.ResizeObserver:
            test.ro = ResizeObserver(rep)
            test.ro.observe(root)
        sc = proj.nodes[0]
        root.style.background = sc.props and sc.props.bg or "#fff"
    def closeTest():
        if not test:
            return
        test.rt.stop()
        if test.ro:
            test.ro.disconnect()
        test = None
        $("troot").textContent = ""
        $("testmode").hidden = True
    def on_click_48():
        if test:
            closeTest()
        else:
            openTest()
    $("test").addEventListener("click", on_click_48)
    $("tstop").addEventListener("click", closeTest)
    def on_keydown_5(e):
        if e.key == "Escape" and test:
            closeTest()
            return
        if not app.contains(e.target) or regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName) or test:
            return
        if (e.metaKey or e.ctrlKey) and e.key.toLowerCase() == "z":
            e.preventDefault()
            goHist(1 if e.shiftKey else -1)
        elif (e.metaKey or e.ctrlKey) and e.key.toLowerCase() == "y":
            e.preventDefault()
            goHist(1)
    document.addEventListener("keydown", on_keydown_5)
    def on_click_49():
        return goHist(-1)
    $("undo").addEventListener("click", on_click_49)
    def on_click_50():
        return goHist(1)
    $("redo").addEventListener("click", on_click_50)
    # ---------- the look: Poolside (default) or Twilight ----------
    def setTheme(k):
        if k == "dark":
            app.dataset.theme = "dark"
        else:
            del app.dataset.theme
        try:
            localStorage.setItem("omicron_look", k)
        except Exception as e:
            # private window
            pass
    try:
        if localStorage.getItem("omicron_look") == "dark":
            app.dataset.theme = "dark"
    except Exception as e:
        # private window
        pass
    # ---------- menus ----------
    openMenu = None
    def closeMenu():
        if openMenu:
            openMenu.remove()
            openMenu = None
    def on_pointerdown_9(e):
        if openMenu and not openMenu.contains(e.target) and not e.target.closest("[aria-haspopup]") and not e.target.closest("#viewbtn,#helpbtn"):
            closeMenu()
    document.addEventListener("pointerdown", on_pointerdown_9, True)
    def showMenu(btn, items, cls):
        was = openMenu and openMenu.__btn == btn
        closeMenu()
        if was:
            return
        m = el("div", "menu " + (cls or ""))
        m.__btn = btn
        def each_it_2(it):
            if it == "-":
                m.appendChild(el("hr"))
                return
            if it.head:
                m.appendChild(el("div", "mh2", esc(it.head)))
                return
            if it.text:
                m.appendChild(el("div", "mtext", it.text))
                return
            b = el("button", "chk" if it.on else "", ("<i>" + ("✓" if it.on else "") + "</i>" if it.on != None else "") + esc(it.label))
            b.type = "button"
            def on_click_51():
                closeMenu()
                it.run()
            b.addEventListener("click", on_click_51)
            m.appendChild(b)
        items.forEach(each_it_2)
        app.appendChild(m)
        r = btn.getBoundingClientRect()
        m.style.top = r.bottom + 8 + "px"
        m.style.left = Math.max(8, Math.min(r.left, innerWidth - 270)) + "px"
        openMenu = m
    def on_click_52():
        def run_2():
            return $("file").click()
        def run_3():
            setMode("code")
            runCode()
        def run_4():
            return exportHtml(False)
        def run_5():
            return exportHtml(True)
        def map_k_5(k):
            def run_6():
                load(SAMPLES[k]())
                store()
            return {"label": k, "run": run_6}
        return showMenu($("filebtn"), [{"label": "New project", "run": newProject}, {"label": "Open project...", "run": run_2}, {"label": "Save project (download file)", "run": saveFile}, {"label": "Run the code (F5)", "run": run_3}, {"label": "Download as a web page (HTML)", "run": run_4}, {"label": "Download as a web page with Suave inside (bigger)", "run": run_5}, "-", {"head": "Samples"}].concat(Object.keys(SAMPLES).map(map_k_5)))
    $("filebtn").addEventListener("click", on_click_52)
    def on_click_53():
        def run_7():
            return togglePanel("to")
        def run_8():
            return togglePanel("ro")
        def run_9():
            LAYOUT[mode] = clone(LAYOUT_DEFAULT[mode])
            applyLayout()
            saveLayout()
        def run_10():
            snapOn = not snapOn
            applyZoom()
        def run_11():
            view.fit = True
            if mode == "design":
                applyZoom()
        def run_12():
            return setTheme("pool")
        def run_13():
            return setTheme("dark")
        return showMenu($("viewbtn"), [{"head": "Layout (" + ("Design" if mode == "design" else ("Code" if mode == "code" else "Logic")) + ")"}, {"label": "Toolbox", "on": LAYOUT[mode].to, "run": run_7}, {"label": "Explorer and Properties", "on": LAYOUT[mode].ro, "run": run_8}, {"label": "Restore the default layout", "run": run_9}, "-", {"head": "Canvas"}, {"label": "Snap to guides", "on": snapOn, "run": run_10}, {"label": "Fit canvas to window", "run": run_11}, "-", {"head": "Look"}, {"label": "Poolside (light, like Vida)", "on": app.dataset.theme != "dark", "run": run_12}, {"label": "Twilight (dark)", "on": app.dataset.theme == "dark", "run": run_13}])
    $("viewbtn").addEventListener("click", on_click_53)
    def on_click_54():
        return showMenu($("helpbtn"), [{"head": "Design"}, {"text": "Click an object to select it. Drag it to move it, drag the squares to resize it. Arrow keys nudge it, Delete removes it."}, {"text": "Space + drag (or middle mouse) pans. Ctrl + scroll zooms."}, {"text": "Position and Size are <b>Scale %</b> (a share of the parent) plus <b>Offset px</b>."}, "-", {"head": "Logic"}, {"text": "Pick a category on the left, drag blocks into the middle. Click a stack to run it in the Preview."}, "-", {"head": "Code (Ripple, a Python-like language)"}, {"text": "Every component is an object named like in the Explorer: <b>Title.text = \"Hi\"</b>. Name a function <b>Button_clicked</b> and it runs when that button is pressed. <b>F5</b> runs, click a line number for a breakpoint, <b>F10</b> / <b>F11</b> step. The box under the editor is an immediate window."}, "-", {"head": "Test"}, {"text": "Test fills the window with your app. Resize the window to see it adapt. Esc closes it."}], "wide")
    $("helpbtn").addEventListener("click", on_click_54)
    # ---------- files ----------
    def dl(blob, name):
        a = el("a")
        a.href = URL.createObjectURL(blob)
        a.download = name
        document.body.appendChild(a)
        a.click()
        def later_13():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later_13, 1500)
    def newProject():
        if confirm("Start a new app? The one you have now stays saved only if you save it to a file."):
            blank()
            hist = []
            histI = -1
            snap()
            store()
            $("pname").value = proj.name
            renderAll()
    def saveFile():
        dl(Blob([JSON.stringify(proj, None, 1)], {"type": "application/json"}), (proj.name or "app").replace(regex(r"[^\w -]+", "g"), "") + ".omiapp.json")
    $("new").addEventListener("click", newProject)
    $("save").addEventListener("click", saveFile)
    def on_click_55():
        return $("file").click()
    $("open").addEventListener("click", on_click_55)
    def on_change_11(e):
        f = e.target.files[0]
        if not f:
            return
        r = FileReader()
        def onload_4():
            try:
                o = JSON.parse(r.result)
                if not o.nodes or not o.nodes.length:
                    raise 0
                load(o)
                store()
            except Exception as x:
                say("That file is not an app from the builder.")
        r.onload = onload_4
        r.readAsText(f)
        e.target.value = ""
    $("file").addEventListener("change", on_change_11)
    async def exportHtml(inlineSuave):
        def any_n_3(n):
            return n.type == "suave"
        def map_n_5(n):
            return n.script or []
        usesSuave = proj.nodes.some(any_n_3) or JSON.stringify(proj.nodes.map(map_n_5)).indexOf("\"t\":\"suave") >= 0
        sv = ""
        if usesSuave:
            if inlineSuave:
                try:
                    r = await fetch(window.OMI_SUAVE_URL or "suave.js")
                    if not r.ok:
                        raise 0
                    sv = "<script>" + (await r.text()).replace(regex(r"<\/script", "gi"), "<\\/script") + "</script>"
                except Exception as e:
                    say("Could not get Suave to put inside the file. Check your connection and try again.")
                    return
            else:
                sv = "<script>window.OMI_SUAVE_URL=\"https://radii-office.com/omicron/apps/suave.js\";</script>"
        # the app's own styles: every rule about .rt-* parts (text box styles, frame styles, input styles that start with :is(...), HTML elements), but nothing about the editor itself
        def ours(r):
            t = r.cssText
            if r.cssRules and not r.selectorText:
                def any_x_8(x):
                    return x.selectorText and not regex(r"\.rt-", "").test(x.selectorText)
                return regex(r"\.rt-", "").test(t) and not regex(r"#screen|#mscreen|\.sp-pv|\.omi|#mstage", "").test(t) and not (r.cssRules.length and Array.from(r.cssRules).some(any_x_8))
            return regex(r"\.rt-", "").test(r.selectorText or "") and not regex(r"#screen|#mscreen|\.sp-pv|\.omi|#mstage", "").test(r.selectorText)
        def map_sh(sh):
            try:
                def map_r(r):
                    return r.cssText
                return Array.from(sh.cssRules).filter(ours).map(map_r).join("\n")
            except Exception as e:
                return ""
        css = Array.from(document.styleSheets).map(map_sh).join("\n")
        # the same ground rules the editor's preview stands on, so every box, font and input measures exactly the same in the downloaded page
        base = "*,*::before,*::after{box-sizing:border-box}:where(#app,#app *){font-family:\"DM Sans\",system-ui,sans-serif}:where(#app) :is(button,input,select,textarea){font:inherit;color:inherit}:where(#app) button{cursor:pointer}[hidden]{display:none!important}"
        def any_n_4(n):
            return n.type == "label" and n.props.kd
        kd = "<script>window.__KeydownNoAuto=true;window.KD_ENGINE_URL=\"https://radii-office.com/Keydown.js?v=20261222a\";</script><script src=\"https://radii-office.com/docs/kd-dark.js?v=20261219p\"></script>" if proj.nodes.some(any_n_4) else ""
        def any_u_2(u):
            return hasCodeText(u.code)
        def map_n_6(n):
            return n.script or []
        needRp = not not RPL and (units().some(any_u_2) or JSON.stringify(proj.nodes.map(map_n_6)).indexOf("\"t\":\"py") >= 0)
        html = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(proj.name) + "</title><link rel=\"preconnect\" href=\"https://fonts.googleapis.com\"><link href=\"https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&display=swap\" rel=\"stylesheet\"><style>" + base + "html,body{margin:0;height:100%;font:500 16px \"DM Sans\",system-ui,sans-serif;color:#14161f}#app{height:100%;overflow:auto;position:relative}" + css + "</style></head><body><div id=\"app\"></div>" + kd + sv + "<script>window.__KeydownNoAuto=true;const PROJECT = " + JSON.stringify(runCopy()).replace(regex(r"<", "g"), "\\u003c") + ";\n" + (window.OmiRipple.toString() + "\n" if needRp else "") + window.OmiRT.toString() + "\nconst root = document.getElementById(\"app\"); RT(PROJECT, root, {}); const s = root.querySelector(\".rt-box\"); if (s) { s.style.background = PROJECT.nodes[0].props.bg || \"#fff\"; }</script></body></html>"
        dl(Blob([html], {"type": "text/html"}), (proj.name or "app").replace(regex(r"[^\w -]+", "g"), "") + ".html")
    # ---------- samples: little apps that show the nodes talking to each other (the old ones flow like before; the last one uses Scale + Offset and modifiers) ----------
    def SZ(xo, yo, w, h):
        return {"pos": {"xs": 0, "xo": xo, "ys": 0, "yo": yo}, "dim": {"xs": 0, "xo": w, "ys": 0, "yo": h}, "anchor": {"x": 0, "y": 0}}
    def S(id, type, name, parent, props, script):
        return {"id": id, "type": type, "name": name, "parent": parent, "props": Object.assign(clone(TYPES[type].props), props or {}), "script": script or []}
    def hat(t, o):
        return Object.assign({"t": t}, o)
    def counter():
        return {"name": "Counter", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center"}), S("n2", "label", "Count", "n1", {"text": "0", "size": 72}), S("n3", "box", "Row", "n1", {"dir": "row", "gap": 12}), S("n4", "button", "Plus", "n3", {"text": "+1"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "change", "node": "n2", "prop": "text", "v": {"lit": 1}}]}]), S("n5", "button", "Reset", "n3", {"text": "Reset", "bg": "#7b859d"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "set", "node": "n2", "prop": "text", "v": {"lit": 0}}]}])]}
    def greeter():
        return {"name": "Greeter", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center"}), S("n2", "picture", "Wave", "n1", {"emoji": "👋"}), S("n3", "input", "Name", "n1", {"placeholder": "Your name"}), S("n4", "button", "Go", "n1", {"text": "Say hello"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "set", "node": "n5", "prop": "text", "v": {"t": "join", "a": {"lit": "**Hello,** "}, "b": {"t": "get", "node": "n3", "prop": "value"}}}, {"t": "emit", "name": "greeted", "v": {"lit": ""}}]}]), S("n5", "label", "Greeting", "n1", {"text": "", "kd": True}, [{"x": 20, "y": 20, "blocks": [hat("recv", {"name": "greeted"}), {"t": "beep", "v": {"lit": 660}}]}])]}
    def html_page___suave():
        return {"name": "HTML page", "vars": {"visits": 0}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"free": True, "bg": "#ffffff"}), S("n2", "heading", "Title", "n1", Object.assign({"text": "My web page", "level": "1", "color": "#0c4a6e"}, SZ(40, 24, 640, 60))), S("n3", "paragraph", "Intro", "n1", Object.assign({"text": "This page is made of real HTML elements: a heading, a paragraph, a list, a table and a dropdown.", "size": 18}, SZ(40, 96, 640, 60))), S("n4", "list", "Things", "n1", Object.assign({"items": "Nodes\nBlocks\nHTML\nSuave", "ordered": True, "size": 18}, SZ(40, 170, 240, 130))), S("n5", "table", "Scores", "n1", Object.assign({"data": "Name,Score\nAda,10\nGrace,12\nLinus,9", "size": 16}, SZ(320, 170, 360, 130))), S("n6", "select", "Color", "n1", Object.assign({"options": "Red\nGreen\nBlue", "value": "Green"}, SZ(40, 320, 220, 40))), S("n7", "paragraph", "Pick", "n1", Object.assign({"text": "Pick a color above.", "size": 18, "color": "#0b6bcb"}, SZ(320, 322, 360, 36)), [{"x": 20, "y": 20, "blocks": [{"t": "when", "node": "n6", "event": "changed"}, {"t": "set", "node": "this", "prop": "text", "v": {"t": "join", "a": {"lit": "You picked "}, "b": {"t": "sig"}}}]}]), S("n8", "suave", "Brain", "n1", {"code": "// Suave runs when the page starts and can change any node by its name.\nnode_set(\"Title\", \"text\", \"Hello from Suave!\")\nnode_set(\"Intro\", \"text\", \"There are {4 * 5} reasons to love {\"web pages\".upper()}.\")"})]}
    def suave_calculator():
        return {"name": "Suave calculator", "vars": {"answer": ""}, "watch": {"answer": True}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center", "bg": "#f1f5f9", "gap": 14}), S("n2", "heading", "Title", "n1", {"text": "Suave calculator", "level": "2", "color": "#0f172a", "align": "center"}), S("n3", "input", "Number", "n1", {"value": "12", "placeholder": "A number"}), S("n4", "button", "Square", "n1", {"text": "Square it", "bg": "#14b8a6"}, [{"x": 20, "y": 20, "blocks": [{"t": "when", "node": "this", "event": "clicked"}, {"t": "set", "node": "n5", "prop": "text", "v": {"t": "suavecall", "fn": "square", "a": {"t": "get", "node": "n3", "prop": "value"}}}]}]), S("n5", "label", "Result", "n1", {"text": "...", "color": "#0f172a", "size": 34}), S("n6", "suave", "Maths", "n1", {"code": "fn square(n) { n * n }"})]}
    def python__todo_list():
        return {"name": "Todo list", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A todo list in Ripple, a Python-like language.\n# Tick a task to finish it. Your list is saved for next time (storage).\n\ntasks = storage.get(\"tasks\", [\"Try Omicron Apps\", \"Write some code\"])\n\ndef show():\n    for old in Tasks.children:\n        old.remove()\n    for i, text in enumerate(tasks):\n        box = Tasks.add(\"checkbox\", text=text)\n        box.on(\"toggled\", finisher(i))\n    Info.text = f\"{len(tasks)} task(s) left\"\n\ndef finisher(i):\n    def done(checked):\n        if checked:\n            tasks.pop(i)\n            storage.set(\"tasks\", tasks)\n            show()\n    return done\n\ndef add_task():\n    text = Task.value.strip()\n    if text:\n        tasks.append(text)\n        storage.set(\"tasks\", tasks)\n        Task.clear()\n        show()\n\ndef Add_clicked():\n    add_task()\n\ndef Task_submitted(value):\n    add_task()\n\nshow()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#f8fafc", "gap": 12, "justify": "start", "padding": 28}), S("n2", "label", "Title", "n1", {"text": "My tasks", "size": 34, "color": "#0f172a"}), S("n3", "box", "Entry", "n1", {"dir": "row", "gap": 8}), S("n4", "input", "Task", "n3", {"placeholder": "What needs doing?"}), S("n5", "button", "Add", "n3", {"text": "Add", "bg": "#14b8a6"}), S("n6", "box", "Tasks", "n1", {"dir": "column", "gap": 6, "padding": 14, "bg": "#ffffff", "radius": 14, "align": "start"}), S("n7", "label", "Info", "n1", {"text": "", "size": 15, "color": "#64748b", "bold": False})]}
    def python__calculator():
        return {"name": "Calculator", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A calculator. The buttons are made by a loop, and eval() does the maths.\n# You can also use the keyboard (on_key).\n\nexpr = \"\"\n\ndef press(key):\n    global expr\n    if key == \"C\":\n        expr = \"\"\n    elif key == \"=\":\n        try:\n            expr = str(eval(expr))\n        except Exception:\n            expr = \"Error\"\n    else:\n        if expr == \"Error\":\n            expr = \"\"\n        expr += key\n    Display.text = expr or \"0\"\n\nfor key in [\"7\", \"8\", \"9\", \"/\", \"4\", \"5\", \"6\", \"*\", \"1\", \"2\", \"3\", \"-\", \"0\", \".\", \"=\", \"+\"]:\n    color = \"#f59e0b\" if key in \"/*-+=\" else \"#334155\"\n    b = Keys.add(\"button\", text=key, size=26, bg=color, radius=14)\n    b.on(\"clicked\", lambda key=key: press(key))\n\nclear = Keys.add(\"button\", text=\"C\", size=26, bg=\"#ef4444\", radius=14)\nclear.on(\"clicked\", lambda: press(\"C\"))\n\ndef on_key(key):\n    if key in \"0123456789.+-*/\":\n        press(key)\n    elif key == \"Enter\":\n        press(\"=\")\n    elif key == \"Escape\":\n        press(\"C\")\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#0f172a", "gap": 14, "justify": "center", "align": "stretch", "padding": 28}), S("n2", "label", "Display", "n1", {"text": "0", "size": 46, "color": "#ffffff", "align": "right"}), S("n3", "box", "Keys", "n1", {"gap": 8, "align": "stretch"}), S("n4", "mgrid", "Grid", "n3", {"columns": 4, "gap": 8, "align": "stretch"})]}
    def python__stopwatch():
        return {"name": "Stopwatch", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A stopwatch. every(0.1, tick) calls tick ten times a second.\n\nelapsed = 0.0\nrunning = False\n\ndef show():\n    minutes = int(elapsed // 60)\n    seconds = elapsed % 60\n    Time.text = f\"{minutes:02d}:{seconds:04.1f}\"\n\ndef tick():\n    global elapsed\n    if running:\n        elapsed += 0.1\n        show()\n\ndef Start_clicked():\n    global running\n    running = True\n\ndef Stop_clicked():\n    global running\n    running = False\n\ndef Reset_clicked():\n    global elapsed, running\n    elapsed = 0.0\n    running = False\n    show()\n\nevery(0.1, tick)\nshow()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#14161f", "gap": 18, "justify": "center"}), S("n2", "label", "Time", "n1", {"text": "00:00.0", "size": 76, "color": "#ffffff"}), S("n3", "box", "Row", "n1", {"dir": "row", "gap": 12}), S("n4", "button", "Start", "n3", {"text": "Start", "bg": "#10b981"}), S("n5", "button", "Stop", "n3", {"text": "Stop", "bg": "#ef4444"}), S("n6", "button", "Reset", "n3", {"text": "Reset", "bg": "#64748b"})]}
    def python__guess_the_number():
        return {"name": "Guess the number", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A guessing game: a class, random numbers, and try / except.\nimport random\n\nclass Game:\n    def __init__(self):\n        self.reset()\n\n    def reset(self):\n        self.secret = random.randint(1, 100)\n        self.tries = 0\n\n    def guess(self, n):\n        self.tries += 1\n        if n < self.secret:\n            return \"Too low!\"\n        if n > self.secret:\n            return \"Too high!\"\n        return f\"Yes! It was {self.secret}. You needed {self.tries} tries.\"\n\ngame = Game()\nHint.text = \"I am thinking of a number from 1 to 100\"\n\ndef Go_clicked():\n    try:\n        n = int(Guess.value)\n    except ValueError:\n        Hint.text = \"Please type a whole number\"\n        return\n    Hint.text = game.guess(n)\n    Tries.text = f\"Tries: {game.tries}\"\n    if n == game.secret:\n        game.reset()\n    Guess.clear()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#eef2ff", "gap": 14, "justify": "center"}), S("n2", "label", "Hint", "n1", {"text": "", "size": 24, "color": "#312e81"}), S("n3", "input", "Guess", "n1", {"placeholder": "Your guess"}), S("n4", "button", "Go", "n1", {"text": "Guess!", "bg": "#6366f1"}), S("n5", "label", "Tries", "n1", {"text": "Tries: 0", "size": 16, "color": "#64748b", "bold": False})]}
    def traffic_light():
        return {"name": "Traffic light", "vars": {"step": 0}, "watch": {"step": True}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center", "bg": "#14161f"}), S("n2", "label", "Light", "n1", {"text": "STOP", "size": 54, "color": "#ef4444"}), S("n3", "timer", "Clock", "n1", {"interval": 1500, "running": True}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "tick"}), {"t": "chgvar", "name": "step", "v": {"lit": 1}}, {"t": "if", "cond": {"t": "cmp", "op": ">", "a": {"t": "var", "name": "step"}, "b": {"lit": 2}}, "body": [{"t": "setvar", "name": "step", "v": {"lit": 0}}], "els": []}, {"t": "emit", "name": "light", "v": {"t": "var", "name": "step"}}]}]), S("n4", "label", "Message", "n1", {"text": "", "color": "#cbd5e1", "size": 18}, [{"x": 20, "y": 20, "blocks": [hat("recv", {"name": "light"}), {"t": "if", "cond": {"t": "cmp", "op": "=", "a": {"t": "sig"}, "b": {"lit": 0}}, "body": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "STOP"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#ef4444"}}], "els": [{"t": "if", "cond": {"t": "cmp", "op": "=", "a": {"t": "sig"}, "b": {"lit": 1}}, "body": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "READY"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#f59e0b"}}], "els": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "GO"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#10b981"}}]}]}, {"t": "set", "node": "this", "prop": "text", "v": {"t": "join", "a": {"lit": "step "}, "b": {"t": "sig"}}}]}])]}
    def free_layout():
        # a web page made of real HTML elements, with a Suave script that fills it in
        # Suave functions called from blocks
        # ----- samples written in Ripple, the Python-like language (open the Code workspace to read them) -----
        def g(xs, xo, ys, yo, w, h, ax, ay):
            return {"pos": {"xs": xs, "xo": xo, "ys": ys, "yo": yo}, "dim": {"xs": 0, "xo": w, "ys": 0, "yo": h}, "anchor": {"x": 0.5 if ax == None else ax, "y": 0.5 if ay == None else ay}}
        return {"name": "Free layout", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"free": True, "bg": "#1b2140"}), S("n2", "label", "Title", "n1", Object.assign({"text": "Scale + Offset", "size": 44, "color": "#ffffff"}, g(0.5, 0, 0, 70, 560, 70))), S("n3", "box", "Card", "n1", Object.assign({"free": True, "bg": "#2f3b63", "radius": 16}, g(0.5, 0, 0.55, 0, 520, 300))), S("n4", "label", "Note", "n3", Object.assign({"text": "Centered with 50% + 0px", "size": 22, "color": "#dfe3f0"}, g(0.5, 0, 0, 56, 440, 40))), S("n5", "button", "Left", "n3", Object.assign({"text": "Left"}, g(0, 90, 1, -60, 140, 52))), S("n6", "button", "Right", "n3", Object.assign({"text": "Right", "bg": "#7b859d"}, g(1, -90, 1, -60, 140, 52))), S("n7", "maspect", "AspectRatio", "n3", {"ratio": 1.73})]}
    SAMPLES = {"Counter": counter, "Greeter": greeter, "HTML page + Suave": html_page___suave, "Suave calculator": suave_calculator, "Python: Todo list": python__todo_list, "Python: Calculator": python__calculator, "Python: Stopwatch": python__stopwatch, "Python: Guess the number": python__guess_the_number, "Traffic light": traffic_light, "Free layout": free_layout}
    # ---------- start ----------
    def project_2():
        return proj
    def select_2(id):
        return select(id)
    def layout_2():
        return LAYOUT
    def code_2():
        return CE
    def ripple_3():
        return RPL
    window.OmiBuilder = {"project": project_2, "load": load, "blank": blank, "SAMPLES": SAMPLES, "register": register, "registerCategory": registerCategory, "setMode": setMode, "test": openTest, "closeTest": closeTest, "select": select_2, "run": startMini, "stop": stopMini, "layout": layout_2, "code": code_2, "runCode": runCode, "stopCode": stopCode, "goTo": goTo, "unitsOf": units, "ripple": ripple_3}
    saved = None
    try:
        saved = JSON.parse(localStorage.getItem("omicron_app_v1") or "null")
    except Exception as e:
        pass
    m0 = "design"
    try:
        block:
            mm = localStorage.getItem("omicron_mode")
            m0 = mm if mm == "logic" or mm == "code" else "design"
    except Exception as e:
        pass
    if saved and saved.nodes and saved.nodes.length:
        load(saved)
    else:
        load(SAMPLES.Counter())
    applyLayout()
    if m0 != "design":
        setMode(m0)
fn_wlg8()
