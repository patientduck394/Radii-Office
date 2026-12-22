# radix: js strict wrap
# Pally Slides: a slide strip, slide layouts, backgrounds for one or all slides, and a full screen Present mode. Unlicense.
P = window.Palette
X = window.PallyPro
PL = window.PL
if not P or not X or not PL:
    return
def fn_id(id):
    return document.getElementById(id)
$ = fn_id
work = $("work")
if not work:
    return
ICO = {"play": "<path d=\"M7 5l12 7-12 7z\" fill=\"currentColor\"/>", "bg": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"3\"/><path d=\"M3 15l5-4 4 3 3-2 6 4\"/>", "add": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2.5\"/><path d=\"M12 9v6M9 12h6\"/>"}
bar = document.createElement("div")
bar.className = "slbar"
def fn_ic(ic, label, id):
    return "<button type=\"button\" id=\"" + id + "\" title=\"" + label + "\"><svg width=\"17\" height=\"17\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" + ICO[ic] + "</svg><span>" + label + "</span></button>"
mk = fn_ic
bar.innerHTML = mk("play", "Present", "slpres") + "<i></i>" + mk("bg", "Background", "slbg") + mk("add", "Add slide", "sladd") + "<em id=\"slcount\"></em>"
work.appendChild(bar)
def clone(o):
    return JSON.parse(JSON.stringify(o))
def lumOf(bg):
    c = bg.c1 if bg and bg.t == "grad" else bg and bg.c
    c = (c or "#ffffff").replace("#", "")
    if c.length == 3:
        c = c.replace(regex(r".", "g"), "$&$&")
    n = parseInt(c, 16) or 0
    return (0.2126 * (n >> 16 & 255) + 0.7152 * (n >> 8 & 255) + 0.0722 * (n & 255)) / 255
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
    def each_p(p):
        p.bg = clone(bg)
        def each_e(e):
            if e.type != "text":
                return
            c = (e.color or "").toLowerCase()
            if INK.indexOf(c) >= 0:
                e.color = "#ffffff" if dark else "#14161f"
            elif DIM.indexOf(c) >= 0:
                e.color = "#c4c4ca" if dark else "#6b7280"
        p.els.forEach(each_e)
    list.forEach(each_p)
    P.drawPage()
    P.commit()
    if P.redrawQuiet:
        P.redrawQuiet()
scopeAll = False
def bgPanel(a):
    p = cur()
    now = p.bg.c if p.bg and p.bg.t == "solid" else "#ffffff"
    def map_c(c, i):
        return "<button type=\"button\" data-i=\"s" + i + "\" style=\"background:" + c + "\" title=\"" + c + "\"></button>"
    def map_g(g, i):
        return "<button type=\"button\" data-i=\"g" + i + "\" style=\"background:" + gradCss(g) + "\"></button>"
    def open_fn_pop(pop):
        def each_b(b):
            def onclick_2():
                scopeAll = b.dataset.s == "all"
                def each_x(x):
                    x.classList.toggle("on", x == b)
                pop.querySelectorAll(".slscope button").forEach(each_x)
            b.onclick = onclick_2
        pop.querySelectorAll(".slscope button").forEach(each_b)
        def each_b_2(b):
            def onclick_3():
                k = b.dataset.i
                applyBg({"t": "solid", "c": SOLID[+k.slice(1)]} if k[0] == "s" else GRAD[+k.slice(1)], scopeAll)
            b.onclick = onclick_3
        pop.querySelectorAll(".slsw button").forEach(each_b_2)
        c = pop.querySelector("#slc")
        def on_input():
            applyBg({"t": "solid", "c": c.value}, scopeAll)
        c.addEventListener("input", on_input)
    X.open(a, "<h5>Slide background</h5><div class=\"pro-seg slscope\"><button type=\"button\" data-s=\"one\" class=\"" + ("" if scopeAll else "on") + "\">This slide</button><button type=\"button\" data-s=\"all\" class=\"" + ("on" if scopeAll else "") + "\">All slides</button></div>" + "<div class=\"slsw\">" + SOLID.map(map_c).join("") + GRAD.map(map_g).join("") + "</div>" + "<label class=\"slcust\">Your own color<input type=\"color\" id=\"slc\" value=\"" + now + "\"></label><p class=\"pro-none\">Pick This slide or All slides first, then a color!</p>", open_fn_pop)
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
    def fn_text(text, x, y, w, size, o, lines):
        e = T(text, x, y, w, size, o)
        e.h = size * (e.lh or 1.2) * (lines or 1) + 10
        return e
    t = fn_text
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
    def map_l(l):
        return "<button type=\"button\" data-l=\"" + l[0] + "\"><i></i>" + l[1] + "</button>"
    def open_fn_pop_2(pop):
        def each_b_3(b):
            def onclick_4():
                addSlide(b.dataset.l)
            b.onclick = onclick_4
        pop.querySelectorAll("[data-l]").forEach(each_b_3)
    X.open(a, "<h5>Add a slide</h5><div class=\"pro-list\">" + LAY.map(map_l).join("") + "</div>", open_fn_pop_2)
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
    ov.querySelector(".plc").textContent = idx + 1 + " / " + d.pages.length
    key = idx + ":" + Math.round(k * dpr * 100) + ":" + p.id
    def fn_img(img):
        cv.width = img.width
        cv.height = img.height
        cv.getContext("2d").drawImage(img, 0, 0)
        cv.classList.remove("in")
        void cv.offsetWidth
        cv.classList.add("in")
    draw = fn_img
    if cache[key]:
        draw(cache[key])
    else:
        def render_page_fn_id(id):
            return P.IMG()[id]
        def then_img(img):
            cache[key] = img
            if ov and idx == i:
                draw(img)
        PL.renderPage(p, k * dpr, render_page_fn_id).then(then_img)
def onKey(e):
    if not ov:
        return
    k = e.key
    e.preventDefault()
    e.stopImmediatePropagation()
    if k == "Escape":
        stop()
    elif k == "ArrowRight" or k == "ArrowDown" or k == " " or k == "PageDown" or k == "Enter":
        if idx >= P.doc().pages.length - 1:
            stop()
        else:
            showSlide(idx + 1)
    elif k == "ArrowLeft" or k == "ArrowUp" or k == "PageUp" or k == "Backspace":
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
    def on_click(e):
        if e.target.closest(".plx"):
            stop()
            return
        if e.clientX < innerWidth / 3:
            showSlide(idx - 1)
        elif idx >= d.pages.length - 1:
            stop()
        else:
            showSlide(idx + 1)
    ov.addEventListener("click", on_click)
    window.addEventListener("keydown", onKey, True)
    window.addEventListener("resize", onResize)
    try:
        if ov.requestFullscreen:
            def on_error():
                pass
            ov.requestFullscreen().catch(on_error)
    except Exception as e:
        pass
    document.addEventListener("fullscreenchange", onFs)
    showSlide(d.cur if from_ == None else from_)
def onResize():
    if ov:
        showSlide(idx)
def onFs():
    if ov and not document.fullscreenElement:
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
def onclick_5():
    start()
$("slpres").onclick = onclick_5
def onclick_6(e):
    bgPanel(e.currentTarget)
$("slbg").onclick = onclick_6
def onclick_7(e):
    addPanel(e.currentTarget)
$("sladd").onclick = onclick_7
def every():
    d = P.doc()
    p = d.pages[d.cur]
    c = $("slcount")
    if c:
        c.textContent = "Slide " + (d.cur + 1) + " of " + d.pages.length if p and p.sl else ""
setInterval(every, 400)
def on_keydown(e):
    if e.key == "F5" and document.body.classList.contains("sl"):
        e.preventDefault()
        start()
document.addEventListener("keydown", on_keydown)
def background_2():
    bgPanel($("slbg"))
def add_2():
    addPanel($("sladd"))
window.PallySlides = {"present": start, "addSlide": addSlide, "background": background_2, "add": add_2}
