# radix: js wrap
# Pally Pen (Unlicense / CC0): draw your own shapes with points and curves, with snapping.
# Click for a corner point, click and drag for a smooth curve, click the first point to close the shape, Enter or double-click to leave it open.
# Snaps (hold Alt to switch them off for a moment): other things' corners, edges and centers, the page edges and center, the grid, your own points,
# and Shift keeps the line at 0, 45 or 90 degrees. Esc cancels, Backspace takes the last point back.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PLg = window.PL
if ((not P) or (not X)) or (not PLg):
    return
def _cbwrm8_1(id):
    return document.getElementById(id)
$ = _cbwrm8_1
NS = "http://www.w3.org/2000/svg"
opt = {"objects": True, "grid": True, "angle": True, "symmetry": True, "parallel": True, "lines": True, "equal": True}
try:
    var o = JSON.parse(localStorage.getItem("pally_pen_snap") or "null")
    if o:
        opt = Object.assign(opt, o)
except Exception as e:
    pass
redo = []
savedUR = None
active = False
layer = None
svg = None
nodes = []
closed = False
cur = None
drag = None
snapInfo = None
btn = None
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
# ---------- snapping ----------
def targets():
    p = pg()
    xs = [0, p.w / 2, p.w]
    ys = [0, p.h / 2, p.h]
    pts = []
    if opt.objects:
        def _cbwrm8_2(e):
            if e.hidden:
                return
            l = e.x
            r = e.x + e.w
            t = e.y
            b = e.y + e.h
            xs.push(l, (l + r) / 2, r)
            ys.push(t, (t + b) / 2, b)
            pts.push([l, t], [r, t], [l, b], [r, b], [(l + r) / 2, (t + b) / 2])
        p.els.forEach(_cbwrm8_2)
    def _cbwrm8_3(n):
        xs.push(n.x)
        ys.push(n.y)
        pts.push([n.x, n.y])
    nodes.forEach(_cbwrm8_3)
    return {"xs": xs, "ys": ys, "pts": pts}
def snap0(pos, e, from_):
    snapInfo = {"v": [], "h": [], "pt": None, "why": ""}
    if e and e.altKey:
        return pos
    k = scale() or 1
    tol = 9 / k
    x = pos.x
    y = pos.y
    T = targets()
    why = []
    # the first point closes the shape
    if (nodes.length > 2) and (Math.hypot(nodes[0].x - x, nodes[0].y - y) < (12 / k)):
        snapInfo.pt = [nodes[0].x, nodes[0].y]
        snapInfo.why = "Close the shape"
        return {"x": nodes[0].x, "y": nodes[0].y, "close": True}
    # angle: keep 0, 45 or 90 degrees from the previous point
    if (from_ and (not (e and e.shiftKey))) and opt.angle:
        var dx0 = x - from_.x
        var dy0 = y - from_.y
        var a0 = Math.atan2(dy0, dx0)
        var st0 = Math.PI / 4
        var ar0 = Math.round(a0 / st0) * st0
        if (Math.hypot(dx0, dy0) > (12 / k)) and (Math.abs(a0 - ar0) < 0.052):
            var l0 = Math.hypot(dx0, dy0)
            x = from_.x + (Math.cos(ar0) * l0)
            y = from_.y + (Math.sin(ar0) * l0)
            if Math.abs(x - from_.x) < 1e-9:
                x = from_.x
            if Math.abs(y - from_.y) < 1e-9:
                y = from_.y
            why.push("Angle")
    if (from_ and ((e and e.shiftKey) or False)) and opt.angle:
        var dx = x - from_.x
        var dy = y - from_.y
        var a = Math.atan2(dy, dx)
        var st = Math.PI / 4
        var ar = Math.round(a / st) * st
        var len = Math.hypot(dx, dy)
        x = from_.x + (Math.cos(ar) * len)
        y = from_.y + (Math.sin(ar) * len)
        why.push("Angle")
    # symmetry: a point that mirrors one of your points across another one (an isosceles triangle, a vase, a heart...), wherever they are
    xLock = False
    yLock = False
    if (opt.symmetry != False) and (nodes.length >= 2):
        var fb = None
        var fd = tol * 1.4
        var px = None
        var pdx = tol
        var py = None
        var pdy = tol
        def _cbwrm8_4(A):
            def _cbwrm8_5(P):
                if A == P:
                    return
                mx = (2 * P.x) - A.x
                my = (2 * P.y) - A.y
                var d1 = Math.hypot(mx - x, A.y - y)
                if d1 < fd:
                    fd = d1
                    fb = {"kind": "full", "axis": "v", "A": A, "P": P, "x": mx, "y": A.y}
                d2 = Math.hypot(A.x - x, my - y)
                if d2 < fd:
                    fd = d2
                    fb = {"kind": "full", "axis": "h", "A": A, "P": P, "x": A.x, "y": my}
                e1 = Math.abs(mx - x)
                if e1 < pdx:
                    pdx = e1
                    px = {"kind": "x", "axis": "v", "A": A, "P": P, "x": mx}
                e2 = Math.abs(my - y)
                if e2 < pdy:
                    pdy = e2
                    py = {"kind": "y", "axis": "h", "A": A, "P": P, "y": my}
            nodes.forEach(_cbwrm8_5)
        nodes.forEach(_cbwrm8_4)
        # flipped versions count as symmetric too: the point turned half way round another point, and the point mirrored across any side you already drew (at any angle)
        def _cbwrm8_6(A):
            def _cbwrm8_7(P):
                if A == P:
                    return
                mx = (2 * P.x) - A.x
                my = (2 * P.y) - A.y
                d3 = Math.hypot(mx - x, my - y)
                if d3 < fd:
                    fd = d3
                    fb = {"kind": "full", "axis": "p", "A": A, "P": P, "x": mx, "y": my}
            nodes.forEach(_cbwrm8_7)
        nodes.forEach(_cbwrm8_6)
        cfor var qi2 = 0; qi2 < (nodes.length - 1); qi2 += 1:
            var Q = nodes[qi2]
            var R = nodes[qi2 + 1]
            var ux2 = R.x - Q.x
            var uy2 = R.y - Q.y
            var ul = Math.hypot(ux2, uy2)
            if ul < 10:
                continue
            ux2 /= ul
            uy2 /= ul
            def _cbwrm8_8(A):
                if (A == Q) or (A == R):
                    return
                t2 = ((A.x - Q.x) * ux2) + ((A.y - Q.y) * uy2)
                fx2 = Q.x + (ux2 * t2)
                fy2 = Q.y + (uy2 * t2)
                mx = (2 * fx2) - A.x
                my = (2 * fy2) - A.y
                if Math.hypot(mx - A.x, my - A.y) < (14 / k):
                    return
                d4 = Math.hypot(mx - x, my - y)
                if d4 < fd:
                    fd = d4
                    fb = {"kind": "full", "axis": "l", "A": A, "P": {"x": fx2, "y": fy2}, "Q": Q, "R": R, "x": mx, "y": my}
            nodes.forEach(_cbwrm8_8)
        if fb:
            snapInfo.sym = fb
            snapInfo.why = "Symmetric (flipped round)" if (fb.axis == "p") else ("Symmetric (mirrored across a side)" if (fb.axis == "l") else "Symmetric")
            return {"x": fb.x, "y": fb.y}
        if px:
            x = px.x
            xLock = True
            snapInfo.sym = px
            why.push("Symmetric")
        elif py:
            y = py.y
            yLock = True
            snapInfo.sym = py
            why.push("Symmetric")
    # parallel: a new side that is parallel to one you already drew (a parallelogram, a slanted bar), and the same length when it lines up exactly
    if (opt.parallel != False) and (nodes.length >= 3):
        var L = nodes[nodes.length - 1]
        var pf = None
        var pfd = tol * 1.4
        var pdir = None
        var pdd = tol
        cfor var qi = 0; qi < (nodes.length - 2); qi += 1:
            var qa = nodes[qi]
            var qb = nodes[qi + 1]
            var vx = qb.x - qa.x
            var vy = qb.y - qa.y
            var vl = Math.hypot(vx, vy)
            if vl < 10:
                continue
            def _cbwrm8_9(sg):
                cx = L.x + (sg * vx)
                cy = L.y + (sg * vy)
                d = Math.hypot(cx - x, cy - y)
                if d < pfd:
                    pfd = d
                    pf = {"a": qa, "b": qb, "x": cx, "y": cy}
            [1, -1].forEach(_cbwrm8_9)
            var ux = vx / vl
            var uy = vy / vl
            var rx = x - L.x
            var ry = y - L.y
            var t = (rx * ux) + (ry * uy)
            var perp = Math.abs(((-rx) * uy) + (ry * ux))
            if (perp < pdd) and (Math.abs(t) > (14 / k)):
                pdd = perp
                pdir = {"a": qa, "b": qb, "x": L.x + (ux * t), "y": L.y + (uy * t)}
        if pf:
            snapInfo.par = {"kind": "full", "a": pf.a, "b": pf.b, "L": L, "x": pf.x, "y": pf.y}
            snapInfo.why = "Parallel, same length"
            return {"x": pf.x, "y": pf.y}
        if pdir:
            x = pdir.x
            y = pdir.y
            xLock = True
            yLock = True
            snapInfo.par = {"kind": "dir", "a": pdir.a, "b": pdir.b, "L": L, "x": x, "y": y}
            why.push("Parallel")
    # same length: the new side is as long as a straight side you already drew (a square corner, a letter with equal stems)
    if (opt.equal != False) and (nodes.length >= 2):
        var EL = nodes[nodes.length - 1]
        var ed = Math.hypot(x - EL.x, y - EL.y)
        var ek = None
        var ekd = tol * 1.3
        if ed > (20 / k):
            cfor var ei = 0; ei < (nodes.length - 1); ei += 1:
                var ea = nodes[ei]
                var eb = nodes[ei + 1]
                if ((ea.hx or ea.hy) or eb.hx) or eb.hy:
                    continue
                var el = Math.hypot(eb.x - ea.x, eb.y - ea.y)
                var dd2 = Math.abs(el - ed)
                if (el > (20 / k)) and (dd2 < ekd):
                    ekd = dd2
                    ek = {"a": ea, "b": eb, "len": el}
        if ek:
            var ef = ek.len / ed
            x = EL.x + ((x - EL.x) * ef)
            y = EL.y + ((y - EL.y) * ef)
            xLock = True
            yLock = True
            snapInfo.eq = {"a": ek.a, "b": ek.b, "L": EL, "x": x, "y": y}
            why.push("Same length")
    # points first (they win), then lines
    best = None
    bd = tol
    def _cbwrm8_10(q):
        d = Math.hypot(q[0] - x, q[1] - y)
        if d < bd:
            bd = d
            best = q
    T.pts.forEach(_cbwrm8_10)
    if best:
        x = best[0]
        y = best[1]
        snapInfo.pt = best
        why.push("Point")
    else:
        var bx = None
        var by = None
        var dxm = tol
        var dym = tol
        if (not xLock) and (opt.lines != False):
            def _cbwrm8_11(v):
                d = Math.abs(v - x)
                if d < dxm:
                    dxm = d
                    bx = v
            T.xs.forEach(_cbwrm8_11)
        if (not yLock) and (opt.lines != False):
            def _cbwrm8_12(v):
                d = Math.abs(v - y)
                if d < dym:
                    dym = d
                    by = v
            T.ys.forEach(_cbwrm8_12)
        if bx != None:
            x = bx
            snapInfo.v.push(bx)
            why.push("Edge")
        if by != None:
            y = by
            snapInfo.h.push(by)
        if opt.grid:
            var g = PallyPro.gridSize() if (window.PallyPro and PallyPro.gridSize) else 0
            if g:
                if (bx == None) and (not xLock):
                    x = Math.round(x / g) * g
                if (by == None) and (not yLock):
                    y = Math.round(y / g) * g
                if ((bx == None) and (not xLock)) or ((by == None) and (not yLock)):
                    why.push("Grid")
    snapInfo.why = why.join(" + ")
    return {"x": x, "y": y}
# ---------- the preview ----------
def d1(list, close, curPt):
    def _cbwrm8_13(n):
        return [n.x, n.y, n.hx or 0, n.hy or 0]
    pn = list.map(_cbwrm8_13)
    d = PLg.pathD(pn, close, 1, 1)
    if (curPt and list.length) and (not close):
        var a = list[list.length - 1]
        d += ((((((((((("C" + (a.x + a.hx)) + " ") + (a.y + a.hy)) + " ") + curPt.x) + " ") + curPt.y) + " ") + curPt.x) + " ") + curPt.y) if (a.hx or a.hy) else ((("L" + curPt.x) + " ") + curPt.y)
    return d
def snap(pos, e, from_):
    return snap0(pos, e, from_)
def draw():
    draw0()
def draw0():
    if not svg:
        return
    p = pg()
    k = scale() or 1
    c = Math.max(1, 1 / k)
    h = ""
    h += ((((("<path d=\"" + d1(nodes, closed, None if closed else cur)) + "\" fill=\"rgba(255,122,26,.12)\" stroke=\"#ff7a1a\" stroke-width=\"") + (2 * c)) + "\" stroke-linejoin=\"round\" stroke-dasharray=\"") + ("0" if (cur and (not closed)) else "0")) + "\"/>"
    if snapInfo:
        def _cbwrm8_14(x):
            h += ((((((((((("<line x1=\"" + x) + "\" y1=\"0\" x2=\"") + x) + "\" y2=\"") + p.h) + "\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>"
        snapInfo.v.forEach(_cbwrm8_14)
        def _cbwrm8_15(y):
            h += ((((((((((("<line x1=\"0\" y1=\"" + y) + "\" x2=\"") + p.w) + "\" y2=\"") + y) + "\" stroke=\"#ff2d78\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (5 * c)) + " ") + (4 * c)) + "\"/>"
        snapInfo.h.forEach(_cbwrm8_15)
        if snapInfo.pt:
            h += ((((((("<circle cx=\"" + snapInfo.pt[0]) + "\" cy=\"") + snapInfo.pt[1]) + "\" r=\"") + (8 * c)) + "\" fill=\"none\" stroke=\"#ff2d78\" stroke-width=\"") + (2 * c)) + "\"/>"
    if snapInfo and snapInfo.sym:
        def _cbwrm8_16(x1, y1, x2, y2, w):
            return ((((((((((((("<line x1=\"" + x1) + "\" y1=\"") + y1) + "\" x2=\"") + x2) + "\" y2=\"") + y2) + "\" stroke=\"") + cy) + "\" stroke-width=\"") + ((w or 1.4) * c)) + "\"") + da) + "/>"
        var S = snapInfo.sym
        var cy = "#22d3ee"
        var da = (((" stroke-dasharray=\"" + (6 * c)) + " ") + (4 * c)) + "\""
        var ln = _cbwrm8_16
        if S.axis == "v":
            h += ln(S.P.x, 0, S.P.x, p.h)
        elif S.axis == "h":
            h += ln(0, S.P.y, p.w, S.P.y)
        elif S.axis == "l":
            var lx = S.R.x - S.Q.x
            var ly = S.R.y - S.Q.y
            var ll = Math.hypot(lx, ly) or 1
            var L9 = 4000
            h += ln(S.Q.x - ((lx / ll) * L9), S.Q.y - ((ly / ll) * L9), S.Q.x + ((lx / ll) * L9), S.Q.y + ((ly / ll) * L9))
        elif S.axis == "p":
            h += ((((((("<circle cx=\"" + S.P.x) + "\" cy=\"") + S.P.y) + "\" r=\"") + (5 * c)) + "\" fill=\"") + cy) + "\"/>"
        if S.kind == "full":
            h += (((((((((((((((((((((ln(S.A.x, S.A.y, S.x, S.y, 1.2) + "<circle cx=\"") + S.x) + "\" cy=\"") + S.y) + "\" r=\"") + (9 * c)) + "\" fill=\"none\" stroke=\"") + cy) + "\" stroke-width=\"") + (2 * c)) + "\"/><circle cx=\"") + S.A.x) + "\" cy=\"") + S.A.y) + "\" r=\"") + (9 * c)) + "\" fill=\"none\" stroke=\"") + cy) + "\" stroke-width=\"") + (1.5 * c)) + "\" opacity=\".7\"/>") + ln(S.P.x, S.P.y, S.P.x, S.P.y)
        elif S.kind == "x":
            h += ln(S.x, 0, S.x, p.h)
        else:
            h += ln(0, S.y, p.w, S.y)
    if snapInfo and snapInfo.eq:
        def _cbwrm8_17(x1, y1, x2, y2):
            return ((((((((((((((("<line x1=\"" + x1) + "\" y1=\"") + y1) + "\" x2=\"") + x2) + "\" y2=\"") + y2) + "\" stroke=\"") + vi) + "\" stroke-width=\"") + (3 * c)) + "\" stroke-dasharray=\"") + (10 * c)) + " ") + (6 * c)) + "\" stroke-linecap=\"round\"/>"
        var E = snapInfo.eq
        var vi = "#a855f7"
        var vl = _cbwrm8_17
        h += vl(E.a.x, E.a.y, E.b.x, E.b.y) + vl(E.L.x, E.L.y, E.x, E.y)
    if snapInfo and snapInfo.par:
        def _cbwrm8_18(x1, y1, x2, y2):
            return ((((((((((((("<line x1=\"" + x1) + "\" y1=\"") + y1) + "\" x2=\"") + x2) + "\" y2=\"") + y2) + "\" stroke=\"") + gr) + "\" stroke-width=\"") + (2.4 * c)) + "\" stroke-linecap=\"round\" stroke-dasharray=\"0.1 ") + (6.5 * c)) + "\"/>"
        var Q = snapInfo.par
        var gr = "#22c55e"
        var dot = _cbwrm8_18
        def _cbwrm8_19(x1, y1, x2, y2):
            mx = (x1 + x2) / 2
            my = (y1 + y2) / 2
            dx = x2 - x1
            dy = y2 - y1
            l = Math.hypot(dx, dy) or 1
            nx = (((-dy) / l) * 7) * c
            ny = ((dx / l) * 7) * c
            ux = ((dx / l) * 3) * c
            uy = ((dy / l) * 3) * c
            return ((((((((((((((((((("<path d=\"M" + ((mx - nx) - ux)) + " ") + ((my - ny) - uy)) + "L") + ((mx + nx) - ux)) + " ") + ((my + ny) - uy)) + "M") + ((mx - nx) + ux)) + " ") + ((my - ny) + uy)) + "L") + ((mx + nx) + ux)) + " ") + ((my + ny) + uy)) + "\" stroke=\"") + gr) + "\" stroke-width=\"") + (2 * c)) + "\" stroke-linecap=\"round\" fill=\"none\"/>"
        var tick = _cbwrm8_19
        h += ((dot(Q.a.x, Q.a.y, Q.b.x, Q.b.y) + dot(Q.L.x, Q.L.y, Q.x, Q.y)) + tick(Q.a.x, Q.a.y, Q.b.x, Q.b.y)) + tick(Q.L.x, Q.L.y, Q.x, Q.y)
    def _cbwrm8_20(n, i):
        if n.hx or n.hy:
            h += ((((((((((((((((((((((((("<line x1=\"" + (n.x - n.hx)) + "\" y1=\"") + (n.y - n.hy)) + "\" x2=\"") + (n.x + n.hx)) + "\" y2=\"") + (n.y + n.hy)) + "\" stroke=\"#0a84ff\" stroke-width=\"") + c) + "\"/><circle cx=\"") + (n.x + n.hx)) + "\" cy=\"") + (n.y + n.hy)) + "\" r=\"") + (4 * c)) + "\" fill=\"#fff\" stroke=\"#0a84ff\" stroke-width=\"") + c) + "\"/><circle cx=\"") + (n.x - n.hx)) + "\" cy=\"") + (n.y - n.hy)) + "\" r=\"") + (4 * c)) + "\" fill=\"#fff\" stroke=\"#0a84ff\" stroke-width=\"") + c) + "\"/>"
        h += ((((((((((((("<rect x=\"" + (n.x - (5 * c))) + "\" y=\"") + (n.y - (5 * c))) + "\" width=\"") + (10 * c)) + "\" height=\"") + (10 * c)) + "\" rx=\"") + ((5 * c) if (i == 0) else (1.5 * c))) + "\" fill=\"") + ("#ff7a1a" if (i == 0) else "#fff")) + "\" stroke=\"#ff7a1a\" stroke-width=\"") + (2 * c)) + "\"/>"
    nodes.forEach(_cbwrm8_20)
    if (snapInfo and snapInfo.why) and cur:
        h += ((((((((((("<text x=\"" + (cur.x + (14 * c))) + "\" y=\"") + (cur.y - (12 * c))) + "\" font-size=\"") + (12 * c)) + "\" font-family=\"Inter, sans-serif\" font-weight=\"700\" fill=\"") + ("#9333ea" if snapInfo.eq else ("#16a34a" if snapInfo.par else ("#0891b2" if snapInfo.sym else "#ff2d78")))) + "\" paint-order=\"stroke\" stroke=\"#fff\" stroke-width=\"") + (3 * c)) + "\">") + snapInfo.why) + "</text>"
    svg.innerHTML = h
# ---------- finishing ----------
def finish(keepOpen):
    if nodes.length < 2:
        cancel()
        return
    isClosed = closed and (not keepOpen)
    xs = []
    ys = []
    # tight box by sampling the curves
    n = nodes.length
    segs = n if isClosed else (n - 1)
    cfor var i = 0; i < segs; i += 1:
        var a = nodes[i]
        var b = nodes[(i + 1) % n]
        var c1 = [a.x + a.hx, a.y + a.hy]
        var c2 = [b.x - b.hx, b.y - b.hy]
        cfor var t = 0; t <= 1.0001; t += 1 / 24:
            var u = 1 - t
            xs.push((((((u * u) * u) * a.x) + ((((3 * u) * u) * t) * c1[0])) + ((((3 * u) * t) * t) * c2[0])) + (((t * t) * t) * b.x))
            ys.push((((((u * u) * u) * a.y) + ((((3 * u) * u) * t) * c1[1])) + ((((3 * u) * t) * t) * c2[1])) + (((t * t) * t) * b.y))
    x1 = Math.min.apply(0, xs)
    x2 = Math.max.apply(0, xs)
    y1 = Math.min.apply(0, ys)
    y2 = Math.max.apply(0, ys)
    w = Math.max(1, x2 - x1)
    h = Math.max(1, y2 - y1)
    def _cbwrm8_21(q):
        return [(q.x - x1) / w, (q.y - y1) / h, q.hx / w, q.hy / h]
    pn = nodes.map(_cbwrm8_21)
    var e = PLg.T.shape("path", x1, y1, w, h, "#ff7a1a" if isClosed else None, {"pn": pn, "open": not isClosed, "stroke": "#16181d" if isClosed else "#ff7a1a", "sw": 3 if isClosed else 5})
    off()
    P.addEl(e, True)
def cancel():
    off()
# undo and redo take points away and bring them back while the Pen is drawing
def syncUndo():
    if (not active) or (not savedUR):
        return
    u = $("undo")
    r = $("redo")
    if u:
        u.disabled = not (nodes.length or (not savedUR.u))
    if r:
        r.disabled = not (redo.length or (not savedUR.r))
def ptUndo():
    if (not active) or (not nodes.length):
        return False
    redo.push(nodes.pop())
    cur = None
    syncUndo()
    draw()
    return True
def ptRedo():
    if (not active) or (not redo.length):
        return False
    nodes.push(redo.pop())
    syncUndo()
    draw()
    return True
def _cbwrm8_22(e):
    if ((not active) or (not (e.ctrlKey or e.metaKey))) or e.altKey:
        return
    t = e.target
    if t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    k = e.key.toLowerCase()
    did = False
    if (k == "z") and (not e.shiftKey):
        did = ptUndo()
    elif ((k == "z") and e.shiftKey) or (k == "y"):
        did = ptRedo()
    if did:
        e.preventDefault()
        e.stopImmediatePropagation()
window.addEventListener("keydown", _cbwrm8_22, True)
def _cbwrm8_23(e):
    if (not active) or (not e.target.closest):
        return
    b = e.target.closest("#undo, #redo")
    if not b:
        return
    if ptUndo() if (b.id == "undo") else ptRedo():
        e.preventDefault()
        e.stopImmediatePropagation()
window.addEventListener("click", _cbwrm8_23, True)
# ---------- the tool ----------
def on():
    if active:
        return
    active = True
    nodes = []
    redo = []
    savedUR = {"u": $("undo").disabled if $("undo") else True, "r": $("redo").disabled if $("redo") else True}
    closed = False
    cur = None
    snapInfo = None
    P.select([])
    page = $("page")
    layer = document.createElement("div")
    layer.className = "pen-layer"
    svg = document.createElementNS(NS, "svg")
    svg.setAttribute("class", "pen-svg")
    svg.setAttribute("viewBox", (("0 0 " + pg().w) + " ") + pg().h)
    svg.setAttribute("preserveAspectRatio", "none")
    layer.appendChild(svg)
    page.appendChild(layer)
    document.body.classList.add("pen-on")
    tools()
    layer.addEventListener("pointerdown", down)
    layer.addEventListener("pointermove", move)
    layer.addEventListener("pointerup", up)
    def _cbwrm8_24(e):
        e.preventDefault()
        if nodes.length > 1:
            nodes.pop()
            finish(True)
    layer.addEventListener("dblclick", _cbwrm8_24)
    X.toast("Pen on! Click for points, drag for curves, click the first point to close!")
def off():
    active = False
    if savedUR:
        if $("undo"):
            $("undo").disabled = savedUR.u
        if $("redo"):
            $("redo").disabled = savedUR.r
    savedUR = None
    redo = []
    if layer:
        layer.remove()
    layer = svg = None
    nodes = []
    drag = None
    document.body.classList.remove("pen-on")
    tools()
def tools():
    if window.PallyTools:
        PallyTools.mark("pen" if active else None)
def down(e):
    if e.button != 0:
        return
    e.preventDefault()
    layer.setPointerCapture(e.pointerId)
    from_ = nodes[nodes.length - 1] if nodes.length else None
    s = snap(toPage(e), e, from_)
    if s.close:
        closed = True
        finish(False)
        return
    n = {"x": s.x, "y": s.y, "hx": s.mh[0] if s.mh else 0, "hy": s.mh[1] if s.mh else 0, "mh": s.mh}
    redo = []
    nodes.push(n)
    drag = n
    syncUndo()
    draw()
def move(e):
    from_ = None if drag else (nodes[nodes.length - 1] if nodes.length else None)
    raw = toPage(e)
    if drag:
        var s2 = snap(raw, e, {"x": drag.x, "y": drag.y})
        drag.hx = s2.x - drag.x
        drag.hy = s2.y - drag.y
        if Math.hypot(drag.hx, drag.hy) < (3 / (scale() or 1)):
            drag.hx = drag.mh[0] if drag.mh else 0
            drag.hy = drag.mh[1] if drag.mh else 0
        elif not e.altKey:
            var hl = Math.hypot(drag.hx, drag.hy)
            var ha = Math.atan2(drag.hy, drag.hx)
            var hst = Math.PI / 4
            var hr = Math.round(ha / hst) * hst
            if Math.abs(ha - hr) < 0.09:
                var hl2 = hl
                def _cbwrm8_25(o):
                    if o != drag:
                        var ol = Math.hypot(o.hx or 0, o.hy or 0)
                        if (ol > 5) and (Math.abs(ol - hl) < (9 / (scale() or 1))):
                            hl2 = ol
                nodes.forEach(_cbwrm8_25)
                drag.hx = Math.cos(hr) * hl2
                drag.hy = Math.sin(hr) * hl2
                if Math.abs(drag.hx) < 1e-9:
                    drag.hx = 0
                if Math.abs(drag.hy) < 1e-9:
                    drag.hy = 0
                snapInfo = {"v": [], "h": [], "pt": None, "why": "Handle angle"}
        cur = {"x": drag.x, "y": drag.y}
        draw()
        return
    s = snap(raw, e, from_)
    cur = {"x": s.x, "y": s.y}
    draw()
def up(e):
    drag = None
    try:
        layer.releasePointerCapture(e.pointerId)
    except Exception as x:
        pass
    draw()
def _cbwrm8_26(e):
    t = e.target
    if t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    if not active:
        if (((e.key.toLowerCase() == "p") and (not e.ctrlKey)) and (not e.metaKey)) and (not e.altKey):
            e.preventDefault()
            on()
        return
    if e.key == "Escape":
        e.preventDefault()
        cancel()
    elif e.key == "Enter":
        e.preventDefault()
        finish(True)
    elif (e.key == "Backspace") or (e.key == "Delete"):
        e.preventDefault()
        ptUndo()
    elif (e.key == "Shift") or (e.key == "Alt"):
        draw()
document.addEventListener("keydown", _cbwrm8_26, True)
dock = document.querySelector(".pro-dock")
setTimeout(tools, 400)
def snapPanel(a):
    def _cbwrm8_27(p):
        def _cbwrm8_28(c):
            def _cbwrm8_29():
                opt[c.dataset.o] = c.checked
                try:
                    localStorage.setItem("pally_pen_snap", JSON.stringify(opt))
                except Exception as e:
                    pass
            c.onchange = _cbwrm8_29
        p.querySelectorAll("[data-o]").forEach(_cbwrm8_28)
    X.open(a, ((((((((((((("<h5>Snap settings</h5><div class=\"snp\"><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><rect x=\"8\" y=\"12\" width=\"26\" height=\"24\" rx=\"3\" fill=\"#6b7280\" opacity=\".55\"/><line x1=\"34\" y1=\"3\" x2=\"34\" y2=\"45\" stroke=\"#ff2d78\" stroke-width=\"1.6\" stroke-dasharray=\"4 3\"/><circle cx=\"34\" cy=\"12\" r=\"3.4\" fill=\"#fff\"/><rect x=\"44\" y=\"20\" width=\"18\" height=\"14\" rx=\"3\" fill=\"#6b7280\" opacity=\".35\"/></svg></div><div class=\"snt\"><b>Edge lines</b><small>Pink dashed lines that line up with page edges, centers and your own points. Turn off to draw without them!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"lines\"" + (" checked" if (opt.lines != False) else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><rect x=\"10\" y=\"10\" width=\"30\" height=\"26\" rx=\"3\" fill=\"#6b7280\" opacity=\".55\"/><circle cx=\"40\" cy=\"10\" r=\"5.5\" fill=\"none\" stroke=\"#ff2d78\" stroke-width=\"1.8\"/><circle cx=\"40\" cy=\"10\" r=\"2\" fill=\"#fff\"/><circle cx=\"55\" cy=\"30\" r=\"2.6\" fill=\"#fff\" opacity=\".6\"/></svg></div><div class=\"snt\"><b>Corners and centers</b><small>Snap to the corners and middles of other things!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"objects\"") + (" checked" if opt.objects else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><g fill=\"#9ca3af\" opacity=\".7\"><circle cx=\"12\" cy=\"8\" r=\"1.5\"/><circle cx=\"12\" cy=\"22\" r=\"1.5\"/><circle cx=\"12\" cy=\"36\" r=\"1.5\"/><circle cx=\"26\" cy=\"8\" r=\"1.5\"/><circle cx=\"26\" cy=\"22\" r=\"1.5\"/><circle cx=\"26\" cy=\"36\" r=\"1.5\"/><circle cx=\"40\" cy=\"8\" r=\"1.5\"/><circle cx=\"40\" cy=\"22\" r=\"1.5\"/><circle cx=\"40\" cy=\"36\" r=\"1.5\"/><circle cx=\"54\" cy=\"8\" r=\"1.5\"/><circle cx=\"54\" cy=\"22\" r=\"1.5\"/><circle cx=\"54\" cy=\"36\" r=\"1.5\"/><circle cx=\"68\" cy=\"8\" r=\"1.5\"/><circle cx=\"68\" cy=\"22\" r=\"1.5\"/><circle cx=\"68\" cy=\"36\" r=\"1.5\"/></g><circle cx=\"40\" cy=\"22\" r=\"4.4\" fill=\"none\" stroke=\"#ff2d78\" stroke-width=\"1.8\"/></svg></div><div class=\"snt\"><b>Grid</b><small>Snap to the grid (turn it on in Grid)!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"grid\"") + (" checked" if opt.grid else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><line x1=\"14\" y1=\"38\" x2=\"58\" y2=\"38\" stroke=\"#6b7280\" stroke-width=\"1.4\" stroke-dasharray=\"3 3\"/><line x1=\"14\" y1=\"38\" x2=\"52\" y2=\"10\" stroke=\"#ff8a1f\" stroke-width=\"2.4\" stroke-linecap=\"round\"/><circle cx=\"14\" cy=\"38\" r=\"3.4\" fill=\"#ff8a1f\"/></svg></div><div class=\"snt\"><b>Angles (Shift)</b><small>Lines click into exactly 0, 45 or 90 degrees when you are within 3 degrees, and Shift forces it!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"angle\"") + (" checked" if opt.angle else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><line x1=\"36\" y1=\"3\" x2=\"36\" y2=\"45\" stroke=\"#0891b2\" stroke-width=\"1.8\" stroke-dasharray=\"4 3\"/><path d=\"M12 40L36 8L60 40\" fill=\"none\" stroke=\"#ff8a1f\" stroke-width=\"2.2\" stroke-linejoin=\"round\"/><circle cx=\"12\" cy=\"40\" r=\"3\" fill=\"#ff8a1f\"/><circle cx=\"36\" cy=\"8\" r=\"3\" fill=\"#fff\"/></svg></div><div class=\"snt\"><b>Symmetric (cyan)</b><small>A point that mirrors one of yours, so triangles come out perfectly isosceles!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"symmetry\"") + (" checked" if (opt.symmetry != False) else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><path d=\"M10 40L24 10H62\" fill=\"none\" stroke=\"#ff8a1f\" stroke-width=\"2.2\" stroke-linejoin=\"round\" stroke-linecap=\"round\"/><line x1=\"10\" y1=\"40\" x2=\"24\" y2=\"10\" stroke=\"#22c55e\" stroke-width=\"2.4\" stroke-linecap=\"round\" stroke-dasharray=\"0.1 5\"/><line x1=\"48\" y1=\"40\" x2=\"62\" y2=\"10\" stroke=\"#22c55e\" stroke-width=\"2.4\" stroke-linecap=\"round\" stroke-dasharray=\"0.1 5\"/><path d=\"M13 24l5 2M14 27l5 2M51 24l5 2M52 27l5 2\" stroke=\"#22c55e\" stroke-width=\"1.6\" stroke-linecap=\"round\"/></svg></div><div class=\"snt\"><b>Parallel sides (green)</b><small>A side that matches the direction of one you already drew, shown as a green dotted line with two tick marks!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"parallel\"") + (" checked" if (opt.parallel != False) else "")) + "><i></i></label></div><div class=\"snrow\"><div class=\"snpv\"><svg viewBox=\"0 0 72 48\" width=\"72\" height=\"48\"><path d=\"M16 40V12H48\" fill=\"none\" stroke=\"#ff8a1f\" stroke-width=\"2.2\" stroke-linejoin=\"round\" stroke-linecap=\"round\"/><line x1=\"16\" y1=\"40\" x2=\"16\" y2=\"12\" stroke=\"#a855f7\" stroke-width=\"2.6\" stroke-dasharray=\"7 4\" stroke-linecap=\"round\"/><line x1=\"16\" y1=\"12\" x2=\"48\" y2=\"12\" stroke=\"#a855f7\" stroke-width=\"2.6\" stroke-dasharray=\"7 4\" stroke-linecap=\"round\"/></svg></div><div class=\"snt\"><b>Same length (purple)</b><small>A side as long as a straight side you already drew, with both sides outlined in purple dashes!</small></div><label class=\"sw\"><input type=\"checkbox\" data-o=\"equal\"") + (" checked" if (opt.equal != False) else "")) + "><i></i></label></div></div><p class=\"pro-none\">Hold Alt while drawing to snap to nothing for a moment. Your own points always snap, and the first point closes the shape!</p>", _cbwrm8_27)
sb = X.btn("auto", "Snaps", snapPanel)
def _cbwrm8_30():
    return active
def _cbwrm8_31(pos, e):
    keep = nodes
    nodes = []
    r = snap(pos, e, None)
    nodes = keep
    info = snapInfo
    return {"x": r.x, "y": r.y, "info": info}
window.PallyPen = {"snapSettings": snapPanel, "start": on, "stop": off, "snap": opt, "isOn": _cbwrm8_30, "snapAt": _cbwrm8_31}
