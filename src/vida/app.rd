# radix: js wrap
# Vida, part 3: the editor. Media bin, preview with on-canvas handles, transport, timeline, inspector with keyframes, export and files.
js("'use strict'")
V = window.Vida
clamp = V.clamp
esc = V.esc
$ = lambda id: document.getElementById(id)
@arrow
def _cbs9ca_1(t, c, h):
    e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
el = _cbs9ca_1
@arrow
def _cbs9ca_2(t):
    t = Math.max(0, t)
    m = Math.floor(t / 60)
    s = Math.floor(t % 60)
    cs = Math.floor((t * 100) % 100)
    return (((String(m).padStart(2, "0") + ":") + String(s).padStart(2, "0")) + ".") + String(cs).padStart(2, "0")
fmt = _cbs9ca_2
r2 = lambda v: Math.round(v * 100) / 100
toastT = 0
@arrow
def _cbs9ca_3(m):
    t = $("toast")
    t.textContent = m
    t.classList.add("on")
    clearTimeout(toastT)
    toastT = setTimeout(lambda: t.classList.remove("on"), 2400)
toast = _cbs9ca_3
@arrow
def _cbs9ca_4(e):
    e.innerHTML = V.icon(e.dataset.i)
document.querySelectorAll("[data-i]").forEach(_cbs9ca_4)
# ---------- state ----------
sel = None
T = 0
playing = False
loop = False
lastNow = 0
pps = 80
snapOn = True
autoKey = False
vzoom = None
panX = 0
panY = 0
handOn = False
exporting = False
ltab = "media"
ROWH = 46
P = lambda: V.proj
selClip = lambda: V.clipOf(sel) if sel else None
cv = $("cv")
cx = cv.getContext("2d")
# ---------- redraw plumbing ----------
rf = 0
@arrow
def _cbs9ca_5():
    if rf:
        return
    @arrow
    def _cbs9ca_6():
        rf = 0
        renderNow()
    rf = requestAnimationFrame(_cbs9ca_6)
requestRender = _cbs9ca_5
if window.KDText:
    KDText.onReady(lambda: requestRender())
# a Keydown text picture finished: show it
if window.RadiiFonts:
    @arrow
    def _cbs9ca_7():
        try:
            renderNow()
            if (typeof(renderInspector)) == "function":
                renderInspector()
        except Exception as e:
            pass
    RadiiFonts.onChange(_cbs9ca_7)
def renderNow():
    V.drawFrame(cx, T)
    drawOverlay()
    updateTime()
V.onSeeked = requestRender
snapTm = 0
@arrow
def _cbs9ca_8():
    V.autosave()
    clearTimeout(snapTm)
    snapTm = setTimeout(lambda: V.snap(), 350)
commitSoon = _cbs9ca_8
@arrow
def _cbs9ca_9():
    V.autosave()
    V.snap()
commit = _cbs9ca_9
@arrow
def _cbs9ca_10():
    $("undo").disabled = V.histI <= 0
    $("redo").disabled = V.histI >= (V.hist.length - 1)
V.onHist = _cbs9ca_10
@arrow
def _cbs9ca_11():
    if sel and (not selClip()):
        sel = None
    V.prefetchSound()
    sizeStage()
    buildKfPick()
    buildTimeline()
    renderInspector()
    renderLeft()
    renderNow()
    V.autosave()
V.onChange = _cbs9ca_11
# ---------- the stage ----------
isFull = lambda: ((document.fullscreenElement == $("viewport")) or (document.webkitFullscreenElement == $("viewport"))) or $("viewport").classList.contains("pfs")
def stageScale():
    vp = $("viewport")
    if isFull():
        return Math.max(0.05, Math.min(vp.clientWidth / P().w, vp.clientHeight / P().h))
    fit = Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h)
    return Math.max(0.05, fit if (vzoom == None) else (fit * vzoom))
def sizeStage():
    p = P()
    if (cv.width != p.w) or (cv.height != p.h):
        cv.width = p.w
        cv.height = p.h
    s = stageScale()
    w = $("stagewrap")
    w.style.width = Math.round(p.w * s) + "px"
    w.style.height = Math.round(p.h * s) + "px"
    $("vzoom").textContent = "Fit" if (vzoom == None) else (Math.round(s * 100) + "%")
    w.style.transform = "translate(-50%,-50%)" if isFull() else (((("translate(-50%,-50%) translate(" + Math.round(panX)) + "px,") + Math.round(panY)) + "px)")
@arrow
def _cbs9ca_12():
    sizeStage()
    drawOverlay()
new ResizeObserver(_cbs9ca_12).observe($("viewport"))
# ---------- the camera: move around, zoom to the cursor, jump to a spot (this changes what you see, never the video) ----------
ZMIN = 0.05
ZMAX = 16
@arrow
def _cbs9ca_13():
    vp = $("viewport")
    return Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h)
fitScale = _cbs9ca_13
def applyView():
    sizeStage()
    drawOverlay()
    readout()
# zoom to a new level, keeping the spot under (mx, my) (measured from the middle of the preview area) where it is
def zoomTo(z, mx, my):
    fit = fitScale()
    old = 1 if (vzoom == None) else vzoom
    nz = clamp(z, ZMIN, ZMAX)
    k = nz / old
    panX = mx - ((mx - panX) * k)
    panY = my - ((my - panY) * k)
    vzoom = nz
    if ((Math.abs(nz - 1) < 1e-6) and (Math.abs(panX) < 1)) and (Math.abs(panY) < 1):
        vzoom = None
    applyView()
@arrow
def _cbs9ca_14(f, ev):
    vp = $("viewport").getBoundingClientRect()
    zoomTo((1 if (vzoom == None) else vzoom) * f, ((ev.clientX - vp.left) - (vp.width / 2)) if ev else 0, ((ev.clientY - vp.top) - (vp.height / 2)) if ev else 0)
zoomBy = _cbs9ca_14
@arrow
def _cbs9ca_15():
    vzoom = None
    panX = panY = 0
    applyView()
viewFit = _cbs9ca_15
@arrow
def _cbs9ca_16():
    vzoom = 1 / fitScale()
    panX = panY = 0
    applyView()
viewActual = _cbs9ca_16
# one video pixel per screen pixel
@arrow
def _cbs9ca_17():
    panX = panY = 0
    applyView()
viewCenter = _cbs9ca_17
# jump straight to a spot, in video pixels from the top left corner (the middle of the picture is width/2, height/2)
def goTo(x, y, z):
    if z:
        vzoom = clamp(z, ZMIN, ZMAX)
    s = stageScale()
    panX = (-(x - (P().w / 2))) * s
    panY = (-(y - (P().h / 2))) * s
    applyView()
@arrow
def _cbs9ca_18():
    c = selClip()
    if not c:
        toast("Pick a clip first!")
        return
    b = boxOf(c)
    fit = fitScale()
    vp = $("viewport")
    need = Math.min((vp.clientWidth * 0.8) / Math.max(40, b.w * kx(b)), (vp.clientHeight * 0.8) / Math.max(40, b.h * ky(b)))
    goTo(b.x, b.y, clamp(need / fit, ZMIN, ZMAX))
viewToSel = _cbs9ca_18
$("vzoomin").onclick = lambda: zoomBy(1.25)
$("vzoomout").onclick = lambda: zoomBy(1 / 1.25)
$("vzoom").onclick = viewFit
# the hand, zoom to the picked clip and actual size still work with the H, F and 1 keys
def setHand(on):
    handOn = on
    hb = $("vhand")
    if hb:
        hb.classList.toggle("on", on)
    $("viewport").classList.toggle("handing", on)
# wheel or two finger swipe moves around; Ctrl (or a pinch) zooms to the cursor; Shift swaps the swipe direction
@arrow
def _cbs9ca_19(e):
    if e.target.closest and e.target.closest("input,select,textarea"):
        return
    e.preventDefault()
    if e.ctrlKey or e.metaKey:
        zoomBy(Math.exp((-e.deltaY) * (0.05 if e.deltaMode else 0.0025)), e)
        return
    k = 16 if (e.deltaMode == 1) else 1
    dx = e.deltaX * k
    dy = e.deltaY * k
    if e.shiftKey and (not dx):
        dx = dy
        dy = 0
    panX -= dx
    panY -= dy
    applyView()
$("viewport").addEventListener("wheel", _cbs9ca_19, {"passive": False})
# drag to move: the Hand tool, the middle mouse button, or any drag on the empty area around the picture
@arrow
def _cbs9ca_20(e):
    if exporting or tool:
        return
    empty = e.target == $("viewport")
    mid = e.button == 1
    if not (mid or ((e.button == 0) and (handOn or empty))):
        return
    e.preventDefault()
    e.stopImmediatePropagation()
    x0 = e.clientX
    y0 = e.clientY
    p0 = [panX, panY]
    vp = $("viewport")
    vp.classList.add("panning")
    try:
        vp.setPointerCapture(e.pointerId)
    except Exception as er:
        # fine
        pass
    @arrow
    def _cbs9ca_21(ev):
        panX = (p0[0] + ev.clientX) - x0
        panY = (p0[1] + ev.clientY) - y0
        applyView()
    mv = _cbs9ca_21
    @arrow
    def _cbs9ca_22():
        vp.classList.remove("panning")
        vp.removeEventListener("pointermove", mv)
        vp.removeEventListener("pointerup", up)
        vp.removeEventListener("pointercancel", up)
    up = _cbs9ca_22
    vp.addEventListener("pointermove", mv)
    vp.addEventListener("pointerup", up)
    vp.addEventListener("pointercancel", up)
$("viewport").addEventListener("pointerdown", _cbs9ca_20, True)
@arrow
def _cbs9ca_23(e):
    if e.target == $("viewport"):
        viewFit()
$("viewport").addEventListener("dblclick", _cbs9ca_23)
# where the pointer is, in video pixels (so far away spots can be read off exactly)
def readout(ev):
    r = cv.getBoundingClientRect()
    if ev:
        const s = r.width / P().w
        $("vpos").textContent = ((Math.round((ev.clientX - r.left) / s) + ", ") + Math.round((ev.clientY - r.top) / s)) + " px"
    elif not $("vpos").textContent:
        $("vpos").textContent = "0, 0 px"
$("viewport").addEventListener("pointermove", readout)
$("vpos").title = "Where the pointer is on the video, in pixels. Click to jump somewhere!"
@arrow
def _cbs9ca_24():
    v = prompt("Jump to a spot: x, y and optionally a zoom in percent (like 1200, 300, 200)", (Math.round(P().w / 2) + ", ") + Math.round(P().h / 2))
    if not v:
        return
    const n = v.split(regex("[ ,]+", "")).map(Number).filter(lambda q: Number.isFinite(q))
    if n.length < 2:
        toast("Type two numbers, like 1200, 300!")
        return
    goTo(n[0], n[1], (((n[2] / 100) / fitScale()) * 1) if n[2] else 0)
$("vpos").onclick = _cbs9ca_24
# ---------- on-canvas selection: move, scale and rotate with handles ----------
kx = lambda b: b.sc * (1 if (b.sx == None) else b.sx)
ky = lambda b: b.sc * (1 if (b.sy == None) else b.sy)
# how much the box is stretched across and down
def boxOf(c):
    b = c._b
    if ((not b) or (T < c.start)) or (T >= (c.start + c.dur)):
        return None
    return b
def drawOverlay():
    ov = $("ov")
    ov.textContent = ""
    if isFull():
        return
    ov.style.cursor = "crosshair" if tool else ""
    if tool:
        paintTool(ov)
        return
    c = selClip()
    if (not c) or exporting:
        return
    b = boxOf(c)
    if not b:
        return
    if V.cropEdit == c.id:
        drawCropOverlay(ov, c, b)
        return
    s = stageScale()
    w = (b.w * kx(b)) * s
    h = (b.h * ky(b)) * s
    d = el("div", "selbox")
    d.style.cssText = ((((((((("left:" + ((b.x * s) - (w / 2))) + "px;top:") + ((b.y * s) - (h / 2))) + "px;width:") + w) + "px;height:") + h) + "px;transform:rotate(") + b.rot) + "deg)"
    js(r"""[['nw', 0, 0], ['ne', 1, 0], ['sw', 0, 1], ['se', 1, 1], ['n', 0.5, 0], ['s', 0.5, 1], ['w', 0, 0.5], ['e', 1, 0.5]].forEach(([k, px, py]) => { const hd = el('i', 'hd ' + k); hd.dataset.h = k; hd.style.cssText = 'left:' + px * 100 + '%;top:' + py * 100 + '%'; d.appendChild(hd); });""")
    rl = el("i", "rotline")
    rl.style.cssText = "left:calc(50% - 1px);top:-26px;height:26px"
    d.appendChild(rl)
    rh = el("i", "hd rot")
    rh.dataset.h = "rot"
    rh.style.cssText = "left:50%;top:-26px"
    d.appendChild(rh)
    d.style.pointerEvents = "none"
    ov.appendChild(d)
# where the whole (uncropped) picture sits on the canvas: its middle, its size and its turn
def fullBoxOf(c, b):
    cp = V.cropOf(c) or {"l": 0, "t": 0, "r": 0, "b": 0}
    fw = b.w / ((1 - cp.l) - cp.r)
    fh = b.h / ((1 - cp.t) - cp.b)
    a = (b.rot * Math.PI) / 180
    ox = (((cp.l - cp.r) / 2) * fw) * kx(b)
    oy = (((cp.t - cp.b) / 2) * fh) * ky(b)
    return {"x": b.x - ((ox * Math.cos(a)) - (oy * Math.sin(a))), "y": b.y - ((ox * Math.sin(a)) + (oy * Math.cos(a))), "w": fw, "h": fh, "rot": b.rot, "kx": kx(b), "ky": ky(b)}
def drawCropOverlay(ov, c, b):
    s = stageScale()
    F = fullBoxOf(c, b)
    cp = V.cropOf(c) or {"l": 0, "t": 0, "r": 0, "b": 0}
    w = (F.w * F.kx) * s
    h = (F.h * F.ky) * s
    d = el("div", "selbox cropfull")
    d.style.cssText = ((((((((("left:" + ((F.x * s) - (w / 2))) + "px;top:") + ((F.y * s) - (h / 2))) + "px;width:") + w) + "px;height:") + h) + "px;transform:rotate(") + F.rot) + "deg)"
    k = el("div", "croprect")
    k.style.cssText = ((((((("left:" + (cp.l * 100)) + "%;top:") + (cp.t * 100)) + "%;right:") + (cp.r * 100)) + "%;bottom:") + (cp.b * 100)) + "%"
    d.appendChild(k)
    js(r"""[['nw', 0, 0], ['ne', 1, 0], ['sw', 0, 1], ['se', 1, 1], ['n', 0.5, 0], ['s', 0.5, 1], ['w', 0, 0.5], ['e', 1, 0.5]].forEach(([n, px, py]) => { const hd = el('i', 'hd ' + n + ' crophd'); hd.dataset.h = 'c:' + n; hd.style.cssText = 'left:' + px * 100 + '%;top:' + py * 100 + '%'; k.appendChild(hd); });""")
    d.style.pointerEvents = "none"
    ov.appendChild(d)
def hitClip(px, py):
    # px, py in canvas pixels; the top-most clip under the point
    p = P()
    cfor let ti = 0; ti < p.tracks.length; ti += 1:
        if p.tracks[ti].hidden or p.tracks[ti].locked:
            continue
        const list = p.clips.filter(lambda c: ((((c.track == ti) and (c.type != "audio")) and (T >= c.start)) and (T < (c.start + c.dur))) and c._b)
        cfor let i = list.length - 1; i >= 0; i -= 1:
            const c = list[i]
            const b = c._b
            const a = ((-b.rot) * Math.PI) / 180
            const dx = px - b.x
            const dy = py - b.y
            const lx = ((dx * Math.cos(a)) - (dy * Math.sin(a))) / Math.max(1e-3, kx(b))
            const ly = ((dx * Math.sin(a)) + (dy * Math.cos(a))) / Math.max(1e-3, ky(b))
            if (Math.abs(lx) <= (b.w / 2)) and (Math.abs(ly) <= (b.h / 2)):
                return c
    return None
drag = None
# dragging a side handle stretches the clip one way only (Scale X or Scale Y)
def stretchDrag(c, b, h, px, py):
    axis = "x" if ((h == "w") or (h == "e")) else "y"
    a = (b.rot * Math.PI) / 180
    ux = Math.cos(a) if (axis == "x") else (-Math.sin(a))
    uy = Math.sin(a) if (axis == "x") else Math.cos(a)
    return {"kind": "sxy", "c": c, "axis": axis, "d0": Math.abs(((px - b.x) * ux) + ((py - b.y) * uy)), "s0": V.valueAt(c, "sx" if (axis == "x") else "sy", T - c.start)}
# a new speed stretches or shrinks the clip so it shows the same piece of film. At 0 (a frozen frame) there is no such length, so it goes back to the length at normal speed
def setSpeed(c, v):
    if v == c.speed:
        return
    if c.speed > 0:
        c.film = c.dur * c.speed
    film = c.film or c.dur
    c.dur = (film / v) if (v > 0) else film
    c.speed = v
def setProp(c, prop, v):
    tl = clamp(T - c.start, 0, c.dur)
    if autoKey or V.kfList(c, prop).length:
        V.setKey(c, prop, tl, v)
    elif prop == "speed":
        setSpeed(c, v)
    elif prop.startsWith("fx_"):
        c.fx[prop.slice(3)] = v
    elif prop == "hp":
        c.hp = 0 if (v <= V.FILTER_MIN) else v
    elif prop == "lp":
        c.lp = 0 if (v >= V.FILTER_MAX) else v
    elif (prop == "vol") or (prop == "round"):
        c[prop] = v
    elif ((prop == "w") or (prop == "h")) and c.shape:
        c.shape[prop] = Math.max(2, v)
    else:
        c.p[prop] = v
# ---------- full screen: just the picture on black, with a small bar that hides itself ----------
fsHide = 0
@arrow
def _cbs9ca_25():
    b = $("fsbar")
    b.classList.add("show")
    $("viewport").style.cursor = ""
    clearTimeout(fsHide)
    @arrow
    def _cbs9ca_26():
        if playing:
            b.classList.remove("show")
            $("viewport").style.cursor = "none"
    fsHide = setTimeout(_cbs9ca_26, 2500)
fsShow = _cbs9ca_25
def toggleFull():
    vp = $("viewport")
    if vp.classList.contains("pfs"):
        vp.classList.remove("pfs")
        onFull()
        return
    if (document.fullscreenElement == vp) or (document.webkitFullscreenElement == vp):
        (document.exitFullscreen or document.webkitExitFullscreen).call(document)
        return
    if V.cropEdit:
        V.cropEdit = None
        renderInspector()
    # when the browser does not allow real full screen (for example inside another page), the preview fills the window instead
    @arrow
    def _cbs9ca_27():
        vp.classList.add("pfs")
        onFull()
    fallback = _cbs9ca_27
    rq = vp.requestFullscreen or vp.webkitRequestFullscreen
    if not rq:
        fallback()
        return
    try:
        const r = rq.call(vp)
        if r and r.catch:
            r.catch(fallback)
    except Exception as e:
        fallback()
@arrow
def _cbs9ca_28(e):
    if (e.key == "Escape") and $("viewport").classList.contains("pfs"):
        e.stopPropagation()
        toggleFull()
document.addEventListener("keydown", _cbs9ca_28, True)
@arrow
def _cbs9ca_29():
    f = isFull()
    document.body.classList.toggle("fs", f)
    if f:
        fsShow()
        fsTick()
    else:
        clearTimeout(fsHide)
        $("viewport").style.cursor = ""
        $("fsbar").classList.remove("show")
    sizeStage()
    drawOverlay()
    renderNow()
onFull = _cbs9ca_29
document.addEventListener("fullscreenchange", onFull)
document.addEventListener("webkitfullscreenchange", onFull)
def fsTick():
    if not isFull():
        return
    end = Math.max(V.endTime(), 0.01)
    sk = $("fsseek")
    if document.activeElement != sk:
        sk.max = end
        sk.value = Math.min(T, end)
    $("fstime").textContent = fmt(T)
    $("fstotal").textContent = fmt(end)
    $("fsplay").innerHTML = V.icon("pause" if playing else "play")
    requestAnimationFrame(fsTick)
$("vfull").onclick = toggleFull
$("fsexit").innerHTML = V.icon("fsexit")
$("fsexit").onclick = toggleFull
@arrow
def _cbs9ca_30(e):
    e.stopPropagation()
    pause() if playing else play()
    fsShow()
$("fsplay").onclick = _cbs9ca_30
@arrow
def _cbs9ca_31():
    seek(parseFloat($("fsseek").value))
    fsShow()
$("fsseek").addEventListener("input", _cbs9ca_31)
@arrow
def _cbs9ca_32():
    if isFull():
        fsShow()
$("viewport").addEventListener("mousemove", _cbs9ca_32)
@arrow
def _cbs9ca_33(e):
    if not isFull():
        return
    e.stopImmediatePropagation()
    e.preventDefault()
    pause() if playing else play()
    fsShow()
$("ov").addEventListener("pointerdown", _cbs9ca_33, True)
@arrow
def _cbs9ca_34(e):
    if (e.shiftKey and ((e.key == "F") or (e.key == "f"))) and (not regex("INPUT|TEXTAREA|SELECT", "").test((e.target or {}).tagName or "")):
        e.preventDefault()
        toggleFull()
document.addEventListener("keydown", _cbs9ca_34)
@arrow
def _cbs9ca_35(e):
    if (e.button != 0) or exporting:
        return
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    px = (e.clientX - r.left) / s
    py = (e.clientY - r.top) / s
    h = e.target.dataset and e.target.dataset.h
    c = selClip()
    if ((h and h.startsWith("c:")) and c) and c._b:
        $("ov").setPointerCapture(e.pointerId)
        drag = {"kind": "crop", "c": c, "edge": h.slice(2), "F": fullBoxOf(c, c._b), "k0": Object.assign({"l": 0, "t": 0, "r": 0, "b": 0}, c.crop)}
        return
    if (h and c) and c._b:
        const b = c._b
        $("ov").setPointerCapture(e.pointerId)
        if h == "rot":
            drag = {"kind": "rot", "c": c, "a0": Math.atan2(py - b.y, px - b.x), "r0": V.valueAt(c, "rot", T - c.start)}
        elif h.length == 1:
            drag = stretchDrag(c, b, h, px, py)
        else:
            drag = {"kind": "sc", "c": c, "d0": Math.hypot(px - b.x, py - b.y), "s0": V.valueAt(c, "sc", T - c.start)}
        return
    # the little handle boxes have no pointer events of their own; test them by position
    if (c and c._b) and (V.cropEdit != c.id):
        @arrow
        def _cbs9ca_36(lx, ly):
            X = (b.x + (lx * Math.cos(a))) - (ly * Math.sin(a))
            Y = (b.y + (lx * Math.sin(a))) + (ly * Math.cos(a))
            return Math.hypot(px - X, py - Y) < (14 / s)
        const b = c._b
        const a = (b.rot * Math.PI) / 180
        const hw = (b.w * kx(b)) / 2
        const hh = (b.h * ky(b)) / 2
        const near = _cbs9ca_36
        if near(0, (-hh) - (26 / s)):
            $("ov").setPointerCapture(e.pointerId)
            drag = {"kind": "rot", "c": c, "a0": Math.atan2(py - b.y, px - b.x), "r0": V.valueAt(c, "rot", T - c.start)}
            return
        for k, lx, ly in [["w", -hw, 0], ["e", hw, 0], ["n", 0, -hh], ["s", 0, hh]]:
            if near(lx, ly):
                $("ov").setPointerCapture(e.pointerId)
                drag = stretchDrag(c, b, k, px, py)
                return
        if ((near(-hw, -hh) or near(hw, -hh)) or near(-hw, hh)) or near(hw, hh):
            $("ov").setPointerCapture(e.pointerId)
            drag = {"kind": "sc", "c": c, "d0": Math.hypot(px - b.x, py - b.y), "s0": V.valueAt(c, "sc", T - c.start)}
            return
    hit = hitClip(px, py)
    if not hit:
        select(None)
        return
    if hit.id != sel:
        select(hit.id)
    $("ov").setPointerCapture(e.pointerId)
    drag = {"kind": "move", "c": hit, "x0": V.valueAt(hit, "x", T - hit.start), "y0": V.valueAt(hit, "y", T - hit.start), "px": px, "py": py, "moved": False}
$("ov").addEventListener("pointerdown", _cbs9ca_35)
@arrow
def _cbs9ca_37(e):
    if not drag:
        return
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    px = (e.clientX - r.left) / s
    py = (e.clientY - r.top) / s
    c = drag.c
    if drag.kind == "move":
        let nx = (drag.x0 + px) - drag.px
        let ny = (drag.y0 + py) - drag.py
        const tol = 8 / s
        if Math.abs(nx - (P().w / 2)) < tol:
            nx = P().w / 2
        if Math.abs(ny - (P().h / 2)) < tol:
            ny = P().h / 2
        setProp(c, "x", Math.round(nx))
        setProp(c, "y", Math.round(ny))
        drag.moved = True
    elif drag.kind == "crop":
        js(r"""const F = drag.F, a = -F.rot * Math.PI / 180, dx = px - F.x, dy = py - F.y, lx = (dx * Math.cos(a) - dy * Math.sin(a)) / F.kx / F.w + 0.5, ly = (dx * Math.sin(a) + dy * Math.cos(a)) / F.ky / F.h + 0.5, k = c.crop || (c.crop = { l: 0, t: 0, r: 0, b: 0 }), ed = drag.edge, g = 0.05;""")
        declare F, a, dx, dy, lx, ly, k, ed, g
        if ed.includes("w"):
            k.l = clamp(lx, 0, (1 - k.r) - g)
        if ed.includes("e"):
            k.r = clamp(1 - lx, 0, (1 - k.l) - g)
        if ed.includes("n"):
            k.t = clamp(ly, 0, (1 - k.b) - g)
        if ed.includes("s"):
            k.b = clamp(1 - ly, 0, (1 - k.t) - g)
        if e.shiftKey and (ed.length == 2):
            # keep the shape it had
            pass
        renderNow()
        drawOverlay()
        return
    elif drag.kind == "sxy":
        const b = c._b
        const a = (b.rot * Math.PI) / 180
        const ux = Math.cos(a) if (drag.axis == "x") else (-Math.sin(a))
        const uy = Math.sin(a) if (drag.axis == "x") else Math.cos(a)
        const now = Math.abs(((px - b.x) * ux) + ((py - b.y) * uy))
        setProp(c, "sx" if (drag.axis == "x") else "sy", r2(clamp((drag.s0 * now) / Math.max(1, drag.d0), 0.02, 40)))
    elif drag.kind == "sc":
        const b = c._b
        setProp(c, "sc", r2(clamp((drag.s0 * Math.hypot(px - b.x, py - b.y)) / Math.max(1, drag.d0), 0.02, 40)))
    else:
        const b = c._b
        let rot = drag.r0 + (((Math.atan2(py - b.y, px - b.x) - drag.a0) * 180) / Math.PI)
        if e.shiftKey:
            rot = Math.round(rot / 15) * 15
        setProp(c, "rot", Math.round(rot))
    renderNow()
    refreshInspectorValues()
$("ov").addEventListener("pointermove", _cbs9ca_37)
@arrow
def _cbs9ca_38():
    if not drag:
        return
    drag = None
    commit()
    buildTimeline()
    renderInspector()
endDrag = _cbs9ca_38
$("ov").addEventListener("pointerup", endDrag)
$("ov").addEventListener("pointercancel", endDrag)
# ---------- effects: add them from the FX tab, shape them in the Inspector ----------
def addFx(type):
    c = selClip()
    if (not c) or (c.type == "audio"):
        toast("Select a picture, video, text or shape clip first")
        return
    f = V.fxNew(type, c)
    c.fxs = c.fxs or []
    c.fxs.push(f)
    commit()
    renderInspector()
    renderNow()
    toast(V.FX[type].name + " added")
    s = document.getElementById("fxsec")
    if s:
        s.scrollIntoView({"block": "nearest", "behavior": "smooth"})
    if type == "cutout":
        startTrace(c, f)
def fxSection(c):
    s = sec("Effects")
    s.id = "fxsec"
    list = c.fxs or []
    if not list.length:
        s.appendChild(el("p", "note", "No effects yet. Open the FX tab on the left and click one to add it to this clip."))
    @arrow
    def _cbs9ca_39(f, i):
        if V.FX[f.type]:
            s.appendChild(fxCard(c, f, i))
    list.forEach(_cbs9ca_39)
    add = el("button", "btn", V.icon("fx_glow") + "Add an effect")
    @arrow
    def _cbs9ca_40():
        ltab = "fx"
        document.querySelectorAll("#ltabs button").forEach(lambda x: x.classList.toggle("on", x.dataset.t == "fx"))
        renderLeft()
    add.onclick = _cbs9ca_40
    s.appendChild(add)
    rbody.appendChild(s)
def fxCard(c, f, i):
    d = V.FX[f.type]
    card = el("div", "fxc" + (" off" if (f.on == False) else ""))
    head = el("div", "fxh")
    head.appendChild(el("span", "fxi", V.icon(d.icon)))
    head.appendChild(el("b", "", d.name))
    head.appendChild(el("span", "sp"))
    on = el("input")
    on.type = "checkbox"
    on.checked = f.on != False
    on.title = "Turn this effect on or off"
    @arrow
    def _cbs9ca_41():
        f.on = on.checked
        card.classList.toggle("off", not f.on)
        commit()
        renderNow()
    on.onchange = _cbs9ca_41
    head.appendChild(on)
    @arrow
    def _cbs9ca_43(dir):
        @arrow
        def _cbs9ca_44():
            j = i + dir
            if (j < 0) or (j >= c.fxs.length):
                return
            js(r"""[c.fxs[i], c.fxs[j]] = [c.fxs[j], c.fxs[i]];""")
            commit()
            renderInspector()
            renderNow()
        return _cbs9ca_44
    mv = _cbs9ca_43
    ub = el("button", "ib", V.icon("down"))
    ub.style.transform = "rotate(180deg)"
    ub.title = "Run earlier"
    ub.onclick = mv(-1)
    db = el("button", "ib", V.icon("down"))
    db.title = "Run later"
    db.onclick = mv(1)
    xb = el("button", "ib", V.icon("x"))
    xb.title = "Remove this effect"
    @arrow
    def _cbs9ca_45():
        c.fxs.splice(i, 1)
        commit()
        renderInspector()
        renderNow()
    xb.onclick = _cbs9ca_45
    head.append(ub, db, xb)
    card.appendChild(head)
    card.appendChild(el("p", "note fxd", d.desc))
    @arrow
    def _cbs9ca_46(p):
        if p.when and (not p.when(f)):
            return
        if p.kind == "num":
            @arrow
            def _cbs9ca_47(x):
                f[p.k] = clamp(x, p.min, p.max)
                s2.value = f[p.k]
                touchC()
            @arrow
            def _cbs9ca_48(x):
                f[p.k] = x
                n.value = r2(x)
                touchC()
            const n = num(r2(f[p.k]), _cbs9ca_47, {"step": p.step})
            const s2 = sld(f[p.k], p.min, p.max, p.step, _cbs9ca_48)
            n.classList.add("num")
            const w = el("div", "ctl")
            w.append(s2, n)
            card.appendChild(fr(p.label, w))
        elif p.kind == "color":
            const i2 = el("input")
            i2.type = "color"
            i2.value = f[p.k]
            @arrow
            def _cbs9ca_49():
                f[p.k] = i2.value
                touchC()
            i2.oninput = _cbs9ca_49
            card.appendChild(fr(p.label, i2))
        elif p.kind == "bool":
            const i2 = el("input")
            i2.type = "checkbox"
            i2.checked = not (not f[p.k])
            @arrow
            def _cbs9ca_50():
                f[p.k] = i2.checked
                touchC()
                if d.ps.some(lambda q: q.when):
                    renderInspector()
            i2.onchange = _cbs9ca_50
            card.appendChild(fr(p.label, i2))
        elif p.kind == "choice":
            @arrow
            def _cbs9ca_51(v):
                if (p.k == "unit") and (f.type == "punch"):
                    if (v == "sec") and (f.unit != "sec"):
                        f.every = Math.max(0.1, Math.min(10, Math.round((60 / (f.bpm or 120)) * 100) / 100))
                    elif (v != "sec") and (f.unit == "sec"):
                        f.bpm = Math.max(6, Math.min(600, Math.round(60 / (f.every or 0.5))))
                if (p.k == "unit") and ((f.type == "wiggle") or (f.type == "flip")):
                    const lo = 6 if (f.type == "flip") else 18
                    if (v == "sec") and (f.unit != "sec"):
                        f.speed = Math.round(((f.bpm or (90 if (f.type == "flip") else 107)) / 60) * 100) / 100
                    elif (v != "sec") and (f.unit == "sec"):
                        f.bpm = Math.max(lo, Math.min(480, Math.round((f.speed or (1.5 if (f.type == "flip") else 1.79)) * 60)))
                f[p.k] = v
                touchC()
                if d.ps.some(lambda q: q.when):
                    renderInspector()
            card.appendChild(fr(p.label, sel2(p.options, f[p.k], _cbs9ca_51)))
        elif p.kind == "text":
            const i2 = el("input")
            i2.type = "text"
            i2.maxLength = p.max or 60
            i2.value = "" if (f[p.k] == None) else f[p.k]
            @arrow
            def _cbs9ca_52():
                f[p.k] = i2.value
                touchC()
            i2.oninput = _cbs9ca_52
            card.appendChild(fr(p.label, i2))
    d.ps.forEach(_cbs9ca_46)
    if d.pts:
        const row = el("div", "fxrow")
        const tr = el("button", "btn pri", V.icon("fx_cut") + "Click points")
        tr.title = "Click around the shape to place a point at every corner"
        tr.onclick = lambda: startTrace(c, f, "points")
        const fr2 = el("button", "btn", "Draw freehand")
        fr2.title = "Drag around the shape with the mouse"
        fr2.onclick = lambda: startTrace(c, f, "free")
        const cl = el("button", "btn", "Clear")
        @arrow
        def _cbs9ca_53():
            f.pts = []
            commit()
            renderInspector()
            renderNow()
        cl.onclick = _cbs9ca_53
        row.append(tr, fr2)
        if f.pts and (f.pts.length >= 3):
            const ed = el("button", "btn", "Edit points")
            ed.title = "Drag, add or delete the points of the outline"
            ed.onclick = lambda: startEdit(c, f)
            row.appendChild(ed)
        row.appendChild(cl)
        card.appendChild(row)
        card.appendChild(el("p", "note fxd", (f.pts.length + " points traced. The outline follows the clip if you move or scale it.") if (f.pts and (f.pts.length >= 3)) else "Nothing traced yet, so the whole clip shows. Press Click points and click around what you want to keep, one corner at a time. Backspace takes a point back, the orange dot or Enter finishes, Esc cancels. Edit points moves, adds (the small +) or deletes (Alt-click) points later."))
    if d.pick:
        const row = el("div", "fxrow")
        const pk = el("button", "btn", V.icon("fx_key") + "Pick the color from the picture")
        pk.onclick = lambda: startPick(c, f)
        row.appendChild(pk)
        card.appendChild(row)
    return card
# ---------- the stage tools: trace a shape for Cutout, pick a color for Chroma Key ----------
tool = None
@arrow
def _cbs9ca_54(e):
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    return [(e.clientX - r.left) / s, (e.clientY - r.top) / s]
toCanvas = _cbs9ca_54
@arrow
def _cbs9ca_55(c, p):
    b = c._b
    a = ((-b.rot) * Math.PI) / 180
    dx = p[0] - b.x
    dy = p[1] - b.y
    return [(((dx * Math.cos(a)) - (dy * Math.sin(a))) / kx(b)) / b.w, (((dx * Math.sin(a)) + (dy * Math.cos(a))) / ky(b)) / b.h]
toLocal = _cbs9ca_55
def rdp(pts, eps):
    if pts.length < 3:
        return pts
    dmax = 0
    idx = 0
    a = pts[0]
    b = pts[pts.length - 1]
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    L = Math.hypot(dx, dy) or 1
    cfor let i = 1; i < (pts.length - 1); i += 1:
        const d = Math.abs(((pts[i][0] - a[0]) * dy) - ((pts[i][1] - a[1]) * dx)) / L
        if d > dmax:
            dmax = d
            idx = i
    if dmax > eps:
        const l = rdp(pts.slice(0, idx + 1), eps)
        const r = rdp(pts.slice(idx), eps)
        return l.slice(0, -1).concat(r)
    return [a, b]
def startTrace(c, f, mode):
    if ((not c._b) or (T < c.start)) or (T >= (c.start + c.dur)):
        toast("Move the playhead onto the clip first, so you can see it")
        return
    cancelTool()
    f._tr = True
    tool = {"kind": "trace", "mode": mode or "free", "c": c, "f": f, "pts": [], "down": False, "moved": False, "poly": mode == "points", "cur": None}
    renderNow()
    drawOverlay()
# the outline is stored in the clip's own space, so these two turn a stage point into one and back
@arrow
def _cbs9ca_56(c, u):
    b = c._b
    r = (b.rot * Math.PI) / 180
    dx = (u[0] * b.w) * kx(b)
    dy = (u[1] * b.h) * ky(b)
    return [(b.x + (dx * Math.cos(r))) - (dy * Math.sin(r)), (b.y + (dx * Math.sin(r))) + (dy * Math.cos(r))]
fromLocal = _cbs9ca_56
def startEdit(c, f):
    if ((not c._b) or (T < c.start)) or (T >= (c.start + c.dur)):
        toast("Move the playhead onto the clip first, so you can see it")
        return
    if (not f.pts) or (f.pts.length < 3):
        toast("Make an outline first")
        return
    cancelTool()
    tool = {"kind": "edit", "c": c, "f": f, "drag": -1, "changed": False}
    drawOverlay()
hitR = lambda: 12 / (cv.getBoundingClientRect().width / P().w)
def editHit(p):
    t = tool
    pts = t.f.pts.map(lambda u: fromLocal(t.c, u))
    r = hitR()
    cfor let i = 0; i < pts.length; i += 1:
        if Math.hypot(p[0] - pts[i][0], p[1] - pts[i][1]) <= r:
            return {"pt": i}
    cfor let i = 0; i < pts.length; i += 1:
        const q = pts[(i + 1) % pts.length]
        const m = [(pts[i][0] + q[0]) / 2, (pts[i][1] + q[1]) / 2]
        if Math.hypot(p[0] - m[0], p[1] - m[1]) <= r:
            return {"mid": i}
    return None
def finishEdit():
    t = tool
    if not t:
        return
    tool = None
    if t.changed:
        commit()
    renderInspector()
    renderNow()
    drawOverlay()
def startPick(c, f):
    if ((not c._b) or (T < c.start)) or (T >= (c.start + c.dur)):
        toast("Move the playhead onto the clip first")
        return
    cancelTool()
    tool = {"kind": "pick", "c": c, "f": f}
    drawOverlay()
def cancelTool():
    if not tool:
        return
    if tool.kind == "edit":
        finishEdit()
        return
    if tool.f:
        del tool.f._tr
    tool = None
    renderNow()
    drawOverlay()
def finishTrace():
    t = tool
    if (not t) or (t.pts.length < 3):
        toast("Draw around the shape first (at least 3 points)")
        return
    pts = t.pts if (t.mode == "points") else rdp(t.pts, 2.2 / (1 if (stageScale() > 0) else 1))
    t.f.pts = pts.map(lambda p: toLocal(t.c, p).map(lambda v: Math.round(v * 10000) / 10000))
    del t.f._tr
    tool = None
    commit()
    renderInspector()
    renderNow()
    drawOverlay()
    toast("Cutout made! Use Edit points to nudge any point, or Soft edge to feather it")
def paintTool(ov):
    if not tool:
        return
    s = stageScale()
    w = P().w * s
    h = P().h * s
    NS = "http://www.w3.org/2000/svg"
    msg = "Drag a dot to move it. Click a small + to add a point. Alt-click or double-click a dot to delete it. Press Enter when you are done." if (tool.kind == "edit") else ("Click the color you want to remove. Esc cancels." if (tool.kind == "pick") else (((("Click to place a point at each corner of the shape (" + tool.pts.length) + " so far). Backspace takes the last one back. Esc cancels.") if (tool.pts.length < 3) else (tool.pts.length + " points. Click the orange dot, double-click or press Enter to finish. Backspace takes the last point back.")) if (tool.mode == "points") else ("Click to add corners. Click the first dot, double-click or press Enter to finish. Esc cancels." if tool.poly else "Draw around the part to keep: drag freehand, or click corners. Esc cancels.")))
    if tool.kind == "pick":
        ov.appendChild(el("div", "stagehint", msg))
    # Cutout has no hint bubble over the picture: its card explains the tools
    @arrow
    def _cbs9ca_57():
        const svg = document.createElementNS(NS, "svg")
        svg.setAttribute("class", "trace")
        svg.setAttribute("width", w)
        svg.setAttribute("height", h)
        return svg
    mkSvg = _cbs9ca_57
    @arrow
    def _cbs9ca_58(svg, tag, attrs):
        const n = document.createElementNS(NS, tag)
        Object.keys(attrs).forEach(lambda k: n.setAttribute(k, attrs[k]))
        svg.appendChild(n)
        return n
    node = _cbs9ca_58
    if (tool.kind == "trace") and (tool.pts.length or tool.cur):
        const svg = mkSvg()
        const P0 = tool.pts
        const d = P0.map(lambda p: ((p[0] * s) + ",") + (p[1] * s)).join(" ")
        if (tool.mode == "points") and (P0.length >= 3):
            node(svg, "polygon", {"points": d, "class": "tr-fill"})
        node(svg, "polyline", {"points": d, "class": "tr-bg"})
        node(svg, "polyline", {"points": d, "class": "tr-fg"})
        if ((tool.mode == "points") and tool.cur) and P0.length:
            const last = P0[P0.length - 1]
            const c = tool.cur
            node(svg, "line", {"x1": last[0] * s, "y1": last[1] * s, "x2": c[0] * s, "y2": c[1] * s, "class": "tr-rub"})
            if P0.length >= 2:
                node(svg, "line", {"x1": c[0] * s, "y1": c[1] * s, "x2": P0[0][0] * s, "y2": P0[0][1] * s, "class": "tr-rub faint"})
        if tool.mode == "points":
            @arrow
            def _cbs9ca_59(p, i):
                if i:
                    node(svg, "circle", {"cx": p[0] * s, "cy": p[1] * s, "r": 5, "class": "tr-pt"})
            P0.forEach(_cbs9ca_59)
        if P0.length:
            node(svg, "circle", {"cx": P0[0][0] * s, "cy": P0[0][1] * s, "r": 7, "class": "tr-dot"})
        ov.appendChild(svg)
    elif tool.kind == "edit":
        const svg = mkSvg()
        const pts = tool.f.pts.map(lambda u: fromLocal(tool.c, u))
        const d = pts.map(lambda p: ((p[0] * s) + ",") + (p[1] * s)).join(" ")
        node(svg, "polygon", {"points": d, "class": "tr-fill"})
        node(svg, "polygon", {"points": d, "class": "tr-bg tr-poly"})
        node(svg, "polygon", {"points": d, "class": "tr-fg tr-poly"})
        @arrow
        def _cbs9ca_60(p, i):
            q = pts[(i + 1) % pts.length]
            node(svg, "circle", {"cx": ((p[0] + q[0]) / 2) * s, "cy": ((p[1] + q[1]) / 2) * s, "r": 4.5, "class": "tr-mid"})
        pts.forEach(_cbs9ca_60)
        pts.forEach(lambda p, i: node(svg, "circle", {"cx": p[0] * s, "cy": p[1] * s, "r": 9 if (i == tool.drag) else 7, "class": "tr-pt big"}))
        ov.appendChild(svg)
@arrow
def _cbs9ca_61(e):
    if (not tool) or (e.button != 0):
        return
    e.stopImmediatePropagation()
    e.preventDefault()
    p = toCanvas(e)
    if tool.kind == "pick":
        const t = tool
        t.f._skip = True
        const tmp = document.createElement("canvas")
        tmp.width = P().w
        tmp.height = P().h
        const tc = tmp.getContext("2d", {"willReadFrequently": True})
        V.drawFrame(tc, T)
        del t.f._skip
        const d = tc.getImageData(clamp(Math.round(p[0]), 0, tmp.width - 1), clamp(Math.round(p[1]), 0, tmp.height - 1), 1, 1).data
        t.f.color = "#" + [d[0], d[1], d[2]].map(lambda v: v.toString(16).padStart(2, "0")).join("")
        tool = None
        commit()
        renderInspector()
        renderNow()
        drawOverlay()
        toast("Key color picked")
        return
    if tool.kind == "edit":
        const hit = editHit(p)
        const t = tool
        if not hit:
            return
        if hit.pt != None:
            if e.altKey:
                if t.f.pts.length > 3:
                    t.f.pts.splice(hit.pt, 1)
                    t.changed = True
                    renderNow()
                    drawOverlay()
                else:
                    toast("An outline needs at least 3 points")
                return
            t.drag = hit.pt
        else:
            t.f.pts.splice(hit.mid + 1, 0, toLocal(t.c, p).map(lambda v: Math.round(v * 10000) / 10000))
            t.drag = hit.mid + 1
            t.changed = True
        $("ov").setPointerCapture(e.pointerId)
        renderNow()
        drawOverlay()
        return
    const t = tool
    first = t.pts[0]
    if ((t.poly and first) and (t.pts.length >= 3)) and (Math.hypot(p[0] - first[0], p[1] - first[1]) < (14 / (cv.getBoundingClientRect().width / P().w))):
        finishTrace()
        return
    t.pts.push(p)
    if t.mode == "points":
        drawOverlay()
        return
    t.down = True
    t.moved = False
    $("ov").setPointerCapture(e.pointerId)
    drawOverlay()
$("ov").addEventListener("pointerdown", _cbs9ca_61, True)
@arrow
def _cbs9ca_62(e):
    if (tool and (tool.kind == "edit")) and (tool.drag >= 0):
        e.stopImmediatePropagation()
        const p = toCanvas(e)
        tool.f.pts[tool.drag] = toLocal(tool.c, p).map(lambda v: Math.round(v * 10000) / 10000)
        tool.changed = True
        renderNow()
        drawOverlay()
        return
    if (tool and (tool.kind == "trace")) and (tool.mode == "points"):
        e.stopImmediatePropagation()
        tool.cur = toCanvas(e)
        drawOverlay()
        return
    if ((not tool) or (tool.kind != "trace")) or (not tool.down):
        return
    e.stopImmediatePropagation()
    const p = toCanvas(e)
    last = tool.pts[tool.pts.length - 1]
    sc = cv.getBoundingClientRect().width / P().w
    if (Math.hypot(p[0] - last[0], p[1] - last[1]) * sc) > 5:
        tool.pts.push(p)
        tool.moved = True
        drawOverlay()
$("ov").addEventListener("pointermove", _cbs9ca_62, True)
@arrow
def _cbs9ca_63(e):
    if tool and (tool.kind == "edit"):
        e.stopImmediatePropagation()
        tool.drag = -1
        drawOverlay()
        return
    if ((not tool) or (tool.kind != "trace")) or (tool.mode == "points"):
        return
    e.stopImmediatePropagation()
    tool.down = False
    if tool.moved and (tool.pts.length >= 8):
        finishTrace()
        return
    tool.poly = True
    drawOverlay()
toolUp = _cbs9ca_63
$("ov").addEventListener("pointerup", toolUp, True)
$("ov").addEventListener("pointercancel", toolUp, True)
@arrow
def _cbs9ca_64(e):
    if not tool:
        return
    if tool.kind == "trace":
        e.stopImmediatePropagation()
        if (tool.mode == "points") and (tool.pts.length > 3):
            tool.pts.pop()
        finishTrace()
    elif tool.kind == "edit":
        e.stopImmediatePropagation()
        const hit = editHit(toCanvas(e))
        if (hit and (hit.pt != None)) and (tool.f.pts.length > 3):
            tool.f.pts.splice(hit.pt, 1)
            tool.changed = True
            renderNow()
            drawOverlay()
$("ov").addEventListener("dblclick", _cbs9ca_64, True)
@arrow
def _cbs9ca_65(e):
    if (e.key == "Enter") or (e.key == "Escape"):
        if V.cropEdit and (not regex("INPUT|TEXTAREA|SELECT", "").test((e.target or {}).tagName or "")):
            V.cropEdit = None
            renderNow()
            renderInspector()
            drawOverlay()
document.addEventListener("keydown", _cbs9ca_65)
@arrow
def _cbs9ca_66(e):
    if not tool:
        return
    if e.key == "Escape":
        e.preventDefault()
        e.stopImmediatePropagation()
        cancelTool()
    elif (e.key == "Enter") and (tool.kind == "trace"):
        e.preventDefault()
        e.stopImmediatePropagation()
        finishTrace()
    elif (e.key == "Enter") and (tool.kind == "edit"):
        e.preventDefault()
        e.stopImmediatePropagation()
        finishEdit()
    elif (((e.key == "Backspace") or (e.key == "Delete")) or ((e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "z"))) and (tool.kind == "trace"):
        e.preventDefault()
        e.stopImmediatePropagation()
        tool.pts.pop()
        drawOverlay()
document.addEventListener("keydown", _cbs9ca_66, True)
# ---------- selection ----------
def select(id):
    if (tool and tool.c) and (tool.c.id != id):
        cancelTool()
    if V.cropEdit and (V.cropEdit != id):
        V.cropEdit = None
        renderNow()
    sel = id
    document.querySelectorAll(".clip").forEach(lambda n: n.classList.toggle("sel", n.dataset.id == id))
    buildKfPick()
    buildTimeline()
    renderInspector()
    drawOverlay()
# ---------- transport ----------
def updateTime():
    $("time").textContent = fmt(T)
    $("total").textContent = "/ " + fmt(V.endTime())
    placePlayhead()
# the little key buttons next to the camera rows light up when the playhead sits on a keyframe
def paintCamKeys():
    cam = V.cam(False)
    if not cam:
        return
    document.querySelectorAll(".kfb[data-p]").forEach(lambda b: b.classList.toggle("on", not (not V.keyAt(cam, b.dataset.p.split(",")[0], clamp(T, 0, cam.dur)))))
def seek(t, noSync):
    T = clamp(t, 0, Math.max(V.endTime(), 0.001) + 3600)
    if not playing:
        V.syncMedia(T, False)
    requestRender()
    paintCamKeys()
    if not noSync:
        refreshInspectorValues(True)
def play():
    if exporting:
        return
    if playing:
        pause()
        return
    V.initAudio()
    if V.endTime() <= 0:
        toast("Add something to the timeline first")
        return
    if T >= (V.endTime() - 0.02):
        T = 0
    playing = True
    lastNow = performance.now()
    $("play").innerHTML = V.icon("pause")
    if window.VidaBg:
        VidaBg.mode("orange")
    document.body.classList.add("playing")
    requestAnimationFrame(tick)
def pause():
    playing = False
    $("play").innerHTML = V.icon("play")
    if window.VidaBg:
        VidaBg.mode("cyan")
    document.body.classList.remove("playing")
    V.pauseAll()
    requestRender()
def tick(now):
    if not playing:
        return
    dt = Math.min(0.1, (now - lastNow) / 1000)
    lastNow = now
    T += dt
    end = V.endTime()
    if T >= end:
        if loop:
            T = 0
        else:
            T = end
            V.drawFrame(cx, T)
            drawOverlay()
            updateTime()
            pause()
            return
    V.syncMedia(T, True)
    V.drawFrame(cx, T)
    drawOverlay()
    updateTime()
    followPlayhead()
    if (selClip() and Object.keys(selClip().kf or {}).length) or (sel == "camera"):
        refreshInspectorValues()
    requestAnimationFrame(tick)
$("play").onclick = play
@arrow
def _cbs9ca_67():
    pause()
    seek(0)
$("tostart").onclick = _cbs9ca_67
@arrow
def _cbs9ca_68():
    pause()
    seek(V.endTime())
$("toend").onclick = _cbs9ca_68
@arrow
def _cbs9ca_69():
    loop = not loop
    $("loop").classList.toggle("on", loop)
$("loop").onclick = _cbs9ca_69
# ---------- adding things ----------
def trackFree(ti, start, dur, ignoreId):
    return not P().clips.some(lambda c: (((c.track == ti) and (c.id != ignoreId)) and (c.start < ((start + dur) - 0.001))) and ((c.start + c.dur) > (start + 0.001)))
def pickTrack(type, start, dur):
    tr = P().tracks
    const n = tr.length
    if type == "audio":
        cfor let i = n - 1; i >= 0; i -= 1:
            if regex("audio", "i").test(tr[i].name) and trackFree(i, start, dur):
                return i
    cfor let i = n - 1; i >= 0; i -= 1:
        if (type != "audio") and regex("audio", "i").test(tr[i].name):
            continue
        if trackFree(i, start, dur):
            return i
    @arrow
    def _cbs9ca_70(c):
        c.track += 1
    P().clips.forEach(_cbs9ca_70)
    tr.unshift({"id": V.uid(), "name": "Layer " + (n + 1)})
    return 0
def addClip(c, at):
    if window.VidaBg:
        VidaBg.pulse()
    c.start = T if (at == None) else at
    c.track = pickTrack(c.type, c.start, c.dur)
    P().clips.push(c)
    sel = c.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
    return c
def addAssetClip(a, at):
    c = V.makeClip(a.type, {"asset": a.id, "dur": 5 if (a.type == "image") else Math.max(0.2, a.dur or 5), "name": a.name})
    return addClip(c, at)
def addText(o):
    t = V.defaultText()
    Object.assign(t, o or {})
    return addClip(V.makeClip("text", {"text": t, "dur": 4, "name": "Text"}))
def addShape(kind, o):
    s = V.defaultShape()
    s.kind = kind
    if kind == "circle":
        s.w = 260
        s.h = 260
    if kind == "star":
        s.w = 280
        s.h = 280
        s.fill = "#ff8a1f"
    if kind == "tri":
        s.w = 280
        s.h = 250
        s.fill = "#ff8a1f"
    if kind == "line":
        s.w = 500
        s.h = 4
        s.fill = "#ffffff"
    if kind == "heart":
        s.w = 260
        s.h = 240
        s.fill = "#ff5d73"
    if kind == "arrow":
        s.w = 420
        s.h = 140
        s.fill = "#ff8a1f"
    Object.assign(s, o or {})
    return addClip(V.makeClip("shape", {"shape": s, "dur": 4, "name": kind}))
# ---------- the left panel ----------
@arrow
def _cbs9ca_71(b):
    @arrow
    def _cbs9ca_72():
        ltab = b.dataset.t
        document.querySelectorAll("#ltabs button").forEach(lambda x: x.classList.toggle("on", x == b))
        renderLeft()
    b.onclick = _cbs9ca_72
document.querySelectorAll("#ltabs button").forEach(_cbs9ca_71)
def renderLeft():
    body = $("lbody")
    body.textContent = ""
    if ltab == "media":
        const d = el("div", "drop", V.icon("upload") + "<b>Add media</b><span>Drop videos, pictures and sound here, or click</span>")
        d.onclick = lambda: $("file").click()
        @arrow
        def _cbs9ca_73(e):
            e.preventDefault()
            d.classList.add("over")
        d.ondragover = _cbs9ca_73
        d.ondragleave = lambda: d.classList.remove("over")
        @arrow
        def _cbs9ca_74(e):
            e.preventDefault()
            d.classList.remove("over")
            importFiles(e.dataTransfer.files)
        d.ondrop = _cbs9ca_74
        body.appendChild(d)
        const g = el("div", "assets")
        @arrow
        def _cbs9ca_75(a):
            t = el("div", "asset")
            t.title = a.name + " (click to add at the playhead)"
            th = el("div", "th", V.icon("audio") if (a.type == "audio") else "")
            if a.type == "image":
                th.style.backgroundImage = ("url(\"" + a.url) + "\")"
            elif a.thumb:
                th.style.backgroundImage = ("url(\"" + a.thumb) + "\")"
            t.appendChild(th)
            t.appendChild(el("div", "nm", esc(a.name)))
            if a.type != "image":
                t.appendChild(el("span", "du", fmt(a.dur or 0).slice(0, 5)))
            x = el("button", "x", V.icon("x"))
            x.title = "Remove from the bin"
            @arrow
            def _cbs9ca_76(e):
                e.stopPropagation()
                removeAsset(a.id)
            x.onclick = _cbs9ca_76
            t.appendChild(x)
            t.onclick = lambda: addAssetClip(a)
            t.draggable = True
            t.ondragstart = lambda e: e.dataTransfer.setData("text/vida-asset", a.id)
            g.appendChild(t)
        Object.values(V.assets).forEach(_cbs9ca_75)
        body.appendChild(g)
        if not Object.keys(V.assets).length:
            body.appendChild(el("p", "note", "Your files stay on this computer. They are saved in your browser, and inside the .vida file when you save a project."))
    elif ltab == "add":
        body.appendChild(el("div", "h", "Text"))
        const g = el("div", "grid2")
        js(r"""[['Title', { text: 'Big Title', size: 140 }], ['Subtitle', { text: 'A smaller line', size: 64, bold: false }], ['Caption', { text: 'Caption text', size: 48, bg: 'rgba(0,0,0,.6)', bold: false }], ['Outlined', { text: 'OUTLINE', size: 150, color: 'rgba(0,0,0,0)', stroke: 6, strokeColor: '#22d3ee', font: 'Display' }]].forEach(([n, o]) => { const t = el('button', 'tile', '<span class="pv">' + V.icon('text') + '</span>' + n); t.onclick = () => addText(o); g.appendChild(t); });""")
        body.appendChild(g)
        body.appendChild(el("div", "h", "Shapes"))
        const s = el("div", "grid2")
        js(r"""[['Rectangle', 'rect', 'rect'], ['Circle', 'circle', 'circle'], ['Triangle', 'tri', 'tri'], ['Star', 'star', 'star'], ['Heart', 'heart', 'heart'], ['Arrow', 'arrow', 'arrow'], ['Line', 'line', 'line']].forEach(([n, k, i]) => { const t = el('button', 'tile or', '<span class="pv">' + V.icon(i) + '</span>' + n); t.onclick = () => addShape(k); s.appendChild(t); });""")
        body.appendChild(s)
        body.appendChild(el("div", "h", "Backgrounds"))
        const b = el("div", "grid2")
        js(r"""[['Cyan', '#0e7490'], ['Orange', '#c2410c'], ['Night', '#050a12'], ['White', '#f5fafc']].forEach(([n, col]) => { const t = el('button', 'tile', '<span class="pv" style="background:' + col + '"></span>' + n); t.onclick = () => addClip(V.makeClip('solid', { color: col, dur: 5, name: n + ' color' })); b.appendChild(t); });""")
        body.appendChild(b)
    elif ltab == "music":
        if window.VidaMango and VidaMango.musicPanel:
            VidaMango.musicPanel(body)
    elif ltab == "fx":
        @arrow
        def _cbs9ca_77(grp):
            body.appendChild(el("div", "h", grp))
            const g = el("div", "grid2")
            @arrow
            def _cbs9ca_78(k):
                const d = V.FX[k]
                t = el("button", "tile" + (" or" if (((grp == "Break") or (grp == "Cut")) or (grp == "Meme")) else ""), (("<span class=\"pv\">" + V.icon(d.icon)) + "</span>") + d.name)
                t.title = d.desc
                t.onclick = lambda: addFx(k)
                g.appendChild(t)
            V.FX_ORDER.filter(lambda k: V.FX[k].group == grp).forEach(_cbs9ca_78)
            body.appendChild(g)
        ["Meme", "Break", "Cut", "Look", "Move", "Edge"].forEach(_cbs9ca_77)
        body.appendChild(el("p", "note", "Select a clip on the timeline, then click an effect to add it. Effects run from the top of the list in the Inspector down, so their order matters. Explosion and Cutout have their own controls there."))
    else:
        body.appendChild(el("div", "h", "Motion templates"))
        const g = el("div", "grid2")
        js(r"""TEMPLATES.forEach(([n, f]) => { const t = el('button', 'tile or', '<span class="pv">' + V.icon('motion') + '</span>' + n); t.onclick = f; g.appendChild(t); });""")
        body.appendChild(g)
        body.appendChild(el("div", "h", "Quick motion for the selected clip"))
        const q = el("div", "grid2")
        js(r"""QUICK.forEach(([n, f]) => { const t = el('button', 'tile', '<span class="pv">' + V.icon('key') + '</span>' + n); t.onclick = () => { const c = selClip(); if (!c) { toast('Select a clip first'); return; } f(c); commit(); buildTimeline(); renderInspector(); renderNow(); }; q.appendChild(t); });""")
        body.appendChild(q)
        body.appendChild(el("p", "note", "Quick motion writes real keyframes, so you can open the Keyframes list in the inspector and change the times, values and easing."))
# ---------- motion templates and quick motion ----------
js(r"""const K = (c, prop, list) => list.forEach(([t, v, e]) => V.setKey(c, prop, t, v, e));""")
declare K
@arrow
def _cbs9ca_79():
    W = P().w
    H = P().h
    a = addText({"text": "Big Title", "size": 150, "color": "#ffffff"})
    a.animIn = "pop"
    a.dur = 4
    a.p.y = (H / 2) - 20
    b = addShape("rect", {"w": 460, "h": 10, "fill": "#ff8a1f", "radius": 5})
    b.start = a.start + 0.35
    b.dur = a.dur - 0.35
    b.p.y = (H / 2) + 95
    b.animIn = "slideRight"
    b.track = 1 if (a.track == 0) else 0
    commit()
    buildTimeline()
    renderNow()
@arrow
def _cbs9ca_80():
    W = P().w
    H = P().h
    bar = addShape("rect", {"w": 560, "h": 96, "fill": "#22d3ee", "fill2": "#0e7490", "radius": 12})
    bar.p.x = 80 + 280
    bar.p.y = H - 150
    bar.animIn = "slideLeft"
    bar.animOut = "slideLeft"
    bar.dur = 5
    t = addText({"text": "Name Surname", "size": 46, "align": "left", "color": "#ffffff", "font": "Rounded"})
    t.p.x = 80 + 280
    t.p.y = H - 150
    t.start = bar.start + 0.3
    t.dur = 4.4
    t.animIn = "slideLeft"
    t.animOut = "fade"
    commit()
    buildTimeline()
    renderNow()
@arrow
def _cbs9ca_81():
    H = P().h
    c = addShape("circle", {"w": 300, "h": 300, "fill": "#22d3ee", "fill2": "#0891b2"})
    c.dur = 3
    c.animIn = "none"
    K(c, "sc", [[0, 0, "backOut"], [0.7, 1, "easeInOut"]])
    K(c, "rot", [[0, -180, "easeOut"], [0.7, 0, "easeInOut"]])
    t = addText({"text": "LOGO", "size": 110, "color": "#ff8a1f", "font": "Display"})
    t.dur = 2.4
    t.start = c.start + 0.6
    t.animIn = "pop"
    commit()
    buildTimeline()
    renderNow()
@arrow
def _cbs9ca_82():
    H = P().h
    words = ["MAKE", "IT", "MOVE"]
    @arrow
    def _cbs9ca_83(w, i):
        t = addText({"text": w, "size": 150, "color": "#ff8a1f" if (i == 1) else "#ffffff", "font": "Display"})
        t.p.y = ((H / 2) - 150) + (i * 150)
        t.start = T + (i * 0.45)
        t.dur = 3.2 - (i * 0.2)
        t.animIn = "drop"
        t.animOut = "fade"
        t.animDur = 0.7
    words.forEach(_cbs9ca_83)
    commit()
    buildTimeline()
    renderNow()
@arrow
def _cbs9ca_84():
    c = addShape("circle", {"w": 180, "h": 180, "fill": "rgba(0,0,0,0)", "stroke": 10, "strokeColor": "#ff8a1f"})
    c.dur = 3
    c.animIn = "none"
    c.loopAnim = "pulse"
    K(c, "op", [[0, 0, "easeOut"], [0.3, 1, "easeInOut"], [2.6, 1, "easeIn"], [3, 0, "easeIn"]])
    commit()
    buildTimeline()
    renderNow()
TEMPLATES = [["Title pop", _cbs9ca_79], ["Lower third", _cbs9ca_80], ["Logo reveal", _cbs9ca_81], ["Kinetic words", _cbs9ca_82], ["Callout pulse", _cbs9ca_84]]
@arrow
def _cbs9ca_85(c):
    K(c, "sc", [[0, 1, "easeInOut"], [c.dur, 1.18, "easeInOut"]])
@arrow
def _cbs9ca_86(c):
    K(c, "sc", [[0, 1.2, "easeInOut"], [c.dur, 1, "easeInOut"]])
@arrow
def _cbs9ca_87(c):
    K(c, "sc", [[0, 1.15, "linear"], [c.dur, 1.15, "linear"]])
    K(c, "x", [[0, (P().w / 2) - 60, "easeInOut"], [c.dur, (P().w / 2) + 60, "easeInOut"]])
@arrow
def _cbs9ca_88(c):
    K(c, "sc", [[0, 0, "backOut"], [0.5, 1, "easeInOut"]])
@arrow
def _cbs9ca_89(c):
    y = V.base(c, "y")
    K(c, "y", [[0, y - (P().h * 0.4), "bounce"], [0.8, y, "easeInOut"]])
    K(c, "op", [[0, 0, "easeOut"], [0.15, 1, "easeInOut"]])
@arrow
def _cbs9ca_90(c):
    K(c, "rot", [[0, -360, "easeOut"], [0.8, 0, "easeInOut"]])
    K(c, "sc", [[0, 0, "easeOut"], [0.8, 1, "easeInOut"]])
@arrow
def _cbs9ca_91(c):
    const n = Math.max(1, Math.floor(c.dur / 0.8))
    ks = [[0, 1, "easeOut"]]
    cfor let i = 0; i < n; i += 1:
        ks.push([(i * 0.8) + 0.15, 1.12, "easeIn"])
        ks.push([(i * 0.8) + 0.4, 1, "easeOut"])
    K(c, "sc", ks)
@arrow
def _cbs9ca_92(c):
    c.kf = {}
QUICK = [["Slow zoom in", _cbs9ca_85], ["Slow zoom out", _cbs9ca_86], ["Pan across", _cbs9ca_87], ["Pop in", _cbs9ca_88], ["Bounce in", _cbs9ca_89], ["Spin in", _cbs9ca_90], ["Heartbeat", _cbs9ca_91], ["Clear keyframes", _cbs9ca_92]]
# ---------- media import ----------
@arrow
def _cbs9ca_93(e):
    importFiles(e.target.files)
    e.target.value = ""
$("file").onchange = _cbs9ca_93
async def importFiles(files):
    for f in files:
        try:
            await importFile(f)
        except Exception as x:
            toast("Could not read " + f.name)
    renderLeft()
def importFile(file):
    @arrow
    def _cbs9ca_94(ok, no):
        type = "video" if file.type.startsWith("video") else ("image" if file.type.startsWith("image") else ("audio" if file.type.startsWith("audio") else None))
        if not type:
            toast(file.name + " is not a video, picture or sound")
            return ok()
        a = {"id": V.uid(), "name": file.name, "type": type, "blob": file, "url": URL.createObjectURL(file), "w": 0, "h": 0, "dur": 0}
        @arrow
        def _cbs9ca_95():
            V.assets[a.id] = a
            V.store.saveAsset(a)
            renderLeft()
            ok(a)
        done = _cbs9ca_95
        if type == "image":
            const im = new Image()
            @arrow
            def _cbs9ca_96():
                a.w = im.naturalWidth
                a.h = im.naturalHeight
                done()
            im.onload = _cbs9ca_96
            im.onerror = no
            im.src = a.url
        else:
            const m = document.createElement("video" if (type == "video") else "audio")
            m.preload = "metadata"
            m.muted = True
            @arrow
            def _cbs9ca_97():
                a.dur = (m.duration or 0) if isFinite(m.duration) else 0
                a.w = m.videoWidth or 0
                a.h = m.videoHeight or 0
                if type == "video":
                    thumbOf(a).then(done)
                else:
                    done()
            const got = _cbs9ca_97
            # some recordings have no length written in them (it reads as endless, which froze the timeline): jumping far past the end makes the browser work it out
            @arrow
            def _cbs9ca_98():
                if isFinite(m.duration):
                    return got()
                t = 0
                @arrow
                def _cbs9ca_99():
                    if (not isFinite(m.duration)) and t:
                        return
                    clearTimeout(t)
                    t = 0
                    m.ondurationchange = None
                    got()
                ready = _cbs9ca_99
                @arrow
                def _cbs9ca_100():
                    t = 0
                    ready()
                t = setTimeout(_cbs9ca_100, 8000)
                m.ondurationchange = ready
                m.currentTime = 1e101
            m.onloadedmetadata = _cbs9ca_98
            m.onerror = no
            m.src = a.url
    return new Promise(_cbs9ca_94)
def thumbOf(a):
    @arrow
    def _cbs9ca_101(ok):
        v = document.createElement("video")
        v.muted = True
        v.preload = "auto"
        v.src = a.url
        @arrow
        def _cbs9ca_102():
            v.currentTime = Math.min(0.5, (a.dur or 1) / 2)
        v.onloadeddata = _cbs9ca_102
        @arrow
        def _cbs9ca_103():
            try:
                const c = document.createElement("canvas")
                c.width = 160
                c.height = Math.round((160 * (a.h or 90)) / (a.w or 160))
                c.getContext("2d").drawImage(v, 0, 0, c.width, c.height)
                a.thumb = c.toDataURL("image/jpeg", 0.7)
            except Exception as e:
                pass
            ok()
        v.onseeked = _cbs9ca_103
        v.onerror = lambda: ok()
        setTimeout(ok, 4000)
    return new Promise(_cbs9ca_101)
def removeAsset(id):
    if P().clips.some(lambda c: c.asset == id) and (not confirm("This file is used on the timeline. Remove it and its clips?")):
        return
    P().clips.filter(lambda c: c.asset == id).forEach(lambda c: V.dropMedia(c.id))
    P().clips = P().clips.filter(lambda c: c.asset != id)
    URL.revokeObjectURL(V.assets[id].url)
    del V.assets[id]
    V.store.delAsset(id)
    commit()
    renderLeft()
    buildTimeline()
    renderNow()
window.addEventListener("dragover", lambda e: e.preventDefault())
@arrow
def _cbs9ca_104(e):
    e.preventDefault()
    if ((e.dataTransfer and e.dataTransfer.files) and e.dataTransfer.files.length) and (not e.dataTransfer.getData("text/vida-asset")):
        importFiles(e.dataTransfer.files)
window.addEventListener("drop", _cbs9ca_104)
# ---------- the timeline ----------
names = $("tlnames")
scroll = $("tlscroll")
tracksEl = $("tracks")
ruler = $("ruler")
def tlLen():
    return Math.max(V.endTime() + 8, 30)
# ---------- which property's keyframes to look at: all of them, or just one (the rest turn gray and see-through) ----------
kfFocus = None
grp = lambda pr: "pos" if ((pr == "x") or (pr == "y")) else pr
kfLabel = lambda g: "Position" if (g == "pos") else V.PROPS[g].label
def buildKfPick():
    host = $("kfpick")
    if not host:
        return
    host.textContent = ""
    c = selClip()
    props = [*new Set(Object.keys(c.kf or {}).filter(lambda pr: c.kf[pr].length and V.PROPS[pr]).map(grp))] if c else []
    if kfFocus and (not props.includes(kfFocus)):
        kfFocus = None
    btn = el("button", "tg kfpick", ((V.icon("key") + "<span>Keyframes: ") + esc(kfLabel(kfFocus) if kfFocus else "All")) + "</span><i class=\"ez-car\"></i>")
    btn.type = "button"
    btn.title = "Show the keyframes of one property at a time, so the lines do not mix" if props.length else "Select a clip that has keyframes first"
    btn.disabled = props.length < 2
    if props.length < 2:
        btn.title = "This clip animates only one property" if props.length else btn.title
    pop = None
    @arrow
    def _cbs9ca_105():
        if not pop:
            return
        pop.remove()
        pop = None
        document.removeEventListener("pointerdown", away, True)
        document.removeEventListener("keydown", key, True)
    close = _cbs9ca_105
    @arrow
    def _cbs9ca_106(e):
        if (pop and (not pop.contains(e.target))) and (not btn.contains(e.target)):
            close()
    away = _cbs9ca_106
    @arrow
    def _cbs9ca_107(e):
        if not pop:
            return
        items = [*pop.querySelectorAll(".ez-item")]
        i = items.indexOf(document.activeElement)
        if e.key == "Escape":
            e.preventDefault()
            e.stopImmediatePropagation()
            close()
            btn.focus()
        elif e.key == "ArrowDown":
            e.preventDefault()
            e.stopImmediatePropagation()
            (items[i + 1] or items[0]).focus()
        elif e.key == "ArrowUp":
            e.preventDefault()
            e.stopImmediatePropagation()
            (items[i - 1] or items[items.length - 1]).focus()
    key = _cbs9ca_107
    @arrow
    def _cbs9ca_108():
        if pop:
            close()
            return
        pop = el("div", "ez-pop kfpop")
        pop.setAttribute("role", "listbox")
        js(r"""[[null, 'All properties', Object.keys(c.kf).reduce((n, pr) => n + (pr === 'y' && c.kf.x ? 0 : c.kf[pr].length), 0)]].concat(props.map((pr) => [pr, kfLabel(pr), pr === 'pos' ? Math.max((c.kf.x || []).length, (c.kf.y || []).length) : c.kf[pr].length])).forEach(([pr, label, n]) => {
        const it = el('button', 'ez-item' + (pr === kfFocus ? ' on' : ''), '<span>' + esc(label) + '</span><small class="kfn">' + n + (n === 1 ? ' keyframe' : ' keyframes') + '</small>'); it.type = 'button'; it.setAttribute('role', 'option');
        it.onclick = () => { kfFocus = pr; close(); buildKfPick(); buildTimeline(); }; pop.appendChild(it);
      });""")
        document.body.appendChild(pop)
        r = btn.getBoundingClientRect()
        pop.style.width = "250px"
        pop.style.left = Math.max(8, Math.min(r.left, innerWidth - 258)) + "px"
        pop.style.bottom = ((innerHeight - r.top) + 6) + "px"
        pop.style.maxHeight = Math.max(140, r.top - 14) + "px"
        on = pop.querySelector(".ez-item.on")
        if on:
            on.focus({"preventScroll": True})
        document.addEventListener("pointerdown", away, True)
        document.addEventListener("keydown", key, True)
    btn.onclick = _cbs9ca_108
    host.appendChild(btn)
# ---------- the camera layer: a collapsible row above the tracks, with a lane of keyframe diamonds for each thing it can change ----------
CAMROWS = [["Move", ["cx", "cy"]], ["Zoom", ["cz"]], ["Rotation", ["cr"]], ["Brightness", ["cb"]], ["Contrast", ["cc"]], ["Saturation", ["cs"]], ["Blur", ["cbl"]], ["Hue turn", ["ch"]]]
camKey = None
# the diamond that is picked: { prop, k }
CAMH = 30
CAMSUB = 24
def buildCameraRows():
    lane = $("camlane")
    cam = V.cam(False)
    open = (not cam) or (cam.open != False)
    lane.textContent = ""
    # name column
    hd = el("div", "tname camname")
    hd.style.height = CAMH + "px"
    tog = el("button", "ib camtog" + (" open" if open else ""), V.icon("play"))
    tog.title = "Fold the camera (hides its layers)" if open else "Open the camera to see its layers"
    @arrow
    def _cbs9ca_109(e):
        e.stopPropagation()
        c = V.cam(True)
        c.open = not open
        commit()
        buildTimeline()
    tog.onclick = _cbs9ca_109
    hd.append(tog, el("span", "", "Camera"))
    plus = el("button", "ib camplus", V.icon("plus"))
    plus.title = "Add a camera layer (an effect for the whole picture)"
    @arrow
    def _cbs9ca_110(e):
        e.stopPropagation()
        camAddMenu(plus)
    plus.onclick = _cbs9ca_110
    hd.appendChild(plus)
    on = el("button", "ib" + (" on" if (cam and (cam.on == False)) else ""), V.icon("eyeoff" if (cam and (cam.on == False)) else "eye"))
    on.title = "Turn the camera on" if (cam and (cam.on == False)) else "Turn the camera off"
    @arrow
    def _cbs9ca_111(e):
        e.stopPropagation()
        c = V.cam(True)
        c.on = c.on == False
        commit()
        buildTimeline()
        renderNow()
        renderInspector()
    on.onclick = _cbs9ca_111
    hd.appendChild(on)
    @arrow
    def _cbs9ca_112():
        c = V.cam()
        c.open = c.open == False
        commit()
        buildTimeline()
    hd.onclick = _cbs9ca_112
    hd.title = "The Camera group holds the camera layer and the effect layers you add. It is always there and cannot be deleted. Click to open or fold it"
    names.appendChild(hd)
    sumRow = el("div", "camlr camhead")
    sumRow.style.height = CAMH + "px"
    lane.appendChild(sumRow)
    @arrow
    def _cbs9ca_113():
        c = V.cam()
        c.open = c.open == False
        commit()
        buildTimeline()
    sumRow.onclick = _cbs9ca_113
    @arrow
    def _cbs9ca_114(e, props, row):
        r = row.getBoundingClientRect()
        t = Math.max(0, (e.clientX - r.left) / pps)
        c = V.cam(True)
        @arrow
        def _cbs9ca_115(pr):
            V.setKey(c, pr, t, V.valueAt(c, pr, t), None, True)
        props.forEach(_cbs9ca_115)
        seek(t)
        commit()
        buildTimeline()
        renderNow()
        renderInspector()
    addAt = _cbs9ca_114
    @arrow
    def _cbs9ca_116(row, pr, k, props):
        d = el("i", "camk" + (" on" if (camKey and (camKey.k == k)) else ""))
        d.style.left = (k.t * pps) + "px"
        d.title = ((V.PROPS[pr].label + " at ") + r2(k.t)) + "s. Drag to move it, Delete removes it"
        @arrow
        def _cbs9ca_117(e):
            e.stopPropagation()
            e.preventDefault()
            c = V.cam(True)
            camKey = {"prop": pr, "k": k, "props": props}
            if sel != "camera":
                sel = "camera"
                renderInspector()
            seek(k.t)
            x0 = e.clientX
            t0 = k.t
            refs = (props or [pr]).map(lambda q: [q, V.kfList(c, q).find(lambda z: Math.abs(z.t - t0) < 1e-6)]).filter(lambda z: z[1])
            moved = False
            @arrow
            def _cbs9ca_118(ev):
                moved = True
                nt = Math.max(0, t0 + ((ev.clientX - x0) / pps))
                js(r"""refs.forEach(([q, kk]) => { kk.t = nt; V.kfList(c, q).sort((a, b) => a.t - b.t); });""")
                buildTimeline()
                renderNow()
            mv = _cbs9ca_118
            @arrow
            def _cbs9ca_119():
                window.removeEventListener("pointermove", mv)
                window.removeEventListener("pointerup", up)
                if moved:
                    commit()
                    renderInspector()
                else:
                    buildTimeline()
            up = _cbs9ca_119
            window.addEventListener("pointermove", mv)
            window.addEventListener("pointerup", up)
            buildTimeline()
        d.onpointerdown = _cbs9ca_117
        row.appendChild(d)
    dot = _cbs9ca_116
    h = CAMH
    # inside the dropdown, like the timeline: first the camera layer itself (a blue bar over the whole video, with its keyframe diamonds), then the effect layers
    if open:
        const nm = el("div", ("tname camlay camcore" + (" sel" if (sel == "camera") else "")) + (" off" if (cam.on == False) else ""))
        nm.title = "The camera layer: move, zoom, turn and filter the whole picture. Click to edit it in Properties"
        nm.appendChild(el("span", "camli", V.icon("video")))
        nm.appendChild(el("span", "", "Camera"))
        const eye0 = el("button", "ib", V.icon("eyeoff" if (cam.on == False) else "eye"))
        eye0.title = "Turn the camera on" if (cam.on == False) else "Turn the camera off"
        @arrow
        def _cbs9ca_120(e):
            e.stopPropagation()
            cam.on = cam.on == False
            commit()
            buildTimeline()
            renderNow()
            renderInspector()
        eye0.onclick = _cbs9ca_120
        nm.appendChild(eye0)
        const lk = el("button", "ib", V.icon("lock"))
        lk.title = "The camera cannot be deleted"
        @arrow
        def _cbs9ca_121(e):
            e.stopPropagation()
            camRefuse()
        lk.onclick = _cbs9ca_121
        nm.appendChild(lk)
        nm.onclick = lambda: select("camera")
        names.appendChild(nm)
        const row = el("div", "trow camtrow")
        @arrow
        def _cbs9ca_122(e):
            if e.target == row:
                select("camera")
        row.onpointerdown = _cbs9ca_122
        const bar = el("div", ("clip camclip core" + (" sel" if (sel == "camera") else "")) + (" off" if (cam.on == False) else ""), "<span>Camera</span><i class=\"edge l\"></i><i class=\"edge r\"></i>")
        bar.style.left = "0px"
        bar.style.width = Math.max(30, cam.dur * pps) + "px"
        const seen = {}
        js(r"""CAMROWS.forEach(([, props]) => V.kfList(cam, props[0]).forEach((k) => { const key = Math.round(k.t * 1000); if (!seen[key]) { seen[key] = 1; const d = el('i', 'camk sum'); d.style.left = k.t * pps + 'px'; d.title = 'A camera keyframe at ' + r2(k.t) + 's'; bar.appendChild(d); } }));""")
        @arrow
        def _cbs9ca_123(e):
            e.stopPropagation()
            r = bar.getBoundingClientRect()
            seek(Math.max(0, Math.min(cam.dur, (e.clientX - r.left) / pps)))
            select("camera")
        bar.onpointerdown = _cbs9ca_123
        row.appendChild(bar)
        lane.appendChild(row)
        h += ROWH
    # camera layers: effects that act on the whole picture, a blue bar each that you can drag and stretch
    if open:
        @arrow
        def _cbs9ca_124(f):
            d = V.FX[f.type]
            if not d:
                return
            id = "cl:" + f.id
            isSel = sel == id
            const nm = el("div", ("tname camlay" + (" sel" if isSel else "")) + (" off" if (f.on == False) else ""))
            nm.title = d.name + " camera layer. Click to edit it, Delete removes it"
            nm.appendChild(el("span", "camli", V.icon(d.icon)))
            nm.appendChild(el("span", "", esc(d.name)))
            eye = el("button", "ib", V.icon("eyeoff" if (f.on == False) else "eye"))
            eye.title = "Turn this camera layer on" if (f.on == False) else "Turn this camera layer off"
            @arrow
            def _cbs9ca_125(e):
                e.stopPropagation()
                f.on = f.on == False
                commit()
                buildTimeline()
                renderNow()
                if sel == id:
                    renderInspector()
            eye.onclick = _cbs9ca_125
            nm.appendChild(eye)
            xb = el("button", "ib", V.icon("x"))
            xb.title = "Remove this camera layer"
            @arrow
            def _cbs9ca_126(e):
                e.stopPropagation()
                removeCamLayer(f)
            xb.onclick = _cbs9ca_126
            nm.appendChild(xb)
            nm.onclick = lambda: select(id)
            names.appendChild(nm)
            const row = el("div", "trow camtrow")
            @arrow
            def _cbs9ca_127(e):
                if e.target == row:
                    select(id)
            row.onpointerdown = _cbs9ca_127
            const bar = el("div", ("clip camclip" + (" sel" if isSel else "")) + (" off" if (f.on == False) else ""), ("<span>" + esc(d.name)) + "</span><i class=\"edge l\" data-edge=\"l\"></i><i class=\"edge r\" data-edge=\"r\"></i>")
            lenOf = lambda: f.len or Math.max(0.2, cam.dur - (f.start or 0))
            bar.style.left = ((f.start or 0) * pps) + "px"
            bar.style.width = Math.max(10, lenOf() * pps) + "px"
            @arrow
            def _cbs9ca_128(e):
                if e.button != 0:
                    return
                e.stopPropagation()
                e.preventDefault()
                if sel != id:
                    sel = id
                    renderInspector()
                edge = e.target.dataset and e.target.dataset.edge
                x0 = e.clientX
                s0 = f.start or 0
                l0 = lenOf()
                moved = False
                @arrow
                def _cbs9ca_129(ev):
                    moved = True
                    dt = (ev.clientX - x0) / pps
                    if edge == "r":
                        f.len = Math.max(0.1, l0 + dt)
                    elif edge == "l":
                        const ns = Math.max(0, Math.min((s0 + l0) - 0.1, s0 + dt))
                        f.len = l0 - (ns - s0)
                        f.start = ns
                    else:
                        f.start = Math.max(0, s0 + dt)
                    f.start = r2(f.start)
                    if f.len:
                        f.len = r2(f.len)
                    buildTimeline()
                    renderNow()
                mv = _cbs9ca_129
                @arrow
                def _cbs9ca_130():
                    window.removeEventListener("pointermove", mv)
                    window.removeEventListener("pointerup", up)
                    if moved:
                        commit()
                        renderInspector()
                    else:
                        buildTimeline()
                up = _cbs9ca_130
                window.addEventListener("pointermove", mv)
                window.addEventListener("pointerup", up)
                buildTimeline()
            bar.onpointerdown = _cbs9ca_128
            row.appendChild(bar)
            lane.appendChild(row)
            h += ROWH
        cam.layers.forEach(_cbs9ca_124)
    return h
# the little menu behind the + on the Camera row: pick an effect and it becomes a camera layer
def camAddMenu(anchor):
    document.querySelectorAll(".camaddmenu").forEach(lambda n: n.remove())
    m = el("div", "camaddmenu")
    r = anchor.getBoundingClientRect()
    m.style.left = Math.max(6, r.left) + "px"
    m.style.top = Math.min(r.bottom + 4, innerHeight - 330) + "px"
    m.appendChild(el("div", "camaddh", "Add a camera layer"))
    @arrow
    def _cbs9ca_131(t):
        d = V.FX[t]
        b = el("button", "", ((V.icon(d.icon) + "<span>") + esc(d.name)) + "</span>")
        b.type = "button"
        b.title = d.desc
        @arrow
        def _cbs9ca_132():
            m.remove()
            c = V.cam()
            c.open = True
            addCamLayer(t)
        b.onclick = _cbs9ca_132
        m.appendChild(b)
    V.camFxTypes().forEach(_cbs9ca_131)
    document.body.appendChild(m)
    @arrow
    def _cbs9ca_133(e):
        if (not m.contains(e.target)) and (e.target != anchor):
            m.remove()
            document.removeEventListener("pointerdown", away, True)
    away = _cbs9ca_133
    setTimeout(lambda: document.addEventListener("pointerdown", away, True), 0)
    js(r"""document.addEventListener('keydown', function k(e) { if (e.key === 'Escape') { m.remove(); document.removeEventListener('keydown', k, true); } }, true);""")
def camRefuse():
    toast("The camera cannot be deleted. Every video has one! Turn it off with its eye if you do not want it")
    t = document.querySelector(".tname.camname")
    if t:
        t.classList.remove("nope")
        js(r"""void t.offsetWidth;""")
        t.classList.add("nope")
def removeCamLayer(f):
    c = V.cam()
    i = c.layers.indexOf(f)
    if i < 0:
        return
    c.layers.splice(i, 1)
    if sel == ("cl:" + f.id):
        sel = "camera"
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
def addCamLayer(type):
    c = V.cam()
    f = V.camLayerNew(type)
    if "at" in f:
        f.at = 0
    f.start = r2(Math.max(0, T))
    c.layers.push(f)
    sel = "cl:" + f.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
    toast(V.FX[type].name + " added as a camera layer. It starts at the playhead and runs to the end: drag its blue bar or edges to change that")
def camLayerInspector(f):
    c = V.cam()
    d = V.FX[f.type]
    rbody.appendChild(el("div", "h", ((V.icon(d.icon) + " ") + esc(d.name)) + " (camera layer)"))
    rbody.appendChild(el("p", "note", "This effect acts on the whole picture, on top of everything the camera sees. Drag its blue bar on the timeline to move it, or drag its edges to change how long it lasts!"))
    back = el("button", "btn", V.icon("video") + "Back to the camera")
    back.type = "button"
    back.onclick = lambda: select("camera")
    rbody.appendChild(back)
    @arrow
    def _cbs9ca_134(x):
        f.start = Math.max(0, x)
        touchC()
        buildTimeline()
    @arrow
    def _cbs9ca_135(x):
        f.len = Math.max(0, x)
        touchC()
        buildTimeline()
    s = sec("Time")
    st = num(r2(f.start or 0), _cbs9ca_134, {"step": 0.1})
    ln = num(r2(f.len or 0), _cbs9ca_135, {"step": 0.1})
    st.classList.add("num")
    ln.classList.add("num")
    s.appendChild(fr("Starts at (s)", st))
    s.appendChild(fr("Lasts (s, 0 = to the end)", ln))
    rbody.appendChild(s)
    rbody.appendChild(fxCard({"fxs": c.layers}, f, c.layers.indexOf(f)))
    rm = el("button", "btn", V.icon("trash") + "Remove this camera layer")
    rm.type = "button"
    rm.onclick = lambda: removeCamLayer(f)
    rbody.appendChild(rm)
def camInspector():
    c = V.cam()
    rbody.appendChild(el("div", "h", V.icon("video") + " camera"))
    rbody.appendChild(el("p", "note", "The camera is a blue layer that is always on the timeline. Open its dropdown there to see its camera layers, and use the + to add one. Move, zoom, turn or filter the camera here, and use the diamond beside a number to keyframe it at the playhead!"))
    on = el("input")
    on.type = "checkbox"
    on.checked = c.on != False
    @arrow
    def _cbs9ca_136():
        c.on = on.checked
        commit()
        buildTimeline()
        renderNow()
    on.onchange = _cbs9ca_136
    rbody.appendChild(fr("Camera on", on))
    pv = el("input")
    pv.type = "checkbox"
    pv.checked = V.camPreview != False
    @arrow
    def _cbs9ca_137():
        V.camPreview = pv.checked
        renderNow()
    pv.onchange = _cbs9ca_137
    rbody.appendChild(fr("Show it here", pv))
    rbody.appendChild(el("p", "note", "Turn \"Show it here\" off to drag things around the picture without the camera moving them. The export always uses the camera!"))
    @arrow
    def _cbs9ca_138(title, list):
        s = sec(title)
        js(r"""list.forEach(([pr, lo, hi]) => s.appendChild(propRow(c, pr, lo, hi)));""")
        rbody.appendChild(s)
    g = _cbs9ca_138
    g("Movement", [["cx", -P().w, P().w], ["cy", -P().h, P().h], ["cz", 0.1, 4], ["cr", -180, 180]])
    g("Filter", [["cb", 0, 2], ["cc", 0, 2], ["cs", 0, 3], ["cbl", 0, 30], ["ch", -180, 180]])
    ls = sec("Camera layers")
    ls.appendChild(el("p", "note", "A camera layer is an effect for the whole picture, like Zoom Punch. Pick one to add it at the playhead!"))
    if c.layers.length:
        const list = el("div", "camlist")
        @arrow
        def _cbs9ca_139(f):
            d = V.FX[f.type]
            if not d:
                return
            b = el("button", "btn" + (" off" if (f.on == False) else ""), V.icon(d.icon) + esc(d.name))
            b.type = "button"
            b.onclick = lambda: select("cl:" + f.id)
            list.appendChild(b)
        c.layers.forEach(_cbs9ca_139)
        ls.appendChild(list)
    grid = el("div", "camadd")
    @arrow
    def _cbs9ca_140(t):
        d = V.FX[t]
        b = el("button", "btn", V.icon(d.icon) + esc(d.name))
        b.type = "button"
        b.title = d.desc
        b.onclick = lambda: addCamLayer(t)
        grid.appendChild(b)
    V.camFxTypes().forEach(_cbs9ca_140)
    ls.appendChild(grid)
    rbody.appendChild(ls)
    rs = el("button", "btn", V.icon("trash") + "Delete the camera")
    rs.type = "button"
    rs.onclick = camRefuse
    rbody.appendChild(rs)
def buildTimeline():
    buildKfPick()
    # keyframes may have just been made or removed, so the focus list is refreshed too
    p = P()
    len = tlLen()
    $("tlinner").style.width = Math.ceil(len * pps) + "px"
    $("tlinner").style.setProperty("--sec", pps + "px")
    # ruler
    ruler.textContent = ""
    steps = [0.1, 0.25, 0.5, 1, 2, 5, 10, 15, 30, 60, 120]
    step = steps.find(lambda s: (s * pps) >= 70) or 120
    minor = step / (5 if (step >= 1) else 2)
    per = Math.round(step / minor)
    cfor let i = 0; (i * minor) <= len; i += 1:
        const t = i * minor
        const major = (i % per) == 0
        const k = el("div", "tick" + ("" if major else " mn"))
        k.style.left = (t * pps) + "px"
        if major:
            k.appendChild(el("b", "", fmt((Math.round(t * 100) / 100) + 1e-6).slice(0, 8 if (step < 1) else 5)))
        ruler.appendChild(k)
    # names + tracks
    @arrow
    def _cbs9ca_141(n):
        if n.id != "tlcorner":
            n.remove()
    Array.from(names.children).forEach(_cbs9ca_141)
    tracksEl.textContent = ""
    camH = buildCameraRows()
    @arrow
    def _cbs9ca_142(tr, ti):
        nm = el("div", "tname")
        nm.dataset.t = ti
        nm.appendChild(el("span", "", esc(tr.name)))
        @arrow
        def _cbs9ca_143(ic, title, f, on):
            b = el("button", "ib" + (" on" if on else ""), V.icon(ic))
            b.title = title
            b.onclick = f
            nm.appendChild(b)
        mk = _cbs9ca_143
        @arrow
        def _cbs9ca_144():
            tr.hidden = not tr.hidden
            commit()
            buildTimeline()
            renderNow()
        mk("eyeoff" if tr.hidden else "eye", "Show this track" if tr.hidden else "Hide this track", _cbs9ca_144, tr.hidden)
        @arrow
        def _cbs9ca_145():
            tr.muted = not tr.muted
            commit()
            buildTimeline()
        mk("mute" if tr.muted else "vol", "Unmute this track" if tr.muted else "Mute this track", _cbs9ca_145, tr.muted)
        @arrow
        def _cbs9ca_146():
            tr.locked = not tr.locked
            commit()
            buildTimeline()
        mk("lock", "Unlock this track" if tr.locked else "Lock this track", _cbs9ca_146, tr.locked)
        @arrow
        def _cbs9ca_147():
            const n = prompt("Track name", tr.name)
            if n:
                tr.name = n
                commit()
                buildTimeline()
        nm.firstChild.ondblclick = _cbs9ca_147
        names.appendChild(nm)
        row = el("div", "trow")
        row.dataset.t = ti
        @arrow
        def _cbs9ca_148(e):
            if e.dataTransfer.types.includes("text/vida-asset"):
                e.preventDefault()
        row.ondragover = _cbs9ca_148
        @arrow
        def _cbs9ca_149(e):
            id = e.dataTransfer.getData("text/vida-asset")
            if not id:
                return
            e.preventDefault()
            x = e.clientX - row.getBoundingClientRect().left
            a = V.assets[id]
            c = V.makeClip(a.type, {"asset": id, "dur": 5 if (a.type == "image") else Math.max(0.2, a.dur or 5), "name": a.name})
            c.start = Math.max(0, x / pps)
            c.track = ti
            p.clips.push(c)
            sel = c.id
            commit()
            buildTimeline()
            renderInspector()
            renderNow()
        row.ondrop = _cbs9ca_149
        p.clips.filter(lambda c: c.track == ti).forEach(lambda c: row.appendChild(clipEl(c)))
        tracksEl.appendChild(row)
    p.tracks.forEach(_cbs9ca_142)
    $("tlinner").style.minHeight = ((28 + camH) + (p.tracks.length * ROWH)) + "px"
    placePlayhead()
# ---------- little audio lines on sound clips: the file is read once for its loudness, then bars are drawn from the part of the sound the clip uses ----------
def peaksOf(a):
    if (not a) or (not a.blob):
        return None
    if a.peaks:
        return a.peaks if a.peaks.data else None
    if a.peaksBusy:
        return None
    a.peaksBusy = True
    @arrow
    async def _cbs9ca_150():
        try:
            const AC = window.OfflineAudioContext or window.webkitOfflineAudioContext
            const ab = await new AC(1, 1, 44100).decodeAudioData(await a.blob.arrayBuffer())
            const ch = ab.getChannelData(0)
            const per = 50
            const n = Math.max(1, Math.ceil(ab.duration * per))
            const size = Math.max(1, Math.floor(ch.length / n))
            const step = Math.max(1, (size / 48) | 0)
            const data = new Float32Array(n)
            let top = 1e-6
            cfor let i = 0; i < n; i += 1:
                let m = 0
                const e = Math.min(ch.length, (i * size) + size)
                cfor let j = i * size; j < e; j += step:
                    const v = Math.abs(ch[j])
                    if v > m:
                        m = v
                data[i] = m
                if m > top:
                    top = m
            cfor let i = 0; i < n; i += 1:
                data[i] = Math.pow(data[i] / top, 0.7)
            # a little lift so quiet parts still show
            a.peaks = {"data": data, "per": per}
        except Exception as e:
            a.peaks = {"none": True}
        a.peaksBusy = False
        buildTimeline()
    _cbs9ca_150()
    return None
def waveEl(c, a):
    const cv = el("canvas", "wave")
    w = Math.max(4, (c.dur * pps) - 24)
    h = ROWH - 8
    dpr = Math.min(2, window.devicePixelRatio or 1)
    pw = Math.min(4096, Math.ceil(w * dpr))
    k = pw / w
    cv.width = pw
    cv.height = Math.ceil(h * dpr)
    g = cv.getContext("2d")
    pk = peaksOf(a)
    gap = Math.max(4, (w / 1800) * 4)
    g.lineCap = "round"
    g.strokeStyle = "#0891b2"
    g.lineWidth = 2 * Math.min(dpr, k)
    cfor let x = 2; x < (w - 1); x += gap:
        let amp
        if pk:
            const t = V.srcTime(c, (x / w) * c.dur)
            const i = Math.floor(t * pk.per)
            amp = pk.data[Math.min(pk.data.length - 1, Math.max(0, i))]
        else:
            amp = 0.18 + (0.1 * Math.sin((x * 0.7) + (c.start * 5)))
        # quiet placeholder bars until the file has been read
        const bh = Math.max(3, amp * (h - 10)) * dpr
        const X = x * k
        const cy = cv.height / 2
        g.beginPath()
        g.moveTo(X, cy - (bh / 2))
        g.lineTo(X, cy + (bh / 2))
        g.stroke()
    return cv
# ---------- the easing graph between two keyframes: from a button on the row, a chip on the clip, or the Graph button above the timeline ----------
@arrow
def _cbs9ca_151(c, prop, tl):
    ks = V.kfList(c, prop)
    cfor let i = 0; i < (ks.length - 1); i += 1:
        if (tl >= (ks[i].t - 1e-6)) and (tl < (ks[i + 1].t - 1e-6)):
            return {"a": ks[i], "b": ks[i + 1]}
    return None
segAt = _cbs9ca_151
def graphAtPlayhead():
    c = selClip()
    if not c:
        return toast("Select a clip that has keyframes first")
    tl = clamp(T - c.start, 0, c.dur)
    found = Object.keys(c.kf or {}).map(lambda pr: {"pr": pr, "s": segAt(c, pr, tl)}).filter(lambda x: x.s)
    if not found.length:
        return toast("Move the playhead between two keyframes first (the orange diamonds)")
    easeDialog(c, found[0].pr, found[0].s.a, found.map(lambda x: {"pr": x.pr, "k": x.s.a}) if (found.length > 1) else None)
$("graphbtn").onclick = graphAtPlayhead
def clipEl(c):
    d = el("div", ("clip " + c.type) + (" sel" if (c.id == sel) else ""))
    d.dataset.id = c.id
    d.style.left = (c.start * pps) + "px"
    d.style.width = Math.max(8, c.dur * pps) + "px"
    a = V.assets[c.asset]
    if a and (c.type == "image"):
        d.style.backgroundImage = ("url(\"" + a.url) + "\")"
    elif a and a.thumb:
        d.style.backgroundImage = ("url(\"" + a.thumb) + "\")"
    if c.type == "audio":
        d.appendChild(waveEl(c, a))
    d.appendChild(el("span", "", esc(c.text.text.split("\n")[0] if (c.type == "text") else (c.name or c.type))))
    d.appendChild(el("i", "edge l"))
    d.appendChild(el("i", "edge r"))
    if c.id == sel:
        @arrow
        def _cbs9ca_152(pr, pi):
            @arrow
            def _cbs9ca_153(k):
                dot = el("i", "kdot" + (" dim" if (kfFocus and (kfFocus != grp(pr))) else ""))
                dot.style.left = (k.t * pps) + "px"
                d.appendChild(dot)
            c.kf[pr].forEach(_cbs9ca_153)
            cfor let i = 0; i < (c.kf[pr].length - 1); i += 1:
                const a0 = c.kf[pr][i]
                const b0 = c.kf[pr][i + 1]
                const wpx = (b0.t - a0.t) * pps
                if wpx < 30:
                    continue
                const ln = el("i", ("ksegline" + (" has" if (a0.ep or (a0.e and (a0.e != "easeInOut"))) else "")) + (" dim" if (kfFocus and (kfFocus != grp(pr))) else ""))
                ln.title = (V.PROPS[pr].label + ": a custom curve is set between these keyframes") if (a0.ep or (a0.e and (a0.e != "easeInOut"))) else ""
                ln.style.left = (a0.t * pps) + "px"
                ln.style.width = wpx + "px"
                d.appendChild(ln)
                # (the little graph buttons that used to sit here are gone: the Graph button and the inspector rows open the curve editor)
        Object.keys(c.kf or {}).forEach(_cbs9ca_152)
    d.addEventListener("pointerdown", lambda e: clipDown(e, c, d))
    return d
# when Snap is on, the playhead also snaps to the start and end of every clip (and to 0); it returns the snapped time and whether it snapped
def snapPlayhead(t):
    if not snapOn:
        return [t, False]
    best = t
    bd = 8 / pps
    hit = False
    @arrow
    def _cbs9ca_154(x):
        dd = Math.abs(x - t)
        if dd < bd:
            bd = dd
            best = x
            hit = True
    [0].concat(*P().clips.map(lambda c: [c.start, c.start + c.dur])).forEach(_cbs9ca_154)
    return [best, hit]
def snapTime(t, skipId, edgeToo):
    if not snapOn:
        return t
    tol = 8 / pps
    best = t
    bd = tol
    cand = [0, T]
    @arrow
    def _cbs9ca_155(c):
        if c.id != skipId:
            cand.push(c.start, c.start + c.dur)
    P().clips.forEach(_cbs9ca_155)
    @arrow
    def _cbs9ca_156(x):
        dd = Math.abs(x - t)
        if dd < bd:
            bd = dd
            best = x
    cand.forEach(_cbs9ca_156)
    return best
def clipDown(e, c, d):
    if e.button != 0:
        return
    e.stopPropagation()
    if P().tracks[c.track].locked:
        select(c.id)
        return
    edge = ("l" if e.target.classList.contains("l") else "r") if e.target.classList.contains("edge") else None
    select(c.id)
    o = {"start": c.start, "dur": c.dur, "in": c.in, "track": c.track}
    x0 = e.clientX
    y0 = e.clientY
    a = V.assets[c.asset]
    maxSrc = (a.dur or 1e9) if (a and (c.type != "image")) else 1e9
    moved = False
    @arrow
    def _cbs9ca_157(ev):
        moved = True
        dt = (ev.clientX - x0) / pps
        if edge == "l":
            let ns = snapTime(o.start + dt, c.id)
            let delta = ns - o.start
            delta = clamp(delta, -o.start, o.dur - 0.1)
            if (c.type == "video") or (c.type == "audio"):
                delta = Math.max(delta, (-o.in) / c.speed) if (c.speed > 0) else delta
            c.start = o.start + delta
            c.dur = o.dur - delta
            c.in = V.srcTime({"in": o.in, "speed": c.speed, "kf": c.kf}, delta)
        elif edge == "r":
            let ne = snapTime((o.start + o.dur) + dt, c.id)
            let nd = Math.max(0.1, ne - o.start)
            if (c.type == "video") or (c.type == "audio"):
                const rate = (V.srcTime(c, o.dur) - c.in) / o.dur
                if rate > 0:
                    nd = Math.min(nd, (maxSrc - o.in) / rate)
            c.dur = nd
        else:
            let ns = Math.max(0, o.start + dt)
            const s1 = snapTime(ns, c.id)
            const s2 = snapTime(ns + o.dur, c.id) - o.dur
            ns = s1 if (Math.abs(s1 - ns) <= Math.abs(s2 - ns)) else s2
            c.start = Math.max(0, ns)
            const rows = tracksEl.getBoundingClientRect()
            const ti = clamp(Math.floor((ev.clientY - rows.top) / ROWH), 0, P().tracks.length - 1)
            if not P().tracks[ti].locked:
                c.track = ti
        buildTimeline()
        updateTime()
        requestRender()
    mv = _cbs9ca_157
    @arrow
    def _cbs9ca_158():
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
        if moved:
            commit()
            renderInspector()
    up = _cbs9ca_158
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
def placePlayhead():
    $("playhead").style.left = (T * pps) + "px"
def followPlayhead():
    x = T * pps
    l = scroll.scrollLeft
    w = scroll.clientWidth
    if x > ((l + w) - 40):
        scroll.scrollLeft = x - 80
    elif x < l:
        scroll.scrollLeft = Math.max(0, x - 80)
@arrow
def _cbs9ca_159():
    names.scrollTop = scroll.scrollTop
scroll.addEventListener("scroll", _cbs9ca_159)
@arrow
def _cbs9ca_160(e):
    pause()
    @arrow
    def _cbs9ca_161(ev):
        r = $("tlinner").getBoundingClientRect()
        t, hit = snapPlayhead((ev.clientX - r.left) / pps)
        $("playhead").classList.toggle("snapped", hit)
        seek(t)
    set = _cbs9ca_161
    set(e)
    @arrow
    def _cbs9ca_162():
        $("playhead").classList.remove("snapped")
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
    mv = lambda ev: set(ev)
    up = _cbs9ca_162
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
ruler.addEventListener("pointerdown", _cbs9ca_160)
@arrow
def _cbs9ca_163(e):
    if e.target.classList.contains("trow"):
        select(None)
        const r = $("tlinner").getBoundingClientRect()
        pause()
        seek(snapPlayhead((e.clientX - r.left) / pps)[0])
tracksEl.addEventListener("pointerdown", _cbs9ca_163)
@arrow
def _cbs9ca_164(e):
    pps = +e.target.value
    buildTimeline()
$("tzoom").oninput = _cbs9ca_164
@arrow
def _cbs9ca_165():
    $("tzoom").value = pps = clamp(pps * 1.3, 10, 400)
    buildTimeline()
$("tzin").onclick = _cbs9ca_165
@arrow
def _cbs9ca_166():
    $("tzoom").value = pps = clamp(pps / 1.3, 10, 400)
    buildTimeline()
$("tzout").onclick = _cbs9ca_166
@arrow
def _cbs9ca_167():
    snapOn = not snapOn
    $("snap").classList.toggle("on", snapOn)
$("snap").onclick = _cbs9ca_167
$("snap").classList.add("on")
@arrow
def _cbs9ca_168():
    autoKey = not autoKey
    $("autokey").classList.toggle("on", autoKey)
    toast("Auto-key is on: changes at the playhead make keyframes" if autoKey else "Auto-key is off")
$("autokey").onclick = _cbs9ca_168
@arrow
def _cbs9ca_169():
    P().tracks.unshift({"id": V.uid(), "name": "Layer " + (P().tracks.length + 1)})
    js(r"""P().clips.forEach((c) => c.track++);""")
    commit()
    buildTimeline()
$("addtrack").onclick = _cbs9ca_169
# split, duplicate, delete
def splitAt():
    pause()
    c = selClip()
    if ((not c) or (T <= (c.start + 0.03))) or (T >= ((c.start + c.dur) - 0.03)):
        c = P().clips.filter(lambda x: (T > (x.start + 0.03)) and (T < ((x.start + x.dur) - 0.03))).sort(lambda a, b: a.track - b.track)[0]
    if not c:
        toast("Put the playhead inside a clip to split it")
        return
    cut = T - c.start
    b = JSON.parse(JSON.stringify(c))
    b.id = V.uid()
    b.start = T
    b.dur = c.dur - cut
    b.in = V.srcTime(c, cut)
    @arrow
    def _cbs9ca_171(pr):
        @arrow
        def _cbs9ca_172(k):
            k.t -= cut
        return b.kf[pr].forEach(_cbs9ca_172)
    Object.keys(b.kf or {}).forEach(_cbs9ca_171)
    c.dur = cut
    c.animOut = "none"
    c.fadeOut = 0
    b.animIn = "none"
    b.fadeIn = 0
    P().clips.push(b)
    sel = b.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
def dupClip():
    c = selClip()
    if not c:
        return
    b = JSON.parse(JSON.stringify(c))
    b.id = V.uid()
    b.start = c.start + c.dur
    b.track = pickTrack(c.type, b.start, b.dur)
    P().clips.push(b)
    sel = b.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
# ---------- copy, cut and paste: the clip is kept in the browser's own storage (with its picture, video or sound), so it can be pasted in this video or in any other one ----------
@arrow
def _cbs9ca_174():
    @arrow
    def _cbs9ca_175(ok, no):
        r = indexedDB.open("vida-clipboard", 1)
        r.onupgradeneeded = lambda: r.result.createObjectStore("kv")
        r.onsuccess = lambda: ok(r.result)
        r.onerror = lambda: no(r.error)
    return new Promise(_cbs9ca_175)
clipDB = _cbs9ca_174
@arrow
def _cbs9ca_179(v):
    @arrow
    def _cbs9ca_181(db):
        @arrow
        def _cbs9ca_182(ok, no):
            t = db.transaction("kv", "readwrite")
            t.objectStore("kv").put(v, "clip")
            t.oncomplete = lambda: ok()
            t.onerror = lambda: no(t.error)
        return new Promise(_cbs9ca_182)
    return clipDB().then(_cbs9ca_181)
clipPut = _cbs9ca_179
@arrow
def _cbs9ca_186():
    @arrow
    def _cbs9ca_188(db):
        @arrow
        def _cbs9ca_189(ok, no):
            q = db.transaction("kv", "readonly").objectStore("kv").get("clip")
            q.onsuccess = lambda: ok(q.result)
            q.onerror = lambda: no(q.error)
        return new Promise(_cbs9ca_189)
    return clipDB().then(_cbs9ca_188)
clipGet = _cbs9ca_186
async def copyClip(cut):
    c = selClip()
    if not c:
        toast("Select a clip first")
        return
    a2 = V.assets[c.asset] if c.asset else None
    rec = {"v": 1, "clip": JSON.parse(JSON.stringify(c)), "asset": {"id": a2.id, "name": a2.name, "type": a2.type, "w": a2.w, "h": a2.h, "dur": a2.dur, "blob": a2.blob} if a2 else None, "from": P().name or "", "at": Date.now()}
    try:
        await clipPut(rec)
    except Exception as e:
        toast("This browser would not keep the copied clip")
        return
    toast((("Cut " if cut else "Copied ") + (c.name or c.type)) + ". Press Ctrl+V to paste it here or in another video")
    if cut:
        delClip()
    refreshPasteBtn()
async def pasteClip():
    rec = None
    try:
        rec = await clipGet()
    except Exception as e:
        # no storage
        pass
    if (not rec) or (not rec.clip):
        toast("Copy a clip first (Ctrl+C)")
        return
    b = JSON.parse(JSON.stringify(rec.clip))
    b.id = V.uid()
    if b.fxs:
        @arrow
        def _cbs9ca_190(f):
            f.id = V.uid()
        b.fxs.forEach(_cbs9ca_190)
    if rec.asset and rec.asset.blob:
        let have = V.assets[rec.asset.id]
        if (not have) or (have.name != rec.asset.name):
            const na = {"id": V.uid(), "name": rec.asset.name, "type": rec.asset.type, "blob": rec.asset.blob, "url": URL.createObjectURL(rec.asset.blob), "w": rec.asset.w, "h": rec.asset.h, "dur": rec.asset.dur}
            V.assets[na.id] = na
            V.store.saveAsset(na)
            if na.type == "video":
                @arrow
                def _cbs9ca_191():
                    renderLeft()
                    buildTimeline()
                thumbOf(na).then(_cbs9ca_191)
            have = na
            renderLeft()
        b.asset = have.id
    elif b.asset:
        toast("The picture or video of that clip is not available here")
        return
    b.start = Math.max(0, T)
    b.track = pickTrack(b.type, b.start, b.dur)
    P().clips.push(b)
    sel = b.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
    toast(("Pasted " + (b.name or b.type)) + " at the playhead")
@arrow
def _cbs9ca_192():
    @arrow
    def _cbs9ca_193(r):
        const pb = document.getElementById("paste")
        if pb:
            pb.disabled = not (r and r.clip)
            pb.title = (("Paste " + (r.clip.name or r.clip.type)) + " at the playhead (Ctrl+V)") if (r and r.clip) else "Nothing copied yet (select a clip and press Ctrl+C)"
    @arrow
    def _cbs9ca_194():
        pass
    clipGet().then(_cbs9ca_193).catch(_cbs9ca_194)
refreshPasteBtn = _cbs9ca_192
def delClip():
    c = selClip()
    if not c:
        return
    V.dropMedia(c.id)
    P().clips = P().clips.filter(lambda x: x.id != c.id)
    sel = None
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
$("split").onclick = splitAt
$("dup").onclick = dupClip
$("del").onclick = delClip
V.ICONS.paste = "<path d=\"M9 4h6v3H9zM7 6H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-1\"/><path d=\"M9 13h6M9 17h4\"/>"
V.ICONS.cut = "<circle cx=\"6\" cy=\"6\" r=\"2.6\"/><circle cx=\"6\" cy=\"18\" r=\"2.6\"/><path d=\"M8.2 7.6L20 17M8.2 16.4L20 7\"/>"
js(r"""{ const cb = $('copy'), cu = $('cut'), pb = $('paste'); cb.innerHTML = V.icon('copy'); cu.innerHTML = V.icon('cut'); pb.innerHTML = V.icon('paste'); cb.onclick = () => copyClip(false); cu.onclick = () => copyClip(true); pb.onclick = pasteClip; refreshPasteBtn(); addEventListener('focus', refreshPasteBtn); }""")
# the timeline height
@arrow
def _cbs9ca_195(e):
    h0 = $("timeline").getBoundingClientRect().height
    y0 = e.clientY
    @arrow
    def _cbs9ca_196(ev):
        document.documentElement.style.setProperty("--tlh", clamp((h0 + (y0 - ev.clientY)) + 18, 150, innerHeight - 260) + "px")
        sizeStage()
        drawOverlay()
    mv = _cbs9ca_196
    @arrow
    def _cbs9ca_197():
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
    up = _cbs9ca_197
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
$("vsplit").addEventListener("pointerdown", _cbs9ca_195)
# ---------- the inspector ----------
rbody = $("rbody")
valueRefs = []
def fr(label, ctl):
    r = el("div", "fr")
    r.appendChild(el("label", "", label))
    r.appendChild(ctl)
    return r
def num(v, f, o):
    o = o or {}
    i = el("input")
    i.type = "number"
    i.value = v
    if o.step:
        i.step = o.step
    if o.min != None:
        i.min = o.min
    if o.max != None:
        i.max = o.max
    @arrow
    def _cbs9ca_198():
        x = parseFloat(i.value)
        if isFinite(x):
            f(x)
    i.addEventListener("input", _cbs9ca_198)
    return i
def sld(v, lo, hi, step, f):
    i = el("input")
    i.type = "range"
    i.min = lo
    i.max = hi
    i.step = step
    i.value = v
    i.addEventListener("input", lambda: f(parseFloat(i.value)))
    return i
def sel2(list, v, f):
    s = el("select")
    @arrow
    def _cbs9ca_199(o):
        op = el("option", "", esc(o[1]))
        op.value = o[0]
        if o[0] == v:
            op.selected = True
        s.appendChild(op)
    list.forEach(_cbs9ca_199)
    s.onchange = lambda: f(s.value)
    return s
@arrow
def _cbs9ca_200():
    renderNow()
    commitSoon()
touchC = _cbs9ca_200
# a Media value: the same diamond and easing button as the Transform values
def mediaRow(c, prop, o):
    def_ = V.PROPS[prop]
    log = not (not def_.log)
    now = lambda: clamp(T - c.start, 0, c.dur)
    ctl = el("div", "ctl")
    diamond = el("button", "kf", V.icon("key"))
    gbtn = el("button", "eseg", V.icon("curve"))
    lg = lambda hz: Math.log(hz / V.FILTER_MIN) / Math.log(V.FILTER_MAX / V.FILTER_MIN)
    hz = lambda t: Math.round(V.FILTER_MIN * Math.pow(V.FILTER_MAX / V.FILTER_MIN, t))
    let n = None
    sl = None
    @arrow
    def _cbs9ca_201(v):
        if (not n) or (document.activeElement == n):
            return
        n.value = r2(v) if (not log) else ("Off" if ((v <= V.FILTER_MIN) if (prop == "hp") else (v >= V.FILTER_MAX)) else (((Math.round(v / 100) / 10) + " kHz") if (v >= 1000) else (Math.round(v) + " Hz")))
    show = _cbs9ca_201
    def setDiamond():
        t = now()
        gbtn.style.display = "" if segAt(c, prop, t) else "none"
        diamond.classList.toggle("has", V.kfList(c, prop).length > 0)
        diamond.classList.toggle("on", not (not V.keyAt(c, prop, t)))
    @arrow
    def _cbs9ca_202(v):
        setProp(c, prop, v)
        if prop == "speed":
            buildTimeline()
        touchC()
        setDiamond()
        refreshKeyList()
    put = _cbs9ca_202
    @arrow
    def _cbs9ca_203():
        v = V.valueAt(c, prop, now())
        sl.value = lg(v) if log else v
        show(v)
        setDiamond()
    update = _cbs9ca_203
    @arrow
    def _cbs9ca_204(t):
        v = hz(t)
        put(v)
        show(v)
    @arrow
    def _cbs9ca_205(x):
        put(x)
        show(x)
    sl = sld(0, 0, 1, 0.005, _cbs9ca_204) if log else sld(0, o.lo, o.hi, def_.step, _cbs9ca_205)
    if log:
        n = el("input")
        n.type = "text"
        n.readOnly = True
    elif o.box:
        @arrow
        def _cbs9ca_206(x):
            v = clamp(x, o.min, o.max)
            if (prop == "speed") and (v > 0):
                v = Math.max(0.05, v)
            put(v)
            sl.value = v
        n = num(0, _cbs9ca_206, {"step": def_.step})
    gbtn.title = "Easing graph between these two keyframes"
    @arrow
    def _cbs9ca_207():
        g = segAt(c, prop, now())
        if g:
            easeDialog(c, prop, g.a)
    gbtn.onclick = _cbs9ca_207
    diamond.title = ("Keyframe: " + def_.label) + " at the playhead"
    @arrow
    def _cbs9ca_208():
        t = now()
        ex = V.keyAt(c, prop, t)
        if ex:
            V.delKey(c, prop, ex)
        else:
            V.setKey(c, prop, t, V.valueAt(c, prop, t))
        update()
        touchC()
        buildTimeline()
        refreshKeyList()
    diamond.onclick = _cbs9ca_208
    ctl.append(gbtn, diamond, sl)
    if n:
        n.classList.add("num")
        ctl.appendChild(n)
    update()
    valueRefs.push(update)
    return fr(def_.label, ctl)
def propRow(c, prop, lo, hi):
    def_ = V.PROPS[prop]
    tl = clamp(T - c.start, 0, c.dur)
    ctl = el("div", "ctl")
    diamond = el("button", "kf", V.icon("key"))
    has = V.kfList(c, prop).length > 0
    @arrow
    def _cbs9ca_209(x):
        setProp(c, prop, x)
        sl.value = x
        touchC()
        setDiamond()
        refreshKeyList()
    @arrow
    def _cbs9ca_210(x):
        setProp(c, prop, x)
        n.value = r2(x)
        touchC()
        setDiamond()
        refreshKeyList()
    v = V.valueAt(c, prop, tl)
    const n = num(r2(v), _cbs9ca_209, {"step": def_.step})
    sl = sld(v, lo, hi, def_.step, _cbs9ca_210)
    n.classList.add("num")
    gbtn = el("button", "eseg", V.icon("curve"))
    gbtn.title = "Easing graph between these two keyframes"
    @arrow
    def _cbs9ca_211():
        s = segAt(c, prop, clamp(T - c.start, 0, c.dur))
        if s:
            easeDialog(c, prop, s.a)
    gbtn.onclick = _cbs9ca_211
    def setDiamond():
        sg = segAt(c, prop, clamp(T - c.start, 0, c.dur))
        gbtn.style.display = "" if sg else "none"
        t = clamp(T - c.start, 0, c.dur)
        diamond.classList.toggle("has", V.kfList(c, prop).length > 0)
        diamond.classList.toggle("on", not (not V.keyAt(c, prop, t)))
    diamond.title = ("Keyframe: " + def_.label) + " at the playhead"
    setDiamond()
    @arrow
    def _cbs9ca_212():
        t = clamp(T - c.start, 0, c.dur)
        ex = V.keyAt(c, prop, t)
        if ex:
            V.delKey(c, prop, ex)
        else:
            V.setKey(c, prop, t, V.valueAt(c, prop, t))
        setDiamond()
        valueRefs.forEach(lambda f: f())
        touchC()
        buildTimeline()
        refreshKeyList()
    diamond.onclick = _cbs9ca_212
    ctl.append(gbtn, diamond, sl, n)
    @arrow
    def _cbs9ca_213():
        t = clamp(T - c.start, 0, c.dur)
        x = V.valueAt(c, prop, t)
        if document.activeElement != n:
            n.value = r2(x)
        sl.value = x
        setDiamond()
    valueRefs.push(_cbs9ca_213)
    return fr(def_.label, ctl)
# ---------- crop: cut away the edges of a picture or video (sliders, ready-made shapes, or drag the edges on the canvas) ----------
def cropSection(c):
    js(r"""const s = sec('Crop'), cr = () => c.crop || (c.crop = { l: 0, t: 0, r: 0, b: 0 });""")
    declare s, cr
    on = V.cropEdit == c.id
    tb = el("button", "btn" + (" on" if on else ""), "Done cropping" if on else "Crop on the picture")
    tb.type = "button"
    @arrow
    def _cbs9ca_214():
        V.cropEdit = None if on else c.id
        renderInspector()
        drawOverlay()
        renderNow()
    tb.onclick = _cbs9ca_214
    s.appendChild(fr("Edges", tb))
    rows = {}
    js(r"""[['l', 'Left'], ['t', 'Top'], ['r', 'Right'], ['b', 'Bottom']].forEach(([k, label]) => {
      const w = el('div', 'ctl'), n = el('input'); n.type = 'text'; n.className = 'num'; n.readOnly = true; const show = () => { n.value = Math.round((c.crop && c.crop[k] || 0) * 100) + '%'; };
      const sl = sld((c.crop && c.crop[k]) || 0, 0, 0.9, 0.005, (v) => { const k2 = cr(); k2[k] = v; const tot = k === 'l' || k === 'r' ? k2.l + k2.r : k2.t + k2.b; if (tot > 0.95) { k2[k] = v - (tot - 0.95); sl.value = k2[k]; } show(); touchC(); drawOverlay(); });
      rows[k] = { sl: sl, show: show }; w.appendChild(sl); show(); w.appendChild(n); s.appendChild(fr(label, w));
    });""")
    @arrow
    def _cbs9ca_215():
        @arrow
        def _cbs9ca_216(k):
            rows[k].sl.value = (c.crop and c.crop[k]) or 0
            rows[k].show()
        Object.keys(rows).forEach(_cbs9ca_216)
        touchC()
        drawOverlay()
    sync = _cbs9ca_215
    asp = el("div", "ctl")
    asp.style.cssText = "flex-wrap:wrap;gap:4px"
    js(r"""[['Free', null], ['1:1', 1], ['16:9', 16 / 9], ['9:16', 9 / 16], ['4:3', 4 / 3], ['3:4', 3 / 4]].forEach(([label, A]) => {
      const b = el('button', 'btn', label); b.type = 'button'; b.title = A ? 'Crop to ' + label + ', in the middle' : 'Remove the crop';
      b.onclick = () => {
        if (!A) { c.crop = null; } else { const z = V.sizeOf(c), F = z.w / z.h, k = cr(); k.l = k.r = k.t = k.b = 0; if (A > F) { k.t = k.b = (1 - F / A) / 2; } else { k.l = k.r = (1 - A / F) / 2; } }
        sync();
      };
      asp.appendChild(b);
    });""")
    s.appendChild(fr("Shape", asp))
    rbody.appendChild(s)
def sec(t):
    d = el("div", "sec")
    d.appendChild(el("div", "h", t))
    return d
def renderInspector():
    valueRefs = []
    rbody.textContent = ""
    if sel == "camera":
        camInspector()
        return
    if sel and sel.startsWith("cl:"):
        const lf = V.cam().layers.find(lambda q: ("cl:" + q.id) == sel)
        if lf:
            camLayerInspector(lf)
            return
        sel = "camera"
        buildTimeline()
        camInspector()
        return
    c = selClip()
    if not c:
        const p = P()
        rbody.appendChild(el("div", "h", "Project"))
        rbody.appendChild(el("p", "note", "Nothing is selected. Click a clip on the timeline or an object in the preview to edit it."))
        rbody.appendChild(fr("Size", el("span", "dim", (p.w + " × ") + p.h)))
        rbody.appendChild(fr("Frame rate", el("span", "dim", p.fps + " fps")))
        rbody.appendChild(fr("Length", el("span", "dim", fmt(V.endTime()))))
        const b = el("button", "btn", V.icon("size") + "Canvas settings")
        b.onclick = canvasDialog
        rbody.appendChild(b)
        rbody.appendChild(el("div", "h", "Shortcuts"))
        rbody.appendChild(el("p", "note", "Space play or pause. S split at the playhead. Left and Right step a frame (hold Shift for a second). Delete removes the clip. Ctrl+D duplicates. Ctrl+C, Ctrl+X and Ctrl+V copy, cut and paste a clip, even into another video. Ctrl+Z undoes. In the preview, drag to move, use the corners to scale and the orange dot to rotate. To look around: H is the Hand tool, the wheel or a two finger swipe moves the view, Ctrl and the wheel zoom to the pointer, + and - zoom, 0 fits, 1 is actual size, F zooms to the picked clip, and clicking the pixel numbers jumps to any spot."))
        return
    nameRow = el("div", "h", ((V.icon("solid" if (c.type == "solid") else c.type) + " ") + esc(c.type)) + " clip")
    nameRow.style.display = "flex"
    nameRow.style.gap = "6px"
    nameRow.style.alignItems = "center"
    rbody.appendChild(nameRow)
    if c.type != "audio":
        rbody.appendChild(el("div", "h", "Transform"))
        rbody.appendChild(propRow(c, "x", -P().w, P().w * 2))
        rbody.appendChild(propRow(c, "y", -P().h, P().h * 2))
        rbody.appendChild(propRow(c, "sc", 0, 4))
        rbody.appendChild(propRow(c, "sx", 0, 4))
        rbody.appendChild(propRow(c, "sy", 0, 4))
        if c.type == "shape":
            rbody.appendChild(propRow(c, "w", 2, 1600))
            rbody.appendChild(propRow(c, "h", 2, 1600))
        rbody.appendChild(propRow(c, "rot", -360, 360))
        rbody.appendChild(propRow(c, "op", 0, 1))
        const ak = el("p", "note", "The orange diamond makes a keyframe at the playhead. Move the playhead, change a value, and Vida animates between the keyframes.")
        rbody.appendChild(ak)
    # type-specific
    if c.type == "text":
        textSection(c)
    elif c.type == "shape":
        shapeSection(c)
    elif c.type == "solid":
        const s = sec("Color")
        const i = el("input")
        i.type = "color"
        i.value = c.color or "#22d3ee"
        @arrow
        def _cbs9ca_217():
            c.color = i.value
            touchC()
        i.oninput = _cbs9ca_217
        s.appendChild(fr("Fill", i))
        rbody.appendChild(s)
    else:
        const s = sec("Sound" if (c.type == "audio") else "Media")
        s.appendChild(mediaRow(c, "speed", {"lo": 0, "hi": 4, "box": True, "min": 0, "max": 8}))
        # high-pass (cuts the low rumble) and low-pass (cuts the hiss and the highs); the slider is spaced by pitch, so the middle feels even
        if c.type != "image":
            s.appendChild(mediaRow(c, "hp", {}))
            s.appendChild(mediaRow(c, "lp", {}))
            s.appendChild(mediaRow(c, "vol", {"lo": 0, "hi": 2, "box": True, "min": 0, "max": 2}))
        if c.type != "audio":
            s.appendChild(mediaRow(c, "round", {"lo": 0, "hi": 300}))
        rbody.appendChild(s)
    if (c.type == "image") or (c.type == "video"):
        cropSection(c)
    if c.type != "audio":
        const an = sec("Animation")
        @arrow
        def _cbs9ca_218(v):
            c.animIn = v
            touchC()
        an.appendChild(fr("Intro", sel2(V.ANIMS, c.animIn, _cbs9ca_218)))
        @arrow
        def _cbs9ca_219(v):
            c.animOut = v
            touchC()
        an.appendChild(fr("Outro", sel2(V.ANIMS, c.animOut, _cbs9ca_219)))
        @arrow
        def _cbs9ca_220(v):
            c.loopAnim = v
            touchC()
        an.appendChild(fr("Loop", sel2(V.LOOPS, c.loopAnim, _cbs9ca_220)))
        @arrow
        def _cbs9ca_221(v):
            c.animDur = v
            touchC()
        an.appendChild(fr("Speed of intro", sld(c.animDur, 0.1, 2.5, 0.05, _cbs9ca_221)))
        rbody.appendChild(an)
    if c.type != "audio":
        fxSection(c)
    fd = sec("Fades")
    @arrow
    def _cbs9ca_222(v):
        c.fadeIn = v
        touchC()
    fd.appendChild(fr("Fade in", sld(c.fadeIn, 0, Math.min(5, c.dur), 0.05, _cbs9ca_222)))
    @arrow
    def _cbs9ca_223(v):
        c.fadeOut = v
        touchC()
    fd.appendChild(fr("Fade out", sld(c.fadeOut, 0, Math.min(5, c.dur), 0.05, _cbs9ca_223)))
    rbody.appendChild(fd)
    if c.type != "audio":
        const fx = sec("Color and blur")
        js(r"""V.FXKEYS.forEach(([, k, lo, hi]) => fx.appendChild(mediaRow(c, 'fx_' + k, { lo: lo, hi: hi })));""")
        @arrow
        def _cbs9ca_224(v):
            c.blend = v
            touchC()
        fx.appendChild(fr("Blend", sel2([["source-over", "Normal"], ["screen", "Screen"], ["multiply", "Multiply"], ["overlay", "Overlay"], ["lighter", "Add"], ["difference", "Difference"], ["hard-light", "Hard light"]], c.blend, _cbs9ca_224)))
        const rs = el("button", "btn", "Reset effects")
        @arrow
        def _cbs9ca_225():
            c.fx = V.defaultFx()
            c.blend = "source-over"
            @arrow
            def _cbs9ca_226(f):
                if c.kf:
                    del c.kf["fx_" + f[1]]
            V.FXKEYS.forEach(_cbs9ca_226)
            buildTimeline()
            touchC()
            renderInspector()
        rs.onclick = _cbs9ca_225
        fx.appendChild(rs)
        rbody.appendChild(fx)
    tm = sec("Timing")
    @arrow
    def _cbs9ca_227(x):
        c.start = Math.max(0, x)
        buildTimeline()
        touchC()
    tm.appendChild(fr("Starts at", num(r2(c.start), _cbs9ca_227, {"step": 0.1})))
    @arrow
    def _cbs9ca_228(x):
        c.dur = Math.max(0.1, x)
        buildTimeline()
        touchC()
    tm.appendChild(fr("Length", num(r2(c.dur), _cbs9ca_228, {"step": 0.1})))
    rbody.appendChild(tm)
    kfs = sec("Keyframes")
    kfs.id = "kfsec"
    rbody.appendChild(kfs)
    refreshKeyList()
def refreshKeyList():
    s = document.getElementById("kfsec")
    c = selClip()
    if (not s) or (not c):
        return
    Array.from(s.querySelectorAll(".kfrow, .note")).forEach(lambda n: n.remove())
    any = False
    @arrow
    def _cbs9ca_234(pr):
        @arrow
        def _cbs9ca_235(k):
            any = True
            r = el("div", "kfrow kfc")
            hd = el("div", "kfh")
            bd = el("div", "kfb")
            hd.appendChild(el("b", "kfn", V.PROPS[pr].label.replace("Position ", "")))
            @arrow
            def _cbs9ca_236(x):
                tw = V.twinKey(c, pr, k)
                nt = Math.max(0, x - c.start)
                k.t = nt
                c.kf[pr].sort(lambda a, b: a.t - b.t)
                if tw:
                    tw.t = nt
                    c.kf[V.TWIN[pr]].sort(lambda a, b: a.t - b.t)
                buildTimeline()
                touchC()
            tn = num(r2(k.t + c.start), _cbs9ca_236, {"step": 0.05})
            tn.style.height = "26px"
            tn.style.width = "62px"
            tw2 = el("span", "kft")
            tw2.append(el("i", "", "at"), tn, el("i", "", "s"))
            hd.appendChild(el("span", "sp"))
            hd.appendChild(tw2)
            x = el("button", "x", V.icon("x"))
            x.title = "Delete this keyframe"
            @arrow
            def _cbs9ca_237():
                V.delKey(c, pr, k)
                buildTimeline()
                touchC()
                renderInspector()
            x.onclick = _cbs9ca_237
            hd.appendChild(x)
            @arrow
            def _cbs9ca_238(x2):
                k.v = x2
                touchC()
            vn = num(r2(k.v), _cbs9ca_238, {"step": V.PROPS[pr].step})
            vn.style.height = "32px"
            vn.title = "Value at this keyframe"
            gb = el("button", "egb")
            gb.title = "Open the easing graph"
            gb.appendChild(miniCurve(k))
            gb.onclick = lambda: easeDialog(c, pr, k)
            bd.appendChild(vn)
            @arrow
            def _cbs9ca_239(e):
                k.e = e
                tw = V.twinKey(c, pr, k)
                if tw:
                    tw.e = e
                    tw.ep = JSON.parse(JSON.stringify(k.ep)) if k.ep else None
                gb.replaceChildren(miniCurve(k))
                touchC()
            bd.appendChild(easePick(k.e, _cbs9ca_239))
            bd.appendChild(gb)
            r.appendChild(hd)
            r.appendChild(bd)
            s.appendChild(r)
        return c.kf[pr].forEach(_cbs9ca_235)
    Object.keys(c.kf or {}).forEach(_cbs9ca_234)
    if not any:
        s.appendChild(el("p", "note", "No keyframes yet. Click an orange diamond next to a value."))
def refreshInspectorValues(force):
    if (((not force) and document.activeElement) and regex("INPUT|SELECT|TEXTAREA", "").test(document.activeElement.tagName)) and rbody.contains(document.activeElement):
        valueRefs.forEach(lambda f: f())
        return
    valueRefs.forEach(lambda f: f())
# ---------- gradient fill for text and shapes (with optional movement) ----------
def gradBlock(host, o, seedA, seedB):
    wrap = el("div", "gradbox")
    host.appendChild(wrap)
    @arrow
    def _cbs9ca_240():
        wrap.textContent = ""
        g = o.grad
        on = not (not (g and g.on))
        tg = el("button", "btn sm gradtg" + (" on" if on else ""), V.icon("gradient") + ("Gradient fill is on" if on else "Gradient fill"))
        tg.type = "button"
        tg.title = "Fill with a gradient instead of one color"
        @arrow
        def _cbs9ca_241():
            if not o.grad:
                o.grad = V.defaultGrad(seedA(), seedB())
            else:
                o.grad.on = not o.grad.on
            touchC()
            draw()
        tg.onclick = _cbs9ca_241
        wrap.appendChild(tg)
        if not on:
            return
        const cv = el("canvas", "gradprev")
        cv.width = 240
        cv.height = 34
        wrap.appendChild(cv)
        const cx = cv.getContext("2d")
        t0 = performance.now()
        @arrow
        def _cbs9ca_242():
            if not cv.isConnected:
                return
            cx.clearRect(0, 0, 240, 34)
            cx.save()
            cx.translate(120, 17)
            cx.fillStyle = V.gradient(cx, g, 240, 34, (performance.now() - t0) / 1000)
            cx.fillRect(-120, -17, 240, 34)
            cx.restore()
            requestAnimationFrame(tick)
        const tick = _cbs9ca_242
        tick()
        pr = el("div", "gradpre")
        js(r"""V.GRAD_PRESETS.forEach(([n, st]) => { const b = el('button', ''); b.type = 'button'; b.title = n; b.setAttribute('aria-label', n); b.style.background = 'linear-gradient(90deg,' + st.map((q) => q[1] + ' ' + Math.round(q[0] * 100) + '%').join(',') + ')'; b.onclick = () => { g.stops = st.map((q) => q.slice()); touchC(); draw(); }; pr.appendChild(b); });""")
        wrap.appendChild(pr)
        @arrow
        def _cbs9ca_243(v):
            g.type = v
            touchC()
            draw()
        wrap.appendChild(fr("Shape", sel2([["linear", "Straight line"], ["radial", "Circle from the middle"]], g.type or "linear", _cbs9ca_243)))
        if (g.type or "linear") == "linear":
            @arrow
            def _cbs9ca_244(v):
                g.angle = v
                touchC()
            wrap.appendChild(fr("Angle", sld(g.angle or 0, 0, 360, 1, _cbs9ca_244)))
        stopsEl = el("div", "gradstops")
        @arrow
        def _cbs9ca_245(q, i):
            row = el("div", "gradstop")
            ci = el("input")
            ci.type = "color"
            ci.value = q[1] if regex("^#[0-9a-f]{6}$", "i").test(q[1]) else "#ffffff"
            @arrow
            def _cbs9ca_246():
                q[1] = ci.value
                touchC()
            ci.oninput = _cbs9ca_246
            @arrow
            def _cbs9ca_247(v):
                q[0] = v
                touchC()
            ps = sld(q[0], 0, 1, 0.01, _cbs9ca_247)
            ps.title = "Where this color sits"
            rm = el("button", "btn sm", V.icon("trash"))
            rm.type = "button"
            rm.title = "Remove this color"
            rm.disabled = g.stops.length <= 2
            @arrow
            def _cbs9ca_248():
                g.stops.splice(i, 1)
                touchC()
                draw()
            rm.onclick = _cbs9ca_248
            row.append(ci, ps, rm)
            stopsEl.appendChild(row)
        g.stops.forEach(_cbs9ca_245)
        wrap.appendChild(stopsEl)
        add = el("button", "btn sm", V.icon("plus") + "Add a color")
        add.type = "button"
        add.disabled = g.stops.length >= 6
        @arrow
        def _cbs9ca_249():
            l = g.stops[g.stops.length - 1]
            g.stops.push([1, l[1]])
            @arrow
            def _cbs9ca_250(q, i):
                q[0] = i / (g.stops.length - 1)
            g.stops.forEach(_cbs9ca_250)
            touchC()
            draw()
        add.onclick = _cbs9ca_249
        wrap.appendChild(add)
        @arrow
        def _cbs9ca_251(v):
            g.anim = v
            touchC()
            draw()
        wrap.appendChild(fr("Movement", sel2(V.GRAD_ANIMS, g.anim or "none", _cbs9ca_251)))
        if g.anim and (g.anim != "none"):
            @arrow
            def _cbs9ca_252(v):
                g.speed = v
                touchC()
            wrap.appendChild(fr("Speed", sld(0.5 if (g.speed == None) else g.speed, 0.05, 3, 0.05, _cbs9ca_252)))
            wrap.appendChild(el("p", "note", "The moving gradient plays with the video and is in the export. The strip above shows how it moves!"))
    draw = _cbs9ca_240
    draw()
def textSection(c):
    t = c.text
    s = sec("Text")
    ta = el("textarea")
    ta.value = t.text
    @arrow
    def _cbs9ca_253():
        t.text = ta.value
        buildTimeline()
        touchC()
    ta.oninput = _cbs9ca_253
    s.appendChild(fr("Words", ta))
    kdb = el("input")
    kdb.type = "checkbox"
    kdb.checked = not (not t.kd)
    @arrow
    def _cbs9ca_254():
        t.kd = kdb.checked
        touchC()
    kdb.onchange = _cbs9ca_254
    s.appendChild(fr("Keydown", kdb))
    if t.kd:
        s.appendChild(el("p", "note", "Write Keydown in Words: **bold**, #R#highlight#, =B=gel orb=B=, # Big title and more. It is drawn with the real Keydown styles."))
    @arrow
    def _cbs9ca_255():
        w = el("div", "ctl")
        @arrow
        def _cbs9ca_256(v):
            t.font = v
            touchC()
        w.appendChild(sel2(V.FONTS.map(lambda f: [f[0], f[0]]), t.font, _cbs9ca_256))
        fb = el("button", "btn sm", "Fonts…")
        fb.type = "button"
        fb.title = "Add your own fonts"
        fb.onclick = lambda: RadiiFonts.dialog()
        w.appendChild(fb)
        return w
    s.appendChild(fr("Font", _cbs9ca_255()))
    @arrow
    def _cbs9ca_257():
        w = el("div", "ctl")
        @arrow
        def _cbs9ca_258(x):
            t.size = clamp(x, 6, 600)
            touchC()
        const n = num(t.size, _cbs9ca_258)
        @arrow
        def _cbs9ca_259(x):
            t.size = x
            n.value = x
            touchC()
        w.appendChild(sld(t.size, 12, 400, 1, _cbs9ca_259))
        n.classList.add("num")
        w.appendChild(n)
        return w
    s.appendChild(fr("Size", _cbs9ca_257()))
    col = el("input")
    col.type = "color"
    col.value = t.color if regex("^#", "").test(t.color) else "#ffffff"
    @arrow
    def _cbs9ca_260():
        t.color = col.value
        touchC()
    col.oninput = _cbs9ca_260
    s.appendChild(fr("Color", col))
    if t.kd:
        s.appendChild(el("p", "note", "Gradient fills work on plain text. Turn Keydown off to use one!"))
    else:
        gradBlock(s, t, lambda: t.color, lambda: "#ff8a1f")
    st = el("div", "seg")
    js(r"""[['bold', 'B'], ['italic', 'I']].forEach(([k, l]) => { const b = el('button', t[k] ? 'on' : '', l); b.style.fontWeight = k === 'bold' ? 900 : 600; if (k === 'italic') b.style.fontStyle = 'italic'; b.onclick = () => { t[k] = !t[k]; b.classList.toggle('on', t[k]); touchC(); }; st.appendChild(b); });""")
    @arrow
    def _cbs9ca_261(a):
        b = el("button", "on" if (t.align == a) else "", a[0].toUpperCase())
        b.title = "Align " + a
        @arrow
        def _cbs9ca_262():
            t.align = a
            @arrow
            def _cbs9ca_263(x):
                if x.title and x.title.startsWith("Align"):
                    x.classList.toggle("on", x == b)
            Array.from(st.children).forEach(_cbs9ca_263)
            touchC()
        b.onclick = _cbs9ca_262
        st.appendChild(b)
    ["left", "center", "right"].forEach(_cbs9ca_261)
    s.appendChild(fr("Style", st))
    @arrow
    def _cbs9ca_264(v):
        t.spacing = v
        touchC()
    s.appendChild(fr("Spacing", sld(t.spacing or 0, -5, 40, 0.5, _cbs9ca_264)))
    @arrow
    def _cbs9ca_265(v):
        t.stroke = v
        touchC()
    s.appendChild(fr("Outline", sld(t.stroke, 0, 30, 0.5, _cbs9ca_265)))
    sc = el("input")
    sc.type = "color"
    sc.value = t.strokeColor
    @arrow
    def _cbs9ca_266():
        t.strokeColor = sc.value
        touchC()
    sc.oninput = _cbs9ca_266
    s.appendChild(fr("Outline color", sc))
    @arrow
    def _cbs9ca_267(v):
        t.shadow = v
        touchC()
    s.appendChild(fr("Shadow", sld(t.shadow, 0, 60, 1, _cbs9ca_267)))
    bgOn = el("input")
    bgOn.type = "checkbox"
    bgOn.checked = not (not t.bg)
    bgc = el("input")
    bgc.type = "color"
    bgc.value = t.bg if regex("^#", "").test(t.bg) else "#000000"
    bgw = el("div", "ctl")
    bgw.append(bgOn, bgc)
    @arrow
    def _cbs9ca_268():
        t.bg = bgc.value if bgOn.checked else ""
        touchC()
    bgOn.onchange = _cbs9ca_268
    @arrow
    def _cbs9ca_269():
        if bgOn.checked:
            t.bg = bgc.value
            touchC()
    bgc.oninput = _cbs9ca_269
    s.appendChild(fr("Box", bgw))
    rbody.appendChild(s)
def shapeSection(c):
    s0 = c.shape
    s = sec("Shape")
    @arrow
    def _cbs9ca_270(v):
        s0.kind = v
        touchC()
    s.appendChild(fr("Kind", sel2([["rect", "Rectangle"], ["circle", "Circle"], ["tri", "Triangle"], ["star", "Star"], ["heart", "Heart"], ["arrow", "Arrow"], ["line", "Line"]], s0.kind, _cbs9ca_270)))
    f1 = el("input")
    f1.type = "color"
    f1.value = s0.fill if regex("^#", "").test(s0.fill) else "#22d3ee"
    @arrow
    def _cbs9ca_271():
        s0.fill = f1.value
        touchC()
    f1.oninput = _cbs9ca_271
    f2 = el("input")
    f2.type = "color"
    f2.value = s0.fill2 if regex("^#", "").test(s0.fill2) else "#ff8a1f"
    g2 = el("input")
    g2.type = "checkbox"
    g2.checked = not (not s0.fill2)
    @arrow
    def _cbs9ca_272():
        if g2.checked:
            s0.fill2 = f2.value
            touchC()
    f2.oninput = _cbs9ca_272
    @arrow
    def _cbs9ca_273():
        s0.fill2 = f2.value if g2.checked else ""
        touchC()
    g2.onchange = _cbs9ca_273
    s.appendChild(fr("Fill", f1))
    gw = el("div", "ctl")
    gw.append(g2, f2)
    s.appendChild(fr("Gradient to", gw))
    gradBlock(s, s0, lambda: s0.fill, lambda: s0.fill2 or "#ff8a1f")
    @arrow
    def _cbs9ca_274(v):
        s0.radius = v
        touchC()
    s.appendChild(fr("Corners", sld(s0.radius, 0, 300, 1, _cbs9ca_274)))
    @arrow
    def _cbs9ca_275(v):
        s0.stroke = v
        touchC()
    s.appendChild(fr("Outline", sld(s0.stroke, 0, 40, 0.5, _cbs9ca_275)))
    sc = el("input")
    sc.type = "color"
    sc.value = s0.strokeColor
    @arrow
    def _cbs9ca_276():
        s0.strokeColor = sc.value
        touchC()
    sc.oninput = _cbs9ca_276
    s.appendChild(fr("Outline color", sc))
    rbody.appendChild(s)
# ---------- easing graphs: see the curve between two keyframes, pick a kind and shape it ----------
def miniCurve(k):
    const cv = el("canvas")
    cv.width = 60
    cv.height = 40
    g = cv.getContext("2d")
    f = V.easeFn(k)
    mn = 0
    mx = 1
    pts = []
    cfor let i = 0; i <= 40; i += 1:
        const v = f(i / 40)
        pts.push(v)
        mn = Math.min(mn, v)
        mx = Math.max(mx, v)
    g.strokeStyle = "#cbd5e1"
    g.lineWidth = 1
    g.beginPath()
    g.moveTo(4, 36)
    g.lineTo(56, 36)
    g.stroke()
    g.strokeStyle = "#06b6d4"
    g.lineWidth = 2.4
    g.lineJoin = "round"
    g.beginPath()
    @arrow
    def _cbs9ca_277(v, i):
        x = 4 + ((i / 40) * 52)
        y = 34 - (((v - mn) / ((mx - mn) or 1)) * 28)
        g.lineTo(x, y) if i else g.moveTo(x, y)
    pts.forEach(_cbs9ca_277)
    g.stroke()
    return cv
# ---------- the curve picker: a dropdown made here (not the browser's), with a small graph of each curve on the right ----------
# orange graph = an In curve, cyan graph = an Out curve, half and half = In and out
@arrow
def _cbs9ca_278(n):
    t = V.EASE_TYPES[n]
    return (lambda u: t.fn(u, t.def)) if t else (V.EASE[n] or V.EASE.linear)
easeFnByName = _cbs9ca_278
easeLabel = lambda n: (V.EASE_NAMES.find(lambda x: x[0] == n) or [n, n])[1]
easeKind = {}
js(r"""V.EASE_GROUPS.forEach(([g, names, kd]) => names.forEach((n) => { easeKind[n] = kd; }));""")
ezN = 0
def easeMini(n):
    js(r"""const f = easeFnByName(n), kd = easeKind[n] || '', id = 'ezg' + (++ezN);""")
    declare f, kd, id
    d = ""
    cfor let i = 0; i <= 40; i += 1:
        const u = i / 40
        const v = clamp(f(u), -0.35, 1.35)
        d += ((("L" if i else "M") + (4 + (u * 56)).toFixed(1)) + " ") + (29 - (((v + 0.35) / 1.7) * 24)).toFixed(1)
    stroke = "#f97316" if (kd == "in") else ("#22d3ee" if (kd == "out") else ((("url(#" + id) + ")") if (kd == "inout") else "#64748b"))
    return ((((("<svg class=\"ezm\" viewBox=\"0 0 64 34\" width=\"64\" height=\"34\" aria-hidden=\"true\">" + ((("<defs><linearGradient id=\"" + id) + "\" x1=\"0\" x2=\"1\"><stop offset=\".42\" stop-color=\"#f97316\"/><stop offset=\".58\" stop-color=\"#22d3ee\"/></linearGradient></defs>") if (kd == "inout") else "")) + "<rect x=\"4\" y=\"5\" width=\"56\" height=\"24\" rx=\"3\" class=\"ezf\"/><path d=\"") + d) + "\" fill=\"none\" stroke=\"") + stroke) + "\" stroke-width=\"2.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"
def easePick(value, onChange):
    btn = el("button", "ez-btn")
    btn.type = "button"
    pop = None
    @arrow
    def _cbs9ca_279():
        btn.innerHTML = ((("<span class=\"ez-name\">" + esc(easeLabel(value))) + "</span>") + easeMini(value)) + "<i class=\"ez-car\"></i>"
    paint = _cbs9ca_279
    paint()
    @arrow
    def _cbs9ca_280(e):
        if (pop and (not pop.contains(e.target))) and (not btn.contains(e.target)):
            close()
    away = _cbs9ca_280
    @arrow
    def _cbs9ca_281(e):
        if not pop:
            return
        items = [*pop.querySelectorAll(".ez-item")]
        i = items.indexOf(document.activeElement)
        if e.key == "Escape":
            e.preventDefault()
            e.stopImmediatePropagation()
            close()
            btn.focus()
        elif e.key == "ArrowDown":
            e.preventDefault()
            e.stopImmediatePropagation()
            (items[i + 1] or items[0]).focus()
        elif e.key == "ArrowUp":
            e.preventDefault()
            e.stopImmediatePropagation()
            (items[i - 1] or items[items.length - 1]).focus()
    key = _cbs9ca_281
    def close():
        if not pop:
            return
        pop.remove()
        pop = None
        document.removeEventListener("pointerdown", away, True)
        document.removeEventListener("keydown", key, True)
    def open():
        if pop:
            close()
            return
        pop = el("div", "ez-pop")
        pop.setAttribute("role", "listbox")
        js(r"""V.EASE_GROUPS.forEach(([g, names, kd]) => { pop.appendChild(el('div', 'ez-grp ' + kd, esc(g))); names.forEach((n) => { const it = el('button', 'ez-item' + (n === value ? ' on' : ''), '<span>' + esc(easeLabel(n)) + '</span>' + easeMini(n)); it.type = 'button'; it.setAttribute('role', 'option'); it.onclick = () => { value = n; paint(); close(); onChange(n); }; pop.appendChild(it); }); });""")
        document.body.appendChild(pop)
        r = btn.getBoundingClientRect()
        h = Math.min(pop.scrollHeight, 360)
        below = (innerHeight - r.bottom) - 10
        up = (below < h) and (r.top > below)
        pop.style.width = Math.max(r.width, 300) + "px"
        pop.style.left = Math.max(8, Math.min(r.left, (innerWidth - Math.max(r.width, 300)) - 8)) + "px"
        pop.style.maxHeight = Math.max(160, Math.min(360, (r.top - 14) if up else below)) + "px"
        if up:
            pop.style.bottom = ((innerHeight - r.top) + 6) + "px"
        else:
            pop.style.top = (r.bottom + 6) + "px"
        on = pop.querySelector(".ez-item.on")
        if on:
            pop.scrollTop = (on.offsetTop - (pop.clientHeight / 2)) + 20
            on.focus({"preventScroll": True})
        document.addEventListener("pointerdown", away, True)
        document.addEventListener("keydown", key, True)
    @arrow
    def _cbs9ca_282(e):
        e.stopPropagation()
        open()
    btn.onclick = _cbs9ca_282
    return btn
def easeDialog(c, pr, k, group):
    kl = V.kfList(c, pr)
    nb = kl[kl.indexOf(k) + 1] or k
    together = group and (group.length > 1)
    @arrow
    def _cbs9ca_283(g):
        l = V.kfList(c, g.pr)
        n2 = l[l.indexOf(g.k) + 1]
        return (n2 and (Math.abs(g.k.t - k.t) < 1e-6)) and (Math.abs(n2.t - nb.t) < 1e-6)
    same = together and group.every(_cbs9ca_283)
    title = (group.map(lambda g: V.PROPS[g.pr].label).join(" + ") + (((((": " + r2(k.t + c.start)) + "s to ") + r2(nb.t + c.start)) + "s") if same else "")) if together else (((((V.PROPS[pr].label + ": ") + r2(k.t + c.start)) + "s to ") + r2(nb.t + c.start)) + "s")
    m = modal(((("<h2>" + esc(title)) + "</h2><p class=\"note\" style=\"margin:0 0 8px\">") + ((("These " + group.length) + " things change here, so one curve shapes all of them together. Pick a kind below and shape it.") if together else (((("The curve decides how the value moves from " + r2(k.v)) + " to ") + r2(nb.v)) + ". Pick a kind below and shape it."))) + "</p><canvas id=\"egc\" width=\"900\" height=\"520\" style=\"width:100%;border-radius:16px;border:1px solid var(--line);background:#fff;touch-action:none;display:block;margin-bottom:10px\"></canvas><div id=\"egf\"></div><div class=\"row\" style=\"flex-wrap:wrap\"><button class=\"btn\" id=\"egcp\" title=\"Copy this curve so you can paste it on other keyframes, other properties or other layers\">Copy this curve</button><button class=\"btn\" id=\"egps\" title=\"Give this stretch the copied curve\">Paste curve here</button><button class=\"btn\" id=\"egpa\" title=\"Give every stretch between keyframes on this layer the copied curve\">Paste on all of this layer</button><button class=\"btn\" id=\"egd\">Done</button></div>")
    m.style.width = "min(640px, 94vw)"
    const cv = m.querySelector("#egc")
    g = cv.getContext("2d")
    form = m.querySelector("#egf")
    W = cv.width
    H = cv.height
    L = 70
    R = 740
    T0 = 44
    B0 = H - 54
    let drag = 0
    range = [0, 1]
    px = lambda u: L + (u * (R - L))
    py = lambda v: B0 - (((v - range[0]) / (range[1] - range[0])) * (B0 - T0))
    unx = lambda x: (x - L) / (R - L)
    uny = lambda y: range[0] + (((B0 - y) / (B0 - T0)) * (range[1] - range[0]))
    def buildForm():
        form.innerHTML = ""
        @arrow
        def _cbs9ca_284(v):
            if (v == "bezier") and V.EASE_BEZ[k.e]:
                const q = V.EASE_BEZ[k.e]
                k.ep = {"x1": q[0], "y1": q[1], "x2": q[2], "y2": q[3]}
            k.e = v
            buildForm()
            buildTimelineSoon()
            touchG()
        form.appendChild(fr("Kind", easePick(k.e, _cbs9ca_284)))
        t = V.EASE_TYPES[k.e]
        if t:
            const p = V.easeParams(k)
            js(r"""t.ps.forEach(([key, label, lo, hi, st]) => { const w = el('div', 'ctl'), n = num(r2(p[key]), (x) => { k.ep = k.ep || {}; k.ep[key] = x; s.value = x; touchG(); }, { step: st }), s = sld(p[key], lo, hi, st, (x) => { k.ep = k.ep || {}; k.ep[key] = x; n.value = r2(x); touchG(); }); n.style.width = '58px'; w.append(s, n); form.appendChild(fr(label, w)); });""")
            const rs = el("button", "btn", "Reset this curve")
            @arrow
            def _cbs9ca_285():
                k.ep = None
                buildForm()
                touchG()
            rs.onclick = _cbs9ca_285
            form.appendChild(rs)
        elif k.e == "cyclic":
            form.appendChild(el("p", "note", "One cycle is drawn by hand and repeated. Drag the yellow dots (the peak, and where the cycle ends) and the white handles (they bend the rise and the fall)."))
            const rs = el("button", "btn", "Reset this curve")
            @arrow
            def _cbs9ca_286():
                k.ep = None
                buildForm()
                touchG()
            rs.onclick = _cbs9ca_286
            form.appendChild(rs)
        else:
            form.appendChild(el("p", "note", "Drag the two orange handles on the graph to bend this curve into your own." if V.EASE_BEZ[k.e] else "Pick Custom curve, Wave, Spring, Steps or Power under Shape it yourself to design the curve."))
    @arrow
    def _cbs9ca_287():
        if together:
            @arrow
            def _cbs9ca_288(g):
                if g.k != k:
                    g.k.e = k.e
                    g.k.ep = JSON.parse(JSON.stringify(k.ep)) if k.ep else None
            group.forEach(_cbs9ca_288)
        touchC()
    touchG = _cbs9ca_287
    @arrow
    def _cbs9ca_289():
        try:
            buildTimeline()
        except Exception as e:
            pass
    buildTimelineSoon = _cbs9ca_289
    t0 = performance.now()
    hp = lambda: V.easeParams(k) if (k.e == "bezier") else ({"x1": V.EASE_BEZ[k.e][0], "y1": V.EASE_BEZ[k.e][1], "x2": V.EASE_BEZ[k.e][2], "y2": V.EASE_BEZ[k.e][3]} if V.EASE_BEZ[k.e] else None)
    # the Cyclic wave's handles, in graph units (time 0 to 1 across, value up): the first cycle is the one that is drawn by hand
    def cyHandles():
        p = V.easeParams(k)
        pk = p.peak * p.period
        x0 = 0
        xe = p.period
        return {"start": [0, 0], "peak": [pk, p.amp], "end": [xe, 0], "rh1": [x0 + (p.rx1 * pk), p.ry1 * p.amp], "rh2": [x0 + (p.rx2 * pk), p.ry2 * p.amp], "fh1": [pk + (p.fx1 * (xe - pk)), (1 - p.fy1) * p.amp], "fh2": [pk + (p.fx2 * (xe - pk)), (1 - p.fy2) * p.amp]}
    def cyHit(q):
        hs = cyHandles()
        best = None
        bd = 40
        @arrow
        def _cbs9ca_290(n):
            if n == "start":
                return
            d = Math.hypot(px(hs[n][0]) - q.x, py(hs[n][1]) - q.y)
            if d < bd:
                bd = d
                best = n
        Object.keys(hs).forEach(_cbs9ca_290)
        return best
    def cyDrag(name, q):
        p = V.easeParams(k)
        u = unx(q.x)
        v = uny(q.y)
        pk = p.peak * p.period
        k.ep = Object.assign({}, p)
        if name == "peak":
            k.ep.peak = r2(clamp(u / Math.max(0.03, p.period), 0.05, 0.95))
            k.ep.amp = r2(clamp(v, -2, 3))
        elif name == "end":
            k.ep.period = r2(clamp(u, 0.05, 1))
        elif (name == "rh1") or (name == "rh2"):
            const kx = clamp(u / Math.max(0.01, pk), 0, 1)
            const ky = clamp(v / p.amp, -1, 2) if p.amp else 0
            if name == "rh1":
                k.ep.rx1 = r2(kx)
                k.ep.ry1 = r2(ky)
            else:
                k.ep.rx2 = r2(kx)
                k.ep.ry2 = r2(ky)
        else:
            const kx = clamp((u - pk) / Math.max(0.01, p.period - pk), 0, 1)
            const ky = clamp(1 - (v / p.amp), -1, 2) if p.amp else 0
            if name == "fh1":
                k.ep.fx1 = r2(kx)
                k.ep.fy1 = r2(ky)
            else:
                k.ep.fx2 = r2(kx)
                k.ep.fy2 = r2(ky)
    def frame(now):
        if not cv.isConnected:
            return
        requestAnimationFrame(frame)
        f = V.easeFn(k)
        pts = []
        mn = 0
        mx = 1
        cfor let i = 0; i <= 200; i += 1:
            const v = f(i / 200)
            pts.push(v)
            mn = Math.min(mn, v)
            mx = Math.max(mx, v)
        pad = (mx - mn) * 0.08
        range = [mn - pad, mx + pad]
        g.clearRect(0, 0, W, H)
        g.fillStyle = "#f8fcfd"
        g.fillRect(0, 0, W, H)
        g.strokeStyle = "#e2e8f0"
        g.lineWidth = 1
        g.font = "500 20px Inter, sans-serif"
        g.fillStyle = "#94a3b8"
        g.textAlign = "right"
        cfor let i = 0; i <= 4; i += 1:
            const u = i / 4
            g.beginPath()
            g.moveTo(px(u), T0)
            g.lineTo(px(u), B0)
            g.stroke()
        step = 1 if ((range[1] - range[0]) > 2.4) else 0.5
        cfor let v = Math.ceil(range[0] / step) * step; v <= (range[1] + 1e-6); v += step:
            g.beginPath()
            g.moveTo(L, py(v))
            g.lineTo(R, py(v))
            g.strokeStyle = "#cbd5e1" if ((v == 0) or (v == 1)) else "#e2e8f0"
            g.stroke()
            g.fillText(String(Math.round(v * 100) / 100), L - 10, py(v) + 7)
        g.textAlign = "center"
        g.fillText("time between the two keyframes", (L + R) / 2, H - 14)
        g.strokeStyle = "#06b6d4"
        g.lineWidth = 6
        g.lineJoin = "round"
        g.beginPath()
        @arrow
        def _cbs9ca_291(v, i):
            x = px(i / 200)
            y = py(v)
            g.lineTo(x, y) if i else g.moveTo(x, y)
        pts.forEach(_cbs9ca_291)
        g.stroke()
        g.fillStyle = "#ffffff"
        g.strokeStyle = "#f97316"
        g.lineWidth = 5
        js(r"""[[0, 0], [1, 1]].forEach(([u, v]) => { g.beginPath(); g.arc(px(u), py(v), 11, 0, 7); g.fill(); g.stroke(); });""")
        if k.e == "cyclic":
            const hs = cyHandles()
            g.strokeStyle = "rgba(100,116,139,.6)"
            g.lineWidth = 2
            g.setLineDash([5, 5])
            const pp = V.easeParams(k)
            g.strokeRect(px(0), py(Math.max(pp.amp, 0)), px(pp.period) - px(0), Math.abs(py(0) - py(pp.amp)))
            g.setLineDash([])
            g.strokeStyle = "#94a3b8"
            g.lineWidth = 3
            js(r"""[[hs.start, hs.rh1], [hs.peak, hs.rh2], [hs.peak, hs.fh1], [hs.end, hs.fh2]].forEach(([a2, b2]) => { g.beginPath(); g.moveTo(px(a2[0]), py(a2[1])); g.lineTo(px(b2[0]), py(b2[1])); g.stroke(); });""")
            g.fillStyle = "#10b981"
            g.beginPath()
            g.arc(px(hs.start[0]), py(hs.start[1]), 9, 0, 7)
            g.fill()
            @arrow
            def _cbs9ca_292(h):
                g.fillStyle = "#ffffff"
                g.strokeStyle = "#06b6d4"
                g.lineWidth = 4
                g.beginPath()
                g.arc(px(h[0]), py(h[1]), 13, 0, 7)
                g.fill()
                g.stroke()
            [hs.rh1, hs.rh2, hs.fh1, hs.fh2].forEach(_cbs9ca_292)
            @arrow
            def _cbs9ca_293(h):
                g.fillStyle = "#facc15"
                g.beginPath()
                g.arc(px(h[0]), py(h[1]), 15, 0, 7)
                g.fill()
            [hs.peak, hs.end].forEach(_cbs9ca_293)
        js(r"""{ const p = hp(); if (p) { g.strokeStyle = '#fdba74'; g.lineWidth = 3; g.setLineDash([8, 6]); [[0, 0, p.x1, p.y1], [1, 1, p.x2, p.y2]].forEach(([a, b, x, y]) => { g.beginPath(); g.moveTo(px(a), py(b)); g.lineTo(px(x), py(y)); g.stroke(); }); g.setLineDash([]); [[p.x1, p.y1], [p.x2, p.y2]].forEach(([x, y]) => { g.fillStyle = '#f97316'; g.beginPath(); g.arc(px(x), py(y), 14, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(px(x), py(y), 5, 0, 7); g.fill(); }); } }""")
        const u = ((now - t0) / 1800) % 1.35
        uu = Math.min(1, u)
        const v = f(uu)
        g.fillStyle = "#f97316"
        g.beginPath()
        g.arc(px(uu), py(v), 10, 0, 7)
        g.fill()
        g.strokeStyle = "rgba(249,115,22,.35)"
        g.lineWidth = 2
        g.setLineDash([4, 6])
        g.beginPath()
        g.moveTo(px(uu), py(v))
        g.lineTo(R + 10, py(v))
        g.stroke()
        g.setLineDash([])
        g.fillStyle = "#e2e8f0"
        g.fillRect(R + 50, T0, 10, B0 - T0)
        g.fillStyle = "#06b6d4"
        g.beginPath()
        g.arc(R + 55, py(v), 18, 0, 7)
        g.fill()
        g.fillStyle = "#fff"
        g.font = "700 16px Inter, sans-serif"
        g.fillText("", R + 55, py(v))
    requestAnimationFrame(frame)
    def pt(e):
        r = cv.getBoundingClientRect()
        return {"x": ((e.clientX - r.left) / r.width) * W, "y": ((e.clientY - r.top) / r.height) * H}
    cyName = ""
    @arrow
    def _cbs9ca_294(e):
        if k.e == "cyclic":
            const n = cyHit(pt(e))
            if n:
                cyName = n
                cv.setPointerCapture(e.pointerId)
            return
        p = hp()
        if not p:
            return
        q = pt(e)
        d1 = Math.hypot(px(p.x1) - q.x, py(p.y1) - q.y)
        d2 = Math.hypot(px(p.x2) - q.x, py(p.y2) - q.y)
        if Math.min(d1, d2) < 40:
            if k.e != "bezier":
                k.e = "bezier"
                k.ep = {"x1": p.x1, "y1": p.y1, "x2": p.x2, "y2": p.y2}
                buildForm()
                touchG()
            drag = 1 if (d1 <= d2) else 2
            cv.setPointerCapture(e.pointerId)
    cv.addEventListener("pointerdown", _cbs9ca_294)
    @arrow
    def _cbs9ca_295(e):
        if cyName:
            cyDrag(cyName, pt(e))
            buildForm()
            touchG()
            return
        if not drag:
            return
        q = pt(e)
        k.ep = Object.assign({}, V.easeParams(k))
        x = clamp(unx(q.x), 0, 1)
        y = clamp(uny(q.y), -1, 2)
        if drag == 1:
            k.ep.x1 = r2(x)
            k.ep.y1 = r2(y)
        else:
            k.ep.x2 = r2(x)
            k.ep.y2 = r2(y)
        buildForm()
        touchG()
    cv.addEventListener("pointermove", _cbs9ca_295)
    @arrow
    def _cbs9ca_296():
        drag = 0
        cyName = ""
    cv.addEventListener("pointerup", _cbs9ca_296)
    # copy and paste curves: the copied curve (its kind and every setting) waits in V.curveClip, even after you switch to another layer or project
    cpB = m.querySelector("#egcp")
    psB = m.querySelector("#egps")
    paB = m.querySelector("#egpa")
    @arrow
    def _cbs9ca_297():
        q = V.curveClip
        return (V.EASE_NAMES.find(lambda n: n[0] == q.e) or [0, q.e])[1] if q else ""
    clipKind = _cbs9ca_297
    @arrow
    def _cbs9ca_298():
        psB.disabled = paB.disabled = not V.curveClip
        psB.title = (("Give this stretch the copied curve (" + clipKind()) + ")") if V.curveClip else "Copy a curve first"
        paB.title = (("Give every stretch between keyframes on this layer the copied curve (" + clipKind()) + ")") if V.curveClip else "Copy a curve first"
    syncBtns = _cbs9ca_298
    @arrow
    def _cbs9ca_299(kk):
        kk.e = V.curveClip.e
        kk.ep = JSON.parse(JSON.stringify(V.curveClip.ep)) if V.curveClip.ep else None
    give = _cbs9ca_299
    @arrow
    def _cbs9ca_300():
        V.curveClip = {"e": k.e, "ep": JSON.parse(JSON.stringify(k.ep)) if k.ep else None}
        try:
            localStorage.setItem("vida.curveClip", JSON.stringify(V.curveClip))
        except Exception as e:
            # private mode
            pass
        syncBtns()
        toast(("Curve copied (" + clipKind()) + "). Open another stretch, even on another layer, and paste it!")
    cpB.onclick = _cbs9ca_300
    @arrow
    def _cbs9ca_301():
        if not V.curveClip:
            return
        give(k)
        buildForm()
        buildTimelineSoon()
        touchG()
        toast("Curve pasted!")
    psB.onclick = _cbs9ca_301
    @arrow
    def _cbs9ca_302():
        if not V.curveClip:
            return
        let n = 0
        @arrow
        def _cbs9ca_303(q):
            l = V.kfList(c, q)
            cfor let i = 0; i < (l.length - 1); i += 1:
                give(l[i])
                n += 1
        Object.keys(c.kf or {}).forEach(_cbs9ca_303)
        buildForm()
        buildTimelineSoon()
        touchC()
        toast((("Curve pasted on " + n) + (" stretch" if (n == 1) else " stretches")) + " of this layer!")
    paB.onclick = _cbs9ca_302
    if not V.curveClip:
        try:
            V.curveClip = JSON.parse(localStorage.getItem("vida.curveClip") or "null")
        except Exception as e:
            V.curveClip = None
    syncBtns()
    @arrow
    def _cbs9ca_304():
        closeModal()
        refreshKeyList()
    m.querySelector("#egd").onclick = _cbs9ca_304
    buildForm()
# ---------- canvas settings ----------
def modal(html):
    m = $("modal")
    m.hidden = False
    m.innerHTML = ("<div class=\"card\">" + html) + "</div>"
    @arrow
    def _cbs9ca_305(e):
        if e.target == m:
            closeModal()
    m.onclick = _cbs9ca_305
    return m.firstChild
def closeModal():
    $("modal").hidden = True
    $("modal").innerHTML = ""
def canvasDialog():
    p = P()
    c = modal("<h2>Canvas</h2><div class=\"presets\" id=\"szs\"></div><div id=\"szf\"></div><div class=\"row\"><button class=\"btn\" id=\"mc\">Close</button></div>")
    szs = c.querySelector("#szs")
    f = c.querySelector("#szf")
    js(r"""V.SIZES.forEach(([n, w, h, d]) => { const b = el('button', p.w === w && p.h === h ? 'on' : '', n); b.title = d; b.onclick = () => { setCanvas(w, h); canvasDialog(); }; szs.appendChild(b); });""")
    @arrow
    def _cbs9ca_306(x):
        pass
    f.appendChild(fr("Width", num(p.w, _cbs9ca_306, {"step": 2})))
    @arrow
    def _cbs9ca_307():
        pass
    f.appendChild(fr("Height", num(p.h, _cbs9ca_307, {"step": 2})))
    ins = f.querySelectorAll("input")
    ins[0].onchange = lambda: setCanvas(clamp(Math.round(+ins[0].value) or p.w, 64, 4096), p.h)
    ins[1].onchange = lambda: setCanvas(p.w, clamp(Math.round(+ins[1].value) or p.h, 64, 4096))
    @arrow
    def _cbs9ca_308(v):
        p.fps = +v
        commit()
    f.appendChild(fr("Frame rate", sel2([["24", "24 fps"], ["25", "25 fps"], ["30", "30 fps"], ["60", "60 fps"]], String(p.fps), _cbs9ca_308)))
    bg = el("input")
    bg.type = "color"
    bg.value = p.bg
    @arrow
    def _cbs9ca_309():
        p.bg = bg.value
        renderNow()
        commitSoon()
    bg.oninput = _cbs9ca_309
    f.appendChild(fr("Background", bg))
    # the Vida watermark: the logo and the wordmark in a corner of the video. Off by default.
    js(r"""{ const wm = p.watermark = p.watermark || { on: false, pos: 'br', show: 'both', size: 7, opacity: 0.85 }, box = el('div', 'wmbox'), on = el('input'); on.type = 'checkbox'; on.checked = !!wm.on;
      const rows = el('div', 'wmrows'); const upd = () => { rows.hidden = !wm.on; renderNow(); commitSoon(); };
      on.onchange = () => { wm.on = on.checked; upd(); f.querySelector('.wmbox').classList.toggle('on', wm.on); };
      f.appendChild(el('div', 'h', 'Watermark')); box.classList.toggle('on', !!wm.on); box.appendChild(fr('Vida watermark', on)); box.appendChild(el('p', 'note', 'Puts the Vida logo and name in a corner of your video, in the preview and in the export. It is off unless you turn it on.'));
      rows.appendChild(fr('Corner', sel2([['tl', 'Top left'], ['tr', 'Top right'], ['bl', 'Bottom left'], ['br', 'Bottom right']], wm.pos, (v) => { wm.pos = v; upd(); })));
      rows.appendChild(fr('Show', sel2([['both', 'Logo and name'], ['logo', 'Logo only'], ['word', 'Name only']], wm.show || 'both', (v) => { wm.show = v; upd(); })));
      rows.appendChild(fr('Size', sld(wm.size || 7, 3, 20, 0.5, (v) => { wm.size = v; renderNow(); commitSoon(); })));
      rows.appendChild(fr('Opacity', sld(wm.opacity == null ? 0.85 : wm.opacity, 0.1, 1, 0.05, (v) => { wm.opacity = v; renderNow(); commitSoon(); })));
      const sh = wm.shadow = wm.shadow || { on: true, color: '#000000', blur: 18, dist: 5, angle: 90, opacity: 0.35 }, shRows = el('div', 'wmsh'), shOn = el('input'); shOn.type = 'checkbox'; shOn.checked = sh.on !== false;
      const shUpd = () => { shRows.hidden = sh.on === false; renderNow(); commitSoon(); }; shOn.onchange = () => { sh.on = shOn.checked; shUpd(); }; rows.appendChild(el('div', 'h', 'Shadow')); rows.appendChild(fr('Shadow', shOn));
      const shc = el('input'); shc.type = 'color'; shc.value = sh.color || '#000000'; shc.oninput = () => { sh.color = shc.value; renderNow(); commitSoon(); }; shRows.appendChild(fr('Color', shc));
      shRows.appendChild(fr('Softness', sld(sh.blur == null ? 18 : sh.blur, 0, 80, 1, (v) => { sh.blur = v; renderNow(); commitSoon(); }))); shRows.appendChild(fr('Distance', sld(sh.dist == null ? 5 : sh.dist, 0, 50, 0.5, (v) => { sh.dist = v; renderNow(); commitSoon(); })));
      shRows.appendChild(fr('Direction', sld(sh.angle == null ? 90 : sh.angle, 0, 360, 1, (v) => { sh.angle = v; renderNow(); commitSoon(); }))); shRows.appendChild(fr('Strength', sld(sh.opacity == null ? 0.35 : sh.opacity, 0, 1, 0.05, (v) => { sh.opacity = v; renderNow(); commitSoon(); })));
      shRows.hidden = sh.on === false; rows.appendChild(shRows);
      rows.hidden = !wm.on; box.appendChild(rows); f.appendChild(box); }""")
    c.querySelector("#mc").onclick = closeModal
def setCanvas(w, h):
    p = P()
    sx = w / p.w
    sy = h / p.h
    k = Math.min(sx, sy)
    @arrow
    def _cbs9ca_310(c):
        c.p.x *= sx
        c.p.y *= sy
        @arrow
        def _cbs9ca_311(pr):
            if pr == "x":
                @arrow
                def _cbs9ca_312(q):
                    q.v *= sx
                c.kf[pr].forEach(_cbs9ca_312)
            if pr == "y":
                @arrow
                def _cbs9ca_313(q):
                    q.v *= sy
                c.kf[pr].forEach(_cbs9ca_313)
        Object.keys(c.kf or {}).forEach(_cbs9ca_311)
    p.clips.forEach(_cbs9ca_310)
    p.w = w
    p.h = h
    commit()
    sizeStage()
    renderInspector()
    renderNow()
$("settings").onclick = canvasDialog
# ---------- export ----------
@arrow
def _cbs9ca_314():
    if V.endTime() <= 0:
        toast("Add something to the timeline first")
        return
    pause()
    c = modal("<h2>Export video</h2><p class=\"note\">Vida records the preview in real time, so the export takes as long as your video. Keep this tab open and in front.</p><div class=\"presets\" id=\"exq\"></div><div class=\"bar\" hidden id=\"exbar\"><i></i></div><p class=\"note\" id=\"exmsg\"></p><div class=\"row\"><button class=\"btn\" id=\"exc\">Cancel</button><button class=\"btn\" id=\"exf\">Save a still frame (PNG)</button><button class=\"btn\" id=\"exm\" title=\"Record the video, then send it straight to MangoTube\">Export and send to MangoTube</button><button class=\"btn pri\" id=\"exg\">Start export</button></div>")
    bits = 8e6
    q = c.querySelector("#exq")
    js(r"""[['Good', 5e6], ['Better', 8e6], ['Best', 14e6]].forEach(([n, b], i) => { const x = el('button', i === 1 ? 'on' : '', n); x.onclick = () => { bits = b; Array.from(q.children).forEach((y) => y.classList.toggle('on', y === x)); }; q.appendChild(x); });""")
    @arrow
    def _cbs9ca_315():
        if exporting:
            cancelExport = True
        else:
            closeModal()
    c.querySelector("#exc").onclick = _cbs9ca_315
    @arrow
    def _cbs9ca_316():
        V.drawFrame(cx, T)
        cv.toBlob(lambda b: download(b, (P().name or "frame") + ".png"), "image/png")
    c.querySelector("#exf").onclick = _cbs9ca_316
    c.querySelector("#exg").onclick = lambda: runExport(bits, c)
    c.querySelector("#exm").onclick = lambda: runExport(bits, c, True)
    if window.VidaMango and VidaMango.lite:
        VidaMango.dressExport(c)
    if window.VidaMango and VidaMango.linked:
        const m = c.querySelector("#exm")
        m.classList.add("pri")
        c.querySelector("#exg").classList.remove("pri")
$("export").onclick = _cbs9ca_314
cancelExport = False
def download(blob, name):
    a = el("a")
    a.href = URL.createObjectURL(blob)
    a.download = name.replace(regex("[^\\w .-]+", "g"), "")
    document.body.appendChild(a)
    a.click()
    @arrow
    def _cbs9ca_317():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbs9ca_317, 1500)
async def runExport(bits, card, toMango):
    if not window.MediaRecorder:
        toast("This browser cannot record video. Try Chrome, Edge or Firefox.")
        return
    V.initAudio()
    exporting = V.exporting = True
    cancelExport = False
    if window.VidaBg:
        VidaBg.mode("orange")
        VidaBg.paused = True
    $("ov").textContent = ""
    bar = card.querySelector("#exbar")
    msg = card.querySelector("#exmsg")
    bar.hidden = False
    card.querySelector("#exg").disabled = True
    card.querySelector("#exm").disabled = True
    card.querySelector("#exf").disabled = True
    end = V.endTime()
    stream = cv.captureStream(P().fps)
    if V.recDest:
        V.recDest.stream.getAudioTracks().forEach(lambda t: stream.addTrack(t))
    mimes = ["video/mp4;codecs=avc1.42E01E,mp4a.40.2", "video/webm;codecs=vp9,opus", "video/webm;codecs=vp8,opus", "video/webm"]
    mime = mimes.find(lambda m: MediaRecorder.isTypeSupported(m)) or ""
    rec = new MediaRecorder(stream, {"mimeType": mime, "videoBitsPerSecond": bits})
    chunks = []
    @arrow
    def _cbs9ca_318(e):
        if e.data and e.data.size:
            chunks.push(e.data)
    rec.ondataavailable = _cbs9ca_318
    @arrow
    def _cbs9ca_319(ok):
        rec.onstop = ok
    stopped = new Promise(_cbs9ca_319)
    T = 0
    V.syncMedia(0, False)
    V.drawFrame(cx, 0)
    await new Promise(lambda r: setTimeout(r, 450))
    rec.start(250)
    t0 = performance.now()
    msg.textContent = "Recording..."
    # the export records in real time. If you switch to another tab the browser stops drawing, so the recording is paused until you come back (no frozen or skipped part in the video)
    hiddenAt = 0
    shift = 0
    paused = 0
    @arrow
    def _cbs9ca_320():
        if document.hidden:
            if rec.state == "recording":
                rec.pause()
                hiddenAt = performance.now()
                V.pauseAll()
                paused += 1
                msg.textContent = "Paused while Vida is in the background. Come back to this tab to keep recording."
        elif hiddenAt:
            shift += performance.now() - hiddenAt
            hiddenAt = 0
            if rec.state == "paused":
                rec.resume()
            msg.textContent = "Recording..."
    onVis = _cbs9ca_320
    document.addEventListener("visibilitychange", onVis)
    @arrow
    def _cbs9ca_321(ok):
        @arrow
        def _cbs9ca_322(now):
            if hiddenAt:
                requestAnimationFrame(step)
                return
            t = ((performance.now() - t0) - shift) / 1000
            T = Math.min(t, end)
            V.syncMedia(T, True)
            V.drawFrame(cx, T)
            updateTime()
            bar.firstChild.style.width = Math.min(100, (T / end) * 100) + "%"
            if cancelExport or (t >= end):
                ok()
            else:
                requestAnimationFrame(step)
        step = _cbs9ca_322
        requestAnimationFrame(step)
    await new Promise(_cbs9ca_321)
    document.removeEventListener("visibilitychange", onVis)
    if rec.state == "paused":
        rec.resume()
    rec.stop()
    V.pauseAll()
    await stopped
    exporting = V.exporting = False
    if window.VidaBg:
        VidaBg.paused = False
        VidaBg.mode("cyan")
    if cancelExport:
        msg.textContent = "Export cancelled."
        closeModal()
        renderNow()
        return
    blob = new Blob(chunks, {"type": mime.split(";")[0] or "video/webm"})
    ext = "mp4" if regex("mp4", "").test(blob.type) else "webm"
    if toMango and window.VidaMango:
        const end2 = V.endTime()
        V.drawFrame(cx, Math.min(1, end2 / 4))
        const thumb = await new Promise(lambda r: cv.toBlob(r, "image/jpeg", 0.82))
        closeModal()
        seek(0)
        VidaMango.deliver({"blob": blob, "ext": ext, "name": P().name or "My video", "duration": end2, "w": P().w, "h": P().h, "thumb": thumb})
        return
    download(blob, ((P().name or "video") + ".") + ext)
    closeModal()
    toast(((("Exported " + ext.toUpperCase()) + " (") + (Math.round((blob.size / 1048576) * 10) / 10)) + " MB)")
    seek(0)
# ---------- files ----------
@arrow
async def _cbs9ca_323():
    toast("Packing the project...")
    j = await V.toFile()
    download(new Blob([j], {"type": "application/json"}), (P().name or "project") + ".vida")
    toast(("Saved " + (Math.round((j.length / 1048576) * 10) / 10)) + " MB")
$("save").onclick = _cbs9ca_323
$("open").onclick = lambda: $("openfile").click()
@arrow
def _cbs9ca_324(e):
    f = e.target.files[0]
    e.target.value = ""
    if not f:
        return
    r = new FileReader()
    @arrow
    def _cbs9ca_325():
        try:
            const o = JSON.parse(r.result)
            if o.format != "vida":
                raise 0
            if window.RadiiFonts and o.fonts:
                RadiiFonts.adopt(o.fonts)
            loadProject(o.project, o.assets or [])
            toast("Opened " + f.name)
        except Exception as x:
            toast("That is not a Vida project")
    r.onload = _cbs9ca_325
    r.readAsText(f)
$("openfile").onchange = _cbs9ca_324
def loadProject(proj, assets):
    pause()
    @arrow
    def _cbs9ca_326(id):
        URL.revokeObjectURL(V.assets[id].url)
    Object.keys(V.assets).forEach(_cbs9ca_326)
    P().clips.forEach(lambda c: V.dropMedia(c.id))
    V.assets = {}
    V.store.clear()
    @arrow
    def _cbs9ca_327(a):
        blob = a.blob or V.fromData(a.data)
        x = {"id": a.id, "name": a.name, "type": a.type, "blob": blob, "url": URL.createObjectURL(blob), "w": a.w, "h": a.h, "dur": a.dur}
        V.assets[a.id] = x
        V.store.saveAsset(x)
        if x.type == "video":
            @arrow
            def _cbs9ca_328():
                renderLeft()
                buildTimeline()
            thumbOf(x).then(_cbs9ca_328)
    assets.forEach(_cbs9ca_327)
    V.proj = proj
    sel = None
    T = 0
    $("title").value = proj.name
    V.hist = []
    V.histI = -1
    V.snap()
    V.onChange("load")
    V.store.saveProj()
@arrow
def _cbs9ca_329():
    pause()
    if window.VidaGames:
        VidaGames.open()
$("break").onclick = _cbs9ca_329
# Tiv (the code editor) can show Vida in a frame or a tab and hand a .vida file over: #tiv-copy=1
if regex("[#&]tiv-copy=1", "").test(location.hash):
    const ORIGINS = ["https://tiv.radii-office.com"]
    const tivo = regex("[#&]tivo=([^&]*)", "").exec(location.hash)
    if regex("^(localhost|127\\.0\\.0\\.1)$", "").test(location.hostname) and tivo:
        ORIGINS.push(decodeURIComponent(tivo[1]))
    let got = False
    @arrow
    def _cbs9ca_330(e):
        if (((got or (ORIGINS.indexOf(e.origin) < 0)) or (not e.data)) or (e.data.type != "tiv-file")) or ((typeof(e.data.text)) != "string"):
            return
        got = True
        try:
            const o = JSON.parse(e.data.text)
            if o.format != "vida":
                raise 0
            if window.RadiiFonts and o.fonts:
                RadiiFonts.adopt(o.fonts)
            loadProject(o.project, o.assets or [])
            toast(("Opened " + String(e.data.name or "the project")) + " from Tiv (a copy: Save writes a file)")
        except Exception as err:
            toast("That is not a Vida project file.")
    addEventListener("message", _cbs9ca_330)
    const target = window.opener or (window.parent if (window.parent != window) else None)
    let n = 0
    @arrow
    def _cbs9ca_331():
        js(r"""if (!target || got || ++n > 60) return;""")
        @arrow
        def _cbs9ca_332(o):
            try:
                target.postMessage({"type": "tiv-ready"}, o)
            except Exception as er:
                # gone
                pass
        ORIGINS.forEach(_cbs9ca_332)
        setTimeout(ping, 500)
    const ping = _cbs9ca_331
    ping()
@arrow
def _cbs9ca_333(e):
    P().name = e.target.value
    commitSoon()
$("title").oninput = _cbs9ca_333
@arrow
def _cbs9ca_334():
    V.undo()
    $("title").value = P().name
$("undo").onclick = _cbs9ca_334
@arrow
def _cbs9ca_335():
    V.redo()
    $("title").value = P().name
$("redo").onclick = _cbs9ca_335
# ---------- keyboard ----------
@arrow
def _cbs9ca_336(e):
    if (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName) or exporting) or (not $("modal").hidden):
        return
    mod = e.ctrlKey or e.metaKey
    k = e.key
    if ((not mod) and (not e.altKey)) and ((k == "h") or (k == "H")):
        setHand(not handOn)
    elif (not mod) and ((k == "=") or (k == "+")):
        e.preventDefault()
        zoomBy(1.25)
    elif (not mod) and (k == "-"):
        e.preventDefault()
        zoomBy(1 / 1.25)
    elif (not mod) and (k == "0"):
        viewFit()
    elif (not mod) and (k == "1"):
        viewActual()
    elif (not mod) and ((k == "f") or (k == "F")):
        viewToSel()
    elif k == " ":
        e.preventDefault()
        play()
    elif mod and (k.toLowerCase() == "z"):
        e.preventDefault()
        $("redo").click() if e.shiftKey else $("undo").click()
    elif mod and (k.toLowerCase() == "y"):
        e.preventDefault()
        $("redo").click()
    elif mod and (k.toLowerCase() == "c"):
        e.preventDefault()
        copyClip(False)
    elif mod and (k.toLowerCase() == "x"):
        e.preventDefault()
        copyClip(True)
    elif mod and (k.toLowerCase() == "v"):
        e.preventDefault()
        pasteClip()
    elif mod and (k.toLowerCase() == "d"):
        e.preventDefault()
        dupClip()
    elif (k == "s") or (k == "S"):
        if not mod:
            splitAt()
    elif (k == "Delete") or (k == "Backspace"):
        e.preventDefault()
        if (sel == "camera") and camKey:
            const c = V.cam(False)
            @arrow
            def _cbs9ca_337(pr):
                kk = V.kfList(c, pr).find(lambda z: Math.abs(z.t - camKey.k.t) < 1e-6)
                if kk:
                    V.delKey(c, pr, kk, True)
            (camKey.props or [camKey.prop]).forEach(_cbs9ca_337)
            camKey = None
            commit()
            buildTimeline()
            renderNow()
            renderInspector()
        elif sel == "camera":
            camRefuse()
        elif sel and sel.startsWith("cl:"):
            const lf = V.cam().layers.find(lambda q: ("cl:" + q.id) == sel)
            if lf:
                removeCamLayer(lf)
        else:
            delClip()
    elif k == "ArrowLeft":
        e.preventDefault()
        pause()
        seek(T - (1 if e.shiftKey else (1 / P().fps)))
    elif k == "ArrowRight":
        e.preventDefault()
        pause()
        seek(T + (1 if e.shiftKey else (1 / P().fps)))
    elif k == "Home":
        pause()
        seek(0)
    elif k == "End":
        pause()
        seek(V.endTime())
document.addEventListener("keydown", _cbs9ca_336)
# ---------- start: bring back what the last visit left behind ----------
async def init():
    V.snap()
    renderLeft()
    sizeStage()
    buildTimeline()
    renderInspector()
    renderNow()
    $("undo").disabled = True
    $("redo").disabled = True
    # Mango shows Vida in a hidden frame to turn a Hub video into a file: then nothing here is restored or saved, so your own work is never touched
    if (window.parent != window) and regex("[?&]mango=(render|lite)(&|$)", "").test(location.search):
        V.store.saveAsset = V.store.saveProj = V.store.clear = lambda: Promise.resolve()
        @arrow
        def _cbs9ca_338():
            pass
        V.autosave = _cbs9ca_338
        return
    saved = await V.store.load()
    if saved.proj:
        try:
            const proj = JSON.parse(saved.proj)
            if proj and proj.clips:
                @arrow
                def _cbs9ca_339(a):
                    x = {"id": a.id, "name": a.name, "type": a.type, "blob": a.blob, "url": URL.createObjectURL(a.blob), "w": a.w, "h": a.h, "dur": a.dur}
                    V.assets[a.id] = x
                    if x.type == "video":
                        @arrow
                        def _cbs9ca_340():
                            renderLeft()
                            buildTimeline()
                        thumbOf(x).then(_cbs9ca_340)
                saved.assets.forEach(_cbs9ca_339)
                V.proj = proj
                $("title").value = proj.name
                V.hist = []
                V.histI = -1
                V.snap()
                V.onChange("restore")
        except Exception as e:
            pass
js(r"""window.VidaApp = { loadProject, modal, closeModal, toast, newVideo: () => loadProject(V.newProject(), []), select, seek, play, pause, addText, addShape, addAssetClip, importFile, importFiles, splitAt, TEMPLATES, QUICK, get T() { return T; }, get sel() { return sel; }, runExport };""")
init()
