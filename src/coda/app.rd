# radix: js wrap
# Coda: the chat, the workbench and the brain that picks the right tool. Everything runs in this browser.
js("'use strict'")
$ = lambda s, r=document: r.querySelector(s)
C = window.Coda
LS = window.LibSkills
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
log = $("#log")
code = $("#code")
out = $("#out")
gut = $("#gut")
q = $("#q")
LANGS = {"js": "JavaScript", "py": "Python", "html": "HTML", "css": "CSS", "sql": "SQL", "sh": "Shell"}
def toast(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    setTimeout(lambda: t.remove(), 2200)
# ---------- syntax colors ----------
def hl(src, lang):
    if lang == "js":
        const toks = C.tokenize(src)
        let o = ""
        let at = 0
        let lines = src.split("\n")
        let pos = [0]
        lines.forEach(lambda l: pos.push((pos[pos.length - 1] + l.length) + 1))
        # rebuild by scanning the source again for each token (tokens carry only text and line)
        let i = 0
        const cls = {"kw": "k", "str": "s", "tpl": "s", "num": "n", "com": "c", "re": "r"}
        for t in toks:
            const j = src.indexOf(t.v, i)
            if j < 0:
                continue
            o += esc(src.slice(i, j))
            o += (((("<span class=\"" + cls[t.t]) + "\">") + esc(t.v)) + "</span>") if cls[t.t] else esc(t.v)
            i = j + t.v.length
        return o + esc(src.slice(i))
    kws = {"py": "def class return if elif else for while in not and or is import from as with try except finally raise yield lambda pass break continue None True False async await global", "sql": "SELECT FROM WHERE JOIN LEFT RIGHT INNER ON GROUP BY ORDER HAVING LIMIT OFFSET INSERT INTO VALUES UPDATE SET DELETE CREATE TABLE WITH AS UNION ALL AND OR NOT NULL IN OVER PARTITION CONFLICT DO RECURSIVE", "sh": "if then else fi for do done while in echo cd ls grep find sed xargs mv rm mkdir", "css": "", "html": ""}[lang] or ""
    rx = new RegExp(("(\\/\\/.*|#.*|--.*|\\/\\*[\\s\\S]*?\\*\\/)|(\"(?:\\\\.|[^\"\\\\\\n])*\"|'(?:\\\\.|[^'\\\\\\n])*')|(\\b\\d+(?:\\.\\d+)?\\b)|(\\b(?:" + (kws.split(" ").join("|") if kws else "(?!)")) + ")\\b)", "gi")
    return esc(src).replace(regex("&quot;", "g"), "\"").replace(rx, lambda m, c, s, n, k: (("<span class=\"c\">" + c) + "</span>") if c else ((("<span class=\"s\">" + s) + "</span>") if s else ((("<span class=\"n\">" + n) + "</span>") if n else (("<span class=\"k\">" + k) + "</span>"))))
def codeBlock(src, lang):
    box = document.createElement("div")
    box.className = "code"
    nm = (LANGS[lang] or lang) or "code"
    box.innerHTML = (((((("<div class=\"ch\"><span>" + esc(nm)) + "</span><button data-a=\"copy\">Copy</button><button data-a=\"open\">Open in editor</button>") + ("<button data-a=\"run\">Run</button>" if (lang == "js") else "")) + ("<button data-a=\"preview\">Preview</button>" if (lang == "html") else "")) + "</div><pre>") + hl(src, lang)) + "</pre>"
    @arrow
    def _cbb92p_1(e):
        b = e.target.closest("[data-a]")
        if not b:
            return
        a = b.dataset.a
        if a == "copy":
            try:
                navigator.clipboard.writeText(src)
                toast("Copied!")
            except Exception as er:
                toast("Could not copy")
        elif a == "open":
            setCode(src, lang)
            toast("Opened in the editor")
        elif a == "run":
            setCode(src, "js")
            runCode()
        elif a == "preview":
            let f = box.querySelector("iframe")
            if f:
                f.remove()
                return
            f = document.createElement("iframe")
            f.className = "pv"
            f.setAttribute("sandbox", "allow-scripts")
            f.srcdoc = ("<!doctype html><meta charset=\"utf-8\"><body style=\"margin:12px;font-family:system-ui\">" + src) + "</body>"
            box.append(f)
    box.addEventListener("click", _cbb92p_1)
    return box
# a small renderer for the words in a message: code fences, `code`, **bold**, lists
def render(md):
    wrap = document.createElement("div")
    wrap.style.cssText = "display:flex;flex-direction:column;gap:8px"
    parts = String(md).split(regex("(```[\\w+-]*\\n[\\s\\S]*?```)", "g"))
    @arrow
    def _cbb92p_2(p):
        f = regex("^```([\\w+-]*)\\n([\\s\\S]*?)```$", "").exec(p)
        if f:
            wrap.append(codeBlock(f[2].replace(regex("\\n$", ""), ""), f[1] or "js"))
            return
        if not p.trim():
            return
        lines = p.trim().split("\n")
        list = None
        inline = lambda t: esc(t).replace(regex("`([^`]+)`", "g"), "<code class=\"i\">$1</code>").replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "<b>$1</b>")
        @arrow
        def _cbb92p_3(l):
            if regex("^\\s*[-*]\\s+", "").test(l):
                if not list:
                    list = document.createElement("ul")
                    wrap.append(list)
                const li = document.createElement("li")
                li.innerHTML = inline(l.replace(regex("^\\s*[-*]\\s+", ""), ""))
                list.append(li)
            else:
                list = None
                if l.trim():
                    const pp = document.createElement("p")
                    pp.innerHTML = inline(l)
                    wrap.append(pp)
        lines.forEach(_cbb92p_3)
    parts.forEach(_cbb92p_2)
    return wrap
# ---------- chat plumbing ----------
def addMe(t):
    d = document.createElement("div")
    d.className = "msg me"
    d.textContent = t
    log.append(d)
    log.scrollTop = log.scrollHeight
def addBot(r):
    d = document.createElement("div")
    d.className = "msg bot"
    d.append(render(r.md or ""))
    if r.node:
        try:
            d.append(r.node())
        except Exception as e:
            # skip
            pass
    if r.actions and r.actions.length:
        const a = document.createElement("div")
        a.className = "acts"
        @arrow
        def _cbb92p_4(x):
            b = document.createElement("button")
            b.className = "chip"
            b.textContent = x.label
            @arrow
            def _cbb92p_5():
                if x.ask:
                    send(x.ask)
                elif x.fn:
                    x.fn()
            b.addEventListener("click", _cbb92p_5)
            a.append(b)
        r.actions.forEach(_cbb92p_4)
        d.append(a)
    log.append(d)
    log.scrollTop = log.scrollHeight
    return d
# ---------- the editor ----------
@arrow
def _cbb92p_6():
    v = $("#lang").value
    return C.guessLang(code.value) if (v == "auto") else v
curLang = _cbb92p_6
def setCode(src, lang):
    code.value = src
    if (lang == "js") or (lang == "py"):
        $("#lang").value = lang
    else:
        $("#lang").value = "auto"
    gutter()
def gutter(marks):
    n = code.value.split("\n").length
    h = ""
    cfor let i = 1; i <= n; i += 1:
        h += ((("<i" + (((" class=\"" + marks[i]) + "\"") if (marks and marks[i]) else "")) + ">") + i) + "</i>"
    gut.innerHTML = h
    gut.scrollTop = code.scrollTop
code.addEventListener("input", lambda: gutter())
@arrow
def _cbb92p_7():
    gut.scrollTop = code.scrollTop
code.addEventListener("scroll", _cbb92p_7)
@arrow
def _cbb92p_8(e):
    if e.key == "Tab":
        e.preventDefault()
        code.setRangeText("  ", code.selectionStart, code.selectionEnd, "end")
        gutter()
    if (e.metaKey or e.ctrlKey) and (e.key == "Enter"):
        e.preventDefault()
        runCode()
code.addEventListener("keydown", _cbb92p_8)
@arrow
def _cbb92p_9(n):
    ls = code.value.split("\n")
    pos = 0
    cfor let i = 0; i < (n - 1); i += 1:
        pos += ls[i].length + 1
    code.focus()
    code.setSelectionRange(pos, pos + (ls[n - 1] or "").length)
    code.scrollTop = Math.max(0, (n - 4) * 20.8)
goLine = _cbb92p_9
# ---------- the tools (each fills the output panel and tells the chat) ----------
@arrow
def _cbb92p_10(html):
    out.innerHTML = html
    out.scrollTop = 0
setOut = _cbb92p_10
consoleHtml = lambda lines: (("<div class=\"cons\">" + lines.map(lambda l: ((("<div class=\"" + ("e" if (l.k == "err") else ("w" if (l.k == "warn") else ""))) + "\">") + esc(l.t)) + "</div>").join("")) + "</div>") if lines.length else ""
async def runCode():
    src = code.value
    if not src.trim():
        toast("Write or paste some code first")
        return {"ok": False, "empty": True}
    lang = curLang()
    if lang == "py":
        setOut("<h4>Run</h4><div class=\"hint\">I can run JavaScript inside your browser, safely. Python needs a Python on your computer, so for Python I can review, explain, find mistakes and write code, but not run it.</div>")
        return {"ok": False, "py": True}
    if lang == "html":
        setOut("<h4>Preview</h4><iframe class=\"pv\" sandbox=\"allow-scripts\"></iframe>")
        out.querySelector("iframe").srcdoc = ("<!doctype html><meta charset=\"utf-8\"><body style=\"margin:12px;font-family:system-ui\">" + src) + "</body>"
        return {"ok": True}
    setOut("<h4>Run</h4><div class=\"hint\">Running...</div>")
    r = await C.run(src, 3000)
    h = "<h4>Run</h4>" + consoleHtml(r.out or [])
    if r.ok:
        h += ((("<div class=\"cons\"><span class=\"ok\">returned</span> " + esc(r.result)) + "</div>") if (r.result != None) else "") + ("<div class=\"hint\">It ran and finished with nothing to show. Use console.log(...) to print.</div>" if ((not (r.out or []).length) and (r.result == None)) else "")
    else:
        h += ((("<div class=\"cons\"><div class=\"e\">" + esc(r.error)) + "</div>") + ((("<div style=\"opacity:.7\">" + esc(r.stack)) + "</div>") if r.stack else "")) + "</div>"
        const d = C.decodeError(r.error)
        if d:
            h += ((("<div class=\"hint\"><b>" + esc(d.t)) + ".</b> ") + esc(d.why)) + "</div>"
    setOut(h)
    return r
def review():
    src = code.value
    if not src.trim():
        toast("Write or paste some code first")
        return None
    js(r"""const { lang, issues } = C.lint(src, curLang());""")
    declare lang, issues
    marks = {}
    @arrow
    def _cbb92p_11(x):
        m = "err" if (x.sev == "error") else x.sev
        if (not marks[x.line]) or (m == "err"):
            marks[x.line] = m
    issues.forEach(_cbb92p_11)
    gutter(marks)
    cnt = lambda s: issues.filter(lambda x: x.sev == s).length
    h = ("<h4>Review (" + (LANGS[lang] or lang)) + ")</h4>"
    if (lang != "js") and (lang != "py"):
        h += "<div class=\"hint\">I only check JavaScript and Python so far.</div>"
    elif not issues.length:
        h += "<div class=\"ok\">Nothing found! No obvious mistakes, unused names or risky patterns.</div>"
    else:
        h += (((((("<div style=\"margin-bottom:6px\">" + cnt("error")) + " errors, ") + cnt("warn")) + " warnings, ") + cnt("info")) + " hints</div>") + issues.map(lambda x: ((((((((("<div class=\"iss\"><span class=\"sev " + x.sev) + "\">") + x.sev) + "</span><div>") + esc(x.msg)) + " <a data-l=\"") + x.line) + "\">line ") + x.line) + "</a></div></div>").join("")
    setOut(h)
    return {"lang": lang, "issues": issues}
def fix():
    src = code.value
    js(r"""const { issues } = C.lint(src, curLang());""")
    declare issues
    r = C.autofix(src, issues)
    if not r.count:
        setOut("<h4>Fix</h4><div class=\"hint\">There is nothing I can fix automatically. Press Review to see what to look at by hand.</div>")
        return {"n": 0}
    code.value = r.code
    gutter()
    review()
    out.insertAdjacentHTML("afterbegin", ((("<div class=\"ok\" style=\"margin-bottom:8px\">Fixed " + r.count) + " thing") + ("" if (r.count == 1) else "s")) + " in the editor (== to ===, var to let, console.log lines removed, and so on). The rest needs your judgment.</div>")
    return {"n": r.count}
def explainIt():
    src = code.value
    if not src.trim():
        toast("Write or paste some code first")
        return None
    r = C.explain(src, curLang())
    setOut("<h4>Explain, line by line</h4>" + ((("<table class=\"t\">" + r.map(lambda x: ((((((("<tr><td><a data-l=\"" + x.line) + "\" style=\"color:var(--hi);cursor:pointer\">") + x.line) + "</a></td><td>") + esc((x.code.slice(0, 58) + "...") if (x.code.length > 60) else x.code)) + "</td><td style=\"font-family:var(--ui)\">") + esc(x.text)) + "</td></tr>").join("")) + "</table>") if r.length else "<div class=\"hint\">I could not read that code. Is it JavaScript or Python?</div>"))
    return r
def big():
    src = code.value
    if not src.trim():
        toast("Write or paste some code first")
        return None
    if curLang() != "js":
        setOut("<h4>Big-O</h4><div class=\"hint\">I can estimate speed for JavaScript functions so far.</div>")
        return []
    r = C.complexity(src)
    setOut("<h4>How fast does it grow?</h4>" + ((("<table class=\"t\">" + r.map(lambda x: ((((("<tr><td><b>" + esc(x.name)) + "</b></td><td>") + esc(x.big)) + "</td><td style=\"font-family:var(--ui)\">") + esc(x.why)) + "</td></tr>").join("")) + "</table><div class=\"hint\">An estimate from the shape of the code (loops, recursion, sorts). It does not know how big your data is.</div>") if r.length else "<div class=\"hint\">I found no named functions to look at.</div>"))
    return r
async def tests():
    src = code.value
    if not src.trim():
        toast("Write or paste some code first")
        return None
    if curLang() != "js":
        setOut("<h4>Tests</h4><div class=\"hint\">I can write tests by running JavaScript functions. For Python, paste it into a JavaScript-free test file by hand, or ask me for the pattern.</div>")
        return None
    setOut("<h4>Tests</h4><div class=\"hint\">Trying your functions with different inputs...</div>")
    r = await C.makeTests(src)
    if r.none:
        setOut("<h4>Tests</h4><div class=\"hint\">I found no functions to test. Write a function like <code class=\"i\">function add(a, b) { ... }</code> first.</div>")
        return r
    if r.error:
        setOut(("<h4>Tests</h4><div class=\"cons\"><div class=\"e\">" + esc(r.error)) + "</div></div>")
        return r
    h = ("<h4>What your functions really do</h4><table class=\"t\"><tr><th>Call</th><th>Result</th></tr>" + r.rows.map(lambda x: (((((("<tr><td>" + esc(((x.name + "(") + x.args) + ")")) + "</td><td class=\"") + ("bad" if x.err else ("warn" if (x.same == False) else ""))) + "\">") + esc(("throws " + x.err) if x.err else x.res)) + (" (a different answer the second time!)" if ((x.same == False) and (not x.err)) else "")) + "</td></tr>").join("")) + "</table>"
    odd = r.rows.filter(lambda x: ((x.err or (x.res == "undefined")) or (x.res == "null")) or regex("NaN", "").test(x.res or ""))
    if odd.length:
        h += ((("<div style=\"margin-bottom:8px\"><b>Look at these:</b> " + odd.length) + " call") + ("" if (odd.length == 1) else "s")) + " threw an error or gave undefined, null or NaN. Is that what you want for those inputs?</div>"
    if r.asserts.length:
        h += ("<h4>Test code (these pass right now, so they will catch changes)</h4><div class=\"cons\">" + esc("import assert from \"node:assert\";\n" + r.asserts.join("\n"))) + "</div>"
    setOut(h)
    return r
@arrow
def _cbb92p_12(e):
    a = e.target.closest("[data-l]")
    if a:
        goLine(+a.dataset.l)
out.addEventListener("click", _cbb92p_12)
@arrow
def _cbb92p_14(b):
    @arrow
    def _cbb92p_15():
        t = b.dataset.t
        if t == "lm":
            completeLM().catch(lambda e: setOut(("<h4>Language model</h4><div class=\"hint\">" + esc(e.message)) + "</div>"))
            return
        js(r"""({ run: runCode, review, fix, explain: explainIt, tests, big })[t]();""")
    return b.addEventListener("click", _cbb92p_15)
document.querySelectorAll(".bar .b").forEach(_cbb92p_14)
# ---------- the language model (a small byte-level transformer, trained on Colab, running right here) ----------
lmModel = None
lmTried = False
lmBusy = False
async def loadLM():
    if lmModel:
        return lmModel
    if not window.CodaLM:
        raise new Error("lm.js did not load")
    setOut("<h4>Language model</h4><div class=\"hint\">Loading the model...</div>")
    try:
        lmModel = await window.CodaLM.load("/coda/lm/")
    except Exception as e:
        lmTried = True
        raise new Error("The language model is not installed yet. Train it with coda/lm/coda_lm_colab.ipynb on Google Colab, then put coda-lm.json and coda-lm.bin in coda/lm/.")
    if lmModel.selfcheck and (not lmModel.selfcheck.ok):
        const g = lmModel.selfcheck
        lmModel = None
        raise new Error("The model files do not agree with the browser engine (self check failed), so I will not use them.")
    return lmModel
extFor = lambda l: {"js": "js", "py": "py", "html": "html", "css": "css", "sql": "sql", "sh": "sh"}[l] or "js"
async def completeLM(promptText):
    if lmBusy:
        toast("The model is still thinking")
        return None
    lmBusy = True
    try:
        const m = await loadLM()
        const lang = curLang()
        const body = promptText if (promptText != None) else code.value.slice(0, code.selectionStart if ((code.selectionStart != None) and (document.activeElement == code)) else code.value.length)
        const prompt = (("### snippet." + extFor(lang)) + "\n") + body
        const N = 3
        const cands = []
        cfor let i = 0; i < N; i += 1:
            setOut((((("<h4>Language model</h4><div class=\"hint\">Writing option " + (i + 1)) + " of ") + N) + "...</div>") + ((("<div class=\"cons\">" + esc(cands[cands.length - 1].text.slice(0, 200))) + "</div>") if cands.length else ""))
            const text = await window.CodaLM.generate(m, prompt, {"max": 220, "temp": 0.5 if (i == 0) else 0.8, "topK": 40, "topP": 0.95, "stop": ["\n### ", "\n\n\n"]})
            const full = body + text
            let score = 0
            let notes = []
            if lang == "js":
                const r = C.lint(full, "js")
                const e = r.issues.filter(lambda x: x.sev == "error").length
                const w = r.issues.filter(lambda x: (x.sev == "warn") and (x.rule != "unused")).length
                score = (e * 5) + w
                if e:
                    notes.push((e + " error") + ("" if (e == 1) else "s"))
                if w:
                    notes.push((w + " warning") + ("" if (w == 1) else "s"))
            elif lang == "py":
                const r = C.lint(full, "py")
                const e = r.issues.filter(lambda x: x.sev == "error").length
                score = e * 5
                if e:
                    notes.push((e + " problem") + ("" if (e == 1) else "s"))
            if not text.trim():
                score += 50
            cands.push({"text": text, "score": score, "notes": notes})
        cands.sort(lambda a, b: a.score - b.score)
        let h = ("<h4>Language model options (best first)</h4><div class=\"hint\" style=\"margin-bottom:8px\">I wrote " + N) + " versions and ranked them with my own checks. A small model makes mistakes, so read before you keep.</div>"
        h += cands.map(lambda c, i: (((((("<div class=\"code\" style=\"margin-bottom:10px\"><div class=\"ch\"><span>Option " + (i + 1)) + (((" (" + esc(c.notes.join(", "))) + ")") if c.notes.length else (" (my checks found nothing)" if ((lang == "js") or (lang == "py")) else ""))) + "</span><button data-ins=\"") + i) + "\">Insert</button></div><pre>") + hl(c.text, lang)) + "</pre></div>").join("")
        setOut(h)
        @arrow
        def _cbb92p_17(b):
            @arrow
            def _cbb92p_18():
                t = cands[+b.dataset.ins].text
                at = code.selectionStart if (document.activeElement == code) else code.value.length
                code.setRangeText(t, at, at, "end")
                gutter()
                toast("Inserted")
            return b.addEventListener("click", _cbb92p_18)
        out.querySelectorAll("[data-ins]").forEach(_cbb92p_17)
        return cands
    finally:
        lmBusy = False
# ---------- the brain ----------
STOP = new Set("a an the to of in on for and or with how do i can you me my is it that this write make create show give need want please code function using use of from as be what some".split(" "))
stem = lambda w: w.replace(regex("(ing|ed|es|s)$", ""), lambda m, x, off: "" if (off > 3) else m)
words = lambda t: t.toLowerCase().replace(regex("[^a-z0-9+#' ]+", "g"), " ").split(regex("\\s+", "")).filter(Boolean)
def find(text):
    qw = words(text).map(stem)
    qs = new Set(qw)
    content = qw.filter(lambda w: not STOP.has(w))
    has = lambda w: qs.has(w) or qw.some(lambda x: ((x.length > 3) and (w.length > 3)) and (x.startsWith(w) or w.startsWith(x)))
    @arrow
    def _cbb92p_19(p):
        sc = 0
        @arrow
        def _cbb92p_20(k):
            kw = words(k).map(stem)
            real = kw.filter(lambda w: not STOP.has(w))
            if real.length:
                kw = real
            m = kw.filter(has).length
            if m == kw.length:
                sc += 4 * kw.length
                if content[0] and (kw.indexOf(content[0]) >= 0):
                    sc += 1.5
            elif (kw.length > 1) and (m > 0):
                sc += m
        p.kw.forEach(_cbb92p_20)
        @arrow
        def _cbb92p_21(w):
            if ((w.length > 3) and (not STOP.has(w))) and has(w):
                sc += 1
        words(p.title).map(stem).forEach(_cbb92p_21)
        if content.indexOf(stem(p.id)) >= 0:
            sc += 3
        return {"p": p, "sc": sc}
    res = LS.shelf.map(_cbb92p_19).filter(lambda x: x.sc > 0).sort(lambda a, b: b.sc - a.sc)
    return res
@arrow
def _cbb92p_22(t):
    l = t.toLowerCase()
    return "py" if regex("\\b(python|py)\\b", "").test(l) else ("js" if regex("\\b(javascript|js|node)\\b", "").test(l) else ("sql" if regex("\\bsql\\b", "").test(l) else ("sh" if regex("\\b(bash|shell|terminal|command line)\\b", "").test(l) else ("css" if regex("\\bcss\\b", "").test(l) else ("html" if regex("\\bhtml\\b", "").test(l) else None)))))
wantLang = _cbb92p_22
looksLikeCode = lambda t: (regex("```", "").test(t) or ((t.split("\n").length > 2) and regex("[{};=()]|^\\s*(def|class|import|for|if|return)\\b", "m").test(t))) or ((regex("\\b(function|const|let|var|def|class|console\\.log|print\\()\\b", "").test(t) and regex("[(){};=]", "").test(t)) and (t.length > 28))
@arrow
def _cbb92p_23(t):
    f = regex("```[\\w+-]*\\n?([\\s\\S]*?)```", "").exec(t)
    return f[1].replace(regex("\\n$", ""), "") if f else None
extractCode = _cbb92p_23
lastGen = None
def answerGen(text, forceLang):
    found = find(text)
    if (not found.length) or (found[0].sc < 4):
        return None
    top = found[0].p
    lang = forceLang or wantLang(text)
    have = ["js", "py", "html", "css", "sql", "sh"].filter(lambda l: top[l])
    if (not lang) or (not top[lang]):
        lang = "js" if top.js else have[0]
    src = top[lang]
    missing = forceLang if (forceLang and (not top[forceLang])) else (wantLang(text) if (wantLang(text) and (not top[wantLang(text)])) else None)
    nm = regex("\\b(?:called|named|name it)\\s+([a-zA-Z_]\\w*)", "").exec(text)
    fn = regex("(?:function|def)\\s+([A-Za-z_]\\w*)|const\\s+([A-Za-z_]\\w*)\\s*=", "").exec(src)
    if nm and fn:
        const old = fn[1] or fn[2]
        src = src.split(new RegExp(("\\b" + old) + "\\b", "g")).join(nm[1])
    lastGen = {"p": top, "lang": lang}
    others = found.slice(1, 4).filter(lambda x: x.sc >= Math.max(4, found[0].sc * 0.5))
    acts = have.filter(lambda l: l != lang).map(lambda l: {"label": "In " + LANGS[l], "ask": "now in " + {"js": "javascript", "py": "python", "html": "html", "css": "css", "sql": "sql", "sh": "bash"}[l]}).concat(others.map(lambda x: {"label": x.p.title, "ask": "write " + x.p.title.toLowerCase()}))
    return {"md": ((((((((((((((("I do not have a " + LANGS[missing]) + " version of this one yet, so here is the ") + LANGS[lang]) + " one.\n\n") if missing else "") + "**") + top.title) + "** in ") + LANGS[lang]) + ". ") + top.note) + "\n\n```") + lang) + "\n") + src) + "\n```", "actions": acts}
CAPS = {"md": "I am **Coda**, a coding assistant that shows its work. Here is what I do:\n\n- **Write code** from a shelf of about 100 patterns in JavaScript, Python, HTML, CSS, SQL and the shell (ask \"write a debounce function\", \"binary search in python\", \"sql window function\")\n- **Review** code and find real mistakes: undefined names, unused variables, == instead of ===, missing await, endless loops, off-by-one loops, unreachable code (JavaScript and Python)\n- **Fix** the safe ones automatically\n- **Explain** code line by line\n- **Run** JavaScript safely in your browser, with a time limit\n- **Write tests** by actually running your functions with many inputs and checking the answers stay the same\n- **Estimate speed** (Big-O) from the shape of your code\n- **Decode error messages** from JavaScript, Python, SQL and Node: paste the error\n\nI am not a language model. I can only write code that is on my shelf, and I say so when it is not, instead of guessing!", "actions": [{"label": "Write a debounce function", "ask": "Write a debounce function"}, {"label": "Binary search in Python", "ask": "binary search in python"}, {"label": "Explain an error", "ask": "TypeError: Cannot read properties of undefined (reading 'name')"}]}
async def brain(text):
    t = text.trim()
    low = t.toLowerCase()
    # 1. code in the message or in the editor, plus a verb
    pasted = extractCode(t) or (t if looksLikeCode(t) else None)
    verb = "review" if regex("\\b(review|lint|check|bugs?|problems?|issues?|wrong|mistakes?|errors?)\\b", "").test(low) else ("fix" if regex("\\b(fix|repair|clean ?up|autofix|tidy)\\b", "").test(low) else ("explain" if regex("\\b(explain|what does|how does|walk me through|understand|describe)\\b", "").test(low) else ("run" if regex("\\b(run|execute|output|try it|what does it print|what does it return)\\b", "").test(low) else ("tests" if regex("\\b(tests?|unit tests?)\\b", "").test(low) else ("big" if regex("\\b(big ?o|complexity|how fast|performance|speed|slow|optimi[sz]e|efficient)\\b", "").test(low) else None)))))
    refersEditor = regex("\\b(my code|the code|this code|the editor|my function|it)\\b", "").test(low) or regex("^(review|fix|explain|run|test|check)\\b", "").test(low)
    if pasted and (not regex("^(write|make|create|give|show)\\b", "").test(low)):
        const lang = C.guessLang(pasted)
        setCode(pasted, lang)
        const v = verb or (None if decodeLike(t) else "review")
        if v:
            return toolReply(v)
    if ((verb and ((refersEditor or (not find(t).length)) or (find(t)[0].sc < 4))) and code.value.trim()) and (not regex("\\b(write|make|create|give|show)\\b.*\\b(function|code|script)\\b", "").test(low)):
        return toolReply(verb)
    if regex("^\\s*(hi|hello|hey|yo|sup|good (morning|evening|afternoon))\\b", "").test(low):
        return {"md": "Hi! I am Coda. Ask me for code, paste code to review, or paste an error message. Say \"what can you do?\" for the full list!", "actions": [{"label": "What can you do?", "ask": "What can you do?"}]}
    if regex("\\b(what can you do|help|abilities|capabilities|who are you|what are you|are you (an? )?(ai|llm|model|chatgpt)|how do you work)\\b", "").test(low) and (t.length < 70):
        return CAPS
    if regex("\\b(thanks|thank you|thx|cheers)\\b", "").test(low) and (t.length < 40):
        return {"md": "You are welcome! Happy coding!", "actions": []}
    # 2. language switch for the last answer
    sw = regex("^\\s*(?:now |and |also |what about |show it |do it |same |write it |try it )?(?:in |with |using |as )?(python|py|javascript|js|html|css|sql|bash|shell)(?: too| please| instead)?\\s*[?!.]*$", "i").exec(t)
    if sw and lastGen:
        const l = wantLang(sw[1])
        const r = answerGen((lastGen.p.title + " ") + lastGen.p.kw[0], l)
        if r:
            return r
    # 3. an error message
    d = C.decodeError(t)
    if (d and (t.length < 400)) and regex("error|exception|traceback|undefined|not defined|cannot|failed|unexpected|invalid|denied|ENOENT|EADDR|NaN|no such|syntax", "i").test(t):
        return {"md": (((("**" + d.t) + "**\n\n") + d.why) + "\n\n**Try this:**\n") + d.fix.map(lambda x: "- " + x).join("\n"), "actions": [{"label": "Open the editor", "fn": lambda: code.focus()}]}
    # 4. generate
    g = answerGen(t)
    if g:
        return g
    if d:
        return {"md": (((("**" + d.t) + "**\n\n") + d.why) + "\n\n**Try this:**\n") + d.fix.map(lambda x: "- " + x).join("\n"), "actions": []}
    if regex("\\b(continue|complete|finish|autocomplete)\\b.*\\b(code|this|it|function)\\b|^\\/lm\\b|\\b(language model|lm)\\b", "").test(low) and code.value.trim():
        try:
            const c = await completeLM()
            return {"md": "I let the language model continue your code and wrote **3 options**. They are in the panel on the right, ranked by my own checks. Read them before you keep one!", "actions": []}
        except Exception as e:
            return {"md": e.message}
    # 5. honest fallback
    near = find(t).slice(0, 4).map(lambda x: x.p)
    @arrow
    def _cbb92p_24():
        const lang = "py" if (curLang() == "py") else "js"
        cm = "# " if (lang == "py") else "// "
        setCode((cm + t.replace(regex("\\n", "g"), " ")) + "\n", lang)
        code.focus()
        completeLM((cm + t.replace(regex("\\n", "g"), " ")) + "\n").catch(lambda e: setOut(("<h4>Language model</h4><div class=\"hint\">" + esc(e.message)) + "</div>"))
    lmAct = {"label": "Let the language model try", "fn": _cbb92p_24}
    sample = LS.shelf.slice().sort(lambda: Math.random() - 0.5).slice(0, 5)
    return {"md": (("I do not have a pattern for that yet, and I would rather tell you than make something up! I write from a shelf of **" + LS.shelf.length) + " patterns**") + (", and the closest ones I have are:" if near.length else ". A few I know:"), "actions": (near if near.length else sample).map(lambda p: {"label": p.title, "ask": "write " + p.title.toLowerCase()}).concat([lmAct, {"label": "What can you do?", "ask": "What can you do?"}])}
decodeLike = lambda t: ((not (not C.decodeError(t))) and (t.length < 300)) and (not regex("\\n.*\\n", "").test(t))
async def toolReply(v):
    if not code.value.trim():
        return {"md": ("Paste some code into the editor (or into the chat) first, then I can " + v) + " it!", "actions": []}
    lang = curLang()
    if v == "review":
        const r = review()
        if not r:
            return {"md": "Nothing to review yet!"}
        const e = r.issues.filter(lambda x: x.sev == "error").length
        const w = r.issues.filter(lambda x: x.sev == "warn").length
        return {"md": ((((((((((((((("I looked through your " + (LANGS[lang] or lang)) + " code and found **") + e) + " error") + ("" if (e == 1) else "s")) + "**, **") + w) + " warning") + ("" if (w == 1) else "s")) + "** and ") + ((r.issues.length - e) - w)) + " hint") + ("" if (((r.issues.length - e) - w) == 1) else "s")) + ". The list is in the Review panel, and the problem lines are marked in the editor margin!") + ((((("\n\nFirst up, line " + r.issues[0].line) + ": ") + r.issues[0].msg) + ".") if r.issues[0] else "")) if r.issues.length else "I looked through your code and found nothing wrong. It is clean as far as my checks go (they catch common mistakes, not every bug)!", "actions": [{"label": "Fix what you can", "ask": "fix it"}, {"label": "Explain it", "ask": "explain it"}, {"label": "Run it", "ask": "run it"}]}
    if v == "fix":
        const r = fix()
        return {"md": (((("Done! I fixed **" + r.n) + "** thing") + ("" if (r.n == 1) else "s")) + " and put the new code in the editor. What is left needs a human decision, and it is listed in the panel.") if r.n else "There is nothing I can safely fix on my own. The Review panel lists what to look at by hand!", "actions": [{"label": "Run it", "ask": "run it"}]}
    if v == "explain":
        const r = explainIt()
        return {"md": "Here is your code explained line by line, in the panel on the right (click a line number to jump to it)!" if (r and r.length) else "I could not read that as JavaScript or Python.", "actions": [{"label": "Review it", "ask": "review it"}]}
    if v == "run":
        const r = await runCode()
        if r.py:
            return {"md": "I can only run JavaScript and HTML in the browser. For Python I can review it, explain it and find mistakes!", "actions": [{"label": "Review it", "ask": "review it"}]}
        return {"md": "It ran! The output is in the panel on the right." if r.ok else ("The editor is empty." if r.empty else (("It stopped with an error: **" + (r.error or "unknown")) + "**. The panel explains what it means.")), "actions": [{"label": "Review it", "ask": "review it"}, {"label": "Make tests", "ask": "write tests"}]}
    if v == "tests":
        const r = await tests()
        return {"md": "" if (not r) else ("I found no functions to test." if r.none else ((("The code stopped with an error while I tried it: **" + r.error) + "**.") if r.error else (((((("I called your " + r.fns.length) + " function") + ("" if (r.fns.length == 1) else "s")) + " with **") + r.rows.length) + "** different inputs and wrote down what they really do. The panel has the table and a test file you can paste into your project!"))), "actions": [{"label": "Estimate its speed", "ask": "big o"}]}
    if v == "big":
        const r = big()
        return {"md": r.map(lambda x: ((((("**" + x.name) + "**: ") + x.big) + ", ") + x.why) + ".").join("\n\n") if (r and r.length) else "I found no named functions to look at.", "actions": []}
    return None
async def send(text):
    text = String(text or q.value).trim()
    if not text:
        return
    q.value = ""
    q.style.height = ""
    $("#sug").style.display = "none"
    addMe(text)
    wait = document.createElement("div")
    wait.className = "msg bot"
    wait.innerHTML = "<p style=\"opacity:.6\">Thinking...</p>"
    log.append(wait)
    log.scrollTop = log.scrollHeight
    let r
    try:
        r = await brain(text)
    except Exception as e:
        r = {"md": "Something went wrong inside me: " + e.message}
    wait.remove()
    if r and r.md:
        addBot(r)
@arrow
def _cbb92p_25(e):
    e.preventDefault()
    send()
$("#form").addEventListener("submit", _cbb92p_25)
@arrow
def _cbb92p_26(e):
    if (e.key == "Enter") and (not e.shiftKey):
        e.preventDefault()
        send()
q.addEventListener("keydown", _cbb92p_26)
@arrow
def _cbb92p_27():
    q.style.height = "auto"
    q.style.height = Math.min(160, q.scrollHeight) + "px"
q.addEventListener("input", _cbb92p_27)
@arrow
def _cbb92p_28(s):
    b = document.createElement("button")
    b.className = "chip"
    b.textContent = (s.slice(0, 36) + "...") if (s.length > 38) else s
    b.addEventListener("click", lambda: send(s))
    $("#sug").append(b)
["Write a debounce function", "Binary search in Python", "Make a click counter in HTML", "SQL window function", "TypeError: Cannot read properties of undefined (reading 'x')", "What can you do?"].forEach(_cbb92p_28)
@arrow
def _cbb92p_29(e):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = e.currentTarget.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    @arrow
    def _cbb92p_30(x):
        b = document.createElement("button")
        b.textContent = x.n
        @arrow
        def _cbb92p_31():
            window.CodaTheme.set(x.id)
            p.remove()
        b.addEventListener("click", _cbb92p_31)
        p.append(b)
    window.CodaTheme.list.forEach(_cbb92p_30)
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
$("#themebtn").addEventListener("click", _cbb92p_29)
addBot({"md": ("Hi, I am **Coda**! I write code from a shelf of " + LS.shelf.length) + " patterns, and I review, explain, run, test and speed-check code you paste in. I am not a language model: when I do not know something I say so. Try one of the buttons below, or paste some code!", "actions": [{"label": "What can you do?", "ask": "What can you do?"}]})
gutter()
window.CodaApp = {"brain": brain, "find": find, "run": runCode}
