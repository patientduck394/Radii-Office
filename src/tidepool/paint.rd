# radix: js wrap
# Tidepool paint: a vector and bitmap costume editor with a tool bar on the left (one or two columns), plus the Sounds tab.
# Vector costumes keep their shapes (c.vec) and a crisp SVG picture (c.src); bitmap costumes are PNG pictures.
js("'use strict'")
$ = lambda s, r: (r or document).querySelector(s)
PW = 960
PH = 720
# bitmap painting size: twice the stage, so pictures stay sharp
I = lambda n, s: window.TPIcons.svg(n, s or 18)
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
E = None
S = None
built = False
# choices that stay the same from costume to costume
P = {"fill": "#0ea5e9", "stroke": "#0b3b57", "fillOn": True, "strokeOn": True, "sw": 6, "fsize": 48, "font": "system-ui, sans-serif", "vtool": "select", "rtool": "brush", "zoom": 1}
FONTS = [["Sans", "system-ui, sans-serif"], ["Serif", "Georgia, serif"], ["Mono", "ui-monospace, Menlo, monospace"], ["Rounded", "\"Trebuchet MS\", system-ui, sans-serif"], ["Handwriting", "\"Comic Sans MS\", \"Marker Felt\", cursive"]]
VT = [["select", "pointer", "Select and move (V)", "v"], ["reshape", "spline", "Reshape points (A)", "a"], ["brush", "paintbrush", "Brush (B)", "b"], ["eraser", "eraser", "Eraser: removes the shapes it touches (E)", "e"], ["line", "slash", "Line (L)", "l"], ["rect", "square", "Rectangle (R)", "r"], ["ellipse", "circle", "Circle (O)", "o"], ["poly", "pentagon", "Polygon: click points, double-click to finish (P)", "p"], ["text", "type", "Text (T)", "t"], ["fill", "droplet", "Fill color (F)", "f"], ["pick", "pipette", "Color picker (I)", "i"], ["center", "crosshair", "Set the rotation center (C)", "c"], ["hand", "hand", "Move the view (H)", "h"]]
RT = [["select", "scan", "Select an area (S)", "s"], ["brush", "paintbrush", "Brush (B)", "b"], ["pencil", "pencil", "Pencil with hard edges (N)", "n"], ["eraser", "eraser", "Eraser (E)", "e"], ["line", "slash", "Line (L)", "l"], ["rect", "square", "Rectangle (R)", "r"], ["ellipse", "circle", "Circle (O)", "o"], ["fill", "droplet", "Fill (F)", "f"], ["text", "type", "Text (T)", "t"], ["pick", "pipette", "Color picker (I)", "i"], ["center", "crosshair", "Set the rotation center (C)", "c"], ["hand", "hand", "Move the view (H)", "h"]]
# ---------- small math: matrices [a b c d e f] ----------
ID = lambda: [1, 0, 0, 1, 0, 0]
mul = lambda m, n: [(m[0] * n[0]) + (m[2] * n[1]), (m[1] * n[0]) + (m[3] * n[1]), (m[0] * n[2]) + (m[2] * n[3]), (m[1] * n[2]) + (m[3] * n[3]), ((m[0] * n[4]) + (m[2] * n[5])) + m[4], ((m[1] * n[4]) + (m[3] * n[5])) + m[5]]
ap = lambda m, x, y: [((m[0] * x) + (m[2] * y)) + m[4], ((m[1] * x) + (m[3] * y)) + m[5]]
@arrow
def _cbev63_1(m):
    d = ((m[0] * m[3]) - (m[1] * m[2])) or 1e-9
    return [m[3] / d, (-m[1]) / d, (-m[2]) / d, m[0] / d, ((m[2] * m[5]) - (m[3] * m[4])) / d, ((m[1] * m[4]) - (m[0] * m[5])) / d]
inv = _cbev63_1
T = lambda x, y: [1, 0, 0, 1, x, y]
isId = lambda m: (((((m[0] == 1) and (m[1] == 0)) and (m[2] == 0)) and (m[3] == 1)) and (m[4] == 0)) and (m[5] == 0)
rotM = lambda a: [Math.cos(a), Math.sin(a), -Math.sin(a), Math.cos(a), 0, 0]
f3 = lambda n: Math.round(n * 1000) / 1000
# ---------- vector objects -> SVG text ----------
def pathD(o):
    p = o.pts
    if not p.length:
        return ""
    if (not o.smooth) or (p.length < 3):
        return ("M" + p.map(lambda q: (f3(q[0]) + " ") + f3(q[1])).join("L")) + ("Z" if o.closed else "")
    n = p.length
    at = lambda i: p[(i + n) % n] if o.closed else p[clamp(i, 0, n - 1)]
    d = (("M" + f3(p[0][0])) + " ") + f3(p[0][1])
    segs = n if o.closed else (n - 1)
    cfor let i = 0; i < segs; i += 1:
        const p0 = at(i - 1)
        const p1 = at(i)
        const p2 = at(i + 1)
        const p3 = at(i + 2)
        d += (((((((((("C" + f3(p1[0] + ((p2[0] - p0[0]) / 6))) + " ") + f3(p1[1] + ((p2[1] - p0[1]) / 6))) + " ") + f3(p2[0] - ((p3[0] - p1[0]) / 6))) + " ") + f3(p2[1] - ((p3[1] - p1[1]) / 6))) + " ") + f3(p2[0])) + " ") + f3(p2[1])
    return d + ("Z" if o.closed else "")
def paint(o, hit):
    if hit:
        return (" fill=\"none\" stroke=\"rgba(0,0,0,0)\" stroke-width=\"" + Math.max(o.sw or 0, 12)) + "\" pointer-events=\"stroke\""
    return ((((" fill=\"" + (o.fill or "none")) + "\" stroke=\"") + (o.stroke or "none")) + "\"") + (((" stroke-width=\"" + (o.sw or 1)) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\"") if o.stroke else "")
def shape(o, hit):
    a = paint(o, hit)
    if o.t == "rect":
        return ((((((((((("<rect x=\"" + f3(o.x)) + "\" y=\"") + f3(o.y)) + "\" width=\"") + f3(o.w)) + "\" height=\"") + f3(o.h)) + "\" rx=\"") + (o.r or 0)) + "\"") + a) + "/>"
    if o.t == "ellipse":
        return ((((((((("<ellipse cx=\"" + f3(o.cx)) + "\" cy=\"") + f3(o.cy)) + "\" rx=\"") + f3(o.rx)) + "\" ry=\"") + f3(o.ry)) + "\"") + a) + "/>"
    if o.t == "path":
        return ((("<path d=\"" + pathD(o)) + "\"") + a) + "/>"
    if o.t == "image":
        return "" if hit else (((((((((("<image x=\"" + f3(o.x)) + "\" y=\"") + f3(o.y)) + "\" width=\"") + f3(o.w)) + "\" height=\"") + f3(o.h)) + "\" xlink:href=\"") + o.href) + "\" preserveAspectRatio=\"none\"/>")
    if o.t == "text":
        if hit:
            return ""
        const lines = String(o.s).split("\n")
        return ((((((((((("<text x=\"" + f3(o.x)) + "\" y=\"") + f3(o.y)) + "\" font-size=\"") + o.size) + "\" font-family=\"") + esc(o.font)) + "\" font-weight=\"700\"") + a) + ">") + lines.map(lambda l, i: ((((("<tspan x=\"" + f3(o.x)) + "\" dy=\"") + ((o.size * 1.15) if i else 0)) + "\">") + esc(l or " ")) + "</tspan>").join("")) + "</text>"
    return ""
objSvg = lambda o, live: ((((("<g" + (((" data-id=\"" + o.id) + "\"") if live else "")) + ("" if isId(o.m) else ((" transform=\"matrix(" + o.m.map(f3).join(" ")) + ")\""))) + ">") + shape(o, False)) + (shape(o, True) if live else "")) + "</g>"
svgDoc = lambda vb, w, h, body: ((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" viewBox=\"" + vb.map(f3).join(" ")) + "\" width=\"") + f3(w)) + "\" height=\"") + f3(h)) + "\">") + body) + "</svg>"
toUri = lambda svg: "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
newId = lambda: "o" + Math.random().toString(36).slice(2, 8)
# ---------- opening a costume ----------
def show(Ed):
    E = Ed
    pane = $("#costumesPane")
    t = E.target
    if S:
        flush()
    if not built:
        build(pane)
        built = True
    if not t.costumes.length:
        t.costumes.push(blankVec())
    drawList()
    open(Math.min(t.cur, t.costumes.length - 1))
blankSvg = lambda: toUri(svgDoc([0, 0, 2, 2], 2, 2, ""))
def blankVec():
    return {"name": "costume", "src": blankSvg(), "w": 2, "h": 2, "cx": 1, "cy": 1, "res": 1, "kind": "vector", "vec": {"objs": [], "ox": 0, "oy": 0}}
def uniqueName(t, base):
    n = base
    i = 2
    while t.costumes.some(lambda c: c.name == n):
        js(r"""n = base + i++;""")
    return n
def build(pane):
    pane.innerHTML = ((((((((((((((("<div class=\"cl\"><div id=\"costList\"></div><div class=\"cladd\"><button id=\"cNew\" class=\"btn ptb\">" + I("paintbrush", 16)) + "<span>Paint</span></button><button id=\"cUp\" class=\"btn ptb\">") + I("upload", 16)) + "<span>Upload</span></button><button id=\"cLib\" class=\"btn ptb\">") + I("images", 16)) + "<span>Library</span></button></div></div>") + "<div class=\"pt\"><div class=\"ptopts\" id=\"ptopts\"></div><div class=\"ptmain\"><div class=\"pttools\" id=\"pttools\"></div><div class=\"ptview\" id=\"ptview\"><div class=\"ptbox\" id=\"ptbox\"><canvas id=\"ptcv\" width=\"") + PW) + "\" height=\"") + PH) + "\"></canvas><canvas id=\"ptov\" width=\"") + PW) + "\" height=\"") + PH) + "\"></canvas><svg id=\"ptsvg\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" viewBox=\"-240 -180 480 360\"><g id=\"ptcontent\"></g><g id=\"ptui\"></g></svg><div id=\"ptcenter\"></div></div></div></div>") + "<div class=\"ptfoot\"><label>Name <input id=\"ptname\" type=\"text\" maxlength=\"30\"></label><span id=\"ptkind\" class=\"ptkind\"></span></div></div>"
    @arrow
    def _cbev63_2():
        flush()
        E.pushUndo()
        t = E.target
        c = blankVec()
        c.name = uniqueName(t, "costume")
        t.costumes.push(c)
        t.cur = t.costumes.length - 1
        E.rt.preload(t)
        show(E)
        E.drawSprites()
        E.changed()
    $("#cNew").onclick = _cbev63_2
    @arrow
    def _cbev63_3():
        inp = document.createElement("input")
        inp.type = "file"
        inp.accept = "image/*"
        inp.multiple = True
        @arrow
        async def _cbev63_4():
            flush()
            for f in inp.files:
                try:
                    const c = await E.readCostume(f)
                    const t = E.target
                    c.name = uniqueName(t, c.name)
                    t.costumes.push(c)
                    t.cur = t.costumes.length - 1
                except Exception as e:
                    alert(e.message)
            @arrow
            def _cbev63_5():
                show(E)
                E.drawSprites()
                E.rt.render()
            E.rt.preload(E.target).then(_cbev63_5)
            E.changed()
        inp.onchange = _cbev63_4
        inp.click()
    $("#cUp").onclick = _cbev63_3
    $("#cLib").onclick = library
    @arrow
    def _cbev63_6(e):
        if S:
            S.c.name = e.target.value or "costume"
            drawList()
            E.changed()
    $("#ptname").oninput = _cbev63_6
    bindCanvas()
    window.addEventListener("keydown", onKey, True)
    new ResizeObserver(lambda: fit()).observe($("#ptview"))
    @arrow
    def _cbev63_7(e):
        if e.ctrlKey:
            e.preventDefault()
            setZoom(P.zoom * (1.15 if (e.deltaY < 0) else 0.87))
    $("#ptview").addEventListener("wheel", _cbev63_7, {"passive": False})
def fit():
    v = $("#ptview")
    if not v:
        return
    aw = v.clientWidth - 24
    ah = v.clientHeight - 24
    if (aw < 50) or (ah < 50):
        return
    base = Math.min(aw, (ah * 4) / 3)
    box = $("#ptbox")
    box.style.width = Math.round(base * P.zoom) + "px"
    box.style.height = Math.round(((base * P.zoom) * 3) / 4) + "px"
    v.classList.toggle("big", P.zoom > 1.001)
    if S:
        drawUi()
def setZoom(z):
    P.zoom = clamp(z, 0.5, 6)
    fit()
    zl = $("#ptzoom")
    if zl:
        zl.textContent = Math.round(P.zoom * 100) + "%"
def open(i):
    t = E.target
    t.cur = i
    c = t.costumes[i]
    kind = "vector" if c.vec else "raster"
    S = {"t": t, "c": c, "kind": kind, "tool": P.vtool if (kind == "vector") else P.rtool, "undo": [], "redo": [], "dirty": False, "sel": [], "doc": None, "cx": PW / 2, "cy": PH / 2, "rs": None, "poly": None}
    if not tools(kind).some(lambda x: x[0] == S.tool):
        S.tool = tools(kind)[0][0]
    $("#ptname").value = c.name
    cv = $("#ptcv")
    ctx = cv.getContext("2d", {"willReadFrequently": True})
    S.ctx = ctx
    ctx.clearRect(0, 0, PW, PH)
    if kind == "vector":
        S.doc = JSON.parse(JSON.stringify(c.vec))
        @arrow
        def _cbev63_8(o):
            o.id = o.id or newId()
            o.m = o.m or ID()
        S.doc.objs.forEach(_cbev63_8)
        S.doc.ox = S.doc.ox or 0
        S.doc.oy = S.doc.oy or 0
    else:
        @arrow
        def _cbev63_9(im):
            if (not S) or (S.c != c):
                return
            dx = 0 if t.isStage else ((PW / 2) - (c.cx * 2))
            dy = 0 if t.isStage else ((PH / 2) - (c.cy * 2))
            ctx.drawImage(im, dx, dy, c.w * 2, c.h * 2)
            S.dirty = False
        @arrow
        def _cbev63_10():
            pass
        E.rt.costumeImage(c).then(_cbev63_9).catch(_cbev63_10)
    drawAllUi()
    drawList()
    setTimeout(fit, 0)
tools = lambda kind: (VT if (kind == "vector") else RT).filter(lambda x: not (E.target.isStage and (x[0] == "center")))
# ---------- tool bar, options bar ----------
def drawAllUi():
    drawTools()
    drawOpts()
    k = $("#ptkind")
    k.innerHTML = I("spline" if (S.kind == "vector") else "image", 14) + (" Vector" if (S.kind == "vector") else " Bitmap")
    $("#ptsvg").style.display = "block" if (S.kind == "vector") else "none"
    $("#ptcv").style.display = "none" if (S.kind == "vector") else "block"
    $("#ptov").style.display = "none" if (S.kind == "vector") else "block"
    $("#ptview").dataset.tool = S.tool
    if S.kind == "vector":
        renderVec()
    else:
        drawOverlay()
    fit()
    setZoom(P.zoom)
    updateCenter()
def drawTools():
    box = $("#pttools")
    cols = 2 if (localStorage.getItem("tidepool_toolcols") == "2") else 1
    box.dataset.cols = cols
    box.innerHTML = ""
    tg = document.createElement("button")
    tg.className = "pttool colbtn"
    tg.title = "Show the tools in one column" if (cols == 2) else "Show the tools in two columns"
    tg.setAttribute("aria-label", tg.title)
    tg.innerHTML = I("list" if (cols == 2) else "layout-grid", 18)
    @arrow
    def _cbev63_11():
        localStorage.setItem("tidepool_toolcols", "1" if (cols == 2) else "2")
        drawTools()
        fit()
    tg.onclick = _cbev63_11
    box.appendChild(tg)
    @arrow
    def _cbev63_12(d):
        b = document.createElement("button")
        b.className = "pttool" + (" on" if (S.tool == d[0]) else "")
        b.dataset.t = d[0]
        b.title = d[2]
        b.setAttribute("aria-label", d[2])
        b.innerHTML = I(d[1], 18)
        b.onclick = lambda: setTool(d[0])
        box.appendChild(b)
    tools(S.kind).forEach(_cbev63_12)
def setTool(t):
    if S.kind == "raster":
        dropSel()
    S.tool = t
    if S.kind == "vector":
        P.vtool = t
    else:
        P.rtool = t
    S.poly = None
    document.querySelectorAll(".pttool[data-t]").forEach(lambda b: b.classList.toggle("on", b.dataset.t == t))
    $("#ptview").dataset.tool = t
    if S.kind == "vector":
        drawUi()
    drawOpts()
def opt(icon, label, title, fn, id):
    b = document.createElement("button")
    b.className = "btn ptb"
    b.title = title or label
    b.setAttribute("aria-label", title or label)
    if id:
        b.id = id
    b.innerHTML = I(icon, 16) + ((("<span>" + label) + "</span>") if label else "")
    b.onclick = fn
    return b
def swatch(key, onKey, label):
    w = document.createElement("span")
    w.className = "sw"
    lab = document.createElement("small")
    lab.textContent = label
    c = document.createElement("input")
    c.type = "color"
    c.value = P[key]
    c.setAttribute("aria-label", label + " color")
    no = document.createElement("button")
    no.className = "btn ptb nocolor" + ("" if P[onKey] else " on")
    no.title = ("No " + label.toLowerCase()) + " color"
    no.setAttribute("aria-label", no.title)
    no.innerHTML = I("ban", 14)
    @arrow
    def _cbev63_13():
        P[key] = c.value
        if not P[onKey]:
            P[onKey] = True
            no.classList.remove("on")
        applyStyle()
    c.addEventListener("input", _cbev63_13)
    @arrow
    def _cbev63_14():
        if S:
            S._cu = 0
    c.addEventListener("change", _cbev63_14)
    @arrow
    def _cbev63_15():
        P[onKey] = not P[onKey]
        no.classList.toggle("on", not P[onKey])
        if S:
            S._cu = 0
        applyStyle()
    no.onclick = _cbev63_15
    w.append(lab, c, no)
    return w
def drawOpts():
    box = $("#ptopts")
    box.innerHTML = ""
    v = S.kind == "vector"
    tl = S.tool
    box.appendChild(swatch("fill", "fillOn", "Fill"))
    box.appendChild(swatch("stroke", "strokeOn", "Outline"))
    sz = document.createElement("label")
    sz.className = "sz"
    sz.innerHTML = ((("Width <input type=\"range\" min=\"1\" max=\"80\" value=\"" + P.sw) + "\" aria-label=\"Width\"><b>") + P.sw) + "</b>"
    @arrow
    def _cbev63_16(e):
        P.sw = +e.target.value
        sz.querySelector("b").textContent = P.sw
        applyStyle()
    sz.querySelector("input").oninput = _cbev63_16
    @arrow
    def _cbev63_17():
        if S:
            S._cu = 0
    sz.querySelector("input").onchange = _cbev63_17
    box.appendChild(sz)
    if tl == "text":
        const f = document.createElement("select")
        f.className = "inp"
        f.setAttribute("aria-label", "Font")
        @arrow
        def _cbev63_18(o):
            x = document.createElement("option")
            x.value = o[1]
            x.textContent = o[0]
            f.appendChild(x)
        FONTS.forEach(_cbev63_18)
        f.value = P.font
        @arrow
        def _cbev63_19():
            P.font = f.value
            applyStyle()
        f.onchange = _cbev63_19
        box.appendChild(f)
        const n = document.createElement("input")
        n.type = "number"
        n.min = 8
        n.max = 400
        n.value = P.fsize
        n.className = "inp num"
        n.title = "Text size"
        n.setAttribute("aria-label", "Text size")
        @arrow
        def _cbev63_20():
            P.fsize = clamp((+n.value) or 48, 8, 400)
            applyStyle()
        n.oninput = _cbev63_20
        box.appendChild(n)
    @arrow
    def _cbev63_21():
        s = document.createElement("span")
        s.className = "sep"
        box.appendChild(s)
    sep = _cbev63_21
    sep()
    box.appendChild(opt("undo", "Undo", "Undo (Ctrl+Z)", undo))
    box.appendChild(opt("redo", "Redo", "Redo (Ctrl+Y)", redo))
    sep()
    @arrow
    def _cbev63_22(fn):
        b = opt("split", "Flip", "Flip up and down", fn)
        b.querySelector("svg").style.transform = "rotate(90deg)"
        return b
    flipV = _cbev63_22
    if v:
        box.appendChild(opt("copy", "Copy", "Duplicate the selected shapes (Ctrl+D)", vDuplicate))
        box.appendChild(opt("trash", "", "Delete the selected shapes (Delete)", vDelete))
        box.appendChild(opt("arrow-up", "Front", "Bring to front", lambda: vOrder(1)))
        box.appendChild(opt("arrow-down", "Back", "Send to back", lambda: vOrder(-1)))
        box.appendChild(opt("split", "Flip", "Flip left and right", lambda: vFlip(True)))
        box.appendChild(flipV(lambda: vFlip(False)))
        box.appendChild(opt("spline", "Smooth", "Smooth or sharpen the selected line", vSmooth))
    else:
        box.appendChild(opt("split", "Flip", "Flip left and right", lambda: rFlip(True)))
        box.appendChild(flipV(lambda: rFlip(False)))
        @arrow
        def _cbev63_23():
            dropSel()
            rSnap()
            S.ctx.clearRect(0, 0, PW, PH)
            rCommit()
        box.appendChild(opt("trash", "Clear", "Clear the whole picture", _cbev63_23))
    sep()
    box.appendChild(opt("image" if v else "spline", "To bitmap" if v else "To vector", "Turn this costume into a bitmap picture" if v else "Turn this costume into a vector shape", convert))
    z = document.createElement("span")
    z.className = "zoomrow"
    z.append(opt("minus", "", "Zoom out", lambda: setZoom(P.zoom / 1.25)), Object.assign(document.createElement("b"), {"id": "ptzoom", "textContent": Math.round(P.zoom * 100) + "%"}), opt("plus", "", "Zoom in", lambda: setZoom(P.zoom * 1.25)), opt("focus", "", "Fit to window", lambda: setZoom(1)))
    box.appendChild(z)
# a change of color or width goes to the selected shapes too
def applyStyle():
    if (not S) or (S.kind != "vector"):
        return
    sel = selObjs()
    if not sel.length:
        return
    if not S._cu:
        vPush()
        S._cu = 1
    @arrow
    def _cbev63_24(o):
        if o.t == "text":
            o.fill = P.fill if P.fillOn else None
            o.size = P.fsize
            o.font = P.font
            if P.strokeOn:
                o.stroke = P.stroke
                o.sw = P.sw
            else:
                o.stroke = None
            return
        if o.t == "image":
            return
        const open = (o.t == "path") and (not o.closed)
        o.fill = None if open else (P.fill if P.fillOn else None)
        o.stroke = P.stroke if P.strokeOn else (P.fill if (open and P.fillOn) else None)
        o.sw = P.sw
    sel.forEach(_cbev63_24)
    renderVec()
    vSaveSoon()
# ---------- vector: drawing and selecting ----------
selObjs = lambda: S.doc.objs.filter(lambda o: S.sel.includes(o.id))
svgEl = lambda: $("#ptsvg")
def k1():
    return 480 / (svgEl().getBoundingClientRect().width or 480)
# stage units per screen pixel
def sp(e):
    r = svgEl().getBoundingClientRect()
    return [(((e.clientX - r.left) / r.width) * 480) - 240, (((e.clientY - r.top) / r.height) * 360) - 180]
def renderVec():
    $("#ptcontent").innerHTML = S.doc.objs.map(lambda o: objSvg(o, True)).join("")
    drawUi()
def lbox(o):
    # the shape's box before its matrix is applied
    g = $("#ptcontent").querySelector(("[data-id=\"" + o.id) + "\"]")
    el = g and g.firstElementChild
    try:
        const b = el.getBBox()
        if b.width or b.height:
            return [b.x, b.y, b.x + b.width, b.y + b.height]
    except Exception as e:
        pass
    if o.t == "path":
        const xs = o.pts.map(lambda p: p[0])
        const ys = o.pts.map(lambda p: p[1])
        return [Math.min(*xs), Math.min(*ys), Math.max(*xs), Math.max(*ys)]
    return [0, 0, 1, 1]
def corners(o):
    b = lbox(o)
    return [[b[0], b[1]], [b[2], b[1]], [b[2], b[3]], [b[0], b[3]]].map(lambda p: ap(o.m, p[0], p[1]))
def aabb(o):
    c = corners(o)
    xs = c.map(lambda p: p[0])
    ys = c.map(lambda p: p[1])
    return [Math.min(*xs), Math.min(*ys), Math.max(*xs), Math.max(*ys)]
# the frame around the selection: one object keeps its own tilt, several use the screen axes
def frame():
    sel = selObjs()
    if not sel.length:
        return None
    th = Math.atan2(sel[0].m[1], sel[0].m[0]) if (sel.length == 1) else 0
    ex = [Math.cos(th), Math.sin(th)]
    ey = [-Math.sin(th), Math.cos(th)]
    u0 = 1e9
    u1 = -1e9
    v0 = 1e9
    v1 = -1e9
    @arrow
    def _cbev63_26(o):
        @arrow
        def _cbev63_27(p):
            u = (p[0] * ex[0]) + (p[1] * ex[1])
            v = (p[0] * ey[0]) + (p[1] * ey[1])
            u0 = Math.min(u0, u)
            u1 = Math.max(u1, u)
            v0 = Math.min(v0, v)
            v1 = Math.max(v1, v)
        return corners(o).forEach(_cbev63_27)
    sel.forEach(_cbev63_26)
    return {"th": th, "ex": ex, "ey": ey, "u0": u0, "v0": v0, "w": u1 - u0, "h": v1 - v0, "at": lambda a, b: [(ex[0] * (u0 + (a * (u1 - u0)))) + (ey[0] * (v0 + (b * (v1 - v0)))), (ex[1] * (u0 + (a * (u1 - u0)))) + (ey[1] * (v0 + (b * (v1 - v0))))]}
def drawUi():
    ui = $("#ptui")
    if ((not ui) or (not S)) or (S.kind != "vector"):
        return
    k = k1()
    r = 5 * k
    h = ""
    sel = selObjs()
    if S.tool == "reshape":
        @arrow
        def _cbev63_28(o):
            if o.t != "path":
                return
            @arrow
            def _cbev63_29(p, i):
                w = ap(o.m, p[0], p[1])
                h += ((((((((((("<circle data-node=\"" + o.id) + ":") + i) + "\" cx=\"") + w[0]) + "\" cy=\"") + w[1]) + "\" r=\"") + (r * 1.1)) + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"") + (2 * k)) + "\"/>"
            o.pts.forEach(_cbev63_29)
        sel.forEach(_cbev63_28)
    elif sel.length and (S.tool == "select"):
        const f = frame()
        const p = [f.at(0, 0), f.at(1, 0), f.at(1, 1), f.at(0, 1)]
        h += ((((((("<polygon points=\"" + p.map(lambda q: q.join(",")).join(" ")) + "\" fill=\"none\" stroke=\"#0891b2\" stroke-width=\"") + (1.5 * k)) + "\" stroke-dasharray=\"") + (5 * k)) + " ") + (3 * k)) + "\" pointer-events=\"none\"/>"
        @arrow
        def _cbev63_30(q):
            w = f.at(q[0], q[1])
            h += ((((((((((((("<rect data-h=\"" + q.join(",")) + "\" x=\"") + (w[0] - r)) + "\" y=\"") + (w[1] - r)) + "\" width=\"") + (2 * r)) + "\" height=\"") + (2 * r)) + "\" rx=\"") + (r * .3)) + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"") + (1.6 * k)) + "\"/>"
        [[0, 0], [.5, 0], [1, 0], [1, .5], [1, 1], [.5, 1], [0, 1], [0, .5]].forEach(_cbev63_30)
        const top = f.at(.5, 0)
        const rp = [top[0] - ((f.ey[0] * 26) * k), top[1] - ((f.ey[1] * 26) * k)]
        h += ((((((((((((((((("<line x1=\"" + top[0]) + "\" y1=\"") + top[1]) + "\" x2=\"") + rp[0]) + "\" y2=\"") + rp[1]) + "\" stroke=\"#0891b2\" stroke-width=\"") + (1.5 * k)) + "\" pointer-events=\"none\"/><circle data-h=\"rot\" cx=\"") + rp[0]) + "\" cy=\"") + rp[1]) + "\" r=\"") + (r * 1.2)) + "\" fill=\"#0891b2\" stroke=\"#fff\" stroke-width=\"") + (1.5 * k)) + "\"/>"
    if S.marquee:
        const m = S.marquee
        h += ((((((((((((("<rect x=\"" + Math.min(m[0], m[2])) + "\" y=\"") + Math.min(m[1], m[3])) + "\" width=\"") + Math.abs(m[2] - m[0])) + "\" height=\"") + Math.abs(m[3] - m[1])) + "\" fill=\"rgba(8,145,178,.12)\" stroke=\"#0891b2\" stroke-width=\"") + k) + "\" stroke-dasharray=\"") + (4 * k)) + " ") + (3 * k)) + "\" pointer-events=\"none\"/>"
    if S.poly:
        const p = S.poly.pts.concat([S.poly.hover] if S.poly.hover else [])
        h += (((((((("<polyline points=\"" + p.map(lambda q: q.join(",")).join(" ")) + "\" fill=\"none\" stroke=\"#0891b2\" stroke-width=\"") + (2 * k)) + "\" stroke-dasharray=\"") + (5 * k)) + " ") + (3 * k)) + "\" pointer-events=\"none\"/>") + S.poly.pts.map(lambda q, i: ((((((("<circle cx=\"" + q[0]) + "\" cy=\"") + q[1]) + "\" r=\"") + ((3 if i else 5) * k)) + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"") + k) + "\" pointer-events=\"none\"/>").join("")
    if S.preview:
        h += S.preview
    ui.innerHTML = h
    updateCenter()
def updateCenter():
    m = $("#ptcenter")
    if (not m) or (not S):
        return
    ox = S.doc.ox if (S.kind == "vector") else ((S.cx - (PW / 2)) / 2)
    oy = S.doc.oy if (S.kind == "vector") else ((S.cy - (PH / 2)) / 2)
    m.style.left = (((ox + 240) / 480) * 100) + "%"
    m.style.top = (((oy + 180) / 360) * 100) + "%"
    m.style.display = "none" if S.t.isStage else "block"
def vPush():
    S.undo.push(JSON.stringify(S.doc))
    if S.undo.length > 60:
        S.undo.shift()
    S.redo = []
def vDirty():
    renderVec()
    vSaveSoon()
saveT = 0
def vSaveSoon():
    S.dirty = True
    clearTimeout(saveT)
    saveT = setTimeout(flush, 300)
def newObj(o):
    o.id = newId()
    o.m = ID()
    S.doc.objs.push(o)
    return o
strokeFor = lambda: P.stroke if P.strokeOn else None
def hitObj(e):
    g = e.target.closest and e.target.closest("[data-id]")
    return S.doc.objs.find(lambda o: o.id == g.dataset.id) if g else None
def bindCanvas():
    box = $("#ptbox")
    down = None
    @arrow
    def _cbev63_31(e):
        if (not S) or (e.button > 0):
            return
        if S.tool == "hand":
            const v = $("#ptview")
            down = {"hand": True, "x": e.clientX, "y": e.clientY, "sl": v.scrollLeft, "st": v.scrollTop}
            box.setPointerCapture(e.pointerId)
            return
        box.setPointerCapture(e.pointerId)
        down = vDown(e) if (S.kind == "vector") else rDown(e)
    box.addEventListener("pointerdown", _cbev63_31)
    @arrow
    def _cbev63_32(e):
        if not S:
            return
        if down and down.hand:
            const v = $("#ptview")
            v.scrollLeft = down.sl - (e.clientX - down.x)
            v.scrollTop = down.st - (e.clientY - down.y)
            return
        if S.kind == "vector":
            vMove(e, down)
        else:
            rMove(e, down)
    box.addEventListener("pointermove", _cbev63_32)
    @arrow
    def _cbev63_33(e):
        if not S:
            return
        d = down
        down = None
        if d and d.hand:
            return
        if S.kind == "vector":
            vUp(e, d)
        else:
            rUp(e, d)
    up = _cbev63_33
    box.addEventListener("pointerup", up)
    box.addEventListener("pointercancel", up)
    @arrow
    def _cbev63_34(e):
        if S and (S.kind == "vector"):
            vDbl(e)
    box.addEventListener("dblclick", _cbev63_34)
def vDown(e):
    p = sp(e)
    tool = S.tool
    k = k1()
    S._cu = 0
    if (tool == "select") or (tool == "reshape"):
        const hd = e.target.closest("[data-h]")
        const nd = e.target.closest("[data-node]")
        if hd:
            const f = frame()
            const key = hd.dataset.h
            vPush()
            const orig = selObjs().map(lambda o: [o, o.m.slice()])
            if key == "rot":
                const c = f.at(.5, .5)
                return {"type": "rot", "f": f, "c": c, "a0": Math.atan2(p[1] - c[1], p[0] - c[0]), "orig": orig}
            const q = key.split(",").map(Number)
            return {"type": "scale", "f": f, "u": q[0], "v": q[1], "A": f.at(1 - q[0], 1 - q[1]), "orig": orig}
        if nd:
            const [id, i] = nd.dataset.node.split(":")
            const o = S.doc.objs.find(lambda x: x.id == id)
            vPush()
            return {"type": "node", "o": o, "i": +i}
        const o = hitObj(e)
        if tool == "reshape":
            if o:
                if o.t != "path":
                    toPath(o)
                S.sel = [o.id]
            else:
                S.sel = []
            drawUi()
            return None
        if o:
            if e.shiftKey:
                S.sel = S.sel.filter(lambda x: x != o.id) if S.sel.includes(o.id) else S.sel.concat(o.id)
            elif not S.sel.includes(o.id):
                S.sel = [o.id]
            drawOptsSoon()
            vPush()
            drawUi()
            return {"type": "move", "p": p, "orig": selObjs().map(lambda x: [x, x.m.slice()]), "moved": False}
        if not e.shiftKey:
            S.sel = []
        S.marquee = [p[0], p[1], p[0], p[1]]
        drawUi()
        return {"type": "marquee"}
    if tool == "brush":
        return {"type": "brush", "pts": [p]}
    if ((tool == "line") or (tool == "rect")) or (tool == "ellipse"):
        return {"type": "shape", "a": p}
    if tool == "eraser":
        vPush()
        const d = {"type": "erase", "n": 0}
        eraseAt(e, d)
        return d
    if tool == "poly":
        if not S.poly:
            S.poly = {"pts": [p], "hover": None}
        else:
            const f = S.poly.pts[0]
            if (S.poly.pts.length > 2) and (Math.hypot(p[0] - f[0], p[1] - f[1]) < (8 * k)):
                finishPoly(True)
                return None
            S.poly.pts.push(p)
        drawUi()
        return None
    if tool == "text":
        const o = hitObj(e)
        @arrow
        def _cbev63_35(s):
            vPush()
            if o and (o.t == "text"):
                o.s = s
            else:
                const n = newObj({"t": "text", "x": p[0], "y": p[1], "s": s, "size": P.fsize, "font": P.font, "fill": P.fill if P.fillOn else "#000000", "stroke": None, "sw": 1})
                S.sel = [n.id]
            vDirty()
        askText(o.s if (o and (o.t == "text")) else "", _cbev63_35)
        return None
    if tool == "fill":
        const o = hitObj(e)
        if o and (o.t != "image"):
            vPush()
            const open = (o.t == "path") and (not o.closed)
            if open:
                o.stroke = P.fill
            else:
                o.fill = P.fill
            vDirty()
        return None
    if tool == "pick":
        const o = hitObj(e)
        if o:
            const c = o.fill or o.stroke
            if c:
                P.fill = c
                P.fillOn = True
                drawOpts()
        return None
    if tool == "center":
        vPush()
        S.doc.ox = p[0]
        S.doc.oy = p[1]
        updateCenter()
        vSaveSoon()
        return None
    return None
optT = 0
def drawOptsSoon():
    clearTimeout(optT)
    @arrow
    def _cbev63_36():
        o = selObjs()[0]
        if o and (o.t != "image"):
            if o.fill:
                P.fill = o.fill
                P.fillOn = True
            elif (o.t != "path") or o.closed:
                P.fillOn = False
            if o.stroke:
                P.stroke = o.stroke
                P.strokeOn = True
            if o.sw:
                P.sw = clamp(o.sw, 1, 80)
            drawOpts()
    optT = setTimeout(_cbev63_36, 0)
def eraseAt(e, d):
    els = document.elementsFromPoint(e.clientX, e.clientY)
    for el in els:
        const g = el.closest and el.closest("[data-id]")
        if g:
            const i = S.doc.objs.findIndex(lambda o: o.id == g.dataset.id)
            if i >= 0:
                S.doc.objs.splice(i, 1)
                S.sel = S.sel.filter(lambda x: x != g.dataset.id)
                d.n += 1
                renderVec()
            break
def vMove(e, d):
    if (S.tool == "poly") and S.poly:
        S.poly.hover = sp(e)
        drawUi()
        return
    if not d:
        return
    p = sp(e)
    k = k1()
    if d.type == "move":
        let dx = p[0] - d.p[0]
        let dy = p[1] - d.p[1]
        if (not d.moved) and (Math.hypot(dx, dy) < (3 * k)):
            return
        d.moved = True
        if e.shiftKey:
            if Math.abs(dx) > Math.abs(dy):
                dy = 0
            else:
                dx = 0
        js(r"""d.orig.forEach(([o, m]) => { o.m = mul(T(dx, dy), m); });""")
        renderVec()
    elif d.type == "scale":
        const f = d.f
        const A = d.A
        const O = f.at(0, 0)
        const pu = (((p[0] - O[0]) * f.ex[0]) + ((p[1] - O[1]) * f.ex[1])) + (f.u0 * 0)
        const pv = ((p[0] - O[0]) * f.ey[0]) + ((p[1] - O[1]) * f.ey[1])
        const au = (1 - d.u) * f.w
        const av = (1 - d.v) * f.h
        let su = 1 if (d.u == .5) else ((pu - au) / ((((2 * d.u) - 1) * f.w) or 1))
        let sv = 1 if (d.v == .5) else ((pv - av) / ((((2 * d.v) - 1) * f.h) or 1))
        if (e.shiftKey and (d.u != .5)) and (d.v != .5):
            const s = Math.max(Math.abs(su), Math.abs(sv))
            su = Math.sign(su or 1) * s
            sv = Math.sign(sv or 1) * s
        if Math.abs(su) < .02:
            su = .02
        if Math.abs(sv) < .02:
            sv = .02
        const R = rotM(f.th)
        const W = mul(T(A[0], A[1]), mul(R, mul([su, 0, 0, sv, 0, 0], mul(inv(R), T(-A[0], -A[1])))))
        js(r"""d.orig.forEach(([o, m]) => { o.m = mul(W, m); });""")
        renderVec()
    elif d.type == "rot":
        let a = Math.atan2(p[1] - d.c[1], p[0] - d.c[0]) - d.a0
        if e.shiftKey:
            a = (Math.round(a / (Math.PI / 12)) * Math.PI) / 12
        const R = rotM(a)
        const W = mul(T(d.c[0], d.c[1]), mul(R, T(-d.c[0], -d.c[1])))
        js(r"""d.orig.forEach(([o, m]) => { o.m = mul(W, m); });""")
        renderVec()
    elif d.type == "node":
        const q = ap(inv(d.o.m), p[0], p[1])
        d.o.pts[d.i] = [q[0], q[1]]
        renderVec()
    elif d.type == "marquee":
        S.marquee[2] = p[0]
        S.marquee[3] = p[1]
        drawUi()
    elif d.type == "brush":
        const l = d.pts[d.pts.length - 1]
        if Math.hypot(p[0] - l[0], p[1] - l[1]) > (0.8 * k):
            d.pts.push(p)
            S.preview = ((((("<path d=\"M" + d.pts.map(lambda q: q.join(" ")).join("L")) + "\" fill=\"none\" stroke=\"") + P.fill) + "\" stroke-width=\"") + P.sw) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" pointer-events=\"none\"/>"
            drawUi()
    elif d.type == "shape":
        d.b = p
        S.preview = shape(shapeObj(d, e.shiftKey), False)
        drawUi()
    elif d.type == "erase":
        eraseAt(e, d)
def boxOf(a, b, shift):
    x0 = a[0]
    y0 = a[1]
    x1 = b[0]
    y1 = b[1]
    if shift:
        const m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0))
        x1 = x0 + (m if (x1 >= x0) else (-m))
        y1 = y0 + (m if (y1 >= y0) else (-m))
    return [Math.min(x0, x1), Math.min(y0, y1), Math.abs(x1 - x0), Math.abs(y1 - y0)]
def shapeObj(d, shift):
    t = S.tool
    a = d.a
    b = d.b or d.a
    if t == "line":
        let q = b
        if shift:
            const dx = b[0] - a[0]
            const dy = b[1] - a[1]
            const ang = (Math.round(Math.atan2(dy, dx) / (Math.PI / 4)) * Math.PI) / 4
            const l = Math.hypot(dx, dy)
            q = [a[0] + (Math.cos(ang) * l), a[1] + (Math.sin(ang) * l)]
        return {"t": "path", "pts": [a, q], "closed": False, "smooth": False, "fill": None, "stroke": P.stroke if P.strokeOn else P.fill, "sw": P.sw}
    bx = boxOf(a, b, shift)
    fill = P.fill if P.fillOn else None
    stroke = strokeFor()
    if t == "rect":
        return {"t": "rect", "x": bx[0], "y": bx[1], "w": bx[2], "h": bx[3], "r": 0, "fill": fill, "stroke": stroke, "sw": P.sw}
    return {"t": "ellipse", "cx": bx[0] + (bx[2] / 2), "cy": bx[1] + (bx[3] / 2), "rx": bx[2] / 2, "ry": bx[3] / 2, "fill": fill, "stroke": stroke, "sw": P.sw}
def vUp(e, d):
    if not d:
        return
    S.preview = ""
    if d.type == "marquee":
        const m = S.marquee
        S.marquee = None
        const x0 = Math.min(m[0], m[2])
        const x1 = Math.max(m[0], m[2])
        const y0 = Math.min(m[1], m[3])
        const y1 = Math.max(m[1], m[3])
        @arrow
        def _cbev63_37(o):
            b = aabb(o)
            return (((b[0] <= x1) and (b[2] >= x0)) and (b[1] <= y1)) and (b[3] >= y0)
        const hit = S.doc.objs.filter(_cbev63_37).map(lambda o: o.id)
        S.sel = [*new Set(S.sel.concat(hit))] if e.shiftKey else hit
        drawUi()
        drawOptsSoon()
        return
    if d.type == "move":
        if not d.moved:
            S.undo.pop()
        else:
            vSaveSoon()
        drawUi()
        return
    if ((d.type == "scale") or (d.type == "rot")) or (d.type == "node"):
        vDirty()
        return
    if d.type == "brush":
        if d.pts.length < 2:
            d.pts.push([d.pts[0][0] + .01, d.pts[0][1]])
        vPush()
        const pts = simplify(d.pts, 0.9 * k1())
        newObj({"t": "path", "pts": pts, "closed": False, "smooth": True, "fill": None, "stroke": P.fill, "sw": P.sw})
        vDirty()
        return
    if d.type == "shape":
        if (not d.b) or (Math.hypot(d.b[0] - d.a[0], d.b[1] - d.a[1]) < 2):
            drawUi()
            return
        vPush()
        const o = newObj(shapeObj(d, e.shiftKey))
        S.sel = [o.id]
        vDirty()
        return
    if d.type == "erase":
        if d.n:
            vSaveSoon()
        else:
            S.undo.pop()
def vDbl(e):
    if S.tool == "poly":
        finishPoly(False)
        return
    if S.tool == "select":
        const o = hitObj(e)
        if o and (o.t == "text"):
            @arrow
            def _cbev63_38(s):
                vPush()
                o.s = s
                vDirty()
            askText(o.s, _cbev63_38)
    if S.tool == "reshape":
        const nd = e.target.closest("[data-node]")
        const o = selObjs()[0]
        if nd:
            const [id, i] = nd.dataset.node.split(":")
            const ob = S.doc.objs.find(lambda x: x.id == id)
            if ob.pts.length > 2:
                vPush()
                ob.pts.splice(+i, 1)
                vDirty()
        elif o and (o.t == "path"):
            const p = ap(inv(o.m), *sp(e))
            let best = 0
            let bd = 1e9
            const n = o.pts.length
            const segs = n if o.closed else (n - 1)
            cfor let i = 0; i < segs; i += 1:
                const a = o.pts[i]
                const b = o.pts[(i + 1) % n]
                const dd = Math.hypot(p[0] - ((a[0] + b[0]) / 2), p[1] - ((a[1] + b[1]) / 2))
                if dd < bd:
                    bd = dd
                    best = i
            vPush()
            o.pts.splice(best + 1, 0, [p[0], p[1]])
            vDirty()
def finishPoly(closed):
    pl = S.poly
    S.poly = None
    if (not pl) or (pl.pts.length < 2):
        drawUi()
        return
    pts = pl.pts.slice()
    if (not closed) and (pts.length > 2):
        const l = pts[pts.length - 1]
        const b = pts[pts.length - 2]
        if Math.hypot(l[0] - b[0], l[1] - b[1]) < 1:
            pts.pop()
    vPush()
    cl = closed or (pts.length > 2)
    o = newObj({"t": "path", "pts": pts, "closed": cl, "smooth": False, "fill": P.fill if (cl and P.fillOn) else None, "stroke": P.stroke if P.strokeOn else (None if cl else P.fill), "sw": P.sw})
    S.sel = [o.id]
    vDirty()
def simplify(pts, tol):
    # Ramer-Douglas-Peucker
    if pts.length < 3:
        return pts
    max = 0
    idx = 0
    a = pts[0]
    b = pts[pts.length - 1]
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    len = Math.hypot(dx, dy) or 1e-9
    cfor let i = 1; i < (pts.length - 1); i += 1:
        const d = Math.abs((((dy * pts[i][0]) - (dx * pts[i][1])) + (b[0] * a[1])) - (b[1] * a[0])) / len
        if d > max:
            max = d
            idx = i
    if max > tol:
        const l = simplify(pts.slice(0, idx + 1), tol)
        const r = simplify(pts.slice(idx), tol)
        return l.slice(0, -1).concat(r)
    return [a, b]
def toPath(o):
    # rectangles and circles become editable points
    m = o.m
    let pts
    smooth = False
    if o.t == "rect":
        pts = [[o.x, o.y], [o.x + o.w, o.y], [o.x + o.w, o.y + o.h], [o.x, o.y + o.h]]
    elif o.t == "ellipse":
        smooth = True
        pts = Array.from({"length": 8}, lambda _, i: [o.cx + (Math.cos((i * Math.PI) / 4) * o.rx), o.cy + (Math.sin((i * Math.PI) / 4) * o.ry)])
    else:
        return
    vPush()
    keep = {"id": o.id, "fill": o.fill, "stroke": o.stroke, "sw": o.sw}
    js(r"""Object.keys(o).forEach((k) => delete o[k]);""")
    Object.assign(o, keep, {"t": "path", "pts": pts, "closed": True, "smooth": smooth, "m": m})
    vDirty()
def vDuplicate():
    sel = selObjs()
    if not sel.length:
        return
    vPush()
    @arrow
    def _cbev63_39(o):
        c = JSON.parse(JSON.stringify(o))
        c.id = newId()
        c.m = mul(T(10, 10), c.m)
        S.doc.objs.push(c)
        return c.id
    S.sel = sel.map(_cbev63_39)
    vDirty()
def vDelete():
    if not S.sel.length:
        return
    vPush()
    S.doc.objs = S.doc.objs.filter(lambda o: not S.sel.includes(o.id))
    S.sel = []
    vDirty()
def vOrder(dir):
    sel = selObjs()
    if not sel.length:
        return
    vPush()
    rest = S.doc.objs.filter(lambda o: not sel.includes(o))
    S.doc.objs = rest.concat(sel) if (dir > 0) else sel.concat(rest)
    vDirty()
def vFlip(h):
    sel = selObjs() if S.sel.length else S.doc.objs
    if not sel.length:
        return
    vPush()
    x0 = 1e9
    x1 = -1e9
    y0 = 1e9
    y1 = -1e9
    @arrow
    def _cbev63_40(o):
        b = aabb(o)
        x0 = Math.min(x0, b[0])
        x1 = Math.max(x1, b[2])
        y0 = Math.min(y0, b[1])
        y1 = Math.max(y1, b[3])
    sel.forEach(_cbev63_40)
    cx = (x0 + x1) / 2
    cy = (y0 + y1) / 2
    W = [-1, 0, 0, 1, 2 * cx, 0] if h else [1, 0, 0, -1, 0, 2 * cy]
    @arrow
    def _cbev63_41(o):
        o.m = mul(W, o.m)
    sel.forEach(_cbev63_41)
    vDirty()
def vSmooth():
    sel = selObjs().filter(lambda o: o.t == "path")
    if not sel.length:
        return E.toast("Pick a line or polygon first!")
    vPush()
    to = not sel[0].smooth
    @arrow
    def _cbev63_42(o):
        o.smooth = to
    sel.forEach(_cbev63_42)
    vDirty()
# ---------- saving ----------
def flush():
    clearTimeout(saveT)
    if not S:
        return
    if S.kind == "raster":
        dropSel(True)
        if S.dirty:
            saveRaster()
        return
    if S.dirty:
        saveVector()
def saveVector():
    c = S.c
    t = S.t
    S.dirty = False
    g = $("#ptcontent")
    bb = None
    if S.doc.objs.length:
        try:
            const b = g.getBBox()
            if b.width or b.height:
                bb = b
        except Exception as e:
            pass
    let vb
    let w
    let h
    let cx
    let cy
    body = S.doc.objs.map(lambda o: objSvg(o, False)).join("")
    if t.isStage:
        vb = [-240, -180, 480, 360]
        w = 480
        h = 360
        cx = 240
        cy = 180
    elif not bb:
        vb = [0, 0, 2, 2]
        w = 2
        h = 2
        cx = 1
        cy = 1
    else:
        const pad = Math.max(2, *S.doc.objs.map(lambda o: (((o.sw or 0) * Math.max(1, Math.hypot(o.m[0], o.m[1]))) / 2) + 2))
        vb = [bb.x - pad, bb.y - pad, bb.width + (2 * pad), bb.height + (2 * pad)]
        w = vb[2]
        h = vb[3]
        cx = S.doc.ox - vb[0]
        cy = S.doc.oy - vb[1]
    c.kind = "vector"
    c.vec = JSON.parse(JSON.stringify(S.doc))
    c.src = toUri(svgDoc(vb, w, h, body))
    c.w = w
    c.h = h
    c.cx = cx
    c.cy = cy
    c.res = 1
    c._img = None
    c._p = None
    @arrow
    def _cbev63_43():
        E.rt.render()
        E.drawSprites()
        drawList()
    E.rt.costumeImage(c).then(_cbev63_43)
    E.changed()
# ---------- bitmap ----------
def rSnap():
    S.undo.push({"d": S.ctx.getImageData(0, 0, PW, PH), "cx": S.cx, "cy": S.cy})
    if S.undo.length > 25:
        S.undo.shift()
    S.redo = []
def rCommit():
    S.dirty = True
    updateCenter()
    clearTimeout(saveT)
    @arrow
    def _cbev63_44():
        if (S and (S.kind == "raster")) and S.rs:
            return
        flush()
    saveT = setTimeout(_cbev63_44, 300)
def rp(e):
    r = $("#ptcv").getBoundingClientRect()
    return [((e.clientX - r.left) / r.width) * PW, ((e.clientY - r.top) / r.height) * PH]
def rStyle(ctx, erase, color):
    ctx.lineCap = "round"
    ctx.lineJoin = "round"
    ctx.lineWidth = Math.max(1, P.sw * 2)
    ctx.strokeStyle = color
    ctx.fillStyle = color
    ctx.globalCompositeOperation = "destination-out" if erase else "source-over"
def rDown(e):
    p = rp(e)
    tl = S.tool
    ctx = S.ctx
    S._cu = 0
    if tl == "pick":
        const d = ctx.getImageData(Math.round(clamp(p[0], 0, PW - 1)), Math.round(clamp(p[1], 0, PH - 1)), 1, 1).data
        if d[3]:
            P.fill = "#" + [d[0], d[1], d[2]].map(lambda x: x.toString(16).padStart(2, "0")).join("")
            P.fillOn = True
            drawOpts()
        return None
    if tl == "center":
        rSnap()
        S.cx = p[0]
        S.cy = p[1]
        rCommit()
        return None
    if tl == "fill":
        rSnap()
        flood(Math.round(p[0]), Math.round(p[1]), P.fill)
        rCommit()
        return None
    if tl == "text":
        @arrow
        def _cbev63_45(s):
            rSnap()
            ctx.save()
            ctx.fillStyle = P.fill
            ctx.font = (("700 " + (P.fsize * 2)) + "px ") + P.font
            ctx.textBaseline = "alphabetic"
            s.split("\n").forEach(lambda l, i: ctx.fillText(l, p[0], p[1] + ((i * P.fsize) * 2.3)))
            ctx.restore()
            rCommit()
        askText("", _cbev63_45)
        return None
    if tl == "select":
        return rSelDown(p)
    rSnap()
    const d = {"type": tl, "a": p, "last": p, "base": ctx.getImageData(0, 0, PW, PH) if ["line", "rect", "ellipse"].includes(tl) else None}
    if (tl == "brush") or (tl == "eraser"):
        ctx.save()
        rStyle(ctx, tl == "eraser", P.fill)
        ctx.beginPath()
        ctx.arc(p[0], p[1], P.sw, 0, 7)
        ctx.fill()
        ctx.restore()
    if tl == "pencil":
        pencil(p, p)
    return d
def pencil(a, b):
    ctx = S.ctx
    n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1])))
    s = Math.max(2, Math.round(P.sw))
    ctx.save()
    ctx.globalCompositeOperation = "source-over"
    ctx.fillStyle = P.fill
    cfor let i = 0; i <= n; i += 1:
        const x = a[0] + (((b[0] - a[0]) * i) / n)
        const y = a[1] + (((b[1] - a[1]) * i) / n)
        ctx.fillRect(Math.round(x - (s / 2)), Math.round(y - (s / 2)), s, s)
    ctx.restore()
def rMove(e, d):
    if not d:
        return
    p = rp(e)
    ctx = S.ctx
    if (d.type == "brush") or (d.type == "eraser"):
        ctx.save()
        rStyle(ctx, d.type == "eraser", P.fill)
        ctx.beginPath()
        ctx.moveTo(d.last[0], d.last[1])
        ctx.lineTo(p[0], p[1])
        ctx.stroke()
        ctx.restore()
        d.last = p
    elif d.type == "pencil":
        pencil(d.last, p)
        d.last = p
    elif d.type == "sel":
        const rs = S.rs
        if rs and (d.mode == "move"):
            if not rs.float:
                liftSel()
            rs.fx = d.fx + (p[0] - d.a[0])
            rs.fy = d.fy + (p[1] - d.a[1])
            drawOverlay()
        elif d.mode == "new":
            S.rs = {"x": Math.min(d.a[0], p[0]), "y": Math.min(d.a[1], p[1]), "w": Math.abs(p[0] - d.a[0]), "h": Math.abs(p[1] - d.a[1]), "float": None}
            S.rs.fx = S.rs.x
            S.rs.fy = S.rs.y
            drawOverlay()
    elif d.base:
        ctx.putImageData(d.base, 0, 0)
        ctx.save()
        const t = d.type
        if t == "line":
            rStyle(ctx, False, P.stroke if P.strokeOn else P.fill)
            ctx.beginPath()
            ctx.moveTo(d.a[0], d.a[1])
            ctx.lineTo(p[0], p[1])
            ctx.stroke()
        else:
            const bx = boxOf(d.a, p, e.shiftKey)
            ctx.beginPath()
            if t == "rect":
                ctx.rect(bx[0], bx[1], bx[2], bx[3])
            else:
                ctx.ellipse(bx[0] + (bx[2] / 2), bx[1] + (bx[3] / 2), bx[2] / 2, bx[3] / 2, 0, 0, 7)
            if P.fillOn:
                ctx.fillStyle = P.fill
                ctx.fill()
            if P.strokeOn:
                rStyle(ctx, False, P.stroke)
                ctx.stroke()
        ctx.restore()
def rUp(e, d):
    if not d:
        return
    if d.type == "sel":
        if (d.mode == "new") and (((not S.rs) or (S.rs.w < 3)) or (S.rs.h < 3)):
            S.rs = None
        drawOverlay()
        return
    rCommit()
def rSelDown(p):
    rs = S.rs
    if (((rs and (p[0] >= rs.fx)) and (p[0] <= (rs.fx + rs.w))) and (p[1] >= rs.fy)) and (p[1] <= (rs.fy + rs.h)):
        if not rs.float:
            rSnap()
        return {"type": "sel", "mode": "move", "a": p, "fx": rs.fx, "fy": rs.fy}
    dropSel()
    return {"type": "sel", "mode": "new", "a": p}
def liftSel():
    rs = S.rs
    if (not rs) or rs.float:
        return
    c = document.createElement("canvas")
    c.width = Math.max(1, Math.round(rs.w))
    c.height = Math.max(1, Math.round(rs.h))
    c.getContext("2d").drawImage($("#ptcv"), Math.round(rs.x), Math.round(rs.y), c.width, c.height, 0, 0, c.width, c.height)
    S.ctx.clearRect(Math.round(rs.x), Math.round(rs.y), c.width, c.height)
    rs.float = c
    rs.w = c.width
    rs.h = c.height
def dropSel(quiet):
    rs = S and S.rs
    if not rs:
        return
    if rs.float:
        S.ctx.drawImage(rs.float, Math.round(rs.fx), Math.round(rs.fy))
        S.dirty = True
    S.rs = None
    drawOverlay()
    if (not quiet) and S.dirty:
        rCommit()
def drawOverlay():
    ov = $("#ptov")
    c = ov.getContext("2d")
    c.clearRect(0, 0, PW, PH)
    rs = S and S.rs
    if not rs:
        return
    if rs.float:
        c.drawImage(rs.float, Math.round(rs.fx), Math.round(rs.fy))
    c.save()
    c.lineWidth = 2
    c.strokeStyle = "#0891b2"
    c.setLineDash([10, 6])
    c.strokeRect(rs.fx, rs.fy, rs.w, rs.h)
    c.restore()
def rFlip(h):
    rs = S.rs
    if rs:
        if not rs.float:
            rSnap()
            liftSel()
        const c = document.createElement("canvas")
        c.width = rs.float.width
        c.height = rs.float.height
        const x = c.getContext("2d")
        x.save()
        if h:
            x.translate(c.width, 0)
            x.scale(-1, 1)
        else:
            x.translate(0, c.height)
            x.scale(1, -1)
        x.drawImage(rs.float, 0, 0)
        x.restore()
        rs.float = c
        drawOverlay()
        return
    rSnap()
    const c = document.createElement("canvas")
    c.width = PW
    c.height = PH
    c.getContext("2d").drawImage($("#ptcv"), 0, 0)
    ctx = S.ctx
    ctx.clearRect(0, 0, PW, PH)
    ctx.save()
    if h:
        ctx.translate(PW, 0)
        ctx.scale(-1, 1)
        S.cx = PW - S.cx
    else:
        ctx.translate(0, PH)
        ctx.scale(1, -1)
        S.cy = PH - S.cy
    ctx.drawImage(c, 0, 0)
    ctx.restore()
    rCommit()
def flood(sx, sy, hex):
    ctx = S.ctx
    img = ctx.getImageData(0, 0, PW, PH)
    d = img.data
    w = PW
    h = PH
    if (((sx < 0) or (sy < 0)) or (sx >= w)) or (sy >= h):
        return
    n = parseInt(hex.slice(1), 16)
    fr = n >> 16
    fg = (n >> 8) & 255
    fb = n & 255
    i0 = ((sy * w) + sx) * 4
    tr = d[i0]
    tg = d[i0 + 1]
    tb = d[i0 + 2]
    ta = d[i0 + 3]
    if (((tr == fr) and (tg == fg)) and (tb == fb)) and (ta == 255):
        return
    same = lambda i: (((Math.abs(d[i] - tr) + Math.abs(d[i + 1] - tg)) + Math.abs(d[i + 2] - tb)) + Math.abs(d[i + 3] - ta)) < 40
    stack = [[sx, sy]]
    while stack.length:
        let [x, y] = stack.pop()
        let i = ((y * w) + x) * 4
        while (x >= 0) and same(i):
            x -= 1
            i -= 4
        x += 1
        i += 4
        let up = False
        let dn = False
        while (x < w) and same(i):
            d[i] = fr
            d[i + 1] = fg
            d[i + 2] = fb
            d[i + 3] = 255
            if y > 0:
                const k = i - (w * 4)
                const ok = same(k)
                if ok and (not up):
                    stack.push([x, y - 1])
                    up = True
                elif not ok:
                    up = False
            if y < (h - 1):
                const k = i + (w * 4)
                const ok = same(k)
                if ok and (not dn):
                    stack.push([x, y + 1])
                    dn = True
                elif not ok:
                    dn = False
            x += 1
            i += 4
    ctx.putImageData(img, 0, 0)
def saveRaster():
    c = S.c
    t = S.t
    S.dirty = False
    ctx = S.ctx
    cv = $("#ptcv")
    del c.vec
    c.kind = "raster"
    if t.isStage:
        const o = document.createElement("canvas")
        o.width = PW
        o.height = PH
        o.getContext("2d").drawImage(cv, 0, 0)
        c.src = o.toDataURL("image/png")
        c.w = 480
        c.h = 360
        c.cx = 240
        c.cy = 180
        c.res = 2
        c._img = None
        c._p = None
        @arrow
        def _cbev63_46():
            E.rt.render()
            E.drawSprites()
            drawList()
        E.rt.costumeImage(c).then(_cbev63_46)
        E.changed()
        return
    b = cropBox()
    if not b:
        c.src = blankSvg()
        c.w = 2
        c.h = 2
        c.cx = 1
        c.cy = 1
        c.res = 1
        c._img = None
        c._p = None
    else:
        const o = document.createElement("canvas")
        o.width = b.w
        o.height = b.h
        o.getContext("2d").putImageData(ctx.getImageData(b.x, b.y, b.w, b.h), 0, 0)
        c.src = o.toDataURL("image/png")
        c.w = b.w / 2
        c.h = b.h / 2
        c.cx = (S.cx - b.x) / 2
        c.cy = (S.cy - b.y) / 2
        c.res = 2
        c._img = None
        c._p = None
    @arrow
    def _cbev63_47():
        E.rt.render()
        E.drawSprites()
        drawList()
    E.rt.costumeImage(c).then(_cbev63_47)
    E.changed()
def cropBox():
    d = S.ctx.getImageData(0, 0, PW, PH).data
    x0 = PW
    y0 = PH
    x1 = -1
    y1 = -1
    cfor let y = 0; y < PH; y += 1:
        cfor let x = 0; x < PW; x += 1:
            if d[(((y * PW) + x) * 4) + 3] > 0:
                if x < x0:
                    x0 = x
                if x > x1:
                    x1 = x
                if y < y0:
                    y0 = y
                if y > y1:
                    y1 = y
    return None if (x1 < 0) else {"x": x0, "y": y0, "w": (x1 - x0) + 1, "h": (y1 - y0) + 1}
# ---------- vector <-> bitmap ----------
async def convert():
    flush()
    if S.kind == "vector":
        # draw the shapes onto the bitmap canvas
        const body = S.doc.objs.map(lambda o: objSvg(o, False)).join("")
        const uri = toUri(svgDoc([-240, -180, 480, 360], PW, PH, body))
        const ox = S.doc.ox
        const oy = S.doc.oy
        @arrow
        def _cbev63_48(res, rej):
            i = new Image()
            i.onload = lambda: res(i)
            i.onerror = rej
            i.src = uri
        const im = await new Promise(_cbev63_48)
        const ctx = S.ctx
        ctx.clearRect(0, 0, PW, PH)
        ctx.drawImage(im, 0, 0, PW, PH)
        S.kind = "raster"
        S.tool = P.rtool
        S.undo = []
        S.redo = []
        S.cx = (PW / 2) if S.t.isStage else ((PW / 2) + (ox * 2))
        S.cy = (PH / 2) if S.t.isStage else ((PH / 2) + (oy * 2))
        S.doc = None
        S.sel = []
        S.dirty = True
        saveRaster()
    else:
        dropSel(True)
        const c = S.c
        const t = S.t
        let obj
        let ox = 0
        let oy = 0
        if ((not S.dirty) and regex("^data:image\\/svg", "").test(c.src)) and (not t.isStage):
            obj = {"t": "image", "x": -c.cx, "y": -c.cy, "w": c.w, "h": c.h, "href": c.src}
        elif t.isStage:
            const o = document.createElement("canvas")
            o.width = PW
            o.height = PH
            o.getContext("2d").drawImage($("#ptcv"), 0, 0)
            obj = {"t": "image", "x": -240, "y": -180, "w": 480, "h": 360, "href": o.toDataURL("image/png")}
        else:
            const b = cropBox()
            if b:
                const o = document.createElement("canvas")
                o.width = b.w
                o.height = b.h
                o.getContext("2d").putImageData(S.ctx.getImageData(b.x, b.y, b.w, b.h), 0, 0)
                obj = {"t": "image", "x": (b.x - (PW / 2)) / 2, "y": (b.y - (PH / 2)) / 2, "w": b.w / 2, "h": b.h / 2, "href": o.toDataURL("image/png")}
            ox = (S.cx - (PW / 2)) / 2
            oy = (S.cy - (PH / 2)) / 2
        S.kind = "vector"
        S.tool = P.vtool
        S.undo = []
        S.redo = []
        S.sel = []
        S.doc = {"objs": [], "ox": ox, "oy": oy}
        if obj:
            obj.id = newId()
            obj.m = ID()
            S.doc.objs.push(obj)
        S.ctx.clearRect(0, 0, PW, PH)
        drawAllUi()
        saveVector()
    drawAllUi()
    drawList()
# ---------- undo, keys, text ----------
def undo():
    if not S:
        return
    if S.kind == "vector":
        if not S.undo.length:
            return
        S.redo.push(JSON.stringify(S.doc))
        S.doc = JSON.parse(S.undo.pop())
        S.sel = S.sel.filter(lambda id: S.doc.objs.some(lambda o: o.id == id))
        vDirty()
        return
    dropSel(True)
    if not S.undo.length:
        return
    u = S.undo.pop()
    S.redo.push({"d": S.ctx.getImageData(0, 0, PW, PH), "cx": S.cx, "cy": S.cy})
    S.ctx.putImageData(u.d, 0, 0)
    S.cx = u.cx
    S.cy = u.cy
    rCommit()
def redo():
    if not S:
        return
    if S.kind == "vector":
        if not S.redo.length:
            return
        S.undo.push(JSON.stringify(S.doc))
        S.doc = JSON.parse(S.redo.pop())
        vDirty()
        return
    dropSel(True)
    if not S.redo.length:
        return
    u = S.redo.pop()
    S.undo.push({"d": S.ctx.getImageData(0, 0, PW, PH), "cx": S.cx, "cy": S.cy})
    S.ctx.putImageData(u.d, 0, 0)
    S.cx = u.cx
    S.cy = u.cy
    rCommit()
clip = None
def onKey(e):
    if ((((not S) or (not E)) or (E.tab != "costumes")) or document.querySelector(".modal-back")) or regex("^(INPUT|TEXTAREA|SELECT)$", "").test((e.target or {}).tagName or ""):
        return
    k = e.key.toLowerCase()
    mod = e.ctrlKey or e.metaKey
    if mod:
        if k == "z":
            e.preventDefault()
            e.stopImmediatePropagation()
            redo() if e.shiftKey else undo()
        elif k == "y":
            e.preventDefault()
            e.stopImmediatePropagation()
            redo()
        elif (k == "d") and (S.kind == "vector"):
            e.preventDefault()
            vDuplicate()
        elif (k == "a") and (S.kind == "vector"):
            e.preventDefault()
            S.sel = S.doc.objs.map(lambda o: o.id)
            drawUi()
        elif ((k == "c") and (S.kind == "raster")) and S.rs:
            const rs = S.rs
            if not rs.float:
                const c = document.createElement("canvas")
                c.width = Math.round(rs.w)
                c.height = Math.round(rs.h)
                c.getContext("2d").drawImage($("#ptcv"), Math.round(rs.x), Math.round(rs.y), c.width, c.height, 0, 0, c.width, c.height)
                clip = c
            else:
                clip = rs.float
        elif ((k == "v") and (S.kind == "raster")) and clip:
            e.preventDefault()
            dropSel()
            rSnap()
            setTool("select")
            S.rs = {"x": 20, "y": 20, "fx": 20, "fy": 20, "w": clip.width, "h": clip.height, "float": clip}
            drawOverlay()
        return
    if (k == "delete") or (k == "backspace"):
        e.preventDefault()
        if S.kind == "vector":
            if S.tool != "reshape":
                vDelete()
        elif S.rs:
            rSnap()
            if not S.rs.float:
                S.ctx.clearRect(Math.round(S.rs.x), Math.round(S.rs.y), Math.round(S.rs.w), Math.round(S.rs.h))
            S.rs = None
            drawOverlay()
            rCommit()
        return
    if k == "escape":
        if S.poly:
            S.poly = None
            drawUi()
        elif S.kind == "vector":
            S.sel = []
            drawUi()
        else:
            dropSel()
        return
    if (k == "enter") and S.poly:
        finishPoly(False)
        return
    if ((S.kind == "vector") and S.sel.length) and k.startsWith("arrow"):
        e.preventDefault()
        const st = 10 if e.shiftKey else 1
        const d = {"arrowleft": [-st, 0], "arrowright": [st, 0], "arrowup": [0, -st], "arrowdown": [0, st]}[k]
        vPush()
        @arrow
        def _cbev63_49(o):
            o.m = mul(T(d[0], d[1]), o.m)
        selObjs().forEach(_cbev63_49)
        vDirty()
        return
    t = tools(S.kind).find(lambda x: x[3] == k)
    if t and (not e.altKey):
        setTool(t[0])
def askText(initial, cb):
    body = document.createElement("div")
    body.className = "form"
    body.innerHTML = "<label>Text<textarea rows=\"3\" maxlength=\"300\" style=\"border:1px solid var(--line);border-radius:9px;padding:8px;font:inherit\"></textarea></label>"
    ta = body.querySelector("textarea")
    ta.value = initial or ""
    @arrow
    def _cbev63_50():
        s = ta.value
        if not s.trim():
            return False
        cb(s)
    E.modal("Add text", body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": _cbev63_50}])
    @arrow
    def _cbev63_51():
        ta.focus()
        ta.select()
    setTimeout(_cbev63_51, 30)
# ---------- costume list and library ----------
def drawList():
    box = $("#costList")
    t = E.target
    if not box:
        return
    box.innerHTML = ""
    @arrow
    def _cbev63_52(c, i):
        d = document.createElement("div")
        d.className = "citem" + (" on" if (i == t.cur) else "")
        d.innerHTML = ((((("<b>" + (i + 1)) + "</b><div class=\"th\"><img alt=\"\" src=\"") + c.src) + "\"></div><span>") + esc(c.name)) + "</span>"
        @arrow
        def _cbev63_53():
            if i != t.cur:
                flush()
                open(i)
                E.drawSprites()
                E.rt.render()
        d.onclick = _cbev63_53
        @arrow
        def _cbev63_54(e):
            e.preventDefault()
            @arrow
            def _cbev63_55():
                flush()
                E.pushUndo()
                n = E.clone(c)
                n.name = uniqueName(t, c.name)
                t.costumes.splice(i + 1, 0, n)
                @arrow
                def _cbev63_56():
                    drawList()
                    E.drawSprites()
                E.rt.preload(t).then(_cbev63_56)
                E.changed()
            @arrow
            def _cbev63_57():
                if t.costumes.length < 2:
                    return
                E.pushUndo()
                S = None
                t.costumes.splice(i, 1)
                t.cur = Math.max(0, Math.min(t.cur, t.costumes.length - 1))
                open(t.cur)
                E.drawSprites()
                E.rt.render()
                E.changed()
            E.ctxMenu(e, [["Duplicate", _cbev63_55], ["Delete", _cbev63_57]])
        d.oncontextmenu = _cbev63_54
        box.appendChild(d)
    t.costumes.forEach(_cbev63_52)
def library():
    flush()
    t = E.target
    body = document.createElement("div")
    body.className = "libgrid"
    L = window.TidepoolLib
    items = L.BACKDROPS.map(lambda d: [d[0], L.svgUri(d[1]), lambda: L.backdrop(d[0])]) if t.isStage else L.SPRITES.flatMap(lambda d: d[1].map(lambda cd: [cd[0], L.costumeOf(cd).src, lambda: L.costumeOf(cd)]))
    @arrow
    def _cbev63_58(it):
        b = document.createElement("button")
        b.className = "libitem" + (" wide" if t.isStage else "")
        b.innerHTML = ((("<img alt=\"\" src=\"" + it[1]) + "\"><span>") + esc(it[0])) + "</span>"
        @arrow
        def _cbev63_59():
            back.remove()
            E.pushUndo()
            c = it[2]()
            c.name = uniqueName(t, c.name)
            t.costumes.push(c)
            t.cur = t.costumes.length - 1
            @arrow
            def _cbev63_60():
                show(E)
                E.drawSprites()
                E.rt.render()
            E.rt.preload(t).then(_cbev63_60)
            E.changed()
        b.onclick = _cbev63_59
        body.appendChild(b)
    items.forEach(_cbev63_58)
    back = E.modal("Choose a backdrop" if t.isStage else "Choose a costume", body, [{"label": "Close"}])
# ---------- sounds ----------
def showSounds(Ed):
    E = Ed
    pane = $("#soundsPane")
    t = E.target
    pane.innerHTML = ((((("<div class=\"sdhead\"><button id=\"sdLib\" class=\"btn ptb\">" + I("images", 16)) + "<span>Library</span></button><button id=\"sdUp\" class=\"btn ptb\">") + I("upload", 16)) + "<span>Upload</span></button><button id=\"sdRec\" class=\"btn ptb\">") + I("mic", 16)) + "<span>Record</span></button></div><div id=\"sdList\"></div>"
    list = $("#sdList")
    if not t.sounds.length:
        list.innerHTML = "<p class=\"hint\">No sounds yet. Pick some from the library, upload a file, or record your own!</p>"
    @arrow
    def _cbev63_61(s, i):
        row = document.createElement("div")
        row.className = "sditem"
        row.innerHTML = ((((("<button class=\"btn play\" aria-label=\"Play\">" + I("play", 16)) + "</button><input type=\"text\" value=\"") + esc(s.name)) + "\" maxlength=\"30\"><button class=\"btn del\" aria-label=\"Delete\">") + I("trash", 16)) + "</button>"
        row.querySelector(".play").onclick = lambda: E.rt.soundBuffer(s).then(lambda b: E.rt.playBuffer(b, t)).catch(lambda: E.toast("That sound could not be played"))
        @arrow
        def _cbev63_62(e):
            s.name = e.target.value or "sound"
            E.changed()
        row.querySelector("input").oninput = _cbev63_62
        @arrow
        def _cbev63_63():
            E.pushUndo()
            t.sounds.splice(i, 1)
            showSounds(E)
            E.changed()
        row.querySelector(".del").onclick = _cbev63_63
        list.appendChild(row)
    t.sounds.forEach(_cbev63_61)
    @arrow
    def _cbev63_64():
        body = document.createElement("div")
        body.className = "libgrid"
        @arrow
        def _cbev63_65(d):
            b = document.createElement("button")
            b.className = "libitem"
            b.innerHTML = ((("<span class=\"snd\">" + I("volume-2", 22)) + "</span><span>") + d[0]) + "</span>"
            @arrow
            def _cbev63_66():
                back.remove()
                E.pushUndo()
                t.sounds.push(window.TidepoolLib.soundOf(d[0]))
                showSounds(E)
                E.changed()
            b.onclick = _cbev63_66
            body.appendChild(b)
        window.TidepoolLib.SOUNDS.forEach(_cbev63_65)
        back = E.modal("Choose a sound", body, [{"label": "Close"}])
    $("#sdLib").onclick = _cbev63_64
    @arrow
    def _cbev63_67():
        inp = document.createElement("input")
        inp.type = "file"
        inp.accept = "audio/*"
        inp.multiple = True
        @arrow
        async def _cbev63_68():
            for f in inp.files:
                if f.size > ((8 * 1024) * 1024):
                    alert(f.name + " is bigger than 8 MB")
                    continue
                @arrow
                def _cbev63_69(r):
                    fr = new FileReader()
                    fr.onload = lambda: r(fr.result)
                    fr.readAsDataURL(f)
                const src = await new Promise(_cbev63_69)
                E.pushUndo()
                t.sounds.push({"name": f.name.replace(regex("\\.[^.]+$", ""), "").slice(0, 24), "src": src})
            showSounds(E)
            E.changed()
        inp.onchange = _cbev63_68
        inp.click()
    $("#sdUp").onclick = _cbev63_67
    $("#sdRec").onclick = record
async def record():
    btn = $("#sdRec")
    if record.rec:
        record.rec.stop()
        return
    try:
        const stream = await navigator.mediaDevices.getUserMedia({"audio": True})
        const rec = new MediaRecorder(stream)
        const chunks = []
        record.rec = rec
        btn.querySelector("span").textContent = "Stop recording"
        btn.classList.add("rec")
        rec.ondataavailable = lambda e: chunks.push(e.data)
        @arrow
        def _cbev63_70():
            stream.getTracks().forEach(lambda x: x.stop())
            record.rec = None
            btn.classList.remove("rec")
            fr = new FileReader()
            @arrow
            def _cbev63_71():
                E.pushUndo()
                n = 1
                while E.target.sounds.some(lambda s: s.name == ("recording" + n)):
                    n += 1
                E.target.sounds.push({"name": "recording" + n, "src": fr.result})
                showSounds(E)
                E.changed()
            fr.onload = _cbev63_71
            fr.readAsDataURL(new Blob(chunks, {"type": rec.mimeType}))
        rec.onstop = _cbev63_70
        rec.start()
    except Exception as e:
        alert("The microphone could not be used: " + e.message)
window.TidepoolPaint = {"show": show, "showSounds": showSounds, "flush": flush, "undo": undo, "redo": redo, "state": lambda: S, "P": P, "convert": convert}
