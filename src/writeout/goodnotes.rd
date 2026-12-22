# radix: js wrap
# =====================================================================
# Notebook tools for Writeout's Ink Drawing, in the spirit of GoodNotes:
# Lasso        draw a loop around strokes, then move them, resize them (drag the corner dot), copy, recolor or delete them
# Shapes       Line, Arrow, Box and Circle, drawn with whatever ink and color is picked (Shift keeps them square / straight)
# Snap         hold still at the end of a stroke and it turns into a clean line, circle or box
# Laser        a red pointer that leaves a glowing trail and fades away (nothing is saved)
# Pen only     touches from a finger are ignored, so a resting palm never draws
# Paper        blank, lined, grid, dots or music staves, in six paper colors, saved with the document
# Colors       any color from a color picker, next to the 16 ready-made ones
# It plugs into annotate-ink.js (window.AnnotateInk.api) and shows its own strip above the Annotate bar.
# =====================================================================
js("'use strict'")
NS = "http://www.w3.org/2000/svg"
AI = lambda: window.AnnotateInk
A = lambda: (AI() and AI().api) or None
TOOLS = [["pen", "Pen", "<path d=\"M3 13l1-3 7-7 2 2-7 7z\"/>"], ["lasso", "Lasso", "<path d=\"M8 3c3.5 0 6 1.3 6 3.2S11.500 9.500 8 9.500 2 8.100 2 6.200 4.500 3 8 3z\" stroke-dasharray=\"2 1.600\"/><path d=\"M6 9.500c-.6 1.200-.2 2.500 1.200 3.300\"/>"], ["line", "Line", "<path d=\"M3 13L13 3\"/>"], ["arrow", "Arrow", "<path d=\"M3 13L13 3M7 3h6v6\"/>"], ["rect", "Box", "<rect x=\"3\" y=\"4\" width=\"10\" height=\"8\" rx=\"1\"/>"], ["ellipse", "Circle", "<ellipse cx=\"8\" cy=\"8\" rx=\"5.500\" ry=\"4.500\"/>"], ["laser", "Laser", "<circle cx=\"8\" cy=\"8\" r=\"2.200\" fill=\"currentColor\"/><path d=\"M8 1.500v2M8 12.500v2M1.500 8h2M12.500 8h2\"/>"]]
ico = lambda inner: ("<svg viewBox=\"0 0 16 16\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.500\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + inner) + "</svg>"
# ---------- paper ----------
PAPERS = [["blank", "Blank"], ["lined", "Lined"], ["grid", "Grid"], ["dots", "Dots"], ["music", "Music"]]
SHEETS = [["white", "White", "#ffffff", "rgba(37,99,235,.22)", "#1f2430"], ["cream", "Cream", "#fff7e0", "rgba(146,98,20,.22)", "#2b2418"], ["legal", "Legal pad", "#fff9b8", "rgba(37,99,235,.28)", "#27250f"], ["blue", "Light blue", "#e8f2ff", "rgba(37,99,235,.24)", "#172033"], ["green", "Light green", "#e9f6e9", "rgba(22,101,52,.24)", "#14261a"], ["dark", "Dark", "#1d2230", "rgba(255,255,255,.16)", "#e8ecf5"]]
svgUri = lambda w, h, body: ("url(\"data:image/svg+xml," + encodeURIComponent(((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w) + "\" height=\"") + h) + "\">") + body) + "</svg>")) + "\")"
PBG = {}
def paperCss():
    let css = ""
    js(r"""for (const [pid] of PAPERS) for (const [sid, , bg, line, ink] of SHEETS) {
            let img = 'none', size = 'auto';
            if (pid === 'lined') { img = svgUri(32, 32, '<rect y="31" width="32" height="1" fill="' + line + '"/>'); }
            else if (pid === 'grid') { img = svgUri(28, 28, '<path d="M28 0H0v28" fill="none" stroke="' + line + '" stroke-width="1"/>'); }
            else if (pid === 'dots') { img = svgUri(28, 28, '<circle cx="14" cy="14" r="1.500" fill="' + line.replace(/[\d.]+\)$/, '.7)') + '"/>'); }
            else if (pid === 'music') { let b = ''; for (let i = 0; i < 5; i++) b += '<rect y="' + (14 + i * 9) + '" width="64" height="1" fill="' + line + '"/>'; img = svgUri(64, 96, b); }
            PBG[pid + ':' + sid] = img === 'none' ? bg : img + ', ' + bg;
            const sel = '#wysiwyg-canvas[data-paper="' + pid + ':' + sid + '"]';
            css += sel + ' { background-color: ' + bg + ' !important; background-image: ' + img + ' !important; background-attachment: local !important; color: ' + ink + ' !important; -webkit-print-color-adjust: exact; print-color-adjust: exact; }\n';
            if (sid === 'dark') css += sel + ' h1, ' + sel + ' h2, ' + sel + ' h3 { filter: brightness(1.25); }\n';
        }""")
    return css
# ---------- state ----------
tool = "pen"
penOnly = False
snapOn = True
sel = []
strip = None
ovl = None
drag = None
paperOpen = False
laserCv = None
laserPts = []
laserRaf = 0
active = False
barWatch = None
try:
    penOnly = localStorage.getItem("writeout_gn_penonly") == "1"
    snapOn = localStorage.getItem("writeout_gn_snap") != "0"
except Exception as e:
    pass
# ---------- paths ----------
r1 = lambda n: Math.round(n * 10) / 10
# change every point of an Annotate path (M, L and Q parts; the tiny relative "l" of a dot stays as it is)
def xf(d, fn):
    @arrow
    def _cbadns_1(m, c, body):
        n = body.trim().split(regex("\\s+", "")).map(Number)
        out = []
        cfor let i = 0; (i + 1) < n.length; i += 2:
            const q = fn(n[i], n[i + 1])
            out.push(r1(q[0]), r1(q[1]))
        return c + out.join(" ")
    return String(d).replace(regex("([MLQ])([^MLQl]*)", "g"), _cbadns_1)
def ptsOf(d):
    out = []
    @arrow
    def _cbadns_2(m, c, body):
        n = body.trim().split(regex("\\s+", "")).map(Number)
        cfor let i = 0; (i + 1) < n.length; i += 2:
            out.push([n[i], n[i + 1]])
        return m
    String(d).replace(regex("([MLQ])([^MLQl]*)", "g"), _cbadns_2)
    return out
@arrow
def _cbadns_3(p, poly):
    c = False
    js(r"""for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const a = poly[i], b = poly[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; }""")
    return c
inPoly = _cbadns_3
dist = lambda a, b: Math.hypot(a[0] - b[0], a[1] - b[1])
def bbox(list, idx):
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    @arrow
    def _cbadns_4(i):
        s = list[i]
        if not s:
            return
        pad = ((s.w or 4) / 2) + 2
        @arrow
        def _cbadns_5(p):
            x0 = Math.min(x0, p[0] - pad)
            y0 = Math.min(y0, p[1] - pad)
            x1 = Math.max(x1, p[0] + pad)
            y1 = Math.max(y1, p[1] + pad)
        ptsOf(s.d).forEach(_cbadns_5)
    idx.forEach(_cbadns_4)
    return None if (x1 < x0) else {"x0": x0, "y0": y0, "x1": x1, "y1": y1}
# ---------- shapes ----------
def shapePath(kind, a, b, shift):
    x0, y0 = a
    x1, y1 = b
    if shift:
        if (kind == "line") or (kind == "arrow"):
            const ang = Math.round(Math.atan2(y1 - y0, x1 - x0) / (Math.PI / 4)) * (Math.PI / 4)
            const L = dist(a, b)
            x1 = x0 + (Math.cos(ang) * L)
            y1 = y0 + (Math.sin(ang) * L)
        else:
            const m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0))
            x1 = x0 + (Math.sign((x1 - x0) or 1) * m)
            y1 = y0 + (Math.sign((y1 - y0) or 1) * m)
    R = lambda n: r1(n)
    if kind == "line":
        return (((((("M" + R(x0)) + " ") + R(y0)) + "L") + R(x1)) + " ") + R(y1)
    if kind == "arrow":
        const ang = Math.atan2(y1 - y0, x1 - x0)
        const w = A().get().w or 6
        const hl = Math.min(dist([x0, y0], [x1, y1]) * 0.6, 12 + (w * 1.6))
        const h = lambda s: [x1 - (hl * Math.cos(ang + s)), y1 - (hl * Math.sin(ang + s))]
        const h1 = h(0.5)
        const h2 = h(-0.5)
        return (((((((((((((((((("M" + R(x0)) + " ") + R(y0)) + "L") + R(x1)) + " ") + R(y1)) + "M") + R(h1[0])) + " ") + R(h1[1])) + "L") + R(x1)) + " ") + R(y1)) + "L") + R(h2[0])) + " ") + R(h2[1])
    if kind == "rect":
        return (((((((((((((((((("M" + R(x0)) + " ") + R(y0)) + "L") + R(x1)) + " ") + R(y0)) + "L") + R(x1)) + " ") + R(y1)) + "L") + R(x0)) + " ") + R(y1)) + "L") + R(x0)) + " ") + R(y0)
    # ellipse
    cx = (x0 + x1) / 2
    cy = (y0 + y1) / 2
    rx = Math.abs(x1 - x0) / 2
    ry = Math.abs(y1 - y0) / 2
    d = ""
    cfor let i = 0; i <= 56; i += 1:
        const t = ((i / 56) * Math.PI) * 2
        d += ((("L" if i else "M") + R(cx + (Math.cos(t) * rx))) + " ") + R(cy + (Math.sin(t) * ry))
    return d
# hold still at the end of a stroke: a nearly straight stroke becomes a line, a closed one a circle or a box
def snap(pts):
    if (((not snapOn) or (tool != "pen")) or (not pts)) or (pts.length < 6):
        return None
    len = 0
    cfor let i = 1; i < pts.length; i += 1:
        len += dist(pts[i - 1], pts[i])
    if len < 30:
        return None
    a = pts[0]
    b = pts[pts.length - 1]
    chord = dist(a, b)
    if chord > (len * 0.6):
        let dev = 0
        @arrow
        def _cbadns_6(p):
            dev = Math.max(dev, Math.abs(((b[0] - a[0]) * (a[1] - p[1])) - ((a[0] - p[0]) * (b[1] - a[1]))) / (chord or 1))
        pts.forEach(_cbadns_6)
        if dev <= ((chord * 0.07) + 2):
            let e = b
            const ang = Math.atan2(b[1] - a[1], b[0] - a[0])
            const q = Math.PI / 2
            const near = Math.round(ang / q) * q
            if Math.abs(ang - near) < 0.06:
                e = [a[0] + (Math.cos(near) * chord), a[1] + (Math.sin(near) * chord)]
            return (((((("M" + r1(a[0])) + " ") + r1(a[1])) + "L") + r1(e[0])) + " ") + r1(e[1])
        return None
    if chord > (len * 0.22):
        return None
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    @arrow
    def _cbadns_7(p):
        x0 = Math.min(x0, p[0])
        y0 = Math.min(y0, p[1])
        x1 = Math.max(x1, p[0])
        y1 = Math.max(y1, p[1])
    pts.forEach(_cbadns_7)
    w = x1 - x0
    h = y1 - y0
    if (w < 14) or (h < 14):
        return None
    cx = (x0 + x1) / 2
    cy = (y0 + y1) / 2
    eErr = 0
    rErr = 0
    @arrow
    def _cbadns_8(p):
        eErr += Math.abs(Math.hypot((p[0] - cx) / (w / 2), (p[1] - cy) / (h / 2)) - 1)
        rErr += Math.min(Math.abs(p[0] - x0), Math.abs(p[0] - x1), Math.abs(p[1] - y0), Math.abs(p[1] - y1)) / (Math.min(w, h) / 2)
    pts.forEach(_cbadns_8)
    eErr /= pts.length
    rErr /= pts.length
    if (eErr < 0.13) and (eErr <= rErr):
        return shapePath("ellipse", [x0, y0], [x1, y1])
    if rErr < 0.09:
        return shapePath("rect", [x0, y0], [x1, y1])
    return None
# ---------- the layer ----------
@arrow
def _cbadns_9():
    a = A()
    return a.layerOf(False) if a else None
layerNow = _cbadns_9
strokes = lambda layer: AI().strokesOf(layer)
def commit(layer, before, after):
    a = A()
    a.pushU(before)
    a.paint(layer, after)
    a.saved()
def drawOvl(poly):
    layer = layerNow()
    if not layer:
        return
    g = layer.querySelector(".gn-ovl")
    if g:
        g.remove()
    g = document.createElementNS(NS, "g")
    g.setAttribute("class", "gn-ovl")
    g.setAttribute("pointer-events", "none")
    h = ""
    if poly and (poly.length > 1):
        h += ("<path d=\"M" + poly.map(lambda p: (r1(p[0]) + " ") + r1(p[1])).join("L")) + "Z\" fill=\"rgba(124,58,237,.10)\" stroke=\"#7c3aed\" stroke-width=\"1.5\" stroke-dasharray=\"5 4\"/>"
    if sel.length:
        const bb = bbox(strokes(layer), sel)
        if bb:
            h += ((((((((((("<rect x=\"" + bb.x0) + "\" y=\"") + bb.y0) + "\" width=\"") + (bb.x1 - bb.x0)) + "\" height=\"") + (bb.y1 - bb.y0)) + "\" fill=\"rgba(124,58,237,.06)\" stroke=\"#7c3aed\" stroke-width=\"1.5\" stroke-dasharray=\"6 4\"/><circle cx=\"") + bb.x1) + "\" cy=\"") + bb.y1) + "\" r=\"7\" fill=\"#fff\" stroke=\"#7c3aed\" stroke-width=\"2.5\"/>"
    g.innerHTML = h
    layer.appendChild(g)
@arrow
def _cbadns_10():
    sel = []
    l = layerNow()
    if l:
        const g = l.querySelector(".gn-ovl")
        if g:
            g.remove()
    buildStrip()
clearSel = _cbadns_10
def selTransform(fn):
    layer = layerNow()
    if (not layer) or (not sel.length):
        return
    before = strokes(layer)
    list = before.map(lambda s: Object.assign({}, s))
    @arrow
    def _cbadns_11(i):
        if list[i]:
            list[i] = fn(list[i])
    sel.forEach(_cbadns_11)
    commit(layer, before.slice(), list)
    drawOvl()
# ---------- pointer handling ----------
# called by annotate-ink.js at the start of every press on the page; true means "I handled it"
def down(e, layer):
    if penOnly and (e.pointerType == "touch"):
        return True
    a = A()
    if tool == "pen":
        if sel.length:
            clearSel()
        return False
    p = a.local(layer, e)
    try:
        layer.setPointerCapture(e.pointerId)
    except Exception as err:
        pass
    if tool == "laser":
        drag = {"kind": "laser"}
        laserAdd(e)
        return True
    if tool == "lasso":
        const list = strokes(layer)
        if sel.length:
            const bb = bbox(list, sel)
            if bb and (Math.hypot(p[0] - bb.x1, p[1] - bb.y1) < 16):
                drag = {"kind": "scale", "start": p, "bb": bb, "base": list.map(lambda s: Object.assign({}, s))}
                return True
            if (((bb and (p[0] >= bb.x0)) and (p[0] <= bb.x1)) and (p[1] >= bb.y0)) and (p[1] <= bb.y1):
                drag = {"kind": "move", "start": p, "base": list.map(lambda s: Object.assign({}, s))}
                return True
            clearSel()
        drag = {"kind": "lasso", "pts": [p]}
        return True
    # shapes
    cur = a.get()
    g = document.createElementNS(NS, "g")
    g.setAttribute("class", "ank-stroke gn-live")
    layer.appendChild(g)
    drag = {"kind": "shape", "shape": tool, "start": p, "g": g, "st": {"t": cur.ink, "c": cur.color, "w": cur.w, "d": ""}}
    return True
def move(e):
    if not drag:
        return
    layer = layerNow()
    a = A()
    if not layer:
        return
    if drag.kind == "laser":
        laserAdd(e)
        return
    p = a.local(layer, e)
    if drag.kind == "lasso":
        const l = drag.pts[drag.pts.length - 1]
        if dist(l, p) > 3:
            drag.pts.push(p)
            drawOvl(drag.pts)
        return
    if drag.kind == "shape":
        drag.st.d = shapePath(drag.shape, drag.start, p, e.shiftKey)
        drag.g.innerHTML = AI().strokeSvg(drag.st)
        return
    gs = sel.map(lambda i: layer.querySelector(("g.ank-stroke[data-i=\"" + i) + "\"]"))
    if drag.kind == "move":
        drag.dx = p[0] - drag.start[0]
        drag.dy = p[1] - drag.start[1]
        gs.forEach(lambda g: g and g.setAttribute("transform", ((("translate(" + drag.dx) + " ") + drag.dy) + ")"))
        const ov = layer.querySelector(".gn-ovl")
        if ov:
            ov.setAttribute("transform", ((("translate(" + drag.dx) + " ") + drag.dy) + ")")
    elif drag.kind == "scale":
        const bb = drag.bb
        const w0 = Math.max(10, bb.x1 - bb.x0)
        const h0 = Math.max(10, bb.y1 - bb.y0)
        let k = Math.max(0.15, Math.min(8, Math.max((p[0] - bb.x0) / w0, (p[1] - bb.y0) / h0)))
        drag.k = k
        gs.forEach(lambda g: g and g.setAttribute("transform", ((((((((("translate(" + bb.x0) + " ") + bb.y0) + ") scale(") + k) + ") translate(") + (-bb.x0)) + " ") + (-bb.y0)) + ")"))
        const ov = layer.querySelector(".gn-ovl")
        if ov:
            ov.setAttribute("transform", ((((((((("translate(" + bb.x0) + " ") + bb.y0) + ") scale(") + k) + ") translate(") + (-bb.x0)) + " ") + (-bb.y0)) + ")")
def up(e):
    if not drag:
        return
    d = drag
    drag = None
    layer = layerNow()
    a = A()
    if not layer:
        return
    if d.kind == "laser":
        return
    if d.kind == "lasso":
        const poly = d.pts
        const list = strokes(layer)
        sel = []
        if poly.length > 3:
            @arrow
            def _cbadns_12(s, i):
                pp = ptsOf(s.d)
                if not pp.length:
                    return
                inside = pp.filter(lambda q: inPoly(q, poly)).length
                if (inside / pp.length) >= 0.6:
                    sel.push(i)
            list.forEach(_cbadns_12)
        drawOvl()
        buildStrip()
        return
    if d.kind == "shape":
        d.g.remove()
        const end = a.local(layer, e)
        if dist(d.start, end) < 4:
            return
        d.st.d = shapePath(d.shape, d.start, end, e.shiftKey)
        const before = strokes(layer)
        const list = before.slice()
        list.push(d.st)
        commit(layer, before, list)
        return
    if (d.kind == "move") and (d.dx or d.dy):
        const dx = d.dx
        const dy = d.dy
        const before = d.base.map(lambda s: Object.assign({}, s))
        const list = d.base.map(lambda s: Object.assign({}, s))
        @arrow
        def _cbadns_13(i):
            list[i].d = xf(list[i].d, lambda x, y: [x + dx, y + dy])
        sel.forEach(_cbadns_13)
        commit(layer, before, list)
    elif ((d.kind == "scale") and d.k) and (Math.abs(d.k - 1) > 0.01):
        const k = d.k
        const ox = d.bb.x0
        const oy = d.bb.y0
        const before = d.base.map(lambda s: Object.assign({}, s))
        const list = d.base.map(lambda s: Object.assign({}, s))
        @arrow
        def _cbadns_14(i):
            list[i].d = xf(list[i].d, lambda x, y: [ox + ((x - ox) * k), oy + ((y - oy) * k)])
            list[i].w = Math.max(0.5, Math.min(60, r1(list[i].w * Math.sqrt(k))))
        sel.forEach(_cbadns_14)
        commit(layer, before, list)
    else:
        layer.querySelectorAll("g.ank-stroke").forEach(lambda g: g.removeAttribute("transform"))
    drawOvl()
document.addEventListener("pointermove", move, True)
document.addEventListener("pointerup", up, True)
document.addEventListener("pointercancel", up, True)
# ---------- selection actions ----------
def del_():
    layer = layerNow()
    if (not layer) or (not sel.length):
        return
    before = strokes(layer)
    list = before.filter(lambda s, i: sel.indexOf(i) < 0)
    sel = []
    commit(layer, before, list)
    drawOvl()
    buildStrip()
def dup():
    layer = layerNow()
    if (not layer) or (not sel.length):
        return
    before = strokes(layer)
    list = before.slice()
    n = []
    @arrow
    def _cbadns_15(i):
        s = Object.assign({}, before[i])
        s.d = xf(s.d, lambda x, y: [x + 24, y + 24])
        n.push(list.length)
        list.push(s)
    sel.forEach(_cbadns_15)
    sel = n
    commit(layer, before, list)
    drawOvl()
def recolor():
    c = A().get().color
    selTransform(lambda s: Object.assign({}, s, {"c": c}))
def key(e):
    if ((not active) or (not sel.length)) or ((e.target and e.target.closest) and e.target.closest(".gn-bar")):
        return False
    k = e.key
    mod = e.metaKey or e.ctrlKey
    if (k == "Delete") or (k == "Backspace"):
        del_()
        return True
    if k == "Escape":
        clearSel()
        return True
    if mod and ((k == "d") or (k == "D")):
        dup()
        return True
    return False
# ---------- the laser ----------
def laserAdd(e):
    if not laserCv:
        laserCv = document.createElement("canvas")
        laserCv.style.cssText = "position:fixed;inset:0;width:100vw;height:100vh;z-index:2147483599;pointer-events:none"
        document.body.appendChild(laserCv)
    laserPts.push({"x": e.clientX, "y": e.clientY, "t": performance.now()})
    if not laserRaf:
        laserRaf = requestAnimationFrame(laserDraw)
def laserDraw(now):
    laserRaf = 0
    if not laserCv:
        return
    dpr = window.devicePixelRatio or 1
    W = window.innerWidth
    H = window.innerHeight
    if laserCv.width != (W * dpr):
        laserCv.width = W * dpr
        laserCv.height = H * dpr
    c = laserCv.getContext("2d")
    c.setTransform(dpr, 0, 0, dpr, 0, 0)
    c.clearRect(0, 0, W, H)
    laserPts = laserPts.filter(lambda p: (now - p.t) < 900)
    c.lineCap = "round"
    c.lineJoin = "round"
    cfor let i = 1; i < laserPts.length; i += 1:
        const age = 1 - ((now - laserPts[i].t) / 900)
        c.strokeStyle = ("rgba(255,40,40," + (0.85 * Math.max(0, age)).toFixed(3)) + ")"
        c.shadowColor = "#ff2d2d"
        c.shadowBlur = 14
        c.lineWidth = 3 + (4 * Math.max(0, age))
        c.beginPath()
        c.moveTo(laserPts[i - 1].x, laserPts[i - 1].y)
        c.lineTo(laserPts[i].x, laserPts[i].y)
        c.stroke()
    if laserPts.length:
        const l = laserPts[laserPts.length - 1]
        if (now - l.t) < 900:
            c.shadowBlur = 18
            c.fillStyle = ("rgba(255,60,60," + Math.max(0, 1 - ((now - l.t) / 900)).toFixed(3)) + ")"
            c.beginPath()
            c.arc(l.x, l.y, 6, 0, 7)
            c.fill()
        laserRaf = requestAnimationFrame(laserDraw)
# ---------- paper ----------
canvas = lambda: document.getElementById("wysiwyg-canvas")
def currentPaper():
    l = (canvas() or document).querySelector("svg.an-ink-layer")
    return (l and l.getAttribute("data-paper")) or ""
def setPaper(v):
    a = A()
    c = canvas()
    if (not a) or (not c):
        return
    layer = a.layerOf(True)
    if not layer:
        return
    if (not v) or (v == "blank:white"):
        layer.removeAttribute("data-paper")
        c.removeAttribute("data-paper")
    else:
        layer.setAttribute("data-paper", v)
        c.setAttribute("data-paper", v)
    a.saved()
    buildStrip()
# keep the page's paper in step with the drawing layer (a document was opened, a tab was switched...)
syncT = 0
def syncPaper():
    clearTimeout(syncT)
    @arrow
    def _cbadns_16():
        c = canvas()
        if not c:
            return
        v = currentPaper()
        if v:
            c.setAttribute("data-paper", v)
        else:
            c.removeAttribute("data-paper")
        if not active:
            c.querySelectorAll(".gn-ovl").forEach(lambda g: g.remove())
    syncT = setTimeout(_cbadns_16, 60)
# ---------- the strip ----------
def css():
    if document.getElementById("gn-css"):
        return
    st = document.createElement("style")
    st.id = "gn-css"
    st.textContent = paperCss() + "\n.gn-bar { position: fixed; z-index: 2147483601; left: 50%; transform: translateX(-50%); display: flex; flex-wrap: wrap; align-items: center; justify-content: center; gap: 4px 8px; max-width: calc(100vw - 16px); box-sizing: border-box; padding: 6px 10px; border-radius: 14px; font: 600 12px system-ui, sans-serif; color: #3b0764; background: linear-gradient(180deg, rgba(255,255,255,.97), rgba(243,232,255,.95)); border: 1px solid rgba(147,51,234,.35); box-shadow: 0 8px 24px rgba(59,7,100,.22); }\n.gn-bar[hidden] { display: none; }\n.gn-bar .gn-sep { width: 1px; align-self: stretch; background: rgba(147,51,234,.25); }\n.gn-b { display: inline-flex; align-items: center; gap: 5px; padding: 4px 8px; border-radius: 9px; border: 1px solid transparent; background: transparent; color: inherit; font: inherit; cursor: pointer; }\n.gn-b:hover { background: rgba(216,180,254,.45); }\n.gn-b.on { background: #fff; border-color: #a855f7; box-shadow: 0 1px 4px rgba(147,51,234,.3); }\n.gn-b.dng { color: #b91c1c; }\n.gn-color { width: 26px; height: 24px; padding: 0; border: 1px solid rgba(147,51,234,.35); border-radius: 7px; background: #fff; cursor: pointer; }\n.gn-paper { position: absolute; left: 50%; bottom: calc(100% + 8px); transform: translateX(-50%); width: min(430px, calc(100vw - 24px)); box-sizing: border-box; padding: 10px; border-radius: 14px; background: #fff; border: 1px solid rgba(147,51,234,.35); box-shadow: 0 10px 30px rgba(59,7,100,.25); display: flex; flex-direction: column; gap: 8px; }\n.gn-paper h5 { margin: 0; font-size: 11px; letter-spacing: .06em; text-transform: uppercase; color: #7e22ce; }\n.gn-row { display: flex; flex-wrap: wrap; gap: 6px; }\n.gn-pp { width: 72px; height: 54px; border-radius: 9px; border: 2px solid rgba(147,51,234,.25); cursor: pointer; display: flex; align-items: flex-end; justify-content: center; font: 700 11px system-ui, sans-serif; color: #3b0764; padding: 0 0 3px; background-color: #fff; }\n.gn-pp.on, .gn-sw.on { border-color: #7c3aed; box-shadow: 0 0 0 2px rgba(124,58,237,.35); }\n.gn-sw { width: 34px; height: 34px; border-radius: 50%; border: 2px solid rgba(0,0,0,.15); cursor: pointer; padding: 0; }\nbody.gn-penonly svg.an-ink-layer { touch-action: pan-y pinch-zoom; }\nbody.gn-tool-lasso svg.an-ink-layer, body.gn-tool-line svg.an-ink-layer, body.gn-tool-arrow svg.an-ink-layer, body.gn-tool-rect svg.an-ink-layer, body.gn-tool-ellipse svg.an-ink-layer { cursor: crosshair; }\nbody.gn-tool-laser svg.an-ink-layer { cursor: none; }\n@media print { .gn-bar, canvas[style*=\"2147483599\"] { display: none !important; } }\n"
    document.head.appendChild(st)
def pickTool(t):
    tool = t
    a = A()
    if a and (t != "pen"):
        a.setErase(False)
    if t != "lasso":
        sel = []
        const l = layerNow()
        if l:
            const g = l.querySelector(".gn-ovl")
            if g:
                g.remove()
    document.body.className = document.body.className.replace(regex("\\bgn-tool-\\w+", "g"), "").trim()
    document.body.classList.add("gn-tool-" + t)
    buildStrip()
def buildStrip():
    if not active:
        return
    if not strip:
        strip = document.createElement("div")
        strip.className = "gn-bar"
        strip.setAttribute("role", "toolbar")
        strip.setAttribute("aria-label", "Notebook tools")
        document.body.appendChild(strip)
        @arrow
        def _cbadns_17(e):
            if e.target.closest("button"):
                e.preventDefault()
        strip.addEventListener("mousedown", _cbadns_17)
        @arrow
        def _cbadns_18(e):
            if e.target.classList.contains("gn-color"):
                const a = A()
                if a:
                    a.set({"color": e.target.value})
        strip.addEventListener("input", _cbadns_18)
        @arrow
        def _cbadns_19(e):
            b = e.target.closest("button")
            if not b:
                return
            if b.dataset.tool:
                return pickTool(b.dataset.tool)
            act = b.dataset.act
            if act == "del":
                return del_()
            if act == "dup":
                return dup()
            if act == "recolor":
                return recolor()
            if act == "snap":
                snapOn = not snapOn
                try:
                    localStorage.setItem("writeout_gn_snap", "1" if snapOn else "0")
                except Exception as x:
                    pass
                return buildStrip()
            if act == "penonly":
                penOnly = not penOnly
                document.body.classList.toggle("gn-penonly", penOnly)
                try:
                    localStorage.setItem("writeout_gn_penonly", "1" if penOnly else "0")
                except Exception as x:
                    pass
                return buildStrip()
            if act == "paper":
                paperOpen = not paperOpen
                return buildStrip()
            if b.dataset.pp or b.dataset.sheet:
                const cur = (currentPaper() or "blank:white").split(":")
                const v = ((b.dataset.pp or cur[0]) + ":") + (b.dataset.sheet or cur[1])
                return setPaper(v)
        strip.addEventListener("click", _cbadns_19)
    cur = (currentPaper() or "blank:white").split(":")
    a = A()
    strip.hidden = False
    strip.innerHTML = (((((((((((((((("<span class=\"gn-group\" style=\"display:flex;gap:2px\">" + TOOLS.map(lambda t: (((((((("<button type=\"button\" class=\"gn-b" + (" on" if (tool == t[0]) else "")) + "\" data-tool=\"") + t[0]) + "\" title=\"") + ("Pen: draw freely" if (t[0] == "pen") else ("Lasso: loop strokes to move, resize, copy, recolor or delete them" if (t[0] == "lasso") else ("Laser pointer: a fading red trail that is not saved" if (t[0] == "laser") else (t[1] + ": drag to draw it (hold Shift to keep it straight or square)"))))) + "\">") + ico(t[2])) + t[1]) + "</button>").join("")) + "</span>") + ("<span class=\"gn-sep\"></span><span style=\"display:flex;gap:2px\"><button type=\"button\" class=\"gn-b\" data-act=\"dup\" title=\"Copy the selected strokes (Ctrl+D)\">Duplicate</button><button type=\"button\" class=\"gn-b\" data-act=\"recolor\" title=\"Paint the selected strokes in the pen color\">Recolor</button><button type=\"button\" class=\"gn-b dng\" data-act=\"del\" title=\"Delete the selected strokes (Delete)\">Delete</button></span>" if sel.length else "")) + "<span class=\"gn-sep\"></span><span style=\"display:flex;gap:2px;align-items:center\">") + "<input type=\"color\" class=\"gn-color\" value=\"") + (a.get().color if regex("^#[0-9a-f]{6}$", "i").test(a and a.get().color) else "#7c3aed")) + "\" title=\"Any color\">") + "<button type=\"button\" class=\"gn-b") + (" on" if snapOn else "")) + "\" data-act=\"snap\" title=\"Hold still at the end of a stroke to turn it into a clean line, circle or box\">Snap</button>") + "<button type=\"button\" class=\"gn-b") + (" on" if penOnly else "")) + "\" data-act=\"penonly\" title=\"Ignore finger touches so a resting palm does not draw\">Pen only</button>") + "<button type=\"button\" class=\"gn-b") + (" on" if paperOpen else "")) + "\" data-act=\"paper\" title=\"Page paper: lined, grid, dots, music, and paper colors\">Paper &#9662;</button></span>") + ((((("<div class=\"gn-paper\"><h5>Paper</h5><div class=\"gn-row\">" + PAPERS.map(lambda p: ((((((("<button type=\"button\" class=\"gn-pp" + (" on" if (cur[0] == p[0]) else "")) + "\" data-pp=\"") + p[0]) + "\" style=\"background-image:") + ("none" if (p[0] == "blank") else paperThumb(p[0]))) + "\">") + p[1]) + "</button>").join("")) + "</div><h5>Paper color</h5><div class=\"gn-row\">") + SHEETS.map(lambda s: ((((((("<button type=\"button\" class=\"gn-sw" + (" on" if (cur[1] == s[0]) else "")) + "\" data-sheet=\"") + s[0]) + "\" title=\"") + s[1]) + "\" style=\"background:") + s[2]) + "\"></button>").join("")) + "</div></div>") if paperOpen else "")
    place()
def paperThumb(pid):
    line = "rgba(37,99,235,.35)"
    if pid == "lined":
        return svgUri(72, 14, ("<rect y=\"13\" width=\"72\" height=\"1\" fill=\"" + line) + "\"/>")
    if pid == "grid":
        return svgUri(12, 12, ("<path d=\"M12 0H0v12\" fill=\"none\" stroke=\"" + line) + "\"/>")
    if pid == "dots":
        return svgUri(12, 12, "<circle cx=\"6\" cy=\"6\" r=\"1\" fill=\"rgba(37,99,235,.6)\"/>")
    b = ""
    cfor let i = 0; i < 5; i += 1:
        b += ((("<rect y=\"" + (3 + (i * 3))) + "\" width=\"40\" height=\"1\" fill=\"") + line) + "\"/>"
    return svgUri(40, 24, b)
# sit right above the Annotate bar, wherever that is
def place():
    a = A()
    bar = a and a.bar()
    if (not strip) or (not bar):
        return
    r = bar.getBoundingClientRect()
    strip.style.bottom = Math.max(8, (window.innerHeight - r.top) + 8) + "px"
@arrow
def _cbadns_20():
    if active:
        place()
window.addEventListener("resize", _cbadns_20)
def started():
    active = True
    css()
    document.body.classList.toggle("gn-penonly", penOnly)
    tool = "pen"
    @arrow
    def _cbadns_21():
        buildStrip()
        bar = A() and A().bar()
        if bar and (not bar.dataset.gnWatch):
            bar.dataset.gnWatch = "1"
            @arrow
            def _cbadns_22():
                if active:
                    place()
            new MutationObserver(_cbadns_22).observe(bar, {"childList": True})
            # choosing an ink or the eraser means "back to the pen"
            @arrow
            def _cbadns_23(e):
                b = e.target.closest("button")
                if (b and (b.dataset.ink or (b.dataset.act == "erase"))) and (tool != "pen"):
                    pickTool("pen")
            bar.addEventListener("click", _cbadns_23, True)
    setTimeout(_cbadns_21, 0)
def stopped():
    active = False
    sel = []
    drag = None
    paperOpen = False
    l = layerNow()
    if l:
        const g = l.querySelector(".gn-ovl")
        if g:
            g.remove()
    if strip:
        strip.hidden = True
    document.body.className = document.body.className.replace(regex("\\bgn-tool-\\w+", "g"), "").trim()
    document.body.classList.remove("gn-penonly")
    laserPts = []
    if laserCv:
        laserCv.remove()
        laserCv = None
def changed():
    sel = []
    l = layerNow()
    if l:
        const g = l.querySelector(".gn-ovl")
        if g:
            g.remove()
    buildStrip()
# the page sheets of Print Layout take this as their background (writeout-office.js asks for it)
@arrow
def _cbadns_24():
    v = currentPaper()
    return PBG[v] if (v and PBG[v]) else ""
sheetBg = _cbadns_24
window.GoodNotes = {"sheetBg": sheetBg, "down": down, "snap": snap, "key": key, "started": started, "stopped": stopped, "changed": changed, "setPaper": setPaper, "currentPaper": currentPaper, "PAPERS": PAPERS, "SHEETS": SHEETS, "xf": xf, "ptsOf": ptsOf}
def wire():
    css()
    c = canvas()
    if c:
        new MutationObserver(syncPaper).observe(c, {"childList": True, "subtree": True})
        syncPaper()
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", wire)
else:
    wire()
