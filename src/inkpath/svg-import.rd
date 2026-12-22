# radix: js wrap
# =====================================================================
# Inkpath SVG import! Open an .svg and every shape becomes a REAL,
# editable Inkpath shape: rectangles, circles, ellipses and lines stay
# themselves (when nothing rotates or skews them), and paths, polygons,
# polylines and anything transformed become Bézier paths with every
# node and handle in place. Fills, strokes, opacity and gradients come
# along, shapes with holes (like an "O") become Exclude groups, <use>
# copies are expanded, and text stays text!
# The SVG is read inside a sandboxed frame with no scripts, so its own
# styles and scripts never touch Inkpath.
# =====================================================================
js("'use strict'")
if (typeof(objects)) == "undefined":
    return
NS = "http://www.w3.org/2000/svg"
XL = "http://www.w3.org/1999/xlink"
# ---------- Matrices ----------
apply = lambda m, x, y: {"x": ((m.a * x) + (m.c * y)) + m.e, "y": ((m.b * x) + (m.d * y)) + m.f}
axisAligned = lambda m: (Math.abs(m.b) < 1e-9) and (Math.abs(m.c) < 1e-9)
scaleOf = lambda m: Math.sqrt(Math.abs((m.a * m.d) - (m.b * m.c))) or 1
# ---------- Path data: every command becomes cubic segments ----------
# A subpath is { x, y, segs: [[c1x, c1y, c2x, c2y, x, y], ...], closed }
def parsePath(d):
    s = String(d or "")
    i = 0
    @arrow
    def _cb03tm_1():
        while (i < s.length) and regex("[\\s,]", "").test(s[i]):
            i += 1
    skip = _cb03tm_1
    @arrow
    def _cb03tm_2():
        skip()
        m = regex("^[-+]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][-+]?\\d+)?", "").exec(s.slice(i))
        if not m:
            return None
        i += m[0].length
        return parseFloat(m[0])
    num = _cb03tm_2
    @arrow
    def _cb03tm_3():
        skip()
        c = s[i]
        if (c == "0") or (c == "1"):
            i += 1
            return c == "1"
        return None
    flag = _cb03tm_3
    subs = []
    cur = None
    x = 0
    y = 0
    sx = 0
    sy = 0
    cmd = ""
    lc = None
    lq = None
    @arrow
    def _cb03tm_4(nx, ny):
        cur.segs.push([x, y, nx, ny, nx, ny])
        x = nx
        y = ny
    line = _cb03tm_4
    while True:
        skip()
        if i >= s.length:
            break
        if regex("[a-zA-Z]", "").test(s[i]):
            js(r"""cmd = s[i++];""")
        elif not cmd:
            break
        const rel = cmd == cmd.toLowerCase()
        const C = cmd.toUpperCase()
        const ox = x if rel else 0
        const oy = y if rel else 0
        if C == "Z":
            if cur:
                if Math.hypot(x - sx, y - sy) > 1e-9:
                    line(sx, sy)
                cur.closed = True
                x = sx
                y = sy
            cur = None
            lc = lq = None
            cmd = ""
            continue
        if (not cur) and (C != "M"):
            cur = {"x": x, "y": y, "segs": [], "closed": False}
            subs.push(cur)
            sx = x
            sy = y
        if C == "M":
            const a = num()
            const b = num()
            if (a is null) or (b is null):
                break
            x = ox + a
            y = oy + b
            sx = x
            sy = y
            cur = {"x": x, "y": y, "segs": [], "closed": False}
            subs.push(cur)
            cmd = "l" if rel else "L"
            lc = lq = None
            continue
        if C == "L":
            const a = num()
            const b = num()
            if (a is null) or (b is null):
                break
            line(ox + a, oy + b)
            lc = lq = None
        elif C == "H":
            const a = num()
            if a is null:
                break
            line((x if rel else 0) + a, y)
            lc = lq = None
        elif C == "V":
            const a = num()
            if a is null:
                break
            line(x, (y if rel else 0) + a)
            lc = lq = None
        elif (C == "C") or (C == "S"):
            let c1x
            let c1y
            if C == "C":
                c1x = num()
                c1y = num()
                if c1y is null:
                    break
                c1x += ox
                c1y += oy
            else:
                c1x = ((2 * x) - lc[0]) if lc else x
                c1y = ((2 * y) - lc[1]) if lc else y
            let c2x = num()
            let c2y = num()
            let ex = num()
            let ey = num()
            if ey is null:
                break
            c2x += ox
            c2y += oy
            ex += ox
            ey += oy
            cur.segs.push([c1x, c1y, c2x, c2y, ex, ey])
            lc = [c2x, c2y]
            lq = None
            x = ex
            y = ey
        elif (C == "Q") or (C == "T"):
            let qx
            let qy
            if C == "Q":
                qx = num()
                qy = num()
                if qy is null:
                    break
                qx += ox
                qy += oy
            else:
                qx = ((2 * x) - lq[0]) if lq else x
                qy = ((2 * y) - lq[1]) if lq else y
            let ex = num()
            let ey = num()
            if ey is null:
                break
            ex += ox
            ey += oy
            cur.segs.push([x + ((2 / 3) * (qx - x)), y + ((2 / 3) * (qy - y)), ex + ((2 / 3) * (qx - ex)), ey + ((2 / 3) * (qy - ey)), ex, ey])
            lq = [qx, qy]
            lc = None
            x = ex
            y = ey
        elif C == "A":
            const rx = num()
            const ry = num()
            const rot = num()
            const large = flag()
            const sweep = flag()
            let ex = num()
            let ey = num()
            if ((ey is null) or (large is null)) or (sweep is null):
                break
            ex += ox
            ey += oy
            arcTo(cur.segs, x, y, rx, ry, rot, large, sweep, ex, ey)
            x = ex
            y = ey
            lc = lq = None
        else:
            break
    return subs.filter(lambda p: p.segs.length)
# An elliptical arc as cubics (each at most a quarter turn)
def arcTo(out, x1, y1, rx, ry, rotDeg, large, sweep, x2, y2):
    if Math.hypot(x2 - x1, y2 - y1) < 1e-9:
        return
    rx = Math.abs(rx)
    ry = Math.abs(ry)
    if (not rx) or (not ry):
        out.push([x1, y1, x2, y2, x2, y2])
        return
    phi = (rotDeg * Math.PI) / 180
    cp = Math.cos(phi)
    sp = Math.sin(phi)
    dx = (x1 - x2) / 2
    dy = (y1 - y2) / 2
    px = (cp * dx) + (sp * dy)
    py = ((-sp) * dx) + (cp * dy)
    lam = ((px * px) / (rx * rx)) + ((py * py) / (ry * ry))
    if lam > 1:
        rx *= Math.sqrt(lam)
        ry *= Math.sqrt(lam)
    num = ((((rx * rx) * ry) * ry) - (((rx * rx) * py) * py)) - (((ry * ry) * px) * px)
    k = Math.sqrt(Math.max(0, num / ((((rx * rx) * py) * py) + (((ry * ry) * px) * px))))
    if large == sweep:
        k = -k
    cxp = ((k * rx) * py) / ry
    cyp = (((-k) * ry) * px) / rx
    cx = ((cp * cxp) - (sp * cyp)) + ((x1 + x2) / 2)
    cy = ((sp * cxp) + (cp * cyp)) + ((y1 + y2) / 2)
    @arrow
    def _cb03tm_5(ux, uy, vx, vy):
        const a = Math.atan2((ux * vy) - (uy * vx), (ux * vx) + (uy * vy))
        return a
    ang = _cb03tm_5
    t1 = ang(1, 0, (px - cxp) / rx, (py - cyp) / ry)
    dt = ang((px - cxp) / rx, (py - cyp) / ry, ((-px) - cxp) / rx, ((-py) - cyp) / ry)
    if (not sweep) and (dt > 0):
        dt -= 2 * Math.PI
    if sweep and (dt < 0):
        dt += 2 * Math.PI
    n = Math.max(1, Math.ceil((Math.abs(dt) / (Math.PI / 2)) - 1e-9))
    step = dt / n
    h = (4 / 3) * Math.tan(step / 4)
    pt = lambda t: {"x": (cx + ((rx * Math.cos(t)) * cp)) - ((ry * Math.sin(t)) * sp), "y": (cy + ((rx * Math.cos(t)) * sp)) + ((ry * Math.sin(t)) * cp)}
    dv = lambda t: {"x": (((-rx) * Math.sin(t)) * cp) - ((ry * Math.cos(t)) * sp), "y": (((-rx) * Math.sin(t)) * sp) + ((ry * Math.cos(t)) * cp)}
    cfor let j = 0; j < n; j += 1:
        const a = t1 + (j * step)
        const b = a + step
        const p0 = pt(a)
        const p1 = pt(b)
        const d0 = dv(a)
        const d1 = dv(b)
        out.push([p0.x + (h * d0.x), p0.y + (h * d0.y), p1.x - (h * d1.x), p1.y - (h * d1.y), x2 if (j == (n - 1)) else p1.x, y2 if (j == (n - 1)) else p1.y])
# A subpath (already in drawing coordinates) as Inkpath nodes
def subToNodes(p):
    nodes = [{"x": p.x, "y": p.y, "cx1": p.x, "cy1": p.y, "cx2": p.segs[0][0], "cy2": p.segs[0][1]}]
    @arrow
    def _cb03tm_6(g, k):
        nx = p.segs[k + 1]
        nodes.push({"x": g[4], "y": g[5], "cx1": g[2], "cy1": g[3], "cx2": nx[0] if nx else g[4], "cy2": nx[1] if nx else g[5]})
    p.segs.forEach(_cb03tm_6)
    if p.closed:
        # the closing node is a copy of the first one (Inkpath's closed loops), with the curve coming in kept
        const first = nodes[0]
        const last = nodes[nodes.length - 1]
        first.cx1 = last.cx1
        first.cy1 = last.cy1
        last.cx2 = first.cx2
        last.cy2 = first.cy2
    return nodes
@arrow
def _cb03tm_7(p, m):
    s = apply(m, p.x, p.y)
    @arrow
    def _cb03tm_8(g):
        a = apply(m, g[0], g[1])
        b = apply(m, g[2], g[3])
        c = apply(m, g[4], g[5])
        return [a.x, a.y, b.x, b.y, c.x, c.y]
    return {"x": s.x, "y": s.y, "closed": p.closed, "segs": p.segs.map(_cb03tm_8)}
mapSub = _cb03tm_7
# ---------- Paint ----------
def hex8(css, alphaMul):
    m = regex("rgba?\\(([^)]+)\\)", "i").exec(String(css or ""))
    if not m:
        return None
    p = m[1].split(regex("[\\s,\\/]+", "")).filter(Boolean).map(parseFloat)
    a = (p[3] if (p.length > 3) else 1) * (1 if (alphaMul == undefined) else alphaMul)
    return rgbaToHex8(Math.round(p[0]), Math.round(p[1]), Math.round(p[2]), Math.max(0, Math.min(1, a)))
@arrow
def _cb03tm_9(v, dflt):
    if (v is null) or (v == ""):
        return dflt
    n = parseFloat(v)
    return (n / 100) if regex("%$", "").test(String(v).trim()) else n
frac = _cb03tm_9
# A gradient, following href="#other" for stops and attributes
def gradientOf(doc, id, win):
    g = doc.getElementById(id)
    if (not g) or (not regex("Gradient$", "").test(g.localName)):
        return None
    chain = []
    cfor let k = 0; g and (k < 8); k += 1:
        chain.push(g)
        const h = g.getAttribute("href") or g.getAttributeNS(XL, "href")
        g = doc.getElementById(h.slice(1)) if (h and (h[0] == "#")) else None
    @arrow
    def _cb03tm_10(n):
        for e in chain:
            if e.hasAttribute(n):
                return e.getAttribute(n)
        return None
    attr = _cb03tm_10
    holder = chain.find(lambda e: e.querySelector("stop"))
    @arrow
    def _cb03tm_11(st):
        cs = win.getComputedStyle(st)
        return {"o": Math.max(0, Math.min(1, frac(st.getAttribute("offset"), 0))), "c": hex8(cs.stopColor, parseFloat(cs.stopOpacity)) or "#000000ff"}
    stops = Array.from(holder.querySelectorAll("stop")).map(_cb03tm_11) if holder else []
    return {"kind": "radial" if (chain[0].localName == "radialGradient") else "linear", "stops": stops, "x1": frac(attr("x1"), 0), "y1": frac(attr("y1"), 0), "x2": frac(attr("x2"), 1), "y2": frac(attr("y2"), 0)}
# fill/stroke: { type, color, stops, angle, scale }
def paintOf(value, opacity, doc, win):
    v = String(value or "none").trim()
    if v == "none":
        return {"type": "none"}
    u = regex("url\\(\\s*[\"']?#([^\"')]+)[\"']?\\s*\\)", "").exec(v)
    if u:
        const g = gradientOf(doc, u[1], win)
        if g and (g.stops.length >= 2):
            const stops = g.stops.map(lambda st: {"o": st.o, "c": rgbaToHex8(*hexRgb(st.c), (parseInt(st.c.slice(7, 9), 16) / 255) * opacity)})
            const dx = g.x2 - g.x1
            const dy = g.y2 - g.y1
            return {"type": g.kind, "stops": stops, "color": stops[0].c, "color2": stops[stops.length - 1].c, "angle": Math.round((Math.atan2(dy, dx) * 180) / Math.PI), "scale": Math.round(Math.max(0.1, Math.hypot(dx, dy)) * 1000) / 1000}
        if g and (g.stops.length == 1):
            return {"type": "color", "color": g.stops[0].c}
        # (a pattern or a missing gradient: its fallback color, or a gray)
        const fb = v.replace(regex("url\\([^)]*\\)", ""), "").trim()
        return {"type": "color", "color": hex8(fb, opacity) or rgbaToHex8(136, 136, 136, opacity)}
    c = hex8(v, opacity)
    return {"type": "color", "color": c} if c else {"type": "none"}
hexRgb = lambda h: [parseInt(h.slice(1, 3), 16), parseInt(h.slice(3, 5), 16), parseInt(h.slice(5, 7), 16)]
def styleOf(el, win, doc, m):
    cs = win.getComputedStyle(el)
    op = 1
    cfor let e = el; (e and (e.nodeType == 1)) and (e.localName != "svg"); e = e.parentNode:
        op *= parseFloat(win.getComputedStyle(e).opacity) or 0
    f = paintOf(cs.fill, parseFloat(cs.fillOpacity), doc, win)
    s = paintOf(cs.stroke, parseFloat(cs.strokeOpacity), doc, win)
    sw = (parseFloat(cs.strokeWidth) or 0) * scaleOf(m)
    out = {"fillType": f.type, "fill": f.color or "#000000ff", "fill2": (f.color2 or f.color) or "#000000ff", "fillAngle": f.angle or 0, "strokeType": "none" if ((s.type == "none") or (not (sw > 0))) else s.type, "stroke": s.color or "#000000ff", "stroke2": (s.color2 or s.color) or "#000000ff", "strokeAngle": s.angle or 0, "strokeWidth": Math.round(sw * 100) / 100, "opacity": Math.round(op * 1000) / 1000, "blur": 0, "rotation": 0, "rx": 0}
    # line caps and joins, miter limit, dashes, fill rule, blend mode and paint order
    sc = scaleOf(m)
    if cs.strokeLinecap and (cs.strokeLinecap != "butt"):
        out.linecap = cs.strokeLinecap
    if (cs.strokeLinejoin and (cs.strokeLinejoin != "miter")) and regex("^(round|bevel)$", "").test(cs.strokeLinejoin):
        out.linejoin = cs.strokeLinejoin
    ml = parseFloat(cs.strokeMiterlimit)
    if ml and (ml != 4):
        out.miterlimit = ml
    da = String(cs.strokeDasharray or "none")
    if (da != "none") and (out.strokeType != "none"):
        const parts = da.split(regex("[\\s,]+", "")).map(lambda v: parseFloat(v)).filter(lambda v: isFinite(v) and (v >= 0))
        if parts.length and parts.some(lambda v: v > 0):
            out.dashPreset = "custom"
            out.dashCustom = parts.map(lambda v: Math.round((v * sc) * 100) / 100).join(" ")
            const off = parseFloat(cs.strokeDashoffset)
            if off:
                out.dashOffset = Math.round((off * sc) * 100) / 100
    if cs.fillRule == "evenodd":
        out.fillRule = "evenodd"
    if cs.mixBlendMode and (cs.mixBlendMode != "normal"):
        out.blend = cs.mixBlendMode
    if regex("^stroke", "").test(cs.paintOrder or ""):
        out.paintOrder = "stroke"
    if f.stops:
        out.fillStops = f.stops
        if f.scale != 1:
            out.fillScale = f.scale
    if s.stops:
        out.strokeStops = s.stops
    return out
# ---------- Elements to shapes ----------
@arrow
def _cb03tm_12(el, n):
    v = parseFloat(el.getAttribute(n))
    return v if isFinite(v) else 0
len = _cb03tm_12
def pathFromSubs(subs, st):
    paths = subs.map(lambda p: Object.assign({"type": "path", "pathMode": "bezier", "nodes": subToNodes(p)}, JSON.parse(JSON.stringify(st))))
    if paths.length < 2:
        return paths
    # several pieces: filled ones combine as Exclude (holes stay holes!); outlines stay separate paths
    if st.fillType == "none":
        return paths
    acc = {"type": "boolean", "op": "exclude", "children": [paths[0], paths[1]], "opacity": 1, "rotation": 0, "blur": 0}
    cfor let k = 2; k < paths.length; k += 1:
        acc = {"type": "boolean", "op": "exclude", "children": [acc, paths[k]], "opacity": 1, "rotation": 0, "blur": 0}
    return [acc]
def rectD(x, y, w, h, rx, ry):
    if not ((rx > 0) or (ry > 0)):
        return f"M{x} {y}H{x + w}V{y + h}H{x}Z"
    rx = Math.min(rx or ry, w / 2)
    ry = Math.min(ry or rx, h / 2)
    return f"M{x + rx} {y}H{(x + w) - rx}A{rx} {ry} 0 0 1 {x + w} {y + ry}V{(y + h) - ry}A{rx} {ry} 0 0 1 {(x + w) - rx} {y + h}H{x + rx}A{rx} {ry} 0 0 1 {x} {(y + h) - ry}V{y + ry}A{rx} {ry} 0 0 1 {x + rx} {y}Z"
ellipseD = lambda cx, cy, rx, ry: f"M{cx + rx} {cy}A{rx} {ry} 0 1 1 {cx - rx} {cy}A{rx} {ry} 0 1 1 {cx + rx} {cy}Z"
def shapesOf(el, m, st, win):
    t = el.localName
    asPath = lambda d: pathFromSubs(parsePath(d).map(lambda p: mapSub(p, m)), st)
    if t == "path":
        return asPath(el.getAttribute("d"))
    if t == "rect":
        const x = len(el, "x")
        const y = len(el, "y")
        const w = len(el, "width")
        const h = len(el, "height")
        if not ((w > 0) and (h > 0)):
            return []
        const rx = len(el, "rx")
        const ry = len(el, "ry")
        if axisAligned(m):
            const p = apply(m, x, y)
            const q = apply(m, x + w, y + h)
            return [Object.assign({}, st, {"type": "rect", "x": Math.min(p.x, q.x), "y": Math.min(p.y, q.y), "width": Math.abs(q.x - p.x), "height": Math.abs(q.y - p.y), "rx": (rx or ry) * Math.min(Math.abs(m.a), Math.abs(m.d))})]
        return asPath(rectD(x, y, w, h, rx, ry))
    if (t == "circle") or (t == "ellipse"):
        const cx = len(el, "cx")
        const cy = len(el, "cy")
        const rx = len(el, "r") if (t == "circle") else len(el, "rx")
        const ry = len(el, "r") if (t == "circle") else len(el, "ry")
        if not ((rx > 0) and (ry > 0)):
            return []
        if axisAligned(m):
            const c = apply(m, cx, cy)
            const ax = rx * Math.abs(m.a)
            const ay = ry * Math.abs(m.d)
            if Math.abs(ax - ay) < 1e-6:
                return [Object.assign({}, st, {"type": "circle", "cx": c.x, "cy": c.y, "r": ax})]
            return [Object.assign({}, st, {"type": "ellipse", "cx": c.x, "cy": c.y, "rx": ax, "ry": ay})]
        return asPath(ellipseD(cx, cy, rx, ry))
    if t == "line":
        const p = apply(m, len(el, "x1"), len(el, "y1"))
        const q = apply(m, len(el, "x2"), len(el, "y2"))
        return [Object.assign({}, st, {"type": "line", "x1": p.x, "y1": p.y, "x2": q.x, "y2": q.y, "fillType": "none"})]
    if (t == "polyline") or (t == "polygon"):
        const n = (el.getAttribute("points") or "").trim().split(regex("[\\s,]+", "")).map(parseFloat).filter(isFinite)
        if n.length < 4:
            return []
        let d = (("M" + n[0]) + " ") + n[1]
        cfor let k = 2; (k + 1) < n.length; k += 2:
            d += (("L" + n[k]) + " ") + n[k + 1]
        return asPath(d + ("Z" if (t == "polygon") else ""))
    if t == "image":
        const href = ((el.getAttribute("href") or el.getAttributeNS(XL, "href")) or "").trim()
        const w = len(el, "width")
        const h = len(el, "height")
        if ((not regex("^data:image\\/", "i").test(href)) or (not ((w > 0) and (h > 0)))) or (not axisAligned(m)):
            return []
        const p = apply(m, len(el, "x"), len(el, "y"))
        const q = apply(m, len(el, "x") + w, len(el, "y") + h)
        const par = (el.getAttribute("preserveAspectRatio") or "xMidYMid meet").trim()
        return [{"type": "image", "x": Math.min(p.x, q.x), "y": Math.min(p.y, q.y), "width": Math.abs(q.x - p.x), "height": Math.abs(q.y - p.y), "href": href, "aspect": "none" if (par == "none") else par, "opacity": st.opacity, "rotation": 0, "blur": 0}]
    if t == "text":
        const text = (el.textContent or "").replace(regex("\\s+", "g"), " ").trim()
        if not text:
            return []
        const cs = win.getComputedStyle(el)
        const first = el.querySelector("tspan[x], tspan[y]")
        const x = (parseFloat(el.getAttribute("x")) or (parseFloat(first.getAttribute("x")) if first else 0)) or 0
        const y = (parseFloat(el.getAttribute("y")) or (parseFloat(first.getAttribute("y")) if first else 0)) or 0
        const p = apply(m, x, y)
        const anchor = "middle" if (cs.textAnchor == "middle") else ("end" if (cs.textAnchor == "end") else "start")
        return [Object.assign({}, st, {"type": "text", "text": text, "x": p.x, "y": p.y, "fontSize": Math.max(1, Math.round((parseFloat(cs.fontSize) or 16) * scaleOf(m))), "fontFamily": cs.fontFamily or "JetBrains Mono", "fontWeight": cs.fontWeight or "normal", "fontStyle": "italic" if (cs.fontStyle == "italic") else "normal", "underline": regex("underline", "").test((cs.textDecoration or cs.textDecorationLine) or "") or undefined, "strike": regex("line-through", "").test((cs.textDecoration or cs.textDecorationLine) or "") or undefined, "letterSpacing": parseFloat(cs.letterSpacing) or undefined, "textAlign": anchor, "strokeType": "none" if (st.strokeType == "none") else st.strokeType})]
    return []
# ---------- Reading the file ----------
SKIP_IN = "defs, clipPath, mask, pattern, marker, symbol, linearGradient, radialGradient, filter, metadata, title, desc"
SHAPES = "path, rect, circle, ellipse, line, polyline, polygon, text, image"
def sanitize(root):
    root.querySelectorAll("script, foreignObject, iframe, object, embed, audio, video, animate, animateTransform, animateMotion, set").forEach(lambda e: e.remove())
    @arrow
    def _cb03tm_13(e):
        @arrow
        def _cb03tm_14(a):
            if regex("^on", "i").test(a.name):
                e.removeAttribute(a.name)
            elif (regex("href$", "i").test(a.name) and (not regex("^#", "").test(a.value.trim()))) and (not ((e.localName == "image") and regex("^data:image\\/(png|jpe?g|gif|webp|svg\\+xml)[;,]", "i").test(a.value.trim()))):
                e.removeAttributeNode(a)
        Array.from(e.attributes).forEach(_cb03tm_14)
    [root].concat(Array.from(root.querySelectorAll("*"))).forEach(_cb03tm_13)
    @arrow
    def _cb03tm_15(s):
        s.textContent = s.textContent.replace(regex("@import[^;]*;?", "gi"), "").replace(regex("url\\(\\s*[\"']?(?!#)[^)]*\\)", "gi"), "none")
    root.querySelectorAll("style").forEach(_cb03tm_15)
# <use href="#a"> becomes a copy of #a, so its shapes are real shapes
def expandUses(doc):
    cfor let round = 0; round < 6; round += 1:
        const uses = Array.from(doc.querySelectorAll("use")).filter(lambda u: not u.closest("defs, symbol, clipPath, mask, pattern, marker"))
        if not uses.length:
            return
        @arrow
        def _cb03tm_16(u):
            h = ((u.getAttribute("href") or u.getAttributeNS(XL, "href")) or "").trim()
            ref = doc.getElementById(h.slice(1)) if (h[0] == "#") else None
            g = doc.createElementNS(NS, "g")
            @arrow
            def _cb03tm_17(a):
                if not regex("^(x|y|width|height|href|xlink:href|id)$", "").test(a.name):
                    g.setAttribute(a.name, a.value)
            Array.from(u.attributes).forEach(_cb03tm_17)
            tx = len(u, "x")
            ty = len(u, "y")
            g.setAttribute("transform", (u.getAttribute("transform") or "") + (f" translate({tx} {ty})" if (tx or ty) else ""))
            if ref and (not ref.contains(u)):
                if ref.localName == "symbol":
                    Array.from(ref.childNodes).forEach(lambda c: g.appendChild(c.cloneNode(True)))
                else:
                    const c = ref.cloneNode(True)
                    c.removeAttribute("id")
                    g.appendChild(c)
            u.replaceWith(g)
        uses.forEach(_cb03tm_16)
def svgToShapes(text):
    parsed = new DOMParser().parseFromString(text, "image/svg+xml")
    root0 = parsed.documentElement
    if ((not root0) or (root0.localName != "svg")) or parsed.querySelector("parsererror"):
        raise new Error("That file is not an SVG Inkpath can read!")
    # a sandboxed frame with no scripts: the SVG's styles stay inside it, and the browser works out every style and transform
    frame = document.createElement("iframe")
    frame.setAttribute("sandbox", "allow-same-origin")
    frame.setAttribute("aria-hidden", "true")
    frame.style.cssText = "position:fixed;left:-20000px;top:0;width:1200px;height:800px;border:0;opacity:0;pointer-events:none"
    document.body.appendChild(frame)
    try:
        const doc = frame.contentDocument
        const win = frame.contentWindow
        doc.open()
        doc.write("<!doctype html><html><head></head><body style=\"margin:0\"></body></html>")
        doc.close()
        const root = doc.importNode(root0, True)
        sanitize(root)
        # its own size in its own units: 1 SVG unit = 1 Inkpath unit
        const vb = (root.getAttribute("viewBox") or "").trim().split(regex("[\\s,]+", "")).map(parseFloat)
        if ((vb.length == 4) and (vb[2] > 0)) and (vb[3] > 0):
            root.setAttribute("width", vb[2])
            root.setAttribute("height", vb[3])
        else:
            if not parseFloat(root.getAttribute("width")):
                root.setAttribute("width", 1200)
            if not parseFloat(root.getAttribute("height")):
                root.setAttribute("height", 800)
        root.style.display = "block"
        doc.body.appendChild(root)
        expandUses(doc)
        const base = root.getScreenCTM().inverse()
        const out = []
        let skipped = 0
        @arrow
        def _cb03tm_18(el):
            if el.closest(SKIP_IN) or el.parentNode.closest("text"):
                return
            cfor let e = el; e and (e != root); e = e.parentNode:
                if win.getComputedStyle(e).display == "none":
                    return
            if win.getComputedStyle(el).visibility == "hidden":
                return
            sc = el.getScreenCTM()
            if not sc:
                skipped += 1
                return
            m = base.multiply(sc)
            st = styleOf(el, win, doc, m)
            if (((st.fillType == "none") and (st.strokeType == "none")) and (el.localName != "text")) and (el.localName != "image"):
                return
            try:
                const made = shapesOf(el, m, st, win)
                # a <title> becomes the shape's name
                const ti = Array.from(el.children).find(lambda c: c.localName == "title")
                if (ti and (made.length == 1)) and ti.textContent.trim():
                    made[0].name = ti.textContent.trim().slice(0, 80)
                made.forEach(lambda s: out.push(s))
            except Exception as e:
                skipped += 1
        root.querySelectorAll(SHAPES).forEach(_cb03tm_18)
        return {"shapes": out, "skipped": skipped}
    finally:
        frame.remove()
# ---------- Into the drawing ----------
def placeOnCanvas(shapes):
    if not shapes.length:
        return
    bb = unionBBox(shapes.map(shapeBBox))
    W = CANVAS_BOUNDS.width
    H = CANVAS_BOUNDS.height
    room = 40
    s = Math.min(1, (W - (room * 2)) / Math.max(bb.w, 1), (H - (room * 2)) / Math.max(bb.h, 1))
    if s < 1:
        @arrow
        def _cb03tm_19(o):
            scaleObjectAbout(o, s, bb.x, bb.y)
            if o.strokeWidth:
                o.strokeWidth = Math.round((o.strokeWidth * s) * 100) / 100
        shapes.forEach(_cb03tm_19)
    b2 = unionBBox(shapes.map(shapeBBox))
    # already on the canvas: it stays where the SVG put it; otherwise it moves to the middle
    if (((b2.x < 0) or (b2.y < 0)) or ((b2.x + b2.w) > W)) or ((b2.y + b2.h) > H):
        const dx = (W / 2) - (b2.x + (b2.w / 2))
        const dy = (H / 2) - (b2.y + (b2.h / 2))
        shapes.forEach(lambda o: moveObject(o, dx, dy))
def _cb03tm_20(text):
    global selectedIndices
    got = svgToShapes(text)
    if not got.shapes.length:
        return got
    placeOnCanvas(got.shapes)
    pushHistory(True)
    at = objects.length
    got.shapes.forEach(lambda o: objects.push(o))
    selectedIndices = got.shapes.map(lambda _, k: at + k)
    render()
    return got
window.inkpathImportSVGText = _cb03tm_20
def _cb03tm_21(evt):
    input = evt.target
    file = input.files and input.files[0]
    if not file:
        return
    reader = new FileReader()
    @arrow
    def _cb03tm_22():
        try:
            const got = window.inkpathImportSVGText(String(reader.result or ""))
            if not got.shapes.length:
                playUISound("delete")
                alert("That SVG has no shapes Inkpath can bring in!")
            else:
                playUISound("snap")
        except Exception as e:
            playUISound("delete")
            alert(e.message or "That SVG could not be read!")
        input.value = ""
    reader.onload = _cb03tm_22
    reader.readAsText(file)
window.importSVG = _cb03tm_21
