# radix: js wrap
# Pally Photo panel (Unlicense / CC0): live photo editing for the selected pictures, shapes, paths and chips (vectors included, they are drawn first and then adjusted).
# Looks, Auto, histogram, light, color, detail, effects, levels and curves. The settings live in e.photo (see photoengine.js) so nothing is ever lost: set them back to zero and
# the original is back.
js("'use strict'")
X = window.PallyPro
P = window.Palette
PL = window.PL
if (((not X) or (not P)) or (not PL)) or (not PL.photoProcess):
    return
el = X.el
if window.PHV_ALL and (not PHV_ALL.photo):
    PHV_ALL.photo = "<path d=\"M4 8.5A1.5 1.5 0 0 1 5.5 7h2l1.2-2h6.6l1.2 2h2A1.5 1.5 0 0 1 20 8.5v9a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 17.5z\"/><circle cx=\"12\" cy=\"13\" r=\"3.6\"/>"
GROUPS = [["Light", [["ex", "Exposure", -2, 2, 0.05], ["br", "Brightness", -100, 100, 1], ["co", "Contrast", -100, 100, 1], ["hi", "Highlights", -100, 100, 1], ["sh", "Shadows", -100, 100, 1], ["wh", "Whites", -100, 100, 1], ["bl", "Blacks", -100, 100, 1]]], ["Color", [["temp", "Temperature", -100, 100, 1], ["tint", "Tint", -100, 100, 1], ["vib", "Vibrance", -100, 100, 1], ["sat", "Saturation", -100, 100, 1], ["hue", "Hue", -180, 180, 1]]], ["Detail", [["clar", "Clarity", -100, 100, 1], ["shp", "Sharpen", 0, 100, 1], ["nr", "Noise reduction", 0, 100, 1]]], ["Effects", [["fade", "Fade", 0, 100, 1], ["vig", "Vignette", -100, 100, 1], ["vigs", "Vignette size", 0, 100, 1], ["grain", "Grain", 0, 100, 1]]], ["Levels", [["lb", "Black point", 0, 250, 1], ["lg", "Midtones", 0.3, 3, 0.01], ["lw", "White point", 5, 255, 1]]]]
copied = None
open = {"Light": True, "Color": True, "Detail": False, "Effects": False, "Levels": False, "Curves": False}
def targets():
    def _cb9507_1(e):
        return (((e.type != "text") and (e.type != "adjust")) and (e.type != "group")) and (e.type != "embed")
    return X.sels().filter(_cb9507_1)
def paramsOf(e):
    return Object.assign(PL.photoNew(), JSON.parse(JSON.stringify(e.photo or {})))
raf = 0
def put(list, params, commit):
    on = PL.photoActive(params)
    def _cb9507_2(e):
        e.photo = JSON.parse(JSON.stringify(params)) if on else None
    list.forEach(_cb9507_2)
    if not raf:
        def _cb9507_3():
            raf = 0
            P.drawPage()
            def _cb9507_4(e):
                return e.id
            P.select(X.sels().map(_cb9507_4))
        raf = requestAnimationFrame(_cb9507_3)
    if commit:
        P.commit()
def panel(anchor):
    list = targets()
    if not list.length:
        def _cb9507_5(e):
            return e.type == "text"
        var tx = X.sels().filter(_cb9507_5).length
        X.toast("Text cannot take photo edits yet. Use Text to path first, then edit it like any shape!" if tx else "Pick a picture, a shape or a path first!")
        return
    params = paramsOf(list[0])
    def _cb9507_6(p):
        p.style.width = "330px"
        p.style.maxHeight = "80vh"
        p.style.overflowY = "auto"
        root = p.querySelector(".ph-root")
        var histC
        histT = 0
        sliders = {}
        def hist():
            clearTimeout(histT)
            def _cb9507_7():
                e = list[0]
                if (not histC) or (not histC.isConnected):
                    return
                sc = Math.min(1, 220 / Math.max(e.w, e.h, 1))
                def _cb9507_8(k):
                    return P.IMG()[k.img if (k and k.img) else k]
                def _cb9507_9(cv):
                    d = cv.getContext("2d").getImageData(0, 0, cv.width, cv.height).data
                    H = [new Uint32Array(256), new Uint32Array(256), new Uint32Array(256)]
                    var i
                    mx = 1
                    cfor i = 0; i < d.length; i += 4:
                        if d[i + 3] < 128:
                            continue
                        H[0][d[i]] += 1
                        H[1][d[i + 1]] += 1
                        H[2][d[i + 2]] += 1
                    cfor i = 1; i < 255; i += 1:
                        mx = Math.max(mx, H[0][i], H[1][i], H[2][i])
                    c = histC.getContext("2d")
                    W = histC.width
                    Hh = histC.height
                    c.clearRect(0, 0, W, Hh)
                    c.globalCompositeOperation = "lighter"
                    def _cb9507_10(col, ch):
                        c.fillStyle = col
                        cfor var x = 0; x < 256; x += 1:
                            var hh = Math.min(1, H[ch][x] / mx) * (Hh - 2)
                            c.fillRect((x * W) / 256, Hh - hh, (W / 256) + 0.6, hh)
                    ["rgba(255,70,70,.55)", "rgba(70,255,110,.55)", "rgba(80,140,255,.6)"].forEach(_cb9507_10)
                    c.globalCompositeOperation = "source-over"
                PL.renderPage({"w": Math.max(1, Math.round(e.w)), "h": Math.max(1, Math.round(e.h)), "bg": {"t": "solid", "c": "rgba(0,0,0,0)"}, "els": [Object.assign({}, e, {"x": 0, "y": 0, "rot": 0, "opacity": 1, "blend": "normal", "hidden": False, "shadow": None})]}, sc, _cb9507_8).then(_cb9507_9)
            histT = setTimeout(_cb9507_7, 140)
        def set(patch, commit):
            Object.assign(params, patch)
            put(list, params, commit)
            hist()
        def reload(p2):
            params = p2
            put(list, params, True)
            build()
        def section(title, body):
            sec = el("section", "ph-sec" + (" open" if open[title] else ""))
            hd = el("button", "ph-hd", ("<span>" + title) + "</span><i></i>")
            hd.type = "button"
            def _cb9507_11():
                open[title] = not open[title]
                sec.classList.toggle("open", open[title])
            hd.onclick = _cb9507_11
            sec.appendChild(hd)
            bd = el("div", "ph-bd")
            sec.appendChild(bd)
            body(bd)
            return sec
        def slider(bd, s):
            row = el("label", "ph-row", ((((((("<span>" + s[1]) + "</span><input type=\"range\" min=\"") + s[2]) + "\" max=\"") + s[3]) + "\" step=\"") + s[4]) + "\"><output></output>")
            r = row.querySelector("input")
            o = row.querySelector("output")
            r.value = params[s[0]]
            def _cb9507_12():
                o.textContent = (+r.value).toFixed(2) if ((s[0] == "ex") or (s[0] == "lg")) else Math.round(+r.value)
            show = _cb9507_12
            show()
            def _cb9507_13():
                show()
                u = {}
                u[s[0]] = +r.value
                set(u)
            r.oninput = _cb9507_13
            def _cb9507_14():
                P.commit()
            r.onchange = _cb9507_14
            def _cb9507_15():
                r.value = PL.PHOTO_DEFAULT[s[0]]
                show()
                u = {}
                u[s[0]] = +r.value
                set(u, True)
            row.ondblclick = _cb9507_15
            sliders[s[0]] = r
            bd.appendChild(row)
        def curves(bd):
            ch = "m"
            cv = el("canvas", "ph-curve")
            cv.width = 240
            cv.height = 240
            tabs = el("div", "ph-tabs", "<button type=\"button\" data-c=\"m\" class=\"on\">RGB</button><button type=\"button\" data-c=\"r\">R</button><button type=\"button\" data-c=\"g\">G</button><button type=\"button\" data-c=\"b\">B</button><button type=\"button\" data-c=\"x\" title=\"Straighten all curves\">Reset</button>")
            bd.appendChild(tabs)
            bd.appendChild(cv)
            def _cb9507_16():
                js(r"""var c = params.curves || (params.curves = {});""")
                declare c
                js(r"""return c[ch] || (c[ch] = [[0, 0], [255, 255]]);""")
            pts = _cb9507_16
            dragI = -1
            def draw():
                c = cv.getContext("2d")
                W = cv.width
                c.clearRect(0, 0, W, W)
                c.strokeStyle = "rgba(255,255,255,.12)"
                c.lineWidth = 1
                cfor var g = 1; g < 4; g += 1:
                    c.beginPath()
                    c.moveTo((g * W) / 4, 0)
                    c.lineTo((g * W) / 4, W)
                    c.moveTo(0, (g * W) / 4)
                    c.lineTo(W, (g * W) / 4)
                    c.stroke()
                c.strokeStyle = "rgba(255,255,255,.22)"
                c.beginPath()
                c.moveTo(0, W)
                c.lineTo(W, 0)
                c.stroke()
                L = PL.curveLut(pts())
                col = {"m": "#ffffff", "r": "#ff6a6a", "g": "#5dff8a", "b": "#6aa0ff"}[ch]
                c.strokeStyle = col
                c.lineWidth = 2
                c.beginPath()
                cfor var x = 0; x < 256; x += 1:
                    var X2 = (x / 255) * W
                    var Y2 = W - ((L[x] / 255) * W)
                    c.lineTo(X2, Y2) if x else c.moveTo(X2, Y2)
                c.stroke()
                c.fillStyle = col
                def _cb9507_17(q):
                    c.beginPath()
                    c.arc((q[0] / 255) * W, W - ((q[1] / 255) * W), 5, 0, 7)
                    c.fill()
                pts().forEach(_cb9507_17)
            def pos(ev):
                r = cv.getBoundingClientRect()
                return [clampN(((ev.clientX - r.left) / r.width) * 255, 0, 255), clampN(255 - (((ev.clientY - r.top) / r.height) * 255), 0, 255)]
            def clampN(v, a, b):
                return a if (v < a) else (b if (v > b) else v)
            def _cb9507_18(ev):
                q = pos(ev)
                l = pts()
                best = -1
                var bd = 14
                def _cb9507_19(pt, i):
                    dd = Math.hypot(pt[0] - q[0], pt[1] - q[1])
                    if dd < bd:
                        bd = dd
                        best = i
                l.forEach(_cb9507_19)
                if best < 0:
                    l.push(q)
                    def _cb9507_20(a, b):
                        return a[0] - b[0]
                    l.sort(_cb9507_20)
                    best = l.indexOf(q)
                dragI = best
                cv.setPointerCapture(ev.pointerId)
                draw()
            cv.onpointerdown = _cb9507_18
            def _cb9507_21(ev):
                if dragI < 0:
                    return
                q = pos(ev)
                l = pts()
                pt = l[dragI]
                end = (dragI == 0) or (dragI == (l.length - 1))
                if not end:
                    var lo = l[dragI - 1][0] + 2
                    var hi = l[dragI + 1][0] - 2
                    pt[0] = clampN(q[0], lo, hi)
                pt[1] = q[1]
                set({"curves": params.curves})
                draw()
            cv.onpointermove = _cb9507_21
            def _cb9507_22():
                if dragI >= 0:
                    dragI = -1
                    P.commit()
            cv.onpointerup = _cb9507_22
            def _cb9507_23(ev):
                q = pos(ev)
                l = pts()
                cfor var i = 1; i < (l.length - 1); i += 1:
                    if Math.hypot(l[i][0] - q[0], l[i][1] - q[1]) < 12:
                        l.splice(i, 1)
                        set({"curves": params.curves}, True)
                        draw()
                        return
            cv.ondblclick = _cb9507_23
            def _cb9507_24(ev):
                var b = ev.target.closest("button")
                if not b:
                    return
                if b.dataset.c == "x":
                    params.curves = None
                    set({"curves": None}, True)
                    draw()
                    return
                ch = b.dataset.c
                def _cb9507_25(x):
                    x.classList.toggle("on", x == b)
                tabs.querySelectorAll("button").forEach(_cb9507_25)
                draw()
            tabs.onclick = _cb9507_24
            draw()
        def build():
            root.textContent = ""
            sliders = {}
            histC = el("canvas", "ph-hist")
            histC.width = 300
            histC.height = 70
            root.appendChild(histC)
            looks = el("div", "ph-looks")
            def _cb9507_26(l):
                var b = el("button", "", l[0])
                b.type = "button"
                def _cb9507_27():
                    reload(PL.photoLook(l[0]))
                b.onclick = _cb9507_27
                looks.appendChild(b)
            PL.PHOTO_LOOKS.forEach(_cb9507_26)
            root.appendChild(looks)
            acts = el("div", "ph-acts", "<button type=\"button\" id=\"phauto\" title=\"Set the levels and add a little life\">Auto</button><button type=\"button\" id=\"phcmp\" title=\"Hold to see the original\">Compare</button><button type=\"button\" id=\"phcopy\">Copy</button><button type=\"button\" id=\"phpaste\">Paste</button><button type=\"button\" id=\"phreset\">Reset</button>")
            root.appendChild(acts)
            def _cb9507_28():
                e = list[0]
                sc = Math.min(1, 420 / Math.max(e.w, e.h, 1))
                def _cb9507_29(k):
                    return P.IMG()[k.img if (k and k.img) else k]
                def _cb9507_30(cv):
                    reload(PL.photoAuto(cv))
                    X.toast("Auto done! Adjust it from there.")
                PL.renderPage({"w": Math.max(1, Math.round(e.w)), "h": Math.max(1, Math.round(e.h)), "bg": {"t": "solid", "c": "rgba(0,0,0,0)"}, "els": [Object.assign({}, e, {"x": 0, "y": 0, "rot": 0, "opacity": 1, "blend": "normal", "hidden": False, "shadow": None, "photo": None})]}, sc, _cb9507_29).then(_cb9507_30)
            acts.querySelector("#phauto").onclick = _cb9507_28
            def _cb9507_31(off):
                def _cb9507_32(e):
                    e.photo = None if off else (JSON.parse(JSON.stringify(params)) if PL.photoActive(params) else None)
                list.forEach(_cb9507_32)
                P.drawPage()
                def _cb9507_33(e):
                    return e.id
                P.select(X.sels().map(_cb9507_33))
            cmp = acts.querySelector("#phcmp")
            hold = _cb9507_31
            def _cb9507_34():
                hold(True)
            cmp.onpointerdown = _cb9507_34
            def _cb9507_35():
                hold(False)
            cmp.onpointerup = cmp.onpointerleave = _cb9507_35
            def _cb9507_36():
                copied = JSON.parse(JSON.stringify(params))
                X.toast("Copied! Pick other layers and press Paste.")
            acts.querySelector("#phcopy").onclick = _cb9507_36
            def _cb9507_37():
                if not copied:
                    X.toast("Copy the settings of a layer first!")
                    return
                reload(Object.assign(PL.photoNew(), JSON.parse(JSON.stringify(copied))))
            acts.querySelector("#phpaste").onclick = _cb9507_37
            def _cb9507_38():
                reload(PL.photoNew())
            acts.querySelector("#phreset").onclick = _cb9507_38
            def _cb9507_39(g):
                def _cb9507_40(bd):
                    def _cb9507_41(s):
                        slider(bd, s)
                    g[1].forEach(_cb9507_41)
                root.appendChild(section(g[0], _cb9507_40))
            GROUPS.forEach(_cb9507_39)
            root.appendChild(section("Curves", curves))
            root.appendChild(el("p", "ph-note", "Works on pictures, shapes, paths and chips. Double-click a slider to zero it. Everything stays editable, nothing is baked in."))
            hist()
        build()
    X.open(anchor, (("<h5>Photo <small>" + list.length) + (" layer" if (list.length == 1) else " layers")) + "</small></h5><div class=\"ph-root\"></div>", _cb9507_6)
b = X.btn("auto", "Photo", panel)
if b and b.querySelector("svg"):
    b.querySelector("svg").innerHTML = (window.PHV_ALL and PHV_ALL.photo) or ""
window.PallyPhoto = {"open": panel}
