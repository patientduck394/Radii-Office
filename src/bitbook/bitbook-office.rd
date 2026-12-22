# radix: js strict wrap
# =====================================================================
# Bitbook's OneNote layout! A purple ribbon (Home with a Tags gallery,
# Insert, Skills, View), a page list, a OneNote-style page header with
# the note's title and date, page colors and rule lines, on top of
# Bitbook's own editor. Bitbook Classic stays one click away in Settings!
# Loaded after app.js, settings.js and office-shell.js!
# =====================================================================
if not window.OfficeShell or typeof(canvas) == "undefined" or not canvas:
    return
OS = window.OfficeShell
ed = canvas
PREF_KEY = "bitbook_onenote_prefs"
PAGE_KEY = "bitbook_onenote_pages"
def fn():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"nav": True, "pane": False, "zoom": 1, "full": False, "lines": "none", "color": "", "pages": True, "margins": "normal", "numbers": True}, fn())
# the paper pages are on from the start, like Writeout (until someone turns them off on purpose)
if not prefs.pagesChosen:
    prefs.pages = True
prefs.pane = False
# the Format sidebar is gone from this layout (Protect and Note Info still open their own panel)
# Per-note page looks + created dates (layout-only, never inside the note text)!
def fn_2():
    try:
        return JSON.parse(localStorage.getItem(PAGE_KEY) or "{}") or {}
    except Exception as e:
        return {}
pageInfo = fn_2()
def savePrefs():
    try:
        localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
    except Exception as e:
        pass
def savePages():
    try:
        localStorage.setItem(PAGE_KEY, JSON.stringify(pageInfo))
    except Exception as e:
        pass
# --- Keydown: Un-format shows every tag as plain text, so formatting mistakes are easy to spot;
# Re-format formats the whole page again and checks it for tags that could not be formatted! ---
def kdCanvas():
    return document.getElementById("wysiwyg-canvas")
def kdAfterChange():
    try:
        if typeof(kdHydrateInteractions) == "function":
            kdHydrateInteractions()
    except Exception as e:
        pass
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
    try:
        if typeof(kdRenderOutline) == "function":
            kdRenderOutline()
    except Exception as e:
        pass
def unformatDoc():
    if not window.kdDoc or not kdCanvas():
        return
    n = kdDoc.unformat(kdCanvas())
    kdAfterChange()
    OS.toast("Un-formatted " + n + " piece" + ("" if n == 1 else "s") + "! Fix any mistakes, then press Re-format!" if n else "There is no Keydown formatting on this page!")
def reformatDoc():
    if not window.kdDoc or not kdCanvas():
        return
    r = kdDoc.reformat(kdCanvas())
    kdAfterChange()
    if not r.problems.length:
        OS.toast("Formatted the whole page, and every Keydown tag checks out!")
        return
    def map_p(p):
        return "<li><code>" + OS.esc(p.tag) + "</code> in “" + OS.esc(p.line) + "”</li>"
    OS.dialog("Keydown check", "<p class=\"os-dlg-text\">" + r.problems.length + " tag" + (" could" if r.problems.length == 1 else "s could") + " not be formatted! They are underlined in red on the page. A closing tag may be missing or mistyped:</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px\">" + r.problems.slice(0, 50).map(map_p).join("") + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
def office():
    return document.body.classList.contains("os-office")
def save():
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
def tab():
    try:
        return kdActiveTab()
    except Exception as e:
        return None
def info(t):
    t = t or tab()
    if not t:
        return {}
    if not pageInfo[t.id]:
        pageInfo[t.id] = {"created": Date().toISOString()}
        savePages()
    return pageInfo[t.id]
# ---------- Selection helpers ----------
def selNode():
    s = window.getSelection()
    if not s or not s.rangeCount or not ed.contains(s.anchorNode):
        return None
    n = s.anchorNode
    return n.parentElement if n.nodeType == 3 else n
def selComputed():
    return getComputedStyle(selNode() or ed)
def inTag(sel):
    n = selNode()
    return not not (n and n != ed and n.closest and n.closest(sel) and ed.contains(n.closest(sel)))
def topBlock():
    n = selNode()
    if not n or n == ed:
        return None
    while n and n.parentElement != ed:
        n = n.parentElement
    return n
def hasSelection():
    s = window.getSelection()
    return not not (s and s.rangeCount and not s.isCollapsed and ed.contains(s.anchorNode))
def fmt(cmd):
    if typeof(applyTextFormatting) == "function":
        applyTextFormatting(cmd)
# ---------- Text actions (shared with Writeout's Word layout!) ----------
def fn_3():
    sel = document.querySelector("#format-text-controls [data-edit-action=\"fontName\"]")
    def call_fn_o(o):
        return o.value
    const list = [].map.call(sel.options, call_fn_o) if sel else []
    return list if list.length else ["JetBrains Mono", "Roboto", "Space Grotesk", "Comic Neue"]
FONTS = fn_3()
def currentFont():
    fam = selComputed().fontFamily.replace(regex("['\"]+", "g"), "").toLowerCase()
    def find_f(f):
        return fam.indexOf(f.toLowerCase()) == 0
    def find_f_2(f):
        return fam.indexOf(f.toLowerCase()) != -1
    return FONTS.find(find_f) or FONTS.find(find_f_2) or None
def setFont(f):
    try:
        document.execCommand("fontName", False, f)
    except Exception as e:
        pass
    save()
def currentSize():
    return Math.round(parseFloat(selComputed().fontSize))
def setSize(px):
    if typeof(fmtApplySizePx) == "function":
        fmtApplySizePx(px)
    save()
def bumpSize(d):
    steps = [8, 9, 10, 11, 12, 14, 16, 18, 20, 24, 28, 32, 36, 48, 60, 72, 96]
    cur = currentSize() or 16
    def find_s(s):
        return s > cur
    def find_s_2(s):
        return s < cur
    next = steps.find(find_s) if d > 0 else steps.slice().reverse().find(find_s_2)
    if not next:
        next = cur + 8 if d > 0 else Math.max(6, cur - 2)
    setSize(next)
def currentWeight():
    w0 = selComputed().fontWeight
    w = 700 if w0 == "bold" else (400 if w0 == "normal" else parseInt(w0, 10))
    return String(Math.min(900, Math.max(300, Math.round(w / 100) * 100)))
lastColor = "#9333ea"
COLORS = ["#000000", "#334155", "#64748b", "#ffffff", "#dc2626", "#ea580c", "#d97706", "#ca8a04", "#16a34a", "#059669", "#0891b2", "#0284c7", "#2563eb", "#7c3aed", "#9333ea", "#db2777"]
def applyColor(c):
    lastColor = c
    try:
        document.execCommand("foreColor", False, c)
    except Exception as e:
        pass
    save()
def moreColors():
    inp = document.createElement("input")
    inp.type = "color"
    inp.value = lastColor
    inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
    document.body.appendChild(inp)
    def on_change():
        OS.restoreSelection()
        applyColor(inp.value)
        inp.remove()
    inp.addEventListener("change", on_change)
    def on_blur():
        def later_2():
            inp.remove()
        setTimeout(later_2, 400)
    inp.addEventListener("blur", on_blur)
    inp.click()
def colorMenu():
    def map_c(c):
        def run_2():
            applyColor(c)
        return {"color": c, "title": c, "run": run_2}
    def run_3():
        if typeof(fmtResetColor) == "function":
            fmtResetColor("foreColor")
        save()
    return [{"header": "Font Color"}, {"swatches": COLORS.map(map_c)}, {"sep": True}, {"label": "Automatic (inherit)", "icon": "reset", "run": run_3}, {"label": "More Colors…", "icon": "palette", "run": moreColors}]
def swatchMenu(title, list, applyFn, swCls):
    def map_s(s):
        def run_4():
            applyFn(s.cls)
            save()
        return {"cls": swCls + " " + s.cls, "html": "Aa", "title": s.label, "run": run_4}
    return [{"header": title}, {"cols": 5, "cls": "bb-sw-grid", "swatches": list.map(map_s)}]
# ---------- Gel Chips: the Bubble Chip's cousins. An icon grid of the styles; pick one to see its color variants
# (live previews), pick a color to apply it just like Gel Orbs and Gel Bubbles do! ----------
def CHIP_SVG(inner):
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" width=\"26\" height=\"26\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + inner + "</svg>"
CHIP_FAMILIES = [{"id": "pill", "name": "Gloss Pill", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7.5\" width=\"19\" height=\"9\" rx=\"4.5\"/><path d=\"M7 10.8h6\" stroke-width=\"2\"/>")}, {"id": "flag", "name": "Gel Flag", "icon": CHIP_SVG("<path d=\"M3 6.5h18l-3.2 5.5 3.2 5.5H3z\"/><path d=\"M6.5 10h6\" stroke-width=\"2\"/>")}, {"id": "tab", "name": "Gel Tab", "icon": CHIP_SVG("<path d=\"M3 18.5v-9a3.5 3.5 0 0 1 3.5-3.5h11A3.5 3.5 0 0 1 21 9.5v9z\"/><path d=\"M7 10h6\" stroke-width=\"2\"/>")}, {"id": "drop", "name": "Gel Drop", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"5\"/><ellipse cx=\"16.8\" cy=\"14.6\" rx=\"2\" ry=\"1\" stroke-width=\"1.5\"/>")}, {"id": "split", "name": "Gel Split", "icon": CHIP_SVG("<rect x=\"3\" y=\"4.5\" width=\"15\" height=\"11\" rx=\"3\"/><path d=\"M6.5 19.5H21V9\"/>")}, {"id": "lens", "name": "Gel Lens", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"6\"/><path d=\"M10 8L7.5 16M14.5 8L12 16\" stroke-width=\"1.5\"/>")}, {"id": "speech", "name": "Speech Bubble", "icon": CHIP_SVG("<path d=\"M5.5 4.5h13a2.5 2.5 0 0 1 2.5 2.5v6.5a2.5 2.5 0 0 1-2.5 2.5H11l-4.5 4v-4h-1A2.5 2.5 0 0 1 3 13.5V7a2.5 2.5 0 0 1 2.5-2.5z\"/>")}, {"id": "logo", "name": "Logo Chip", "icon": CHIP_SVG("<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"5\"/><path d=\"M8.2 9.5A4.2 4.2 0 0 1 12 7.4\" stroke-width=\"2\"/>")}, {"id": "aero", "name": "Aero Chip", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><path d=\"M5.5 10.5h13\" stroke-width=\"1.4\" opacity=\".7\"/>")}, {"id": "pop", "name": "Gel Pop", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><circle cx=\"7\" cy=\"10.5\" r=\"1.3\"/><circle cx=\"16.5\" cy=\"14\" r=\"1\"/>")}, {"id": "keyline", "name": "Gel Keyline", "icon": CHIP_SVG("<rect x=\"3\" y=\"6.5\" width=\"18\" height=\"11\" rx=\"2.5\"/><rect x=\"5.2\" y=\"8.7\" width=\"13.6\" height=\"6.6\" rx=\"1.2\" stroke-width=\"1.2\"/>")}, {"id": "leaf", "name": "Gel Leaf", "icon": CHIP_SVG("<path d=\"M3 17.5V10a4 4 0 0 1 4-4h12.5v8a4 4 0 0 1-4 4z\"/><path d=\"M6.5 14.5l5-4\" stroke-width=\"1.4\"/>")}, {"id": "sachet", "name": "Gel Sachet", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"6.5\" width=\"19\" height=\"11\" rx=\"3.5\"/><path d=\"M6 10.5h12\" stroke-width=\"1.4\" opacity=\".7\"/>")}, {"id": "marble", "name": "Gel Marble", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><ellipse cx=\"12\" cy=\"12\" rx=\"5.5\" ry=\"2\" stroke-width=\"1.3\"/>")}, {"id": "sorbet", "name": "Gel Sorbet", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M5 15.5h14\" stroke-width=\"1.3\" opacity=\".6\"/>")}, {"id": "aurora", "name": "Gel Aurora", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M5 16l5-6 4 3 5-5\" stroke-width=\"1.4\"/>")}, {"id": "sweep", "name": "Gel Sweep", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M3 9v6\" stroke-width=\"3.2\"/>")}, {"id": "stripey", "name": "Gel Stripey", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M8 18l5-12M13 18l5-12\" stroke-width=\"1.3\"/>")}, {"id": "dotty", "name": "Gel Dotty", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><circle cx=\"8\" cy=\"10\" r=\".9\"/><circle cx=\"12\" cy=\"14\" r=\".9\"/><circle cx=\"16\" cy=\"10\" r=\".9\"/>")}, {"id": "cushion", "name": "Gel Cushion", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"5.5\" width=\"19\" height=\"13\" rx=\"4.5\"/><rect x=\"5\" y=\"8\" width=\"14\" height=\"8\" rx=\"2.5\" stroke-width=\"1.2\"/>")}]
CHIP_COLORS = [["red", "Red"], ["orange", "Orange"], ["gold", "Gold"], ["yellow", "Yellow"], ["lime", "Lime"], ["green", "Green"], ["turquoise", "Turquoise"], ["teal", "Teal"], ["cyan", "Cyan"], ["blue", "Blue"], ["purple", "Purple"], ["pink", "Pink"], ["white", "White"], ["fog", "Fog"], ["slate", "Slate"], ["black", "Black"]]
OS.icons.chips = "<rect x=\"2\" y=\"3\" width=\"13\" height=\"8\" rx=\"4\"/><path d=\"M6 11v3.2l3.2-3.2\"/><rect x=\"9\" y=\"13.5\" width=\"13\" height=\"7\" rx=\"3.5\"/>"
def chipsMenu():
    wrap = document.createElement("div")
    wrap.className = "bb-chipmenu"
    # (keeps the text selection in the note while you click around in the menu)
    def on_mousedown(e):
        e.preventDefault()
    wrap.addEventListener("mousedown", on_mousedown)
    def head(text, back):
        const h = document.createElement("div")
        h.className = "bb-chipmenu-head"
        if back:
            b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chipmenu-back"
            b.textContent = "‹ Styles"
            def on_click(e):
                e.stopPropagation()
                showFamilies()
            b.addEventListener("click", on_click)
            h.appendChild(b)
        t = document.createElement("span")
        t.textContent = text
        h.appendChild(t)
        wrap.appendChild(h)
    def showFamilies():
        wrap.innerHTML = ""
        head("Gel Chips")
        grid = document.createElement("div")
        grid.className = "bb-chip-fams"
        def each_f(f):
            b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chip-fam"
            b.title = f.name
            b.innerHTML = f.icon + "<span>" + f.name + "</span>"
            def on_click_2(e):
                e.stopPropagation()
                showColors(f)
            b.addEventListener("click", on_click_2)
            # (the button is replaced during the click, so the shell must not see it as a click outside the menu)
            grid.appendChild(b)
        CHIP_FAMILIES.forEach(each_f)
        wrap.appendChild(grid)
    def showColors(f):
        wrap.innerHTML = ""
        head(f.name, True)
        grid = document.createElement("div")
        grid.className = "bb-chip-cols"
        def each_c(c):
            cls = "gel-" + f.id + "-chip gel-" + f.id + "-" + c[0]
            b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chip-col"
            b.title = f.name + " " + c[1]
            # the real chip, so you see exactly what you get
            chip = document.createElement("span")
            chip.className = cls
            chip.textContent = "Aa"
            chip.style.margin = "0"
            b.appendChild(chip)
            nm = document.createElement("small")
            nm.textContent = c[1]
            b.appendChild(nm)
            def on_click_3():
                OS.closeMenu()
                if typeof(fmtApplyAqua) == "function":
                    fmtApplyAqua(cls)
                save()
            b.addEventListener("click", on_click_3)
            grid.appendChild(b)
        CHIP_COLORS.forEach(each_c)
        wrap.appendChild(grid)
    showFamilies()
    return [{"node": wrap}]
def setBlock(kind):
    map = {"p": "div", "h1": "h1", "h2": "h2", "h3": "h3", "quote": "blockquote", "code": "pre"}
    blk = topBlock()
    if blk and kind != "p" and blk.tagName == map[kind].toUpperCase():
        kind = "p"
    # Every line is its own box now, so the box itself changes tag (not a nested element)!
    if window.KdBlockEditor and window.KdBlockEditor.setBlock(map[kind], {"h1": "header-1", "h2": "header-2", "h3": "header-3", "quote": "blockquote-list"}[kind]):
        save()
        try:
            if typeof(kdRenderOutline) == "function":
                kdRenderOutline()
        except Exception as e:
            pass
        return
    try:
        document.execCommand("formatBlock", False, "<" + map[kind] + ">")
    except Exception as e:
        pass
    blk = topBlock()
    if blk:
        cls = {"h1": "header-1", "h2": "header-2", "h3": "header-3", "quote": "blockquote-list"}[kind]
        blk.removeAttribute("class")
        if cls:
            blk.className = cls
    save()
    try:
        kdRenderOutline()
    except Exception as e:
        pass
def blockKind():
    b = topBlock()
    if not b:
        return "p"
    return {"H1": "h1", "H2": "h2", "H3": "h3", "BLOCKQUOTE": "quote", "PRE": "code"}[b.tagName] or "p"
def list(ordered):
    if window.KdBlockEditor and window.KdBlockEditor.toggleList(ordered):
        save()
        return
    try:
        document.execCommand("insertOrderedList" if ordered else "insertUnorderedList")
    except Exception as e:
        pass
    n = selNode()
    l = n and n.closest and n.closest("ul, ol")
    if l and ed.contains(l) and l.tagName == "UL":
        l.classList.add("bulleted-list")
    save()
def align(a):
    if typeof(fmtAlignBlocks) == "function":
        fmtAlignBlocks(a)
def currentAlign():
    t = selComputed().textAlign
    return "left" if t == "start" else ("right" if t == "end" else t)
def inlineCode():
    if not hasSelection():
        OS.toast("Select some text to turn into code!")
        return
    s = window.getSelection()
    r = s.getRangeAt(0)
    code = document.createElement("code")
    code.appendChild(r.extractContents())
    r.insertNode(code)
    nr = document.createRange()
    nr.selectNodeContents(code)
    s.removeAllRanges()
    s.addRange(nr)
    save()
async def paste():
    try:
        t = await navigator.clipboard.readText()
        OS.restoreSelection()
        document.execCommand("insertText", False, t)
        save()
    except Exception as e:
        OS.toast("Press ⌘V (Ctrl+V) to paste: the browser blocks the Paste button here!")
async def insertLink():
    s = window.getSelection()
    text = s.toString() if hasSelection() else ""
    range = s.getRangeAt(0).cloneRange() if s and s.rangeCount and ed.contains(s.anchorNode) else None
    url = await OS.prompt("Insert Link", "Address (URL)", "https://", "Insert")
    if not url or url == "https://":
        return
    if not regex(r"^(https?:|mailto:)", "i").test(url):
        url = "https://" + url
    ed.focus()
    if range:
        s.removeAllRanges()
        s.addRange(range)
    a = document.createElement("a")
    a.href = url
    a.target = "_blank"
    a.textContent = text or url
    if text and range:
        range.deleteContents()
        range.insertNode(a)
        save()
    elif typeof(fmtInsertNodeAtCaret) == "function":
        fmtInsertNodeAtCaret(a)
def insertKind(k):
    if typeof(runInsertKind) == "function":
        runInsertKind(k)
def tagKind(k):
    it = document.querySelector("#tags-menu-popup [data-tag=\"" + k + "\"]")
    if it:
        it.click()
def skill(k):
    it = document.querySelector("#skills-menu-popup [data-skill=\"" + k + "\"]")
    if it:
        it.click()
    else:
        OS.toast("That skill is not available here!")
def newNote():
    b = document.getElementById("tabs-add-btn")
    if b:
        b.click()
    def later_3():
        info()
        renderHead()
        focusTitle()
    setTimeout(later_3, 30)
def focusTitle():
    if office():
        ed.focus()
# ---------- Find ----------
def textNodes():
    out = []
    w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT)
    let n
    while (n := w.nextNode()):
        out.push(n)
    return out
def findDialog(withReplace):
    box = document.createElement("div")
    box.innerHTML = "<label class=\"os-field\"><span>Find what</span><input class=\"os-dlg-input\" id=\"bb-find-q\" spellcheck=\"false\"></label>" + "<label class=\"os-field\"" + ("" if withReplace else " style=\"display:none\"") + "><span>Replace with</span><input class=\"os-dlg-input\" id=\"bb-find-r\" spellcheck=\"false\"></label>" + "<p class=\"os-dlg-text\" id=\"bb-find-msg\" style=\"color:var(--os-dim);font-size:12px\">Type a word, then Find Next!</p>"
    lastNode = None
    lastEnd = 0
    def msg(t):
        box.querySelector("#bb-find-msg").textContent = t
    def findNext():
        q = box.querySelector("#bb-find-q").value.toLowerCase()
        if not q:
            msg("Type something to find first!")
            return
        nodes = textNodes()
        start = Math.max(0, nodes.indexOf(lastNode)) if lastNode else 0
        cfor let pass_ = 0; pass_ < 2; pass_ += 1:
            cfor let i = start if pass_ == 0 else 0; i < nodes.length; i += 1:
                from_ = lastEnd if pass_ == 0 and nodes[i] == lastNode else 0
                at = nodes[i].nodeValue.toLowerCase().indexOf(q, from_)
                if at != -1:
                    lastNode = nodes[i]
                    lastEnd = at + q.length
                    r = document.createRange()
                    r.setStart(nodes[i], at)
                    r.setEnd(nodes[i], at + q.length)
                    s = window.getSelection()
                    s.removeAllRanges()
                    s.addRange(r)
                    if nodes[i].parentElement:
                        nodes[i].parentElement.scrollIntoView({"block": "center", "behavior": "smooth"})
                    msg("Found it! Press Find Next for the next one!")
                    return
            lastNode = None
            lastEnd = 0
        msg("No matches!")
    def replaceAll():
        q = box.querySelector("#bb-find-q").value
        rep = box.querySelector("#bb-find-r").value
        if not q:
            msg("Type something to find first!")
            return
        re = RegExp(q.replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&"), "gi")
        count = 0
        def each_n(n):
            def replace_2():
                count += 1
                return rep
            nv = n.nodeValue.replace(re, replace_2)
            if nv != n.nodeValue:
                n.nodeValue = nv
        textNodes().forEach(each_n)
        save()
        msg("Replaced " + count + "!" if count else "No matches!")
    btns = [{"label": "Close", "value": None}]
    if withReplace:
        btns.push({"label": "Replace All", "keep": True, "value": replaceAll})
    btns.push({"label": "Find Next", "primary": True, "keep": True, "value": findNext})
    OS.dialog("Find and Replace" if withReplace else "Find", box, btns)
# ---------- Page look: colors + rule lines, per note! ----------
PAGE_COLORS = [["", "No Color", "#ffffff"], ["#fff9db", "Yellow", "#fff9db"], ["#e8f8e8", "Green", "#e8f8e8"], ["#e3f2fd", "Blue", "#e3f2fd"], ["#f3e8ff", "Purple", "#f3e8ff"], ["#fde8f1", "Pink", "#fde8f1"], ["#fff1e6", "Peach", "#fff1e6"], ["#eef1f4", "Gray", "#eef1f4"]]
LINES = [["none", "None"], ["rule", "Rule Lines"], ["wide", "Wide Rule Lines"], ["small", "Small Grid"], ["large", "Large Grid"]]
def pageLook():
    i = info()
    return {"color": i.color if i.color != None else prefs.color, "lines": i.lines or prefs.lines}
def setPageLook(key, val):
    i = info()
    i[key] = val
    savePages()
    applyPage()
def applyPage():
    look = pageLook()
    scb = document.querySelector(".canvas-scrollbox")
    lh = parseFloat(getComputedStyle(ed).lineHeight) or 27
    st = document.body.style
    st.setProperty("--on-page", look.color or "#ffffff")
    st.setProperty("--on-lh", lh + "px")
    line = "rgba(120, 140, 200, 0.35)"
    L = {"none": "none", "rule": "repeating-linear-gradient(to bottom, transparent 0, transparent " + (lh - 1) + "px, " + line + " " + (lh - 1) + "px, " + line + " " + lh + "px)", "wide": "repeating-linear-gradient(to bottom, transparent 0, transparent " + (lh * 2 - 1) + "px, " + line + " " + (lh * 2 - 1) + "px, " + line + " " + lh * 2 + "px)", "small": "linear-gradient(" + line + " 1px, transparent 1px), linear-gradient(90deg, " + line + " 1px, transparent 1px)", "large": "linear-gradient(" + line + " 1px, transparent 1px), linear-gradient(90deg, " + line + " 1px, transparent 1px)"}[look.lines] or "none"
    st.setProperty("--on-lines", L)
    st.setProperty("--on-lines-size", "20px 20px" if look.lines == "small" else ("44px 44px" if look.lines == "large" else "auto"))
    document.body.classList.toggle("on-has-lines", look.lines != "none")
    if scb:
        scb.classList.toggle("on-colored", not not look.color)
    OS.sync()
def pageColorMenu():
    cur = pageLook().color
    def map_c_2(c):
        def run_5():
            setPageLook("color", c[0])
        return {"label": c[1], "dot": c[2], "checked": cur == c[0], "run": run_5}
    return [{"header": "Page Color"}].concat(PAGE_COLORS.map(map_c_2))
def linesMenu():
    cur = pageLook().lines
    def map_l(l):
        def run_6():
            setPageLook("lines", l[0])
        return {"label": l[1], "icon": "x" if l[0] == "none" else ("grid" if l[0].indexOf("grid") != -1 or l[0] == "small" or l[0] == "large" else "lines"), "checked": cur == l[0], "run": run_6}
    def run_7():
        lk = pageLook()
        prefs.color = lk.color
        prefs.lines = lk.lines
        savePrefs()
        OS.toast("New pages get this look!")
    return [{"header": "Rule Lines"}].concat(LINES.map(map_l)).concat([{"sep": True}, {"label": "Use this look for new pages", "icon": "check", "run": run_7}])
# ---------- The OneNote page header: title + date! ----------
head = None
def buildHead():
    head = document.createElement("div")
    head.id = "on-page-head"
    head.innerHTML = "<input id=\"on-title\" spellcheck=\"true\" placeholder=\"Untitled page\" aria-label=\"Page title\"><div id=\"on-date\"></div>"
    scb = ed.parentElement
    scb.insertBefore(head, ed)
    t = head.querySelector("#on-title")
    def on_input():
        tb = tab()
        if not tb:
            return
        tb.name = t.value.substring(0, 60) or "Untitled page"
        kdSaveTabs()
        clearTimeout(t._r)
        def later_4():
            kdRenderTabs()
            OS.sync()
        t._r = setTimeout(later_4, 150)
    t.addEventListener("input", on_input)
    def on_keydown(e):
        if e.key == "Enter" or e.key == "ArrowDown":
            e.preventDefault()
            ed.focus()
            try:
                r = document.createRange()
                r.selectNodeContents(ed)
                r.collapse(True)
                s = getSelection()
                s.removeAllRanges()
                s.addRange(r)
            except Exception as err:
                pass
    t.addEventListener("keydown", on_keydown)
def renderHead():
    if not head:
        return
    tb = tab()
    t = head.querySelector("#on-title")
    if tb and document.activeElement != t:
        t.value = tb.name or ""
    d = Date(info().created or Date.now())
    head.querySelector("#on-date").textContent = d.toLocaleDateString(undefined, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}) + "     " + d.toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"})
    if head._tabId != (tb and tb.id):
        head._tabId = tb and tb.id
        head.classList.remove("on-head-in")
        void head.offsetWidth
        head.classList.add("on-head-in")
        applyPage()
# ---------- View ----------
def setZoom(z):
    prefs.zoom = Math.max(0.5, Math.min(2, Math.round(z * 100) / 100))
    savePrefs()
    applyView()
def setFull(on):
    prefs.full = not not on
    savePrefs()
    applyView()
    if on:
        OS.toast("Full Page View! Press Esc to bring everything back!")
def togglePane(group):
    # the formatting part of the sidebar is gone; only Protect ('doc') and Note Info ('main') still open the panel
    if group == "doc" or group == "main":
        prefs.pane = not (prefs.pane and prefs.paneGroup == group)
        prefs.paneGroup = group
        try:
            fmtSetGroup(group)
        except Exception as e:
            pass
    else:
        prefs.pane = False
    savePrefs()
    applyView()
def applyView():
    on = office()
    document.body.classList.toggle("bb-nav-off", not prefs.nav)
    document.body.classList.toggle("bb-pane-on", not not prefs.pane)
    document.body.classList.toggle("bb-full", on and not not prefs.full)
    scb = document.querySelector(".canvas-scrollbox")
    if scb:
        scb.style.zoom = String(prefs.zoom) if on and prefs.zoom != 1 and not printLayout() else ""
    document.body.classList.toggle("bb-preview", previewing)
    renderHead()
    applyPage()
    applyPagesView()
    OS.sync()
# ---------- Pages (the same real pages and Print Layout as Writeout!) ----------
# A page is a page break (::pagebreak, Ctrl/Cmd+Enter); View > Pages shows the note as separate sheets, like Word's Print Layout.
MARGINS = {"normal": {"label": "Normal", "hint": "1\" all around", "t": 96, "b": 96, "s": 96}, "narrow": {"label": "Narrow", "hint": "0.5\" all around", "t": 48, "b": 48, "s": 48}, "moderate": {"label": "Moderate", "hint": "1\" top/bottom, 0.75\" sides", "t": 96, "b": 96, "s": 72}, "wide": {"label": "Wide", "hint": "1\" top/bottom, 2\" sides", "t": 96, "b": 96, "s": 192}, "bitbook": {"label": "Bitbook", "hint": "The snug OneNote padding", "t": 30, "b": 30, "s": 48}}
GAP = 28
printing = False
previewing = False
# printing and Print Preview lay the pages edge to edge, at their real size
def printLayout():
    return printing or previewing
zoomer = None
pagebox = None
sheets = None
ruleStyle = None
pageCount = 1
sheetBg = "#ffffff"
def pageDims():
    w = typeof(kdPageWidth) == "function" and kdPageWidth() or 0
    let h = typeof(kdPageHeight) == "function" and kdPageHeight() or 1056
    if not w:
        land = typeof(kdPageOrient) != "undefined" and kdPageOrient == "landscape"
        w = 1056 if land else 816
        h = 816 if land else 1056
    return {"w": w, "h": h}
def pagesOn():
    return office() and (prefs.pages or printLayout()) and not prefs.full
def ensureWrap():
    if zoomer:
        return
    scb = ed.parentElement
    zoomer = document.createElement("div")
    zoomer.id = "bb-zoomer"
    pagebox = document.createElement("div")
    pagebox.id = "bb-pagebox"
    sheets = document.createElement("div")
    sheets.id = "bb-sheets"
    sheets.setAttribute("aria-hidden", "true")
    scb.insertBefore(zoomer, head or ed)
    if head:
        zoomer.appendChild(head)
    zoomer.appendChild(pagebox)
    pagebox.appendChild(sheets)
    pagebox.appendChild(ed)
    ruleStyle = document.createElement("style")
    ruleStyle.id = "bb-page-rules"
    document.head.appendChild(ruleStyle)
# the sheets take the page color of the note 
def captureSheetBg():
    had = document.body.classList.contains("bb-pages")
    if had:
        document.body.classList.remove("bb-pages")
    cs = getComputedStyle(ed)
    sheetBg = cs.backgroundImage + ", " + cs.backgroundColor if cs.backgroundImage and cs.backgroundImage != "none" else cs.backgroundColor
    # (a page with no color of its own is white paper; the grey around the pages is the desk, never the paper)
    if not sheetBg or sheetBg == "rgba(0, 0, 0, 0)":
        sheetBg = "#ffffff"
    if had:
        document.body.classList.add("bb-pages")
    if zoomer:
        zoomer.style.setProperty("--bb-sheet-bg", sheetBg)
def applyPagesView():
    ensureWrap()
    document.body.classList.toggle("bb-pages", pagesOn())
    document.body.classList.toggle("bb-numbers", not not prefs.numbers)
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    st = zoomer.style
    st.setProperty("--bb-pw", d.w + "px")
    st.setProperty("--bb-ph", d.h + "px")
    st.setProperty("--bb-gap", GAP + "px")
    st.setProperty("--bb-mt", m.t + "px")
    st.setProperty("--bb-mb", m.b + "px")
    st.setProperty("--bb-ms", m.s + "px")
    st.setProperty("--bb-print-fs", getComputedStyle(ed).fontSize)
    captureSheetBg()
    paginate()
def paginate():
    if not ruleStyle:
        return
    sheet = ruleStyle.sheet
    while sheet.cssRules.length:
        sheet.deleteRule(0)
    if not pagesOn():
        sheets.innerHTML = ""
        sheets._count = 0
        zoomer.style.removeProperty("--bb-total-h")
        pageCount = Math.max(1, ed.querySelectorAll(".kd-pagebreak").length + 1)
        pageList()
        return
    # measure the text on its own: the last page count's height must not hold the note open (or pages could never go away)
    zoomer.style.removeProperty("--bb-total-h")
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    H = d.h
    P = d.h + GAP
    box = ed.getBoundingClientRect()
    ratio = box.height / (ed.offsetHeight or 1) or 1
    top0 = box.top
    idx = 0
    lastBottom = m.t
    forceTop = None
    # forceTop: where the line after a page break must start
    kids = ed.children
    cfor let i = 0; i < kids.length; i += 1:
        kid = kids[i]
        idx += 1
        cs = getComputedStyle(kid)
        if cs.position == "absolute" or cs.position == "fixed" or cs.display == "none":
            continue
        isList = regex(r"^(UL|OL)$", "").test(kid.tagName) and kid.children.length > 1
        r = kid.getBoundingClientRect()
        t = (r.top - top0) / ratio
        b = (r.bottom - top0) / ratio
        const h = b - t
        p = Math.max(0, Math.floor(t / P))
        cTop = p * P + m.t
        cBottom = p * P + H - m.b
        target = None
        if forceTop is not null:
            if t < forceTop - 0.5:
                target = forceTop
            forceTop = None
        if target is not null:
            # decided by the page break above
            pass
        elif t > cBottom - 0.5:
            target = (p + 1) * P + m.t
        elif b > cBottom + 0.5 and h <= H - m.t - m.b and not isList:
            target = (p + 1) * P + m.t
        elif p > 0 and t < cTop - 0.5:
            target = cTop
        if target is not null:
            push = target - t
            prev = kid.previousElementSibling
            mt = parseFloat(cs.marginTop) or 0
            pmb = parseFloat(getComputedStyle(prev).marginBottom) or 0 if prev else 0
            base = Math.max(mt, pmb) if prev else mt
            sheet.insertRule("#wysiwyg-canvas > :nth-child(" + idx + ") { margin-top: " + (base + push).toFixed(1) + "px !important; }", sheet.cssRules.length)
            lastBottom = target + h
        else:
            lastBottom = Math.max(lastBottom, b)
        # a list is placed item by item: only the item that would cross the page edge moves to the next page (the whole list used to jump, leaving a big gap)
        if isList:
            cfor let j = 0; j < kid.children.length; j += 1:
                li = kid.children[j]
                lcs = getComputedStyle(li)
                if lcs.display == "none":
                    continue
                lr = li.getBoundingClientRect()
                lt = (lr.top - top0) / ratio
                lb = (lr.bottom - top0) / ratio
                lh = lb - lt
                lp = Math.max(0, Math.floor(lt / P))
                lcTop = lp * P + m.t
                lcBottom = lp * P + H - m.b
                lTarget = None
                if lt > lcBottom - 0.5:
                    lTarget = (lp + 1) * P + m.t
                elif lb > lcBottom + 0.5 and lh <= H - m.t - m.b:
                    lTarget = (lp + 1) * P + m.t
                elif lp > 0 and lt < lcTop - 0.5:
                    lTarget = lcTop
                if lTarget is not null:
                    lprev = li.previousElementSibling
                    lmt = parseFloat(lcs.marginTop) or 0
                    lpm = parseFloat(getComputedStyle(lprev).marginBottom) or 0 if lprev else parseFloat(getComputedStyle(kid).marginTop) or 0
                    sheet.insertRule("#wysiwyg-canvas > :nth-child(" + idx + ") > :nth-child(" + (j + 1) + ") { margin-top: " + (Math.max(lmt, lpm) + (lTarget - lt)).toFixed(1) + "px !important; }", sheet.cssRules.length)
                    lastBottom = lTarget + lh
                else:
                    lastBottom = Math.max(lastBottom, lb)
        if kid.classList and kid.classList.contains("kd-pagebreak"):
            forceTop = (Math.floor(((target if target is not null else t) + 1) / P) + 1) * P + m.t
    contentH = Math.max(lastBottom, (ed.scrollHeight or 0) - m.b - 2)
    pageCount = Math.max(1, Math.floor((contentH - 1) / P) + 1)
    zoomer.style.setProperty("--bb-total-h", pageCount * P - GAP - (1 if printLayout() else 0) + "px")
    if sheets.children.length != pageCount or sheets._pitch != P:
        sheets._pitch = P
        html = ""
        cfor let i = 0; i < pageCount; i += 1:
            html += "<div class=\"bb-sheet\" style=\"top:" + i * P + "px\"><span class=\"bb-pnum\">" + (i + 1) + "</span></div>"
        sheets.innerHTML = html
        if sheets._count and pageCount > sheets._count:
            last = sheets.lastElementChild
            if last:
                last.classList.add("bb-sheet-new")
        sheets._count = pageCount
    applyPageNumbers()
    pageList()
def currentPage():
    s = window.getSelection()
    if not s or not s.rangeCount or not ed.contains(s.anchorNode):
        return 1
    if pagesOn():
        r = s.getRangeAt(0).getBoundingClientRect()
        if not r or not r.height and not r.top:
            n = selNode()
            if n:
                r = n.getBoundingClientRect()
        box = ed.getBoundingClientRect()
        ratio = box.height / (ed.offsetHeight or 1) or 1
        return Math.min(pageCount, Math.max(1, Math.floor((r.top - box.top) / ratio / (pageDims().h + GAP)) + 1))
    top = s.anchorNode
    here = 1
    while top and top.parentNode != ed:
        top = top.parentNode
    cfor let k = top and top.previousElementSibling; k; k = k.previousElementSibling:
        if k.classList.contains("kd-pagebreak"):
            here += 1
    return here
# the Pages list in the side pane: every page of the note, click to jump there
# Page number formats: ::pagenumbers{style|start} sets how the numbers look from the page it sits on (none for front matter, roman, letters, Greek)
def pageLabel(fmt, n):
    up = regex(r"^upper-", "").test(fmt)
    base = fmt.replace(regex(r"^upper-", ""), "")
    s = ""
    if base == "none":
        return ""
    if base == "roman":
        if n < 1 or n > 3999:
            s = String(n)
        else:
            def each_r(r):
                while n >= r[1]:
                    s += r[0]
                    n -= r[1]
            [["m", 1000], ["cm", 900], ["d", 500], ["cd", 400], ["c", 100], ["xc", 90], ["l", 50], ["xl", 40], ["x", 10], ["ix", 9], ["v", 5], ["iv", 4], ["i", 1]].forEach(each_r)
    elif base == "alpha" or base == "greek":
        L = "abcdefghijklmnopqrstuvwxyz" if base == "alpha" else "αβγδεζηθικλμνξοπρστυφχψω"
        if n < 1:
            s = String(n)
        else:
            while n > 0:
                n -= 1
                s = L.charAt(n % L.length) + s
                n = Math.floor(n / L.length)
    else:
        s = String(n)
    return s.toUpperCase() if up else s
PAGE_NUMBER_FORMATS = [["none", "No page numbers (front matter)"], ["roman", "Roman numerals (i, ii, iii)"], ["upper-roman", "Roman numerals (I, II, III)"], ["alpha", "Latin letters (a, b, c)"], ["upper-alpha", "Latin letters (A, B, C)"], ["greek", "Greek letters (α, β, γ)"], ["upper-greek", "Greek letters (Α, Β, Γ)"], ["arabic", "Numbers (1, 2, 3), starting again at 1"]]
def pageNumberMenu():
    def map_f(f):
        def run_8():
            insertKind("pagenums:" + f[0])
            if f[0] != "none" and not prefs.numbers:
                prefs.numbers = True
                savePrefs()
                applyView()
            paginateSoon()
            OS.toast("Page numbers from this page: " + f[1] + "!")
        return {"label": f[1], "run": run_8}
    return PAGE_NUMBER_FORMATS.map(map_f)
def applyPageNumbers():
    if not sheets:
        return
    box = ed.getBoundingClientRect()
    ratio = box.height / (ed.offsetHeight or 1) or 1
    P = pageDims().h + GAP
    marks = []
    def each_el(el):
        r = el.getBoundingClientRect()
        marks.push({"page": Math.max(0, Math.floor((r.top - box.top) / ratio / P)), "fmt": el.getAttribute("data-fmt") or "arabic", "start": parseInt(el.getAttribute("data-start"), 10) or 1})
    Array.from(ed.querySelectorAll(".kd-pagenums")).forEach(each_el)
    def compare_a(a, b):
        return a.page - b.page
    marks.sort(compare_a)
    def each_sh(sh, p):
        cur = {"page": 0, "fmt": "arabic", "start": 1}
        def each_m(m):
            if m.page <= p:
                cur = m
        marks.forEach(each_m)
        span = sh.querySelector(".bb-pnum")
        if span:
            span.textContent = pageLabel(cur.fmt, cur.start + (p - cur.page))
    Array.from(sheets.children).forEach(each_sh)
def pageList():
    const list = document.getElementById("doc-pages-list")
    if not list:
        return
    breaks = ed.querySelectorAll(".kd-pagebreak").length
    n = Math.max(pageCount, breaks + 1) if pagesOn() else breaks + 1
    here = Math.min(currentPage(), n)
    key = n + ":" + here
    if list._key == key:
        return
    list._key = key
    list.innerHTML = ""
    cfor let i = 1; i <= n; i += 1:
        row = document.createElement("div")
        row.className = "tab-row"
        b = document.createElement("button")
        b.type = "button"
        b.className = "outline-item" + (" active" if i == here else "")
        b.textContent = "Page " + i
        b.title = "Go to page " + i
        def on_click_4():
            goToPage(i)
        b.addEventListener("click", on_click_4)
        row.appendChild(b)
        list.appendChild(row)
def goToPage(i):
    if pagesOn() and sheets and sheets.children[i - 1]:
        sheets.children[i - 1].scrollIntoView({"block": "start", "behavior": "smooth"})
        return
    brs = ed.querySelectorAll(".kd-pagebreak")
    target = ed.firstElementChild if i <= 1 else brs[i - 2] and brs[i - 2].nextElementSibling
    if target and target.scrollIntoView:
        target.scrollIntoView({"block": "start", "behavior": "smooth"})
paginateQueued = False
def paginateSoon():
    if paginateQueued:
        return
    paginateQueued = True
    def frame():
        paginateQueued = False
        if office():
            paginate()
            OS.sync()
    requestAnimationFrame(frame)
# New Page adds a real page: a page break at the caret, and what comes after it starts on a fresh sheet
def newPage():
    line = kdInsertPageBreak() if typeof(kdInsertPageBreak) == "function" else None
    save()
    paginateSoon()
    def later_5():
        paginate()
        OS.sync()
        try:
            if line and line.scrollIntoView:
                line.scrollIntoView({"block": "center", "behavior": "smooth"})
        except Exception as e:
            pass
        OS.toast("Page " + currentPage() + "!")
    setTimeout(later_5, 60)
def setPagesView(on):
    prefs.pages = not not on
    prefs.pagesChosen = True
    savePrefs()
    applyView()
    OS.toast("Pages: the note as separate sheets!" if on else "Pages view off: one long page!")
def setMargins(k):
    prefs.margins = k
    savePrefs()
    applyView()
    OS.toast(MARGINS[k].label + " margins!")
def sizeMenu():
    def map_s_2(s):
        def run_9():
            kdSetPageSize(s.id)
            applyView()
        return {"label": s.name, "hint": Math.round(s.w / 96 * 100) / 100 + "\" × " + Math.round(s.h / 96 * 100) / 100 + "\"" if s.w else "Letter-shaped pages", "icon": "size", "checked": kdPageSizeId == s.id, "run": run_9}
    return (KD_PAGE_SIZES if typeof(KD_PAGE_SIZES) != "undefined" else []).map(map_s_2)
def orientMenu():
    def map_o(o):
        def run_10():
            kdSetOrient(o)
            applyView()
        return {"label": o[0].toUpperCase() + o.slice(1), "icon": "orientation", "checked": kdPageOrient == o, "run": run_10}
    return ["portrait", "landscape"].map(map_o)
def marginsMenu():
    def map_k(k):
        def run_11():
            setMargins(k)
        return {"label": MARGINS[k].label, "hint": MARGINS[k].hint, "icon": "margins", "checked": prefs.margins == k, "run": run_11}
    return Object.keys(MARGINS).map(map_k)
def page_count():
    return pageCount
def page_of(el):
    if not pagesOn() or not el or not el.getBoundingClientRect:
        return 1
    r = el.getBoundingClientRect()
    box = ed.getBoundingClientRect()
    ratio = box.height / (ed.offsetHeight or 1) or 1
    return Math.min(pageCount, Math.max(1, Math.floor((r.top - box.top) / ratio / (pageDims().h + GAP)) + 1))
window.BitbookPages = {"pageCount": page_count, "pageOf": page_of}
# ---------- Stats ----------
def stats():
    text = ed.innerText or ""
    return {"words": (text.match(regex(r"[^\s]+", "g")) or []).length, "chars": text.replace(regex(r"\n", "g"), "").length}
# ---------- File screen ----------
def greet():
    const h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
DL = [["kn", ".KN note", "Every note, tag and skill!", "save"], ["docx", "Word (.docx)", "Opens in Microsoft Word!", "file"], ["pdf", "PDF", "Via the print dialog!", "print"], ["odt", "OpenDocument (.odt)", "For LibreOffice!", "file"], ["txt", "Plain Text (.txt)", "Just the words!", "page"], ["epub", "EPUB e-book", "For e-readers!", "notebook"], ["jpeg", "JPEG image", "A snapshot of the note!", "image"], ["svg", "SVG image", "A vector snapshot!", "image"], ["web", "Web page (.zip)", "HTML + CSS!", "web"]]
def download(f):
    if typeof(runDownloadFormat) == "function":
        runDownloadFormat(f)
def openFile():
    g = document.getElementById("file-loader-gate")
    if g:
        g.click()
def openClassicSettings():
    b = document.getElementById("settings-trigger-btn")
    if b:
        b.click()
async def newNotebook():
    def any_t(t):
        return t.html and t.html.replace(regex(r"<[^>]*>", "g"), "").trim()
    any = (kdTabs or []).some(any_t)
    if any and not await OS.confirm("New Notebook", "Start a fresh notebook? Every page in this one will be cleared (download a .kn first to keep it)!", "Start Fresh", True):
        return
    kdFreshTabs()
    ed.innerHTML = ""
    try:
        kdRenderTabs()
        kdRenderOutline()
    except Exception as e:
        pass
    save()
    applyView()
    OS.toast("Fresh notebook, ready for notes!")
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    b.appendChild(OS.bsCards([{"label": "New page", "hint": "Add a page to this note: the text after it starts on a fresh sheet!", "icon": "newDoc", "run": newPage}, {"label": "New note", "hint": "A fresh note in this notebook!", "icon": "notebook", "run": newNote}, {"label": "New notebook", "hint": "Start over with an empty notebook!", "icon": "notebook", "run": newNotebook}, {"label": "Open a .kn file", "hint": "Import a Bitbook note!", "icon": "folder", "run": openFile}]))
    s = stats()
    b.insertAdjacentHTML("beforeend", "<h2>This notebook</h2><div class=\"bb-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc((tab() or {}).name or "Quick Note") + "</b><span>" + kdTabs.length + " page" + ("" if kdTabs.length == 1 else "s") + " · " + s.words.toLocaleString() + " words on this page · saves automatically in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>New</h1>"
    b.appendChild(OS.bsCards([{"label": "New note", "hint": "Keeps every other note!", "icon": "notebook", "run": newNote}, {"label": "New notebook", "hint": "Clears every page!", "icon": "notebook", "run": newNotebook}]))
def render_4(b):
    b.innerHTML = "<h1>Open</h1>"
    b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open a .kn or .kd file!", "icon": "folder", "run": openFile}]))
def render_5(b):
    b.innerHTML = "<h1>Export</h1>"
    def map_d(d):
        def run_12():
            download(d[0])
        return {"label": d[1], "hint": d[2], "icon": d[3], "run": run_12}
    b.appendChild(OS.bsCards(DL.map(map_d)))
def action_2():
    if typeof(printWriteoutPage) == "function":
        printWriteoutPage()
def render_6(b):
    s = stats()
    b.innerHTML = "<h1>Info</h1><table class=\"bb-wc\"><tr><td>Pages</td><td><b>" + kdTabs.length + "</b></td></tr><tr><td>Words (this page)</td><td><b>" + s.words + "</b></td></tr><tr><td>Characters (this page)</td><td><b>" + s.chars + "</b></td></tr><tr><td>Locked</td><td><b>" + ("Yes!" if typeof(kdDocPasswordHash) != "undefined" and kdDocPasswordHash else "No") + "</b></td></tr></table>"
    def run_13():
        togglePane("doc")
    def run_14():
        togglePane("main")
    b.appendChild(OS.bsCards([{"label": "Lock Notebook", "hint": "Set a password!", "icon": "lock", "run": run_13}, {"label": "Note Info", "hint": "Jot info about this note!", "icon": "info", "run": run_14}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "new", "label": "New", "icon": "newDoc", "render": render_3}, {"id": "open", "label": "Open", "icon": "folder", "render": render_4}, {"id": "export", "label": "Export", "icon": "export", "render": render_5}, {"id": "print", "label": "Print", "icon": "print", "action": action_2}, {"id": "info", "label": "Info", "icon": "info", "render": render_6}]
def settingsExtra(b):
    b.insertAdjacentHTML("beforeend", "<h2>Pages</h2>")
    def seg(opts, cur, pick):
        s = document.createElement("div")
        s.className = "os-seg"
        def each_o(o):
            x = document.createElement("button")
            x.type = "button"
            x.textContent = o[1]
            x.classList.toggle("on", o[0] == cur())
            def on_click_5():
                pick(o[0])
                def call_fn_y(y, i):
                    y.classList.toggle("on", opts[i][0] == cur())
                [].forEach.call(s.children, call_fn_y)
            x.addEventListener("click", on_click_5)
            s.appendChild(x)
        opts.forEach(each_o)
        return s
    def row(label, node):
        r = document.createElement("div")
        r.className = "os-set-row"
        r.innerHTML = "<b>" + label + "</b>"
        r.appendChild(node)
        return r
    def map_c_3(c):
        return [c[0], c[1]]
    def seg_fn():
        return prefs.color
    def seg_fn_v(v):
        prefs.color = v
        savePrefs()
        applyPage()
    b.appendChild(row("New page color", seg(PAGE_COLORS.map(map_c_3), seg_fn, seg_fn_v)))
    def seg_fn_2():
        return prefs.lines
    def seg_fn_v_2(v):
        prefs.lines = v
        savePrefs()
        applyPage()
    b.appendChild(row("New page lines", seg(LINES, seg_fn_2, seg_fn_v_2)))
    b.insertAdjacentHTML("beforeend", "<h2>Bitbook</h2>")
    o = document.createElement("div")
    o.className = "os-opts"
    WS = window.WriteoutSettings
    if WS:
        def opt_row_fn():
            return not WS.ambientHidden()
        def opt_row_fn_v(v):
            WS.setAmbientHidden(not v)
        o.appendChild(OS.optRow("Floating spheres", "The drifting glass bubbles from Bitbook Classic!", opt_row_fn, opt_row_fn_v))
        if WS.aeroUiMode:
            def opt_row_fn_2():
                return not not WS.aeroUiMode()
            def opt_row_fn_v_2(v):
                WS.setAeroUi("toolbar" if v else "")
            o.appendChild(OS.optRow("Frutiger Aero UI", "Gel \"Toolbar\" skin on Bitbook's own buttons!", opt_row_fn_2, opt_row_fn_v_2))
        def opt_row_fn_3():
            return WS.restoreDocs()
        def opt_row_fn_v_3(v):
            WS.setRestoreDocs(v)
        o.appendChild(OS.optRow("Restore notes on start", "Reopen your pages when Bitbook starts!", opt_row_fn_3, opt_row_fn_v_3))
    b.appendChild(o)
    b.appendChild(OS.bsCards([{"label": "More settings", "hint": "Favorites, note info and the rest of Bitbook Classic settings!", "icon": "palette", "run": openClassicSettings}]))
# ---------- Ribbon ----------
hl = FMT_HIGHLIGHT_STYLES if typeof(FMT_HIGHLIGHT_STYLES) != "undefined" else []
chips = FMT_CHIP_STYLES if typeof(FMT_CHIP_STYLES) != "undefined" else []
aqua = FMT_AQUA_STYLES if typeof(FMT_AQUA_STYLES) != "undefined" else []
lastHl = hl[0].cls if hl[0] else ""
def run_15():
    setBlock("h1")
def active_2():
    return blockKind() == "h1"
def run_16():
    setBlock("h2")
def active_3():
    return blockKind() == "h2"
def run_17():
    setBlock("h3")
def active_4():
    return blockKind() == "h3"
def run_18():
    setBlock("p")
def active_5():
    return blockKind() == "p"
def run_19():
    setBlock("quote")
def active_6():
    return blockKind() == "quote"
def run_20():
    setBlock("code")
def active_7():
    return blockKind() == "code"
styleGallery = [{"label": "Heading 1", "preview": "<i class=\"bb-gp bb-gp-h1\">AaBb</i>", "run": run_15, "active": active_2}, {"label": "Heading 2", "preview": "<i class=\"bb-gp bb-gp-h2\">AaBb</i>", "run": run_16, "active": active_3}, {"label": "Heading 3", "preview": "<i class=\"bb-gp bb-gp-h3\">AaBb</i>", "run": run_17, "active": active_4}, {"label": "Normal", "preview": "<i class=\"bb-gp bb-gp-p\">AaBb</i>", "run": run_18, "active": active_5}, {"label": "Quote", "preview": "<i class=\"bb-gp bb-gp-q\">AaBb</i>", "run": run_19, "active": active_6}, {"label": "Code", "preview": "<i class=\"bb-gp bb-gp-c\">AaBb</i>", "run": run_20, "active": active_7}]
def run_21():
    tagKind("checkbox")
def run_22():
    tagKind("important")
def run_23():
    tagKind("idea")
def run_24():
    tagKind("contact")
def run_25():
    tagKind("user")
def run_26():
    tagKind("hashtag")
def run_27():
    tagKind("date")
def run_28():
    tagKind("dropdown")
tagGallery = [{"label": "To Do", "preview": "<i class=\"bb-tg bb-tg-todo\">☐</i>", "title": "To Do: a checkbox you can tick!", "run": run_21}, {"label": "Important", "preview": "<i class=\"bb-tg bb-tg-imp\">★</i>", "run": run_22}, {"label": "Idea", "preview": "<i class=\"bb-tg bb-tg-idea\">💡</i>", "run": run_23}, {"label": "Contact", "preview": "<i class=\"bb-tg bb-tg-contact\">☎</i>", "run": run_24}, {"label": "Person", "preview": "<i class=\"bb-tg bb-tg-user\">@</i>", "title": "Tag a person (@name)", "run": run_25}, {"label": "Hashtag", "preview": "<i class=\"bb-tg bb-tg-hash\">#</i>", "run": run_26}, {"label": "Date", "preview": "<i class=\"bb-tg bb-tg-date\">📅</i>", "run": run_27}, {"label": "Dropdown", "preview": "<i class=\"bb-tg bb-tg-drop\">▾</i>", "title": "A dropdown chip (To do / Doing / Done)", "run": run_28}]
def keep_s(s):
    return document.querySelector("#skills-menu-popup [data-skill=\"" + s[0] + "\"]")
SKILLS = [["unichip", "Uni-Chip", "palette"], ["customchip", "Custom\nChip", "bubble"], ["uniquechip", "Unique\nStyles", "sparkle"], ["customcss", "Custom\nCSS", "css"], ["jumper", "Jumper", "jumper"], ["beepbox", "BeepBox\nSong", "music"], ["sprite", "Pixel\nSprite", "pixel"], ["emoji", "Custom\nEmoji", "sparkle"], ["capsule", "Time\nCapsule", "capsule"], ["flashcard", "Flashcard", "cards"], ["timer", "Focus\nTimer", "timer"], ["dice", "Dice\nRoller", "dice"], ["programs", "Programs", "code"], ["annotate", "Highlight", "annotate"], ["markup", "Annotate", "pen"]].filter(keep_s)
def run_29():
    try:
        document.execCommand("cut")
    except Exception as e:
        pass
    save()
def run_30():
    try:
        document.execCommand("copy")
    except Exception as e:
        pass
def run_31():
    if typeof(fmtExitFormattingNow) == "function":
        fmtExitFormattingNow()
    save()
def run_32():
    bumpSize(1)
def run_33():
    bumpSize(-1)
def set_2(v):
    if typeof(fmtApplyWeight) == "function":
        fmtApplyWeight(v)
    save()
def run_34():
    fmt("bold")
def checked_2():
    return inTag("b, strong")
def run_35():
    fmt("italic")
def checked_3():
    return inTag("i, em")
def run_36():
    fmt("underline")
def checked_4():
    return inTag("u")
def run_37():
    fmt("strikethrough")
def checked_5():
    return inTag("s, strike, del")
def checked_6():
    return inTag("code")
def bar_2():
    return lastColor
def run_38():
    applyColor(lastColor)
def menu_2():
    return swatchMenu("Gel Orbs", chips, fmtApplyChip, "cp-swatch")
def menu_3():
    return swatchMenu("Gel Bubbles", aqua, fmtApplyAqua, "aq-swatch")
def run_39():
    list(False)
def checked_7():
    return inTag("ul")
def run_40():
    list(True)
def checked_8():
    return inTag("ol")
def run_41():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(-1)
def run_42():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(1)
def run_43():
    align("left")
def checked_9():
    return currentAlign() == "left"
def run_44():
    align("center")
def checked_10():
    return currentAlign() == "center"
def run_45():
    align("right")
def checked_11():
    return currentAlign() == "right"
def run_46():
    align("justify")
def checked_12():
    return currentAlign() == "justify"
def menu_4(b):
    return kdDoc.styleMenu(OS, b, None) if window.kdDoc else None
def run_47():
    if window.kdDoc and kdDoc.recall:
        kdDoc.recall()
def run_48():
    findDialog(False)
def run_49():
    findDialog(True)
def run_50():
    insertKind("table")
def run_51():
    insertKind("file")
def run_52():
    insertKind("image")
def run_53():
    window.openOnlinePictures()
def run_54():
    if window.insertInkpathDrawing:
        window.insertInkpathDrawing()
def run_55():
    if window.insertZoneriderScene:
        window.insertZoneriderScene()
def menu_5():
    def run_56():
        if window.DocOverlay:
            window.DocOverlay.pickFile()
    def run_57():
        if window.DocOverlay:
            window.DocOverlay.pickOpenDB()
    return [{"label": "Picture from your computer...", "icon": "image", "run": run_56}, {"label": "OpenDB image...", "icon": "search", "run": run_57}]
def run_58():
    if window.kdMathInsert:
        window.kdMathInsert(True)
def menu_6():
    def run_59():
        window.kdMathInsert(True)
    def run_60():
        window.kdMathInsert(False)
    return [{"label": "Equation (centered)", "icon": "sigma", "run": run_59}, {"label": "Inline math", "icon": "sigma", "run": run_60}]
def run_61():
    insertKind("date")
def run_62():
    insertKind("timestamp")
def menu_7():
    def map_d_2(d):
        def run_63():
            insertKind("divider:" + d[0])
        return {"label": d[1], "icon": "divider", "run": run_63}
    return KD_DIVIDER_STYLES.map(map_d_2)
def menu_8():
    def map_d_3(d):
        def run_64():
            insertKind("blank:" + d[0])
        return {"label": d[1], "icon": "table", "run": run_64}
    return [["box", "Box"], ["dashed", "Dashed box"], ["lines", "Ruled lines"], ["grid", "Grid"], ["dots", "Dot grid"]].map(map_d_3)
def run_65():
    insertKind("symbols")
def run_66():
    tagKind("checkbox")
def run_67():
    list(False)
def map_s_3(s):
    def run_68():
        skill(s[0])
    return {"big": True, "icon": s[2], "label": s[1], "run": run_68}
def map_s_4(s):
    def run_69():
        skill(s[0])
    return {"big": True, "icon": s[2], "label": s[1], "run": run_69}
def run_70():
    if window.KdModes:
        KdModes.set("visual")
def checked_13():
    return not window.KdModes or KdModes.get() == "visual"
def run_71():
    if window.KdModes:
        KdModes.set("source")
def checked_14():
    return not not window.KdModes and KdModes.get() == "source"
def menu_9():
    def map_t(t):
        def run_72():
            KdModes.setCodeTheme(t[0])
        return {"label": t[1], "icon": "codeTheme", "checked": KdModes.codeTheme() == t[0], "run": run_72}
    def run_73():
        KdModes.setChipColors(not KdModes.chipColors())
    return KdModes.themes.map(map_t).concat([{"sep": True}, {"label": "Color chips by their own color", "icon": "palette", "checked": KdModes.chipColors(), "run": run_73}]) if window.KdModes and KdModes.themes else []
def run_74():
    setPagesView(not prefs.pages)
def checked_15():
    return prefs.pages
def run_75():
    setPreview(not previewing)
def checked_16():
    return previewing
def run_76():
    setFull(True)
def get_2():
    return prefs.nav
def set_3(v):
    prefs.nav = v
    savePrefs()
    applyView()
def get_3():
    return prefs.numbers
def set_4(v):
    prefs.numbers = v
    savePrefs()
    applyView()
def get_4():
    return not window.WriteoutSettings.ambientHidden() if window.WriteoutSettings else True
def set_5(v):
    if window.WriteoutSettings:
        window.WriteoutSettings.setAmbientHidden(not v)
def menu_10():
    def map_z(z):
        def run_77():
            setZoom(z / 100)
        return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": run_77}
    return [75, 90, 100, 125, 150].map(map_z)
def run_78():
    setZoom(1)
def menu_11():
    def run_79():
        OS.setLayout("office")
    def run_80():
        OS.setLayout("classic")
    return [{"label": "OneNote", "checked": True, "icon": "layout", "run": run_79}, {"label": "Bitbook Classic", "icon": "sparkle", "run": run_80}]
def run_81():
    if typeof(openHelpDeck) == "function":
        openHelpDeck()
def run_82():
    if window.BitLang:
        window.BitLang.openDocs()
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "run": paste}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "run": run_29}, {"sm": True, "icon": "copy", "label": "Copy", "run": run_30}, {"sm": True, "icon": "clearFormat", "label": "Exit Formatting", "run": run_31}]}]}, {"label": "Basic Text", "items": [{"rows": [[{"select": True, "title": "Font", "width": 126, "fontPreview": True, "options": FONTS, "get": currentFont, "set": setFont}, {"number": True, "title": "Font Size (px)", "width": 50, "min": 6, "max": 200, "get": currentSize, "set": setSize}, {"icon": "growFont", "title": "Increase Font Size", "run": run_32}, {"icon": "shrinkFont", "title": "Decrease Font Size", "run": run_33}, {"select": True, "title": "Font Weight", "width": 90, "options": [["300", "Light"], ["400", "Normal"], ["500", "Medium"], ["600", "Semi Bold"], ["700", "Bold"], ["800", "Extra Bold"], ["900", "Black"]], "get": currentWeight, "set": set_2}], [{"glyph": "B", "glyphCls": "b", "title": "Bold", "kbd": "⌘B", "run": run_34, "checked": checked_2}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "kbd": "⌘I", "run": run_35, "checked": checked_3}, {"glyph": "U", "glyphCls": "u", "title": "Underline", "kbd": "⌘U", "run": run_36, "checked": checked_4}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough", "run": run_37, "checked": checked_5}, {"icon": "code", "title": "Inline Code", "run": inlineCode, "checked": checked_6}, {"sep": True}, {"icon": "fontColor", "title": "Font Color", "bar": bar_2, "run": run_38, "menu": colorMenu}, {"icon": "orb", "title": "Gel Orbs", "menu": menu_2}, {"icon": "bubble", "title": "Gel Bubbles", "menu": menu_3}, {"icon": "chips", "title": "Gel Chips: the Bubble Chip cousins (pills, flags, tabs, drops, splits, lenses, speech bubbles, logo and Aero chips)", "menu": chipsMenu}]]}]}, {"label": "Paragraph", "items": [{"rows": [[{"icon": "bullets", "title": "Bullets", "run": run_39, "checked": checked_7}, {"icon": "numbers", "title": "Numbering", "run": run_40, "checked": checked_8}, {"icon": "outdent", "title": "Decrease Indent", "run": run_41}, {"icon": "indent", "title": "Increase Indent", "run": run_42}], [{"icon": "aLeft", "title": "Align Left", "run": run_43, "checked": checked_9}, {"icon": "aCenter", "title": "Center", "run": run_44, "checked": checked_10}, {"icon": "aRight", "title": "Align Right", "run": run_45, "checked": checked_11}, {"icon": "aJustify", "title": "Justify", "run": run_46, "checked": checked_12}]]}]}, {"label": "Styles", "items": [{"gallery": True, "cls": "bb-style-gal", "items": styleGallery}]}, {"label": "Tags", "items": [{"gallery": True, "cls": "bb-tag-gal", "items": tagGallery}, {"big": True, "icon": "sparkle", "label": "Keydown\nStyles", "title": "Every Keydown style, by category: pick one to style the selection!", "menu": menu_4}, {"big": True, "icon": "search", "label": "Recall\nKeydown", "title": "Search every Keydown style and its syntax: type #R#, a style name, anything! (Ctrl+J, or Ctrl+Alt+J; Ask Lib is a button inside)", "run": run_47}]}, {"label": "Find", "items": [{"stack": [{"sm": True, "icon": "search", "label": "Find", "kbd": "⌘F", "run": run_48}, {"sm": True, "icon": "reset", "label": "Replace", "run": run_49}]}]}]}, {"id": "insert", "label": "Insert", "groups": [{"label": "Pages", "items": [{"big": True, "icon": "newDoc", "label": "New\nPage", "title": "Add a page to this note (Ctrl/Cmd+Enter): the text after it starts on a fresh sheet!", "run": newPage}, {"big": True, "icon": "notebook", "label": "New\nNote", "title": "Add another note to this notebook", "run": newNote}]}, {"label": "Tables", "items": [{"big": True, "icon": "table", "label": "Table", "title": "Insert a table, or bring one in from Imbuer!", "run": run_50}]}, {"label": "Files", "items": [{"big": True, "icon": "attach", "label": "File\nAttachment", "run": run_51}, {"big": True, "icon": "image", "label": "Pictures", "run": run_52}, {"big": True, "icon": "search", "label": "OpenDB\nImages", "title": "Pick a free CC0 picture from OpenDB!", "run": run_53}, {"big": True, "icon": "pen", "label": "Inkpath", "title": "Add an Inkpath drawing (.kv file)!", "run": run_54}, {"big": True, "icon": "cube", "label": "3D\nScene", "title": "Build a 3D scene in Zonerider and put it here! (Double-click it later to keep editing)", "run": run_55}, {"big": True, "icon": "bringFront", "label": "Image\non Top", "title": "Add image on top of document (from your computer or OpenDB)", "menu": menu_5}]}, {"label": "Links", "items": [{"big": True, "icon": "link", "label": "Link", "run": insertLink}]}, {"label": "Math", "items": [{"big": True, "icon": "sigma", "label": "Equation", "title": "Insert LaTeX math! (Or type $x^2$ then Space, or $$...$$ then Space)", "run": run_58, "menu": menu_6}]}, {"label": "Time Stamp", "items": [{"stack": [{"sm": True, "icon": "calendar", "label": "Date", "run": run_61}, {"sm": True, "icon": "clock", "label": "Date & Time", "run": run_62}, {"sm": True, "icon": "divider", "label": "Divider", "title": "Insert a divider line: pick a style!", "menu": menu_7}, {"sm": True, "icon": "table", "label": "Blank Space", "title": "Leave empty room to write in, for practice sheets: pick a style!", "menu": menu_8}]}]}, {"label": "Symbols", "items": [{"big": True, "icon": "symbol", "label": "Symbol", "run": run_65}]}, {"label": "Lists", "items": [{"big": True, "icon": "todo", "label": "To Do\nTag", "run": run_66}, {"big": True, "icon": "bullets", "label": "Bullets", "run": run_67}]}]}, {"id": "skills", "label": "Skills", "groups": [{"label": "Chips", "items": SKILLS.slice(0, 4).map(map_s_3)}, {"label": "Gadgets", "items": SKILLS.slice(4).map(map_s_4)}, {"label": "Keydown", "items": [{"big": True, "icon": "code", "label": "Un-\nformat", "title": "Show every Keydown tag as plain text, so formatting mistakes are easy to spot!", "run": unformatDoc}, {"big": True, "icon": "check", "label": "Re-\nformat", "title": "Format the whole page again and check it for tags that could not be formatted!", "run": reformatDoc}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Editing", "items": [{"big": True, "icon": "pen", "label": "Visual", "title": "Edit the formatted page!", "run": run_70, "checked": checked_13}, {"big": True, "icon": "code", "label": "Source", "title": "Edit the page as Keydown text! Going back formats all of it!", "run": run_71, "checked": checked_14}, {"big": True, "icon": "codeTheme", "label": "Code\nTheme", "title": "Colors for Source mode: Monokai, Poolside or Poolside Light! Also: color chips and badges by their own color (off: one color for all)!", "menu": menu_9}]}, {"label": "Views", "items": [{"big": True, "icon": "pages", "label": "Pages\nView", "title": "Show the note as separate pages, like Word's Print Layout!", "run": run_74, "checked": checked_15}, {"big": True, "icon": "print", "label": "Print\nPreview", "title": "See the pages at the real size they will print: Letter paper, 100%, with every page margin!", "run": run_75, "checked": checked_16}, {"big": True, "icon": "web", "label": "Color\nPreview", "title": "See the pages in black and white, or as people with color blindness see them!", "menu": colorPreviewMenu}, {"big": True, "icon": "pages", "label": "Page Number\nFormat", "title": "Front matter with no numbers, Roman numerals, letters or Greek letters: the numbers change from the page where you place it!", "menu": pageNumberMenu}, {"big": True, "icon": "fullscreen", "label": "Full Page\nView", "title": "Just the page (Esc to exit)!", "run": run_76}]}, {"label": "Page Layout", "items": [{"big": True, "icon": "margins", "label": "Margins", "menu": marginsMenu}, {"big": True, "icon": "orientation", "label": "Orientation", "menu": orientMenu}, {"big": True, "icon": "size", "label": "Size", "menu": sizeMenu}]}, {"label": "Page Setup", "items": [{"big": True, "icon": "pageColor", "label": "Page\nColor", "menu": pageColorMenu}, {"big": True, "icon": "lines", "label": "Rule\nLines", "menu": linesMenu}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Page List", "get": get_2, "set": set_3}, {"check": True, "label": "Page Numbers", "get": get_3, "set": set_4}, {"check": True, "label": "Floating Spheres", "get": get_4, "set": set_5}]}]}, {"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": menu_10}, {"big": True, "glyph": "100", "label": "100%", "run": run_78}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_11}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "help", "label": "Help\nDeck", "run": run_81}]}, {"label": "BitLang", "items": [{"big": True, "icon": "code", "label": "BitLang\nGuide", "title": "How to write programs and games in Bitbook!", "run": run_82}]}]}]
# ---------- Phone mode: the page list is a drawer that starts closed ----------
# (tapping outside it, or picking something in it, closes it again; the ribbon's toggle opens it)
def phoneDrawer():
    if not OS.isPhone() or not prefs.nav:
        return
    prefs.nav = False
    applyView()
def on_click_6(e):
    if not OS.isPhone() or not prefs.nav or not office():
        return
    side = document.getElementById("sidebar")
    if not side or e.target.closest("#os-top, #os-status, .os-menu, .os-dlg"):
        return
    if side.contains(e.target) and not e.target.closest("button, a, li, [data-page], [data-note], .page-item, .note-item"):
        return
    prefs.nav = False
    applyView()
    OS.sync()
document.addEventListener("click", on_click_6, True)
# ---------- Boot ----------
buildHead()
def editor_2():
    return ed
def title_2():
    t = tab()
    return t.name if t else "Quick Note"
def rename_2(name):
    t = tab()
    if t:
        t.name = name.substring(0, 60)
        kdSaveTabs()
        kdRenderTabs()
        renderHead()
def run_83():
    download("kn")
    OS.flashSaved("Saved!")
def run_84():
    try:
        if window.kdBlockUndo:
            window.kdBlockUndo()
        else:
            document.execCommand("undo")
    except Exception as e:
        pass
def run_85():
    try:
        if window.kdBlockRedo:
            window.kdBlockRedo()
        else:
            document.execCommand("redo")
    except Exception as e:
        pass
def status_2():
    s = stats()
    i = kdTabs.indexOf(tab())
    return ["Page <b>" + currentPage() + "</b> of <b>" + pageCount + "</b>", "Note <b>" + (i + 1) + "</b> of <b>" + kdTabs.length + "</b>", "<b>" + s.words.toLocaleString() + "</b> word" + ("" if s.words == 1 else "s"), "<b>" + s.chars.toLocaleString() + "</b> characters"]
def run_86():
    prefs.nav = not prefs.nav
    savePrefs()
    applyView()
def active_8():
    return prefs.nav
def run_87():
    setPagesView(not prefs.pages)
def active_9():
    return prefs.pages
def run_88():
    setFull(not prefs.full)
def active_10():
    return prefs.full
def get_5():
    return prefs.zoom
def search_extra(q):
    out = []
    try:
        def each_t(t):
            if t.name.toLowerCase().indexOf(q) != -1 or (t.html or "").replace(regex(r"<[^>]*>", "g"), " ").toLowerCase().indexOf(q) != -1:
                def run_89():
                    kdActivateTab(t.id)
                    renderHead()
                out.push({"label": "Open page \"" + t.name + "\"", "icon": "page", "where": "Pages", "it": {"run": run_89}})
        kdTabs.forEach(each_t)
    except Exception as e:
        pass
    return out.slice(0, 6)
def on_layout():
    applyView()
OS.init({"app": "Bitbook", "officeName": "OneNote", "kind": "onenote", "key": "bitbook", "icon": "favicon-96.png", "officeHint": "A purple ribbon, a page list, page titles with dates, tags and rule lines, like OneNote!", "classicHint": "The original Bitbook: purple glass sidebars, gel buttons and floating spheres!", "classicToast": "Bitbook Classic: purple glass and gel!", "nova": True, "theme": {"accent": "#9333ea", "accent-d": "#7e22ce", "accent-l": "#f3e8ff", "title": "#9333ea", "gel1": "#d946ef", "gel2": "#9333ea", "gel-border": "#e9d5ff", "gel-glow": "rgba(147, 51, 234, 0.45)", "glow": "rgba(233, 213, 255, 0.9)", "thumb-bg": "#1a0b2e"}, "editor": editor_2, "keepSelection": True, "title": title_2, "rename": rename_2, "qat": [{"icon": "save", "title": "Download a copy (.kn)", "run": run_83}, {"icon": "undo", "title": "Undo (⌘Z)", "run": run_84}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": run_85}, {"icon": "newDoc", "title": "New Page (Ctrl/Cmd+Enter)", "run": newPage}, {"icon": "notebook", "title": "New Note", "run": newNote}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": status_2, "views": [{"icon": "navPane", "title": "Page List", "run": run_86, "active": active_8}, {"icon": "pages", "title": "Pages (Print Layout)", "run": run_87, "active": active_9}, {"icon": "fullscreen", "title": "Full Page View", "run": run_88, "active": active_10}], "zoom": {"get": get_5, "set": setZoom, "min": 50, "max": 200}, "searchExtra": search_extra, "onLayout": on_layout})
phoneDrawer()
# Bitbook Classic's Settings gets the layout cards too!
classicBody = document.querySelector("#settings-modal-overlay .dialog-body-scroll")
if classicBody:
    h = document.createElement("h4")
    h.textContent = "Layout — OneNote or Bitbook Classic"
    cards = OS.layoutCards()
    cards.classList.add("bb-classic-cards")
    classicBody.insertBefore(cards, classicBody.firstChild)
    classicBody.insertBefore(h, cards)
    sBtn = document.getElementById("settings-trigger-btn")
    if sBtn:
        sBtn.addEventListener("click", OS.syncLayoutCards)
# Keep the page header fresh as notes switch!
tabsList = document.getElementById("doc-tabs-list")
if tabsList:
    def on_click_7():
        setTimeout(renderHead, 20)
    tabsList.addEventListener("click", on_click_7)
addBtn = document.getElementById("tabs-add-btn")
if addBtn:
    def on_click_8():
        def later_6():
            info()
            renderHead()
            if office():
                focusTitle()
        setTimeout(later_6, 20)
    addBtn.addEventListener("click", on_click_8)
def fn_4():
    setTimeout(applyPage, 30)
MutationObserver(fn_4).observe(ed, {"attributes": True, "attributeFilter": ["class"]})
# Pages: re-measure whenever the note changes
ed.addEventListener("input", paginateSoon)
MutationObserver(paginateSoon).observe(ed, {"childList": True, "subtree": True, "characterData": True})
def fn_5():
    def later_7():
        captureSheetBg()
        paginateSoon()
    setTimeout(later_7, 30)
MutationObserver(fn_5).observe(ed, {"attributes": True, "attributeFilter": ["class", "style"]})
ed.addEventListener("load", paginateSoon, True)
window.addEventListener("resize", paginateSoon)
# Printing: the page itself has no margin (so the browser prints no date, title or address in the corners), and the Page Layout
# margins are padding that repeats on EVERY printed page (box-decoration-break: clone); the text flows from page to page by itself
# and the on-screen page-break spacing is switched off while printing!
# Firefox prints a tiled SVG background (the wavy, dashed, zigzag, scallop and arrows dividers) as tiny 72 dpi pictures. While printing in Firefox
# each tile is drawn as repeated copies of its own vector shapes in an inline SVG instead (sharp at any printer resolution), then put back
printTiles = []
def printTilesOn():
    printTilesOff()
    if not regex(r"Firefox\/", "").test(navigator.userAgent):
        return
    def each_el_2(el, n):
        if el.classList.contains("kd-rasted"):
            return
        # (already drawn as a high-resolution picture)
        cs = getComputedStyle(el)
        m = regex(r'^url\("data:image\/svg\+xml[;,]([^"]*)"\)$', "").exec((cs.backgroundImage or "").trim())
        if not m:
            return
        let svg
        try:
            svg = decodeURIComponent(m[1].replace(regex(r"^charset=utf-8,", "i"), ""))
        except Exception as e:
            return
        root = regex(r"<svg\b([^>]*)>([\s\S]*)<\/svg>\s*$", "i").exec(svg)
        if not root:
            return
        def attr(name):
            a = RegExp("\\b" + name + "=['\"]([^'\"]*)['\"]").exec(root[1])
            return a[1] if a else ""
        tw = parseFloat(attr("width"))
        th = parseFloat(attr("height"))
        vb = attr("viewBox").split(regex(r"[\s,]+", "")).map(parseFloat)
        if not tw > 0:
            tw = vb[2]
        if not th > 0:
            th = vb[3]
        sz = (cs.backgroundSize or "").split(" ").map(parseFloat)
        if sz[0] > 0 and not regex(r"%", "").test(cs.backgroundSize):
            th = sz[1] if sz[1] > 0 else th * sz[0] / tw
            tw = sz[0]
        if not (tw > 0 and th > 0):
            return
        W = el.clientWidth
        H = el.clientHeight
        if not W or not H:
            return
        def px(v, room):
            v = String(v or "0")
            return parseFloat(v) / 100 * room if regex(r"%$", "").test(v) else parseFloat(v) or 0
        rep = cs.backgroundRepeat or "repeat"
        x0 = px(cs.backgroundPositionX, W - tw)
        y0 = px(cs.backgroundPositionY, H - th)
        repX = not regex(r"^no-repeat|^repeat-y", "").test(rep)
        repY = not regex(r"^no-repeat|^repeat-x", "").test(rep)
        nx = Math.ceil(W / tw) + 1 if repX else 1
        ny = Math.ceil(H / th) + 1 if repY else 1
        id = "kdtile" + n
        inner = "<svg x=\"0\" y=\"0\" width=\"" + tw + "\" height=\"" + th + "\" viewBox=\"" + vb.join(" ") + "\">" + root[2] + "</svg>" if vb.length == 4 and vb[2] > 0 else root[2]
        uses = ""
        cfor let i = 0; i < nx; i += 1:
            cfor let j = 0; j < ny; j += 1:
                ux = (x0 % tw - (tw if x0 % tw > 0 else 0) if repX else x0) + i * tw
                uy = (y0 % th - (th if y0 % th > 0 else 0) if repY else y0) + j * th
                uses += "<use href=\"#" + id + "\" x=\"" + ux + "\" y=\"" + uy + "\"/>"
        holder = document.createElement("span")
        holder.className = "kd-print-svg"
        holder.setAttribute("aria-hidden", "true")
        holder.style.cssText = "position:absolute;left:0;top:0;width:" + W + "px;height:" + H + "px;pointer-events:none;display:block;overflow:hidden"
        holder.innerHTML = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + W + "\" height=\"" + H + "\" viewBox=\"0 0 " + W + " " + H + "\"><defs><g id=\"" + id + "\">" + inner + "</g></defs>" + uses + "</svg>"
        printTiles.push({"el": el, "holder": holder, "bg": el.style.backgroundImage, "pos": el.style.position})
        if cs.position == "static":
            el.style.position = "relative"
        el.insertBefore(holder, el.firstChild)
        el.style.backgroundImage = "none"
    Array.from(ed.querySelectorAll(".kd-div-line, .aero-liquid-divider")).forEach(each_el_2)
def printTilesOff():
    def each_r_2(r):
        r.holder.remove()
        r.el.style.backgroundImage = r.bg
        r.el.style.position = r.pos
    printTiles.forEach(each_r_2)
    printTiles = []
def printPageSize(on):
    st = document.getElementById("bb-print-page")
    if not st:
        st = document.createElement("style")
        st.id = "bb-print-page"
        document.head.appendChild(st)
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    st.textContent = "@media print { @page { size: " + d.w + "px " + d.h + "px; margin: 0; } }" if on else ""
# Firefox: the chips and divider lines are drawn ahead of time as high-resolution pictures (print-raster.js), a moment after the page changes
def fn_6():
    if not window.KdPrintRaster or not KdPrintRaster.active:
        return
    t = 0
    def go():
        clearTimeout(t)
        def later_8():
            try:
                KdPrintRaster.prepare(ed)
            except Exception as e:
                pass
        t = setTimeout(later_8, 1200)
    MutationObserver(go).observe(ed, {"childList": True, "subtree": True, "characterData": True, "attributes": True, "attributeFilter": ["class", "style"]})
    setTimeout(go, 1500)
fn_6()
# Page numbers on paper! The sheets (and the numbers written on them) are hidden when printing, so each page's number is
# written into the printed flow instead: a layer of labels, one per page, each sitting (page number x page height) down from the top
# (the pages are laid edge to edge with the margins repeated on each, so page i ends exactly i page heights down). It lives next to
# the document, not inside it, so nothing is saved by accident, and it goes away after printing!
def printNumbersOn():
    printNumbersOff()
    if not prefs.numbers or not pagesOn() or not sheets or not zoomer:
        return
    # (the sheets already carry the right label for each page: read them as they are)
    def map_sh(sh):
        sp = sh.querySelector(".bb-pnum")
        return sp.textContent if sp else ""
    labels = Array.from(sheets.children).map(map_sh)
    if not labels.length:
        return
    H = pageDims().h
    box = document.createElement("div")
    box.className = "bb-print-nums"
    box.setAttribute("aria-hidden", "true")
    def each_t_2(t, i):
        if not t:
            return
        sp = document.createElement("span")
        sp.textContent = t
        sp.style.top = (i + 1) * H + "px"
        box.appendChild(sp)
    labels.forEach(each_t_2)
    zoomer.appendChild(box)
    zoomer.style.setProperty("--bb-print-h", labels.length * H - 1 + "px")
    document.body.classList.add("bb-printnums")
def printNumbersOff():
    def each_b(b):
        b.remove()
    Array.from(document.querySelectorAll(".bb-print-nums")).forEach(each_b)
    document.body.classList.remove("bb-printnums")
    if zoomer:
        zoomer.style.removeProperty("--bb-print-h")
def on_beforeprint():
    try:
        if window.KdPrintRaster and KdPrintRaster.active:
            KdPrintRaster.on()
    except Exception as e:
        console.warn("print raster", e)
    printPageSize(True)
    if ruleStyle:
        ruleStyle.disabled = True
    try:
        printTilesOn()
    except Exception as e:
        console.warn("print tiles", e)
    try:
        printNumbersOn()
    except Exception as e:
        console.warn("print numbers", e)
window.addEventListener("beforeprint", on_beforeprint)
def on_afterprint():
    printPageSize(False)
    printTilesOff()
    printNumbersOff()
    if ruleStyle:
        ruleStyle.disabled = False
    paginateSoon()
window.addEventListener("afterprint", on_afterprint)
# Color previews: see the pages as a printout in black and white, or as people with color blindness see them (screen only, never printed)
COLOR_PREVIEWS = [["", "Normal vision"], ["gray", "Grayscale (a black and white printout)"], ["protan", "Protanopia (no red)"], ["deutan", "Deuteranopia (no green)"], ["tritan", "Tritanopia (no blue)"]]
colorPreview = ""
def ensureColorDefs():
    if document.getElementById("kd-cb-defs"):
        return
    def m(id, v):
        return "<filter id=\"kd-cb-" + id + "\" color-interpolation-filters=\"sRGB\"><feColorMatrix type=\"matrix\" values=\"" + v + "\"/></filter>"
    wrap = document.createElement("div")
    wrap.id = "kd-cb-defs"
    wrap.setAttribute("aria-hidden", "true")
    wrap.style.cssText = "position:absolute;width:0;height:0;overflow:hidden"
    wrap.innerHTML = "<svg width=\"0\" height=\"0\" xmlns=\"http://www.w3.org/2000/svg\"><defs>" + m("protan", "0.152286 1.052583 -0.204868 0 0  0.114503 0.786281 0.099216 0 0  -0.003882 -0.048116 1.051998 0 0  0 0 0 1 0") + m("deutan", "0.367322 0.860646 -0.227968 0 0  0.280085 0.672501 0.047413 0 0  -0.011820 0.042940 0.968881 0 0  0 0 0 1 0") + m("tritan", "1.255528 -0.076749 -0.178779 0 0  -0.078411 0.930809 0.147602 0 0  0.004733 0.691367 0.303900 0 0  0 0 0 1 0") + "</defs></svg>"
    document.body.appendChild(wrap)
def setColorPreview(v):
    colorPreview = v or ""
    ensureColorDefs()
    if zoomer:
        zoomer.style.filter = "grayscale(1)" if colorPreview == "gray" else ("url(#kd-cb-" + colorPreview + ")" if colorPreview else "")
    def keep_c(c):
        return c[0] == colorPreview
    l = COLOR_PREVIEWS.filter(keep_c)[0]
    OS.toast("Color preview: " + l[1] + "!" if colorPreview else "Normal colors again!")
def colorPreviewMenu():
    def map_c_4(c):
        def run_90():
            setColorPreview(c[0])
        return {"label": c[1], "checked": colorPreview == c[0], "run": run_90}
    return COLOR_PREVIEWS.map(map_c_4)
# Print Preview: the pages exactly as they will print (real paper size, 100%, no gaps)
def setPreview(on):
    previewing = not not on
    GAP = 0 if previewing or printing else 28
    applyView()
    OS.toast("Print Preview: the pages at their real printed size!" if previewing else "Print Preview off!")
window.BitbookPreview = {"set": setPreview}
if document.fonts and document.fonts.ready:
    document.fonts.ready.then(paginateSoon)
pagesAdd = document.getElementById("pages-add-btn")
if pagesAdd:
    def on_click_9():
        newPage()
    pagesAdd.addEventListener("click", on_click_9)
def on_selectionchange():
    if ed.contains((window.getSelection() or {}).anchorNode or None):
        pageList()
document.addEventListener("selectionchange", on_selectionchange)
if tabsList:
    def on_click_10():
        setTimeout(paginateSoon, 30)
    tabsList.addEventListener("click", on_click_10)
def on_keydown_2(e):
    if not office():
        return
    if e.key == "Escape" and prefs.full:
        setFull(False)
        return
    mod = e.metaKey or e.ctrlKey
    if mod and not e.shiftKey and not e.altKey and e.key.toLowerCase() == "f":
        e.preventDefault()
        findDialog(False)
document.addEventListener("keydown", on_keydown_2)
def every_2():
    if office():
        renderHead()
setInterval(every_2, 30000)
applyView()
window.BitbookOneNote = {"applyView": applyView, "prefs": prefs, "renderHead": renderHead, "paginate": paginate}
