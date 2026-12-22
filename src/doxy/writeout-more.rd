# radix: js wrap
# =====================================================================
# Writeout More! A batch of everyday writing tools:
# Symbols          a picker for arrows, math, Greek, currency, punctuation and shapes (click to insert)
# Quick Parts      save the selected text (with its formatting) and drop it back in with one click
# Lorem Ipsum      filler paragraphs for layouts
# Captions         "Figure 1: ...", "Table 2: ..." under a picture or table, numbered for you
# Table of Figures a clickable list of every caption (and an Update button)
# Sort Lines       A to Z or Z to A for the selected paragraphs or list items
# Superscript and Subscript
# AutoCorrect      -- becomes a dash, (c) becomes a copyright sign, 1/2 becomes a half, and more
# (off until you turn it on in Review, and it never touches code)
# Loaded after writeout-plus.js!
# =====================================================================
use strict
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
OS = window.OfficeShell or None
def toast(m):
    try:
        if OS:
            OS.toast(m)
    except Exception as e:
        pass
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
def rid():
    return Math.random().toString(36).slice(2, 9)
def save():
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
def dialog(title, body, buttons, opts):
    return OS.dialog(title, body, buttons, opts) if OS else Promise.resolve(None)
def fn_k(k, d):
    try:
        const v = localStorage.getItem(k)
        return d if v is null else JSON.parse(v)
    except Exception as e:
        return d
def fn_k_2(k, v):
    try:
        localStorage.setItem(k, JSON.stringify(v))
    except Exception as e:
        pass
store = {"get": fn_k, "set": fn_k_2}
# ---------- the caret, remembered while a dialog has focus ----------
saved = None
def remember():
    s = window.getSelection()
    if s and s.rangeCount and ed.contains(s.getRangeAt(0).commonAncestorContainer):
        saved = s.getRangeAt(0).cloneRange()
    return saved
def restore():
    ed.focus()
    if not saved:
        return False
    s = window.getSelection()
    s.removeAllRanges()
    s.addRange(saved)
    return True
def insertHTML(html):
    restore()
    if not document.queryCommandSupported or not document.execCommand("insertHTML", False, html):
        const s = window.getSelection()
        if s.rangeCount:
            const r = s.getRangeAt(0)
            r.deleteContents()
            const t = document.createElement("template")
            t.innerHTML = html
            r.insertNode(t.content)
    save()
def insertText(text):
    restore()
    if not document.execCommand("insertText", False, text):
        insertHTML(esc(text))
    save()
def blockOf(n):
    x = n.parentNode if n and n.nodeType == 3 else n
    while x and x != ed and not regex(r"^(P|DIV|LI|H[1-6]|BLOCKQUOTE|PRE|TABLE|FIGURE|UL|OL)$", "").test(x.tagName):
        x = x.parentNode
    return x if x and x != ed else None
# ---------- symbols ----------
SYMBOLS = [["Common", "© ® ™ § ¶ † ‡ • · … ‰ ° ′ ″ № ¿ ¡ « » ‹ › “ ” ‘ ’ – — ‐ ‑ ‒ ※ ✓ ✗ ✔ ✘ ★ ☆ ♥ ♦ ♠ ♣ ☀ ☁ ☂ ☎ ✉ ✂ ✎"], ["Arrows", "← → ↑ ↓ ↔ ↕ ↖ ↗ ↘ ↙ ⇐ ⇒ ⇑ ⇓ ⇔ ⇕ ↩ ↪ ↺ ↻ ➔ ➜ ➤ ➥ ⟵ ⟶ ⟷ ↦ ↤ ⤴ ⤵"], ["Math", "± × ÷ ≈ ≠ ≡ ≤ ≥ ≪ ≫ ∞ √ ∛ ∑ ∏ ∫ ∂ ∆ ∇ ∈ ∉ ⊂ ⊃ ∪ ∩ ∧ ∨ ¬ ∀ ∃ ∅ ∝ ∴ ∵ ⊥ ∥ ∠ ½ ⅓ ⅔ ¼ ¾ ⅛ ² ³ ⁿ ₀ ₁ ₂ ₃"], ["Greek", "α β γ δ ε ζ η θ ι κ λ μ ν ξ ο π ρ σ τ υ φ χ ψ ω Α Β Γ Δ Ε Ζ Η Θ Λ Ξ Π Σ Φ Ψ Ω"], ["Currency", "$ ¢ £ ¤ ¥ € ₹ ₽ ₩ ₪ ₫ ₱ ₺ ₿ ฿ ₴ ₦ ₡ ₲ ₵"], ["Letters", "à á â ã ä å æ ç è é ê ë ì í î ï ñ ò ó ô õ ö ø œ ù ú û ü ý ÿ ß À Á Â Ã Ä Å Æ Ç È É Ê Ë Ñ Ö Ø Œ Ü ð þ"], ["Shapes", "■ □ ▪ ▫ ▲ △ ▼ ▽ ◆ ◇ ○ ● ◎ ◐ ◑ ◯ ▶ ◀ ▷ ◁ ❖ ✦ ✧ ✪ ✿ ❀ ❁ ♪ ♫ ♩ ♬ ☮ ☯ ☺ ☹ ⚠ ⚡ ⚑ ⚐"]]
async def symbols():
    remember()
    wrap = document.createElement("div")
    tab = 0
    def draw():
        def map_g(g, i):
            return "<button type=\"button\" class=\"os-dlg-btn" + (" primary" if i == tab else "") + "\" data-t=\"" + i + "\">" + g[0] + "</button>"
        def map_c(c):
            return "<button type=\"button\" data-s=\"" + esc(c) + "\" title=\"Insert " + esc(c) + "\" style=\"font-size:20px;line-height:1;height:38px;border:1px solid rgba(128,128,128,.35);border-radius:8px;background:transparent;color:inherit;cursor:pointer\">" + esc(c) + "</button>"
        wrap.innerHTML = "<div class=\"wo-sym-tabs\" style=\"display:flex;flex-wrap:wrap;gap:6px;margin-bottom:10px\">" + SYMBOLS.map(map_g).join("") + "</div>" + "<div class=\"wo-sym-grid\" style=\"display:grid;grid-template-columns:repeat(auto-fill,minmax(38px,1fr));gap:4px;max-height:300px;overflow:auto\">" + SYMBOLS[tab][1].split(" ").map(map_c).join("") + "</div>" + "<p style=\"margin:10px 0 0;font-size:12px;opacity:.7\">Click a symbol to put it in your text, then keep clicking for more!</p>"
    draw()
    def on_mousedown(e):
        if e.target.closest("[data-s]"):
            e.preventDefault()
    wrap.addEventListener("mousedown", on_mousedown)
    def on_click(e):
        t = e.target.closest("[data-t]")
        if t:
            tab = Number(t.dataset.t)
            draw()
            return
        s = e.target.closest("[data-s]")
        if s:
            insertText(s.dataset.s)
            remember()
    wrap.addEventListener("click", on_click)
    await dialog("Symbols", wrap, [{"label": "Done", "value": True, "primary": True}])
# ---------- Quick Parts ----------
QP_KEY = "writeout_quickparts_v1"
def parts():
    a = store.get(QP_KEY, [])
    return a if Array.isArray(a) else []
def quickPartsMenu():
    remember()
    items = [{"label": "Save selection as a Quick Part...", "icon": "plus", "run": saveQuickPart}]
    def each_p(p):
        def fn():
            insertHTML(p.html)
            toast("Quick Part added!")
        items.push({"label": p.name, "icon": "notes", "run": fn})
    parts().forEach(each_p)
    if parts().length:
        items.push({"label": "Delete a Quick Part...", "icon": "trash", "run": deleteQuickPart})
    else:
        def fn_2():
            pass
        items.push({"label": "Nothing saved yet! Select some text and save it", "icon": "info", "run": fn_2})
    return items
async def saveQuickPart():
    r = remember()
    if not r or r.collapsed:
        toast("Select the text you want to save first!")
        return
    box = document.createElement("div")
    box.appendChild(r.cloneContents())
    html = box.innerHTML
    name = await OS.prompt("Save Quick Part", "Name", (box.textContent or "").trim().slice(0, 30), "Save") if OS else None
    if not name or not name.trim():
        return
    def keep_p(p):
        return p.name != name.trim()
    a = parts().filter(keep_p)
    a.push({"name": name.trim().slice(0, 60), "html": html})
    store.set(QP_KEY, a)
    toast("Saved! Find it under Insert, then Quick Parts!")
async def deleteQuickPart():
    a = parts()
    if not a.length:
        return
    wrap = document.createElement("div")
    def map_p(p, i):
        return "<option value=\"" + i + "\">" + esc(p.name) + "</option>"
    wrap.innerHTML = "<label class=\"os-field\"><span>Quick Part</span><select class=\"os-dlg-input\">" + a.map(map_p).join("") + "</select></label>"
    def fn_b(b):
        return b.querySelector("select").value
    v = await dialog("Delete a Quick Part", wrap, [{"label": "Cancel", "value": None}, {"label": "Delete", "danger": True, "primary": True, "value": fn_b}])
    if v is null:
        return
    a.splice(Number(v), 1)
    store.set(QP_KEY, a)
    toast("Deleted!")
# ---------- Lorem Ipsum ----------
WORDS = "lorem ipsum dolor sit amet consectetur adipiscing elit sed do eiusmod tempor incididunt ut labore et dolore magna aliqua enim ad minim veniam quis nostrud exercitation ullamco laboris nisi aliquip ex ea commodo consequat duis aute irure in reprehenderit voluptate velit esse cillum fugiat nulla pariatur excepteur sint occaecat cupidatat non proident sunt culpa qui officia deserunt mollit anim id est laborum".split(" ")
def lorem(paras):
    i = 0
    out = []
    cfor let p = 0; p < paras; p += 1:
        const sents = []
        cfor let s = 0; s < 4 + p % 3; s += 1:
            const n = 8 + (p * 5 + s * 3) % 9
            const w = []
            cfor let k = 0; k < n; k += 1:
                w.push(WORDS[(i++) % WORDS.length])
            w[0] = w[0].charAt(0).toUpperCase() + w[0].slice(1)
            sents.push(w.join(" ") + ".")
        out.push("<p>" + sents.join(" ") + "</p>")
    return out.join("")
def loremMenu():
    remember()
    def map_n(n):
        def fn_3():
            insertHTML(lorem(n))
        return {"label": n + (" paragraph" if n == 1 else " paragraphs") + " of Lorem Ipsum", "icon": "lines", "run": fn_3}
    return [1, 3, 5].map(map_n)
# ---------- captions and the table of figures ----------
KINDS = ["Figure", "Table", "Equation", "Chart"]
capStyle = "text-align:center;font-style:italic;font-size:.9em;margin:.4em 0 1em"
def renumber():
    count = {}
    def call_fn_p(p):
        k = p.dataset.kind or "Figure"
        count[k] = (count[k] or 0) + 1
        n = p.querySelector(".wo-cap-n")
        if n:
            n.textContent = k + " " + count[k]
    [].forEach.call(ed.querySelectorAll("p.wo-caption"), call_fn_p)
async def caption(kind):
    r = remember()
    target = blockOf(r.startContainer) if r else None
    if r and r.startContainer.nodeType == 1:
        const c = r.startContainer.childNodes[r.startOffset]
        if c and regex(r"^(IMG|TABLE|FIGURE)$", "").test(c.tagName):
            target = c
    wrap = document.createElement("div")
    wrap.innerHTML = "<label class=\"os-field\"><span>" + kind + " caption</span><input class=\"os-dlg-input\" spellcheck=\"false\" placeholder=\"What the " + kind.toLowerCase() + " shows\"></label>"
    def fn_b_2(b):
        return b.querySelector("input").value.trim()
    text = await dialog("Insert Caption", wrap, [{"label": "Cancel", "value": None}, {"label": "Add Caption", "primary": True, "value": fn_b_2}])
    if text is null:
        return
    id = "wo-cap-" + rid()
    html = "<p class=\"wo-caption\" id=\"" + id + "\" data-kind=\"" + kind + "\" style=\"" + capStyle + "\"><b class=\"wo-cap-n\">" + kind + "</b>" + (": <span class=\"wo-cap-t\">" + esc(text) + "</span>" if text else "<span class=\"wo-cap-t\"></span>") + "</p>"
    if target and target != ed:
        const t = document.createElement("template")
        t.innerHTML = html
        const top = target.closest("table, figure") or target
        top.parentNode.insertBefore(t.content, top.nextSibling)
    else:
        insertHTML(html)
    renumber()
    save()
    toast(kind + " caption added!")
def captionMenu():
    remember()
    def map_k(k):
        def fn_4():
            caption(k)
        return {"label": k + " caption...", "icon": "tag", "run": fn_4}
    return KINDS.map(map_k)
def tofHTML(kind):
    def call_fn_p_2(p):
        return (p.dataset.kind or "Figure") == kind
    caps = [].filter.call(ed.querySelectorAll("p.wo-caption"), call_fn_p_2)
    if not caps.length:
        return "<p><i>No " + kind.toLowerCase() + " captions yet!</i></p>"
    def map_p_2(p):
        n = p.querySelector(".wo-cap-n")
        t = p.querySelector(".wo-cap-t")
        return "<p style=\"margin:.2em 0\"><a href=\"#" + p.id + "\">" + esc((n.textContent if n else kind) + (": " + t.textContent if t and t.textContent else "")) + "</a></p>"
    return caps.map(map_p_2).join("")
def tofMenu():
    remember()
    def map_k_2(k):
        def fn_5():
            insertHTML("<div class=\"wo-tof\" data-kind=\"" + k + "\"><p><b>" + k + "s</b></p>" + tofHTML(k) + "</div><p><br></p>")
        return {"label": "Table of " + k + "s", "icon": "lines", "run": fn_5}
    items = ["Figure", "Table"].map(map_k_2)
    def fn_6():
        renumber()
        def call_fn_d(d):
            k = d.dataset.kind or "Figure"
            d.innerHTML = "<p><b>" + k + "s</b></p>" + tofHTML(k)
        [].forEach.call(ed.querySelectorAll(".wo-tof"), call_fn_d)
        save()
        toast("Updated!")
    items.push({"label": "Update Tables of Figures", "icon": "reset", "run": fn_6})
    return items
# ---------- sort lines ----------
def sortLines(desc):
    s = window.getSelection()
    kb = window.KdBlockEditor
    r = kb and kb.virtualRange and kb.virtualRange() or (s.getRangeAt(0) if s.rangeCount else None)
    if not r:
        toast("Select some paragraphs or list items first (Ctrl+A or Shift+arrows)!")
        return
    LINE = "li, p, h1, h2, h3, h4, h5, h6, div"
    def lineOf(n):
        x = n.parentNode if n.nodeType == 3 else n
        l = x.closest and x.closest(LINE)
        return l if l and l != ed and ed.contains(l) else None
    def edge(c, o, end):
        if c.nodeType == 1 and c.childNodes.length:
            const k = c.childNodes[Math.max(0, Math.min(c.childNodes.length - 1, o - 1 if end else o))]
            return k or c
        return c
    a = lineOf(edge(r.startContainer, r.startOffset, False))
    b = lineOf(edge(r.endContainer, r.endOffset, True))
    if not a or not b or a == b or a.parentNode != b.parentNode:
        toast("Select two or more neighbouring lines to sort!")
        return
    kids = [].slice.call(a.parentNode.children)
    i = kids.indexOf(a)
    j = kids.indexOf(b)
    run = kids.slice(Math.min(i, j), Math.max(i, j) + 1)
    def keyOf(el):
        return (el.textContent or "").trim().toLowerCase()
    def compare_x(x, y):
        c = keyOf(x).localeCompare(keyOf(y), undefined, {"numeric": True})
        return -c if desc else c
    sorted = run.slice().sort(compare_x)
    anchor = run[run.length - 1].nextSibling
    parent = a.parentNode
    def each_el(el):
        parent.insertBefore(el, anchor)
    sorted.forEach(each_el)
    save()
    toast(sorted.length + " lines sorted " + ("Z to A" if desc else "A to Z") + "!")
# ---------- AutoCorrect ----------
AC_KEY = "writeout_autocorrect_v1"
acOn = store.get(AC_KEY, False) == True
FIXES = [[regex(r"(^|[^-])--$", ""), "$1—"], [regex(r"\.\.\.$", ""), "…"], [regex(r"\(c\)$", "i"), "©"], [regex(r"\(r\)$", "i"), "®"], [regex(r"\(tm\)$", "i"), "™"], [regex(r"(^|\s)->$", ""), "$1→"], [regex(r"(^|\s)<-$", ""), "$1←"], [regex(r"(^|\s)1\/2$", ""), "$1½"], [regex(r"(^|\s)1\/4$", ""), "$1¼"], [regex(r"(^|\s)3\/4$", ""), "$1¾"], [regex(r"(^|[\s(])i$", ""), "$1I"], [regex(r"(^|[\s(])i'(m|ll|ve|d)$", ""), "$1I'$2"]]
def on_input(e):
    if not acOn or e.inputType != "insertText" or e.data != " ":
        return
    s = window.getSelection()
    if not s.rangeCount or not s.isCollapsed:
        return
    node = s.anchorNode
    off = s.anchorOffset
    if not node or node.nodeType != 3 or off < 2:
        return
    el = node.parentElement
    if not el or el.closest("code, pre, .kd-code, .katex, .wo-docmeta"):
        return
    lock = el.closest("[contenteditable=\"false\"]")
    if lock and lock != ed and ed.contains(lock):
        return
    # (the canvas itself is read-only glue under the Block Editor)
    before = node.data.slice(0, off - 1)
    cfor let i = 0; i < FIXES.length; i += 1:
        const m = FIXES[i][0].exec(before)
        if not m:
            continue
        const fixed = before.replace(FIXES[i][0], FIXES[i][1])
        node.data = fixed + node.data.slice(off - 1)
        const r = document.createRange()
        r.setStart(node, fixed.length + 1)
        r.collapse(True)
        s.removeAllRanges()
        s.addRange(r)
        save()
        break
ed.addEventListener("input", on_input)
def setAutoCorrect(v):
    acOn = not not v
    store.set(AC_KEY, acOn)
    toast("AutoCorrect is on! Try typing -- or (c) and a space!" if acOn else "AutoCorrect is off!")
# ---------- superscript and subscript ----------
def script(kind):
    ed.focus()
    document.execCommand(kind, False, None)
    save()
# ---------- small caps, emphasis dots and dimming (the built-in Keydown tags {sc} {dots} {dim}) ----------
# Inline marks (small caps, dots, dim, code, tooltip underline) work on a selection AND at the caret: with nothing selected, the mark opens
# empty (holding one zero-width character) and the next words you type go inside it; pressing the button again steps out of it
ZW = "​"
ours = new WeakSet()
def inMark(sel, n):
    el = n and (n.parentElement if n.nodeType == 3 else n)
    hit = el.closest(sel) if el and el.closest else None
    return hit if hit and ed.contains(hit) else None
def toggleMark(sel, make):
    KB = window.KdBlockEditor
    if KB and KB.virtualRange and KB.virtualRange():
        toast("Select text inside one line for this!")
        return False
    ed.focus()
    s = window.getSelection()
    if not s.rangeCount or not ed.contains(s.anchorNode):
        toast("Click in the text first!")
        return False
    r = s.getRangeAt(0)
    on = inMark(sel, r.startContainer)
    if on:
        if r.collapsed:
            # step out of it
            const tail = document.createTextNode(ZW)
            ours.add(tail)
            on.parentNode.insertBefore(tail, on.nextSibling)
            const nr = document.createRange()
            nr.setStart(tail, 1)
            nr.collapse(True)
            s.removeAllRanges()
            s.addRange(nr)
        else:
            # take it off
            const frag = document.createDocumentFragment()
            while on.firstChild:
                frag.appendChild(on.firstChild)
            const last = frag.lastChild
            on.replaceWith(frag)
            if last:
                const rr = document.createRange()
                rr.selectNodeContents(last)
                s.removeAllRanges()
                s.addRange(rr)
        save()
        return True
    el = make()
    if r.collapsed:
        const z = document.createTextNode(ZW)
        ours.add(z)
        el.appendChild(z)
        r.insertNode(el)
        const nr = document.createRange()
        nr.setStart(z, 1)
        nr.collapse(True)
        s.removeAllRanges()
        s.addRange(nr)
    else:
        try:
            r.surroundContents(el)
        except Exception as e:
            el.appendChild(r.extractContents())
            r.insertNode(el)
        s.removeAllRanges()
        const rr = document.createRange()
        rr.selectNodeContents(el)
        s.addRange(rr)
    save()
    return True
# the zero-width character only holds the caret open: once there are real letters next to it, drop it (and keep the caret where it was)
def on_input_2():
    s = window.getSelection()
    if not s.rangeCount:
        return
    n = s.anchorNode
    if not n or n.nodeType != 3 or not ours.has(n) or n.data.length < 2 or n.data.indexOf(ZW) < 0:
        return
    off = s.anchorOffset
    idx = n.data.indexOf(ZW)
    n.data = n.data.replace(ZW, "")
    nr = document.createRange()
    nr.setStart(n, Math.max(0, off - (1 if idx < off else 0)))
    nr.collapse(True)
    s.removeAllRanges()
    s.addRange(nr)
ed.addEventListener("input", on_input_2)
def emphasis(kind):
    KN = window.KeydownNext
    def keep_d(d):
        return d.cls == "kdx-t-" + kind
    def_ = KN and KN.builtins and KN.builtins.filter(keep_d)[0]
    if not def_:
        toast("Emphasis needs Keydown Next, and it did not load!")
        return
    KN.useDef(def_)
    def toggle_mark_fn():
        span = document.createElement("span")
        span.className = "kdx-tag " + def_.cls
        span.setAttribute("data-kd-open", def_.open)
        span.setAttribute("data-kd-close", def_.close)
        return span
    toggleMark("." + def_.cls, toggle_mark_fn)
# ---------- underline, wavy underline and strikethrough, each with its own color ([R]__text__  ~_wavy_~  -_strike_-) ----------
def fn_7():
    return document.createElement("u")
def fn_8():
    e = document.createElement("u")
    e.className = "kd-wavy"
    return e
def fn_9():
    return document.createElement("s")
DECO = {"u": {"sel": "u:not(.kd-wavy)", "make": fn_7}, "w": {"sel": "u.kd-wavy", "make": fn_8}, "s": {"sel": "s, strike, del", "make": fn_9}}
# toggle false: color the underline/strike the words are already in (or add one; '' takes the color off). toggle true: switch it on or off. Works at the caret too.
def decorate(kind, color, toggle):
    d = DECO[kind]
    if not d:
        return False
    sel = window.getSelection()
    here = inMark(d.sel, sel.getRangeAt(0).startContainer) if sel.rangeCount and ed.contains(sel.anchorNode) else None
    if here and not toggle and color is not null and color != undefined:
        here.style.textDecorationColor = color
        if not here.getAttribute("style"):
            here.removeAttribute("style")
        save()
        return True
    def toggle_mark_fn_2():
        e = d.make()
        if color:
            e.style.textDecorationColor = color
        return e
    return toggleMark(d.sel, toggle_mark_fn_2)
def decorateColor(kind):
    sel = window.getSelection()
    d = DECO[kind]
    here = inMark(d.sel, sel.getRangeAt(0).startContainer) if d and sel.rangeCount and ed.contains(sel.anchorNode) else None
    return here.style.textDecorationColor or "" if here else None
def decorateActive(kind):
    sel = window.getSelection()
    return not not (sel.rangeCount and ed.contains(sel.anchorNode) and inMark(DECO[kind].sel, sel.anchorNode))
def code():
    def toggle_mark_fn_3():
        return document.createElement("code")
    return toggleMark("code", toggle_mark_fn_3)
def codeActive():
    s = window.getSelection()
    return not not (s.rangeCount and ed.contains(s.anchorNode) and inMark("code", s.anchorNode))
# ---------- Tooltip Underline: {tip red dashed|Tooltip text}words{/tip} ----------
async def tooltipDialog():
    KN = window.KeydownNext
    if not KN or not KN.tipSpan:
        toast("Tooltip Underline needs Keydown Next, and it did not load!")
        return
    remember()
    sel = window.getSelection()
    existing = inMark(".kdx-tipu", sel.getRangeAt(0).startContainer) if sel.rangeCount else None
    cur = {"color": "blue", "style": "straight", "text": ""}
    if existing:
        cur = KN.parseTip((existing.getAttribute("data-kd-open") or "").replace(regex(r"^\{tip|\|.*$", "g"), ""))
        cur.text = existing.getAttribute("data-tip") or ""
    STY = [["straight", "Straight"], ["rounded", "Rounded"], ["dashed", "Dashed"], ["rounddash", "Rounded dash"], ["dotted", "Dotted"]]
    wrap = document.createElement("div")
    def draw():
        def map_n_2(n):
            return "<button type=\"button\" data-c=\"" + n + "\" title=\"" + n + "\" style=\"width:28px;height:28px;border-radius:50%;border:3px solid " + ("currentColor" if cur.color == n else "transparent") + ";background:" + KN.BAR_COLORS[n] + ";cursor:pointer;padding:0\"></button>"
        def map_x(x):
            return "<button type=\"button\" class=\"os-dlg-btn" + (" primary" if cur.style == x[0] else "") + "\" data-s=\"" + x[0] + "\">" + x[1] + "</button>"
        wrap.innerHTML = "<label class=\"os-field\"><span>Tooltip text</span><input class=\"os-dlg-input\" id=\"tip-text\" spellcheck=\"true\" maxlength=\"200\" placeholder=\"What shows when someone points at the words\"></label>" + "<div style=\"font-weight:700;margin:10px 0 6px\">Color</div><div style=\"display:flex;flex-wrap:wrap;gap:6px\">" + Object.keys(KN.BAR_COLORS).map(map_n_2).join("") + "</div>" + "<div style=\"font-weight:700;margin:12px 0 6px\">Underline</div><div style=\"display:flex;flex-wrap:wrap;gap:6px\">" + STY.map(map_x).join("") + "</div>" + "<p style=\"margin:12px 0 0;font-size:12px;opacity:.7\">Keydown: <code>" + esc(KN.tipOpen(cur, cur.text or "tooltip")) + "words{/tip}</code></p>"
        inp = wrap.querySelector("#tip-text")
        inp.value = cur.text
        def on_input_3():
            cur.text = inp.value
        inp.addEventListener("input", on_input_3)
    draw()
    def on_click_2(e):
        c = e.target.closest("[data-c]")
        st = e.target.closest("[data-s]")
        if c:
            cur.color = c.dataset.c
        elif st:
            cur.style = st.dataset.s
        else:
            return
        keep = cur.text
        draw()
        cur.text = keep
        wrap.querySelector("#tip-text").value = keep
    wrap.addEventListener("click", on_click_2)
    def keep_b(b):
        return b.label != "Close"
    v = await dialog("Tooltip Underline", wrap, [{"label": "Cancel", "value": None}, {"label": "Remove" if existing else "Close", "value": "remove"}, {"label": "Update" if existing else "Add", "primary": True, "value": "add"}].filter(keep_b))
    if v is null:
        return
    restore()
    s = window.getSelection()
    if existing and ed.contains(existing):
        if v == "remove":
            const f = document.createDocumentFragment()
            while existing.firstChild:
                f.appendChild(existing.firstChild)
            existing.replaceWith(f)
            save()
            return
        const fresh = KN.tipSpan(cur)
        while existing.firstChild:
            fresh.appendChild(existing.firstChild)
        existing.replaceWith(fresh)
        save()
        return
    if v != "add":
        return
    if not s.rangeCount:
        return
    r = s.getRangeAt(0)
    if r.collapsed:
        # no selection: use the word at the caret
        const n = r.startContainer
        if n.nodeType == 3:
            let a = r.startOffset
            let b = a
            while a > 0 and regex(r"\S", "").test(n.data[a - 1]):
                a -= 1
            while b < n.data.length and regex(r"\S", "").test(n.data[b]):
                b += 1
            if b > a:
                r = document.createRange()
                r.setStart(n, a)
                r.setEnd(n, b)
        if r.collapsed:
            toast("Select the words to underline first!")
            return
    span = KN.tipSpan(cur)
    try:
        r.surroundContents(span)
    except Exception as e:
        span.appendChild(r.extractContents())
        r.insertNode(span)
    save()
    toast("Tooltip underline added!")
# ---------- chips: {chip red tag}words{/chip} (the look and color live in keydown-next.js) ----------
lastChip = {"color": "blue", "look": "pill"}
def chip(opts):
    KN = window.KeydownNext
    if not KN or not KN.chipSpan:
        toast("Chips need Keydown Next, and it did not load!")
        return
    opts = opts or {}
    s = window.getSelection()
    here = inMark(".kdx-chip", s.getRangeAt(0).startContainer) if s.rangeCount and ed.contains(s.anchorNode) else None
    if here and (opts.color or opts.look):
        # change the chip you are in
        lastChip = KN.retagChip(here, opts)
        save()
        return
    if opts.color:
        lastChip.color = opts.color
    if opts.look:
        lastChip.look = opts.look
    def toggle_mark_fn_4():
        return KN.chipSpan(lastChip)
    toggleMark(".kdx-chip", toggle_mark_fn_4)
def chipInfo():
    return lastChip
def chipActive():
    s = window.getSelection()
    return not not (s.rangeCount and ed.contains(s.anchorNode) and inMark(".kdx-chip", s.anchorNode))
def emphasisActive(kind):
    s = window.getSelection()
    if not s.rangeCount or not ed.contains(s.anchorNode):
        return False
    n = s.anchorNode.parentElement if s.anchorNode.nodeType == 3 else s.anchorNode
    return not not (n and n.closest and n.closest(".kdx-t-" + kind))
# ---------- margin change bars: the bar itself lives in keydown-next.js as {bar red dashed left} at the start of a line,
# so it travels through Source, saving and every other Keydown app ----------
def barBoxes():
    kb = window.KdBlockEditor
    out = []
    vr = kb and kb.virtualRange and kb.virtualRange()
    if vr and kb.allBoxes:
        def each_b(b):
            if b.getAttribute and b.getAttribute("contenteditable") == "true" and vr.intersectsNode(b):
                out.push(b)
        kb.allBoxes().forEach(each_b)
        if out.length:
            return out
    r = remember()
    b = blockOf(r.startContainer) if r else None
    box = b.closest("[contenteditable=\"true\"]") or b if b and b.closest else None
    return [box] if box and box != ed else []
def fn_10():
    if document.getElementById("wo-mm-css"):
        return
    st = document.createElement("style")
    st.id = "wo-mm-css"
    st.textContent = ".os-dlg.mm-dlg{width:min(660px,94vw);max-width:none}"
    document.head.appendChild(st)
fn_10()
def applyMarks(bar, mark):
    KN = window.KeydownNext
    if not KN or not KN.setBar:
        toast("Margin marks need Keydown Next, and it did not load!")
        return
    boxes = barBoxes()
    if not boxes.length:
        toast("Click in a paragraph first!")
        return
    def each_b_2(b):
        KN.setBar(b, bar or None)
        KN.setMark(b, mark or None)
    boxes.forEach(each_b_2)
    save()
    toast("Margin marks added!" if bar or mark else "Margin marks removed!")
def setBar(o):
    applyMarks(o or None, None)
# Margin Marks: a bar and/or a badge or label in the page margin, in any color, look and size
async def marksDialog():
    KN = window.KeydownNext
    if not KN or not KN.BAR_COLORS or not KN.setMark:
        toast("Margin marks need Keydown Next, and it did not load!")
        return
    boxes = barBoxes()
    st = {"bar": {"on": True, "color": "red", "style": "solid", "look": "flat", "side": "left", "size": "medium"}, "mark": {"on": False, "kind": "star", "color": "red", "look": "gel", "side": "left", "size": "medium", "pos": "top", "text": ""}}
    first = boxes[0]
    if first:
        const bm = first.querySelector(":scope > .kdx-barmark")
        const mm = first.querySelector(":scope > .kdx-mkmark")
        if bm:
            st.bar = Object.assign({"on": True}, KN.parseBar(String(bm.getAttribute("data-kd-src")).replace(regex(r"^\{bar|\}$", "g"), "")))
        elif mm:
            st.bar.on = False
        if mm:
            const t = regex(r"^\{mark((?:\s+[#\w-]+)*)(?:\|([^{}\n]*))?\}$", "").exec(String(mm.getAttribute("data-kd-src")))
            if t:
                st.mark = Object.assign({"on": True}, KN.parseMark(t[1], t[2]))
    wrap = document.createElement("div")
    def lab(t):
        return "<div style=\"font-weight:700;margin:10px 0 5px\">" + t + "</div>"
    def btns(list, cur, attr, label):
        def map_x_2(x):
            return "<button type=\"button\" class=\"os-dlg-btn" + (" primary" if cur == x else "") + "\" data-" + attr + "=\"" + x + "\" style=\"padding:3px 10px\">" + (label(x) if label else x) + "</button>"
        return "<div style=\"display:flex;flex-wrap:wrap;gap:5px\">" + list.map(map_x_2).join("") + "</div>"
    def swatches(cur, attr):
        def map_n_3(n):
            return "<button type=\"button\" data-" + attr + "=\"" + n + "\" title=\"" + n + "\" style=\"width:24px;height:24px;border-radius:50%;border:3px solid " + ("currentColor" if cur == n else "transparent") + ";background:" + KN.BAR_COLORS[n] + ";cursor:pointer;padding:0\"></button>"
        return "<div style=\"display:flex;flex-wrap:wrap;gap:6px\">" + Object.keys(KN.BAR_COLORS).map(map_n_3).join("") + "</div>"
    def cap(x):
        return x.charAt(0).toUpperCase() + x.slice(1).replace("rounddash", " dash")
    def preview():
        box = wrap.querySelector("#mm-sample")
        if not box:
            return
        KN.setBar(box, st.bar if st.bar.on else None)
        KN.setMark(box, st.mark if st.mark.on else None)
    def draw():
        b = st.bar
        m = st.mark
        def map_k_3(k):
            return "<button type=\"button\" class=\"os-dlg-btn" + (" primary" if m.kind == k else "") + "\" data-mk=\"" + k + "\" title=\"" + k + "\" style=\"min-width:34px;padding:3px 8px\">" + ("Aa" if k == "text" else KN.MARK_KINDS[k]) + "</button>"
        wrap.innerHTML = "<div style=\"position:sticky;top:-2px;z-index:3;padding:12px 100px;background:rgba(150,150,150,.2);-webkit-backdrop-filter:blur(10px);backdrop-filter:blur(10px);border-radius:10px;margin-bottom:6px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,.12)\"><div id=\"mm-sample\" style=\"position:relative;padding:4px 0;min-height:30px\">A paragraph with margin marks beside it, like this one!</div></div>" + "<label style=\"display:flex;align-items:center;gap:8px;font-weight:800;margin-top:8px\"><input type=\"checkbox\" id=\"mm-bar-on\"" + (" checked" if b.on else "") + "> Bar</label>" + (lab("Color") + swatches(b.color, "bc") + lab("Shape") + btns(KN.BAR_STYLES, b.style, "bs", cap) + lab("Look") + btns(KN.BAR_LOOKS, b.look, "bl", cap) + "<div style=\"display:flex;gap:24px;flex-wrap:wrap\"><div>" + lab("Side") + btns(["left", "right"], b.side, "bd", cap) + "</div><div>" + lab("Width") + btns(["thin", "medium", "thick"], b.size, "bz", cap) + "</div></div>" if b.on else "") + "<label style=\"display:flex;align-items:center;gap:8px;font-weight:800;margin-top:14px\"><input type=\"checkbox\" id=\"mm-mk-on\"" + (" checked" if m.on else "") + "> Badge or label</label>" + (lab("Symbol") + "<div style=\"display:flex;flex-wrap:wrap;gap:5px\">" + Object.keys(KN.MARK_KINDS).map(map_k_3).join("") + "</div>" + "<label class=\"os-field\" style=\"margin-top:10px\"><span>" + ("Label" if m.kind == "text" else "Label (optional, shown beside the symbol)") + "</span><input class=\"os-dlg-input\" id=\"mm-text\" maxlength=\"30\" spellcheck=\"true\"></label>" + lab("Color") + swatches(m.color, "mc") + lab("Look") + btns(KN.MARK_LOOKS, m.look, "ml", cap) + "<div style=\"display:flex;gap:24px;flex-wrap:wrap\"><div>" + lab("Side") + btns(["left", "right"], m.side, "md", cap) + "</div><div>" + lab("Size") + btns(KN.MARK_SIZES, m.size, "mz", cap) + "</div><div>" + lab("Position") + btns(KN.MARK_POS, m.pos, "mp", cap) + "</div></div>" if m.on else "") + "<p style=\"margin:14px 0 0;font-size:12px;opacity:.7\">Keydown, at the start of a line: " + ("<code>" + esc(KN.barText(b)) + "</code> " if b.on else "") + ("<code>" + esc(KN.markText(m)) + "</code>" if m.on else "") + "</p>"
        const t = wrap.querySelector("#mm-text")
        if t:
            t.value = m.text
            def on_input_4():
                m.text = t.value
                preview()
            t.addEventListener("input", on_input_4)
        preview()
    draw()
    def on_change(e):
        if e.target.id == "mm-bar-on":
            st.bar.on = e.target.checked
            draw()
        elif e.target.id == "mm-mk-on":
            st.mark.on = e.target.checked
            draw()
    wrap.addEventListener("change", on_change)
    def on_click_3(e):
        x = e.target.closest("button")
        if not x:
            return
        d = x.dataset
        if d.bc:
            st.bar.color = d.bc
        elif d.bs:
            st.bar.style = d.bs
        elif d.bl:
            st.bar.look = d.bl
        elif d.bd:
            st.bar.side = d.bd
        elif d.bz:
            st.bar.size = d.bz
        elif d.mk:
            st.mark.kind = d.mk
            if d.mk == "text" and not st.mark.text:
                st.mark.text = "Note"
        elif d.mc:
            st.mark.color = d.mc
        elif d.ml:
            st.mark.look = d.ml
        elif d.md:
            st.mark.side = d.md
        elif d.mz:
            st.mark.size = d.mz
        elif d.mp:
            st.mark.pos = d.mp
        else:
            return
        draw()
    wrap.addEventListener("click", on_click_3)
    v = await dialog("Margin Marks", wrap, [{"label": "Cancel", "value": None}, {"label": "Remove marks", "value": "remove"}, {"label": "Apply", "primary": True, "value": "add"}], {"cls": "mm-dlg"})
    if v == "add":
        applyMarks(st.bar if st.bar.on else None, st.mark if st.mark.on else None)
    elif v == "remove":
        applyMarks(None, None)
def fn_11():
    return acOn
window.WriteoutMore = {"marksDialog": marksDialog, "applyMarks": applyMarks, "setBar": setBar, "emphasis": emphasis, "emphasisActive": emphasisActive, "chip": chip, "chipInfo": chipInfo, "chipActive": chipActive, "code": code, "codeActive": codeActive, "decorate": decorate, "decorateActive": decorateActive, "tooltipDialog": tooltipDialog, "symbols": symbols, "quickPartsMenu": quickPartsMenu, "saveQuickPart": saveQuickPart, "loremMenu": loremMenu, "lorem": lorem, "captionMenu": captionMenu, "tofMenu": tofMenu, "sortLines": sortLines, "script": script, "autoCorrect": fn_11, "setAutoCorrect": setAutoCorrect, "remember": remember}
