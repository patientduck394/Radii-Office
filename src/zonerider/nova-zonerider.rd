# radix: js wrap
use strict
# ========================================================
# ZONERIDER: THE NOVA LAYOUT
# Its own dock, bar, capsule, flyout panels, palette and status pill, drawn on top of the same editor.
# Every button runs the editor's own commands (window.Zonerider.menus and the original controls), so nothing is duplicated.
# Choose it in More > Layout (or the Nova button in the classic top bar). Saved as localStorage zonerider_layout = 'nova'.
# Icons come from nova-icons.js (Vadivam, then Gravity UI, then Lucide); anything else uses Zonerider's own icons.
# ========================================================
use strict
LAYOUT_KEY = "zonerider_layout"
DARK_KEY = "zonerider_nova_dark"
# inside Writeout or Bitbook's 3D Scene block: never Nova
if new URLSearchParams(location.search).has("embed") and window.parent != window:
    return
ICONS = window.NovaIcons or {}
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
def $(id):
    return document.getElementById(id)
def Z():
    return window.Zonerider
# ---------- icons: Nova's sets first, then Zonerider's own ----------
MAP = {"undo": "undo", "redo": "redo", "plus": "plus", "folder": "folder", "save": "save", "export": "export", "import": "import", "people": "user", "eye": "eye", "camera": "image", "sun": "sun", "bulb": "lightbulb", "cube": "cube", "sphere": "orb", "icosphere": "orb", "magnet": "magnet", "keyboard": "keyboard", "info": "info", "home": "home", "gear": "gear", "trash": "trash", "copy": "copy", "duplicate": "duplicate", "check": "check", "play": "play", "film": "play", "sparkle": "sparkle", "palette": "palette", "key": "star", "globe": "web", "ball": "orb", "shape": "shapes", "object": "cube", "plane": "page", "grid": "grid", "new": "newDoc", "newfile": "newDoc", "share": "share", "download": "download", "file": "file", "search": "search", "moon": "moon", "x": "close", "menu": "menu"}
def ic(name, cls):
    k = MAP[name] or name
    d = ICONS[k]
    if d:
        if d[0] == "g":
            return "<svg class=\"nv-ic nv-g" + (" " + cls if cls else "") + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">" + d[1] + "</svg>"
        return "<svg class=\"nv-ic" + (" " + cls if cls else "") + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + d[1] + "</svg>"
    z = Z()
    return z.ico(name, "nv-ic" + (" " + cls if cls else "")) if z and z.ico else ""
on = False
built = False
dark = True
panelId = None
popEl = None
palEl = None
timer = 0
statusObs = None
nodes = {}
def wide():
    return window.innerWidth > 860
def want():
    try:
        return localStorage.getItem(LAYOUT_KEY) != "classic"
    except Exception as e:
        return True
def setLayout(v):
    try:
        localStorage.setItem(LAYOUT_KEY, v)
    except Exception as e:
        pass
    apply()
def click(sel):
    b = document.querySelector(sel)
    if b:
        b.click()
def pressed(sel):
    b = document.querySelector(sel)
    return not not b and b.getAttribute("aria-pressed") == "true"
def st():
    z = Z()
    return z and z.state
def refit():
    def later():
        window.dispatchEvent(new Event("resize"))
    setTimeout(later, 30)
# ---------- the menus the editor already has, as lists of rows ----------
def rows(name):
    z = Z()
    if not z or not z.menus or not z.menus[name]:
        return []
    out = []
    head = None
    def each_it(it):
        if it == "-":
            return
        if it[0] and it[0][0] == "#":
            head = it[0].slice(1)
            out.push({"head": head})
            return
        out.push({"label": it[0], "kbd": it[1], "run": it[2], "icon": it[3], "group": head})
    z.menus[name]().forEach(each_it)
    return out
# ---------- tiles ----------
def tile(label, icon, run, opts):
    opts = opts or {}
    b = el("button", "nv-t " + ("nv-big" if opts.big else "nv-sm"))
    b.type = "button"
    b.title = label + ("  (" + opts.kbd + ")" if opts.kbd else "")
    b.innerHTML = ic(icon) + "<span class=\"nv-lab\">" + esc(label) + "</span>" + ("<kbd>" + esc(opts.kbd) + "</kbd>" if opts.kbd else "")
    def on_click(e):
        e.stopPropagation()
        try:
            run(e)
        except Exception as err:
            console.error(err)
        if not (opts.keep or e.shiftKey):
            closePanel()
        sync()
    b.addEventListener("click", on_click)
    if opts.on:
        b._on = opts.on
    return b
def section(title, nodesList, cols):
    s = el("section", "nv-sec")
    s.appendChild(el("h4", None, esc(title)))
    g = el("div", "nv-grid" + (" c" + cols if cols else ""))
    def each_n(n):
        g.appendChild(n)
    nodesList.forEach(each_n)
    s.appendChild(g)
    return s
def rowTiles(name, filter):
    groups = []
    cur = None
    def each_r(r):
        if r.head:
            cur = {"title": r.head, "items": []}
            groups.push(cur)
            return
        if filter and not filter(r):
            return
        if not cur:
            cur = {"title": None, "items": []}
            groups.push(cur)
        cur.items.push(r)
    rows(name).forEach(each_r)
    def keep_g(g):
        return g.items.length
    return groups.filter(keep_g)
def itemTile(r):
    return tile(r.label, r.icon or "sparkle", r.run, {"kbd": r.kbd})
# ---------- the dock's groups ----------
GROUPS = [{"id": "tools", "name": "Tools", "icon": "move", "title": "Move, rotate, scale, snap and modes"}, {"id": "add", "name": "Add", "icon": "plus", "title": "Add shapes, lights and cameras"}, {"id": "object", "name": "Object", "icon": "cube", "title": "Work on the selected object"}, {"id": "view", "name": "View", "icon": "eye", "title": "Views, shading and panels"}, {"id": "render", "name": "Render", "icon": "camera", "title": "Render images and videos"}, {"id": "scene", "name": "Scene", "icon": "list", "title": "The outliner: every object in the scene"}]
def groupBody(id):
    body = el("div", "nv-pbody")
    z = Z()
    if id == "tools":
        def tile_fn():
            click("[data-tool=\"translate\"]")
        def fn():
            return pressed("[data-tool=\"translate\"]")
        def tile_fn_2():
            click("[data-tool=\"rotate\"]")
        def fn_2():
            return pressed("[data-tool=\"rotate\"]")
        def tile_fn_3():
            click("[data-tool=\"scale\"]")
        def fn_3():
            return pressed("[data-tool=\"scale\"]")
        def tile_fn_4():
            click("[data-space=\"world\"]")
        def fn_4():
            return pressed("[data-space=\"world\"]")
        def tile_fn_5():
            click("[data-space=\"local\"]")
        def fn_5():
            return pressed("[data-space=\"local\"]")
        def tile_fn_6():
            click("#zr-snap")
        def fn_6():
            return pressed("#zr-snap")
        body.appendChild(section("Transform", [tile("Move", "move", tile_fn, {"kbd": "G", "keep": True, "on": fn}), tile("Rotate", "rotate", tile_fn_2, {"kbd": "R", "keep": True, "on": fn_2}), tile("Scale", "scale", tile_fn_3, {"kbd": "Shift S", "keep": True, "on": fn_3}), tile("Global axes", "globe", tile_fn_4, {"keep": True, "on": fn_4}), tile("Local axes", "object", tile_fn_5, {"keep": True, "on": fn_5}), tile("Snap", "magnet", tile_fn_6, {"keep": True, "on": fn_6})], 2))
        def tile_fn_7():
            click("[data-mode=\"object\"]")
        def fn_7():
            return pressed("[data-mode=\"object\"]")
        def tile_fn_8():
            click("[data-mode=\"edit\"]")
        def fn_8():
            return pressed("[data-mode=\"edit\"]")
        body.appendChild(section("Mode", [tile("Object Mode", "cube", tile_fn_7, {"kbd": "Tab", "keep": True, "on": fn_7}), tile("Edit Mode", "edit", tile_fn_8, {"kbd": "Tab", "keep": True, "on": fn_8})], 2))
        def each_g(g):
            body.appendChild(section(g.title or "Edit", g.items.map(itemTile), 2))
        rowTiles("edit").forEach(each_g)
    elif id == "view":
        def tile_fn_9():
            click("[data-shade=\"wire\"]")
        def fn_9():
            return pressed("[data-shade=\"wire\"]")
        def tile_fn_10():
            click("[data-shade=\"solid\"]")
        def fn_10():
            return pressed("[data-shade=\"solid\"]")
        def tile_fn_11():
            click("[data-shade=\"material\"]")
        def fn_11():
            return pressed("[data-shade=\"material\"]")
        def tile_fn_12():
            click("[data-shade=\"rendered\"]")
        def fn_12():
            return pressed("[data-shade=\"rendered\"]")
        body.appendChild(section("Shading", [tile("Wireframe", "wire", tile_fn_9, {"kbd": "Z", "keep": True, "on": fn_9}), tile("Solid", "solid", tile_fn_10, {"keep": True, "on": fn_10}), tile("Material", "material", tile_fn_11, {"keep": True, "on": fn_11}), tile("Rendered", "sun", tile_fn_12, {"keep": True, "on": fn_12})], 2))
        const shade = regex(r"^(Wireframe|Solid|Material Preview|Rendered)$", "")
        def row_tiles_fn_r(r):
            return not shade.test(r.label)
        def each_g_2(g):
            body.appendChild(section(g.title or "View", g.items.map(itemTile), 2))
        rowTiles("view", row_tiles_fn_r).forEach(each_g_2)
    elif id == "scene":
        body.appendChild(el("p", "nv-note", "The outliner is open beside this panel. Click an object to select it, double-click to rename!"))
    else:
        def each_g_3(g):
            def keep_x(x):
                return x.id == id
            body.appendChild(section(g.title or GROUPS.filter(keep_x)[0].name, g.items.map(itemTile), 3 if id == "add" else 2))
        rowTiles(id).forEach(each_g_3)
    return body
# ---------- the flyout panel ----------
def openPanel(id):
    closePop()
    if id == "scene":
        closePanel(True)
        panelId = "scene"
        document.body.classList.add("nv-scene")
        dockSync()
        refit()
        return
    document.body.classList.remove("nv-scene")
    def keep_x_2(x):
        return x.id == id
    g = GROUPS.filter(keep_x_2)[0]
    p = nodes.panel
    p.innerHTML = ""
    head = el("div", "nv-phead", "<span class=\"nv-pic\">" + ic(g.icon) + "</span><b>" + esc(g.name) + "</b><small>" + esc(g.title) + "</small>")
    x = el("button", "nv-t nv-ic-btn", ic("close"))
    x.type = "button"
    x.title = "Close"
    def on_click_2():
        closePanel()
    x.addEventListener("click", on_click_2)
    head.appendChild(x)
    p.appendChild(head)
    p.appendChild(groupBody(id))
    p.hidden = False
    panelId = id
    p.classList.remove("pop")
    void p.offsetWidth
    p.classList.add("pop")
    dockSync()
    sync()
def closePanel(keepScene):
    if nodes.panel:
        nodes.panel.hidden = True
    if not keepScene and document.body.classList.contains("nv-scene"):
        document.body.classList.remove("nv-scene")
        refit()
    panelId = panelId if keepScene else None
    dockSync()
def togglePanelFor(id):
    if panelId == id:
        closePanel()
    else:
        openPanel(id)
# ---------- little popover menus (File, More...) ----------
def closePop():
    if popEl:
        popEl.remove()
        popEl = None
    def each_n_2(n):
        n.classList.remove("nv-open")
    document.querySelectorAll(".nv-open").forEach(each_n_2)
def openPop(anchor, items, opts):
    closePop()
    closePanel()
    m = el("div", "nv-pop")
    popEl = m
    def each_it_2(it):
        if it == "-":
            m.appendChild(el("hr"))
            return
        if it.head:
            m.appendChild(el("div", "nv-ph", esc(it.head)))
            return
        b = el("button", "nv-pi" + (" on" if it.checked else ""), "<span>" + ic(it.icon or "sparkle") + "</span><i>" + esc(it.label) + "</i>" + ("<kbd>" + esc(it.kbd) + "</kbd>" if it.kbd else ""))
        b.type = "button"
        def on_click_3(e):
            e.stopPropagation()
            closePop()
            try:
                it.run()
            except Exception as err:
                console.error(err)
            sync()
        b.addEventListener("click", on_click_3)
        m.appendChild(b)
    items.forEach(each_it_2)
    document.body.appendChild(m)
    r = anchor.getBoundingClientRect()
    mw = m.offsetWidth
    mh = m.offsetHeight
    let x
    let y
    if opts and opts.side == "right":
        x = r.right + 10
        y = Math.min(r.top, innerHeight - mh - 10)
    else:
        x = Math.min(r.left, innerWidth - mw - 10)
        y = Math.min(r.bottom + 8, innerHeight - mh - 10)
    m.style.left = Math.max(8, x) + "px"
    m.style.top = Math.max(8, y) + "px"
    anchor.classList.add("nv-open")
def fileItems():
    def map_r(r):
        return {"head": r.head} if r.head else {"label": r.label, "icon": r.icon, "kbd": r.kbd, "run": r.run}
    return rows("file").map(map_r)
def exportItems():
    def keep_r(r):
        return r.label and regex(r"^(Export|Render)", "").test(r.label)
    def map_r_2(r):
        return {"label": r.label, "icon": r.icon, "run": r.run}
    return rows("file").filter(keep_r).map(map_r_2)
def moreItems():
    def fn_13():
        pass
    def fn_14():
        setLayout("classic")
    items = [{"head": "Layout"}, {"label": "Nova (this layout)", "icon": "sparkle", "checked": True, "run": fn_13}, {"label": "Classic Zonerider", "icon": "layout", "run": fn_14}, "-", {"head": "Nova"}, {"label": "Light Nova" if dark else "Dark Nova", "icon": "sun" if dark else "moon", "run": toggleDark}]
    def each_r_2(r):
        if not r.head:
            items.push({"label": r.label, "icon": r.icon, "kbd": r.kbd, "run": r.run})
    rows("help").forEach(each_r_2)
    return items
# ---------- the command palette ----------
def commands():
    out = []
    def each_m(m):
        def each_r_3(r):
            if not r.head:
                out.push({"label": r.label, "where": m[1], "icon": r.icon or "sparkle", "kbd": r.kbd, "run": r.run})
        rows(m[0]).forEach(each_r_3)
    [["file", "File"], ["edit", "Edit"], ["add", "Add"], ["object", "Object"], ["view", "View"], ["render", "Render"], ["help", "Help"]].forEach(each_m)
    def fn_15():
        setLayout("classic")
    out.push({"label": "Classic layout", "where": "Layout", "icon": "layout", "run": fn_15})
    out.push({"label": "Light Nova" if dark else "Dark Nova", "where": "Nova", "icon": "sun" if dark else "moon", "run": toggleDark})
    return out
def closePalette():
    if palEl:
        palEl.remove()
        palEl = None
def openPalette():
    closePop()
    closePanel()
    closePalette()
    all = commands()
    back = el("div", "nv-pal-back")
    back.innerHTML = "<div class=\"nv-pal\" role=\"dialog\" aria-label=\"Jump to anything\"><div class=\"nv-pal-in\">" + ic("search") + "<input type=\"text\" placeholder=\"Jump to anything: add a cube, frame all, render…\" aria-label=\"Search commands\"><kbd>Esc</kbd></div><div class=\"nv-pal-list\"></div></div>"
    document.body.appendChild(back)
    palEl = back
    input = back.querySelector("input")
    list = back.querySelector(".nv-pal-list")
    idx = 0
    shown = []
    def paint():
        q = input.value.trim().toLowerCase()
        terms = q.split(regex(r"\s+", "")).filter(Boolean)
        def keep_c(c):
            h = (c.label + " " + c.where).toLowerCase()
            def all_t(t):
                return h.indexOf(t) != -1
            return terms.every(all_t)
        shown = all.filter(keep_c).slice(0, 40)
        if idx >= shown.length:
            idx = Math.max(0, shown.length - 1)
        list.innerHTML = ""
        if not shown.length:
            list.appendChild(el("div", "nv-pal-empty", "Nothing matches that!"))
            return
        def each_c(c, i):
            b = el("button", "nv-pal-item" + (" kb" if i == idx else ""), "<span class=\"nv-pal-ic\">" + ic(c.icon) + "</span><span class=\"nv-pal-l\">" + esc(c.label) + "</span><em>" + esc(c.where) + "</em>" + ("<kbd>" + esc(c.kbd) + "</kbd>" if c.kbd else ""))
            b.type = "button"
            def on_click_4():
                go(c)
            b.addEventListener("click", on_click_4)
            def on_mousemove():
                idx = i
                mark()
            b.addEventListener("mousemove", on_mousemove)
            list.appendChild(b)
        shown.forEach(each_c)
    def mark():
        def each_b(b, i):
            b.classList.toggle("kb", i == idx)
        list.querySelectorAll(".nv-pal-item").forEach(each_b)
        k = list.querySelector(".kb")
        if k:
            k.scrollIntoView({"block": "nearest"})
    def go(c):
        closePalette()
        try:
            c.run()
        except Exception as err:
            console.error(err)
        sync()
    def on_input():
        idx = 0
        paint()
    input.addEventListener("input", on_input)
    def on_keydown(e):
        if e.key == "Escape":
            e.preventDefault()
            closePalette()
        elif e.key == "ArrowDown":
            e.preventDefault()
            idx = Math.min(shown.length - 1, idx + 1)
            mark()
        elif e.key == "ArrowUp":
            e.preventDefault()
            idx = Math.max(0, idx - 1)
            mark()
        elif e.key == "Enter":
            e.preventDefault()
            if shown[idx]:
                go(shown[idx])
        e.stopPropagation()
    input.addEventListener("keydown", on_keydown)
    def on_mousedown(e):
        if e.target == back:
            closePalette()
    back.addEventListener("mousedown", on_mousedown)
    paint()
    def later_2():
        input.focus()
    setTimeout(later_2, 0)
# ---------- the floating capsule over the viewport ----------
def capBtn(icon, title, run, onf, needSel):
    b = el("button", "nv-t nv-ic-btn", ic(icon))
    b.type = "button"
    b.title = title
    def on_click_5(e):
        e.stopPropagation()
        try:
            run()
        except Exception as err:
            console.error(err)
        sync()
    b.addEventListener("click", on_click_5)
    b._on = onf
    b._needSel = needSel
    return b
def buildCapsule():
    c = el("div", "nv-capsule")
    in_ = el("div", "nv-capsule-in")
    c.appendChild(in_)
    label = el("span", "nv-sel", "<i></i><b>Nothing selected</b>")
    nodes.sel = label
    in_.appendChild(label)
    in_.appendChild(el("span", "nv-csep"))
    def cap_btn_fn():
        click("[data-tool=\"translate\"]")
    def cap_btn_fn_2():
        return pressed("[data-tool=\"translate\"]")
    in_.appendChild(capBtn("move", "Move (G)", cap_btn_fn, cap_btn_fn_2))
    def cap_btn_fn_3():
        click("[data-tool=\"rotate\"]")
    def cap_btn_fn_4():
        return pressed("[data-tool=\"rotate\"]")
    in_.appendChild(capBtn("rotate", "Rotate (R)", cap_btn_fn_3, cap_btn_fn_4))
    def cap_btn_fn_5():
        click("[data-tool=\"scale\"]")
    def cap_btn_fn_6():
        return pressed("[data-tool=\"scale\"]")
    in_.appendChild(capBtn("scale", "Scale (Shift+S)", cap_btn_fn_5, cap_btn_fn_6))
    in_.appendChild(el("span", "nv-csep"))
    def cap_btn_fn_7():
        click("[data-space=\"world\"]")
    def cap_btn_fn_8():
        return pressed("[data-space=\"world\"]")
    in_.appendChild(capBtn("globe", "Global axes", cap_btn_fn_7, cap_btn_fn_8))
    def cap_btn_fn_9():
        click("[data-space=\"local\"]")
    def cap_btn_fn_10():
        return pressed("[data-space=\"local\"]")
    in_.appendChild(capBtn("object", "Local axes", cap_btn_fn_9, cap_btn_fn_10))
    def cap_btn_fn_11():
        click("#zr-snap")
    def cap_btn_fn_12():
        return pressed("#zr-snap")
    in_.appendChild(capBtn("magnet", "Snap", cap_btn_fn_11, cap_btn_fn_12))
    in_.appendChild(el("span", "nv-csep"))
    def cap_btn_fn_13():
        Z().duplicate()
    in_.appendChild(capBtn("duplicate", "Duplicate (Shift+D)", cap_btn_fn_13, None, True))
    def cap_btn_fn_14():
        s = st()
        Z().frameObjects(s.selected)
    in_.appendChild(capBtn("focus", "Frame selected (F)", cap_btn_fn_14, None, True))
    def cap_btn_fn_15():
        hideSelected()
    in_.appendChild(capBtn("eye", "Hide (H)", cap_btn_fn_15, None, True))
    def cap_btn_fn_16():
        Z().del()
    in_.appendChild(capBtn("trash", "Delete (X)", cap_btn_fn_16, None, True))
    in_.appendChild(el("span", "nv-csep"))
    def each_s(s, i):
        def cap_btn_fn_17():
            click("[data-shade=\"" + s + "\"]")
        def cap_btn_fn_18():
            return pressed("[data-shade=\"" + s + "\"]")
        in_.appendChild(capBtn(["wire", "solid", "material", "sun"][i], ["Wireframe (Z)", "Solid", "Material Preview", "Rendered"][i], cap_btn_fn_17, cap_btn_fn_18))
    ["wire", "solid", "material", "rendered"].forEach(each_s)
    return c
# the editor hides objects through its Object menu
def hideSelected():
    def keep_x_3(x):
        return x.label == "Hide"
    r = rows("object").filter(keep_x_3)[0]
    if r:
        r.run()
# ---------- build and tear down ----------
def build():
    if built:
        return
    built = True
    app = $("zr-app")
    view = $("zr-view")
    # dock
    dock = el("nav", "nv nv-dock")
    dock.id = "nv-dock"
    dock.setAttribute("aria-label", "Zonerider tools")
    logo = el("a", "nv-logo", "<img src=\"favicon.svg\" alt=\"Zonerider\">")
    logo.href = "/"
    logo.title = "Radii Office home"
    dock.appendChild(logo)
    main = el("div", "nv-dock-main")
    def each_g_4(g):
        const b = el("button", "nv-d", ic(g.icon) + "<span>" + esc(g.name) + "</span>")
        b.type = "button"
        b.title = g.title
        b.dataset.g = g.id
        def on_click_6(e):
            e.stopPropagation()
            togglePanelFor(g.id)
        b.addEventListener("click", on_click_6)
        main.appendChild(b)
    GROUPS.forEach(each_g_4)
    props = el("button", "nv-d", ic("panelRight") + "<span>Props</span>")
    props.type = "button"
    props.title = "Show or hide the properties panel (N)"
    props.dataset.g = "props"
    def on_click_7(e):
        e.stopPropagation()
        closePanel()
        Z().togglePanel("right")
        refit()
        sync()
    props.addEventListener("click", on_click_7)
    main.appendChild(props)
    dock.appendChild(main)
    end = el("div", "nv-dock-end")
    file = el("button", "nv-d", ic("folder") + "<span>File</span>")
    file.type = "button"
    file.title = "New, open, save, import and export"
    def on_click_8(e):
        e.stopPropagation()
        openPop(file, fileItems(), {"side": "right"})
    file.addEventListener("click", on_click_8)
    theme = el("button", "nv-d", ic("moon") + "<span>Theme</span>")
    theme.type = "button"
    theme.title = "Light or dark Nova"
    theme.addEventListener("click", toggleDark)
    nodes.theme = theme
    more = el("button", "nv-d nv-grey", ic("gear") + "<span>More</span>")
    more.type = "button"
    more.title = "Layout, shortcuts and about"
    def on_click_9(e):
        e.stopPropagation()
        openPop(more, moreItems(), {"side": "right"})
    more.addEventListener("click", on_click_9)
    end.appendChild(file)
    end.appendChild(theme)
    end.appendChild(more)
    dock.appendChild(end)
    app.appendChild(dock)
    # top bar
    bar = el("header", "nv nv-bar")
    bar.id = "nv-bar"
    left = el("div", "nv-bar-l", "<b class=\"nv-title\">Zonerider</b><span class=\"nv-saved\">" + ic("check") + "Saved</span>")
    nodes.saved = left.querySelector(".nv-saved")
    search = el("button", "nv-search", ic("search") + "<span>Jump to anything</span><kbd>" + ("⌘K" if regex(r"Mac", "").test(navigator.platform) else "Ctrl K") + "</kbd>")
    search.type = "button"
    search.addEventListener("click", openPalette)
    right = el("div", "nv-bar-r")
    def bb(icon, title, run, label):
        const b = el("button", "nv-t nv-barbtn" + (" nv-withlab" if label else ""), ic(icon) + ("<span>" + esc(label) + "</span>" if label else ""))
        b.type = "button"
        b.title = title
        def on_click_10(e):
            e.stopPropagation()
            run(b)
            sync()
        b.addEventListener("click", on_click_10)
        return b
    def bb_fn():
        Z().undo()
    right.appendChild(bb("undo", "Undo (Ctrl+Z)", bb_fn))
    def bb_fn_2():
        Z().redo()
    right.appendChild(bb("redo", "Redo (Ctrl+Shift+Z)", bb_fn_2))
    def bb_fn_3():
        def keep_x_4(x):
            return x.label == "Open…"
        r = rows("file").filter(keep_x_4)[0]
        if r:
            r.run()
    right.appendChild(bb("folder", "Open a scene or import a model", bb_fn_3))
    def bb_fn_b(b):
        openPop(b, exportItems())
    right.appendChild(bb("export", "Export", bb_fn_b, "Export"))
    def bb_fn_4():
        if window.RadiiCollab:
            window.RadiiCollab.toggle("people")
    share = bb("share", "Share and collaborate", bb_fn_4, "Share")
    share.classList.add("nv-primary")
    right.appendChild(share)
    bar.appendChild(left)
    bar.appendChild(search)
    bar.appendChild(right)
    app.appendChild(bar)
    # flyout panel
    panel = el("aside", "nv nv-panel")
    panel.id = "nv-panel"
    panel.hidden = True
    app.appendChild(panel)
    nodes.panel = panel
    # capsule and status pill live inside the viewport
    nodes.capsule = buildCapsule()
    view.appendChild(nodes.capsule)
    nodes.capsule.classList.add("nv")
    pill = el("div", "nv nv-status")
    pill.id = "nv-status"
    view.appendChild(pill)
    nodes.pill = pill
    nodes.dock = dock
    # the classic top bar offers a way in
    top = document.querySelector(".zr-top")
    if top and not top.querySelector(".zr-nova-btn"):
        const b = el("button", "zr-toggle zr-nova-btn", "Nova layout")
        b.type = "button"
        b.title = "Switch to the Nova layout"
        def on_click_11():
            setLayout("nova")
        b.addEventListener("click", on_click_11)
        const sp = top.querySelector(".zr-spacer")
        top.insertBefore(b, sp.nextSibling if sp else None)
    # status mirrors the editor's own status line
    src = $("zr-status")
    if src and window.MutationObserver:
        def fn_16():
            pill.innerHTML = src.innerHTML
        const mirror = fn_16
        statusObs = new MutationObserver(mirror)
        statusObs.observe(src, {"childList": True, "subtree": True, "characterData": True})
        mirror()
    def on_mousedown_2(e):
        if not on:
            return
        if popEl and not e.target.closest(".nv-pop") and not e.target.closest(".nv-d") and not e.target.closest(".nv-barbtn"):
            closePop()
        if nodes.panel and not nodes.panel.hidden and not e.target.closest(".nv"):
            closePanel()
    document.addEventListener("mousedown", on_mousedown_2)
    def on_keydown_2(e):
        if not on:
            return
        if (e.metaKey or e.ctrlKey) and (e.key == "k" or e.key == "K"):
            e.preventDefault()
            e.stopPropagation()
            if palEl:
                closePalette()
            else:
                openPalette()
        elif e.key == "Escape":
            if palEl:
                closePalette()
            elif popEl:
                closePop()
            elif panelId:
                closePanel()
    document.addEventListener("keydown", on_keydown_2, True)
def dockSync():
    if not nodes.dock:
        return
    def each_b_2(b):
        g = b.dataset.g
        onNow = False
        if g == "props":
            onNow = not $("zr-app").classList.contains("zr-no-right")
        elif g:
            onNow = panelId == g
        b.classList.toggle("on", onNow)
    nodes.dock.querySelectorAll(".nv-d").forEach(each_b_2)
    if nodes.theme:
        nodes.theme.innerHTML = ic("sun" if dark else "moon") + "<span>" + ("Light" if dark else "Dark") + "</span>"
# keep every highlight and the capsule's contents right
def sync():
    if not on:
        return
    def each_b_3(b):
        if b._on:
            b.classList.toggle("on", not not b._on())
    document.querySelectorAll(".nv-t").forEach(each_b_3)
    s = st()
    if s:
        const n = s.selected.length if s.selected else 0
        def each_b_4(b):
            if b._needSel:
                b.disabled = not n
        document.querySelectorAll(".nv-capsule .nv-t").forEach(each_b_4)
        if nodes.sel:
            const a = s.active
            nodes.sel.querySelector("b").textContent = (a.name if a else "Selection") + (" +" + (n - 1) if n > 1 else "") if n else "Nothing selected"
            nodes.sel.classList.toggle("none", not n)
    dockSync()
# the little Saved chip blips whenever the editor stores the scene
lastSave = ""
def watchSave():
    v = ""
    try:
        v = String((localStorage.getItem("zonerider_scene") or "").length) + ":" + (localStorage.getItem("zonerider_scene") or "").slice(-40)
    except Exception as e:
        pass
    if nodes.saved and v != lastSave:
        lastSave = v
        nodes.saved.classList.remove("blip")
        void nodes.saved.offsetWidth
        nodes.saved.classList.add("blip")
def toggleDark():
    dark = not dark
    try:
        localStorage.setItem(DARK_KEY, "1" if dark else "0")
    except Exception as e:
        pass
    document.body.classList.toggle("nv-dark", dark)
    dockSync()
def enter():
    if on:
        return
    z = Z()
    if not z or not z.menus:
        return
    on = True
    try:
        const d = localStorage.getItem(DARK_KEY)
        dark = True if d is null else d == "1"
    except Exception as e:
        dark = True
    build()
    document.body.classList.add("zr-nova", "nv-on")
    document.body.classList.toggle("nv-dark", dark)
    def each_n_3(n):
        n.hidden = True if n == nodes.panel else False
    document.querySelectorAll(".nv").forEach(each_n_3)
    def every_2():
        sync()
        watchSave()
    timer = setInterval(every_2, 350)
    sync()
    refit()
def leave():
    if not on:
        return
    on = False
    clearInterval(timer)
    closePop()
    closePalette()
    closePanel()
    document.body.classList.remove("zr-nova", "nv-on", "nv-dark", "nv-scene")
    def each_n_4(n):
        n.hidden = True
    document.querySelectorAll(".nv").forEach(each_n_4)
    refit()
def apply():
    if want() and wide():
        enter()
    else:
        leave()
def init():
    # the classic top bar always carries the Nova button (even when Nova is off)
    def every_3():
        if not Z() or not Z().menus:
            return
        clearInterval(t0)
        if not built:
            # build lazily, but always add the switch button to the classic bar
            const top = document.querySelector(".zr-top")
            if top and not top.querySelector(".zr-nova-btn"):
                const b = el("button", "zr-toggle zr-nova-btn", "Nova layout")
                b.type = "button"
                b.title = "Switch to the Nova layout"
                def on_click_12():
                    setLayout("nova")
                b.addEventListener("click", on_click_12)
                const sp = top.querySelector(".zr-spacer")
                top.insertBefore(b, sp)
        apply()
    t0 = setInterval(every_3, 60)
    def on_resize():
        apply()
    window.addEventListener("resize", on_resize)
    def on_storage(e):
        if e.key == LAYOUT_KEY:
            apply()
    window.addEventListener("storage", on_storage)
def fn_17():
    return on
window.ZonerNova = {"on": fn_17, "set": setLayout, "palette": openPalette}
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", init)
else:
    init()
