# radix: js wrap
# =====================================================================
# Nova for Peeker: a slim tool dock, a top bar with a jump-to-anything palette, a floating tool capsule (Peeker's own
# toolbar, restyled), flyout panels and a status pill. It is its own interface, and it only presses Peeker's own buttons,
# so every tool works exactly the same as in Classic. Layout is saved as peeker_layout ('nova' or 'classic').
# Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
# =====================================================================
use strict
ICONS = window.NovaIcons or {}
LKEY = "peeker_layout"
DKEY = "peeker_nova_dark"
def $(id):
    return document.getElementById(id)
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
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
        return "<svg class=\"pn-ic pn-g" + (" " + cls if cls else "") + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">" + d[1] + "</svg>"
    return "<svg class=\"pn-ic" + (" " + cls if cls else "") + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + d[1] + "</svg>"
# ---------- the commands: each one presses a button Peeker already has ----------
TOOLS = [["select", "Select", "pen", "Select and move marks (V)"], ["edit", "Edit", "pencil", "Edit what is already in the PDF (E)"], ["text", "Text", "textbox", "Add text (T)"], ["hl", "Highlight", "brush", "Highlight an area (H)"], ["ink", "Draw", "wand", "Draw freehand (D)"], ["box", "Box", "shapes", "Draw a box (B)"], ["white", "Whiteout", "clearFormat", "Cover something with white (W)"], ["img", "Image", "image", "Place a picture"], ["sign", "Sign", "annotate", "Draw your signature and place it"]]
FILE = [["open-btn", "Open PDF", "folder"], ["blank-btn", "New blank", "newDoc"], ["merge-btn", "Add pages", "import"], ["__docs", "Documents", "notebook"], ["save-btn", "Save PDF", "save"], ["extract-btn", "Extract", "export"]]
PAGES = [["rotl", "Rotate left", "undo"], ["rotr", "Rotate right", "redo"], ["up", "Move up", "arrowUp"], ["down", "Move down", "arrowDown"], ["dup", "Duplicate", "duplicate"], ["blank", "Blank page", "plus"], ["del", "Delete page", "trash"]]
def press(kind, key):
    b = None
    if kind == "tool":
        b = document.querySelector("#tools [data-tool=\"" + key + "\"]")
    elif kind == "page":
        b = document.querySelector("#pagebar [data-page=\"" + key + "\"]")
    elif key == "__docs":
        try:
            RadiiDocs.openDialog()
        except Exception as e:
            pass
        return
    else:
        b = $(key)
    if b and not b.disabled:
        b.click()
def commands():
    out = []
    def each_t(t):
        def fn_2():
            press("tool", t[0])
        out.push({"label": t[1] + " tool", "icon": t[2], "where": "Tools", "run": fn_2})
    TOOLS.forEach(each_t)
    def each_f(f):
        def fn_3():
            press("id", f[0])
        out.push({"label": f[1], "icon": f[2], "where": "File", "run": fn_3})
    FILE.forEach(each_f)
    def each_p(p):
        def fn_4():
            press("page", p[0])
        out.push({"label": p[1], "icon": p[2], "where": "Pages", "run": fn_4})
    PAGES.forEach(each_p)
    def each_c(c):
        def fn_5():
            press("id", c[0])
        out.push({"label": c[1], "icon": c[2], "where": "Peeker", "run": fn_5})
    [["forms-btn", "Fill forms", "list"], ["find-btn", "Find text", "search"], ["undo-btn", "Undo", "undo"], ["redo-btn", "Redo", "redo"], ["del-mark-btn", "Delete the selected mark", "trash"], ["zoom-in", "Zoom in", "plus"], ["zoom-out", "Zoom out", "minus"], ["zoom-fit", "Fit the page width", "zoom"]].forEach(each_c)
    def fn_6():
        setLayout("classic")
    out.push({"label": "Switch to Peeker Classic", "icon": "layout", "where": "Layout", "run": fn_6})
    def fn_7():
        toggleDark()
    out.push({"label": "Light or dark Nova", "icon": "moon", "where": "Layout", "run": fn_7})
    return out
# ---------- state ----------
on = False
nodes = {}
popEl = None
palEl = None
timer = 0
mo = None
lastName = None
def narrow():
    return window.matchMedia and matchMedia("(max-width: 720px)").matches
def wanted():
    return store(LKEY) != "classic" and not narrow()
def setLayout(l):
    store(LKEY, l)
    apply()
def dark():
    d = store(DKEY)
    return d == "1" or d is null and window.matchMedia and matchMedia("(prefers-color-scheme: dark)").matches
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
    def each_n(n):
        n.classList.remove("pn-open")
    document.querySelectorAll(".pn-open").forEach(each_n)
def openPop(anchor, build, cls):
    was = popEl and popEl._anchor == anchor
    closePop()
    if was:
        return
    p = el("div", "pn pn-pop" + (" " + cls if cls else ""))
    build(p)
    document.body.appendChild(p)
    r = anchor.getBoundingClientRect()
    h = p.offsetHeight
    p.style.left = r.right + 10 + "px"
    p.style.top = Math.max(8, Math.min(r.top, window.innerHeight - h - 8)) + "px"
    p._anchor = anchor
    popEl = p
    anchor.classList.add("pn-open")
def tile(icon, label, title, onclick, opts):
    b = el("button", "pn-t pn-tile", ic(icon) + "<span>" + esc(label) + "</span>")
    b.type = "button"
    b.title = title or label
    def on_click(e):
        onclick(e)
        if not (opts and opts.keep):
            closePop()
    b.addEventListener("click", on_click)
    return b
def panelFor(kind):
    def fn_p(p):
        head = el("div", "pn-pop-h", "<b>" + ("Tools" if kind == "tool" else ("File" if kind == "file" else "Pages")) + "</b>")
        grid = el("div", "pn-grid")
        p.appendChild(head)
        p.appendChild(grid)
        if kind == "tool":
            def each_t_2(t):
                def tile_fn():
                    press("tool", t[0])
                b = tile(t[2], t[1], t[3], tile_fn)
                b.dataset.tool = t[0]
                grid.appendChild(b)
            TOOLS.forEach(each_t_2)
        if kind == "file":
            def each_f_2(f):
                def tile_fn_2():
                    press("id", f[0])
                b = tile(f[2], f[1], f[1], tile_fn_2)
                b.dataset.id = f[0]
                grid.appendChild(b)
            FILE.forEach(each_f_2)
        if kind == "page":
            def each_g(g):
                def tile_fn_3():
                    press("page", g[0])
                b = tile(g[2], g[1], g[1], tile_fn_3, {"keep": True})
                b.dataset.page = g[0]
                grid.appendChild(b)
            PAGES.forEach(each_g)
        sync()
    return fn_p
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
        def each_c_2(c, i):
            b = el("button", "pn-pal-item" + (" kb" if i == idx else ""), "<span class=\"pn-pal-ic\">" + ic(c.icon) + "</span><span class=\"pn-pal-l\">" + esc(c.label) + "</span><em>" + esc(c.where) + "</em>")
            b.type = "button"
            def on_click_2():
                closePal()
                c.run()
            b.addEventListener("click", on_click_2)
            list.appendChild(b)
        shown.slice(0, 40).forEach(each_c_2)
        if not shown.length:
            list.innerHTML = "<p class=\"pn-none\">Nothing matches that!</p>"
    def on_input():
        q = inp.value.trim().toLowerCase()
        def keep_c(c):
            return (c.label + " " + c.where).toLowerCase().indexOf(q) != -1
        shown = all.filter(keep_c) if q else all
        idx = 0
        paint()
    inp.addEventListener("input", on_input)
    def on_keydown(e):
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
    inp.addEventListener("keydown", on_keydown)
    def on_mousedown(e):
        if e.target == w:
            closePal()
    w.addEventListener("mousedown", on_mousedown)
    paint()
# ---------- build ----------
def dockBtn(icon, label, title):
    b = el("button", "pn-d", ic(icon) + "<span>" + esc(label) + "</span>")
    b.type = "button"
    b.title = title or label
    b.setAttribute("aria-label", title or label)
    return b
def barBtn(icon, title, fn, label):
    b = el("button", "pn-t pn-barbtn" + (" pn-withlab" if label else ""), ic(icon) + ("<span>" + esc(label) + "</span>" if label else ""))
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
    def on_click_3():
        press("id", "open-btn")
    logo.addEventListener("click", on_click_3)
    main = el("div", "pn-dock-main")
    end = el("div", "pn-dock-end")
    tools = dockBtn("pen", "Tools", "Tools: select, edit, text, highlight, draw, box, whiteout, image, sign")
    def on_click_4(e):
        openPop(tools, panelFor("tool"))
        e.stopPropagation()
    tools.addEventListener("click", on_click_4)
    pages = dockBtn("pages", "Pages", "Pages: rotate, move, duplicate, add and delete")
    def on_click_5(e):
        openPop(pages, panelFor("page"))
        e.stopPropagation()
    pages.addEventListener("click", on_click_5)
    forms = dockBtn("list", "Forms", "Fill in the form fields of this PDF")
    def on_click_6():
        closePop()
        press("id", "forms-btn")
    forms.addEventListener("click", on_click_6)
    find = dockBtn("search", "Find", "Find words in this PDF (Ctrl+F)")
    def on_click_7():
        closePop()
        press("id", "find-btn")
    find.addEventListener("click", on_click_7)
    main.appendChild(tools)
    main.appendChild(pages)
    main.appendChild(forms)
    main.appendChild(find)
    file = dockBtn("doc", "File", "File: open, new, add pages, documents, save, extract")
    def on_click_8(e):
        openPop(file, panelFor("file"))
        e.stopPropagation()
    file.addEventListener("click", on_click_8)
    lay = dockBtn("layout", "Layout", "Switch layout")
    def on_click_9(e):
        def open_pop_fn_p(p):
            p.appendChild(el("div", "pn-pop-h", "<b>Layout</b>"))
            g = el("div", "pn-cards")
            def each_l(l):
                b = el("button", "pn-card" + (" on" if l[0] == "nova" else ""), "<b>" + l[1] + "</b><small>" + l[2] + "</small>")
                b.type = "button"
                def on_click_10():
                    setLayout(l[0])
                b.addEventListener("click", on_click_10)
                g.appendChild(b)
            [["nova", "Nova", "A slim dock, floating tools and a jump-to-anything bar!"], ["classic", "Classic", "The orange glass sidebar and gel buttons!"]].forEach(each_l)
            p.appendChild(g)
        openPop(lay, open_pop_fn_p)
        e.stopPropagation()
    lay.addEventListener("click", on_click_9)
    theme = dockBtn("moon", "Theme", "Light or dark Nova")
    theme.querySelector("svg").outerHTML = "<span class=\"pn-d-ic\">" + ic("moon") + "</span>"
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
    def on_input_2():
        o = $("doc-name")
        if o and not o.disabled:
            o.value = name.value
            o.dispatchEvent(new Event("input", {"bubbles": True}))
    name.addEventListener("input", on_input_2)
    def on_change():
        o = $("doc-name")
        if o and not o.disabled:
            o.value = name.value
            o.dispatchEvent(new Event("change", {"bubbles": True}))
    name.addEventListener("change", on_change)
    chip = el("span", "pn-saved")
    chip.innerHTML = ic("check") + "<span>Ready</span>"
    left.appendChild(name)
    left.appendChild(chip)
    search = el("button", "pn-search", ic("search") + "<span>Jump to anything</span><kbd>" + ("⌘K" if regex(r"Mac", "").test(navigator.platform) else "Ctrl K") + "</kbd>")
    search.type = "button"
    search.addEventListener("click", openPal)
    right = el("div", "pn-bar-r")
    def bar_btn_fn():
        press("id", "open-btn")
    right.appendChild(barBtn("folder", "Open a PDF", bar_btn_fn))
    def bar_btn_fn_2():
        press("id", "undo-btn")
    right.appendChild(barBtn("undo", "Undo (Ctrl+Z)", bar_btn_fn_2))
    def bar_btn_fn_3():
        press("id", "redo-btn")
    right.appendChild(barBtn("redo", "Redo (Ctrl+Y)", bar_btn_fn_3))
    def bar_btn_fn_4():
        press("id", "save-btn")
    save = barBtn("save", "Download the edited PDF (Ctrl+S)", bar_btn_fn_4, "Save PDF")
    save.classList.add("pn-primary")
    right.appendChild(save)
    bar.appendChild(left)
    bar.appendChild(search)
    bar.appendChild(right)
    st = el("div", "pn pn-status")
    st.id = "pn-status"
    pg = el("span", "pn-pg", "Page 0 of 0")
    zm = el("span", "pn-zm")
    def bar_btn_fn_5():
        press("id", "zoom-out")
    zo = barBtn("minus", "Zoom out (Ctrl+-)", bar_btn_fn_5)
    zf = el("button", "pn-t pn-zlab", "100%")
    zf.type = "button"
    zf.title = "Fit the page width"
    def on_click_11():
        press("id", "zoom-fit")
    zf.addEventListener("click", on_click_11)
    def bar_btn_fn_6():
        press("id", "zoom-in")
    zi = barBtn("plus", "Zoom in (Ctrl+=)", bar_btn_fn_6)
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
        nodes.name.disabled = not not o.disabled
        nodes.name.placeholder = o.placeholder or "No document open"
        if document.activeElement != nodes.name and nodes.name.value != o.value:
            nodes.name.value = o.value
    if nodes.pg and pgi:
        nodes.pg.textContent = pgi.textContent
    if nodes.zf and z:
        nodes.zf.textContent = z.textContent
    if nodes.info and info:
        const t = info.textContent.replace(regex(r"!$", ""), "")
        nodes.info.textContent = "" if o and o.disabled else t
    if nodes.chip:
        nodes.chip.querySelector("span").textContent = "Ready" if o and o.disabled else "Open"
    active = document.querySelector("#tools .view-seg-btn.active")
    at = active and active.dataset.tool
    def each_b(b):
        b.classList.toggle("on", b.dataset.tool == at)
    document.querySelectorAll(".pn-pop [data-tool]").forEach(each_b)
    def each_b_2(b):
        s = $(b.dataset.id)
        b.disabled = not not (s and s.disabled)
    document.querySelectorAll(".pn-pop [data-id]").forEach(each_b_2)
    def each_b_3(b):
        s = document.querySelector("#pagebar [data-page=\"" + b.dataset.page + "\"]")
        b.disabled = not not (s and s.disabled)
    document.querySelectorAll(".pn-pop [data-page]").forEach(each_b_3)
    if nodes.tools:
        nodes.tools.classList.toggle("on", not not at and at != "select")
    forms = $("forms-btn")
    find = $("find-btn")
    def each_b_4(b):
        const t = b.title or ""
        src = forms if regex(r"form", "i").test(t) else (find if regex(r"Find", "").test(t) else None)
        if src:
            b.disabled = not not src.disabled
    document.querySelectorAll(".pn-dock-main .pn-d").forEach(each_b_4)
def enter():
    if on:
        return
    on = True
    document.body.classList.add("pn-on")
    document.body.classList.toggle("pn-dark", dark())
    build()
    paintTheme()
    sync()
    def fn_8():
        sync()
    mo = new MutationObserver(fn_8)
    def each_id(id):
        n = $(id)
        if n:
            mo.observe(n, {"subtree": True, "childList": True, "attributes": True, "characterData": True})
    ["tools", "pagebar", "page-info", "doc-info", "zoom-fit", "sidebar"].forEach(each_id)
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
    def each_n_2(n):
        n.remove()
    document.querySelectorAll(".pn").forEach(each_n_2)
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
        def on_click_12():
            setLayout("nova")
        b.addEventListener("click", on_click_12)
        foot.appendChild(b)
        b.querySelector("svg").style.cssText = "width:1em;height:1em"
def on_keydown_2(e):
    if not on:
        return
    if (e.metaKey or e.ctrlKey) and e.key.toLowerCase() == "k":
        e.preventDefault()
        closePal() if palEl else openPal()
    elif e.key == "Escape" and popEl:
        closePop()
document.addEventListener("keydown", on_keydown_2)
def on_mousedown_2(e):
    if popEl and not e.target.closest(".pn-pop") and not e.target.closest(".pn-d"):
        closePop()
document.addEventListener("mousedown", on_mousedown_2)
def on_resize():
    if on != wanted():
        apply()
window.addEventListener("resize", on_resize)
def fn_9():
    return on
window.PeekerNova = {"on": fn_9, "set": setLayout, "openPalette": openPal}
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", apply)
else:
    apply()
