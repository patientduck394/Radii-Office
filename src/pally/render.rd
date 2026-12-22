# radix: js wrap
# Palette: shapes, fills and the canvas renderer. The page on screen (DOM) and the picture you download (canvas) are drawn from the same data and the same shape paths.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
# ---------- shapes: each makes an SVG path string in pixels for a box of w x h ----------
def _cb7sgf_1(d):
    return (d * Math.PI) / 180
rad = _cb7sgf_1
def poly(pts):
    def _cb7sgf_2(p):
        return (p[0].toFixed(2) + " ") + p[1].toFixed(2)
    return ("M" + pts.map(_cb7sgf_2).join("L")) + "Z"
def ngon(n, w, h, off):
    p = []
    cfor var i = 0; i < n; i += 1:
        var a = rad(((-90) + ((360 / n) * i)) + (off or 0))
        p.push([(w / 2) + ((Math.cos(a) * w) / 2), (h / 2) + ((Math.sin(a) * h) / 2)])
    return poly(p)
def star(n, w, h, inner):
    p = []
    cfor var i = 0; i < (n * 2); i += 1:
        var a = rad((-90) + ((180 / n) * i))
        var r = inner if (i % 2) else 1
        p.push([(w / 2) + (((Math.cos(a) * w) / 2) * r), (h / 2) + (((Math.sin(a) * h) / 2) * r)])
    return poly(p)
def sc(d, w, h):
    k = 0
    def _cb7sgf_3(m):
        v = (parseFloat(m) * (h if (k % 2) else w)) / 100
        k += 1
        return v.toFixed(2)
    return d.replace(regex("-?\\d*\\.?\\d+", "g"), _cb7sgf_3)
def rrArr(w, h, a):
    # four different corners: [top left, top right, bottom right, bottom left]
    def _cb7sgf_4(v):
        return Math.max(0, Math.min(v or 0, m))
    def _cb7sgf_5(x, y, r, sx, sy):
        return ((((((("A" + r) + " ") + r) + " 0 0 1 ") + x) + " ") + y) if r else ""
    m = Math.min(w, h) / 2
    c = a.map(_cb7sgf_4)
    s = _cb7sgf_5
    return ((((((((((((("M" + c[0]) + " 0H") + (w - c[1])) + s(w, c[1], c[1])) + "V") + (h - c[2])) + s(w - c[2], h, c[2])) + "H") + c[3]) + s(0, h - c[3], c[3])) + "V") + c[0]) + s(c[0], 0, c[0])) + "Z"
def rr(w, h, r):
    if Array.isArray(r):
        return rrArr(w, h, r)
    r = Math.max(0, Math.min(r or 0, w / 2, h / 2))
    if not r:
        return ((("M0 0H" + w) + "V") + h) + "H0Z"
    return ((((((((((((((((((((((((((((((((((((("M" + r) + " 0H") + (w - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + w) + " ") + r) + "V") + (h - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + (w - r)) + " ") + h) + "H") + r) + "A") + r) + " ") + r) + " 0 0 1 0 ") + (h - r)) + "V") + r) + "A") + r) + " ") + r) + " 0 0 1 ") + r) + " 0Z"
# a squircle: a square whose corners ease in smoothly (the curve starts earlier than a plain round corner), like app icons. radius = the nominal corner size; an array gives [top left, top right, bottom right, bottom left]
SQ = 1.52866483
def squircleD(w, h, r):
    def _cb7sgf_6(v):
        return Math.max(0, Math.min(0 if (v == None) else v, m / SQ))
    def _cb7sgf_7(n):
        return +n.toFixed(3)
    m = Math.min(w, h) / 2
    a = r if Array.isArray(r) else [r, r, r, r]
    c = a.map(_cb7sgf_6)
    f = _cb7sgf_7
    def _cb7sgf_8(k, x, y):
        return [x, y] if (k == 0) else ([w - y, x] if (k == 1) else ([w - x, h - y] if (k == 2) else [y, h - x]))
    T = _cb7sgf_8
    def _cb7sgf_9(k):
        q = c[k]
        if not q:
            var P = [0, 0] if (k == 0) else ([w, 0] if (k == 1) else ([w, h] if (k == 2) else [0, h]))
            return (("L" + f(P[0])) + " ") + f(P[1])
        seq = [[0, SQ * q], [0, 1.08849296 * q], [0, 0.86840694 * q], [0.07491139 * q, 0.63149379 * q], [0.16905956 * q, 0.37282383 * q], [0.37282383 * q, 0.16905956 * q], [0.63149379 * q, 0.07491139 * q], [0.86840694 * q, 0], [1.08849296 * q, 0], [SQ * q, 0]]
        s = ""
        # the first point is where the corner begins (already reached by the straight edge before it)
        s += "L" + T(k, seq[0][0], seq[0][1]).map(f).join(" ")
        cfor var i = 1; (i + 2) < (seq.length + 0); i += 3:
            var p1 = T(k, seq[i][0], seq[i][1])
            var p2 = T(k, seq[i + 1][0], seq[i + 1][1])
            var p3 = T(k, seq[i + 2][0], seq[i + 2][1])
            s += (((("C" + p1.map(f).join(" ")) + " ") + p2.map(f).join(" ")) + " ") + p3.map(f).join(" ")
        return s
    corner = _cb7sgf_9
    return (((((((((((((("M" + f(SQ * c[0])) + " 0") + "H") + f(w - (SQ * c[1]))) + corner(1)) + "V") + f(h - (SQ * c[2]))) + corner(2)) + "H") + f(SQ * c[3])) + corner(3)) + "V") + f(SQ * c[0])) + corner(0)) + "Z"
PL.squircleD = squircleD
def _cb7sgf_10(w, h, r):
    return rr(w, h, r)
def _cb7sgf_11(w, h, r):
    return squircleD(w, h, (Math.min(w, h) * 0.22) if (r == None) else r)
def _cb7sgf_12(w, h, r):
    return rr(w, h, (Math.min(w, h) * 0.22) if (r == None) else r)
def _cb7sgf_13(w, h):
    return ((((((((((((((("M0 " + (h / 2)) + "A") + (w / 2)) + " ") + (h / 2)) + " 0 1 1 ") + w) + " ") + (h / 2)) + "A") + (w / 2)) + " ") + (h / 2)) + " 0 1 1 0 ") + (h / 2)) + "Z"
def _cb7sgf_14(w, h):
    return poly([[w / 2, 0], [w, h], [0, h]])
def _cb7sgf_15(w, h):
    return poly([[w / 2, 0], [w, h / 2], [w / 2, h], [0, h / 2]])
def _cb7sgf_16(w, h):
    return ngon(5, w, h)
def _cb7sgf_17(w, h):
    return ngon(6, w, h, 30)
def _cb7sgf_18(w, h):
    return star(5, w, h, 0.42)
def _cb7sgf_19(w, h):
    return star(12, w, h, 0.78)
def _cb7sgf_20(w, h):
    return poly([[0, h * 0.33], [w * 0.6, h * 0.33], [w * 0.6, 0], [w, h / 2], [w * 0.6, h], [w * 0.6, h * 0.67], [0, h * 0.67]])
def _cb7sgf_21(w, h):
    return sc("M50 92C20 70 4 52 4 33C4 17 16 8 29 8C39 8 46 13 50 21C54 13 61 8 71 8C84 8 96 17 96 33C96 52 80 70 50 92Z", w, h)
def _cb7sgf_22(w, h):
    a = w * 0.34
    b = h * 0.34
    return poly([[a, 0], [w - a, 0], [w - a, b], [w, b], [w, h - b], [w - a, h - b], [w - a, h], [a, h], [a, h - b], [0, h - b], [0, b], [a, b]])
def _cb7sgf_23(w, h):
    r = Math.min(w, h) * 0.2
    b = h * 0.82
    return ((((((((((((((((((((((((((((((((((((((((((((((("M" + r) + " 0H") + (w - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + w) + " ") + r) + "V") + (b - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + (w - r)) + " ") + b) + "H") + (w * 0.34)) + "L") + (w * 0.16)) + " ") + h) + "L") + (w * 0.2)) + " ") + b) + "H") + r) + "A") + r) + " ") + r) + " 0 0 1 0 ") + (b - r)) + "V") + r) + "A") + r) + " ") + r) + " 0 0 1 ") + r) + " 0Z"
def _cb7sgf_24(w, h):
    t = Math.min(w, h) * 0.22
    return ((((((((((((((((((((SHAPES.circle.d(w, h) + "M") + t) + " ") + (h / 2)) + "A") + ((w / 2) - t)) + " ") + ((h / 2) - t)) + " 0 1 0 ") + (w - t)) + " ") + (h / 2)) + "A") + ((w / 2) - t)) + " ") + ((h / 2) - t)) + " 0 1 0 ") + t) + " ") + (h / 2)) + "Z"
def _cb7sgf_25(w, h):
    return sc("M50 4C70 2 94 16 96 42C98 66 80 96 52 96C26 96 4 78 4 52C4 26 28 6 50 4Z", w, h)
def _cb7sgf_26(w, h):
    return sc("M26 82C10 82 4 70 6 60C8 50 16 44 24 44C24 28 38 18 52 22C60 14 76 16 80 30C92 30 98 42 96 54C94 70 84 82 72 82Z", w, h)
def _cb7sgf_27(w, h):
    return sc("M50 4C50 4 90 44 90 66C90 86 72 96 50 96C28 96 10 86 10 66C10 44 50 4 50 4Z", w, h)
def _cb7sgf_28(w, h):
    return ((("M0 0H" + w) + "V") + h) + "H0Z"
SHAPES = {"rect": {"name": "Square", "d": _cb7sgf_10}, "squircle": {"name": "Squircle", "d": _cb7sgf_11}, "round": {"name": "Rounded", "d": _cb7sgf_12}, "circle": {"name": "Circle", "d": _cb7sgf_13}, "tri": {"name": "Triangle", "d": _cb7sgf_14}, "diamond": {"name": "Diamond", "d": _cb7sgf_15}, "pent": {"name": "Pentagon", "d": _cb7sgf_16}, "hex": {"name": "Hexagon", "d": _cb7sgf_17}, "star": {"name": "Star", "d": _cb7sgf_18}, "burst": {"name": "Burst", "d": _cb7sgf_19}, "arrow": {"name": "Arrow", "d": _cb7sgf_20}, "heart": {"name": "Heart", "d": _cb7sgf_21}, "cross": {"name": "Plus", "d": _cb7sgf_22}, "bubble": {"name": "Speech", "d": _cb7sgf_23}, "ring": {"name": "Ring", "evenodd": True, "d": _cb7sgf_24}, "blob": {"name": "Blob", "d": _cb7sgf_25}, "cloud": {"name": "Cloud", "d": _cb7sgf_26}, "drop": {"name": "Drop", "d": _cb7sgf_27}, "line": {"name": "Line", "d": _cb7sgf_28}}
PL.SHAPES = SHAPES
# a Pen path: nodes [x, y, hx, hy] as fractions of the box (hx, hy = the outgoing handle, the incoming one mirrors it)
# resting points: nodes (and their handles) marked in the Node editor keep their size and their distance from the nearest edge when the shape is resized, so round corners and notches do not stretch. rest = { w, h, i: [node numbers] } where w and h are the box size the fractions were written at.
def _cb7sgf_29(pn, w, h, rest):
    set = {}
    if rest and rest.i:
        def _cb7sgf_30(k):
            set[k] = 1
        rest.i.forEach(_cb7sgf_30)
    def _cb7sgf_31(n, k):
        rw = rest.w if set[k] else w
        rh = rest.h if set[k] else h
        x = n[0] * rw
        y = n[1] * rh
        if set[k]:
            x = x if (n[0] < 0.5) else (w - ((1 - n[0]) * rw))
            y = y if (n[1] < 0.5) else (h - ((1 - n[1]) * rh))
        ix = n[4] if (n.length > 4) else n[2]
        iy = n[5] if (n.length > 4) else n[3]
        return [x, y, n[2] * rw, n[3] * rh, ix * rw, iy * rh]
    return pn.map(_cb7sgf_31)
PL.pnPix = _cb7sgf_29
def _cb7sgf_32(pn, closed, w, h, rest):
    if (not pn) or (not pn.length):
        return ""
    def _cb7sgf_33(n):
        return +n.toFixed(2)
    f = _cb7sgf_33
    q = PL.pnPix(pn, w, h, rest)
    d = (("M" + f(q[0][0])) + " ") + f(q[0][1])
    n = q.length
    # a node is [x, y, outX, outY] (the in handle mirrors the out handle) or [x, y, outX, outY, inX, inY] when the two handles differ; the in control point is node minus in
    cfor var i = 1; i < (n + (1 if closed else 0)); i += 1:
        var a = q[i - 1]
        var b = q[i % n]
        if (((not a[2]) and (not a[3])) and (not b[4])) and (not b[5]):
            d += (("L" + f(b[0])) + " ") + f(b[1])
        else:
            d += (((((((((("C" + f(a[0] + a[2])) + " ") + f(a[1] + a[3])) + " ") + f(b[0] - b[4])) + " ") + f(b[1] - b[5])) + " ") + f(b[0])) + " ") + f(b[1])
    return d + ("Z" if closed else "")
PL.pathD = _cb7sgf_32
# a combined path (what shape math and Text to Path make): several outlines in one shape, holes included. Defined here so every renderer draws it, not only the editor.
# Combine (a combined path with nz): the outline is drawn centered over the fill, so the outlines of the pieces stay visible where they overlap
def _cb7sgf_34(e):
    return (((((e.shape == "compound") and (not (not e.nz))) and (not (not e.fill))) and (e.sw > 0)) and (not (not e.stroke))) and (not e.open)
PL.strokeOver = _cb7sgf_34
def _cb7sgf_35(e):
    s = SHAPES[e.shape] or {}
    return (not (not s.evenodd)) and (not ((e.shape == "compound") and e.nz))
PL.evenOdd = _cb7sgf_35
def _cb7sgf_36(w, h, r, e):
    def _cb7sgf_37(pn):
        return PL.pathD(pn, True, w, h)
    return ((e and e.subs) or []).map(_cb7sgf_37).join("")
SHAPES.compound = {"name": "Combined path", "evenodd": True, "d": _cb7sgf_36}
def _cb7sgf_38(w, h, r, e):
    return PL.pathD(e and e.pn, e and (not e.open), w, h, e and e.rest)
SHAPES.path = {"name": "Path", "d": _cb7sgf_38}
def _cb7sgf_39(e):
    s = SHAPES[e.shape] or SHAPES.rect
    return s.d(Math.max(1, e.w), Math.max(1, e.h), e.radius, e)
PL.shapeD = _cb7sgf_39
# ---------- gradients ----------
# A gradient is { a, c1, c2 } and may also carry stops [[offset 0..1, color], ...] and a line p0/p1 ([x, y] as fractions of the box, they can sit outside it).
def _cb7sgf_40(g):
    def _cb7sgf_41(x):
        return [+x[0], x[1]]
    s = g.stops.map(_cb7sgf_41) if ((g and g.stops) and (g.stops.length > 1)) else [[0, g.c1], [1, g.c2]]
    def _cb7sgf_42(p, q):
        return p[0] - q[0]
    s.sort(_cb7sgf_42)
    return s
PL.gradStops = _cb7sgf_40
def _cb7sgf_43(a, w, h, g):
    if (g and g.p0) and g.p1:
        return [g.p0[0] * w, g.p0[1] * h, g.p1[0] * w, g.p1[1] * h]
    r = rad(a or 0)
    len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r))
    dx = (Math.sin(r) * len) / 2
    dy = ((-Math.cos(r)) * len) / 2
    return [(w / 2) - dx, (h / 2) - dy, (w / 2) + dx, (h / 2) + dy]
PL.gradLine = _cb7sgf_43
# A radial gradient has g.kind = 'radial', a center p0 and a point p1 on its edge (fractions of the box), and g.rr, the height of the ellipse as a share of its width (1 = a circle).
def _cb7sgf_44(g, w, h):
    cx = w / 2
    cy = h / 2
    px = cx + (Math.max(w, h) / 2)
    py = cy
    if g.p0 and g.p1:
        cx = g.p0[0] * w
        cy = g.p0[1] * h
        px = g.p1[0] * w
        py = g.p1[1] * h
    return {"cx": cx, "cy": cy, "R": Math.hypot(px - cx, py - cy) or 1, "ang": Math.atan2(py - cy, px - cx), "rr": g.rr if (g.rr > 0) else 1}
PL.radialGeo = _cb7sgf_44
# A pattern fill repeats a small tile. { kind: 'pattern', tw, th, ox, oy, rot, tile } where tile is a color, a gradient, or a list of those (top first), all measured inside the tile.
def _cb7sgf_45(g):
    t = g.tile
    return [] if (t == None) else (t if Array.isArray(t) else [t])
PL.tileList = _cb7sgf_45
def _cb7sgf_46(g, w, h):
    if g.kind == "pattern":
        def _cb7sgf_47(t):
            css = (((("linear-gradient(" + t) + ",") + t) + ")") if ((typeof(t)) == "string") else PL.cssGrad(t, g.tw, g.th)
            return ((((((((css + " ") + (g.ox or 0)) + "px ") + (g.oy or 0)) + "px / ") + g.tw) + "px ") + g.th) + "px repeat"
        var layers = PL.tileList(g).map(_cb7sgf_47)
        return layers.join(",")
    st = PL.gradStops(g)
    if g.kind == "radial":
        def _cb7sgf_48(n):
            return +n.toFixed(2)
        var G = PL.radialGeo(g, w, h)
        var swap = Math.abs(Math.sin(G.ang)) > 0.7071
        var rx = (G.R * G.rr) if swap else G.R
        var ry = G.R if swap else (G.R * G.rr)
        var f2 = _cb7sgf_48
        def _cb7sgf_49(s):
            return ((s[1] + " ") + (+(s[0] * 100).toFixed(2))) + "%"
        return ((((((((("radial-gradient(" + f2(rx)) + "px ") + f2(ry)) + "px at ") + f2(G.cx)) + "px ") + f2(G.cy)) + "px,") + st.map(_cb7sgf_49).join(",")) + ")"
    if not (((g.p0 and g.p1) and w) and h):
        def _cb7sgf_50(s):
            return ((s[1] + " ") + (+(s[0] * 100).toFixed(2))) + "%"
        return ((("linear-gradient(" + (g.a or 0)) + "deg,") + st.map(_cb7sgf_50).join(",")) + ")"
    # a line that sits anywhere: pick the CSS angle of that line and place each stop along CSS's own line through the middle of the box
    l = PL.gradLine(g.a, w, h, g)
    dx = l[2] - l[0]
    dy = l[3] - l[1]
    len = Math.sqrt((dx * dx) + (dy * dy)) or 1
    ux = dx / len
    uy = dy / len
    ang = (Math.atan2(ux, -uy) * 180) / Math.PI
    r = rad(ang)
    L = (Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r))) or 1
    def _cb7sgf_51(s):
        px = l[0] + (dx * s[0])
        py = l[1] + (dy * s[0])
        pos = (((((px - (w / 2)) * ux) + ((py - (h / 2)) * uy)) + (L / 2)) / L) * 100
        return ((s[1] + " ") + (+pos.toFixed(2))) + "%"
    return ((("linear-gradient(" + (+ang.toFixed(2))) + "deg,") + st.map(_cb7sgf_51).join(",")) + ")"
PL.cssGrad = _cb7sgf_46
def _cb7sgf_52(id, g, w, h):
    if g.kind == "pattern":
        var inner = ""
        var body = ""
        var list = PL.tileList(g).slice().reverse()
        def _cb7sgf_53(t, i):
            tid = (id + "t") + i
            if (typeof(t)) == "string":
                body += ((((("<rect width=\"" + g.tw) + "\" height=\"") + g.th) + "\" fill=\"") + t) + "\"/>"
            elif t and t.src:
                body += ((((("<image href=\"" + t.src) + "\" width=\"") + g.tw) + "\" height=\"") + g.th) + "\" preserveAspectRatio=\"none\"/>"
            else:
                inner += PL.svgGradDef(tid, t, g.tw, g.th).replace(regex("^<defs>|<\\/defs>$", "g"), "")
                body += ((((("<rect width=\"" + g.tw) + "\" height=\"") + g.th) + "\" fill=\"url(#") + tid) + ")\"/>"
        list.forEach(_cb7sgf_53)
        return ((((((((((((((("<defs>" + inner) + "<pattern id=\"") + id) + "\" patternUnits=\"userSpaceOnUse\" x=\"") + (g.ox or 0)) + "\" y=\"") + (g.oy or 0)) + "\" width=\"") + g.tw) + "\" height=\"") + g.th) + "\"") + (((" patternTransform=\"rotate(" + g.rot) + ")\"") if g.rot else "")) + ">") + body) + "</pattern></defs>"
    def _cb7sgf_54(s):
        return ((("<stop offset=\"" + s[0]) + "\" stop-color=\"") + s[1]) + "\"/>"
    stops = PL.gradStops(g).map(_cb7sgf_54).join("")
    if g.kind == "radial":
        var G = PL.radialGeo(g, w, h)
        var deg = (G.ang * 180) / Math.PI
        return ((((((((((((((((((((("<defs><radialGradient id=\"" + id) + "\" gradientUnits=\"userSpaceOnUse\" cx=\"") + G.cx) + "\" cy=\"") + G.cy) + "\" r=\"") + G.R) + "\" gradientTransform=\"translate(") + G.cx) + " ") + G.cy) + ") rotate(") + deg) + ") scale(1 ") + G.rr) + ") translate(") + (-G.cx)) + " ") + (-G.cy)) + ")\">") + stops) + "</radialGradient></defs>"
    l = PL.gradLine(g.a, w, h, g)
    return ((((((((((("<defs><linearGradient id=\"" + id) + "\" gradientUnits=\"userSpaceOnUse\" x1=\"") + l[0]) + "\" y1=\"") + l[1]) + "\" x2=\"") + l[2]) + "\" y2=\"") + l[3]) + "\">") + stops) + "</linearGradient></defs>"
PL.svgGradDef = _cb7sgf_52
# ---------- the canvas renderer ----------
js(r"""var CACHE = PL.imgCache = PL.imgCache || {};""")
declare CACHE
def _cb7sgf_55(id, src):
    if CACHE[id] and (CACHE[id].src == src):
        return CACHE[id].p
    def _cb7sgf_56(ok):
        def _cb7sgf_57():
            ok(im)
        im.onload = _cb7sgf_57
        def _cb7sgf_58():
            ok(None)
        im.onerror = _cb7sgf_58
    im = new Image()
    p = new Promise(_cb7sgf_56)
    im.src = src
    CACHE[id] = {"src": src, "p": p, "im": im}
    return p
PL.loadImg = _cb7sgf_55
TILEIMG = {}
def tileImage(src):
    c = TILEIMG[src]
    if c:
        return c.im if c.done else None
    im = new Image()
    c = TILEIMG[src] = {"im": im, "done": False}
    def _cb7sgf_59():
        c.done = True
        if PL.onTileLoad:
            PL.onTileLoad()
    im.onload = _cb7sgf_59
    im.src = src
    return None
def patternFill(ctx, f, w, h):
    t = ctx.getTransform() if ctx.getTransform else None
    var sc = Math.max(0.5, Math.min(4, Math.hypot(t.a, t.b))) if t else 1
    tw = Math.max(1, f.tw or 8)
    th = Math.max(1, f.th or 8)
    off = document.createElement("canvas")
    off.width = Math.max(1, Math.ceil(tw * sc))
    off.height = Math.max(1, Math.ceil(th * sc))
    oc = off.getContext("2d")
    oc.scale(sc, sc)
    def _cb7sgf_60(tl):
        if tl and tl.src:
            var im = tileImage(tl.src)
            if im:
                oc.drawImage(im, 0, 0, tw, th)
        else:
            oc.fillStyle = fillStyle(oc, tl, tw, th)
            oc.fillRect(0, 0, tw, th)
    PL.tileList(f).slice().reverse().forEach(_cb7sgf_60)
    pat = ctx.createPattern(off, "repeat")
    if (pat and pat.setTransform) and window.DOMMatrix:
        pat.setTransform(new DOMMatrix().rotate(f.rot or 0).translate(f.ox or 0, f.oy or 0).scale(1 / sc))
    return pat or "transparent"
def fillStyle(ctx, f, w, h):
    if f and ((typeof(f)) == "object"):
        if f.kind == "pattern":
            return patternFill(ctx, f, w, h)
        if f.kind == "radial":
            var G = PL.radialGeo(f, w, h)
            var stops = PL.gradStops(f)
            if not [G.cx, G.cy, G.R, G.rr].every(isFinite):
                return f.c1 or "#000"
            if Math.abs(G.rr - 1) < 0.001:
                var rg = ctx.createRadialGradient(G.cx, G.cy, 0, G.cx, G.cy, G.R)
                def _cb7sgf_61(s):
                    rg.addColorStop(Math.max(0, Math.min(1, s[0])) if isFinite(s[0]) else 0, s[1])
                stops.forEach(_cb7sgf_61)
                return rg
            # an ellipse: paint it once on a small sheet, then use the sheet as the fill
            var t = ctx.getTransform() if ctx.getTransform else None
            var sc = Math.max(0.1, Math.hypot(t.a, t.b)) if t else 1
            var off = document.createElement("canvas")
            off.width = Math.max(1, Math.ceil(w * sc))
            off.height = Math.max(1, Math.ceil(h * sc))
            var oc = off.getContext("2d")
            oc.scale(sc, sc)
            oc.translate(G.cx, G.cy)
            oc.rotate(G.ang)
            oc.scale(1, G.rr)
            var g2 = oc.createRadialGradient(0, 0, 0, 0, 0, G.R)
            def _cb7sgf_62(s):
                g2.addColorStop(Math.max(0, Math.min(1, s[0])) if isFinite(s[0]) else 0, s[1])
            stops.forEach(_cb7sgf_62)
            oc.fillStyle = g2
            oc.fillRect((-(w + h)) * 3, (-(w + h)) * 3, (w + h) * 6, (w + h) * 6)
            var pat = ctx.createPattern(off, "no-repeat")
            if (pat and pat.setTransform) and window.DOMMatrix:
                pat.setTransform(new DOMMatrix().scale(1 / sc))
            return pat or "#000"
        var l = PL.gradLine(f.a, w, h, f)
        if not l.every(isFinite):
            return f.c1 or "#000"
        var g = ctx.createLinearGradient(l[0], l[1], l[2], l[3])
        def _cb7sgf_63(s):
            g.addColorStop(Math.max(0, Math.min(1, s[0])) if isFinite(s[0]) else 0, s[1])
        PL.gradStops(f).forEach(_cb7sgf_63)
        return g
    return f or "#000"
def _cb7sgf_64(e):
    w = Math.max(1, e.sw or 1) * 2
    return [0.01, w * 1.9] if (e.dash == "dotted") else [w * 3, w * 2]
PL.dashArr = _cb7sgf_64
def wrap(ctx, text, maxW):
    out = []
    def _cb7sgf_65(para):
        words = para.split(" ")
        line = ""
        def _cb7sgf_66(wd, i):
            t = ((line + " ") + wd) if line else wd
            if (ctx.measureText(t).width > maxW) and line:
                out.push(line)
                line = wd
            else:
                line = t
        words.forEach(_cb7sgf_66)
        out.push(line)
    String(text).split("\n").forEach(_cb7sgf_65)
    return out
def _cb7sgf_67(e):
    return (((("italic " if e.italic else "") + ("700 " if e.bold else "400 ")) + e.size) + "px ") + PL.fontStack(e.font)
PL.fontCss = _cb7sgf_67
def _cb7sgf_68(f):
    def _cb7sgf_69(x):
        return x[0] == f
    F = PL.FONTS.filter(_cb7sgf_69)[0]
    return F[1] if F else f
PL.fontStack = _cb7sgf_68
def drawEl(ctx, e, imgs):
    if (PL.bgDraw and PL.bgOn) and PL.bgOn(e):
        PL.bgDraw(ctx, e)
    ctx.save()
    ctx.translate(e.x + (e.w / 2), e.y + (e.h / 2))
    ctx.rotate(rad(e.rot or 0))
    if e.flipX or e.flipY:
        ctx.scale((-1) if e.flipX else 1, (-1) if e.flipY else 1)
    ctx.translate((-e.w) / 2, (-e.h) / 2)
    ctx.globalAlpha = 1 if (e.opacity == None) else e.opacity
    if PL.fxBlur:
        PL.fxBlur(ctx, e)
    if e.blend and (e.blend != "normal"):
        ctx.globalCompositeOperation = e.blend
    if (e.type == "chip") and PL.chipDraw:
        PL.chipDraw(ctx, e, imgs, drawEl)
        ctx.restore()
        return
    if ((e.type == "text") and e.fx) and PL.fxMigrate:
        PL.fxMigrate(e)
    if ((((not ((e.type == "text") and e.kd)) or (PL.warpOn and PL.warpOn(e))) and PL.hasFxs) and PL.hasFxs(e)) and PL.fxStackDraw:
        PL.fxStackDraw(ctx, e, imgs, drawEl)
        ctx.restore()
        return
    if e.shadow:
        ctx.shadowColor = e.shadow.c
        ctx.shadowBlur = e.shadow.b
        ctx.shadowOffsetX = e.shadow.x
        ctx.shadowOffsetY = e.shadow.y
    if e.type == "shape":
        var p = new Path2D(PL.shapeD(e))
        var s = SHAPES[e.shape] or SHAPES.rect
        if PL.fxPre:
            def _cb7sgf_70():
                if e.fill:
                    ctx.fillStyle = fillStyle(ctx, e.fill, e.w, e.h)
                    ctx.fill(p, "evenodd" if PL.evenOdd(e) else "nonzero")
            PL.fxPre(ctx, e, _cb7sgf_70)
        # the outline goes around the shape (outside the edge) and the fill is drawn in front of it
        if e.open:
            if (e.sw > 0) and e.stroke:
                ctx.lineWidth = e.sw
                ctx.lineCap = "butt" if (e.dash == "dashed") else "round"
                ctx.lineJoin = "round"
                if e.dash:
                    ctx.setLineDash(PL.dashArr(e))
                ctx.strokeStyle = fillStyle(ctx, e.stroke, e.w, e.h) if ((typeof(e.stroke)) == "object") else e.stroke
                ctx.stroke(p)
                ctx.setLineDash([])
        elif ((e.sw > 0) and e.stroke) and (not e.fill):
            ctx.save()
            ctx.shadowColor = "transparent"
            ctx.lineWidth = e.sw
            ctx.strokeStyle = fillStyle(ctx, e.stroke, e.w, e.h) if ((typeof(e.stroke)) == "object") else e.stroke
            ctx.lineJoin = "round"
            if e.dash:
                ctx.lineCap = "round" if (e.dash == "dotted") else "butt"
                ctx.setLineDash(PL.dashArr(e))
            ctx.stroke(p)
            ctx.restore()
        elif ((e.sw > 0) and e.stroke) and (not PL.strokeOver(e)):
            var S = Math.ceil(e.sw * 2) + 4
            var clipP = new Path2D()
            clipP.rect(-S, -S, e.w + (2 * S), e.h + (2 * S))
            clipP.addPath(p)
            ctx.save()
            ctx.shadowColor = "transparent"
            ctx.clip(clipP, "evenodd")
            ctx.lineWidth = e.sw * 2
            ctx.strokeStyle = fillStyle(ctx, e.stroke, e.w, e.h) if ((typeof(e.stroke)) == "object") else e.stroke
            ctx.lineJoin = "round"
            if e.dash:
                ctx.lineCap = "round" if (e.dash == "dotted") else "butt"
                ctx.setLineDash(PL.dashArr(e))
            ctx.stroke(p)
            ctx.restore()
        if e.fill and (not e.open):
            ctx.fillStyle = fillStyle(ctx, e.fill, e.w, e.h)
            ctx.fill(p, "evenodd" if PL.evenOdd(e) else "nonzero")
        if PL.strokeOver(e):
            ctx.save()
            ctx.shadowColor = "transparent"
            ctx.lineWidth = e.sw * 2
            ctx.strokeStyle = fillStyle(ctx, e.stroke, e.w, e.h) if ((typeof(e.stroke)) == "object") else e.stroke
            ctx.lineJoin = "round"
            if e.dash:
                ctx.lineCap = "round" if (e.dash == "dotted") else "butt"
                ctx.setLineDash(PL.dashArr(e))
            ctx.stroke(p)
            ctx.restore()
    elif (((e.type == "image") and e.slice) and imgs) and imgs[e.id]:
        # a stretchable picture (a chip's look): corners keep their size, the middle stretches
        var Sl = e.slice
        var imS = imgs[e.id]
        var px = Sl.px or 1
        var sL = Sl.l * px
        var sR = Sl.r * px
        var sT = Sl.t * px
        var sB = Sl.b * px
        var dL = Sl.l * Sl.k
        var dR = Sl.r * Sl.k
        var dT = Sl.t * Sl.k
        var dB = Sl.b * Sl.k
        if (dL + dR) > e.w:
            var f1 = e.w / (dL + dR)
            dL *= f1
            dR *= f1
        if (dT + dB) > e.h:
            var f2 = e.h / (dT + dB)
            dT *= f2
            dB *= f2
        # the nine pieces are put together on a whole-pixel canvas first (their edges meet exactly), then that is drawn once: no seams where translucent edges would overlap
        var tf = ctx.getTransform() if ctx.getTransform else None
        var dsc = Math.max(1, Math.hypot(tf.a, tf.b)) if tf else 1
        var OW = Math.max(1, Math.round(e.w * dsc))
        var OH = Math.max(1, Math.round(e.h * dsc))
        var off = document.createElement("canvas")
        off.width = OW
        off.height = OH
        var oc = off.getContext("2d")
        var xs = [0, sL, imS.width - sR, imS.width]
        var ys = [0, sT, imS.height - sB, imS.height]
        var xd = [0, Math.round(dL * dsc), OW - Math.round(dR * dsc), OW]
        var yd = [0, Math.round(dT * dsc), OH - Math.round(dB * dsc), OH]
        cfor var gy = 0; gy < 3; gy += 1:
            cfor var gx = 0; gx < 3; gx += 1:
                var sw2 = xs[gx + 1] - xs[gx]
                var sh2 = ys[gy + 1] - ys[gy]
                var dw2 = xd[gx + 1] - xd[gx]
                var dh2 = yd[gy + 1] - yd[gy]
                if (((sw2 > 0) and (sh2 > 0)) and (dw2 > 0)) and (dh2 > 0):
                    oc.drawImage(imS, xs[gx], ys[gy], sw2, sh2, xd[gx], yd[gy], dw2, dh2)
        ctx.drawImage(off, 0, 0, e.w, e.h)
    elif e.type == "image":
        var im = imgs and imgs[e.id]
        if im:
            def _cb7sgf_71():
                ctx.save()
                ctx.clip(new Path2D(rr(e.w, e.h, e.radius or 0)))
                if e.filter and ("filter" in ctx):
                    ctx.filter = PL.filterCss(e.filter)
                k = Math.max(e.w / im.width, e.h / im.height)
                dw = im.width * k
                dh = im.height * k
                z = e.zoom or 1
                dw *= z
                dh *= z
                ctx.drawImage(im, ((e.w - dw) / 2) + (e.ox or 0), ((e.h - dh) / 2) + (e.oy or 0), dw, dh)
                ctx.restore()
            var paintImg = _cb7sgf_71
            if PL.fxPre:
                PL.fxPre(ctx, e, paintImg)
            paintImg()
    elif (((e.type == "text") and e.kd) and imgs) and imgs[e.id]:
        ctx.drawImage(imgs[e.id].canvas, 0, 0, e.w, imgs[e.id].h)
    elif e.type == "text":
        var txt = String(e.text).toUpperCase() if e.upper else String(e.text)
        ctx.font = PL.fontCss(e)
        ctx.fillStyle = fillStyle(ctx, e.color, e.w, e.h)
        ctx.textBaseline = "middle"
        ctx.textAlign = "left"
        if "letterSpacing" in ctx:
            ctx.letterSpacing = (e.ls or 0) + "px"
        var lines = wrap(ctx, txt, e.w)
        var lh = e.size * (e.lh or 1.2)
        def _cb7sgf_72(ln, i):
            ctx.textBaseline = "alphabetic"
            # the font's ascent and descent are measured from the baseline, so measure with it
            mt = ctx.measureText(ln)
            tw = mt.width
            x = ((e.w - tw) / 2) if (e.align == "center") else ((e.w - tw) if (e.align == "right") else 0)
            y = (i * lh) + (lh / 2)
            uy = y + (e.size * 0.42)
            # the page puts the text's own box (ascent + descent) in the middle of the line, so the picture does the same: that keeps downloaded text exactly where you see it
            if (mt.fontBoundingBoxAscent != None) and (mt.fontBoundingBoxDescent != None):
                var A = mt.fontBoundingBoxAscent
                var D = mt.fontBoundingBoxDescent
                y = ((i * lh) + ((lh - (A + D)) / 2)) + A
                uy = y + (e.size * 0.1)
            else:
                ctx.textBaseline = "middle"
            ctx.fillText(ln, x, y)
            if e.underline:
                ctx.fillRect(x, uy, tw, Math.max(1, e.size / 18))
        lines.forEach(_cb7sgf_72)
    ctx.restore()
PL.drawEl = drawEl
def _cb7sgf_73(f):
    return ((((((((((((("brightness(" + (100 if (f.br == None) else f.br)) + "%) contrast(") + (100 if (f.co == None) else f.co)) + "%) saturate(") + (100 if (f.sa == None) else f.sa)) + "%) grayscale(") + (f.gs or 0)) + "%) blur(") + (f.bl or 0)) + "px) sepia(") + (f.se or 0)) + "%)") + (((" hue-rotate(" + f.hu) + "deg)") if f.hu else "")) + (((" invert(" + f.iv) + "%)") if f.iv else "")
PL.filterCss = _cb7sgf_73
def _cb7sgf_74(ctx, pg):
    b = pg.bg or {"t": "solid", "c": "#fff"}
    ctx.fillStyle = fillStyle(ctx, b, pg.w, pg.h) if (b.t == "grad") else b.c
    ctx.fillRect(0, 0, pg.w, pg.h)
PL.paintBg = _cb7sgf_74
# a whole page as a canvas (scale 1 = the page's own pixels); images are loaded first
# safeText: a text element with safe:true keeps its words inside their box. Settings on the element: lines (most lines to show, the rest is cut with ...), fit (shrink the text until it fits the box, down to minsize),
# valign (top, middle or bottom: where the text sits in the box; text that is too tall spills the other way, so "bottom" lets it go up), grow (down, up or both: the box gets taller instead of spilling) and push (things that
# would be covered are moved out of the way). Shrinking comes first, then cutting at the line limit, then growing. It works on a copy of the page, so the design itself is never changed.
def _cb7sgf_75(pg):
    def _cb7sgf_76(e):
        return ((e and (e.type == "text")) and e.safe) and (not e.kd)
    if ((not pg) or (not pg.els)) or (not pg.els.some(_cb7sgf_76)):
        return pg
    cv = document.createElement("canvas")
    ctx = cv.getContext("2d")
    els = pg.els.slice()
    copied = {}
    def own(i):
        if not copied[i]:
            els[i] = Object.assign({}, els[i])
            copied[i] = 1
        return els[i]
    order = []
    def _cb7sgf_77(e, i):
        if ((e and (e.type == "text")) and e.safe) and (not e.kd):
            order.push(i)
    pg.els.forEach(_cb7sgf_77)
    def _cb7sgf_78(a, b):
        return (pg.els[a].y or 0) - (pg.els[b].y or 0)
    order.sort(_cb7sgf_78)
    def _cb7sgf_79(i):
        e = own(i)
        txt = String("" if (e.text == None) else e.text).toUpperCase() if e.upper else String("" if (e.text == None) else e.text)
        w = Math.max(1, e.w or 1)
        boxH = Math.max(1, e.h or 1)
        size = Math.max(1, e.size or 16)
        lhk = e.lh or 1.2
        maxL = Math.floor(e.lines) if (e.lines > 0) else 1e9
        minS = e.minsize if (e.minsize > 0) else Math.max(6, Math.round(size * 0.4))
        def setFont(sz):
            ctx.font = PL.fontCss({"italic": e.italic, "bold": e.bold, "size": sz, "font": e.font})
            if "letterSpacing" in ctx:
                ctx.letterSpacing = (e.ls or 0) + "px"
        def measure(sz):
            setFont(sz)
            ls = wrap(ctx, txt, w)
            return {"lines": ls, "h": (ls.length * sz) * lhk}
        m = measure(size)
        if e.fit:
            while (size > minS) and (not ((m.lines.length <= maxL) and (m.h <= (boxH + 0.5)))):
                size = Math.max(minS, size - 1)
                m = measure(size)
        lines = m.lines
        if lines.length > maxL:
            lines = lines.slice(0, maxL)
            if e.ellipsis != False:
                setFont(size)
                var last = lines[maxL - 1].replace(regex("\\s+$", ""), "")
                while last and (ctx.measureText(last + "…").width > w):
                    var sp = last.lastIndexOf(" ")
                    last = (last.slice(0, sp) if (sp > 0) else last.slice(0, -1)).replace(regex("\\s+$", ""), "")
                lines[maxL - 1] = last + "…"
        lh = size * lhk
        need = lines.length * lh
        baseY = e.y or 0
        baseH = boxH
        extra = 0
        if e.grow and (need > (boxH + 0.5)):
            extra = need - boxH
            if e.grow == "up":
                e.y = baseY - extra
            elif e.grow == "both":
                e.y = baseY - (extra / 2)
            boxH = need
            if e.push:
                var bx0 = e.x or 0
                var bx1 = bx0 + w
                var upShare = extra if (e.grow == "up") else ((extra / 2) if (e.grow == "both") else 0)
                var downShare = extra if (e.grow == "down") else ((extra / 2) if (e.grow == "both") else 0)
                def _cb7sgf_80(o, j):
                    if (((j == i) or (not o)) or o.hidden) or (o.type == "adjust"):
                        return
                    ox0 = o.x or 0
                    ox1 = ox0 + (o.w or 0)
                    if (Math.min(ox1, bx1) - Math.max(ox0, bx0)) <= 0:
                        return
                    if downShare and ((o.y or 0) >= ((baseY + baseH) - 1)):
                        own(j).y = (o.y or 0) + downShare
                    elif upShare and (((o.y or 0) + (o.h or 0)) <= (baseY + 1)):
                        own(j).y = (o.y or 0) - upShare
                els.forEach(_cb7sgf_80)
        off = ((boxH - need) / 2) if (e.valign == "middle") else ((boxH - need) if (e.valign == "bottom") else 0)
        # too tall for the box? the number is negative and the text spills the other way
        e.size = size
        e.text = lines.join("\n")
        e.y = (e.y or 0) + off
        e.h = need
    order.forEach(_cb7sgf_79)
    return Object.assign({}, pg, {"els": els})
PL.safeLayout = _cb7sgf_75
async def _cb7sgf_81(pg, scale, imgSrc):
    pg = PL.safeLayout(pg)
    cv = document.createElement("canvas")
    cv.width = Math.max(1, Math.round(pg.w * scale))
    cv.height = Math.max(1, Math.round(pg.h * scale))
    ctx = cv.getContext("2d")
    ctx.scale(scale, scale)
    imgs = {}
    cfor var j = 0; j < pg.els.length; j += 1:
        var t = pg.els[j]
        if ((t.type == "text") and t.kd) and window.KDText:
            try:
                imgs[t.id] = await KDText.raster(String(String(t.text).toUpperCase() if t.upper else t.text), {"w": t.w, "size": t.size, "color": t.color, "font": PL.fontStack(t.font), "bold": t.bold, "italic": t.italic, "align": t.align, "lh": t.lh or 1.2, "scale": Math.max(1, Math.min(3, scale))})
            except Exception as x:
                # falls back to plain text
                pass
    cfor var jj = 0; jj < pg.els.length; jj += 1:
        var t2 = pg.els[jj]
        if (t2.type == "image") and (not imgs[t2.id]):
            var isrc = t2.src or ((imgSrc(t2) or imgSrc(t2.img)) if imgSrc else None)
            if isrc:
                try:
                    imgs[t2.id] = await PL.loadImg(t2.id if t2.src else (t2.img or t2.id), isrc)
                except Exception as x:
                    pass
        elif (t2.type == "chip") and PL.chipParts:
            var ps = PL.chipParts(t2)
            cfor var q = 0; q < ps.length; q += 1:
                if (ps[q].type == "image") and ps[q].src:
                    try:
                        imgs[ps[q].id] = await PL.loadImg(ps[q].id, ps[q].src)
                    except Exception as x:
                        pass
    PL.paintBg(ctx, pg)
    iso = PL.isoPlan and PL.isoPlan(pg)
    # blend modes only mix inside their own group
    def _cb7sgf_82(e):
        return e.type == "adjust"
    if PL.adjPlan and pg.els.some(_cb7sgf_82):
        PL.adjDraw(ctx, PL.adjPlan(pg), imgs, pg, scale, drawEl)
    elif iso:
        PL.isoDraw(ctx, iso, imgs, scale, drawEl, pg)
    else:
        def _cb7sgf_83(e):
            if (not e.hidden) and (e.type != "adjust"):
                drawEl(ctx, e, imgs)
        pg.els.forEach(_cb7sgf_83)
    return cv
PL.renderPage = _cb7sgf_81
PL.FONTS = [["Inter", "\"Inter\",\"Helvetica Neue\",Helvetica,Arial,system-ui,sans-serif"], ["Georgia", "Georgia,\"Times New Roman\",serif"], ["Palatino", "\"Palatino Linotype\",Palatino,\"Book Antiqua\",serif"], ["Impact", "Impact,\"Arial Narrow Bold\",sans-serif"], ["Trebuchet", "\"Trebuchet MS\",Verdana,sans-serif"], ["Verdana", "Verdana,Geneva,sans-serif"], ["Futura", "Futura,\"Century Gothic\",\"Trebuchet MS\",sans-serif"], ["Didot", "Didot,\"Bodoni MT\",\"Times New Roman\",serif"], ["Optima", "Optima,Candara,\"Segoe UI\",sans-serif"], ["Baskerville", "Baskerville,\"Baskerville Old Face\",Georgia,serif"], ["Courier", "\"Courier New\",Courier,monospace"], ["Rounded", "ui-rounded,\"SF Pro Rounded\",\"Arial Rounded MT Bold\",Nunito,system-ui,sans-serif"], ["Handwriting", "\"Bradley Hand\",\"Segoe Print\",\"Comic Sans MS\",cursive"], ["Marker", "\"Marker Felt\",\"Chalkboard SE\",\"Comic Sans MS\",cursive"], ["Kubasta", "Kubasta,\"Trebuchet MS\",sans-serif"], ["Monogram", "Monogram,\"Courier New\",monospace"], ["Dyslexic", "OpenDyslexic,\"Comic Sans MS\",sans-serif"], ["Iosevka", "\"Iosevka Term\",ui-monospace,Menlo,monospace"]]
if window.RadiiFonts:
    RadiiFonts.attach(PL.FONTS)
