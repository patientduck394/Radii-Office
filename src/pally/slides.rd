# radix: js wrap
# Pally Slides: a slide strip, slide layouts, backgrounds for one or all slides, and a full screen Present mode. Unlicense.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not X)) or (not PL):
    return
def _cba70j_1(id):
    return document.getElementById(id)
$ = _cba70j_1
work = $("work")
if not work:
    return
ICO = {"play": "<path d=\"M7 5l12 7-12 7z\" fill=\"currentColor\"/>", "bg": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"3\"/><path d=\"M3 15l5-4 4 3 3-2 6 4\"/>", "add": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2.5\"/><path d=\"M12 9v6M9 12h6\"/>"}
bar = document.createElement("div")
bar.className = "slbar"
def _cba70j_2(ic, label, id):
    return ((((((("<button type=\"button\" id=\"" + id) + "\" title=\"") + label) + "\"><svg width=\"17\" height=\"17\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">") + ICO[ic]) + "</svg><span>") + label) + "</span></button>"
mk = _cba70j_2
bar.innerHTML = (((mk("play", "Present", "slpres") + "<i></i>") + mk("bg", "Background", "slbg")) + mk("add", "Add slide", "sladd")) + "<em id=\"slcount\"></em>"
work.appendChild(bar)
def clone(o):
    return JSON.parse(JSON.stringify(o))
def lumOf(bg):
    c = bg.c1 if (bg and (bg.t == "grad")) else (bg and bg.c)
    c = (c or "#ffffff").replace("#", "")
    if c.length == 3:
        c = c.replace(regex(".", "g"), "$&$&")
    n = parseInt(c, 16) or 0
    return (((0.2126 * ((n >> 16) & 255)) + (0.7152 * ((n >> 8) & 255))) + (0.0722 * (n & 255))) / 255
def cur():
    d = P.doc()
    return d.pages[d.cur]
# ---------- backgrounds ----------
SOLID = ["#ffffff", "#f6f1e7", "#e8eefc", "#fde68a", "#bbf7d0", "#fbcfe8", "#ff8a1f", "#14161f", "#1b1030", "#0b1b24"]
GRAD = [{"t": "grad", "a": 160, "c1": "#00d4ff", "c2": "#1d4ed8"}, {"t": "grad", "a": 135, "c1": "#ff8a1f", "c2": "#ec4899"}, {"t": "grad", "a": 180, "c1": "#2a1b5c", "c2": "#7c5cff"}, {"t": "grad", "a": 160, "c1": "#10b981", "c2": "#064e3b"}, {"t": "grad", "a": 120, "c1": "#fef3c7", "c2": "#fdba74"}, {"t": "grad", "a": 200, "c1": "#0f172a", "c2": "#334155"}, {"t": "grad", "kind": "radial", "rr": 1, "c1": "#ffffff", "c2": "#a5b4fc", "p0": [0.5, 0.5], "p1": [1.05, 0.5]}, {"t": "grad", "kind": "radial", "rr": 1, "c1": "#fb923c", "c2": "#7c2d12", "p0": [0.3, 0.3], "p1": [1.1, 0.3]}, {"t": "grad", "kind": "radial", "rr": 1, "c1": "#38bdf8", "c2": "#0b1b24", "p0": [0.5, 0.45], "p1": [1.0, 0.45]}]
def gradCss(g):
    return PL.cssGrad(g, 100, 100)
INK = ["#14161f", "#ffffff"]
DIM = ["#6b7280", "#c4c4ca"]
def applyBg(bg, all):
    d = P.doc()
    list = d.pages if all else [d.pages[d.cur]]
    dark = lumOf(bg) < .5
    def _cba70j_3(p):
        p.bg = clone(bg)
        def _cba70j_4(e):
            if e.type != "text":
                return
            c = (e.color or "").toLowerCase()
            if INK.indexOf(c) >= 0:
                e.color = "#ffffff" if dark else "#14161f"
            elif DIM.indexOf(c) >= 0:
                e.color = "#c4c4ca" if dark else "#6b7280"
        p.els.forEach(_cba70j_4)
    list.forEach(_cba70j_3)
    P.drawPage()
    P.commit()
    if P.redrawQuiet:
        P.redrawQuiet()
scopeAll = False
def bgPanel(a):
    p = cur()
    now = p.bg.c if (p.bg and (p.bg.t == "solid")) else "#ffffff"
    def _cba70j_5(c, i):
        return ((((("<button type=\"button\" data-i=\"s" + i) + "\" style=\"background:") + c) + "\" title=\"") + c) + "\"></button>"
    def _cba70j_6(g, i):
        return ((("<button type=\"button\" data-i=\"g" + i) + "\" style=\"background:") + gradCss(g)) + "\"></button>"
    def _cba70j_7(pop):
        def _cba70j_8(b):
            def _cba70j_9():
                scopeAll = b.dataset.s == "all"
                def _cba70j_10(x):
                    x.classList.toggle("on", x == b)
                pop.querySelectorAll(".slscope button").forEach(_cba70j_10)
            b.onclick = _cba70j_9
        pop.querySelectorAll(".slscope button").forEach(_cba70j_8)
        def _cba70j_11(b):
            def _cba70j_12():
                k = b.dataset.i
                applyBg({"t": "solid", "c": SOLID[+k.slice(1)]} if (k[0] == "s") else GRAD[+k.slice(1)], scopeAll)
            b.onclick = _cba70j_12
        pop.querySelectorAll(".slsw button").forEach(_cba70j_11)
        c = pop.querySelector("#slc")
        def _cba70j_13():
            applyBg({"t": "solid", "c": c.value}, scopeAll)
        c.addEventListener("input", _cba70j_13)
    X.open(a, (((((((((("<h5>Slide background</h5><div class=\"pro-seg slscope\"><button type=\"button\" data-s=\"one\" class=\"" + ("" if scopeAll else "on")) + "\">This slide</button><button type=\"button\" data-s=\"all\" class=\"") + ("on" if scopeAll else "")) + "\">All slides</button></div>") + "<div class=\"slsw\">") + SOLID.map(_cba70j_5).join("")) + GRAD.map(_cba70j_6).join("")) + "</div>") + "<label class=\"slcust\">Your own color<input type=\"color\" id=\"slc\" value=\"") + now) + "\"></label><p class=\"pro-none\">Pick This slide or All slides first, then a color!</p>", _cba70j_7)
# ---------- slide layouts ----------
def addSlide(kind):
    d = P.doc()
    c = cur()
    np = PL.page(c.w, c.h, clone(c.bg))
    np.sl = True
    dark = lumOf(c.bg) < .5
    ink = "#ffffff" if dark else "#14161f"
    dim = "#c4c4ca" if dark else "#6b7280"
    T = PL.T.text
    W = c.w
    H = c.h
    def _cba70j_14(text, x, y, w, size, o, lines):
        e = T(text, x, y, w, size, o)
        e.h = ((size * (e.lh or 1.2)) * (lines or 1)) + 10
        return e
    t = _cba70j_14
    if kind == "title":
        np.els = [t("Click to add a title", W * .083, H * .35, W * .834, 128, {"bold": True, "align": "center", "color": ink}), t("Add a subtitle", W * .083, H * .56, W * .834, 56, {"align": "center", "color": dim})]
    elif kind == "content":
        np.els = [t("Slide title", W * .0625, H * .08, W * .875, 84, {"bold": True, "color": ink}), t("Click to add text\n• A first point\n• A second point\n• A third point", W * .0625, H * .26, W * .875, 52, {"color": ink, "lh": 1.55}, 4)]
    elif kind == "two":
        np.els = [t("Slide title", W * .0625, H * .08, W * .875, 84, {"bold": True, "color": ink}), t("Left side\n• A point\n• Another point", W * .0625, H * .26, W * .42, 46, {"color": ink, "lh": 1.55}, 3), t("Right side\n• A point\n• Another point", W * .52, H * .26, W * .42, 46, {"color": ink, "lh": 1.55}, 3)]
    elif kind == "section":
        np.els = [t("Section title", W * .083, H * .38, W * .75, 150, {"bold": True, "color": ink}), t("A short line about it", W * .083, H * .62, W * .75, 52, {"color": dim})]
    d.pages.splice(d.cur + 1, 0, np)
    d.cur += 1
    P.render()
    P.commit()
    P.fit()
LAY = [["title", "Title slide"], ["content", "Title and text"], ["two", "Two columns"], ["section", "Section"], ["blank", "Blank"]]
def addPanel(a):
    def _cba70j_15(l):
        return ((("<button type=\"button\" data-l=\"" + l[0]) + "\"><i></i>") + l[1]) + "</button>"
    def _cba70j_16(pop):
        def _cba70j_17(b):
            def _cba70j_18():
                addSlide(b.dataset.l)
            b.onclick = _cba70j_18
        pop.querySelectorAll("[data-l]").forEach(_cba70j_17)
    X.open(a, ("<h5>Add a slide</h5><div class=\"pro-list\">" + LAY.map(_cba70j_15).join("")) + "</div>", _cba70j_16)
# ---------- present ----------
ov = None
idx = 0
cache = {}
def showSlide(i):
    d = P.doc()
    idx = Math.max(0, Math.min(d.pages.length - 1, i))
    p = d.pages[idx]
    cv = ov.querySelector("canvas")
    k = Math.min(innerWidth / p.w, innerHeight / p.h)
    dpr = Math.min(2, window.devicePixelRatio or 1)
    cv.style.width = Math.round(p.w * k) + "px"
    cv.style.height = Math.round(p.h * k) + "px"
    ov.querySelector(".plc").textContent = ((idx + 1) + " / ") + d.pages.length
    key = (((idx + ":") + Math.round((k * dpr) * 100)) + ":") + p.id
    def _cba70j_19(img):
        cv.width = img.width
        cv.height = img.height
        cv.getContext("2d").drawImage(img, 0, 0)
        cv.classList.remove("in")
        js(r"""void cv.offsetWidth;""")
        cv.classList.add("in")
    draw = _cba70j_19
    if cache[key]:
        draw(cache[key])
    else:
        def _cba70j_20(id):
            return P.IMG()[id]
        def _cba70j_21(img):
            cache[key] = img
            if ov and (idx == i):
                draw(img)
        PL.renderPage(p, k * dpr, _cba70j_20).then(_cba70j_21)
def onKey(e):
    if not ov:
        return
    k = e.key
    e.preventDefault()
    e.stopImmediatePropagation()
    if k == "Escape":
        stop()
    elif ((((k == "ArrowRight") or (k == "ArrowDown")) or (k == " ")) or (k == "PageDown")) or (k == "Enter"):
        if idx >= (P.doc().pages.length - 1):
            stop()
        else:
            showSlide(idx + 1)
    elif (((k == "ArrowLeft") or (k == "ArrowUp")) or (k == "PageUp")) or (k == "Backspace"):
        showSlide(idx - 1)
    elif k == "Home":
        showSlide(0)
    elif k == "End":
        showSlide(P.doc().pages.length - 1)
def start(from_):
    if ov:
        return
    d = P.doc()
    cache = {}
    ov = document.createElement("div")
    ov.className = "present"
    ov.innerHTML = "<canvas></canvas><div class=\"plc\"></div><button type=\"button\" class=\"plx\" title=\"Leave (Esc)\">×</button>"
    document.body.appendChild(ov)
    def _cba70j_22(e):
        if e.target.closest(".plx"):
            stop()
            return
        if e.clientX < (innerWidth / 3):
            showSlide(idx - 1)
        elif idx >= (d.pages.length - 1):
            stop()
        else:
            showSlide(idx + 1)
    ov.addEventListener("click", _cba70j_22)
    window.addEventListener("keydown", onKey, True)
    window.addEventListener("resize", onResize)
    try:
        if ov.requestFullscreen:
            def _cba70j_23():
                pass
            ov.requestFullscreen().catch(_cba70j_23)
    except Exception as e:
        pass
    document.addEventListener("fullscreenchange", onFs)
    showSlide(d.cur if (from_ == None) else from_)
def onResize():
    if ov:
        showSlide(idx)
def onFs():
    if ov and (not document.fullscreenElement):
        stop()
def stop():
    if not ov:
        return
    window.removeEventListener("keydown", onKey, True)
    window.removeEventListener("resize", onResize)
    document.removeEventListener("fullscreenchange", onFs)
    try:
        if document.fullscreenElement:
            document.exitFullscreen()
    except Exception as e:
        pass
    ov.remove()
    ov = None
def _cba70j_24():
    start()
$("slpres").onclick = _cba70j_24
def _cba70j_25(e):
    bgPanel(e.currentTarget)
$("slbg").onclick = _cba70j_25
def _cba70j_26(e):
    addPanel(e.currentTarget)
$("sladd").onclick = _cba70j_26
def _cba70j_27():
    d = P.doc()
    p = d.pages[d.cur]
    c = $("slcount")
    if c:
        c.textContent = ((("Slide " + (d.cur + 1)) + " of ") + d.pages.length) if (p and p.sl) else ""
setInterval(_cba70j_27, 400)
def _cba70j_28(e):
    if (e.key == "F5") and document.body.classList.contains("sl"):
        e.preventDefault()
        start()
document.addEventListener("keydown", _cba70j_28)
def _cba70j_29():
    bgPanel($("slbg"))
def _cba70j_30():
    addPanel($("sladd"))
window.PallySlides = {"present": start, "addSlide": addSlide, "background": _cba70j_29, "add": _cba70j_30}
