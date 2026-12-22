# radix: js wrap
# Pally Shape math on real paths: Add, Subtract, Intersect and Exclude cut every outline where it crosses the others, keep the pieces that border the result
# and join them into new outlines. No picture is made, so the result is still a shape with a fill, a stroke and effects. Written for Pally. Uncopyright.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not X)) or (not PL):
    return
TOL = 0.02
EPS = 0.01
def clone(o):
    return JSON.parse(JSON.stringify(o))
# the outline of a shape as closed loops of page points (curves are cut into short pieces)
# a line drawn with a stroke (an open path, or an outline with no fill) is not a shape yet: its stroke is turned into a real outline first
def strokeOnly(e):
    return (((e.type == "shape") and (e.sw > 0)) and (not (not e.stroke))) and ((not (not e.open)) or (not e.fill))
def thin(p, tol):
    # fewer points, same line
    if p.length < 3:
        return p
    keep = [p[0]]
    last = 0
    cfor var i = 2; i < p.length; i += 1:
        var a = p[last]
        var b = p[i]
        var dx = b[0] - a[0]
        var dy = b[1] - a[1]
        var l = Math.hypot(dx, dy) or 1
        var far = False
        var off = 0
        cfor var j = last + 1; j < i; j += 1:
            off = Math.max(off, segD(p[j], a, b))
        # distance to the piece itself, so a line that goes out and comes straight back (the arm of an asterisk) keeps its tip
        far = (off > tol) or ((off > 0.004) and (l > 5.5))
        # bends keep a point every few px, straight parts stay long
        if far:
            keep.push(p[i - 1])
            last = i - 1
    keep.push(p[p.length - 1])
    return keep
def dashed(p, pat):
    out = []
    cur = [p[0]]
    k = 0
    left = pat[0]
    draw = True
    cfor var i = 1; i < p.length; i += 1:
        var a = p[i - 1]
        var b = p[i]
        var len = Math.hypot(b[0] - a[0], b[1] - a[1])
        var at = 0
        while (len - at) > left:
            at += left
            var q = [a[0] + (((b[0] - a[0]) * at) / len), a[1] + (((b[1] - a[1]) * at) / len)]
            if draw:
                cur.push(q)
                out.push(cur)
            cur = [q]
            draw = not draw
            k = (k + 1) % pat.length
            left = pat[k]
        left -= len - at
        cur.push(b)
    if draw and (cur.length > 1):
        out.push(cur)
    return out
def flat(e):
    # the outline as page points, fine enough to find the curves again afterwards
    f = window.PallyOffset._flatten(e, 3)
    return f
# ---- from many short pieces back to real curves: long pieces stay straight lines, sharp turns stay corners, the rest is fitted with Bezier curves ----
LONG = 11
SHARP = (28 * Math.PI) / 180
FIT = 0.3
def _cbz2w1_1(a, b):
    return [a[0] - b[0], a[1] - b[1]]
def _cbz2w1_2(a, b):
    return [a[0] + b[0], a[1] + b[1]]
def _cbz2w1_3(a, k):
    return [a[0] * k, a[1] * k]
def _cbz2w1_4(a, b):
    return (a[0] * b[0]) + (a[1] * b[1])
def _cbz2w1_5(a):
    return Math.hypot(a[0], a[1])
def _cbz2w1_6(a):
    l = len(a) or 1
    return [a[0] / l, a[1] / l]
sub = _cbz2w1_1
add = _cbz2w1_2
mul = _cbz2w1_3
dot = _cbz2w1_4
len = _cbz2w1_5
unit = _cbz2w1_6
def bez(c, t):
    u = 1 - t
    return [(((((u * u) * u) * c[0][0]) + ((((3 * u) * u) * t) * c[1][0])) + ((((3 * u) * t) * t) * c[2][0])) + (((t * t) * t) * c[3][0]), (((((u * u) * u) * c[0][1]) + ((((3 * u) * u) * t) * c[1][1])) + ((((3 * u) * t) * t) * c[2][1])) + (((t * t) * t) * c[3][1])]
def fitRun(p, t1, t2, out, depth):
    n = p.length
    a = p[0]
    b = p[n - 1]
    d3 = len(sub(b, a)) / 3
    if n == 2:
        out.push([a, add(a, mul(t1, d3)), add(b, mul(t2, d3)), b])
        return
    u = [0]
    cfor var i = 1; i < n; i += 1:
        u.push(u[i - 1] + len(sub(p[i], p[i - 1])))
    def _cbz2w1_7(x):
        return x / u[n - 1]
    u = u.map(_cbz2w1_7)
    var c
    var worst
    var at
    cfor var round = 0; round < 6; round += 1:
        var c00 = 0
        var c01 = 0
        var c11 = 0
        var x0 = 0
        var x1 = 0
        cfor var k = 0; k < n; k += 1:
            var t = u[k]
            var s = 1 - t
            var A1 = mul(t1, ((3 * s) * s) * t)
            var A2 = mul(t2, ((3 * s) * t) * t)
            var rest = sub(p[k], add(mul(a, ((s * s) * s) + (((3 * s) * s) * t)), mul(b, (((3 * s) * t) * t) + ((t * t) * t))))
            c00 += dot(A1, A1)
            c01 += dot(A1, A2)
            c11 += dot(A2, A2)
            x0 += dot(A1, rest)
            x1 += dot(A2, rest)
        var det = (c00 * c11) - (c01 * c01)
        var al = (((x0 * c11) - (x1 * c01)) / det) if det else d3
        var ar = (((c00 * x1) - (c01 * x0)) / det) if det else d3
        if (al < 1e-6) or (ar < 1e-6):
            al = ar = d3
        c = [a, add(a, mul(t1, al)), add(b, mul(t2, ar)), b]
        worst = 0
        at = n >> 1
        cfor var m = 1; m < (n - 1); m += 1:
            var e = len(sub(bez(c, u[m]), p[m]))
            if e > worst:
                worst = e
                at = m
        if worst <= FIT:
            out.push(c)
            return
        if worst > (FIT * 8):
            break
        cfor var q = 1; q < (n - 1); q += 1:
            # move each point's place on the curve closer (Newton's method)
            var v = u[q]
            var w = 1 - v
            var pt = sub(bez(c, v), p[q])
            var d1 = add(add(mul(sub(c[1], c[0]), (3 * w) * w), mul(sub(c[2], c[1]), (6 * w) * v)), mul(sub(c[3], c[2]), (3 * v) * v))
            var d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), 6 * w), mul(add(sub(c[3], mul(c[2], 2)), c[1]), 6 * v))
            var den = dot(d1, d1) + dot(pt, d2)
            if den:
                u[q] = Math.max(0, Math.min(1, v - (dot(pt, d1) / den)))
    if depth > 24:
        out.push(c)
        return
    mid = unit(sub(p[at - 1], p[at + 1]))
    # split at the worst point, keeping the join smooth
    fitRun(p.slice(0, at + 1), t1, mid, out, depth + 1)
    fitRun(p.slice(at), mul(mid, -1), t2, out, depth + 1)
# drop doubled points and needle spikes (a step out and straight back) before looking for curves
def tidy(lp):
    o = lp.slice()
    changed = True
    while changed and (o.length > 3):
        changed = False
        cfor var i = 0; (i < o.length) and (o.length > 3); i += 1:
            var n = o.length
            var a = o[((i - 1) + n) % n]
            var b = o[i]
            var c = o[(i + 1) % n]
            var ab = sub(b, a)
            var bc = sub(c, b)
            var l1 = len(ab)
            var l2 = len(bc)
            if (l1 < 0.3) or ((dot(ab, bc) < (((-0.9) * l1) * l2)) and ((Math.abs((ab[0] * bc[1]) - (ab[1] * bc[0])) / Math.max(l1, l2)) < 0.4)):
                o.splice(i, 1)
                i -= 1
                changed = True
    return o
# a closed loop of points -> Bezier pieces [start, control, control, end]; a straight piece has no controls
def curves(lp):
    lp = tidy(lp)
    n = lp.length
    dir = []
    L = []
    turn = []
    cfor var i = 0; i < n; i += 1:
        var d = sub(lp[(i + 1) % n], lp[i])
        L.push(len(d))
        dir.push(unit(d))
    cfor var j = 0; j < n; j += 1:
        turn.push(Math.acos(Math.max(-1, Math.min(1, dot(dir[((j - 1) + n) % n], dir[j])))))
    def _cbz2w1_8(l, k):
        return (((l > LONG) and (l > (2.5 * Math.min(L[((k - 1) + n) % n], L[(k + 1) % n])))) or (l > 60)) or ((turn[k] > SHARP) and (turn[(k + 1) % n] > SHARP))
    straight = L.map(_cbz2w1_8)
    def _cbz2w1_9(k):
        return ((turn[k] > SHARP) or straight[k]) or straight[((k - 1) + n) % n]
    brk = _cbz2w1_9
    start = 0
    while (start < n) and (not brk(start)):
        start += 1
    whole = start == n
    if whole:
        start = 0
    out = []
    cfor var s = 0; s < n; :
        var a = (start + s) % n
        if straight[a]:
            out.push([lp[a], None, None, lp[(a + 1) % n]])
            s += 1
            continue
        var run = [lp[a]]
        var e = a
        do:
            e = (e + 1) % n
            run.push(lp[e])
            s += 1
        while (s < n) and (not brk(e))
        # leave a straight neighbour in its own direction so the join is smooth; at a corner use the run's own direction
        var before = ((a - 1) + n) % n
        var t1 = dir[before] if ((turn[a] <= SHARP) and straight[before]) else dir[a]
        var last = ((e - 1) + n) % n
        var t2 = mul(dir[e] if ((turn[e] <= SHARP) and straight[e]) else dir[last], -1)
        if whole:
            t1 = unit(add(dir[n - 1], dir[0]))
            t2 = mul(t1, -1)
        fitRun(run, t1, t2, out, 0)
    return out
# path nodes [x, y, outX, outY, inX, inY] as fractions of the box; the in control point is the node minus "in"
def toPn(segs, x1, y1, w, h):
    m = segs.length
    def _cbz2w1_10(s, i):
        prev = segs[((i - 1) + m) % m]
        o = sub(s[1], s[0]) if s[1] else [0, 0]
        inn = sub(prev[3], prev[2]) if prev[2] else [0, 0]
        return [(s[0][0] - x1) / w, (s[0][1] - y1) / h, o[0] / w, o[1] / h, inn[0] / w, inn[1] / h]
    return segs.map(_cbz2w1_10)
def nodes(lp, x1, y1, w, h):
    return toPn(curves(lp), x1, y1, w, h)
def bounds(g):
    out = [g[0], g[3]]
    if g[1]:
        def _cbz2w1_11(k):
            a = (((-g[0][k]) + (3 * g[1][k])) - (3 * g[2][k])) + g[3][k]
            b = 2 * ((g[0][k] - (2 * g[1][k])) + g[2][k])
            c = g[1][k] - g[0][k]
            d = (b * b) - ((4 * a) * c)
            ts = []
            if Math.abs(a) < 1e-9:
                if b:
                    ts.push((-c) / b)
            elif d >= 0:
                ts.push(((-b) + Math.sqrt(d)) / (2 * a), ((-b) - Math.sqrt(d)) / (2 * a))
            def _cbz2w1_12(t):
                if (t > 0) and (t < 1):
                    out.push(bez(g, t))
            ts.forEach(_cbz2w1_12)
        [0, 1].forEach(_cbz2w1_11)
    return out
def strokeLoops(e):
    c = clone(e)
    if (c.shape != "compound") and ((not window.PallyNode) or (not PallyNode.toPath(c))):
        return None
    # the offset math can come back empty for one way of thinning the points and work for another (a smooth arch with a thick stroke did), so a few ways are tried
    tries = [0.08, 0, 0.2, 0.5, 1]
    # a line that comes close to itself (the middle bar of a B touches its spine) is widened piece by piece and joined, which keeps every hole; other lines use the faster offset
    lines = strokeLines(e, c, 0.3)
    # dashes that overlap each other (a dash that runs across where a closed line starts) would leave holes if they were just laid on top of each other, so they are joined the same way
    if lines and (touchesItself(lines, e.sw) or ((lines.length > 1) and e.dash)):
        var u = strokeUnion(lines, e.sw / 2)
        if u:
            return u
    cfor var ti = 0; ti < tries.length; ti += 1:
        var got = strokeLoopsAt(e, c, tries[ti])
        if got == False:
            return None
        if got:
            return got
    # the offset gave nothing in every try: the line is traced from the distance picture instead
    fine = strokeLines(e, c, 0.08)
    return strokeUnion(fine, e.sw / 2) if fine else None
def strokeLines(e, c, tol):
    lines = []
    def _cbz2w1_13(pn):
        return Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})
    def _cbz2w1_14(pn):
        return Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})
    def _cbz2w1_15(t):
        f = flat(t)
        pts = thin(f.pts, tol) if tol else f.pts.slice()
        if f.closed and (pts.length > 2):
            pts = pts.concat([pts[0]])
        if pts.length < 2:
            return
        def _cbz2w1_16(l):
            lines.push(l)
        (dashed(pts, PL.dashArr(e)) if (e.dash and PL.dashArr) else [pts]).forEach(_cbz2w1_16)
    (c.subs.map(_cbz2w1_14) if ((c.shape == "compound") and c.subs) else [c]).forEach(_cbz2w1_15)
    return lines
# true when two parts of the line that are far apart along it come closer than the stroke is wide
def touchesItself(lines, sw):
    def _cbz2w1_17(n, l):
        return n + l.length
    total = lines.reduce(_cbz2w1_17, 0)
    if total > 1500:
        return False
    cfor var li = 0; li < lines.length; li += 1:
        var l = lines[li]
        var acc = [0]
        cfor var i = 1; i < l.length; i += 1:
            acc.push(acc[i - 1] + Math.hypot(l[i][0] - l[i - 1][0], l[i][1] - l[i - 1][1]))
        cfor var a = 0; a < l.length; a += 1:
            cfor var b = a + 2; b < l.length; b += 1:
                if ((acc[b] - acc[a]) > (sw * 2.5)) and (Math.hypot(l[a][0] - l[b][0], l[a][1] - l[b][1]) < (sw * 0.95)):
                    return True
    return False
# the stroke as a picture of distances: every cell of a fine grid knows how far it is from the line, and the edge of the stroke is traced where that distance equals half the width
# (marching squares). Holes come out by themselves, however the line crosses or touches itself.
def strokeUnion(lines, r):
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def _cbz2w1_18(l):
        def _cbz2w1_19(p):
            x1 = Math.min(x1, p[0])
            y1 = Math.min(y1, p[1])
            x2 = Math.max(x2, p[0])
            y2 = Math.max(y2, p[1])
        l.forEach(_cbz2w1_19)
    lines.forEach(_cbz2w1_18)
    step = Math.max(0.3, (Math.max(x2 - x1, y2 - y1) + (2 * r)) / 1300)
    pad = r + (step * 3)
    ox = x1 - pad
    oy = y1 - pad
    nx = Math.ceil(((x2 - x1) + (2 * pad)) / step) + 1
    ny = Math.ceil(((y2 - y1) + (2 * pad)) / step) + 1
    if (nx * ny) > 2200000:
        return None
    F = new Float32Array(nx * ny).fill(r * 4)
    def _cbz2w1_20(l):
        cfor var i = 0; (i + 1) < l.length; i += 1:
            var a = l[i]
            var b = l[i + 1]
            var dx = b[0] - a[0]
            var dy = b[1] - a[1]
            var l2 = (dx * dx) + (dy * dy)
            var reach = r + (step * 2)
            var i0 = Math.max(0, Math.floor(((Math.min(a[0], b[0]) - reach) - ox) / step))
            var i1 = Math.min(nx - 1, Math.ceil(((Math.max(a[0], b[0]) + reach) - ox) / step))
            var j0 = Math.max(0, Math.floor(((Math.min(a[1], b[1]) - reach) - oy) / step))
            var j1 = Math.min(ny - 1, Math.ceil(((Math.max(a[1], b[1]) + reach) - oy) / step))
            cfor var j = j0; j <= j1; j += 1:
                cfor var k = i0; k <= i1; k += 1:
                    var px = ox + (k * step)
                    var py = oy + (j * step)
                    var t = Math.max(0, Math.min(1, (((px - a[0]) * dx) + ((py - a[1]) * dy)) / l2)) if l2 else 0
                    var d = Math.hypot((px - a[0]) - (dx * t), (py - a[1]) - (dy * t))
                    if d < F[(j * nx) + k]:
                        F[(j * nx) + k] = d
    lines.forEach(_cbz2w1_20)
    def _cbz2w1_21(i, j):
        return F[(j * nx) + i] - r
    V = _cbz2w1_21
    pts = {}
    adj = {}
    def _cbz2w1_22(kind, i, j):
        # where the edge of a cell is crossed: kind h = from (i,j) to (i+1,j), v = from (i,j) to (i,j+1)
        key = ((kind + i) + ",") + j
        if pts[key]:
            return key
        i2 = (i + 1) if (kind == "h") else i
        j2 = j if (kind == "h") else (j + 1)
        va = V(i, j)
        vb = V(i2, j2)
        t = va / (va - vb)
        pts[key] = [ox + ((i + ((i2 - i) * t)) * step), oy + ((j + ((j2 - j) * t)) * step)]
        return key
    cross = _cbz2w1_22
    def _cbz2w1_23(a, b):
        js(r"""(adj[a] = adj[a] || []).push(b);""")
        js(r"""(adj[b] = adj[b] || []).push(a);""")
    link = _cbz2w1_23
    cfor var j = 0; (j + 1) < ny; j += 1:
        cfor var i = 0; (i + 1) < nx; i += 1:
            var tl = V(i, j)
            var tr = V(i + 1, j)
            var br = V(i + 1, j + 1)
            var bl = V(i, j + 1)
            var ins = [tl < 0, tr < 0, br < 0, bl < 0]
            if ((ins[0] == ins[1]) and (ins[1] == ins[2])) and (ins[2] == ins[3]):
                continue
            var e = []
            # crossings around the cell: top, right, bottom, left
            if ins[0] != ins[1]:
                e.push(["t", cross("h", i, j)])
            if ins[1] != ins[2]:
                e.push(["r", cross("v", i + 1, j)])
            if ins[3] != ins[2]:
                e.push(["b", cross("h", i, j + 1)])
            if ins[0] != ins[3]:
                e.push(["l", cross("v", i, j)])
            if e.length == 2:
                link(e[0][1], e[1][1])
            elif e.length == 4:
                var mid = ((((tl + tr) + br) + bl) / 4) < 0
                var T = e[0][1]
                var R = e[1][1]
                var B = e[2][1]
                var L = e[3][1]
                if mid == ins[0]:
                    link(T, L)
                    link(R, B)
                else:
                    link(T, R)
                    link(L, B)
    seen = {}
    loops = []
    def _cbz2w1_24(k0):
        if seen[k0]:
            return
        loop = []
        cur = k0
        prev = None
        guard = 0
        js(r"""while (cur && !seen[cur] && guard++ < 400000) { seen[cur] = 1; loop.push(pts[cur]); var nb = adj[cur], nx2 = null; for (var q = 0; q < nb.length; q++) if (nb[q] !== prev && !seen[nb[q]]) { nx2 = nb[q]; break; } prev = cur; cur = nx2; }""")
        declare nb, nx2, q
        if loop.length > 3:
            loops.push(rdp(loop, Math.max(0.12, step * 0.45)))
    Object.keys(adj).forEach(_cbz2w1_24)
    def _cbz2w1_25(lp):
        return lp.length > 2
    return loops.filter(_cbz2w1_25)
# fewer points on a closed loop, keeping it within tol of the original
def rdp(loop, tol):
    n = loop.length
    far = 0
    fd = -1
    cfor var i = 1; i < n; i += 1:
        var d = Math.hypot(loop[i][0] - loop[0][0], loop[i][1] - loop[0][1])
        if d > fd:
            fd = d
            far = i
    def _cbz2w1_26(a, b):
        # points from index a to b (inclusive), simplified
        seg = []
        cfor var i = a; i <= b; i += 1:
            seg.push(loop[i % n])
        keep = new Array(seg.length).fill(False)
        keep[0] = keep[seg.length - 1] = True
        st = [[0, seg.length - 1]]
        while st.length:
            var q = st.pop()
            var s = q[0]
            var e = q[1]
            var mx = 0
            var mi = -1
            cfor var k = s + 1; k < e; k += 1:
                var d2 = segD(seg[k], seg[s], seg[e])
                if d2 > mx:
                    mx = d2
                    mi = k
            if (mi >= 0) and (mx > tol):
                keep[mi] = True
                st.push([s, mi], [mi, e])
        def _cbz2w1_27(_, k):
            return keep[k]
        return seg.filter(_cbz2w1_27)
    var part = _cbz2w1_26
    A = part(0, far)
    B = part(far, n)
    return A.slice(0, -1).concat(B.slice(0, -1))
def segD(p, a, b):
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    l2 = (dx * dx) + (dy * dy)
    if not l2:
        return Math.hypot(p[0] - a[0], p[1] - a[1])
    t = Math.max(0, Math.min(1, (((p[0] - a[0]) * dx) + ((p[1] - a[1]) * dy)) / l2))
    return Math.hypot((p[0] - a[0]) - (dx * t), (p[1] - a[1]) - (dy * t))
def strokeLoopsAt(e, c, tol):
    lines = []
    def _cbz2w1_28(pn):
        return Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})
    def _cbz2w1_29(pn):
        return Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})
    def _cbz2w1_30(t):
        f = flat(t)
        pts = thin(f.pts, tol) if tol else f.pts.slice()
        if f.closed and (pts.length > 2):
            pts = pts.concat([pts[0]])
        if pts.length < 2:
            return
        def _cbz2w1_31(l):
            lines.push(l)
        (dashed(pts, PL.dashArr(e)) if (e.dash and PL.dashArr) else [pts]).forEach(_cbz2w1_31)
    (c.subs.map(_cbz2w1_29) if ((c.shape == "compound") and c.subs) else [c]).forEach(_cbz2w1_30)
    # each line (or dash) is moved out by half the width; a closed outline has an outer and an inner edge
    def _cbz2w1_32(paths):
        def _cbz2w1_33(l):
            def _cbz2w1_34(q):
                return [q.X, q.Y]
            loops.push(l.map(_cbz2w1_34))
        paths.forEach(_cbz2w1_33)
    r = e.sw / 2
    loops = []
    take = _cbz2w1_32
    def _cbz2w1_35(n, l):
        return n + l.length
    total = lines.reduce(_cbz2w1_35, 0)
    if total > 6000:
        return False
    def _cbz2w1_36(l):
        shut = (l.length > 3) and (Math.hypot(l[0][0] - l[l.length - 1][0], l[0][1] - l[l.length - 1][1]) < 1e-6)
        if shut:
            # a closed line that touches or crosses itself (the middle of a B) has no clean "inside", so it is widened like an open line that comes back to its start; that keeps every hole
            var whole = window.PallyOffset._points(l, False, r, "round", True)
            if whole and whole.length:
                take(whole)
            else:
                var ring = l.slice(0, -1)
                take(window.PallyOffset._points(ring, True, r, "round", True))
                take(window.PallyOffset._points(ring, True, -r, "round", True))
        else:
            take(window.PallyOffset._points(l, False, r, "round", True))
    lines.forEach(_cbz2w1_36)
    return loops if loops.length else None
# a loop of curve pieces becomes points to work with, and every short edge remembers its curve and where on it it lies
def sample(segs):
    pts = []
    src = []
    def _cbz2w1_37(g):
        steps = 1
        if g[1]:
            steps = Math.max(12, Math.min(500, Math.ceil(((len(sub(g[1], g[0])) + len(sub(g[2], g[1]))) + len(sub(g[3], g[2]))) / 3)))
        cfor var k = 0; k < steps; k += 1:
            pts.push(bez(g, k / steps) if k else g[0])
            src.push({"c": g, "a": k / steps, "b": (k + 1) / steps})
    segs.forEach(_cbz2w1_37)
    pts.src = src
    return pts
# the exact curve pieces of a shape, straight from its nodes: nothing is guessed
def exact(t):
    N = window.PallyOffset._nodes(t)
    n = N.length
    out = []
    cfor var i = 0; i < ((n - 1) if t.open else n); i += 1:
        var a = N[i]
        var b = N[(i + 1) % n]
        var p = [a.x, a.y]
        var q = [b.x, b.y]
        if (((not a.ox) and (not a.oy)) and (not b.ix)) and (not b.iy):
            if len(sub(q, p)) > 1e-6:
                out.push([p, None, None, q])
        else:
            out.push([p, [a.x + a.ox, a.y + a.oy], [b.x - b.ix, b.y - b.iy], q])
    if out.length and (len(sub(out[0][0], out[out.length - 1][3])) > 1e-6):
        out.push([out[out.length - 1][3], None, None, out[0][0]])
    return out
def loopsOf(e):
    if strokeOnly(e):
        var l = strokeLoops(e)
        def _cbz2w1_38(lp):
            return sample(curves(lp))
        return l and l.map(_cbz2w1_38)
    c = clone(e)
    if (c.shape == "compound") and c.subs:
        def _cbz2w1_39(pn):
            return sample(exact(Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})))
        def _cbz2w1_40(l):
            return l.length > 2
        var parts = c.subs.map(_cbz2w1_39).filter(_cbz2w1_40)
        # a combined path that is filled as one lump (Combine) has overlapping pieces that are NOT holes: join them first
        if c.nz and (parts.length > 1):
            try:
                var un = run("add", [parts])
                if un.length:
                    def _cbz2w1_41(lp):
                        return sample(lp)
                    return un.map(_cbz2w1_41)
            except Exception as err:
                # fall back to the pieces
                pass
        return parts
    if ((c.type != "shape") or (not window.PallyNode)) or (not PallyNode.toPath(c)):
        return None
    one = sample(exact(c))
    return [one] if (one.length > 2) else None
def inside(loops, x, y):
    c = 0
    def _cbz2w1_42(p):
        n = p.length
        js(r"""for (var i = 0, j = n - 1; i < n; j = i++) { var a = p[i], b = p[j]; if ((a[1] > y) !== (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]) c++; }""")
        declare i, j, a, b
    loops.forEach(_cbz2w1_42)
    return (c & 1) == 1
def inter(a, b, c, d):
    rx = b[0] - a[0]
    ry = b[1] - a[1]
    sx = d[0] - c[0]
    sy = d[1] - c[1]
    den = (rx * sy) - (ry * sx)
    if Math.abs(den) < 1e-12:
        return None
    qx = c[0] - a[0]
    qy = c[1] - a[1]
    t = ((qx * sy) - (qy * sx)) / den
    u = ((qx * ry) - (qy * rx)) / den
    if (((t < 0) or (t > 1)) or (u < 0)) or (u > 1):
        return None
    return [t, u]
def segPoint(p, a, b):
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    l2 = (dx * dx) + (dy * dy)
    if not l2:
        return None
    t = (((p[0] - a[0]) * dx) + ((p[1] - a[1]) * dy)) / l2
    if (t <= 1e-9) or (t >= (1 - 1e-9)):
        return None
    qx = (a[0] + (dx * t)) - p[0]
    qy = (a[1] + (dy * t)) - p[1]
    return t if (((qx * qx) + (qy * qy)) <= (TOL * TOL)) else None
# ops: add, subtract (first shape minus the rest), intersect, xor; operands is a list of loop lists
def run(op, operands):
    pts = []
    grid = {}
    def ident(q):
        cx = Math.floor(q[0] / TOL)
        cy = Math.floor(q[1] / TOL)
        cfor var gx = -1; gx <= 1; gx += 1:
            cfor var gy = -1; gy <= 1; gy += 1:
                var l = grid[((cx + gx) + ",") + (cy + gy)]
                if l:
                    cfor var i = 0; i < l.length; i += 1:
                        var p = pts[l[i]]
                        if Math.hypot(p[0] - q[0], p[1] - q[1]) <= TOL:
                            return l[i]
        pts.push(q)
        k = (cx + ",") + cy
        js(r"""(grid[k] = grid[k] || []).push(pts.length - 1);""")
        return pts.length - 1
    L = []
    def _cbz2w1_43(loops, oi):
        def _cbz2w1_44(lp):
            L.push({"o": oi, "ids": lp.map(ident), "src": lp.src})
        loops.forEach(_cbz2w1_44)
    operands.forEach(_cbz2w1_43)
    E = []
    def _cbz2w1_45(lp, li):
        def _cbz2w1_46(id, i):
            to = lp.ids[(i + 1) % lp.ids.length]
            if to != id:
                E.push({"l": li, "a": id, "b": to, "s": lp.src[i], "cut": []})
        lp.ids.forEach(_cbz2w1_46)
    L.forEach(_cbz2w1_45)
    def _cbz2w1_47(e):
        p = pts[e.a]
        q = pts[e.b]
        return [Math.min(p[0], q[0]) - TOL, Math.min(p[1], q[1]) - TOL, Math.max(p[0], q[0]) + TOL, Math.max(p[1], q[1]) + TOL]
    bb = E.map(_cbz2w1_47)
    cfor var i = 0; i < E.length; i += 1:
        cfor var j = i + 1; j < E.length; j += 1:
            var A = bb[i]
            var B = bb[j]
            if (((A[2] < B[0]) or (B[2] < A[0])) or (A[3] < B[1])) or (B[3] < A[1]):
                continue
            if ((((E[i].l == E[j].l) and (E[i].a != E[j].a)) and (E[i].b != E[j].b)) and (E[i].a != E[j].b)) and (E[i].b != E[j].a):
                # same loop: still cut where it crosses itself
                pass
            var a = pts[E[i].a]
            var b = pts[E[i].b]
            var c = pts[E[j].a]
            var d = pts[E[j].b]
            var h = inter(a, b, c, d)
            if (((h and (h[0] > 1e-9)) and (h[0] < (1 - 1e-9))) and (h[1] > 1e-9)) and (h[1] < (1 - 1e-9)):
                var id = ident([a[0] + ((b[0] - a[0]) * h[0]), a[1] + ((b[1] - a[1]) * h[0])])
                E[i].cut.push([h[0], id])
                E[j].cut.push([h[1], id])
            var t1 = segPoint(c, a, b)
            if t1 != None:
                E[i].cut.push([t1, E[j].a])
            var t2 = segPoint(d, a, b)
            if t2 != None:
                E[i].cut.push([t2, E[j].b])
            var t3 = segPoint(a, c, d)
            if t3 != None:
                E[j].cut.push([t3, E[i].a])
            var t4 = segPoint(b, c, d)
            if t4 != None:
                E[j].cut.push([t4, E[i].b])
    def _cbz2w1_48(x, y):
        def _cbz2w1_49(lp):
            return inside(lp, x, y)
        fl = operands.map(_cbz2w1_49)
        any = fl.some(Boolean)
        if op == "add":
            return any
        if op == "intersect":
            return fl.every(Boolean)
        if op == "subtract":
            return fl[0] and (not fl.slice(1).some(Boolean))
        return (fl.filter(Boolean).length % 2) == 1
    N = operands.length
    f = _cbz2w1_48
    out = {}
    seen = {}
    def _cbz2w1_50(e):
        def _cbz2w1_51(p, q):
            return p[0] - q[0]
        seq = [[0, e.a]].concat(e.cut.sort(_cbz2w1_51)).concat([[1, e.b]])
        cfor var k = 0; (k + 1) < seq.length; k += 1:
            var a = seq[k][1]
            var b = seq[k + 1][1]
            if a == b:
                continue
            var p = pts[a]
            var q = pts[b]
            var dx = q[0] - p[0]
            var dy = q[1] - p[1]
            var len = Math.hypot(dx, dy)
            if len < 1e-9:
                continue
            var mx = (p[0] + q[0]) / 2
            var my = (p[1] + q[1]) / 2
            var nx = (dy / len) * EPS
            var ny = ((-dx) / len) * EPS
            var L1 = f(mx + nx, my + ny)
            var L2 = f(mx - nx, my - ny)
            if L1 == L2:
                continue
            var from_ = a if L1 else b
            var to = b if L1 else a
            var key = (from_ + ">") + to
            if seen[key]:
                continue
            seen[key] = 1
            var g = e.s
            var ta = g.a + ((g.b - g.a) * seq[k][0])
            var tb = g.a + ((g.b - g.a) * seq[k + 1][0])
            js(r"""(out[from_] = out[from_] || []).push({ a: from_, b: to, used: false, c: g.c, t0: L1 ? ta : tb, t1: L1 ? tb : ta });""")
    E.forEach(_cbz2w1_50)
    loops = []
    all = []
    def _cbz2w1_52(k):
        def _cbz2w1_53(s):
            all.push(s)
        out[k].forEach(_cbz2w1_53)
    Object.keys(out).forEach(_cbz2w1_52)
    def _cbz2w1_54(s0):
        if s0.used:
            return
        chain = []
        cur = s0
        guard = 0
        ok = False
        js(r"""while (cur && !cur.used && guard++ < 200000) {
        cur.used = true; chain.push(cur); if (cur.b === s0.a) { ok = true; break; }
        var cand = (out[cur.b] || []).filter(function (q) { return !q.used; }); if (!cand.length) break;
        if (cand.length > 1) { var ix = pts[cur.b][0] - pts[cur.a][0], iy = pts[cur.b][1] - pts[cur.a][1], best = -1e18, pick = cand[0]; cand.forEach(function (q) { var ox = pts[q.b][0] - pts[q.a][0], oy = pts[q.b][1] - pts[q.a][1], c = (ix * oy - iy * ox) / ((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1); if (c > best) { best = c; pick = q; } }); cur = pick; } else cur = cand[0];
      }""")
        declare cand, ix, iy, best, pick
        if ok and (chain.length >= 2):
            loops.push(rebuild(chain, pts))
    all.forEach(_cbz2w1_54)
    def _cbz2w1_55(l):
        return l.length > 1
    return loops.filter(_cbz2w1_55)
# where on a curve a point lies, starting from a good guess
def nearest(c, p, t):
    cfor var i = 0; i < 8; i += 1:
        var w = 1 - t
        var q = sub(bez(c, t), p)
        var d1 = add(add(mul(sub(c[1], c[0]), (3 * w) * w), mul(sub(c[2], c[1]), (6 * w) * t)), mul(sub(c[3], c[2]), (3 * t) * t))
        var d2 = add(mul(add(sub(c[2], mul(c[1], 2)), c[0]), 6 * w), mul(add(sub(c[3], mul(c[2], 2)), c[1]), 6 * t))
        var den = dot(d1, d1) + dot(q, d2)
        if not den:
            break
        t = Math.max(0, Math.min(1, t - (dot(q, d1) / den)))
    return t
# the part of a curve between two places on it (backwards when the second comes first)
def part(c, a, b):
    def _cbz2w1_56(p, q, t):
        return [p[0] + ((q[0] - p[0]) * t), p[1] + ((q[1] - p[1]) * t)]
    mix = _cbz2w1_56
    def _cbz2w1_57(g, t):
        p = mix(g[0], g[1], t)
        q = mix(g[1], g[2], t)
        r = mix(g[2], g[3], t)
        pq = mix(p, q, t)
        qr = mix(q, r, t)
        m = mix(pq, qr, t)
        return [[g[0], p, pq, m], [m, qr, r, g[3]]]
    cut = _cbz2w1_57
    lo = Math.min(a, b)
    hi = Math.max(a, b)
    g = cut(c, lo)[1] if (lo > 0) else c
    if hi < 1:
        g = cut(g, ((hi - lo) / (1 - lo)) if (lo < 1) else 0)[0]
    return g if (a <= b) else [g[3], g[2], g[1], g[0]]
# short edges that follow one another on the same curve are one piece of it again
def rebuild(chain, pts):
    runs = []
    def _cbz2w1_58(s):
        r = runs[runs.length - 1]
        if ((r and (r.c == s.c)) and ((s.t1 > s.t0) == (r.t1 > r.t0))) and (Math.abs(s.t0 - r.t1) < 0.05):
            r.t1 = s.t1
            r.b = s.b
        else:
            runs.push({"c": s.c, "t0": s.t0, "t1": s.t1, "a": s.a, "b": s.b})
    chain.forEach(_cbz2w1_58)
    f = runs[0]
    l = runs[runs.length - 1]
    if (((runs.length > 1) and (l.c == f.c)) and ((l.t1 > l.t0) == (f.t1 > f.t0))) and (Math.abs(f.t0 - l.t1) < 0.05):
        f.t0 = l.t0
        f.a = l.a
        runs.pop()
    segs = []
    def _cbz2w1_59(r):
        p = pts[r.a]
        q = pts[r.b]
        if not r.c[1]:
            segs.push([p, None, None, q])
            return
        var g = part(r.c, nearest(r.c, p, r.t0), nearest(r.c, q, r.t1))
        d0 = sub(p, g[0])
        d1 = sub(q, g[3])
        segs.push([p, add(g[1], d0), add(g[2], d1), q])
    runs.forEach(_cbz2w1_59)
    # leave out crumbs, and join straight pieces that carry on in the same direction
    cfor var i = 0; (i < segs.length) and (segs.length > 2); i += 1:
        var g = segs[i]
        var nx = segs[(i + 1) % segs.length]
        if (len(sub(g[3], g[0])) < 0.15) and ((not g[1]) or ((len(sub(g[1], g[0])) + len(sub(g[2], g[3]))) < 0.3)):
            var before = segs[((i - 1) + segs.length) % segs.length]
            before[3] = g[3]
            segs.splice(i, 1)
            i -= 1
            continue
        if (not g[1]) and (not nx[1]):
            var u = sub(g[3], g[0])
            var v = sub(nx[3], nx[0])
            if (dot(u, v) > 0) and ((Math.abs((u[0] * v[1]) - (u[1] * v[0])) / (len(add(u, v)) or 1)) < 0.01):
                segs[i] = [g[0], None, None, nx[3]]
                segs.splice((i + 1) % segs.length, 1)
                i -= 2 if ((i + 1) > segs.length) else 1
    return segs
def area(p):
    a = 0
    n = p.length
    cfor var i = 0; i < n; i += 1:
        var q = p[(i + 1) % n]
        a += (p[i][0] * q[1]) - (q[0] * p[i][1])
    return a / 2
# writes the loops into an element: one loop is a normal path, several loops (holes, pieces) a compound shape
def write(e, loops):
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def _cbz2w1_60(l):
        def _cbz2w1_61(g):
            def _cbz2w1_62(p):
                x1 = Math.min(x1, p[0])
                y1 = Math.min(y1, p[1])
                x2 = Math.max(x2, p[0])
                y2 = Math.max(y2, p[1])
            bounds(g).forEach(_cbz2w1_62)
        l.forEach(_cbz2w1_61)
    loops.forEach(_cbz2w1_60)
    def _cbz2w1_63(l):
        return toPn(l, x1, y1, w, h)
    w = Math.max(1, x2 - x1)
    h = Math.max(1, y2 - y1)
    mk = _cbz2w1_63
    e.x = x1
    e.y = y1
    e.w = w
    e.h = h
    e.rot = 0
    e.flipX = False
    e.flipY = False
    e.open = False
    e.radius = 0
    if loops.length == 1:
        e.shape = "path"
        e.pn = mk(loops[0])
        del e.subs
    else:
        e.shape = "compound"
        e.subs = loops.map(mk)
        del e.pn
# holes must run the opposite way round to the outline around them: the page does not care (it fills "every other layer"), but font tools such as Glyphr Studio only cut a hole
# where the direction is opposite. So loops are written outline-clockwise and hole-counterclockwise, however deep they sit in each other.
def reversePn(pn):
    o = []
    cfor var i = pn.length - 1; i >= 0; i -= 1:
        var n = pn[i]
        o.push([n[0], n[1], -(n[4] or 0), -(n[5] or 0), -(n[2] or 0), -(n[3] or 0)])
    return o
def orientSubs(subs, w, h):
    def _cbz2w1_64(pn):
        def _cbz2w1_65(n):
            return [n[0] * w, n[1] * h]
        return pn.map(_cbz2w1_65)
    polys = subs.map(_cbz2w1_64)
    def _cbz2w1_66(pn, i):
        depth = 0
        q = polys[i][0]
        def _cbz2w1_67(pl, j):
            if (j != i) and inside([pl], q[0], q[1]):
                depth += 1
        polys.forEach(_cbz2w1_67)
        a = 0
        pl2 = polys[i]
        cfor var k = 0; k < pl2.length; k += 1:
            var b = pl2[(k + 1) % pl2.length]
            a += (pl2[k][0] * b[1]) - (b[0] * pl2[k][1])
        want = (-1) if (depth % 2) else 1
        return reversePn(pn) if (a and ((1 if (a > 0) else (-1)) != want)) else pn
    return subs.map(_cbz2w1_66)
def _cbz2w1_68(w, h, r, e):
    subs = (e and e.subs) or []
    if e and e.nz:
        def _cbz2w1_69(pn):
            return PL.pathD(pn, True, w, h)
        return subs.map(_cbz2w1_69).join("")
    def _cbz2w1_70(pn):
        return PL.pathD(pn, True, w, h)
    return orientSubs(subs, w, h).map(_cbz2w1_70).join("")
PL.SHAPES.compound = {"name": "Combined path", "evenodd": True, "d": _cbz2w1_68}
# returns the new element or null when a shape cannot be turned into an outline (then the old picture way is used)
# the exact outline (curves kept) of a closed shape, or null
def exactLoops(e):
    c = clone(e)
    if (c.type != "shape") or c.open:
        return None
    if (c.shape == "compound") and c.subs:
        def _cbz2w1_71(pn):
            return exact(Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False}))
        def _cbz2w1_72(l):
            return l.length > 1
        return c.subs.map(_cbz2w1_71).filter(_cbz2w1_72)
    if (not window.PallyNode) or (not PallyNode.toPath(c)):
        # shapes made of several pieces (rings, frames, gears...) have no single node path: follow their outline with short straight pieces
        var loopsPn = outlineNodes(c)
        if not loopsPn:
            return None
        var made = []
        def _cbz2w1_71b(pn):
            made.push(exact(Object.assign(clone(c), {"shape": "path", "pn": pn, "open": False})))
        loopsPn.forEach(_cbz2w1_71b)
        def _cbz2w1_71c(l):
            return l.length > 1
        made = made.filter(_cbz2w1_71c)
        return made if made.length else None
    one = exact(c)
    return [one] if (one.length > 1) else None
def _cbz2w1_partM(t):
    return "M" + t
def outlineNodes(c):
    var sh = PL.SHAPES[c.shape]
    if (not sh) or (c.type != "shape") or (not c.w) or (not c.h):
        return None
    var d = sh.d(c.w, c.h, c.radius, c)
    if (not d) or (not window.document):
        return None
    var parts = d.split("M").filter(Boolean).map(_cbz2w1_partM)
    var out = []
    def _cbz2w1_71d(part):
        var el = document.createElementNS("http://www.w3.org/2000/svg", "path")
        el.setAttribute("d", part)
        var total = 0
        try:
            total = el.getTotalLength()
        except Exception as err:
            total = 0
        if not (total > 0):
            return
        var n = Math.max(24, Math.min(400, Math.ceil(total / 3)))
        var pn = []
        cfor var k = 0; k < n; k += 1:
            var pt = el.getPointAtLength((total * k) / n)
            var x = pt.x / c.w
            var y = pt.y / c.h
            pn.push([x, y, x, y])
        out.push(pn)
    parts.forEach(_cbz2w1_71d)
    return out if out.length else None
def turnArea(segs):
    a = 0
    def _cbz2w1_73(g):
        a += (g[0][0] * g[3][1]) - (g[3][0] * g[0][1])
    segs.forEach(_cbz2w1_73)
    return a / 2
def flip(segs):
    def _cbz2w1_74(g):
        return [g[3], g[2], g[1], g[0]]
    return segs.slice().reverse().map(_cbz2w1_74)
# Combine: every outline becomes a piece of one path (like Inkscape's Path > Combine). Nothing is cut where they cross; the result has the look of the top shape.
# All pieces run the same way round, so where they overlap the fill stays filled and the outlines all stay.
def combine(els):
    loops = []
    cfor var i = 0; i < els.length; i += 1:
        var ls = exactLoops(els[i])
        if not ls:
            return None
        def _cbz2w1_75(l):
            loops.push(flip(l) if (turnArea(l) < 0) else l)
        ls.forEach(_cbz2w1_75)
    if loops.length < 2:
        return None
    ne = clone(els[els.length - 1])
    ne.id = PL.uid()
    write(ne, loops)
    ne.nz = True
    return ne
# Divide: every region that the shapes make together becomes its own shape (the pieces where shapes overlap, and the parts of each that stick out)
def divide(els):
    ops = els.map(loopsOf)
    def _cbz2w1_76(o):
        return not o
    if ops.some(_cbz2w1_76):
        return None
    def _cbz2w1_77(segs):
        def _cbz2w1_78(lp):
            return sample(lp)
        return {"segs": segs, "pts": segs.map(_cbz2w1_78)} if segs.length else None
    cells = []
    made = _cbz2w1_77
    def _cbz2w1_79(B, bi):
        next = []
        def _cbz2w1_80(c):
            I = made(run("intersect", [c.pts, B]))
            D = made(run("subtract", [c.pts, B]))
            if I:
                next.push({"segs": I.segs, "pts": I.pts, "el": els[bi]})
            if D:
                next.push({"segs": D.segs, "pts": D.pts, "el": c.el})
        cells.forEach(_cbz2w1_80)
        R = made(run("subtract", [B].concat(ops.slice(0, bi))))
        if R:
            next.push({"segs": R.segs, "pts": R.pts, "el": els[bi]})
        cells = next
    ops.forEach(_cbz2w1_79)
    def _cbz2w1_81(c):
        ne = clone(c.el)
        ne.id = PL.uid()
        if strokeOnly(c.el):
            ne.fill = ne.stroke
            ne.sw = 0
            del ne.dash
        del ne.nz
        write(ne, c.segs)
        return ne
    return cells.map(_cbz2w1_81)
def _cbz2w1_82(e):
    # the stroke of a line or outline becomes a filled shape
    if (not ((e.sw > 0) and e.stroke)) or (not window.PallyOffset):
        return None
    loops = strokeLoops(e)
    if not loops:
        return None
    loops = loops.map(curves)
    ne = clone(e)
    ne.id = PL.uid()
    ne.fill = e.stroke
    ne.sw = 0
    del ne.dash
    write(ne, loops)
    return ne
def _cbz2w1_83(op, els):
    if not window.PallyOffset:
        return None
    if op == "combine":
        return combine(els)
    if op == "divide":
        return divide(els)
    if op == "minusback":
        els = [els[els.length - 1]].concat(els.slice(0, -1))
        op = "subtract"
    ops = els.map(loopsOf)
    def _cbz2w1_84(o):
        return not o
    if ops.some(_cbz2w1_84):
        return None
    loops = run(op, ops)
    if not loops.length:
        return {"empty": True}
    ne = clone(els[0])
    ne.id = PL.uid()
    if strokeOnly(els[0]):
        ne.fill = ne.stroke
        ne.sw = 0
        del ne.dash
    write(ne, loops)
    return ne
window.PallyBool = {"combine": combine, "divide": divide, "run": run, "loopsOf": loopsOf, "strokeOnly": strokeOnly, "nodes": nodes, "_stroke": {"lines": strokeLines, "touches": touchesItself, "union": strokeUnion}, "outline": _cbz2w1_82, "apply": _cbz2w1_83}
