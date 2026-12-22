# radix: js
# WY (Wython): Python's look, JavaScript's engine. A .wy file is written with indentation, "def", "if/elif/else", "for x in xs" and "and/or/not",
# and it is turned into real JavaScript before it runs, so everything behaves like JS: the same numbers, strings, objects, arrays, methods
# (xs.push(1), s.toUpperCase()), Math, JSON, Promises and async/await. Only the writing is different.
#
# WY.compile(source, { globals: [...] }) gives { js, globals }. Wython never runs in the page itself: the browser runs the JavaScript
# inside a sealed frame (runner.html) that has no network, no cookies and no page access. Uncopyright.
def fn_root_nnut(root):
    use strict
    def Err(msg, line):
        e = new Error(msg)
        e.line = line
        return e
    # ----- reading the file into logical lines (strings, brackets and comments are understood) -----
    def logicalLines(src):
        phys = String("" if src == None else src).replace(regex(r"\r\n?", "g"), "\n").split("\n")
        out = []
        cur = None
        depth = 0
        str = None
        def each_pl(pl, li):
            i = 0
            n = pl.length
            text = ""
            if not cur:
                var ind = 0
                while i < n and (pl[i] == " " or pl[i] == "\t"):
                    ind += 4 if pl[i] == "\t" else 1
                    i += 1
                if i >= n or pl[i] == "#":
                    return
                cur = {"indent": ind, "text": "", "line": li + 1}
            cont = False
            while i < n:
                var c = pl[i]
                if str:
                    text += c
                    if c == "\\" and i + 1 < n:
                        text += pl[i + 1]
                        i += 2
                        continue
                    if c == str.q and (not str.triple or pl[i + 1] == str.q and pl[i + 2] == str.q):
                        if str.triple:
                            text += pl[i + 1] + pl[i + 2]
                            i += 2
                        str = None
                    i += 1
                    continue
                if c == "#":
                    break
                if c == "\"" or c == "'":
                    var tr = pl[i + 1] == c and pl[i + 2] == c
                    str = {"q": c, "triple": tr}
                    text += c + c + c if tr else c
                    i += 3 if tr else 1
                    continue
                if c == "(" or c == "[" or c == "{":
                    depth += 1
                if c == ")" or c == "]" or c == "}":
                    depth = Math.max(0, depth - 1)
                if c == "\\" and i == n - 1:
                    cont = True
                    i += 1
                    continue
                text += c
                i += 1
            if str and not str.triple:
                str = None
            # a normal string ends with its line
            cur.text += text + ("\n" if str else " ")
            if not str and depth == 0 and not cont:
                if cur.text.trim():
                    out.push({"indent": cur.indent, "text": cur.text.trim(), "line": cur.line})
                cur = None
        phys.forEach(each_pl)
        if cur and cur.text.trim():
            out.push({"indent": cur.indent, "text": cur.text.trim(), "line": cur.line})
        return out
    # ----- tokens -----
    OPS = ["...", "**=", "//=", "===", "!==", ">>>", "**", "//", "==", "!=", "<=", ">=", "=>", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<", ">>", "&&", "||", "??", "?.", "->"]
    def jsStr(body, q):
        return q + body + q
    def fstring(content, line, raw):
        out = ""
        i = 0
        n = content.length
        while i < n:
            var c = content[i]
            if c == "{" and content[i + 1] == "{":
                out += "{"
                i += 2
                continue
            if c == "}" and content[i + 1] == "}":
                out += "}"
                i += 2
                continue
            if c == "{":
                var d = 1
                var j = i + 1
                var q = None
                while j < n and d > 0:
                    var x = content[j]
                    if q:
                        if x == q:
                            q = None
                    elif x == "\"" or x == "'":
                        q = x
                    elif x == "{":
                        d += 1
                    elif x == "}":
                        d -= 1
                    j += 1
                if d:
                    raise Err("A \"{\" in an f-string is never closed", line)
                def replace_m(m):
                    return "" if regex(r"^:\s*[.0-9,<>^=+\-#%a-z]*$", "i").test(m) else m
                var inner = content.slice(i + 1, j - 1).replace(regex(r"![rsa]$", ""), "").replace(regex(":[^:'\"\\]\\)]*$", ""), replace_m)
                out += "${" + exprText(inner, line) + "}"
                i = j
                continue
            if c == "`":
                out += "\\`"
                i += 1
                continue
            if c == "$" and content[i + 1] == "{":
                out += "\\$"
                i += 1
                continue
            if c == "\\" and raw:
                out += "\\\\"
                i += 1
                continue
            if c == "\\" and i + 1 < n:
                out += c + content[i + 1]
                i += 2
                continue
            out += c
            i += 1
        return "`" + out + "`"
    def tokenize(s, line):
        t = []
        i = 0
        n = s.length
        var m
        while i < n:
            var c = s[i]
            if regex(r"\s", "").test(c):
                i += 1
                continue
            var pm = regex("^([fFrRbBuU]{1,2})([\"'])", "").exec(s.slice(i, i + 3))
            var q = None
            var prefix = ""
            if pm:
                prefix = pm[1].toLowerCase()
                q = pm[2]
                i += pm[1].length
            elif c == "\"" or c == "'":
                q = c
            if q:
                var tri = s[i + 1] == q and s[i + 2] == q
                var j = i + (3 if tri else 1)
                var body = ""
                while j < n:
                    if s[j] == "\\" and j + 1 < n:
                        body += s[j] + s[j + 1]
                        j += 2
                        continue
                    if s[j] == q and (not tri or s[j + 1] == q and s[j + 2] == q):
                        break
                    body += s[j]
                    j += 1
                if j >= n:
                    raise Err("A string is never closed", line)
                i = j + (3 if tri else 1)
                var raw = prefix.indexOf("r") >= 0
                var v
                if prefix.indexOf("f") >= 0:
                    v = fstring(body, line, raw)
                else:
                    if raw:
                        body = body.replace(regex("\\\\", "g"), "\\\\")
                    if tri:
                        v = "\"" + body.replace(regex(r"\n", "g"), "\\n").replace(regex(r'(^|[^\\])"', "g"), "$1\\\"").replace(regex(r'(^|[^\\])"', "g"), "$1\\\"") + "\""
                    else:
                        v = jsStr(body, q)
                t.push({"t": "s", "v": v, "line": line})
                continue
            if (m := regex(r"^(0[xX][0-9a-fA-F_]+|[0-9][0-9_]*\.?[0-9_]*(?:[eE][+-]?[0-9]+)?|\.[0-9]+(?:[eE][+-]?[0-9]+)?)", "").exec(s.slice(i))):
                t.push({"t": "n", "v": m[1].replace(regex(r"_", "g"), "").replace(regex(r"\.$", ""), ".0"), "line": line})
                i += m[1].length
                continue
            if (m := regex(r"^[A-Za-z_$][A-Za-z0-9_$]*", "").exec(s.slice(i))):
                t.push({"t": "i", "v": m[0], "line": line})
                i += m[0].length
                continue
            var op = None
            cfor var k = 0; k < OPS.length; k += 1:
                if s.substr(i, OPS[k].length) == OPS[k]:
                    op = OPS[k]
                    break
            if not op:
                op = c
            if op == "//" or op == "//=":
                raise Err("\"//\" is not used in Wython. Write Math.floor(a / b) for a rounded-down division", line)
            t.push({"t": "o", "v": op, "line": line})
            i += op.length
        return t
    def fn_x(x, v):
        return x and x.t == "o" and x.v == v
    isO = fn_x
    def fn_x_2(x, v):
        return x and x.t == "i" and x.v == v
    isW = fn_x_2
    # ----- brackets as groups, then the Python-isms of one expression -----
    def build(toks, line):
        stack = [{"items": []}]
        PAIR = {"(": ")", "[": "]", "{": "}"}
        def each_x(x):
            if x.t == "o" and PAIR[x.v]:
                stack.push({"open": x.v, "items": [], "line": x.line})
                return
            if x.t == "o" and (x.v == ")" or x.v == "]" or x.v == "}"):
                var top = stack.pop()
                if not stack.length or PAIR[top.open] != x.v:
                    raise Err("A \"" + x.v + "\" does not match an opening bracket", x.line or line)
                stack[stack.length - 1].items.push({"g": True, "open": top.open, "close": x.v, "inner": top.items})
                return
            stack[stack.length - 1].items.push(x)
        toks.forEach(each_x)
        if stack.length != 1:
            raise Err("A \"" + stack[stack.length - 1].open + "\" is never closed", line)
        return stack[0].items
    def flat(items, out):
        out = out or []
        def each_it(it):
            if it.g:
                out.push({"t": "o", "v": it.open})
                flat(it.inner, out)
                out.push({"t": "o", "v": it.close})
            else:
                out.push(it)
        items.forEach(each_it)
        return out
    def fn_open(open, inner):
        return {"g": True, "open": open, "close": ")" if open == "(" else ("]" if open == "[" else "}"), "inner": inner}
    grp = fn_open
    def fn_v(v, t):
        return {"t": t or "o", "v": v}
    tk = fn_v
    def splitTop(items, sepV):
        parts = [[]]
        def each_x_2(x):
            if not x.g and x.t == "o" and x.v == sepV:
                parts.push([])
            else:
                parts[parts.length - 1].push(x)
        items.forEach(each_x_2)
        return parts
    def findW(items, w, from_):
        cfor var i = from_ or 0; i < items.length; i += 1:
            if not items[i].g and items[i].t == "i" and items[i].v == w:
                return i
        return -1
    def walk(items, line):
        def map_it(it):
            if not it.g:
                return it
            if it.open == "[" and findW(it.inner, "for") >= 0:
                return comprehension(it, line)
            return grp(it.open, walk(it.inner, line))
        items = items.map(map_it)
        return ops(items, line)
    def arrowParams(v):
        def reduce_a(a, p, i):
            if i:
                a.push(tk(","))
            return a.concat(p)
        return [v[0]] if v.length == 1 else [grp("[", splitTop(v, ",").reduce(reduce_a, []))]
    def comprehension(g, line):
        it = g.inner
        fi = findW(it, "for")
        ii = findW(it, "in", fi + 1)
        if fi < 0 or ii < 0:
            raise Err("A list comprehension looks like [x * 2 for x in xs]", line)
        ifi = findW(it, "if", ii + 1)
        E = it.slice(0, fi)
        V = it.slice(fi + 1, ii)
        I = it.slice(ii + 1, it.length if ifi < 0 else ifi)
        C = None if ifi < 0 else it.slice(ifi + 1)
        def keep_x(x):
            return not (x.t == "o" and x.v == ",")
        params = grp("(", arrowParams(V if V.filter(keep_x).length == 1 else V))
        out = [tk("__iter", "i"), grp("(", walk(I, line))]
        if C:
            out.push(tk("."), tk("filter", "i"), grp("(", [params, tk("=>"), grp("(", walk(C, line))]))
        out.push(tk("."), tk("map", "i"), grp("(", [params, tk("=>"), grp("(", walk(E, line))]))
        return grp("(", out)
    LOGIC = {"&&": 1, "||": 1, "!": 1, "?": 1, ":": 1}
    def ops(items, line):
        # lambda x, y: body  ->  (x, y) => (body)
        cfor var li = findW(items, "lambda"); li >= 0; li = findW(items, "lambda"):
            var ci = -1
            cfor var k = li + 1; k < items.length; k += 1:
                if isO(items[k], ":"):
                    ci = k
                    break
            if ci < 0:
                raise Err("A lambda looks like: lambda x: x * 2", line)
            var end = items.length
            cfor k = ci + 1; k < items.length; k += 1:
                if isO(items[k], ","):
                    end = k
                    break
            var body = ops(items.slice(ci + 1, end), line)
            items = items.slice(0, li).concat([grp("(", items.slice(li + 1, ci)), tk("=>"), grp("(", body)], items.slice(end))
        segs = splitTop(items, ",")
        if segs.length > 1:
            var out = []
            def each_s(s, i):
                if i:
                    out.push(tk(","))
                out = out.concat(seg(s, line))
            segs.forEach(each_s)
            return out
        return seg(items, line)
    curAsync = True
    # is the statement being compiled inside "async def" (or at the top of a file)?
    def seg(items, line):
        # perform Name(args)  ->  (await __perform("Name", [args]))
        cfor var pi = findW(items, "perform"); pi >= 0; pi = findW(items, "perform"):
            if not curAsync:
                raise Err("\"perform\" can only be used inside \"async def\" (a function that can pause while an effect is handled)", line)
            var j = pi + 1
            var nm = ""
            if not items[j] or items[j].g or items[j].t != "i":
                raise Err("perform needs the name of an effect, like: perform Ask(\"Name?\")", line)
            nm = items[j].v
            j += 1
            while items[j] and isO(items[j], ".") and items[j + 1] and not items[j + 1].g and items[j + 1].t == "i":
                nm += "." + items[j + 1].v
                j += 2
            var args = []
            if items[j] and items[j].g and items[j].open == "(":
                args = items[j].inner
                j += 1
            items = items.slice(0, pi).concat([grp("(", [tk("await", "i"), tk("__perform", "i"), grp("(", [tk(JSON.stringify(nm), "s"), tk(","), grp("[", args)])])], items.slice(j))
        if not curAsync and findW(items, "await") >= 0:
            raise Err("\"await\" can only be used inside \"async def\"", line)
        # a if c else b
        ifi = -1
        cfor var i = 1; i < items.length; i += 1:
            if isW(items[i], "if"):
                ifi = i
                break
        if ifi > 0:
            var ei = findW(items, "else", ifi + 1)
            if ei > 0:
                return [grp("(", seg(items.slice(ifi + 1, ei), line)), tk("?"), grp("(", seg(items.slice(0, ifi), line)), tk(":"), grp("(", seg(items.slice(ei + 1), line))]
        a = []
        cfor i = 0; i < items.length; i += 1:
            var x = items[i]
            if x.g:
                a.push(x)
                continue
            var nx = items[i + 1]
            if isW(x, "not") and isW(nx, "in"):
                a.push(tk("notin", "i"))
                i += 1
                continue
            if isW(x, "is") and isW(nx, "not"):
                a.push(tk("!=="))
                i += 1
                continue
            if x.t == "i":
                var map = {"and": "&&", "or": "||", "not": "!", "is": "===", "True": "true", "False": "false", "None": "null", "self": "this"}
                if x.v in map:
                    a.push({"t": "i" if regex(r"^[a-z]", "").test(map[x.v]) else "o", "v": map[x.v]})
                    continue
            if x.t == "o" and x.v == "==":
                a.push(tk("==="))
                continue
            if x.t == "o" and x.v == "!=":
                a.push(tk("!=="))
                continue
            a.push(x)
        # x in y  ->  __in(x, y)
        cfor i = 0; i < a.length; i += 1:
            if a[i].g or a[i].t != "i" or a[i].v != "in" and a[i].v != "notin":
                continue
            var s = i - 1
            while s >= 0 and not (not a[s].g and a[s].t == "o" and LOGIC[a[s].v]):
                s -= 1
            var e = i + 1
            while e < a.length and not (not a[e].g and a[e].t == "o" and LOGIC[a[e].v]):
                e += 1
            var call = [tk("__in", "i"), grp("(", a.slice(s + 1, i).concat([tk(",")], a.slice(i + 1, e)))]
            if a[i].v == "notin":
                call.unshift(tk("!"))
            a = a.slice(0, s + 1).concat([grp("(", call)], a.slice(e))
            i = s + 1
        return a
    def toks2js(tokens):
        s = ""
        def each_x_3(x):
            s += (" " if s and not regex(r"[(\[.]$", "").test(s) and x.v != "." and x.v != ")" and x.v != "]" and x.v != "," and x.v != "(" and x.v != "[" else ("" if (x.v == "(" or x.v == "[") and regex(r"[A-Za-z0-9_$\)\]]$", "").test(s) else "")) + x.v
        tokens.forEach(each_x_3)
        return s
    def jsOf(tokens, line):
        def map_x(x):
            return x.v
        return flat(walk(build(tokens, line), line)).map(map_x).join(" ")
    def exprText(text, line):
        return jsOf(tokenize(text, line), line)
    # a comma list on the right of "=" or after "return" is an array (a tuple)
    def valueJs(tokens, line):
        items = walk(build(tokens, line), line)
        parts = splitTop(items, ",")
        if parts.length > 1:
            def map_x_2(x):
                return x.v
            return "[" + flat(items).map(map_x_2).join(" ") + "]"
        def map_x_3(x):
            return x.v
        return flat(items).map(map_x_3).join(" ")
    # ----- statements -----
    def depthSplit(toks, pred):
        d = 0
        cfor var i = 0; i < toks.length; i += 1:
            var x = toks[i]
            if x.t == "o":
                if x.v == "(" or x.v == "[" or x.v == "{":
                    d += 1
                elif x.v == ")" or x.v == "]" or x.v == "}":
                    d -= 1
            if d == 0 and pred(x, i):
                return i
        return -1
    AUG = {"+=": 1, "-=": 1, "*=": 1, "/=": 1, "%=": 1, "**=": 1, "&=": 1, "|=": 1, "^=": 1, "<<=": 1, ">>=": 1, "??=": 1}
    def splitAssign(toks):
        first = toks[0]
        if first and first.t == "i" and regex(r"^(let|const|var|return|raise|assert|del)$", "").test(first.v):
            return None
        idx = []
        d = 0
        cfor var i = 0; i < toks.length; i += 1:
            var x = toks[i]
            if x.t == "o":
                if "([{".indexOf(x.v) >= 0:
                    d += 1
                elif ")]}".indexOf(x.v) >= 0:
                    d -= 1
                elif d == 0 and x.v == "=":
                    idx.push(i)
        if idx.length:
            var tg = []
            var prev = 0
            def each_j(j):
                tg.push(toks.slice(prev, j))
                prev = j + 1
            idx.forEach(each_j)
            return {"targets": tg, "rhs": toks.slice(prev)}
        def depth_split_fn_x(x, j):
            return j > 0 and x.t == "o" and AUG[x.v]
        ai = depthSplit(toks, depth_split_fn_x)
        if ai > 0:
            return {"aug": toks[ai].v, "targets": [toks.slice(0, ai)], "rhs": toks.slice(ai + 1)}
        return None
    def targetNames(tg):
        names = []
        parts = splitTop(build(tg, 0), ",")
        def each_p(p):
            if p.length == 1 and not p[0].g and p[0].t == "i" and not regex(r"^(this|self)$", "").test(p[0].v):
                names.push(p[0].v)
            elif p.length == 1 and p[0].g and p[0].open == "[":
                names = names.concat(targetNames(flat(p[0].inner)))
        parts.forEach(each_p)
        return names
    def kindOf(node):
        t = node.toks
        a = t[0]
        if not a or a.t != "i":
            return "stmt"
        if a.v == "async" and isW(t[1], "def"):
            return "def"
        if a.v == "handle" and t[1] and not isO(t[1], "("):
            return "handle"
        if a.v == "on" and t[1] and t[1].t == "i":
            return "on"
        if a.v == "return" and t.length > 1 and isO(t[t.length - 1], ":"):
            return "retc"
        if regex(r"^(def|class|if|elif|else|while|for|try|except|finally|with|function)$", "").test(a.v):
            return "def" if a.v == "function" else a.v
        return "stmt"
    def parseNodes(lines):
        root0 = {"kids": [], "indent": -1}
        stack = [root0]
        def each_l(l):
            node = {"toks": tokenize(l.text, l.line), "indent": l.indent, "line": l.line, "kids": []}
            if not node.toks.length:
                return
            while stack.length > 1 and stack[stack.length - 1].indent >= node.indent:
                stack.pop()
            stack[stack.length - 1].kids.push(node)
            stack.push(node)
        lines.forEach(each_l)
        return root0.kids
    # "if x: do()" on one line: the part after the colon becomes the body
    def splitHead(node):
        k = kindOf(node)
        if k == "stmt":
            return
        def depth_split_fn_x_2(x):
            if isW(x, "lambda"):
                lam += 1
            if isO(x, ":"):
                if lam > 0:
                    lam -= 1
                    return False
                return True
            return False
        lam = 0
        ci = depthSplit(node.toks, depth_split_fn_x_2)
        if ci < 0:
            raise Err("\"" + node.toks[0].v + "\" lines end with a colon (:)", node.line)
        rest = node.toks.slice(ci + 1)
        node.head = node.toks.slice(0, ci)
        if rest.length:
            node.kids.unshift({"toks": rest, "indent": node.indent + 1, "line": node.line, "kids": []})
    def prep(nodes):
        def each_n(n):
            splitHead(n)
            prep(n.kids)
        nodes.forEach(each_n)
    def collect(nodes, acc):
        def each_n_2(n):
            k = kindOf(n)
            if k == "def" or k == "class":
                return
            if k == "handle":
                var hh = n.head
                var ai = hh.length - 2
                if ai > 0 and isW(hh[ai], "as") and hh[ai + 1]:
                    acc[hh[ai + 1].v] = 1
                return
            if k == "stmt":
                var sa = splitAssign(n.toks)
                if sa:
                    def each_tg(tg):
                        def each_nm(nm):
                            acc[nm] = 1
                        targetNames(tg).forEach(each_nm)
                    sa.targets.forEach(each_tg)
                return
            if k == "for":
                var ii = findIn(n.head)
                if ii > 0:
                    def each_nm_2(nm):
                        acc[nm] = 1
                    targetNames(n.head.slice(1, ii)).forEach(each_nm_2)
            collect(n.kids, acc)
        nodes.forEach(each_n_2)
        return acc
    def findIn(head):
        def depth_split_fn_x_3(x):
            return isW(x, "in")
        return depthSplit(head, depth_split_fn_x_3)
    def compile(src, opts):
        opts = opts or {}
        lines = logicalLines(src)
        nodes = parseNodes(lines)
        prep(nodes)
        G = {}
        def each_n_3(n):
            G[n] = 1
        (opts.globals or []).forEach(each_n_3)
        top = collect(nodes, {})
        def each_n_4(n):
            G[n] = 1
        Object.keys(top).forEach(each_n_4)
        def each_n_5(n):
            if (kindOf(n) == "def" or kindOf(n) == "class") and n.head:
                var nm = n.head[2 if isW(n.head[0], "async") else 1]
                if nm:
                    G[nm.v] = 1
        nodes.forEach(each_n_5)
        out = []
        mapL = opts.lineMap or None
        def emit(s, line):
            out.push(s)
            if mapL:
                mapL.push(line)
        def body(kids, env):
            gen(kids, env)
        def gen(nodesL, env):
            cfor var i = 0; i < nodesL.length; i += 1:
                var n = nodesL[i]
                var k = kindOf(n)
                var L = "__L=" + n.line + ";"
                curAsync = env.async != False
                try:
                    if k == "handle":
                        handleBlock(n, env, L)
                        continue
                    if k == "on" or k == "retc":
                        raise Err("\"" + n.toks[0].v + "\" clauses belong inside a \"handle ...:\" block", n.line)
                    if k == "stmt":
                        stmt(n, env)
                        continue
                    if k == "def":
                        fn(n, env)
                        continue
                    if k == "class":
                        cls(n, env)
                        continue
                    if k == "if":
                        emit(L + " if (" + jsOf(n.head.slice(1), n.line) + ") {", n.line)
                        body(n.kids, env)
                        while nodesL[i + 1] and regex(r"^(elif|else)$", "").test(kindOf(nodesL[i + 1])):
                            i += 1
                            var m = nodesL[i]
                            if kindOf(m) == "elif":
                                emit("} else if (" + jsOf(m.head.slice(1), m.line) + ") {", m.line)
                            else:
                                emit("} else {", m.line)
                            body(m.kids, env)
                        emit("}", n.line)
                        continue
                    if k == "elif" or k == "else":
                        raise Err("\"" + n.toks[0].v + "\" needs an \"if\" right before it", n.line)
                    if k == "while":
                        emit(L + " while (" + jsOf(n.head.slice(1), n.line) + ") { __tick();", n.line)
                        body(n.kids, env)
                        emit("}", n.line)
                        continue
                    if k == "for":
                        var ii = findIn(n.head)
                        if ii < 2:
                            raise Err("A for loop looks like: for item in items:", n.line)
                        def map_x_4(x):
                            return x.v
                        def map_x_5(x):
                            return x.v
                        var vars = n.head.slice(1, ii)
                        var tgt = "[" + flat(build(vars, n.line)).map(map_x_4).join(" ") + "]" if splitTop(build(vars, n.line), ",").length > 1 else vars.map(map_x_5).join("")
                        emit(L + " for (" + tgt + " of __iter(" + jsOf(n.head.slice(ii + 1), n.line) + ")) { __tick();", n.line)
                        body(n.kids, env)
                        emit("}", n.line)
                        continue
                    if k == "try":
                        emit(L + " try {", n.line)
                        body(n.kids, env)
                        while nodesL[i + 1] and regex(r"^(except|finally)$", "").test(kindOf(nodesL[i + 1])):
                            i += 1
                            var m2 = nodesL[i]
                            if kindOf(m2) == "finally":
                                emit("} finally {", m2.line)
                            else:
                                def find_index_x(x):
                                    return isW(x, "as")
                                var h = m2.head.slice(1)
                                var asI = h.findIndex(find_index_x)
                                var name = "__e"
                                if asI >= 0 and h[asI + 1]:
                                    name = h[asI + 1].v
                                elif h.length == 1 and h[0].t == "i" and not regex(r"^[A-Z]", "").test(h[0].v):
                                    name = h[0].v
                                emit("} catch (" + name + ") {", m2.line)
                            body(m2.kids, env)
                        emit("}", n.line)
                        continue
                    if k == "except" or k == "finally":
                        raise Err("\"" + n.toks[0].v + "\" needs a \"try\" right before it", n.line)
                    if k == "with":
                        raise Err("\"with\" is not used in Wython", n.line)
                except Exception as e:
                    if e.line == None:
                        e.line = n.line
                    raise e
        def openClause(header, ps, kids, env, line):
            pset = {}
            def each_x_4(x):
                pset[x.replace(regex(r"^\.\.\.", ""), "").split(" ")[0]] = 1
            ps.forEach(each_x_4)
            def keep_nm(nm):
                return not pset[nm] and not G[nm] and not (env.locals and env.locals[nm])
            acc = collect(kids, {})
            hoist = Object.keys(acc).filter(keep_nm)
            locals = Object.create(env.locals or None)
            def each_nm_3(nm):
                locals[nm] = 1
            Object.keys(pset).concat(hoist).forEach(each_nm_3)
            emit(header, line)
            if hoist.length:
                emit("let " + hoist.join(", ") + ";", line)
            return {"locals": locals, "cls": False, "async": True}
        # handle greet() as result:  on Ask(prompt, resume): ...   return value: ...
        def handleBlock(n, env, L):
            if env.async == False:
                raise Err("\"handle\" can only be used inside \"async def\" (or at the top of a file)", n.line)
            h = n.head
            target = None
            exprToks = h.slice(1)
            ai = h.length - 2
            if ai > 0 and isW(h[ai], "as") and h[ai + 1]:
                target = h[ai + 1].v
                exprToks = h.slice(1, ai)
            if not exprToks.length:
                raise Err("handle needs something to run, like: handle greet() as result:", n.line)
            emit(L + (target + " = " if target else "") + "await __handle(function () { return " + valueJs(exprToks, n.line) + "; }, {", n.line)
            def each_c(c):
                ck = kindOf(c)
                if ck == "on":
                    var ch = c.head
                    var j = 1
                    var nm = ch[j] and ch[j].v
                    if not nm:
                        raise Err("A clause looks like: on Ask(prompt, resume):", c.line)
                    j += 1
                    while ch[j] and isO(ch[j], ".") and ch[j + 1] and ch[j + 1].t == "i":
                        nm += "." + ch[j + 1].v
                        j += 2
                    var ps = []
                    if ch[j] and isO(ch[j], "("):
                        var d = 0
                        var ci = -1
                        cfor var q = j; q < ch.length; q += 1:
                            if isO(ch[q], "("):
                                d += 1
                            elif isO(ch[q], ")"):
                                d -= 1
                                if d == 0:
                                    ci = q
                                    break
                        if ci < 0:
                            raise Err("A \"(\" is never closed", c.line)
                        ps = params(ch.slice(j + 1, ci), c.line, False)
                    var env2 = openClause(JSON.stringify(nm) + ": async function (" + ps.join(", ") + ") {", ps, c.kids, env, c.line)
                    body(c.kids, env2)
                    emit("},", c.line)
                elif ck == "retc":
                    var vn = c.head[1] and c.head[1].v
                    if not vn or c.head.length != 2:
                        raise Err("The final clause looks like: return value:", c.line)
                    var env3 = openClause("\"__return\": async function (" + vn + ") {", [vn], c.kids, env, c.line)
                    body(c.kids, env3)
                    emit("},", c.line)
                else:
                    raise Err("Inside \"handle\" write \"on Effect(args, resume):\" clauses and an optional \"return value:\" clause", c.line)
            n.kids.forEach(each_c)
            emit("});", n.line)
        def params(toks, line, inClass):
            parts = splitTop(build(toks, line), ",")
            res = []
            def each_p_2(p):
                if not p.length:
                    return
                f = flat(p)
                name = f[0] and f[0].v
                if name == "self" and inClass:
                    return
                if name == "*" and f[1]:
                    res.push("..." + f[1].v)
                    return
                if name == "**":
                    raise Err("Parameters with ** are not used in Wython", line)
                def find_index_x_2(x):
                    return x.t == "o" and x.v == ":"
                def find_index_x_3(x):
                    return x.t == "o" and x.v == "="
                colon = f.findIndex(find_index_x_2)
                eq = f.findIndex(find_index_x_3)
                def map_x_6(x):
                    return x.v
                core = f.slice(0, colon if colon >= 0 and (eq < 0 or colon < eq) else (eq if eq >= 0 else f.length)).map(map_x_6).join("")
                res.push(core + " = " + valueJs(f.slice(eq + 1), line) if eq >= 0 else core)
            parts.forEach(each_p_2)
            return res
        def fn(n, env):
            h = n.head
            isAsync = isW(h[0], "async")
            p = 2 if isAsync else 1
            name = h[p] and h[p].v
            if not name or not h[p + 1] or not isO(h[p + 1], "("):
                raise Err("A function looks like: def name(a, b):", n.line)
            def depth_split_fn_x_4(x, j):
                return j > 0 and isO(x, ")")
            close = depthSplit(h.slice(p + 1), depth_split_fn_x_4)
            # find the matching paren index (depthSplit counts from depth 0 at "(" so look manually)
            d = 0
            ci = -1
            cfor var j = p + 1; j < h.length; j += 1:
                if isO(h[j], "("):
                    d += 1
                elif isO(h[j], ")"):
                    d -= 1
                    if d == 0:
                        ci = j
                        break
            if ci < 0:
                raise Err("A \"(\" is never closed", n.line)
            ps = params(h.slice(p + 2, ci), n.line, env.cls)
            pset = {}
            def each_x_5(x):
                pset[x.replace(regex(r"^\.\.\.", ""), "").split(" ")[0]] = 1
            ps.forEach(each_x_5)
            def keep_nm_2(nm):
                return not pset[nm] and not G[nm] and not (env.locals and env.locals[nm])
            hoistAcc = collect(n.kids, {})
            hoist = Object.keys(hoistAcc).filter(keep_nm_2)
            locals = Object.create(env.locals or None)
            def each_nm_4(nm):
                locals[nm] = 1
            Object.keys(pset).concat(hoist).forEach(each_nm_4)
            env2 = {"locals": locals, "cls": False, "async": isAsync, "fnDepth": (env.fnDepth or 0) + 1}
            head = "async " if isAsync else ""
            if env.cls:
                emit(("async " if isAsync else "") + ("constructor" if name == "__init__" else name) + "(" + ps.join(", ") + ") {", n.line)
            elif not env.locals:
                emit("S." + name + " = " + head + "function " + name + "(" + ps.join(", ") + ") {", n.line)
            else:
                emit(head + "function " + name + "(" + ps.join(", ") + ") {", n.line)
            if hoist.length:
                emit("let " + hoist.join(", ") + ";", n.line)
            body(n.kids, env2)
            emit("}" if env.cls or env.locals else "};", n.line)
        def cls(n, env):
            h = n.head
            name = h[1] and h[1].v
            base = None
            if not name:
                raise Err("A class looks like: class Name:", n.line)
            if h[2] and isO(h[2], "(") and h[3] and not isO(h[3], ")"):
                base = h[3].v
            emit(("var " + name + " = " if env.locals else "S." + name + " = ") + "__cls(class " + name + (" extends " + base if base else "") + " {", n.line)
            def each_m(m):
                mk = kindOf(m)
                if mk == "def":
                    fn(m, {"locals": env.locals or None, "cls": True})
                elif mk == "stmt":
                    var sa = splitAssign(m.toks)
                    if sa and not sa.aug and sa.targets.length == 1:
                        emit(jsOf(sa.targets[0], m.line) + " = " + valueJs(sa.rhs, m.line) + ";", m.line)
                    elif not isW(m.toks[0], "pass"):
                        raise Err("Inside a class write \"def\" methods or \"name = value\" lines", m.line)
                else:
                    raise Err("Inside a class write \"def\" methods or \"name = value\" lines", m.line)
            n.kids.forEach(each_m)
            emit("});", n.line)
        def stmt(n, env):
            t = n.toks
            a = t[0]
            L = "__L=" + n.line + "; "
            if a.t == "i":
                switch a.v:
                    case "pass", "global", "nonlocal":
                        return
                    case "effect":
                        if t[1] and t[1].t == "i" and not (t[2] and isO(t[2], "=")):
                            var en = t[1].v
                            var k2 = 2
                            while t[k2] and isO(t[k2], ".") and t[k2 + 1] and t[k2 + 1].t == "i":
                                en += "." + t[k2 + 1].v
                                k2 += 2
                            var ep = []
                            if t[k2] and isO(t[k2], "("):
                                var dd = 0
                                var ce = -1
                                cfor var z = k2; z < t.length; z += 1:
                                    if isO(t[z], "("):
                                        dd += 1
                                    elif isO(t[z], ")"):
                                        dd -= 1
                                        if dd == 0:
                                            ce = z
                                            break
                                if ce < 0:
                                    raise Err("A \"(\" is never closed", n.line)
                                def map_x_7(x):
                                    return x.split(" ")[0]
                                ep = params(t.slice(k2 + 1, ce), n.line, False).map(map_x_7)
                            emit(L + "__effect(" + JSON.stringify(en) + ", " + JSON.stringify(ep) + ");", n.line)
                            return
                        break
                    case "break", "continue":
                        emit(a.v + ";", n.line)
                        return
                    case "import", "from":
                        raise Err("Wython has nothing to import: everything you need is already here", n.line)
                    case "return":
                        emit(L + "return " + (valueJs(t.slice(1), n.line) if t.length > 1 else "") + ";", n.line)
                        return
                    case "raise":
                        emit(L + "throw " + (jsOf(t.slice(1), n.line) if t.length > 1 else "__e") + ";", n.line)
                        return
                    case "assert":
                        emit(L + "if (!(" + jsOf(t.slice(1), n.line) + ")) throw new Error(\"Assertion failed\");", n.line)
                        return
                    case "del":
                        raise Err("\"del\" is not used in Wython: write delete obj.key for an object key", n.line)
                    case "let", "const", "var":
                        def map_x_8(x):
                            return x.v
                        emit(L + t.map(map_x_8).join(" ") + ";", n.line)
                        return
            sa = splitAssign(t)
            if sa:
                var rhs = valueJs(sa.rhs, n.line)
                if sa.aug:
                    emit(L + jsOf(sa.targets[0], n.line) + " " + sa.aug + " " + rhs + ";", n.line)
                    return
                def map_tg(tg):
                    parts = splitTop(build(tg, n.line), ",")
                    def map_x_9(x):
                        return x.v
                    return "[" + flat(walk(build(tg, n.line), n.line)).map(map_x_9).join(" ") + "]" if parts.length > 1 else jsOf(tg, n.line)
                var tgs = sa.targets.map(map_tg)
                emit(L + tgs.join(" = ") + " = " + rhs + ";", n.line)
                return
            emit(L + valueJs(t, n.line) + ";", n.line)
        gen(nodes, {"locals": None, "cls": False, "async": True})
        names = Object.keys(G)
        return {"js": "__g(" + JSON.stringify(names) + ");\n" + out.join("\n"), "globals": names, "lineOffset": 1}
    # a Node-only check: does the JavaScript parse? (the browser leaves this to the sealed runner)
    def verify(js_):
        try:
            # eslint-disable-next-line no-new-func
            new Function("S", "B", "with(S){with(B){ (async function(){" + js_ + "\n}) }}")
            return ""
        except Exception as e:
            return String(e.message if e and e.message else e)
    root.WY = {"compile": compile, "verify": verify, "version": 1}
fn_root_nnut(window if typeof(window) != "undefined" else globalThis)
