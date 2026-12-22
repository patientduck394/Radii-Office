# radix: js wrap
# Pally Text to Path: turns text into ONE path whose parts are the letters (an "ultrapath": a combined path with many outlines, holes included).
# The text is drawn exactly like Pally draws it (any font, size, weight, spacing, wrapping and underline), every letter's outline is traced from that picture
# and fitted with smooth curves, and all the outlines become the parts of a single shape you can fill, stroke, resize and edit. The tracing code is Inkpath's
# own (the Inkpath Text to Path). Unlicense.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if (not P) or (not PL):
    return
def _cb3fqw_1(m):
    if X and X.toast:
        X.toast(m)
toast = _cb3fqw_1
# ---------- tracing: a picture of the text -> closed outlines -> smooth curves ----------
def traceLoops(a, W, H):
    val = lambda x, y: 0 if ((((x < 0) or (y < 0)) or (x >= W)) or (y >= H)) else a[(y * W) + x]
    # edges: T = top of the cell, R = right, B = bottom, L = left; a key names a grid edge
    key = lambda t, x, y: ((t + x) + ",") + y
    @arrow
    def _cb3fqw_2(k):
        t = k[0]
        const [x, y] = k.slice(1).split(",").map(Number)
        if t == "h":
            const v0 = val(x, y)
            const v1 = val(x + 1, y)
            const f = (0.5 - v0) / ((v1 - v0) or 1e-6)
            return [x + Math.max(0, Math.min(1, f)), y]
        const v0 = val(x, y)
        const v1 = val(x, y + 1)
        const f = (0.5 - v0) / ((v1 - v0) or 1e-6)
        return [x, y + Math.max(0, Math.min(1, f))]
    pointOf = _cb3fqw_2
    next = new Map()
    # start edge key -> end edge key
    cross = lambda ax, ay, bx, by, cx, cy: ((bx - ax) * (cy - ay)) - ((by - ay) * (cx - ax))
    cfor let y = -1; y < H; y += 1:
        cfor let x = -1; x < W; x += 1:
            const tl = val(x, y) >= 0.5
            const tr = val(x + 1, y) >= 0.5
            const br = val(x + 1, y + 1) >= 0.5
            const bl = val(x, y + 1) >= 0.5
            const n = (((1 if tl else 0) + (1 if tr else 0)) + (1 if br else 0)) + (1 if bl else 0)
            if (n == 0) or (n == 4):
                continue
            const E = {"T": [key("h", x, y), x + 0.5, y], "R": [key("v", x + 1, y), x + 1, y + 0.5], "B": [key("h", x, y + 1), x + 0.5, y + 1], "L": [key("v", x, y), x, y + 0.5]}
            @arrow
            def _cb3fqw_3(e1, e2, cx, cy, cornerInside):
                # keep the inside on the right-hand side of the direction of travel
                p = E[e1]
                q = E[e2]
                cr = cross(p[1], p[2], q[1], q[2], cx, cy)
                insideRight = cr > 0
                if insideRight == cornerInside:
                    next.set(p[0], q[0])
                else:
                    next.set(q[0], p[0])
            const add = _cb3fqw_3
            const C = {"tl": [x, y, tl], "tr": [x + 1, y, tr], "br": [x + 1, y + 1, br], "bl": [x, y + 1, bl]}
            if (((tl and br) and (not tr)) and (not bl)) or (((tr and bl) and (not tl)) and (not br)):
                # a saddle: decide with the middle of the cell
                const mid = ((((val(x, y) + val(x + 1, y)) + val(x, y + 1)) + val(x + 1, y + 1)) / 4) >= 0.5
                const around = {"tl": ["T", "L"], "tr": ["T", "R"], "br": ["R", "B"], "bl": ["B", "L"]}
                @arrow
                def _cb3fqw_4(c):
                    if C[c][2] == (not mid):
                        add(around[c][0], around[c][1], C[c][0], C[c][1], C[c][2])
                ["tl", "tr", "br", "bl"].forEach(_cb3fqw_4)
                continue
            # one or three corners differ: cut off the odd corner
            const odd = ["tl", "tr", "br", "bl"].find(lambda c: C[c][2]) if (n == 1) else ["tl", "tr", "br", "bl"].find(lambda c: not C[c][2])
            const around = {"tl": ["T", "L"], "tr": ["T", "R"], "br": ["R", "B"], "bl": ["B", "L"]}[odd]
            if (n == 1) or (n == 3):
                add(around[0], around[1], C[odd][0], C[odd][1], C[odd][2])
                continue
            # two corners differ: a straight cut
            const cut = ["L", "R"] if (tl and tr) else (["L", "R"] if (bl and br) else (["T", "B"] if (tl and bl) else ["T", "B"]))
            const ref = C.tl if (tl and tr) else (C.bl if (bl and br) else (C.tl if (tl and bl) else C.tr))
            add(cut[0], cut[1], ref[0], ref[1], ref[2])
    loops = []
    seen = new Set()
    for start in next.keys():
        if seen.has(start):
            continue
        const pts = []
        let k = start
        let guard = 0
        js(r"""while (k && !seen.has(k) && guard++ < 4000000) { seen.add(k); pts.push(pointOf(k)); k = next.get(k); }""")
        if pts.length > 8:
            loops.push(pts.map(lambda p: {"x": p[0], "y": p[1]}))
    return loops
# ---------- 3. simplify and fit smooth curves (Schneider's algorithm) ----------
sub = lambda a, b: {"x": a.x - b.x, "y": a.y - b.y}
add = lambda a, b: {"x": a.x + b.x, "y": a.y + b.y}
mul = lambda a, s: {"x": a.x * s, "y": a.y * s}
dot = lambda a, b: (a.x * b.x) + (a.y * b.y)
len = lambda a: Math.hypot(a.x, a.y)
@arrow
def _cb3fqw_5(a):
    l = len(a) or 1
    return {"x": a.x / l, "y": a.y / l}
unit = _cb3fqw_5
def rdp(pts, eps, closed):
    if pts.length < 4:
        return pts
    keep = new Uint8Array(pts.length)
    @arrow
    def _cb3fqw_6(i, j):
        max = 0
        at = -1
        a = pts[i]
        b = pts[j]
        dx = b.x - a.x
        dy = b.y - a.y
        l2 = ((dx * dx) + (dy * dy)) or 1e-9
        cfor let m = i + 1; m < j; m += 1:
            let d
            if l2 < 1e-6:
                d = Math.hypot(pts[m].x - a.x, pts[m].y - a.y)
            else:
                d = Math.abs(((pts[m].x - a.x) * dy) - ((pts[m].y - a.y) * dx)) / Math.sqrt(l2)
            if d > max:
                max = d
                at = m
        if (max > eps) and (at > 0):
            keep[at] = 1
            run(i, at)
            run(at, j)
    run = _cb3fqw_6
    if closed:
        # split at the two farthest-apart points so both halves are open runs
        let far = 0
        let fd = -1
        cfor let m = 1; m < pts.length; m += 1:
            const d = ((pts[m].x - pts[0].x) ** 2) + ((pts[m].y - pts[0].y) ** 2)
            if d > fd:
                fd = d
                far = m
        keep[0] = 1
        keep[far] = 1
        run(0, far)
        const tail = pts.slice(far).concat([pts[0]])
        const kept2 = rdpOpen(tail, eps)
        const first = pts.filter(lambda _, m: keep[m])
        return first.concat(kept2.slice(1, -1))
    keep[0] = 1
    keep[pts.length - 1] = 1
    run(0, pts.length - 1)
    return pts.filter(lambda _, m: keep[m])
def rdpOpen(pts, eps):
    return rdp(pts, eps, False)
def bezAt(b, t):
    u = 1 - t
    return {"x": (((((u * u) * u) * b[0].x) + ((((3 * u) * u) * t) * b[1].x)) + ((((3 * u) * t) * t) * b[2].x)) + (((t * t) * t) * b[3].x), "y": (((((u * u) * u) * b[0].y) + ((((3 * u) * u) * t) * b[1].y)) + ((((3 * u) * t) * t) * b[2].y)) + (((t * t) * t) * b[3].y)}
def bezDeriv(b, t, n):
    # n = 1 or 2: first and second derivative
    u = 1 - t
    if n == 1:
        return {"x": ((((3 * u) * u) * (b[1].x - b[0].x)) + (((6 * u) * t) * (b[2].x - b[1].x))) + (((3 * t) * t) * (b[3].x - b[2].x)), "y": ((((3 * u) * u) * (b[1].y - b[0].y)) + (((6 * u) * t) * (b[2].y - b[1].y))) + (((3 * t) * t) * (b[3].y - b[2].y))}
    return {"x": ((6 * u) * ((b[2].x - (2 * b[1].x)) + b[0].x)) + ((6 * t) * ((b[3].x - (2 * b[2].x)) + b[1].x)), "y": ((6 * u) * ((b[2].y - (2 * b[1].y)) + b[0].y)) + ((6 * t) * ((b[3].y - (2 * b[2].y)) + b[1].y))}
def chordParams(pts):
    u = [0]
    cfor let i = 1; i < pts.length; i += 1:
        u.push(u[i - 1] + len(sub(pts[i], pts[i - 1])))
    total = u[u.length - 1] or 1
    return u.map(lambda v: v / total)
def generateBezier(pts, u, t1, t2):
    p0 = pts[0]
    p3 = pts[pts.length - 1]
    c00 = 0
    c01 = 0
    c11 = 0
    x0 = 0
    x1 = 0
    cfor let i = 0; i < pts.length; i += 1:
        const t = u[i]
        const s = 1 - t
        const b0 = (s * s) * s
        const b1 = ((3 * t) * s) * s
        const b2 = ((3 * t) * t) * s
        const b3 = (t * t) * t
        const a1 = mul(t1, b1)
        const a2 = mul(t2, b2)
        c00 += dot(a1, a1)
        c01 += dot(a1, a2)
        c11 += dot(a2, a2)
        const tmp = sub(pts[i], add(mul(p0, b0 + b1), mul(p3, b2 + b3)))
        x0 += dot(a1, tmp)
        x1 += dot(a2, tmp)
    det = (c00 * c11) - (c01 * c01)
    seg = len(sub(p3, p0))
    al = 0
    ar = 0
    if Math.abs(det) > 1e-12:
        al = ((x0 * c11) - (x1 * c01)) / det
        ar = ((c00 * x1) - (c01 * x0)) / det
    eps = 1e-6 * seg
    if (al < eps) or (ar < eps):
        al = ar = seg / 3
    return [p0, add(p0, mul(t1, al)), add(p3, mul(t2, ar)), p3]
def reparam(b, pts, u):
    @arrow
    def _cb3fqw_7(t, i):
        d = sub(bezAt(b, t), pts[i])
        d1 = bezDeriv(b, t, 1)
        d2 = bezDeriv(b, t, 2)
        num = dot(d, d1)
        den = dot(d1, d1) + dot(d, d2)
        return t if (Math.abs(den) < 1e-9) else Math.max(0, Math.min(1, t - (num / den)))
    return u.map(_cb3fqw_7)
def maxError(b, pts, u):
    max = 0
    at = Math.floor(pts.length / 2)
    cfor let i = 1; i < (pts.length - 1); i += 1:
        const d = sub(bezAt(b, u[i]), pts[i])
        const e = dot(d, d)
        if e > max:
            max = e
            at = i
    return {"max": max, "at": at}
def fitCubic(pts, t1, t2, err, out):
    if pts.length == 2:
        const d = len(sub(pts[1], pts[0])) / 3
        out.push([pts[0], add(pts[0], mul(t1, d)), add(pts[1], mul(t2, d)), pts[1]])
        return
    u = chordParams(pts)
    b = generateBezier(pts, u, t1, t2)
    js(r"""let { max, at } = maxError(b, pts, u);""")
    declare max, at
    if max < err:
        out.push(b)
        return
    if max < (err * 16):
        cfor let it = 0; it < 6; it += 1:
            u = reparam(b, pts, u)
            b = generateBezier(pts, u, t1, t2)
            js(r"""({ max, at } = maxError(b, pts, u));""")
            if max < err:
                out.push(b)
                return
    at = Math.max(1, Math.min(pts.length - 2, at))
    tc = unit(sub(pts[at - 1], pts[at + 1]))
    fitCubic(pts.slice(0, at + 1), t1, tc, err, out)
    fitCubic(pts.slice(at), mul(tc, -1), t2, err, out)
def fitRun(pts, err, t1o, t2o):
    n = pts.length
    # a nearly straight run stays a straight line (no wobble on the sides of letters like # or H)
    if (not t1o) and (n >= 2):
        const p0 = pts[0]
        const p1 = pts[n - 1]
        const dx = p1.x - p0.x
        const dy = p1.y - p0.y
        const L = Math.hypot(dx, dy)
        if L > 1e-6:
            let md = 0
            cfor let i = 1; i < (n - 1); i += 1:
                md = Math.max(md, Math.abs(((pts[i].x - p0.x) * dy) - ((pts[i].y - p0.y) * dx)) / L)
            if (md < (Math.sqrt(err) * 1.6)) or (md < (L * 0.012)):
                return [[p0, add(p0, mul({"x": dx, "y": dy}, 1 / 3)), add(p0, mul({"x": dx, "y": dy}, 2 / 3)), p1]]
    @arrow
    def _cb3fqw_8(i, dir):
        j = Math.max(0, Math.min(n - 1, i + (dir * Math.min(4, n - 1))))
        return unit(sub(pts[j], pts[i]))
    look = _cb3fqw_8
    t1 = t1o or look(0, 1)
    t2 = t2o or mul(look(n - 1, -1), 1)
    out = []
    fitCubic(pts, t1, t2, err, out)
    return out
# a closed outline -> a list of cubic segments (the loop closes itself)
def fitLoop(loop, eps, err):
    pts = rdp(loop, eps, True)
    if pts.length < 3:
        return None
    n = pts.length
    # corners: the outline turns sharply
    corner = new Array(n).fill(False)
    CORNER = Math.cos((38 * Math.PI) / 180)
    cfor let i = 0; i < n; i += 1:
        const p = pts[((i + n) - 1) % n]
        const c = pts[i]
        const q = pts[(i + 1) % n]
        const v1 = sub(c, p)
        const v2 = sub(q, c)
        if (len(v1) < 1e-6) or (len(v2) < 1e-6):
            continue
        if dot(unit(v1), unit(v2)) < CORNER:
            corner[i] = True
    cornerIdx = corner.map(lambda c, i: i if c else (-1)).filter(lambda i: i >= 0)
    segs = []
    @arrow
    def _cb3fqw_9(from_, to):
        # points from index "from" around to index "to" (inclusive), wrapping
        r = []
        let i = from_
        cfor let g = 0; g <= n; g += 1:
            r.push(pts[i])
            if (i == to) and (g > 0):
                break
            i = (i + 1) % n
        return r
    closedPts = _cb3fqw_9
    if not cornerIdx.length:
        # smooth loop: one run starting and ending at point 0
        const run = closedPts(0, 0)
        const tStart = unit(sub(pts[1], pts[n - 1]))
        const out = fitRun(run, err, tStart, mul(tStart, -1))
        return out
    cfor let c = 0; c < cornerIdx.length; c += 1:
        const a = cornerIdx[c]
        const b = cornerIdx[(c + 1) % cornerIdx.length]
        const run = closedPts(a, b)
        if run.length < 2:
            continue
        segs.push(*fitRun(run, err))
    return segs
# ---------- Pally part ----------
TEXT_KEYS = ["text", "font", "size", "bold", "italic", "underline", "align", "ls", "lh", "upper", "kd", "wave"]
# draw only this text (black on white) at a big scale, and read it back as coverage 0..1
async def maskOf(e):
    size = Math.max(4, e.size or 24)
    pad = Math.ceil(size * 0.8)
    lines = String(e.text or "").split("\n").length + Math.ceil(((String(e.text or "").length * size) * 0.62) / Math.max(10, e.w))
    W = Math.ceil(e.w + (pad * 2))
    H = Math.ceil(Math.max(e.h, (size * (e.lh or 1.2)) * lines) + (pad * 2))
    k = Math.max(1, Math.min(16, 1100 / size))
    while ((((W * k) * H) * k) > 22e6) and (k > 0.5):
        k *= 0.85
    t = {"id": "ttp", "type": "text", "text": e.text, "x": pad, "y": pad, "w": e.w, "h": Math.max(e.h, H - (pad * 2)), "rot": 0, "opacity": 1, "font": e.font, "size": e.size, "bold": e.bold, "italic": e.italic, "underline": e.underline, "align": e.align, "color": "#000000", "ls": e.ls or 0, "lh": e.lh or 1.2, "upper": not (not e.upper)}
    def _cb3fqw_10():
        return None
    cv = await PL.renderPage({"id": "ttp", "w": W, "h": H, "bg": {"t": "solid", "c": "#ffffff"}, "els": [t]}, k, _cb3fqw_10)
    Wp = cv.width
    Hp = cv.height
    d = cv.getContext("2d", {"willReadFrequently": True}).getImageData(0, 0, Wp, Hp).data
    a = new Float32Array(Wp * Hp)
    cfor var i = 0, n = Wp * Hp; i < n; i += 1:
        a[i] = 1 - (d[i * 4] / 255)
    return {"a": a, "W": Wp, "H": Hp, "k": Wp / W, "pad": pad}
# cubic segments -> Pally nodes [x, y, outX, outY, inX, inY], all in page units
def nodesOf(segs):
    n = segs.length
    out = []
    cfor var i = 0; i < n; i += 1:
        var g = segs[i]
        var pv = segs[((i - 1) + n) % n]
        out.push({"x": g[0].x, "y": g[0].y, "ox": g[1].x, "oy": g[1].y, "ix": pv[2].x, "iy": pv[2].y})
    return out
def curveBox(nodes, box):
    n = nodes.length
    cfor var i = 0; i < n; i += 1:
        var a = nodes[i]
        var b = nodes[(i + 1) % n]
        cfor var s = 0; s <= 8; s += 1:
            var t = s / 8
            var u = 1 - t
            var x = (((((u * u) * u) * a.x) + ((((3 * u) * u) * t) * a.ox)) + ((((3 * u) * t) * t) * b.ix)) + (((t * t) * t) * b.x)
            var y = (((((u * u) * u) * a.y) + ((((3 * u) * u) * t) * a.oy)) + ((((3 * u) * t) * t) * b.iy)) + (((t * t) * t) * b.y)
            box.x1 = Math.min(box.x1, x)
            box.y1 = Math.min(box.y1, y)
            box.x2 = Math.max(box.x2, x)
            box.y2 = Math.max(box.y2, y)
# the element for one text: a combined path (many outlines) or a plain path when there is only one outline
async def ultrapathOf(e):
    if e.kd:
        raise new Error("Keydown text cannot be turned into a path. Pick plain text!")
    if not String(e.text or "").trim():
        raise new Error("There are no letters to turn into a path!")
    try:
        if document.fonts and document.fonts.load:
            await document.fonts.load(PL.fontCss(e), String(e.text or "A"))
    except Exception as x:
        # the font may still be loading
        pass
    M = await maskOf(e)
    loops = traceLoops(M.a, M.W, M.H)
    if not loops.length:
        raise new Error("Nothing could be traced from that text!")
    gs = Math.max(1, ((e.size or 24) * M.k) / 220)
    eps = 0.9 * gs
    err = 1.4 * gs
    rad = ((e.rot or 0) * Math.PI) / 180
    cs = Math.cos(rad)
    sn = Math.sin(rad)
    cx = e.x + (e.w / 2)
    cy = e.y + (e.h / 2)
    def _cb3fqw_11(p):
        # raster pixel -> the text's own box -> the page (with the text's rotation baked in)
        var x = (e.x + (p.x / M.k)) - M.pad
        y = (e.y + (p.y / M.k)) - M.pad
        if rad:
            var dx = x - cx
            var dy = y - cy
            x = (cx + (dx * cs)) - (dy * sn)
            y = (cy + (dx * sn)) + (dy * cs)
        return {"x": x, "y": y}
    place = _cb3fqw_11
    parts = []
    def _cb3fqw_12(l):
        segs = fitLoop(l, eps, err * err)
        if segs and segs.length:
            def _cb3fqw_13(g):
                return g.map(place)
            parts.push(nodesOf(segs.map(_cb3fqw_13)))
    loops.forEach(_cb3fqw_12)
    if not parts.length:
        raise new Error("Nothing could be traced from that text!")
    # left to right, like reading
    def _cb3fqw_14(p, q):
        def _cb3fqw_15(n):
            return n.x
        def _cb3fqw_16(n):
            return n.x
        return Math.min.apply(None, p.map(_cb3fqw_15)) - Math.min.apply(None, q.map(_cb3fqw_16))
    parts.sort(_cb3fqw_14)
    box = {"x1": 1e9, "y1": 1e9, "x2": -1e9, "y2": -1e9}
    def _cb3fqw_17(p):
        curveBox(p, box)
    parts.forEach(_cb3fqw_17)
    w = Math.max(1, box.x2 - box.x1)
    h = Math.max(1, box.y2 - box.y1)
    def _cb3fqw_18(p):
        def _cb3fqw_19(n):
            return [(n.x - box.x1) / w, (n.y - box.y1) / h, (n.ox - n.x) / w, (n.oy - n.y) / h, (n.x - n.ix) / w, (n.y - n.iy) / h]
        return p.map(_cb3fqw_19)
    subs = parts.map(_cb3fqw_18)
    ne = JSON.parse(JSON.stringify(e))
    def _cb3fqw_20(k):
        del ne[k]
    TEXT_KEYS.forEach(_cb3fqw_20)
    Object.assign(ne, {"id": PL.uid(), "type": "shape", "x": box.x1, "y": box.y1, "w": w, "h": h, "rot": 0, "flipX": False, "flipY": False, "open": False, "radius": 0, "fill": e.color or "#14161f", "stroke": None, "sw": 0, "name": (e.name or "Text") + " path"})
    if subs.length == 1:
        ne.shape = "path"
        ne.pn = subs[0]
        del ne.subs
    else:
        ne.shape = "compound"
        ne.subs = subs
        del ne.pn
    return {"el": ne, "parts": subs.length}
# turns the selected text elements into paths (each text becomes one path with all its letters as parts)
async def convert(list):
    def _cb3fqw_21(e):
        return e and (e.type == "text")
    d = P.doc()
    pg = d.pages[d.cur]
    els = (list or (X.sels() if (X and X.sels) else [])).filter(_cb3fqw_21)
    if not els.length:
        toast("Pick some text first!")
        return False
    toast("Turning the text into a path...")
    made = []
    failed = ""
    cfor var i = 0; i < els.length; i += 1:
        try:
            made.push({"from": els[i], "to": await ultrapathOf(els[i])})
        except Exception as x:
            failed = x.message or "That text could not be turned into a path!"
    if not made.length:
        toast(failed)
        return False
    def _cb3fqw_22(m):
        at = pg.els.indexOf(m.from)
        if at >= 0:
            pg.els[at] = m.to.el
    made.forEach(_cb3fqw_22)
    P.drawPage()
    def _cb3fqw_23(m):
        return m.to.el.id
    P.select(made.map(_cb3fqw_23))
    P.commit()
    def _cb3fqw_24(s, m):
        return s + m.to.parts
    parts = made.reduce(_cb3fqw_24, 0)
    toast((((("Done! One path with " + parts) + " part") + ("" if (parts == 1) else "s")) + " (the letters)!") if (made.length == 1) else (((("Done! " + made.length) + " paths with ") + parts) + " parts in all!"))
    return True
window.PallyTextPath = {"convert": convert, "ultrapathOf": ultrapathOf}
