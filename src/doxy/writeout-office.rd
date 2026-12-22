# radix: js strict wrap
# =====================================================================
# Writeout's Word layout! A ribbon, a File screen, a Navigation pane and
# real Pages (Word's Print Layout) on top of Writeout's own editor code.
# Writeout Classic (the original glass layout) stays one click away in
# Settings! Loaded after app.js, settings.js and
# office-shell.js!
# =====================================================================
if not window.OfficeShell or typeof(canvas) == "undefined" or not canvas:
    return
OS = window.OfficeShell
ed = canvas
# ---------- Preferences (layout-only, never saved into documents) ----------
PREF_KEY = "writeout_word_prefs"
def fn_2():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"pages": True, "margins": "normal", "numbers": True, "nav": True, "pane": False, "zoom": 1, "focus": False}, fn_2())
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
# ---------- Selection helpers ----------
def selNode():
    s = window.getSelection()
    if not s or not s.rangeCount or not ed.contains(s.anchorNode):
        return None
    n = s.anchorNode
    return n.parentElement if n.nodeType == 3 else n
def selComputed():
    n = selNode()
    return getComputedStyle(n or ed)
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
# ---------- Home tab actions ----------
FONTS = ["JetBrains Mono", "Roboto", "Space Grotesk", "Comic Neue", "Fairfax HD", "Iosevka", "Unifont", "OpenDyslexic", "Kubasta", "Monogram"]
def currentFont():
    cs = selComputed()
    if not cs:
        return None
    fam = cs.fontFamily.replace(regex("['\"]+", "g"), "").toLowerCase()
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
    cs = selComputed()
    return Math.round(parseFloat(cs.fontSize)) if cs else None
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
    cs = selComputed()
    if not cs:
        return None
    w = 700 if cs.fontWeight == "bold" else (400 if cs.fontWeight == "normal" else parseInt(cs.fontWeight, 10))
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
    def map_c(c):
        def run_2():
            applyColor(c)
        return {"color": c, "title": c, "run": run_2}
    def run_3():
        if typeof(fmtResetColor) == "function":
            fmtResetColor("foreColor")
        save()
    return [{"header": "Font Color"}, {"swatches": COLORS.map(map_c)}, {"sep": True}, {"label": "Automatic (inherit)", "icon": "reset", "run": run_3}, {"label": "More Colors…", "icon": "palette", "run": moreColors}]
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
# underline, wavy underline and strikethrough each remember the color last picked from their arrow (null = the text's own color)
# the Annotate / Draw ink colors (the same ones the [R] [O] [GL]... codes mean)
INK = [["Red", "#ef4444"], ["Orange", "#f97316"], ["Gold", "#ea9f08"], ["Yellow", "#ead708"], ["Lime", "#84cc16"], ["Green", "#10b981"], ["Turquoise", "#30e5cd"], ["Teal", "#06b6d4"], ["Cyan", "#30d3e5"], ["Blue", "#3b82f6"], ["Purple", "#a855f7"], ["Pink", "#ec4899"], ["Slate", "#b4b4b4"]]
lastDeco = {"u": None, "w": None, "s": None}
def decoRun(kind):
    if MORE().decorate:
        MORE().decorate(kind, lastDeco[kind], True)
    else:
        fmt("strikethrough" if kind == "s" else "underline")
def decoPick(kind, c):
    lastDeco[kind] = c or None
    if MORE().decorate:
        MORE().decorate(kind, c or "")
def decoMenu(kind, title):
    def map_c_2(c):
        def run_4():
            decoPick(kind, c[1])
        return {"color": c[1], "title": c[0], "run": run_4}
    def run_5():
        decoPick(kind, None)
    def run_6():
        inp = document.createElement("input")
        inp.type = "color"
        inp.value = lastDeco[kind] or "#e11d48"
        inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
        document.body.appendChild(inp)
        def on_change_2():
            OS.restoreSelection()
            decoPick(kind, inp.value)
            inp.remove()
        inp.addEventListener("change", on_change_2)
        def on_blur_2():
            def later_3():
                inp.remove()
            setTimeout(later_3, 400)
        inp.addEventListener("blur", on_blur_2)
        inp.click()
    return [{"header": title}, {"swatches": INK.map(map_c_2)}, {"sep": True}, {"label": "Automatic (the text color)", "icon": "reset", "run": run_5}, {"label": "More Colors…", "icon": "palette", "run": run_6}]
def swatchMenu(title, list, applyFn, swCls):
    def map_s(s):
        def run_7():
            applyFn(s.cls)
            save()
        return {"cls": swCls + " " + s.cls, "html": "Aa", "title": s.label, "run": run_7}
    return [{"header": title}, {"cols": 5, "cls": "wo-sw-grid", "swatches": list.map(map_s)}]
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
    # Toggle back to Normal when it is already that style!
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
        if typeof(kdRenderOutline) == "function":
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
    cs = selComputed()
    if not cs:
        return "left"
    t = cs.textAlign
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
    else:
        ed.appendChild(a)
        save()
# Insert > Badge: pick the words, color, style and icon, with a live preview; it goes in as {badge Words | color | style | icon}
def badgePicker():
    KN = window.KeydownNext
    if not KN or not KN.BADGE_STYLES:
        OS.toast("Badges need the newest Keydown, please reload!")
        return
    cur = {"text": "New", "color": "blue", "style": "soft", "icon": "star", "radius": "", "size": "md", "notext": False}
    wrap = document.createElement("div")
    wrap.className = "wo-badge-dlg"
    def map_c_3(c):
        return "<button type=\"button\" class=\"wo-bd-sw\" data-c=\"" + c + "\" title=\"" + c + "\" style=\"background:" + KN.BADGE_COLORS[c][0] + "\"></button>"
    swatches = Object.keys(KN.BADGE_COLORS).map(map_c_3).join("")
    def map_s2(s2):
        return "<option value=\"" + s2 + "\">" + s2.charAt(0).toUpperCase() + s2.slice(1) + "</option>"
    styles = KN.BADGE_STYLES.map(map_s2).join("")
    def map_i(i):
        return "<button type=\"button\" class=\"wo-bd-ic\" data-i=\"" + i + "\" title=\"" + i + "\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" + KN.BADGE_ICONS[i] + "</svg></button>"
    icons = ["<button type=\"button\" class=\"wo-bd-ic\" data-i=\"\" title=\"No icon\">∅</button>"].concat(Object.keys(KN.BADGE_ICONS).map(map_i)).join("")
    wrap.innerHTML = "<div class=\"wo-bd-prev\"></div>" + "<label class=\"os-field\"><span>Words</span><input class=\"os-dlg-input wo-bd-text\" spellcheck=\"false\" maxlength=\"40\"></label>" + "<label class=\"os-field wo-bd-nt\"><span>Text</span><span class=\"wo-bd-chk\"><input type=\"checkbox\" class=\"wo-bd-notext\"> No text, just the icon</span></label>" + "<div class=\"os-field\"><span>Color</span><div class=\"wo-bd-row\">" + swatches + "<input type=\"color\" class=\"wo-bd-custom\" value=\"#2563eb\" title=\"Any color\"></div></div>" + "<label class=\"os-field\"><span>Style</span><select class=\"os-dlg-input wo-bd-style\">" + styles + "</select></label>" + "<label class=\"os-field\"><span>Size</span><select class=\"os-dlg-input wo-bd-size\"><option value=\"xs\">Tiny</option><option value=\"sm\">Small</option><option value=\"md\" selected>Normal (fits the text)</option><option value=\"lg\">Large</option><option value=\"xl\">Extra large</option><option value=\"xxl\">Huge</option></select></label>" + "<label class=\"os-field\"><span>Corners</span><select class=\"os-dlg-input wo-bd-radius\"><option value=\"\">Default for the style</option><option value=\"sharp\">Sharp</option><option value=\"3px\">Slightly rounded</option><option value=\"6px\">Rounded</option><option value=\"10px\">Very rounded</option><option value=\"round\">Pill or circle</option></select></label>" + "<div class=\"os-field\"><span>Icon</span><div class=\"wo-bd-row wo-bd-icons\">" + icons + "</div></div>"
    st = document.createElement("style")
    st.textContent = ".wo-badge-dlg{display:flex;flex-direction:column;gap:12px;min-width:320px;max-width:420px}.wo-bd-prev{display:flex;align-items:center;justify-content:center;min-height:54px;border:1.5px dashed var(--os-ribbon-line,#ddd);border-radius:12px;font-size:20px;color:#111}" + ".wo-bd-row{display:flex;flex-wrap:wrap;gap:6px;align-items:center}.wo-bd-sw{width:24px;height:24px;border-radius:50%;border:2px solid #fff;box-shadow:0 0 0 1px rgba(0,0,0,.25);cursor:pointer;padding:0}.wo-bd-sw.on{box-shadow:0 0 0 2.5px var(--os-accent,#2563eb)}" + ".wo-bd-custom{width:28px;height:28px;padding:0;border:0;background:none;cursor:pointer}.wo-bd-chk{display:flex;align-items:center;gap:8px;font-size:13px}.wo-bd-icons{max-height:150px;overflow:auto}.wo-bd-ic{width:32px;height:32px;display:inline-flex;align-items:center;justify-content:center;border-radius:9px;border:1.5px solid var(--os-ribbon-line,#ddd);background:transparent;color:inherit;cursor:pointer;padding:0}.wo-bd-ic svg{width:18px;height:18px}.wo-bd-ic.on{border-color:var(--os-accent,#2563eb);background:var(--os-hover,#eef)}"
    wrap.appendChild(st)
    def source():
        parts = ["" if cur.notext and cur.icon else cur.text or "Badge", cur.color, cur.style]
        if cur.icon:
            parts.push(cur.icon)
        if cur.radius:
            parts.push(cur.radius)
        if cur.size and cur.size != "md":
            parts.push(cur.size)
        return "{badge " + parts.join(" | ") + "}"
    def draw():
        prev = wrap.querySelector(".wo-bd-prev")
        prev.textContent = source()
        try:
            KN.apply(prev)
        except Exception as e:
            pass
        def each_b(b):
            b.classList.toggle("on", b.dataset.c == cur.color)
        wrap.querySelectorAll(".wo-bd-sw").forEach(each_b)
        def each_b_2(b):
            b.classList.toggle("on", b.dataset.i == cur.icon)
        wrap.querySelectorAll(".wo-bd-ic").forEach(each_b_2)
    wrap.querySelector(".wo-bd-text").value = cur.text
    wrap.querySelector(".wo-bd-style").value = cur.style
    def on_input(e):
        if e.target.classList.contains("wo-bd-text"):
            cur.text = e.target.value.replace(regex(r"[{}|\n]", "g"), " ")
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
    wrap.addEventListener("input", on_input)
    def on_click_4(e):
        sw = e.target.closest(".wo-bd-sw")
        ic = e.target.closest(".wo-bd-ic")
        if sw:
            cur.color = sw.dataset.c
        if ic:
            cur.icon = ic.dataset.i
        if sw or ic:
            draw()
    wrap.addEventListener("click", on_click_4)
    draw()
    def value_2():
        if window.WriteoutTemplates:
            window.WriteoutTemplates.insertSource(source() + " ")
        return True
    OS.dialog("Insert a Badge", wrap, [{"label": "Cancel", "value": False}, {"label": "Insert", "primary": True, "value": value_2}])
def insertKind(k):
    if typeof(runInsertKind) == "function":
        runInsertKind(k)
# New Page adds a real page: a page break, so the text after it starts on a fresh sheet (Ctrl/Cmd+Enter does the same)
def newPage():
    line = kdInsertPageBreak() if typeof(kdInsertPageBreak) == "function" else None
    save()
    paginateSoon()
    def later_4():
        paginate()
        OS.sync()
        try:
            if line and line.scrollIntoView:
                line.scrollIntoView({"block": "center", "behavior": "smooth"})
        except Exception as e:
            pass
        OS.toast("Page " + currentPage() + "!")
    setTimeout(later_4, 60)
# ---------- Find & Replace ----------
def textNodes():
    out = []
    w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT)
    let n
    while (n := w.nextNode()):
        out.push(n)
    return out
def findDialog(withReplace):
    box = document.createElement("div")
    box.innerHTML = "<label class=\"os-field\"><span>Find what</span><input class=\"os-dlg-input\" id=\"wo-find-q\" spellcheck=\"false\"></label>" + "<label class=\"os-field\"><span>Replace with</span><input class=\"os-dlg-input\" id=\"wo-find-r\" spellcheck=\"false\"></label>" + "<label class=\"os-check\" style=\"margin-top:4px\"><input type=\"checkbox\" id=\"wo-find-case\"><span>Match case</span></label>" + "<p class=\"os-dlg-text\" id=\"wo-find-msg\" style=\"color:var(--os-dim);font-size:12px\">Type a word, then Find Next or Replace All!</p>"
    if not withReplace:
        box.children[1].style.display = "none"
    lastNode = None
    lastEnd = 0
    def msg(t):
        box.querySelector("#wo-find-msg").textContent = t
    def findNext():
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
            cfor let i = start if pass_ == 0 else 0; i < nodes.length; i += 1:
                v = nodes[i].nodeValue if mc else nodes[i].nodeValue.toLowerCase()
                from_ = lastEnd if pass_ == 0 and nodes[i] == lastNode else 0
                at = v.indexOf(q if mc else q.toLowerCase(), from_)
                if at != -1:
                    lastNode = nodes[i]
                    lastEnd = at + q.length
                    r = document.createRange()
                    r.setStart(nodes[i], at)
                    r.setEnd(nodes[i], at + q.length)
                    s = window.getSelection()
                    s.removeAllRanges()
                    s.addRange(r)
                    rect = r.getBoundingClientRect()
                    sc = document.querySelector(".canvas-scrollbox")
                    if sc and rect:
                        sr = sc.getBoundingClientRect()
                        if rect.top < sr.top + 40 or rect.bottom > sr.bottom - 40:
                            sc.scrollTop += rect.top - sr.top - sr.height / 3
                    msg("Found it! Press Find Next for the next one!")
                    return
            lastNode = None
            lastEnd = 0
        msg("No matches for \"" + q + "\"!")
    def replaceAll():
        q = box.querySelector("#wo-find-q").value
        rep = box.querySelector("#wo-find-r").value
        if not q:
            msg("Type something to find first!")
            return
        mc = box.querySelector("#wo-find-case").checked
        re = RegExp(q.replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&"), "g" if mc else "gi")
        count = 0
        def each_n(n):
            v = n.nodeValue
            def replace_2():
                count += 1
                return rep
            nv = v.replace(re, replace_2)
            if nv != v:
                n.nodeValue = nv
        textNodes().forEach(each_n)
        save()
        msg("Replaced " + count + " match" + ("" if count == 1 else "es") + "!" if count else "No matches for \"" + q + "\"!")
        paginateSoon()
    # Find Next / Replace All keep the dialog open for repeated presses!
    btns = [{"label": "Close", "value": None}]
    if withReplace:
        btns.push({"label": "Replace All", "keep": True, "value": replaceAll})
    btns.push({"label": "Find Next", "primary": True, "keep": True, "value": findNext})
    OS.dialog("Find and Replace" if withReplace else "Find", box, btns)
# ---------- Word count ----------
def stats():
    text = ed.innerText or ""
    words = (text.match(regex(r"[^\s]+", "g")) or []).length
    chars = text.replace(regex(r"\n", "g"), "").length
    charsNoSpace = text.replace(regex(r"\s", "g"), "").length
    def call_fn_n(n):
        return (n.textContent or "").trim()
    paras = [].filter.call(ed.childNodes, call_fn_n).length
    return {"words": words, "chars": chars, "charsNoSpace": charsNoSpace, "paras": paras, "read": Math.max(1, Math.round(words / 230))}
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
# Un-format, like Re-format, takes in every page tab (the others off-screen, saved back into their tabs)
def eachOtherPage(fn):
    changed = 0
    total = 0
    if typeof(kdTabs) == "undefined" or not Array.isArray(kdTabs) or typeof(kdActiveTab) != "function":
        return {"pages": 0, "total": 0, "problems": []}
    act = kdActiveTab()
    problems = []
    box = document.createElement("div")
    box.setAttribute("contenteditable", "false")
    box.setAttribute("aria-hidden", "true")
    box.style.cssText = "position:absolute;left:-100000px;top:0;width:800px;visibility:hidden;pointer-events:none"
    document.body.appendChild(box)
    try:
        def each_t(t):
            if not t or t == act or not t.html:
                return
            box.innerHTML = t.html
            r = fn(box, t)
            if typeof(r) == "number":
                total += r
            elif r and r.problems:
                def each_p(p):
                    problems.push({"tag": p.tag, "line": p.line, "page": t.name})
                r.problems.forEach(each_p)
            if box.innerHTML != t.html:
                t.html = box.innerHTML
                changed += 1
        kdTabs.forEach(each_t)
    except Exception as e:
        pass
    box.remove()
    if changed:
        try:
            kdSaveTabs()
        except Exception as e:
            pass
    try:
        if typeof(kdRenderTabs) == "function":
            kdRenderTabs()
    except Exception as e:
        pass
    return {"pages": changed, "total": total, "problems": problems}
def unformatDoc():
    if not window.kdDoc or not kdCanvas():
        return
    def each_other_page_fn_box(box):
        return kdDoc.unformat(box)
    others = eachOtherPage(each_other_page_fn_box)
    n = kdDoc.unformat(kdCanvas()) + others.total
    kdAfterChange()
    many = typeof(kdTabs) != "undefined" and Array.isArray(kdTabs) and kdTabs.length > 1
    OS.toast("Un-formatted " + n + " piece" + ("" if n == 1 else "s") + (" on all " + kdTabs.length + " pages" if many else "") + "! Fix any mistakes, then press Re-format!" if n else "There is no Keydown formatting " + ("on any page" if many else "on this page") + "!")
# Re-format formats EVERY page tab: the open one on screen, the others off-screen, saved back into their tabs!
def reformatOtherPages():
    def each_other_page_fn_box_2(box):
        return kdDoc.reformat(box)
    return eachOtherPage(each_other_page_fn_box_2)
def reformatDoc():
    if not window.kdDoc or not kdCanvas():
        return
    # the other pages first, so the red underlines that stay on screen belong to the open page
    others = reformatOtherPages()
    r = kdDoc.reformat(kdCanvas())
    kdAfterChange()
    many = typeof(kdTabs) != "undefined" and Array.isArray(kdTabs) and kdTabs.length > 1
    here = kdActiveTab().name if typeof(kdActiveTab) == "function" and kdActiveTab() else "this page"
    def map_p(p):
        return {"tag": p.tag, "line": p.line, "page": here}
    all = r.problems.map(map_p).concat(others.problems)
    if r.errors and r.errors.length:
        OS.dialog("Re-format hit a problem", "<p class=\"os-dlg-text\">Re-format formatted everything it could, but " + r.errors.length + " part" + ("" if r.errors.length == 1 else "s") + " of this page hit an error! Please send this to Claude:</p><pre class=\"os-dlg-text\" style=\"white-space:pre-wrap;max-height:200px;overflow:auto;font-size:11px\">" + OS.esc(r.errors.slice(0, 5).join("\n")) + "</pre>", [{"label": "Got it!", "primary": True, "value": True}])
        return
    if r.skipped and r.skipped.length:
        def map_k(k):
            return "<li><code>" + OS.esc(k.text) + "</code><br>because " + OS.esc(k.why) + "</li>"
        OS.dialog("Some text was left alone", "<p class=\"os-dlg-text\">Re-format did not touch " + r.skipped.length + " piece" + ("" if r.skipped.length == 1 else "s") + " of text with Keydown in them, on purpose. Here is why (if that looks wrong, send this list to Claude!):</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px;font-size:12px\">" + r.skipped.map(map_k).join("") + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
        return
    if not all.length:
        OS.toast("Formatted all " + kdTabs.length + " pages, and every Keydown tag checks out!" if many else "Formatted the whole page, and every Keydown tag checks out!")
        return
    def map_p_2(p):
        return "<li>" + ("<b>" + OS.esc(p.page) + ":</b> " if many else "") + "<code>" + OS.esc(p.tag) + "</code> in “" + OS.esc(p.line) + "”</li>"
    OS.dialog("Keydown check", "<p class=\"os-dlg-text\">" + all.length + " tag" + (" could" if all.length == 1 else "s could") + " not be formatted!" + (" The ones on this page are underlined in red." if r.problems.length else "") + " A closing tag may be missing or mistyped:</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px\">" + all.slice(0, 50).map(map_p_2).join("") + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
def wordCount():
    s = stats()
    def row(a, b):
        return "<tr><td>" + a + "</td><td><b>" + b.toLocaleString() + "</b></td></tr>"
    OS.dialog("Word Count", "<table class=\"wo-wc\">" + row("Pages", pageCount) + row("Words", s.words) + row("Characters (no spaces)", s.charsNoSpace) + row("Characters (with spaces)", s.chars) + row("Paragraphs", s.paras) + row("Reading time (minutes)", s.read) + "</table>")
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
    w = typeof(kdPageWidth) == "function" and kdPageWidth() or 0
    let h = typeof(kdPageHeight) == "function" and kdPageHeight() or 1056
    if not w:
        # KD Document size: Letter-shaped pages, turned for Landscape!
        land = typeof(kdPageOrient) != "undefined" and kdPageOrient == "landscape"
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
    sheetBg = cs.backgroundImage + ", " + cs.backgroundColor if cs.backgroundImage and cs.backgroundImage != "none" else cs.backgroundColor
    if not sheetBg or sheetBg == "rgba(0, 0, 0, 0)":
        sheetBg = "#ffffff"
    if had:
        document.body.classList.add("wo-pages")
    if zoomer:
        zoomer.style.setProperty("--wo-sheet-bg", sheetBg)
def applyView():
    ensureWrap()
    on = office()
    document.body.classList.toggle("wo-pages", pagesOn())
    document.body.classList.toggle("wo-web", on and not pagesOn())
    document.body.classList.toggle("wo-preview", previewing)
    document.body.classList.toggle("wo-nav-off", not prefs.nav)
    document.body.classList.toggle("wo-pane-on", not not prefs.pane)
    document.body.classList.toggle("wo-focus", on and not not prefs.focus)
    document.body.classList.toggle("wo-numbers", not not prefs.numbers)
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
            # right after a page break: the top of the next page!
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
        # tucked into the top margin!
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
        # a page break: the next line starts on the page after the one this break sits on
        if kid.classList and kid.classList.contains("kd-pagebreak"):
            forceTop = (Math.floor(((target if target is not null else t) + 1) / P) + 1) * P + m.t
    # Bare text right inside the canvas still counts toward the height!
    contentH = Math.max(lastBottom, (ed.scrollHeight or 0) - m.b - 2)
    pageCount = Math.max(1, Math.floor((contentH - 1) / P) + 1)
    total = pageCount * P - GAP - (1 if printLayout() else 0)
    zoomer.style.setProperty("--wo-total-h", total + "px")
    if sheets.children.length != pageCount or sheets._pitch != P:
        sheets._pitch = P
        html = ""
        cfor let i = 0; i < pageCount; i += 1:
            html += "<div class=\"wo-sheet\" style=\"top:" + i * P + "px\"><span class=\"wo-pnum\">" + (i + 1) + "</span></div>"
        sheets.innerHTML = html
        if sheets._count and pageCount > sheets._count:
            last = sheets.lastElementChild
            if last:
                last.classList.add("wo-sheet-new")
        sheets._count = pageCount
    applyPageNumbers()
    pageList()
# ---------- the Pages list in the side pane: every page of the document, click to jump there ----------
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
        span = sh.querySelector(".wo-pnum")
        if span:
            span.textContent = pageLabel(cur.fmt, cur.start + (p - cur.page))
    Array.from(sheets.children).forEach(each_sh)
def pageList():
    const list = document.getElementById("doc-pages-list")
    if not list:
        return
    breaks = ed.querySelectorAll(".kd-pagebreak").length
    n = Math.max(pageCount, breaks + 1) if pagesOn() else breaks + 1
    # the page the caret is on: by the sheet it sits on, or (without sheets) by the page breaks above it
    here = 1
    if pagesOn():
        here = currentPage()
    else:
        s = window.getSelection()
        if s and s.rangeCount and ed.contains(s.anchorNode):
            top = s.anchorNode
            while top and top.parentNode != ed:
                top = top.parentNode
            cfor let k = top and top.previousElementSibling; k; k = k.previousElementSibling:
                if k.classList.contains("kd-pagebreak"):
                    here += 1
    here = Math.min(here, n)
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
        def on_click_5():
            goToPage(i)
        b.addEventListener("click", on_click_5)
        row.appendChild(b)
        list.appendChild(row)
    # a document with only its first tab has nothing to switch between: the Tabs list stays out of the way
    document.body.classList.toggle("wo-one-tab", document.querySelectorAll("#doc-tabs-list .tab-row").length <= 1)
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
def currentPage():
    if not pagesOn():
        return 1
    s = window.getSelection()
    if not s or not s.rangeCount or not ed.contains(s.anchorNode):
        return 1
    r = s.getRangeAt(0).getBoundingClientRect()
    if not r or not r.height and not r.top:
        n = selNode()
        if n:
            r = n.getBoundingClientRect()
    box = ed.getBoundingClientRect()
    ratio = box.height / (ed.offsetHeight or 1) or 1
    y = (r.top - box.top) / ratio
    return Math.min(pageCount, Math.max(1, Math.floor(y / (pageDims().h + GAP)) + 1))
# Which page an element is on (Pages view), for the Table of Contents!
def page_of(el):
    if not pagesOn() or not el or not el.getBoundingClientRect:
        return 1
    r = el.getBoundingClientRect()
    box = ed.getBoundingClientRect()
    ratio = box.height / (ed.offsetHeight or 1) or 1
    return Math.min(pageCount, Math.max(1, Math.floor((r.top - box.top) / ratio / (pageDims().h + GAP)) + 1))
window.WriteoutPages = {"pageOf": page_of}
def PLUS():
    return window.WriteoutPlus or {}
def MORE():
    return window.WriteoutMore or {}
def PRO():
    return window.WriteoutPro or {}
def setPagesView(on):
    prefs.pages = not not on
    savePrefs()
    applyView()
# Doxy's site view needs the continuous layout (no paper sheets), it turns it on and later puts the old choice back
def set_pages(on):
    setPagesView(on)
def is_pages():
    return not not prefs.pages
window.DoxyView = {"setPages": set_pages, "isPages": is_pages, "paginate": paginateSoon}
def setMargins(k):
    prefs.margins = k
    savePrefs()
    applyView()
    OS.toast(MARGINS[k].label + " margins!")
def setFocus(on):
    prefs.focus = not not on
    savePrefs()
    applyView()
    if on:
        OS.toast("Focus mode! Press Esc to bring the ribbon back!")
# ---------- Menus for Layout ----------
def sizeMenu():
    def map_s_2(s):
        def run_9():
            kdSetPageSize(s.id)
            applyView()
        return {"label": s.name, "hint": Math.round(s.w / 96 * 100) / 100 + "\" × " + Math.round(s.h / 96 * 100) / 100 + "\"" if s.w else "Letter-shaped pages", "icon": "size", "checked": kdPageSizeId == s.id, "run": run_9}
    return (KD_PAGE_SIZES if typeof(KD_PAGE_SIZES) != "undefined" else []).map(map_s_2)
# Dark Document: the page turns dark (off / on / on with a slight tint of the current theme), with Dark Keydown for the chips and styles
def darkDocMenu():
    def run_10():
        kdApplyDarkDoc("off")
    def run_11():
        kdApplyDarkDoc("on")
    def run_12():
        kdApplyDarkDoc("tint")
    return [{"label": "Off", "checked": kdDarkDoc == "off", "run": run_10}, {"label": "On", "checked": kdDarkDoc == "on", "run": run_11}, {"label": "On, tinted to the theme", "checked": kdDarkDoc == "tint", "run": run_12}]
def orientMenu():
    def map_o(o):
        def run_13():
            kdSetOrient(o)
            applyView()
        return {"label": o[0].toUpperCase() + o.slice(1), "icon": "orientation", "checked": kdPageOrient == o, "run": run_13}
    return ["portrait", "landscape"].map(map_o)
def marginsMenu():
    def map_k_2(k):
        def run_14():
            setMargins(k)
        return {"label": MARGINS[k].label, "hint": MARGINS[k].hint, "icon": "margins", "checked": prefs.margins == k, "run": run_14}
    return Object.keys(MARGINS).map(map_k_2)
def zoomMenu():
    def map_z(z):
        def run_15():
            setZoom(z / 100)
        return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": run_15}
    return [50, 75, 90, 100, 125, 150, 200].map(map_z).concat([{"sep": True}, {"label": "Page Width", "icon": "web", "run": fitWidth}])
# ---------- Panes ----------
def togglePane(group):
    # the formatting part of the sidebar is gone; only Protect ('doc') and Note Info ('main') still open the panel
    if group == "doc" or group == "main":
        prefs.pane = not (prefs.pane and prefs.paneGroup == group)
        prefs.paneGroup = group
        try:
            if typeof(fmtSetGroup) == "function":
                fmtSetGroup(group)
        except Exception as e:
            pass
    else:
        prefs.pane = False
    savePrefs()
    applyView()
# ---------- File screen ----------
def greet():
    const h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
def statsLine():
    s = stats()
    return pageCount + " page" + ("" if pageCount == 1 else "s") + " · " + s.words.toLocaleString() + " words · saves automatically in this browser!"
async def newDocument():
    def any_t(t):
        return t.html and t.html.replace(regex(r"<[^>]*>", "g"), "").trim()
    any = (kdTabs if typeof(kdTabs) != "undefined" else []).some(any_t)
    if any and not await OS.confirm("New Document", "Start a fresh document? Every page in this one will be cleared (export a .kd first to keep it)!", "Start Fresh", True):
        return
    if typeof(kdFreshTabs) == "function":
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
    if typeof(runDownloadFormat) == "function":
        runDownloadFormat(fmt)
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    b.appendChild(OS.bsCards([{"label": "Blank document", "hint": "Start fresh!", "preview": "<div class=\"os-card-prev wo-prev-blank\"></div>", "run": newDocument}, {"label": "New page", "hint": "Add a page to this document: the text after it starts on a fresh sheet!", "icon": "newDoc", "run": newPage}, {"label": "Open a .kd file", "hint": "Import a Writeout document!", "icon": "folder", "run": openFile}]))
    # every saved document lives right here on Home (rename, copy, delete, switch), like Bitbook!
    if window.RadiiDocs and RadiiDocs.mount:
        b.insertAdjacentHTML("beforeend", "<h2>Your documents</h2>")
        box = document.createElement("div")
        box.className = "rd-embed"
        b.appendChild(box)
        RadiiDocs.mount(box)
    else:
        b.insertAdjacentHTML("beforeend", "<h2>This document</h2><div class=\"wo-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc((kdActiveTab() or {}).name or "Main") + "</b><span>" + OS.esc(statsLine()) + "</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>New</h1>"
    b.appendChild(OS.bsCards([{"label": "Blank document", "hint": "Clears every page!", "preview": "<div class=\"os-card-prev wo-prev-blank\"></div>", "run": newDocument}, {"label": "New page", "hint": "A fresh page after this one, keeping the rest!", "icon": "newDoc", "run": newPage}]))
def render_4(b):
    b.innerHTML = "<h1>Open</h1>"
    b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open a .kd Writeout document!", "icon": "folder", "run": openFile}]))
    b.insertAdjacentHTML("beforeend", "<p class=\"os-note\">Your work also saves automatically in this browser!</p>")
def render_5(b):
    b.innerHTML = "<h1>Save a Copy</h1>"
    def map_d(d):
        def run_16():
            download(d[0])
        return {"label": d[1], "hint": d[2], "icon": d[3], "run": run_16}
    b.appendChild(OS.bsCards(DL.slice(0, 2).map(map_d)))
def render_6(b):
    b.innerHTML = "<h1>Export</h1>"
    def map_d_2(d):
        def run_17():
            download(d[0])
        return {"label": d[1], "hint": d[2], "icon": d[3], "run": run_17}
    b.appendChild(OS.bsCards(DL.map(map_d_2)))
def action_2():
    if typeof(printWriteoutPage) == "function":
        printWriteoutPage()
def render_7(b):
    s = stats()
    b.innerHTML = "<h1>Info</h1><table class=\"wo-wc big\"><tr><td>Pages</td><td><b>" + pageCount + "</b></td></tr><tr><td>Words</td><td><b>" + s.words.toLocaleString() + "</b></td></tr><tr><td>Characters</td><td><b>" + s.chars.toLocaleString() + "</b></td></tr><tr><td>Paragraphs</td><td><b>" + s.paras + "</b></td></tr><tr><td>Protected</td><td><b>" + ("Yes!" if kdDocPasswordHash else "No") + "</b></td></tr></table>"
    def run_18():
        togglePane("doc")
    b.appendChild(OS.bsCards([{"label": "Protect Document", "hint": "Set a password for this document!", "icon": "lock", "run": run_18}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "new", "label": "New", "icon": "newDoc", "render": render_3}, {"id": "open", "label": "Open", "icon": "folder", "render": render_4}, {"id": "save", "label": "Save a Copy", "icon": "save", "render": render_5}, {"id": "export", "label": "Export", "icon": "export", "render": render_6}, {"id": "print", "label": "Print", "icon": "print", "action": action_2}, {"id": "info", "label": "Info", "icon": "info", "render": render_7}]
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
    def each_o(o):
        b = document.createElement("button")
        b.type = "button"
        b.textContent = o[1]
        b.classList.toggle("on", o[0] == current())
        def on_click_6():
            onPick(o[0])
            def call_fn_x(x, i):
                x.classList.toggle("on", options[i][0] == current())
            [].forEach.call(s.children, call_fn_x)
        b.addEventListener("click", on_click_6)
        s.appendChild(b)
    options.forEach(each_o)
    return s
def setRow(label, node):
    r = document.createElement("div")
    r.className = "os-set-row"
    r.innerHTML = "<b>" + OS.esc(label) + "</b>"
    r.appendChild(node)
    return r
def settingsExtra(b):
    b.insertAdjacentHTML("beforeend", "<h2>Pages</h2>")
    def seg_fn():
        return prefs.pages
    b.appendChild(setRow("View", seg([[True, "Pages"], [False, "Continuous"]], seg_fn, setPagesView)))
    def map_s_3(s):
        return [s.id, "KD (Letter)" if s.id == "kd" else s.name]
    def seg_fn_2():
        return kdPageSizeId
    def seg_fn_id(id):
        kdSetPageSize(id)
        applyView()
    b.appendChild(setRow("Page size", seg((KD_PAGE_SIZES if typeof(KD_PAGE_SIZES) != "undefined" else []).map(map_s_3), seg_fn_2, seg_fn_id)))
    def seg_fn_3():
        return kdPageOrient
    def seg_fn_o(o):
        kdSetOrient(o)
        applyView()
    b.appendChild(setRow("Orientation", seg([["portrait", "Portrait"], ["landscape", "Landscape"]], seg_fn_3, seg_fn_o)))
    def map_k_3(k):
        return [k, MARGINS[k].label]
    def seg_fn_4():
        return prefs.margins
    b.appendChild(setRow("Margins", seg(Object.keys(MARGINS).map(map_k_3), seg_fn_4, setMargins)))
    opts = document.createElement("div")
    opts.className = "os-opts"
    def opt_row_fn():
        return prefs.numbers
    def opt_row_fn_v(v):
        prefs.numbers = v
        savePrefs()
        applyView()
    opts.appendChild(OS.optRow("Page numbers", "A little number at the bottom of every page!", opt_row_fn, opt_row_fn_v))
    b.appendChild(opts)
    b.insertAdjacentHTML("beforeend", "<h2>Writeout</h2>")
    o2 = document.createElement("div")
    o2.className = "os-opts"
    WS = window.WriteoutSettings
    if WS:
        def opt_row_fn_2():
            return not WS.ambientHidden()
        def opt_row_fn_v_2(v):
            WS.setAmbientHidden(not v)
        o2.appendChild(OS.optRow("Floating spheres", "The drifting glass bubbles from Writeout Classic!", opt_row_fn_2, opt_row_fn_v_2))
        def opt_row_fn_3():
            return not not (window.WriteoutTemplates and window.WriteoutTemplates.premadeInSearch())
        def opt_row_fn_v_3(v):
            if window.WriteoutTemplates:
                window.WriteoutTemplates.setPremadeInSearch(v)
        o2.appendChild(OS.optRow("Pre-made templates in search", "Search temp:name in the command search (⌘K) can also find the built-in templates, not just your own!", opt_row_fn_3, opt_row_fn_v_3))
        def opt_row_fn_4():
            return WS.restoreDocs()
        def opt_row_fn_v_4(v):
            WS.setRestoreDocs(v)
        o2.appendChild(OS.optRow("Restore documents on start", "Reopen your pages when Writeout starts!", opt_row_fn_4, opt_row_fn_v_4))
    b.appendChild(o2)
    b.appendChild(OS.bsCards([{"label": "More settings", "hint": "History wipe and the rest of Writeout Classic settings!", "icon": "palette", "run": openClassicSettings}]))
# ---------- Ribbon ----------
hl = FMT_HIGHLIGHT_STYLES if typeof(FMT_HIGHLIGHT_STYLES) != "undefined" else []
chips = FMT_CHIP_STYLES if typeof(FMT_CHIP_STYLES) != "undefined" else []
aqua = FMT_AQUA_STYLES if typeof(FMT_AQUA_STYLES) != "undefined" else []
lastHl = hl[0].cls if hl[0] else ""
def run_19():
    setBlock("p")
def active_2():
    return blockKind() == "p"
def run_20():
    setBlock("h1")
def active_3():
    return blockKind() == "h1"
def run_21():
    setBlock("h2")
def active_4():
    return blockKind() == "h2"
def run_22():
    setBlock("h3")
def active_5():
    return blockKind() == "h3"
def run_23():
    setBlock("quote")
def active_6():
    return blockKind() == "quote"
def run_24():
    setBlock("code")
def active_7():
    return blockKind() == "code"
styleGallery = [{"label": "Normal", "preview": "<i class=\"wo-gp wo-gp-p\">AaBb</i>", "run": run_19, "active": active_2}, {"label": "Heading 1", "preview": "<i class=\"wo-gp wo-gp-h1\">AaBb</i>", "run": run_20, "active": active_3}, {"label": "Heading 2", "preview": "<i class=\"wo-gp wo-gp-h2\">AaBb</i>", "run": run_21, "active": active_4}, {"label": "Heading 3", "preview": "<i class=\"wo-gp wo-gp-h3\">AaBb</i>", "run": run_22, "active": active_5}, {"label": "Quote", "preview": "<i class=\"wo-gp wo-gp-q\">AaBb</i>", "run": run_23, "active": active_6}, {"label": "Code", "preview": "<i class=\"wo-gp wo-gp-c\">AaBb</i>", "run": run_24, "active": active_7}]
def run_25():
    try:
        document.execCommand("cut")
    except Exception as e:
        pass
    save()
def run_26():
    try:
        document.execCommand("copy")
    except Exception as e:
        pass
def run_27():
    if typeof(fmtExitFormattingNow) == "function":
        fmtExitFormattingNow()
    save()
def run_28():
    bumpSize(1)
def run_29():
    bumpSize(-1)
def set_2(v):
    if typeof(fmtApplyWeight) == "function":
        fmtApplyWeight(v)
    save()
def run_30():
    fmt("bold")
def checked_2():
    return inTag("b, strong")
def run_31():
    fmt("italic")
def checked_3():
    return inTag("i, em")
def run_32():
    decoRun("u")
def menu_2():
    return decoMenu("u", "Underline Ink")
def bar_2():
    return lastDeco.u
def checked_4():
    return inTag("u:not(.kd-wavy)")
def run_33():
    decoRun("w")
def menu_3():
    return decoMenu("w", "Wavy Underline Ink")
def bar_3():
    return lastDeco.w
def checked_5():
    return inTag("u.kd-wavy")
def run_34():
    decoRun("s")
def menu_4():
    return decoMenu("s", "Strikethrough Ink")
def bar_4():
    return lastDeco.s
def checked_6():
    return inTag("s, strike, del")
def run_35():
    if MORE().code:
        MORE().code()
    else:
        inlineCode()
def checked_7():
    return inTag("code")
def run_36():
    if MORE().emphasis:
        MORE().emphasis("sc")
def checked_8():
    return MORE().emphasisActive("sc") if MORE().emphasisActive else False
def run_37():
    if MORE().script:
        MORE().script("superscript")
def checked_9():
    return inTag("sup")
def run_38():
    if MORE().script:
        MORE().script("subscript")
def checked_10():
    return inTag("sub")
def run_39():
    if MORE().emphasis:
        MORE().emphasis("dots")
def checked_11():
    return MORE().emphasisActive("dots") if MORE().emphasisActive else False
def run_40():
    if MORE().emphasis:
        MORE().emphasis("dim")
def checked_12():
    return MORE().emphasisActive("dim") if MORE().emphasisActive else False
def run_41():
    if MORE().chip:
        MORE().chip()
def menu_5():
    COLS = [["Red", "red"], ["Orange", "orange"], ["Gold", "gold"], ["Yellow", "yellow"], ["Lime", "lime"], ["Green", "green"], ["Turquoise", "turquoise"], ["Teal", "teal"], ["Cyan", "cyan"], ["Blue", "blue"], ["Purple", "purple"], ["Pink", "pink"], ["Slate", "slate"], ["Black", "black"]]
    HEX = {"red": "#ef4444", "orange": "#f97316", "gold": "#ea9f08", "yellow": "#ead708", "lime": "#84cc16", "green": "#10b981", "turquoise": "#30e5cd", "teal": "#06b6d4", "cyan": "#30d3e5", "blue": "#3b82f6", "purple": "#a855f7", "pink": "#ec4899", "slate": "#b4b4b4", "black": "#111111"}
    LOOKS = [["pill", "Pill"], ["soft", "Soft"], ["outline", "Outline"], ["dot", "Status dot"], ["tag", "Price tag"], ["ticket", "Ticket"], ["arrow", "Arrow"], ["ribbon", "Ribbon"], ["stamp", "Stamp"], ["sticker", "Sticker"], ["marker", "Highlighter"], ["neon", "Neon sign"], ["led", "LED display"], ["chamfer", "Cut corners"]]
    cur = MORE().chipInfo() if MORE().chipInfo else {"color": "blue", "look": "pill"}
    def map_c_4(c):
        def run_42():
            if MORE().chip:
                MORE().chip({"color": c[1]})
        return {"color": HEX[c[1]], "title": c[0], "run": run_42}
    def map_l(l):
        def run_43():
            if MORE().chip:
                MORE().chip({"look": l[0]})
        return {"label": l[1], "checked": cur.look == l[0], "run": run_43}
    return [{"header": "Chip color"}, {"swatches": COLS.map(map_c_4)}, {"sep": True}, {"header": "Chip look"}].concat(LOOKS.map(map_l))
def checked_13():
    return MORE().chipActive() if MORE().chipActive else False
def menu_6():
    def map_e(e):
        def run_44():
            if MORE().emphasis:
                MORE().emphasis(e[0])
        return {"label": e[1], "checked": MORE().emphasisActive(e[0]) if MORE().emphasisActive else False, "run": run_44}
    return [["caps", "ALL CAPS"], ["wide", "Wide spacing"], ["glow", "Glow"], ["shadow", "Drop shadow"], ["outline", "Outline"], ["rainbow", "Rainbow"], ["redact", "Redacted (point to reveal)"], ["blink", "Blink"], ["flip", "Mirror"]].map(map_e)
def checked_14():
    return inTag("[class*=\"kdx-t-caps\"], .kdx-t-wide, .kdx-t-glow, .kdx-t-shadow, .kdx-t-outline, .kdx-t-rainbow, .kdx-t-redact, .kdx-t-blink, .kdx-t-flip")
def run_45():
    if MORE().tooltipDialog:
        MORE().tooltipDialog()
def checked_15():
    return inTag(".kdx-tipu")
def bar_5():
    return lastColor
def run_46():
    applyColor(lastColor)
def menu_7():
    return swatchMenu("Gel Orbs", chips, fmtApplyChip, "cp-swatch")
def menu_8():
    return swatchMenu("Gel Bubbles", aqua, fmtApplyAqua, "aq-swatch")
def run_47():
    list(False)
def checked_16():
    return inTag("ul")
def run_48():
    list(True)
def checked_17():
    return inTag("ol")
def run_49():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(-1)
def run_50():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(1)
def run_51():
    align("left")
def checked_18():
    return currentAlign() == "left"
def run_52():
    align("center")
def checked_19():
    return currentAlign() == "center"
def run_53():
    align("right")
def checked_20():
    return currentAlign() == "right"
def run_54():
    align("justify")
def checked_21():
    return currentAlign() == "justify"
def run_55():
    setBlock("quote")
def checked_22():
    return blockKind() == "quote"
def menu_9(b):
    return kdDoc.styleMenu(OS, b, None) if window.kdDoc else None
def run_56():
    if window.kdDoc and kdDoc.recall:
        kdDoc.recall()
def run_57():
    findDialog(False)
def run_58():
    findDialog(True)
def run_59():
    if MORE().marksDialog:
        MORE().marksDialog()
def run_60():
    if MORE().sortLines:
        MORE().sortLines(False)
def run_61():
    if MORE().sortLines:
        MORE().sortLines(True)
def menu_10():
    def map_d_3(d):
        def run_62():
            insertKind("divider:" + d[0])
            paginateSoon()
        return {"label": d[1], "icon": "divider", "run": run_62}
    return KD_DIVIDER_STYLES.map(map_d_3)
def menu_11():
    def map_d_4(d):
        def run_63():
            insertKind("blank:" + d[0])
            paginateSoon()
        return {"label": d[1], "icon": "table", "run": run_63}
    return [["box", "Box"], ["dashed", "Dashed box"], ["lines", "Ruled lines"], ["grid", "Grid"], ["dots", "Dot grid"]].map(map_d_4)
def run_64():
    insertKind("table")
def run_65():
    insertKind("image")
def run_66():
    window.openOnlinePictures()
def run_67():
    if window.insertInkpathDrawing:
        window.insertInkpathDrawing()
def run_68():
    if window.insertZoneriderScene:
        window.insertZoneriderScene()
def menu_12():
    def run_69():
        if window.DocOverlay:
            window.DocOverlay.pickFile()
    def run_70():
        if window.DocOverlay:
            window.DocOverlay.pickOpenDB()
    return [{"label": "Picture from your computer...", "icon": "image", "run": run_69}, {"label": "OpenDB image...", "icon": "search", "run": run_70}]
def run_71():
    insertKind("file")
def run_72():
    if PLUS().bookmark:
        PLUS().bookmark()
def run_73():
    if PLUS().headerFooter:
        PLUS().headerFooter()
def menu_13():
    return PLUS().dropCapMenu() if PLUS().dropCapMenu else []
def run_74():
    if MORE().symbols:
        MORE().symbols()
def menu_14():
    return MORE().quickPartsMenu() if MORE().quickPartsMenu else []
def menu_15():
    return MORE().loremMenu() if MORE().loremMenu else []
def menu_16():
    return MORE().captionMenu() if MORE().captionMenu else []
def menu_17():
    return MORE().tofMenu() if MORE().tofMenu else []
def menu_18():
    B = [["Progress bar", "::progress 70% Launch readiness"], ["Countdown", "::countdown 2027-01-01 New year"], ["Star rating", "::rating 4/5 Great food"], ["Steps", "::steps Setup\n* [x] Install it\n* Set it up\n* Try it out\n::end"], ["Stat tiles", "::stats This month\n| Visitors | 12,040 | +12% |\n| Sales | $4.2k | -3% |\n::end"], ["Foldout", "::fold Click to open\nThe hidden words go here.\n::end"], ["Timeline", "::timeline Our story\n* 2019 - Started\n* 2022 - First hire\n::end"], None, ["Chart", "::chart bar Sales\n| Q1 | 12 |\n| Q2 | 18 |\n| Q3 | 9 |\n::end"], ["Poll", "::poll Favorite color?\n* Blue\n* Green\n* Orange\n::end"], ["Quiz question", "::quiz 2 + 2 = ?\n* 3\n* [x] 4\n* 5\n::end"], ["Timer", "::timer 5:00 Break"], ["Map", "::map 38.72, -9.14 13 Lisbon"], None, ["Contents (TOC)", "::toc 3 Contents"], ["Cover page", "::cover My Report | A subtitle | Your name | 2026"], ["Note box", "::note Good to know\nThe words go here.\n::end"], ["Warning box", "::warning Careful\nThe words go here.\n::end"], ["Columns", "::columns 2\nLeft side.\n|||\nRight side.\n::end"], ["Tabs", "::tabs\n@tab First\nOne.\n@tab Second\nTwo.\n::end"], ["FAQ", "::faq\nQ: A question?\nA: The answer.\n::end"], ["Cards", "::cards 3 Features\n- Fast - It is quick.\n- Small - It is light.\n- Free - It costs nothing.\n::end"], ["Pull quote", "::pullquote Someone wise\nA line worth remembering.\n::end"], ["Numbered figure", "::figure A caption\n![A picture](https://example.com/pic.png)\n::end"], ["Theorem", "::theorem Name\nThe statement.\n::end"], ["Abstract", "::abstract\nA short summary of the work.\n::end"], ["Checklist", "::checklist Packing\n- [ ] Passport\n- [x] Tickets\n::end"], ["Pros and cons", "::proscons Should we?\n+ It is cheap\n- It is slow\n::end"], ["Agenda", "::agenda Meeting\n- 09:00 Welcome (10 min)\n- 09:10 Updates (20 min)\n::end"], ["Glossary", "::glossary Terms\nKeydown: text that formats itself\n::end"], ["References", "::bibliography References\n- Smith, J. (2020). A Book.\n::end"], ["Footnotes list", "::footnotes Notes"], ["Signature lines", "::signatures Alice | Bob"], ["Contact card", "::contact Ada Lovelace\nada@example.com\n+1 555 0100\n::end"], ["Stamp", "::stamp DRAFT red"], ["Word count", "::wordcount"], ["Today's date", "::date"]]
    def map_b(b):
        if not b:
            return {"sep": True}
        def run_75():
            if window.WriteoutTemplates:
                window.WriteoutTemplates.insertSource(b[1], {"block": True})
        return {"label": b[0], "icon": "cube", "run": run_75}
    return B.map(map_b)
def run_76():
    badgePicker()
def run_77():
    if window.WriteoutTemplates:
        window.WriteoutTemplates.manager()
def menu_19():
    return window.WriteoutTemplates.menu() if window.WriteoutTemplates else []
def run_78():
    if window.kdMathInsert:
        window.kdMathInsert(True)
def menu_20():
    def run_79():
        window.kdMathInsert(True)
    def run_80():
        window.kdMathInsert(False)
    return [{"label": "Equation (centered)", "icon": "sigma", "run": run_79}, {"label": "Inline math", "icon": "sigma", "run": run_80}]
def run_81():
    if window.KdEmoji:
        window.KdEmoji.insert()
def run_82():
    insertKind("date")
def run_83():
    insertKind("timestamp")
def run_84():
    setBlock("code")
def run_85():
    list(False)
def run_86():
    list(True)
def run_87():
    setPagesView(not prefs.pages)
def checked_23():
    return prefs.pages
def run_88():
    setPreview(not previewing)
def checked_24():
    return previewing
def get_2():
    return prefs.numbers
def set_3(v):
    prefs.numbers = v
    savePrefs()
    applyView()
def checked_25():
    return kdDarkDoc != "off"
def menu_21():
    return PLUS().watermarkMenu() if PLUS().watermarkMenu else []
def menu_22():
    return PLUS().borderMenu() if PLUS().borderMenu else []
def menu_23():
    return PLUS().lineSpacingMenu() if PLUS().lineSpacingMenu else []
def run_89():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(1)
def run_90():
    if typeof(fmtIndentBlocks) == "function":
        fmtIndentBlocks(-1)
def run_91():
    kdApplyPlainHeaders(not kdPlainHeaders)
def checked_26():
    return not not kdPlainHeaders
def run_92():
    if PRO().insertTOC:
        PRO().insertTOC()
def run_93():
    if PRO().updateTOCs:
        PRO().updateTOCs()
def run_94():
    if PRO().insertFootnote:
        PRO().insertFootnote()
def run_95():
    if PLUS().crossRef:
        PLUS().crossRef()
def run_96():
    if PLUS().updateXrefs:
        n = PLUS().updateXrefs()
        OS.toast(n + " updated!" if n else "All up to date!")
def menu_24():
    return PLUS().citeMenu() if PLUS().citeMenu else []
def run_97():
    if PLUS().sources:
        PLUS().sources()
def run_98():
    if PLUS().bibliography:
        PLUS().bibliography()
def run_99():
    if PRO().mailMerge:
        PRO().mailMerge()
def menu_25():
    return PRO().fieldMenu() if PRO().fieldMenu else []
def run_100():
    findDialog(True)
def get_3():
    return MORE().autoCorrect() if MORE().autoCorrect else False
def set_4(v):
    if MORE().setAutoCorrect:
        MORE().setAutoCorrect(v)
def run_101():
    if PLUS().newComment:
        PLUS().newComment()
def get_4():
    return PLUS().commentsOn() if PLUS().commentsOn else False
def set_5(v):
    if PLUS().showComments:
        PLUS().showComments(v)
def run_102():
    if PLUS().setTracking:
        PLUS().setTracking(not PLUS().tracking())
def checked_27():
    return PLUS().tracking() if PLUS().tracking else False
def run_103():
    if PLUS().acceptAll:
        PLUS().acceptAll()
def run_104():
    if PLUS().rejectAll:
        PLUS().rejectAll()
def run_105():
    if PLUS().nextChange:
        PLUS().nextChange()
def menu_26():
    def run_106():
        PLUS().showMarkup("all")
    def run_107():
        PLUS().showMarkup("simple")
    def run_108():
        PLUS().showMarkup("none")
    return [{"label": "All Markup", "run": run_106}, {"label": "Simple (hide deletions)", "run": run_107}, {"label": "No Markup", "run": run_108}]
def run_109():
    if PLUS().reading and PLUS().reading():
        PLUS().stopRead()
    elif PLUS().readAloud:
        PLUS().readAloud()
def run_110():
    if window.WriteoutAnnotator:
        window.WriteoutAnnotator.toggle()
def checked_28():
    return not not (window.WriteoutAnnotator and window.WriteoutAnnotator.isOn())
def run_111():
    if window.AnnotateInk:
        window.AnnotateInk.start()
    else:
        OS.toast("The Annotate inks did not load!")
def run_112():
    if window.WriteoutAnnotator:
        window.WriteoutAnnotator.list()
def run_113():
    if PRO().readability:
        PRO().readability()
def run_114():
    if PRO().setGoal:
        PRO().setGoal()
def get_5():
    return PRO().longOn() if PRO().longOn else False
def set_6(v):
    if PRO().setLong:
        PRO().setLong(v)
def run_115():
    if PRO().saveVersion:
        PRO().saveVersion()
def run_116():
    if PRO().history:
        PRO().history()
def run_117():
    togglePane("doc")
def run_118():
    if window.KdModes:
        KdModes.set("visual")
def checked_29():
    return not window.KdModes or KdModes.get() == "visual"
def run_119():
    if window.KdModes:
        KdModes.set("source")
def checked_30():
    return not not window.KdModes and KdModes.get() == "source"
def menu_27():
    def map_t(t):
        def run_120():
            KdModes.setCodeTheme(t[0])
        return {"label": t[1], "icon": "codeTheme", "checked": KdModes.codeTheme() == t[0], "run": run_120}
    def run_121():
        KdModes.setChipColors(not KdModes.chipColors())
    return KdModes.themes.map(map_t).concat([{"sep": True}, {"label": "Color chips by their own color", "icon": "palette", "checked": KdModes.chipColors(), "run": run_121}]) if window.KdModes and KdModes.themes else []
def run_122():
    setPagesView(True)
def checked_31():
    return prefs.pages
def run_123():
    setPagesView(False)
def checked_32():
    return not prefs.pages
def run_124():
    setFocus(True)
def get_6():
    return prefs.nav
def set_7(v):
    prefs.nav = v
    savePrefs()
    applyView()
def get_7():
    return not window.WriteoutSettings.ambientHidden() if window.WriteoutSettings else True
def set_8(v):
    if window.WriteoutSettings:
        window.WriteoutSettings.setAmbientHidden(not v)
def run_125():
    setZoom(1)
def menu_28():
    def run_126():
        OS.setLayout("office")
    def run_127():
        OS.setLayout("classic")
    return [{"label": "Word", "checked": True, "icon": "layout", "run": run_126}, {"label": "Writeout Classic", "icon": "sparkle", "run": run_127}]
def run_128():
    if window.WriteoutUtensils:
        window.WriteoutUtensils.toggle()
def checked_33():
    return not not (window.WriteoutUtensils and window.WriteoutUtensils.on())
def run_129():
    if window.WriteoutUtensils:
        window.WriteoutUtensils.make()
def custom_2(c):
    if window.WriteoutUtensils:
        window.WriteoutUtensils.buildPicker(c)
def custom_3(c):
    if window.WriteoutUtensils:
        window.WriteoutUtensils.buildMotion(c)
def run_130():
    if window.DoxySite:
        DoxySite.openSettings()
def run_131():
    if window.DoxySite:
        DoxySite.openNavigation()
def run_132():
    if window.DoxySite and DoxySite.toggleView:
        DoxySite.toggleView()
def checked_34():
    return not not (window.DoxySite and DoxySite.viewOn and DoxySite.viewOn())
def run_133():
    if window.DoxySite and DoxySite.togglePageSource:
        DoxySite.togglePageSource()
def run_134():
    if window.DoxySite:
        DoxySite.preview()
def run_135():
    if window.DoxySite:
        DoxySite.exportZip()
def run_136():
    if window.DoxySite:
        DoxySite.exportSingle()
def run_137():
    if window.DoxySite:
        DoxySite.howTo()
def run_138():
    if typeof(openHelpDeck) == "function":
        openHelpDeck()
def run_139():
    if typeof(openKeydownGuide) == "function":
        openKeydownGuide()
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "kbd": "⌘V", "run": paste}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "kbd": "⌘X", "run": run_25}, {"sm": True, "icon": "copy", "label": "Copy", "kbd": "⌘C", "run": run_26}, {"sm": True, "icon": "clearFormat", "label": "Exit Formatting", "title": "Hop out of the current style (⌘⇧E)", "run": run_27}]}]}, {"label": "Font", "items": [{"rows": [[{"select": True, "title": "Font", "width": 132, "fontPreview": True, "options": FONTS, "get": currentFont, "set": setFont}, {"number": True, "title": "Font Size (px)", "width": 50, "min": 6, "max": 200, "get": currentSize, "set": setSize}, {"icon": "growFont", "title": "Increase Font Size", "run": run_28}, {"icon": "shrinkFont", "title": "Decrease Font Size", "run": run_29}, {"select": True, "title": "Font Weight", "width": 92, "options": [["300", "Light"], ["400", "Normal"], ["500", "Medium"], ["600", "Semi Bold"], ["700", "Bold"], ["800", "Extra Bold"], ["900", "Black"]], "get": currentWeight, "set": set_2}], [{"glyph": "B", "glyphCls": "b", "title": "Bold", "kbd": "⌘B", "run": run_30, "checked": checked_2}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "kbd": "⌘I", "run": run_31, "checked": checked_3}, {"glyph": "U", "glyphCls": "u", "title": "Underline (the arrow picks a color: Keydown [R]__text__)", "kbd": "⌘U", "run": run_32, "menu": menu_2, "bar": bar_2, "checked": checked_4}, {"glyph": "U", "glyphCls": "uw", "title": "Wavy Underline (the arrow picks a color: Keydown ~_text_~ or [R]~_text_~)", "run": run_33, "menu": menu_3, "bar": bar_3, "checked": checked_5}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough (the arrow picks a color: Keydown -_text_- or [R]-_text_-)", "run": run_34, "menu": menu_4, "bar": bar_4, "checked": checked_6}, {"icon": "code", "title": "Inline Code (works at the caret too)", "run": run_35, "checked": checked_7}, {"icon": "smallCaps", "title": "Small Caps (Keydown {sc}text{/sc})", "run": run_36, "checked": checked_8}, {"icon": "superscript", "title": "Superscript", "run": run_37, "checked": checked_9}, {"icon": "subscript", "title": "Subscript", "run": run_38, "checked": checked_10}, {"icon": "emphasisDots", "title": "Emphasis Dots (Keydown {dots}text{/dots})", "run": run_39, "checked": checked_11}, {"icon": "dim", "title": "Dim: half strength, like a terminal (Keydown {dim}text{/dim})", "run": run_40, "checked": checked_12}, {"icon": "capsule", "title": "Chips: put words in a pill, tag, ticket, arrow, stamp, sticker and more (Keydown {chip red tag}words{/chip})", "run": run_41, "menu": menu_5, "checked": checked_13}, {"icon": "sparkle", "title": "Text Effects: caps, wide, glow, shadow, outline, rainbow, redact, blink, flip (Keydown {rainbow}text{/rainbow})", "menu": menu_6, "checked": checked_14}, {"icon": "tooltipUnderline", "title": "Tooltip Underline: a colored underline that shows a note when you point at the words (Keydown {tip red dashed|note}words{/tip})", "run": run_45, "checked": checked_15}, {"sep": True}, {"icon": "fontColor", "title": "Font Color", "bar": bar_5, "run": run_46, "menu": colorMenu}, {"icon": "orb", "title": "Gel Orbs", "menu": menu_7}, {"icon": "bubble", "title": "Gel Bubbles", "menu": menu_8}, {"icon": "chips", "title": "Gel Chips: the Bubble Chip cousins (pills, flags, tabs, drops, splits, lenses, speech bubbles, logo and Aero chips)", "menu": chipsMenu}]]}]}, {"label": "Paragraph", "items": [{"rows": [[{"icon": "bullets", "title": "Bullets", "run": run_47, "checked": checked_16}, {"icon": "numbers", "title": "Numbering", "run": run_48, "checked": checked_17}, {"sep": True}, {"icon": "outdent", "title": "Decrease Indent", "run": run_49}, {"icon": "indent", "title": "Increase Indent", "run": run_50}], [{"icon": "aLeft", "title": "Align Left", "run": run_51, "checked": checked_18}, {"icon": "aCenter", "title": "Center", "run": run_52, "checked": checked_19}, {"icon": "aRight", "title": "Align Right", "run": run_53, "checked": checked_20}, {"icon": "aJustify", "title": "Justify", "run": run_54, "checked": checked_21}, {"sep": True}, {"icon": "quote", "title": "Quote", "run": run_55, "checked": checked_22}]]}]}, {"label": "Styles", "items": [{"gallery": True, "items": styleGallery, "noIndex": False}, {"big": True, "icon": "sparkle", "label": "Keydown\nStyles", "title": "Every Keydown style, by category: pick one to style the selection!", "menu": menu_9}, {"big": True, "icon": "search", "label": "Recall\nKeydown", "title": "Search every Keydown style and its syntax: type #R#, a style name, anything! (Ctrl+J, or Ctrl+Alt+J; Ask Lib is a button inside)", "run": run_56}]}, {"label": "Editing", "items": [{"stack": [{"sm": True, "icon": "search", "label": "Find", "kbd": "⌘F", "run": run_57}, {"sm": True, "icon": "reset", "label": "Replace", "run": run_58}]}]}, {"label": "More", "items": [{"big": True, "icon": "marginMarks", "label": "Margin\nMarks", "title": "Bars, badges and labels in the page margin: change bars in flat, gel, aero, neon, candy or double looks, stars, flags, notes...", "run": run_59}, {"stack": [{"sm": True, "icon": "arrowUp", "label": "Sort A to Z", "title": "Sort the selected paragraphs or list items!", "run": run_60}, {"sm": True, "icon": "arrowDown", "label": "Sort Z to A", "title": "Sort the selected paragraphs or list items backwards!", "run": run_61}]}]}]}, {"id": "insert", "label": "Insert", "groups": [{"label": "Pages", "items": [{"big": True, "icon": "newDoc", "label": "New\nPage", "title": "Add a page to this document (Ctrl/Cmd+Enter): the text after it starts on a fresh sheet!", "run": newPage}, {"stack": [{"sm": True, "icon": "divider", "label": "Divider", "title": "Insert a divider line: pick a style!", "menu": menu_10}, {"sm": True, "cls": "os-dim", "icon": "table", "label": "Blank Space", "title": "Leave empty room to write in, for practice sheets: pick a style!", "menu": menu_11}]}]}, {"label": "Illustrations", "items": [{"big": True, "icon": "table", "label": "Table", "title": "Insert a table, or bring one in from Imbuer!", "run": run_64}, {"big": True, "icon": "image", "label": "Picture", "run": run_65}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "search", "label": "OpenDB Images", "title": "Pick a free CC0 picture from OpenDB!", "run": run_66}, {"sm": True, "cls": "os-dim", "icon": "pen", "label": "Inkpath", "title": "Add an Inkpath drawing (.kv file)!", "run": run_67}]}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "cube", "label": "3D Scene", "title": "Build a 3D scene in Zonerider and put it here! (Double-click it later to keep editing)", "run": run_68}, {"sm": True, "cls": "os-dim", "icon": "bringFront", "label": "Image on Top", "title": "Add image on top of document (from your computer or OpenDB)", "menu": menu_12}, {"sm": True, "cls": "os-dim", "icon": "attach", "label": "File", "run": run_71}]}]}, {"label": "Links", "items": [{"big": True, "icon": "link", "label": "Link", "run": insertLink}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "pages", "label": "Bookmark", "title": "Name a place in the document!", "run": run_72}]}]}, {"label": "Header & Footer", "items": [{"big": True, "icon": "pages", "label": "Header &\nFooter", "title": "Text and page numbers at the top and bottom of every page!", "run": run_73}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "font", "label": "Drop Cap", "title": "A big first letter!", "menu": menu_13}]}]}, {"label": "Symbols", "items": [{"big": True, "icon": "symbol", "label": "Symbols", "title": "Arrows, math, Greek, currency and more!", "run": run_74}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "notes", "label": "Quick Parts", "title": "Save a piece of text and drop it back in whenever you like!", "menu": menu_14}, {"sm": True, "cls": "os-dim", "icon": "lines", "label": "Lorem Ipsum", "title": "Filler paragraphs!", "menu": menu_15}]}]}, {"label": "Captions", "items": [{"big": True, "icon": "tag", "label": "Insert\nCaption", "title": "Figure 1, Table 2... numbered for you!", "menu": menu_16}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "lines", "label": "Table of Figures", "title": "A clickable list of every caption!", "menu": menu_17}]}]}, {"label": "Blocks", "items": [{"big": True, "icon": "cube", "label": "Cards &\nBlocks", "title": "Progress bars, countdowns, ratings, steps, stat tiles, foldouts, timelines, charts, polls, quizzes and more, all written as Keydown text!", "menu": menu_18}]}, {"label": "Badges", "items": [{"big": True, "icon": "tag", "label": "Badge", "title": "A little chip with an icon: pick its words (or none), color, style, corners and icon!", "run": run_76}]}, {"label": "Templates", "items": [{"big": True, "icon": "templates", "label": "Templates", "title": "Snippets of Keydown you can save and paste: meeting notes, planners, letters and your own!", "run": run_77, "menu": menu_19}]}, {"label": "Math & Emoji", "items": [{"big": True, "icon": "sigma", "label": "Equation", "title": "Insert LaTeX math! (Or type $x^2$ then Space, or $$...$$ then Space)", "run": run_78, "menu": menu_20}, {"stack": [{"sm": True, "cls": "os-dim", "icon": "sparkle", "label": "Custom Emoji", "title": "Draw your own emoji or symbol on a square canvas and put it in your text!", "run": run_81}]}]}, {"label": "Text", "items": [{"stack": [{"sm": True, "cls": "os-dim", "icon": "calendar", "label": "Date", "run": run_82}, {"sm": True, "cls": "os-dim", "icon": "clock", "label": "Timestamp", "run": run_83}, {"sm": True, "cls": "os-dim", "icon": "code", "label": "Code Block", "run": run_84}]}]}, {"label": "Lists", "items": [{"big": True, "icon": "bullets", "label": "Bulleted\nList", "run": run_85}, {"big": True, "icon": "numbers", "label": "Numbered\nList", "run": run_86}]}]}, {"id": "layout", "label": "Layout", "groups": [{"label": "Page Setup", "items": [{"big": True, "icon": "margins", "label": "Margins", "menu": marginsMenu}, {"big": True, "icon": "orientation", "label": "Orientation", "menu": orientMenu}, {"big": True, "icon": "size", "label": "Size", "menu": sizeMenu}]}, {"label": "Pages", "items": [{"big": True, "icon": "pages", "label": "Pages\nView", "title": "Show the document as separate pages, like Word's Print Layout!", "run": run_87, "checked": checked_23}, {"big": True, "icon": "print", "label": "Print\nPreview", "title": "See the pages at the real size they will print: Letter paper, 100%, with every page margin!", "run": run_88, "checked": checked_24}, {"big": True, "icon": "web", "label": "Color\nPreview", "title": "See the pages in black and white, or as people with color blindness see them!", "menu": colorPreviewMenu}, {"big": True, "icon": "pages", "label": "Page Number\nFormat", "title": "Front matter with no numbers, Roman numerals, letters or Greek letters: the numbers change from the page where you place it!", "menu": pageNumberMenu}, {"stack": [{"check": True, "label": "Page Numbers", "get": get_2, "set": set_3}]}]}, {"label": "Page Background", "items": [{"big": True, "icon": "palette", "label": "Dark\nDocument", "title": "Turn the page dark (and use Dark Keydown for chips and styles). Choose a slight tint to match the current theme!", "menu": darkDocMenu, "checked": checked_25}, {"big": True, "icon": "background", "label": "Watermark", "menu": menu_21}, {"big": True, "icon": "margins", "label": "Page\nBorder", "menu": menu_22}]}, {"label": "Paragraph", "items": [{"big": True, "icon": "indent", "label": "Line\nSpacing", "menu": menu_23}, {"stack": [{"sm": True, "icon": "indent", "label": "Indent", "run": run_89}, {"sm": True, "icon": "outdent", "label": "Outdent", "run": run_90}]}]}, {"label": "Headers", "items": [{"big": True, "icon": "lines", "label": "Plain\nHeaders", "title": "Headers show only a size and a weight: no colors, lines or decoration! Saved in .kd files as {{plainheaders=true}}.", "run": run_91, "checked": checked_26}]}]}, {"id": "references", "label": "References", "groups": [{"label": "Table of Contents", "items": [{"big": True, "icon": "bullets", "label": "Table of\nContents", "title": "Insert a clickable table of contents built from your headings (with page numbers in Pages view)!", "run": run_92}, {"stack": [{"sm": True, "icon": "reset", "label": "Update Table", "run": run_93}]}]}, {"label": "Footnotes", "items": [{"big": True, "icon": "numbers", "label": "Insert\nFootnote", "title": "Add a numbered note at the caret; the note text goes at the end of the document!", "run": run_94}]}, {"label": "Cross-references", "items": [{"big": True, "icon": "link", "label": "Cross-\nreference", "title": "Link to a heading or bookmark, by its text or page number!", "run": run_95}, {"stack": [{"sm": True, "icon": "reset", "label": "Update Refs", "run": run_96}]}]}, {"label": "Citations", "items": [{"big": True, "icon": "notes", "label": "Insert\nCitation", "menu": menu_24}, {"big": True, "icon": "folder", "label": "Sources", "run": run_97}, {"big": True, "icon": "bullets", "label": "Bibliography", "title": "APA, MLA or Chicago, built from the sources you cited!", "run": run_98}]}, {"label": "Mail Merge", "items": [{"big": True, "icon": "folder", "label": "Mail\nMerge", "title": "One letter, many copies: fill «fields» from a Mainkey database (.kb), CSV or JSON!", "run": run_99}, {"big": True, "icon": "attach", "label": "Merge\nField", "menu": menu_25}]}]}, {"id": "review", "label": "Review", "groups": [{"label": "Proofing", "items": [{"big": True, "icon": "numbers", "label": "Word\nCount", "run": wordCount}, {"big": True, "icon": "search", "label": "Find &\nReplace", "run": run_100}, {"stack": [{"check": True, "label": "AutoCorrect", "get": get_3, "set": set_4}]}]}, {"label": "Comments", "items": [{"big": True, "icon": "annotate", "label": "New\nComment", "title": "Pin a note to the selected text!", "run": run_101}, {"stack": [{"check": True, "label": "Show Comments", "get": get_4, "set": set_5}]}]}, {"label": "Tracking", "items": [{"big": True, "icon": "pen", "label": "Track\nChanges", "title": "Mark every insertion and deletion so you can accept or reject it!", "run": run_102, "checked": checked_27}, {"stack": [{"sm": True, "icon": "check", "label": "Accept All", "run": run_103}, {"sm": True, "icon": "x", "label": "Reject All", "run": run_104}, {"sm": True, "icon": "search", "label": "Next Change", "run": run_105}]}, {"big": True, "icon": "web", "label": "Markup", "menu": menu_26}]}, {"label": "Speech", "items": [{"big": True, "icon": "play", "label": "Read\nAloud", "title": "Hear your document, sentence by sentence!", "run": run_109}]}, {"label": "Keydown", "items": [{"big": True, "icon": "code", "label": "Un-\nformat", "title": "Show every Keydown tag as plain text, so formatting mistakes are easy to spot!", "run": unformatDoc}, {"big": True, "icon": "check", "label": "Re-\nformat", "title": "Format the whole page again and check it for tags that could not be formatted!", "run": reformatDoc}]}, {"label": "Annotator", "items": [{"big": True, "icon": "annotate", "label": "Annotator", "title": "A pen tray: pick a pen and a color, then select text to mark it! Notes and a list of every mark too!", "run": run_110, "checked": checked_28}, {"big": True, "icon": "brush", "label": "Ink\nDrawing", "title": "Draw right on the page with the Annotate inks (Gel, Felt Pen, Highlighter, Neon, Crayon and the Theme Packs) in 13 colors!", "run": run_111}, {"stack": [{"sm": True, "icon": "bullets", "label": "All Marks", "run": run_112}]}]}, {"label": "Writing", "items": [{"big": True, "icon": "sparkle", "label": "Readability", "title": "Reading ease, school grade, reading time and your longest sentences!", "run": run_113}, {"big": True, "icon": "focus", "label": "Word\nGoal", "title": "Set a word goal and watch the progress bar at the bottom!", "run": run_114}, {"stack": [{"check": True, "label": "Mark Long Sentences", "get": get_5, "set": set_6}]}]}, {"label": "History", "items": [{"big": True, "icon": "save", "label": "Save\nVersion", "title": "Keep a named copy of this page that you can go back to!", "run": run_115}, {"big": True, "icon": "clock", "label": "Version\nHistory", "title": "See, preview and restore saved versions!", "run": run_116}]}, {"label": "Protect", "items": [{"big": True, "icon": "lock", "label": "Protect\nDocument", "title": "Set a password for this document", "run": run_117}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Editing", "items": [{"big": True, "icon": "pen", "label": "Visual", "title": "Edit the formatted page!", "run": run_118, "checked": checked_29}, {"big": True, "icon": "code", "label": "Source", "title": "Edit the page as Keydown text! Going back formats all of it!", "run": run_119, "checked": checked_30}, {"big": True, "icon": "codeTheme", "label": "Code\nTheme", "title": "Colors for Source mode and the Templates window: Monokai, Poolside or Poolside Light! Also: color chips and badges by their own color (off: one color for all)!", "menu": menu_27}]}, {"label": "Views", "items": [{"big": True, "icon": "pages", "label": "Pages", "title": "Print Layout: separate pages!", "run": run_122, "checked": checked_31}, {"big": True, "icon": "web", "label": "Continuous", "title": "One long page, like Word's Web Layout!", "run": run_123, "checked": checked_32}, {"big": True, "icon": "focus", "label": "Focus", "title": "Hide everything but the page (Esc to exit)!", "run": run_124}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Navigation Pane", "get": get_6, "set": set_7}, {"check": True, "label": "Floating Spheres", "get": get_7, "set": set_8}]}]}, {"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": zoomMenu}, {"big": True, "glyph": "100", "label": "100%", "run": run_125}, {"big": True, "icon": "web", "label": "Page\nWidth", "run": fitWidth}]}, {"label": "Appearance", "items": [{"big": True, "icon": "layout", "label": "Layout", "title": "Word or Writeout Classic", "menu": menu_28}]}]}, {"id": "utensils", "label": "Utensils", "groups": [{"label": "Highlight", "items": [{"big": True, "icon": "annotate", "label": "Start\nHighlighting", "title": "Turn highlighting on: select words and your highlighter paints its Keydown style on them! Esc stops.", "run": run_128, "checked": checked_33}, {"big": True, "icon": "plus", "label": "New\nHighlighter", "title": "Make a highlighter: pick a tool and a Keydown style like #C#text# or #:C:text:", "run": run_129}]}, {"label": "My highlighters", "items": [{"custom": custom_2}]}, {"label": "Motion", "items": [{"custom": custom_3}]}]}, {"id": "site", "label": "Site", "groups": [{"label": "Site", "items": [{"big": True, "icon": "layout", "label": "Site\nSettings", "title": "Name, logo, accent color and theme of your documentation site!", "run": run_130}, {"big": True, "icon": "pages", "label": "Navigation", "title": "Group pages into sidebar sections and hide pages!", "run": run_131}]}, {"label": "Pages", "items": [{"big": True, "icon": "pages", "label": "New\nPage", "title": "Add a page to the site: a page break starts the next page!", "run": newPage}]}, {"label": "Site view", "items": [{"big": True, "icon": "web", "label": "Site\nView", "title": "Edit the page inside your site: sidebar, search and table of contents around it!", "run": run_132, "checked": checked_34}, {"big": True, "icon": "code", "label": "Page\nSource", "title": "The Keydown text of just this page!", "run": run_133}]}, {"label": "Preview", "items": [{"big": True, "icon": "web", "label": "Preview\nSite", "title": "See your site with its sidebar, search and dark mode!", "run": run_134}]}, {"label": "Publish", "items": [{"big": True, "icon": "download", "label": "Export\nSite (ZIP)", "title": "A ZIP of plain HTML files you can host anywhere!", "run": run_135}, {"big": True, "icon": "web", "label": "One HTML\nFile", "title": "The whole site in a single HTML file!", "run": run_136}, {"big": True, "icon": "help", "label": "How to\nPublish", "run": run_137}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "help", "label": "Help\nDeck", "run": run_138}, {"big": True, "icon": "notebook", "label": "Keydown\nGuide", "title": "The Keydown article from OpenDB, with search", "run": run_139}, {"big": True, "icon": "keyboard", "label": "Shortcuts", "run": shortcuts}]}]}]
def shortcuts():
    rows = [["⌘B / ⌘I / ⌘U", "Bold, italic, underline"], ["⌘⇧E", "Exit formatting"], ["⌘K", "Search the ribbon"], ["⌘F", "Find"], ["⌘Z / ⌘⇧Z", "Undo / redo"], ["Esc", "Leave Focus mode, close menus"], ["\\ + Space", "Break out of a style to the right"], ["Double-click a ribbon tab", "Collapse or expand the ribbon"]]
    def map_r(r):
        return "<tr><td><b>" + OS.esc(r[0]) + "</b></td><td>" + OS.esc(r[1]) + "</td></tr>"
    OS.dialog("Keyboard Shortcuts", "<table class=\"wo-wc\">" + rows.map(map_r).join("") + "</table>")
# ---------- Phone mode: the Navigation pane is a drawer that starts closed ----------
# (tapping outside it, or picking something in it, closes it again; the ribbon's toggle opens it)
def phoneDrawer():
    if not OS.isPhone() or not prefs.nav:
        return
    prefs.nav = False
    applyView()
def on_click_7(e):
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
document.addEventListener("click", on_click_7, True)
# ---------- Boot ----------
def editor_2():
    return ed
def title_2():
    # the document's title is the name it has in File > Home (rename it there or here), else the open tab's name
    n = RadiiDocs.customName() if window.RadiiDocs and RadiiDocs.customName else ""
    if n:
        return n
    t = kdActiveTab()
    return t.name if t else "Main"
def rename_2(name):
    if window.RadiiDocs and RadiiDocs.setName:
        RadiiDocs.setName(name)
        return
    t = kdActiveTab()
    if t:
        t.name = name.substring(0, 60)
        kdSaveTabs()
        kdRenderTabs()
def run_140():
    download("kd")
    OS.flashSaved("Saved!")
def run_141():
    try:
        if window.kdBlockUndo:
            window.kdBlockUndo()
        else:
            document.execCommand("undo")
    except Exception as e:
        pass
    paginateSoon()
def run_142():
    try:
        if window.kdBlockRedo:
            window.kdBlockRedo()
        else:
            document.execCommand("redo")
    except Exception as e:
        pass
    paginateSoon()
def status_2():
    s = stats()
    goal = PRO().goalStatus() if PRO().goalStatus else ""
    return ["Page <b>" + currentPage() + "</b> of <b>" + pageCount + "</b>"].concat([goal] if goal else []).concat(["<b>" + s.words.toLocaleString() + "</b> word" + ("" if s.words == 1 else "s"), "<b>" + s.chars.toLocaleString() + "</b> characters", OS.esc((kdActiveTab() or {}).name or "")])
def run_143():
    prefs.nav = not prefs.nav
    savePrefs()
    applyView()
def active_8():
    return prefs.nav
def run_144():
    setFocus(True)
def active_9():
    return prefs.focus
def run_145():
    setPagesView(True)
def active_10():
    return prefs.pages
def run_146():
    setPagesView(False)
def active_11():
    return not prefs.pages
def get_8():
    return prefs.zoom
def search_extra(q):
    if regex(r"^temp:", "").test(q):
        return window.WriteoutTemplates.searchHits(q.slice(5)) if window.WriteoutTemplates else []
    out = []
    try:
        def each_t_2(t):
            if t.name.toLowerCase().indexOf(q) != -1:
                def run_147():
                    kdActivateTab(t.id)
                out.push({"label": "Go to page \"" + t.name + "\"", "icon": "page", "where": "Pages", "it": {"run": run_147}})
        kdTabs.forEach(each_t_2)
    except Exception as e:
        pass
    return out
def on_layout():
    applyView()
OS.init({"app": "Writeout", "officeName": "Word", "kind": "word", "key": "writeout", "icon": "favicon-96.png", "officeHint": "A ribbon, a Navigation pane, real Pages and a status bar, like Microsoft Word!", "classicHint": "The original Writeout: glass sidebars, gel buttons and floating spheres!", "theme": {"accent": "#0284c7", "accent-d": "#0369a1", "accent-l": "#e0f2fe", "title": "#0284c7", "gel1": "#38bdf8", "gel2": "#0284c7", "gel-border": "#7dd3fc", "gel-glow": "rgba(2, 132, 199, 0.35)", "glow": "rgba(125, 211, 252, 0.9)", "thumb-bg": "#0f172a"}, "editor": editor_2, "keepSelection": True, "nova": True, "title": title_2, "rename": rename_2, "qat": [{"icon": "save", "title": "Save a copy (.kd)", "run": run_140}, {"icon": "undo", "title": "Undo (⌘Z)", "run": run_141}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": run_142}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": status_2, "views": [{"icon": "navPane", "title": "Navigation Pane", "run": run_143, "active": active_8}, {"icon": "focus", "title": "Focus", "run": run_144, "active": active_9}, {"icon": "pages", "title": "Pages (Print Layout)", "run": run_145, "active": active_10}, {"icon": "web", "title": "Continuous (Web Layout)", "run": run_146, "active": active_11}], "zoom": {"get": get_8, "set": setZoom, "min": 50, "max": 200}, "searchExtra": search_extra, "onLayout": on_layout})
phoneDrawer()
# Classic Settings gets the layout cards too!
classicBody = document.querySelector("#settings-modal-overlay .dialog-body-scroll")
if classicBody:
    h = document.createElement("h4")
    h.textContent = "Layout — Word or Writeout Classic"
    cards = OS.layoutCards()
    cards.classList.add("wo-classic-cards")
    classicBody.insertBefore(cards, classicBody.firstChild)
    classicBody.insertBefore(h, cards)
    sBtn = document.getElementById("settings-trigger-btn")
    if sBtn:
        sBtn.addEventListener("click", OS.syncLayoutCards)
# Keep pages, status and ribbon state fresh!
ed.addEventListener("input", paginateSoon)
MutationObserver(paginateSoon).observe(ed, {"childList": True, "subtree": True, "characterData": True})
def fn_3():
    def later_5():
        captureSheetBg()
        paginateSoon()
    setTimeout(later_5, 30)
MutationObserver(fn_3).observe(ed, {"attributes": True, "attributeFilter": ["class"]})
ed.addEventListener("load", paginateSoon, True)
window.addEventListener("resize", paginateSoon)
if document.fonts and document.fonts.ready:
    document.fonts.ready.then(paginateSoon)
def on_keydown(e):
    if not office():
        return
    if e.key == "Escape" and prefs.focus:
        setFocus(False)
        return
    mod = e.metaKey or e.ctrlKey
    if mod and not e.shiftKey and not e.altKey and e.key.toLowerCase() == "f":
        e.preventDefault()
        findDialog(False)
document.addEventListener("keydown", on_keydown)
pagesAdd = document.getElementById("pages-add-btn")
if pagesAdd:
    def on_click_8():
        newPage()
    pagesAdd.addEventListener("click", on_click_8)
def on_selectionchange():
    if ed.contains((window.getSelection() or {}).anchorNode or None):
        pageList()
document.addEventListener("selectionchange", on_selectionchange)
# Page tabs re-render the canvas: re-paginate after every switch!
tabsList = document.getElementById("doc-tabs-list")
if tabsList:
    def on_click_9():
        setTimeout(paginateSoon, 30)
    tabsList.addEventListener("click", on_click_9)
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
    st = document.getElementById("wo-print-page")
    if not st:
        st = document.createElement("style")
        st.id = "wo-print-page"
        document.head.appendChild(st)
    d = pageDims()
    m = MARGINS[prefs.margins] or MARGINS.normal
    st.textContent = "@media print { @page { size: " + d.w + "px " + d.h + "px; margin: 0; } }" if on else ""
# Firefox: the chips and divider lines are drawn ahead of time as high-resolution pictures (print-raster.js), a moment after the page changes
def fn_4():
    if not window.KdPrintRaster or not KdPrintRaster.active:
        return
    t = 0
    def go():
        clearTimeout(t)
        def later_6():
            try:
                KdPrintRaster.prepare(ed)
            except Exception as e:
                pass
        t = setTimeout(later_6, 1200)
    MutationObserver(go).observe(ed, {"childList": True, "subtree": True, "characterData": True, "attributes": True, "attributeFilter": ["class", "style"]})
    setTimeout(go, 1500)
fn_4()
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
        sp = sh.querySelector(".wo-pnum")
        return sp.textContent if sp else ""
    labels = Array.from(sheets.children).map(map_sh)
    if not labels.length:
        return
    H = pageDims().h
    box = document.createElement("div")
    box.className = "wo-print-nums"
    box.setAttribute("aria-hidden", "true")
    def each_t_3(t, i):
        if not t:
            return
        sp = document.createElement("span")
        sp.textContent = t
        sp.style.top = (i + 1) * H + "px"
        box.appendChild(sp)
    labels.forEach(each_t_3)
    zoomer.appendChild(box)
    zoomer.style.setProperty("--wo-print-h", labels.length * H - 1 + "px")
    document.body.classList.add("wo-printnums")
def printNumbersOff():
    def each_b_3(b):
        b.remove()
    Array.from(document.querySelectorAll(".wo-print-nums")).forEach(each_b_3)
    document.body.classList.remove("wo-printnums")
    if zoomer:
        zoomer.style.removeProperty("--wo-print-h")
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
    def map_c_5(c):
        def run_148():
            setColorPreview(c[0])
        return {"label": c[1], "checked": colorPreview == c[0], "run": run_148}
    return COLOR_PREVIEWS.map(map_c_5)
# Print Preview: the pages exactly as they will print (real paper size, 100%, no gaps)
def setPreview(on):
    previewing = not not on
    GAP = 0 if previewing or printing else 28
    applyView()
    OS.toast("Print Preview: the pages at their real printed size!" if previewing else "Print Preview off!")
applyView()
def page_count():
    return pageCount
window.WriteoutWord = {"setPreview": setPreview, "paginate": paginate, "applyView": applyView, "prefs": prefs, "pageCount": page_count}
