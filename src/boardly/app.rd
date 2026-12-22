# radix: js wrap
# Boardly: the whiteboard page. Geometry lives in engine.js.
js("'use strict'")
B = window.BoardlyEngine
$ = lambda s, r=document: r.querySelector(s)
NS = "http://www.w3.org/2000/svg"
KEY = "boardly-board"
@arrow
def _cbe2al_1(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    setTimeout(lambda: t.remove(), 2200)
toast = _cbe2al_1
svg = $("#svg")
world = $("#world")
gObjs = $("#objs")
gLive = $("#live")
gSel = $("#selbox")
params = new URLSearchParams(location.search)
EMBED = params.get("embed") == "1"
TOKEN = (location.hash.match(regex("t=([\\w-]+)", "")) or [])[1] or ""
O = []
view = {"x": 0, "y": 0, "k": 1}
tool = "pen"
color = ""
size = 4
sel = []
hist = []
fut = []
drag = None
INK = lambda: getComputedStyle(document.documentElement).getPropertyValue("--ink").trim() or "#222"
COLORS = ["", "#ff4d4d", "#ff9b3d", "#ffd23d", "#3ddc84", "#22c4d8", "#4d8bff", "#a259ff", "#ff6bd6"]
# ---------- saving ----------
@arrow
def _cbe2al_2():
    if EMBED:
        return
    try:
        localStorage.setItem(KEY, JSON.stringify({"name": $("#name").value, "o": O}))
    except Exception as e:
        # full
        pass
persist = _cbe2al_2
@arrow
def _cbe2al_3():
    hist.push(JSON.stringify(O))
    if hist.length > 120:
        hist.shift()
    fut = []
    persist()
commit = _cbe2al_3
@arrow
def _cbe2al_4():
    if hist.length < 2:
        return
    fut.push(hist.pop())
    O = JSON.parse(hist[hist.length - 1])
    sel = []
    draw()
    persist()
undo = _cbe2al_4
@arrow
def _cbe2al_5():
    if not fut.length:
        return
    s = fut.pop()
    hist.push(s)
    O = JSON.parse(s)
    sel = []
    draw()
    persist()
redo = _cbe2al_5
if not EMBED:
    try:
        const st = JSON.parse(localStorage.getItem(KEY) or "null")
        if st and Array.isArray(st.o):
            O = st.o
            $("#name").value = st.name or ""
    except Exception as e:
        # new
        pass
hist.push(JSON.stringify(O))
# ---------- drawing ----------
def draw():
    world.setAttribute("transform", ((((("translate(" + view.x) + " ") + view.y) + ") scale(") + view.k) + ")")
    $("#bg").setAttribute("fill", "url(#dots)")
    $("#dots").setAttribute("patternTransform", ((((("translate(" + view.x) + " ") + view.y) + ") scale(") + view.k) + ")")
    $("#zv").textContent = Math.round(view.k * 100) + "%"
    ink = INK()
    gObjs.innerHTML = O.map(lambda o: ((("<g data-id=\"" + o.id) + "\">") + B.markup(o, ink)) + "</g>").join("")
    @arrow
    def _cbe2al_6(id):
        o = O.find(lambda x: x.id == id)
        if not o:
            return ""
        b = B.bounds(o)
        return ((((((((((((((("<rect x=\"" + (b.x0 - 4)) + "\" y=\"") + (b.y0 - 4)) + "\" width=\"") + ((b.x1 - b.x0) + 8)) + "\" height=\"") + ((b.y1 - b.y0) + 8)) + "\" fill=\"none\" stroke=\"") + getComputedStyle(document.documentElement).getPropertyValue("--hi")) + "\" stroke-width=\"") + (1.5 / view.k)) + "\" stroke-dasharray=\"") + (6 / view.k)) + " ") + (4 / view.k)) + "\"/>"
    gSel.innerHTML = sel.map(_cbe2al_6).join("")
# ---------- the toolbar ----------
ICON = {"select": "<path d=\"M6 3l14 9-6 1.5L11 20z\" fill=\"currentColor\"/>", "hand": "<path d=\"M7 12V7M11 12V4M15 12V5M19 12V8M7 12c0 6 3 8 7 8s6-3 6-8l-3 3\"/>", "pen": "<path d=\"M4 20l3-1L19 7l-2-2L5 17z\"/>", "hl": "<path d=\"M5 18l4-1 9-9-3-3-9 9z\"/><path d=\"M4 21h16\" opacity=\".5\"/>", "eraser": "<path d=\"M4 16l8-9 8 6-6 7H8z\"/>", "line": "<path d=\"M5 19 19 5\"/>", "arrow": "<path d=\"M5 19 19 5M10 5h9v9\"/>", "rect": "<rect x=\"4\" y=\"6\" width=\"18\" height=\"12\" rx=\"2\"/>", "ellipse": "<ellipse cx=\"13\" cy=\"12\" rx=\"9\" ry=\"6\"/>", "text": "<path d=\"M5 6h16M13 6v14\"/>", "sticky": "<path d=\"M4 4h18v12l-6 6H4z\"/><path d=\"M16 22v-6h6\"/>"}
NAME = {"select": "Select", "hand": "Hand", "pen": "Pen", "hl": "Marker", "eraser": "Eraser", "line": "Line", "arrow": "Arrow", "rect": "Box", "ellipse": "Oval", "text": "Text", "sticky": "Sticky"}
$("#bar").innerHTML = ((Object.keys(ICON).map(lambda k: ((((((("<button data-t=\"" + k) + "\" title=\"") + NAME[k]) + "\"><svg viewBox=\"0 0 26 24\">") + ICON[k]) + "</svg>") + NAME[k]) + "</button>").join("") + "<span class=\"sep\"></span>") + COLORS.map(lambda c: ((((("<button class=\"sw\" data-c=\"" + c) + "\" style=\"background:") + (c or "var(--ink)")) + "\" title=\"") + (c or "Default ink")) + "\"></button>").join("")) + "<span class=\"sep\"></span><input type=\"range\" id=\"size\" min=\"2\" max=\"16\" value=\"4\" aria-label=\"Thickness\">"
@arrow
def _cbe2al_7(t):
    tool = t
    document.querySelectorAll("#bar [data-t]").forEach(lambda b: b.classList.toggle("on", b.dataset.t == t))
    svg.style.cursor = "grab" if (t == "hand") else ("default" if (t == "select") else ("cell" if (t == "eraser") else "crosshair"))
    if t != "select":
        sel = []
        draw()
setTool = _cbe2al_7
@arrow
def _cbe2al_8(c):
    color = c
    document.querySelectorAll("#bar .sw").forEach(lambda b: b.classList.toggle("on", b.dataset.c == c))
    if sel.length:
        @arrow
        def _cbe2al_9(id):
            o = O.find(lambda x: x.id == id)
            if o:
                o.c = c
        sel.forEach(_cbe2al_9)
        commit()
        draw()
setColor = _cbe2al_8
@arrow
def _cbe2al_10(e):
    t = e.target.closest("[data-t]")
    if t:
        setTool(t.dataset.t)
    c = e.target.closest("[data-c]")
    if c:
        setColor(c.dataset.c)
$("#bar").addEventListener("click", _cbe2al_10)
@arrow
def _cbe2al_11(e):
    size = +e.target.value
$("#size").addEventListener("input", _cbe2al_11)
setTool("pen")
setColor("")
# ---------- pointer work ----------
@arrow
def _cbe2al_12(ev):
    r = svg.getBoundingClientRect()
    return {"x": ((ev.clientX - r.left) - view.x) / view.k, "y": ((ev.clientY - r.top) - view.y) / view.k}
pt = _cbe2al_12
@arrow
def _cbe2al_13(p):
    cfor let i = O.length - 1; i >= 0; i -= 1:
        if B.hit(O[i], p.x, p.y, 6 / view.k):
            return O[i]
    return None
top = _cbe2al_13
pointers = new Map()
pinch = None
@arrow
def _cbe2al_14(ev):
    ev.preventDefault()
    if not $("#edit").hidden:
        $("#edit").blur()
    svg.setPointerCapture(ev.pointerId)
    pointers.set(ev.pointerId, {"x": ev.clientX, "y": ev.clientY})
    if pointers.size == 2:
        const [a, b] = [*pointers.values()]
        pinch = {"d": Math.hypot(a.x - b.x, a.y - b.y), "k": view.k, "cx": (a.x + b.x) / 2, "cy": (a.y + b.y) / 2, "vx": view.x, "vy": view.y}
        drag = None
        gLive.innerHTML = ""
        return
    p = pt(ev)
    if (tool == "hand") or (ev.button == 1):
        drag = {"k": "pan", "sx": ev.clientX, "sy": ev.clientY, "vx": view.x, "vy": view.y}
        return
    if (tool == "pen") or (tool == "hl"):
        drag = {"k": "ink", "o": {"id": B.uid(), "t": tool, "c": color, "s": size, "pts": [[p.x, p.y]]}}
        return
    if tool == "eraser":
        drag = {"k": "erase", "gone": False}
        eraseAt(p)
        return
    if (tool == "line") or (tool == "arrow"):
        drag = {"k": "shape", "o": {"id": B.uid(), "t": tool, "c": color, "s": size, "x1": p.x, "y1": p.y, "x2": p.x, "y2": p.y}}
        return
    if (tool == "rect") or (tool == "ellipse"):
        drag = {"k": "shape", "sx": p.x, "sy": p.y, "o": {"id": B.uid(), "t": tool, "c": color, "s": size, "x": p.x, "y": p.y, "w": 0, "h": 0}}
        return
    if tool == "text":
        newText(p, "text")
        return
    if tool == "sticky":
        newText(p, "sticky")
        return
    if tool == "select":
        const o = top(p)
        if o:
            if not sel.includes(o.id):
                sel = sel.concat(o.id) if ev.shiftKey else [o.id]
            drag = {"k": "move", "last": p, "moved": False}
        else:
            sel = []
            drag = {"k": "pan", "sx": ev.clientX, "sy": ev.clientY, "vx": view.x, "vy": view.y}
        draw()
svg.addEventListener("pointerdown", _cbe2al_14)
@arrow
def _cbe2al_15(ev):
    if pointers.has(ev.pointerId):
        pointers.set(ev.pointerId, {"x": ev.clientX, "y": ev.clientY})
    if pinch and (pointers.size >= 2):
        const [a, b] = [*pointers.values()]
        const d = Math.hypot(a.x - b.x, a.y - b.y)
        const k = Math.min(4, Math.max(0.1, (pinch.k * d) / pinch.d))
        const r = svg.getBoundingClientRect()
        const mx = pinch.cx - r.left
        const my = pinch.cy - r.top
        view.x = (mx - ((mx - pinch.vx) * (k / pinch.k))) + (((a.x + b.x) / 2) - pinch.cx)
        view.y = (my - ((my - pinch.vy) * (k / pinch.k))) + (((a.y + b.y) / 2) - pinch.cy)
        view.k = k
        draw()
        return
    if not drag:
        return
    p = pt(ev)
    if drag.k == "pan":
        view.x = (drag.vx + ev.clientX) - drag.sx
        view.y = (drag.vy + ev.clientY) - drag.sy
        draw()
    elif drag.k == "ink":
        const l = drag.o.pts[drag.o.pts.length - 1]
        if (Math.hypot(p.x - l[0], p.y - l[1]) * view.k) > 1.5:
            drag.o.pts.push([p.x, p.y])
            gLive.innerHTML = B.markup(drag.o, INK())
    elif drag.k == "erase":
        eraseAt(p)
    elif drag.k == "shape":
        const o = drag.o
        if o.x1 != None:
            o.x2 = p.x
            o.y2 = p.y
            if ev.shiftKey:
                const dx = p.x - o.x1
                const dy = p.y - o.y1
                if Math.abs(dx) > (Math.abs(dy) * 2):
                    o.y2 = o.y1
                elif Math.abs(dy) > (Math.abs(dx) * 2):
                    o.x2 = o.x1
        else:
            o.x = Math.min(drag.sx, p.x)
            o.y = Math.min(drag.sy, p.y)
            o.w = Math.abs(p.x - drag.sx)
            o.h = Math.abs(p.y - drag.sy)
            if ev.shiftKey:
                o.h = o.w
        gLive.innerHTML = B.markup(o, INK())
    elif drag.k == "move":
        const dx = p.x - drag.last.x
        const dy = p.y - drag.last.y
        sel.forEach(lambda id: B.move(O.find(lambda x: x.id == id), dx, dy))
        drag.last = p
        drag.moved = True
        draw()
svg.addEventListener("pointermove", _cbe2al_15)
@arrow
def _cbe2al_16(ev):
    pointers.delete(ev.pointerId)
    if pinch:
        if pointers.size < 2:
            pinch = None
        return
    if not drag:
        return
    d = drag
    drag = None
    gLive.innerHTML = ""
    if d.k == "ink":
        if d.o.pts.length > 2:
            d.o.pts = B.simplify(d.o.pts, 0.7 / view.k)
        O.push(d.o)
        commit()
        draw()
    elif d.k == "shape":
        const o = d.o
        const tiny = (Math.hypot(o.x2 - o.x1, o.y2 - o.y1) < 4) if (o.x1 != None) else ((o.w < 4) and (o.h < 4))
        if not tiny:
            O.push(o)
            commit()
        draw()
    elif (d.k == "erase") and d.gone:
        commit()
        draw()
    elif (d.k == "move") and d.moved:
        commit()
end = _cbe2al_16
svg.addEventListener("pointerup", end)
svg.addEventListener("pointercancel", end)
def eraseAt(p):
    n = O.length
    rad = 10 / view.k
    O = O.filter(lambda o: not B.hit(o, p.x, p.y, rad))
    if O.length != n:
        drag.gone = True
        draw()
@arrow
def _cbe2al_17(ev):
    ev.preventDefault()
    if ev.ctrlKey or ev.metaKey:
        const r = svg.getBoundingClientRect()
        const mx = ev.clientX - r.left
        const my = ev.clientY - r.top
        const k0 = view.k
        const k1 = Math.min(4, Math.max(0.1, k0 * Math.exp((-ev.deltaY) * 0.01)))
        view.x = mx - ((mx - view.x) * (k1 / k0))
        view.y = my - ((my - view.y) * (k1 / k0))
        view.k = k1
    else:
        view.x -= ev.deltaX
        view.y -= ev.deltaY
    draw()
svg.addEventListener("wheel", _cbe2al_17, {"passive": False})
def fit():
    if not O.length:
        view = {"x": 0, "y": 0, "k": 1}
        return draw()
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    @arrow
    def _cbe2al_18(o):
        b = B.bounds(o)
        x0 = Math.min(x0, b.x0)
        y0 = Math.min(y0, b.y0)
        x1 = Math.max(x1, b.x1)
        y1 = Math.max(y1, b.y1)
    O.forEach(_cbe2al_18)
    r = svg.getBoundingClientRect()
    k = Math.min(2, Math.max(0.1, Math.min((r.width - 120) / (x1 - x0), (r.height - 200) / (y1 - y0))))
    view.k = k
    view.x = ((r.width - ((x1 - x0) * k)) / 2) - (x0 * k)
    view.y = (((r.height - ((y1 - y0) * k)) / 2) - (y0 * k)) - 20
    draw()
@arrow
def _cbe2al_19():
    view.k = Math.min(4, view.k * 1.25)
    draw()
$("#zin").onclick = _cbe2al_19
@arrow
def _cbe2al_20():
    view.k = Math.max(0.1, view.k / 1.25)
    draw()
$("#zout").onclick = _cbe2al_20
$("#fit").onclick = fit
# ---------- text and sticky notes ----------
edit = $("#edit")
def newText(p, kind):
    o = {"id": B.uid(), "t": "sticky", "c": color or "#ffe66d", "x": p.x - 90, "y": p.y - 60, "w": 180, "h": 130, "text": ""} if (kind == "sticky") else {"id": B.uid(), "t": "text", "c": color, "s": Math.max(4, size), "x": p.x, "y": p.y, "w": 120, "h": 30, "text": ""}
    editText(o, True)
def editText(o, isNew):
    r = svg.getBoundingClientRect()
    edit.hidden = False
    edit.style.left = Math.max(6, (r.left + view.x) + (o.x * view.k)) + "px"
    edit.style.top = ((r.top + view.y) + (o.y * view.k)) + "px"
    edit.style.width = Math.max(180, (o.w or 120) * view.k) + "px"
    edit.style.height = (Math.max(100, o.h * view.k) + "px") if (o.t == "sticky") else "60px"
    edit.value = o.text
    edit.focus()
    @arrow
    def _cbe2al_21():
        edit.removeEventListener("blur", done)
        edit.removeEventListener("keydown", kd)
        edit.hidden = True
        t = edit.value
        if t.trim():
            o.text = t
            if o.t == "text":
                const fs = Math.max(12, o.s * 4)
                const ls = t.split("\n")
                o.w = (Math.max(*ls.map(lambda l: l.length)) * fs) * 0.6
                o.h = (ls.length * fs) * 1.25
            if isNew:
                O.push(o)
            commit()
        elif not isNew:
            O = O.filter(lambda x: x.id != o.id)
            commit()
        draw()
    @arrow
    def _cbe2al_22(e):
        if e.key == "Escape":
            edit.value = "" if isNew else o.text
            edit.blur()
        if (e.key == "Enter") and (e.metaKey or e.ctrlKey):
            edit.blur()
    done = _cbe2al_21
    kd = _cbe2al_22
    edit.addEventListener("blur", done)
    edit.addEventListener("keydown", kd)
@arrow
def _cbe2al_23(ev):
    o = top(pt(ev))
    if o and ((o.t == "text") or (o.t == "sticky")):
        editText(o, False)
svg.addEventListener("dblclick", _cbe2al_23)
# ---------- keys ----------
@arrow
def _cbe2al_24(e):
    if e.target.matches("input, textarea"):
        return
    mod = e.metaKey or e.ctrlKey
    k = e.key.toLowerCase()
    if mod and (k == "z"):
        e.preventDefault()
        redo() if e.shiftKey else undo()
    elif mod and (k == "y"):
        e.preventDefault()
        redo()
    elif ((e.key == "Delete") or (e.key == "Backspace")) and sel.length:
        e.preventDefault()
        O = O.filter(lambda o: not sel.includes(o.id))
        sel = []
        commit()
        draw()
    elif (mod and (k == "d")) and sel.length:
        e.preventDefault()
        @arrow
        def _cbe2al_25(id):
            o = JSON.parse(JSON.stringify(O.find(lambda x: x.id == id)))
            o.id = B.uid()
            B.move(o, 20, 20)
            return o
        const cps = sel.map(_cbe2al_25)
        O.push(*cps)
        sel = cps.map(lambda o: o.id)
        commit()
        draw()
    elif e.key == " ":
        # hold space to pan is handled by the hand tool
        pass
    elif not mod:
        const m = {"v": "select", "h": "hand", "p": "pen", "m": "hl", "e": "eraser", "l": "line", "a": "arrow", "r": "rect", "o": "ellipse", "t": "text", "s": "sticky"}[k]
        if m:
            setTool(m)
document.addEventListener("keydown", _cbe2al_24)
# ---------- files ----------
$("#undo").onclick = undo
$("#redo").onclick = redo
$("#name").addEventListener("input", persist)
@arrow
def _cbe2al_26(name, data, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([data], {"type": type}))
    a.download = name
    document.body.append(a)
    a.click()
    @arrow
    def _cbe2al_27():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbe2al_27, 400)
dl = _cbe2al_26
base = lambda: $("#name").value.trim().replace(regex("[^\\w\\- ]+", "g"), "").replace(regex("\\s+", "g"), "-") or "board"
def pngOut(cb):
    s = B.toSVG(O, "#ffffff", "#222222")
    vb = regex("viewBox=\"([^\"]+)\"", "").exec(s)[1].split(" ").map(Number)
    k = Math.min(3, 4000 / Math.max(vb[2], vb[3]))
    img = new Image()
    @arrow
    def _cbe2al_28():
        c = document.createElement("canvas")
        c.width = Math.round(vb[2] * k)
        c.height = Math.round(vb[3] * k)
        c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
        c.toBlob(cb, "image/png")
    img.onload = _cbe2al_28
    img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(s.replace("<svg ", ((("<svg width=\"" + vb[2]) + "\" height=\"") + vb[3]) + "\" "))
@arrow
def _cbe2al_29(btn, items):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = btn.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    js(r"""items.forEach(([l, f]) => { const b = document.createElement('button'); b.textContent = l; b.onclick = () => { p.remove(); f(); }; p.append(b); });""")
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
menu = _cbe2al_29
$("#export").onclick = lambda ev: menu(ev.currentTarget, [["PNG picture", lambda: pngOut(lambda b: dl(base() + ".png", b, "image/png"))], ["SVG picture", lambda: dl(base() + ".svg", B.toSVG(O, "#ffffff", "#222222"), "image/svg+xml")], ["Board file (.json)", lambda: dl(base() + ".boardly.json", JSON.stringify({"boardly": 1, "name": $("#name").value, "o": O}), "application/json")]])
@arrow
def _cbe2al_30():
    i = document.createElement("input")
    i.type = "file"
    i.accept = ".json"
    @arrow
    def _cbe2al_31():
        f = i.files[0]
        if not f:
            return
        r = new FileReader()
        @arrow
        def _cbe2al_32():
            try:
                const j = JSON.parse(String(r.result))
                if not Array.isArray(j.o):
                    raise new Error("not a Boardly file")
                O = j.o
                $("#name").value = j.name or ""
                sel = []
                commit()
                draw()
                fit()
                toast("Imported " + f.name)
            except Exception as e:
                toast("Could not read that: " + e.message)
        r.onload = _cbe2al_32
        r.readAsText(f)
    i.onchange = _cbe2al_31
    i.click()
$("#import").onclick = _cbe2al_30
@arrow
def _cbe2al_33():
    if (not O.length) or (not confirm("Clear the whole board? You can still press Undo.")):
        return
    O = []
    sel = []
    commit()
    draw()
$("#clear").onclick = _cbe2al_33
@arrow
def _cbe2al_37(ev):
    @arrow
    def _cbe2al_39(x):
        @arrow
        def _cbe2al_40():
            window.AppTheme.set(x.id)
            setTimeout(draw, 50)
        return [x.n, _cbe2al_40]
    return menu(ev.currentTarget, window.AppTheme.list.map(_cbe2al_39))
$("#themebtn").onclick = _cbe2al_37
# ---------- embedded in another app (Flowbin pages, Writeout): the page sends the board, the board sends it back ----------
if EMBED:
    $("#done").hidden = False
    $("#cancel").hidden = False
    $("#export").hidden = False
    $("#top").classList.add("embed")
    const post = lambda m: parent.postMessage(Object.assign({"bd": m.bd, "t": TOKEN}, m), location.origin)
    @arrow
    def _cbe2al_41(e):
        if (((e.origin != location.origin) or (not e.data)) or (e.data.bd != "load")) or (e.data.t != TOKEN):
            return
        try:
            const j = JSON.parse(e.data.board) if ((typeof(e.data.board)) == "string") else e.data.board
            if j and Array.isArray(j.o):
                O = j.o
                hist = [JSON.stringify(O)]
                draw()
                fit()
        except Exception as er:
            # keep an empty board
            pass
    addEventListener("message", _cbe2al_41)
    @arrow
    def _cbe2al_43():
        @arrow
        def _cbe2al_44(b):
            r = new FileReader()
            r.onload = lambda: post({"bd": "done", "board": JSON.stringify({"boardly": 1, "o": O}), "picture": r.result})
            r.readAsDataURL(b)
        return pngOut(_cbe2al_44)
    $("#done").onclick = _cbe2al_43
    $("#cancel").onclick = lambda: post({"bd": "cancel"})
    post({"bd": "ready"})
addEventListener("resize", draw)
draw()
if O.length:
    setTimeout(fit, 30)
window.BoardlyApp = {"objects": lambda: O, "draw": draw, "fit": fit}
