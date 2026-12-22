# radix: js wrap
# =====================================================================
# Inkpath CSS to SVG! Paste CSS (a button, a gel chip, a Keydown style,
# anything with backgrounds, gradients, borders, rounding, shadows and
# text) and get REAL editable Inkpath shapes: every background layer
# becomes its own rounded shape (so glossy highlights stack correctly),
# borders become strokes, box-shadows become drop/inner shadows, and the
# text becomes a text object! The browser itself reads the CSS, so
# anything it understands works!
# =====================================================================
js("'use strict'")
if (typeof(objects)) == "undefined":
    return
PRESETS = [["Aero gel button", "background: linear-gradient(180deg, #ff92d8 0%, #FF60C5 100%);\nborder: 1px solid #ffb8e4;\nborder-radius: 10px;\nbox-shadow: 0 4px 15px rgba(255, 96, 197, 0.5), inset 0 1px 2px #fff;\ncolor: #fff;\nfont: bold 18px \"JetBrains Mono\";\npadding: 14px 28px;", "Inkpath!"], ["Glossy pill", "background: linear-gradient(180deg, rgba(255,255,255,0.85) 0%, rgba(255,255,255,0.1) 50%, transparent 51%), linear-gradient(180deg, #7dd3fc 0%, #0284c7 100%);\nborder: 2px solid #e0f2fe;\nborder-radius: 999px;\nbox-shadow: 0 6px 18px rgba(2, 132, 199, 0.45);\ncolor: #fff;\nfont: 800 16px \"JetBrains Mono\";\npadding: 12px 30px;", "Gel Pill"], ["Glass card", "background: linear-gradient(180deg, rgba(255,255,255,0.9) 0%, rgba(240,249,255,0.75) 100%);\nborder: 2px solid rgba(255,255,255,0.95);\nborder-radius: 16px;\nbox-shadow: 0 15px 45px rgba(0,0,0,0.25), inset 0 1px 2px #fff;\ncolor: #334155;\nfont: 600 15px \"JetBrains Mono\";\nwidth: 220px;\nheight: 120px;", "Glass Card"], ["Lime chip", "background: linear-gradient(180deg, #98f838 0%, #54c702 100%);\nborder: 1px solid #b2fc7d;\nborder-radius: 6px;\nbox-shadow: 0 4px 12px rgba(104, 199, 2, 0.35), inset 0 1px 2px #fff;\ncolor: #fff;\nfont: bold 13px \"JetBrains Mono\";\npadding: 6px 12px;\ntext-shadow: 0 1px 2px rgba(0,0,0,0.3);", "chip"], ["Candy stripe pill", "display: inline-block;\nborder: 3px solid transparent;\nbackground: linear-gradient(var(--mx), var(--mx)) padding-box, repeating-linear-gradient(45deg, var(--m) 0 4px, var(--ml) 4px 8px) border-box;\ncolor: var(--mk);\nborder-radius: 999px;\npadding: 0px 12px;\nfont-weight: 900;\nline-height: 1.45;\n--m: #22d3ee;\n--ml: #a5f3fc;\n--mx: #f0fdff;\n--mk: #0a3a4a;", "Inkpath!"], ["Sunset orb", "background: radial-gradient(circle at 35% 30%, #fff7ed 0%, #fb923c 45%, #c2410c 100%);\nborder-radius: 50%;\nbox-shadow: 0 10px 30px rgba(194, 65, 12, 0.5), inset 0 -6px 14px rgba(0,0,0,0.25);\nwidth: 140px;\nheight: 140px;", ""]]
# ---------- Color + gradient parsing (on computed styles!) ----------
def splitTop(s):
    out = []
    depth = 0
    cur = ""
    for ch in String(s):
        if ch == "(":
            depth += 1
        if ch == ")":
            depth -= 1
        if (ch == ",") and (depth == 0):
            out.push(cur.trim())
            cur = ""
        else:
            cur += ch
    if cur.trim():
        out.push(cur.trim())
    return out
# Colors like color(srgb 0.9 0.8 0 / 0.5) (what color-mix() turns into), oklch(), lab(), hsl()... -> rgba(),
# by letting a 1x1 canvas paint them
cvx = None
cssColorCache = {}
def plainColor(c):
    if cssColorCache[c]:
        return cssColorCache[c]
    if not cvx:
        const cv = document.createElement("canvas")
        cv.width = cv.height = 1
        cvx = cv.getContext("2d", {"willReadFrequently": True})
    cvx.clearRect(0, 0, 1, 1)
    cvx.fillStyle = "rgba(0, 0, 0, 0)"
    cvx.fillStyle = c
    cvx.fillRect(0, 0, 1, 1)
    d = cvx.getImageData(0, 0, 1, 1).data
    js(r"""return (cssColorCache[c] = 'rgba(' + d[0] + ', ' + d[1] + ', ' + d[2] + ', ' + Math.round(d[3] / 255 * 1000) / 1000 + ')');""")
def plainColors(s):
    return String(s).replace(regex("\\b(?:color|oklch|oklab|lab|lch|hwb|hsla?)\\([^()]*\\)", "gi"), plainColor)
def hex2(n):
    return ("0" + Math.max(0, Math.min(255, Math.round(n))).toString(16)).slice(-2)
# Any computed CSS color -> Inkpath's #rrggbbaa!
def toHex8(c):
    c = plainColors(c)
    m = String(c).match(regex("rgba?\\(\\s*([\\d.]+)[ ,]+([\\d.]+)[ ,]+([\\d.]+)(?:\\s*[,/]\\s*([\\d.]+%?))?\\s*\\)", ""))
    if m:
        let a = 1 if (m[4] == undefined) else ((parseFloat(m[4]) / 100) if (m[4].slice(-1) == "%") else parseFloat(m[4]))
        return ((("#" + hex2(+m[1])) + hex2(+m[2])) + hex2(+m[3])) + hex2(a * 255)
    if regex("^#[0-9a-f]{3,8}$", "i").test(c):
        return (c + "ff") if (c.length == 7) else c
    return None
def alphaOf(c):
    h = toHex8(c)
    return (parseInt(h.slice(7, 9), 16) / 255) if h else 0
# The color at position o along a sorted stop list!
def colorAt(stops, o):
    if o <= stops[0].o:
        return stops[0].c
    cfor let i = 1; i < stops.length; i += 1:
        const a = stops[i - 1]
        const b = stops[i]
        if o <= b.o:
            const t = 1 if (b.o == a.o) else ((o - a.o) / (b.o - a.o))
            let out = "#"
            cfor let k = 1; k < 9; k += 2:
                out += hex2((parseInt(a.c.substr(k, 2), 16) * (1 - t)) + (parseInt(b.c.substr(k, 2), 16) * t))
            return out
    return stops[stops.length - 1].c
# Keeps only the 0..1 part of a stop list, adding exact edge colors!
def clipStops(stops):
    out = [{"c": colorAt(stops, 0), "o": 0}]
    def _cbymy9_1(st):
        if (st.o > 0) and (st.o < 1):
            out.push({"c": st.c, "o": st.o})
    stops.forEach(_cbymy9_1)
    out.push({"c": colorAt(stops, 1), "o": 1})
    return out
# "repeating-linear-gradient(45deg, rgb(..) 0px, rgb(..) 4px, ...)" (from the browser, so px, %,
# var() and shorthand stops are already resolved) -> {type, angle, scale, stops}!
# w x h is the box the gradient paints, so px stops and angles come out exactly like CSS!
# radial-gradient's shape, size and position ("130% 95% at 50% 120%", "circle at 0% 0%", "closest-side"...)
# -> centre and radii as fractions of the box, plus the ray length in px (what px stops are measured along)
def radialGeom(head, w, h):
    t = words(head or "")
    at = t.indexOf("at")
    shapeT = t if (at < 0) else t.slice(0, at)
    posT = [] if (at < 0) else t.slice(at + 1)
    cx = evalLen(posT[0], w) if posT.length else (w / 2)
    cy = evalLen(posT[1], h) if (posT.length > 1) else (h / 2)
    circle = shapeT.indexOf("circle") >= 0
    def _cbymy9_2(x):
        return (x != "circle") and (x != "ellipse")
    sizeT = shapeT.filter(_cbymy9_2)
    def _cbymy9_3(x):
        return regex("^(closest|farthest)-(side|corner)$", "").test(x)
    isKw = _cbymy9_3
    def _cbymy9_4(x):
        return not isKw(x)
    lens = sizeT.filter(_cbymy9_4)
    kw = sizeT.find(isKw) or "farthest-corner"
    if lens.length == 1:
        circle = True
    let rx
    let ry
    if lens.length:
        rx = evalLen(lens[0], w)
        ry = evalLen(lens[1], h) if (lens.length > 1) else rx
    else:
        const far = regex("farthest", "").test(kw)
        const pick = Math.max if far else Math.min
        const sx = pick(Math.abs(cx), Math.abs(w - cx))
        const sy = pick(Math.abs(cy), Math.abs(h - cy))
        if regex("side", "").test(kw):
            if circle:
                rx = ry = pick(sx, sy)
            else:
                rx = sx
                ry = sy
        else:
            let best = None
            def _cbymy9_5(c):
                d = Math.hypot(c[0] - cx, c[1] - cy)
                if (not best) or ((d > best.d) if far else (d < best.d)):
                    best = {"d": d, "x": c[0] - cx, "y": c[1] - cy}
            [[0, 0], [w, 0], [w, h], [0, h]].forEach(_cbymy9_5)
            if (circle or (not (sy > 0))) or (not (sx > 0)):
                rx = ry = best.d
            else:
                const k = sx / sy
                const s2 = Math.sqrt(Math.pow(best.x / k, 2) + (best.y * best.y))
                ry = s2
                rx = k * s2
            # (the -side shape, stretched to reach the corner)
    rx = Math.max(0.01, rx or 0)
    ry = Math.max(0.01, ry or 0)
    def _cbymy9_6(n):
        return Math.round(n * 10000) / 10000
    r4 = _cbymy9_6
    return {"cx": r4(cx / w), "cy": r4(cy / h), "rx": r4(rx / w), "ry": r4(ry / h), "L": rx}
def angleOf(v):
    n = parseFloat(v)
    if regex("turn$", "").test(v):
        return n * 360
    if regex("grad$", "").test(v):
        return n * 0.9
    if regex("rad$", "").test(v):
        return (n * 180) / Math.PI
    return n
def parseGradient(g, w, h):
    w = w or 100
    h = h or 100
    g = plainColors(g)
    m = g.match(regex("^(repeating-)?(linear|radial|conic)-gradient\\((.*)\\)$", "s"))
    if not m:
        return None
    repeating = not (not m[1])
    kind = m[2]
    parts = splitTop(m[3])
    def _cbymy9_7(p):
        return regex("^(rgb|#|hsl|transparent)", "i").test(p)
    isColor = _cbymy9_7
    angle = 180
    geom = None
    conic = None
    if ((kind == "linear") and parts.length) and (not isColor(parts[0])):
        const head = parts.shift()
        const deg = head.match(regex("(-?[\\d.]+)deg", ""))
        const turn = head.match(regex("(-?[\\d.]+)turn", ""))
        const rad = head.match(regex("(-?[\\d.]+)rad", ""))
        if deg:
            angle = parseFloat(deg[1])
        elif turn:
            angle = parseFloat(turn[1]) * 360
        elif rad:
            angle = (parseFloat(rad[1]) * 180) / Math.PI
        elif regex("to ", "").test(head):
            # corner directions: CSS tilts the line so its middle runs between the OTHER two corners!
            const t = head.trim()
            const map = {"to top": 0, "to right": 90, "to bottom": 180, "to left": 270}
            if map[t] != undefined:
                angle = map[t]
            else:
                const up = regex("top", "").test(t)
                const right = regex("right", "").test(t)
                const corner = (Math.atan2(h, w) * 180) / Math.PI
                angle = (corner if right else (360 - corner)) if up else ((180 - corner) if right else (180 + corner))
    elif kind == "radial":
        geom = radialGeom(parts.shift() if (parts.length and (not isColor(parts[0]))) else "", w, h)
    elif kind == "conic":
        const t = words(parts.shift() if (parts.length and (not isColor(parts[0]))) else "")
        const f = t.indexOf("from")
        const at = t.indexOf("at")
        conic = {"from": angleOf(t[f + 1]) if (f >= 0) else 0, "cx": evalLen(t[at + 1], w) if (at >= 0) else (w / 2), "cy": evalLen(t[at + 2], h) if ((at >= 0) and t[at + 2]) else (h / 2)}
    # the length of the gradient line, so px positions turn into fractions
    th = (angle * Math.PI) / 180
    ux = Math.sin(th)
    uy = -Math.cos(th)
    L = ((Math.abs(w * ux) + Math.abs(h * uy)) or 1) if (kind == "linear") else (geom.L if geom else 360)
    def _cbymy9_8(v):
        if v == undefined:
            return None
        n = parseFloat(v)
        if regex("%$", "").test(v):
            return n / 100
        if regex("(deg|turn|rad|grad)$", "").test(v):
            return angleOf(v) / 360
        return n / L
    pos = _cbymy9_8
    stops = []
    def _cbymy9_9(p):
        cm = p.match(regex("^(rgba?\\([^)]*\\)|#[0-9a-f]{3,8}|transparent)\\s*(-?[\\d.]+(?:%|px|deg|turn|rad|grad))?(?:\\s+(-?[\\d.]+(?:%|px|deg|turn|rad|grad)))?", "i"))
        if not cm:
            return
        col = toHex8("rgba(0, 0, 0, 0)" if (cm[1] == "transparent") else cm[1])
        stops.push({"c": col, "o": pos(cm[2])})
        if cm[3] != undefined:
            stops.push({"c": col, "o": pos(cm[3])})
    parts.forEach(_cbymy9_9)
    if stops.length < 2:
        return None
    # A see-through stop (like transparent) fades like CSS: toward the color beside it, never toward black
    def _cbymy9_10(c):
        return c.slice(0, 7)
    def _cbymy9_11(c):
        return parseInt(c.slice(7, 9), 16) == 0
    rgbOf = _cbymy9_10
    clear = _cbymy9_11
    cfor let i = 0; i < stops.length; i += 1:
        if not clear(stops[i].c):
            continue
        def _cbymy9_12(t):
            return not clear(t.c)
        def _cbymy9_13(t):
            return not clear(t.c)
        const prev = stops.slice(0, i).reverse().find(_cbymy9_12)
        const next = stops.slice(i + 1).find(_cbymy9_13)
        if (prev and next) and (rgbOf(prev.c) != rgbOf(next.c)):
            # between two colors: two stops at the same spot, each fading to its own side's color
            stops.splice(i + 1, 0, {"c": rgbOf(next.c) + "00", "o": stops[i].o})
            stops[i] = {"c": rgbOf(prev.c) + "00", "o": stops[i].o}
            i += 1
        elif prev or next:
            stops[i] = {"c": rgbOf((prev or next).c) + "00", "o": stops[i].o}
    # Missing positions spread evenly between their neighbors, like CSS does!
    if stops[0].o is null:
        stops[0].o = 0
    if stops[stops.length - 1].o is null:
        stops[stops.length - 1].o = (stops[0].o + 1) if repeating else 1
    cfor let i = 1; i < stops.length; i += 1:
        if stops[i].o is not null:
            continue
        let j = i
        while stops[j].o is null:
            j += 1
        const a = stops[i - 1].o
        const b = stops[j].o
        cfor let k = i; k < j; k += 1:
            stops[k].o = a + (((b - a) * ((k - i) + 1)) / ((j - i) + 1))
    # a stop can't sit before the one in front of it
    cfor let i = 1; i < stops.length; i += 1:
        if stops[i].o < stops[i - 1].o:
            stops[i].o = stops[i - 1].o
    # repeating gradients: tile the pattern across the whole box!
    period = stops[stops.length - 1].o - stops[0].o
    if repeating and (period > 0.0005):
        const tiled = []
        const first = Math.floor((0 - stops[0].o) / period)
        cfor let k = first; ((stops[0].o + (k * period)) < 1) and (tiled.length < 1200); k += 1:
            def _cbymy9_14(st):
                tiled.push({"c": st.c, "o": st.o + (k * period)})
            stops.forEach(_cbymy9_14)
        stops = tiled
    stops = clipStops(stops)
    if kind == "radial":
        const r = {"cx": geom.cx, "cy": geom.cy, "rx": geom.rx, "ry": geom.ry}
        return {"type": "radial", "angle": 0, "scale": 1, "stops": stops, "radial": r}
    if kind == "conic":
        return {"type": "conic", "from": conic.from, "cx": conic.cx, "cy": conic.cy, "stops": stops}
    # Inkpath gradients run in box units (0 = left-to-right, 90 = top-to-bottom), so the
    # direction is corrected for the box shape and the vector stretched to match CSS!
    ex = (w * ux) / L
    ey = (h * uy) / L
    len = Math.hypot(ex, ey) or 1
    inkAngle = ((((Math.atan2(ey, ex) * 180) / Math.PI) % 360) + 360) % 360
    return {"type": "linear", "angle": Math.round(inkAngle * 1000) / 1000, "scale": Math.round(1000 / len) / 1000, "stops": stops}
def parseShadows(s):
    if (not s) or (s == "none"):
        return []
    s = plainColors(s)
    def _cbymy9_15(one):
        inset = regex("\\binset\\b", "").test(one)
        col = (one.match(regex("rgba?\\([^)]*\\)|#[0-9a-f]{3,8}", "i")) or ["rgba(0, 0, 0, 0.5)"])[0]
        def _cbymy9_16(n):
            return not isNaN(n)
        nums = one.replace(col, "").replace("inset", "").trim().split(regex("\\s+", "")).map(parseFloat).filter(_cbymy9_16)
        return {"inset": inset, "dx": nums[0] or 0, "dy": nums[1] or 0, "blur": (nums[2] or 0) / 2, "color": toHex8(col) or "#00000080"}
    return splitTop(s).map(_cbymy9_15)
# ---------- Reading the CSS: every rule counts, whatever its name ----------
# Plain declarations and rules like .highlight { ... } or :root { --c: red } all style the element; rules
# with ::before / ::after style those; @media/@supports blocks are read inside; nested rules work too.
# -> { main: 'decls', before: 'decls' or null, after: 'decls' or null }
def parseRules(css):
    src = String(css or "").replace(regex("\\/\\*[\\s\\S]*?\\*\\/", "g"), "")
    list = []
    # { t: target, d: declarations, spec, rank, n: order }
    seen = {"main": True}
    # rank, between rules of the same specificity: global defaults (:root, html, body, *) are weakest, then normal
    # rules, then rules that only set variables (a color/theme rule like .gel-drop-cyan { --c: ... } wins over
    # the base rule's own variables, in either order)
    def _cbymy9_17(d):
        def _cbymy9_18(x):
            return x.trim()
        ds = d.split(";").map(_cbymy9_18).filter(Boolean)
        def _cbymy9_19(x):
            return regex("^--", "").test(x)
        return (ds.length > 0) and ds.every(_cbymy9_19)
    varsOnly = _cbymy9_17
    def _cbymy9_20(t, d, spec, global_):
        d = String(d).replace(regex("[{}]", "g"), "").trim()
        seen[t] = True
        if d:
            list.push({"t": t, "d": d, "spec": spec, "rank": 0 if global_ else (2 if varsOnly(d) else 1), "n": list.length})
    add = _cbymy9_20
    def targets(sel, def_, base):
        out = {}
        def _cbymy9_21(part):
            t = "before" if regex("::?before\\b", "i").test(part) else ("after" if regex("::?after\\b", "i").test(part) else (None if regex("::[a-z-]+", "i").test(part) else def_))
            if not t:
                return
            sp = base + specOf(part)
            # (several selectors in one rule: the strongest one counts, as it would on a page)
            if (not (t in out)) or (sp > out[t]):
                out[t] = sp
        splitTop(sel).forEach(_cbymy9_21)
        return out
    def walk(s, def_, base):
        i = 0
        pending = ""
        q = None
        while i < s.length:
            const c = s[i]
            if q:
                pending += c
                if c == "\\":
                    pending += s[i + 1] or ""
                    i += 2
                    continue
                if c == q:
                    q = None
                i += 1
                continue
            if (c == "\"") or (c == "'"):
                q = c
                pending += c
                i += 1
                continue
            if c == "}":
                i += 1
                continue
            if c != "{":
                pending += c
                i += 1
                continue
            # a block: find its closing brace
            let depth = 1
            let j = i + 1
            let q2 = None
            cfor ; (j < s.length) and depth; j += 1:
                const d = s[j]
                if q2:
                    if d == "\\":
                        j += 1
                    elif d == q2:
                        q2 = None
                    continue
                if (d == "\"") or (d == "'"):
                    q2 = d
                elif d == "{":
                    depth += 1
                elif d == "}":
                    depth -= 1
            const body = s.slice(i + 1, j if depth else (j - 1))
            const cut = pending.lastIndexOf(";")
            if cut >= 0:
                add(def_, pending.slice(0, cut + 1), base)
            const head = pending.slice(cut + 1).trim()
            pending = ""
            i = j
            if regex("^@", "").test(head):
                if regex("^@(media|supports|layer|container|scope|document)\\b", "i").test(head):
                    walk(body, def_, base)
                continue
            const ts = targets(head, def_, base)
            def _cbymy9_22(x):
                return regex("^\\s*(:root|html|body|\\*)\\s*$", "i").test(x)
            const global_ = splitTop(head).every(_cbymy9_22)
            def _cbymy9_23(t):
                seen[t] = True
                if regex("\\{", "").test(body):
                    walk(body, t, ts[t])
                else:
                    add(t, body, ts[t], global_)
            Object.keys(ts).forEach(_cbymy9_23)
        if pending.trim():
            add(def_, pending, base)
    walk(src, "main", 0)
    # like a browser: the more specific rule wins, and between equals the stronger rank, then the later one
    def _cbymy9_24(x, y):
        return ((x.spec - y.spec) or (x.rank - y.rank)) or (x.n - y.n)
    list.sort(_cbymy9_24)
    def _cbymy9_25(t):
        def _cbymy9_26(e):
            return e.t == t
        def _cbymy9_27(e):
            return e.d if regex(";\\s*$", "").test(e.d) else (e.d + ";")
        return list.filter(_cbymy9_26).map(_cbymy9_27).join("\n")
    join = _cbymy9_25
    # a var(--name) that is never set counts as none (so var(--cap), linear-gradient(...) keeps its gradient,
    # where a browser would throw the whole line away)
    def _cbymy9_28(e):
        return e.d
    all = list.map(_cbymy9_28).join("\n")
    defined = {}
    missing = []
    def _cbymy9_29(m, p, n):
        defined[n] = True
        return m
    all.replace(regex("(^|[;\\s{])--([\\w-]+)\\s*:", "g"), _cbymy9_29)
    def _cbymy9_30(m, n):
        if (not defined[n]) and (missing.indexOf(n) < 0):
            missing.push(n)
        return m
    all.replace(regex("var\\(\\s*--([\\w-]+)\\s*\\)", "g"), _cbymy9_30)
    def _cbymy9_31(n):
        return ("--" + n) + ": none;"
    pre = missing.map(_cbymy9_31).join("")
    return {"main": pre + join("main"), "before": join("before") if seen.before else None, "after": join("after") if seen.after else None}
# Selector specificity as one number: ids, then classes / attributes / pseudo-classes, then element names
def specOf(sel):
    s = String(sel).replace(regex(":where\\((?:[^()]|\\([^()]*\\))*\\)", "gi"), " ").replace(regex(":(?:is|not|has|matches)\\(((?:[^()]|\\([^()]*\\))*)\\)", "gi"), " $1 ")
    ids = (s.match(regex("#[\\w-]+", "g")) or []).length
    attrs = (s.match(regex("\\[[^\\]]*\\]", "g")) or []).length
    s = s.replace(regex("\\[[^\\]]*\\]", "g"), " ")
    classes = (s.match(regex("\\.[\\w-]+", "g")) or []).length + (s.match(regex("(?<!:):(?!:)(?!before\\b|after\\b)[\\w-]+", "gi")) or []).length
    elems = (s.match(regex("(?:^|[\\s>+~])[a-zA-Z][\\w-]*", "g")) or []).length + (s.match(regex("::?(?:before|after)\\b|::[\\w-]+", "gi")) or []).length
    return ((ids * 10000) + ((classes + attrs) * 100)) + elems
# the text in content: "..." (several strings join; \2605 escapes work); none/normal = no box at all
def contentText(decls):
    v = None
    def _cbymy9_32(m, val):
        v = val.trim()
        return m
    String(decls or "").replace(regex("(?:^|;|\\n)\\s*content\\s*:\\s*((?:\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*'|[^;\"'])*)", "gi"), _cbymy9_32)
    if v is null:
        return ""
    if regex("^(none|normal)\\b", "i").test(v):
        return None
    out = ""
    def _cbymy9_33(m, a, b):
        out += a if (a != undefined) else b
        return m
    v.replace(regex("\"((?:\\\\.|[^\"\\\\])*)\"|'((?:\\\\.|[^'\\\\])*)'", "g"), _cbymy9_33)
    def _cbymy9_34(m, h):
        return String.fromCodePoint(parseInt(h, 16))
    return out.replace(regex("\\\\([0-9a-fA-F]{1,6})\\s?", "g"), _cbymy9_34).replace(regex("\\\\(.)", "g"), "$1")
BASE = "display:inline-flex;align-items:center;justify-content:center;box-sizing:border-box;white-space:pre;font-family:\"JetBrains Mono\",monospace;"
# The CSS as a stylesheet for one class: real ::before/::after (the preview), or stand-in spans (measuring)
def scopedCss(R, sel, real):
    out = (((sel + " {") + BASE) + R.main) + "}\n"
    def _cbymy9_35(k):
        if R[k] is null:
            return
        if real:
            out += (((((sel + "::") + k) + " {") + ("" if regex("(^|[;\\n])\\s*content\\s*:", "i").test(R[k]) else "content: \"\";")) + R[k]) + "}\n"
        else:
            out += ((((sel + " > .c2s-p") + k) + " {") + R[k]) + "}\n"
    ["before", "after"].forEach(_cbymy9_35)
    return out
# "calc(100% - 4.1px)", "50%", "12px" -> px, with % of ref
def evalLen(v, ref):
    def _cbymy9_36(m, n):
        return ((("(" + n) + "*") + ref) + "/100)"
    e = String(v).trim().replace(regex("calc\\(", "g"), "(").replace(regex("(-?[\\d.]+(?:e-?\\d+)?)%", "g"), _cbymy9_36).replace(regex("(\\d)px", "g"), "$1")
    if not regex("^[\\d.\\s+\\-*/()e]*$", "").test(e):
        return NaN
    try:
        return Function(("\"use strict\";return (" + e) + ")")()
    except Exception as err:
        return NaN
# splits "calc(100% - 2px) 50%" at its top-level spaces
def words(s):
    out = []
    depth = 0
    cur = ""
    for ch in String(s).trim():
        if ch == "(":
            depth += 1
        if ch == ")":
            depth -= 1
        if regex("\\s", "").test(ch) and (depth == 0):
            if cur:
                out.push(cur)
            cur = ""
        else:
            cur += ch
    if cur:
        out.push(cur)
    return out
seq = 0
# A styled copy of the CSS off screen: the element, its text, and stand-ins for ::before / ::after
def stage(css, text):
    R = parseRules(css)
    js(r"""const cls = 'c2s-m' + (++seq);""")
    declare cls
    style = document.createElement("style")
    style.textContent = scopedCss(R, "." + cls, False)
    document.head.appendChild(style)
    host = document.createElement("div")
    host.style.cssText = "position:fixed;left:-5000px;top:0;visibility:hidden;"
    el = document.createElement("div")
    el.className = cls
    parts = {}
    def _cbymy9_37(k):
        if R[k] is null:
            return
        t = contentText(R[k])
        if t is null:
            return
        sp = document.createElement("span")
        sp.className = "c2s-p" + k
        sp.textContent = t
        parts[k] = sp
    ["before", "after"].forEach(_cbymy9_37)
    if parts.before:
        el.appendChild(parts.before)
    textNode = document.createTextNode(text or "")
    el.appendChild(textNode)
    if parts.after:
        el.appendChild(parts.after)
    host.appendChild(el)
    document.body.appendChild(host)
    def _cbymy9_38():
        host.remove()
        style.remove()
    return {"el": el, "parts": parts, "textNode": textNode, "done": _cbymy9_38}
def readTransform(cs):
    m = String(cs.transform or "none").match(regex("matrix\\(([^)]+)\\)", ""))
    if not m:
        return {"rot": 0, "dx": 0, "dy": 0}
    v = m[1].split(",").map(parseFloat)
    return {"rot": Math.round((Math.atan2(v[1], v[0]) * 18000) / Math.PI) / 100, "dx": v[4] or 0, "dy": v[5] or 0}
# One box's measurements (the element or a stand-in), relative to the element's top-left corner
def measurePart(node, textNode, origin, isMain):
    r = node.getBoundingClientRect()
    cs = getComputedStyle(node)
    textLeft = None
    textWidth = 0
    textTop = None
    textHeight = 0
    if textNode and textNode.nodeValue:
        const range = document.createRange()
        range.selectNodeContents(textNode)
        const tr = range.getBoundingClientRect()
        if tr.width:
            textLeft = tr.left - r.left
            textWidth = tr.width
            textTop = tr.top - r.top
            textHeight = tr.height
    minSize = 4 if isMain else 0
    # every corner's own radius (x and y: 50% on a long box is an oval corner); CSS shrinks them all if they overlap
    def _cbymy9_39(k):
        v = words(cs[("border" + k) + "Radius"] or "0")
        return {"x": Math.max(0, evalLen(v[0] or "0", r.width) or 0), "y": Math.max(0, evalLen((v[1] or v[0]) or "0", r.height) or 0)}
    rr = ["TopLeft", "TopRight", "BottomRight", "BottomLeft"].map(_cbymy9_39)
    fit = Math.min(1, r.width / ((rr[0].x + rr[1].x) or 1e9), r.width / ((rr[3].x + rr[2].x) or 1e9), r.height / ((rr[0].y + rr[3].y) or 1e9), r.height / ((rr[1].y + rr[2].y) or 1e9))
    def _cbymy9_40(c):
        return {"x": c.x * fit, "y": c.y * fit}
    radii = rr.map(_cbymy9_40)
    # border-radius: 50% means half the box, not 50px!
    rawR = String(cs.borderTopLeftRadius).split(" ")[0]
    radiusPx = ((parseFloat(rawR) / 100) * Math.min(r.width, r.height)) if regex("%$", "").test(rawR) else (parseFloat(rawR) or 0)
    def _cbymy9_41(k):
        return 0 if regex("^(none|hidden)$", "").test(cs[("border" + k) + "Style"]) else (parseFloat(cs[("border" + k) + "Width"]) or 0)
    def _cbymy9_42(k):
        return cs[("border" + k) + "Color"]
    def _cbymy9_43(k):
        return parseFloat(cs["padding" + k]) or 0
    return {"ox": r.left - origin.left, "oy": r.top - origin.top, "realW": r.width, "realH": r.height, "w": Math.max(minSize, r.width), "h": Math.max(minSize, r.height), "radius": Math.min(radiusPx, Math.min(r.width, r.height) / 2), "radii": radii, "textLeft": textLeft, "textWidth": textWidth, "textTop": textTop, "textHeight": textHeight, "bgColor": cs.backgroundColor, "bgImage": cs.backgroundImage, "bgSize": splitTop(cs.backgroundSize or "auto"), "bgPos": splitTop(cs.backgroundPosition or "0% 0%"), "bgRepeat": splitTop(cs.backgroundRepeat or "repeat"), "bgOrigin": splitTop(cs.backgroundOrigin or "padding-box"), "borderW": 0 if (cs.borderTopStyle == "none") else (parseFloat(cs.borderTopWidth) or 0), "borderColor": cs.borderTopColor, "bw": ["Top", "Right", "Bottom", "Left"].map(_cbymy9_41), "bc": ["Top", "Right", "Bottom", "Left"].map(_cbymy9_42), "pad": ["Top", "Right", "Bottom", "Left"].map(_cbymy9_43), "clips": splitTop(cs.backgroundClip or "border-box"), "outlineW": 0 if (cs.outlineStyle == "none") else (parseFloat(cs.outlineWidth) or 0), "outlineColor": cs.outlineColor, "outlineOffset": parseFloat(cs.outlineOffset) or 0, "shadows": parseShadows(cs.boxShadow), "textShadows": parseShadows(cs.textShadow), "opacity": parseFloat(cs.opacity), "color": cs.color, "fontSize": parseFloat(cs.fontSize) or 16, "fontFamily": cs.fontFamily.split(",")[0].replace(regex("[\"']", "g"), "").trim(), "fontWeight": cs.fontWeight, "textAlign": cs.textAlign, "blur": ((cs.filter or "").match(regex("blur\\(([\\d.]+)px\\)", "")) or [0, 0])[1], "zIndex": parseInt(cs.zIndex, 10) or 0, "hidden": cs.display == "none"}
def measure(css, text):
    S = stage(css, text)
    try:
        return measurePart(S.el, S.textNode, S.el.getBoundingClientRect(), True)
    finally:
        S.done()
# ---------- Turn the measurements into Inkpath objects ----------
# Corner radii [top-left, top-right, bottom-right, bottom-left] as {x, y}, pulled in by insets (or pushed out)
def insetRadii(r, t, rt, b, l):
    def _cbymy9_44(v, d):
        return Math.max(0, v - d) if (v > 0) else 0
    f = _cbymy9_44
    return [{"x": f(r[0].x, l), "y": f(r[0].y, t)}, {"x": f(r[1].x, rt), "y": f(r[1].y, t)}, {"x": f(r[2].x, rt), "y": f(r[2].y, b)}, {"x": f(r[3].x, l), "y": f(r[3].y, b)}]
# A rounded box with its own radius at every corner (each corner can be oval) as Inkpath path nodes
def roundedNodes(x, y, w, h, r):
    k = 0.5522847498
    tl = r[0]
    tr = r[1]
    br = r[2]
    bl = r[3]
    S = {"x": x + tl.x, "y": y}
    segs = [[S.x, S.y, (x + w) - tr.x, y, (x + w) - tr.x, y], [((x + w) - tr.x) + (k * tr.x), y, x + w, (y + tr.y) - (k * tr.y), x + w, y + tr.y], [x + w, y + tr.y, x + w, (y + h) - br.y, x + w, (y + h) - br.y], [x + w, ((y + h) - br.y) + (k * br.y), ((x + w) - br.x) + (k * br.x), y + h, (x + w) - br.x, y + h], [(x + w) - br.x, y + h, x + bl.x, y + h, x + bl.x, y + h], [(x + bl.x) - (k * bl.x), y + h, x, ((y + h) - bl.y) + (k * bl.y), x, (y + h) - bl.y], [x, (y + h) - bl.y, x, y + tl.y, x, y + tl.y], [x, (y + tl.y) - (k * tl.y), (x + tl.x) - (k * tl.x), y, S.x, S.y]]
    nodes = [{"x": S.x, "y": S.y, "cx1": S.x, "cy1": S.y, "cx2": segs[0][0], "cy2": segs[0][1]}]
    def _cbymy9_45(g, i):
        nx = segs[i + 1]
        nodes.push({"x": g[4], "y": g[5], "cx1": g[2], "cy1": g[3], "cx2": nx[0] if nx else g[4], "cy2": nx[1] if nx else g[5]})
    segs.forEach(_cbymy9_45)
    first = nodes[0]
    last = nodes[nodes.length - 1]
    first.cx1 = last.cx1
    first.cy1 = last.cy1
    last.cx2 = first.cx2
    last.cy2 = first.cy2
    return nodes
# A box shape with corners: an even round rectangle, a true ellipse (corners meeting in the middle), or a path
def finishBox(s):
    r = s._r
    del s._r
    if (not r) or (s.type != "rect"):
        return s
    def _cbymy9_46(a, b):
        return Math.abs(a - b) < 0.01
    near = _cbymy9_46
    def _cbymy9_47(c):
        return near(c.x, r[0].x) and near(c.y, r[0].y)
    if r.every(_cbymy9_47) and near(r[0].x, r[0].y):
        s.rx = r[0].x
        return s
    def _cbymy9_48(c):
        return near(c.x, s.width / 2) and near(c.y, s.height / 2)
    if r.every(_cbymy9_48):
        const e = Object.assign({}, s, {"type": "ellipse", "cx": s.x + (s.width / 2), "cy": s.y + (s.height / 2), "rx": s.width / 2, "ry": s.height / 2})
        del e.x
        del e.y
        del e.width
        del e.height
        return e
    p = Object.assign({}, s, {"type": "path", "pathMode": "bezier", "nodes": roundedNodes(s.x, s.y, s.width, s.height, r)})
    del p.x
    del p.y
    del p.width
    del p.height
    del p.rx
    return p
# A conic gradient: fine wedges of color around its centre, clipped to the box
def conicShape(g, box, base):
    cx = box.x + g.cx
    cy = box.y + g.cy
    R = Math.max(Math.hypot(box.x - cx, box.y - cy), Math.hypot((box.x + box.width) - cx, box.y - cy), Math.hypot(box.x - cx, (box.y + box.height) - cy), Math.hypot((box.x + box.width) - cx, (box.y + box.height) - cy)) + 2
    def _cbymy9_49(deg):
        const a = (deg * Math.PI) / 180
        return {"x": cx + (R * Math.sin(a)), "y": cy - (R * Math.cos(a))}
    N = 120
    dir = _cbymy9_49
    def _cbymy9_50(p):
        return {"x": p.x, "y": p.y, "cx1": p.x, "cy1": p.y, "cx2": p.x, "cy2": p.y}
    P = _cbymy9_50
    wedges = []
    k = 0
    while k < N:
        const c = colorAt(g.stops, (k + 0.5) / N)
        let j = k + 1
        while (j < N) and (colorAt(g.stops, (j + 0.5) / N) == c):
            j += 1
        # (one wedge for a run of the same color)
        const a = g.from + ((k * 360) / N)
        const b = (g.from + ((j * 360) / N)) + (0.6 if (j < N) else 0)
        # (a hair of overlap: no seams)
        const pts = [P({"x": cx, "y": cy})]
        cfor let t = 0; t <= Math.ceil((b - a) / 30); t += 1:
            pts.push(P(dir(a + (((b - a) * t) / Math.ceil((b - a) / 30)))))
        pts.push(P({"x": cx, "y": cy}))
        wedges.push({"type": "path", "pathMode": "bezier", "nodes": pts, "fillType": "color", "fill": c, "fill2": c, "strokeType": "none", "stroke": "#00000000", "strokeWidth": 0, "opacity": 1, "blur": 0, "rotation": 0})
        k = j
    clip = finishBox(Object.assign({}, base, box, {"fillType": "color", "fill": "#000000ff"}))
    return {"type": "clip", "clip": clip, "children": wedges, "opacity": 1, "rotation": 0, "blur": 0}
# Borders that differ by side (border-left: 6px solid ...; four colors...), drawn like CSS paints them: each
# border is the filled area between the outer edge and the inner (padding) edge. Where two bordered sides meet,
# the corner is split down its middle; a side next to a side with no border gets the whole corner. Neighbouring
# sides of the same color are one shape. sides = [top, right, bottom, left] of { w, c } or null.
def sideBorders(M, x0, y0, sides, base):
    k = 0.5522847498
    def _cbymy9_51(c, first):
        # one half of a cubic (de Casteljau at t = 0.5)
        def _cbymy9_52(a, b2):
            return [(a[0] + b2[0]) / 2, (a[1] + b2[1]) / 2]
        m = _cbymy9_52
        p01 = m(c[0], c[1])
        p12 = m(c[1], c[2])
        p23 = m(c[2], c[3])
        a = m(p01, p12)
        b2 = m(p12, p23)
        mid = m(a, b2)
        return [c[0], p01, a, mid] if first else [mid, b2, p23, c[3]]
    half = _cbymy9_51
    def _cbymy9_53(p, q):
        return [p, p, q, q]
    line = _cbymy9_53
    # a rounded box's corners (clockwise: TL, TR, BR, BL) and edges (top, right, bottom, left) as cubics
    def outline(x, y, w, h, rr):
        tl = rr[0]
        tr = rr[1]
        br = rr[2]
        bl = rr[3]
        return {"corner": [[[x, y + tl.y], [x, (y + tl.y) - (k * tl.y)], [(x + tl.x) - (k * tl.x), y], [x + tl.x, y]], [[(x + w) - tr.x, y], [((x + w) - tr.x) + (k * tr.x), y], [x + w, (y + tr.y) - (k * tr.y)], [x + w, y + tr.y]], [[x + w, (y + h) - br.y], [x + w, ((y + h) - br.y) + (k * br.y)], [((x + w) - br.x) + (k * br.x), y + h], [(x + w) - br.x, y + h]], [[x + bl.x, y + h], [(x + bl.x) - (k * bl.x), y + h], [x, ((y + h) - bl.y) + (k * bl.y)], [x, (y + h) - bl.y]]], "edge": [line([x + tl.x, y], [(x + w) - tr.x, y]), line([x + w, y + tr.y], [x + w, (y + h) - br.y]), line([(x + w) - br.x, y + h], [x + bl.x, y + h]), line([x, (y + h) - bl.y], [x, y + tl.y])]}
    t = M.bw[0]
    r = M.bw[1]
    const b = M.bw[2]
    l = M.bw[3]
    O = outline(x0, y0, M.w, M.h, M.radii)
    I = outline(x0 + l, y0 + t, Math.max(0.01, (M.w - l) - r), Math.max(0.01, (M.h - t) - b), insetRadii(M.radii, t, r, b, l))
    # side i sits between corner i (before it) and corner (i + 1) % 4 (after it)
    def piece(B, run, prevHas, nextHas):
        out = []
        first = run[0]
        last = run[run.length - 1]
        out.push(half(B.corner[first], False) if prevHas else B.corner[first])
        def _cbymy9_54(i, j):
            out.push(B.edge[i])
            if j < (run.length - 1):
                out.push(B.corner[(i + 1) % 4])
        run.forEach(_cbymy9_54)
        out.push(half(B.corner[(last + 1) % 4], True) if nextHas else B.corner[(last + 1) % 4])
        return out
    # runs of neighbouring sides with the same color (all four the same: two halves, so each is one simple shape)
    def _cbymy9_55(i):
        return sides[i].c if sides[i] else ""
    col = _cbymy9_55
    start = 0
    cfor let i = 0; i < 4; i += 1:
        if col(i) != col((i + 3) % 4):
            start = i
            break
    runs = []
    cfor let n = 0; n < 4; n += 1:
        const i = (start + n) % 4
        if not sides[i]:
            continue
        const prev = runs[runs.length - 1]
        if ((prev and (col(prev[prev.length - 1]) == col(i))) and (((prev[prev.length - 1] + 1) % 4) == i)) and (prev.length < 3):
            prev.push(i)
        else:
            runs.push([i])
    def _cbymy9_56(run):
        prevHas = not (not sides[(run[0] + 3) % 4])
        nextHas = not (not sides[(run[run.length - 1] + 1) % 4])
        outer = piece(O, run, prevHas, nextHas)
        def _cbymy9_57(c):
            return [c[3], c[2], c[1], c[0]]
        inner = piece(I, run, prevHas, nextHas).reverse().map(_cbymy9_57)
        S = outer.concat([line(outer[outer.length - 1][3], inner[0][0])], inner, [line(inner[inner.length - 1][3], outer[0][0])])
        nodes = [{"x": S[0][0][0], "y": S[0][0][1], "cx1": S[0][0][0], "cy1": S[0][0][1], "cx2": S[0][1][0], "cy2": S[0][1][1]}]
        def _cbymy9_58(c, j):
            nx = S[j + 1]
            nodes.push({"x": c[3][0], "y": c[3][1], "cx1": c[2][0], "cy1": c[2][1], "cx2": nx[1][0] if nx else c[3][0], "cy2": nx[1][1] if nx else c[3][1]})
        S.forEach(_cbymy9_58)
        p = Object.assign({}, base, {"type": "path", "pathMode": "bezier", "nodes": nodes, "fillType": "color", "fill": sides[run[0]].c, "strokeType": "none", "stroke": "#00000000", "strokeWidth": 0, "name": "Border"})
        del p.x
        del p.y
        del p.width
        del p.height
        del p._r
        return p
    return runs.map(_cbymy9_56)
# The shapes for one box (background layers, border, outline, shadows) at x0, y0 (no label)
def boxShapes(M, x0, y0, isMain):
    shapes = []
    base = {"type": "rect", "x": x0, "y": y0, "width": M.w, "height": M.h, "_r": M.radii, "strokeType": "none", "stroke": "#ffffff00", "stroke2": "#38bdf8ff", "strokeAngle": 0, "strokeWidth": 0, "opacity": 1, "blur": 0, "rotation": 0, "fill2": "#38bdf8ff", "fillAngle": 0}
    # Each background layer paints only inside its background-clip box (border-box,
    # padding-box or content-box), with the corners rounded to match!
    def clipBox(clip):
        const b = M.bw
        p = M.pad
        ins = [b[0] + p[0], b[1] + p[1], b[2] + p[2], b[3] + p[3]] if (clip == "content-box") else (b if (clip == "padding-box") else [0, 0, 0, 0])
        w = Math.max(1, (M.w - ins[1]) - ins[3])
        h = Math.max(1, (M.h - ins[0]) - ins[2])
        return {"x": x0 + ins[3], "y": y0 + ins[0], "width": w, "height": h, "_r": insetRadii(M.radii, ins[0], ins[1], ins[2], ins[3])}
    if not ((M.w > 0) and (M.h > 0)):
        return shapes
    # where one background layer really paints: its background-size at its background-position, when it does not
    # repeat (a repeating one fills its whole clip box, as before)
    def layerBox(i, clip):
        cb = clipBox(clip)
        def _cbymy9_59(list):
            return list[i % list.length] if list.length else ""
        at = _cbymy9_59
        rw = words(at(M.bgRepeat or []) or "repeat")
        rpt = [True, False] if (rw[0] == "repeat-x") else ([False, True] if (rw[0] == "repeat-y") else [rw[0] != "no-repeat", (rw[1] or rw[0]) != "no-repeat"])
        ob = clipBox(at(M.bgOrigin or []) or "padding-box")
        sz = words(at(M.bgSize or []) or "auto")
        w = ob.width
        h = ob.height
        if sz[0] and (not regex("^(auto|cover|contain)$", "").test(sz[0])):
            w = evalLen(sz[0], ob.width)
            h = evalLen(sz[1], ob.height) if (sz[1] and (sz[1] != "auto")) else h
        ps = words(at(M.bgPos or []) or "0% 0%")
        x = ob.x + evalLen(ps[0] or "0%", ob.width - w)
        y = ob.y + evalLen((ps[1] or ps[0]) or "0%", ob.height - h)
        if (not (((isFinite(w) and isFinite(h)) and isFinite(x)) and isFinite(y))) or (not ((w > 0.5) and (h > 0.5))):
            return cb
        # (a layer the size of its own box is one shape, even though CSS would repeat it under the border)
        if ((rpt[0] or rpt[1]) and (Math.abs(w - ob.width) < 0.01)) and (Math.abs(h - ob.height) < 0.01):
            return cb
        if rpt[0] or rpt[1]:
            # a repeating layer: tiles of w x h across the clip box (a layer that fills the box is one tile)
            const xs = []
            const ys = []
            if rpt[0]:
                cfor let tx = x - (Math.ceil((x - cb.x) / w) * w); (tx < ((cb.x + cb.width) - 0.01)) and (xs.length < 200); tx += w:
                    xs.push(tx)
            else:
                xs.push(x)
            if rpt[1]:
                cfor let ty = y - (Math.ceil((y - cb.y) / h) * h); (ty < ((cb.y + cb.height) - 0.01)) and (ys.length < 200); ty += h:
                    ys.push(ty)
            else:
                ys.push(y)
            if (((xs.length * ys.length) <= 1) and (Math.abs(w - cb.width) < 0.01)) and (Math.abs(h - cb.height) < 0.01):
                return cb
            if (xs.length * ys.length) > 400:
                return cb
            const tiles = []
            def _cbymy9_60(ty):
                def _cbymy9_61(tx):
                    tiles.push({"x": tx, "y": ty, "width": w, "height": h, "_r": None})
                xs.forEach(_cbymy9_61)
            ys.forEach(_cbymy9_60)
            return Object.assign({}, cb, {"tiles": tiles, "gw": w, "gh": h})
        # only the part inside the clip box shows
        x1 = Math.max(x, cb.x)
        y1 = Math.max(y, cb.y)
        x2 = Math.min(x + w, cb.x + cb.width)
        y2 = Math.min(y + h, cb.y + cb.height)
        if ((x2 - x1) <= 0.01) or ((y2 - y1) <= 0.01):
            return None
        full = (((Math.abs(x1 - cb.x) < 0.01) and (Math.abs(y1 - cb.y) < 0.01)) and (Math.abs((x2 - cb.x) - cb.width) < 0.01)) and (Math.abs((y2 - cb.y) - cb.height) < 0.01)
        return {"x": x1, "y": y1, "width": x2 - x1, "height": y2 - y1, "_r": cb._r if full else None, "gw": w, "gh": h}
    layers = splitTop(M.bgImage) if (M.bgImage and (M.bgImage != "none")) else []
    def _cbymy9_62(i):
        return M.clips[Math.min(i, M.clips.length - 1)] or "border-box"
    clipOf = _cbymy9_62
    # Bottom layer first: the background color (it uses the LAST clip), then images from back to front!
    if alphaOf(M.bgColor) > 0:
        shapes.push(Object.assign({}, base, clipBox(clipOf((layers.length - 1) if layers.length else 0)), {"fillType": "color", "fill": toHex8(M.bgColor), "name": "Background"}))
    def _cbymy9_63(layer, i):
        return {"layer": layer, "clip": clipOf(i), "i": i}
    def _cbymy9_64(L, i, all):
        box = layerBox(L.i, L.clip)
        if not box:
            return
        g = parseGradient(L.layer, box.gw or box.width, box.gh or box.height)
        del box.gw
        del box.gh
        if not g:
            return
        name = (("Gloss" if (i == (all.length - 1)) else ("Gradient " + (i + 1))) if (all.length > 1) else "Gradient") + (((" (" + L.clip.replace("-box", "")) + ")") if (L.clip != "border-box") else "")
        if box.tiles:
            # tiles: each one painted, all clipped to the (rounded) box
            const tiles = box.tiles
            del box.tiles
            def _cbymy9_65(t):
                if g.type == "conic":
                    return conicShape(g, t, base)
                def _cbymy9_66(st):
                    return st.c == g.stops[0].c
                flat1 = g.stops.every(_cbymy9_66)
                f1 = {"fillType": "color", "fill": g.stops[0].c} if flat1 else {"fillType": g.type, "fill": g.stops[0].c, "fill2": g.stops[g.stops.length - 1].c, "fillStops": g.stops, "fillAngle": g.angle, "fillScale": g.scale}
                if (not flat1) and g.radial:
                    f1.fillRadial = g.radial
                return finishBox(Object.assign({}, base, t, f1))
            const kids = tiles.map(_cbymy9_65)
            const clip = finishBox(Object.assign({}, base, box, {"fillType": "color", "fill": "#000000ff"}))
            shapes.push({"type": "clip", "clip": clip, "children": kids, "opacity": 1, "rotation": 0, "blur": 0, "name": ((name + " (") + kids.length) + " tiles)"})
            return
        if g.type == "conic":
            shapes.push(Object.assign(conicShape(g, box, base), {"name": name + " (conic)"}))
            return
        # a flat gradient (one color, like linear-gradient(white, white)) is just a color!
        def _cbymy9_67(st):
            return st.c == g.stops[0].c
        flat = g.stops.every(_cbymy9_67)
        fill = {"fillType": "color", "fill": g.stops[0].c} if flat else {"fillType": g.type, "fill": g.stops[0].c, "fill2": g.stops[g.stops.length - 1].c, "fillStops": g.stops, "fillAngle": g.angle, "fillScale": g.scale}
        if (not flat) and g.radial:
            fill.fillRadial = g.radial
        shapes.push(Object.assign({}, base, box, fill, {"name": name}))
    layers.map(_cbymy9_63).reverse().forEach(_cbymy9_64)
    if (not shapes.length) and isMain:
        shapes.push(Object.assign({}, base, {"fillType": "none", "fill": "#00000000", "name": "Box"}))
    # Shadows go on the bottom shape, the border becomes the top shape's stroke!
    def _cbymy9_68(s):
        return not s.inset
    drop = M.shadows.find(_cbymy9_68)
    def _cbymy9_69(s):
        return s.inset
    inner = M.shadows.find(_cbymy9_69)
    if (not shapes.length) and (drop or inner):
        shapes.push(Object.assign({}, base, {"fillType": "color", "fill": "#ffffff00", "name": "Shadow"}))
    if drop and shapes.length:
        shapes[0].effects = Object.assign(shapes[0].effects or {}, {"drop": {"dx": drop.dx, "dy": drop.dy, "blur": drop.blur, "color": drop.color}})
    if inner and shapes.length:
        shapes[shapes.length - 1].effects = Object.assign(shapes[shapes.length - 1].effects or {}, {"inner": {"dx": inner.dx, "dy": inner.dy, "blur": inner.blur, "color": inner.color}})
    def _cbymy9_70(i):
        return {"w": M.bw[i], "c": toHex8(M.bc[i])} if ((M.bw[i] > 0) and (alphaOf(M.bc[i]) > 0)) else None
    sides = [0, 1, 2, 3].map(_cbymy9_70)
    def _cbymy9_71(sd):
        return (sd and (sd.w == sides[0].w)) and (sd.c == sides[0].c)
    sameAll = sides.every(_cbymy9_71)
    if (not sameAll) and sides.some(Boolean):
        def _cbymy9_72(b):
            shapes.push(b)
        sideBorders(M, x0, y0, sides, base).forEach(_cbymy9_72)
    elif sameAll:
        const top = shapes[shapes.length - 1]
        const bw = sides[0].w
        # CSS borders sit INSIDE the box; SVG strokes straddle the edge, so inset by half!
        const ring = Object.assign({}, base, {"x": x0 + (bw / 2), "y": y0 + (bw / 2), "width": Math.max(1, M.w - bw), "height": Math.max(1, M.h - bw), "_r": insetRadii(M.radii, bw / 2, bw / 2, bw / 2, bw / 2), "fillType": "none", "fill": "#00000000", "strokeType": "color", "stroke": sides[0].c, "strokeWidth": bw, "name": "Border"})
        if (top and (top.type == "rect")) and (top.fillType == "none"):
            Object.assign(top, ring)
        else:
            shapes.push(ring)
    if (M.outlineW > 0) and (alphaOf(M.outlineColor) > 0):
        const ow = M.outlineW
        const out = M.outlineOffset + (ow / 2)
        shapes.push(Object.assign({}, base, {"x": x0 - out, "y": y0 - out, "width": M.w + (out * 2), "height": M.h + (out * 2), "_r": insetRadii(M.radii, -out, -out, -out, -out), "fillType": "none", "fill": "#00000000", "strokeType": "color", "stroke": toHex8(M.outlineColor), "strokeWidth": ow, "name": "Outline"}))
    def _cbymy9_73(s):
        if M.opacity < 1:
            s.opacity = M.opacity
        if +M.blur:
            s.blur = +M.blur
    shapes.forEach(_cbymy9_73)
    return shapes.map(finishBox)
# The text, with its middle exactly where the browser put the text's middle!
def labelShape(M, x0, y0, text):
    ts = M.textShadows[0]
    tx = ((x0 + M.textLeft) + (M.textWidth / 2)) if (M.textLeft is not null) else (x0 + (M.w / 2))
    ty = (((y0 + M.textTop) + (M.textHeight / 2)) + (M.fontSize * 0.35)) if (M.textTop is not null) else ((y0 + (M.h / 2)) + (M.fontSize * 0.35))
    t = {"type": "text", "text": text, "fontSize": M.fontSize, "fontFamily": M.fontFamily or "JetBrains Mono", "fontWeight": M.fontWeight, "textAlign": "middle", "x": tx, "y": ty, "fill": toHex8(M.color) or "#000000ff", "fillType": "color", "stroke": "#ffffff00", "strokeType": "none", "strokeWidth": 0, "opacity": M.opacity if (M.opacity < 1) else 1, "blur": 0, "rotation": 0, "name": "Label"}
    if ts:
        t.effects = {"drop": {"dx": ts.dx, "dy": ts.dy, "blur": ts.blur, "color": ts.color}}
    return t
# Turns a shape by deg about the point P (as seen), whatever point Inkpath turns that kind of shape about
def turnAbout(s, deg, P):
    bb = shapeBBox(s)
    local_ = {"x": bb.x + (bb.w / 2), "y": bb.y + (bb.h / 2)}
    r0 = s.rotation or 0
    was = rotPt(rotPt(local_, r0, getCenter(s)) if r0 else local_, deg, P)
    s.rotation = Math.round((r0 + deg) * 100) / 100
    now = rotPt(local_, s.rotation, getCenter(s))
    moveObject(s, was.x - now.x, was.y - now.y)
# The CSS rules for "this box starts its own stacking context" (the ones a pasted style can use)
def makesStack(cs):
    positioned = cs.position and (cs.position != "static")
    return ((((((((((((cs.isolation == "isolate") or (positioned and (cs.zIndex != "auto"))) or (cs.position == "fixed")) or (cs.position == "sticky")) or (parseFloat(cs.opacity) < 1)) or (cs.transform and (cs.transform != "none"))) or (cs.filter and (cs.filter != "none"))) or (cs.backdropFilter and (cs.backdropFilter != "none"))) or (cs.mixBlendMode and (cs.mixBlendMode != "normal"))) or (cs.clipPath and (cs.clipPath != "none"))) or (cs.maskImage and (cs.maskImage != "none"))) or regex("\\b(paint|layout|strict|content)\\b", "").test(cs.contain or "")) or regex("\\b(transform|opacity|filter|z-index|isolation)\\b", "").test(cs.willChange or "")
def convert(css, text, x0, y0):
    S = stage(css, text)
    try:
        const nodes = [S.el, S.parts.before, S.parts.after].filter(Boolean)
        # does the element start its own stacking context? (read before transforms are switched off below)
        const ownStack = makesStack(getComputedStyle(S.el))
        # transforms are read first, then switched off so every box is measured upright
        def _cbymy9_74(n):
            return readTransform(getComputedStyle(n))
        const tf = nodes.map(_cbymy9_74)
        def _cbymy9_75(n):
            n.style.transform = "none"
        nodes.forEach(_cbymy9_75)
        const origin = S.el.getBoundingClientRect()
        const M = measurePart(S.el, S.textNode, origin, True)
        const mainTf = tf[0]
        const below = []
        const between = []
        const main = boxShapes(M, x0, y0, True)
        const label = [labelShape(M, x0, y0, text)] if text else []
        const pseudo = {"before": [], "after": []}
        def _cbymy9_76(k):
            sp = S.parts[k]
            if not sp:
                return
            P = measurePart(sp, sp.firstChild, origin, False)
            if P.hidden:
                return
            px = x0 + P.ox
            py = y0 + P.oy
            list = boxShapes(P, px, py, False)
            if sp.textContent:
                list.push(labelShape(P, px, py, sp.textContent))
            own = tf[nodes.indexOf(sp)]
            const mid = {"x": px + (P.w / 2), "y": py + (P.h / 2)}
            def _cbymy9_77(s):
                s.name = ("::before " if (k == "before") else "::after ") + (s.name or "")
                if M.opacity < 1:
                    s.opacity = (1 if (s.opacity == undefined) else s.opacity) * M.opacity
                if own.rot:
                    turnAbout(s, own.rot, mid)
                if own.dx or own.dy:
                    moveObject(s, own.dx, own.dy)
            list.forEach(_cbymy9_77)
            # A ::before/::after with a negative z-index: when the element starts its own stacking context
            # (isolation: isolate, a z-index, opacity, a transform...), it paints ABOVE the element's background
            # but under its text (the classic gloss highlight); otherwise it goes under the element's background
            if P.zIndex < 0:
                (between if ownStack else below).push.apply(between if ownStack else below, list)
            else:
                pseudo[k].push.apply(pseudo[k], list)
        ["before", "after"].forEach(_cbymy9_76)
        const shapes = below.concat(main, between, pseudo.before, label, pseudo.after)
        # the element's own transform turns everything (its ::before/::after turn with it)
        if (mainTf.rot or mainTf.dx) or mainTf.dy:
            const mid = {"x": x0 + (M.w / 2), "y": y0 + (M.h / 2)}
            def _cbymy9_78(s):
                if mainTf.rot:
                    turnAbout(s, mainTf.rot, mid)
                if mainTf.dx or mainTf.dy:
                    moveObject(s, mainTf.dx, mainTf.dy)
            shapes.forEach(_cbymy9_78)
        const bounds = unionBBox(shapes.map(shapeBBox))
        return {"shapes": shapes, "w": M.w, "h": M.h, "bounds": bounds}
    finally:
        S.done()
# ---------- A tiny painter for the live SVG preview ----------
def paint(svg, shapes):
    NS = "http://www.w3.org/2000/svg"
    svg.innerHTML = ""
    defs = document.createElementNS(NS, "defs")
    svg.appendChild(defs)
    n = 0
    def geom(s):
        let el
        if s.type == "text":
            el = document.createElementNS(NS, "text")
            el.textContent = s.text
            el.setAttribute("x", s.x)
            el.setAttribute("y", s.y)
            el.setAttribute("font-size", s.fontSize)
            el.setAttribute("font-family", s.fontFamily)
            el.setAttribute("font-weight", s.fontWeight)
            el.setAttribute("text-anchor", s.textAlign)
        elif s.type == "ellipse":
            el = document.createElementNS(NS, "ellipse")
            el.setAttribute("cx", s.cx)
            el.setAttribute("cy", s.cy)
            el.setAttribute("rx", s.rx)
            el.setAttribute("ry", s.ry)
        elif s.type == "path":
            el = document.createElementNS(NS, "path")
            el.setAttribute("d", buildPathData(s.nodes))
        else:
            el = document.createElementNS(NS, "rect")
            el.setAttribute("x", s.x)
            el.setAttribute("y", s.y)
            el.setAttribute("width", s.width)
            el.setAttribute("height", s.height)
            el.setAttribute("rx", s.rx or 0)
        if s.rotation:
            const c = getCenter(s)
            el.setAttribute("transform", ((((("rotate(" + s.rotation) + " ") + c.x) + " ") + c.y) + ")")
        return el
    def one(s, parent):
        js(r"""const i = n++;""")
        declare i
        if s.type == "clip":
            const cp = document.createElementNS(NS, "clipPath")
            cp.id = "c2s-c" + i
            cp.appendChild(geom(s.clip))
            defs.appendChild(cp)
            const g = document.createElementNS(NS, "g")
            g.setAttribute("clip-path", ("url(#" + cp.id) + ")")
            if s.opacity < 1:
                g.setAttribute("opacity", s.opacity)
            if (typeof(buildFxFilterInto)) == "function":
                const f = buildFxFilterInto(defs, "c2s-f" + i, s.blur or 0, s.effects)
                if f:
                    g.setAttribute("filter", f)
            def _cbymy9_79(c):
                one(c, g)
            s.children.forEach(_cbymy9_79)
            parent.appendChild(g)
            return
        fill = "none"
        if s.fillType == "color":
            fill = s.fill
        elif (s.fillType == "linear") or (s.fillType == "radial"):
            const g = document.createElementNS(NS, "linearGradient" if (s.fillType == "linear") else "radialGradient")
            g.id = "c2s-g" + i
            if (s.fillType == "linear") and ((typeof(applyGradientAngle)) == "function"):
                applyGradientAngle(g, s.fillAngle, s.fillScale)
            if ((s.fillType == "radial") and s.fillRadial) and ((typeof(applyRadialShape)) == "function"):
                applyRadialShape(g, s.fillRadial)
            def _cbymy9_80(st):
                stop = document.createElementNS(NS, "stop")
                stop.setAttribute("offset", st.o)
                stop.setAttribute("stop-color", st.c.slice(0, 7))
                stop.setAttribute("stop-opacity", parseInt(st.c.slice(7, 9) or "ff", 16) / 255)
                g.appendChild(stop)
            s.fillStops.forEach(_cbymy9_80)
            defs.appendChild(g)
            fill = ("url(#" + g.id) + ")"
        el = geom(s)
        el.setAttribute("fill", fill.slice(0, 7) if ((fill.length == 9) and (fill[0] == "#")) else fill)
        if (fill.length == 9) and (fill[0] == "#"):
            el.setAttribute("fill-opacity", parseInt(fill.slice(7), 16) / 255)
        if (s.strokeType == "color") and s.strokeWidth:
            el.setAttribute("stroke", s.stroke.slice(0, 7))
            el.setAttribute("stroke-opacity", parseInt(s.stroke.slice(7, 9) or "ff", 16) / 255)
            el.setAttribute("stroke-width", s.strokeWidth)
        if s.opacity < 1:
            el.setAttribute("opacity", s.opacity)
        if (typeof(buildFxFilterInto)) == "function":
            const f = buildFxFilterInto(defs, "c2s-f" + i, s.blur or 0, s.effects)
            if f:
                el.setAttribute("filter", f)
        parent.appendChild(el)
    def _cbymy9_81(s):
        one(s, svg)
    shapes.forEach(_cbymy9_81)
# ---------- The dialog ----------
dlg = None
def open():
    if (typeof(playUISound)) == "function":
        playUISound("click")
    if not dlg:
        build()
    dlg.hidden = False
    update()
    dlg.querySelector("#c2s-css").focus()
def close():
    dlg.hidden = True
def build():
    dlg = document.createElement("div")
    dlg.id = "c2s-back"
    dlg.hidden = True
    dlg.innerHTML = ((((("<div class=\"c2s-dlg\" role=\"dialog\" aria-label=\"CSS to SVG\">" + "<div class=\"c2s-head\"><b>CSS to SVG</b><button type=\"button\" class=\"c2s-x\" title=\"Close\">✕</button></div>") + "<p class=\"c2s-sub\">Paste CSS (just the declarations, or whole rules like <code>.highlight { … }</code>: their names do not matter: every rule styles this one thing) and get real, editable Inkpath shapes! Backgrounds, gradients, borders, rounding, box-shadows, text, <code>var(--…)</code> variables and <code>::before</code> / <code>::after</code> all convert!</p>") + "<div class=\"c2s-presets\"></div>") + "<div class=\"c2s-grid\"><div class=\"c2s-col\"><label>CSS</label><textarea id=\"c2s-css\" spellcheck=\"false\"></textarea><label>Text (optional)</label><input id=\"c2s-text\" maxlength=\"80\" spellcheck=\"false\"></div>") + "<div class=\"c2s-col\"><label>CSS preview</label><div class=\"c2s-stage\" id=\"c2s-html\"></div><label>SVG result <span id=\"c2s-count\"></span></label><div class=\"c2s-stage\"><svg id=\"c2s-svg\" xmlns=\"http://www.w3.org/2000/svg\"></svg></div></div></div>") + "<div class=\"c2s-foot\"><span id=\"c2s-msg\"></span><button type=\"button\" class=\"action-btn c2s-cancel\">Cancel</button><button type=\"button\" class=\"pad-toggle-btn active c2s-go\">Insert as Shapes</button></div></div>"
    document.body.appendChild(dlg)
    pres = dlg.querySelector(".c2s-presets")
    def _cbymy9_82(p):
        const b = document.createElement("button")
        b.type = "button"
        b.className = "action-btn"
        b.textContent = p[0]
        def _cbymy9_83():
            dlg.querySelector("#c2s-css").value = p[1]
            dlg.querySelector("#c2s-text").value = p[2]
            update()
        b.addEventListener("click", _cbymy9_83)
        pres.appendChild(b)
    PRESETS.forEach(_cbymy9_82)
    dlg.querySelector("#c2s-css").value = PRESETS[0][1]
    dlg.querySelector("#c2s-text").value = PRESETS[0][2]
    dlg.querySelector("#c2s-css").addEventListener("input", update)
    dlg.querySelector("#c2s-text").addEventListener("input", update)
    dlg.querySelector(".c2s-x").addEventListener("click", close)
    dlg.querySelector(".c2s-cancel").addEventListener("click", close)
    dlg.querySelector(".c2s-go").addEventListener("click", insert)
    def _cbymy9_84(e):
        if e.target == dlg:
            close()
    dlg.addEventListener("mousedown", _cbymy9_84)
    def _cbymy9_85(e):
        e.stopPropagation()
        if e.key == "Escape":
            close()
    dlg.addEventListener("keydown", _cbymy9_85)
liveStyle = None
def update():
    css = dlg.querySelector("#c2s-css").value
    text = dlg.querySelector("#c2s-text").value
    html = dlg.querySelector("#c2s-html")
    html.innerHTML = ""
    # the CSS preview is the real thing: every rule, variables, ::before and ::after
    if not liveStyle:
        liveStyle = document.createElement("style")
        document.head.appendChild(liveStyle)
    try:
        liveStyle.textContent = scopedCss(parseRules(css), ".c2s-live", True)
    except Exception as e:
        liveStyle.textContent = ""
    el = document.createElement("div")
    el.className = "c2s-live"
    el.textContent = text
    html.appendChild(el)
    let res
    try:
        res = convert(css, text, 20, 20)
    except Exception as e:
        dlg.querySelector("#c2s-msg").textContent = "Could not read that CSS!"
        return
    svg = dlg.querySelector("#c2s-svg")
    const b = res.bounds
    pad = 20
    svg.setAttribute("viewBox", (((((Math.floor(b.x - pad) + " ") + Math.floor(b.y - pad)) + " ") + Math.ceil(b.w + (pad * 2))) + " ") + Math.ceil(b.h + (pad * 2)))
    svg.setAttribute("width", Math.min(320, b.w + (pad * 2)))
    paint(svg, res.shapes)
    dlg.querySelector("#c2s-count").textContent = ((("(" + res.shapes.length) + " shape") + ("" if (res.shapes.length == 1) else "s")) + ")"
    dlg.querySelector("#c2s-msg").textContent = ""
def insert():
    global selectedIndices
    css = dlg.querySelector("#c2s-css").value
    text = dlg.querySelector("#c2s-text").value
    # Drop it in the middle of what you can SEE (zoom + pan included)!
    cx = CANVAS_BOUNDS.width / 2
    cy = CANVAS_BOUNDS.height / 2
    try:
        const vp = document.getElementById("viewport").getBoundingClientRect()
        const m = document.getElementById("drawing-layer").getScreenCTM().inverse()
        const pt = document.getElementById("viewport").createSVGPoint()
        pt.x = vp.left + (vp.width / 2)
        pt.y = vp.top + (vp.height / 2)
        const q = pt.matrixTransform(m)
        cx = Math.max(0, Math.min(CANVAS_BOUNDS.width, q.x))
        cy = Math.max(0, Math.min(CANVAS_BOUNDS.height, q.y))
    except Exception as e:
        pass
    # (the middle of everything, ::before and ::after included)
    res = convert(css, text, 0, 0)
    const b = res.bounds
    dx = Math.round(cx - (b.x + (b.w / 2)))
    dy = Math.round(cy - (b.y + (b.h / 2)))
    def _cbymy9_86(s):
        moveObject(s, dx, dy)
    res.shapes.forEach(_cbymy9_86)
    pushHistory(True)
    first = objects.length
    def _cbymy9_87(s):
        objects.push(s)
    res.shapes.forEach(_cbymy9_87)
    def _cbymy9_88(_, i):
        return first + i
    selectedIndices = res.shapes.map(_cbymy9_88)
    if (typeof(playUISound)) == "function":
        playUISound("snap")
    close()
    render()
window.openCssToSvg = open
window.InkpathCssToSvg = {"convert": convert, "parseGradient": parseGradient}
# A sidebar button, right under the export buttons!
def _cbymy9_89(b):
    return regex("Export PNG", "").test(b.textContent)
exp = [*document.querySelectorAll(".aero-sidebar .action-btn")].find(_cbymy9_89)
if exp:
    const b = document.createElement("button")
    b.className = "action-btn"
    b.type = "button"
    b.textContent = "🎨 CSS to SVG"
    b.title = "Turn CSS into editable vector shapes!"
    b.addEventListener("click", open)
    exp.after(b)
