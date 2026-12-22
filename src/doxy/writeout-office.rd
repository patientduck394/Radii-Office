# radix: js wrap
# =====================================================================
# Writeout's Word layout! A ribbon, a File screen, a Navigation pane and
# real Pages (Word's Print Layout) on top of Writeout's own editor code.
# Writeout Classic (the original glass layout) stays one click away in
# Settings! Loaded after app.js, settings.js and
# office-shell.js!
# =====================================================================
js("'use strict'")
if ((not window.OfficeShell) or ((typeof(canvas)) == "undefined")) or (not canvas):
    return
OS = window.OfficeShell
ed = canvas
# ---------- Preferences (layout-only, never saved into documents) ----------
PREF_KEY = "writeout_word_prefs"
def _cbvwl1_1():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"pages": True, "margins": "normal", "numbers": True, "nav": True, "pane": False, "zoom": 1, "focus": False}, _cbvwl1_1())
prefs.pane = False
# the Format sidebar is gone from this layout (Protect and Note Info still open their own panel)
def savePrefs():
    try:
        localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
    except Exception as e:
        pass
MARGINS = {"normal": {"label": "Normal", "hint": "1\" all around", "t": 96, "b": 96, "s": 96}, "narrow": {"label": "Narrow", "hint": "0.5\" all around", "t": 48, "b": 48, "s": 48}, "moderate": {"label": "Moderate", "hint": "1\" top/bottom, 0.75\" sides", "t": 96, "b": 96, "s": 72}, "wide": {"label": "Wide", "hint": "1\" top/bottom, 2\" sides", "t": 96, "b": 96, "s": 192}, "writeout": {"label": "Writeout", "hint": "The original snug 30px padding", "t": 30, "b": 30, "s": 30}}
GAP = 28
printing = False
previewing = False
# printing and Print Preview lay the pages edge to edge, at their real size
def printLayout():
    return printing or previewing
def save():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
# ---------- Selection helpers ----------
def selNode():
    s = window.getSelection()
    if ((not s) or (not s.rangeCount)) or (not ed.contains(s.anchorNode)):
        return None
    n = s.anchorNode
    return n.parentElement if (n.nodeType == 3) else n
def selComputed():
    n = selNode()
    return getComputedStyle(n or ed)
def inTag(sel):
    n = selNode()
    return not (not ((((n and (n != ed)) and n.closest) and n.closest(sel)) and ed.contains(n.closest(sel))))
def topBlock():
    n = selNode()
    if (not n) or (n == ed):
        return None
    while n and (n.parentElement != ed):
        n = n.parentElement
    return n
def hasSelection():
    s = window.getSelection()
    return not (not (((s and s.rangeCount) and (not s.isCollapsed)) and ed.contains(s.anchorNode)))
def fmt(cmd):
    if (typeof(applyTextFormatting)) == "function":
        applyTextFormatting(cmd)
# ---------- Home tab actions ----------
FONTS = ["JetBrains Mono", "Roboto", "Space Grotesk", "Comic Neue", "Fairfax HD", "Iosevka", "Unifont", "OpenDyslexic", "Kubasta", "Monogram"]
def currentFont():
    cs = selComputed()
    if not cs:
        return None
    fam = cs.fontFamily.replace(regex("['\"]+", "g"), "").toLowerCase()
    def _cbvwl1_2(f):
        return fam.indexOf(f.toLowerCase()) == 0
    def _cbvwl1_3(f):
        return fam.indexOf(f.toLowerCase()) != (-1)
    return (FONTS.find(_cbvwl1_2) or FONTS.find(_cbvwl1_3)) or None
def setFont(f):
    try:
        document.execCommand("fontName", False, f)
    except Exception as e:
        pass
    save()
def currentSize():
    cs = selComputed()
    return Math.round(parseFloat(cs.fontSize)) if cs else None
def setSize(px):
    if (typeof(fmtApplySizePx)) == "function":
        fmtApplySizePx(px)
    save()
def bumpSize(d):
    steps = [8, 9, 10, 11, 12, 14, 16, 18, 20, 24, 28, 32, 36, 48, 60, 72, 96]
    cur = currentSize() or 16
    def _cbvwl1_4(s):
        return s > cur
    def _cbvwl1_5(s):
        return s < cur
    next = steps.find(_cbvwl1_4) if (d > 0) else steps.slice().reverse().find(_cbvwl1_5)
    if not next:
        next = (cur + 8) if (d > 0) else Math.max(6, cur - 2)
    setSize(next)
def currentWeight():
    cs = selComputed()
    if not cs:
        return None
    w = 700 if (cs.fontWeight == "bold") else (400 if (cs.fontWeight == "normal") else parseInt(cs.fontWeight, 10))
    return String(Math.min(900, Math.max(300, Math.round(w / 100) * 100)))
lastColor = "#e11d48"
COLORS = ["#000000", "#334155", "#64748b", "#ffffff", "#dc2626", "#ea580c", "#d97706", "#ca8a04", "#16a34a", "#059669", "#0891b2", "#0284c7", "#2563eb", "#7c3aed", "#c026d3", "#db2777"]
def applyColor(c):
    lastColor = c
    try:
        document.execCommand("foreColor", False, c)
    except Exception as e:
        pass
    save()
def colorMenu():
    def _cbvwl1_6(c):
        def _cbvwl1_7():
            applyColor(c)
        return {"color": c, "title": c, "run": _cbvwl1_7}
    def _cbvwl1_8():
        if (typeof(fmtResetColor)) == "function":
            fmtResetColor("foreColor")
        save()
    return [{"header": "Font Color"}, {"swatches": COLORS.map(_cbvwl1_6)}, {"sep": True}, {"label": "Automatic (inherit)", "icon": "reset", "run": _cbvwl1_8}, {"label": "More Colors…", "icon": "palette", "run": moreColors}]
def moreColors():
    inp = document.createElement("input")
    inp.type = "color"
    inp.value = lastColor
    inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
    document.body.appendChild(inp)
    def _cbvwl1_9():
        OS.restoreSelection()
        applyColor(inp.value)
        inp.remove()
    inp.addEventListener("change", _cbvwl1_9)
    def _cbvwl1_10():
        def _cbvwl1_11():
            inp.remove()
        setTimeout(_cbvwl1_11, 400)
    inp.addEventListener("blur", _cbvwl1_10)
    inp.click()
# underline, wavy underline and strikethrough each remember the color last picked from their arrow (null = the text's own color)
# the Annotate / Draw ink colors (the same ones the [R] [O] [GL]... codes mean)
INK = [["Red", "#ef4444"], ["Orange", "#f97316"], ["Gold", "#ea9f08"], ["Yellow", "#ead708"], ["Lime", "#84cc16"], ["Green", "#10b981"], ["Turquoise", "#30e5cd"], ["Teal", "#06b6d4"], ["Cyan", "#30d3e5"], ["Blue", "#3b82f6"], ["Purple", "#a855f7"], ["Pink", "#ec4899"], ["Slate", "#b4b4b4"]]
lastDeco = {"u": None, "w": None, "s": None}
def decoRun(kind):
    if MORE().decorate:
        MORE().decorate(kind, lastDeco[kind], True)
    else:
        fmt("strikethrough" if (kind == "s") else "underline")
def decoPick(kind, c):
    lastDeco[kind] = c or None
    if MORE().decorate:
        MORE().decorate(kind, c or "")
def decoMenu(kind, title):
    def _cbvwl1_12(c):
        def _cbvwl1_13():
            decoPick(kind, c[1])
        return {"color": c[1], "title": c[0], "run": _cbvwl1_13}
    def _cbvwl1_14():
        decoPick(kind, None)
    def _cbvwl1_15():
        inp = document.createElement("input")
        inp.type = "color"
        inp.value = lastDeco[kind] or "#e11d48"
        inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
        document.body.appendChild(inp)
        def _cbvwl1_16():
            OS.restoreSelection()
            decoPick(kind, inp.value)
            inp.remove()
        inp.addEventListener("change", _cbvwl1_16)
        def _cbvwl1_17():
            def _cbvwl1_18():
                inp.remove()
            setTimeout(_cbvwl1_18, 400)
        inp.addEventListener("blur", _cbvwl1_17)
        inp.click()
    return [{"header": title}, {"swatches": INK.map(_cbvwl1_12)}, {"sep": True}, {"label": "Automatic (the text color)", "icon": "reset", "run": _cbvwl1_14}, {"label": "More Colors…", "icon": "palette", "run": _cbvwl1_15}]
def swatchMenu(title, list, applyFn, swCls):
    def _cbvwl1_19(s):
        def _cbvwl1_20():
            applyFn(s.cls)
            save()
        return {"cls": (swCls + " ") + s.cls, "html": "Aa", "title": s.label, "run": _cbvwl1_20}
    return [{"header": title}, {"cols": 5, "cls": "wo-sw-grid", "swatches": list.map(_cbvwl1_19)}]
# ---------- Gel Chips: the Bubble Chip's cousins. An icon grid of the styles; pick one to see its color variants
# (live previews), pick a color to apply it just like Gel Orbs and Gel Bubbles do! ----------
def _cbvwl1_21(inner):
    return ("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" width=\"26\" height=\"26\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + inner) + "</svg>"
CHIP_SVG = _cbvwl1_21
CHIP_FAMILIES = [{"id": "pill", "name": "Gloss Pill", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7.5\" width=\"19\" height=\"9\" rx=\"4.5\"/><path d=\"M7 10.8h6\" stroke-width=\"2\"/>")}, {"id": "flag", "name": "Gel Flag", "icon": CHIP_SVG("<path d=\"M3 6.5h18l-3.2 5.5 3.2 5.5H3z\"/><path d=\"M6.5 10h6\" stroke-width=\"2\"/>")}, {"id": "tab", "name": "Gel Tab", "icon": CHIP_SVG("<path d=\"M3 18.5v-9a3.5 3.5 0 0 1 3.5-3.5h11A3.5 3.5 0 0 1 21 9.5v9z\"/><path d=\"M7 10h6\" stroke-width=\"2\"/>")}, {"id": "drop", "name": "Gel Drop", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"5\"/><ellipse cx=\"16.8\" cy=\"14.6\" rx=\"2\" ry=\"1\" stroke-width=\"1.5\"/>")}, {"id": "split", "name": "Gel Split", "icon": CHIP_SVG("<rect x=\"3\" y=\"4.5\" width=\"15\" height=\"11\" rx=\"3\"/><path d=\"M6.5 19.5H21V9\"/>")}, {"id": "lens", "name": "Gel Lens", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"6\"/><path d=\"M10 8L7.5 16M14.5 8L12 16\" stroke-width=\"1.5\"/>")}, {"id": "speech", "name": "Speech Bubble", "icon": CHIP_SVG("<path d=\"M5.5 4.5h13a2.5 2.5 0 0 1 2.5 2.5v6.5a2.5 2.5 0 0 1-2.5 2.5H11l-4.5 4v-4h-1A2.5 2.5 0 0 1 3 13.5V7a2.5 2.5 0 0 1 2.5-2.5z\"/>")}, {"id": "logo", "name": "Logo Chip", "icon": CHIP_SVG("<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"5\"/><path d=\"M8.2 9.5A4.2 4.2 0 0 1 12 7.4\" stroke-width=\"2\"/>")}, {"id": "aero", "name": "Aero Chip", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><path d=\"M5.5 10.5h13\" stroke-width=\"1.4\" opacity=\".7\"/>")}, {"id": "pop", "name": "Gel Pop", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><circle cx=\"7\" cy=\"10.5\" r=\"1.3\"/><circle cx=\"16.5\" cy=\"14\" r=\"1\"/>")}, {"id": "keyline", "name": "Gel Keyline", "icon": CHIP_SVG("<rect x=\"3\" y=\"6.5\" width=\"18\" height=\"11\" rx=\"2.5\"/><rect x=\"5.2\" y=\"8.7\" width=\"13.6\" height=\"6.6\" rx=\"1.2\" stroke-width=\"1.2\"/>")}, {"id": "leaf", "name": "Gel Leaf", "icon": CHIP_SVG("<path d=\"M3 17.5V10a4 4 0 0 1 4-4h12.5v8a4 4 0 0 1-4 4z\"/><path d=\"M6.5 14.5l5-4\" stroke-width=\"1.4\"/>")}, {"id": "sachet", "name": "Gel Sachet", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"6.5\" width=\"19\" height=\"11\" rx=\"3.5\"/><path d=\"M6 10.5h12\" stroke-width=\"1.4\" opacity=\".7\"/>")}, {"id": "marble", "name": "Gel Marble", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"7\" width=\"19\" height=\"10\" rx=\"5\"/><ellipse cx=\"12\" cy=\"12\" rx=\"5.5\" ry=\"2\" stroke-width=\"1.3\"/>")}, {"id": "sorbet", "name": "Gel Sorbet", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M5 15.5h14\" stroke-width=\"1.3\" opacity=\".6\"/>")}, {"id": "aurora", "name": "Gel Aurora", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M5 16l5-6 4 3 5-5\" stroke-width=\"1.4\"/>")}, {"id": "sweep", "name": "Gel Sweep", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M3 9v6\" stroke-width=\"3.2\"/>")}, {"id": "stripey", "name": "Gel Stripey", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><path d=\"M8 18l5-12M13 18l5-12\" stroke-width=\"1.3\"/>")}, {"id": "dotty", "name": "Gel Dotty", "icon": CHIP_SVG("<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"3.5\"/><circle cx=\"8\" cy=\"10\" r=\".9\"/><circle cx=\"12\" cy=\"14\" r=\".9\"/><circle cx=\"16\" cy=\"10\" r=\".9\"/>")}, {"id": "cushion", "name": "Gel Cushion", "icon": CHIP_SVG("<rect x=\"2.5\" y=\"5.5\" width=\"19\" height=\"13\" rx=\"4.5\"/><rect x=\"5\" y=\"8\" width=\"14\" height=\"8\" rx=\"2.5\" stroke-width=\"1.2\"/>")}]
CHIP_COLORS = [["red", "Red"], ["orange", "Orange"], ["gold", "Gold"], ["yellow", "Yellow"], ["lime", "Lime"], ["green", "Green"], ["turquoise", "Turquoise"], ["teal", "Teal"], ["cyan", "Cyan"], ["blue", "Blue"], ["purple", "Purple"], ["pink", "Pink"], ["white", "White"], ["fog", "Fog"], ["slate", "Slate"], ["black", "Black"]]
OS.icons.chips = "<rect x=\"2\" y=\"3\" width=\"13\" height=\"8\" rx=\"4\"/><path d=\"M6 11v3.2l3.2-3.2\"/><rect x=\"9\" y=\"13.5\" width=\"13\" height=\"7\" rx=\"3.5\"/>"
def chipsMenu():
    wrap = document.createElement("div")
    wrap.className = "bb-chipmenu"
    # (keeps the text selection in the note while you click around in the menu)
    def _cbvwl1_22(e):
        e.preventDefault()
    wrap.addEventListener("mousedown", _cbvwl1_22)
    def head(text, back):
        const h = document.createElement("div")
        h.className = "bb-chipmenu-head"
        if back:
            const b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chipmenu-back"
            b.textContent = "‹ Styles"
            def _cbvwl1_23(e):
                e.stopPropagation()
                showFamilies()
            b.addEventListener("click", _cbvwl1_23)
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
        def _cbvwl1_24(f):
            b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chip-fam"
            b.title = f.name
            b.innerHTML = ((f.icon + "<span>") + f.name) + "</span>"
            def _cbvwl1_25(e):
                e.stopPropagation()
                showColors(f)
            b.addEventListener("click", _cbvwl1_25)
            # (the button is replaced during the click, so the shell must not see it as a click outside the menu)
            grid.appendChild(b)
        CHIP_FAMILIES.forEach(_cbvwl1_24)
        wrap.appendChild(grid)
    def showColors(f):
        wrap.innerHTML = ""
        head(f.name, True)
        grid = document.createElement("div")
        grid.className = "bb-chip-cols"
        def _cbvwl1_26(c):
            cls = (((("gel-" + f.id) + "-chip gel-") + f.id) + "-") + c[0]
            b = document.createElement("button")
            b.type = "button"
            b.className = "bb-chip-col"
            b.title = (f.name + " ") + c[1]
            # the real chip, so you see exactly what you get
            chip = document.createElement("span")
            chip.className = cls
            chip.textContent = "Aa"
            chip.style.margin = "0"
            b.appendChild(chip)
            nm = document.createElement("small")
            nm.textContent = c[1]
            b.appendChild(nm)
            def _cbvwl1_27():
                OS.closeMenu()
                if (typeof(fmtApplyAqua)) == "function":
                    fmtApplyAqua(cls)
                save()
            b.addEventListener("click", _cbvwl1_27)
            grid.appendChild(b)
        CHIP_COLORS.forEach(_cbvwl1_26)
        wrap.appendChild(grid)
    showFamilies()
    return [{"node": wrap}]
def setBlock(kind):
    map = {"p": "div", "h1": "h1", "h2": "h2", "h3": "h3", "quote": "blockquote", "code": "pre"}
    blk = topBlock()
    # Toggle back to Normal when it is already that style!
    if (blk and (kind != "p")) and (blk.tagName == map[kind].toUpperCase()):
        kind = "p"
    # Every line is its own box now, so the box itself changes tag (not a nested element)!
    if window.KdBlockEditor and window.KdBlockEditor.setBlock(map[kind], {"h1": "header-1", "h2": "header-2", "h3": "header-3", "quote": "blockquote-list"}[kind]):
        save()
        try:
            if (typeof(kdRenderOutline)) == "function":
                kdRenderOutline()
        except Exception as e:
            pass
        return
    try:
        document.execCommand("formatBlock", False, ("<" + map[kind]) + ">")
    except Exception as e:
        pass
    blk = topBlock()
    if blk:
        const cls = {"h1": "header-1", "h2": "header-2", "h3": "header-3", "quote": "blockquote-list"}[kind]
        blk.removeAttribute("class")
        if cls:
            blk.className = cls
    save()
    try:
        if (typeof(kdRenderOutline)) == "function":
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
    l = (n and n.closest) and n.closest("ul, ol")
    if (l and ed.contains(l)) and (l.tagName == "UL"):
        l.classList.add("bulleted-list")
    save()
def align(a):
    if (typeof(fmtAlignBlocks)) == "function":
        fmtAlignBlocks(a)
def currentAlign():
    cs = selComputed()
    if not cs:
        return "left"
    t = cs.textAlign
    return "left" if (t == "start") else ("right" if (t == "end") else t)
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
        const t = await navigator.clipboard.readText()
        OS.restoreSelection()
        document.execCommand("insertText", False, t)
        save()
    except Exception as e:
        OS.toast("Press ⌘V (Ctrl+V) to paste: the browser blocks the Paste button here!")
async def insertLink():
    s = window.getSelection()
    text = s.toString() if hasSelection() else ""
    range = s.getRangeAt(0).cloneRange() if ((s and s.rangeCount) and ed.contains(s.anchorNode)) else None
    url = await OS.prompt("Insert Link", "Address (URL)", "https://", "Insert")
    if (not url) or (url == "https://"):
        return
    if not regex("^(https?:|mailto:)", "i").test(url):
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
    elif (typeof(fmtInsertNodeAtCaret)) == "function":
        fmtInsertNodeAtCaret(a)
    else:
        ed.appendChild(a)
        save()
# Insert > Badge: pick the words, color, style and icon, with a live preview; it goes in as {badge Words | color | style | icon}
def badgePicker():
    KN = window.KeydownNext
    if (not KN) or (not KN.BADGE_STYLES):
        OS.toast("Badges need the newest Keydown, please reload!")
        return
    cur = {"text": "New", "color": "blue", "style": "soft", "icon": "star", "radius": "", "size": "md", "notext": False}
    wrap = document.createElement("div")
    wrap.className = "wo-badge-dlg"
    def _cbvwl1_28(c):
        return ((((("<button type=\"button\" class=\"wo-bd-sw\" data-c=\"" + c) + "\" title=\"") + c) + "\" style=\"background:") + KN.BADGE_COLORS[c][0]) + "\"></button>"
    swatches = Object.keys(KN.BADGE_COLORS).map(_cbvwl1_28).join("")
    def _cbvwl1_29(s2):
        return (((("<option value=\"" + s2) + "\">") + s2.charAt(0).toUpperCase()) + s2.slice(1)) + "</option>"
    styles = KN.BADGE_STYLES.map(_cbvwl1_29).join("")
    def _cbvwl1_30(i):
        return ((((("<button type=\"button\" class=\"wo-bd-ic\" data-i=\"" + i) + "\" title=\"") + i) + "\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">") + KN.BADGE_ICONS[i]) + "</svg></button>"
    icons = ["<button type=\"button\" class=\"wo-bd-ic\" data-i=\"\" title=\"No icon\">∅</button>"].concat(Object.keys(KN.BADGE_ICONS).map(_cbvwl1_30)).join("")
    wrap.innerHTML = (((((((((((("<div class=\"wo-bd-prev\"></div>" + "<label class=\"os-field\"><span>Words</span><input class=\"os-dlg-input wo-bd-text\" spellcheck=\"false\" maxlength=\"40\"></label>") + "<label class=\"os-field wo-bd-nt\"><span>Text</span><span class=\"wo-bd-chk\"><input type=\"checkbox\" class=\"wo-bd-notext\"> No text, just the icon</span></label>") + "<div class=\"os-field\"><span>Color</span><div class=\"wo-bd-row\">") + swatches) + "<input type=\"color\" class=\"wo-bd-custom\" value=\"#2563eb\" title=\"Any color\"></div></div>") + "<label class=\"os-field\"><span>Style</span><select class=\"os-dlg-input wo-bd-style\">") + styles) + "</select></label>") + "<label class=\"os-field\"><span>Size</span><select class=\"os-dlg-input wo-bd-size\"><option value=\"xs\">Tiny</option><option value=\"sm\">Small</option><option value=\"md\" selected>Normal (fits the text)</option><option value=\"lg\">Large</option><option value=\"xl\">Extra large</option><option value=\"xxl\">Huge</option></select></label>") + "<label class=\"os-field\"><span>Corners</span><select class=\"os-dlg-input wo-bd-radius\"><option value=\"\">Default for the style</option><option value=\"sharp\">Sharp</option><option value=\"3px\">Slightly rounded</option><option value=\"6px\">Rounded</option><option value=\"10px\">Very rounded</option><option value=\"round\">Pill or circle</option></select></label>") + "<div class=\"os-field\"><span>Icon</span><div class=\"wo-bd-row wo-bd-icons\">") + icons) + "</div></div>"
    st = document.createElement("style")
    st.textContent = (".wo-badge-dlg{display:flex;flex-direction:column;gap:12px;min-width:320px;max-width:420px}.wo-bd-prev{display:flex;align-items:center;justify-content:center;min-height:54px;border:1.5px dashed var(--os-ribbon-line,#ddd);border-radius:12px;font-size:20px;color:#111}" + ".wo-bd-row{display:flex;flex-wrap:wrap;gap:6px;align-items:center}.wo-bd-sw{width:24px;height:24px;border-radius:50%;border:2px solid #fff;box-shadow:0 0 0 1px rgba(0,0,0,.25);cursor:pointer;padding:0}.wo-bd-sw.on{box-shadow:0 0 0 2.5px var(--os-accent,#2563eb)}") + ".wo-bd-custom{width:28px;height:28px;padding:0;border:0;background:none;cursor:pointer}.wo-bd-chk{display:flex;align-items:center;gap:8px;font-size:13px}.wo-bd-icons{max-height:150px;overflow:auto}.wo-bd-ic{width:32px;height:32px;display:inline-flex;align-items:center;justify-content:center;border-radius:9px;border:1.5px solid var(--os-ribbon-line,#ddd);background:transparent;color:inherit;cursor:pointer;padding:0}.wo-bd-ic svg{width:18px;height:18px}.wo-bd-ic.on{border-color:var(--os-accent,#2563eb);background:var(--os-hover,#eef)}"
    wrap.appendChild(st)
    def _cbvwl1_31():
        parts = ["" if (cur.notext and cur.icon) else (cur.text or "Badge"), cur.color, cur.style]
        if cur.icon:
            parts.push(cur.icon)
        if cur.radius:
            parts.push(cur.radius)
        if cur.size and (cur.size != "md"):
            parts.push(cur.size)
        return ("{badge " + parts.join(" | ")) + "}"
    source = _cbvwl1_31
    def _cbvwl1_32():
        prev = wrap.querySelector(".wo-bd-prev")
        prev.textContent = source()
        try:
            KN.apply(prev)
        except Exception as e:
            pass
        def _cbvwl1_33(b):
            b.classList.toggle("on", b.dataset.c == cur.color)
        wrap.querySelectorAll(".wo-bd-sw").forEach(_cbvwl1_33)
        def _cbvwl1_34(b):
            b.classList.toggle("on", b.dataset.i == cur.icon)
        wrap.querySelectorAll(".wo-bd-ic").forEach(_cbvwl1_34)
    draw = _cbvwl1_32
    wrap.querySelector(".wo-bd-text").value = cur.text
    wrap.querySelector(".wo-bd-style").value = cur.style
    def _cbvwl1_35(e):
        if e.target.classList.contains("wo-bd-text"):
            cur.text = e.target.value.replace(regex("[{}|\\n]", "g"), " ")
        elif e.target.classList.contains("wo-bd-style"):
            cur.style = e.target.value
        elif e.target.classList.contains("wo-bd-custom"):
            cur.color = e.target.value
        elif e.target.classList.contains("wo-bd-radius"):
            cur.radius = e.target.value
        elif e.target.classList.contains("wo-bd-size"):
            cur.size = e.target.value
        elif e.target.classList.contains("wo-bd-notext"):
            cur.notext = e.target.checked
            wrap.querySelector(".wo-bd-text").disabled = cur.notext
        draw()
    wrap.addEventListener("input", _cbvwl1_35)
    def _cbvwl1_36(e):
        sw = e.target.closest(".wo-bd-sw")
        ic = e.target.closest(".wo-bd-ic")
        if sw:
            cur.color = sw.dataset.c
        if ic:
            cur.icon = ic.dataset.i
        if sw or ic:
            draw()
    wrap.addEventListener("click", _cbvwl1_36)
    draw()
    def _cbvwl1_37():
        if window.WriteoutTemplates:
            window.WriteoutTemplates.insertSource(source() + " ")
        return True
    OS.dialog("Insert a Badge", wrap, [{"label": "Cancel", "value": False}, {"label": "Insert", "primary": True, "value": _cbvwl1_37}])
def insertKind(k):
    if (typeof(runInsertKind)) == "function":
        runInsertKind(k)
# New Page adds a real page: a page break, so the text after it starts on a fresh sheet (Ctrl/Cmd+Enter does the same)
def newPage():
    line = kdInsertPageBreak() if ((typeof(kdInsertPageBreak)) == "function") else None
    save()
    paginateSoon()
    def _cbvwl1_38():
        paginate()
        OS.sync()
        try:
            if line and line.scrollIntoView:
                line.scrollIntoView({"block": "center", "behavior": "smooth"})
        except Exception as e:
            pass
        OS.toast(("Page " + currentPage()) + "!")
    setTimeout(_cbvwl1_38, 60)
# ---------- Find & Replace ----------
def textNodes():
    out = []
    w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT)
    let n
    js(r"""while ((n = w.nextNode())) out.push(n);""")
    return out
def findDialog(withReplace):
    box = document.createElement("div")
    box.innerHTML = (("<label class=\"os-field\"><span>Find what</span><input class=\"os-dlg-input\" id=\"wo-find-q\" spellcheck=\"false\"></label>" + "<label class=\"os-field\"><span>Replace with</span><input class=\"os-dlg-input\" id=\"wo-find-r\" spellcheck=\"false\"></label>") + "<label class=\"os-check\" style=\"margin-top:4px\"><input type=\"checkbox\" id=\"wo-find-case\"><span>Match case</span></label>") + "<p class=\"os-dlg-text\" id=\"wo-find-msg\" style=\"color:var(--os-dim);font-size:12px\">Type a word, then Find Next or Replace All!</p>"
    if not withReplace:
        box.children[1].style.display = "none"
    lastNode = None
    lastEnd = 0
    def _cbvwl1_39(t):
        box.querySelector("#wo-find-msg").textContent = t
    msg = _cbvwl1_39
    def _cbvwl1_40():
        q = box.querySelector("#wo-find-q").value
        if not q:
            msg("Type something to find first!")
            return
        mc = box.querySelector("#wo-find-case").checked
        nodes = textNodes()
        start = nodes.indexOf(lastNode) if lastNode else 0
        if start < 0:
            start = 0
        cfor let pass_ = 0; pass_ < 2; pass_ += 1:
            cfor let i = start if (pass_ == 0) else 0; i < nodes.length; i += 1:
                const v = nodes[i].nodeValue if mc else nodes[i].nodeValue.toLowerCase()
                const from_ = lastEnd if ((pass_ == 0) and (nodes[i] == lastNode)) else 0
                const at = v.indexOf(q if mc else q.toLowerCase(), from_)
                if at != (-1):
                    lastNode = nodes[i]
                    lastEnd = at + q.length
                    const r = document.createRange()
                    r.setStart(nodes[i], at)
                    r.setEnd(nodes[i], at + q.length)
                    const s = window.getSelection()
                    s.removeAllRanges()
                    s.addRange(r)
                    const rect = r.getBoundingClientRect()
                    const sc = document.querySelector(".canvas-scrollbox")
                    if sc and rect:
                        const sr = sc.getBoundingClientRect()
                        if (rect.top < (sr.top + 40)) or (rect.bottom > (sr.bottom - 40)):
                            sc.scrollTop += (rect.top - sr.top) - (sr.height / 3)
                    msg("Found it! Press Find Next for the next one!")
                    return
            lastNode = None
            lastEnd = 0
        msg(("No matches for \"" + q) + "\"!")
    findNext = _cbvwl1_40
    def _cbvwl1_41():
        q = box.querySelector("#wo-find-q").value
        rep = box.querySelector("#wo-find-r").value
        if not q:
            msg("Type something to find first!")
            return
        mc = box.querySelector("#wo-find-case").checked
        re = new RegExp(q.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&"), "g" if mc else "gi")
        count = 0
        def _cbvwl1_42(n):
            v = n.nodeValue
            def _cbvwl1_43():
                count += 1
                return rep
            nv = v.replace(re, _cbvwl1_43)
            if nv != v:
                n.nodeValue = nv
        textNodes().forEach(_cbvwl1_42)
        save()
        msg((((("Replaced " + count) + " match") + ("" if (count == 1) else "es")) + "!") if count else (("No matches for \"" + q) + "\"!"))
        paginateSoon()
    replaceAll = _cbvwl1_41
    # Find Next / Replace All keep the dialog open for repeated presses!
    btns = [{"label": "Close", "value": None}]
    if withReplace:
        btns.push({"label": "Replace All", "keep": True, "value": replaceAll})
    btns.push({"label": "Find Next", "primary": True, "keep": True, "value": findNext})
    OS.dialog("Find and Replace" if withReplace else "Find", box, btns)
# ---------- Word count ----------
def stats():
    text = ed.innerText or ""
    words = (text.match(regex("[^\\s]+", "g")) or []).length
    chars = text.replace(regex("\\n", "g"), "").length
    charsNoSpace = text.replace(regex("\\s", "g"), "").length
    def _cbvwl1_44(n):
        return (n.textContent or "").trim()
    paras = [].filter.call(ed.childNodes, _cbvwl1_44).length
    return {"words": words, "chars": chars, "charsNoSpace": charsNoSpace, "paras": paras, "read": Math.max(1, Math.round(words / 230))}
# --- Keydown: Un-format shows every tag as plain text, so formatting mistakes are easy to spot;
# Re-format formats the whole page again and checks it for tags that could not be formatted! ---
def kdCanvas():
    return document.getElementById("wysiwyg-canvas")
def kdAfterChange():
    try:
        if (typeof(kdHydrateInteractions)) == "function":
            kdHydrateInteractions()
    except Exception as e:
        pass
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
    try:
        if (typeof(kdRenderOutline)) == "function":
            kdRenderOutline()
    except Exception as e:
        pass
# Un-format, like Re-format, takes in every page tab (the others off-screen, saved back into their tabs)
def eachOtherPage(fn):
    changed = 0
    total = 0
    if (((typeof(kdTabs)) == "undefined") or (not Array.isArray(kdTabs))) or ((typeof(kdActiveTab)) != "function"):
        return {"pages": 0, "total": 0, "problems": []}
    act = kdActiveTab()
    problems = []
    box = document.createElement("div")
    box.setAttribute("contenteditable", "false")
    box.setAttribute("aria-hidden", "true")
    box.style.cssText = "position:absolute;left:-100000px;top:0;width:800px;visibility:hidden;pointer-events:none"
    document.body.appendChild(box)
    try:
        def _cbvwl1_45(t):
            if ((not t) or (t == act)) or (not t.html):
                return
            box.innerHTML = t.html
            r = fn(box, t)
            if (typeof(r)) == "number":
                total += r
            elif r and r.problems:
                def _cbvwl1_46(p):
                    problems.push({"tag": p.tag, "line": p.line, "page": t.name})
                r.problems.forEach(_cbvwl1_46)
            if box.innerHTML != t.html:
                t.html = box.innerHTML
                changed += 1
        kdTabs.forEach(_cbvwl1_45)
    except Exception as e:
        pass
    box.remove()
    if changed:
        try:
            kdSaveTabs()
        except Exception as e:
            pass
    try:
        if (typeof(kdRenderTabs)) == "function":
            kdRenderTabs()
    except Exception as e:
        pass
    return {"pages": changed, "total": total, "problems": problems}
def unformatDoc():
    if (not window.kdDoc) or (not kdCanvas()):
        return
    def _cbvwl1_47(box):
        return kdDoc.unformat(box)
    others = eachOtherPage(_cbvwl1_47)
    n = kdDoc.unformat(kdCanvas()) + others.total
    kdAfterChange()
    many = (((typeof(kdTabs)) != "undefined") and Array.isArray(kdTabs)) and (kdTabs.length > 1)
    OS.toast(((((("Un-formatted " + n) + " piece") + ("" if (n == 1) else "s")) + (((" on all " + kdTabs.length) + " pages") if many else "")) + "! Fix any mistakes, then press Re-format!") if n else (("There is no Keydown formatting " + ("on any page" if many else "on this page")) + "!"))
# Re-format formats EVERY page tab: the open one on screen, the others off-screen, saved back into their tabs!
def reformatOtherPages():
    def _cbvwl1_48(box):
        return kdDoc.reformat(box)
    return eachOtherPage(_cbvwl1_48)
def reformatDoc():
    if (not window.kdDoc) or (not kdCanvas()):
        return
    # the other pages first, so the red underlines that stay on screen belong to the open page
    others = reformatOtherPages()
    r = kdDoc.reformat(kdCanvas())
    kdAfterChange()
    many = (((typeof(kdTabs)) != "undefined") and Array.isArray(kdTabs)) and (kdTabs.length > 1)
    here = kdActiveTab().name if (((typeof(kdActiveTab)) == "function") and kdActiveTab()) else "this page"
    def _cbvwl1_49(p):
        return {"tag": p.tag, "line": p.line, "page": here}
    all = r.problems.map(_cbvwl1_49).concat(others.problems)
    if r.errors and r.errors.length:
        OS.dialog("Re-format hit a problem", ((((("<p class=\"os-dlg-text\">Re-format formatted everything it could, but " + r.errors.length) + " part") + ("" if (r.errors.length == 1) else "s")) + " of this page hit an error! Please send this to Claude:</p><pre class=\"os-dlg-text\" style=\"white-space:pre-wrap;max-height:200px;overflow:auto;font-size:11px\">") + OS.esc(r.errors.slice(0, 5).join("\n"))) + "</pre>", [{"label": "Got it!", "primary": True, "value": True}])
        return
    if r.skipped and r.skipped.length:
        def _cbvwl1_50(k):
            return ((("<li><code>" + OS.esc(k.text)) + "</code><br>because ") + OS.esc(k.why)) + "</li>"
        OS.dialog("Some text was left alone", ((((("<p class=\"os-dlg-text\">Re-format did not touch " + r.skipped.length) + " piece") + ("" if (r.skipped.length == 1) else "s")) + " of text with Keydown in them, on purpose. Here is why (if that looks wrong, send this list to Claude!):</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px;font-size:12px\">") + r.skipped.map(_cbvwl1_50).join("")) + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
        return
    if not all.length:
        OS.toast((("Formatted all " + kdTabs.length) + " pages, and every Keydown tag checks out!") if many else "Formatted the whole page, and every Keydown tag checks out!")
        return
    def _cbvwl1_51(p):
        return ((((("<li>" + ((("<b>" + OS.esc(p.page)) + ":</b> ") if many else "")) + "<code>") + OS.esc(p.tag)) + "</code> in “") + OS.esc(p.line)) + "”</li>"
    OS.dialog("Keydown check", ((((((("<p class=\"os-dlg-text\">" + all.length) + " tag") + (" could" if (all.length == 1) else "s could")) + " not be formatted!") + (" The ones on this page are underlined in red." if r.problems.length else "")) + " A closing tag may be missing or mistyped:</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px\">") + all.slice(0, 50).map(_cbvwl1_51).join("")) + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
def wordCount():
    s = stats()
    def _cbvwl1_52(a, b):
        return ((("<tr><td>" + a) + "</td><td><b>") + b.toLocaleString()) + "</b></td></tr>"
    row = _cbvwl1_52
    OS.dialog("Word Count", (((((("<table class=\"wo-wc\">" + row("Pages", pageCount)) + row("Words", s.words)) + row("Characters (no spaces)", s.charsNoSpace)) + row("Characters (with spaces)", s.chars)) + row("Paragraphs", s.paras)) + row("Reading time (minutes)", s.read)) + "</table>")
# ---------- Zoom ----------
def setZoom(z):
    prefs.zoom = Math.max(0.5, Math.min(2, Math.round(z * 100) / 100))
    savePrefs()
    applyView()
def fitWidth():
    sc = document.querySelector(".canvas-scrollbox")
    w = pageDims().w + 60
    if sc:
        setZoom(Math.max(0.5, Math.min(2, (sc.clientWidth - 20) / w)))
# ---------- Pages (Print Layout) ----------
zoomer = None
sheets = None
ruleStyle = None
pageCount = 1
sheetBg = "#ffffff"
def pageDims():
    w = (((typeof(kdPageWidth)) == "function") and kdPageWidth()) or 0
    let h = (((typeof(kdPageHeight)) == "function") and kdPageHeight()) or 1056
    if not w:
        # KD Document size: Letter-shaped pages, turned for Landscape!
        const land = ((typeof(kdPageOrient)) != "undefined") and (kdPageOrient == "landscape")
        w = 1056 if land else 816
        h = 816 if land else 1056
    return {"w": w, "h": h}
def office():
    return document.body.classList.contains("os-office")
def pagesOn():
    return office() and (prefs.pages or printLayout())
def ensureWrap():
    if zoomer:
        return
    box = ed.parentElement
    zoomer = document.createElement("div")
    zoomer.id = "wo-zoomer"
    sheets = document.createElement("div")
    sheets.id = "wo-sheets"
    sheets.setAttribute("aria-hidden", "true")
    box.insertBefore(zoomer, ed)
    zoomer.appendChild(sheets)
    zoomer.appendChild(ed)
    ruleStyle = document.createElement("style")
    ruleStyle.id = "wo-page-rules"
    document.head.appendChild(ruleStyle)
# The page color follows the page setup
def captureSheetBg():
    had = document.body.classList.contains("wo-pages")
    if had:
        document.body.classList.remove("wo-pages")
    cs = getComputedStyle(ed)
    sheetBg = ((cs.backgroundImage + ", ") + cs.backgroundColor) if (cs.backgroundImage and (cs.backgroundImage != "none")) else cs.backgroundColor
    if (not sheetBg) or (sheetBg == "rgba(0, 0, 0, 0)"):
        sheetBg = "#ffffff"
    if had:
        document.body.classList.add("wo-pages")
    if zoomer:
        zoomer.style.setProperty("--wo-sheet-bg", sheetBg)
def applyView():
    ensureWrap()
    on = office()
    document.body.classList.toggle("wo-pages", pagesOn())
    document.body.classList.toggle("wo-web", on and (not pagesOn()))
    document.body.classList.toggle("wo-preview", previewing)
    document.body.classList.toggle("wo-nav-off", not prefs.nav)
    document.body.classList.toggle("wo-pane-on", not (not prefs.pane))
    document.body.classList.toggle("wo-focus", on and (not (not prefs.focus)))
    document.body.classList.toggle("wo-numbers", not (not prefs.numbers))
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    st = zoomer.style
    st.setProperty("--wo-pw", d.w + "px")
    st.setProperty("--wo-ph", d.h + "px")
    st.setProperty("--wo-gap", GAP + "px")
    st.setProperty("--wo-mt", m.t + "px")
    st.setProperty("--wo-mb", m.b + "px")
    st.setProperty("--wo-ms", m.s + "px")
    st.zoom = String(1 if printLayout() else prefs.zoom) if on else ""
    st.setProperty("--wo-print-fs", getComputedStyle(ed).fontSize)
    captureSheetBg()
    paginate()
    OS.sync()
def paginate():
    if not ruleStyle:
        return
    sheet = ruleStyle.sheet
    while sheet.cssRules.length:
        sheet.deleteRule(0)
    if not pagesOn():
        sheets.innerHTML = ""
        ed.style.removeProperty("--wo-min-h")
        pageCount = Math.max(1, Math.ceil((ed.scrollHeight or 1) / pageDims().h))
        pageList()
        return
    # measure the text on its own: the last page count's height must not hold the document open (or pages could never go away)
    zoomer.style.removeProperty("--wo-total-h")
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    H = d.h
    P = d.h + GAP
    box = ed.getBoundingClientRect()
    ratio = (box.height / (ed.offsetHeight or 1)) or 1
    top0 = box.top
    idx = 0
    lastBottom = m.t
    forceTop = None
    # forceTop: where the line after a page break must start
    kids = ed.children
    cfor let i = 0; i < kids.length; i += 1:
        const kid = kids[i]
        idx += 1
        const cs = getComputedStyle(kid)
        if ((cs.position == "absolute") or (cs.position == "fixed")) or (cs.display == "none"):
            continue
        const isList = regex("^(UL|OL)$", "").test(kid.tagName) and (kid.children.length > 1)
        const r = kid.getBoundingClientRect()
        const t = (r.top - top0) / ratio
        const b = (r.bottom - top0) / ratio
        const h = b - t
        const p = Math.max(0, Math.floor(t / P))
        const cTop = (p * P) + m.t
        const cBottom = ((p * P) + H) - m.b
        let target = None
        if forceTop is not null:
            if t < (forceTop - 0.5):
                target = forceTop
            # right after a page break: the top of the next page!
            forceTop = None
        if target is not null:
            # decided by the page break above
            pass
        elif t > (cBottom - 0.5):
            target = ((p + 1) * P) + m.t
        elif ((b > (cBottom + 0.5)) and (h <= ((H - m.t) - m.b))) and (not isList):
            target = ((p + 1) * P) + m.t
        elif (p > 0) and (t < (cTop - 0.5)):
            target = cTop
        # tucked into the top margin!
        if target is not null:
            const push = target - t
            const prev = kid.previousElementSibling
            const mt = parseFloat(cs.marginTop) or 0
            const pmb = (parseFloat(getComputedStyle(prev).marginBottom) or 0) if prev else 0
            const base = Math.max(mt, pmb) if prev else mt
            sheet.insertRule(((("#wysiwyg-canvas > :nth-child(" + idx) + ") { margin-top: ") + (base + push).toFixed(1)) + "px !important; }", sheet.cssRules.length)
            lastBottom = target + h
        else:
            lastBottom = Math.max(lastBottom, b)
        # a list is placed item by item: only the item that would cross the page edge moves to the next page (the whole list used to jump, leaving a big gap)
        if isList:
            cfor let j = 0; j < kid.children.length; j += 1:
                const li = kid.children[j]
                const lcs = getComputedStyle(li)
                if lcs.display == "none":
                    continue
                const lr = li.getBoundingClientRect()
                const lt = (lr.top - top0) / ratio
                const lb = (lr.bottom - top0) / ratio
                const lh = lb - lt
                const lp = Math.max(0, Math.floor(lt / P))
                const lcTop = (lp * P) + m.t
                const lcBottom = ((lp * P) + H) - m.b
                let lTarget = None
                if lt > (lcBottom - 0.5):
                    lTarget = ((lp + 1) * P) + m.t
                elif (lb > (lcBottom + 0.5)) and (lh <= ((H - m.t) - m.b)):
                    lTarget = ((lp + 1) * P) + m.t
                elif (lp > 0) and (lt < (lcTop - 0.5)):
                    lTarget = lcTop
                if lTarget is not null:
                    const lprev = li.previousElementSibling
                    const lmt = parseFloat(lcs.marginTop) or 0
                    const lpm = (parseFloat(getComputedStyle(lprev).marginBottom) or 0) if lprev else (parseFloat(getComputedStyle(kid).marginTop) or 0)
                    sheet.insertRule(((((("#wysiwyg-canvas > :nth-child(" + idx) + ") > :nth-child(") + (j + 1)) + ") { margin-top: ") + (Math.max(lmt, lpm) + (lTarget - lt)).toFixed(1)) + "px !important; }", sheet.cssRules.length)
                    lastBottom = lTarget + lh
                else:
                    lastBottom = Math.max(lastBottom, lb)
        # a page break: the next line starts on the page after the one this break sits on
        if kid.classList and kid.classList.contains("kd-pagebreak"):
            forceTop = ((Math.floor(((target if (target is not null) else t) + 1) / P) + 1) * P) + m.t
    # Bare text right inside the canvas still counts toward the height!
    contentH = Math.max(lastBottom, ((ed.scrollHeight or 0) - m.b) - 2)
    pageCount = Math.max(1, Math.floor((contentH - 1) / P) + 1)
    total = ((pageCount * P) - GAP) - (1 if printLayout() else 0)
    zoomer.style.setProperty("--wo-total-h", total + "px")
    if (sheets.children.length != pageCount) or (sheets._pitch != P):
        sheets._pitch = P
        let html = ""
        cfor let i = 0; i < pageCount; i += 1:
            html += ((("<div class=\"wo-sheet\" style=\"top:" + (i * P)) + "px\"><span class=\"wo-pnum\">") + (i + 1)) + "</span></div>"
        sheets.innerHTML = html
        if sheets._count and (pageCount > sheets._count):
            const last = sheets.lastElementChild
            if last:
                last.classList.add("wo-sheet-new")
        sheets._count = pageCount
    applyPageNumbers()
    pageList()
# ---------- the Pages list in the side pane: every page of the document, click to jump there ----------
# Page number formats: ::pagenumbers{style|start} sets how the numbers look from the page it sits on (none for front matter, roman, letters, Greek)
def pageLabel(fmt, n):
    up = regex("^upper-", "").test(fmt)
    base = fmt.replace(regex("^upper-", ""), "")
    s = ""
    if base == "none":
        return ""
    if base == "roman":
        if (n < 1) or (n > 3999):
            s = String(n)
        else:
            def _cbvwl1_53(r):
                while n >= r[1]:
                    s += r[0]
                    n -= r[1]
            [["m", 1000], ["cm", 900], ["d", 500], ["cd", 400], ["c", 100], ["xc", 90], ["l", 50], ["xl", 40], ["x", 10], ["ix", 9], ["v", 5], ["iv", 4], ["i", 1]].forEach(_cbvwl1_53)
    elif (base == "alpha") or (base == "greek"):
        const L = "abcdefghijklmnopqrstuvwxyz" if (base == "alpha") else "αβγδεζηθικλμνξοπρστυφχψω"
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
    def _cbvwl1_54(f):
        def _cbvwl1_55():
            insertKind("pagenums:" + f[0])
            if (f[0] != "none") and (not prefs.numbers):
                prefs.numbers = True
                savePrefs()
                applyView()
            paginateSoon()
            OS.toast(("Page numbers from this page: " + f[1]) + "!")
        return {"label": f[1], "run": _cbvwl1_55}
    return PAGE_NUMBER_FORMATS.map(_cbvwl1_54)
def applyPageNumbers():
    if not sheets:
        return
    box = ed.getBoundingClientRect()
    ratio = (box.height / (ed.offsetHeight or 1)) or 1
    P = pageDims().h + GAP
    marks = []
    def _cbvwl1_56(el):
        r = el.getBoundingClientRect()
        marks.push({"page": Math.max(0, Math.floor(((r.top - box.top) / ratio) / P)), "fmt": el.getAttribute("data-fmt") or "arabic", "start": parseInt(el.getAttribute("data-start"), 10) or 1})
    Array.from(ed.querySelectorAll(".kd-pagenums")).forEach(_cbvwl1_56)
    def _cbvwl1_57(a, b):
        return a.page - b.page
    marks.sort(_cbvwl1_57)
    def _cbvwl1_58(sh, p):
        cur = {"page": 0, "fmt": "arabic", "start": 1}
        def _cbvwl1_59(m):
            if m.page <= p:
                cur = m
        marks.forEach(_cbvwl1_59)
        span = sh.querySelector(".wo-pnum")
        if span:
            span.textContent = pageLabel(cur.fmt, cur.start + (p - cur.page))
    Array.from(sheets.children).forEach(_cbvwl1_58)
def pageList():
    const list = document.getElementById("doc-pages-list")
    if not list:
        return
    breaks = ed.querySelectorAll(".kd-pagebreak").length
    n = Math.max(pageCount, breaks + 1) if pagesOn() else (breaks + 1)
    # the page the caret is on: by the sheet it sits on, or (without sheets) by the page breaks above it
    here = 1
    if pagesOn():
        here = currentPage()
    else:
        const s = window.getSelection()
        if (s and s.rangeCount) and ed.contains(s.anchorNode):
            let top = s.anchorNode
            while top and (top.parentNode != ed):
                top = top.parentNode
            cfor let k = top and top.previousElementSibling; k; k = k.previousElementSibling:
                if k.classList.contains("kd-pagebreak"):
                    here += 1
    here = Math.min(here, n)
    key = (n + ":") + here
    if list._key == key:
        return
    list._key = key
    list.innerHTML = ""
    cfor let i = 1; i <= n; i += 1:
        const row = document.createElement("div")
        row.className = "tab-row"
        const b = document.createElement("button")
        b.type = "button"
        b.className = "outline-item" + (" active" if (i == here) else "")
        b.textContent = "Page " + i
        b.title = "Go to page " + i
        def _cbvwl1_60():
            goToPage(i)
        b.addEventListener("click", _cbvwl1_60)
        row.appendChild(b)
        list.appendChild(row)
    # a document with only its first tab has nothing to switch between: the Tabs list stays out of the way
    document.body.classList.toggle("wo-one-tab", document.querySelectorAll("#doc-tabs-list .tab-row").length <= 1)
def goToPage(i):
    if (pagesOn() and sheets) and sheets.children[i - 1]:
        sheets.children[i - 1].scrollIntoView({"block": "start", "behavior": "smooth"})
        return
    brs = ed.querySelectorAll(".kd-pagebreak")
    target = ed.firstElementChild if (i <= 1) else (brs[i - 2] and brs[i - 2].nextElementSibling)
    if target and target.scrollIntoView:
        target.scrollIntoView({"block": "start", "behavior": "smooth"})
paginateQueued = False
def paginateSoon():
    if paginateQueued:
        return
    paginateQueued = True
    def _cbvwl1_61():
        paginateQueued = False
        if office():
            paginate()
        OS.sync()
    requestAnimationFrame(_cbvwl1_61)
def currentPage():
    if not pagesOn():
        return 1
    s = window.getSelection()
    if ((not s) or (not s.rangeCount)) or (not ed.contains(s.anchorNode)):
        return 1
    r = s.getRangeAt(0).getBoundingClientRect()
    if (not r) or ((not r.height) and (not r.top)):
        const n = selNode()
        if n:
            r = n.getBoundingClientRect()
    box = ed.getBoundingClientRect()
    ratio = (box.height / (ed.offsetHeight or 1)) or 1
    y = (r.top - box.top) / ratio
    return Math.min(pageCount, Math.max(1, Math.floor(y / (pageDims().h + GAP)) + 1))
# Which page an element is on (Pages view), for the Table of Contents!
def _cbvwl1_62(el):
    if ((not pagesOn()) or (not el)) or (not el.getBoundingClientRect):
        return 1
    r = el.getBoundingClientRect()
    box = ed.getBoundingClientRect()
    ratio = (box.height / (ed.offsetHeight or 1)) or 1
    return Math.min(pageCount, Math.max(1, Math.floor(((r.top - box.top) / ratio) / (pageDims().h + GAP)) + 1))
window.WriteoutPages = {"pageOf": _cbvwl1_62}
def _cbvwl1_63():
    return window.WriteoutPlus or {}
PLUS = _cbvwl1_63
def _cbvwl1_64():
    return window.WriteoutMore or {}
MORE = _cbvwl1_64
def _cbvwl1_65():
    return window.WriteoutPro or {}
PRO = _cbvwl1_65
def setPagesView(on):
    prefs.pages = not (not on)
    savePrefs()
    applyView()
# Doxy's site view needs the continuous layout (no paper sheets), it turns it on and later puts the old choice back
def _cbvwl1_66(on):
    setPagesView(on)
def _cbvwl1_67():
    return not (not prefs.pages)
window.DoxyView = {"setPages": _cbvwl1_66, "isPages": _cbvwl1_67, "paginate": paginateSoon}
def setMargins(k):
    prefs.margins = k
    savePrefs()
    applyView()
    OS.toast(MARGINS[k].label + " margins!")
def setFocus(on):
    prefs.focus = not (not on)
    savePrefs()
    applyView()
    if on:
        OS.toast("Focus mode! Press Esc to bring the ribbon back!")
# ---------- Menus for Layout ----------
def sizeMenu():
    def _cbvwl1_68(s):
        def _cbvwl1_69():
            kdSetPageSize(s.id)
            applyView()
        return {"label": s.name, "hint": ((((Math.round((s.w / 96) * 100) / 100) + "\" × ") + (Math.round((s.h / 96) * 100) / 100)) + "\"") if s.w else "Letter-shaped pages", "icon": "size", "checked": kdPageSizeId == s.id, "run": _cbvwl1_69}
    return (KD_PAGE_SIZES if ((typeof(KD_PAGE_SIZES)) != "undefined") else []).map(_cbvwl1_68)
# Dark Document: the page turns dark (off / on / on with a slight tint of the current theme), with Dark Keydown for the chips and styles
def darkDocMenu():
    def _cbvwl1_70():
        kdApplyDarkDoc("off")
    def _cbvwl1_71():
        kdApplyDarkDoc("on")
    def _cbvwl1_72():
        kdApplyDarkDoc("tint")
    return [{"label": "Off", "checked": kdDarkDoc == "off", "run": _cbvwl1_70}, {"label": "On", "checked": kdDarkDoc == "on", "run": _cbvwl1_71}, {"label": "On, tinted to the theme", "checked": kdDarkDoc == "tint", "run": _cbvwl1_72}]
def orientMenu():
    def _cbvwl1_73(o):
        def _cbvwl1_74():
            kdSetOrient(o)
            applyView()
        return {"label": o[0].toUpperCase() + o.slice(1), "icon": "orientation", "checked": kdPageOrient == o, "run": _cbvwl1_74}
    return ["portrait", "landscape"].map(_cbvwl1_73)
def marginsMenu():
    def _cbvwl1_75(k):
        def _cbvwl1_76():
            setMargins(k)
        return {"label": MARGINS[k].label, "hint": MARGINS[k].hint, "icon": "margins", "checked": prefs.margins == k, "run": _cbvwl1_76}
    return Object.keys(MARGINS).map(_cbvwl1_75)
def zoomMenu():
    def _cbvwl1_77(z):
        def _cbvwl1_78():
            setZoom(z / 100)
        return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": _cbvwl1_78}
    return [50, 75, 90, 100, 125, 150, 200].map(_cbvwl1_77).concat([{"sep": True}, {"label": "Page Width", "icon": "web", "run": fitWidth}])
# ---------- Panes ----------
def togglePane(group):
    # the formatting part of the sidebar is gone; only Protect ('doc') and Note Info ('main') still open the panel
    if (group == "doc") or (group == "main"):
        prefs.pane = not (prefs.pane and (prefs.paneGroup == group))
        prefs.paneGroup = group
        try:
            if (typeof(fmtSetGroup)) == "function":
                fmtSetGroup(group)
        except Exception as e:
            pass
    else:
        prefs.pane = False
    savePrefs()
    applyView()
# ---------- File screen ----------
def greet():
    const h = new Date().getHours()
    return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
def statsLine():
    s = stats()
    return ((((pageCount + " page") + ("" if (pageCount == 1) else "s")) + " · ") + s.words.toLocaleString()) + " words · saves automatically in this browser!"
async def newDocument():
    def _cbvwl1_79(t):
        return t.html and t.html.replace(regex("<[^>]*>", "g"), "").trim()
    any = (kdTabs if ((typeof(kdTabs)) != "undefined") else []).some(_cbvwl1_79)
    if any and (not (await OS.confirm("New Document", "Start a fresh document? Every page in this one will be cleared (export a .kd first to keep it)!", "Start Fresh", True))):
        return
    if (typeof(kdFreshTabs)) == "function":
        kdFreshTabs()
    ed.innerHTML = ""
    try:
        kdRenderTabs()
        kdRenderOutline()
    except Exception as e:
        pass
    save()
    ed.focus()
    applyView()
    OS.toast("Fresh document, ready to write!")
DL = [["kd", ".KD document", "Every page, style and setting!", "save"], ["docx", "Word (.docx)", "Opens in Microsoft Word!", "file"], ["pdf", "PDF", "Via the print dialog!", "print"], ["odt", "OpenDocument (.odt)", "For LibreOffice!", "file"], ["txt", "Plain Text (.txt)", "Just the words!", "page"], ["epub", "EPUB e-book", "For e-readers!", "notebook"], ["jpeg", "JPEG image", "A snapshot of the page!", "image"], ["svg", "SVG image", "A vector snapshot!", "image"], ["web", "Web page (.zip)", "HTML + CSS!", "web"]]
def download(fmt):
    if (typeof(runDownloadFormat)) == "function":
        runDownloadFormat(fmt)
def _cbvwl1_80(b):
    b.innerHTML = ("<h1>" + greet()) + "!</h1>"
    b.appendChild(OS.bsCards([{"label": "Blank document", "hint": "Start fresh!", "preview": "<div class=\"os-card-prev wo-prev-blank\"></div>", "run": newDocument}, {"label": "New page", "hint": "Add a page to this document: the text after it starts on a fresh sheet!", "icon": "newDoc", "run": newPage}, {"label": "Open a .kd file", "hint": "Import a Writeout document!", "icon": "folder", "run": openFile}]))
    # every saved document lives right here on Home (rename, copy, delete, switch), like Bitbook!
    if window.RadiiDocs and RadiiDocs.mount:
        b.insertAdjacentHTML("beforeend", "<h2>Your documents</h2>")
        const box = document.createElement("div")
        box.className = "rd-embed"
        b.appendChild(box)
        RadiiDocs.mount(box)
    else:
        b.insertAdjacentHTML("beforeend", ((("<h2>This document</h2><div class=\"wo-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc((kdActiveTab() or {}).name or "Main")) + "</b><span>") + OS.esc(statsLine())) + "</span></div></div>")
def _cbvwl1_81(b):
    b.innerHTML = "<h1>New</h1>"
    b.appendChild(OS.bsCards([{"label": "Blank document", "hint": "Clears every page!", "preview": "<div class=\"os-card-prev wo-prev-blank\"></div>", "run": newDocument}, {"label": "New page", "hint": "A fresh page after this one, keeping the rest!", "icon": "newDoc", "run": newPage}]))
def _cbvwl1_82(b):
    b.innerHTML = "<h1>Open</h1>"
    b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open a .kd Writeout document!", "icon": "folder", "run": openFile}]))
    b.insertAdjacentHTML("beforeend", "<p class=\"os-note\">Your work also saves automatically in this browser!</p>")
def _cbvwl1_83(b):
    b.innerHTML = "<h1>Save a Copy</h1>"
    def _cbvwl1_84(d):
        def _cbvwl1_85():
            download(d[0])
        return {"label": d[1], "hint": d[2], "icon": d[3], "run": _cbvwl1_85}
    b.appendChild(OS.bsCards(DL.slice(0, 2).map(_cbvwl1_84)))
def _cbvwl1_86(b):
    b.innerHTML = "<h1>Export</h1>"
    def _cbvwl1_87(d):
        def _cbvwl1_88():
            download(d[0])
        return {"label": d[1], "hint": d[2], "icon": d[3], "run": _cbvwl1_88}
    b.appendChild(OS.bsCards(DL.map(_cbvwl1_87)))
def _cbvwl1_89():
    if (typeof(printWriteoutPage)) == "function":
        printWriteoutPage()
def _cbvwl1_90(b):
    s = stats()
    b.innerHTML = ((((((((("<h1>Info</h1><table class=\"wo-wc big\"><tr><td>Pages</td><td><b>" + pageCount) + "</b></td></tr><tr><td>Words</td><td><b>") + s.words.toLocaleString()) + "</b></td></tr><tr><td>Characters</td><td><b>") + s.chars.toLocaleString()) + "</b></td></tr><tr><td>Paragraphs</td><td><b>") + s.paras) + "</b></td></tr><tr><td>Protected</td><td><b>") + ("Yes!" if kdDocPasswordHash else "No")) + "</b></td></tr></table>"
    def _cbvwl1_91():
        togglePane("doc")
    b.appendChild(OS.bsCards([{"label": "Protect Document", "hint": "Set a password for this document!", "icon": "lock", "run": _cbvwl1_91}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbvwl1_80}, {"id": "new", "label": "New", "icon": "newDoc", "render": _cbvwl1_81}, {"id": "open", "label": "Open", "icon": "folder", "render": _cbvwl1_82}, {"id": "save", "label": "Save a Copy", "icon": "save", "render": _cbvwl1_83}, {"id": "export", "label": "Export", "icon": "export", "render": _cbvwl1_86}, {"id": "print", "label": "Print", "icon": "print", "action": _cbvwl1_89}, {"id": "info", "label": "Info", "icon": "info", "render": _cbvwl1_90}]
def openFile():
    g = document.getElementById("file-loader-gate")
    if g:
        g.click()
def openClassicSettings():
    b = document.getElementById("settings-trigger-btn")
    if b:
        b.click()
def seg(options, current, onPick):
    s = document.createElement("div")
    s.className = "os-seg"
    def _cbvwl1_92(o):
        b = document.createElement("button")
        b.type = "button"
        b.textContent = o[1]
        b.classList.toggle("on", o[0] == current())
        def _cbvwl1_93():
            onPick(o[0])
            def _cbvwl1_94(x, i):
                x.classList.toggle("on", options[i][0] == current())
            [].forEach.call(s.children, _cbvwl1_94)
        b.addEventListener("click", _cbvwl1_93)
        s.appendChild(b)
    options.forEach(_cbvwl1_92)
    return s
def setRow(label, node):
    r = document.createElement("div")
    r.className = "os-set-row"
    r.innerHTML = ("<b>" + OS.esc(label)) + "</b>"
    r.appendChild(node)
    return r
def settingsExtra(b):
    b.insertAdjacentHTML("beforeend", "<h2>Pages</h2>")
    def _cbvwl1_95():
        return prefs.pages
    b.appendChild(setRow("View", seg([[True, "Pages"], [False, "Continuous"]], _cbvwl1_95, setPagesView)))
    def _cbvwl1_96(s):
        return [s.id, "KD (Letter)" if (s.id == "kd") else s.name]
    def _cbvwl1_97():
        return kdPageSizeId
    def _cbvwl1_98(id):
        kdSetPageSize(id)
        applyView()
    b.appendChild(setRow("Page size", seg((KD_PAGE_SIZES if ((typeof(KD_PAGE_SIZES)) != "undefined") else []).map(_cbvwl1_96), _cbvwl1_97, _cbvwl1_98)))
    def _cbvwl1_99():
        return kdPageOrient
    def _cbvwl1_100(o):
        kdSetOrient(o)
        applyView()
    b.appendChild(setRow("Orientation", seg([["portrait", "Portrait"], ["landscape", "Landscape"]], _cbvwl1_99, _cbvwl1_100)))
    def _cbvwl1_101(k):
        return [k, MARGINS[k].label]
    def _cbvwl1_102():
        return prefs.margins
    b.appendChild(setRow("Margins", seg(Object.keys(MARGINS).map(_cbvwl1_101), _cbvwl1_102, setMargins)))
    opts = document.createElement("div")
    opts.className = "os-opts"
    def _cbvwl1_103():
        return prefs.numbers
    def _cbvwl1_104(v):
        prefs.numbers = v
        savePrefs()
        applyView()
    opts.appendChild(OS.optRow("Page numbers", "A little number at the bottom of every page!", _cbvwl1_103, _cbvwl1_104))
    b.appendChild(opts)
    b.insertAdjacentHTML("beforeend", "<h2>Writeout</h2>")
    o2 = document.createElement("div")
    o2.className = "os-opts"
    WS = window.WriteoutSettings
    if WS:
        def _cbvwl1_105():
            return not WS.ambientHidden()
        def _cbvwl1_106(v):
            WS.setAmbientHidden(not v)
        o2.appendChild(OS.optRow("Floating spheres", "The drifting glass bubbles from Writeout Classic!", _cbvwl1_105, _cbvwl1_106))
        def _cbvwl1_107():
            return not (not (window.WriteoutTemplates and window.WriteoutTemplates.premadeInSearch()))
        def _cbvwl1_108(v):
            if window.WriteoutTemplates:
                window.WriteoutTemplates.setPremadeInSearch(v)
        o2.appendChild(OS.optRow("Pre-made templates in search", "Search temp:name in the command search (⌘K) can also find the built-in templates, not just your own!", _cbvwl1_107, _cbvwl1_108))
        def _cbvwl1_109():
            return WS.restoreDocs()
        def _cbvwl1_110(v):
            WS.setRestoreDocs(v)
        o2.appendChild(OS.optRow("Restore documents on start", "Reopen your pages when Writeout starts!", _cbvwl1_109, _cbvwl1_110))
    b.appendChild(o2)
    b.appendChild(OS.bsCards([{"label": "More settings", "hint": "History wipe and the rest of Writeout Classic settings!", "icon": "palette", "run": openClassicSettings}]))
# ---------- Ribbon ----------
hl = FMT_HIGHLIGHT_STYLES if ((typeof(FMT_HIGHLIGHT_STYLES)) != "undefined") else []
chips = FMT_CHIP_STYLES if ((typeof(FMT_CHIP_STYLES)) != "undefined") else []
aqua = FMT_AQUA_STYLES if ((typeof(FMT_AQUA_STYLES)) != "undefined") else []
lastHl = hl[0].cls if hl[0] else ""
def _cbvwl1_111():
    setBlock("p")
def _cbvwl1_112():
    return blockKind() == "p"
def _cbvwl1_113():
    setBlock("h1")
def _cbvwl1_114():
    return blockKind() == "h1"
def _cbvwl1_115():
    setBlock("h2")
def _cbvwl1_116():
    return blockKind() == "h2"
def _cbvwl1_117():
    setBlock("h3")
def _cbvwl1_118():
    return blockKind() == "h3"
def _cbvwl1_119():
    setBlock("quote")
def _cbvwl1_120():
    return blockKind() == "quote"
def _cbvwl1_121():
    setBlock("code")
def _cbvwl1_122():
    return blockKind() == "code"
styleGallery = [{"label": "Normal", "preview": "<i class=\"wo-gp wo-gp-p\">AaBb</i>", "run": _cbvwl1_111, "active": _cbvwl1_112}, {"label": "Heading 1", "preview": "<i class=\"wo-gp wo-gp-h1\">AaBb</i>", "run": _cbvwl1_113, "active": _cbvwl1_114}, {"label": "Heading 2", "preview": "<i class=\"wo-gp wo-gp-h2\">AaBb</i>", "run": _cbvwl1_115, "active": _cbvwl1_116}, {"label": "Heading 3", "preview": "<i class=\"wo-gp wo-gp-h3\">AaBb</i>", "run": _cbvwl1_117, "active": _cbvwl1_118}, {"label": "Quote", "preview": "<i class=\"wo-gp wo-gp-q\">AaBb</i>", "run": _cbvwl1_119, "active": _cbvwl1_120}, {"label": "Code", "preview": "<i class=\"wo-gp wo-gp-c\">AaBb</i>", "run": _cbvwl1_121, "active": _cbvwl1_122}]
def _cbvwl1_123():
    try:
        document.execCommand("cut")
    except Exception as e:
        pass
    save()
def _cbvwl1_124():
    try:
        document.execCommand("copy")
    except Exception as e:
        pass
def _cbvwl1_125():
    if (typeof(fmtExitFormattingNow)) == "function":
        fmtExitFormattingNow()
    save()
def _cbvwl1_126():
    bumpSize(1)
def _cbvwl1_127():
    bumpSize(-1)
def _cbvwl1_128(v):
    if (typeof(fmtApplyWeight)) == "function":
        fmtApplyWeight(v)
    save()
def _cbvwl1_129():
    fmt("bold")
def _cbvwl1_130():
    return inTag("b, strong")
def _cbvwl1_131():
    fmt("italic")
def _cbvwl1_132():
    return inTag("i, em")
def _cbvwl1_133():
    decoRun("u")
def _cbvwl1_134():
    return decoMenu("u", "Underline Ink")
def _cbvwl1_135():
    return lastDeco.u
def _cbvwl1_136():
    return inTag("u:not(.kd-wavy)")
def _cbvwl1_137():
    decoRun("w")
def _cbvwl1_138():
    return decoMenu("w", "Wavy Underline Ink")
def _cbvwl1_139():
    return lastDeco.w
def _cbvwl1_140():
    return inTag("u.kd-wavy")
def _cbvwl1_141():
    decoRun("s")
def _cbvwl1_142():
    return decoMenu("s", "Strikethrough Ink")
def _cbvwl1_143():
    return lastDeco.s
def _cbvwl1_144():
    return inTag("s, strike, del")
def _cbvwl1_145():
    if MORE().code:
        MORE().code()
    else:
        inlineCode()
def _cbvwl1_146():
    return inTag("code")
def _cbvwl1_147():
    if MORE().emphasis:
        MORE().emphasis("sc")
def _cbvwl1_148():
    return MORE().emphasisActive("sc") if MORE().emphasisActive else False
def _cbvwl1_149():
    if MORE().script:
        MORE().script("superscript")
def _cbvwl1_150():
    return inTag("sup")
def _cbvwl1_151():
    if MORE().script:
        MORE().script("subscript")
def _cbvwl1_152():
    return inTag("sub")
def _cbvwl1_153():
    if MORE().emphasis:
        MORE().emphasis("dots")
def _cbvwl1_154():
    return MORE().emphasisActive("dots") if MORE().emphasisActive else False
def _cbvwl1_155():
    if MORE().emphasis:
        MORE().emphasis("dim")
def _cbvwl1_156():
    return MORE().emphasisActive("dim") if MORE().emphasisActive else False
def _cbvwl1_157():
    if MORE().chip:
        MORE().chip()
def _cbvwl1_158():
    COLS = [["Red", "red"], ["Orange", "orange"], ["Gold", "gold"], ["Yellow", "yellow"], ["Lime", "lime"], ["Green", "green"], ["Turquoise", "turquoise"], ["Teal", "teal"], ["Cyan", "cyan"], ["Blue", "blue"], ["Purple", "purple"], ["Pink", "pink"], ["Slate", "slate"], ["Black", "black"]]
    HEX = {"red": "#ef4444", "orange": "#f97316", "gold": "#ea9f08", "yellow": "#ead708", "lime": "#84cc16", "green": "#10b981", "turquoise": "#30e5cd", "teal": "#06b6d4", "cyan": "#30d3e5", "blue": "#3b82f6", "purple": "#a855f7", "pink": "#ec4899", "slate": "#b4b4b4", "black": "#111111"}
    LOOKS = [["pill", "Pill"], ["soft", "Soft"], ["outline", "Outline"], ["dot", "Status dot"], ["tag", "Price tag"], ["ticket", "Ticket"], ["arrow", "Arrow"], ["ribbon", "Ribbon"], ["stamp", "Stamp"], ["sticker", "Sticker"], ["marker", "Highlighter"], ["neon", "Neon sign"], ["led", "LED display"], ["chamfer", "Cut corners"]]
    cur = MORE().chipInfo() if MORE().chipInfo else {"color": "blue", "look": "pill"}
    def _cbvwl1_159(c):
        def _cbvwl1_160():
            if MORE().chip:
                MORE().chip({"color": c[1]})
        return {"color": HEX[c[1]], "title": c[0], "run": _cbvwl1_160}
    def _cbvwl1_161(l):
        def _cbvwl1_162():
            if MORE().chip:
                MORE().chip({"look": l[0]})
        return {"label": l[1], "checked": cur.look == l[0], "run": _cbvwl1_162}
    return [{"header": "Chip color"}, {"swatches": COLS.map(_cbvwl1_159)}, {"sep": True}, {"header": "Chip look"}].concat(LOOKS.map(_cbvwl1_161))
def _cbvwl1_163():
    return MORE().chipActive() if MORE().chipActive else False
def _cbvwl1_164():
    def _cbvwl1_165(e):
        def _cbvwl1_166():
            if MORE().emphasis:
                MORE().emphasis(e[0])
        return {"label": e[1], "checked": MORE().emphasisActive(e[0]) if MORE().emphasisActive else False, "run": _cbvwl1_166}
    return [["caps", "ALL CAPS"], ["wide", "Wide spacing"], ["glow", "Glow"], ["shadow", "Drop shadow"], ["outline", "Outline"], ["rainbow", "Rainbow"], ["redact", "Redacted (point to reveal)"], ["blink", "Blink"], ["flip", "Mirror"]].map(_cbvwl1_165)
def _cbvwl1_167():
    return inTag("[class*=\"kdx-t-caps\"], .kdx-t-wide, .kdx-t-glow, .kdx-t-shadow, .kdx-t-outline, .kdx-t-rainbow, .kdx-t-redact, .kdx-t-blink, .kdx-t-flip")
def _cbvwl1_168():
    if MORE().tooltipDialog:
        MORE().tooltipDialog()
def _cbvwl1_169():
    return inTag(".kdx-tipu")
def _cbvwl1_170():
    return lastColor
def _cbvwl1_171():
    applyColor(lastColor)
def _cbvwl1_172():
    return swatchMenu("Gel Orbs", chips, fmtApplyChip, "cp-swatch")
def _cbvwl1_173():
    return swatchMenu("Gel Bubbles", aqua, fmtApplyAqua, "aq-swatch")
def _cbvwl1_174():
    list(False)
def _cbvwl1_175():
    return inTag("ul")
def _cbvwl1_176():
    list(True)
def _cbvwl1_177():
    return inTag("ol")
def _cbvwl1_178():
    if (typeof(fmtIndentBlocks)) == "function":
        fmtIndentBlocks(-1)
def _cbvwl1_179():
    if (typeof(fmtIndentBlocks)) == "function":
        fmtIndentBlocks(1)
def _cbvwl1_180():
    align("left")
def _cbvwl1_181():
    return currentAlign() == "left"
def _cbvwl1_182():
    align("center")
def _cbvwl1_183():
    return currentAlign() == "center"
def _cbvwl1_184():
    align("right")
def _cbvwl1_185():
    return currentAlign() == "right"
def _cbvwl1_186():
    align("justify")
def _cbvwl1_187():
    return currentAlign() == "justify"
def _cbvwl1_188():
    setBlock("quote")
def _cbvwl1_189():
    return blockKind() == "quote"
def _cbvwl1_190(b):
    return kdDoc.styleMenu(OS, b, None) if window.kdDoc else None
def _cbvwl1_191():
    if window.kdDoc and kdDoc.recall:
        kdDoc.recall()
def _cbvwl1_192():
    findDialog(False)
def _cbvwl1_193():
    findDialog(True)
def _cbvwl1_194():
    if MORE().marksDialog:
        MORE().marksDialog()
def _cbvwl1_195():
    if MORE().sortLines:
        MORE().sortLines(False)
def _cbvwl1_196():
    if MORE().sortLines:
        MORE().sortLines(True)
def _cbvwl1_197():
    def _cbvwl1_198(d):
        def _cbvwl1_199():
            insertKind("divider:" + d[0])
            paginateSoon()
        return {"label": d[1], "icon": "divider", "run": _cbvwl1_199}
    return KD_DIVIDER_STYLES.map(_cbvwl1_198)
def _cbvwl1_200():
    def _cbvwl1_201(d):
        def _cbvwl1_202():
            insertKind("blank:" + d[0])
            paginateSoon()
        return {"label": d[1], "icon": "table", "run": _cbvwl1_202}
    return [["box", "Box"], ["dashed", "Dashed box"], ["lines", "Ruled lines"], ["grid", "Grid"], ["dots", "Dot grid"]].map(_cbvwl1_201)
def _cbvwl1_203():
    insertKind("table")
def _cbvwl1_204():
    insertKind("image")
def _cbvwl1_205():
    window.openOnlinePictures()
def _cbvwl1_206():
    if window.insertInkpathDrawing:
        window.insertInkpathDrawing()
def _cbvwl1_207():
    if window.insertZoneriderScene:
        window.insertZoneriderScene()
def _cbvwl1_208():
    def _cbvwl1_209():
        if window.DocOverlay:
            window.DocOverlay.pickFile()
    def _cbvwl1_210():
        if window.DocOverlay:
            window.DocOverlay.pickOpenDB()
    return [{"label": "Picture from your computer...", "icon": "image", "run": _cbvwl1_209}, {"label": "OpenDB image...", "icon": "search", "run": _cbvwl1_210}]
def _cbvwl1_211():
    insertKind("file")
def _cbvwl1_212():
    if PLUS().bookmark:
        PLUS().bookmark()
def _cbvwl1_213():
    if PLUS().headerFooter:
        PLUS().headerFooter()
def _cbvwl1_214():
    return PLUS().dropCapMenu() if PLUS().dropCapMenu else []
def _cbvwl1_215():
    if MORE().symbols:
        MORE().symbols()
def _cbvwl1_216():
    return MORE().quickPartsMenu() if MORE().quickPartsMenu else []
def _cbvwl1_217():
    return MORE().loremMenu() if MORE().loremMenu else []
def _cbvwl1_218():
    return MORE().captionMenu() if MORE().captionMenu else []
def _cbvwl1_219():
    return MORE().tofMenu() if MORE().tofMenu else []
def _cbvwl1_220():
    B = [["Progress bar", "::progress 70% Launch readiness"], ["Countdown", "::countdown 2027-01-01 New year"], ["Star rating", "::rating 4/5 Great food"], ["Steps", "::steps Setup\n* [x] Install it\n* Set it up\n* Try it out\n::end"], ["Stat tiles", "::stats This month\n| Visitors | 12,040 | +12% |\n| Sales | $4.2k | -3% |\n::end"], ["Foldout", "::fold Click to open\nThe hidden words go here.\n::end"], ["Timeline", "::timeline Our story\n* 2019 - Started\n* 2022 - First hire\n::end"], None, ["Chart", "::chart bar Sales\n| Q1 | 12 |\n| Q2 | 18 |\n| Q3 | 9 |\n::end"], ["Poll", "::poll Favorite color?\n* Blue\n* Green\n* Orange\n::end"], ["Quiz question", "::quiz 2 + 2 = ?\n* 3\n* [x] 4\n* 5\n::end"], ["Timer", "::timer 5:00 Break"], ["Map", "::map 38.72, -9.14 13 Lisbon"], None, ["Contents (TOC)", "::toc 3 Contents"], ["Cover page", "::cover My Report | A subtitle | Your name | 2026"], ["Note box", "::note Good to know\nThe words go here.\n::end"], ["Warning box", "::warning Careful\nThe words go here.\n::end"], ["Columns", "::columns 2\nLeft side.\n|||\nRight side.\n::end"], ["Tabs", "::tabs\n@tab First\nOne.\n@tab Second\nTwo.\n::end"], ["FAQ", "::faq\nQ: A question?\nA: The answer.\n::end"], ["Cards", "::cards 3 Features\n- Fast - It is quick.\n- Small - It is light.\n- Free - It costs nothing.\n::end"], ["Pull quote", "::pullquote Someone wise\nA line worth remembering.\n::end"], ["Numbered figure", "::figure A caption\n![A picture](https://example.com/pic.png)\n::end"], ["Theorem", "::theorem Name\nThe statement.\n::end"], ["Abstract", "::abstract\nA short summary of the work.\n::end"], ["Checklist", "::checklist Packing\n- [ ] Passport\n- [x] Tickets\n::end"], ["Pros and cons", "::proscons Should we?\n+ It is cheap\n- It is slow\n::end"], ["Agenda", "::agenda Meeting\n- 09:00 Welcome (10 min)\n- 09:10 Updates (20 min)\n::end"], ["Glossary", "::glossary Terms\nKeydown: text that formats itself\n::end"], ["References", "::bibliography References\n- Smith, J. (2020). A Book.\n::end"], ["Footnotes list", "::footnotes Notes"], ["Signature lines", "::signatures Alice | Bob"], ["Contact card", "::contact Ada Lovelace\nada@example.com\n+1 555 0100\n::end"], ["Stamp", "::stamp DRAFT red"], ["Word count", "::wordcount"], ["Today's date", "::date"]]
    def _cbvwl1_221(b):
        if not b:
            return {"sep": True}
        def _cbvwl1_222():
            if window.WriteoutTemplates:
                window.WriteoutTemplates.insertSource(b[1], {"block": True})
        return {"label": b[0], "icon": "cube", "run": _cbvwl1_222}
    return B.map(_cbvwl1_221)
def _cbvwl1_223():
    badgePicker()
def _cbvwl1_224():
    if window.WriteoutTemplates:
        window.WriteoutTemplates.manager()
def _cbvwl1_225():
    return window.WriteoutTemplates.menu() if window.WriteoutTemplates else []
def _cbvwl1_226():
    if window.kdMathInsert:
        window.kdMathInsert(True)
def _cbvwl1_227():
    def _cbvwl1_228():
        window.kdMathInsert(True)
    def _cbvwl1_229():
        window.kdMathInsert(False)
    return [{"label": "Equation (centered)", "icon": "sigma", "run": _cbvwl1_228}, {"label": "Inline math", "icon": "sigma", "run": _cbvwl1_229}]
def _cbvwl1_230():
    if window.KdEmoji:
        window.KdEmoji.insert()
def _cbvwl1_231():
    insertKind("date")
def _cbvwl1_232():
    insertKind("timestamp")
def _cbvwl1_233():
    setBlock("code")
def _cbvwl1_234():
    list(False)
def _cbvwl1_235():
    list(True)
def _cbvwl1_236():
    setPagesView(not prefs.pages)
def _cbvwl1_237():
    return prefs.pages
def _cbvwl1_238():
    setPreview(not previewing)
def _cbvwl1_239():
    return previewing
def _cbvwl1_240():
    return prefs.numbers
def _cbvwl1_241(v):
    prefs.numbers = v
    savePrefs()
    applyView()
def _cbvwl1_242():
    return kdDarkDoc != "off"
def _cbvwl1_243():
    return PLUS().watermarkMenu() if PLUS().watermarkMenu else []
def _cbvwl1_244():
    return PLUS().borderMenu() if PLUS().borderMenu else []
def _cbvwl1_245():
    return PLUS().lineSpacingMenu() if PLUS().lineSpacingMenu else []
def _cbvwl1_246():
    if (typeof(fmtIndentBlocks)) == "function":
        fmtIndentBlocks(1)
def _cbvwl1_247():
    if (typeof(fmtIndentBlocks)) == "function":
        fmtIndentBlocks(-1)
def _cbvwl1_248():
    kdApplyPlainHeaders(not kdPlainHeaders)
def _cbvwl1_249():
    return not (not kdPlainHeaders)
def _cbvwl1_250():
    if PRO().insertTOC:
        PRO().insertTOC()
def _cbvwl1_251():
    if PRO().updateTOCs:
        PRO().updateTOCs()
def _cbvwl1_252():
    if PRO().insertFootnote:
        PRO().insertFootnote()
def _cbvwl1_253():
    if PLUS().crossRef:
        PLUS().crossRef()
def _cbvwl1_254():
    if PLUS().updateXrefs:
        const n = PLUS().updateXrefs()
        OS.toast((n + " updated!") if n else "All up to date!")
def _cbvwl1_255():
    return PLUS().citeMenu() if PLUS().citeMenu else []
def _cbvwl1_256():
    if PLUS().sources:
        PLUS().sources()
def _cbvwl1_257():
    if PLUS().bibliography:
        PLUS().bibliography()
def _cbvwl1_258():
    if PRO().mailMerge:
        PRO().mailMerge()
def _cbvwl1_259():
    return PRO().fieldMenu() if PRO().fieldMenu else []
def _cbvwl1_260():
    findDialog(True)
def _cbvwl1_261():
    return MORE().autoCorrect() if MORE().autoCorrect else False
def _cbvwl1_262(v):
    if MORE().setAutoCorrect:
        MORE().setAutoCorrect(v)
def _cbvwl1_263():
    if PLUS().newComment:
        PLUS().newComment()
def _cbvwl1_264():
    return PLUS().commentsOn() if PLUS().commentsOn else False
def _cbvwl1_265(v):
    if PLUS().showComments:
        PLUS().showComments(v)
def _cbvwl1_266():
    if PLUS().setTracking:
        PLUS().setTracking(not PLUS().tracking())
def _cbvwl1_267():
    return PLUS().tracking() if PLUS().tracking else False
def _cbvwl1_268():
    if PLUS().acceptAll:
        PLUS().acceptAll()
def _cbvwl1_269():
    if PLUS().rejectAll:
        PLUS().rejectAll()
def _cbvwl1_270():
    if PLUS().nextChange:
        PLUS().nextChange()
def _cbvwl1_271():
    def _cbvwl1_272():
        PLUS().showMarkup("all")
    def _cbvwl1_273():
        PLUS().showMarkup("simple")
    def _cbvwl1_274():
        PLUS().showMarkup("none")
    return [{"label": "All Markup", "run": _cbvwl1_272}, {"label": "Simple (hide deletions)", "run": _cbvwl1_273}, {"label": "No Markup", "run": _cbvwl1_274}]
def _cbvwl1_275():
    if PLUS().reading and PLUS().reading():
        PLUS().stopRead()
    elif PLUS().readAloud:
        PLUS().readAloud()
def _cbvwl1_276():
    if window.WriteoutAnnotator:
        window.WriteoutAnnotator.toggle()
def _cbvwl1_277():
    return not (not (window.WriteoutAnnotator and window.WriteoutAnnotator.isOn()))
def _cbvwl1_278():
    if window.AnnotateInk:
        window.AnnotateInk.start()
    else:
        OS.toast("The Annotate inks did not load!")
def _cbvwl1_279():
    if window.WriteoutAnnotator:
        window.WriteoutAnnotator.list()
def _cbvwl1_280():
    if PRO().readability:
        PRO().readability()
def _cbvwl1_281():
    if PRO().setGoal:
        PRO().setGoal()
def _cbvwl1_282():
    return PRO().longOn() if PRO().longOn else False
def _cbvwl1_283(v):
    if PRO().setLong:
        PRO().setLong(v)
def _cbvwl1_284():
    if PRO().saveVersion:
        PRO().saveVersion()
def _cbvwl1_285():
    if PRO().history:
        PRO().history()
def _cbvwl1_286():
    togglePane("doc")
def _cbvwl1_287():
    if window.KdModes:
        KdModes.set("visual")
def _cbvwl1_288():
    return (not window.KdModes) or (KdModes.get() == "visual")
def _cbvwl1_289():
    if window.KdModes:
        KdModes.set("source")
def _cbvwl1_290():
    return (not (not window.KdModes)) and (KdModes.get() == "source")
def _cbvwl1_291():
    def _cbvwl1_292(t):
        def _cbvwl1_293():
            KdModes.setCodeTheme(t[0])
        return {"label": t[1], "icon": "codeTheme", "checked": KdModes.codeTheme() == t[0], "run": _cbvwl1_293}
    def _cbvwl1_294():
        KdModes.setChipColors(not KdModes.chipColors())
    return KdModes.themes.map(_cbvwl1_292).concat([{"sep": True}, {"label": "Color chips by their own color", "icon": "palette", "checked": KdModes.chipColors(), "run": _cbvwl1_294}]) if (window.KdModes and KdModes.themes) else []
def _cbvwl1_295():
    setPagesView(True)
def _cbvwl1_296():
    return prefs.pages
def _cbvwl1_297():
    setPagesView(False)
def _cbvwl1_298():
    return not prefs.pages
def _cbvwl1_299():
    setFocus(True)
def _cbvwl1_300():
    return prefs.nav
def _cbvwl1_301(v):
    prefs.nav = v
    savePrefs()
    applyView()
def _cbvwl1_302():
    return (not window.WriteoutSettings.ambientHidden()) if window.WriteoutSettings else True
def _cbvwl1_303(v):
    if window.WriteoutSettings:
        window.WriteoutSettings.setAmbientHidden(not v)
def _cbvwl1_304():
    setZoom(1)
def _cbvwl1_305():
    def _cbvwl1_306():
        OS.setLayout("office")
    def _cbvwl1_307():
        OS.setLayout("classic")
    return [{"label": "Word", "checked": True, "icon": "layout", "run": _cbvwl1_306}, {"label": "Writeout Classic", "icon": "sparkle", "run": _cbvwl1_307}]
def _cbvwl1_308():
    if window.WriteoutUtensils:
        window.WriteoutUtensils.toggle()
def _cbvwl1_309():
    return not (not (window.WriteoutUtensils and window.WriteoutUtensils.on()))
def _cbvwl1_310():
    if window.WriteoutUtensils:
        window.WriteoutUtensils.make()
def _cbvwl1_311(c):
    if window.WriteoutUtensils:
        window.WriteoutUtensils.buildPicker(c)
def _cbvwl1_312(c):
    if window.WriteoutUtensils:
        window.WriteoutUtensils.buildMotion(c)
def _cbvwl1_313():
    if window.DoxySite:
        DoxySite.openSettings()
def _cbvwl1_314():
    if window.DoxySite:
        DoxySite.openNavigation()
def _cbvwl1_315():
    if window.DoxySite and DoxySite.toggleView:
        DoxySite.toggleView()
def _cbvwl1_316():
    return not (not ((window.DoxySite and DoxySite.viewOn) and DoxySite.viewOn()))
def _cbvwl1_317():
    if window.DoxySite and DoxySite.togglePageSource:
        DoxySite.togglePageSource()
def _cbvwl1_318():
    if window.DoxySite:
        DoxySite.preview()
def _cbvwl1_319():
    if window.DoxySite:
        DoxySite.exportZip()
def _cbvwl1_320():
    if window.DoxySite:
        DoxySite.exportSingle()
def _cbvwl1_321():
    if window.DoxySite:
        DoxySite.howTo()
def _cbvwl1_322():
    if (typeof(openHelpDeck)) == "function":
        openHelpDeck()
def _cbvwl1_323():
    if (typeof(openKeydownGuide)) == "function":
        openKeydownGuide()
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "kbd": "⌘V", "run": paste}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "kbd": "⌘X", "run": _cbvwl1_123}, {"sm": True, "icon": "copy", "label": "Copy", "kbd": "⌘C", "run": _cbvwl1_124}, {"sm": True, "icon": "clearFormat", "label": "Exit Formatting", "title": "Hop out of the current style (⌘⇧E)", "run": _cbvwl1_125}]}]}, {"label": "Font", "items": [{"rows": [[{"select": True, "title": "Font", "width": 132, "fontPreview": True, "options": FONTS, "get": currentFont, "set": setFont}, {"number": True, "title": "Font Size (px)", "width": 50, "min": 6, "max": 200, "get": currentSize, "set": setSize}, {"icon": "growFont", "title": "Increase Font Size", "run": _cbvwl1_126}, {"icon": "shrinkFont", "title": "Decrease Font Size", "run": _cbvwl1_127}, {"select": True, "title": "Font Weight", "width": 92, "options": [["300", "Light"], ["400", "Normal"], ["500", "Medium"], ["600", "Semi Bold"], ["700", "Bold"], ["800", "Extra Bold"], ["900", "Black"]], "get": currentWeight, "set": _cbvwl1_128}], [{"glyph": "B", "glyphCls": "b", "title": "Bold", "kbd": "⌘B", "run": _cbvwl1_129, "checked": _cbvwl1_130}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "kbd": "⌘I", "run": _cbvwl1_131, "checked": _cbvwl1_132}, {"glyph": "U", "glyphCls": "u", "title": "Underline (the arrow picks a color: Keydown [R]__text__)", "kbd": "⌘U", "run": _cbvwl1_133, "menu": _cbvwl1_134, "bar": _cbvwl1_135, "checked": _cbvwl1_136}, {"glyph": "U", "glyphCls": "uw", "title": "Wavy Underline (the arrow picks a color: Keydown ~_text_~ or [R]~_text_~)", "run": _cbvwl1_137, "menu": _cbvwl1_138, "bar": _cbvwl1_139, "checked": _cbvwl1_140}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough (the arrow picks a color: Keydown -_text_- or [R]-_text_-)", "run": _cbvwl1_141, "menu": _cbvwl1_142, "bar": _cbvwl1_143, "checked": _cbvwl1_144}, {"icon": "code", "title": "Inline Code (works at the caret too)", "run": _cbvwl1_145, "checked": _cbvwl1_146}, {"icon": "smallCaps", "title": "Small Caps (Keydown {sc}text{/sc})", "run": _cbvwl1_147, "checked": _cbvwl1_148}, {"icon": "superscript", "title": "Superscript", "run": _cbvwl1_149, "checked": _cbvwl1_150}, {"icon": "subscript", "title": "Subscript", "run": _cbvwl1_151, "checked": _cbvwl1_152}, {"icon": "emphasisDots", "title": "Emphasis Dots (Keydown {dots}text{/dots})", "run": _cbvwl1_153, "checked": _cbvwl1_154}, {"icon": "dim", "title": "Dim: half strength, like a terminal (Keydown {dim}text{/dim})", "run": _cbvwl1_155, "checked": _cbvwl1_156}, {"icon": "capsule", "title": "Chips: put words in a pill, tag, ticket, arrow, stamp, sticker and more (Keydown {chip red tag}words{/chip})", "run": _cbvwl1_157, "menu": _cbvwl1_158, "checked": _cbvwl1_163}, {"icon": "sparkle", "title": "Text Effects: caps, wide, glow, shadow, outline, rainbow, redact, blink, flip (Keydown {rainbow}text{/rainbow})", "menu": _cbvwl1_164, "checked": _cbvwl1_167}, {"icon": "tooltipUnderline", "title": "Tooltip Underline: a colored underline that shows a note when you point at the words (Keydown {tip red dashed|note}words{/tip})", "run": _cbvwl1_168, "checked": _cbvwl1_169}, {"sep": True}, {"icon": "fontColor", "title": "Font Color", "bar": _cbvwl1_170, "run": _cbvwl1_171, "menu": colorMenu}, {"icon": "orb", "title": "Gel Orbs", "menu": _cbvwl1_172}, {"icon": "bubble", "title": "Gel Bubbles", "menu": _cbvwl1_173}, {"icon": "chips", "title": "Gel Chips: the Bubble Chip cousins (pills, flags, tabs, drops, splits, lenses, speech bubbles, logo and Aero chips)", "menu": chipsMenu}]]}]}, {"label": "Paragraph", "items": [{"rows": [[{"icon": "bullets", "title": "Bullets", "run": _cbvwl1_174, "checked": _cbvwl1_175}, {"icon": "numbers", "title": "Numbering", "run": _cbvwl1_176, "checked": _cbvwl1_177}, {"sep": True}, {"icon": "outdent", "title": "Decrease Indent", "run": _cbvwl1_178}, {"icon": "indent", "title": "Increase Indent", "run": _cbvwl1_179}], [{"icon": "aLeft", "title": "Align Left", "run": _cbvwl1_180, "checked": _cbvwl1_181}, {"icon": "aCenter", "title": "Center", "run": _cbvwl1_182, "checked": _cbvwl1_183}, {"icon": "aRight", "title": "Align Right", "run": _cbvwl1_184, "checked": _cbvwl1_185}, {"icon": "aJustify", "title": "Justify", "run": _cbvwl1_186, "checked": _cbvwl1_187}, {"sep": True}, {"icon": "quote", "title": "Quote", "run": _cbvwl1_188, "checked": _cbvwl1_189}]]}]}, {"label": "Styles", "items": [{"gallery": True, "items": styleGallery, "noIndex": False}, {"big": True, "icon": "sparkle", "label": "Keydown\nStyles", "title": "Every Keydown style, by category: pick one to style the selection!", "menu": _cbvwl1_190}, {"big": True, "icon": "search", "label": "Recall\nKeydown", "title": "Search every Keydown style and its syntax: type #R#, a style name, anything! (Ctrl+J, or Ctrl+Alt+J; Ask Lib is a button inside)", "run": _cbvwl1_191}]}, {"label": "Editing", "items": [{"stack": [{"sm": True, "icon": "search", "label": "Find", "kbd": "⌘F", "run": _cbvwl1_192}, {"sm": True, "icon": "reset", "label": "Replace", "run": _cbvwl1_193}]}]}, {"label": "More", "items": [{"big": True, "icon": "marginMarks", "label": "Margin\nMarks", "title": "Bars, badges and labels in the page margin: change bars in flat, gel, aero, neon, candy or double looks, stars, flags, notes...", "run": _cbvwl1_194}, {"stack": [{"sm": True, "icon": "arrowUp", "label": "Sort A to Z", "title": "Sort the selected paragraphs or list items!", "run": _cbvwl1_195}, {"sm": True, "icon": "arrowDown", "label": "Sort Z to A", "title": "Sort the selected paragraphs or list items backwards!", "run": _cbvwl1_196}]}]}]}, {"id": "insert", "label": "Insert", "groups": [{"label": "Pages", "items": [{"big": True, "icon": "newDoc", "label": "New\nPage", "title": "Add a page to this document (Ctrl/Cmd+Enter): the text after it starts on a fresh sheet!", "run": newPage}, {"stack": [{"sm": True, "icon": "divider", "label": "Divider", "title": "Insert a divider line: pick a style!", "menu": _cbvwl1_197}, {"sm": True, "cls": "os-dim", "icon": "table", "label": "Blank Space", "title": "Leave empty room to write in, for practice sheets: pick a style!", "menu": _cbvwl1_200}]}]}, {"label": "Illustrations", "items": [{"big": True, "icon": "table", "label": "Table", "title": "Insert a table, or bring one in from Imbuer!", "run": _cbvwl1_203}, {"big": True, "icon": "image", "label": "Picture", "run": _cbvwl1_204}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "search", "label": "OpenDB Images", "title": "Pick a free CC0 picture from OpenDB!", "run": _cbvwl1_205}, {"sm": True, "cls": "os-dim", "icon": "pen", "label": "Inkpath", "title": "Add an Inkpath drawing (.kv file)!", "run": _cbvwl1_206}]}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "cube", "label": "3D Scene", "title": "Build a 3D scene in Zonerider and put it here! (Double-click it later to keep editing)", "run": _cbvwl1_207}, {"sm": True, "cls": "os-dim", "icon": "bringFront", "label": "Image on Top", "title": "Add image on top of document (from your computer or OpenDB)", "menu": _cbvwl1_208}, {"sm": True, "cls": "os-dim", "icon": "attach", "label": "File", "run": _cbvwl1_211}]}]}, {"label": "Links", "items": [{"big": True, "icon": "link", "label": "Link", "run": insertLink}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "pages", "label": "Bookmark", "title": "Name a place in the document!", "run": _cbvwl1_212}]}]}, {"label": "Header & Footer", "items": [{"big": True, "icon": "pages", "label": "Header &\nFooter", "title": "Text and page numbers at the top and bottom of every page!", "run": _cbvwl1_213}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "font", "label": "Drop Cap", "title": "A big first letter!", "menu": _cbvwl1_214}]}]}, {"label": "Symbols", "items": [{"big": True, "icon": "symbol", "label": "Symbols", "title": "Arrows, math, Greek, currency and more!", "run": _cbvwl1_215}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "notes", "label": "Quick Parts", "title": "Save a piece of text and drop it back in whenever you like!", "menu": _cbvwl1_216}, {"sm": True, "cls": "os-dim", "icon": "lines", "label": "Lorem Ipsum", "title": "Filler paragraphs!", "menu": _cbvwl1_217}]}]}, {"label": "Captions", "items": [{"big": True, "icon": "tag", "label": "Insert\nCaption", "title": "Figure 1, Table 2... numbered for you!", "menu": _cbvwl1_218}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "lines", "label": "Table of Figures", "title": "A clickable list of every caption!", "menu": _cbvwl1_219}]}]}, {"label": "Blocks", "items": [{"big": True, "icon": "cube", "label": "Cards &\nBlocks", "title": "Progress bars, countdowns, ratings, steps, stat tiles, foldouts, timelines, charts, polls, quizzes and more, all written as Keydown text!", "menu": _cbvwl1_220}]}, {"label": "Badges", "items": [{"big": True, "icon": "tag", "label": "Badge", "title": "A little chip with an icon: pick its words (or none), color, style, corners and icon!", "run": _cbvwl1_223}]}, {"label": "Templates", "items": [{"big": True, "icon": "templates", "label": "Templates", "title": "Snippets of Keydown you can save and paste: meeting notes, planners, letters and your own!", "run": _cbvwl1_224, "menu": _cbvwl1_225}]}, {"label": "Math & Emoji", "items": [{"big": True, "icon": "sigma", "label": "Equation", "title": "Insert LaTeX math! (Or type $x^2$ then Space, or $$...$$ then Space)", "run": _cbvwl1_226, "menu": _cbvwl1_227}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "sparkle", "label": "Custom Emoji", "title": "Draw your own emoji or symbol on a square canvas and put it in your text!", "run": _cbvwl1_230}]}]}, {"label": "Text", "items": [{"stack": [{"sm": True, "cls": "os-dim", "icon": "calendar", "label": "Date", "run": _cbvwl1_231}, {"sm": True, "cls": "os-dim", "icon": "clock", "label": "Timestamp", "run": _cbvwl1_232}, {"sm": True, "cls": "os-dim", "icon": "code", "label": "Code Block", "run": _cbvwl1_233}]}]}, {"label": "Lists", "items": [{"big": True, "icon": "bullets", "label": "Bulleted\nList", "run": _cbvwl1_234}, {"big": True, "icon": "numbers", "label": "Numbered\nList", "run": _cbvwl1_235}]}]}, {"id": "layout", "label": "Layout", "groups": [{"label": "Page Setup", "items": [{"big": True, "icon": "margins", "label": "Margins", "menu": marginsMenu}, {"big": True, "icon": "orientation", "label": "Orientation", "menu": orientMenu}, {"big": True, "icon": "size", "label": "Size", "menu": sizeMenu}]}, {"label": "Pages", "items": [{"big": True, "icon": "pages", "label": "Pages\nView", "title": "Show the document as separate pages, like Word's Print Layout!", "run": _cbvwl1_236, "checked": _cbvwl1_237}, {"big": True, "icon": "print", "label": "Print\nPreview", "title": "See the pages at the real size they will print: Letter paper, 100%, with every page margin!", "run": _cbvwl1_238, "checked": _cbvwl1_239}, {"big": True, "icon": "web", "label": "Color\nPreview", "title": "See the pages in black and white, or as people with color blindness see them!", "menu": colorPreviewMenu}, {"big": True, "icon": "pages", "label": "Page Number\nFormat", "title": "Front matter with no numbers, Roman numerals, letters or Greek letters: the numbers change from the page where you place it!", "menu": pageNumberMenu}, {"stack": [{"check": True, "label": "Page Numbers", "get": _cbvwl1_240, "set": _cbvwl1_241}]}]}, {"label": "Page Background", "items": [{"big": True, "icon": "palette", "label": "Dark\nDocument", "title": "Turn the page dark (and use Dark Keydown for chips and styles). Choose a slight tint to match the current theme!", "menu": darkDocMenu, "checked": _cbvwl1_242}, {"big": True, "icon": "background", "label": "Watermark", "menu": _cbvwl1_243}, {"big": True, "icon": "margins", "label": "Page\nBorder", "menu": _cbvwl1_244}]}, {"label": "Paragraph", "items": [{"big": True, "icon": "indent", "label": "Line\nSpacing", "menu": _cbvwl1_245}, {"stack": [{"sm": True, "icon": "indent", "label": "Indent", "run": _cbvwl1_246}, {"sm": True, "icon": "outdent", "label": "Outdent", "run": _cbvwl1_247}]}]}, {"label": "Headers", "items": [{"big": True, "icon": "lines", "label": "Plain\nHeaders", "title": "Headers show only a size and a weight: no colors, lines or decoration! Saved in .kd files as {{plainheaders=true}}.", "run": _cbvwl1_248, "checked": _cbvwl1_249}]}]}, {"id": "references", "label": "References", "groups": [{"label": "Table of Contents", "items": [{"big": True, "icon": "bullets", "label": "Table of\nContents", "title": "Insert a clickable table of contents built from your headings (with page numbers in Pages view)!", "run": _cbvwl1_250}, {"stack": [{"sm": True, "icon": "reset", "label": "Update Table", "run": _cbvwl1_251}]}]}, {"label": "Footnotes", "items": [{"big": True, "icon": "numbers", "label": "Insert\nFootnote", "title": "Add a numbered note at the caret; the note text goes at the end of the document!", "run": _cbvwl1_252}]}, {"label": "Cross-references", "items": [{"big": True, "icon": "link", "label": "Cross-\nreference", "title": "Link to a heading or bookmark, by its text or page number!", "run": _cbvwl1_253}, {"stack": [{"sm": True, "icon": "reset", "label": "Update Refs", "run": _cbvwl1_254}]}]}, {"label": "Citations", "items": [{"big": True, "icon": "notes", "label": "Insert\nCitation", "menu": _cbvwl1_255}, {"big": True, "icon": "folder", "label": "Sources", "run": _cbvwl1_256}, {"big": True, "icon": "bullets", "label": "Bibliography", "title": "APA, MLA or Chicago, built from the sources you cited!", "run": _cbvwl1_257}]}, {"label": "Mail Merge", "items": [{"big": True, "icon": "folder", "label": "Mail\nMerge", "title": "One letter, many copies: fill «fields» from a Mainkey database (.kb), CSV or JSON!", "run": _cbvwl1_258}, {"big": True, "icon": "attach", "label": "Merge\nField", "menu": _cbvwl1_259}]}]}, {"id": "review", "label": "Review", "groups": [{"label": "Proofing", "items": [{"big": True, "icon": "numbers", "label": "Word\nCount", "run": wordCount}, {"big": True, "icon": "search", "label": "Find &\nReplace", "run": _cbvwl1_260}, {"stack": [{"check": True, "label": "AutoCorrect", "get": _cbvwl1_261, "set": _cbvwl1_262}]}]}, {"label": "Comments", "items": [{"big": True, "icon": "annotate", "label": "New\nComment", "title": "Pin a note to the selected text!", "run": _cbvwl1_263}, {"stack": [{"check": True, "label": "Show Comments", "get": _cbvwl1_264, "set": _cbvwl1_265}]}]}, {"label": "Tracking", "items": [{"big": True, "icon": "pen", "label": "Track\nChanges", "title": "Mark every insertion and deletion so you can accept or reject it!", "run": _cbvwl1_266, "checked": _cbvwl1_267}, {"stack": [{"sm": True, "icon": "check", "label": "Accept All", "run": _cbvwl1_268}, {"sm": True, "icon": "x", "label": "Reject All", "run": _cbvwl1_269}, {"sm": True, "icon": "search", "label": "Next Change", "run": _cbvwl1_270}]}, {"big": True, "icon": "web", "label": "Markup", "menu": _cbvwl1_271}]}, {"label": "Speech", "items": [{"big": True, "icon": "play", "label": "Read\nAloud", "title": "Hear your document, sentence by sentence!", "run": _cbvwl1_275}]}, {"label": "Keydown", "items": [{"big": True, "icon": "code", "label": "Un-\nformat", "title": "Show every Keydown tag as plain text, so formatting mistakes are easy to spot!", "run": unformatDoc}, {"big": True, "icon": "check", "label": "Re-\nformat", "title": "Format the whole page again and check it for tags that could not be formatted!", "run": reformatDoc}]}, {"label": "Annotator", "items": [{"big": True, "icon": "annotate", "label": "Annotator", "title": "A pen tray: pick a pen and a color, then select text to mark it! Notes and a list of every mark too!", "run": _cbvwl1_276, "checked": _cbvwl1_277}, {"big": True, "icon": "brush", "label": "Ink\nDrawing", "title": "Draw right on the page with the Annotate inks (Gel, Felt Pen, Highlighter, Neon, Crayon and the Theme Packs) in 13 colors!", "run": _cbvwl1_278}, {"stack": [{"sm": True, "icon": "bullets", "label": "All Marks", "run": _cbvwl1_279}]}]}, {"label": "Writing", "items": [{"big": True, "icon": "sparkle", "label": "Readability", "title": "Reading ease, school grade, reading time and your longest sentences!", "run": _cbvwl1_280}, {"big": True, "icon": "focus", "label": "Word\nGoal", "title": "Set a word goal and watch the progress bar at the bottom!", "run": _cbvwl1_281}, {"stack": [{"check": True, "label": "Mark Long Sentences", "get": _cbvwl1_282, "set": _cbvwl1_283}]}]}, {"label": "History", "items": [{"big": True, "icon": "save", "label": "Save\nVersion", "title": "Keep a named copy of this page that you can go back to!", "run": _cbvwl1_284}, {"big": True, "icon": "clock", "label": "Version\nHistory", "title": "See, preview and restore saved versions!", "run": _cbvwl1_285}]}, {"label": "Protect", "items": [{"big": True, "icon": "lock", "label": "Protect\nDocument", "title": "Set a password for this document", "run": _cbvwl1_286}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Editing", "items": [{"big": True, "icon": "pen", "label": "Visual", "title": "Edit the formatted page!", "run": _cbvwl1_287, "checked": _cbvwl1_288}, {"big": True, "icon": "code", "label": "Source", "title": "Edit the page as Keydown text! Going back formats all of it!", "run": _cbvwl1_289, "checked": _cbvwl1_290}, {"big": True, "icon": "codeTheme", "label": "Code\nTheme", "title": "Colors for Source mode and the Templates window: Monokai, Poolside or Poolside Light! Also: color chips and badges by their own color (off: one color for all)!", "menu": _cbvwl1_291}]}, {"label": "Views", "items": [{"big": True, "icon": "pages", "label": "Pages", "title": "Print Layout: separate pages!", "run": _cbvwl1_295, "checked": _cbvwl1_296}, {"big": True, "icon": "web", "label": "Continuous", "title": "One long page, like Word's Web Layout!", "run": _cbvwl1_297, "checked": _cbvwl1_298}, {"big": True, "icon": "focus", "label": "Focus", "title": "Hide everything but the page (Esc to exit)!", "run": _cbvwl1_299}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Navigation Pane", "get": _cbvwl1_300, "set": _cbvwl1_301}, {"check": True, "label": "Floating Spheres", "get": _cbvwl1_302, "set": _cbvwl1_303}]}]}, {"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": zoomMenu}, {"big": True, "glyph": "100", "label": "100%", "run": _cbvwl1_304}, {"big": True, "icon": "web", "label": "Page\nWidth", "run": fitWidth}]}, {"label": "Appearance", "items": [{"big": True, "icon": "layout", "label": "Layout", "title": "Word or Writeout Classic", "menu": _cbvwl1_305}]}]}, {"id": "utensils", "label": "Utensils", "groups": [{"label": "Highlight", "items": [{"big": True, "icon": "annotate", "label": "Start\nHighlighting", "title": "Turn highlighting on: select words and your highlighter paints its Keydown style on them! Esc stops.", "run": _cbvwl1_308, "checked": _cbvwl1_309}, {"big": True, "icon": "plus", "label": "New\nHighlighter", "title": "Make a highlighter: pick a tool and a Keydown style like #C#text# or #:C:text:", "run": _cbvwl1_310}]}, {"label": "My highlighters", "items": [{"custom": _cbvwl1_311}]}, {"label": "Motion", "items": [{"custom": _cbvwl1_312}]}]}, {"id": "site", "label": "Site", "groups": [{"label": "Site", "items": [{"big": True, "icon": "layout", "label": "Site\nSettings", "title": "Name, logo, accent color and theme of your documentation site!", "run": _cbvwl1_313}, {"big": True, "icon": "pages", "label": "Navigation", "title": "Group pages into sidebar sections and hide pages!", "run": _cbvwl1_314}]}, {"label": "Pages", "items": [{"big": True, "icon": "pages", "label": "New\nPage", "title": "Add a page to the site: a page break starts the next page!", "run": newPage}]}, {"label": "Site view", "items": [{"big": True, "icon": "web", "label": "Site\nView", "title": "Edit the page inside your site: sidebar, search and table of contents around it!", "run": _cbvwl1_315, "checked": _cbvwl1_316}, {"big": True, "icon": "code", "label": "Page\nSource", "title": "The Keydown text of just this page!", "run": _cbvwl1_317}]}, {"label": "Preview", "items": [{"big": True, "icon": "web", "label": "Preview\nSite", "title": "See your site with its sidebar, search and dark mode!", "run": _cbvwl1_318}]}, {"label": "Publish", "items": [{"big": True, "icon": "download", "label": "Export\nSite (ZIP)", "title": "A ZIP of plain HTML files you can host anywhere!", "run": _cbvwl1_319}, {"big": True, "icon": "web", "label": "One HTML\nFile", "title": "The whole site in a single HTML file!", "run": _cbvwl1_320}, {"big": True, "icon": "help", "label": "How to\nPublish", "run": _cbvwl1_321}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "help", "label": "Help\nDeck", "run": _cbvwl1_322}, {"big": True, "icon": "notebook", "label": "Keydown\nGuide", "title": "The Keydown article from OpenDB, with search", "run": _cbvwl1_323}, {"big": True, "icon": "keyboard", "label": "Shortcuts", "run": shortcuts}]}]}]
def shortcuts():
    rows = [["⌘B / ⌘I / ⌘U", "Bold, italic, underline"], ["⌘⇧E", "Exit formatting"], ["⌘K", "Search the ribbon"], ["⌘F", "Find"], ["⌘Z / ⌘⇧Z", "Undo / redo"], ["Esc", "Leave Focus mode, close menus"], ["\\ + Space", "Break out of a style to the right"], ["Double-click a ribbon tab", "Collapse or expand the ribbon"]]
    def _cbvwl1_324(r):
        return ((("<tr><td><b>" + OS.esc(r[0])) + "</b></td><td>") + OS.esc(r[1])) + "</td></tr>"
    OS.dialog("Keyboard Shortcuts", ("<table class=\"wo-wc\">" + rows.map(_cbvwl1_324).join("")) + "</table>")
# ---------- Phone mode: the Navigation pane is a drawer that starts closed ----------
# (tapping outside it, or picking something in it, closes it again; the ribbon's toggle opens it)
def phoneDrawer():
    if (not OS.isPhone()) or (not prefs.nav):
        return
    prefs.nav = False
    applyView()
def _cbvwl1_325(e):
    if ((not OS.isPhone()) or (not prefs.nav)) or (not office()):
        return
    side = document.getElementById("sidebar")
    if (not side) or e.target.closest("#os-top, #os-status, .os-menu, .os-dlg"):
        return
    if side.contains(e.target) and (not e.target.closest("button, a, li, [data-page], [data-note], .page-item, .note-item")):
        return
    prefs.nav = False
    applyView()
    OS.sync()
document.addEventListener("click", _cbvwl1_325, True)
# ---------- Boot ----------
def _cbvwl1_326():
    return ed
def _cbvwl1_327():
    # the document's title is the name it has in File > Home (rename it there or here), else the open tab's name
    n = RadiiDocs.customName() if (window.RadiiDocs and RadiiDocs.customName) else ""
    if n:
        return n
    t = kdActiveTab()
    return t.name if t else "Main"
def _cbvwl1_328(name):
    if window.RadiiDocs and RadiiDocs.setName:
        RadiiDocs.setName(name)
        return
    t = kdActiveTab()
    if t:
        t.name = name.substring(0, 60)
        kdSaveTabs()
        kdRenderTabs()
def _cbvwl1_329():
    download("kd")
    OS.flashSaved("Saved!")
def _cbvwl1_330():
    try:
        if window.kdBlockUndo:
            window.kdBlockUndo()
        else:
            document.execCommand("undo")
    except Exception as e:
        pass
    paginateSoon()
def _cbvwl1_331():
    try:
        if window.kdBlockRedo:
            window.kdBlockRedo()
        else:
            document.execCommand("redo")
    except Exception as e:
        pass
    paginateSoon()
def _cbvwl1_332():
    s = stats()
    goal = PRO().goalStatus() if PRO().goalStatus else ""
    return [((("Page <b>" + currentPage()) + "</b> of <b>") + pageCount) + "</b>"].concat([goal] if goal else []).concat([(("<b>" + s.words.toLocaleString()) + "</b> word") + ("" if (s.words == 1) else "s"), ("<b>" + s.chars.toLocaleString()) + "</b> characters", OS.esc((kdActiveTab() or {}).name or "")])
def _cbvwl1_333():
    prefs.nav = not prefs.nav
    savePrefs()
    applyView()
def _cbvwl1_334():
    return prefs.nav
def _cbvwl1_335():
    setFocus(True)
def _cbvwl1_336():
    return prefs.focus
def _cbvwl1_337():
    setPagesView(True)
def _cbvwl1_338():
    return prefs.pages
def _cbvwl1_339():
    setPagesView(False)
def _cbvwl1_340():
    return not prefs.pages
def _cbvwl1_341():
    return prefs.zoom
def _cbvwl1_342(q):
    if regex("^temp:", "").test(q):
        return window.WriteoutTemplates.searchHits(q.slice(5)) if window.WriteoutTemplates else []
    out = []
    try:
        def _cbvwl1_343(t):
            if t.name.toLowerCase().indexOf(q) != (-1):
                def _cbvwl1_344():
                    kdActivateTab(t.id)
                out.push({"label": ("Go to page \"" + t.name) + "\"", "icon": "page", "where": "Pages", "it": {"run": _cbvwl1_344}})
        kdTabs.forEach(_cbvwl1_343)
    except Exception as e:
        pass
    return out
def _cbvwl1_345():
    applyView()
OS.init({"app": "Writeout", "officeName": "Word", "kind": "word", "key": "writeout", "icon": "favicon-96.png", "officeHint": "A ribbon, a Navigation pane, real Pages and a status bar, like Microsoft Word!", "classicHint": "The original Writeout: glass sidebars, gel buttons and floating spheres!", "theme": {"accent": "#0284c7", "accent-d": "#0369a1", "accent-l": "#e0f2fe", "title": "#0284c7", "gel1": "#38bdf8", "gel2": "#0284c7", "gel-border": "#7dd3fc", "gel-glow": "rgba(2, 132, 199, 0.35)", "glow": "rgba(125, 211, 252, 0.9)", "thumb-bg": "#0f172a"}, "editor": _cbvwl1_326, "keepSelection": True, "nova": True, "title": _cbvwl1_327, "rename": _cbvwl1_328, "qat": [{"icon": "save", "title": "Save a copy (.kd)", "run": _cbvwl1_329}, {"icon": "undo", "title": "Undo (⌘Z)", "run": _cbvwl1_330}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": _cbvwl1_331}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": _cbvwl1_332, "views": [{"icon": "navPane", "title": "Navigation Pane", "run": _cbvwl1_333, "active": _cbvwl1_334}, {"icon": "focus", "title": "Focus", "run": _cbvwl1_335, "active": _cbvwl1_336}, {"icon": "pages", "title": "Pages (Print Layout)", "run": _cbvwl1_337, "active": _cbvwl1_338}, {"icon": "web", "title": "Continuous (Web Layout)", "run": _cbvwl1_339, "active": _cbvwl1_340}], "zoom": {"get": _cbvwl1_341, "set": setZoom, "min": 50, "max": 200}, "searchExtra": _cbvwl1_342, "onLayout": _cbvwl1_345})
phoneDrawer()
# Classic Settings gets the layout cards too!
classicBody = document.querySelector("#settings-modal-overlay .dialog-body-scroll")
if classicBody:
    const h = document.createElement("h4")
    h.textContent = "Layout — Word or Writeout Classic"
    const cards = OS.layoutCards()
    cards.classList.add("wo-classic-cards")
    classicBody.insertBefore(cards, classicBody.firstChild)
    classicBody.insertBefore(h, cards)
    const sBtn = document.getElementById("settings-trigger-btn")
    if sBtn:
        sBtn.addEventListener("click", OS.syncLayoutCards)
# Keep pages, status and ribbon state fresh!
ed.addEventListener("input", paginateSoon)
new MutationObserver(paginateSoon).observe(ed, {"childList": True, "subtree": True, "characterData": True})
def _cbvwl1_346():
    def _cbvwl1_347():
        captureSheetBg()
        paginateSoon()
    setTimeout(_cbvwl1_347, 30)
new MutationObserver(_cbvwl1_346).observe(ed, {"attributes": True, "attributeFilter": ["class"]})
ed.addEventListener("load", paginateSoon, True)
window.addEventListener("resize", paginateSoon)
if document.fonts and document.fonts.ready:
    document.fonts.ready.then(paginateSoon)
def _cbvwl1_348(e):
    if not office():
        return
    if (e.key == "Escape") and prefs.focus:
        setFocus(False)
        return
    mod = e.metaKey or e.ctrlKey
    if ((mod and (not e.shiftKey)) and (not e.altKey)) and (e.key.toLowerCase() == "f"):
        e.preventDefault()
        findDialog(False)
document.addEventListener("keydown", _cbvwl1_348)
pagesAdd = document.getElementById("pages-add-btn")
if pagesAdd:
    def _cbvwl1_349():
        newPage()
    pagesAdd.addEventListener("click", _cbvwl1_349)
def _cbvwl1_350():
    if ed.contains((window.getSelection() or {}).anchorNode or None):
        pageList()
document.addEventListener("selectionchange", _cbvwl1_350)
# Page tabs re-render the canvas: re-paginate after every switch!
tabsList = document.getElementById("doc-tabs-list")
if tabsList:
    def _cbvwl1_351():
        setTimeout(paginateSoon, 30)
    tabsList.addEventListener("click", _cbvwl1_351)
# Printing: the page itself has no margin (so the browser prints no date, title or address in the corners), and the Page Layout
# margins are padding that repeats on EVERY printed page (box-decoration-break: clone); the text flows from page to page by itself
# and the on-screen page-break spacing is switched off while printing!
# Firefox prints a tiled SVG background (the wavy, dashed, zigzag, scallop and arrows dividers) as tiny 72 dpi pictures. While printing in Firefox
# each tile is drawn as repeated copies of its own vector shapes in an inline SVG instead (sharp at any printer resolution), then put back
printTiles = []
def printTilesOn():
    printTilesOff()
    if not regex("Firefox\\/", "").test(navigator.userAgent):
        return
    def _cbvwl1_352(el, n):
        if el.classList.contains("kd-rasted"):
            return
        # (already drawn as a high-resolution picture)
        cs = getComputedStyle(el)
        m = regex("^url\\(\"data:image\\/svg\\+xml[;,]([^\"]*)\"\\)$", "").exec((cs.backgroundImage or "").trim())
        if not m:
            return
        let svg
        try:
            svg = decodeURIComponent(m[1].replace(regex("^charset=utf-8,", "i"), ""))
        except Exception as e:
            return
        root = regex("<svg\\b([^>]*)>([\\s\\S]*)<\\/svg>\\s*$", "i").exec(svg)
        if not root:
            return
        def _cbvwl1_353(name):
            a = new RegExp(("\\b" + name) + "=['\"]([^'\"]*)['\"]").exec(root[1])
            return a[1] if a else ""
        attr = _cbvwl1_353
        tw = parseFloat(attr("width"))
        th = parseFloat(attr("height"))
        vb = attr("viewBox").split(regex("[\\s,]+", "")).map(parseFloat)
        if not (tw > 0):
            tw = vb[2]
        if not (th > 0):
            th = vb[3]
        sz = (cs.backgroundSize or "").split(" ").map(parseFloat)
        if (sz[0] > 0) and (not regex("%", "").test(cs.backgroundSize)):
            th = sz[1] if (sz[1] > 0) else ((th * sz[0]) / tw)
            tw = sz[0]
        if not ((tw > 0) and (th > 0)):
            return
        W = el.clientWidth
        H = el.clientHeight
        if (not W) or (not H):
            return
        def _cbvwl1_354(v, room):
            v = String(v or "0")
            return ((parseFloat(v) / 100) * room) if regex("%$", "").test(v) else (parseFloat(v) or 0)
        px = _cbvwl1_354
        rep = cs.backgroundRepeat or "repeat"
        x0 = px(cs.backgroundPositionX, W - tw)
        y0 = px(cs.backgroundPositionY, H - th)
        repX = not regex("^no-repeat|^repeat-y", "").test(rep)
        repY = not regex("^no-repeat|^repeat-x", "").test(rep)
        nx = (Math.ceil(W / tw) + 1) if repX else 1
        ny = (Math.ceil(H / th) + 1) if repY else 1
        id = "kdtile" + n
        inner = (((((((("<svg x=\"0\" y=\"0\" width=\"" + tw) + "\" height=\"") + th) + "\" viewBox=\"") + vb.join(" ")) + "\">") + root[2]) + "</svg>") if ((vb.length == 4) and (vb[2] > 0)) else root[2]
        uses = ""
        cfor let i = 0; i < nx; i += 1:
            cfor let j = 0; j < ny; j += 1:
                const ux = (((x0 % tw) - (tw if ((x0 % tw) > 0) else 0)) if repX else x0) + (i * tw)
                const uy = (((y0 % th) - (th if ((y0 % th) > 0) else 0)) if repY else y0) + (j * th)
                uses += ((((("<use href=\"#" + id) + "\" x=\"") + ux) + "\" y=\"") + uy) + "\"/>"
        holder = document.createElement("span")
        holder.className = "kd-print-svg"
        holder.setAttribute("aria-hidden", "true")
        holder.style.cssText = ((("position:absolute;left:0;top:0;width:" + W) + "px;height:") + H) + "px;pointer-events:none;display:block;overflow:hidden"
        holder.innerHTML = ((((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + W) + "\" height=\"") + H) + "\" viewBox=\"0 0 ") + W) + " ") + H) + "\"><defs><g id=\"") + id) + "\">") + inner) + "</g></defs>") + uses) + "</svg>"
        printTiles.push({"el": el, "holder": holder, "bg": el.style.backgroundImage, "pos": el.style.position})
        if cs.position == "static":
            el.style.position = "relative"
        el.insertBefore(holder, el.firstChild)
        el.style.backgroundImage = "none"
    Array.from(ed.querySelectorAll(".kd-div-line, .aero-liquid-divider")).forEach(_cbvwl1_352)
def printTilesOff():
    def _cbvwl1_355(r):
        r.holder.remove()
        r.el.style.backgroundImage = r.bg
        r.el.style.position = r.pos
    printTiles.forEach(_cbvwl1_355)
    printTiles = []
def printPageSize(on):
    st = document.getElementById("wo-print-page")
    if not st:
        st = document.createElement("style")
        st.id = "wo-print-page"
        document.head.appendChild(st)
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    st.textContent = (((("@media print { @page { size: " + d.w) + "px ") + d.h) + "px; margin: 0; } }") if on else ""
# Firefox: the chips and divider lines are drawn ahead of time as high-resolution pictures (print-raster.js), a moment after the page changes
def _cbvwl1_356():
    if (not window.KdPrintRaster) or (not KdPrintRaster.active):
        return
    t = 0
    def _cbvwl1_357():
        clearTimeout(t)
        def _cbvwl1_358():
            try:
                KdPrintRaster.prepare(ed)
            except Exception as e:
                pass
        t = setTimeout(_cbvwl1_358, 1200)
    go = _cbvwl1_357
    new MutationObserver(go).observe(ed, {"childList": True, "subtree": True, "characterData": True, "attributes": True, "attributeFilter": ["class", "style"]})
    setTimeout(go, 1500)
_cbvwl1_356()
# Page numbers on paper! The sheets (and the numbers written on them) are hidden when printing, so each page's number is
# written into the printed flow instead: a layer of labels, one per page, each sitting (page number x page height) down from the top
# (the pages are laid edge to edge with the margins repeated on each, so page i ends exactly i page heights down). It lives next to
# the document, not inside it, so nothing is saved by accident, and it goes away after printing!
def printNumbersOn():
    printNumbersOff()
    if (((not prefs.numbers) or (not pagesOn())) or (not sheets)) or (not zoomer):
        return
    # (the sheets already carry the right label for each page: read them as they are)
    def _cbvwl1_359(sh):
        sp = sh.querySelector(".wo-pnum")
        return sp.textContent if sp else ""
    labels = Array.from(sheets.children).map(_cbvwl1_359)
    if not labels.length:
        return
    H = pageDims().h
    box = document.createElement("div")
    box.className = "wo-print-nums"
    box.setAttribute("aria-hidden", "true")
    def _cbvwl1_360(t, i):
        if not t:
            return
        sp = document.createElement("span")
        sp.textContent = t
        sp.style.top = ((i + 1) * H) + "px"
        box.appendChild(sp)
    labels.forEach(_cbvwl1_360)
    zoomer.appendChild(box)
    zoomer.style.setProperty("--wo-print-h", ((labels.length * H) - 1) + "px")
    document.body.classList.add("wo-printnums")
def printNumbersOff():
    def _cbvwl1_361(b):
        b.remove()
    Array.from(document.querySelectorAll(".wo-print-nums")).forEach(_cbvwl1_361)
    document.body.classList.remove("wo-printnums")
    if zoomer:
        zoomer.style.removeProperty("--wo-print-h")
def _cbvwl1_362():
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
window.addEventListener("beforeprint", _cbvwl1_362)
def _cbvwl1_363():
    printPageSize(False)
    printTilesOff()
    printNumbersOff()
    if ruleStyle:
        ruleStyle.disabled = False
    paginateSoon()
window.addEventListener("afterprint", _cbvwl1_363)
# Color previews: see the pages as a printout in black and white, or as people with color blindness see them (screen only, never printed)
COLOR_PREVIEWS = [["", "Normal vision"], ["gray", "Grayscale (a black and white printout)"], ["protan", "Protanopia (no red)"], ["deutan", "Deuteranopia (no green)"], ["tritan", "Tritanopia (no blue)"]]
colorPreview = ""
def ensureColorDefs():
    if document.getElementById("kd-cb-defs"):
        return
    def _cbvwl1_364(id, v):
        return ((("<filter id=\"kd-cb-" + id) + "\" color-interpolation-filters=\"sRGB\"><feColorMatrix type=\"matrix\" values=\"") + v) + "\"/></filter>"
    m = _cbvwl1_364
    wrap = document.createElement("div")
    wrap.id = "kd-cb-defs"
    wrap.setAttribute("aria-hidden", "true")
    wrap.style.cssText = "position:absolute;width:0;height:0;overflow:hidden"
    wrap.innerHTML = ((("<svg width=\"0\" height=\"0\" xmlns=\"http://www.w3.org/2000/svg\"><defs>" + m("protan", "0.152286 1.052583 -0.204868 0 0  0.114503 0.786281 0.099216 0 0  -0.003882 -0.048116 1.051998 0 0  0 0 0 1 0")) + m("deutan", "0.367322 0.860646 -0.227968 0 0  0.280085 0.672501 0.047413 0 0  -0.011820 0.042940 0.968881 0 0  0 0 0 1 0")) + m("tritan", "1.255528 -0.076749 -0.178779 0 0  -0.078411 0.930809 0.147602 0 0  0.004733 0.691367 0.303900 0 0  0 0 0 1 0")) + "</defs></svg>"
    document.body.appendChild(wrap)
def setColorPreview(v):
    colorPreview = v or ""
    ensureColorDefs()
    if zoomer:
        zoomer.style.filter = "grayscale(1)" if (colorPreview == "gray") else ((("url(#kd-cb-" + colorPreview) + ")") if colorPreview else "")
    def _cbvwl1_365(c):
        return c[0] == colorPreview
    l = COLOR_PREVIEWS.filter(_cbvwl1_365)[0]
    OS.toast((("Color preview: " + l[1]) + "!") if colorPreview else "Normal colors again!")
def colorPreviewMenu():
    def _cbvwl1_366(c):
        def _cbvwl1_367():
            setColorPreview(c[0])
        return {"label": c[1], "checked": colorPreview == c[0], "run": _cbvwl1_367}
    return COLOR_PREVIEWS.map(_cbvwl1_366)
# Print Preview: the pages exactly as they will print (real paper size, 100%, no gaps)
def setPreview(on):
    previewing = not (not on)
    GAP = 0 if (previewing or printing) else 28
    applyView()
    OS.toast("Print Preview: the pages at their real printed size!" if previewing else "Print Preview off!")
applyView()
def _cbvwl1_368():
    return pageCount
window.WriteoutWord = {"setPreview": setPreview, "paginate": paginate, "applyView": applyView, "prefs": prefs, "pageCount": _cbvwl1_368}
