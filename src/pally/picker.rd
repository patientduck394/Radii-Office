# radix: js strict wrap
# Pally color picker (Unlicense / CC0): HSVA. A saturation and brightness square, a hue slider, an alpha (transparency) slider, a hex box that takes #RRGGBB or #RRGGBBAA, H S V A number boxes,
# an eyedropper, the colors used in the design and the default colors.
# PallyPicker.build(container, color, onChange(color, committed), { doc: [colors], palette: [colors], alpha: true })
# A color is written "#rrggbb" when it is solid and "#rrggbbaa" when it is see-through (the last two digits are the alpha). PallyPicker.parse() also reads rgb(), rgba() and short hex.
PP = (window.PallyPicker := {})
def fn_v(v, a, b):
    return Math.max(a, Math.min(b, v))
clamp = fn_v
def fn_n(n):
    return ("0" + Math.round(clamp(n, 0, 255)).toString(16)).slice(-2)
h2 = fn_n
# any CSS-ish color -> { r, g, b, a } (a is 0 to 1), or null
def parse(c):
    c = String("" if c == None else c).trim().toLowerCase()
    var m
    if (m := regex(r"^#([0-9a-f]{3,4})$", "").exec(c)):
        def map_x(x):
            return x + x
        var s = m[1].split("").map(map_x).join("")
        return {"r": parseInt(s.slice(0, 2), 16), "g": parseInt(s.slice(2, 4), 16), "b": parseInt(s.slice(4, 6), 16), "a": parseInt(s.slice(6, 8), 16) / 255 if s.length > 6 else 1}
    if (m := regex(r"^#([0-9a-f]{6})([0-9a-f]{2})?$", "").exec(c)):
        var n = parseInt(m[1], 16)
        return {"r": n >> 16, "g": n >> 8 & 255, "b": n & 255, "a": parseInt(m[2], 16) / 255 if m[2] else 1}
    if (m := regex(r"^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+)(%?))?\s*\)$", "").exec(c)):
        return {"r": +m[1], "g": +m[2], "b": +m[3], "a": 1 if m[4] == None else clamp(+m[4] / 100 if m[5] else +m[4], 0, 1)}
    return None
def fmt(r, g, b, a):
    return "#" + h2(r) + h2(g) + h2(b) + ("" if a == None or a >= 0.996 else h2(a * 255))
def rgbToHsv(r, g, b):
    r /= 255
    g /= 255
    b /= 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    d = mx - mn
    h = 0
    if d:
        if mx == r:
            h = (g - b) / d % 6
        elif mx == g:
            h = (b - r) / d + 2
        else:
            h = (r - g) / d + 4
        h *= 60
        if h < 0:
            h += 360
    return [h, d / mx if mx else 0, mx]
def hsvToRgb(h, s, v):
    c = v * s
    x = c * (1 - Math.abs(h / 60 % 2 - 1))
    m = v - c
    r = 0
    g = 0
    b = 0
    if h < 60:
        r = c
        g = x
    elif h < 120:
        r = x
        g = c
    elif h < 180:
        g = c
        b = x
    elif h < 240:
        g = x
        b = c
    elif h < 300:
        r = x
        b = c
    else:
        r = c
        b = x
    return [(r + m) * 255, (g + m) * 255, (b + m) * 255]
PP.parse = parse
PP.fmt = fmt
def to_hsva(c):
    p = parse(c)
    if not p:
        return None
    t = rgbToHsv(p.r, p.g, p.b)
    return [t[0], t[1], t[2], p.a]
PP.toHsva = to_hsva
def from_hsva(h, s, v, a):
    r = hsvToRgb(h, s, v)
    return fmt(r[0], r[1], r[2], a)
PP.fromHsva = from_hsva
def hex_to_rgb(h):
    p = parse(h)
    return [p.r, p.g, p.b] if p else None
PP.hexToRgb = hex_to_rgb
# a swatch background that shows see-through colors over a checkerboard
PP.CHECK = "repeating-conic-gradient(#c3c7cf 0 25%, #fff 0 50%) 0 0 / 10px 10px"
def paint_2(color):
    p = parse(color)
    return "linear-gradient(" + color + "," + color + "), " + PP.CHECK if p and p.a < 0.996 else color or "#000"
PP.paint = paint_2
RKEY = "pally_recent_colors"
def recent():
    try:
        return JSON.parse(localStorage.getItem(RKEY) or "[]")
    except Exception as e:
        return []
def remember(c):
    try:
        def keep_x(x):
            return x != c
        var l = recent().filter(keep_x)
        l.unshift(c)
        localStorage.setItem(RKEY, JSON.stringify(l.slice(0, 12)))
    except Exception as e:
        # no storage
        pass
def el(tag, cls, html):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    return e
def build_2(box, color, on, opts):
    opts = opts or {}
    useA = opts.alpha != False
    p0 = parse(color) or {"r": 124, "g": 92, "b": 255, "a": 1}
    hsv = rgbToHsv(p0.r, p0.g, p0.b)
    al = p0.a if useA else 1
    cur = ""
    root = el("div", "cpk")
    box.appendChild(root)
    sv = el("div", "cpk-sv")
    svh = el("i", "cpk-h")
    sv.appendChild(svh)
    root.appendChild(sv)
    hue = el("div", "cpk-hue")
    hueh = el("i", "cpk-h")
    hue.appendChild(hueh)
    root.appendChild(hue)
    alb = el("div", "cpk-alpha")
    alg = el("b")
    alh = el("i", "cpk-h")
    alb.appendChild(alg)
    alb.appendChild(alh)
    if useA:
        root.appendChild(alb)
    row = el("div", "cpk-row")
    prev = el("span", "cpk-prev")
    hex = el("input", "cpk-hex")
    hex.type = "text"
    hex.maxLength = 9 if useA else 7
    hex.spellcheck = False
    hex.setAttribute("aria-label", "Hex color, with transparency if you add two more digits" if useA else "Hex color")
    row.appendChild(prev)
    row.appendChild(hex)
    if window.EyeDropper:
        var ey = el("button", "cpk-eye", "Pick from screen")
        ey.type = "button"
        ey.title = "Pick a color from anywhere on the screen"
        def on_click():
            def then_r(r):
                q = parse(r.sRGBHex)
                if q:
                    hsv = rgbToHsv(q.r, q.g, q.b)
                    fire(True)
            def on_error():
                pass
            new EyeDropper().open().then(then_r).catch(on_error)
        ey.addEventListener("click", on_click)
        row.appendChild(ey)
    root.appendChild(row)
    # H S V A number boxes
    nums = el("div", "cpk-hsva")
    nb = {}
    def each_f(f):
        if f[0] == "a" and not useA:
            return
        lab = el("label", "", "<span>" + f[1] + "</span>")
        i = el("input")
        i.type = "number"
        i.min = 0
        i.max = f[2]
        i.step = 1
        i.setAttribute("aria-label", {"h": "Hue", "s": "Saturation", "v": "Value", "a": "Alpha, 0 is see-through and 100 is solid"}[f[0]])
        nb[f[0]] = i
        lab.appendChild(i)
        nums.appendChild(lab)
        def on_input():
            n = parseFloat(i.value)
            if isNaN(n):
                return
            n = clamp(n, 0, f[2])
            if f[0] == "h":
                hsv[0] = n
            elif f[0] == "s":
                hsv[1] = n / 100
            elif f[0] == "v":
                hsv[2] = n / 100
            else:
                al = n / 100
            fire(False, True)
        i.addEventListener("input", on_input)
        def on_change():
            fire(True)
        i.addEventListener("change", on_change)
    [["h", "H", 360], ["s", "S", 100], ["v", "V", 100], ["a", "A", 100]].forEach(each_f)
    root.appendChild(nums)
    def fn_2():
        r = hsvToRgb(hsv[0], hsv[1], hsv[2])
        return r
    rgbNow = fn_2
    def fn_skipnums(skipNums):
        r = rgbNow()
        solid = fmt(r[0], r[1], r[2], 1)
        cur = fmt(r[0], r[1], r[2], al)
        sv.style.background = "linear-gradient(to top,#000,rgba(0,0,0,0)),linear-gradient(to right,#fff,hsl(" + hsv[0] + ",100%,50%))"
        svh.style.left = hsv[1] * 100 + "%"
        svh.style.top = (1 - hsv[2]) * 100 + "%"
        svh.style.background = solid
        hueh.style.left = hsv[0] / 360 * 100 + "%"
        hueh.style.background = "hsl(" + hsv[0] + ",100%,50%)"
        alg.style.background = "linear-gradient(to right, " + fmt(r[0], r[1], r[2], 0) + ", " + solid + "), " + PP.CHECK
        alh.style.left = al * 100 + "%"
        alh.style.background = PP.paint(cur)
        prev.style.background = PP.paint(cur)
        if document.activeElement != hex:
            hex.value = cur.toUpperCase().replace("#", "#")
        if not skipNums:
            def fn_k(k, v):
                if nb[k] and document.activeElement != nb[k]:
                    nb[k].value = Math.round(v)
            var set = fn_k
            set("h", hsv[0])
            set("s", hsv[1] * 100)
            set("v", hsv[2] * 100)
            set("a", al * 100)
    paint = fn_skipnums
    def fn_commit(commit, skipNums):
        paint(skipNums)
        on(cur, not not commit)
        if commit:
            remember(cur)
    fire = fn_commit
    def fn_node(node, fn):
        def on_pointerdown(ev):
            ev.preventDefault()
            node.setPointerCapture(ev.pointerId)
            def fn_e(e):
                b = node.getBoundingClientRect()
                fn(clamp((e.clientX - b.left) / b.width, 0, 1), clamp((e.clientY - b.top) / b.height, 0, 1))
                fire(False)
            mv = fn_e
            mv(ev)
            def fn_3():
                node.removeEventListener("pointermove", mv)
                node.removeEventListener("pointerup", up)
                node.removeEventListener("pointercancel", up)
                fire(True)
            up = fn_3
            node.addEventListener("pointermove", mv)
            node.addEventListener("pointerup", up)
            node.addEventListener("pointercancel", up)
        node.addEventListener("pointerdown", on_pointerdown)
    dragOn = fn_node
    def drag_on_fn_x(x, y):
        hsv[1] = x
        hsv[2] = 1 - y
    dragOn(sv, drag_on_fn_x)
    def drag_on_fn_x_2(x):
        hsv[0] = x * 360 - (0.01 if x == 1 else 0)
    dragOn(hue, drag_on_fn_x_2)
    if useA:
        def drag_on_fn_x_3(x):
            al = Math.round(x * 100) / 100
        dragOn(alb, drag_on_fn_x_3)
    def fn_commit_2(commit):
        q = parse(hex.value.trim() if hex.value.trim()[0] == "#" else "#" + hex.value.trim())
        if not q:
            return False
        hsv = rgbToHsv(q.r, q.g, q.b)
        if useA:
            al = q.a
        fire(commit)
        return True
    fromText = fn_commit_2
    def on_input_2():
        t = hex.value.trim().replace("#", "")
        if regex(r"^([0-9a-f]{6}|[0-9a-f]{8})$", "i").test(t) and (useA or t.length == 6):
            fromText(False)
    hex.addEventListener("input", on_input_2)
    def on_change_2():
        if not fromText(True):
            paint()
    hex.addEventListener("change", on_change_2)
    def on_keydown(e):
        if e.key == "Enter":
            hex.blur()
    hex.addEventListener("keydown", on_keydown)
    def fn_title(title, list):
        if not list or not list.length:
            return
        root.appendChild(el("h5", "", title))
        g = el("div", "cpk-sw")
        def each_c(c):
            b = el("button")
            b.type = "button"
            b.style.background = PP.paint(c)
            b.title = c
            def on_click_2():
                q = parse(c)
                if q:
                    hsv = rgbToHsv(q.r, q.g, q.b)
                    if useA:
                        al = q.a
                    fire(True)
            b.addEventListener("click", on_click_2)
            g.appendChild(b)
        list.forEach(each_c)
        root.appendChild(g)
    swatchRow = fn_title
    swatchRow("Used in this design", opts.doc)
    swatchRow("Recent", recent())
    swatchRow("Default colors", opts.palette)
    paint()
PP.build = build_2
