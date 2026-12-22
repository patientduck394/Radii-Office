# radix: js wrap
# Pally Keydown to Chip: draws a Keydown style (a chip, orb, badge, label...) with the real Keydown engine, reads what the browser decided about it
# (backgrounds, gradients, borders, shadows, the shine pieces, the text) and rebuilds it as separate Pally pieces inside one Chip element. Unlicense.
js("'use strict'")
PL = window.PL
if not PL:
    return
def _cb8ogw_1(v):
    n = parseFloat(v)
    return n if isFinite(n) else 0
px = _cb8ogw_1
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
        if (c == sep) and (d == 0):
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
    m = regex("^rgba?\\(\\s*([\\d.]+)[ ,]+([\\d.]+)[ ,]+([\\d.]+)(?:[ ,/]+([\\d.%]+))?\\s*\\)$", "").exec(c)
    if m:
        var a = 1 if (m[4] == None) else ((parseFloat(m[4]) / 100) if regex("%$", "").test(m[4]) else parseFloat(m[4]))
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
    js(r"""return ccache[c] = { r: d[0], g: d[1], b: d[2], a: a2 };""")
def hex2(n):
    return ("0" + Math.round(Math.max(0, Math.min(255, n))).toString(16)).slice(-2)
def hexOf(c):
    o = rgba(c)
    return ((("#" + hex2(o.r)) + hex2(o.g)) + hex2(o.b)) if o else "#000000"
def alphaOf(c):
    o = rgba(c)
    return o.a if o else 1
def clear(c):
    o = rgba(c)
    return (not o) or (o.a < 0.004)
def css(c):
    o = rgba(c)
    if not o:
        return c
    return ((("#" + hex2(o.r)) + hex2(o.g)) + hex2(o.b)) if (o.a >= 0.999) else (((((((("rgba(" + Math.round(o.r)) + ",") + Math.round(o.g)) + ",") + Math.round(o.b)) + ",") + (+o.a.toFixed(3))) + ")")
COLOR_RE = regex("^([a-zA-Z-]+\\([^)]*\\)|#[0-9a-fA-F]{3,8}|[a-zA-Z]+)\\s*(.*)$", "")
# ---- gradients ----
def stopsOf(parts, len):
    def _cb8ogw_2(p):
        m = COLOR_RE.exec(p.trim())
        if not m:
            return None
        pos = None
        def _cb8ogw_3(t, i):
            if i:
                return
            if regex("%$", "").test(t):
                pos = parseFloat(t) / 100
            elif regex("px$", "").test(t):
                pos = parseFloat(t) / (len or 1)
        (m[2] or "").split(regex("\\s+", "")).filter(Boolean).forEach(_cb8ogw_3)
        if (pos != None) and (not isFinite(pos)):
            pos = None
        return [pos, css(m[1])]
    st = parts.map(_cb8ogw_2).filter(Boolean)
    if st.length < 2:
        return None
    if st[0][0] == None:
        st[0][0] = 0
    if st[st.length - 1][0] == None:
        st[st.length - 1][0] = 1
    cfor var i = 1; i < st.length; i += 1:
        if ((st[i][0] != None) and (st[i - 1][0] != None)) and (st[i][0] < st[i - 1][0]):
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
                st[k][0] = a + (((b - a) * ((k - i0) + 1)) / ((j - i0) + 1))
            i0 = j
        i0 += 1
    # a see-through stop borrows the color of its neighbor, because the browser mixes colors with transparency differently on a canvas
    def _cb8ogw_4(s, i):
        if alphaOf(s[1]) < 0.004:
            var nb = None
            cfor var d = 1; (d < st.length) and (not nb); d += 1:
                var a = st[i - d]
                var b = st[i + d]
                if a and (alphaOf(a[1]) >= 0.004):
                    nb = a
                elif b and (alphaOf(b[1]) >= 0.004):
                    nb = b
            if nb:
                var o = rgba(nb[1])
                s[1] = ((((("rgba(" + Math.round(o.r)) + ",") + Math.round(o.g)) + ",") + Math.round(o.b)) + ",0)"
    st.forEach(_cb8ogw_4)
    def _cb8ogw_5(s):
        return [+Math.max(0, Math.min(1, s[0])).toFixed(3), s[1]]
    return st.map(_cb8ogw_5)
def parseGradient(layer, w, h):
    m = regex("^(repeating-)?(linear|radial|conic)-gradient\\((.*)\\)$", "s").exec(layer.trim())
    if not m:
        return None
    kind = m[2]
    parts = splitTop(m[3], ",")
    if kind == "conic":
        def _cb8ogw_6(p, i):
            return not ((i == 0) and regex("^(from|at)\\b", "").test(p))
        var cs = stopsOf(parts.filter(_cb8ogw_6), 1)
        return {"solid": cs[0][1]} if cs else None
    if kind == "linear":
        var ang = 180
        var first = parts[0]
        if regex("^to\\s", "").test(first):
            var d = first.replace(regex("^to\\s+", ""), "")
            ang = {"top": 0, "right": 90, "bottom": 180, "left": 270, "top right": 45, "right top": 45, "bottom right": 135, "right bottom": 135, "bottom left": 225, "left bottom": 225, "top left": 315, "left top": 315}[d] or 180
            parts.shift()
        elif regex("^-?[\\d.]+(deg|turn|rad|grad)$", "").test(first):
            var v = parseFloat(first)
            ang = (v * 360) if regex("turn$", "").test(first) else (((v * 180) / Math.PI) if regex("rad$", "").test(first) else ((v * 0.9) if regex("grad$", "").test(first) else v))
            parts.shift()
        var r = (ang * Math.PI) / 180
        var len = Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r))
        var st = stopsOf(parts, len)
        if not st:
            return None
        return {"a": Math.round(((ang % 360) + 360) % 360), "c1": st[0][1], "c2": st[st.length - 1][1], "stops": st}
    # radial
    head = parts[0]
    shape = "ellipse"
    size = "farthest-corner"
    cx = w / 2
    cy = h / 2
    rx = None
    ry = None
    if (regex("^(circle|ellipse|closest|farthest|at\\b|[\\d.]+(px|%))", "").test(head) and (not COLOR_RE.test(head.replace(regex("^(circle|ellipse)", ""), "$1 ")))) or regex("^(circle|ellipse|closest|farthest|at\\b)", "").test(head):
        parts.shift()
        var atIdx = head.indexOf(" at ")
        var pre = head.slice(0, atIdx) if (atIdx >= 0) else ("" if regex("^at\\b", "").test(head) else head)
        var pos = head.slice(atIdx + 4) if (atIdx >= 0) else (head.slice(3) if regex("^at\\b", "").test(head) else "")
        if regex("circle", "").test(pre):
            shape = "circle"
        var kw = regex("(closest-side|closest-corner|farthest-side|farthest-corner)", "").exec(pre)
        if kw:
            size = kw[1]
        var lens = pre.match(regex("[\\d.]+(px|%)", "g"))
        if lens:
            rx = ((parseFloat(lens[0]) / 100) * w) if regex("%", "").test(lens[0]) else parseFloat(lens[0])
            ry = (((parseFloat(lens[1]) / 100) * h) if regex("%", "").test(lens[1]) else parseFloat(lens[1])) if lens[1] else (rx if (shape == "circle") else rx)
            if (not lens[1]) and (shape != "circle"):
                ry = rx
        if pos.trim():
            var pt = splitTop(pos.trim(), " ").filter(Boolean)
            var nm = {"left": "0%", "center": "50%", "right": "100%", "top": "0%", "bottom": "100%"}
            var X = nm[pt[0]] or pt[0]
            var Y = (nm[pt[1]] or pt[1]) if pt[1] else "50%"
            if ((pt[0] == "top") or (pt[0] == "bottom")) and pt[1]:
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
            rx = Math.min(cs2, cs3) if (shape == "circle") else cs2
            ry = rx if (shape == "circle") else cs3
        elif size == "farthest-side":
            rx = Math.max(fs, fs2) if (shape == "circle") else fs
            ry = rx if (shape == "circle") else fs2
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
    if (not str) or (str == "none"):
        return []
    out = []
    def _cb8ogw_7(s):
        inset = regex("\\binset\\b", "").test(s)
        s = s.replace(regex("\\binset\\b", ""), "").trim()
        cm = regex("([a-zA-Z-]+\\([^)]*\\)|#[0-9a-fA-F]{3,8})", "").exec(s)
        if not cm:
            return
        rest = s.replace(cm[1], "").trim().split(regex("\\s+", "")).map(px)
        out.push({"inset": inset, "x": rest[0] or 0, "y": rest[1] or 0, "b": rest[2] or 0, "s": rest[3] or 0, "c": hexOf(cm[1]), "o": +alphaOf(cm[1]).toFixed(3)})
    splitTop(str, ",").forEach(_cb8ogw_7)
    return out
# repeating-linear-gradient(angle, a 0 4px, b 4px 8px) is one tile that repeats: turn it into a pattern fill
def repeatPattern(layer, w, h):
    m = regex("^repeating-linear-gradient\\((.*)\\)$", "s").exec(layer.trim())
    if not m:
        return None
    parts = splitTop(m[1], ",")
    ang = 180
    first = parts[0]
    if regex("^to\\s", "").test(first):
        var d = first.replace(regex("^to\\s+", ""), "")
        ang = {"top": 0, "right": 90, "bottom": 180, "left": 270, "top right": 45, "right top": 45, "bottom right": 135, "right bottom": 135, "bottom left": 225, "left bottom": 225, "top left": 315, "left top": 315}[d] or 180
        parts.shift()
    elif regex("^-?[\\d.]+(deg|turn|rad|grad)$", "").test(first):
        var v = parseFloat(first)
        ang = (v * 360) if regex("turn$", "").test(first) else (((v * 180) / Math.PI) if regex("rad$", "").test(first) else ((v * 0.9) if regex("grad$", "").test(first) else v))
        parts.shift()
    r = (ang * Math.PI) / 180
    len = (Math.abs(w * Math.sin(r)) + Math.abs(h * Math.cos(r))) or 1
    st = []
    def _cb8ogw_8(p):
        cm = COLOR_RE.exec(p.trim())
        if not cm:
            return
        rest = (cm[2] or "").split(regex("\\s+", "")).filter(Boolean)
        col = css(cm[1])
        if not rest.length:
            st.push([None, col])
        else:
            def _cb8ogw_9(t):
                st.push([((parseFloat(t) / 100) * len) if regex("%$", "").test(t) else px(t), col])
            rest.slice(0, 2).forEach(_cb8ogw_9)
    parts.forEach(_cb8ogw_8)
    if st.length < 2:
        return None
    if st[0][0] == None:
        st[0][0] = 0
    def _cb8ogw_10(s):
        return s[0] != None
    lastKnown = st.filter(_cb8ogw_10).pop()
    if st[st.length - 1][0] == None:
        st[st.length - 1][0] = lastKnown[0]
    cfor var i = 0; i < st.length; i += 1:
        if st[i][0] == None:
            var j = i
            while st[j][0] == None:
                j += 1
            cfor var q = i; q < j; q += 1:
                st[q][0] = st[i - 1][0] + (((st[j][0] - st[i - 1][0]) * ((q - i) + 1)) / ((j - i) + 1))
            i = j
    period = st[st.length - 1][0] - st[0][0]
    if not (period > 0.5):
        return None
    def _cb8ogw_11(s):
        return [+Math.max(0, Math.min(1, (s[0] - st[0][0]) / period)).toFixed(4), s[1]]
    stops = st.map(_cb8ogw_11)
    dx = Math.sin(r)
    dy = -Math.cos(r)
    cd = ((w / 2) * dx) + ((h / 2) * dy)
    ox = ((((cd - (len / 2)) + st[0][0]) % period) + period) % period
    return {"kind": "pattern", "tw": +period.toFixed(3), "th": +Math.max(period, 4).toFixed(3), "ox": +ox.toFixed(3), "oy": 0, "rot": +(ang - 90).toFixed(2), "tile": [{"a": 90, "c1": stops[0][1], "c2": stops[stops.length - 1][1], "stops": stops}]}
# ---- the pieces of one styled element ----
def fontName(stack):
    fam = String(stack or "").split(",")[0].replace(regex("[\"']", "g"), "").trim().toLowerCase()
    def _cb8ogw_12(f):
        return (f[0].toLowerCase() == fam) or (String(f[1]).toLowerCase().split(",")[0].replace(regex("[\"']", "g"), "").trim() == fam)
    F = (PL.FONTS or []).filter(_cb8ogw_12)[0]
    return F[0] if F else "Inter"
# ---- a background layer, one by one ----
# lengths with calc(100% - 10px) and friends
def calcOf(expr, full):
    s = expr.replace(regex("^calc\\(", ""), "(").replace(regex("\\s+", "g"), "")
    i = 0
    def num():
        m = regex("^-?[\\d.]+(%|px|em|rem)?", "").exec(s.slice(i))
        if not m:
            return 0
        i += m[0].length
        v = parseFloat(m[0])
        return ((v / 100) * full) if regex("%$", "").test(m[0]) else ((v * 16) if regex("r?em$", "").test(m[0]) else v)
    def atom():
        if s[i] == "(":
            i += 1
            var v = sum()
            i += 1
            return v
        return num()
    def prod():
        v = atom()
        while (s[i] == "*") or (s[i] == "/"):
            js(r"""var op = s[i++], b = atom();""")
            declare op, b
            v = (v * b) if (op == "*") else (v / (b or 1))
        return v
    def sum():
        v = prod()
        while (s[i] == "+") or (s[i] == "-"):
            js(r"""var op = s[i++], b = prod();""")
            declare op, b
            v = (v + b) if (op == "+") else (v - b)
        return v
    r = sum()
    return r if isFinite(r) else full
def dimOf(v, full):
    if (not v) or (v == "auto"):
        return full
    if regex("^calc\\(", "").test(v):
        return calcOf(v, full)
    n = ((parseFloat(v) / 100) * full) if regex("%$", "").test(v) else px(v)
    return n if isFinite(n) else full
def posTok(t, full, tile):
    K = {"left": "0%", "top": "0%", "center": "50%", "right": "100%", "bottom": "100%"}
    t = (K[t] or t) or "0%"
    if regex("^calc\\(", "").test(t):
        return calcOf(t, full - tile)
    n = (((full - tile) * parseFloat(t)) / 100) if regex("%$", "").test(t) else px(t)
    return n if isFinite(n) else 0
def esc(s):
    return String(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;")
# draw one background layer exactly as the browser does (repeats, conic, tiny pictures) into a picture the size of the box
def rasterLayer(layer, size, pos, rep, w, h):
    style = ((((((((((("width:" + w) + "px;height:") + h) + "px;background-image:") + layer) + ";background-size:") + size) + ";background-position:") + pos) + ";background-repeat:") + rep) + ";"
    svg = ((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + Math.ceil(w * 2)) + "\" height=\"") + Math.ceil(h * 2)) + "\" viewBox=\"0 0 ") + w) + " ") + h) + "\"><foreignObject width=\"100%\" height=\"100%\"><div xmlns=\"http://www.w3.org/1999/xhtml\" style=\"") + esc(style)) + "\"></div></foreignObject></svg>"
    def _cb8ogw_13(ok):
        im = new Image()
        def _cb8ogw_14():
            try:
                var c = document.createElement("canvas")
                c.width = Math.ceil(w * 2)
                c.height = Math.ceil(h * 2)
                c.getContext("2d").drawImage(im, 0, 0)
                ok(c.toDataURL("image/png"))
            except Exception as e:
                ok(None)
        im.onload = _cb8ogw_14
        def _cb8ogw_15():
            ok(None)
        im.onerror = _cb8ogw_15
        im.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
    return new Promise(_cb8ogw_13)
def polyPiece(pts, color):
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def _cb8ogw_16(p):
        x1 = Math.min(x1, p[0])
        y1 = Math.min(y1, p[1])
        x2 = Math.max(x2, p[0])
        y2 = Math.max(y2, p[1])
    pts.forEach(_cb8ogw_16)
    w = Math.max(0.5, x2 - x1)
    h = Math.max(0.5, y2 - y1)
    def _cb8ogw_17(p):
        return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]
    return {"type": "shape", "shape": "path", "x": x1, "y": y1, "w": w, "h": h, "rot": 0, "opacity": 1, "fill": color, "stroke": None, "sw": 0, "open": False, "pn": pts.map(_cb8ogw_17)}
def shapePieces(cs, box, notes):
    out = []
    w = box.w
    h = box.h
    if (w < 0.5) or (h < 0.5):
        return {"fills": [], "out": out}
    def _cb8ogw_18(k):
        v = String(cs[k]).split(" ")[0]
        return ((parseFloat(v) / 100) * Math.min(w, h)) if regex("%", "").test(v) else px(v)
    def _cb8ogw_19(r):
        return Math.min(r, maxR)
    rads = ["borderTopLeftRadius", "borderTopRightRadius", "borderBottomRightRadius", "borderBottomLeftRadius"].map(_cb8ogw_18)
    maxR = Math.min(w, h) / 2
    radArr = rads.map(_cb8ogw_19)
    def _cb8ogw_20(r):
        return Math.abs(r - radArr[0]) < 0.01
    sameR = radArr.every(_cb8ogw_20)
    radius = radArr[0] if sameR else radArr
    def _cb8ogw_21(l):
        return l and (l != "none")
    layers = splitTop(cs.backgroundImage or "none", ",").filter(_cb8ogw_21)
    clipText = regex("text", "").test((cs.webkitBackgroundClip or cs.backgroundClip) or "")
    sizes = splitTop(cs.backgroundSize or "auto", ",")
    poss = splitTop(cs.backgroundPosition or "0% 0%", ",")
    reps = splitTop(cs.backgroundRepeat or "repeat", ",")
    def _cb8ogw_22(k):
        return 0 if (cs[k.replace("Width", "Style")] == "none") else px(cs[k])
    def _cb8ogw_23(k):
        return cs[k]
    def _cb8ogw_24(k):
        return cs[k]
    bw = ["borderTopWidth", "borderRightWidth", "borderBottomWidth", "borderLeftWidth"].map(_cb8ogw_22)
    bc = ["borderTopColor", "borderRightColor", "borderBottomColor", "borderLeftColor"].map(_cb8ogw_23)
    bst = ["borderTopStyle", "borderRightStyle", "borderBottomStyle", "borderLeftStyle"].map(_cb8ogw_24)
    def _cb8ogw_25(v):
        return Math.abs(v - bw[0]) < 0.01
    def _cb8ogw_26(c):
        return c == bc[0]
    uniform = (((bw[0] > 0) and bw.every(_cb8ogw_25)) and bc.every(_cb8ogw_26)) and (not clear(bc[0]))
    def _cb8ogw_27(s):
        return not s.inset
    def _cb8ogw_28(s):
        return s.inset
    shadows = parseShadows(cs.boxShadow)
    drops = shadows.filter(_cb8ogw_27)
    inners = shadows.filter(_cb8ogw_28)
    fills = []
    if not clear(cs.backgroundColor):
        fills.push({"solid": css(cs.backgroundColor)})
    def _cb8ogw_29(L, ri):
        i = (layers.length - 1) - ri
        sz = splitTop(sizes[i % sizes.length] or "auto", " ").filter(Boolean)
        tw = w if ((sz[0] == "cover") or (sz[0] == "contain")) else dimOf(sz[0], w)
        th = h if ((sz[0] == "cover") or (sz[0] == "contain")) else dimOf(sz[1] or "auto", h)
        rep = (reps[i % reps.length] or "repeat").split(regex("\\s+", ""))[0]
        ps = splitTop(poss[i % poss.length] or "0% 0%", " ").filter(Boolean)
        px0 = posTok(ps[0], w, tw)
        py0 = posTok(ps[1], h, th)
        tiled = (((((rep == "repeat") or (rep == "space")) or (rep == "round")) and ((tw < (w - 0.5)) or (th < (h - 0.5)))) or ((rep == "repeat-x") and (tw < (w - 0.5)))) or ((rep == "repeat-y") and (th < (h - 0.5)))
        if regex("^repeating-linear-gradient\\(", "").test(L):
            var rp = repeatPattern(L, tw, th)
            if rp:
                fills.push({"grad": rp, "name": "stripes", "rect": [px0, py0, tw, th]})
                return
        if (((tiled and (rep == "repeat")) and (not regex("^repeating-|conic-gradient|url\\(", "").test(L))) and (tw >= 2)) and (th >= 2):
            var tg = parseGradient(L, tw, th)
            if tg:
                fills.push({"grad": {"kind": "pattern", "tw": tw, "th": th, "ox": px0, "oy": py0, "rot": 0, "tile": [tg.solid if tg.solid else tg]}, "name": "pattern"})
                return
        heavy = (regex("^repeating-", "").test(L) or regex("conic-gradient", "").test(L)) or regex("url\\(\\s*[\"']?data:", "").test(L)
        if regex("url\\(", "").test(L) and (not regex("url\\(\\s*[\"']?data:", "").test(L)):
            notes.push("a picture background")
            return
        if tiled or heavy:
            fills.push({"raster": {"layer": L, "size": sizes[i % sizes.length] or "auto", "pos": poss[i % poss.length] or "0% 0%", "rep": reps[i % reps.length] or "repeat"}})
            return
        if (tw < 0.5) or (th < 0.5):
            return
        g = parseGradient(L, tw, th)
        if g and g.solid:
            fills.push({"solid": g.solid, "rect": [px0, py0, tw, th]})
        elif g:
            fills.push({"grad": g, "rect": [px0, py0, tw, th]})
    layers.slice().reverse().forEach(_cb8ogw_29)
    if clipText:
        def _cb8ogw_30(f):
            return f.grad
        def _cb8ogw_31(f):
            return f.grad
        def _cb8ogw_32(f):
            return f.solid
        def _cb8ogw_33(f):
            return f.solid
        return {"fills": [], "textFill": ((fills.filter(_cb8ogw_31)[0] or {}).grad or (fills.filter(_cb8ogw_33)[0] or {}).solid) or None, "out": []}
    def _cb8ogw_34(r):
        def _cb8ogw_35(v):
            return Math.max(0, v - inset)
        return r.map(_cb8ogw_35) if Array.isArray(r) else Math.max(0, r - inset)
    inset = bw[0] if uniform else 0
    bx = box.x + inset
    by = box.y + inset
    bwid = w - (inset * 2)
    bhei = h - (inset * 2)
    base = None
    shrink = _cb8ogw_34
    def _cb8ogw_36(fill, rect, extra):
        full = (not rect) or ((((Math.abs(rect[2] - w) < 0.6) and (Math.abs(rect[3] - h) < 0.6)) and (Math.abs(rect[0]) < 0.6)) and (Math.abs(rect[1]) < 0.6))
        p = Object.assign({"type": "shape", "shape": "rect", "x": bx if full else (box.x + rect[0]), "y": by if full else (box.y + rect[1]), "w": bwid if full else rect[2], "h": bhei if full else rect[3], "rot": 0, "opacity": 1, "radius": shrink(radius) if full else 0, "fill": fill, "stroke": None, "sw": 0}, extra or {})
        out.push(p)
        return p
    mk = _cb8ogw_36
    def _cb8ogw_37(f, i):
        var p
        if f.raster:
            p = {"type": "image", "src": None, "x": bx, "y": by, "w": bwid, "h": bhei, "rot": 0, "opacity": 1, "radius": shrink(radius), "zoom": 1, "ox": 0, "oy": 0, "name": "Pattern"}
            p._p = rasterLayer(f.raster.layer, f.raster.size, f.raster.pos, f.raster.rep, w, h)
            out.push(p)
        else:
            p = mk(f.grad or f.solid, f.rect, {"name": "Background" if (i == 0) else (("Background " + (i + 1)) + (((" (" + f.name) + ")") if f.name else ""))})
        if (i == 0) and (not f.rect):
            base = p
    fills.forEach(_cb8ogw_37)
    if not base:
        def _cb8ogw_38(p):
            return p.type == "shape"
        base = out.filter(_cb8ogw_38)[0] or None
    if (not fills.length) and (drops.length or uniform):
        base = mk(None)
    innerHole = ((((w - bw[1]) - bw[3]) <= 0.6) and ((bw[1] + bw[3]) > 0)) or ((((h - bw[0]) - bw[2]) <= 0.6) and ((bw[0] + bw[2]) > 0))
    def _cb8ogw_40(v):
        return v > 0
    def _cb8ogw_43(v):
        return v > 0
    if ((uniform and (not innerHole)) and base) and (base.type == "shape"):
        # the border is its OWN piece, drawn on top of the background. (If the stroke sat on the background shape, a chip's inner shadow, which lives on that same background in the CSS,
        # would be mixed up with the border. In CSS the border hugs the outside of the box and the inner shadow starts inside it.)
        def _cb8ogw_39(v):
            return Math.max(0, v - bh2)
        var bh2 = bw[0] / 2
        var ring = {"type": "shape", "shape": "rect", "name": "Border", "x": box.x + bh2, "y": box.y + bh2, "w": Math.max(0.5, w - bw[0]), "h": Math.max(0.5, h - bw[0]), "rot": 0, "opacity": 1, "radius": radius.map(_cb8ogw_39) if Array.isArray(radius) else Math.max(0, radius - bh2), "fill": None, "stroke": css(bc[0]), "sw": bw[0]}
        var ds = bst[0]
        if (ds == "dashed") or (ds == "dotted"):
            ring.dash = ds
        out.push(ring)
    elif innerHole and bw.some(_cb8ogw_40):
        # the old "border triangle" trick: a box with no inside, so each colored side is a triangle or a slanted bar
        var sides = [[[0, 0], [w, 0], [w - bw[1], bw[0]], [bw[3], bw[0]]], [[w, 0], [w, h], [w - bw[1], h - bw[2]], [w - bw[1], bw[0]]], [[w, h], [0, h], [bw[3], h - bw[2]], [w - bw[1], h - bw[2]]], [[0, h], [0, 0], [bw[3], bw[0]], [bw[3], h - bw[2]]]]
        def _cb8ogw_41(pts, k):
            if (bw[k] > 0) and (not clear(bc[k])):
                def _cb8ogw_42(q):
                    return [box.x + q[0], box.y + q[1]]
                var pc = polyPiece(pts.map(_cb8ogw_42), css(bc[k]))
                pc.name = ["Border top", "Border right", "Border bottom", "Border left"][k]
                out.push(pc)
        sides.forEach(_cb8ogw_41)
    elif (not uniform) and bw.some(_cb8ogw_43):
        var sd2 = [[0, 0, w, bw[0], 0], [w - bw[1], 0, bw[1], h, 1], [0, h - bw[2], w, bw[2], 2], [0, 0, bw[3], h, 3]]
        def _cb8ogw_44(sd):
            k = sd[4]
            if (bw[k] > 0) and (not clear(bc[k])):
                out.push({"type": "shape", "shape": "rect", "x": box.x + sd[0], "y": box.y + sd[1], "w": sd[2], "h": sd[3], "rot": 0, "opacity": 1, "radius": 0, "fill": css(bc[k]), "stroke": None, "sw": 0, "name": ["Border top", "Border right", "Border bottom", "Border left"][k]})
        sd2.forEach(_cb8ogw_44)
    def _cb8ogw_45(p):
        return ((p.type == "shape") and p.fill) and (p.shape == "rect")
    shapesOnly = out.filter(_cb8ogw_45)
    if (base and (base.type == "shape")) and drops.length:
        def _cb8ogw_46(s):
            return {"k": "drop", "on": True, "x": s.x, "y": s.y, "b": s.b, "s": Math.max(0, s.s), "c": s.c, "o": s.o}
        base.fxs = (base.fxs or []).concat(drops.map(_cb8ogw_46))
    def _cb8ogw_47(p):
        return (p.w >= (bwid - 1)) and (p.h >= (bhei - 1))
    top = shapesOnly.filter(_cb8ogw_47).pop() or base
    if (top and (top.type == "shape")) and inners.length:
        def _cb8ogw_48(s):
            return {"k": "inner", "on": True, "x": s.x, "y": s.y, "b": s.b, "c": s.c, "o": s.o}
        top.fxs = (top.fxs or []).concat(inners.map(_cb8ogw_48))
    if cs.filter and (cs.filter != "none"):
        notes.push("a filter")
    if (cs.backdropFilter and (cs.backdropFilter != "none")) or (cs.webkitBackdropFilter and (cs.webkitBackdropFilter != "none")):
        notes.push("a blurred backdrop")
    return {"fills": fills, "out": out}
def wavePiece(x, y, w, color, thick):
    amp = Math.max(1.2, thick * 1.1)
    wl = Math.max(5, thick * 4)
    n = Math.max(4, Math.round(w / (wl / 4)))
    pts = []
    cfor var i = 0; i <= n; i += 1:
        pts.push([x + ((w * i) / n), y + (Math.sin((((i / n) * (w / wl)) * Math.PI) * 2) * amp)])
    p = polyPiece(pts, None)
    p.open = True
    p.stroke = color
    p.sw = thick
    p.fill = None
    p.name = "Wavy line"
    return p
def textPiece(node, root, cs, extra):
    txt = node.nodeValue.replace(regex("\\s+", "g"), " ").trim()
    if not txt:
        return None
    r = document.createRange()
    r.selectNodeContents(node)
    rc = r.getBoundingClientRect()
    rr = root.getBoundingClientRect()
    if rc.width < 0.5:
        return None
    up = regex("uppercase", "").test(cs.textTransform)
    size = px(cs.fontSize)
    fillC = cs.webkitTextFillColor
    color = css(fillC if (fillC and (not clear(fillC))) else cs.color)
    wavy = regex("wavy", "").test(cs.textDecorationStyle or "")
    shadow = None
    ts = None
    if cs.textShadow and (cs.textShadow != "none"):
        var m = regex("([a-zA-Z-]+\\([^)]*\\))\\s+(-?[\\d.]+)px\\s+(-?[\\d.]+)px(?:\\s+([\\d.]+)px)?", "").exec(cs.textShadow)
        if m:
            shadow = {"x": +m[2], "y": +m[3], "b": +(m[4] or 0), "c": css(m[1])}
    room = Math.max(4, size * 0.6)
    p = {"type": "text", "text": txt.toUpperCase() if up else txt, "x": (rc.left - rr.left) - (room / 2), "y": rc.top - rr.top, "w": rc.width + room, "h": rc.height, "rot": 0, "opacity": 1, "font": fontName(cs.fontFamily), "size": size, "bold": (parseInt(cs.fontWeight, 10) >= 600) or (cs.fontWeight == "bold"), "italic": cs.fontStyle == "italic", "underline": (not wavy) and regex("underline", "").test((cs.textDecorationLine or cs.textDecoration) or ""), "align": "center", "color": color, "ls": 0 if regex("normal", "").test(cs.letterSpacing) else px(cs.letterSpacing), "lh": 1.2, "upper": False}
    if shadow:
        p.shadow = shadow
    if extra and extra.fill:
        p.color = extra.fill
    if wavy and regex("underline", "").test(cs.textDecorationLine or ""):
        p.wave = {"color": css(cs.color if clear(cs.textDecorationColor) else cs.textDecorationColor), "thick": px(cs.textDecorationThickness) or Math.max(1.5, size / 14)}
    return p
def pseudoPieces(el, which, root, notes):
    cs = getComputedStyle(el, which)
    content = cs.content
    if (((not content) or (content == "none")) or (content == "normal")) or (cs.display == "none"):
        return []
    rr = root.getBoundingClientRect()
    er = el.getBoundingClientRect()
    pos = cs.position
    bl = px(getComputedStyle(el).borderLeftWidth)
    bt = px(getComputedStyle(el).borderTopWidth)
    w = px(cs.width)
    h = px(cs.height)
    x = ((er.left - rr.left) + bl) + (px(cs.left) if ((pos == "absolute") or (pos == "fixed")) else 0)
    y = ((er.top - rr.top) + bt) + (px(cs.top) if ((pos == "absolute") or (pos == "fixed")) else 0)
    if ((pos == "absolute") and regex("auto", "").test(cs.left)) and (not regex("auto", "").test(cs.right)):
        x = ((er.right - rr.left) - px(cs.right)) - w
    if ((pos == "absolute") and regex("auto", "").test(cs.top)) and (not regex("auto", "").test(cs.bottom)):
        y = ((er.bottom - rr.top) - px(cs.bottom)) - h
    m = regex("matrix\\(([^)]*)\\)", "").exec(cs.transform or "")
    rot = 0
    sx = 1
    sy = 1
    tx = 0
    ty = 0
    if m:
        var v = m[1].split(",").map(parseFloat)
        sx = Math.hypot(v[0], v[1])
        sy = Math.hypot(v[2], v[3])
        rot = (Math.atan2(v[1], v[0]) * 180) / Math.PI
        tx = v[4]
        ty = v[5]
    out = []
    box = {"x": (x + tx) - (((sx - 1) * w) / 2), "y": (y + ty) - (((sy - 1) * h) / 2), "w": w * sx, "h": h * sy}
    pieces = shapePieces(cs, box, notes).out if ((w > 0) and (h > 0)) else []
    def _cb8ogw_49(p):
        p.name = which + ((" " + p.name) if p.name else "")
        p.rot = rot
        p.opacity = px(cs.opacity) or (0 if (cs.opacity == "0") else 1)
        if (p.opacity == 0) and (cs.opacity != "0"):
            p.opacity = 1
        out.push(p)
    pieces.forEach(_cb8ogw_49)
    str = regex("^[\"'](.*)[\"']$", "").exec(content)
    if str and str[1].trim():
        var fake = document.createTextNode(str[1])
        out.push({"name": which + " text", "type": "text", "text": str[1], "x": box.x, "y": box.y, "w": Math.max(w, (size0(cs) * str[1].length) * 0.7), "h": Math.max(h, size0(cs) * 1.3), "rot": rot, "opacity": 1, "font": fontName(cs.fontFamily), "size": size0(cs), "bold": parseInt(cs.fontWeight, 10) >= 600, "italic": False, "underline": False, "align": "center", "color": css(cs.color), "ls": 0, "lh": 1.2, "upper": False})
    return out
    def size0(c):
        return px(c.fontSize) or 16
# ---- the whole chip ----
def visual(el, cs):
    def _cb8ogw_50(s):
        return (cs[("border" + s) + "Style"] != "none") and (px(cs[("border" + s) + "Width"]) > 0)
    return (((not clear(cs.backgroundColor)) or (cs.backgroundImage and (cs.backgroundImage != "none"))) or ["Top", "Right", "Bottom", "Left"].some(_cb8ogw_50)) or (cs.boxShadow and (cs.boxShadow != "none"))
def pickRoot(box):
    el = box.firstElementChild
    while el:
        var cs = getComputedStyle(el)
        if (visual(el, cs) or ((getComputedStyle(el, "::before").content != "none") and (getComputedStyle(el, "::before").content != "normal"))) or ((getComputedStyle(el, "::after").content != "none") and (getComputedStyle(el, "::after").content != "normal")):
            return el
        if not el.firstElementChild:
            return el
        el = el.firstElementChild
    return box.firstElementChild or box
# some catalog codes are only the opening marker (=+Y+=text); the engine needs the closing marker too, so try the likely endings
def _cb8ogw_51(code, text):
    t = text or "Aa"
    i = code.indexOf("text")
    out = [code.replace(regex("text", "g"), t)]
    if i < 0:
        return out
    open = code.slice(0, i)
    tail = code.slice(i + 4)
    if not tail:
        out.push((open + t) + open)
        out.push((open + t) + open.split("").reverse().join(""))
        out.push((open + t) + open.replace(regex("^[^A-Z+]*", ""), ""))
    def _cb8ogw_52(x, n):
        return out.indexOf(x) == n
    return out.filter(_cb8ogw_52)
PL.kdCandidates = _cb8ogw_51
def _cb8ogw_53(code, text, into):
    c = PL.kdCandidates(code, text)
    html = ""
    cfor var i = 0; i < c.length; i += 1:
        html = window.Keydown.render(c[i])
        if regex("<span[^>]*(class|style|data-kd-src)=", "").test(html):
            if into:
                into.innerHTML = html
            return {"html": html, "src": c[i]}
    if into:
        into.innerHTML = window.Keydown.render(c[0])
    return {"html": into.innerHTML if into else window.Keydown.render(c[0]), "src": c[0]}
PL.kdRender = _cb8ogw_53
# the engine only brings the core styles; many families (Double Rule, Double Marker...) live in keydown.css, so load that sheet before drawing
cssP = None
def kdSheet():
    if cssP:
        return cssP
    KT = window.KDText
    base = KT.ENGINE.replace(regex("\\/waterflow\\/keydown-engine\\.js.*$", ""), "") if (KT and KT.ENGINE) else ""
    def _cb8ogw_54(ok):
        l = document.createElement("link")
        l.rel = "stylesheet"
        l.href = base + "/keydown.css?v=20261222a"
        def _cb8ogw_55():
            ok()
        l.onload = _cb8ogw_55
        def _cb8ogw_56():
            ok()
        l.onerror = _cb8ogw_56
        document.head.appendChild(l)
        setTimeout(ok, 4000)
    cssP = new Promise(_cb8ogw_54)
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
        css += ((n + ":") + cs.getPropertyValue(n)) + ";"
    to.setAttribute("style", css)
def cloneExact(el):
    c = el.cloneNode(False)
    if c.nodeType != 1:
        return c
    inlineStyle(el, c)
    def _cb8ogw_57(ps):
        pcs = getComputedStyle(el, ps)
        ct = pcs.content
        if ((not ct) or (ct == "none")) or (ct == "normal"):
            return
        sp = document.createElement("span")
        inlineStyle(el, sp, ps)
        txt = ct.slice(1, -1) if regex("^[\"']", "").test(ct) else ""
        if txt and (txt != "\\201C"):
            sp.textContent = ""
        sp.setAttribute("data-ps", ps)
        if ps == "::before":
            c.insertBefore(sp, c.firstChild)
        else:
            c.appendChild(sp)
    ["::before", "::after"].forEach(_cb8ogw_57)
    def _cb8ogw_58(n):
        if n.nodeType == 1:
            c.appendChild(cloneExact(n))
        elif n.nodeType == 3:
            c.appendChild(document.createTextNode(n.textContent))
    [].forEach.call(el.childNodes, _cb8ogw_58)
    # the picture only keeps shadows INSIDE the shape: an outside shadow is cut off at the picture's edge, and some browsers smear it into a grey block when the picture is scaled up
    def _cb8ogw_59(x):
        return regex("inset", "").test(x)
    keepIn = (el.ownerDocument.defaultView.getComputedStyle(el).boxShadow or "").split(regex(",(?![^(]*\\))", "")).filter(_cb8ogw_59).join(",")
    st = ((c.getAttribute("style") + "color:transparent;-webkit-text-fill-color:transparent;text-shadow:none;visibility:visible;box-shadow:") + (keepIn or "none")) + ";"
    c.setAttribute("style", st)
    return c
def exactSvg(root, rr):
    m = EXACT_M
    w = Math.ceil(rr.width + (m * 2))
    h = Math.ceil(rr.height + (m * 2))
    c = cloneExact(root)
    s = ((((((((c.getAttribute("style") + "display:block;box-sizing:border-box;width:") + rr.width) + "px;height:") + rr.height) + "px;margin:0;position:absolute;left:") + m) + "px;top:") + m) + "px;"
    c.setAttribute("style", s)
    # the picture is made EXACT_S times bigger by scaling the HTML itself (some browsers do not scale a foreignObject through the viewBox, and the chip then stays small in a big picture)
    wrap = document.createElementNS("http://www.w3.org/1999/xhtml", "div")
    wrap.setAttribute("style", ((((("position:relative;width:" + w) + "px;height:") + h) + "px;transform:scale(") + EXACT_S) + ");transform-origin:0 0;")
    wrap.appendChild(c)
    xml = new XMLSerializer().serializeToString(wrap)
    return {"w": w, "h": h, "m": m, "svg": ((((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + (w * EXACT_S)) + "\" height=\"") + (h * EXACT_S)) + "\" viewBox=\"0 0 ") + (w * EXACT_S)) + " ") + (h * EXACT_S)) + "\"><foreignObject x=\"0\" y=\"0\" width=\"") + (w * EXACT_S)) + "\" height=\"") + (h * EXACT_S)) + "\">") + xml) + "</foreignObject></svg>"}
def rasterSvg(o):
    def _cb8ogw_60(ok):
        im = new Image()
        def _cb8ogw_61():
            try:
                var cv = document.createElement("canvas")
                cv.width = o.w * EXACT_S
                cv.height = o.h * EXACT_S
                cv.getContext("2d").drawImage(im, 0, 0)
                ok(cv.toDataURL("image/png"))
            except Exception as e:
                ok(None)
        im.onload = _cb8ogw_61
        def _cb8ogw_62():
            ok(None)
        im.onerror = _cb8ogw_62
        im.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(o.svg)
    return new Promise(_cb8ogw_60)
PL.kdSheet = kdSheet
PL._kdExact = {"exactSvg": exactSvg, "cloneExact": cloneExact}
def _cb8ogw_63(code, text, opts):
    opts = opts or {}
    KT = window.KDText
    if not KT:
        return Promise.reject(new Error("Keydown is not here"))
    def _cb8ogw_64():
        stage = document.createElement("div")
        stage.className = "kd-stage"
        stage.style.cssText = ((("position:fixed;left:30px;top:30px;z-index:99999;font:32px/1.4 Inter,system-ui,sans-serif;color:" + ("#f2f2f2" if opts.dark else "#14161f")) + ";background:") + ("#1d1d22" if opts.dark else "#fff")) + ";padding:30px;visibility:hidden;white-space:nowrap"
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
            def _cb8ogw_65(el):
                cs = getComputedStyle(el)
                box = {"x": 0 if (el == root) else (el.getBoundingClientRect().left - rr.left), "y": 0 if (el == root) else (el.getBoundingClientRect().top - rr.top), "w": W0 if (el == root) else el.getBoundingClientRect().width, "h": H0 if (el == root) else el.getBoundingClientRect().height}
                if visual(el, cs):
                    var sp = shapePieces(cs, box, notes)
                    if sp.textFill:
                        textFill = sp.textFill
                    def _cb8ogw_66(p):
                        parts.push(p)
                    sp.out.forEach(_cb8ogw_66)
                def _cb8ogw_67(p):
                    parts.push(p)
                pseudoPieces(el, "::before", root, notes).forEach(_cb8ogw_67)
                def _cb8ogw_68(n):
                    if n.nodeType == 3:
                        var tp = textPiece(n, root, getComputedStyle(el), {"fill": textFill if (textFill and (el != root)) else None})
                        if tp:
                            if textFill:
                                tp.color = textFill
                            var wv = tp.wave
                            del tp.wave
                            parts.push(tp)
                            if wv:
                                parts.push(wavePiece((tp.x + (tp.w / 2)) - ((tp.w - Math.max(4, tp.size * 0.6)) / 2), tp.y + (tp.h * 0.88), tp.w - Math.max(4, tp.size * 0.6), wv.color, wv.thick))
                    elif n.nodeType == 1:
                        walk(n)
                [].forEach.call(el.childNodes, _cb8ogw_68)
                def _cb8ogw_69(p):
                    parts.push(p)
                pseudoPieces(el, "::after", root, notes).forEach(_cb8ogw_69)
            var walk = _cb8ogw_65
            walk(root)
            var exact = None
            try:
                exact = exactSvg(root, rr)
            except Exception as xe:
                exact = None
            def _cb8ogw_70(p):
                return p._p
            var rootOpacity = px(getComputedStyle(root).opacity)
            var pend = parts.filter(_cb8ogw_70)
            var exactP = rasterSvg(exact) if exact else Promise.resolve(None)
            def _cb8ogw_71(p):
                def _cb8ogw_72(src):
                    del p._p
                    if src:
                        p.src = src
                    else:
                        p._drop = True
                return p._p.then(_cb8ogw_72)
            def _cb8ogw_73():
                def _cb8ogw_74(p):
                    return not p._drop
                parts = parts.filter(_cb8ogw_74)
                return exactP
            def _cb8ogw_75(src):
                if src and exact:
                    exact.src = src
                else:
                    exact = None
                return finish()
            return Promise.all(pend.map(_cb8ogw_71)).then(_cb8ogw_73).then(_cb8ogw_75)
            def finish():
                if not parts.length:
                    raise new Error("That style has nothing to build a chip from")
                shiftX = 0
                shiftY = 0
                mnx = 0
                mny = 0
                mxx = W0
                mxy = H0
                def _cb8ogw_76(p):
                    mnx = Math.min(mnx, p.x)
                    mny = Math.min(mny, p.y)
                    mxx = Math.max(mxx, p.x + p.w)
                    mxy = Math.max(mxy, p.y + p.h)
                parts.forEach(_cb8ogw_76)
                if (((mnx < (-0.01)) or (mny < (-0.01))) or (mxx > (W0 + 0.01))) or (mxy > (H0 + 0.01)):
                    shiftX = mnx
                    shiftY = mny
                    def _cb8ogw_77(p):
                        p.x -= mnx
                        p.y -= mny
                    parts.forEach(_cb8ogw_77)
                    W0 = Math.round((mxx - mnx) * 100) / 100
                    H0 = Math.round((mxy - mny) * 100) / 100
                sc = opts.scale or 1.25
                name = opts.name or "Chip"
                e = PL.chipNew({"W0": W0, "H0": H0, "w": Math.round(W0 * sc), "h": Math.round(H0 * sc), "parts": parts, "name": name, "kd": {"sc0": sc, "code": code, "text": text or "Aa", "cls": root.className, "notes": notes, "off": [shiftX, shiftY], "root": [rr.left, rr.top], "exact": {"src": exact.src, "x": (-shiftX) - exact.m, "y": (-shiftY) - exact.m, "w": exact.w, "h": exact.h, "px": EXACT_S} if exact else None}})
                if rootOpacity and (rootOpacity < 1):
                    e.opacity = rootOpacity
                return e
        finally:
            stage.remove()
    return KT.ready().then(kdSheet).then(_cb8ogw_64)
PL.kdChip = _cb8ogw_63
