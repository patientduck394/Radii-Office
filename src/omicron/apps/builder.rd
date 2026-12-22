# radix: js
def OmiRipple():
    js("'use strict'")
    # ---- ripple 1-parse.js ----
    # Ripple, part 1: the lexer and the parser. Ripple is a Python-like language: indentation makes blocks, colons start them, and
    # def / class / if / elif / else / for / while / try / except / with / lambda / f-strings / comprehensions all work the way you expect.
    @arrow
    def _cbwlg8_1(msg, line, col):
        e = new Error(msg)
        e.rpSyntax = True
        e.line = line or 1
        e.col = col or 0
        return e
    SynErr = _cbwlg8_1
    KW = new Set(["False", "None", "True", "and", "as", "assert", "async", "await", "break", "class", "continue", "def", "del", "elif", "else", "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal", "not", "or", "pass", "raise", "return", "try", "while", "with", "yield"])
    OPS3 = ["**=", "//=", ">>=", "<<=", "..."]
    OPS2 = ["->", ":=", "==", "!=", "<=", ">=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "@=", "**", "//", "<<", ">>"]
    ESC = {"n": "\n", "t": "\t", "r": "\r", "0": "\u0000", "a": "\u0007", "b": "\b", "f": "\f", "v": "\u000b", "\\": "\\", "'": "'", "\"": "\""}
    def unesc(s, line):
        @arrow
        def _cbwlg8_2(m, c):
            if c == "\n":
                return ""
            if (c[0] == "x") and (c.length == 3):
                return String.fromCharCode(parseInt(c.slice(1), 16))
            if (c[0] == "u") and (c.length == 5):
                return String.fromCharCode(parseInt(c.slice(1), 16))
            if (c[0] == "U") and (c.length == 9):
                return String.fromCodePoint(parseInt(c.slice(1), 16))
            return ESC[c] if (ESC[c] != undefined) else m
        return s.replace(regex("\\\\(x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|U[0-9a-fA-F]{8}|\\n|.)", "gs"), _cbwlg8_2)
    # the pieces of an f-string: text, and {expression!conversion:spec}
    def fparts(body, raw, line, spec):
        parts = []
        lit = ""
        i = 0
        n = body.length
        @arrow
        def _cbwlg8_3():
            if lit:
                parts.push({"s": lit if raw else unesc(lit, line)})
                lit = ""
        flush = _cbwlg8_3
        while i < n:
            const c = body[i]
            if c == "{":
                if (body[i + 1] == "{") and (not spec):
                    lit += "{"
                    i += 2
                    continue
                let j = i + 1
                let d = 0
                let q = None
                cfor ; j < n; j += 1:
                    const x = body[j]
                    if q:
                        if x == "\\":
                            j += 1
                        elif x == q:
                            q = None
                        continue
                    if (x == "\"") or (x == "'"):
                        q = x
                    elif "([{".includes(x):
                        d += 1
                    elif ")]}".includes(x):
                        if (x == "}") and (d == 0):
                            break
                        d -= 1
                if j >= n:
                    raise SynErr("f-string: expecting '}'", line)
                let inner = body.slice(i + 1, j)
                let conv = None
                let sp = None
                # split off !r and :spec at the top level
                let dd = 0
                let qq = None
                let cut = -1
                let cut2 = -1
                cfor let k = 0; k < inner.length; k += 1:
                    const x = inner[k]
                    if qq:
                        if x == qq:
                            qq = None
                        continue
                    if (x == "\"") or (x == "'"):
                        qq = x
                    elif "([{".includes(x):
                        dd += 1
                    elif ")]}".includes(x):
                        dd -= 1
                    elif dd == 0:
                        if (((x == "!") and (inner[k + 1] != "=")) and (cut < 0)) and (cut2 < 0):
                            cut = k
                        elif (x == ":") and (cut2 < 0):
                            cut2 = k
                            break
                if cut2 >= 0:
                    sp = inner.slice(cut2 + 1)
                    inner = inner.slice(0, cut2)
                if cut >= 0:
                    conv = inner.slice(cut + 1).trim()
                    inner = inner.slice(0, cut)
                let dbg = None
                const mm = regex("^(.*[^=!<>])=\\s*$", "s").exec(inner)
                if mm and (not regex("[=!<>]=\\s*$", "").test(inner)):
                    dbg = inner
                    inner = mm[1]
                    if (not conv) and (sp == None):
                        conv = "r"
                flush()
                if dbg != None:
                    parts.push({"s": dbg})
                parts.push({"src": inner, "line": line, "conv": conv, "spec": fparts(sp, raw, line, True) if (sp != None) else None})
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
        src = src.replace(regex("\\r\\n?", "g"), "\n")
        toks = []
        ind = [0]
        n = src.length
        i = 0
        line = 1
        ls = 0
        depth = 0
        bol = True
        @arrow
        def _cbwlg8_4(t, v, x):
            k = {"t": t, "v": v, "line": line, "col": i - ls}
            if x:
                Object.assign(k, x)
            toks.push(k)
            return k
        push = _cbwlg8_4
        while i < n:
            if bol and (depth == 0):
                let j = i
                let w = 0
                while (j < n) and ((src[j] == " ") or (src[j] == "\t")):
                    w += (8 - (w % 8)) if (src[j] == "\t") else 1
                    j += 1
                if j >= n:
                    i = j
                    break
                if (src[j] == "\n") or (src[j] == "#"):
                    while (j < n) and (src[j] != "\n"):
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
            const c = src[i]
            if (c == " ") or (c == "\t"):
                i += 1
                continue
            if c == "#":
                while (i < n) and (src[i] != "\n"):
                    i += 1
                continue
            if c == "\n":
                i += 1
                if ((depth == 0) and toks.length) and (toks[toks.length - 1].t != "nl"):
                    toks.push({"t": "nl", "line": line, "col": 0})
                line += 1
                ls = i
                if depth == 0:
                    bol = True
                continue
            if (c == "\\") and (src[i + 1] == "\n"):
                i += 2
                line += 1
                ls = i
                continue
            # strings (with their prefix)
            const sm = regex("^([rRbBuUfF]{0,2})('''|\"\"\"|'|\")", "").exec(src.slice(i, i + 5))
            if (sm and regex("^[rRbBuUfF]*$", "").test(sm[1])) and ((sm[1] == "") or regex("^(r|b|u|f|rb|br|fr|rf)$", "i").test(sm[1])):
                const pre = sm[1].toLowerCase()
                const q = sm[2]
                const raw = pre.includes("r")
                const isf = pre.includes("f")
                const startLine = line
                const col = i - ls
                i += sm[0].length
                let body = ""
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
                    if (x == "\\") and ((i + 1) < n):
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
            if regex("[A-Za-z_]", "").test(c) or (c.charCodeAt(0) > 127):
                let j = i + 1
                while (j < n) and (regex("[A-Za-z0-9_]", "").test(src[j]) or (src.charCodeAt(j) > 127)):
                    j += 1
                const w = src.slice(i, j)
                push("kw" if KW.has(w) else "name", w)
                i = j
                continue
            if regex("[0-9]", "").test(c) or ((c == ".") and regex("[0-9]", "").test(src[i + 1] or "")):
                const m = regex("^(0[xX][0-9a-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|(?:[0-9][0-9_]*)?\\.?[0-9_]*(?:[eE][+-]?[0-9]+)?)", "").exec(src.slice(i))
                let t = m[0]
                if regex("^[0-9][0-9_]*\\.$", "").test(t) and regex("[A-Za-z_]", "").test(src[i + t.length] or ""):
                    t = t.slice(0, -1)
                # 1.real is not a thing, but 1..x is not either: keep the dot for attributes
                const txt = t.replace(regex("_", "g"), "")
                const v = parseInt(txt.slice(2), 2) if regex("^0[bB]", "").test(txt) else (parseInt(txt.slice(2), 8) if regex("^0[oO]", "").test(txt) else (parseInt(txt, 16) if regex("^0[xX]", "").test(txt) else parseFloat(txt)))
                if isNaN(v):
                    raise SynErr("invalid number", line, i - ls)
                push("num", v)
                i += t.length
                continue
            const s3 = src.substr(i, 3)
            const s2 = src.substr(i, 2)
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
            raise SynErr(("unexpected character '" + c) + "'", line, i - ls)
        if toks.length and (toks[toks.length - 1].t != "nl"):
            toks.push({"t": "nl", "line": line, "col": 0})
        while ind.length > 1:
            ind.pop()
            toks.push({"t": "dedent", "line": line, "col": 0})
        toks.push({"t": "eof", "line": line, "col": 0})
        return toks
    AUG = new Set(["+=", "-=", "*=", "/=", "//=", "%=", "**=", ">>=", "<<=", "&=", "|=", "^=", "@="])
    def parseProgram(src, asExpr):
        toks = lex(src)
        p = 0
        tk = lambda: toks[p]
        isOp = lambda v: (toks[p].t == "op") and (toks[p].v == v)
        isKw = lambda v: (toks[p].t == "kw") and (toks[p].v == v)
        js(r"""const eatOp = (v) => (isOp(v) ? (p++, true) : false), eatKw = (v) => (isKw(v) ? (p++, true) : false);""")
        declare eatOp, eatKw
        @arrow
        def _cbwlg8_5(m, t):
            t = t or toks[p]
            return SynErr(m or "invalid syntax", t.line, t.col)
        bad = _cbwlg8_5
        @arrow
        def _cbwlg8_6(v, m):
            if not isOp(v):
                raise bad(m or (("expected '" + v) + "'"))
            js(r"""return toks[p++];""")
        wantOp = _cbwlg8_6
        @arrow
        def _cbwlg8_7(m):
            if toks[p].t != "name":
                raise bad(m or "expected a name")
            js(r"""return toks[p++].v;""")
        wantName = _cbwlg8_7
        @arrow
        def _cbwlg8_8(s, line):
            q = parseProgram(("(" + s) + ")", True)
            js(r"""(function fix(o) { if (o && typeof o === 'object') { if (o.line != null) o.line = line; for (const k in o) if (k !== 'line') fix(o[k]); } })(q);""")
            return q
        sub = _cbwlg8_8
        # ----- expressions -----
        def exprStart():
            t = toks[p]
            return (((((t.t == "name") or (t.t == "num")) or (t.t == "str")) or (t.t == "fstr")) or ((t.t == "kw") and regex("^(None|True|False|not|lambda|await)$", "").test(t.v))) or ((t.t == "op") and regex("^[\\(\\[\\{\\-\\+~\\*]$|^\\.\\.\\.$", "").test(t.v))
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
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "star", "v": bitor(), "line": t.line}
            return test()
        def test():
            if isKw("lambda"):
                return lambda_()
            c = orTest()
            if isKw("if"):
                js(r"""const t = toks[p++];""")
                declare t
                const cond = orTest()
                if not eatKw("else"):
                    raise bad("expected 'else' in the conditional expression")
                const o = test()
                return {"k": "ifx", "c": cond, "a": c, "b": o, "line": t.line}
            if isOp(":=") and (c.k == "name"):
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "walrus", "name": c.v, "v": test(), "line": t.line}
            return c
        def lambda_():
            js(r"""const t = toks[p++];""")
            declare t
            params = paramList(":")
            wantOp(":")
            return {"k": "lambda", "params": params, "body": test(), "line": t.line}
        def orTest():
            l = andTest()
            while isKw("or"):
                js(r"""const t = toks[p++];""")
                declare t
                l = {"k": "or", "l": l, "r": andTest(), "line": t.line}
            return l
        def andTest():
            l = notTest()
            while isKw("and"):
                js(r"""const t = toks[p++];""")
                declare t
                l = {"k": "and", "l": l, "r": notTest(), "line": t.line}
            return l
        def notTest():
            if isKw("not"):
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "not", "v": notTest(), "line": t.line}
            return comparison()
        def comparison():
            first = bitor()
            ops = []
            rest = []
            line = first.line
            cfor ; ; :
                const t = toks[p]
                let op = None
                if (t.t == "op") and regex("^(<|>|==|>=|<=|!=)$", "").test(t.v):
                    op = t.v
                    p += 1
                elif isKw("in"):
                    op = "in"
                    p += 1
                elif (isKw("not") and (toks[p + 1].t == "kw")) and (toks[p + 1].v == "in"):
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
            while (toks[p].t == "op") and LV[i].includes(toks[p].v):
                js(r"""const o = toks[p++];""")
                declare o
                l = {"k": "bin", "op": o.v, "l": l, "r": lvl(i + 1), "line": o.line}
            return l
        def bitor():
            return lvl(0)
        def factor():
            t = toks[p]
            if (t.t == "op") and (((t.v == "-") or (t.v == "+")) or (t.v == "~")):
                p += 1
                return {"k": "un", "op": t.v, "v": factor(), "line": t.line}
            return power()
        def power():
            l = awaitX()
            if isOp("**"):
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "bin", "op": "**", "l": l, "r": factor(), "line": t.line}
            return l
        def awaitX():
            if isKw("await"):
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "await", "v": awaitX(), "line": t.line}
            return trailers(atom())
        def trailers(e):
            cfor ; ; :
                const t = toks[p]
                if t.t != "op":
                    return e
                if t.v == ".":
                    p += 1
                    const nm = toks[p]
                    if (nm.t != "name") and (nm.t != "kw"):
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
                    js(r"""const s = toks[p++];""")
                    declare s
                    args.push({"k": "star", "v": test(), "line": s.line})
                elif isOp("**"):
                    p += 1
                    kw.push({"dstar": True, "v": test()})
                elif ((toks[p].t == "name") and (toks[p + 1].t == "op")) and (toks[p + 1].v == "="):
                    const nm = toks[p].v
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
            @arrow
            def _cbwlg8_9():
                t = toks[p]
                lo = None
                hi = None
                st = None
                if not isOp(":"):
                    lo = test()
                if not isOp(":"):
                    return lo
                p += 1
                if ((not isOp(":")) and (not isOp("]"))) and (not isOp(",")):
                    hi = test()
                if eatOp(":"):
                    if (not isOp("]")) and (not isOp(",")):
                        st = test()
                return {"k": "slice", "lo": lo, "hi": hi, "st": st, "line": t.line}
            one = _cbwlg8_9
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
            while isKw("for") or (isKw("async") and (toks[p + 1].v == "for")):
                if isKw("async"):
                    p += 1
                p += 1
                const target = targetList()
                if not eatKw("in"):
                    raise bad("expected 'in'")
                const it = orTest()
                const conds = []
                while isKw("if"):
                    p += 1
                    conds.push(orTestNoCond())
                fors.push({"target": target, "it": it, "conds": conds})
            return fors
        @arrow
        def _cbwlg8_10():
            c = orTest()
            return c
        orTestNoCond = _cbwlg8_10
        def comp(kind, el, t, el2):
            return {"k": "comp", "kind": kind, "el": el, "el2": el2, "fors": compFor(), "line": t.line}
        def atom():
            t = toks[p]
            if t.t == "num":
                p += 1
                return {"k": "num", "v": t.v, "line": t.line}
            if (t.t == "str") or (t.t == "fstr"):
                const parts = []
                while (toks[p].t == "str") or (toks[p].t == "fstr"):
                    js(r"""const x = toks[p++];""")
                    declare x
                    if x.t == "str":
                        parts.push({"s": x.v})
                    else:
                        x.parts.forEach(lambda q: parts.push(q))
                const conv = lambda ps: ps.map(lambda q: q if (q.s != None) else {"e": sub(q.src, q.line or t.line), "conv": q.conv, "spec": conv(q.spec) if q.spec else None})
                if parts.every(lambda q: q.s != None):
                    return {"k": "str", "v": parts.map(lambda q: q.s).join(""), "line": t.line}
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
                    return {"k": "tuple", "els": [f], "line": t.line} if (f.k == "star") else {"k": "paren", "v": f, "line": t.line}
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
                        const first = {"dstar": True, "v": bitor()}
                        return dictRest([first], t)
                    const f = item(True)
                    if isOp(":"):
                        p += 1
                        const v = test()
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
            raise bad("unexpected end of the line" if ((t.t == "nl") or (t.t == "eof")) else ("unexpected indent" if ((t.t == "dedent") or (t.t == "indent")) else "invalid syntax"))
        def dictRest(items, t):
            while eatOp(","):
                if isOp("}"):
                    break
                if isOp("**"):
                    p += 1
                    items.push({"dstar": True, "v": bitor()})
                    continue
                const k = test()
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
                js(r"""const t = toks[p++];""")
                declare t
                return {"k": "star", "v": bitor(), "line": t.line}
            return bitor()
        def toTarget(e):
            if e.k == "paren":
                return toTarget(e.v)
            if ((e.k == "name") or (e.k == "attr")) or (e.k == "index"):
                return e
            if (e.k == "tuple") or (e.k == "list"):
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
                        js(r"""ps.push({ name: toks[p++].v, star: '*' });""")
                        if (end == ")") and isOp(":"):
                            p += 1
                            test()
                    seenStar = True
                    if not eatOp(","):
                        break
                    continue
                if isOp("**"):
                    p += 1
                    ps.push({"name": wantName(), "star": "**"})
                    if (end == ")") and isOp(":"):
                        p += 1
                        test()
                    if not eatOp(","):
                        break
                    continue
                const name = wantName("expected a parameter name")
                let def_
                if (end == ")") and isOp(":"):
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
            if (toks[p].t == "eof") or (toks[p].t == "dedent"):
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
                while (toks[p].t != "dedent") and (toks[p].t != "eof"):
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
            if (t.t == "op") and (t.v == "@"):
                const decos = []
                while isOp("@"):
                    p += 1
                    decos.push(test())
                    if toks[p].t != "nl":
                        raise bad()
                    p += 1
                if isKw("async"):
                    p += 1
                if (not isKw("def")) and (not isKw("class")):
                    raise bad("a decorator must sit above a 'def' or a 'class'")
                const d = defn() if isKw("def") else classdef()
                d.decos = decos
                out.push(d)
                return
            if t.t == "kw":
                switch t.v:
                    case "if":
                        js(r"""{ p++; const tests = [test()], blocks = [suite()]; let els = null; while (isKw('elif')) { p++; tests.push(test()); blocks.push(suite()); } if (eatKw('else')) els = suite(); out.push({ k: 'if', tests: tests, blocks: blocks, els: els, line: t.line }); return; }""")
                    case "while":
                        js(r"""{ p++; const c = test(), body = suite(); let els = null; if (eatKw('else')) els = suite(); out.push({ k: 'while', c: c, body: body, els: els, line: t.line }); return; }""")
                    case "for":
                        js(r"""{ p++; const tg = targetList(); if (!eatKw('in')) throw bad("expected 'in' in this for loop"); const it = testlist(true), body = suite(); let els = null; if (eatKw('else')) els = suite(); out.push({ k: 'for', target: tg, it: it, body: body, els: els, line: t.line }); return; }""")
                    case "async":
                        js(r"""{ p++; if (!isKw('def') && !isKw('for') && !isKw('with')) throw bad(); stmt(out); return; }""")
                    case "def":
                        out.push(defn())
                        return
                    case "class":
                        out.push(classdef())
                        return
                    case "try":
                        js(r"""return void out.push(tryst());""")
                    case "with":
                        js(r"""{ p++; const items = []; do { const e = test(); let as_ = null; if (eatKw('as')) as_ = toTarget(bitor()); items.push({ e: e, as: as_ }); } while (eatOp(',')); out.push({ k: 'with', items: items, body: suite(), line: t.line }); return; }""")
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
                        js(r"""{ p++; let v = null; if (toks[p].t !== 'nl' && toks[p].t !== 'eof' && !isOp(';')) v = testlist(true); return { k: 'return', v: v, line: t.line }; }""")
                    case "raise":
                        js(r"""{ p++; let e = null, from_ = null; if (toks[p].t !== 'nl' && toks[p].t !== 'eof') { e = test(); if (eatKw('from')) from_ = test(); } return { k: 'raise', e: e, from: from_, line: t.line }; }""")
                    case "global", "nonlocal":
                        js(r"""{ p++; const names = [wantName()]; while (eatOp(',')) names.push(wantName()); return { k: t.v, names: names, line: t.line }; }""")
                    case "del":
                        js(r"""{ p++; const ts = [toTarget(bitor())]; while (eatOp(',')) ts.push(toTarget(bitor())); return { k: 'del', targets: ts, line: t.line }; }""")
                    case "assert":
                        js(r"""{ p++; const c = test(); let m = null; if (eatOp(',')) m = test(); return { k: 'assert', c: c, m: m, line: t.line }; }""")
                    case "import":
                        js(r"""{ p++; const items = []; do { const nm = dotted(); let as_ = null; if (eatKw('as')) as_ = wantName(); items.push({ name: nm, as: as_ }); } while (eatOp(',')); return { k: 'import', items: items, line: t.line }; }""")
                    case "from":
                        js(r"""{
          p++; const mod = dotted(); if (!eatKw('import')) throw bad("expected 'import'"); const names = [];
          if (eatOp('*')) names.push({ name: '*' }); else { const par = eatOp('('); do { if (par && isOp(')')) break; const nm = wantName(); let as_ = null; if (eatKw('as')) as_ = wantName(); names.push({ name: nm, as: as_ }); } while (eatOp(',')); if (par) wantOp(')'); }
          return { k: 'from', mod: mod, names: names, line: t.line };
        }""")
                    case "else", "elif", "except", "finally":
                        raise bad(("'" + t.v) + "' without a matching 'if' or 'try'")
            first = testlist(True)
            if isOp("="):
                const targets = [toTarget(first)]
                let value = None
                while eatOp("="):
                    value = testlist(True)
                    if isOp("="):
                        targets.push(toTarget(value))
                return {"k": "assign", "targets": targets, "v": value, "line": t.line}
            if (toks[p].t == "op") and AUG.has(toks[p].v):
                js(r"""const o = toks[p++];""")
                declare o
                if ((first.k != "name") and (first.k != "attr")) and (first.k != "index"):
                    raise SynErr("this cannot be changed with " + o.v, o.line, o.col)
                return {"k": "aug", "target": first, "op": o.v.slice(0, -1), "v": testlist(False), "line": o.line}
            if isOp(":") and (((first.k == "name") or (first.k == "attr")) or (first.k == "index")):
                p += 1
                test()
                if eatOp("="):
                    return {"k": "assign", "targets": [first], "v": testlist(True), "line": t.line}
                return {"k": "pass", "line": t.line}
            return {"k": "expr", "v": first, "line": t.line}
        def defn():
            js(r"""const t = toks[p++];""")
            declare t
            name = wantName("expected a function name")
            wantOp("(", "expected '(' after the function name")
            params = paramList(")")
            wantOp(")")
            if eatOp("->"):
                test()
            return {"k": "def", "name": name, "params": params, "body": suite(), "line": t.line}
        def classdef():
            js(r"""const t = toks[p++];""")
            declare t
            name = wantName("expected a class name")
            bases = []
            if eatOp("("):
                while not isOp(")"):
                    if ((toks[p].t == "name") and (toks[p + 1].t == "op")) and (toks[p + 1].v == "="):
                        p += 2
                        test()
                    else:
                        bases.push(test())
                    if not eatOp(","):
                        break
                wantOp(")")
            return {"k": "class", "name": name, "bases": bases, "body": suite(), "line": t.line}
        def tryst():
            js(r"""const t = toks[p++];""")
            declare t
            const body = suite()
            handlers = []
            els = None
            fin = None
            while isKw("except"):
                js(r"""const h = toks[p++];""")
                declare h
                let type = None
                let name = None
                if not isOp(":"):
                    type = test()
                    if eatKw("as"):
                        name = wantName()
                handlers.push({"type": type, "name": name, "body": suite(), "line": h.line})
            if handlers.length and eatKw("else"):
                els = suite()
            if eatKw("finally"):
                fin = suite()
            if (not handlers.length) and (not fin):
                raise bad("a 'try' needs an 'except' or a 'finally'")
            return {"k": "try", "body": body, "handlers": handlers, "els": els, "fin": fin, "line": t.line}
        if asExpr:
            const e = testlist(True)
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
            this.gen = not (not gen)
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
            return Math.max(0, Math.ceil((this.b - this.a) / this.s) if (this.s > 0) else Math.ceil((this.a - this.b) / (-this.s)))
    class PyIter:
        def constructor(arr):
            this.arr = arr
            this.i = 0
    class Module:
        def constructor(name, attrs):
            this.name = name
            this.attrs = attrs
    isTuple = lambda v: Array.isArray(v) and (v.__t == True)
    @arrow
    def _cbwlg8_11(a):
        a.__t = True
        return a
    mkT = _cbwlg8_11
    isHost = lambda v: ((v is not null) and ((typeof(v)) == "object")) and (v.__host == True)
    def nk(k):
        # the key a dict or set really uses (True is 1, tuples compare by what they hold)
        if (typeof(k)) == "boolean":
            return +k
        if Array.isArray(k):
            if not k.__t:
                raise err("TypeError", "unhashable type: 'list'")
            @arrow
            def _cbwlg8_12(x):
                y = nk(x)
                return ((typeof(y)) + ":") + String(y)
            return "\u0000T" + k.map(_cbwlg8_12).join("\u0001")
        if k instanceof Dict:
            raise err("TypeError", "unhashable type: 'dict'")
        if k instanceof PySet:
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
    @arrow
    def _cbwlg8_13(pairs):
        d = new Dict()
        js(r"""(pairs || []).forEach(([k, v]) => d.set(k, v));""")
        return d
    mkDict = _cbwlg8_13
    # ---------- classes and errors ----------
    @arrow
    def _cbwlg8_14(c):
        if c.mro:
            return c.mro
        out = []
        @arrow
        def _cbwlg8_15(x):
            i = out.indexOf(x)
            if i >= 0:
                out.splice(i, 1)
            out.push(x)
            x.bases.forEach(visit)
        visit = _cbwlg8_15
        visit(c)
        js(r"""return (c.mro = out);""")
    mroOf = _cbwlg8_14
    @arrow
    def _cbwlg8_16(c, name):
        m = mroOf(c)
        cfor let i = 0; i < m.length; i += 1:
            const v = m[i].attrs[name]
            if v != undefined:
                return v
        return undefined
    findAttr = _cbwlg8_16
    isSub = lambda c, base: mroOf(c).indexOf(base) >= 0
    OBJECT = new PyClass("object", [])
    EXC = {}
    def mkExc(name, base):
        c = new PyClass(name, [base or OBJECT])
        EXC[name] = c
        return c
    BASEEXC = mkExc("BaseException")
    @arrow
    def _cbwlg8_17(a):
        a[0].d.args = mkT(a.slice(1))
        return None
    BASEEXC.attrs.__init__ = new BFn("__init__", _cbwlg8_17)
    EXCEPTION = mkExc("Exception", BASEEXC)
    js(r"""[['ArithmeticError'], ['ZeroDivisionError', 'ArithmeticError'], ['OverflowError', 'ArithmeticError'], ['AssertionError'], ['AttributeError'], ['ImportError'], ['ModuleNotFoundError', 'ImportError'], ['LookupError'], ['IndexError', 'LookupError'], ['KeyError', 'LookupError'], ['NameError'], ['UnboundLocalError', 'NameError'], ['OSError'], ['RuntimeError'], ['RecursionError', 'RuntimeError'], ['NotImplementedError', 'RuntimeError'], ['StopIteration'], ['SyntaxError'], ['TypeError'], ['ValueError'], ['UnicodeError', 'ValueError'], ['TimeoutError', 'OSError']].forEach(([n, b]) => mkExc(n, b ? EXC[b] : EXCEPTION));""")
    EXC.KeyboardInterrupt = mkExc("KeyboardInterrupt", BASEEXC)
    def makeExc(name, msg):
        i = new PyInst(EXC[name] or EXC.RuntimeError)
        i.d.args = mkT([] if (msg == undefined) else [msg])
        return i
    err = lambda name, msg: new Raise(makeExc(name, msg))
    def excText(exc):
        a = exc.d.args or []
        return "" if (a.length == 0) else ((a[0] if ((typeof(a[0])) == "string") else reprSync(a[0])) if (a.length == 1) else reprSync(mkT(a)))
    # ---------- names of types, truthiness ----------
    def typeName(v):
        if (v is null) or (v == undefined):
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
        if v instanceof Dict:
            return "dict"
        if v instanceof PySet:
            return "set"
        if v instanceof Range:
            return "range"
        if v instanceof PyInst:
            return v.cls.name
        if (v instanceof PyClass) or (v instanceof BType):
            return "type"
        if ((v instanceof PyFunc) or (v instanceof BFn)) or (v instanceof Bound):
            return "function"
        if v instanceof Module:
            return "module"
        if isHost(v):
            return v.$type() if v.$type else "object"
        return "object"
    def truthy(v):
        if ((((v is null) or (v == undefined)) or (v == False)) or (v == 0)) or (v == ""):
            return False
        if v == True:
            return True
        if (typeof(v)) == "number":
            return not isNaN(v)
        if Array.isArray(v):
            return v.length > 0
        if (v instanceof Dict) or (v instanceof PySet):
            return v.size > 0
        if v instanceof Range:
            return v.len > 0
        if v instanceof PyInst:
            let f = findAttr(v.cls, "__bool__")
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
        if x == (-Infinity):
            return "-inf"
        if Object.is(x, -0):
            return "-0"
        return String(x)
    def strRepr(s):
        q = "\"" if (s.includes("'") and (not s.includes("\""))) else "'"
        o = q
        for ch in s:
            const c = ch.codePointAt(0)
            o += ("\\" + q) if (ch == q) else ("\\\\" if (ch == "\\") else ("\\n" if (ch == "\n") else ("\\t" if (ch == "\t") else ("\\r" if (ch == "\r") else ((("\\x" + ("0" if (c < 16) else "")) + c.toString(16)) if ((c < 32) or (c == 127)) else ch)))))
        return o + q
    @generator
    def rep(v, depth):
        depth = depth or 0
        if depth > 30:
            return "..."
        if (v is null) or (v == undefined):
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
            return ((("(" + p.join(", ")) + ("," if (p.length == 1) else "")) + ")") if v.__t else (("[" + p.join(", ")) + "]")
        if v instanceof Dict:
            const p = []
            for k, x in v.m.values():
                p.push(((yield from rep(k, depth + 1)) + ": ") + (yield from rep(x, depth + 1)))
            return ("{" + p.join(", ")) + "}"
        if v instanceof PySet:
            if not v.size:
                return "set()"
            const p = []
            for x in v.m.values():
                p.push(yield from rep(x, depth + 1))
            return ("{" + p.join(", ")) + "}"
        if v instanceof Range:
            return (((("range(" + v.a) + ", ") + v.b) + ((", " + v.s) if (v.s != 1) else "")) + ")"
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__repr__")
            if f:
                return yield from callv(f, [v])
            if isSub(v.cls, BASEEXC):
                return ((v.cls.name + "(") + (v.d.args or []).map(reprSync).join(", ")) + ")"
            return ("<" + v.cls.name) + " object>"
        if v instanceof PyClass:
            return ("<class '" + v.name) + "'>"
        if v instanceof BType:
            return ("<class '" + v.name) + "'>"
        if v instanceof PyFunc:
            return ("<function " + v.name) + ">"
        if v instanceof BFn:
            return ("<built-in function " + v.name) + ">"
        if v instanceof Bound:
            return ("<bound method " + (v.fn.name or "")) + ">"
        if v instanceof Module:
            return ("<module '" + v.name) + "'>"
        if v instanceof PyIter:
            return "<iterator>"
        if isHost(v):
            return v.$repr() if v.$repr else (("<" + typeName(v)) + ">")
        return String(v)
    @generator
    def str(v):
        if (typeof(v)) == "string":
            return v
        if ((v is null) or (v == undefined)) or ((typeof(v)) != "object"):
            return yield from rep(v)
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__str__")
            if f:
                return yield from callv(f, [v])
            if isSub(v.cls, BASEEXC):
                return excText(v)
        return yield from rep(v)
    @arrow
    def _cbwlg8_18(g):
        r = g.next()
        while not r.done:
            r = g.next()
        return r.value
    run0 = _cbwlg8_18
    # finish a generator that never has to wait
    reprSync = lambda v: run0(rep(v))
    strSync = lambda v: run0(str(v))
    # ---------- tiny helpers for the built-in methods ----------
    @arrow
    def _cbwlg8_19(f):
        f.gen = True
        return f
    G = _cbwlg8_19
    @arrow
    def _cbwlg8_20(a, lo, hi, nm):
        if (a.length < lo) or (a.length > hi):
            raise err("TypeError", ((((((nm + "() takes ") + (("exactly " + lo) if (lo == hi) else ((("from " + lo) + " to ") + hi))) + " argument") + ("" if (hi == 1) else "s")) + " (") + a.length) + " given)")
    need = _cbwlg8_20
    @arrow
    def _cbwlg8_21(v, nm):
        if (typeof(v)) == "boolean":
            return +v
        if ((typeof(v)) != "number") or (not Number.isInteger(v)):
            raise err("TypeError", ((nm or "index") + " must be an integer, not ") + typeName(v))
        return v
    intArg = _cbwlg8_21
    kwGet = lambda k, name, d: k[name] if (k and (k[name] != undefined)) else d
    def normIdx(i, len, what):
        i = intArg(i)
        if i < 0:
            i += len
        if (i < 0) or (i >= len):
            raise err("IndexError", what + " index out of range")
        return i
    def sliceBounds(len, lo, hi, st):
        st = 1 if (st == None) else intArg(st, "slice step")
        if st == 0:
            raise err("ValueError", "slice step cannot be zero")
        @arrow
        def _cbwlg8_22(x, dflt, lowB, highB):
            if x == None:
                return dflt
            x = intArg(x, "slice index")
            if x < 0:
                x += len
            return Math.max(lowB, Math.min(highB, x))
        clamp = _cbwlg8_22
        if st > 0:
            return {"a": clamp(lo, 0, 0, len), "b": clamp(hi, len, 0, len), "s": st}
        return {"a": clamp(lo, len - 1, -1, len - 1), "b": (-1) if ((lo == undefined) and (hi == None)) else clamp(hi, -1, -1, len - 1), "s": st}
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
    @arrow
    def _cbwlg8_23(a, b):
        if b == 0:
            raise err("ZeroDivisionError", "modulo by zero")
        r = a % b
        return (r + b) if ((r != 0) and ((r < 0) != (b < 0))) else r
    pmod = _cbwlg8_23
    @arrow
    def _cbwlg8_24(a, b):
        if b == 0:
            raise err("ZeroDivisionError", "integer division or modulo by zero")
        return Math.floor(a / b)
    fdiv = _cbwlg8_24
    def pyRound(x, nd):
        if (nd == None) or (nd == undefined):
            const r = Math.round(x)
            return ((2 * Math.round(x / 2)) if (Math.abs(x % 1) == 0.5) else r) + 0
        f = Math.pow(10, nd)
        v = Math.round(Math.abs(x) * f) / f
        return (Math.sign(x) * (Number(v.toFixed(Math.max(0, nd))) if isFinite(v) else v)) + 0
    # ---------- format specs: f"{x:>8.2f}" and "{:,}".format(n) ----------
    def fmtSpec(v, spec):
        if not spec:
            return strSync(v)
        m = regex("^(?:(.)?([<>^=]))?([+\\- ])?(#)?(0)?(\\d+)?([,_])?(?:\\.(\\d+))?([bcdeEfFgGnosxX%])?$", "s").exec(spec)
        if not m:
            raise err("ValueError", ("invalid format specifier '" + spec) + "'")
        fill = m[1]
        align = m[2]
        sign = m[3] or "-"
        alt = m[4]
        zero = m[5]
        width = (+m[6]) if m[6] else 0
        grp = m[7]
        prec = (+m[8]) if (m[8] != None) else None
        type = m[9]
        let body
        isNum = ((typeof(v)) == "number") or ((typeof(v)) == "boolean")
        if ((typeof(v)) == "boolean") and (not type):
            isNum = False
        if isNum:
            let x = +v
            let neg = (x < 0) or Object.is(x, -0)
            x = Math.abs(x)
            if not type:
                type = "d" if (Number.isInteger(x) and (prec == None)) else ("g" if (prec != None) else "r")
            if (type == "d") or (type == "n"):
                if not Number.isInteger(x):
                    raise err("ValueError", "Unknown format code 'd' for object of type 'float'")
                body = String(x)
            elif (type == "f") or (type == "F"):
                body = x.toFixed(6 if (prec == None) else prec)
            elif (type == "e") or (type == "E"):
                body = x.toExponential(6 if (prec == None) else prec).replace(regex("e([+-])(\\d)$", ""), "e$10$2")
                if type == "E":
                    body = body.toUpperCase()
            elif (type == "g") or (type == "G"):
                const p = 6 if (prec == None) else Math.max(1, prec)
                const e = 0 if (x == 0) else Math.floor(Math.log10(x))
                body = x.toExponential(p - 1).replace(regex("\\.?0+e", ""), "e").replace(regex("e([+-])(\\d)$", ""), "e$10$2") if ((e < (-4)) or (e >= p)) else String(parseFloat(x.toPrecision(p)))
            elif type == "%":
                body = (x * 100).toFixed(6 if (prec == None) else prec) + "%"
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
                raise err("ValueError", ((("Unknown format code '" + type) + "' for object of type '") + typeName(v)) + "'")
            if grp and regex("^[0-9]", "").test(body):
                const [ip, fp] = body.split(".")
                body = ip.replace(regex("\\B(?=(\\d{3})+(?!\\d))", "g"), grp) + (("." + fp) if (fp != None) else "")
            const sg = "-" if neg else ("+" if (sign == "+") else (" " if (sign == " ") else ""))
            if zero and (not align):
                fill = "0"
                align = "="
            if not align:
                align = ">"
            if not fill:
                fill = " "
            const len = sg.length + body.length
            const pad = Math.max(0, width - len)
            if align == "=":
                return (sg + fill.repeat(pad)) + body
            if align == "<":
                return (sg + body) + fill.repeat(pad)
            if align == "^":
                const l = pad >> 1
                return ((fill.repeat(l) + sg) + body) + fill.repeat(pad - l)
            return (fill.repeat(pad) + sg) + body
        body = strSync(v)
        if type and (type != "s"):
            raise err("ValueError", ((("Unknown format code '" + type) + "' for object of type '") + typeName(v)) + "'")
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
            return (fill.repeat(l) + body) + fill.repeat(pad - l)
        return body + fill.repeat(pad)
    @generator
    def fmtValue(v, conv, spec):
        if (conv == "r") or (conv == "a"):
            v = yield from rep(v)
        elif conv == "s":
            v = yield from str(v)
        if (v instanceof PyInst) and spec:
            const f = findAttr(v.cls, "__format__")
            if f:
                return yield from callv(f, [v, spec])
        return fmtSpec(v, spec)
    # "%d items" % x
    @generator
    def pctFormat(f, args):
        arr = args if isTuple(args) else [args]
        ai = 0
        named = args instanceof Dict
        out = ""
        re = regex("%(?:\\(([^)]*)\\))?([#0\\- +]*)(\\*|\\d+)?(?:\\.(\\d+))?([diouxXeEfFgGcrsa%])", "g")
        last = 0
        let m
        js(r"""while ((m = re.exec(f))) {
    out += f.slice(last, m.index); last = re.lastIndex; const t = m[5]; if (t === '%') { out += '%'; continue; }
    const v = named && m[1] != null ? args.get(m[1]) : arr[ai++]; if (v === undefined && !(named && m[1] != null)) throw err('TypeError', 'not enough arguments for format string');
    const flags = m[2] || '', w = m[3] === '*' ? arr[ai - 1] : m[3] || '', prec = m[4];
    let s;
    if (t === 's') s = yield* str(v); else if (t === 'r' || t === 'a') s = yield* rep(v); else if (t === 'c') s = typeof v === 'number' ? String.fromCodePoint(v) : String(v);
    else { const sp = (flags.includes('+') ? '+' : flags.includes(' ') ? ' ' : '') + (flags.includes('0') && !flags.includes('-') ? '0' : '') + (w ? (flags.includes('-') ? '<' : '>') + w : '') + (prec != null ? '.' + prec : '') + (t === 'i' || t === 'u' ? 'd' : t); out += fmtSpec(typeof v === 'number' ? (t === 'd' || t === 'i' || t === 'u' ? Math.trunc(v) : v) : +v, sp.replace(/^([+ ]?)(0?)([<>])/, '$1$2$3').replace(/^([+ ]?)0>/, '$10')); continue; }
    if (prec != null && t === 's') s = s.slice(0, +prec); if (w) s = flags.includes('-') ? s.padEnd(+w) : s.padStart(+w); out += s;
  }""")
        return out + f.slice(last)
    # "{} and {name:>5}".format(...)
    @generator
    def strFormat(f, a, k):
        auto = 0
        out = ""
        i = 0
        while i < f.length:
            const c = f[i]
            if c == "{":
                if f[i + 1] == "{":
                    out += "{"
                    i += 2
                    continue
                const j = f.indexOf("}", i)
                if j < 0:
                    raise err("ValueError", "Single '{' encountered in format string")
                let field = f.slice(i + 1, j)
                let conv = None
                let spec = ""
                const ci = field.indexOf(":")
                if ci >= 0:
                    spec = field.slice(ci + 1)
                    field = field.slice(0, ci)
                const bi = field.indexOf("!")
                if bi >= 0:
                    conv = field.slice(bi + 1)
                    field = field.slice(0, bi)
                if spec.includes("{"):
                    js(r"""spec = spec.replace(/\{(\w*)\}/g, (_, nm) => strSync(nm === '' ? a[auto++] : /^\d+$/.test(nm) ? a[+nm] : k[nm]));""")
                const base = field.split(regex("[.\\[]", ""))[0]
                js(r"""let v = base === '' ? a[auto++] : /^\d+$/.test(base) ? a[+base] : k && k[base];""")
                declare v
                if v == undefined:
                    raise err("IndexError" if ((base == "") or regex("^\\d+$", "").test(base)) else "KeyError", (("Replacement index " + ((auto - 1) if (base == "") else base)) + " out of range for positional args tuple") if ((base == "") or regex("^\\d+$", "").test(base)) else strRepr(base))
                const rest = field.slice(base.length)
                const re = regex("\\.(\\w+)|\\[(\\w+)\\]", "g")
                let mm
                js(r"""while ((mm = re.exec(rest))) v = mm[1] ? yield* getAttr(v, mm[1]) : yield* getItem(v, /^\d+$/.test(mm[2]) ? +mm[2] : mm[2]);""")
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
    @generator
    def toList(v):
        if Array.isArray(v):
            return v
        if (typeof(v)) == "string":
            return Array.from(v)
        if v instanceof Dict:
            return v.keys()
        if v instanceof PySet:
            return v.vals()
        if v instanceof Range:
            const n = v.len
            if n > 5e6:
                raise err("MemoryError" if ("MemoryError" in EXC) else "RuntimeError", "range is too big to make a list")
            const o = new Array(n)
            cfor let i = 0; i < n; i += 1:
                o[i] = v.a + (i * v.s)
            return o
        if v instanceof PyIter:
            const r = v.arr.slice(v.i)
            v.i = v.arr.length
            return r
        if v instanceof PyInst:
            const it = findAttr(v.cls, "__iter__")
            if it:
                const r = yield from callv(it, [v])
                if r == v:
                    const nx = findAttr(v.cls, "__next__")
                    if not nx:
                        raise err("TypeError", "iter() returned an object with no __next__")
                    const out = []
                    cfor ; ; :
                        try:
                            out.push(yield from callv(nx, [v]))
                        except Exception as e:
                            if (e instanceof Raise) and isSub(e.exc.cls, EXC.StopIteration):
                                break
                            raise e
                        if out.length > 5e6:
                            raise err("RuntimeError", "this iterator never stops")
                    return out
                return yield from toList(r)
            const gi = findAttr(v.cls, "__getitem__")
            if gi:
                const out = []
                cfor let i = 0; ; i += 1:
                    try:
                        out.push(yield from callv(gi, [v, i]))
                    except Exception as e:
                        if (e instanceof Raise) and isSub(e.exc.cls, EXC.IndexError):
                            break
                        raise e
                return out
        if isHost(v) and v.$iter:
            return v.$iter()
        raise err("TypeError", ("'" + typeName(v)) + "' object is not iterable")
    # sorting: a stable merge sort that can ask a user's __lt__ or key function
    @generator
    def msort(arr, lt):
        if arr.length < 2:
            return arr.slice()
        mid = arr.length >> 1
        l = yield from msort(arr.slice(0, mid), lt)
        r = yield from msort(arr.slice(mid), lt)
        out = []
        i = 0
        j = 0
        while (i < l.length) and (j < r.length):
            if yield from lt(r[j], l[i]):
                js(r"""out.push(r[j++]);""")
            else:
                js(r"""out.push(l[i++]);""")
        while i < l.length:
            js(r"""out.push(l[i++]);""")
        while j < r.length:
            js(r"""out.push(r[j++]);""")
        return out
    @generator
    def sortBy(items, key, reverse):
        keys = []
        for x in items:
            keys.push((yield from callv(key, [x])) if key else x)
        const idx = items.map(lambda _, i: i)
        @generator
        def _cbwlg8_25(a, b):
            return yield from order("<", keys[a], keys[b])
        sorted = yield from msort(idx, _cbwlg8_25)
        if reverse:
            # reversed but stable for equal keys
            const out = []
            let i = 0
            const n = sorted.length
            const groups = []
            while i < n:
                let j = i + 1
                while (j < n) and (not (yield from order("<", keys[sorted[i]], keys[sorted[j]]))):
                    j += 1
                groups.push(sorted.slice(i, j))
                i = j
            groups.reverse().forEach(lambda g: g.forEach(lambda x: out.push(items[x])))
            return out
        return sorted.map(lambda i: items[i])
    # ---------- the methods of str, list, dict, set, tuple ----------
    @arrow
    def _cbwlg8_26(s, chars, l, r):
        if chars == None:
            return s.trim() if (l and r) else (s.replace(regex("^\\s+", ""), "") if l else s.replace(regex("\\s+$", ""), ""))
        a = 0
        b = s.length
        if l:
            while (a < b) and chars.includes(s[a]):
                a += 1
        if r:
            while (b > a) and chars.includes(s[b - 1]):
                b -= 1
        return s.slice(a, b)
    pyStrip = _cbwlg8_26
    @arrow
    def _cbwlg8_27(v, nm):
        if (typeof(v)) != "string":
            raise err("TypeError", (nm + " must be str, not ") + typeName(v))
        return v
    strArg = _cbwlg8_27
    @arrow
    def _cbwlg8_28(s, a, k):
        sep = a[0] if (a[0] != undefined) else kwGet(k, "sep", None)
        mx = a[1] if (a[1] != undefined) else kwGet(k, "maxsplit", -1)
        if sep is null:
            const parts = [] if (s.trim() == "") else s.trim().split(regex("\\s+", ""))
            if (mx >= 0) and (parts.length > (mx + 1)):
                const head = parts.slice(0, mx)
                let rest = s.trim()
                for h in head:
                    rest = rest.slice(rest.indexOf(h) + h.length).replace(regex("^\\s+", ""), "")
                return head.concat([rest])
            return parts
        if sep == "":
            raise err("ValueError", "empty separator")
        const parts = s.split(sep)
        if (mx >= 0) and (parts.length > (mx + 1)):
            return parts.slice(0, mx).concat([parts.slice(mx).join(sep)])
        return parts
    @arrow
    def _cbwlg8_29(s, a, k):
        sep = a[0] if (a[0] != undefined) else None
        mx = a[1] if (a[1] != undefined) else kwGet(k, "maxsplit", -1)
        if sep is null:
            return STR.split(s, [None, mx], None)
        parts = s.split(sep)
        if (mx >= 0) and (parts.length > (mx + 1)):
            return [parts.slice(0, parts.length - mx).join(sep)].concat(parts.slice(parts.length - mx))
        return parts
    @generator
    def _cbwlg8_30(s, a):
        items = yield from toList(a[0])
        for x in items:
            if (typeof(x)) != "string":
                raise err("TypeError", ("sequence item: expected str instance, " + typeName(x)) + " found")
        return items.join(s)
    @arrow
    def _cbwlg8_31(s, a):
        strArg(a[0], "replace() argument 1")
        n = (-1) if (a[2] == undefined) else a[2]
        if n < 0:
            return s.split(a[0]).join(a[1])
        out = ""
        i = 0
        c = 0
        while c < n:
            const j = s.indexOf(a[0], i)
            if j < 0:
                break
            out += s.slice(i, j) + a[1]
            i = j + a[0].length
            c += 1
        return out + s.slice(i)
    @arrow
    def _cbwlg8_32(s, a):
        i = s.indexOf(a[0], a[1] or 0)
        if i < 0:
            raise err("ValueError", "substring not found")
        return i
    @arrow
    def _cbwlg8_33(s, a):
        i = s.lastIndexOf(a[0])
        if i < 0:
            raise err("ValueError", "substring not found")
        return i
    @arrow
    def _cbwlg8_34(s, a):
        w = a[0]
        sg = s[0] if regex("^[+-]", "").test(s) else ""
        b = s.slice(1) if sg else s
        return sg + b.padStart(w - sg.length, "0")
    @arrow
    def _cbwlg8_35(s, a):
        w = a[0]
        f = a[1] or " "
        pad = Math.max(0, w - s.length)
        l = pad >> 1
        return (f.repeat(l) + s) + f.repeat(pad - l)
    @generator
    def _cbwlg8_36(s, a, k):
        return yield from strFormat(s, a, k or {})
    @generator
    def _cbwlg8_37(s, a):
        k = {}
        @arrow
        def _cbwlg8_38(x):
            k[x] = a[0].get(x)
        a[0].keys().forEach(_cbwlg8_38)
        return yield from strFormat(s, [], k)
    @arrow
    def _cbwlg8_39(s, a):
        i = s.indexOf(a[0])
        return mkT([s, "", ""]) if (i < 0) else mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)])
    @arrow
    def _cbwlg8_40(s, a):
        i = s.lastIndexOf(a[0])
        return mkT(["", "", s]) if (i < 0) else mkT([s.slice(0, i), a[0], s.slice(i + a[0].length)])
    STR = {"upper": lambda s: s.toUpperCase(), "lower": lambda s: s.toLowerCase(), "casefold": lambda s: s.toLowerCase(), "swapcase": lambda s: Array.from(s, lambda c: c.toLowerCase() if (c == c.toUpperCase()) else c.toUpperCase()).join(""), "title": lambda s: s.toLowerCase().replace(regex("(^|[^A-Za-z'])([a-z])", "g"), lambda m, a, b: a + b.toUpperCase()), "capitalize": lambda s: s.charAt(0).toUpperCase() + s.slice(1).toLowerCase(), "strip": lambda s, a: pyStrip(s, a[0], True, True), "lstrip": lambda s, a: pyStrip(s, a[0], True, False), "rstrip": lambda s, a: pyStrip(s, a[0], False, True), "split": _cbwlg8_28, "rsplit": _cbwlg8_29, "splitlines": lambda s: s.split(regex("\\r?\\n", "")).filter(lambda x, i, arr: not ((i == (arr.length - 1)) and (x == ""))), "join": G(_cbwlg8_30), "replace": _cbwlg8_31, "startswith": lambda s, a: a[0].some(lambda p: s.startsWith(p, a[1] or 0)) if Array.isArray(a[0]) else s.startsWith(strArg(a[0], "startswith() argument"), a[1] or 0), "endswith": lambda s, a: a[0].some(lambda p: s.endsWith(p)) if Array.isArray(a[0]) else s.endsWith(strArg(a[0], "endswith() argument")), "find": lambda s, a: s.indexOf(a[0], a[1] or 0), "rfind": lambda s, a: s.lastIndexOf(a[0]), "index": _cbwlg8_32, "rindex": _cbwlg8_33, "count": lambda s, a: (s.length + 1) if (a[0] == "") else (s.split(a[0]).length - 1), "isdigit": lambda s: regex("^[0-9]+$", "").test(s), "isnumeric": lambda s: regex("^[0-9]+$", "").test(s), "isdecimal": lambda s: regex("^[0-9]+$", "").test(s), "isalpha": lambda s: regex("^[A-Za-zÀ-￿]+$", "").test(s), "isalnum": lambda s: regex("^[A-Za-z0-9À-￿]+$", "").test(s), "isspace": lambda s: regex("^\\s+$", "").test(s), "isupper": lambda s: (s != s.toLowerCase()) and (s == s.toUpperCase()), "islower": lambda s: (s != s.toUpperCase()) and (s == s.toLowerCase()), "isidentifier": lambda s: regex("^[A-Za-z_][A-Za-z0-9_]*$", "").test(s), "istitle": lambda s: (s != "") and (STR.title(s) == s), "zfill": _cbwlg8_34, "center": _cbwlg8_35, "ljust": lambda s, a: s.padEnd(a[0], a[1] or " "), "rjust": lambda s, a: s.padStart(a[0], a[1] or " "), "format": G(_cbwlg8_36), "format_map": G(_cbwlg8_37), "partition": _cbwlg8_39, "rpartition": _cbwlg8_40, "removeprefix": lambda s, a: s.slice(a[0].length) if s.startsWith(a[0]) else s, "removesuffix": lambda s, a: s.slice(0, -a[0].length) if (a[0] and s.endsWith(a[0])) else s, "expandtabs": lambda s, a: s.replace(regex("\\t", "g"), " ".repeat(a[0] or 8)), "__len__": lambda s: s.length}
    @arrow
    def _cbwlg8_41(l, a):
        if l.__t:
            raise err("AttributeError", "'tuple' object has no attribute 'append'")
        need(a, 1, 1, "append")
        l.push(a[0])
        return None
    @generator
    def _cbwlg8_42(l, a):
        it = yield from toList(a[0])
        c = it.slice()
        for x in c:
            l.push(x)
        return None
    @arrow
    def _cbwlg8_43(l, a):
        i = intArg(a[0])
        if i < 0:
            i = Math.max(0, l.length + i)
        l.splice(Math.min(i, l.length), 0, a[1])
        return None
    @arrow
    def _cbwlg8_44(l, a):
        if not l.length:
            raise err("IndexError", "pop from empty list")
        i = normIdx(a[0], l.length, "pop") if a.length else (l.length - 1)
        return l.splice(i, 1)[0]
    @generator
    def _cbwlg8_45(l, a):
        cfor let i = 0; i < l.length; i += 1:
            if yield from eqv(l[i], a[0]):
                l.splice(i, 1)
                return None
        raise err("ValueError", "list.remove(x): x not in list")
    @generator
    def _cbwlg8_46(l, a):
        cfor let i = a[1] or 0; i < l.length; i += 1:
            if yield from eqv(l[i], a[0]):
                return i
        raise err("ValueError", "list.index(x): x not in list")
    @generator
    def _cbwlg8_47(l, a):
        n = 0
        for x in l:
            if yield from eqv(x, a[0]):
                n += 1
        return n
    @generator
    def _cbwlg8_48(l, a, k):
        s = yield from sortBy(l, kwGet(k, "key", None), truthy(kwGet(k, "reverse", False)))
        @arrow
        def _cbwlg8_49(x, i):
            l[i] = x
        s.forEach(_cbwlg8_49)
        return None
    @arrow
    def _cbwlg8_50(l):
        l.reverse()
        return None
    @arrow
    def _cbwlg8_51(l):
        l.length = 0
        return None
    LIST = {"append": _cbwlg8_41, "extend": G(_cbwlg8_42), "insert": _cbwlg8_43, "pop": _cbwlg8_44, "remove": G(_cbwlg8_45), "index": G(_cbwlg8_46), "count": G(_cbwlg8_47), "sort": G(_cbwlg8_48), "reverse": _cbwlg8_50, "copy": lambda l: l if l.__t else l.slice(), "clear": _cbwlg8_51}
    TUPLE = {"index": LIST.index, "count": LIST.count}
    @arrow
    def _cbwlg8_52(d, a):
        v = d.get(a[0])
        return (a[1] if (a.length > 1) else None) if (v == undefined) else v
    @arrow
    def _cbwlg8_53(d, a):
        v = d.get(a[0])
        if v == undefined:
            if a.length > 1:
                return a[1]
            raise err("KeyError", reprSync(a[0]))
        d.del(a[0])
        return v
    @arrow
    def _cbwlg8_54(d):
        it = d.items()
        if not it.length:
            raise err("KeyError", "popitem(): dictionary is empty")
        e = it[it.length - 1]
        d.del(e[0])
        return e
    @arrow
    def _cbwlg8_55(d, a):
        v = d.get(a[0])
        if v != undefined:
            return v
        x = a[1] if (a.length > 1) else None
        d.set(a[0], x)
        return x
    @generator
    def _cbwlg8_56(d, a, k):
        if a[0] instanceof Dict:
            a[0].items().forEach(lambda e: d.set(e[0], e[1]))
        elif a[0] != None:
            for e in yield from toList(a[0]):
                d.set(e[0], e[1])
        if k:
            Object.keys(k).forEach(lambda x: d.set(x, k[x]))
        return None
    @arrow
    def _cbwlg8_57(d):
        n = new Dict()
        d.items().forEach(lambda e: n.set(e[0], e[1]))
        return n
    @arrow
    def _cbwlg8_58(d):
        d.m.clear()
        return None
    DICT = {"get": _cbwlg8_52, "keys": lambda d: d.keys(), "values": lambda d: d.vals(), "items": lambda d: d.items(), "pop": _cbwlg8_53, "popitem": _cbwlg8_54, "setdefault": _cbwlg8_55, "update": G(_cbwlg8_56), "copy": _cbwlg8_57, "clear": _cbwlg8_58}
    @arrow
    def _cbwlg8_59(s, a):
        s.add(a[0])
        return None
    @arrow
    def _cbwlg8_60(s, a):
        if not s.del(a[0]):
            raise err("KeyError", reprSync(a[0]))
        return None
    @arrow
    def _cbwlg8_61(s, a):
        s.del(a[0])
        return None
    @arrow
    def _cbwlg8_62(s):
        v = s.vals()
        if not v.length:
            raise err("KeyError", "pop from an empty set")
        s.del(v[0])
        return v[0]
    @arrow
    def _cbwlg8_63(s):
        s.m.clear()
        return None
    @generator
    def _cbwlg8_64(s, a):
        for o in a:
            for x in yield from toList(o):
                s.add(x)
        return None
    @generator
    def _cbwlg8_65(s, a):
        r = new PySet(s.vals())
        for o in a:
            for x in yield from toList(o):
                r.add(x)
        return r
    @generator
    def _cbwlg8_66(s, a):
        r = new PySet(s.vals())
        for o in a:
            const t = new PySet(yield from toList(o))
            r = new PySet(r.vals().filter(lambda x: t.has(x)))
        return r
    @generator
    def _cbwlg8_67(s, a):
        r = new PySet(s.vals())
        for o in a:
            for x in yield from toList(o):
                r.del(x)
        return r
    @generator
    def _cbwlg8_68(s, a):
        t = new PySet(yield from toList(a[0]))
        return new PySet(s.vals().filter(lambda x: not t.has(x)).concat(t.vals().filter(lambda x: not s.has(x))))
    @generator
    def _cbwlg8_69(s, a):
        t = new PySet(yield from toList(a[0]))
        return s.vals().every(lambda x: t.has(x))
    @generator
    def _cbwlg8_70(s, a):
        t = yield from toList(a[0])
        return t.every(lambda x: s.has(x))
    @generator
    def _cbwlg8_71(s, a):
        t = yield from toList(a[0])
        return not t.some(lambda x: s.has(x))
    SETM = {"add": _cbwlg8_59, "remove": _cbwlg8_60, "discard": _cbwlg8_61, "pop": _cbwlg8_62, "clear": _cbwlg8_63, "copy": lambda s: new PySet(s.vals()), "update": G(_cbwlg8_64), "union": G(_cbwlg8_65), "intersection": G(_cbwlg8_66), "difference": G(_cbwlg8_67), "symmetric_difference": G(_cbwlg8_68), "issubset": G(_cbwlg8_69), "issuperset": G(_cbwlg8_70), "isdisjoint": G(_cbwlg8_71)}
    NUMM = {"is_integer": lambda n: Number.isInteger(n), "bit_length": lambda n: 0 if (n == 0) else (Math.floor(Math.log2(Math.abs(n))) + 1), "conjugate": lambda n: n, "__abs__": lambda n: Math.abs(n)}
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
    dbg = {"on": False, "bps": new Set(), "mode": "run", "depth": 0, "paused": None, "last": None}
    @arrow
    def _cbwlg8_72(sc):
        while sc.parent:
            sc = sc.parent
        return sc
    rootOf = _cbwlg8_72
    def lookup(sc, name):
        cfor let s = sc; s; s = s.parent:
            const x = s.v[name]
            if x != undefined:
                return x
        b = BI[name]
        if b != undefined:
            return b
        raise err("NameError", ("name '" + name) + "' is not defined")
    def setName(sc, name, val):
        if sc.glob and sc.glob.has(name):
            rootOf(sc).v[name] = val
            return
        if sc.nl and sc.nl.has(name):
            cfor let s = sc.parent; s; s = s.parent:
                if s.v[name] != undefined:
                    s.v[name] = val
                    return
            raise err("SyntaxError", ("no binding for nonlocal '" + name) + "' found")
        sc.v[name] = None if (val == undefined) else val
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
            if (not p.kwonly) and (ai < args.length):
                if kw and (kw[p.name] != undefined):
                    raise err("TypeError", ((nm + " got multiple values for argument '") + p.name) + "'")
                js(r"""v[p.name] = args[ai++];""")
            elif kw and (kw[p.name] != undefined):
                v[p.name] = kw[p.name]
                used += 1
            elif p.def != undefined:
                v[p.name] = f.defs[i]
            else:
                const miss = ps.filter(lambda q, j: (((not q.star) and (q.def == undefined)) and (not ((not q.kwonly) and (j < args.length)))) and (not (kw and (kw[q.name] != undefined)))).map(lambda q: ("'" + q.name) + "'")
                raise err("TypeError", (((((((nm + " missing ") + miss.length) + " required ") + ("keyword-only" if ps.some(lambda q: q.kwonly and miss.includes(("'" + q.name) + "'")) else "positional")) + " argument") + ("" if (miss.length == 1) else "s")) + ": ") + (miss.join(" and ") if (miss.length < 3) else ((miss.slice(0, -1).join(", ") + ", and ") + miss[miss.length - 1])))
        if ai < args.length:
            const max = ps.filter(lambda p: (not p.star) and (not p.kwonly)).length
            raise err("TypeError", ((((((((nm + " takes ") + max) + " positional argument") + ("" if (max == 1) else "s")) + " but ") + args.length) + " ") + ("was" if (args.length == 1) else "were")) + " given")
        nkw = Object.keys(kw).length if kw else 0
        if nkw > used:
            if not kwargs:
                const bad = Object.keys(kw).find(lambda k: not ps.some(lambda p: (p.name == k) and (not p.star)))
                raise err("TypeError", ((nm + " got an unexpected keyword argument '") + bad) + "'")
            @arrow
            def _cbwlg8_73(k):
                if not ps.some(lambda p: (p.name == k) and (not p.star)):
                    kwargs.set(k, kw[k])
            Object.keys(kw).forEach(_cbwlg8_73)
        if kwargs:
            const p = ps.find(lambda x: x.star == "**")
            v[p.name] = kwargs
    @generator
    def callFunc(f, args, kw):
        sc = new Scope(f.closure, "fn")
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
            const r = yield from execBlock(f.body, sc)
            return r.v if (r and (r.c == 3)) else None
        except Exception as e:
            if e instanceof Raise:
                js(r"""(e.exc.tb || (e.exc.tb = [])).push({ fn: f.name, file: f.file, line: fr.line });""")
            raise e
        finally:
            st.pop()
    @generator
    def callv(f, args, kw):
        if f instanceof PyFunc:
            return yield from callFunc(f, args, kw)
        if f instanceof BFn:
            let r = (yield from f.fn(args, kw or None)) if f.gen else f.fn(args, kw or None)
            if r and ((typeof(r.then)) == "function"):
                r = yield r
            return None if (r == undefined) else r
        if f instanceof Bound:
            return yield from callv(f.fn, [f.self].concat(args), kw)
        if f instanceof PyClass:
            return yield from instantiate(f, args, kw)
        if f instanceof PyInst:
            const c = findAttr(f.cls, "__call__")
            if c:
                return yield from callv(c, [f].concat(args), kw)
        if isHost(f) and f.$call:
            let r = f.$call(args, kw or None)
            if r and ((typeof(r.then)) == "function"):
                r = yield r
            return None if (r == undefined) else r
        raise err("TypeError", ("'" + typeName(f)) + "' object is not callable")
    @generator
    def instantiate(cls, args, kw):
        o = new PyInst(cls)
        if isSub(cls, BASEEXC):
            o.d.args = mkT(args.slice())
        init = findAttr(cls, "__init__")
        if init:
            yield from callv(init, [o].concat(args), kw)
        return o
    # ---------- attributes ----------
    @generator
    def bindAttr(c, o):
        if (c instanceof PyFunc) or (c instanceof BFn):
            return new Bound(o, c)
        if c instanceof Prop:
            return yield from callv(c.fget, [o])
        if c instanceof SMethod:
            return c.fn
        if c instanceof CMethod:
            return new Bound(o.cls, c.fn)
        return c
    @arrow
    def _cbwlg8_74(tbl, name, self):
        m = tbl[name]
        return new BFn(name, lambda a, k: m(self, a, k), not (not m.gen))
    wrapM = _cbwlg8_74
    @generator
    def getAttr(o, name):
        if o instanceof PyInst:
            const d = o.d[name]
            if d != undefined:
                return d
            const c = findAttr(o.cls, name)
            if c != undefined:
                return yield from bindAttr(c, o)
            const ga = findAttr(o.cls, "__getattr__")
            if ga:
                return yield from callv(ga, [o, name])
            if name == "__class__":
                return o.cls
            if name == "__dict__":
                const d2 = new Dict()
                Object.keys(o.d).forEach(lambda k: d2.set(k, o.d[k]))
                return d2
            raise err("AttributeError", ((("'" + o.cls.name) + "' object has no attribute '") + name) + "'")
        if (typeof(o)) == "string":
            if STR[name]:
                return wrapM(STR, name, o)
        elif Array.isArray(o):
            const t = TUPLE if o.__t else LIST
            if t[name]:
                return wrapM(t, name, o)
        elif o instanceof Dict:
            if DICT[name]:
                return wrapM(DICT, name, o)
        elif o instanceof PySet:
            if SETM[name]:
                return wrapM(SETM, name, o)
        elif ((typeof(o)) == "number") or ((typeof(o)) == "boolean"):
            if NUMM[name]:
                return wrapM(NUMM, name, +o)
            if name == "real":
                return +o
            if name == "imag":
                return 0
        elif o instanceof PyClass:
            if name == "__name__":
                return o.name
            const c = findAttr(o, name)
            if c != undefined:
                if c instanceof CMethod:
                    return new Bound(o, c.fn)
                if c instanceof SMethod:
                    return c.fn
                if c instanceof Prop:
                    return c
                return c
        elif o instanceof BType:
            if name == "__name__":
                return o.name
            if o.methods and o.methods[name]:
                const m = o.methods[name]
                return new BFn(name, lambda a, k: m(a[0], a.slice(1), k), not (not m.gen))
            if o.statics and o.statics[name]:
                return o.statics[name]
        elif o instanceof Module:
            const v = o.attrs[name]
            if v != undefined:
                return v
            raise err("AttributeError", ((("module '" + o.name) + "' has no attribute '") + name) + "'")
        elif o instanceof SuperP:
            const m = mroOf(o.inst.cls)
            let i = m.indexOf(o.cls) + 1
            cfor ; i < m.length; i += 1:
                const c = m[i].attrs[name]
                if c != undefined:
                    return yield from bindAttr(c, o.inst)
            raise err("AttributeError", ("'super' object has no attribute '" + name) + "'")
        elif (o instanceof PyFunc) or (o instanceof BFn):
            if name == "__name__":
                return o.name
            if name == "__doc__":
                return o.doc or None
        elif o instanceof Bound:
            if name == "__name__":
                return o.fn.name
            if name == "__self__":
                return o.self
        elif o instanceof Range:
            if name == "start":
                return o.a
            if name == "stop":
                return o.b
            if name == "step":
                return o.s
        elif o instanceof Prop:
            if name == "setter":
                return new BFn("setter", lambda a: new Prop(o.fget, a[0]))
            if name == "getter":
                return new BFn("getter", lambda a: new Prop(a[0], o.fset))
        elif isHost(o):
            const v = o.$get(name)
            if v != undefined:
                return v
        if (o is null) or (o == undefined):
            raise err("AttributeError", ("'NoneType' object has no attribute '" + name) + "'")
        raise err("AttributeError", ((("'" + typeName(o)) + "' object has no attribute '") + name) + "'")
    @generator
    def setAttr(o, name, v):
        if o instanceof PyInst:
            const c = findAttr(o.cls, name)
            if c instanceof Prop:
                if not c.fset:
                    raise err("AttributeError", ("can't set attribute '" + name) + "'")
                yield from callv(c.fset, [o, v])
                return
            const sa = findAttr(o.cls, "__setattr__")
            if sa and (not (sa instanceof BFn)):
                yield from callv(sa, [o, name, v])
                return
            o.d[name] = v
            return
        if o instanceof PyClass:
            o.attrs[name] = v
            return
        if isHost(o):
            let r = o.$set(name, v)
            if r and ((typeof(r.then)) == "function"):
                yield r
            return
        raise err("AttributeError", ((("can't set attribute '" + name) + "' on '") + typeName(o)) + "'")
    # ---------- items: a[i], a[i:j], a[k] = v ----------
    @generator
    def getItem(o, i):
        if Array.isArray(o):
            if i instanceof Slice:
                const r = sliceIdx(o.length, i.lo, i.hi, i.st).map(lambda x: o[x])
                return mkT(r) if o.__t else r
            return o[normIdx(i, o.length, "tuple" if o.__t else "list")]
        if (typeof(o)) == "string":
            if i instanceof Slice:
                return sliceIdx(o.length, i.lo, i.hi, i.st).map(lambda x: o[x]).join("")
            return o[normIdx(i, o.length, "string")]
        if o instanceof Dict:
            const v = o.get(i)
            if v != undefined:
                return v
            if o.dflt:
                const d = yield from callv(o.dflt, [])
                o.set(i, d)
                return d
            raise err("KeyError", yield from rep(i))
        if o instanceof Range:
            if i instanceof Slice:
                const ix = sliceIdx(o.len, i.lo, i.hi, i.st)
                return ix.map(lambda k: o.a + (k * o.s))
            return o.a + (normIdx(i, o.len, "range") * o.s)
        if o instanceof PyInst:
            const f = findAttr(o.cls, "__getitem__")
            if f:
                return yield from callv(f, [o, i])
        if isHost(o) and o.$item:
            const v = o.$item(i)
            if v != undefined:
                return v
            raise err("KeyError", yield from rep(i))
        raise err("TypeError", ("'" + typeName(o)) + "' object is not subscriptable")
    @generator
    def setItem(o, i, v):
        if Array.isArray(o) and (not o.__t):
            if i instanceof Slice:
                const idx = sliceIdx(o.length, i.lo, i.hi, i.st)
                const items = (yield from toList(v)).slice()
                if (i.st == None) or (i.st == 1):
                    js(r"""const { a, b } = sliceBounds(o.length, i.lo, i.hi, 1);""")
                    declare a, b
                    o.splice(a, Math.max(0, b - a), *items)
                else:
                    if items.length != idx.length:
                        raise err("ValueError", (("attempt to assign sequence of size " + items.length) + " to extended slice of size ") + idx.length)
                    @arrow
                    def _cbwlg8_75(x, k):
                        o[x] = items[k]
                    idx.forEach(_cbwlg8_75)
                return
            o[normIdx(i, o.length, "list assignment")] = v
            return
        if o instanceof Dict:
            o.set(i, v)
            return
        if o instanceof PyInst:
            const f = findAttr(o.cls, "__setitem__")
            if f:
                yield from callv(f, [o, i, v])
                return
        if isHost(o) and o.$setItem:
            let r = o.$setItem(i, v)
            if r and ((typeof(r.then)) == "function"):
                yield r
            return
        raise err("TypeError", ("'" + typeName(o)) + "' object does not support item assignment")
    @generator
    def delItem(o, i):
        if Array.isArray(o) and (not o.__t):
            if i instanceof Slice:
                sliceIdx(o.length, i.lo, i.hi, i.st).sort(lambda a, b: b - a).forEach(lambda x: o.splice(x, 1))
                return
            o.splice(normIdx(i, o.length, "list assignment"), 1)
            return
        if o instanceof Dict:
            if not o.del(i):
                raise err("KeyError", yield from rep(i))
            return
        if o instanceof PyInst:
            const f = findAttr(o.cls, "__delitem__")
            if f:
                yield from callv(f, [o, i])
                return
        raise err("TypeError", ("'" + typeName(o)) + "' object doesn't support item deletion")
    # ---------- operators ----------
    DUN = {"+": ["__add__", "__radd__"], "-": ["__sub__", "__rsub__"], "*": ["__mul__", "__rmul__"], "/": ["__truediv__", "__rtruediv__"], "//": ["__floordiv__", "__rfloordiv__"], "%": ["__mod__", "__rmod__"], "**": ["__pow__", "__rpow__"], "@": ["__matmul__", "__rmatmul__"], "&": ["__and__", "__rand__"], "|": ["__or__", "__ror__"], "^": ["__xor__", "__rxor__"], "<<": ["__lshift__", "__rlshift__"], ">>": ["__rshift__", "__rrshift__"]}
    ORD = {"<": ["__lt__", "__gt__"], ">": ["__gt__", "__lt__"], "<=": ["__le__", "__ge__"], ">=": ["__ge__", "__le__"]}
    def bitop(op, a, b):
        if (Math.abs(a) < 2147483648) and (Math.abs(b) < 2147483648):
            return (a & b) if (op == "&") else ((a | b) if (op == "|") else ((a ^ b) if (op == "^") else ((a * Math.pow(2, b)) if (op == "<<") else Math.floor(a / Math.pow(2, b)))))
        x = BigInt(Math.trunc(a))
        y = BigInt(Math.trunc(b))
        return Number((x & y) if (op == "&") else ((x | y) if (op == "|") else ((x ^ y) if (op == "^") else ((x << y) if (op == "<<") else (x >> y)))))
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
                if (a == 0) and (b < 0):
                    raise err("ZeroDivisionError", "0.0 cannot be raised to a negative power")
                return Math.pow(a, b)
            case "&", "|", "^", "<<", ">>":
                return bitop(op, a, b)
        return undefined
    @generator
    def binop(op, a, b):
        ta = typeof(a)
        tb = typeof(b)
        if ((ta == "number") or (ta == "boolean")) and ((tb == "number") or (tb == "boolean")):
            const r = numop(op, +a, +b)
            if r != undefined:
                return r
        if ta == "string":
            if (op == "+") and (tb == "string"):
                return a + b
            if (op == "*") and (tb == "number"):
                return a.repeat(b) if (b > 0) else ""
            if op == "%":
                return yield from pctFormat(a, b)
        elif ((tb == "string") and (op == "*")) and (ta == "number"):
            return b.repeat(a) if (a > 0) else ""
        if Array.isArray(a):
            if (op == "+") and Array.isArray(b):
                const r = a.concat(b)
                return mkT(r) if (a.__t and b.__t) else r
            if (op == "*") and (tb == "number"):
                let r = []
                cfor let i = 0; i < b; i += 1:
                    r = r.concat(a)
                return mkT(r) if a.__t else r
        elif (Array.isArray(b) and (op == "*")) and (ta == "number"):
            let r = []
            cfor let i = 0; i < a; i += 1:
                r = r.concat(b)
            return mkT(r) if b.__t else r
        if (a instanceof PySet) and (b instanceof PySet):
            if op == "|":
                return new PySet(a.vals().concat(b.vals()))
            if op == "&":
                return new PySet(a.vals().filter(lambda x: b.has(x)))
            if op == "-":
                return new PySet(a.vals().filter(lambda x: not b.has(x)))
            if op == "^":
                return new PySet(a.vals().filter(lambda x: not b.has(x)).concat(b.vals().filter(lambda x: not a.has(x))))
        if ((a instanceof Dict) and (b instanceof Dict)) and (op == "|"):
            const r = new Dict()
            a.items().concat(b.items()).forEach(lambda e: r.set(e[0], e[1]))
            return r
        d = DUN[op]
        if a instanceof PyInst:
            const f = findAttr(a.cls, d[0])
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return r
        if b instanceof PyInst:
            const f = findAttr(b.cls, d[1])
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return r
        if isHost(a) and a.$binop:
            const r = a.$binop(op, b)
            if r != undefined:
                return r
        raise err("TypeError", (("can only concatenate str (not \"" + typeName(b)) + "\") to str") if ((op == "+") and (ta == "string")) else (((((("unsupported operand type(s) for " + op) + ": '") + typeName(a)) + "' and '") + typeName(b)) + "'"))
    NotImpl = {"notimpl": 1}
    @generator
    def eqv(a, b):
        if a == b:
            return True
        ta = typeof(a)
        tb = typeof(b)
        if (ta == "number") or (ta == "boolean"):
            if (tb == "number") or (tb == "boolean"):
                return (+a) == (+b)
        elif ((a is null) or (a == undefined)) or (ta == "string"):
            if not (b instanceof PyInst):
                return (a == None) and (b == None)
        elif Array.isArray(a):
            if ((not Array.isArray(b)) or (a.length != b.length)) or ((not (not a.__t)) != (not (not b.__t))):
                return False
            cfor let i = 0; i < a.length; i += 1:
                if not (yield from eqv(a[i], b[i])):
                    return False
            return True
        elif a instanceof Dict:
            if (not (b instanceof Dict)) or (a.size != b.size):
                return False
            for k, v in a.m.values():
                const o = b.get(k)
                if (o == undefined) or (not (yield from eqv(v, o))):
                    return False
            return True
        elif a instanceof PySet:
            if (not (b instanceof PySet)) or (a.size != b.size):
                return False
            return a.vals().every(lambda x: b.has(x))
        elif a instanceof Range:
            return ((b instanceof Range) and (a.len == b.len)) and ((a.len == 0) or ((a.a == b.a) and (a.s == b.s)))
        if a instanceof PyInst:
            const f = findAttr(a.cls, "__eq__")
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return truthy(r)
        if b instanceof PyInst:
            const f = findAttr(b.cls, "__eq__")
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return truthy(r)
        return False
    @generator
    def order(op, a, b):
        ta = typeof(a)
        tb = typeof(b)
        if ((ta == "number") or (ta == "boolean")) and ((tb == "number") or (tb == "boolean")):
            a = +a
            b = +b
            return (a < b) if (op == "<") else ((a > b) if (op == ">") else ((a <= b) if (op == "<=") else (a >= b)))
        if (ta == "string") and (tb == "string"):
            return (a < b) if (op == "<") else ((a > b) if (op == ">") else ((a <= b) if (op == "<=") else (a >= b)))
        if Array.isArray(a) and Array.isArray(b):
            const n = Math.min(a.length, b.length)
            cfor let i = 0; i < n; i += 1:
                if not (yield from eqv(a[i], b[i])):
                    return yield from order(op, a[i], b[i])
            return (a.length < b.length) if (op == "<") else ((a.length > b.length) if (op == ">") else ((a.length <= b.length) if (op == "<=") else (a.length >= b.length)))
        if (a instanceof PySet) and (b instanceof PySet):
            const sub = a.vals().every(lambda x: b.has(x))
            const sup = b.vals().every(lambda x: a.has(x))
            return sub if (op == "<=") else (sup if (op == ">=") else ((sub and (a.size < b.size)) if (op == "<") else (sup and (a.size > b.size))))
        d = ORD[op]
        if a instanceof PyInst:
            const f = findAttr(a.cls, d[0])
            if f:
                const r = yield from callv(f, [a, b])
                if r != NotImpl:
                    return truthy(r)
        if b instanceof PyInst:
            const f = findAttr(b.cls, d[1])
            if f:
                const r = yield from callv(f, [b, a])
                if r != NotImpl:
                    return truthy(r)
        raise err("TypeError", ((((("'" + op) + "' not supported between instances of '") + typeName(a)) + "' and '") + typeName(b)) + "'")
    @generator
    def contains(c, x):
        if (typeof(c)) == "string":
            if (typeof(x)) != "string":
                raise err("TypeError", "'in <string>' requires string as left operand, not " + typeName(x))
            return c.includes(x)
        if Array.isArray(c):
            cfor let i = 0; i < c.length; i += 1:
                if yield from eqv(c[i], x):
                    return True
            return False
        if (c instanceof Dict) or (c instanceof PySet):
            return c.has(x)
        if c instanceof Range:
            const n = +x
            return ((((typeof(x)) == "number") and Number.isInteger(n)) and (((n >= c.a) and (n < c.b)) if (c.s > 0) else ((n <= c.a) and (n > c.b)))) and (((n - c.a) % c.s) == 0)
        if c instanceof PyInst:
            const f = findAttr(c.cls, "__contains__")
            if f:
                return truthy(yield from callv(f, [c, x]))
        if isHost(c) and c.$has:
            return not (not c.$has(x))
        l = yield from toList(c)
        for y in l:
            if yield from eqv(y, x):
                return True
        return False
    @generator
    def unop(op, v):
        if ((typeof(v)) == "number") or ((typeof(v)) == "boolean"):
            return (-v) if (op == "-") else ((+v) if (op == "+") else ((-v) - 1))
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__neg__" if (op == "-") else ("__pos__" if (op == "+") else "__invert__"))
            if f:
                return yield from callv(f, [v])
        raise err("TypeError", ((("bad operand type for unary " + op) + ": '") + typeName(v)) + "'")
    # ---------- assignment targets ----------
    @generator
    def assign(t, v, sc):
        switch t.k:
            case "name":
                setName(sc, t.v, v)
                return
            case "attr":
                yield from setAttr(yield from ev(t.o, sc), t.name, v)
                return
            case "index":
                js(r"""{ const o = yield* ev(t.o, sc); yield* setItem(o, yield* idx(t.i, sc), v); return; }""")
            case "tuple":
                js(r"""{
      const vals = yield* toList(v), si = t.els.findIndex((e) => e.k === 'star'), n = t.els.length;
      if (si < 0) { if (vals.length !== n) throw err('ValueError', vals.length < n ? 'not enough values to unpack (expected ' + n + ', got ' + vals.length + ')' : 'too many values to unpack (expected ' + n + ')'); for (let i = 0; i < n; i++) yield* assign(t.els[i], vals[i], sc); return; }
      if (vals.length < n - 1) throw err('ValueError', 'not enough values to unpack (expected at least ' + (n - 1) + ', got ' + vals.length + ')');
      const after = n - si - 1; for (let i = 0; i < si; i++) yield* assign(t.els[i], vals[i], sc);
      yield* assign(t.els[si].v, vals.slice(si, vals.length - after), sc); for (let i = 0; i < after; i++) yield* assign(t.els[si + 1 + i], vals[vals.length - after + i], sc); return;
    }""")
        raise err("SyntaxError", "cannot assign here")
    @generator
    def idx(i, sc):
        if i.k == "slice":
            return new Slice((yield from ev(i.lo, sc)) if i.lo else undefined, (yield from ev(i.hi, sc)) if i.hi else undefined, (yield from ev(i.st, sc)) if i.st else undefined)
        if (i.k == "tuple") and i.els.some(lambda e: e.k == "slice"):
            const o = []
            for e in i.els:
                o.push(yield from idx(e, sc))
            return mkT(o)
        return yield from ev(i, sc)
    # ---------- expressions ----------
    @generator
    def fstring(parts, sc):
        out = ""
        for p in parts:
            if p.s != None:
                out += p.s
            else:
                const v = yield from ev(p.e, sc)
                const spec = (yield from fstring(p.spec, sc)) if p.spec else ""
                out += yield from fmtValue(v, p.conv, spec)
        return out
    @generator
    def evArgs(n, sc):
        args = []
        for a in n.args:
            if a.k == "star":
                const l = yield from toList(yield from ev(a.v, sc))
                for x in l:
                    args.push(x)
            else:
                args.push(yield from ev(a, sc))
        kw = None
        if n.kw.length:
            kw = Object.create(None)
            for k in n.kw:
                if k.dstar:
                    const d = yield from ev(k.v, sc)
                    if not (d instanceof Dict):
                        raise err("TypeError", "argument after ** must be a mapping")
                    @arrow
                    def _cbwlg8_76(e):
                        kw[e[0]] = e[1]
                    d.items().forEach(_cbwlg8_76)
                else:
                    kw[k.name] = yield from ev(k.v, sc)
        return {"args": args, "kw": kw}
    @generator
    def comp(n, sc):
        cs = new Scope(sc, "comp")
        out = new Dict() if (n.kind == "dict") else (new PySet() if (n.kind == "set") else [])
        @generator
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
            it = yield from ev(f.it, sc if (i == 0) else cs)
            arr = None if (it instanceof Range) else (yield from toList(it))
            len = arr.length if arr else it.len
            cfor let j = 0; j < (arr.length if arr else len); j += 1:
                yield from assign(f.target, arr[j] if arr else (it.a + (j * it.s)), cs)
                let ok = True
                for c in f.conds:
                    if not truthy(yield from ev(c, cs)):
                        ok = False
                        break
                if ok:
                    yield from loop(i + 1)
        yield from loop(0)
        return out
    @generator
    def ev(n, sc):
        switch n.k:
            case "num", "str", "const":
                return n.v
            case "name":
                js(r"""{ for (let s = sc; s; s = s.parent) { const x = s.v[n.v]; if (x !== undefined) return x; } return lookup(sc, n.v); }""")
            case "paren":
                return yield from ev(n.v, sc)
            case "fstr":
                return yield from fstring(n.parts, sc)
            case "bin":
                js(r"""{
      const a = yield* ev(n.l, sc), b = yield* ev(n.r, sc);
      if (typeof a === 'number' && typeof b === 'number') { const r = numop(n.op, a, b); if (r !== undefined) { return r; } }
      sc.fr.line = n.line; return yield* binop(n.op, a, b);
    }""")
            case "un":
                return yield from unop(n.op, yield from ev(n.v, sc))
            case "not":
                return not truthy(yield from ev(n.v, sc))
            case "and":
                js(r"""{ const a = yield* ev(n.l, sc); return truthy(a) ? yield* ev(n.r, sc) : a; }""")
            case "or":
                js(r"""{ const a = yield* ev(n.l, sc); return truthy(a) ? a : yield* ev(n.r, sc); }""")
            case "ifx":
                return (yield from ev(n.a, sc)) if truthy(yield from ev(n.c, sc)) else (yield from ev(n.b, sc))
            case "cmp":
                js(r"""{
      let a = yield* ev(n.first, sc);
      for (let i = 0; i < n.ops.length; i++) {
        const op = n.ops[i], b = yield* ev(n.rest[i], sc); let r;
        if (typeof a === 'number' && typeof b === 'number' && op.length <= 2 && op !== 'in' && op !== 'is') r = op === '<' ? a < b : op === '>' ? a > b : op === '==' ? a === b : op === '!=' ? a !== b : op === '<=' ? a <= b : a >= b;
        else { sc.fr.line = n.line; r = op === '==' ? yield* eqv(a, b) : op === '!=' ? !(yield* eqv(a, b)) : op === 'in' ? yield* contains(b, a) : op === 'not in' ? !(yield* contains(b, a)) : op === 'is' ? a === b || (a == null && b == null) : op === 'is not' ? !(a === b || (a == null && b == null)) : yield* order(op, a, b); }
        if (!r) return false; a = b;
      }
      return true;
    }""")
            case "attr":
                js(r"""{ const o = yield* ev(n.o, sc); sc.fr.line = n.line; return yield* getAttr(o, n.name); }""")
            case "index":
                js(r"""{ const o = yield* ev(n.o, sc), i = yield* idx(n.i, sc); sc.fr.line = n.line; return yield* getItem(o, i); }""")
            case "call":
                js(r"""{
      const fn = n.f;
      if (fn.k === 'name' && fn.v === 'super' && n.args.length === 0) { let s = sc; while (s && !(s.fn && s.fn.cls)) s = s.parent; if (!s) throw err('RuntimeError', 'super(): no class here'); const self = s.v[s.fn.params[0].name]; return new SuperP(self, s.fn.cls); }
      const f = yield* ev(fn, sc), { args, kw } = yield* evArgs(n, sc); sc.fr.line = n.line;
      return yield* callv(f, args, kw);
    }""")
            case "list":
                js(r"""{ const o = []; for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) o.push(x); } else o.push(yield* ev(e, sc)); } return o; }""")
            case "tuple":
                js(r"""{ const o = []; for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) o.push(x); } else o.push(yield* ev(e, sc)); } return mkT(o); }""")
            case "set":
                js(r"""{ const s = new PySet(); for (const e of n.els) { if (e.k === 'star') { for (const x of yield* toList(yield* ev(e.v, sc))) s.add(x); } else s.add(yield* ev(e, sc)); } return s; }""")
            case "dict":
                js(r"""{ const d = new Dict(); for (const it of n.items) { if (it.dstar) { const o = yield* ev(it.v, sc); if (!(o instanceof Dict)) throw err('TypeError', "'" + typeName(o) + "' object is not a mapping"); o.items().forEach((e) => d.set(e[0], e[1])); } else { const k = yield* ev(it.k, sc); d.set(k, yield* ev(it.v, sc)); } } return d; }""")
            case "comp":
                return yield from comp(n, sc)
            case "lambda":
                js(r"""{ const f = new PyFunc('<lambda>', n.params, n, sc, sc.file, true); f.body = n.body; f.defs = []; for (let i = 0; i < n.params.length; i++) if (n.params[i].def) f.defs[i] = yield* ev(n.params[i].def, sc); return f; }""")
            case "walrus":
                js(r"""{ const v = yield* ev(n.v, sc); let s = sc; while (s.kind === 'comp') s = s.parent; setName(s, n.name, v); return v; }""")
            case "await":
                js(r"""{ let v = yield* ev(n.v, sc); if (v && typeof v.then === 'function') v = yield v; return v; }""")
            case "slice":
                return new Slice((yield from ev(n.lo, sc)) if n.lo else undefined, (yield from ev(n.hi, sc)) if n.hi else undefined, (yield from ev(n.st, sc)) if n.st else undefined)
            case "star":
                raise err("SyntaxError", "can't use a starred expression here")
        raise err("RuntimeError", "cannot run this kind of expression: " + n.k)
    # ---------- statements ----------
    NONE_FN = new BFn("__init__", lambda: None)
    @generator
    def execBlock(body, sc):
        cfor let i = 0; i < body.length; i += 1:
            const r = yield from exec(body[i], sc)
            if r:
                return r
        return undefined
    def dbgCheck(n, sc):
        key = (sc.file + ":") + n.line
        depth = cur.stack.length if cur else 0
        stop = False
        if dbg.mode == "into":
            stop = True
        elif (dbg.mode == "over") and (depth <= dbg.depth):
            stop = True
        elif (dbg.mode == "out") and (depth < dbg.depth):
            stop = True
        if (not stop) and dbg.bps.has(key):
            stop = True
        if not stop:
            return None
        dbg.mode = "run"
        @arrow
        def _cbwlg8_77(res):
            @arrow
            def _cbwlg8_78(mode):
                dbg.paused = None
                dbg.mode = mode or "run"
                dbg.depth = depth
                res()
            dbg.paused = {"file": sc.file, "line": n.line, "scope": sc, "depth": depth, "stack": cur.stack.map(lambda f: {"fn": f.fn, "file": f.file, "line": f.line}) if cur else [], "resume": _cbwlg8_78}
            if IP and IP.opts.onPause:
                IP.opts.onPause(dbg.paused)
        return new Promise(_cbwlg8_77)
    @generator
    def exec(n, sc):
        sc.fr.line = n.line
        js(r"""if (++steps > 4000) { steps = 0; yield TICK; }""")
        if dbg.on:
            const p = dbgCheck(n, sc)
            if p:
                yield p
        switch n.k:
            case "expr":
                yield from ev(n.v, sc)
                return undefined
            case "assign":
                js(r"""{ const v = yield* ev(n.v, sc); for (const t of n.targets) yield* assign(t, v, sc); return undefined; }""")
            case "aug":
                js(r"""{
      const t = n.target; let o, i, cur0;
      if (t.k === 'name') cur0 = yield* ev(t, sc); else if (t.k === 'attr') { o = yield* ev(t.o, sc); cur0 = yield* getAttr(o, t.name); } else { o = yield* ev(t.o, sc); i = yield* idx(t.i, sc); cur0 = yield* getItem(o, i); }
      const r = yield* ev(n.v, sc); let nv;
      if (typeof cur0 === 'number' && typeof r === 'number') { nv = numop(n.op, cur0, r); if (nv === undefined) nv = yield* binop(n.op, cur0, r); }
      else if (Array.isArray(cur0) && !cur0.__t && n.op === '+') { for (const x of yield* toList(r)) cur0.push(x); nv = cur0; }
      else { if (cur0 instanceof PyInst) { const f = findAttr(cur0.cls, '__i' + DUN[n.op][0].slice(2)); if (f) { nv = yield* callv(f, [cur0, r]); } } if (nv === undefined) nv = yield* binop(n.op, cur0, r); }
      if (t.k === 'name') setName(sc, t.v, nv); else if (t.k === 'attr') yield* setAttr(o, t.name, nv); else yield* setItem(o, i, nv); return undefined;
    }""")
            case "if":
                js(r"""{ for (let i = 0; i < n.tests.length; i++) if (truthy(yield* ev(n.tests[i], sc))) return yield* execBlock(n.blocks[i], sc); if (n.els) return yield* execBlock(n.els, sc); return undefined; }""")
            case "while":
                js(r"""{
      while (truthy(yield* ev(n.c, sc))) { const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } if (++steps > 4000) { steps = 0; yield TICK; } }
      if (n.els) return yield* execBlock(n.els, sc); return undefined;
    }""")
            case "for":
                js(r"""{
      const it = yield* ev(n.it, sc);
      if (it instanceof Range) {
        const len = it.len; for (let j = 0; j < len; j++) { yield* assign(n.target, it.a + j * it.s, sc); const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } }
      } else {
        const arr = yield* toList(it); for (let j = 0; j < arr.length; j++) { yield* assign(n.target, arr[j], sc); const r = yield* execBlock(n.body, sc); if (r) { if (r === BRK) return undefined; if (r !== CNT) return r; } }
      }
      if (n.els) return yield* execBlock(n.els, sc); return undefined;
    }""")
            case "break":
                return BRK
            case "continue":
                return CNT
            case "pass":
                return undefined
            case "return":
                return {"c": 3, "v": (yield from ev(n.v, sc)) if n.v else None}
            case "def":
                js(r"""{
      const f = new PyFunc(n.name, n.params, n.body, sc.kind === 'class' ? sc.parent : sc, sc.file, false); f.defs = [];
      for (let i = 0; i < n.params.length; i++) if (n.params[i].def) f.defs[i] = yield* ev(n.params[i].def, sc);
      const b0 = n.body[0]; if (b0 && b0.k === 'expr' && b0.v.k === 'str') f.doc = b0.v.v;
      let v = f; if (n.decos) for (let i = n.decos.length - 1; i >= 0; i--) v = yield* callv(yield* ev(n.decos[i], sc), [v]);
      setName(sc, n.name, v); return undefined;
    }""")
            case "class":
                js(r"""{
      const bases = []; for (const b of n.bases) { const c = yield* ev(b, sc); if (!(c instanceof PyClass)) throw err('TypeError', 'a class can only inherit from another class'); bases.push(c); }
      const cs = new Scope(sc, 'class'); const r = yield* execBlock(n.body, cs); if (r && r.c === 3) return r;
      const cls = new PyClass(n.name, bases.length ? bases : [OBJECT], cs.v);
      Object.keys(cs.v).forEach((k) => { let a = cs.v[k]; if (a instanceof SMethod || a instanceof CMethod) a = a.fn; if (a instanceof Prop) { if (a.fget instanceof PyFunc) a.fget.cls = cls; if (a.fset instanceof PyFunc) a.fset.cls = cls; } if (a instanceof PyFunc) a.cls = cls; });
      let v = cls; if (n.decos) for (let i = n.decos.length - 1; i >= 0; i--) v = yield* callv(yield* ev(n.decos[i], sc), [v]);
      setName(sc, n.name, v); return undefined;
    }""")
            case "try":
                js(r"""{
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
    }""")
            case "raise":
                js(r"""{
      if (!n.e) { if (!sc.exc) throw err('RuntimeError', 'No active exception to re-raise'); throw sc.exc; }
      let v = yield* ev(n.e, sc); if (v instanceof PyClass) v = yield* instantiate(v, []);
      if (!(v instanceof PyInst) || !isSub(v.cls, BASEEXC)) throw err('TypeError', 'exceptions must derive from BaseException');
      throw new Raise(v);
    }""")
            case "assert":
                js(r"""{ if (!truthy(yield* ev(n.c, sc))) { const m = n.m ? yield* ev(n.m, sc) : undefined; throw new Raise(makeExc('AssertionError', m)); } return undefined; }""")
            case "global":
                js(r"""{ sc.glob = sc.glob || new Set(); n.names.forEach((x) => sc.glob.add(x)); return undefined; }""")
            case "nonlocal":
                js(r"""{ sc.nl = sc.nl || new Set(); n.names.forEach((x) => sc.nl.add(x)); return undefined; }""")
            case "del":
                js(r"""{
      for (const t of n.targets) { if (t.k === 'name') { if (sc.v[t.v] === undefined) throw err('NameError', "name '" + t.v + "' is not defined"); delete sc.v[t.v]; } else if (t.k === 'index') yield* delItem(yield* ev(t.o, sc), yield* idx(t.i, sc)); else if (t.k === 'attr') { const o = yield* ev(t.o, sc); if (o instanceof PyInst) delete o.d[t.name]; } }
      return undefined;
    }""")
            case "import":
                js(r"""{ for (const it of n.items) { const first = it.name.split('.')[0]; const m = yield* IP.importMod(it.as ? it.name : first); setName(sc, it.as || first, m); } return undefined; }""")
            case "from":
                js(r"""{
      const m = yield* IP.importMod(n.mod);
      for (const it of n.names) { if (it.name === '*') { Object.keys(m.attrs).forEach((k) => { if (!k.startsWith('_')) setName(sc, k, m.attrs[k]); }); continue; } const v = m.attrs[it.name]; if (v === undefined) throw err('ImportError', "cannot import name '" + it.name + "' from '" + n.mod + "'"); setName(sc, it.as || it.name, v); }
      return undefined;
    }""")
            case "with":
                js(r"""{
      const entered = [];
      try {
        for (const it of n.items) { const c = yield* ev(it.e, sc); let v = c; if (c instanceof PyInst) { const en = findAttr(c.cls, '__enter__'); if (en) v = yield* callv(en, [c]); } entered.push(c); if (it.as) yield* assign(it.as, v, sc); }
        return yield* execBlock(n.body, sc);
      } finally { for (let i = entered.length - 1; i >= 0; i--) { const c = entered[i]; if (c instanceof PyInst) { const ex = findAttr(c.cls, '__exit__'); if (ex) yield* callv(ex, [c, null, null, null]); } } }
    }""")
        raise err("RuntimeError", "cannot run this kind of statement: " + n.k)
    def toRaise(e):
        if e instanceof Raise:
            return e
        if e instanceof RangeError:
            return err("RecursionError", "maximum recursion depth exceeded")
        if e and e.rpSyntax:
            return err("SyntaxError", e.message)
        if e and e.rpAbort:
            return None
        if e instanceof Error:
            return err("RuntimeError", "internal error: " + e.message)
        return None
    # ---- ripple 4-lib.js ----
    # Ripple, part 4: the built-in functions, the little standard library (math, random, time, json, re, string, datetime, collections), and the Interp object the app talks to.
    BI = Object.create(None)
    fn = lambda name, f, gen: new BFn(name, f, gen)
    @arrow
    def _cbwlg8_79(name, f, gen):
        BI[name] = fn(name, f, gen)
    def_ = _cbwlg8_79
    @arrow
    def _cbwlg8_80(name, call, chk, methods, gen, statics):
        t = new BType(name, call, chk, gen)
        t.methods = methods
        t.statics = statics
        BI[name] = t
        return t
    mkType = _cbwlg8_80
    def host(spec):
        @arrow
        def _cbwlg8_81(n):
            raise err("AttributeError", ("can't set '" + n) + "'")
        @arrow
        def _cbwlg8_82(n):
            raise err("AttributeError", ("can't set '" + n) + "'")
        h = {"__host": True, "spec": spec, "$get": spec.get or (lambda: undefined), "$set": spec.set or (_cbwlg8_82), "$type": lambda: spec.type or "object", "$repr": spec.repr or None}
        @arrow
        def _cbwlg8_83(k):
            if spec[k]:
                h["$" + k] = spec[k]
        ["item", "setItem", "call", "iter", "has", "len", "binop"].forEach(_cbwlg8_83)
        return h
    hashId = new WeakMap()
    idN = 1000
    @arrow
    def _cbwlg8_84(v, base):
        if (typeof(v)) == "number":
            if not isFinite(v):
                raise err("ValueError" if isNaN(v) else "OverflowError", "cannot convert float NaN to integer" if isNaN(v) else "cannot convert float infinity to integer")
            return Math.trunc(v)
        if (typeof(v)) == "boolean":
            return +v
        if (typeof(v)) == "string":
            const s = v.trim().replace(regex("_", "g"), "")
            const b = base or 10
            const ok = regex("^[+-]?\\d+$", "").test(s) if (b == 10) else (regex("^[+-]?(0[xX])?[0-9a-fA-F]+$", "").test(s) if (b == 16) else (regex("^[+-]?(0[bB])?[01]+$", "").test(s) if (b == 2) else (regex("^[+-]?(0[oO])?[0-7]+$", "").test(s) if (b == 8) else regex("^[+-]?[0-9a-zA-Z]+$", "").test(s))))
            const n = parseInt(s.replace(regex("^([+-]?)0[xXbBoO]", ""), "$1"), b) if ok else NaN
            if isNaN(n):
                raise err("ValueError", (("invalid literal for int() with base " + b) + ": ") + strRepr(v))
            return n
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__int__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", ("int() argument must be a string, a bytes-like object or a real number, not '" + typeName(v)) + "'")
    toInt = _cbwlg8_84
    @arrow
    def _cbwlg8_85(v):
        if (typeof(v)) == "number":
            return v
        if (typeof(v)) == "boolean":
            return +v
        if (typeof(v)) == "string":
            const s = v.trim().replace(regex("_", "g"), "").toLowerCase()
            if regex("^[+-]?(inf|infinity)$", "").test(s):
                return (-Infinity) if (s[0] == "-") else Infinity
            if s == "nan":
                return NaN
            if not regex("^[+-]?(\\d+\\.?\\d*|\\.\\d+)(e[+-]?\\d+)?$", "").test(s):
                raise err("ValueError", "could not convert string to float: " + strRepr(v))
            return parseFloat(s)
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__float__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", ("float() argument must be a string or a number, not '" + typeName(v)) + "'")
    toFloat = _cbwlg8_85
    T_INT = mkType("int", lambda a, k: toInt(a[0], a[1] if (a[1] != undefined) else kwGet(k, "base")) if a.length else 0, lambda v: ((typeof(v)) == "number") and Number.isInteger(v), NUMM)
    T_FLOAT = mkType("float", lambda a: toFloat(a[0]) if a.length else 0, lambda v: ((typeof(v)) == "number") and (not Number.isInteger(v)), NUMM)
    T_BOOL = mkType("bool", lambda a: truthy(a[0]) if a.length else False, lambda v: (typeof(v)) == "boolean", None)
    @generator
    def _cbwlg8_86(a):
        return (yield from str(a[0])) if a.length else ""
    T_STR = mkType("str", _cbwlg8_86, lambda v: (typeof(v)) == "string", STR, True)
    @generator
    def _cbwlg8_87(a):
        return (yield from toList(a[0])).slice() if a.length else []
    T_LIST = mkType("list", _cbwlg8_87, lambda v: Array.isArray(v) and (not v.__t), LIST, True)
    @generator
    def _cbwlg8_88(a):
        return mkT((yield from toList(a[0])).slice() if a.length else [])
    T_TUPLE = mkType("tuple", _cbwlg8_88, lambda v: isTuple(v), TUPLE, True)
    @generator
    def _cbwlg8_89(a, k):
        d = new Dict()
        if a.length:
            if a[0] instanceof Dict:
                a[0].items().forEach(lambda e: d.set(e[0], e[1]))
            else:
                for e in yield from toList(a[0]):
                    const p = yield from toList(e)
                    if p.length != 2:
                        raise err("ValueError", "dictionary update sequence element has the wrong length")
                    d.set(p[0], p[1])
        if k:
            Object.keys(k).forEach(lambda x: d.set(x, k[x]))
        return d
    @arrow
    def _cbwlg8_90(a):
        d = new Dict()
        run0(toList(a[0])).forEach(lambda x: d.set(x, a[1] if (a.length > 1) else None))
        return d
    T_DICT = mkType("dict", _cbwlg8_89, lambda v: v instanceof Dict, DICT, True, {"fromkeys": fn("fromkeys", _cbwlg8_90)})
    @generator
    def _cbwlg8_91(a):
        return new PySet((yield from toList(a[0])) if a.length else [])
    T_SET = mkType("set", _cbwlg8_91, lambda v: v instanceof PySet, SETM, True)
    @generator
    def _cbwlg8_92(a):
        return new PySet((yield from toList(a[0])) if a.length else [])
    mkType("frozenset", _cbwlg8_92, lambda v: v instanceof PySet, SETM, True)
    @arrow
    def _cbwlg8_93(a):
        need(a, 1, 3, "range")
        n = a.map(lambda x: intArg(x, "range() argument"))
        r = new Range(0, n[0], 1) if (n.length == 1) else new Range(n[0], n[1], 1 if (n[2] == undefined) else n[2])
        if r.s == 0:
            raise err("ValueError", "range() arg 3 must not be zero")
        return r
    mkType("range", _cbwlg8_93, lambda v: v instanceof Range, {})
    mkType("object", lambda: new PyInst(OBJECT), lambda: True, {})
    OBJECT.attrs.__init__ = NONE_FN
    @arrow
    def _cbwlg8_94(k):
        BI[k] = EXC[k]
    Object.keys(EXC).forEach(_cbwlg8_94)
    BI.NotImplemented = NotImpl
    BI.Ellipsis = None
    BI.staticmethod = fn("staticmethod", lambda a: new SMethod(a[0]))
    BI.classmethod = fn("classmethod", lambda a: new CMethod(a[0]))
    BI.property = fn("property", lambda a: new Prop(a[0], a[1] or None))
    @arrow
    def _cbwlg8_95():
        raise err("RuntimeError", "super() only works inside a method")
    BI.super = fn("super", _cbwlg8_95)
    @generator
    def _cbwlg8_96(a, k):
        sep = kwGet(k, "sep", " ")
        end = kwGet(k, "end", "\n")
        p = []
        for x in a:
            p.push(yield from str(x))
        if IP and IP.opts.out:
            IP.opts.out(p.join(" " if (sep is null) else sep) + ("\n" if (end is null) else end), "out")
        return None
    def_("print", _cbwlg8_96, True)
    @arrow
    def _cbwlg8_97(a):
        need(a, 1, 1, "len")
        v = a[0]
        if ((typeof(v)) == "string") or Array.isArray(v):
            return v.length
        if (v instanceof Dict) or (v instanceof PySet):
            return v.size
        if v instanceof Range:
            return v.len
        if isHost(v) and v.$len:
            return v.$len()
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__len__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", ("object of type '" + typeName(v)) + "' has no len()")
    def_("len", _cbwlg8_97)
    @arrow
    def _cbwlg8_98(a):
        v = a[0]
        if ((typeof(v)) == "number") or ((typeof(v)) == "boolean"):
            return Math.abs(v)
        if v instanceof PyInst:
            const f = findAttr(v.cls, "__abs__")
            if f:
                return run0(callv(f, [v]))
        raise err("TypeError", ("bad operand type for abs(): '" + typeName(v)) + "'")
    def_("abs", _cbwlg8_98)
    @arrow
    def _cbwlg8_99(a, k):
        nd = a[1] if (a.length > 1) else kwGet(k, "ndigits", undefined)
        if ((typeof(a[0])) != "number") and ((typeof(a[0])) != "boolean"):
            raise err("TypeError", ("type " + typeName(a[0])) + " doesn't define __round__ method")
        return pyRound(+a[0], undefined if (nd is null) else nd)
    def_("round", _cbwlg8_99)
    @generator
    def _cbwlg8_100(a, k):
        return yield from minmax("min", a, k, "<")
    def_("min", _cbwlg8_100, True)
    @generator
    def _cbwlg8_101(a, k):
        return yield from minmax("max", a, k, ">")
    def_("max", _cbwlg8_101, True)
    @generator
    def minmax(nm, a, k, op):
        items = (yield from toList(a[0])) if (a.length == 1) else a
        key = kwGet(k, "key", None)
        if not items.length:
            if k and (k.default != undefined):
                return k.default
            raise err("ValueError", nm + "() arg is an empty sequence")
        best = items[0]
        bk = (yield from callv(key, [best])) if key else best
        cfor let i = 1; i < items.length; i += 1:
            const kx = (yield from callv(key, [items[i]])) if key else items[i]
            if yield from order(op, kx, bk):
                best = items[i]
                bk = kx
        return best
    @generator
    def _cbwlg8_102(a, k):
        items = yield from toList(a[0])
        t = a[1] if (a.length > 1) else kwGet(k, "start", 0)
        if ((typeof(t)) == "number") and items.every(lambda x: (typeof(x)) == "number"):
            let c = 0
            for x in items:
                const s = t + x
                c += ((t - s) + x) if (Math.abs(t) >= Math.abs(x)) else ((x - s) + t)
                t = s
            return (t + c) if isFinite(t) else t
        for x in items:
            t = yield from binop("+", t, x)
        return t
    def_("sum", _cbwlg8_102, True)
    @generator
    def _cbwlg8_103(a, k):
        return yield from sortBy((yield from toList(a[0])).slice(), kwGet(k, "key", None), truthy(kwGet(k, "reverse", False)))
    def_("sorted", _cbwlg8_103, True)
    @generator
    def _cbwlg8_104(a):
        return (yield from toList(a[0])).slice().reverse()
    def_("reversed", _cbwlg8_104, True)
    @generator
    def _cbwlg8_105(a, k):
        st = a[1] if (a.length > 1) else kwGet(k, "start", 0)
        return (yield from toList(a[0])).map(lambda x, i: mkT([i + st, x]))
    def_("enumerate", _cbwlg8_105, True)
    @generator
    def _cbwlg8_106(a):
        ls = []
        for x in a:
            ls.push(yield from toList(x))
        n = Math.min(*ls.map(lambda l: l.length)) if ls.length else 0
        o = []
        cfor let i = 0; i < n; i += 1:
            o.push(mkT(ls.map(lambda l: l[i])))
        return o
    def_("zip", _cbwlg8_106, True)
    @generator
    def _cbwlg8_107(a):
        ls = []
        for x in a.slice(1):
            ls.push(yield from toList(x))
        n = Math.min(*ls.map(lambda l: l.length))
        o = []
        cfor let i = 0; i < n; i += 1:
            o.push(yield from callv(a[0], ls.map(lambda l: l[i])))
        return o
    def_("map", _cbwlg8_107, True)
    @generator
    def _cbwlg8_108(a):
        o = []
        for x in yield from toList(a[1]):
            if truthy(x if (a[0] is null) else (yield from callv(a[0], [x]))):
                o.push(x)
        return o
    def_("filter", _cbwlg8_108, True)
    @generator
    def _cbwlg8_109(a):
        for x in yield from toList(a[0]):
            if truthy(x):
                return True
        return False
    def_("any", _cbwlg8_109, True)
    @generator
    def _cbwlg8_110(a):
        for x in yield from toList(a[0]):
            if not truthy(x):
                return False
        return True
    def_("all", _cbwlg8_110, True)
    @generator
    def _cbwlg8_111(a):
        return yield from rep(a[0])
    def_("repr", _cbwlg8_111, True)
    @generator
    def _cbwlg8_112(a):
        return yield from fmtValue(a[0], None, a[1] or "")
    def_("format", _cbwlg8_112, True)
    def_("chr", lambda a: String.fromCodePoint(intArg(a[0])))
    @arrow
    def _cbwlg8_113(a):
        if ((typeof(a[0])) != "string") or ([*a[0]].length != 1):
            raise err("TypeError", "ord() expected a character")
        return a[0].codePointAt(0)
    def_("ord", _cbwlg8_113)
    def_("hex", lambda a: ("-0x" + (-a[0]).toString(16)) if (a[0] < 0) else ("0x" + a[0].toString(16)))
    def_("bin", lambda a: ("-0b" + (-a[0]).toString(2)) if (a[0] < 0) else ("0b" + a[0].toString(2)))
    def_("oct", lambda a: ("-0o" + (-a[0]).toString(8)) if (a[0] < 0) else ("0o" + a[0].toString(8)))
    def_("divmod", lambda a: mkT([fdiv(a[0], a[1]), pmod(a[0], a[1])]))
    @arrow
    def _cbwlg8_114(a):
        if a.length > 2:
            js(r"""let r = 1n, b = BigInt(a[0]) % BigInt(a[2]), e = BigInt(a[1]);""")
            declare r, b, e
            const m = BigInt(a[2])
            js(r"""while (e > 0n) { if (e & 1n) r = (r * b) % m; b = (b * b) % m; e >>= 1n; }""")
            return Number(r)
        return numop("**", a[0], a[1])
    def_("pow", _cbwlg8_114)
    @arrow
    def _cbwlg8_115(a):
        v = a[0]
        t = a[1]
        one = lambda c: c.chk(v) if (c instanceof BType) else ((isSub(v.cls, c) if (v instanceof PyInst) else (c == OBJECT)) if (c instanceof PyClass) else False)
        return t.some(one) if Array.isArray(t) else one(t)
    def_("isinstance", _cbwlg8_115)
    @arrow
    def _cbwlg8_116(a):
        one = lambda c: ((a[0] instanceof PyClass) and (c instanceof PyClass)) and isSub(a[0], c)
        return a[1].some(one) if Array.isArray(a[1]) else one(a[1])
    def_("issubclass", _cbwlg8_116)
    typeObjs = {}
    @arrow
    def _cbwlg8_117(a):
        v = a[0]
        if v instanceof PyInst:
            return v.cls
        n = typeName(v)
        js(r"""return BI[n] || typeObjs[n] || (typeObjs[n] = new BType(n, () => null, () => false, null));""")
    def_("type", _cbwlg8_117)
    def_("callable", lambda a: (((((a[0] instanceof PyFunc) or (a[0] instanceof BFn)) or (a[0] instanceof Bound)) or (a[0] instanceof PyClass)) or ((a[0] instanceof PyInst) and (not (not findAttr(a[0].cls, "__call__"))))) or (isHost(a[0]) and (not (not a[0].$call))))
    @generator
    def _cbwlg8_118(a):
        try:
            yield from getAttr(a[0], a[1])
            return True
        except Exception as e:
            if (e instanceof Raise) and isSub(e.exc.cls, EXC.AttributeError):
                return False
            raise e
    def_("hasattr", _cbwlg8_118, True)
    @generator
    def _cbwlg8_119(a):
        try:
            return yield from getAttr(a[0], a[1])
        except Exception as e:
            if ((a.length > 2) and (e instanceof Raise)) and isSub(e.exc.cls, EXC.AttributeError):
                return a[2]
            raise e
    def_("getattr", _cbwlg8_119, True)
    @generator
    def _cbwlg8_120(a):
        yield from setAttr(a[0], a[1], a[2])
        return None
    def_("setattr", _cbwlg8_120, True)
    @arrow
    def _cbwlg8_121(a):
        if a[0] instanceof PyInst:
            del a[0].d[a[1]]
        return None
    def_("delattr", _cbwlg8_121)
    @arrow
    def _cbwlg8_122(a):
        v = a[0]
        if (v is null) or ((typeof(v)) != "object"):
            return v if ((typeof(v)) == "number") else 1
        if not hashId.has(v):
            js(r"""hashId.set(v, ++idN);""")
        return hashId.get(v)
    def_("id", _cbwlg8_122)
    @generator
    def _cbwlg8_123(a):
        return new PyIter((yield from toList(a[0])).slice())
    def_("iter", _cbwlg8_123, True)
    @generator
    def _cbwlg8_124(a):
        it = a[0]
        if it instanceof PyIter:
            if it.i < it.arr.length:
                js(r"""return it.arr[it.i++];""")
            if a.length > 1:
                return a[1]
            raise new Raise(makeExc("StopIteration"))
        if it instanceof PyInst:
            const f = findAttr(it.cls, "__next__")
            if f:
                return yield from callv(f, [it])
        raise err("TypeError", ("'" + typeName(it)) + "' object is not an iterator")
    def_("next", _cbwlg8_124, True)
    def_("input", lambda a: IP.opts.ask(strSync(a[0]) if a.length else "") if (IP and IP.opts.ask) else "")
    @arrow
    def _cbwlg8_125(a):
        v = a[0]
        n = []
        if v instanceof PyInst:
            n = Object.keys(v.d).concat(*mroOf(v.cls).map(lambda c: Object.keys(c.attrs)))
        elif v instanceof PyClass:
            n = [].concat(*mroOf(v).map(lambda c: Object.keys(c.attrs)))
        elif v instanceof Module:
            n = Object.keys(v.attrs)
        elif isHost(v) and v.spec.keys:
            n = v.spec.keys()
        elif (typeof(v)) == "string":
            n = Object.keys(STR)
        elif Array.isArray(v):
            n = Object.keys(TUPLE if v.__t else LIST)
        elif v instanceof Dict:
            n = Object.keys(DICT)
        elif v instanceof PySet:
            n = Object.keys(SETM)
        return Array.from(new Set(n)).filter(lambda x: not x.startsWith("__")).sort()
    def_("dir", _cbwlg8_125)
    @arrow
    def _cbwlg8_126(a):
        d = new Dict()
        if a[0] instanceof PyInst:
            Object.keys(a[0].d).forEach(lambda k: d.set(k, a[0].d[k]))
        return d
    def_("vars", _cbwlg8_126)
    @generator
    def _cbwlg8_127(a):
        if (typeof(a[0])) != "string":
            raise err("TypeError", "eval() arg 1 must be a string")
        let ast
        try:
            ast = parseProgram(a[0].trim(), True)
        except Exception as e:
            if e and e.rpSyntax:
                raise err("SyntaxError", e.message)
            raise e
        return yield from ev(ast, IP.G)
    def_("eval", _cbwlg8_127, True)
    @arrow
    def _cbwlg8_128():
        raise Object.assign(new Error("exit"), {"rpAbort": True, "rpExit": True})
    def_("exit", _cbwlg8_128)
    BI.quit = BI.exit
    # ---------- a seeded random numbers source ----------
    js(r"""let seedState = (Math.random() * 4294967296) >>> 0;""")
    declare seedState
    @arrow
    def _cbwlg8_129():
        js(r"""seedState = (seedState + 0x6D2B79F5) >>> 0;""")
        t = seedState
        js(r"""t = Math.imul(t ^ (t >>> 15), t | 1);""")
        js(r"""t ^= t + Math.imul(t ^ (t >>> 7), t | 61);""")
        js(r"""return ((t ^ (t >>> 14)) >>> 0) / 4294967296;""")
    rnd = _cbwlg8_129
    # ---------- python <-> plain JavaScript values (json, fetch, storage) ----------
    def toJs(v):
        if (v is null) or (v == undefined):
            return None
        if (typeof(v)) != "object":
            return v
        if Array.isArray(v):
            return v.map(toJs)
        if v instanceof PySet:
            return v.vals().map(toJs)
        if v instanceof Dict:
            const o = {}
            @arrow
            def _cbwlg8_130(e):
                o[e[0] if ((typeof(e[0])) == "string") else strSync(e[0])] = toJs(e[1])
            v.items().forEach(_cbwlg8_130)
            return o
        if v instanceof PyInst:
            const o = {}
            @arrow
            def _cbwlg8_131(k):
                o[k] = toJs(v.d[k])
            Object.keys(v.d).forEach(_cbwlg8_131)
            return o
        raise err("TypeError", ("Object of type " + typeName(v)) + " is not JSON serializable")
    def fromJs(v):
        if (v is null) or (v == undefined):
            return None
        if (typeof(v)) != "object":
            return v
        if Array.isArray(v):
            return v.map(fromJs)
        d = new Dict()
        Object.keys(v).forEach(lambda k: d.set(k, fromJs(v[k])))
        return d
    # ---------- the standard library ----------
    mf = lambda f: lambda a: f(*a.map(lambda x: (+x) if ((typeof(x)) == "boolean") else x))
    @arrow
    def _cbwlg8_133(nm, f):
        @arrow
        def _cbwlg8_134(a):
            if ((typeof(a[0])) != "number") and ((typeof(a[0])) != "boolean"):
                raise err("TypeError", "must be real number, not " + typeName(a[0]))
            return f(+a[0])
        return fn(nm, _cbwlg8_134)
    num1 = _cbwlg8_133
    @arrow
    def _cbwlg8_135(a, b):
        a = Math.abs(a)
        b = Math.abs(b)
        while b:
            a, b = [b, a % b]
        return a
    gcd = _cbwlg8_135
    @arrow
    def _cbwlg8_136(x):
        if x < 0:
            raise err("ValueError", "math domain error")
        return Math.sqrt(x)
    @arrow
    def _cbwlg8_137(x):
        if x <= 0:
            raise err("ValueError", "math domain error")
        return Math.log2(x)
    @arrow
    def _cbwlg8_138(x):
        if x <= 0:
            raise err("ValueError", "math domain error")
        return Math.log10(x)
    @arrow
    def _cbwlg8_139(a):
        if a[0] <= 0:
            raise err("ValueError", "math domain error")
        return (Math.log(a[0]) / Math.log(a[1])) if (a.length > 1) else Math.log(a[0])
    @arrow
    def _cbwlg8_140(a):
        n = intArg(a[0])
        if n < 0:
            raise err("ValueError", "factorial() not defined for negative values")
        r = 1
        cfor let i = 2; i <= n; i += 1:
            r *= i
        return r
    @arrow
    def _cbwlg8_141(a):
        r = 1
        n = a[0]
        k = Math.min(a[1], n - a[1])
        cfor let i = 1; i <= k; i += 1:
            r = (r * ((n - k) + i)) / i
        return Math.round(r)
    @arrow
    def _cbwlg8_142(a):
        r = 1
        cfor let i = 0; i < (a[0] if (a[1] == undefined) else a[1]); i += 1:
            r *= a[0] - i
        return r
    @arrow
    def _cbwlg8_143(a, k):
        rt = kwGet(k, "rel_tol", 1e-9)
        at = kwGet(k, "abs_tol", 0)
        return Math.abs(a[0] - a[1]) <= Math.max(rt * Math.max(Math.abs(a[0]), Math.abs(a[1])), at)
    MATH = {"pi": Math.PI, "e": Math.E, "tau": 2 * Math.PI, "inf": Infinity, "nan": NaN, "sqrt": num1("sqrt", _cbwlg8_136), "sin": num1("sin", Math.sin), "cos": num1("cos", Math.cos), "tan": num1("tan", Math.tan), "asin": num1("asin", Math.asin), "acos": num1("acos", Math.acos), "atan": num1("atan", Math.atan), "sinh": num1("sinh", Math.sinh), "cosh": num1("cosh", Math.cosh), "tanh": num1("tanh", Math.tanh), "exp": num1("exp", Math.exp), "floor": num1("floor", Math.floor), "ceil": num1("ceil", Math.ceil), "trunc": num1("trunc", Math.trunc), "fabs": num1("fabs", Math.abs), "log2": num1("log2", _cbwlg8_137), "log10": num1("log10", _cbwlg8_138), "log": fn("log", _cbwlg8_139), "atan2": fn("atan2", mf(Math.atan2)), "pow": fn("pow", mf(Math.pow)), "hypot": fn("hypot", mf(Math.hypot)), "fmod": fn("fmod", mf(lambda a, b: a % b)), "copysign": fn("copysign", mf(lambda a, b: Math.sign(b) * Math.abs(a))), "degrees": num1("degrees", lambda x: (x * 180) / Math.PI), "radians": num1("radians", lambda x: (x * Math.PI) / 180), "isnan": num1("isnan", isNaN), "isinf": num1("isinf", lambda x: (x == Infinity) or (x == (-Infinity))), "isfinite": num1("isfinite", isFinite), "factorial": fn("factorial", _cbwlg8_140), "gcd": fn("gcd", lambda a: a.reduce(lambda x, y: gcd(x, y), 0)), "lcm": fn("lcm", lambda a: a.reduce(lambda x, y: (Math.abs(x * y) / gcd(x, y)) if (x and y) else 0, 1)), "comb": fn("comb", _cbwlg8_141), "perm": fn("perm", _cbwlg8_142), "prod": fn("prod", lambda a: run0(toList(a[0])).reduce(lambda x, y: x * y, 1)), "isclose": fn("isclose", _cbwlg8_143)}
    @arrow
    def _cbwlg8_144(a):
        s = 0
        t = String(a[0])
        cfor let i = 0; i < t.length; i += 1:
            js(r"""s = (Math.imul(s, 31) + t.charCodeAt(i)) >>> 0;""")
        seedState = s
        return None
    @arrow
    def _cbwlg8_145(a):
        lo = intArg(a[0])
        hi = intArg(a[1])
        if hi < lo:
            raise err("ValueError", "empty range for randint()")
        return lo + Math.floor(rnd() * ((hi - lo) + 1))
    @arrow
    def _cbwlg8_146(a):
        r = new Range(0, a[0], 1) if (a.length == 1) else new Range(a[0], a[1], a[2] or 1)
        if r.len <= 0:
            raise err("ValueError", "empty range for randrange()")
        return r.a + (Math.floor(rnd() * r.len) * r.s)
    @arrow
    def _cbwlg8_147(a):
        u = 1 - rnd()
        v = rnd()
        return (a[0] or 0) + (((1 if (a[1] == undefined) else a[1]) * Math.sqrt((-2) * Math.log(u))) * Math.cos((2 * Math.PI) * v))
    @generator
    def _cbwlg8_148(a):
        l = yield from toList(a[0])
        if not l.length:
            raise err("IndexError", "Cannot choose from an empty sequence")
        return l[Math.floor(rnd() * l.length)]
    @generator
    def _cbwlg8_149(a, k):
        l = yield from toList(a[0])
        n = kwGet(k, "k", 1)
        o = []
        cfor let i = 0; i < n; i += 1:
            o.push(l[Math.floor(rnd() * l.length)])
        return o
    @arrow
    def _cbwlg8_150(a):
        l = a[0]
        cfor let i = l.length - 1; i > 0; i -= 1:
            const j = Math.floor(rnd() * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return None
    @generator
    def _cbwlg8_151(a):
        l = (yield from toList(a[0])).slice()
        n = a[1]
        if n > l.length:
            raise err("ValueError", "Sample larger than population or is negative")
        cfor let i = l.length - 1; i > 0; i -= 1:
            const j = Math.floor(rnd() * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return l.slice(0, n)
    RANDOM = {"random": fn("random", lambda: rnd()), "seed": fn("seed", _cbwlg8_144), "randint": fn("randint", _cbwlg8_145), "randrange": fn("randrange", _cbwlg8_146), "uniform": fn("uniform", lambda a: a[0] + (rnd() * (a[1] - a[0]))), "gauss": fn("gauss", _cbwlg8_147), "choice": fn("choice", _cbwlg8_148, True), "choices": fn("choices", _cbwlg8_149, True), "shuffle": fn("shuffle", _cbwlg8_150), "sample": fn("sample", _cbwlg8_151, True)}
    T0 = Date.now()
    @arrow
    def _cbwlg8_152(a):
        ms = Math.max(0, +a[0]) * 1000
        return new Promise(lambda ok: setTimeout(lambda: ok(None), ms))
    TIME = {"time": fn("time", lambda: Date.now() / 1000), "monotonic": fn("monotonic", lambda: (Date.now() - T0) / 1000), "perf_counter": fn("perf_counter", lambda: (performance.now() if ((typeof(performance)) != "undefined") else (Date.now() - T0)) / 1000), "sleep": fn("sleep", _cbwlg8_152), "ctime": fn("ctime", lambda: new Date().toString())}
    BI.sleep = TIME.sleep
    def walkJson(v):
        return fromJs(v)
    @arrow
    def _cbwlg8_153(a):
        try:
            return walkJson(JSON.parse(strArg(a[0], "the JSON text")))
        except Exception as e:
            if e instanceof Raise:
                raise e
            raise err("ValueError", "Invalid JSON: " + e.message)
    @arrow
    def _cbwlg8_154(a, k):
        ind = kwGet(k, "indent", None)
        sk = truthy(kwGet(k, "sort_keys", False))
        o = toJs(a[0])
        if sk:
            @arrow
            def _cbwlg8_156(x):
                @arrow
                def _cbwlg8_157(r, y):
                    r[y] = sort(x[y])
                    return r
                return x.map(sort) if Array.isArray(x) else (Object.keys(x).sort().reduce(_cbwlg8_157, {}) if (x and ((typeof(x)) == "object")) else x)
            const sort = _cbwlg8_156
            o = sort(o)
        @arrow
        def _cbwlg8_158(x, lvl):
            if x is null:
                return "null"
            if (typeof(x)) == "string":
                return JSON.stringify(x)
            if (typeof(x)) == "number":
                return String(x) if isFinite(x) else ("NaN" if isNaN(x) else ("Infinity" if (x > 0) else "-Infinity"))
            if (typeof(x)) == "boolean":
                return "true" if x else "false"
            pad = "" if (ind is null) else ("\n" + " ".repeat(ind * (lvl + 1)))
            end = "" if (ind is null) else ("\n" + " ".repeat(ind * lvl))
            sep = ", " if (ind is null) else ("," + pad)
            if Array.isArray(x):
                return (((("[" + pad) + x.map(lambda y: dump(y, lvl + 1)).join(sep)) + end) + "]") if x.length else "[]"
            ks = Object.keys(x)
            return (((("{" + pad) + ks.map(lambda k: (JSON.stringify(k) + ": ") + dump(x[k], lvl + 1)).join(sep)) + end) + "}") if ks.length else "{}"
        dump = _cbwlg8_158
        return dump(o, 0)
    JSONM = {"loads": fn("loads", _cbwlg8_153), "dumps": fn("dumps", _cbwlg8_154)}
    def reFlags(f):
        return (("i" if (f & 2) else "") + ("m" if (f & 8) else "")) + ("s" if (f & 16) else "")
    reSrc = lambda s: s.replace(regex("\\(\\?P<(\\w+)>", "g"), "(?<$1>").replace(regex("\\(\\?P=(\\w+)\\)", "g"), "\\k<$1>").replace(regex("\\\\Z", "g"), "$").replace(regex("\\\\A", "g"), "^")
    def matchObj(m, str):
        if not m:
            return None
        @arrow
        def _cbwlg8_159(i):
            v = m[i] if ((typeof(i)) == "number") else (m.groups and m.groups[i])
            return (undefined if (((typeof(i)) == "number") and (i >= m.length)) else None) if (v == undefined) else v
        @arrow
        def _cbwlg8_160(n):
            @arrow
            def _cbwlg8_161(i):
                v = (m.groups[i] if m.groups else undefined) if ((typeof(i)) == "string") else m[i]
                return None if (v == undefined) else v
            grp = _cbwlg8_161
            if n == "group":
                return fn("group", lambda a: grp(a[0] if a.length else 0) if (a.length <= 1) else mkT(a.map(grp)))
            if n == "groups":
                return fn("groups", lambda: mkT(m.slice(1).map(lambda x: None if (x == undefined) else x)))
            if n == "groupdict":
                @arrow
                def _cbwlg8_162():
                    d = new Dict()
                    if m.groups:
                        Object.keys(m.groups).forEach(lambda k: d.set(k, None if (m.groups[k] == undefined) else m.groups[k]))
                    return d
                return fn("groupdict", _cbwlg8_162)
            if n == "start":
                return fn("start", lambda: m.index)
            if n == "end":
                return fn("end", lambda: m.index + m[0].length)
            if n == "span":
                return fn("span", lambda: mkT([m.index, m.index + m[0].length]))
            if n == "string":
                return str
            return undefined
        return host({"type": "Match", "repr": lambda: ((((("<re.Match object; span=(" + m.index) + ", ") + (m.index + m[0].length)) + "), match=") + strRepr(m[0])) + ">", "item": _cbwlg8_159, "get": _cbwlg8_160})
    def mkRe(pat, flags):
        let rx
        try:
            rx = new RegExp(reSrc(pat), reFlags(flags or 0) + "g")
        except Exception as e:
            raise err("ValueError", "bad regular expression: " + e.message)
        @arrow
        def _cbwlg8_163(s, anch):
            r = new RegExp((("^(?:" + rx.source) + ")$") if (anch == "full") else ((("^(?:" + rx.source) + ")") if (anch == "start") else rx.source), rx.flags.replace("g", ""))
            return matchObj(r.exec(s), s)
        one = _cbwlg8_163
        @generator
        def _cbwlg8_164(a, k):
            rep0 = a[0]
            s = a[1]
            cnt = a[2] if (a[2] != undefined) else kwGet(k, "count", 0)
            n = 0
            parts = []
            last = 0
            rx.lastIndex = 0
            let m
            js(r"""while ((m = rx.exec(s)) && (!cnt || n < cnt)) { parts.push(s.slice(last, m.index)); if (typeof rep0 === 'string') parts.push(rep0.replace(/\\(\d+)|\\g<(\w+)>/g, (_, d, nm) => (d ? m[+d] : m.groups[nm]) || '').replace(/\\n/g, '\n')); else parts.push(yield* callv(rep0, [matchObj(m, s)])); last = m.index + m[0].length; n++; if (m[0] === '') rx.lastIndex++; }""")
            parts.push(s.slice(last))
            return parts.join("")
        sub = _cbwlg8_164
        @arrow
        def _cbwlg8_167(n):
            @arrow
            def _cbwlg8_168(a):
                o = []
                let m
                rx.lastIndex = 0
                js(r"""while ((m = rx.exec(a[0]))) { o.push(m.length === 1 ? m[0] : m.length === 2 ? (m[1] === undefined ? '' : m[1]) : mkT(m.slice(1).map((x) => (x === undefined ? '' : x)))); if (m[0] === '') rx.lastIndex++; }""")
                return o
            @arrow
            def _cbwlg8_169(a):
                o = []
                let m
                rx.lastIndex = 0
                js(r"""while ((m = rx.exec(a[0]))) { o.push(m.length === 1 ? m[0] : m.length === 2 ? (m[1] === undefined ? '' : m[1]) : mkT(m.slice(1).map((x) => (x === undefined ? '' : x)))); if (m[0] === '') rx.lastIndex++; }""")
                return o
            return {"search": fn("search", lambda a: one(a[0])), "match": fn("match", lambda a: one(a[0], "start")), "fullmatch": fn("fullmatch", lambda a: one(a[0], "full")), "findall": fn("findall", _cbwlg8_169), "sub": fn("sub", sub, True), "split": fn("split", lambda a: a[0].split(new RegExp(rx.source, rx.flags.replace("g", ""))).map(lambda x: None if (x == undefined) else x)), "pattern": pat}[n]
        return host({"type": "Pattern", "get": _cbwlg8_167})
    reCall = lambda m: fn(m, lambda a, k: mkRe(a[0], a[2] if (a[2] != undefined) else kwGet(k, "flags", 0)).$get(m).fn(a.slice(1)))
    @generator
    def _cbwlg8_170(a, k):
        p = mkRe(a[0], a[3] if (a[3] != undefined) else kwGet(k, "flags", 0))
        return yield from p.$get("sub").fn(a.slice(1, 3).concat([] if (((a[3] != undefined) and ((typeof(a[3])) == "number")) and False) else []), k)
    REM = {"IGNORECASE": 2, "I": 2, "MULTILINE": 8, "M": 8, "DOTALL": 16, "S": 16, "compile": fn("compile", lambda a, k: mkRe(a[0], a[1] if (a[1] != undefined) else kwGet(k, "flags", 0))), "search": reCall("search"), "match": reCall("match"), "fullmatch": reCall("fullmatch"), "findall": reCall("findall"), "split": reCall("split"), "sub": fn("sub", _cbwlg8_170, True), "escape": fn("escape", lambda a: a[0].replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&"))}
    STRM = {"ascii_lowercase": "abcdefghijklmnopqrstuvwxyz", "ascii_uppercase": "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "ascii_letters": "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", "digits": "0123456789", "hexdigits": "0123456789abcdefABCDEF", "punctuation": "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~", "whitespace": " \t\n\r\u000b\f", "printable": ""}
    DAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    p2 = lambda n: String(n).padStart(2, "0")
    def dtObj(d, dateOnly):
        strf = lambda f: f.replace(regex("%([YymdHMSIpAaBbjfwZ%])", "g"), lambda _, c: {"Y": d.getFullYear(), "y": p2(d.getFullYear() % 100), "m": p2(d.getMonth() + 1), "d": p2(d.getDate()), "H": p2(d.getHours()), "M": p2(d.getMinutes()), "S": p2(d.getSeconds()), "I": p2((d.getHours() % 12) or 12), "p": "AM" if (d.getHours() < 12) else "PM", "A": DAYS[d.getDay()], "a": DAYS[d.getDay()].slice(0, 3), "B": MONTHS[d.getMonth()], "b": MONTHS[d.getMonth()].slice(0, 3), "j": String(Math.floor((d - new Date(d.getFullYear(), 0, 0)) / 864e5)).padStart(3, "0"), "f": "000000", "w": d.getDay(), "Z": "", "%": "%"}[c])
        iso = lambda: ((((d.getFullYear() + "-") + p2(d.getMonth() + 1)) + "-") + p2(d.getDate())) + ("" if dateOnly else ((((("T" + p2(d.getHours())) + ":") + p2(d.getMinutes())) + ":") + p2(d.getSeconds())))
        return host({"type": "date" if dateOnly else "datetime", "repr": lambda: (("date(" if dateOnly else "datetime(") + iso()) + ")", "get": lambda n: {"year": d.getFullYear(), "month": d.getMonth() + 1, "day": d.getDate(), "hour": d.getHours(), "minute": d.getMinutes(), "second": d.getSeconds(), "strftime": fn("strftime", lambda a: strf(a[0])), "isoformat": fn("isoformat", lambda: iso()), "weekday": fn("weekday", lambda: (d.getDay() + 6) % 7), "timestamp": fn("timestamp", lambda: d.getTime() / 1000)}[n]})
    DATETIME = {"datetime": host({"type": "type", "get": lambda n: {"now": fn("now", lambda: dtObj(new Date())), "today": fn("today", lambda: dtObj(new Date())), "fromtimestamp": fn("fromtimestamp", lambda a: dtObj(new Date(a[0] * 1000)))}[n]}), "date": host({"type": "type", "get": lambda n: {"today": fn("today", lambda: dtObj(new Date(), True))}[n]})}
    @generator
    def _cbwlg8_171(a):
        d = new Dict()
        d.dflt = a[0] or None
        if a[1]:
            for e in yield from toList(a[1]):
                d.set(e[0], e[1])
        return d
    COLL = {"defaultdict": fn("defaultdict", _cbwlg8_171, True)}
    # ---------- Interp: what the app talks to ----------
    ABORT = {"rpAbort": True}
    class Interp:
        def constructor(opts):
            IP = this
            this.opts = opts or {}
            this.units = this.opts.units or {}
            this.loaded = {}
            this.G = new Scope(None, "module")
            this.G.fr = {"fn": "<module>", "file": "main", "line": 0}
            this.stopped = False
            this.running = 0
            this.dbg = dbg
            mk = lambda name, attrs: new Module(name, attrs)
            mods = {"math": mk("math", MATH), "random": mk("random", RANDOM), "time": mk("time", TIME), "json": mk("json", JSONM), "re": mk("re", REM), "string": mk("string", STRM), "datetime": mk("datetime", DATETIME), "collections": mk("collections", COLL)}
            this.mods = Object.assign(mods, this.opts.modules or {})
        def getModule(name):
            m = this.mods[name]
            if m:
                return m
            raise err("ModuleNotFoundError", ("No module named '" + name) + "'")
        # the other code units of a project are modules: import helpers, from helpers import double
        @generator
        def importMod(name):
            m = this.mods[name]
            if m:
                return m
            if this.loaded[name]:
                return this.loaded[name]
            if this.units[name] != undefined:
                const ast = this.parse(this.units[name], name)
                const sc = new Scope(None, "module")
                sc.file = name
                sc.fr = {"fn": "<module>", "file": name, "line": 0}
                const mod = new Module(name, sc.v)
                this.loaded[name] = mod
                try:
                    yield from execBlock(ast.body, sc)
                except Exception as e:
                    del this.loaded[name]
                    if e instanceof Raise:
                        js(r"""(e.exc.tb || (e.exc.tb = [])).push({ fn: '<module>', file: name, line: sc.fr.line });""")
                    raise e
                return mod
            raise err("ModuleNotFoundError", ("No module named '" + name) + "'")
        def eachGlobal(f):
            @arrow
            def _cbwlg8_173(o):
                @arrow
                def _cbwlg8_174(k):
                    if o[k] != undefined:
                        f(k, o[k])
                return Object.keys(o).forEach(_cbwlg8_174)
            seen = _cbwlg8_173
            seen(this.G.v)
            Object.keys(this.loaded).forEach(lambda n: seen(this.loaded[n].attrs))
        # for blocks: run an expression or call a function right now (it cannot wait for sleep, input or fetch)
        def evalSync(src, fnName, args):
            self = this
            ast = None if fnName else parseProgram(src, True)
            task = {"stack": [], "label": "block"}
            @generator
            def _cbwlg8_175():
                if fnName:
                    return yield from callv(lookup(self.G, fnName), args or [])
                return yield from ev(ast, self.G)
            g = _cbwlg8_175()
            prev = cur
            cur = task
            try:
                let r = g.next()
                while not r.done:
                    if r.value and ((typeof(r.value.then)) == "function"):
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
            @arrow
            def _cbwlg8_176(resolve, reject):
                sliceStart = Date.now()
                @arrow
                def _cbwlg8_177(f, v):
                    self.running -= 1
                    f(v)
                done = _cbwlg8_177
                @arrow
                def _cbwlg8_178(mode, val):
                    cfor ; ; :
                        if self.stopped:
                            return done(reject, ABORT)
                        const prev = cur
                        cur = task
                        let r
                        try:
                            r = gen.throw(val) if (mode == "throw") else gen.next(val)
                        except Exception as e:
                            cur = prev
                            return done(reject, e)
                        cur = prev
                        if r.done:
                            return done(resolve, r.value)
                        const y = r.value
                        if y == TICK:
                            if (Date.now() - sliceStart) > 8:
                                @arrow
                                def _cbwlg8_179():
                                    sliceStart = Date.now()
                                    step("next")
                                setTimeout(_cbwlg8_179, 0)
                                return
                            mode = "next"
                            val = undefined
                            continue
                        if y and ((typeof(y.then)) == "function"):
                            @arrow
                            def _cbwlg8_180(v):
                                sliceStart = Date.now()
                                step("next", v)
                            y.then(_cbwlg8_180, lambda e: step("throw", e if (e instanceof Raise) else err("TimeoutError" if (e and (e.name == "AbortError")) else "OSError", String((e and e.message) or e))))
                            return
                        mode = "next"
                        val = y
                step = _cbwlg8_178
                step("next")
            return new Promise(_cbwlg8_176)
        def runUnit(src, file):
            ast = this.parse(src, file)
            const G = this.G
            fr = {"fn": "<module>", "file": file, "line": 0}
            @generator
            def _cbwlg8_181():
                G.file = file
                G.fr = fr
                try:
                    yield from execBlock(ast.body, G)
                except Exception as e:
                    if e instanceof Raise:
                        js(r"""(e.exc.tb || (e.exc.tb = [])).push({ fn: '<module>', file: file, line: fr.line });""")
                    raise e
            return this.spawn(_cbwlg8_181, file)
        def callFunction(f, args):
            @generator
            def _cbwlg8_182():
                return yield from callv(f, args or [])
            return this.spawn(_cbwlg8_182, "call")
        def fire(f, args):
            return this.callFunction(f, args).catch(lambda e: this.report(e))
        def report(e):
            if this.stopped or (e and e.rpAbort):
                return
            info = this.formatError(e)
            if info and this.opts.error:
                this.opts.error(info)
        def getGlobal(name):
            v = this.G.v[name]
            return undefined if (v == undefined) else v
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
            @generator
            def _cbwlg8_183():
                if isExpr:
                    const v = yield from ev(ast, sc)
                    return {"text": None} if (v is null) else {"text": yield from rep(v)}
                yield from execBlock(ast.body, sc)
                return {"text": None}
            return this.spawn(_cbwlg8_183, "console")
        def scopeVars(scope):
            out = []
            seen = new Set()
            cfor let s = scope or this.G; s; s = s.parent:
                const isG = not s.parent
                @arrow
                def _cbwlg8_184(k):
                    if seen.has(k) or k.startsWith("__"):
                        return
                    v = s.v[k]
                    if ((((v instanceof PyFunc) or (v instanceof PyClass)) or (v instanceof BFn)) or (v instanceof Module)) or isHost(v):
                        return
                    seen.add(k)
                    let t
                    try:
                        t = reprSync(v)
                    except Exception as e:
                        t = "?"
                    out.push({"name": k, "value": (t.slice(0, 200) + "...") if (t.length > 200) else t, "type": typeName(v), "scope": "global" if isG else "local"})
                Object.keys(s.v).forEach(_cbwlg8_184)
            return out
        def formatError(e):
            if e and e.rpSyntax:
                const file = e.file or "main"
                return {"type": "SyntaxError", "message": e.message, "file": file, "line": e.line, "col": e.col, "tb": [], "text": (((("  File \"" + file) + "\", line ") + e.line) + "\nSyntaxError: ") + e.message}
            r = toRaise(e)
            if not r:
                return None
            ex = r.exc
            tb = (ex.tb or []).slice()
            msg = excText(ex)
            type = ex.cls.name
            lines = ["Traceback (most recent call last):"].concat(tb.slice().reverse().map(lambda f: (((("  File \"" + f.file) + "\", line ") + f.line) + ", in ") + f.fn))
            return {"type": type, "message": msg, "file": tb[0].file if tb.length else None, "line": tb[0].line if tb.length else None, "tb": tb, "text": (((lines.join("\n") + "\n") if tb.length else "") + type) + ((": " + msg) if msg else "")}
        def stop():
            this.stopped = True
            if dbg.paused:
                dbg.paused.resume("run")
            dbg.paused = None
        def setBreakpoints(list):
            dbg.bps = new Set(list)
            dbg.on = (dbg.bps.size > 0) or (dbg.mode != "run")
        def debug(on):
            dbg.on = not (not on)
    # ---------- the linter: names that are used but never made (typos) ----------
    def lintNames(ast, known):
        defined = new Set(Object.keys(BI))
        used = []
        @arrow
        def _cbwlg8_185(t):
            if not t:
                return
            if t.k == "name":
                defined.add(t.v)
            elif (t.k == "tuple") or (t.k == "list"):
                t.els.forEach(target)
            elif t.k == "star":
                target(t.v)
        target = _cbwlg8_185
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
        (known or []).forEach(lambda k: defined.add(k))
        out = []
        seen = new Set()
        @arrow
        def _cbwlg8_186(u):
            if (not defined.has(u.v)) and (not seen.has(u.v + u.line)):
                seen.add(u.v + u.line)
                out.push({"line": u.line, "name": u.v, "message": ("Name '" + u.v) + "' is not defined"})
        used.forEach(_cbwlg8_186)
        return out
    return {"Interp": Interp, "parse": parseProgram, "lex": lex, "KW": Array.from(KW), "builtins": lambda: Object.keys(BI), "host": host, "fn": fn, "toJs": toJs, "fromJs": fromJs, "mkDict": mkDict, "mkTuple": mkT, "Dict": Dict, "Raise": Raise, "err": err, "lint": lintNames, "Module": Module, "PyFunc": PyFunc, "PyInst": PyInst, "PyClass": PyClass, "BFn": BFn, "Bound": Bound, "rep": lambda v: reprSync(v), "str": lambda v: strSync(v), "typeName": typeName, "truthy": truthy, "kwGet": kwGet, "toListSync": lambda v: run0(toList(v)), "methodNames": {"str": Object.keys(STR), "list": Object.keys(LIST), "dict": Object.keys(DICT), "set": Object.keys(SETM)}}
if (typeof(window)) != "undefined":
    window.OmiRipple = OmiRipple
if (typeof(module)) != "undefined":
    module.exports = OmiRipple
# Omicron App Builder: the runtime. RT(project, rootElement, options) draws the nodes of an app and runs their block scripts. It is self-contained on purpose
# (no outside names), because the editor's preview and the downloaded HTML file both run exactly this function.
def RT(P, root, opt):
    js("'use strict'")
    opt = opt or {}
    NODES = {}
    state = {}
    els = {}
    vars = JSON.parse(JSON.stringify(P.vars or {}))
    timers = {}
    stacks = []
    MOD = {"mlist": 1, "mgrid": 1, "mpad": 1, "maspect": 1, "msize": 1, "mpos": 1}
    MODS = {}
    @arrow
    def _cbwlg8_187(n):
        NODES[n.id] = n
        state[n.id] = JSON.parse(JSON.stringify(n.props or {}))
        if MOD[n.type] and n.parent:
            js(r"""(MODS[n.parent] = MODS[n.parent] || []).push({ t: n.type, p: state[n.id] });""")
    P.nodes.forEach(_cbwlg8_187)
    @arrow
    def _cbwlg8_188(id, t):
        m = (MODS[id] or []).find(lambda x: x.t == t)
        return m.p if m else None
    modp = _cbwlg8_188
    @arrow
    def _cbwlg8_189(v):
        if (v == "") or (v == None):
            return None
        x = parseFloat(v)
        return x if isFinite(x) else None
    optNum = _cbwlg8_189
    # Scale (a share of the parent) plus Offset (pixels): "50% + 20px"
    @arrow
    def _cbwlg8_190(s, o):
        s = Math.round(num(s) * 10000) / 100
        o = num(o)
        return (((("calc(" + s) + "% + ") + o) + "px)") if s else (o + "px")
    dim = _cbwlg8_190
    @arrow
    def _cbwlg8_191(s, o, lo, hi):
        x = dim(s, o)
        if (lo != None) and (hi != None):
            x = ((((("clamp(" + lo) + "px, ") + x) + ", ") + hi) + "px)"
        elif lo != None:
            x = ((("max(" + lo) + "px, ") + x) + ")"
        elif hi != None:
            x = ((("min(" + hi) + "px, ") + x) + ")"
        return x
    dpos = _cbwlg8_191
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
    ROOT = P.nodes.find(lambda n: n.type == "screen") or P.nodes[0]
    # Values: numbers, text, true/false (1 = true, 0 = false, and back), lists, and Offset Values ({ __ofs, s: scale 0..1, o: pixels }).
    isOfs = lambda v: ((not (not v)) and ((typeof(v)) == "object")) and (v.__ofs == True)
    mkOfs = lambda s, o: {"__ofs": True, "s": s or 0, "o": o or 0}
    @arrow
    def _cbwlg8_192(v):
        if v == True:
            return 1
        if (v == None) or (v == False):
            return 0
        if isOfs(v):
            return v.o
        if Array.isArray(v):
            return v.length
        if (typeof(v)) == "string":
            const t = v.trim().toLowerCase()
            if t == "true":
                return 1
            if t == "false":
                return 0
        x = parseFloat(v)
        return x if isFinite(x) else 0
    num = _cbwlg8_192
    @arrow
    def _cbwlg8_193(v):
        if v == None:
            return False
        if (typeof(v)) == "boolean":
            return v
        if (typeof(v)) == "number":
            return (v != 0) and (not isNaN(v))
        if Array.isArray(v):
            return v.length > 0
        if isOfs(v):
            return not (not (v.s or v.o))
        t = String(v).trim().toLowerCase()
        return not (((t == "") or (t == "0")) or (t == "false"))
    bool = _cbwlg8_193
    txt = lambda v: "" if (v == None) else (v.map(txt).join(", ") if Array.isArray(v) else (((((Math.round(v.s * 10000) / 100) + "% + ") + v.o) + "px") if isOfs(v) else String(v)))
    asOfs = lambda v: {"xs": v.s, "xo": v.o} if isOfs(v) else {"xs": 0, "xo": num(v)}
    idOf = lambda ref, owner: owner if ((ref == "this") or (ref == None)) else ref
    # ---------- drawing ----------
    @arrow
    def _cbwlg8_194(tag, cls):
        e = document.createElement(tag)
        if cls:
            e.className = cls
        return e
    mk = _cbwlg8_194
    # ---------- real HTML elements (heading, paragraph, link, list, table, image, video, audio, embed, select, textarea, radio, progress, divider, code) ----------
    HTMLT = {"heading": 1, "paragraph": 1, "link": 1, "list": 1, "table": 1, "codeblock": 1, "himage": 1, "video": 1, "audio": 1, "embed": 1, "htmlblock": 1, "divider": 1, "progress": 1, "select": 1, "textarea": 1, "radio": 1}
    URL_OK = regex("^(https?:\\/\\/|mailto:|tel:|#)", "i")
    HTTPS = regex("^https?:\\/\\/", "i")
    IMG_OK = regex("^(https?:\\/\\/|data:image\\/(png|jpe?g|gif|webp|svg\\+xml)[;,])", "i")
    TAGS = " a abbr b blockquote br code dd del details div dl dt em h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strong sub summary sup table tbody td tfoot th thead tr u ul "
    DROP = " script style iframe object embed noscript template svg math link meta base form input button select textarea option audio video "
    # a safe copy of some HTML: only these tags, only these attributes, only safe web addresses (so a shared app can never run code through an HTML block)
    def cleanInto(src, into):
        doc = new DOMParser().parseFromString("<!doctype html><body>" + src, "text/html")
        @arrow
        def _cbwlg8_195(from_, to):
            @arrow
            def _cbwlg8_196(c):
                if c.nodeType == 3:
                    to.appendChild(document.createTextNode(c.nodeValue))
                    return
                if c.nodeType != 1:
                    return
                tag = c.tagName.toLowerCase()
                if DROP.indexOf((" " + tag) + " ") >= 0:
                    return
                if TAGS.indexOf((" " + tag) + " ") < 0:
                    walk(c, to)
                    return
                ne = document.createElement(tag)
                if tag == "a":
                    const h = c.getAttribute("href") or ""
                    if URL_OK.test(h.trim()):
                        ne.setAttribute("href", h.trim())
                        if HTTPS.test(h.trim()):
                            ne.target = "_blank"
                            ne.rel = "noopener noreferrer"
                if tag == "img":
                    const s = c.getAttribute("src") or ""
                    if IMG_OK.test(s.trim()):
                        ne.setAttribute("src", s.trim())
                    ne.alt = c.getAttribute("alt") or ""
                    @arrow
                    def _cbwlg8_197(k):
                        v = parseInt(c.getAttribute(k), 10)
                        if (v > 0) and (v < 4000):
                            ne.setAttribute(k, v)
                    ["width", "height"].forEach(_cbwlg8_197)
                if (tag == "td") or (tag == "th"):
                    @arrow
                    def _cbwlg8_198(k):
                        v = parseInt(c.getAttribute(k), 10)
                        if (v > 0) and (v < 100):
                            ne.setAttribute(k, v)
                    ["colspan", "rowspan"].forEach(_cbwlg8_198)
                if c.getAttribute("title"):
                    ne.title = c.getAttribute("title")
                walk(c, ne)
                to.appendChild(ne)
            Array.from(from_.childNodes).forEach(_cbwlg8_196)
        walk = _cbwlg8_195
        walk(doc.body, into)
    lines = lambda v: txt(v).split(regex("\\r?\\n", "")).filter(lambda l: l.trim() != "")
    def csvRows(v):
        @arrow
        def _cbwlg8_199(l):
            out = []
            cur = ""
            q = False
            cfor let i = 0; i < l.length; i += 1:
                const c = l[i]
                if q:
                    if (c == "\"") and (l[i + 1] == "\""):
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
        return txt(v).split(regex("\\r?\\n", "")).filter(lambda l: l.trim() != "").map(_cbwlg8_199)
    def buildHtml(n):
        t = n.type
        p = state[n.id] or {}
        let e
        ck = lambda: emit(n.id, "clicked")
        if t == "heading":
            e = mk("h" + Math.min(6, Math.max(1, Math.floor(num(p.level)) or 1)), "rt-h")
            e.addEventListener("click", ck)
        elif t == "paragraph":
            e = mk("p", "rt-p")
            e.addEventListener("click", ck)
        elif t == "link":
            e = mk("a", "rt-a")
            e.addEventListener("click", lambda: emit(n.id, "clicked"))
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
            @arrow
            def _cbwlg8_200():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("change", _cbwlg8_200)
        elif t == "textarea":
            e = mk("textarea", "rt-textarea")
            @arrow
            def _cbwlg8_201():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("input", _cbwlg8_201)
        elif t == "radio":
            e = mk("div", "rt-radio")
        return e
    def paintHtml(id, n, p, e):
        t = n.type
        col = p.color or ""
        if t == "heading":
            const lv = Math.min(6, Math.max(1, Math.floor(num(p.level)) or 1))
            if e.tagName.toLowerCase() != ("h" + lv):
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
            const h = txt(p.href).trim()
            if URL_OK.test(h):
                e.setAttribute("href", h)
                if (p.newtab != False) and HTTPS.test(h):
                    e.target = "_blank"
                    e.rel = "noopener noreferrer"
                else:
                    e.removeAttribute("target")
            else:
                e.removeAttribute("href")
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
        elif t == "list":
            const want = "OL" if p.ordered else "UL"
            if e.tagName != want:
                const ne = buildHtml(n)
                e.replaceWith(ne)
                els[id] = ne
                ne.dataset.nid = id
                e = ne
            e.textContent = ""
            @arrow
            def _cbwlg8_202(l):
                li = mk("li")
                li.textContent = l
                e.appendChild(li)
            lines(p.items).forEach(_cbwlg8_202)
            e.style.fontSize = num(p.size or 16) + "px"
            e.style.color = col
        elif t == "table":
            const rows = csvRows(p.data)
            e.textContent = ""
            @arrow
            def _cbwlg8_203(r, i):
                hd = (p.header != False) and (i == 0)
                tr = mk("tr")
                if ((p.striped != False) and (not hd)) and ((i % 2) == 0):
                    tr.className = "alt"
                @arrow
                def _cbwlg8_204(c):
                    cell = mk("th" if hd else "td")
                    cell.textContent = c
                    tr.appendChild(cell)
                r.forEach(_cbwlg8_204)
                sec = (e.tHead or e.createTHead()) if hd else (e.tBodies[0] or e.appendChild(mk("tbody")))
                sec.appendChild(tr)
            rows.forEach(_cbwlg8_203)
            e.style.fontSize = num(p.size or 15) + "px"
            e.style.color = col
        elif t == "codeblock":
            e.textContent = ""
            const c = mk("code")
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
        elif (t == "video") or (t == "audio"):
            const u = txt(p.src).trim()
            if HTTPS.test(u):
                if e.getAttribute("src") != u:
                    e.setAttribute("src", u)
            else:
                e.removeAttribute("src")
            e.controls = p.controls != False
            e.loop = not (not p.loop)
            if t == "video":
                e.muted = not (not p.muted)
        elif t == "embed":
            const u = txt(p.src).trim()
            if HTTPS.test(u):
                if (e.getAttribute("src") != u) and (not opt.design):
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
            e.max = Math.max(1, num(100 if (p.max == None) else p.max))
            e.value = Math.max(0, num(p.value))
        elif t == "select":
            const is_ = String(p.istyle).replace(regex("[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-select" + ((" rt-is-" + is_) if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            const opts = lines(p.options)
            e.textContent = ""
            @arrow
            def _cbwlg8_205(o):
                bar = o.indexOf("|")
                op = mk("option")
                op.textContent = o.slice(0, bar) if (bar >= 0) else o
                op.value = o.slice(bar + 1) if (bar >= 0) else o
                e.appendChild(op)
            opts.forEach(_cbwlg8_205)
            e.value = txt(p.value)
        elif t == "textarea":
            const is_ = String(p.istyle).replace(regex("[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-textarea" + ((" rt-is-" + is_) if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            e.placeholder = txt(p.placeholder)
            if e.value != txt(p.value):
                e.value = txt(p.value)
        elif t == "radio":
            const opts = lines(p.options)
            const cur = txt(p.value)
            e.textContent = ""
            @arrow
            def _cbwlg8_206(o):
                lab = mk("label")
                r = mk("input")
                r.type = "radio"
                r.name = "omi-r-" + id
                r.value = o
                r.checked = o == cur
                @arrow
                def _cbwlg8_207():
                    state[id].value = o
                    emit(id, "changed", o)
                r.addEventListener("change", _cbwlg8_207)
                sp = mk("span")
                sp.textContent = o
                lab.append(r, sp)
                e.appendChild(lab)
            opts.forEach(_cbwlg8_206)
            e.style.color = col
        return e
    def build(n, parentEl):
        let e
        t = n.type
        if ((t == "screen") or (t == "box")) or (t == "scroll"):
            e = mk("div", "rt-box")
        elif t == "label":
            e = mk("div", "rt-label")
        elif t == "button":
            e = mk("button", "rt-button")
            e.type = "button"
            e.addEventListener("click", lambda: emit(n.id, "clicked"))
        elif t == "input":
            e = mk("input", "rt-input")
            @arrow
            def _cbwlg8_208():
                state[n.id].value = e.value
                emit(n.id, "changed", e.value)
            e.addEventListener("input", _cbwlg8_208)
            @arrow
            def _cbwlg8_209(k):
                if k.key == "Enter":
                    emit(n.id, "submitted", e.value)
            e.addEventListener("keydown", _cbwlg8_209)
        elif t == "checkbox":
            e = mk("label", "rt-check")
            const c = mk("input")
            c.type = "checkbox"
            const s = mk("span")
            e.append(c, s)
            @arrow
            def _cbwlg8_210():
                state[n.id].checked = c.checked
                emit(n.id, "toggled", c.checked)
            c.addEventListener("change", _cbwlg8_210)
        elif t == "slider":
            e = mk("input", "rt-slider")
            e.type = "range"
            @arrow
            def _cbwlg8_211():
                state[n.id].value = num(e.value)
                emit(n.id, "changed", num(e.value))
            e.addEventListener("input", _cbwlg8_211)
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
        pa = arrange(n.parent) if (n.parent and NODES[n.parent]) else {"mode": "flow"}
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
        if asp and (num(asp.ratio) > 0):
            e.style.aspectRatio = String(num(asp.ratio))
            if sz:
                e.style.height = "auto"
        sc = modp(n.id, "msize")
        if sc:
            e.style.minWidth = (num(sc.minW) + "px") if (num(sc.minW) > 0) else ""
            e.style.minHeight = (num(sc.minH) + "px") if (num(sc.minH) > 0) else ""
            e.style.maxWidth = (num(sc.maxW) + "px") if (num(sc.maxW) > 0) else ""
            e.style.maxHeight = (num(sc.maxH) + "px") if (num(sc.maxH) > 0) else ""
        pc = modp(n.id, "mpos") or {}
        if free:
            e.style.left = dpos(ps.xs, ps.xo, optNum(pc.minX), optNum(pc.maxX))
            e.style.top = dpos(ps.ys, ps.yo, optNum(pc.minY), optNum(pc.maxY))
        else:
            e.style.left = ""
            e.style.top = ""
        tf = []
        if free and (an.x or an.y):
            tf.push(((("translate(" + ((-an.x) * 100)) + "%, ") + ((-an.y) * 100)) + "%)")
        if rot:
            tf.push(("rotate(" + rot) + "deg)")
        e.style.transform = tf.join(" ")
        e.style.transformOrigin = ((((an.x * 100) + "% ") + (an.y * 100)) + "%") if free else ""
        e.style.opacity = "" if ((p.opacity == None) or (p.opacity == "")) else Math.max(0, Math.min(1, num(p.opacity)))
    AL = {"start": "flex-start", "end": "flex-end", "stretch": "stretch", "center": "center"}
    def paint(id):
        n = NODES[id]
        p = state[id]
        e = els[id]
        if not e:
            return
        e.style.display = ""
        t = n.type
        if ((t == "screen") or (t == "box")) or (t == "scroll"):
            const a = arrange(id)
            const pd = modp(id, "mpad")
            const fs = String(p.fstyle).replace(regex("[^a-z0-9-]", "g"), "") if p.fstyle else ""
            e.className = "rt-box" + ((" rt-fs-" + fs) if fs else "")
            if fs:
                e.style.setProperty("--ac", p.accent or "#4c97ff")
            else:
                e.style.removeProperty("--ac")
            e.style.position = "relative"
            e.style.background = "" if fs else (p.bg or "transparent")
            e.style.borderRadius = "" if (fs and (not num(p.radius))) else (num(p.radius) + "px")
            e.style.overflow = "auto" if (t == "scroll") else ("hidden" if ((t == "screen") and (a.mode == "free")) else "")
            e.style.padding = (((((((num(pd.top) + "px ") + num(pd.right)) + "px ") + num(pd.bottom)) + "px ") + num(pd.left)) + "px") if pd else ("0" if (a.mode == "free") else (num(p.padding) + "px"))
            if a.mode == "free":
                e.style.display = "block"
                e.style.gap = ""
                e.style.alignItems = ""
                e.style.justifyContent = ""
            elif a.mode == "grid":
                e.style.display = "grid"
                e.style.gridTemplateColumns = ("repeat(" + Math.max(1, Math.floor(num(a.m.columns)) or 1)) + ", minmax(0, 1fr))"
                e.style.gap = num(a.m.gap) + "px"
                e.style.alignItems = "stretch" if (a.m.align == "stretch") else (AL[a.m.align] or "stretch")
                e.style.justifyItems = "stretch"
                e.style.alignContent = "start"
            else:
                e.style.display = "flex"
                e.style.flexDirection = "row" if (a.dir == "row") else "column"
                e.style.gap = num(a.gap) + "px"
                e.style.alignItems = AL[a.align] or "center"
                e.style.justifyContent = "center" if (a.justify == "center") else ("flex-end" if (a.justify == "end") else ("space-between" if (a.justify == "between") else "flex-start"))
            if t == "screen":
                e.style.width = "100%"
                if a.mode == "free":
                    e.style.height = "100%"
                else:
                    e.style.minHeight = "100%"
        elif t == "label":
            const ls = String(p.lstyle).replace(regex("[^a-z0-9-]", "g"), "") if p.lstyle else ""
            e.className = "rt-label" + ((" rt-ls-" + ls) if ls else "")
            if ls:
                e.style.setProperty("--ac", p.accent or "#4c97ff")
            else:
                e.style.removeProperty("--ac")
            e.style.alignItems = "flex-start" if (p.align == "left") else ("flex-end" if (p.align == "right") else ("stretch" if (p.align == "justify") else "center"))
            # the text sits in one inner box, so the label can place it: left / center / right / justify across, top / middle / bottom down (the label needs a height for the vertical choice to show)
            const w = mk("div", "rt-lt")
            w.textContent = txt(p.text)
            if p.kd and window.KdLite:
                # Dark Keydown (KdLite): the engine's styles with their see-through fades made white, so chips and gels look right on any screen color
                @arrow
                def _cbwlg8_212(node):
                    if (not alive) or (e.firstChild != w):
                        return
                    @arrow
                    def _cbwlg8_213(x):
                        x.style.removeProperty("color")
                        x.removeAttribute("data-kd-fix")
                    node.querySelectorAll("[data-kd-fix]").forEach(_cbwlg8_213)
                    w.textContent = ""
                    w.appendChild(node)
                @arrow
                def _cbwlg8_214():
                    pass
                window.KdLite.render(txt(p.text)).then(_cbwlg8_212).catch(_cbwlg8_214)
            e.textContent = ""
            e.appendChild(w)
            e.style.display = "flex"
            e.style.flexDirection = "column"
            e.style.justifyContent = "center" if (p.valign == "middle") else ("flex-end" if (p.valign == "bottom") else "flex-start")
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
            const is_ = String(p.istyle).replace(regex("[^a-z0-9-]", "g"), "") if p.istyle else ""
            e.className = "rt-input" + ((" rt-is-" + is_) if is_ else "")
            if is_:
                e.style.setProperty("--ac", p.accent or "#06b6d4")
            else:
                e.style.removeProperty("--ac")
            const ty = p.type if regex("^(text|password|number|email|search|url)$", "").test(p.type) else "text"
            if e.type != ty:
                e.type = ty
            e.placeholder = txt(p.placeholder)
            if e.value != txt(p.value):
                e.value = txt(p.value)
        elif t == "checkbox":
            e.lastChild.textContent = txt(p.text)
            e.firstChild.checked = not (not p.checked)
        elif t == "slider":
            e.min = num(p.min)
            e.max = num(100 if (p.max == None) else p.max)
            e.value = num(p.value)
        elif t == "picture":
            const u = txt(p.src)
            if regex("^(https?:|data:image\\/)", "i").test(u):
                e.textContent = ""
                e.style.backgroundImage = ("url(\"" + u.replace(regex("[\"\\\\\\n\\r]", "g"), "")) + "\")"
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
        if (window.KdLite or window.__omiKd) or (not P.nodes.some(lambda n: (n.type == "label") and (n.props or {}).kd)):
            return
        window.__omiKd = 1
        window.__KeydownNoAuto = True
        window.KD_ENGINE_URL = "https://radii-office.com/Keydown.js?v=20261222a"
        sc = document.createElement("script")
        sc.src = "https://radii-office.com/docs/kd-dark.js?v=20261219p"
        @arrow
        def _cbwlg8_215():
            @arrow
            def _cbwlg8_216(n):
                if n.type == "label":
                    paint(n.id)
            P.nodes.forEach(_cbwlg8_216)
        sc.onload = _cbwlg8_215
        document.head.appendChild(sc)
    kids = lambda id: P.nodes.filter(lambda n: (n.parent == id) and (not MOD[n.type]))
    def buildTree(n, parentEl):
        build(n, parentEl)
        paint(n.id)
        kids(n.id).forEach(lambda k: buildTree(k, els[n.id] or parentEl))
    # ---------- running scripts ----------
    @arrow
    def _cbwlg8_218(n):
        @arrow
        def _cbwlg8_219(st):
            if st.blocks and st.blocks[0]:
                stacks.push({"owner": n.id, "blocks": st.blocks})
        return (n.script or []).forEach(_cbwlg8_219)
    P.nodes.forEach(_cbwlg8_218)
    sleep = lambda ms: new Promise(lambda ok: setTimeout(ok, ms))
    @arrow
    def _cbwlg8_220(name):
        if not Array.isArray(vars[name]):
            vars[name] = []
        return vars[name]
    listOf = _cbwlg8_220
    # Sensing: keys and the mouse (a running app only; the editor's design view does not listen)
    keys = {}
    mouse = {"x": 0, "y": 0, "down": False}
    @arrow
    def _cbwlg8_221(k):
        k = String(k).trim().toLowerCase()
        return " " if ((k == "space") or (k == "spacebar")) else ("arrowup" if (k == "up") else ("arrowdown" if (k == "down") else ("arrowleft" if (k == "left") else ("arrowright" if (k == "right") else ("escape" if (k == "esc") else k)))))
    normKey = _cbwlg8_221
    unhook = []
    def hook(target, name, fn, o):
        target.addEventListener(name, fn, o)
        unhook.push(lambda: target.removeEventListener(name, fn, o))
    def ev(x, ctx):
        if x == None:
            return ""
        if (x.t == "lit") or (x.lit != undefined):
            return x.lit if (x.lit != undefined) else x.v
        switch x.t:
            case "get":
                return (state[idOf(x.node, ctx.owner)] or {})[x.prop]
            case "var":
                return vars[x.name]
            case "sig":
                return ctx.sig
            case "math":
                js(r"""{ const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)); return x.op === '+' ? a + b : x.op === '-' ? a - b : x.op === '*' ? a * b : x.op === '/' ? (b ? a / b : 0) : x.op === '%' ? (b ? a % b : 0) : Math.pow(a, b); }""")
            case "join":
                return txt(ev(x.a, ctx)) + txt(ev(x.b, ctx))
            case "rand":
                js(r"""{ const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)), lo = Math.min(a, b), hi = Math.max(a, b); return Math.floor(lo + Math.random() * (hi - lo + 1)); }""")
            case "round":
                return Math.round(num(ev(x.a, ctx)))
            case "cmp":
                js(r"""{ const a = ev(x.a, ctx), b = ev(x.b, ctx); const bl = (v) => typeof v === 'boolean' || (typeof v === 'string' && /^(true|false)$/i.test(v.trim())); const eq = bl(a) || bl(b) ? bool(a) === bool(b) : txt(a) === txt(b) || (isFinite(parseFloat(a)) && isFinite(parseFloat(b)) && num(a) === num(b)); return x.op === '=' ? eq : x.op === '<' ? num(a) < num(b) : x.op === '>' ? num(a) > num(b) : x.op === '<=' ? num(a) <= num(b) : x.op === '>=' ? num(a) >= num(b) : !eq; }""")
            case "logic":
                return (bool(ev(x.a, ctx)) and bool(ev(x.b, ctx))) if (x.op == "and") else (bool(ev(x.a, ctx)) or bool(ev(x.b, ctx)))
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
                js(r"""{ const v = ev(x.a, ctx); return x.part === 'scale' ? (isOfs(v) ? Math.round(v.s * 10000) / 100 : 0) : isOfs(v) ? v.o : num(v); }""")
            case "keyp":
                # Sensing
                return not (not keys[normKey(txt(ev(x.a, ctx)))])
            case "mdown":
                return mouse.down
            case "mousex":
                return Math.round(mouse.x)
            case "mousey":
                return Math.round(mouse.y)
            case "isvis":
                js(r"""{ const id = idOf(x.node, ctx.owner), e = els[id]; return (state[id] || {}).visible !== false && !!e && e.offsetParent !== null; }""")
            case "dist":
                js(r"""{ const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b) return 0; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return Math.round(Math.hypot(p.left + p.width / 2 - q.left - q.width / 2, p.top + p.height / 2 - q.top - q.height / 2)); }""")
            case "touch":
                js(r"""{ const a = els[idOf(x.node, ctx.owner)], b = els[idOf(x.node2, ctx.owner)]; if (!a || !b || a === b) return false; const p = a.getBoundingClientRect(), q = b.getBoundingClientRect(); return p.left < q.right && p.right > q.left && p.top < q.bottom && p.bottom > q.top; }""")
            case "scrw":
                return Math.round(root.clientWidth)
            case "scrh":
                return Math.round(root.clientHeight)
            case "lget":
                # Lists (a list lives in a variable)
                js(r"""{ const l = vars[x.name]; return Array.isArray(l) ? (l[Math.floor(num(ev(x.i, ctx))) - 1] == null ? '' : l[Math.floor(num(ev(x.i, ctx))) - 1]) : ''; }""")
            case "llen":
                return vars[x.name].length if Array.isArray(vars[x.name]) else 0
            case "lhas":
                js(r"""{ const l = vars[x.name], v = ev(x.v, ctx); return Array.isArray(l) && l.some((i) => txt(i) === txt(v)); }""")
            case "len":
                return txt(ev(x.a, ctx)).length
            case "pyval":
                # Suave (the Radii Office language) running inside the app
                return rpSync(txt(x.code))
            case "pycall":
                js(r"""{ const fn = String(x.fn || '').trim(); let a = ev(x.a, ctx); if (typeof a === 'string' && /^\s*-?\d+(\.\d+)?\s*$/.test(a)) a = parseFloat(a); return rpSync(null, fn, [a]); }""")
            case "suaveval":
                return suaveEval(txt(x.code))
            case "suavecall":
                js(r"""{ const fn = String(x.fn || '').trim(); if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(fn)) return ''; let a = ev(x.a, ctx); if (typeof a === 'string' && /^\s*-?\d+(\.\d+)?\s*$/.test(a)) a = parseFloat(a); return suaveEval(fn + '(' + (typeof a === 'number' ? (isFinite(a) ? String(a) : '0') : typeof a === 'boolean' ? String(a) : JSON.stringify(txt(a))) + ')'); }""")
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
        if (prop == "running") and (NODES[id].type == "timer"):
            timerSet(id)
    def timerSet(id):
        clearInterval(timers[id])
        del timers[id]
        p = state[id]
        if p.running:
            @arrow
            def _cbwlg8_222():
                if not alive:
                    return
                emit(id, "tick")
                if p.repeat == False:
                    p.running = False
                    timerSet(id)
            timers[id] = setInterval(_cbwlg8_222, Math.max(20, num(p.interval) or 1000))
    def beep(f):
        try:
            const A = window.AudioContext or window.webkitAudioContext
            const a = new A()
            const o = a.createOscillator()
            const g = a.createGain()
            o.frequency.value = num(f) or 440
            g.gain.value = 0.08
            o.connect(g)
            g.connect(a.destination)
            o.start()
            @arrow
            def _cbwlg8_223():
                o.stop()
                a.close()
            setTimeout(_cbwlg8_223, 180)
        except Exception as e:
            pass
    async def run(blocks, ctx):
        for b in blocks:
            if (not alive) or ctx.halt:
                return
            switch b.t:
                case "set":
                    js(r"""{ const id = idOf(b.node, ctx.owner); if (b.prop === 'position' || b.prop === 'size') setGeo(id, b.prop, ev(b.v, ctx), ev(b.v2, ctx)); else setProp(id, b.prop, ev(b.v, ctx)); break; }""")
                case "change":
                    js(r"""{ const id = idOf(b.node, ctx.owner); setProp(id, b.prop, num((state[id] || {})[b.prop]) + num(ev(b.v, ctx))); break; }""")
                case "show":
                    setProp(idOf(b.node, ctx.owner), "visible", b.on != False)
                    break
                case "call":
                    js(r"""{ const id = idOf(b.node, ctx.owner), n = NODES[id]; if (!n) break; if (b.method === 'start') setProp(id, 'running', true); else if (b.method === 'stop') setProp(id, 'running', false); else if (b.method === 'clear') setProp(id, 'value', ''); else if (b.method === 'focus' && els[id]) els[id].focus(); else if (b.method === 'click') emit(id, 'clicked'); break; }""")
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
                    js(r"""{ const n = Math.min(10000, Math.max(0, Math.floor(num(ev(b.v, ctx))))); for (let i = 0; i < n && alive && !ctx.halt; i++) { await run(b.body || [], ctx); await sleep(0); } break; }""")
                case "forever":
                    while alive and (not ctx.halt):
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
                    js(r"""{ const m = txt(ev(b.v, ctx)); if (opt.say) opt.say(m); else alert(m); break; }""")
                case "beep":
                    beep(ev(b.v, ctx))
                    break
                case "suavecode":
                    js(r"""{ const r = suaveEval(txt(b.code), true); if (r && typeof r.then === 'function') await r; break; }""")
                case "pycode":
                    await rpRun(txt(b.code))
                    break
                case "until":
                    while (alive and (not ctx.halt)) and (not bool(ev(b.cond, ctx))):
                        await run(b.body or [], ctx)
                        await sleep(16)
                    break
                case "waituntil":
                    while (alive and (not ctx.halt)) and (not bool(ev(b.cond, ctx))):
                        await sleep(30)
                    break
                case "stopall":
                    alive = False
                    rpStop()
                    unhook.forEach(lambda f: f())
                    Object.keys(timers).forEach(lambda k: clearInterval(timers[k]))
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
                    js(r"""{ const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l.splice(i, 1); varChanged(); break; }""")
                case "lset":
                    js(r"""{ const l = listOf(b.name), i = Math.floor(num(ev(b.i, ctx))) - 1; if (i >= 0 && i < l.length) l[i] = ev(b.v, ctx); varChanged(); break; }""")
    def fire(pred, sig):
        @arrow
        def _cbwlg8_224(st):
            h = st.blocks[0]
            if pred(h, st):
                run(st.blocks.slice(1), {"owner": st.owner, "sig": sig}).catch(lambda e: opt.error and opt.error(e))
        stacks.forEach(_cbwlg8_224)
    def emit(id, event, val):
        if opt.design:
            return
        codeFire(id, event, val)
        fire(lambda h, st: ((h.t == "when") and (idOf(h.node, st.owner) == id)) and (h.event == event), val)
    def emitSignal(name, val):
        if rpSig[name] and alive:
            rpSig[name].slice().forEach(lambda f: callRp(f, [val]))
        fire(lambda h: (h.t == "recv") and (txt(h.name) == name), val)
    # variable watchers (the little boxes on the stage)
    watchEl = {}
    def watchers():
        @arrow
        def _cbwlg8_225(k):
            if not P.watch[k]:
                return
            if not watchEl[k]:
                const w = mk("div", "rt-watch")
                w.style.top = (6 + (Object.keys(watchEl).length * 30)) + "px"
                root.appendChild(w)
                watchEl[k] = w
            watchEl[k].textContent = (k + ": ") + txt(vars[k])
        Object.keys(P.watch or {}).forEach(_cbwlg8_225)
    @arrow
    def _cbwlg8_226():
        watchers()
        if opt.onVar:
            opt.onVar(vars)
    varChanged = _cbwlg8_226
    # ---------- Suave inside the app: SuaveScript nodes run at the start, and the Suave blocks run or ask for a value. Suave code can use node_get, node_set, app_emit, app_say, var_get and var_set. ----------
    usesSuave = (not opt.design) and P.nodes.some(lambda n: (n.type == "suave") or (JSON.stringify(n.script or []).indexOf("\"t\":\"suave") >= 0))
    SV = None
    PRELUDE = "use std.js\nlet _o = js.global(\"OmiApp\")\nfn node_get(name, prop) { js.call(_o, \"get\", name, prop) }\nfn node_set(name, prop, value) { js.call(_o, \"set\", name, prop, value); none }\nfn app_emit(name, value = none) { js.call(_o, \"emit\", name, value); none }\nfn app_say(text) { js.call(_o, \"say\", \"{text}\"); none }\nfn var_get(name) { js.call(_o, \"getvar\", name) }\nfn var_set(name, value) { js.call(_o, \"setvar\", name, value); none }\n"
    def loadSuave():
        if window.Suave and window.Suave.Suave:
            return Promise.resolve(window.Suave)
        if window.__omiSuave:
            return window.__omiSuave
        js(r"""return (window.__omiSuave = new Promise((ok, no) => { const s = document.createElement('script'); s.src = opt.suaveUrl || window.OMI_SUAVE_URL || 'https://radii-office.com/omicron/apps/suave.js'; s.onload = () => (window.Suave ? ok(window.Suave) : no(new Error('Suave did not start'))); s.onerror = () => no(new Error('Suave could not be loaded. Check your connection.')); document.head.appendChild(s); }));""")
    @arrow
    def _cbwlg8_227(k):
        n = P.nodes.find(lambda x: x.id == k) or P.nodes.find(lambda x: x.name == k)
        return n.id if n else None
    idByName = _cbwlg8_227
    def startSuave():
        @arrow
        def _cbwlg8_228(api):
            S = new api.Suave()
            SV = {"api": api, "S": S}
            @arrow
            def _cbwlg8_229(n, p):
                id = idByName(n)
                return ("" if ((state[id] or {})[p] == None) else state[id][p]) if id else ""
            @arrow
            def _cbwlg8_230(n, p, v):
                id = idByName(n)
                if not id:
                    raise new Error("There is no node called " + n)
                setProp(id, p, v)
                return None
            @arrow
            def _cbwlg8_231(name, v):
                emitSignal(String(name), v)
                return None
            @arrow
            def _cbwlg8_232(t):
                if opt.say:
                    opt.say(String(t))
                else:
                    alert(String(t))
                return None
            @arrow
            def _cbwlg8_233(n, v):
                vars[n] = v
                varChanged()
                return None
            window.OmiApp = {"get": _cbwlg8_229, "set": _cbwlg8_230, "emit": _cbwlg8_231, "say": _cbwlg8_232, "getvar": lambda n: "" if (vars[n] == None) else vars[n], "setvar": _cbwlg8_233}
            chain = Promise.resolve(S.run(PRELUDE, "omicron-prelude"))
            @arrow
            def _cbwlg8_234(n):
                chain = chain.then(lambda: S.run(String((state[n.id] or {}).code or ""), n.name or "SuaveScript"))
            P.nodes.filter(lambda n: n.type == "suave").forEach(_cbwlg8_234)
            return chain
        return loadSuave().then(_cbwlg8_228)
    def suaveEval(src, wantPromise):
        if not SV:
            return ""
        try:
            const r = SV.S.run(src, "<block>")
            if r and ((typeof(r.then)) == "function"):
                return r if wantPromise else ""
            if r == None:
                return ""
            return r if ((((typeof(r)) == "number") or ((typeof(r)) == "string")) or ((typeof(r)) == "boolean")) else SV.api.rt.show(r)
        except Exception as e:
            if opt.error:
                opt.error(new Error(SV.api.formatError(e, src, False) if SV.api.formatError else String((e and e.message) or e)))
            return ""
    # ---------- Ripple, the Python-like language, running inside the app ----------
    # Code units (project.code) run when the app starts. Every node is an object in the code, named like the node (Title, Button1...). Events are wired by name (def Button1_clicked():) or with Button1.on("clicked", fn).
    units = P.code.filter(lambda u: u and regex("^[ \\t]*[^#\\s]", "m").test(String(u.code or ""))) if ((not opt.design) and Array.isArray(P.code)) else []
    usesRipple = (units.length > 0) and ((typeof(OmiRipple)) == "function")
    blockCode = ((not opt.design) and ((typeof(OmiRipple)) == "function")) and (JSON.stringify(P.nodes.map(lambda n: n.script or [])).indexOf("\"t\":\"py") >= 0)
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
    @arrow
    def _cbwlg8_235(name):
        s = String(name or "Node").replace(regex("[^A-Za-z0-9_]", "g"), "_")
        if regex("^[0-9]", "").test(s):
            s = "_" + s
        if PYKW.includes(s):
            s += "_"
        return s
    ident = _cbwlg8_235
    @arrow
    def _cbwlg8_236(a, b):
        d = []
        cfor let i = 0; i <= a.length; i += 1:
            d[i] = [i]
        cfor let j = 1; j <= b.length; j += 1:
            d[0][j] = j
        cfor let i = 1; i <= a.length; i += 1:
            cfor let j = 1; j <= b.length; j += 1:
                d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (0 if (a[i - 1] == b[j - 1]) else 1))
        return d[a.length][b.length]
    lev = _cbwlg8_236
    @arrow
    def _cbwlg8_237(w, list):
        best = None
        bd = 99
        @arrow
        def _cbwlg8_238(x):
            d = lev(w.toLowerCase(), x.toLowerCase())
            if d < bd:
                bd = d
                best = x
        list.forEach(_cbwlg8_238)
        return ((". Did you mean '" + best) + "'?") if (best and (bd <= Math.max(2, Math.floor(w.length / 3)))) else ""
    didYouMean = _cbwlg8_237
    plain = lambda v: RP.str(v) if (((v is not null) and ((typeof(v)) == "object")) and (not Array.isArray(v))) else ("" if (v == undefined) else v)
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
            b.onclick = lambda: b.remove()
            document.body.appendChild(b)
        b.textContent = info.text + "\n\n(click to close)"
    @arrow
    def _cbwlg8_239(i):
        if not i:
            return
        if opt.fault:
            opt.fault(i)
        elif opt.error:
            opt.error(new Error(i.text))
        else:
            faultBox(i)
    faultInfo = _cbwlg8_239
    @arrow
    def _cbwlg8_240(e):
        if not IP2:
            return
        faultInfo(IP2.formatError(e))
    reportRp = _cbwlg8_240
    @arrow
    def _cbwlg8_241(f):
        g = f.fn if (f instanceof RP.Bound) else f
        ps = g.params or []
        return 99 if ps.some(lambda p: p.star == "*") else Math.max(0, ps.filter(lambda p: (not p.star) and (not p.kwonly)).length - (1 if (f instanceof RP.Bound) else 0))
    argCount = _cbwlg8_241
    @arrow
    def _cbwlg8_242(f, args):
        if (not IP2) or (not alive):
            return
        IP2.fire(f, args.slice(0, argCount(f)))
    callRp = _cbwlg8_242
    def codeFire(id, event, val):
        l = rpH[(id + ":") + event]
        if l and alive:
            l.slice().forEach(lambda f: callRp(f, [] if ((event == "clicked") or (event == "tick")) else [val]))
    def addHandler(id, event, f):
        if not EVENTS.includes(event):
            raise RP.err("ValueError", ((((("'" + event) + "' is not an event") + didYouMean(event, EVENTS)) + " (events: ") + EVENTS.join(", ")) + ")")
        if not ((f instanceof RP.PyFunc) or (f instanceof RP.Bound)):
            raise RP.err("TypeError", "on() needs a function")
        js(r"""(rpH[id + ':' + event] = rpH[id + ':' + event] || []).push(f);""")
    @arrow
    def _cbwlg8_243(b):
        i = 1
        n = b
        while P.nodes.some(lambda x: x.name == n):
            i += 1
            n = b + i
        return n
    uniqueNm = _cbwlg8_243
    def kidsHosts(id):
        return kids(id).map(lambda k: nodeHost(k.id))
    def propNames(id):
        return Object.keys(state[id] or {}).filter(lambda k: not HIDDEN[k]).concat(["x", "y", "width", "height"])
    def geoGet(id, k):
        p = state[id]
        e = els[id]
        if k == "x":
            return (p.pos.xo or 0) if p.pos else (e.offsetLeft if e else 0)
        if k == "y":
            return (p.pos.yo or 0) if p.pos else (e.offsetTop if e else 0)
        if k == "width":
            return (p.dim.xo or 0) if p.dim else (e.offsetWidth if e else 0)
        return (p.dim.yo or 0) if p.dim else (e.offsetHeight if e else 0)
    def geoSet(id, k, v):
        p = state[id]
        e = els[id]
        x = num(v)
        if (k == "x") or (k == "y"):
            p.pos = p.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
            p.pos["xo" if (k == "x") else "yo"] = x
            if not p.anchor:
                p.anchor = {"x": 0, "y": 0}
        else:
            p.dim = p.dim or {"xs": 0, "xo": e.offsetWidth if e else 100, "ys": 0, "yo": e.offsetHeight if e else 40}
            p.dim["xo" if (k == "width") else "yo"] = x
        paint(id)
    def nodeHost(id):
        if rpHost[id]:
            return rpHost[id]
        n = NODES[id]
        S = lambda: state[id]
        fnm = lambda name, f: RP.fn(name, f)
        @arrow
        def _cbwlg8_244():
            emit(id, "clicked")
            return None
        @arrow
        def _cbwlg8_245():
            if els[id] and els[id].focus:
                els[id].focus()
            return None
        @arrow
        def _cbwlg8_246():
            setProp(id, "value", "")
            return None
        @arrow
        def _cbwlg8_247():
            setProp(id, "running", True)
            return None
        @arrow
        def _cbwlg8_248():
            setProp(id, "running", False)
            return None
        @arrow
        def _cbwlg8_249():
            setProp(id, "visible", True)
            return None
        @arrow
        def _cbwlg8_250():
            setProp(id, "visible", False)
            return None
        @arrow
        def _cbwlg8_251(a):
            geoSet(id, "x", a[0])
            geoSet(id, "y", a[1])
            return None
        @arrow
        def _cbwlg8_252(a):
            geoSet(id, "width", a[0])
            geoSet(id, "height", a[1])
            return None
        @arrow
        def _cbwlg8_253(a):
            if a.length > 1:
                addHandler(id, a[0], a[1])
                return None
            @arrow
            def _cbwlg8_254(b):
                addHandler(id, a[0], b[0])
                return b[0]
            return RP.fn("on-decorator", _cbwlg8_254)
        @arrow
        def _cbwlg8_255():
            removeNode(id)
            return None
        @arrow
        def _cbwlg8_256(a):
            m = P.nodes.find(lambda x: (x.name == a[0]) and (not MOD[x.type]))
            return nodeHost(m.id) if m else None
        meth = {"click": fnm("click", _cbwlg8_244), "focus": fnm("focus", _cbwlg8_245), "clear": fnm("clear", _cbwlg8_246), "start": fnm("start", _cbwlg8_247), "stop": fnm("stop", _cbwlg8_248), "show": fnm("show", _cbwlg8_249), "hide": fnm("hide", _cbwlg8_250), "move": fnm("move", _cbwlg8_251), "resize": fnm("resize", _cbwlg8_252), "on": fnm("on", _cbwlg8_253), "remove": fnm("remove", _cbwlg8_255), "add": fnm("add", lambda a, k: createNode(String(a[0]), id, k)), "find": fnm("find", _cbwlg8_256)}
        @arrow
        def _cbwlg8_257(k):
            if meth[k]:
                return meth[k]
            if k == "name":
                return n.name
            if k == "type":
                return n.type
            if k == "parent":
                return nodeHost(n.parent) if (n.parent and NODES[n.parent]) else None
            if k == "children":
                return kidsHosts(id)
            if (((k == "x") or (k == "y")) or (k == "width")) or (k == "height"):
                return geoGet(id, k)
            if (not HIDDEN[k]) and Object.prototype.hasOwnProperty.call(S(), k):
                const v = S()[k]
                return v.o if isOfs(v) else (None if (v == undefined) else v)
            raise RP.err("AttributeError", (((((("'" + n.name) + "' (a ") + n.type) + ") has no property '") + k) + "'") + didYouMean(k, propNames(id).concat(Object.keys(meth))))
        @arrow
        def _cbwlg8_258(k, v):
            if (((k == "x") or (k == "y")) or (k == "width")) or (k == "height"):
                geoSet(id, k, v)
                return
            if ((((k == "name") or (k == "type")) or (k == "parent")) or (k == "children")) or meth[k]:
                raise RP.err("AttributeError", ("'" + k) + "' cannot be changed this way")
            if (not HIDDEN[k]) and ((((Object.prototype.hasOwnProperty.call(S(), k) or (k == "visible")) or (k == "enabled")) or (k == "opacity")) or (k == "rot")):
                setProp(id, k, None if (v == undefined) else v)
                return
            raise RP.err("AttributeError", (((((("'" + n.name) + "' (a ") + n.type) + ") has no property '") + k) + "'") + didYouMean(k, propNames(id)))
        h = RP.host({"type": n.type, "repr": lambda: ((("<" + n.type) + " ") + n.name) + ">", "keys": lambda: Object.keys(meth).concat(propNames(id), ["name", "type", "parent", "children"]), "get": _cbwlg8_257, "set": _cbwlg8_258})
        js(r"""return (rpHost[id] = h);""")
    def regIdent(n):
        s = ident(n.name)
        i = 1
        while rpName[s] and (rpName[s] != n.id):
            i += 1
            s = (ident(n.name) + "_") + i
        rpName[s] = n.id
        IP2.setGlobal(s, nodeHost(n.id))
        return s
    def createNode(type, parentId, props):
        T = (P.defaults or {})[String(type).toLowerCase()]
        if not T:
            raise RP.err("ValueError", (("unknown component type '" + type) + "'. Try: ") + Object.keys(P.defaults or {}).filter(lambda k: not MOD[k]).join(", "))
        pid = parentId if (parentId and NODES[parentId]) else ROOT.id
        props = Object.assign({}, props) if props else {}
        nm = String(props.name) if props.name else uniqueNm(String(type)[0].toUpperCase() + String(type).slice(1).toLowerCase())
        del props.name
        geo = {}
        @arrow
        def _cbwlg8_259(k):
            if props[k] != undefined:
                geo[k] = props[k]
                del props[k]
        ["x", "y", "width", "height"].forEach(_cbwlg8_259)
        @arrow
        def _cbwlg8_260(k):
            props[k] = RP.toJs(props[k])
        Object.keys(props).forEach(_cbwlg8_260)
        js(r"""const n = { id: 'r' + (++dynN), type: String(type).toLowerCase(), name: nm, parent: pid, props: Object.assign(JSON.parse(JSON.stringify(T)), props), script: [] };""")
        declare n
        P.nodes.push(n)
        NODES[n.id] = n
        state[n.id] = JSON.parse(JSON.stringify(n.props))
        buildTree(n, els[pid])
        paint(pid)
        Object.keys(geo).forEach(lambda k: geoSet(n.id, k, geo[k]))
        regIdent(n)
        return nodeHost(n.id)
    def removeNode(id):
        gone = new Set([id])
        more = True
        while more:
            more = False
            @arrow
            def _cbwlg8_261(n):
                if (not gone.has(n.id)) and gone.has(n.parent):
                    gone.add(n.id)
                    more = True
            P.nodes.forEach(_cbwlg8_261)
        @arrow
        def _cbwlg8_262(g):
            if els[g] and els[g].parentNode:
                els[g].remove()
            @arrow
            def _cbwlg8_263(k):
                if rpName[k] == g:
                    del rpName[k]
                    if IP2:
                        del IP2.G.v[k]
            Object.keys(rpName).forEach(_cbwlg8_263)
            del els[g]
            del rpHost[g]
            @arrow
            def _cbwlg8_264(k):
                if k.indexOf(g + ":") == 0:
                    del rpH[k]
            Object.keys(rpH).forEach(_cbwlg8_264)
            del NODES[g]
            del state[g]
        gone.forEach(_cbwlg8_262)
        P.nodes = P.nodes.filter(lambda n: not gone.has(n.id))
    storeKey = lambda k: (("omiapp:" + (P.name or "app")) + ":") + k
    @arrow
    def _cbwlg8_268(stop):
        @arrow
        def _cbwlg8_270(k):
            @arrow
            def _cbwlg8_271():
                stop()
                return None
            return RP.fn("cancel", _cbwlg8_271) if (k == "cancel") else undefined
        return RP.host({"type": "Timer", "get": _cbwlg8_270})
    timerHost = _cbwlg8_268
    @arrow
    def _cbwlg8_287(method):
        @arrow
        def _cbwlg8_288(a, k):
            url = String(a[0])
            if (not regex("^https:\\/\\/", "i").test(url)) and (not regex("^http:\\/\\/(localhost|127\\.0\\.0\\.1)", "i").test(url)):
                raise RP.err("ValueError", "http only talks to https:// addresses")
            init = {"method": method.toUpperCase(), "credentials": "omit", "referrerPolicy": "no-referrer", "headers": {}}
            hd = RP.kwGet(k, "headers", None)
            if hd:
                Object.assign(init.headers, RP.toJs(hd))
            js_ = RP.kwGet(k, "json", undefined)
            dt = a[1] if (a.length > 1) else RP.kwGet(k, "data", undefined)
            if js_ != undefined:
                init.body = JSON.stringify(RP.toJs(js_))
                init.headers["Content-Type"] = "application/json"
            elif dt != undefined:
                init.body = dt if ((typeof(dt)) == "string") else JSON.stringify(RP.toJs(dt))
            ac = new AbortController()
            to = setTimeout(lambda: ac.abort(), 20000)
            init.signal = ac.signal
            @arrow
            def _cbwlg8_295(r):
                @arrow
                def _cbwlg8_296(t):
                    clearTimeout(to)
                    @arrow
                    def _cbwlg8_299(n):
                        @arrow
                        def _cbwlg8_300():
                            try:
                                return RP.fromJs(JSON.parse(t))
                            except Exception as e:
                                raise RP.err("ValueError", "the answer is not JSON")
                        @arrow
                        def _cbwlg8_301():
                            try:
                                return RP.fromJs(JSON.parse(t))
                            except Exception as e:
                                raise RP.err("ValueError", "the answer is not JSON")
                        return {"status": r.status, "ok": r.ok, "text": t, "url": r.url, "json": RP.fn("json", _cbwlg8_301)}[n]
                    return RP.host({"type": "Response", "repr": lambda: ("<Response " + r.status) + ">", "get": _cbwlg8_299})
                return r.text().then(_cbwlg8_296)
            @arrow
            def _cbwlg8_302(e):
                clearTimeout(to)
                raise RP.err("OSError", ("could not reach " + url) + (" (it took too long)" if (e and (e.name == "AbortError")) else ""))
            return fetch(url, init).then(_cbwlg8_295, _cbwlg8_302)
        return RP.fn(method, _cbwlg8_288)
    httpFetch = _cbwlg8_287
    def startRipple():
        RP = OmiRipple()
        mods = {}
        @arrow
        def _cbwlg8_303(a):
            m = a.map(lambda x: RP.str(x)).join(" ")
            if opt.say:
                opt.say(m)
            else:
                alert(m)
            return None
        sayFn = RP.fn("say", _cbwlg8_303)
        @arrow
        def _cbwlg8_304(t, kind):
            if opt.print:
                opt.print(t, kind or "out")
            else:
                console.log(t.replace(regex("\\n$", ""), ""))
        @arrow
        def _cbwlg8_305(o, u):
            o[String(u.name or "unit").replace(regex("\\.(py|rpl)$", ""), "")] = u.code
            return o
        IP2 = new RP.Interp({"out": _cbwlg8_304, "error": faultInfo, "ask": lambda p: opt.ask(p) if opt.ask else Promise.resolve((window.prompt(p) or "") if window.prompt else ""), "units": units.slice(1).reduce(_cbwlg8_305, {}), "modules": mods, "onPause": opt.onPause})
        # names the code can use anywhere
        @arrow
        def _cbwlg8_306(k, v):
            vars[k] = v
            varChanged()
        @arrow
        def _cbwlg8_307(k, v):
            vars[k] = v
            varChanged()
        varsHost = RP.host({"type": "vars", "repr": lambda: RP.str(RP.fromJs(vars)), "get": lambda k: RP.fn("keys", lambda: Object.keys(vars)) if (k == "keys") else (None if (vars[k] == undefined) else vars[k]), "set": _cbwlg8_306, "item": lambda k: None if (vars[k] == undefined) else vars[k], "setItem": _cbwlg8_307, "has": lambda k: k in vars, "iter": lambda: Object.keys(vars), "len": lambda: Object.keys(vars).length})
        @arrow
        def _cbwlg8_316(k):
            @arrow
            def _cbwlg8_317(a):
                try:
                    const s = localStorage.getItem(storeKey(a[0]))
                    return (a[1] if (a.length > 1) else None) if (s is null) else RP.fromJs(JSON.parse(s))
                except Exception as e:
                    return a[1] if (a.length > 1) else None
            @arrow
            def _cbwlg8_318(a):
                try:
                    localStorage.setItem(storeKey(a[0]), JSON.stringify(RP.toJs(a[1])))
                except Exception as e:
                    raise RP.err("OSError", "could not save (the storage is full or blocked)")
                return None
            @arrow
            def _cbwlg8_319(a):
                try:
                    localStorage.removeItem(storeKey(a[0]))
                except Exception as e:
                    pass
                return None
            @arrow
            def _cbwlg8_320():
                o = []
                p = storeKey("")
                try:
                    cfor let i = 0; i < localStorage.length; i += 1:
                        const k = localStorage.key(i)
                        if k.indexOf(p) == 0:
                            o.push(k.slice(p.length))
                except Exception as e:
                    pass
                return o
            @arrow
            def _cbwlg8_321(a):
                try:
                    const s = localStorage.getItem(storeKey(a[0]))
                    return (a[1] if (a.length > 1) else None) if (s is null) else RP.fromJs(JSON.parse(s))
                except Exception as e:
                    return a[1] if (a.length > 1) else None
            @arrow
            def _cbwlg8_322(a):
                try:
                    localStorage.setItem(storeKey(a[0]), JSON.stringify(RP.toJs(a[1])))
                except Exception as e:
                    raise RP.err("OSError", "could not save (the storage is full or blocked)")
                return None
            @arrow
            def _cbwlg8_323(a):
                try:
                    localStorage.removeItem(storeKey(a[0]))
                except Exception as e:
                    pass
                return None
            @arrow
            def _cbwlg8_324():
                o = []
                p = storeKey("")
                try:
                    cfor let i = 0; i < localStorage.length; i += 1:
                        const k = localStorage.key(i)
                        if k.indexOf(p) == 0:
                            o.push(k.slice(p.length))
                except Exception as e:
                    pass
                return o
            return {"get": RP.fn("get", _cbwlg8_321), "set": RP.fn("set", _cbwlg8_322), "delete": RP.fn("delete", _cbwlg8_323), "keys": RP.fn("keys", _cbwlg8_324)}[k]
        storage = RP.host({"type": "storage", "get": _cbwlg8_316})
        @arrow
        def _cbwlg8_325(a):
            f = a[1]
            t = setTimeout(lambda: callRp(f, []), Math.max(0, num(a[0])) * 1000)
            rpTimers.push(lambda: clearTimeout(t))
            return timerHost(lambda: clearTimeout(t))
        after = RP.fn("after", _cbwlg8_325)
        @arrow
        def _cbwlg8_326(a):
            f = a[1]
            t = setInterval(lambda: callRp(f, []), Math.max(0.02, num(a[0])) * 1000)
            rpTimers.push(lambda: clearInterval(t))
            return timerHost(lambda: clearInterval(t))
        every = RP.fn("every", _cbwlg8_326)
        @arrow
        def _cbwlg8_327(a):
            emitSignal(String(a[0]), a[1] if (a.length > 1) else None)
            return None
        emitFn = RP.fn("emit", _cbwlg8_327)
        @arrow
        def _cbwlg8_340(k):
            @arrow
            def _cbwlg8_341(a):
                beep(a[0] if a.length else 440)
                return None
            @arrow
            def _cbwlg8_342():
                rpStop()
                return None
            @arrow
            def _cbwlg8_343(a):
                @arrow
                def _cbwlg8_344(name, f):
                    js(r"""(rpSig[name] = rpSig[name] || []).push(f);""")
                reg = _cbwlg8_344
                if a.length > 1:
                    reg(String(a[0]), a[1])
                    return None
                @arrow
                def _cbwlg8_345(b):
                    reg(String(a[0]), b[0])
                    return b[0]
                return RP.fn("on-decorator", _cbwlg8_345)
            @arrow
            def _cbwlg8_346(a):
                m = P.nodes.find(lambda x: (x.name == a[0]) and (not MOD[x.type]))
                if not m:
                    raise RP.err("ValueError", (("there is no node called '" + a[0]) + "'") + didYouMean(String(a[0]), P.nodes.map(lambda x: x.name)))
                return nodeHost(m.id)
            @arrow
            def _cbwlg8_347(a):
                beep(a[0] if a.length else 440)
                return None
            @arrow
            def _cbwlg8_348():
                rpStop()
                return None
            @arrow
            def _cbwlg8_349(a):
                @arrow
                def _cbwlg8_350(name, f):
                    js(r"""(rpSig[name] = rpSig[name] || []).push(f);""")
                reg = _cbwlg8_350
                if a.length > 1:
                    reg(String(a[0]), a[1])
                    return None
                @arrow
                def _cbwlg8_351(b):
                    reg(String(a[0]), b[0])
                    return b[0]
                return RP.fn("on-decorator", _cbwlg8_351)
            @arrow
            def _cbwlg8_352(a):
                m = P.nodes.find(lambda x: (x.name == a[0]) and (not MOD[x.type]))
                if not m:
                    raise RP.err("ValueError", (("there is no node called '" + a[0]) + "'") + didYouMean(String(a[0]), P.nodes.map(lambda x: x.name)))
                return nodeHost(m.id)
            return {"say": sayFn, "emit": emitFn, "after": after, "every": every, "vars": varsHost, "storage": storage, "width": root.clientWidth, "height": root.clientHeight, "title": P.name or "", "beep": RP.fn("beep", _cbwlg8_347), "stop": RP.fn("stop", _cbwlg8_348), "on": RP.fn("on", _cbwlg8_349), "node": RP.fn("node", _cbwlg8_352), "nodes": P.nodes.filter(lambda x: not MOD[x.type]).map(lambda x: nodeHost(x.id)), "create": RP.fn("create", lambda a, k: createNode(String(a[0]), Object.keys(rpHost).find(lambda id: rpHost[id] == a[1]) if (a[1] and a[1].spec) else None, k))}[k]
        appH = RP.host({"type": "app", "repr": lambda: ("<app " + (P.name or "")) + ">", "keys": lambda: ["say", "emit", "on", "after", "every", "vars", "storage", "node", "nodes", "create", "width", "height", "title", "stop", "beep"], "get": _cbwlg8_340})
        IP2.setGlobal("app", appH)
        IP2.setGlobal("vars", varsHost)
        IP2.setGlobal("storage", storage)
        IP2.setGlobal("say", sayFn)
        IP2.setGlobal("emit", emitFn)
        IP2.setGlobal("after", after)
        IP2.setGlobal("every", every)
        mods.http = new RP.Module("http", {"get": httpFetch("get"), "post": httpFetch("post"), "put": httpFetch("put"), "delete": httpFetch("delete")})
        IP2.setGlobal("http", mods.http)
        P.nodes.filter(lambda n: not MOD[n.type]).forEach(lambda n: regIdent(n))
        if opt.debug:
            IP2.setBreakpoints(opt.debug.breakpoints or [])
        first = units[0]
        file = String(first.name or "main").replace(regex("\\.(py|rpl)$", ""), "")
        @arrow
        def _cbwlg8_353():
            # wire the handlers named like their node: def Button1_clicked(): ..., def on_key(key): ..., def on_signal_go(value): ...
            @arrow
            def _cbwlg8_354(k, v):
                if not (v instanceof RP.PyFunc):
                    return
                let m
                js(r"""if ((m = /^(.+)_(clicked|changed|submitted|toggled|tick)$/.exec(k)) && rpName[m[1]]) addHandler(rpName[m[1]], m[2], v);
        else if (k === 'on_key') rpKey.push(v); else if ((m = /^on_signal_(.+)$/.exec(k))) (rpSig[m[1]] = rpSig[m[1]] || []).push(v);""")
            IP2.eachGlobal(_cbwlg8_354)
        return IP2.runUnit(first.code, file).then(_cbwlg8_353)
    def rpStop():
        if IP2:
            IP2.stop()
        rpTimers.forEach(lambda f: f())
        rpTimers.length = 0
    @arrow
    def _cbwlg8_355(src):
        if not IP2:
            return Promise.resolve()
        @arrow
        def _cbwlg8_356():
            pass
        return IP2.evalLine(src).then(_cbwlg8_356, lambda e: reportRp(e))
    rpRun = _cbwlg8_355
    def rpSync(src, fnName, args):
        if not IP2:
            return ""
        try:
            return plain(IP2.evalSync(src, fnName, args))
        except Exception as e:
            reportRp(e)
            return ""
    @arrow
    def _cbwlg8_357():
        RP = OmiRipple()
        @arrow
        def _cbwlg8_358(t, k):
            if opt.print:
                opt.print(t, k or "out")
            else:
                console.log(t.replace(regex("\\n$", ""), ""))
        IP2 = new RP.Interp({"out": _cbwlg8_358, "error": faultInfo})
        P.nodes.filter(lambda n: not MOD[n.type]).forEach(lambda n: regIdent(n))
    startBlockCode = _cbwlg8_357
    # ---------- go ----------
    root.textContent = ""
    if ROOT:
        buildTree(ROOT, root)
        needKd()
        watchers()
    if not opt.design:
        @arrow
        def _cbwlg8_359(e):
            r = root.getBoundingClientRect()
            mouse.x = e.clientX - r.left
            mouse.y = e.clientY - r.top
        const rel = _cbwlg8_359
        @arrow
        def _cbwlg8_360(e):
            k = e.key.toLowerCase()
            if not keys[k]:
                keys[k] = True
                fire(lambda h: (h.t == "whenkey") and (normKey(txt(h.key)) == k), k)
                rpKey.forEach(lambda f: callRp(f, [e.key]))
        hook(document, "keydown", _cbwlg8_360)
        @arrow
        def _cbwlg8_361(e):
            keys[e.key.toLowerCase()] = False
        hook(document, "keyup", _cbwlg8_361)
        hook(document, "pointermove", rel)
        @arrow
        def _cbwlg8_362(e):
            rel(e)
            mouse.down = True
        hook(document, "pointerdown", _cbwlg8_362)
        @arrow
        def _cbwlg8_363():
            mouse.down = False
        hook(document, "pointerup", _cbwlg8_363)
        let sw = root.clientWidth
        let sh = root.clientHeight
        @arrow
        def _cbwlg8_364():
            if (root.clientWidth != sw) or (root.clientHeight != sh):
                sw = root.clientWidth
                sh = root.clientHeight
                fire(lambda h: h.t == "whenscreen")
        const sized = _cbwlg8_364
        hook(window, "resize", sized)
        if window.ResizeObserver:
            const ro = new ResizeObserver(sized)
            ro.observe(root)
            unhook.push(lambda: ro.disconnect())
    @arrow
    def _cbwlg8_365():
        if not alive:
            return
        @arrow
        def _cbwlg8_366(n):
            if state[n.id].running:
                timerSet(n.id)
        P.nodes.filter(lambda n: n.type == "timer").forEach(_cbwlg8_366)
        fire(lambda h: h.t == "start")
    begin = _cbwlg8_365
    @arrow
    def _cbwlg8_367(e):
        if e and e.rpAbort:
            return
        if IP2 and IP2.formatError(e):
            reportRp(e)
        elif opt.error:
            opt.error(e)
        else:
            console.error(e)
    bootFail = _cbwlg8_367
    if not opt.design:
        let boot = Promise.resolve()
        if usesSuave:
            boot = boot.then(lambda: startSuave())
        if usesRipple:
            boot = boot.then(lambda: startRipple())
        elif blockCode:
            startBlockCode()
        @arrow
        def _cbwlg8_368(e):
            bootFail(e)
            begin()
        boot.then(begin, _cbwlg8_368)
    @arrow
    def _cbwlg8_369(owner, blocks):
        bl = blocks.slice(1) if (blocks[0] and ["start", "when", "recv"].includes(blocks[0].t)) else blocks
        run(bl, {"owner": owner, "sig": None}).catch(lambda e: opt.error and opt.error(e))
    runStack = _cbwlg8_369
    @arrow
    def _cbwlg8_370():
        alive = False
        rpStop()
        if window.OmiApp and SV:
            del window.OmiApp
        unhook.forEach(lambda f: f())
        Object.keys(timers).forEach(lambda k: clearInterval(timers[k]))
    return {"runStack": runStack, "stop": _cbwlg8_370, "vars": lambda: vars, "state": lambda: state, "els": els, "ripple": lambda: IP2, "rp": lambda: RP}
if (typeof(window)) != "undefined":
    window.OmiRT = RT
def _cbwlg8_371():
    js("'use strict'")
    # ---- 00-core.js ----
    # Omicron editor, part 1: helpers, icons, the registry of component and modifier types, and the project itself.
    # A project is { name, vars, watch, nodes: [ { id, type, name, parent, props, script: [ { x, y, blocks: [] } ] } ] }.
    # Components (frames, labels, buttons...) show up in the app. Modifiers (ListLayout, Padding...) are nodes too, but they only change the object they sit inside.
    # Suave (for SuaveScript nodes and the Suave blocks) is loaded on demand from next to this file when it is served as a plain script
    try:
        if ((not window.OMI_SUAVE_URL) and document.currentScript) and document.currentScript.src:
            window.OMI_SUAVE_URL = document.currentScript.src.replace(regex("[^\\/]*$", ""), "suave.js")
    except Exception as e:
        # inline bundle: the runtime falls back to the Radii Office address
        pass
    app = document.getElementById("app")
    $ = lambda id: document.getElementById(id)
    @arrow
    def _cbwlg8_372(t, c, h):
        const e = document.createElement(t)
        if c:
            e.className = c
        if h != None:
            e.innerHTML = h
        return e
    el = _cbwlg8_372
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    clone = lambda o: JSON.parse(JSON.stringify(o))
    DW = 1280
    DH = 720
    # the design canvas: always 16:9, whatever size the editor panels are
    # ---------- icons (all drawn with strokes, one family) ----------
    ICONS = {"undo": "<path d=\"M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3\"/>", "redo": "<path d=\"m15 14 5-5-5-5M20 9H10a6 6 0 0 0 0 12h3\"/>", "play": "<path d=\"M7 4.5v15l12-7.5z\"/>", "stop": "<rect x=\"6\" y=\"6\" width=\"12\" height=\"12\" rx=\"2\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "minus": "<path d=\"M5 12h14\"/>", "search": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5\"/>", "zoomin": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M11 8.5v5M8.5 11h5\"/>", "zoomout": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M8.5 11h5\"/>", "file": "<path d=\"M6 3h8l4 4v14H6z\"/><path d=\"M14 3v4h4\"/>", "folder": "<path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>", "save": "<path d=\"M5 4h11l3 3v13H5z\"/><path d=\"M8 4v5h7V4M8 20v-6h8v6\"/>", "download": "<path d=\"M12 4v11M7 11l5 5 5-5M5 20h14\"/>", "gear": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1\"/>", "help": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17h.01\"/>", "chevR": "<path d=\"m9 6 6 6-6 6\"/>", "chevD": "<path d=\"m6 9 6 6 6-6\"/>", "chevL": "<path d=\"m15 6-6 6 6 6\"/>", "chevU": "<path d=\"m6 15 6-6 6 6\"/>", "trash": "<path d=\"M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3\"/>", "fit": "<path d=\"M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5\"/>", "magnet": "<path d=\"M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3zM6 7h4M14 7h4\"/>", "copy": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2\"/>", "design": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"M9 20h6M12 16v4\"/>", "logic": "<rect x=\"4\" y=\"3\" width=\"10\" height=\"5\" rx=\"1.5\"/><rect x=\"8\" y=\"10\" width=\"12\" height=\"5\" rx=\"1.5\"/><rect x=\"4\" y=\"17\" width=\"9\" height=\"4\" rx=\"1.5\"/>", "explorer": "<circle cx=\"12\" cy=\"5.5\" r=\"2.5\"/><circle cx=\"6\" cy=\"17\" r=\"2.5\"/><circle cx=\"18\" cy=\"17\" r=\"2.5\"/><path d=\"M12 8v3M12 11H6v3.5M12 11h6v3.5\"/>", "props": "<path d=\"M4 7h9M17 7h3M4 17h3M11 17h9\"/><circle cx=\"15\" cy=\"7\" r=\"2\"/><circle cx=\"9\" cy=\"17\" r=\"2\"/>", "frame": "<rect x=\"4\" y=\"5\" width=\"16\" height=\"14\" rx=\"2.5\"/>", "label": "<path d=\"M5 6h14M12 6v13M9 19h6\"/>", "button": "<rect x=\"3\" y=\"8\" width=\"18\" height=\"9\" rx=\"4.5\"/><path d=\"M9 12.5h6\"/>", "image": "<rect x=\"3.5\" y=\"5\" width=\"17\" height=\"14\" rx=\"2.5\"/><circle cx=\"9\" cy=\"10\" r=\"1.6\"/><path d=\"m4 17 5-4 4 3 3-2 4 3\"/>", "input": "<rect x=\"3\" y=\"7\" width=\"18\" height=\"10\" rx=\"2\"/><path d=\"M8 10v4\"/>", "checkbox": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"3\"/><path d=\"m8.5 12.5 2.5 2.5 4.5-5\"/>", "slider": "<path d=\"M3 12h18\"/><circle cx=\"14\" cy=\"12\" r=\"3\"/>", "timer": "<circle cx=\"12\" cy=\"13\" r=\"7.5\"/><path d=\"M12 9v4.5l3 1.5M9.5 3h5\"/>", "scroll": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"2.5\"/><path d=\"M17 8v6\"/>", "screen": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"12\" rx=\"2\"/><path d=\"M9 20h6M12 16v4\"/>", "mlist": "<path d=\"M4 6h16M4 12h16M4 18h16\"/>", "mgrid": "<rect x=\"4\" y=\"4\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"13\" y=\"4\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"4\" y=\"13\" width=\"7\" height=\"7\" rx=\"1.2\"/><rect x=\"13\" y=\"13\" width=\"7\" height=\"7\" rx=\"1.2\"/>", "mpad": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"2\"/><rect x=\"8\" y=\"8\" width=\"8\" height=\"8\" rx=\"1\"/>", "maspect": "<path d=\"M3 7h18v10H3z\"/><path d=\"M7 11v2h2M17 13v-2h-2\"/>", "msize": "<path d=\"M4 5v14M20 5v14M7 12h10M10 9l-3 3 3 3M14 9l3 3-3 3\"/>", "mpos": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M12 3v4M12 17v4M3 12h4M17 12h4\"/>", "cUI": "<rect x=\"3.5\" y=\"3.5\" width=\"7.5\" height=\"9\" rx=\"1.5\"/><rect x=\"13\" y=\"3.5\" width=\"7.5\" height=\"5\" rx=\"1.5\"/><rect x=\"13\" y=\"11\" width=\"7.5\" height=\"9.5\" rx=\"1.5\"/><rect x=\"3.5\" y=\"15\" width=\"7.5\" height=\"5.5\" rx=\"1.5\"/>", "cLayout": "<rect x=\"3.5\" y=\"4\" width=\"17\" height=\"16\" rx=\"2\"/><path d=\"M3.5 10h17M10 10v10\"/>", "cMedia": "<rect x=\"3.5\" y=\"5\" width=\"17\" height=\"14\" rx=\"2.5\"/><path d=\"m10 9.5 5 2.5-5 2.5z\"/>", "cInput": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"M7.5 10v4M11 12h6\"/>", "cUtility": "<path d=\"M4 8l8-4 8 4v8l-8 4-8-4z\"/><path d=\"M4 8l8 4 8-4M12 12v8\"/>", "cModifiers": "<path d=\"M4 8h10M18 8h2M4 16h2M10 16h10\"/><circle cx=\"16\" cy=\"8\" r=\"2\"/><circle cx=\"8\" cy=\"16\" r=\"2\"/>", "cNavigation": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"m15.5 8.5-2 5-5 2 2-5z\"/>", "cGame": "<rect x=\"3\" y=\"8\" width=\"18\" height=\"9\" rx=\"4.5\"/><path d=\"M8 10.5v4M6 12.5h4M16 12h.01M18 13.5h.01\"/>", "cExtensions": "<path d=\"M9 4h4v3a2 2 0 1 1 0 4h-4v3a2 2 0 1 0 0 4H5V4z\"/><path d=\"M13 11h6v9h-6\"/>", "Events": "<path d=\"M13 3 5 13h6l-1 8 8-10h-6z\"/>", "Control": "<path d=\"M4 12a8 8 0 0 1 14-5l2 2M20 12a8 8 0 0 1-14 5l-2-2M20 4v5h-5M4 20v-5h5\"/>", "Nodes": "<path d=\"M4 8l8-4 8 4v8l-8 4-8-4z\"/><path d=\"M4 8l8 4 8-4M12 12v8\"/>", "Signals": "<path d=\"M5 12a7 7 0 0 1 14 0M8 12a4 4 0 0 1 8 0M12 12v8\"/>", "Variables": "<path d=\"M7 5c-2 3-2 11 0 14M17 5c2 3 2 11 0 14M10 9l4 6M14 9l-4 6\"/>", "Operators": "<path d=\"M8 5v8M4 9h8M14 8h6M4 19h16\"/>", "Output": "<path d=\"M4 5h16v11H9l-5 4z\"/>", "Sensing": "<path d=\"M5 3l14 8-6 2-3 6z\"/>", "Lists": "<path d=\"M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01\"/>", "eye": "<path d=\"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "panelL": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M9 4v16\"/>", "panelR": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M15 4v16\"/>", "reset": "<path d=\"M4 12a8 8 0 1 0 3-6.2M4 4v4h4\"/>", "hammer": "<path d=\"M5 19.5 12.8 11.7\"/><path d=\"M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z\"/>", "cHTML": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "Suave": "<path d=\"M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1\"/>", "cSuave": "<path d=\"M16.5 7c-1-2.5-9-2.5-9 1.2 0 3.8 9 1.8 9 5.6 0 3.7-8 3.7-9 1\"/>", "terminal": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"3\"/><path d=\"m7 9 3 3-3 3M13 15h4\"/>", "warn": "<path d=\"M12 3 2.5 20h19z\"/><path d=\"M12 10v4.5M12 17.5v.1\"/>", "bug": "<rect x=\"8\" y=\"8\" width=\"8\" height=\"12\" rx=\"4\"/><path d=\"M9 8a3 3 0 0 1 6 0M4 12h4M16 12h4M5 18l3-2M19 18l-3-2M5 6l3 2M19 6l-3 2\"/>", "stepover": "<path d=\"M4 14a8 8 0 0 1 16 0\"/><path d=\"m16 11 4 3-4 3\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "stepin": "<path d=\"M12 4v10\"/><path d=\"m8 10 4 4 4-4\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "stepout": "<path d=\"M12 14V4\"/><path d=\"m8 8 4-4 4 4\"/><circle cx=\"12\" cy=\"19\" r=\"1.2\"/>", "Code": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "heading": "<path d=\"M5 5v14M5 12h10M15 5v14\"/>", "paragraph": "<path d=\"M4 6h16M4 10h16M4 14h16M4 18h9\"/>", "link": "<path d=\"M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1\"/>", "list": "<path d=\"M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01\"/>", "table": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2\"/><path d=\"M3 10h18M9 5v14\"/>", "code": "<path d=\"m8 8-5 4 5 4M16 8l5 4-5 4M14 5l-4 14\"/>", "embed": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2.5\"/><path d=\"M3 9h18\"/>", "audio": "<path d=\"M4 10v4M8 7v10M12 4v16M16 8v8M20 11v2\"/>", "progress": "<rect x=\"3\" y=\"9\" width=\"18\" height=\"6\" rx=\"3\"/><path d=\"M6 12h6\"/>", "select": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"2.5\"/><path d=\"m14 11 2 2 2-2\"/>", "radio": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><circle cx=\"12\" cy=\"12\" r=\"3.5\"/>", "divider": "<path d=\"M4 12h16\"/>", "textarea": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M7 9h10M7 13h6\"/>", "html": "<path d=\"M7 4 4 20M17 4l3 16M10 9h6M9 15h7\"/>"}
    ic = lambda n: ("<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\">" + (ICONS[n] or "")) + "</svg>"
    # ---------- the registry: categories and types (extensions add to these with OmiBuilder.register) ----------
    TYPES = {}
    SCHEMA = {}
    DESIGN_CATS = [{"id": "UI", "name": "UI", "icon": "cUI"}, {"id": "Layout", "name": "Layout", "icon": "cLayout"}, {"id": "Media", "name": "Media", "icon": "cMedia"}, {"id": "Input", "name": "Input", "icon": "cInput"}, {"id": "HTML", "name": "HTML", "icon": "cHTML"}, {"id": "Navigation", "name": "Navigation", "icon": "cNavigation"}, {"id": "Game", "name": "Game", "icon": "cGame"}, {"id": "Utility", "name": "Utility", "icon": "cUtility"}, {"id": "Modifiers", "name": "Modifiers", "icon": "cModifiers", "neutral": True}, {"id": "Extensions", "name": "Extensions", "icon": "cExtensions"}]
    # def: { name, cat, group, kind: 'component' | 'modifier', icon, tip, props, fresh (props only for new ones), events, container, geo: { w, h, always }, hidden, attach: 'container' | 'geo' (modifiers), schema }
    def register(id, def_):
        TYPES[id] = def_
        SCHEMA[id] = def_.schema or []
        if def_.icon and (not ICONS[def_.icon]):
            ICONS[def_.icon] = ICONS.frame
        return def_
    def registerCategory(c):
        if not DESIGN_CATS.some(lambda x: x.id == c.id):
            DESIGN_CATS.push(c)
        if c.icon and (not ICONS[c.icon]):
            ICONS[c.icon] = ICONS.cExtensions
    designCats = lambda: DESIGN_CATS.filter(lambda c: Object.keys(TYPES).some(lambda k: (not TYPES[k].hidden) and (TYPES[k].cat == c.id)))
    isMod = lambda n: not (not ((n and TYPES[n.type]) and (TYPES[n.type].kind == "modifier")))
    isCont = lambda n: not (not ((n and TYPES[n.type]) and TYPES[n.type].container))
    isGeo = lambda n: not (not ((n and TYPES[n.type]) and TYPES[n.type].geo))
    # Looks for text boxes and frames: pick one, and the accent color tints it. The ids are CSS class names in the runtime (.rt-ls-<id> and .rt-fs-<id>), so exported apps carry them. [id, name, previewOnDark]
    LABEL_STYLES = [["", "Plain"], ["heading", "Heading"], ["caption", "Caption"], ["marker", "Highlighter"], ["badge", "Badge"], ["pillline", "Pill outline"], ["underline", "Underline"], ["gradient", "Gradient text"], ["shadow", "Soft shadow"], ["neon", "Neon", 1], ["outline", "Outline text"], ["retro", "Retro shadow"], ["emboss", "Letterpress"], ["sticker", "Sticker"], ["note", "Sticky note"], ["quote", "Quote"], ["code", "Code", 1], ["glass", "Glass", 1], ["ribbon", "Ribbon"], ["gel", "Gel pill"]]
    FRAME_STYLES = [["", "Plain"], ["card", "Card"], ["glass", "Glass", 1], ["outline", "Outline"], ["dashed", "Dashed"], ["soft", "Soft tint"], ["gradient", "Gradient"], ["gel", "Gel"], ["neumorph", "Raised"], ["inset", "Pressed"], ["pop", "Pop shadow"], ["banner", "Banner"], ["stripes", "Stripes"], ["dots", "Dots"], ["grid", "Grid paper"], ["neon", "Neon", 1], ["paper", "Lined paper"], ["stack", "Card stack"], ["bubble", "Speech bubble"], ["glow", "Glow", 1], ["ticket", "Ticket"]]
    # Looks for the fields people type in (Input, Text area, Dropdown): the id is a CSS class in the runtime (.rt-is-<id>), so exported apps keep it. [id, name]
    INPUT_STYLES = [["", "Plain"], ["concrete", "Concrete"], ["glass", "Water glass"], ["pill", "Pill"], ["underline", "Underline"], ["outline", "Outline"], ["soft", "Soft tint"], ["inset", "Pressed"], ["lane", "Lane rope"], ["float", "Float"], ["neon", "Neon", 1], ["retro", "Retro"]]
    ISTYLE = ["istyle", "Style", "stylepick", "Appearance", {"styles": "input"}]
    ACCENT_I = ["accent", "Accent color", "color", "Appearance", {"show": lambda p: not (not p.istyle)}]
    LSTYLE = ["lstyle", "Style", "stylepick", "Appearance", {"styles": "label"}]
    FSTYLE = ["fstyle", "Style", "stylepick", "Appearance", {"styles": "frame"}]
    ACCENT_L = ["accent", "Accent color", "color", "Appearance", {"show": lambda p: not (not p.lstyle)}]
    ACCENT_F = ["accent", "Accent color", "color", "Appearance", {"show": lambda p: not (not p.fstyle)}]
    SIDES = [["dir", "Direction", ["column", "row"], "Layout"], ["gap", "Gap", "num", "Layout"], ["padding", "Padding", "num", "Layout"], ["align", "Align items", ["center", "start", "end", "stretch"], "Layout"], ["justify", "Justify", ["start", "center", "end", "between"], "Layout"]]
    stackOnly = {"show": lambda p, n: arrangeOf(n.id) == "stack"}
    sideRows = lambda: SIDES.map(lambda s: s.concat([stackOnly]))
    OPACITY = ["opacity", "Opacity", "num", "Appearance", {"min": 0, "max": 1, "step": 0.1, "def": 1}]
    VISIBLE = ["visible", "Visible", "bool", "Behavior"]
    register("screen", {"name": "Screen", "cat": "UI", "kind": "component", "icon": "screen", "hidden": True, "container": True, "tip": "The whole app", "props": {"bg": "#ffffff", "dir": "column", "gap": 12, "padding": 18, "align": "center", "justify": "start"}, "events": [], "schema": [["bg", "Background", "color", "Appearance"], ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows())})
    register("box", {"name": "Frame", "cat": "UI", "group": "Basic", "kind": "component", "icon": "frame", "container": True, "tip": "A box that holds other objects", "geo": {"w": 260, "h": 160, "always": True}, "props": {"dir": "column", "gap": 10, "padding": 8, "bg": "", "radius": 0, "align": "center", "justify": "start", "visible": True}, "fresh": {"free": True, "bg": "#2f3b63", "radius": 10}, "events": [], "schema": [FSTYLE, ACCENT_F, ["bg", "Background", "color", "Appearance", {"show": lambda p: not p.fstyle}], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], OPACITY, ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows(), [VISIBLE])})
    register("label", {"name": "Label", "cat": "UI", "group": "Basic", "kind": "component", "icon": "label", "tip": "Text on the screen", "geo": {"w": 240, "h": 44}, "props": {"text": "Hello!", "size": 22, "color": "#14161f", "bold": True, "align": "center", "kd": False, "visible": True}, "fresh": {"color": "#ffffff", "valign": "middle"}, "events": [], "schema": [["text", "Text", "area", "Appearance"], LSTYLE, ACCENT_L, ["kd", "Keydown", "bool", "Appearance"], ["size", "Text size", "num", "Appearance", {"min": 1}], ["color", "Text color", "color", "Appearance"], ["bold", "Bold", "bool", "Appearance"], ["align", "Text align", ["left", "center", "right", "justify"], "Appearance"], ["valign", "Vertical align", ["top", "middle", "bottom"], "Appearance"], OPACITY, VISIBLE]})
    register("button", {"name": "Button", "cat": "UI", "group": "Basic", "kind": "component", "icon": "button", "tip": "Something to press", "geo": {"w": 160, "h": 52}, "props": {"text": "Press me", "bg": "#4c97ff", "color": "#ffffff", "radius": 12, "size": 16, "enabled": True, "visible": True}, "events": [["clicked", "is clicked"]], "schema": [["text", "Text", "text", "Appearance"], ["bg", "Background", "color", "Appearance"], ["color", "Text color", "color", "Appearance"], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], ["size", "Text size", "num", "Appearance", {"min": 1}], OPACITY, ["enabled", "Interactable", "bool", "Behavior"], VISIBLE]})
    register("picture", {"name": "Image", "cat": "Media", "group": "Pictures", "kind": "component", "icon": "image", "tip": "An emoji or a picture from a web address", "geo": {"w": 128, "h": 128, "always": True}, "props": {"emoji": "🌈", "src": "", "size": 72, "visible": True}, "events": [], "schema": [["emoji", "Emoji", "text", "Appearance"], ["src", "Picture address", "text", "Appearance"], ["size", "Emoji size", "num", "Appearance", {"min": 1}], OPACITY, VISIBLE]})
    register("scroll", {"name": "ScrollingFrame", "cat": "Layout", "group": "Containers", "kind": "component", "icon": "scroll", "container": True, "tip": "A frame that scrolls when its contents are bigger", "geo": {"w": 280, "h": 220, "always": True}, "props": {"dir": "column", "gap": 8, "padding": 8, "bg": "", "radius": 0, "align": "stretch", "justify": "start", "visible": True}, "fresh": {"bg": "#2f3b63", "radius": 10}, "events": [], "schema": [FSTYLE, ACCENT_F, ["bg", "Background", "color", "Appearance", {"show": lambda p: not p.fstyle}], ["radius", "Corner radius", "num", "Appearance", {"min": 0}], OPACITY, ["free", "Arrange children", "arrange", "Layout"]].concat(sideRows(), [VISIBLE])})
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
    closed = new Set()
    # explorer rows that are folded shut
    nodeOf = lambda id: proj.nodes.find(lambda n: n.id == id)
    kidsOf = lambda id: proj.nodes.filter(lambda n: n.parent == id)
    @arrow
    def _cbwlg8_373(base):
        i = 1
        n = base
        while proj.nodes.some(lambda x: x.name == n):
            i += 1
            n = base + i
        return n
    uniqueName = _cbwlg8_373
    # how the children of a container are placed: 'free' (Scale + Offset), 'stack' (the container's own row/column), 'list' or 'grid' (a modifier inside it decides)
    def arrangeOf(id):
        n = nodeOf(id)
        if not n:
            return "stack"
        ms = kidsOf(id).filter(isMod)
        if ms.some(lambda m: m.type == "mgrid"):
            return "grid"
        if ms.some(lambda m: m.type == "mlist"):
            return "list"
        return "free" if (n.props.free == True) else "stack"
    @arrow
    def _cbwlg8_374():
        n = nodeOf(sel)
        if n and isMod(n):
            n = nodeOf(n.parent)
        return (n or proj.nodes[0]).id
    own = _cbwlg8_374
    # the node whose script the Logic workspace shows
    def addNode(type, parent, at):
        js(r"""const T = TYPES[type], n = { id: 'n' + (uidN++), type: type, name: uniqueName(T.name), parent: parent, props: Object.assign(clone(T.props), clone(T.fresh || {})), script: [] };""")
        declare T, n
        if T.geo and parent:
            const free = arrangeOf(parent) == "free"
            const g = T.geo
            if free or g.always:
                n.props.dim = {"xs": 0, "xo": g.w, "ys": 0, "yo": g.h}
            if free:
                const k = kidsOf(parent).filter(isGeo).length % 8
                n.props.anchor = {"x": 0.5, "y": 0.5}
                n.props.pos = {"xs": 0, "xo": Math.round(at.x), "ys": 0, "yo": Math.round(at.y)} if at else {"xs": 0.5, "xo": k * 24, "ys": 0.5, "yo": k * 24}
        proj.nodes.push(n)
        sel = n.id
        return n
    def blank():
        uidN = 1
        proj = {"name": "My app", "vars": {}, "watch": {}, "code": [], "breaks": [], "nodes": []}
        js(r"""const s = { id: 'n' + (uidN++), type: 'screen', name: 'Screen', parent: null, props: Object.assign(clone(TYPES.screen.props), { free: true }), script: [] };""")
        declare s
        proj.nodes.push(s)
        sel = s.id
        return proj
    def load(p):
        proj = clone(p)
        proj.vars = proj.vars or {}
        proj.watch = proj.watch or {}
        proj.code = proj.code or []
        proj.breaks = proj.breaks or []
        uidN = 1 + Math.max(0, *proj.nodes.map(lambda n: parseInt(n.id.slice(1), 10) or 0))
        sel = proj.nodes[0].id
        $("pname").value = proj.name or "My app"
        hist = []
        histI = -1
        snap()
        renderAll()
    @arrow
    def _cbwlg8_375():
        try:
            localStorage.setItem("omicron_app_v1", JSON.stringify(proj))
        except Exception as e:
            pass
    store = _cbwlg8_375
    noCode = lambda: JSON.stringify(proj, lambda k, v: undefined if ((k == "code") or (k == "breaks")) else v)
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
        $("redo").disabled = histI >= (hist.length - 1)
    def goHist(d):
        i = histI + d
        if (i < 0) or (i >= hist.length):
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
    @arrow
    def _cbwlg8_376():
        clearTimeout(snapT)
        snapT = setTimeout(snap, 500)
    snapSoon = _cbwlg8_376
    def delNode(id):
        gone = new Set([id])
        more = True
        while more:
            more = False
            @arrow
            def _cbwlg8_377(n):
                if (not gone.has(n.id)) and gone.has(n.parent):
                    gone.add(n.id)
                    more = True
            proj.nodes.forEach(_cbwlg8_377)
        if gone.has(proj.nodes[0].id):
            return
        par = (nodeOf(id) or {}).parent
        proj.nodes = proj.nodes.filter(lambda n: not gone.has(n.id))
        if gone.has(sel):
            sel = par if (par and nodeOf(par)) else proj.nodes[0].id
        changed()
    def moveNode(id, d):
        n = nodeOf(id)
        if not n:
            return
        sibs = proj.nodes.filter(lambda x: x.parent == n.parent)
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
        say.t = setTimeout(lambda: t.classList.remove("on"), 2600)
    # ---- 01-dom.js ----
    # Omicron editor, part 2: the shell. One set of panels for both workspaces: the contents of the category bar, toolbox and middle area change with Design / Logic.
    tbtn = lambda id, icon, title, cls: ((((((((("<button class=\"tb " + (cls or "")) + "\" id=\"") + id) + "\" title=\"") + title) + "\" aria-label=\"") + title) + "\">") + ic(icon)) + "</button>"
    app.className = "omi"
    app.dataset.mode = "design"
    app.innerHTML = (((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((("<header id=\"top\">" + "<a class=\"brand\" href=\"../\" title=\"Back to Omicron\"><span class=\"logo\">") + "<svg viewBox=\"0 0 24 24\"><path class=\"hn\" d=\"M5 19.5 12.8 11.7\"/><path class=\"hd\" d=\"M21.3 9.8 17.8 13.3 10.7 6.2 14.2 2.7Z\"/></svg>") + "</span><b>Omicron</b></a><em class=\"beta\">BETA</em>") + "<button class=\"pill file\" id=\"filebtn\" aria-haspopup=\"menu\">File") + ic("chevD")) + "</button>") + "<div class=\"grp\">") + tbtn("new", "file", "New project")) + tbtn("open", "folder", "Open a project file")) + tbtn("save", "save", "Save a project file")) + "</div>") + "<div class=\"grp\">") + tbtn("undo", "undo", "Undo (Ctrl+Z)")) + tbtn("redo", "redo", "Redo (Ctrl+Shift+Z)")) + "</div>") + "<input id=\"pname\" class=\"pname\" value=\"My app\" spellcheck=\"false\" maxlength=\"40\" aria-label=\"Project name\">") + "<div class=\"sp\"></div>") + "<div id=\"modes\" class=\"seg\" role=\"tablist\"><button data-m=\"design\" class=\"on\" role=\"tab\">") + ic("design")) + "Design</button><button data-m=\"logic\" role=\"tab\">") + ic("logic")) + "Logic</button><button data-m=\"code\" role=\"tab\">") + ic("Code")) + "Code</button></div>") + "<div class=\"sp\"></div>") + "<div class=\"grp\"><button class=\"tb run\" id=\"test\" title=\"Test the app (fills the window)\" aria-label=\"Test\">") + ic("play")) + "<span>Test</span></button></div>") + tbtn("viewbtn", "gear", "Settings and layout", "round")) + tbtn("helpbtn", "help", "Help", "round")) + "</header>") + "<div id=\"main\">") + "<nav id=\"cats\" aria-label=\"Categories\"></nav>") + "<aside id=\"toolbox\" class=\"panel\"><h2 id=\"tbtitle\">Components</h2><label class=\"search\">") + ic("search")) + "<input id=\"q\" placeholder=\"Search components...\" autocomplete=\"off\"></label><div id=\"tbody\"></div></aside>") + "<div class=\"split\" id=\"sp1\" title=\"Drag to resize, double click to hide\"></div>") + "<section id=\"ws\" class=\"panel\">") + "<div id=\"wsDesign\" class=\"wsp\">") + "<div id=\"dview\"><div id=\"dpan\"><div id=\"swrap\"><div id=\"stage\"><div id=\"screen\" class=\"design\"></div><div id=\"ov\"></div></div></div></div></div>") + "<div id=\"zbar\" class=\"floatbar\">") + tbtn("zout", "zoomout", "Zoom out")) + tbtn("zin", "zoomin", "Zoom in")) + "<span id=\"zoomv\">100%</span>") + tbtn("fitb", "fit", "Fit to window")) + tbtn("snapb", "magnet", "Snap to guides")) + "</div>") + "<div id=\"dinfo\"></div>") + "</div>") + "<div id=\"wsCode\" class=\"wsp\" hidden></div>") + "<div id=\"wsLogic\" class=\"wsp\" hidden>") + "<div id=\"codebar\"><div class=\"who\" id=\"who\"></div><div class=\"sp\"></div>") + tbtn("bzout", "minus", "Smaller")) + "<span id=\"bzoomv\">100%</span>") + tbtn("bzin", "plus", "Bigger")) + "</div>") + "<div id=\"canvas\"><div id=\"canvas-in\"></div><div class=\"empty\" id=\"empty\">Drag blocks here from the left. Blocks snap onto each other, and you can click a stack to run it in the preview!</div></div>") + "<div id=\"mini\"><div class=\"mh\"><b>Preview</b><span id=\"mst\">Not running</span><i class=\"sp\"></i>") + tbtn("mflag", "play", "Run the app here")) + tbtn("mstop", "stop", "Stop")) + tbtn("mtog", "chevD", "Show or hide the preview")) + "</div><div id=\"mstage\"><div id=\"mscreen\"></div><div id=\"mtoast\"></div></div></div>") + "</div>") + "</section>") + "<div class=\"split\" id=\"sp2\" title=\"Drag to resize, double click to hide\"></div>") + "<aside id=\"right\" class=\"panel\"><div id=\"tabs\" role=\"tablist\"><button data-t=\"explorer\" class=\"on\" role=\"tab\">") + ic("explorer")) + "Explorer</button><button data-t=\"props\" role=\"tab\">") + ic("props")) + "Properties</button></div><div id=\"pane\"></div></aside>") + "</div>") + "<div id=\"testmode\" hidden><div id=\"tbar\"><b>Test mode</b><span id=\"tsize\"></span><span class=\"sp\"></span><span id=\"tnote\">Resize the window to see how your app adapts</span><button class=\"tb run stopt\" id=\"tstop\" title=\"Close test mode (Esc)\">") + ic("stop")) + "<span>Close</span></button></div><div id=\"troot\"></div></div>") + "<div id=\"toast\"></div><input type=\"file\" id=\"file\" accept=\".json,.omiapp,application/json\" hidden>"
    # ---- 10-logic.js ----
    zoom = 1
    # zoom of the block canvas
    touch = lambda: store()
    # Omicron editor, part 3: the Logic workspace. The block editor is the old Scratch-style one, unchanged in how it works: blocks, snapping, scripts per node.
    # ---------- blocks ----------
    ORDER = ["Events", "Control", "Sensing", "Nodes", "Signals", "Variables", "Lists", "Operators", "Output", "Code", "Suave"]
    OPS = {"math": ["+", "-", "*", "/", "%", "^"], "cmp": ["=", "!=", "<", ">", "<=", ">="], "logic": ["and", "or"], "ofspart": ["scale", "offset"]}
    SPEC = {"start": {"k": "hat", "cat": "Events", "parts": ["when the app starts"]}, "when": {"k": "hat", "cat": "Events", "parts": ["when", {"key": "node", "kind": "node"}, {"key": "event", "kind": "event"}]}, "recv": {"k": "hat", "cat": "Signals", "parts": ["when I receive", {"key": "name", "kind": "text", "def": "go"}]}, "wait": {"k": "stack", "cat": "Control", "parts": ["wait", {"key": "v", "kind": "expr", "def": 1}, "seconds"]}, "repeat": {"k": "c", "cat": "Control", "parts": ["repeat", {"key": "v", "kind": "expr", "def": 3}]}, "forever": {"k": "c", "cat": "Control", "cap": True, "parts": ["forever"]}, "if": {"k": "c", "cat": "Control", "els": True, "parts": ["if", {"key": "cond", "kind": "bool"}, "then"]}, "waituntil": {"k": "stack", "cat": "Control", "parts": ["wait until", {"key": "cond", "kind": "bool"}]}, "until": {"k": "c", "cat": "Control", "parts": ["repeat until", {"key": "cond", "kind": "bool"}]}, "stopall": {"k": "stack", "cat": "Control", "cap": True, "parts": ["stop all"]}, "set": {"k": "stack", "cat": "Nodes", "parts": ["set", {"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}, "to", {"key": "v", "kind": "expr"}]}, "change": {"k": "stack", "cat": "Nodes", "parts": ["change", {"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}, "by", {"key": "v", "kind": "expr", "def": 1}]}, "show": {"k": "stack", "cat": "Nodes", "parts": ["show", {"key": "node", "kind": "node"}]}, "hide": {"k": "stack", "cat": "Nodes", "t": "show", "extra": {"on": False}, "parts": ["hide", {"key": "node", "kind": "node"}]}, "call": {"k": "stack", "cat": "Nodes", "parts": ["tell", {"key": "node", "kind": "node"}, "to", {"key": "method", "kind": "method"}]}, "get": {"k": "rep", "cat": "Nodes", "parts": [{"key": "prop", "kind": "prop"}, "of", {"key": "node", "kind": "node"}]}, "emit": {"k": "stack", "cat": "Signals", "parts": ["send signal", {"key": "name", "kind": "text", "def": "go"}, "with", {"key": "v", "kind": "expr"}]}, "sig": {"k": "rep", "cat": "Signals", "parts": ["signal value"]}, "setvar": {"k": "stack", "cat": "Variables", "parts": ["set", {"key": "name", "kind": "var"}, "to", {"key": "v", "kind": "expr", "def": 0}]}, "chgvar": {"k": "stack", "cat": "Variables", "parts": ["change", {"key": "name", "kind": "var"}, "by", {"key": "v", "kind": "expr", "def": 1}]}, "var": {"k": "rep", "cat": "Variables", "parts": [{"key": "name", "kind": "var"}]}, "math": {"k": "rep", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": 0}, {"key": "op", "kind": "op", "ops": "math"}, {"key": "b", "kind": "expr", "def": 0}]}, "join": {"k": "rep", "cat": "Operators", "parts": ["join", {"key": "a", "kind": "expr", "def": "Hello "}, {"key": "b", "kind": "expr", "def": "world"}]}, "rand": {"k": "rep", "cat": "Operators", "parts": ["pick random", {"key": "a", "kind": "expr", "def": 1}, "to", {"key": "b", "kind": "expr", "def": 10}]}, "round": {"k": "rep", "cat": "Operators", "parts": ["round", {"key": "a", "kind": "expr", "def": 0}]}, "len": {"k": "rep", "cat": "Operators", "parts": ["length of", {"key": "a", "kind": "expr", "def": ""}]}, "cmp": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": 0}, {"key": "op", "kind": "op", "ops": "cmp"}, {"key": "b", "kind": "expr", "def": 0}]}, "logic": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "bool"}, {"key": "op", "kind": "op", "ops": "logic"}, {"key": "b", "kind": "bool"}]}, "not": {"k": "bool", "cat": "Operators", "parts": ["not", {"key": "a", "kind": "bool"}]}, "say": {"k": "stack", "cat": "Output", "parts": ["say", {"key": "v", "kind": "expr", "def": "Hello!"}]}, "pycode": {"k": "stack", "cat": "Code", "parts": ["run code", {"key": "code", "kind": "text", "def": "print(\"Hello!\")"}]}, "pyval": {"k": "rep", "cat": "Code", "parts": ["code value", {"key": "code", "kind": "text", "def": "2 + 3"}]}, "pycall": {"k": "rep", "cat": "Code", "parts": ["call function", {"key": "fn", "kind": "text", "def": "double"}, "of", {"key": "a", "kind": "expr", "def": 21}]}, "suavecode": {"k": "stack", "cat": "Suave", "parts": ["run Suave", {"key": "code", "kind": "text", "def": "app_say(\"Hello from Suave!\")"}]}, "suaveval": {"k": "rep", "cat": "Suave", "parts": ["Suave", {"key": "code", "kind": "text", "def": "2 + 3"}]}, "suavecall": {"k": "rep", "cat": "Suave", "parts": ["Suave function", {"key": "fn", "kind": "text", "def": "double"}, "of", {"key": "a", "kind": "expr", "def": 21}]}, "whenkey": {"k": "hat", "cat": "Events", "parts": ["when key", {"key": "key", "kind": "text", "def": "space"}, "is pressed"]}, "whenscreen": {"k": "hat", "cat": "Events", "parts": ["when the screen size changes"]}, "stopthis": {"k": "stack", "cat": "Control", "cap": True, "t": "stop", "parts": ["stop this script"]}, "keyp": {"k": "bool", "cat": "Sensing", "parts": ["key", {"key": "a", "kind": "expr", "def": "space"}, "pressed?"]}, "mdown": {"k": "bool", "cat": "Sensing", "parts": ["mouse button pressed?"]}, "mousex": {"k": "rep", "cat": "Sensing", "parts": ["mouse x"]}, "mousey": {"k": "rep", "cat": "Sensing", "parts": ["mouse y"]}, "isvis": {"k": "bool", "cat": "Sensing", "parts": [{"key": "node", "kind": "node"}, "is visible?"]}, "dist": {"k": "rep", "cat": "Sensing", "parts": ["distance from", {"key": "node", "kind": "node"}, "to", {"key": "node2", "kind": "node"}]}, "touch": {"k": "bool", "cat": "Sensing", "parts": [{"key": "node", "kind": "node"}, "touching", {"key": "node2", "kind": "node"}, "?"]}, "scrw": {"k": "rep", "cat": "Sensing", "parts": ["screen width"]}, "scrh": {"k": "rep", "cat": "Sensing", "parts": ["screen height"]}, "ofs": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": ["offset", {"key": "a", "kind": "expr", "def": 50}, "% +", {"key": "b", "kind": "expr", "def": 20}, "px"]}, "px": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": [{"key": "a", "kind": "expr", "def": 100}, "px"]}, "pct": {"k": "rep", "shape": "ofs", "cat": "Nodes", "col": "Offset", "parts": [{"key": "a", "kind": "expr", "def": 50}, "% of parent"]}, "ofsget": {"k": "rep", "cat": "Nodes", "col": "Offset", "parts": [{"key": "part", "kind": "op", "ops": "ofspart"}, "of", {"key": "a", "kind": "expr", "def": 0}]}, "newlist": {"k": "stack", "cat": "Lists", "parts": ["make", {"key": "name", "kind": "var"}, "an empty list"]}, "ladd": {"k": "stack", "cat": "Lists", "parts": ["add", {"key": "v", "kind": "expr", "def": "thing"}, "to list", {"key": "name", "kind": "var"}]}, "ldel": {"k": "stack", "cat": "Lists", "parts": ["delete item", {"key": "i", "kind": "expr", "def": 1}, "of list", {"key": "name", "kind": "var"}]}, "lset": {"k": "stack", "cat": "Lists", "parts": ["replace item", {"key": "i", "kind": "expr", "def": 1}, "of", {"key": "name", "kind": "var"}, "with", {"key": "v", "kind": "expr", "def": "thing"}]}, "lget": {"k": "rep", "cat": "Lists", "parts": ["item", {"key": "i", "kind": "expr", "def": 1}, "of list", {"key": "name", "kind": "var"}]}, "llen": {"k": "rep", "cat": "Lists", "parts": ["length of list", {"key": "name", "kind": "var"}]}, "lhas": {"k": "bool", "cat": "Lists", "parts": ["list", {"key": "name", "kind": "var"}, "contains", {"key": "v", "kind": "expr", "def": "thing"}, "?"]}, "contains": {"k": "bool", "cat": "Operators", "parts": [{"key": "a", "kind": "expr", "def": "apple pie"}, "contains", {"key": "b", "kind": "expr", "def": "pie"}, "?"]}, "tonum": {"k": "rep", "cat": "Operators", "parts": ["convert", {"key": "a", "kind": "expr", "def": "12"}, "to number"]}, "totext": {"k": "rep", "cat": "Operators", "parts": ["convert", {"key": "a", "kind": "expr", "def": 12}, "to text"]}, "beep": {"k": "stack", "cat": "Output", "parts": ["play beep", {"key": "v", "kind": "expr", "def": 440}, "Hz"]}}
    # "set position of Button to x [ ] y [ ]" and "set size ... width [ ] height [ ]": two inputs, each takes a number (pixels) or an Offset Value
    isVirt = lambda b: (b.t == "set") and ((b.prop == "position") or (b.prop == "size"))
    def partsOf(b, sp):
        if not isVirt(b):
            return sp.parts
        if not b.v2:
            b.v2 = {"lit": 0}
        return ["set", sp.parts[1], "of", sp.parts[3], "x" if (b.prop == "position") else "width", sp.parts[5], "y" if (b.prop == "position") else "height", {"key": "v2", "kind": "expr"}]
    specId = lambda b: ("hide" if (b.on == False) else "show") if (b.t == "show") else ("stopthis" if (b.t == "stop") else b.t)
    firstVar = lambda: Object.keys(proj.vars or {})[0] or ""
    def newBlock(id):
        sp = SPEC[id]
        b = Object.assign({"t": sp.t or id}, sp.extra or {})
        @arrow
        def _cbwlg8_378(p):
            if (typeof(p)) == "string":
                return
            if p.kind == "node":
                b[p.key] = "this"
            elif p.kind == "expr":
                b[p.key] = {"lit": "" if (p.def == None) else p.def}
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
        sp.parts.forEach(_cbwlg8_378)
        if sp.k == "c":
            b.body = []
            if sp.els:
                b.els = []
        return b
    # ---------- drawing blocks ----------
    nodeOptions = lambda: [["this", "this node"]].concat(proj.nodes.filter(lambda n: not isMod(n)).map(lambda n: [n.id, n.name]))
    @arrow
    def _cbwlg8_379(ref, owner):
        n = nodeOf(owner if (ref == "this") else ref)
        return n.type if n else "label"
    typeFor = _cbwlg8_379
    def sel2(list, cur, onch, labelOf):
        const s = el("select")
        @arrow
        def _cbwlg8_380(v):
            o = el("option", "", esc(labelOf(v) if labelOf else v))
            o.value = v[0] if Array.isArray(v) else v
            if Array.isArray(v):
                o.textContent = v[1]
            s.appendChild(o)
        list.forEach(_cbwlg8_380)
        s.value = cur
        s.addEventListener("change", lambda: onch(s.value))
        return s
    @arrow
    def _cbwlg8_381(i):
        i.style.width = Math.max(3, Math.min(18, String(i.value).length + 1.4)) + "ch"
        return i
    fitIn = _cbwlg8_381
    def renderInput(p, b, owner, redo):
        if p.kind == "node":
            @arrow
            def _cbwlg8_382(v):
                b[p.key] = v
                redo()
                touch()
            return sel2(nodeOptions(), b[p.key], _cbwlg8_382)
        if p.kind == "prop":
            const ty = typeFor(b.node, owner)
            const list = (SCHEMA[ty] or []).filter(lambda x: x[2] != "arrange").map(lambda x: x[0])
            if ((b.t == "set") and TYPES[ty]) and TYPES[ty].geo:
                list.push("position", "size")
            if not list.includes(b[p.key]):
                b[p.key] = list[0]
            @arrow
            def _cbwlg8_383(v):
                b[p.key] = v
                redo()
                touch()
            return sel2(list, b[p.key], _cbwlg8_383)
        if p.kind == "event":
            const list = TYPES[typeFor(b.node, owner)].events
            if not list.some(lambda x: x[0] == b[p.key]):
                b[p.key] = list[0][0] if list[0] else ""
            @arrow
            def _cbwlg8_384(v):
                b[p.key] = v
                touch()
            const s = sel2(list if list.length else [["", "(no events)"]], b[p.key], _cbwlg8_384)
            return s
        if p.kind == "method":
            const list = METHODS[typeFor(b.node, owner)] or ["click"]
            if not list.includes(b[p.key]):
                b[p.key] = list[0]
            @arrow
            def _cbwlg8_385(v):
                b[p.key] = v
                touch()
            return sel2(list, b[p.key], _cbwlg8_385)
        if p.kind == "op":
            @arrow
            def _cbwlg8_386(v):
                b[p.key] = v
                touch()
            return sel2(OPS[p.ops], b[p.key], _cbwlg8_386)
        if p.kind == "var":
            const list = Object.keys(proj.vars)
            if b[p.key] and (not list.includes(b[p.key])):
                list.push(b[p.key])
            if not list.length:
                list.push("")
            @arrow
            def _cbwlg8_387(v):
                b[p.key] = v
                touch()
            return sel2(list, b[p.key], _cbwlg8_387, lambda v: v or "(make a variable)")
        if p.kind == "text":
            const w = el("span", "slot")
            const i = el("input")
            i.value = b[p.key]
            fitIn(i)
            @arrow
            def _cbwlg8_388():
                b[p.key] = i.value
                fitIn(i)
                touch()
            i.addEventListener("input", _cbwlg8_388)
            w.appendChild(i)
            return w
        const w = el("span", "slot" + (" bool" if (p.kind == "bool") else ""))
        @arrow
        def _cbwlg8_389(v):
            b[p.key] = v
            redo()
            touch()
        w.__set = _cbwlg8_389
        w.__kind = p.kind
        v = b[p.key]
        if (v and v.t) and (v.t != "lit"):
            @arrow
            def _cbwlg8_390(nv):
                b[p.key] = nv
                redo()
                touch()
            w.appendChild(renderRep(v, owner, redo, _cbwlg8_390))
        elif p.kind == "expr":
            const i = el("input")
            i.value = v.lit if (v and (v.lit != None)) else ""
            fitIn(i)
            @arrow
            def _cbwlg8_391():
                b[p.key] = {"lit": i.value}
                fitIn(i)
                touch()
            i.addEventListener("input", _cbwlg8_391)
            w.appendChild(i)
        return w
    def renderRep(x, owner, redo, setSelf):
        sp = SPEC[x.t]
        r = el("span", ("rep" + (" bool" if (sp.k == "bool") else "")) + ((" " + sp.shape) if sp.shape else ""))
        r.style.setProperty("--c", ("var(--c-" + (sp.col or sp.cat)) + ")")
        @arrow
        def _cbwlg8_392(p):
            if (typeof(p)) == "string":
                r.appendChild(el("span", "", esc(p)))
            else:
                r.appendChild(renderInput(p, x, owner, redo))
        sp.parts.forEach(_cbwlg8_392)
        r.__rep = {"x": x, "set": setSelf}
        return r
    def renderBlock(b, list, i, owner, redo):
        id = specId(b)
        sp = SPEC[id]
        const e = el("div", (("blk" + (" hat" if (sp.k == "hat") else "")) + (" cblk" if (sp.k == "c") else "")) + (" cap" if sp.cap else ""))
        e.style.setProperty("--c", ("var(--c-" + (sp.col or sp.cat)) + ")")
        e.__blk = {"list": list, "i": i, "b": b}
        head = el("div", "head") if (sp.k == "c") else e
        @arrow
        def _cbwlg8_393(p):
            if (typeof(p)) == "string":
                head.appendChild(el("span", "", esc(p)))
            else:
                head.appendChild(renderInput(p, b, owner, redo))
        partsOf(b, sp).forEach(_cbwlg8_393)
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
        arr.forEach(lambda b, i: c.appendChild(renderBlock(b, arr, i, owner, redo)))
        return c
    def drawScript():
        cv = $("canvas-in")
        cv.textContent = ""
        cv.style.zoom = zoom
        n = nodeOf(own())
        $("empty").style.display = "none" if (n and n.script.length) else ""
        $("bzoomv").textContent = Math.round(zoom * 100) + "%"
        if not n:
            return
        @arrow
        def _cbwlg8_394(st):
            const s = el("div", "stack")
            s.style.left = st.x + "px"
            s.style.top = st.y + "px"
            s.__stack = st
            st.blocks.forEach(lambda b, i: s.appendChild(renderBlock(b, st.blocks, i, n.id, drawScript)))
            cv.appendChild(s)
        n.script.forEach(_cbwlg8_394)
        $("who").innerHTML = ((((("<i class=\"wi\">" + ic(TYPES[n.type].icon)) + "</i>") + esc(n.name)) + " <em>") + TYPES[n.type].name) + "</em>"
    # ---------- dragging and snapping ----------
    drag = None
    press = None
    @arrow
    def _cbwlg8_395(e):
        const s = e.closest(".stack")
        return s.__stack if s else None
    stackOfEl = _cbwlg8_395
    @arrow
    def _cbwlg8_396(e):
        if (((mode != "logic") or (e.button != 0)) or regex("^(INPUT|SELECT|OPTION|TEXTAREA)$", "").test(e.target.tagName)) or (not app.contains(e.target)):
            return
        inPal = e.target.closest("#tbody")
        src = e.target.closest(".blk, .rep")
        if (not src) or (not (inPal or e.target.closest("#canvas"))):
            return
        rep = e.target.closest(".rep")
        origin = None
        if inPal:
            const root = src.closest(".pal-blk")
            const first = root and [*root.children].find(lambda c: c.__pal)
            if not first:
                return
            origin = {"pal": first.__pal, "isRep": first.classList.contains("rep"), "rect": first.getBoundingClientRect()}
        elif rep and rep.__rep:
            origin = {"rep": rep.__rep, "rect": rep.getBoundingClientRect()}
        else:
            const blk = e.target.closest(".blk")
            if (not blk) or (not blk.__blk):
                return
            origin = {"blk": blk.__blk, "rect": blk.getBoundingClientRect(), "stack": stackOfEl(blk)}
        press = {"x": e.clientX, "y": e.clientY, "origin": origin, "id": e.pointerId}
        e.preventDefault()
    document.addEventListener("pointerdown", _cbwlg8_396)
    @arrow
    def _cbwlg8_397(e):
        if (press and (not drag)) and (Math.hypot(e.clientX - press.x, e.clientY - press.y) > 4):
            startDrag(e)
        if drag:
            moveDrag(e)
    document.addEventListener("pointermove", _cbwlg8_397)
    @arrow
    def _cbwlg8_398(e):
        if drag:
            endDrag(e)
            press = None
            return
        if press:
            const o = press.origin
            press = None
            if o.blk and o.stack:
                clickRun(o.stack)
    document.addEventListener("pointerup", _cbwlg8_398)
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
            n.script = n.script.filter(lambda s: s.blocks.length)
        drag = {"items": items, "kind": kind, "ox": (press.x - o.rect.left) * (zoom if o.pal else 1), "oy": (press.y - o.rect.top) * (zoom if o.pal else 1)}
        g = el("div", "ghost")
        g.style.zoom = zoom
        if kind == "rep":
            @arrow
            def _cbwlg8_399():
                pass
            @arrow
            def _cbwlg8_400():
                pass
            g.appendChild(renderRep(items[0], n.id, _cbwlg8_399, _cbwlg8_400))
        else:
            const w = el("div", "stack")
            w.style.position = "static"
            @arrow
            def _cbwlg8_402(b, i):
                @arrow
                def _cbwlg8_403():
                    pass
                return w.appendChild(renderBlock(b, items, i, n.id, _cbwlg8_403))
            items.forEach(_cbwlg8_402)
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
        @arrow
        def _cbwlg8_404(s):
            f = s.firstElementChild
            if f:
                const r = f.getBoundingClientRect()
                t.push({"kind": "before", "stack": s.__stack, "x": r.left, "y": r.top, "hat": f.classList.contains("hat")})
        cv.querySelectorAll(".stack").forEach(_cbwlg8_404)
        @arrow
        def _cbwlg8_405(b):
            bb = b.__blk
            if not bb:
                return
            sp = SPEC[specId(bb.b)]
            if sp.cap:
                return
            r = b.getBoundingClientRect()
            t.push({"kind": "after", "list": bb.list, "i": bb.i + 1, "x": r.left, "y": r.bottom})
        cv.querySelectorAll(".blk").forEach(_cbwlg8_405)
        @arrow
        def _cbwlg8_406(c):
            r = c.getBoundingClientRect()
            t.push({"kind": "into", "list": c.__list, "i": 0, "x": r.left, "y": r.top})
        cv.querySelectorAll(".cbody").forEach(_cbwlg8_406)
        @arrow
        def _cbwlg8_407(s):
            if s.__set:
                drag.slots.push(s)
        cv.querySelectorAll(".slot").forEach(_cbwlg8_407)
    def moveDrag(e):
        g = drag.g
        g.style.left = (e.clientX - drag.ox) + "px"
        g.style.top = (e.clientY - drag.oy) + "px"
        document.querySelectorAll(".slot.hot").forEach(lambda x: x.classList.remove("hot"))
        drag.bar.style.display = "none"
        drag.target = None
        cvr = $("canvas").getBoundingClientRect()
        overCanvas = (((e.clientX > cvr.left) and (e.clientX < cvr.right)) and (e.clientY > cvr.top)) and (e.clientY < cvr.bottom)
        # only dropping on the toolbox throws blocks away (like Scratch's palette); anywhere else they stay in the workspace
        tr = $("toolbox").getBoundingClientRect()
        overTool = (((e.clientX > tr.left) and (e.clientX < tr.right)) and (e.clientY > tr.top)) and (e.clientY < tr.bottom)
        $("toolbox").classList.toggle("dropdel", overTool)
        if overTool:
            drag.target = {"del": True}
            return
        if not overCanvas:
            drag.target = {"free": True}
            return
        if drag.kind == "rep":
            let best = None
            let ba = 1e9
            @arrow
            def _cbwlg8_408(s):
                r = s.getBoundingClientRect()
                if (((e.clientX > (r.left - 8)) and (e.clientX < (r.right + 8))) and (e.clientY > (r.top - 8))) and (e.clientY < (r.bottom + 8)):
                    const a = r.width * r.height
                    if a < ba:
                        ba = a
                        best = s
            drag.slots.forEach(_cbwlg8_408)
            if best:
                best.classList.add("hot")
                drag.target = {"slot": best}
            return
        gr = g.getBoundingClientRect()
        hatFirst = SPEC[specId(drag.items[0])].k == "hat"
        capLast = not (not SPEC[specId(drag.items[drag.items.length - 1])].cap)
        let best = None
        bd = 34 * Math.max(1, zoom)
        @arrow
        def _cbwlg8_409(t):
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
        drag.t.forEach(_cbwlg8_409)
        if best:
            drag.target = best
            const b = drag.bar
            b.style.display = "block"
            b.style.left = best.x + "px"
            b.style.top = (best.y - 3) + "px"
        else:
            drag.target = {"free": True}
    def endDrag(e):
        $("toolbox").classList.remove("dropdel")
        d = drag
        drag = None
        gr0 = d.g.getBoundingClientRect()
        d.g.remove()
        d.bar.remove()
        js(r"""{ const c = $('canvas').getBoundingClientRect(), w = gr0.width, h = gr0.height; var gr = { left: Math.max(c.left + 8, Math.min(gr0.left, c.right - Math.min(w, 120) - 8)), top: Math.max(c.top + 8, Math.min(gr0.top, c.bottom - Math.min(h, 60) - 8)), width: w, height: h, right: gr0.right, bottom: gr0.bottom }; }""")
        declare gr
        document.querySelectorAll(".slot.hot").forEach(lambda x: x.classList.remove("hot"))
        n = nodeOf(own())
        t = d.target
        if (not t) or t.del:
            # dropped on the palette or outside: the blocks are thrown away
            pass
        elif d.kind == "rep":
            if t.slot:
                t.slot.__set(d.items[0])
                n.script = n.script.filter(lambda s: s.blocks.length)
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
        n.script = n.script.filter(lambda s: s.blocks.length)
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
        @arrow
        def _cbwlg8_410():
            if mini:
                mini.runStack(owner, st.blocks)
        setTimeout(_cbwlg8_410, 30)
    # right click: duplicate or delete a block, clean up the canvas
    ctx = None
    @arrow
    def _cbwlg8_411():
        if ctx:
            ctx.remove()
            ctx = None
    closeCtx = _cbwlg8_411
    @arrow
    def _cbwlg8_412(e):
        if ctx and (not ctx.contains(e.target)):
            closeCtx()
    document.addEventListener("pointerdown", _cbwlg8_412, True)
    @arrow
    def _cbwlg8_413(e):
        e.preventDefault()
        closeCtx()
        n = nodeOf(own())
        blk = e.target.closest(".blk")
        m = el("div", "ctx")
        @arrow
        def _cbwlg8_414(t, f):
            b = el("button", "", t)
            b.type = "button"
            @arrow
            def _cbwlg8_415():
                closeCtx()
                f()
            b.addEventListener("click", _cbwlg8_415)
            m.appendChild(b)
        add = _cbwlg8_414
        if blk and blk.__blk:
            const bb = blk.__blk
            const st = stackOfEl(blk)
            @arrow
            def _cbwlg8_416():
                copy = clone(bb.list.slice(bb.i))
                r = blk.getBoundingClientRect()
                c = cvPos({"left": r.left + 30, "top": r.top + 30})
                n.script.push({"x": c.x, "y": c.y, "blocks": copy})
                finish()
            add("Duplicate", _cbwlg8_416)
            @arrow
            def _cbwlg8_417():
                bb.list.splice(bb.i, 1)
                n.script = n.script.filter(lambda s: s.blocks.length)
                finish()
            add("Delete block", _cbwlg8_417)
            if ((st and (bb.list == st.blocks)) and (bb.i == 0)) and (st.blocks.length > 1):
                @arrow
                def _cbwlg8_418():
                    n.script = n.script.filter(lambda s: s != st)
                    finish()
                add("Delete whole stack", _cbwlg8_418)
        else:
            @arrow
            def _cbwlg8_419():
                y = 20
                @arrow
                def _cbwlg8_420(s):
                    s.x = 20
                    s.y = y
                    h = [*$("canvas-in").querySelectorAll(".stack")].find(lambda q: q.__stack == s)
                    y += ((h.getBoundingClientRect().height / zoom) if h else 60) + 24
                n.script.sort(lambda a, b: a.y - b.y).forEach(_cbwlg8_420)
                finish()
            add("Clean up blocks", _cbwlg8_419)
            add("Undo", lambda: goHist(-1))
            add("Redo", lambda: goHist(1))
        document.body.appendChild(m)
        m.style.left = Math.min(e.clientX, innerWidth - 190) + "px"
        m.style.top = Math.min(e.clientY, innerHeight - 140) + "px"
        ctx = m
    $("canvas").addEventListener("contextmenu", _cbwlg8_413)
    # ---------- Logic categories and toolbox: categories on the left, the blocks of the chosen category beside them ----------
    catSel = {"design": "UI", "logic": "Events", "code": "snip"}
    blockText = lambda k: (k + " ") + SPEC[k].parts.map(lambda p: p if ((typeof(p)) == "string") else p.key).join(" ")
    def drawLogicBox():
        p = $("tbody")
        keep = p.scrollTop
        q = $("q").value.trim().toLowerCase()
        p.textContent = ""
        cats = ORDER if q else [catSel.logic]
        any = False
        @arrow
        def _cbwlg8_421(cat):
            keys = Object.keys(SPEC).filter(lambda k: (SPEC[k].cat == cat) and (((not q) or blockText(k).toLowerCase().includes(q)) or cat.toLowerCase().includes(q)))
            vars = (cat == "Variables") and (not q)
            lists = (cat == "Lists") and (not q)
            if ((not keys.length) and (not vars)) and (not lists):
                return
            any = True
            h = el("h3", "bh", "<i></i>" + cat)
            h.style.setProperty("--cc", ("var(--c-" + cat) + ")")
            p.appendChild(h)
            if vars:
                const mk = el("button", "mkvar", "Make a variable")
                mk.type = "button"
                @arrow
                def _cbwlg8_422():
                    n = (prompt("Name of the new variable:") or "").trim().replace(regex("\\s+", "g"), "_")
                    if not n:
                        return
                    if not (n in proj.vars):
                        proj.vars[n] = 0
                    changed()
                mk.addEventListener("click", _cbwlg8_422)
                p.appendChild(mk)
                @arrow
                def _cbwlg8_423(name):
                    w = el("div", "pal-blk")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not (not proj.watch[name])
                    cb.title = "Show in the app"
                    @arrow
                    def _cbwlg8_424():
                        proj.watch[name] = cb.checked
                        changed(False)
                    cb.addEventListener("change", _cbwlg8_424)
                    x = {"t": "var", "name": name}
                    @arrow
                    def _cbwlg8_425():
                        pass
                    @arrow
                    def _cbwlg8_426():
                        pass
                    r = renderRep(x, own(), _cbwlg8_425, _cbwlg8_426)
                    r.__pal = {"make": lambda: {"t": "var", "name": name}}
                    w.append(cb, r)
                    p.appendChild(w)
                Object.keys(proj.vars).forEach(_cbwlg8_423)
            if lists:
                const mk = el("button", "mkvar", "Make a list")
                mk.type = "button"
                @arrow
                def _cbwlg8_427():
                    n = (prompt("Name of the new list:") or "").trim().replace(regex("\\s+", "g"), "_")
                    if not n:
                        return
                    if not (n in proj.vars):
                        proj.vars[n] = []
                    changed()
                mk.addEventListener("click", _cbwlg8_427)
                p.appendChild(mk)
                @arrow
                def _cbwlg8_428(name):
                    w = el("div", "pal-blk")
                    x = {"t": "var", "name": name}
                    @arrow
                    def _cbwlg8_429():
                        pass
                    @arrow
                    def _cbwlg8_430():
                        pass
                    r = renderRep(x, own(), _cbwlg8_429, _cbwlg8_430)
                    r.__pal = {"make": lambda: {"t": "var", "name": name}}
                    w.appendChild(r)
                    p.appendChild(w)
                Object.keys(proj.vars).filter(lambda n: Array.isArray(proj.vars[n])).forEach(_cbwlg8_428)
            @arrow
            def _cbwlg8_431(k):
                w = el("div", "pal-blk")
                sp = SPEC[k]
                if (sp.k == "rep") or (sp.k == "bool"):
                    const x = newBlock(k)
                    x.t = k
                    @arrow
                    def _cbwlg8_432():
                        pass
                    @arrow
                    def _cbwlg8_433():
                        pass
                    const r = renderRep(x, own(), _cbwlg8_432, _cbwlg8_433)
                    r.__pal = {"make": lambda: Object.assign(newBlock(k), {"t": k})}
                    w.appendChild(r)
                else:
                    @arrow
                    def _cbwlg8_434():
                        pass
                    const b = newBlock(k)
                    const e = renderBlock(b, [b], 0, own(), _cbwlg8_434)
                    e.__pal = {"make": lambda: newBlock(k)}
                    w.appendChild(e)
                p.appendChild(w)
            keys.forEach(_cbwlg8_431)
        cats.forEach(_cbwlg8_421)
        if not any:
            p.appendChild(el("p", "note", "No blocks match that."))
        p.scrollTop = keep
    @arrow
    def _cbwlg8_435():
        zoom = Math.min(1.6, +(zoom + 0.15).toFixed(2))
        drawScript()
    $("bzin").addEventListener("click", _cbwlg8_435)
    @arrow
    def _cbwlg8_436():
        zoom = Math.max(0.55, +(zoom - 0.15).toFixed(2))
        drawScript()
    $("bzout").addEventListener("click", _cbwlg8_436)
    # ---- 20-design.js ----
    # Omicron editor, part 4: the Design workspace. The stage is always DW x DH design pixels (16:9). It is only scaled to fit the window, so resizing panels never changes the app being designed.
    view = {"z": 1, "fit": True}
    multi = []
    mq = None
    # multi: the ids selected together (marquee or Shift+click); mq: the marquee being dragged
    selIds = lambda: multi if (multi.length > 1) else [sel]
    designRt = None
    Z = 1
    snapOn = True
    spaceDown = False
    dd = None
    rafId = 0
    pick = lambda id: $("screen").querySelector(("[data-nid=\"" + id) + "\"]")
    parentFree = lambda n: ((not (not n)) and (not (not n.parent))) and (arrangeOf(n.parent) == "free")
    def fitZoom():
        v = $("dview")
        w = v.clientWidth - 70
        h = v.clientHeight - 70
        if (w <= 0) or (h <= 0):
            return view.z
        return Math.max(0.1, Math.min(2, Math.min(w / DW, h / DH)))
    def applyZoom():
        Z = fitZoom() if view.fit else view.z
        st = $("stage")
        sw = $("swrap")
        st.style.transform = ("scale(" + Z) + ")"
        st.style.setProperty("--z", Z)
        sw.style.width = Math.round(DW * Z) + "px"
        sw.style.height = Math.round(DH * Z) + "px"
        $("zoomv").textContent = Math.round(Z * 100) + "%"
        $("fitb").classList.toggle("on", view.fit)
        $("snapb").classList.toggle("on", snapOn)
        drawOverlay()
    def zoomTo(z, keepFit):
        view.fit = not (not keepFit)
        view.z = Math.max(0.1, Math.min(4, z))
        applyZoom()
    def zoomStep(dir):
        steps = [0.1, 0.25, 0.33, 0.5, 0.67, 0.75, 1, 1.25, 1.5, 2, 3, 4]
        cur = Z
        let nz
        if dir > 0:
            nz = steps.find(lambda s: s > (cur + 0.01)) or 4
        else:
            nz = [*steps].reverse().find(lambda s: s < (cur - 0.01)) or 0.1
        zoomTo(nz)
    def drawDesign():
        if not proj:
            return
        if designRt:
            designRt.stop()
        @arrow
        def _cbwlg8_437():
            pass
        @arrow
        def _cbwlg8_438():
            pass
        designRt = OmiRT(clone(proj), $("screen"), {"design": True, "say": _cbwlg8_437, "error": _cbwlg8_438})
        $("screen").className = "design"
        drawOverlay()
    def relRect(e):
        sr = $("stage").getBoundingClientRect()
        r = e.getBoundingClientRect()
        return {"x": (r.left - sr.left) / Z, "y": (r.top - sr.top) / Z, "w": r.width / Z, "h": r.height / Z}
    def hit(x, y):
        for e in document.elementsFromPoint(x, y):
            if (e.dataset and e.dataset.nid) and $("screen").contains(e):
                return e.dataset.nid
        return None
    HANDLES = ["nw", "n", "ne", "e", "se", "s", "sw", "w"]
    def canResize(n):
        return ((isGeo(n) and (not isMod(n))) and (n.props.dim or parentFree(n))) and (not n.props.rot)
    def drawOverlay():
        ov = $("ov")
        ov.textContent = ""
        if (mode != "design") or (not proj):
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
            @arrow
            def _cbwlg8_439(id, i):
                t = pick(id)
                if not t:
                    return
                q = relRect(t)
                m = el("div", "selbox multi" + (" prime" if (id == sel) else ""))
                m.style.cssText = ((((((("left:" + q.x) + "px;top:") + q.y) + "px;width:") + q.w) + "px;height:") + q.h) + "px"
                ov.appendChild(m)
            multi.forEach(_cbwlg8_439)
            $("dinfo").textContent = multi.length + " objects selected: drag one to move them together, Shift+click adds or removes"
            return
        r = relRect(e)
        b = el("div", "selbox" + (" mod" if isMod(n) else ""))
        b.style.cssText = ((((((("left:" + r.x) + "px;top:") + r.y) + "px;width:") + r.w) + "px;height:") + r.h) + "px"
        b.appendChild(el("span", "sellbl", esc(nodeOf(tid).name)))
        if canResize(nodeOf(tid)):
            const flowOnly = not parentFree(nodeOf(tid))
            @arrow
            def _cbwlg8_440(h):
                d = el("i", "hnd h-" + h)
                d.dataset.h = h
                d.style.left = (0 if h.includes("w") else (r.w if h.includes("e") else (r.w / 2))) + "px"
                d.style.top = (0 if h.includes("n") else (r.h if h.includes("s") else (r.h / 2))) + "px"
                b.appendChild(d)
            HANDLES.filter(lambda h: (not flowOnly) or regex("^(e|s|se)$", "").test(h)).forEach(_cbwlg8_440)
        ov.appendChild(b)
    def designHint(n):
        if not n:
            return ""
        if isMod(n):
            return ((TYPES[n.type].name + " is a modifier: it changes ") + ((nodeOf(n.parent) or {}).name or "its parent")) + " and is not drawn in the app"
        if isGeo(n) and (not parentFree(n)):
            return ("This object follows its container (" + arrangeOf(n.parent)) + "). Set the container to Free to drag it around"
        return ""
    def guides(list):
        ov = $("ov")
        ov.querySelectorAll(".guide").forEach(lambda g: g.remove())
        @arrow
        def _cbwlg8_441(g):
            d = el("i", "guide " + g.axis)
            if g.axis == "x":
                d.style.left = g.pos + "px"
            else:
                d.style.top = g.pos + "px"
            ov.appendChild(d)
        list.forEach(_cbwlg8_441)
    # dragging objects onto another container makes them its children (and dragging them out onto the Screen or a parent frees them): the container under the pointer, never the object itself or something inside it
    def dropContainer(x, y, ids):
        dragEls = ids.map(pick).filter(Boolean)
        for e in document.elementsFromPoint(x, y):
            if (((not e.dataset) or (not e.dataset.nid)) or (not $("screen").contains(e))) or dragEls.some(lambda d: (d == e) or d.contains(e)):
                continue
            const t = nodeOf(e.dataset.nid)
            if (not t) or (not isCont(t)):
                continue
            if ids.every(lambda id: canParent(nodeOf(id), t)):
                return t.id
        return None
    def dropHint(id):
        $("ov").querySelectorAll(".droptgt").forEach(lambda x: x.remove())
        const e = id and pick(id)
        if not e:
            return
        q = relRect(e)
        b = el("div", "droptgt")
        b.style.cssText = ((((((("left:" + q.x) + "px;top:") + q.y) + "px;width:") + q.w) + "px;height:") + q.h) + "px"
        b.appendChild(el("span", "sellbl", "Drop inside " + esc(nodeOf(id).name)))
        $("ov").appendChild(b)
    def reparentOnCanvas(ids, parentId):
        @arrow
        def _cbwlg8_442(id):
            n = nodeOf(id)
            const e = pick(id)
            pe = pick(parentId)
            if ((not n) or (not e)) or (not pe):
                return
            q = relRect(e)
            pr = relRect(pe)
            an = n.props.anchor or {"x": 0, "y": 0}
            n.props.dim = {"xs": 0, "xo": Math.round(q.w), "ys": 0, "yo": Math.round(q.h)}
            # sizes become plain pixels so nothing jumps in the new parent
            n.props.pos = {"xs": 0, "xo": Math.round((q.x - pr.x) + (an.x * q.w)), "ys": 0, "yo": Math.round((q.y - pr.y) + (an.y * q.h))}
            n.parent = parentId
            proj.nodes = proj.nodes.filter(lambda x: x != n)
            proj.nodes.push(n)
        ids.forEach(_cbwlg8_442)
        closed.delete(parentId)
        sel = ids[ids.length - 1]
        multi = ids if (ids.length > 1) else []
        changed()
    def redraw():
        if rafId:
            return
        @arrow
        def _cbwlg8_443():
            rafId = 0
            drawDesign()
            if dd and dd.guides:
                guides(dd.guides)
            if dd and (dd.kind == "move"):
                dropHint(dd.target)
        rafId = requestAnimationFrame(_cbwlg8_443)
    # ---------- picking, moving and resizing with the mouse ----------
    @arrow
    def _cbwlg8_444(e):
        if (e.button != 0) or spaceDown:
            return
        h = e.target.dataset and e.target.dataset.h
        if h:
            return startResize(e, h)
        id = hit(e.clientX, e.clientY)
        rootId = proj.nodes[0].id
        if (e.shiftKey and id) and (id != rootId):
            # Shift+click adds or removes one object
            const cur = multi.slice() if (multi.length > 1) else [sel].filter(lambda x: x and (x != rootId))
            const i = cur.indexOf(id)
            if i >= 0:
                cur.splice(i, 1)
            else:
                cur.push(id)
            multi = cur if (cur.length > 1) else []
            sel = cur[cur.length - 1] if cur.length else rootId
            drawPane()
            drawOverlay()
            return
        if (not id) or (id == rootId):
            startMarquee(e)
            return
        # empty canvas: drag a selection rectangle
        if not ((multi.length > 1) and multi.includes(id)):
            multi = []
            if id != sel:
                select(id, True)
        startMove(e)
    $("ov").addEventListener("pointerdown", _cbwlg8_444)
    @arrow
    def _cbwlg8_445():
        if (sel and nodeOf(sel)) and (nodeOf(sel).type != "screen"):
            tab = "props"
            drawPane()
    $("ov").addEventListener("dblclick", _cbwlg8_445)
    @arrow
    def _cbwlg8_446(e):
        if dd:
            return
        ov = $("ov")
        ov.querySelectorAll(".hovbox").forEach(lambda x: x.remove())
        id = hit(e.clientX, e.clientY)
        if (not id) or (id == sel):
            return
        t = pick(id)
        if not t:
            return
        r = relRect(t)
        b = el("div", "hovbox")
        b.style.cssText = ((((((("left:" + r.x) + "px;top:") + r.y) + "px;width:") + r.w) + "px;height:") + r.h) + "px"
        ov.appendChild(b)
    $("ov").addEventListener("pointermove", _cbwlg8_446)
    @arrow
    def _cbwlg8_447():
        $("ov").querySelectorAll(".hovbox").forEach(lambda x: x.remove())
    $("ov").addEventListener("pointerleave", _cbwlg8_447)
    def startMove(e):
        @arrow
        def _cbwlg8_448(id):
            const n = nodeOf(id)
            return ((n and (not isMod(n))) and isGeo(n)) and parentFree(n)
        ids = selIds().filter(_cbwlg8_448)
        n = nodeOf(sel)
        if (not n) or (not ids.length):
            return
        @arrow
        def _cbwlg8_449(id):
            nn = nodeOf(id)
            nn.props.pos = nn.props.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
            return {"id": id, "xo": nn.props.pos.xo, "yo": nn.props.pos.yo}
        targets = ids.map(_cbwlg8_449)
        lead = sel if ids.includes(sel) else ids[0]
        t = pick(lead)
        if not t:
            return
        dd = {"kind": "move", "lead": lead, "targets": targets, "multi": ids.length > 1, "x": e.clientX, "y": e.clientY, "rect": relRect(t), "prect": relRect(t.parentElement), "sibs": [*t.parentElement.children].filter(lambda c: (((c != t) and c.dataset) and c.dataset.nid) and (not ids.includes(c.dataset.nid))).map(relRect), "moved": False, "guides": []}
        $("ov").querySelectorAll(".hovbox").forEach(lambda x: x.remove())
    # marquee: drag a rectangle on the empty canvas; every visible object it touches is selected (a child is left out when its parent is in, so the group moves as one)
    def startMarquee(e):
        sr = $("stage").getBoundingClientRect()
        mq = {"x0": (e.clientX - sr.left) / Z, "y0": (e.clientY - sr.top) / Z, "x": e.clientX, "y": e.clientY, "shift": e.shiftKey, "base": selIds().filter(lambda x: x != proj.nodes[0].id) if e.shiftKey else [], "moved": False}
    def marqueeHits(r):
        rootId = proj.nodes[0].id
        hits = []
        @arrow
        def _cbwlg8_450(e):
            id = e.dataset.nid
            n = nodeOf(id)
            if (((id == rootId) or (not n)) or isMod(n)) or (not isGeo(n)):
                return
            c = getComputedStyle(e)
            if (c.display == "none") or (c.visibility == "hidden"):
                return
            q = relRect(e)
            if (q.w <= 0) or (q.h <= 0):
                return
            if (((q.x < (r.x + r.w)) and ((q.x + q.w) > r.x)) and (q.y < (r.y + r.h))) and ((q.y + q.h) > r.y):
                hits.push(id)
        $("screen").querySelectorAll("[data-nid]").forEach(_cbwlg8_450)
        @arrow
        def _cbwlg8_451(id):
            p = nodeOf(id).parent
            while p:
                if set.has(p):
                    return False
                p = (nodeOf(p) or {}).parent
            return True
        set = new Set(hits)
        top = hits.filter(_cbwlg8_451)
        return top
    def startResize(e, h):
        n = nodeOf(sel)
        tid = n.parent if (n and isMod(n)) else sel
        tn = nodeOf(tid)
        t = pick(tid)
        if (not tn) or (not t):
            return
        p = tn.props
        r = relRect(t)
        if not p.dim:
            p.dim = {"xs": 0, "xo": Math.round(r.w), "ys": 0, "yo": Math.round(r.h)}
        p.pos = p.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
        dd = {"kind": "size", "h": h, "id": tid, "x": e.clientX, "y": e.clientY, "so": {"xo": p.dim.xo, "yo": p.dim.yo}, "po": {"xo": p.pos.xo, "yo": p.pos.yo}, "rect": r, "moved": False, "free": parentFree(tn), "guides": []}
        e.preventDefault()
        e.stopPropagation()
    @arrow
    def _cbwlg8_452(e):
        if mq:
            if (not mq.moved) and (Math.hypot(e.clientX - mq.x, e.clientY - mq.y) < 4):
                return
            mq.moved = True
            const sr = $("stage").getBoundingClientRect()
            const x1 = (e.clientX - sr.left) / Z
            const y1 = (e.clientY - sr.top) / Z
            const r = {"x": Math.min(mq.x0, x1), "y": Math.min(mq.y0, y1), "w": Math.abs(x1 - mq.x0), "h": Math.abs(y1 - mq.y0)}
            const ids = Array.from(new Set(mq.base.concat(marqueeHits(r))))
            multi = ids if (ids.length > 1) else []
            sel = ids[ids.length - 1] if ids.length else proj.nodes[0].id
            drawOverlay()
            const m = el("div", "marq")
            m.style.cssText = ((((((("left:" + r.x) + "px;top:") + r.y) + "px;width:") + r.w) + "px;height:") + r.h) + "px"
            $("ov").appendChild(m)
            return
        if not dd:
            return
        dx = (e.clientX - dd.x) / Z
        dy = (e.clientY - dd.y) / Z
        if (not dd.moved) and ((Math.hypot(dx, dy) * Z) < 3):
            return
        dd.moved = True
        if dd.kind == "move":
            dd.guides = []
            if (snapOn and (not e.altKey)) and (not dd.multi):
                const T = 6 / Z
                const r = dd.rect
                const pr = dd.prect
                const xs = [pr.x, pr.x + (pr.w / 2), pr.x + pr.w]
                const ys = [pr.y, pr.y + (pr.h / 2), pr.y + pr.h]
                @arrow
                def _cbwlg8_453(s):
                    xs.push(s.x, s.x + (s.w / 2), s.x + s.w)
                    ys.push(s.y, s.y + (s.h / 2), s.y + s.h)
                dd.sibs.forEach(_cbwlg8_453)
                @arrow
                def _cbwlg8_454(lines, a, size):
                    bd = T + 1
                    bs = None
                    @arrow
                    def _cbwlg8_456(edge):
                        @arrow
                        def _cbwlg8_457(l):
                            d = l - edge
                            if Math.abs(d) < Math.abs(bd):
                                bd = d
                                bs = l
                        return lines.forEach(_cbwlg8_457)
                    [a, a + (size / 2), a + size].forEach(_cbwlg8_456)
                    return None if ((bs is null) or (Math.abs(bd) > T)) else {"d": bd, "at": bs}
                const best = _cbwlg8_454
                const bx = best(xs, r.x + dx, r.w)
                const by = best(ys, r.y + dy, r.h)
                if bx:
                    dx += bx.d
                    dd.guides.push({"axis": "x", "pos": bx.at})
                if by:
                    dy += by.d
                    dd.guides.push({"axis": "y", "pos": by.at})
            @arrow
            def _cbwlg8_458(t):
                pp = nodeOf(t.id).props.pos
                pp.xo = Math.round(t.xo + dx)
                pp.yo = Math.round(t.yo + dy)
            dd.targets.forEach(_cbwlg8_458)
            const tg = dropContainer(e.clientX, e.clientY, dd.targets.map(lambda t: t.id))
            dd.target = tg if (tg and (tg != nodeOf(dd.lead).parent)) else None
        else:
            const tn = nodeOf(dd.id)
            const p = tn.props
            const h = dd.h
            const ax = (p.anchor or {}).x or 0
            const ay = (p.anchor or {}).y or 0
            let w = dd.so.xo
            let ht = dd.so.yo
            let px = dd.po.xo
            let py = dd.po.yo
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
            if ((dd.rect.w + (w - dd.so.xo)) < 8) or ((dd.rect.h + (ht - dd.so.yo)) < 8):
                return
            p.dim.xo = Math.round(w)
            p.dim.yo = Math.round(ht)
            if dd.free:
                p.pos.xo = Math.round(px)
                p.pos.yo = Math.round(py)
        store()
        redraw()
    window.addEventListener("pointermove", _cbwlg8_452)
    @arrow
    def _cbwlg8_459():
        if mq:
            const m = mq
            mq = None
            $("ov").querySelectorAll(".marq").forEach(lambda x: x.remove())
            if not m.moved:
                multi = []
                select(proj.nodes[0].id, True)
            else:
                if (not multi.length) and (not m.base.length):
                    multi = []
                    sel = proj.nodes[0].id
                drawPane()
                drawOverlay()
            return
        if not dd:
            return
        d = dd
        dd = None
        $("ov").querySelectorAll(".guide").forEach(lambda g: g.remove())
        $("ov").querySelectorAll(".droptgt").forEach(lambda x: x.remove())
        if (d.moved and (d.kind == "move")) and d.target:
            reparentOnCanvas(d.targets.map(lambda t: t.id), d.target)
            return
        if d.moved:
            snap()
            if tab == "props":
                drawPane()
            drawOverlay()
    window.addEventListener("pointerup", _cbwlg8_459)
    # pan: hold Space and drag, or drag with the middle button
    pan = None
    @arrow
    def _cbwlg8_460(e):
        if (e.button == 1) or (spaceDown and (e.button == 0)):
            e.preventDefault()
            e.stopPropagation()
            const v = $("dview")
            pan = {"x": e.clientX, "y": e.clientY, "l": v.scrollLeft, "t": v.scrollTop}
            v.classList.add("panning")
    $("dview").addEventListener("pointerdown", _cbwlg8_460, True)
    @arrow
    def _cbwlg8_461(e):
        if not pan:
            return
        v = $("dview")
        v.scrollLeft = pan.l - (e.clientX - pan.x)
        v.scrollTop = pan.t - (e.clientY - pan.y)
    window.addEventListener("pointermove", _cbwlg8_461)
    @arrow
    def _cbwlg8_462():
        if pan:
            pan = None
            $("dview").classList.remove("panning")
    window.addEventListener("pointerup", _cbwlg8_462)
    @arrow
    def _cbwlg8_463(e):
        if not (e.ctrlKey or e.metaKey):
            return
        e.preventDefault()
        zoomTo(Z * (1.1 if (e.deltaY < 0) else (1 / 1.1)))
    $("dview").addEventListener("wheel", _cbwlg8_463, {"passive": False})
    @arrow
    def _cbwlg8_464(e):
        if ((mode != "design") or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName)) or (not $("testmode").hidden):
            return
        if e.code == "Space":
            spaceDown = True
            $("dview").classList.add("grab")
            e.preventDefault()
            return
        n = nodeOf(sel)
        if not n:
            return
        if ((e.key == "Delete") or (e.key == "Backspace")) and (n.type != "screen"):
            e.preventDefault()
            const ids = selIds().filter(lambda x: x != proj.nodes[0].id)
            multi = []
            @arrow
            def _cbwlg8_465(x):
                if nodeOf(x):
                    delNode(x)
            ids.forEach(_cbwlg8_465)
            return
        d = {"ArrowLeft": [-1, 0], "ArrowRight": [1, 0], "ArrowUp": [0, -1], "ArrowDown": [0, 1]}[e.key]
        if d:
            @arrow
            def _cbwlg8_466(x):
                q = nodeOf(x)
                return ((q and isGeo(q)) and (not isMod(q))) and parentFree(q)
            const ids = selIds().filter(_cbwlg8_466)
            if ids.length:
                e.preventDefault()
                const k = 10 if e.shiftKey else 1
                @arrow
                def _cbwlg8_467(x):
                    q = nodeOf(x)
                    q.props.pos = q.props.pos or {"xs": 0, "xo": 0, "ys": 0, "yo": 0}
                    q.props.pos.xo += d[0] * k
                    q.props.pos.yo += d[1] * k
                ids.forEach(_cbwlg8_467)
                store()
                snapSoon()
                drawDesign()
                if tab == "props":
                    drawPane()
    document.addEventListener("keydown", _cbwlg8_464)
    @arrow
    def _cbwlg8_468(e):
        if e.code == "Space":
            spaceDown = False
            $("dview").classList.remove("grab")
    document.addEventListener("keyup", _cbwlg8_468)
    $("zin").addEventListener("click", lambda: zoomStep(1))
    $("zout").addEventListener("click", lambda: zoomStep(-1))
    @arrow
    def _cbwlg8_469():
        view.fit = True
        applyZoom()
    $("fitb").addEventListener("click", _cbwlg8_469)
    $("zoomv").addEventListener("click", lambda: zoomTo(1))
    @arrow
    def _cbwlg8_470():
        snapOn = not snapOn
        applyZoom()
        say("Snapping to guides is on" if snapOn else "Snapping is off")
    $("snapb").addEventListener("click", _cbwlg8_470)
    if window.ResizeObserver:
        @arrow
        def _cbwlg8_471():
            if mode == "design":
                if view.fit:
                    applyZoom()
        new ResizeObserver(_cbwlg8_471).observe($("dview"))
    # ---------- picking things from the toolbox: click adds, dragging drops where you let go ----------
    def targetFor(type, id):
        T = TYPES[type]
        n = nodeOf(id)
        while n:
            if T.kind == "modifier":
                if (not isMod(n)) and (isCont(n) if (T.attach == "container") else isGeo(n)):
                    return n.id
            elif isCont(n):
                return n.id
            n = nodeOf(n.parent)
        return None if (T.kind == "modifier") else proj.nodes[0].id
    def addFromCard(type, dropId, at):
        T = TYPES[type]
        par = targetFor(type, dropId or sel)
        if not par:
            say(((T.name + " goes inside a ") + ("Frame or Screen" if (T.attach == "container") else "component")) + ": pick one first")
            return
        if T.kind == "modifier":
            const have = kidsOf(par).find(lambda k: k.type == type)
            if have:
                sel = have.id
                say((nodeOf(par).name + " already has a ") + T.name)
                renderAll()
                return
        pos = None
        if at and T.geo:
            const pe = pick(par)
            if pe:
                const pr = relRect(pe)
                const sr = $("stage").getBoundingClientRect()
                pos = {"x": ((at.x - sr.left) / Z) - pr.x, "y": ((at.y - sr.top) / Z) - pr.y}
        addNode(type, par, pos)
        closed.delete(par)
        changed()
    cardDrag = None
    @arrow
    def _cbwlg8_472(e):
        c = e.target.closest and e.target.closest(".ctype[data-type]")
        if ((not c) or (e.button != 0)) or (mode != "design"):
            return
        cardDrag = {"type": c.dataset.type, "x": e.clientX, "y": e.clientY, "ghost": None, "c": c}
    document.addEventListener("pointerdown", _cbwlg8_472)
    @arrow
    def _cbwlg8_473(e):
        if not cardDrag:
            return
        if (not cardDrag.ghost) and (Math.hypot(e.clientX - cardDrag.x, e.clientY - cardDrag.y) > 5):
            const g = el("div", "dragghost", ic(TYPES[cardDrag.type].icon) + esc(TYPES[cardDrag.type].name))
            document.body.appendChild(g)
            app.appendChild(g)
            cardDrag.ghost = g
        if cardDrag.ghost:
            cardDrag.ghost.style.left = (e.clientX + 12) + "px"
            cardDrag.ghost.style.top = (e.clientY + 12) + "px"
            const r = $("dview").getBoundingClientRect()
            $("dview").classList.toggle("dropon", (((e.clientX > r.left) and (e.clientX < r.right)) and (e.clientY > r.top)) and (e.clientY < r.bottom))
    window.addEventListener("pointermove", _cbwlg8_473)
    @arrow
    def _cbwlg8_474(e):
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
        if (((e.clientX > r.left) and (e.clientX < r.right)) and (e.clientY > r.top)) and (e.clientY < r.bottom):
            const sr = $("stage").getBoundingClientRect()
            const inStage = (((e.clientX > sr.left) and (e.clientX < sr.right)) and (e.clientY > sr.top)) and (e.clientY < sr.bottom)
            const id = hit(e.clientX, e.clientY) if inStage else None
            addFromCard(d.type, id, {"x": e.clientX, "y": e.clientY} if inStage else None)
    window.addEventListener("pointerup", _cbwlg8_474)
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
            const r = document.querySelector(".xrow.on")
            if r and r.scrollIntoView:
                r.scrollIntoView({"block": "nearest"})
    # ---------- category bar ----------
    def drawCats():
        box = $("cats")
        box.textContent = ""
        list = designCats().map(lambda c: {"id": c.id, "name": c.name, "icon": c.icon, "neutral": c.neutral}) if (mode == "design") else ([{"id": "snip", "name": "Snippets", "icon": "code"}, {"id": "obj", "name": "Objects", "icon": "explorer"}, {"id": "ref", "name": "Reference", "icon": "help"}] if (mode == "code") else ORDER.map(lambda c: {"id": c, "name": c, "icon": c, "color": ("var(--c-" + c) + ")"}))
        if not list.some(lambda c: c.id == catSel[mode]):
            catSel[mode] = list[0].id
        @arrow
        def _cbwlg8_475(c):
            b = el("button", ("cat" + (" on" if (c.id == catSel[mode]) else "")) + (" neutral" if c.neutral else ""), ((("<span class=\"ci\">" + ic(c.icon)) + "</span><span>") + esc(c.name)) + "</span>")
            b.type = "button"
            if c.color:
                b.style.setProperty("--cc", c.color)
            b.title = c.name
            @arrow
            def _cbwlg8_476():
                catSel[mode] = c.id
                $("q").value = ""
                drawCats()
                drawToolbox()
            b.addEventListener("click", _cbwlg8_476)
            box.appendChild(b)
        list.forEach(_cbwlg8_475)
    # ---------- toolbox ----------
    foldedSecs = new Set()
    def drawToolbox():
        if mode == "code":
            return drawCodeBox()
        $("tbtitle").textContent = "Components" if (mode == "design") else "Blocks"
        $("q").placeholder = "Search components..." if (mode == "design") else "Search blocks..."
        if mode == "logic":
            return drawLogicBox()
        body = $("tbody")
        keep = body.scrollTop
        q = $("q").value.trim().toLowerCase()
        body.textContent = ""
        all = Object.keys(TYPES).filter(lambda k: not TYPES[k].hidden)
        @arrow
        def _cbwlg8_477(keys, into):
            g = el("div", "cards")
            @arrow
            def _cbwlg8_478(k):
                T = TYPES[k]
                c = el("button", "card ctype" + (" mod" if (T.kind == "modifier") else ""), ((("<span class=\"ci\">" + ic(T.icon)) + "</span><span class=\"cn\">") + esc(T.name)) + "</span>")
                c.type = "button"
                c.dataset.type = k
                c.title = ((T.name + ": ") + (T.tip or "")) + (" (a modifier, not drawn in the app)" if (T.kind == "modifier") else "")
                g.appendChild(c)
            keys.forEach(_cbwlg8_478)
            into.appendChild(g)
        cards = _cbwlg8_477
        if q:
            let any = False
            @arrow
            def _cbwlg8_479(c):
                const keys = all.filter(lambda k: (TYPES[k].cat == c.id) and ((TYPES[k].name + " ") + (TYPES[k].tip or "")).toLowerCase().includes(q))
                if not keys.length:
                    return
                any = True
                body.appendChild(el("h3", "sec static", esc(c.name)))
                cards(keys, body)
            designCats().forEach(_cbwlg8_479)
            if not any:
                body.appendChild(el("p", "note", "No components match that."))
        else:
            const cat = designCats().find(lambda c: c.id == catSel.design)
            if not cat:
                return
            if cat.neutral:
                body.appendChild(el("p", "note modnote", "Modifiers are not drawn in your app. Each one changes the object it is inside, and shows up in the Explorer."))
            const keys = all.filter(lambda k: TYPES[k].cat == cat.id)
            const groups = []
            @arrow
            def _cbwlg8_480(k):
                g = TYPES[k].group or "Basic"
                if not groups.includes(g):
                    groups.push(g)
            keys.forEach(_cbwlg8_480)
            @arrow
            def _cbwlg8_481(g):
                id = (cat.id + "/") + g
                folded = foldedSecs.has(id)
                h = el("button", "sec" + (" fold" if folded else ""), ic("chevD") + esc(g))
                h.type = "button"
                @arrow
                def _cbwlg8_482():
                    if folded:
                        foldedSecs.delete(id)
                    else:
                        foldedSecs.add(id)
                    drawToolbox()
                h.addEventListener("click", _cbwlg8_482)
                body.appendChild(h)
                if not folded:
                    cards(keys.filter(lambda k: (TYPES[k].group or "Basic") == g), body)
            groups.forEach(_cbwlg8_481)
        body.scrollTop = keep
    $("q").addEventListener("input", lambda: drawToolbox())
    # ---------- right panel ----------
    def drawPane():
        box = $("pane")
        keep = box.scrollTop
        box.textContent = ""
        [*$("tabs").children].forEach(lambda b: b.classList.toggle("on", b.dataset.t == tab))
        if tab == "explorer":
            drawExplorer(box)
        else:
            drawProps(box)
        box.scrollTop = keep
    @arrow
    def _cbwlg8_483(e):
        b = e.target.closest("button")
        if b:
            tab = b.dataset.t
            drawPane()
    $("tabs").addEventListener("click", _cbwlg8_483)
    def drawExplorer(box):
        @arrow
        def _cbwlg8_484(n, depth):
            kids = kidsOf(n.id)
            T = TYPES[n.type] or {"name": n.type, "icon": "frame"}
            shut = closed.has(n.id)
            r = el("div", ("xrow" + (" on" if ((n.id == sel) or multi.includes(n.id)) else "")) + (" mod" if isMod(n) else ""))
            r.style.paddingLeft = (6 + (depth * 16)) + "px"
            r.dataset.id = n.id
            tg = el("button", "tg" + ("" if kids.length else " none"), ic("chevR" if shut else "chevD") if kids.length else "")
            tg.type = "button"
            tg.tabIndex = -1
            @arrow
            def _cbwlg8_485(e):
                e.stopPropagation()
                if shut:
                    closed.delete(n.id)
                else:
                    closed.add(n.id)
                drawPane()
            tg.addEventListener("click", _cbwlg8_485)
            r.appendChild(tg)
            r.appendChild(el("span", "xi", ic(T.icon)))
            r.appendChild(el("span", "xn", esc(n.name)))
            r.appendChild(el("span", "xt", "Modifier" if isMod(n) else esc(T.name)))
            if n.type != "screen":
                const acts = el("span", "xa")
                js(r"""[['chevU', 'Move up', () => moveNode(n.id, -1)], ['chevD', 'Move down', () => moveNode(n.id, 1)], ['trash', 'Delete', () => delNode(n.id)]].forEach(([i, t, f]) => { const b = el('button', '', ic(i)); b.type = 'button'; b.title = t; b.addEventListener('click', (e) => { e.stopPropagation(); f(); }); acts.appendChild(b); });""")
                r.appendChild(acts)
            @arrow
            def _cbwlg8_486():
                if xdnd and xdnd.moved:
                    return
                select(n.id)
            r.addEventListener("click", _cbwlg8_486)
            r.addEventListener("pointerdown", lambda e: startXDrag(e, n))
            box.appendChild(r)
            if not shut:
                kids.forEach(lambda k: row(k, depth + 1))
        row = _cbwlg8_484
        row(proj.nodes[0], 0)
    # ---------- properties ----------
    secFolded = new Set()
    @arrow
    def _cbwlg8_487():
        store()
        snapSoon()
        if mode == "design":
            drawDesign()
        drawMini()
    liveUpdate = _cbwlg8_487
    def fieldRow(label, inp, cls):
        f = el("div", "fld" + ((" " + cls) if cls else ""))
        f.appendChild(el("label", "", esc(label)))
        f.appendChild(inp)
        return f
    def numIn(get, set, o):
        i = el("input")
        i.type = "number"
        if o and o.step:
            i.step = o.step
        if o and (o.min != None):
            i.min = o.min
        if o and (o.max != None):
            i.max = o.max
        i.value = get()
        @arrow
        def _cbwlg8_488():
            v = parseFloat(i.value)
            set(v if isFinite(v) else 0)
        i.addEventListener("input", _cbwlg8_488)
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
        @arrow
        def _cbwlg8_489():
            v = ni.value.trim().replace(regex("\\s+", "g"), "_") or n.name
            n.name = uniqueName(v) if proj.nodes.some(lambda x: (x != n) and (x.name == v)) else v
            changed()
        ni.addEventListener("change", _cbwlg8_489)
        head.appendChild(ni)
        if n.type != "screen":
            const dup = el("button", "tb mini", ic("copy"))
            dup.type = "button"
            dup.title = "Duplicate"
            dup.addEventListener("click", lambda: duplicate(n.id))
            head.appendChild(dup)
        box.appendChild(head)
        box.appendChild(el("div", "ptype" + (" mod" if isMod(n) else ""), ((("Modifier on " + esc((nodeOf(n.parent) or {}).name)) + ": ") + esc(T.tip or "")) if isMod(n) else (esc(T.name) + " · Component")))
        sections = {}
        order = ["Appearance", "Layout", "Behavior"]
        @arrow
        def _cbwlg8_490(d):
            o = d[4] or {}
            if o.show and (not o.show(n.props, n)):
                return
            js(r"""(sections[d[3] || 'Behavior'] = sections[d[3] || 'Behavior'] || []).push(d);""")
        SCHEMA[n.type].forEach(_cbwlg8_490)
        if isGeo(n) and (not isMod(n)):
            js(r"""(sections.Layout = sections.Layout || []).unshift(['__geo']);""")
        @arrow
        def _cbwlg8_491(sec):
            rows = sections[sec]
            if (not rows) or (not rows.length):
                return
            folded = secFolded.has(sec)
            h = el("button", "psec" + (" fold" if folded else ""), ic("chevD") + sec)
            h.type = "button"
            @arrow
            def _cbwlg8_492():
                if folded:
                    secFolded.delete(sec)
                else:
                    secFolded.add(sec)
                drawPane()
            h.addEventListener("click", _cbwlg8_492)
            box.appendChild(h)
            if folded:
                return
            wrap = el("div", "pbody")
            box.appendChild(wrap)
            @arrow
            def _cbwlg8_493(d):
                if d[0] == "__geo":
                    geoEditor(wrap, n)
                else:
                    wrap.appendChild(propField(n, d))
            rows.forEach(_cbwlg8_493)
        order.concat(Object.keys(sections).filter(lambda k: not order.includes(k))).forEach(_cbwlg8_491)
        ev = T.events or []
        if ev.length and (not isMod(n)):
            const eh = el("button", "psec", ic("chevD") + "Events (code)")
            eh.type = "button"
            eh.style.cursor = "default"
            box.appendChild(eh)
            const eb = el("div", "pbody evs")
            @arrow
            def _cbwlg8_494(e):
                fname = (identOfName(n.name) + "_") + e[0]
                has = units().some(lambda u: new RegExp(("^def[ \\t]+" + fname) + "\\(", "m").test(u.code))
                r = el("div", "evrow")
                r.appendChild(el("span", "evn", ((("<b>" + esc(e[1])) + "</b><em>") + esc(fname)) + "()</em>"))
                b = el("button", "evb" + (" has" if has else ""), ic("Code") + ("Go to code" if has else "Write code"))
                b.type = "button"
                b.title = ("Jump to " + fname) if has else (("Add def " + fname) + "() to your code")
                b.addEventListener("click", lambda: writeHandler(n.id, e[0]))
                r.appendChild(b)
                eb.appendChild(r)
            ev.forEach(_cbwlg8_494)
            box.appendChild(eb)
        if ev.length or (not isMod(n)):
            box.appendChild(el("p", "note", (((("This object can start scripts when it <b>" + ev.map(lambda e: e[1]).join("</b> or <b>")) + "</b>. ") if ev.length else "") + ("" if isMod(n) else "Open <b>Logic</b> to give it scripts.")) + (" Turn on <b>Keydown</b> to write the text in Keydown (<code>**bold**</code>, <code>#C#chips#</code>)." if (n.type == "label") else "")))
    def propField(n, d):
        js(r"""const [key, label, kind, , o0] = d, o = o0 || {}, p = n.props, redraw = () => liveUpdate();""")
        declare key, label, kind, o0, o, p, redraw
        let inp
        val = lambda: (o.def if (o.def != None) else "") if (p[key] == None) else p[key]
        if Array.isArray(kind):
            inp = el("select")
            @arrow
            def _cbwlg8_495(x):
                op = el("option", "", x)
                op.value = x
                if p[key] == x:
                    op.selected = True
                inp.appendChild(op)
            kind.forEach(_cbwlg8_495)
            @arrow
            def _cbwlg8_496():
                p[key] = inp.value
                redraw()
            inp.addEventListener("change", _cbwlg8_496)
        elif kind == "bool":
            const w = el("label", "switch")
            inp = el("input")
            inp.type = "checkbox"
            inp.checked = (p[key] != False) if ((key == "visible") or (key == "enabled")) else (not (not p[key]))
            @arrow
            def _cbwlg8_497():
                p[key] = inp.checked
                redraw()
            inp.addEventListener("change", _cbwlg8_497)
            w.append(inp, el("i"))
            return fieldRow(label, w, "row-sw")
        elif kind == "color":
            const w = el("div", "colorbox")
            inp = el("input")
            inp.type = "color"
            const hex = p[key] if regex("^#[0-9a-f]{6}$", "i").test(p[key] or "") else "#ffffff"
            inp.value = hex
            const t = el("input", "hex")
            t.value = (p[key] or "").toUpperCase()
            t.placeholder = "none"
            t.spellcheck = False
            @arrow
            def _cbwlg8_498():
                p[key] = inp.value
                t.value = inp.value.toUpperCase()
                redraw()
            inp.addEventListener("input", _cbwlg8_498)
            @arrow
            def _cbwlg8_499():
                v = t.value.trim()
                if (v == "") or regex("^#[0-9a-f]{6}$", "i").test(v):
                    p[key] = v
                    if v:
                        inp.value = v
                    redraw()
                else:
                    t.value = (p[key] or "").toUpperCase()
            t.addEventListener("change", _cbwlg8_499)
            w.append(inp, t)
            return fieldRow(label, w)
        elif kind == "num":
            @arrow
            def _cbwlg8_500(v):
                p[key] = v
                redraw()
            inp = numIn(val, _cbwlg8_500, o)
        elif kind == "opt":
            inp = el("input")
            inp.type = "number"
            inp.placeholder = "none"
            inp.value = "" if (p[key] == None) else p[key]
            @arrow
            def _cbwlg8_501():
                p[key] = "" if (inp.value == "") else parseFloat(inp.value)
                redraw()
            inp.addEventListener("input", _cbwlg8_501)
        elif kind == "area":
            inp = el("textarea")
            inp.value = "" if (p[key] == None) else p[key]
            @arrow
            def _cbwlg8_502():
                p[key] = inp.value
                redraw()
            inp.addEventListener("input", _cbwlg8_502)
        elif kind == "stylepick":
            const list = LABEL_STYLES if (o.styles == "label") else (INPUT_STYLES if (o.styles == "input") else FRAME_STYLES)
            const key2 = key
            const g = el("div", "stylepick")
            @arrow
            def _cbwlg8_503(st):
                const t = el("button", ("sp-tile" + (" on" if ((p[key2] or "") == st[0]) else "")) + (" dk" if st[2] else ""), ("<span class=\"sp-pv\"></span><em>" + esc(st[1])) + "</em>")
                t.type = "button"
                t.title = st[1]
                pv = t.firstChild
                ac = p.accent or "#4c97ff"
                if o.styles == "label":
                    const d = el("div", "rt-label" + ((" rt-ls-" + st[0]) if st[0] else ""), "<div class=\"rt-lt\">Aa Text</div>")
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                elif o.styles == "input":
                    const d = el("div", "rt-input" + ((" rt-is-" + st[0]) if st[0] else ""), "Type here")
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                else:
                    const d = el("div", "rt-box" + ((" rt-fs-" + st[0]) if st[0] else ""))
                    d.style.setProperty("--ac", ac)
                    pv.appendChild(d)
                @arrow
                def _cbwlg8_504():
                    p[key2] = st[0]
                    if st[0] and (not p.accent):
                        p.accent = "#4c97ff"
                    changed()
                t.addEventListener("click", _cbwlg8_504)
                g.appendChild(t)
            list.forEach(_cbwlg8_503)
            return fieldRow(label, g, "fld-wide")
        elif kind == "arrange":
            const a = arrangeOf(n.id)
            if (a == "list") or (a == "grid"):
                inp = el("div", "static", "Set by its " + ("ListLayout" if (a == "list") else "GridLayout"))
                return fieldRow(label, inp)
            inp = el("select")
            js(r"""[['true', 'Free (scale + offset)'], ['false', 'Stack (row or column)']].forEach(([v, t]) => { const op = el('option', '', t); op.value = v; op.selected = (p.free === true) === (v === 'true'); inp.appendChild(op); });""")
            @arrow
            def _cbwlg8_505():
                p.free = inp.value == "true"
                changed()
            inp.addEventListener("change", _cbwlg8_505)
        else:
            inp = el("input")
            inp.value = "" if (p[key] == None) else p[key]
            @arrow
            def _cbwlg8_506():
                p[key] = inp.value
                redraw()
            inp.addEventListener("input", _cbwlg8_506)
        return fieldRow(label, inp)
    # Position and Size: Scale is a share of the parent (50 = half), Offset is pixels. The result is scale% of the parent + offset px, for each direction.
    def geoEditor(wrap, n):
        p = n.props
        free = parentFree(n)
        hasSize = not (not p.dim)
        @arrow
        def _cbwlg8_507(title, key, ax, hint):
            g = el("div", "udim")
            g.appendChild(el("div", "ut", title + ((("<small>" + hint) + "</small>") if hint else "")))
            js(r"""ax.forEach(([lab, sk, ok]) => {
      const r = el('div', 'ur'), o = () => p[key] || (p[key] = key === 'dim' ? ensureSize(n) : { xs: 0, xo: 0, ys: 0, yo: 0 });
      r.appendChild(el('b', '', lab));
      const si = el('input'); si.type = 'number'; si.step = 5; si.title = lab + ' scale: a share of the parent, in percent'; si.value = p[key] ? Math.round(p[key][sk] * 10000) / 100 : ''; si.placeholder = key === 'dim' ? 'auto' : '0'; si.addEventListener('input', () => { o()[sk] = (parseFloat(si.value) || 0) / 100; liveUpdate(); drawOverlay(); });
      const oi = el('input'); oi.type = 'number'; oi.title = lab + ' offset: pixels'; oi.value = p[key] ? p[key][ok] : ''; oi.placeholder = key === 'dim' ? 'auto' : '0'; oi.addEventListener('input', () => { o()[ok] = parseFloat(oi.value) || 0; liveUpdate(); drawOverlay(); });
      r.append(si, el('span', 'u', '%'), oi, el('span', 'u', 'px')); g.appendChild(r);
    });""")
            return g
        udim = _cbwlg8_507
        if free:
            wrap.appendChild(udim("Position", "pos", [["X", "xs", "xo"], ["Y", "ys", "yo"]], "scale % of the parent + offset px"))
        else:
            wrap.appendChild(el("p", "note slim", ("Position comes from the container (" + arrangeOf(n.parent)) + ")."))
        wrap.appendChild(udim("Size", "dim", [["W", "xs", "xo"], ["H", "ys", "yo"]], "" if hasSize else "automatic until you type"))
        if hasSize:
            const b = el("button", "linkbtn", "Back to automatic size")
            b.type = "button"
            @arrow
            def _cbwlg8_508():
                del p.dim
                changed()
            b.addEventListener("click", _cbwlg8_508)
            wrap.appendChild(b)
        if free:
            const an = p.anchor or {"x": 0, "y": 0}
            const a = el("div", "anchor")
            a.appendChild(el("span", "al", "Anchor"))
            const grid = el("div", "agrid")
            @arrow
            def _cbwlg8_511(y):
                @arrow
                def _cbwlg8_512(x):
                    const b = el("button", "on" if ((an.x == x) and (an.y == y)) else "")
                    b.type = "button"
                    b.title = (("Anchor point " + x) + ", ") + y
                    @arrow
                    def _cbwlg8_513():
                        p.anchor = {"x": x, "y": y}
                        changed()
                    b.addEventListener("click", _cbwlg8_513)
                    grid.appendChild(b)
                return [0, 0.5, 1].forEach(_cbwlg8_512)
            [0, 0.5, 1].forEach(_cbwlg8_511)
            a.appendChild(grid)
            a.appendChild(el("span", "ah", "The point of the object that sits on its position"))
            wrap.appendChild(a)
        @arrow
        def _cbwlg8_514(v):
            p.rot = v
            liveUpdate()
            drawOverlay()
        ri = numIn(lambda: p.rot or 0, _cbwlg8_514, {"step": 5})
        wrap.appendChild(fieldRow("Rotation (°)", ri))
    def ensureSize(n):
        const e = pick(n.id)
        r = relRect(e) if e else {"w": 100, "h": 40}
        return {"xs": 0, "xo": Math.round(r.w), "ys": 0, "yo": Math.round(r.h)}
    def duplicate(id):
        @arrow
        def _cbwlg8_515(n, parent):
            const c = clone(n)
            js(r"""c.id = 'n' + (uidN++);""")
            c.name = uniqueName(n.name.replace(regex("\\d+$", ""), "") or n.name)
            c.parent = parent
            if c.props.pos and (parent == n.parent):
                c.props.pos.xo += 20
                c.props.pos.yo += 20
            map[n.id] = c.id
            proj.nodes.push(c)
            kidsOf(n.id).forEach(lambda k: add(k, c.id))
            return c
        map = {}
        add = _cbwlg8_515
        n = nodeOf(id)
        if (not n) or (n.type == "screen"):
            return
        c = add(n, n.parent)
        sel = c.id
        changed()
    # ---------- Explorer drag and drop: drop ON a row to make the object its child, between rows to reorder, anywhere out of a container to move it up a level ----------
    xdnd = None
    # may `src` live inside `parent`? (components go inside containers; a modifier only inside the kind of object it works on, once each; nothing inside itself)
    def canParent(src, parent):
        if (not parent) or (src.id == parent.id):
            return False
        cfor let p = parent; p; p = nodeOf(p.parent):
            if p.id == src.id:
                return False
        # not inside its own descendants
        T = TYPES[src.type]
        if isMod(parent):
            return False
        if T.kind == "modifier":
            if not (isCont(parent) if (T.attach == "container") else isGeo(parent)):
                return False
            return not kidsOf(parent.id).some(lambda k: (k.type == src.type) and (k.id != src.id))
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
        into = lambda: {"kind": "into", "parent": t, "row": row} if canParent(src, t) else None
        if t.id == rootId:
            return into()
        # the Screen has no siblings: only "into"
        if (f < 0.27) or (f > 0.73):
            const par = nodeOf(t.parent)
            if not canParent(src, par):
                return None
            return {"kind": "before" if (f < 0.27) else "after", "parent": par, "ref": t, "row": row}
        return into()
    def startXDrag(e, n):
        if ((e.button != 0) or e.target.closest("button")) or (n.type == "screen"):
            return
        xdnd = {"id": n.id, "x": e.clientY, "moved": False, "ghost": None, "plan": None, "sx": e.clientX}
        @arrow
        def _cbwlg8_516(ev):
            if (not xdnd.moved) and (Math.hypot(ev.clientX - xdnd.sx, ev.clientY - xdnd.x) < 6):
                return
            if not xdnd.moved:
                xdnd.moved = True
                const g = el("div", "dragghost", ic(TYPES[n.type].icon) + esc(n.name))
                app.appendChild(g)
                xdnd.ghost = g
                document.body.classList.add("xdragging")
            xdnd.ghost.style.left = (ev.clientX + 12) + "px"
            xdnd.ghost.style.top = (ev.clientY + 10) + "px"
            $("pane").querySelectorAll(".xdrop-into, .xdrop-bad").forEach(lambda x: x.classList.remove("xdrop-into", "xdrop-bad"))
            $("pane").querySelectorAll(".xline").forEach(lambda x: x.remove())
            xdnd.plan = None
            under = document.elementFromPoint(ev.clientX, ev.clientY)
            row = under and under.closest(".xrow")
            if row and $("pane").contains(row):
                const plan = dropPlan(n, row, ev.clientY)
                xdnd.plan = plan
                if not plan:
                    row.classList.add("xdrop-bad")
                elif plan.kind == "into":
                    row.classList.add("xdrop-into")
                else:
                    const l = el("i", "xline")
                    l.style.top = ((row.offsetTop if (plan.kind == "before") else (row.offsetTop + row.offsetHeight)) - 1) + "px"
                    l.style.left = row.style.paddingLeft
                    $("pane").style.position = "relative"
                    $("pane").appendChild(l)
        mv = _cbwlg8_516
        @arrow
        def _cbwlg8_517():
            window.removeEventListener("pointermove", mv)
            window.removeEventListener("pointerup", up)
            document.body.classList.remove("xdragging")
            d = xdnd
            if d.ghost:
                d.ghost.remove()
            $("pane").querySelectorAll(".xdrop-into, .xdrop-bad").forEach(lambda x: x.classList.remove("xdrop-into", "xdrop-bad"))
            $("pane").querySelectorAll(".xline").forEach(lambda x: x.remove())
            if d.moved and d.plan:
                const pl = d.plan
                moveInTree(d.id, pl.parent.id, None if (pl.kind == "into") else pl.ref.id, pl.kind)
            @arrow
            def _cbwlg8_518():
                xdnd = None
            setTimeout(_cbwlg8_518, 0)
        up = _cbwlg8_517
        window.addEventListener("pointermove", mv)
        window.addEventListener("pointerup", up)
    # the real project changes: the node gets a new parent and a new place among its siblings (siblings are ordered by their place in proj.nodes)
    def moveInTree(id, parentId, refId, where):
        n = nodeOf(id)
        if not n:
            return
        oldPar = n.parent
        n.parent = parentId
        proj.nodes = proj.nodes.filter(lambda x: x != n)
        if refId:
            const i = proj.nodes.indexOf(nodeOf(refId))
            proj.nodes.splice((i + 1) if (where == "after") else i, 0, n)
        else:
            proj.nodes.push(n)
        if (((n.parent != oldPar) and isGeo(n)) and (not n.props.dim)) and TYPES[n.type].geo.always:
            n.props.dim = {"xs": 0, "xo": TYPES[n.type].geo.w, "ys": 0, "yo": TYPES[n.type].geo.h}
        closed.delete(parentId)
        sel = id
        multi = []
        changed()
    # ---- 27-code.js ----
    # Omicron editor, part 5b: the Code workspace. Ripple (the Python-like language) gets a real editor: colours, autocomplete, errors as you type,
    # breakpoints and stepping, a console with an immediate window, live variables, and the running app beside it.
    RPL = OmiRipple() if ((typeof(OmiRipple)) == "function") else None
    # only for checking, colouring and names (it never runs the app)
    hasCodeText = lambda c: regex("^[ \\t]*[^#\\s]", "m").test(String(c or ""))
    KW_SET = new Set(RPL.KW if RPL else [])
    BI_SET = new Set(RPL.builtins() if RPL else [])
    APP_NAMES = ["app", "vars", "storage", "http", "say", "emit", "after", "every"]
    APP_MEMBERS = {"say": "show a message", "emit": "send a signal to blocks and code", "on": "listen for a signal", "after": "run a function after some seconds", "every": "run a function again and again", "vars": "the variables the blocks use", "storage": "save things for next time", "node": "find a node by name", "nodes": "all the nodes", "create": "make a new component while running", "width": "app width in px", "height": "app height in px", "title": "the project name", "stop": "stop the app", "beep": "play a beep"}
    NODE_METHODS = {"click": "press it", "focus": "put the cursor in it", "clear": "empty it", "start": "start a timer", "stop": "stop a timer", "show": "make it visible", "hide": "hide it", "move": "move(x, y)", "resize": "resize(width, height)", "on": "on(\"clicked\", function)", "remove": "delete it", "add": "add(\"label\", text=\"Hi\")", "find": "find a child by name"}
    NODE_ALWAYS = ["x", "y", "width", "height", "name", "type", "parent", "children", "visible"]
    @arrow
    def _cbwlg8_519():
        o = {}
        if not RPL:
            return o
        try:
            const ip = new RPL.Interp({})
            @arrow
            def _cbwlg8_520(m):
                o[m] = Object.keys(ip.mods[m].attrs)
            Object.keys(ip.mods).forEach(_cbwlg8_520)
        except Exception as e:
            # no completions for modules
            pass
        o.http = ["get", "post", "put", "delete"]
        o.storage = ["get", "set", "delete", "keys"]
        return o
    MOD_MEMBERS = _cbwlg8_519()
    @arrow
    def _cbwlg8_521(name):
        let s = String(name or "Node").replace(regex("[^A-Za-z0-9_]", "g"), "_")
        if regex("^[0-9]", "").test(s):
            s = "_" + s
        if KW_SET.has(s):
            s += "_"
        return s
    identOfName = _cbwlg8_521
    CE = {"unit": None, "running": None, "paused": None, "bottom": "console", "problems": [], "bh": 230, "repl": None, "hist": [], "hi": 0, "askResolve": None, "errLine": None, "tokens": [], "line": 1, "side": True, "built": False, "pop": None, "sideW": 400, "liveT": 0}
    try:
        CE.bh = Math.max(120, Math.min(600, (+localStorage.getItem("omicron_code_bh")) or 230))
        CE.sideW = Math.max(240, Math.min(900, (+localStorage.getItem("omicron_code_sw")) or 400))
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
        if not u.some(lambda x: x.id == CE.unit):
            CE.unit = u[0].id
        return u.find(lambda x: x.id == CE.unit)
    curUnit = lambda: ensureUnit()
    unitByName = lambda n: units().find(lambda u: u.name == n)
    nodeIdents = lambda: proj.nodes.filter(lambda n: not isMod(n)).map(lambda n: {"id": n.id, "ident": identOfName(n.name), "n": n})
    # ---------- running copy of the project (the runtime needs the default values of every component type to create new ones) ----------
    def runCopy():
        p = clone(proj)
        p.defaults = {}
        @arrow
        def _cbwlg8_522(k):
            if (TYPES[k].kind == "component") or (TYPES[k].kind == undefined):
                p.defaults[k] = clone(TYPES[k].props or {})
        Object.keys(TYPES).forEach(_cbwlg8_522)
        return p
    # ---------- building the workspace (once) ----------
    def buildCodeUI():
        if CE.built:
            return
        CE.built = True
        ws = $("wsCode")
        ws.innerHTML = (((((((((((((((((((((((((((((((((("<div id=\"ctop\"><div id=\"ctabs\"></div><div class=\"sp\"></div>" + "<button class=\"cbtn run\" id=\"crun\" title=\"Run the app (F5)\">") + ic("play")) + "<span>Run</span></button><button class=\"cbtn stop\" id=\"cstop\" title=\"Stop (Shift+F5)\" disabled>") + ic("stop")) + "<span>Stop</span></button><i class=\"csep\"></i>") + "<button class=\"cbtn dbg\" id=\"ccont\" title=\"Continue (F5)\" disabled>") + ic("play")) + "</button><button class=\"cbtn dbg\" id=\"cover\" title=\"Step over (F10)\" disabled>") + ic("stepover")) + "</button><button class=\"cbtn dbg\" id=\"cinto\" title=\"Step into (F11)\" disabled>") + ic("stepin")) + "</button><button class=\"cbtn dbg\" id=\"cout2\" title=\"Step out (Shift+F11)\" disabled>") + ic("stepout")) + "</button><i class=\"csep\"></i>") + "<button class=\"cbtn\" id=\"cfindb\" title=\"Find and replace (Ctrl+F)\">") + ic("search")) + "</button><button class=\"cbtn\" id=\"cside\" title=\"Show or hide the app preview\">") + ic("panelR")) + "</button></div>") + "<div id=\"cbody\"><div id=\"cedit\"><div id=\"cgut\"><div id=\"cgin\"></div></div><div id=\"cscroll\"><div id=\"chlw\"><pre id=\"chl\" aria-hidden=\"true\"></pre></div><textarea id=\"cta\" spellcheck=\"false\" autocapitalize=\"off\" autocomplete=\"off\" autocorrect=\"off\" wrap=\"off\" aria-label=\"Code editor\"></textarea></div>") + "<div id=\"cfind\" hidden><input id=\"cfq\" placeholder=\"Find\" autocomplete=\"off\"><input id=\"cfr\" placeholder=\"Replace with\" autocomplete=\"off\"><button class=\"cbtn\" id=\"cfn\" title=\"Next (Enter)\">Next</button><button class=\"cbtn\" id=\"cfa\" title=\"Replace all\">Replace all</button><span id=\"cfc\"></span><button class=\"cbtn\" id=\"cfx\" title=\"Close (Esc)\">") + ic("plus")) + "</button></div><div id=\"cpop\" hidden></div></div>") + "<div class=\"split\" id=\"csp2\" title=\"Drag to resize\"></div><div id=\"cprev\"><div class=\"mh\"><b>App</b><span id=\"cst\">Not running</span></div><div id=\"cstage\"><div id=\"cscreen\"></div><div id=\"ctoast\"></div></div></div></div>") + "<div class=\"split h\" id=\"csp1\" title=\"Drag to resize\"></div>") + "<div id=\"cbot\"><div id=\"cbtabs\"><button data-b=\"console\" class=\"on\">") + ic("terminal")) + "Console</button><button data-b=\"problems\">") + ic("warn")) + "Problems <em id=\"cpn\">0</em></button><button data-b=\"vars\">") + ic("bug")) + "Variables</button><div class=\"sp\"></div><button id=\"cclear\" title=\"Clear the console\">") + ic("trash")) + "Clear</button></div>") + "<div id=\"cout\"></div><label id=\"cin\"><span>&rsaquo;</span><input id=\"cinput\" placeholder=\"Immediate window: type Python and press Enter (for example  2 + 2  or  Title.text = &quot;Hi&quot;)\" autocomplete=\"off\" spellcheck=\"false\"></label></div>"
        ta = $("cta")
        ta.addEventListener("input", onEdit)
        ta.addEventListener("scroll", syncScroll)
        ta.addEventListener("keydown", onKey)
        @arrow
        def _cbwlg8_523():
            closePop()
            caretInfo()
        ta.addEventListener("click", _cbwlg8_523)
        @arrow
        def _cbwlg8_524(e):
            if regex("Arrow|Home|End|Page", "").test(e.key):
                closePop()
                caretInfo()
        ta.addEventListener("keyup", _cbwlg8_524)
        ta.addEventListener("blur", lambda: setTimeout(closePop, 120))
        @arrow
        def _cbwlg8_525(e):
            t = (e.clipboardData or window.clipboardData).getData("text")
            if t and regex("\\t", "").test(t):
                e.preventDefault()
                insertText(t.replace(regex("\\t", "g"), "    "))
        ta.addEventListener("paste", _cbwlg8_525)
        @arrow
        def _cbwlg8_526(e):
            g = e.target.closest(".gl")
            if g:
                toggleBreak(+g.dataset.n)
        $("cgut").addEventListener("click", _cbwlg8_526)
        @arrow
        def _cbwlg8_527(e):
            ta.scrollTop += e.deltaY
            e.preventDefault()
        $("cgut").addEventListener("wheel", _cbwlg8_527, {"passive": False})
        $("crun").addEventListener("click", lambda: runCode())
        $("cstop").addEventListener("click", lambda: stopCode())
        $("ccont").addEventListener("click", lambda: stepP("run"))
        $("cover").addEventListener("click", lambda: stepP("over"))
        $("cinto").addEventListener("click", lambda: stepP("into"))
        $("cout2").addEventListener("click", lambda: stepP("out"))
        $("cfindb").addEventListener("click", lambda: openFind())
        @arrow
        def _cbwlg8_528():
            CE.side = not CE.side
            $("cprev").hidden = not CE.side
            $("csp2").hidden = not CE.side
            fitPreview()
        $("cside").addEventListener("click", _cbwlg8_528)
        $("cfq").addEventListener("input", lambda: findNext(False))
        @arrow
        def _cbwlg8_529(e):
            if e.key == "Enter":
                e.preventDefault()
                findNext(True, e.shiftKey)
            if e.key == "Escape":
                closeFind()
        $("cfq").addEventListener("keydown", _cbwlg8_529)
        @arrow
        def _cbwlg8_530(e):
            if e.key == "Enter":
                e.preventDefault()
                replaceOne()
            if e.key == "Escape":
                closeFind()
        $("cfr").addEventListener("keydown", _cbwlg8_530)
        $("cfn").addEventListener("click", lambda: findNext(True))
        $("cfa").addEventListener("click", replaceAll)
        $("cfx").addEventListener("click", closeFind)
        @arrow
        def _cbwlg8_531(e):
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
        $("cbtabs").addEventListener("click", _cbwlg8_531)
        $("cinput").addEventListener("keydown", onConsoleKey)
        @arrow
        def _cbwlg8_532(id, get, set, axis, min, max, key):
            h = $(id)
            @arrow
            def _cbwlg8_533(e):
                e.preventDefault()
                h.setPointerCapture(e.pointerId)
                s0 = e.clientY if (axis == "y") else e.clientX
                v0 = get()
                @arrow
                def _cbwlg8_534(ev):
                    set(Math.max(min, Math.min(max, v0 + ((s0 - ev.clientY) if (axis == "y") else (s0 - ev.clientX)))))
                    fitPreview()
                mv = _cbwlg8_534
                @arrow
                def _cbwlg8_535():
                    h.removeEventListener("pointermove", mv)
                    h.removeEventListener("pointerup", up)
                    try:
                        localStorage.setItem(key, String(get()))
                    except Exception as x:
                        # private
                        pass
                up = _cbwlg8_535
                h.addEventListener("pointermove", mv)
                h.addEventListener("pointerup", up)
            h.addEventListener("pointerdown", _cbwlg8_533)
        dragH = _cbwlg8_532
        @arrow
        def _cbwlg8_536(v):
            CE.bh = v
            ws.style.setProperty("--cbh", v + "px")
        dragH("csp1", lambda: CE.bh, _cbwlg8_536, "y", 100, 640, "omicron_code_bh")
        @arrow
        def _cbwlg8_537(v):
            CE.sideW = v
            ws.style.setProperty("--csw", v + "px")
        dragH("csp2", lambda: CE.sideW, _cbwlg8_537, "x", 220, 900, "omicron_code_sw")
        ws.style.setProperty("--cbh", CE.bh + "px")
        ws.style.setProperty("--csw", CE.sideW + "px")
        if window.ResizeObserver:
            new ResizeObserver(lambda: fitPreview()).observe($("cprev"))
        @arrow
        def _cbwlg8_538(e):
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
        $("ctabs").addEventListener("click", _cbwlg8_538)
        @arrow
        def _cbwlg8_539(e):
            t = e.target.closest(".ctab")
            if t:
                renameUnit(t.dataset.id)
        $("ctabs").addEventListener("dblclick", _cbwlg8_539)
    # ---------- units: the files of the project ----------
    def drawTabs():
        box = $("ctabs")
        box.textContent = ""
        @arrow
        def _cbwlg8_540(u, i):
            t = el("button", "ctab" + (" on" if (u.id == CE.unit) else ""), (((ic("code") + "<span>") + esc(u.name)) + ".py</span>") + ("<i class=\"cx\" title=\"Delete this unit\">&times;</i>" if (i > 0) else ""))
            t.type = "button"
            t.dataset.id = u.id
            t.title = "The first unit runs when the app starts. Double-click to rename." if (i == 0) else ("A module: other code can  import " + u.name)
            box.appendChild(t)
        units().forEach(_cbwlg8_540)
        a = el("button", "cadd", ic("plus"))
        a.type = "button"
        a.title = "Add a code unit (a module you can import)"
        box.appendChild(a)
    def newUnit():
        raw = (prompt("Name of the new unit (letters, digits and _). Other code can then  import name") or "").trim()
        if not raw:
            return
        nm = raw.replace(regex("\\.py$", ""), "")
        if (not regex("^[A-Za-z_][A-Za-z0-9_]*$", "").test(nm)) or unitByName(nm):
            say("That name is not allowed or is already used.")
            return
        u = {"id": "u" + (Date.now() % 1e7), "name": nm, "code": ((((("# " + nm) + ": import it with  import ") + nm) + "\n\ndef hello():\n    return \"Hello from ") + nm) + "\"\n"}
        units().push(u)
        CE.unit = u.id
        store()
        loadUnit()
    def renameUnit(id):
        u = units().find(lambda x: x.id == id)
        if not u:
            return
        raw = (prompt("New name for this unit:", u.name) or "").trim().replace(regex("\\.py$", ""), "")
        if (not raw) or (raw == u.name):
            return
        if (not regex("^[A-Za-z_][A-Za-z0-9_]*$", "").test(raw)) or unitByName(raw):
            say("That name is not allowed or is already used.")
            return
        u.name = raw
        store()
        drawTabs()
        checkAll()
    def delUnit(id):
        u = units().find(lambda x: x.id == id)
        if (not u) or (units()[0] == u):
            return
        if not confirm(("Delete the unit \"" + u.name) + "\"?"):
            return
        proj.code = units().filter(lambda x: x != u)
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
        nd = new Set(nodeIdents().map(lambda x: x.ident))
        last = 0
        prevWord = ""
        let m
        HL_RE.lastIndex = 0
        js(r"""while ((m = HL_RE.exec(text))) {
    if (m.index > last) out.push([last, m.index, '']);
    let cls = m[1] ? 'com' : m[2] || m[3] ? 'str' : m[4] ? 'num' : m[5] ? 'deco' : '';
    if (m[6]) { const w = m[6], before = text[m.index - 1]; cls = KW_SET.has(w) ? (/^(True|False|None)$/.test(w) ? 'const' : 'kw') : prevWord === 'def' ? 'fn' : prevWord === 'class' ? 'cls' : before === '.' ? 'at' : w === 'self' || w === 'cls' ? 'self' : nd.has(w) ? 'nd' : APP_NAMES.includes(w) ? 'app' : BI_SET.has(w) ? 'bi' : ''; prevWord = w; } else if (!m[1] && m[0].trim()) prevWord = '';
    out.push([m.index, m.index + m[0].length, cls]); last = m.index + m[0].length; if (m[0].length === 0) HL_RE.lastIndex++;
  }""")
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
        js(r"""toks.forEach(([a, b, c]) => { const parts = text.slice(a, b).split('\n'); parts.forEach((p, i) => { if (i > 0) { li++; lines[li] = ''; } if (p) lines[li] += c ? '<span class="t-' + c + '">' + esc(p) + '</span>' : esc(p); }); });""")
        u = curUnit()
        pl = CE.paused.line if (CE.paused and (CE.paused.file == u.name)) else 0
        el0 = CE.errLine.line if (CE.errLine and (CE.errLine.file == u.name)) else 0
        bad = {}
        @arrow
        def _cbwlg8_541(p):
            if p.unit == u.name:
                bad[p.line] = "error" if (bad[p.line] == "error") else p.kind
        CE.problems.forEach(_cbwlg8_541)
        $("chl").innerHTML = lines.map(lambda h, i: (((((("<span class=\"l" + (" paused" if ((i + 1) == pl) else "")) + (" errl" if ((i + 1) == el0) else "")) + ((" p-" + bad[i + 1]) if bad[i + 1] else "")) + (" cur" if ((i + 1) == CE.line) else "")) + "\">") + (h or " ")) + "</span>").join("")
        drawGutter(lines.length, pl, bad)
    def drawGutter(n, pl, bad):
        u = curUnit()
        bp = new Set(breaks().filter(lambda b: b.startsWith(u.name + ":")).map(lambda b: +b.split(":")[1]))
        g = $("cgin")
        h = ""
        cfor let i = 1; i <= n; i += 1:
            h += ((((((("<div class=\"gl" + (" bp" if bp.has(i) else "")) + (" pa" if (i == pl) else "")) + ((" p-" + bad[i]) if (bad and bad[i]) else "")) + "\" data-n=\"") + i) + "\"><i></i><b>") + i) + "</b></div>"
        g.innerHTML = h
        g.style.transform = ("translateY(" + (-$("cta").scrollTop)) + "px)"
    def syncScroll():
        ta = $("cta")
        $("chl").style.transform = ((("translate(" + (-ta.scrollLeft)) + "px,") + (-ta.scrollTop)) + "px)"
        $("cgin").style.transform = ("translateY(" + (-ta.scrollTop)) + "px)"
        closePop()
    def caretInfo():
        ta = $("cta")
        l = ta.value.slice(0, ta.selectionStart).split("\n").length
        if l != CE.line:
            CE.line = l
            const cur = $("chl").querySelector(".cur")
            if cur:
                cur.classList.remove("cur")
            const ls = $("chl").children[l - 1]
            if ls:
                ls.classList.add("cur")
    def breaks():
        if not proj.breaks:
            proj.breaks = []
        return proj.breaks
    def toggleBreak(n):
        u = curUnit()
        k = (u.name + ":") + n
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
            ta.dispatchEvent(new Event("input", {"bubbles": True}))
    def replaceRange(a, b, t, selA, selB):
        ta = $("cta")
        ta.focus()
        ta.setSelectionRange(a, b)
        insertText(t)
        if selA != None:
            ta.setSelectionRange(selA, selA if (selB == None) else selB)
    editT = 0
    def onEdit():
        ta = $("cta")
        u = curUnit()
        before = u.code
        u.code = ta.value
        store()
        # breakpoints move with the lines when lines are added or removed above them
        const dl = ta.value.split("\n").length - before.split("\n").length
        if (dl != 0) and breaks().length:
            const at = ta.value.slice(0, ta.selectionStart).split("\n").length
            @arrow
            def _cbwlg8_542(k):
                n, l = k.split(":")
                return ((n + ":") + Math.max(1, (+l) + dl)) if ((n == u.name) and ((+l) > (at - (dl if (dl > 0) else 0)))) else k
            proj.breaks = breaks().map(_cbwlg8_542)
        CE.errLine = None
        highlight()
        caretInfo()
        clearTimeout(editT)
        @arrow
        def _cbwlg8_543():
            checkAll()
        editT = setTimeout(_cbwlg8_543, 450)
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
            if (e.key == "Enter") or (e.key == "Tab"):
                e.preventDefault()
                acceptPop()
                return
            if e.key == "Escape":
                e.preventDefault()
                closePop()
                return
        if (e.key == "F5") or (mod and (e.key == "Enter")):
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
        if mod and (e.key.toLowerCase() == "s"):
            e.preventDefault()
            store()
            say("Saved in this browser. Use File > Save to keep a file.")
            return
        if mod and (e.key.toLowerCase() == "f"):
            e.preventDefault()
            openFind()
            return
        if mod and (e.code == "Space"):
            e.preventDefault()
            popFor(True)
            return
        if mod and (e.key == "/"):
            e.preventDefault()
            toggleComment()
            return
        if mod and (e.key.toLowerCase() == "d"):
            e.preventDefault()
            const L = lineInfo()
            replaceRange(L.le, L.le, "\n" + L.v.slice(L.ls, L.le))
            return
        if e.key == "Tab":
            e.preventDefault()
            const L = lineInfo()
            const ta2 = ta
            if (ta2.selectionStart != ta2.selectionEnd) or e.shiftKey:
                const block = L.v.slice(L.ls, L.le)
                const lines = block.split("\n")
                const out = lines.map(lambda l: l.replace(regex("^ {1,4}", ""), "") if e.shiftKey else ("    " + l)).join("\n")
                const a = ta2.selectionStart
                const b = ta2.selectionEnd
                replaceRange(L.ls, L.le, out)
                const d0 = (-Math.min(4, (lines[0].match(regex("^ *", "")) or [""])[0].length)) if e.shiftKey else 4
                ta2.setSelectionRange(Math.max(L.ls, a + d0), (L.ls + out.length) - (0 if (b >= L.le) else 0))
                return
            const col = ta2.selectionStart - L.ls
            insertText(" ".repeat(4 - (col % 4)))
            return
        if (e.key == "Enter") and (not mod):
            const L = lineInfo()
            const before = L.v.slice(L.ls, ta.selectionStart)
            const ind = (before.match(regex("^ *", "")) or [""])[0]
            const more = "    " if (regex("[:(\\[{]\\s*$", "").test(before) and (not regex("#", "").test(before.replace(regex("([\"']).*?\\1", "g"), "")))) else ""
            const nxt = L.v[ta.selectionStart]
            const pair = {"(": ")", "[": "]", "{": "}"}[before.trim().slice(-1)]
            if (pair and (nxt == pair)) and (ta.selectionStart == ta.selectionEnd):
                e.preventDefault()
                const p = ta.selectionStart
                insertText((("\n" + ind) + "    \n") + ind)
                ta.setSelectionRange(((p + 1) + ind.length) + 4, ((p + 1) + ind.length) + 4)
                return
            e.preventDefault()
            insertText(("\n" + ind) + more)
            return
        if ((e.key == "Backspace") and (ta.selectionStart == ta.selectionEnd)) and (not mod):
            const L = lineInfo()
            const before = L.v.slice(L.ls, ta.selectionStart)
            if before.length and regex("^ +$", "").test(before):
                e.preventDefault()
                const k = (before.length % 4) or 4
                replaceRange(ta.selectionStart - k, ta.selectionStart, "")
                return
            const p = ta.selectionStart
            const pr = L.v[p - 1]
            const nx = L.v[p]
            if (pr and nx) and ({"(": ")", "[": "]", "{": "}", "\"": "\"", "'": "'"}[pr] == nx):
                e.preventDefault()
                replaceRange(p - 1, p + 1, "")
                return
        if ((not mod) and (not e.altKey)) and (e.key.length == 1):
            const p = ta.selectionStart
            const nx = ta.value[p]
            const sel = ta.selectionStart != ta.selectionEnd
            if (")]}".includes(e.key) and (nx == e.key)) and (not sel):
                e.preventDefault()
                ta.setSelectionRange(p + 1, p + 1)
                return
            if ((e.key == "\"") or (e.key == "'")) and (not sel):
                const pr = ta.value[p - 1]
                if nx == e.key:
                    e.preventDefault()
                    ta.setSelectionRange(p + 1, p + 1)
                    return
                if (not regex("[\\w\"']", "").test(pr or " ")) and ((not nx) or regex("[\\s)\\]},:]", "").test(nx)):
                    e.preventDefault()
                    insertText(e.key + e.key)
                    ta.setSelectionRange(p + 1, p + 1)
                    return
            const close = {"(": ")", "[": "]", "{": "}"}[e.key]
            if close:
                if sel:
                    e.preventDefault()
                    const t = ta.value.slice(ta.selectionStart, ta.selectionEnd)
                    const a = ta.selectionStart
                    insertText((e.key + t) + close)
                    ta.setSelectionRange(a + 1, (a + 1) + t.length)
                    return
                if (not nx) or regex("[\\s)\\]},:]", "").test(nx):
                    e.preventDefault()
                    insertText(e.key + close)
                    ta.setSelectionRange(p + 1, p + 1)
                    return
    def toggleComment():
        ta = $("cta")
        L = lineInfo()
        lines = L.v.slice(L.ls, L.le).split("\n")
        all = lines.every(lambda l: (not l.trim()) or regex("^\\s*#", "").test(l))
        out = lines.map(lambda l: l if (not l.trim()) else (l.replace(regex("^(\\s*)# ?", ""), "$1") if all else l.replace(regex("^(\\s*)", ""), "$1# "))).join("\n")
        a = ta.selectionStart
        replaceRange(L.ls, L.le, out)
        ta.setSelectionRange(L.ls, L.ls + out.length)
        js(r"""void a;""")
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
        m = regex("[A-Za-z_]\\w*$", "").exec(v.slice(Math.max(0, p - 60), p))
        w = m[0] if m else ""
        return {"w": w, "start": p - w.length, "p": p, "v": v}
    def inStringOrComment(p):
        for a, b, c in CE.tokens:
            if ((p > a) and (p <= b)) and ((c == "com") or (c == "str")):
                const t = $("cta").value.slice(a, b)
                return not (((c == "str") and regex("^[fF]", "").test(t)) and False)
        return False
    def userNames(v):
        o = new Set()
        let m
        re = regex("^[ \\t]*(?:def|class)[ \\t]+([A-Za-z_]\\w*)|^[ \\t]*([A-Za-z_]\\w*)[ \\t]*(?::[^=\\n]+)?=(?!=)|\\bfor[ \\t]+([A-Za-z_]\\w*)|\\bas[ \\t]+([A-Za-z_]\\w*)|^[ \\t]*import[ \\t]+([A-Za-z_]\\w*)|^[ \\t]*from[ \\t]+\\w+[ \\t]+import[ \\t]+(.+)$", "gm")
        js(r"""while ((m = re.exec(v))) { if (m[6]) m[6].split(',').forEach((x) => o.add(x.trim().split(/\s+as\s+/).pop())); else o.add(m[1] || m[2] || m[3] || m[4] || m[5]); }""")
        pr = regex("def[ \\t]+\\w+\\(([^)]*)\\)", "g")
        js(r"""while ((m = pr.exec(v))) m[1].split(',').forEach((x) => { const n = x.replace(/[*:=].*$/, '').replace(/\*/g, '').trim(); if (n) o.add(n); });""")
        return Array.from(o).filter(Boolean)
    def allUserNames():
        o = new Set()
        units().forEach(lambda u: userNames(u.code).forEach(lambda x: o.add(x)))
        return Array.from(o)
    def sigOf(name):
        re = new RegExp(("^[ \\t]*def[ \\t]+" + name) + "\\(([^)]*)\\)", "m")
        for u in units():
            const m = re.exec(u.code)
            if m:
                return ("(" + m[1]) + ")"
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
        add = lambda label, kind, detail, ins: items.push({"label": label, "kind": kind, "detail": detail or "", "ins": ins or label})
        imp = regex("^[ \\t]*(?:import|from)[ \\t]+(\\w*)$", "").exec(line + w)
        frm = regex("^[ \\t]*from[ \\t]+(\\w+)[ \\t]+import[ \\t]+(?:[\\w, ]*,[ \\t]*)?$", "").exec(line)
        if (last == ".") and (not regex("^\\s*(from|import)\\b", "").test(line)):
            const m = regex("([A-Za-z_][\\w]*)((?:\\.[A-Za-z_]\\w*)*)\\.$", "").exec(before)
            if not m:
                return closePop()
            const root = m[1]
            const chain = m[2]
            const nd = nodeIdents().find(lambda x: x.ident == root)
            if (not chain) and (root == "app"):
                Object.keys(APP_MEMBERS).forEach(lambda k: add(k, "fn" if regex("^(say|emit|on|after|every|node|create|stop|beep)$", "").test(k) else "prop", APP_MEMBERS[k]))
            elif (not chain) and (root == "vars"):
                Object.keys(proj.vars or {}).forEach(lambda k: add(k, "prop", "variable"))
                add("keys", "fn", "")
            elif (not chain) and MOD_MEMBERS[root]:
                MOD_MEMBERS[root].forEach(lambda k: add(k, "const" if (regex("^[A-Z_]+$", "").test(k) or regex("^(pi|e|tau|inf|nan)$", "").test(k)) else "fn", root))
            elif (root == "self") and (not chain):
                const seen = new Set()
                let mm
                const re = regex("self\\.([A-Za-z_]\\w*)\\s*(?:[+\\-*\\/]?=(?!=)|:)", "g")
                js(r"""while ((mm = re.exec(v))) seen.add(mm[1]);""")
                const dm = regex("^[ \\t]+def[ \\t]+([A-Za-z_]\\w*)\\(self", "gm")
                js(r"""while ((mm = dm.exec(v))) seen.add(mm[1]);""")
                seen.forEach(lambda k: add(k, "prop", "self"))
            elif nd and (((not chain) or regex("^\\.(parent|children)$", "").test(chain)) or True):
                const T = TYPES[nd.n.type]
                Object.keys(NODE_METHODS).forEach(lambda k: add(k, "fn", NODE_METHODS[k]))
                Object.keys(T.props or {}).filter(lambda k: not regex("^(pos|dim|anchor|free)$", "").test(k)).forEach(lambda k: add(k, "prop", T.name))
                @arrow
                def _cbwlg8_544(k):
                    if not items.some(lambda i: i.label == k):
                        add(k, "prop", "")
                NODE_ALWAYS.forEach(_cbwlg8_544)
            else:
                @arrow
                def _cbwlg8_546(t):
                    @arrow
                    def _cbwlg8_547(k):
                        if not items.some(lambda i: i.label == k):
                            add(k, "fn", t)
                    return (RPL.methodNames[t] if RPL else []).forEach(_cbwlg8_547)
                ["str", "list", "dict", "set"].forEach(_cbwlg8_546)
        elif frm:
            (MOD_MEMBERS[frm[1]] or []).forEach(lambda k: add(k, "fn", frm[1]))
            const um = unitByName(frm[1])
            if um:
                userNames(um.code).forEach(lambda k: add(k, "prop", um.name))
        elif imp:
            Object.keys(MOD_MEMBERS).filter(lambda k: not regex("^(storage)$", "").test(k)).forEach(lambda k: add(k, "mod", "module"))
            units().slice(1).forEach(lambda u: add(u.name, "mod", "your unit"))
        else:
            if (not w) and (not force):
                return closePop()
            KW_SET.forEach(lambda k: add(k, "kw", "keyword"))
            @arrow
            def _cbwlg8_548(k):
                if (not regex("^[A-Z]", "").test(k)) or regex("^(Exception|ValueError|TypeError|KeyError|IndexError|RuntimeError)$", "").test(k):
                    add(k, "fn", "built-in")
            BI_SET.forEach(_cbwlg8_548)
            allUserNames().forEach(lambda k: add(k, "prop", "in your code" + ((" " + sigOf(k)) if sigOf(k) else "")))
            nodeIdents().forEach(lambda x: add(x.ident, "node", TYPES[x.n.type].name))
            APP_NAMES.forEach(lambda k: add(k, "app", "app"))
        q = w.toLowerCase()
        const seen = new Set()
        @arrow
        def _cbwlg8_549(i):
            if seen.has(i.label):
                return False
            seen.add(i.label)
            l = i.label.toLowerCase()
            return ((not q) or l.startsWith(q)) or ((q.length > 1) and l.includes(q))
        @arrow
        def _cbwlg8_550(a, b):
            as_ = 0 if a.label.toLowerCase().startsWith(q) else 1
            bs = 0 if b.label.toLowerCase().startsWith(q) else 1
            return ((as_ - bs) or (a.label.length - b.label.length)) or a.label.localeCompare(b.label)
        items = items.filter(_cbwlg8_549).sort(_cbwlg8_550).slice(0, 14)
        if (not items.length) or ((items.length == 1) and (items[0].label == w)):
            return closePop()
        showPop(items, start, w)
    KIND_ICON = {"kw": "k", "fn": "ƒ", "prop": "p", "node": "o", "app": "a", "mod": "m", "const": "c"}
    def showPop(items, start, w):
        pop = $("cpop")
        ta = $("cta")
        pop.textContent = ""
        @arrow
        def _cbwlg8_551(it, i):
            r = el("div", "pi" + (" on" if (i == 0) else ""), ((((((("<i class=\"k-" + it.kind) + "\">") + (KIND_ICON[it.kind] or "·")) + "</i><b>") + esc(it.label)) + "</b><em>") + esc(it.detail)) + "</em>")
            @arrow
            def _cbwlg8_552(e):
                e.preventDefault()
                CE.pop.i = i
                acceptPop()
            r.addEventListener("mousedown", _cbwlg8_552)
            pop.appendChild(r)
        items.forEach(_cbwlg8_551)
        CE.pop = {"items": items, "i": 0, "start": start, "w": w}
        v = ta.value.slice(0, start)
        ln = v.split("\n")
        row = ln.length - 1
        col = ln[row].length
        cw = charW()
        pop.hidden = False
        ed = $("cedit").getBoundingClientRect()
        x = (14 + (col * cw)) - ta.scrollLeft
        y = (14 + ((row + 1) * 20)) - ta.scrollTop
        pop.style.left = Math.max(4, Math.min(x + 52, ed.width - 290)) + "px"
        pop.style.top = Math.min(y + 2, ed.height - 40) + "px"
        if y > (ed.height - 260):
            pop.style.top = Math.max(4, (y - 20) - pop.offsetHeight) + "px"
    CW = 0
    def charW():
        if CW:
            return CW
        const s = el("span", "", "mmmmmmmmmm")
        s.style.cssText = "position:absolute;visibility:hidden;white-space:pre;font:13px/20px ui-monospace,Menlo,Consolas,monospace"
        document.body.appendChild(s)
        CW = (s.getBoundingClientRect().width / 10) or 7.8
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
        P.i = ((P.i + d) + P.items.length) % P.items.length
        [*$("cpop").children].forEach(lambda c, i: c.classList.toggle("on", i == P.i))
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
        if ((it.kind == "fn") and (not regex("^[A-Z]", "").test(it.label))) and (not regex("^\\s*(import|from)\\b", "").test(ta.value.slice(ta.value.lastIndexOf("\n", P.start) + 1, P.start))):
            ins += "()"
        closePop()
        replaceRange(P.start, end, ins)
        if ins.endsWith("()"):
            const p = (P.start + ins.length) - 1
            ta.setSelectionRange(p, p)
    # ---------- find and replace ----------
    def openFind():
        f = $("cfind")
        f.hidden = False
        ta = $("cta")
        const sel = ta.value.slice(ta.selectionStart, ta.selectionEnd)
        if sel and (not sel.includes("\n")):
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
        js(r"""while ((i = v.indexOf(q, i + 1)) >= 0) idx.push(i);""")
        $("cfc").textContent = idx.length + (" match" if (idx.length == 1) else " matches")
        if not idx.length:
            return
        from_ = ((ta.selectionStart - 1) if back else ta.selectionEnd) if advance else ta.selectionStart
        let pick = [*idx].reverse().find(lambda x: x < from_) if back else idx.find(lambda x: x >= from_)
        if pick == None:
            pick = idx[idx.length - 1] if back else idx[0]
        ta.setSelectionRange(pick, pick + q.length)
        line = v.slice(0, pick).split("\n").length
        if (((line - 1) * 20) < ta.scrollTop) or ((line * 20) > ((ta.scrollTop + ta.clientHeight) - 20)):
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
        probs = []
        known = APP_NAMES.concat(nodeIdents().map(lambda x: x.ident))
        @arrow
        def _cbwlg8_553(u):
            ast = None
            try:
                ast = RPL.parse(u.code)
            except Exception as e:
                if e and e.rpSyntax:
                    probs.push({"unit": u.name, "line": e.line, "col": e.col, "kind": "error", "message": "SyntaxError: " + e.message})
                else:
                    raise e
            if ast:
                RPL.lint(ast, known).forEach(lambda w: probs.push({"unit": u.name, "line": w.line, "kind": "warning", "message": w.message}))
        units().forEach(_cbwlg8_553)
        CE.problems = probs
        n = probs.length
        b = $("cpn")
        if b:
            b.textContent = n
            b.className = "bad" if probs.some(lambda p: p.kind == "error") else ("warn" if n else "")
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
        if (not out) or (CE.bottom != "console"):
            return {"e": e}
        stick = (out.scrollTop + out.clientHeight) >= (out.scrollHeight - 24)
        d = el("div", "cl " + kind)
        if loc:
            d.classList.add("go")
            d.addEventListener("click", lambda: goTo(loc.file, loc.line))
            d.title = (("Jump to " + loc.file) + ", line ") + loc.line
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
        @arrow
        def _cbwlg8_554(p, i):
            if (i == (parts.length - 1)) and (p == ""):
                CE.cur = None
                return
            if not CE.cur:
                CE.cur = conLine("err" if (kind == "err") else "out", "")
            c = CE.cur
            if c.e:
                c.e.t += p
            if c.d:
                c.d.textContent += p
            if i < (parts.length - 1):
                CE.cur = None
        parts.forEach(_cbwlg8_554)
        if out and (CE.bottom == "console"):
            out.scrollTop = out.scrollHeight
    def conFault(info):
        CE.cur = None
        if CE.bottom != "console":
            CE.bottom = "console"
            drawBottom()
        first = info.text.split("\n")
        @arrow
        def _cbwlg8_555(ln, i):
            m = regex("^\\s*File \"([^\"]+)\", line (\\d+)", "").exec(ln)
            conLine("err bold" if (i == (first.length - 1)) else "err", ln, {"file": m[1], "line": +m[2]} if m else None)
        first.forEach(_cbwlg8_555)
        if info.file and info.line:
            CE.errLine = {"file": info.file, "line": info.line}
            if mode == "code":
                highlight()
    def drawBottom():
        @arrow
        def _cbwlg8_556(b):
            if b.dataset.b:
                b.classList.toggle("on", b.dataset.b == CE.bottom)
        [*$("cbtabs").children].forEach(_cbwlg8_556)
        out = $("cout")
        $("cin").hidden = (CE.bottom == "problems") and False
        clearInterval(CE.liveT)
        if CE.bottom == "console":
            out.className = ""
            out.textContent = ""
            CE.cur = None
            (CE.log or []).forEach(lambda l: conLine(l.k, l.t, l.loc, True))
            out.scrollTop = out.scrollHeight
            return
        CE.log = CE.log or []
        out.className = "panel2"
        if CE.bottom == "problems":
            out.textContent = ""
            if not CE.problems.length:
                out.appendChild(el("p", "note", "No problems found. Nice!"))
                return
            @arrow
            def _cbwlg8_557(p):
                r = el("div", "pr " + p.kind, ((((("<i></i><b>" + esc(p.message)) + "</b><em>") + esc(p.unit)) + ".py : line ") + p.line) + "</em>")
                r.addEventListener("click", lambda: goTo(p.unit, p.line))
                out.appendChild(r)
            CE.problems.forEach(_cbwlg8_557)
            return
        if CE.bottom == "vars":
            drawVars()
            @arrow
            def _cbwlg8_558():
                if (CE.bottom == "vars") and (not CE.paused):
                    drawVars()
            CE.liveT = setInterval(_cbwlg8_558, 700)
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
            const st = el("div", "stk", (("<b>Paused</b> in " + esc(CE.paused.file)) + ", line ") + CE.paused.line)
            out.appendChild(st)
            @arrow
            def _cbwlg8_559(f):
                r = el("div", "pr", ((((("<i></i><b>" + esc(f.fn)) + "</b><em>") + esc(f.file)) + ".py : line ") + f.line) + "</em>")
                r.addEventListener("click", lambda: goTo(f.file, f.line))
                out.appendChild(r)
            CE.paused.stack.slice().reverse().forEach(_cbwlg8_559)
        vs = ip.scopeVars(CE.paused.scope if CE.paused else None)
        if not vs.length:
            out.appendChild(el("p", "note", "No variables yet."))
            return
        t = el("table", "vt", "<tr><th>Name</th><th>Value</th><th>Type</th></tr>")
        @arrow
        def _cbwlg8_560(v):
            r = el("tr", v.scope)
            r.innerHTML = ((((("<td>" + esc(v.name)) + "</td><td>") + esc(v.value)) + "</td><td>") + esc(v.type)) + "</td>"
            t.appendChild(r)
        vs.forEach(_cbwlg8_560)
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
            const r = CE.askResolve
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
                const R = OmiRipple()
                CE.repl = new R.Interp({"out": lambda t, k: conWrite(t, k), "error": lambda i: conFault(i)})
                CE.replR = R
            ip = CE.repl
        let p
        try:
            p = ip.evalLine(src, scope)
        except Exception as x:
            const i = ip.formatError(x)
            conLine("err", i.text if i else String(x))
            return
        @arrow
        def _cbwlg8_561(r):
            if r and (r.text != None):
                conLine("res", r.text)
            if CE.paused:
                drawVars()
        @arrow
        def _cbwlg8_562(x):
            const i = ip.formatError(x)
            if i:
                conLine("err", i.text)
        p.then(_cbwlg8_561, _cbwlg8_562)
    # ---------- running, stopping, stepping ----------
    def appOpts(extra):
        @arrow
        def _cbwlg8_563(i):
            conFault(i)
        @arrow
        def _cbwlg8_564(e):
            conLine("err", "Oops: " + e.message)
            codeSay("Oops: " + e.message)
        @arrow
        def _cbwlg8_566(p):
            @arrow
            def _cbwlg8_567(ok):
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
            return new Promise(_cbwlg8_567)
        return Object.assign({"print": lambda t, k: conWrite(t, k), "fault": _cbwlg8_563, "say": lambda m: codeSay(m), "error": _cbwlg8_564, "ask": _cbwlg8_566}, extra or {})
    def codeSay(m):
        t = $("ctoast")
        if not t:
            return
        t.textContent = m
        t.classList.add("on")
        clearTimeout(codeSay.t)
        codeSay.t = setTimeout(lambda: t.classList.remove("on"), 2600)
    def fitPreview():
        const s = $("cscreen")
        box = $("cstage")
        if ((not s) or (not box)) or (box.offsetParent is null):
            return
        w = $("cprev").clientWidth - 16
        if w < 40:
            return
        sc = w / DW
        box.style.width = w + "px"
        box.style.height = Math.round(DH * sc) + "px"
        s.style.transform = ("scale(" + sc) + ")"
    def drawCodePreview():
        if CE.running or (not CE.built):
            return
        const s = $("cscreen")
        fitPreview()
        @arrow
        def _cbwlg8_568():
            pass
        @arrow
        def _cbwlg8_569():
            pass
        OmiRT(runCopy(), s, {"design": True, "say": _cbwlg8_568, "error": _cbwlg8_569})
    def runCode():
        if not RPL:
            say("The Ripple language did not load.")
            return
        checkAll()
        errs = CE.problems.filter(lambda p: p.kind == "error")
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
        conLine("info", ("— Running " + (proj.name or "app")) + " —")
        fitPreview()
        const s = $("cscreen")
        $("cst").textContent = "Running"
        $("cstop").disabled = False
        $("crun").classList.add("on")
        @arrow
        def _cbwlg8_570():
            conLine("info", "— The app stopped itself —")
            stopCode(True)
        CE.running = OmiRT(runCopy(), s, appOpts({"debug": {"breakpoints": breaks()}, "onPause": onPause, "stopped": _cbwlg8_570}))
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
        @arrow
        def _cbwlg8_571(i):
            if $(i):
                $(i).disabled = not on
        ["ccont", "cover", "cinto", "cout2"].forEach(_cbwlg8_571)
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
        sec = lambda t: p.appendChild(el("h3", "sec static", esc(t)))
        @arrow
        def _cbwlg8_572(title, sub, code):
            b = el("button", "snip", ((((("<b>" + esc(title)) + "</b>") + ((("<em>" + esc(sub)) + "</em>") if sub else "")) + "<pre>") + esc(code.trim().split("\n").slice(0, 3).join("\n"))) + "</pre>")
            b.type = "button"
            b.title = "Click to put this into your code"
            b.addEventListener("click", lambda: insertSnippet(code))
            p.appendChild(b)
        card = _cbwlg8_572
        if (sel0 == "snip") or q:
            if not q:
                sec("Snippets")
            SNIPPETS.filter(lambda s: (not q) or (s[0] + s[1]).toLowerCase().includes(q)).forEach(lambda s: card(s[0], "", s[1]))
        if (sel0 == "ref") or q:
            js(r"""REFERENCE.forEach(([t, items]) => { const m = items.filter((s) => !q || (s[0] + s[1]).toLowerCase().includes(q)); if (!m.length) return; sec(t); m.forEach((s) => card(s[0], '', s[1])); });""")
        if (sel0 == "obj") and (not q):
            sec("Your components")
            p.appendChild(el("p", "note modnote", "Click a name to put it in your code. Use the arrow to see what it can do."))
            @arrow
            def _cbwlg8_573(x):
                T = TYPES[x.n.type]
                row = el("div", "orow")
                b = el("button", "obtn", ((((("<span class=\"ci\">" + ic(T.icon)) + "</span><b>") + esc(x.ident)) + "</b><em>") + esc(T.name)) + "</em>")
                b.type = "button"
                @arrow
                def _cbwlg8_574():
                    insertText(x.ident)
                    select(x.id)
                b.addEventListener("click", _cbwlg8_574)
                row.appendChild(b)
                sub = el("div", "osub")
                sub.hidden = (not CE.open) or (CE.open != x.id)
                tg = el("button", "otg", ic("chevR" if sub.hidden else "chevD"))
                tg.type = "button"
                @arrow
                def _cbwlg8_575():
                    CE.open = None if (CE.open == x.id) else x.id
                    drawCodeBox()
                tg.addEventListener("click", _cbwlg8_575)
                row.insertBefore(tg, b)
                if not sub.hidden:
                    @arrow
                    def _cbwlg8_576(k):
                        c = el("button", "ochip", esc(k))
                        c.type = "button"
                        c.addEventListener("click", lambda: insertText((x.ident + ".") + k))
                        sub.appendChild(c)
                    Object.keys(T.props or {}).filter(lambda k: not regex("^(pos|dim|anchor|free)$", "").test(k)).concat(NODE_ALWAYS.slice(0, 4)).forEach(_cbwlg8_576)
                    @arrow
                    def _cbwlg8_577(k):
                        c = el("button", "ochip fn", esc(k) + "()")
                        c.type = "button"
                        c.addEventListener("click", lambda: insertText(((x.ident + ".") + k) + "()"))
                        sub.appendChild(c)
                    Object.keys(NODE_METHODS).forEach(_cbwlg8_577)
                p.appendChild(row)
                p.appendChild(sub)
            nodeIdents().forEach(_cbwlg8_573)
        p.scrollTop = keep
    def insertSnippet(code):
        if mode != "code":
            return
        ta = $("cta")
        L = lineInfo()
        ind = (L.v.slice(L.ls, ta.selectionStart).match(regex("^ *", "")) or [""])[0]
        text = code.replace(regex("\\n$", ""), "").split("\n").map(lambda l, i: (ind + l) if i else l).join("\n")
        insertText(text + "\n")
    # ---------- from the Properties panel: write code for an event ----------
    def eventStub(n, ev):
        id = identOfName(n.name)
        arg = {"changed": "value", "submitted": "value", "toggled": "checked"}[ev] or ""
        return ((((("def " + id) + "_") + ev) + "(") + arg) + "):\n    pass\n"
    def writeHandler(nodeId, ev):
        n = nodeOf(nodeId)
        if not n:
            return
        fname = (identOfName(n.name) + "_") + ev
        ensureUnit()
        re = new RegExp(("^def[ \\t]+" + fname) + "\\(", "m")
        const hit = units().find(lambda u: re.test(u.code))
        if hit:
            const line = hit.code.slice(0, hit.code.search(re)).split("\n").length
            if mode != "code":
                setMode("code")
            goTo(hit.name, line)
            return
        u = units()[0]
        u.code = (u.code.replace(regex("\\s*$", ""), "") + "\n\n\n") + eventStub(n, ev)
        store()
        if mode != "code":
            setMode("code")
        CE.unit = u.id
        loadUnit()
        lines = u.code.split("\n").length
        goTo(u.name, lines - 1)
        ta = $("cta")
        L = lineInfo()
        js(r"""void L;""")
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
        @arrow
        def _cbwlg8_578():
            fitPreview()
            drawCodePreview()
            syncScroll()
        requestAnimationFrame(_cbwlg8_578)
    # ---- 30-shell.js ----
    # Omicron editor, part 6: the shell behaviour. Panel layout (resize, hide, one saved layout per workspace), Design / Logic switching, the menus, the live preview, Test mode, files and samples.
    # ---------- panel layout: each workspace remembers its own widths and which panels are open ----------
    LAYOUT_DEFAULT = {"design": {"tw": 292, "rw": 330, "to": True, "ro": True}, "logic": {"tw": 330, "rw": 300, "to": True, "ro": True}, "code": {"tw": 300, "rw": 330, "to": True, "ro": True}}
    LAYOUT = clone(LAYOUT_DEFAULT)
    try:
        const s = JSON.parse(localStorage.getItem("omicron_layout_v2") or "null")
        if s:
            @arrow
            def _cbwlg8_579(k):
                if s[k]:
                    LAYOUT[k] = Object.assign({}, LAYOUT_DEFAULT[k], s[k])
            ["design", "logic", "code"].forEach(_cbwlg8_579)
    except Exception as e:
        pass
    @arrow
    def _cbwlg8_580():
        try:
            localStorage.setItem("omicron_layout_v2", JSON.stringify(LAYOUT))
        except Exception as e:
            pass
    saveLayout = _cbwlg8_580
    def applyLayout():
        L = LAYOUT[mode]
        m = $("main")
        m.style.setProperty("--tw", (L.tw + "px") if L.to else "0px")
        m.style.setProperty("--rw", (L.rw + "px") if L.ro else "0px")
        m.classList.toggle("no-tool", not L.to)
        m.classList.toggle("no-right", not L.ro)
        afterResize()
    def afterResize():
        if mode == "design":
            requestAnimationFrame(applyZoom)
    def dragSplit(id, key, openKey, sign, min, max):
        sp = $(id)
        @arrow
        def _cbwlg8_581(e):
            e.preventDefault()
            L = LAYOUT[mode]
            start = e.clientX
            w0 = L[key] if L[openKey] else 0
            sp.setPointerCapture(e.pointerId)
            sp.classList.add("drag")
            @arrow
            def _cbwlg8_582(ev):
                w = w0 + ((ev.clientX - start) * sign)
                if w < 110:
                    L[openKey] = False
                else:
                    L[openKey] = True
                    L[key] = Math.max(min, Math.min(max, w))
                applyLayout()
            mv = _cbwlg8_582
            @arrow
            def _cbwlg8_583():
                sp.classList.remove("drag")
                sp.removeEventListener("pointermove", mv)
                sp.removeEventListener("pointerup", up)
                saveLayout()
            up = _cbwlg8_583
            sp.addEventListener("pointermove", mv)
            sp.addEventListener("pointerup", up)
        sp.addEventListener("pointerdown", _cbwlg8_581)
        @arrow
        def _cbwlg8_584():
            L = LAYOUT[mode]
            L[openKey] = not L[openKey]
            if L[openKey] and (L[key] < min):
                L[key] = min
            applyLayout()
            saveLayout()
        sp.addEventListener("dblclick", _cbwlg8_584)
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
        [*$("modes").children].forEach(lambda b: b.classList.toggle("on", b.dataset.m == m))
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
    @arrow
    def _cbwlg8_585(e):
        b = e.target.closest("button")
        if b:
            setMode(b.dataset.m)
    $("modes").addEventListener("click", _cbwlg8_585)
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
    @arrow
    def _cbwlg8_586(e):
        proj.name = e.target.value
        store()
    $("pname").addEventListener("input", _cbwlg8_586)
    # ---------- the live preview in Logic, and Test mode ----------
    mini = None
    miniOpen = True
    test = None
    MW = 360
    def drawMini():
        if (mode != "logic") or (not proj):
            return
        if mini:
            return
        const s = $("mscreen")
        s.style.transform = ("scale(" + (MW / DW)) + ")"
        @arrow
        def _cbwlg8_587():
            pass
        @arrow
        def _cbwlg8_588():
            pass
        OmiRT(clone(proj), s, {"design": True, "say": _cbwlg8_587, "error": _cbwlg8_588})
    def startMini():
        stopMini(True)
        const s = $("mscreen")
        $("mini").classList.add("open")
        if not miniOpen:
            toggleMini()
        @arrow
        def _cbwlg8_589(i):
            conFault(i)
            miniSay("Oops: " + (i.message or i.type))
        mini = OmiRT(runCopy(), s, appOpts({"say": lambda m: miniSay(m), "error": lambda e: miniSay("Oops: " + e.message), "fault": _cbwlg8_589, "stopped": lambda: stopMini()}))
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
        miniSay.t = setTimeout(lambda: t.classList.remove("on"), 2500)
    def toggleMini():
        miniOpen = not miniOpen
        $("mini").classList.toggle("shut", not miniOpen)
        $("mtog").innerHTML = ic("chevD" if miniOpen else "chevU")
    $("mflag").addEventListener("click", startMini)
    $("mstop").addEventListener("click", lambda: stopMini())
    $("mtog").addEventListener("click", toggleMini)
    # Test mode: the app fills the whole window and adapts to its size, like it will when it is really used.
    def openTest():
        closeTest()
        stopMini(True)
        stopCode(True)
        $("testmode").hidden = False
        root = $("troot")
        root.textContent = ""
        @arrow
        def _cbwlg8_590(i):
            conFault(i)
            say(("Oops: " + (i.message or i.type)) + " (see the Console in Code)")
        test = {"rt": OmiRT(runCopy(), root, appOpts({"say": lambda m: say(m), "error": lambda e: say("Oops: " + e.message), "fault": _cbwlg8_590, "stopped": lambda: say("The app stopped")}))}
        @arrow
        def _cbwlg8_591():
            $("tsize").textContent = ((root.clientWidth + " × ") + root.clientHeight) + " px"
        rep = _cbwlg8_591
        rep()
        if window.ResizeObserver:
            test.ro = new ResizeObserver(rep)
            test.ro.observe(root)
        sc = proj.nodes[0]
        root.style.background = (sc.props and sc.props.bg) or "#fff"
    def closeTest():
        if not test:
            return
        test.rt.stop()
        if test.ro:
            test.ro.disconnect()
        test = None
        $("troot").textContent = ""
        $("testmode").hidden = True
    @arrow
    def _cbwlg8_592():
        if test:
            closeTest()
        else:
            openTest()
    $("test").addEventListener("click", _cbwlg8_592)
    $("tstop").addEventListener("click", closeTest)
    @arrow
    def _cbwlg8_593(e):
        if (e.key == "Escape") and test:
            closeTest()
            return
        if ((not app.contains(e.target)) or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName)) or test:
            return
        if (e.metaKey or e.ctrlKey) and (e.key.toLowerCase() == "z"):
            e.preventDefault()
            goHist(1 if e.shiftKey else (-1))
        elif (e.metaKey or e.ctrlKey) and (e.key.toLowerCase() == "y"):
            e.preventDefault()
            goHist(1)
    document.addEventListener("keydown", _cbwlg8_593)
    $("undo").addEventListener("click", lambda: goHist(-1))
    $("redo").addEventListener("click", lambda: goHist(1))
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
    @arrow
    def _cbwlg8_594():
        if openMenu:
            openMenu.remove()
            openMenu = None
    closeMenu = _cbwlg8_594
    @arrow
    def _cbwlg8_595(e):
        if ((openMenu and (not openMenu.contains(e.target))) and (not e.target.closest("[aria-haspopup]"))) and (not e.target.closest("#viewbtn,#helpbtn")):
            closeMenu()
    document.addEventListener("pointerdown", _cbwlg8_595, True)
    def showMenu(btn, items, cls):
        was = openMenu and (openMenu.__btn == btn)
        closeMenu()
        if was:
            return
        m = el("div", "menu " + (cls or ""))
        m.__btn = btn
        @arrow
        def _cbwlg8_596(it):
            if it == "-":
                m.appendChild(el("hr"))
                return
            if it.head:
                m.appendChild(el("div", "mh2", esc(it.head)))
                return
            if it.text:
                m.appendChild(el("div", "mtext", it.text))
                return
            b = el("button", "chk" if it.on else "", ((("<i>" + ("✓" if it.on else "")) + "</i>") if (it.on != None) else "") + esc(it.label))
            b.type = "button"
            @arrow
            def _cbwlg8_597():
                closeMenu()
                it.run()
            b.addEventListener("click", _cbwlg8_597)
            m.appendChild(b)
        items.forEach(_cbwlg8_596)
        app.appendChild(m)
        r = btn.getBoundingClientRect()
        m.style.top = (r.bottom + 8) + "px"
        m.style.left = Math.max(8, Math.min(r.left, innerWidth - 270)) + "px"
        openMenu = m
    @arrow
    def _cbwlg8_602():
        @arrow
        def _cbwlg8_603():
            setMode("code")
            runCode()
        @arrow
        def _cbwlg8_605(k):
            @arrow
            def _cbwlg8_606():
                load(SAMPLES[k]())
                store()
            return {"label": k, "run": _cbwlg8_606}
        return showMenu($("filebtn"), [{"label": "New project", "run": newProject}, {"label": "Open project...", "run": lambda: $("file").click()}, {"label": "Save project (download file)", "run": saveFile}, {"label": "Run the code (F5)", "run": _cbwlg8_603}, {"label": "Download as a web page (HTML)", "run": lambda: exportHtml(False)}, {"label": "Download as a web page with Suave inside (bigger)", "run": lambda: exportHtml(True)}, "-", {"head": "Samples"}].concat(Object.keys(SAMPLES).map(_cbwlg8_605)))
    $("filebtn").addEventListener("click", _cbwlg8_602)
    @arrow
    def _cbwlg8_610():
        @arrow
        def _cbwlg8_611():
            LAYOUT[mode] = clone(LAYOUT_DEFAULT[mode])
            applyLayout()
            saveLayout()
        @arrow
        def _cbwlg8_612():
            snapOn = not snapOn
            applyZoom()
        @arrow
        def _cbwlg8_613():
            view.fit = True
            if mode == "design":
                applyZoom()
        return showMenu($("viewbtn"), [{"head": ("Layout (" + ("Design" if (mode == "design") else ("Code" if (mode == "code") else "Logic"))) + ")"}, {"label": "Toolbox", "on": LAYOUT[mode].to, "run": lambda: togglePanel("to")}, {"label": "Explorer and Properties", "on": LAYOUT[mode].ro, "run": lambda: togglePanel("ro")}, {"label": "Restore the default layout", "run": _cbwlg8_611}, "-", {"head": "Canvas"}, {"label": "Snap to guides", "on": snapOn, "run": _cbwlg8_612}, {"label": "Fit canvas to window", "run": _cbwlg8_613}, "-", {"head": "Look"}, {"label": "Poolside (light, like Vida)", "on": app.dataset.theme != "dark", "run": lambda: setTheme("pool")}, {"label": "Twilight (dark)", "on": app.dataset.theme == "dark", "run": lambda: setTheme("dark")}])
    $("viewbtn").addEventListener("click", _cbwlg8_610)
    $("helpbtn").addEventListener("click", lambda: showMenu($("helpbtn"), [{"head": "Design"}, {"text": "Click an object to select it. Drag it to move it, drag the squares to resize it. Arrow keys nudge it, Delete removes it."}, {"text": "Space + drag (or middle mouse) pans. Ctrl + scroll zooms."}, {"text": "Position and Size are <b>Scale %</b> (a share of the parent) plus <b>Offset px</b>."}, "-", {"head": "Logic"}, {"text": "Pick a category on the left, drag blocks into the middle. Click a stack to run it in the Preview."}, "-", {"head": "Code (Ripple, a Python-like language)"}, {"text": "Every component is an object named like in the Explorer: <b>Title.text = \"Hi\"</b>. Name a function <b>Button_clicked</b> and it runs when that button is pressed. <b>F5</b> runs, click a line number for a breakpoint, <b>F10</b> / <b>F11</b> step. The box under the editor is an immediate window."}, "-", {"head": "Test"}, {"text": "Test fills the window with your app. Resize the window to see it adapt. Esc closes it."}], "wide"))
    # ---------- files ----------
    def dl(blob, name):
        a = el("a")
        a.href = URL.createObjectURL(blob)
        a.download = name
        document.body.appendChild(a)
        a.click()
        @arrow
        def _cbwlg8_614():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cbwlg8_614, 1500)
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
        dl(new Blob([JSON.stringify(proj, None, 1)], {"type": "application/json"}), (proj.name or "app").replace(regex("[^\\w -]+", "g"), "") + ".omiapp.json")
    $("new").addEventListener("click", newProject)
    $("save").addEventListener("click", saveFile)
    $("open").addEventListener("click", lambda: $("file").click())
    @arrow
    def _cbwlg8_615(e):
        f = e.target.files[0]
        if not f:
            return
        r = new FileReader()
        @arrow
        def _cbwlg8_616():
            try:
                const o = JSON.parse(r.result)
                if (not o.nodes) or (not o.nodes.length):
                    raise 0
                load(o)
                store()
            except Exception as x:
                say("That file is not an app from the builder.")
        r.onload = _cbwlg8_616
        r.readAsText(f)
        e.target.value = ""
    $("file").addEventListener("change", _cbwlg8_615)
    async def exportHtml(inlineSuave):
        usesSuave = proj.nodes.some(lambda n: n.type == "suave") or (JSON.stringify(proj.nodes.map(lambda n: n.script or [])).indexOf("\"t\":\"suave") >= 0)
        sv = ""
        if usesSuave:
            if inlineSuave:
                try:
                    const r = await fetch(window.OMI_SUAVE_URL or "suave.js")
                    if not r.ok:
                        raise 0
                    sv = ("<script>" + (await r.text()).replace(regex("<\\/script", "gi"), "<\\/script")) + "</script>"
                except Exception as e:
                    say("Could not get Suave to put inside the file. Check your connection and try again.")
                    return
            else:
                sv = "<script>window.OMI_SUAVE_URL=\"https://radii-office.com/omicron/apps/suave.js\";</script>"
        # the app's own styles: every rule about .rt-* parts (text box styles, frame styles, input styles that start with :is(...), HTML elements), but nothing about the editor itself
        @arrow
        def _cbwlg8_617(r):
            t = r.cssText
            if r.cssRules and (not r.selectorText):
                return (regex("\\.rt-", "").test(t) and (not regex("#screen|#mscreen|\\.sp-pv|\\.omi|#mstage", "").test(t))) and (not (r.cssRules.length and Array.from(r.cssRules).some(lambda x: x.selectorText and (not regex("\\.rt-", "").test(x.selectorText)))))
            return regex("\\.rt-", "").test(r.selectorText or "") and (not regex("#screen|#mscreen|\\.sp-pv|\\.omi|#mstage", "").test(r.selectorText))
        ours = _cbwlg8_617
        @arrow
        def _cbwlg8_618(sh):
            try:
                return Array.from(sh.cssRules).filter(ours).map(lambda r: r.cssText).join("\n")
            except Exception as e:
                return ""
        css = Array.from(document.styleSheets).map(_cbwlg8_618).join("\n")
        # the same ground rules the editor's preview stands on, so every box, font and input measures exactly the same in the downloaded page
        base = "*,*::before,*::after{box-sizing:border-box}:where(#app,#app *){font-family:\"DM Sans\",system-ui,sans-serif}:where(#app) :is(button,input,select,textarea){font:inherit;color:inherit}:where(#app) button{cursor:pointer}[hidden]{display:none!important}"
        kd = "<script>window.__KeydownNoAuto=true;window.KD_ENGINE_URL=\"https://radii-office.com/Keydown.js?v=20261222a\";</script><script src=\"https://radii-office.com/docs/kd-dark.js?v=20261219p\"></script>" if proj.nodes.some(lambda n: (n.type == "label") and n.props.kd) else ""
        needRp = (not (not RPL)) and (units().some(lambda u: hasCodeText(u.code)) or (JSON.stringify(proj.nodes.map(lambda n: n.script or [])).indexOf("\"t\":\"py") >= 0))
        html = ((((((((((((("<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(proj.name)) + "</title><link rel=\"preconnect\" href=\"https://fonts.googleapis.com\"><link href=\"https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&display=swap\" rel=\"stylesheet\"><style>") + base) + "html,body{margin:0;height:100%;font:500 16px \"DM Sans\",system-ui,sans-serif;color:#14161f}#app{height:100%;overflow:auto;position:relative}") + css) + "</style></head><body><div id=\"app\"></div>") + kd) + sv) + "<script>window.__KeydownNoAuto=true;const PROJECT = ") + JSON.stringify(runCopy()).replace(regex("<", "g"), "\\u003c")) + ";\n") + ((window.OmiRipple.toString() + "\n") if needRp else "")) + window.OmiRT.toString()) + "\nconst root = document.getElementById(\"app\"); RT(PROJECT, root, {}); const s = root.querySelector(\".rt-box\"); if (s) { s.style.background = PROJECT.nodes[0].props.bg || \"#fff\"; }</script></body></html>"
        dl(new Blob([html], {"type": "text/html"}), (proj.name or "app").replace(regex("[^\\w -]+", "g"), "") + ".html")
    # ---------- samples: little apps that show the nodes talking to each other (the old ones flow like before; the last one uses Scale + Offset and modifiers) ----------
    SZ = lambda xo, yo, w, h: {"pos": {"xs": 0, "xo": xo, "ys": 0, "yo": yo}, "dim": {"xs": 0, "xo": w, "ys": 0, "yo": h}, "anchor": {"x": 0, "y": 0}}
    S = lambda id, type, name, parent, props, script: {"id": id, "type": type, "name": name, "parent": parent, "props": Object.assign(clone(TYPES[type].props), props or {}), "script": script or []}
    hat = lambda t, o: Object.assign({"t": t}, o)
    @arrow
    def _cbwlg8_619():
        # a web page made of real HTML elements, with a Suave script that fills it in
        # Suave functions called from blocks
        # ----- samples written in Ripple, the Python-like language (open the Code workspace to read them) -----
        g = lambda xs, xo, ys, yo, w, h, ax, ay: {"pos": {"xs": xs, "xo": xo, "ys": ys, "yo": yo}, "dim": {"xs": 0, "xo": w, "ys": 0, "yo": h}, "anchor": {"x": 0.5 if (ax == None) else ax, "y": 0.5 if (ay == None) else ay}}
        return {"name": "Free layout", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"free": True, "bg": "#1b2140"}), S("n2", "label", "Title", "n1", Object.assign({"text": "Scale + Offset", "size": 44, "color": "#ffffff"}, g(0.5, 0, 0, 70, 560, 70))), S("n3", "box", "Card", "n1", Object.assign({"free": True, "bg": "#2f3b63", "radius": 16}, g(0.5, 0, 0.55, 0, 520, 300))), S("n4", "label", "Note", "n3", Object.assign({"text": "Centered with 50% + 0px", "size": 22, "color": "#dfe3f0"}, g(0.5, 0, 0, 56, 440, 40))), S("n5", "button", "Left", "n3", Object.assign({"text": "Left"}, g(0, 90, 1, -60, 140, 52))), S("n6", "button", "Right", "n3", Object.assign({"text": "Right", "bg": "#7b859d"}, g(1, -90, 1, -60, 140, 52))), S("n7", "maspect", "AspectRatio", "n3", {"ratio": 1.73})]}
    SAMPLES = {"Counter": lambda: {"name": "Counter", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center"}), S("n2", "label", "Count", "n1", {"text": "0", "size": 72}), S("n3", "box", "Row", "n1", {"dir": "row", "gap": 12}), S("n4", "button", "Plus", "n3", {"text": "+1"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "change", "node": "n2", "prop": "text", "v": {"lit": 1}}]}]), S("n5", "button", "Reset", "n3", {"text": "Reset", "bg": "#7b859d"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "set", "node": "n2", "prop": "text", "v": {"lit": 0}}]}])]}, "Greeter": lambda: {"name": "Greeter", "vars": {}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center"}), S("n2", "picture", "Wave", "n1", {"emoji": "👋"}), S("n3", "input", "Name", "n1", {"placeholder": "Your name"}), S("n4", "button", "Go", "n1", {"text": "Say hello"}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "clicked"}), {"t": "set", "node": "n5", "prop": "text", "v": {"t": "join", "a": {"lit": "**Hello,** "}, "b": {"t": "get", "node": "n3", "prop": "value"}}}, {"t": "emit", "name": "greeted", "v": {"lit": ""}}]}]), S("n5", "label", "Greeting", "n1", {"text": "", "kd": True}, [{"x": 20, "y": 20, "blocks": [hat("recv", {"name": "greeted"}), {"t": "beep", "v": {"lit": 660}}]}])]}, "HTML page + Suave": lambda: {"name": "HTML page", "vars": {"visits": 0}, "watch": {}, "nodes": [S("n1", "screen", "Screen", None, {"free": True, "bg": "#ffffff"}), S("n2", "heading", "Title", "n1", Object.assign({"text": "My web page", "level": "1", "color": "#0c4a6e"}, SZ(40, 24, 640, 60))), S("n3", "paragraph", "Intro", "n1", Object.assign({"text": "This page is made of real HTML elements: a heading, a paragraph, a list, a table and a dropdown.", "size": 18}, SZ(40, 96, 640, 60))), S("n4", "list", "Things", "n1", Object.assign({"items": "Nodes\nBlocks\nHTML\nSuave", "ordered": True, "size": 18}, SZ(40, 170, 240, 130))), S("n5", "table", "Scores", "n1", Object.assign({"data": "Name,Score\nAda,10\nGrace,12\nLinus,9", "size": 16}, SZ(320, 170, 360, 130))), S("n6", "select", "Color", "n1", Object.assign({"options": "Red\nGreen\nBlue", "value": "Green"}, SZ(40, 320, 220, 40))), S("n7", "paragraph", "Pick", "n1", Object.assign({"text": "Pick a color above.", "size": 18, "color": "#0b6bcb"}, SZ(320, 322, 360, 36)), [{"x": 20, "y": 20, "blocks": [{"t": "when", "node": "n6", "event": "changed"}, {"t": "set", "node": "this", "prop": "text", "v": {"t": "join", "a": {"lit": "You picked "}, "b": {"t": "sig"}}}]}]), S("n8", "suave", "Brain", "n1", {"code": "// Suave runs when the page starts and can change any node by its name.\nnode_set(\"Title\", \"text\", \"Hello from Suave!\")\nnode_set(\"Intro\", \"text\", \"There are {4 * 5} reasons to love {\"web pages\".upper()}.\")"})]}, "Suave calculator": lambda: {"name": "Suave calculator", "vars": {"answer": ""}, "watch": {"answer": True}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center", "bg": "#f1f5f9", "gap": 14}), S("n2", "heading", "Title", "n1", {"text": "Suave calculator", "level": "2", "color": "#0f172a", "align": "center"}), S("n3", "input", "Number", "n1", {"value": "12", "placeholder": "A number"}), S("n4", "button", "Square", "n1", {"text": "Square it", "bg": "#14b8a6"}, [{"x": 20, "y": 20, "blocks": [{"t": "when", "node": "this", "event": "clicked"}, {"t": "set", "node": "n5", "prop": "text", "v": {"t": "suavecall", "fn": "square", "a": {"t": "get", "node": "n3", "prop": "value"}}}]}]), S("n5", "label", "Result", "n1", {"text": "...", "color": "#0f172a", "size": 34}), S("n6", "suave", "Maths", "n1", {"code": "fn square(n) { n * n }"})]}, "Python: Todo list": lambda: {"name": "Todo list", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A todo list in Ripple, a Python-like language.\n# Tick a task to finish it. Your list is saved for next time (storage).\n\ntasks = storage.get(\"tasks\", [\"Try Omicron Apps\", \"Write some code\"])\n\ndef show():\n    for old in Tasks.children:\n        old.remove()\n    for i, text in enumerate(tasks):\n        box = Tasks.add(\"checkbox\", text=text)\n        box.on(\"toggled\", finisher(i))\n    Info.text = f\"{len(tasks)} task(s) left\"\n\ndef finisher(i):\n    def done(checked):\n        if checked:\n            tasks.pop(i)\n            storage.set(\"tasks\", tasks)\n            show()\n    return done\n\ndef add_task():\n    text = Task.value.strip()\n    if text:\n        tasks.append(text)\n        storage.set(\"tasks\", tasks)\n        Task.clear()\n        show()\n\ndef Add_clicked():\n    add_task()\n\ndef Task_submitted(value):\n    add_task()\n\nshow()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#f8fafc", "gap": 12, "justify": "start", "padding": 28}), S("n2", "label", "Title", "n1", {"text": "My tasks", "size": 34, "color": "#0f172a"}), S("n3", "box", "Entry", "n1", {"dir": "row", "gap": 8}), S("n4", "input", "Task", "n3", {"placeholder": "What needs doing?"}), S("n5", "button", "Add", "n3", {"text": "Add", "bg": "#14b8a6"}), S("n6", "box", "Tasks", "n1", {"dir": "column", "gap": 6, "padding": 14, "bg": "#ffffff", "radius": 14, "align": "start"}), S("n7", "label", "Info", "n1", {"text": "", "size": 15, "color": "#64748b", "bold": False})]}, "Python: Calculator": lambda: {"name": "Calculator", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A calculator. The buttons are made by a loop, and eval() does the maths.\n# You can also use the keyboard (on_key).\n\nexpr = \"\"\n\ndef press(key):\n    global expr\n    if key == \"C\":\n        expr = \"\"\n    elif key == \"=\":\n        try:\n            expr = str(eval(expr))\n        except Exception:\n            expr = \"Error\"\n    else:\n        if expr == \"Error\":\n            expr = \"\"\n        expr += key\n    Display.text = expr or \"0\"\n\nfor key in [\"7\", \"8\", \"9\", \"/\", \"4\", \"5\", \"6\", \"*\", \"1\", \"2\", \"3\", \"-\", \"0\", \".\", \"=\", \"+\"]:\n    color = \"#f59e0b\" if key in \"/*-+=\" else \"#334155\"\n    b = Keys.add(\"button\", text=key, size=26, bg=color, radius=14)\n    b.on(\"clicked\", lambda key=key: press(key))\n\nclear = Keys.add(\"button\", text=\"C\", size=26, bg=\"#ef4444\", radius=14)\nclear.on(\"clicked\", lambda: press(\"C\"))\n\ndef on_key(key):\n    if key in \"0123456789.+-*/\":\n        press(key)\n    elif key == \"Enter\":\n        press(\"=\")\n    elif key == \"Escape\":\n        press(\"C\")\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#0f172a", "gap": 14, "justify": "center", "align": "stretch", "padding": 28}), S("n2", "label", "Display", "n1", {"text": "0", "size": 46, "color": "#ffffff", "align": "right"}), S("n3", "box", "Keys", "n1", {"gap": 8, "align": "stretch"}), S("n4", "mgrid", "Grid", "n3", {"columns": 4, "gap": 8, "align": "stretch"})]}, "Python: Stopwatch": lambda: {"name": "Stopwatch", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A stopwatch. every(0.1, tick) calls tick ten times a second.\n\nelapsed = 0.0\nrunning = False\n\ndef show():\n    minutes = int(elapsed // 60)\n    seconds = elapsed % 60\n    Time.text = f\"{minutes:02d}:{seconds:04.1f}\"\n\ndef tick():\n    global elapsed\n    if running:\n        elapsed += 0.1\n        show()\n\ndef Start_clicked():\n    global running\n    running = True\n\ndef Stop_clicked():\n    global running\n    running = False\n\ndef Reset_clicked():\n    global elapsed, running\n    elapsed = 0.0\n    running = False\n    show()\n\nevery(0.1, tick)\nshow()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#14161f", "gap": 18, "justify": "center"}), S("n2", "label", "Time", "n1", {"text": "00:00.0", "size": 76, "color": "#ffffff"}), S("n3", "box", "Row", "n1", {"dir": "row", "gap": 12}), S("n4", "button", "Start", "n3", {"text": "Start", "bg": "#10b981"}), S("n5", "button", "Stop", "n3", {"text": "Stop", "bg": "#ef4444"}), S("n6", "button", "Reset", "n3", {"text": "Reset", "bg": "#64748b"})]}, "Python: Guess the number": lambda: {"name": "Guess the number", "vars": {}, "watch": {}, "code": [{"id": "u1", "name": "main", "code": "# A guessing game: a class, random numbers, and try / except.\nimport random\n\nclass Game:\n    def __init__(self):\n        self.reset()\n\n    def reset(self):\n        self.secret = random.randint(1, 100)\n        self.tries = 0\n\n    def guess(self, n):\n        self.tries += 1\n        if n < self.secret:\n            return \"Too low!\"\n        if n > self.secret:\n            return \"Too high!\"\n        return f\"Yes! It was {self.secret}. You needed {self.tries} tries.\"\n\ngame = Game()\nHint.text = \"I am thinking of a number from 1 to 100\"\n\ndef Go_clicked():\n    try:\n        n = int(Guess.value)\n    except ValueError:\n        Hint.text = \"Please type a whole number\"\n        return\n    Hint.text = game.guess(n)\n    Tries.text = f\"Tries: {game.tries}\"\n    if n == game.secret:\n        game.reset()\n    Guess.clear()\n"}], "nodes": [S("n1", "screen", "Screen", None, {"bg": "#eef2ff", "gap": 14, "justify": "center"}), S("n2", "label", "Hint", "n1", {"text": "", "size": 24, "color": "#312e81"}), S("n3", "input", "Guess", "n1", {"placeholder": "Your guess"}), S("n4", "button", "Go", "n1", {"text": "Guess!", "bg": "#6366f1"}), S("n5", "label", "Tries", "n1", {"text": "Tries: 0", "size": 16, "color": "#64748b", "bold": False})]}, "Traffic light": lambda: {"name": "Traffic light", "vars": {"step": 0}, "watch": {"step": True}, "nodes": [S("n1", "screen", "Screen", None, {"justify": "center", "bg": "#14161f"}), S("n2", "label", "Light", "n1", {"text": "STOP", "size": 54, "color": "#ef4444"}), S("n3", "timer", "Clock", "n1", {"interval": 1500, "running": True}, [{"x": 20, "y": 20, "blocks": [hat("when", {"node": "this", "event": "tick"}), {"t": "chgvar", "name": "step", "v": {"lit": 1}}, {"t": "if", "cond": {"t": "cmp", "op": ">", "a": {"t": "var", "name": "step"}, "b": {"lit": 2}}, "body": [{"t": "setvar", "name": "step", "v": {"lit": 0}}], "els": []}, {"t": "emit", "name": "light", "v": {"t": "var", "name": "step"}}]}]), S("n4", "label", "Message", "n1", {"text": "", "color": "#cbd5e1", "size": 18}, [{"x": 20, "y": 20, "blocks": [hat("recv", {"name": "light"}), {"t": "if", "cond": {"t": "cmp", "op": "=", "a": {"t": "sig"}, "b": {"lit": 0}}, "body": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "STOP"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#ef4444"}}], "els": [{"t": "if", "cond": {"t": "cmp", "op": "=", "a": {"t": "sig"}, "b": {"lit": 1}}, "body": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "READY"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#f59e0b"}}], "els": [{"t": "set", "node": "n2", "prop": "text", "v": {"lit": "GO"}}, {"t": "set", "node": "n2", "prop": "color", "v": {"lit": "#10b981"}}]}]}, {"t": "set", "node": "this", "prop": "text", "v": {"t": "join", "a": {"lit": "step "}, "b": {"t": "sig"}}}]}])]}, "Free layout": _cbwlg8_619}
    # ---------- start ----------
    window.OmiBuilder = {"project": lambda: proj, "load": load, "blank": blank, "SAMPLES": SAMPLES, "register": register, "registerCategory": registerCategory, "setMode": setMode, "test": openTest, "closeTest": closeTest, "select": lambda id: select(id), "run": startMini, "stop": stopMini, "layout": lambda: LAYOUT, "code": lambda: CE, "runCode": runCode, "stopCode": stopCode, "goTo": goTo, "unitsOf": units, "ripple": lambda: RPL}
    saved = None
    try:
        saved = JSON.parse(localStorage.getItem("omicron_app_v1") or "null")
    except Exception as e:
        pass
    m0 = "design"
    try:
        js(r"""{ const mm = localStorage.getItem('omicron_mode'); m0 = mm === 'logic' || mm === 'code' ? mm : 'design'; }""")
    except Exception as e:
        pass
    if (saved and saved.nodes) and saved.nodes.length:
        load(saved)
    else:
        load(SAMPLES.Counter())
    applyLayout()
    if m0 != "design":
        setMode(m0)
_cbwlg8_371()
