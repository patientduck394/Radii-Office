# radix: js wrap
# Pally Warp editor (Unlicense): drag the points of the net on top of a text, picture or shape to bend it. Presets (Arc, Wave, Flag, Bulge...) fill the net for you.
# Double-click a point to put it back. Esc or Done leaves. The math is in warp.js.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not PL)) or (not PL.warpField):
    return
def _cbom37_1(id):
    return document.getElementById(id)
$ = _cbom37_1
NS = "http://www.w3.org/2000/svg"
def pg():
    d = P.doc()
    return d.pages[d.cur]
def scale():
    r = $("page").getBoundingClientRect()
    return r.width / pg().w
def toPage(e):
    r = $("page").getBoundingClientRect()
    k = r.width / pg().w
    return {"x": (e.clientX - r.left) / k, "y": (e.clientY - r.top) / k}
def clamp(v, a, b):
    return Math.max(a, Math.min(b, v))
def frame(e):
    r = ((e.rot or 0) * Math.PI) / 180
    return {"cx": e.x + (e.w / 2), "cy": e.y + (e.h / 2), "c": Math.cos(r), "s": Math.sin(r), "fx": (-1) if e.flipX else 1, "fy": (-1) if e.flipY else 1}
def l2p(F, lx, ly):
    a = lx * F.fx
    b = ly * F.fy
    return [(F.cx + (a * F.c)) - (b * F.s), (F.cy + (a * F.s)) + (b * F.c)]
def p2l(F, px, py):
    dx = px - F.cx
    dy = py - F.cy
    return [((dx * F.c) + (dy * F.s)) * F.fx, (((-dx) * F.s) + (dy * F.c)) * F.fy]
active = False
el = None
layer = None
svg = None
bar = None
drag = None
hover = -1
preset = ""
amt = 0.5
kinds = {"text": 1, "image": 1, "shape": 1}
def ensure(e):
    if (not e.warp) or (not e.warp.p):
        var n = 5
        var p = []
        cfor var i = 0; i < ((n * n) * 2); i += 1:
            p.push(0)
        e.warp = {"n": n, "p": p, "on": True}
    e.warp.on = True
def pointPage(e, i, j):
    w = e.warp
    n = w.n
    k = ((j * n) + i) * 2
    u = (i / (n - 1)) + w.p[k]
    v = (j / (n - 1)) + w.p[k + 1]
    return l2p(frame(e), (u - 0.5) * e.w, (v - 0.5) * e.h)
def draw():
    if (not svg) or (not el):
        if svg:
            svg.innerHTML = ""
        return
    k = scale() or 1
    c = 1 / k
    w = el.warp
    n = w.n
    h = ""
    var i
    var j
    var t
    F = frame(el)
    # the edge of the element as it is now
    def _cbom37_2(q):
        return l2p(F, (q[0] - 0.5) * el.w, (q[1] - 0.5) * el.h)
    corners = [[0, 0], [1, 0], [1, 1], [0, 1]].map(_cbom37_2)
    def _cbom37_3(q):
        return (q[0] + ",") + q[1]
    h += ((((((("<polygon points=\"" + corners.map(_cbom37_3).join(" ")) + "\" fill=\"none\" stroke=\"#ffffff\" stroke-opacity=\".55\" stroke-width=\"") + c) + "\" stroke-dasharray=\"") + (4 * c)) + " ") + (4 * c)) + "\"/>"
    # the net: smooth lines that follow the real surface
    def line(fn):
        d = ""
        cfor t = 0; t <= 40; t += 1:
            var q = fn(t / 40)
            d += ((("L" if t else "M") + q[0]) + " ") + q[1]
        return d
    def at(u, v):
        d = PL.warpField(w, u, v)
        return l2p(F, ((u + d[0]) - 0.5) * el.w, ((v + d[1]) - 0.5) * el.h)
    cfor j = 0; j < n; j += 1:
        var vv = j / (n - 1)
        def _cbom37_4(s):
            return at(s, vv)
        h += ((("<path d=\"" + line(_cbom37_4)) + "\" fill=\"none\" stroke=\"#22d3ee\" stroke-width=\"") + (1.3 * c)) + "\" opacity=\".9\"/>"
    cfor i = 0; i < n; i += 1:
        var uu = i / (n - 1)
        def _cbom37_5(s):
            return at(uu, s)
        h += ((("<path d=\"" + line(_cbom37_5)) + "\" fill=\"none\" stroke=\"#22d3ee\" stroke-width=\"") + (1.3 * c)) + "\" opacity=\".9\"/>"
    cfor j = 0; j < n; j += 1:
        cfor i = 0; i < n; i += 1:
            var pp = pointPage(el, i, j)
            var idx = (j * n) + i
            var on = drag and (drag.i == idx)
            var near = hover == idx
            var r = (7 if (on or near) else 5.5) * c
            var moved = (Math.abs(w.p[idx * 2]) + Math.abs(w.p[(idx * 2) + 1])) > 1e-4
            h += ((((((((((((((((((("<rect x=\"" + (pp[0] - r)) + "\" y=\"") + (pp[1] - r)) + "\" width=\"") + (r * 2)) + "\" height=\"") + (r * 2)) + "\" rx=\"") + (1.5 * c)) + "\" fill=\"") + ("#ff8a1f" if on else ("#ffd9b3" if moved else "#ffffff"))) + "\" stroke=\"#0b1220\" stroke-width=\"") + (1.4 * c)) + "\" transform=\"rotate(") + (el.rot or 0)) + " ") + pp[0]) + " ") + pp[1]) + ")\"/>"
    svg.innerHTML = h
def hit(pos):
    k = scale() or 1
    tol = 11 / k
    w = el.warp
    n = w.n
    best = -1
    bd = tol
    cfor var j = 0; j < n; j += 1:
        cfor var i = 0; i < n; i += 1:
            var pp = pointPage(el, i, j)
            var d = Math.hypot(pp[0] - pos.x, pp[1] - pos.y)
            if d <= bd:
                bd = d
                best = (j * n) + i
    return best
def elementAt(pos):
    els = pg().els.slice().reverse()
    cfor var i = 0; i < els.length; i += 1:
        var e = els[i]
        if (e.hidden or e.locked) or (not kinds[e.type]):
            continue
        var F = frame(e)
        var q = p2l(F, pos.x, pos.y)
        if (Math.abs(q[0]) <= ((e.w / 2) + 3)) and (Math.abs(q[1]) <= ((e.h / 2) + 3)):
            return e
    return None
def flush(commit):
    P.drawPage()
    draw()
    if commit:
        P.commit()
        P.select([el.id])
    syncBar()
def down(e):
    if e.button != 0:
        return
    e.preventDefault()
    pos = toPage(e)
    i = hit(pos) if el else (-1)
    if i >= 0:
        layer.setPointerCapture(e.pointerId)
        drag = {"i": i, "moved": False}
        draw()
        return
    o = elementAt(pos)
    if o:
        select(o)
def move(e):
    pos = toPage(e)
    if not el:
        return
    if not drag:
        var h = hit(pos)
        if h != hover:
            hover = h
            draw()
            layer.style.cursor = "grab" if (h >= 0) else "default"
        return
    drag.moved = True
    F = frame(el)
    q = p2l(F, pos.x, pos.y)
    w = el.warp
    n = w.n
    i = drag.i % n
    j = Math.floor(drag.i / n)
    u = (q[0] + (el.w / 2)) / el.w
    v = (q[1] + (el.h / 2)) / el.h
    dx = u - (i / (n - 1))
    dy = v - (j / (n - 1))
    if e.shiftKey:
        if Math.abs(dx) > Math.abs(dy):
            dy = 0
        else:
            dx = 0
    w.p[drag.i * 2] = Math.round(clamp(dx, -3, 3) * 10000) / 10000
    w.p[(drag.i * 2) + 1] = Math.round(clamp(dy, -3, 3) * 10000) / 10000
    preset = ""
    flush(False)
def up(e):
    m = drag and drag.moved
    drag = None
    try:
        layer.releasePointerCapture(e.pointerId)
    except Exception as x:
        pass
    if m:
        flush(True)
    else:
        draw()
def dbl(e):
    i = hit(toPage(e)) if el else (-1)
    if i >= 0:
        el.warp.p[i * 2] = 0
        el.warp.p[(i * 2) + 1] = 0
        preset = ""
        flush(True)
def setPreset(kind):
    preset = kind
    if not kind:
        return
    n = el.warp.n
    el.warp.p = PL.warpPreset(kind, amt, n, el.w / Math.max(1, el.h))
    el.warp.on = True
    flush(True)
def syncBar():
    if not bar:
        return
    sel = bar.querySelector("[data-a=pre]")
    r = bar.querySelector("[data-a=amt]")
    g = bar.querySelector("[data-a=grid]")
    who = bar.querySelector("em")
    sel.value = preset
    r.disabled = not preset
    r.value = Math.round(amt * 100)
    if el:
        g.value = String(el.warp.n)
    who.textContent = ("Text" if (el.type == "text") else ("Picture" if (el.type == "image") else "Shape")) if el else "Click something to warp it"
    bar.classList.toggle("has", not (not el))
def select(o):
    el = o
    ensure(o)
    P.select([o.id])
    preset = ""
    hover = -1
    syncBar()
    draw()
def start(target):
    def _cbom37_6(e):
        return (ids.indexOf(e.id) >= 0) and kinds[e.type]
    ids = P.sel()
    cand = target or pg().els.filter(_cbom37_6)[0]
    if active:
        if cand:
            select(cand)
        return
    active = True
    el = None
    drag = None
    hover = -1
    preset = ""
    page = $("page")
    layer = document.createElement("div")
    layer.className = "pen-layer"
    layer.style.cursor = "default"
    svg = document.createElementNS(NS, "svg")
    svg.setAttribute("class", "pen-svg")
    svg.setAttribute("viewBox", (("0 0 " + pg().w) + " ") + pg().h)
    svg.setAttribute("preserveAspectRatio", "none")
    layer.appendChild(svg)
    page.appendChild(layer)
    document.body.classList.add("pen-on", "wp-on")
    layer.addEventListener("pointerdown", down)
    layer.addEventListener("pointermove", move)
    layer.addEventListener("pointerup", up)
    layer.addEventListener("pointercancel", up)
    layer.addEventListener("dblclick", dbl)
    bar = document.createElement("div")
    bar.className = "nebar wpbar"
    def _cbom37_7(w):
        return ((("<option value=\"" + w[0]) + "\">") + w[1]) + "</option>"
    bar.innerHTML = ("<b>Warp</b><em></em><i></i><select data-a=\"pre\" title=\"A ready-made bend\"><option value=\"\">Custom</option>" + PL.WARPS.map(_cbom37_7).join("")) + "</select><label class=\"wpl\" title=\"How strong the bend is\">Amount <input type=\"range\" data-a=\"amt\" min=\"-100\" max=\"100\" step=\"1\" value=\"50\"></label><label class=\"wpl\" title=\"How many points the net has\">Points <select data-a=\"grid\"><option value=\"3\">3 x 3</option><option value=\"5\">5 x 5</option><option value=\"7\">7 x 7</option></select></label><i></i><button type=\"button\" data-a=\"reset\">Reset</button><button type=\"button\" class=\"pri\" data-a=\"done\">Done</button>"
    $("work").appendChild(bar)
    def _cbom37_8(ev):
        if not el:
            return
        if not ev.target.value:
            preset = ""
            return
        setPreset(ev.target.value)
    bar.querySelector("[data-a=pre]").onchange = _cbom37_8
    def _cbom37_9(ev):
        amt = (+ev.target.value) / 100
        if el and preset:
            el.warp.p = PL.warpPreset(preset, amt, el.warp.n, el.w / Math.max(1, el.h))
            flush(False)
    bar.querySelector("[data-a=amt]").oninput = _cbom37_9
    def _cbom37_10():
        if el and preset:
            flush(True)
    bar.querySelector("[data-a=amt]").onchange = _cbom37_10
    def _cbom37_11(ev):
        if not el:
            return
        el.warp = PL.warpResample(el.warp, +ev.target.value)
        flush(True)
    bar.querySelector("[data-a=grid]").onchange = _cbom37_11
    def _cbom37_12():
        if not el:
            return
        def _cbom37_13():
            return 0
        el.warp.p = el.warp.p.map(_cbom37_13)
        preset = ""
        flush(True)
    bar.querySelector("[data-a=reset]").onclick = _cbom37_12
    bar.querySelector("[data-a=done]").onclick = stop
    if cand:
        select(cand)
    else:
        syncBar()
        (X and X.toast) and X.toast("Warp! Click a text, picture or shape to bend it!")
def cleanup(e):
    if (e and e.warp) and (not PL.warpOn(e)):
        del e.warp
def stop():
    if not active:
        return
    active = False
    cleanup(el)
    if layer:
        layer.remove()
    if bar:
        bar.remove()
    layer = svg = bar = None
    document.body.classList.remove("pen-on", "wp-on")
    was = el
    el = None
    drag = None
    if was:
        P.drawPage()
        P.commit()
        P.select([was.id])
def _cbom37_14(e):
    if not active:
        return
    t = e.target
    if t and (regex("^(INPUT|TEXTAREA)$", "").test(t.tagName) or t.isContentEditable):
        return
    if (e.ctrlKey or e.metaKey) and regex("^[zy]$", "i").test(e.key):
        def _cbom37_15():
            if not el:
                return
            def _cbom37_16(o):
                return o.id == el.id
            f = pg().els.filter(_cbom37_16)[0]
            if not f:
                stop()
                return
            el = f
            ensure(el)
            syncBar()
            draw()
        setTimeout(_cbom37_15, 50)
        return
    if (e.key == "Escape") or (e.key == "Enter"):
        e.preventDefault()
        e.stopImmediatePropagation()
        stop()
window.addEventListener("keydown", _cbom37_14, True)
def _cbom37_17():
    return active
def _cbom37_18(e):
    del e.warp
window.PallyWarp = {"start": start, "stop": stop, "isOn": _cbom37_17, "remove": _cbom37_18}
