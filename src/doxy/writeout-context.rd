# radix: js strict wrap
# Writeout right-click menu: a menu in the layout's own colors for the page text. Cut, Copy and Paste, bold, italic and the other marks, links, "Copy as Keydown",
# and Quick Highlights: small gel circles, one for each of your highlighters (Utensils tab), that paint their Keydown style on the selected words with the tool
# animation. Hold Shift while you right-click to get the browser's own menu.
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
OS = window.OfficeShell or None
menu = None
saved = None
MAC = regex(r"Mac|iPhone|iPad", "").test(navigator.platform)
MOD = "⌘" if MAC else "Ctrl+"
def fn_t(t, c, h):
    e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
el = fn_t
def fn_s(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
esc = fn_s
def fn_d(d):
    return "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + d + "</svg>"
svg = fn_d
# Vadivam icons (https://github.com/praveenjuge/vadivam), MIT License, Copyright (c) Praveen Juge
VI = {"scissors": "<path d=\"M11.767 12 6.445 8.436a2.8 2.8 0 0 1-1.667.549C3.244 8.985 2 7.757 2 6.242 2 4.726 3.245 3.5 4.778 3.5s2.777 1.227 2.777 2.743a2.73 2.73 0 0 1-1.11 2.193m0 7.128L22 5.146M7.555 17.758c0-1.513-1.244-2.741-2.777-2.741S2 16.244 2 17.759 3.244 20.5 4.778 20.5c1.533 0 2.777-1.227 2.778-2.741M22 18.853l-6.74-4.514\"/>", "copy": "<path d=\"m12.962 21.81.242-.076a12.98 12.98 0 0 0 8.606-8.777c.19-.46.19-1.043.19-2.207A3.747 3.747 0 0 0 18.255 7h-2.45c-3.08 0-4.619 0-5.795.6A5.5 5.5 0 0 0 7.608 10C7 11.176 7 12.716 7 15.794v2.455A3.75 3.75 0 0 0 10.757 22c1.163 0 1.746 0 2.205-.19a2.5 2.5 0 0 0 1.352-1.353c.19-.459.19-1.043.19-2.207s0-1.747.19-2.207a2.5 2.5 0 0 1 1.353-1.353c.458-.19 1.041-.19 2.205-.19s1.746 0 2.206-.19a2.5 2.5 0 0 0 1.352-1.353M7 17c-2.751 0-4.991-2.239-4.997-5q-.006-2.305.001-4.61C2.015 4.396 4.458 2 7.451 2h4.555a5 5 0 0 1 4.997 5\"/>", "clipboard": "<path d=\"M8 4c-1.4 0-2.1 0-2.635.272a2.5 2.5 0 0 0-1.093 1.093C4 5.9 4 6.6 4 8v8.4c0 1.96 0 2.94.381 3.689a3.5 3.5 0 0 0 1.53 1.53C6.66 22 7.64 22 9.6 22h4.8c1.96 0 2.94 0 3.689-.381a3.5 3.5 0 0 0 1.53-1.53C20 19.34 20 18.36 20 16.4V8c0-1.4 0-2.1-.273-2.635a2.5 2.5 0 0 0-1.092-1.093C18.1 4 17.4 4 16 4m-6-2h4c2.64 0 2.65 4 0 4h-4c-2.65 0-2.64-4 0-4\"/>", "type": "<path d=\"M21 6.375C21 4.618 19.922 3 18 3H6C4.078 3 3 4.618 3 6.375M12 3v18m3.375 0h-6.75\"/>", "scan": "<path d=\"M2 8c0-1.864 0-2.796.305-3.53a4 4 0 0 1 2.164-2.165C5.204 2 6.136 2 8 2m8 0c1.864 0 2.796 0 3.53.305a4 4 0 0 1 2.165 2.164C22 5.204 22 6.136 22 8m0 8c0 1.864 0 2.796-.305 3.53a4 4 0 0 1-2.164 2.165C18.796 22 17.864 22 16 22m-8 0c-1.864 0-2.796 0-3.53-.305a4 4 0 0 1-2.165-2.164C2 18.796 2 17.864 2 16\"/>", "link": "<path d=\"M13.073 14.248c-2.021 1.889-4.017.085-5.532-1.332-1.284-1.199-2.21-2.946-.629-4.425l6.16-5.756c2.978-2.782 9.07 3.04 6.162 5.756l-2.775 2.593m-5.532-1.332c2.021-1.889 4.017-.085 5.532 1.332 1.284 1.199 2.211 2.946.628 4.424l-6.16 5.757c-2.977 2.783-9.068-3.04-6.16-5.757l2.774-2.592\"/>", "eraser": "<path d=\"M18.84 12.7c1.347-1.423 3.882-3.45 1.973-5.517l-3.557-3.85c-1.98-2.144-3.981.362-5.322 1.795l-7.5 8.226c-.843.926-2.064 1.978-1.923 3.36.151 1.482 2.25 3.585 3.454 4.326.784.482 1.655.46 2.549.46 1.775 0 2.712-.45 3.923-1.778zm-6.906-7.572L18.84 12.7m-11.1 8.8h13.683\"/>", "code": "<path d=\"M16 18c1.167-2.1 3.9-4.833 6-6-2.1-1.167-4.833-3.9-6-6M8 18c-1.167-2.1-3.9-4.833-6-6 2.1-1.167 4.833-3.9 6-6\"/>", "pencil": "<path d=\"M3.344 15.404a10.97 10.97 0 0 1 5.278 5.25 2.88 2.88 0 0 1-2.038.846H2.5v-4.058c0-.764.304-1.497.844-2.038l11.45-11.462c.553-.554.829-.83 1.111-1.006a2.89 2.89 0 0 1 3.05 0c.281.176.558.452 1.111 1.006.552.552.828.828 1.003 1.11a2.89 2.89 0 0 1-.001 3.048c-.175.282-.452.558-1.005 1.11L8.622 20.655M19.15 10.122a10.98 10.98 0 0 0-5.267-5.268\"/>", "x": "<path d=\"m18.5 5.5-13 13m13 0-13-13\"/>"}
IC = {"cut": svg(VI["scissors"]), "copy": svg(VI["copy"]), "paste": svg(VI["clipboard"]), "plain": svg(VI["type"]), "all": svg(VI["scan"]), "link": svg(VI["link"]), "clear": svg(VI["eraser"]), "kd": svg(VI["code"]), "pen": svg(VI["pencil"]), "x": svg(VI["x"]), "b": "<b>B</b>", "i": "<i>I</i>", "u": "<u>U</u>", "s": "<s>S</s>"}
def selection():
    s = window.getSelection()
    return s if s and s.rangeCount and ed.contains(s.anchorNode) else None
def restore():
    s = window.getSelection()
    if saved:
        s.removeAllRanges()
        s.addRange(saved)
    ed.focus()
def close():
    if not menu:
        return
    m = menu
    menu = None
    document.removeEventListener("mousedown", m._out, True)
    document.removeEventListener("keydown", m._esc, True)
    window.removeEventListener("scroll", m._sc, True)
    window.removeEventListener("resize", close)
    m.classList.add("out")
    def later():
        m.remove()
    setTimeout(later, 130)
def toast(t):
    try:
        if OS:
            OS.toast(t)
    except Exception as e:
        pass
def after():
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
def cut_2():
    restore()
    document.execCommand("cut")
    after()
def copy_2():
    restore()
    document.execCommand("copy")
def paste_2():
    restore()
    if navigator.clipboard and navigator.clipboard.readText:
        def then_t(t):
            restore()
            document.execCommand("insertText", False, t)
            after()
        def on_error():
            toast("The browser did not allow pasting from this menu, press " + MOD + "V instead!")
        navigator.clipboard.readText().then(then_t).catch(on_error)
    else:
        toast("Press " + MOD + "V to paste!")
def plain_2():
    DO.paste()
def all_2():
    ed.focus()
    document.execCommand("selectAll")
def clear_2():
    restore()
    document.execCommand("removeFormat")
    after()
def link_2():
    restore()
    r = saved.cloneRange() if saved else None
    if OS and OS.prompt:
        def then_v(v):
            if not v:
                return
            s = window.getSelection()
            if r:
                s.removeAllRanges()
                s.addRange(r)
            ed.focus()
            if s.isCollapsed:
                document.execCommand("insertHTML", False, "<a href=\"" + esc(v) + "\">" + esc(v) + "</a>")
            else:
                document.execCommand("createLink", False, v)
            after()
        OS.prompt("Link", "Web address", "https://", "Add link").then(then_v)
def kd_2():
    s = window.getSelection()
    if not s.rangeCount or s.isCollapsed:
        return toast("Select some words first!")
    d = document.createElement("div")
    d.appendChild(s.getRangeAt(0).cloneContents())
    t = ""
    try:
        t = window.kdDoc.htmlToText(d.innerHTML)
    except Exception as e:
        t = d.textContent
    def then_2():
        toast("Copied as Keydown!")
    def on_error_2():
        toast("The browser did not allow copying here!")
    (navigator.clipboard.writeText(t) if navigator.clipboard and navigator.clipboard.writeText else Promise.reject()).then(then_2).catch(on_error_2)
def utensils_2():
    try:
        if OS and OS.showTab:
            OS.showTab("utensils")
    except Exception as e:
        pass
    t = document.querySelector(".tw-tab[data-tab=\"utensils\"], .tw-tab")
    all = document.querySelectorAll(".tw-tab")
    cfor var i = 0; i < all.length; i += 1:
        if regex(r"Utensils", "").test(all[i].textContent):
            all[i].click()
            break
DO = {"cut": cut_2, "copy": copy_2, "paste": paste_2, "plain": plain_2, "all": all_2, "clear": clear_2, "link": link_2, "kd": kd_2, "utensils": utensils_2}
def mark(cmd):
    def fn_2():
        restore()
        document.execCommand(cmd)
        after()
    return fn_2
# which circle a highlighter gets, from the class of its Keydown style
KINDS = [[regex(r"gel-pop-chip", ""), "pop"], [regex(r"gel-drop-chip|gel-dewdrop", ""), "drop"], [regex(r"gel-split-chip", ""), "split"], [regex(r"gel-rim-chip", ""), "rim"], [regex(r"gel-aerobubble", ""), "orb"], [regex(r"gel-aerotoast|gel-enamel", ""), "toast"], [regex(r"gel-amcircle", ""), "circled"], [regex(r"gel-aeromark", ""), "mark"], [regex(r"gel-jwobble|gel-ring-chip", ""), "wobble"], [regex(r"mkt-cp|gel-obsidian|gel-ember|gel-visor", ""), "dark"], [regex(r"gel-aqua", ""), "aqua"], [regex(r"gel-tide", ""), "tide"], [regex(r"gel-well", ""), "well"], [regex(r"gel-glint|gel-pane|gel-chrome", ""), "glint"], [regex(r"gel-backlit", ""), "backlit"], [regex(r"gel-prism", ""), "prism"], [regex(r"gel-aero-chip|gel-gem|gel-syrup|gel-slide|gel-gleam|gel-glassbar|gel-glimmer", ""), "aero"], [regex(r"gel-crescent|gel-cabochon|gel-pearl|gel-sunray", ""), "orb"], [regex(r"gel-visor|gel-neon|gel-lumen", ""), "dark"], [regex(r"gel-peppermint|gel-facet", ""), "aero"], [regex(r"an-hl", ""), "select"], [regex(r"gel-bubble|gel-chip-", ""), "bubble"]]
def circleKind(h):
    c = h.s and (h.s.cls or "") or ""
    cfor var i = 0; i < KINDS.length; i += 1:
        if KINDS[i][0].test(c):
            return KINDS[i][1]
    return "bubble"
def open(x, y):
    close()
    sel = selection()
    hasSel = not not sel and not sel.isCollapsed
    saved = sel.getRangeAt(0).cloneRange() if sel and sel.rangeCount else None
    m = el("div", "wc-ctx")
    menu = m
    m.setAttribute("role", "menu")
    WU = window.WriteoutUtensils
    hls = WU.list() if WU and WU.list else []
    # quick highlights: circles that look like their Keydown style (gel color to white, darker rim) and paint it on the selected words
    if hasSel and WU and hls.length:
        var q = el("div", "wc-q")
        q.appendChild(el("span", "wc-q-h", "Quick highlights"))
        var row = el("div", "wc-q-row")
        def each_h(h):
            b = el("button", "wc-dot")
            b.type = "button"
            b.title = h.name + "  " + h.s.syn
            b.style.setProperty("--c", h.tint or "#3b82f6")
            # the circle is drawn like its Keydown style: Bubble, Drop, Split, Rim, Aero, Orb, Toast, Dark... (CSS .wc-dot[data-k=...]); the old gel ball is the fallback
            b.setAttribute("data-k", circleKind(h))
            b.innerHTML = "<i></i>"
            def on_mousedown(e):
                e.preventDefault()
            b.addEventListener("mousedown", on_mousedown)
            def on_click():
                id = h.id
                close()
                restore()
                def later_2():
                    WU.applyWith(id)
                setTimeout(later_2, 30)
            b.addEventListener("click", on_click)
            row.appendChild(b)
        hls.slice(0, 18).forEach(each_h)
        var er = el("button", "wc-dot er")
        er.type = "button"
        er.title = "Take highlights off"
        er.innerHTML = IC.x
        def on_mousedown_2(e):
            e.preventDefault()
        er.addEventListener("mousedown", on_mousedown_2)
        def on_click_2():
            close()
            restore()
            def later_3():
                WU.applyWith("eraser")
            setTimeout(later_3, 30)
        er.addEventListener("click", on_click_2)
        row.appendChild(er)
        q.appendChild(row)
        m.appendChild(q)
        m.appendChild(el("div", "wc-sep"))
    def item(icon, label, key, fn, off):
        b = el("button", "wc-i" + (" off" if off else ""), "<span class=\"wc-ic\">" + icon + "</span><span class=\"wc-l\">" + label + "</span>" + ("<kbd>" + key + "</kbd>" if key else ""))
        b.type = "button"
        b.disabled = not not off
        def on_mousedown_3(e):
            e.preventDefault()
        b.addEventListener("mousedown", on_mousedown_3)
        def on_click_3():
            close()
            fn()
        b.addEventListener("click", on_click_3)
        m.appendChild(b)
        return b
    item(IC.cut, "Cut", MOD + "X", DO.cut, not hasSel)
    item(IC.copy, "Copy", MOD + "C", DO.copy, not hasSel)
    item(IC.paste, "Paste", MOD + "V", DO.paste)
    item(IC.plain, "Paste as plain text", MOD + "⇧V", DO.plain)
    m.appendChild(el("div", "wc-sep"))
    fr = el("div", "wc-fmt")
    def each_f(f):
        b = el("button", "wc-f", IC[f[0]])
        b.type = "button"
        b.title = f[1]
        def on_mousedown_4(e):
            e.preventDefault()
        b.addEventListener("mousedown", on_mousedown_4)
        def on_click_4():
            close()
            mark(f[2])()
        b.addEventListener("click", on_click_4)
        fr.appendChild(b)
    [["b", "Bold", "bold"], ["i", "Italic", "italic"], ["u", "Underline", "underline"], ["s", "Strikethrough", "strikeThrough"]].forEach(each_f)
    m.appendChild(fr)
    m.appendChild(el("div", "wc-sep"))
    item(IC.link, "Add a link...", "", DO.link)
    item(IC.clear, "Clear formatting", "", DO.clear, not hasSel)
    item(IC.kd, "Copy as Keydown", "", DO.kd, not hasSel)
    item(IC.all, "Select all", MOD + "A", DO.all)
    item(IC.pen, "Utensils...", "", DO.utensils)
    document.body.appendChild(m)
    r = m.getBoundingClientRect()
    m.style.left = Math.max(8, Math.min(x, innerWidth - r.width - 8)) + "px"
    m.style.top = Math.max(8, Math.min(y, innerHeight - r.height - 8)) + "px"
    def _out_2(e):
        if not m.contains(e.target):
            close()
    m._out = _out_2
    def _esc_2(e):
        if e.key == "Escape":
            e.stopPropagation()
            close()
    m._esc = _esc_2
    def _sc_2(e):
        if not m.contains(e.target):
            close()
    m._sc = _sc_2
    document.addEventListener("mousedown", m._out, True)
    document.addEventListener("keydown", m._esc, True)
    window.addEventListener("scroll", m._sc, True)
    window.addEventListener("resize", close)
def on_contextmenu(e):
    if e.shiftKey or not ed.contains(e.target):
        return
    if e.target.closest and e.target.closest("textarea, input, .wo-fn-ref"):
        return
    if document.querySelector("textarea[aria-label=\"Page source (Keydown text)\"]") and document.querySelector("textarea[aria-label=\"Page source (Keydown text)\"]").offsetParent:
        return
    e.preventDefault()
    open(e.clientX, e.clientY)
document.addEventListener("contextmenu", on_contextmenu)
window.WriteoutContext = {"open": open, "close": close}
