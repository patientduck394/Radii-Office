# radix: js wrap
js("\"use strict\"")
# ========================================================
# ZONERIDER: THE NOVA LAYOUT
# Its own dock, bar, capsule, flyout panels, palette and status pill, drawn on top of the same editor.
# Every button runs the editor's own commands (window.Zonerider.menus and the original controls), so nothing is duplicated.
# Choose it in More > Layout (or the Nova button in the classic top bar). Saved as localStorage zonerider_layout = 'nova'.
# Icons come from nova-icons.js (Vadivam, then Gravity UI, then Lucide); anything else uses Zonerider's own icons.
# ========================================================
js("'use strict'")
LAYOUT_KEY = "zonerider_layout"
DARK_KEY = "zonerider_nova_dark"
# inside Writeout or Bitbook's 3D Scene block: never Nova
if new URLSearchParams(location.search).has("embed") and (window.parent != window):
    return
ICONS = window.NovaIcons or {}
def _cbfmda_1(s):
    def _cbfmda_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbfmda_2)
esc = _cbfmda_1
def el(tag, cls, html):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    return e
def _cbfmda_3(id):
    return document.getElementById(id)
$ = _cbfmda_3
def Z():
    return window.Zonerider
# ---------- icons: Nova's sets first, then Zonerider's own ----------
MAP = {"undo": "undo", "redo": "redo", "plus": "plus", "folder": "folder", "save": "save", "export": "export", "import": "import", "people": "user", "eye": "eye", "camera": "image", "sun": "sun", "bulb": "lightbulb", "cube": "cube", "sphere": "orb", "icosphere": "orb", "magnet": "magnet", "keyboard": "keyboard", "info": "info", "home": "home", "gear": "gear", "trash": "trash", "copy": "copy", "duplicate": "duplicate", "check": "check", "play": "play", "film": "play", "sparkle": "sparkle", "palette": "palette", "key": "star", "globe": "web", "ball": "orb", "shape": "shapes", "object": "cube", "plane": "page", "grid": "grid", "new": "newDoc", "newfile": "newDoc", "share": "share", "download": "download", "file": "file", "search": "search", "moon": "moon", "x": "close", "menu": "menu"}
def ic(name, cls):
    k = MAP[name] or name
    d = ICONS[k]
    if d:
        if d[0] == "g":
            return ((("<svg class=\"nv-ic nv-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"nv-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    z = Z()
    return z.ico(name, "nv-ic" + ((" " + cls) if cls else "")) if (z and z.ico) else ""
on = False
built = False
dark = True
panelId = None
popEl = None
palEl = None
timer = 0
statusObs = None
nodes = {}
def _cbfmda_4():
    return window.innerWidth > 860
wide = _cbfmda_4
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
def _cbfmda_5(sel):
    b = document.querySelector(sel)
    if b:
        b.click()
click = _cbfmda_5
def _cbfmda_6(sel):
    b = document.querySelector(sel)
    return (not (not b)) and (b.getAttribute("aria-pressed") == "true")
pressed = _cbfmda_6
def _cbfmda_7():
    z = Z()
    return z and z.state
st = _cbfmda_7
def _cbfmda_8():
    def _cbfmda_9():
        window.dispatchEvent(new Event("resize"))
    setTimeout(_cbfmda_9, 30)
refit = _cbfmda_8
# ---------- the menus the editor already has, as lists of rows ----------
def rows(name):
    z = Z()
    if ((not z) or (not z.menus)) or (not z.menus[name]):
        return []
    out = []
    head = None
    def _cbfmda_10(it):
        if it == "-":
            return
        if it[0] and (it[0][0] == "#"):
            head = it[0].slice(1)
            out.push({"head": head})
            return
        out.push({"label": it[0], "kbd": it[1], "run": it[2], "icon": it[3], "group": head})
    z.menus[name]().forEach(_cbfmda_10)
    return out
# ---------- tiles ----------
def tile(label, icon, run, opts):
    opts = opts or {}
    b = el("button", "nv-t " + ("nv-big" if opts.big else "nv-sm"))
    b.type = "button"
    b.title = label + ((("  (" + opts.kbd) + ")") if opts.kbd else "")
    b.innerHTML = (((ic(icon) + "<span class=\"nv-lab\">") + esc(label)) + "</span>") + ((("<kbd>" + esc(opts.kbd)) + "</kbd>") if opts.kbd else "")
    def _cbfmda_11(e):
        e.stopPropagation()
        try:
            run(e)
        except Exception as err:
            console.error(err)
        if not (opts.keep or e.shiftKey):
            closePanel()
        sync()
    b.addEventListener("click", _cbfmda_11)
    if opts.on:
        b._on = opts.on
    return b
def section(title, nodesList, cols):
    s = el("section", "nv-sec")
    s.appendChild(el("h4", None, esc(title)))
    g = el("div", "nv-grid" + ((" c" + cols) if cols else ""))
    def _cbfmda_12(n):
        g.appendChild(n)
    nodesList.forEach(_cbfmda_12)
    s.appendChild(g)
    return s
def rowTiles(name, filter):
    groups = []
    cur = None
    def _cbfmda_13(r):
        if r.head:
            cur = {"title": r.head, "items": []}
            groups.push(cur)
            return
        if filter and (not filter(r)):
            return
        if not cur:
            cur = {"title": None, "items": []}
            groups.push(cur)
        cur.items.push(r)
    rows(name).forEach(_cbfmda_13)
    def _cbfmda_14(g):
        return g.items.length
    return groups.filter(_cbfmda_14)
def itemTile(r):
    return tile(r.label, r.icon or "sparkle", r.run, {"kbd": r.kbd})
# ---------- the dock's groups ----------
GROUPS = [{"id": "tools", "name": "Tools", "icon": "move", "title": "Move, rotate, scale, snap and modes"}, {"id": "add", "name": "Add", "icon": "plus", "title": "Add shapes, lights and cameras"}, {"id": "object", "name": "Object", "icon": "cube", "title": "Work on the selected object"}, {"id": "view", "name": "View", "icon": "eye", "title": "Views, shading and panels"}, {"id": "render", "name": "Render", "icon": "camera", "title": "Render images and videos"}, {"id": "scene", "name": "Scene", "icon": "list", "title": "The outliner: every object in the scene"}]
def groupBody(id):
    body = el("div", "nv-pbody")
    z = Z()
    if id == "tools":
        def _cbfmda_15():
            click("[data-tool=\"translate\"]")
        def _cbfmda_16():
            return pressed("[data-tool=\"translate\"]")
        def _cbfmda_17():
            click("[data-tool=\"rotate\"]")
        def _cbfmda_18():
            return pressed("[data-tool=\"rotate\"]")
        def _cbfmda_19():
            click("[data-tool=\"scale\"]")
        def _cbfmda_20():
            return pressed("[data-tool=\"scale\"]")
        def _cbfmda_21():
            click("[data-space=\"world\"]")
        def _cbfmda_22():
            return pressed("[data-space=\"world\"]")
        def _cbfmda_23():
            click("[data-space=\"local\"]")
        def _cbfmda_24():
            return pressed("[data-space=\"local\"]")
        def _cbfmda_25():
            click("#zr-snap")
        def _cbfmda_26():
            return pressed("#zr-snap")
        body.appendChild(section("Transform", [tile("Move", "move", _cbfmda_15, {"kbd": "G", "keep": True, "on": _cbfmda_16}), tile("Rotate", "rotate", _cbfmda_17, {"kbd": "R", "keep": True, "on": _cbfmda_18}), tile("Scale", "scale", _cbfmda_19, {"kbd": "Shift S", "keep": True, "on": _cbfmda_20}), tile("Global axes", "globe", _cbfmda_21, {"keep": True, "on": _cbfmda_22}), tile("Local axes", "object", _cbfmda_23, {"keep": True, "on": _cbfmda_24}), tile("Snap", "magnet", _cbfmda_25, {"keep": True, "on": _cbfmda_26})], 2))
        def _cbfmda_27():
            click("[data-mode=\"object\"]")
        def _cbfmda_28():
            return pressed("[data-mode=\"object\"]")
        def _cbfmda_29():
            click("[data-mode=\"edit\"]")
        def _cbfmda_30():
            return pressed("[data-mode=\"edit\"]")
        body.appendChild(section("Mode", [tile("Object Mode", "cube", _cbfmda_27, {"kbd": "Tab", "keep": True, "on": _cbfmda_28}), tile("Edit Mode", "edit", _cbfmda_29, {"kbd": "Tab", "keep": True, "on": _cbfmda_30})], 2))
        def _cbfmda_31(g):
            body.appendChild(section(g.title or "Edit", g.items.map(itemTile), 2))
        rowTiles("edit").forEach(_cbfmda_31)
    elif id == "view":
        def _cbfmda_32():
            click("[data-shade=\"wire\"]")
        def _cbfmda_33():
            return pressed("[data-shade=\"wire\"]")
        def _cbfmda_34():
            click("[data-shade=\"solid\"]")
        def _cbfmda_35():
            return pressed("[data-shade=\"solid\"]")
        def _cbfmda_36():
            click("[data-shade=\"material\"]")
        def _cbfmda_37():
            return pressed("[data-shade=\"material\"]")
        def _cbfmda_38():
            click("[data-shade=\"rendered\"]")
        def _cbfmda_39():
            return pressed("[data-shade=\"rendered\"]")
        body.appendChild(section("Shading", [tile("Wireframe", "wire", _cbfmda_32, {"kbd": "Z", "keep": True, "on": _cbfmda_33}), tile("Solid", "solid", _cbfmda_34, {"keep": True, "on": _cbfmda_35}), tile("Material", "material", _cbfmda_36, {"keep": True, "on": _cbfmda_37}), tile("Rendered", "sun", _cbfmda_38, {"keep": True, "on": _cbfmda_39})], 2))
        const shade = regex("^(Wireframe|Solid|Material Preview|Rendered)$", "")
        def _cbfmda_40(r):
            return not shade.test(r.label)
        def _cbfmda_41(g):
            body.appendChild(section(g.title or "View", g.items.map(itemTile), 2))
        rowTiles("view", _cbfmda_40).forEach(_cbfmda_41)
    elif id == "scene":
        body.appendChild(el("p", "nv-note", "The outliner is open beside this panel. Click an object to select it, double-click to rename!"))
    else:
        def _cbfmda_42(g):
            def _cbfmda_43(x):
                return x.id == id
            body.appendChild(section(g.title or GROUPS.filter(_cbfmda_43)[0].name, g.items.map(itemTile), 3 if (id == "add") else 2))
        rowTiles(id).forEach(_cbfmda_42)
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
    def _cbfmda_44(x):
        return x.id == id
    g = GROUPS.filter(_cbfmda_44)[0]
    p = nodes.panel
    p.innerHTML = ""
    head = el("div", "nv-phead", ((((("<span class=\"nv-pic\">" + ic(g.icon)) + "</span><b>") + esc(g.name)) + "</b><small>") + esc(g.title)) + "</small>")
    x = el("button", "nv-t nv-ic-btn", ic("close"))
    x.type = "button"
    x.title = "Close"
    def _cbfmda_45():
        closePanel()
    x.addEventListener("click", _cbfmda_45)
    head.appendChild(x)
    p.appendChild(head)
    p.appendChild(groupBody(id))
    p.hidden = False
    panelId = id
    p.classList.remove("pop")
    js(r"""void p.offsetWidth;""")
    p.classList.add("pop")
    dockSync()
    sync()
def closePanel(keepScene):
    if nodes.panel:
        nodes.panel.hidden = True
    if (not keepScene) and document.body.classList.contains("nv-scene"):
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
    def _cbfmda_46(n):
        n.classList.remove("nv-open")
    document.querySelectorAll(".nv-open").forEach(_cbfmda_46)
def openPop(anchor, items, opts):
    closePop()
    closePanel()
    m = el("div", "nv-pop")
    popEl = m
    def _cbfmda_47(it):
        if it == "-":
            m.appendChild(el("hr"))
            return
        if it.head:
            m.appendChild(el("div", "nv-ph", esc(it.head)))
            return
        b = el("button", "nv-pi" + (" on" if it.checked else ""), (((("<span>" + ic(it.icon or "sparkle")) + "</span><i>") + esc(it.label)) + "</i>") + ((("<kbd>" + esc(it.kbd)) + "</kbd>") if it.kbd else ""))
        b.type = "button"
        def _cbfmda_48(e):
            e.stopPropagation()
            closePop()
            try:
                it.run()
            except Exception as err:
                console.error(err)
            sync()
        b.addEventListener("click", _cbfmda_48)
        m.appendChild(b)
    items.forEach(_cbfmda_47)
    document.body.appendChild(m)
    r = anchor.getBoundingClientRect()
    mw = m.offsetWidth
    mh = m.offsetHeight
    let x
    let y
    if opts and (opts.side == "right"):
        x = r.right + 10
        y = Math.min(r.top, (innerHeight - mh) - 10)
    else:
        x = Math.min(r.left, (innerWidth - mw) - 10)
        y = Math.min(r.bottom + 8, (innerHeight - mh) - 10)
    m.style.left = Math.max(8, x) + "px"
    m.style.top = Math.max(8, y) + "px"
    anchor.classList.add("nv-open")
def fileItems():
    def _cbfmda_49(r):
        return {"head": r.head} if r.head else {"label": r.label, "icon": r.icon, "kbd": r.kbd, "run": r.run}
    return rows("file").map(_cbfmda_49)
def exportItems():
    def _cbfmda_50(r):
        return r.label and regex("^(Export|Render)", "").test(r.label)
    def _cbfmda_51(r):
        return {"label": r.label, "icon": r.icon, "run": r.run}
    return rows("file").filter(_cbfmda_50).map(_cbfmda_51)
def moreItems():
    def _cbfmda_52():
        pass
    def _cbfmda_53():
        setLayout("classic")
    items = [{"head": "Layout"}, {"label": "Nova (this layout)", "icon": "sparkle", "checked": True, "run": _cbfmda_52}, {"label": "Classic Zonerider", "icon": "layout", "run": _cbfmda_53}, "-", {"head": "Nova"}, {"label": "Light Nova" if dark else "Dark Nova", "icon": "sun" if dark else "moon", "run": toggleDark}]
    def _cbfmda_54(r):
        if not r.head:
            items.push({"label": r.label, "icon": r.icon, "kbd": r.kbd, "run": r.run})
    rows("help").forEach(_cbfmda_54)
    return items
# ---------- the command palette ----------
def commands():
    out = []
    def _cbfmda_55(m):
        def _cbfmda_56(r):
            if not r.head:
                out.push({"label": r.label, "where": m[1], "icon": r.icon or "sparkle", "kbd": r.kbd, "run": r.run})
        rows(m[0]).forEach(_cbfmda_56)
    [["file", "File"], ["edit", "Edit"], ["add", "Add"], ["object", "Object"], ["view", "View"], ["render", "Render"], ["help", "Help"]].forEach(_cbfmda_55)
    def _cbfmda_57():
        setLayout("classic")
    out.push({"label": "Classic layout", "where": "Layout", "icon": "layout", "run": _cbfmda_57})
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
    back.innerHTML = ("<div class=\"nv-pal\" role=\"dialog\" aria-label=\"Jump to anything\"><div class=\"nv-pal-in\">" + ic("search")) + "<input type=\"text\" placeholder=\"Jump to anything: add a cube, frame all, render…\" aria-label=\"Search commands\"><kbd>Esc</kbd></div><div class=\"nv-pal-list\"></div></div>"
    document.body.appendChild(back)
    palEl = back
    input = back.querySelector("input")
    list = back.querySelector(".nv-pal-list")
    idx = 0
    shown = []
    def paint():
        q = input.value.trim().toLowerCase()
        terms = q.split(regex("\\s+", "")).filter(Boolean)
        def _cbfmda_58(c):
            h = ((c.label + " ") + c.where).toLowerCase()
            def _cbfmda_59(t):
                return h.indexOf(t) != (-1)
            return terms.every(_cbfmda_59)
        shown = all.filter(_cbfmda_58).slice(0, 40)
        if idx >= shown.length:
            idx = Math.max(0, shown.length - 1)
        list.innerHTML = ""
        if not shown.length:
            list.appendChild(el("div", "nv-pal-empty", "Nothing matches that!"))
            return
        def _cbfmda_60(c, i):
            b = el("button", "nv-pal-item" + (" kb" if (i == idx) else ""), (((((("<span class=\"nv-pal-ic\">" + ic(c.icon)) + "</span><span class=\"nv-pal-l\">") + esc(c.label)) + "</span><em>") + esc(c.where)) + "</em>") + ((("<kbd>" + esc(c.kbd)) + "</kbd>") if c.kbd else ""))
            b.type = "button"
            def _cbfmda_61():
                go(c)
            b.addEventListener("click", _cbfmda_61)
            def _cbfmda_62():
                idx = i
                mark()
            b.addEventListener("mousemove", _cbfmda_62)
            list.appendChild(b)
        shown.forEach(_cbfmda_60)
    def mark():
        def _cbfmda_63(b, i):
            b.classList.toggle("kb", i == idx)
        list.querySelectorAll(".nv-pal-item").forEach(_cbfmda_63)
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
    def _cbfmda_64():
        idx = 0
        paint()
    input.addEventListener("input", _cbfmda_64)
    def _cbfmda_65(e):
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
    input.addEventListener("keydown", _cbfmda_65)
    def _cbfmda_66(e):
        if e.target == back:
            closePalette()
    back.addEventListener("mousedown", _cbfmda_66)
    paint()
    def _cbfmda_67():
        input.focus()
    setTimeout(_cbfmda_67, 0)
# ---------- the floating capsule over the viewport ----------
def capBtn(icon, title, run, onf, needSel):
    b = el("button", "nv-t nv-ic-btn", ic(icon))
    b.type = "button"
    b.title = title
    def _cbfmda_68(e):
        e.stopPropagation()
        try:
            run()
        except Exception as err:
            console.error(err)
        sync()
    b.addEventListener("click", _cbfmda_68)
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
    def _cbfmda_69():
        click("[data-tool=\"translate\"]")
    def _cbfmda_70():
        return pressed("[data-tool=\"translate\"]")
    in_.appendChild(capBtn("move", "Move (G)", _cbfmda_69, _cbfmda_70))
    def _cbfmda_71():
        click("[data-tool=\"rotate\"]")
    def _cbfmda_72():
        return pressed("[data-tool=\"rotate\"]")
    in_.appendChild(capBtn("rotate", "Rotate (R)", _cbfmda_71, _cbfmda_72))
    def _cbfmda_73():
        click("[data-tool=\"scale\"]")
    def _cbfmda_74():
        return pressed("[data-tool=\"scale\"]")
    in_.appendChild(capBtn("scale", "Scale (Shift+S)", _cbfmda_73, _cbfmda_74))
    in_.appendChild(el("span", "nv-csep"))
    def _cbfmda_75():
        click("[data-space=\"world\"]")
    def _cbfmda_76():
        return pressed("[data-space=\"world\"]")
    in_.appendChild(capBtn("globe", "Global axes", _cbfmda_75, _cbfmda_76))
    def _cbfmda_77():
        click("[data-space=\"local\"]")
    def _cbfmda_78():
        return pressed("[data-space=\"local\"]")
    in_.appendChild(capBtn("object", "Local axes", _cbfmda_77, _cbfmda_78))
    def _cbfmda_79():
        click("#zr-snap")
    def _cbfmda_80():
        return pressed("#zr-snap")
    in_.appendChild(capBtn("magnet", "Snap", _cbfmda_79, _cbfmda_80))
    in_.appendChild(el("span", "nv-csep"))
    def _cbfmda_81():
        Z().duplicate()
    in_.appendChild(capBtn("duplicate", "Duplicate (Shift+D)", _cbfmda_81, None, True))
    def _cbfmda_82():
        s = st()
        Z().frameObjects(s.selected)
    in_.appendChild(capBtn("focus", "Frame selected (F)", _cbfmda_82, None, True))
    def _cbfmda_83():
        hideSelected()
    in_.appendChild(capBtn("eye", "Hide (H)", _cbfmda_83, None, True))
    def _cbfmda_84():
        Z().del()
    in_.appendChild(capBtn("trash", "Delete (X)", _cbfmda_84, None, True))
    in_.appendChild(el("span", "nv-csep"))
    def _cbfmda_85(s, i):
        def _cbfmda_86():
            click(("[data-shade=\"" + s) + "\"]")
        def _cbfmda_87():
            return pressed(("[data-shade=\"" + s) + "\"]")
        in_.appendChild(capBtn(["wire", "solid", "material", "sun"][i], ["Wireframe (Z)", "Solid", "Material Preview", "Rendered"][i], _cbfmda_86, _cbfmda_87))
    ["wire", "solid", "material", "rendered"].forEach(_cbfmda_85)
    return c
# the editor hides objects through its Object menu
def hideSelected():
    def _cbfmda_88(x):
        return x.label == "Hide"
    r = rows("object").filter(_cbfmda_88)[0]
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
    def _cbfmda_89(g):
        const b = el("button", "nv-d", ((ic(g.icon) + "<span>") + esc(g.name)) + "</span>")
        b.type = "button"
        b.title = g.title
        b.dataset.g = g.id
        def _cbfmda_90(e):
            e.stopPropagation()
            togglePanelFor(g.id)
        b.addEventListener("click", _cbfmda_90)
        main.appendChild(b)
    GROUPS.forEach(_cbfmda_89)
    props = el("button", "nv-d", ic("panelRight") + "<span>Props</span>")
    props.type = "button"
    props.title = "Show or hide the properties panel (N)"
    props.dataset.g = "props"
    def _cbfmda_91(e):
        e.stopPropagation()
        closePanel()
        Z().togglePanel("right")
        refit()
        sync()
    props.addEventListener("click", _cbfmda_91)
    main.appendChild(props)
    dock.appendChild(main)
    end = el("div", "nv-dock-end")
    file = el("button", "nv-d", ic("folder") + "<span>File</span>")
    file.type = "button"
    file.title = "New, open, save, import and export"
    def _cbfmda_92(e):
        e.stopPropagation()
        openPop(file, fileItems(), {"side": "right"})
    file.addEventListener("click", _cbfmda_92)
    theme = el("button", "nv-d", ic("moon") + "<span>Theme</span>")
    theme.type = "button"
    theme.title = "Light or dark Nova"
    theme.addEventListener("click", toggleDark)
    nodes.theme = theme
    more = el("button", "nv-d nv-grey", ic("gear") + "<span>More</span>")
    more.type = "button"
    more.title = "Layout, shortcuts and about"
    def _cbfmda_93(e):
        e.stopPropagation()
        openPop(more, moreItems(), {"side": "right"})
    more.addEventListener("click", _cbfmda_93)
    end.appendChild(file)
    end.appendChild(theme)
    end.appendChild(more)
    dock.appendChild(end)
    app.appendChild(dock)
    # top bar
    bar = el("header", "nv nv-bar")
    bar.id = "nv-bar"
    left = el("div", "nv-bar-l", ("<b class=\"nv-title\">Zonerider</b><span class=\"nv-saved\">" + ic("check")) + "Saved</span>")
    nodes.saved = left.querySelector(".nv-saved")
    search = el("button", "nv-search", ((ic("search") + "<span>Jump to anything</span><kbd>") + ("⌘K" if regex("Mac", "").test(navigator.platform) else "Ctrl K")) + "</kbd>")
    search.type = "button"
    search.addEventListener("click", openPalette)
    right = el("div", "nv-bar-r")
    def _cbfmda_94(icon, title, run, label):
        const b = el("button", "nv-t nv-barbtn" + (" nv-withlab" if label else ""), ic(icon) + ((("<span>" + esc(label)) + "</span>") if label else ""))
        b.type = "button"
        b.title = title
        def _cbfmda_95(e):
            e.stopPropagation()
            run(b)
            sync()
        b.addEventListener("click", _cbfmda_95)
        return b
    bb = _cbfmda_94
    def _cbfmda_96():
        Z().undo()
    right.appendChild(bb("undo", "Undo (Ctrl+Z)", _cbfmda_96))
    def _cbfmda_97():
        Z().redo()
    right.appendChild(bb("redo", "Redo (Ctrl+Shift+Z)", _cbfmda_97))
    def _cbfmda_98():
        def _cbfmda_99(x):
            return x.label == "Open…"
        r = rows("file").filter(_cbfmda_99)[0]
        if r:
            r.run()
    right.appendChild(bb("folder", "Open a scene or import a model", _cbfmda_98))
    def _cbfmda_100(b):
        openPop(b, exportItems())
    right.appendChild(bb("export", "Export", _cbfmda_100, "Export"))
    def _cbfmda_101():
        if window.RadiiCollab:
            window.RadiiCollab.toggle("people")
    share = bb("share", "Share and collaborate", _cbfmda_101, "Share")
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
    if top and (not top.querySelector(".zr-nova-btn")):
        const b = el("button", "zr-toggle zr-nova-btn", "Nova layout")
        b.type = "button"
        b.title = "Switch to the Nova layout"
        def _cbfmda_102():
            setLayout("nova")
        b.addEventListener("click", _cbfmda_102)
        const sp = top.querySelector(".zr-spacer")
        top.insertBefore(b, sp.nextSibling if sp else None)
    # status mirrors the editor's own status line
    src = $("zr-status")
    if src and window.MutationObserver:
        def _cbfmda_103():
            pill.innerHTML = src.innerHTML
        const mirror = _cbfmda_103
        statusObs = new MutationObserver(mirror)
        statusObs.observe(src, {"childList": True, "subtree": True, "characterData": True})
        mirror()
    def _cbfmda_104(e):
        if not on:
            return
        if ((popEl and (not e.target.closest(".nv-pop"))) and (not e.target.closest(".nv-d"))) and (not e.target.closest(".nv-barbtn")):
            closePop()
        if (nodes.panel and (not nodes.panel.hidden)) and (not e.target.closest(".nv")):
            closePanel()
    document.addEventListener("mousedown", _cbfmda_104)
    def _cbfmda_105(e):
        if not on:
            return
        if (e.metaKey or e.ctrlKey) and ((e.key == "k") or (e.key == "K")):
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
    document.addEventListener("keydown", _cbfmda_105, True)
def dockSync():
    if not nodes.dock:
        return
    def _cbfmda_106(b):
        g = b.dataset.g
        onNow = False
        if g == "props":
            onNow = not $("zr-app").classList.contains("zr-no-right")
        elif g:
            onNow = panelId == g
        b.classList.toggle("on", onNow)
    nodes.dock.querySelectorAll(".nv-d").forEach(_cbfmda_106)
    if nodes.theme:
        nodes.theme.innerHTML = ((ic("sun" if dark else "moon") + "<span>") + ("Light" if dark else "Dark")) + "</span>"
# keep every highlight and the capsule's contents right
def sync():
    if not on:
        return
    def _cbfmda_107(b):
        if b._on:
            b.classList.toggle("on", not (not b._on()))
    document.querySelectorAll(".nv-t").forEach(_cbfmda_107)
    s = st()
    if s:
        const n = s.selected.length if s.selected else 0
        def _cbfmda_108(b):
            if b._needSel:
                b.disabled = not n
        document.querySelectorAll(".nv-capsule .nv-t").forEach(_cbfmda_108)
        if nodes.sel:
            const a = s.active
            nodes.sel.querySelector("b").textContent = ((a.name if a else "Selection") + ((" +" + (n - 1)) if (n > 1) else "")) if n else "Nothing selected"
            nodes.sel.classList.toggle("none", not n)
    dockSync()
# the little Saved chip blips whenever the editor stores the scene
lastSave = ""
def watchSave():
    v = ""
    try:
        v = (String((localStorage.getItem("zonerider_scene") or "").length) + ":") + (localStorage.getItem("zonerider_scene") or "").slice(-40)
    except Exception as e:
        pass
    if nodes.saved and (v != lastSave):
        lastSave = v
        nodes.saved.classList.remove("blip")
        js(r"""void nodes.saved.offsetWidth;""")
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
    if (not z) or (not z.menus):
        return
    on = True
    try:
        const d = localStorage.getItem(DARK_KEY)
        dark = True if (d is null) else (d == "1")
    except Exception as e:
        dark = True
    build()
    document.body.classList.add("zr-nova", "nv-on")
    document.body.classList.toggle("nv-dark", dark)
    def _cbfmda_109(n):
        n.hidden = True if (n == nodes.panel) else False
    document.querySelectorAll(".nv").forEach(_cbfmda_109)
    def _cbfmda_110():
        sync()
        watchSave()
    timer = setInterval(_cbfmda_110, 350)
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
    def _cbfmda_111(n):
        n.hidden = True
    document.querySelectorAll(".nv").forEach(_cbfmda_111)
    refit()
def apply():
    if want() and wide():
        enter()
    else:
        leave()
def init():
    # the classic top bar always carries the Nova button (even when Nova is off)
    def _cbfmda_112():
        if (not Z()) or (not Z().menus):
            return
        clearInterval(t0)
        if not built:
            # build lazily, but always add the switch button to the classic bar
            const top = document.querySelector(".zr-top")
            if top and (not top.querySelector(".zr-nova-btn")):
                const b = el("button", "zr-toggle zr-nova-btn", "Nova layout")
                b.type = "button"
                b.title = "Switch to the Nova layout"
                def _cbfmda_113():
                    setLayout("nova")
                b.addEventListener("click", _cbfmda_113)
                const sp = top.querySelector(".zr-spacer")
                top.insertBefore(b, sp)
        apply()
    t0 = setInterval(_cbfmda_112, 60)
    def _cbfmda_114():
        apply()
    window.addEventListener("resize", _cbfmda_114)
    def _cbfmda_115(e):
        if e.key == LAYOUT_KEY:
            apply()
    window.addEventListener("storage", _cbfmda_115)
def _cbfmda_116():
    return on
window.ZonerNova = {"on": _cbfmda_116, "set": setLayout, "palette": openPalette}
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", init)
else:
    init()
