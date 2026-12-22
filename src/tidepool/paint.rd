# radix: js strict wrap
# Tidepool paint: a vector and bitmap costume editor with a tool bar on the left (one or two columns), plus the Sounds tab.
# Vector costumes keep their shapes (c.vec) and a crisp SVG picture (c.src); bitmap costumes are PNG pictures.
def $(s, r):
    return (r or document).querySelector(s)
PW = 960
PH = 720
# bitmap painting size: twice the stage, so pictures stay sharp
def I(n, s):
    return window.TPIcons.svg(n, s or 18)
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def clamp(v, a, b):
    return Math.max(a, Math.min(b, v))
E = None
S = None
built = False
# choices that stay the same from costume to costume
P = {"fill": "#0ea5e9", "stroke": "#0b3b57", "fillOn": True, "strokeOn": True, "sw": 6, "fsize": 48, "font": "system-ui, sans-serif", "vtool": "select", "rtool": "brush", "zoom": 1}
FONTS = [["Sans", "system-ui, sans-serif"], ["Serif", "Georgia, serif"], ["Mono", "ui-monospace, Menlo, monospace"], ["Rounded", "\"Trebuchet MS\", system-ui, sans-serif"], ["Handwriting", "\"Comic Sans MS\", \"Marker Felt\", cursive"]]
VT = [["select", "pointer", "Select and move (V)", "v"], ["reshape", "spline", "Reshape points (A)", "a"], ["brush", "paintbrush", "Brush (B)", "b"], ["eraser", "eraser", "Eraser: removes the shapes it touches (E)", "e"], ["line", "slash", "Line (L)", "l"], ["rect", "square", "Rectangle (R)", "r"], ["ellipse", "circle", "Circle (O)", "o"], ["poly", "pentagon", "Polygon: click points, double-click to finish (P)", "p"], ["text", "type", "Text (T)", "t"], ["fill", "droplet", "Fill color (F)", "f"], ["pick", "pipette", "Color picker (I)", "i"], ["center", "crosshair", "Set the rotation center (C)", "c"], ["hand", "hand", "Move the view (H)", "h"]]
RT = [["select", "scan", "Select an area (S)", "s"], ["brush", "paintbrush", "Brush (B)", "b"], ["pencil", "pencil", "Pencil with hard edges (N)", "n"], ["eraser", "eraser", "Eraser (E)", "e"], ["line", "slash", "Line (L)", "l"], ["rect", "square", "Rectangle (R)", "r"], ["ellipse", "circle", "Circle (O)", "o"], ["fill", "droplet", "Fill (F)", "f"], ["text", "type", "Text (T)", "t"], ["pick", "pipette", "Color picker (I)", "i"], ["center", "crosshair", "Set the rotation center (C)", "c"], ["hand", "hand", "Move the view (H)", "h"]]
# ---------- small math: matrices [a b c d e f] ----------
def ID():
    return [1, 0, 0, 1, 0, 0]
def mul(m, n):
    return [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]]
def ap(m, x, y):
    return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]
def inv(m):
    d = m[0] * m[3] - m[1] * m[2] or 1e-9
    return [m[3] / d, -m[1] / d, -m[2] / d, m[0] / d, (m[2] * m[5] - m[3] * m[4]) / d, (m[1] * m[4] - m[0] * m[5]) / d]
def T(x, y):
    return [1, 0, 0, 1, x, y]
def isId(m):
    return m[0] == 1 and m[1] == 0 and m[2] == 0 and m[3] == 1 and m[4] == 0 and m[5] == 0
def rotM(a):
    return [Math.cos(a), Math.sin(a), -Math.sin(a), Math.cos(a), 0, 0]
def f3(n):
    return Math.round(n * 1000) / 1000
# ---------- vector objects -> SVG text ----------
def pathD(o):
    p = o.pts
    if not p.length:
        return ""
    if not o.smooth or p.length < 3:
        def map_q(q):
            return f3(q[0]) + " " + f3(q[1])
        return "M" + p.map(map_q).join("L") + ("Z" if o.closed else "")
    n = p.length
    def at(i):
        return p[(i + n) % n] if o.closed else p[clamp(i, 0, n - 1)]
    d = "M" + f3(p[0][0]) + " " + f3(p[0][1])
    segs = n if o.closed else n - 1
    cfor let i = 0; i < segs; i += 1:
        p0 = at(i - 1)
        p1 = at(i)
        p2 = at(i + 1)
        p3 = at(i + 2)
        d += "C" + f3(p1[0] + (p2[0] - p0[0]) / 6) + " " + f3(p1[1] + (p2[1] - p0[1]) / 6) + " " + f3(p2[0] - (p3[0] - p1[0]) / 6) + " " + f3(p2[1] - (p3[1] - p1[1]) / 6) + " " + f3(p2[0]) + " " + f3(p2[1])
    return d + ("Z" if o.closed else "")
def paint(o, hit):
    if hit:
        return " fill=\"none\" stroke=\"rgba(0,0,0,0)\" stroke-width=\"" + Math.max(o.sw or 0, 12) + "\" pointer-events=\"stroke\""
    return " fill=\"" + (o.fill or "none") + "\" stroke=\"" + (o.stroke or "none") + "\"" + (" stroke-width=\"" + (o.sw or 1) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\"" if o.stroke else "")
def shape(o, hit):
    a = paint(o, hit)
    if o.t == "rect":
        return "<rect x=\"" + f3(o.x) + "\" y=\"" + f3(o.y) + "\" width=\"" + f3(o.w) + "\" height=\"" + f3(o.h) + "\" rx=\"" + (o.r or 0) + "\"" + a + "/>"
    if o.t == "ellipse":
        return "<ellipse cx=\"" + f3(o.cx) + "\" cy=\"" + f3(o.cy) + "\" rx=\"" + f3(o.rx) + "\" ry=\"" + f3(o.ry) + "\"" + a + "/>"
    if o.t == "path":
        return "<path d=\"" + pathD(o) + "\"" + a + "/>"
    if o.t == "image":
        return "" if hit else "<image x=\"" + f3(o.x) + "\" y=\"" + f3(o.y) + "\" width=\"" + f3(o.w) + "\" height=\"" + f3(o.h) + "\" xlink:href=\"" + o.href + "\" preserveAspectRatio=\"none\"/>"
    if o.t == "text":
        if hit:
            return ""
        lines = String(o.s).split("\n")
        def map_l(l, i):
            return "<tspan x=\"" + f3(o.x) + "\" dy=\"" + (o.size * 1.15 if i else 0) + "\">" + esc(l or " ") + "</tspan>"
        return "<text x=\"" + f3(o.x) + "\" y=\"" + f3(o.y) + "\" font-size=\"" + o.size + "\" font-family=\"" + esc(o.font) + "\" font-weight=\"700\"" + a + ">" + lines.map(map_l).join("") + "</text>"
    return ""
def objSvg(o, live):
    return "<g" + (" data-id=\"" + o.id + "\"" if live else "") + ("" if isId(o.m) else " transform=\"matrix(" + o.m.map(f3).join(" ") + ")\"") + ">" + shape(o, False) + (shape(o, True) if live else "") + "</g>"
def svgDoc(vb, w, h, body):
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" viewBox=\"" + vb.map(f3).join(" ") + "\" width=\"" + f3(w) + "\" height=\"" + f3(h) + "\">" + body + "</svg>"
def toUri(svg):
    return "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
def newId():
    return "o" + Math.random().toString(36).slice(2, 8)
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
def blankSvg():
    return toUri(svgDoc([0, 0, 2, 2], 2, 2, ""))
def blankVec():
    return {"name": "costume", "src": blankSvg(), "w": 2, "h": 2, "cx": 1, "cy": 1, "res": 1, "kind": "vector", "vec": {"objs": [], "ox": 0, "oy": 0}}
def uniqueName(t, base):
    n = base
    i = 2
    def any_c(c):
        return c.name == n
    while t.costumes.some(any_c):
        n = base + (i++)
    return n
def build(pane):
    pane.innerHTML = "<div class=\"cl\"><div id=\"costList\"></div><div class=\"cladd\"><button id=\"cNew\" class=\"btn ptb\">" + I("paintbrush", 16) + "<span>Paint</span></button><button id=\"cUp\" class=\"btn ptb\">" + I("upload", 16) + "<span>Upload</span></button><button id=\"cLib\" class=\"btn ptb\">" + I("images", 16) + "<span>Library</span></button></div></div>" + "<div class=\"pt\"><div class=\"ptopts\" id=\"ptopts\"></div><div class=\"ptmain\"><div class=\"pttools\" id=\"pttools\"></div><div class=\"ptview\" id=\"ptview\"><div class=\"ptbox\" id=\"ptbox\"><canvas id=\"ptcv\" width=\"" + PW + "\" height=\"" + PH + "\"></canvas><canvas id=\"ptov\" width=\"" + PW + "\" height=\"" + PH + "\"></canvas><svg id=\"ptsvg\" xmlns=\"http://www.w3.org/2000/svg\" xmlns:xlink=\"http://www.w3.org/1999/xlink\" viewBox=\"-240 -180 480 360\"><g id=\"ptcontent\"></g><g id=\"ptui\"></g></svg><div id=\"ptcenter\"></div></div></div></div>" + "<div class=\"ptfoot\"><label>Name <input id=\"ptname\" type=\"text\" maxlength=\"30\"></label><span id=\"ptkind\" class=\"ptkind\"></span></div></div>"
    def onclick_2():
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
    $("#cNew").onclick = onclick_2
    def onclick_3():
        inp = document.createElement("input")
        inp.type = "file"
        inp.accept = "image/*"
        inp.multiple = True
        async def onchange_2():
            flush()
            for f in inp.files:
                try:
                    c = await E.readCostume(f)
                    t = E.target
                    c.name = uniqueName(t, c.name)
                    t.costumes.push(c)
                    t.cur = t.costumes.length - 1
                except Exception as e:
                    alert(e.message)
            def then_2():
                show(E)
                E.drawSprites()
                E.rt.render()
            E.rt.preload(E.target).then(then_2)
            E.changed()
        inp.onchange = onchange_2
        inp.click()
    $("#cUp").onclick = onclick_3
    $("#cLib").onclick = library
    def oninput_2(e):
        if S:
            S.c.name = e.target.value or "costume"
            drawList()
            E.changed()
    $("#ptname").oninput = oninput_2
    bindCanvas()
    window.addEventListener("keydown", onKey, True)
    def fn_2():
        return fit()
    ResizeObserver(fn_2).observe($("#ptview"))
    def on_wheel(e):
        if e.ctrlKey:
            e.preventDefault()
            setZoom(P.zoom * (1.15 if e.deltaY < 0 else 0.87))
    $("#ptview").addEventListener("wheel", on_wheel, {"passive": False})
def fit():
    v = $("#ptview")
    if not v:
        return
    aw = v.clientWidth - 24
    ah = v.clientHeight - 24
    if aw < 50 or ah < 50:
        return
    base = Math.min(aw, ah * 4 / 3)
    box = $("#ptbox")
    box.style.width = Math.round(base * P.zoom) + "px"
    box.style.height = Math.round(base * P.zoom * 3 / 4) + "px"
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
    S = {"t": t, "c": c, "kind": kind, "tool": P.vtool if kind == "vector" else P.rtool, "undo": [], "redo": [], "dirty": False, "sel": [], "doc": None, "cx": PW / 2, "cy": PH / 2, "rs": None, "poly": None}
    def any_x(x):
        return x[0] == S.tool
    if not tools(kind).some(any_x):
        S.tool = tools(kind)[0][0]
    $("#ptname").value = c.name
    cv = $("#ptcv")
    ctx = cv.getContext("2d", {"willReadFrequently": True})
    S.ctx = ctx
    ctx.clearRect(0, 0, PW, PH)
    if kind == "vector":
        S.doc = JSON.parse(JSON.stringify(c.vec))
        def each_o(o):
            o.id = o.id or newId()
            o.m = o.m or ID()
        S.doc.objs.forEach(each_o)
        S.doc.ox = S.doc.ox or 0
        S.doc.oy = S.doc.oy or 0
    else:
        def then_im(im):
            if not S or S.c != c:
                return
            dx = 0 if t.isStage else PW / 2 - c.cx * 2
            dy = 0 if t.isStage else PH / 2 - c.cy * 2
            ctx.drawImage(im, dx, dy, c.w * 2, c.h * 2)
            S.dirty = False
        def on_error():
            pass
        E.rt.costumeImage(c).then(then_im).catch(on_error)
    drawAllUi()
    drawList()
    setTimeout(fit, 0)
def tools(kind):
    def keep_x(x):
        return not (E.target.isStage and x[0] == "center")
    return (VT if kind == "vector" else RT).filter(keep_x)
# ---------- tool bar, options bar ----------
def drawAllUi():
    drawTools()
    drawOpts()
    k = $("#ptkind")
    k.innerHTML = I("spline" if S.kind == "vector" else "image", 14) + (" Vector" if S.kind == "vector" else " Bitmap")
    $("#ptsvg").style.display = "block" if S.kind == "vector" else "none"
    $("#ptcv").style.display = "none" if S.kind == "vector" else "block"
    $("#ptov").style.display = "none" if S.kind == "vector" else "block"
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
    cols = 2 if localStorage.getItem("tidepool_toolcols") == "2" else 1
    box.dataset.cols = cols
    box.innerHTML = ""
    tg = document.createElement("button")
    tg.className = "pttool colbtn"
    tg.title = "Show the tools in one column" if cols == 2 else "Show the tools in two columns"
    tg.setAttribute("aria-label", tg.title)
    tg.innerHTML = I("list" if cols == 2 else "layout-grid", 18)
    def onclick_4():
        localStorage.setItem("tidepool_toolcols", "1" if cols == 2 else "2")
        drawTools()
        fit()
    tg.onclick = onclick_4
    box.appendChild(tg)
    def each_d(d):
        b = document.createElement("button")
        b.className = "pttool" + (" on" if S.tool == d[0] else "")
        b.dataset.t = d[0]
        b.title = d[2]
        b.setAttribute("aria-label", d[2])
        b.innerHTML = I(d[1], 18)
        def onclick_5():
            return setTool(d[0])
        b.onclick = onclick_5
        box.appendChild(b)
    tools(S.kind).forEach(each_d)
def setTool(t):
    if S.kind == "raster":
        dropSel()
    S.tool = t
    if S.kind == "vector":
        P.vtool = t
    else:
        P.rtool = t
    S.poly = None
    def each_b(b):
        return b.classList.toggle("on", b.dataset.t == t)
    document.querySelectorAll(".pttool[data-t]").forEach(each_b)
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
    b.innerHTML = I(icon, 16) + ("<span>" + label + "</span>" if label else "")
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
    no.title = "No " + label.toLowerCase() + " color"
    no.setAttribute("aria-label", no.title)
    no.innerHTML = I("ban", 14)
    def on_input():
        P[key] = c.value
        if not P[onKey]:
            P[onKey] = True
            no.classList.remove("on")
        applyStyle()
    c.addEventListener("input", on_input)
    def on_change():
        if S:
            S._cu = 0
    c.addEventListener("change", on_change)
    def onclick_6():
        P[onKey] = not P[onKey]
        no.classList.toggle("on", not P[onKey])
        if S:
            S._cu = 0
        applyStyle()
    no.onclick = onclick_6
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
    sz.innerHTML = "Width <input type=\"range\" min=\"1\" max=\"80\" value=\"" + P.sw + "\" aria-label=\"Width\"><b>" + P.sw + "</b>"
    def oninput_3(e):
        P.sw = +e.target.value
        sz.querySelector("b").textContent = P.sw
        applyStyle()
    sz.querySelector("input").oninput = oninput_3
    def onchange_3():
        if S:
            S._cu = 0
    sz.querySelector("input").onchange = onchange_3
    box.appendChild(sz)
    if tl == "text":
        f = document.createElement("select")
        f.className = "inp"
        f.setAttribute("aria-label", "Font")
        def each_o_2(o):
            x = document.createElement("option")
            x.value = o[1]
            x.textContent = o[0]
            f.appendChild(x)
        FONTS.forEach(each_o_2)
        f.value = P.font
        def onchange_4():
            P.font = f.value
            applyStyle()
        f.onchange = onchange_4
        box.appendChild(f)
        n = document.createElement("input")
        n.type = "number"
        n.min = 8
        n.max = 400
        n.value = P.fsize
        n.className = "inp num"
        n.title = "Text size"
        n.setAttribute("aria-label", "Text size")
        def oninput_4():
            P.fsize = clamp(+n.value or 48, 8, 400)
            applyStyle()
        n.oninput = oninput_4
        box.appendChild(n)
    def sep():
        s = document.createElement("span")
        s.className = "sep"
        box.appendChild(s)
    sep()
    box.appendChild(opt("undo", "Undo", "Undo (Ctrl+Z)", undo))
    box.appendChild(opt("redo", "Redo", "Redo (Ctrl+Y)", redo))
    sep()
    def flipV(fn):
        b = opt("split", "Flip", "Flip up and down", fn)
        b.querySelector("svg").style.transform = "rotate(90deg)"
        return b
    if v:
        box.appendChild(opt("copy", "Copy", "Duplicate the selected shapes (Ctrl+D)", vDuplicate))
        box.appendChild(opt("trash", "", "Delete the selected shapes (Delete)", vDelete))
        def opt_fn():
            return vOrder(1)
        box.appendChild(opt("arrow-up", "Front", "Bring to front", opt_fn))
        def opt_fn_2():
            return vOrder(-1)
        box.appendChild(opt("arrow-down", "Back", "Send to back", opt_fn_2))
        def opt_fn_3():
            return vFlip(True)
        box.appendChild(opt("split", "Flip", "Flip left and right", opt_fn_3))
        def flip_v_fn():
            return vFlip(False)
        box.appendChild(flipV(flip_v_fn))
        box.appendChild(opt("spline", "Smooth", "Smooth or sharpen the selected line", vSmooth))
    else:
        def opt_fn_4():
            return rFlip(True)
        box.appendChild(opt("split", "Flip", "Flip left and right", opt_fn_4))
        def flip_v_fn_2():
            return rFlip(False)
        box.appendChild(flipV(flip_v_fn_2))
        def opt_fn_5():
            dropSel()
            rSnap()
            S.ctx.clearRect(0, 0, PW, PH)
            rCommit()
        box.appendChild(opt("trash", "Clear", "Clear the whole picture", opt_fn_5))
    sep()
    box.appendChild(opt("image" if v else "spline", "To bitmap" if v else "To vector", "Turn this costume into a bitmap picture" if v else "Turn this costume into a vector shape", convert))
    z = document.createElement("span")
    z.className = "zoomrow"
    def opt_fn_6():
        return setZoom(P.zoom / 1.25)
    def opt_fn_7():
        return setZoom(P.zoom * 1.25)
    def opt_fn_8():
        return setZoom(1)
    z.append(opt("minus", "", "Zoom out", opt_fn_6), Object.assign(document.createElement("b"), {"id": "ptzoom", "textContent": Math.round(P.zoom * 100) + "%"}), opt("plus", "", "Zoom in", opt_fn_7), opt("focus", "", "Fit to window", opt_fn_8))
    box.appendChild(z)
# a change of color or width goes to the selected shapes too
def applyStyle():
    if not S or S.kind != "vector":
        return
    sel = selObjs()
    if not sel.length:
        return
    if not S._cu:
        vPush()
        S._cu = 1
    def each_o_3(o):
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
        const open = o.t == "path" and not o.closed
        o.fill = None if open else (P.fill if P.fillOn else None)
        o.stroke = P.stroke if P.strokeOn else (P.fill if open and P.fillOn else None)
        o.sw = P.sw
    sel.forEach(each_o_3)
    renderVec()
    vSaveSoon()
# ---------- vector: drawing and selecting ----------
def selObjs():
    def keep_o(o):
        return S.sel.includes(o.id)
    return S.doc.objs.filter(keep_o)
def svgEl():
    return $("#ptsvg")
def k1():
    return 480 / (svgEl().getBoundingClientRect().width or 480)
# stage units per screen pixel
def sp(e):
    r = svgEl().getBoundingClientRect()
    return [(e.clientX - r.left) / r.width * 480 - 240, (e.clientY - r.top) / r.height * 360 - 180]
def renderVec():
    def map_o(o):
        return objSvg(o, True)
    $("#ptcontent").innerHTML = S.doc.objs.map(map_o).join("")
    drawUi()
def lbox(o):
    # the shape's box before its matrix is applied
    g = $("#ptcontent").querySelector("[data-id=\"" + o.id + "\"]")
    el = g and g.firstElementChild
    try:
        b = el.getBBox()
        if b.width or b.height:
            return [b.x, b.y, b.x + b.width, b.y + b.height]
    except Exception as e:
        pass
    if o.t == "path":
        def map_p(p):
            return p[0]
        def map_p_2(p):
            return p[1]
        xs = o.pts.map(map_p)
        ys = o.pts.map(map_p_2)
        return [Math.min(*xs), Math.min(*ys), Math.max(*xs), Math.max(*ys)]
    return [0, 0, 1, 1]
def corners(o):
    b = lbox(o)
    def map_p_3(p):
        return ap(o.m, p[0], p[1])
    return [[b[0], b[1]], [b[2], b[1]], [b[2], b[3]], [b[0], b[3]]].map(map_p_3)
def aabb(o):
    def map_p_4(p):
        return p[0]
    def map_p_5(p):
        return p[1]
    c = corners(o)
    xs = c.map(map_p_4)
    ys = c.map(map_p_5)
    return [Math.min(*xs), Math.min(*ys), Math.max(*xs), Math.max(*ys)]
# the frame around the selection: one object keeps its own tilt, several use the screen axes
def frame():
    sel = selObjs()
    if not sel.length:
        return None
    th = Math.atan2(sel[0].m[1], sel[0].m[0]) if sel.length == 1 else 0
    ex = [Math.cos(th), Math.sin(th)]
    ey = [-Math.sin(th), Math.cos(th)]
    u0 = 1e9
    u1 = -1e9
    v0 = 1e9
    v1 = -1e9
    def each_o_4(o):
        def each_p(p):
            u = p[0] * ex[0] + p[1] * ex[1]
            v = p[0] * ey[0] + p[1] * ey[1]
            u0 = Math.min(u0, u)
            u1 = Math.max(u1, u)
            v0 = Math.min(v0, v)
            v1 = Math.max(v1, v)
        return corners(o).forEach(each_p)
    sel.forEach(each_o_4)
    def at_2(a, b):
        return [ex[0] * (u0 + a * (u1 - u0)) + ey[0] * (v0 + b * (v1 - v0)), ex[1] * (u0 + a * (u1 - u0)) + ey[1] * (v0 + b * (v1 - v0))]
    return {"th": th, "ex": ex, "ey": ey, "u0": u0, "v0": v0, "w": u1 - u0, "h": v1 - v0, "at": at_2}
def drawUi():
    ui = $("#ptui")
    if not ui or not S or S.kind != "vector":
        return
    k = k1()
    r = 5 * k
    h = ""
    sel = selObjs()
    if S.tool == "reshape":
        def each_o_5(o):
            if o.t != "path":
                return
            def each_p_2(p, i):
                w = ap(o.m, p[0], p[1])
                h += "<circle data-node=\"" + o.id + ":" + i + "\" cx=\"" + w[0] + "\" cy=\"" + w[1] + "\" r=\"" + r * 1.1 + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"" + 2 * k + "\"/>"
            o.pts.forEach(each_p_2)
        sel.forEach(each_o_5)
    elif sel.length and S.tool == "select":
        f = frame()
        const p = [f.at(0, 0), f.at(1, 0), f.at(1, 1), f.at(0, 1)]
        def map_q_2(q):
            return q.join(",")
        h += "<polygon points=\"" + p.map(map_q_2).join(" ") + "\" fill=\"none\" stroke=\"#0891b2\" stroke-width=\"" + 1.5 * k + "\" stroke-dasharray=\"" + 5 * k + " " + 3 * k + "\" pointer-events=\"none\"/>"
        def each_q(q):
            w = f.at(q[0], q[1])
            h += "<rect data-h=\"" + q.join(",") + "\" x=\"" + (w[0] - r) + "\" y=\"" + (w[1] - r) + "\" width=\"" + 2 * r + "\" height=\"" + 2 * r + "\" rx=\"" + r * .3 + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"" + 1.6 * k + "\"/>"
        [[0, 0], [.5, 0], [1, 0], [1, .5], [1, 1], [.5, 1], [0, 1], [0, .5]].forEach(each_q)
        top = f.at(.5, 0)
        const rp = [top[0] - f.ey[0] * 26 * k, top[1] - f.ey[1] * 26 * k]
        h += "<line x1=\"" + top[0] + "\" y1=\"" + top[1] + "\" x2=\"" + rp[0] + "\" y2=\"" + rp[1] + "\" stroke=\"#0891b2\" stroke-width=\"" + 1.5 * k + "\" pointer-events=\"none\"/><circle data-h=\"rot\" cx=\"" + rp[0] + "\" cy=\"" + rp[1] + "\" r=\"" + r * 1.2 + "\" fill=\"#0891b2\" stroke=\"#fff\" stroke-width=\"" + 1.5 * k + "\"/>"
    if S.marquee:
        m = S.marquee
        h += "<rect x=\"" + Math.min(m[0], m[2]) + "\" y=\"" + Math.min(m[1], m[3]) + "\" width=\"" + Math.abs(m[2] - m[0]) + "\" height=\"" + Math.abs(m[3] - m[1]) + "\" fill=\"rgba(8,145,178,.12)\" stroke=\"#0891b2\" stroke-width=\"" + k + "\" stroke-dasharray=\"" + 4 * k + " " + 3 * k + "\" pointer-events=\"none\"/>"
    if S.poly:
        const p = S.poly.pts.concat([S.poly.hover] if S.poly.hover else [])
        def map_q_3(q):
            return q.join(",")
        def map_q_4(q, i):
            return "<circle cx=\"" + q[0] + "\" cy=\"" + q[1] + "\" r=\"" + (3 if i else 5) * k + "\" fill=\"#fff\" stroke=\"#0891b2\" stroke-width=\"" + k + "\" pointer-events=\"none\"/>"
        h += "<polyline points=\"" + p.map(map_q_3).join(" ") + "\" fill=\"none\" stroke=\"#0891b2\" stroke-width=\"" + 2 * k + "\" stroke-dasharray=\"" + 5 * k + " " + 3 * k + "\" pointer-events=\"none\"/>" + S.poly.pts.map(map_q_4).join("")
    if S.preview:
        h += S.preview
    ui.innerHTML = h
    updateCenter()
def updateCenter():
    m = $("#ptcenter")
    if not m or not S:
        return
    ox = S.doc.ox if S.kind == "vector" else (S.cx - PW / 2) / 2
    oy = S.doc.oy if S.kind == "vector" else (S.cy - PH / 2) / 2
    m.style.left = (ox + 240) / 480 * 100 + "%"
    m.style.top = (oy + 180) / 360 * 100 + "%"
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
def strokeFor():
    return P.stroke if P.strokeOn else None
def hitObj(e):
    g = e.target.closest and e.target.closest("[data-id]")
    def find_o(o):
        return o.id == g.dataset.id
    return S.doc.objs.find(find_o) if g else None
def bindCanvas():
    box = $("#ptbox")
    down = None
    def on_pointerdown(e):
        if not S or e.button > 0:
            return
        if S.tool == "hand":
            v = $("#ptview")
            down = {"hand": True, "x": e.clientX, "y": e.clientY, "sl": v.scrollLeft, "st": v.scrollTop}
            box.setPointerCapture(e.pointerId)
            return
        box.setPointerCapture(e.pointerId)
        down = vDown(e) if S.kind == "vector" else rDown(e)
    box.addEventListener("pointerdown", on_pointerdown)
    def on_pointermove(e):
        if not S:
            return
        if down and down.hand:
            v = $("#ptview")
            v.scrollLeft = down.sl - (e.clientX - down.x)
            v.scrollTop = down.st - (e.clientY - down.y)
            return
        if S.kind == "vector":
            vMove(e, down)
        else:
            rMove(e, down)
    box.addEventListener("pointermove", on_pointermove)
    def up(e):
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
    box.addEventListener("pointerup", up)
    box.addEventListener("pointercancel", up)
    def on_dblclick(e):
        if S and S.kind == "vector":
            vDbl(e)
    box.addEventListener("dblclick", on_dblclick)
def vDown(e):
    p = sp(e)
    tool = S.tool
    k = k1()
    S._cu = 0
    if tool == "select" or tool == "reshape":
        hd = e.target.closest("[data-h]")
        nd = e.target.closest("[data-node]")
        if hd:
            const f = frame()
            key = hd.dataset.h
            vPush()
            def map_o_2(o):
                return [o, o.m.slice()]
            orig = selObjs().map(map_o_2)
            if key == "rot":
                const c = f.at(.5, .5)
                return {"type": "rot", "f": f, "c": c, "a0": Math.atan2(p[1] - c[1], p[0] - c[0]), "orig": orig}
            q = key.split(",").map(Number)
            return {"type": "scale", "f": f, "u": q[0], "v": q[1], "A": f.at(1 - q[0], 1 - q[1]), "orig": orig}
        if nd:
            const [id, i] = nd.dataset.node.split(":")
            def find_x(x):
                return x.id == id
            const o = S.doc.objs.find(find_x)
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
                def keep_x_2(x):
                    return x != o.id
                S.sel = S.sel.filter(keep_x_2) if S.sel.includes(o.id) else S.sel.concat(o.id)
            elif not S.sel.includes(o.id):
                S.sel = [o.id]
            drawOptsSoon()
            vPush()
            drawUi()
            def map_x(x):
                return [x, x.m.slice()]
            return {"type": "move", "p": p, "orig": selObjs().map(map_x), "moved": False}
        if not e.shiftKey:
            S.sel = []
        S.marquee = [p[0], p[1], p[0], p[1]]
        drawUi()
        return {"type": "marquee"}
    if tool == "brush":
        return {"type": "brush", "pts": [p]}
    if tool == "line" or tool == "rect" or tool == "ellipse":
        return {"type": "shape", "a": p}
    if tool == "eraser":
        vPush()
        d = {"type": "erase", "n": 0}
        eraseAt(e, d)
        return d
    if tool == "poly":
        if not S.poly:
            S.poly = {"pts": [p], "hover": None}
        else:
            const f = S.poly.pts[0]
            if S.poly.pts.length > 2 and Math.hypot(p[0] - f[0], p[1] - f[1]) < 8 * k:
                finishPoly(True)
                return None
            S.poly.pts.push(p)
        drawUi()
        return None
    if tool == "text":
        const o = hitObj(e)
        def ask_text_fn_s(s):
            vPush()
            if o and o.t == "text":
                o.s = s
            else:
                n = newObj({"t": "text", "x": p[0], "y": p[1], "s": s, "size": P.fsize, "font": P.font, "fill": P.fill if P.fillOn else "#000000", "stroke": None, "sw": 1})
                S.sel = [n.id]
            vDirty()
        askText(o.s if o and o.t == "text" else "", ask_text_fn_s)
        return None
    if tool == "fill":
        const o = hitObj(e)
        if o and o.t != "image":
            vPush()
            const open = o.t == "path" and not o.closed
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
    def later():
        o = selObjs()[0]
        if o and o.t != "image":
            if o.fill:
                P.fill = o.fill
                P.fillOn = True
            elif o.t != "path" or o.closed:
                P.fillOn = False
            if o.stroke:
                P.stroke = o.stroke
                P.strokeOn = True
            if o.sw:
                P.sw = clamp(o.sw, 1, 80)
            drawOpts()
    optT = setTimeout(later, 0)
def eraseAt(e, d):
    els = document.elementsFromPoint(e.clientX, e.clientY)
    for el in els:
        const g = el.closest and el.closest("[data-id]")
        if g:
            def find_index_o(o):
                return o.id == g.dataset.id
            i = S.doc.objs.findIndex(find_index_o)
            if i >= 0:
                S.doc.objs.splice(i, 1)
                def keep_x_3(x):
                    return x != g.dataset.id
                S.sel = S.sel.filter(keep_x_3)
                d.n += 1
                renderVec()
            break
def vMove(e, d):
    if S.tool == "poly" and S.poly:
        S.poly.hover = sp(e)
        drawUi()
        return
    if not d:
        return
    p = sp(e)
    k = k1()
    if d.type == "move":
        dx = p[0] - d.p[0]
        dy = p[1] - d.p[1]
        if not d.moved and Math.hypot(dx, dy) < 3 * k:
            return
        d.moved = True
        if e.shiftKey:
            if Math.abs(dx) > Math.abs(dy):
                dy = 0
            else:
                dx = 0
        def each([o, m]):
            o.m = mul(T(dx, dy), m)
        d.orig.forEach(each)
        renderVec()
    elif d.type == "scale":
        f = d.f
        A = d.A
        O = f.at(0, 0)
        pu = (p[0] - O[0]) * f.ex[0] + (p[1] - O[1]) * f.ex[1] + f.u0 * 0
        pv = (p[0] - O[0]) * f.ey[0] + (p[1] - O[1]) * f.ey[1]
        au = (1 - d.u) * f.w
        av = (1 - d.v) * f.h
        su = 1 if d.u == .5 else (pu - au) / ((2 * d.u - 1) * f.w or 1)
        sv = 1 if d.v == .5 else (pv - av) / ((2 * d.v - 1) * f.h or 1)
        if e.shiftKey and d.u != .5 and d.v != .5:
            s = Math.max(Math.abs(su), Math.abs(sv))
            su = Math.sign(su or 1) * s
            sv = Math.sign(sv or 1) * s
        if Math.abs(su) < .02:
            su = .02
        if Math.abs(sv) < .02:
            sv = .02
        const R = rotM(f.th)
        const W = mul(T(A[0], A[1]), mul(R, mul([su, 0, 0, sv, 0, 0], mul(inv(R), T(-A[0], -A[1])))))
        def each_2([o, m]):
            o.m = mul(W, m)
        d.orig.forEach(each_2)
        renderVec()
    elif d.type == "rot":
        a = Math.atan2(p[1] - d.c[1], p[0] - d.c[0]) - d.a0
        if e.shiftKey:
            a = Math.round(a / (Math.PI / 12)) * Math.PI / 12
        const R = rotM(a)
        const W = mul(T(d.c[0], d.c[1]), mul(R, T(-d.c[0], -d.c[1])))
        def each_3([o, m]):
            o.m = mul(W, m)
        d.orig.forEach(each_3)
        renderVec()
    elif d.type == "node":
        q = ap(inv(d.o.m), p[0], p[1])
        d.o.pts[d.i] = [q[0], q[1]]
        renderVec()
    elif d.type == "marquee":
        S.marquee[2] = p[0]
        S.marquee[3] = p[1]
        drawUi()
    elif d.type == "brush":
        l = d.pts[d.pts.length - 1]
        if Math.hypot(p[0] - l[0], p[1] - l[1]) > 0.8 * k:
            d.pts.push(p)
            def map_q_5(q):
                return q.join(" ")
            S.preview = "<path d=\"M" + d.pts.map(map_q_5).join("L") + "\" fill=\"none\" stroke=\"" + P.fill + "\" stroke-width=\"" + P.sw + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" pointer-events=\"none\"/>"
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
        m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0))
        x1 = x0 + (m if x1 >= x0 else -m)
        y1 = y0 + (m if y1 >= y0 else -m)
    return [Math.min(x0, x1), Math.min(y0, y1), Math.abs(x1 - x0), Math.abs(y1 - y0)]
def shapeObj(d, shift):
    t = S.tool
    a = d.a
    b = d.b or d.a
    if t == "line":
        q = b
        if shift:
            dx = b[0] - a[0]
            dy = b[1] - a[1]
            ang = Math.round(Math.atan2(dy, dx) / (Math.PI / 4)) * Math.PI / 4
            l = Math.hypot(dx, dy)
            q = [a[0] + Math.cos(ang) * l, a[1] + Math.sin(ang) * l]
        return {"t": "path", "pts": [a, q], "closed": False, "smooth": False, "fill": None, "stroke": P.stroke if P.strokeOn else P.fill, "sw": P.sw}
    bx = boxOf(a, b, shift)
    fill = P.fill if P.fillOn else None
    stroke = strokeFor()
    if t == "rect":
        return {"t": "rect", "x": bx[0], "y": bx[1], "w": bx[2], "h": bx[3], "r": 0, "fill": fill, "stroke": stroke, "sw": P.sw}
    return {"t": "ellipse", "cx": bx[0] + bx[2] / 2, "cy": bx[1] + bx[3] / 2, "rx": bx[2] / 2, "ry": bx[3] / 2, "fill": fill, "stroke": stroke, "sw": P.sw}
def vUp(e, d):
    if not d:
        return
    S.preview = ""
    if d.type == "marquee":
        m = S.marquee
        S.marquee = None
        x0 = Math.min(m[0], m[2])
        x1 = Math.max(m[0], m[2])
        y0 = Math.min(m[1], m[3])
        y1 = Math.max(m[1], m[3])
        def keep_o_2(o):
            b = aabb(o)
            return b[0] <= x1 and b[2] >= x0 and b[1] <= y1 and b[3] >= y0
        def map_o_3(o):
            return o.id
        hit = S.doc.objs.filter(keep_o_2).map(map_o_3)
        S.sel = [*Set(S.sel.concat(hit))] if e.shiftKey else hit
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
    if d.type == "scale" or d.type == "rot" or d.type == "node":
        vDirty()
        return
    if d.type == "brush":
        if d.pts.length < 2:
            d.pts.push([d.pts[0][0] + .01, d.pts[0][1]])
        vPush()
        pts = simplify(d.pts, 0.9 * k1())
        newObj({"t": "path", "pts": pts, "closed": False, "smooth": True, "fill": None, "stroke": P.fill, "sw": P.sw})
        vDirty()
        return
    if d.type == "shape":
        if not d.b or Math.hypot(d.b[0] - d.a[0], d.b[1] - d.a[1]) < 2:
            drawUi()
            return
        vPush()
        o = newObj(shapeObj(d, e.shiftKey))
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
        if o and o.t == "text":
            def ask_text_fn_s_2(s):
                vPush()
                o.s = s
                vDirty()
            askText(o.s, ask_text_fn_s_2)
    if S.tool == "reshape":
        nd = e.target.closest("[data-node]")
        const o = selObjs()[0]
        if nd:
            const [id, i] = nd.dataset.node.split(":")
            def find_x_2(x):
                return x.id == id
            ob = S.doc.objs.find(find_x_2)
            if ob.pts.length > 2:
                vPush()
                ob.pts.splice(+i, 1)
                vDirty()
        elif o and o.t == "path":
            p = ap(inv(o.m), *sp(e))
            best = 0
            bd = 1e9
            n = o.pts.length
            segs = n if o.closed else n - 1
            cfor let i = 0; i < segs; i += 1:
                a = o.pts[i]
                b = o.pts[(i + 1) % n]
                dd = Math.hypot(p[0] - (a[0] + b[0]) / 2, p[1] - (a[1] + b[1]) / 2)
                if dd < bd:
                    bd = dd
                    best = i
            vPush()
            o.pts.splice(best + 1, 0, [p[0], p[1]])
            vDirty()
def finishPoly(closed):
    pl = S.poly
    S.poly = None
    if not pl or pl.pts.length < 2:
        drawUi()
        return
    pts = pl.pts.slice()
    if not closed and pts.length > 2:
        l = pts[pts.length - 1]
        b = pts[pts.length - 2]
        if Math.hypot(l[0] - b[0], l[1] - b[1]) < 1:
            pts.pop()
    vPush()
    cl = closed or pts.length > 2
    o = newObj({"t": "path", "pts": pts, "closed": cl, "smooth": False, "fill": P.fill if cl and P.fillOn else None, "stroke": P.stroke if P.strokeOn else (None if cl else P.fill), "sw": P.sw})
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
    cfor let i = 1; i < pts.length - 1; i += 1:
        d = Math.abs(dy * pts[i][0] - dx * pts[i][1] + b[0] * a[1] - b[1] * a[0]) / len
        if d > max:
            max = d
            idx = i
    if max > tol:
        l = simplify(pts.slice(0, idx + 1), tol)
        r = simplify(pts.slice(idx), tol)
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
        def from_fn(_, i):
            return [o.cx + Math.cos(i * Math.PI / 4) * o.rx, o.cy + Math.sin(i * Math.PI / 4) * o.ry]
        pts = Array.from({"length": 8}, from_fn)
    else:
        return
    vPush()
    keep = {"id": o.id, "fill": o.fill, "stroke": o.stroke, "sw": o.sw}
    def each_k(k):
        return js("delete o[k]")
    Object.keys(o).forEach(each_k)
    Object.assign(o, keep, {"t": "path", "pts": pts, "closed": True, "smooth": smooth, "m": m})
    vDirty()
def vDuplicate():
    sel = selObjs()
    if not sel.length:
        return
    vPush()
    def map_o_4(o):
        c = JSON.parse(JSON.stringify(o))
        c.id = newId()
        c.m = mul(T(10, 10), c.m)
        S.doc.objs.push(c)
        return c.id
    S.sel = sel.map(map_o_4)
    vDirty()
def vDelete():
    if not S.sel.length:
        return
    vPush()
    def keep_o_3(o):
        return not S.sel.includes(o.id)
    S.doc.objs = S.doc.objs.filter(keep_o_3)
    S.sel = []
    vDirty()
def vOrder(dir):
    sel = selObjs()
    if not sel.length:
        return
    vPush()
    def keep_o_4(o):
        return not sel.includes(o)
    rest = S.doc.objs.filter(keep_o_4)
    S.doc.objs = rest.concat(sel) if dir > 0 else sel.concat(rest)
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
    def each_o_6(o):
        b = aabb(o)
        x0 = Math.min(x0, b[0])
        x1 = Math.max(x1, b[2])
        y0 = Math.min(y0, b[1])
        y1 = Math.max(y1, b[3])
    sel.forEach(each_o_6)
    cx = (x0 + x1) / 2
    cy = (y0 + y1) / 2
    W = [-1, 0, 0, 1, 2 * cx, 0] if h else [1, 0, 0, -1, 0, 2 * cy]
    def each_o_7(o):
        o.m = mul(W, o.m)
    sel.forEach(each_o_7)
    vDirty()
def vSmooth():
    def keep_o_5(o):
        return o.t == "path"
    sel = selObjs().filter(keep_o_5)
    if not sel.length:
        return E.toast("Pick a line or polygon first!")
    vPush()
    to = not sel[0].smooth
    def each_o_8(o):
        o.smooth = to
    sel.forEach(each_o_8)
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
            b = g.getBBox()
            if b.width or b.height:
                bb = b
        except Exception as e:
            pass
    let vb
    let w
    let h
    let cx
    let cy
    def map_o_5(o):
        return objSvg(o, False)
    body = S.doc.objs.map(map_o_5).join("")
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
        def map_o_6(o):
            return (o.sw or 0) * Math.max(1, Math.hypot(o.m[0], o.m[1])) / 2 + 2
        pad = Math.max(2, *S.doc.objs.map(map_o_6))
        vb = [bb.x - pad, bb.y - pad, bb.width + 2 * pad, bb.height + 2 * pad]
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
    def then_3():
        E.rt.render()
        E.drawSprites()
        drawList()
    E.rt.costumeImage(c).then(then_3)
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
    def later_2():
        if S and S.kind == "raster" and S.rs:
            return
        flush()
    saveT = setTimeout(later_2, 300)
def rp(e):
    r = $("#ptcv").getBoundingClientRect()
    return [(e.clientX - r.left) / r.width * PW, (e.clientY - r.top) / r.height * PH]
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
            def map_x_2(x):
                return x.toString(16).padStart(2, "0")
            P.fill = "#" + [d[0], d[1], d[2]].map(map_x_2).join("")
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
        def ask_text_fn_s_3(s):
            rSnap()
            ctx.save()
            ctx.fillStyle = P.fill
            ctx.font = "700 " + P.fsize * 2 + "px " + P.font
            ctx.textBaseline = "alphabetic"
            def each_l(l, i):
                return ctx.fillText(l, p[0], p[1] + i * P.fsize * 2.3)
            s.split("\n").forEach(each_l)
            ctx.restore()
            rCommit()
        askText("", ask_text_fn_s_3)
        return None
    if tl == "select":
        return rSelDown(p)
    rSnap()
    const d = {"type": tl, "a": p, "last": p, "base": ctx.getImageData(0, 0, PW, PH) if ["line", "rect", "ellipse"].includes(tl) else None}
    if tl == "brush" or tl == "eraser":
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
        x = a[0] + (b[0] - a[0]) * i / n
        y = a[1] + (b[1] - a[1]) * i / n
        ctx.fillRect(Math.round(x - s / 2), Math.round(y - s / 2), s, s)
    ctx.restore()
def rMove(e, d):
    if not d:
        return
    p = rp(e)
    ctx = S.ctx
    if d.type == "brush" or d.type == "eraser":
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
        rs = S.rs
        if rs and d.mode == "move":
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
        t = d.type
        if t == "line":
            rStyle(ctx, False, P.stroke if P.strokeOn else P.fill)
            ctx.beginPath()
            ctx.moveTo(d.a[0], d.a[1])
            ctx.lineTo(p[0], p[1])
            ctx.stroke()
        else:
            bx = boxOf(d.a, p, e.shiftKey)
            ctx.beginPath()
            if t == "rect":
                ctx.rect(bx[0], bx[1], bx[2], bx[3])
            else:
                ctx.ellipse(bx[0] + bx[2] / 2, bx[1] + bx[3] / 2, bx[2] / 2, bx[3] / 2, 0, 0, 7)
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
        if d.mode == "new" and (not S.rs or S.rs.w < 3 or S.rs.h < 3):
            S.rs = None
        drawOverlay()
        return
    rCommit()
def rSelDown(p):
    rs = S.rs
    if rs and p[0] >= rs.fx and p[0] <= rs.fx + rs.w and p[1] >= rs.fy and p[1] <= rs.fy + rs.h:
        if not rs.float:
            rSnap()
        return {"type": "sel", "mode": "move", "a": p, "fx": rs.fx, "fy": rs.fy}
    dropSel()
    return {"type": "sel", "mode": "new", "a": p}
def liftSel():
    rs = S.rs
    if not rs or rs.float:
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
    if not quiet and S.dirty:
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
        x = c.getContext("2d")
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
    if sx < 0 or sy < 0 or sx >= w or sy >= h:
        return
    n = parseInt(hex.slice(1), 16)
    fr = n >> 16
    fg = n >> 8 & 255
    fb = n & 255
    i0 = (sy * w + sx) * 4
    tr = d[i0]
    tg = d[i0 + 1]
    tb = d[i0 + 2]
    ta = d[i0 + 3]
    if tr == fr and tg == fg and tb == fb and ta == 255:
        return
    def same(i):
        return Math.abs(d[i] - tr) + Math.abs(d[i + 1] - tg) + Math.abs(d[i + 2] - tb) + Math.abs(d[i + 3] - ta) < 40
    stack = [[sx, sy]]
    while stack.length:
        let [x, y] = stack.pop()
        let i = (y * w + x) * 4
        while x >= 0 and same(i):
            x -= 1
            i -= 4
        x += 1
        i += 4
        up = False
        dn = False
        while x < w and same(i):
            d[i] = fr
            d[i + 1] = fg
            d[i + 2] = fb
            d[i + 3] = 255
            if y > 0:
                const k = i - w * 4
                const ok = same(k)
                if ok and not up:
                    stack.push([x, y - 1])
                    up = True
                elif not ok:
                    up = False
            if y < h - 1:
                const k = i + w * 4
                const ok = same(k)
                if ok and not dn:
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
        def then_4():
            E.rt.render()
            E.drawSprites()
            drawList()
        E.rt.costumeImage(c).then(then_4)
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
    def then_5():
        E.rt.render()
        E.drawSprites()
        drawList()
    E.rt.costumeImage(c).then(then_5)
    E.changed()
def cropBox():
    d = S.ctx.getImageData(0, 0, PW, PH).data
    x0 = PW
    y0 = PH
    x1 = -1
    y1 = -1
    cfor let y = 0; y < PH; y += 1:
        cfor let x = 0; x < PW; x += 1:
            if d[(y * PW + x) * 4 + 3] > 0:
                if x < x0:
                    x0 = x
                if x > x1:
                    x1 = x
                if y < y0:
                    y0 = y
                if y > y1:
                    y1 = y
    return None if x1 < 0 else {"x": x0, "y": y0, "w": x1 - x0 + 1, "h": y1 - y0 + 1}
# ---------- vector <-> bitmap ----------
async def convert():
    flush()
    if S.kind == "vector":
        # draw the shapes onto the bitmap canvas
        def map_o_7(o):
            return objSvg(o, False)
        body = S.doc.objs.map(map_o_7).join("")
        uri = toUri(svgDoc([-240, -180, 480, 360], PW, PH, body))
        const ox = S.doc.ox
        const oy = S.doc.oy
        def fn_res(res, rej):
            i = Image()
            def onload_2():
                return res(i)
            i.onload = onload_2
            i.onerror = rej
            i.src = uri
        im = await Promise(fn_res)
        ctx = S.ctx
        ctx.clearRect(0, 0, PW, PH)
        ctx.drawImage(im, 0, 0, PW, PH)
        S.kind = "raster"
        S.tool = P.rtool
        S.undo = []
        S.redo = []
        S.cx = PW / 2 if S.t.isStage else PW / 2 + ox * 2
        S.cy = PH / 2 if S.t.isStage else PH / 2 + oy * 2
        S.doc = None
        S.sel = []
        S.dirty = True
        saveRaster()
    else:
        dropSel(True)
        c = S.c
        t = S.t
        let obj
        let ox = 0
        let oy = 0
        if not S.dirty and regex(r"^data:image\/svg", "").test(c.src) and not t.isStage:
            obj = {"t": "image", "x": -c.cx, "y": -c.cy, "w": c.w, "h": c.h, "href": c.src}
        elif t.isStage:
            const o = document.createElement("canvas")
            o.width = PW
            o.height = PH
            o.getContext("2d").drawImage($("#ptcv"), 0, 0)
            obj = {"t": "image", "x": -240, "y": -180, "w": 480, "h": 360, "href": o.toDataURL("image/png")}
        else:
            b = cropBox()
            if b:
                const o = document.createElement("canvas")
                o.width = b.w
                o.height = b.h
                o.getContext("2d").putImageData(S.ctx.getImageData(b.x, b.y, b.w, b.h), 0, 0)
                obj = {"t": "image", "x": (b.x - PW / 2) / 2, "y": (b.y - PH / 2) / 2, "w": b.w / 2, "h": b.h / 2, "href": o.toDataURL("image/png")}
            ox = (S.cx - PW / 2) / 2
            oy = (S.cy - PH / 2) / 2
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
        def keep_id(id):
            def any_o(o):
                return o.id == id
            return S.doc.objs.some(any_o)
        S.sel = S.sel.filter(keep_id)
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
    if not S or not E or E.tab != "costumes" or document.querySelector(".modal-back") or regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test((e.target or {}).tagName or ""):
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
        elif k == "d" and S.kind == "vector":
            e.preventDefault()
            vDuplicate()
        elif k == "a" and S.kind == "vector":
            e.preventDefault()
            def map_o_8(o):
                return o.id
            S.sel = S.doc.objs.map(map_o_8)
            drawUi()
        elif k == "c" and S.kind == "raster" and S.rs:
            rs = S.rs
            if not rs.float:
                c = document.createElement("canvas")
                c.width = Math.round(rs.w)
                c.height = Math.round(rs.h)
                c.getContext("2d").drawImage($("#ptcv"), Math.round(rs.x), Math.round(rs.y), c.width, c.height, 0, 0, c.width, c.height)
                clip = c
            else:
                clip = rs.float
        elif k == "v" and S.kind == "raster" and clip:
            e.preventDefault()
            dropSel()
            rSnap()
            setTool("select")
            S.rs = {"x": 20, "y": 20, "fx": 20, "fy": 20, "w": clip.width, "h": clip.height, "float": clip}
            drawOverlay()
        return
    if k == "delete" or k == "backspace":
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
    if k == "enter" and S.poly:
        finishPoly(False)
        return
    if S.kind == "vector" and S.sel.length and k.startsWith("arrow"):
        e.preventDefault()
        st = 10 if e.shiftKey else 1
        d = {"arrowleft": [-st, 0], "arrowright": [st, 0], "arrowup": [0, -st], "arrowdown": [0, st]}[k]
        vPush()
        def each_o_9(o):
            o.m = mul(T(d[0], d[1]), o.m)
        selObjs().forEach(each_o_9)
        vDirty()
        return
    def find_x_3(x):
        return x[3] == k
    t = tools(S.kind).find(find_x_3)
    if t and not e.altKey:
        setTool(t[0])
def askText(initial, cb):
    body = document.createElement("div")
    body.className = "form"
    body.innerHTML = "<label>Text<textarea rows=\"3\" maxlength=\"300\" style=\"border:1px solid var(--line);border-radius:9px;padding:8px;font:inherit\"></textarea></label>"
    ta = body.querySelector("textarea")
    ta.value = initial or ""
    def run_2():
        s = ta.value
        if not s.trim():
            return False
        cb(s)
    E.modal("Add text", body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": run_2}])
    def later_3():
        ta.focus()
        ta.select()
    setTimeout(later_3, 30)
# ---------- costume list and library ----------
def drawList():
    box = $("#costList")
    t = E.target
    if not box:
        return
    box.innerHTML = ""
    def each_c(c, i):
        d = document.createElement("div")
        d.className = "citem" + (" on" if i == t.cur else "")
        d.innerHTML = "<b>" + (i + 1) + "</b><div class=\"th\"><img alt=\"\" src=\"" + c.src + "\"></div><span>" + esc(c.name) + "</span>"
        def onclick_7():
            if i != t.cur:
                flush()
                open(i)
                E.drawSprites()
                E.rt.render()
        d.onclick = onclick_7
        def oncontextmenu_2(e):
            e.preventDefault()
            def fn_3():
                flush()
                E.pushUndo()
                n = E.clone(c)
                n.name = uniqueName(t, c.name)
                t.costumes.splice(i + 1, 0, n)
                def then_6():
                    drawList()
                    E.drawSprites()
                E.rt.preload(t).then(then_6)
                E.changed()
            def fn_4():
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
            E.ctxMenu(e, [["Duplicate", fn_3], ["Delete", fn_4]])
        d.oncontextmenu = oncontextmenu_2
        box.appendChild(d)
    t.costumes.forEach(each_c)
def library():
    flush()
    t = E.target
    body = document.createElement("div")
    body.className = "libgrid"
    L = window.TidepoolLib
    def map_d(d):
        def fn_5():
            return L.backdrop(d[0])
        return [d[0], L.svgUri(d[1]), fn_5]
    def flat_map_d(d):
        def map_cd(cd):
            def fn_6():
                return L.costumeOf(cd)
            return [cd[0], L.costumeOf(cd).src, fn_6]
        return d[1].map(map_cd)
    items = L.BACKDROPS.map(map_d) if t.isStage else L.SPRITES.flatMap(flat_map_d)
    def each_it(it):
        b = document.createElement("button")
        b.className = "libitem" + (" wide" if t.isStage else "")
        b.innerHTML = "<img alt=\"\" src=\"" + it[1] + "\"><span>" + esc(it[0]) + "</span>"
        def onclick_8():
            back.remove()
            E.pushUndo()
            c = it[2]()
            c.name = uniqueName(t, c.name)
            t.costumes.push(c)
            t.cur = t.costumes.length - 1
            def then_7():
                show(E)
                E.drawSprites()
                E.rt.render()
            E.rt.preload(t).then(then_7)
            E.changed()
        b.onclick = onclick_8
        body.appendChild(b)
    items.forEach(each_it)
    back = E.modal("Choose a backdrop" if t.isStage else "Choose a costume", body, [{"label": "Close"}])
# ---------- sounds ----------
def showSounds(Ed):
    E = Ed
    pane = $("#soundsPane")
    t = E.target
    pane.innerHTML = "<div class=\"sdhead\"><button id=\"sdLib\" class=\"btn ptb\">" + I("images", 16) + "<span>Library</span></button><button id=\"sdUp\" class=\"btn ptb\">" + I("upload", 16) + "<span>Upload</span></button><button id=\"sdRec\" class=\"btn ptb\">" + I("mic", 16) + "<span>Record</span></button></div><div id=\"sdList\"></div>"
    list = $("#sdList")
    if not t.sounds.length:
        list.innerHTML = "<p class=\"hint\">No sounds yet. Pick some from the library, upload a file, or record your own!</p>"
    def each_s(s, i):
        row = document.createElement("div")
        row.className = "sditem"
        row.innerHTML = "<button class=\"btn play\" aria-label=\"Play\">" + I("play", 16) + "</button><input type=\"text\" value=\"" + esc(s.name) + "\" maxlength=\"30\"><button class=\"btn del\" aria-label=\"Delete\">" + I("trash", 16) + "</button>"
        def onclick_9():
            def then_b(b):
                return E.rt.playBuffer(b, t)
            def on_error_2():
                return E.toast("That sound could not be played")
            return E.rt.soundBuffer(s).then(then_b).catch(on_error_2)
        row.querySelector(".play").onclick = onclick_9
        def oninput_5(e):
            s.name = e.target.value or "sound"
            E.changed()
        row.querySelector("input").oninput = oninput_5
        def onclick_10():
            E.pushUndo()
            t.sounds.splice(i, 1)
            showSounds(E)
            E.changed()
        row.querySelector(".del").onclick = onclick_10
        list.appendChild(row)
    t.sounds.forEach(each_s)
    def onclick_11():
        body = document.createElement("div")
        body.className = "libgrid"
        def each_d_2(d):
            b = document.createElement("button")
            b.className = "libitem"
            b.innerHTML = "<span class=\"snd\">" + I("volume-2", 22) + "</span><span>" + d[0] + "</span>"
            def onclick_12():
                back.remove()
                E.pushUndo()
                t.sounds.push(window.TidepoolLib.soundOf(d[0]))
                showSounds(E)
                E.changed()
            b.onclick = onclick_12
            body.appendChild(b)
        window.TidepoolLib.SOUNDS.forEach(each_d_2)
        back = E.modal("Choose a sound", body, [{"label": "Close"}])
    $("#sdLib").onclick = onclick_11
    def onclick_13():
        inp = document.createElement("input")
        inp.type = "file"
        inp.accept = "audio/*"
        inp.multiple = True
        async def onchange_5():
            for f in inp.files:
                if f.size > 8 * 1024 * 1024:
                    alert(f.name + " is bigger than 8 MB")
                    continue
                def fn_r(r):
                    fr = FileReader()
                    def onload_3():
                        return r(fr.result)
                    fr.onload = onload_3
                    fr.readAsDataURL(f)
                src = await Promise(fn_r)
                E.pushUndo()
                t.sounds.push({"name": f.name.replace(regex(r"\.[^.]+$", ""), "").slice(0, 24), "src": src})
            showSounds(E)
            E.changed()
        inp.onchange = onchange_5
        inp.click()
    $("#sdUp").onclick = onclick_13
    $("#sdRec").onclick = record
async def record():
    btn = $("#sdRec")
    if record.rec:
        record.rec.stop()
        return
    try:
        stream = await navigator.mediaDevices.getUserMedia({"audio": True})
        rec = MediaRecorder(stream)
        chunks = []
        record.rec = rec
        btn.querySelector("span").textContent = "Stop recording"
        btn.classList.add("rec")
        def ondataavailable_2(e):
            return chunks.push(e.data)
        rec.ondataavailable = ondataavailable_2
        def onstop_2():
            def each_x(x):
                return x.stop()
            stream.getTracks().forEach(each_x)
            record.rec = None
            btn.classList.remove("rec")
            fr = FileReader()
            def onload_4():
                E.pushUndo()
                n = 1
                def any_s(s):
                    return s.name == "recording" + n
                while E.target.sounds.some(any_s):
                    n += 1
                E.target.sounds.push({"name": "recording" + n, "src": fr.result})
                showSounds(E)
                E.changed()
            fr.onload = onload_4
            fr.readAsDataURL(Blob(chunks, {"type": rec.mimeType}))
        rec.onstop = onstop_2
        rec.start()
    except Exception as e:
        alert("The microphone could not be used: " + e.message)
def state_2():
    return S
window.TidepoolPaint = {"show": show, "showSounds": showSounds, "flush": flush, "undo": undo, "redo": redo, "state": state_2, "P": P, "convert": convert}
