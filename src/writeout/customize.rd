# radix: js wrap
# Writeout Customize: a side panel with a lot of ways to change how the editor and the interface look.
# Everything is saved in this browser (writeout_custom) and applied through one <style> tag built from the settings, so only what you changed is overridden.
# Open it with the sliders button in the bottom right corner or with Ctrl+Shift+, ; Zen mode (Ctrl+Shift+Z) hides all the chrome, and Esc brings it back.
js("'use strict'")
KEY = "writeout_custom"
FONTS = {"": "Default", "Georgia, \"Times New Roman\", serif": "Georgia", "\"Iowan Old Style\", \"Palatino Linotype\", Palatino, serif": "Palatino", "\"Helvetica Neue\", Helvetica, Arial, sans-serif": "Helvetica", "Inter, system-ui, -apple-system, \"Segoe UI\", sans-serif": "Inter", "ui-rounded, \"SF Pro Rounded\", \"Arial Rounded MT Bold\", Nunito, sans-serif": "Rounded", "\"Courier New\", Courier, monospace": "Courier", "ui-monospace, \"JetBrains Mono\", \"SF Mono\", Menlo, Consolas, monospace": "Mono", "\"Comic Sans MS\", \"Chalkboard SE\", cursive": "Handwritten", "\"Times New Roman\", Times, serif": "Times"}
PATTERNS = {"none": "Plain", "dots": "Dots", "grid": "Grid", "lines": "Lines", "paper": "Graph paper"}
GRADS = {"none": "None", "aurora": "linear-gradient(135deg, #1b2a49 0%, #2a4d69 45%, #2e7d6b 100%)", "sunset": "linear-gradient(135deg, #3a1c71 0%, #d76d77 55%, #ffaf7b 100%)", "ocean": "linear-gradient(160deg, #0f2027 0%, #203a43 50%, #2c5364 100%)", "peach": "linear-gradient(135deg, #fbe3d4 0%, #f7c6c7 60%, #e8b4d4 100%)", "mint": "linear-gradient(135deg, #d4f1e4 0%, #c3e7f0 100%)", "dusk": "linear-gradient(160deg, #232526 0%, #414345 100%)"}
DEF = {"font": "", "size": 0, "lh": 0, "ls": 0, "para": -1, "ink": "", "link": "", "hfont": "", "hcolor": "", "hweight": 0, "indent": 0, "justify": False, "hyphens": False, "width": 0, "caret": "", "sel": "", "spell": True, "bold": "", "mark": "", "paper": "", "shadow": "default", "pradius": -1, "pborder": False, "desk": "", "pattern": "none", "grad": "none", "pagepad": 0, "pagein": True, "accent": "", "uiscale": 100, "uiradius": -1, "uiopacity": 100, "uiblur": -1, "frost": False, "trSide": 100, "trFoot": 100, "trMenu": 100, "uifont": "", "chips": True, "sidebar": True, "scroll": True, "motion": True, "density": "default", "labels": True, "pillpos": "default"}
cfg = load()
def load():
    o = {}
    try:
        o = JSON.parse(localStorage.getItem(KEY) or "{}") or {}
    except Exception as e:
        o = {}
    return Object.assign({}, DEF, clean(o))
def clean(o):
    r = {}
    def _cbpbu1_1(k):
        if (k in o) and ((typeof(o[k])) == (typeof(DEF[k]))):
            r[k] = o[k]
    Object.keys(DEF).forEach(_cbpbu1_1)
    return r
def save():
    try:
        localStorage.setItem(KEY, JSON.stringify(diff()))
    except Exception as e:
        pass
def diff():
    r = {}
    def _cbpbu1_2(k):
        if cfg[k] != DEF[k]:
            r[k] = cfg[k]
    Object.keys(DEF).forEach(_cbpbu1_2)
    return r
HEX = regex("^#[0-9a-f]{6}$", "i")
def _cbpbu1_3(v):
    return v if HEX.test(v) else ""
c = _cbpbu1_3
# ---------- the style sheet built from the settings ----------
tag = document.createElement("style")
tag.id = "wc-style"
document.head.appendChild(tag)
def rgba(v):
    m = regex("rgba?\\(\\s*([\\d.]+)[ ,]+([\\d.]+)[ ,]+([\\d.]+)(?:[ ,/]+([\\d.]+%?))?", "").exec(v or "")
    if not m:
        var h = regex("^\\s*#([0-9a-f]{6})\\s*$", "i").exec(v or "")
        return [parseInt(h[1].slice(0, 2), 16), parseInt(h[1].slice(2, 4), 16), parseInt(h[1].slice(4, 6), 16), 1] if h else None
    a = 1 if (m[4] == None) else ((parseFloat(m[4]) / 100) if regex("%$", "").test(m[4]) else parseFloat(m[4]))
    return [Math.round(m[1]), Math.round(m[2]), Math.round(m[3]), a]
def css():
    s = []
    C = "#wysiwyg-canvas"
    k = cfg
    if k.font:
        s.push(((((((((C + ",") + C) + " p,") + C) + " li,") + C) + " td{font-family:") + k.font.replace(regex("[{};<]", "g"), "")) + " !important}")
    if k.size:
        s.push(((C + "{font-size:") + (14 + k.size)) + "px !important}")
    if k.lh:
        s.push(((((((C + ",") + C) + " p,") + C) + " li{line-height:") + (k.lh / 10)) + " !important}")
    if k.ls:
        s.push(((C + "{letter-spacing:") + (k.ls / 100)) + "em}")
    if k.para >= 0:
        s.push(((((C + " p,") + C) + " div:not([class]){margin-top:0 !important;margin-bottom:") + (k.para / 10)) + "em !important}")
    if c(k.ink):
        s.push(((((((C + ",") + C) + " p,") + C) + " li{color:") + k.ink) + "}")
    if c(k.link):
        s.push(((C + " a{color:") + k.link) + " !important}")
    if c(k.bold):
        s.push(((((C + " b,") + C) + " strong{color:") + k.bold) + "}")
    if c(k.mark):
        s.push(((C + " mark{background:") + k.mark) + " !important;color:#1a1a1a}")
    if k.hfont:
        s.push(((C + " :is(h1,h2,h3,h4,h5,h6){font-family:") + k.hfont.replace(regex("[{};<]", "g"), "")) + " !important}")
    if c(k.hcolor):
        s.push(((C + " :is(h1,h2,h3,h4,h5,h6){color:") + k.hcolor) + " !important}")
    if k.hweight:
        s.push(((C + " :is(h1,h2,h3,h4,h5,h6){font-weight:") + k.hweight) + " !important}")
    if k.indent:
        s.push(((C + " p{text-indent:") + (k.indent / 10)) + "em}")
    if k.justify:
        s.push(C + " p{text-align:justify}")
    if k.hyphens:
        s.push(C + "{hyphens:auto;-webkit-hyphens:auto}")
    if k.width:
        s.push(((("body:not(.wo-pages) " + C) + "{max-width:") + k.width) + "ch !important;margin-left:auto !important;margin-right:auto !important}")
    if c(k.caret):
        s.push(((C + "{caret-color:") + k.caret) + "}")
    if c(k.sel):
        s.push(((((C + " ::selection,") + C) + "::selection{background:") + k.sel) + " !important;color:#fff}")
    if c(k.paper):
        s.push(((((((".wo-sheet{background:" + k.paper) + " !important}") + "body:not(.wo-pages) ") + C) + "{background:") + k.paper) + " !important}")
    if k.shadow == "none":
        s.push(".wo-sheet{box-shadow:none !important}")
    elif k.shadow == "soft":
        s.push(".wo-sheet{box-shadow:0 2px 10px rgba(0,0,0,.12) !important}")
    elif k.shadow == "strong":
        s.push(".wo-sheet{box-shadow:0 18px 60px rgba(0,0,0,.45),0 2px 6px rgba(0,0,0,.25) !important}")
    if k.pradius >= 0:
        s.push((".wo-sheet{border-radius:" + k.pradius) + "px !important}")
    if k.pborder:
        s.push(".wo-sheet{outline:1px solid rgba(128,128,128,.4)}")
    if k.pagepad:
        s.push(((("body:not(.wo-pages) " + C) + "{padding:") + k.pagepad) + "px !important}")
    if not k.pagein:
        s.push("#wo-zoomer{animation:none !important}")
    bg = []
    if k.pattern == "dots":
        bg.push("radial-gradient(rgba(128,128,128,.35) 1px, transparent 1.4px) 0 0/22px 22px")
    if k.pattern == "grid":
        bg.push("linear-gradient(rgba(128,128,128,.18) 1px, transparent 1px) 0 0/28px 28px", "linear-gradient(90deg, rgba(128,128,128,.18) 1px, transparent 1px) 0 0/28px 28px")
    if k.pattern == "lines":
        bg.push("repeating-linear-gradient(0deg, rgba(128,128,128,.2) 0 1px, transparent 1px 30px)")
    if k.pattern == "paper":
        bg.push("linear-gradient(rgba(60,140,200,.22) 1px, transparent 1px) 0 0/20px 20px", "linear-gradient(90deg, rgba(60,140,200,.22) 1px, transparent 1px) 0 0/20px 20px")
    if (k.grad != "none") and GRADS[k.grad]:
        bg.push(GRADS[k.grad])
    if bg.length or c(k.desk):
        s.push(((".canvas-scrollbox,#wo-stage{" + ((("background-color:" + k.desk) + " !important;") if c(k.desk) else "")) + ((("background-image:" + bg.join(",")) + " !important;background-attachment:local;") if bg.length else "")) + "}")
    if c(k.accent):
        s.push(((((("body{--tw-accent:" + k.accent) + " !important;--nv-primary:") + k.accent) + " !important;--os-accent:") + k.accent) + " !important}")
    if k.uiscale != 100:
        s.push(("#tw-pill,#tw-tray,#tw-foot{zoom:" + (k.uiscale / 100)) + "}")
    if k.uiradius >= 0:
        s.push(((("#tw-tray,#sidebar,#format-sidebar{border-radius:" + k.uiradius) + "px !important}#tw-pill{border-radius:") + Math.max(k.uiradius, 6)) + "px !important}")
    if k.uiopacity != 100:
        s.push(("#tw-pill,#tw-tray{background:color-mix(in srgb,var(--tw-card,#222) " + k.uiopacity) + "%,transparent) !important}")
    if k.uiblur >= 0:
        s.push(((("#tw-pill,#tw-tray{-webkit-backdrop-filter:blur(" + k.uiblur) + "px) !important;backdrop-filter:blur(") + k.uiblur) + "px) !important}")
    # ----- Frosted glass and see-through panels: each area keeps its own color (read from the page, so every layout and theme works) and gets only less of it -----
    AREAS = {"tool": "#tw-pill,#tw-tray", "side": "#sidebar,#format-sidebar", "foot": "#tw-foot .tw-chip,#tw-foot > *", "menu": ".nv-pop,.wc-panel"}
    FR = "#tw-pill,#tw-tray,#sidebar,#format-sidebar,.nv-pop,.wc-panel"
    amount = {"tool": k.uiopacity, "side": k.trSide, "foot": k.trFoot, "menu": k.trMenu}
    if ((k.frost or (amount.side < 100)) or (amount.foot < 100)) or (amount.menu < 100):
        tag.media = "not all"
        # look at the real colors first, without our own rules
        def _cbpbu1_4(a):
            if a == "menu":
                if amount.menu < 100:
                    s.push(((AREAS.menu + "{background:color-mix(in srgb,var(--tw-card,#222) ") + amount.menu) + "%,transparent) !important}")
                return
            if (a == "tool") and (not k.frost):
                return
            # the toolbar opacity above already handles itself
            if (amount[a] >= 100) and (not k.frost):
                return
            e = document.querySelector(AREAS[a].split(",")[0]) or document.querySelector(AREAS[a].split(",").pop())
            if not e:
                return
            cs = getComputedStyle(e)
            var bg = rgba(cs.backgroundColor)
            line = rgba(cs.borderTopColor)
            if ((a != "tool") and (amount[a] < 100)) and bg:
                s.push(((((((((AREAS[a] + "{background:rgba(") + bg[0]) + ",") + bg[1]) + ",") + bg[2]) + ",") + ((bg[3] * amount[a]) / 100).toFixed(3)) + ") !important}")
            if k.frost and (a != "foot"):
                # an inner glow with no offset in the color of the panel's own outline (or the accent when it has none)
                var lc = line if (line and (line[3] > 0.05)) else (rgba(getComputedStyle(document.body).getPropertyValue("--tw-accent")) or [120, 190, 255, 1])
                s.push(((((((((((((AREAS[a] + "{box-shadow:inset 0 0 16px 1px rgba(") + lc[0]) + ",") + lc[1]) + ",") + lc[2]) + ",.55),inset 0 0 0 1px rgba(") + lc[0]) + ",") + lc[1]) + ",") + lc[2]) + ",.35),0 8px 28px rgba(0,0,0,.22) !important}")
        Object.keys(AREAS).forEach(_cbpbu1_4)
        tag.media = ""
        if k.frost:
            s.push(((((FR + ",#tw-foot > *{-webkit-backdrop-filter:blur(") + (k.uiblur if (k.uiblur >= 0) else 14)) + "px) saturate(1.4) !important;backdrop-filter:blur(") + (k.uiblur if (k.uiblur >= 0) else 14)) + "px) saturate(1.4) !important}")
        if ((k.frost and (k.grad == "none")) and (k.pattern == "none")) and (not c(k.desk)):
            s.push(".canvas-scrollbox,#wo-stage{background-image:radial-gradient(60% 50% at 18% 12%,rgba(120,170,255,.22),transparent 70%),radial-gradient(55% 50% at 85% 85%,rgba(255,150,200,.18),transparent 70%) !important;background-attachment:local}")
    if k.uifont:
        s.push(((("body{--tw-font:" + k.uifont.replace(regex("[{};<]", "g"), "")) + " !important}#tw-pill,#tw-tray,#tw-foot,#sidebar{font-family:") + k.uifont.replace(regex("[{};<]", "g"), "")) + " !important}")
    if not k.chips:
        s.push("#tw-foot{display:none !important}")
    if not k.sidebar:
        s.push("#sidebar,#format-sidebar{display:none !important}")
    if not k.scroll:
        s.push("*{scrollbar-width:none !important}*::-webkit-scrollbar{display:none !important}")
    if not k.motion:
        s.push("*,*::before,*::after{animation-duration:.001s !important;animation-delay:0s !important;transition-duration:.001s !important;scroll-behavior:auto !important}")
    if k.density == "compact":
        s.push("#tw-tray{padding:8px 4px !important}#tw-tray .tw-group{padding:0 9px !important}#tw-pill .tw-tab{padding:6px 10px !important}")
    if k.density == "roomy":
        s.push("#tw-tray{padding:22px 14px !important}#tw-tray .tw-group{padding:0 22px !important}#tw-pill .tw-tab{padding:12px 18px !important}")
    if not k.labels:
        s.push("#tw-tray .tw-group h4{display:none !important}")
    tag.textContent = s.join("\n")
    document.body.classList.toggle("wc-zen", not (not zen))
    ed = document.getElementById("wysiwyg-canvas")
    if ed:
        ed.spellcheck = not (not k.spell)
zen = False
def setZen(v):
    zen = not (not v)
    css()
    if zen:
        hint("Zen mode: press Esc to bring everything back")
        closePanel()
def hint(t):
    h = document.createElement("div")
    h.className = "wc-hint"
    h.textContent = t
    document.body.appendChild(h)
    def _cbpbu1_5():
        h.classList.add("out")
        def _cbpbu1_6():
            h.remove()
        setTimeout(_cbpbu1_6, 400)
    setTimeout(_cbpbu1_5, 2400)
# ---------- the panel ----------
TABS = [["text", "Text"], ["page", "Page"], ["color", "Colors"], ["ui", "Interface"], ["focus", "Focus"], ["presets", "Presets"]]
panel = None
btn = None
tabNow = "text"
def el(t, cl, h):
    e = document.createElement(t)
    if cl:
        e.className = cl
    if h != None:
        e.innerHTML = h
    return e
def row(label, ctl, hintText):
    r = el("div", "wc-row")
    l = el("label", None)
    l.textContent = label
    if hintText:
        l.title = hintText
    r.append(l, ctl)
    return r
def range(key, min, max, step, fmt, def_):
    w = el("div", "wc-range")
    i = el("input")
    o = el("output")
    i.type = "range"
    i.min = min
    i.max = max
    i.step = step
    i.value = (def_ if (def_ != None) else min) if (cfg[key] < min) else cfg[key]
    def _cbpbu1_7():
        o.textContent = "auto" if (cfg[key] == DEF[key]) else fmt(cfg[key])
    show = _cbpbu1_7
    def _cbpbu1_8():
        cfg[key] = Number(i.value)
        show()
        css()
        save()
    i.oninput = _cbpbu1_8
    o.title = "Click to reset"
    def _cbpbu1_9():
        cfg[key] = DEF[key]
        i.value = (def_ if (def_ != None) else min) if (DEF[key] < min) else DEF[key]
        show()
        css()
        save()
    o.onclick = _cbpbu1_9
    show()
    w.append(i, o)
    return w
def select(key, map):
    s = el("select", "wc-sel")
    def _cbpbu1_10(v):
        o = el("option")
        o.value = v
        o.textContent = map[v] if (((typeof(map[v])) == "string") and (not GRADS[v])) else ("None" if (v == "none") else (v[0].toUpperCase() + v.slice(1)))
        if v == cfg[key]:
            o.selected = True
        s.appendChild(o)
    Object.keys(map).forEach(_cbpbu1_10)
    def _cbpbu1_11():
        cfg[key] = s.value
        css()
        save()
    s.onchange = _cbpbu1_11
    return s
def colour(key):
    w = el("div", "wc-color")
    i = el("input")
    b = el("button", None, "Auto")
    i.type = "color"
    i.value = c(cfg[key]) or "#888888"
    b.type = "button"
    b.title = "Back to automatic"
    def _cbpbu1_12():
        cfg[key] = i.value
        w.classList.add("set")
        css()
        save()
    i.oninput = _cbpbu1_12
    def _cbpbu1_13():
        cfg[key] = ""
        w.classList.remove("set")
        css()
        save()
    b.onclick = _cbpbu1_13
    if c(cfg[key]):
        w.classList.add("set")
    w.append(i, b)
    return w
def toggle(key):
    l = el("label", "wc-sw")
    i = el("input")
    i.type = "checkbox"
    i.checked = not (not cfg[key])
    def _cbpbu1_14():
        cfg[key] = i.checked
        css()
        save()
    i.onchange = _cbpbu1_14
    l.append(i, el("span"))
    return l
def seg(key, opts):
    w = el("div", "wc-seg")
    def _cbpbu1_15(v):
        b = el("button", "on" if (cfg[key] == v) else "", opts[v])
        b.type = "button"
        def _cbpbu1_16():
            cfg[key] = v
            def _cbpbu1_17(x):
                x.classList.remove("on")
            [].forEach.call(w.children, _cbpbu1_17)
            b.classList.add("on")
            css()
            save()
        b.onclick = _cbpbu1_16
        w.appendChild(b)
    Object.keys(opts).forEach(_cbpbu1_15)
    return w
fontsHeading = FONTS
def _cbpbu1_18(p):
    def _cbpbu1_19(v):
        return (14 + v) + " px"
    def _cbpbu1_20(v):
        return (v / 10).toFixed(1)
    def _cbpbu1_21(v):
        return (v / 100).toFixed(2) + " em"
    def _cbpbu1_22(v):
        return (v / 10).toFixed(1) + " em"
    def _cbpbu1_23(v):
        return (v / 10).toFixed(1) + " em"
    def _cbpbu1_24(v):
        return v + " chars"
    def _cbpbu1_25(v):
        return String(v)
    p.append(row("Font", select("font", FONTS)), row("Text size", range("size", -4, 14, 1, _cbpbu1_19)), row("Line height", range("lh", 10, 30, 1, _cbpbu1_20, 16)), row("Letter spacing", range("ls", -5, 20, 1, _cbpbu1_21, 0)), row("Space after paragraphs", range("para", 0, 30, 1, _cbpbu1_22, 6)), row("First line indent", range("indent", 0, 40, 1, _cbpbu1_23)), row("Justify text", toggle("justify")), row("Hyphenate words", toggle("hyphens")), row("Reading width", range("width", 30, 120, 1, _cbpbu1_24, 70), "Only for the plain (no pages) view"), row("Spell check underlines", toggle("spell")), el("div", "wc-h", "Headings"), row("Heading font", select("hfont", fontsHeading)), row("Heading weight", range("hweight", 300, 900, 100, _cbpbu1_25, 700)), row("Heading color", colour("hcolor")))
def _cbpbu1_26(p):
    def _cbpbu1_27(v):
        return v + " px"
    def _cbpbu1_28(v):
        return v + " px"
    p.append(row("Paper color", colour("paper")), row("Page shadow", seg("shadow", {"none": "None", "soft": "Soft", "default": "Normal", "strong": "Deep"})), row("Page corners", range("pradius", 0, 28, 1, _cbpbu1_27, 0)), row("Page outline", toggle("pborder")), row("Padding (plain view)", range("pagepad", 0, 120, 4, _cbpbu1_28)), row("Page slide-in animation", toggle("pagein")), el("div", "wc-h", "Desk behind the page"), row("Desk color", colour("desk")), row("Pattern", select("pattern", PATTERNS)), row("Gradient", select("grad", GRADS)))
def _cbpbu1_29(p):
    p.append(row("Text color", colour("ink")), row("Bold text color", colour("bold")), row("Link color", colour("link")), row("Highlighter color", colour("mark")), row("Cursor color", colour("caret")), row("Selection color", colour("sel")), el("div", "wc-h", "Interface"), row("Accent color", colour("accent")))
def _cbpbu1_30(p):
    def _cbpbu1_31(v):
        return v + "%"
    def _cbpbu1_32(v):
        return v + " px"
    def _cbpbu1_33(v):
        return v + "%"
    def _cbpbu1_34(v):
        return v + "%"
    def _cbpbu1_35(v):
        return v + "%"
    def _cbpbu1_36(v):
        return v + "%"
    def _cbpbu1_37(v):
        return v + " px"
    p.append(row("Interface size", range("uiscale", 75, 140, 5, _cbpbu1_31)), row("Corner roundness", range("uiradius", 0, 36, 1, _cbpbu1_32, 14)), el("div", "wc-h", "Frosted glass and see-through panels"), row("Frosted glass", toggle("frost"), "A soft inner glow in the color of each panel outline, a blur behind the panels and a gentle glow on the desk"), row("Toolbar solidity", range("uiopacity", 30, 100, 5, _cbpbu1_33), "100% is solid, lower lets the page show through"), row("Side pane solidity", range("trSide", 20, 100, 5, _cbpbu1_34)), row("Status chips solidity", range("trFoot", 20, 100, 5, _cbpbu1_35)), row("Menus and windows solidity", range("trMenu", 40, 100, 5, _cbpbu1_36)), row("Blur behind panels", range("uiblur", 0, 40, 1, _cbpbu1_37, 14)), el("div", "wc-h", "Interface"), row("Interface font", select("uifont", FONTS)), row("Toolbar spacing", seg("density", {"compact": "Tight", "default": "Normal", "roomy": "Roomy"})), row("Group names in the toolbar", toggle("labels")), row("Status chips", toggle("chips")), row("Side pane", toggle("sidebar")), row("Scrollbars", toggle("scroll")), row("Animations", toggle("motion")))
def _cbpbu1_38(p):
    z = el("button", "wc-big", "Start Zen mode")
    z.type = "button"
    def _cbpbu1_39():
        setZen(True)
    z.onclick = _cbpbu1_39
    p.append(el("p", "wc-note", "Zen mode hides the toolbar, side pane and chips so only your writing is left. Press Esc to bring them back. Shortcut: Ctrl+Shift+Z."), z)
    t = el("button", "wc-big alt", "Typewriter column")
    t.type = "button"
    t.title = "Narrow centered column, big serif text, no side pane"
    def _cbpbu1_40():
        apply(PRESETS.typewriter)
        render()
    t.onclick = _cbpbu1_40
    p.append(t, el("p", "wc-note", "The Typewriter column is a ready-made preset. More on the Presets tab!"))
def _cbpbu1_41(p):
    g = el("div", "wc-presets")
    def _cbpbu1_42(n):
        b = el("button", "wc-preset", ((("<b>" + PRESETS[n].name) + "</b><span>") + PRESETS[n].about) + "</span>")
        b.type = "button"
        def _cbpbu1_43():
            apply(PRESETS[n])
            render()
            hint(PRESETS[n].name + " applied")
        b.onclick = _cbpbu1_43
        g.appendChild(b)
    Object.keys(PRESETS).forEach(_cbpbu1_42)
    p.appendChild(g)
    ex = el("textarea", "wc-json")
    ex.placeholder = "Settings code: copy it to share, or paste one here and press Import"
    ex.value = JSON.stringify(diff())
    imp = el("button", "wc-big alt", "Import")
    imp.type = "button"
    def _cbpbu1_44():
        try:
            var o = clean(JSON.parse(ex.value or "{}"))
            cfg = Object.assign({}, DEF, o)
            css()
            save()
            render()
            hint("Imported")
        except Exception as e:
            hint("That settings code is not valid")
    imp.onclick = _cbpbu1_44
    rs = el("button", "wc-big dng", "Reset everything")
    rs.type = "button"
    def _cbpbu1_45():
        cfg = Object.assign({}, DEF)
        css()
        save()
        render()
        hint("Back to the defaults")
    rs.onclick = _cbpbu1_45
    p.append(ex, imp, rs)
BUILD = {"text": _cbpbu1_18, "page": _cbpbu1_26, "color": _cbpbu1_29, "ui": _cbpbu1_30, "focus": _cbpbu1_38, "presets": _cbpbu1_41}
PRESETS = {"manuscript": {"name": "Manuscript", "about": "Serif, indented, justified", "v": {"font": "Georgia, \"Times New Roman\", serif", "size": 2, "lh": 18, "indent": 15, "justify": True, "hyphens": True, "para": 0, "paper": "#fbf7ee", "ink": "#2a2118"}}, "midnight": {"name": "Midnight focus", "about": "Dark page, blue accent", "v": {"paper": "#161a26", "ink": "#d9deef", "desk": "#0d1018", "hcolor": "#9db4ff", "link": "#8aa4ff", "caret": "#8aa4ff", "sel": "#3a4b8f", "accent": "#8aa4ff", "shadow": "strong"}}, "typewriter": {"name": "Typewriter", "about": "Mono, narrow column, calm", "v": {"font": "\"Courier New\", Courier, monospace", "size": 3, "lh": 19, "width": 62, "pattern": "none", "sidebar": False, "chips": False, "paper": "#f4efe3", "ink": "#2b2b2b", "caret": "#c0392b", "shadow": "none"}}, "softpaper": {"name": "Soft paper", "about": "Warm and gentle", "v": {"paper": "#fffaf0", "ink": "#3d352b", "desk": "#efe6d4", "pattern": "dots", "pradius": 10, "shadow": "soft", "accent": "#b9824a", "hcolor": "#8a5a2c"}}, "contrast": {"name": "High contrast", "about": "Big, black on white", "v": {"size": 5, "lh": 18, "ink": "#000000", "paper": "#ffffff", "desk": "#d8d8d8", "link": "#0033cc", "hweight": 900, "shadow": "none", "pborder": True, "uiscale": 115}}, "bigcalm": {"name": "Big and calm", "about": "Large text, no clutter", "v": {"size": 6, "lh": 20, "para": 10, "width": 60, "chips": False, "sidebar": False, "labels": False, "motion": False}}, "sunset": {"name": "Sunset desk", "about": "Gradient desk, rounded", "v": {"grad": "sunset", "pradius": 14, "shadow": "strong", "uiradius": 24, "uiopacity": 70, "uiblur": 24, "accent": "#ff8a5c"}}, "frosted": {"name": "Frosted glass", "about": "See-through panels with a glowing edge", "v": {"frost": True, "uiopacity": 60, "trSide": 55, "trFoot": 55, "trMenu": 75, "uiblur": 18, "uiradius": 22, "grad": "aurora"}}, "graph": {"name": "Graph paper", "about": "Squared desk, tidy UI", "v": {"pattern": "paper", "desk": "#f3f7fb", "paper": "#ffffff", "shadow": "soft", "accent": "#3a86c8", "uiradius": 8, "density": "compact"}}}
def apply(p):
    cfg = Object.assign({}, DEF, clean(p.v))
    css()
    save()
def render():
    if not panel:
        return
    body = panel.querySelector(".wc-body")
    body.innerHTML = ""
    def _cbpbu1_46(t):
        t.classList.toggle("on", t.dataset.t == tabNow)
    [].forEach.call(panel.querySelectorAll(".wc-tab"), _cbpbu1_46)
    BUILD[tabNow](body)
def openPanel():
    if panel:
        return
    panel = el("aside", "wc-panel")
    panel.setAttribute("role", "dialog")
    panel.setAttribute("aria-label", "Customize Writeout")
    head = el("div", "wc-head")
    head.appendChild(el("b", None, "Customize"))
    x = el("button", "wc-x", "✕")
    x.type = "button"
    x.title = "Close"
    x.onclick = closePanel
    head.appendChild(x)
    tabs = el("div", "wc-tabs")
    def _cbpbu1_47(t):
        b = el("button", "wc-tab", t[1])
        b.type = "button"
        b.dataset.t = t[0]
        def _cbpbu1_48():
            tabNow = t[0]
            render()
        b.onclick = _cbpbu1_48
        tabs.appendChild(b)
    TABS.forEach(_cbpbu1_47)
    panel.append(head, tabs, el("div", "wc-body"))
    document.body.appendChild(panel)
    render()
    if btn:
        btn.classList.add("on")
def closePanel():
    if not panel:
        return
    p = panel
    panel = None
    p.classList.add("out")
    def _cbpbu1_49():
        p.remove()
    setTimeout(_cbpbu1_49, 200)
    if btn:
        btn.classList.remove("on")
def makeButton():
    btn = el("button", "wc-btn", "<svg viewBox=\"0 0 24 24\" width=\"18\" height=\"18\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"><path d=\"M4 7h10M18 7h2M4 17h2M10 17h10\"/><circle cx=\"16\" cy=\"7\" r=\"2.2\"/><circle cx=\"8\" cy=\"17\" r=\"2.2\"/></svg>")
    btn.id = "wc-btn"
    btn.type = "button"
    btn.title = "Customize Writeout (Ctrl+Shift+,)"
    btn.setAttribute("aria-label", "Customize Writeout")
    def _cbpbu1_50():
        closePanel() if panel else openPanel()
    btn.onclick = _cbpbu1_50
    document.body.appendChild(btn)
def _cbpbu1_51(e):
    if (e.key == "Escape") and zen:
        e.stopPropagation()
        setZen(False)
        return
    if ((e.key == "Escape") and panel) and (not regex("^(INPUT|TEXTAREA|SELECT)$", "").test((document.activeElement or {}).tagName or "")):
        closePanel()
        return
    if ((e.ctrlKey or e.metaKey) and e.shiftKey) and (((e.key == ",") or (e.key == "<")) or (e.code == "Comma")):
        e.preventDefault()
        closePanel() if panel else openPanel()
    if (((e.ctrlKey or e.metaKey) and e.shiftKey) and (e.code == "KeyZ")) and (not e.altKey):
        e.preventDefault()
        setZen(not zen)
document.addEventListener("keydown", _cbpbu1_51, True)
def boot():
    makeButton()
    css()
    setTimeout(css, 1500)
    last = document.body.className
    def _cbpbu1_52():
        if document.body.className != last:
            last = document.body.className
            if ((cfg.frost or (cfg.trSide < 100)) or (cfg.trFoot < 100)) or (cfg.trMenu < 100):
                setTimeout(css, 60)
    new MutationObserver(_cbpbu1_52).observe(document.body, {"attributes": True, "attributeFilter": ["class"]})
if document.body:
    boot()
else:
    document.addEventListener("DOMContentLoaded", boot)
def _cbpbu1_53():
    return Object.assign({}, cfg)
window.WriteoutCustom = {"open": openPanel, "close": closePanel, "zen": setZen, "get": _cbpbu1_53}
