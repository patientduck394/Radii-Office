# radix: js
# Coda engine (Unlicense / CC0). A coding toolbox, not a language model: everything here is deterministic and checkable.
# tokenize -> lint -> explain -> complexity -> errors -> tests -> run.
def fn_root_k0ey(root):
    use strict
    # =============================================================== tokenizer (JavaScript)
    KW = Set("break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof let new return super switch this throw try typeof var void while with yield async await of static get set".split(" "))
    def tokenize(src):
        out = []
        i = 0
        line = 1
        n = src.length
        prev = None
        def push(t, v, l):
            k = {"t": t, "v": v, "line": line if l == None else l}
            out.push(k)
            if t != "com":
                prev = k
        def regexOk():
            return not prev or prev.t == "punc" and not regex(r"^[)\]}]$", "").test(prev.v) or prev.t == "kw" and regex(r"^(return|typeof|case|in|of|delete|void|throw|new|else|do|yield|await)$", "").test(prev.v)
        while i < n:
            c = src[i]
            if c == "\n":
                line += 1
                i += 1
                continue
            if regex(r"\s", "").test(c):
                i += 1
                continue
            if c == "/" and src[i + 1] == "/":
                let j = i
                while j < n and src[j] != "\n":
                    j += 1
                push("com", src.slice(i, j))
                i = j
                continue
            if c == "/" and src[i + 1] == "*":
                let j = src.indexOf("*/", i + 2)
                j = n if j < 0 else j + 2
                const l0 = line
                push("com", src.slice(i, j), l0)
                line += (src.slice(i, j).match(regex(r"\n", "g")) or []).length
                i = j
                continue
            if c == "\"" or c == "'":
                let j = i + 1
                while j < n and src[j] != c and src[j] != "\n":
                    if src[j] == "\\":
                        j += 1
                    j += 1
                push("str", src.slice(i, j + 1))
                i = j + 1
                continue
            if c == "`":
                let j = i + 1
                d = 0
                const l0 = line
                while j < n:
                    if src[j] == "\\":
                        j += 2
                        continue
                    if src[j] == "\n":
                        line += 1
                    if src[j] == "$" and src[j + 1] == "{":
                        d += 1
                        j += 2
                        continue
                    if src[j] == "}" and d:
                        d -= 1
                        j += 1
                        continue
                    if src[j] == "`" and not d:
                        break
                    j += 1
                push("tpl", src.slice(i, j + 1), l0)
                i = j + 1
                continue
            if regex(r"[0-9]", "").test(c) or c == "." and regex(r"[0-9]", "").test(src[i + 1] or ""):
                let j = i
                while j < n and regex(r"[0-9a-fA-FxXoObBeE_.n]", "").test(src[j]):
                    if (src[j] == "e" or src[j] == "E") and regex(r"[+-]", "").test(src[j + 1] or ""):
                        j += 1
                    j += 1
                push("num", src.slice(i, j))
                i = j
                continue
            if regex(r"[A-Za-z_$]", "").test(c):
                let j = i
                while j < n and regex(r"[\w$]", "").test(src[j]):
                    j += 1
                w = src.slice(i, j)
                push("kw" if KW.has(w) else "id", w)
                i = j
                continue
            if c == "/" and regexOk():
                let j = i + 1
                cls = False
                while j < n and src[j] != "\n":
                    if src[j] == "\\":
                        j += 2
                        continue
                    if src[j] == "[":
                        cls = True
                    elif src[j] == "]":
                        cls = False
                    elif src[j] == "/" and not cls:
                        break
                    j += 1
                if src[j] == "/":
                    j += 1
                    while regex(r"[a-z]", "i").test(src[j] or ""):
                        j += 1
                    push("re", src.slice(i, j))
                    i = j
                    continue
            P3 = ["===", "!==", "**=", "...", ">>>", "<<=", ">>=", "&&=", "||=", "??="]
            P2 = ["=>", "==", "!=", "<=", ">=", "&&", "||", "??", "?.", "++", "--", "+=", "-=", "*=", "/=", "%=", "**", "<<", ">>", "&=", "|=", "^="]
            s3 = src.substr(i, 3)
            s2 = src.substr(i, 2)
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
    def sig(toks):
        def keep_t(t):
            return t.t != "com"
        return toks.filter(keep_t)
    # =============================================================== declarations and scopes (good enough, not a full parser)
    GLOBALS = Set("true false null undefined NaN Infinity globalThis window document console Math JSON Date Array Object String Number Boolean Symbol BigInt Map Set WeakMap WeakSet Promise Proxy Reflect RegExp Error TypeError RangeError SyntaxError EvalError ReferenceError URIError parseInt parseFloat isNaN isFinite setTimeout setInterval clearTimeout clearInterval requestAnimationFrame cancelAnimationFrame fetch localStorage sessionStorage navigator location history alert confirm prompt performance structuredClone queueMicrotask atob btoa Intl URL URLSearchParams FormData Headers Request Response AbortController Blob File FileReader Worker WebSocket Event CustomEvent MutationObserver IntersectionObserver ResizeObserver Image Audio Uint8Array Int8Array Uint16Array Int16Array Uint32Array Int32Array Float32Array Float64Array ArrayBuffer DataView TextEncoder TextDecoder crypto require module exports process Buffer __dirname __filename arguments encodeURIComponent decodeURIComponent encodeURI decodeURI escape unescape eval HTMLElement Node Element self top parent frames screen getComputedStyle matchMedia innerWidth innerHeight scrollTo open close print postMessage AudioContext Notification indexedDB caches isNaN".split(" "))
    def declared(tk):
        d = Map()
        # name -> {line, kind, uses}
        def add(name, line, kind):
            if not d.has(name):
                d.set(name, {"line": line, "kind": kind})
        cfor let i = 0; i < tk.length; i += 1:
            t = tk[i]
            if t.t == "kw" and (t.v == "const" or t.v == "let" or t.v == "var"):
                let j = i + 1
                depth = 0
                cfor ; j < tk.length; j += 1:
                    const x = tk[j]
                    if x.v == "{" or x.v == "[" or x.v == "(":
                        depth += 1
                    elif x.v == "}" or x.v == "]" or x.v == ")":
                        depth -= 1
                        if depth < 0:
                            break
                    if depth == 0 and (x.v == "=" or x.v == ";" or x.v == "of" or x.v == "in"):
                        break
                    if x.t == "id" and not (tk[j - 1] and tk[j - 1].v == ".") and not (tk[j + 1] and tk[j + 1].v == ":" and depth > 0 and tk[j - 1].v != "="):
                        add(x.v, x.line, t.v)
                    if depth == 0 and x.v == ",":
                        # next declarator
                        pass
                # later declarators: const a = 1, b = 2
                dd = 0
                cfor let k = j; k < tk.length; k += 1:
                    const x = tk[k]
                    if "([{".indexOf(x.v) >= 0 and x.t == "punc":
                        dd += 1
                    elif ")]}".indexOf(x.v) >= 0 and x.t == "punc":
                        dd -= 1
                        if dd < 0:
                            break
                    elif dd == 0 and x.v == ";":
                        break
                    elif dd == 0 and x.v == "," and tk[k + 1] and tk[k + 1].t == "id" and tk[k + 2] and (tk[k + 2].v == "=" or tk[k + 2].v == "," or tk[k + 2].v == ";"):
                        add(tk[k + 1].v, tk[k + 1].line, t.v)
                    elif dd == 0 and x.t == "kw" and regex(r"^(function|return|if|for|while)$", "").test(x.v):
                        break
            elif t.t == "kw" and (t.v == "function" or t.v == "class"):
                let j = i + 1
                if tk[j] and tk[j].v == "*":
                    j += 1
                if tk[j] and tk[j].t == "id":
                    add(tk[j].v, tk[j].line, t.v)
                if t.v == "function":
                    def find_index_x(x, k):
                        return k >= j and x.v == "("
                    o = tk.findIndex(find_index_x)
                    if o >= 0:
                        params(tk, o, add)
            elif t.v == "=>":
                b = tk[i - 1]
                if b and b.t == "id":
                    add(b.v, b.line, "param")
                elif b and b.v == ")":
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
            elif t.t == "kw" and t.v == "catch" and tk[i + 1] and tk[i + 1].v == "(" and tk[i + 2] and tk[i + 2].t == "id":
                add(tk[i + 2].v, tk[i + 2].line, "catch")
            elif t.t == "kw" and t.v == "import":
                cfor let j = i + 1; j < tk.length and tk[j].v != ";" and tk[j].t != "str"; j += 1:
                    if tk[j].t == "id" and tk[j].v != "from" and tk[j].v != "as":
                        add(tk[j].v, tk[j].line, "import")
            elif t.t == "id" and tk[i + 1] and tk[i + 1].v == "(" and tk[i - 1] and ["{", "}", ";", ",", "static", "async", "get", "set", "*"].indexOf(tk[i - 1].v) >= 0 or t.t == "id" and tk[i + 1] and tk[i + 1].v == "(" and tk[i - 1] and tk[i - 1].t == "id" and (tk[i - 1].v == "static" or tk[i - 1].v == "async" or tk[i - 1].v == "get" or tk[i - 1].v == "set"):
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
                if tk[k + 1] and tk[k + 1].v == "{":
                    params(tk, i + 1, add)
        return d
    def params(tk, open, add):
        dep = 0
        cfor let k = open; k < tk.length; k += 1:
            x = tk[k]
            if x.v == "(" or x.v == "[" or x.v == "{":
                dep += 1
            elif x.v == ")" or x.v == "]" or x.v == "}":
                dep -= 1
                if dep == 0:
                    break
            elif x.t == "id" and not (tk[k - 1] and tk[k - 1].v == "=") and not (tk[k + 1] and tk[k + 1].v == ":" and dep > 1):
                add(x.v, x.line, "param")
    # =============================================================== lint (JavaScript)
    def lintJS(src):
        all = tokenize(src)
        tk = sig(all)
        issues = []
        lines = src.split("\n")
        def I(line, sev, rule, msg, fix):
            return issues.push({"line": line, "sev": sev, "rule": rule, "msg": msg, "fix": fix or None})
        decl = declared(tk)
        uses = Map()
        def each_t(t, i):
            if t.t == "id":
                prev = tk[i - 1]
                if prev and (prev.v == "." or prev.v == "?."):
                    return
                uses.set(t.v, (uses.get(t.v) or 0) + 1)
        tk.forEach(each_t)
        # unused variables
        def each_info(info, name):
            if not regex(r"^(const|let|var)$", "").test(info.kind) or name.startsWith("_"):
                return
            def find_index_x_2(x, k):
                return x.v == name and x.line == info.line and tk[k + 1] and tk[k + 1].v == "="
            di = tk.findIndex(find_index_x_2)
            if di >= 0:
                q = di + 2
                if tk[q] and tk[q].v == "async":
                    q += 1
                t0 = tk[q]
                if t0 and (t0.v == "function" or t0.t == "id" and tk[q + 1] and tk[q + 1].v == "=>"):
                    return
                if t0 and t0.v == "(":
                    d = 0
                    e = q
                    cfor ; e < tk.length; e += 1:
                        if tk[e].v == "(":
                            d += 1
                        elif tk[e].v == ")":
                            d -= 1
                            if not d:
                                break
                    if tk[e + 1] and tk[e + 1].v == "=>":
                        return
            if (uses.get(name) or 0) <= 1:
                I(info.line, "warn", "unused", "\"" + name + "\" is declared but never used", None)
        decl.forEach(each_info)
        # possibly undefined names
        seenUndef = Set()
        def each_t_2(t, i):
            if t.t != "id" or decl.has(t.v) or GLOBALS.has(t.v) or seenUndef.has(t.v):
                return
            pv = tk[i - 1]
            nx = tk[i + 1]
            if pv and (pv.v == "." or pv.v == "?."):
                return
            if nx and nx.v == ":":
                return
            # object key or label
            if pv and (pv.t == "kw" and regex(r"^(function|class|get|set|static|async|of)$", "").test(pv.v) and nx and nx.v != "("):
                return
            if nx and nx.v == "(" and pv and (pv.v == "{" or pv.v == "," or pv.v == "}" or pv.v == ";" or pv.t == "kw" and regex(r"^(async|get|set|static)$", "").test(pv.v)):
                # maybe a method definition
                dep = 0
                k = i + 1
                cfor ; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                if tk[k + 1] and tk[k + 1].v == "{":
                    return
            if nx and nx.v == "=" and pv and (pv.v == "{" or pv.v == ","):
                return
            # shorthand default in a pattern
            if pv and pv.v == "{" and nx and (nx.v == "," or nx.v == "}"):
                return
            # shorthand property (could also be a destructure): not sure
            seenUndef.add(t.v)
            I(t.line, "warn", "undefined", "\"" + t.v + "\" is used but I cannot find where it is defined (a typo?)", None)
        tk.forEach(each_t_2)
        def each_t_3(t, i):
            nx = tk[i + 1]
            pv = tk[i - 1]
            if t.v == "==" or t.v == "!=":
                if not (nx and nx.v == "null") and not (pv and pv.v == "null"):
                    I(t.line, "warn", "eqeq", "Use " + t.v + "= instead of " + t.v + ", it does not convert types behind your back", {"kind": "replace", "line": t.line, "from": t.v, "to": t.v + "="})
            if t.t == "kw" and t.v == "var":
                I(t.line, "info", "var", "Prefer let or const over var (var ignores block scopes)", {"kind": "replace", "line": t.line, "from": "var ", "to": "let "})
            if t.v == "parseInt" and nx and nx.v == "(":
                let dep = 0
                commas = 0
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    elif dep == 1 and tk[k].v == ",":
                        commas += 1
                if not commas:
                    I(t.line, "info", "radix", "parseInt works better with a radix: parseInt(x, 10)", None)
            if t.t == "id" and t.v == "eval" and nx and nx.v == "(":
                I(t.line, "error", "eval", "eval runs any text as code. It is slow and unsafe, use JSON.parse or a function instead", None)
            if t.v == "innerHTML" and nx and nx.v == "=" and tk[i + 2] and tk[i + 2].t != "str":
                I(t.line, "warn", "xss", "Setting innerHTML from a variable can run attacker code (XSS). Use textContent, or clean the text first", None)
            if t.v == "console" and nx and nx.v == "." and tk[i + 2] and regex(r"^(log|debug)$", "").test(tk[i + 2].v):
                I(t.line, "info", "console", "console." + tk[i + 2].v + " left in the code", {"kind": "dropline", "line": t.line})
            if (t.v == "===" or t.v == "==" or t.v == "!==" or t.v == "!=") and (nx and nx.v == "NaN" or pv and pv.v == "NaN"):
                I(t.line, "error", "nan", "Nothing equals NaN, not even NaN. Use Number.isNaN(x)", None)
            if t.t == "kw" and (t.v == "if" or t.v == "while") and nx and nx.v == "(":
                let dep = 0
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    elif dep == 1 and tk[k].v == "=":
                        I(t.line, "error", "assign", "A single = inside " + t.v + " (...) assigns a value. Did you mean === ?", None)
                        break
            if t.t == "kw" and t.v == "catch":
                def find_index_x_3(x, k):
                    return k > i and x.v == "{"
                const o = tk.findIndex(find_index_x_3)
                if o >= 0 and tk[o + 1] and tk[o + 1].v == "}":
                    I(t.line, "warn", "emptycatch", "An empty catch hides errors. At least log them", None)
            if t.v == "." and nx and nx.v == "forEach" and tk[i + 2] and tk[i + 2].v == "(" and tk[i + 3] and tk[i + 3].v == "async":
                I(t.line, "warn", "asyncforeach", "forEach does not wait for async callbacks. Use for...of with await, or Promise.all(list.map(...))", None)
            if t.t == "kw" and t.v == "for" and nx and nx.v == "(":
                let dep = 0
                hdr = []
                cfor let k = i + 1; k < tk.length; k += 1:
                    if tk[k].v == "(":
                        dep += 1
                    elif tk[k].v == ")":
                        dep -= 1
                        if not dep:
                            break
                    hdr.push(tk[k].v)
                h = hdr.join(" ")
                if regex(r"<=\s*\w+\s*\.\s*length", "").test(h):
                    I(t.line, "error", "offbyone", "i <= list.length runs one step too far (indexes stop at length - 1). Use <", {"kind": "replace", "line": t.line, "from": "<=", "to": "<"})
            if t.t == "kw" and t.v == "while" and nx and nx.v == "(" and tk[i + 2] and tk[i + 2].v == "true" and tk[i + 3] and tk[i + 3].v == ")":
                let o = i + 4
                let dep = 0
                found = False
                if tk[o] and tk[o].v == "{":
                    cfor let k = o; k < tk.length; k += 1:
                        if tk[k].v == "{":
                            dep += 1
                        elif tk[k].v == "}":
                            dep -= 1
                            if not dep:
                                break
                        elif tk[k].t == "kw" and regex(r"^(break|return|throw)$", "").test(tk[k].v):
                            found = True
                    if not found:
                        I(t.line, "error", "infinite", "while (true) with no break or return inside will never stop", None)
            if t.t == "kw" and (t.v == "return" or t.v == "throw" or t.v == "break" or t.v == "continue"):
                let k = i + 1
                let dep = 0
                cfor ; k < tk.length; k += 1:
                    if "([{".indexOf(tk[k].v) >= 0 and tk[k].t == "punc":
                        dep += 1
                    elif ")]}".indexOf(tk[k].v) >= 0 and tk[k].t == "punc":
                        dep -= 1
                        if dep < 0:
                            break
                    elif dep == 0 and tk[k].v == ";":
                        break
                    elif dep == 0 and tk[k].line > t.line and not regex(r"^[.+\-*/&|?:,]", "").test(tk[k].v) and tk[k - 1].v != "," and not regex(r"^[.+\-*/&|?:=]", "").test(tk[k - 1].v):
                        k -= 1
                        break
                after = tk[k + 1]
                if after and after.v != "}" and not (after.t == "kw" and regex(r"^(case|default|else|catch|finally)$", "").test(after.v)) and after.line > t.line:
                    I(after.line, "warn", "unreachable", "This code can never run, it comes after " + t.v, None)
            if t.t == "id" and regex(r"^(fetch|readFile|writeFile|sleep|delay)$", "").test(t.v) and nx and nx.v == "(" and not (pv and (pv.v == "await" or pv.v == "return" or pv.v == "." or pv.v == "=>")):
                # inside an async function and not awaited/returned/chained?
                let k = i
                while k >= 0 and not (tk[k].t == "kw" and tk[k].v == "async"):
                    if tk[k].t == "kw" and tk[k].v == "function" and not (tk[k - 1] and tk[k - 1].v == "async"):
                        break
                    k -= 1
                if k >= 0 and tk[k].v == "async":
                    let dep = 0
                    e = i + 1
                    cfor ; e < tk.length; e += 1:
                        if tk[e].v == "(":
                            dep += 1
                        elif tk[e].v == ")":
                            dep -= 1
                            if not dep:
                                break
                    after2 = tk[e + 1]
                    if not (after2 and after2.v == ".") and not (pv and (pv.v == "=" or pv.v == "(" or pv.v == ",")):
                        I(t.line, "warn", "noawait", t.v + "(...) returns a promise. Put await in front of it or the next line runs too early", None)
                    elif pv and pv.v == "=":
                        I(t.line, "warn", "noawait", t.v + "(...) returns a promise, so this variable holds a promise, not the data. Add await", None)
            if t.t == "kw" and t.v == "new" and nx and nx.v == "Array" and tk[i + 2] and tk[i + 2].v == "(" and tk[i + 4] and tk[i + 4].v == ")" and tk[i + 5] and tk[i + 5].v == "." and tk[i + 6] and regex(r"^(map|forEach|filter)$", "").test(tk[i + 6].v):
                I(t.line, "warn", "emptyarr", "new Array(n)." + tk[i + 6].v + " skips the empty slots. Use Array.from({ length: n }, ...) or fill(0) first", None)
        tk.forEach(each_t_3)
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
                if not o or o.v != pairs[t.v]:
                    I(t.line, "error", "brackets", "This " + t.v + " does not match an opening bracket", None)
                    break
        if stack.length:
            const o = stack[stack.length - 1]
            I(o.line, "error", "brackets", "This " + o.v + " is never closed", None)
        # long lines / TODO
        def each_l(l, i):
            if regex(r"\b(TODO|FIXME|XXX)\b", "").test(l):
                I(i + 1, "info", "todo", "A TODO is left here", None)
        lines.forEach(each_l)
        def compare_a(a, b):
            return a.line - b.line
        issues.sort(compare_a)
        return issues
    def lintPy(src):
        lines = src.split("\n")
        issues = []
        def I(line, sev, rule, msg, fix):
            return issues.push({"line": line, "sev": sev, "rule": rule, "msg": msg, "fix": fix or None})
        def any_l(l):
            return regex(r"^\t", "").test(l)
        def any_l_2(l):
            return regex(r"^ +\S", "").test(l)
        tabs = lines.some(any_l)
        spaces = lines.some(any_l_2)
        if tabs and spaces:
            I(1, "error", "indent", "Tabs and spaces are mixed for indentation. Python will complain, pick one")
        defined = Set()
        def each_l_2(l):
            let m
            if (m := regex(r"^\s*def\s+(\w+)", "").exec(l)):
                defined.add(m[1])
            if (m := regex(r"^\s*class\s+(\w+)", "").exec(l)):
                defined.add(m[1])
            if (m := regex(r"^\s*(\w+)\s*=", "").exec(l)):
                defined.add(m[1])
            if (m := regex(r"^\s*(?:import|from)\s+.*?(\w+)\s*$", "").exec(l)):
                defined.add(m[1])
        lines.forEach(each_l_2)
        def each_l_3(l, i):
            n = i + 1
            if regex(r"def\s+\w+\(.*(=\s*\[\]|=\s*\{\}|=\s*dict\(\)|=\s*list\(\))", "").test(l):
                I(n, "error", "mutabledefault", "A mutable default argument ([] or {}) is shared between calls. Use None and create it inside", None)
            if regex(r"^\s*except\s*:", "").test(l):
                I(n, "warn", "bareexcept", "A bare except catches everything, even Ctrl+C. Name the error: except ValueError:", {"kind": "replace", "line": n, "from": "except:", "to": "except Exception:"})
            if regex(r"[=!]=\s*None\b", "").test(l):
                I(n, "warn", "none", "Compare with None using is / is not", {"kind": "replace", "line": n, "from": "== None" if l.match(regex(r"==\s*None", "")) else "!= None", "to": "is None" if l.match(regex(r"==\s*None", "")) else "is not None"})
            if regex(r"^\s*print\s+[^(\s=]", "").test(l):
                I(n, "error", "print2", "print needs parentheses in Python 3: print(...)", None)
            if regex(r"^\s*(if|elif|while|for|def|class|else|try|except|finally|with)\b[^#]*[^:\s#]\s*(#.*)?$", "").test(l) and not regex(r"[:\\,(\[{]\s*(#.*)?$", "").test(l) and not regex(r"^\s*(\)|\]|\})", "").test(l):
                I(n, "error", "colon", "This line probably needs a colon at the end", None)
            if regex(r"\bfor\s+\w+\s+in\s+range\(\s*len\(", "").test(l):
                I(n, "info", "rangelen", "for i in range(len(x)) can usually be for item in x (or enumerate(x))", None)
            if regex(r"\bopen\([^)]*\)", "").test(l) and not regex(r"with\s+open", "").test(l) and not regex(r"^\s*#", "").test(l):
                I(n, "info", "withopen", "Use \"with open(...) as f:\" so the file is always closed", None)
            if regex("\\bis\\s+(['\"\\d])", "").test(l):
                I(n, "warn", "isliteral", "Do not use \"is\" with strings or numbers, use ==", None)
            if regex(r"^\s*import\s+\*|from\s+\S+\s+import\s+\*", "").test(l):
                I(n, "info", "star", "import * makes it unclear where names come from", None)
            if regex(r"\bpass\b\s*$", "").test(l) and regex(r"except", "").test(lines[i - 1] or ""):
                I(n, "warn", "emptyexcept", "except: pass hides errors", None)
        lines.forEach(each_l_3)
        def compare_a_2(a, b):
            return a.line - b.line
        return issues.sort(compare_a_2)
    def guessLang(s):
        return "py" if regex(r"^\s*(def |class \w+(\(.*\))?:|import \w+\s*$|from \w+ import|print\()", "m").test(s) and not regex(r"[;{}]\s*$", "m").test(s.split("\n").slice(0, 12).join("\n")) else ("sql" if regex(r"^\s*(SELECT|INSERT|UPDATE|DELETE|CREATE|WITH)\b", "im").test(s) else ("html" if regex(r"<\/?[a-z][\s\S]*>", "i").test(s) and regex(r"<(div|p|html|body|button|span|style|script|h1|ul|a)\b", "i").test(s) else ("sh" if regex(r"^\s*#!", "").test(s) or regex(r"^\s*(echo|cd|ls|grep|sudo|npm|node)\s", "m").test(s) else "js")))
    def lint(src, lang):
        lang = lang or guessLang(src)
        return {"lang": lang, "issues": lintPy(src) if lang == "py" else (lintJS(src) if lang == "js" else [])}
    def autofix(src, issues):
        L = src.split("\n")
        drops = Set()
        n = 0
        def keep_x(x):
            return x.fix
        def each_x(x):
            f = x.fix
            i = f.line - 1
            if f.kind == "replace" and L[i] != None and L[i].indexOf(f.from) >= 0:
                L[i] = L[i].replace(f.from, f.to)
                n += 1
            elif f.kind == "dropline" and L[i] != None and regex(r"^\s*console\.(log|debug)\(.*\);?\s*$", "").test(L[i]):
                drops.add(i)
                n += 1
        issues.filter(keep_x).forEach(each_x)
        def keep(_, i):
            return not drops.has(i)
        return {"code": L.filter(keep).join("\n"), "count": n}
    # =============================================================== explain
    def explainJS(src):
        lines = src.split("\n")
        out = []
        def fn_m(m):
            return "A note for people: \"" + m[1] + "\""
        def fn_m_2(m):
            def map_x(x):
                return x.trim().replace(regex(r"=.*", ""), "")
            return "Defines the function " + m[1] + (" that takes " + m[2].split(",").map(map_x).filter(Boolean).join(", ") if m[2].trim() else " (no inputs)") + (" (it is async, so it can use await)" if regex(r"async", "").test(m[0]) else "")
        def fn_m_3(m):
            return "Defines " + m[2] + ", an arrow function taking " + (m[3].trim() or "nothing")
        def fn_m_4(m):
            return "Defines " + m[2] + ", an arrow function taking " + m[3]
        def fn_m_5(m):
            return "Pulls " + m[2].trim() + " out of " + m[3] + " into their own variables"
        def fn_m_6(m):
            return "Splits the list " + m[3] + " into the variables " + m[2].trim()
        def fn_m_7(m):
            return "Waits for " + m[3] + " to finish and keeps the result in " + m[2]
        def fn_m_8(m):
            return "Makes a new " + m[3] + " called " + m[2]
        def fn_m_9(m):
            return "Makes " + m[2] + " by changing every item of " + m[3]
        def fn_m_10(m):
            return "Makes " + m[2] + " by keeping only some items of " + m[3]
        def fn_m_11(m):
            return "Folds every item of " + m[3] + " into one value, " + m[2]
        def fn_m_12(m):
            return "Sorts " + m[3] + " into " + m[2] + " (note: sort changes the original list too)"
        def fn_m_13(m):
            return "Starts an empty list called " + m[2]
        def fn_m_14(m):
            return "Starts an empty object called " + m[2]
        def fn_m_15(m):
            return "Sets " + m[2] + " to " + m[3] + " (it cannot be reassigned)" if m[1] == "const" else "Sets " + m[2] + " to " + m[3]
        def fn_m_16(m):
            return "Loops over each " + m[1] + " in " + m[2]
        def fn_m_17(m):
            return "Loops over each key " + m[1] + " of " + m[2]
        def fn_m_18(m):
            return "Counts with " + m[1] + " starting at " + m[2].trim() + " while " + m[3].trim()
        def fn_m_19(m):
            return "Repeats while " + m[1]
        def fn_m_20(m):
            return "Otherwise, if " + m[1]
        def fn_m_21(m):
            return "If " + m[1] + (", then " + m[2] if m[2] and m[2] != "{" else ", do this")
        def fn_2():
            return "Otherwise"
        def fn_m_22(m):
            return "Picks a branch depending on " + m[1]
        def fn_m_23(m):
            return "When it is " + m[1]
        def fn_3():
            return "Tries something that might fail"
        def fn_m_24(m):
            return "If it failed, handles the error" + (" (named " + m[1] + ")" if m[1] else "")
        def fn_4():
            return "Runs no matter what happened"
        def fn_m_25(m):
            return "Gives back " + m[1] if m[1] else "Stops the function"
        def fn_m_26(m):
            return "Raises the error " + m[1]
        def fn_m_27(m):
            return "Waits for " + m[1] + " to finish"
        def fn_m_28(m):
            return "Prints " + m[2] + " to the console"
        def fn_m_29(m):
            return "Adds " + m[2] + " to the end of " + m[1]
        def fn_m_30(m):
            return "When " + m[1] + " gets a \"" + m[2] + "\" event, runs the function below"
        def fn_m_31(m):
            return "Finds " + ("all elements" if m[1] else "the first element") + " matching " + m[2] + " on the page"
        def fn_m_32(m):
            return ("Adds 1 to " if m[2] == "++" else "Subtracts 1 from ") + m[1]
        def fn_m_33(m):
            return "Updates " + m[1] + " using " + m[2] + " with " + m[3]
        def fn_m_34(m):
            return "Sets " + m[1] + " to " + m[2]
        def fn_m_35(m):
            return "Brings in " + m[1] + " from " + m[2]
        def fn_5():
            return "Makes this available to other files"
        def fn_m_36(m):
            return "Defines the class " + m[1] + (", built on " + m[2] if m[2] else "")
        def fn_m_37(m):
            return "Runs when a new object is made" + (", taking " + m[1].trim() if m[1].trim() else "")
        def fn_m_38(m):
            return None if regex(r"^(if|for|while|switch|catch|function)$", "").test(m[1]) else "A method called " + m[1] + (" taking " + m[2].trim() if m[2].trim() else "")
        def fn_m_39(m):
            return "Calls " + m[1] + " with " + (m[2].trim() or "nothing")
        R = [[regex(r"^\s*\/\/\s?(.*)$", ""), fn_m], [regex(r"^\s*(?:export\s+)?(?:async\s+)?function\s*\*?\s*(\w+)\s*\(([^)]*)\)", ""), fn_m_2], [regex(r"^\s*(?:export\s+)?(const|let|var)\s+(\w+)\s*=\s*(?:async\s*)?\(([^)]*)\)\s*=>", ""), fn_m_3], [regex(r"^\s*(?:export\s+)?(const|let|var)\s+(\w+)\s*=\s*(?:async\s*)?(\w+)\s*=>", ""), fn_m_4], [regex(r"^\s*(const|let|var)\s+\{([^}]*)\}\s*=\s*(.*?);?\s*$", ""), fn_m_5], [regex(r"^\s*(const|let|var)\s+\[([^\]]*)\]\s*=\s*(.*?);?\s*$", ""), fn_m_6], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*await\s+(.*?);?\s*$", ""), fn_m_7], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*new\s+(\w+)", ""), fn_m_8], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.map\(", ""), fn_m_9], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.filter\(", ""), fn_m_10], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.reduce\(", ""), fn_m_11], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.sort\(", ""), fn_m_12], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*\[\s*\]", ""), fn_m_13], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*\{\s*\}", ""), fn_m_14], [regex(r"^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?);?\s*$", ""), fn_m_15], [regex(r"^\s*for\s*\(\s*(?:const|let|var)\s+(\w+)\s+of\s+(.+?)\)", ""), fn_m_16], [regex(r"^\s*for\s*\(\s*(?:const|let|var)\s+(\w+)\s+in\s+(.+?)\)", ""), fn_m_17], [regex(r"^\s*for\s*\(\s*(?:let|var)?\s*(\w+)\s*=\s*([^;]+);\s*([^;]+);", ""), fn_m_18], [regex(r"^\s*while\s*\((.*)\)", ""), fn_m_19], [regex(r"^\s*\}?\s*else\s+if\s*\((.*)\)", ""), fn_m_20], [regex(r"^\s*if\s*\((.*)\)\s*(\{|return|throw|break|continue)?", ""), fn_m_21], [regex(r"^\s*\}?\s*else\b", ""), fn_2], [regex(r"^\s*switch\s*\((.*)\)", ""), fn_m_22], [regex(r"^\s*case\s+(.+):", ""), fn_m_23], [regex(r"^\s*try\s*\{?", ""), fn_3], [regex(r"^\s*\}?\s*catch\s*(?:\((\w+)\))?", ""), fn_m_24], [regex(r"^\s*\}?\s*finally\b", ""), fn_4], [regex(r"^\s*return\s+(.*?);?\s*$", ""), fn_m_25], [regex(r"^\s*throw\s+(.*?);?\s*$", ""), fn_m_26], [regex(r"^\s*await\s+(.*?);?\s*$", ""), fn_m_27], [regex(r"^\s*console\.(log|error|warn)\((.*)\);?\s*$", ""), fn_m_28], [regex(r"^\s*(\w+(?:\.\w+)*)\.push\((.*)\);?\s*$", ""), fn_m_29], [regex("^\\s*(\\w+(?:\\.\\w+)*)\\.addEventListener\\(\\s*['\"](\\w+)['\"]", ""), fn_m_30], [regex(r"^\s*document\.querySelector(All)?\((.*?)\)", ""), fn_m_31], [regex(r"^\s*(\w+(?:\.\w+)*)\s*(\+\+|--);?\s*$", ""), fn_m_32], [regex(r"^\s*(\w+(?:\.\w+)*)\s*([+\-*\/%]|\|\||&&|\?\?)=\s*(.*?);?\s*$", ""), fn_m_33], [regex(r"^\s*(\w+(?:\.\w+|\[[^\]]+\])*)\s*=\s*(.*?);?\s*$", ""), fn_m_34], [regex("^\\s*import\\s+(.*?)\\s+from\\s+['\"](.*?)['\"]", ""), fn_m_35], [regex(r"^\s*(?:module\.exports|export\s+default)\b", ""), fn_5], [regex(r"^\s*class\s+(\w+)(?:\s+extends\s+(\w+))?", ""), fn_m_36], [regex(r"^\s*constructor\s*\(([^)]*)\)", ""), fn_m_37], [regex(r"^\s*(?:async\s+)?(\w+)\s*\(([^)]*)\)\s*\{\s*$", ""), fn_m_38], [regex(r"^\s*(\w+(?:\.\w+)*)\((.*)\);?\s*$", ""), fn_m_39]]
        def each_l_4(l, i):
            if not l.trim() or regex(r"^\s*[{}()\];,]+\s*$", "").test(l):
                return
            for rx, f in R:
                m = rx.exec(l)
                if m:
                    t = f(m)
                    if t:
                        out.push({"line": i + 1, "code": l.trim(), "text": t})
                    break
        lines.forEach(each_l_4)
        return out
    def explainPy(src):
        lines = src.split("\n")
        out = []
        def fn_m_40(m):
            return "A note for people: \"" + m[1] + "\""
        def fn_m_41(m):
            return "Defines the function " + m[1] + (" that takes " + m[2].trim() if m[2].trim() else " (no inputs)")
        def fn_m_42(m):
            return "Defines the class " + m[1]
        def fn_m_43(m):
            return "Loops over each " + m[1] + " in " + m[2]
        def fn_m_44(m):
            return "Repeats while " + m[1]
        def fn_m_45(m):
            return "Otherwise, if " + m[1]
        def fn_m_46(m):
            return "If " + m[1]
        def fn_6():
            return "Otherwise"
        def fn_7():
            return "Tries something that might fail"
        def fn_m_47(m):
            return "If it fails" + (" with " + m[1] if m[1] else "")
        def fn_8():
            return "Runs no matter what"
        def fn_m_48(m):
            return "Uses " + m[1] + " as " + m[2] + " and cleans up after"
        def fn_m_49(m):
            return "Gives back " + m[1] if m[1] else "Stops the function"
        def fn_m_50(m):
            return "Raises the error " + m[1]
        def fn_m_51(m):
            return "Prints " + m[1]
        def fn_m_52(m):
            return "Brings in " + m[1]
        def fn_m_53(m):
            return "Brings in " + m[2] + " from " + m[1]
        def fn_m_54(m):
            return "Builds the list " + m[1] + " from every " + m[3] + " in " + m[4] + (" where " + m[5] if m[5] else "")
        def fn_m_55(m):
            return "Sets " + m[1] + " to " + m[2]
        def fn_m_56(m):
            return "Updates " + m[1] + " with " + m[2] + " " + m[3]
        def fn_m_57(m):
            return "Calls " + m[1] + " with " + (m[2].trim() or "nothing")
        def fn_m_58(m):
            return "A decorator: wraps the function below with " + m[1]
        R = [[regex(r"^\s*#\s?(.*)$", ""), fn_m_40], [regex(r"^\s*def\s+(\w+)\s*\(([^)]*)\)", ""), fn_m_41], [regex(r"^\s*class\s+(\w+)", ""), fn_m_42], [regex(r"^\s*for\s+(\w+)\s+in\s+(.*):", ""), fn_m_43], [regex(r"^\s*while\s+(.*):", ""), fn_m_44], [regex(r"^\s*elif\s+(.*):", ""), fn_m_45], [regex(r"^\s*if\s+(.*):", ""), fn_m_46], [regex(r"^\s*else\s*:", ""), fn_6], [regex(r"^\s*try\s*:", ""), fn_7], [regex(r"^\s*except\s*(.*):", ""), fn_m_47], [regex(r"^\s*finally\s*:", ""), fn_8], [regex(r"^\s*with\s+(.*?)\s+as\s+(\w+)\s*:", ""), fn_m_48], [regex(r"^\s*return\s*(.*)$", ""), fn_m_49], [regex(r"^\s*raise\s+(.*)$", ""), fn_m_50], [regex(r"^\s*print\((.*)\)\s*$", ""), fn_m_51], [regex(r"^\s*import\s+(.*)$", ""), fn_m_52], [regex(r"^\s*from\s+(\S+)\s+import\s+(.*)$", ""), fn_m_53], [regex(r"^\s*(\w+)\s*=\s*\[(.*)\s+for\s+(\w+)\s+in\s+(.*?)(?:\s+if\s+(.*))?\]\s*$", ""), fn_m_54], [regex(r"^\s*(\w+)\s*=\s*(.*)$", ""), fn_m_55], [regex(r"^\s*(\w+(?:\.\w+)*)\s*([+\-*\/]=)\s*(.*)$", ""), fn_m_56], [regex(r"^\s*(\w+(?:\.\w+)*)\((.*)\)\s*$", ""), fn_m_57], [regex(r"^\s*@(\w+)", ""), fn_m_58]]
        def each_l_5(l, i):
            if not l.trim():
                return
            for rx, f in R:
                m = rx.exec(l)
                if m:
                    out.push({"line": i + 1, "code": l.trim(), "text": f(m)})
                    break
        lines.forEach(each_l_5)
        return out
    def explain(src, lang):
        return explainPy(src) if (lang or guessLang(src)) == "py" else explainJS(src)
    # =============================================================== complexity (an honest estimate from the code's shape)
    def complexity(src):
        tk = sig(tokenize(src))
        loopKw = regex(r"^(for|while|do)$", "")
        iter = regex(r"^(forEach|map|filter|reduce|some|every|find|findIndex|flatMap|includes|indexOf|sort)$", "")
        fns = []
        # function name + body range
        cfor let i = 0; i < tk.length; i += 1:
            name = None
            open = -1
            if tk[i].v == "function" and tk[i + 1] and (tk[i + 1].t == "id" or tk[i + 1].v == "("):
                name = tk[i + 1].v if tk[i + 1].t == "id" else "(anonymous)"
                def find_index_x_4(x, k):
                    return k > i and x.v == "{"
                open = tk.findIndex(find_index_x_4)
            elif tk[i].v == "=>" and tk[i - 1]:
                const b = tk[i + 1]
                let k = i - 1
                while k > 0 and tk[k].v != "=" and tk[k].v != "," and not (tk[k].v == "(" and tk[k - 1] and tk[k - 1].v != "="):
                    if tk[k].v == ")" and False:
                        break
                    k -= 1
                def fn_9():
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
                    if tk[p] and tk[p].v == "async":
                        p -= 1
                    return tk[p - 1].v if tk[p] and tk[p].v == "=" and tk[p - 1] and tk[p - 1].t == "id" else "(anonymous)"
                nm = fn_9
                name = nm()
                if b and b.v == "{":
                    open = i + 1
                elif b:
                    let d = 0
                    let e = i + 1
                    cfor ; e < tk.length; e += 1:
                        const x = tk[e].v
                        if tk[e].t == "punc" and "([{".indexOf(x) >= 0:
                            d += 1
                        elif tk[e].t == "punc" and ")]}".indexOf(x) >= 0:
                            d -= 1
                            if d < 0:
                                break
                        elif d == 0 and (x == ";" or x == "," and False):
                            break
                        elif d == 0 and tk[e].line > tk[i].line and not regex(r"^[?:.+\-*\/&|=<>%]", "").test(x) and not regex(r"^[?:.+\-*\/&|=<>%,(]$", "").test(tk[e - 1].v):
                            break
                    fns.push({"name": name, "from": i + 1, "to": Math.max(i + 1, e - 1)})
                    continue
            if open >= 0:
                dep = 0
                end = open
                cfor ; end < tk.length; end += 1:
                    if tk[end].v == "{":
                        dep += 1
                    elif tk[end].v == "}":
                        dep -= 1
                        if not dep:
                            break
                fns.push({"name": name, "from": open, "to": end})
        results = []
        def keep_f(f):
            return f.name != "(anonymous)"
        def each_f(f):
            depth = 0
            max = 0
            sorts = 0
            selfCalls = 0
            stack = []
            cfor let i = f.from; i <= f.to; i += 1:
                t = tk[i]
                if t.t == "kw" and loopKw.test(t.v):
                    let k = i + 1
                    while k < tk.length and tk[k].v != "{" and not (tk[k].v == ";" and False):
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
                        if tk[k] and tk[k].v == "{":
                            break
                        if k - i > 60:
                            break
                    stack.push({"at": k, "kind": "loop"})
                    depth += 1
                    max = Math.max(max, depth)
                elif t.t == "id" and iter.test(t.v) and tk[i - 1] and tk[i - 1].v == "." and tk[i + 1] and tk[i + 1].v == "(":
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
                if t.t == "id" and t.v == f.name and tk[i + 1] and tk[i + 1].v == "(" and not (tk[i - 1] and (tk[i - 1].v == "function" or tk[i - 1].v == ".")):
                    selfCalls += 1
                # a loop ends at its closing brace
                if t.v == "}":
                    # handled by position below
                    pass
                while stack.length:
                    s = stack[stack.length - 1]
                    if s.kind == "iter" and i >= s.at:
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
                why = "calls itself " + selfCalls + " times per run, so the work can double at every level (like naive Fibonacci). Memoizing usually fixes this"
            elif selfCalls == 1:
                big = "O(n^" + (max + 1) + ") or O(n * depth)" if max else "O(n) (recursion)"
                why = "calls itself once" + (" and also loops" if max else "") + ". Watch the recursion depth: very deep inputs overflow the stack"
            elif max >= 1:
                big = ("O(n log n)" if sorts else "O(n)") if max == 1 else "O(n^" + max + ")"
                why = "one pass over the data" + (" plus a sort" if sorts else "") if max == 1 else "loops nested " + max + " deep, so the work multiplies. With 10,000 items that is about " + Math.pow(10000, max).toExponential(0).replace("e+", " x 10^") + " steps"
            elif sorts:
                big = "O(n log n)"
                why = "dominated by the sort"
            else:
                big = "O(1)"
                why = "no loops or recursion, it takes about the same time for any input"
            results.push({"name": f.name, "big": big, "why": why})
        fns.filter(keep_f).forEach(each_f)
        return results
    # =============================================================== error decoder
    def fn_m_59(m):
        return {"t": "Reading a property of " + m[1], "why": "You asked for " + ("\"." + m[2] + "\" " if m[2] else "a property ") + "of something that is " + m[1] + " at that moment, so there is nothing to read from.", "fix": ["Print the thing right before this line to see why it is " + m[1] + " (a typo, data that has not loaded yet, or a function that returned nothing).", "Guard it: `value?." + (m[2] or "property") + "` (optional chaining), or `if (value) { ... }`.", "If it comes from an async call, make sure you used `await`."]}
    def fn_m_60(m):
        return {"t": m[1] + " is not a function", "why": "You tried to call " + m[1] + "(...) but it holds something else (undefined, a number, an object) instead of a function.", "fix": ["Check the spelling and capital letters of " + m[1] + ".", "Make sure the file or library that defines it loaded before this line runs.", "You may have overwritten it with a variable of the same name."]}
    def fn_m_61(m):
        return {"t": m[1] + " is not defined", "why": "The name " + m[1] + " was used but never created in a place this code can see.", "fix": ["Check for a typo in the name.", "Declare it first: `const " + m[1] + " = ...`.", "If it lives in another file, import it or load that script first."]}
    def fn_10():
        return {"t": "Assignment to a constant", "why": "A variable made with const cannot be given a new value.", "fix": ["Change const to let if the value really must change.", "Or change what is inside it (list.push, obj.key = ...), which is allowed for const objects."]}
    def fn_11():
        return {"t": "Got HTML where JSON was expected", "why": "The server answered with a web page (often an error page or a login page), and the code tried to read it as JSON.", "fix": ["Open the URL in the browser and look at what it really returns.", "Check the address and that you are logged in.", "Look at `response.status` before calling `.json()`."]}
    def fn_12():
        return {"t": "A syntax error", "why": "The code is not written in a shape JavaScript understands: usually a missing or extra bracket, quote, comma or parenthesis.", "fix": ["Look at the line named in the message and the line just above it.", "Check that every ( [ { and quote has its partner (paste the code into Review and I will check the brackets).", "A trailing comma, a missing comma between items, or a stray character is the usual cause."]}
    def fn_13():
        return {"t": "Too much recursion", "why": "A function kept calling itself and never stopped, until the computer ran out of room for the calls.", "fix": ["Make sure there is a base case that returns without calling itself again.", "Check that every call moves toward the base case (a smaller number, a shorter list).", "For very deep problems use a loop with your own stack."]}
    def fn_14():
        return {"t": "The request was blocked or failed", "why": "The browser could not reach the address, or the server did not allow your page to read the answer (CORS).", "fix": ["Check the address and your connection.", "For CORS, the server must send an Access-Control-Allow-Origin header; you cannot fix that from the page. Use a server of your own as a go-between.", "Mixing http and https pages can also be blocked."]}
    def fn_15():
        return {"t": "A promise failed and nobody caught it", "why": "An async call threw an error, and no .catch or try/catch handled it.", "fix": ["Wrap the await in try/catch, or add `.catch(err => ...)`.", "Read the message under it, it names the real problem."]}
    def fn_16():
        return {"t": "Impossible array size", "why": "Something asked for an array with a negative, fractional or gigantic length.", "fix": ["Print the number you pass to `new Array(...)` or `Array.from({ length })`."]}
    def fn_17():
        return {"t": "NaN (not a number)", "why": "A calculation got something that is not a number, like text, undefined, or empty input.", "fix": ["Print each value before the math.", "Convert on purpose: `Number(text)`, and check with `Number.isNaN(x)`."]}
    def fn_18():
        return {"t": "Python indentation error", "why": "Python uses the spaces at the start of lines to know what belongs together. They do not line up here.", "fix": ["Use 4 spaces for each level and never mix tabs and spaces.", "After a line ending with a colon (:) the next line must be indented."]}
    def fn_m_62(m):
        return {"t": m[1] + " is not defined", "why": "Python has no variable or function called " + m[1] + " at that point.", "fix": ["Check the spelling.", "Create it before using it, or import it: `import " + m[1] + "`."]}
    def fn_m_63(m):
        return {"t": "Missing key " + m[1], "why": "You looked up the key " + m[1] + " in a dictionary that does not have it.", "fix": ["Use `d.get(" + m[1] + ", default)` to avoid the error.", "Or check first: `if " + m[1] + " in d:`."]}
    def fn_19():
        return {"t": "Index out of range", "why": "You asked for a position that is past the end of the list.", "fix": ["Remember lists start at 0, so the last position is len(x) - 1.", "Check `len(x)` before indexing, or loop with `for item in x`."]}
    def fn_m_64(m):
        return {"t": "Missing module " + m[1], "why": "Python cannot find " + m[1] + ": it is not installed, or you are in a different environment.", "fix": ["Install it: `pip install " + m[1].split(".")[0] + "`.", "Check you are using the same Python where you installed it.", "If it is your own file, it must be in the same folder."]}
    def fn_m_65(m):
        return {"t": "Mixing " + m[2] + " and " + m[3], "why": "The " + m[1] + " operator cannot combine a " + m[2] + " with a " + m[3] + ".", "fix": ["Convert one side: `int(text)`, `str(number)`.", "Print `type(x)` for each value to see what they really are."]}
    def fn_m_66(m):
        return {"t": "Text plus " + m[1], "why": "You joined text with a " + m[1] + " using +.", "fix": ["Use an f-string: `f\"Total: {value}\"`, or `str(value)`."]}
    def fn_20():
        return {"t": "Division by zero", "why": "Something was divided by 0.", "fix": ["Check the divisor before dividing: `if b != 0:`."]}
    def fn_m_67(m):
        return {"t": "None has no ." + m[1], "why": "A variable you expected to hold an object holds None (often a function that forgot to return, or a search that found nothing).", "fix": ["Print the variable first.", "Make sure the function returns the value, and check for None before using it."]}
    def fn_21():
        return {"t": "Python syntax error", "why": "A line is not written the way Python needs, often a missing colon, bracket or quote on the line before the one it points to.", "fix": ["Look at the named line and the one above it.", "Lines starting if, for, while, def, class and else must end with a colon.", "print needs parentheses: print(\"hi\")."]}
    def fn_22():
        return {"t": "Used before it was set", "why": "Inside a function you assigned to a variable that also exists outside, so Python treats it as local and it has no value yet.", "fix": ["Pass it in as a parameter, or declare `global name` / `nonlocal name` if you really mean the outer one."]}
    def fn_m_68(m):
        return {"t": m[1] + " used too early", "why": "A let or const variable was used before the line that creates it ran.", "fix": ["Move the declaration above where you use it."]}
    def fn_m_69(m):
        return {"t": "Unknown column " + (m[1] or m[2]), "why": "The query names a column that the table does not have.", "fix": ["Check the spelling with `PRAGMA table_info(table);` or `DESCRIBE table;`.", "If you gave the table an alias, use it: `t." + (m[1] or m[2]) + "`."]}
    def fn_m_70(m):
        return {"t": "SQL syntax error", "why": "The query broke the grammar near \"" + (m[1] or m[2]) + "\".", "fix": ["Check commas between columns (and none after the last one), quotes, and keyword spelling.", "Look at the word just BEFORE the one named."]}
    def fn_23():
        return {"t": "Port already in use", "why": "Another program (maybe an old copy of this one) is already listening on that port.", "fix": ["Stop the other process, or choose another port."]}
    def fn_24():
        return {"t": "File not found", "why": "The path points to a file or folder that is not there.", "fix": ["Check the spelling and the folder you run the program from.", "Print the full path you are using."]}
    def fn_25():
        return {"t": "Permission denied", "why": "This user is not allowed to read, write or run that.", "fix": ["Check the file permissions and the folder you are writing to."]}
    def fn_m_71(m):
        return {"t": "Cannot find module " + (m[1] or ""), "why": "Node cannot find that package or file.", "fix": ["Run `npm install` in the project folder.", "For your own files, the path must start with ./ and be correct."]}
    ERRORS = [[regex(r"Cannot read propert(?:y|ies) of (undefined|null)(?: \(reading '(.+?)'\))?", "i"), fn_m_59], [regex(r"(\w[\w.]*) is not a function", "i"), fn_m_60], [regex(r"(\w+) is not defined", "i"), fn_m_61], [regex(r"Assignment to constant variable", "i"), fn_10], [regex("Unexpected token ['\"]?<|Unexpected token '<'|JSON\\.parse.*(<|Unexpected token)", "i"), fn_11], [regex(r"Unexpected token|Unexpected end of (?:JSON )?input|SyntaxError: Invalid or unexpected token|missing \) after argument list", "i"), fn_12], [regex(r"Maximum call stack size exceeded|RecursionError", "i"), fn_13], [regex(r"Failed to fetch|NetworkError|net::ERR|CORS|Access-Control-Allow-Origin", "i"), fn_14], [regex(r"(?:Uncaught )?\(in promise\)|Unhandled(?:Promise)?Rejection", "i"), fn_15], [regex(r"Invalid array length|Array buffer allocation failed", "i"), fn_16], [regex(r"NaN", ""), fn_17], [regex(r"IndentationError|unexpected indent|expected an indented block", "i"), fn_18], [regex(r"NameError: name '(\w+)' is not defined", "i"), fn_m_62], [regex("KeyError: ['\"]?(.+?)['\"]?$", "im"), fn_m_63], [regex(r"IndexError: (?:list|string|tuple) index out of range", "i"), fn_19], [regex("ModuleNotFoundError: No module named ['\"](.+?)['\"]", "i"), fn_m_64], [regex(r"TypeError: unsupported operand type\(s\) for (.+?): '(\w+)' and '(\w+)'", "i"), fn_m_65], [regex(r'can only concatenate str \(not "(\w+)"\) to str', "i"), fn_m_66], [regex(r"ZeroDivisionError", "i"), fn_20], [regex(r"AttributeError: 'NoneType' object has no attribute '(\w+)'", "i"), fn_m_67], [regex(r"SyntaxError: (?:invalid syntax|expected ':'|Missing parentheses)", "i"), fn_21], [regex(r"UnboundLocalError", "i"), fn_22], [regex("ReferenceError: Cannot access ['\"]?(\\w+)['\"]? before initialization", "i"), fn_m_68], [regex("no such column: (\\w+)|Unknown column ['\"](\\w+)['\"]", "i"), fn_m_69], [regex("syntax error at or near ['\"]?(\\w+)|near ['\"](\\w+)['\"]: syntax error", "i"), fn_m_70], [regex(r"EADDRINUSE", "i"), fn_23], [regex(r"ENOENT|No such file or directory|FileNotFoundError", "i"), fn_24], [regex(r"Permission denied|EACCES", "i"), fn_25], [regex("Module not found|Cannot find module ['\"](.+?)['\"]", "i"), fn_m_71]]
    def decodeError(text):
        for rx, f in ERRORS:
            m = rx.exec(text)
            if m:
                return f(m)
        return None
    # =============================================================== find functions to test
    def findFunctions(src):
        tk = sig(tokenize(src))
        fns = []
        seen = Set()
        cfor let i = 0; i < tk.length; i += 1:
            name = None
            p = None
            async_ = False
            if tk[i].v == "function" and tk[i + 1] and tk[i + 1].t == "id" and tk[i + 2] and tk[i + 2].v == "(":
                name = tk[i + 1].v
                p = i + 2
                async_ = not not (tk[i - 1] and tk[i - 1].v == "async")
            elif (tk[i].v == "const" or tk[i].v == "let") and tk[i + 1] and tk[i + 1].t == "id" and tk[i + 2] and tk[i + 2].v == "=":
                j = i + 3
                if tk[j] and tk[j].v == "async":
                    async_ = True
                    j += 1
                if tk[j] and tk[j].v == "function":
                    name = tk[i + 1].v
                    p = j + 1 if tk[j + 1] and tk[j + 1].v == "(" else j + 2
                elif tk[j] and tk[j].v == "(":
                    let d = 0
                    let k = j
                    cfor ; k < tk.length; k += 1:
                        if tk[k].v == "(":
                            d += 1
                        elif tk[k].v == ")":
                            d -= 1
                            if not d:
                                break
                    if tk[k + 1] and tk[k + 1].v == "=>":
                        name = tk[i + 1].v
                        p = j
                elif tk[j] and tk[j].t == "id" and tk[j + 1] and tk[j + 1].v == "=>":
                    name = tk[i + 1].v
                    fns.push({"name": name, "params": [tk[j].v], "async": async_})
                    seen.add(name)
                    continue
            if name and p != None and not seen.has(name):
                ps = []
                let d = 0
                cur = []
                cfor let k = p; k < tk.length; k += 1:
                    if tk[k].v == "(" or tk[k].v == "[" or tk[k].v == "{":
                        d += 1
                    elif tk[k].v == ")" or tk[k].v == "]" or tk[k].v == "}":
                        d -= 1
                        if d == 0:
                            break
                    elif d == 1 and tk[k].v == ",":
                        ps.push(cur)
                        cur = []
                        continue
                    if d >= 1 and k > p:
                        cur.push(tk[k])
                if cur.length:
                    ps.push(cur)
                def map_x_2(x):
                    return x[0].v if x[0] and x[0].t == "id" else (x[1].v if x[0] and x[0].v == "..." and x[1] else "arg")
                fns.push({"name": name, "params": ps.map(map_x_2), "async": async_})
                seen.add(name)
        return fns
    PROBE = {"num": [0, 1, 2, 5, -3, 10, 2.5], "str": ["", "a", "hello", "Hello, World!", "racecar", "  spaced  "], "arr": [[], [1], [3, 1, 2], [1, 2, 2, 3], ["b", "a"], [5, 5, 5]], "obj": [{}, {"a": 1}, {"a": 1, "b": {"c": 2}}], "bool": [True, False]}
    def probesFor(name, count):
        n = name.toLowerCase()
        if regex(r"^(s|str|string|text|word|name|line|input|sentence|title|msg|message|path|url|query|email|char)$", "").test(n) or regex(r"(str|text|word|name)$", "").test(n):
            return PROBE.str
        if regex(r"^(arr|array|list|items|nums|numbers|values|xs|data|rows|arr1|arr2)$", "").test(n) or regex(r"(list|arr|items|nums|s)$", "").test(n) and not regex(r"^(is|has)", "").test(n) and n.length > 2 and not regex(r"(class|pass|status|address|process|alias)$", "").test(n):
            return PROBE.arr
        if regex(r"^(o|obj|object|options|opts|config|map|dict|record|item|user)$", "").test(n):
            return PROBE.obj
        if regex(r"^(flag|is\w*|has\w*|enabled|on|ok|reverse|desc)$", "").test(n):
            return PROBE.bool
        return PROBE.num
    def buildProbeCalls(fn, cap):
        def map_p(p):
            return probesFor(p)
        sets = fn.params.map(map_p) if fn.params.length else [[undefined]]
        calls = []
        def pick(set, k):
            return set[k % set.length]
        def reduce_m(m, s):
            return Math.max(m, s.length)
        total = Math.min(cap or 10, Math.max(sets.reduce(reduce_m, 1), 1) + (4 if sets.length > 1 else 0))
        cfor let k = 0; k < total; k += 1:
            def map_s(s, i):
                return pick(s, k + i * (2 if i % 2 else 0))
            calls.push(sets.map(map_s) if fn.params.length else [])
        # drop duplicates
        seen = Set()
        def keep_c(c):
            key = JSON.stringify(c)
            if seen.has(key):
                return False
            seen.add(key)
            return True
        return calls.filter(keep_c)
    WORKER_SRC = "\nconst out = [];\nconst fmt = (v) => { try { if (v === undefined) return 'undefined'; if (typeof v === 'function') return '[function]'; if (typeof v === 'bigint') return v + 'n'; if (typeof v === 'number' && !isFinite(v)) return String(v); if (typeof v === 'string') return JSON.stringify(v); return JSON.stringify(v, (k, x) => (typeof x === 'bigint' ? x + 'n' : x === undefined ? '__undef' : x)).replace(/\"__undef\"/g, 'undefined'); } catch (e) { return String(v); } };\nconst console = { log: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), error: (...a) => out.push({ k: 'err', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), warn: (...a) => out.push({ k: 'warn', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), info: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), table: (x) => out.push({ k: 'log', t: fmt(x) }) };\nonmessage = async (e) => {\n  const { mode, code, calls } = e.data;\n  try {\n    if (mode === 'run') {\n      const AsyncFn = Object.getPrototypeOf(async function () {}).constructor;\n      const f = new AsyncFn('console', code);\n      const r = await f(console);\n      postMessage({ ok: true, out, result: r === undefined ? null : fmt(r) });\n    } else {\n      const names = calls.map((c) => c.name);\n      const f = new Function('console', code + '\\n;return {' + names.join(',') + '};');\n      const fns = f(console); const rows = [];\n      for (const c of calls) {\n        for (const args of c.args) {\n          const row = { name: c.name, args: fmt(args).slice(1, -1) };\n          try { let r = fns[c.name](...args); if (r && typeof r.then === 'function') r = await r; row.res = fmt(r); try { let r2 = fns[c.name](...args); if (r2 && typeof r2.then === 'function') r2 = await r2; row.same = fmt(r2) === row.res; } catch (e2) { row.same = false; } } catch (err) { row.err = (err && err.name ? err.name : 'Error') + ': ' + (err && err.message); }\n          rows.push(row);\n        }\n      }\n      postMessage({ ok: true, out, rows });\n    }\n  } catch (err) { postMessage({ ok: false, out, error: (err && err.name ? err.name : 'Error') + ': ' + (err && err.message), stack: err && err.stack ? String(err.stack).split('\\n').slice(0, 3).join('\\n') : '' }); }\n};"
    def sandbox(payload, ms):
        def fn_resolve(resolve):
            let w
            try:
                w = Worker(URL.createObjectURL(Blob([WORKER_SRC], {"type": "text/javascript"})))
            except Exception as e:
                resolve({"ok": False, "error": "This browser cannot run the sandbox (Web Workers are blocked)", "out": []})
                return
            def later_2():
                w.terminate()
                resolve({"ok": False, "error": "Stopped after " + (ms or 3000) / 1000 + " seconds: the code is still running (an endless loop, or very slow work)", "out": [], "timeout": True})
            t = setTimeout(later_2, ms or 3000)
            def onmessage_2(e):
                clearTimeout(t)
                w.terminate()
                resolve(e.data)
            w.onmessage = onmessage_2
            def onerror_2(e):
                clearTimeout(t)
                w.terminate()
                resolve({"ok": False, "error": "SyntaxError: " + (e.message or "the code could not be read"), "out": []})
                e.preventDefault and e.preventDefault()
            w.onerror = onerror_2
            w.postMessage(payload)
        return Promise(fn_resolve)
    def run(code, ms):
        return sandbox({"mode": "run", "code": code}, ms)
    async def makeTests(src):
        fns = findFunctions(src)
        if not fns.length:
            return {"fns": fns, "rows": [], "none": True}
        def map_f(f):
            return {"name": f.name, "args": buildProbeCalls(f, 9)}
        calls = fns.map(map_f)
        r = await sandbox({"mode": "tests", "code": src, "calls": calls}, 5000)
        if not r.ok:
            return {"fns": fns, "rows": [], "error": r.error}
        # assert block from stable, non-throwing rows
        def keep_x_2(x):
            return not x.err and x.same and x.res != undefined
        def map_x_3(x):
            return "assert.deepStrictEqual(" + x.name + "(" + x.args + "), " + x.res + ");"
        asserts = r.rows.filter(keep_x_2).map(map_x_3)
        return {"fns": fns, "rows": r.rows, "asserts": asserts}
    root.Coda = {"tokenize": tokenize, "lint": lint, "autofix": autofix, "explain": explain, "complexity": complexity, "decodeError": decodeError, "findFunctions": findFunctions, "makeTests": makeTests, "run": run, "guessLang": guessLang, "sandbox": sandbox}
fn_root_k0ey(window if typeof(window) != "undefined" else globalThis)
