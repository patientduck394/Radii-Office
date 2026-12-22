# radix: js wrap
# Pally Photo engine (Unlicense / CC0): non-destructive photo adjustments for ANY element (pictures, shapes, paths, chips). The element is drawn to a canvas first
# (vectors included), then this engine changes its pixels: exposure, contrast, highlights, shadows, whites, blacks, levels, curves, white balance, vibrance, saturation,
# hue, fade, clarity, sharpen, noise reduction, vignette and grain. Settings live in e.photo and are applied wherever the element is drawn (screen, PNG, PDF, bots).
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
PL.PHOTO_DEFAULT = {"ex": 0, "br": 0, "co": 0, "hi": 0, "sh": 0, "wh": 0, "bl": 0, "lb": 0, "lw": 255, "lg": 1, "temp": 0, "tint": 0, "vib": 0, "sat": 0, "hue": 0, "fade": 0, "clar": 0, "shp": 0, "nr": 0, "vig": 0, "vigs": 50, "grain": 0, "curves": None}
D = PL.PHOTO_DEFAULT
def _cbn8yd_1():
    return JSON.parse(JSON.stringify(D))
PL.photoNew = _cbn8yd_1
def _cbn8yd_2(p):
    if not p:
        return False
    forin k in D:
        if k == "curves":
            def _cbn8yd_3(c):
                return p.curves[c] and (not isIdentity(p.curves[c]))
            if p.curves and ["m", "r", "g", "b"].some(_cbn8yd_3):
                return True
            continue
        if (p[k] != None) and (p[k] != D[k]):
            return True
    return False
PL.photoActive = _cbn8yd_2
def isIdentity(pts):
    def _cbn8yd_4(q):
        return Math.abs(q[0] - q[1]) < 0.5
    return (not pts) or pts.every(_cbn8yd_4)
def _cbn8yd_5(v, a, b):
    return a if (v < a) else (b if (v > b) else v)
clamp = _cbn8yd_5
# a smooth curve through points (monotone cubic, so it never overshoots) -> 256 values 0..255
def _cbn8yd_6(pts):
    L = new Float32Array(256)
    var i
    if ((not pts) or (pts.length < 2)) or isIdentity(pts):
        cfor i = 0; i < 256; i += 1:
            L[i] = i
        return L
    def _cbn8yd_7(q):
        return [clamp(q[0], 0, 255), clamp(q[1], 0, 255)]
    def _cbn8yd_8(a, b):
        return a[0] - b[0]
    P = pts.map(_cbn8yd_7).sort(_cbn8yd_8)
    if P[0][0] > 0:
        P.unshift([0, P[0][1]])
    if P[P.length - 1][0] < 255:
        P.push([255, P[P.length - 1][1]])
    n = P.length
    dx = []
    dy = []
    m = []
    t = []
    cfor i = 0; i < (n - 1); i += 1:
        dx[i] = Math.max(1e-6, P[i + 1][0] - P[i][0])
        dy[i] = P[i + 1][1] - P[i][1]
        m[i] = dy[i] / dx[i]
    t[0] = m[0]
    t[n - 1] = m[n - 2]
    cfor i = 1; i < (n - 1); i += 1:
        t[i] = 0 if ((m[i - 1] * m[i]) <= 0) else ((m[i - 1] + m[i]) / 2)
    cfor i = 0; i < (n - 1); i += 1:
        if m[i] == 0:
            t[i] = 0
            t[i + 1] = 0
        else:
            var a = t[i] / m[i]
            var b = t[i + 1] / m[i]
            var s = (a * a) + (b * b)
            if s > 9:
                var k = 3 / Math.sqrt(s)
                t[i] = (k * a) * m[i]
                t[i + 1] = (k * b) * m[i]
    seg = 0
    cfor i = 0; i < 256; i += 1:
        while (seg < (n - 2)) and (i > P[seg + 1][0]):
            seg += 1
        var h = dx[seg]
        var u = (i - P[seg][0]) / h
        var u2 = u * u
        var u3 = u2 * u
        L[i] = clamp(((((((2 * u3) - (3 * u2)) + 1) * P[seg][1]) + ((((u3 - (2 * u2)) + u) * h) * t[seg])) + ((((-2) * u3) + (3 * u2)) * P[seg + 1][1])) + (((u3 - u2) * h) * t[seg + 1]), 0, 255)
    return L
PL.curveLut = _cbn8yd_6
# tones: levels, exposure, brightness, contrast, highlights, shadows, whites, blacks, fade, then the master curve and each color's own curve
def toneLuts(p):
    master = PL.curveLut(p.curves and p.curves.m)
    cr = PL.curveLut(p.curves and p.curves.r)
    cg = PL.curveLut(p.curves and p.curves.g)
    cb = PL.curveLut(p.curves and p.curves.b)
    R = new Uint8ClampedArray(256)
    G = new Uint8ClampedArray(256)
    B = new Uint8ClampedArray(256)
    lb = (p.lb or 0) / 255
    lw = Math.max(lb + 0.004, (255 if (p.lw == None) else p.lw) / 255)
    gam = Math.max(0.1, p.lg or 1)
    ex = Math.pow(2, p.ex or 0)
    brt = ((p.br or 0) / 100) * 0.35
    co = p.co or 0
    cf = (1 + ((co / 100) * 1.3)) if (co >= 0) else (1 + (co / 100))
    hi = (p.hi or 0) / 100
    sh = (p.sh or 0) / 100
    wh = (p.wh or 0) / 100
    bk = (p.bl or 0) / 100
    fade = (p.fade or 0) / 100
    cfor var i = 0; i < 256; i += 1:
        var t = clamp(((i / 255) - lb) / (lw - lb), 0, 1)
        if gam != 1:
            t = Math.pow(t, 1 / gam)
        t *= ex
        t += brt
        var tc = clamp(t, 0, 1)
        t += (((((sh * 0.35) * Math.pow(1 - tc, 2)) * Math.min(1, tc * 5)) + (((hi * 0.35) * Math.pow(tc, 2)) * Math.min(1, (1 - tc) * 5))) + ((bk * 0.16) * Math.pow(1 - tc, 6))) + ((wh * 0.16) * Math.pow(tc, 6))
        t = ((t - 0.5) * cf) + 0.5
        if fade:
            t = (t * (1 - (fade * 0.25))) + (fade * 0.12)
        var v = master[Math.round(clamp(t, 0, 1) * 255)]
        R[i] = cr[Math.round(v)]
        G[i] = cg[Math.round(v)]
        B[i] = cb[Math.round(v)]
    return [R, G, B]
# a fast blur (three box passes) on the color channels of RGBA data, alpha is left alone
def boxPass(src, dst, w, h, r, horiz):
    len = w if horiz else h
    lines = h if horiz else w
    step = 4 if horiz else (w * 4)
    lineStep = (w * 4) if horiz else 4
    div = (2 * r) + 1
    cfor var c = 0; c < 3; c += 1:
        cfor var l = 0; l < lines; l += 1:
            var base = (l * lineStep) + c
            var acc = 0
            var i
            cfor i = -r; i <= r; i += 1:
                acc += src[base + (clamp(i, 0, len - 1) * step)]
            cfor i = 0; i < len; i += 1:
                dst[base + (i * step)] = acc / div
                acc += src[base + (clamp((i + r) + 1, 0, len - 1) * step)] - src[base + (clamp(i - r, 0, len - 1) * step)]
def blurData(data, w, h, r):
    r = Math.max(1, Math.round(r))
    a = new Float32Array(data.length)
    b = new Float32Array(data.length)
    var i
    cfor i = 0; i < data.length; i += 1:
        a[i] = data[i]
    cfor var pass_ = 0; pass_ < 3; pass_ += 1:
        boxPass(a, b, w, h, r, True)
        boxPass(b, a, w, h, r, False)
    return a
def seeded(seed):
    js(r"""var t = seed >>> 0;""")
    declare t
    def _cbn8yd_9():
        t += 0x6D2B79F5
        js(r"""var r = Math.imul(t ^ t >>> 15, 1 | t);""")
        declare r
        js(r"""r ^= r + Math.imul(r ^ r >>> 7, 61 | r);""")
        js(r"""return ((r ^ r >>> 14) >>> 0) / 4294967296;""")
    return _cbn8yd_9
# the whole pipeline on a canvas (a new canvas comes back); q is how many canvas pixels are one page pixel
def _cbn8yd_10(src, p, q):
    if not PL.photoActive(p):
        return src
    q = q or 1
    w = src.width
    h = src.height
    out = document.createElement("canvas")
    out.width = w
    out.height = h
    ox = out.getContext("2d", {"willReadFrequently": True})
    sx = src.getContext("2d", {"willReadFrequently": True})
    img = sx.getImageData(0, 0, w, h)
    d = img.data
    n = w * h
    var i
    L = toneLuts(p)
    LR = L[0]
    LG = L[1]
    LB = L[2]
    tmp = (p.temp or 0) / 100
    tint = (p.tint or 0) / 100
    sat = 1 + ((p.sat or 0) / 100)
    vib = (p.vib or 0) / 100
    hueA = ((p.hue or 0) * Math.PI) / 180
    rK = 1 + (0.28 * tmp)
    bK = 1 - (0.28 * tmp)
    gK = 1 - (0.18 * tint)
    rt = 1 + (0.06 * tint)
    bt = 1 + (0.06 * tint)
    cosA = Math.cos(hueA)
    sinA = Math.sin(hueA)
    hm = None
    if hueA:
        hm = [(0.213 + (cosA * 0.787)) - (sinA * 0.213), (0.715 - (cosA * 0.715)) - (sinA * 0.715), (0.072 - (cosA * 0.072)) + (sinA * 0.928), (0.213 - (cosA * 0.213)) + (sinA * 0.143), (0.715 + (cosA * 0.285)) + (sinA * 0.140), (0.072 - (cosA * 0.072)) - (sinA * 0.283), (0.213 - (cosA * 0.213)) - (sinA * 0.787), (0.715 - (cosA * 0.715)) + (sinA * 0.715), (0.072 + (cosA * 0.928)) + (sinA * 0.072)]
    colorful = (((tmp or tint) or vib) or (sat != 1)) or hueA
    cfor i = 0; i < n; i += 1:
        var o = i * 4
        if d[o + 3] == 0:
            continue
        var r = LR[d[o]]
        var g = LG[d[o + 1]]
        var b = LB[d[o + 2]]
        if colorful:
            if tmp or tint:
                r *= rK * rt
                g *= gK
                b *= bK * bt
            var lum = ((0.299 * r) + (0.587 * g)) + (0.114 * b)
            var mx = Math.max(r, g, b)
            var mn = Math.min(r, g, b)
            var sp = ((mx - mn) / mx) if (mx > 0) else 0
            var sf = sat * (1 + (vib * (1 - sp)))
            if sf != 1:
                r = lum + ((r - lum) * sf)
                g = lum + ((g - lum) * sf)
                b = lum + ((b - lum) * sf)
            if hm:
                var r2 = ((hm[0] * r) + (hm[1] * g)) + (hm[2] * b)
                var g2 = ((hm[3] * r) + (hm[4] * g)) + (hm[5] * b)
                var b2 = ((hm[6] * r) + (hm[7] * g)) + (hm[8] * b)
                r = r2
                g = g2
                b = b2
        d[o] = r
        d[o + 1] = g
        d[o + 2] = b
    # detail: clarity (a big soft unsharp mask on the midtones), sharpen (a small one), noise reduction (blur that spares edges)
    clar = (p.clar or 0) / 100
    shp = (p.shp or 0) / 100
    nr = (p.nr or 0) / 100
    var bl
    if nr > 0:
        bl = blurData(d, w, h, Math.max(1, 1.6 * q))
        cfor i = 0; i < n; i += 1:
            var o2 = i * 4
            if d[o2 + 3] == 0:
                continue
            cfor var c = 0; c < 3; c += 1:
                var df = Math.abs(d[o2 + c] - bl[o2 + c])
                var wgt = nr * (1 - Math.min(1, df / 36))
                d[o2 + c] = d[o2 + c] + ((bl[o2 + c] - d[o2 + c]) * wgt)
    if clar:
        bl = blurData(d, w, h, Math.max(3, Math.min(w, h) / 60))
        cfor i = 0; i < n; i += 1:
            var o3 = i * 4
            if d[o3 + 3] == 0:
                continue
            var lm = (((0.299 * d[o3]) + (0.587 * d[o3 + 1])) + (0.114 * d[o3 + 2])) / 255
            var wt = (clar * 1.3) * (1 - (Math.abs((lm * 2) - 1) * 0.65))
            cfor var c2 = 0; c2 < 3; c2 += 1:
                d[o3 + c2] += (d[o3 + c2] - bl[o3 + c2]) * wt
    if shp:
        bl = blurData(d, w, h, Math.max(1, 1.1 * q))
        cfor i = 0; i < n; i += 1:
            var o4 = i * 4
            if d[o4 + 3] == 0:
                continue
            cfor var c3 = 0; c3 < 3; c3 += 1:
                d[o4 + c3] += ((d[o4 + c3] - bl[o4 + c3]) * shp) * 1.6
    # vignette and grain
    vig = (p.vig or 0) / 100
    grain = (p.grain or 0) / 100
    if vig or grain:
        var cx = w / 2
        var cy = h / 2
        var inner = 0.25 + (((50 if (p.vigs == None) else p.vigs) / 100) * 0.6)
        var rnd = seeded(20261213)
        var amp = grain * 46
        cfor var y = 0; y < h; y += 1:
            cfor var x = 0; x < w; x += 1:
                var oo = ((y * w) + x) * 4
                if d[oo + 3] == 0:
                    continue
                if vig:
                    var dx = (x - cx) / cx
                    var dy = (y - cy) / cy
                    var dist = Math.sqrt((dx * dx) + (dy * dy)) / 1.414
                    var v = clamp((dist - (inner * 0.55)) / (1.05 - (inner * 0.55)), 0, 1)
                    v = (v * v) * (3 - (2 * v))
                    if vig > 0:
                        var m = 1 - (vig * v)
                        d[oo] *= m
                        d[oo + 1] *= m
                        d[oo + 2] *= m
                    else:
                        var a = (-vig) * v
                        d[oo] += (255 - d[oo]) * a
                        d[oo + 1] += (255 - d[oo + 1]) * a
                        d[oo + 2] += (255 - d[oo + 2]) * a
                if grain:
                    var lm2 = ((d[oo] + d[oo + 1]) + d[oo + 2]) / 765
                    var nz = (((rnd() + rnd()) - 1) * amp) * (1 - (Math.abs((lm2 * 2) - 1) * 0.55))
                    d[oo] += nz
                    d[oo + 1] += nz
                    d[oo + 2] += nz
    ox.putImageData(img, 0, 0)
    return out
PL.photoProcess = _cbn8yd_10
# a ready-made look is a set of changes on top of the neutral settings
PL.PHOTO_LOOKS = [["Original", {}], ["Vivid", {"co": 14, "vib": 38, "sat": 10, "clar": 14}], ["Matte", {"fade": 55, "co": -6, "sat": -8, "sh": 18}], ["Warm film", {"temp": 26, "tint": 6, "fade": 24, "co": 8, "grain": 26, "vig": 18}], ["Cool cinema", {"temp": -24, "co": 18, "sh": 12, "hi": -16, "vib": 14, "vig": 26}], ["B&W punch", {"sat": -100, "co": 38, "clar": 26, "vig": 20}], ["Soft dream", {"br": 10, "co": -14, "fade": 30, "clar": -18, "vib": 18, "hi": -12}], ["HDR", {"hi": -52, "sh": 58, "clar": 45, "vib": 28, "co": 8}], ["Vintage", {"temp": 20, "sat": -22, "fade": 42, "grain": 36, "vig": 34, "co": -4}], ["Dramatic", {"co": 34, "hi": -30, "sh": -12, "bl": -26, "clar": 34, "vig": 40, "sat": -10}]]
def _cbn8yd_11(name):
    def _cbn8yd_12(l):
        return l[0] == name
    f = PL.PHOTO_LOOKS.filter(_cbn8yd_12)[0]
    return Object.assign(PL.photoNew(), f[1] if f else {})
PL.photoLook = _cbn8yd_11
# auto enhance: stretch the levels to where the picture really starts and ends, add a little life
def _cbn8yd_13(canvas):
    w = canvas.width
    h = canvas.height
    d = canvas.getContext("2d", {"willReadFrequently": True}).getImageData(0, 0, w, h).data
    hist = new Uint32Array(256)
    cnt = 0
    var i
    cfor i = 0; i < d.length; i += 4:
        if d[i + 3] < 128:
            continue
        hist[Math.round(((0.299 * d[i]) + (0.587 * d[i + 1])) + (0.114 * d[i + 2]))] += 1
        cnt += 1
    p = PL.photoNew()
    if not cnt:
        return p
    lo = 0
    hi = 255
    acc = 0
    cfor i = 0; i < 256; i += 1:
        acc += hist[i]
        if acc >= (cnt * 0.006):
            lo = i
            break
    acc = 0
    cfor i = 255; i >= 0; i -= 1:
        acc += hist[i]
        if acc >= (cnt * 0.006):
            hi = i
            break
    if (hi - lo) < 40:
        lo = 0
        hi = 255
    p.lb = lo
    p.lw = hi
    p.vib = 22
    p.clar = 10
    p.sh = 8
    mean = 0
    cfor i = 0; i < 256; i += 1:
        mean += i * hist[i]
    mean /= cnt
    mid = (mean - lo) / Math.max(1, hi - lo)
    if mid < 0.4:
        p.lg = 1.15
    elif mid > 0.62:
        p.lg = 0.9
    return p
PL.photoAuto = _cbn8yd_13
