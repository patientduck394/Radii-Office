# radix: js wrap
# =====================================================================
# Nova for Peeker: a slim tool dock, a top bar with a jump-to-anything palette, a floating tool capsule (Peeker's own
# toolbar, restyled), flyout panels and a status pill. It is its own interface, and it only presses Peeker's own buttons,
# so every tool works exactly the same as in Classic. Layout is saved as peeker_layout ('nova' or 'classic').
# Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
# =====================================================================
js("'use strict'")
ICONS = window.NovaIcons or {}
LKEY = "peeker_layout"
DKEY = "peeker_nova_dark"
def _cb2yx6_1(id):
    return document.getElementById(id)
$ = _cb2yx6_1
def _cb2yx6_2(s):
    def _cb2yx6_3(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cb2yx6_3)
esc = _cb2yx6_2
def el(tag, cls, html):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    return e
def store(k, v):
    try:
        if v == undefined:
            return localStorage.getItem(k)
        localStorage.setItem(k, v)
    except Exception as e:
        pass
    return None
def ic(name, cls):
    d = ICONS[name]
    if not d:
        return ""
    if d[0] == "g":
        return ((("<svg class=\"pn-ic pn-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    return ((("<svg class=\"pn-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
# ---------- the commands: each one presses a button Peeker already has ----------
TOOLS = [["select", "Select", "pen", "Select and move marks (V)"], ["edit", "Edit", "pencil", "Edit what is already in the PDF (E)"], ["text", "Text", "textbox", "Add text (T)"], ["hl", "Highlight", "brush", "Highlight an area (H)"], ["ink", "Draw", "wand", "Draw freehand (D)"], ["box", "Box", "shapes", "Draw a box (B)"], ["white", "Whiteout", "clearFormat", "Cover something with white (W)"], ["img", "Image", "image", "Place a picture"], ["sign", "Sign", "annotate", "Draw your signature and place it"]]
FILE = [["open-btn", "Open PDF", "folder"], ["blank-btn", "New blank", "newDoc"], ["merge-btn", "Add pages", "import"], ["__docs", "Documents", "notebook"], ["save-btn", "Save PDF", "save"], ["extract-btn", "Extract", "export"]]
PAGES = [["rotl", "Rotate left", "undo"], ["rotr", "Rotate right", "redo"], ["up", "Move up", "arrowUp"], ["down", "Move down", "arrowDown"], ["dup", "Duplicate", "duplicate"], ["blank", "Blank page", "plus"], ["del", "Delete page", "trash"]]
def press(kind, key):
    b = None
    if kind == "tool":
        b = document.querySelector(("#tools [data-tool=\"" + key) + "\"]")
    elif kind == "page":
        b = document.querySelector(("#pagebar [data-page=\"" + key) + "\"]")
    elif key == "__docs":
        try:
            RadiiDocs.openDialog()
        except Exception as e:
            pass
        return
    else:
        b = $(key)
    if b and (not b.disabled):
        b.click()
def commands():
    out = []
    def _cb2yx6_4(t):
        def _cb2yx6_5():
            press("tool", t[0])
        out.push({"label": t[1] + " tool", "icon": t[2], "where": "Tools", "run": _cb2yx6_5})
    TOOLS.forEach(_cb2yx6_4)
    def _cb2yx6_6(f):
        def _cb2yx6_7():
            press("id", f[0])
        out.push({"label": f[1], "icon": f[2], "where": "File", "run": _cb2yx6_7})
    FILE.forEach(_cb2yx6_6)
    def _cb2yx6_8(p):
        def _cb2yx6_9():
            press("page", p[0])
        out.push({"label": p[1], "icon": p[2], "where": "Pages", "run": _cb2yx6_9})
    PAGES.forEach(_cb2yx6_8)
    def _cb2yx6_10(c):
        def _cb2yx6_11():
            press("id", c[0])
        out.push({"label": c[1], "icon": c[2], "where": "Peeker", "run": _cb2yx6_11})
    [["forms-btn", "Fill forms", "list"], ["find-btn", "Find text", "search"], ["undo-btn", "Undo", "undo"], ["redo-btn", "Redo", "redo"], ["del-mark-btn", "Delete the selected mark", "trash"], ["zoom-in", "Zoom in", "plus"], ["zoom-out", "Zoom out", "minus"], ["zoom-fit", "Fit the page width", "zoom"]].forEach(_cb2yx6_10)
    def _cb2yx6_12():
        setLayout("classic")
    out.push({"label": "Switch to Peeker Classic", "icon": "layout", "where": "Layout", "run": _cb2yx6_12})
    def _cb2yx6_13():
        toggleDark()
    out.push({"label": "Light or dark Nova", "icon": "moon", "where": "Layout", "run": _cb2yx6_13})
    return out
# ---------- state ----------
on = False
nodes = {}
popEl = None
palEl = None
timer = 0
mo = None
lastName = None
def _cb2yx6_14():
    return window.matchMedia and matchMedia("(max-width: 720px)").matches
narrow = _cb2yx6_14
def wanted():
    return (store(LKEY) != "classic") and (not narrow())
def setLayout(l):
    store(LKEY, l)
    apply()
def dark():
    d = store(DKEY)
    return (d == "1") or (((d is null) and window.matchMedia) and matchMedia("(prefers-color-scheme: dark)").matches)
def toggleDark():
    store(DKEY, "0" if dark() else "1")
    document.body.classList.toggle("pn-dark", dark())
    paintTheme()
def paintTheme():
    if nodes.theme:
        nodes.theme.querySelector(".pn-d-ic").innerHTML = ic("sun" if dark() else "moon")
# ---------- popovers ----------
def closePop():
    if popEl:
        popEl.remove()
        popEl = None
    def _cb2yx6_15(n):
        n.classList.remove("pn-open")
    document.querySelectorAll(".pn-open").forEach(_cb2yx6_15)
def openPop(anchor, build, cls):
    was = popEl and (popEl._anchor == anchor)
    closePop()
    if was:
        return
    p = el("div", "pn pn-pop" + ((" " + cls) if cls else ""))
    build(p)
    document.body.appendChild(p)
    r = anchor.getBoundingClientRect()
    h = p.offsetHeight
    p.style.left = (r.right + 10) + "px"
    p.style.top = Math.max(8, Math.min(r.top, (window.innerHeight - h) - 8)) + "px"
    p._anchor = anchor
    popEl = p
    anchor.classList.add("pn-open")
def tile(icon, label, title, onclick, opts):
    b = el("button", "pn-t pn-tile", ((ic(icon) + "<span>") + esc(label)) + "</span>")
    b.type = "button"
    b.title = title or label
    def _cb2yx6_16(e):
        onclick(e)
        if not (opts and opts.keep):
            closePop()
    b.addEventListener("click", _cb2yx6_16)
    return b
def panelFor(kind):
    def _cb2yx6_17(p):
        head = el("div", "pn-pop-h", ("<b>" + ("Tools" if (kind == "tool") else ("File" if (kind == "file") else "Pages"))) + "</b>")
        grid = el("div", "pn-grid")
        p.appendChild(head)
        p.appendChild(grid)
        if kind == "tool":
            def _cb2yx6_18(t):
                def _cb2yx6_19():
                    press("tool", t[0])
                b = tile(t[2], t[1], t[3], _cb2yx6_19)
                b.dataset.tool = t[0]
                grid.appendChild(b)
            TOOLS.forEach(_cb2yx6_18)
        if kind == "file":
            def _cb2yx6_20(f):
                def _cb2yx6_21():
                    press("id", f[0])
                b = tile(f[2], f[1], f[1], _cb2yx6_21)
                b.dataset.id = f[0]
                grid.appendChild(b)
            FILE.forEach(_cb2yx6_20)
        if kind == "page":
            def _cb2yx6_22(g):
                def _cb2yx6_23():
                    press("page", g[0])
                b = tile(g[2], g[1], g[1], _cb2yx6_23, {"keep": True})
                b.dataset.page = g[0]
                grid.appendChild(b)
            PAGES.forEach(_cb2yx6_22)
        sync()
    return _cb2yx6_17
# ---------- the palette (Cmd/Ctrl+K) ----------
def closePal():
    if palEl:
        palEl.remove()
        palEl = None
def openPal():
    closePop()
    closePal()
    all = commands()
    shown = all
    idx = 0
    w = el("div", "pn pn-palwrap")
    box = el("div", "pn-pal")
    inp = el("input")
    inp.type = "text"
    inp.placeholder = "Jump to any tool or command"
    inp.setAttribute("aria-label", "Jump to anything")
    list = el("div", "pn-pal-list")
    box.appendChild(inp)
    box.appendChild(list)
    w.appendChild(box)
    document.body.appendChild(w)
    palEl = w
    inp.focus()
    def paint():
        list.innerHTML = ""
        def _cb2yx6_24(c, i):
            b = el("button", "pn-pal-item" + (" kb" if (i == idx) else ""), ((((("<span class=\"pn-pal-ic\">" + ic(c.icon)) + "</span><span class=\"pn-pal-l\">") + esc(c.label)) + "</span><em>") + esc(c.where)) + "</em>")
            b.type = "button"
            def _cb2yx6_25():
                closePal()
                c.run()
            b.addEventListener("click", _cb2yx6_25)
            list.appendChild(b)
        shown.slice(0, 40).forEach(_cb2yx6_24)
        if not shown.length:
            list.innerHTML = "<p class=\"pn-none\">Nothing matches that!</p>"
    def _cb2yx6_26():
        q = inp.value.trim().toLowerCase()
        def _cb2yx6_27(c):
            return ((c.label + " ") + c.where).toLowerCase().indexOf(q) != (-1)
        shown = all.filter(_cb2yx6_27) if q else all
        idx = 0
        paint()
    inp.addEventListener("input", _cb2yx6_26)
    def _cb2yx6_28(e):
        if e.key == "Escape":
            closePal()
            e.preventDefault()
        elif e.key == "ArrowDown":
            idx = Math.min(idx + 1, Math.min(shown.length, 40) - 1)
            paint()
            e.preventDefault()
        elif e.key == "ArrowUp":
            idx = Math.max(idx - 1, 0)
            paint()
            e.preventDefault()
        elif e.key == "Enter":
            const c = shown[idx]
            if c:
                closePal()
                c.run()
            e.preventDefault()
    inp.addEventListener("keydown", _cb2yx6_28)
    def _cb2yx6_29(e):
        if e.target == w:
            closePal()
    w.addEventListener("mousedown", _cb2yx6_29)
    paint()
# ---------- build ----------
def dockBtn(icon, label, title):
    b = el("button", "pn-d", ((ic(icon) + "<span>") + esc(label)) + "</span>")
    b.type = "button"
    b.title = title or label
    b.setAttribute("aria-label", title or label)
    return b
def barBtn(icon, title, fn, label):
    b = el("button", "pn-t pn-barbtn" + (" pn-withlab" if label else ""), ic(icon) + ((("<span>" + esc(label)) + "</span>") if label else ""))
    b.type = "button"
    b.title = title
    b.setAttribute("aria-label", title)
    b.addEventListener("click", fn)
    return b
def build():
    dock = el("nav", "pn pn-dock")
    dock.id = "pn-dock"
    dock.setAttribute("aria-label", "Peeker tools")
    logo = el("button", "pn-logo", "<img src=\"favicon-96.png\" alt=\"\">")
    logo.type = "button"
    logo.title = "Open a PDF"
    def _cb2yx6_30():
        press("id", "open-btn")
    logo.addEventListener("click", _cb2yx6_30)
    main = el("div", "pn-dock-main")
    end = el("div", "pn-dock-end")
    tools = dockBtn("pen", "Tools", "Tools: select, edit, text, highlight, draw, box, whiteout, image, sign")
    def _cb2yx6_31(e):
        openPop(tools, panelFor("tool"))
        e.stopPropagation()
    tools.addEventListener("click", _cb2yx6_31)
    pages = dockBtn("pages", "Pages", "Pages: rotate, move, duplicate, add and delete")
    def _cb2yx6_32(e):
        openPop(pages, panelFor("page"))
        e.stopPropagation()
    pages.addEventListener("click", _cb2yx6_32)
    forms = dockBtn("list", "Forms", "Fill in the form fields of this PDF")
    def _cb2yx6_33():
        closePop()
        press("id", "forms-btn")
    forms.addEventListener("click", _cb2yx6_33)
    find = dockBtn("search", "Find", "Find words in this PDF (Ctrl+F)")
    def _cb2yx6_34():
        closePop()
        press("id", "find-btn")
    find.addEventListener("click", _cb2yx6_34)
    main.appendChild(tools)
    main.appendChild(pages)
    main.appendChild(forms)
    main.appendChild(find)
    file = dockBtn("doc", "File", "File: open, new, add pages, documents, save, extract")
    def _cb2yx6_35(e):
        openPop(file, panelFor("file"))
        e.stopPropagation()
    file.addEventListener("click", _cb2yx6_35)
    lay = dockBtn("layout", "Layout", "Switch layout")
    def _cb2yx6_36(e):
        def _cb2yx6_37(p):
            p.appendChild(el("div", "pn-pop-h", "<b>Layout</b>"))
            g = el("div", "pn-cards")
            def _cb2yx6_38(l):
                b = el("button", "pn-card" + (" on" if (l[0] == "nova") else ""), ((("<b>" + l[1]) + "</b><small>") + l[2]) + "</small>")
                b.type = "button"
                def _cb2yx6_39():
                    setLayout(l[0])
                b.addEventListener("click", _cb2yx6_39)
                g.appendChild(b)
            [["nova", "Nova", "A slim dock, floating tools and a jump-to-anything bar!"], ["classic", "Classic", "The orange glass sidebar and gel buttons!"]].forEach(_cb2yx6_38)
            p.appendChild(g)
        openPop(lay, _cb2yx6_37)
        e.stopPropagation()
    lay.addEventListener("click", _cb2yx6_36)
    theme = dockBtn("moon", "Theme", "Light or dark Nova")
    theme.querySelector("svg").outerHTML = ("<span class=\"pn-d-ic\">" + ic("moon")) + "</span>"
    theme.addEventListener("click", toggleDark)
    file.classList.add("pn-d-end")
    end.appendChild(file)
    end.appendChild(lay)
    end.appendChild(theme)
    dock.appendChild(logo)
    dock.appendChild(main)
    dock.appendChild(end)
    bar = el("header", "pn pn-bar")
    bar.id = "pn-bar"
    left = el("div", "pn-bar-l")
    name = el("input", "pn-docname")
    name.type = "text"
    name.maxLength = 120
    name.setAttribute("aria-label", "Document name")
    def _cb2yx6_40():
        o = $("doc-name")
        if o and (not o.disabled):
            o.value = name.value
            o.dispatchEvent(new Event("input", {"bubbles": True}))
    name.addEventListener("input", _cb2yx6_40)
    def _cb2yx6_41():
        o = $("doc-name")
        if o and (not o.disabled):
            o.value = name.value
            o.dispatchEvent(new Event("change", {"bubbles": True}))
    name.addEventListener("change", _cb2yx6_41)
    chip = el("span", "pn-saved")
    chip.innerHTML = ic("check") + "<span>Ready</span>"
    left.appendChild(name)
    left.appendChild(chip)
    search = el("button", "pn-search", ((ic("search") + "<span>Jump to anything</span><kbd>") + ("⌘K" if regex("Mac", "").test(navigator.platform) else "Ctrl K")) + "</kbd>")
    search.type = "button"
    search.addEventListener("click", openPal)
    right = el("div", "pn-bar-r")
    def _cb2yx6_42():
        press("id", "open-btn")
    right.appendChild(barBtn("folder", "Open a PDF", _cb2yx6_42))
    def _cb2yx6_43():
        press("id", "undo-btn")
    right.appendChild(barBtn("undo", "Undo (Ctrl+Z)", _cb2yx6_43))
    def _cb2yx6_44():
        press("id", "redo-btn")
    right.appendChild(barBtn("redo", "Redo (Ctrl+Y)", _cb2yx6_44))
    def _cb2yx6_45():
        press("id", "save-btn")
    save = barBtn("save", "Download the edited PDF (Ctrl+S)", _cb2yx6_45, "Save PDF")
    save.classList.add("pn-primary")
    right.appendChild(save)
    bar.appendChild(left)
    bar.appendChild(search)
    bar.appendChild(right)
    st = el("div", "pn pn-status")
    st.id = "pn-status"
    pg = el("span", "pn-pg", "Page 0 of 0")
    zm = el("span", "pn-zm")
    def _cb2yx6_46():
        press("id", "zoom-out")
    zo = barBtn("minus", "Zoom out (Ctrl+-)", _cb2yx6_46)
    zf = el("button", "pn-t pn-zlab", "100%")
    zf.type = "button"
    zf.title = "Fit the page width"
    def _cb2yx6_47():
        press("id", "zoom-fit")
    zf.addEventListener("click", _cb2yx6_47)
    def _cb2yx6_48():
        press("id", "zoom-in")
    zi = barBtn("plus", "Zoom in (Ctrl+=)", _cb2yx6_48)
    zm.appendChild(zo)
    zm.appendChild(zf)
    zm.appendChild(zi)
    info = el("span", "pn-info")
    st.appendChild(pg)
    st.appendChild(info)
    st.appendChild(zm)
    document.body.appendChild(dock)
    document.body.appendChild(bar)
    document.body.appendChild(st)
    nodes = {"dock": dock, "bar": bar, "status": st, "name": name, "chip": chip, "pg": pg, "zf": zf, "info": info, "theme": theme, "tools": tools}
# ---------- keeping the Nova pieces in step with Peeker ----------
def sync():
    if not on:
        return
    o = $("doc-name")
    info = $("doc-info")
    pgi = $("page-info")
    z = $("zoom-fit")
    if o and nodes.name:
        nodes.name.disabled = not (not o.disabled)
        nodes.name.placeholder = o.placeholder or "No document open"
        if (document.activeElement != nodes.name) and (nodes.name.value != o.value):
            nodes.name.value = o.value
    if nodes.pg and pgi:
        nodes.pg.textContent = pgi.textContent
    if nodes.zf and z:
        nodes.zf.textContent = z.textContent
    if nodes.info and info:
        const t = info.textContent.replace(regex("!$", ""), "")
        nodes.info.textContent = "" if (o and o.disabled) else t
    if nodes.chip:
        nodes.chip.querySelector("span").textContent = "Ready" if (o and o.disabled) else "Open"
    active = document.querySelector("#tools .view-seg-btn.active")
    at = active and active.dataset.tool
    def _cb2yx6_49(b):
        b.classList.toggle("on", b.dataset.tool == at)
    document.querySelectorAll(".pn-pop [data-tool]").forEach(_cb2yx6_49)
    def _cb2yx6_50(b):
        s = $(b.dataset.id)
        b.disabled = not (not (s and s.disabled))
    document.querySelectorAll(".pn-pop [data-id]").forEach(_cb2yx6_50)
    def _cb2yx6_51(b):
        s = document.querySelector(("#pagebar [data-page=\"" + b.dataset.page) + "\"]")
        b.disabled = not (not (s and s.disabled))
    document.querySelectorAll(".pn-pop [data-page]").forEach(_cb2yx6_51)
    if nodes.tools:
        nodes.tools.classList.toggle("on", (not (not at)) and (at != "select"))
    forms = $("forms-btn")
    find = $("find-btn")
    def _cb2yx6_52(b):
        const t = b.title or ""
        src = forms if regex("form", "i").test(t) else (find if regex("Find", "").test(t) else None)
        if src:
            b.disabled = not (not src.disabled)
    document.querySelectorAll(".pn-dock-main .pn-d").forEach(_cb2yx6_52)
def enter():
    if on:
        return
    on = True
    document.body.classList.add("pn-on")
    document.body.classList.toggle("pn-dark", dark())
    build()
    paintTheme()
    sync()
    def _cb2yx6_53():
        sync()
    mo = new MutationObserver(_cb2yx6_53)
    def _cb2yx6_54(id):
        n = $(id)
        if n:
            mo.observe(n, {"subtree": True, "childList": True, "attributes": True, "characterData": True})
    ["tools", "pagebar", "page-info", "doc-info", "zoom-fit", "sidebar"].forEach(_cb2yx6_54)
    timer = setInterval(sync, 700)
def leave():
    if not on:
        return
    on = False
    clearInterval(timer)
    if mo:
        mo.disconnect()
    closePop()
    closePal()
    def _cb2yx6_55(n):
        n.remove()
    document.querySelectorAll(".pn").forEach(_cb2yx6_55)
    document.body.classList.remove("pn-on", "pn-dark")
    nodes = {}
def apply():
    if wanted():
        enter()
    else:
        leave()
    addClassicSwitch()
# Classic gets a small way in: a button at the foot of its sidebar
def addClassicSwitch():
    foot = document.querySelector(".sidebar-foot")
    if not foot:
        return
    b = $("pn-try")
    if not b:
        b = el("button", "pad-toggle-btn", ic("layout") + "Try the Nova layout")
        b.id = "pn-try"
        b.type = "button"
        b.title = "A slim dock, floating tools and a jump-to-anything bar"
        b.style.marginTop = "10px"
        def _cb2yx6_56():
            setLayout("nova")
        b.addEventListener("click", _cb2yx6_56)
        foot.appendChild(b)
        b.querySelector("svg").style.cssText = "width:1em;height:1em"
def _cb2yx6_57(e):
    if not on:
        return
    if (e.metaKey or e.ctrlKey) and (e.key.toLowerCase() == "k"):
        e.preventDefault()
        closePal() if palEl else openPal()
    elif (e.key == "Escape") and popEl:
        closePop()
document.addEventListener("keydown", _cb2yx6_57)
def _cb2yx6_58(e):
    if (popEl and (not e.target.closest(".pn-pop"))) and (not e.target.closest(".pn-d")):
        closePop()
document.addEventListener("mousedown", _cb2yx6_58)
def _cb2yx6_59():
    if on != wanted():
        apply()
window.addEventListener("resize", _cb2yx6_59)
def _cb2yx6_60():
    return on
window.PeekerNova = {"on": _cb2yx6_60, "set": setLayout, "openPalette": openPal}
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", apply)
else:
    apply()
