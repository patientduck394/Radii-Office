# radix: js wrap
# Pally Tools (Unlicense / CC0): the left toolbar. Drawing tools (Select, Hand, Pen, Rectangle, Ellipse, Line, Text, Eyedropper) and the tool panels
# (Effects, Transform, Arrange, Repeat, Mask, Adjust, Blend, Shape math, Auto layout, Components, Styles, Grid, Snaps, Inspect, Flowbin).
# The panels open next to the toolbar.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PLg = window.PL
if (not P) or (not X):
    return
def _cbv232_1(id):
    return document.getElementById(id)
$ = _cbv232_1
el = X.el
uid = X.uid
def pg():
    d = P.doc()
    return d.pages[d.cur]
def sels():
    ids = P.sel()
    def _cbv232_2(e):
        return ids.indexOf(e.id) >= 0
    return pg().els.filter(_cbv232_2)
if window.PHV_ALL and (not window.PHV_ALL.squircle):
    window.PHV_ALL.squircle = "<path d=\"M12 3.5c6.2 0 8.5 2.3 8.5 8.5s-2.3 8.5-8.5 8.5S3.5 18.2 3.5 12 5.8 3.5 12 3.5z\"/>"
def V(n):
    p = window.PHV_ALL and window.PHV_ALL[n]
    return ("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (p or "")) + "</svg>"
def apply(o):
    P.setProps(o)
def redraw():
    P.drawPage()
    P.select(P.sel())
def bbox(l):
    return X.bbox(l)
def copyOf(e):
    return JSON.parse(JSON.stringify(e))
def range(label, key, v, min, max, step, unit):
    return (((((((((((((("<label>" + label) + "<input type=\"range\" data-r=\"") + key) + "\" min=\"") + min) + "\" max=\"") + max) + "\" step=\"") + (step or 1)) + "\" value=\"") + v) + "\"><b>") + v) + (unit or "")) + "</b></label>"
def bindRanges(p, fn, commit):
    def _cbv232_3(r):
        def _cbv232_4():
            r.nextSibling.textContent = r.value + (r.dataset.u or "")
            fn(r.dataset.r, +r.value)
        r.oninput = _cbv232_4
        def _cbv232_5():
            if commit:
                commit()
        r.onchange = _cbv232_5
    p.querySelectorAll("input[data-r]").forEach(_cbv232_3)
# ---------- the current tool ----------
current = "select"
def mark(name):
    def _cbv232_6():
        r = $("rail")
        if r:
            moveRailInd()
    setTimeout(_cbv232_6, 0)
    current = (name or (window.PallyDraw and PallyDraw.mode())) or ("pen" if ((window.PallyPen and PallyPen.isOn) and PallyPen.isOn()) else "select")
    def _cbv232_7(b):
        b.classList.toggle("on", b.dataset.tool == current)
    [].forEach.call(document.querySelectorAll("#rail [data-tool]"), _cbv232_7)
def set(name):
    if window.PallyPen and PallyPen.isOn():
        PallyPen.stop()
    if window.PallyDraw:
        PallyDraw.stop()
    if window.PallyNode and (name != "node"):
        PallyNode.stop()
    if name == "node":
        if window.PallyNode:
            PallyNode.start()
    elif name == "pen":
        PallyPen.start()
    elif (name != "select") and window.PallyDraw:
        PallyDraw.start(name)
    mark(None if (name == "eyedrop") else ("select" if (name == "select") else name))
def _cbv232_8(e):
    t = e.target
    if (((t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable)) or e.ctrlKey) or e.metaKey) or e.altKey:
        return
    k = e.key.toLowerCase()
    m = {"v": "select", "a": "node", "h": "hand", "r": "rect", "o": "ellipse", "q": "squircle", "l": "line", "t": "text", "i": "eyedrop", "u": "image", "b": "brush", "e": "eraser", "c": "crop", "z": "zoom"}[k]
    if m == "image":
        e.preventDefault()
        var f = $("file")
        if f:
            f.click()
    elif m:
        e.preventDefault()
        set(m)
document.addEventListener("keydown", _cbv232_8)
# ---------- Effects: a stack of real effects (drop shadow, inner shadow, glows, outline, overlay, bevel, blur) ----------
PRESETS = [["Soft shadow", [["drop", {"y": 10, "b": 28, "o": 0.35}]]], ["Hard shadow", [["drop", {"x": 8, "y": 8, "b": 0, "o": 0.55}]]], ["Lifted", [["drop", {"y": 18, "b": 34, "o": 0.3}], ["inner", {"y": 2, "b": 3, "c": "#ffffff", "o": 0.5}]]], ["Sticker", [["outline", {"w": 8, "c": "#ffffff"}], ["drop", {"y": 6, "b": 12, "o": 0.35}]]], ["Emboss", [["bevel", {"d": 5, "b": 5}]]], ["Glass", [["iglow", {"b": 18, "c": "#ffffff", "o": 0.6}], ["inner", {"y": 3, "b": 4, "c": "#ffffff", "o": 0.5}], ["drop", {"y": 8, "b": 20, "o": 0.25}]]], ["Neon", [["oglow", {"b": 20, "i": 2, "c": "#ff8a1f", "o": 0.9}], ["outline", {"w": 2, "c": "#ffd199"}]]], ["Pressed", [["inner", {"y": 5, "b": 9, "o": 0.5}]]], ["Long shadow", [["lshadow", {"a": 45, "l": 90, "o": 0.28}]]], ["3D block", [["extrude", {"a": 50, "l": 24, "c": "#334155"}]]], ["Gloss", [["shine", {}], ["iglow", {"b": 10, "c": "#ffffff", "o": 0.35}]]], ["Glitch", [["glitch", {}]]], ["Retro print", [["duotone", {}], ["grain", {"amt": 0.35}]]], ["Pixel art", [["pixel", {"s": 10}]]], ["Mirror floor", [["reflect", {}]]], ["Speed", [["motion", {"a": 0, "l": 56}]]]]
def fxRows(f):
    def _cbv232_9(key, label):
        return ((((("<label>" + label) + "<input type=\"color\" data-c=\"") + key) + "\" value=\"") + f[key]) + "\"></label>"
    C = _cbv232_9
    def _cbv232_10(key, label, min, max, step, unit):
        return (((((((((((((("<label>" + label) + "<input type=\"range\" data-r=\"") + key) + "\" min=\"") + min) + "\" max=\"") + max) + "\" step=\"") + (step or 1)) + "\" value=\"") + (0 if (f[key] == None) else f[key])) + "\"><b>") + (0 if (f[key] == None) else f[key])) + (unit or "")) + "</b></label>"
    Rg = _cbv232_10
    def _cbv232_11():
        return Rg("o", "Opacity", 0, 1, 0.01)
    O = _cbv232_11
    if f.k == "drop":
        return ((((Rg("x", "X", -80, 80) + Rg("y", "Y", -80, 80)) + Rg("b", "Blur", 0, 100)) + Rg("s", "Spread", 0, 40)) + C("c", "Color")) + O()
    if f.k == "inner":
        return (((Rg("x", "X", -60, 60) + Rg("y", "Y", -60, 60)) + Rg("b", "Blur", 0, 80)) + C("c", "Color")) + O()
    if f.k == "oglow":
        return ((Rg("b", "Size", 1, 100) + Rg("i", "Strength", 1, 4)) + C("c", "Color")) + O()
    if f.k == "iglow":
        return (Rg("b", "Size", 1, 80) + C("c", "Color")) + O()
    if f.k == "outline":
        return (Rg("w", "Width", 1, 40) + C("c", "Color")) + O()
    if f.k == "overlay":
        return C("c", "Color") + O()
    if f.k == "bevel":
        return (((Rg("d", "Depth", 1, 30) + Rg("b", "Soften", 0, 30)) + C("hi", "Light")) + C("sh", "Dark")) + O()
    if f.k == "blur":
        return Rg("r", "Radius", 1, 60)
    if f.k == "lshadow":
        return ((Rg("a", "Angle", 0, 360, 1, "°") + Rg("l", "Length", 4, 200)) + C("c", "Color")) + O()
    if f.k == "extrude":
        return ((Rg("a", "Angle", 0, 360, 1, "°") + Rg("l", "Depth", 2, 80)) + C("c", "Color")) + O()
    if f.k == "istroke":
        return (Rg("w", "Width", 1, 40) + C("c", "Color")) + O()
    if f.k == "glitch":
        return ((Rg("d", "Split", 1, 40) + C("c", "Color 1")) + C("c2", "Color 2")) + O()
    if f.k == "motion":
        return (Rg("a", "Angle", 0, 360, 1, "°") + Rg("l", "Length", 2, 120)) + O()
    if f.k == "reflect":
        return (Rg("g", "Gap", 0, 40) + Rg("h", "Height", 10, 100, 1, "%")) + O()
    if f.k == "shine":
        return (((Rg("a", "Angle", 0, 360, 1, "°") + Rg("w", "Width", 5, 100, 1, "%")) + Rg("p", "Position", 0, 100, 1, "%")) + C("c", "Color")) + O()
    if f.k == "pattern":
        return (((Rg("t", "Pattern (1 lines, 2 dots, 3 grid)", 1, 3) + Rg("s", "Size", 3, 60)) + Rg("a", "Angle", 0, 180, 1, "°")) + C("c", "Color")) + O()
    if f.k == "grain":
        return (Rg("amt", "Amount", 0, 1, 0.01) + Rg("s", "Grain size", 1, 6, 0.5)) + C("c", "Dark color")
    if f.k == "pixel":
        return Rg("s", "Pixel size", 2, 40)
    if f.k == "filter":
        return (((Rg("br", "Brightness", 0, 200, 1, "%") + Rg("ct", "Contrast", 0, 200, 1, "%")) + Rg("sa", "Saturation", 0, 300, 1, "%")) + Rg("hue", "Hue", 0, 360, 1, "°")) + Rg("gray", "Gray", 0, 100, 1, "%")
    if f.k == "duotone":
        return (C("c", "Shadows") + C("c2", "Lights")) + O()
    return ""
# ---------- Layer Style: a window with a checklist of effects on the left and the settings of the chosen one on the right ----------
LS_ROWS = [["drop", "Drop Shadow"], ["inner", "Inner Shadow"], ["oglow", "Outer Glow"], ["iglow", "Inner Glow"], ["outline", "Outline"], ["overlay", "Color Overlay"], ["bevel", "Bevel & Emboss"], ["blur", "Layer Blur"], ["lshadow", "Long Shadow"], ["extrude", "3D Extrude"], ["istroke", "Inside Stroke"], ["glitch", "RGB Glitch"], ["motion", "Motion Blur"], ["reflect", "Reflection"], ["shine", "Gloss Shine"], ["pattern", "Pattern"], ["grain", "Film Grain"], ["pixel", "Pixelate"], ["filter", "Color Adjust"], ["duotone", "Duotone"], ["bgblur", "Background Blur"], ["bgtint", "Background Tint"]]
def layerStyle(first):
    l = sels()
    if not l.length:
        X.toast("Pick something to add an effect to!")
        return
    closeLS()
    back = el("div", "ls-back")
    win = el("div", "ls")
    back.appendChild(win)
    document.body.appendChild(back)
    def _cbv232_12():
        back.classList.add("in")
    requestAnimationFrame(_cbv232_12)
    cur = first if (((typeof(first)) == "string") and PLg.FXKINDS[first]) else "drop"
    def list():
        return (sels()[0] and sels()[0].fxs) or []
    def find(k):
        ls = list()
        cfor var i = 0; i < ls.length; i += 1:
            if ls[i].k == k:
                return ls[i]
        return None
    def save(ls, quiet):
        def _cbv232_13(f):
            return JSON.parse(JSON.stringify(f))
        P.setProps({"fxs": ls.map(_cbv232_13) if ls.length else None, "shadow": None}, not (not quiet))
    def update(k, patch, quiet):
        def _cbv232_14(f):
            return Object.assign({}, f)
        ls = list().map(_cbv232_14)
        f = None
        def _cbv232_15(x):
            if x.k == k:
                f = x
        ls.forEach(_cbv232_15)
        if not f:
            f = PLg.fxNew(k)
            ls.push(f)
        Object.assign(f, patch)
        save(ls, quiet)
    def row(label, key, f, min, max, step, unit):
        v = 0 if (f[key] == None) else f[key]
        pct = (key == "o") and (max == 1)
        if pct:
            v = Math.round(v * 100)
            min = 0
            max = 100
            step = 1
            unit = "%"
        return ((((((((((((((((((((((("<div class=\"lsr\"><span>" + label) + "</span><input type=\"range\"") + (" data-pct" if pct else "")) + " data-r=\"") + key) + "\" min=\"") + min) + "\" max=\"") + max) + "\" step=\"") + (step or 1)) + "\" value=\"") + v) + "\"><label class=\"lsn\"><input type=\"number\"") + (" data-pct" if pct else "")) + " data-n=\"") + key) + "\" step=\"") + (step or 1)) + "\" value=\"") + (Math.round(v * 100) / 100)) + "\"><i>") + (unit or "")) + "</i></label></div>"
    def colorRow(label, key, f):
        return ((((((("<div class=\"lsr\"><span>" + label) + "</span><label class=\"lsc\"><input type=\"color\" data-c=\"") + key) + "\" value=\"") + f[key]) + "\"><i>") + String(f[key]).toUpperCase()) + "</i></label></div>"
    def angleRow(f):
        a = Math.round((Math.atan2(f.y, f.x) * 180) / Math.PI)
        d = Math.round(Math.hypot(f.x, f.y))
        return (((((((("<div class=\"lsr\"><span>Angle</span><div class=\"dial\" data-dial style=\"--a:" + a) + "deg\"><i></i></div><label class=\"lsn\"><input type=\"number\" data-ang value=\"") + a) + "\"><i>°</i></label></div>") + "<div class=\"lsr\"><span>Distance</span><input type=\"range\" data-dist min=\"0\" max=\"120\" value=\"") + d) + "\"><label class=\"lsn\"><input type=\"number\" data-distn value=\"") + d) + "\"><i>px</i></label></div>"
    def pane():
        k = cur
        f = find(k) or PLg.fxNew(k)
        on = (not (not find(k))) and (find(k).on != False)
        h = ((("<div class=\"lsh\"><b>" + PLg.FXKINDS[k].name) + "</b></div><div class=\"lsb") + ("" if find(k) else " dim")) + "\">"
        if k == "drop":
            h += (((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + angleRow(f)) + row("Spread", "s", f, 0, 40, 1, "px")) + row("Size", "b", f, 0, 100, 1, "px")
        elif k == "inner":
            h += ((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + angleRow(f)) + row("Size", "b", f, 0, 80, 1, "px")
        elif k == "oglow":
            h += ((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Size", "b", f, 1, 100, 1, "px")) + row("Strength", "i", f, 1, 4, 1, "")
        elif k == "iglow":
            h += (colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Size", "b", f, 1, 80, 1, "px")
        elif k == "outline":
            h += (colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Width", "w", f, 1, 40, 1, "px")
        elif k == "overlay":
            h += colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")
        elif k == "bevel":
            h += (((colorRow("Light", "hi", f) + colorRow("Dark", "sh", f)) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Depth", "d", f, 1, 30, 1, "px")) + row("Soften", "b", f, 0, 30, 1, "px")
        elif k == "blur":
            h += row("Radius", "r", f, 1, 60, 1, "px")
        elif k == "lshadow":
            h += ((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Angle", "a", f, 0, 360, 1, "°")) + row("Length", "l", f, 4, 200, 1, "px")
        elif k == "extrude":
            h += ((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Angle", "a", f, 0, 360, 1, "°")) + row("Depth", "l", f, 2, 80, 1, "px")
        elif k == "istroke":
            h += (colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Width", "w", f, 1, 40, 1, "px")
        elif k == "glitch":
            h += ((colorRow("Color 1", "c", f) + colorRow("Color 2", "c2", f)) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Split", "d", f, 1, 40, 1, "px")
        elif k == "motion":
            h += row("Angle", "a", f, 0, 360, 1, "°") + row("Length", "l", f, 2, 120, 1, "px")
        elif k == "reflect":
            h += (row("Opacity", "o", f, 0, 1, 0.01, "") + row("Gap", "g", f, 0, 40, 1, "px")) + row("Height", "h", f, 10, 100, 1, "%")
        elif k == "shine":
            h += (((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Angle", "a", f, 0, 360, 1, "°")) + row("Width", "w", f, 5, 100, 1, "%")) + row("Position", "p", f, 0, 100, 1, "%")
        elif k == "pattern":
            h += (((colorRow("Color", "c", f) + row("Opacity", "o", f, 0, 1, 0.01, "")) + row("Pattern 1 lines 2 dots 3 grid", "t", f, 1, 3, 1, "")) + row("Size", "s", f, 3, 60, 1, "px")) + row("Angle", "a", f, 0, 180, 1, "°")
        elif k == "grain":
            h += (colorRow("Dark color", "c", f) + row("Amount", "amt", f, 0, 1, 0.01, "")) + row("Grain size", "s", f, 1, 6, 0.5, "")
        elif k == "pixel":
            h += row("Pixel size", "s", f, 2, 40, 1, "px")
        elif k == "filter":
            h += (((row("Brightness", "br", f, 0, 200, 1, "%") + row("Contrast", "ct", f, 0, 200, 1, "%")) + row("Saturation", "sa", f, 0, 300, 1, "%")) + row("Hue", "hue", f, 0, 360, 1, "°")) + row("Gray", "gray", f, 0, 100, 1, "%")
        elif k == "duotone":
            h += (colorRow("Shadows", "c", f) + colorRow("Lights", "c2", f)) + row("Opacity", "o", f, 0, 1, 0.01, "")
        elif k == "bgblur":
            h += row("Blur", "r", f, 0, 100, 1, "px") + "<div class=\"lshint\" style=\"position:static;margin-top:8px\">Blurs what is behind this. It only shows when the thing is see-through (lower its Opacity or the fill transparency)!</div>"
        elif k == "bgtint":
            h += (colorRow("Color", "c", f) + row("Amount", "o", f, 0, 1, 0.01, "")) + "<div class=\"lshint\" style=\"position:static;margin-top:8px\">Colors the area behind this. It only shows when the thing is see-through!</div>"
        h += "</div>" + ("" if find(k) else "<div class=\"lshint\">Turn it on with the box on the left to use it</div>")
        return h
    def draw():
        def _cbv232_16(r):
            return ((not regex("^bg", "").test(r[0])) or (okT == "shape")) or (okT == "image")
        def _cbv232_17(r):
            f = find(r[0])
            return ((((((((("<button class=\"lsi" + (" on" if (cur == r[0]) else "")) + "\" data-k=\"") + r[0]) + "\"><span class=\"cbx") + (" on" if (f and (f.on != False)) else "")) + "\" data-cb=\"") + r[0]) + "\"></span>") + r[1]) + "</button>"
        okT = (sels()[0] or {}).type
        nav = LS_ROWS.filter(_cbv232_16).map(_cbv232_17).join("")
        win.innerHTML = ((((("<div class=\"lst\"><b>Layer Style</b><button class=\"lsx\" data-close title=\"Close\">" + V("x")) + "</button></div><div class=\"lsm\"><nav class=\"lsl\">") + nav) + "</nav><section class=\"lsp\" id=\"lsp\">") + pane()) + "</section></div><div class=\"lsf\"><span>Changes apply as you move the controls</span><button class=\"btn pri\" data-close>Done</button></div>"
        wire()
    def paneOnly():
        $("lsp").innerHTML = pane()
        wirePane()
    def wire():
        def _cbv232_18(b):
            b.onclick = closeLS
        win.querySelectorAll("[data-close]").forEach(_cbv232_18)
        def _cbv232_19(b):
            def _cbv232_20(ev):
                cb = ev.target.closest("[data-cb]")
                k = b.dataset.k
                if cb:
                    var f = find(k)
                    if f:
                        update(k, {"on": f.on == False})
                    else:
                        update(k, {})
                    cur = k
                    draw()
                    return
                cur = k
                def _cbv232_21(x):
                    x.classList.toggle("on", x == b)
                win.querySelectorAll(".lsi").forEach(_cbv232_21)
                p = $("lsp")
                p.classList.remove("swap")
                js(r"""void p.offsetWidth;""")
                p.classList.add("swap")
                paneOnly()
            b.onclick = _cbv232_20
        win.querySelectorAll(".lsi").forEach(_cbv232_19)
        wirePane()
    def wirePane():
        p = $("lsp")
        def ensure():
            if not find(cur):
                update(cur, {}, True)
                win.querySelector((".lsi[data-k=" + cur) + "] .cbx").classList.add("on")
                p.querySelector(".lsb").classList.remove("dim")
                var h = p.querySelector(".lshint")
                if h:
                    h.remove()
        def _cbv232_22(r):
            n = r.parentNode.querySelector("[data-n]")
            def _cbv232_23():
                ensure()
                o = {}
                o[r.dataset.r] = ((+r.value) / 100) if r.hasAttribute("data-pct") else (+r.value)
                update(cur, o, True)
                if n:
                    n.value = r.value
            r.oninput = _cbv232_23
            def _cbv232_24():
                P.commit()
            r.onchange = _cbv232_24
        p.querySelectorAll("input[data-r]").forEach(_cbv232_22)
        def _cbv232_25(n):
            def _cbv232_26():
                ensure()
                o = {}
                o[n.dataset.n] = ((+n.value) / 100) if n.hasAttribute("data-pct") else (+n.value)
                update(cur, o)
                r = n.parentNode.parentNode.querySelector("[data-r]")
                if r:
                    r.value = n.value
            n.onchange = _cbv232_26
        p.querySelectorAll("input[data-n]").forEach(_cbv232_25)
        def _cbv232_27(c):
            def _cbv232_28():
                ensure()
                o = {}
                o[c.dataset.c] = c.value
                update(cur, o, True)
                lb = c.parentNode.querySelector("i")
                if lb:
                    lb.textContent = (PallyColor.val(c) if window.PallyColor else c.value).toUpperCase()
            c.oninput = _cbv232_28
            def _cbv232_29():
                P.commit()
            c.onchange = _cbv232_29
        p.querySelectorAll("input[data-c]").forEach(_cbv232_27)
        def polar(a, d):
            r = (a * Math.PI) / 180
            update(cur, {"x": Math.round(Math.cos(r) * d), "y": Math.round(Math.sin(r) * d)}, True)
        dial = p.querySelector("[data-dial]")
        an = p.querySelector("[data-ang]")
        dr = p.querySelector("[data-dist]")
        dn = p.querySelector("[data-distn]")
        if dial:
            def _cbv232_30():
                return +dr.value
            def _cbv232_31(a):
                a = ((Math.round(a) % 360) + 360) % 360
                dial.style.setProperty("--a", a + "deg")
                an.value = a
                ensure()
                polar(a, getD())
            var getD = _cbv232_30
            var setA = _cbv232_31
            def _cbv232_32(ev):
                dial.setPointerCapture(ev.pointerId)
                def _cbv232_33(e):
                    r = dial.getBoundingClientRect()
                    setA((Math.atan2((e.clientY - r.top) - (r.height / 2), (e.clientX - r.left) - (r.width / 2)) * 180) / Math.PI)
                mv = _cbv232_33
                mv(ev)
                dial.onpointermove = mv
                def _cbv232_34():
                    dial.onpointermove = None
                    P.commit()
                dial.onpointerup = _cbv232_34
            dial.onpointerdown = _cbv232_32
            def _cbv232_35():
                setA((+an.value) or 0)
                P.commit()
            an.onchange = _cbv232_35
            def _cbv232_36():
                dn.value = dr.value
                ensure()
                polar(+an.value, +dr.value)
            dr.oninput = _cbv232_36
            def _cbv232_37():
                P.commit()
            dr.onchange = _cbv232_37
            def _cbv232_38():
                dr.value = dn.value
                ensure()
                polar(+an.value, +dn.value)
                P.commit()
            dn.onchange = _cbv232_38
    def _cbv232_39(e):
        if e.target == back:
            closeLS()
    back.addEventListener("pointerdown", _cbv232_39)
    document.addEventListener("keydown", lsKey, True)
    draw()
def lsKey(e):
    if e.key == "Escape":
        e.stopPropagation()
        closeLS()
def closeLS():
    document.removeEventListener("keydown", lsKey, True)
    b = document.querySelector(".ls-back")
    if b:
        b.classList.remove("in")
        b.classList.add("out")
        def _cbv232_40():
            b.remove()
        setTimeout(_cbv232_40, 160)
def _cbv232_41(a):
    layerStyle()
X.btn("auto", "Effects", _cbv232_41)
window.PallyLayerStyle = layerStyle
# ---------- Transform ----------
def _cbv232_42(a):
    l = sels()
    if not l.length:
        X.toast("Pick something to transform!")
        return
    def _cbv232_43(p):
        def _cbv232_44(b):
            def _cbv232_45():
                t = b.dataset.t
                l = sels()
                def _cbv232_46(e):
                    if t[0] == "r":
                        e.rot = (((e.rot or 0) + parseInt(t.slice(1), 10)) + 360) % 360
                    elif t == "fx":
                        e.flipX = not e.flipX
                    else:
                        e.flipY = not e.flipY
                l.forEach(_cbv232_46)
                redraw()
                P.commit()
            b.onclick = _cbv232_45
        p.querySelectorAll("[data-t]").forEach(_cbv232_44)
        base = None
        def _cbv232_47(k, v):
            if not base:
                def _cbv232_48(e):
                    return {"e": e, "x": e.x + (e.w / 2), "y": e.y + (e.h / 2), "w": e.w, "h": e.h, "s": e.size}
                base = sels().map(_cbv232_48)
            def _cbv232_49(b):
                b.e.w = Math.max(2, Math.round((b.w * v) / 100))
                b.e.h = Math.max(2, Math.round((b.h * v) / 100))
                if b.s:
                    b.e.size = Math.round((b.s * v) / 100)
                b.e.x = Math.round(b.x - (b.e.w / 2))
                b.e.y = Math.round(b.y - (b.e.h / 2))
            base.forEach(_cbv232_49)
            redraw()
        def _cbv232_50():
            base = None
            P.commit()
        bindRanges(p, _cbv232_47, _cbv232_50)
        def _cbv232_51(ev):
            apply({"rot": (+ev.target.value) or 0})
        p.querySelector("#trot").onchange = _cbv232_51
        def _cbv232_52():
            apply({"rot": 0, "flipX": False, "flipY": False})
            X.closePop()
        p.querySelector("#treset").onclick = _cbv232_52
    X.open(a, ((("<h5>Transform</h5><div class=\"pro-row\"><button data-t=\"r-90\">Rotate -90</button><button data-t=\"r90\">Rotate 90</button><button data-t=\"r180\">Rotate 180</button></div><div class=\"pro-row\"><button data-t=\"fx\">Flip left to right</button><button data-t=\"fy\">Flip top to bottom</button></div>" + range("Scale", "sc", 100, 10, 300, 1, "%")) + "<label>Rotation<input type=\"number\" id=\"trot\" value=\"") + Math.round(l[0].rot or 0)) + "\"></label><button class=\"pro-go\" id=\"treset\">Reset rotation and flips</button>", _cbv232_43)
X.btn("auto", "Transform", _cbv232_42)
# ---------- Arrange ----------
def moveZ(how):
    p = pg()
    ids = P.sel()
    l = sels()
    if not l.length:
        return
    def _cbv232_53(e):
        return ids.indexOf(e.id) < 0
    rest = p.els.filter(_cbv232_53)
    if how == "front":
        p.els = rest.concat(l)
    elif how == "back":
        p.els = l.concat(rest)
    else:
        var idx = p.els.indexOf(l[(l.length - 1) if (how == "up") else 0])
        var arr = p.els.slice()
        def _cbv232_54(e):
            arr.splice(arr.indexOf(e), 1)
        l.forEach(_cbv232_54)
        var at = Math.max(0, Math.min(arr.length, idx + ((1 - (l.length - 1)) if (how == "up") else (-1))))
        arr.splice.apply(arr, [at, 0].concat(l))
        p.els = arr
    P.drawPage()
    P.select(ids)
    P.commit()
def distribute(axis):
    def _cbv232_55(a, b):
        return (a.x - b.x) if (axis == "x") else (a.y - b.y)
    l = sels().slice().sort(_cbv232_55)
    if l.length < 3:
        X.toast("Pick three or more things to distribute!")
        return
    def _cbv232_56(s, e):
        return s + (e.w if (axis == "x") else e.h)
    b = bbox(l)
    tot = l.reduce(_cbv232_56, 0)
    gap = ((b.w if (axis == "x") else b.h) - tot) / (l.length - 1)
    pos = b.x if (axis == "x") else b.y
    def _cbv232_57(e):
        if axis == "x":
            e.x = Math.round(pos)
            pos += e.w + gap
        else:
            e.y = Math.round(pos)
            pos += e.h + gap
    l.forEach(_cbv232_57)
    redraw()
    P.commit()
def pageAlign(how):
    p = pg()
    def _cbv232_58(e):
        if how == "l":
            e.x = 0
        if how == "c":
            e.x = Math.round((p.w / 2) - (e.w / 2))
        if how == "r":
            e.x = p.w - e.w
        if how == "t":
            e.y = 0
        if how == "m":
            e.y = Math.round((p.h / 2) - (e.h / 2))
        if how == "b":
            e.y = p.h - e.h
    sels().forEach(_cbv232_58)
    redraw()
    P.commit()
def _cbv232_59(a):
    if not sels().length:
        X.toast("Pick something to arrange!")
        return
    def _cbv232_60(p):
        def _cbv232_61(b):
            def _cbv232_62():
                moveZ(b.dataset.z)
            b.onclick = _cbv232_62
        p.querySelectorAll("[data-z]").forEach(_cbv232_61)
        def _cbv232_63(b):
            def _cbv232_64():
                pageAlign(b.dataset.a)
            b.onclick = _cbv232_64
        p.querySelectorAll("[data-a]").forEach(_cbv232_63)
        def _cbv232_65(b):
            def _cbv232_66():
                distribute(b.dataset.d)
            b.onclick = _cbv232_66
        p.querySelectorAll("[data-d]").forEach(_cbv232_65)
        def _cbv232_67():
            l = sels()
            if l.length < 2:
                X.toast("Pick two or more things to group!")
                return
            g = uid()
            def _cbv232_68(e):
                e.g = g
            l.forEach(_cbv232_68)
            redraw()
            P.commit()
            X.closePop()
        p.querySelector("[data-g=\"1\"]").onclick = _cbv232_67
        def _cbv232_69():
            def _cbv232_70(e):
                del e.g
            sels().forEach(_cbv232_70)
            redraw()
            P.commit()
            X.closePop()
        p.querySelector("[data-g=\"0\"]").onclick = _cbv232_69
        def _cbv232_71():
            def _cbv232_72(e):
                return e.locked
            l = sels()
            to = not l.every(_cbv232_72)
            def _cbv232_73(e):
                e.locked = to
            l.forEach(_cbv232_73)
            redraw()
            P.commit()
            X.closePop()
        p.querySelector("[data-k=\"1\"]").onclick = _cbv232_71
    X.open(a, "<h5>Arrange</h5><div class=\"pro-row\"><button data-z=\"front\">To front</button><button data-z=\"up\">Forward</button></div><div class=\"pro-row\"><button data-z=\"down\">Backward</button><button data-z=\"back\">To back</button></div><h5 style=\"margin-top:12px\">Align to the page</h5><div class=\"pro-row\"><button data-a=\"l\">Left</button><button data-a=\"c\">Center</button><button data-a=\"r\">Right</button></div><div class=\"pro-row\"><button data-a=\"t\">Top</button><button data-a=\"m\">Middle</button><button data-a=\"b\">Bottom</button></div><h5 style=\"margin-top:12px\">Space evenly</h5><div class=\"pro-row\"><button data-d=\"x\">Across</button><button data-d=\"y\">Down</button></div><div class=\"pro-row\"><button data-g=\"1\">Group</button><button data-g=\"0\">Ungroup</button><button data-k=\"1\">Lock</button></div>", _cbv232_60)
X.btn("auto", "Arrange", _cbv232_59)
# ---------- Repeat ----------
def repeat(o):
    l = sels()
    if not l.length:
        return
    b = bbox(l)
    p = pg()
    made = []
    n = o.count
    cfor var i = 1; i < n; i += 1:
        var dx = 0
        var dy = 0
        var rot = 0
        if o.mode == "row":
            dx = i * (b.w + o.gap)
        elif o.mode == "column":
            dy = i * (b.h + o.gap)
        elif o.mode == "grid":
            var c = Math.max(1, o.cols)
            dx = (i % c) * (b.w + o.gap)
            dy = Math.floor(i / c) * (b.h + o.gap)
        elif o.mode == "circle":
            var a = ((i * 2) * Math.PI) / n
            var r = o.radius
            dx = Math.sin(a) * r
            dy = r - (Math.cos(a) * r)
            rot = ((a * 180) / Math.PI) if o.turn else 0
        var g = uid()
        def _cbv232_74(e):
            c2 = copyOf(e)
            c2.id = "e" + uid()
            c2.x = Math.round(e.x + dx)
            c2.y = Math.round(e.y + dy)
            if rot:
                c2.rot = ((e.rot or 0) + rot) % 360
            if e.g:
                c2.g = g + e.g
            p.els.push(c2)
            made.push(c2.id)
        l.forEach(_cbv232_74)
    P.drawPage()
    P.select(made)
    P.commit()
def mirror(axis):
    l = sels()
    b = bbox(l)
    p = pg()
    made = []
    if not l.length:
        return
    def _cbv232_75(e):
        c = copyOf(e)
        c.id = "e" + uid()
        if axis == "x":
            c.x = Math.round((b.x + b.w) + ((b.x + b.w) - (e.x + e.w)))
            c.flipX = not e.flipX
        else:
            c.y = Math.round((b.y + b.h) + ((b.y + b.h) - (e.y + e.h)))
            c.flipY = not e.flipY
        del c.g
        p.els.push(c)
        made.push(c.id)
    l.forEach(_cbv232_75)
    P.drawPage()
    P.select(made)
    P.commit()
def _cbv232_76(a):
    if not sels().length:
        X.toast("Pick something to repeat!")
        return
    def _cbv232_77(p):
        o = {"mode": "row", "count": 5, "gap": 20, "cols": 3, "radius": 240, "turn": True}
        def _cbv232_78(ev):
            b = ev.target.closest("button")
            if not b:
                return
            def _cbv232_79(x):
                x.classList.toggle("on", x == b)
            p.querySelectorAll("[data-k=m] button").forEach(_cbv232_79)
            o.mode = b.dataset.v
        p.querySelector("[data-k=m]").onclick = _cbv232_78
        def _cbv232_80(k, v):
            o[k] = v
        bindRanges(p, _cbv232_80)
        def _cbv232_81(ev):
            o.turn = ev.target.checked
        p.querySelector("#rturn").onchange = _cbv232_81
        def _cbv232_82():
            repeat(o)
            X.closePop()
        p.querySelector("#rgo").onclick = _cbv232_82
        def _cbv232_83(b):
            def _cbv232_84():
                mirror(b.dataset.mi)
                X.closePop()
            b.onclick = _cbv232_84
        p.querySelectorAll("[data-mi]").forEach(_cbv232_83)
    X.open(a, (((("<h5>Repeat</h5><div class=\"pro-seg\" data-k=\"m\"><button class=\"on\" data-v=\"row\">Row</button><button data-v=\"column\">Column</button><button data-v=\"grid\">Grid</button><button data-v=\"circle\">Circle</button></div>" + range("Copies", "count", 5, 2, 40)) + range("Gap", "gap", 20, 0, 200)) + range("Columns", "cols", 3, 1, 10)) + range("Radius", "radius", 240, 40, 700)) + "<label>Turn each copy<input type=\"checkbox\" id=\"rturn\" checked></label><button class=\"pro-go\" id=\"rgo\">Repeat</button><div class=\"pro-row\"><button data-mi=\"x\">Mirror right</button><button data-mi=\"y\">Mirror down</button></div>", _cbv232_77)
X.btn("auto", "Repeat", _cbv232_76)
# ---------- Mask ----------
def _cbv232_85(a):
    def _cbv232_86(e):
        return (e.type == "image") or (e.type == "shape")
    l = sels().filter(_cbv232_86)
    if not l.length:
        X.toast("Pick a picture or a shape to mask!")
        return
    def _cbv232_87(p):
        def _cbv232_88(b):
            def _cbv232_89():
                def _cbv232_90(e):
                    m = Math.min(e.w, e.h)
                    e.radius = Math.round(m / 2) if ((b.dataset.m == "circle") or (b.dataset.m == "pill")) else (Math.round(m * 0.18) if (b.dataset.m == "round") else 0)
                sels().forEach(_cbv232_90)
                redraw()
                P.commit()
            b.onclick = _cbv232_89
        p.querySelectorAll("[data-m]").forEach(_cbv232_88)
        def _cbv232_91(k, v):
            def _cbv232_92(e):
                e.radius = v
            sels().forEach(_cbv232_92)
            redraw()
        def _cbv232_93():
            P.commit()
        bindRanges(p, _cbv232_91, _cbv232_93)
        def _cbv232_94():
            def _cbv232_95(e):
                m = Math.min(e.w, e.h)
                e.x += (e.w - m) / 2
                e.y += (e.h - m) / 2
                e.w = e.h = m
            sels().forEach(_cbv232_95)
            redraw()
            P.commit()
        p.querySelector("[data-sq]").onclick = _cbv232_94
    X.open(a, ("<h5>Mask</h5><div class=\"af-bool\"><button data-m=\"circle\">Circle</button><button data-m=\"pill\">Pill</button><button data-m=\"round\">Rounded</button><button data-m=\"square\">Square</button></div>" + range("Corners", "rad", Math.round(l[0].radius or 0), 0, 300)) + "<div class=\"pro-row\"><button data-sq=\"1\">Make it square</button></div>", _cbv232_87)
X.btn("auto", "Mask", _cbv232_85)
# ---------- the left toolbar ----------
if window.PHV_ALL and (not PHV_ALL.photo):
    PHV_ALL.photo = "<path d=\"M4 8.5A1.5 1.5 0 0 1 5.5 7h2l1.2-2h6.6l1.2 2h2A1.5 1.5 0 0 1 20 8.5v9a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 17.5z\"/><circle cx=\"12\" cy=\"13\" r=\"3.6\"/>"
if window.PHV_ALL and (not PHV_ALL.nodecursor):
    PHV_ALL.nodecursor = "<path d=\"M6 3.2l12.4 8.1-5.4 1.2 3.3 6.2-2.4 1.3-3.3-6.2L6 17.3z\" fill=\"currentColor\"/>"
if window.PHV_ALL and (not PHV_ALL.kdinsert):
    PHV_ALL.kdinsert = "<rect x=\"2.5\" y=\"7.5\" width=\"19\" height=\"9\" rx=\"4.5\"/><path d=\"M12 10v4M10 12h4\"/><path d=\"M6.5 5.2l.5 1M17.5 5.2l-.5 1M12 3.6v1.3\" opacity=\".6\"/>"
DRAW = [["select", "Select (V)", "move"], ["node", "Node editor (A)", "nodecursor"], ["hand", "Hand (H)", "hand"], ["pen", "Pen (P)", "spline"], ["rect", "Rectangle (R)", "square"], ["ellipse", "Ellipse (O)", "circle"], ["squircle", "Squircle (Q)", "squircle"], ["line", "Line (L)", "minus"], ["shapekit", "Shape Kit: lots of shapes to click", "shapes"], ["text", "Text (T)", "type"], ["image", "Image (U)", "image"], ["brush", "Brush (B)", "paintbrush"], ["eraser", "Eraser (E)", "eraser"], ["crop", "Crop (C)", "frame"], ["zoom", "Zoom (Z)", "search"], ["eyedrop", "Eyedropper (I)", "pipette"]]
IC = {"Effects": "sparkles", "Transform": "maximize", "Arrange": "blocks", "Repeat": "repeat", "Mask": "crop", "Adjust": "contrast", "Photo": "photo", "Blend": "blend", "Shape math": "combine", "Offset path": "expand", "SVG": "image", "Plugins": "component", "Keydown Insert": "kdinsert", "Auto layout": "layout-grid", "Components": "component", "Styles": "palette", "Grid": "ruler", "Snaps": "magnet", "Inspect": "code", "Flowbin": "share", "Convert": "spline", "Chart": "chart-bar", "Table": "table", "Recolor": "wand"}
ORDER = [["Effects", "Transform", "Arrange", "Repeat", "Mask", "Adjust", "Photo", "Blend", "Shape math", "Offset path", "Convert", "Chart", "Table", "Recolor", "SVG", "Plugins", "Keydown Insert"], ["Auto layout", "Components", "Styles", "Grid", "Snaps", "Inspect", "Flowbin"]]
def moveRailInd():
    r = $("rail")
    if not r:
        return
    ind = r.querySelector(".rail-ind")
    on = r.querySelector("button.on")
    if not ind:
        return
    if not on:
        ind.style.opacity = 0
        return
    ind.style.opacity = 1
    ind.style.width = on.offsetWidth + "px"
    ind.style.height = on.offsetHeight + "px"
    ind.style.transform = ((("translate(" + (on.offsetLeft - 8)) + "px,") + on.offsetTop) + "px)"
def _cbv232_96(rail):
    rail.appendChild(el("i", "rail-ind"))
    setTimeout(moveRailInd, 30)
    def _cbv232_97(t):
        b = el("button", "tool" + (" on" if (t[0] == current) else ""), V(t[2]))
        b.type = "button"
        b.title = t[1]
        b.dataset.tool = t[0]
        def _cbv232_98(ev):
            ev.stopPropagation()
            X.closePop()
            if t[0] == "shapekit":
                if window.PallyShapeKit:
                    PallyShapeKit.toggle(b)
                return
            if t[0] == "image":
                set("select")
                var f = $("file")
                if f:
                    f.click()
                return
            set(t[0])
        b.addEventListener("click", _cbv232_98)
        rail.appendChild(b)
    DRAW.forEach(_cbv232_97)
    by = {}
    def _cbv232_99(r):
        by[r.label] = r
    X.reg.forEach(_cbv232_99)
    def _cbv232_100(g):
        rail.appendChild(el("hr", "rsep"))
        def _cbv232_101(n):
            r = by[n]
            if not r:
                return
            b = el("button", "", V(IC[n] or "sparkles"))
            b.type = "button"
            b.title = n
            def _cbv232_102(ev):
                ev.stopPropagation()
                r.fn(b)
            b.addEventListener("click", _cbv232_102)
            rail.appendChild(b)
        g.forEach(_cbv232_101)
    ORDER.forEach(_cbv232_100)
window.PallyRail = _cbv232_96
window.PallyTools = {"set": set, "mark": mark, "distribute": distribute, "pageAlign": pageAlign}
def _cbv232_103():
    if P.render:
        P.render()
setTimeout(_cbv232_103, 30)
