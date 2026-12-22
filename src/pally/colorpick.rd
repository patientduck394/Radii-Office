# radix: js wrap
# Pally Color Picker (Unlicense / CC0): a small popup (not the browser's window) with a color square, a hue slider, an alpha (transparency) slider, a hex box (#RRGGBB or #RRGGBBAA), H S V A boxes, swatches and an eyedropper.
# Inputs that carry data-alpha also keep their transparency: it is stored in input.dataset.a (0 to 1), and PallyColor.val(input) gives the whole color ("#rrggbb" or "#rrggbbaa").
# Every <input type="color"> in Pally is upgraded to a swatch button that opens it, and it still fires the input's own "input" and "change" events.
js("'use strict'")
def el(t, c, h):
    var e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
DEF = ["#000000", "#ffffff", "#ff8a1f", "#ef4444", "#f59e0b", "#eab308", "#84cc16", "#10b981", "#06b6d4", "#3b82f6", "#6366f1", "#8b5cf6", "#ec4899", "#64748b", "#94a3b8", "#e2e8f0"]
recent = []
try:
    recent = JSON.parse(localStorage.getItem("pally_recent_colors") or "[]")
except Exception as e:
    pass
def hexOk(c):
    return c.toLowerCase() if regex("^#[0-9a-f]{6}$", "i").test(c) else ((((((("#" + c[1]) + c[1]) + c[2]) + c[2]) + c[3]) + c[3]).toLowerCase() if regex("^#[0-9a-f]{3}$", "i").test(c) else "#888888")
def toHsv(hex):
    r = parseInt(hex.slice(1, 3), 16) / 255
    g = parseInt(hex.slice(3, 5), 16) / 255
    b = parseInt(hex.slice(5, 7), 16) / 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    d = mx - mn
    h = 0
    if d:
        h = (((g - b) / d) % 6) if (mx == r) else ((((b - r) / d) + 2) if (mx == g) else (((r - g) / d) + 4))
        h *= 60
        if h < 0:
            h += 360
    return [h, (d / mx) if mx else 0, mx]
def toHex(h, s, v):
    c = v * s
    x = c * (1 - Math.abs(((h / 60) % 2) - 1))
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
    def _cbs5tx_1(n):
        return ("0" + Math.round((n + m) * 255).toString(16)).slice(-2)
    f = _cbs5tx_1
    return (("#" + f(r)) + f(g)) + f(b)
pop = None
off = None
def close():
    if not pop:
        return
    p = pop
    pop = None
    p.classList.add("out")
    def _cbs5tx_2():
        p.remove()
    setTimeout(_cbs5tx_2, 150)
    document.removeEventListener("pointerdown", off, True)
    document.removeEventListener("keydown", keyOff, True)
def keyOff(e):
    if e.key == "Escape":
        e.stopPropagation()
        close()
# open(anchor, startColor, onLive(color), onDone(color), withAlpha): colors are "#rrggbb", or "#rrggbbaa" when see-through
def open(anchor, start, live, done, useA):
    close()
    P = window.PallyPicker
    p0 = (P and P.parse(start)) or {"r": 136, "g": 136, "b": 136, "a": 1}
    hex = toHex.apply(None, toHsv(P.fmt(p0.r, p0.g, p0.b, 1) if P else "#888888"))
    hsv = toHsv(hex)
    h = hsv[0]
    s = hsv[1]
    v = hsv[2]
    al = p0.a if useA else 1
    def _cbs5tx_3():
        return hex + (("0" + Math.round(al * 255).toString(16)).slice(-2) if (al < 0.996) else "")
    full = _cbs5tx_3
    pop = el("div", "cpp")
    pop.innerHTML = ((((("<div class=\"cpsv\"><i class=\"cph\"></i></div><div class=\"cprow\"><div class=\"cphue\"><i></i></div><button class=\"cpeye\" type=\"button\" title=\"Pick a color from the screen\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M14 4l6 6M4 20l1-4 9-9 3 3-9 9zM13 5l-2-2\"/></svg></button></div>" + ("<div class=\"cpalpha\"><b></b><i></i></div>" if useA else "")) + "<div class=\"cphex\"><i class=\"cpprev\"></i><input class=\"cphx\" type=\"text\" maxlength=\"") + (9 if useA else 7)) + "\" spellcheck=\"false\" aria-label=\"Hex color") + (", with two more digits for transparency" if useA else "")) + "\"></div><div class=\"cpnums\"></div><div class=\"cpsw\"></div>"
    document.body.appendChild(pop)
    sv = pop.querySelector(".cpsv")
    hh = pop.querySelector(".cph")
    hue = pop.querySelector(".cphue")
    hi = hue.querySelector("i")
    hx = pop.querySelector(".cphx")
    pv = pop.querySelector(".cpprev")
    sw = pop.querySelector(".cpsw")
    ab = pop.querySelector(".cpalpha")
    nums = pop.querySelector(".cpnums")
    nb = {}
    def _cbs5tx_4(f):
        if (f[0] == "a") and (not useA):
            return
        lab = el("label", "", ("<span>" + f[1]) + "</span>")
        i = el("input")
        i.type = "number"
        i.min = 0
        i.max = f[2]
        i.step = 1
        i.setAttribute("aria-label", {"h": "Hue", "s": "Saturation", "v": "Value", "a": "Alpha, 0 is see-through and 100 is solid"}[f[0]])
        nb[f[0]] = i
        lab.appendChild(i)
        nums.appendChild(lab)
        def _cbs5tx_5():
            n = parseFloat(i.value)
            if isNaN(n):
                return
            n = Math.max(0, Math.min(f[2], n))
            if f[0] == "h":
                h = n
            elif f[0] == "s":
                s = n / 100
            elif f[0] == "v":
                v = n / 100
            else:
                al = n / 100
            paint(True, True)
        i.oninput = _cbs5tx_5
        def _cbs5tx_6():
            commit()
        i.onchange = _cbs5tx_6
    [["h", "H", 360], ["s", "S", 100], ["v", "V", 100], ["a", "A", 100]].forEach(_cbs5tx_4)
    if not useA:
        nums.style.gridTemplateColumns = "repeat(3, 1fr)"
    def paint(fire, skipNums):
        hex = toHex(h, s, v)
        chk = "repeating-conic-gradient(#555 0 25%, #888 0 50%) 0 0 / 10px 10px"
        sv.style.background = ("linear-gradient(to top, #000, transparent), linear-gradient(to right, #fff, hsl(" + h) + ", 100%, 50%))"
        hh.style.left = (s * 100) + "%"
        hh.style.top = ((1 - v) * 100) + "%"
        hh.style.background = hex
        hi.style.left = ((h / 360) * 100) + "%"
        hi.style.background = ("hsl(" + h) + ", 100%, 50%)"
        f = full()
        pv.style.background = ((((("linear-gradient(" + f) + ",") + f) + "), ") + chk) if (al < 0.996) else hex
        if ab:
            ab.firstChild.style.background = (((("linear-gradient(to right, " + hex) + "00, ") + hex) + "), ") + chk
            ab.lastChild.style.left = (al * 100) + "%"
            ab.lastChild.style.background = ((((("linear-gradient(" + f) + ",") + f) + "), ") + chk) if (al < 0.996) else hex
        if document.activeElement != hx:
            hx.value = f.toUpperCase()
        if not skipNums:
            def _cbs5tx_7(k, x):
                if nb[k] and (document.activeElement != nb[k]):
                    nb[k].value = Math.round(x)
            var set = _cbs5tx_7
            set("h", h)
            set("s", s * 100)
            set("v", v * 100)
            set("a", al * 100)
        if fire and live:
            live(f)
    def drag(node, fn):
        def _cbs5tx_8(e):
            e.preventDefault()
            node.setPointerCapture(e.pointerId)
            def _cbs5tx_9(m):
                var r = node.getBoundingClientRect()
                fn(Math.max(0, Math.min(1, (m.clientX - r.left) / r.width)), Math.max(0, Math.min(1, (m.clientY - r.top) / r.height)))
                paint(True)
            mv = _cbs5tx_9
            mv(e)
            node.onpointermove = mv
            def _cbs5tx_10():
                node.onpointermove = None
                commit()
            node.onpointerup = _cbs5tx_10
        node.onpointerdown = _cbs5tx_8
    def _cbs5tx_11(x, y):
        s = x
        v = 1 - y
    drag(sv, _cbs5tx_11)
    def _cbs5tx_12(x):
        h = (x * 360) - (0.01 if (x == 1) else 0)
    drag(hue, _cbs5tx_12)
    if ab:
        def _cbs5tx_13(x):
            al = Math.round(x * 100) / 100
        drag(ab, _cbs5tx_13)
    def commit():
        f = full()
        if done:
            done(f)
        if recent.indexOf(f) < 0:
            recent.unshift(f)
            recent = recent.slice(0, 8)
            try:
                localStorage.setItem("pally_recent_colors", JSON.stringify(recent))
            except Exception as e:
                pass
    def setCol(c):
        q = P and P.parse(c)
        if not q:
            return
        t = toHsv(P.fmt(q.r, q.g, q.b, 1))
        h = t[0]
        s = t[1]
        v = t[2]
        if useA:
            al = q.a
        paint(True)
    def _cbs5tx_14():
        t = hx.value.trim().replace("#", "")
        if regex("^([0-9a-f]{6}|[0-9a-f]{8})$", "i").test(t) and (useA or (t.length == 6)):
            setCol("#" + t)
    hx.oninput = _cbs5tx_14
    def _cbs5tx_15():
        t = hx.value.trim().replace("#", "")
        if regex("^([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$", "i").test(t) and (useA or (t.length != 8)):
            setCol("#" + t)
        commit()
        hx.value = full().toUpperCase()
    hx.onchange = _cbs5tx_15
    doc = ((window.Palette and Palette.doc) and Palette.doc().colorStyles) or []
    def _cbs5tx_16(c):
        b = el("button", "cpswb")
        b.type = "button"
        b.style.background = P.paint(c) if P else c
        b.title = c
        def _cbs5tx_17():
            setCol(c)
            commit()
        b.onclick = _cbs5tx_17
        sw.appendChild(b)
    DEF.concat(doc, recent).slice(0, 32).forEach(_cbs5tx_16)
    def _cbs5tx_18():
        if not window.EyeDropper:
            hx.value = "No eyedropper here"
            return
        def _cbs5tx_19(r):
            q = P.parse(r.sRGBHex)
            if q:
                var t = toHsv(P.fmt(q.r, q.g, q.b, 1))
                h = t[0]
                s = t[1]
                v = t[2]
                paint(True)
                commit()
        def _cbs5tx_20():
            pass
        new EyeDropper().open().then(_cbs5tx_19).catch(_cbs5tx_20)
    pop.querySelector(".cpeye").onclick = _cbs5tx_18
    paint(False)
    r = anchor.getBoundingClientRect()
    pw = 252
    ph = pop.offsetHeight or 330
    x = r.left
    y = r.bottom + 8
    if (x + pw) > (innerWidth - 10):
        x = Math.max(10, r.right - pw)
    if r.left > (innerWidth - 400):
        x = Math.max(10, (r.left - pw) - 10)
    if (y + ph) > (innerHeight - 10):
        y = Math.max(10, (r.top - ph) - 8)
    if r.left > (innerWidth - 400):
        y = Math.max(10, Math.min((innerHeight - ph) - 10, r.top - 20))
    pop.style.left = x + "px"
    pop.style.top = y + "px"
    def _cbs5tx_21(e):
        if (pop and (not pop.contains(e.target))) and (not (e.target.closest and e.target.closest(".cpb"))):
            close()
    off = _cbs5tx_21
    def _cbs5tx_22():
        document.addEventListener("pointerdown", off, True)
    setTimeout(_cbs5tx_22, 0)
    document.addEventListener("keydown", keyOff, True)
# upgrade every native color input
# the whole color of an input: "#rrggbb", or "#rrggbbaa" when it keeps transparency (data-alpha) and is see-through
def val(inp):
    a = parseFloat(inp.dataset.a) if (((inp.dataset.alpha != undefined) and (inp.dataset.a != None)) and (inp.dataset.a != "")) else 1
    if isNaN(a):
        a = 1
    return hexOk(inp.value) + (("0" + Math.round(Math.max(0, a) * 255).toString(16)).slice(-2) if (a < 0.996) else "")
def paintBtn(b, inp):
    f = val(inp)
    P = window.PallyPicker
    b.style.background = P.paint(f) if P else hexOk(inp.value)
def upgrade(inp):
    if inp.dataset.cp:
        return
    inp.dataset.cp = "1"
    b = el("button", "cpb")
    b.type = "button"
    b.title = "Choose a color"
    inp.parentNode.insertBefore(b, inp.nextSibling)
    inp.classList.add("cpnative")
    paintBtn(b, inp)
    b._in = inp
    def _cbs5tx_23(e):
        e.preventDefault()
        e.stopPropagation()
        useA = inp.dataset.alpha != undefined
        def _cbs5tx_24(c):
            inp.value = c.slice(0, 7)
            if useA:
                inp.dataset.a = String(Math.round((parseInt(c.slice(7, 9), 16) / 255) * 100) / 100) if (c.length > 7) else "1"
            paintBtn(b, inp)
            inp.dispatchEvent(new Event("input", {"bubbles": True}))
            t = b.parentNode.querySelector("i")
            if t and regex("^#?[0-9a-f]{6}$", "i").test(t.textContent.trim()):
                t.textContent = c.slice(0, 7).toUpperCase()
        def _cbs5tx_25():
            inp.dispatchEvent(new Event("change", {"bubbles": True}))
        open(b, val(inp), _cbs5tx_24, _cbs5tx_25, useA)
    b.onclick = _cbs5tx_23
def scan(root):
    (root or document).querySelectorAll("input[type=color]:not([data-cp])").forEach(upgrade)
def _cbs5tx_26(ms):
    def _cbs5tx_27(m):
        def _cbs5tx_28(n):
            if n.nodeType != 1:
                return
            if n.matches and n.matches("input[type=color]"):
                upgrade(n)
            elif n.querySelectorAll:
                scan(n)
        m.addedNodes.forEach(_cbs5tx_28)
    ms.forEach(_cbs5tx_27)
new MutationObserver(_cbs5tx_26).observe(document.body, {"childList": True, "subtree": True})
def _cbs5tx_29():
    def _cbs5tx_30(b):
        if b._in and b._in.isConnected:
            var c = val(b._in)
            if b._c != c:
                b._c = c
                paintBtn(b, b._in)
        elif (not b._in) or (not b._in.isConnected):
            b.remove()
    document.querySelectorAll(".cpb").forEach(_cbs5tx_30)
setInterval(_cbs5tx_29, 300)
scan()
window.PallyColor = {"open": open, "close": close, "val": val}
