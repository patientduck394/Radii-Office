# radix: js strict wrap
# Pally Keydown to Chip: draws a Keydown style (a chip, orb, badge, label...) with the real Keydown engine, reads what the browser decided about it
# (backgrounds, gradients, borders, shadows, the shine pieces, the text) and rebuilds it as separate Pally pieces inside one Chip element. Unlicense.
PL = window.PL
if not PL:
    return
def fn_v(v):
    n = parseFloat(v)
    return n if isFinite(n) else 0
px = fn_v
def splitTop(str, sep):
    out = []
    d = 0
    cur = ""
    cfor var i = 0; i < str.length; i += 1:
        var c = str[i]
        if c == "(":
            d += 1
        elif c == ")":
            d -= 1
        if c == sep and d == 0:
            out.push(cur.trim())
            cur = ""
        else:
            cur += c
    if cur.trim():
        out.push(cur.trim())
    return out
ccv = None
ccx = None
ccache = {}
def rgba(c):
    c = String(c)
    m = regex(r"^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.%]+))?\s*\)$", "").exec(c)
    if m:
        var a = 1 if m[4] == None else (parseFloat(m[4]) / 100 if regex(r"%$", "").test(m[4]) else parseFloat(m[4]))
        return {"r": +m[1], "g": +m[2], "b": +m[3], "a": a}
    if c == "transparent":
        return {"r": 0, "g": 0, "b": 0, "a": 0}
    if ccache[c]:
        return ccache[c]
    # any other way of writing a color (color(srgb ...), oklch(...), names): let the browser convert it
    if not ccx:
        ccv = document.createElement("canvas")
        ccv.width = ccv.height = 1
        ccx = ccv.getContext("2d", {"willReadFrequently": True})
    ccx.clearRect(0, 0, 1, 1)
    ccx.fillStyle = "#000"
    ccx.fillStyle = c
    ccx.fillRect(0, 0, 1, 1)
    d = ccx.getImageData(0, 0, 1, 1).data
    a2 = d[3] / 255
    return (ccache[c] := {"r": d[0], "g": d[1], "b": d[2], "a": a2})
def hex2(n):
    return ("0" + Math.round(Math.max(0, Math.min(255, n))).toString(16)).slice(-2)
def hexOf(c):
    o = rgba(c)
    return "#" + hex2(o.r) + hex2(o.g) + hex2(o.b) if o else "#000000"
def alphaOf(c):
    o = rgba(c)
    return o.a if o else 1
def clear(c):
    o = rgba(c)
    return not o or o.a < 0.004
def css(c):
    o = rgba(c)
    if not o:
        return c
    return "#" + hex2(o.r) + hex2(o.g) + hex2(o.b) if o.a >= 0.999 else "rgba(" + Math.round(o.r) + "," + Math.round(o.g) + "," + Math.round(o.b) + "," + +o.a.toFixed(3) + ")"
COLOR_RE = regex(r"^([a-zA-Z-]+\([^)]*\)|#[0-9a-fA-F]{3,8}|[a-zA-Z]+)\s*(.*)$", "")
# ---- gradients ----
def stopsOf(parts, len):
    def map_p(p):
        m = COLOR_RE.exec(p.trim())
        if not m:
            return None
        pos = None
        def each_t(t, i):
            if i:
                return
            if regex(r"%$", "").test(t):
                pos = parseFloat(t) / 100
            elif regex(r"px$", "").test(t):
                pos = parseFloat(t) / (len or 1)
        (m[2] or "").split(regex(r"\s+", "")).filter(Boolean).forEach(each_t)
        if pos != None and not isFinite(pos):
            pos = None
        return [pos, css(m[1])]
    st = parts.map(map_p).filter(Boolean)
    if st.length < 2:
        return None
    if st[0][0] == None:
        st[0][0] = 0
    if st[st.length - 1][0] == None:
        st[st.length - 1][0] = 1
    cfor var i = 1; i < st.length; i += 1:
        if st[i][0] != None and st[i - 1][0] != None and st[i][0] < st[i - 1][0]:
            st[i][0] = st[i - 1][0]
    i0 = 0
    while i0 < st.length:
        if st[i0][0] == None:
            var j = i0
            while st[j][0] == None:
                j += 1
            var a = st[i0 - 1][0]
            var b = st[j][0]
            cfor var k = i0; k < j; k += 1:
                st[k][0] = a + (b - a) * (k - i0 + 1) / (j - i0 + 1)
            i0 = j
        i0 += 1
    # a see-through stop borrows the color of its neighbor, because the browser mixes colors with transparency differently on a canvas
    def each_s(s, i):
        if alphaOf(s[1]) < 0.004:
            var nb = None
            cfor var d = 1; d < st.length and not nb; d += 1:
                var a = st[i - d]
                var b = st[i + d]
                if a and alphaOf(a[1]) >= 0.004:
                    nb = a
                elif b and alphaOf(b[1]) >= 0.004:
                    nb = b
            if nb:
                var o = rgba(nb[1])
                s[1] = "rgba(" + Math.round(o.r) + "," + Math.round(o.g) + "," + Math.round(o.b) + ",0)"
    st.forEach(each_s)
    def map_s(s):
        return [+Math.max(0, Math.min(1, s[0])).toFixed(3), s[1]]
    return st.map(map_s)
def parseGradient(layer, w, h):
    m = regex(r"^(repeating-)?(linear|radial|conic)-gradient\((.*)\)$", "s").exec(layer.trim())
    if not m:
        return None
    kind = m[2]
    parts = splitTop(m[3], ",")
    if kind == "conic":
        def keep_p(p, i):
            return not (i == 0 and regex(r"^(from|at)\b", "").test(p))
        var cs = stopsOf(parts.filter(keep_p), 1)
        return {"solid": cs[0][1]} if cs else None
    if kind == "linear":
        var ang = 180
        var first = parts[0]
        if regex(r"^to\s", "").test(first):
            var d = first.replace(regex(r"^to\s+", ""), "")
            ang = {"top": 0, "right": 90, "bottom": 180, "left": 270, "top right": 45, "right top": 45, "bottom right": 135, "right bottom": 135, "bottom left": 225, "left bottom": 225, "top left": 315, "left top": 315}[d] or 180
            parts.shift()
        elif regex(r"^-?[\d.]+(deg|turn|rad|grad)$", "").test(first):
            var v = parseFloat(first)
            ang = v * 360 if regex(r"turn$", "").test(first) else (v * 180 / Math.PI if regex(r"rad$", "").test(first) else (v * 0.9 if regex(r"grad$", "").test(first) else v))
            parts.shift()
        var r = ang * Math.PI / 180
        var len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r))
        var st = stopsOf(parts, len)
        if not st:
            return None
        return {"a": Math.round((ang % 360 + 360) % 360), "c1": st[0][1], "c2": st[st.length - 1][1], "stops": st}
    # radial
    head = parts[0]
    shape = "ellipse"
    size = "farthest-corner"
    cx = w / 2
    cy = h / 2
    rx = None
    ry = None
    if regex(r"^(circle|ellipse|closest|farthest|at\b|[\d.]+(px|%))", "").test(head) and not COLOR_RE.test(head.replace(regex(r"^(circle|ellipse)", ""), "$1 ")) or regex(r"^(circle|ellipse|closest|farthest|at\b)", "").test(head):
        parts.shift()
        var atIdx = head.indexOf(" at ")
        var pre = head.slice(0, atIdx) if atIdx >= 0 else ("" if regex(r"^at\b", "").test(head) else head)
        var pos = head.slice(atIdx + 4) if atIdx >= 0 else (head.slice(3) if regex(r"^at\b", "").test(head) else "")
        if regex(r"circle", "").test(pre):
            shape = "circle"
        var kw = regex(r"(closest-side|closest-corner|farthest-side|farthest-corner)", "").exec(pre)
        if kw:
            size = kw[1]
        var lens = pre.match(regex(r"[\d.]+(px|%)", "g"))
        if lens:
            rx = parseFloat(lens[0]) / 100 * w if regex(r"%", "").test(lens[0]) else parseFloat(lens[0])
            ry = (parseFloat(lens[1]) / 100 * h if regex(r"%", "").test(lens[1]) else parseFloat(lens[1])) if lens[1] else (rx if shape == "circle" else rx)
            if not lens[1] and shape != "circle":
                ry = rx
        if pos.trim():
            var pt = splitTop(pos.trim(), " ").filter(Boolean)
            var nm = {"left": "0%", "center": "50%", "right": "100%", "top": "0%", "bottom": "100%"}
            var X = nm[pt[0]] or pt[0]
            var Y = nm[pt[1]] or pt[1] if pt[1] else "50%"
            if (pt[0] == "top" or pt[0] == "bottom") and pt[1]:
                Y = nm[pt[0]]
                X = nm[pt[1]] or pt[1]
            cx = dimOf(X, w)
            cy = dimOf(Y, h)
    if rx == None:
        var l = cx
        var rr = w - cx
        var t = cy
        var b = h - cy
        var cs2 = Math.min(l, rr)
        var cs3 = Math.min(t, b)
        var fs = Math.max(l, rr)
        var fs2 = Math.max(t, b)
        if size == "closest-side":
            rx = Math.min(cs2, cs3) if shape == "circle" else cs2
            ry = rx if shape == "circle" else cs3
        elif size == "farthest-side":
            rx = Math.max(fs, fs2) if shape == "circle" else fs
            ry = rx if shape == "circle" else fs2
        elif size == "closest-corner":
            if shape == "circle":
                rx = Math.hypot(cs2, cs3)
                ry = rx
            else:
                rx = cs2 * Math.SQRT2
                ry = cs3 * Math.SQRT2
        else:
            if shape == "circle":
                rx = Math.hypot(fs, fs2)
                ry = rx
            else:
                rx = fs * Math.SQRT2
                ry = fs2 * Math.SQRT2
    rx = Math.max(1, rx)
    ry = Math.max(1, ry or rx)
    st2 = stopsOf(parts, rx)
    if not st2:
        return None
    return {"kind": "radial", "a": 135, "c1": st2[0][1], "c2": st2[st2.length - 1][1], "stops": st2, "p0": [cx / w, cy / h], "p1": [(cx + rx) / w, cy / h], "rr": +(ry / rx).toFixed(4)}
# ---- shadows ----
def parseShadows(str):
    if not str or str == "none":
        return []
    out = []
    def each_s_2(s):
        inset = regex(r"\binset\b", "").test(s)
        s = s.replace(regex(r"\binset\b", ""), "").trim()
        cm = regex(r"([a-zA-Z-]+\([^)]*\)|#[0-9a-fA-F]{3,8})", "").exec(s)
        if not cm:
            return
        rest = s.replace(cm[1], "").trim().split(regex(r"\s+", "")).map(px)
        out.push({"inset": inset, "x": rest[0] or 0, "y": rest[1] or 0, "b": rest[2] or 0, "s": rest[3] or 0, "c": hexOf(cm[1]), "o": +alphaOf(cm[1]).toFixed(3)})
    splitTop(str, ",").forEach(each_s_2)
    return out
# repeating-linear-gradient(angle, a 0 4px, b 4px 8px) is one tile that repeats: turn it into a pattern fill
def repeatPattern(layer, w, h):
    m = regex(r"^repeating-linear-gradient\((.*)\)$", "s").exec(layer.trim())
    if not m:
        return None
    parts = splitTop(m[1], ",")
    ang = 180
    first = parts[0]
    if regex(r"^to\s", "").test(first):
        var d = first.replace(regex(r"^to\s+", ""), "")
        ang = {"top": 0, "right": 90, "bottom": 180, "left": 270, "top right": 45, "right top": 45, "bottom right": 135, "right bottom": 135, "bottom left": 225, "left bottom": 225, "top left": 315, "left top": 315}[d] or 180
        parts.shift()
    elif regex(r"^-?[\d.]+(deg|turn|rad|grad)$", "").test(first):
        var v = parseFloat(first)
        ang = v * 360 if regex(r"turn$", "").test(first) else (v * 180 / Math.PI if regex(r"rad$", "").test(first) else (v * 0.9 if regex(r"grad$", "").test(first) else v))
        parts.shift()
    r = ang * Math.PI / 180
    len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r)) or 1
    st = []
    def each_p(p):
        cm = COLOR_RE.exec(p.trim())
        if not cm:
            return
        rest = (cm[2] or "").split(regex(r"\s+", "")).filter(Boolean)
        col = css(cm[1])
        if not rest.length:
            st.push([None, col])
        else:
            def each_t_2(t):
                st.push([parseFloat(t) / 100 * len if regex(r"%$", "").test(t) else px(t), col])
            rest.slice(0, 2).forEach(each_t_2)
    parts.forEach(each_p)
    if st.length < 2:
        return None
    if st[0][0] == None:
        st[0][0] = 0
    def keep_s(s):
        return s[0] != None
    lastKnown = st.filter(keep_s).pop()
    if st[st.length - 1][0] == None:
        st[st.length - 1][0] = lastKnown[0]
    cfor var i = 0; i < st.length; i += 1:
        if st[i][0] == None:
            var j = i
            while st[j][0] == None:
                j += 1
            cfor var q = i; q < j; q += 1:
                st[q][0] = st[i - 1][0] + (st[j][0] - st[i - 1][0]) * (q - i + 1) / (j - i + 1)
            i = j
    period = st[st.length - 1][0] - st[0][0]
    if not period > 0.5:
        return None
    def map_s_2(s):
        return [+Math.max(0, Math.min(1, (s[0] - st[0][0]) / period)).toFixed(4), s[1]]
    stops = st.map(map_s_2)
    dx = Math.sin(r)
    dy = -Math.cos(r)
    cd = w / 2 * dx + h / 2 * dy
    ox = ((cd - len / 2 + st[0][0]) % period + period) % period
    return {"kind": "pattern", "tw": +period.toFixed(3), "th": +Math.max(period, 4).toFixed(3), "ox": +ox.toFixed(3), "oy": 0, "rot": +(ang - 90).toFixed(2), "tile": [{"a": 90, "c1": stops[0][1], "c2": stops[stops.length - 1][1], "stops": stops}]}
# ---- the pieces of one styled element ----
def fontName(stack):
    fam = String(stack or "").split(",")[0].replace(regex("[\"']", "g"), "").trim().toLowerCase()
    def keep_f(f):
        return f[0].toLowerCase() == fam or String(f[1]).toLowerCase().split(",")[0].replace(regex("[\"']", "g"), "").trim() == fam
    F = (PL.FONTS or []).filter(keep_f)[0]
    return F[0] if F else "Inter"
# ---- a background layer, one by one ----
# lengths with calc(100% - 10px) and friends
def calcOf(expr, full):
    s = expr.replace(regex(r"^calc\(", ""), "(").replace(regex(r"\s+", "g"), "")
    i = 0
    def num():
        m = regex(r"^-?[\d.]+(%|px|em|rem)?", "").exec(s.slice(i))
        if not m:
            return 0
        i += m[0].length
        v = parseFloat(m[0])
        return v / 100 * full if regex(r"%$", "").test(m[0]) else (v * 16 if regex(r"r?em$", "").test(m[0]) else v)
    def atom():
        if s[i] == "(":
            i += 1
            var v = sum()
            i += 1
            return v
        return num()
    def prod():
        v = atom()
        while s[i] == "*" or s[i] == "/":
            var op = s[(i++)]
            var b = atom()
            v = v * b if op == "*" else v / (b or 1)
        return v
    def sum():
        v = prod()
        while s[i] == "+" or s[i] == "-":
            var op = s[(i++)]
            var b = prod()
            v = v + b if op == "+" else v - b
        return v
    r = sum()
    return r if isFinite(r) else full
def dimOf(v, full):
    if not v or v == "auto":
        return full
    if regex(r"^calc\(", "").test(v):
        return calcOf(v, full)
    n = parseFloat(v) / 100 * full if regex(r"%$", "").test(v) else px(v)
    return n if isFinite(n) else full
def posTok(t, full, tile):
    K = {"left": "0%", "top": "0%", "center": "50%", "right": "100%", "bottom": "100%"}
    t = K[t] or t or "0%"
    if regex(r"^calc\(", "").test(t):
        return calcOf(t, full - tile)
    n = (full - tile) * parseFloat(t) / 100 if regex(r"%$", "").test(t) else px(t)
    return n if isFinite(n) else 0
def esc(s):
    return String(s).replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;").replace(regex(r'"', "g"), "&quot;")
# draw one background layer exactly as the browser does (repeats, conic, tiny pictures) into a picture the size of the box
def rasterLayer(layer, size, pos, rep, w, h):
    style = "width:" + w + "px;height:" + h + "px;background-image:" + layer + ";background-size:" + size + ";background-position:" + pos + ";background-repeat:" + rep + ";"
    svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + Math.ceil(w * 2) + "\" height=\"" + Math.ceil(h * 2) + "\" viewBox=\"0 0 " + w + " " + h + "\"><foreignObject width=\"100%\" height=\"100%\"><div xmlns=\"http://www.w3.org/1999/xhtml\" style=\"" + esc(style) + "\"></div></foreignObject></svg>"
    def fn_ok(ok):
        im = Image()
        def onload_2():
            try:
                var c = document.createElement("canvas")
                c.width = Math.ceil(w * 2)
                c.height = Math.ceil(h * 2)
                c.getContext("2d").drawImage(im, 0, 0)
                ok(c.toDataURL("image/png"))
            except Exception as e:
                ok(None)
        im.onload = onload_2
        def onerror_2():
            ok(None)
        im.onerror = onerror_2
        im.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
    return Promise(fn_ok)
def polyPiece(pts, color):
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def each_p_2(p):
        x1 = Math.min(x1, p[0])
        y1 = Math.min(y1, p[1])
        x2 = Math.max(x2, p[0])
        y2 = Math.max(y2, p[1])
    pts.forEach(each_p_2)
    w = Math.max(0.5, x2 - x1)
    h = Math.max(0.5, y2 - y1)
    def map_p_2(p):
        return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]
    return {"type": "shape", "shape": "path", "x": x1, "y": y1, "w": w, "h": h, "rot": 0, "opacity": 1, "fill": color, "stroke": None, "sw": 0, "open": False, "pn": pts.map(map_p_2)}
def shapePieces(cs, box, notes):
    out = []
    w = box.w
    h = box.h
    if w < 0.5 or h < 0.5:
        return {"fills": [], "out": out}
    def map_k(k):
        v = String(cs[k]).split(" ")[0]
        return parseFloat(v) / 100 * Math.min(w, h) if regex(r"%", "").test(v) else px(v)
    def map_r(r):
        return Math.min(r, maxR)
    rads = ["borderTopLeftRadius", "borderTopRightRadius", "borderBottomRightRadius", "borderBottomLeftRadius"].map(map_k)
    maxR = Math.min(w, h) / 2
    radArr = rads.map(map_r)
    def all_r(r):
        return Math.abs(r - radArr[0]) < 0.01
    sameR = radArr.every(all_r)
    radius = radArr[0] if sameR else radArr
    def keep_l(l):
        return l and l != "none"
    layers = splitTop(cs.backgroundImage or "none", ",").filter(keep_l)
    clipText = regex(r"text", "").test(cs.webkitBackgroundClip or cs.backgroundClip or "")
    sizes = splitTop(cs.backgroundSize or "auto", ",")
    poss = splitTop(cs.backgroundPosition or "0% 0%", ",")
    reps = splitTop(cs.backgroundRepeat or "repeat", ",")
    def map_k_2(k):
        return 0 if cs[k.replace("Width", "Style")] == "none" else px(cs[k])
    def map_k_3(k):
        return cs[k]
    def map_k_4(k):
        return cs[k]
    bw = ["borderTopWidth", "borderRightWidth", "borderBottomWidth", "borderLeftWidth"].map(map_k_2)
    bc = ["borderTopColor", "borderRightColor", "borderBottomColor", "borderLeftColor"].map(map_k_3)
    bst = ["borderTopStyle", "borderRightStyle", "borderBottomStyle", "borderLeftStyle"].map(map_k_4)
    def all_v(v):
        return Math.abs(v - bw[0]) < 0.01
    def all_c(c):
        return c == bc[0]
    uniform = bw[0] > 0 and bw.every(all_v) and bc.every(all_c) and not clear(bc[0])
    def keep_s_2(s):
        return not s.inset
    def keep_s_3(s):
        return s.inset
    shadows = parseShadows(cs.boxShadow)
    drops = shadows.filter(keep_s_2)
    inners = shadows.filter(keep_s_3)
    fills = []
    if not clear(cs.backgroundColor):
        fills.push({"solid": css(cs.backgroundColor)})
    def each_L(L, ri):
        i = layers.length - 1 - ri
        sz = splitTop(sizes[i % sizes.length] or "auto", " ").filter(Boolean)
        tw = w if sz[0] == "cover" or sz[0] == "contain" else dimOf(sz[0], w)
        th = h if sz[0] == "cover" or sz[0] == "contain" else dimOf(sz[1] or "auto", h)
        rep = (reps[i % reps.length] or "repeat").split(regex(r"\s+", ""))[0]
        ps = splitTop(poss[i % poss.length] or "0% 0%", " ").filter(Boolean)
        px0 = posTok(ps[0], w, tw)
        py0 = posTok(ps[1], h, th)
        tiled = (rep == "repeat" or rep == "space" or rep == "round") and (tw < w - 0.5 or th < h - 0.5) or rep == "repeat-x" and tw < w - 0.5 or rep == "repeat-y" and th < h - 0.5
        if regex(r"^repeating-linear-gradient\(", "").test(L):
            var rp = repeatPattern(L, tw, th)
            if rp:
                fills.push({"grad": rp, "name": "stripes", "rect": [px0, py0, tw, th]})
                return
        if tiled and rep == "repeat" and not regex(r"^repeating-|conic-gradient|url\(", "").test(L) and tw >= 2 and th >= 2:
            var tg = parseGradient(L, tw, th)
            if tg:
                fills.push({"grad": {"kind": "pattern", "tw": tw, "th": th, "ox": px0, "oy": py0, "rot": 0, "tile": [tg.solid if tg.solid else tg]}, "name": "pattern"})
                return
        heavy = regex(r"^repeating-", "").test(L) or regex(r"conic-gradient", "").test(L) or regex("url\\(\\s*[\"']?data:", "").test(L)
        if regex(r"url\(", "").test(L) and not regex("url\\(\\s*[\"']?data:", "").test(L):
            notes.push("a picture background")
            return
        if tiled or heavy:
            fills.push({"raster": {"layer": L, "size": sizes[i % sizes.length] or "auto", "pos": poss[i % poss.length] or "0% 0%", "rep": reps[i % reps.length] or "repeat"}})
            return
        if tw < 0.5 or th < 0.5:
            return
        g = parseGradient(L, tw, th)
        if g and g.solid:
            fills.push({"solid": g.solid, "rect": [px0, py0, tw, th]})
        elif g:
            fills.push({"grad": g, "rect": [px0, py0, tw, th]})
    layers.slice().reverse().forEach(each_L)
    if clipText:
        def keep_f_2(f):
            return f.grad
        def keep_f_3(f):
            return f.solid
        return {"fills": [], "textFill": (fills.filter(keep_f_2)[0] or {}).grad or (fills.filter(keep_f_3)[0] or {}).solid or None, "out": []}
    def fn_r(r):
        def map_v(v):
            return Math.max(0, v - inset)
        return r.map(map_v) if Array.isArray(r) else Math.max(0, r - inset)
    inset = bw[0] if uniform else 0
    bx = box.x + inset
    by = box.y + inset
    bwid = w - inset * 2
    bhei = h - inset * 2
    base = None
    shrink = fn_r
    def fn_fill(fill, rect, extra):
        full = not rect or Math.abs(rect[2] - w) < 0.6 and Math.abs(rect[3] - h) < 0.6 and Math.abs(rect[0]) < 0.6 and Math.abs(rect[1]) < 0.6
        p = Object.assign({"type": "shape", "shape": "rect", "x": bx if full else box.x + rect[0], "y": by if full else box.y + rect[1], "w": bwid if full else rect[2], "h": bhei if full else rect[3], "rot": 0, "opacity": 1, "radius": shrink(radius) if full else 0, "fill": fill, "stroke": None, "sw": 0}, extra or {})
        out.push(p)
        return p
    mk = fn_fill
    def each_f(f, i):
        var p
        if f.raster:
            p = {"type": "image", "src": None, "x": bx, "y": by, "w": bwid, "h": bhei, "rot": 0, "opacity": 1, "radius": shrink(radius), "zoom": 1, "ox": 0, "oy": 0, "name": "Pattern"}
            p._p = rasterLayer(f.raster.layer, f.raster.size, f.raster.pos, f.raster.rep, w, h)
            out.push(p)
        else:
            p = mk(f.grad or f.solid, f.rect, {"name": "Background" if i == 0 else "Background " + (i + 1) + (" (" + f.name + ")" if f.name else "")})
        if i == 0 and not f.rect:
            base = p
    fills.forEach(each_f)
    if not base:
        def keep_p_2(p):
            return p.type == "shape"
        base = out.filter(keep_p_2)[0] or None
    if not fills.length and (drops.length or uniform):
        base = mk(None)
    innerHole = w - bw[1] - bw[3] <= 0.6 and bw[1] + bw[3] > 0 or h - bw[0] - bw[2] <= 0.6 and bw[0] + bw[2] > 0
    def any_v(v):
        return v > 0
    def any_v_2(v):
        return v > 0
    if uniform and not innerHole and base and base.type == "shape":
        # the border is its OWN piece, drawn on top of the background. (If the stroke sat on the background shape, a chip's inner shadow, which lives on that same background in the CSS,
        # would be mixed up with the border. In CSS the border hugs the outside of the box and the inner shadow starts inside it.)
        def map_v_2(v):
            return Math.max(0, v - bh2)
        var bh2 = bw[0] / 2
        var ring = {"type": "shape", "shape": "rect", "name": "Border", "x": box.x + bh2, "y": box.y + bh2, "w": Math.max(0.5, w - bw[0]), "h": Math.max(0.5, h - bw[0]), "rot": 0, "opacity": 1, "radius": radius.map(map_v_2) if Array.isArray(radius) else Math.max(0, radius - bh2), "fill": None, "stroke": css(bc[0]), "sw": bw[0]}
        var ds = bst[0]
        if ds == "dashed" or ds == "dotted":
            ring.dash = ds
        out.push(ring)
    elif innerHole and bw.some(any_v):
        # the old "border triangle" trick: a box with no inside, so each colored side is a triangle or a slanted bar
        var sides = [[[0, 0], [w, 0], [w - bw[1], bw[0]], [bw[3], bw[0]]], [[w, 0], [w, h], [w - bw[1], h - bw[2]], [w - bw[1], bw[0]]], [[w, h], [0, h], [bw[3], h - bw[2]], [w - bw[1], h - bw[2]]], [[0, h], [0, 0], [bw[3], bw[0]], [bw[3], h - bw[2]]]]
        def each_pts(pts, k):
            if bw[k] > 0 and not clear(bc[k]):
                def map_q(q):
                    return [box.x + q[0], box.y + q[1]]
                var pc = polyPiece(pts.map(map_q), css(bc[k]))
                pc.name = ["Border top", "Border right", "Border bottom", "Border left"][k]
                out.push(pc)
        sides.forEach(each_pts)
    elif not uniform and bw.some(any_v_2):
        var sd2 = [[0, 0, w, bw[0], 0], [w - bw[1], 0, bw[1], h, 1], [0, h - bw[2], w, bw[2], 2], [0, 0, bw[3], h, 3]]
        def each_sd(sd):
            k = sd[4]
            if bw[k] > 0 and not clear(bc[k]):
                out.push({"type": "shape", "shape": "rect", "x": box.x + sd[0], "y": box.y + sd[1], "w": sd[2], "h": sd[3], "rot": 0, "opacity": 1, "radius": 0, "fill": css(bc[k]), "stroke": None, "sw": 0, "name": ["Border top", "Border right", "Border bottom", "Border left"][k]})
        sd2.forEach(each_sd)
    def keep_p_3(p):
        return p.type == "shape" and p.fill and p.shape == "rect"
    shapesOnly = out.filter(keep_p_3)
    if base and base.type == "shape" and drops.length:
        def map_s_3(s):
            return {"k": "drop", "on": True, "x": s.x, "y": s.y, "b": s.b, "s": Math.max(0, s.s), "c": s.c, "o": s.o}
        base.fxs = (base.fxs or []).concat(drops.map(map_s_3))
    def keep_p_4(p):
        return p.w >= bwid - 1 and p.h >= bhei - 1
    top = shapesOnly.filter(keep_p_4).pop() or base
    if top and top.type == "shape" and inners.length:
        def map_s_4(s):
            return {"k": "inner", "on": True, "x": s.x, "y": s.y, "b": s.b, "c": s.c, "o": s.o}
        top.fxs = (top.fxs or []).concat(inners.map(map_s_4))
    if cs.filter and cs.filter != "none":
        notes.push("a filter")
    if cs.backdropFilter and cs.backdropFilter != "none" or cs.webkitBackdropFilter and cs.webkitBackdropFilter != "none":
        notes.push("a blurred backdrop")
    return {"fills": fills, "out": out}
def wavePiece(x, y, w, color, thick):
    amp = Math.max(1.2, thick * 1.1)
    wl = Math.max(5, thick * 4)
    n = Math.max(4, Math.round(w / (wl / 4)))
    pts = []
    cfor var i = 0; i <= n; i += 1:
        pts.push([x + w * i / n, y + Math.sin(i / n * (w / wl) * Math.PI * 2) * amp])
    p = polyPiece(pts, None)
    p.open = True
    p.stroke = color
    p.sw = thick
    p.fill = None
    p.name = "Wavy line"
    return p
def textPiece(node, root, cs, extra):
    txt = node.nodeValue.replace(regex(r"\s+", "g"), " ").trim()
    if not txt:
        return None
    r = document.createRange()
    r.selectNodeContents(node)
    rc = r.getBoundingClientRect()
    rr = root.getBoundingClientRect()
    if rc.width < 0.5:
        return None
    up = regex(r"uppercase", "").test(cs.textTransform)
    size = px(cs.fontSize)
    fillC = cs.webkitTextFillColor
    color = css(fillC if fillC and not clear(fillC) else cs.color)
    wavy = regex(r"wavy", "").test(cs.textDecorationStyle or "")
    shadow = None
    ts = None
    if cs.textShadow and cs.textShadow != "none":
        var m = regex(r"([a-zA-Z-]+\([^)]*\))\s+(-?[\d.]+)px\s+(-?[\d.]+)px(?:\s+([\d.]+)px)?", "").exec(cs.textShadow)
        if m:
            shadow = {"x": +m[2], "y": +m[3], "b": +(m[4] or 0), "c": css(m[1])}
    room = Math.max(4, size * 0.6)
    p = {"type": "text", "text": txt.toUpperCase() if up else txt, "x": rc.left - rr.left - room / 2, "y": rc.top - rr.top, "w": rc.width + room, "h": rc.height, "rot": 0, "opacity": 1, "font": fontName(cs.fontFamily), "size": size, "bold": parseInt(cs.fontWeight, 10) >= 600 or cs.fontWeight == "bold", "italic": cs.fontStyle == "italic", "underline": not wavy and regex(r"underline", "").test(cs.textDecorationLine or cs.textDecoration or ""), "align": "center", "color": color, "ls": 0 if regex(r"normal", "").test(cs.letterSpacing) else px(cs.letterSpacing), "lh": 1.2, "upper": False}
    if shadow:
        p.shadow = shadow
    if extra and extra.fill:
        p.color = extra.fill
    if wavy and regex(r"underline", "").test(cs.textDecorationLine or ""):
        p.wave = {"color": css(cs.color if clear(cs.textDecorationColor) else cs.textDecorationColor), "thick": px(cs.textDecorationThickness) or Math.max(1.5, size / 14)}
    return p
def pseudoPieces(el, which, root, notes):
    cs = getComputedStyle(el, which)
    content = cs.content
    if not content or content == "none" or content == "normal" or cs.display == "none":
        return []
    rr = root.getBoundingClientRect()
    er = el.getBoundingClientRect()
    pos = cs.position
    bl = px(getComputedStyle(el).borderLeftWidth)
    bt = px(getComputedStyle(el).borderTopWidth)
    w = px(cs.width)
    h = px(cs.height)
    x = er.left - rr.left + bl + (px(cs.left) if pos == "absolute" or pos == "fixed" else 0)
    y = er.top - rr.top + bt + (px(cs.top) if pos == "absolute" or pos == "fixed" else 0)
    if pos == "absolute" and regex(r"auto", "").test(cs.left) and not regex(r"auto", "").test(cs.right):
        x = er.right - rr.left - px(cs.right) - w
    if pos == "absolute" and regex(r"auto", "").test(cs.top) and not regex(r"auto", "").test(cs.bottom):
        y = er.bottom - rr.top - px(cs.bottom) - h
    m = regex(r"matrix\(([^)]*)\)", "").exec(cs.transform or "")
    rot = 0
    sx = 1
    sy = 1
    tx = 0
    ty = 0
    if m:
        var v = m[1].split(",").map(parseFloat)
        sx = Math.hypot(v[0], v[1])
        sy = Math.hypot(v[2], v[3])
        rot = Math.atan2(v[1], v[0]) * 180 / Math.PI
        tx = v[4]
        ty = v[5]
    out = []
    box = {"x": x + tx - (sx - 1) * w / 2, "y": y + ty - (sy - 1) * h / 2, "w": w * sx, "h": h * sy}
    pieces = shapePieces(cs, box, notes).out if w > 0 and h > 0 else []
    def each_p_3(p):
        p.name = which + (" " + p.name if p.name else "")
        p.rot = rot
        p.opacity = px(cs.opacity) or (0 if cs.opacity == "0" else 1)
        if p.opacity == 0 and cs.opacity != "0":
            p.opacity = 1
        out.push(p)
    pieces.forEach(each_p_3)
    str = regex("^[\"'](.*)[\"']$", "").exec(content)
    if str and str[1].trim():
        var fake = document.createTextNode(str[1])
        out.push({"name": which + " text", "type": "text", "text": str[1], "x": box.x, "y": box.y, "w": Math.max(w, size0(cs) * str[1].length * 0.7), "h": Math.max(h, size0(cs) * 1.3), "rot": rot, "opacity": 1, "font": fontName(cs.fontFamily), "size": size0(cs), "bold": parseInt(cs.fontWeight, 10) >= 600, "italic": False, "underline": False, "align": "center", "color": css(cs.color), "ls": 0, "lh": 1.2, "upper": False})
    return out
    def size0(c):
        return px(c.fontSize) or 16
# ---- the whole chip ----
def visual(el, cs):
    def any_s(s):
        return cs["border" + s + "Style"] != "none" and px(cs["border" + s + "Width"]) > 0
    return not clear(cs.backgroundColor) or cs.backgroundImage and cs.backgroundImage != "none" or ["Top", "Right", "Bottom", "Left"].some(any_s) or cs.boxShadow and cs.boxShadow != "none"
def pickRoot(box):
    el = box.firstElementChild
    while el:
        var cs = getComputedStyle(el)
        if visual(el, cs) or getComputedStyle(el, "::before").content != "none" and getComputedStyle(el, "::before").content != "normal" or getComputedStyle(el, "::after").content != "none" and getComputedStyle(el, "::after").content != "normal":
            return el
        if not el.firstElementChild:
            return el
        el = el.firstElementChild
    return box.firstElementChild or box
# some catalog codes are only the opening marker (=+Y+=text); the engine needs the closing marker too, so try the likely endings
def kd_candidates(code, text):
    t = text or "Aa"
    i = code.indexOf("text")
    out = [code.replace(regex(r"text", "g"), t)]
    if i < 0:
        return out
    open = code.slice(0, i)
    tail = code.slice(i + 4)
    if not tail:
        out.push(open + t + open)
        out.push(open + t + open.split("").reverse().join(""))
        out.push(open + t + open.replace(regex(r"^[^A-Z+]*", ""), ""))
    def keep_x(x, n):
        return out.indexOf(x) == n
    return out.filter(keep_x)
PL.kdCandidates = kd_candidates
def kd_render(code, text, into):
    c = PL.kdCandidates(code, text)
    html = ""
    cfor var i = 0; i < c.length; i += 1:
        html = window.Keydown.render(c[i])
        if regex(r"<span[^>]*(class|style|data-kd-src)=", "").test(html):
            if into:
                into.innerHTML = html
            return {"html": html, "src": c[i]}
    if into:
        into.innerHTML = window.Keydown.render(c[0])
    return {"html": into.innerHTML if into else window.Keydown.render(c[0]), "src": c[0]}
PL.kdRender = kd_render
# the engine only brings the core styles; many families (Double Rule, Double Marker...) live in keydown.css, so load that sheet before drawing
cssP = None
def kdSheet():
    if cssP:
        return cssP
    KT = window.KDText
    base = KT.ENGINE.replace(regex(r"\/waterflow\/keydown-engine\.js.*$", ""), "") if KT and KT.ENGINE else ""
    def fn_ok_2(ok):
        l = document.createElement("link")
        l.rel = "stylesheet"
        l.href = base + "/keydown.css?v=20261222a"
        def onload_3():
            ok()
        l.onload = onload_3
        def onerror_3():
            ok()
        l.onerror = onerror_3
        document.head.appendChild(l)
        setTimeout(ok, 4000)
    cssP = Promise(fn_ok_2)
    return cssP
# The chip as the real CSS draws it: every element of the style is copied with the browser's own computed styles (and its ::before / ::after as real elements),
# text is made see-through (the chip's own text sits on top), and the result is turned into a picture. Nothing about the CSS is rewritten.
EXACT_M = 24
EXACT_S = 3
def inlineStyle(from_, to, pseudo):
    cs = getComputedStyle(from_, pseudo or None)
    var css = ""
    cfor var i = 0; i < cs.length; i += 1:
        var n = cs[i]
        css += n + ":" + cs.getPropertyValue(n) + ";"
    to.setAttribute("style", css)
def cloneExact(el):
    c = el.cloneNode(False)
    if c.nodeType != 1:
        return c
    inlineStyle(el, c)
    def each_ps(ps):
        pcs = getComputedStyle(el, ps)
        ct = pcs.content
        if not ct or ct == "none" or ct == "normal":
            return
        sp = document.createElement("span")
        inlineStyle(el, sp, ps)
        txt = ct.slice(1, -1) if regex("^[\"']", "").test(ct) else ""
        if txt and txt != "\\201C":
            sp.textContent = ""
        sp.setAttribute("data-ps", ps)
        if ps == "::before":
            c.insertBefore(sp, c.firstChild)
        else:
            c.appendChild(sp)
    ["::before", "::after"].forEach(each_ps)
    def call_fn_n(n):
        if n.nodeType == 1:
            c.appendChild(cloneExact(n))
        elif n.nodeType == 3:
            c.appendChild(document.createTextNode(n.textContent))
    [].forEach.call(el.childNodes, call_fn_n)
    # the picture only keeps shadows INSIDE the shape: an outside shadow is cut off at the picture's edge, and some browsers smear it into a grey block when the picture is scaled up
    def keep_x_2(x):
        return regex(r"inset", "").test(x)
    keepIn = (el.ownerDocument.defaultView.getComputedStyle(el).boxShadow or "").split(regex(r",(?![^(]*\))", "")).filter(keep_x_2).join(",")
    st = c.getAttribute("style") + "color:transparent;-webkit-text-fill-color:transparent;text-shadow:none;visibility:visible;box-shadow:" + (keepIn or "none") + ";"
    c.setAttribute("style", st)
    return c
def exactSvg(root, rr):
    m = EXACT_M
    w = Math.ceil(rr.width + m * 2)
    h = Math.ceil(rr.height + m * 2)
    c = cloneExact(root)
    s = c.getAttribute("style") + "display:block;box-sizing:border-box;width:" + rr.width + "px;height:" + rr.height + "px;margin:0;position:absolute;left:" + m + "px;top:" + m + "px;"
    c.setAttribute("style", s)
    # the picture is made EXACT_S times bigger by scaling the HTML itself (some browsers do not scale a foreignObject through the viewBox, and the chip then stays small in a big picture)
    wrap = document.createElementNS("http://www.w3.org/1999/xhtml", "div")
    wrap.setAttribute("style", "position:relative;width:" + w + "px;height:" + h + "px;transform:scale(" + EXACT_S + ");transform-origin:0 0;")
    wrap.appendChild(c)
    xml = XMLSerializer().serializeToString(wrap)
    return {"w": w, "h": h, "m": m, "svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w * EXACT_S + "\" height=\"" + h * EXACT_S + "\" viewBox=\"0 0 " + w * EXACT_S + " " + h * EXACT_S + "\"><foreignObject x=\"0\" y=\"0\" width=\"" + w * EXACT_S + "\" height=\"" + h * EXACT_S + "\">" + xml + "</foreignObject></svg>"}
def rasterSvg(o):
    def fn_ok_3(ok):
        im = Image()
        def onload_4():
            try:
                var cv = document.createElement("canvas")
                cv.width = o.w * EXACT_S
                cv.height = o.h * EXACT_S
                cv.getContext("2d").drawImage(im, 0, 0)
                ok(cv.toDataURL("image/png"))
            except Exception as e:
                ok(None)
        im.onload = onload_4
        def onerror_4():
            ok(None)
        im.onerror = onerror_4
        im.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(o.svg)
    return Promise(fn_ok_3)
PL.kdSheet = kdSheet
PL._kdExact = {"exactSvg": exactSvg, "cloneExact": cloneExact}
def kd_chip(code, text, opts):
    opts = opts or {}
    KT = window.KDText
    if not KT:
        return Promise.reject(Error("Keydown is not here"))
    def then_2():
        stage = document.createElement("div")
        stage.className = "kd-stage"
        stage.style.cssText = "position:fixed;left:30px;top:30px;z-index:99999;font:32px/1.4 Inter,system-ui,sans-serif;color:" + ("#f2f2f2" if opts.dark else "#14161f") + ";background:" + ("#1d1d22" if opts.dark else "#fff") + ";padding:30px;visibility:hidden;white-space:nowrap"
        document.body.appendChild(stage)
        try:
            PL.kdRender(code, text or "Aa", stage)
            var root = pickRoot(stage)
            var notes = []
            var rr = root.getBoundingClientRect()
            var W0 = Math.max(4, Math.round(rr.width * 100) / 100)
            var H0 = Math.max(4, Math.round(rr.height * 100) / 100)
            var parts = []
            var textFill = None
            def fn_el(el):
                cs = getComputedStyle(el)
                box = {"x": 0 if el == root else el.getBoundingClientRect().left - rr.left, "y": 0 if el == root else el.getBoundingClientRect().top - rr.top, "w": W0 if el == root else el.getBoundingClientRect().width, "h": H0 if el == root else el.getBoundingClientRect().height}
                if visual(el, cs):
                    var sp = shapePieces(cs, box, notes)
                    if sp.textFill:
                        textFill = sp.textFill
                    def each_p_4(p):
                        parts.push(p)
                    sp.out.forEach(each_p_4)
                def each_p_5(p):
                    parts.push(p)
                pseudoPieces(el, "::before", root, notes).forEach(each_p_5)
                def call_fn_n_2(n):
                    if n.nodeType == 3:
                        var tp = textPiece(n, root, getComputedStyle(el), {"fill": textFill if textFill and el != root else None})
                        if tp:
                            if textFill:
                                tp.color = textFill
                            var wv = tp.wave
                            del tp.wave
                            parts.push(tp)
                            if wv:
                                parts.push(wavePiece(tp.x + tp.w / 2 - (tp.w - Math.max(4, tp.size * 0.6)) / 2, tp.y + tp.h * 0.88, tp.w - Math.max(4, tp.size * 0.6), wv.color, wv.thick))
                    elif n.nodeType == 1:
                        walk(n)
                [].forEach.call(el.childNodes, call_fn_n_2)
                def each_p_6(p):
                    parts.push(p)
                pseudoPieces(el, "::after", root, notes).forEach(each_p_6)
            var walk = fn_el
            walk(root)
            var exact = None
            try:
                exact = exactSvg(root, rr)
            except Exception as xe:
                exact = None
            def keep_p_5(p):
                return p._p
            var rootOpacity = px(getComputedStyle(root).opacity)
            var pend = parts.filter(keep_p_5)
            var exactP = rasterSvg(exact) if exact else Promise.resolve(None)
            def map_p_3(p):
                def then_src(src):
                    del p._p
                    if src:
                        p.src = src
                    else:
                        p._drop = True
                return p._p.then(then_src)
            def then_3():
                def keep_p_6(p):
                    return not p._drop
                parts = parts.filter(keep_p_6)
                return exactP
            def then_src_2(src):
                if src and exact:
                    exact.src = src
                else:
                    exact = None
                return finish()
            return Promise.all(pend.map(map_p_3)).then(then_3).then(then_src_2)
            def finish():
                if not parts.length:
                    raise Error("That style has nothing to build a chip from")
                shiftX = 0
                shiftY = 0
                mnx = 0
                mny = 0
                mxx = W0
                mxy = H0
                def each_p_7(p):
                    mnx = Math.min(mnx, p.x)
                    mny = Math.min(mny, p.y)
                    mxx = Math.max(mxx, p.x + p.w)
                    mxy = Math.max(mxy, p.y + p.h)
                parts.forEach(each_p_7)
                if mnx < -0.01 or mny < -0.01 or mxx > W0 + 0.01 or mxy > H0 + 0.01:
                    shiftX = mnx
                    shiftY = mny
                    def each_p_8(p):
                        p.x -= mnx
                        p.y -= mny
                    parts.forEach(each_p_8)
                    W0 = Math.round((mxx - mnx) * 100) / 100
                    H0 = Math.round((mxy - mny) * 100) / 100
                sc = opts.scale or 1.25
                name = opts.name or "Chip"
                e = PL.chipNew({"W0": W0, "H0": H0, "w": Math.round(W0 * sc), "h": Math.round(H0 * sc), "parts": parts, "name": name, "kd": {"sc0": sc, "code": code, "text": text or "Aa", "cls": root.className, "notes": notes, "off": [shiftX, shiftY], "root": [rr.left, rr.top], "exact": {"src": exact.src, "x": -shiftX - exact.m, "y": -shiftY - exact.m, "w": exact.w, "h": exact.h, "px": EXACT_S} if exact else None}})
                if rootOpacity and rootOpacity < 1:
                    e.opacity = rootOpacity
                return e
        finally:
            stage.remove()
    return KT.ready().then(kdSheet).then(then_2)
PL.kdChip = kd_chip
