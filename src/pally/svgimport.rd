# radix: js strict wrap
# Pally SVG: Open SVG (a new design from the file) and Import SVG (puts the file into the design you are working on as a group).
# Written for Pally: the file is read with the browser's own XML reader, then every piece becomes a normal Pally element
# (shapes, paths, text, pictures, gradients), with <g> groups kept as nested Pally groups. Uncopyright.
P = window.Palette
PL = window.PL
X = window.PallyPro
if not P or not PL:
    return
# ---------- small helpers ----------
M_ID = [1, 0, 0, 1, 0, 0]
def mul(m, n):
    return [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]]
def ap(m, x, y):
    return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]
def lin(m, x, y):
    return [m[0] * x + m[2] * y, m[1] * x + m[3] * y]
def nums(s):
    return ((s or "").match(regex(r"-?\d*\.?\d+(?:e[-+]?\d+)?", "gi")) or []).map(parseFloat)
def parseTransform(s):
    m = M_ID
    re = regex(r"(matrix|translate|scale|rotate|skewX|skewY)\s*\(([^)]*)\)", "g")
    var t
    if not s:
        return m
    while (t := re.exec(s)):
        var a = nums(t[2])
        var n
        if t[1] == "matrix" and a.length >= 6:
            n = a.slice(0, 6)
        elif t[1] == "translate":
            n = [1, 0, 0, 1, a[0] or 0, a[1] or 0]
        elif t[1] == "scale":
            n = [a[0], 0, 0, a[1] if a.length > 1 else a[0], 0, 0]
        elif t[1] == "rotate":
            var r = (a[0] or 0) * Math.PI / 180
            var c = Math.cos(r)
            var sn = Math.sin(r)
            n = [c, sn, -sn, c, 0, 0]
            if a.length >= 3:
                n = mul(mul([1, 0, 0, 1, a[1], a[2]], n), [1, 0, 0, 1, -a[1], -a[2]])
        elif t[1] == "skewX":
            n = [1, 0, Math.tan((a[0] or 0) * Math.PI / 180), 1, 0, 0]
        else:
            n = [1, Math.tan((a[0] or 0) * Math.PI / 180), 0, 1, 0, 0]
        m = mul(m, n)
    return m
def len(v, ref, dflt):
    if v == None or v == "":
        return dflt
    v = String(v).trim()
    n = parseFloat(v)
    if isNaN(n):
        return dflt
    if regex(r"%$", "").test(v):
        return n / 100 * ref if ref else dflt
    if regex(r"mm$", "").test(v):
        return n * 3.7795
    if regex(r"cm$", "").test(v):
        return n * 37.795
    if regex(r"in$", "").test(v):
        return n * 96
    if regex(r"pt$", "").test(v):
        return n * 4 / 3
    if regex(r"pc$", "").test(v):
        return n * 16
    if regex(r"em$", "").test(v):
        return n * 16
    return n
cc = None
def rgbOf(str):
    if not cc:
        cc = document.createElement("canvas").getContext("2d")
    cc.fillStyle = "#010203"
    cc.fillStyle = str
    v = cc.fillStyle
    if v == "#010203" and not regex(r"^#?010203$", "i").test(str):
        cc.fillStyle = "#040506"
        cc.fillStyle = str
        v = cc.fillStyle
        if v == "#040506":
            return None
    if v[0] == "#":
        return [parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16), 1]
    m = regex(r"rgba?\(([^)]+)\)", "").exec(v)
    if not m:
        return None
    p = m[1].split(",").map(parseFloat)
    return [p[0], p[1], p[2], p[3] if p.length > 3 else 1]
def hex2(n):
    n = Math.max(0, Math.min(255, Math.round(n)))
    return ("0" if n < 16 else "") + n.toString(16)
def colorOf(str, alpha):
    c = rgbOf(str)
    if not c:
        return None
    a = c[3] * (1 if alpha == None else alpha)
    return "#" + hex2(c[0]) + hex2(c[1]) + hex2(c[2]) if a >= 0.999 else "rgba(" + Math.round(c[0]) + "," + Math.round(c[1]) + "," + Math.round(c[2]) + "," + +a.toFixed(3) + ")"
# ---------- paths ----------
def node(x, y):
    return {"x": x, "y": y, "ox": 0, "oy": 0, "ix": 0, "iy": 0}
def pathSubs(d):
    tok = (d or "").match(regex(r"[MLHVCSQTAZmlhvcsqtaz]|-?\d*\.?\d+(?:e[-+]?\d+)?", "gi")) or []
    i = 0
    cmd = ""
    cx = 0
    cy = 0
    sx = 0
    sy = 0
    subs = []
    cur = None
    lastC = None
    lastQ = None
    def fn():
        return parseFloat(tok[(i++)])
    def fn_2():
        return i < tok.length and not regex(r"^[A-Za-z]$", "").test(tok[i])
    def fn_3():
        t = tok[i]
        if t != None and t.length > 1 and regex(r"^[01]", "").test(t) and regex(r"^[01]+\d", "").test(t) and False:
            return 0
        return num()
    num = fn
    isNum = fn_2
    flag = fn_3
    def fn_x(x, y):
        cur = {"nodes": [node(x, y)], "closed": False}
        subs.push(cur)
        cx = sx = x
        cy = sy = y
    begin = fn_x
    def fn_c1x(c1x, c1y, c2x, c2y, x, y):
        a = cur.nodes[cur.nodes.length - 1]
        if c1x != None:
            a.ox = c1x - a.x
            a.oy = c1y - a.y
            var b = node(x, y)
            b.ix = x - c2x
            b.iy = y - c2y
            cur.nodes.push(b)
        else:
            cur.nodes.push(node(x, y))
        cx = x
        cy = y
    seg = fn_c1x
    while i < tok.length:
        if regex(r"^[A-Za-z]$", "").test(tok[i]):
            cmd = tok[(i++)]
        elif not cmd:
            break
        var rel = cmd == cmd.toLowerCase()
        var C = cmd.toUpperCase()
        if C == "Z":
            if cur:
                cur.closed = True
                var f = cur.nodes[0]
                var l = cur.nodes[cur.nodes.length - 1]
                if cur.nodes.length > 1 and Math.hypot(f.x - l.x, f.y - l.y) < 1e-6:
                    f.ix = l.ix
                    f.iy = l.iy
                    cur.nodes.pop()
            cx = sx
            cy = sy
            cur = None
            lastC = lastQ = None
            continue
        if not cur and C != "M":
            begin(cx, cy)
        if C == "M":
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            begin(x, y)
            cmd = "l" if rel else "L"
            lastC = lastQ = None
            continue
        if C == "L":
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            seg(None, 0, 0, 0, x, y)
            lastC = lastQ = None
        elif C == "H":
            var x = num()
            if rel:
                x += cx
            seg(None, 0, 0, 0, x, cy)
            lastC = lastQ = None
        elif C == "V":
            var y = num()
            if rel:
                y += cy
            seg(None, 0, 0, 0, cx, y)
            lastC = lastQ = None
        elif C == "C":
            var a1 = num()
            var b1 = num()
            var a2 = num()
            var b2 = num()
            var x = num()
            var y = num()
            if rel:
                a1 += cx
                b1 += cy
                a2 += cx
                b2 += cy
                x += cx
                y += cy
            seg(a1, b1, a2, b2, x, y)
            lastC = [a2, b2]
            lastQ = None
        elif C == "S":
            var a2 = num()
            var b2 = num()
            var x = num()
            var y = num()
            if rel:
                a2 += cx
                b2 += cy
                x += cx
                y += cy
            var a1 = 2 * cx - lastC[0] if lastC else cx
            var b1 = 2 * cy - lastC[1] if lastC else cy
            seg(a1, b1, a2, b2, x, y)
            lastC = [a2, b2]
            lastQ = None
        elif C == "Q":
            var qx = num()
            var qy = num()
            var x = num()
            var y = num()
            if rel:
                qx += cx
                qy += cy
                x += cx
                y += cy
            seg(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy), x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), x, y)
            lastQ = [qx, qy]
            lastC = None
        elif C == "T":
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            var qx = 2 * cx - lastQ[0] if lastQ else cx
            var qy = 2 * cy - lastQ[1] if lastQ else cy
            seg(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy), x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), x, y)
            lastQ = [qx, qy]
            lastC = None
        elif C == "A":
            var rx = num()
            var ry = num()
            var ph = num()
            var fa = flag()
            var fs = flag()
            var x = num()
            var y = num()
            if rel:
                x += cx
                y += cy
            if not rx or not ry:
                seg(None, 0, 0, 0, x, y)
            else:
                def each_q(q):
                    seg(q[0], q[1], q[2], q[3], q[4], q[5])
                (PallyNode._arc(cx, cy, rx, ry, ph, fa, fs, x, y) if window.PallyNode and PallyNode._arc else []).forEach(each_q)
            lastC = lastQ = None
        else:
            break
        if not isNum() and i >= tok.length:
            break
    def keep_s(s):
        return s.nodes.length > 1
    return subs.filter(keep_s)
K = 0.5522847498
def ellipseSub(cx, cy, rx, ry):
    n = [node(cx, cy - ry), node(cx + rx, cy), node(cx, cy + ry), node(cx - rx, cy)]
    n[0].ox = rx * K
    n[0].ix = -rx * K
    n[1].oy = ry * K
    n[1].iy = -ry * K
    n[2].ox = -rx * K
    n[2].ix = rx * K
    n[3].oy = -ry * K
    n[3].iy = ry * K
    return {"nodes": n, "closed": True}
def rectSub(x, y, w, h, rx, ry):
    if not rx and not ry:
        return {"nodes": [node(x, y), node(x + w, y), node(x + w, y + h), node(x, y + h)], "closed": True}
    rx = Math.min(rx or ry, w / 2)
    ry = Math.min(ry or rx, h / 2)
    def fn_px(px, py, ox, oy, ix, iy):
        q = node(px, py)
        q.ox = ox
        q.oy = oy
        q.ix = ix
        q.iy = iy
        n.push(q)
    n = []
    k = K
    add = fn_px
    add(x + rx, y, 0, 0, -rx * k, 0)
    add(x + w - rx, y, rx * k, 0, 0, 0)
    add(x + w, y + ry, 0, 0, 0, -ry * k)
    add(x + w, y + h - ry, 0, ry * k, 0, 0)
    add(x + w - rx, y + h, 0, 0, rx * k, 0)
    add(x + rx, y + h, -rx * k, 0, 0, 0)
    add(x, y + h - ry, 0, 0, 0, ry * k)
    add(x, y + ry, 0, -ry * k, 0, 0)
    return {"nodes": n, "closed": True}
def xform(sub, m):
    def map_q(q):
        p = ap(m, q.x, q.y)
        o = lin(m, q.ox, q.oy)
        i = lin(m, q.ix, q.iy)
        return {"x": p[0], "y": p[1], "ox": o[0], "oy": o[1], "ix": i[0], "iy": i[1]}
    return {"closed": sub.closed, "nodes": sub.nodes.map(map_q)}
def boundsOf(subs):
    def fn_x_2(x, y):
        if x < x1:
            x1 = x
        if x > x2:
            x2 = x
        if y < y1:
            y1 = y
        if y > y2:
            y2 = y
    x1 = 1e18
    y1 = 1e18
    x2 = -1e18
    y2 = -1e18
    add = fn_x_2
    def each_s(s):
        n = s.nodes
        c = n.length if s.closed else n.length - 1
        cfor var i = 0; i < n.length; i += 1:
            add(n[i].x, n[i].y)
        cfor var j = 0; j < c; j += 1:
            var a = n[j]
            var b = n[(j + 1) % n.length]
            if a.ox or a.oy or b.ix or b.iy:
                cfor var t = 1; t < 12; t += 1:
                    var u = t / 12
                    var v = 1 - u
                    add(v * v * v * a.x + 3 * v * v * u * (a.x + a.ox) + 3 * v * u * u * (b.x - b.ix) + u * u * u * b.x, v * v * v * a.y + 3 * v * v * u * (a.y + a.oy) + 3 * v * u * u * (b.y - b.iy) + u * u * u * b.y)
    subs.forEach(each_s)
    return [x1, y1, x2, y2]
def pnOf(sub, x1, y1, w, h):
    def map_q_2(q):
        row = [(q.x - x1) / w, (q.y - y1) / h, q.ox / w, q.oy / h]
        if Math.abs(q.ix - q.ox) > 1e-9 or Math.abs(q.iy - q.oy) > 1e-9:
            row.push(q.ix / w, q.iy / h)
        return row
    return sub.nodes.map(map_q_2)
# ---------- the reader ----------
def convert(text, opt):
    opt = opt or {}
    doc = DOMParser().parseFromString(text, "image/svg+xml")
    root = doc.documentElement
    if not root or root.nodeName.toLowerCase() != "svg" or doc.querySelector("parsererror"):
        raise Error("That does not look like an SVG file")
    def fn_id(id):
        try:
            return doc.querySelector("[id=\"" + String(id).replace(regex(r'"', "g"), "") + "\"]")
        except Exception as e:
            return None
    byId = fn_id
    rules = []
    def call_fn_st(st):
        css = (st.textContent or "").replace(regex(r"\/\*[\s\S]*?\*\/", "g"), "")
        re = regex(r"([^{}@]+)\{([^}]*)\}", "g")
        var m
        while (m := re.exec(css)):
            def map_s(s):
                return s.trim()
            rules.push([m[1].split(",").map(map_s).filter(Boolean), parseDecl(m[2])])
    [].forEach.call(doc.getElementsByTagName("style"), call_fn_st)
    def parseDecl(s):
        o = {}
        def each_p(p):
            k = p.indexOf(":")
            if k > 0:
                o[p.slice(0, k).trim()] = p.slice(k + 1).replace(regex(r"!important", ""), "").trim()
        (s or "").split(";").forEach(each_p)
        return o
    INH = ["fill", "fill-opacity", "fill-rule", "stroke", "stroke-width", "stroke-opacity", "stroke-dasharray", "font-family", "font-size", "font-weight", "font-style", "text-anchor", "color", "visibility"]
    ALL = INH.concat(["opacity", "display", "stop-color", "stop-opacity"])
    def styleOf(n, inh):
        s = {}
        def each_k(k):
            if inh and inh[k] != None:
                s[k] = inh[k]
        INH.forEach(each_k)
        def each_k_2(k):
            v = n.getAttribute(k)
            if v != None and v != "":
                s[k] = v.trim()
        ALL.forEach(each_k_2)
        def each_r(r):
            def any_sel(sel):
                try:
                    return n.matches(sel)
                except Exception as e:
                    return False
            hit = r[0].some(any_sel)
            if hit:
                def each_k_3(k):
                    s[k] = r[1][k]
                Object.keys(r[1]).forEach(each_k_3)
        rules.forEach(each_r)
        inl = parseDecl(n.getAttribute("style"))
        def each_k_4(k):
            s[k] = inl[k]
        Object.keys(inl).forEach(each_k_4)
        if s.fill == "inherit" and inh:
            s.fill = inh.fill
        return s
    out = []
    gp = {}
    gn = {}
    img = {}
    skipped = {}
    count = 0
    MAX = 4000
    uid = PL.uid
    def fn_what(what):
        skipped[what] = (skipped[what] or 0) + 1
    skip = fn_what
    # size
    vb = nums(root.getAttribute("viewBox"))
    W = len(root.getAttribute("width"), 0, 0)
    H = len(root.getAttribute("height"), 0, 0)
    vx = 0
    vy = 0
    var vw
    var vh
    if vb.length == 4 and vb[2] > 0 and vb[3] > 0:
        vx = vb[0]
        vy = vb[1]
        vw = vb[2]
        vh = vb[3]
        if not W and not H:
            W = vw
            H = vh
        elif not W:
            W = H * vw / vh
        elif not H:
            H = W * vh / vw
    else:
        vw = W or 300
        vh = H or 150
        W = vw
        H = vh
    sc = Math.min(W / vw, H / vh)
    m0 = mul([1, 0, 0, 1, (W - vw * sc) / 2, (H - vh * sc) / 2], mul([sc, 0, 0, sc, 0, 0], [1, 0, 0, 1, -vx, -vy]))
    if opt.matrix:
        m0 = mul(opt.matrix, m0)
    # gradients
    def gradAttr(g, k):
        n = g
        d = 0
        while n and (d++) < 10:
            var v = n.getAttribute(k)
            if v != None and v != "":
                return v
            var h = n.getAttribute("href") or n.getAttribute("xlink:href")
            n = byId(h.slice(1)) if h and h[0] == "#" else None
        return None
    def gradStops(g):
        n = g
        d = 0
        while n and (d++) < 10:
            def call_fn_c(c):
                return c.nodeName.toLowerCase() == "stop"
            var st = [].filter.call(n.children, call_fn_c)
            if st.length:
                def map_s_2(s):
                    cs = styleOf(s, None)
                    off = cs.offset if cs.offset != None else s.getAttribute("offset")
                    o = len(off, 1, 0)
                    if regex(r"%$", "").test(String(off or "")):
                        o = parseFloat(off) / 100
                    o = Math.max(0, Math.min(1, o or 0))
                    col = colorOf(cs["stop-color"] or "#000", parseFloat(cs["stop-opacity"]) if cs["stop-opacity"] != None else 1) or "#000000"
                    return [o, col]
                return st.map(map_s_2)
            var h = n.getAttribute("href") or n.getAttribute("xlink:href")
            n = byId(h.slice(1)) if h and h[0] == "#" else None
        return []
    def paintOf(val, alpha, box, m, ink):
        if val == None or val == "none" or val == "transparent":
            return None
        val = String(val).trim()
        if val == "currentColor":
            val = ink or "#000000"
        u = regex("^url\\(\\s*['\"]?#([^'\")]+)['\"]?\\s*\\)", "").exec(val)
        if u:
            var g = byId(u[1])
            if not g:
                var f = regex(r"\)\s*(\S+)", "").exec(val)
                return colorOf(f[1], alpha) if f else None
            var tag = g.nodeName.toLowerCase()
            var stops = gradStops(g)
            if tag == "pattern" or not stops.length:
                skip("patterns became a flat color")
                return stops[0][1] if stops.length else "#999999"
            if alpha != None and alpha < 1:
                def map_s_3(s):
                    c = rgbOf(s[1])
                    return [s[0], "rgba(" + c[0] + "," + c[1] + "," + c[2] + "," + +(c[3] * alpha).toFixed(3) + ")"]
                stops = stops.map(map_s_3)
            var obb = gradAttr(g, "gradientUnits") != "userSpaceOnUse"
            var w = Math.max(1e-6, box[2] - box[0])
            var h = Math.max(1e-6, box[3] - box[1])
            var gt = parseTransform(gradAttr(g, "gradientTransform") or "")
            var res
            if tag == "lineargradient":
                var x1 = len(gradAttr(g, "x1"), 1 if obb else vw, 0)
                var y1 = len(gradAttr(g, "y1"), 1 if obb else vh, 0)
                var x2 = len(gradAttr(g, "x2"), 1 if obb else vw, 1 if obb else vw)
                var y2 = len(gradAttr(g, "y2"), 1 if obb else vh, 0)
                var dx
                var dy
                if regex(r"%$", "").test(gradAttr(g, "x2") or ""):
                    x2 = parseFloat(gradAttr(g, "x2")) / 100 * (1 if obb else vw)
                if obb:
                    var p1 = ap(gt, x1, y1)
                    var p2 = ap(gt, x2, y2)
                    dx = (p2[0] - p1[0]) * w
                    dy = (p2[1] - p1[1]) * h
                else:
                    var q1 = ap(mul(m, gt), x1, y1)
                    var q2 = ap(mul(m, gt), x2, y2)
                    dx = q2[0] - q1[0]
                    dy = q2[1] - q1[1]
                if not dx and not dy:
                    dx = 1
                var ang = Math.round((Math.atan2(dx, -dy) * 180 / Math.PI % 360 + 360) % 360)
                res = {"a": ang, "c1": stops[0][1], "c2": stops[stops.length - 1][1], "stops": stops}
            else:
                var cx = len(gradAttr(g, "cx"), 1 if obb else vw, 0.5 if obb else vw / 2)
                var cy = len(gradAttr(g, "cy"), 1 if obb else vh, 0.5 if obb else vh / 2)
                var r = len(gradAttr(g, "r"), 1 if obb else Math.hypot(vw, vh) / Math.SQRT2, 0.5 if obb else Math.hypot(vw, vh) / Math.SQRT2 / 2)
                var p0
                var p1
                var rr
                if regex(r"%$", "").test(gradAttr(g, "cx") or ""):
                    cx = parseFloat(gradAttr(g, "cx")) / 100 * (1 if obb else vw)
                if regex(r"%$", "").test(gradAttr(g, "cy") or ""):
                    cy = parseFloat(gradAttr(g, "cy")) / 100 * (1 if obb else vh)
                if regex(r"%$", "").test(gradAttr(g, "r") or ""):
                    r = parseFloat(gradAttr(g, "r")) / 100 * (1 if obb else Math.hypot(vw, vh) / Math.SQRT2)
                if obb:
                    var c0 = ap(gt, cx, cy)
                    p0 = [c0[0], c0[1]]
                    p1 = [c0[0] + r, c0[1]]
                    rr = h / w
                else:
                    var c1p = ap(mul(m, gt), cx, cy)
                    var sc2 = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) or 1
                    var rp = r * sc2
                    p0 = [(c1p[0] - box[0]) / w, (c1p[1] - box[1]) / h]
                    p1 = [p0[0] + rp / w, p0[1]]
                    rr = 1
                res = {"kind": "radial", "a": 135, "c1": stops[0][1], "c2": stops[stops.length - 1][1], "stops": stops, "p0": p0, "p1": p1, "rr": +rr.toFixed(4)}
            if gradAttr(g, "spreadMethod") and gradAttr(g, "spreadMethod") != "pad":
                skip("gradient repeats became plain gradients")
            return res
        return colorOf(val, alpha)
    def map_f(f):
        return f[0]
    fonts = (PL.FONTS or []).map(map_f)
    def fontOf(fam):
        def map_s_4(s):
            return s.replace(regex("[\"']", "g"), "").trim()
        parts = String(fam or "").split(",").map(map_s_4)
        cfor var i = 0; i < parts.length; i += 1:
            def keep_f(f):
                return f.toLowerCase() == parts[i].toLowerCase()
            var hit = fonts.filter(keep_f)[0]
            if hit:
                return hit
            if regex(r"^(serif|georgia|times)", "i").test(parts[i]):
                return "Georgia"
            if regex(r"^(monospace|courier)", "i").test(parts[i]):
                return "Courier"
        return "Inter"
    mctx = None
    def measure(text, size, bold, italic, font):
        if not mctx:
            mctx = document.createElement("canvas").getContext("2d")
        mctx.font = ("italic " if italic else "") + ("700 " if bold else "400 ") + size + "px " + (PL.fontStack and PL.fontStack(font) or "Inter, sans-serif")
        return mctx.measureText(text).width
    def dashOf(s, k):
        v = s["stroke-dasharray"]
        if not v or v == "none":
            return None
        a = nums(v)
        return ("dotted" if a[0] <= (parseFloat(s["stroke-width"]) or 1) * 1.2 else "dashed") if a.length else None
    # the walk
    def emit(e, gid):
        if (count++) > MAX:
            skip("shapes past the first " + MAX)
            return
        if gid:
            e.g = gid
        out.push(e)
    def newGroup(n, parent):
        id = uid()
        if parent:
            gp[id] = parent
        nm = n.getAttribute("inkscape:label") or n.getAttribute("id")
        if nm:
            gn[id] = nm.slice(0, 40)
        return id
    def fillStroke(e, s, box, m, op, node):
        fo = parseFloat(s["fill-opacity"]) if s["fill-opacity"] != None else 1
        so = parseFloat(s["stroke-opacity"]) if s["stroke-opacity"] != None else 1
        ink = colorOf(s.color) if s.color else "#000000"
        fv = "#000000" if s.fill == None else s.fill
        fill = paintOf(fv, fo, box, m, ink)
        stroke = paintOf(s.stroke, so, box, m, ink)
        scl = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) or 1
        sw = len(s["stroke-width"], vw, 1) * scl if stroke else 0
        e.fill = fill
        e.stroke = stroke if stroke and typeof(stroke) == "string" else (stroke.c1 if stroke else None)
        e.sw = Math.max(0.1, +sw.toFixed(2)) if e.stroke else 0
        dsh = dashOf(s)
        if dsh and e.stroke:
            e.dash = dsh
        if op < 1:
            e.opacity = +op.toFixed(3)
        nm = node.getAttribute("inkscape:label") or node.getAttribute("id")
        if nm:
            e.name = nm.slice(0, 40)
        return e
    def shapeEl(n, s, m, op, gid):
        tag = n.nodeName.toLowerCase()
        a = m[0]
        b = m[1]
        c = m[2]
        d = m[3]
        sx = Math.hypot(a, b)
        sy = Math.hypot(c, d)
        det = a * d - b * c
        skew = (a * c + b * d) / (sx * sy) if sx and sy else 1
        native = Math.abs(skew) < 1e-3 and det > 0
        rot = Math.atan2(b, a) * 180 / Math.PI
        def fn_k(k, dflt):
            return len(n.getAttribute(k), vw if k == "x" or k == "width" or k == "cx" or k == "rx" else vh, dflt)
        f = fn_k
        if tag == "rect":
            var x = f("x", 0)
            var y = f("y", 0)
            var w = f("width", 0)
            var h = f("height", 0)
            if not (w > 0 and h > 0):
                return
            var rx = f("rx", 0) if n.getAttribute("rx") != None else None
            var ry = f("ry", 0) if n.getAttribute("ry") != None else None
            if rx == None:
                rx = ry or 0
            if ry == None:
                ry = rx
            if native and Math.abs(rx * sx - ry * sy) < 0.01:
                var ce = ap(m, x + w / 2, y + h / 2)
                var W2 = w * sx
                var H2 = h * sy
                var e = PL.T.shape("round" if rx else "rect", ce[0] - W2 / 2, ce[1] - H2 / 2, W2, H2, None, {"rot": +rot.toFixed(3), "radius": +Math.min(rx * sx, W2 / 2, H2 / 2).toFixed(2)})
                var bx = [ce[0] - W2 / 2, ce[1] - H2 / 2, ce[0] + W2 / 2, ce[1] + H2 / 2]
                fillStroke(e, s, bx, m, op, n)
                if not rot:
                    pass
                emit(e, gid)
                return
            pathEl(n, s, m, op, gid, [rectSub(x, y, w, h, rx, ry)])
            return
        if tag == "circle" or tag == "ellipse":
            var cx = f("cx", 0)
            var cy = f("cy", 0)
            var rx2 = f("r", 0) if tag == "circle" else f("rx", 0)
            var ry2 = rx2 if tag == "circle" else f("ry", 0)
            if not (rx2 > 0 and ry2 > 0):
                return
            if native:
                var cc2 = ap(m, cx, cy)
                var W3 = 2 * rx2 * sx
                var H3 = 2 * ry2 * sy
                var e2 = PL.T.shape("circle", cc2[0] - W3 / 2, cc2[1] - H3 / 2, W3, H3, None, {"rot": +rot.toFixed(3)})
                fillStroke(e2, s, [cc2[0] - W3 / 2, cc2[1] - H3 / 2, cc2[0] + W3 / 2, cc2[1] + H3 / 2], m, op, n)
                emit(e2, gid)
                return
            pathEl(n, s, m, op, gid, [ellipseSub(cx, cy, rx2, ry2)])
            return
        var subs
        if tag == "line":
            subs = [{"nodes": [node(f("x1", 0), f("y1", 0)), node(f("x2", 0), f("y2", 0))], "closed": False}]
        elif tag == "polyline" or tag == "polygon":
            var pts = nums(n.getAttribute("points"))
            var nn = []
            cfor var i = 0; i + 1 < pts.length; i += 2:
                nn.push(node(pts[i], pts[i + 1]))
            if nn.length < 2:
                return
            subs = [{"nodes": nn, "closed": tag == "polygon"}]
        else:
            subs = pathSubs(n.getAttribute("d"))
        if subs.length:
            pathEl(n, s, m, op, gid, subs)
    def pathEl(n, s, m, op, gid, subsLocal):
        def map_q_3(q):
            return xform(q, m)
        subs = subsLocal.map(map_q_3)
        hasFill = not s.fill == "none" and not (s.fill == None and False)
        fillOn = s.fill != "none" and s.fill != "transparent"
        if fillOn:
            def each_q_2(q):
                if q.nodes.length > 2:
                    q.closed = True
            subs.forEach(each_q_2)
        bb = boundsOf(subs)
        x1 = bb[0]
        y1 = bb[1]
        w = bb[2] - bb[0]
        h = bb[3] - bb[1]
        if w < 0.01:
            x1 -= 0.5
            w = 1
        if h < 0.01:
            y1 -= 0.5
            h = 1
        def all_q(q):
            return q.closed
        allClosed = subs.every(all_q)
        if subs.length > 1 and fillOn and allClosed:
            def map_q_4(q):
                return pnOf(q, x1, y1, w, h)
            var e = PL.T.shape("compound", x1, y1, w, h, None, {"subs": subs.map(map_q_4), "open": False})
            fillStroke(e, s, [x1, y1, x1 + w, y1 + h], m, op, n)
            emit(e, gid)
            return
        def each_q_3(q):
            b2 = boundsOf([q])
            qx = b2[0]
            qy = b2[1]
            qw = b2[2] - b2[0]
            qh = b2[3] - b2[1]
            if qw < 0.01:
                qx -= 0.5
                qw = 1
            if qh < 0.01:
                qy -= 0.5
                qh = 1
            e2 = PL.T.shape("path", qx, qy, qw, qh, None, {"pn": pnOf(q, qx, qy, qw, qh), "open": not q.closed})
            fillStroke(e2, s, [qx, qy, qx + qw, qy + qh], m, op, n)
            if e2.open:
                e2.fill = None
            emit(e2, gid)
        subs.forEach(each_q_3)
    def textEl(n, s, m, op, gid):
        size = len(s["font-size"], vh, 16)
        scl = Math.sqrt(Math.abs(m[0] * m[3] - m[1] * m[2])) or 1
        px = size * scl
        lines = []
        cur = ""
        firstY = None
        x0 = None
        y0 = None
        def fn_t(t):
            def call_fn_c_2(c):
                if c.nodeType == 3:
                    cur += c.textContent.replace(regex(r"\s+", "g"), " ")
                elif c.nodeType == 1 and regex(r"^(tspan|textpath|a)$", "i").test(c.nodeName):
                    var yy = c.getAttribute("y")
                    if yy != None and firstY != None and parseFloat(yy) != firstY and cur.trim():
                        lines.push(cur)
                        cur = ""
                    if yy != None and firstY == None:
                        firstY = parseFloat(yy)
                    if x0 == None and c.getAttribute("x") != None:
                        x0 = parseFloat(nums(c.getAttribute("x"))[0])
                    if y0 == None and yy != None:
                        y0 = parseFloat(nums(yy)[0])
                    walkT(c)
            [].forEach.call(t.childNodes, call_fn_c_2)
        walkT = fn_t
        ya = n.getAttribute("y")
        if ya != None:
            firstY = parseFloat(nums(ya)[0])
            y0 = firstY
        if n.getAttribute("x") != None:
            x0 = parseFloat(nums(n.getAttribute("x"))[0])
        walkT(n)
        lines.push(cur)
        def map_l(l):
            return l.trim()
        def keep_l(l, i, a):
            return l or i < a.length - 1
        lines = lines.map(map_l).filter(keep_l)
        var text = lines.join("\n").trim()
        if not text:
            return
        def map_l_2(l):
            return measure(l, px, bold, italic, font)
        bold = regex(r"bold|[6-9]00", "").test(s["font-weight"] or "")
        italic = regex(r"italic|oblique", "").test(s["font-style"] or "")
        font = fontOf(s["font-family"])
        widest = Math.max.apply(None, lines.map(map_l_2))
        w = Math.max(10, widest + 4)
        anchor = s["text-anchor"] or "start"
        p = ap(m, x0 or 0, y0 or 0)
        rot = Math.atan2(m[1], m[0]) * 180 / Math.PI
        h = px * 1.3 * lines.length
        left = p[0] - w / 2 if anchor == "middle" else (p[0] - w if anchor == "end" else p[0])
        e = PL.T.text(text, left, p[1] - px * 1.0, w, +px.toFixed(2), {"bold": bold, "italic": italic, "font": font, "align": "center" if anchor == "middle" else ("right" if anchor == "end" else "left"), "color": paintOf("#000" if s.fill == None else s.fill, parseFloat(s["fill-opacity"]) if s["fill-opacity"] != None else 1, [p[0], p[1], p[0] + w, p[1] + h], m, "#000") or "#000000", "rot": +rot.toFixed(3)})
        if typeof(e.color) != "string":
            e.color = e.color.c1 or "#000000"
        e.h = h
        if op < 1:
            e.opacity = +op.toFixed(3)
        emit(e, gid)
    def imageEl(n, s, m, op, gid):
        href = n.getAttribute("href") or n.getAttribute("xlink:href") or ""
        if not regex(r"^data:image\/", "i").test(href):
            skip("pictures that are not inside the file")
            return
        x = len(n.getAttribute("x"), vw, 0)
        y = len(n.getAttribute("y"), vh, 0)
        w = len(n.getAttribute("width"), vw, 0)
        h = len(n.getAttribute("height"), vh, 0)
        if not (w > 0 and h > 0):
            return
        sx = Math.hypot(m[0], m[1])
        sy = Math.hypot(m[2], m[3])
        ce = ap(m, x + w / 2, y + h / 2)
        id = uid()
        img[id] = href
        e = {"id": uid(), "type": "image", "img": id, "x": ce[0] - w * sx / 2, "y": ce[1] - h * sy / 2, "w": w * sx, "h": h * sy, "rot": +(Math.atan2(m[1], m[0]) * 180 / Math.PI).toFixed(3), "opacity": op, "radius": 0, "filter": None}
        emit(e, gid)
    def walk(n, m, inh, gid, op0, depth):
        if depth > 60 or n.nodeType != 1:
            return
        tag = n.nodeName.toLowerCase().replace(regex(r"^.*:", ""), "")
        if regex(r"^(defs|symbol|clippath|mask|marker|pattern|lineargradient|radialgradient|style|script|title|desc|metadata|filter|foreignobject|namedview)$", "").test(tag):
            return
        s = styleOf(n, inh)
        if s.display == "none" or s.visibility == "hidden":
            return
        tr = parseTransform(n.getAttribute("transform"))
        mm = mul(m, tr)
        op = op0 * (Math.max(0, Math.min(1, parseFloat(s.opacity))) if s.opacity != None else 1)
        if n.getAttribute("clip-path") or n.getAttribute("mask") or regex(r"clip-path|mask", "").test(n.getAttribute("style") or ""):
            skip("clips and masks were ignored")
        if n.getAttribute("filter"):
            skip("filters were ignored")
        if tag == "g" or tag == "a" or tag == "switch" or tag == "svg":
            var mx = mm
            if tag == "svg" and n != root:
                mx = mul(mm, [1, 0, 0, 1, len(n.getAttribute("x"), vw, 0), len(n.getAttribute("y"), vh, 0)])
            var gid2 = newGroup(n, gid) if tag == "g" and n.children.length else gid
            def call_fn_c_3(c):
                walk(c, mx, s, gid2, op, depth + 1)
            [].forEach.call(n.children, call_fn_c_3)
            return
        if tag == "use":
            var h = n.getAttribute("href") or n.getAttribute("xlink:href")
            var t = byId(h.slice(1)) if h and h[0] == "#" else None
            if not t:
                return
            var mu = mul(mm, [1, 0, 0, 1, len(n.getAttribute("x"), vw, 0), len(n.getAttribute("y"), vh, 0)])
            var gid3 = newGroup(n, gid)
            if t.nodeName.toLowerCase() == "symbol":
                def call_fn_c_4(c):
                    walk(c, mu, s, gid3, op, depth + 1)
                [].forEach.call(t.children, call_fn_c_4)
            else:
                walk(t, mu, s, gid3, op, depth + 1)
            return
        if tag == "text":
            textEl(n, s, mm, op, gid)
            return
        if tag == "image":
            imageEl(n, s, mm, op, gid)
            return
        if regex(r"^(rect|circle|ellipse|line|polyline|polygon|path)$", "").test(tag):
            shapeEl(n, s, mm, op, gid)
    inh0 = {}
    walk(root, m0, inh0, None, 1, 0)
    # wrap everything in one group (named after the file) and drop groups nobody lives in
    used = {}
    def each_e(e):
        g = e.g
        n = 0
        while g and (n++) < 60:
            used[g] = 1
            g = gp[g]
    out.forEach(each_e)
    def each_g(g):
        if not used[g]:
            del gp[g]
    Object.keys(gp).forEach(each_g)
    def each_g_2(g):
        if not used[g]:
            del gn[g]
    Object.keys(gn).forEach(each_g_2)
    rootG = None
    if out.length > 1:
        rootG = uid()
        def each_e_2(e):
            if not e.g:
                e.g = rootG
        out.forEach(each_e_2)
        def each_g_3(g):
            if not gp[g]:
                gp[g] = rootG
        Object.keys(used).forEach(each_g_3)
        gn[rootG] = (opt.name or "SVG").slice(0, 40)
    return {"w": Math.max(1, Math.round(W)), "h": Math.max(1, Math.round(H)), "els": out, "gp": gp, "gn": gn, "img": img, "skipped": skipped, "rootG": rootG}
# ---------- opening and importing ----------
def say(t):
    if X and X.toast:
        X.toast(t)
def notes(r):
    k = Object.keys(r.skipped)
    return " (" + k.join(", ") + ")" if k.length else ""
def openSvg(text, name):
    r = convert(text, {"name": name})
    k = Math.min(1, 6000 / Math.max(r.w, r.h))
    if k < 1:
        r = convert(text, {"name": name, "matrix": [k, 0, 0, k, 0, 0]})
        r.w = Math.round(r.w * k)
        r.h = Math.round(r.h * k)
    if not r.els.length:
        say("Nothing in that SVG could be turned into shapes!")
        return
    pg = PL.page(r.w, r.h, {"t": "solid", "c": "#ffffff"}, r.els)
    pg.gp = r.gp
    pg.gn = r.gn
    P.openDoc({"name": (name or "SVG").replace(regex(r"\.svg$", "i"), "").slice(0, 60) or "SVG", "pages": [pg], "cur": 0}, r.img)
    say("Opened " + (name or "the SVG") + " with " + r.els.length + " pieces!" + notes(r))
def importSvg(text, name):
    d = P.doc()
    pg = d.pages[d.cur]
    probe = convert(text, {"name": name})
    w = probe.w
    h = probe.h
    u = Math.max(w, h)
    pm = Math.min(pg.w, pg.h)
    k = 1
    if u > Math.max(pg.w, pg.h) * 0.8:
        k = Math.max(pg.w, pg.h) * 0.8 / u
    elif u < pm * 0.2:
        k = pm * 0.4 / u
    ox = (pg.w - w * k) / 2
    oy = (pg.h - h * k) / 2
    r = convert(text, {"name": name, "matrix": [k, 0, 0, k, ox, oy]})
    if not r.els.length:
        say("Nothing in that SVG could be turned into shapes!")
        return
    pg.gp = Object.assign(pg.gp or {}, r.gp)
    pg.gn = Object.assign(pg.gn or {}, r.gn)
    def each_id(id):
        P.IMG()[id] = r.img[id]
        PL.loadImg(id, r.img[id])
    Object.keys(r.img).forEach(each_id)
    def each_e_3(e):
        pg.els.push(e)
    r.els.forEach(each_e_3)
    P.drawPage()
    def map_e(e):
        return e.id
    P.select(r.els.map(map_e))
    P.commit()
    say("Imported " + (name or "the SVG") + " as a group of " + r.els.length + " pieces!" + notes(r))
def readFile(f, mode):
    fr = FileReader()
    def onload_2():
        try:
            (openSvg if mode == "open" else importSvg)(String(fr.result), f.name)
        except Exception as e:
            say(e.message or "That SVG did not work!")
    fr.onload = onload_2
    fr.readAsText(f)
input = None
def pick(mode):
    if not input:
        input = document.createElement("input")
        input.type = "file"
        input.accept = ".svg,image/svg+xml"
        input.hidden = True
        document.body.appendChild(input)
    input.value = ""
    def onchange_2():
        if input.files[0]:
            readFile(input.files[0], mode)
    input.onchange = onchange_2
    input.click()
window.PallySVG = {"convert": convert, "pick": pick, "openText": openSvg, "importText": importSvg}
# where the buttons live
def menu(a):
    html = "<h5>SVG</h5><p class=\"pro-none\" style=\"margin-top:0\">Pieces become normal Pally shapes, paths and text, and the file arrives as a group!</p><div class=\"pro-row\"><button class=\"pro-go\" id=\"svi\">Import into this design</button></div><div class=\"pro-row\"><button class=\"pro-go\" id=\"svo\">Open as a new design</button></div>"
    if X and X.open:
        def open_fn_p(p):
            def onclick_2():
                X.closePop and X.closePop()
                pick("import")
            p.querySelector("#svi").onclick = onclick_2
            def onclick_3():
                X.closePop and X.closePop()
                pick("open")
            p.querySelector("#svo").onclick = onclick_3
        X.open(a, html, open_fn_p)
if X and X.btn:
    X.btn("auto", "SVG", menu)
def on_drop(ev):
    f = ev.dataTransfer and ev.dataTransfer.files and ev.dataTransfer.files[0]
    if f and (regex(r"\.svg$", "i").test(f.name) or f.type == "image/svg+xml") and not $h():
        ev.preventDefault()
        ev.stopPropagation()
        readFile(f, "import")
document.addEventListener("drop", on_drop, True)
def $h():
    h = document.getElementById("home")
    return h and not h.hidden
def on_paste(ev):
    t = ev.target
    if t and (regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    txt = ev.clipboardData and ev.clipboardData.getData("text/plain")
    if txt and regex(r"^\s*(<\?xml[^>]*>\s*)?<svg[\s>]", "i").test(txt) and not $h():
        ev.preventDefault()
        ev.stopPropagation()
        try:
            importSvg(txt, "Pasted SVG")
        except Exception as e:
            say(e.message)
document.addEventListener("paste", on_paste, True)
ob = document.getElementById("open")
if ob:
    def on_click(ev):
        ev.stopImmediatePropagation()
        menu2(ob)
    ob.addEventListener("click", on_click, True)
def menu2(btn):
    r = btn.getBoundingClientRect()
    m = document.createElement("div")
    m.className = "ctxm"
    m.style.cssText = "position:fixed;z-index:99999;left:" + Math.min(r.left, innerWidth - 240) + "px;top:" + (r.bottom + 6) + "px;min-width:220px;padding:6px;border-radius:12px;background:var(--g3,#222);border:1px solid var(--g7,#444);display:grid;gap:2px"
    def fn_4():
        document.getElementById("openfile").click()
    def fn_5():
        pick("open")
    def fn_6():
        pick("import")
    def each_it(it):
        b = document.createElement("button")
        b.type = "button"
        b.textContent = it[0]
        b.style.cssText = "text-align:left;padding:9px 12px;border:0;border-radius:8px;background:transparent;color:inherit;font:inherit;cursor:pointer"
        def onmouseenter_2():
            b.style.background = "var(--g6,#333)"
        b.onmouseenter = onmouseenter_2
        def onmouseleave_2():
            b.style.background = "transparent"
        b.onmouseleave = onmouseleave_2
        def onclick_4():
            m.remove()
            it[1]()
        b.onclick = onclick_4
        m.appendChild(b)
    [["Open a design file", fn_4], ["Open an SVG as a new design", fn_5], ["Import an SVG into this design", fn_6]].forEach(each_it)
    document.body.appendChild(m)
    def later():
        js(r"""document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target)) { m.remove(); document.removeEventListener('pointerdown', off, true); } }, true);""")
    setTimeout(later, 0)
