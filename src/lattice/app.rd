# radix: js wrap
# Lattice: the editor. The maths lives in engine.js.
js("'use strict'")
E = window.LatticeEngine
$ = lambda s, r=document: r.querySelector(s)
NS = "http://www.w3.org/2000/svg"
KEY = "lattice-diagram"
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
@arrow
def _cbkt16_1(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    setTimeout(lambda: t.remove(), 2400)
toast = _cbkt16_1
svg = $("#svg")
world = $("#world")
gEdges = $("#edges")
gNodes = $("#nodes")
gOver = $("#over")
D = {"nodes": [], "edges": []}
view = {"x": 60, "y": 60, "k": 1}
tool = "select"
sel = None
selKind = None
hist = []
fut = []
drag = None
snap = True
GRID = 20
snapv = lambda v: (Math.round(v / GRID) * GRID) if snap else v
@arrow
def _cbkt16_2():
    cs = getComputedStyle(document.documentElement)
    return {"ink": cs.getPropertyValue("--ink").trim() or "#222", "fill": cs.getPropertyValue("--sunk").trim() or "#fff", "line": cs.getPropertyValue("--mute").trim() or "#666"}
theme = _cbkt16_2
exportTheme = {"ink": "#1a1a1a", "fill": "#ffffff", "line": "#444444"}
# ---------- saving and history ----------
COLORS = ["", "#ffd6d6", "#ffe8c7", "#fff4a8", "#d8f5c9", "#c9f3ef", "#cfe3ff", "#e5d6ff", "#ffd3ec", "#dfe5ea"]
def persist():
    try:
        localStorage.setItem(KEY, JSON.stringify({"name": $("#name").value, "d": D}))
    except Exception as e:
        # full
        pass
def commit():
    hist.push(JSON.stringify(D))
    if hist.length > 100:
        hist.shift()
    fut = []
    persist()
def undo():
    if hist.length < 2:
        return
    fut.push(hist.pop())
    D = JSON.parse(hist[hist.length - 1])
    sel = None
    draw()
    persist()
def redo():
    if not fut.length:
        return
    s = fut.pop()
    hist.push(s)
    D = JSON.parse(s)
    sel = None
    draw()
    persist()
try:
    const st = JSON.parse(localStorage.getItem(KEY) or "null")
    if st and st.d:
        D = st.d
        $("#name").value = st.name or ""
except Exception as e:
    # new
    pass
if not D.nodes.length:
    D = E.fromText("Idea -> {Works?}\n{Works?} -> Ship it: yes\n{Works?} -> Rethink: no\nRethink -> Idea")
hist.push(JSON.stringify(D))
# ---------- drawing ----------
@arrow
def _cbkt16_3(tag, attrs, html):
    const e = document.createElementNS(NS, tag)
    forin k in attrs or {}:
        e.setAttribute(k, attrs[k])
    if html != None:
        e.innerHTML = html
    return e
mk = _cbkt16_3
idx = lambda: Object.fromEntries(D.nodes.map(lambda n: [n.id, n]))
def draw():
    th = theme()
    ix = idx()
    gEdges.innerHTML = ""
    gNodes.innerHTML = ""
    gOver.innerHTML = ""
    world.setAttribute("transform", ((((("translate(" + view.x) + " ") + view.y) + ") scale(") + view.k) + ")")
    $("#zv").textContent = Math.round(view.k * 100) + "%"
    $("#gridrect").setAttribute("transform", "")
    $("#grid").setAttribute("patternTransform", ((((("translate(" + view.x) + " ") + view.y) + ") scale(") + view.k) + ")")
    @arrow
    def _cbkt16_4(e):
        a = ix[e.from]
        b = ix[e.to]
        if (not a) or (not b):
            return
        r = E.route(a, b, e.route)
        g = mk("g", {"class": "edge" + (" sel" if ((selKind == "edge") and (sel == e.id)) else ""), "data-id": e.id})
        g.append(mk("path", {"d": r.d, "fill": "none", "stroke": th.line, "stroke-width": 2}))
        if e.arrow:
            g.append(mk("polygon", {"points": E.arrowHead(r.pts).map(lambda p: (p.x + ",") + p.y).join(" "), "fill": th.line}))
        g.append(mk("path", {"d": r.d, "class": "hit"}))
        if e.text:
            const t = mk("text", {"x": r.label.x, "y": r.label.y - 6, "text-anchor": "middle", "fill": th.ink, "font-size": 13})
            t.textContent = e.text
            const bg = mk("rect", {"x": (r.label.x - (e.text.length * 3.6)) - 3, "y": r.label.y - 20, "width": (e.text.length * 7.2) + 6, "height": 18, "fill": getComputedStyle(document.documentElement).getPropertyValue("--paper"), "opacity": 0.85})
            g.append(bg, t)
        if (selKind == "edge") and (sel == e.id):
            g.firstChild.setAttribute("stroke", getComputedStyle(document.documentElement).getPropertyValue("--hi"))
        gEdges.append(g)
    D.edges.forEach(_cbkt16_4)
    @arrow
    def _cbkt16_5(n):
        g = mk("g", {"class": "node" + (" sel" if ((selKind == "node") and (sel == n.id)) else ""), "data-id": n.id})
        g.innerHTML = E.shape(n, th)
        @arrow
        def _cbkt16_6(t, i, a):
            x = mk("text", {"x": n.x + (n.w / 2), "y": ((n.y + (n.h / 2)) + ((i - ((a.length - 1) / 2)) * 17)) + 5, "text-anchor": "middle", "fill": "#222" if (n.kind == "note") else th.ink, "font-size": 14})
            x.textContent = t
            g.append(x)
        String(n.text).split("\n").forEach(_cbkt16_6)
        first = g.firstElementChild
        if (first and (selKind == "node")) and (sel == n.id):
            first.setAttribute("stroke", getComputedStyle(document.documentElement).getPropertyValue("--hi"))
            first.setAttribute("stroke-width", 3)
        gNodes.append(g)
    D.nodes.forEach(_cbkt16_5)
    if selKind == "node":
        const n = ix[sel]
        if n:
            const hi = lambda c, x, y, cls, extra: gOver.append(mk("circle", Object.assign({"cx": x, "cy": y, "r": 6, "class": cls, "data-h": c}, extra or {})))
            [["nw", n.x, n.y], ["ne", n.x + n.w, n.y], ["sw", n.x, n.y + n.h], ["se", n.x + n.w, n.y + n.h]].forEach(lambda h: hi(h[0], h[1], h[2], "handle"))
            [["t", n.x + (n.w / 2), n.y - 16], ["b", n.x + (n.w / 2), (n.y + n.h) + 16], ["l", n.x - 16, n.y + (n.h / 2)], ["r", (n.x + n.w) + 16, n.y + (n.h / 2)]].forEach(lambda h: hi("dot", h[1], h[2], "dot", {"data-from": n.id}))
    side()
# ---------- tools column ----------
ICON = {"select": "<path d=\"M8 4l14 8-6 2-3 6z\" fill=\"currentColor\"/>", "pan": "<path d=\"M6 12V8M10 12V5M14 12V6M18 12V9M6 12c0 6 3 8 7 8s6-3 6-8l-3 3\" />", "connect": "<circle cx=\"6\" cy=\"16\" r=\"3\"/><circle cx=\"24\" cy=\"6\" r=\"3\"/><path d=\"M9 14 21 8\"/>", "box": "<rect x=\"3\" y=\"4\" width=\"24\" height=\"14\" rx=\"2\"/>", "round": "<rect x=\"3\" y=\"4\" width=\"24\" height=\"14\" rx=\"7\"/>", "diamond": "<path d=\"M15 2 28 11 15 20 2 11z\"/>", "ellipse": "<ellipse cx=\"15\" cy=\"11\" rx=\"12\" ry=\"8\"/>", "para": "<path d=\"M8 4h20l-6 14H2z\"/>", "cylinder": "<ellipse cx=\"15\" cy=\"5\" rx=\"10\" ry=\"3\"/><path d=\"M5 5v12c0 2 4 3 10 3s10-1 10-3V5\"/>", "note": "<path d=\"M4 3h16l6 6v10H4z\"/>", "text": "<path d=\"M6 5h18M15 5v14\"/>"}
NAMEOF = {"select": "Select", "pan": "Pan", "connect": "Connect", "box": "Box", "round": "Round", "diamond": "Decision", "ellipse": "Oval", "para": "Data", "cylinder": "Store", "note": "Note", "text": "Text"}
$("#tools").innerHTML = Object.keys(ICON).map(lambda k, i: ((((((((("<hr>" if (i == 3) else "") + "<button data-t=\"") + k) + "\" title=\"") + NAMEOF[k]) + "\"><svg viewBox=\"0 0 30 22\">") + ICON[k]) + "</svg>") + NAMEOF[k]) + "</button>").join("")
@arrow
def _cbkt16_7(t):
    tool = t
    document.querySelectorAll("#tools button").forEach(lambda b: b.classList.toggle("on", b.dataset.t == t))
    svg.style.cursor = "grab" if (t == "pan") else ("default" if (t == "select") else "crosshair")
    $("#hint").textContent = "Drag shapes, drag the blue dots to connect, double-click to edit text." if (t == "select") else ("Drag to move around." if (t == "pan") else ("Drag from one shape to another." if (t == "connect") else (("Click the canvas to place a " + NAMEOF[t].toLowerCase()) + ".")))
setTool = _cbkt16_7
@arrow
def _cbkt16_8(e):
    b = e.target.closest("[data-t]")
    if b:
        setTool(b.dataset.t)
$("#tools").addEventListener("click", _cbkt16_8)
setTool("select")
# ---------- the side panel ----------
def side():
    n = idx()[sel] if (selKind == "node") else None
    ed = D.edges.find(lambda x: x.id == sel) if (selKind == "edge") else None
    h = ""
    if n:
        h += ((("<div><h4>Shape</h4><div class=\"sw\">" + COLORS.map(lambda c: ((((((("<button data-c=\"" + c) + "\" class=\"") + ("on" if (n.color == c) else "")) + "\" style=\"background:") + (c or "var(--paper)")) + "\" title=\"") + (c or "Default")) + "\"></button>").join("")) + "</div></div><div><h4>Kind</h4><select data-k=\"kind\">") + Object.keys(E.SIZE).map(lambda k: ((((("<option value=\"" + k) + "\"") + (" selected" if (k == n.kind) else "")) + ">") + NAMEOF[k]) + "</option>").join("")) + "</select></div><div class=\"row\"><button class=\"b\" data-a=\"dup\">Duplicate</button> <button class=\"b\" data-a=\"del\">Delete</button></div>"
    if ed:
        h += ((((((("<div><h4>Line</h4><select data-k=\"route\"><option value=\"ortho\"" + (" selected" if (ed.route == "ortho") else "")) + ">Right angles</option><option value=\"straight\"") + (" selected" if (ed.route == "straight") else "")) + ">Straight</option><option value=\"curve\"") + (" selected" if (ed.route == "curve") else "")) + ">Curved</option></select></div><div><label><input type=\"checkbox\" data-k=\"arrow\"") + (" checked" if ed.arrow else "")) + "> Arrow head</label></div><div class=\"row\"><button class=\"b\" data-a=\"flip\">Reverse</button> <button class=\"b\" data-a=\"del\">Delete</button></div>"
    h += ("<div><h4>Diagram from text</h4><textarea id=\"dsl\" spellcheck=\"false\" placeholder=\"Start -> Check -> {OK?}\n{OK?} -> Done: yes\n{OK?} -> Fix: no\"></textarea><div class=\"row\"><button class=\"b go\" data-a=\"dslnew\">Replace</button> <button class=\"b\" data-a=\"dsladd\">Add</button></div><p class=\"mute\">(Round) [Box] {Decision?} ((Oval)) &lt;Note&gt; [(Store)] /Data/ and -> arrows, -- plain lines, \": label\" after a line.</p></div><div><h4>Arrange</h4><div class=\"row\"><button class=\"b\" data-a=\"lay-down\">Tidy top to bottom</button> <button class=\"b\" data-a=\"lay-right\">Tidy left to right</button></div><label><input type=\"checkbox\" id=\"snap\"" + (" checked" if snap else "")) + "> Snap to grid</label></div>"
    keep = $("#dsl").value if $("#dsl") else ""
    $("#side").innerHTML = h
    if $("#dsl"):
        $("#dsl").value = keep
@arrow
def _cbkt16_9(e):
    c = e.target.closest("[data-c]")
    if c and (selKind == "node"):
        idx()[sel].color = c.dataset.c
        commit()
        draw()
        return
    a = e.target.closest("[data-a]")
    if not a:
        return
    x = a.dataset.a
    if x == "del":
        delSel()
    elif (x == "dup") and (selKind == "node"):
        const n = idx()[sel]
        const cp = E.node(Object.assign({}, n, {"id": undefined, "x": n.x + 30, "y": n.y + 30}))
        D.nodes.push(cp)
        sel = cp.id
        commit()
        draw()
    elif (x == "flip") and (selKind == "edge"):
        const ed = D.edges.find(lambda q: q.id == sel)
        ed.from, ed.to = [ed.to, ed.from]
        commit()
        draw()
    elif (x == "dslnew") or (x == "dsladd"):
        const t = $("#dsl").value
        if not t.trim():
            return toast("Write a few lines first")
        const nd = E.fromText(t)
        if x == "dslnew":
            D = nd
        else:
            const ox = Math.max(0, *D.nodes.map(lambda n: n.x + n.w)) + 80
            @arrow
            def _cbkt16_10(n):
                n.x += ox
            nd.nodes.forEach(_cbkt16_10)
            D.nodes.push(*nd.nodes)
            D.edges.push(*nd.edges)
        sel = None
        commit()
        draw()
        fit()
    elif (x == "lay-down") or (x == "lay-right"):
        E.layout(D, "down" if (x == "lay-down") else "right")
        commit()
        draw()
        fit()
$("#side").addEventListener("click", _cbkt16_9)
@arrow
def _cbkt16_11(e):
    k = e.target.dataset.k
    if e.target.id == "snap":
        snap = e.target.checked
        return
    if not k:
        return
    if (selKind == "node") and (k == "kind"):
        const n = idx()[sel]
        n.kind = e.target.value
        const s = E.SIZE[n.kind]
        n.w = s[0]
        n.h = s[1]
    elif selKind == "edge":
        const ed = D.edges.find(lambda q: q.id == sel)
        if k == "arrow":
            ed.arrow = e.target.checked
        else:
            ed[k] = e.target.value
    commit()
    draw()
$("#side").addEventListener("change", _cbkt16_11)
def delSel():
    if not sel:
        return
    if selKind == "node":
        D.nodes = D.nodes.filter(lambda n: n.id != sel)
        D.edges = D.edges.filter(lambda e: (e.from != sel) and (e.to != sel))
    else:
        D.edges = D.edges.filter(lambda e: e.id != sel)
    sel = None
    commit()
    draw()
# ---------- pointer work ----------
@arrow
def _cbkt16_12(ev):
    r = svg.getBoundingClientRect()
    return {"x": ((ev.clientX - r.left) - view.x) / view.k, "y": ((ev.clientY - r.top) - view.y) / view.k}
pt = _cbkt16_12
@arrow
def _cbkt16_13(p, skip):
    cfor let i = D.nodes.length - 1; i >= 0; i -= 1:
        const n = D.nodes[i]
        if ((((n.id != skip) and (p.x >= n.x)) and (p.x <= (n.x + n.w))) and (p.y >= n.y)) and (p.y <= (n.y + n.h)):
            return n
    return None
nodeAt = _cbkt16_13
@arrow
def _cbkt16_14(ev):
    ev.preventDefault()
    if not $("#edit").hidden:
        $("#edit").blur()
    svg.setPointerCapture(ev.pointerId)
    p = pt(ev)
    tg = ev.target
    if ((tool == "pan") or (ev.button == 1)) or ev.spaceKey:
        drag = {"k": "pan", "sx": ev.clientX, "sy": ev.clientY, "vx": view.x, "vy": view.y}
        return
    hd = tg.closest and tg.closest("[data-h]")
    if hd and (selKind == "node"):
        const n = idx()[sel]
        if hd.dataset.h == "dot":
            drag = {"k": "link", "from": n.id, "p": p}
        else:
            drag = {"k": "resize", "n": n, "c": hd.dataset.h, "o": {"x": n.x, "y": n.y, "w": n.w, "h": n.h}}
        return
    ng = tg.closest and tg.closest(".node")
    eg = tg.closest and tg.closest(".edge")
    if tool == "connect":
        const n = nodeAt(p)
        if n:
            drag = {"k": "link", "from": n.id, "p": p}
        return
    if tool != "select":
        const n = E.node({"kind": tool, "x": snapv(p.x - (E.SIZE[tool][0] / 2)), "y": snapv(p.y - (E.SIZE[tool][1] / 2)), "text": "Text" if (tool == "text") else ""})
        D.nodes.push(n)
        sel = n.id
        selKind = "node"
        commit()
        setTool("select")
        draw()
        startEdit(n)
        return
    if ng:
        sel = ng.dataset.id
        selKind = "node"
        const n = idx()[sel]
        drag = {"k": "move", "n": n, "ox": p.x - n.x, "oy": p.y - n.y, "moved": False}
        draw()
        return
    if eg:
        sel = eg.dataset.id
        selKind = "edge"
        draw()
        return
    sel = None
    selKind = None
    draw()
    drag = {"k": "pan", "sx": ev.clientX, "sy": ev.clientY, "vx": view.x, "vy": view.y}
svg.addEventListener("pointerdown", _cbkt16_14)
@arrow
def _cbkt16_15(ev):
    if not drag:
        return
    p = pt(ev)
    if drag.k == "pan":
        view.x = (drag.vx + ev.clientX) - drag.sx
        view.y = (drag.vy + ev.clientY) - drag.sy
        draw()
    elif drag.k == "move":
        drag.n.x = snapv(p.x - drag.ox)
        drag.n.y = snapv(p.y - drag.oy)
        drag.moved = True
        draw()
    elif drag.k == "resize":
        const o = drag.o
        const n = drag.n
        const c = drag.c
        let x = o.x
        let y = o.y
        let w = o.w
        let h = o.h
        if c.includes("e"):
            w = Math.max(40, snapv(p.x) - o.x)
        if c.includes("s"):
            h = Math.max(24, snapv(p.y) - o.y)
        if c.includes("w"):
            const nx = Math.min(snapv(p.x), (o.x + o.w) - 40)
            w = (o.x + o.w) - nx
            x = nx
        if c.includes("n"):
            const ny = Math.min(snapv(p.y), (o.y + o.h) - 24)
            h = (o.y + o.h) - ny
            y = ny
        Object.assign(n, {"x": x, "y": y, "w": w, "h": h})
        draw()
    elif drag.k == "link":
        draw()
        const a = idx()[drag.from]
        const c = E.center(a)
        const t = nodeAt(p, drag.from)
        gOver.append(mk("line", {"x1": c.x, "y1": c.y, "x2": p.x, "y2": p.y, "stroke": getComputedStyle(document.documentElement).getPropertyValue("--hi"), "stroke-width": 2, "stroke-dasharray": "6 4"}))
        if t:
            gOver.append(mk("rect", {"x": t.x - 4, "y": t.y - 4, "width": t.w + 8, "height": t.h + 8, "fill": "none", "stroke": getComputedStyle(document.documentElement).getPropertyValue("--hi"), "stroke-width": 2, "rx": 8}))
svg.addEventListener("pointermove", _cbkt16_15)
@arrow
def _cbkt16_16(ev):
    if not drag:
        return
    p = pt(ev)
    d = drag
    drag = None
    if (d.k == "move") and d.moved:
        commit()
    elif d.k == "resize":
        commit()
    elif d.k == "link":
        const t = nodeAt(p, d.from)
        if t:
            D.edges.push(E.edge({"from": d.from, "to": t.id}))
            commit()
        elif Math.hypot(p.x - d.p.x, p.y - d.p.y) > 30:
            const a = idx()[d.from]
            const n = E.node({"kind": "box" if (a.kind == "text") else a.kind, "x": snapv(p.x - (a.w / 2)), "y": snapv(p.y - (a.h / 2)), "text": ""})
            D.nodes.push(n)
            D.edges.push(E.edge({"from": d.from, "to": n.id}))
            sel = n.id
            selKind = "node"
            commit()
            draw()
            startEdit(n)
            return
        draw()
svg.addEventListener("pointerup", _cbkt16_16)
@arrow
def _cbkt16_17(ev):
    ng = ev.target.closest(".node")
    eg = ev.target.closest(".edge")
    if ng:
        startEdit(idx()[ng.dataset.id])
    elif eg:
        startEdit(D.edges.find(lambda e: e.id == eg.dataset.id), True)
    else:
        const n = E.node({"kind": "box", "x": snapv(pt(ev).x - 70), "y": snapv(pt(ev).y - 30)})
        D.nodes.push(n)
        sel = n.id
        selKind = "node"
        commit()
        draw()
        startEdit(n)
svg.addEventListener("dblclick", _cbkt16_17)
@arrow
def _cbkt16_18(ev):
    ev.preventDefault()
    if (ev.ctrlKey or ev.metaKey) or (Math.abs(ev.deltaY) > 40):
        const r = svg.getBoundingClientRect()
        const mx = ev.clientX - r.left
        const my = ev.clientY - r.top
        const k0 = view.k
        const k1 = Math.min(3, Math.max(0.2, k0 * Math.exp((-ev.deltaY) * 0.0015)))
        view.x = mx - ((mx - view.x) * (k1 / k0))
        view.y = my - ((my - view.y) * (k1 / k0))
        view.k = k1
    else:
        view.x -= ev.deltaX
        view.y -= ev.deltaY
    draw()
svg.addEventListener("wheel", _cbkt16_18, {"passive": False})
def fit():
    if not D.nodes.length:
        return
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    @arrow
    def _cbkt16_19(n):
        x0 = Math.min(x0, n.x)
        y0 = Math.min(y0, n.y)
        x1 = Math.max(x1, n.x + n.w)
        y1 = Math.max(y1, n.y + n.h)
    D.nodes.forEach(_cbkt16_19)
    r = svg.getBoundingClientRect()
    k = Math.min(1.5, Math.max(0.2, Math.min((r.width - 100) / (x1 - x0), (r.height - 100) / (y1 - y0))))
    view.k = k
    view.x = ((r.width - ((x1 - x0) * k)) / 2) - (x0 * k)
    view.y = ((r.height - ((y1 - y0) * k)) / 2) - (y0 * k)
    draw()
@arrow
def _cbkt16_20():
    view.k = Math.min(3, view.k * 1.2)
    draw()
$("#zin").onclick = _cbkt16_20
@arrow
def _cbkt16_21():
    view.k = Math.max(0.2, view.k / 1.2)
    draw()
$("#zout").onclick = _cbkt16_21
$("#fit").onclick = fit
# ---------- editing text on the canvas ----------
edit = $("#edit")
def startEdit(o, isEdge):
    ix = idx()
    let cx
    let cy
    if isEdge:
        const r = E.route(ix[o.from], ix[o.to], o.route)
        cx = r.label.x
        cy = r.label.y
    else:
        cx = o.x + (o.w / 2)
        cy = o.y + (o.h / 2)
    const r = svg.getBoundingClientRect()
    edit.hidden = False
    edit.style.left = Math.max(8, ((r.left + view.x) + (cx * view.k)) - 90) + "px"
    edit.style.top = (((r.top + view.y) + (cy * view.k)) - 16) + "px"
    edit.style.width = "180px"
    edit.value = o.text or ""
    edit.focus()
    edit.select()
    @arrow
    def _cbkt16_22(ok):
        edit.removeEventListener("keydown", kd)
        edit.removeEventListener("blur", bl)
        edit.hidden = True
        if ok:
            o.text = edit.value
            commit()
        draw()
    @arrow
    def _cbkt16_23(e):
        if e.key == "Enter":
            done(True)
        elif e.key == "Escape":
            done(False)
    done = _cbkt16_22
    kd = _cbkt16_23
    bl = lambda: done(True)
    edit.addEventListener("keydown", kd)
    edit.addEventListener("blur", bl)
# ---------- keys ----------
@arrow
def _cbkt16_24(e):
    if e.target.matches("input, textarea, select"):
        return
    mod = e.metaKey or e.ctrlKey
    if mod and (e.key.toLowerCase() == "z"):
        e.preventDefault()
        redo() if e.shiftKey else undo()
    elif mod and (e.key.toLowerCase() == "y"):
        e.preventDefault()
        redo()
    elif ((e.key == "Delete") or (e.key == "Backspace")) and sel:
        e.preventDefault()
        delSel()
    elif (mod and (e.key.toLowerCase() == "d")) and (selKind == "node"):
        e.preventDefault()
        const n = idx()[sel]
        const cp = E.node(Object.assign({}, n, {"id": undefined, "x": n.x + 30, "y": n.y + 30}))
        D.nodes.push(cp)
        sel = cp.id
        commit()
        draw()
    elif (selKind == "node") and regex("^Arrow", "").test(e.key):
        e.preventDefault()
        const n = idx()[sel]
        const s = GRID if e.shiftKey else 5
        if e.key == "ArrowLeft":
            n.x -= s
        if e.key == "ArrowRight":
            n.x += s
        if e.key == "ArrowUp":
            n.y -= s
        if e.key == "ArrowDown":
            n.y += s
        commit()
        draw()
    elif not mod:
        const k = {"v": "select", "h": "pan", "c": "connect", "b": "box", "r": "round", "d": "diamond", "o": "ellipse", "n": "note", "t": "text"}[e.key.toLowerCase()]
        if k:
            setTool(k)
document.addEventListener("keydown", _cbkt16_24)
# ---------- files ----------
$("#undo").onclick = undo
$("#redo").onclick = redo
$("#name").addEventListener("input", persist)
@arrow
def _cbkt16_25(name, data, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([data], {"type": type}))
    a.download = name
    document.body.append(a)
    a.click()
    @arrow
    def _cbkt16_26():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbkt16_26, 400)
dl = _cbkt16_25
base = lambda: $("#name").value.trim().replace(regex("[^\\w\\- ]+", "g"), "").replace(regex("\\s+", "g"), "-") or "diagram"
@arrow
def _cbkt16_27(ev):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = ev.currentTarget.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    js(r"""[['SVG picture', () => dl(base() + '.svg', E.toSVG(D, exportTheme), 'image/svg+xml')], ['PNG picture', pngOut], ['Diagram file (.json)', () => dl(base() + '.lattice.json', JSON.stringify({ lattice: 1, name: $('#name').value, d: D }), 'application/json')], ['Text version', () => { const ix = idx(); dl(base() + '.txt', D.edges.map((e) => ix[e.from].text + (e.arrow ? ' -> ' : ' -- ') + ix[e.to].text + (e.text ? ': ' + e.text : '')).join('\n'), 'text/plain'); }]].forEach(([l, f]) => { const b = document.createElement('button'); b.textContent = l; b.onclick = () => { p.remove(); f(); }; p.append(b); });""")
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
$("#export").onclick = _cbkt16_27
def pngOut():
    s = E.toSVG(D, exportTheme)
    img = new Image()
    vb = regex("viewBox=\"([^\"]+)\"", "").exec(s)[1].split(" ").map(Number)
    @arrow
    def _cbkt16_29():
        c = document.createElement("canvas")
        k = 2
        c.width = vb[2] * k
        c.height = vb[3] * k
        g = c.getContext("2d")
        g.fillStyle = "#fff"
        g.fillRect(0, 0, c.width, c.height)
        g.drawImage(img, 0, 0, c.width, c.height)
        c.toBlob(lambda b: dl(base() + ".png", b, "image/png"))
    img.onload = _cbkt16_29
    img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(s.replace("<svg ", ((("<svg width=\"" + vb[2]) + "\" height=\"") + vb[3]) + "\" "))
@arrow
def _cbkt16_30():
    i = document.createElement("input")
    i.type = "file"
    i.accept = ".json,.txt"
    @arrow
    def _cbkt16_31():
        f = i.files[0]
        if not f:
            return
        r = new FileReader()
        @arrow
        def _cbkt16_32():
            try:
                const t = String(r.result)
                if t.trim()[0] == "{":
                    const j = JSON.parse(t)
                    if (not j.d) or (not Array.isArray(j.d.nodes)):
                        raise new Error("not a Lattice file")
                    D = j.d
                    $("#name").value = j.name or ""
                else:
                    D = E.fromText(t)
                sel = None
                commit()
                draw()
                fit()
                toast("Imported " + f.name)
            except Exception as e:
                toast("Could not read that: " + e.message)
        r.onload = _cbkt16_32
        r.readAsText(f)
    i.onchange = _cbkt16_31
    i.click()
$("#import").onclick = _cbkt16_30
@arrow
def _cbkt16_33():
    if not confirm("Start a new diagram? Export the current one first if you want to keep it."):
        return
    D = {"nodes": [], "edges": []}
    sel = None
    $("#name").value = ""
    commit()
    draw()
$("#newd").onclick = _cbkt16_33
@arrow
def _cbkt16_34(ev):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = ev.currentTarget.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    @arrow
    def _cbkt16_35(x):
        b = document.createElement("button")
        b.textContent = x.n
        @arrow
        def _cbkt16_36():
            window.AppTheme.set(x.id)
            p.remove()
            setTimeout(draw, 50)
        b.onclick = _cbkt16_36
        p.append(b)
    window.AppTheme.list.forEach(_cbkt16_35)
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
$("#themebtn").onclick = _cbkt16_34
addEventListener("resize", draw)
draw()
setTimeout(fit, 50)
window.LatticeApp = {"get": lambda: D, "draw": draw, "fit": fit}
