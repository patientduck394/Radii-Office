# radix: js wrap
# Pally Node editor: edit the nodes and curve handles of any shape. Drag nodes and handles, click a line to add a node, double-click a node to
# switch between corner and smooth, Delete removes nodes, Alt breaks a handle. Rectangles, circles, stars and the other built in shapes turn into
# editable paths the first time you edit them. Unlicense.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not X)) or (not PL):
    return
def _cbk1eh_1(id):
    return document.getElementById(id)
$ = _cbk1eh_1
NS = "http://www.w3.org/2000/svg"
def pg():
    d = P.doc()
    return d.pages[d.cur]
def scale():
    r = $("page").getBoundingClientRect()
    return r.width / pg().w
def toPage(e):
    r = $("page").getBoundingClientRect()
    k = r.width / pg().w
    return {"x": (e.clientX - r.left) / k, "y": (e.clientY - r.top) / k}
def clamp(v, a, b):
    return Math.max(a, Math.min(b, v))
# ---------- turn any shape into nodes ----------
def arcToCubics(x1, y1, rx, ry, phiDeg, fa, fs, x2, y2):
    if (not rx) or (not ry):
        return [[x1, y1, x2, y2, x2, y2]]
    phi = (phiDeg * Math.PI) / 180
    c = Math.cos(phi)
    s = Math.sin(phi)
    dx = (x1 - x2) / 2
    dy = (y1 - y2) / 2
    x1p = (c * dx) + (s * dy)
    y1p = ((-s) * dx) + (c * dy)
    rx = Math.abs(rx)
    ry = Math.abs(ry)
    lam = ((x1p * x1p) / (rx * rx)) + ((y1p * y1p) / (ry * ry))
    if lam > 1:
        var sl = Math.sqrt(lam)
        rx *= sl
        ry *= sl
    num = ((((rx * rx) * ry) * ry) - (((rx * rx) * y1p) * y1p)) - (((ry * ry) * x1p) * x1p)
    den = (((rx * rx) * y1p) * y1p) + (((ry * ry) * x1p) * x1p)
    co = ((-1) if (fa == fs) else 1) * Math.sqrt(Math.max(0, num / den))
    cxp = ((co * rx) * y1p) / ry
    cyp = (((-co) * ry) * x1p) / rx
    cx = ((c * cxp) - (s * cyp)) + ((x1 + x2) / 2)
    cy = ((s * cxp) + (c * cyp)) + ((y1 + y2) / 2)
    def _cbk1eh_2(ux, uy, vx, vy):
        a = Math.atan2((ux * vy) - (uy * vx), (ux * vx) + (uy * vy))
        return a
    ang = _cbk1eh_2
    t1 = ang(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
    dt = ang((x1p - cxp) / rx, (y1p - cyp) / ry, ((-x1p) - cxp) / rx, ((-y1p) - cyp) / ry)
    if (not fs) and (dt > 0):
        dt -= 2 * Math.PI
    elif fs and (dt < 0):
        dt += 2 * Math.PI
    n = Math.max(1, Math.ceil((Math.abs(dt) / (Math.PI / 2)) - 1e-9))
    out = []
    d = dt / n
    k = (4 / 3) * Math.tan(d / 4)
    cfor var i = 0; i < n; i += 1:
        def _cbk1eh_3(a):
            return [(cx + ((rx * Math.cos(a)) * c)) - ((ry * Math.sin(a)) * s), (cy + ((rx * Math.cos(a)) * s)) + ((ry * Math.sin(a)) * c)]
        def _cbk1eh_4(a):
            return [(((-rx) * Math.sin(a)) * c) - ((ry * Math.cos(a)) * s), (((-rx) * Math.sin(a)) * s) + ((ry * Math.cos(a)) * c)]
        var a1 = t1 + (i * d)
        var a2 = a1 + d
        var p = _cbk1eh_3
        var dv = _cbk1eh_4
        var P1 = p(a1)
        var P2 = p(a2)
        var D1 = dv(a1)
        var D2 = dv(a2)
        out.push([P1[0] + (k * D1[0]), P1[1] + (k * D1[1]), P2[0] - (k * D2[0]), P2[1] - (k * D2[1]), P2[0], P2[1]])
    return out
def parseD(d):
    tok = d.match(regex("[MLHVCSQTAZmlhvcsqtaz]|-?\\d*\\.?\\d+(?:e[-+]?\\d+)?", "gi")) or []
    i = 0
    cmd = ""
    cx = 0
    cy = 0
    sx = 0
    sy = 0
    var nodes = []
    var closed = False
    lastC = None
    started = False
    def _cbk1eh_5():
        js(r"""return parseFloat(tok[i++]);""")
    def _cbk1eh_6():
        return (i < tok.length) and (not regex("^[A-Za-z]$", "").test(tok[i]))
    num = _cbk1eh_5
    isNum = _cbk1eh_6
    def _cbk1eh_7(c1x, c1y, c2x, c2y, x, y, line):
        var a = nodes[nodes.length - 1]
        if not line:
            a.o = [c1x - a.x, c1y - a.y]
        nodes.push({"x": x, "y": y, "o": [0, 0], "i": [0, 0] if line else [x - c2x, y - c2y]})
        cx = x
        cy = y
    addSeg = _cbk1eh_7
    while i < tok.length:
        if regex("^[A-Za-z]$", "").test(tok[i]):
            js(r"""cmd = tok[i++];""")
        var rel = cmd == cmd.toLowerCase()
        var C = cmd.toUpperCase()
        if C == "Z":
            closed = True
            cx = sx
            cy = sy
            continue
        if C == "M":
            if started:
                return None
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            cx = sx = x
            cy = sy = y
            nodes.push({"x": x, "y": y, "o": [0, 0], "i": [0, 0]})
            started = True
            cmd = "l" if rel else "L"
            continue
        if C == "L":
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            addSeg(0, 0, 0, 0, x, y, True)
            lastC = None
        elif C == "H":
            var x = num()
            if rel:
                x += cx
            addSeg(0, 0, 0, 0, x, cy, True)
        elif C == "V":
            var y = num()
            if rel:
                y += cy
            addSeg(0, 0, 0, 0, cx, y, True)
        elif C == "C":
            var a = num()
            var b = num()
            var c = num()
            var dd = num()
            var x = num()
            var y = num()
            if rel:
                a += cx
                b += cy
                c += cx
                dd += cy
                x += cx
                y += cy
            addSeg(a, b, c, dd, x, y)
            lastC = [c, dd]
        elif C == "S":
            var c = num()
            var dd = num()
            var x = num()
            var y = num()
            if rel:
                c += cx
                dd += cy
                x += cx
                y += cy
            var rx1 = ((2 * cx) - lastC[0]) if lastC else cx
            var ry1 = ((2 * cy) - lastC[1]) if lastC else cy
            addSeg(rx1, ry1, c, dd, x, y)
            lastC = [c, dd]
        elif C == "Q":
            var qx = num()
            var qy = num()
            var x = num()
            var y = num()
            if rel:
                qx += cx
                qy += cy
                x += cx
                y += cy
            addSeg(cx + ((2 / 3) * (qx - cx)), cy + ((2 / 3) * (qy - cy)), x + ((2 / 3) * (qx - x)), y + ((2 / 3) * (qy - y)), x, y)
        elif C == "A":
            var rx = num()
            var ry = num()
            var ph = num()
            var fa = num()
            var fs = num()
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            def _cbk1eh_8(q):
                addSeg(q[0], q[1], q[2], q[3], q[4], q[5])
            arcToCubics(cx, cy, rx, ry, ph, fa, fs, x, y).forEach(_cbk1eh_8)
        else:
            return None
        if (not isNum()) and (i >= tok.length):
            break
    if nodes.length < 2:
        return None
    if closed:
        var f = nodes[0]
        var l = nodes[nodes.length - 1]
        if (nodes.length > 2) and (Math.hypot(f.x - l.x, f.y - l.y) < 0.01):
            f.i = l.i
            nodes.pop()
    return {"nodes": nodes, "closed": closed}
def toPath(e):
    if (e.shape == "path") and e.pn:
        return True
    sh = PL.SHAPES[e.shape]
    if (not sh) or (e.type != "shape"):
        return False
    d = sh.d(e.w, e.h, e.radius, e)
    r = parseD(d)
    if not r:
        return False
    def _cbk1eh_9(n):
        row = [n.x / e.w, n.y / e.h, n.o[0] / e.w, n.o[1] / e.h]
        if (Math.abs(n.i[0] - n.o[0]) > 1e-6) or (Math.abs(n.i[1] - n.o[1]) > 1e-6):
            row.push(n.i[0] / e.w, n.i[1] / e.h)
        return row
    e.pn = r.nodes.map(_cbk1eh_9)
    e.open = not r.closed
    e.shape = "path"
    return True
# ---------- the element frame: rotation and flips ----------
def frame(e):
    r = ((e.rot or 0) * Math.PI) / 180
    return {"cx": e.x + (e.w / 2), "cy": e.y + (e.h / 2), "c": Math.cos(r), "s": Math.sin(r), "fx": (-1) if e.flipX else 1, "fy": (-1) if e.flipY else 1}
def l2p(F, x, y):
    x *= F.fx
    y *= F.fy
    return [(F.cx + (x * F.c)) - (y * F.s), (F.cy + (x * F.s)) + (y * F.c)]
def v2p(F, x, y):
    x *= F.fx
    y *= F.fy
    return [(x * F.c) - (y * F.s), (x * F.s) + (y * F.c)]
def p2l(F, px, py):
    dx = px - F.cx
    dy = py - F.cy
    return [((dx * F.c) + (dy * F.s)) * F.fx, (((-dx) * F.s) + (dy * F.c)) * F.fy]
def p2v(F, vx, vy):
    return [((vx * F.c) + (vy * F.s)) * F.fx, (((-vx) * F.s) + (vy * F.c)) * F.fy]
active = False
layer = None
svg = None
el = None
nodes = []
closed = False
sel = []
drag = None
guides = []
bar = None
hover = None
sticky = False
def loadNodes():
    e = el
    F = frame(e)
    closed = not e.open
    rs = {}
    if e.rest and e.rest.i:
        def _cbk1eh_10(k):
            rs[k] = 1
        e.rest.i.forEach(_cbk1eh_10)
    def _cbk1eh_11(n, k):
        p = l2p(F, n[0] - (e.w / 2), n[1] - (e.h / 2))
        o = v2p(F, n[2], n[3])
        i = v2p(F, n[4], n[5])
        return {"x": p[0], "y": p[1], "ox": o[0], "oy": o[1], "ix": i[0], "iy": i[1], "rest": not (not rs[k])}
    nodes = PL.pnPix(e.pn, e.w, e.h, e.rest).map(_cbk1eh_11)
def bezier(a, b, t):
    u = 1 - t
    p0 = [a.x, a.y]
    p1 = [a.x + a.ox, a.y + a.oy]
    p2 = [b.x - b.ix, b.y - b.iy]
    p3 = [b.x, b.y]
    return [(((((u * u) * u) * p0[0]) + ((((3 * u) * u) * t) * p1[0])) + ((((3 * u) * t) * t) * p2[0])) + (((t * t) * t) * p3[0]), (((((u * u) * u) * p0[1]) + ((((3 * u) * u) * t) * p1[1])) + ((((3 * u) * t) * t) * p2[1])) + (((t * t) * t) * p3[1])]
def segs():
    n = nodes.length
    out = []
    cfor var i = 0; i < (n - (0 if closed else 1)); i += 1:
        out.push([nodes[i], nodes[(i + 1) % n], i])
    return out
def writeBack():
    def _cbk1eh_12(n):
        q = p2l(F, n.x, n.y)
        o = p2v(F, n.ox, n.oy)
        i = p2v(F, n.ix, n.iy)
        return {"x": q[0], "y": q[1], "ox": o[0], "oy": o[1], "ix": i[0], "iy": i[1]}
    e = el
    F = frame(e)
    L = nodes.map(_cbk1eh_12)
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    n = L.length
    sc = n if closed else (n - 1)
    cfor var s = 0; s < sc; s += 1:
        var a = L[s]
        var b = L[(s + 1) % n]
        cfor var t = 0; t <= 1.0001; t += 1 / 24:
            var u = 1 - t
            var px = (((((u * u) * u) * a.x) + ((((3 * u) * u) * t) * (a.x + a.ox))) + ((((3 * u) * t) * t) * (b.x - b.ix))) + (((t * t) * t) * b.x)
            var py = (((((u * u) * u) * a.y) + ((((3 * u) * u) * t) * (a.y + a.oy))) + ((((3 * u) * t) * t) * (b.y - b.iy))) + (((t * t) * t) * b.y)
            x1 = Math.min(x1, px)
            y1 = Math.min(y1, py)
            x2 = Math.max(x2, px)
            y2 = Math.max(y2, py)
    if sc < 1:
        x1 = x2 = L[0].x
        y1 = y2 = L[0].y
    bw = Math.max(1, x2 - x1)
    bh = Math.max(1, y2 - y1)
    cl = l2p(F, (x1 + x2) / 2, (y1 + y2) / 2)
    def _cbk1eh_13(q):
        row = [(q.x - x1) / bw, (q.y - y1) / bh, q.ox / bw, q.oy / bh]
        if (Math.abs(q.ix - q.ox) > 1e-6) or (Math.abs(q.iy - q.oy) > 1e-6):
            row.push(q.ix / bw, q.iy / bh)
        return row
    e.pn = L.map(_cbk1eh_13)
    ri = []
    def _cbk1eh_14(q, k):
        if q.rest:
            ri.push(k)
    nodes.forEach(_cbk1eh_14)
    if ri.length:
        e.rest = {"w": bw, "h": bh, "i": ri}
    else:
        del e.rest
    e.w = bw
    e.h = bh
    e.x = cl[0] - (bw / 2)
    e.y = cl[1] - (bh / 2)
    e.open = not closed
def dStr():
    d = ""
    def _cbk1eh_15(n, i):
        d += ("" if i else "M") + ("" if i else ((n.x + " ") + n.y))
    nodes.forEach(_cbk1eh_15)
    n = nodes.length
    d = (("M" + nodes[0].x) + " ") + nodes[0].y
    def _cbk1eh_16(s):
        a = s[0]
        b = s[1]
        if (((not a.ox) and (not a.oy)) and (not b.ix)) and (not b.iy):
            d += (("L" + b.x) + " ") + b.y
        else:
            d += (((((((((("C" + (a.x + a.ox)) + " ") + (a.y + a.oy)) + " ") + (b.x - b.ix)) + " ") + (b.y - b.iy)) + " ") + b.x) + " ") + b.y
    segs().forEach(_cbk1eh_16)
    return d + ("Z" if closed else "")
# ---------- drawing the editor ----------
def draw():
    if not svg:
        return
    k = scale() or 1
    c = 1 / k
    h = ""
    if not el:
        svg.innerHTML = ""
        return
    h += ((("<path d=\"" + dStr()) + "\" fill=\"none\" stroke=\"#3b82f6\" stroke-width=\"") + (1.5 * c)) + "\"/>"
    def _cbk1eh_17(g):
        h += (((((((((("<line x1=\"" + g.v) + "\" y1=\"-20000\" x2=\"") + g.v) + "\" y2=\"40000\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>") if (g.v != None) else (((((((((("<line x1=\"-20000\" y1=\"" + g.h) + "\" x2=\"40000\" y2=\"") + g.h) + "\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>")
    guides.forEach(_cbk1eh_17)
    def _cbk1eh_18(n, i):
        on = sel.indexOf(i) >= 0
        near = on or ((hover and (hover.kind == "node")) and (hover.i == i))
        if on:
            def _cbk1eh_19(hv):
                if hv[0] or hv[1]:
                    h += ((((((((((((((((("<line x1=\"" + n.x) + "\" y1=\"") + n.y) + "\" x2=\"") + (n.x + hv[0])) + "\" y2=\"") + (n.y + hv[1])) + "\" stroke=\"#3b82f6\" stroke-width=\"") + (1.4 * c)) + "\"/><circle cx=\"") + (n.x + hv[0])) + "\" cy=\"") + (n.y + hv[1])) + "\" r=\"") + (4.5 * c)) + "\" fill=\"#fff\" stroke=\"#3b82f6\" stroke-width=\"") + (1.6 * c)) + "\"/>"
            [[n.ox, n.oy], [-n.ix, -n.iy]].forEach(_cbk1eh_19)
        r = (5.5 if near else 4.5) * c
        smooth = ((Math.abs(n.ox - n.ix) < 1e-6) and (Math.abs(n.oy - n.iy) < 1e-6)) and (n.ox or n.oy)
        h += ((((((((((((("<circle cx=\"" + n.x) + "\" cy=\"") + n.y) + "\" r=\"") + (r * 1.05)) + "\"") if smooth else (((((((((("<rect x=\"" + (n.x - r)) + "\" y=\"") + (n.y - r)) + "\" width=\"") + (r * 2)) + "\" height=\"") + (r * 2)) + "\" rx=\"") + c) + "\"")) + " fill=\"") + ("#ff8a1f" if on else "#fff")) + "\" stroke=\"") + ("#c2570a" if on else "#ff8a1f")) + "\" stroke-width=\"") + (2 * c)) + "\"/>"
        if n.rest:
            h += ((((((((((("<circle cx=\"" + n.x) + "\" cy=\"") + n.y) + "\" r=\"") + (r * 1.9)) + "\" fill=\"none\" stroke=\"#22d3ee\" stroke-width=\"") + (1.6 * c)) + "\" stroke-dasharray=\"") + (3 * c)) + " ") + (2.5 * c)) + "\"/>"
    nodes.forEach(_cbk1eh_18)
    if hover and (hover.kind == "seg"):
        h += ((((((((((((((((((("<circle cx=\"" + hover.x) + "\" cy=\"") + hover.y) + "\" r=\"") + (5 * c)) + "\" fill=\"#3b82f6\" opacity=\".7\"/><path d=\"M") + (hover.x - (3 * c))) + " ") + hover.y) + "H") + (hover.x + (3 * c))) + "M") + hover.x) + " ") + (hover.y - (3 * c))) + "V") + (hover.y + (3 * c))) + "\" stroke=\"#fff\" stroke-width=\"") + (1.6 * c)) + "\"/>"
    svg.innerHTML = h
# ---------- hit testing ----------
def hit(pos):
    k = scale() or 1
    tol = 9 / k
    cfor var i = 0; i < nodes.length; i += 1:
        if sel.indexOf(i) < 0:
            continue
        var n = nodes[i]
        if (Math.hypot(pos.x - (n.x + n.ox), pos.y - (n.y + n.oy)) < tol) and (n.ox or n.oy):
            return {"kind": "out", "i": i}
        if (Math.hypot(pos.x - (n.x - n.ix), pos.y - (n.y - n.iy)) < tol) and (n.ix or n.iy):
            return {"kind": "in", "i": i}
    cfor var j = nodes.length - 1; j >= 0; j -= 1:
        if Math.hypot(pos.x - nodes[j].x, pos.y - nodes[j].y) < tol:
            return {"kind": "node", "i": j}
    best = None
    bd = tol
    def _cbk1eh_20(s):
        cfor var t = 0; t <= 1.0001; t += 1 / 40:
            var p = bezier(s[0], s[1], t)
            var d = Math.hypot(p[0] - pos.x, p[1] - pos.y)
            if d < bd:
                bd = d
                best = {"kind": "seg", "seg": s[2], "t": t, "x": p[0], "y": p[1]}
    segs().forEach(_cbk1eh_20)
    return best
def elementAt(pos):
    els = pg().els.slice().reverse()
    cfor var i = 0; i < els.length; i += 1:
        var e = els[i]
        if (e.hidden or e.locked) or (e.type != "shape"):
            continue
        var F = frame(e)
        var q = p2l(F, pos.x, pos.y)
        if (Math.abs(q[0]) <= ((e.w / 2) + 3)) and (Math.abs(q[1]) <= ((e.h / 2) + 3)):
            return e
    return None
# ---------- changing nodes ----------
def insertNode(segI, t):
    def _cbk1eh_21(p, q):
        return [p[0] + ((q[0] - p[0]) * t), p[1] + ((q[1] - p[1]) * t)]
    a = nodes[segI]
    b = nodes[(segI + 1) % nodes.length]
    mix = _cbk1eh_21
    P0 = [a.x, a.y]
    P1 = [a.x + a.ox, a.y + a.oy]
    P2 = [b.x - b.ix, b.y - b.iy]
    P3 = [b.x, b.y]
    P01 = mix(P0, P1)
    P12 = mix(P1, P2)
    P23 = mix(P2, P3)
    P012 = mix(P01, P12)
    P123 = mix(P12, P23)
    M = mix(P012, P123)
    straight = (((not a.ox) and (not a.oy)) and (not b.ix)) and (not b.iy)
    m = {"x": M[0], "y": M[1], "ox": 0 if straight else (P123[0] - M[0]), "oy": 0 if straight else (P123[1] - M[1]), "ix": 0 if straight else (M[0] - P012[0]), "iy": 0 if straight else (M[1] - P012[1])}
    if not straight:
        a.ox = P01[0] - a.x
        a.oy = P01[1] - a.y
        b.ix = b.x - P23[0]
        b.iy = b.y - P23[1]
    nodes.splice(segI + 1, 0, m)
    return segI + 1
def removeSel():
    if not sel.length:
        return
    keep = nodes.length - sel.length
    if keep < 2:
        return
    def _cbk1eh_22(n, i):
        return sel.indexOf(i) < 0
    nodes = nodes.filter(_cbk1eh_22)
    sel = []
    flush(True)
def makeRest():
    if not sel.length:
        return
    def _cbk1eh_23(i):
        return nodes[i].rest
    all = sel.every(_cbk1eh_23)
    def _cbk1eh_24(i):
        nodes[i].rest = not all
    sel.forEach(_cbk1eh_24)
    flush(True)
    X.toast and X.toast("Those points stretch with the shape again!" if all else "Resting points! They keep their size and stay put near the edge when you resize!")
def makeCorner():
    def _cbk1eh_25(i):
        n = nodes[i]
        n.ox = n.oy = n.ix = n.iy = 0
    sel.forEach(_cbk1eh_25)
    flush(True)
def makeSmooth():
    N = nodes.length
    def _cbk1eh_26(i):
        n = nodes[i]
        pv = nodes[((i - 1) + N) % N]
        nx = nodes[(i + 1) % N]
        if (not closed) and ((i == 0) or (i == (N - 1))):
            var o = nx if (i == 0) else pv
            var dx = (o.x - n.x) / 3
            var dy = (o.y - n.y) / 3
            if i == 0:
                n.ox = dx
                n.oy = dy
                n.ix = dx
                n.iy = dy
            else:
                n.ox = -dx
                n.oy = -dy
                n.ix = -dx
                n.iy = -dy
            return
        var dx = (nx.x - pv.x) / 6
        var dy = (nx.y - pv.y) / 6
        n.ox = n.ix = dx
        n.oy = n.iy = dy
    sel.forEach(_cbk1eh_26)
    flush(True)
def toggleClose():
    closed = not closed
    flush(True)
def flush(commit):
    writeBack()
    P.drawPage()
    draw()
    if commit:
        P.commit()
        P.select([el.id])
        updateBar()
# ---------- the pointer ----------
def snapNode(pos, e, skip):
    guides = []
    if e.altKey:
        return pos
    k = scale() or 1
    tol = 8 / k
    p = pg()
    xs = [0, p.w / 2, p.w]
    ys = [0, p.h / 2, p.h]
    x = pos.x
    y = pos.y
    def _cbk1eh_27(n, i):
        if skip.indexOf(i) < 0:
            xs.push(n.x)
            ys.push(n.y)
    nodes.forEach(_cbk1eh_27)
    def _cbk1eh_28(o):
        if ((o == el) or o.hidden) or (o.type == "adjust"):
            return
        xs.push(o.x, o.x + (o.w / 2), o.x + o.w)
        ys.push(o.y, o.y + (o.h / 2), o.y + o.h)
    p.els.forEach(_cbk1eh_28)
    # a point of another shape wins: the node lands exactly on it
    bestPt = None
    def _cbk1eh_29(o):
        if (((o == el) or o.hidden) or (o.type == "adjust")) or (not PL.vertsOf):
            return
        def _cbk1eh_30(q):
            d = Math.hypot(q[0] - pos.x, q[1] - pos.y)
            if (d < tol) and ((not bestPt) or (d < bestPt.d)):
                bestPt = {"d": d, "q": q}
        PL.vertsOf(o).forEach(_cbk1eh_30)
    p.els.forEach(_cbk1eh_29)
    def _cbk1eh_31(n, i):
        if skip.indexOf(i) < 0:
            var d = Math.hypot(n.x - pos.x, n.y - pos.y)
            if (d < tol) and ((not bestPt) or (d < bestPt.d)):
                bestPt = {"d": d, "q": [n.x, n.y]}
    nodes.forEach(_cbk1eh_31)
    if bestPt:
        guides.push({"v": bestPt.q[0]}, {"h": bestPt.q[1]})
        return {"x": bestPt.q[0], "y": bestPt.q[1]}
    bx = None
    by = None
    dx = tol
    dy = tol
    def _cbk1eh_32(v):
        d = Math.abs(v - x)
        if d < dx:
            dx = d
            bx = v
    xs.forEach(_cbk1eh_32)
    def _cbk1eh_33(v):
        d = Math.abs(v - y)
        if d < dy:
            dy = d
            by = v
    ys.forEach(_cbk1eh_33)
    if bx != None:
        x = bx
        guides.push({"v": bx})
    if by != None:
        y = by
        guides.push({"h": by})
    return {"x": x, "y": y}
def down(e):
    if e.button != 0:
        return
    e.preventDefault()
    layer.setPointerCapture(e.pointerId)
    pos = toPage(e)
    h = hit(pos) if el else None
    if h and ((h.kind == "out") or (h.kind == "in")):
        drag = {"kind": h.kind, "i": h.i, "broke": e.altKey}
        return
    if h and (h.kind == "node"):
        if e.shiftKey:
            var at = sel.indexOf(h.i)
            if at >= 0:
                sel.splice(at, 1)
            else:
                sel.push(h.i)
        elif sel.indexOf(h.i) < 0:
            sel = [h.i]
        def _cbk1eh_34(i):
            return [i, nodes[i].x, nodes[i].y]
        drag = {"kind": "move", "sx": pos.x, "sy": pos.y, "base": sel.map(_cbk1eh_34), "moved": False}
        updateBar()
        draw()
        return
    if h and (h.kind == "seg"):
        var ni = insertNode(h.seg, h.t)
        sel = [ni]
        flush(False)
        drag = {"kind": "move", "sx": pos.x, "sy": pos.y, "base": [[ni, nodes[ni].x, nodes[ni].y]], "moved": False, "fresh": True}
        updateBar()
        return
    o = elementAt(pos)
    if o:
        if not toPath(o):
            X.toast and X.toast("That shape has holes. Use the Release button in the bar to split it into paths you can edit!")
            return
        select(o)
        return
    sel = []
    draw()
    updateBar()
def move(e):
    pos = toPage(e)
    if not drag:
        var h = hit(pos) if el else None
        var nh = h if (h and ((h.kind == "seg") or (h.kind == "node"))) else None
        if ((nh and (not hover)) or ((not nh) and hover)) or ((nh and hover) and ((((nh.kind != hover.kind) or (nh.i != hover.i)) or (nh.seg != hover.seg)) or (Math.abs(nh.t - hover.t) > 0.01))):
            hover = nh
            draw()
        return
    if drag.kind == "move":
        var dx = pos.x - drag.sx
        var dy = pos.y - drag.sy
        if ((not drag.moved) and (Math.hypot(dx, dy) < (2 / (scale() or 1)))) and (not drag.fresh):
            return
        drag.moved = True
        if e.shiftKey:
            if Math.abs(dx) > Math.abs(dy):
                dy = 0
            else:
                dx = 0
        if drag.base.length == 1:
            var b = drag.base[0]
            var s = snapNode({"x": b[1] + dx, "y": b[2] + dy}, e, [b[0]])
            nodes[b[0]].x = s.x
            nodes[b[0]].y = s.y
        else:
            guides = []
            def _cbk1eh_35(b):
                nodes[b[0]].x = b[1] + dx
                nodes[b[0]].y = b[2] + dy
            drag.base.forEach(_cbk1eh_35)
        flush(False)
        return
    n = nodes[drag.i]
    vx = pos.x - n.x
    vy = pos.y - n.y
    if drag.kind == "in":
        vx = -vx
        vy = -vy
    if e.shiftKey:
        var an = Math.atan2(vy, vx)
        var st = Math.PI / 4
        var ar = Math.round(an / st) * st
        var ln = Math.hypot(vx, vy)
        vx = Math.cos(ar) * ln
        vy = Math.sin(ar) * ln
    else:
        var an2 = Math.atan2(vy, vx)
        var ar2 = Math.round(an2 / (Math.PI / 4)) * (Math.PI / 4)
        if Math.abs(an2 - ar2) < 0.05:
            var l2 = Math.hypot(vx, vy)
            vx = Math.cos(ar2) * l2
            vy = Math.sin(ar2) * l2
    if Math.abs(vx) < 1e-9:
        vx = 0
    if Math.abs(vy) < 1e-9:
        vy = 0
    guides = []
    linked = not (e.altKey or drag.broke)
    if drag.kind == "out":
        var oldO = Math.hypot(n.ox, n.oy)
        var oldI = Math.hypot(n.ix, n.iy)
        var wasLinked = ((oldO < 1e-6) or (oldI < 1e-6)) or ((Math.abs((n.ox * n.iy) - (n.oy * n.ix)) < (1e-4 * Math.max(1, oldO * oldI))) and (((n.ox * n.ix) + (n.oy * n.iy)) > 0))
        n.ox = vx
        n.oy = vy
        if linked and wasLinked:
            var L = Math.hypot(vx, vy) or 1
            var li = L if (oldI < 1e-6) else oldI
            n.ix = (vx / L) * li
            n.iy = (vy / L) * li
    else:
        var oldO2 = Math.hypot(n.ox, n.oy)
        var oldI2 = Math.hypot(n.ix, n.iy)
        var wasLinked2 = ((oldO2 < 1e-6) or (oldI2 < 1e-6)) or ((Math.abs((n.ox * n.iy) - (n.oy * n.ix)) < (1e-4 * Math.max(1, oldO2 * oldI2))) and (((n.ox * n.ix) + (n.oy * n.iy)) > 0))
        n.ix = vx
        n.iy = vy
        if linked and wasLinked2:
            var L2 = Math.hypot(vx, vy) or 1
            var lo = L2 if (oldO2 < 1e-6) else oldO2
            n.ox = (vx / L2) * lo
            n.oy = (vy / L2) * lo
    flush(False)
def up(e):
    if drag and (((drag.moved or (drag.kind == "in")) or (drag.kind == "out")) or drag.fresh):
        guides = []
        flush(True)
    drag = None
    guides = []
    try:
        layer.releasePointerCapture(e.pointerId)
    except Exception as x:
        pass
    draw()
def dbl(e):
    pos = toPage(e)
    h = hit(pos) if el else None
    # double-click a round handle on a smooth node to take that handle away: the node keeps just the other one (a one-sided smooth node)
    if h and ((h.kind == "out") or (h.kind == "in")):
        var hn = nodes[h.i]
        if h.kind == "out":
            hn.ox = 0
            hn.oy = 0
        else:
            hn.ix = 0
            hn.iy = 0
        drag = None
        sel = [h.i]
        flush(True)
        return
    if h and (h.kind == "node"):
        var n = nodes[h.i]
        sel = [h.i]
        if ((n.ox or n.oy) or n.ix) or n.iy:
            makeCorner()
        else:
            makeSmooth()
    elif not h:
        var o = elementAt(pos)
        if not o:
            stop()
# ---------- starting, stopping, the bar ----------
def select(e):
    el = e
    P.select([e.id])
    loadNodes()
    sel = []
    hover = None
    updateBar()
    draw()
def updateBar():
    if not bar:
        return
    bar.classList.toggle("has", not (not el))
    bar.querySelector("[data-a=del]").disabled = (not sel.length) or ((nodes.length - sel.length) < 2)
    bar.querySelector("[data-a=cor]").disabled = not sel.length
    bar.querySelector("[data-a=smo]").disabled = not sel.length
    rb = bar.querySelector("[data-a=rest]")
    rb.disabled = not sel.length
    def _cbk1eh_36(i):
        return nodes[i].rest
    rb.classList.toggle("on", (not (not sel.length)) and sel.every(_cbk1eh_36))
    bar.querySelector("[data-a=close] span").textContent = "Open path" if closed else "Close path"
    bar.querySelector("em").textContent = ((nodes.length + " nodes") + (((", " + sel.length) + " selected") if sel.length else "")) if el else "Click a shape"
def start(target):
    if active:
        if target:
            select(target)
        return
    def _cbk1eh_37(e):
        return (ids.indexOf(e.id) >= 0) and (e.type == "shape")
    ids = P.sel()
    cand = target or pg().els.filter(_cbk1eh_37)[0]
    active = True
    el = None
    nodes = []
    sel = []
    page = $("page")
    layer = document.createElement("div")
    layer.className = "pen-layer"
    layer.style.cursor = "default"
    svg = document.createElementNS(NS, "svg")
    svg.setAttribute("class", "pen-svg")
    svg.setAttribute("viewBox", (("0 0 " + pg().w) + " ") + pg().h)
    svg.setAttribute("preserveAspectRatio", "none")
    layer.appendChild(svg)
    page.appendChild(layer)
    document.body.classList.add("pen-on", "ne-on")
    layer.addEventListener("pointerdown", down)
    layer.addEventListener("pointermove", move)
    layer.addEventListener("pointerup", up)
    layer.addEventListener("dblclick", dbl)
    bar = document.createElement("div")
    bar.className = "nebar"
    bar.innerHTML = "<b>Node editor</b><em></em><i></i><button type=\"button\" data-a=\"cor\">Corner</button><button type=\"button\" data-a=\"smo\">Smooth</button><button type=\"button\" data-a=\"rest\" title=\"Resting point: the area around it will not stretch when you resize the shape\">Resting point</button><button type=\"button\" data-a=\"del\">Delete node</button><button type=\"button\" data-a=\"close\"><span>Close path</span></button><button type=\"button\" data-a=\"done\" class=\"pri\">Done</button>"
    $("work").appendChild(bar)
    def _cbk1eh_38(ev):
        b = ev.target.closest("button")
        if (not b) or b.disabled:
            return
        a = b.dataset.a
        if a == "cor":
            makeCorner()
        elif a == "smo":
            makeSmooth()
        elif a == "rest":
            makeRest()
        elif a == "del":
            removeSel()
        elif (a == "close") and el:
            toggleClose()
        elif a == "done":
            if window.PallyTools:
                PallyTools.set("select")
            else:
                stop()
    bar.onclick = _cbk1eh_38
    if cand and toPath(cand):
        P.commit()
        select(cand)
    else:
        updateBar()
        X.toast and X.toast("Node editor! Click a shape to edit its nodes!")
    if window.PallyTools:
        PallyTools.mark("node")
    draw()
def stop():
    if not active:
        return
    active = False
    if layer:
        layer.remove()
    if bar:
        bar.remove()
    layer = svg = bar = None
    el = None
    nodes = []
    sel = []
    drag = None
    hover = None
    guides = []
    document.body.classList.remove("pen-on", "ne-on")
    if window.PallyTools and document.querySelector("#rail .tool.on[data-tool=node]"):
        PallyTools.mark("select")
def refresh():
    if (not active) or (not el):
        return
    def _cbk1eh_39(o):
        return o.id == el.id
    f = pg().els.filter(_cbk1eh_39)[0]
    if (not f) or (not f.pn):
        el = None
        nodes = []
        sel = []
        updateBar()
        draw()
        return
    el = f
    loadNodes()
    def _cbk1eh_40(i):
        return i < nodes.length
    sel = sel.filter(_cbk1eh_40)
    updateBar()
    draw()
def _cbk1eh_41(e):
    if not active:
        return
    t = e.target
    if t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    k = e.key
    if (e.ctrlKey or e.metaKey) and ((k.toLowerCase() == "z") or (k.toLowerCase() == "y")):
        setTimeout(refresh, 40)
        return
    if ((e.ctrlKey or e.metaKey) and (k.toLowerCase() == "a")) and el:
        e.preventDefault()
        e.stopImmediatePropagation()
        def _cbk1eh_42(n, i):
            return i
        sel = nodes.map(_cbk1eh_42)
        updateBar()
        draw()
        return
    if (e.ctrlKey or e.metaKey) or e.altKey:
        return
    if (k == "Escape") or (k == "Enter"):
        e.preventDefault()
        e.stopImmediatePropagation()
        if window.PallyTools:
            PallyTools.set("select")
        else:
            stop()
    elif ((k == "Delete") or (k == "Backspace")) and el:
        e.preventDefault()
        e.stopImmediatePropagation()
        removeSel()
    elif (regex("^Arrow", "").test(k) and el) and sel.length:
        e.preventDefault()
        e.stopImmediatePropagation()
        var st = 10 if e.shiftKey else 1
        var dx = (-st) if (k == "ArrowLeft") else (st if (k == "ArrowRight") else 0)
        var dy = (-st) if (k == "ArrowUp") else (st if (k == "ArrowDown") else 0)
        def _cbk1eh_43(i):
            nodes[i].x += dx
            nodes[i].y += dy
        sel.forEach(_cbk1eh_43)
        flush(True)
window.addEventListener("keydown", _cbk1eh_41, True)
def _cbk1eh_44(e):
    if (active and e.target.closest) and e.target.closest("#undo, #redo"):
        setTimeout(refresh, 60)
window.addEventListener("click", _cbk1eh_44, True)
# double-click a shape with the Select tool to edit its nodes
def _cbk1eh_45(e):
    if active or (not e.target.closest):
        return
    n = e.target.closest("#els .el")
    if (not n) or (n.dataset.id == None):
        return
    def _cbk1eh_46(q):
        return q.id == n.dataset.id
    o = pg().els.filter(_cbk1eh_46)[0]
    if (not o) or (o.type != "shape"):
        return
    if (window.PallyDraw and PallyDraw.mode) and PallyDraw.mode():
        return
    if (window.PallyPen and PallyPen.isOn) and PallyPen.isOn():
        return
    e.preventDefault()
    P.select([o.id])
    if window.PallyTools:
        PallyTools.set("node")
    else:
        start(o)
document.addEventListener("dblclick", _cbk1eh_45)
def _cbk1eh_47():
    return active
window.PallyNode = {"_arc": arcToCubics, "start": start, "stop": stop, "isOn": _cbk1eh_47, "toPath": toPath}
