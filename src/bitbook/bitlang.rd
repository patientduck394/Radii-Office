# radix: js
# =====================================================================
# BitLang! The tiny game language behind Bitbook's Programs skill.
# A Python-feeling language with indentation, `fn` functions and event
# functions (onstart, onframe, onkey, onend), document-only output,
# rich-text output lines and skills (like BeepBox songs).
#
# This file has no dependencies: Bitbook and Omicron both load it, and any
# `.bl-prog` block in a note or page comes alive when you click it!
# Identical copy in Bitbook and Omicron.
# =====================================================================
def _cbvkio_1():
    js("'use strict'")
    # ================= Errors =================
    def BitError(msg, line):
        this.message = msg
        this.line = line or 0
    BitError.prototype = Object.create(Error.prototype)
    def fail(line, msg):
        raise new BitError(msg, line)
    # ================= Lexer =================
    KEYWORDS = {"fn": 1, "var": 1, "temp": 1, "if": 1, "elif": 1, "else": 1, "while": 1, "for": 1, "in": 1, "return": 1, "break": 1, "continue": 1, "pass": 1, "and": 1, "or": 1, "not": 1, "true": 1, "false": 1, "null": 1}
    # off is either a number (lines before this text) or a list giving the real source line of every line of it
    def lineAt(off, n):
        if Array.isArray(off):
            return off[n] if (off[n] != undefined) else ((off[off.length - 1] + ((n - off.length) + 1)) if off.length else (n + 1))
        return ((off or 0) + n) + 1
    def lex(src, off):
        tokens = []
        lines = String(src).replace(regex("\\r\\n?", "g"), "\n").split("\n")
        stack = [0]
        depth = 0
        # brackets: newlines inside them don't end a statement
        cont = False
        # a line that ends with & carries on into the next line
        cfor let ln = 0; ln < lines.length; ln += 1:
            let line = lines[ln]
            const lineNo = lineAt(off, ln)
            let i = 0
            const joining = cont
            cont = False
            if joining and regex("^\\s*(#.*)?$", "").test(line):
                cont = True
                continue
            if (depth == 0) and (not joining):
                # blank or comment-only lines are ignored
                if regex("^\\s*(#.*)?$", "").test(line):
                    continue
                let ind = 0
                while (i < line.length) and ((line[i] == " ") or (line[i] == "\t")):
                    ind += 4 if (line[i] == "\t") else 1
                    i += 1
                if ind > stack[stack.length - 1]:
                    stack.push(ind)
                    tokens.push({"t": "INDENT", "line": lineNo})
                else:
                    while ind < stack[stack.length - 1]:
                        stack.pop()
                        tokens.push({"t": "DEDENT", "line": lineNo})
                    if ind != stack[stack.length - 1]:
                        fail(lineNo, "The indentation does not line up with an earlier line!")
            while i < line.length:
                const c = line[i]
                if (c == " ") or (c == "\t"):
                    i += 1
                    continue
                if c == "#":
                    break
                # A bare link is a string: https://example.com/#song
                if (c == "h") and regex("^https?:\\/\\/", "").test(line.slice(i)):
                    const m = regex("^https?:\\/\\/[^\\s,)\\]}]*", "").exec(line.slice(i))
                    tokens.push({"t": "STR", "v": m[0], "line": lineNo})
                    i += m[0].length
                    continue
                if regex("[0-9]", "").test(c) or ((c == ".") and regex("[0-9]", "").test(line[i + 1] or "")):
                    const m = regex("^(0x[0-9a-fA-F]+|\\d*\\.?\\d+(?:[eE][+-]?\\d+)?)", "").exec(line.slice(i))
                    tokens.push({"t": "NUM", "v": Number(m[0]), "line": lineNo})
                    i += m[0].length
                    continue
                if regex("[A-Za-z_]", "").test(c):
                    const m = regex("^[A-Za-z_][A-Za-z0-9_]*", "").exec(line.slice(i))
                    const w = m[0]
                    tokens.push({"t": "KW", "v": w, "line": lineNo} if KEYWORDS[w] else {"t": "NAME", "v": w, "line": lineNo})
                    i += w.length
                    continue
                if (((((c == "\"") and (line[i + 1] == ">")) and tokens.length) and (tokens[tokens.length - 1].t == "OP")) and (tokens[tokens.length - 1].v == "]")) and (tokens[tokens.length - 1].line == lineNo):
                    tokens.push({"t": "OP", "v": "\">", "line": lineNo})
                    # the mouse operator: matc Name ["old" ~> "x"] "> ["new" ~> "y"]
                    i += 2
                    continue
                if (c == "\"") or (c == "'"):
                    let j = i + 1
                    let out = ""
                    while (j < line.length) and (line[j] != c):
                        if (line[j] == "\\") and ((j + 1) < line.length):
                            const n = line[j + 1]
                            out += "\n" if (n == "n") else ("\t" if (n == "t") else n)
                            j += 2
                        else:
                            js(r"""out += line[j++];""")
                    if j >= line.length:
                        fail(lineNo, "This text is missing its closing quote!")
                    tokens.push({"t": "STR", "v": out, "line": lineNo})
                    i = j + 1
                    continue
                const two = line.slice(i, i + 2)
                if (((((((((((two == "~>") or (two == "<|")) or (two == "|>")) or (two == "**")) or (two == "==")) or (two == "!=")) or (two == "<=")) or (two == ">=")) or (two == "+=")) or (two == "-=")) or (two == "*=")) or (two == "/="):
                    tokens.push({"t": "OP", "v": two, "line": lineNo})
                    i += 2
                    continue
                if "+-*/%<>=()[]{},.:&;".indexOf(c) != (-1):
                    if "([{".indexOf(c) != (-1):
                        depth += 1
                    if ")]}".indexOf(c) != (-1):
                        depth = Math.max(0, depth - 1)
                    tokens.push({"t": "OP", "v": c, "line": lineNo})
                    i += 1
                    continue
                fail(lineNo, ("I do not know what \"" + c) + "\" means here!")
            if depth == 0:
                const last = tokens[tokens.length - 1]
                if ((last and (last.t == "OP")) and (last.v == "&")) and (last.line == lineNo):
                    cont = True
                else:
                    # (& at the end of a line: the next line joins this one)
                    tokens.push({"t": "NL", "line": lineNo})
        while stack.length > 1:
            stack.pop()
            tokens.push({"t": "DEDENT", "line": lines.length})
        tokens.push({"t": "EOF", "line": lines.length})
        return tokens
    # ================= Parser =================
    # lam(a; b; c): each ";" starts a new statement (a trailing & carries on into the next one).
    # Finds every lam( ... ) in the source and parses its statements as a little body, remembered by number.
    def scanTo(src, i, stopAt):
        # walks from i (just after an opener) to its matching ")" skipping strings, comments and bare links; returns the index
        depth = 0
        cfor ; i < src.length; i += 1:
            const c = src[i]
            if ((c == "\"") and (src[i + 1] == ">")) and regex("\\]\\s*$", "").test(src.slice(Math.max(0, i - 40), i)):
                i += 1
                continue
            if (c == "\"") or (c == "'"):
                const q = c
                i += 1
                while ((i < src.length) and (src[i] != q)) and (src[i] != "\n"):
                    if src[i] == "\\":
                        i += 1
                    i += 1
                continue
            if c == "#":
                while (i < src.length) and (src[i] != "\n"):
                    i += 1
                continue
            if ((c == "h") and regex("^https?:\\/\\/", "").test(src.slice(i, i + 8))) and (not regex("\\w", "").test(src[i - 1] or " ")):
                const m = regex("^https?:\\/\\/[^\\s,)\\]}]*", "").exec(src.slice(i))
                i += m[0].length - 1
                continue
            if ((c == "(") or (c == "[")) or (c == "{"):
                depth += 1
            elif ((c == ")") or (c == "]")) or (c == "}"):
                if depth == 0:
                    return i
                depth -= 1
        return -1
    def splitStatements(inner):
        out = []
        start = 0
        depth = 0
        cfor let i = 0; i < inner.length; i += 1:
            const c = inner[i]
            if ((c == "\"") and (inner[i + 1] == ">")) and regex("\\]\\s*$", "").test(inner.slice(Math.max(0, i - 40), i)):
                i += 1
                continue
            if (c == "\"") or (c == "'"):
                const q = c
                i += 1
                while ((i < inner.length) and (inner[i] != q)) and (inner[i] != "\n"):
                    if inner[i] == "\\":
                        i += 1
                    i += 1
                continue
            if c == "#":
                while (i < inner.length) and (inner[i] != "\n"):
                    i += 1
                continue
            if ((c == "h") and regex("^https?:\\/\\/", "").test(inner.slice(i, i + 8))) and (not regex("\\w", "").test(inner[i - 1] or " ")):
                const m = regex("^https?:\\/\\/[^\\s,)\\]}]*", "").exec(inner.slice(i))
                i += m[0].length - 1
                continue
            if ((c == "(") or (c == "[")) or (c == "{"):
                depth += 1
            elif ((c == ")") or (c == "]")) or (c == "}"):
                depth -= 1
            elif (c == ";") and (depth == 0):
                out.push({"t": inner.slice(start, i), "s": start})
                start = i + 1
        out.push({"t": inner.slice(start), "s": start})
        return out
    def inStringOrComment(text):
        q = ""
        cfor let i = 0; i < text.length; i += 1:
            const c = text[i]
            if q:
                if c == "\\":
                    i += 1
                elif c == q:
                    q = ""
            elif ((c == "\"") and (text[i + 1] == ">")) and regex("\\]\\s*$", "").test(text.slice(0, i)):
                i += 1
            elif (c == "\"") or (c == "'"):
                q = c
            elif c == "#":
                return True
        return not (not q)
    def preLam(src, ctx, off):
        if src.indexOf("lam") == (-1):
            return src
        out = ""
        last = 0
        re = regex("(^|[^\\w.])lam\\s*\\(", "g")
        let m
        js(r"""while ((m = re.exec(src))) {
            const open = m.index + m[0].length - 1;
            // make sure the match is not inside a string or a comment on its line
            const lineStart = src.lastIndexOf('\n', m.index) + 1;
            const before = src.slice(lineStart, m.index + m[1].length);
            if (inStringOrComment(before)) continue; // inside a quote or after a # on its line: leave it alone
            const close = scanTo(src, open + 1);
            if (close === -1) continue; // lex/parse will report the unclosed bracket
            const inner = src.slice(open + 1, close);
            const nlCount = function (upto) { return (src.slice(0, upto).match(/\n/g) || []).length; };
            const pieces = [], lineMap = [];
            splitStatements(inner).forEach(function (pc) {
                const lead = pc.t.length - pc.t.replace(/^\s+/, '').length;
                const text = pc.t.trim();
                if (!text) return;
                const startAbs = open + 1 + pc.s + lead;
                const startLine = lineAt(off || 0, nlCount(startAbs));
                text.split('\n').forEach(function (_, kk) { lineMap.push(startLine + kk); });
                pieces.push(text);
            });
            const idx = ctx.lams.length;
            ctx.lams.push([]);
            ctx.lams[idx] = parse(pieces.join('\n'), ctx, lineMap);
            const nlIn = (inner.match(/\n/g) || []).length;
            out += src.slice(last, m.index + m[1].length) + 'lam(' + idx + new Array(nlIn + 1).join('\n') + ')';
            last = close + 1;
            re.lastIndex = close + 1;
        }""")
        return out + src.slice(last)
    # A drawing made with ✏️ Draw sits in the code as its own line, @@ink="strokes='...'": it runs as ink("...")
    def preInk(src):
        if src.indexOf("@@ink=") == (-1):
            return src
        def _cbvkio_2(m, ind, strokes):
            return ((ind + "ink(\"") + strokes) + "\")"
        return src.replace(regex("^([ \\t]*)@@ink=\"strokes='([^'\"\\n]*)'\"[ \\t]*$", "gm"), _cbvkio_2)
    def parse(src, ctx, off):
        if not ctx:
            ctx = {"lams": []}
        src = preInk(src)
        src = preLam(src, ctx, off or 0)
        toks = lex(src, off or 0)
        p = 0
        def _cbvkio_3():
            return toks[p]
        peek = _cbvkio_3
        def _cbvkio_4():
            js(r"""return toks[p++];""")
        next = _cbvkio_4
        def _cbvkio_5(v):
            t = toks[p]
            return (t.t == "OP") and (t.v == v)
        isOp = _cbvkio_5
        def _cbvkio_6(v):
            t = toks[p]
            return (t.t == "KW") and (t.v == v)
        isKw = _cbvkio_6
        def expectOp(v):
            t = next()
            if (t.t != "OP") or (t.v != v):
                fail(t.line, ("I expected \"" + v) + "\" here!")
            return t
        def expectNL():
            t = peek()
            if t.t == "NL":
                p += 1
                return
            if (t.t == "EOF") or (t.t == "DEDENT"):
                return
            fail(t.line, "There is something extra at the end of this line!")
        def block():
            expectOp(":")
            nl = next()
            if nl.t != "NL":
                fail(nl.line, "After \":\" the code goes on the next lines, indented!")
            ind = next()
            if ind.t != "INDENT":
                fail(ind.line, "This needs indented lines under it!")
            const body = []
            while (peek().t != "DEDENT") and (peek().t != "EOF"):
                body.push(statement())
            if peek().t == "DEDENT":
                p += 1
            return body
        def statement():
            t = peek()
            line = t.line
            if ((((t.t == "NAME") and (t.v == "matc")) and (toks[p + 1].t == "NAME")) and (toks[p + 2].t == "OP")) and (toks[p + 2].v == "["):
                # matc Name ["old key" ~> old value] "> ["new key" ~> new value]   - changes one pair of a matcher
                p += 1
                const name = next().v
                def _cbvkio_7():
                    expectOp("[")
                    k = expr()
                    if not isOp("~>"):
                        fail(peek().line, "matc reads: matc Name [\"old\" ~> \"old value\"] \"> [\"new\" ~> \"new value\"]!")
                    p += 1
                    const v = expr()
                    expectOp("]")
                    return {"k": k, "v": v}
                const pairIn = _cbvkio_7
                const from_ = pairIn()
                if not isOp("\">"):
                    fail(peek().line, "matc needs the mouse operator \"> between the old pair and the new one!")
                p += 1
                const to = pairIn()
                expectNL()
                return {"k": "matc", "name": name, "from": from_, "to": to, "line": line}
            if ((((t.t == "NAME") and (t.v == "mat")) and (toks[p + 1].t == "NAME")) and (toks[p + 2].t == "OP")) and (toks[p + 2].v == ":"):
                # mat Name: ( "key" ~> value   "other" ~> value ... )  - a matcher
                p += 1
                const name = next().v
                p += 1
                # the ":"
                expectOp("(")
                const pairs = []
                while not isOp(")"):
                    if peek().t == "EOF":
                        fail(line, "This matcher is missing its closing )!")
                    if isOp(","):
                        p += 1
                        continue
                    const key = expr()
                    if not isOp("~>"):
                        fail(peek().line, "A matcher line reads: \"what to find\" ~> what it becomes!")
                    p += 1
                    pairs.push({"k": key, "v": expr()})
                expectOp(")")
                expectNL()
                return {"k": "matcher", "name": name, "pairs": pairs, "line": line}
            if (((t.t == "NAME") and (t.v == "use")) and (toks[p + 1].t == "NAME")) and (((((toks[p + 2].t == "NL") or (toks[p + 2].t == "EOF")) or (toks[p + 2].t == "DEDENT")) or (toks[p + 2].t == "NAME")) or ((toks[p + 2].t == "OP") and (toks[p + 2].v == ","))):
                # use python / use sqlite / use lua   (python can name extra packages: use python numpy, pandas)
                p += 1
                const lib = next().v
                if ["python", "sqlite", "lua"].indexOf(lib) < 0:
                    fail(line, ("I do not know the library \"" + lib) + "\" (try: use python, use sqlite or use lua)!")
                const pkgs = []
                while (peek().t == "NAME") or isOp(","):
                    if isOp(","):
                        p += 1
                        continue
                    pkgs.push(next().v)
                expectNL()
                return {"k": "use", "lib": lib, "pkgs": pkgs, "line": line}
            if t.t == "KW":
                if t.v == "var":
                    p += 1
                    let temp = False
                    if isKw("temp"):
                        p += 1
                        temp = True
                    const n = next()
                    if n.t != "NAME":
                        fail(n.line, "A variable needs a name after var!")
                    expectOp("=")
                    const e = expr()
                    expectNL()
                    return {"k": "var", "name": n.v, "temp": temp, "e": e, "line": line}
                if t.v == "fn":
                    p += 1
                    const n = next()
                    if n.t != "NAME":
                        fail(n.line, "A function needs a name after fn!")
                    expectOp("(")
                    const params = []
                    while not isOp(")"):
                        const pn = next()
                        if pn.t != "NAME":
                            fail(pn.line, "A parameter needs a name!")
                        let def_ = None
                        if isOp("="):
                            p += 1
                            def_ = expr()
                        params.push({"name": pn.v, "def": def_})
                        if isOp(","):
                            p += 1
                        else:
                            break
                    expectOp(")")
                    return {"k": "fn", "name": n.v, "params": params, "body": block(), "line": line}
                if t.v == "if":
                    p += 1
                    const arms = []
                    let els = None
                    arms.push({"c": expr(), "body": block()})
                    while isKw("elif"):
                        p += 1
                        arms.push({"c": expr(), "body": block()})
                    if isKw("else"):
                        p += 1
                        els = block()
                    return {"k": "if", "arms": arms, "els": els, "line": line}
                if t.v == "while":
                    p += 1
                    const c = expr()
                    return {"k": "while", "c": c, "body": block(), "line": line}
                if t.v == "for":
                    p += 1
                    const n = next()
                    if n.t != "NAME":
                        fail(n.line, "A loop needs a name for each item!")
                    if not isKw("in"):
                        fail(peek().line, "A for loop reads: for item in something:")
                    p += 1
                    const it = expr()
                    return {"k": "for", "name": n.v, "it": it, "body": block(), "line": line}
                if t.v == "return":
                    p += 1
                    let e = None
                    if ((peek().t != "NL") and (peek().t != "EOF")) and (peek().t != "DEDENT"):
                        e = expr()
                    expectNL()
                    return {"k": "return", "e": e, "line": line}
                if ((t.v == "break") or (t.v == "continue")) or (t.v == "pass"):
                    p += 1
                    expectNL()
                    return {"k": t.v, "line": line}
            # assignment or expression statement
            const e = expr()
            nx = peek()
            if (nx.t == "OP") and (((((nx.v == "=") or (nx.v == "+=")) or (nx.v == "-=")) or (nx.v == "*=")) or (nx.v == "/=")):
                p += 1
                if ((e.k != "name") and (e.k != "index")) and (e.k != "member"):
                    fail(nx.line, "You can only put a value into a variable, a list slot or a map key!")
                const v = expr()
                expectNL()
                return {"k": "assign", "target": e, "op": nx.v, "e": v, "line": line}
            expectNL()
            return {"k": "expr", "e": e, "line": line}
        def expr():
            return orExpr()
        def orExpr():
            l = andExpr()
            while isKw("or"):
                const line = next().line
                l = {"k": "bin", "op": "or", "l": l, "r": andExpr(), "line": line}
            return l
        def andExpr():
            l = notExpr()
            while isKw("and"):
                const line = next().line
                l = {"k": "bin", "op": "and", "l": l, "r": notExpr(), "line": line}
            return l
        def notExpr():
            if isKw("not"):
                const line = next().line
                return {"k": "not", "e": notExpr(), "line": line}
            return cmp()
        def cmp():
            l = add()
            cfor ; ; :
                const t = peek()
                if (t.t == "OP") and ((((((t.v == "==") or (t.v == "!=")) or (t.v == "<")) or (t.v == ">")) or (t.v == "<=")) or (t.v == ">=")):
                    p += 1
                    l = {"k": "bin", "op": t.v, "l": l, "r": add(), "line": t.line}
                elif (t.t == "KW") and (t.v == "in"):
                    p += 1
                    l = {"k": "bin", "op": "in", "l": l, "r": add(), "line": t.line}
                else:
                    break
            return l
        def add():
            l = mul()
            cfor ; ; :
                const t = peek()
                if (t.t == "OP") and (((t.v == "+") or (t.v == "-")) or (t.v == "&")):
                    p += 1
                    l = {"k": "bin", "op": t.v, "l": l, "r": mul(), "line": t.line}
                else:
                    break
            return l
        def mul():
            l = unary()
            cfor ; ; :
                const t = peek()
                if (t.t == "OP") and (((t.v == "*") or (t.v == "/")) or (t.v == "%")):
                    p += 1
                    l = {"k": "bin", "op": t.v, "l": l, "r": unary(), "line": t.line}
                else:
                    break
            return l
        def unary():
            if isOp("-"):
                const line = next().line
                return {"k": "neg", "e": unary(), "line": line}
            return pow()
        def pow():
            l = postfix()
            if isOp("**"):
                const line = next().line
                return {"k": "bin", "op": "**", "l": l, "r": unary(), "line": line}
            return l
        def postfix():
            e = primary()
            cfor ; ; :
                if isOp("("):
                    const line = next().line
                    const args = []
                    while not isOp(")"):
                        let name = None
                        if ((peek().t == "NAME") and (toks[p + 1].t == "OP")) and (toks[p + 1].v == "="):
                            name = next().v
                            p += 1
                        args.push({"name": name, "e": expr()})
                        if isOp(","):
                            p += 1
                        else:
                            break
                    expectOp(")")
                    e = {"k": "call", "f": e, "args": args, "line": line}
                elif isOp("["):
                    const line = next().line
                    const i = expr()
                    expectOp("]")
                    e = {"k": "index", "e": e, "i": i, "line": line}
                elif isOp("."):
                    const line = next().line
                    const n = next()
                    if (n.t != "NAME") and (n.t != "KW"):
                        fail(n.line, "A dot needs a name after it!")
                    e = {"k": "member", "e": e, "name": n.v, "line": line}
                else:
                    break
            return e
        def primary():
            t = next()
            if t.t == "NUM":
                return {"k": "lit", "v": t.v, "line": t.line}
            if t.t == "STR":
                return {"k": "lit", "v": t.v, "line": t.line}
            if t.t == "NAME":
                return {"k": "name", "name": t.v, "line": t.line}
            if t.t == "KW":
                if t.v == "true":
                    return {"k": "lit", "v": True, "line": t.line}
                if t.v == "false":
                    return {"k": "lit", "v": False, "line": t.line}
                if t.v == "null":
                    return {"k": "lit", "v": None, "line": t.line}
                if t.v == "temp":
                    return {"k": "name", "name": "temp", "line": t.line}
            if (t.t == "OP") and (t.v == "("):
                const e = expr()
                expectOp(")")
                return e
            if (t.t == "OP") and (t.v == "<|"):
                const items = []
                while not isOp("|>"):
                    items.push(expr())
                    if isOp(","):
                        p += 1
                    else:
                        break
                expectOp("|>")
                return {"k": "vec", "items": items, "line": t.line}
            if (t.t == "OP") and (t.v == "["):
                # [1 2; 3 4] is a matrix (a ; between rows, spaces between numbers); [1, 2] is a list
                let depth = 0
                let semi = False
                let comma = False
                cfor let q = p; q < toks.length; q += 1:
                    const tk = toks[q]
                    if tk.t == "OP":
                        if (((tk.v == "(") or (tk.v == "[")) or (tk.v == "{")) or (tk.v == "<|"):
                            depth += 1
                        elif ((tk.v == ")") or (tk.v == "}")) or (tk.v == "|>"):
                            depth -= 1
                        elif tk.v == "]":
                            if depth == 0:
                                break
                            depth -= 1
                        elif (depth == 0) and (tk.v == ";"):
                            semi = True
                        elif (depth == 0) and (tk.v == ","):
                            comma = True
                    if tk.t == "EOF":
                        break
                def _cbvkio_8():
                    x = peek()
                    return ((((x.t == "NUM") or (x.t == "NAME")) or (x.t == "STR")) or ((x.t == "KW") and (((x.v == "true") or (x.v == "false")) or (x.v == "null")))) or ((x.t == "OP") and ((((x.v == "(") or (x.v == "[")) or (x.v == "-")) or (x.v == "<|")))
                const startsElement = _cbvkio_8
                let matrix = semi
                if ((not semi) and (not comma)) and (not isOp("]")):
                    const save = p
                    try:
                        unary()
                        if (not isOp("]")) and startsElement():
                            matrix = True
                    except Exception as er:
                        matrix = False
                    p = save
                if matrix:
                    const rows = [[]]
                    while not isOp("]"):
                        if isOp(";"):
                            p += 1
                            rows.push([])
                            continue
                        if isOp(","):
                            p += 1
                            continue
                        if peek().t == "EOF":
                            fail(t.line, "This matrix is missing its closing ]!")
                        rows[rows.length - 1].push(expr() if comma else unary())
                    expectOp("]")
                    if not rows[rows.length - 1].length:
                        rows.pop()
                    return {"k": "mat", "rows": rows, "line": t.line}
                const items = []
                while not isOp("]"):
                    items.push(expr())
                    if isOp(","):
                        p += 1
                    else:
                        break
                expectOp("]")
                return {"k": "list", "items": items, "line": t.line}
            if (t.t == "OP") and (t.v == "{"):
                const items = []
                while not isOp("}"):
                    const kt = next()
                    if (kt.t != "NAME") and (kt.t != "STR"):
                        fail(kt.line, "A map key must be a name or text!")
                    expectOp(":")
                    items.push([kt.v, expr()])
                    if isOp(","):
                        p += 1
                    else:
                        break
                expectOp("}")
                return {"k": "map", "items": items, "line": t.line}
            fail(t.line, "I did not expect this here!")
        body = []
        body.lams = ctx.lams
        while peek().t != "EOF":
            if (peek().t == "NL") or (peek().t == "DEDENT"):
                p += 1
                continue
            body.push(statement())
        return body
    # ================= Interpreter =================
    def _cbvkio_9():
        return "inherit"
    INHERIT = {"__inherit": True, "toString": _cbvkio_9}
    def Signal(kind, v):
        this.kind = kind
        this.v = v
    def BitFn(def_, closure):
        this.def = def_
        this.closure = closure
    # vectors <| 1, 2, 3 |> and matrices [1 2; 3 4] (numbers only)
    def BitMatcher(name, pairs, scope):
        this.name = name
        this.pairs = pairs
        this.scope = scope
    def BitVec(a):
        this.a = a
    def BitMat(r):
        this.r = r
    def anyValues(list, line, what):
        def _cbvkio_10(x):
            if (x instanceof BitFn) or ((typeof(x)) == "function"):
                fail(line, what + " cannot hold a function!")
        list.forEach(_cbvkio_10)
        return list
    def arith(op, x, y, line):
        if ((typeof(x)) == "number") and ((typeof(y)) == "number"):
            return (x + y) if (op == "+") else ((x - y) if (op == "-") else ((x * y) if (op == "*") else (x / y)))
        if (op == "+") and (((typeof(x)) == "string") or ((typeof(y)) == "string")):
            return (x if ((typeof(x)) == "string") else show(x)) + (y if ((typeof(y)) == "string") else show(y))
        if ((op == "*") and ((typeof(x)) == "string")) and ((typeof(y)) == "number"):
            return x.repeat(Math.max(0, Math.min(1000, Math.floor(y))))
        if ((op == "*") and ((typeof(y)) == "string")) and ((typeof(x)) == "number"):
            return y.repeat(Math.max(0, Math.min(1000, Math.floor(x))))
        fail(line, ((("A vector slot with " + ("text" if (((typeof(x)) == "string") or ((typeof(y)) == "string")) else "that kind of value")) + " cannot be used with ") + op) + " like that (only + joins text, * repeats it)!")
    def numVec(v, line, who):
        def _cbvkio_11(x):
            if (typeof(x)) != "number":
                fail(line, who + " needs a vector of numbers!")
        v.a.forEach(_cbvkio_11)
        return v
    def numOnly(list, line, what):
        def _cbvkio_12(x):
            if (typeof(x)) != "number":
                fail(line, what + " can only hold numbers!")
        list.forEach(_cbvkio_12)
        return list
    def revive(v):
        if Array.isArray(v):
            return v.map(revive)
        if (((v and ((typeof(v)) == "object")) and (not (v instanceof BitFn))) and (not (v instanceof BitVec))) and (not (v instanceof BitMat)):
            if Array.isArray(v.$vec):
                return new BitVec(v.$vec.slice())
            if Array.isArray(v.$mat):
                def _cbvkio_13(r):
                    return r.slice()
                return new BitMat(v.$mat.map(_cbvkio_13))
            const o = {}
            def _cbvkio_14(k):
                o[k] = revive(v[k])
            Object.keys(v).forEach(_cbvkio_14)
            return o
        return v
    def dimStr(m):
        return (m.r.length + "×") + (m.r[0].length if m.r[0] else 0)
    def matMul(A, B, line):
        n = A.r.length
        k = A.r[0].length
        m = B.r[0].length
        if B.r.length != k:
            fail(line, ((("These matrices do not fit: " + dimStr(A)) + " times ") + dimStr(B)) + " (the columns of the first must match the rows of the second)!")
        out = []
        cfor let i = 0; i < n; i += 1:
            const row = []
            cfor let j = 0; j < m; j += 1:
                let t = 0
                cfor let x = 0; x < k; x += 1:
                    t += A.r[i][x] * B.r[x][j]
                row.push(t)
            out.push(row)
        return new BitMat(out)
    def transpose(M):
        out = []
        cfor let j = 0; j < M.r[0].length; j += 1:
            const row = []
            cfor let i = 0; i < M.r.length; i += 1:
                row.push(M.r[i][j])
            out.push(row)
        return new BitMat(out)
    def identity(n):
        out = []
        cfor let i = 0; i < n; i += 1:
            const row = []
            cfor let j = 0; j < n; j += 1:
                row.push(1 if (i == j) else 0)
            out.push(row)
        return new BitMat(out)
    def det(M, line):
        if M.r.length != M.r[0].length:
            fail(line, "Only square matrices have a determinant!")
        def _cbvkio_15(r):
            return r.slice()
        n = M.r.length
        a = M.r.map(_cbvkio_15)
        d = 1
        cfor let c = 0; c < n; c += 1:
            let piv = c
            cfor let i = c + 1; i < n; i += 1:
                if Math.abs(a[i][c]) > Math.abs(a[piv][c]):
                    piv = i
            if Math.abs(a[piv][c]) < 1e-12:
                return 0
            if piv != c:
                const t = a[piv]
                a[piv] = a[c]
                a[c] = t
                d = -d
            d *= a[c][c]
            cfor let i = c + 1; i < n; i += 1:
                const f = a[i][c] / a[c][c]
                cfor let j = c; j < n; j += 1:
                    a[i][j] -= f * a[c][j]
        return d
    def inverse(M, line):
        if M.r.length != M.r[0].length:
            fail(line, "Only square matrices can be inverted!")
        def _cbvkio_16(r, i):
            return r.concat(identity(n).r[i])
        n = M.r.length
        a = M.r.map(_cbvkio_16)
        cfor let c = 0; c < n; c += 1:
            let piv = c
            cfor let i = c + 1; i < n; i += 1:
                if Math.abs(a[i][c]) > Math.abs(a[piv][c]):
                    piv = i
            if Math.abs(a[piv][c]) < 1e-12:
                fail(line, "This matrix has no inverse (its determinant is 0)!")
            const t = a[piv]
            a[piv] = a[c]
            a[c] = t
            const d = a[c][c]
            cfor let j = 0; j < (2 * n); j += 1:
                a[c][j] /= d
            cfor let i = 0; i < n; i += 1:
                if i != c:
                    const f = a[i][c]
                    cfor let j = 0; j < (2 * n); j += 1:
                        a[i][j] -= f * a[c][j]
        def _cbvkio_17(r):
            return r.slice(n)
        return new BitMat(a.map(_cbvkio_17))
    def vecMathOp(op, l, r, line):
        def _cbvkio_18(x):
            return x instanceof BitVec
        def _cbvkio_19(x):
            return x instanceof BitMat
        def _cbvkio_20(x):
            return ((typeof(x)) == "number") or ((typeof(x)) == "string")
        isV = _cbvkio_18
        isM = _cbvkio_19
        isN = _cbvkio_20
        def _cbvkio_21(a, b, f):
            def _cbvkio_22(x, i):
                return f(x, b[i])
            return a.map(_cbvkio_22)
        each = _cbvkio_21
        if op == "==":
            return same(l, r)
        if op == "!=":
            return not same(l, r)
        if op == "in":
            fail(line, "Use contains(list, x) to look inside a list; vectors and matrices have no \"in\"!")
        if (((op == "<") or (op == ">")) or (op == "<=")) or (op == ">="):
            fail(line, ("Vectors and matrices cannot be compared with " + op) + "!")
        if isV(l) and isV(r):
            if l.a.length != r.a.length:
                fail(line, ((("These vectors have different lengths (" + l.a.length) + " and ") + r.a.length) + ")!")
            if (((op == "+") or (op == "-")) or (op == "*")) or (op == "/"):
                def _cbvkio_23(x, y):
                    return arith(op, x, y, line)
                return new BitVec(each(l.a, r.a, _cbvkio_23))
            # slot by slot (use dot() for the dot product)
        if isM(l) and isM(r):
            if op == "*":
                return matMul(l, r, line)
            if (l.r.length != r.r.length) or (l.r[0].length != r.r[0].length):
                fail(line, ((("These matrices have different sizes (" + dimStr(l)) + " and ") + dimStr(r)) + ")!")
            if op == "+":
                def _cbvkio_24(row, i):
                    def _cbvkio_25(x, y):
                        return x + y
                    return each(row, r.r[i], _cbvkio_25)
                return new BitMat(l.r.map(_cbvkio_24))
            if op == "-":
                def _cbvkio_26(row, i):
                    def _cbvkio_27(x, y):
                        return x - y
                    return each(row, r.r[i], _cbvkio_27)
                return new BitMat(l.r.map(_cbvkio_26))
        if (isM(l) and isV(r)) and (op == "*"):
            numVec(r, line, "A matrix times a vector")
            def _cbvkio_28(x):
                return [x]
            const out = matMul(l, new BitMat(r.a.map(_cbvkio_28)), line)
            def _cbvkio_29(row):
                return row[0]
            return new BitVec(out.r.map(_cbvkio_29))
        if (isV(l) and isM(r)) and (op == "*"):
            numVec(l, line, "A vector times a matrix")
            const out = matMul(new BitMat([l.a]), r, line)
            return new BitVec(out.r[0])
        if isN(r) and (isV(l) or isM(l)):
            def _cbvkio_30(x):
                return arith("+", x, r, line)
            def _cbvkio_31(x):
                return arith("-", x, r, line)
            def _cbvkio_32(x):
                return arith("*", x, r, line)
            def _cbvkio_33(x):
                return arith("/", x, r, line)
            const f = {"+": _cbvkio_30, "-": _cbvkio_31, "*": _cbvkio_32, "/": _cbvkio_33}[op]
            if f:
                def _cbvkio_34(row):
                    return row.map(f)
                return new BitVec(l.a.map(f)) if isV(l) else new BitMat(l.r.map(_cbvkio_34))
            if (op == "**") and isM(l):
                if l.r.length != l.r[0].length:
                    fail(line, "Only square matrices can be raised to a power!")
                if ((r != Math.floor(r)) or (r < 0)) or (r > 64):
                    fail(line, "A matrix power must be a whole number from 0 to 64!")
                let out = identity(l.r.length)
                cfor let i = 0; i < r; i += 1:
                    out = matMul(out, l, line)
                return out
        if isN(l) and (isV(r) or isM(r)):
            def _cbvkio_35(x):
                return arith("+", l, x, line)
            def _cbvkio_36(x):
                return arith("-", l, x, line)
            def _cbvkio_37(x):
                return arith("*", l, x, line)
            const f = {"+": _cbvkio_35, "-": _cbvkio_36, "*": _cbvkio_37}[op]
            if f:
                def _cbvkio_38(row):
                    return row.map(f)
                return new BitVec(r.a.map(f)) if isV(r) else new BitMat(r.r.map(_cbvkio_38))
        fail(line, ((((("I cannot do " + op) + " with these (") + ("a vector" if isV(l) else ("a matrix" if isM(l) else ("a " + (typeof(l)))))) + " and ") + ("a vector" if isV(r) else ("a matrix" if isM(r) else ("a " + (typeof(r)))))) + ")!")
    def Scope(parent):
        this.vars = Object.create(None)
        this.parent = parent or None
    def _cbvkio_39(n):
        cfor let s = this; s; s = s.parent:
            if n in s.vars:
                return s
        return None
    Scope.prototype.find = _cbvkio_39
    def truthy(v):
        return not ((((((v == False) or (v is null)) or (v == undefined)) or (v == 0)) or (v == "")) or (Array.isArray(v) and (not v.length)))
    def show(v):
        if (v is null) or (v == undefined):
            return "null"
        if v == True:
            return "true"
        if v == False:
            return "false"
        if (typeof(v)) == "number":
            return String(v) if Number.isInteger(v) else String(Math.round(v * 1e6) / 1e6)
        if Array.isArray(v):
            def _cbvkio_40(x):
                return JSON.stringify(x) if ((typeof(x)) == "string") else show(x)
            return ("[" + v.map(_cbvkio_40).join(", ")) + "]"
        if v instanceof BitFn:
            return ("<fn " + v.def.name) + ">"
        if v instanceof BitMatcher:
            return ("<matcher " + v.name) + ">"
        if v instanceof BitVec:
            def _cbvkio_41(x):
                return JSON.stringify(x) if ((typeof(x)) == "string") else show(x)
            return ("<| " + v.a.map(_cbvkio_41).join(", ")) + " |>"
        if v instanceof BitMat:
            def _cbvkio_42(r):
                return r.map(show).join(" ")
            return ("[" + v.r.map(_cbvkio_42).join("; ")) + "]"
        if v == INHERIT:
            return "inherit"
        if (typeof(v)) == "object":
            def _cbvkio_43(k):
                return (k + ": ") + (JSON.stringify(v[k]) if ((typeof(v[k])) == "string") else show(v[k]))
            return ("{" + Object.keys(v).map(_cbvkio_43).join(", ")) + "}"
        return String(v)
    def Runtime(code, host):
        this.host = host or {}
        this.ast = parse(code)
        this.lams = this.ast.lams or []
        this.libs = []
        def _cbvkio_44(st):
            if st.k == "use":
                def _cbvkio_45(x):
                    return x.lib == st.lib
                let l = this.libs.find(_cbvkio_45)
                if not l:
                    l = {"lib": st.lib, "pkgs": [], "line": st.line}
                    this.libs.push(l)
                def _cbvkio_46(n):
                    if l.pkgs.indexOf(n) < 0:
                        l.pkgs.push(n)
                st.pkgs.forEach(_cbvkio_46)
        this.ast.forEach(_cbvkio_44, this)
        this.globals = new Scope(None)
        this.steps = 0
        this.budget = 400000
        this.fns = Object.create(None)
        this.stopped = False
        this.persist = this.host.vars or {}
        this.skills = []
        this.btns = []
        this.inputs = []
        this.waits = regex("\\bwait\\s*\\(", "").test(code or "")
        this.timers = []
        installBuiltins(this)
    def _cbvkio_47(line):
        js(r"""if (++this.steps > this.budget) fail(line, 'This program took too long without a break (an endless loop?)! I stopped it.');""")
    Runtime.prototype.tick = _cbvkio_47
    def _cbvkio_48(scope, name, line):
        s = scope.find(name)
        if s:
            return s.vars[name]
        fail(line, ("I do not know a \"" + name) + "\" (check the spelling, or create it with var)!")
    Runtime.prototype.lookup = _cbvkio_48
    def _cbvkio_49(e, scope):
        this.tick(e.line)
        switch e.k:
            case "lit":
                return e.v
            case "name":
                return this.lookup(scope, e.name, e.line)
            case "list":
                def _cbvkio_50(x):
                    return this.evalE(x, scope)
                return e.items.map(_cbvkio_50, this)
            case "vec":
                def _cbvkio_51(x):
                    return this.evalE(x, scope)
                return new BitVec(anyValues(e.items.map(_cbvkio_51, this), e.line, "A vector"))
            case "mat":
                js(r"""{
                const rows = e.rows.map(function (r) { return numOnly(r.map(function (x) { return this.evalE(x, scope); }, this), e.line, 'A matrix'); }, this);
                if (!rows.length || !rows[0].length) fail(e.line, 'A matrix needs at least one number!');
                rows.forEach(function (r) { if (r.length !== rows[0].length) fail(e.line, 'Every row of a matrix needs the same number of values (this one has ' + r.length + ' and the first has ' + rows[0].length + ')!'); });
                return new BitMat(rows);
            }""")
            case "map":
                js(r"""{ const o = {}; e.items.forEach(function (kv) { o[kv[0]] = this.evalE(kv[1], scope); }, this); return o; }""")
            case "neg":
                js(r"""{ const v = this.evalE(e.e, scope); if (v instanceof BitVec) return new BitVec(numVec(v, e.line, 'Negating a vector').a.map(function (x) { return -x; })); if (v instanceof BitMat) return new BitMat(v.r.map(function (r) { return r.map(function (x) { return -x; }); })); if (typeof v !== 'number') fail(e.line, 'Only numbers can be negated!'); return -v; }""")
            case "not":
                return not truthy(this.evalE(e.e, scope))
            case "bin":
                return this.binary(e, scope)
            case "index":
                js(r"""{
                const o = this.evalE(e.e, scope), i = this.evalE(e.i, scope);
                if (o instanceof BitVec || o instanceof BitMat) {
                    if (typeof i !== 'number') fail(e.line, 'A position must be a number!');
                    const n = o instanceof BitVec ? o.a.length : o.r.length, k = i < 0 ? n + i : i;
                    if (k < 0 || k >= n) return null;
                    return o instanceof BitVec ? o.a[k] : new BitVec(o.r[k]); // a matrix row is a live vector: m[1][0] = 5 works
                }
                if (Array.isArray(o) || typeof o === 'string') {
                    if (typeof i !== 'number') fail(e.line, 'A position must be a number!');
                    const k = i < 0 ? o.length + i : i;
                    return k >= 0 && k < o.length ? o[k] : null;
                }
                if (o && typeof o === 'object') return Object.prototype.hasOwnProperty.call(o, i) ? o[i] : null;
                fail(e.line, 'You can only use [ ] on lists, text and maps!');
            }""")
            case "member":
                js(r"""{
                const o = this.evalE(e.e, scope);
                if (o instanceof BitVec) {
                    const ix = { x: 0, y: 1, z: 2, w: 3 }[e.name];
                    if (ix !== undefined) return ix < o.a.length ? o.a[ix] : null;
                    if (e.name === 'length' || e.name === 'len') return o.a.length;
                    fail(e.line, 'A vector has .x .y .z .w and .length!');
                }
                if (o instanceof BitMat) {
                    if (e.name === 'rows') return o.r.length;
                    if (e.name === 'cols') return o.r[0].length;
                    if (e.name === 'T') return transpose(o);
                    fail(e.line, 'A matrix has .rows .cols and .T (transpose)!');
                }
                if (o && typeof o === 'object' && !Array.isArray(o)) return Object.prototype.hasOwnProperty.call(o, e.name) ? o[e.name] : null;
                if (Array.isArray(o) || typeof o === 'string') { if (e.name === 'length' || e.name === 'len') return o.length; }
                fail(e.line, 'Only maps have .names!');
            }""")
            case "call":
                return this.callE(e, scope)
        fail(e.line, "Unknown expression!")
    Runtime.prototype.evalE = _cbvkio_49
    def _cbvkio_52(e, scope):
        op = e.op
        if op == "and":
            const l = this.evalE(e.l, scope)
            return this.evalE(e.r, scope) if truthy(l) else l
        if op == "or":
            const l = this.evalE(e.l, scope)
            return l if truthy(l) else this.evalE(e.r, scope)
        # inside an expression (like a & renderRT(" ") & b), renderRT just hands back its rich text instead of showing it
        this.depth = (this.depth or 0) + 1
        let l
        let r
        try:
            l = this.evalE(e.l, scope)
            r = this.evalE(e.r, scope)
        finally:
            this.depth -= 1
        if (op != "&") and ((((l instanceof BitVec) or (l instanceof BitMat)) or (r instanceof BitVec)) or (r instanceof BitMat)):
            return vecMathOp(op, l, r, e.line)
        switch op:
            case "&":
                return show0(l) + show0(r)
            case "+":
                # joins pieces into one line (buttons in a row!)
                if ((typeof(l)) == "number") and ((typeof(r)) == "number"):
                    return l + r
                if Array.isArray(l) and Array.isArray(r):
                    return l.concat(r)
                if ((typeof(l)) == "string") or ((typeof(r)) == "string"):
                    return show0(l) + show0(r)
                fail(e.line, "I cannot add these two things together!")
            case "-", "*", "/", "%", "**":
                js(r"""{
                if (op === '*' && typeof l === 'string' && typeof r === 'number') return l.repeat(Math.max(0, Math.min(1000, Math.floor(r))));
                if (typeof l !== 'number' || typeof r !== 'number') fail(e.line, 'The ' + op + ' sign needs two numbers!');
                if (op === '-') return l - r;
                if (op === '*') return l * r;
                if (op === '/') { if (r === 0) fail(e.line, 'You cannot divide by zero!'); return l / r; }
                if (op === '%') { if (r === 0) fail(e.line, 'You cannot divide by zero!'); return ((l % r) + r) % r; }
                return Math.pow(l, r);
            }""")
            case "==":
                return same(l, r)
            case "!=":
                return not same(l, r)
            case "<":
                return cmpv(l, r, e) < 0
            case ">":
                return cmpv(l, r, e) > 0
            case "<=":
                return cmpv(l, r, e) <= 0
            case ">=":
                return cmpv(l, r, e) >= 0
            case "in":
                if Array.isArray(r):
                    def _cbvkio_53(x):
                        return same(x, l)
                    return r.some(_cbvkio_53)
                if (typeof(r)) == "string":
                    return r.indexOf(String(l)) != (-1)
                if r and ((typeof(r)) == "object"):
                    return Object.prototype.hasOwnProperty.call(r, l)
                fail(e.line, "You can only use in with lists, text and maps!")
    Runtime.prototype.binary = _cbvkio_52
    def show0(v):
        return v if ((typeof(v)) == "string") else show(v)
    def same(a, b):
        if (a instanceof BitVec) and (b instanceof BitVec):
            return same(a.a, b.a)
        if (a instanceof BitMat) and (b instanceof BitMat):
            return same(a.r, b.r)
        if Array.isArray(a) and Array.isArray(b):
            def _cbvkio_54(x, i):
                return same(x, b[i])
            return (a.length == b.length) and a.every(_cbvkio_54)
        return a == b
    def cmpv(a, b, e):
        if (((typeof(a)) == "number") and ((typeof(b)) == "number")) or (((typeof(a)) == "string") and ((typeof(b)) == "string")):
            return (-1) if (a < b) else (1 if (a > b) else 0)
        fail(e.line, "I can only compare two numbers or two pieces of text!")
    def _cbvkio_55(e, scope):
        if ((((e.f.k == "name") and (e.f.name == "remvar")) and (e.args.length == 1)) and (e.args[0].e.k == "name")) and (not this.fns.remvar):
            # remvar(x): x is the variable's NAME (not its value), and it has to be a "var temp"
            const nm = e.args[0].e.name
            const sc = scope.find(nm)
            if not sc:
                fail(e.line, ("remvar: I do not know a \"" + nm) + "\"!")
            if (not sc.temps) or (not sc.temps[nm]):
                fail(e.line, ("remvar only removes \"var temp\" variables (and \"" + nm) + "\" is not one)!")
            del sc.vars[nm]
            del sc.temps[nm]
            return None
        if ((((e.f.k == "name") and (e.f.name == "lam")) and (e.args.length == 1)) and (e.args[0].e.k == "lit")) and this.lams[e.args[0].e.v]:
            # lam(...): a function made of the statements inside (called later, like a button's function)
            return new BitFn({"name": "lam", "params": [], "body": this.lams[e.args[0].e.v], "line": e.line}, scope)
        f = this.evalE(e.f, scope)
        args = []
        kw = {}
        this.depth = (this.depth or 0) + 1
        # (a call inside another call's arguments is "nested")
        try:
            def _cbvkio_56(a):
                v = this.evalE(a.e, scope)
                if a.name:
                    kw[a.name] = v
                else:
                    args.push(v)
            e.args.forEach(_cbvkio_56, this)
        finally:
            this.depth -= 1
        if (e.f.k == "name") and ((e.f.name == "textbox") or (e.f.name == "counter")):
            # variable=score binds the box to a variable: it needs the variable itself (not its value)
            # the short form works too: textbox("Text here", sentence) and counter(score)
            def _cbvkio_57(x):
                return x.name == "variable"
            if not e.args.some(_cbvkio_57):
                const posIdx = 1 if (e.f.name == "textbox") else 0
                def _cbvkio_58(x):
                    return not x.name
                const posEx = e.args.filter(_cbvkio_58)[posIdx]
                if (((posEx and (posEx.e.k == "name")) and scope.find(posEx.e.name)) and (not (scope.find(posEx.e.name).vars[posEx.e.name] instanceof BitFn))) and ((typeof(scope.find(posEx.e.name).vars[posEx.e.name])) != "function"):
                    args.splice(posIdx, 1)
                    kw.variable = {"bindName": posEx.e.name, "bindScope": scope.find(posEx.e.name)}
            def _cbvkio_59(x):
                return x.name == "variable"
            const ve = e.args.find(_cbvkio_59)
            if ve:
                const nm = ve.e.name if (ve.e.k == "name") else (kw.variable if ((typeof(kw.variable)) == "string") else None)
                const sc = scope.find(nm) if nm else None
                if not sc:
                    fail(e.line, ((e.f.name + ": the variable \"") + ("?" if (nm is null) else nm)) + "\" does not exist yet (create it with var first)!")
                kw.variable = {"bindName": nm, "bindScope": sc}
        return this.callFn(f, args, kw, e.line, e.f.name)
    Runtime.prototype.callE = _cbvkio_55
    def _cbvkio_60(f, args, kw, line, label):
        if (typeof(f)) == "function":
            try:
                return f.call(this, args, kw, line)
            except Exception as err:
                if err instanceof BitError:
                    raise err
                raise new BitError(String((err and err.message) or err), line)
        if f instanceof BitFn:
            const sc = this.bindArgs(f, args, kw, line, label)
            const keepDepth = this.depth
            this.depth = 0
            # (inside a function body, renderRT shows things again)
            try:
                this.execBlock(f.def.body, sc)
            except Exception as s:
                if (s instanceof Signal) and (s.kind == "return"):
                    return s.v
                raise s
            finally:
                this.depth = keepDepth
            return None
        fail(line, "That is not something you can call!")
    Runtime.prototype.callFn = _cbvkio_60
    def _cbvkio_61(f, args, kw, line, label):
        js(r"""{
            const sc = new Scope(f.closure);
            const defs = f.def.params;
            defs.forEach(function (pr, i) {
                if (i < args.length) sc.vars[pr.name] = args[i];
                else if (pr.name in kw) sc.vars[pr.name] = kw[pr.name];
                else if (pr.def) sc.vars[pr.name] = this.evalE(pr.def, f.closure);
                else fail(line, (label || f.def.name) + ' needs a value for "' + pr.name + '"!');
            }, this);
            if (args.length > defs.length) fail(line, (label || f.def.name) + ' only takes ' + defs.length + ' value' + (defs.length === 1 ? '' : 's') + '!');
            return sc;
        }""")
    Runtime.prototype.bindArgs = _cbvkio_61
    def _cbvkio_62(body, scope):
        cfor let i = 0; i < body.length; i += 1:
            this.exec(body[i], scope)
    Runtime.prototype.execBlock = _cbvkio_62
    def _cbvkio_63(s, scope):
        this.tick(s.line)
        switch s.k:
            case "var":
                js(r"""{
                if (s.temp || !(s.name in this.persist)) scope.vars[s.name] = this.evalE(s.e, scope);
                else scope.vars[s.name] = revive(this.persist[s.name]);
                if (!s.temp && scope === this.globals) this.savedNames[s.name] = true;
                if (s.temp) { const hs = scope; (hs.temps = hs.temps || {})[s.name] = true; }
                return;
            }""")
            case "matcher":
                scope.vars[s.name] = new BitMatcher(s.name, s.pairs, scope)
                return
            case "matc":
                js(r"""{
                const sc = scope.find(s.name);
                const m = sc ? sc.vars[s.name] : null;
                if (!(m instanceof BitMatcher)) fail(s.line, '"' + s.name + '" is not a matcher (make one with: mat ' + s.name + ': ( "find" ~> "becomes" ))!');
                const oldK = this.evalE(s.from.k, scope), oldV = this.evalE(s.from.v, scope);
                const i = m.pairs.findIndex(function (pr) { return same(this.evalE(pr.k, m.scope), oldK) && same(this.evalE(pr.v, m.scope), oldV); }, this);
                if (i < 0) fail(s.line, s.name + ' has no pair ' + show(oldK) + ' ~> ' + show(oldV) + ' to change!');
                // the new pair is worked out now, so it keeps the values it has at this moment
                m.pairs[i] = { k: { k: 'lit', v: this.evalE(s.to.k, scope), line: s.line }, v: { k: 'lit', v: this.evalE(s.to.v, scope), line: s.line } };
                return;
            }""")
            case "use":
                return
            case "fn":
                # (the libraries are loaded before the program starts)
                scope.vars[s.name] = new BitFn(s, scope)
                this.fns[s.name] = scope.vars[s.name]
                return
            case "assign":
                return this.assign(s, scope)
            case "expr":
                this.shown(s, this.evalE(s.e, scope))
                return
            case "if":
                js(r"""{
                for (let i = 0; i < s.arms.length; i++) if (truthy(this.evalE(s.arms[i].c, scope))) { this.execBlock(s.arms[i].body, scope); return; }
                if (s.els) this.execBlock(s.els, scope);
                return;
            }""")
            case "while":
                js(r"""{
                while (truthy(this.evalE(s.c, scope))) {
                    try { this.execBlock(s.body, scope); } catch (g) { if (g instanceof Signal && g.kind === 'break') break; if (g instanceof Signal && g.kind === 'continue') continue; throw g; }
                }
                return;
            }""")
            case "for":
                js(r"""{
                const list = this.loopList(s, scope);
                for (let i = 0; i < list.length; i++) {
                    scope.vars[s.name] = list[i];
                    try { this.execBlock(s.body, scope); } catch (g) { if (g instanceof Signal && g.kind === 'break') break; if (g instanceof Signal && g.kind === 'continue') continue; throw g; }
                }
                return;
            }""")
            case "return":
                raise new Signal("return", this.evalE(s.e, scope) if s.e else None)
            case "break":
                raise new Signal("break")
            case "continue":
                raise new Signal("continue")
            case "pass":
                return
        fail(s.line, "Unknown statement!")
    Runtime.prototype.exec = _cbvkio_63
    # a quick command (annotate_bubble(...), beepbox(...), btn(...)) on its own line shows itself right away!
    def _cbvkio_64(s, v):
        if (((typeof(v)) == "string") and this.host.renderRT) and (((s.e.k == "call") and (v.indexOf("⁣") != (-1))) or ((s.e.k == "bin") and (s.e.op == "&"))):
            this.host.renderRT(v, None, this, s.line)
    Runtime.prototype.shown = _cbvkio_64
    def _cbvkio_65(s, scope):
        it = this.evalE(s.it, scope)
        def _cbvkio_66(r):
            return new BitVec(r.slice())
        list = it.a.slice() if (it instanceof BitVec) else (it.r.map(_cbvkio_66) if (it instanceof BitMat) else (it.slice() if Array.isArray(it) else (it.split("") if ((typeof(it)) == "string") else (Object.keys(it) if (it and ((typeof(it)) == "object")) else None))))
        if not list:
            fail(s.line, "You can only loop over a list, text or a map!")
        return list
    Runtime.prototype.loopList = _cbvkio_65
    # wait(seconds): a program that waits runs through these generators, which hand back the seconds at each wait()
    # (lines, ifs, loops and calls of your own functions on a line of their own can pause; everything else is exec)
    @generator
    def _cbvkio_67(body, scope):
        cfor let i = 0; i < body.length; i += 1:
            yield from this.execG(body[i], scope)
    Runtime.prototype.execBlockG = _cbvkio_67
    @generator
    def _cbvkio_68(s, scope):
        def _cbvkio_69(g):
            if (g instanceof Signal) and (g.kind == "break"):
                return "break"
            if (g instanceof Signal) and (g.kind == "continue"):
                return "continue"
            raise g
        loop = _cbvkio_69
        switch s.k:
            case "expr":
                js(r"""{
                const e = s.e;
                const f = e.k === 'call' && e.f.k === 'name' && scope.find(e.f.name) ? scope.find(e.f.name).vars[e.f.name] : null;
                if (f === this.waitFn) {
                    this.tick(s.line);
                    const a = this.argsOf(e, scope);
                    const sec = a.args.length ? a.args[0] : a.kw.seconds;
                    if (typeof sec !== 'number' || !(sec >= 0)) fail(s.line, 'wait needs a number of seconds (like wait(2) or wait(0.5))!');
                    yield Math.min(sec, 86400);
                    return;
                }
                if (f instanceof BitFn) {
                    this.tick(s.line);
                    const a = this.argsOf(e, scope);
                    this.shown(s, yield* this.callFnG(f, a.args, a.kw, e.line, e.f.name));
                    return;
                }
                break;
            }""")
            case "if":
                js(r"""{
                this.tick(s.line);
                for (let i = 0; i < s.arms.length; i++) if (truthy(this.evalE(s.arms[i].c, scope))) { yield* this.execBlockG(s.arms[i].body, scope); return; }
                if (s.els) yield* this.execBlockG(s.els, scope);
                return;
            }""")
            case "while":
                js(r"""{
                this.tick(s.line);
                while (truthy(this.evalE(s.c, scope))) {
                    try { yield* this.execBlockG(s.body, scope); } catch (g) { if (loop(g) === 'break') break; }
                }
                return;
            }""")
            case "for":
                js(r"""{
                this.tick(s.line);
                const list = this.loopList(s, scope);
                for (let i = 0; i < list.length; i++) {
                    scope.vars[s.name] = list[i];
                    try { yield* this.execBlockG(s.body, scope); } catch (g) { if (loop(g) === 'break') break; }
                }
                return;
            }""")
        this.exec(s, scope)
    Runtime.prototype.execG = _cbvkio_68
    def _cbvkio_70(e, scope):
        args = []
        kw = {}
        this.depth = (this.depth or 0) + 1
        try:
            def _cbvkio_71(a):
                v = this.evalE(a.e, scope)
                if a.name:
                    kw[a.name] = v
                else:
                    args.push(v)
            e.args.forEach(_cbvkio_71, this)
        finally:
            this.depth -= 1
        return {"args": args, "kw": kw}
    Runtime.prototype.argsOf = _cbvkio_70
    @generator
    def _cbvkio_72(f, args, kw, line, label):
        if not (f instanceof BitFn):
            return this.callFn(f, args, kw, line, label)
        sc = this.bindArgs(f, args, kw, line, label)
        keepDepth = this.depth
        this.depth = 0
        try:
            yield from this.execBlockG(f.def.body, sc)
        except Exception as g:
            if (g instanceof Signal) and (g.kind == "return"):
                return g.v
            raise g
        finally:
            this.depth = keepDepth
        return None
    Runtime.prototype.callFnG = _cbvkio_72
    # Runs a generator to its end: each wait() is a timer (wrap runs each stretch, catching errors like the player's run)
    def _cbvkio_73(gen, done, wrap):
        rt = this
        def _cbvkio_74():
            if rt.halted:
                return
            r = None
            rt.steps = 0
            # (every stretch between waits gets the whole step budget: a loop with a wait never runs out)
            def _cbvkio_75(fn):
                fn()
            def _cbvkio_76(fn):
                fn()
            def _cbvkio_77():
                r = gen.next()
            (wrap or (_cbvkio_76))(_cbvkio_77)
            if (not r) or rt.halted:
                return
            if r.done:
                if done:
                    done(r.value)
                return
            def _cbvkio_78():
                rt.timers.splice(rt.timers.indexOf(t), 1)
                step()
            t = setTimeout(_cbvkio_78, r.value * 1000)
            rt.timers.push(t)
        step = _cbvkio_74
        step()
    Runtime.prototype.drive = _cbvkio_73
    def _cbvkio_79():
        this.halted = True
        this.timers.forEach(clearTimeout)
        this.timers = []
    Runtime.prototype.halt = _cbvkio_79
    # Calls one of the program's functions: right away, or step by step when the program waits
    def _cbvkio_80(f, args, label, wrap):
        if not (f instanceof BitFn):
            return
        if not this.waits:
            const rt = this
            def _cbvkio_81(fn):
                fn()
            def _cbvkio_82(fn):
                fn()
            def _cbvkio_83():
                rt.steps = 0
                rt.callFn(f, args or [], {}, 0, label)
            (wrap or (_cbvkio_82))(_cbvkio_83)
            return
        this.drive(this.callFnG(f, args or [], {}, 0, label), None, wrap)
    Runtime.prototype.go = _cbvkio_80
    def _cbvkio_84(s, scope):
        t = s.target
        v = this.evalE(s.e, scope)
        def _cbvkio_85(cur):
            if s.op == "=":
                return v
            fake = {"k": "bin", "op": s.op[0], "l": {"k": "lit", "v": cur, "line": s.line}, "r": {"k": "lit", "v": v, "line": s.line}, "line": s.line}
            return this.binary(fake, scope)
        def _cbvkio_86(cur):
            if s.op == "=":
                return v
            fake = {"k": "bin", "op": s.op[0], "l": {"k": "lit", "v": cur, "line": s.line}, "r": {"k": "lit", "v": v, "line": s.line}, "line": s.line}
            return this.binary(fake, scope)
        combine = (_cbvkio_86).bind(this)
        if t.k == "name":
            const sc = scope.find(t.name)
            if not sc:
                fail(s.line, ("Create \"" + t.name) + "\" with var before changing it!")
            sc.vars[t.name] = combine(sc.vars[t.name])
            return
        o = this.evalE(t.e if (t.k == "index") else t.e, scope)
        key = this.evalE(t.i, scope) if (t.k == "index") else t.name
        if o instanceof BitVec:
            if (typeof(key)) != "number":
                fail(s.line, "A vector position must be a number!")
            const k = (o.a.length + key) if (key < 0) else key
            if (k < 0) or (k >= o.a.length):
                fail(s.line, "That vector position does not exist!")
            const nv = combine(o.a[k])
            if (nv instanceof BitFn) or ((typeof(nv)) == "function"):
                fail(s.line, "A vector cannot hold a function!")
            o.a[k] = nv
            return
        if o instanceof BitMat:
            if (typeof(key)) != "number":
                fail(s.line, "A matrix row must be a number!")
            const k = (o.r.length + key) if (key < 0) else key
            if (k < 0) or (k >= o.r.length):
                fail(s.line, "That matrix row does not exist!")
            const nv = combine(new BitVec(o.r[k]))
            const row = nv.a if (nv instanceof BitVec) else (nv if Array.isArray(nv) else None)
            if (not row) or (row.length != o.r[0].length):
                fail(s.line, ("A row needs " + o.r[0].length) + " numbers!")
            o.r[k] = numOnly(row.slice(), s.line, "A matrix")
            return
        if Array.isArray(o):
            if (typeof(key)) != "number":
                fail(s.line, "A list position must be a number!")
            const k = (o.length + key) if (key < 0) else key
            if (k < 0) or (k > o.length):
                fail(s.line, "That list position does not exist!")
            o[k] = combine(None if (o[k] == undefined) else o[k])
        elif o and ((typeof(o)) == "object"):
            o[key] = combine(o[key] if Object.prototype.hasOwnProperty.call(o, key) else None)
        else:
            fail(s.line, "You can only set slots in lists and maps!")
    Runtime.prototype.assign = _cbvkio_84
    # Runs the program's top level (defining functions + vars); returns the event functions!
    def _cbvkio_87():
        this.savedNames = {}
        this.execBlock(this.ast, this.globals)
    Runtime.prototype.start = _cbvkio_87
    def _cbvkio_88(name):
        return this.fns[name] instanceof BitFn
    Runtime.prototype.has = _cbvkio_88
    def _cbvkio_89(name, args):
        if not this.has(name):
            return None
        this.steps = 0
        return this.callFn(this.fns[name], args or [], {}, 0, name)
    Runtime.prototype.call = _cbvkio_89
    def _cbvkio_90():
        out = {}
        def _cbvkio_91(n):
            v = this.globals.vars[n]
            if v instanceof BitVec:
                out[n] = {"$vec": v.a}
                return
            if v instanceof BitMat:
                out[n] = {"$mat": v.r}
                return
            if (((((v is null) or ((typeof(v)) == "number")) or ((typeof(v)) == "string")) or ((typeof(v)) == "boolean")) or Array.isArray(v)) or ((v and ((typeof(v)) == "object")) and (not (v instanceof BitFn))):
                out[n] = v
        Object.keys(this.savedNames or {}).forEach(_cbvkio_91, this)
        return out
    Runtime.prototype.saveVars = _cbvkio_90
    # ================= Built-ins =================
    def installBuiltins(rt):
        g = rt.globals.vars
        host = rt.host
        def _cbvkio_92(v, line, what):
            if (typeof(v)) != "number":
                fail(line, what + " needs a number!")
            return v
        num = _cbvkio_92
        def _cbvkio_93(name, fn):
            g[name] = fn
        def_ = _cbvkio_93
        g.PI = Math.PI
        g.inherit = INHERIT
        # ---- math ----
        def _cbvkio_94(n):
            def _cbvkio_95(a, k, line):
                return Math[n](num(a[0], line, n))
            def_(n, _cbvkio_95)
        ["floor", "ceil", "round", "abs", "sqrt", "sin", "cos", "tan"].forEach(_cbvkio_94)
        def _cbvkio_96(a, k, line):
            return Math.atan2(num(a[0], line, "atan2"), num(a[1], line, "atan2"))
        def_("atan2", _cbvkio_96)
        def _cbvkio_97(a, k, line):
            return Math.pow(num(a[0], line, "pow"), num(a[1], line, "pow"))
        def_("pow", _cbvkio_97)
        def _cbvkio_98(a):
            l = a[0] if ((a.length == 1) and Array.isArray(a[0])) else a
            return Math.min.apply(None, l)
        def_("min", _cbvkio_98)
        def _cbvkio_99(a):
            l = a[0] if ((a.length == 1) and Array.isArray(a[0])) else a
            return Math.max.apply(None, l)
        def_("max", _cbvkio_99)
        def _cbvkio_100(a):
            return (a[0] + (Math.random() * (a[1] - a[0]))) if (a.length >= 2) else Math.random()
        def_("random", _cbvkio_100)
        def _cbvkio_101(a, k, line):
            lo = Math.ceil(num(a[0], line, "randint"))
            hi = Math.floor(num(a[1], line, "randint"))
            return lo + Math.floor(Math.random() * ((hi - lo) + 1))
        def_("randint", _cbvkio_101)
        def _cbvkio_102(a):
            return Math.max(a[1], Math.min(a[2], a[0]))
        def_("clamp", _cbvkio_102)
        # ---- text + lists ----
        def _cbvkio_103(a):
            return show0(a[0])
        def_("str", _cbvkio_103)
        def _cbvkio_104(a):
            n = Number(a[0])
            return n if isFinite(n) else None
        def_("num", _cbvkio_104)
        def _cbvkio_105(a, k, line):
            v = a[0]
            if v instanceof BitVec:
                return v.a.length
            if v instanceof BitMat:
                return v.r.length
            if Array.isArray(v) or ((typeof(v)) == "string"):
                return v.length
            if v and ((typeof(v)) == "object"):
                return Object.keys(v).length
            fail(line, "len needs a list, text or map!")
        def_("len", _cbvkio_105)
        def _cbvkio_106(a, k, line):
            lo = 0
            let hi
            st = 1
            if a.length == 1:
                hi = a[0]
            else:
                lo = a[0]
                hi = a[1]
                if a.length > 2:
                    st = a[2]
            num(lo, line, "range")
            num(hi, line, "range")
            if not st:
                fail(line, "range cannot step by zero!")
            out = []
            cfor let x = lo; (x < hi) if (st > 0) else (x > hi); x += st:
                out.push(x)
                if out.length > 100000:
                    fail(line, "That range is too big!")
            return out
        def_("range", _cbvkio_106)
        def _cbvkio_107(a, k, line):
            if not Array.isArray(a[0]):
                fail(line, "push needs a list first!")
            a[0].push(a[1])
            return a[0]
        def_("push", _cbvkio_107)
        def _cbvkio_108(a, k, line):
            if not Array.isArray(a[0]):
                fail(line, "pop needs a list!")
            v = a[0].pop()
            return None if (v == undefined) else v
        def_("pop", _cbvkio_108)
        def _cbvkio_109(a, k, line):
            if not Array.isArray(a[0]):
                fail(line, "remove needs a list first!")
            def _cbvkio_110(x):
                return same(x, a[1])
            i = a[0].findIndex(_cbvkio_110)
            if i != (-1):
                a[0].splice(i, 1)
            return a[0]
        def_("remove", _cbvkio_109)
        def _cbvkio_111(a):
            return (a[0] or []).map(show0).join(String(a[1]) if (a.length > 1) else "")
        def_("join", _cbvkio_111)
        def _cbvkio_112(a):
            return String(a[0]).split(String(a[1]) if (a.length > 1) else "")
        def_("split", _cbvkio_112)
        def _cbvkio_113(a):
            return String(a[0]).toUpperCase()
        def_("upper", _cbvkio_113)
        def _cbvkio_114(a):
            return String(a[0]).toLowerCase()
        def_("lower", _cbvkio_114)
        def _cbvkio_115(a):
            def _cbvkio_116(x):
                return same(x, a[1])
            return a[0].some(_cbvkio_116) if Array.isArray(a[0]) else (String(a[0]).indexOf(String(a[1])) != (-1))
        def_("contains", _cbvkio_115)
        def _cbvkio_117(a):
            return Object.keys(a[0]) if (a[0] and ((typeof(a[0])) == "object")) else []
        def_("keys", _cbvkio_117)
        def _cbvkio_118():
            return (performance.now() - (host.t0 or 0)) / 1000
        def_("time", _cbvkio_118)
        # ---- output ----
        def _cbvkio_119(a):
            if host.print:
                host.print(a.map(show0).join(" "))
            return None
        def_("print", _cbvkio_119)
        # onhover: while the mouse is over the thing, its contents are swapped for others (both sizes are kept, so nothing jumps around)
        # (transition=0 or false turns the fade between the two off; transition=0.5 makes it half a second)
        def _cbvkio_120(t, d):
            if (t == undefined) or (t is null):
                return d
            if (t == False) or (((typeof(t)) == "string") and regex("^(none|off|false|no|0)$", "i").test(t.trim())):
                return 0
            return Math.max(0, Math.min(10, t)) if (((typeof(t)) == "number") and isFinite(t)) else d
        trSecs = _cbvkio_120
        def _cbvkio_121(t):
            v = trSecs(t, None)
            return "" if (v is null) else ((" style=\"--bl-hvt: " + v) + "s;\"")
        hvStyle = _cbvkio_121
        def _cbvkio_122(shown, hovered, t):
            return ((((("<span class=\"bl-hv\"" + hvStyle(t)) + "><span class=\"bl-hv-a\">") + shown) + "</span><span class=\"bl-hv-b\">") + hovered) + "</span></span>"
        hvWrap = _cbvkio_122
        # hover(contents, onhover): any rich text or element changes on hover, like renderRT(hover("**Hi**", "**Bye**"))
        def _cbvkio_123(a, k, line):
            c = a[0] if a.length else k.content
            h = a[1] if (a.length > 1) else k.onhover
            if (c == undefined) or (h == undefined):
                fail(line, "hover needs the contents and then what to show on hover, like hover(\"Hello\", \"Goodbye\")!")
            if ((((typeof(c)) == "function") or (c instanceof BitFn)) or ((typeof(h)) == "function")) or (h instanceof BitFn):
                fail(line, "hover wraps text or an element: put the btn(...) or the text inside it!")
            return hvWrap(show0(c), show0(h), k.transition)
        def_("hover", _cbvkio_123)
        def _cbvkio_124(a, k, line):
            html = show0(a[0] if a.length else k.html)
            if k.onhover != undefined:
                html = hvWrap(html, show0(k.onhover), k.transition)
            explicit = (k.line != undefined) or (a[1] != undefined)
            # renderRT inside another call (like skill(content=renderRT("..."))) just hands back its rich text; on its own it shows it!
            if (rt.depth > 0) and (not explicit):
                return html
            # line="N" always takes over line N (whatever was written there before); with no line it adds the next free line
            if host.renderRT:
                host.renderRT(html, String(k.line if (k.line != undefined) else a[1]) if explicit else None, rt, line)
            return None
        def_("renderRT", _cbvkio_124)
        # renderPT: plain text (no Keydown, no HTML), on a line the same way renderRT picks lines
        def _cbvkio_125(a, k, line):
            strokes = String(a[0] if a.length else (k.strokes or "")).replace(regex("['\"\\n]", "g"), "")
            if strokes and host.renderRT:
                host.renderRT(("@@ink=\"strokes='" + strokes) + "'\"", None, rt, line)
            return None
        def_("ink", _cbvkio_125)
        def _cbvkio_126():
            if host.clearInk:
                host.clearInk()
            return None
        def_("inkc", _cbvkio_126)
        def _cbvkio_127(a, k, line):
            txt = show0(a[0] if a.length else k.text)
            # (inside renderPT the hover text is plain too: no Keydown)
            html = hvWrap(("<span class=\"bl-pt\">" + esc(txt)) + "</span>", ("<span class=\"bl-pt\">" + esc(show0(k.onhover))) + "</span>", k.transition) if (k.onhover != undefined) else (("<span class=\"bl-pt\">" + esc(txt)) + "</span>")
            explicit = (k.line != undefined) or (a[1] != undefined)
            if (rt.depth > 0) and (not explicit):
                return html
            if host.renderRT:
                host.renderRT(html, String(k.line if (k.line != undefined) else a[1]) if explicit else None, rt, line)
            return None
        def_("renderPT", _cbvkio_127)
        # ---- skills: skill(skill="beepbox", get=link, content=inherit) -> text you can show with renderRT ----
        AN_TYPES = {"highlight": "hl", "hl": "hl", "underline": "ul", "ul": "ul", "strikethrough": "st", "strike": "st", "st": "st", "box": "bx", "bx": "bx", "halo": "ha", "ha": "ha", "brackets": "cb", "corners": "cb", "cb": "cb", "spotlight": "gf", "gf": "gf", "accent": "ga", "ga": "ga", "bubble": "gb", "gb": "gb", "dusk": "dk", "dk": "dk", "prism": "pr", "pr": "pr", "complement": "cm", "cm": "cm", "ticket": "tk", "tk": "tk", "neon": "nn", "nn": "nn", "stamp": "sm", "sm": "sm", "tape": "tp", "tp": "tp", "checker": "ck", "ck": "ck", "halftone": "ht", "ht": "ht", "aurora": "au", "au": "au", "mild": "ml", "ml": "ml", "wrap": "gw", "gelwrap": "gw", "gw": "gw", "belt": "bt", "bt": "bt", "bucket": "bk", "bk": "bk", "torpedo": "tr", "tr": "tr", "bottle": "bo", "bo": "bo", "packet": "pk", "pk": "pk", "select": "sl", "sl": "sl", "capsule": "cs", "cs": "cs", "frost": "fr", "fr": "fr", "pixel": "px", "px": "px", "flag": "fl", "fl": "fl", "gem": "gm", "gm": "gm"}
        AN_COLORS = ["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "slate"]
        # color can be a name ("pink") or a number (1 = red ... 13 = slate)
        def _cbvkio_128(line, type, color, content):
            ty = String(type).toLowerCase()
            if not AN_TYPES[ty]:
                fail(line, ("The annotate type \"" + ty) + "\" is not known! Try highlight, underline, strikethrough, box, halo, brackets, spotlight, accent, bubble, dusk, prism, complement, ticket, neon, stamp, tape, checker, halftone, aurora, mild, wrap, belt, bucket, torpedo, bottle, packet, select, capsule, frost, pixel, flag or gem.")
            col = "yellow" if ((color == undefined) or (color is null)) else (AN_COLORS[Math.round(color) - 1] if ((typeof(color)) == "number") else String(color).toLowerCase())
            if AN_COLORS.indexOf(col) < 0:
                fail(line, ((("The annotate color \"" + color) + "\" is not known! Use 1 to 13 or one of: ") + AN_COLORS.join(", ")) + ".")
            rt.skills.push({"skill": "annotate", "style": AN_TYPES[ty], "color": col, "content": show0(content)})
            return ("⁣skill:" + (rt.skills.length - 1)) + "⁣"
        annotateToken = _cbvkio_128
        # quick commands: annotate_bubble("text", color=1), annotate_box("text", "blue")...
        def _cbvkio_129(t):
            def _cbvkio_130(a, k, line):
                if ((not a.length) and (k.content == undefined)) and (k.text == undefined):
                    fail(line, ((("annotate_" + t) + " needs the text to mark, like annotate_") + t) + "(\"Some **text**\")!")
                return annotateToken(line, t, k.color if (k.color != undefined) else a[1], a[0] if a.length else (k.content if (k.content != undefined) else k.text))
            def_("annotate_" + t, _cbvkio_130)
        ["highlight", "underline", "strikethrough", "box", "halo", "brackets", "spotlight", "accent", "bubble", "dusk", "prism", "complement", "ticket", "neon", "stamp", "tape", "checker", "halftone", "aurora", "mild", "wrap", "belt", "bucket", "torpedo", "bottle", "packet", "select", "capsule", "frost", "pixel", "flag", "gem"].forEach(_cbvkio_129)
        def _cbvkio_131(a, k, line):
            link = k.get if (k.get != undefined) else (a[0] if a.length else undefined)
            if link == undefined:
                fail(line, "beepbox needs the song link, like beepbox(link)!")
            label = String(k.label) if (k.label != undefined) else (String(a[1]) if (a[1] != undefined) else "")
            lk = String(link)
            def _cbvkio_132(x):
                return ((x.skill == "beepbox") and (x.get == lk)) and (x.label == label)
            si = rt.skills.findIndex(_cbvkio_132)
            if si < 0:
                rt.skills.push({"skill": "beepbox", "get": lk, "label": label})
                si = rt.skills.length - 1
            return ("⁣skill:" + si) + "⁣"
        def_("beepbox", _cbvkio_131)
        def _cbvkio_133(a, k, line):
            name = String(k.skill if (k.skill != undefined) else (a[0] or "")).toLowerCase()
            if name == "annotate":
                if (k.content == undefined) and (a[1] == undefined):
                    fail(line, "The annotate skill needs content=the text to mark, like content=renderRT(\"Some **text**\")!")
                return annotateToken(line, k.type if (k.type != undefined) else "highlight", k.color, k.content if (k.content != undefined) else a[1])
            if name != "beepbox":
                fail(line, ("The \"" + name) + "\" skill is not available in BitLang (only \"beepbox\" and \"annotate\")!")
            if (k.get == undefined) and (a[1] == undefined):
                fail(line, "The beepbox skill needs get=the song link!")
            link = String(k.get if (k.get != undefined) else a[1])
            if (k.content != undefined) and (k.content != INHERIT):
                fail(line, "content can only be inherit (the beepbox song is taken from the link)!")
            label = String(k.label) if (k.label != undefined) else ""
            def _cbvkio_134(x):
                return ((x.skill == "beepbox") and (x.get == link)) and (x.label == label)
            si = rt.skills.findIndex(_cbvkio_134)
            if si < 0:
                rt.skills.push({"skill": name, "get": link, "label": label})
                si = rt.skills.length - 1
            return ("⁣skill:" + si) + "⁣"
        def_("skill", _cbvkio_133)
        # ---- textbox / counter: things the person playing can type into ----
        def _cbvkio_135(kind, a2, k2, line):
            bind = k2.variable if ((k2.variable and ((typeof(k2.variable)) == "object")) and k2.variable.bindName) else None
            ph = show0(k2.placeholder) if (k2.placeholder != undefined) else (show0(a2[0]) if a2.length else "")
            ent = {"kind": kind, "placeholder": ph, "name": bind.bindName if bind else "", "sc": bind.bindScope if bind else None, "value": show0(k2.value) if (k2.value != undefined) else "", "min": num(k2.min, line, kind) if (k2.min != undefined) else None, "max": num(k2.max, line, kind) if (k2.max != undefined) else None}
            key = JSON.stringify([ent.kind, ent.placeholder, ent.name, ent.value, ent.min, ent.max, 1 if ent.sc else 0])
            def _cbvkio_136(x):
                return (x.key == key) and (x.sc == ent.sc)
            i = rt.inputs.findIndex(_cbvkio_136)
            if i < 0:
                ent.key = key
                ent.last = ent.sc.vars[ent.name] if ent.sc else undefined
                rt.inputs.push(ent)
                i = rt.inputs.length - 1
            return ("⁣input:" + i) + "⁣"
        inputToken = _cbvkio_135
        def _cbvkio_137(a2, k2, line):
            return inputToken("text", a2, k2, line)
        def_("textbox", _cbvkio_137)
        def _cbvkio_138(a2, k2, line):
            return inputToken("number", a2, k2, line)
        def_("counter", _cbvkio_138)
        # ---- btn(function, contents): a clickable button for renderRT ----
        def _cbvkio_139(a, k, line):
            f = a[0] if a.length else k.fn
            if not (((typeof(f)) == "function") or (f instanceof BitFn)):
                fail(line, "btn needs a function first (what happens on click), then the contents!")
            c = show0(a[1] if (a.length > 1) else (k.content if (k.content != undefined) else "Button"))
            hv = show0(k.onhover) if (k.onhover != undefined) else None
            tr = trSecs(k.transition, None)
            def _cbvkio_140(b):
                return (((b.fn == f) and (b.content == c)) and (b.hover == hv)) and (b.tr == tr)
            i = rt.btns.findIndex(_cbvkio_140)
            if i < 0:
                rt.btns.push({"fn": f, "content": c, "hover": hv, "tr": tr})
                i = rt.btns.length - 1
            return ("⁣btn:" + i) + "⁣"
        def_("btn", _cbvkio_139)
        # ---- effects: effect_saturation("++R+Text++", 0) wraps rich text (Keydown formatting) or an element (btn, textbox, skill...) in a CSS filter ----
        # renderRT(effect_saturation("++R+Text++ ", 0) + "Normal text"): the chip turns gray, the rest stays as it is; effects can sit inside each other!
        FX = {"saturation": {"css": "saturate", "def": 0, "min": 0, "max": 20, "what": "0 is gray, 1 is normal, 2 is extra vivid"}, "brightness": {"css": "brightness", "def": 1.5, "min": 0, "max": 10, "what": "0 is black, 1 is normal, 2 is twice as bright"}, "contrast": {"css": "contrast", "def": 1.5, "min": 0, "max": 10, "what": "0 is flat gray, 1 is normal, 2 is punchy"}, "grayscale": {"css": "grayscale", "def": 1, "min": 0, "max": 1, "what": "0 keeps the colors, 1 is fully gray"}, "sepia": {"css": "sepia", "def": 1, "min": 0, "max": 1, "what": "0 is normal, 1 is an old brown photo"}, "invert": {"css": "invert", "def": 1, "min": 0, "max": 1, "what": "0 is normal, 1 flips every color"}, "hue": {"css": "hue-rotate", "unit": "deg", "def": 180, "min": -3600, "max": 3600, "what": "the number of degrees to turn the colors around the color wheel"}, "blur": {"css": "blur", "unit": "px", "def": 2, "min": 0, "max": 40, "what": "how many pixels soft it gets"}, "opacity": {"css": "opacity", "def": 0.5, "min": 0, "max": 1, "what": "0 is invisible, 1 is normal"}}
        # every effect fades in over a quarter of a second when it changes (like on a hover); transition=0 (or false) makes it instant, transition=1 takes a second
        def _cbvkio_141(k, prop):
            t = trSecs(k and k.transition, 0.25)
            return (" transition: " + ("none" if (t == 0) else (((prop + " ") + t) + "s ease"))) + ";"
        fxTr = _cbvkio_141
        def _cbvkio_142(inner, filter, k):
            return ((((("<span class=\"bl-fx\" style=\"filter: " + filter) + ";") + fxTr(k, "filter")) + "\">") + inner) + "</span>"
        fxWrap = _cbvkio_142
        def _cbvkio_143(a, k, line, fname, example):
            c = a[0] if a.length else (k.content if (k.content != undefined) else None)
            if (c is null) or (c == undefined):
                fail(line, ((fname + " needs the content first (text with Keydown, or a btn, textbox...), like ") + example) + "!")
            if ((typeof(c)) == "function") or (c instanceof BitFn):
                fail(line, fname + " wraps text or an element: put the btn(...) or the text inside it!")
            return show0(c)
        fxContent = _cbvkio_143
        def _cbvkio_144(name):
            fx = FX[name]
            def _cbvkio_145(a, k, line):
                fname = "effect_" + name
                inner = fxContent(a, k, line, fname, ((fname + "(\"Text\", ") + fx.def) + ")")
                raw = a[1] if (a.length > 1) else (k.amount if (k.amount != undefined) else fx.def)
                if ((typeof(raw)) != "number") or (not isFinite(raw)):
                    fail(line, ((fname + " needs a number after the content (") + fx.what) + ")!")
                v = Math.max(fx.min, Math.min(fx.max, raw))
                return fxWrap(inner, (((fx.css + "(") + v) + (fx.unit or "")) + ")", k)
            def_("effect_" + name, _cbvkio_145)
        Object.keys(FX).forEach(_cbvkio_144)
        # effect_size(content, scale, transition): bigger (2) or smaller (0.5) than normal, growing smoothly; it does not push the words around it.
        # Inside onhover it grows when the mouse arrives, like btn(go, "Play", onhover=effect_size("Play", 1.3))
        def _cbvkio_146(a, k, line):
            inner = fxContent(a, k, line, "effect_size", "effect_size(\"Text\", 1.5)")
            raw = a[1] if (a.length > 1) else (k.scale if (k.scale != undefined) else (k.amount if (k.amount != undefined) else 1.5))
            if ((typeof(raw)) != "number") or (not isFinite(raw)):
                fail(line, "effect_size needs a number after the content (1 is normal, 2 is twice as big, 0.5 is half)!")
            v = Math.max(0.1, Math.min(8, raw))
            t = a[2] if (a.length > 2) else k.transition
            return ((((("<span class=\"bl-fx bl-fx-size\" style=\"--bl-sz: " + v) + ";") + fxTr({"transition": t}, "transform")) + "\">") + inner) + "</span>"
        def_("effect_size", _cbvkio_146)
        # effect_shadow(content, x, y, blur, color): a soft shadow that follows the shape of the text or element
        def _cbvkio_147(a, k, line):
            inner = fxContent(a, k, line, "effect_shadow", "effect_shadow(\"Text\", 2, 2, 4, \"rgba(0,0,0,0.5)\")")
            def _cbvkio_148(i, key, d):
                v = a[i] if (a.length > i) else (k[key] if (k[key] != undefined) else d)
                if ((typeof(v)) != "number") or (not isFinite(v)):
                    fail(line, "effect_shadow needs numbers for the x, y and blur!")
                return Math.max(-100, Math.min(100, v))
            n = _cbvkio_148
            color = String(a[4] if (a.length > 4) else (k.color if (k.color != undefined) else "rgba(0,0,0,0.5)"))
            if not regex("^[#a-zA-Z0-9(),.% -]{1,40}$", "").test(color):
                fail(line, "effect_shadow needs a color like \"red\", \"#336699\" or \"rgba(0,0,0,0.5)\"!")
            return fxWrap(inner, ((((((("drop-shadow(" + n(1, "x", 2)) + "px ") + n(2, "y", 2)) + "px ") + Math.max(0, n(3, "blur", 4))) + "px ") + color) + ")", k)
        def_("effect_shadow", _cbvkio_147)
        # effect_tint(content, color, amount): the content takes on a color (its light and dark parts stay, like a colored glass over it);
        # amount 0 is the original, 1 (the default) is fully tinted. The color is a name ("red", "slate"), a number (1 red ... 13 slate like annotate),
        # "#336699" or "rgb(51, 102, 153)". A tiny SVG color filter does it, built right inside the text.
        TINTS = {"red": "#ff2222", "orange": "#ff7f22", "gold": "#ffb300", "yellow": "#ffd122", "lime": "#9be000", "green": "#04db00", "turquoise": "#00d6a8", "teal": "#00a8a8", "cyan": "#00cedb", "blue": "#2277ff", "purple": "#9b30ff", "pink": "#ff2fa8", "slate": "#7f8ea3", "white": "#ffffff", "black": "#000000", "gray": "#888888", "grey": "#888888", "silver": "#c0c0c0", "brown": "#8b5a2b", "navy": "#10246b", "magenta": "#ff00ff", "violet": "#8a2be2", "indigo": "#4b0082", "maroon": "#800000", "olive": "#808000", "salmon": "#fa8072", "coral": "#ff7f50", "sky": "#38bdf8", "mint": "#7dffc4", "peach": "#ffb88c", "lavender": "#b9a5ff"}
        def _cbvkio_149(v, line):
            s = (AN_COLORS[Math.round(v) - 1] or "") if ((typeof(v)) == "number") else String(v).trim().toLowerCase()
            if TINTS[s]:
                s = TINTS[s]
            m = regex("^#([0-9a-f]{3}|[0-9a-f]{6})$", "").exec(s)
            if m:
                const h = m[1].replace(regex(".", "g"), "$&$&") if (m[1].length == 3) else m[1]
                return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)]
            m = regex("^rgb\\(\\s*(\\d{1,3})\\s*,\\s*(\\d{1,3})\\s*,\\s*(\\d{1,3})\\s*\\)$", "").exec(s)
            if m:
                return [Math.min(255, +m[1]), Math.min(255, +m[2]), Math.min(255, +m[3])]
            fail(line, "effect_tint needs a color like \"red\", \"slate\", 4 (a number 1 to 13), \"#336699\" or \"rgb(51, 102, 153)\"!")
        tintRGB = _cbvkio_149
        def _cbvkio_150(a, k, line):
            inner = fxContent(a, k, line, "effect_tint", "effect_tint(\"Text\", \"red\")")
            col = a[1] if (a.length > 1) else (k.color if (k.color != undefined) else None)
            if col is null:
                fail(line, "effect_tint needs a color after the content, like effect_tint(\"Text\", \"red\")!")
            rgb = tintRGB(col, line)
            amt = a[2] if (a.length > 2) else (k.amount if (k.amount != undefined) else 1)
            if ((typeof(amt)) != "number") or (not isFinite(amt)):
                fail(line, "effect_tint needs a number from 0 to 1 for the amount!")
            amt = Math.max(0, Math.min(1, amt))
            # the color at full brightness (its strongest channel is 1), so a white part of the content becomes exactly that color
            mx = Math.max(rgb[0], rgb[1], rgb[2], 1)
            def _cbvkio_151(c):
                return c / mx
            t = rgb.map(_cbvkio_151)
            def _cbvkio_152(n):
                return (Math.round(n * 10000) / 10000).toString()
            f = _cbvkio_152
            def _cbvkio_153(c, i):
                const L = [0.2126, 0.7152, 0.0722]
                def _cbvkio_154(j):
                    return f(((1 - amt) if (i == j) else 0) + ((amt * t[i]) * L[j]))
                return [0, 1, 2].map(_cbvkio_154).join(" ") + " 0 0"
            row = _cbvkio_153
            def _cbvkio_155(c):
                return ("0" + c.toString(16)).slice(-2)
            id = (("bl-tint-" + rgb.map(_cbvkio_155).join("")) + "-") + Math.round(amt * 100)
            defs = ((((((("<svg class=\"bl-fx-defs\" width=\"0\" height=\"0\" aria-hidden=\"true\" focusable=\"false\" style=\"position:absolute\"><filter id=\"" + id) + "\" color-interpolation-filters=\"sRGB\"><feColorMatrix type=\"matrix\" values=\"") + row(0, 0)) + " ") + row(1, 1)) + " ") + row(2, 2)) + " 0 0 0 1 0\"/></filter></svg>"
            return (((((("<span class=\"bl-fx\" style=\"filter: url(#" + id) + ");") + fxTr(k, "filter")) + "\">") + defs) + inner) + "</span>"
        def_("effect_tint", _cbvkio_150)
        # effect(content, "saturate(0.5) blur(1px)"): several of the effects at once, written as a CSS filter (only the filter functions below)
        def _cbvkio_156(a, k, line):
            inner = fxContent(a, k, line, "effect", "effect(\"Text\", \"saturate(0.5) blur(1px)\")")
            css = String(a[1] if (a.length > 1) else (k.filter if (k.filter != undefined) else "")).trim()
            if ((not css) or (not regex("^(\\s*(blur|brightness|contrast|grayscale|hue-rotate|invert|opacity|saturate|sepia|drop-shadow)\\(\\s*[#a-zA-Z0-9., %-]*(\\(\\s*[0-9., %-]*\\)\\s*)?[#a-zA-Z0-9., %-]*\\)\\s*)+$", "i").test(css))) or regex("url|expression", "i").test(css):
                fail(line, "effect needs a filter like \"saturate(0.5) blur(1px)\": blur, brightness, contrast, grayscale, hue-rotate, invert, opacity, saturate, sepia or drop-shadow!")
            return fxWrap(inner, css.replace(regex("\"", "g"), ""), k)
        def_("effect", _cbvkio_156)
        # ---- input ----
        # the old screen (canvas) is gone: programs only change the document
        def _cbvkio_157(n):
            def _cbvkio_158(a2, k2, line):
                fail(line, n + "() is gone: programs only change the document now. Use renderRT, btn and print instead!")
            def_(n, _cbvkio_158)
        ["size", "width", "height", "clear", "rect", "circle", "line", "text", "mouse_x", "mouse_y", "mouse_down"].forEach(_cbvkio_157)
        def _cbvkio_159(a):
            return not (not (host.keys and host.keys[String(a[0]).toLowerCase()]))
        def_("key", _cbvkio_159)
        def _cbvkio_160():
            return host.mouse.x if host.mouse else 0
        def_("mouse_x", _cbvkio_160)
        def _cbvkio_161():
            return host.mouse.y if host.mouse else 0
        def_("mouse_y", _cbvkio_161)
        def _cbvkio_162():
            return not (not (host.mouse and host.mouse.down))
        def_("mouse_down", _cbvkio_162)
        def _cbvkio_163(a, k):
            if host.beep:
                host.beep(a[0] if a.length else (k.freq or 440), a[1] if (a.length > 1) else (k.ms or 100))
            return None
        def_("beep", _cbvkio_163)
        def _cbvkio_164(a, k, line):
            fail(line, "remvar needs the name of a var temp variable, like remvar(score)!")
        def_("remvar", _cbvkio_164)
        def _cbvkio_165(a, k, line):
            fail(line, "lam needs statements inside, separated by \";\", like lam(renderRT(\"hi\"); btn(stop, \"Exit\"))!")
        def_("lam", _cbvkio_165)
        # ---- saved data (the browser's localStorage, one private shelf per program; shared=true uses a shelf all programs share) ----
        def _cbvkio_166(v, line, d):
            if d > 8:
                fail(line, "That is nested too deeply to save!")
            if (((v is null) or ((typeof(v)) == "number")) or ((typeof(v)) == "string")) or ((typeof(v)) == "boolean"):
                return v
            if v instanceof BitVec:
                return {"$vec": v.a.slice()}
            if v instanceof BitMat:
                def _cbvkio_167(r):
                    return r.slice()
                return {"$mat": v.r.map(_cbvkio_167)}
            if Array.isArray(v):
                def _cbvkio_168(x):
                    return plain(x, line, (d or 0) + 1)
                return v.map(_cbvkio_168)
            if (v and ((typeof(v)) == "object")) and (not (v instanceof BitFn)):
                const o = {}
                def _cbvkio_169(kk):
                    o[kk] = plain(v[kk], line, (d or 0) + 1)
                Object.keys(v).forEach(_cbvkio_169)
                return o
            fail(line, "Functions cannot be saved, only numbers, text, true/false, lists and maps!")
        plain = _cbvkio_166
        def _cbvkio_170(key, k, line):
            kk = String("" if (key == undefined) else key)
            if (not kk) or (kk.length > 100):
                fail(line, "A storage key needs 1 to 100 characters!")
            return ("bitlang_ls:shared:" if k.shared else (host.lsPrefix or "bitlang_ls:x:")) + kk
        lsKey = _cbvkio_170
        def _cbvkio_171(a, k, line):
            json = JSON.stringify(plain(a[1] if (a.length > 1) else k.value, line, 0))
            if (json == undefined) or (json.length > 200000):
                fail(line, "That is too big to save!")
            try:
                localStorage.setItem(lsKey(a[0], k, line), json)
            except Exception as e:
                if e instanceof BitError:
                    raise e
                fail(line, "Could not save (the browser storage is full or blocked)!")
            return a[1] if (a.length > 1) else None
        def_("ls_set", _cbvkio_171)
        def _cbvkio_172(a, k, line):
            dflt = a[1] if (a.length > 1) else (k.default if (k.default != undefined) else None)
            try:
                const t = localStorage.getItem(lsKey(a[0], k, line))
                return dflt if (t is null) else revive(JSON.parse(t))
            except Exception as e:
                if e instanceof BitError:
                    raise e
                return dflt
        def_("ls_get", _cbvkio_172)
        def _cbvkio_173(a, k, line):
            try:
                localStorage.removeItem(lsKey(a[0], k, line))
            except Exception as e:
                if e instanceof BitError:
                    raise e
            return None
        def_("ls_remove", _cbvkio_173)
        def _cbvkio_174(a, k):
            pre = "bitlang_ls:shared:" if k.shared else (host.lsPrefix or "bitlang_ls:x:")
            out = []
            try:
                cfor let i = 0; i < localStorage.length; i += 1:
                    const n = localStorage.key(i)
                    if n.indexOf(pre) == 0:
                        out.push(n.slice(pre.length))
            except Exception as e:
                pass
            return out.sort()
        def_("ls_keys", _cbvkio_174)
        def _cbvkio_175(a, k):
            pre = "bitlang_ls:shared:" if k.shared else (host.lsPrefix or "bitlang_ls:x:")
            try:
                const del_ = []
                cfor let i = 0; i < localStorage.length; i += 1:
                    const n = localStorage.key(i)
                    if n.indexOf(pre) == 0:
                        del_.push(n)
                def _cbvkio_176(n):
                    localStorage.removeItem(n)
                del_.forEach(_cbvkio_176)
            except Exception as e:
                pass
            return None
        def_("ls_clear", _cbvkio_175)
        def _cbvkio_177(a, k, line):
            return JSON.stringify(plain(a[0], line, 0), None, 2 if k.pretty else 0)
        def_("to_json", _cbvkio_177)
        def _cbvkio_178(a, k, line):
            try:
                return JSON.parse(String(a[0]))
            except Exception as e:
                return a[1] if (a.length > 1) else (k.default if (k.default != undefined) else None)
        def_("from_json", _cbvkio_178)
        # ---- files: export_file(name, text) saves a file; import_file(fn) lets the person pick one and calls fn(name, text) ----
        def _cbvkio_179(a, k, line):
            name = String(a[0] if a.length else (k.name or "file.txt")).replace(regex("[\\\\\\/:*?\"<>|\\u0000-\\u001f]", "g"), "_").slice(0, 100) or "file.txt"
            text = show0(a[1] if (a.length > 1) else (k.content if (k.content != undefined) else ""))
            if text.length > 5000000:
                fail(line, "That file is too big to export!")
            if host.exportFile:
                host.exportFile(name, text)
            return None
        def_("export_file", _cbvkio_179)
        def _cbvkio_180(a, k, line):
            cb = a[0] if a.length else k.fn
            if not (((typeof(cb)) == "function") or (cb instanceof BitFn)):
                fail(line, "import_file needs a function first: it receives the file name and its text, like fn got(name, text)!")
            if host.importFile:
                host.importFile(cb, String(k.accept if (k.accept != undefined) else (a[1] if (a[1] != undefined) else ".txt,.csv,.json,.md,.log,text/*")))
            return None
        def_("import_file", _cbvkio_180)
        # ---- regex: patterns work like JavaScript's (flags: i = ignore case, m, s, g in regex_all/replace is automatic) ----
        def _cbvkio_181(pat, flags, line, extra):
            ps = String(pat)
            if ps.length > 500:
                fail(line, "That pattern is too long (500 characters at most)!")
            fl = String("" if ((flags == undefined) or (flags is null)) else flags).replace(regex("[^imsu]", "g"), "")
            fl = fl.replace(regex("(.)(?=.*\\1)", "g"), "")
            if extra and (fl.indexOf(extra) == (-1)):
                fl += extra
            try:
                return new RegExp(ps, fl)
            except Exception as e:
                fail(line, ("That pattern is not valid: " + String(e.message or e).replace(regex("^Invalid regular expression: ", ""), "")) + "!")
        rx = _cbvkio_181
        def _cbvkio_182(t, line):
            x = show0(t)
            if x.length > 200000:
                fail(line, "That text is too long for a regex (200000 characters at most)!")
            return x
        rtext = _cbvkio_182
        def _cbvkio_183(m):
            def _cbvkio_184(g):
                return None if (g == undefined) else g
            o = {"text": m[0], "index": m.index, "groups": m.slice(1).map(_cbvkio_184)}
            if m.groups:
                o.named = {}
                def _cbvkio_185(n):
                    o.named[n] = None if (m.groups[n] == undefined) else m.groups[n]
                Object.keys(m.groups).forEach(_cbvkio_185)
            return o
        mapOf = _cbvkio_183
        def _cbvkio_186(a, k, line):
            return rx(a[0], k.flags if (k.flags != undefined) else a[2], line).test(rtext(a[1], line))
        def_("regex_test", _cbvkio_186)
        def _cbvkio_187(a, k, line):
            m = rx(a[0], k.flags if (k.flags != undefined) else a[2], line).exec(rtext(a[1], line))
            return mapOf(m) if m else None
        def_("regex_match", _cbvkio_187)
        def _cbvkio_188(a, k, line):
            r = rx(a[0], k.flags if (k.flags != undefined) else a[2], line, "g")
            t = rtext(a[1], line)
            out = []
            let m
            guard = 0
            js(r"""while ((m = r.exec(t)) && guard++ < 20000) { out.push(k.full ? mapOf(m) : m[0]); if (m[0] === '') r.lastIndex++; }""")
            return out
        def_("regex_all", _cbvkio_188)
        def _cbvkio_189(a, k, line):
            return rtext(a[1], line).replace(rx(a[0], k.flags if (k.flags != undefined) else a[3], line, "g"), show0(a[2]))
        def_("regex_replace", _cbvkio_189)
        def _cbvkio_190(a, k, line):
            return rtext(a[1], line).split(rx(a[0], k.flags if (k.flags != undefined) else a[2], line))
        def_("regex_split", _cbvkio_190)
        # ---- vectors and matrices:  <| 1, 2, 3 |>   and   [1 2; 3 4]  ----
        def _cbvkio_191(v, line, who):
            if v instanceof BitVec:
                return numVec(v, line, who)
            if Array.isArray(v):
                return numVec(new BitVec(v.slice()), line, who)
            fail(line, who + " needs a vector (like <| 1, 2 |>)!")
        asVec = _cbvkio_191
        def _cbvkio_192(v, line, who):
            if v instanceof BitMat:
                return v
            fail(line, who + " needs a matrix (like [1 2; 3 4])!")
        asMat = _cbvkio_192
        def _cbvkio_193(a, k, line):
            return new BitVec(anyValues(a[0].slice() if ((a.length == 1) and Array.isArray(a[0])) else a.slice(), line, "A vector"))
        def_("vec", _cbvkio_193)
        def _cbvkio_194(a, k, line):
            rows = a[0] if ((a.length == 1) and Array.isArray(a[0])) else a
            def _cbvkio_195(r):
                return numOnly((r.a if (r instanceof BitVec) else (r if Array.isArray(r) else [r])).slice(), line, "A matrix")
            out = rows.map(_cbvkio_195)
            if (not out.length) or (not out[0].length):
                fail(line, "A matrix needs at least one number!")
            def _cbvkio_196(r):
                if r.length != out[0].length:
                    fail(line, "Every row of a matrix needs the same number of values!")
            out.forEach(_cbvkio_196)
            return new BitMat(out)
        def_("mat", _cbvkio_194)
        def _cbvkio_197(a, k, line):
            x = asVec(a[0], line, "dot")
            y = asVec(a[1], line, "dot")
            if x.a.length != y.a.length:
                fail(line, "dot needs two vectors of the same length!")
            def _cbvkio_198(t, v, i):
                return t + (v * y.a[i])
            return x.a.reduce(_cbvkio_198, 0)
        def_("dot", _cbvkio_197)
        def _cbvkio_199(a, k, line):
            x = asVec(a[0], line, "cross")
            y = asVec(a[1], line, "cross")
            if (x.a.length != 3) or (y.a.length != 3):
                fail(line, "cross needs two vectors with 3 numbers each!")
            return new BitVec([(x.a[1] * y.a[2]) - (x.a[2] * y.a[1]), (x.a[2] * y.a[0]) - (x.a[0] * y.a[2]), (x.a[0] * y.a[1]) - (x.a[1] * y.a[0])])
        def_("cross", _cbvkio_199)
        def _cbvkio_200(a, k, line):
            x = asVec(a[0], line, "norm")
            def _cbvkio_201(t, v):
                return t + (v * v)
            return Math.sqrt(x.a.reduce(_cbvkio_201, 0))
        def_("norm", _cbvkio_200)
        def _cbvkio_202(a, k, line):
            x = asVec(a[0], line, "normalize")
            def _cbvkio_203(t, v):
                return t + (v * v)
            n = Math.sqrt(x.a.reduce(_cbvkio_203, 0))
            if not n:
                fail(line, "A vector of zeros cannot be normalized!")
            def _cbvkio_204(v):
                return v / n
            return new BitVec(x.a.map(_cbvkio_204))
        def_("normalize", _cbvkio_202)
        def _cbvkio_205(a, k, line):
            return det(asMat(a[0], line, "det"), line)
        def_("det", _cbvkio_205)
        def _cbvkio_206(a, k, line):
            m = a[0]
            if m instanceof BitVec:
                def _cbvkio_207(x):
                    return [x]
                return new BitMat(numVec(m, line, "transpose").a.map(_cbvkio_207))
            return transpose(asMat(m, line, "transpose"))
        def_("transpose", _cbvkio_206)
        def _cbvkio_208(a, k, line):
            return inverse(asMat(a[0], line, "inverse"), line)
        def_("inverse", _cbvkio_208)
        def _cbvkio_209(a, k, line):
            n = num(a[0], line, "identity")
            if ((n < 1) or (n > 64)) or (n != Math.floor(n)):
                fail(line, "identity needs a whole number from 1 to 64!")
            return identity(n)
        def_("identity", _cbvkio_209)
        def _cbvkio_210(a, k, line):
            r = num(a[0], line, "zeros")
            c = num(a[1], line, "zeros") if (a.length > 1) else None
            if (((r < 1) or (r > 256)) or (r != Math.floor(r))) or ((c is not null) and (((c < 1) or (c > 256)) or (c != Math.floor(c)))):
                fail(line, "zeros needs sizes from 1 to 256!")
            if c is null:
                return new BitVec(new Array(r).fill(0))
            def _cbvkio_211():
                return new Array(c).fill(0)
            return new BitMat(Array.from({"length": r}, _cbvkio_211))
        def_("zeros", _cbvkio_210)
        def _cbvkio_212(a, k, line):
            m = asMat(a[0], line, "trace")
            t = 0
            cfor let i = 0; i < Math.min(m.r.length, m.r[0].length); i += 1:
                t += m.r[i][i]
            return t
        def_("trace", _cbvkio_212)
        def _cbvkio_213(a, k, line):
            return asMat(a[0], line, "rows").r.length
        def_("rows", _cbvkio_213)
        def _cbvkio_214(a, k, line):
            return asMat(a[0], line, "cols").r[0].length
        def_("cols", _cbvkio_214)
        def _cbvkio_215(a, k, line):
            v = a[0]
            if v instanceof BitVec:
                return v.a.slice()
            if v instanceof BitMat:
                def _cbvkio_216(r):
                    return r.slice()
                return v.r.map(_cbvkio_216)
            fail(line, "to_list needs a vector or a matrix!")
        def_("to_list", _cbvkio_215)
        # ---- libraries (use python / use sqlite / use lua) ----
        def _cbvkio_217(name, line):
            lib = host.libs and host.libs[name]
            if not lib:
                fail(line, ((("Add \"use " + name) + "\" at the top of your program before using ") + {"python": "python()", "sqlite": "sql()", "lua": "lua()"}[name]) + "!")
            return lib
        L = _cbvkio_217
        def _cbvkio_218(v):
            if (v == undefined) or (v is null):
                return None
            if (typeof(v)) == "bigint":
                return Number(v)
            if (((typeof(v)) == "number") or ((typeof(v)) == "string")) or ((typeof(v)) == "boolean"):
                return v
            if v instanceof Set:
                return Array.from(v).map(fromJs)
            if v instanceof Map:
                const o = {}
                def _cbvkio_219(x, kk):
                    o[String(kk)] = fromJs(x)
                v.forEach(_cbvkio_219)
                return o
            if Array.isArray(v) or (((typeof(ArrayBuffer)) != "undefined") and ArrayBuffer.isView(v)):
                return Array.from(v).map(fromJs)
            if (typeof(v)) == "object":
                const o = {}
                def _cbvkio_220(kk):
                    o[kk] = fromJs(v[kk])
                Object.keys(v).forEach(_cbvkio_220)
                return o
            return String(v)
        fromJs = _cbvkio_218
        def _cbvkio_221(v):
            if v instanceof BitVec:
                return v.a.slice()
            if v instanceof BitMat:
                def _cbvkio_222(r):
                    return r.slice()
                return v.r.map(_cbvkio_222)
            if Array.isArray(v):
                return v.map(toJs)
            if (v instanceof BitFn) or ((typeof(v)) == "function"):
                return None
            if v and ((typeof(v)) == "object"):
                const o = {}
                def _cbvkio_223(kk):
                    o[kk] = toJs(v[kk])
                Object.keys(v).forEach(_cbvkio_223)
                return o
            return v
        toJs = _cbvkio_221
        def _cbvkio_224(k, skip):
            o = {}
            def _cbvkio_225(n):
                if (skip.indexOf(n) < 0) and regex("^[A-Za-z_]\\w*$", "").test(n):
                    o[n] = toJs(k[n])
            Object.keys(k).forEach(_cbvkio_225)
            return o
        kwVars = _cbvkio_224
        # python(code, name=value, ...): runs Python (Pyodide) and gives back the last expression's value
        def _cbvkio_226(a, k, line):
            lib = L("python", line)
            py = lib.py
            raw = a[0] if a.length else k.code
            # python(print("hi")) runs BitLang's print first and hands Python its result (null): the code has to be text in quotes
            if (typeof(raw)) != "string":
                fail(line, ("python() needs Python code as text in quotes, like python(\"print('Hello!')\"); it got " + show(raw)) + " instead!")
            code = raw
            if code.length > 100000:
                fail(line, "That Python code is too long!")
            try:
                const vars = kwVars(k, ["code"])
                def _cbvkio_227(n):
                    v = vars[n]
                    lib.ns.set(n, py.toPy(v) if ((v is not null) and ((typeof(v)) == "object")) else v)
                Object.keys(vars).forEach(_cbvkio_227)
                def _cbvkio_228(t):
                    if host.print:
                        host.print(t)
                py.setStdout({"batched": _cbvkio_228})
                def _cbvkio_229(t):
                    if host.print:
                        host.print(t)
                py.setStderr({"batched": _cbvkio_229})
                const r = py.runPython(code, {"globals": lib.ns})
                py.runPython("import sys\nsys.stdout.flush()\nsys.stderr.flush()")
                if (r and ((typeof(r)) == "object")) and ((typeof(r.toJs)) == "function"):
                    const js_ = r.toJs({"dict_converter": Object.fromEntries, "create_pyproxies": False})
                    if r.destroy:
                        r.destroy()
                    return fromJs(js_)
                return fromJs(r)
            except Exception as e:
                if e instanceof BitError:
                    raise e
                const lines = String((e and e.message) or e).trim().split("\n")
                fail(line, ("Python: " + (lines[lines.length - 1] or "something went wrong")) + "!")
        def_("python", _cbvkio_226)
        # sql(query, params): runs SQLite; SELECT gives a list of maps, anything else gives how many rows changed
        def _cbvkio_230(a, k, line):
            lib = L("sqlite", line)
            q = show0(a[0] if a.length else k.query)
            params = a[1] if (a.length > 1) else (k.params if (k.params != undefined) else None)
            try:
                if (params is not null) and (params != undefined):
                    const st = lib.db.prepare(q)
                    st.bind(toJs(params if Array.isArray(params) else [params]))
                    const rows = []
                    while st.step():
                        rows.push(fromJs(st.getAsObject()))
                    st.free()
                    return rows if (rows.length or regex("^\\s*select", "i").test(q)) else lib.db.getRowsModified()
                const res = lib.db.exec(q)
                if not res.length:
                    return lib.db.getRowsModified()
                const last = res[res.length - 1]
                def _cbvkio_231(vals):
                    o = {}
                    def _cbvkio_232(c, i):
                        o[c] = fromJs(vals[i])
                    last.columns.forEach(_cbvkio_232)
                    return o
                return last.values.map(_cbvkio_231)
            except Exception as e:
                if e instanceof BitError:
                    raise e
                fail(line, ("SQLite: " + String((e and e.message) or e).replace(regex("^Error: ", ""), "")) + "!")
        def_("sql", _cbvkio_230)
        def _cbvkio_233(k):
            return ("bitlang_sqldb:" + (host.lsPrefix.replace(regex("^bitlang_ls:", ""), "") if host.lsPrefix else "x:")) + String(k.name if (k.name != undefined) else "main")
        dbKey = _cbvkio_233
        def _cbvkio_234(a, k, line):
            lib = L("sqlite", line)
            bytes = lib.db.export()
            if bytes.length > 3000000:
                fail(line, "This database is too big to save in the browser (3 MB at most)!")
            bin = ""
            cfor let i = 0; i < bytes.length; i += 0x8000:
                bin += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
            try:
                localStorage.setItem(dbKey(k), btoa(bin))
            except Exception as e:
                fail(line, "Could not save the database (the browser storage is full or blocked)!")
            return None
        def_("sql_save", _cbvkio_234)
        def _cbvkio_235(a, k, line):
            lib = L("sqlite", line)
            t = None
            try:
                t = localStorage.getItem(dbKey(k))
            except Exception as e:
                pass
            if not t:
                return False
            try:
                const bin = atob(t)
                const bytes = new Uint8Array(bin.length)
                cfor let i = 0; i < bin.length; i += 1:
                    bytes[i] = bin.charCodeAt(i)
                lib.db.close()
                lib.db = new lib.SQL.Database(bytes)
                return True
            except Exception as e:
                fail(line, "That saved database could not be opened!")
        def_("sql_load", _cbvkio_235)
        # lua(code, name=value, ...): runs Lua (Fengari) in its own sealed box and gives back the result
        def _cbvkio_236(a, k, line):
            lib = L("lua", line)
            fg = lib.fg
            lua = fg.lua
            la = fg.lauxlib
            S = fg.to_luastring
            Ls = lib.L
            raw = a[0] if a.length else k.code
            if (typeof(raw)) != "string":
                fail(line, ("lua() needs Lua code as text in quotes, like lua(\"print('Hello!')\"); it got " + show(raw)) + " instead!")
            if raw.length > 100000:
                fail(line, "That Lua code is too long!")
            def _cbvkio_237(t):
                if host.print:
                    host.print(t)
            lib.out = _cbvkio_237
            def _cbvkio_238(v, d):
                if ((v is null) or (v == undefined)) or (d > 20):
                    lua.lua_pushnil(Ls)
                elif (typeof(v)) == "boolean":
                    lua.lua_pushboolean(Ls, v)
                elif (typeof(v)) == "number":
                    lua.lua_pushnumber(Ls, v)
                elif (typeof(v)) == "string":
                    lua.lua_pushstring(Ls, S(v))
                elif Array.isArray(v):
                    lua.lua_createtable(Ls, v.length, 0)
                    def _cbvkio_239(x, i):
                        pushLua(x, d + 1)
                        lua.lua_rawseti(Ls, -2, i + 1)
                    v.forEach(_cbvkio_239)
                elif (typeof(v)) == "object":
                    lua.lua_createtable(Ls, 0, 0)
                    def _cbvkio_240(kk):
                        pushLua(v[kk], d + 1)
                        lua.lua_setfield(Ls, -2, S(kk))
                    Object.keys(v).forEach(_cbvkio_240)
                else:
                    lua.lua_pushnil(Ls)
            pushLua = _cbvkio_238
            def _cbvkio_241(idx, d):
                t = lua.lua_type(Ls, idx)
                if (t == lua.LUA_TNIL) or (t == lua.LUA_TNONE):
                    return None
                if t == lua.LUA_TBOOLEAN:
                    return lua.lua_toboolean(Ls, idx)
                if t == lua.LUA_TNUMBER:
                    return lua.lua_tonumber(Ls, idx)
                if t == lua.LUA_TSTRING:
                    return lua.lua_tojsstring(Ls, idx)
                if t == lua.LUA_TTABLE:
                    if d > 20:
                        return None
                    const abs = lua.lua_absindex(Ls, idx)
                    const keys = []
                    const vals = []
                    lua.lua_pushnil(Ls)
                    while lua.lua_next(Ls, abs) != 0:
                        const kt = lua.lua_type(Ls, -2)
                        keys.push(lua.lua_tonumber(Ls, -2) if (kt == lua.LUA_TNUMBER) else (lua.lua_tojsstring(Ls, -2) if (kt == lua.LUA_TSTRING) else None))
                        vals.push(readLua(-1, d + 1))
                        lua.lua_pop(Ls, 1)
                        if keys.length > 100000:
                            lua.lua_pop(Ls, 1)
                            break
                    # 1, 2, 3 ... with nothing else is a list; anything else is a map
                    def _cbvkio_242(kk):
                        return ((((typeof(kk)) == "number") and (kk >= 1)) and (kk == Math.floor(kk))) and (kk <= keys.length)
                    const isList = keys.every(_cbvkio_242)
                    if isList:
                        const arr = new Array(keys.length)
                        def _cbvkio_243(kk, i):
                            arr[kk - 1] = vals[i]
                        keys.forEach(_cbvkio_243)
                        return arr
                    const o = {}
                    def _cbvkio_244(kk, i):
                        if kk is not null:
                            o[String(kk)] = vals[i]
                    keys.forEach(_cbvkio_244)
                    return o
                return "<lua value>"
            readLua = _cbvkio_241
            def _cbvkio_245(m):
                return String(m or "something went wrong").replace(regex("^lua:(\\d+):\\s*", ""), "line $1: ")
            clean = _cbvkio_245
            top = lua.lua_gettop(Ls)
            try:
                const vars = kwVars(k, ["code"])
                def _cbvkio_246(n):
                    pushLua(vars[n], 0)
                    lua.lua_setglobal(Ls, S(n))
                Object.keys(vars).forEach(_cbvkio_246)
                # like python(), a lone expression gives its value back: try "return <code>" first
                let buf = S("return " + raw)
                let st = la.luaL_loadbufferx(Ls, buf, buf.length, S("=lua"), None)
                if st != lua.LUA_OK:
                    lua.lua_settop(Ls, top)
                    buf = S(raw)
                    st = la.luaL_loadbufferx(Ls, buf, buf.length, S("=lua"), None)
                if st != lua.LUA_OK:
                    const msg = lua.lua_tojsstring(Ls, -1)
                    lua.lua_settop(Ls, top)
                    fail(line, ("Lua: " + clean(msg)) + "!")
                let ticks = 0
                def _cbvkio_247(L2):
                    js(r"""if (++ticks > 3000) la.luaL_error(L2, S('this Lua code took too long (an endless loop?), so it was stopped'));""")
                lua.lua_sethook(Ls, _cbvkio_247, lua.LUA_MASKCOUNT, 1000)
                st = lua.lua_pcall(Ls, 0, lua.LUA_MULTRET, 0)
                lua.lua_sethook(Ls, None, 0, 0)
                if st != lua.LUA_OK:
                    const msg = lua.lua_tojsstring(Ls, -1)
                    lua.lua_settop(Ls, top)
                    fail(line, ("Lua: " + clean(msg)) + "!")
                const v = readLua(top + 1, 0) if (lua.lua_gettop(Ls) > top) else None
                lua.lua_settop(Ls, top)
                return v
            except Exception as e:
                try:
                    lua.lua_settop(Ls, top)
                except Exception as er:
                    pass
                if e instanceof BitError:
                    raise e
                fail(line, ("Lua: " + String((e and e.message) or e)) + "!")
        def_("lua", _cbvkio_236)
        # ---- matchers: mat Name: ( "find" ~> "becomes" ... ) ----
        def _cbvkio_248(m, line, who):
            if not (m instanceof BitMatcher):
                fail(line, who + " needs a matcher (made with: mat Name: ( \"find\" ~> \"becomes\" ))!")
            # keys and values are read now, so they always use the variables' current values
            def _cbvkio_249(pr):
                return {"k": rt.evalE(pr.k, m.scope), "v": rt.evalE(pr.v, m.scope)}
            return m.pairs.map(_cbvkio_249)
        pairsOf = _cbvkio_248
        def _cbvkio_250(input, pairs):
            cfor let i = 0; i < pairs.length; i += 1:
                if same(input, pairs[i].k):
                    return {"hit": True, "v": pairs[i].v}
            if (typeof(input)) == "string":
                # inside text: every key is found and swapped in ONE pass (left to right, longest key first),
                # so a replacement is never matched again (no endless chains like a -> b -> a)
                def _cbvkio_251(pr):
                    return ((typeof(pr.k)) == "string") and pr.k.length
                def _cbvkio_252(x, y):
                    return y.k.length - x.k.length
                const keys = pairs.filter(_cbvkio_251).sort(_cbvkio_252)
                if not keys.length:
                    return {"hit": False, "v": input}
                let out = ""
                let i = 0
                let hit = False
                while i < input.length:
                    def _cbvkio_253(x):
                        return input.startsWith(x.k, i)
                    const pr = keys.find(_cbvkio_253)
                    if pr:
                        out += show0(pr.v)
                        i += pr.k.length
                        hit = True
                    else:
                        out += input[i]
                        i += 1
                return {"hit": hit, "v": out}
            return {"hit": False, "v": input}
        matchOne = _cbvkio_250
        def _cbvkio_254(a, k, line):
            pairs = pairsOf(a[1], line, "mat_match")
            input = a[0]
            if Array.isArray(input):
                def _cbvkio_255(x):
                    return matchOne(x, pairs).v
                return input.map(_cbvkio_255)
            if input instanceof BitVec:
                def _cbvkio_256(x):
                    return matchOne(x, pairs).v
                return new BitVec(input.a.map(_cbvkio_256))
            return matchOne(input, pairs).v
        def_("mat_match", _cbvkio_254)
        def _cbvkio_257(a, k, line):
            return matchOne(a[0], pairsOf(a[1], line, "mat_has")).hit
        def_("mat_has", _cbvkio_257)
        def _cbvkio_258(a, k, line):
            def _cbvkio_259(pr):
                return pr.k
            return pairsOf(a[0], line, "mat_keys").map(_cbvkio_259)
        def_("mat_keys", _cbvkio_258)
        def _cbvkio_260():
            rt.stopped = True
            return None
        def_("stop", _cbvkio_260)
        def _cbvkio_261(a, k, line):
            fail(line, "wait() goes on a line of its own (like wait(2)), not inside a calculation or in onend!")
        def_("wait", _cbvkio_261)
        rt.waitFn = g.wait
    # ================= Playing a program in a block =================
    def _cbvkio_262(e):
        return "space" if (e.key == " ") else String(e.key).toLowerCase()
    KEYNAME = _cbvkio_262
    SAMPLE = "var best = 0\nvar temp target = 1\nvar temp tries = 0\n\nfn onstart():\n    renderRT(\"=Y=BitLang=Y= **Guess the number!** I picked 1 to 9. Press a number key!\", line=\"1\")\n    newGame()\n\nfn newGame():\n    target = randint(1, 9)\n    tries = 0\n    renderRT(\"Make a guess!\", line=\"3\")\n    renderRT(btn(newGame, \"#C#New game#\") + \"\", line=\"4\")\n    showBest()\n\nfn showBest():\n    if best == 0:\n        renderRT(\"Best: no wins yet\", line=\"5\")\n    else:\n        renderRT(\"Best: \" + best + \" tries\", line=\"5\")\n\nfn onkey(k):\n    if len(k) == 1 and contains(\"123456789\", k):\n        guess(num(k))\n\nfn guess(n):\n    tries += 1\n    if n == target:\n        beep(880, 80)\n        renderRT(\"=Y=Yes!=Y= It was \" + n + \" after \" + tries + \" tries!\", line=\"3\")\n        if best == 0 or tries < best:\n            best = tries\n        showBest()\n    elif n < target:\n        renderRT(\"**\" + n + \"** is too low!\", line=\"3\")\n    else:\n        renderRT(\"**\" + n + \"** is too high!\", line=\"3\")\n"
    PROG_STYLE_NOTE = "bl-prog"
    def esc(s):
        def _cbvkio_263(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbvkio_263)
    def newId():
        return ("bl" + Date.now().toString(36)) + Math.random().toString(36).slice(2, 7)
    # Syntax colors (editor + guide)!
    HL_BUILTINS = "pow min max random randint clamp str num len range push pop remove join split upper lower contains keys time print renderRT hover effect_size skill btn remvar key beep stop floor ceil round abs sqrt sin cos tan atan2 PI inherit textbox counter beepbox annotate_highlight annotate_underline annotate_strikethrough annotate_box annotate_halo annotate_brackets annotate_spotlight annotate_accent annotate_bubble annotate_dusk annotate_prism annotate_complement annotate_ticket annotate_neon annotate_stamp annotate_tape annotate_checker annotate_halftone annotate_aurora annotate_mild annotate_wrap annotate_belt annotate_bucket annotate_torpedo annotate_bottle annotate_packet annotate_select annotate_capsule annotate_frost annotate_pixel annotate_flag annotate_gem lua mat_match mat_has mat_keys renderPT python sql sql_save sql_load lam vec mat dot cross norm normalize det transpose inverse identity zeros trace rows cols to_list ls_set ls_get ls_remove ls_keys ls_clear to_json from_json export_file import_file regex_test regex_match regex_all regex_replace regex_split effect effect_saturation effect_brightness effect_contrast effect_grayscale effect_sepia effect_invert effect_hue effect_blur effect_opacity effect_shadow effect_tint".split(" ")
    HL_EVENTS = ["onstart", "onkey", "onkeyup", "onend"]
    HL_RE = regex("(#[^\\n]*)|(https?:\\/\\/[^\\s\"'\\)\\],]+)|((?<=\\][ \\t]*)\">|~>)|(\"(?:[^\"\\\\\\n]|\\\\.)*\"?|'(?:[^'\\\\\\n]|\\\\.)*'?)|(\\b\\d+(?:\\.\\d+)?\\b)|(\\b[A-Za-z_][A-Za-z0-9_]*\\b)", "g")
    def highlight(code):
        out = ""
        last = 0
        prevKw = ""
        let m
        HL_RE.lastIndex = 0
        js(r"""while ((m = HL_RE.exec(code))) {
            out += esc(code.slice(last, m.index));
            last = m.index + m[0].length;
            let c = '';
            if (m[1]) c = 'c'; else if (m[3]) c = 'k'; /* the mouse operator "> and the matcher arrow ~> */ else if (m[2] || m[4]) c = 's'; else if (m[5]) c = 'n';
            else {
                const w = m[6];
                if (KEYWORDS[w] || ((w === 'mat' || w === 'matc') && /^\s*(mat\s+\w+\s*:|matc\s+\w+\s*\[)/.test(code.slice(Math.max(0, code.lastIndexOf('\n', m.index) + 1)))) || (w === 'use' && /^\s*use\s+(python|sqlite|lua)\b/.test(code.slice(Math.max(0, code.lastIndexOf('\n', m.index) + 1))))) c = 'k';
                else if (prevKw === 'fn') c = HL_EVENTS.indexOf(w) >= 0 ? 'e' : 'f';
                else if (HL_EVENTS.indexOf(w) >= 0) c = 'e';
                else if (HL_BUILTINS.indexOf(w) >= 0) c = 'b';
                prevKw = w === 'fn' ? 'fn' : '';
            }
            if (!m[6]) prevKw = '';
            out += c ? '<span class="bl-t-' + c + '">' + esc(m[0]) + '</span>' : esc(m[0]);
        }""")
        return out + esc(code.slice(last))
    # ================= BBML: a little markup that sets up the page before onstart =================
    # <line>Hello **{name}**</line>  <btn do="go">#G#Go#</btn>  <textbox var="name">Your name</textbox> ...
    # It is turned into BitLang (renderRT lines) and runs right after the program's top-level code, before onstart.
    BB_LINE = 100000
    # (BBML line numbers ride along as 100000 + n, so errors can say "BBML line n")
    def parseBBML(src):
        root = {"name": "#root", "kids": [], "line": 1}
        stack = [root]
        i = 0
        line = 1
        text = ""
        textLine = 1
        def _cbvkio_264():
            if text:
                stack[stack.length - 1].kids.push({"t": "text", "v": text, "line": textLine})
                text = ""
        flush = _cbvkio_264
        def _cbvkio_265(msg, ln):
            raise new BitError(msg, BB_LINE + (ln or line))
        bad = _cbvkio_265
        while i < src.length:
            const c = src[i]
            if (c == "\\") and ((((src[i + 1] == "<") or (src[i + 1] == "{")) or (src[i + 1] == "}")) or (src[i + 1] == "\\")):
                if not text:
                    textLine = line
                text += c + src[i + 1]
                i += 2
                continue
            if src.startsWith("<!--", i):
                const e = src.indexOf("-->", i + 4)
                const end = src.length if (e < 0) else (e + 3)
                line += (src.slice(i, end).match(regex("\\n", "g")) or []).length
                i = end
                continue
            if (c == "<") and regex("[A-Za-z\\/]", "").test(src[i + 1] or ""):
                flush()
                const startLine = line
                if src[i + 1] == "/":
                    const m = regex("^<\\/([A-Za-z][\\w-]*)\\s*>", "").exec(src.slice(i))
                    if not m:
                        bad("A closing tag should look like </line>!")
                    const top = stack[stack.length - 1]
                    if (stack.length < 2) or (top.name != m[1].toLowerCase()):
                        bad(((("</" + m[1]) + "> closes ") + ("nothing" if (stack.length < 2) else (("the wrong tag (the open one is <" + top.name) + ">)"))) + "!")
                    stack.pop()
                    i += m[0].length
                    continue
                const nm = regex("^<([A-Za-z][\\w-]*)", "").exec(src.slice(i))
                const el = {"t": "el", "name": nm[1].toLowerCase(), "attrs": {}, "kids": [], "line": startLine}
                i += nm[0].length
                let closed = False
                cfor ; ; :
                    while (i < src.length) and regex("\\s", "").test(src[i]):
                        if src[i] == "\n":
                            line += 1
                        i += 1
                    if i >= src.length:
                        bad(("The <" + el.name) + "> tag is missing its closing >!", startLine)
                    if src.startsWith("/>", i):
                        i += 2
                        closed = True
                        break
                    if src[i] == ">":
                        i += 1
                        break
                    const an = regex("^[A-Za-z_][\\w:-]*", "").exec(src.slice(i))
                    if not an:
                        bad(("I do not understand this part of the <" + el.name) + "> tag!", line)
                    i += an[0].length
                    let val = True
                    if src[i] == "=":
                        i += 1
                        const q = src[i]
                        if (q == "\"") or (q == "'"):
                            const e = src.indexOf(q, i + 1)
                            if e < 0:
                                bad("An attribute value is missing its closing quote!")
                            val = {"s": src.slice(i + 1, e)}
                            line += (val.s.match(regex("\\n", "g")) or []).length
                            i = e + 1
                        elif q == "{":
                            let d = 0
                            let j = i
                            cfor ; j < src.length; j += 1:
                                js(r"""if (src[j] === '{') d++; else if (src[j] === '}' && --d === 0) break;""")
                            val = {"x": src.slice(i + 1, j)}
                            i = j + 1
                        else:
                            const bw = regex("^[^\\s>]+", "").exec(src.slice(i))
                            val = {"s": bw[0].replace(regex("\\/$", ""), "") if bw else ""}
                            i += (bw[0].length - (1 if regex("\\/$", "").test(bw[0]) else 0)) if bw else 0
                    el.attrs[an[0].toLowerCase()] = val
                stack[stack.length - 1].kids.push(el)
                if (not closed) and (el.name != "br"):
                    stack.push(el)
                continue
            if not text:
                textLine = line
            if c == "\n":
                line += 1
            text += c
            i += 1
        flush()
        if stack.length > 1:
            bad(((("<" + stack[stack.length - 1].name) + "> is never closed (add </") + stack[stack.length - 1].name) + ">)!", stack[stack.length - 1].line)
        return root
    def bbStr(t):
        return ("\"" + String(t).replace(regex("\\\\", "g"), "\\\\").replace(regex("\"", "g"), "\\\"").replace(regex("\\n", "g"), "\\n")) + "\""
    # text with {expressions}: "Hi " & (name) & "!"
    def bbText(t):
        parts = []
        i = 0
        buf = ""
        while i < t.length:
            if ((t[i] == "\\") and ((i + 1) < t.length)) and ("<{}\\".indexOf(t[i + 1]) >= 0):
                buf += t[i + 1]
                i += 2
                continue
            if t[i] == "{":
                let d = 0
                let j = i
                cfor ; j < t.length; j += 1:
                    js(r"""if (t[j] === '{') d++; else if (t[j] === '}' && --d === 0) break;""")
                if j >= t.length:
                    buf += t.slice(i)
                    break
                if buf:
                    parts.push(bbStr(buf))
                    buf = ""
                const ex = t.slice(i + 1, j)
                # a # outside quotes would start a BitLang comment and swallow the rest: that's almost always text missing its quotes
                let q = ""
                cfor let x = 0; x < ex.length; x += 1:
                    const ch = ex[x]
                    if q:
                        if ch == "\\":
                            x += 1
                        elif ch == q:
                            q = ""
                    elif (ch == "\"") or (ch == "'"):
                        q = ch
                    elif ch == "#":
                        raise new BitError("Inside {...} is BitLang code, so text needs \"quotes\" (a # there starts a comment), like {mat_match(\"#O#Mango#\", Mango)}!", BB_LINE + (bbText.line or 0))
                parts.push(("(" + ex) + ")")
                i = j + 1
                continue
            js(r"""buf += t[i++];""")
        if buf:
            parts.push(bbStr(buf))
        return parts
    def bbAttr(el, name, kind):
        a = el.attrs[name]
        if a == undefined:
            return None
        if a == True:
            return None if (kind == "code") else "true"
        if a.x != undefined:
            return ("(" + a.x) + ")"
        if kind == "code":
            return a.s
        # do="go", var="name", n="5", min="0": BitLang itself
        if kind == "num":
            return a.s if regex("^-?\\d+(\\.\\d+)?$", "").test(a.s) else bbStr(a.s)
        return bbStr(a.s)
    def bbContent(kids, inline):
        # joins every child into one BitLang expression (pieces joined with &)
        parts = []
        def _cbvkio_266(k, idx):
            if k.t == "text":
                let v = k.v.replace(regex("\\s*\\n\\s*", "g"), " ")
                if idx == 0:
                    v = v.replace(regex("^\\s+", ""), "")
                if idx == (kids.length - 1):
                    v = v.replace(regex("\\s+$", ""), "")
                bbText.line = k.line
                if v:
                    parts.push.apply(parts, bbText(v))
            else:
                parts.push(bbElement(k))
        kids.forEach(_cbvkio_266)
        return parts.join(" & ") if parts.length else "\"\""
    def bbElement(el):
        def _cbvkio_267(msg):
            raise new BitError(msg, BB_LINE + el.line)
        bad = _cbvkio_267
        def _cbvkio_268():
            return bbContent(el.kids, True)
        content = _cbvkio_268
        switch el.name:
            case "line", "row", "span":
                js(r"""{ const oh = bbAttr(el, 'onhover', 'text'); return oh !== null ? 'hover(' + content() + ', ' + oh + ')' : content(); }""")
            case "effect", "fx":
                js(r"""{
                // <effect saturation="0" blur="2">...</effect>: the same effects as effect_saturation and friends, around everything inside
                let ex = content();
                const tr = bbAttr(el, 'transition', 'num'), trs = tr !== null ? ', transition=' + tr : '';
                ['saturation', 'brightness', 'contrast', 'grayscale', 'sepia', 'invert', 'hue', 'blur', 'opacity', 'size'].forEach(function (n) {
                    const v = bbAttr(el, n, 'num');
                    if (v !== null) ex = 'effect_' + n + '(' + ex + ', ' + v + trs + ')';
                });
                const tn = bbAttr(el, 'tint', 'text');
                if (tn !== null) { const ta = bbAttr(el, 'tintamount', 'num'); ex = 'effect_tint(' + ex + ', ' + tn + (ta !== null ? ', ' + ta : '') + trs + ')'; }
                const f = bbAttr(el, 'filter', 'text');
                if (f !== null) ex = 'effect(' + ex + ', ' + f + trs + ')';
                return ex;
            }""")
            case "br":
                return "\"<br>\""
            case "pt":
                js(r"""{ const oh = bbAttr(el, 'onhover', 'text'); return 'renderPT(' + content() + (oh !== null ? ', onhover=' + oh : '') + ')'; }""")
            case "btn", "button":
                js(r"""{
                const d = bbAttr(el, 'do', 'code') || bbAttr(el, 'onclick', 'code');
                if (!d) bad('<btn> needs do="the function to run", like <btn do="start">Start</btn>!');
                const oh = bbAttr(el, 'onhover', 'text');
                const bt = bbAttr(el, 'transition', 'num');
                return 'btn(' + d + ', ' + content() + (oh !== null ? ', onhover=' + oh : '') + (oh !== null && bt !== null ? ', transition=' + bt : '') + ')';
            }""")
            case "textbox", "counter":
                js(r"""{
                const v = bbAttr(el, 'var', 'code');
                if (v !== null && !/^[A-Za-z_]\w*$/.test(v)) bad('<' + el.name + ' var="..."> needs the name of a variable!');
                const args = [content()];
                if (v) args.push('variable=' + v);
                ['min', 'max'].forEach(function (n) { const x = bbAttr(el, n, 'code'); if (x !== null) args.push(n + '=' + x); });
                const val = bbAttr(el, 'value', 'text'); if (val !== null) args.push('value=' + val);
                return el.name + '(' + args.join(', ') + ')';
            }""")
            case "annotate", "mark":
                js(r"""{
                const ty = bbAttr(el, 'type', 'text') || '"highlight"', co = bbAttr(el, 'color', 'num');
                return 'skill(skill="annotate", type=' + ty + (co !== null ? ', color=' + co : '') + ', content=' + content() + ')';
            }""")
            case "beepbox", "song":
                js(r"""{
                const src = el.attrs.src || el.attrs.href || el.attrs.get;
                if (!src) bad('<beepbox> needs src="the song link"!');
                const link = src.x !== undefined ? '(' + src.x + ')' : bbStr(src.s);
                const lb = bbAttr(el, 'label', 'text');
                return 'beepbox(' + link + (lb !== null ? ', label=' + lb : '') + ')';
            }""")
            default:
                js(r"""{
                // anything else is plain HTML (like <b> or <i>), passed through as it is
                let open = '<' + el.name;
                Object.keys(el.attrs).forEach(function (n) { const a = el.attrs[n]; open += a === true ? ' ' + n : ' ' + n + '="' + String(a.s !== undefined ? a.s : '').replace(/"/g, '&quot;') + '"'; });
                return bbStr(open + '>') + ' & ' + content() + ' & ' + bbStr('</' + el.name + '>');
            }""")
    def compileBBML(src):
        root = parseBBML(String(src or ""))
        code = []
        map = []
        def _cbvkio_269(stmt, ln):
            code.push(stmt)
            map.push(BB_LINE + ln)
        emit = _cbvkio_269
        def _cbvkio_270(k):
            if k.t == "text":
                # loose text: every non-empty line becomes its own line on the page
                def _cbvkio_271(ln, j):
                    t = ln.trim()
                    bbText.line = k.line + j
                    if t:
                        emit(("renderRT(" + bbText(t).join(" & ")) + ")", k.line + j)
                k.v.split("\n").forEach(_cbvkio_271)
                return
            if (k.name == "line") or (k.name == "row"):
                const n = bbAttr(k, "n", "code") or bbAttr(k, "line", "code")
                const kh = bbAttr(k, "onhover", "text")
                emit(((("renderRT(" + bbContent(k.kids)) + ((", line=" + n) if n else "")) + ((", onhover=" + kh) if (kh is not null) else "")) + ")", k.line)
                return
            if k.name == "pt":
                const ph = bbAttr(k, "onhover", "text")
                emit((("renderPT(" + bbContent(k.kids)) + ((", onhover=" + ph) if (ph is not null) else "")) + ")", k.line)
                return
            emit(("renderRT(" + bbElement(k)) + ")", k.line)
        root.kids.forEach(_cbvkio_270)
        return {"code": code.join("\n"), "map": map}
    def highlightBBML(src):
        out = ""
        i = 0
        def _cbvkio_272(t):
            out += esc(t)
        plain = _cbvkio_272
        def _cbvkio_273(t):
            out += ("{" + highlight(t)) + "}"
        expr = _cbvkio_273
        while i < src.length:
            if src.startsWith("<!--", i):
                const e = src.indexOf("-->", i + 4)
                const end = src.length if (e < 0) else (e + 3)
                out += ("<span class=\"bl-t-c\">" + esc(src.slice(i, end))) + "</span>"
                i = end
                continue
            const tag = regex("^<(\\/?)([A-Za-z][\\w-]*)", "").exec(src.slice(i, i + 64))
            if tag:
                plain("<" + tag[1])
                out += ("<span class=\"bl-t-tag\">" + esc(tag[2])) + "</span>"
                i += tag[0].length
                while (i < src.length) and (src[i] != ">"):
                    const c = src[i]
                    if (c == "\"") or (c == "'"):
                        const e = src.indexOf(c, i + 1)
                        const end = src.length if (e < 0) else (e + 1)
                        out += ("<span class=\"bl-t-s\">" + esc(src.slice(i, end))) + "</span>"
                        i = end
                        continue
                    if c == "{":
                        let d = 0
                        let j = i
                        cfor ; j < src.length; j += 1:
                            js(r"""if (src[j] === '{') d++; else if (src[j] === '}' && --d === 0) break;""")
                        expr(src.slice(i + 1, j))
                        i = j + 1
                        continue
                    const an = regex("^[A-Za-z_][\\w:-]*", "").exec(src.slice(i))
                    if an:
                        out += ("<span class=\"bl-t-b\">" + esc(an[0])) + "</span>"
                        i += an[0].length
                        continue
                    plain(c)
                    i += 1
                if src[i] == ">":
                    plain(">")
                    i += 1
                continue
            if src[i] == "{":
                let d = 0
                let j = i
                cfor ; j < src.length; j += 1:
                    js(r"""if (src[j] === '{') d++; else if (src[j] === '}' && --d === 0) break;""")
                if j < src.length:
                    expr(src.slice(i + 1, j))
                    i = j + 1
                    continue
            plain(src[i])
            i += 1
        return out
    # The markup of a program block (static, so notes + exports keep it and Omicron can run it too)!
    def blockHTML(code, id, title):
        return ((((((((("<span class=\"bl-prog\" contenteditable=\"false\" data-bl-id=\"" + esc(id or newId())) + "\" data-bl-title=\"") + esc(title or "Program")) + "\" title=\"Click to play the program\"><span class=\"bl-chip-icon\" aria-hidden=\"true\"></span><span class=\"bl-chip-text\">") + esc(title or "Program")) + "</span><button type=\"button\" class=\"bl-chip-edit\" title=\"Edit the code\" aria-label=\"Edit program\">✎</button><textarea class=\"bl-code\" hidden spellcheck=\"false\">\n") + esc(SAMPLE if (code == None) else code)) + "</textarea><textarea class=\"bl-bbml\" hidden spellcheck=\"false\">\n") + esc(arguments[3] or "")) + "</textarea></span>"
    live = new WeakMap()
    # prog element -> running state
    def stateKey(prog):
        return "bitlang_vars:" + (prog.getAttribute("data-bl-id") or "x")
    def loadVars(prog):
        try:
            return JSON.parse(localStorage.getItem(stateKey(prog)) or "{}") or {}
        except Exception as e:
            return {}
    def saveVars(prog, vars):
        try:
            localStorage.setItem(stateKey(prog), JSON.stringify(vars))
        except Exception as e:
            pass
    audio = None
    def beepNow(freq, ms):
        try:
            js(r"""audio = audio || new (window.AudioContext || window.webkitAudioContext)();""")
            const o = audio.createOscillator()
            const g = audio.createGain()
            o.type = "square"
            o.frequency.value = Math.max(40, Math.min(4000, Number(freq) or 440))
            g.gain.value = 0.04
            o.connect(g)
            g.connect(audio.destination)
            o.start()
            o.stop(audio.currentTime + (Math.max(10, Math.min(1000, Number(ms) or 100)) / 1000))
        except Exception as e:
            pass
    # Sanitized rich text + Keydown (=Y=gel=Y=, **bold**, #C#chip#…) when the Keydown renderer is around!
    def richText(html):
        # ;;pk{ Poolside Keydown } parts are set aside first (PK's < > would be read as HTML tags) and drawn at the end!
        pkParts = []
        if ((((((typeof(html)) == "string") and (html.indexOf(";;pk{") >= 0)) and window.PK) and window.PK.toKD) and window.kdDoc) and window.kdDoc.textToHtml:
            let out = ""
            let at = 0
            let i
            js(r"""while ((i = html.indexOf(';;pk{', at)) >= 0) {
                let depth = 0, end = -1;
                for (let k = i + 4; k < html.length; k++) { const c = html[k]; if (c === '\\') { k++; continue; } if (c === '{') depth++; else if (c === '}') { depth--; if (!depth) { end = k; break; } } }
                if (end < 0) break;
                out += html.slice(at, i) + '\uE000' + pkParts.length + '\uE001';
                pkParts.push(html.slice(i + 5, end).replace(/^\s*\n/, '').replace(/\n\s*$/, '').trim());
                at = end + 1;
            }""")
            html = out + html.slice(at)
        d = new DOMParser().parseFromString(("<body>" + html) + "</body>", "text/html")
        def _cbvkio_274(n):
            n.remove()
        d.querySelectorAll("script, iframe, object, embed, link, meta, style").forEach(_cbvkio_274)
        def _cbvkio_275(n):
            def _cbvkio_276(a):
                if regex("^on", "i").test(a.name) or (regex("^(href|src|xlink:href)$", "i").test(a.name) and regex("^\\s*javascript:", "i").test(a.value)):
                    n.removeAttribute(a.name)
            [].slice.call(n.attributes).forEach(_cbvkio_276)
        d.querySelectorAll("*").forEach(_cbvkio_275)
        def _cbvkio_277(t):
            return t.replace(regex("=[A-Za-z]=(.+?)=[A-Za-z]=", "g"), "<mark>$1</mark>").replace(regex("\\*\\*(.+?)\\*\\*", "g"), "<b>$1</b>")
        kdOld = (window.RadiiCollab and window.RadiiCollab.kdRender) or (_cbvkio_277)
        # (plain pages get a small stand-in)
        # Where the editor's full Keydown is loaded (Bitbook), it goes first: the newest styles (Gel Speech, the Annotate
        # endings, \ escapes, math, links...) all work; then the chat renderer adds the older styles to the plain text left over!
        full = window.kdDoc and window.kdDoc.inlineHtml
        def _cbvkio_278(t):
            box = d.createElement("span")
            box.innerHTML = full(t)
            w2 = d.createTreeWalker(box, NodeFilter.SHOW_TEXT)
            left = []
            cfor let x = w2.nextNode(); x; x = w2.nextNode():
                left.push(x)
            def _cbvkio_279(n):
                if n.parentElement and n.parentElement.closest("code, pre, .kd-esc, .kd-math"):
                    return
                if not regex("[=*`~#&!%^+:;@]", "").test(n.nodeValue):
                    return
                sp = d.createElement("span")
                sp.innerHTML = kdOld(n.nodeValue)
                n.replaceWith.apply(n, [].slice.call(sp.childNodes))
            left.forEach(_cbvkio_279)
            return box.innerHTML
        kd = kdOld if (not full) else (_cbvkio_278)
        if kd:
            const w = d.createTreeWalker(d.body, NodeFilter.SHOW_TEXT)
            const hits = []
            let t
            js(r"""while ((t = w.nextNode())) hits.push(t);""")
            # ``` fences: text between them is never formatted, even when the closing ``` comes in a later piece of text
            let fenced = False
            def _cbvkio_280(text):
                def _cbvkio_281(part, i, all):
                    if i > 0:
                        fenced = not fenced
                    ticks = "```" if (i > 0) else ""
                    return esc(ticks + part) if fenced else ((esc(ticks) if ((fenced == False) and (i > 0)) else "") + kd(part))
                return text.split("```").map(_cbvkio_281).join("")
            const fmt = _cbvkio_280
            def _cbvkio_282(n):
                if (n.parentNode and n.parentNode.closest) and n.parentNode.closest(".bl-pt"):
                    return
                if (not fenced) and (not regex("[=*`~#&$[{!@%^+:;\\\\]", "").test(n.nodeValue)):
                    return
                sp = d.createElement("span")
                sp.innerHTML = fmt(n.nodeValue)
                n.replaceWith.apply(n, [].slice.call(sp.childNodes))
            hits.forEach(_cbvkio_282)
        result = d.body.innerHTML
        if pkParts.length:
            def _cbvkio_283(m0, n):
                src = pkParts[+n]
                if src == undefined:
                    return ""
                try:
                    let h = window.kdDoc.textToHtml(window.PK.toKD(src), {"notes": {}})
                    const box = document.createElement("div")
                    box.innerHTML = h
                    # one plain line stays inline, so ;;pk{<tip Hi>} can sit in the middle of a sentence
                    if ((box.children.length == 1) and regex("^(DIV|P)$", "").test(box.firstElementChild.tagName)) and (not box.firstElementChild.className):
                        h = box.firstElementChild.innerHTML
                    return ("<span class=\"bl-pk\">" + h) + "</span>"
                except Exception as e:
                    return esc((";;pk{" + src) + "}")
            result = result.replace(regex("\\uE000(\\d+)\\uE001", "g"), _cbvkio_283)
        return result
    # ================= Libraries: sqlite (sql.js), python (Pyodide), lua (Fengari) =================
    SQLJS = "https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.10.3/"
    PYODIDE = "https://cdn.jsdelivr.net/pyodide/v0.26.4/full/"
    FENGARI = "https://cdn.jsdelivr.net/npm/fengari-web@0.1.4/dist/fengari-web.js"
    luaP = None
    def loadLua():
        if not luaP:
            def _cbvkio_284():
                if not window.fengari:
                    raise new Error("Lua did not load")
                return window.fengari
            def _cbvkio_285(e):
                luaP = None
                raise e
            luaP = (Promise.resolve() if window.fengari else loadScript(FENGARI)).then(_cbvkio_284).catch(_cbvkio_285)
        return luaP
    # A fresh Lua world for each run, with only the safe standard libraries (no files, no page, no JavaScript)
    def newLua(fg, lib):
        lua = fg.lua
        la = fg.lauxlib
        S = fg.to_luastring
        Ls = la.luaL_newstate()
        fg.lualib.luaL_openlibs(Ls)
        def _cbvkio_286(L2):
            n = lua.lua_gettop(L2)
            parts = []
            cfor let i = 1; i <= n; i += 1:
                la.luaL_tolstring(L2, i)
                parts.push(lua.lua_tojsstring(L2, -1))
                lua.lua_pop(L2, 1)
            if lib.out:
                lib.out(parts.join("\t"))
            return 0
        lua.lua_pushcfunction(Ls, _cbvkio_286)
        lua.lua_setglobal(Ls, S("print"))
        seal = S("io = nil; dofile = nil; loadfile = nil; require = nil; package = nil; if os then os.exit = nil; os.execute = nil; os.remove = nil; os.rename = nil; os.tmpname = nil; os.getenv = nil end")
        if la.luaL_loadbufferx(Ls, seal, seal.length, S("=seal"), None) == lua.LUA_OK:
            lua.lua_pcall(Ls, 0, 0, 0)
        else:
            lua.lua_settop(Ls, 0)
        return Ls
    sqlP = None
    pyP = None
    def loadScript(src):
        def _cbvkio_287(res, rej):
            sc = document.createElement("script")
            sc.src = src
            sc.onload = res
            def _cbvkio_288():
                sc.remove()
                rej(new Error(("Could not load " + src) + " (are you online?)"))
            sc.onerror = _cbvkio_288
            document.head.appendChild(sc)
        return new Promise(_cbvkio_287)
    def loadSQL():
        if not sqlP:
            def _cbvkio_289():
                def _cbvkio_290(f):
                    return SQLJS + f
                return window.initSqlJs({"locateFile": _cbvkio_290})
            def _cbvkio_291(e):
                sqlP = None
                raise e
            sqlP = (Promise.resolve() if window.initSqlJs else loadScript(SQLJS + "sql-wasm.js")).then(_cbvkio_289).catch(_cbvkio_291)
        return sqlP
    PY_GUARD = "import sys, importlib.abc\\nclass _BitLangGuard(importlib.abc.MetaPathFinder):\\n    def find_spec(self, name, path=None, target=None):\\n        if name.split(\".\")[0] in (\"js\", \"pyodide_js\") or name == \"pyodide.code\":\\n            raise ImportError(\"BitLang programs cannot use the page (\" + name + \")\")\\n        return None\\nsys.meta_path.insert(0, _BitLangGuard())\\nfor _m in (\"js\", \"pyodide_js\", \"pyodide.code\"):\\n    sys.modules.pop(_m, None)\\ndel _BitLangGuard\\n"
    def loadPy(pkgs):
        if not pyP:
            def _cbvkio_292():
                return window.loadPyodide({"indexURL": PYODIDE})
            def _cbvkio_293(py):
                py.runPython(PY_GUARD.replace(regex("\\\\n", "g"), "\n"))
                return py
            def _cbvkio_294(e):
                pyP = None
                raise e
            pyP = (Promise.resolve() if window.loadPyodide else loadScript(PYODIDE + "pyodide.js")).then(_cbvkio_292).then(_cbvkio_293).catch(_cbvkio_294)
        def _cbvkio_295(py):
            def _cbvkio_296(n):
                return regex("^[A-Za-z0-9_.-]+$", "").test(n)
            want = pkgs.filter(_cbvkio_296)
            def _cbvkio_297():
                return py
            return py.loadPackage(want).then(_cbvkio_297) if want.length else py
        return pyP.then(_cbvkio_295)
    def hashOf(t):
        h = 5381
        cfor let i = 0; i < t.length; i += 1:
            h = (((h << 5) + h) + t.charCodeAt(i)) | 0
        js(r"""return (h >>> 0).toString(36) + t.length;""")
    def dialog(html, onReady):
        def _cbvkio_298(resolve):
            back = document.createElement("div")
            back.className = "bl-edit-back"
            back.innerHTML = ("<div class=\"bl-edit-dlg\" role=\"dialog\" style=\"max-width:520px\">" + html) + "</div>"
            document.body.appendChild(back)
            def _cbvkio_299(v):
                back.remove()
                resolve(v)
            done = _cbvkio_299
            if onReady:
                onReady(back, done)
            def _cbvkio_300(e):
                e.stopPropagation()
                if e.key == "Escape":
                    done(None)
            back.addEventListener("keydown", _cbvkio_300)
        return new Promise(_cbvkio_298)
    # Python can reach beyond the program, so the person is asked first (remembered for this exact program)
    def askTrust(kind, code):
        key = (("bitlang_trust:" + kind) + ":") + hashOf(code)
        try:
            if localStorage.getItem(key):
                return Promise.resolve(True)
        except Exception as e:
            pass
        msg = "This program uses <b>Python</b>. Python runs inside this page with much more freedom than BitLang itself, so only allow programs you trust (for example, one you wrote or read)."
        def _cbvkio_301(back, done):
            def _cbvkio_302(e):
                b = e.target.closest and e.target.closest("[data-a]")
                if not b:
                    return
                if b.getAttribute("data-a") == "yes":
                    if back.querySelector(".bl-trust-always").checked:
                        try:
                            localStorage.setItem(key, "1")
                        except Exception as er:
                            pass
                    done(True)
                else:
                    done(False)
            back.addEventListener("click", _cbvkio_302)
        return dialog(("<div class=\"bl-docs-head\"><b>Allow Python?</b></div><div class=\"bl-edit-body\"><p style=\"margin:0;line-height:1.5\">" + msg) + "</p><label style=\"display:flex;gap:8px;align-items:center;font-size:13px\"><input type=\"checkbox\" class=\"bl-trust-always\"> Always allow this exact program</label></div><div class=\"bl-edit-foot\"><span class=\"bl-sp\"></span><button type=\"button\" class=\"bl-btn bl-cancel\" data-a=\"no\">Cancel</button><button type=\"button\" class=\"bl-btn bl-run\" data-a=\"yes\">Allow</button></div>", _cbvkio_301)
    # loads what the program asked for with "use ..."; resolves to { python: {...}, sqlite: {...}, lua: {...} }
    def loadLibs(prog, code, libs, note):
        out = {}
        chain = Promise.resolve()
        def _cbvkio_303(l):
            def _cbvkio_304():
                if l.lib == "lua":
                    note("Loading Lua (Fengari)…")
                    def _cbvkio_305(fg):
                        lib = {"fg": fg, "out": None}
                        lib.L = newLua(fg, lib)
                        out.lua = lib
                    return loadLua().then(_cbvkio_305)
                if l.lib == "sqlite":
                    note("Loading SQLite…")
                    def _cbvkio_306(SQL):
                        out.sqlite = {"SQL": SQL, "db": new SQL.Database()}
                    return loadSQL().then(_cbvkio_306)
                if l.lib == "python":
                    def _cbvkio_307(ok):
                        if not ok:
                            raise new Error("Python was not allowed, so the program did not start")
                        note("Loading Python… (about 10 MB the first time)")
                        def _cbvkio_308(py):
                            out.python = {"py": py, "ns": py.globals.get("dict")()}
                        return loadPy(l.pkgs).then(_cbvkio_308)
                    return askTrust("python", code).then(_cbvkio_307)
            chain = chain.then(_cbvkio_304)
        libs.forEach(_cbvkio_303)
        def _cbvkio_309():
            return out
        return chain.then(_cbvkio_309)
    current = None
    # the program that has taken over the document
    def play(prog):
        BitLang.lastChange = performance.now()
        # (the page rearranges itself now: other parts of the page leave it alone for a moment)
        if current and (current != prog):
            stop(current, True, "another program was started")
        stop(prog, True)
        ta = prog.querySelector(".bl-code")
        cont = prog.closest("#wysiwyg-canvas, #wysiwyg-page, .page-paper, [data-bl-host]") or document.body
        # The document itself becomes the program until it stops: the real content is set aside
        # (same nodes, nothing copied) and comes straight back afterwards!
        over = document.createElement("div")
        over.className = "bl-view"
        over.setAttribute("contenteditable", "false")
        # (while a program plays, the page cannot be edited: only textbox() and counter() take typing)
        over.innerHTML = "<button type=\"button\" class=\"bl-over-stop\" title=\"Stop (Esc)\">■ Stop</button><div class=\"bl-out\" aria-live=\"polite\"></div>"
        # (A program that stops right away never takes the page over at all: the page is only set aside once the program is
        # really staying, so a quick run cannot flash, scroll the page back to the top or lose the cursor!)
        frag = document.createDocumentFragment()
        over.classList.add("bl-pre")
        over.style.cssText = "position:absolute;left:0;right:0;top:0;visibility:hidden;pointer-events:none"
        cont.appendChild(over)
        prevEdit = cont.getAttribute("contenteditable")
        swapped = False
        def _cbvkio_310():
            if swapped or (not over.isConnected):
                return
            swapped = True
            over.style.cssText = ""
            over.classList.remove("bl-pre")
            def _cbvkio_311(n):
                if n != over:
                    frag.appendChild(n)
            [].slice.call(cont.childNodes).forEach(_cbvkio_311)
            if prevEdit is not null:
                cont.setAttribute("contenteditable", "false")
            try:
                over.scrollIntoView({"block": "nearest"})
            except Exception as e:
                pass
        swap = _cbvkio_310
        # Anything that saves the page by reading its HTML gets the REAL content (never the program's view), so a reload can never save the view into the note
        js(r"""const liveViews = BitLang.__views || (BitLang.__views = new WeakSet());""")
        declare liveViews
        liveViews.add(over)
        over.__prog = prog
        patched = False
        if cont != document.body:
            try:
                def _cbvkio_312():
                    d = document.createElement("div")
                    def _cbvkio_313(n):
                        if n != over:
                            d.appendChild(n.cloneNode(True))
                    [].forEach.call(frag.childNodes if swapped else cont.childNodes, _cbvkio_313)
                    def _cbvkio_314(x):
                        x.classList.remove("bl-playing")
                    [].forEach.call(d.querySelectorAll(".bl-playing"), _cbvkio_314)
                    return d.innerHTML
                def _cbvkio_315(v):
                    stop(prog, True, "the page replaced its own content")
                    cont.innerHTML = v
                Object.defineProperty(cont, "innerHTML", {"configurable": True, "get": _cbvkio_312, "set": _cbvkio_315})
                patched = True
            except Exception as e:
                pass
        def _cbvkio_316():
            stop(prog, True, "the page was closing or reloading")
        onHide = _cbvkio_316
        window.addEventListener("pagehide", onHide)
        window.addEventListener("beforeunload", onHide)
        noSave = None
        if (typeof(window.autoSaveCanvasContent)) == "function":
            def _cbvkio_317():
                pass
            noSave = _cbvkio_317
            window.savedAutoSave = window.autoSaveCanvasContent
            window.autoSaveCanvasContent = noSave
        # (the playing view is never saved into the note)
        out = over.querySelector(".bl-out")
        st = {"raf": 0, "keys": {}, "mouse": {"x": 0, "y": 0, "down": False}, "rt": None, "off": [], "t0": performance.now(), "over": over, "cont": cont, "frag": frag, "noSave": noSave, "prevEdit": prevEdit, "dead": False, "patched": patched, "onHide": onHide}
        # If the page gets reset behind the program's back (another note opens, the page redraws...), the program stops by itself, so nobody is ever trapped in it!
        def _cbvkio_318():
            return ((not over.isConnected) or (over.parentNode != cont)) or (not cont.isConnected)
        gone = _cbvkio_318
        def _cbvkio_319():
            return "the page area was removed" if (not cont.isConnected) else ("the program view was removed from the page" if (not over.isConnected) else "the program view was moved out of the page area")
        goneWhy = _cbvkio_319
        mo = None
        try:
            def _cbvkio_320():
                if (live.get(prog) == st) and gone():
                    stop(prog, True, goneWhy())
            mo = new MutationObserver(_cbvkio_320)
            mo.observe(cont, {"childList": True})
        except Exception as e:
            pass
        def _cbvkio_321():
            if live.get(prog) != st:
                clearInterval(watch)
                return
            if gone():
                stop(prog, True, goneWhy())
        watch = setInterval(_cbvkio_321, 400)
        def _cbvkio_322():
            clearInterval(watch)
            if mo:
                mo.disconnect()
        st.off.push(_cbvkio_322)
        live.set(prog, st)
        current = prog
        def _cbvkio_323():
            if (live.get(prog) == st) and (not st.dead):
                swap()
        swapTimer = setTimeout(_cbvkio_323, 90)
        # (programs that wait or run longer than a moment take the page over after 90 ms)
        def _cbvkio_324():
            clearTimeout(swapTimer)
        st.off.push(_cbvkio_324)
        prog.classList.add("bl-playing")
        lines = {}
        def _cbvkio_325(n):
            if not lines[n]:
                const d = document.createElement("div")
                d.className = "bl-line"
                d.setAttribute("data-line", n)
                def _cbvkio_326(c):
                    return parseFloat(c.getAttribute("data-line")) > parseFloat(n)
                const after = [].find.call(out.children, _cbvkio_326)
                out.insertBefore(d, after or None)
                lines[n] = d
            return lines[n]
        lineEl = _cbvkio_325
        # numbered lines: line="N" takes over line N; with no line, each statement gets the next free number (and keeps it)
        autoNext = 1
        autoMap = {}
        def _cbvkio_327(ln, srcLine):
            if (ln is not null) and (ln != undefined):
                const n = parseFloat(ln)
                if (not isNaN(n)) and (n >= autoNext):
                    autoNext = Math.floor(n) + 1
                return String(ln)
            if autoMap[srcLine] == undefined:
                js(r"""autoMap[srcLine] = autoNext++;""")
            return String(autoMap[srcLine])
        resolveLine = _cbvkio_327
        def _cbvkio_328():
            st.dead = True
            cancelAnimationFrame(st.raf)
        halt = _cbvkio_328
        def _cbvkio_329(err):
            l = lineEl("error")
            l.className = "bl-line bl-error"
            swap()
            # (an error has to be seen)
            l.textContent = ((((("BBML line " + (err.line - BB_LINE)) if (err.line > BB_LINE) else ("Line " + err.line)) + ": ") if err.line else "") if (err instanceof BitError) else "Oops: ") + ((err and err.message) or err)
            halt()
        showError = _cbvkio_329
        def _cbvkio_330(name, text):
            blob = new Blob([text], {"type": "text/plain;charset=utf-8"})
            url = URL.createObjectURL(blob)
            a = document.createElement("a")
            a.href = url
            a.download = name
            a.style.display = "none"
            document.body.appendChild(a)
            a.click()
            def _cbvkio_331():
                a.remove()
                URL.revokeObjectURL(url)
            setTimeout(_cbvkio_331, 1000)
        def _cbvkio_332(cb, accept):
            inp = document.createElement("input")
            inp.type = "file"
            inp.accept = accept
            inp.style.display = "none"
            def _cbvkio_333():
                f = inp.files and inp.files[0]
                inp.remove()
                if (not f) or (live.get(prog) != st):
                    return
                if f.size > 1000000:
                    showError(new BitError("That file is too big to import (1 MB at most)!", 0))
                    return
                fr = new FileReader()
                def _cbvkio_334():
                    if live.get(prog) != st:
                        return
                    st.rt.go(cb, [f.name, String(fr.result)].slice(0, cb.def.params.length if (cb instanceof BitFn) else 2), "import", run)
                fr.onload = _cbvkio_334
                def _cbvkio_335():
                    showError(new BitError("I could not read that file!", 0))
                fr.onerror = _cbvkio_335
                fr.readAsText(f)
            inp.addEventListener("change", _cbvkio_333)
            document.body.appendChild(inp)
            inp.click()
        def _cbvkio_336():
            # inkc(): every drawing goes; a line that only held a drawing goes too (ink() can draw it again later)
            def _cbvkio_337(n):
                el = lines[n]
                inks = el.querySelectorAll("svg.an-ink-layer")
                if not inks.length:
                    return
                def _cbvkio_338(k):
                    k.remove()
                [].forEach.call(inks, _cbvkio_338)
                if (not el.textContent.trim()) and (not el.querySelector("img, button, input, svg, video, canvas, iframe")):
                    el.remove()
                    del lines[n]
            Object.keys(lines).forEach(_cbvkio_337)
        def _cbvkio_339(s):
            js(r"""const d = lineEl(String(autoNext++));""")
            declare d
            d.className = "bl-line bl-print"
            d.textContent = s
        def _cbvkio_340(html, ln, rt, srcLine):
            ln = resolveLine(ln, srcLine)
            el = lineEl(ln)
            def _cbvkio_341():
                cfor let n = 0; n < 8; n += 1:
                    const before = html
                    # annotate skills turn into highlight marks right away (their text can hold buttons, boxes or songs too)!
                    def _cbvkio_342(m, i):
                        sk = rt.skills[+i]
                        return ((((("<mark class=\"an-hl an-hl-" + sk.color) + ("" if (sk.style == "hl") else (" an-s-" + sk.style))) + "\">") + sk.content) + "</mark>") if (sk and (sk.skill == "annotate")) else m
                    html = html.replace(regex("⁣skill:(\\d+)⁣", "g"), _cbvkio_342)
                    def _cbvkio_343(m, i):
                        b = rt.btns[+i]
                        return (((((((("<button type=\"button\" class=\"bl-ubtn" + (" bl-hv" if ((b.hover is not null) and (b.hover != undefined)) else "")) + "\" data-bl-btn=\"") + i) + "\"") + (((" style=\"--bl-hvt: " + b.tr) + "s;\"") if ((((b.hover is not null) and (b.hover != undefined)) and (b.tr is not null)) and (b.tr != undefined)) else "")) + ">") + ((((("<span class=\"bl-hv-a\">" + b.content) + "</span><span class=\"bl-hv-b\">") + b.hover) + "</span>") if ((b.hover is not null) and (b.hover != undefined)) else b.content)) + "</button>") if b else ""
                    html = html.replace(regex("⁣btn:(\\d+)⁣", "g"), _cbvkio_343)
                    def _cbvkio_344(m, i):
                        en = rt.inputs[+i]
                        if not en:
                            return ""
                        num2 = en.kind == "number"
                        return ((((((("<span class=\"bl-tb" + (" bl-ct" if num2 else "")) + "\"><span class=\"bl-ph\" aria-hidden=\"true\">") + en.placeholder) + "</span><input class=\"bl-in\" data-bl-in=\"") + i) + "\" type=\"text\"") + (" inputmode=\"decimal\"" if num2 else "")) + " autocomplete=\"off\" spellcheck=\"false\"></span>"
                    html = html.replace(regex("⁣input:(\\d+)⁣", "g"), _cbvkio_344)
                    if html == before:
                        break
            expandAll = _cbvkio_341
            expandAll()
            # inputs: keep what is typed; show a value the program changed; remember focus when a line is redrawn
            def _cbvkio_345(focusIdx, selS, selE):
                def _cbvkio_346(inp):
                    en = rt.inputs[+inp.getAttribute("data-bl-in")]
                    if not en:
                        return
                    let shown
                    if en.sc:
                        const cur = en.sc.vars[en.name]
                        if (cur == en.last) and ((typeof(en.raw)) == "string"):
                            shown = en.raw
                        else:
                            # (nothing in the program changed it: keep what was typed)
                            shown = "" if ((cur is null) or (cur == undefined)) else String(cur)
                            en.raw = shown
                            en.last = cur
                    else:
                        shown = en.raw if ((typeof(en.raw)) == "string") else en.value
                    fresh = inp.getAttribute("data-bl-init") is null
                    if (inp.value != shown) and (fresh or (document.activeElement != inp)):
                        inp.value = shown
                    inp.setAttribute("data-bl-init", "1")
                    wrap = inp.parentNode
                    if wrap and wrap.classList:
                        wrap.classList.toggle("bl-empty", inp.value == "")
                [].forEach.call(el.querySelectorAll("input[data-bl-in]"), _cbvkio_346)
                if focusIdx is not null:
                    const again = el.querySelector(("input[data-bl-in=\"" + focusIdx) + "\"]")
                    if again:
                        again.focus()
                        try:
                            again.setSelectionRange(selS, selE)
                        except Exception as e:
                            pass
            syncInputs = _cbvkio_345
            if el._bl == html:
                syncInputs(None)
                return
            # (same picture: leave it alone so buttons keep working)
            ae = document.activeElement
            hadFocus = ae if (((ae and ae.getAttribute) and el.contains(ae)) and (ae.getAttribute("data-bl-in") is not null)) else None
            fIdx = hadFocus.getAttribute("data-bl-in") if hadFocus else None
            fS = hadFocus.selectionStart if hadFocus else 0
            fE = hadFocus.selectionEnd if hadFocus else 0
            el._bl = html
            tokens = html.match(regex("⁣skill:\\d+⁣", "g")) or []
            shown = html
            def _cbvkio_347(tk):
                shown = shown.replace(tk, "<span class=\"bl-skill-wait\">…</span>")
            tokens.forEach(_cbvkio_347)
            el.innerHTML = richText(shown)
            syncInputs(fIdx, fS, fE)
            def _cbvkio_348(tk):
                sk = rt.skills[+regex("\\d+", "").exec(tk)[0]]
                hook = BitLang.host and BitLang.host.skill
                def _cbvkio_349(h):
                    html = html.replace(tk, h or "")
                    if (el._bl != undefined) and (lines[ln] == el):
                        el.innerHTML = richText(html)
                    try:
                        if BitLang.host and BitLang.host.afterSkill:
                            BitLang.host.afterSkill(el)
                    except Exception as e:
                        pass
                def _cbvkio_350(e):
                    html = html.replace(tk, ("<span class=\"bl-error\">(" + esc((e and e.message) or "skill failed")) + ")</span>")
                    el.innerHTML = richText(html)
                Promise.resolve(hook(sk.skill, sk) if hook else (((("<span class=\"bl-skill-miss\">♪ <a href=\"" + esc(sk.get)) + "\" target=\"_blank\" rel=\"noopener noreferrer\">") + esc(sk.label or "Open the song")) + "</a></span>")).then(_cbvkio_349).catch(_cbvkio_350)
            tokens.forEach(_cbvkio_348)
        host = {"keys": st.keys, "mouse": st.mouse, "t0": st.t0, "vars": loadVars(prog), "lsPrefix": ("bitlang_ls:" + (prog.getAttribute("data-bl-id") or "x")) + ":", "exportFile": _cbvkio_330, "importFile": _cbvkio_332, "clearInk": _cbvkio_336, "print": _cbvkio_339, "beep": beepNow, "renderRT": _cbvkio_340}
        def _cbvkio_351(fn):
            if st.dead:
                return
            try:
                fn()
            except Exception as err:
                showError(err)
            if st.rt and st.rt.stopped:
                stop(prog)
        run = _cbvkio_351
        def _cbvkio_352(e):
            if live.get(prog) != st:
                return
            k = KEYNAME(e)
            if k == "escape":
                e.preventDefault()
                stop(prog)
                return
            # (Esc always leaves, even from inside a textbox)
            if e.target.closest and e.target.closest("textarea, input, select"):
                return
            if regex("^(arrow|space)", "i").test(k) or (k == " "):
                e.preventDefault()
            st.keys[k] = True
            if st.rt:
                st.rt.go(st.rt.fns.onkey, [k], "onkey", run)
        kd = _cbvkio_352
        def _cbvkio_353(e):
            k = KEYNAME(e)
            st.keys[k] = False
            if st.rt:
                st.rt.go(st.rt.fns.onkeyup, [k], "onkeyup", run)
        ku = _cbvkio_353
        def _cbvkio_354(e):
            # BeepBox song chips in the document play and stop when clicked (Bitbook's player)!
            chip = e.target.closest and e.target.closest(".bb-chip")
            if chip:
                e.preventDefault()
                e.stopPropagation()
                if (typeof(window.bbToggleChip)) == "function":
                    window.bbToggleChip(chip)
                return
            b = e.target.closest and e.target.closest("[data-bl-btn]")
            if (not b) or (not st.rt):
                return
            o = st.rt.btns[+b.getAttribute("data-bl-btn")]
            if o:
                st.rt.go(o.fn, [], "button", run)
        bc = _cbvkio_354
        # typing into textbox() / counter(): the variable follows live, but only when the text really changed
        def _cbvkio_355(text):
            kdr = window.RadiiCollab and window.RadiiCollab.kdRender
            d = document.createElement("span")
            if kdr:
                try:
                    d.innerHTML = kdr(text)
                    return d.textContent
                except Exception as e:
                    pass
            return text.replace(regex("=[A-Za-z]=(.+?)=[A-Za-z]=", "g"), "$1").replace(regex("\\*\\*(.+?)\\*\\*", "g"), "$1").replace(regex("#[A-Za-z]#(.+?)#", "g"), "$1")
        plainKd = _cbvkio_355
        def _cbvkio_356(e, commit):
            inp = e.target
            if ((not inp.getAttribute) or (inp.getAttribute("data-bl-in") is null)) or (not st.rt):
                return
            en = st.rt.inputs[+inp.getAttribute("data-bl-in")]
            if not en:
                return
            raw = inp.value.replace(regex("\\u2063", "g"), "")
            let val
            if en.kind == "number":
                let t = raw.replace(regex("[^0-9.\\-]", "g"), "")
                t = ("-" if (t.charAt(0) == "-") else "") + t.replace(regex("-", "g"), "")
                const dot = t.indexOf(".")
                if dot != (-1):
                    t = t.slice(0, dot + 1) + t.slice(dot + 1).replace(regex("\\.", "g"), "")
                raw = t
                val = Number(t) if regex("\\d", "").test(t) else 0
                if commit:
                    if (en.min is not null) and (val < en.min):
                        val = en.min
                    if (en.max is not null) and (val > en.max):
                        val = en.max
                    if regex("\\d", "").test(t):
                        raw = String(val)
            else:
                val = plainKd(raw.slice(0, 2000))
            if inp.value != raw:
                inp.value = raw
            en.raw = raw
            if inp.parentNode and inp.parentNode.classList:
                inp.parentNode.classList.toggle("bl-empty", raw == "")
            if en.sc and (val != en.last):
                en.sc.vars[en.name] = val
                en.last = val
        onType = _cbvkio_356
        def _cbvkio_357(e):
            onType(e, False)
        out.addEventListener("input", _cbvkio_357)
        def _cbvkio_358(e):
            onType(e, True)
        out.addEventListener("change", _cbvkio_358)
        def _cbvkio_359(e):
            if (e.target.closest and e.target.closest(".bl-ct")) and e.target.select:
                def _cbvkio_360():
                    try:
                        e.target.select()
                    except Exception as err:
                        pass
                setTimeout(_cbvkio_360, 0)
        out.addEventListener("focusin", _cbvkio_359)
        # (a counter selects its number, so typing replaces it)
        document.addEventListener("keydown", kd, True)
        document.addEventListener("keyup", ku, True)
        out.addEventListener("click", bc)
        def _cbvkio_361():
            stop(prog)
        over.querySelector(".bl-over-stop").addEventListener("click", _cbvkio_361)
        def _cbvkio_362():
            document.removeEventListener("keydown", kd, True)
            document.removeEventListener("keyup", ku, True)
        st.off.push(_cbvkio_362)
        let rt
        try:
            rt = new Runtime(ta.value if ta else "", host)
            st.rt = rt
        except Exception as err:
            showError(err)
            return
        def _cbvkio_363():
            bbEl = prog.querySelector(".bl-bbml")
            if bbEl and bbEl.value.trim():
                # BBML: the page's starting lines, set up before onstart runs
                const comp = compileBBML(bbEl.value)
                rt.execBlock(parse(comp.code, {"lams": rt.lams}, comp.map), rt.globals)
            if rt.has("onclick"):
                fail(0, "onclick is gone: programs only change the document now (use btn to make something clickable)!")
        setup = _cbvkio_363
        def _cbvkio_364():
            if (live.get(prog) != st) or st.dead:
                return
            if rt.waits:
                # with wait(): the top level, then onstart, then the frames, each once the one before has finished waiting
                rt.savedNames = {}
                def _cbvkio_365():
                    run(setup)
                    if st.dead or (live.get(prog) != st):
                        return
                    if rt.has("onstart"):
                        rt.drive(rt.callFnG(rt.fns.onstart, [], {}, 0, "onstart"), frames, run)
                    else:
                        frames()
                rt.drive(rt.execBlockG(rt.ast, rt.globals), _cbvkio_365, run)
                return
            try:
                rt.start()
                setup()
                rt.call("onstart")
            except Exception as err:
                showError(err)
                return
            frames()
        begin = _cbvkio_364
        def _cbvkio_366():
            if (live.get(prog) != st) or st.dead:
                return
            if st.rt.stopped:
                stop(prog)
                return
            swap()
            # (the program is staying: now it takes the page over)
            if st.rt.has("onframe"):
                let last = performance.now()
                def _cbvkio_367(now):
                    if (live.get(prog) != st) or st.dead:
                        return
                    dt = Math.min(0.1, (now - last) / 1000)
                    last = now
                    st.rt.go(st.rt.fns.onframe, [dt], "onframe", run)
                    if (live.get(prog) == st) and (not st.dead):
                        st.raf = requestAnimationFrame(frame)
                const frame = _cbvkio_367
                st.raf = requestAnimationFrame(frame)
        frames = _cbvkio_366
        if rt.libs.length:
            def _cbvkio_368(t):
                l = lineEl("lib")
                l.className = "bl-line bl-print"
                l.textContent = t
            const note = _cbvkio_368
            def _cbvkio_369(got):
                if live.get(prog) != st:
                    return
                host.libs = got
                if lines.lib:
                    lines.lib.remove()
                    del lines.lib
                begin()
            def _cbvkio_370(e):
                if live.get(prog) == st:
                    showError(new BitError(String((e and e.message) or e) + "!", 0))
            loadLibs(prog, ta.value if ta else "", rt.libs, note).then(_cbvkio_369).catch(_cbvkio_370)
        else:
            begin()
    # When a program is stopped by the page (not by you) soon after it starts, say so and why: the reason also goes to the console
    def earlyNote(why, ms):
        try:
            console.warn(((("[BitLang] The program was stopped after " + Math.round(ms)) + " ms because ") + why) + "!", new Error().stack)
        except Exception as e:
            pass
        try:
            const n = document.createElement("div")
            n.className = "bl-whynote"
            n.setAttribute("role", "status")
            n.style.cssText = "position:fixed;left:50%;bottom:70px;transform:translateX(-50%);z-index:99999;background:#1c1c28;color:#fff;border:1px solid #f87171;border-radius:12px;padding:8px 14px;font:13px system-ui,sans-serif;max-width:90vw;box-shadow:0 6px 24px rgba(0,0,0,.4)"
            n.textContent = ((("The program was stopped after " + Math.round(ms)) + " ms because ") + why) + "!"
            document.body.appendChild(n)
            def _cbvkio_371():
                n.remove()
            setTimeout(_cbvkio_371, 9000)
        except Exception as e:
            pass
    def stop(prog, quiet, why):
        st = live.get(prog)
        BitLang.lastChange = performance.now()
        if (why and st) and ((performance.now() - st.t0) < 5000):
            earlyNote(why, performance.now() - st.t0)
        if not st:
            prog.classList.remove("bl-playing")
            return
        live.delete(prog)
        if current == prog:
            current = None
        cancelAnimationFrame(st.raf)
        def _cbvkio_372(f):
            f()
        st.off.forEach(_cbvkio_372)
        try:
            if ((st.over and window.bbOwner) and st.over.contains(window.bbOwner)) and ((typeof(window.bbStop)) == "function"):
                window.bbStop()
        except Exception as e:
            pass
        if st.patched:
            try:
                del st.cont.innerHTML
            except Exception as e:
                pass
        # (back to the normal innerHTML)
        window.removeEventListener("pagehide", st.onHide)
        window.removeEventListener("beforeunload", st.onHide)
        if st.over and (st.over.parentNode == st.cont):
            st.over.remove()
            st.cont.appendChild(st.frag)
        elif st.over and st.over.parentNode:
            st.over.remove()
        if ((st.prevEdit is not null) and (st.prevEdit != undefined)) and st.cont:
            st.cont.setAttribute("contenteditable", st.prevEdit)
        if st.noSave and (window.autoSaveCanvasContent == st.noSave):
            window.autoSaveCanvasContent = window.savedAutoSave
        prog.classList.remove("bl-playing")
        if st.rt:
            st.rt.halt()
            # (no more waiting lines)
            if (not quiet) and (not st.dead):
                try:
                    st.rt.call("onend")
                except Exception as e:
                    pass
            try:
                saveVars(prog, st.rt.saveVars())
            except Exception as e:
                pass
    # Tab + Enter that behave in a code box!
    def codeKeys(ta):
        def _cbvkio_373(e):
            e.stopPropagation()
            # A "tab" is 4 spaces of indentation: Tab, Backspace, Delete and the arrow keys treat it as ONE piece
            v = ta.value
            a = ta.selectionStart
            z = ta.selectionEnd
            lineStart = v.lastIndexOf("\n", a - 1) + 1
            indentEnd = lineStart + regex("^ *", "").exec(v.slice(lineStart))[0].length
            # end of this line's leading spaces
            def _cbvkio_374():
                ta.dispatchEvent(new Event("input", {"bubbles": True}))
            changed = _cbvkio_374
            def _cbvkio_375(pos):
                const col = pos - lineStart
                return pos - ((col % 4) or 4)
            prevStop = _cbvkio_375
            def _cbvkio_376(pos):
                const col = pos - lineStart
                return Math.min(indentEnd, pos + (4 - (col % 4)))
            nextStop = _cbvkio_376
            if (e.key == "Tab") and e.shiftKey:
                # Shift+Tab: one tab less on this line
                e.preventDefault()
                const cut = Math.min(4, indentEnd - lineStart) and (((indentEnd - lineStart) % 4) or 4)
                if cut:
                    ta.setRangeText("", lineStart, lineStart + cut, "preserve")
                    ta.setSelectionRange(Math.max(lineStart, a - cut), Math.max(lineStart, z - cut))
                    changed()
            elif e.key == "Tab":
                e.preventDefault()
                const col = a - lineStart
                ta.setRangeText("    ".slice(0, 4 - (col % 4)), a, z, "end")
                changed()
            elif ((((((e.key == "Backspace") and (a == z)) and (a > lineStart)) and (a <= indentEnd)) and (not e.altKey)) and (not e.metaKey)) and (not e.ctrlKey):
                e.preventDefault()
                ta.setRangeText("", prevStop(a), a, "end")
                changed()
            elif ((((((e.key == "Delete") and (a == z)) and (a >= lineStart)) and (a < indentEnd)) and (not e.altKey)) and (not e.metaKey)) and (not e.ctrlKey):
                e.preventDefault()
                ta.setRangeText("", a, nextStop(a), "start")
                changed()
            elif ((((e.key == "ArrowLeft") or (e.key == "ArrowRight")) and (not e.altKey)) and (not e.metaKey)) and (not e.ctrlKey):
                # the moving end of the selection (the caret) jumps a whole tab inside the indentation
                const back = ta.selectionDirection == "backward"
                const caret = (a if back else z) if e.shiftKey else (a if (e.key == "ArrowLeft") else z)
                if (not e.shiftKey) and (a != z):
                    return
                # (a plain arrow with a selection just collapses it, as usual)
                const cs = v.lastIndexOf("\n", caret - 1) + 1
                const ce = cs + regex("^ *", "").exec(v.slice(cs))[0].length
                let to = None
                if ((e.key == "ArrowLeft") and (caret > cs)) and (caret <= ce):
                    const col = caret - cs
                    to = caret - ((col % 4) or 4)
                if ((e.key == "ArrowRight") and (caret >= cs)) and (caret < ce):
                    const col = caret - cs
                    to = Math.min(ce, caret + (4 - (col % 4)))
                if to is null:
                    return
                e.preventDefault()
                if not e.shiftKey:
                    ta.setSelectionRange(to, to)
                else:
                    const anchor = z if back else a
                    ta.setSelectionRange(Math.min(anchor, to), Math.max(anchor, to), "backward" if (to < anchor) else "forward")
            elif e.key == "Enter":
                const s = ta.selectionStart
                const before = ta.value.slice(0, s)
                const ln = before.slice(before.lastIndexOf("\n") + 1)
                const ind = regex("^\\s*", "").exec(ln)[0] + ("    " if regex(":\\s*$", "").test(ln) else "")
                e.preventDefault()
                ta.setRangeText("\n" + ind, s, ta.selectionEnd, "end")
                ta.dispatchEvent(new Event("input", {"bubbles": True}))
                # (so the colored copy behind the box updates right away)
        ta.addEventListener("keydown", _cbvkio_373)
        def _cbvkio_377(ev):
            def _cbvkio_378(e):
                e.stopPropagation()
            ta.addEventListener(ev, _cbvkio_378)
        ["keyup", "keypress"].forEach(_cbvkio_377)
    CODE_THEMES = [["monokai", "Monokai"], ["poolside", "Poolside"], ["poolside-light", "Poolside Light"], ["dracula", "Dracula"], ["solarized", "Solarized Dark"], ["nord", "Nord"]]
    # ✏️ Draw: a blank page the size of the note (where the program will play), with Annotate's inks; Done hands back
    # the drawing as an @@ink="strokes='...'" line (nothing is drawn: nothing comes back)
    def openDraw(prog, done):
        if not window.AnnotateInk:
            return
        cont = prog.closest("#wysiwyg-canvas, #wysiwyg-page, .page-paper, [data-bl-host]") or document.body
        # (the program's page is the note inside its margins, so the blank page is exactly that size, and a stroke lands where you drew it)
        cs = getComputedStyle(cont)
        pad = lambda k: parseFloat(cs[k]) or 0
        w = Math.max(240, ((cont.clientWidth or 800) - pad("paddingLeft")) - pad("paddingRight"))
        h = Math.max(240, ((cont.clientHeight or 600) - pad("paddingTop")) - pad("paddingBottom"))
        back = document.createElement("div")
        back.className = "bl-draw-back"
        back.innerHTML = (((("<div class=\"bl-draw-head\"><b>✏️ Draw</b><span>A blank page the size of your note’s page! Draw with the inks below, then press <b>Done</b> to put the drawing into your code!</span></div>" + "<div class=\"bl-draw-page\" style=\"width:") + w) + "px;height:") + h) + "px\"></div>"
        document.body.appendChild(back)
        page = back.querySelector(".bl-draw-page")
        def _cbvkio_379():
            layer = page.querySelector("svg.an-ink-layer")
            list = window.AnnotateInk.strokesOf(layer) if layer else []
            back.remove()
            if list.length:
                def _cbvkio_380(k):
                    return (((((k.t + ":") + k.c) + ":") + k.w) + ":") + k.d
                done(("@@ink=\"strokes='" + list.map(_cbvkio_380).join("|")) + "'\"")
        window.AnnotateInk.start(page, {"onStop": _cbvkio_379})
    # The ✎ editor: name + code!
    def openEditor(prog):
        stop(prog, True)
        ta = prog.querySelector(".bl-code")
        back = document.createElement("div")
        back.className = "bl-edit-back"
        back.innerHTML = ("<div class=\"bl-edit-dlg\" role=\"dialog\" aria-label=\"Edit program\"><div class=\"bl-docs-head\"><b>Edit program</b><button type=\"button\" class=\"bl-docs-x\" title=\"Close\">✕</button></div>" + "<div class=\"bl-edit-body\"><label class=\"bl-edit-lbl\">Name<input class=\"bl-edit-name\" type=\"text\" maxlength=\"40\" spellcheck=\"false\"></label><div class=\"bl-edit-lbl\">Code<span class=\"bl-seg\" role=\"tablist\" aria-label=\"Code language\"><button type=\"button\" class=\"bl-seg-b on\" data-mode=\"bitlang\" role=\"tab\" aria-selected=\"true\">BitLang</button><button type=\"button\" class=\"bl-seg-b\" data-mode=\"bbml\" role=\"tab\" aria-selected=\"false\">BBML</button></span><span class=\"bl-edit-wrap\"><pre class=\"bl-hl\" aria-hidden=\"true\"></pre><textarea class=\"bl-edit-code\" spellcheck=\"false\" autocomplete=\"off\" autocapitalize=\"off\"></textarea></span><span class=\"bl-seg-note\" hidden>BBML sets up the page before <b>onstart</b> runs: <code>&lt;line&gt;</code>, <code>&lt;btn do=\"fn\"&gt;</code>, <code>&lt;textbox var=\"x\"&gt;</code>, <code>{expressions}</code>… (see the Guide)</span></div></div>") + "<div class=\"bl-edit-foot\"><button type=\"button\" class=\"bl-btn bl-docs\" data-a=\"docs\" title=\"BitLang guide\">? Guide</button><button type=\"button\" class=\"bl-btn bl-draw\" data-a=\"draw\" title=\"Draw on a blank page the size of this note: Done puts the drawing into your code\">✏️ Draw</button><span class=\"bl-sp\"></span><label class=\"bl-theme\">Theme <select class=\"bl-theme-sel\" aria-label=\"Code theme\"></select></label><button type=\"button\" class=\"bl-btn bl-cancel\" data-a=\"cancel\">Cancel</button><button type=\"button\" class=\"bl-btn\" data-a=\"save\">Save</button><button type=\"button\" class=\"bl-btn bl-run\" data-a=\"play\">Save &amp; ▶ Play</button></div></div>"
        document.body.appendChild(back)
        # (✏️ Draw needs Annotate's inks: pages without them get no Draw button)
        if not window.AnnotateInk:
            const db = back.querySelector(".bl-draw")
            if db:
                db.remove()
        name = back.querySelector(".bl-edit-name")
        code = back.querySelector(".bl-edit-code")
        name.value = prog.getAttribute("data-bl-title") or "Program"
        code.value = ta.value if ta else ""
        codeKeys(code)
        bbTa = prog.querySelector(".bl-bbml")
        bufs = {"bitlang": code.value, "bbml": bbTa.value if bbTa else ""}
        mode = "bitlang"
        hlEl = back.querySelector(".bl-hl")
        # the code theme (Monokai, Poolside, Poolside Light): the same choice Writeout's Source mode uses
        def _cbvkio_381():
            sel = back.querySelector(".bl-theme-sel")
            if not sel:
                return
            def _cbvkio_382(t):
                return ((((("<option value=\"" + t[0]) + "\"") + (" selected" if (codeTheme() == t[0]) else "")) + ">") + t[1]) + "</option>"
            sel.innerHTML = CODE_THEMES.map(_cbvkio_382).join("")
            def _cbvkio_383():
                setCodeTheme(sel.value)
            sel.addEventListener("change", _cbvkio_383)
        _cbvkio_381()
        def _cbvkio_384():
            hlEl.innerHTML = (highlightBBML(code.value) if (mode == "bbml") else highlight(code.value)) + "\n"
            hlEl.scrollTop = code.scrollTop
            hlEl.scrollLeft = code.scrollLeft
        paint = _cbvkio_384
        def _cbvkio_385(b):
            def _cbvkio_386():
                to = b.getAttribute("data-mode")
                if to == mode:
                    return
                bufs[mode] = code.value
                mode = to
                code.value = bufs[mode]
                def _cbvkio_387(x):
                    on = x == b
                    x.classList.toggle("on", on)
                    x.setAttribute("aria-selected", "true" if on else "false")
                back.querySelectorAll(".bl-seg-b").forEach(_cbvkio_387)
                back.querySelector(".bl-seg-note").hidden = mode != "bbml"
                code.setAttribute("aria-label", "BBML markup" if (mode == "bbml") else "BitLang code")
                code.focus()
                code.setSelectionRange(0, 0)
                code.scrollTop = 0
                code.scrollLeft = 0
                paint()
            b.addEventListener("click", _cbvkio_386)
        back.querySelectorAll(".bl-seg-b").forEach(_cbvkio_385)
        code.addEventListener("input", paint)
        def _cbvkio_388():
            hlEl.scrollTop = code.scrollTop
            hlEl.scrollLeft = code.scrollLeft
        code.addEventListener("scroll", _cbvkio_388)
        paint()
        def _cbvkio_389(e):
            e.stopPropagation()
        name.addEventListener("keydown", _cbvkio_389)
        def _cbvkio_390():
            back.remove()
            document.removeEventListener("keydown", onKey, True)
        close = _cbvkio_390
        def _cbvkio_391(e):
            if e.key == "Escape":
                e.preventDefault()
                e.stopPropagation()
                close()
        onKey = _cbvkio_391
        document.addEventListener("keydown", onKey, True)
        def _cbvkio_392():
            t = (name.value or "Program").trim().slice(0, 40) or "Program"
            prog.setAttribute("data-bl-title", t)
            tx = prog.querySelector(".bl-chip-text")
            if tx:
                tx.textContent = t
            bufs[mode] = code.value
            bbBox = prog.querySelector(".bl-bbml")
            if (not bbBox) and bufs.bbml:
                bbBox = document.createElement("textarea")
                bbBox.className = "bl-bbml"
                bbBox.hidden = True
                bbBox.setAttribute("spellcheck", "false")
                prog.appendChild(bbBox)
            # (HTML drops the first newline inside a <textarea>, so the saved copy gets one extra in front)
            if bbBox:
                bbBox.textContent = "\n" + bufs.bbml
                bbBox.value = bufs.bbml
            if ta:
                ta.textContent = "\n" + bufs.bitlang
                ta.value = bufs.bitlang
                ta.dispatchEvent(new Event("input", {"bubbles": True}))
        save = _cbvkio_392
        def _cbvkio_393(e):
            if e.target == back:
                close()
        back.addEventListener("mousedown", _cbvkio_393)
        back.querySelector(".bl-docs-x").addEventListener("click", close)
        def _cbvkio_394(e):
            a = e.target.closest and e.target.closest("[data-a]")
            if not a:
                return
            act = a.getAttribute("data-a")
            if act == "docs":
                openDocs()
            elif act == "draw":
                def _cbvkio_395(line):
                    # the drawing goes in at the caret, on a line of its own
                    # (with the same indent as the line the caret is on, so a drawing made inside onstart() stays in it)
                    at = code.selectionStart
                    before = code.value.slice(0, at)
                    cur = before.slice(before.lastIndexOf("\n") + 1)
                    prev = before.split("\n").reverse().find(lambda ln: ln.trim()) or ""
                    ind = regex("^\\s*", "").exec(cur if cur.trim() else prev)[0] + ("    " if ((not cur.trim()) and regex(":\\s*$", "").test(prev)) else "")
                    text = ((("\n" if cur.trim() else "") + ind) + line) + "\n"
                    code.focus()
                    code.setRangeText(text, at, code.selectionEnd, "end")
                    code.dispatchEvent(new Event("input", {"bubbles": True}))
                openDraw(prog, _cbvkio_395)
            elif act == "cancel":
                close()
            elif act == "save":
                save()
                close()
            elif act == "play":
                save()
                close()
                play(prog)
        back.addEventListener("click", _cbvkio_394)
        def _cbvkio_396():
            code.focus()
            code.setSelectionRange(0, 0)
            code.scrollTop = 0
            paint()
        setTimeout(_cbvkio_396, 0)
    wired = new WeakSet()
    def hydrate(root):
        scope = root or document
        # a program view that is saved inside a note but not running (left by an older version, or a crash) is just clutter: remove it
        def _cbvkio_397(v):
            if not ((((BitLang.__views and BitLang.__views.has(v)) and v.isConnected) and v.querySelector(".bl-over-stop")) and live.get(v.__prog)):
                v.remove()
        [].forEach.call(scope.querySelectorAll(".bl-view"), _cbvkio_397)
        # programs saved by the first version (a big block) become chips!
        def _cbvkio_398(h):
            old = h.closest(".bl-prog")
            oc = old.querySelector(".bl-code")
            t = document.createElement("div")
            t.innerHTML = blockHTML(oc.value if oc else "", old.getAttribute("data-bl-id"))
            old.replaceWith(t.firstElementChild)
        scope.querySelectorAll(".bl-prog .bl-head").forEach(_cbvkio_398)
        def _cbvkio_399(prog):
            if wired.has(prog):
                return
            wired.add(prog)
            # (tracked here, never in the note's saved HTML)
            if not prog.getAttribute("data-bl-id"):
                prog.setAttribute("data-bl-id", newId())
            ta = prog.querySelector(".bl-code")
            if ta:
                def _cbvkio_400():
                    v = ta.value
                    ta.textContent = "\n" + v
                    ta.value = v
                ta.addEventListener("input", _cbvkio_400)
            def _cbvkio_401(e):
                e.preventDefault()
                e.stopPropagation()
            prog.addEventListener("mousedown", _cbvkio_401)
            def _cbvkio_402(e):
                e.preventDefault()
                e.stopPropagation()
                if e.target.closest and e.target.closest(".bl-chip-edit"):
                    openEditor(prog)
                elif live.get(prog):
                    stop(prog)
                else:
                    play(prog)
            prog.addEventListener("click", _cbvkio_402)
        scope.querySelectorAll(".bl-prog").forEach(_cbvkio_399)
    # ================= Guide =================
    DOCS = "\n<h1>BitLang</h1>\n<p>BitLang is a tiny language for making little programs and games inside Bitbook notes (and Omicron pages). Add a <b>Programs</b> skill to a note and it becomes a chip, just like a BeepBox song: press <b>✎</b> on the chip to edit the code, and click the chip to play! While a program plays it <b>takes over the whole document</b> (text, buttons and songs), and the <b>■ Stop</b> button at the top-right (or Esc) brings your document back. Bitbook is the editor; the same chip also plays in Omicron.</p>\n\n<h2>Your first program</h2>\n<pre>fn onstart():\n    renderRT(\"=Y=Hello=Y= from **BitLang**!\", line=\"1\")</pre>\n<p><code>fn onstart():</code> runs once when the program starts. Indentation (4 spaces) shows what belongs to a function, an <code>if</code> or a loop, like in Python.</p>\n\n<h2>Variables</h2>\n<pre>var best = 0              # saved between plays (great for high scores!)\nvar temp score = 0        # temporary: starts fresh every play\nscore = score + 1\nscore += 1\nvar name = \"Ava\"\nvar pos = {x: 10, y: 20} # a map\nvar items = [1, 2, 3]    # a list</pre>\n<ul><li><code>var</code> keeps its value after you stop, and comes back next time you play.</li><li><code>var temp</code> is reset on every play.</li><li>Values: numbers, <code>\"text\"</code>, <code>true</code>/<code>false</code>, <code>null</code>, lists <code>[ ]</code>, maps <code>{ }</code>.</li><li>A bare link is text: <code>var song = https://example.com/#abc</code></li><li>Comments start with <code>#</code>.</li></ul>\n\n<h2>Functions and events</h2>\n<pre>fn add(a, b=1):\n    return a + b\n\nfn onstart():     # once, when the program starts\nfn onframe(dt):   # about 60 times a second while it plays; dt = seconds since the last frame\nfn onkey(k):      # a key goes down (\"a\", \"arrowleft\", \"space\"...)\nfn onkeyup(k):    # a key goes up\nfn onend():       # when the program stops</pre>\n<p>In the code editor, <b>Tab</b> indents to the next step of 4 spaces, <b>Shift+Tab</b> takes one step away, and inside the indentation <b>Backspace</b>, <b>Delete</b> and the <b>arrow keys</b> treat each 4 spaces as one tab.</p>\n<p>Call a function with <code>add(2, 3)</code> or by name: <code>add(2, b=5)</code>.</p>\n\n<p><code>onframe</code> only changes the document (<code>renderRT</code>, <code>print</code>, buttons...). Rewriting the same text is free, so a clock or a counter can update every frame:</p>\n<pre>var temp t = 0\n\nfn onframe(dt):\n    t += dt\n    renderRT(\"Seconds: **\" + floor(t) + \"**\", line=\"1\")</pre>\n\n<h2>Choices and loops</h2>\n<pre>if score > 10:\n    print(\"Great!\")\nelif score > 5:\n    print(\"Nice\")\nelse:\n    print(\"Keep going\")\n\nwhile lives > 0:\n    lives -= 1\n\nfor i in range(5):        # 0, 1, 2, 3, 4\n    print(i)\nfor item in items:\n    print(item)\n# break  continue  pass  return</pre>\n<p>Operators: <code>+ - * / % **</code>, comparisons <code>== != &lt; &gt; &lt;= &gt;=</code>, <code>and or not</code>, and <code>in</code> (<code>3 in items</code>). Text + anything joins: <code>\"Score \" + score</code>.</p>\n\n<h2>Input and sound</h2>\n<table>\n<tr><td><code>key(\"ArrowLeft\")</code></td><td><code>true</code> while that key is held (<code>key(\"a\")</code>, <code>key(\"space\")</code>)</td></tr>\n<tr><td><code>beep(freq, ms)</code></td><td>A little square-wave beep</td></tr>\n<tr><td><code>remvar(name)</code></td><td>Removes a <code>var temp</code> variable (give its name, like <code>remvar(score)</code>). Using it afterwards is an error until you create it again with <code>var temp</code>. Saved <code>var</code> variables can't be removed!</td></tr>\n<tr><td><code>stop()</code></td><td>End the program</td></tr>\n<tr><td><code>time()</code></td><td>Seconds since you pressed Play</td></tr>\n</table>\n\n<h2>Text output</h2>\n<table>\n<tr><td><code>print(a, b, ...)</code></td><td>Adds a line of plain text</td></tr>\n<tr><td><code>renderRT(html, line=\"1\")</code></td><td>Shows <b>rich text</b> on a numbered line. <code>line=\"2\"</code> <b>takes over</b> line 2, replacing whatever was written there before (by <code>renderRT</code>, a quick command, or <code>print</code>). Leave <code>line</code> out and it adds the next free line instead (the same statement keeps its own line, so a loop or <code>onframe</code> updates it in place). It understands HTML and Keydown: <code>=Y=gel=Y=</code>, <code>**bold**</code>, <code>#C#chip#</code>… Where Poolside Keydown is loaded (Bitbook, Waterflow, Writeout, OpenDB), a part of the text can be written in it with <code>;;pk{ ... }</code>, like <code>renderRT(\"Score: ;;pk{ &lt;tip Nice!&gt; }\")</code> (use single quotes for any quotes inside).</td></tr>\n<tr><td><code>ink(\"gel:red:9:M10 10L80 40\")</code></td><td>Draws on the program's page with Bitbook's Annotate inks, over everything else. The easy way: press <b>✏️ Draw</b> in the editor, draw, and press <b>Done</b>: the drawing goes into your code as an <code>@@ink=\"strokes='...'\"</code> line, which runs just like <code>ink(...)</code>!</td></tr>\n<tr><td><code>wait(2)</code></td><td><b>Pauses</b> the program for that many seconds (<code>wait(0.5)</code> is half a second), then carries on with the next line! It works on a line of its own: at the top level, in <code>onstart</code>, buttons, keys, and functions of your own called on their own line. A <code>while true:</code> loop with a <code>wait</code> inside never runs out of time, and <b>Stop</b> ends the waiting.</td></tr>\n<tr><td><code>inkc()</code></td><td><b>Clears the ink</b>: every drawing made with <code>ink(...)</code> (or an <code>@@ink</code> line) leaves the page. Draw again any time with <code>ink(...)</code>!</td></tr>\n<tr><td><code>renderPT(text, line=\"1\")</code></td><td>Like <code>renderRT</code>, but <b>plain text</b>: no Keydown, no HTML, shown exactly as written (<code>**stars**</code> stay as stars). Same line rules: <code>line=N</code> takes over line N, no <code>line</code> adds the next free line, and inside another call or a <code>&amp;</code> row it just hands back its text.</td></tr>\n<tr><td><code>btn(function, contents)</code></td><td>A clickable button! The <b>function</b> runs when it is clicked; the <b>contents</b> can be anything <code>renderRT</code> understands. A button has <b>no style of its own</b>, so whatever you put inside becomes the button: a Keydown chip (<code>#C#Play#</code>), an Annotate highlight, an image, plain text… Show it with <code>renderRT(btn(restart, \"↻ Again\") + \"\", line=\"2\")</code>. You can mix buttons, text and skills in one line.</td></tr>\n</table>\n\n<h2>BBML: set up the page without renderRT</h2>\n<p>BBML is a little markup (it looks like HTML) for a program's <b>starting page</b>. In the ✎ editor, switch the <b>BitLang | BBML</b> button to write it. When the program plays, the BBML lines appear first (right after your top-level code), then <code>onstart</code> runs and keeps adding lines after them.</p>\n<pre class=\"bbml\">&lt;!-- comments look like this --&gt;\n&lt;line&gt;Welcome, **{name}**! Next year you are {age + 1}.&lt;/line&gt;\nA loose line of text becomes its own line too.\n&lt;row&gt;\n    &lt;btn do=\"start\"&gt;#G#Start#&lt;/btn&gt;\n    &lt;btn do=\"stop\"&gt;#R#Exit#&lt;/btn&gt;\n&lt;/row&gt;\n&lt;line&gt;Name: &lt;textbox var=\"name\"&gt;Your name&lt;/textbox&gt; Age: &lt;counter var=\"age\" min=\"0\" max=\"120\"/&gt;&lt;/line&gt;\n&lt;line n=\"9\"&gt;&lt;annotate type=\"bubble\" color=\"pink\"&gt;Line 9, in a bubble&lt;/annotate&gt;&lt;/line&gt;\n&lt;pt&gt;Plain text: **these stars stay**&lt;/pt&gt;</pre>\n<table>\n<tr><td><code>&lt;line&gt;…&lt;/line&gt;</code> <code>&lt;row&gt;</code></td><td>One line of rich text (Keydown works). <code>n=\"9\"</code> puts it on line 9. Everything inside, buttons included, sits on that one line.</td></tr>\n<tr><td><code>{expression}</code></td><td>Any BitLang expression, worked out when the page is set up: <code>{name}</code>, <code>{age + 1}</code>, <code>{upper(name)}</code>. Write <code>{</code> for a real brace and <code>&lt;</code> for a real &lt;.</td></tr>\n<tr><td><code>&lt;btn do=\"fn\"&gt;…&lt;/btn&gt;</code></td><td>A button that runs a function (or <code>stop</code>, or <code>do=\"lam(...)\"</code>). Its contents are what it looks like.</td></tr>\n<tr><td><code>&lt;textbox var=\"x\"&gt;hint&lt;/textbox&gt;</code></td><td>A textbox tied to a variable (<code>value=\"...\"</code> to start with text).</td></tr>\n<tr><td><code>&lt;counter var=\"x\" min=\"0\" max=\"9\"/&gt;</code></td><td>A number box tied to a variable.</td></tr>\n<tr><td><code>&lt;effect saturation=\"0\" blur=\"1\"&gt;…&lt;/effect&gt;</code></td><td>An effect around everything inside (saturation, brightness, contrast, grayscale, sepia, invert, hue, blur, opacity, tint=\"red\" with tintamount=\"0.5\", or filter=\"a CSS filter\").</td></tr>\n<tr><td><code>&lt;annotate type=\"box\" color=\"3\"&gt;…&lt;/annotate&gt;</code></td><td>An Annotate highlight (any type, color by number or name).</td></tr>\n<tr><td><code>&lt;beepbox src=\"link\" label=\"Song\"/&gt;</code></td><td>A BeepBox song chip.</td></tr>\n<tr><td><code>&lt;pt&gt;…&lt;/pt&gt;</code></td><td>Plain text (no Keydown).</td></tr>\n<tr><td><code>&lt;b&gt;</code> <code>&lt;i&gt;</code> <code>&lt;br&gt;</code>…</td><td>Any other tag is passed through as HTML.</td></tr>\n</table>\n<p>Variables and functions come from your BitLang code, so declare them there (<code>var name = \"\"</code>, <code>fn start():</code>). Mistakes show as <b>BBML line N</b>. In the editor, BBML tag names are bright green, attribute names blue, values and text in quotes green, and <code>{expressions}</code> are colored like BitLang.</p>\n\n<h2>Lines: writing and overwriting</h2>\n<pre>fn onstart():\n    renderRT(\"first\")                  # no line: takes the next free line (1)\n    renderRT(\"second\")                 # line 2\n    renderRT(\"OVERRIDDEN\", line=1)     # line 1 now says OVERRIDDEN\n    annotate_bubble(\"quick commands count as lines too\")   # line 3\n    print(\"so does print\")                                  # line 4</pre>\n<p>Every piece of output sits on a numbered line, in order. <code>renderRT(\"text\", line=N)</code> always <b>replaces</b> line N, even when it has been written on already, so you can redraw one line (a score, a status) without touching the rest. Without <code>line</code>, a new line is added at the end.</p>\n\n<h2>Rows: several things on one line</h2>\n<p>End a line with <code>&amp;</code> and the next line joins it, so quick commands and buttons sit side by side. They can be stacked as long as you like:</p>\n<pre>fn onstart():\n    btn(submit, renderRT(\"#C#Submit#\")) &amp;\n    btn(stop, renderRT(\"#R#Exit#\")) &amp;\n    btn(go, renderRT(\"#G#Go#\"))\n\nfn submit():\n    renderRT(\"Submitted!\", line=9)\n\nfn go():\n    renderRT(\"Going!\", line=9)</pre>\n<p>The three buttons appear in one row (one output line). <code>&amp;</code> also works inside <code>renderRT(...)</code> to join text pieces, and the next component can be indented however you like. The last line of a row has no <code>&amp;</code>.</p>\n\n<h2>onhover: change what shows when the mouse is over it</h2>\n<p>Give <code>btn</code>, <code>renderRT</code> or <code>renderPT</code> an <b>onhover</b> and its contents are swapped for the new ones while the mouse is over it (it keeps the room for both, so nothing jumps around). The hover contents are <b>Keydown</b> too, like <code>renderRT(\"**Hi**\", onhover=\"=Y=Bye=Y=\")</code>, and can be a <code>renderRT(...)</code> result as well. Inside <code>renderPT</code> they stay plain text, no Keydown. The swap fades (add <code>transition=0</code> to make it instant), and the hover contents can hold <b>effects</b>, like <code>onhover=effect_size(\"Play\", 1.3)</code> to grow while the mouse is over it:</p>\n<pre>fn onstart():\n    renderRT(btn(go, \"#C#Play#\", onhover=\"#G#Let's go!#\"), line=\"1\")\n    renderRT(\"Move the mouse here\", onhover=\"**Hello!** =Y=Nice to meet you=Y=\", line=\"2\")\n    renderPT(\"Plain text\", onhover=\"**stars** stay stars\", line=\"3\")\n    renderRT(hover(btn(go, \"Open\"), \"Opens the door\"), line=\"4\")   # hover(contents, onhover) works on anything\n\nfn go():\n    print(\"clicked\")</pre>\n<p>In BBML, write <code>onhover=\"...\"</code> on <code>&lt;btn&gt;</code>, <code>&lt;pt&gt;</code>, <code>&lt;line&gt;</code>, <code>&lt;row&gt;</code> or <code>&lt;span&gt;</code>, like <code>&lt;btn do=\"go\" onhover=\"#G#Go!#\"&gt;#C#Play#&lt;/btn&gt;</code>.</p>\n\n<h2>Effects: saturation, brightness, blur and more</h2>\n<p>An effect wraps text with Keydown formatting, or an element like a button or a text box, and changes how it looks. Everything outside it stays as it is:</p>\n<pre>fn onstart():\n    renderRT(effect_saturation(\"++R+Text++ \", 0) + \"Normal text\")     # the red chip turns gray\n    renderRT(effect_blur(\"**soft** words\", 1.5) + \" and sharp ones\")\n    renderRT(effect_grayscale(btn(go, \"#G#Go#\"), 1) &amp; btn(go, \"#G#Go#\"))   # an element: the first button turns gray\n    renderRT(effect_brightness(effect_hue(\"++B+Hue turned++\", 120), 1.4))   # effects can sit inside each other\n\nfn go():\n    print(\"clicked\")</pre>\n<table>\n<tr><td><code>effect_saturation(x, n)</code></td><td>0 is gray, 1 is normal, 2 is extra vivid.</td></tr>\n<tr><td><code>effect_brightness(x, n)</code></td><td>0 is black, 1 is normal, 2 is twice as bright.</td></tr>\n<tr><td><code>effect_contrast(x, n)</code></td><td>0 is flat gray, 1 is normal, 2 is punchy.</td></tr>\n<tr><td><code>effect_grayscale(x, n)</code> <code>effect_sepia(x, n)</code> <code>effect_invert(x, n)</code></td><td>0 is normal, 1 is fully gray, brown or flipped.</td></tr>\n<tr><td><code>effect_hue(x, degrees)</code></td><td>Turns every color around the color wheel.</td></tr>\n<tr><td><code>effect_blur(x, pixels)</code></td><td>Makes it soft.</td></tr>\n<tr><td><code>effect_opacity(x, n)</code></td><td>0 is invisible, 1 is normal.</td></tr>\n<tr><td><code>effect_tint(x, color, n)</code></td><td>Colors it, like a colored glass over it: the light and dark parts stay. The color is a name (<code>\"red\"</code>, <code>\"slate\"</code>), a number 1 to 13 (like annotate), <code>\"#336699\"</code> or <code>\"rgb(51, 102, 153)\"</code>. <code>n</code> is how strong, from 0 (the original) to 1 (all the way, the default).</td></tr>\n<tr><td><code>effect_size(x, n, seconds)</code></td><td>Makes it bigger or smaller: 1 is normal, 1.5 is half as big again, 0.5 is half the size. It grows smoothly and does not push the words around it. Made for <code>onhover</code>, like <code>btn(go, \"Play\", onhover=effect_size(\"Play\", 1.3))</code>.</td></tr>\n<tr><td><code>effect_shadow(x, dx, dy, blur, color)</code></td><td>A soft shadow that follows the shape, like <code>effect_shadow(\"Hi\", 2, 2, 4, \"red\")</code>.</td></tr>\n<tr><td><code>effect(x, \"saturate(0.5) blur(1px)\")</code></td><td>Several at once, written as a CSS filter (blur, brightness, contrast, grayscale, hue-rotate, invert, opacity, saturate, sepia, drop-shadow).</td></tr>\n</table>\n<p><b>Turning transitions off:</b> add <code>transition=0</code> (or <code>transition=false</code>, <code>transition=\"off\"</code>) to the button, text or effect that you do not want to animate, like <code>btn(go, \"Play\", onhover=effect_size(\"Play\", 1.3, transition=0), transition=0)</code>: the first <code>transition=0</code> stops the growing, the second stops the fade between the two. Leave it out for the smooth default.</p>\n<p><b>Transitions:</b> every effect eases in over a quarter of a second when it changes (like when the mouse arrives). Add <code>transition=0</code> (or <code>transition=false</code>) to make it instant, or <code>transition=1</code> for a slow second: <code>effect_size(\"Hi\", 2, transition=0)</code>. <code>effect_size</code> also takes the seconds as its third number. The swap of <code>onhover</code> fades the same way and takes <code>transition=</code> too. Hover contents can hold effects, so a button can grow while the mouse is over it.</p>\n<p>The thing inside can be a text, a button (<code>btn</code>), a text box, a skill and so on: write the amount after it. In BBML, <code>&lt;effect saturation=\"0\" blur=\"1\"&gt;…&lt;/effect&gt;</code> does the same around everything inside it. Numbers outside the sensible range are kept inside it. If a Keydown tag starts before an effect and ends after it, it cannot be drawn: put the whole tag inside the effect.</p>\n\n<h2>Lambdas: lam(...)</h2>\n<p>A lambda is a little function written in one place. Put statements inside <code>lam(...)</code>, separated by <code>;</code>, and keep it in a variable (or hand it straight to a button):</p>\n<pre>var done = lam(renderRT(\"Good job! You did it\", line=1); btn(stop, renderRT(\"#R#Exit#\")) &amp;; btn(submit, renderRT(\"#G#Submit#\")))\n\nfn onstart():\n    done()                  # runs every statement, in order\n\nfn later():\n    btn(lam(renderPT(\"clicked\", line=5); beep(660, 80)), \"#C#Click me#\")   # a lambda as a button's function</pre>\n<ul>\n<li>Each <code>;</code> starts the next statement, exactly like a new line.</li>\n<li>A <code>&amp;</code> right before a <code>;</code> keeps the next statement on the same line of output (the <code>&amp;</code> row rule), so the Exit and Submit buttons sit side by side.</li>\n<li>A lambda takes no values. It sees your variables, and <code>return</code> works inside it.</li>\n</ul>\n\n<h2>Saving data (browser storage)</h2>\n<table>\n<tr><td><code>ls_set(key, value)</code></td><td>Saves a number, text, true/false, list or map under a name. It is still there next time (even after closing the page).</td></tr>\n<tr><td><code>ls_get(key, default)</code></td><td>Reads it back (or <code>default</code>, or <code>null</code>, when nothing is saved).</td></tr>\n<tr><td><code>ls_remove(key)</code></td><td>Forgets one key.</td></tr>\n<tr><td><code>ls_keys()</code></td><td>A list of every key this program saved.</td></tr>\n<tr><td><code>ls_clear()</code></td><td>Forgets all of this program's keys.</td></tr>\n<tr><td><code>to_json(x)</code> <code>from_json(text, default)</code></td><td>Turn a list/map into text and back (handy with files).</td></tr>\n</table>\n<pre>var temp visits = ls_get(\"visits\", 0)\nfn onstart():\n    ls_set(\"visits\", visits + 1)\n    renderPT(\"You have been here \" + (visits + 1) + \" times\", line=1)</pre>\n<p>Every program has its own private shelf. Add <code>shared=true</code> (like <code>ls_get(\"name\", \"\", shared=true)</code>) to use a shelf all programs share. (<code>var</code> variables are also saved for you, but <code>ls_</code> gives you named keys, lists and maps.)</p>\n\n<h2>Files: export_file and import_file</h2>\n<table>\n<tr><td><code>export_file(name, text)</code></td><td>Saves a text file to the person's computer (their browser downloads it).</td></tr>\n<tr><td><code>import_file(fn)</code></td><td>Opens the file picker. When a file is chosen, <code>fn(name, text)</code> runs with its name and text. Add <code>accept=\".csv,.json\"</code> to limit the types. Files up to 1 MB.</td></tr>\n</table>\n<pre>fn onstart():\n    btn(pick, \"#C#Open a file#\") &amp;\n    btn(save, \"#G#Save a file#\")\n\nfn pick():\n    import_file(got)\n\nfn got(name, text):\n    renderPT(name + \" has \" + len(text) + \" letters\", line=3)\n\nfn save():\n    export_file(\"hello.txt\", \"Hello from BitLang!\")</pre>\n<p>The browser only opens the picker (or a download) after a click, so call these from a button's function. Programs can only read a file the person picks, and only save through a normal download.</p>\n\n<h2>Regex (patterns for text)</h2>\n<table>\n<tr><td><code>regex_test(pattern, text)</code></td><td><code>true</code> if the pattern is found anywhere in the text.</td></tr>\n<tr><td><code>regex_match(pattern, text)</code></td><td>The first match as a map (<code>m.text</code>, <code>m.index</code>, <code>m.groups</code> = the (...) parts, <code>m.named</code> for (?&lt;name&gt;...) parts) or <code>null</code>.</td></tr>\n<tr><td><code>regex_all(pattern, text)</code></td><td>A list of every match (add <code>full=true</code> for maps like regex_match).</td></tr>\n<tr><td><code>regex_replace(pattern, text, with)</code></td><td>Replaces every match. <code>$1</code> in <code>with</code> is the first (...) part.</td></tr>\n<tr><td><code>regex_split(pattern, text)</code></td><td>Cuts the text at each match into a list.</td></tr>\n</table>\n<pre>regex_test(\"^[A-Z]\", \"Hello\")                       # true\nregex_all(\"\\d+\", \"a1 b22 c333\")                      # [\"1\", \"22\", \"333\"]\nregex_replace(\"(\\w+)@(\\w+)\", \"me@site\", \"$2/$1\")    # \"site/me\"\nregex_match(\"(?&lt;y&gt;\\d{4})-(\\d\\d)\", \"on 2026-10\").named.y   # \"2026\"</pre>\n<p>Patterns work like JavaScript's. Write a backslash twice inside quotes (<code>\"\\d\"</code> for a digit). Add <code>flags=\"i\"</code> to ignore case (also <code>m</code>, <code>s</code>). Patterns up to 500 letters and texts up to 200,000 letters; a bad pattern shows a plain error.</p>\n\n<h2>Buttons (step by step)</h2>\n<p>A button runs one of your functions when someone clicks it. You need two things: <b>a function</b> that says what happens, and a <code>btn(...)</code> that puts a clickable thing on the page.</p>\n\n<h3>1. The smallest button</h3>\n<pre>fn onstart():\n    btn(hello, \"Click me\")\n\nfn hello():\n    renderRT(\"You clicked it! =Y=Hooray=Y=\", line=\"2\")</pre>\n<ul>\n<li><code>btn(hello, \"Click me\")</code> has <b>two parts</b>: first the function's name, then what the button looks like.</li>\n<li>Write the function name <b>without brackets</b>: <code>hello</code>, not <code>hello()</code>. With brackets you would run it right now instead of giving it to the button.</li>\n<li>On a line of its own, <code>btn(...)</code> shows itself. Inside other text, use <code>renderRT</code> (see 3).</li>\n</ul>\n\n<h3>2. A button that changes something (a counter)</h3>\n<pre>var temp clicks = 0\n\nfn onstart():\n    draw()\n\nfn draw():\n    renderRT(\"Clicks: **\" + clicks + \"** \" + btn(add, \"#C#+1#\"), line=\"1\")\n\nfn add():\n    clicks += 1\n    draw()</pre>\n<ul>\n<li>A button's function takes <b>no values</b>, so keep what you need in a <code>var</code> or <code>var temp</code> (here <code>clicks</code>).</li>\n<li>Pressing the button changes <code>clicks</code>, then <code>draw()</code> writes the same line again with the new number. Writing a line again <b>replaces</b> it, so the button stays in place.</li>\n</ul>\n\n<h3>3. Buttons inside text, and several at once</h3>\n<pre>fn onstart():\n    renderRT(\"Pick one: \" + btn(red, \"Red\") + \" \" + btn(blue, \"Blue\"), line=\"1\")\n\nfn red():\n    renderRT(\"You picked **red**!\", line=\"2\")\n\nfn blue():\n    renderRT(\"You picked **blue**!\", line=\"2\")</pre>\n<p>Join buttons with <code>+</code> and text, like any other text. Each <code>btn</code> needs its own function.</p>\n\n<h3>4. Make the button look like anything</h3>\n<p>A button has <b>no style of its own</b>: whatever you put inside becomes the button. Try a Keydown chip, an Annotate highlight (the quick commands are perfect), or an image:</p>\n<pre>fn onstart():\n    renderRT(btn(go, \"#C#Go!#\") + \" \" + btn(go, annotate_bubble(\"Or this\", color=6)) + \" \" + btn(go, annotate_accent(\"Or this\", 10)), line=\"1\")\n\nfn go():\n    renderRT(\"Went!\", line=\"2\")</pre>\n\n<h3>5. A button that stops the program</h3>\n<pre>fn onstart():\n    btn(stop, \"Quit\")</pre>\n<p>Built-in commands like <code>stop</code> work as the function too. (The ■ Stop button, or Esc, always works as well.)</p>\n\n<h3>If your button does nothing</h3>\n<ul>\n<li>Did you write <code>btn(hello, ...)</code> and not <code>btn(hello(), ...)</code>?</li>\n<li>Is there a <code>fn hello():</code> in your code with the same spelling?</li>\n<li>Is it on a line of its own, or inside <code>renderRT(...)</code>? A button saved in a variable is not shown until you give it to <code>renderRT</code>.</li>\n<li>Did the program stop before you clicked? A program with only <code>onstart</code> keeps running until you press ■ Stop, but an error stops everything: read the red message!</li>\n<li>Buttons cannot hand values to the function (<code>btn(add(5), ...)</code> will not work). Put the value in a <code>var</code> first.</li>\n</ul>\n\n<h2>Typing: textbox() and counter()</h2>\n<p>While a program plays, the page can't be edited, so nobody can change your text by accident. The exceptions are boxes you add yourself:</p>\n<pre>var name = \"\"\nvar temp age = 0\n\nfn onstart():\n    renderRT(\"Name: \" + textbox(\"Type your name\", variable=name), line=\"1\")\n    renderRT(\"Age: \" + counter(variable=age, min=0, max=120), line=\"2\")\n    renderRT(btn(hello, \"#C#Say hi#\"), line=\"3\")\n\nfn hello():\n    renderRT(\"Hi **\" + name + \"**, you are \" + age + \"!\", line=\"4\")</pre>\n<table>\n<tr><td><code>textbox(placeholder, variable=x)</code></td><td>A box to type in. <code>variable=x</code> (no quotes) updates the variable <b>while the person types</b>. The short form <code>textbox(\"Text here\", x)</code> does the same. The placeholder is the dimmed hint; it understands <b>Keydown and skills</b> (<code>textbox(annotate_box(\"Name\"))</code>, even songs). <code>value=\"...\"</code> sets what it starts with.</td></tr>\n<tr><td><code>counter(variable=x, min=0, max=10)</code></td><td>(Short form: <code>counter(x)</code>.) A smaller box for <b>numbers only</b> (digits, one dot, a leading minus). The variable gets a real number. Empty counts as 0. <code>min</code> and <code>max</code> are applied when the person leaves the box. It takes a placeholder too, but no Keydown typing.</td></tr>\n</table>\n<ul>\n<li>People <b>can type Keydown</b> into a textbox (<code>**bold**</code>, <code>=Y=gel=Y=</code>), but the variable gets its <b>plain text</b> (\"bold\", \"gel\"). They <b>cannot</b> add skills: anything typed is only text.</li>\n<li>A variable only changes when the text really changed, so typing stays smooth.</li>\n<li>If your program changes the variable (<code>name = \"\"</code>), the box shows the new value. Create the variable with <code>var</code> or <code>var temp</code> before using it in <code>variable=...</code>.</li>\n<li>Like buttons, boxes need <code>renderRT</code> (or a line of their own) to appear. Keys typed inside a box don't trigger <code>onkey</code>.</li>\n</ul>\n\n<h2>Skills inside programs</h2>\n<pre>var temp song = https://ultraabox.github.io/#u5N0btuff...\n\nfn onstart():\n    renderRT(skill(skill=\"beepbox\", get=song, content=inherit) + \"\", line=\"1\")</pre>\n<p><code>skill(skill=\"beepbox\", get=link, content=inherit)</code> builds a BeepBox song player. <code>content=inherit</code> means the song data is taken from the link itself (<b>inherit only works with the BeepBox skill</b>). Add <code>label=\"My song\"</code> to name the chip. In Bitbook the chip plays the song; in Omicron it opens the link.</p>\n\n<h2>Annotate: highlights in your text</h2>\n<pre>renderRT(\"Look: \" + skill(skill=\"annotate\", type=\"bubble\", color=\"pink\", content=renderRT(\"Some **totally random** text here\")), line=\"1\")</pre>\n<p><code>skill(skill=\"annotate\", type=..., color=..., content=...)</code> wraps text in one of Bitbook's Annotate highlights. <code>content</code> can be <code>renderRT(\"...\")</code>: used inside another call, <code>renderRT</code> just hands back its rich text instead of showing it. <b>type</b> is <code>highlight</code>, <code>underline</code>, <code>strikethrough</code>, <code>box</code>, <code>halo</code>, <code>brackets</code>, <code>spotlight</code>, <code>accent</code>, <code>bubble</code> or one of the colorful ones: <code>dusk</code> <code>prism</code> <code>complement</code> <code>ticket</code> <code>neon</code> <code>stamp</code> <code>tape</code> <code>checker</code> <code>halftone</code> <code>aurora</code> <code>mild</code> (pale versions of every color) <code>wrap</code> <code>belt</code> <code>bucket</code> <code>torpedo</code> <code>bottle</code> <code>packet</code> <code>select</code> <code>capsule</code> <code>frost</code> <code>pixel</code> <code>flag</code> <code>gem</code>. <b>color</b> (default <code>yellow</code>) is red, orange, gold, yellow, lime, green, turquoise, teal, cyan, blue, purple, pink or slate. Annotate highlights make great <code>btn</code> contents!</p>\n\n<h2>Quick commands</h2>\n<p>The long <code>skill(...)</code> forms have short versions:</p>\n<table>\n<tr><td><code>annotate_bubble(\"Some **totally cool** text here\", color=1)</code></td><td>The same as <code>skill(skill=\"annotate\", type=\"bubble\", color=..., content=...)</code>. There is one for every type: <code>annotate_highlight</code> <code>annotate_underline</code> <code>annotate_strikethrough</code> <code>annotate_box</code> <code>annotate_halo</code> <code>annotate_brackets</code> <code>annotate_spotlight</code> <code>annotate_accent</code> <code>annotate_bubble</code> and <code>annotate_dusk</code> <code>annotate_prism</code> <code>annotate_complement</code> <code>annotate_ticket</code> <code>annotate_neon</code> <code>annotate_stamp</code> <code>annotate_tape</code> <code>annotate_checker</code> <code>annotate_halftone</code> <code>annotate_aurora</code> <code>annotate_mild</code> <code>annotate_wrap</code> <code>annotate_belt</code> <code>annotate_bucket</code> <code>annotate_torpedo</code> <code>annotate_bottle</code> <code>annotate_packet</code> <code>annotate_select</code> <code>annotate_capsule</code> <code>annotate_frost</code> <code>annotate_pixel</code> <code>annotate_flag</code> <code>annotate_gem</code></td></tr>\n<tr><td><code>color=1</code> … <code>color=13</code></td><td>Colors by number: 1 red, 2 orange, 3 gold, 4 yellow, 5 lime, 6 green, 7 turquoise, 8 teal, 9 cyan, 10 blue, 11 purple, 12 pink, 13 slate. Names work too: <code>color=\"pink\"</code>, or put it second: <code>annotate_box(\"text\", \"blue\")</code></td></tr>\n<tr><td><code>beepbox(link, label=\"My song\")</code></td><td>The same as <code>skill(skill=\"beepbox\", get=link, content=inherit)</code></td></tr>\n</table>\n<p>On a line of their own they show themselves right away. Inside <code>renderRT(...)</code> you can mix them with other text:</p>\n<pre>annotate_bubble(\"Some **totally cool** text here\", color=1)\nrenderRT(\"Hi \" + annotate_box(\"there\", \"blue\") + \" \" + beepbox(song), line=\"9\")</pre>\n\n<h2>Lists, maps and text</h2>\n<table>\n<tr><td><code>len(x)</code></td><td>How many items / letters</td></tr>\n<tr><td><code>push(list, x)</code> <code>pop(list)</code> <code>remove(list, x)</code></td><td>Change a list</td></tr>\n<tr><td><code>list[0]</code> <code>list[-1]</code> <code>map.key</code> <code>map[\"key\"]</code></td><td>Read (or set) a slot; a missing one is <code>null</code></td></tr>\n<tr><td><code>range(n)</code> <code>range(a, b)</code> <code>range(a, b, step)</code></td><td>Lists of numbers</td></tr>\n<tr><td><code>str(x)</code> <code>num(x)</code> <code>join(list, sep)</code> <code>split(text, sep)</code> <code>upper</code> <code>lower</code> <code>contains</code> <code>keys</code></td><td>Handy tools</td></tr>\n</table>\n\n<h2>Matchers: find and swap</h2>\n<pre>var who = \"Text\"\n\nmat Censor: (\n    \"badword\"        ~> \"*******\"\n    \"just some text\" ~> 1\n)\n\nmat Swap: (\n    \"matchme\"    ~> \"replaceme\"\n    \"a_variable\" ~> who          # a value can be a variable\n    who          ~> \"a_variable\" # and so can what you look for\n)\n\nfn onstart():\n    renderRT(mat_match(\"a_variable\", Swap), line=1)          # Text\n    renderRT(mat_match(\"no badword here\", Censor), line=2)   # no ******* here\n    renderPT(mat_match(\"just some text\", Censor), line=3)    # 1</pre>\n<ul>\n<li><code>mat Name: ( ... )</code> makes a matcher: one <code>\"what to find\" ~&gt; what it becomes</code> per line (commas are fine too, and <code>#</code> comments work inside).</li>\n<li><code>mat_match(x, Name)</code>: if <code>x</code> <b>is exactly</b> one of the keys, you get its value (any kind: text, a number, a list...). Otherwise, if <code>x</code> is text, every key found <b>inside</b> it is swapped (longest first).</li>\n<li>Swapping happens <b>once</b>: a replacement is never matched again, so <code>\"a_variable\"</code> becomes <code>\"Text\"</code> and stays <code>\"Text\"</code> even though <code>\"Text\"</code> is also a key.</li>\n<li>Keys and values are read when you match, so they always use the variables' current values.</li>\n<li><code>mat_match(list, Name)</code> matches every item. <code>mat_has(x, Name)</code> is <code>true</code> when anything matched, and <code>mat_keys(Name)</code> lists the keys.</li>\n<li><b>Change a pair</b> with <code>matc</code> and the mouse operator <code>\"&gt;</code>: <code>matc Censor [\"badword\" ~&gt; \"*******\"] \"&gt; [\"badword\" ~&gt; \"(oops)\"]</code>. The first <code>[...]</code> is the pair as it is now (key and value), the second is what it becomes. The new key and value are read right then.</li>\n<li>Not to be confused with <code>mat(...)</code>, which makes a matrix: a matcher is <code>mat</code>, a name, then a colon.</li>\n</ul>\n\n<h2>Vectors and matrices</h2>\n<pre>var v = &lt;| 1, 2, 3 |&gt;        # a vector: &lt;| numbers, separated by commas |&gt;\nvar m = [1 2; 3 4]            # a matrix: numbers with spaces, ; starts a new row\nvar id = identity(2)          # [1 0; 0 1]</pre>\n<ul>\n<li><b>Vector</b> <code>&lt;| 1, 2, 3 |&gt;</code> (or <code>vec(1, 2, 3)</code>). Read parts with <code>v[0]</code> or <code>v.x</code> <code>v.y</code> <code>v.z</code> <code>v.w</code>, count with <code>v.length</code> or <code>len(v)</code>, change with <code>v[1] = 9</code> or <code>v[1] += 5</code>, and loop with <code>for x in v:</code>.</li>\n<li><b>Matrix</b> <code>[1 2; 3 4]</code> (or <code>mat([[1, 2], [3, 4]])</code>). Spaces separate the numbers, so use brackets for sums: <code>[(1 + 2) 4]</code>, and <code>[1 -2]</code> is two numbers. <code>m[1]</code> is a row (a live vector), <code>m[1][0]</code> one number, <code>m.rows</code> <code>m.cols</code> and <code>m.T</code> (the transpose) work. <code>[1, 2; 3, 4]</code> with commas is fine too, and then each part can be a full sum.</li>\n<li>Plain <code>[1, 2, 3]</code> with commas and no <code>;</code> is still a normal list.</li>\n</ul>\n<table>\n<tr><td><code>v + w</code> <code>v - w</code></td><td>Add or subtract vectors (or matrices) of the same size.</td></tr>\n<tr><td><code>v * 2</code> <code>2 * v</code> <code>v / 2</code></td><td>Scale. A number with <code>+</code> or <code>-</code> goes into every slot.</td></tr>\n<tr><td><code>v * w</code></td><td>Vectors multiply slot by slot. For the dot product use <code>dot(v, w)</code>.</td></tr>\n<tr><td><code>m * n</code> <code>m * v</code> <code>m ** 3</code></td><td>Matrix times matrix, matrix times vector (the vector stands up as a column), and matrix power.</td></tr>\n<tr><td><code>dot(v, w)</code> <code>cross(v, w)</code> <code>norm(v)</code> <code>normalize(v)</code></td><td>Dot product, cross product (3 numbers each), length, and the same direction with length 1.</td></tr>\n<tr><td><code>det(m)</code> <code>inverse(m)</code> <code>transpose(m)</code> <code>trace(m)</code></td><td>Determinant, inverse, transpose, and the sum of the diagonal.</td></tr>\n<tr><td><code>identity(n)</code> <code>zeros(n)</code> <code>zeros(r, c)</code></td><td>The identity matrix, a vector of zeros, and a matrix of zeros.</td></tr>\n<tr><td><code>rows(m)</code> <code>cols(m)</code> <code>to_list(x)</code></td><td>Sizes, and turn a vector or matrix into plain lists.</td></tr>\n<tr><td><code>v == w</code></td><td>Are they the same numbers? (Vectors and matrices cannot be compared with &lt; or &gt;.)</td></tr>\n</table>\n<pre>var temp m = [2 0; 0 2]\nfn onstart():\n    renderPT(\"m * &lt;| 1, 3 |&gt; = \" + str(m * &lt;| 1, 3 |&gt;), line=1)     # &lt;| 2, 6 |&gt;</pre>\n<p>They show up as <code>&lt;| 1, 2, 3 |&gt;</code> and <code>[1 2; 3 4]</code> in text. Saved <code>var</code>s and <code>ls_set</code> keep them. A <b>matrix</b> only holds numbers. A <b>vector</b> can hold numbers, text, true/false and variables, like a list that also does vector math: <code>&lt;| name, \"hi\", 3, ok |&gt;</code> (the variables <code>name</code> and <code>ok</code> are read when the vector is made). <code>+</code> <code>*</code> still work slot by slot on text (<code>+</code> joins, <code>* 3</code> repeats); the number-only tools (<code>dot</code>, <code>cross</code>, <code>norm</code>, <code>normalize</code>, matrix products) ask for numbers.</p>\n\n<h2>Libraries: use python, use sqlite, use lua</h2>\n<p>Put <code>use</code> lines at the very top of your program to load a library. They load before the program starts (you will see a loading message the first time).</p>\n<pre>use sqlite\nuse python\nuse python numpy, pandas      # extra Python packages from Pyodide's list\nuse lua</pre>\n\n<h3>python(code)  (Pyodide)</h3>\n<pre>use python\n\nfn onstart():\n    var temp total = python(\"sum(range(10)) * k\", k=2)     # 90\n    renderPT(\"total = \" + total, line=1)\n    python(\"import math\\nroots = [math.sqrt(x) for x in range(4)]\")\n    renderPT(to_json(python(\"roots\")), line=2)             # variables stay for the next python() call\n    python(\"print('hello from Python')\")                   # prints show up as lines</pre>\n<ul>\n<li><code>python(\"code\")</code> runs the code and gives back the value of its <b>last expression</b> (numbers, text, true/false, <code>None</code> = <code>null</code>, lists, and dicts become maps). Extra <code>name=value</code> pieces become Python variables first (<code>k=2</code> above).</li>\n<li>Python keeps its variables between calls while the program runs. Errors show the Python message and the line of your BitLang program.</li>\n<li>The first run downloads Pyodide (about 10 MB) from the internet; after that it is cached by the browser.</li>\n<li><b>Python is more powerful than BitLang</b>, so the first time you play a program that uses it you are asked to <b>Allow</b> it (you can tick \"Always allow this exact program\"). BitLang blocks Python's <code>js</code> module (the way into the page), but treat this as a safety net, not a wall: only allow programs you trust.</li>\n</ul>\n\n<h3>sql(query, params)  (SQLite)</h3>\n<pre>use sqlite\n\nfn onstart():\n    sql(\"create table scores (name text, points integer)\")\n    sql(\"insert into scores values (?, ?)\", [\"Ann\", 12])\n    sql(\"insert into scores values ('Bob', 7)\")\n    var temp rows = sql(\"select * from scores order by points desc\")\n    renderPT(rows[0].name + \" leads with \" + rows[0].points, line=1)\n    sql_save()          # keeps the database in this browser; sql_load() brings it back later</pre>\n<ul>\n<li><code>sql(query)</code> gives a <b>list of maps</b> for a SELECT (one map per row, columns as names) and the number of changed rows for anything else. Put <code>?</code> in the query and a list as the second value to fill them safely.</li>\n<li>The database starts empty each time the program plays (it lives in memory). <code>sql_save()</code> stores it (up to 3 MB) and <code>sql_load()</code> returns <code>true</code> when it found a saved one. Use <code>name=\"other\"</code> for more than one.</li>\n<li>SQLite runs in a sealed box (sql.js), so it needs no permission.</li>\n</ul>\n\n<h3>lua(code)  (Fengari)</h3>\n<pre>use lua\n\nfn onstart():\n    renderPT(\"sum = \" + lua(\"local t = 0 for i = 1, n do t = t + i end return t\", n=5), line=1)   # 15\n    renderPT(lua(\"string.upper('hi')\"), line=2)        # a single expression gives its value back\n    lua(\"print('Hello from Lua!')\")                     # prints show up as lines</pre>\n<ul>\n<li><code>lua(\"code\")</code> runs Lua 5.3 (Fengari, a Lua written in JavaScript). Use <code>return</code> to give a value back, or pass just an expression. Tables like <code>{1, 2, 3}</code> become lists and <code>{name = \"Ann\"}</code> becomes a map; <code>nil</code> is <code>null</code>.</li>\n<li><code>name=value</code> pieces become Lua variables first, and Lua's own variables stay between calls while the program runs.</li>\n<li>Lua runs in a <b>sealed box</b>: no files, no <code>require</code>, and no way into the page or JavaScript, so it needs no permission. An endless loop is stopped for you.</li>\n<li>Strings in Lua can use single quotes, which is handy inside BitLang's double quotes: <code>lua(\"print('hi')\")</code>.</li>\n</ul>\n\n<h2>Math</h2>\n<p><code>floor ceil round abs sqrt sin cos tan atan2 pow min max clamp(v, lo, hi)</code>, <code>PI</code>, <code>random()</code> (0 to 1), <code>random(a, b)</code>, <code>randint(a, b)</code>.</p>\n\n<h2>A bigger example</h2>\n<p>The Programs skill starts you with <b>Guess the number</b>: <code>onkey</code> reads the number keys, <code>renderRT</code> shows the hints, <code>btn</code> makes the New game button, and a <code>var</code> remembers your best score.</p>\n\n<h2>If something goes wrong</h2>\n<p>BitLang shows the line number and a plain-English message in the document. An endless loop is stopped for you after a moment. Programs can't touch the rest of your note or your files: they only change the document you are playing in.</p>\n"
    docsEl = None
    def openDocs():
        if docsEl and docsEl.isConnected:
            docsEl.remove()
        docsEl = document.createElement("div")
        docsEl.className = "bl-docs-back"
        docsEl.innerHTML = ("<div class=\"bl-docs-dlg\" role=\"dialog\" aria-label=\"BitLang guide\"><div class=\"bl-docs-head\"><b>BitLang Guide</b><button type=\"button\" class=\"bl-docs-x\" title=\"Close\">✕</button></div><div class=\"bl-docs-body\">" + DOCS) + "</div></div>"
        document.body.appendChild(docsEl)
        def _cbvkio_403(pr):
            pr.innerHTML = highlightBBML(pr.textContent) if pr.classList.contains("bbml") else highlight(pr.textContent)
        docsEl.querySelectorAll(".bl-docs-body pre").forEach(_cbvkio_403)
        def _cbvkio_404():
            if docsEl:
                docsEl.remove()
                docsEl = None
            document.removeEventListener("keydown", onKey, True)
        close = _cbvkio_404
        def _cbvkio_405(e):
            if e.key == "Escape":
                e.preventDefault()
                e.stopPropagation()
                close()
        onKey = _cbvkio_405
        document.addEventListener("keydown", onKey, True)
        def _cbvkio_406(e):
            if e.target == docsEl:
                close()
        docsEl.addEventListener("mousedown", _cbvkio_406)
        docsEl.querySelector(".bl-docs-x").addEventListener("click", close)
    BL_CSS = "\n.bl-hv, .bl-ubtn.bl-hv { display: inline-grid; align-items: center; vertical-align: baseline; } .bl-hv { justify-items: start; } .bl-ubtn.bl-hv { justify-items: center; } .bl-hv > .bl-hv-a, .bl-hv > .bl-hv-b { grid-area: 1 / 1; transition: opacity var(--bl-hvt, 0.2s) ease; } .bl-hv > .bl-hv-b { opacity: 0; pointer-events: none; } .bl-hv:hover > .bl-hv-a { opacity: 0; pointer-events: none; } .bl-hv:hover > .bl-hv-b { opacity: 1; pointer-events: auto; } .bl-hv:not(:hover) > .bl-hv-b .bl-fx { filter: none !important; --bl-sz: 1 !important; } .bl-fx-size { display: inline-block; transform: scale(var(--bl-sz, 1)); transform-origin: center; }\n.bl-prog { display: inline-flex; align-items: center; gap: 7px; vertical-align: middle; margin: 2px 3px; padding: 3px 5px 3px 4px; border-radius: 7px; border: 1px solid #3b4a63; border-bottom-color: #0b1220; background: linear-gradient(180deg, #243247 0%, #111b2c 55%, #0b1220 100%); color: #e2e8f0; font: 700 13px/1.3 'JetBrains Mono', monospace; box-shadow: inset 0 1px 0 rgba(255,255,255,0.14), inset 0 0 0 1px rgba(56,189,248,0.1), 0 2px 6px rgba(2,6,23,0.4); cursor: pointer; user-select: none; white-space: nowrap; transition: filter 0.15s, box-shadow 0.15s; }\n.bl-prog:hover { filter: brightness(1.18); box-shadow: inset 0 1px 0 rgba(255,255,255,0.18), inset 0 0 0 1px rgba(74,222,128,0.35), 0 2px 10px rgba(74,222,128,0.25); }\n.bl-prog.bl-playing { border-color: #f87171; box-shadow: inset 0 1px 0 rgba(255,255,255,0.14), 0 0 0 2px rgba(248,113,113,0.35), 0 2px 10px rgba(248,113,113,0.4); }\n.bl-chip-icon { width: 20px; height: 20px; border-radius: 5px; display: inline-grid; place-items: center; background: linear-gradient(180deg, #86efac 0%, #16a34a 100%); box-shadow: inset 0 1px 0 rgba(255,255,255,0.7), 0 1px 2px rgba(0,0,0,0.4); }\n.bl-chip-icon::before { content: \"▶\"; color: #052e16; font-size: 9px; margin-left: 1px; }\n.bl-prog.bl-playing .bl-chip-icon { background: linear-gradient(180deg, #fca5a5 0%, #dc2626 100%); }\n.bl-prog.bl-playing .bl-chip-icon::before { content: \"■\"; color: #450a0a; margin-left: 0; }\n.bl-chip-text { padding: 0 1px; }\n.bl-chip-text::before { content: \"</> \"; color: #38bdf8; font-weight: 800; }\n.bl-chip-text::after { content: \"▍\"; color: #4ade80; margin-left: 2px; animation: bl-blink 1.1s steps(1) infinite; }\n@keyframes bl-blink { 50% { opacity: 0; } }\n.bl-chip-edit { width: 21px; height: 21px; padding: 0; border-radius: 5px; border: 1px solid #475569; background: linear-gradient(180deg, #334155, #1e293b); color: #cbd5e1; font-size: 12px; line-height: 1; cursor: pointer; }\n.bl-chip-edit:hover { color: #fff; border-color: #38bdf8; }\n.bl-prog .bl-code { display: none; }\n.bl-view { position: relative; display: block; width: 100%; flex: 1 1 100%; box-sizing: border-box; min-height: 120px; }\n.bl-over-stop { position: absolute; top: 4px; right: 4px; z-index: 3; font: 800 12px 'JetBrains Mono', monospace; color: #fff; padding: 6px 14px; border-radius: 999px; border: 1px solid rgba(255,255,255,0.8); background: linear-gradient(180deg, #fca5a5 0%, #dc2626 100%); text-shadow: 0 1px 2px rgba(0,0,0,0.35); box-shadow: inset 0 1px 1px rgba(255,255,255,0.8), 0 2px 8px rgba(0,0,0,0.35); cursor: pointer; }\n.bl-over-stop:hover { filter: brightness(1.1); }\n.bl-out { font-size: 15px; line-height: 1.6; }\n.bl-line { margin: 4px 0; }\n.bl-print { font-family: 'JetBrains Mono', monospace; opacity: 0.85; }\n.bl-error { color: #b91c1c; font-weight: 700; background: #fee2e2; border-radius: 6px; padding: 4px 8px; }\n.bl-skill-wait { opacity: 0.6; }\n.bl-btn { font: 800 13px 'JetBrains Mono', monospace; color: #fff; padding: 6px 14px; border-radius: 999px; border: 1px solid rgba(255,255,255,0.75); background: linear-gradient(180deg, #86efac 0%, #16a34a 100%); text-shadow: 0 1px 2px rgba(0,0,0,0.3); box-shadow: inset 0 1px 1px rgba(255,255,255,0.8), 0 2px 6px rgba(0,0,0,0.25); cursor: pointer; transition: transform 0.12s, filter 0.15s; }\n.bl-ubtn { all: unset; display: inline; cursor: pointer; -webkit-tap-highlight-color: transparent; }\n.bl-ubtn:focus-visible { outline: 2px solid #0284c7; outline-offset: 2px; border-radius: 4px; }\n.bl-ubtn:hover { filter: brightness(1.08); }\n.bl-ubtn:active { filter: brightness(0.92); }\n.bl-btn:hover { transform: translateY(-1px); filter: brightness(1.08); }\n.bl-btn:active { transform: translateY(1px); }\n.bl-cancel { background: linear-gradient(180deg, #fca5a5 0%, #dc2626 100%); }\n.bl-docs { background: linear-gradient(180deg, #ffffff 0%, #bae6fd 100%); color: #075985; text-shadow: none; }\n.bl-sp { flex: 1; }\n.bl-edit-back { position: fixed; inset: 0; z-index: 2147483000; background: rgba(15,23,42,0.6); display: grid; place-items: center; padding: 16px; backdrop-filter: blur(3px); font-family: system-ui, -apple-system, 'Segoe UI', sans-serif; }\n.bl-edit-dlg { width: min(760px, 100%); max-height: 94vh; display: flex; flex-direction: column; background: #fff; color: #1e293b; border-radius: 14px; overflow: hidden; box-shadow: 0 24px 70px rgba(0,0,0,0.4); }\n.bl-edit-body { padding: 14px 18px; display: flex; flex-direction: column; gap: 10px; overflow: auto; }\n.bl-edit-lbl { display: flex; flex-direction: column; gap: 4px; font-size: 12px; font-weight: 800; color: #075985; }\n.bl-edit-name { font: 14px system-ui, sans-serif; padding: 7px 10px; border: 1px solid #94a3b8; border-radius: 8px; }\n.bl-edit-foot { display: flex; gap: 8px; align-items: center; padding: 10px 16px; border-top: 1px solid #e2e8f0; background: #f1f5f9; }\n.bl-docs { background: linear-gradient(180deg, #ffffff 0%, #bae6fd 100%); color: #075985; text-shadow: none; padding: 5px 10px; }\n.bl-docs-back { position: fixed; inset: 0; z-index: 2147483000; background: rgba(15, 23, 42, 0.6); display: grid; place-items: center; padding: 16px; backdrop-filter: blur(3px); font-family: system-ui, -apple-system, 'Segoe UI', sans-serif; }\n.bl-docs-dlg { width: min(860px, 100%); max-height: 92vh; display: flex; flex-direction: column; background: #fff; color: #1e293b; border-radius: 14px; overflow: hidden; box-shadow: 0 24px 70px rgba(0,0,0,0.4); }\n.bl-docs-head { display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; color: #fff; font-weight: 800; background: linear-gradient(180deg, #38bdf8, #0369a1); }\n.bl-docs-x { border: 0; background: rgba(255,255,255,0.22); color: #fff; width: 28px; height: 28px; border-radius: 6px; font-size: 15px; cursor: pointer; }\n.bl-docs-body { padding: 6px 22px 22px; overflow: auto; line-height: 1.55; font-size: 14px; }\n.bl-docs-body h1 { margin: 14px 0 6px; font-size: 26px; color: #0369a1; }\n.bl-docs-body h2 { margin: 22px 0 6px; font-size: 17px; color: #075985; border-bottom: 1px solid #e2e8f0; padding-bottom: 4px; }\n.bl-docs-body pre { background: var(--kc-bg); color: var(--kc-fg); padding: 12px 14px; border-radius: 10px; overflow: auto; font: 12.5px/1.55 'JetBrains Mono', monospace; }\n.bl-docs-body code { font-family: 'JetBrains Mono', monospace; background: #e0f2fe; color: #075985; padding: 1px 5px; border-radius: 4px; font-size: 12.5px; }\n.bl-docs-body pre code { background: transparent; color: inherit; padding: 0; }\n.bl-docs-body table { border-collapse: collapse; width: 100%; margin: 8px 0; }\n.bl-docs-body td { border-bottom: 1px solid #e2e8f0; padding: 6px 8px; vertical-align: top; }\n.bl-docs-body td:first-child { white-space: nowrap; }\n\n.bl-edit-wrap { position: relative; display: block; background: var(--kc-bg); border: 1px solid var(--kc-line); border-radius: 10px; overflow: hidden; }\n.bl-hl, .bl-edit-code { margin: 0; border: 0; padding: 12px 14px; font: 12.5px/1.6 'JetBrains Mono', monospace; tab-size: 4; white-space: pre; letter-spacing: 0; box-sizing: border-box; width: 100%; height: 340px; }\n.bl-hl { position: absolute; inset: 0; overflow: hidden; pointer-events: none; color: var(--kc-fg); }\n.bl-edit-code { position: relative; display: block; background: transparent !important; color: transparent !important; caret-color: var(--kc-caret); resize: none; outline: none; overflow: auto; min-height: 0; border: 0 !important; border-radius: 0 !important; }\n.bl-edit-code::selection { background: var(--kc-sel); color: transparent; }\n.bl-t-k { color: var(--kc-k); font-weight: 700; }\n.bl-t-s { color: var(--kc-s); }\n.bl-t-n { color: var(--kc-n); }\n.bl-t-c { color: var(--kc-c); font-style: italic; }\n.bl-t-b { color: var(--kc-t); }\n.bl-t-f { color: var(--kc-b); font-weight: 700; }\n.bl-t-e { color: var(--kc-h); font-weight: 700; }\n.bl-view { user-select: text; }\n.bl-tb { position: relative; display: inline-block; vertical-align: middle; min-width: 12em; margin: 2px 4px; }\n.bl-in { font: inherit; color: inherit; width: 100%; box-sizing: border-box; padding: 5px 10px; border: 1.5px solid rgba(100,116,139,0.55); border-radius: 8px; background: rgba(255,255,255,0.65); box-shadow: inset 0 1px 3px rgba(0,0,0,0.12); outline: none; position: relative; z-index: 1; }\n.bl-in:focus { border-color: #0284c7; box-shadow: inset 0 1px 3px rgba(0,0,0,0.12), 0 0 0 3px rgba(2,132,199,0.25); }\n.bl-ph { position: absolute; left: 11px; right: 8px; top: 50%; transform: translateY(-50%); z-index: 2; pointer-events: none; opacity: 0; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }\n.bl-tb.bl-empty .bl-ph { opacity: 0.45; }\n.bl-tb.bl-empty .bl-in:focus + .bl-ph, .bl-tb.bl-empty:focus-within .bl-ph { opacity: 0.3; }\n.bl-ct { min-width: 0; width: 6.5em; }\n.bl-ct .bl-in { padding: 2px 6px; font-size: 0.9em; text-align: right; border-radius: 6px; }\n.bl-ct .bl-ph { left: 7px; right: 7px; text-align: right; font-size: 0.9em; }\n.bl-pt { white-space: pre-wrap; }\n.bl-prog .bl-bbml { display: none; }\n.bl-t-tag { color: var(--kc-p); font-weight: 700; }\n.bl-seg { display: inline-flex; align-self: flex-start; margin: 2px 0 2px; vertical-align: middle; border: 1px solid #0369a1; border-radius: 999px; overflow: hidden; box-shadow: inset 0 1px 1px rgba(255,255,255,0.7); }\n.bl-seg-b { font: 800 11px 'JetBrains Mono', monospace; padding: 3px 12px; border: 0; background: linear-gradient(180deg, #ffffff, #e0f2fe); color: #075985; cursor: pointer; }\n.bl-seg-b + .bl-seg-b { border-left: 1px solid #0369a1; }\n.bl-seg-b.on { background: linear-gradient(180deg, #38bdf8, #0369a1); color: #fff; text-shadow: 0 1px 1px rgba(0,0,0,0.3); }\n.bl-seg-note { font-size: 12px; font-weight: 500; color: #334155; }\n.bl-seg-note[hidden] { display: none; }\n.bl-draw { background: linear-gradient(180deg, #d8b4fe 0%, #9333ea 100%); }\n.bl-draw-back { position: fixed; inset: 0; z-index: 2147483200; overflow: auto; display: flex; flex-direction: column; align-items: center; gap: 10px; padding: 16px 16px 120px; background: rgba(15,23,42,0.72); backdrop-filter: blur(3px); font-family: system-ui, -apple-system, 'Segoe UI', sans-serif; }\n.bl-draw-head { display: flex; gap: 10px; align-items: baseline; flex-wrap: wrap; justify-content: center; color: #fff; font-size: 13px; text-shadow: 0 1px 2px rgba(0,0,0,0.4); }\n.bl-draw-head b { font-size: 16px; }\n.bl-draw-page { flex: none; background: #fff; border-radius: 6px; box-shadow: 0 20px 60px rgba(0,0,0,0.45); }\n\n:root { --kc-bg: #06323d; --kc-line: #0f6a7d; --kc-fg: #d6f4fa; --kc-caret: #ffa94d; --kc-sel: #0f7a90; --kc-h: #2ee6ff; --kc-k: #ff9b3d; --kc-s: #a8f1ff; --kc-n: #5aa9ff; --kc-c: #4f93a3; --kc-t: #6fe7ff; --kc-p: #7cc0ff; --kc-b: #ffb066; }\nbody[data-kd-code=\"poolside-light\"] { --kc-bg: #f2fcff; --kc-line: #36cdee; --kc-fg: #0b2a44; --kc-caret: #f97316; --kc-sel: #b9ecf7; --kc-h: #0a93b2; --kc-k: #c85f00; --kc-s: #0e7490; --kc-n: #1b6fe0; --kc-c: #6b8fa0; --kc-t: #0a93b2; --kc-p: #1b6fe0; --kc-b: #c85f00; }\nbody[data-kd-code=\"monokai\"] { --kc-bg: #272822; --kc-line: #3e3d32; --kc-fg: #f8f8f2; --kc-caret: #f8f8f0; --kc-sel: #49483e; --kc-h: #a6e22e; --kc-k: #f92672; --kc-s: #e6db74; --kc-n: #ae81ff; --kc-c: #75715e; --kc-t: #66d9ef; --kc-p: #fd971f; --kc-b: #fd971f; }\n.bl-theme { display: inline-flex; align-items: center; gap: 6px; font: 700 12px system-ui, sans-serif; color: #475569; } .bl-theme select { font: inherit; padding: 2px 8px; border: 1px solid #94a3b8; border-radius: 999px; background: #fff; color: #1e293b; }"
    def _cbvkio_407():
        if document.getElementById("bitlang-style"):
            return
        st = document.createElement("style")
        st.id = "bitlang-style"
        st.textContent = BL_CSS
        document.head.appendChild(st)
    _cbvkio_407()
    # Code themes, shared with Writeout's Source mode (one choice, stored under the same key): Monokai, Poolside (default) and Poolside Light
    def codeTheme():
        t = "poolside"
        try:
            t = localStorage.getItem("writeout_code_theme") or "poolside"
        except Exception as e:
            pass
        def _cbvkio_408(x):
            return x[0] == t
        return t if CODE_THEMES.some(_cbvkio_408) else "poolside"
    def setCodeTheme(t):
        def _cbvkio_409(x):
            return x[0] == t
        if not CODE_THEMES.some(_cbvkio_409):
            t = "poolside"
        if window.KdModes and window.KdModes.setCodeTheme:
            window.KdModes.setCodeTheme(t)
        else:
            try:
                localStorage.setItem("writeout_code_theme", t)
            except Exception as e:
                pass
        if document.body:
            document.body.setAttribute("data-kd-code", t)
    if document.body and (not document.body.getAttribute("data-kd-code")):
        document.body.setAttribute("data-kd-code", codeTheme())
    BitLang = {"codeTheme": codeTheme, "setCodeTheme": setCodeTheme, "themes": CODE_THEMES, "parse": parse, "Runtime": Runtime, "BitError": BitError, "sample": SAMPLE, "blockHTML": blockHTML, "hydrate": hydrate, "compileBBML": compileBBML, "highlightBBML": highlightBBML, "highlight": highlight, "codeKeys": codeKeys, "openDraw": openDraw, "play": play, "stop": stop, "docs": DOCS, "openDocs": openDocs, "host": None}
    window.BitLang = BitLang
    # Programs in a page come alive on their own (Omicron pages, imported notes, exports)!
    if document.readyState != "loading":
        hydrate(document)
    else:
        def _cbvkio_410():
            hydrate(document)
        document.addEventListener("DOMContentLoaded", _cbvkio_410)
_cbvkio_1()
