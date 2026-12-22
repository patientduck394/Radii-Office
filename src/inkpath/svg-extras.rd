# radix: js strict wrap
# =====================================================================
# Inkpath SVG extras: the parts of SVG that Inkpath didn't have yet!
# Stroke      line caps (butt/round/square), line joins (miter/round/bevel), miter limit,
# dash patterns (dashed, dotted, dash-dot, long, or your own numbers) and the dash offset
# Markers     arrowheads and other line ends (arrow, open arrow, dot, square, diamond, bar) on lines and paths
# Fill        the fill rule (nonzero / even-odd), Pattern fills (20 patterns, from stripes to honeycomb),
# gradient size and repeat (pad / reflect / repeat)
# Appearance  blend modes (multiply, screen, overlay...), paint order (stroke behind the fill), flip across and down
# Text        italic, underline, strike-through, letter spacing
# Structure   Group / Ungroup (a real <g>), Images (<image>, from a picture file), a name for each shape (<title>)
# Everything is saved with the drawing (.kv) and written out in the exported SVG and PNG.
# app.js calls inkpathExtras.apply() for every shape, applyGroup() for groups, and sync() after every redraw.
# =====================================================================
NS = "http://www.w3.org/2000/svg"
def $(id):
    return document.getElementById(id)
def make(tag, attrs, text):
    e = document.createElement(tag)
    if attrs:
        forin k in attrs:
            if k == "class":
                e.className = attrs[k]
            else:
                e.setAttribute(k, attrs[k])
    if text != undefined:
        e.textContent = text
    return e
def svgEl(tag, attrs):
    e = document.createElementNS(NS, tag)
    forin k in attrs:
        e.setAttribute(k, attrs[k])
    return e
def num(v, d):
    n = parseFloat(v)
    return n if isFinite(n) else d
# ---------- drawing the extras onto a shape ----------
BLENDS = ["normal", "multiply", "screen", "overlay", "darken", "lighten", "color-dodge", "color-burn", "hard-light", "soft-light", "difference", "exclusion", "hue", "saturation", "color", "luminosity"]
DASHES = [["solid", "Solid"], ["dashed", "Dashed"], ["dotted", "Dotted"], ["dashdot", "Dash-dot"], ["long", "Long dash"], ["custom", "Custom…"]]
MARKERS = [["none", "None"], ["arrow", "Arrow"], ["open", "Open arrow"], ["dot", "Dot"], ["square", "Square"], ["diamond", "Diamond"], ["bar", "Bar"]]
PATTERNS = [["stripes", "Stripes"], ["pinstripes", "Pinstripes"], ["dots", "Dots"], ["staggered", "Staggered dots"], ["grid", "Grid"], ["plaid", "Plaid"], ["checker", "Checker"], ["tiles", "Rounded tiles"], ["bricks", "Bricks"], ["hexagons", "Honeycomb"], ["diamonds", "Diamonds"], ["triangles", "Triangles"], ["hatch", "Cross-hatch"], ["crosses", "Plus signs"], ["stars", "Sparkles"], ["rings", "Rings"], ["dashes", "Dashes"], ["zigzag", "Zigzag"], ["chevrons", "Chevrons"], ["waves", "Waves"]]
def dashArray(obj):
    w = Math.max(0.5, num(obj.strokeWidth, 2))
    switch obj.dashPreset:
        case "dashed":
            return w * 3 + " " + w * 2
        case "dotted":
            return "0.01 " + w * 2
        case "dashdot":
            return w * 4 + " " + w * 2 + " " + w + " " + w * 2
        case "long":
            return w * 8 + " " + w * 3
        case "custom":
            block:
                def keep_v(v):
                    return isFinite(v) and v >= 0
                n = String(obj.dashCustom or "").split(regex(r"[\s,]+", "")).map(parseFloat).filter(keep_v)
                def any_v(v):
                    return v > 0
                return n.join(" ") if n.length and n.some(any_v) else ""
        default:
            return ""
def strokeColorOf(obj):
    if (obj.strokeType or "color") == "none":
        return "#ffffffff"
    if (obj.strokeType == "linear" or obj.strokeType == "radial") and typeof(getStrokeStops) == "function":
        s = getStrokeStops(obj)
        if s and s[0]:
            return s[0].c
    return obj.stroke or "#ffffffff"
def markerEl(kind, color, id, size):
    m = svgEl("marker", {"id": id, "viewBox": "0 0 10 10", "refX": 8 if kind == "arrow" else 5, "refY": 5, "markerWidth": size, "markerHeight": size, "orient": "auto-start-reverse", "markerUnits": "strokeWidth", "overflow": "visible"})
    let s
    if kind == "arrow":
        s = svgEl("path", {"d": "M0 0L10 5L0 10z", "fill": color})
    elif kind == "open":
        s = svgEl("path", {"d": "M1 1L9 5L1 9", "fill": "none", "stroke": color, "stroke-width": 1.8, "stroke-linecap": "round", "stroke-linejoin": "round"})
    elif kind == "dot":
        s = svgEl("circle", {"cx": 5, "cy": 5, "r": 4, "fill": color})
    elif kind == "square":
        s = svgEl("rect", {"x": 1, "y": 1, "width": 8, "height": 8, "fill": color})
    elif kind == "diamond":
        s = svgEl("path", {"d": "M5 0L10 5L5 10L0 5z", "fill": color})
    else:
        s = svgEl("rect", {"x": 4, "y": 0, "width": 2, "height": 10, "fill": color})
    m.appendChild(s)
    return m
def patternEl(obj, id, over):
    size = Math.max(3, num(obj.patternSize, 12))
    ang = num(obj.patternAngle, 0)
    c1 = over and over.c1 or obj.fill or "#a305ffff"
    c2 = over.c2 if over and over.c2 != undefined else obj.patternBg or obj.fill2 or "#ffffff00"
    k = obj.patternKind or "stripes"
    s = size
    h = size / 2
    q = size / 4
    # (most tiles are square; the honeycomb needs a tile as wide as one hexagon and as tall as three of its sides)
    hex = k == "hexagons"
    A = h
    W = Math.sqrt(3) * A if hex else s
    H = 3 * A if hex else s
    p = svgEl("pattern", {"id": id, "patternUnits": "userSpaceOnUse", "width": W, "height": H, "patternTransform": "rotate(" + ang + ")"})
    p.appendChild(svgEl("rect", {"width": W, "height": H, "fill": c2}))
    def add(tag, attrs):
        return p.appendChild(svgEl(tag, attrs))
    def line(d, w, extra):
        return add("path", Object.assign({"d": d, "stroke": c1, "stroke-width": Math.max(0.6, w), "fill": "none"}, extra or {}))
    def f(v):
        return Math.round(v * 100) / 100
    t = Math.max(1, s * 0.14)
    if k == "stripes":
        add("rect", {"width": h, "height": s, "fill": c1})
    elif k == "pinstripes":
        const w = Math.max(1, s * 0.07)
        add("rect", {"width": w, "height": s, "fill": c1})
        add("rect", {"x": h, "width": w, "height": s, "fill": c1})
    elif k == "dots":
        add("circle", {"cx": h, "cy": h, "r": s * 0.22, "fill": c1})
    elif k == "staggered":
        add("circle", {"cx": q, "cy": q, "r": s * 0.15, "fill": c1})
        add("circle", {"cx": 3 * q, "cy": 3 * q, "r": s * 0.15, "fill": c1})
    elif k == "grid":
        add("rect", {"width": s, "height": Math.max(1, s * 0.14), "fill": c1})
        add("rect", {"width": Math.max(1, s * 0.14), "height": s, "fill": c1})
    elif k == "plaid":
        add("rect", {"width": s * 0.4, "height": s, "fill": c1, "opacity": 0.55})
        add("rect", {"width": s, "height": s * 0.4, "fill": c1, "opacity": 0.55})
    elif k == "checker":
        add("rect", {"width": h, "height": h, "fill": c1})
        add("rect", {"x": h, "y": h, "width": h, "height": h, "fill": c1})
    elif k == "tiles":
        add("rect", {"x": s * 0.1, "y": s * 0.1, "width": s * 0.8, "height": s * 0.8, "rx": s * 0.2, "fill": c1})
    elif k == "bricks":
        const w = Math.max(1, s * 0.1)
        line("M0 0H" + s + "M0 " + h + "H" + s, w)
        line("M0 0V" + h + "M" + h + " " + h + "V" + s, w)
    elif k == "hexagons":
        def fn_cx(cx, cy):
            return [[cx, cy - A], [cx + W / 2, cy - A / 2], [cx + W / 2, cy + A / 2], [cx, cy + A], [cx - W / 2, cy + A / 2], [cx - W / 2, cy - A / 2]]
        hexAt = fn_cx
        def each_2([cx, cy]):
            def map_v(v):
                return f(v[0]) + " " + f(v[1])
            return line("M" + hexAt(cx, cy).map(map_v).join("L") + "Z", Math.max(1, s * 0.09), {"stroke-linejoin": "round"})
        [[W / 2, A], [0, 2.5 * A], [W, 2.5 * A], [0, -0.5 * A], [W, -0.5 * A]].forEach(each_2)
    elif k == "diamonds":
        add("path", {"d": "M" + h + " " + f(s * 0.1) + "L" + f(s * 0.9) + " " + h + "L" + h + " " + f(s * 0.9) + "L" + f(s * 0.1) + " " + h + "Z", "fill": c1})
    elif k == "triangles":
        add("path", {"d": "M0 " + s + "L" + h + " 0L" + s + " " + s + "Z", "fill": c1})
    elif k == "hatch":
        const w = Math.max(1, s * 0.12)
        def each_d(d):
            return line(d, w)
        ["M0 " + s + "L" + s + " 0", "M-1 1L1 -1", "M" + (s - 1) + " " + (s + 1) + "L" + (s + 1) + " " + (s - 1), "M0 0L" + s + " " + s, "M-1 " + (s - 1) + "L1 " + (s + 1), "M" + (s - 1) + " -1L" + (s + 1) + " 1"].forEach(each_d)
    elif k == "crosses":
        const w = Math.max(1, s * 0.14)
        add("rect", {"x": h - w / 2, "y": s * 0.22, "width": w, "height": s * 0.56, "fill": c1})
        add("rect", {"x": s * 0.22, "y": h - w / 2, "width": s * 0.56, "height": w, "fill": c1})
    elif k == "stars":
        a = s * 0.1
        add("path", {"d": "M" + h + " " + f(s * 0.12) + "L" + f(h + a) + " " + f(h - a) + "L" + f(s * 0.88) + " " + h + "L" + f(h + a) + " " + f(h + a) + "L" + h + " " + f(s * 0.88) + "L" + f(h - a) + " " + f(h + a) + "L" + f(s * 0.12) + " " + h + "L" + f(h - a) + " " + f(h - a) + "Z", "fill": c1})
    elif k == "rings":
        add("circle", {"cx": h, "cy": h, "r": s * 0.36, "fill": "none", "stroke": c1, "stroke-width": Math.max(1, s * 0.09)})
        add("circle", {"cx": h, "cy": h, "r": s * 0.1, "fill": c1})
    elif k == "dashes":
        add("rect", {"x": 0, "y": s * 0.18, "width": h, "height": Math.max(1, s * 0.13), "rx": s * 0.06, "fill": c1})
        add("rect", {"x": h, "y": s * 0.68, "width": h, "height": Math.max(1, s * 0.13), "rx": s * 0.06, "fill": c1})
    elif k == "zigzag":
        line("M0 " + f(s * 0.7) + "L" + h + " " + f(s * 0.25) + "L" + s + " " + f(s * 0.7), t, {"stroke-linejoin": "miter"})
    elif k == "chevrons":
        const w = Math.max(1, s * 0.1)
        line("M0 " + f(s * 0.1) + "L" + h + " " + f(s * 0.4) + "L" + s + " " + f(s * 0.1), w)
        line("M0 " + f(s * 0.6) + "L" + h + " " + f(s * 0.9) + "L" + s + " " + f(s * 0.6), w)
    else:
        line("M0 " + h + "Q" + q + " 0 " + h + " " + h + "T" + s + " " + h, Math.max(1, s * 0.13))
    return p
# a gradient for a pattern's lines or background (linear, with an angle, or radial): color 1, any steps between, color 2
def gradientFor(kind, id, a, b, angle, mids):
    g = svgEl("radialGradient" if kind == "radial" else "linearGradient", {"id": id})
    if kind != "radial" and typeof(applyGradientAngle) == "function":
        applyGradientAngle(g, angle or 0, 1)
    def map_m(m):
        return [m.o, m.c]
    def each_3([o, c]):
        st = stopStyle(c, "#000000ff")
        g.appendChild(svgEl("stop", {"offset": o, "stop-color": st.color, "stop-opacity": st.opacity}))
    [[0, a]].concat(cleanSteps(mids).map(map_m), [[1, b]]).forEach(each_3)
    return g
# the steps between a pattern gradient's two colors: [{ o: 0..1, c: '#rrggbbaa' }], sorted, bad ones dropped
def cleanSteps(list):
    def keep_m(m):
        return m and isFinite(m.o) and typeof(m.c) == "string"
    def map_m_2(m):
        return {"o": Math.min(0.99, Math.max(0.01, +m.o)), "c": m.c}
    def compare_x(x, y):
        return x.o - y.o
    return (list if Array.isArray(list) else []).filter(keep_m).map(map_m_2).sort(compare_x)
# A pattern whose lines and/or background fade from one color to another across the WHOLE shape.
# (A gradient inside an ordinary pattern would start over in every tile, so the pattern is ONE tile the size of the shape:
# the background is a gradient rectangle, and the lines are the small pattern used as a mask over a gradient rectangle.)
def layeredPattern(obj, id):
    fgG = obj.patternFgGrad
    bgG = obj.patternBgGrad
    if not fgG and not bgG:
        return False
    bb = shapeBBox(obj)
    if not (bb.w > 0 and bb.h > 0):
        return False
    c1 = obj.fill or "#a305ffff"
    c1b = obj.patternFg2 or "#38bdf8ff"
    c2 = obj.patternBg or obj.fill2 or "#ffffff00"
    c2b = obj.patternBg2 or "#bae6fdff"
    W = bb.w
    H = bb.h
    outer = svgEl("pattern", {"id": id, "patternUnits": "userSpaceOnUse", "x": bb.x, "y": bb.y, "width": W, "height": H})
    if bgG:
        defs.appendChild(gradientFor(bgG, id + "-bg", c2, c2b, obj.patternBgAngle, obj.patternBgStops))
        outer.appendChild(svgEl("rect", {"width": W, "height": H, "fill": "url(#" + id + "-bg)"}))
    else:
        outer.appendChild(svgEl("rect", {"width": W, "height": H, "fill": c2}))
    if fgG:
        defs.appendChild(patternEl(obj, id + "-in", {"c1": "#ffffff", "c2": "#00000000"}))
        mk = svgEl("mask", {"id": id + "-mk", "maskUnits": "userSpaceOnUse", "x": 0, "y": 0, "width": W, "height": H})
        mk.appendChild(svgEl("rect", {"width": W, "height": H, "fill": "url(#" + id + "-in)"}))
        defs.appendChild(mk)
        defs.appendChild(gradientFor(fgG, id + "-fg", c1, c1b, obj.patternFgAngle, obj.patternFgStops))
        outer.appendChild(svgEl("rect", {"width": W, "height": H, "fill": "url(#" + id + "-fg)", "mask": "url(#" + id + "-mk)"}))
    else:
        defs.appendChild(patternEl(obj, id + "-in", {"c1": c1, "c2": "#00000000"}))
        outer.appendChild(svgEl("rect", {"width": W, "height": H, "fill": "url(#" + id + "-in)"}))
    defs.appendChild(outer)
    return True
# called for every shape app.js draws (el: the SVG element, obj: its data, idp: an id that is unique to it)
def apply(el, obj, idp):
    if not el or not obj:
        return
    t = obj.type
    id = String(idp)
    if t != "image":
        dash = dashArray(obj)
        cap = obj.linecap or ("round" if obj.dashPreset == "dotted" else "")
        if cap and cap != "butt":
            el.setAttribute("stroke-linecap", cap)
        if obj.linejoin and obj.linejoin != "miter":
            el.setAttribute("stroke-linejoin", obj.linejoin)
        if obj.miterlimit and obj.miterlimit != 4:
            el.setAttribute("stroke-miterlimit", obj.miterlimit)
        if dash:
            el.setAttribute("stroke-dasharray", dash)
        if dash and obj.dashOffset:
            el.setAttribute("stroke-dashoffset", obj.dashOffset)
        if obj.fillRule == "evenodd":
            el.setAttribute("fill-rule", "evenodd")
            el.setAttribute("clip-rule", "evenodd")
        if obj.paintOrder == "stroke":
            el.setAttribute("paint-order", "stroke fill markers")
        # gradients: size and repeat
        if obj.gradSpread and obj.gradSpread != "pad":
            g = document.getElementById("grad-" + id)
            if g:
                g.setAttribute("spreadMethod", obj.gradSpread)
        # line ends
        if (t == "line" or t == "path") and (obj.markerStart and obj.markerStart != "none" or obj.markerEnd and obj.markerEnd != "none"):
            col = strokeColorOf(obj)
            size = Math.max(1, num(obj.markerSize, 3))
            def each_4([prop, tag, attr]):
                if not obj[prop] or obj[prop] == "none":
                    return
                mid = "mk-" + id + "-" + tag
                defs.appendChild(markerEl(obj[prop], col, mid, size))
                el.setAttribute(attr, "url(#" + mid + ")")
            [["markerStart", "s", "marker-start"], ["markerEnd", "e", "marker-end"]].forEach(each_4)
        # pattern fill
        if obj.fillType == "pattern":
            pid = "pat-" + id
            if not layeredPattern(obj, pid):
                defs.appendChild(patternEl(obj, pid))
            el.setAttribute("fill", "url(#" + pid + ")")
        if t == "text":
            if obj.italic:
                el.setAttribute("font-style", "italic")
            deco = ["underline" if obj.underline else "", "line-through" if obj.strike else ""].filter(Boolean).join(" ")
            if deco:
                el.setAttribute("text-decoration", deco)
            if obj.letterSpacing:
                el.setAttribute("letter-spacing", obj.letterSpacing)
    common(el, obj)
# what every shape and group can have: blend mode, flips, a name
def common(el, obj):
    if obj.blend and obj.blend != "normal":
        el.style.mixBlendMode = obj.blend
    if obj.flipX or obj.flipY:
        bb = shapeBBox(obj)
        c = {"x": bb.x + bb.w / 2, "y": bb.y + bb.h / 2}
        sx = -1 if obj.flipX else 1
        sy = -1 if obj.flipY else 1
        # (the middle of what you see, text included)
        flip = "translate(" + c.x + " " + c.y + ") scale(" + sx + " " + sy + ") translate(" + -c.x + " " + -c.y + ")"
        el.setAttribute("transform", ((el.getAttribute("transform") or "") + " " + flip).trim())
    if obj.name:
        ti = document.createElementNS(NS, "title")
        ti.textContent = obj.name
        el.insertBefore(ti, el.firstChild)
def applyGroup(g, obj):
    if g and obj:
        common(g, obj)
# ---------- changing the selection ----------
def picked():
    def map_i(i):
        return objects[i]
    return (selectedIndices if typeof(selectedIndices) != "undefined" else []).map(map_i).filter(Boolean)
def isBox(o):
    return o and Array.isArray(o.children)
def leaves(o, out):
    out = out or []
    if isBox(o):
        def each_c(c):
            return leaves(c, out)
        o.children.forEach(each_c)
        if o.clip:
            leaves(o.clip, out)
        if o.mask:
            leaves(o.mask, out)
    else:
        out.push(o)
    return out
# deep: a group passes style props down to everything inside it
def setProp(prop, value, deep):
    list = picked()
    if not list.length:
        return
    pushHistory(False)
    def each_o(o):
        def each_x(x):
            if value == undefined or value == "" or value == False:
                del x[prop]
            else:
                x[prop] = value
        (leaves(o) if deep else [o]).forEach(each_x)
    list.forEach(each_o)
    render()
def first():
    return picked()[0]
def getAll(prop, deep):
    def flat_map_o(o):
        return leaves(o) if deep else [o]
    def map_o(o):
        return o[prop]
    v = picked().flatMap(flat_map_o).map(map_o)
    return v[0] if v.length else undefined
# ---------- the inspector controls ----------
ui = {}
def group(label, node, id):
    g = make("div", {"class": "control-group", "id": id or ""})
    if label:
        g.appendChild(make("label", None, label))
    g.appendChild(node)
    return g
def select(options, onchange):
    s = make("select")
    def each_5([v, l]):
        return s.appendChild(make("option", {"value": v}, l))
    options.forEach(each_5)
    def on_change():
        return onchange(s.value)
    s.addEventListener("change", on_change)
    return s
def seg(options, onpick):
    box = make("div", {"class": "segmented-control mini-seg", "role": "group"})
    box.style.cssText = "display:grid;grid-template-columns:repeat(" + options.length + ",1fr);"
    def each_6([v, l]):
        b = make("button", {"type": "button", "class": "seg-btn", "data-v": v}, l)
        def on_click():
            return onpick(v)
        b.addEventListener("click", on_click)
        box.appendChild(b)
    options.forEach(each_6)
    return box
def range(min, max, step, oninput):
    r = make("input", {"type": "range", "class": "prop-slider", "min": min, "max": max, "step": step})
    r.style.cssText = "width:100%;min-width:0;box-sizing:border-box;"
    def on_input():
        return oninput(parseFloat(r.value))
    r.addEventListener("input", on_input)
    return r
def toggleBtn(label, title, onclick):
    b = make("button", {"type": "button", "class": "action-btn", "title": title}, label)
    b.addEventListener("click", onclick)
    return b
def markSeg(box, val):
    def each_b(b):
        return b.classList.toggle("active", b.getAttribute("data-v") == val)
    return box.querySelectorAll(".seg-btn").forEach(each_b)
def build():
    design = $("panel-design")
    stroke = $("subpanel-stroke")
    fill = $("subpanel-fill")
    if not design or not stroke or not fill or ui.built:
        return
    ui.built = True
    # Design tab: appearance, flips, name, text styling
    design.appendChild(make("span", {"class": "section-label", "id": "lbl-extras"}, "SVG Extras"))
    def map_b(b):
        return [b, b.replace(regex(r"-", "g"), " ")]
    def select_fn_v(v):
        return setProp("blend", "" if v == "normal" else v)
    ui.blend = select(BLENDS.map(map_b), select_fn_v)
    design.appendChild(group("Blend Mode", ui.blend, "grp-blend"))
    flips = make("div", {"class": "layer-buttons"})
    def toggle_btn_fn():
        return setProp("flipX", "" if first() and first().flipX else True)
    ui.flipX = toggleBtn("⇆ Flip across", "Mirror left to right", toggle_btn_fn)
    def toggle_btn_fn_2():
        return setProp("flipY", "" if first() and first().flipY else True)
    ui.flipY = toggleBtn("⇅ Flip down", "Mirror top to bottom", toggle_btn_fn_2)
    flips.appendChild(ui.flipX)
    flips.appendChild(ui.flipY)
    design.appendChild(group("Flip", flips, "grp-flip"))
    ui.name = make("input", {"type": "text", "placeholder": "Shown as the shape's SVG <title>"})
    def on_change_2():
        return setProp("name", ui.name.value.trim())
    ui.name.addEventListener("change", on_change_2)
    design.appendChild(group("Name (title)", ui.name, "grp-name"))
    # text
    tx = make("div", {"id": "grp-extras-text"})
    tx.appendChild(make("span", {"class": "section-label"}, "Text Style"))
    tb = make("div", {"class": "layer-buttons"})
    def toggle_btn_fn_3():
        return setProp("italic", "" if first() and first().italic else True)
    ui.italic = toggleBtn("𝘐 Italic", "Italic", toggle_btn_fn_3)
    def toggle_btn_fn_4():
        return setProp("underline", "" if first() and first().underline else True)
    ui.underline = toggleBtn("U̲ Underline", "Underline", toggle_btn_fn_4)
    def toggle_btn_fn_5():
        return setProp("strike", "" if first() and first().strike else True)
    ui.strike = toggleBtn("S̶ Strike", "Strike-through", toggle_btn_fn_5)
    def each_b_2(b):
        return tb.appendChild(b)
    [ui.italic, ui.underline, ui.strike].forEach(each_b_2)
    tx.appendChild(tb)
    ui.spacing = make("input", {"type": "number", "step": "0.5", "min": "-5", "max": "40", "value": "0"})
    def on_change_3():
        return setProp("letterSpacing", num(ui.spacing.value, 0) or "")
    ui.spacing.addEventListener("change", on_change_3)
    tx.appendChild(group("Letter spacing (px)", ui.spacing))
    design.appendChild(tx)
    ui.textBox = tx
    # Stroke tab
    sx = make("div", {"id": "grp-extras-stroke"})
    sx.appendChild(make("span", {"class": "section-label"}, "Stroke Style"))
    def seg_fn_v(v):
        return setProp("linecap", "" if v == "butt" else v, True)
    ui.cap = seg([["butt", "Butt"], ["round", "Round"], ["square", "Square"]], seg_fn_v)
    sx.appendChild(group("Line cap", ui.cap))
    def seg_fn_v_2(v):
        return setProp("linejoin", "" if v == "miter" else v, True)
    ui.join = seg([["miter", "Miter"], ["round", "Round"], ["bevel", "Bevel"]], seg_fn_v_2)
    sx.appendChild(group("Line join", ui.join))
    def range_fn_v(v):
        return setProp("miterlimit", "" if v == 4 else v, True)
    ui.miter = range(1, 20, 0.5, range_fn_v)
    ui.miterLbl = make("label", None, "Miter limit (4)")
    mg = make("div", {"class": "control-group"})
    mg.appendChild(ui.miterLbl)
    mg.appendChild(ui.miter)
    sx.appendChild(mg)
    def select_fn_v_2(v):
        return setProp("dashPreset", "" if v == "solid" else v, True)
    ui.dash = select(DASHES, select_fn_v_2)
    sx.appendChild(group("Dash pattern", ui.dash))
    ui.dashCustom = make("input", {"type": "text", "placeholder": "e.g. 12 4 2 4", "spellcheck": "false"})
    def on_change_4():
        return setProp("dashCustom", ui.dashCustom.value.trim(), True)
    ui.dashCustom.addEventListener("change", on_change_4)
    ui.dashCustomGrp = group("Custom dashes (dash gap …)", ui.dashCustom)
    sx.appendChild(ui.dashCustomGrp)
    def range_fn_v_2(v):
        return setProp("dashOffset", v or "", True)
    ui.dashOff = range(0, 100, 1, range_fn_v_2)
    ui.dashOffLbl = make("label", None, "Dash offset (0)")
    ui.dashOffGrp = make("div", {"class": "control-group"})
    ui.dashOffGrp.appendChild(ui.dashOffLbl)
    ui.dashOffGrp.appendChild(ui.dashOff)
    sx.appendChild(ui.dashOffGrp)
    def toggle_btn_fn_6():
        return setProp("paintOrder", "" if getAll("paintOrder", True) == "stroke" else "stroke", True)
    ui.order = toggleBtn("Stroke behind fill", "Paint the stroke first, so the fill sits on top of it (paint-order)", toggle_btn_fn_6)
    sx.appendChild(group("Paint order", ui.order))
    # markers
    mk = make("div", {"id": "grp-extras-markers"})
    mk.appendChild(make("span", {"class": "section-label"}, "Line Ends (Markers)"))
    def select_fn_v_3(v):
        return setProp("markerStart", "" if v == "none" else v)
    ui.mStart = select(MARKERS, select_fn_v_3)
    mk.appendChild(group("Start", ui.mStart))
    def select_fn_v_4(v):
        return setProp("markerEnd", "" if v == "none" else v)
    ui.mEnd = select(MARKERS, select_fn_v_4)
    mk.appendChild(group("End", ui.mEnd))
    def range_fn_v_3(v):
        return setProp("markerSize", "" if v == 3 else v)
    ui.mSize = range(1, 8, 0.5, range_fn_v_3)
    ui.mSizeLbl = make("label", None, "Marker size (3)")
    msg = make("div", {"class": "control-group"})
    msg.appendChild(ui.mSizeLbl)
    msg.appendChild(ui.mSize)
    mk.appendChild(msg)
    sx.appendChild(mk)
    ui.markerBox = mk
    stroke.appendChild(sx)
    # Fill tab
    fx = make("div", {"id": "grp-extras-fill"})
    fx.appendChild(make("span", {"class": "section-label"}, "Fill Extras"))
    def seg_fn_v_3(v):
        return setProp("fillRule", "" if v == "nonzero" else v, True)
    ui.rule = seg([["nonzero", "Nonzero"], ["evenodd", "Even-odd"]], seg_fn_v_3)
    fx.appendChild(group("Fill rule (overlapping paths)", ui.rule))
    # pattern fill controls
    pt = make("div", {"id": "grp-extras-pattern"})
    def select_fn_v_5(v):
        return setProp("patternKind", v, True)
    ui.pKind = select(PATTERNS, select_fn_v_5)
    pt.appendChild(group("Pattern", ui.pKind))
    def range_fn_v_4(v):
        return setProp("patternSize", v, True)
    ui.pSize = range(4, 60, 1, range_fn_v_4)
    ui.pSizeLbl = make("label", None, "Pattern size (12px)")
    psg = make("div", {"class": "control-group"})
    psg.appendChild(ui.pSizeLbl)
    psg.appendChild(ui.pSize)
    pt.appendChild(psg)
    def range_fn_v_5(v):
        return setProp("patternAngle", v or "", True)
    ui.pAngle = range(0, 180, 1, range_fn_v_5)
    ui.pAngleLbl = make("label", None, "Pattern angle (0°)")
    pag = make("div", {"class": "control-group"})
    pag.appendChild(ui.pAngleLbl)
    pag.appendChild(ui.pAngle)
    pt.appendChild(pag)
    # The pattern's colors: the lines use Fill Color 1 (its button gets a gradient toggle, below), the background has its own button.
    # The toggle next to a color button cycles Full (one plain color) > Linear > Radial; a gradient shows a second color (and an angle).
    ui.fgToggle = gradToggle("fg")
    fillSwatch = $("fill-swatch")
    if fillSwatch and fillSwatch.parentNode:
        const row = make("div", {"class": "pgrad-row"})
        fillSwatch.parentNode.insertBefore(row, fillSwatch)
        row.appendChild(fillSwatch)
        row.appendChild(ui.fgToggle)
    ui.fg2 = colorPicker("pfg2", "patternFg2", "Lines color 2 (the lines fade to this)", "Pick the second color of the lines gradient")
    pt.appendChild(ui.fg2.group)
    ui.fgSteps = stepTrack("fg")
    pt.appendChild(ui.fgSteps.group)
    def range_fn_v_6(v):
        return setProp("patternFgAngle", v or "", True)
    ui.fgAngle = range(0, 360, 1, range_fn_v_6)
    ui.fgAngleLbl = make("label", None, "Lines gradient angle (0°)")
    ui.fgAngleGrp = make("div", {"class": "control-group"})
    ui.fgAngleGrp.appendChild(ui.fgAngleLbl)
    ui.fgAngleGrp.appendChild(ui.fgAngle)
    pt.appendChild(ui.fgAngleGrp)
    ui.bg = colorPicker("pbg", "patternBg", "Pattern background", "Pick the pattern background color")
    ui.bgToggle = gradToggle("bg")
    ui.bg.row.appendChild(ui.bgToggle)
    pt.appendChild(ui.bg.group)
    ui.bg2 = colorPicker("pbg2", "patternBg2", "Background color 2 (the background fades to this)", "Pick the second color of the background gradient")
    pt.appendChild(ui.bg2.group)
    ui.bgSteps = stepTrack("bg")
    pt.appendChild(ui.bgSteps.group)
    def range_fn_v_7(v):
        return setProp("patternBgAngle", v or "", True)
    ui.bgAngle = range(0, 360, 1, range_fn_v_7)
    ui.bgAngleLbl = make("label", None, "Background gradient angle (0°)")
    ui.bgAngleGrp = make("div", {"class": "control-group"})
    ui.bgAngleGrp.appendChild(ui.bgAngleLbl)
    ui.bgAngleGrp.appendChild(ui.bgAngle)
    pt.appendChild(ui.bgAngleGrp)
    fx.appendChild(pt)
    ui.patternBox = pt
    # gradient size and repeat
    gd = make("div", {"id": "grp-extras-gradient"})
    def range_fn_v_8(v):
        list = picked()
        if not list.length:
            return
        pushHistory(False)
        def each_o_2(o):
            def each_x_2(x):
                if x.fillType == "linear":
                    if v >= 100:
                        del x.fillScale
                    else:
                        x.fillScale = v / 100
                elif x.fillType == "radial":
                    if v >= 100:
                        del x.fillRadial
                    else:
                        x.fillRadial = {"cx": 0.5, "cy": 0.5, "rx": v / 200, "ry": v / 200}
            return leaves(o).forEach(each_x_2)
        list.forEach(each_o_2)
        render()
    ui.gSize = range(10, 100, 1, range_fn_v_8)
    ui.gSizeLbl = make("label", None, "Gradient size (100%)")
    gsg = make("div", {"class": "control-group"})
    gsg.appendChild(ui.gSizeLbl)
    gsg.appendChild(ui.gSize)
    gd.appendChild(gsg)
    def seg_fn_v_4(v):
        return setProp("gradSpread", "" if v == "pad" else v, True)
    ui.spread = seg([["pad", "Pad"], ["reflect", "Reflect"], ["repeat", "Repeat"]], seg_fn_v_4)
    gd.appendChild(group("Gradient repeat (shrink the size to see it)", ui.spread))
    fx.appendChild(gd)
    ui.gradBox = gd
    fill.appendChild(fx)
    # the Pattern button in the Fill Style row
    const row = document.querySelector("#grp-fill-type .fill-style-seg")
    if row:
        b = make("button", {"type": "button", "id": "filltype-pattern", "class": "fill-seg-btn", "data-tooltip": "Pattern fill", "aria-label": "Pattern fill"})
        b.innerHTML = "<svg viewBox=\"0 0 16 16\" width=\"26\" height=\"26\"><defs><pattern id=\"ft-pat\" width=\"4\" height=\"4\" patternUnits=\"userSpaceOnUse\" patternTransform=\"rotate(45)\"><rect width=\"2\" height=\"4\" fill=\"currentColor\"/></pattern></defs><rect x=\"2\" y=\"2\" width=\"12\" height=\"12\" rx=\"3\" fill=\"url(#ft-pat)\"/></svg>"
        def on_click_2():
            list = picked()
            if not list.length:
                return
            pushHistory(True)
            def each_o_3(o):
                def each_x_3(x):
                    x.fillType = "pattern"
                    if not x.patternKind:
                        x.patternKind = "stripes"
                return leaves(o).forEach(each_x_3)
            list.forEach(each_o_3)
            render()
        b.addEventListener("click", on_click_2)
        none = $("filltype-none")
        row.insertBefore(b, none or None)
        ui.patternBtn = b
# a color button that opens Inkpath's own color picker popup (H, S, V, A sliders, hex, Pick from canvas), the same as Fill Color
def colorPicker(prefix, prop, label, hint):
    const group = make("div", {"class": "control-group", "style": "position:relative;"})
    group.appendChild(make("label", None, label))
    row = make("div", {"class": "pgrad-row"})
    holder = make("div")
    def map_r(r):
        k, l, mn, mx, val, u = r.split("|")
        return "<div class=\"popup-row\"><label>" + l + " <span id=\"val-" + prefix + "-" + k + "\">" + val + "</span>" + u + "</label><input type=\"range\" id=\"insp-" + prefix + "-" + k + "\" min=\"" + mn + "\" max=\"" + mx + "\" step=\"1\" value=\"" + val + "\"></div>"
    holder.innerHTML = "<button type=\"button\" id=\"" + prefix + "-swatch\" class=\"color-swatch\" title=\"" + hint + "\">--</button>" + "<div id=\"" + prefix + "-popup\" class=\"color-popup\" style=\"display:none;\">" + ["h|H|0|360|0|°", "s|S|0|100|0|%", "v|V|0|100|100|%", "a|A|0|100|100|%"].map(map_r).join("") + "<div class=\"popup-preview-row\"><span id=\"" + prefix + "-preview\" class=\"popup-preview\"></span><input id=\"" + prefix + "-hex\" class=\"popup-hex-input\" value=\"#ffffffff\" spellcheck=\"false\" autocomplete=\"off\" maxlength=\"9\"></div>" + "<button type=\"button\" class=\"popup-pick-btn\" id=\"" + prefix + "-pick\">Pick from canvas</button></div>"
    swatch = holder.firstElementChild
    row.appendChild(swatch)
    group.appendChild(row)
    while holder.firstChild:
        group.appendChild(holder.firstChild)
    def on_click_3(e):
        return toggleColorPopup(prefix + "-popup", e)
    swatch.addEventListener("click", on_click_3)
    def each_k(k):
        def on_input_2():
            return colorChanged(prefix, prop)
        return group.querySelector("#insp-" + prefix + "-" + k).addEventListener("input", on_input_2)
    ["h", "s", "v", "a"].forEach(each_k)
    def on_change_5():
        return setColorFromHex(prefix, prop)
    group.querySelector("#" + prefix + "-hex").addEventListener("change", on_change_5)
    def on_click_4(e):
        return pickFromCanvas(prefix, prop, e)
    group.querySelector("#" + prefix + "-pick").addEventListener("click", on_click_4)
    return {"group": group, "row": row, "swatch": swatch}
def colorChanged(prefix, prop):
    c = updateColorFromHSVA(prefix, prop)
    if c is null:
        return
    def each_o_4(o):
        return deep(o, prop, c)
    picked().forEach(each_o_4)
    render()
    pop = $(prefix + "-popup")
    if pop:
        pop.style.display = "flex"
# the gradient toggle next to a color button: an icon shows the current kind, a click goes to the next one
GRAD_NAMES = {"": "Full (one plain color)", "linear": "Linear gradient", "radial": "Radial gradient"}
GRAD_NEXT = {"": "linear", "linear": "radial", "radial": ""}
def gradIcon(mode, slot):
    head = "<svg viewBox=\"0 0 16 16\" width=\"22\" height=\"22\" aria-hidden=\"true\">"
    if mode == "linear":
        return head + "<defs><linearGradient id=\"pgi-" + slot + "-l\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0\" stop-color=\"#FF60C5\"/><stop offset=\"1\" stop-color=\"#38bdf8\"/></linearGradient></defs><rect x=\"2\" y=\"2\" width=\"12\" height=\"12\" rx=\"3\" fill=\"url(#pgi-" + slot + "-l)\"/></svg>"
    if mode == "radial":
        return head + "<defs><radialGradient id=\"pgi-" + slot + "-r\"><stop offset=\"0\" stop-color=\"#FF60C5\"/><stop offset=\"1\" stop-color=\"#38bdf8\"/></radialGradient></defs><circle cx=\"8\" cy=\"8\" r=\"6\" fill=\"url(#pgi-" + slot + "-r)\"/></svg>"
    return head + "<rect x=\"2\" y=\"2\" width=\"12\" height=\"12\" rx=\"3\" fill=\"currentColor\"/></svg>"
# Gradient steps: a bar showing the gradient, a marker for each step between color 1 and color 2
# (drag to move it, click the bar to add one there), + Step / - Step, and a color picker for the selected step
STEP_KEY = {"fg": "patternFgStops", "bg": "patternBgStops"}
def stepTrack(slot):
    key = STEP_KEY[slot]
    what = "Lines" if slot == "fg" else "Background"
    if not ui.stepSel:
        ui.stepSel = {"fg": -1, "bg": -1}
    grp = make("div", {"class": "control-group pstep-group"})
    grp.appendChild(make("label", None, what + " gradient steps"))
    track = make("div", {"class": "pstep-track", "title": "Click the bar to add a step there; drag a step to move it", "role": "group", "aria-label": what + " gradient steps"})
    track.style.cssText = "position:relative;height:22px;border-radius:8px;border:1px solid rgba(0,0,0,.35);margin:4px 8px 6px;cursor:copy;box-shadow:inset 0 1px 2px rgba(0,0,0,.25);"
    grp.appendChild(track)
    btns = make("div", {"style": "display:flex;gap:6px;flex-wrap:wrap;"})
    add = make("button", {"type": "button", "class": "action-btn pstep-add", "title": "Add a step in the widest gap"}, "+ Step")
    del_ = make("button", {"type": "button", "class": "action-btn pstep-del", "title": "Remove the selected step"}, "− Step")
    def each_b_3(b):
        b.style.cssText = "flex:1;min-width:0;padding:4px 8px;"
        btns.appendChild(b)
    [add, del_].forEach(each_b_3)
    grp.appendChild(btns)
    pick = colorPicker("pfgs" if slot == "fg" else "pbgs", "patternFgStep" if slot == "fg" else "patternBgStep", "Selected step color", "Pick the selected step's color")
    grp.appendChild(pick.group)
    def ends():
        f = leaves(first())[0] or {}
        return [f.fill or "#a305ffff", f.patternFg2 or "#38bdf8ff"] if slot == "fg" else [f.patternBg or f.fill2 or "#ffffff00", f.patternBg2 or "#bae6fdff"]
    def colorAt(t):
        f = leaves(first())[0] or {}
        e = ends()
        all = [{"o": 0, "c": e[0]}].concat(cleanSteps(f[key]), [{"o": 1, "c": e[1]}])
        return sampleGradientAt(all, t) if typeof(sampleGradientAt) == "function" else e[0]
    def change(fn, history):
        list = picked()
        if not list.length:
            return
        if history != False:
            pushHistory(False)
        def each_o_5(o):
            def each_x_4(x):
                x[key] = x[key] if Array.isArray(x[key]) else []
                fn(x[key])
                if not x[key].length:
                    del x[key]
            return leaves(o).forEach(each_x_4)
        list.forEach(each_o_5)
        render()
    def addAt(t):
        c = colorAt(t)
        def change_fn_st(st):
            return st.push({"o": t, "c": c})
        change(change_fn_st)
        f = leaves(first())[0] or {}
        ui.stepSel[slot] = (f[key] or []).length - 1
        render()
    def on_click_5():
        f = leaves(first())[0] or {}
        def map_m_3(m):
            return m.o
        pts = [0].concat(cleanSteps(f[key]).map(map_m_3), [1])
        best = 0.5
        gap = -1
        cfor let i = 1; i < pts.length; i += 1:
            if pts[i] - pts[i - 1] > gap:
                gap = pts[i] - pts[i - 1]
                best = (pts[i] + pts[i - 1]) / 2
        addAt(Math.round(best * 1000) / 1000)
    add.addEventListener("click", on_click_5)
    def on_click_6():
        i = ui.stepSel[slot]
        if i < 0:
            if typeof(showToast) == "function":
                showToast("Pick a step on the bar first!")
            return
        def change_fn_st_2(st):
            return st.splice(i, 1)
        change(change_fn_st_2)
        ui.stepSel[slot] = -1
        render()
    del_.addEventListener("click", on_click_6)
    def on_click_7(e):
        if e.target != track:
            return
        r = track.getBoundingClientRect()
        addAt(Math.round(Math.min(0.99, Math.max(0.01, (e.clientX - r.left) / r.width)) * 1000) / 1000)
    track.addEventListener("click", on_click_7)
    def on_pointerdown(e):
        m = e.target.closest and e.target.closest(".pstep-marker")
        if not m:
            return
        e.preventDefault()
        i = +m.dataset.i
        ui.stepSel[slot] = i
        pushHistory(False)
        r = track.getBoundingClientRect()
        def move(ev):
            o = Math.round(Math.min(0.99, Math.max(0.01, (ev.clientX - r.left) / r.width)) * 1000) / 1000
            def change_fn_st_3(st):
                if st[i]:
                    st[i].o = o
            change(change_fn_st_3, False)
        def up():
            window.removeEventListener("pointermove", move)
            window.removeEventListener("pointerup", up)
            render()
        window.addEventListener("pointermove", move)
        window.addEventListener("pointerup", up)
        render()
    track.addEventListener("pointerdown", on_pointerdown)
    return {"group": grp, "track": track, "picker": pick, "del": del_, "slot": slot}
def paintSteps(t, f):
    if not t:
        return
    def show(node, on):
        if node:
            node.style.display = "" if on else "none"
    key = STEP_KEY[t.slot]
    list = f[key] if Array.isArray(f[key]) else []
    e = [f.fill or "#a305ffff", f.patternFg2 or "#38bdf8ff"] if t.slot == "fg" else [f.patternBg or f.fill2 or "#ffffff00", f.patternBg2 or "#bae6fdff"]
    all = [{"o": 0, "c": e[0]}].concat(cleanSteps(list), [{"o": 1, "c": e[1]}])
    # (a checkerboard under the bar shows see-through colors)
    def map_m_4(m):
        return m.c + " " + Math.round(m.o * 1000) / 10 + "%"
    t.track.style.background = "linear-gradient(to right, " + all.map(map_m_4).join(", ") + "), repeating-conic-gradient(#cbd5e1 0 25%, #ffffff 0 50%) 0 0 / 10px 10px"
    sel = ui.stepSel[t.slot]
    if sel >= list.length:
        sel = ui.stepSel[t.slot] = -1
    def map_m_5(m, i):
        return "<button type=\"button\" class=\"pstep-marker\" data-i=\"" + i + "\" title=\"Step " + (i + 1) + " (" + Math.round(m.o * 100) + "%)\" aria-label=\"Gradient step " + (i + 1) + "\" style=\"position:absolute;top:50%;left:" + m.o * 100 + "%;width:14px;height:26px;margin:-13px 0 0 -7px;padding:0;border-radius:6px;cursor:ew-resize;background:" + m.c + ";border:2px solid " + ("#0ea5e9" if i == sel else "#ffffff") + ";box-shadow:0 0 0 1px rgba(0,0,0,.55)" + (",0 0 0 4px rgba(14,165,233,.35)" if i == sel else "") + ";\"></button>"
    t.track.innerHTML = list.map(map_m_5).join("")
    show(t.picker.group, sel >= 0)
    t.del.disabled = sel < 0
    if sel >= 0:
        syncColorPopup("pfgs" if t.slot == "fg" else "pbgs", list[sel].c, "#ffffffff")
def gradToggle(slot):
    key = "patternFgGrad" if slot == "fg" else "patternBgGrad"
    key2 = "patternFg2" if slot == "fg" else "patternBg2"
    dflt = "#38bdf8ff" if slot == "fg" else "#bae6fdff"
    b = make("button", {"type": "button", "class": "pgrad-btn", "data-slot": slot})
    def on_click_8(e):
        e.stopPropagation()
        e.preventDefault()
        f = leaves(first())[0] or {}
        next = GRAD_NEXT[f[key] or ""]
        if next:
            def each_o_6(o):
                def each_x_5(x):
                    if not x[key2]:
                        x[key2] = dflt
                return leaves(o).forEach(each_x_5)
            picked().forEach(each_o_6)
        setProp(key, next, True)
    b.addEventListener("click", on_click_8)
    paintToggle(b, "")
    return b
def paintToggle(b, mode):
    if not b:
        return
    slot = b.getAttribute("data-slot")
    what = "Lines" if slot == "fg" else "Background"
    b.innerHTML = gradIcon(mode, slot)
    b.classList.toggle("on", not not mode)
    b.title = what + " color: " + GRAD_NAMES[mode] + " (click for " + GRAD_NAMES[GRAD_NEXT[mode]].toLowerCase() + ")"
    b.setAttribute("aria-label", b.title)
# a style value goes to every shape inside a group, too (app.js calls this when a color is picked)
def deep(o, prop, value):
    if prop == "patternFgStep" or prop == "patternBgStep":
        slot = "fg" if prop == "patternFgStep" else "bg"
        key = STEP_KEY[slot]
        i = ui.stepSel[slot] if ui.stepSel else -1
        def each_x_6(x):
            if Array.isArray(x[key]) and x[key][i]:
                x[key][i].c = value
        leaves(o).forEach(each_x_6)
        return
    def each_x_7(x):
        x[prop] = value
    leaves(o).forEach(each_x_7)
# bring the controls in line with what is selected
def sync():
    if not ui.built:
        return
    list = picked()
    has = list.length > 0
    o = list[0]
    def show(node, on):
        if node:
            node.style.display = "" if on else "none"
    def flat_map_x(x):
        return leaves(x)
    all = list.flatMap(flat_map_x)
    def all_x(x):
        return x.type == "text"
    hasText = all.length and all.every(all_x)
    def all_x_2(x):
        return x.type == "line" or x.type == "path"
    hasOpen = all.length and all.every(all_x_2)
    def all_x_3(x):
        return x.type == "image"
    hasImage = all.length and all.every(all_x_3)
    show($("lbl-extras"), has)
    show($("grp-blend"), has)
    show($("grp-flip"), has)
    show($("grp-name"), has)
    show(ui.textBox, hasText)
    show($("grp-extras-stroke"), has and not hasImage)
    show($("grp-extras-fill"), has and not hasImage)
    show(ui.markerBox, hasOpen)
    if not has:
        return
    if document.activeElement != ui.blend:
        ui.blend.value = o.blend or "normal"
    ui.flipX.classList.toggle("active", not not o.flipX)
    ui.flipY.classList.toggle("active", not not o.flipY)
    if document.activeElement != ui.name:
        ui.name.value = o.name or ""
    if hasText:
        ui.italic.classList.toggle("active", not not o.italic)
        ui.underline.classList.toggle("active", not not o.underline)
        ui.strike.classList.toggle("active", not not o.strike)
        if document.activeElement != ui.spacing:
            ui.spacing.value = o.letterSpacing or 0
    f = all[0]
    if not f or hasImage:
        return
    markSeg(ui.cap, f.linecap or "butt")
    markSeg(ui.join, f.linejoin or "miter")
    ui.miter.value = f.miterlimit or 4
    ui.miterLbl.textContent = "Miter limit (" + (f.miterlimit or 4) + ")"
    show(ui.miter.parentNode, (f.linejoin or "miter") == "miter")
    ui.dash.value = f.dashPreset or "solid"
    show(ui.dashCustomGrp, f.dashPreset == "custom")
    if document.activeElement != ui.dashCustom:
        ui.dashCustom.value = f.dashCustom or ""
    dashed = not not f.dashPreset and f.dashPreset != "solid"
    show(ui.dashOffGrp, dashed)
    ui.dashOff.value = f.dashOffset or 0
    ui.dashOffLbl.textContent = "Dash offset (" + (f.dashOffset or 0) + ")"
    ui.order.classList.toggle("active", f.paintOrder == "stroke")
    if hasOpen:
        ui.mStart.value = f.markerStart or "none"
        ui.mEnd.value = f.markerEnd or "none"
        ui.mSize.value = f.markerSize or 3
        ui.mSizeLbl.textContent = "Marker size (" + (f.markerSize or 3) + ")"
    markSeg(ui.rule, f.fillRule or "nonzero")
    isPattern = f.fillType == "pattern"
    isGrad = f.fillType == "linear" or f.fillType == "radial"
    show(ui.patternBox, isPattern)
    show(ui.gradBox, isGrad)
    if ui.patternBtn:
        ui.patternBtn.classList.toggle("active", isPattern)
    show(ui.fgToggle, isPattern)
    if isPattern:
        ui.pKind.value = f.patternKind or "stripes"
        ui.pSize.value = f.patternSize or 12
        ui.pSizeLbl.textContent = "Pattern size (" + (f.patternSize or 12) + "px)"
        ui.pAngle.value = f.patternAngle or 0
        ui.pAngleLbl.textContent = "Pattern angle (" + (f.patternAngle or 0) + "°)"
        syncColorPopup("pbg", f.patternBg or f.fill2 or "#ffffffff", "#ffffffff")
        syncColorPopup("pfg2", f.patternFg2 or "#38bdf8ff", "#38bdf8ff")
        syncColorPopup("pbg2", f.patternBg2 or "#bae6fdff", "#bae6fdff")
        paintToggle(ui.fgToggle, f.patternFgGrad or "")
        paintToggle(ui.bgToggle, f.patternBgGrad or "")
        show(ui.fg2.group, not not f.patternFgGrad)
        show(ui.fgAngleGrp, f.patternFgGrad == "linear")
        show(ui.bg2.group, not not f.patternBgGrad)
        show(ui.bgAngleGrp, f.patternBgGrad == "linear")
        show(ui.fgSteps.group, not not f.patternFgGrad)
        show(ui.bgSteps.group, not not f.patternBgGrad)
        if f.patternFgGrad:
            paintSteps(ui.fgSteps, f)
        if f.patternBgGrad:
            paintSteps(ui.bgSteps, f)
        ui.fgAngle.value = f.patternFgAngle or 0
        ui.fgAngleLbl.textContent = "Lines gradient angle (" + (f.patternFgAngle or 0) + "°)"
        ui.bgAngle.value = f.patternBgAngle or 0
        ui.bgAngleLbl.textContent = "Background gradient angle (" + (f.patternBgAngle or 0) + "°)"
        fl = $("fill-color-label")
        if fl:
            fl.innerText = "Lines Color 1" if f.patternFgGrad else "Lines Color"
    if isGrad:
        size = Math.round((f.fillScale or 1) * 100) if f.fillType == "linear" else Math.round(f.fillRadial.rx * 200 if f.fillRadial and f.fillRadial.rx else 100)
        ui.gSize.value = size
        ui.gSizeLbl.textContent = "Gradient size (" + size + "%)"
        markSeg(ui.spread, f.gradSpread or "pad")
    # (the Pattern button also needs the other fill-type buttons to let go)
    if isPattern:
        def each_t(t):
            b = $("filltype-" + t)
            if b:
                b.classList.remove("active")
        ["color", "linear", "radial", "none"].forEach(each_t)
# ---------- Group, Ungroup, Images ----------
def groupSelected():
    def compare_a(a, b):
        return a - b
    idx = [*selectedIndices].sort(compare_a)
    if idx.length < 2:
        if typeof(playUISound) == "function":
            playUISound("delete")
        closeOpsPopup()
        return
    def map_i_2(i):
        return JSON.parse(JSON.stringify(objects[i]))
    copies = idx.map(map_i_2)
    replaceSelectedWith({"type": "boolean", "op": "group", "children": copies, "opacity": 1, "rotation": 0, "blur": 0})
    playUISound("snap")
    closeOpsPopup()
    render()
def addImageFile(file):
    if not file or not regex(r"^image\/", "").test(file.type):
        alert("Pick a picture file (PNG, JPG, GIF, WebP or SVG)!")
        return
    reader = FileReader()
    def onload_2():
        href = String(reader.result or "")
        img = Image()
        def onload_3():
            global selectedIndices
            W = CANVAS_BOUNDS.width
            H = CANVAS_BOUNDS.height
            nw = img.naturalWidth or 200
            nh = img.naturalHeight or 200
            k = Math.min(1, W * 0.6 / nw, H * 0.6 / nh)
            w = Math.round(nw * k)
            h = Math.round(nh * k)
            pushHistory(True)
            objects.push({"type": "image", "x": Math.round((W - w) / 2), "y": Math.round((H - h) / 2), "width": w, "height": h, "href": href, "aspect": "xMidYMid meet", "name": file.name.replace(regex(r"\.[^.]+$", ""), ""), "opacity": 1, "rotation": 0, "blur": 0})
            selectedIndices = [objects.length - 1]
            playUISound("snap")
            render()
        img.onload = onload_3
        def onerror_2():
            return alert("That picture could not be opened!")
        img.onerror = onerror_2
        img.src = href
    reader.onload = onload_2
    reader.readAsDataURL(file)
def wireActions():
    # Operations: Group / Ungroup
    pop = $("ops-popup")
    if pop and not $("ops-group"):
        def find_t(t):
            return regex(r"PATH", "i").test(t.textContent)
        anchor = Array.from(pop.querySelectorAll(".ops-title")).find(find_t)
        title = make("div", {"class": "ops-title"}, "GROUP")
        g = make("button", {"type": "button", "id": "ops-group", "class": "action-btn ops-item", "data-tooltip": "Keep the selected shapes together as one group"}, "Group")
        g.innerHTML = "Group <span class=\"ops-kbd\">⌘G</span>"
        g.addEventListener("click", groupSelected)
        u = make("button", {"type": "button", "class": "action-btn ops-item", "data-tooltip": "Split a group back into its shapes"})
        u.innerHTML = "Ungroup <span class=\"ops-kbd\">⇧⌘G</span>"
        def on_click_9():
            return releaseOp()
        u.addEventListener("click", on_click_9)
        def each_n(n):
            return pop.insertBefore(n, anchor or None)
        [title, g, u].forEach(each_n)
    # File options: Add Image
    def find_b(b):
        return regex(r"Import SVG", "").test(b.textContent)
    svgBtn = Array.from(document.querySelectorAll("button.action-btn")).find(find_b)
    if svgBtn and not $("btn-add-image"):
        b = make("button", {"type": "button", "id": "btn-add-image", "class": "action-btn", "title": "Place a picture on the canvas (it is saved inside the drawing and exported as an SVG <image>)"}, "🖼️ Add Image")
        inp = make("input", {"type": "file", "accept": "image/*", "style": "display:none", "id": "file-image"})
        def on_change_6():
            if inp.files and inp.files[0]:
                addImageFile(inp.files[0])
            inp.value = ""
        inp.addEventListener("change", on_change_6)
        def on_click_10():
            return inp.click()
        b.addEventListener("click", on_click_10)
        svgBtn.parentNode.insertBefore(b, svgBtn.nextSibling)
        svgBtn.parentNode.insertBefore(inp, b.nextSibling)
    # ⌘G groups (⇧⌘G already releases)
    def on_keydown(e):
        if (e.metaKey or e.ctrlKey) and not e.shiftKey and not e.altKey and (e.key or "").toLowerCase() == "g":
            t = e.target
            tag = t and t.tagName
            if tag == "INPUT" or tag == "TEXTAREA" or tag == "SELECT":
                return
            e.preventDefault()
            groupSelected()
    document.addEventListener("keydown", on_keydown)
window.inkpathExtras = {"deep": deep, "apply": apply, "applyGroup": applyGroup, "sync": sync, "groupSelected": groupSelected, "addImageFile": addImageFile, "dashArray": dashArray}
def start():
    try:
        build()
        wireActions()
        if typeof(render) == "function":
            render()
    except Exception as e:
        console.error("Inkpath extras:", e)
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", start)
else:
    start()
