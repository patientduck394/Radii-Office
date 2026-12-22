# radix: js wrap
# Pally Pro, Affinity side: blend modes, picture adjustments with presets, shape math (Add, Subtract, Intersect, Exclude), and grid + guides.
# Uses the dock from figma.js. Uncopyright.
js("'use strict'")
X = window.PallyPro
P = window.Palette
PLg = window.PL
if (not X) or (not P):
    return
def _cb0hvh_1(id):
    return document.getElementById(id)
$ = _cb0hvh_1
ICO = {"blend": "<circle cx=\"9\" cy=\"12\" r=\"6\"/><circle cx=\"15\" cy=\"12\" r=\"6\"/>", "adj": "<path d=\"M5 6h14M5 12h14M5 18h14\"/><circle cx=\"9\" cy=\"6\" r=\"2\" fill=\"currentColor\"/><circle cx=\"15\" cy=\"12\" r=\"2\" fill=\"currentColor\"/><circle cx=\"8\" cy=\"18\" r=\"2\" fill=\"currentColor\"/>", "bool": "<circle cx=\"9\" cy=\"12\" r=\"5.5\"/><rect x=\"11\" y=\"6.5\" width=\"10\" height=\"11\" rx=\"2\"/>", "grid": "<path d=\"M4 4h16v16H4zM4 9.3h16M4 14.7h16M9.3 4v16M14.7 4v16\"/>"}
def mk(ic, label, fn):
    b = X.btn("auto", label, fn)
    b.querySelector("svg").innerHTML = ICO[ic]
    return b
def redraw():
    P.drawPage()
    def _cb0hvh_2(e):
        return e.id
    P.select(X.sels().map(_cb0hvh_2))
# ---------- Blend modes ----------
BLENDS = [["normal", "Normal"], ["multiply", "Multiply"], ["screen", "Screen"], ["overlay", "Overlay"], ["darken", "Darken"], ["lighten", "Lighten"], ["color-dodge", "Color dodge"], ["color-burn", "Color burn"], ["hard-light", "Hard light"], ["soft-light", "Soft light"], ["difference", "Difference"], ["exclusion", "Exclusion"], ["hue", "Hue"], ["saturation", "Saturation"], ["color", "Color"], ["luminosity", "Luminosity"]]
def _cb0hvh_3(a):
    l = X.sels()
    if not l.length:
        X.toast("Pick something first!")
        return
    cur = l[0].blend or "normal"
    op = 1 if (l[0].opacity == None) else l[0].opacity
    def _cb0hvh_4(b):
        return ((((("<button data-b=\"" + b[0]) + "\"") + (" class=\"on\"" if (b[0] == cur) else "")) + "><i></i>") + b[1]) + "</button>"
    def _cb0hvh_5(p):
        def _cb0hvh_6(b):
            def _cb0hvh_7():
                def _cb0hvh_8(e):
                    e.blend = b.dataset.b
                X.sels().forEach(_cb0hvh_8)
                def _cb0hvh_9(x):
                    x.classList.toggle("on", x == b)
                p.querySelectorAll("[data-b]").forEach(_cb0hvh_9)
                redraw()
                P.commit()
            b.onclick = _cb0hvh_7
        p.querySelectorAll("[data-b]").forEach(_cb0hvh_6)
        r = p.querySelector("#afo")
        def _cb0hvh_10():
            p.querySelector("#afov").textContent = r.value + "%"
            def _cb0hvh_11(e):
                e.opacity = r.value / 100
            X.sels().forEach(_cb0hvh_11)
            redraw()
        r.oninput = _cb0hvh_10
        def _cb0hvh_12():
            P.commit()
        r.onchange = _cb0hvh_12
    X.open(a, ((((("<h5>Blend mode</h5><div class=\"pro-list af-bl\">" + BLENDS.map(_cb0hvh_4).join("")) + "</div><label>Opacity <input type=\"range\" min=\"0\" max=\"100\" value=\"") + Math.round(op * 100)) + "\" id=\"afo\"><b id=\"afov\">") + Math.round(op * 100)) + "%</b></label>", _cb0hvh_5)
mk("blend", "Blend", _cb0hvh_3)
# ---------- Adjustments (live, on pictures) ----------
ADJ = [["br", "Brightness", 0, 200, 100], ["co", "Contrast", 0, 200, 100], ["sa", "Saturation", 0, 300, 100], ["hu", "Hue", -180, 180, 0], ["se", "Sepia", 0, 100, 0], ["gs", "Black and white", 0, 100, 0], ["iv", "Invert", 0, 100, 0], ["bl", "Blur", 0, 20, 0]]
LOOKS = [["Original", {}], ["Vivid", {"sa": 160, "co": 115}], ["Mono", {"gs": 100, "co": 110}], ["Fade", {"co": 85, "br": 108, "sa": 85}], ["Warm", {"se": 35, "sa": 120}], ["Cool", {"hu": -20, "sa": 110}], ["Noir", {"gs": 100, "co": 140, "br": 90}], ["Dream", {"bl": 1.5, "br": 110, "sa": 120}]]
def _cb0hvh_13(a):
    def _cb0hvh_14(e):
        return e.type == "image"
    l = X.sels().filter(_cb0hvh_14)
    if not l.length:
        X.toast("Pick a picture to adjust!")
        return
    f = Object.assign({}, l[0].filter or {})
    def _cb0hvh_15(k, i):
        return ((("<button data-l=\"" + i) + "\">") + k[0]) + "</button>"
    def _cb0hvh_16(k):
        return ((((((((("<label>" + k[1]) + "<input type=\"range\" data-k=\"") + k[0]) + "\" min=\"") + k[2]) + "\" max=\"") + k[3]) + "\" value=\"") + (f[k[0]] if (f[k[0]] != None) else k[4])) + "\"></label>"
    def _cb0hvh_17(p):
        def apply(o):
            def _cb0hvh_18(e):
                e.filter = Object.assign({}, o)
            l.forEach(_cb0hvh_18)
            redraw()
        def _cb0hvh_19(r):
            def _cb0hvh_20():
                f[r.dataset.k] = +r.value
                apply(f)
            r.oninput = _cb0hvh_20
            def _cb0hvh_21():
                P.commit()
            r.onchange = _cb0hvh_21
        p.querySelectorAll("input[data-k]").forEach(_cb0hvh_19)
        def _cb0hvh_22(b):
            def _cb0hvh_23():
                f = Object.assign({}, LOOKS[+b.dataset.l][1])
                def _cb0hvh_24(k):
                    p.querySelector(("[data-k=" + k[0]) + "]").value = f[k[0]] if (f[k[0]] != None) else k[4]
                ADJ.forEach(_cb0hvh_24)
                apply(f)
                P.commit()
            b.onclick = _cb0hvh_23
        p.querySelectorAll("[data-l]").forEach(_cb0hvh_22)
        def _cb0hvh_25():
            f = {}
            def _cb0hvh_26(k):
                p.querySelector(("[data-k=" + k[0]) + "]").value = k[4]
            ADJ.forEach(_cb0hvh_26)
            def _cb0hvh_27(e):
                e.filter = None
            l.forEach(_cb0hvh_27)
            redraw()
            P.commit()
        p.querySelector("#afr").onclick = _cb0hvh_25
    X.open(a, ((("<h5>Adjustments <small>live</small></h5><div class=\"af-looks\">" + LOOKS.map(_cb0hvh_15).join("")) + "</div>") + ADJ.map(_cb0hvh_16).join("")) + "<button class=\"pro-go\" id=\"afr\">Reset</button>", _cb0hvh_17)
mk("adj", "Adjust", _cb0hvh_13)
# ---------- Shape math: the bottom shape is the base, the others act on it. Shapes and lines stay paths; pictures become one picture. ----------
def drawOne(e, d):
    pg = {"w": d.pg.w, "h": d.pg.h, "bg": {"t": "solid", "c": "rgba(0,0,0,0)"}, "els": [Object.assign({}, e, {"opacity": 1, "blend": "normal", "shadow": None, "hidden": False})]}
    def _cb0hvh_28(k):
        return P.IMG()[k]
    return PLg.renderPage(pg, 1, _cb0hvh_28)
def boolOp(op):
    def _cb0hvh_29(e):
        return e.type != "text"
    l = X.sels().filter(_cb0hvh_29)
    if l.length < 2:
        X.toast("Pick two or more shapes!")
        return
    d = P.doc()
    pg = d.pages[d.cur]
    order = pg.els
    def _cb0hvh_30(a, b):
        return order.indexOf(a) - order.indexOf(b)
    l.sort(_cb0hvh_30)
    def _cb0hvh_31(e):
        return e.type == "shape"
    if window.PallyBool and l.every(_cb0hvh_31):
        var ne0 = None
        try:
            ne0 = PallyBool.apply(op, l)
        except Exception as err:
            ne0 = None
        if ne0 and ne0.empty:
            X.toast("Nothing is left of those shapes!")
            return
        if Array.isArray(ne0):
            # Divide: many pieces
            if not ne0.length:
                X.toast("Nothing is left of those shapes!")
                return
            def _cb0hvh_32(e):
                return e.id
            def _cb0hvh_33(e):
                return pg.els.indexOf(e)
            var idsD = l.map(_cb0hvh_32)
            var atD = Math.max.apply(None, l.map(_cb0hvh_33)) - (l.length - 1)
            def _cb0hvh_34(e):
                return idsD.indexOf(e.id) < 0
            pg.els = pg.els.filter(_cb0hvh_34)
            var args = [Math.max(0, Math.min(atD, pg.els.length)), 0].concat(ne0)
            Array.prototype.splice.apply(pg.els, args)
            P.drawPage()
            def _cb0hvh_35(e):
                return e.id
            P.select(ne0.map(_cb0hvh_35))
            P.commit()
            X.toast(("Divided into " + ne0.length) + " pieces! They are still paths!")
            return
        if ne0:
            def _cb0hvh_36(e):
                return e.id
            def _cb0hvh_37(e):
                return pg.els.indexOf(e)
            var ids0 = l.map(_cb0hvh_36)
            var at = Math.max.apply(None, l.map(_cb0hvh_37)) - (l.length - 1)
            def _cb0hvh_38(e):
                return ids0.indexOf(e.id) < 0
            pg.els = pg.els.filter(_cb0hvh_38)
            pg.els.splice(Math.max(0, Math.min(at, pg.els.length)), 0, ne0)
            P.drawPage()
            P.select([ne0.id])
            P.commit()
            X.toast(("Minus back" if (op == "minusback") else (op[0].toUpperCase() + op.slice(1))) + " done! It is still a path!")
            return
        if ((op == "combine") or (op == "divide")) or (op == "minusback"):
            X.toast("Combine needs closed shapes (not open lines or pictures)!" if (op == "combine") else "That did not work on these shapes!")
            return
    if ((op == "combine") or (op == "divide")) or (op == "minusback"):
        X.toast("This one needs shapes, not pictures!")
        return
    b = X.bbox(l)
    pad = 2
    W = Math.ceil(b.w + (pad * 2))
    H = Math.ceil(b.h + (pad * 2))
    out = document.createElement("canvas")
    out.width = W
    out.height = H
    cx = out.getContext("2d")
    chain = Promise.resolve()
    first = True
    def _cb0hvh_39(e):
        def _cb0hvh_40():
            return drawOne(e, {"pg": pg})
        def _cb0hvh_41(cv):
            sx = b.x - pad
            sy = b.y - pad
            if first:
                cx.drawImage(cv, sx, sy, W, H, 0, 0, W, H)
                first = False
                return
            cx.globalCompositeOperation = "source-over" if (op == "add") else ("destination-out" if (op == "subtract") else ("destination-in" if (op == "intersect") else "xor"))
            cx.drawImage(cv, sx, sy, W, H, 0, 0, W, H)
            cx.globalCompositeOperation = "source-over"
        chain = chain.then(_cb0hvh_40).then(_cb0hvh_41)
    l.forEach(_cb0hvh_39)
    def _cb0hvh_42():
        src = out.toDataURL("image/png")
        id = "bo" + X.uid()
        P.IMG()[id] = src
        PLg.loadImg(id, src)
        def _cb0hvh_43(e):
            return e.id
        ids = l.map(_cb0hvh_43)
        def _cb0hvh_44(e):
            return ids.indexOf(e.id) < 0
        pg.els = pg.els.filter(_cb0hvh_44)
        ne = {"id": "e" + X.uid(), "type": "image", "img": id, "x": Math.round(b.x - pad), "y": Math.round(b.y - pad), "w": W, "h": H, "rot": 0, "opacity": 1, "radius": 0, "filter": None}
        pg.els.push(ne)
        P.drawPage()
        P.select([ne.id])
        P.commit()
        X.toast((op[0].toUpperCase() + op.slice(1)) + " done! It is a picture now!")
    def _cb0hvh_45():
        X.toast("That did not work on these shapes!")
    chain.then(_cb0hvh_42).catch(_cb0hvh_45)
def _cb0hvh_46(a):
    def _cb0hvh_47(p):
        def _cb0hvh_48(b):
            def _cb0hvh_49():
                X.closePop()
                boolOp(b.dataset.o)
            b.onclick = _cb0hvh_49
        p.querySelectorAll("[data-o]").forEach(_cb0hvh_48)
    X.open(a, "<h5>Shape math</h5><div class=\"af-bool\"><button data-o=\"add\"><svg viewBox=\"0 0 40 40\"><circle cx=\"15\" cy=\"20\" r=\"11\"/><circle cx=\"25\" cy=\"20\" r=\"11\"/></svg>Add</button><button data-o=\"subtract\"><svg viewBox=\"0 0 40 40\"><path d=\"M15 9a11 11 0 1 0 6 20 11 11 0 0 1 0-20z\"/></svg>Subtract</button><button data-o=\"intersect\"><svg viewBox=\"0 0 40 40\"><path d=\"M20 10a11 11 0 0 1 0 20 11 11 0 0 1 0-20z\"/></svg>Intersect</button><button data-o=\"xor\"><svg viewBox=\"0 0 40 40\"><path fill-rule=\"evenodd\" d=\"M15 9a11 11 0 1 0 0 22 11 11 0 0 0 5-1.2A11 11 0 0 0 25 31a11 11 0 1 0 0-22 11 11 0 0 0-5 1.2A11 11 0 0 0 15 9z\"/></svg>Exclude</button><button data-o=\"combine\"><svg viewBox=\"0 0 40 40\"><path d=\"M7 7h16v10h10v16H17V23H7z\"/></svg>Combine</button><button data-o=\"divide\"><svg viewBox=\"0 0 40 40\"><path d=\"M8 8h13v13H8z\"/><path d=\"M23 14h9v9h-9zM14 23h9v9h-9z\" opacity=\".55\"/></svg>Divide</button><button data-o=\"minusback\"><svg viewBox=\"0 0 40 40\"><path fill-rule=\"evenodd\" d=\"M6 6h20v20H6zM17 17h17v17H17z\" opacity=\".9\"/></svg>Minus back</button></div><p class=\"pro-none\">The lowest shape is the base. Add, Subtract, Intersect or Exclude with the shapes above it. Lines work too, so a line can cut right through a shape. Combine joins the outlines into one path without cutting them (overlaps stay filled), Divide makes every overlapping region its own shape, and Minus back cuts the lower shapes out of the top one. Shapes stay shapes!</p>", _cb0hvh_47)
mk("bool", "Shape math", _cb0hvh_46)
# ---------- Grid and guides ----------
st = {"grid": 0, "guides": False, "margin": False}
ov = None
def paintGuides():
    page = $("page")
    if not page:
        return
    if ov:
        ov.remove()
    ov = None
    if ((not st.grid) and (not st.guides)) and (not st.margin):
        return
    ov = X.el("div", "pro-grid")
    d = P.doc()
    pg = d.pages[d.cur]
    bg = []
    if st.grid:
        bg.push("linear-gradient(to right, rgba(10,132,255,.5) 1px, transparent 1px)", "linear-gradient(to bottom, rgba(10,132,255,.5) 1px, transparent 1px)")
    ov.style.backgroundImage = bg.join(",")
    ov.style.backgroundSize = ((st.grid + "px ") + st.grid) + "px"
    h = ""
    if st.guides:
        h += "<i class=\"v\" style=\"left:50%\"></i><i class=\"h\" style=\"top:50%\"></i><i class=\"v\" style=\"left:33.333%\"></i><i class=\"v\" style=\"left:66.666%\"></i><i class=\"h\" style=\"top:33.333%\"></i><i class=\"h\" style=\"top:66.666%\"></i>"
    if st.margin:
        h += ("<b style=\"inset:" + Math.round(Math.min(pg.w, pg.h) * 0.05)) + "px\"></b>"
    ov.innerHTML = h
    page.appendChild(ov)
def _cb0hvh_50(a):
    def _cb0hvh_51(n):
        return ((((("<button data-v=\"" + n) + "\"") + (" class=\"on\"" if (st.grid == n) else "")) + ">") + (n if n else "Off")) + "</button>"
    def _cb0hvh_52(p):
        def _cb0hvh_53(e):
            b = e.target.closest("button")
            if not b:
                return
            st.grid = +b.dataset.v
            def _cb0hvh_54(x):
                x.classList.toggle("on", x == b)
            p.querySelectorAll("[data-k=g] button").forEach(_cb0hvh_54)
            paintGuides()
        p.querySelector("[data-k=g]").onclick = _cb0hvh_53
        def _cb0hvh_55(e):
            st.guides = e.target.checked
            paintGuides()
        p.querySelector("#afg").onchange = _cb0hvh_55
        def _cb0hvh_56(e):
            st.margin = e.target.checked
            paintGuides()
        p.querySelector("#afm").onchange = _cb0hvh_56
    X.open(a, ((((("<h5>Grid and guides</h5><div class=\"pro-seg\" data-k=\"g\">" + [0, 8, 16, 32, 64].map(_cb0hvh_51).join("")) + "</div><label>Center and thirds <input type=\"checkbox\" id=\"afg\"") + (" checked" if st.guides else "")) + "></label><label>Safe margin <input type=\"checkbox\" id=\"afm\"") + (" checked" if st.margin else "")) + "></label>", _cb0hvh_52)
mk("grid", "Grid", _cb0hvh_50)
def _cb0hvh_57():
    return st.grid
X.gridSize = _cb0hvh_57
drawPageOrig = P.drawPage
def _cb0hvh_58():
    if (ov and $("page")) and (not $("page").contains(ov)):
        paintGuides()
setInterval(_cb0hvh_58, 600)
