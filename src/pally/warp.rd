# radix: js wrap
# Pally Warp (Unlicense): bend text, pictures and shapes with a net of control points. e.warp = { n, p, on }: n points a side, p = n*n pairs of
# offsets (dx, dy) as fractions of the width and height. The surface between the points is a smooth bicubic (Catmull-Rom) one, and the picture of the element is
# redrawn over it as small triangles. It runs on the plain picture of the element, before shadows and glows, so everything after it follows the new shape.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
def clamp(v, a, b):
    return Math.max(a, Math.min(b, v))
def cr(t, a, b, c, d):
    return 0.5 * ((((2 * b) + (((-a) + c) * t)) + ((((((2 * a) - (5 * b)) + (4 * c)) - d) * t) * t)) + (((((((-a) + (3 * b)) - (3 * c)) + d) * t) * t) * t))
def _cbt731_1(e):
    w = e and e.warp
    if ((((not w) or (w.on == False)) or (not w.p)) or (not w.n)) or (w.n < 2):
        return False
    if ((e.type != "text") and (e.type != "image")) and (e.type != "shape"):
        return False
    cfor var i = 0; i < w.p.length; i += 1:
        if Math.abs(w.p[i]) > 1e-4:
            return True
    return False
PL.warpOn = _cbt731_1
# how far a point at (u, v) (0 to 1 across the element) is moved, as [dx, dy] fractions of the width and height
def _cbt731_2(w, u, v):
    n = w.n
    p = w.p
    u = clamp(u, 0, 1)
    v = clamp(v, 0, 1)
    gx = u * (n - 1)
    gy = v * (n - 1)
    i = Math.min(n - 2, Math.floor(gx))
    j = Math.min(n - 2, Math.floor(gy))
    fx = gx - i
    fy = gy - j
    out = [0, 0]
    def at(ix, iy, k):
        ix = clamp(ix, 0, n - 1)
        iy = clamp(iy, 0, n - 1)
        return p[(((iy * n) + ix) * 2) + k]
    cfor var k = 0; k < 2; k += 1:
        var col = []
        cfor var r = -1; r <= 2; r += 1:
            col.push(cr(fx, at(i - 1, j + r, k), at(i, j + r, k), at(i + 1, j + r, k), at(i + 2, j + r, k)))
        out[k] = cr(fy, col[0], col[1], col[2], col[3])
    return out
PL.warpField = _cbt731_2
# the room the bent element needs outside its own box (pixels)
def _cbt731_3(e):
    if not PL.warpOn(e):
        return 0
    m = 0
    S = 20
    w = e.warp
    cfor var j = 0; j <= S; j += 1:
        cfor var i = 0; i <= S; i += 1:
            var u = i / S
            var v = j / S
            var d = PL.warpField(w, u, v)
            var x = (u + d[0]) * e.w
            var y = (v + d[1]) * e.h
            m = Math.max(m, -x, x - e.w, -y, y - e.h)
    return Math.ceil(m) + 4
PL.warpPad = _cbt731_3
def tri(ctx, img, W, H, s0, s1, s2, d0, d1, d2):
    D = ((s1[0] - s0[0]) * (s2[1] - s0[1])) - ((s2[0] - s0[0]) * (s1[1] - s0[1]))
    if Math.abs(D) < 1e-9:
        return
    a = (((d1[0] - d0[0]) * (s2[1] - s0[1])) - ((d2[0] - d0[0]) * (s1[1] - s0[1]))) / D
    c = (((s1[0] - s0[0]) * (d2[0] - d0[0])) - ((s2[0] - s0[0]) * (d1[0] - d0[0]))) / D
    b = (((d1[1] - d0[1]) * (s2[1] - s0[1])) - ((d2[1] - d0[1]) * (s1[1] - s0[1]))) / D
    d = (((s1[0] - s0[0]) * (d2[1] - d0[1])) - ((s2[0] - s0[0]) * (d1[1] - d0[1]))) / D
    e = (d0[0] - (a * s0[0])) - (c * s0[1])
    f = (d0[1] - (b * s0[0])) - (d * s0[1])
    cx = ((d0[0] + d1[0]) + d2[0]) / 3
    cy = ((d0[1] + d1[1]) + d2[1]) / 3
    def out(q):
        dx = q[0] - cx
        dy = q[1] - cy
        l = Math.hypot(dx, dy) or 1
        return [q[0] + ((dx / l) * 1.6), q[1] + ((dy / l) * 1.6)]
    # a little bigger, so neighbours overlap and no seams show
    o0 = out(d0)
    o1 = out(d1)
    o2 = out(d2)
    x0 = Math.max(0, Math.floor(Math.min(s0[0], s1[0], s2[0]) - 1))
    y0 = Math.max(0, Math.floor(Math.min(s0[1], s1[1], s2[1]) - 1))
    x1 = Math.min(W, Math.ceil(Math.max(s0[0], s1[0], s2[0]) + 1))
    y1 = Math.min(H, Math.ceil(Math.max(s0[1], s1[1], s2[1]) + 1))
    if (x1 <= x0) or (y1 <= y0):
        return
    ctx.save()
    ctx.beginPath()
    ctx.moveTo(o0[0], o0[1])
    ctx.lineTo(o1[0], o1[1])
    ctx.lineTo(o2[0], o2[1])
    ctx.closePath()
    ctx.clip()
    ctx.setTransform(a, b, c, d, e, f)
    ctx.drawImage(img, 0, 0)
    ctx.restore()
# B: the picture of the element on a canvas with p points of room on every side, drawn at q times its size. Returns the bent picture on a canvas of the same size.
def _cbt731_4(B, e, q, p):
    w = e.warp
    W = B.width
    H = B.height
    out = document.createElement("canvas")
    out.width = W
    out.height = H
    c = out.getContext("2d")
    c.imageSmoothingEnabled = True
    c.imageSmoothingQuality = "high"
    ex = p * q
    ey = p * q
    ew = Math.max(1, e.w * q)
    eh = Math.max(1, e.h * q)
    pu = ex / ew
    pv = ey / eh
    N = 24
    def axis(pp):
        a = [-pp]
        cfor var k = 0; k <= N; k += 1:
            a.push(k / N)
        a.push(1 + pp)
        return a
    us = axis(pu)
    vs = axis(pv)
    S = []
    D = []
    var i
    var j
    cfor j = 0; j < vs.length; j += 1:
        var rs = []
        var rd = []
        cfor i = 0; i < us.length; i += 1:
            var u = us[i]
            var v = vs[j]
            var sx = ex + (u * ew)
            var sy = ey + (v * eh)
            var d = PL.warpField(w, u, v)
            rs.push([sx, sy])
            rd.push([sx + (d[0] * ew), sy + (d[1] * eh)])
        S.push(rs)
        D.push(rd)
    cfor j = 0; j < (vs.length - 1); j += 1:
        cfor i = 0; i < (us.length - 1); i += 1:
            tri(c, B, W, H, S[j][i], S[j][i + 1], S[j + 1][i], D[j][i], D[j][i + 1], D[j + 1][i])
            tri(c, B, W, H, S[j][i + 1], S[j + 1][i + 1], S[j + 1][i], D[j][i + 1], D[j + 1][i + 1], D[j + 1][i])
    return out
PL.warpApply = _cbt731_4
# ready-made shapes for the net. a goes from -1 to 1; aspect = width / height
PL.WARPS = [["arc", "Arc"], ["arcup", "Arc (top edge)"], ["arclow", "Arc (bottom edge)"], ["bulge", "Bulge"], ["squeeze", "Squeeze"], ["wave", "Wave"], ["flag", "Flag"], ["fish", "Fisheye"], ["twist", "Twist"], ["keystone", "Perspective (top to bottom)"], ["keyside", "Perspective (side to side)"], ["skew", "Skew"]]
def pre(kind, a, u, v, asp):
    s = 1 - Math.pow((2 * u) - 1, 2)
    r2 = Math.pow((2 * u) - 1, 2) + Math.pow((2 * v) - 1, 2)
    switch kind:
        case "arc":
            return [0, ((-a) * 0.35) * s]
        case "arcup":
            return [0, (((-a) * 0.5) * s) * (1 - v)]
        case "arclow":
            return [0, ((a * 0.5) * s) * v]
        case "bulge":
            js(r"""{ var k = a * 0.8 * Math.max(0, 1 - r2); return [(u - 0.5) * k, (v - 0.5) * k]; }""")
            declare k
        case "squeeze":
            return [(((-(u - 0.5)) * a) * 0.7) * (1 - Math.pow((2 * v) - 1, 2)), 0]
        case "wave":
            return [0, (a * 0.18) * Math.sin((2 * Math.PI) * u)]
        case "flag":
            return [0, ((a * 0.2) * Math.sin((2 * Math.PI) * u)) * (0.25 + (0.75 * u))]
        case "fish":
            return [0, (((v - 0.5) * a) * 0.7) * s]
        case "twist":
            js(r"""{ var rr = Math.min(1, Math.hypot((u - 0.5) * asp, v - 0.5) * 2 / Math.max(1, asp)), th = a * 1.2 * (1 - rr), px = (u - 0.5) * asp, py = v - 0.5, nx = px * Math.cos(th) - py * Math.sin(th), ny = px * Math.sin(th) + py * Math.cos(th); return [nx / asp - (u - 0.5), ny - (v - 0.5)]; }""")
            declare rr, th, px, py, nx, ny
        case "keystone":
            return [(((-(u - 0.5)) * a) * 0.5) * (1 - v), 0]
        case "keyside":
            return [0, (((-(v - 0.5)) * a) * 0.5) * (1 - u)]
        case "skew":
            return [((v - 0.5) * a) * 0.5, 0]
    return [0, 0]
def _cbt731_5(kind, a, n, asp):
    p = []
    cfor var j = 0; j < n; j += 1:
        cfor var i = 0; i < n; i += 1:
            var d = pre(kind, a, i / (n - 1), j / (n - 1), asp or 1)
            p.push(Math.round(d[0] * 10000) / 10000, Math.round(d[1] * 10000) / 10000)
    return p
PL.warpPreset = _cbt731_5
# the same surface on a different number of points
def _cbt731_6(w, n):
    p = []
    cfor var j = 0; j < n; j += 1:
        cfor var i = 0; i < n; i += 1:
            var d = PL.warpField(w, i / (n - 1), j / (n - 1))
            p.push(Math.round(d[0] * 10000) / 10000, Math.round(d[1] * 10000) / 10000)
    return {"n": n, "p": p, "on": w.on != False}
PL.warpResample = _cbt731_6
