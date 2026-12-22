# radix: js wrap
# Inkpath: turn text into real, editable paths!
# The browser draws the text exactly like you see it (any font, weight, italic, spacing), then we trace the
# outline of every letter and fit smooth curves to it. Letters with holes (like O and A) become an Exclude of
# their pieces, the same way imported SVG paths do.
js("'use strict'")
# ---------- 1. draw the text big on a canvas ----------
def rasterize(obj):
    fs = obj.fontSize or 28
    text = String(obj.text or "")
    probe = document.createElement("canvas").getContext("2d")
    fontSpec = ((((("italic " if (obj.fontStyle == "italic") else "") + (obj.fontWeight or "normal")) + " ") + fs) + "px ") + fontStack(obj.fontFamily)
    probe.font = fontSpec
    ls = obj.letterSpacing or 0
    hasLS = "letterSpacing" in probe
    baseW = probe.measureText(text).width + ((ls * text.length) if hasLS else (ls * Math.max(0, text.length - 1)))
    # scale so a letter is about 900 pixels tall, but never a giant canvas
    k = Math.max(3, Math.min(40, 900 / fs))
    padEm = fs * 0.6
    while (((baseW + (padEm * 2)) * k) > 9000) and (k > 1):
        k *= 0.8
    W = Math.ceil((baseW + (padEm * 2)) * k)
    H = Math.ceil((fs * 2.2) * k)
    c = document.createElement("canvas")
    c.width = W
    c.height = H
    g = c.getContext("2d", {"willReadFrequently": True})
    g.font = ((((("italic " if (obj.fontStyle == "italic") else "") + (obj.fontWeight or "normal")) + " ") + (fs * k)) + "px ") + fontStack(obj.fontFamily)
    g.fillStyle = "#000"
    g.textBaseline = "alphabetic"
    anchor = "center" if (obj.textAlign == "middle") else ("right" if (obj.textAlign == "end") else "left")
    # where the text's own point (x, y) sits on the canvas
    ox = (((baseW / 2) + padEm) * k) if (anchor == "center") else (((baseW + padEm) * k) if (anchor == "right") else (padEm * k))
    oy = (fs * 1.6) * k
    g.textAlign = anchor
    if hasLS:
        g.letterSpacing = (ls * k) + "px"
        # the browser adds spacing after the last letter too, so centered and right text shifts a little, like SVG does
        g.fillText(text, ox, oy)
    elif ls:
        # no letter-spacing support: draw one letter at a time
        let x = (ox - ((baseW * k) / 2)) if (anchor == "center") else ((ox - (baseW * k)) if (anchor == "right") else ox)
        g.textAlign = "left"
        for ch in text:
            g.fillText(ch, x, oy)
            x += g.measureText(ch).width + (ls * k)
    else:
        g.fillText(text, ox, oy)
    # underline and strikethrough, like the SVG draws them
    lineW = baseW * k
    x0 = (ox - (lineW / 2)) if (anchor == "center") else ((ox - lineW) if (anchor == "right") else ox)
    if obj.underline:
        g.fillRect(x0, oy + ((fs * 0.1) * k), lineW, Math.max(1, (fs * 0.06) * k))
    if obj.strike:
        g.fillRect(x0, oy - ((fs * 0.3) * k), lineW, Math.max(1, (fs * 0.06) * k))
    data = g.getImageData(0, 0, W, H).data
    a = new Float32Array(W * H)
    cfor let i = 0, j = 3; i < a.length; i += 1, j += 4:
        a[i] = data[j] / 255
    return {"a": a, "W": W, "H": H, "k": k, "ox": ox, "oy": oy}
# ---------- 2. trace the outlines (marching squares with smooth edges) ----------
def traceLoops(a, W, H):
    val = lambda x, y: 0 if ((((x < 0) or (y < 0)) or (x >= W)) or (y >= H)) else a[(y * W) + x]
    # edges: T = top of the cell, R = right, B = bottom, L = left; a key names a grid edge
    key = lambda t, x, y: ((t + x) + ",") + y
    @arrow
    def _cb7ocx_1(k):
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
    pointOf = _cb7ocx_1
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
            def _cb7ocx_2(e1, e2, cx, cy, cornerInside):
                # keep the inside on the right-hand side of the direction of travel
                p = E[e1]
                q = E[e2]
                cr = cross(p[1], p[2], q[1], q[2], cx, cy)
                insideRight = cr > 0
                if insideRight == cornerInside:
                    next.set(p[0], q[0])
                else:
                    next.set(q[0], p[0])
            const add = _cb7ocx_2
            const C = {"tl": [x, y, tl], "tr": [x + 1, y, tr], "br": [x + 1, y + 1, br], "bl": [x, y + 1, bl]}
            if (((tl and br) and (not tr)) and (not bl)) or (((tr and bl) and (not tl)) and (not br)):
                # a saddle: decide with the middle of the cell
                const mid = ((((val(x, y) + val(x + 1, y)) + val(x, y + 1)) + val(x + 1, y + 1)) / 4) >= 0.5
                const around = {"tl": ["T", "L"], "tr": ["T", "R"], "br": ["R", "B"], "bl": ["B", "L"]}
                @arrow
                def _cb7ocx_3(c):
                    if C[c][2] == (not mid):
                        add(around[c][0], around[c][1], C[c][0], C[c][1], C[c][2])
                ["tl", "tr", "br", "bl"].forEach(_cb7ocx_3)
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
def _cb7ocx_4(a):
    l = len(a) or 1
    return {"x": a.x / l, "y": a.y / l}
unit = _cb7ocx_4
def rdp(pts, eps, closed):
    if pts.length < 4:
        return pts
    keep = new Uint8Array(pts.length)
    @arrow
    def _cb7ocx_5(i, j):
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
    run = _cb7ocx_5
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
    def _cb7ocx_6(t, i):
        d = sub(bezAt(b, t), pts[i])
        d1 = bezDeriv(b, t, 1)
        d2 = bezDeriv(b, t, 2)
        num = dot(d, d1)
        den = dot(d1, d1) + dot(d, d2)
        return t if (Math.abs(den) < 1e-9) else Math.max(0, Math.min(1, t - (num / den)))
    return u.map(_cb7ocx_6)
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
    @arrow
    def _cb7ocx_7(i, dir):
        j = Math.max(0, Math.min(n - 1, i + (dir * Math.min(4, n - 1))))
        return unit(sub(pts[j], pts[i]))
    look = _cb7ocx_7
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
    CORNER = Math.cos((50 * Math.PI) / 180)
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
    def _cb7ocx_8(from_, to):
        # points from index "from" around to index "to" (inclusive), wrapping
        r = []
        let i = from_
        cfor let g = 0; g <= n; g += 1:
            r.push(pts[i])
            if (i == to) and (g > 0):
                break
            i = (i + 1) % n
        return r
    closedPts = _cb7ocx_8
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
def nodesFromSegs(segs):
    s0 = segs[0][0]
    nodes = [{"x": s0.x, "y": s0.y, "cx1": s0.x, "cy1": s0.y, "cx2": segs[0][1].x, "cy2": segs[0][1].y}]
    @arrow
    def _cb7ocx_9(g, k):
        nx = segs[k + 1]
        nodes.push({"x": g[3].x, "y": g[3].y, "cx1": g[2].x, "cy1": g[2].y, "cx2": nx[1].x if nx else g[3].x, "cy2": nx[1].y if nx else g[3].y})
    segs.forEach(_cb7ocx_9)
    # Inkpath closes a loop with a copy of the first node
    first = nodes[0]
    last = nodes[nodes.length - 1]
    first.cx1 = last.cx1
    first.cy1 = last.cy1
    last.cx2 = first.cx2
    last.cy2 = first.cy2
    return nodes
@arrow
def _cb7ocx_10(pts):
    s = 0
    cfor let i = 0; i < pts.length; i += 1:
        const p = pts[i]
        const q = pts[(i + 1) % pts.length]
        s += (p.x * q.y) - (q.x * p.y)
    return s / 2
area = _cb7ocx_10
def inside(pt, poly):
    c = False
    js(r"""for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
            const a = poly[i], b = poly[j];
            if ((a.y > pt.y) !== (b.y > pt.y) && pt.x < ((b.x - a.x) * (pt.y - a.y)) / (b.y - a.y) + a.x) c = !c;
        }""")
    return c
# ---------- 4. text object -> path objects ----------
def textToPieces(obj):
    text = String(obj.text or "")
    if not text.trim():
        return []
    R = rasterize(obj)
    loops = traceLoops(R.a, R.W, R.H)
    if not loops.length:
        return []
    eps = 0.45 * Math.max(1, R.k / 8)
    err = 1.1 * Math.max(1, R.k / 8)
    shapes = []
    @arrow
    def _cb7ocx_11(l):
        segs = fitLoop(l, eps, err * err)
        if segs and segs.length:
            shapes.push({"raw": l, "segs": segs, "area": area(l)})
    loops.forEach(_cb7ocx_11)
    if not shapes.length:
        return []
    # outer outlines and holes have opposite directions
    biggest = shapes.reduce(lambda m, s: s if (Math.abs(s.area) > Math.abs(m.area)) else m, shapes[0])
    outerSign = Math.sign(biggest.area) or 1
    outers = shapes.filter(lambda s: Math.sign(s.area) == outerSign).sort(lambda a, b: Math.abs(a.area) - Math.abs(b.area))
    holes = shapes.filter(lambda s: Math.sign(s.area) != outerSign)
    @arrow
    def _cb7ocx_12(o):
        o.holes = []
    outers.forEach(_cb7ocx_12)
    @arrow
    def _cb7ocx_13(h):
        probe = h.raw[0]
        owner = outers.find(lambda o: (Math.abs(o.area) > Math.abs(h.area)) and inside(probe, o.raw))
        if owner:
            owner.holes.push(h)
    holes.forEach(_cb7ocx_13)
    # back to the drawing's units, and bake in any rotation
    cen = getCenter(obj) if ((typeof(getCenter)) == "function") else {"x": obj.x, "y": obj.y}
    rad = ((obj.rotation or 0) * Math.PI) / 180
    cs = Math.cos(rad)
    sn = Math.sin(rad)
    @arrow
    def _cb7ocx_14(p):
        x = (obj.x or 0) + ((p.x - R.ox) / R.k)
        y = (obj.y or 0) + ((p.y - R.oy) / R.k)
        if rad:
            const dx = x - cen.x
            const dy = y - cen.y
            x = (cen.x + (dx * cs)) - (dy * sn)
            y = (cen.y + (dx * sn)) + (dy * cs)
        return {"x": x, "y": y}
    place = _cb7ocx_14
    keep = JSON.parse(JSON.stringify(obj))
    js(r"""['text', 'fontSize', 'fontFamily', 'fontWeight', 'fontStyle', 'underline', 'strike', 'letterSpacing', 'textAlign', 'x', 'y', 'rotation'].forEach((k) => delete keep[k]);""")
    @arrow
    def _cb7ocx_15(s):
        segs = s.segs.map(lambda b: b.map(place))
        return Object.assign({}, JSON.parse(JSON.stringify(keep)), {"type": "path", "pathMode": "bezier", "nodes": nodesFromSegs(segs), "rotation": 0})
    pathOf = _cb7ocx_15
    result = []
    # left to right, like reading
    outers.sort(lambda a, b: Math.min(*a.raw.map(lambda p: p.x)) - Math.min(*b.raw.map(lambda p: p.x)))
    @arrow
    def _cb7ocx_16(o):
        parts = [pathOf(o)].concat(o.holes.map(pathOf))
        if parts.length == 1:
            result.push(parts[0])
            return
        acc = {"type": "boolean", "op": "exclude", "children": [parts[0], parts[1]], "opacity": 1 if (keep.opacity == undefined) else keep.opacity, "rotation": 0, "blur": keep.blur or 0}
        cfor let k = 2; k < parts.length; k += 1:
            acc = {"type": "boolean", "op": "exclude", "children": [acc, parts[k]], "opacity": 1, "rotation": 0, "blur": 0}
        # the pieces inside keep their own look; the wrapper carries opacity and blur only once
        @arrow
        def _cb7ocx_17(p):
            p.opacity = 1
            p.blur = 0
        parts.forEach(_cb7ocx_17)
        result.push(acc)
    outers.forEach(_cb7ocx_16)
    return result
def fontSpecOf(obj):
    return ((((("italic " if (obj.fontStyle == "italic") else "") + (obj.fontWeight or "normal")) + " ") + (obj.fontSize or 28)) + "px ") + fontStack(obj.fontFamily)
# convert every selected text; returns true when something changed
js(r"""window.convertTextsToPaths = async function convertTextsToPaths() {
        const idxs = selectedIndices.filter((i) => objects[i] && objects[i].type === 'text');
        if (!idxs.length) return false;
        for (const i of idxs) {
            try { if (document.fonts && document.fonts.load) await document.fonts.load(fontSpecOf(objects[i]), String(objects[i].text || 'A')); } catch (e) {}
        }
        const made = new Map();
        idxs.forEach((i) => { try { const p = textToPieces(objects[i]); if (p.length) made.set(i, p); } catch (e) { console.error(e); } });
        if (!made.size) return false;
        pushHistory(true);
        const sel = new Set(selectedIndices), out = [], newSel = [];
        objects.forEach((o, i) => {
            const r = made.get(i);
            if (r) r.forEach((p) => { newSel.push(out.length); out.push(p); });
            else { if (sel.has(i)) newSel.push(out.length); out.push(o); }
        });
        objects.length = 0;
        out.forEach((o) => objects.push(o));
        selectedIndices = newSel;
        return true;
    };""")
