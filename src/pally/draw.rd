# radix: js wrap
# Pally Draw (Unlicense / CC0): the drawing tools of the left toolbar: Hand, Rectangle, Ellipse, Line, Text and the Eyedropper.
# Drag on the page to draw (Shift keeps a square or circle, Alt draws from the center). Snaps follow the Pen's snap settings (Alt switches them off).
js("'use strict'")
P = window.Palette
PLg = window.PL
X = window.PallyPro
if (not P) or (not PLg):
    return
def _cb9k9t_1(id):
    return document.getElementById(id)
$ = _cb9k9t_1
NS = "http://www.w3.org/2000/svg"
mode = None
layer = None
svg = None
start = None
cur = None
dragEv = None
pan = None
def pg():
    d = P.doc()
    return d.pages[d.cur]
def toPage(e):
    r = $("page").getBoundingClientRect()
    k = r.width / pg().w
    return {"x": (e.clientX - r.left) / k, "y": (e.clientY - r.top) / k}
def snapped(e):
    p = toPage(e)
    if window.PallyPen and PallyPen.snapAt:
        var s = PallyPen.snapAt(p, e)
        return {"x": s.x, "y": s.y, "info": s.info}
    return {"x": p.x, "y": p.y, "info": None}
def toast(m):
    if X and X.toast:
        X.toast(m)
brush = {"pts": [], "size": 8, "color": "#ff8a1f"}
ers = None
cropR = None
def simplify(pts, tol):
    out = [pts[0]]
    cfor var i = 1; i < pts.length; i += 1:
        var l = out[out.length - 1]
        if (Math.hypot(pts[i].x - l.x, pts[i].y - l.y) >= tol) or (i == (pts.length - 1)):
            out.push(pts[i])
    return out
def brushFinish():
    pts = brush.pts
    brush.pts = []
    if pts.length < 2:
        return
    k = ($("page").getBoundingClientRect().width / pg().w) or 1
    pts = simplify(pts, Math.max(3, 5 / k))
    if pts.length < 2:
        return
    def _cb9k9t_2(p):
        return p.x
    def _cb9k9t_3(p):
        return p.y
    xs = pts.map(_cb9k9t_2)
    ys = pts.map(_cb9k9t_3)
    x1 = Math.min.apply(0, xs)
    y1 = Math.min.apply(0, ys)
    w = Math.max(1, Math.max.apply(0, xs) - x1)
    h = Math.max(1, Math.max.apply(0, ys) - y1)
    n = pts.length
    def _cb9k9t_4(p, i):
        a = pts[Math.max(0, i - 1)]
        b = pts[Math.min(n - 1, i + 1)]
        hx = (b.x - a.x) / 6
        hy = (b.y - a.y) / 6
        if (i == 0) or (i == (n - 1)):
            hx = hy = 0
        return [(p.x - x1) / w, (p.y - y1) / h, hx / w, hy / h]
    pn = pts.map(_cb9k9t_4)
    def _cb9k9t_5():
        def _cb9k9t_6(x):
            return x.id == P.sel()[0]
        var e = pg().els.filter(_cb9k9t_6)[0]
        return (e.color if (e.type == "text") else e.fill) if (e and ((typeof(e.color if (e.type == "text") else e.fill)) == "string")) else None
    sel0 = _cb9k9t_5() if P.sel().length else None
    e = PLg.T.shape("path", Math.round(x1), Math.round(y1), Math.round(w), Math.round(h), None, {"pn": pn, "open": True, "stroke": sel0 or brush.color, "sw": brush.size})
    P.addEl(e, True)
def eraseAt(ev):
    els = document.elementsFromPoint(ev.clientX, ev.clientY)
    d = P.doc()
    p = d.pages[d.cur]
    hit = None
    cfor var i = 0; i < els.length; i += 1:
        var n = els[i].closest and els[i].closest("#els .el")
        if n:
            hit = n
            break
    if not hit:
        return
    def _cb9k9t_7(x):
        return x.id == id
    id = hit.dataset.id
    e = p.els.filter(_cb9k9t_7)[0]
    if ((not e) or e.locked) or (e.type == "adjust"):
        return
    def _cb9k9t_8(x):
        return x.id != id
    p.els = p.els.filter(_cb9k9t_8)
    ers = True
    P.drawPage()
def geom():
    a = start
    b = cur
    x1 = a.x
    y1 = a.y
    x2 = b.x
    y2 = b.y
    if mode == "line":
        if dragEv and dragEv.shiftKey:
            var ang = (Math.round(Math.atan2(y2 - y1, x2 - x1) / (Math.PI / 4)) * Math.PI) / 4
            var len = Math.hypot(x2 - x1, y2 - y1)
            x2 = x1 + (Math.cos(ang) * len)
            y2 = y1 + (Math.sin(ang) * len)
        return {"x1": x1, "y1": y1, "x2": x2, "y2": y2}
    w = x2 - x1
    h = y2 - y1
    if dragEv and dragEv.shiftKey:
        var m = Math.max(Math.abs(w), Math.abs(h))
        w = Math.sign(w or 1) * m
        h = Math.sign(h or 1) * m
    if dragEv and dragEv.altKey:
        x1 = a.x - w
        y1 = a.y - h
        w *= 2
        h *= 2
    return {"x": Math.min(x1, x1 + w), "y": Math.min(y1, y1 + h), "w": Math.abs(w), "h": Math.abs(h)}
def draw():
    if not svg:
        return
    k = ($("page").getBoundingClientRect().width / pg().w) or 1
    c = 1 / k
    h = ""
    info = cur and cur.info
    if info:
        def _cb9k9t_9(x):
            h += ((((((((((("<line x1=\"" + x) + "\" y1=\"0\" x2=\"") + x) + "\" y2=\"") + pg().h) + "\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>"
        info.v.forEach(_cb9k9t_9)
        def _cb9k9t_10(y):
            h += ((((((((((("<line x1=\"0\" y1=\"" + y) + "\" x2=\"") + pg().w) + "\" y2=\"") + y) + "\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>"
        info.h.forEach(_cb9k9t_10)
    if (mode == "brush") and (brush.pts.length > 1):
        def _cb9k9t_11(p):
            return (p.x + ",") + p.y
        h += ((("<polyline points=\"" + brush.pts.map(_cb9k9t_11).join(" ")) + "\" fill=\"none\" stroke=\"#ff8a1f\" stroke-width=\"") + brush.size) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" opacity=\".85\"/>"
    if start and cur:
        var g = geom()
        if mode == "line":
            h += ((((((((("<line x1=\"" + g.x1) + "\" y1=\"") + g.y1) + "\" x2=\"") + g.x2) + "\" y2=\"") + g.y2) + "\" stroke=\"#ff8a1f\" stroke-width=\"") + (2 * c)) + "\"/>"
        elif mode == "ellipse":
            h += ((((((((("<ellipse cx=\"" + (g.x + (g.w / 2))) + "\" cy=\"") + (g.y + (g.h / 2))) + "\" rx=\"") + (g.w / 2)) + "\" ry=\"") + (g.h / 2)) + "\" fill=\"rgba(255,138,31,.15)\" stroke=\"#ff8a1f\" stroke-width=\"") + (2 * c)) + "\"/>"
        elif mode == "squircle":
            h += ((((((("<path transform=\"translate(" + g.x) + " ") + g.y) + ")\" d=\"") + PLg.squircleD(Math.max(1, g.w), Math.max(1, g.h), Math.min(g.w, g.h) * 0.22)) + "\" fill=\"rgba(255,138,31,.15)\" stroke=\"#ff8a1f\" stroke-width=\"") + (2 * c)) + "\"/>"
        else:
            h += ((((((((("<rect x=\"" + g.x) + "\" y=\"") + g.y) + "\" width=\"") + g.w) + "\" height=\"") + g.h) + "\" fill=\"rgba(255,138,31,.15)\" stroke=\"#ff8a1f\" stroke-width=\"") + (2 * c)) + "\"/>"
        var lab = (Math.round(Math.hypot(g.x2 - g.x1, g.y2 - g.y1)) + " px") if (mode == "line") else ((Math.round(g.w) + " x ") + Math.round(g.h))
        h += ((((((((("<text x=\"" + (cur.x + (12 * c))) + "\" y=\"") + (cur.y + (22 * c))) + "\" font-size=\"") + (12 * c)) + "\" font-family=\"Inter, sans-serif\" font-weight=\"700\" fill=\"#fff\" paint-order=\"stroke\" stroke=\"#000\" stroke-width=\"") + (3 * c)) + "\">") + lab) + "</text>"
    svg.innerHTML = h
def finishCrop():
    g = geom()
    stop()
    if (g.w < 8) or (g.h < 8):
        return
    p = pg()
    g.x = Math.round(Math.max(0, g.x))
    g.y = Math.round(Math.max(0, g.y))
    w = Math.round(Math.min(p.w - g.x, g.w))
    h = Math.round(Math.min(p.h - g.y, g.h))
    def _cb9k9t_12(e):
        e.x -= g.x
        e.y -= g.y
    p.els.forEach(_cb9k9t_12)
    p.w = w
    p.h = h
    if P.render:
        P.render()
    P.commit()
    toast(((("Cropped the page to " + w) + " × ") + h) + "!")
def finishShape():
    u = Math.min(pg().w, pg().h)
    var e
    g = geom()
    if mode == "line":
        var len = Math.hypot(g.x2 - g.x1, g.y2 - g.y1)
        var ang = (Math.atan2(g.y2 - g.y1, g.x2 - g.x1) * 180) / Math.PI
        if len < 6:
            len = u * 0.3
            ang = 0
            g = {"x1": start.x, "y1": start.y, "x2": start.x + len, "y2": start.y}
        var th = Math.max(4, Math.round(u * 0.008))
        var mx = (g.x1 + g.x2) / 2
        var my = (g.y1 + g.y2) / 2
        e = PLg.T.shape("line", Math.round(mx - (len / 2)), Math.round(my - (th / 2)), Math.round(len), th, "#ff8a1f", {"rot": Math.round(ang * 10) / 10})
    else:
        var w = g.w
        var h = g.h
        if (w < 6) and (h < 6):
            w = h = Math.round(u * 0.2)
            g = {"x": start.x - (w / 2), "y": start.y - (h / 2), "w": w, "h": h}
        e = PLg.T.shape("circle" if (mode == "ellipse") else ("squircle" if (mode == "squircle") else "rect"), Math.round(g.x), Math.round(g.y), Math.max(2, Math.round(w)), Math.max(2, Math.round(h)), "#ff8a1f", {"radius": Math.round(Math.min(Math.max(2, w), Math.max(2, h)) * 0.22)} if (mode == "squircle") else {})
    stop()
    P.addEl(e, True)
def down(e):
    if e.button != 0:
        return
    e.preventDefault()
    layer.setPointerCapture(e.pointerId)
    if mode == "hand":
        var sc = $("scroll")
        pan = {"x": e.clientX, "y": e.clientY, "l": sc.scrollLeft, "t": sc.scrollTop}
        return
    if mode == "text":
        var p = snapped(e)
        stop()
        P.addText("body")
        var d = P.doc()
        var q = d.pages[d.cur]
        var t = q.els[q.els.length - 1]
        if t:
            t.x = Math.round(p.x)
            t.y = Math.round(p.y)
            P.drawPage()
            P.select([t.id])
            P.commit()
        return
    if mode == "zoom":
        var zb = $("zout" if (e.altKey or e.shiftKey) else "zin")
        if zb:
            zb.click()
        return
    if mode == "brush":
        brush.pts = [toPage(e)]
        draw()
        return
    if mode == "eraser":
        ers = False
        eraseAt(e)
        return
    start = snapped(e)
    cur = start
    dragEv = e
    draw()
def move(e):
    if mode == "hand":
        if pan:
            var sc = $("scroll")
            sc.scrollLeft = pan.l - (e.clientX - pan.x)
            sc.scrollTop = pan.t - (e.clientY - pan.y)
        return
    if mode == "brush":
        if brush.pts.length:
            brush.pts.push(toPage(e))
            draw()
        return
    if mode == "eraser":
        if e.buttons:
            eraseAt(e)
        return
    if mode == "zoom":
        return
    cur = snapped(e)
    dragEv = e
    draw()
def up(e):
    if mode == "hand":
        pan = None
        return
    if mode == "brush":
        brushFinish()
        draw()
        return
    if mode == "eraser":
        if ers:
            P.commit()
            ers = None
        return
    if mode == "crop":
        if start:
            finishCrop()
        return
    if start:
        finishShape()
def startMode(m):
    stop()
    if m == "eyedrop":
        eyedrop()
        return
    mode = m
    page = $("page")
    layer = document.createElement("div")
    layer.className = "pen-layer draw-layer"
    layer.style.cursor = "grab" if (m == "hand") else ("text" if (m == "text") else ("zoom-in" if (m == "zoom") else ("cell" if (m == "eraser") else "crosshair")))
    svg = document.createElementNS(NS, "svg")
    svg.setAttribute("class", "pen-svg")
    svg.setAttribute("viewBox", (("0 0 " + pg().w) + " ") + pg().h)
    svg.setAttribute("preserveAspectRatio", "none")
    layer.appendChild(svg)
    page.appendChild(layer)
    layer.addEventListener("pointerdown", down)
    layer.addEventListener("pointermove", move)
    layer.addEventListener("pointerup", up)
    document.body.classList.add("pen-on")
def stop():
    if layer:
        layer.remove()
    layer = svg = None
    start = cur = dragEv = pan = None
    if mode:
        mode = None
        if not ((window.PallyPen and PallyPen.isOn) and PallyPen.isOn()):
            document.body.classList.remove("pen-on")
        if window.PallyTools:
            PallyTools.mark(None)
def eyedrop():
    if not window.EyeDropper:
        toast("This browser has no eyedropper. Try Chrome or Edge!")
        if window.PallyTools:
            PallyTools.mark(None)
        return
    def _cb9k9t_13(r):
        l = P.sel() if P.sel().length else []
        d = P.doc()
        p = d.pages[d.cur]
        any = False
        def _cb9k9t_14(e):
            if l.indexOf(e.id) < 0:
                return
            any = True
            if e.type == "text":
                e.color = r.sRGBHex
            elif e.type == "shape":
                e.fill = r.sRGBHex
        p.els.forEach(_cb9k9t_14)
        if any:
            P.drawPage()
            P.select(l)
            P.commit()
            toast(("Painted " + r.sRGBHex.toUpperCase()) + "!")
        else:
            try:
                navigator.clipboard.writeText(r.sRGBHex)
            except Exception as x:
                pass
            toast(("Picked " + r.sRGBHex.toUpperCase()) + " and copied it!")
    def _cb9k9t_15():
        pass
    def _cb9k9t_16():
        if window.PallyTools:
            PallyTools.mark(None)
    new EyeDropper().open().then(_cb9k9t_13).catch(_cb9k9t_15).then(_cb9k9t_16)
def _cb9k9t_17(e):
    if mode and (e.key == "Escape"):
        stop()
document.addEventListener("keydown", _cb9k9t_17, True)
def _cb9k9t_18():
    return mode
window.PallyDraw = {"start": startMode, "stop": stop, "mode": _cb9k9t_18, "brush": brush}
