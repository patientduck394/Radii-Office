# radix: js wrap
# Pally Offset path: Inset (shrink) and Outset (grow) any shape by a distance. The geometry is written for Pally (no outside library): the outline is cut
# into short straight pieces, every piece is moved sideways, corners are joined with arcs or points, the curve that crosses itself is cut at every crossing
# and only the pieces that really are the right distance from the original are kept. The result is a normal path you can keep editing with the Node editor. Unlicense.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not X)) or (not PL):
    return
def pg():
    d = P.doc()
    return d.pages[d.cur]
def clone(o):
    return JSON.parse(JSON.stringify(o))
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
# the outline as page points, curves cut into short straight pieces
def pageNodes(e):
    F = frame(e)
    def _cblm0i_1(n):
        p = l2p(F, (n[0] * e.w) - (e.w / 2), (n[1] * e.h) - (e.h / 2))
        o = v2p(F, n[2] * e.w, n[3] * e.h)
        i = v2p(F, n[4] * e.w, n[5] * e.h) if (n.length > 4) else o
        return {"x": p[0], "y": p[1], "ox": o[0], "oy": o[1], "ix": i[0], "iy": i[1]}
    return e.pn.map(_cblm0i_1)
def flatten(e, fine):
    N = pageNodes(e)
    closed = not e.open
    out = []
    n = N.length
    sc = n if closed else (n - 1)
    cfor var s = 0; s < sc; s += 1:
        var a = N[s]
        var b = N[(s + 1) % n]
        if out.length == 0:
            out.push([a.x, a.y])
        if (((not a.ox) and (not a.oy)) and (not b.ix)) and (not b.iy):
            out.push([b.x, b.y])
            continue
        var ch = (Math.hypot(b.x - a.x, b.y - a.y) + Math.hypot(a.ox, a.oy)) + Math.hypot(b.ix, b.iy)
        var steps = Math.max(8, Math.min(600 if fine else 96, Math.ceil(ch / (fine or 5))))
        cfor var t = 1; t <= steps; t += 1:
            var u = t / steps
            var v = 1 - u
            out.push([(((((v * v) * v) * a.x) + ((((3 * v) * v) * u) * (a.x + a.ox))) + ((((3 * v) * u) * u) * (b.x - b.ix))) + (((u * u) * u) * b.x), (((((v * v) * v) * a.y) + ((((3 * v) * v) * u) * (a.y + a.oy))) + ((((3 * v) * u) * u) * (b.y - b.iy))) + (((u * u) * u) * b.y)])
    if closed and (out.length > 1):
        var f = out[0]
        var l = out[out.length - 1]
        if Math.hypot(f[0] - l[0], f[1] - l[1]) < 1e-6:
            out.pop()
    return {"pts": out, "closed": closed}
# ---- the geometry ----
ARC = 0.05
def areaOf(p):
    a = 0
    n = p.length
    cfor var i = 0; i < n; i += 1:
        var q = p[(i + 1) % n]
        a += (p[i][0] * q[1]) - (q[0] * p[i][1])
    return a / 2
def clean(p, closed):
    o = []
    def _cblm0i_2(q):
        var l = o[o.length - 1]
        if (not l) or (Math.hypot(q[0] - l[0], q[1] - l[1]) > 1e-6):
            o.push(q)
    p.forEach(_cblm0i_2)
    if closed and (o.length > 1):
        var f = o[0]
        var l = o[o.length - 1]
        if Math.hypot(f[0] - l[0], f[1] - l[1]) <= 1e-6:
            o.pop()
    return o
def segDist(px, py, ax, ay, bx, by):
    dx = bx - ax
    dy = by - ay
    l2 = (dx * dx) + (dy * dy)
    t = Math.max(0, Math.min(1, (((px - ax) * dx) + ((py - ay) * dy)) / l2)) if l2 else 0
    return Math.hypot(px - (ax + (dx * t)), py - (ay + (dy * t)))
def distTo(p, closed, x, y):
    n = p.length
    best = 1e18
    last = n if closed else (n - 1)
    cfor var i = 0; i < last; i += 1:
        var q = p[(i + 1) % n]
        var d = segDist(x, y, p[i][0], p[i][1], q[0], q[1])
        if d < best:
            best = d
    return best
# the moved outline, with joins; t > 0 outward, t < 0 inward; p must have a positive area (or be a doubled open line)
def rawOffset(p, t, join, open):
    n = p.length
    out = []
    r = Math.abs(t)
    sgn = 1 if (t >= 0) else (-1)
    step = Math.min(2 * Math.acos(Math.max(0, 1 - (ARC / Math.max(r, ARC * 2)))), 7 / Math.max(r, 1))
    def _cblm0i_3(a, b):
        dx = b[0] - a[0]
        dy = b[1] - a[1]
        l = Math.hypot(dx, dy) or 1
        return [dy / l, (-dx) / l, dx / l, dy / l]
    nor = _cblm0i_3
    cfor var i = 0; i < n; i += 1:
        var p0 = p[((i - 1) + n) % n]
        var p1 = p[i]
        var p2 = p[(i + 1) % n]
        var A = nor(p0, p1)
        var B = nor(p1, p2)
        var cross = (A[2] * B[3]) - (A[3] * B[2])
        var dot = (A[0] * B[0]) + (A[1] * B[1])
        var a = [p1[0] + (A[0] * t), p1[1] + (A[1] * t)]
        var b = [p1[0] + (B[0] * t), p1[1] + (B[1] * t)]
        var turnaround = (open and (Math.abs(cross) < 1e-9)) and (dot < 0)
        var gap = turnaround or ((cross > 1e-12) if (sgn > 0) else (cross < (-1e-12)))
        out.push(a)
        if gap and (Math.hypot(a[0] - b[0], a[1] - b[1]) > 1e-9):
            if (join == "round") or turnaround:
                var a1 = Math.atan2(A[1] * t, A[0] * t)
                var a2 = Math.atan2(B[1] * t, B[0] * t)
                var dl = a2 - a1
                while dl > Math.PI:
                    dl -= 2 * Math.PI
                while dl < (-Math.PI):
                    dl += 2 * Math.PI
                if turnaround:
                    dl = Math.PI if (sgn > 0) else (-Math.PI)
                var k = Math.max(1, Math.ceil(Math.abs(dl) / step))
                cfor var j = 1; j < k; j += 1:
                    var an = a1 + ((dl * j) / k)
                    out.push([p1[0] + (Math.cos(an) * r), p1[1] + (Math.sin(an) * r)])
            elif join == "miter":
                var den = 1 + dot
                if den > 1e-9:
                    var mx = ((A[0] + B[0]) / den) * t
                    var my = ((A[1] + B[1]) / den) * t
                    if Math.hypot(mx, my) <= (4 * r):
                        out.push([p1[0] + mx, p1[1] + my])
        if Math.hypot(a[0] - b[0], a[1] - b[1]) > 1e-9:
            out.push(b)
    return clean(out, True)
def segInter(a, b, c, d):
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
    if (((t < (-1e-9)) or (t > (1 + 1e-9))) or (u < (-1e-9))) or (u > (1 + 1e-9)):
        return None
    return [t, u]
# cut the moved outline wherever it crosses itself, keep the pieces that are the right distance from the original, join them into loops
def cleanOffset(raw, orig, origClosed, t):
    def _cblm0i_4(q):
        H = 0.004
        cx = Math.floor(q[0] / H)
        cy = Math.floor(q[1] / H)
        cfor var gx = -1; gx <= 1; gx += 1:
            cfor var gy = -1; gy <= 1; gy += 1:
                var list = keyOf[((cx + gx) + ",") + (cy + gy)]
                if list:
                    cfor var li = 0; li < list.length; li += 1:
                        var pp = pts[list[li]]
                        if (Math.abs(pp[0] - q[0]) < 0.002) and (Math.abs(pp[1] - q[1]) < 0.002):
                            return list[li]
        var id = pts.length
        pts.push([q[0], q[1]])
        js(r"""(keyOf[cx + ',' + cy] = keyOf[cx + ',' + cy] || []).push(id);""")
        return id
    m = raw.length
    pts = []
    splits = []
    keyOf = {}
    ident = _cblm0i_4
    vid = raw.map(ident)
    cfor var i = 0; i < m; i += 1:
        splits.push([])
    def _cblm0i_5(q, i):
        q2 = raw[(i + 1) % m]
        return [Math.min(q[0], q2[0]), Math.min(q[1], q2[1]), Math.max(q[0], q2[0]), Math.max(q[1], q2[1])]
    bb = raw.map(_cblm0i_5)
    cfor var i2 = 0; i2 < m; i2 += 1:
        cfor var j = i2 + 2; j < m; j += 1:
            if (i2 == 0) and (j == (m - 1)):
                continue
            var A = bb[i2]
            var B = bb[j]
            if (((A[2] < B[0]) or (B[2] < A[0])) or (A[3] < B[1])) or (B[3] < A[1]):
                continue
            var hit = segInter(raw[i2], raw[(i2 + 1) % m], raw[j], raw[(j + 1) % m])
            if not hit:
                continue
            var pt = [raw[i2][0] + ((raw[(i2 + 1) % m][0] - raw[i2][0]) * hit[0]), raw[i2][1] + ((raw[(i2 + 1) % m][1] - raw[i2][1]) * hit[0])]
            var id = ident(pt)
            splits[i2].push([hit[0], id])
            splits[j].push([hit[1], id])
    segs = []
    tol = (ARC * 1.5) + 1e-3
    r = Math.abs(t)
    cfor var e = 0; e < m; e += 1:
        def _cblm0i_6(x, y):
            return x[0] - y[0]
        var seq = [[0, vid[e]]].concat(splits[e].sort(_cblm0i_6)).concat([[1, vid[(e + 1) % m]]])
        cfor var k = 0; (k + 1) < seq.length; k += 1:
            var a = seq[k][1]
            var b = seq[k + 1][1]
            if a == b:
                continue
            var mx = (pts[a][0] + pts[b][0]) / 2
            var my = (pts[a][1] + pts[b][1]) / 2
            if distTo(orig, origClosed, mx, my) >= (r - tol):
                segs.push({"a": a, "b": b, "used": False})
    from_ = {}
    def _cblm0i_7(s, i):
        js(r"""(from_[s.a] = from_[s.a] || []).push(i);""")
    segs.forEach(_cblm0i_7)
    loops = []
    near = 0.5
    def _cblm0i_8(id, ptc):
        def _cblm0i_9(i):
            return segs[i]
        def _cblm0i_10(q):
            return not q.used
        c = (from_[id] or []).map(_cblm0i_9).filter(_cblm0i_10)
        if c.length:
            return c
        best = None
        bd = near
        def _cblm0i_11(q):
            if q.used:
                return
            d = Math.hypot(pts[q.a][0] - ptc[0], pts[q.a][1] - ptc[1])
            if d < bd:
                bd = d
                best = q
        segs.forEach(_cblm0i_11)
        return [best] if best else []
    nextFrom = _cblm0i_8
    def _cblm0i_12(s0):
        if s0.used:
            return
        chain = []
        cur = s0
        guard = 0
        closedOk = False
        js(r"""while (cur && !cur.used && guard++ < 100000) {
        cur.used = true; chain.push(cur.a); var end = pts[cur.b], st = pts[s0.a];
        if (cur.b === s0.a || (chain.length > 2 && Math.hypot(end[0] - st[0], end[1] - st[1]) < near)) { closedOk = true; break; }
        var nx = nextFrom(cur.b, end);
        if (nx.length > 1) { var ix = pts[cur.b][0] - pts[cur.a][0], iy = pts[cur.b][1] - pts[cur.a][1], bestC = -1e18, pick = nx[0]; nx.forEach(function (q) { var ox = pts[q.b][0] - pts[q.a][0], oy = pts[q.b][1] - pts[q.a][1], c = (ix * oy - iy * ox) / ((Math.hypot(ix, iy) * Math.hypot(ox, oy)) || 1); if (c > bestC) { bestC = c; pick = q; } }); cur = pick; } else cur = nx[0];
      }""")
        declare end, st, nx, ix, iy, bestC, pick
        if closedOk and (chain.length >= 3):
            def _cblm0i_13(id):
                return pts[id]
            loops.push(chain.map(_cblm0i_13))
    segs.forEach(_cblm0i_12)
    return loops
def simplify(p, tol):
    n = p.length
    if n < 8:
        return p
    keep = new Array(n).fill(False)
    keep[0] = True
    keep[n - 1] = True
    var st = [[0, n - 1]]
    while st.length:
        var s = st.pop()
        var a = s[0]
        var b = s[1]
        var mx = 0
        var mi = -1
        cfor var i = a + 1; i < b; i += 1:
            var d = segDist(p[i][0], p[i][1], p[a][0], p[a][1], p[b][0], p[b][1])
            if d > mx:
                mx = d
                mi = i
        if (mi >= 0) and (mx > tol):
            keep[mi] = True
            st.push([a, mi], [mi, b])
    def _cblm0i_14(q, i):
        return keep[i]
    return p.filter(_cblm0i_14)
# returns the closed polygons (page points) left after moving the outline by d (positive = outward)
def offsetPaths(e, d, join):
    f = flatten(e, 3)
    return offsetPoints(f.pts, f.closed, d, join, False)
# the same for a ready list of points; "all" keeps every loop, which the outline of a wide line needs (its holes)
def offsetPoints(list, closed, d, join, all):
    pts = clean(list, closed)
    if pts.length < 2:
        return []
    orig = pts
    var work
    if closed:
        if pts.length < 3:
            return []
        work = pts.slice().reverse() if (areaOf(pts) < 0) else pts.slice()
    else:
        if d < 0:
            return []
        var back = pts.slice(1, -1).reverse()
        work = pts.concat(back)
    raw = rawOffset(work, d, join, not closed)
    if raw.length < 3:
        return []
    def _cblm0i_15(l):
        return simplify(l.concat([l[0]]), 0.02).slice(0, -1)
    def _cblm0i_16(l):
        return l.length >= 3
    loops = cleanOffset(raw, orig, closed, d).map(_cblm0i_15).filter(_cblm0i_16)
    sgn = 1 if closed else 0
    def _cblm0i_17(l):
        a = areaOf(l)
        return (Math.abs(a) > 1) and (((not closed) or (a > 0)) or (d > 0))
    loops = loops.filter(_cblm0i_17)
    def _cblm0i_18(a, b):
        return Math.abs(areaOf(b)) - Math.abs(areaOf(a))
    loops.sort(_cblm0i_18)
    if ((d > 0) and (loops.length > 1)) and (not all):
        loops = [loops[0]]
    def _cblm0i_19(l):
        def _cblm0i_20(q):
            return {"X": q[0], "Y": q[1]}
        return l.map(_cblm0i_20)
    return loops.map(_cblm0i_19)
def writePath(e, poly):
    def _cblm0i_21(p):
        return [p.X, p.Y]
    pts = poly.map(_cblm0i_21)
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def _cblm0i_22(p):
        x1 = Math.min(x1, p[0])
        y1 = Math.min(y1, p[1])
        x2 = Math.max(x2, p[0])
        y2 = Math.max(y2, p[1])
    pts.forEach(_cblm0i_22)
    w = Math.max(1, x2 - x1)
    h = Math.max(1, y2 - y1)
    def _cblm0i_23(p):
        return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]
    e.pn = PallyBool.nodes(pts, x1, y1, w, h) if window.PallyBool else pts.map(_cblm0i_23)
    e.x = x1
    e.y = y1
    e.w = w
    e.h = h
    e.rot = 0
    e.flipX = False
    e.flipY = False
    e.open = False
    e.shape = "path"
def apply(d, join, keep):
    def _cblm0i_24(e):
        return (ids.indexOf(e.id) >= 0) and (e.type == "shape")
    ids = P.sel()
    list = pg().els.filter(_cblm0i_24)
    if not list.length:
        X.toast("Select a shape first!")
        return
    def _cblm0i_25():
        made = []
        failed = 0
        empty = 0
        p = pg()
        def _cblm0i_26(orig):
            var e = clone(orig) if keep else orig
            if keep:
                e.id = PL.uid()
            if (not window.PallyNode) or (not PallyNode.toPath(e)):
                failed += 1
                return
            polys = offsetPaths(e, d, join)
            if not polys.length:
                empty += 1
                return
            writePath(e, polys[0])
            if keep:
                p.els.splice(p.els.indexOf(orig) + 1, 0, e)
            made.push(e.id)
            cfor var i = 1; i < polys.length; i += 1:
                var c = clone(e)
                c.id = PL.uid()
                writePath(c, polys[i])
                p.els.splice(p.els.indexOf(e) + 1, 0, c)
                made.push(c.id)
        list.forEach(_cblm0i_26)
        if not made.length:
            X.toast("Nothing is left. The distance is too big for this shape!" if empty else "That shape cannot be changed this way yet!")
            return
        P.drawPage()
        P.commit()
        P.select(made)
        P.render and P.render()
        X.toast((("Outset" if (d > 0) else "Inset") + " done!") + (" Some shapes were skipped." if failed else ""))
    def _cblm0i_27(err):
        X.toast(err.message or "That did not work!")
    return Promise.resolve().then(_cblm0i_25).catch(_cblm0i_27)
KEY = "pally_offset"
st = {"d": 20, "join": "round", "keep": False}
try:
    Object.assign(st, JSON.parse(localStorage.getItem(KEY) or "{}"))
except Exception as e:
    pass
def panel(a):
    def _cblm0i_28(j):
        return ((((("<button type=\"button\" data-v=\"" + j[0]) + "\"") + (" class=\"on\"" if (st.join == j[0]) else "")) + ">") + j[1]) + "</button>"
    def _cblm0i_29(p):
        def _cblm0i_30():
            st.d = Math.max(0.5, (+p.querySelector("#ofd").value) or 20)
            st.keep = p.querySelector("#ofk").checked
            try:
                localStorage.setItem(KEY, JSON.stringify(st))
            except Exception as e:
                pass
        save = _cblm0i_30
        def _cblm0i_31(ev):
            b = ev.target.closest("button")
            if not b:
                return
            st.join = b.dataset.v
            def _cblm0i_32(x):
                x.classList.toggle("on", x == b)
            p.querySelectorAll("#ofj button").forEach(_cblm0i_32)
            save()
        p.querySelector("#ofj").onclick = _cblm0i_31
        def _cblm0i_33():
            save()
            apply(st.d, st.join, st.keep)
        p.querySelector("#ofo").onclick = _cblm0i_33
        def _cblm0i_34():
            save()
            apply(-st.d, st.join, st.keep)
        p.querySelector("#ofi").onclick = _cblm0i_34
    X.open(a, ((((((("<h5>Inset and outset</h5><p class=\"pro-none\" style=\"margin-top:0\">Moves the outline of the selected shape inward or outward!</p><label>Distance (px)<input type=\"number\" id=\"ofd\" min=\"0.5\" step=\"1\" value=\"" + st.d) + "\"></label>") + "<div class=\"pro-seg\" id=\"ofj\">") + [["round", "Round"], ["miter", "Sharp"], ["square", "Cut"]].map(_cblm0i_28).join("")) + "</div>") + "<label>Keep the original<input type=\"checkbox\" id=\"ofk\"") + (" checked" if st.keep else "")) + "></label><div class=\"pro-row\"><button class=\"pro-go\" id=\"ofo\">Outset (grow)</button><button class=\"pro-go\" id=\"ofi\">Inset (shrink)</button></div>", _cblm0i_29)
X.btn("auto", "Offset path", panel)
window.PallyOffset = {"apply": apply, "panel": panel, "_paths": offsetPaths, "_points": offsetPoints, "_flatten": flatten, "_nodes": pageNodes}
