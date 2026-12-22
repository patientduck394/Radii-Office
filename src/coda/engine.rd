# radix: js
# Coda engine (Unlicense / CC0). A coding toolbox, not a language model: everything here is deterministic and checkable.
# tokenize -> lint -> explain -> complexity -> errors -> tests -> run.
def _cbk0ey_1(root):
    js("'use strict'")
    # =============================================================== tokenizer (JavaScript)
    KW = new Set("break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof let new return super switch this throw try typeof var void while with yield async await of static get set".split(" "))
    def tokenize(src):
        out = []
        i = 0
        line = 1
        n = src.length
        prev = None
        @arrow
        def _cbk0ey_2(t, v, l):
            k = {"t": t, "v": v, "line": line if (l == None) else l}
            out.push(k)
            if t != "com":
                prev = k
        push = _cbk0ey_2
        regexOk = lambda: ((not prev) or ((prev.t == "punc") and (not regex("^[)\\]}]$", "").test(prev.v)))) or ((prev.t == "kw") and regex("^(return|typeof|case|in|of|delete|void|throw|new|else|do|yield|await)$", "").test(prev.v))
        while i < n:
            const c = src[i]
            if c == "\n":
                line += 1
                i += 1
                continue
            if regex("\\s", "").test(c):
                i += 1
                continue
            if (c == "/") and (src[i + 1] == "/"):
                let j = i
                while (j < n) and (src[j] != "\n"):
                    j += 1
                push("com", src.slice(i, j))
                i = j
                continue
            if (c == "/") and (src[i + 1] == "*"):
                let j = src.indexOf("*/", i + 2)
                j = n if (j < 0) else (j + 2)
                const l0 = line
                push("com", src.slice(i, j), l0)
                line += (src.slice(i, j).match(regex("\\n", "g")) or []).length
                i = j
                continue
            if (c == "\"") or (c == "'"):
                let j = i + 1
                while ((j < n) and (src[j] != c)) and (src[j] != "\n"):
                    if src[j] == "\\":
                        j += 1
                    j += 1
                push("str", src.slice(i, j + 1))
                i = j + 1
                continue
            if c == "`":
                let j = i + 1
                let d = 0
                const l0 = line
                while j < n:
                    if src[j] == "\\":
                        j += 2
                        continue
                    if src[j] == "\n":
                        line += 1
                    if (src[j] == "$") and (src[j + 1] == "{"):
                        d += 1
                        j += 2
                        continue
                    if (src[j] == "}") and d:
                        d -= 1
                        j += 1
                        continue
                    if (src[j] == "`") and (not d):
                        break
                    j += 1
                push("tpl", src.slice(i, j + 1), l0)
                i = j + 1
                continue
            if regex("[0-9]", "").test(c) or ((c == ".") and regex("[0-9]", "").test(src[i + 1] or "")):
                let j = i
                while (j < n) and regex("[0-9a-fA-FxXoObBeE_.n]", "").test(src[j]):
                    if ((src[j] == "e") or (src[j] == "E")) and regex("[+-]", "").test(src[j + 1] or ""):
                        j += 1
                    j += 1
                push("num", src.slice(i, j))
                i = j
                continue
            if regex("[A-Za-z_$]", "").test(c):
                let j = i
                while (j < n) and regex("[\\w$]", "").test(src[j]):
                    j += 1
                const w = src.slice(i, j)
                push("kw" if KW.has(w) else "id", w)
                i = j
                continue
            if (c == "/") and regexOk():
                let j = i + 1
                let cls = False
                while (j < n) and (src[j] != "\n"):
                    if src[j] == "\\":
                        j += 2
                        continue
                    if src[j] == "[":
                        cls = True
                    elif src[j] == "]":
                        cls = False
                    elif (src[j] == "/") and (not cls):
                        break
                    j += 1
                if src[j] == "/":
                    j += 1
                    while regex("[a-z]", "i").test(src[j] or ""):
                        j += 1
                    push("re", src.slice(i, j))
                    i = j
                    continue
            const P3 = ["===", "!==", "**=", "...", ">>>", "<<=", ">>=", "&&=", "||=", "??="]
            const P2 = ["=>", "==", "!=", "<=", ">=", "&&", "||", "??", "?.", "++", "--", "+=", "-=", "*=", "/=", "%=", "**", "<<", ">>", "&=", "|=", "^="]
            const s3 = src.substr(i, 3)
            const s2 = src.substr(i, 2)
            if P3.indexOf(s3) >= 0:
                push("punc", s3)
                i += 3
            elif P2.indexOf(s2) >= 0:
                push("punc", s2)
                i += 2
            else:
                push("punc", c)
                i += 1
        return out
    sig = lambda toks: toks.filter(lambda t: t.t != "com")
    # =============================================================== declarations and scopes (good enough, not a full parser)
    GLOBALS = new Set("true false null undefined NaN Infinity globalThis window document console Math JSON Date Array Object String Number Boolean Symbol BigInt Map Set WeakMap WeakSet Promise Proxy Reflect RegExp Error TypeError RangeError SyntaxError EvalError ReferenceError URIError parseInt parseFloat isNaN isFinite setTimeout setInterval clearTimeout clearInterval requestAnimationFrame cancelAnimationFrame fetch localStorage sessionStorage navigator location history alert confirm prompt performance structuredClone queueMicrotask atob btoa Intl URL URLSearchParams FormData Headers Request Response AbortController Blob File FileReader Worker WebSocket Event CustomEvent MutationObserver IntersectionObserver ResizeObserver Image Audio Uint8Array Int8Array Uint16Array Int16Array Uint32Array Int32Array Float32Array Float64Array ArrayBuffer DataView TextEncoder TextDecoder crypto require module exports process Buffer __dirname __filename arguments encodeURIComponent decodeURIComponent encodeURI decodeURI escape unescape eval HTMLElement Node Element self top parent frames screen getComputedStyle matchMedia innerWidth innerHeight scrollTo open close print postMessage AudioContext Notification indexedDB caches isNaN".split(" "))
    def declared(tk):
        d = new Map()
        # name -> {line, kind, uses}
        @arrow
        def _cbk0ey_3(name, line, kind):
            if not d.has(name):
                d.set(name, {"line": line, "kind": kind})
        add = _cbk0ey_3
        cfor let i = 0; i < tk.length; i += 1:
            const t = tk[i]
            if (t.t == "kw") and (((t.v == "const") or (t.v == "let")) or (t.v == "var")):
                let j = i + 1
                let depth = 0
                cfor ; j < tk.length; j += 1:
                    const x = tk[j]
                    if ((x.v == "{") or (x.v == "[")) or (x.v == "("):
                        depth += 1
                    elif ((x.v == "}") or (x.v == "]")) or (x.v == ")"):
                        depth -= 1
                        if depth < 0:
                            break
                    if (depth == 0) and ((((x.v == "=") or (x.v == ";")) or (x.v == "of")) or (x.v == "in")):
                        break
                    if ((x.t == "id") and (not (tk[j - 1] and (tk[j - 1].v == ".")))) and (not (((tk[j + 1] and (tk[j + 1].v == ":")) and (depth > 0)) and (tk[j - 1].v != "="))):
                        add(x.v, x.line, t.v)
                    if (depth == 0) and (x.v == ","):
                        # next declarator
                        pass
                # later declarators: const a = 1, b = 2
                let dd = 0
                cfor let k = j; k < tk.length; k += 1:
                    const x = tk[k]
                    if ("([{".indexOf(x.v) >= 0) and (x.t == "punc"):
                        dd += 1
                    elif (")]}".indexOf(x.v) >= 0) and (x.t == "punc"):
                        dd -= 1
                        if dd < 0:
                            break
                    elif (dd == 0) and (x.v == ";"):
                        break
                    elif (((((dd == 0) and (x.v == ",")) and tk[k + 1]) and (tk[k + 1].t == "id")) and tk[k + 2]) and (((tk[k + 2].v == "=") or (tk[k + 2].v == ",")) or (tk[k + 2].v == ";")):
                        add(tk[k + 1].v, tk[k + 1].line, t.v)
                    elif ((dd == 0) and (x.t == "kw")) and regex("^(function|return|if|for|while)$", "").test(x.v):
                        break
            elif (t.t == "kw") and ((t.v == "function") or (t.v == "class")):
                let j = i + 1
                if tk[j] and (tk[j].v == "*"):
                    j += 1
                if tk[j] and (tk[j].t == "id"):
                    add(tk[j].v, tk[j].line, t.v)
                if t.v == "function":
                    const o = tk.findIndex(lambda x, k: (k >= j) and (x.v == "("))
                    if o >= 0:
                        params(tk, o, add)
            elif t.v == "=>":
                const b = tk[i - 1]
                if b and (b.t == "id"):
                    add(b.v, b.line, "param")
                elif b and (b.v == ")"):
                    let k = i - 1
                    let dep = 0
                    cfor ; k >= 0; k -= 1:
                        if tk[k].v == ")":
                            dep += 1
                        elif tk[k].v == "(":
                            dep -= 1
                            if not dep:
                                break
                    if k >= 0:
                        params(tk, k, add)
            elif (((((t.t == "kw") and (t.v == "catch")) and tk[i + 1]) and (tk[i + 1].v == "(")) and tk[i + 2]) and (tk[i + 2].t == "id"):
                add(tk[i + 2].v, tk[i + 2].line, "catch")
            elif (t.t == "kw") and (t.v == "import"):
                cfor let j = i + 1; ((j < tk.length) and (tk[j].v != ";")) and (tk[j].t != "str"); j += 1:
                    if ((tk[j].t == "id") and (tk[j].v != "from")) and (tk[j].v != "as"):
                        add(tk[j].v, tk[j].line, "import")
            elif (((((t.t == "id") and tk[i + 1]) and (tk[i + 1].v == "(")) and tk[i - 1]) and (["{", "}", ";", ",", "static", "async", "get", "set", "*"].indexOf(tk[i - 1].v) >= 0)) or ((((((t.t == "id") and tk[i + 1]) and (tk[i + 1].v == "(")) and tk[i - 1]) and (tk[i - 1].t == "id")) and ((((tk[i - 1].v == "static") or (tk[i - 1].v == "async")) or (tk[i - 1].v == "get")) or (tk[i - 1].v == "set"))):
                # method shorthand: name(args) {  -> its params
                let dep = 0
                let k = i + 1
                cfor ; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                if tk[k + 1] and (tk[k + 1].v == "{"):
                    params(tk, i + 1, add)
        return d
    def params(tk, open, add):
        dep = 0
        cfor let k = open; k < tk.length; k += 1:
            const x = tk[k]
            if ((x.v == "(") or (x.v == "[")) or (x.v == "{"):
                dep += 1
            elif ((x.v == ")") or (x.v == "]")) or (x.v == "}"):
                dep -= 1
                if dep == 0:
                    break
            elif ((x.t == "id") and (not (tk[k - 1] and (tk[k - 1].v == "=")))) and (not ((tk[k + 1] and (tk[k + 1].v == ":")) and (dep > 1))):
                add(x.v, x.line, "param")
    # =============================================================== lint (JavaScript)
    def lintJS(src):
        all = tokenize(src)
        tk = sig(all)
        issues = []
        lines = src.split("\n")
        I = lambda line, sev, rule, msg, fix: issues.push({"line": line, "sev": sev, "rule": rule, "msg": msg, "fix": fix or None})
        decl = declared(tk)
        uses = new Map()
        @arrow
        def _cbk0ey_4(t, i):
            if t.t == "id":
                const prev = tk[i - 1]
                if prev and ((prev.v == ".") or (prev.v == "?.")):
                    return
                uses.set(t.v, (uses.get(t.v) or 0) + 1)
        tk.forEach(_cbk0ey_4)
        # unused variables
        @arrow
        def _cbk0ey_5(info, name):
            if (not regex("^(const|let|var)$", "").test(info.kind)) or name.startsWith("_"):
                return
            di = tk.findIndex(lambda x, k: (((x.v == name) and (x.line == info.line)) and tk[k + 1]) and (tk[k + 1].v == "="))
            if di >= 0:
                let q = di + 2
                if tk[q] and (tk[q].v == "async"):
                    q += 1
                const t0 = tk[q]
                if t0 and ((t0.v == "function") or (((t0.t == "id") and tk[q + 1]) and (tk[q + 1].v == "=>"))):
                    return
                if t0 and (t0.v == "("):
                    let d = 0
                    let e = q
                    cfor ; e < tk.length; e += 1:
                        if tk[e].v == "(":
                            d += 1
                        elif tk[e].v == ")":
                            d -= 1
                            if not d:
                                break
                    if tk[e + 1] and (tk[e + 1].v == "=>"):
                        return
            if (uses.get(name) or 0) <= 1:
                I(info.line, "warn", "unused", ("\"" + name) + "\" is declared but never used", None)
        decl.forEach(_cbk0ey_5)
        # possibly undefined names
        seenUndef = new Set()
        @arrow
        def _cbk0ey_6(t, i):
            if (((t.t != "id") or decl.has(t.v)) or GLOBALS.has(t.v)) or seenUndef.has(t.v):
                return
            pv = tk[i - 1]
            nx = tk[i + 1]
            if pv and ((pv.v == ".") or (pv.v == "?.")):
                return
            if nx and (nx.v == ":"):
                return
            # object key or label
            if pv and ((((pv.t == "kw") and regex("^(function|class|get|set|static|async|of)$", "").test(pv.v)) and nx) and (nx.v != "(")):
                return
            if ((nx and (nx.v == "(")) and pv) and (((((pv.v == "{") or (pv.v == ",")) or (pv.v == "}")) or (pv.v == ";")) or ((pv.t == "kw") and regex("^(async|get|set|static)$", "").test(pv.v))):
                # maybe a method definition
                let dep = 0
                let k = i + 1
                cfor ; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                if tk[k + 1] and (tk[k + 1].v == "{"):
                    return
            if ((nx and (nx.v == "=")) and pv) and ((pv.v == "{") or (pv.v == ",")):
                return
            # shorthand default in a pattern
            if ((pv and (pv.v == "{")) and nx) and ((nx.v == ",") or (nx.v == "}")):
                return
            # shorthand property (could also be a destructure): not sure
            seenUndef.add(t.v)
            I(t.line, "warn", "undefined", ("\"" + t.v) + "\" is used but I cannot find where it is defined (a typo?)", None)
        tk.forEach(_cbk0ey_6)
        @arrow
        def _cbk0ey_7(t, i):
            nx = tk[i + 1]
            pv = tk[i - 1]
            if (t.v == "==") or (t.v == "!="):
                if (not (nx and (nx.v == "null"))) and (not (pv and (pv.v == "null"))):
                    I(t.line, "warn", "eqeq", ((("Use " + t.v) + "= instead of ") + t.v) + ", it does not convert types behind your back", {"kind": "replace", "line": t.line, "from": t.v, "to": t.v + "="})
            if (t.t == "kw") and (t.v == "var"):
                I(t.line, "info", "var", "Prefer let or const over var (var ignores block scopes)", {"kind": "replace", "line": t.line, "from": "var ", "to": "let "})
            if ((t.v == "parseInt") and nx) and (nx.v == "("):
                let dep = 0
                let commas = 0
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    elif (dep == 1) and (tk[k].v == ","):
                        commas += 1
                if not commas:
                    I(t.line, "info", "radix", "parseInt works better with a radix: parseInt(x, 10)", None)
            if (((t.t == "id") and (t.v == "eval")) and nx) and (nx.v == "("):
                I(t.line, "error", "eval", "eval runs any text as code. It is slow and unsafe, use JSON.parse or a function instead", None)
            if ((((t.v == "innerHTML") and nx) and (nx.v == "=")) and tk[i + 2]) and (tk[i + 2].t != "str"):
                I(t.line, "warn", "xss", "Setting innerHTML from a variable can run attacker code (XSS). Use textContent, or clean the text first", None)
            if ((((t.v == "console") and nx) and (nx.v == ".")) and tk[i + 2]) and regex("^(log|debug)$", "").test(tk[i + 2].v):
                I(t.line, "info", "console", ("console." + tk[i + 2].v) + " left in the code", {"kind": "dropline", "line": t.line})
            if ((((t.v == "===") or (t.v == "==")) or (t.v == "!==")) or (t.v == "!=")) and ((nx and (nx.v == "NaN")) or (pv and (pv.v == "NaN"))):
                I(t.line, "error", "nan", "Nothing equals NaN, not even NaN. Use Number.isNaN(x)", None)
            if (((t.t == "kw") and ((t.v == "if") or (t.v == "while"))) and nx) and (nx.v == "("):
                let dep = 0
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    elif (dep == 1) and (tk[k].v == "="):
                        I(t.line, "error", "assign", ("A single = inside " + t.v) + " (...) assigns a value. Did you mean === ?", None)
                        break
            if (t.t == "kw") and (t.v == "catch"):
                const o = tk.findIndex(lambda x, k: (k > i) and (x.v == "{"))
                if ((o >= 0) and tk[o + 1]) and (tk[o + 1].v == "}"):
                    I(t.line, "warn", "emptycatch", "An empty catch hides errors. At least log them", None)
            if ((((((t.v == ".") and nx) and (nx.v == "forEach")) and tk[i + 2]) and (tk[i + 2].v == "(")) and tk[i + 3]) and (tk[i + 3].v == "async"):
                I(t.line, "warn", "asyncforeach", "forEach does not wait for async callbacks. Use for...of with await, or Promise.all(list.map(...))", None)
            if (((t.t == "kw") and (t.v == "for")) and nx) and (nx.v == "("):
                let dep = 0
                let hdr = []
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    hdr.push(tk[k].v)
                const h = hdr.join(" ")
                if regex("<=\\s*\\w+\\s*\\.\\s*length", "").test(h):
                    I(t.line, "error", "offbyone", "i <= list.length runs one step too far (indexes stop at length - 1). Use <", {"kind": "replace", "line": t.line, "from": "<=", "to": "<"})
            if (((((((t.t == "kw") and (t.v == "while")) and nx) and (nx.v == "(")) and tk[i + 2]) and (tk[i + 2].v == "true")) and tk[i + 3]) and (tk[i + 3].v == ")"):
                let o = i + 4
                let dep = 0
                let found = False
                if tk[o] and (tk[o].v == "{"):
                    cfor let k = o; k < tk.length; k += 1:
                        if tk[k].v == "{":
                            dep += 1
                        elif tk[k].v == "}":
                            dep -= 1
                            if not dep:
                                break
                        elif (tk[k].t == "kw") and regex("^(break|return|throw)$", "").test(tk[k].v):
                            found = True
                    if not found:
                        I(t.line, "error", "infinite", "while (true) with no break or return inside will never stop", None)
            if (t.t == "kw") and ((((t.v == "return") or (t.v == "throw")) or (t.v == "break")) or (t.v == "continue")):
                let k = i + 1
                let dep = 0
                cfor ; k < tk.length; k += 1:
                    if ("([{".indexOf(tk[k].v) >= 0) and (tk[k].t == "punc"):
                        dep += 1
                    elif (")]}".indexOf(tk[k].v) >= 0) and (tk[k].t == "punc"):
                        dep -= 1
                        if dep < 0:
                            break
                    elif (dep == 0) and (tk[k].v == ";"):
                        break
                    elif ((((dep == 0) and (tk[k].line > t.line)) and (not regex("^[.+\\-*/&|?:,]", "").test(tk[k].v))) and (tk[k - 1].v != ",")) and (not regex("^[.+\\-*/&|?:=]", "").test(tk[k - 1].v)):
                        k -= 1
                        break
                const after = tk[k + 1]
                if ((after and (after.v != "}")) and (not ((after.t == "kw") and regex("^(case|default|else|catch|finally)$", "").test(after.v)))) and (after.line > t.line):
                    I(after.line, "warn", "unreachable", "This code can never run, it comes after " + t.v, None)
            if ((((t.t == "id") and regex("^(fetch|readFile|writeFile|sleep|delay)$", "").test(t.v)) and nx) and (nx.v == "(")) and (not (pv and ((((pv.v == "await") or (pv.v == "return")) or (pv.v == ".")) or (pv.v == "=>")))):
                # inside an async function and not awaited/returned/chained?
                let k = i
                while (k >= 0) and (not ((tk[k].t == "kw") and (tk[k].v == "async"))):
                    if ((tk[k].t == "kw") and (tk[k].v == "function")) and (not (tk[k - 1] and (tk[k - 1].v == "async"))):
                        break
                    k -= 1
                if (k >= 0) and (tk[k].v == "async"):
                    let dep = 0
                    let e = i + 1
                    cfor ; e < tk.length; e += 1:
                        if tk[e].v == "(":
                            dep += 1
                        elif tk[e].v == ")":
                            dep -= 1
                            if not dep:
                                break
                    const after2 = tk[e + 1]
                    if (not (after2 and (after2.v == "."))) and (not (pv and (((pv.v == "=") or (pv.v == "(")) or (pv.v == ",")))):
                        I(t.line, "warn", "noawait", t.v + "(...) returns a promise. Put await in front of it or the next line runs too early", None)
                    elif pv and (pv.v == "="):
                        I(t.line, "warn", "noawait", t.v + "(...) returns a promise, so this variable holds a promise, not the data. Add await", None)
            if (((((((((((t.t == "kw") and (t.v == "new")) and nx) and (nx.v == "Array")) and tk[i + 2]) and (tk[i + 2].v == "(")) and tk[i + 4]) and (tk[i + 4].v == ")")) and tk[i + 5]) and (tk[i + 5].v == ".")) and tk[i + 6]) and regex("^(map|forEach|filter)$", "").test(tk[i + 6].v):
                I(t.line, "warn", "emptyarr", ("new Array(n)." + tk[i + 6].v) + " skips the empty slots. Use Array.from({ length: n }, ...) or fill(0) first", None)
        tk.forEach(_cbk0ey_7)
        # brackets balance
        stack = []
        pairs = {")": "(", "]": "[", "}": "{"}
        for t in tk:
            if t.t != "punc":
                continue
            if "([{".indexOf(t.v) >= 0:
                stack.push(t)
            elif pairs[t.v]:
                const o = stack.pop()
                if (not o) or (o.v != pairs[t.v]):
                    I(t.line, "error", "brackets", ("This " + t.v) + " does not match an opening bracket", None)
                    break
        if stack.length:
            const o = stack[stack.length - 1]
            I(o.line, "error", "brackets", ("This " + o.v) + " is never closed", None)
        # long lines / TODO
        @arrow
        def _cbk0ey_8(l, i):
            if regex("\\b(TODO|FIXME|XXX)\\b", "").test(l):
                I(i + 1, "info", "todo", "A TODO is left here", None)
        lines.forEach(_cbk0ey_8)
        issues.sort(lambda a, b: a.line - b.line)
        return issues
    def lintPy(src):
        lines = src.split("\n")
        issues = []
        I = lambda line, sev, rule, msg, fix: issues.push({"line": line, "sev": sev, "rule": rule, "msg": msg, "fix": fix or None})
        tabs = lines.some(lambda l: regex("^\\t", "").test(l))
        spaces = lines.some(lambda l: regex("^ +\\S", "").test(l))
        if tabs and spaces:
            I(1, "error", "indent", "Tabs and spaces are mixed for indentation. Python will complain, pick one")
        defined = new Set()
        @arrow
        def _cbk0ey_9(l):
            let m
            js(r"""if ((m = /^\s*def\s+(\w+)/.exec(l))) defined.add(m[1]);""")
            js(r"""if ((m = /^\s*class\s+(\w+)/.exec(l))) defined.add(m[1]);""")
            js(r"""if ((m = /^\s*(\w+)\s*=/.exec(l))) defined.add(m[1]);""")
            js(r"""if ((m = /^\s*(?:import|from)\s+.*?(\w+)\s*$/.exec(l))) defined.add(m[1]);""")
        lines.forEach(_cbk0ey_9)
        @arrow
        def _cbk0ey_10(l, i):
            n = i + 1
            if regex("def\\s+\\w+\\(.*(=\\s*\\[\\]|=\\s*\\{\\}|=\\s*dict\\(\\)|=\\s*list\\(\\))", "").test(l):
                I(n, "error", "mutabledefault", "A mutable default argument ([] or {}) is shared between calls. Use None and create it inside", None)
            if regex("^\\s*except\\s*:", "").test(l):
                I(n, "warn", "bareexcept", "A bare except catches everything, even Ctrl+C. Name the error: except ValueError:", {"kind": "replace", "line": n, "from": "except:", "to": "except Exception:"})
            if regex("[=!]=\\s*None\\b", "").test(l):
                I(n, "warn", "none", "Compare with None using is / is not", {"kind": "replace", "line": n, "from": "== None" if l.match(regex("==\\s*None", "")) else "!= None", "to": "is None" if l.match(regex("==\\s*None", "")) else "is not None"})
            if regex("^\\s*print\\s+[^(\\s=]", "").test(l):
                I(n, "error", "print2", "print needs parentheses in Python 3: print(...)", None)
            if (regex("^\\s*(if|elif|while|for|def|class|else|try|except|finally|with)\\b[^#]*[^:\\s#]\\s*(#.*)?$", "").test(l) and (not regex("[:\\\\,(\\[{]\\s*(#.*)?$", "").test(l))) and (not regex("^\\s*(\\)|\\]|\\})", "").test(l)):
                I(n, "error", "colon", "This line probably needs a colon at the end", None)
            if regex("\\bfor\\s+\\w+\\s+in\\s+range\\(\\s*len\\(", "").test(l):
                I(n, "info", "rangelen", "for i in range(len(x)) can usually be for item in x (or enumerate(x))", None)
            if (regex("\\bopen\\([^)]*\\)", "").test(l) and (not regex("with\\s+open", "").test(l))) and (not regex("^\\s*#", "").test(l)):
                I(n, "info", "withopen", "Use \"with open(...) as f:\" so the file is always closed", None)
            if regex("\\bis\\s+(['\"\\d])", "").test(l):
                I(n, "warn", "isliteral", "Do not use \"is\" with strings or numbers, use ==", None)
            if regex("^\\s*import\\s+\\*|from\\s+\\S+\\s+import\\s+\\*", "").test(l):
                I(n, "info", "star", "import * makes it unclear where names come from", None)
            if regex("\\bpass\\b\\s*$", "").test(l) and regex("except", "").test(lines[i - 1] or ""):
                I(n, "warn", "emptyexcept", "except: pass hides errors", None)
        lines.forEach(_cbk0ey_10)
        return issues.sort(lambda a, b: a.line - b.line)
    guessLang = lambda s: "py" if (regex("^\\s*(def |class \\w+(\\(.*\\))?:|import \\w+\\s*$|from \\w+ import|print\\()", "m").test(s) and (not regex("[;{}]\\s*$", "m").test(s.split("\n").slice(0, 12).join("\n")))) else ("sql" if regex("^\\s*(SELECT|INSERT|UPDATE|DELETE|CREATE|WITH)\\b", "im").test(s) else ("html" if (regex("<\\/?[a-z][\\s\\S]*>", "i").test(s) and regex("<(div|p|html|body|button|span|style|script|h1|ul|a)\\b", "i").test(s)) else ("sh" if (regex("^\\s*#!", "").test(s) or regex("^\\s*(echo|cd|ls|grep|sudo|npm|node)\\s", "m").test(s)) else "js")))
    def lint(src, lang):
        lang = lang or guessLang(src)
        return {"lang": lang, "issues": lintPy(src) if (lang == "py") else (lintJS(src) if (lang == "js") else [])}
    def autofix(src, issues):
        L = src.split("\n")
        drops = new Set()
        n = 0
        @arrow
        def _cbk0ey_11(x):
            f = x.fix
            i = f.line - 1
            if ((f.kind == "replace") and (L[i] != None)) and (L[i].indexOf(f.from) >= 0):
                L[i] = L[i].replace(f.from, f.to)
                n += 1
            elif ((f.kind == "dropline") and (L[i] != None)) and regex("^\\s*console\\.(log|debug)\\(.*\\);?\\s*$", "").test(L[i]):
                drops.add(i)
                n += 1
        issues.filter(lambda x: x.fix).forEach(_cbk0ey_11)
        return {"code": L.filter(lambda _, i: not drops.has(i)).join("\n"), "count": n}
    # =============================================================== explain
    def explainJS(src):
        lines = src.split("\n")
        out = []
        R = [[regex("^\\s*\\/\\/\\s?(.*)$", ""), lambda m: ("A note for people: \"" + m[1]) + "\""], [regex("^\\s*(?:export\\s+)?(?:async\\s+)?function\\s*\\*?\\s*(\\w+)\\s*\\(([^)]*)\\)", ""), lambda m: (("Defines the function " + m[1]) + ((" that takes " + m[2].split(",").map(lambda x: x.trim().replace(regex("=.*", ""), "")).filter(Boolean).join(", ")) if m[2].trim() else " (no inputs)")) + (" (it is async, so it can use await)" if regex("async", "").test(m[0]) else "")], [regex("^\\s*(?:export\\s+)?(const|let|var)\\s+(\\w+)\\s*=\\s*(?:async\\s*)?\\(([^)]*)\\)\\s*=>", ""), lambda m: (("Defines " + m[2]) + ", an arrow function taking ") + (m[3].trim() or "nothing")], [regex("^\\s*(?:export\\s+)?(const|let|var)\\s+(\\w+)\\s*=\\s*(?:async\\s*)?(\\w+)\\s*=>", ""), lambda m: (("Defines " + m[2]) + ", an arrow function taking ") + m[3]], [regex("^\\s*(const|let|var)\\s+\\{([^}]*)\\}\\s*=\\s*(.*?);?\\s*$", ""), lambda m: ((("Pulls " + m[2].trim()) + " out of ") + m[3]) + " into their own variables"], [regex("^\\s*(const|let|var)\\s+\\[([^\\]]*)\\]\\s*=\\s*(.*?);?\\s*$", ""), lambda m: (("Splits the list " + m[3]) + " into the variables ") + m[2].trim()], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*await\\s+(.*?);?\\s*$", ""), lambda m: (("Waits for " + m[3]) + " to finish and keeps the result in ") + m[2]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*new\\s+(\\w+)", ""), lambda m: (("Makes a new " + m[3]) + " called ") + m[2]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*(.+?)\\.map\\(", ""), lambda m: (("Makes " + m[2]) + " by changing every item of ") + m[3]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*(.+?)\\.filter\\(", ""), lambda m: (("Makes " + m[2]) + " by keeping only some items of ") + m[3]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*(.+?)\\.reduce\\(", ""), lambda m: (("Folds every item of " + m[3]) + " into one value, ") + m[2]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*(.+?)\\.sort\\(", ""), lambda m: ((("Sorts " + m[3]) + " into ") + m[2]) + " (note: sort changes the original list too)"], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*\\[\\s*\\]", ""), lambda m: "Starts an empty list called " + m[2]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*\\{\\s*\\}", ""), lambda m: "Starts an empty object called " + m[2]], [regex("^\\s*(const|let|var)\\s+(\\w+)\\s*=\\s*(.+?);?\\s*$", ""), lambda m: (((("Sets " + m[2]) + " to ") + m[3]) + " (it cannot be reassigned)") if (m[1] == "const") else ((("Sets " + m[2]) + " to ") + m[3])], [regex("^\\s*for\\s*\\(\\s*(?:const|let|var)\\s+(\\w+)\\s+of\\s+(.+?)\\)", ""), lambda m: (("Loops over each " + m[1]) + " in ") + m[2]], [regex("^\\s*for\\s*\\(\\s*(?:const|let|var)\\s+(\\w+)\\s+in\\s+(.+?)\\)", ""), lambda m: (("Loops over each key " + m[1]) + " of ") + m[2]], [regex("^\\s*for\\s*\\(\\s*(?:let|var)?\\s*(\\w+)\\s*=\\s*([^;]+);\\s*([^;]+);", ""), lambda m: (((("Counts with " + m[1]) + " starting at ") + m[2].trim()) + " while ") + m[3].trim()], [regex("^\\s*while\\s*\\((.*)\\)", ""), lambda m: "Repeats while " + m[1]], [regex("^\\s*\\}?\\s*else\\s+if\\s*\\((.*)\\)", ""), lambda m: "Otherwise, if " + m[1]], [regex("^\\s*if\\s*\\((.*)\\)\\s*(\\{|return|throw|break|continue)?", ""), lambda m: ("If " + m[1]) + ((", then " + m[2]) if (m[2] and (m[2] != "{")) else ", do this")], [regex("^\\s*\\}?\\s*else\\b", ""), lambda: "Otherwise"], [regex("^\\s*switch\\s*\\((.*)\\)", ""), lambda m: "Picks a branch depending on " + m[1]], [regex("^\\s*case\\s+(.+):", ""), lambda m: "When it is " + m[1]], [regex("^\\s*try\\s*\\{?", ""), lambda: "Tries something that might fail"], [regex("^\\s*\\}?\\s*catch\\s*(?:\\((\\w+)\\))?", ""), lambda m: "If it failed, handles the error" + (((" (named " + m[1]) + ")") if m[1] else "")], [regex("^\\s*\\}?\\s*finally\\b", ""), lambda: "Runs no matter what happened"], [regex("^\\s*return\\s+(.*?);?\\s*$", ""), lambda m: ("Gives back " + m[1]) if m[1] else "Stops the function"], [regex("^\\s*throw\\s+(.*?);?\\s*$", ""), lambda m: "Raises the error " + m[1]], [regex("^\\s*await\\s+(.*?);?\\s*$", ""), lambda m: ("Waits for " + m[1]) + " to finish"], [regex("^\\s*console\\.(log|error|warn)\\((.*)\\);?\\s*$", ""), lambda m: ("Prints " + m[2]) + " to the console"], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\.push\\((.*)\\);?\\s*$", ""), lambda m: (("Adds " + m[2]) + " to the end of ") + m[1]], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\.addEventListener\\(\\s*['\"](\\w+)['\"]", ""), lambda m: ((("When " + m[1]) + " gets a \"") + m[2]) + "\" event, runs the function below"], [regex("^\\s*document\\.querySelector(All)?\\((.*?)\\)", ""), lambda m: ((("Finds " + ("all elements" if m[1] else "the first element")) + " matching ") + m[2]) + " on the page"], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\s*(\\+\\+|--);?\\s*$", ""), lambda m: ("Adds 1 to " if (m[2] == "++") else "Subtracts 1 from ") + m[1]], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\s*([+\\-*\\/%]|\\|\\||&&|\\?\\?)=\\s*(.*?);?\\s*$", ""), lambda m: (((("Updates " + m[1]) + " using ") + m[2]) + " with ") + m[3]], [regex("^\\s*(\\w+(?:\\.\\w+|\\[[^\\]]+\\])*)\\s*=\\s*(.*?);?\\s*$", ""), lambda m: (("Sets " + m[1]) + " to ") + m[2]], [regex("^\\s*import\\s+(.*?)\\s+from\\s+['\"](.*?)['\"]", ""), lambda m: (("Brings in " + m[1]) + " from ") + m[2]], [regex("^\\s*(?:module\\.exports|export\\s+default)\\b", ""), lambda: "Makes this available to other files"], [regex("^\\s*class\\s+(\\w+)(?:\\s+extends\\s+(\\w+))?", ""), lambda m: ("Defines the class " + m[1]) + ((", built on " + m[2]) if m[2] else "")], [regex("^\\s*constructor\\s*\\(([^)]*)\\)", ""), lambda m: "Runs when a new object is made" + ((", taking " + m[1].trim()) if m[1].trim() else "")], [regex("^\\s*(?:async\\s+)?(\\w+)\\s*\\(([^)]*)\\)\\s*\\{\\s*$", ""), lambda m: None if regex("^(if|for|while|switch|catch|function)$", "").test(m[1]) else (("A method called " + m[1]) + ((" taking " + m[2].trim()) if m[2].trim() else ""))], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\((.*)\\);?\\s*$", ""), lambda m: (("Calls " + m[1]) + " with ") + (m[2].trim() or "nothing")]]
        @arrow
        def _cbk0ey_12(l, i):
            if (not l.trim()) or regex("^\\s*[{}()\\];,]+\\s*$", "").test(l):
                return
            for rx, f in R:
                const m = rx.exec(l)
                if m:
                    const t = f(m)
                    if t:
                        out.push({"line": i + 1, "code": l.trim(), "text": t})
                    break
        lines.forEach(_cbk0ey_12)
        return out
    def explainPy(src):
        lines = src.split("\n")
        out = []
        R = [[regex("^\\s*#\\s?(.*)$", ""), lambda m: ("A note for people: \"" + m[1]) + "\""], [regex("^\\s*def\\s+(\\w+)\\s*\\(([^)]*)\\)", ""), lambda m: ("Defines the function " + m[1]) + ((" that takes " + m[2].trim()) if m[2].trim() else " (no inputs)")], [regex("^\\s*class\\s+(\\w+)", ""), lambda m: "Defines the class " + m[1]], [regex("^\\s*for\\s+(\\w+)\\s+in\\s+(.*):", ""), lambda m: (("Loops over each " + m[1]) + " in ") + m[2]], [regex("^\\s*while\\s+(.*):", ""), lambda m: "Repeats while " + m[1]], [regex("^\\s*elif\\s+(.*):", ""), lambda m: "Otherwise, if " + m[1]], [regex("^\\s*if\\s+(.*):", ""), lambda m: "If " + m[1]], [regex("^\\s*else\\s*:", ""), lambda: "Otherwise"], [regex("^\\s*try\\s*:", ""), lambda: "Tries something that might fail"], [regex("^\\s*except\\s*(.*):", ""), lambda m: "If it fails" + ((" with " + m[1]) if m[1] else "")], [regex("^\\s*finally\\s*:", ""), lambda: "Runs no matter what"], [regex("^\\s*with\\s+(.*?)\\s+as\\s+(\\w+)\\s*:", ""), lambda m: ((("Uses " + m[1]) + " as ") + m[2]) + " and cleans up after"], [regex("^\\s*return\\s*(.*)$", ""), lambda m: ("Gives back " + m[1]) if m[1] else "Stops the function"], [regex("^\\s*raise\\s+(.*)$", ""), lambda m: "Raises the error " + m[1]], [regex("^\\s*print\\((.*)\\)\\s*$", ""), lambda m: "Prints " + m[1]], [regex("^\\s*import\\s+(.*)$", ""), lambda m: "Brings in " + m[1]], [regex("^\\s*from\\s+(\\S+)\\s+import\\s+(.*)$", ""), lambda m: (("Brings in " + m[2]) + " from ") + m[1]], [regex("^\\s*(\\w+)\\s*=\\s*\\[(.*)\\s+for\\s+(\\w+)\\s+in\\s+(.*?)(?:\\s+if\\s+(.*))?\\]\\s*$", ""), lambda m: ((((("Builds the list " + m[1]) + " from every ") + m[3]) + " in ") + m[4]) + ((" where " + m[5]) if m[5] else "")], [regex("^\\s*(\\w+)\\s*=\\s*(.*)$", ""), lambda m: (("Sets " + m[1]) + " to ") + m[2]], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\s*([+\\-*\\/]=)\\s*(.*)$", ""), lambda m: (((("Updates " + m[1]) + " with ") + m[2]) + " ") + m[3]], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\((.*)\\)\\s*$", ""), lambda m: (("Calls " + m[1]) + " with ") + (m[2].trim() or "nothing")], [regex("^\\s*@(\\w+)", ""), lambda m: "A decorator: wraps the function below with " + m[1]]]
        @arrow
        def _cbk0ey_13(l, i):
            if not l.trim():
                return
            for rx, f in R:
                const m = rx.exec(l)
                if m:
                    out.push({"line": i + 1, "code": l.trim(), "text": f(m)})
                    break
        lines.forEach(_cbk0ey_13)
        return out
    explain = lambda src, lang: explainPy(src) if ((lang or guessLang(src)) == "py") else explainJS(src)
    # =============================================================== complexity (an honest estimate from the code's shape)
    def complexity(src):
        tk = sig(tokenize(src))
        loopKw = regex("^(for|while|do)$", "")
        iter = regex("^(forEach|map|filter|reduce|some|every|find|findIndex|flatMap|includes|indexOf|sort)$", "")
        fns = []
        # function name + body range
        cfor let i = 0; i < tk.length; i += 1:
            let name = None
            let open = -1
            if ((tk[i].v == "function") and tk[i + 1]) and ((tk[i + 1].t == "id") or (tk[i + 1].v == "(")):
                name = tk[i + 1].v if (tk[i + 1].t == "id") else "(anonymous)"
                open = tk.findIndex(lambda x, k: (k > i) and (x.v == "{"))
            elif (tk[i].v == "=>") and tk[i - 1]:
                const b = tk[i + 1]
                let k = i - 1
                while (((k > 0) and (tk[k].v != "=")) and (tk[k].v != ",")) and (not (((tk[k].v == "(") and tk[k - 1]) and (tk[k - 1].v != "="))):
                    if (tk[k].v == ")") and False:
                        break
                    k -= 1
                @arrow
                def _cbk0ey_14():
                    p = i - 1
                    if tk[p].v == ")":
                        let d = 0
                        cfor ; p >= 0; p -= 1:
                            if tk[p].v == ")":
                                d += 1
                            elif tk[p].v == "(":
                                d -= 1
                                if not d:
                                    break
                        p -= 1
                    else:
                        p -= 1
                    if tk[p] and (tk[p].v == "async"):
                        p -= 1
                    return tk[p - 1].v if (((tk[p] and (tk[p].v == "=")) and tk[p - 1]) and (tk[p - 1].t == "id")) else "(anonymous)"
                const nm = _cbk0ey_14
                name = nm()
                if b and (b.v == "{"):
                    open = i + 1
                elif b:
                    let d = 0
                    let e = i + 1
                    cfor ; e < tk.length; e += 1:
                        const x = tk[e].v
                        if (tk[e].t == "punc") and ("([{".indexOf(x) >= 0):
                            d += 1
                        elif (tk[e].t == "punc") and (")]}".indexOf(x) >= 0):
                            d -= 1
                            if d < 0:
                                break
                        elif (d == 0) and ((x == ";") or ((x == ",") and False)):
                            break
                        elif (((d == 0) and (tk[e].line > tk[i].line)) and (not regex("^[?:.+\\-*\\/&|=<>%]", "").test(x))) and (not regex("^[?:.+\\-*\\/&|=<>%,(]$", "").test(tk[e - 1].v)):
                            break
                    fns.push({"name": name, "from": i + 1, "to": Math.max(i + 1, e - 1)})
                    continue
            if open >= 0:
                let dep = 0
                let end = open
                cfor ; end < tk.length; end += 1:
                    if tk[end].v == "{":
                        dep += 1
                    elif tk[end].v == "}":
                        dep -= 1
                        if not dep:
                            break
                fns.push({"name": name, "from": open, "to": end})
        results = []
        @arrow
        def _cbk0ey_15(f):
            depth = 0
            max = 0
            sorts = 0
            selfCalls = 0
            stack = []
            cfor let i = f.from; i <= f.to; i += 1:
                const t = tk[i]
                if (t.t == "kw") and loopKw.test(t.v):
                    let k = i + 1
                    while ((k < tk.length) and (tk[k].v != "{")) and (not ((tk[k].v == ";") and False)):
                        if tk[k].v == "(":
                            let d = 0
                            cfor ; k < tk.length; k += 1:
                                if tk[k].v == "(":
                                    d += 1
                                elif tk[k].v == ")":
                                    d -= 1
                                    if not d:
                                        break
                        k += 1
                        if tk[k] and (tk[k].v == "{"):
                            break
                        if (k - i) > 60:
                            break
                    stack.push({"at": k, "kind": "loop"})
                    depth += 1
                    max = Math.max(max, depth)
                elif (((((t.t == "id") and iter.test(t.v)) and tk[i - 1]) and (tk[i - 1].v == ".")) and tk[i + 1]) and (tk[i + 1].v == "("):
                    if t.v == "sort":
                        sorts += 1
                    else:
                        let k = i + 1
                        let d = 0
                        cfor ; k < tk.length; k += 1:
                            if tk[k].v == "(":
                                d += 1
                            elif tk[k].v == ")":
                                d -= 1
                                if not d:
                                    break
                        stack.push({"at": k, "kind": "iter"})
                        depth += 1
                        max = Math.max(max, depth)
                if ((((t.t == "id") and (t.v == f.name)) and tk[i + 1]) and (tk[i + 1].v == "(")) and (not (tk[i - 1] and ((tk[i - 1].v == "function") or (tk[i - 1].v == ".")))):
                    selfCalls += 1
                # a loop ends at its closing brace
                if t.v == "}":
                    # handled by position below
                    pass
                while stack.length:
                    const s = stack[stack.length - 1]
                    if (s.kind == "iter") and (i >= s.at):
                        stack.pop()
                        depth -= 1
                        continue
                    if s.kind == "loop":
                        const b = s.at
                        if i > b:
                            let d = 0
                            let e = b
                            cfor ; e < tk.length; e += 1:
                                if tk[e].v == "{":
                                    d += 1
                                elif tk[e].v == "}":
                                    d -= 1
                                    if not d:
                                        break
                            if i >= e:
                                stack.pop()
                                depth -= 1
                                continue
                    break
            let big
            let why
            if selfCalls >= 2:
                big = "O(2^n) or worse"
                why = ("calls itself " + selfCalls) + " times per run, so the work can double at every level (like naive Fibonacci). Memoizing usually fixes this"
            elif selfCalls == 1:
                big = (("O(n^" + (max + 1)) + ") or O(n * depth)") if max else "O(n) (recursion)"
                why = ("calls itself once" + (" and also loops" if max else "")) + ". Watch the recursion depth: very deep inputs overflow the stack"
            elif max >= 1:
                big = ("O(n log n)" if sorts else "O(n)") if (max == 1) else (("O(n^" + max) + ")")
                why = ("one pass over the data" + (" plus a sort" if sorts else "")) if (max == 1) else (((("loops nested " + max) + " deep, so the work multiplies. With 10,000 items that is about ") + Math.pow(10000, max).toExponential(0).replace("e+", " x 10^")) + " steps")
            elif sorts:
                big = "O(n log n)"
                why = "dominated by the sort"
            else:
                big = "O(1)"
                why = "no loops or recursion, it takes about the same time for any input"
            results.push({"name": f.name, "big": big, "why": why})
        fns.filter(lambda f: f.name != "(anonymous)").forEach(_cbk0ey_15)
        return results
    # =============================================================== error decoder
    ERRORS = [[regex("Cannot read propert(?:y|ies) of (undefined|null)(?: \\(reading '(.+?)'\\))?", "i"), lambda m: {"t": "Reading a property of " + m[1], "why": ((("You asked for " + ((("\"." + m[2]) + "\" ") if m[2] else "a property ")) + "of something that is ") + m[1]) + " at that moment, so there is nothing to read from.", "fix": [("Print the thing right before this line to see why it is " + m[1]) + " (a typo, data that has not loaded yet, or a function that returned nothing).", ("Guard it: `value?." + (m[2] or "property")) + "` (optional chaining), or `if (value) { ... }`.", "If it comes from an async call, make sure you used `await`."]}], [regex("(\\w[\\w.]*) is not a function", "i"), lambda m: {"t": m[1] + " is not a function", "why": ("You tried to call " + m[1]) + "(...) but it holds something else (undefined, a number, an object) instead of a function.", "fix": [("Check the spelling and capital letters of " + m[1]) + ".", "Make sure the file or library that defines it loaded before this line runs.", "You may have overwritten it with a variable of the same name."]}], [regex("(\\w+) is not defined", "i"), lambda m: {"t": m[1] + " is not defined", "why": ("The name " + m[1]) + " was used but never created in a place this code can see.", "fix": ["Check for a typo in the name.", ("Declare it first: `const " + m[1]) + " = ...`.", "If it lives in another file, import it or load that script first."]}], [regex("Assignment to constant variable", "i"), lambda: {"t": "Assignment to a constant", "why": "A variable made with const cannot be given a new value.", "fix": ["Change const to let if the value really must change.", "Or change what is inside it (list.push, obj.key = ...), which is allowed for const objects."]}], [regex("Unexpected token ['\"]?<|Unexpected token '<'|JSON\\.parse.*(<|Unexpected token)", "i"), lambda: {"t": "Got HTML where JSON was expected", "why": "The server answered with a web page (often an error page or a login page), and the code tried to read it as JSON.", "fix": ["Open the URL in the browser and look at what it really returns.", "Check the address and that you are logged in.", "Look at `response.status` before calling `.json()`."]}], [regex("Unexpected token|Unexpected end of (?:JSON )?input|SyntaxError: Invalid or unexpected token|missing \\) after argument list", "i"), lambda: {"t": "A syntax error", "why": "The code is not written in a shape JavaScript understands: usually a missing or extra bracket, quote, comma or parenthesis.", "fix": ["Look at the line named in the message and the line just above it.", "Check that every ( [ { and quote has its partner (paste the code into Review and I will check the brackets).", "A trailing comma, a missing comma between items, or a stray character is the usual cause."]}], [regex("Maximum call stack size exceeded|RecursionError", "i"), lambda: {"t": "Too much recursion", "why": "A function kept calling itself and never stopped, until the computer ran out of room for the calls.", "fix": ["Make sure there is a base case that returns without calling itself again.", "Check that every call moves toward the base case (a smaller number, a shorter list).", "For very deep problems use a loop with your own stack."]}], [regex("Failed to fetch|NetworkError|net::ERR|CORS|Access-Control-Allow-Origin", "i"), lambda: {"t": "The request was blocked or failed", "why": "The browser could not reach the address, or the server did not allow your page to read the answer (CORS).", "fix": ["Check the address and your connection.", "For CORS, the server must send an Access-Control-Allow-Origin header; you cannot fix that from the page. Use a server of your own as a go-between.", "Mixing http and https pages can also be blocked."]}], [regex("(?:Uncaught )?\\(in promise\\)|Unhandled(?:Promise)?Rejection", "i"), lambda: {"t": "A promise failed and nobody caught it", "why": "An async call threw an error, and no .catch or try/catch handled it.", "fix": ["Wrap the await in try/catch, or add `.catch(err => ...)`.", "Read the message under it, it names the real problem."]}], [regex("Invalid array length|Array buffer allocation failed", "i"), lambda: {"t": "Impossible array size", "why": "Something asked for an array with a negative, fractional or gigantic length.", "fix": ["Print the number you pass to `new Array(...)` or `Array.from({ length })`."]}], [regex("NaN", ""), lambda: {"t": "NaN (not a number)", "why": "A calculation got something that is not a number, like text, undefined, or empty input.", "fix": ["Print each value before the math.", "Convert on purpose: `Number(text)`, and check with `Number.isNaN(x)`."]}], [regex("IndentationError|unexpected indent|expected an indented block", "i"), lambda: {"t": "Python indentation error", "why": "Python uses the spaces at the start of lines to know what belongs together. They do not line up here.", "fix": ["Use 4 spaces for each level and never mix tabs and spaces.", "After a line ending with a colon (:) the next line must be indented."]}], [regex("NameError: name '(\\w+)' is not defined", "i"), lambda m: {"t": m[1] + " is not defined", "why": ("Python has no variable or function called " + m[1]) + " at that point.", "fix": ["Check the spelling.", ("Create it before using it, or import it: `import " + m[1]) + "`."]}], [regex("KeyError: ['\"]?(.+?)['\"]?$", "im"), lambda m: {"t": "Missing key " + m[1], "why": ("You looked up the key " + m[1]) + " in a dictionary that does not have it.", "fix": [("Use `d.get(" + m[1]) + ", default)` to avoid the error.", ("Or check first: `if " + m[1]) + " in d:`."]}], [regex("IndexError: (?:list|string|tuple) index out of range", "i"), lambda: {"t": "Index out of range", "why": "You asked for a position that is past the end of the list.", "fix": ["Remember lists start at 0, so the last position is len(x) - 1.", "Check `len(x)` before indexing, or loop with `for item in x`."]}], [regex("ModuleNotFoundError: No module named ['\"](.+?)['\"]", "i"), lambda m: {"t": "Missing module " + m[1], "why": ("Python cannot find " + m[1]) + ": it is not installed, or you are in a different environment.", "fix": [("Install it: `pip install " + m[1].split(".")[0]) + "`.", "Check you are using the same Python where you installed it.", "If it is your own file, it must be in the same folder."]}], [regex("TypeError: unsupported operand type\\(s\\) for (.+?): '(\\w+)' and '(\\w+)'", "i"), lambda m: {"t": (("Mixing " + m[2]) + " and ") + m[3], "why": ((((("The " + m[1]) + " operator cannot combine a ") + m[2]) + " with a ") + m[3]) + ".", "fix": ["Convert one side: `int(text)`, `str(number)`.", "Print `type(x)` for each value to see what they really are."]}], [regex("can only concatenate str \\(not \"(\\w+)\"\\) to str", "i"), lambda m: {"t": "Text plus " + m[1], "why": ("You joined text with a " + m[1]) + " using +.", "fix": ["Use an f-string: `f\"Total: {value}\"`, or `str(value)`."]}], [regex("ZeroDivisionError", "i"), lambda: {"t": "Division by zero", "why": "Something was divided by 0.", "fix": ["Check the divisor before dividing: `if b != 0:`."]}], [regex("AttributeError: 'NoneType' object has no attribute '(\\w+)'", "i"), lambda m: {"t": "None has no ." + m[1], "why": "A variable you expected to hold an object holds None (often a function that forgot to return, or a search that found nothing).", "fix": ["Print the variable first.", "Make sure the function returns the value, and check for None before using it."]}], [regex("SyntaxError: (?:invalid syntax|expected ':'|Missing parentheses)", "i"), lambda: {"t": "Python syntax error", "why": "A line is not written the way Python needs, often a missing colon, bracket or quote on the line before the one it points to.", "fix": ["Look at the named line and the one above it.", "Lines starting if, for, while, def, class and else must end with a colon.", "print needs parentheses: print(\"hi\")."]}], [regex("UnboundLocalError", "i"), lambda: {"t": "Used before it was set", "why": "Inside a function you assigned to a variable that also exists outside, so Python treats it as local and it has no value yet.", "fix": ["Pass it in as a parameter, or declare `global name` / `nonlocal name` if you really mean the outer one."]}], [regex("ReferenceError: Cannot access ['\"]?(\\w+)['\"]? before initialization", "i"), lambda m: {"t": m[1] + " used too early", "why": "A let or const variable was used before the line that creates it ran.", "fix": ["Move the declaration above where you use it."]}], [regex("no such column: (\\w+)|Unknown column ['\"](\\w+)['\"]", "i"), lambda m: {"t": "Unknown column " + (m[1] or m[2]), "why": "The query names a column that the table does not have.", "fix": ["Check the spelling with `PRAGMA table_info(table);` or `DESCRIBE table;`.", ("If you gave the table an alias, use it: `t." + (m[1] or m[2])) + "`."]}], [regex("syntax error at or near ['\"]?(\\w+)|near ['\"](\\w+)['\"]: syntax error", "i"), lambda m: {"t": "SQL syntax error", "why": ("The query broke the grammar near \"" + (m[1] or m[2])) + "\".", "fix": ["Check commas between columns (and none after the last one), quotes, and keyword spelling.", "Look at the word just BEFORE the one named."]}], [regex("EADDRINUSE", "i"), lambda: {"t": "Port already in use", "why": "Another program (maybe an old copy of this one) is already listening on that port.", "fix": ["Stop the other process, or choose another port."]}], [regex("ENOENT|No such file or directory|FileNotFoundError", "i"), lambda: {"t": "File not found", "why": "The path points to a file or folder that is not there.", "fix": ["Check the spelling and the folder you run the program from.", "Print the full path you are using."]}], [regex("Permission denied|EACCES", "i"), lambda: {"t": "Permission denied", "why": "This user is not allowed to read, write or run that.", "fix": ["Check the file permissions and the folder you are writing to."]}], [regex("Module not found|Cannot find module ['\"](.+?)['\"]", "i"), lambda m: {"t": "Cannot find module " + (m[1] or ""), "why": "Node cannot find that package or file.", "fix": ["Run `npm install` in the project folder.", "For your own files, the path must start with ./ and be correct."]}]]
    def decodeError(text):
        for rx, f in ERRORS:
            const m = rx.exec(text)
            if m:
                return f(m)
        return None
    # =============================================================== find functions to test
    def findFunctions(src):
        tk = sig(tokenize(src))
        fns = []
        seen = new Set()
        cfor let i = 0; i < tk.length; i += 1:
            let name = None
            let p = None
            let async_ = False
            if ((((tk[i].v == "function") and tk[i + 1]) and (tk[i + 1].t == "id")) and tk[i + 2]) and (tk[i + 2].v == "("):
                name = tk[i + 1].v
                p = i + 2
                async_ = not (not (tk[i - 1] and (tk[i - 1].v == "async")))
            elif (((((tk[i].v == "const") or (tk[i].v == "let")) and tk[i + 1]) and (tk[i + 1].t == "id")) and tk[i + 2]) and (tk[i + 2].v == "="):
                let j = i + 3
                if tk[j] and (tk[j].v == "async"):
                    async_ = True
                    j += 1
                if tk[j] and (tk[j].v == "function"):
                    name = tk[i + 1].v
                    p = (j + 1) if (tk[j + 1] and (tk[j + 1].v == "(")) else (j + 2)
                elif tk[j] and (tk[j].v == "("):
                    let d = 0
                    let k = j
                    cfor ; k < tk.length; k += 1:
                        if tk[k].v == "(":
                            d += 1
                        elif tk[k].v == ")":
                            d -= 1
                            if not d:
                                break
                    if tk[k + 1] and (tk[k + 1].v == "=>"):
                        name = tk[i + 1].v
                        p = j
                elif ((tk[j] and (tk[j].t == "id")) and tk[j + 1]) and (tk[j + 1].v == "=>"):
                    name = tk[i + 1].v
                    fns.push({"name": name, "params": [tk[j].v], "async": async_})
                    seen.add(name)
                    continue
            if (name and (p != None)) and (not seen.has(name)):
                const ps = []
                let d = 0
                let cur = []
                cfor let k = p; k < tk.length; k += 1:
                    if ((tk[k].v == "(") or (tk[k].v == "[")) or (tk[k].v == "{"):
                        d += 1
                    elif ((tk[k].v == ")") or (tk[k].v == "]")) or (tk[k].v == "}"):
                        d -= 1
                        if d == 0:
                            break
                    elif (d == 1) and (tk[k].v == ","):
                        ps.push(cur)
                        cur = []
                        continue
                    if (d >= 1) and (k > p):
                        cur.push(tk[k])
                if cur.length:
                    ps.push(cur)
                fns.push({"name": name, "params": ps.map(lambda x: x[0].v if (x[0] and (x[0].t == "id")) else (x[1].v if ((x[0] and (x[0].v == "...")) and x[1]) else "arg")), "async": async_})
                seen.add(name)
        return fns
    PROBE = {"num": [0, 1, 2, 5, -3, 10, 2.5], "str": ["", "a", "hello", "Hello, World!", "racecar", "  spaced  "], "arr": [[], [1], [3, 1, 2], [1, 2, 2, 3], ["b", "a"], [5, 5, 5]], "obj": [{}, {"a": 1}, {"a": 1, "b": {"c": 2}}], "bool": [True, False]}
    def probesFor(name, count):
        n = name.toLowerCase()
        if regex("^(s|str|string|text|word|name|line|input|sentence|title|msg|message|path|url|query|email|char)$", "").test(n) or regex("(str|text|word|name)$", "").test(n):
            return PROBE.str
        if regex("^(arr|array|list|items|nums|numbers|values|xs|data|rows|arr1|arr2)$", "").test(n) or (((regex("(list|arr|items|nums|s)$", "").test(n) and (not regex("^(is|has)", "").test(n))) and (n.length > 2)) and (not regex("(class|pass|status|address|process|alias)$", "").test(n))):
            return PROBE.arr
        if regex("^(o|obj|object|options|opts|config|map|dict|record|item|user)$", "").test(n):
            return PROBE.obj
        if regex("^(flag|is\\w*|has\\w*|enabled|on|ok|reverse|desc)$", "").test(n):
            return PROBE.bool
        return PROBE.num
    def buildProbeCalls(fn, cap):
        sets = fn.params.map(lambda p: probesFor(p)) if fn.params.length else [[undefined]]
        calls = []
        pick = lambda set, k: set[k % set.length]
        total = Math.min(cap or 10, Math.max(sets.reduce(lambda m, s: Math.max(m, s.length), 1), 1) + (4 if (sets.length > 1) else 0))
        cfor let k = 0; k < total; k += 1:
            calls.push(sets.map(lambda s, i: pick(s, k + (i * (2 if (i % 2) else 0)))) if fn.params.length else [])
        # drop duplicates
        seen = new Set()
        @arrow
        def _cbk0ey_16(c):
            key = JSON.stringify(c)
            if seen.has(key):
                return False
            seen.add(key)
            return True
        return calls.filter(_cbk0ey_16)
    WORKER_SRC = "\nconst out = [];\nconst fmt = (v) => { try { if (v === undefined) return 'undefined'; if (typeof v === 'function') return '[function]'; if (typeof v === 'bigint') return v + 'n'; if (typeof v === 'number' && !isFinite(v)) return String(v); if (typeof v === 'string') return JSON.stringify(v); return JSON.stringify(v, (k, x) => (typeof x === 'bigint' ? x + 'n' : x === undefined ? '__undef' : x)).replace(/\"__undef\"/g, 'undefined'); } catch (e) { return String(v); } };\nconst console = { log: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), error: (...a) => out.push({ k: 'err', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), warn: (...a) => out.push({ k: 'warn', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), info: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), table: (x) => out.push({ k: 'log', t: fmt(x) }) };\nonmessage = async (e) => {\n  const { mode, code, calls } = e.data;\n  try {\n    if (mode === 'run') {\n      const AsyncFn = Object.getPrototypeOf(async function () {}).constructor;\n      const f = new AsyncFn('console', code);\n      const r = await f(console);\n      postMessage({ ok: true, out, result: r === undefined ? null : fmt(r) });\n    } else {\n      const names = calls.map((c) => c.name);\n      const f = new Function('console', code + '\\n;return {' + names.join(',') + '};');\n      const fns = f(console); const rows = [];\n      for (const c of calls) {\n        for (const args of c.args) {\n          const row = { name: c.name, args: fmt(args).slice(1, -1) };\n          try { let r = fns[c.name](...args); if (r && typeof r.then === 'function') r = await r; row.res = fmt(r); try { let r2 = fns[c.name](...args); if (r2 && typeof r2.then === 'function') r2 = await r2; row.same = fmt(r2) === row.res; } catch (e2) { row.same = false; } } catch (err) { row.err = (err && err.name ? err.name : 'Error') + ': ' + (err && err.message); }\n          rows.push(row);\n        }\n      }\n      postMessage({ ok: true, out, rows });\n    }\n  } catch (err) { postMessage({ ok: false, out, error: (err && err.name ? err.name : 'Error') + ': ' + (err && err.message), stack: err && err.stack ? String(err.stack).split('\\n').slice(0, 3).join('\\n') : '' }); }\n};"
    def sandbox(payload, ms):
        @arrow
        def _cbk0ey_17(resolve):
            let w
            try:
                w = new Worker(URL.createObjectURL(new Blob([WORKER_SRC], {"type": "text/javascript"})))
            except Exception as e:
                resolve({"ok": False, "error": "This browser cannot run the sandbox (Web Workers are blocked)", "out": []})
                return
            @arrow
            def _cbk0ey_18():
                w.terminate()
                resolve({"ok": False, "error": ("Stopped after " + ((ms or 3000) / 1000)) + " seconds: the code is still running (an endless loop, or very slow work)", "out": [], "timeout": True})
            t = setTimeout(_cbk0ey_18, ms or 3000)
            @arrow
            def _cbk0ey_19(e):
                clearTimeout(t)
                w.terminate()
                resolve(e.data)
            w.onmessage = _cbk0ey_19
            @arrow
            def _cbk0ey_20(e):
                clearTimeout(t)
                w.terminate()
                resolve({"ok": False, "error": "SyntaxError: " + (e.message or "the code could not be read"), "out": []})
                e.preventDefault and e.preventDefault()
            w.onerror = _cbk0ey_20
            w.postMessage(payload)
        return new Promise(_cbk0ey_17)
    run = lambda code, ms: sandbox({"mode": "run", "code": code}, ms)
    async def makeTests(src):
        fns = findFunctions(src)
        if not fns.length:
            return {"fns": fns, "rows": [], "none": True}
        calls = fns.map(lambda f: {"name": f.name, "args": buildProbeCalls(f, 9)})
        r = await sandbox({"mode": "tests", "code": src, "calls": calls}, 5000)
        if not r.ok:
            return {"fns": fns, "rows": [], "error": r.error}
        # assert block from stable, non-throwing rows
        asserts = r.rows.filter(lambda x: ((not x.err) and x.same) and (x.res != undefined)).map(lambda x: ((((("assert.deepStrictEqual(" + x.name) + "(") + x.args) + "), ") + x.res) + ");")
        return {"fns": fns, "rows": r.rows, "asserts": asserts}
    root.Coda = {"tokenize": tokenize, "lint": lint, "autofix": autofix, "explain": explain, "complexity": complexity, "decodeError": decodeError, "findFunctions": findFunctions, "makeTests": makeTests, "run": run, "guessLang": guessLang, "sandbox": sandbox}
_cbk0ey_1(window if ((typeof(window)) != "undefined") else globalThis)
